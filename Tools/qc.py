"""Quinchin local controller. No network, scheduler or vendor API."""
from contextlib import contextmanager
from datetime import datetime, timezone
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time
import uuid
import zipfile
from catalog import ROOT, STAGES, catalog

R = ROOT
LOCAL = R/'.p0'
STATE = R/'RESUME.json'
AUTO = R/'Docs/automation.json'
OUTPUTS = ['RESUME.json','TASKS.json','PROGRESS.md','BUGS.md','TEST_REPORT.md']
LEASE = 1800

def require(condition, msg):
    if not condition:
        raise ValueError(msg)

def read(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))

def dump(obj):
    return json.dumps(obj, ensure_ascii=False, indent=2)+'\n'

def atomic(path, data):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False, suffix='.tmp') as tmp:
        tmp.write(data.encode('utf-8'))
        tmp.flush()
        os.fsync(tmp.fileno())
    os.replace(tmp.name, path)

@contextmanager
def lock():
    LOCAL.mkdir(exist_ok=True)
    with (LOCAL/'controller.lock').open('a+b') as f:
        f.seek(0)
        if os.name == 'nt':
            import msvcrt
            msvcrt.locking(f.fileno(), msvcrt.LK_NBLCK, 1)
        else:
            import fcntl
            fcntl.flock(f, fcntl.LOCK_EX | fcntl.LOCK_NB)
        yield

def git(*args):
    cmd = ['git','-c','safe.directory='+R.as_posix(),'-c','core.autocrlf=false',
           '-c','user.name=Quinchin Local','-c','user.email=quinchin@local.invalid',
           '--git-dir=.p0/history.git','--work-tree=.',*args]
    p = subprocess.run(cmd, cwd=R, capture_output=True, text=True, encoding='utf-8', errors='replace')
    require(not p.returncode, p.stderr.strip() or 'Git error')
    return p.stdout.strip()

def fingerprint():
    return hashlib.sha256(dump(catalog()).encode()).hexdigest()

def fresh():
    return dict(schema=1, catalog=fingerprint(), stage='P0', mode='working',
                revision=0, current=None, lease=None, done={}, errors={}, approvals=[],
                next_step='Kiểm thử quy trình P0', history=[])

def tasks(s):
    return [x for x in catalog() if x['stage']==s['stage']]

def remaining(s):
    return [x for x in tasks(s) if x['id'] not in s['done']]

def validate(s):
    require(s['schema']==1 and s['catalog']==fingerprint(), 'Thiết kế hoặc cấu trúc đã đổi. Cần đối chiếu.')
    require(s['stage'] in STAGES and s['mode'] in ('working','review','paused','accepted','blocked'), 'Sai mốc')
    ids = {x['id'] for x in catalog()}
    require(all(isinstance(value,str) and value.strip() for value in s['done'].values()), 'Thiếu minh chứng')
    past = STAGES[:STAGES.index(s['stage'])]
    require(s['approvals']==past+([s['stage']] if s['mode']=='accepted' else []), 'Sai thứ tự duyệt')
    require(all(x['id'] in s['done'] for x in catalog() if x['stage'] in past), 'Thiếu nghiệm thu cũ')
    require(not any(x['id'] in s['done'] for x in catalog() if x['stage'] not in past+[s['stage']]), 'Vượt mốc')
    require(set(s['done'])<=ids and set(s['errors'])<=ids, 'Sai mã nhiệm vụ')
    require(not s['current'] or s['current'] in [x['id'] for x in remaining(s)], 'Sai nhiệm vụ dở')
    require(not s['lease'] or (s['current'] and s['mode']=='working'), 'Sai khóa')
    if s['mode'] in ('review','accepted'):
        require(not remaining(s),'Chưa đủ minh chứng')
    require(all(x in s['approvals'] for x in STAGES[:STAGES.index(s['stage'])]), 'Chưa duyệt mốc trước')

def probe(s, policy, now):
    if s['mode']!='working' or s['stage']=='P0': return 'STOP_STAGE'
    if s['lease'] and s['lease']['until']>now: return 'BUSY'
    if (policy.get('enabled') is not True or policy.get('billing_status')!='included_only_verified'
        or policy.get('extra_spend_vnd')!=0 or policy.get('requires_verified_included_only') is not True
        or any(policy.get(k) is not False for k in ('allow_api','allow_auto_topup','allow_paid_services'))
        or policy.get('verified_until',0)<=now):
        return 'STOP_BUDGET'
    return 'READY'

def claim(s, now):
    require(s['stage']!='P0' and s['mode']=='working','Mốc chưa mở')
    require(not s['lease'] or s['lease']['until']<=now,'Đã có phiên xử lý')
    choices=[x for x in remaining(s) if len(s['errors'].get(x['id'],[]))<3]
    if not choices or (not s['current'] and choices[0]['id'].endswith(('-BUILD','-PLAY')) and len(choices)<len(remaining(s))):
        s['mode']='blocked'
        s['next_step']='Xử lý lỗi lặp lại trước khi chơi thử'
        return
    if not s['current']:
        s['current']=choices[0]['id']
        s['next_step']=choices[0]['title']
    s['lease']={'token':uuid.uuid4().hex, 'until':now+LEASE}
    print(s['current'],s['lease']['token'],s['next_step'])

def owner(s,token,now):
    require(s['mode']=='working' and s['lease'] and s['lease']['token']==token
            and s['lease']['until']>now, 'Phiên hết hạn hoặc đã đổi chủ')

def failed(s,reason):
    key=s['current']
    errors=s['errors'].setdefault(key,[])
    errors.append(reason)
    s['lease']=None
    s['next_step']='Kiểm tra '+key+' • '+reason
    if len(errors)>=3:
        s['current']=None
        s['next_step']='Cô lập '+key+' sau 3 lỗi. Kiểm tra việc độc lập.'
        if not any(len(s['errors'].get(x['id'],[]))<3 and not x['id'].endswith(('-BUILD','-PLAY')) for x in remaining(s)):
            s['mode']='blocked'
            s['next_step']='Chờ xử lý '+key+' sau 3 lỗi.'

def passed(s,key,proof):
    require(key==s['current'] and proof.strip(),'Thiếu minh chứng')
    s['done'][key]=proof
    s['current']=s['lease']=None
    left=remaining(s)
    s['next_step']=left[0]['title'] if left else 'Chờ Huy duyệt '+s['stage']
    if not left: s['mode']='review'

def render(s):
    rows=catalog()
    for row in rows:
        k=row['id']
        row['status']=('passed' if k in s['done'] else 'blocked' if len(s['errors'].get(k,[]))>=3 else
                       'started' if k==s['current'] else 'pending' if row['stage']==s['stage'] else 'locked')
    summary=['# Vùng đất Quinchin · Tiến độ','',
        '**'+s['stage']+' · '+dict(review='Chờ Huy duyệt',paused='Đã dừng',working='Đang thực hiện',
        accepted='Đã duyệt',blocked='Cần xử lý lỗi')[s['mode']]+'**','',s['next_step'],'',
        'Lịch chạy nền trong cấu hình · '+('Bật' if read(AUTO)['enabled'] else 'Tắt')+
        '   |   Ngân sách ngoài gói · 0 đồng','',
        '| Mốc | Đã kiểm tra | Tổng | Trạng thái |','|---|---:|---:|---|']
    for stage in STAGES:
        items=[r for r in rows if r['stage']==stage]
        status='Đã duyệt' if stage in s['approvals'] else 'Hiện tại' if stage==s['stage'] else 'Chưa mở'
        summary.append(f"| {stage} | {sum(x['status']=='passed' for x in items)} | {len(items)} | {status} |")
    summary+=['','## Mốc hiện tại','']+['- '+('✓ ' if r['status']=='passed' else '○ ')+r['title'] for r in rows if r['stage']==s['stage']]
    if s['stage']=='P0':
        summary+=['','M0 đã có bản nháp. Chưa chạy thử game hoặc nghiệm thu thiết bị. Không có lịch chạy thật trong P0.']
    bugs=['# Lỗi chưa giải quyết','']
    for k,errors in s['errors'].items():
        if k not in s['done']:
            bugs.append(f"- {k} · {len(errors)} lần · {errors[-1]}")
    report=['# Kết quả kiểm thử','', 'Chỉ liệt kê các mục có minh chứng. Các ca T01–T16 nằm trong TASKS.json.','']
    report += ['- **'+k+'** · '+v for k,v in s['done'].items()]
    for path,lines in [('PROGRESS.md',summary),('TEST_REPORT.md',report),('BUGS.md',bugs if len(bugs)>2 else bugs+['Chưa có lỗi được ghi nhận trong sổ.'])]:
        atomic(R/path,'\n'.join(lines)+'\n')
    atomic(R/'TASKS.json',dump(dict(revision=s['revision'], tasks=rows)))

def save(s, event):
    validate(s)
    s['revision']+=1
    s['history'].append(dict(event=event,task=s['current'],at=datetime.now(timezone.utc).isoformat(),base=git('rev-parse','HEAD')))
    if STATE.exists(): atomic(LOCAL/'previous.json',STATE.read_text(encoding='utf-8'))
    atomic(STATE,dump(s))
    render(s)

def commit(message, files):
    paths=list(OUTPUTS)
    for file in files:
        path=(R/file).resolve()
        require(path.is_relative_to(R) and path.is_file(), 'Chỉ nhận từng tệp trong dự án')
        rel=path.relative_to(R)
        require(rel.parts[0] in ('Tools','Tests','Game','Docs','Evidence') or
                (len(rel.parts)==1 and rel.suffix=='.md') or str(rel) in ('.gitignore','.gitattributes'),'Ngoài phạm vi')
        paths.append(rel.as_posix())
    staged=git('-c','core.quotepath=false','diff','--cached','--name-only').splitlines()
    require(set(staged)<=set(paths),'Có thay đổi đã stage ngoài phạm vi')
    git('--literal-pathspecs','add','--',*paths)
    if git('diff','--cached','--name-only'):
        print(git('commit','-m',message).splitlines()[0])

def finish():
    pending=LOCAL/'pending.json'
    txn=read(pending)
    if read(STATE)==txn['before']:
        save(txn['after'],txn['message'])
    require(read(STATE)['revision']==txn['revision'],'Kiểm tra giao dịch cũ')
    render(read(STATE))
    commit(txn['message'],txn['files'])
    if txn['tag'] and not git('tag','--list',txn['tag']):
        git('tag',txn['tag'])
    pending.unlink()

def record(s,event,files,tag=None):
    pending=LOCAL/'pending.json'
    validate(s)
    atomic(pending,dump(dict(message=event,files=files,revision=s['revision']+1,
                             before=read(STATE),after=s,tag=tag)))
    finish()

def require_complete_set(files):
    """Do not mark work complete while gameplay changes would be left out."""
    changed=set()
    for cmd in [('diff','HEAD','--name-only','-z'),('ls-files','--others','--exclude-standard','-z')]:
        changed.update(git(*cmd,'--','Game','Tools','Tests').split(chr(0)))
    missing=changed-{''}-{Path(f).as_posix() for f in files}
    require(not missing,'Còn tệp chưa đối chiếu • '+', '.join(sorted(missing)))

def restore(ref):
    require(re.fullmatch('[A-Za-z0-9_.-]+',ref) and not ref.startswith('-'),'Sai tên mốc')
    rev=git('rev-parse','--verify',ref+'^{commit}')
    dst=Path(tempfile.mkdtemp(prefix='restore-'+rev[:8]+'-',dir=LOCAL))
    archive=dst/'snapshot.zip'
    git('archive','--format=zip','--output='+str(archive),rev)
    with zipfile.ZipFile(archive) as z:
        require(z.testzip() is None,'Lỗi tệp nén')
        z.extractall(dst/'project')
    print(dst/'project')
    return dst/'project'

def test_one(key):
    test=R/'Tests'/(key+'.py')
    require(test.is_file(),'Thiếu bài kiểm thử '+key)
    p=subprocess.run([sys.executable,'-B',str(test)],cwd=R,capture_output=True,
                     timeout=240,encoding='utf-8',errors='replace')
    log=(p.stdout+'\n'+p.stderr).strip()
    logdir=R/'Evidence'
    logdir.mkdir(exist_ok=True)
    f=logdir/(key+'.txt')
    atomic(f,log+'\n')
    require(p.returncode==0 and 'PASS '+key in p.stdout.splitlines(),'Không đạt '+key+' • xem '+str(f.relative_to(R)))
    return [str(test.relative_to(R)),str(f.relative_to(R))]
def run(args):
    op=args.op
    now=time.time()
    if op=='restore':
        restore(args.ref)
        return
    if op=='log':
        print(git('log','--oneline','--decorate','-12'))
        return
    if op=='init':
        require(not STATE.exists(),'Đã có trạng thái')
        s=fresh()
    else:
        s=read(STATE)
        validate(s)
    if op=='status':
        print(s['stage'],s['mode'],s['current'],s['next_step'])
        print(git('status','--short'))
        return
    if op=='probe':
        print('STOP_PENDING' if (LOCAL/'pending.json').exists() else probe(s,read(AUTO),now))
        return
    if op=='finish':
        finish()
        return
    require(not (LOCAL/'pending.json').exists(), 'Cần kiểm tra giao dịch dở trước khi tiếp tục')
    if op=='refresh':
        render(s)
        return
    if op=='checkpoint':
        require(args.note,'Cần mô tả mốc')
        if s['lease']: owner(s,args.token,now)
        commit(args.note,args.files)
        return
    if op=='verify':
        require(s['stage']=='P0','Chỉ dùng ở P0')
        p=subprocess.run([sys.executable,'-B',str(R/'Tests/test_p0.py'),'-v'],cwd=R,
                         capture_output=True, encoding='utf-8',errors='replace',timeout=140)
        output=p.stdout+p.stderr
        print(output)
        require(p.returncode==0 and re.search(r'Ran [1-9]\d* tests',output) and output.rstrip().endswith('OK'),
                'Kiểm thử P0 không đạt')
        git('diff','--exit-code','baseline-m0','--','Game','Tools/paint.cjs','Quinchin_240.md','Quinchin_240.html')
        require(not git('ls-files','--others','--exclude-standard','--','Game'), 'Có tệp game mới')
        atomic(R/'Docs/P0-tests.txt',output)
        for t in tasks(s):
            s['done'][t['id']]=t['acceptance']+' Xem Docs/P0-tests.txt.'
        s['mode']='review'
        s['next_step']='Chờ Huy duyệt P0. M0 vẫn tạm dừng.'
    elif op=='open':
        require(s['mode']=='review' and args.confirm==s['stage'] and args.note.strip(),'Cần Huy duyệt mốc hiện tại')
        require_complete_set([])
        s['approvals'].append(s['stage'])
        s['history'].append({'approval':s['stage'],'note':args.note})
        if s['stage']=='M8':
            s['mode']='accepted'
            s['next_step']='Đã duyệt M8'
        else:
            s['stage']=STAGES[STAGES.index(s['stage'])+1]
            s['mode']='working'
            s['next_step']=remaining(s)[0]['title']
    elif op=='pause':
        require(s['mode']=='working','Đã dừng')
        s['mode']='paused'
        s['lease']=None
    elif op=='resume':
        require(s['mode']=='paused' and args.confirm==s['stage'],'Phải có xác nhận tiếp tục')
        s['mode']='working'
    elif op=='retry':
        require(s['mode'] in ('working','blocked') and not s['lease'] and args.note.strip(),'Cần ghi nguyên nhân mới')
        require(args.ref in [x['id'] for x in remaining(s)] and len(s['errors'].get(args.ref,[]))>=3,'Sai mã')
        s['history'].append({'retry':args.ref,'previous':s['errors'].pop(args.ref),'reason':args.note})
        s['mode']='working'
    elif op=='claim':
        if args.scheduled: require(probe(s,read(AUTO),now)=='READY','Lịch bị khóa')
        claim(s,now)
    elif op in ('note','fail','check','play'):
        owner(s,args.token,now)
        key=s['current']
        require(args.note.strip(),'Thiếu ghi chú')
        if op=='note':
            s['next_step']=args.note
            s['lease']['until']=now+LEASE
        elif op=='fail':
            failed(s,args.note)
        else:
            item=next(x for x in tasks(s) if x['id']==key)
            require((op=='play')==(item['kind']=='human'),'Tách riêng thử máy thật')
            paths=list(args.files)
            if op=='play':
                require(args.confirm==key,'Cần Huy xác nhận đúng mã')
            else:
                try:
                    targets=[key]
                    if key.endswith('-BUILD'):
                        require(all(x['id'].endswith(('-PLAY','-BUILD')) for x in remaining(s)),'Còn việc bị chặn')
                        targets=[k for k in s['done'] if not k.startswith('P0-') and not k.endswith(('-PLAY','-BUILD'))]+targets
                    for k in targets: paths+=test_one(k)
                except (ValueError,subprocess.TimeoutExpired,OSError) as ex:
                    failed(s,str(ex))
                    save(s,'fail '+key)
                    raise
            require_complete_set(paths)
            passed(s,key,args.note+(' • Evidence/'+key+'.txt' if op=='check' else ''))
            record(s,op+' '+key,paths)
            return
    elif op!='init':
        raise ValueError('Lệnh không hợp lệ')
    if op=='open':
        record(s,'approved '+args.confirm,[],'approved-'+args.confirm)
    else:
        save(s,op)

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('op',choices='init status verify claim note fail check play pause resume retry probe checkpoint open refresh restore log finish'.split())
    for arg in ('note','token','ref','confirm'):
        parser.add_argument('--'+arg, default='')
    parser.add_argument('--files',nargs='*',default=[])
    parser.add_argument('--scheduled',action='store_true')
    with lock(): run(parser.parse_args())

if __name__=='__main__':
    try:
        main()
    except (ValueError, KeyError, OSError, subprocess.TimeoutExpired) as exc:
        print('STOP •',exc,file=sys.stderr)
        sys.exit(1)

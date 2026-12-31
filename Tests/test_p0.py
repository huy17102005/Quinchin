import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'Tools'))
import qc

def running():
    s=qc.fresh()
    for x in qc.tasks(s):
        s['done'][x['id']]='fixture'
    s.update(stage='M0',approvals=['P0'])
    return s

def policy():
    return dict(qc.read(qc.AUTO),enabled=True,billing_status='included_only_verified',verified_until=300)

class Guards(unittest.TestCase):
    def test_matrix(self):
        rows=qc.catalog()
        self.assertEqual(len(rows),279)
        self.assertEqual(len({r['id'] for r in rows if r['kind']=='mixed'}),16)
        self.assertEqual(len([r for r in rows if r['stage']=='M0']),24)
        for r in rows:
            self.assertTrue(r['acceptance'].strip())

    def test_disabled_default(self):
        p=qc.read(qc.AUTO)
        self.assertFalse(p['enabled'])
        self.assertEqual(p['extra_spend_vnd'],0)
        self.assertEqual(qc.probe(running(),p,100),'STOP_BUDGET')

    def test_budget_denies_missing_expired_or_paid(self):
        for k,v in [('allow_api',True),('allow_auto_topup',True),('allow_paid_services',True),
                    ('extra_spend_vnd',1),('enabled',False),('verified_until',100),
                    ('requires_verified_included_only',False),('billing_status','unverified')]:
            p=policy()
            p[k]=v
            self.assertEqual(qc.probe(running(),p,100),'STOP_BUDGET')
            del p[k]
            self.assertEqual(qc.probe(running(),p,100),'STOP_BUDGET')
        self.assertEqual(qc.probe(running(),{},100),'STOP_BUDGET')

    def test_stopped_and_review_are_sticky(self):
        for mode in ['review','paused','blocked','accepted']:
            s=running()
            s['mode']=mode
            self.assertEqual(qc.probe(s,policy(),100),'STOP_STAGE')
            with self.assertRaises(ValueError): qc.claim(s,100)

    @patch('builtins.print')
    def test_lease_and_resume(self,_):
        s=running()
        qc.claim(s,10)
        token=s['lease']['token']
        s['next_step']='resume checkpoint'
        self.assertEqual(qc.probe(s,policy(),11),'BUSY')
        with self.assertRaises(ValueError): qc.claim(s,11)
        s=json.loads(qc.dump(s))
        self.assertEqual(qc.probe(s,dict(policy(),verified_until=3000),2010),'READY')
        qc.claim(s,2010)
        self.assertEqual(s['current'],'M0-116')
        self.assertEqual(s['next_step'],'resume checkpoint')
        with self.assertRaises(ValueError): qc.owner(s,token,2011)

    @patch('builtins.print')
    def test_three_failures_no_infinite_retry(self,_):
        s=running()
        for i in range(3):
            qc.claim(s,100)
            qc.failed(s,'bug')
        qc.claim(s,101)
        self.assertEqual(s['current'],'M0-117')
        self.assertEqual(len(s['errors']['M0-116']),3)

    def test_no_cross_stage_or_early_review(self):
        s=running()
        s['mode']='review'
        with self.assertRaises(ValueError): qc.validate(s)
        s=running()
        s['done']['M8-PLAY']='skip'
        with self.assertRaises(ValueError): qc.validate(s)

    @patch('builtins.print')
    def test_approval_gate(self,_):
        s=running()
        for row in qc.tasks(s):
            qc.claim(s,5)
            with self.assertRaises(ValueError): qc.passed(s,row['id'],'')
            qc.passed(s,row['id'],'evidence')
        qc.validate(s)
        self.assertEqual((s['stage'],s['mode']),('M0','review'))
        with self.assertRaises(ValueError): qc.claim(s,7)

    def test_atomic_crash(self):
        with tempfile.TemporaryDirectory() as folder:
            p=Path(folder)/'state.json'
            qc.atomic(p,'{"rev":1}')
            with patch('qc.os.replace',side_effect=OSError):
                with self.assertRaises(OSError): qc.atomic(p,'bad')
            self.assertEqual(qc.read(p),{'rev':1})

    def test_missing_runner_is_not_success(self):
        with self.assertRaises(ValueError): qc.test_one('NO_SUCH_TEST')

    def test_no_remotes_and_valid_git(self):
        self.assertFalse(qc.git('remote'))
        qc.git('fsck','--no-dangling')
        self.assertTrue(qc.git('rev-parse','baseline-m0'))

    def test_godot_headless_isolated(self):
        engine=Path(os.environ.get('QUINCHIN_GODOT',str(Path(tempfile.gettempdir())/'Quinchin-4.8/Godot_v4.8-stable_win64_console.exe')))
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d)
            (folder/'project.godot').write_text('config_version=5\n[application]\nconfig/name="P0-Sandbox"\n')
            (folder/'check.gd').write_text('extends SceneTree\nfunc _init():\n\tprint("P0_ENGINE_OK")\n\tquit(0)\n')
            p=subprocess.run([str(engine),'--headless','--path',d,'--log-file',str(folder/'run.log'),'--script','check.gd'],
                 cwd=d,timeout=25,capture_output=True,encoding='utf-8',errors='replace',
                 env=dict(os.environ,APPDATA=d))
            self.assertEqual(p.returncode,0,p.stderr)
            self.assertIn('4.8.stable',p.stdout)
            self.assertIn('P0_ENGINE_OK',p.stdout)
            self.assertNotIn('SCRIPT ERROR',p.stderr)

class Integration(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory(ignore_cleanup_errors=True)
        self.addCleanup(tmp.cleanup)
        self.r=Path(tmp.name)
        for f in ['Tools/qc.py','Tools/catalog.py','Docs/automation.json','Quinchin_240.md','.gitignore']:
            (self.r/f).parent.mkdir(exist_ok=True)
            shutil.copyfile(ROOT/f,self.r/f)
        (self.r/'.p0').mkdir()
        self.git('init','-b','main')
        self.git('add','--','Quinchin_240.md','Tools','Docs','.gitignore')
        self.git('commit','-m','fixture')
        self.call('init')
        self.state=self.r/'RESUME.json'
        s=qc.read(self.state)
        s.update(mode='review',done=running()['done'])
        qc.atomic(self.state,qc.dump(s))

    def git(self,*args):
        return subprocess.check_output(['git','-c','user.name=Fixture','-c','user.email=test@local.invalid',
            '--git-dir=.p0/history.git','--work-tree=.',*args],cwd=self.r,text=True,stderr=subprocess.STDOUT)

    def call(self,*args,ok=True):
        p=subprocess.run([sys.executable,'-B','Tools/qc.py',*args],cwd=self.r,capture_output=True,
                         encoding='utf-8',errors='replace',timeout=25,env=dict(os.environ,PYTHONUTF8='1'))
        self.assertEqual(p.returncode==0,ok,p.stdout+p.stderr)
        return p.stdout.strip()

    def test_real_git_recovery_and_reopen(self):
        self.call('open','--confirm','M1','--note','wrong',ok=False)
        self.call('open','--confirm','P0','--note','fixture')
        self.call('claim','--scheduled',ok=False)
        token=self.call('claim').split()[1]
        self.call('note','--token',token,'--note','next exact step')
        self.assertIn('next exact step',self.call('status'))
        self.call('claim',ok=False)
        self.call('pause')
        self.call('claim',ok=False)
        self.call('resume','--confirm','M0')
        token=self.call('claim').split()[1]
        (self.r/'Tests').mkdir()
        test=self.r/'Tests/M0-116.py'
        test.write_text('print("PASS M0-116")\nraise SystemExit(1)\n')
        self.call('check','--token',token,'--note','test',ok=False)
        self.assertNotIn('M0-116',qc.read(self.state)['done'])
        token=self.call('claim').split()[1]
        test.write_text('print("PASS M0-116")\n')
        self.call('check','--token',token,'--note','test')
        dst=Path(self.call('restore','--ref','HEAD'))
        self.assertEqual((dst/'RESUME.json').read_bytes(),self.state.read_bytes())
        self.assertIn('M0-116',qc.read(dst/'RESUME.json')['done'])
        self.assertIn('check M0-116',self.git('log','--oneline'))
        self.assertEqual(self.call('probe'),'STOP_BUDGET')

    def test_stop_on_incomplete_git_transaction(self):
        self.call('open','--confirm','P0','--note','fixture')
        token=self.call('claim').split()[1]
        (self.r/'Tests').mkdir()
        (self.r/'Tests/M0-116.py').write_text('print("PASS M0-116")\n')
        self.call('check','--token',token,'--note','fixture','--files','Docs/delayed.md',ok=False)
        self.assertEqual(self.call('probe'),'STOP_PENDING')
        self.call('claim',ok=False)
        (self.r/'Docs/delayed.md').write_text('recovered')
        self.call('finish')
        self.assertEqual(self.call('probe'),'STOP_BUDGET')
        self.assertEqual(self.git('show','HEAD:Docs/delayed.md'),'recovered')

    def test_unrelated_changes_prevent_checkpoint(self):
        (self.r/'Tools/extra.py').write_text('unrelated')
        self.call('open','--confirm','P0','--note','fixture',ok=False)
        self.assertEqual(qc.read(self.state)['stage'],'P0')

    def test_corrupt_state_fails_closed(self):
        self.state.write_text('{')
        self.call('probe',ok=False)
        self.call('claim',ok=False)
        self.assertEqual(self.state.read_text(),'{')

if __name__=='__main__':
    unittest.main()

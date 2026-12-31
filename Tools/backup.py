"""Export the local repository only after checking a fresh Windows recovery."""
import pathlib
import tempfile
import subprocess
import sys
import zipfile
import qc

def backup():
    root=qc.R
    qc.require(not qc.git('status','--porcelain'),'Cần checkpoint trước khi sao lưu')
    (root/'Build').mkdir(exist_ok=True)
    release=root/'Build/Quinchin-P0.zip'
    qc.require(not release.exists(),'Tệp sao lưu đã tồn tại')
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as fld:
        dst=pathlib.Path(fld)/'clean'
        dst.mkdir()
        (dst/'.p0').mkdir()
        bundle=dst.parent/'Quinchin-P0.bundle'
        qc.git('bundle','create',str(bundle),'--all')
        qc.git('bundle','verify',str(bundle))
        def git(*args):
            return subprocess.check_output(['git','-c','core.autocrlf=false','--git-dir=.p0/history.git','--work-tree=.',*args],cwd=dst)
        git('init','-b','main')
        git('fetch',str(bundle),'refs/heads/main:refs/remotes/backup/main','--tags')
        git('switch','-C','main','refs/remotes/backup/main')
        files=git('ls-files','-z').decode().strip(chr(0)).split(chr(0))
        diff=[f for f in files if (dst/f).read_bytes()!=(root/f).read_bytes()]
        print('files',len(files),'differences',diff)
        print('HEAD',git('rev-parse','HEAD'))
        qc.require(not diff and not git('status','--porcelain'),'Khôi phục không khớp')
        for op in ('status','probe'):
            print(subprocess.check_output([sys.executable,'-B','Tools/qc.py',op],cwd=dst).decode())
        with zipfile.ZipFile(release,'x',compression=zipfile.ZIP_DEFLATED) as z:
            z.write(bundle,bundle.name)
            for f in ['Docs/P0.md','Docs/P0-tests.txt','PROGRESS.md','TEST_REPORT.md','ROADMAP.md']:
                z.write(dst/f,pathlib.Path(f).name)
        with zipfile.ZipFile(release) as z:
            qc.require(z.testzip() is None and z.read(bundle.name)==bundle.read_bytes(),'ZIP error')
        print(release,release.stat().st_size)

if __name__=='__main__':
    with qc.lock():
        backup()

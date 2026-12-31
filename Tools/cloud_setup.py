"""Initialize an isolated P0 ledger once, from a clean Quinchin P0.5 checkout."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
BASE_TREE = 'a9add0a606b7cedab58ecd4d9334a3c7e3ad3a22'
SOURCE_TREE = 'c706de5c4c5aba3405cbaf640b98060a0121dbd9'
EXTRAS = ['README.md', 'Tools/cloud_setup.py', 'Tests/test_cloud_setup.py']


def setup():
    ledger = ROOT / '.p0'
    dest = ledger / 'history.git'
    if dest.exists():
        print('Existing P0 ledger left untouched.')
        return
    state = json.loads((ROOT / 'RESUME.json').read_text(encoding='utf-8'))
    if state['stage'] != 'P0' or state['mode'] != 'review' or (ledger/'pending.json').exists():
        raise SystemExit('Only a clean P0 review snapshot is supported.')
    ledger.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ledger) as td:
        repo = Path(td) / 'history.git'
        env = {k:v for k,v in os.environ.items() if not k.startswith('GIT_')}
        def git(*args):
            return subprocess.check_output([
                'git','--git-dir='+str(repo),'--work-tree='+str(ROOT),
                '-c','core.autocrlf=false','-c','core.filemode=false',
                '-c','user.name=Quinchin Local','-c','user.email=quinchin@local.invalid',
                *args], env=env, cwd=ROOT, text=True).strip()

        def snapshot(expected, name, paths):
            git('add','--',*paths)
            tree=git('write-tree')
            if expected and tree != expected:
                raise SystemExit('Snapshot mismatch: '+name+'. No ledger installed.')
            git('commit','-m',name)

        git('init','-b','main')
        snapshot(BASE_TREE,'Verified baseline content',
                 ['Game','Tools/paint.cjs','Quinchin_240.md','Quinchin_240.html'])
        git('tag','baseline-m0')
        snapshot(SOURCE_TREE,'Verified P0.5 source snapshot',
                 ['.gitattributes','.gitignore','AGENTS.md','ART_BIBLE.md','BUGS.md',
                  'CHANGELOG.md','DECISIONS.md','Docs','PROGRESS.md','RESUME.json',
                  'ROADMAP.md','TASKS.json','TEST_REPORT.md','Tests','Tools',
                  ':(exclude)Tools/cloud_setup.py',':(exclude)Tests/test_cloud_setup.py'])
        snapshot(None,'Cloud onboarding', EXTRAS)
        if git('status','--porcelain') or git('remote'):
            raise SystemExit('Unexpected files or remote detected. No ledger installed.')
        git('fsck','--no-dangling')
        repo.rename(dest)
    print('Local P0 ledger ready. No network or scheduled actions.')


if __name__ == '__main__':
    setup()

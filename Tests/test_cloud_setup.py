"""Run on a clean source export. The tests never write to the active ledger."""
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import zipfile

ROOT=Path(__file__).resolve().parents[1]


class CloudSetup(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.copy=Path(tmp.name)/'source'
        archive=self.copy.parent/'src.zip'
        subprocess.run(['git','--git-dir=.p0/history.git','--work-tree=.',
                        'archive','--format=zip','--output='+str(archive),'HEAD'],
                       cwd=ROOT, check=True)
        with zipfile.ZipFile(archive) as z:
            z.extractall(self.copy)

    def run_copy(self,*args,ok=True):
        p=subprocess.run([sys.executable,'-B',*args],cwd=self.copy,timeout=45,
                         capture_output=True,text=True,encoding='utf-8',errors='replace')
        self.assertEqual(p.returncode==0,ok,p.stdout+p.stderr)
        return p.stdout+p.stderr

    def test_fresh_and_repeat(self):
        self.run_copy('Tools/cloud_setup.py')
        self.assertIn('P0 review',self.run_copy('Tools/qc.py','status'))
        self.assertIn('STOP_STAGE',self.run_copy('Tools/qc.py','probe'))
        head=self.run_copy('Tools/qc.py','log')
        self.run_copy('Tools/cloud_setup.py')
        self.assertEqual(head,self.run_copy('Tools/qc.py','log'))

    def test_partial_copy(self):
        (self.copy/'Game/project.godot').write_text('incomplete')
        self.assertIn('Snapshot mismatch',self.run_copy('Tools/cloud_setup.py',ok=False))
        self.assertFalse((self.copy/'.p0/history.git').exists())


if __name__=='__main__':
    unittest.main()

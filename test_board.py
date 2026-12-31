import json
from pathlib import Path
import unittest
from unittest.mock import patch
import board

A, B = "acc1", "acc2"
X, Y = "M0-231", "M0-232"
def claim(b, who, task):
    return board.propose(b, who, "claim", session="run001", id=task)

class TestQueue(unittest.TestCase):
    def setUp(self):
        self.init = dict(schema=1,serial=0,snapshot=None,receipts=[],jobs={},phase="locked")
        self.base = dict(commit="a"*40,queue=[X,Y,"M0-233","M0-235"],
                         covered=["M0-116","M0-117"], revision=75,tree="e"*40)
        with patch.object(board,"snapshot",return_value=self.base):
            one = board.propose(self.init,A,"verify")
            two = board.propose(one,B,"verify")
            self.ready = board.propose(two,A,"open")
        self.one = claim(self.ready,A,X)

    def test_locked(self):
        self.assertRaises(ValueError,claim,self.init,A,X)
        self.assertRaises(ValueError,board.propose,self.init,A,"open")

    def test_mismatch(self):
        with patch.object(board,"snapshot",side_effect=[self.base,dict(self.base,revision=76)]):
            one = board.propose(self.init,A,"verify")
            self.assertRaises(ValueError,board.propose,one,B,"verify")

    def test_collision(self):
        self.assertRaises(ValueError,claim,self.one,B,X)
        self.assertRaises(ValueError,claim,self.one,A,Y)
        two = claim(self.one,B,Y)
        self.assertEqual(two["jobs"][A],self.one["jobs"][A])
        self.assertRaises(ValueError,board.propose,two,A,"seal")

    def test_dependencies(self):
        self.ready["snapshot"]["queue"] = ["M0-233","M0-235"]
        self.assertRaises(ValueError,claim,self.ready,B,"M0-233")
        single = claim(self.ready,A,"M0-235")
        self.assertRaises(ValueError,claim,single,B,"M0-233")

    def test_scope(self):
        for f in ["Game/features/M0-231/../project.godot","RESUME.json","Tests/M0-232/a.py",
                  "Tests/M0-231/.env","Tests/M0-231/..\\x"]:
            self.assertFalse(board.allowed(X,f))

    @patch.object(board,"inventory")
    def test_save_submit(self,inv):
        req = dict(branch=self.one["jobs"][A]["branch"],previous="a"*40,
                   commit="b"*40,files=["Game/features/M0-231/start.gd"],
                   base_root="base",work_root="work",work_tree="f"*40)
        inv.side_effect = lambda root,t: {} if root=="base" else dict.fromkeys(req["files"],"file")
        saved = board.propose(self.one,A,"save",**req)
        self.assertRaises(ValueError,board.propose,saved,A,"save",**req)
        self.assertRaises(ValueError,board.propose,self.one,A,"submit",**req)
        req.update(previous="b"*40,commit="c"*40)
        req["files"].append("Tests/M0-231/test.gd")
        done = board.propose(saved,A,"submit",**req)
        self.assertRaises(ValueError,board.propose,done,B,"seal")
        sealed = board.propose(done,A,"seal")
        self.assertRaises(ValueError,claim,sealed,B,Y)
        archived = board.propose(sealed,A,"archive",report_commit="d"*40)
        self.assertEqual(archived["phase"],"locked")

    def test_blob(self):
        self.assertEqual(board.git_id(b"blob",b"").hex(),"e69de29bb2d1d6434b8b29ae775ad8c2e48c5391")

    @patch.object(board,"inventory")
    def test_queue_while_other_offline(self,inv):
        self.one["snapshot"]["queue"].append("M0-138")
        self.one["snapshot"]["covered"].append("M0-137")
        both = claim(self.one,B,Y)
        files = ["Game/features/M0-232/name.gd","Tests/M0-232/test.gd"]
        inv.side_effect = [{},dict.fromkeys(files,"file")]
        saved = board.propose(both,B,"submit",branch=both["jobs"][B]["branch"],
            previous="a"*40,commit="c"*40,files=files,base_root="base",work_root="work",work_tree="f"*40)
        self.assertEqual(board.next_task(saved,B),"M0-138")
        self.assertIsNone(board.next_task(saved,A))
        self.assertEqual(saved["jobs"][Y]["owner"],B)
        self.assertRaises(ValueError,board.propose,saved,A,"invalidate")

    def test_stale_base(self):
        closed = board.propose(self.ready,A,"invalidate")
        self.assertIsNone(board.next_task(closed,B))
        self.assertRaises(ValueError,board.propose,closed,A,"open")

    @patch.object(board,"inventory")
    def test_undeclared_change(self,inv):
        f = "Game/features/M0-231/start.gd"
        inv.side_effect = [{},{f:"x","RESUME.json":"y"}]
        self.assertRaises(ValueError,board.propose,self.one,A,"save",
            branch=self.one["jobs"][A]["branch"],previous="a"*40,commit="c"*40,
            files=[f],base_root="base",work_root="work",work_tree="f"*40)

    def test_export(self):
        from tempfile import TemporaryDirectory
        with TemporaryDirectory() as d:
            root = Path(d)
            (root/"Quinchin_240.md").write_bytes(b"fixture")
            tasks = [{"id":f"M0-{n:03}"} for n in range(1,241)]
            (root/"TASKS.json").write_text(json.dumps(dict(revision=75,tasks=tasks)))
            s = dict(stage="M0",mode="working",lease=None,current=None,revision=75,
                     catalog=board.CAT,done=["M0-001"],technical=["M0-002"],errors={"M0-003":[1,2,3]})
            (root/"RESUME.json").write_text(json.dumps(s))
            tree = board.tree_id(root).hex()
            with patch.object(board,"DESIGN",board.digest(b"fixture")):
                self.assertEqual(board.snapshot(root,"a"*40,tree)["queue"][0],"M0-004")
                (root/"extra").write_bytes(b"x")
                self.assertRaises(ValueError,board.snapshot,root,"a"*40,tree)

if __name__ == "__main__":
    unittest.main()

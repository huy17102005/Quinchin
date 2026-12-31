"""Offline proposals only. Commit through expected_sha, then verify the winning head."""
import copy
import hashlib
import json
import re
import sys
from pathlib import Path

CAT = "ac4c31a778649e8f999e8b3ababb89ad54bb6409c61def8ba2d466c6fdd98c39"
DESIGN = "237b3340a05b4f675e9b1e666e967894a3c55952629dcb83b42b67bd1c23ca86"
# Independent modules after review. Other tasks require exclusive integration.
DEPS = {"M0-138":["M0-137"], "M0-231":["M0-116","M0-117"],
        "M0-232":["M0-116"], "M0-233":["M0-232"],
        "M0-234":["M0-233","M0-231"], "M1-040":[], "M1-042":[],
        "M1-045":["M1-042"],
        "M2-043":["M1-042"], "M2-046":["M1-045"], "M2-048":["M1-042"],
        "M2-052":[], "M2-054":["M2-052"], "M2-055":["M2-054"],
        "M2-085":[], "M2-086":["M2-085"], "M2-089":["M2-088"],
        "M3-001":[], "M3-002":["M3-001"], "M3-003":["M3-001"],
        "M3-101":[], "M3-144":["M3-143"], "M3-192":["M3-191"],
        "M4-017":[], "M4-020":["M4-017"], "M4-069":[],
        "M4-070":["M4-069"], "M4-079":["M4-017"], "M4-185":["M4-017"],
        "M5-050":["M2-049"], "M5-059":[], "M5-061":["M5-059"],
        "M5-066":[], "M5-067":["M5-066"], "M5-093":["M2-092"],
        "M6-096":["M1-045"], "M6-097":["M3-003"], "M6-108":[],
        "M6-109":["M6-108"], "M6-220":[], "M6-222":["M6-220","M6-221"],
        "M7-031":["M3-008"], "M7-150":["M3-143"], "M7-214":[],
        "M7-223":[], "M7-224":["M7-223"], "M8-120":["M0-116"],
        "M8-121":["M0-117"], "M8-126":[], "M8-127":[]}

def check(ok):
    if not ok:
        raise ValueError("Blocked: check snapshot, ownership, scope, dependencies and phase")

def oid(s):
    return isinstance(s,str) and re.fullmatch("[0-9a-f]{40}",s) and s != "0"*40

def digest(data):
    return hashlib.sha256(data).hexdigest()

def git_id(kind, data):
    return hashlib.sha1(kind + b" " + str(len(data)).encode() + b"\0" + data).digest()

def tree_id(root):
    # Portable exports are regular 100644 files only. Other modes fail closed.
    entries = []
    for p in root.iterdir():
        check(not p.is_symlink() and (p.is_dir() or p.is_file()))
        name = p.name.encode()
        if p.is_dir():
            entries.append((name+b"/", b"40000 "+name+b"\0"+tree_id(p)))
        else:
            entries.append((name, b"100644 "+name+b"\0"+git_id(b"blob",p.read_bytes())))
    return git_id(b"tree", b"".join(v for _,v in sorted(entries)))

def inventory(root,tree):
    root = Path(root)
    check(oid(tree) and root.is_dir() and not root.is_symlink())
    listing = {}
    for p in sorted(root.rglob("*")):
        name = p.relative_to(root).as_posix()
        check(not p.is_symlink() and p.name not in (".p0",".git",".godot",".env"))
        if p.is_file():
            listing[name] = digest(p.read_bytes())
    check(len({p.casefold() for p in listing}) == len(listing))
    check(tree_id(root).hex() == tree)
    return listing

def snapshot(root, commit, tree):
    """Read a clean isolated export, with no Git, cache or untracked files."""
    root = Path(root)
    check(oid(commit))
    listing = inventory(root,tree)
    check(listing["Quinchin_240.md"] == DESIGN)
    s = json.loads((root/"RESUME.json").read_bytes())
    t = json.loads((root/"TASKS.json").read_bytes())
    check(s["catalog"] == CAT and not s["lease"] and not s["current"] and s["revision"] > 74)
    check(s["mode"] == "working" and s["revision"] == t["revision"])
    ids = [i["id"] for i in t["tasks"] if re.fullmatch(r"M[0-8]-\d{3}",i["id"])]
    check(len(set(ids)) == len(ids) == 240)
    covered = sorted(set(s["done"]) | set(s.get("technical",[])))
    return dict(commit=commit,tree=tree,manifest=digest(json.dumps(listing,sort_keys=True).encode()),
                count=len(listing),revision=s["revision"],stage=s["stage"],covered=covered,
                queue=[i for i in ids if i.startswith(s["stage"]+"-") and i not in covered
                       and len(s["errors"].get(i,[])) < 3])

def allowed(task, name):
    if not isinstance(name,str) or not re.fullmatch(r"[A-Za-z0-9_./-]+",name):
        return False
    return (not any(not p or p.startswith(".") or p.endswith(".") for p in name.split("/"))
            and name.startswith(("Game/features/"+task+"/","Tests/"+task+"/")))

def next_task(b, actor):
    jobs, base = b["jobs"], b["snapshot"]
    if (actor not in ("acc1","acc2") or b["phase"] != "ready" or
            b["receipts"] != ["acc1","acc2"] or not base or actor in jobs):
        return None
    for i in base["queue"]:
        if i not in DEPS:
            if actor == "acc1" and not jobs:
                return i
        elif (set(DEPS[i]) <= set(base["covered"])
              and all(j["id"] in DEPS and j["id"] != i for j in jobs.values())):
            return i
    return None

def propose(old, actor, op, **arg):
    b = copy.deepcopy(old)
    check(actor in ("acc1","acc2") and b["schema"] == 1)
    jobs, base = b["jobs"], b["snapshot"]
    if op == "verify":
        fresh = snapshot(**arg)
        check(not jobs and b["phase"] in ("locked","checking"))
        if b["phase"] == "locked":
            check(actor == "acc1" and (not base or fresh["revision"] > base["revision"]))
            b.update(snapshot=fresh,receipts=["acc1"],phase="checking")
        else:
            check(actor == "acc2" and fresh == base)
            b.update(receipts=["acc1","acc2"],phase="verified")
    elif op == "invalidate":
        check(actor == "acc1" and not jobs and b["phase"] in ("checking","verified","ready"))
        b.update(phase="locked",receipts=[],snapshot=None)
    elif op == "open":
        check(actor == "acc1" and b["phase"] == "verified" and b["receipts"] == ["acc1","acc2"])
        check(snapshot(**arg) == base)
        b["phase"] = "ready"
    elif op == "seal":
        check(actor == "acc1" and b["phase"] == "ready" and jobs
              and all(j["state"] == "submitted" for j in jobs.values()))
        b["phase"] = "integrating"
    elif op == "archive":
        check(actor == "acc1" and b["phase"] == "integrating" and oid(arg["report_commit"]))
        b.update(phase="locked",jobs={},receipts=[],last_report=arg["report_commit"])
    else:
        check(b["phase"] == "ready" and b["receipts"] == ["acc1","acc2"] and base)
        if op == "claim":
            check(actor not in jobs and re.fullmatch("[a-z0-9-]{6,48}",arg["session"]))
            task = next_task(b,actor)
            check(task and task == arg["id"])
            jobs[actor] = dict(id=task,state="working",branch=f"ai/{actor}/{task}/{arg['session']}",
                               commit=base["commit"])
        else:
            j = jobs[actor]
            check(j["state"] == "working" and j["branch"] == arg["branch"]
                  and j["commit"] == arg["previous"] and oid(arg["commit"]))
            check(op in ("save","submit") and arg["commit"] != base["commit"])
            before = inventory(arg["base_root"],base["tree"])
            after = inventory(arg["work_root"],arg["work_tree"])
            files = sorted(k for k in before.keys() | after.keys() if before.get(k) != after.get(k))
            check(set(before) <= set(after) and files == sorted(arg["files"]))
            check(isinstance(files,list) and files and all(allowed(j["id"],f) for f in files))
            if op == "submit":
                check(any(f.startswith("Tests/") for f in files) and any(f.startswith("Game/") for f in files))
                j["state"] = "submitted"
            j.update(commit=arg["commit"],files=sorted(files))
            if op == "submit":
                j["owner"] = actor
                jobs[j["id"]] = jobs.pop(actor)
    b["serial"] += 1
    return b

if __name__ == "__main__":
    if len(sys.argv) == 4 and sys.argv[3] == "next":
        print(next_task(json.loads(Path(sys.argv[1]).read_bytes()),sys.argv[2]) or "WAIT")
        sys.exit()
    # python -B board.py board.json acc1 claim request.json
    path,actor,op,request = sys.argv[1:]
    print(json.dumps(propose(json.loads(Path(path).read_bytes()), actor, op,
                             **json.loads(Path(request).read_bytes())),indent=2))

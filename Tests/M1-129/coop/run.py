"""Python 3 standard library. GODOT points to Godot 4.8."""
import os, sys, shutil, tempfile, subprocess, argparse, time
from pathlib import Path

here = Path(__file__).resolve().parent
work = Path(tempfile.mkdtemp(prefix="quinchin-pair-"))
game = work / "Game"
feature = Path("features/M1-129/coop")
shutil.copytree(here.parents[2] / "Game" / feature, game / feature)
for f in here.iterdir():
    if f.suffix in (".gd", ".tscn"):
        shutil.copyfile(f, game / f.name)
config = """config_version=5
[application]
config/name="QuinchinCoopLab"
run/main_scene="res://Farm.tscn"
[display]
window/size/viewport_width=960
window/size/viewport_height=540
[rendering]
renderer/rendering_method="gl_compatibility"
"""
if sys.platform == "darwin":
    config += '[network]\ntls/certificate_bundle_override="/etc/ssl/cert.pem"\n'
(game / "project.godot").write_text(config, encoding="utf8")
engine = os.getenv("GODOT","godot")
base = [engine,"--path",str(game),"--audio-driver","Dummy"]
def launch(args, role="unit", gui=False):
    home = work / role
    home.mkdir(exist_ok=True)
    return subprocess.Popen(base + ([] if gui else ["--headless"]) + args, cwd=game,
        env=dict(os.environ,HOME=str(home),XDG_DATA_HOME=str(home),APPDATA=str(home)),
        stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)

def finish(p, expect="", timeout=60):
    try:
        out = p.communicate(timeout=timeout)[0]
    except subprocess.TimeoutExpired:
        p.kill()
        raise RuntimeError(p.communicate()[0][-1400:] + " TIMEOUT")
    print(out[-1800:],flush=True)
    if p.returncode or "ERROR:" in out or expect not in out:
        raise SystemExit(f"Godot exit {p.returncode}, expected {expect}")

def stop_test():
    p = launch(["-s","crash.gd"],"restart")
    try:
        end = time.monotonic() + 15
        while not (game / "stop.ready").exists():
            if p.poll() is not None or time.monotonic() > end:
                raise RuntimeError("Stop marker missing")
            time.sleep(0.02)
    finally:
        if p.poll() is None:
            p.kill()
        p.communicate(timeout=5)
    finish(launch(["-s","crash.gd","--","restart"],"restart"),"PASS restart")

def pair(first, net=False):
    mode = "enet" if net else "files"
    port = 0
    if net:
        import socket
        with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as sock:
            sock.bind(("127.0.0.1",0))
            port = sock.getsockname()[1]
    key = mode + first
    folder = game / key
    folder.mkdir()
    jobs = []
    def start(role, who):
        p = launch(["-s","pair.gd","--",role,key,mode,who,str(port)],key+role)
        jobs.append(p)
        return p
    try:
        h = start("host",first)
        second = "fern" if first=="poppy" else "poppy"
        g = start("guest",second)
        if net:
            end = time.monotonic()+15
            while not (folder/"guest_joined").exists():
                if time.monotonic()>end or h.poll() is not None or g.poll() is not None:
                    raise RuntimeError("join failed")
                time.sleep(.03)
            finish(start("third",second),"PASS third",10)
        finish(h,"PASS pair",30)
        finish(g,"PASS pair",30)
    finally:
        for p in jobs:
            if p.poll() is None:
                p.kill()
                print(p.communicate(timeout=5)[0][-1000:])

def main():
    print(work,flush=True)
    args = sys.argv[1:]
    if "--enet" in args:
        pair("poppy", True)
        pair("fern", True)
    elif "--play" in args:
        finish(launch(["--"]+[a for a in args if a!="--play"],gui=True),timeout=None)
    else:
        finish(launch(["-s","suite.gd","--"]+args),"PASS suite")
        if not args or "16" in args:
            stop_test()
        if not args or "18" in args or "19" in args:
            pair("poppy")
            pair("fern")

if __name__ == "__main__":
    main()

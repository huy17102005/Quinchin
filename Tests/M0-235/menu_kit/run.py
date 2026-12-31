"""Run all checks, a specific numbered test, a demo or GL captures."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import sys

parser = argparse.ArgumentParser()
parser.add_argument('parts', nargs='*', type=int)
mode = parser.add_mutually_exclusive_group()
mode.add_argument('--demo', action='store_true')
mode.add_argument('--render', action='store_true')
args = parser.parse_args()
if any(p not in range(1, 7) for p in args.parts):
    parser.error('Choose 1 to 6')
here = Path(__file__).resolve().parent
tmp = Path(tempfile.mkdtemp(prefix='quinchin-menu-'))
game = tmp / 'Game'
src = Path('features/M0-235/menu_kit')
shutil.copytree(here.parents[2] / 'Game' / src, game / src)
for file in [*here.glob('*.gd'), here / 'Demo.tscn']:
    shutil.copyfile(file, game / file.name)
config = (here / 'project.cfg').read_text(encoding='utf8')
if sys.platform == "darwin" and Path('/etc/ssl/cert.pem').exists():
    config += '\n[network]\ntls/certificate_bundle_override="/etc/ssl/cert.pem"\n'
(game / 'project.godot').write_text(config, encoding='utf8')
print(game, flush=True)
engine = os.environ.get('GODOT', 'godot')
version = subprocess.check_output([engine, '--version'], text=True)
if not version.startswith('4.8.'):
    raise SystemExit(version)
cmd = [engine, '--path', str(game), '--audio-driver', 'Dummy']
if args.demo:
    cmd += ['res://Demo.tscn']
elif args.render:
    cmd += ['--rendering-method', 'gl_compatibility', '--script', 'res://capture.gd']
else:
    cmd += ['--headless', '--script', 'res://suite.gd', '--', *map(str,args.parts)]
proc = subprocess.run(cmd, env=dict(os.environ, HOME=str(tmp)), cwd=game,
                      stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                      text=True, timeout=None if args.demo else 60)
print(proc.stdout)
if proc.returncode or 'ERROR:' in proc.stdout:
    raise SystemExit('Godot exit ' + str(proc.returncode))
if not args.demo and not args.render:
    for part in args.parts or range(1,7):
        if 'PASS part ' + str(part) not in proc.stdout:
            raise SystemExit('Missing test ' + str(part))
if args.render and len(list(game.glob('GL-*.png'))) != 4:
    raise SystemExit('Missing viewport')

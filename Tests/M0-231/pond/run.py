"""Run from a checkout with Python 3 and GODOT set to the Godot 4.8 executable."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[3]
engine = os.environ.get("GODOT", "godot")
version = subprocess.check_output([engine, "--version"], text=True).strip()
if not version.startswith("4.8."):
    sys.exit("Expected Godot 4.8, got " + version)
project = Path(tempfile.mkdtemp(prefix="quinchin-pond-"))
print(project, flush=True)
shutil.copytree(root / "Game/features/M0-231/pond", project / "features/M0-231/pond")
shutil.copyfile(Path(__file__).with_name("check.gd"), project / "check.gd")
(project / "project.godot").write_text("""config_version=5
[application]
config/name="PondTest"
[display]
window/size/viewport_width=1280
window/size/viewport_height=720
[rendering]
renderer/rendering_method="gl_compatibility"
""", encoding="utf-8")
if sys.platform == "darwin" and Path("/etc/ssl/cert.pem").is_file():
    # Use the system PEM bundle when Keychain is unavailable in a sandbox.
    with (project / "project.godot").open("a") as config:
        config.write('[network]\ntls/certificate_bundle_override="/etc/ssl/cert.pem"\n')
cmd = [engine, "--path", str(project), "--audio-driver", "Dummy",
       "--log-file", str(project / "test.log"), "--script", "res://check.gd"]
if "--render" not in sys.argv:
    cmd.append("--headless")
result = subprocess.run(cmd, cwd=project, env=dict(os.environ, HOME=str(project)),
                        capture_output=True, text=True, timeout=45)
print("exit", result.returncode, result.stdout, result.stderr)
if result.returncode or "ERROR:" in result.stderr or "PASS previews" not in result.stdout:
    sys.exit(1)

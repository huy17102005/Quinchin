"""Standalone P0.5 sample. No repository, credentials or network required.

Run with Python 3.10+, Godot 4.8 stable and its Windows x64 export template.
Set GODOT_BIN or pass the absolute editor path as the first argument.
"""
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import tempfile


def require(ok, reason):
    if not ok:
        raise RuntimeError(reason)


def smoke():
    editor = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("GODOT_BIN", "godot")
    found = shutil.which(editor)
    require(found, "Godot editor not found")
    engine = Path(found).resolve()
    with tempfile.TemporaryDirectory(prefix="godot-probe-") as td:
        root = Path(td)
        src = root / "sample"
        src.mkdir()
        env = dict(os.environ, GODOT_PROBE=str(root / "proof.txt"))

        def run(executable, label, *args):
            log = root / (label + ".log")
            result = subprocess.run(
                [str(executable), "--headless", "--log-file", str(log), *args],
                cwd=root, env=env, timeout=120,
                text=True, encoding="utf-8", errors="replace", capture_output=True,
            )
            out = result.stdout + result.stderr
            if log.exists():
                out += log.read_text(encoding="utf-8", errors="replace")
            require(result.returncode == 0 and "ERROR:" not in out,
                    label + " failed " + out[-1600:])
            return result.stdout.strip()

        version = run(engine, "version", "--version")
        require(version.startswith("4.8.stable."), "Unexpected editor " + version)
        (src / "project.godot").write_text('''config_version=5
[application]
config/name="IsolatedProbe"
run/main_scene="res://main.tscn"
[rendering]
renderer/rendering_method="gl_compatibility"
''', encoding="utf-8")
        (src / "main.tscn").write_text('''[gd_scene load_steps=2 format=3]
[ext_resource type="Script" path="res://probe.gd" id="1"]
[node name="Probe" type="Node2D"]
script = ExtResource("1")
''', encoding="utf-8")
        (src / "probe.gd").write_text('''extends Node2D
func _ready():
    for i in range(12):
        await get_tree().physics_frame
        position += Vector2(3, 2)
    var file = FileAccess.open(OS.get_environment("GODOT_PROBE"), FileAccess.WRITE)
    if not file or position != Vector2(36, 24):
        get_tree().quit(1)
        return
    file.store_string("Đã đi 12 bước")
    file.close()
    get_tree().quit(0)
''', encoding="utf-8")
        (src / "export_presets.cfg").write_text('''[preset.0]
name="Windows"
platform="Windows Desktop"
runnable=true
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="../probe.exe"
[preset.0.options]
binary_format/architecture="x86_64"
binary_format/embed_pck=false
application/modify_resources=false
''', encoding="utf-8")

        def launch(executable, label, *args):
            proof = root / (label + ".txt")
            env["GODOT_PROBE"] = str(proof)
            run(executable, label, *args)
            require(proof.read_text(encoding="utf-8") == "Đã đi 12 bước", label)

        run(engine, "import", "--path", str(src), "--import")
        launch(engine, "source", "--path", str(src))
        exe = root / "probe.exe"
        pack = root / "probe.pck"
        run(engine, "build", "--path", str(src), "--export-release", "Windows", str(exe))
        with exe.open("rb") as f:
            require(f.read(2) == b"MZ", "Expected Windows output")
            f.seek(60)
            f.seek(int.from_bytes(f.read(4), "little"))
            require(f.read(6) == b"PE\x00\x00\x64\x86", "Expected x64 output")
        require(pack.stat().st_size > 0, "Missing pack")
        launch(engine, "pack", "--main-pack", str(pack))
        if os.name == "nt":
            launch(exe, "release")
        print(json.dumps(dict(host=platform.system(), arch=platform.machine(), godot=version,
                              scene_steps=12, pack_run=True, windows_x64=True,
                              exe_bytes=exe.stat().st_size, pck_bytes=pack.stat().st_size,
                              windows_exe_run=os.name == "nt"), indent=2))


if __name__ == "__main__":
    smoke()

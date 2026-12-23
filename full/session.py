"""Build a private desktop profile from the pinned source. Never run its installer."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

base = Path(__file__).resolve().parents[1]
profile = Path.home() / ".local/share/yomibana-full"
source = base / "engine"
marker = ".yomibana-full-v1"
os.umask(0o077)


def prepare():
    if os.path.lexists(profile):
        if profile.is_symlink() or not (profile / marker).is_file():
            sys.exit(f"Каталог занят: {profile}")
        return
    with tempfile.TemporaryDirectory(dir=profile.parent) as tmp:
        root = Path(tmp) / "home"
        cfg = root / ".config"
        for name in ("niri", "quickshell", "kitty", "fastfetch", "btop", "foot", "alacritty"):
            shutil.copytree(source / ".config" / name, cfg / name, symlinks=True)
        for name in (".local/bin", ".local/share/fonts", ".local/share/icons", "Pictures/AngelOS"):
            shutil.copytree(source / name, root / name, symlinks=True)
        for name in (".cache", ".local/state/angelos", "Pictures/Screenshots", "Videos", "Downloads", "Documents"):
            (root / name).mkdir(parents=True, exist_ok=True)
        link = root / ".local/bin/angelos"
        link.symlink_to("../../.config/quickshell/angelos/bin/angelos")
        plugin = cfg / "angelos/plugins/yomibana"
        shutil.copytree(base / "full", plugin, ignore=shutil.ignore_patterns("*.py"))
        shutil.copytree(base / "desktop/art", plugin / "art")
        wall = str(profile / ".config/angelos/plugins/yomibana/art/sakura.png")
        settings = {
            "appearance": {"language":"ru","mode":"dark","flavor":"wallpaper","customAccent":"#f078ad",
                           "autoWallpaperColors":False,"opacity":0.9,"motion":"full"},
            "bar": {"startLabel":"Yomibana","startButtonStyle":"capsule","edge":"bottom"},
            "workspaces": {"switchFx":"soft","heartAnim":"sparkle","switchSpeed":1.06},
            "setup": {"complete":True,"gameAsked":True,"keyboardAsked":True,"telemetry":"no","introSeen":99},
            "wallpaper": {"fallback":wall,"transition":"dither","duration":460,"releaseMark":False,"releaseSeen":99},
            "plugins": {"autoCheck":False,"data":{"yomibana":{"chapter":"sakura"}}},
            "updates": {"autoCheck":False,"paperSeen":99},
            "game": {"enabled":False}, "quickshare":{"enabled":False},
            "system": {"phoneLink":False,"askpass":False},
            "desktop":{"initialized":True,"widgets":[{"uid":"yomibana-clock","screen":"","type":"plugin:yomibana","x":36,"y":32,"settings":{}}]}
        }
        (cfg / "angelos/settings.json").write_text(json.dumps(settings))
        niri = cfg / "niri"
        shutil.copyfile(niri / "config-plain.kdl", niri / "config.kdl")
        (niri / "cfg/autostart.kdl").write_text('spawn-at-startup "qs" "-c" "angelos" "-n"\n')
        (niri / "cfg/user.kdl").write_text('''binds {
    Mod+Y repeat=false { spawn "angelos" "ipc" "call" "angelos" "panel" "yomibana" ""; }
    Mod+Shift+Y repeat=false { spawn "angelos" "ipc" "call" "yomibana" "use" "next"; }
    Mod+Ctrl+Y repeat=false { spawn "angelos" "ipc" "call" "angelos" "widget" "plugin:yomibana" ""; }
    Mod+Shift+E repeat=false { quit; }
}
''')
        for path in list(niri.rglob("*.kdl")) + list((cfg / "fastfetch").glob("*.jsonc")):
            data = path.read_text().replace("@KB_LAYOUT@", "us,ru,ua").replace("@KB_OPTIONS@", "grp:alt_shift_toggle")
            # Inherit the private profile PATH instead of hardcoding a system PATH.
            data = "\n".join(line for line in data.splitlines() if not line.strip().startswith('PATH "'))+"\n"
            path.write_text(data.replace("@HOME@",str(profile)))
        subprocess.run(["niri","validate","-c",niri / "config.kdl"],check=True)
        (root / marker).touch()
        root.rename(profile)


def launch(mode):
    if os.getenv("YOMIBANA_FULL"):
        sys.exit("Сеанс Full уже запущен.")
    nested = bool(os.getenv("WAYLAND_DISPLAY") or os.getenv("DISPLAY"))
    if mode != "full-check" and nested != (mode == "full-preview"):
        sys.exit("full запускается из TTY, full-preview из графического сеанса.")
    prepare()
    kdl = profile / ".config/niri/config.kdl"
    if mode == "full-check":
        subprocess.run(["niri","validate","-c",kdl],check=True)
        print(profile)
        return
    runtime = Path(os.environ["XDG_RUNTIME_DIR"])
    display = os.getenv("WAYLAND_DISPLAY")
    if display:
        os.environ["WAYLAND_DISPLAY"] = str(runtime / display)
    private = runtime / "yomi-full"
    private.mkdir(mode=0o700,exist_ok=True)
    if private.is_symlink() or private.stat().st_uid != os.getuid():
        sys.exit("Недопустимый каталог сеанса")
    for key in ("NIRI_SOCKET","QS_CONFIG_PATH","QS_CONFIG_NAME","XDG_CONFIG_HOME","XDG_DATA_HOME","XDG_CACHE_HOME","XDG_STATE_HOME","KITTY_CONFIG_DIRECTORY"):
        os.environ.pop(key,None)
    os.environ.update(HOME=str(profile),XDG_RUNTIME_DIR=str(private),YOMIBANA_FULL="1",
                      PATH=str(profile / ".local/bin")+":"+os.environ["PATH"],
                      PIPEWIRE_RUNTIME_DIR=str(runtime),PULSE_SERVER="unix:"+str(runtime/"pulse/native"))
    os.chdir(profile)
    os.execlp("dbus-run-session","dbus-run-session","--","niri","-c",str(kdl))


if __name__ == "__main__":
    launch(sys.argv[1])

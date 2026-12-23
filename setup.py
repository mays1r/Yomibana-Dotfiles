"""Install Yomibana as a self-contained Pixel HOME. No system changes."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

source = Path(__file__).resolve().parent
engine = source / "engine"
profile = Path.home() / ".local/share/yomibana-pixel"
cli = Path.home() / ".local/bin/yomibana"
os.umask(0o077)


def stage(root):
    for name in ("niri", "quickshell", "kitty", "fastfetch", "btop", "foot", "alacritty",
                 "gtk-3.0", "gtk-4.0"):
        shutil.copytree(engine / ".config" / name, root / ".config" / name, symlinks=True)
    for name in (".local/bin", ".local/share/fonts", ".local/share/icons", "LICENSES"):
        shutil.copytree(engine / name, root / name, symlinks=True)
    for name in ("LICENSE", "THIRD-PARTY.md"):
        shutil.copyfile(engine / name, root / name)
    for version in ("gtk-3.0", "gtk-4.0"):
        gtk = root / ".config" / version
        bookmarks = ["Pictures", "Videos", "Documents", "Downloads", "Music", "Desktop", "Pictures/Screenshots"]
        (gtk / "bookmarks").write_text("".join(f"{(profile / name).as_uri()} {Path(name).name}\n" for name in bookmarks))
        ini = gtk / "settings.ini"
        ini.write_text(ini.read_text().replace("angelOS-Win10-dark", "pixora-dark").replace("We10XOS", "Adwaita"))
    albums = root / "Pictures/Yomi"
    shutil.copytree(engine / "Pictures/AngelOS", albums)
    shutil.copytree(source / "art", albums / "Schemes")
    shutil.copytree(source / "gallery", albums, dirs_exist_ok=True)
    rev = subprocess.run(["git", "-C", source, "rev-parse", "HEAD"], capture_output=True, text=True)
    (root / ".config/quickshell/angelos/.yomi-version").write_text(rev.stdout.strip() or "local")
    for name in (".cache", ".local/state/angelos", "Pictures/Screenshots", "Videos", "Downloads", "Desktop", "Music",
                 "Documents", ".config/angelos"):
        (root / name).mkdir(parents=True, exist_ok=True)
    (root / ".local/bin/angelos").symlink_to("../../.config/quickshell/angelos/bin/angelos")
    shutil.copy2(source / "bin/yomibana", root / "launch")
    (root / "launch").chmod(0o700)
    settings = {
        "appearance": {"language": "ru", "mode": "dark", "dayLook": "scheme", "flavor": "argent",
                       "opacity": 0.90, "motion": "full", "blur": True},
        "bar": {"edge": "bottom", "startLabel": "Yomi", "logoEmblem": "edition", "logoText": False},
        "power": {"eco": "off"},
        "settingsUi": {"look": "win11", "lookAsked": True, "skin": "classic"},
        "setup": {"complete": True, "gameAsked": True, "keyboardAsked": True,
                  "telemetry": "no", "introSeen": 99},
        "wallpaper": {"yomiFoldersReady": True, "dir": "~/Pictures/Yomi", "fallback": str(profile / "Pictures/Yomi/Schemes/argent.jpg"),
                      "releaseMark": False, "releaseSeen": 99},
        "plugins": {"autoCheck": False},
        "updates": {"autoCheck": False, "paperSeen": 99},
        "game": {"enabled": False}, "quickshare": {"enabled": False},
        "system": {"phoneLink": False, "askpass": False}
    }
    (root / ".config/angelos/settings.json").write_text(json.dumps(settings, indent=2))
    niri = root / ".config/niri"
    shutil.copyfile(niri / "config-plain.kdl", niri / "config.kdl")
    (niri / "cfg/autostart.kdl").write_text('spawn-at-startup "qs" "-c" "angelos" "-n"\n')
    for path in (niri / "cfg/input.kdl", niri / "cfg/misc.kdl", *(root / ".config/fastfetch").glob("*.jsonc")):
        data = path.read_text().replace("@KB_LAYOUT@", "us,ru,ua").replace("@KB_OPTIONS@", "grp:alt_shift_toggle")
        data = "\n".join(line for line in data.splitlines() if not line.strip().startswith('PATH "'))+"\n"
        path.write_text(data.replace("@HOME@", str(profile)))
    subprocess.run(["niri", "validate", "-c", niri / "config.kdl"], check=True)
    (root / ".yomibana-pixel-v2").touch()


def install(check):
    required = ("git", "niri", "qs", "dbus-run-session", "kitty", "xdg-open")
    missing = [exe for exe in required if not shutil.which(exe)]
    if missing:
        sys.exit("Не установлено: " + ", ".join(missing))
    for dest in (profile, cli):
        if os.path.lexists(dest):
            sys.exit(f"Путь занят: {dest}. См. обновление в README.")
    if not check:
        profile.parent.mkdir(parents=True, exist_ok=True)
        cli.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=None if check else profile.parent) as d:
        root = Path(d) / "profile"
        stage(root)
        if check:
            print("Проверка пройдена.")
            return
        root.rename(profile)
        try:
            cli.symlink_to(profile / "launch")
        except BaseException:
            profile.rename(root)
            raise
    print("Запуск в окне: ~/.local/bin/yomibana preview")


def migrate():
    """Bootstrap the updater once for pre-Yomi Pixel installations."""
    import runpy
    shell = Path(".config/quickshell/angelos")
    live = profile / shell
    if profile.is_symlink() or not (profile / ".yomibana-pixel-v2").is_file() or live.is_symlink():
        sys.exit("Нужен установленный профиль Pixel.")
    if (live / ".yomi-version").exists():
        sys.exit("Обновления уже доступны в настройках Yomi.")
    backup = profile / ".local/share/yomi-before-upgrade"
    if os.path.lexists(backup):
        sys.exit("Каталог резервной копии занят.")
    with tempfile.TemporaryDirectory(dir=profile) as tmp:
        root = Path(tmp) / "new"
        stage(root)
        for item in (root / "Pictures/Yomi").rglob("*"):
            if not item.is_file():
                continue
            dest = profile / item.relative_to(root)
            if not dest.resolve().is_relative_to(profile.resolve()):
                sys.exit("Проверь путь к обоям.")
            dest.parent.mkdir(parents=True, exist_ok=True)
            if not os.path.lexists(dest):
                shutil.copy2(item, dest)
        swap = runpy.run_path(str(root / shell / "scripts/yomi-update.py"))["exchange"]
        (root / shell).rename(backup)
        swap(backup, live)
    print("Yomi установлена. Резервная копия", backup)


if __name__ == "__main__":
    if os.getuid() == 0 or os.getenv("YOMIBANA_FULL"):
        sys.exit("Запускай из обычного профиля без sudo.")
    if sys.argv[1:] == ["--upgrade"]:
        migrate()
        sys.exit(0)
    if sys.argv[1:] not in ([], ["--check"]):
        sys.exit("sh install.sh [--check|--upgrade]")
    install("--check" in sys.argv)

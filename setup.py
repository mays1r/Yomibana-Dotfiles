"""Install into private, explicit Yomibana paths. Nothing else is managed."""
from datetime import datetime
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

source = Path(__file__).resolve().parent
home = Path.home()
share = home / ".local/share/yomibana"
config = home / ".config/yomibana"
state = home / ".local/state/yomibana"
cli = home / ".local/bin/yomibana"
mark = ".yomibana-standalone-v1"
os.umask(0o077)


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def install():
    required = ("niri", "qs", "dbus-run-session", "kitty", "xdg-open")
    missing = [exe for exe in required if not shutil.which(exe)]
    require(not missing, "Не установлено: " + ", ".join(missing))
    for dest in (share, config, cli, state / "desktop.json"):
        require(not os.path.lexists(dest), f"Уже существует {dest}. Установка остановлена.")
    require(not state.is_symlink(), "Папка состояния является ссылкой.")
    paths = ("bin", "config", "desktop", "kitty", "fastfetch", "full")
    for rel in paths:
        d = source / rel
        require(d.is_dir() and not d.is_symlink() and not any(f.is_symlink() for f in d.rglob("*")),
                "Проверь папку " + rel)
    subprocess.run(["niri", "validate", "-c", source / "config/niri.kdl"], check=True)
    if sys.argv[1:] == ["--check"]:
        print("Проверка пройдена. Изменений нет.")
        return
    for path in (share.parent, config.parent, state, cli.parent):
        path.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=share.parent) as a, tempfile.TemporaryDirectory(dir=config.parent) as b:
        stage = Path(a) / "desktop-kit"
        conf = Path(b) / "settings"
        stage.mkdir()
        for rel in paths:
            shutil.copytree(source / rel, conf if rel == "config" else stage / rel)
        engine = source / "vendor/angelos"
        for name in (".config/quickshell", ".config/niri", ".config/kitty", ".config/fastfetch",
                     ".config/btop", ".config/foot", ".config/alacritty", ".local/bin",
                     ".local/share/fonts", ".local/share/icons", "Pictures/AngelOS", "LICENSES"):
            shutil.copytree(engine / name, stage / "engine" / name, symlinks=True)
        for name in ("LICENSE","THIRD-PARTY.md"):
            shutil.copyfile(engine / name,stage / "engine" / name)
        shutil.copyfile(source / "setup.py", stage / "setup.py")
        (stage / "bin/yomibana").chmod(0o700)
        for folder in (stage, conf):
            (folder / mark).write_text("Yomibana\n")
        stage.rename(share)
        try:
            conf.rename(config)
            try:
                cli.symlink_to(share / "bin/yomibana")
            except BaseException:
                config.rename(conf)
                raise
        except BaseException:
            share.rename(stage)
            raise
    print("Yomibana Full в окне: ~/.local/bin/yomibana full-preview")
    print("Standalone. Открыть в окне: ~/.local/bin/yomibana preview")
    print("Запустить со свободного TTY: ~/.local/bin/yomibana start")


def uninstall():
    require(not os.environ.get("YOMIBANA_SESSION"), "Сначала выйди из сеанса Yomibana.")
    require(cli.is_symlink() and cli.readlink() == share / "bin/yomibana", "Ссылка на команду изменена.")
    require(not state.is_symlink(), "Папка состояния является ссылкой.")
    for path in (config, share):
        require(not path.is_symlink() and (path / mark).is_file(), "Незнакомый путь: " + str(path))
    backup = state / ("backup-" + datetime.now().strftime("%Y%m%d-%H%M%S-%f"))
    backup.mkdir(parents=True)
    print("Файлы сохраняются в", backup)
    shutil.move(str(config), backup / "config")
    if (state / "desktop.json").is_file():
        shutil.move(str(state / "desktop.json"), backup / "desktop.json")
    shutil.move(str(share), backup / "share")
    cli.unlink()
    if (home / ".local/share/yomibana-full").exists():
        print("Профиль Full с личными файлами сохранён в ~/.local/share/yomibana-full")


if __name__ == "__main__":
    require(os.getuid() != 0, "Запускай от обычного пользователя, без sudo.")
    try:
        if sys.argv[1:] == ["uninstall"]:
            uninstall()
        elif sys.argv[1:] in ([], ["--check"]):
            install()
        else:
            sys.exit("sh install.sh [--check]")
    except (OSError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))

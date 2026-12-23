"""Yomi's user-level shell updater. The only network source is the project's main branch."""
import ctypes
import fcntl
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

URL = "https://github.com/mays1r/Yomibana-Dotfiles.git"
SHELL = "engine/.config/quickshell/angelos"
HOME = Path.home()
LIVE = HOME / ".config/quickshell/angelos"
DATA = HOME / ".local/share/yomi"
CACHE = DATA / "dotfiles"
PREVIOUS = DATA / "previous"
MARK = ".yomi-version"


def git(*args, cwd=DATA):
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_TERMINAL_PROMPT="0", GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL="/dev/null")
    return subprocess.run(["git", "-c", "core.hooksPath=/dev/null", *args], env=env,
                          cwd=cwd, capture_output=True, text=True, timeout=300, check=True).stdout.strip()


def exchange(a, b):
    # Linux RENAME_EXCHANGE keeps the live path valid throughout activation.
    fn = ctypes.CDLL(None, use_errno=True).renameat2
    if fn(-100, os.fsencode(a), -100, os.fsencode(b), 2):
        raise OSError(os.strerror(ctypes.get_errno()))


def install(tree, sha):
    new = tree / SHELL
    for path in ("shell.qml", "services/Updates.qml", "scripts/yomi-update.py", "bin/angelos"):
        if not (new / path).is_file():
            raise ValueError("Incomplete Yomi release")
    if any(p.is_symlink() for p in tree.rglob("*")):
        raise ValueError("Unexpected symlink in release")
    (new / MARK).write_text(sha)
    # Gallery is additive: users may have replaced an image or added one of their own.
    for src, dest in (("art", "Schemes"), ("gallery", ""), ("engine/Pictures/AngelOS", "")):
        folder = tree / src
        for file in folder.rglob("*"):
            if not file.is_file():
                continue
            to = HOME / "Pictures/Yomi" / dest / file.relative_to(folder)
            if not to.resolve().is_relative_to(HOME.resolve()):
                raise ValueError("Invalid gallery path")
            to.parent.mkdir(parents=True, exist_ok=True)
            if not os.path.lexists(to):
                with file.open("rb") as inp, to.open("xb") as out:
                    shutil.copyfileobj(inp, out)
    if PREVIOUS.exists():
        if not (PREVIOUS / MARK).is_file():
            raise ValueError("Unknown backup directory")
        PREVIOUS.rename(tree / "older")
    new.rename(PREVIOUS)
    exchange(PREVIOUS, LIVE)


def run(arg):
    if not (HOME / ".yomibana-pixel-v2").is_file() or LIVE.is_symlink() or DATA.is_symlink():
        raise ValueError("Yomi profile required")
    DATA.mkdir(parents=True, exist_ok=True)
    if arg == "--find":
        print(CACHE)
        return
    if arg == "--last":
        if (PREVIOUS / MARK).is_file():
            print("LAST ok - previous")
        return
    if arg not in ("--check", "--restore", str(CACHE)):
        raise ValueError("Unsupported source")
    with (DATA / "update.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        if arg == "--restore":
            if PREVIOUS.is_symlink() or not (PREVIOUS / MARK).is_file():
                raise ValueError("No snapshot")
            exchange(PREVIOUS, LIVE)
            print("RESTORED 1 0 1")
            return
        old = (LIVE / MARK).read_text().strip()
        target = git("ls-remote", "--exit-code", URL, "refs/heads/main").split()[0]
        if arg == "--check":
            print("BRANCH main\nUPSTREAM origin/main\nTRUSTED 1\nDIRTY 0\nAHEAD 0")
            print("REMOTE", URL)
            print("BEHIND", int(old != target))
            if old != target:
                print("IN Yomi", old[:8], "→", target[:8])
            return
        if old != target:
            print("» Yomi ·", target[:8], flush=True)
            if CACHE.is_symlink():
                raise ValueError("Invalid cache")
            git("init", "-q", str(CACHE))
            git("fetch", "--no-tags", "--depth=1", URL, "refs/heads/main", cwd=CACHE)
            if git("rev-parse", "FETCH_HEAD", cwd=CACHE) != target:
                raise ValueError("main changed during download. Retry.")
            with tempfile.TemporaryDirectory(dir=DATA) as tmp:
                tree = Path(tmp)
                git("restore", "--source="+target, "--worktree", "--", SHELL, "art", "gallery",
                    "engine/Pictures/AngelOS", cwd=CACHE)
                for rel in (SHELL, "art", "gallery", "engine/Pictures/AngelOS"):
                    shutil.move(CACHE / rel, tree / rel)
                install(tree, target)
            print("BACKUP", PREVIOUS)
            print("CHANGED 1 1")
        print("UPDATED", old, target, int(old != target))


if __name__ == "__main__":
    os.umask(0o077)
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        run(mode)
    except (OSError, ValueError, subprocess.SubprocessError, IndexError) as exc:
        msg = (getattr(exc, "stderr", "") or str(exc)).replace("\n", " ")[:260]
        print("ERR fetch" if mode == "--check" else "RESTORE-FAILED" if mode == "--restore" else "FAILED yomi", msg)
        sys.exit(1)

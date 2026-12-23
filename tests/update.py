"""A private local main branch exercises the same transport, swap and rollback as Settings."""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SHELL = Path("engine/.config/quickshell/angelos")
UPDATER = ROOT / SHELL / "scripts/yomi-update.py"


class UpdateTest(unittest.TestCase):
    def test_roundtrip(self):
        with tempfile.TemporaryDirectory(prefix="Yomi test ") as tmp:
            home = Path(tmp)
            src = home / "source"
            remote = src / SHELL
            live = home / ".config/quickshell/angelos"
            live.mkdir(parents=True)
            (home / ".yomibana-pixel-v2").touch()
            (live / ".yomi-version").write_text("local")
            (live / "shell.qml").write_text("old")
            (home / "Pictures/Yomi").mkdir(parents=True)
            (home / "Pictures/Yomi/mine").write_text("personal")
            for path in [remote / "shell.qml", remote / "services/Updates.qml", remote / "bin/angelos",
                         src / "gallery/mine", src / "engine/Pictures/AngelOS/wall", src / "art/test.jpg"]:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text("new")
            (remote / "scripts").mkdir()
            shutil.copy2(UPDATER, remote / "scripts")
            runner = home / "test.py"
            runner.write_text(UPDATER.read_text().replace("https://github.com/mays1r/Yomibana-Dotfiles.git", src.as_uri()))
            def command(*args):
                return subprocess.check_output(args, cwd=src, text=True, env=dict(os.environ, HOME=str(home)))
            def update(*args):
                return command("python3", runner, *args)
            command("git", "init", "-q", "-b", "main")
            command("git", "add", ".")
            command("git", "-c", "user.name=Test", "-c", "user.email=test@example.org", "commit", "-qm", "test")
            dest = update("--find").strip()
            self.assertIn("BEHIND 1", update("--check", dest))
            self.assertIn("UPDATED", update(dest))
            self.assertEqual((live / "shell.qml").read_text(), "new")
            self.assertEqual((home / "Pictures/Yomi/mine").read_text(), "personal")
            self.assertTrue((home / "Pictures/Yomi/wall").exists())
            self.assertIn("BEHIND 0", update("--check", dest))
            self.assertIn("RESTORED", update("--restore"))
            self.assertEqual((live / "shell.qml").read_text(), "old")
            self.assertIn("UPDATED", update(dest))
            self.assertEqual((live / "shell.qml").read_text(), "new")


if __name__ == "__main__":
    unittest.main()

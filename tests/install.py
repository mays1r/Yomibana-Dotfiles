"""Offline checks with a disposable HOME, without starting a desktop."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ProfileTest(unittest.TestCase):
    def setUp(self):
        box = tempfile.TemporaryDirectory()
        self.addCleanup(box.cleanup)
        self.home = Path(box.name)
        self.cli = self.home / ".local/bin/yomibana"
        self.env = dict(os.environ, HOME=box.name)
        self.env.pop("YOMIBANA_SESSION", None)
        self.original = self.home / ".config/niri/config.kdl"
        self.original.parent.mkdir(parents=True)
        self.original.write_text("// Existing configuration\n")

    def command(self, *args, ok=True):
        p = subprocess.run(args, cwd=ROOT, env=self.env, capture_output=True, text=True)
        self.assertEqual(ok, p.returncode == 0, p.stdout + p.stderr)

    def test_install_and_remove(self):
        self.command("sh", "install.sh", "--check")
        self.assertFalse(self.cli.exists())
        self.command("sh", "install.sh")
        self.command(self.cli, "doctor")
        self.command(self.cli, "full-check")
        full = self.home / ".local/share/yomibana-full"
        settings = full / ".config/angelos/settings.json"
        self.assertIn("sakura.png", settings.read_text())
        self.assertTrue((full / ".local/bin/angelos").is_file())
        self.assertFalse((self.home / ".config/angelos").exists())
        settings.write_text("{}")
        self.command(self.cli, "full-check")
        self.assertEqual(settings.read_text(), "{}")
        self.command("sh", "install.sh", ok=False)
        self.command(self.cli, "uninstall")
        self.assertFalse(self.cli.is_symlink())
        self.assertTrue(settings.exists())
        self.assertFalse((self.home / ".config/yomibana").exists())
        self.assertTrue(list((self.home / ".local/state/yomibana").glob("backup-*/config/niri.kdl")))
        self.assertEqual(self.original.read_text(), "// Existing configuration\n")

    def test_conflict(self):
        conf = self.home / ".config/yomibana"
        conf.mkdir()
        (conf / "existing").write_text("mine")
        self.command("sh", "install.sh", ok=False)
        self.assertEqual((conf / "existing").read_text(), "mine")
        self.assertFalse(self.cli.exists())

    def test_profile_assets(self):
        for theme in ("sakura", "neko", "eclipse"):
            for folder in ("desktop/art", "docs"):
                self.assertEqual((ROOT / folder / (theme+".png")).read_bytes()[:8], b"\x89PNG\r\n\x1a\n")
            self.assertTrue((ROOT / "kitty" / (theme+".conf")).exists())


if __name__ == "__main__":
    unittest.main()

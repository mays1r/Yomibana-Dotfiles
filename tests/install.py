"""Exercise the real installer under a disposable HOME."""
import json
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
        self.profile = self.home / ".local/share/yomibana-pixel"
        self.env = dict(os.environ, HOME=box.name)
        self.original = self.home / ".config/niri/config.kdl"
        self.original.parent.mkdir(parents=True)
        self.original.write_text("// Existing configuration\n")

    def command(self, *args, ok=True):
        p = subprocess.run(args, cwd=ROOT, env=self.env, capture_output=True, text=True)
        self.assertEqual(ok, p.returncode == 0, p.stdout + p.stderr)

    def test_lifecycle(self):
        self.command("sh", "install.sh", "--check")
        self.assertFalse(self.cli.exists())
        self.assertFalse(self.profile.exists())
        self.command("sh", "install.sh")
        self.command(self.cli, "doctor")
        self.command(self.cli, "full-check")
        self.command("sh", "install.sh", ok=False)
        cfg = self.profile / ".config"
        self.assertFalse((self.home / ".config/angelos").exists())
        self.assertTrue((self.profile / ".local/bin/angelos").is_file())
        self.assertFalse((cfg / "niri/cfg/user.kdl").exists())
        for src in (ROOT / "engine/.config/niri/cfg").glob("keybinds*.kdl"):
            self.assertEqual(src.read_bytes(), (cfg / "niri/cfg" / src.name).read_bytes())
        settings = json.loads((cfg / "angelos/settings.json").read_text())
        self.assertTrue(Path(settings["wallpaper"]["fallback"]).is_file())
        self.assertEqual(settings["bar"]["edge"], "bottom")
        self.assertTrue(settings["appearance"]["blur"])
        self.assertEqual(settings["appearance"]["motion"], "full")
        self.assertEqual(settings["power"]["eco"], "off")
        for name in ("argent", "cinder", "vesper", "praline", "ramune"):
            self.assertTrue((self.profile / "Pictures/Yomi/Schemes" / (name + ".jpg")).is_file())
        (self.profile / "Documents/notes").write_text("mine")
        self.command(self.cli, "uninstall")
        self.assertFalse(self.cli.is_symlink())
        self.assertFalse(self.profile.exists())
        self.assertEqual(next(self.profile.parent.glob("yomibana-pixel-backup-*/Documents/notes")).read_text(), "mine")
        self.assertEqual(self.original.read_text(), "// Existing configuration\n")

    def test_migration(self):
        self.command("sh", "install.sh")
        shell = self.profile / ".config/quickshell/angelos"
        (shell / ".yomi-version").unlink()
        (shell / "previous").touch()
        settings = self.profile / ".config/angelos/settings.json"
        before = settings.read_bytes()
        self.command("sh", "install.sh", "--upgrade")
        self.assertEqual(settings.read_bytes(), before)
        self.assertTrue((shell / ".yomi-version").is_file())
        self.assertTrue((self.profile / ".local/share/yomi-before-upgrade/previous").exists())
        self.command("sh", "install.sh", "--upgrade", ok=False)
        for album in ("Claymore", "Berserk", "Evangelion", "Hellsing", "Doki-Doki", "Nekopara"):
            self.assertTrue(list((self.profile / "Pictures/Yomi" / album).glob("*.jpg")))

    def test_conflict(self):
        self.profile.mkdir(parents=True)
        (self.profile / "existing").write_text("mine")
        self.command("sh", "install.sh", ok=False)
        self.assertEqual((self.profile / "existing").read_text(), "mine")
        self.assertFalse(self.cli.exists())

    def test_old_launcher(self):
        self.cli.parent.mkdir(parents=True)
        self.cli.write_text("v1")
        self.command("sh", "install.sh", ok=False)
        self.assertEqual(self.cli.read_text(), "v1")


if __name__ == "__main__":
    unittest.main()

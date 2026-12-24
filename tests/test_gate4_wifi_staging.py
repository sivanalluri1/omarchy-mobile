import hashlib
import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location(
    "stage", ROOT / "scripts/stage-gate4-wifi-firmware.py")
stage = importlib.util.module_from_spec(spec)
spec.loader.exec_module(stage)
sha = lambda b: hashlib.sha256(b).hexdigest()


class Staging(unittest.TestCase):
    def setUp(self):
        t = tempfile.TemporaryDirectory()
        self.addCleanup(t.cleanup)
        self.t = Path(t.name)
        self.base = self.t / "base"
        for path, data in {stage.WCN / "wlanmdsp.mbn": b"mdsp",
                           stage.WCN / "board-2.bin": b"generic",
                           stage.OWN / "modem.mbn": b"modem"}.items():
            (self.base / path).parent.mkdir(parents=True, exist_ok=True)
            (self.base / path).write_bytes(data)
        self.fw5, self.board = self.t / "fw5", self.t / "board"
        self.fw5.write_bytes(b"fw5")
        self.board.write_bytes(b"board")
        for name, data in (("WLANMDSP", b"mdsp"), ("FIRMWARE5", b"fw5"), ("BOARD", b"board")):
            p = mock.patch.object(stage, name, sha(data))
            p.start()
            self.addCleanup(p.stop)
        self.out = self.t / "out"

    def test_complete_tree(self):
        self.assertTrue(stage.stage(self.base, self.fw5, self.out, self.board))
        got = {str(p.relative_to(self.out)) for p in self.out.rglob("*") if p.is_file()}
        self.assertEqual(got, {str(stage.OWN / "modem.mbn"), str(stage.OWN / "wlanmdsp.mbn"),
                               str(stage.WCN / "firmware-5.bin"), str(stage.WCN / "board.bin")})

    def test_missing_board_is_incomplete(self):
        self.assertFalse(stage.stage(self.base, self.fw5, self.out))
        self.assertFalse((self.out / stage.WCN / "board.bin").exists())

    def test_wrong_board_writes_nothing(self):
        self.board.write_bytes(b"other tablet")
        with self.assertRaises(SystemExit):
            stage.stage(self.base, self.fw5, self.out, self.board)
        self.assertFalse(self.out.exists())

    def test_never_overwrites(self):
        self.out.mkdir()
        with self.assertRaises(SystemExit):
            stage.stage(self.base, self.fw5, self.out, self.board)


if __name__ == "__main__":
    unittest.main()

"""Exercise production non-cryptographic touch-frame integrity validation."""
import ctypes
import os
from pathlib import Path
import subprocess
import tempfile
import unittest


@unittest.skipUnless(os.environ.get('P613_HIMAX_SOURCE'), 'Explicit patched driver directory required')
class HimaxReport(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory(prefix='p613-himax-')
        p = Path(cls.tmp.name)
        (p / 'linux').mkdir()
        (p / 'linux/types.h').write_text('#include <stdbool.h>\n#include <stddef.h>\ntypedef unsigned char u8;\n')
        (p / 'test.c').write_text('#include "himax-event.h"\nint check(const u8 *p, size_t n) { return himax_event_valid(p,n); }\n')
        subprocess.run(['cc', '-shared', '-fPIC', '-Wall', '-Wextra', '-Werror',
                        '-I'+str(p), '-I'+os.environ['P613_HIMAX_SOURCE'],
                        str(p / 'test.c'), '-o', str(p / 'test.so')], check=True)
        cls.lib = ctypes.CDLL(str(p / 'test.so'))
        cls.lib.check.argtypes = [ctypes.POINTER(ctypes.c_ubyte), ctypes.c_size_t]

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def check(self, data, size):
        buf = (ctypes.c_ubyte * len(data))(*data)
        return bool(self.lib.check(buf, size))

    def frame(self, size):
        data = bytearray([0xff] * 128)
        data[52] = 0xf1
        data[size-1] = (-sum(data[:size-1])) & 255
        return data

    def test_legacy_56(self):
        self.assertTrue(self.check(self.frame(56), 56))

    def test_samsung_80_not_legacy_56(self):
        data = self.frame(80)
        self.assertTrue(self.check(data, 80))
        self.assertFalse(self.check(data, 56))

    def test_every_single_bit_corruption_is_rejected(self):
        for size in (56, 80):
            data = self.frame(size)
            for index in range(size):
                for bit in range(8):
                    bad = data.copy()
                    bad[index] ^= 1 << bit
                    self.assertFalse(self.check(bad, size), (size, index, bit))

    def test_zero_data_is_not_a_release(self):
        for size in (56, 80):
            self.assertFalse(self.check(bytes(128), size))

    def test_invalid_size_and_null(self):
        for size in (0, 55, 57, 79, 81, 128):
            self.assertFalse(self.check(bytes(128), size))
        self.assertFalse(self.lib.check(None, 80))

    def test_diagnostic_tail_is_not_part_of_report_checksum(self):
        data = self.frame(80)
        for index in range(80, 128):
            data[index] = index
        self.assertTrue(self.check(data, 80))


if __name__ == '__main__':
    unittest.main()

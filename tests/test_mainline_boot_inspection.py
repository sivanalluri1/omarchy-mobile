"""In-memory parser fixtures only; no images or device files are produced."""
import hashlib
import importlib.util
from pathlib import Path
import struct
import unittest

spec=importlib.util.spec_from_file_location('boot_inspector',Path(__file__).parents[1]/'scripts/inspect-mainline-boot.py')
module=importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class BootInspection(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Empty payloads and deliberately invalid cryptographic material: this
        # tests structural rejection and never represents a bootable artifact.
        cls.fixture=bytearray(96*1024*1024)
        b=cls.fixture;b[:8]=b'ANDROID!'
        for offset,value in [(8,1),(16,1),(36,4096),(40,2),(1644,1660),(1648,40)]:
            struct.pack_into('<I',b,offset,value)
        b[12288:12292]=b'\xd0\x0d\xfe\xed';struct.pack_into('>I',b,12292,40)
        b[16384:16388]=b'AVB0'
        struct.pack_into('>4sIIQQQ28s',b,len(b)-64,b'AVBf',1,0,16384,16384,256,bytes(28))
    def check(self,b):
        return module.inspect(b,96*1024*1024,hashlib.sha256(b).hexdigest())
    def test_structural_pass_never_claims_authentication(self):
        r=self.check(self.fixture)
        self.assertFalse(r['authentication_verified'])
        self.assertEqual(r['result'],'STRUCTURE_ONLY_NOT_FLASH_AUTHORIZATION')
    def test_wrong_hash(self):
        with self.assertRaisesRegex(module.InvalidBoot,'SHA256 mismatch'):
            module.inspect(self.fixture,len(self.fixture),'0'*64)
    def test_truncated_partition(self):
        with self.assertRaisesRegex(module.InvalidBoot,'complete BOOT'):
            self.check(self.fixture[:4096])
    def test_unexpected_header(self):
        b=self.fixture.copy();struct.pack_into('<I',b,40,3)
        with self.assertRaisesRegex(module.InvalidBoot,'header v2'):self.check(b)
    def test_unexpected_sections(self):
        for offset in [24,1632,1636]:
            b=self.fixture.copy();struct.pack_into('<I',b,offset,1)
            with self.assertRaisesRegex(module.InvalidBoot,'Second stage'):self.check(b)
    def test_oversized_component(self):
        b=self.fixture.copy();struct.pack_into('<I',b,8,len(b))
        with self.assertRaisesRegex(module.InvalidBoot,'bounds'):self.check(b)
    def test_bad_dtb_length(self):
        b=self.fixture.copy();struct.pack_into('>I',b,12292,41)
        with self.assertRaisesRegex(module.InvalidBoot,'DTB total'):self.check(b)
    def test_moved_stale_footer(self):
        b=self.fixture.copy();struct.pack_into('>Q',b,len(b)-64+20,len(b)-128)
        with self.assertRaisesRegex(module.InvalidBoot,'metadata outside'):self.check(b)
    def test_missing_metadata(self):
        b=self.fixture.copy();b[16384:16388]=b'bad!'
        with self.assertRaisesRegex(module.InvalidBoot,'metadata magic'):self.check(b)
    def test_metadata_sizes(self):
        b=self.fixture.copy();struct.pack_into('>Q',b,16384+12,64)
        with self.assertRaisesRegex(module.InvalidBoot,'block sizes'):self.check(b)
    def test_skip_initramfs(self):
        b=self.fixture.copy();b[64:64+14]=b'skip_initramfs'
        with self.assertRaisesRegex(module.InvalidBoot,'bypasses'):self.check(b)


if __name__=='__main__':unittest.main()

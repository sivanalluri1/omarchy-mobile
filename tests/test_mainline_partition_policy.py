"""No cryptographic signing is attempted: reject policy changes and malformed tables."""
import importlib.util
from pathlib import Path
import struct
import unittest

spec=importlib.util.spec_from_file_location('partition_policy',Path(__file__).parents[1]/'scripts/finalize-mainline-partitions.py')
mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)


class PartitionPolicy(unittest.TestCase):
    info='Algorithm: NONE\nRollback Index: 0\nRollback Index Location: 0\nFlags: 3\n'
    def test_observed_bitfield_is_preserved(self):
        self.assertEqual(mod.policy(self.info),{'algorithm':'NONE','rollback_index':0,'rollback_index_location':0,'flags':3})
    def test_signed_policy_cannot_become_unsigned(self):
        with self.assertRaisesRegex(ValueError,'no unsigned fallback'):
            mod.policy(self.info.replace('NONE','SHA256_RSA4096'))
    def test_unknown_flags_rejected(self):
        with self.assertRaisesRegex(ValueError,'Unreviewed existing'):
            mod.policy(self.info.replace('Flags: 3','Flags: 7'))
    def test_missing_policy_rejected(self):
        with self.assertRaisesRegex(ValueError,'Missing policy'):
            mod.policy('Algorithm: NONE\n')
    def fixture(self):
        return bytearray(struct.pack('>8I',0xd7b7ab1e,68,32,32,1,32,4096,0)+struct.pack('>8I',4,64,0,0,0,0,0,0)+b'DATA')
    def test_table_roundtrip(self):self.assertEqual(mod.table(self.fixture()),b'DATA')
    def test_unreviewed_selection_rejected(self):
        b=self.fixture();struct.pack_into('>I',b,40,1)
        with self.assertRaisesRegex(ValueError,'selection'):mod.table(b)
    def test_out_of_bounds_entry_rejected(self):
        b=self.fixture();struct.pack_into('>I',b,32,8)
        with self.assertRaisesRegex(ValueError,'entry'):mod.table(b)
    def test_extra_entry_rejected(self):
        b=self.fixture();struct.pack_into('>I',b,16,2)
        with self.assertRaisesRegex(ValueError,'format'):mod.table(b)


if __name__=='__main__':unittest.main()

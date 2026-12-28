"""Same-named partitions must not be lost by the recovery capture."""
import importlib.util
from pathlib import Path
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'scripts/capture-p613-recovery.py'
spec = importlib.util.spec_from_file_location('capture_recovery', SCRIPT)
capture = importlib.util.module_from_spec(spec)
spec.loader.exec_module(capture)


def linked(base):
    return {'target': '/dev/block/' + base, 'partition_number': '1', 'bytes': 4096}


class SameNamedPartitions(unittest.TestCase):
    def test_partition_hidden_by_name_is_added(self):
        layout = capture.add_same_named({'xbl': linked('sdb1')},
                                        [('sdb1', 'xbl', '1', 4096), ('sdc1', 'xbl', '1', 8192)])
        self.assertEqual(set(layout), {'xbl', 'xbl-sdc1'})
        self.assertEqual(layout['xbl'], linked('sdb1'))
        self.assertEqual(layout['xbl-sdc1'],
                         {'target': '/dev/block/sdc1', 'partition_number': '1', 'bytes': 8192})

    def test_unsafe_names_are_refused(self):
        for base, label in (('sdc1', 'a;b'), ('sdc1;x', 'xbl'), ('sdc1', '../x')):
            with self.assertRaises(ValueError):
                capture.add_same_named({}, [(base, label, '1', 4096)])

    def test_key_collision_is_refused(self):
        with self.assertRaises(ValueError):
            capture.add_same_named({'xbl-sdc1': linked('sdb1')}, [('sdc1', 'xbl', '1', 4096)])


if __name__ == '__main__':
    unittest.main()

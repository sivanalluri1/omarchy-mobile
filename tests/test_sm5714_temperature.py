"""Compile production conversion helpers; compare actual board data and error behavior."""
import ctypes
import errno
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]


@unittest.skipUnless(os.environ.get('P613_KERNEL_SOURCE'),'Explicit patched kernel source required')
class Temperature(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fixture=json.loads((ROOT/'docs/build-records/temperature/recovery-sensor-comparison.json').read_text())
        cls.points=cls.fixture['lookup_table']
        cls.stage=tempfile.TemporaryDirectory(prefix='p613-temp-unit-')
        p=Path(cls.stage.name);(p/'linux').mkdir()
        (p/'linux/math64.h').write_text('#include <stdint.h>\ntypedef int64_t s64;\nstatic inline s64 div_s64(s64 n, int32_t d) { return n/d; }\n')
        pairs=',\n'.join('{%d,%d}'%tuple(pair) for pair in cls.points)
        source='''#include <stddef.h>
#include "sm5714-fg-temp.h"
static const struct sm5714_temp_point table[] = { PAIRS };
int battery(int raw, int *out) { return sm5714_battery_temp_from_adc(table, sizeof(table)/sizeof(table[0]), raw, out); }
int gauge(int raw, long *out) { return sm5714_sram_temp_from_raw(raw, out); }
int malformed(int n) {
 struct sm5714_temp_point p[]={{100,300},{200,200}};
 if (n==0) return sm5714_battery_temp_from_adc(p,1,150,&n);
 if (n==1) p[1].raw=100;
 if (n==2) p[1].deci_c=300;
 if (n==3) p[0].raw=-1;
 if (n==4) p[1].raw=65536;
 if (n==5) return sm5714_battery_temp_from_adc(p,2,150,NULL);
 return sm5714_battery_temp_from_adc(p,2,150,&n);
}
'''.replace('PAIRS',pairs)
        (p/'test.c').write_text(source)
        subprocess.run(['cc','-shared','-fPIC','-Wall','-Wextra','-Werror','-I'+str(p),
                        '-I'+str(Path(os.environ['P613_KERNEL_SOURCE'])/'drivers/power/supply'),
                        str(p/'test.c'),'-o',str(p/'test.so')],check=True)
        cls.lib=ctypes.CDLL(str(p/'test.so'))
        cls.lib.battery.argtypes=[ctypes.c_int,ctypes.POINTER(ctypes.c_int)]
        cls.lib.gauge.argtypes=[ctypes.c_int,ctypes.POINTER(ctypes.c_long)]
    @classmethod
    def tearDownClass(cls):cls.stage.cleanup()
    def value(self,raw):
        v=ctypes.c_int(123456);code=self.lib.battery(raw,ctypes.byref(v));return code,v.value
    def test_all_calibration_knots(self):
        for raw,temp in self.points:self.assertEqual(self.value(raw),(0,temp))
    def test_actual_recovery_samples(self):
        for sample in self.fixture['samples']:
            self.assertEqual(self.value(sample['adc_raw']),(0,sample['battery_deci_c']))
    def test_full_adc_domain_and_monotonicity(self):
        previous=None
        for raw in range(65536):
            code,value=self.value(raw)
            if raw<self.points[0][0] or raw>self.points[-1][0]:
                self.assertEqual((code,value),(-errno.ERANGE,123456));continue
            self.assertEqual(code,0)
            if previous is not None:self.assertLessEqual(value,previous)
            previous=value
    def test_malformed_tables_and_null_output(self):
        for n in range(6):self.assertEqual(self.lib.malformed(n),-errno.EINVAL)
    def test_gauge_matches_vendor_for_every_register_word(self):
        for raw in range(65536):
            expected=((((raw&0x7fff)*10)*2989)>>11)>>8
            if raw&0x8000:expected=-expected
            value=ctypes.c_long(999999)
            self.assertEqual(self.lib.gauge(raw,ctypes.byref(value)),0)
            self.assertEqual(value.value,expected*100)
    def test_gauge_read_errors_do_not_become_temperatures(self):
        for error in [-errno.EIO,-errno.ETIMEDOUT,-errno.ENXIO]:
            value=ctypes.c_long(123456)
            self.assertEqual(self.lib.gauge(error,ctypes.byref(value)),error)
            self.assertEqual(value.value,123456)


if __name__=='__main__':unittest.main()

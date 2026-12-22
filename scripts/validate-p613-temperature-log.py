#!/usr/bin/env python3
"""Validate captured temperature evidence offline; never access hardware."""
import argparse
import json
from pathlib import Path
import re


def validate(text, expected, points):
    assert '7.3.3-gta4xlve' in text, 'Unexpected kernel'
    for unit in ('p613-diagnostic.target', 'p613-storage-guard.service',
                 'p613-recovery.service', 'systemd-udevd.service'):
        assert unit + ' active' in text, 'Inactive service: ' + unit
    assert 'empty-allowlist-verified' in text, 'Missing storage guard'
    guards = re.findall(r'^(\S+) ro=(\d+)$', text, re.M)
    assert len(guards) == 82 and all(ro == '1' for _, ro in guards), 'Unexpected RO guard state'
    mounts = text.split('=== MOUNTS ===\n', 1)[1].split('adc_path=', 1)[0]
    allowed = {'rootfs', 'proc', 'sysfs', 'devtmpfs', 'tmpfs', 'devpts',
               'securityfs', 'cgroup2', 'pstore', 'bpf', 'configfs'}
    assert all(line.split()[2] in allowed for line in mounts.splitlines() if line.strip()), 'Unexpected mounted filesystem'
    assert 'gauge_label=SM5714 SRAM sensor (not battery thermistor)' in text, 'Incorrect gauge label'
    rows = []
    for m in re.finditer(r'^(\d+) battery_deci_c=(-?\d+) adc=(\d+) gauge_milli_c=(-?\d+)$', text, re.M):
        i, battery, raw, gauge = map(int, m.groups())
        lookup = None
        for (r0, t0), (r1, t1) in zip(points, points[1:]):
            if r0 <= raw <= r1:
                numerator = (t1 - t0) * (raw - r0)
                # Linux div_s64 truncates toward zero, not Python's negative floor.
                delta = abs(numerator) // (r1 - r0)
                lookup = t0 + (-delta if numerator < 0 else delta)
                break
        assert lookup is not None and battery == lookup, 'ADC lookup mismatch at sample ' + str(i)
        assert gauge % 100 == 0, 'Unexpected gauge milli-Celsius resolution'
        rows.append({'sample': i, 'battery_deci_c': battery, 'adc_raw': raw,
                     'lookup_deci_c': lookup, 'gauge_milli_c': gauge})
    assert [r['sample'] for r in rows] == list(range(1, 21)), 'Incomplete or duplicate samples'
    hashes = re.findall(r'^(boot|dtbo|recovery|vbmeta|vbmeta_system) ([a-f0-9]{64}) ', text, re.M)
    assert len(hashes) == 5 and dict(hashes) == expected, 'Critical hash mismatch'
    assert 'TEMPERATURE_COLLECTION_COMPLETE' in text, 'Collection incomplete'
    return {'kernel': '7.3.3-gta4xlve', 'samples': rows,
            'all_20_samples_exactly_match_board_lookup': True,
            'nonvolatile_block_nodes_verified_ro': len(guards),
            'internal_filesystems_mounted': False,
            'gauge_label': 'SM5714 SRAM sensor (not battery thermistor)',
            'critical_native_hashes_match': {name: True for name in expected},
            'managed_charging_qualified': False, 'desktop_tested': False}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('log', type=Path)
    parser.add_argument('--baseline-inventory', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    repo = Path(__file__).resolve().parents[1]
    baseline = json.loads(args.baseline_inventory.read_text())
    expected = {r['name']: r['sha256'] for r in baseline['partition_readbacks']}
    expected['boot'] = json.loads((repo / 'docs/build-records/temperature/candidate-validation.json').read_text())['candidate']['outputs']['boot']['sha256']
    points = json.loads((repo / 'docs/build-records/temperature/recovery-sensor-comparison.json').read_text())['lookup_table']
    # Do not use -O: assertions intentionally stop invalid evidence admission.
    if not __debug__:
        raise SystemExit('Run without Python optimization (-O).')
    result = validate(args.log.read_text(), expected, points)
    args.output.write_text(json.dumps(result, indent=2) + '\n')
    print('PASS: 20 exact ADC matches, labelled gauge, RO/RAM-only guard and five native hashes.')


if __name__ == '__main__':
    main()

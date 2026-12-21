#!/usr/bin/env python3
"""Offline negative DTB fixtures: prove the local binding additions stay narrow."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('dtb', type=Path)
    parser.add_argument('schema', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)

    def validate(path):
        result = subprocess.run(['dt-validate', '-s', str(args.schema), str(path)],
                                capture_output=True, text=True)
        if result.returncode:
            raise RuntimeError('Validator process failed: ' + result.stderr)
        return result.stdout + result.stderr

    if validate(args.dtb).strip():
        raise RuntimeError('Positive fixture is not schema-clean')
    cdsp = '/soc@0/remoteproc@8300000'
    lpass = '/soc@0/pinctrl@627c0000'
    # Resolve the bus paths from the tree rather than assuming inherited QUP names.
    def nodes(node='/'):
        yield node
        children = subprocess.check_output(['fdtget', '-l', str(args.dtb), node], text=True).split()
        for child in children:
            yield from nodes(node.rstrip('/') + '/' + child)
    all_nodes = list(nodes())
    bt = next(n for n in all_nodes if n.endswith('/bluetooth'))
    amp = next(n for n in all_nodes if n.endswith('/codec@4c'))
    tests = [
        ('cdsp-wrong-fallback', cdsp, 'compatible', 's',
         ['qcom,sc7180-cdsp-pas', 'qcom,sm6350-mpss-pas'], 'compatible'),
        ('cdsp-six-names', cdsp, 'interrupt-names', 's',
         ['wdog', 'fatal', 'ready', 'handover', 'stop-ack', 'shutdown-ack'], 'interrupt-names'),
        ('mpss-still-needs-six', cdsp, 'compatible', 's',
         ['qcom,sm6350-mpss-pas'], 'too short'),
        ('cdsp-wrong-domains', cdsp, 'power-domain-names', 's',
         ['lcx', 'lmx'], 'power-domain-names'),
        ('lpass-wrong-prefix', lpass, 'compatible', 's',
         ['qcom,invented-lpass-lpi-pinctrl', 'qcom,sc7280-lpass-lpi-pinctrl'], 'compatible'),
        ('vmon-wrong-type', amp, 'ti,vmon-slot-no', 's', ['invalid'], 'ti,vmon-slot-no'),
        ('unknown-amp-property', amp, 'ti,invented-property', 'x', ['1'], 'ti,invented-property'),
        ('unknown-bt-property', bt, 'qcom,invented-property', 'x', ['1'], 'qcom,invented-property'),
    ]
    gpio = subprocess.check_output(['fdtget', '-t', 'x', str(args.dtb), bt, 'swctrl-gpios'], text=True).split()
    tests.append(('bt-too-many-gpios', bt, 'swctrl-gpios', 'x', gpio + gpio, 'swctrl-gpios'))
    results = []
    for name, node, prop, kind, values, expected in tests:
        fixture = args.output / (name + '.dtb')
        shutil.copyfile(args.dtb, fixture)
        subprocess.run(['fdtput', '-t', kind, str(fixture), node, prop, *values], check=True)
        diagnostics = validate(fixture)
        (args.output / (name + '.log')).write_text(diagnostics)
        if expected not in diagnostics:
            raise AssertionError('Mutation was not rejected as expected: ' + name)
        results.append({'fixture': name, 'rejected': True, 'expected_diagnostic': expected})
    print(json.dumps({'positive_schema_clean': True, 'negative_fixtures': results,
                      'hardware_admitted': False}, indent=2))


if __name__ == '__main__':
    main()

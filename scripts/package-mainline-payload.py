#!/usr/bin/env python3
"""Build a local UNSIGNED boot payload with pinned AOSP tools. Never finalizes/flashes."""
import argparse
import gzip
import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import stat
import struct
import subprocess
import sys

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('inspector', HERE / 'inspect-mainline-boot.py')
inspector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(inspector)
PARTITION = 96 * 1024 * 1024
MAX_PAYLOAD = 80 * 1024 * 1024  # Engineering budget, not an admitted AVB reservation.


def require(condition, message):
    if not condition:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def regular(path, limit):
    path = Path(path).absolute()
    require(not any(p.is_symlink() for p in [path, *path.parents]), 'Symlink input refused')
    require(stat.S_ISREG(path.stat().st_mode), 'Input must be a regular file')
    require(path.stat().st_size <= limit, 'Input exceeds size budget')
    return path.read_bytes()


def gunzip(data, limit):
    with gzip.GzipFile(fileobj=io.BytesIO(data)) as stream:
        output = stream.read(limit + 1)
    require(len(output) <= limit, 'Expanded component exceeds size budget')
    return output


def cpio_files(data):
    """Read newc metadata without extracting untrusted names or following links."""
    result = {}
    pos = 0
    while True:
        require(len(result) < 20000 and pos + 110 <= len(data), 'Truncated/oversized cpio')
        require(data[pos:pos+6] == b'070701', 'Expected newc archive')
        fields = [int(data[pos+6+i*8:pos+14+i*8], 16) for i in range(13)]
        mode, uid, gid, size, namesize = fields[1], fields[2], fields[3], fields[6], fields[11]
        require(0 < namesize <= 4096 and pos + 110 + namesize <= len(data), 'Invalid cpio name')
        name_bytes = data[pos+110:pos+110+namesize]
        require(name_bytes[-1:] == b'\0', 'Unterminated cpio name')
        name = name_bytes[:-1].decode('utf-8')
        pos = (pos + 110 + namesize + 3) & ~3
        require(pos + size <= len(data), 'Truncated cpio content')
        content = data[pos:pos+size]
        pos = (pos + size + 3) & ~3
        if name == 'TRAILER!!!':
            require(not any(data[pos:]), 'Unexpected cpio trailing content')
            break
        require(not name.startswith('/') and '..' not in Path(name).parts, 'Unsafe cpio path')
        name = str(Path(name))
        require(name not in result and uid == 0 and gid == 0, 'Duplicate path/non-root archive owner')
        result[name] = (mode, content)
    for name in ['init', 'usr/lib/systemd/systemd', 'etc/systemd/system/p613-diagnostic.target',
                 'usr/local/libexec/p613-storage-guard']:
        require(name in result, 'Missing root-chain file: ' + name)
    require(result['init'][0] & 0o111, 'Init is not executable')
    pid1 = result['usr/lib/systemd/systemd'][1]
    require(pid1[:4] == b'\x7fELF' and len(pid1) >= 20 and
            struct.unpack_from('<H', pid1, 18)[0] == 183, 'PID1 is not AArch64 ELF')
    require('etc/p613-mainline/VM_SELFTEST_ONLY' not in result, 'VM fixture must not be packaged')
    require(not result.get('etc/fstab', (0, b''))[1].strip(), 'Disk mounts are forbidden')
    require(not any(n.startswith(('usr/lib/modules/', 'usr/lib/firmware/')) for n in result),
            'Modules/firmware require a separate service-admission review')
    return result


def header_fields(data):
    return {name: struct.unpack_from(fmt, data, offset)[0] for name, fmt, offset in [
        ('kernel_addr', '<I', 12), ('ramdisk_addr', '<I', 20), ('second_addr', '<I', 28),
        ('tags_addr', '<I', 32), ('os_version', '<I', 44), ('dtb_addr', '<Q', 1652)]} | {
            'board': data[48:64].split(b'\0', 1)[0].decode('ascii')}


def build(plan_path, tools, output):
    plan_path = Path(plan_path).absolute()
    plan = json.loads(regular(plan_path, 1024*1024))
    require(plan['kind'] == 'gate2_unsigned_payload_plan' and plan['root'] == 'ram-only-systemd',
            'Unreviewed plan/root kind')
    require(plan['template_provenance']['kind'] in ['fresh-private-readback', 'synthetic-test-fixture'],
            'Template provenance must be explicit')
    pin = json.loads((HERE.parent / 'configs/mainline/aosp-boot-tools.json').read_text())
    tools = Path(tools).absolute()
    for name, expected in pin['files'].items():
        require(digest(regular(tools/name, 1024*1024)) == expected, 'AOSP tool checksum mismatch')
    inputs = {}
    for name, limit in [('template', PARTITION), ('kernel', 32*1024*1024),
                        ('ramdisk', 64*1024*1024), ('dtb', 2*1024*1024), ('dt_validation', 1024*1024)]:
        item = plan[name]
        path = Path(item['path'])
        path = path if path.is_absolute() else plan_path.parent/path
        data = regular(path, limit)
        require(digest(data) == item['sha256'], name + ' SHA256 mismatch')
        inputs[name] = data
    template = inputs['template']
    structure = inspector.inspect(template, PARTITION, plan['template']['sha256'])
    fields = header_fields(template)
    require(fields == plan['reviewed_header'], 'Header differs from explicit review')
    require(not any(ord(c) < 32 for c in fields['board']), 'Invalid board name')
    tokens = plan['cmdline']
    require(isinstance(tokens, list) and all(isinstance(t, str) for t in tokens), 'Cmdline must be token list')
    require(tokens.count('p613.mode=diagnostic') == 1, 'Explicit diagnostic mode missing/duplicated')
    for token in tokens:
        require(token and token.isascii() and not any(c.isspace() for c in token), 'Invalid cmdline token')
        require(token in ['p613.mode=diagnostic', 'panic=-1', 'ro'] or
                token.startswith(('console=', 'earlycon=', 'loglevel=')), 'Unreviewed cmdline token: ' + token)
    command = ' '.join(tokens)
    require(len(command) < 1535, 'Cmdline exceeds header capacity')
    raw_kernel = gunzip(inputs['kernel'], 256*1024*1024)
    require(len(raw_kernel) >= 64 and raw_kernel[56:60] == b'ARM\x64', 'Not an ARM64 Image.gz')
    image_bytes = struct.unpack_from('<Q', raw_kernel, 16)[0]
    require(64 <= image_bytes <= 256*1024*1024, 'Unreviewed kernel memory size')
    archive = cpio_files(gunzip(inputs['ramdisk'], 128*1024*1024))
    validation = json.loads(inputs['dt_validation'])
    require(validation['schema_validation_passed'] and validation['identity_passed'] and
            validation['range_merge_checks_passed'] and not validation['errors'], 'DT validation has not passed')
    require(digest(inputs['dtb']) in validation['artifact_sha256'].values(), 'DT validation is stale')
    require(inputs['dtb'][:4] == b'\xd0\x0d\xfe\xed' and
            struct.unpack_from('>I', inputs['dtb'], 4)[0] == len(inputs['dtb']), 'Invalid/trailing DTB')
    load_mode = plan.get('load_address_mode', 'absolute-load-addresses')
    if load_mode == 'absolute-load-addresses':
        ranges = [(fields['kernel_addr'], image_bytes), (fields['ramdisk_addr'], len(inputs['ramdisk'])),
                  (fields['dtb_addr'], len(inputs['dtb']))]
        for i, (start, size) in enumerate(ranges):
            require(start > 0, 'Unreviewed zero load address')
            for other, length in ranges[i+1:]:
                require(start + size <= other or other + length <= start, 'Overlapping component load ranges')
        load_checks = 'pairwise absolute ranges only; actual firmware/RAM ownership unverified'
    elif load_mode == 'observed-relocated-header-fields':
        require(plan['template_provenance']['kind'] == 'fresh-private-readback', 'Relocation needs a real readback')
        item = plan['relocation_evidence']
        evidence_path = Path(item['path'])
        evidence_path = evidence_path if evidence_path.is_absolute() else plan_path.parent/evidence_path
        evidence_data = regular(evidence_path, 1024*1024)
        require(digest(evidence_data) == item['sha256'], 'Relocation evidence SHA256 mismatch')
        evidence = json.loads(evidence_data)
        require(evidence['kind'] == 'fresh-recovery-observation' and
                evidence['boot_template_sha256'] == plan['template']['sha256'], 'Wrong relocation provenance')
        require(evidence['model'] == 'SM-P613' and evidence['three_way_readback_hashes_verified'], 'Unverified observation')
        for name in ['kernel_addr', 'ramdisk_addr', 'tags_addr', 'dtb_addr']:
            require(fields[name] == evidence['recovery_header_fields'][name], 'Boot/recovery nominal fields differ')
        require(evidence['observed_initrd_end'] - evidence['observed_initrd_start'] ==
                evidence['recovery_ramdisk_bytes'] > 0, 'Recovery initrd size does not match header')
        require(evidence['observed_initrd_start'] != fields['ramdisk_addr'] and
                evidence['observed_kernel_code_start'] != fields['kernel_addr'], 'No relocated placement observed')
        inputs['relocation_evidence'] = evidence_data
        load_checks = 'nominal fields preserved; recovery proves relocation; candidate physical placement unverified'
    else:
        raise ValueError('Unreviewed load-address semantics')
    output = Path(output).absolute()
    require(not any(p.is_symlink() for p in [output, *output.parents]), 'Symlink output refused')
    require(not output.exists() and output.parent.is_dir(), 'Output must be a new local directory')
    output.mkdir(mode=0o700)
    try:
        for name in ['kernel', 'ramdisk', 'dtb']:
            (output/name).write_bytes(inputs[name])
        payload = output/'boot.unsigned-payload'
        cmd = [sys.executable, str(tools/'mkbootimg.py'), '--header_version', '2', '--pagesize', '4096',
               '--base', '0', '--kernel_offset', str(fields['kernel_addr']),
               '--ramdisk_offset', str(fields['ramdisk_addr']), '--second_offset', str(fields['second_addr']),
               '--tags_offset', str(fields['tags_addr']), '--dtb_offset', str(fields['dtb_addr']),
               '--board', fields['board'], '--cmdline', command]
        version, patch = fields['os_version'] >> 11, fields['os_version'] & 2047
        if version:
            cmd += ['--os_version', f'{version >> 14}.{(version >> 7) & 127}.{version & 127}']
        if patch:
            cmd += ['--os_patch_level', f'{2000 + (patch >> 4):04}-{patch & 15:02}']
        for name in ['kernel', 'ramdisk', 'dtb']:
            cmd += ['--'+name, str(output/name)]
        env = dict(os.environ, PYTHONDONTWRITEBYTECODE='1')
        subprocess.run(cmd + ['-o', str(payload)], env=env, check=True, capture_output=True)
        assembled = regular(payload, MAX_PAYLOAD)
        require(header_fields(assembled) == fields, 'Generated header failed roundtrip')
        require(len(assembled) < PARTITION, 'Payload exceeds partition')
        with (output/'aosp-unpack.txt').open('w') as unpack_log:
            subprocess.run([sys.executable, str(tools/'unpack_bootimg.py'), '--boot_img', str(payload),
                            '--out', str(output/'roundtrip')], env=env, check=True,
                           stdout=unpack_log, stderr=subprocess.PIPE)
        for name in ['kernel', 'ramdisk', 'dtb']:
            require((output/'roundtrip'/name).read_bytes() == inputs[name], 'AOSP component roundtrip mismatch')
        report = {'result': 'UNSIGNED_PAYLOAD_ONLY_NOT_FOR_FLASHING', 'flash_ready': False,
                  'hardware_admitted': False, 'authentication_verified': False,
                  'authentication_metadata_copied': False, 'finalization_implemented': False,
                  'template_provenance': plan['template_provenance'], 'aosp_tools': pin,
                  'inputs': {n: digest(d) for n,d in inputs.items()}, 'payload_sha256': digest(assembled),
                  'payload_bytes': len(assembled), 'payload_budget_bytes': MAX_PAYLOAD,
                  'root_archive_entries': len(archive), 'root': 'ram-only-systemd', 'cmdline': command,
                  'template_structure': structure, 'reviewed_header': fields,
                  'load_address_mode': load_mode, 'load_range_checks': load_checks,
                  'candidate_physical_placement_verified': False}
        (output/'report.json').write_text(json.dumps(report, indent=2)+'\n')
        (output/'NOT_FOR_FLASHING.txt').write_text('Unsigned intermediate only. No AVB footer or partition padding.\n')
        return report
    except Exception:
        shutil.rmtree(output)
        raise


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--plan', type=Path, required=True)
    parser.add_argument('--aosp-tools', type=Path, required=True)
    parser.add_argument('--output-dir', type=Path, required=True)
    args = parser.parse_args()
    try:
        report = build(args.plan, args.aosp_tools, args.output_dir)
    except (OSError, ValueError, KeyError, struct.error, subprocess.CalledProcessError) as error:
        parser.exit(1, str(error)+'\n')
    print(json.dumps(report, indent=2))


if __name__ == '__main__':
    main()

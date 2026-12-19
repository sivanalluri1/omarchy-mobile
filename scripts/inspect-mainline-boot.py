#!/usr/bin/env python3
"""Read-only SM-P613 v2 boot-template inspection. Never creates an image."""
import argparse
import hashlib
import json
from pathlib import Path
import struct


class InvalidBoot(ValueError):
    pass


def require(condition, message):
    if not condition:
        raise InvalidBoot(message)


def inspect(data, partition_bytes, expected_sha256):
    require(partition_bytes == 96 * 1024 * 1024, 'Unreviewed BOOT partition size')
    require(len(data) == partition_bytes, 'Require a complete BOOT partition readback')
    require(len(expected_sha256) == 64 and all(c in '0123456789abcdef' for c in expected_sha256),
            'Expected hash must be a lowercase SHA256 from fresh private inventory')
    digest = hashlib.sha256(data).hexdigest()
    require(digest == expected_sha256, 'Template SHA256 mismatch')
    require(data[:8] == b'ANDROID!', 'Invalid boot magic')
    u32 = lambda offset: struct.unpack_from('<I', data, offset)[0]
    require(u32(40) == 2, 'Only Android boot header v2 is reviewed')
    require(u32(36) == 4096, 'Unexpected page size')
    require(u32(1644) == 1660, 'Unexpected v2 header size')
    require(u32(24) == 0 and u32(1632) == 0 and struct.unpack_from('<Q', data, 1636)[0] == 0,
            'Second stage/recovery DTBO is unsupported; do not silently skip sections')
    sizes = [u32(8), u32(16), u32(1648)]
    require(sizes[0] > 0 and sizes[2] >= 40, 'Missing kernel/DTB')
    align = lambda size: (size + 4095) // 4096 * 4096
    offsets = [4096, 4096 + align(sizes[0]), 4096 + align(sizes[0]) + align(sizes[1])]
    payload_end = offsets[2] + align(sizes[2])
    require(payload_end <= len(data) - 64, 'Components exceed partition/footer bounds')
    dtb = data[offsets[2]:offsets[2]+sizes[2]]
    require(dtb[:4] == b'\xd0\x0d\xfe\xed', 'DTB magic mismatch')
    total = struct.unpack_from('>I', dtb, 4)[0]
    require(40 <= total <= len(dtb), 'DTB total size exceeds declared component')
    require(data[-64:-60] == b'AVBf', 'Expected AVB footer; missing/unknown tail is rejected')
    magic, major, minor, original_size, vbmeta_offset, vbmeta_size, reserved = struct.unpack_from('>4sIIQQQ28s', data, len(data)-64)
    require(major == 1 and reserved == bytes(28), 'Unreviewed AVB footer')
    require(payload_end <= original_size <= vbmeta_offset, 'AVB original payload/offset mismatch')
    require(vbmeta_size >= 256 and vbmeta_offset + vbmeta_size <= len(data)-64,
            'AVB metadata outside partition')
    metadata = data[vbmeta_offset:vbmeta_offset+vbmeta_size]
    require(metadata[:4] == b'AVB0', 'AVB metadata magic mismatch')
    auth_size, aux_size = struct.unpack_from('>QQ', metadata, 12)
    require(256 + auth_size + aux_size == vbmeta_size, 'AVB metadata block sizes mismatch')
    algorithm = struct.unpack_from('>I', metadata, 28)[0]
    command = data[64:576].split(b'\0',1)[0] + data[608:1632].split(b'\0',1)[0]
    require(b'skip_initramfs' not in command.split(), 'Template bypasses the planned initramfs')
    return {
        'template_sha256': digest, 'partition_bytes': len(data), 'header_version': 2,
        'page_size': 4096, 'header_bytes': 1660,
        'component_sizes': dict(zip(['kernel','ramdisk','dtb'],sizes)),
        'component_offsets': dict(zip(['kernel','ramdisk','dtb'],offsets)),
        'avb': {'footer_version':[major,minor], 'original_image_size':original_size,
                'vbmeta_offset':vbmeta_offset,'vbmeta_size':vbmeta_size,'algorithm_id':algorithm},
        'authentication_verified': False,
        'result': 'STRUCTURE_ONLY_NOT_FLASH_AUTHORIZATION',
        'requirements': ['Independently verify AVB descriptors/signatures and actual device policy',
                         'Supply a new explicit diagnostic initramfs, cmdline and reviewed DTB',
                         'Recreate metadata using established tools; never copy template tail',
                         'No change to boot trust/rollback policy or vbmeta partition']}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('template',type=Path)
    parser.add_argument('--partition-bytes',type=int,required=True)
    parser.add_argument('--expected-sha256',required=True)
    args = parser.parse_args()
    try:
        result = inspect(args.template.read_bytes(), args.partition_bytes, args.expected_sha256)
    except (OSError, ValueError, struct.error) as error:
        parser.exit(1, str(error)+'\n')
    print(json.dumps(result,indent=2))


if __name__ == '__main__':
    main()

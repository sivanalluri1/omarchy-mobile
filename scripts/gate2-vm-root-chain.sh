#!/bin/bash
# Offline ARM64 process/boot-chain proof. This script never addresses a USB device.
set -euo pipefail
[ -f /work/vm-block-fixture.raw ] || truncate -s 16M /work/vm-block-fixture.raw
[ ! -L /work/vm-block-fixture.raw ] && [ -f /work/vm-block-fixture.raw ]
cp /artifacts/ram-systemd-vm-fixture.cpio.gz /work/ram-systemd-vm-fixture.cpio.gz
gzip -dc /components/kernel-export/Image.gz | cmp - /kernel/out/arch/arm64/boot/Image
qemu=(qemu-system-aarch64 -accel tcg,thread=multi -machine virt,gic-version=3
    -cpu max -smp 2 -m 1536 -nographic -nodefaults -serial stdio -monitor none
    -no-reboot -kernel /kernel/out/arch/arm64/boot/Image
    -initrd /work/ram-systemd-vm-fixture.cpio.gz
    -drive if=none,id=guardfixture,file=/work/vm-block-fixture.raw,format=raw
    -device virtio-blk-device,drive=guardfixture)
base='console=ttyAMA0 earlycon=pl011,0x9000000 p613.mode=diagnostic panic=-1'
timeout 90 "${qemu[@]}" -append "$base" > /export/vm-positive.log 2>&1
grep -q 'P613_VM_SYSTEMD_CHAIN_PASS' /export/vm-positive.log
grep -q 'reboot: Power down' /export/vm-positive.log
set +e
timeout 12 "${qemu[@]}" -append "$base root=/dev/vda" > /export/vm-forbidden-root.log 2>&1
code=$?
set -e
[ "$code" = 124 ]
grep -q 'P613_CHAIN_STOP: unreviewed option: root=/dev/vda' /export/vm-forbidden-root.log
! grep -q 'P613_VM_SYSTEMD_CHAIN_PASS' /export/vm-forbidden-root.log
qemu-system-aarch64 --version > /export/qemu-version.txt
sha256sum /kernel/out/arch/arm64/boot/Image /artifacts/*.cpio.gz > /export/vm-inputs.sha256
printf '{"positive_chain_passed":true,"forbidden_disk_root_rejected":true,"hardware_admitted":false,"scope":"ARM64 virt fixture; no Samsung peripheral or authentication proof"}\n' > /export/vm-validation.json

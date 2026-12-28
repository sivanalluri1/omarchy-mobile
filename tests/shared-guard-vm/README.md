# Omamobile's shared storage guard on this tablet's disk layout

Runs Omamobile's unmodified `initramfs/init` in ARM64 VMs, on the tablet's own
kernel, against six empty disks with the SM-P613's real partition table
(`layout.txt`, 4096-byte blocks). No tablet and no tablet data.

    mkdir in && cp wait-init control-init root-init layout.txt in/
    cp OMAMOBILE/initramfs/init in/init; cp KERNEL/Image.gz in/
    docker volume create p613-guard-test
    R="docker run --rm -v p613-guard-test:/v -v $PWD:/g:ro -v $PWD/in:/in:ro"
    $R alpine:3 sh /g/stage.sh
    $R omarchy-p613-alarm:build bash /g/disks.sh
    $R -e T=90 -e CASES="userdata control plain" IMAGE_WITH_QEMU bash /g/run.sh

Logs are in the volume under `run/`. `held`, `nolist`, `badlabel` and `plain`
stay in the initramfs, so they end at the time limit `T` (seconds).
Result: `docs/build-records/shared-guard-vm-test.json`.

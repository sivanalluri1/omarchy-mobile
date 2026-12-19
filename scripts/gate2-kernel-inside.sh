#!/bin/bash
# Offline container only. /src and /out are SSD directories, never device nodes.
set -euo pipefail
[ -d /src/arch/arm64 ] && [ -d /out ]
[ "$(uname -m)" = aarch64 ]
cp /port/configs/config-7.3.3-gta4xlve /out/maintainer.config
cp /out/maintainer.config /out/.config
make -C /src O=/out ARCH=arm64 olddefconfig
cp /out/.config /out/config.olddefconfig
# Debug symbols are unnecessary for first offline diagnostic artifacts; retain
# every runtime driver setting and record the explicit config change.
/src/scripts/config --file /out/.config -d DEBUG_INFO -d DEBUG_INFO_DWARF5 -e DEBUG_INFO_NONE
make -C /src O=/out ARCH=arm64 olddefconfig
make -C /src O=/out ARCH=arm64 W=1 DTC_FLAGS=-@ -j4 Image.gz qcom/sm7125-samsung-gta4xlve.dtb modules
make -C /src O=/out ARCH=arm64 INSTALL_MOD_PATH=/out/modules-install modules_install
make -s -C /src O=/out ARCH=arm64 kernelrelease > /out/kernelrelease.txt
sha256sum /out/arch/arm64/boot/Image.gz /out/arch/arm64/boot/dts/qcom/sm7125-samsung-gta4xlve.dtb > /out/SHA256SUMS

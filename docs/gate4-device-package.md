# Gate 4 device package: Wi-Fi, speakers and storage

Status: the kernel fix, firmware layout and rmtfs/tqftpserv commands passed a RAM
trial on 2026-12-24 (`build-records/input-graphics/gate4-speaker-wifi-trial.json`).
The installed package and its units run on the tablet.

## Wi-Fi: corrected requirements

The 2026-12-24 remoteproc record says Wi-Fi needs `board-2.bin` and `rmtfs`.
Reading ath10k 7.3.3, rmtfs 1.3 and tqftpserv 1.3 changes that list:

| Need | Why | State |
| --- | --- | --- |
| `ath10k/WCN3990/hw1.0/firmware-5.bin` | ath10k will not probe without it | Pinned linux-firmware copy in `downloads/ath10k-wcn3990/` on the SSD |
| `qcom/sm7125/gta4xlve/wlanmdsp.mbn` | The modem fetches it through tqftpserv, which searches only the remoteproc firmware directory | Was staged in the ath10k directory; the staging tool moves it |
| `tqftpserv` | Serves that file | Upstream package |
| `rmtfs -r -P -s` | MPSS does not boot by itself; `-s` starts it, `-r` keeps modem writes in RAM | Upstream package plus our drop-in |
| `ath10k/WCN3990/hw1.0/board.bin` | This model's calibration | Read from the tablet's vendor image, hash matches |
| No `board-2.bin` | ath10k tries it first. linux-firmware's copy has generic `qmi-board-id=ff` and `=67` entries that could replace our calibration | Preflight refuses it |

The kernel's `qcom_pd_mapper` already covers sm7125 including `wlan_pd`, so the
userspace pd-mapper is not used.

`board.bin` is Samsung's `wlan/qca_cld/bdwlan.bin`, SHA256 `a3b0033a…`, the file
the 4.14 prototype used. It lives in the vendor image inside `super`, which the
saved readbacks do not include. The `bdwlan.*` files in the saved `apnhlos`
image are different files (`bdwlan.bin` there is `902d380c…`); do not
substitute them. Read it from the tablet, read-only, in Lineage Recovery and
match the hash. If vendor has since changed, stop and review; do not edit the pin.

    python3 scripts/stage-gate4-wifi-firmware.py --base <old stage> \
      --firmware5 <firmware-5.bin> --board <bdwlan.bin> --out <new stage>

`rmtfs.service` runs `gta4xlveu-radio-check` first and does not start the modem
if any file is wrong or a modem partition is writable.

## Speakers

`tas2562_probe()` ignores the return value of `tas2562_parse_dt()`. When the
shared reset GPIO94 was not ready, the deferral was lost and both amplifiers
bound with an error pointer as their reset line. Loading `gpio-shared-proxy`
later cannot repair that. The fix is both:

- `patches/mainline/audio/7.3.3/0001-*`: retry the probe on deferral.
- `configs/mainline/gate4.config`: build the proxy in, so a retry succeeds.

The patched file compiles without warnings using the recorded build command, and
`olddefconfig` changes only that one option. The full kernel was not rebuilt.

The desktop must send 16-bit samples: with `S24_LE`, PipeWire's own choice, sound
was almost inaudible (`vendor/wireplumber/50-gta4xlveu-speaker.conf`).

The UCM profile covers speakers only, set to -12 dB (the loudest level tested) with amplifier gain
untouched. Control names come from driver source and are unconfirmed on hardware.
Separate open fault: the ADSP rejected AFE clock votes (`-22`, then `-110`) for
`va_macro`. It may affect microphones and headset; its cause is not known.

## Trial order

1. Rebuild with the patch and config, check module ABI, package BOOT only, review.
2. In recovery, read `bdwlan.bin` and stage firmware.
3. RAM-only trial: both amplifiers probe with no `-ENXIO`; list the mixer
   controls and compare with UCM; then a quiet left/right tone.
4. Same boot: start `rmtfs`. Expect the `qmi chip_id … board_id …` line, then
   `wlan0`, then a scan. Keep USB SSH and the recovery deadline throughout.

## Persistent root on userdata

ext4 labelled `omamobile-root` on `userdata` (sda31), kernel and rescue in BOOT.
Writes: BOOT and `userdata` only. This erased all Android user data, with the
owner's approval.

Start order (`native/mainline/persistent-root`):

1. The unchanged guard makes every block device read-only.
2. `boot_root` requires `userdata` at its exact place, number and size, with the
   right label. It then opens `userdata` and its disk, checks that nothing else is
   writable, removes the `/dev/sda` node and switches to the installed system.
   The kernel refuses writes to a partition whose whole disk is read-only, so the
   disk itself cannot stay closed.
3. Anything unexpected closes the storage again and starts the RAM rescue.
4. Each start raises `/var/lib/omamobile/root-boot-pending`;
   `omamobile-gta4xlveu-boot-ok` removes it once login, SSH, USB and the guard are
   up. After three unfinished starts the rescue runs once.
   To ask for the rescue: `echo 3 >/var/lib/omamobile/root-boot-pending; sync`.

In the installed system `omamobile-gta4xlveu-storage-guard` repeats the check
every 5 s and reboots to recovery if it fails. udev cannot read partition names
without `/dev/sda`, so our rule makes the `by-partlabel` links from the kernel's
names, and the root is found by its file system label.

| Step | Script |
| --- | --- |
| Full app list on top of the shell root | `scripts/gate4-persistent-packages-inside.sh` |
| Kernel modules, device package, clean state | `scripts/gate4-persistent-finish-inside.sh` |
| First boot in a container | `scripts/gate4-shell-firstboot-inside.sh /p` |
| Settings, checks, ext4 image | `scripts/gate4-persistent-image-inside.sh [image]` |
| Ramdisk | `scripts/gate4-persistent-ramdisk-inside.sh` |
| VM tests: handover cases, and the real root | `scripts/gate4-persistent-vm-test.sh`, `scripts/gate4-persistent-vm-root.sh` |

Way back: Lineage Recovery is unchanged; restore the saved BOOT, then format data.

## Omamobile shell in RAM (passed on the tablet 2026-12-24)

Omamobile's published, signed packages plus our device package, run entirely
from tablet RAM. Working files: `build/gate4-shell-root` on the SSD; prepared
root: Docker volume `omarchy-p613-gate4-shell-root`.

| Step | Script |
| --- | --- |
| Check the Arch ARM tarball and keyrings against upstream's pinned keys | `scripts/gate4-shell-verify-keys.sh` |
| Build container | `scripts/gate4-shell-container-setup.sh` |
| Device packages (qrtr, rmtfs, tqftpserv, ours) | `scripts/gate4-shell-device-packages.sh` |
| Install 614 packages from `configs/mainline/gate4-shell-packages.txt` | `scripts/gate4-shell-root-inside.sh` |
| Modules, firmware, USB link, SSH | `scripts/gate4-shell-finish-inside.sh` |
| Omamobile's own first boot, in a container | `scripts/gate4-shell-firstboot-inside.sh` |
| Tablet scale 1.6, storage guard, squashfs | `scripts/gate4-shell-pack-inside.sh` |
| Hardware trial | `scripts/gate4-shell-trial.sh` |

- Mesa and vulkan-freedreno come from Arch: Omamobile's Mesa has no freedreno.
- aquamarine comes from Arch too: the pinned 0.16.0-1 needs an older
  libdisplay-info than the repositories now have.
- `mise` and `updatedb` are not installed, so first boot reported those two steps.
- The trial hands over with `systemctl --force soft-reboot`. The recovery timer
  does not survive that, so the image starts its own 900 s timer. The storage
  guard restarts in the new root and reboots to recovery if it fails.
  The persistent root has neither trial service.

## S Pen

`modules/gta4xlve-pen-node` adds the W9021 digitizer to the running kernel, so no
boot image is needed for it. Build it against the kernel tree with
`make -C SRC O=OUT ARCH=arm64 M=DIR modules` and install it to
`/usr/lib/modules/VERSION/updates/`; a new kernel build needs a new module. The
package loads it at start, and udev then loads `wacom_w9000`.

## Front camera

`modules/gta4xlve-camera` adds the camera hardware at run time and holds the GC5035
driver; `qcom-camss.ko` is rebuilt with patches/mainline/media/7.3.3/0001. The three
modules go to `updates/`, the overlay to `/usr/lib/firmware/gta4xlve-camera.dtbo`
(`cpp` with the kernel's `scripts/dtc/include-prefixes`, then `dtc -@`). Like the pen
module they belong to one kernel build and are not owned by a package.

`gta4xlve_camera_nodes` also provides the camera NoC reset, which the camera clock driver
of kernel #8 lacks. In a new kernel, add the reset table to camcc-sc7180 instead. A camera
test must let the block power off between starts (over a second idle), as the fault
depends on the power cycle.

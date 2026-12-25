# Gate 1 boot and recovery contract

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Original Gate 1 status: source/design only. Gate 2 has since delivered an unsigned AOSP intermediate packager and VM-tested RAM/systemd root chain; see [the current boot-chain record](gate2-boot-chain.md). Final authenticated device packaging remains pending fresh inputs. The following records the original contract. Supersedes
the candidate mkboot.py workflow for our port. The first permitted future design
is a **new diagnostic initramfs with a RAM-only root**, not direct boot of the
Lineage ramdisk or an internal userdata root. Builds and hardware remain separate,
unapproved phases. No generator or flasher is introduced in Gate 1.

## Explicit inputs for a future packager

| Input | Required condition |
| --- | --- |
| BOOT template | Fresh complete 96 MiB readback from the actual SM-P613, checksum verified on device and host. Historical hashes identify old evidence only. |
| Header fields | v2, 4096-byte page, header size 1660; preserve reviewed load addresses/board/OS fields. Reject second-stage/recovery-DTBO sections until explicitly supported. |
| Kernel | Exactly the recorded candidate build, architecture/compression and digest verified; not a default path or whichever image exists. |
| Ramdisk | Explicit new minimal diagnostic initramfs with known digest, ownership, device permissions, pinned-key SSH and RAM logs. Never retain the template archive silently. |
| Cmdline | Explicit reviewed diagnostic value and changes from the template; no skip_initramfs, no internal root=, no auto-resize/format, no panic fallback to nonexistent slot A. |
| DTB | Explicit reviewed gta4xlve tree compiled with symbols, known digest, matching board/model and msm/board IDs. Full include/schema/memory review before use. |
| DTBO | Explicit overlay with matching fixups/base symbols; same reviewed complete memory map. Inspect merge offline in Gate 2, not now. |
| Authentication metadata | Inspect original footer/vbmeta policy, verify signatures/descriptors using established tools and trusted keys where applicable. Preserve actual trust/rollback policy. Never reuse opaque tail bytes, downgrade metadata requirements, or modify vbmeta to make an image pass. If metadata cannot be regenerated and validated under the reviewed device policy, stop. |
| Layout and output | Recalculate offsets/alignment, reject overflow, fit the verified partition size, generate metadata with established tools under the existing policy, and independently reparse/read back all components. No local ad-hoc signing format. |

Any future generator must take these as required inputs, write only to a new local
regular output file, refuse block devices/symlinks/overwrite, and never contact a
tablet. Separate BOOT and DTBO artifact hashes and a dry-run review precede any
future write. Do not execute the historical packager or candidate mkboot.py as a
shortcut; neither implements this new contract.

`scripts/inspect-mainline-boot.py` is a **read-only preflight**, not that generator.
It requires an expected template hash and partition size, rejects malformed
header/component/DTB/footer bounds and unsupported sections, and prints a
structural report. It deliberately says `authentication_verified: false` and
`STRUCTURE_ONLY_NOT_FLASH_AUTHORIZATION`: matching magic, sizes and a checksum
cannot verify boot authentication or the live bootloader policy. It never changes
AVB flags, writes an image, invokes a builder or executes a flash command.

The parser tests use in-memory structural buffers with no executable kernel or
valid authentication material. They cover malformed/truncated/unexpected input
and false-authentication claims; they save no image files. Actual packager
roundtrip/rejection and signed metadata tests belong to Gate 2 after authorization.

## Recovery, storage and first-boot behavior

- The proposed upstream descriptor remains `BOOT_METHOD=ram-only`, `BOOT_IMAGES=""`,
  `UFS_RW=""`; shared tools must not write this device. It is not an approved install
  profile. Future hardware-write exceptions must be separately reviewed upstream
  and with the owner, with the exact Samsung partition mapping and serial pinned.
- Our old BOOT-only runbook is insufficient. Candidate mainline requires a reviewed
  BOOT+DTBO combination. No recovery, bootloader, partition-table, vbmeta,
  firmware/calibration or identity partition writes are included. Initial root
  stays in RAM and never formats/mounts userdata or super.
- Before a hardware session: inventory firmware/boot policy and all partitions,
  obtain fresh read-only backups of all non-userdata/non-super partitions (including
  identity/calibration), verify host/device checksums, and retain a known-good
  recovery/BOOT/DTBO restore set privately. Deleted original backups cannot be
  recovered from Git. Provenance requirements cannot be satisfied using an image
  downloaded for someone else's tablet.
- Button recovery reference: Power+Volume Down forces restart; release on black,
  hold both volume buttons while attaching a USB data cable for Samsung Download
  Mode, then briefly confirm with Volume Up. Reconfirm this route on the actual
  device before any future write. No bootloader lock/unlock or erase action is
  included. Restore only the reviewed original BOOT/DTBO through the verified
  Samsung path; these instructions authorize no action now.
- Disable upstream's USB-no-host panic using its existing
  `INITRAMFS_USB_RECOVERY=no` contract (materialized as `/etc/omamobile-usb-recovery`
  containing `no`). At pinned upstream, the default otherwise crashes after a
  missing-USB timeout to trigger Pixel slot-A fallback. A single-slot tablet must
  remain alive with visible diagnostic state instead. No imaginary fallback and no
  automatic restart loop.
- Recovery SSH must be a root/init service independent of Foot/Hyprland, USB-bound,
  key-only with forwarding/passwords off. Record service timeout visibly. WLAN SSH
  is explicit/bounded only after private network provisioning; not the only way
  back. USB reliability must be tested independently of desktop responsiveness.
- Future initramfs must enumerate all internal whole disks, partitions and mapper
  devices, set them read-only with an empty name allowlist, verify the result,
  and fail closed before services if any internal path remains writable. Review
  whole-disk semantics as well as partitions: partition flags alone do not stop a
  writable parent disk. Read-only flags are a boot policy, not a boundary against
  a root process intentionally undoing them. Do not enable installer, root-grow,
  boot-success, boot-update or privileged container writers.

## Board inheritance review

| Area | Source decision / remaining validation |
| --- | --- |
| Identity | Kernel `samsung,gta4xlve` / SM7125; proposed Wi-Fi package gta4xlveu. Board id `<0x22 0>` in candidate; verify our live revision before matching. |
| Charger | Apply telemetry-only follow-up; remove inherited 1300/1300/225 mA/autostop properties. No managed charger accepted. |
| Fuel gauge | Apply SOC-error return fix; standard uV/uA; modeled full/current capacity must be labeled, not treated as learned health. |
| Panel | Candidate BOE TV104WUM 1200x2000 matches our recorded family; +/−5.5 V bias code and power/reset sequence still require board-specific validation. |
| Touch | HX83102E SPI6, GPIO CS62/IRQ9/reset32; removes inherited ST touchscreen and reserved GPIO59–62. Do not infer S Pen support. |
| Audio | Amplifiers on I2C0 at 0x4c/0x4d, shared GPIO94, quinary MI2S SD1. Review shared-reset acquisition and codec error handling; do not copy vendor mixer controls or phone micbias thresholds blindly. |
| Hall/buttons | Candidate maps lid to TLMM93 rather than pen-attachment PMIC GPIO10; no false closed-lid policy. Actual GPIO/polarity to confirm. |
| USB | Peripheral-only, high-speed; retain role limitation. LPM/PHY adjustments remain unverified fixes. Type-C/OTG is not enabled by generic kernel config. |
| DSP/RMTFS | MPSS can be needed for WLAN on a Wi-Fi product. No writable access to physical NV partitions; review remoteproc memory assignment and copied shadow-store ABI. |
| Memory | Inherited map includes TZ 0x80b00000/0x7100000, MPSS 0x8b000000/0x8900000, WLAN 0x93900000/0x200000, ADSP 0x93c00000/0x3e00000, CDSP 0x98900000/0x1e00000 and QSEE 0x9e000000/0x2000000. Board adds splash 0x9c000000/0x1700000 and RMTFS 0xf3700000/0x202000. Review complete final DT/firmware memory ownership and aliases, not just these listed regions. |
| Ramoops | Common DTS already has `ramoops@b4600000`; the overlay targets the same node and adds no-map rather than intentionally allocating a second buffer. Verify merged result and all reserved ranges offline in Gate 2. |
| Phone leftovers | Common DTS enables vibrator GPIO57, WCD codec/micbias/headset thresholds and many regulators/thermal nodes inherited from phones. Keep feature claims off until matched to our board; do not blanket-disable rails required by DSP/display. |
| Power | Sleep config and Hall fix are not suspend evidence. No old pm_async workaround or automatic sleep until the new kernel has measured, bounded qualification. |

This completes a source-level inheritance review, not a compiled-DT validation or
hardware calibration review. Full include tree, bindings and memory ownership
remain explicit checks before hardware use.

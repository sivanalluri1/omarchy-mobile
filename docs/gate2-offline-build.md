# Gate 2 offline build record — blocked before hardware

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Owner authorized Gate 2 builds and offline validation only. No tablet inspection,
ADB/SSH, reboot, mount or flash is permitted in this phase. Host download and
container tooling is separate from device access. Kernel compilation and initramfs
assembly run with Docker networking disabled after their dependencies are fetched.

## Storage and provenance

The attached volume is `/Volumes/Siva`; project files use only
`/Volumes/Siva/Development/OmarchyGate2`. The volume is NTFS, so the project creates
its own 120 GiB maximum case-sensitive APFS sparsebundle and mounts it at
`/Volumes/OmarchyGate2`. It does not repartition or reformat the SSD. Downloads,
source snapshots, logs and exported build artifacts live in this workspace.

The first bind-mounted kernel compile was stopped because virtual filesystem I/O
held CPU utilization near 1%. Compilation uses the disposable Linux Docker volume
`omarchy-p613-gate2-kernel-work` instead; results are exported to SSD. This scratch
volume is project-owned and is not a retained backup. Internal free space is
monitored. Docker images are project-named; no unrelated resource pruning occurs.

Toolchain: Debian trixie ARM64, GCC 14.2 and LLVM 19 installed, plus dt-schema.
The maintainer config names GCC 15.2, so this is source/config reproduction with a
different compiler, not a byte-identical reproduction. Both package/compiler
versions and image identities are recorded. The initial toolchain build lacked
Python development headers for pylibfdt; adding them resolved that dependency.

Sources: Linux 7.3.3 archive pinned to commit
`d50d994bffa3c7c6db2d8bc4c5f0c55e3f46b0cd`, candidate port pinned to
`ac40ad2236515ed363f589ae9ffce851e01a2290`, then both Gate 1 follow-up patches.
All 27 patches applied to the complete source tree. Candidate patch 09 has a
trailing-whitespace warning, retained in the private log rather than silently
rewriting an external patch. Source archive and artifact hashes follow at completion.

## Intended products and boundaries

- Image.gz, board DTB (with `-@` symbols), complete configured modules, config and
  version provenance. W=1 build; debug information explicitly disabled to bound
  storage, leaving runtime driver selections to olddefconfig/compiler compatibility.
- Compiled overlay, offline merge and reserved-memory/identity checks; device-tree
  schema results with warnings/failures reported rather than treated as hardware proof.
- Diagnostic RAM initramfs, independent key-only recovery design, empty internal
  storage write allowlist, no disk-root mounts and no automatic Pixel fallback.
  Gate 2 includes no personal SSH host/client keys, so the archive intentionally
  refuses to start unprovisioned SSH and is not hardware-admitted.
- Ext4 Arch ARM diagnostic root, signed package installation, filesystem check,
  module/service/package provenance, and selected upstream source-only tests.
  No private firmware substitutes or tablet identity values are included.

The original private BOOT/DTBO/calibration backups, keys and firmware were deleted
at shelving. There is no fresh trusted BOOT template or actual-device metadata
policy to validate now. **Final flashable BOOT packaging is blocked**, not waived
by generating an unrelated template or copying stale authentication metadata.
Firmware-dependent runtime qualification, managed charging, full Omamobile session
integration and hardware safety remain later gates. Missing requirements must
appear in the final artifact manifest; no artifact here authorizes a write.

## Completed offline results

Linux `7.3.3-gta4xlve` built successfully: Image.gz, board DTB and 749 compressed
modules. Module vermagic matches the release; depmod symbol/version dependency
checks passed against the built Module.symvers. The corrected charger, gauge,
touch, regulator and Qualcomm Bluetooth objects compiled. W=1 produced warnings,
including inherited generic syscall/BPF warnings; this is not a warning-clean
build or a comparison against an independently built pristine baseline.
The 6.18.62 alternative was not compiled in this gate.

The compiler-normalized configuration drops ARM64_LSUI/AS_HAS_LSUI and compiler
feature flags CC_HAS_COUNTED_BY/CC_HAS_MULTIDIMENSIONAL_NONSTRING. Debug information
was explicitly disabled. The complete config difference is retained alongside
public build records. No runtime equivalence to the maintainer binary is claimed.

The diagnostic initramfs assembles and its ARM64 executables resolve their
libraries. It uses a RAM-only storage guard and unprovisioned key-only USB recovery.
It does not mount or launch the separate Arch root. Neither component has booted
on this tablet. The initramfs and Arch filesystem are component deliverables,
not a tested combined boot chain.

The Arch ARM diagnostic ext4 root includes systemd, udev, Hyprland, Mesa,
NetworkManager, PipeWire and the matching 749 kernel modules. Offline pacman
consistency, depmod, systemd unit verification for sshd/NetworkManager, and
read-only e2fsck passed. Root/user passwords are locked. SSH and NetworkManager
startup are disabled; suspend targets are masked. Firmware packages were removed
and selected firmware-dependent modules have install-false rules pending explicit
provisioning. This is a diagnostic base, not a completed Omamobile session.
The bootstrap archive was fetched over TLS and hashed, but no detached archive
signature was verified; subsequent pacman package signatures remained required.

Selected upstream fixture suites and all 11 local boot-inspector tests passed
without network or device access. These tests validate source policies and parser
behavior, not a new flashable image generator, which remains unimplemented.

## Remaining blockers and next source work

**Gate 2 is incomplete; every artifact is NOT_FOR_FLASHING and hardware_admitted=false.**

1. **Resolved in the source follow-up below:** all 22 original DT-schema headings.
   `build-records/gate2/dt-schema-diagnostics.txt` preserves the original failure,
   not the current candidate result. Current schema, merge, ID and memory checks pass.
2. Obtain a fresh trusted device-specific BOOT/DTBO template and documented header,
   size and authentication policy in a separately authorized read-only device
   phase. Do not copy stale authentication metadata or change verification policy.
   Final BOOT generator and its rejection/round-trip tests remain undelivered;
   current work cannot validate a flashable package without these inputs.
3. Provision private firmware, calibration/identity data and recovery keys only
   after provenance review. GPU firmware naming, WLAN/BT/remoteproc dependencies,
   amplifier/UCM policy and managed charging/thermal/watchdog services remain open
   in `mainline-firmware-services.md`. Charging telemetry compilation is not proof
   of safe charging control.
4. Connect a reviewed root strategy to the initramfs and qualify actual PID1,
   recovery, storage guards and firmware services during a separately authorized
   hardware gate. Current upstream source is pinned and selected fixtures tested;
   full desktop installation and hardware acceptance remain Gates 4–5.

No tablet command, flash, reboot, partition write or device change occurred.
Large binaries stay on the SSD; public manifests and package/config/service
records are committed. See `build-records/gate2/offline-milestones.json` for hashes.

## DT/schema follow-up — 2026-12-21

All 22 prior schema diagnostic headings are resolved for the new 7.3.3 DTB.
Five modified binding files pass metadata validation. The merged full-board DTB
passes dt-validate against the complete processed binding set with **empty output**;
identity, boot-selection IDs and all reserved-memory checks pass again. Nine
mutated DTB fixtures are rejected, including incorrect CDSP fallback/interrupt
count/domain names, MPSS with too few IRQs, wrong LPASS tuple, bad monitor type,
unknown properties and too many SW_CTRL GPIOs. This is a local schema pass using
reviewed binding additions, not proof that upstream accepted the bindings or that
the hardware works. Inherited duplicate-unit-address DTC warnings remain.

The CDSP fallback is retained: the existing driver matches SM6350 and its resource
uses CX/MX. Binding conditions now recognize the exact SC7180+SM6350 tuple's five
IRQs; MPSS still requires six. No interrupt was invented. Other additions describe
already-consumed voltage-monitor and SW_CTRL properties and the exact LPASS
fallback tuple. DTS corrections preserve labels and hardware values, except making
GPIO69's intended GPIO mux explicit. UART sleep configurations consolidate the
same mux and pulls per pin; touchscreen output-disable matches the old TLMM
input-enable's oe_bit=0 behavior. PMIC input-enable is unchanged. Full rationale is
in `patches/mainline/gate2/README.md`.

No C driver code, kernel Image.gz, modules, initramfs or root filesystem changed.
New DTBs are exported separately under `build/device-tree-schema-review`; previous
artifacts remain historical and their hashes are retained. The source patch is
applied to both the Linux build volume and SSD source snapshot. Current validation
and fixture records are in `build-records/gate2/dt-schema-reviewed-validation.json`
and `dt-schema-negative-fixtures.json`.

Reproduction (Docker ARM64 toolchain/work volume from the preceding build):

```sh
docker run --rm --network none --cpus=2 --memory=3g \
  --mount source=omarchy-p613-gate2-kernel-work,target=/work \
  --mount type=bind,src=/Users/siva/Development/Omarchy,dst=/project,readonly \
  omarchy-p613-mainline:gate2 bash /project/scripts/gate2-dt-schema-inside.sh
```

Gate 2 still cannot exit: fresh trusted boot inputs, packager/root-chain work,
private firmware/keys and qualified services remain missing. No tablet access,
flash, reboot or device change was performed.


## Later boot-chain milestone and scope update

See [the boot-chain record](gate2-boot-chain.md): unsigned AOSP intermediate
packaging now passes 16 tests, and a compact RAM/systemd root chain passes ARM64 VM
positive/forbidden-root tests. Final authenticated device packaging remains blocked
on fresh trusted inputs. The owner subsequently authorized actual-tablet development
and erasure if needed. Read-only Download Mode detection/PIT acquisition succeeded;
no storage write or reboot command occurred. Prior no-tablet-access statements in
this document describe the completed offline phase, not this later inventory.


## Current diagnostic packaging result

Fresh actual-device readbacks and private recovery keys have now been acquired.
Local policy-matched BOOT/DTBO candidates, pinned-key authentication and the compact
RAM root pass offline checks. See [the current boot-chain record](gate2-boot-chain.md)
and [the attended first diagnostic plan](gate3-first-diagnostic.md). Original
missing-input/unfinished-packager statements above are historical. Actual Samsung
boot/USB/power behavior, physical load placement and full desktop/peripheral
qualification are still unproven; no device storage writes have occurred.

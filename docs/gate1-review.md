# Gate 1 review packet — SM-P613

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Local date: 2026-12-18 (America/Phoenix). Scope: source changes, source-application
checks, in-memory host parser tests and documentation. No kernel/DT/rootfs build,
image generation, Docker startup, device access, reboot or flash.

## Decision

Gate 1 has a **bounded diagnostic source/design outcome**, not a full charging or
daily-driver implementation. A future offline build may evaluate this profile
only after the owner authorizes Gate 2. Hardware use remains blocked on fresh
backups, exact memory/boot policy and power-safety review. Missing proprietary
firmware, audio reproduction and battery qualifications are explicitly retained
as admission checks; no empty hash is accepted as a validated payload.

## Delivered

- Matched follow-up patches for 7.3.3 and 6.18.62, after the pinned 25-patch port:
  byte-register charger telemetry; I/O-error propagation; no probe-time charging
  configuration/enable writes; removal of inherited phone current/autostop
  properties; and gauge SOC-error returns before using an uninitialized value.
  USB presence no longer produces a claim of good battery thermal health.
- A deliberately **telemetry-only** charge contract. This is not charge inhibition:
  firmware-configured charging can continue. Current/voltage/temperature/source,
  termination/watchdog and shutdown control remain a separate implementation and
  qualification project. The first diagnostic profile must not claim to solve it.
- [Explicit boot and recovery contract](mainline-boot-contract.md), plus a read-only
  template inspector. No ambiguous retained Android ramdisk/cmdline, no opaque
  AVB tail copying, no implicit metadata-policy change. The future image generator
  is deferred to Gate 2; it has not been implemented or run here.
- [Firmware/services inventory](mainline-firmware-services.md) and requirements
  JSON with missing hashes marked unknown. Includes the new **a630_gmu.bin versus
  old a618_gmu.bin** mismatch, MPSS dependency for WLAN, private Bluetooth address,
  exact-version firmware selection, RMTFS isolation and missing UCM/amp workaround.
- A design-only upstream device descriptor: ram-only, empty write lists,
  Pixel no-USB panic disabled. Upstream review pinned to
  `73b1ab7018082dfc0bc8adde093ff7330c97225f`.
- A source-level inherited-board/memory/role review, phased service admission,
  future single-slot backup/restore review and a package boundary separating
  generic Omamobile from SM-P613-specific policy.

## Verification

- Both follow-up patches pass sequential `git apply --check` and source application
  against each audited final source snapshot (four successful follow-up checks).
- Source review confirms charger access is 8-bit and the diagnostic driver has no
  charge-register write/update calls. This is not a compiler or runtime test.
- Eleven Python unittest cases pass for read-only boot inspection, using structural
  buffers in memory only. They exercise truncated/hash/header/section/component/
  DTB/footer/metadata failures and ensure structural success never claims boot
  authentication. No bootable artifacts or synthetic image files are written.
- Source/provenance hashes and exact verification scope are recorded in
  [gate1-source-checks.json](build-records/gate1-source-checks.json) and
  [gate1-upstream-review.json](build-records/gate1-upstream-review.json).

## Remaining gates, deliberately not hidden by diagnostic mode

1. Hardware charge behavior and safety are **not verified**. Before any new boot,
   determine what bootloader/inherited hardware does while our driver only reads.
   A limited software profile cannot certify or override that state.
2. No compiled kernel/modules/DT/overlay, source warning checks, real image roundtrip
   or firmware request logs exist for our changes. New code is uncompiled.
3. Exact firmware outputs and complete private manifest are **not available**;
   userspace/kernel ABI for RMTFS/PD must be resolved before enabling radio modules.
4. Amplifier reset/rebind and UCM reproducer are **not supplied**; diagnostic audio
   remains off. Bluetooth also remains off until firmware/address/IBS tests.
5. Fresh partition backups and the present tablet state have **not been inspected**.
   No persistent-root change, BOOT/DTBO write or installer enablement is authorized.
6. S Pen, OTG, suspend/drain, sensors, cameras and full input/audio quality remain
   exactly as unqualified as the audit described. No hardware checklist was advanced.

The next action is the owner's decision about Gate 2, not an automatic build.

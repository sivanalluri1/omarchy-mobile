# First attended SM-P613 mainline diagnostic

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Owner authorization: dedicated development tablet, hardware tests and erasure if
needed. This test does not require erasure. Scope is the built RAM/systemd
bring-up, not the full desktop or a daily-use qualification.

## Completed preparation

- Actual device reports SM-P613/gta4xlveu, bootloader P613XXS8CYE1, unlocked/orange.
- Lineage Recovery is accessible with root ADB. Physical Download Mode and recovery
  entry have both worked in this session.
- Device+host+device hashes match for all 70 physical partitions except userdata
  and super. Entire parent disks are excluded. About 1.83 GiB is stored privately.
- Actual logical block size is 4096; BOOT and RECOVERY are 96 MiB, DTBO is 24 MiB.
  PIT targets are BOOT=19 and DTBO=21. Live msm/board IDs are 0x1bb/0 and 0x22/0.
- Built kernel, schema-clean DTB/overlay, RAM root, pinned-key recovery and exact-size
  local BOOT/DTBO candidates passed the checks in docs/gate2-boot-chain.md.
- The current BOOT/DTBO footers use algorithm NONE. Their existing flags/rollback
  fields are preserved. The separately signed top-level vbmeta is not modified.
  Checksums are not authentication; no signed-chain trust claim is made.

## Concrete candidate and restoration set (private SSD only)

Candidate directory:
`/Volumes/OmarchyGate2/private/tablet-current/partition-candidates-v2`

Current restoration directory:
`/Volumes/OmarchyGate2/private/tablet-current/recovery-readbacks`

Each contains its own BOOT/DTBO or inventory/report hashes. Recompute and match
those digests immediately before a write; do not use superseded intermediate
archives or select whichever image exists. Original RECOVERY and all other
partitions remain untouched. The restoration BOOT is the previously installed
native experiment, not a newly downloaded Android image.

Allowed test writes: **BOOT and DTBO only**, exact matched pair and actual device.
No repartition, userdata/super format, vbmeta/bootloader/calibration/firmware write,
lock/unlock action, rollback change or security-check workaround. If the normal
Samsung tool refuses a candidate, stop and record the result; do not seek another
route around that refusal.

## Attended sequence

1. Read recovery battery/temperature and confirm expected device/restore hashes.
   Keep tablet and SSD connected. Put the tablet into Download Mode manually.
2. Confirm a single matching Samsung USB device and use the normal Samsung path
   to write only the reviewed BOOT+DTBO pair. Do not run a shared installer or
   restore an unrelated phone/Pixel image. Record the tool result.
3. Allow roughly a minute for the RAM root's initial read-only guard and USB NCM
   setup. A desktop is not expected. The new recovery service is independent of
   any terminal or compositor and has no password/host-key fallback.
4. Connect with the private client key and generated known_hosts pin. Verify PID1,
   target/udev/guard state, all block RO flags, RAM-only mounts, kernel identity,
   battery/temperature and untouched BOOT/DTBO/RECOVERY/vbmeta hashes. Save logs.
5. Keep this first unmanaged-charging/firmware-limited session short and attended.
   Do not enable desktop, Wi-Fi, DSP, Bluetooth, audio or automatic suspend yet.
   Their private firmware and service qualification belong to later work.
6. If USB recovery does not appear within the bounded attempt, force restart and
   enter the unchanged Lineage Recovery. Inspect available logs, then restore only
   the original BOOT+DTBO if needed. Verify both images and readback checksums.

Pass: repeatable root recovery independent of UI, correct PID1, storage boundaries
and normal basic power telemetry. It is not evidence of safe managed charging,
Samsung peripheral support, stable suspend or usable Omamobile desktop. No write
or boot is implied just by this document or the candidate report.


## First execution result

The normal Samsung upload succeeded for BOOT and DTBO only. Actual hardware
booted 7.3.3-gta4xlve and accepted the pinned USB SSH client. systemd PID1, udev,
recovery and guard were active; 82 nonvolatile block nodes were read-only and no
internal filesystem was mounted. All five critical native and post-return recovery
hashes matched. No userdata erase occurred. See [the evidence record](build-records/gate3/first-mainline-diagnostic.json).

The test stopped for an unresolved temperature-report discrepancy (mainline399;
recovery284 before/288 after). It does not prove overheating or safe charging.
Lineage Recovery/root ADB was confirmed afterward; the Mac needed a tablet-only
cable reconnect to clear the prior NCM identity. The actual normal-boot image is
now the headless mainline diagnostic; the current running environment is Lineage
Recovery. Repeated boot/reconnect and longer operation await the power review.

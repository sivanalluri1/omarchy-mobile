# Gate 2 boot packaging and RAM-root chain

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Current result: real-device policy-matched BOOT/DTBO candidates built and checked;
RAM/systemd and pinned-key recovery pass offline fixtures. Fresh device inputs
are collected. First attended Samsung diagnostic is next; see
[the exact test/restore scope](gate3-first-diagnostic.md). Earlier sections below
record the initial unsigned-stage milestone and are superseded where noted.

## Delivered offline

The new `scripts/package-mainline-payload.py` builds an **unsigned intermediate**
with pinned AOSP mkbootimg and independently unpacks it with AOSP unpack_bootimg.
The tools are pinned to commit `d2bb0af5ba6d3198a3e99529c97eda1be0b5a093`
and their imported Python files are checksum-checked against
`configs/mainline/aosp-boot-tools.json`. Source is downloaded separately from
[Android's mkbootimg repository](https://android.googlesource.com/platform/system/tools/mkbootimg/+/d2bb0af5ba6d3198a3e99529c97eda1be0b5a093/).
No third-party tool source or proprietary input is committed here.

Required inputs are a JSON plan with explicit component paths/hashes, a complete
96 MiB v2 template with structural preflight, an exact reviewed header dictionary,
a constrained diagnostic cmdline and matching successful DT-validation evidence.
Kernel gzip/ARM64 header, root cpio ownership/paths/PID1 architecture, RAM-only
policy, load-range non-overlap and an 80 MiB intermediate budget are checked.
The budget is an engineering limit, not evidence of the real device's metadata
reservation. Pairwise load ranges do not validate firmware/RAM ownership.

Every output is a new local directory, with a `boot.unsigned-payload` and explicit
NOT_FOR_FLASHING report. Symlinks, nonregular inputs, overwrites, wrong hashes,
unsupported template sections, stale footer bounds, changed AOSP tools, disk-root
cmdlines, boot-policy overrides, VM self-test archives and stale DT evidence are
rejected. Reparse/unpack must recover the exact kernel, ramdisk and DTB and preserve
all reviewed address/board/OS fields. Template ramdisk, footer and authentication
metadata are not copied into the intermediate. No device command or finalization
option exists in this tool.

The integration fixture combines the real built kernel, RAM root and schema-clean
DTB with an explicitly **synthetic** template containing no valid authentication
material. Sixteen packaging tests pass. This proves component assembly/rejection,
not that a live-device template or authentication policy has passed. The synthetic
intermediate is discarded when its test temporary directory is removed. Final
AVB/partition packaging and independently trusted signature/rollback verification
remain blocked on real inputs; metadata cannot be reused or policy downgraded.

## Compact root and actual PID1 handoff

`native/mainline/ram-root` and `scripts/gate2-ram-root-inside.sh` construct a small
systemd RAM root from the existing Arch filesystem, instead of trying to put the
full 8 GiB ext4 image into BOOT. The current root is about 36.5 MB expanded and
14 MB compressed; its component size leaves substantial space inside the offline
80 MiB unsigned-payload budget. No tablet RAM/load-address admission is implied.

The kernel's initramfs becomes the filesystem root. `/init` mounts only RAM/API
filesystems, requires explicit diagnostic mode, rejects disk/alternate-init/root
selection, guards all discovered nonvolatile parent disks and partitions read-only,
then **execs systemd as PID 1**. There is no switch to an internal ext4 root,
userdata, microSD, overlay or auto-grown filesystem. No fstab entries, modules,
firmware, automounter, installer or charging-control service are included.

A continuous guard has a failure target that isolates/stops recovery and udev.
The guard is a boot policy against accidental writers, not protection against a
root process intentionally undoing read-only flags. Its polling also does not
constitute a zero-race hotplug sandbox; no storage writers are admitted.

The diagnostic target starts udev and an independent key-only USB recovery unit.
Recovery uses Dropbear's own loader/libraries in a separate directory, without
replacing Arch's glibc. Unprovisioned keys produce a visible no-listener result;
there is no generated-key/password fallback. Recovery setup and reconnect on the
actual Samsung USB controller remain untested. No desktop terminal owns services.

The first VM run found missing dlopen-loaded libraries, which an ldd-only copy did
not detect. The next exposed missing explicit Service= on the two udev sockets.
Both were corrected. The final unit-verification output is empty, and the final
ARM64 QEMU run with the **same built kernel** proves:

- systemd is PID 1 and udev is active;
- the initially writable virtual test disk becomes read-only;
- the root and writable state stay in RAM/API filesystems;
- no unprovisioned recovery listener starts;
- the test can shut down cleanly;
- a second boot with root=/dev/vda stops before PID1 handoff.

A separate VM-only archive enables assertions and automatic poweroff. Its marker
is absent from the tablet diagnostic archive, and the packager rejects that VM
archive. QEMU runs with networking disabled and only a project-owned blank disk
fixture. This tests boot-chain software, not Samsung USB/display/UFS/power/firmware
or authenticated boot. The full Arch desktop root remains a separate later-stage
component. No tablet boot/flash is claimed.

## Device preparation and remaining inputs

The owner has now authorized use of the actual tablet as a dedicated development
device, including erasure if needed. Backups are reported complete. Erasure is not
needed to read fresh boot inputs. We can proceed with device work under that
standing authorization; a new approval is not required for each routine step.

Read-only Download Mode detection succeeded, and a fresh PIT was saved privately
with `heimdall download-pit --no-reboot`. It identifies BOOT=19, RECOVERY=20 and
DTBO=21. PIT counts alone do not establish byte sizes: confirm actual device block
size/partition sizes in recovery or the running system. No partition write or
reboot was issued by this inventory command. Private PIT/layout/logs remain under
`/Volumes/OmarchyGate2/private/tablet-current`, outside Git.

The next device inputs require an accessible recovery/running system:

1. Model/build/kernel/board identity, root/ADB access, complete partition map,
   logical block size and actual BOOT/DTBO/RECOVERY byte sizes.
2. Fresh BOOT, DTBO, RECOVERY and boot-verification metadata readbacks, with device
   and host SHA256 comparison; record the current restoration set privately.
3. Read-only bootloader/trust/rollback state and an independently trusted matching
   firmware/recovery reference. Verify authentication with established tools;
   embedded metadata alone is not a trust anchor. Do not alter vbmeta, verification
   flags, rollback settings or bootloader lock state to satisfy packaging.
4. Fresh private identity/calibration/non-userdata/non-super backups and matching
   firmware files/hashes for the GPU/DSP/WLAN/BT service plan. General user-data
   backups do not replace these board-specific inputs.
5. Provision a new pinned client authorized key and host key privately for the RAM
   diagnostic archive. Preserve their fingerprints and independent USB recovery.

After reviewing these, finish authenticated packaging under the existing policy,
validate the exact BOOT+DTBO pairing and restoration procedure, and run an attended
minimal tablet boot. The owner has authorized hardware testing; missing factual
inputs are engineering blockers, not a request to approve the same scope again.


## Fresh device inputs and completed partition candidates

Root ADB in existing Lineage Recovery confirmed SM-P613/gta4xlveu, actual 4096-byte
blocks, 96 MiB BOOT/RECOVERY and 24 MiB DTBO, and live msm/board IDs 0x1bb/0 and
0x22/0. `capture-p613-recovery.py` saved device+host+device checksum-verified copies
of all 70 physical partitions except userdata/super (about 1.83 GiB). Parent disks
are excluded. Private firmware/calibration/identity data and images remain off Git.
No tablet partition write or agent-issued reboot occurred during acquisition.

The actual BOOT passes structural inspection and its own AVB SHA256 integrity
check. BOOT and DTBO use algorithm NONE; the separate top-level vbmeta is signed.
`finalize-mainline-partitions.py` uses pinned AOSP avbtool/mkdtboimg to rebuild
metadata for new payloads under **the same existing footer policy**. It refuses a
signed-partition profile instead of falling back to unsigned, preserves flags and
rollback fields, generates a new hash descriptor/footer, validates exact partition
sizes and DTBO entry selection, and verifies both resulting image hashes using
avbtool. It does not copy old metadata or modify the top-level vbmeta image.
Old Android overlay bytes/build-fingerprint properties are not reused as though
this diagnostic were an Android build.

These are integrity/structure checks, not cryptographic authentication. No trusted
signed-chain proof is claimed. No verification flag, bootloader lock, rollback or
vbmeta change is performed. A profile requiring a trusted signing key still stops
without that key; none is fabricated. Normal Samsung tool rejection must not be
worked around. The candidate report remains hardware_admitted=false and is not an
installer or generic permission to write another partition/device.

The earlier absolute-address check exposed a wrong assumption: this device's
nominal header fields (kernel 0x8000, ramdisk 0x1000000) are **not** its observed
runtime physical addresses. Read-only recovery FDT/iomem data shows relocated
kernel/initrd placement; the observed initrd length exactly matches the recovery
header. BOOT/recovery nominal fields agree. A separately hashed, actual-device
observation is now required for the observed-relocation profile; the packager
preserves those fields and explicitly leaves candidate physical placement
unverified. Synthetic plans cannot select this profile. Absolute-address fixtures
still reject overlaps. No arbitrary replacement RAM address was invented to make
a checker pass. Actual placement belongs to the attended boot proof.

A new private client/host key pair and known_hosts pin were created on SSD. The
keyed RAM archive is private. An OpenSSH→Dropbear loopback fixture with strict
host-key pinning accepts the correct key and rejects a wrong key, with password
login disabled. This uncovered Dropbear re-exec losing its isolated library path;
its dedicated ELF interpreter and inherited RPATH were corrected using patchelf.
Arch systemd's libraries remain separate. Public root v4 and the private keyed
root supersede the earlier SSH-unqualified archives. Updated VM positive/negative,
18 payload tests, 8 partition-policy/table tests and 11 original inspector tests
pass. The source tool image additionally includes an OpenSSH client for the same
interoperability path used by the Mac.

Current private candidates:
`/Volumes/OmarchyGate2/private/tablet-current/partition-candidates-v2`.
Their report/checksums are recorded publicly without binary/key/calibration data.
The complete desktop root, individual firmware extraction/matching and charging/
peripheral qualification remain later work. First hardware boot is a bounded,
headless RAM diagnostic with independent USB access; no userdata wipe is needed.


## First actual-device execution

The prepared pair has now booted on the owner's SM-P613 through the normal Samsung
path. Pinned-key USB SSH, systemd PID1, udev, guard, no internal mounts and 82 RO
nonvolatile block nodes were verified. All five critical partition hashes match
both from native Linux and after returning to unchanged Lineage Recovery. This
adds actual Samsung evidence to the earlier VM results; see
[the first hardware record](build-records/gate3/first-mainline-diagnostic.json).
Power telemetry disagrees between drivers and remains unqualified, so the device
is left in recovery and extended/desktop testing has not started.

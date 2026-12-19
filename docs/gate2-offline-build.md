# Gate 2 offline build record (in progress)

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

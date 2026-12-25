# Architecture

## Installed system (current)

Omamobile is installed on `userdata` and starts without a computer on Linux
7.3.3-gta4xlve. Only `boot`, `dtbo` and `userdata` have been written by this port.

```mermaid
flowchart LR
    Firmware[Existing unlocked Samsung firmware] --> Boot[BOOT v2: kernel, board DTB, initramfs]
    Overlay[Matched DTBO] --> Boot
    Boot --> Guard[Storage guard: everything read-only]
    Guard --> Check{userdata exactly as expected?}
    Check -- yes --> Root[Arch Linux ARM on userdata]
    Check -- no, or three unfinished starts --> Rescue[RAM rescue with USB SSH]
    Root --> Systemd[systemd] --> Session[Hyprland and the Omamobile shell]
    Root --> Watch[Storage guard repeats every 5 s]
    Watch -- failure --> Recovery[Unchanged Lineage Recovery]
```

- **Storage:** the kernel refuses writes to a partition on a read-only disk, so `sda` is
  writable along with `userdata`; its device node is removed. Every other partition is
  read-only, and modem writes stay in RAM (`rmtfs -r`).
- **Graphics:** msm/dpu display driver and freedreno on the Adreno 618, with Arch's Mesa.
- **Device package:** `omamobile-device-gta4xlveu` holds settings and small services, and
  no firmware or keys.
- **S Pen and front camera:** loadable modules add their device-tree nodes at run time,
  so BOOT did not have to change. They belong to one kernel build.
- **Verification:** partition footers use algorithm NONE and the separately signed
  top-level vbmeta is unchanged. Hash checks show integrity, not cryptographic trust.

Details and build steps: [docs/gate4-device-package.md](docs/gate4-device-package.md).
Charging policy, suspend and dependable USB reconnect are open; see [PLAN.md](PLAN.md).

## Build and private data

Source, configuration, scripts and public evidence live in Git. The kernel is built in
project-owned ARM64 Docker volumes. Images, firmware, calibration, keys and partition
copies stay on the SSD workspace. QEMU tests check the boot chain offline and do not
replace tests on the tablet. Provider roles and tablet ownership are in
[AGENTS.md](AGENTS.md).

## Historical vendor-kernel prototype (shelved)

The following describes the earlier 4.14/BusyBox/KGSL prototype and its historical
artifact flow; those desktop hardware passes do not transfer to kernel 7.3.3.

### Host and build boundary

Apple M4 macOS -> Docker ARM64 Linux -> pinned Samsung kernel source -> ignored build outputs. A Debian container provides clang/LLVM, host build tools and packaging dependencies. Source/configuration/provenance live in Git; upstream checkouts, images and logs stay outside tracked content. The case-sensitive SSD source tree is mounted read-only; configuration and build outputs use separate writable directories on the same SSD build image. The macOS source checkout has filename case collisions and serves only as a Git-object seed, never as the compiler input.

The running ROM used Android clang r563880c / LLVM 21. The initial native ARM64 builder uses Debian LLVM 19 to test compatibility without x86 emulation. This is source/configuration reproduction with a different compiler, not a byte-identical ROM reproduction. Compiler incompatibilities must be documented rather than silently changing the kernel.

### Device boot boundary

Existing Samsung signed firmware/bootloader -> unlocked OS-image policy -> Android boot header v2 with kernel, ramdisk and device trees -> Linux initramfs. Keep the existing bootloader and recovery route. Known release packaging includes patched top-level vbmeta; recovery has its own AVB footer. DTBO, AVB flags, partition sizes and rollback policy are independent constraints.

The first native experiment should target a small initramfs and USB NCM/SSH. Do not depend on decrypted Android userdata. Do not assume A/B slots, fastboot temporary boot, or firmware support for external boot media.

### Desktop boundary

Display/KMS, input and GPU acceleration are separate subsystems. The downstream msm_drm display nodes and Adreno KGSL interface are present under Android; a DRM render node alone does not establish Mesa support. The patched Zink/Turnip stack now drives accelerated Hyprland and Omarchy mobile from a read-only Arch RAM image. Touch/S Pen, Squeekboard, manual NetworkManager and a fixed PipeWire built-in-audio profile are validated. BusyBox remains PID 1; this is a native mobile prototype rather than a supported full Omarchy/systemd installation.

### Evidence and recovery

Build success, image structural validity and real-device functionality are separate milestones. Every output should record source revision, configuration hash, compiler, build command and artifact hashes. Native hardware support is marked complete only after testing. Installed recovery, Download Mode policy state and restoration artifacts must be established before any partition experiment.

### Historical vendor-kernel artifact flow

```mermaid
flowchart LR
  Repo[Git scripts and pinned revisions] --> Builder[ARM64 Linux containers]
  SSD[SSD case-sensitive source and build storage] --> Builder
  Builder --> Kernel[Minimal Samsung kernel]
  Builder --> Init[RAM-only NCM and SSH initramfs]
  Backup[Verified installed BOOT template] --> Package[BOOT-only candidate]
  Kernel --> Package
  Init --> Package
  Package --> Review[Image and rollback review]
  Review --> Hardware[Explicit hardware test]
```

The initramfs uses a RAM log, USB-local DHCP and key-only SSH. No Android filesystem is mounted. Kernel 4.14 compatibility with a future complete Arch/systemd/Omarchy stack remains a separate gate; the minimal experiment does not establish it.


### Verified graphics path (step 8)

```mermaid
flowchart LR
  Client[Wayland EGL client] --> Weston[Weston GL compositor]
  Weston --> Zink[OpenGL ES via Zink]
  Zink --> Turnip[Turnip Vulkan]
  Turnip --> KGSL[KGSL / Adreno 618]
  KGSL --> Shared[ION-backed DMA-BUF / GBM]
  Shared --> SDE[SDE DRM / KMS]
  SDE --> Panel[DSI panel 1200 x 2000]
```

Hardware compute, offscreen graphics readback, GBM export/scanout handles and visible continuously animated Wayland output are verified. Two scoped userspace patches bridge duplicate downstream plane formats (Weston) and the separate KGSL/SDE identities (Zink). A bounded legacy modeset releases Samsung's splash-plane reservation before Weston starts. All runtime data lives in RAM, and the original Android BOOT is restored after testing. Details, pins and limitations: docs/graphics-bringup.md.


Step 9 hardware checkpoint (2026-11-15): read-only Arch SquashFS in RAM, non-root GPU readback and bounded Hyprland passed using an isolated libudev 257 prefix. Android restored and all four original partition hashes verified. Omarchy integration and service compatibility remain open; see docs/arch-userspace.md and docs/build-records/hardware-test-06.json.


Omarchy shell integration uses a separate RAM image, an isolated libudev compatibility prefix and a parent-side Qt forkfd bootstrap before loading the unchanged upstream host. Seatd and a private D-Bus session are launched directly. Current systemd is not PID 1. The owner authorizes keeping native Linux testing mode active between experiments; see docs/omarchy-shell.md.


Current mobile profile: RAM udev classifications and volatile pen resolution metadata feed libinput/Hyprland. The mobile desktop launches entries through GIO in the manual session and uses static recents cards. The GPU prefix includes the separately validated Turnip allocation-fd ownership repair. Revision 5 passed clean-session and app lifecycle checks; follow docs/input-bringup.md and docs/build-records/hardware-test-08.json. On-screen keyboard and full service/hardware integration remain open.

### Native power boundary (2026-11-18)

The downstream kernel supports measured deep suspend with BusyBox PID 1; logind is unavailable. Connected USB holds a wake source and connected WLAN currently causes suspend aborts. Revision 13's opt-in root supervisor observes only qpnp_pon KEY_POWER without grabbing input. Short presses toggle the display while USB/charging is present. When unplugged, it blanks the panel, disables WLAN, selects sequential callbacks and invokes the hash-verified static worker using the wakeup-count handshake. The untimed path leaves RTC configuration unchanged. Power wakes the desktop; Wi-Fi, callback policy and display state are restored after resume or failure. Retries are bounded and preparation can be cancelled.

The native launcher exposes only pm_async, wakeup_count and state as writable bind mounts in Arch's otherwise read-only sysfs view. Original root-only file permissions remain intact; desktop-user write denial is verified. The launcher stops the supervisor before removing these mounts and the desktop. A read-only validation terminal can display measurements when USB SSH recovery is unreliable.

Battery telemetry is separate and read-only: Samsung sec_battery reports current in mA and voltage in uV. The helper checks the validated kernel before normalizing current to uA; the mobile bar polls it without root privileges. The tested firmware-loaded sleep configuration stages private DBMDX firmware in native RAM before mounting Arch. No firmware blobs are tracked in Git. Secure lock, idle/low-battery policy and sustained drain testing remain future work. This is a native manual-service prototype, not a supported full Omarchy/systemd installation.

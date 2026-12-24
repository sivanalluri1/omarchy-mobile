# Architecture

## Current SM-P613 mainline diagnostic

The first actual-tablet mainline boot is verified: Linux 7.3.3-gta4xlve, compact
Arch/systemd RAM root, udev and pinned-key USB recovery. This supersedes the
shelved vendor-kernel runtime described below. The full Arch/Omamobile desktop
image is a separate component and has not run on this new kernel yet.

```mermaid
flowchart LR
    Firmware[Existing unlocked Samsung firmware] --> Boot[BOOT v2 kernel and private RAM initramfs]
    Overlay[Matched DTBO and board DTB] --> Boot
    Boot --> Guard[Empty-write-allowlist storage guard]
    Guard --> PID1[systemd PID 1 in RAM]
    PID1 --> Udev[udev]
    PID1 --> SSH[Key-only USB NCM recovery]
    Guard --> RO[82 nonvolatile block nodes read-only]
    Recovery[Unchanged Lineage Recovery] -. independent recovery .-> Firmware
```

Only BOOT and DTBO were changed in the attended test. Native and subsequent
recovery reads confirm their new hashes and unchanged RECOVERY/vbmeta hashes.
No internal filesystem was mounted and no userdata/super wipe occurred. The
existing NONE footer settings were preserved; separately signed top-level vbmeta
was not changed. Structural/hash checks do not constitute cryptographic trust.

Build source/config/scripts and public evidence live in Git. Mainline compilation
uses project-owned ARM64 Docker scratch volumes; exported artifacts and fresh
private firmware/calibration/restoration captures live on the SSD-backed APFS
workspace. Keys and keyed images stay private. QEMU is an offline boot-chain test,
not the deployed OS or a substitute for Samsung hardware tests.

Current state: battery temperature now uses the validated board thermistor;
20 actual samples matched its ADC table. The installed80-byte touch candidate
still rejects reports and no DRM nodes were present with the panel probe deferred.
Diagnostic0002 is built, not packaged/flashed. Managed charging, repeated recovery,
input/graphics and desktop remain unqualified. The last session ended with manual
poweroff and drive ejection; post-return critical hashes remain pending. See
[the current handoff](HANDOFF.md) and [input/graphics evidence](docs/mainline-input-graphics.md).

## T3 Code development control

Google/Antigravity owns the implementation/build/hardware loop. OpenCode handles
small offline tasks in isolated worktrees; Anthropic Claude takes scoped
implementation/analysis or independent review; Codex performs focused milestone
reviews. Only the primary controls tablet commands and shared Docker outputs.
These instructions do not route models automatically; provider selection and
actual usage must be explicit. Ollama/local-model infrastructure is retired.

The owner permits necessary previous OS/userdata replacement on this dedicated
tablet. Current diagnostic roots remain RAM-only with nonvolatile writes guarded.
A future persistent root is a deliberate storage architecture change, with exact
partition mapping, preserved unique device material and a working recovery route.
No additional permission is required for the same already authorized scope;
missing physical access, input data or security rejection must still be resolved
as recorded in AGENTS.md. See [workflow/prompts](docs/T3-CODE-WORKFLOW.md).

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

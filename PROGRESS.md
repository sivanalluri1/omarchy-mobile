# Progress

## Current status — T3 Code continuation

Google/Antigravity is primary; OpenCode handles small offline tasks; Anthropic
Claude takes scoped implementation/analysis or independent review; Codex reviews
consequential milestones. Owner removed the local model and authorizes continued
use of the dedicated tablet, including necessary previous OS/userdata replacement.
The earlier pause is superseded. Read HANDOFF.md for the authoritative snapshot
and docs/T3-CODE-WORKFLOW.md for setup, prompts and task boundaries.

- [x] Actual mainline boot/USB/systemd/RO RAM-root proof and thermistor correction.
- [x] Touch source audit, helper tests, compiled schema/ABI checks and diagnostic0002 build.
- [x] First 80-byte touch candidate flashed and observed; FAILED input, not a fix.
- [x] Post-return recovery critical-hash check (all 5 critical partitions verified via three-way readback).
- [x] Diagnostic 0002 BOOT candidate (`97f5bad0…`, Codex-reviewed) flashed, booted, captured all 3 bounded `HIMAX_DIAG128` raw dumps confirming 56×`0xEC` + 72×`0x00` ESD/reset-required reports (`0x33A0`), collected TLMM GPIO8 (`consumer=shared flags=0x3`) and regulator (`lcd_avdd`/`lcd_avee` disabled) evidence, and verified 180s recovery deadline + all 5 post-return recovery hashes.
- [x] Resolved TLMM GPIO8 DT conflict (patch 0003) and hardware-tested BOOT `15001a16…`: `panel-himax-hx83102` bound, `/dev/dri/card0` + `renderD128` + `fb0` + `lcd_avdd`/`lcd_avee` enabled, recurring `0xEC` ESD storm cleared, 180s recovery deadline + all 5 post-return recovery hashes verified.
- [x] Mainline 7.3.3 display and multi-touch hardware validation PASSED on BOOT `8e67440d…` (DT patches 0003 + 0004): visible `/dev/fb0` output + backlight `425`, `/dev/dri/card0` + `renderD128`, 0 RCG/DSI errors, 10s idle clean, 70s gesture trial (`downs=16 ups=16 moves=774 frames=559 max_active=2 remaining=0 dropped=0 out_of_bounds=0`, 0 invalid reports), 180s recovery deadline + all 5 post-return recovery hashes verified.
- [x] Staged GPU firmware in RAM on BOOT `8e67440d…`: `a630_sqe.fw` + `a630_gmu.bin` loaded via normal `adreno_request_fw` and `5000000.gpu` devfreq (180–750 MHz, 7 OPPs) + `gpu-irq`/`gmu` IRQs initialized with 0 errors (ZAP TZ auth and Mesa render submission pending Gate 4 userspace client).
- [x] Gate 4 graphics/Wayland bring-up PASSED on mainline 7.3.3 (`8e67440d…`, RAM-only Arch rootfs): non-root `Hyprland 0.57.2` live on `DSI-1 1200x2000@60Hz` using upstream `OpenGL ES 3.2 Mesa 26.3.2` / `freedreno` / `FD618` (`1592` hardware `gpu-irq`s, 0 auth rejections, zero KGSL/Zink bridges).
- [x] Gate 4 remoteproc/audio bring-up PASSED on mainline 7.3.3 (`8e67440d…`, RAM-only): `modem` (MPSS), `cdsp`, and `adsp` all authenticated and `running`; ALSA `card0: Galaxy Tab S6 Lite` + `wcd938x` + Headset Jack bound (`tas2562` needs `CONFIG_GPIO_SHARED_PROXY=y` for shared GPIO94; `wlan0` needs `board-2.bin` + `rmtfs`).
- [x] OFFLINE (Claude, no hardware): Gate 4 device package, Wi-Fi firmware staging tool/tests, `tas2562` probe-deferral patch (single-file compile clean) and `GPIO_SHARED_PROXY=y` fragment. Corrects the earlier Wi-Fi note: needs `firmware-5.bin`, relocated `wlanmdsp.mbn`, `tqftpserv`, `rmtfs` and Samsung `board.bin`, NOT `board-2.bin`. See docs/gate4-device-package.md.
- [x] Gate 4 Wi-Fi/speaker bring-up on BOOT `da4116e8…` (kernel #6, RAM-only): `wlan0` up, 60 networks scanned with own board file; both TAS2562 amps probe cleanly and the owner heard both sides. Wi-Fi association, DHCP, verified HTTPS and own MAC pass; the modem stalled on its first start in one of three boots and recovered by itself.
- [x] Omamobile shell from RAM on BOOT `da4116e8…`: owner confirms home screen, touch, apps, gestures, keyboard and sound; Wi-Fi joined by NetworkManager. 82 UFS nodes stayed read-only
- [x] Persistent install: Omamobile starts from `userdata` on BOOT `3db7fe82…` (kernel #8), other storage read-only. A qrtr patch stops the modem stall that delayed Wi-Fi to about 71 s; it now appears at about 26 s. See docs/build-records/input-graphics/gate4-persistent-root-first-boot.json.
- [x] Installed desktop confirmed by owner: screen, touch, Wi-Fi, PIN, cold start without the cable, and clear sound after forcing 16-bit samples (device package 0.2.2).
- [x] Bluetooth controller starts with its firmware and own address after a restart; scan finds 45 devices. The owner's SD05 headset pairs, plays sound and reconnects after a restart (device package 0.2.4).
- [x] USB network link no longer stalls when idle (keepalive in device package 0.2.6; the resume fault itself remains).
- [x] Built-in microphones pick up a test tone; the main one is available to the desktop (device package 0.2.8). The owner judged a voice recording clear and loud enough.
- [x] S Pen works and follows the tip, with pressure, hover and side button (device package 0.2.9 and modules/gta4xlve-pen-node). Kernel #9 with a new device tree gave a black screen and was replaced by kernel #8; see docs/build-records/input-graphics/gate5-s-pen-trial.json.
- [x] Front camera (GC5035) works in the Camera app with automatic brightness, through loadable modules (device package 0.2.11); see docs/build-records/input-graphics/gate5-front-camera-trial.json. Rear camera still open.
- [ ] Gate 4 continuation: integrate current Omamobile shell/device package for `gta4xlveu` (kernel rebuild and BOOT candidate, read Samsung `bdwlan.bin` from tablet, RAM speaker/Wi-Fi trial, Omamobile UI) and qualify Gate 5 daily-use items.
- [ ] Qualify input, GPU firmware/DRM/render and then mainline desktop.

Last session ended with tablet poweroff and drive ejection. No hardware/build
operation was performed during this T3 documentation update; live state must be
checked when the primary resumes. The chronological entries below include old
status statements and unfinished combined steps; they are history, not a replacement
for this status block or HANDOFF.md.

## Historical vendor-kernel checklist

The following checklist describes the shelved4.14 prototype, not current mainline.

- [x] Read-only SM-P613 hardware audit.
- [x] Pin and fetch the exact running kernel source.
- [x] Review Samsung restrictions and ROM installation/upgrade history.
- [x] Inspect matching recovery/vbmeta release archive offline.
- [x] Create plan, architecture and development steps.
- [x] 1. Validate local ARM64 Linux kernel builder.
- [x] 2. Generate and compare unchanged vendor configuration.
- [x] 3. Compile and inspect unchanged kernel/device-tree outputs.
- [x] 4. Verify installed recovery, Download Mode status and restoration set.
- [x] 5. Build minimal Linux configuration/initramfs with NCM and SSH.
- [x] 6. Validate candidate image packaging and review BOOT-only rollback.
- [x] 7. Prove native boot and USB/SSH on hardware; restore Android afterward.
- [x] 8. Prove display and accelerated Wayland.
- [x] 9. Integrate Arch Linux ARM and the Omarchy mobile prototype (manual services).
- [ ] 10. Validate remaining tablet hardware.

## Milestone history

Step 1 passed: ARM64 Debian container built; clang/LLD 19.1.7, native executable and AArch64 object compilation verified. Evidence: docs/build-records/builder-validation.txt.

Step 2 passed: generated vendor configuration has zero symbol-value differences against the running tablet config. Evidence: docs/build-records/vendor-config-comparison.json.

The macOS checkout has case-colliding filenames. A fresh checkout from its Git objects is clean in Docker Linux storage; builds use that read-only source and case-sensitive output volumes. Earlier source-cleanliness claims applied insufficient validation and are superseded by this Linux checkout check.

Step 3 passed: unchanged source compiled with LLVM 19.1.7 and external DTC 1.7.2. Image header, AArch64 ELF, both device-tree blobs and source cleanliness verified. The 52,684,824-byte Image and artifact hashes are recorded in docs/build-records/kernel-baseline-artifacts.json.

Step 4 in progress: matching LineageOS ROM ZIP and recovery TAR downloaded and digest-verified. Boot/DTBO/recovery inventory recorded. User reports internal storage is backed up. Physical USB ADB verified. Exact installed boot/recovery/DTBO/vbmeta backed up and device hashes verified using existing Magisk root. Installed recovery identifies 23.2-20260820. Rebooted to Download Mode for transport checks; initial USB enumeration was delayed, then detection and a 90-entry PIT read succeeded. Physical exit and Android/ADB return verified. Named screen fields were not visible. Matching factory firmware downloaded; archive SHA256 recorded and all ZIP members passed CRC checks. Nested TAR.MD5 validation and final restoration review remain pending. See docs/recovery-preparation.md. No flashing has been performed; one deliberate Download Mode reboot was issued.

## Build compatibility notes

- Native ARM64 LLVM 19 differs from the installed ROM's Android LLVM 21; no byte-identical reproduction is claimed.
- The bundled DTC failed parsing the Samsung overlay. Using the supported DTC_EXT=/usr/bin/dtc override succeeded without source edits.
- CONFIG_BPFILTER is disabled in the baseline; the build's bpfilter linker-probe warning did not omit an enabled feature.
- About 40 GiB internal space remained after compilation and downloading the restoration ROM. External SSD is not yet required; request it before larger parallel baselines or approaching the 20 GiB threshold.

### Step 4 checklist

- [x] Physical USB ADB verified.
- [x] User confirms internal storage backup.
- [x] Exact installed boot/recovery/DTBO/vbmeta captured and hash-verified.
- [x] Installed recovery release and vbmeta flags inspected.
- [x] Available Download Mode observations recorded; named OEM/KG/FRP/SWREV fields not exposed.
- [x] Working Download Mode USB session and PIT read verified.
- [x] Return to Android verified.
- [x] Restoration inputs and BOOT-only rollback mapping reviewed; factory archive and all four nested TAR.MD5 payloads verified. Actual restore writes remain untested.

## Previous pause checkpoint (resumed)

Tablet returned to Android; USB ADB verified, sys.boot_completed=1 and flash.locked=0. No flashing or erase performed. Exact boot-chain backups, matching LineageOS release and factory firmware archive are local under ignored work/. Installed boot kernel/DTB match the ROM ZIP; ramdisk differs. Step 4 remains open for nested factory-package validation and final restoration review. Resume after the user attaches the SSD and supplies its volume name. No build/download process remains running.

## Resumed on SSD

SSD storage configured under /Volumes/siva_ssd/Development/Omarchy. A case-sensitive APFS sparsebundle mounts at /Volumes/OmarchyBuild. Source cleanliness and baseline hashes match after migration; work/ is now an SSD symlink after checksum comparison. Original internal work copy and Docker volumes remain intact as fallbacks.

Step 4 complete for offline development readiness: exact installed images, recovery identity, Download Mode PIT/read-only transport and return to Android verified; matching factory ZIP and four nested TAR.MD5 payloads checked. Named OEM/KG/FRP/SWREV text was not exposed and a restore write has not been tested. Those limits remain part of the later hardware test review.

Step 5 in progress: minimal Linux kernel configuration and a RAM-only USB NCM / key-only SSH initramfs. No flashing or device reboot in this resumed session.

## Step 5 completed

Minimal kernel compiled successfully from clean pinned sources on SSD; Image/ELF/device-tree/config hashes inspected. Only DEVTMPFS, DEVTMPFS_MOUNT and FHANDLE differ from the running vendor config. RAM-only initramfs built; native ARM64 BusyBox, chroot shell and real key-only SSH remote command passed in an isolated container. Archive ownership/modes/device nodes inspected and client private key excluded. USB NCM/DHCP and tablet boot remain untested. Source: docs/minimal-linux.md; evidence: docs/build-records/kernel-minimal-artifacts.json and initramfs-validation.json.

Next: step 6, inspect the BOOT-only candidate and review its exact hardware-test/rollback scope. No image has been flashed.

## Step 6 completed — hardware gate

BOOT-only candidate generated at 96 MiB and inspected. AOSP tools verified its AVB footer/hash; embedded kernel, initramfs and installed DTB match validated inputs. Load addresses, OS compatibility fields and command line are preserved. Current unsigned algorithm NONE / flags 3 retained. Exact candidate/rollback hashes and proposed commands are in docs/boot-experiment.md. No flash or native boot has occurred. Step 7 requires explicit authorization for the first BOOT-only test and restoration of Android afterward.

## Step 7 completed — real hardware

User authorized the first BOOT-only test and restoration. Candidate flashed and booted native Linux; on-device BOOT hash matched the candidate. USB NCM, DHCP and pinned-key SSH worked. PID 1 was the RAM-only /init and no Android filesystem was mounted. Recovery/DTBO/vbmeta remained unchanged. Re-entered Download Mode over native SSH, restored the exact original BOOT, and verified Android boot completion, USB ADB and all four original partition hashes. See docs/hardware-test-01.md and docs/build-records/hardware-test-01.json.

Step 8 remains incomplete: DRM/KGSL nodes and a connected DSI connector were observed, but no visible display or GPU acceleration test has run. Tablet is currently back in its original rooted LineageOS installation. No further flash is running.


## Step 8 — display milestone

- [x] Build static ARM64 DRM/KGSL enumeration and bounded display tools.
- [x] Query real display modes and Adreno device information under native Linux.
- [x] Display CPU-rendered colour bars at 1200 × 2000, 60 Hz; user confirmed visible output.
- [x] Prove GPU rendering through Turnip/KGSL without software fallback.
- [x] Prove GPU/display buffer sharing and accelerated Wayland.

The known-good BOOT candidate was reused. Firmware was copied from Android into the native RAM rootfs; no Android filesystem was mounted. DSI modesetting succeeded; KGSL device query succeeded. Evidence and source/build commands: docs/graphics-bringup.md and docs/build-records/hardware-test-02.json. Full step 8 is not yet complete.

After test 02, the exact original BOOT was restored. Android boot completion and unlocked state were verified; BOOT/recovery/DTBO/vbmeta all match their preflight hashes. No hardware test remains running.

### Step 8 — Turnip build

- [x] Build pinned Mesa Turnip with the KGSL backend for AArch64.
- [x] Build bounded GPU compute dispatch/readback probe and Turnip-only runtime.
- [x] Verify no-device container test fails instead of selecting a software driver.

Hardware shader execution remains pending at this checkpoint. See docs/build-records/turnip-build.json.


### Step 8 — hardware compute passed

- [x] Run a real Vulkan compute shader on Adreno 618 through Turnip/KGSL.
- [x] Verify all 1,024 GPU-produced values and zero exit status, with Turnip as the only ICD.
- [x] Restore original Android BOOT and verify boot completion and all four original partition hashes after test 03.

Hardware reports Turnip Adreno (TM) 618, Vulkan 1.3.354. This proves GPU shader execution, but graphics rasterization, GPU/display buffer sharing and accelerated Wayland remain open. Next: Zink/EGL rendering. Evidence: docs/build-records/hardware-test-03.json.


## Step 8 completed — accelerated Wayland on hardware

- [x] Render and verify every pixel of a GPU triangle through Zink/Turnip (1,152 red + 2,944 blue).
- [x] Diagnose and patch repeated downstream DRM plane formats in Weston.
- [x] Add an opt-in, hardware-restricted Zink bridge for separate KGSL/SDE identities.
- [x] Verify GBM DMA-BUF export, valid scanout handles, EGL swap and front-buffer lock.
- [x] Release Samsung's initial splash-plane reservation using the validated legacy modeset path.
- [x] Run Weston GL on DSI-1 at 1200 × 2000 / 60 Hz with a Wayland EGL client.
- [x] User confirms rotation, then continuous rotation during the automated repeat.
- [x] Complete both bounded two-minute sessions with zero exit status, including automated splash handoff.
- [x] Verify all 405 final runtime files by hash on the native tablet.

Evidence: docs/graphics-bringup.md, docs/build-records/wayland-build.json and hardware-test-04.json. No Android filesystem was mounted. Initial repaint-clock warnings and a pending-flip shutdown message remain documented; no performance or long-duration stability claim is made. Input remains unconfigured in this minimal runtime. Hyprland/Arch/Omarchy have not run; step 9 must begin by checking userspace compatibility with kernel 4.14.

After hardware test 04, the original BOOT was restored. Android boot completion and unlocked state were verified, and all four partition hashes match the original backups. No compositor or flash remains running. Step 8 is committed as complete; step 9 has not started.

## Step 9 started — Arch compatibility and root image

- [x] Inspect current Arch Linux ARM and pinned Omarchy Mobile sources.
- [x] Confirm Arch glibc's declared minimum (3.7) and systemd's incompatible supported minimum (5.10).
- [x] Build a metadata-correct SSD-backed ext4 root image; disable ext4 features too new for 4.14.
- [x] Upgrade/install signature-checked Arch packages, including Hyprland 0.57.2 and Aquamarine 0.16.0.
- [x] Verify Arch commands and package inventory inside the ARM64 build container.
- [x] Build/inspect NBD-enabled kernel and independently packaged BOOT candidate.
- [x] Prove initial read-only USB/SSD root access and Arch commands on the tablet.
- [x] Prove non-root Hyprland with the working KGSL/SDE Mesa stack.
- [ ] Integrate portable Omarchy Mobile components and resolve unsupported services.

Current systemd 262.2 does not support this 4.14 kernel. BusyBox remains PID 1 during userspace testing; no full supported Arch/systemd/Omarchy boot is claimed. Details: docs/arch-userspace.md; initial evidence: docs/build-records/arch-bootstrap.json. No step 9 BOOT image has been flashed at this checkpoint.

Step 9 offline checkpoint: NBD-only config delta verified; new BOOT candidate structurally validated and previous candidate retained. Arch filesystem/NBD-server checks and non-root Hyprland config validation passed. The hardware test remains pending. Evidence: docs/build-records/arch-offline-validation.json.


### Step 9 hardware test 05 — partial success, recovery pending

The NBD-enabled BOOT booted and matched its readback hash. The initial read-only NBD/ext4 mount worked; native Arch glibc 2.43, bash, pacman queries and UID 1000 user were verified. The first graphics probe exited for a missing Vulkan loader. That signed package was added offline after unmounting/stopping the export. The subsequent NBD connection/mount attempt in the same boot lost USB/SSH responsiveness before another GPU probe started. Root cause is unknown. The mount helper now refuses a second connection per boot as containment, not as a proven fix.

Android filesystems were not mounted. Original BOOT has NOT yet been restored after test 05: physical Download Mode is required, and the user has been given the button sequence. Keep step 9 open. Evidence: docs/build-records/hardware-test-05.json. Next recovery work: restore original BOOT, verify Android and all four original hashes, and inspect pstore/last-kernel logs privately before further hardware experiments.

Test 05 recovery completed: user entered Download Mode; original BOOT restored, Android boot completion/unlocked state and all four original partition hashes verified. One pstore console was saved privately but is corrupted/incomplete and does not establish the stall cause. The NBD export is stopped. Next approach: prepare a compressed RAM-only Arch root while Android stays running; retain NBD evidence as an incomplete transport experiment.


### Step 9 — RAM-root offline checkpoint

- [x] Preserve the original NBD image and build a separate compressed RAM root.
- [x] Trim generic firmware/cache; include privately captured, hash-verified tablet GPU firmware.
- [x] Build the 328 MiB SquashFS/XZ image and pass read-only loop/chroot, non-root PTY/config and library checks.
- [x] Build and structurally validate a separate SquashFS kernel/BOOT candidate with NBD disabled.
- [x] Run the RAM-root Arch/Hyprland test on the tablet.

Android is currently restored and verified. The old NBD stall remains undiagnosed; it is removed from the new experiment path. Current systemd remains unsupported on kernel 4.14. Evidence: docs/build-records/arch-ram-offline-validation.json.


### Step 9 — native Arch and Hyprland hardware checkpoint (2026-11-15)

- [x] Verify reconnected SSD volumes and critical image hashes.
- [x] Boot the SquashFS-enabled kernel with NBD disabled; mount verified Arch root entirely in RAM.
- [x] Pass non-root Zink/Turnip GPU readback: 1,152 red pixels, 2,944 blue pixels.
- [x] Diagnose DRM enumeration: Arch libudev 262 returns -49; isolated libudev 257 enumerates card0 as root and UID 1000.
- [x] Run Hyprland 0.57.2 as UID 1000 for 120 seconds with a mapped foot terminal; wrapper exits zero.
- [x] Restore Android; verify boot completion, unlocked state and all four original partition hashes.
- [ ] Integrate Omarchy components and resolve unsupported services.

User confirmed the Hyprland terminal and updating clock were visible during the bounded session. Touch, pen and long-duration stability remain unvalidated. BusyBox remains PID 1; systemd 262 requires kernel >=5.10 and is unsupported on this 4.14 kernel. Step 9 remains open. Evidence: docs/build-records/hardware-test-06.json. Next: make the compatibility prefix reproducible in the RAM image, then inspect portable Omarchy shell dependencies before another bounded hardware test.


### Step 9 — Omarchy shell image prepared

- [x] Pin Omarchy 4.5.0-3 and its Quickshell runtime; verify detached signatures against the pinned HTTPS-bootstrapped keyring.
- [x] Preserve the proven Arch image; build a separate 582 MiB RAM image with the compatibility libudev prefix.
- [x] Include the real Omarchy shell host, mobile bar and an isolated profile with idle/lock disabled.
- [x] Check Quickshell libraries/version and Hyprland profile offline.
- [x] Validate Omarchy host and mobile bar on the native tablet.

User authorizes keeping the tablet in native Linux testing mode between tests; routine Android restoration is no longer required. Original recovery images remain retained. Systemd, input and hardware services remain unresolved. This image extracts runtime payloads without installing the full Omarchy package or running its installer/hooks. Evidence: docs/build-records/omarchy-root-build.json.

Omarchy image revision 2 adds the matching signature-verified settings data, helper scripts, inotify-tools and Python D-Bus/GObject dependencies (584 MiB). Revision 1 had an unresponsive startup; adding settings/helpers in RAM restored IPC, but plugin discovery still did not finish and helper children remained unreaped. Small valid/missing-command Quickshell probes continued ticking. No root cause is established yet; revision 2 hardware testing is in progress. Both previous compressed images are retained privately.


### Step 9 — real Omarchy shell/mobile bar passed (2026-11-15)

- [x] Include matching Omarchy/settings/Quickshell runtime payloads and a private libudev compatibility prefix.
- [x] Trace the Qt startup failure; prime its old-kernel forkfd fallback in the parent before loading the real host.
- [x] Build revision 3 (584 MiB), preserving the unmodified upstream host under a new filename.
- [x] Stage a clean read-only RAM mount without diagnostic overlays or preload libraries.
- [x] Pass the 120-second session with zero exit status and periodic shell IPC/active-bar checks.
- [x] Inspect screenshots; user confirms the clock/status bar is visible above the terminal.
- [x] Repeat non-root hardware GPU readback on the final image.
- [x] Verify native BOOT readback and unchanged recovery/DTBO/vbmeta hashes.
- [x] Leave an extended desktop session in native Linux testing mode, as authorized.
- [x] Add the mobile home/app drawer.
- [ ] Finish service compatibility work.
- [ ] Validate touch/S Pen and remaining hardware functions individually.

The extended session has started, not completed; no hour-long stability claim is made. The completed result is the bounded two-minute test. Android is not restored after this test, per the owner's updated instruction. BusyBox remains PID 1; current systemd is unsupported on 4.14. Step 9 remains in progress. Evidence and reproduction: docs/omarchy-shell.md and docs/build-records/hardware-test-07.json.


### Steps 9/10 — mobile home and real input checkpoint (2026-11-15)

- [x] Render the upstream mobile home and launcher from a RAM overlay.
- [x] Classify touchscreen/pen/key devices in the RAM udev database.
- [x] Supply missing pen resolution using panel dimensions and verified ranges.
- [x] Enumerate touch and tablet devices in libinput and Hyprland.
- [x] Capture actual touch, pen tip/proximity/motion and variable pressure; owner confirms both inputs respond.
- [ ] Verify desktop-entry app launch and complete a stable interactive repeat.
- [ ] Validate edge accuracy, palm rejection, rotation and remaining hardware.

The interactive desktop stalled in SquashFS reads under low available memory after a missed IPC response. Native recovery SSH remained available. Evidence is saved before reboot; root cause is not established. This is a partial milestone, not completion of step 9 or step 10. Details: docs/input-bringup.md and docs/build-records/hardware-test-08.json.


### Step 9/10 — lifecycle failures reproduced and fixed in test runtime

- [x] Pass a clean revision-4 home/launcher session and launch Foot via GIO.
- [x] Reproduce recents closing failure: a live toplevel capture races a disappearing app.
- [x] Add static recents app cards to the P613 profile while retaining switch/close behavior.
- [x] Identify Turnip's missing closes of allocation DMA-BUF descriptors.
- [x] Verify the driver fix on hardware: 64 allocation cycles changed from +64 leaked fds to zero.
- [x] Repeat GPU readback with the repaired library.
- [x] Complete ten actual Foot open/close cycles with recents visible, shell IPC and home-state checks.
- [x] Validate the combined fixes in a newly built immutable image.

The ten-cycle result used verified RAM overlays; the new image is building. Both the original display driver and earlier root images remain preserved. Full systemd service integration, OSK and remaining hardware work are open. Step 10 input response/pressure is confirmed, but accuracy, palm rejection and rotation are not yet validated.


### Steps 9/10 — final mobile profile checkpoint (2026-11-15)

- [x] Build revision 5 with complete plugin sources, GIO launch adaptation, static recents and repaired Turnip.
- [x] Verify the image hash and mount it cleanly without runtime overlays.
- [x] Pass the 120-second shell/home/launcher session with periodic IPC checks and zero exit status.
- [x] Repeat ten actual app open/close cycles with recents visible on the immutable image.
- [x] Pass the 64-allocation descriptor regression and GPU pixel readback from the final image.
- [x] Verify original recovery/DTBO/vbmeta hashes and the expected native BOOT hash.
- [x] Leave a longer native desktop session active, as authorized.
- [x] User confirms the final recents close remains visible and responsive.
- [ ] Complete longer interaction checks.
- [ ] Integrate on-screen keyboard, networking, audio and remaining services/hardware.

Touch/pen response and pen pressure are confirmed. The final workload retained at least 1,548,816 KiB available in the five-second samples; sampled ION heap usage reached 520,108 KiB. These samples are bounded observations, not performance or long-duration guarantees. Current systemd is unsupported on 4.14; BusyBox remains PID 1. Full steps 9 and 10 remain open. Evidence: docs/build-records/hardware-test-08.json and docs/input-bringup.md.


### Paused at owner request — 2026-11-15

Desktop/test-user processes and seatd were stopped, the Arch RAM root was unmounted, filesystems synced, and native power-off requested. The tablet disappeared from the Mac USB inventory afterward. No project containers or host test/flash/staging processes were running. The SSD is being detached/ejected for storage.

Resume from commit ec10d79's validated revision-5 image (SHA256 4d509fa2f13482c0de36d60458957f050ef8cd3796b35f2356fc16a1d515eb07), not an earlier root. The repaired Turnip library SHA256 is c0051c7823d64be174f883b823b0314880a183190fce9a760de06e5d7d550a86. Native BOOT remains installed (e6585dfd5a81025f3848e6a2cee20d4b5914a929b0153758365a4c964a74fbc6); Android was not restored, as authorized. RAM session state is lost at power-off.

When the owner reconnects the tablet and SSD and requests continuation, verify both devices, mount the case-sensitive build sparsebundle, boot/check native Linux and restage the revision-5 RAM image using the pinned-key staging helper. Enable the compatibility/input/mobile checks in the launcher. Next development work remains on-screen keyboard and service/hardware integration. Do not resume automatically while paused.


### Resumed at owner request — 2026-11-15; keyboard image prepared

The reconnected SSD/build volume was verified (filesystem check exit zero), and Download Mode was detected on SM-P613. A read-only PIT session rebooted the existing native image without flashing. Native kernel/BOOT readback matched the validated experiment. Development resumed explicitly after the owner's pause.

- [x] Preserve the tested revision-5 image and prepare a separate keyboard revision.
- [x] Install signature-checked Squeekboard, GTK/GSettings/dconf, wtype and libbsd dependencies.
- [x] Start the keyboard directly in the manual private session bus; enable the mobile keyboard plugin.
- [x] Configure the session's Wayland input-method environment.
- [x] Add offline keyboard-library, GTK import and profile checks, plus a visible typing fixture.
- [x] Verify keyboard visibility, real typing/Enter and show/hide behavior on the tablet.

Revision 6 failed startup because libbsd.so.0 was absent. The dependency was added explicitly and checked before revision 7 was packaged. Keyboard hardware validation remains pending; package installation alone is not a pass. Evidence: docs/build-records/keyboard-offline-validation.json.


### Step 9 — on-screen keyboard hardware checkpoint (2026-11-15)

- [x] Receive the requested text and Enter through the visible native keyboard fixture without synthetic typing.
- [x] Pass four hide/show visibility checks with the mobile plugin watcher active.
- [x] Complete a clean 120-second session with periodic keyboard/mobile checks and exit zero.
- [x] Pass five actual Foot open/close cycles with the keyboard service active.
- [ ] Integrate Wi-Fi, audio and power services; validate remaining input behavior.

Revision 7 is now the latest tested RAM image. Its SHA256 is 4f054089f3f90861911cae89454d70edd69ee2e1189c754acd697b0f9e9a85c1. Stock US keyboard layouts are validated; language/theme integration remains open. The earlier keyboard-pending note records the preparation stage. See docs/build-records/hardware-test-09.json.


### Step 10 — Qualcomm radio prerequisites (2026-11-15)

- [x] Reconstruct the saved LineageOS full vendor image offline and verify two reconstructions match.
- [x] Extract Samsung ADSP/modem firmware and LineageOS Wi-Fi configuration/BDF to private SSD storage.
- [x] Verify all 74 staged firmware file hashes in native RAM.
- [x] Bring ADSP and modem online with legacy QRTR discovery, protection-domain mapper and TFTP support.
- [x] Run RMTFS using RAM snapshots in read-only shadow mode; compare all four snapshots with original partitions afterward.
- [x] Discover WLFW service 69, transfer five BDF segments and receive calibration-report acknowledgement.
- [x] Observe the kernel's WLAN firmware-ready message.
- [x] Create a working WLAN interface and scan.
- [x] Validate network connection and mobile-shell network integration.

The current host probe fails with errno -14 before creating wlan0. An earlier ON request preceded firmware support startup, so a clean ordered startup is the next check. The BDF transfer initially failed on its last segment when total_size decreased per segment; keeping total_size constant succeeded, matching the inspected userspace implementations. Wi-Fi is not yet functional. No flash or original modem-storage write was performed. See docs/build-records/hardware-test-10.json.


### Step 10 — first native Wi-Fi scans (2026-11-15)

- [x] Reproduce the probe failure after a clean startup without IPA.
- [x] Load IPA firmware and initialize its SMMU mappings before Wi-Fi startup.
- [x] Create wlan0 on the unchanged native kernel.
- [x] Assign a temporary locally administered station MAC before scanning.
- [x] Complete three scans with both 2.4 and 5 GHz results (55, 43 and 65 BSS entries).
- [x] Recheck all four original modem-storage partitions against RAM snapshots.
- [x] Verify the consolidated startup helper from a fresh boot.
- [x] Validate authentication, DHCP, packet transfer and mobile network controls.

The prior failure record is retained as experiment history. IPA-first startup resolved the probe failure without a kernel change. The optional wlan_mac.bin lookup caused a 60-second wait; the new RAM-only address generator is intended to avoid that wait and serial-derived fallback. SSIDs, BSSIDs and raw modem data remain private.

The consolidated helper passed a fresh 120-second run, compared original storage with RAM snapshots, exited zero and stopped its support services with the modem OFFLINE. A subsequent supervised startup also succeeded without another reboot. Four temporary locally administered addresses supplied in a RAM-only wlan_mac.bin avoided the optional-file timeout.


### Step 10 — native Wi-Fi connection checkpoint (2026-11-15)

- [x] Enter the network password on the tablet using the native keyboard and a GTK test prompt.
- [x] Authenticate WPA2 personal with CCMP through a temporary wpa_supplicant runtime.
- [x] Acquire and apply an IPv4 DHCP lease without disrupting USB recovery.
- [x] Resolve DNS and retrieve two HTTPS sites with certificate verification enabled.
- [x] Disconnect, reconnect, reacquire DHCP and repeat a verified HTTPS request.
- [x] Remove the GUI request and supplicant configuration files from RAM after authentication.
- [x] Package the connection runtime and integrate shell network controls.
- [ ] Validate roaming, long-running connectivity, suspend/resume, audio and remaining hardware.

The owner supplied the network name privately and entered the password on the tablet. No password, derived key, SSID, BSSID or lease address is committed. Direct wpa_supplicant and BusyBox udhcpc work without systemd. The tested connection tools are temporary RAM additions to revision 7, not yet part of the immutable image. A radio-lifetime watcher retires the temporary supplicant when the bounded radio session ends; its exit-time behavior remains to be observed with an active connection. See docs/build-records/wifi-connection-test.json.


### Paused and powered off at owner request — 2026-11-15

The desktop/test-user processes, supplicant and supervised radio services were stopped. The modem reported OFFLINE. The resolver bind mount and complete Arch RAM root were unmounted, filesystems synced, and native power-off requested. The tablet then disappeared from USB. No project containers were running; stale host SSH sessions from earlier reboots were stopped. The build sparsebundle and SSD are being detached/ejected.

Latest validated milestones: revision-7 keyboard/mobile root, native dual-band Wi-Fi scans, WPA2 authentication, DHCP, verified HTTPS and reconnect (commit 373fe07). Native BOOT remains e6585dfd5a81025f3848e6a2cee20d4b5914a929b0153758365a4c964a74fbc6. Root revision 7 remains 4f054089f3f90861911cae89454d70edd69ee2e1189c754acd697b0f9e9a85c1. No Android restoration or new flash was performed. Credentials/session state are lost at shutdown.

On explicit resume, verify the SSD/tablet, mount the build sparsebundle and boot the installed native image. Restage revision 7 with stage-arch-ram-test.py, then stage the 80-file radio firmware set/tools with stage-radio-test.py and use run-p613-radio-test.sh. Its IPA-first sequence and ephemeral MAC file are validated. Start the mobile desktop with compatibility/input/keyboard checks. The connection prompt/runtime can be staged with stage-wifi-connection-test.py; the password must be entered on the tablet again. Next development remains packaging connection management and integrating shell network controls, followed by audio/power and remaining input/hardware checks. Wait for the owner's reconnect/resume instruction.


### Resumed at owner request — network image prepared (2026-11-16)

SSD/build filesystem verified cleanly. Download Mode detected; a read-only PIT session rebooted the existing native image without flashing. Kernel and BOOT hash matched the validated experiment.

- [x] Preserve revision 7 and build revision 8 with signed Arch NetworkManager, wpa_supplicant and iw.
- [x] Package hash-checked private radio firmware and pinned radio tools into the image.
- [x] Enable the upstream mobile quick-settings panel and add a manually supervised system bus/network service configuration.
- [x] Pass offline libraries, networking CLI and compositor configuration checks.
- [x] Validate NetworkManager and shell Wi-Fi controls on hardware.

The isolated experiment restricts NetworkManager management to wlan0 and uses RAM state. Its temporary policy bypasses polkit because there is no logind session; this is not a production multi-user policy. The original USB recovery network stays outside NetworkManager management.


### Step 10 — packaged networking and mobile controls validated (2026-11-16)

- [x] Package signed Arch network tools plus hash-checked radio firmware/helpers.
- [x] Run a manual system bus, wpa_supplicant and NetworkManager without systemd.
- [x] Restrict management to wlan0 and verify USB recovery remains unmanaged and reachable.
- [x] Correct the mobile panel's selection of unmanaged swlan0 to managed wlan0.
- [x] Enter the password directly through the upstream mobile Wi-Fi sheet.
- [x] Validate final revision 9 without code overlays; restore a saved profile only within tablet RAM.
- [x] Validate DNS, DHCP and certificate-verified HTTPS on the final image.
- [x] Toggle Wi-Fi off/on through the shell and automatically reconnect; repeat HTTPS through the dynamic resolver symlink.
- [x] Pass three actual app open/close cycles with the final network-enabled desktop.
- [x] Recheck the native BOOT hash and original modem-storage snapshots.
- [ ] Continue audio bring-up, power/suspend and remaining input/stability checks.

Revision 9 SHA256: 0f3921bb6064a6d69cd234ef2d775bde236f094ac703a9cb3ffd6038575ddb41. Revision 8 is retained, as are the earlier keyboard images. The final image includes the interface-selection patch, RAM connection-profile mounts and a resolver symlink that follows NetworkManager's atomic file replacements. All saved credentials remain exclusively in tablet RAM and disappear at power-off. Manual service startup and the experimental single-user authorization policy remain limitations. Evidence: docs/build-records/hardware-test-11.json and docs/network-services.md.


### Step 10 — native speaker playback checkpoint (2026-11-16)

- [x] Recover USB networking by reconnecting the tablet cable; native desktop stayed responsive and no reboot was required.
- [x] Enumerate main atoll sound card and DBMDX capture card, PCM endpoints and mixer controls.
- [x] Inspect the tablet's vendor mixer routes and preserve a read-only baseline.
- [x] Play quiet alternating stereo tones at 48 kHz, 16-bit; owner confirms both speakers.
- [x] Restore all eight routing/format controls and verify the PCM closed afterward.
- [x] Integrate desktop audio services and controls.
- [x] Validate built-in microphone capture.
- [ ] Validate headphones when hardware is available.

The bounded test left amplifier gain, limiter/boost and calibration controls untouched. Playback exited zero and restored every changed control. Temporary ALSA diagnostic binaries were used with the existing Arch alsa-lib; signed Arch utilities and desktop audio packaging are next. See docs/build-records/hardware-test-12.json.


### Step 10 — built-in microphone capture checkpoint (2026-11-16)

- [x] Apply the vendor main-microphone route and capture 160,000 mono samples at 16 kHz while the owner speaks/counts.
- [x] Observe changing signal levels (peak 11,378; overall RMS 487.52).
- [x] Restore all seven mixer controls and verify the PCM closes.
- [x] Delete raw audio from tablet RAM; transfer only numerical signal statistics.
- [ ] Validate microphone intelligibility/quality and desktop capture integration.
- [ ] Validate wired headphones when hardware is available (owner has none currently).

This validates capture through the main WCD/ADSP route; it does not establish DBMDX voice/wake functionality. Desktop audio packaging is in progress.


### Step 10 — desktop audio profile validated (2026-11-16)

- [x] Package signed Arch ALSA utilities, PipeWire, WirePlumber and pipewire-pulse in revision 11.
- [x] Expose the tested stereo speaker and mono main-microphone routes to desktop applications.
- [x] Run native PipeWire and PulseAudio-compatible playback; owner confirms final-image speaker volume and mute controls.
- [x] Receive desktop microphone frames, finalize bounded capture and delete raw audio locally.
- [x] Toggle microphone mute through the shell and restore its state.
- [x] Verify all fifteen routing/microphone controls restore after desktop shutdown and both PCM endpoints close.
- [x] Complete three actual app open/close cycles with the audio-enabled desktop.
- [x] Finish the bounded combined session check and leave an extended session active.
- [ ] Validate headphones/jack switching when hardware is available, microphone quality, longer audio load and suspend/resume.

Revision 11 image SHA256: a354700dd9753eeca3665ef543dfe9009bda70db689b6bfb35fc2d0c44e1ffe0. Built-in audio is usable through a fixed profile; it does not provide automatic headphone or Bluetooth routing. The desktop capture was deliberately stopped with SIGINT (recorder exit 1), then read for numerical statistics and deleted. Speech intelligibility and voice/wake features are not claimed. See docs/audio-bringup.md and docs/build-records/hardware-test-12.json.

The final 120-second desktop session exited zero, with periodic speaker/microphone-node checks. Both PCM endpoints closed and all fifteen mixer values matched their saved originals afterward. A longer audio-enabled session was restarted. Wi-Fi HTTPS also passed while the audio-enabled desktop ran.


### Paused and powered off at owner request — 2026-11-16

NetworkManager, the system supplicant/bus, desktop user processes, PipeWire/WirePlumber/PulseAudio compatibility and radio support services were stopped. The fifteen audio mixer controls were restored and the route-state marker cleared. The Arch RAM root was unmounted, filesystems synced and native power-off requested; the tablet disappeared from USB afterward. No project containers were running. The build sparsebundle and external SSD are being detached/ejected.

Resume from validated revision 11 (a354700dd9753eeca3665ef543dfe9009bda70db689b6bfb35fc2d0c44e1ffe0), with native BOOT unchanged at e6585dfd5a81025f3848e6a2cee20d4b5914a929b0153758365a4c964a74fbc6. Latest audio milestone is commit 4eb84a9. On explicit reconnect/resume, verify both devices, mount the sparsebundle, boot the native image and restage the latest root/radio/network services. Enable P613_ENABLE_AUDIO=1 along with input, compatibility and shell/keyboard checks. Wi-Fi credentials must be entered again because the profile was only in tablet RAM. Next work is power/suspend/resume and remaining quality/stability checks; headphones remain unavailable. Do not resume while paused.

### Step 10 — power/suspend bring-up started (2026-11-17)

- [x] Resume at owner request; verify SSD, native BOOT and recovery SSH.
- [x] Inspect deep/s2idle modes, suspend counters, wake sources and battery interfaces.
- [x] Receive a 20-second RTC alarm interrupt and restore its previous disabled state.
- [x] Add a bounded native RTC/suspend probe and diagnose the connected USB wake source.
- [ ] Prove actual deep-sleep time and timed resume, then repeat with the desktop/radio/audio stack.
- [ ] Integrate battery reporting and power-button/display policy.

Headphones/jack tests are explicitly deferred. Software USB-gadget unbinding alone did not permit the wakeup-count handshake; no suspend entry has yet been demonstrated. Physical USB disconnection is the next test. See docs/power-bringup.md.

### Step 10 — first actual deep suspend validated (2026-11-17)

- [x] Enter native `mem/deep` after physical USB removal.
- [x] Resume automatically after 20.142 seconds of measured suspended time.
- [x] Verify success counter 1, all suspend/resume failure counters zero, and recovery SSH after cable reconnection without reboot.
- [ ] Repeat with the desktop, touch/S Pen, graphics, radio and audio running.

RTC timing matched the automatic wake, but the vendor kernel reported an unknown wake cause. This proves the minimal native suspend/resume path only. Desktop restaging is in progress; headless touch/SDE resume warnings remain under investigation.

### Step 10 — desktop suspend diagnostic checkpoint (2026-11-17)

- [x] Start revision 11 mobile shell, keyboard and audio after the minimal resume.
- [x] Reconnect Wi-Fi and verify HTTPS.
- [x] Capture first desktop suspend abort: pending Wi-Fi `mgmt_txrx`/`tx_cmp` wake sources, EBUSY, zero sleep time.
- [x] Restore display power and verify the desktop/network remain available.
- [ ] Run bounded retries with the Wi-Fi scanner panel closed, then validate three actual desktop sleep/resume cycles.

The first desktop attempt is a recorded failure, not a completed resume test. The RTC helper now distinguishes transient EBUSY from other errors; retries remain bounded and do not disable wake sources.

### Step 10 — connected-WLAN suspend remains blocked (2026-11-17)

Closing the Wi-Fi panel and using ten bounded attempts did not permit sleep: nine suspend requests returned EBUSY and one handshake was blocked. Measured sleep remained zero. Kernel totals are success 1 / failed_suspend 10. The next run isolates desktop/audio suspend with Wi-Fi temporarily disabled and restores it afterward. Connected-WLAN suspend is still open.

### Step 10 — desktop deep suspend with Wi-Fi cycling validated (2026-11-17)

- [x] Complete three actual deep-suspend cycles with desktop/audio services active and WLAN temporarily disabled: 20.056, 20.453 and 20.466 seconds asleep.
- [x] Restore panel power and verify compositor, shell and speaker/microphone nodes after each cycle; no new kernel suspend failures.
- [x] Restore Wi-Fi, reconnect automatically and verify HTTPS 200.
- [x] Complete three post-resume app lifecycle cycles and a successful 30-second PipeWire playback test.
- [x] Obtain owner confirmation of audible tones and responsive input after resume.
- [x] Add and run a read-only battery probe with Samsung current-unit normalization.
- [ ] Integrate status-bar battery reporting and power-button/suspend policy.
- [ ] Resolve connected-WLAN suspend; verify microphone capture, power-button wake and longer drain/stability.

The safe tested sequence disables Wi-Fi for sleep and restores it afterward. It does not preserve the WLAN connection during sleep or provide secure locking. Headphone tests remain deferred.

### Step 10 — packaged battery telemetry candidate (2026-11-17)

- [x] Show a battery icon using the read-only normalized P613 helper in a RAM overlay; owner confirms icon visibility.
- [x] Identify the hidden-percentage setting and enable it in the P613 configuration.
- [x] Preserve revision 11 and build revision 12 with the helper/bar patch; signature, dependency and Hyprland configuration checks passed.
- [ ] Run revision 12 on the tablet and confirm numeric battery percentage.

Revision 12 SHA256: a7caac04f56736b02c0f7672ee748f6349b1805baddde61026b929506b1fbe2c (716894208 bytes). It is not yet tablet-tested. USB recovery stalled; after a cable reconnect, the Mac had a self-assigned address instead of its development address. The owner was asked to restore 192.168.77.2 on en5 because macOS requires administrator access. The live tablet still runs revision 11 with the battery RAM overlay and hidden percentage.

### Step 10 — revision 12 battery percentage validated (2026-11-17)

- [x] Recover native Linux after the USB stall using a read-only Download Mode session and normal reboot; no flash.
- [x] Stage verified revision 12 and start desktop, OSK and audio nodes.
- [x] Complete three revision-12 app lifecycle cycles.
- [x] Obtain owner confirmation of numeric battery percentage and Wi-Fi connection.
- [ ] Recover/diagnose recurring USB network stalls, finish revision-12 HTTPS/audio checks and run the prepared Power-button wake test.

Network services must start before Quickshell in this manual-service prototype. USB SSH stalled again near the Wi-Fi connection despite the correct host address and route. A temporary Wi-Fi-off diagnostic is pending. The Power-button test is prepared with a 90-second RTC fallback, but has not been started.

### Step 10 — native Power-key wake trial armed (2026-11-17)

The owner opted for Download Mode instead of the Wi-Fi relay. After reconnecting the tablet cable, the Mac detected Download Mode and a read-only PIT session rebooted native Linux. The minimal native root is now running, with no Arch/radio services. RTC alarm delivery was rechecked successfully (20.320 seconds). A single Power-key wake trial is armed with a 90-second RTC fallback and IRQ-count capture. Its outcome is pending; no automatic power-button policy is active.

### Step 10 — DBMDX firmware / SPI suspend diagnostic (2026-11-17)

The first Power-key trial recorded 0.958 seconds asleep and two Power-key IRQs, but about 17 seconds in preparation; button wake remains unconfirmed. A missing DBMDX request timed out during preparation. Matching vendor firmware was freshly extracted, hash-verified and loaded in RAM; the driver then reported HIBERNATE/SLEEPING. With firmware loaded, however, ten repeat suspend attempts failed on a80000.spi (-16). Firmware staging remains optional and is excluded from normal Arch setup. A temporary sequential-PM test is now armed; it will restore the original pm_async value. No firmware blobs or partition changes are committed.

### Step 10 — native Power-button wake demonstrated (2026-11-17)

- [x] Complete 59.194 seconds of actual deep sleep with DBMDX firmware loaded and sequential PM callbacks.
- [x] Wake before the 90-second RTC fallback following the owner's Power press; IRQ count increased 16 to 18.
- [x] Verify no new suspend failures and restore pm_async from 0 to its original 1.
- [x] Validate this firmware/sequential-PM combination with the desktop, radio and audio stack.

This establishes minimal native Power-button wake; the vendor wake-reason string remains unknown. It does not enable an automatic power-button sleep/lock policy. Optional firmware staging and the source hashes are retained for reproducibility; blobs remain private.

### Step 10 — desktop Power-button wake and post-resume regression passed (2026-11-17)

- [x] Enter actual desktop deep sleep for 16.975 seconds with optional DBMDX firmware and sequential callbacks.
- [x] Resume following Power-button input before the 90-second RTC fallback; IRQ press/release counts captured.
- [x] Restore display, shell and normal pm_async=1; no new suspend failures.
- [x] Complete three app lifecycle cycles and two successful 30-second PipeWire playback runs after resume.
- [x] Obtain owner confirmation of audible tones, responsive finger/S Pen input and visible battery percentage.
- [ ] Implement automatic power-button sleep/lock policy and low-battery actions.
- [ ] Resolve connected-WLAN suspend and USB recovery stalls; validate post-resume capture and longer unplugged drain/stability.

Evidence: docs/build-records/hardware-test-15.json. Revision 12 remains a7caac04f56736b02c0f7672ee748f6349b1805baddde61026b929506b1fbe2c. Current tablet: this image is running in RAM with radio/network/audio/desktop services, optional DBMDX firmware loaded, WLAN enabled but unconnected, and pm_async restored to 1. Native BOOT is unchanged. The test worker's sequential-PM and Wi-Fi-off settings apply only during the manual sleep experiment. Headphones remain deferred; no automatic sleep/secure-lock daemon is enabled.

### Stopped and powered off at owner request — 2026-11-17

Stopped NetworkManager, supplicant/system bus, desktop user processes and audio services. The fifteen audio route controls restored successfully and their state marker cleared. Stopped radio support and seatd, unmounted the Arch RAM root, synced and requested native power-off. No project containers were running. The build sparsebundle and external SSD are being detached/ejected.

Resume only when requested with both devices reconnected. Latest validated image is revision 12 (a7caac04f56736b02c0f7672ee748f6349b1805baddde61026b929506b1fbe2c); BOOT is unchanged. Latest completed power evidence is hardware-test-15: manual desktop Power-button wake with optional DBMDX firmware, Wi-Fi disabled during sleep and sequential PM callbacks, followed by app/input/speaker/battery checks. All RAM firmware/profile state is lost at power-off. Optional DBMDX firmware staging must precede Arch mounting if repeating that combination; normal Arch staging does not load it automatically. Automatic sleep/lock, connected-WLAN suspend and USB recovery stalls remain open. Keep headphones deferred.

### Step 10 — Power-button supervisor display controls passed (2026-11-18)

- [x] Reconnect SSD/build image and boot the existing native BOOT using a read-only Download Mode session.
- [x] Stage optional DBMDX firmware, revision 12 and network/audio/desktop services in the tested order.
- [x] Implement a root Power-button supervisor that reads only qpnp_pon KEY_POWER without grabbing the input device.
- [x] Obtain owner confirmation of Power-button display-off/on over USB; kernel suspend counters remain 0/0 and pm_async remains 1.
- [ ] Validate unplugged automatic suspend with the 90-second fallback, cancellation and wake-event debouncing.
- [ ] Validate untimed sleep and package the supervisor in the next image.

The supervisor is currently a RAM prototype, initially in display-only mode. It does not implement secure locking or low-battery shutdown. The battery initially reported 1% and is charging; it reached 5% during the display test. A compiled untimed probe mode leaves RTC settings unchanged, but has not yet been hardware-tested.

### Step 10 — Power-button initiated suspend passed (2026-11-18)

- [x] Confirm the USB safeguard with suspend enabled: injected evdev taps toggled the display, with no kernel suspend and no pm_async change.
- [x] Diagnose the initial automatic-sleep failure: Arch's sysfs mount was read-only; no sleep occurred.
- [x] Bind only pm_async, wakeup_count and state writable into Arch; their kernel root-only permissions remain intact.
- [x] Fix cleanup to attempt power-policy, Wi-Fi and display restoration independently; a failing-worker injection restored all three without entering suspend.
- [x] Complete actual Power-button initiated sleep/resume: 24.366 seconds asleep after one bounded busy retry, then Wi-Fi and pm_async=1 restored.
- [ ] Validate the untimed mode and package the supervisor in the next image.

The live supervisor still uses the 90-second fallback. Root-only PM bindings must be removed before unmounting Arch, after stopping the supervisor. The native setup/unmount helpers and opt-in desktop launcher now manage that lifecycle. Secure locking and low-battery shutdown remain out of scope for this supervisor.

### Step 10 — untimed Power-button sleep passed in the live prototype (2026-11-18)

- [x] Add worker diagnostics and bounded retries for changed wakeup-count handshakes.
- [x] Enter 61.105 seconds of measured deep sleep with the RTC left unchanged and no alarm enabled.
- [x] Resume through the Power-button flow; owner reports no automatic wake during the observed interval.
- [x] Restore Wi-Fi and pm_async=1; no new suspend failures in the successful untimed run.
- [x] Verify ordinary desktop-user write denial on all three scoped power attributes.
- [x] Package and validate revision 13.

The first untimed request failed before kernel suspend; its exact child error was not captured, so a wake-counter race is not asserted as its proven cause. Diagnostics now retain worker stdout/stderr. The passed run measured about 61 seconds asleep, not the full requested two-minute interval. Longer suspend/drain testing remains open. Revision 13 will preserve the existing package versions through the offline reuse option and retain revision 12 as rollback.

### Step 10 — revision 13 packaged; device validation underway (2026-11-18)

- [x] Build revision 13 offline with the exact revision-12 package-version list.
- [x] Include the root Power-button supervisor and hash-verified static suspend worker.
- [x] Pass an injected preparation-cancellation check without entering suspend.
- [x] Stop the live prototype and restore audio; remove all three PM attribute bindings before unmounting the old RAM root.
- [x] Validate the packaged startup/stop lifecycle and Power-button behavior on the tablet.

Candidate SHA256: 458e84d38f8adf50e3b15c9bd33de529ccc35f693ce0607df12dc8e22eecc168 (717172736 bytes). Revision 12 remains preserved. Revision 13 adds no package upgrades; Power controls are opt-in via the native desktop launcher. Optional DBMDX firmware remains a separate pre-mount staging step for the tested configuration. No partition image has been flashed.

### Step 10 — revision 13 owner checks passed; USB log collection lost (2026-11-18)

Packaged supervisor startup/hash checks and managed stop/cleanup passed. The owner reported working desktop/input, tones and battery percentage after the Power-button check. The Mac then had a self-assigned USB IPv4 address and SSH was unavailable. The owner entered Download Mode before the final RAM logs could be collected, so no exact packaged-image sleep duration or playback exit code is asserted for this boot. A read-only PIT session rebooted native Linux; the same image is being staged again. A read-only Power validation window will show the actual measurement on the tablet, independent of SSH recovery. Closing Foot should not stop the separate root SSH/Power services; the USB issue remains unresolved.

### Step 10 — revision 13 Power-button controls completed (2026-11-18)

- [x] Validate USB display-off/on behavior and the no-suspend USB safeguard.
- [x] Validate Power-button initiated untimed deep sleep and Power-button wake in the packaged image.
- [x] Recover the exact final result over SSH: 12.785 seconds asleep, RTC alarm disabled, pm_async=1 and Wi-Fi enabled afterward.
- [x] Handle one changed wakeup-count handshake with a bounded retry; kernel suspend success 1 / fail 0 in this fresh boot.
- [x] Obtain matching on-tablet owner observations: about 12.7 seconds and RTC alarm “no.”
- [x] Complete three app lifecycle cycles before sleep and three after resume.
- [x] Validate packaged supervisor startup/stop, root-only PM access, cleanup restoration and cancellation handling.
- [x] Preserve revision 12 and build revision 13 offline without package-version changes.
- [ ] Continue connected-WLAN sleep, USB reliability, secure locking, idle/low-battery policy, microphone-after-resume and longer drain/stability work.

Final image: 458e84d38f8adf50e3b15c9bd33de529ccc35f693ce0607df12dc8e22eecc168, 717172736 bytes. Evidence: docs/build-records/hardware-test-18.json; packaged cleanup and owner speaker/input/battery checks are also recorded in hardware-test-17. The tablet is left in the running revision-13 test desktop with opt-in Power controls enabled and no RTC fallback. Firmware and the Arch root remain RAM-only; BOOT is unchanged. Headphones remain deferred.

### Step 10 — remaining acceptance campaign resumed (2026-11-19)

- [x] Verify SSD/build mount, reboot native Linux through a read-only Download Mode session, and stage revision 13 with optional DBMDX firmware.
- [x] Restore network, audio, desktop and packaged Power services.
- [x] Repeat owner-entered Wi-Fi authentication, obtain a DHCP address and verify HTTPS 200 on revision 13.
- [x] Establish a temporary native WLAN SSH listener using the existing host/client keys, with passwords and forwarding disabled and a 30-minute lifetime.
- [ ] Complete OTG keyboard/mouse interaction and reconnect checks.

USB SSH stalled again despite the correct host address/route; a physical cable reconnect restored access without rebooting. This remains an unresolved reliability issue. The new bounded LAN helper allows OTG tests without depending on USB networking. Listener teardown remains to be exercised. Bluetooth headphone testing is software-blocked: the current kernel lacks HCI UART transport, no HCI controller is registered, and BlueZ/Bluetooth audio routing are absent. The owner has Bluetooth headphones and an OTG hub; wired headphones remain unavailable. See docs/acceptance-matrix.md for the remaining scope. Private evidence is under work/hardware-test-19.

### Paused at owner request (2026-11-19)

Stopped the OTG watcher, network/desktop/audio/Power services, and temporary LAN SSH listener. Audio routes reported restored; Power binding/PID markers were absent. Stopped the radio supervisor and its sleep child, unmounted the Arch RAM root, synced and received SHUTDOWN_REQUESTED before SSH went offline. No partition writes were performed.

USB keyboard/mouse did enumerate in the kernel, but owner interaction failed. A capability-based USB input classification change is saved as an **unvalidated prototype**: syntax and execution against built-in inputs passed; execution with USB input attached and desktop restart are still pending. It is not included in revision 13. The 30-minute WLAN SSH helper expired normally; a later 60-minute instance was verified and stopped during shutdown. USB re-enumeration required a ten-second cable disconnect. Resume only after the owner reconnects devices and asks to continue. Build image and SSD are being safely ejected.

### Shelved and cleanup authorized (2026-12-08)

Owner requested documentation and removal of all project-related local data, including builds, caches and containers. Final handoff: docs/SHELVED.md. No further tablet tests or flashes are requested. Preserve only tracked source/documentation on GitHub; delete local private backups/keys and binaries rather than publish them. Cleanup verification will be recorded before deleting the local checkout.

### Shelving cleanup verified (2026-12-08)

Removed the SSD project folder (about 78 GiB), matching Downloads archives/extractions and Omarchy ISO, old Codex audit/output files and the empty project visualization folder. Removed nine project Docker images, two downloaded build base images, both project volumes, all identified project build cache and build history. Docker now reports zero images, containers, volumes and build cache; no containers existed before cleanup. Removed the duplicate matching SM-P613 ROM under Documents/platform-tools; retained shared Android tools and another device’s flame ROM. No tablet writes or connection were performed. Final local checkout deletion follows the push/verification of this receipt, then SSD eject. Source, patches, sanitized results and the complete restart handoff remain on GitHub.

### Source-only modern-kernel audit completed (2026-12-18)

- [x] Recreate small source/documentation checkouts, without restoring old binaries, private keys/backups, SSD build image or Docker resources.
- [x] Pin gta4xlve-pmos at ac40ad2236515ed363f589ae9ffce851e01a2290.
- [x] Resolve both advertised stable base tags and verify all 25 patches apply sequentially to each changed-file snapshot (50 checks).
- [x] Compare the resulting board/driver/config/packaging code against our hardware records and pinned vendor SM5714 code.
- [x] Record a patch-by-patch audit and machine-readable source/config hashes.
- [x] Replace the old default plan with modern-kernel evaluation gates and explicit build/hardware authorization boundaries.
- [ ] Resolve charger register-width/protection, boot packaging/AVB/root contract, fresh recovery and complete firmware/service reproduction blockers before a future build phase.

No compilation, DT compilation, rootfs/image generation, Docker startup, tablet access, reboot or flash was performed. The candidate is promising, not build/flash-ready. Main findings: 16-bit charger regmap versus pinned vendor byte transactions; inherited charging values and incomplete protection policy; opaque boot-image tail preservation; missing audio workaround; undocumented Bluetooth IBS setting and private address placeholder; peripheral-only USB; no demonstrated S Pen or suspend support. Patch applicability does not establish any new hardware pass. See docs/mainline-port-audit.md and docs/build-records/mainline-port-audit.json.

### Gate 1 source/design work (2026-12-18)

- [x] Add version-matched diagnostic charger patches (8-bit register values, read-error propagation, no charge-control writes or inherited phone current/autostop programming). Firmware-configured charging is not disabled; managed charging is not implemented.
- [x] Fix gauge SOC-error paths before capacity/energy calculations.
- [x] Define explicit diagnostic initramfs/header/cmdline/DTB/AVB/root/recovery contract and add read-only template inspector. No image generator was run or delivered.
- [x] Pass four follow-up patch-application checks and eleven in-memory parser tests. No C compilation or DT compilation.
- [x] Document missing proprietary firmware hashes/formats, a630_gmu versus old a618_gmu mismatch, MPSS/PD/RMTFS prerequisites, amp/UCM reproduction gap and private Bluetooth identity/IBS requirements.
- [x] Pin upstream Omamobile source review and add a design-only ram-only descriptor with empty write lists and no Pixel slot-A panic.
- [x] Record source-level board inheritance, recovery plan and phased service admission.

Bounded-diagnostic Gate 1 deliverables are complete; no new hardware capability is asserted. Before hardware, fresh backups, compiled image/DT checks and inherited charging safety must be reviewed. Managed charging, firmware provisioning and audio reproduction remain explicit runtime prerequisites. No kernel/rootfs build, image generation, Docker startup, tablet access, reboot or flashing occurred. Gate 2 remains unauthorized.

### Gate 2 authorized: offline workspace/toolchain ready

Owner authorized builds/offline validation and supplied /Volumes/Siva/Development. Created a separate case-sensitive APFS sparsebundle on the NTFS SSD, fetched pinned source, prepared ARM64 GCC/LLVM/dt-schema toolchain and applied all 27 source patches. The first bind-mounted compile was stopped for filesystem throughput; a bounded project-owned Linux scratch volume is used for compilation and exports go to SSD. Kernel, modules and Arch diagnostic root are in progress. No tablet access or changes. Details: docs/gate2-offline-build.md.

### Gate 2: initramfs and DT compile/merge milestones

Diagnostic initramfs assembly and ARM64 BusyBox/Dropbear linkage checks passed; it contains no personal SSH keys or proprietary firmware and is not hardware-admitted. Board DTB and Samsung overlay compiled and merged offline. Explicit overlay address/size cells remove its local default-cell warnings. Identity, boot-selection IDs, reserved-range non-overlap and unchanged merge ranges passed. Full schema validation emitted 22 diagnostic headings despite process exit zero; the strict project validator correctly marks this failed. Diagnostics are recorded, including board compatibility, codec, Bluetooth, pinctrl, CDSP, RPMh regulator, SoundWire, buttons and vibrator issues. No schema-clean or hardware-ready claim.

Selected upstream boot-method/storage-guard/root-policy/module-load fixtures and all 11 local boot-inspector tests passed in a network-disabled container. Kernel/module compilation and root filesystem finalization continue; no tablet access. Offline milestones and exact hashes are in docs/build-records/gate2.

### Gate 2: kernel and integrated diagnostic root complete; exit blocked

- [x] Build Linux 7.3.3-gta4xlve Image.gz, board DTB and all 749 configured modules with Gate 1 charger/gauge fixes. Verify module release/vermagic and symbol-version dependency graph. Record compiler/config differences and W=1 warnings; no warning-clean claim.
- [x] Integrate modules into a separate Arch/systemd diagnostic root. Pass pacman dependency consistency, offline sshd/NetworkManager unit verification and read-only e2fsck. Compress/export root; verify decompressed round-trip SHA256 matches the original image.
- [x] Export checksums, package/toolchain versions, config differences and explicit NOT_FOR_FLASHING/hardware_admitted=false manifests. Correct Bluetooth parameter owner to hci_uart based on compiled module evidence.
- [ ] Resolve 22 DT-schema diagnostic headings. Compilation/merge/memory-map checks passed, schema did not.
- [ ] Implement and validate final BOOT packaging after fresh trusted template/authentication-policy inputs become available. No final flashable image or combined root boot chain was generated.
- [ ] Provision private firmware, identity/calibration, recovery keys and qualified charging/services; these remain absent, not simulated as working.

Gate 2 remains incomplete at its exit criterion. The diagnostic initramfs and Arch filesystem are independently built components, not a tested Omamobile boot. No tablet access, reboot, flashing or device change occurred. SSD artifacts are under /Volumes/OmarchyGate2/build inside /Volumes/Siva/Development/OmarchyGate2/OmarchyGate2.sparsebundle. See docs/gate2-offline-build.md and docs/build-records/gate2/offline-milestones.json. Builds and verification jobs have finished; hardware Gates 3–5 remain unauthorized.


### Gate 2 DT/schema source follow-up (2026-12-21)

- [x] Review all 22 original diagnostic headings against DTS, binding and driver code.
- [x] Deliver a 7.3.3-only follow-up patch for node/state names and precise driver-supported binding properties/compatible tuples. Preserve IRQs, memory ranges and CDSP/LPASS driver fallbacks. Explicit GPIO69 mux and equivalent TLMM touchscreen configuration remain hardware-untested.
- [x] Recompile board DTB and overlay merge offline. Pass all five modified binding metadata checks, full-board schema validation with empty diagnostics, board identity and reserved-memory checks.
- [x] Reject nine mutated DTB fixtures; preserve MPSS's six-IRQ requirement and reject invalid tuples, types, domains, GPIO counts and unknown properties.
- [x] Export separately hashed candidate DTBs, updated manifest, original failure history and new pass/fixture records. Kernel C/Image/modules/initramfs/root are unchanged; inherited DTC warnings remain.

The DT-schema blocker is resolved locally. Gate 2 exit remains blocked on trusted fresh boot inputs, the final packager/root boot chain, private firmware/recovery keys and service qualification. No tablet access or change. See docs/gate2-offline-build.md and patches/mainline/gate2/README.md.


### Gate 2 boot packaging/root-chain milestone; hardware preparation authorized

- [x] Pin official AOSP mkbootimg/unpack_bootimg source and imported-file checksums. Implement local unsigned intermediate packaging; independently roundtrip real kernel/RAM-root/DTB components against a synthetic template. All 16 packaging tests and 11 legacy preflight tests pass.
- [x] Build a compact Arch systemd RAM root with storage guard, udev and independent unprovisioned key-only recovery. Final units verify without diagnostics. Fix missing dlopen libraries and explicit udev socket Service= discovered by VM tests.
- [x] Prove the same kernel's init-to-systemd PID1 handoff, active udev, read-only virtual disk, RAM-only mounts, absent unprovisioned recovery listener and clean shutdown in ARM64 QEMU. A second forbidden root=/dev/vda boot stops before systemd. No Samsung capability is inferred.
- [x] Record new standing authorization: use tablet as dedicated development hardware; erasure permitted if needed. Detect Download Mode and download fresh PIT with --no-reboot. Save raw/layout/hash/logs privately; no device storage writes or reboot command.
- [ ] Obtain actual boot/DTBO/recovery/verification/firmware/identity inputs through an accessible existing recovery or running system, with device+host hashes. ADB has not appeared yet; owner was asked to enter recovery.
- [ ] Complete final authenticated packaging under existing trust/rollback policy, provision private recovery keys/firmware and qualify actual Samsung behavior. Unsigned intermediate and VM tests do not close these requirements.

See docs/gate2-boot-chain.md. Original no-device-access records describe the preceding offline phase; the newly authorized read-only hardware preparation is separate. No wipe or flash has occurred.


### Fresh recovery set, private keyed RAM root and partition candidates

- [x] Enable ADB through the owner's existing recovery menu; confirm root Lineage Recovery, SM-P613, bootloader P613XXS8CYE1, unlocked/orange state, 4096-byte blocks, BOOT/RECOVERY 96 MiB, DTBO 24 MiB and matching live msm/board IDs.
- [x] Capture all 70 physical non-userdata/non-super partitions (~1.83 GiB), excluding parent disks, with matching device-before/host/device-after hashes. Raw firmware/calibration/identity/restoration data stays private on SSD.
- [x] Pin AOSP avbtool/mkdtboimg. Finish exact-size BOOT/DTBO candidates with new hash footers under the existing NONE policies; verify source/output integrity, table entry, header and size. Preserve footer flags/rollback and leave signed top-level vbmeta untouched. No authentication/signed-chain claim or policy downgrade.
- [x] Correct nominal-header-versus-runtime-address assumption using hashed recovery FDT/iomem observations. Preserve actual matching nominal fields; leave candidate physical placement for hardware validation. No invented physical address or synthetic relocation evidence.
- [x] Generate fresh private recovery keys/pins. Correct Dropbear child re-exec interpreter/RPATH; verify strict OpenSSH host pin, valid-key login and wrong-key rejection in a disposable network-none fixture. Public RAM root v4 and private keyed v2 supersede older archives.
- [x] Repeat VM PID1/udev/read-only/shutdown proof and forbidden-root rejection. Pass 18 payload tests, 8 policy/table tests and 11 original inspector tests. Export manifests, hashes and first attended test/restore plan.
- [ ] First attended actual-tablet RAM boot/USB/storage/basic-power proof. No new image has been flashed or booted; no wipe, partition write or agent-issued reboot has occurred yet.

Standing hardware authorization remains in force. The next manual action is entering Download Mode for the narrowly scoped BOOT+DTBO test, after final preflight. Managed charging, firmware-dependent peripherals and full desktop remain later gates.


### Actual SM-P613 mainline diagnostic: first boot/USB/storage pass

- [x] Reverify normal Download Mode, actual unique mode identity, unchanged PIT and candidate hashes. Recovery ADB and Download Mode serials differ; record both privately and correlate the single Samsung device/physical mode transition/PIT rather than pretending they are the same identifier.
- [x] Normal Heimdall upload of the reviewed BOOT+DTBO pair succeeded and rebooted into Linux 7.3.3-gta4xlve. No other partition was written; no wipe or verification/lock/rollback change.
- [x] Actual pinned-key Mac SSH works over USB NCM. systemd is PID1; diagnostic target, udev, recovery and storage guard are active, independent of a desktop.
- [x] Verify 82 nonvolatile block nodes RO, no internal filesystem mounts and no unprovisioned modules loaded. All five critical native readback hashes match expected candidate/original values.
- [x] Return to unchanged Lineage Recovery; a tablet-only cable reconnect cleared a stale Mac NCM identity and restored root ADB. Verify all five critical hashes again. Mainline runtime reconnect durability is not inferred from that transition.
- [x] Investigate temperature reporting before longer tests (resolved by the hardware thermistor correction below): mainline399 versus recovery284 pre-test/288 afterward. Do not call this managed charging, validated sensor calibration or a proven overheating event. Device is left in recovery; normal boot currently selects the new headless diagnostic.

Native proof/logs and all private images remain on SSD. Public summary: docs/build-records/gate3/first-mainline-diagnostic.json. Full new-kernel graphics/input/WLAN/audio/suspend/desktop qualification and repeated cold boots remain open. Earlier vendor-kernel feature passes remain historical, not transferred claims.

### Temperature investigation: source mismatch confirmed

- [x] Compare pinned vendor gauge/battery/ADC paths and actual recovery DTB wiring.
- [x] Capture ten simultaneous recovery samples: battery28.9 C, gauge43.4–43.5 C; all ten battery values match the board's raw-ADC lookup table exactly.
- [x] Identify the fault as exporting the gauge SRAM sensor under the battery-temperature ABI. The gauge conversion agrees with Samsung; no offset correction is justified.
- [x] Implement correct PM6150 thermistor input and separately labelled gauge diagnostic; compile/schema/unit checks and actual-device ambient comparison passed before desktop work.

Source/evidence: docs/temperature-investigation.md. Recovery ADB currently works through the native Mac backend after the USB transport issue; mounting system was not used as a source modification or bypass.

### Temperature correction: offline validation complete, hardware comparison prepared

- [x] Route battery temp through the board's PM6150 ADC5 0x4f ratiometric thermistor and exact calibration table; retain SRAM temperature as separately labelled read-only hwmon.
- [x] Compile the new kernel/DTB; config and Module.symvers match baseline. Six production-helper tests cover all 65,536 ADC codes and all 65,536 gauge words, calibration knots, ten real samples and invalid/error cases.
- [x] Pass full DT schema/identity/reserved-memory checks and four invalid-binding fixtures. New missing/bad/out-of-table inputs return errors rather than gauge/cached/clamped substitutes.
- [x] Capture fresh current BOOT/DTBO/recovery/vbmeta restoration inputs; generate and structurally/hash/policy validate a BOOT-only candidate. Existing validated DTBO overlay remains unchanged.
- [x] Short actual-device ambient sensor/ADC/lookup/hwmon comparison and return to recovery: 20 exact ADC matches, native/post-recovery hashes verified. Charging control remains unchanged.

### Temperature hardware test paused; local-model setup requested

The BOOT-only thermistor test upload failed at54% with Mac USB bulk pipe-stall
errors. Tablet remained Download Mode; owner reported no red error text. A same-
image normal-tool retry began after cable reconnect, but final write status has
not been verified because the SSD/workspace and tablet were disconnected.
**BOOT completeness is unknown and must be repaired/verified before normal boot.**
No additional partition was targeted. The owner explicitly paused hardware work
and requested local-model/Codex setup. See HANDOFF.md for exact private logs,
backups/candidates, source commits and resume steps. Temperature source correction
is offline-validated, not yet hardware-validated; desktop remains paused.

### Local model environment ready; tablet work stays paused

- [x] Verify Apple M4/16 GiB resources and existing Ollama/Codex installation.
- [x] Download Qwen3.5-4B (4.0 GB MLX) and create a 64K-context project tag.
- [x] Configure isolated local Codex home/launcher, preserving cloud default/auth.
- [x] Exercise local shell/edit/test tools on an isolated conversion fixture;
  independently verify all three tests pass. Record mistakes and practical limits.
- [x] Add reproducible config/catalog, launch/unload scripts and operating guidance.
- [ ] Optional desktop model-picker integration (requires app setup/restart).
- [ ] Optional 9B comparison with sufficient disk/memory and builds stopped.

See docs/local-models/README.md and smoke-test.md. No hardware operation,
Docker cleanup or kernel build occurred during this setup.

### SSD-backed multimodal local model setup

- [x] Confirm /Volumes/Siva is mounted (about 1 TB free); keep hardware work paused.
- [x] Copy the existing 4B store to Development/OmarchyModels; SHA256-verify all
  740 copied files. Retain the internal fallback; no unrelated data removed.
- [x] Add an isolated loopback service on port 11435 with SSD model/log paths,
  cloud features disabled, one loaded model/request, queue two and 2-minute idle
  unload. No new VM/container or persistent launch service.
- [x] Validate actual Codex image input and the standalone image helper with a
  synthetic red-left/blue-right two-shape fixture. Observed 4.2 GB, GPU/MLX,
  64K context and 40% system memory free during this small test.
- [x] Check absent-store/stale-PID guards, launch, unload, stop and auto-start.
- [x] Keep cloud defaults/auth unchanged; unload and stop project service after
  tests. Tablet was not accessed, built for or flashed during this setup.

Initial image attempts were stopped because the SSD copy was incomplete and a
fixture path was incorrect; neither was counted as a pass. Final validation used
the verified SSD store and the checked-in actual image. This is a limited visual
smoke check, not an OCR/complex-screen accuracy benchmark. See
`docs/local-models/multimodal-test.json` and the updated usage guide.

### Tablet work resumed: BOOT verification before temperature test

- [x] Owner explicitly resumed hardware work using both cloud and local models.
- [x] Mount SSD workspace and inspect saved logs: both upload attempts exited1;
  retry failed to begin USB session. Current BOOT remains unverified.
- [x] Detect Samsung Download Mode through normal Heimdall detection; no write.
- [x] Complete bounded local-model collector review, independently assess its
  suggestions and unload/stop local service afterward.
- [x] Read current BOOT and untouched critical partitions in Lineage Recovery: all five match pre-fix baseline; corrected candidate not yet installed.
- [x] Install corrected BOOT, verify native/post-recovery readback, finish ambient
  thermistor comparison and return to recovery before desktop integration.

Awaiting attended recovery entry/ADB. See
`docs/build-records/temperature/resume-preflight.md`.

Recovery verification milestone: all five critical partition digests match the
saved pre-fix inventory; fresh paired battery/ADC/gauge samples captured. The
corrected BOOT still needs installation. Software bootloader reboot selected a
different USB mode; awaiting manual Samsung Download Mode. No write occurred.

BOOT installation currently blocked before USB session/upload: libusb-99,
USBDeviceOpen0xe00002d8 (SDK kIOReturnNotReady). Read-only PIT queries fail the
same way. No new write began. Await physical Download Mode restart/reconnect;
resume with read-only USB check. Temperature test and desktop remain pending.

### Corrected BOOT and ambient temperature hardware validation passed

- [x] Fresh Download Mode restart cleared USB not-ready state; read-only PIT
  matched baseline, followed by normal BOOT-only upload (exit0).
- [x] Boot corrected7.3.3 kernel; verify pinned SSH, four services,82 RO block
  nodes, RAM-only mounts and all five native critical partition digests.
- [x] All20 battery samples exactly match the board ADC lookup:30.2C battery,
  separately labelled gauge40.2–40.4C. No offset correction was applied.
- [x] Return to Lineage Recovery/root ADB; verify corrected BOOT digest and
  unchanged DTBO/recovery/vbmeta/vbmeta_system. Recovery TBAT29.9C before/30.1C after.
- [x] Reject four altered evidence fixtures; preserve public summary/private logs.

Temperature provenance blocker is resolved for this boot. Repeated boots, managed
charging/thermal control, touch firmware (49 Himax checksum messages observed),
other peripherals and desktop integration remain open. The collector emitted a
systemctl missing-bus warning during return; actual recovery was independently
verified, not inferred from its marker. Tablet is left in Lineage Recovery.
See docs/build-records/temperature/hardware-validation.json.

### Mainline touch/graphics source audit milestone

- [x] Confirm actual recovery HX83102E, ten points, firmware IC/bin version0A0853
  match and80-byte report length. No new firmware flash is indicated by this evidence.
- [x] Compare pinned Samsung source: SEC_PALM_FUNC adds24 bytes, byte-sum check
  covers80; mainline reads/checks56. Coordinates/count retain their base offsets.
- [x] Obtain bounded local-model parser review, independently assess against
  source and stop/unload it before compilation.
- [ ] Implement board-specific report selection and test without weakening checks.
- [ ] Build/schema validate, then actual idle/press/drag/release/recovery checks.
- [ ] Provision/validate mainline graphics firmware and DRM independently.

See docs/mainline-input-graphics.md. Desktop integration remains paused.

### Graphics firmware preparation milestone (offline only)

- [x] Extract own a615_zap MDT/segments from read-only verified apnhlos backup;
  all four digests match historical inventory. Check ELF segment sizes/layout.
- [x] Confirm mainline split-loader naming and stage byte-identical MDT as the
  requested .mbn with unchanged .bNN data. No re-signing, bypass or payload edits.
- [x] Fetch exact a630 SQE/GMU from linux-firmware pinned release20260221/commit;
  record hashes/license provenance, with no guessed a618-to-a630 substitution.
- [ ] Verify loader acceptance/DRM/render behavior on actual mainline hardware.

Private firmware stage remains on SSD. No tablet firmware/partition write in this
preparation. See docs/build-records/input-graphics/gpu-firmware-preparation.json.

### Touch protocol helper/schema milestone

- [x] Implement explicit board-compatible80-byte report, preserve generic56-byte
  report handling, consume whole128-byte stack including corrupt-frame tails.
- [x] Six production-helper tests pass, including every single-bit corruption,
  all-zero input, size/null and diagnostic-tail cases; six thermistor tests still pass.
- [x] Binding meta validation and full schema generation clean; patch source
  reverse-check passes. Compile static bounded ARM64 evdev observer.
- [x] Full GCC14.2/W=1 kernel build and compiled-board validation passed.
- [ ] Actual fixed-kernel idle/press/move/release and GPU dependency checks.

This commits tested source, not a hardware pass. Tablet remains in recovery.

### Touch kernel offline validation milestone

- [x] Full kernel build passed with matching native GCC14.2.0/W=1 flags.
- [x] Kernel config and Module.symvers byte-identical to the temperature-tested baseline.
- [x] New binding meta/full schema-generation checks and compiled board/overlay
  schema validation passed with zero schema diagnostics; identity/memory checks
  and existing negative DT regressions passed.
- [x] Both six-test helper suites passed against actual patched build source.
- [ ] Prepare fresh observed-recovery BOOT-only candidate, then hardware input trial.

The generic pre-existing W=1 compiler/DTC warnings are recorded separately from
zero schema diagnostics. No new image flashed yet; ADB recovery reconnect is
needed for final current observation. See touch-offline-validation.json.

### Touch BOOT-only candidate preparation milestone

- [x] Restore recovery ADB after cable reconnect; capture fresh relocation
  observation tied to the new current temperature-tested BOOT readback.
- [x] Package corrected touch kernel/DTB with the unchanged RAM root; preserve
  observed footer/header/trust fields and top-level vbmeta. No firmware in initramfs.
- [x] Verify exact BOOT size/hash and prove unchanged retained DTBO overlay payload.
- [ ] Attended normal BOOT-only flash and actual event/graphics checks.

Candidate and rollback images remain private on SSD. Public evidence:
`docs/build-records/input-graphics/touch-candidate-validation.json`. No flash yet.

### First extended-report hardware trial: FAILED input admission

BOOT-only flash exited0; corrected80-byte compatible and all five native hashes
verified with82 RO nodes/RAM-only mounts. However the ten-second idle observer
received no frames and the boot log contained64 invalid80-byte report rejections.
No operator finger trial or GPU firmware load was started. The source mismatch
was real, but extending the frame did NOT by itself resolve the runtime fault.
The detached180-second recovery worker was observed and Lineage USB returned;
post-return root ADB/hash verification awaits owner enable/reconnect.

Keep touch and desktop unchecked. Next diagnostic must capture bounded raw frame
contents and compare the actual SPI transport with the pinned vendor driver;
do not suppress rejection or accept a guessed format as a pass. See
`docs/build-records/input-graphics/touch-first-hardware-trial.json`.

### Further touch diagnostic build milestone (not a hardware fix)

- [x] Compare actual vendor SPI buffer organization; add separate aligned RX
  buffer and at most three bounded invalid-stack dumps without accepting bad data.
- [x] Incremental GCC/W=1 build passes; config/Module.symvers unchanged; six
  production integrity tests still pass. DTB unchanged from full validation.
- [x] Build read-only static GPIO line-ownership query helper for panel diagnosis.
- [ ] Verify post-return recovery hashes, package/flashing diagnostic and inspect
  actual raw packets. Await recovery ADB enable/reconnect; desktop remains paused.

Source clue0x33a0=56*0xEC suggests the vendor's ESD notification pattern; raw data
must confirm it before controller/panel recovery changes. Offline build record:
`docs/build-records/input-graphics/touch-diagnostic-offline.json`.

### Owner-requested pause/shutdown

Development stopped at owner request. First touch candidate remains installed;
input admission FAILED and no desktop was started. Diagnostic0002 is compiled,
not packaged/flashed. All source/evidence through0db46a5 is pushed. Recovery ADB
is unauthorized; manual Power off requested. Host project services are stopped,
with workspace detach/external-drive ejection being completed. Preserve all
artifacts and verify actual tablet/mount state on the next owner-requested resume.

Pause cleanup complete: owner confirmed tablet powered off; Docker Desktop, ADB
and Ollama services stopped. Sparsebundle detached and physical external drive
ejected successfully. All artifacts preserved; input fix still unvalidated and
next diagnostic only built. Post-return hashes await next authorized session.

## T3 Code handoff and standing authorization update

- [x] Replace conflicting handoff snapshots with one current installed/built/tested state.
- [x] Set Google primary, bounded OpenCode workers and focused Codex reviews in shared instructions.
- [x] Record standing authority for continued tablet development and necessary OS/userdata replacement.
- [x] Add Google instruction entry point, step-by-step T3 workflow and reusable prompts.
- [x] Refresh README/plan/architecture/steps links; mark local-model instructions historical.
- [x] Preserve failed touch evidence, pending post-return hashes and unflashed diagnostic status.

These are project instructions, not an automatic change to T3 provider selection.
No model/provider configuration, private artifacts or tablet partitions changed
in this documentation milestone. Hardware continuation is authorized when needed
resources are connected; the actual next steps remain unchecked above.

Provider record for this documentation milestone: Codex performed the owner's
explicit handoff-edit request. Google/OpenCode were not invoked; the changes
establish their roles for the next explicitly selected T3 threads. No automatic
provider routing or account configuration change is claimed.

## Anthropic Claude provider added

- [x] Add Claude to shared roles, current handoff, plan/architecture and T3 prompts.
- [x] Add CLAUDE.md as a pointer to the shared project instructions.
- [x] Keep Google as the sole primary/hardware owner; avoid redundant provider reviews.

Documentation-only change performed by Codex at the owner's request. Claude was
not invoked or configured by this change; select its connected provider in T3.
Installed images, hardware state and unresolved diagnostic work are unchanged.

## Shared skill and context-efficiency milestone

- [x] Review/pin Superpowers debugging and verification entrypoints and MIT license.
- [x] Install compact project adaptations plus a focused context/handoff skill.
- [x] Keep canonical bodies in .agents/skills and Claude aliases pointing to them.
- [x] Update shared read order/prompts for task-specific context and on-demand loading.
- [x] Record source/license/hash provenance and deferred candidates; no full plugin,
  hooks, background services, global config, hardware or provider session changes.

Skill effectiveness and billed-token savings remain unmeasured; do not invent
percentages. Skill schemas, word budgets, aliases, links and pinned source/license
hashes passed offline checks; live provider catalog discovery was not exercised.
This setup is a Codex documentation/skill task, not work attributed to other models.


## T3 routing setup — 2026-12-24

- [x] Inspect installed T3 v0.1.17, live model catalog and authenticated providers.
- [x] Add Omarchy to T3; save Gemini Neon/medium as its project default.
- [x] Save Claude Sonnet 5.6/medium as the native local-server fallback; record its
  environment-wide scope and private pre-change backup.
- [x] Add an on-demand quota/status helper and routing policy; no daemon or proxy.
- [x] Verify seven routing tests and the installed native fallback resolver offline.
- [x] Run a bounded real default Google thread and native OpenCode-free delegation;
  independently verify completed child metadata/model and actual result 42.
- [x] Document one-prompt startup, provider ownership and active-turn limitations.

Codex implemented this setup. Google and OpenCode participated only in the stated
smoke test; Claude was authenticated/catalog-checked and its native fallback path
was checked with offline fixtures, not by exhausting live quota. No new separate
Codex review session, tablet trial, Docker build or SSD operation was performed.
See docs/evidence/t3-routing-setup-2026-12-24.md. Token savings remain unmeasured.

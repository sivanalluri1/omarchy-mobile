# Shelved project — 2026-12-08

The owner requested that development stop, all work be documented, and local
project data be removed. GitHub is the retained source/documentation archive:
https://github.com/sivanalluri1/omarchy-mobile

## Final state

This is a native Linux RAM-root prototype for **SM-P613 / gta4xlveu**, the
Qualcomm 2022 Tab S6 Lite Wi-Fi. It is not an installable finished Omarchy ROM.
The Exynos gta4xlwifi installation instructions are not a flashing recipe for
this device. The running Android baseline was unofficial LineageOS 23.2 dated
2026-08-20, with bootloader P613XXS8CYE1 and unlocked boot verification.

The last hardware session ended on 2026-11-19. Network, desktop, audio, Power,
radio and temporary WLAN SSH services were stopped; audio routes restored and
Arch unmounted. The tablet acknowledged shutdown, then SSH went offline. It was
not restored to Android at that shutdown. The native experimental BOOT may
therefore still be installed. No tablet flashing or connection is part of this
December cleanup. Its present physical state has not been inspected.

## Proven results and limits

- Native kernel 4.14.357-openela-perf-g21b136df1533, BusyBox PID 1, RAM-only
  userspace; no Android userdata mounting by the experiment.
- Adreno 618 acceleration through KGSL/Turnip/Zink and separate SDE DRM;
  accelerated Wayland/Hyprland, mobile home, launcher, bar, recents, Foot and OSK.
- Basic finger/S Pen operation and app lifecycle regression passed. Recents use
  static cards to avoid a client-destruction/screencopy race. Pen precision,
  buttons, palm rejection and full orientation coverage were not accepted.
- Wi-Fi authentication/DHCP and HTTPS 200 passed again on revision 13 in test 19.
  Credentials were entered on the tablet; profiles and firmware were in RAM.
- Built-in stereo speakers, desktop volume/mute and microphone signal passed
  prior tests. Post-resume microphone quality and extended audio load remain open.
- Revision 13 packaged Power controls passed; test 18 measured **12.785 seconds
  deep sleep**, RTC alarm disabled, Wi-Fi and pm_async restored. The tested
  supervisor disables Wi-Fi for sleep and serializes PM callbacks. Connected-WLAN
  suspend, long drain tests, secure lock, idle and low-battery policy remain open.
- USB recovery repeatedly stalled. Physical cable reconnection sometimes fixed
  it; this is unresolved. Bounded WLAN Dropbear access was added for OTG tests,
  using existing keys, no passwords/forwarding, exact WLAN-address binding.
- The USB hub, Dell keyboard and USB mouse receiver enumerated in the kernel,
  but desktop interaction failed. The capability-based change in
  native/setup-p613-input.py is an **unvalidated prototype**, saved in 29276ca;
  it was not packaged in revision 13. It still needs attached-device validation,
  desktop restart and a hotplug lifecycle solution for the minimal no-udevd init.
- Bluetooth radio power exists but no HCI controller is registered; the kernel
  lacks HCI UART transport, and BlueZ/audio routing are absent. Pairing/audio is
  blocked by software, despite available Bluetooth headphones. Wired jack testing
  was deferred because no 3.5 mm headphones were available.
- Sensor names were readable (LSM6DSO, VEML3328), but zero raw readings do not
  establish functionality. Automatic rotation was not implemented.

See acceptance-matrix.md, PROGRESS.md, ARCHITECTURE.md, STEPS.md and the per-area
bring-up documents for the full sequence, patches, safeguards and test evidence.
Historical build-record JSON files describe their own milestone, not necessarily
final status; for example an early candidate validation can say not flashed
while subsequent hardware records document actual BOOT testing.

## Exact final artifacts (identities only; binaries removed)

- Revision 13 root: 717172736 bytes, SHA256
  458e84d38f8adf50e3b15c9bd33de529ccc35f693ce0607df12dc8e22eecc168.
- Revision 12 rollback root: SHA256
  a7caac04f56736b02c0f7672ee748f6349b1805baddde61026b929506b1fbe2c.
- Native BOOT: SHA256
  e6585dfd5a81025f3848e6a2cee20d4b5914a929b0153758365a4c964a74fbc6.
- Kernel source pinned at 21b136df15332dfc3569223a3b5784f778ae8b40.
- Static suspend worker: SHA256
  14c2a68fc80a81ba3ea69739d654f674046d0041f72de01a7e92c7677e63036e.
- Mesa allocation-fd fix library: SHA256
  c0051c7823d64be174f883b823b0314880a183190fce9a760de06e5d7d550a86.

All lock files, patches, Dockerfiles, scripts and sanitized build/test records
remain tracked. Deleting caches means exact archived binaries cannot simply be
copied back; rebuilding and revalidation are required. Package/version manifests
are evidence, not a guarantee every upstream package will remain downloadable.

## Cleanup scope

Remove the Mac checkout and its ignored source trees, local builds, original
private backup copies and research/tool downloads; the old Codex task output/audit
directory and empty visualization directory; matching SM-P613 ROM/recovery
archives/extractions and the Omarchy ISO in Downloads. Remove the SSD project
folder, including its case-sensitive sparsebundle, build outputs, firmware,
partition backups, test logs and SSH keys. No private keys, credentials, raw device
identifiers, proprietary firmware or partition images are published as an archive.

Docker inventory had no containers, nine omarchy-p613 images, two project-named
volumes, and project build cache from November 14–15. Remove those resources and
the downloaded Alpine 3.22 / Debian trixie-slim build bases once unused. Docker
Desktop itself and unrelated tools/OS caches are outside project scope. Do not
remove another device's LineageOS flame download. Do not erase the whole SSD.

## If development is revived

1. Clone the GitHub repository into a fresh directory. Read this document,
   acceptance-matrix.md, architecture, recovery research and current progress.
2. Identify the tablet's actual installed state and battery condition before any
   operation. Original private partition backups and SSH keys are intentionally
   discarded during shelving; generate new keys and obtain matching recovery/ROM
   or stock firmware from verified sources. Read-only audit first.
3. Provision case-sensitive Linux build storage and rebuild the Docker toolchain
   from buildenv. Re-fetch pinned sources with the tracked scripts/lock files.
   Rebuild kernel/initramfs, GPU and userspace artifacts; verify hashes and
   understand any dependency/version differences. Revision 13 used offline reuse
   of revision-12 packages; that package cache is no longer retained locally.
4. Re-establish BOOT-only recovery and a reviewed rollback plan. Never blindly
   flash obsolete images, other partitions, or Exynos instructions. Do not relock
   the bootloader. Exact partition backups cannot be recovered from GitHub.
5. Resume the unvalidated USB input check first, then the open acceptance matrix.
   Use bounded services, collect logs before rebooting, and commit only accurate
   pass/fail/blocked results. No tests are scheduled or left running by shelving.

## Later source audit

On 2026-12-18 the owner authorized a source-only audit and updated plan. Small repository/patch snapshots were recreated; builds and hardware work remain paused. No deleted binaries, private backups, keys or old Docker resources were recovered. Read [mainline-port-audit.md](mainline-port-audit.md) and [PLAN.md](../PLAN.md) before any revival.

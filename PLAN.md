# SM-P613 plan: evaluate a modern-kernel Omamobile port

Updated 2026-12-18. Scope currently authorized: **source audit, comparison and planning only**. No builds, image generation, Docker environment recreation, device access, reboots or flashing. Historical revision-13 development remains shelved. This plan supersedes the old default of completing all peripherals on kernel 4.14; that sequence and its results remain in PROGRESS.md and STEPS.md.

Target: SM-P613 / gta4xlveu, Qualcomm SM7125. Retain LineageOS as the behavior/recovery reference. Evaluate the exact-model gta4xlve mainline series, then integrate current Omamobile with a small device package rather than recreate the shared desktop/service platform.

## Gate 0 — source audit and comparison (completed)

- [x] Recover tracked source/documentation only from our archived GitHub repository.
- [x] Pin candidate port at `ac40ad2236515ed363f589ae9ffce851e01a2290` and record stable base commits, config/patch hashes and provenance.
- [x] Inspect patch groups, final changed source, configs and boot/DTBO tools against our recorded hardware results.
- [x] Verify sequential applicability of all 25 patches on each advertised stable base using changed-file source snapshots; no compilation.
- [x] Compare candidate gauge arithmetic and charger access with our pinned Samsung/Lineage driver.
- [x] Record limitations and concrete blockers in [the audit](docs/mainline-port-audit.md).

Result: promising modern-kernel candidate, **not build/flash-ready**. Applicability does not mean the complete kernel compiles or the tablet works.

## Gate 1 — close the design and reproduction gaps (not started)

- [ ] **Charger:** resolve the 16-bit regmap versus vendor byte-access discrepancy; define I/O error handling, float voltage, temperature cutoffs, source/current limits, watchdog and safe shutdown. Validate inherited settings against the tablet. Treat fuel-gauge reporting as separate from charger control.
- [ ] **Boot packager:** specify explicit kernel/DTB/initramfs/cmdline inputs, component bounds, template/header provenance, permitted partitions, partition sizing and AVB/footer validation. Do not reuse the candidate's opaque tail copying or either old packager unchanged.
- [ ] **Board audit:** review all inherited Samsung phone nodes, regulators, GPIOs, reserved-memory/ramoops regions, Type-C/role policy, panel variant, touchscreen and pen path. Schedule schema/include checks for the build phase; source inspection alone cannot validate them.
- [ ] **Firmware/services:** list exact requested filenames, source partitions, extraction/conversion requirements, hashes and redistribution boundaries for ADSP/CDSP/MPSS, GPU, WLAN, Bluetooth and audio topology. Record module/PD/RMTFS startup order and preserve calibration/NV isolation.
- [ ] **Missing reproducer:** define/include the amplifier workaround or proper fix and versioned UCM integration; specify Bluetooth's private address provisioning and `ibs_host_sleep` policy instead of relying on undocumented local state.
- [ ] **Single-slot recovery:** design the button-accessible return path, backup/readback requirements and write allowlist. Candidate documentation changes BOOT and DTBO; our old BOOT-only approval/runbook does not cover it. No automatic A/B fallback is available.
- [ ] **Upstream integration:** pin current Omamobile source and review its Samsung descriptor, storage guard, no-USB fallback and package boundaries. Proposed device package: `omamobile-device-gta4xlveu`, with upstream-agreed codename mapping to the kernel's `gta4xlve`.
- [ ] Complete a build/hardware review packet with explicit unresolved items. Do not mark services, firmware extraction or recovery implemented merely because they are described.

Exit criterion: the reproducibility and charging blockers are resolved or an explicit bounded diagnostic configuration is reviewed; packaging/storage/recovery contracts are concrete. This gate can produce documents and source review without hardware work. The owner has not yet authorized proceeding beyond this audit/plan task.

## Gate 2 — offline build and image validation (requires future authorization)

- [ ] Re-establish case-sensitive build storage and disposable toolchains only when asked. Do not restore the deleted 78 GiB cache simply to continue planning.
- [ ] Reproduce the maintainer-reported 7.3.3 source baseline first, subject to current-version/support review. Keep the 6.18.62 series separate and explicitly untested on hardware; do not silently combine series or choose LTS solely because its patches apply.
- [ ] Configure and build kernel, DTBs and modules; run binding/DT/schema and warning checks, and verify required driver/module/firmware dependencies.
- [ ] Build a minimal system with a conventional service manager, udev, pinned-key recovery access and a storage guard. Choose RAM/initramfs versus microSD root from the reviewed boot contract; neither is assumed to work already.
- [ ] Validate generated BOOT/DTBO structurally and against the exact complete memory map, header/AVB contract, root-selection and rollback design. No real partition writes in this gate.
- [ ] Test packager rejection of wrong/truncated templates, unexpected sections, oversized images and stale authentication metadata using fixtures once implementation exists.

Exit criterion: reviewed artifacts, complete manifests, reproducible build results and a separate attended hardware plan. A successful build is not permission to flash.

## Gate 3 — attended minimal hardware proof (requires future authorization)

- [ ] Inspect the actual tablet state read-only; the old native BOOT may still be installed. Obtain fresh verified private recovery/identity/calibration backups and matching restoration files; old private copies/keys were deleted during shelving.
- [ ] Validate physical recovery and allowed-write plan before touching BOOT/DTBO. Do not relock or change bootloader, partition table, vbmeta, calibration or modem partitions.
- [ ] Boot the reviewed minimal candidate; prove recovery access independently of Hyprland/Foot. Capture early logs before escalating to the desktop.
- [ ] Prove root/service-manager startup, module/firmware loading, display and input enumeration. Verify the partition guard and no unintended internal filesystem mounting.
- [ ] Qualify charging/thermal behavior under the reviewed bounded protocol before unattended operation. Do not use a correct-looking percentage as proof.
- [ ] Establish dependable USB reconnect and an explicit, bounded key-only WLAN fallback. Listener/service lifetime must be visible so a timeout is not mistaken for a new hardware failure.

Exit criterion: repeatable cold boots and recovery, correct storage boundaries and safe power behavior. Keep internal userdata intact during initial proof where the chosen root strategy permits it.

## Gate 4 — current Omamobile desktop and device package

- [ ] Use current upstream Arch/Omamobile components and normal service management. Start with standard mainline DRM/Freedreno/Turnip; carry no old KGSL bridge, libudev prefix or Qt bootstrap unless a new test demonstrates the need.
- [ ] Implement only device-specific firmware, input, audio, battery and power integration. Respect per-device writable-state and private firmware provisioning boundaries.
- [ ] Repeat non-root graphics/readback/animation, touch, launcher/recents/keyboard, Wi-Fi reconnect, audio, lock and service restart tests.
- [ ] Revisit the former recents and allocation-fd regressions using current versions before carrying old fixes forward.
- [ ] Record support using upstream's evidence-based testing/works distinctions; prepare a notes-first upstream contribution, without claiming a supported installer.

## Gate 5 — daily-use acceptance, in priority order

1. **Recovery and power:** repeated USB detach/reconnect, cold boots, thermal/charging safeguards, low-battery action and safe shutdown.
2. **Suspend and drain:** measure real suspended time, wake sources and unplugged drain; distinguish s2idle/deep state and real consumption. Test Bluetooth off/on and Wi-Fi retained/off separately. Do not assume the old `pm_async=0` workaround applies.
3. **Tablet input:** finger edge accuracy, S Pen discovery/pressure/hover/buttons/palm rejection and orientation. Pen support is a major open kernel/device integration task here.
4. **Audio/Bluetooth:** both speakers at conservative levels, mute/volume, microphone quality, headset pairing/playback/reconnect, and all routes after resume. Headphone jack remains deferred until hardware is available.
5. **USB host:** implement/qualify Type-C/SM5714 role control before testing keyboard/mouse hotplug. Fixing udev classification alone cannot enable the current peripheral-only DTS.
6. **Sensors and stability:** accelerometer/light/auto-rotation, extended app/memory load and overnight/repeated sleep tests.
7. **Later features:** cameras, hardware media acceleration and Android-app compatibility only after the core tablet is reliable. No cellular telephony requirement for the Wi-Fi SM-P613.

## Gate 6 — persistent installation, updates and upstream support

- [ ] Choose a persistent root strategy only after measured acceptance. Review any userdata formatting separately.
- [ ] Implement Samsung-specific guarded install/update/readback and rollback; do not use Pixel slot-B tooling unchanged.
- [ ] Package the reviewed kernel/module/firmware/device contracts with upgrade-safe config and service ordering.
- [ ] Publish accurate hardware evidence and contribute the device port. Define minimum daily-driver criteria and remaining limitations before recommending installation to others.

## Resource policy

This audit recreated only small source/documentation checkouts plus ignored changed-file snapshots, with no Docker resources or kernel/rootfs builds. A cloud server is not a requirement for this stage. Select build hardware/storage after Gate 1; no new hardware or server spending is justified by source review alone. Preserve source/metadata in Git, private device material outside Git, and commit/push completed documentary milestones.

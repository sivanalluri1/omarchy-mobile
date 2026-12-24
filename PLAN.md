# SM-P613 plan: evaluate a modern-kernel Omamobile port

Current continuation uses T3 Code: Google/Antigravity is primary, OpenCode takes
small offline tasks, Claude takes scoped implementation/analysis or independent
review, and Codex reviews consequential milestones. Read AGENTS.md,
HANDOFF.md and docs/T3-CODE-WORKFLOW.md first. The owner authorizes continued tablet
development, including necessary old OS/userdata replacement; the earlier pause
and source-only restriction are superseded. Preserve unique device material,
normal boot trust and recovery. The latest installed touch candidate failed input;
next diagnostic0002 is built but not packaged/flashed. SSD artifacts remain under
/Volumes/Siva/Development; verify mounts/live mode before continuing.

Target: SM-P613 / gta4xlveu, Qualcomm SM7125. Retain LineageOS as the behavior/recovery reference. Evaluate the exact-model gta4xlve mainline series, then integrate current Omamobile with a small device package rather than recreate the shared desktop/service platform.

## Gate 0 — source audit and comparison (completed)

- [x] Recover tracked source/documentation only from our archived GitHub repository.
- [x] Pin candidate port at `ac40ad2236515ed363f589ae9ffce851e01a2290` and record stable base commits, config/patch hashes and provenance.
- [x] Inspect patch groups, final changed source, configs and boot/DTBO tools against our recorded hardware results.
- [x] Verify sequential applicability of all 25 patches on each advertised stable base using changed-file source snapshots; no compilation.
- [x] Compare candidate gauge arithmetic and charger access with our pinned Samsung/Lineage driver.
- [x] Record limitations and concrete blockers in [the audit](docs/mainline-port-audit.md).

Historical Gate 0 result: promising source candidate, not then build/flash-ready. Subsequent build and actual-device evidence is recorded in Gates 2–3; applicability alone was never a hardware pass.

## Gate 1 — bounded diagnostic source/design packet (completed within source-only scope)

- [x] **Charger:** correct byte-width access and error handling in local patches, remove charge-control writes/inherited phone policy and adopt telemetry-only diagnostics. This does not inhibit firmware-configured charging or implement managed charging.
- [x] **Boot contract:** specify explicit new initramfs/cmdline/DTB, fresh template provenance, header/component/AVB checks, storage boundaries and independent recovery. Deliver read-only preflight inspector and rejection tests; defer generator implementation to Gate 2.
- [x] **Board source review:** inventory inherited regulator/GPIO/panel/Hall/codec/role/memory assumptions and list compiled-DT/hardware checks still required.
- [x] **Firmware/services:** document requested paths, source/conversion/hash requirements, GPU GMU mismatch, PD/RMTFS/module order and private provisioning. Unknown output hashes remain explicit; no install payload delivered.
- [x] **Missing reproducer policy:** document missing amp/UCM source and Bluetooth address/IBS requirements. Leave diagnostic audio/Bluetooth off rather than invent working service scripts.
- [x] **Single-slot recovery design:** define fresh backup/readback, exact future write allowlist and no automatic fallback. No hardware actions performed.
- [x] **Upstream integration review:** pin Omamobile at 73b1ab7018082dfc0bc8adde093ff7330c97225f and supply a design-only ram-only descriptor with empty write lists and Pixel no-USB panic disabled.
- [x] Deliver [Gate 1 review packet](docs/gate1-review.md), code and verification records; preserve all runtime limitations.

The bounded-diagnostic alternative was selected. **Managed charging, firmware-consuming services and amplifier recovery remain unresolved runtime requirements**, excluded from the initial service set. Read [the charging/service limits](docs/mainline-firmware-services.md). Gate 1 changes subsequently compiled; generators and exact-policy packaging were implemented in Gate 2. This source/design checklist itself is not a hardware pass.

## Gate 2 — diagnostic software/package preparation completed; see Gate 3 hardware evidence

- [x] Establish new isolated case-sensitive SSD build storage and disposable ARM64 toolchain. Old deleted private data has not been recovered.
- [x] Reproduce the maintainer-reported 7.3.3 source baseline first, subject to current-version/support review. Keep the 6.18.62 series separate and explicitly untested on hardware; do not silently combine series or choose LTS solely because its patches apply.
- [x] Build kernel, DTB and 749 modules; run compile, overlay merge, memory-map, ABI, warning and dependency checks.
- [x] Clear all 22 DT-schema diagnostic headings with reviewed DTS/binding follow-up; pass binding metadata, full-board schema, identity/range checks and nine negative fixtures. Local binding additions are not upstream acceptance; inherited DTC warnings remain.
- [ ] Qualify runtime firmware dependencies. Own-device and pinned upstream GPU files are now staged privately; runtime acceptance remains open.
- [x] Build RAM diagnostic initramfs and separate Arch/systemd/udev ext4 root with matching modules; pass offline filesystem/package/service checks.
- [x] Connect a compact RAM-only root to systemd PID1; pass ARM64 VM boot, udev, read-only storage, shutdown and forbidden-disk-root checks. This is not a Samsung hardware pass or the full desktop.
- [x] Provision private recovery keys and prove pinned OpenSSH/Dropbear authentication and wrong-key rejection in an isolated fixture.
- [x] Prove the bounded diagnostic boot chain on Samsung hardware; component/service and repeated-boot qualification remain Gate 3 work.
- [x] Build exact-size real-template BOOT/DTBO candidates, verify structure/roundtrip/overlay map/footer integrity and preserve actual NONE footer policy/rollback fields. Leave separately signed top-level vbmeta untouched; no cryptographic-authentication claim. Observed relocated nominal addresses are preserved; actual candidate physical placement remains a hardware check.
- [x] Implement AOSP-based unsigned intermediate assembly with exact hash/header/root/DT checks and independent unpack roundtrip; pass 16 fixture tests. Subsequent exact-policy packaging and actual-device tests are recorded below.
- [x] Implement policy-matched local partition finalization with pinned AOSP tools and real readback provenance; pass 8 policy/table tests. Reject signing-required profiles without their trusted key, rather than downgrading. Current development partition footers are NONE, so checks establish integrity, not authentication.

Current disposition: offline preparation passed and bounded native boots were
subsequently observed on the actual tablet. Firmware/desktop qualification is
still incomplete. Artifact labels such as NOT_HARDWARE_ADMITTED describe their
offline provenance, not a new signed-chain trust claim. Read the latest per-image
hardware evidence in HANDOFF.md; do not treat every generated candidate as tested.

Exit criterion: reproducible reviewed artifacts, manifests and a bounded trial
plan. Existing owner authorization permits necessary normal hardware tests once
technical checks pass; it does not turn a successful build into a hardware pass.

## Gate 3 — first mainline boot/USB/storage proof passed; power qualification pending

- [x] Detect actual Download Mode and obtain a fresh PIT without reboot or flash.
- [x] Inspect root Lineage Recovery; acquire fresh device/host/device-verified readbacks of all 70 physical non-userdata/non-super partitions, including BOOT/DTBO/RECOVERY/vbmeta, firmware and identity/calibration. Old private copies were not recovered; these are new captures.
- [x] Validate physical recovery and exact BOOT+DTBO write scope; normal Samsung tool upload succeeded. No bootloader/vbmeta/calibration/partition-table change. Return to unchanged root Lineage Recovery verified after tablet-only cable reconnect.
- [x] Boot Linux 7.3.3 on actual SM-P613. Prove pinned-key USB SSH independent of UI; save kernel/service/storage/power logs and verify all five critical post-write/post-recovery hashes.
- [x] Prove systemd PID1 and active udev/recovery/guard; all 82 nonvolatile block nodes RO and no internal filesystem mounts.
- [ ] Qualify firmware/module loading, display and input. These are not established by the minimal RAM diagnostic.
- [x] Resolve gauge/battery sensor mismatch: corrected BOOT passed20 exact ADC-lookup comparisons, native/post-recovery hashes and intact recovery return. See docs/temperature-investigation.md.
- [ ] Qualify managed charging and thermal behavior separately; correct temperature measurement alone does not establish it. Keep firmware/graphics/input experiments bounded and attended.
- [ ] Investigate mainline Himax checksum messages and provision verified firmware before claiming touch support; old4.14 prototype results do not transfer.
- [ ] Establish dependable USB reconnect and an explicit, bounded key-only WLAN fallback. Listener/service lifetime must be visible so a timeout is not mistaken for a new hardware failure.

Exit criterion: repeatable cold boots/recovery, correct storage boundaries and safe power behavior. Diagnostic trials remain RAM-only/read-only. Necessary future userdata formatting or OS replacement is already authorized; document a deliberate persistent-root boundary and preserve unique device material/recovery.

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

- [ ] Choose a persistent root strategy from hardware evidence. Necessary OS/userdata replacement is owner-authorized; identify the exact storage operation and rollback/verification plan before execution, without repeatedly asking for the same permission.
- [ ] Implement Samsung-specific guarded install/update/readback and rollback; do not use Pixel slot-B tooling unchanged.
- [ ] Package the reviewed kernel/module/firmware/device contracts with upgrade-safe config and service ordering.
- [ ] Publish accurate hardware evidence and contribute the device port. Define minimum daily-driver criteria and remaining limitations before recommending installation to others.

## Resource and model policy

Use the Apple M4/16GiB Mac, existing native ARM64 Docker build volumes and SSD
workspace. Reuse verified artifacts/source state; do not accidentally switch the
GCC14.2/ARCH=arm64/W=1 baseline or start concurrent shared-output builds. No local
model is required or should be reinstalled. A cloud build server is not a current
prerequisite. Do not remove unrelated Docker volumes/files or recreate missing
external mounts on the internal disk.

Google owns implementation and hardware sessions, OpenCode small offline tasks,
Claude scoped implementation/analysis or independent review, and Codex
consequential reviews. Use explicitly selected providers, short scoped
threads, sanitized context and actual usage records. Commit/push successful
milestones and factual blockers. The current handoff supersedes historical pause
and source-only statements; historical hardware results remain historical.

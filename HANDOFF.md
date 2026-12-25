# Current handoff — T3 Code continuation

## Owner goal, authorization and provider roles

Goal: boot a usable native Arch Linux ARM / Omamobile (Omarchy mobile) environment
on the dedicated SM-P613 / gta4xlveu. Owner permits necessary replacement of the
previous OS and userdata erasure; the old pause is superseded. Continue builds
and tablet development when devices are available, without repeatedly asking for
already granted permission. Preserve unique device material, normal boot trust
and a recovery path. Full working rules are in [AGENTS.md](AGENTS.md).

The local T3 Omarchy project now defaults to Google/Antigravity Gemini Neon
(medium). Claude Sonnet is configured as the local server's native new-thread
quota fallback. AGENTS.md and config/t3-routing.json define quota-aware bounded
delegation: OpenCode free for small offline work, Claude for offline fallback,
Codex for consequential independent reviews. No local model is required.
See [automatic routing and limitations](docs/T3-AUTOMATIC-ROUTING.md).
Start a NEW default thread and enter the task; existing threads keep their model.
Native fallback does not migrate an already failed/running turn. A Claude fallback
primary remains offline; Google exclusively owns hardware/shared builds.

## Shared on-demand skills

Project skills: systematic-debugging, verification-before-completion and
compact-milestone, indexed in .agents/SKILLS.md. Two are compact MIT-attributed
Superpowers adaptations; one is project-authored. Source pins/license are in
.agents/skills.lock.json and the vendor archive. Claude aliases share the same
bodies. That skill installation added no hooks, proxy or memory daemon and did
not change global provider configuration.
Use current task sections/selected evidence; do not preload all skills or long
history into each worker. See docs/WORKSPACE-SKILLS.md. The earlier skill
installation was performed by Codex without other provider
sessions. The later routing setup ran a bounded Google-to-OpenCode smoke test;
see the routing evidence. Neither setup resumed tablet development.

## Authoritative hardware snapshot

This section supersedes earlier pause/milestone narratives in the history.
Last session ended with owner-confirmed tablet poweroff; Docker, ADB and Ollama
were stopped, APFS workspace detached and external drive safely ejected. At that
hardware pause only Macintosh HD was mounted. This routing setup did not inspect
the current tablet or SSD state; determine it on resume rather than assume
recovery or Download Mode.

| Item | Last verified state |
| --- | --- |
| Installed BOOT | `3db7fe82…` (kernel #8: ufw matches and the qrtr patch, plus the persistent-root step); image in private/gate4-kernel8/candidate |
| Native boot/storage | Booted 7.3.3-gta4xlve #5, systemd/udev/recovery active, pinned USB SSH, 82 nonvolatile nodes RO, RAM-only mounts |
| Temperature | Earlier thermistor correction passed 20 exact ADC/lookup comparisons; managed charging remains unqualified |
| Touch | PASSED on mainline 7.3.3 (`8e67440d…`): 10s idle clean (0 events, 0 invalid reports); 70s gesture trial passed (`downs=16 ups=16 moves=774 frames=559 max_active=2 longest_active_frames=238 remaining=0 dropped=0 out_of_bounds=0`, 622 clean `spi6.0` IRQs, 0 invalid reports) |
| Graphics | Display + Adreno 618 GPU + Hyprland PASSED on mainline 7.3.3 (`8e67440d…`): `panel-himax-hx83102` bound, `OpenGL ES 3.2 Mesa 26.3.2-arch1.1`, `Vendor: freedreno`, `Renderer: FD618`, `5000000.gpu` `active` with `1592` hardware `gpu-irq`s, 0 auth rejections, non-root `Hyprland 0.57.2` live on `DSI-1 1200x2000@60Hz` (RAM-only Arch rootfs, zero KGSL/Zink bridges) |
| Recovery deadline | Detached recovery deadline verified across all trials; 5 critical partition hashes match (`boot` `8e67440d…`, `dtbo` `12146918…`, `recovery` `26aacf89…`, `vbmeta` `4f79fd04…`, `vbmeta_system` `55ed5925…`) |
| Remoteprocs / Audio / Wi-Fi | 2026-12-24 RAM trial: MPSS/CDSP/ADSP running; both speaker amps probe cleanly and the owner heard both sides; `wlan0` up with own board file, joined the owner's 5 GHz network with its own MAC, DHCP and verified HTTPS at about 14 MB/s. The modem stalled on first start once in three boots and was restarted by the kernel. Not yet: headset, microphones. [Record](docs/build-records/input-graphics/gate4-speaker-wifi-trial.json) |
| Next milestone | Gate 5 daily use: Bluetooth audio passes ([record](docs/build-records/input-graphics/gate5-bluetooth-trial.json)), clock without network, headset jack, rear camera, suspend, long sessions. S Pen passes ([record](docs/build-records/input-graphics/gate5-s-pen-trial.json)); its node is added by a module because kernel #9 with a new device tree (`ae432ab9…`) gave a black screen, cause not known: do not flash it again. The next kernel should take patches/mainline/dma/7.3.3/0001. Front camera passes ([record](docs/build-records/input-graphics/gate5-front-camera-trial.json)), also through modules; rear camera (S5K4HA) next. Paused 2026-12-24. First on resume: the USB network link to the Mac still drops (again with keepalive 0.2.11, a few minutes after a restart; the tablet kept answering on Wi-Fi and only a replug has helped so far). The headset jack waits for wired earphones. Built-in microphone and Bluetooth sound pass ([record](docs/build-records/input-graphics/gate5-microphone-trial.json)) |
| Desktop | Omamobile shell PASSED from RAM on 7.3.3 #6: home screen, touch, apps, gestures, keyboard, Wi-Fi and sound confirmed ([record](docs/build-records/input-graphics/gate4-omamobile-shell-ram-trial.json)) |
| Persistent install | Omamobile starts from `userdata` (sda31, ext4 `omamobile-root`) without a computer command; only sda and sda31 are writable. Android data was erased with owner approval. Owner confirmed screen, touch, Wi-Fi, PIN change, sound (16-bit samples only) and a cold start without the cable. The USB link is kept awake by a small packet every few seconds; without it the Mac suspends it for good. [Record](docs/build-records/input-graphics/gate4-persistent-root-first-boot.json), [design](docs/gate4-device-package.md) |

Installed persistent-root BOOT, kernel #8 (100663296 bytes):
`3db7fe82b4d96b04ea2b4cb31271230babc012416df716797a5e4d7f334c3ca1`.

Previous persistent-root BOOT, kernel #7 (private/gate4-persistent/candidate, immediate rollback):
`0f3130f8a7ef7012b958c7d1a8d2e62f84c4dca2c6b42a1867dde79f8f4d2dc6`.

Previous Gate 4 RAM-only BOOT, kernel #6 (private/gate4-boot/candidate):
`da4116e8c26fcbeda32fbb90f8f0f97ebcb57b22fe38cb03148fb05506ab83ce`.

Previous MDSS-reset + panel-GPIO8 + diagnostic 0002 BOOT (100663296 bytes):
`8e67440d5325b37d4c61ac34abccf102006429cd963d0ef1b2b67320aceaf9e9`.

Previous panel-GPIO8 BOOT (100663296 bytes):
`15001a169bf26d220fba809648bd648db8a42653c0606c755edd4dc4d12cb254`.

Previous diagnostic 0002 BOOT (100663296 bytes):
`97f5bad0e2c3473b1a512522d93363f7f86cd01aa1676cca4fb045ecf65ef300`.

Previous first-trial BOOT (100663296 bytes, failed input):
`bc5523b647096bc12d35f131b23acfe20e1fa25271d98d26b7012e24e92ec010`.

Temperature-tested BOOT preserved for rollback:
`8024cf44169999f0465d7c776d31d44a19a4a9c03e291c03b1d5d298e8f0120b`.

The four non-BOOT critical hashes previously matched the pre-touch inventory.
The pending post-return check must expect the installed bc5523… BOOT, not call
its intentional difference from the 8024… backup a failed flash. No userdata,
super or touch-controller firmware was written in the last input trial.

Evidence: [temperature pass](docs/build-records/temperature/hardware-validation.json),
[first touch failure](docs/build-records/input-graphics/touch-first-hardware-trial.json),
[offline touch build](docs/build-records/input-graphics/touch-offline-validation.json).

## Completed earlier task (history): diagnostic 0002

Superseded by the Next milestone row above.

1. Inspect mounted storage and tablet mode. Attach/mount the SSD workspace and
   start Docker only as needed. Restore normal recovery ADB through owner enable/
   cable action if necessary; do not work around authorization.
2. Verify model/root recovery and read BOOT, DTBO, recovery, vbmeta and
   vbmeta_system. Compare with the expected current map described above; capture
   fresh current readbacks and relocation evidence for the next template.
3. Verify the offline diagnostic artifacts, source patch application and config/
   module-ABI checks. Package diagnostic 0002 as a new BOOT-only candidate with
   the unchanged RAM root and retained, matched DTBO; preserve footer/header policy.
   Get a focused Codex review of the concrete candidate/test plan; commit and push.
4. Use normal Samsung Download Mode/PIT/BOOT-only upload and verify actual readback.
   Collect the bounded raw invalid-report dumps and GPIO consumer metadata in RAM.
   Keep integrity rejection enabled. Monitor temperature and use the bounded
   recovery route. Verify critical hashes after return.
5. Use actual raw data to resolve touch/controller/panel state. Basic panel/DRM
   diagnostics may be needed to resolve a TDDI fault while touch is still broken;
   do not launch a desktop or claim touch success. When frames are valid, perform
   idle, tap, sustained drag, multi-touch and release checks with the read-only probe.
6. Validate the prepared GPU firmware through its normal loader and establish
   DRM/KMS/render behavior. Stop on authentication rejection. Then progress to
   current Omamobile desktop integration and the other PLAN.md hardware gates.

Do not repeatedly flash the known failed first candidate as a supposed fix.
Necessary OS/userdata replacement is authorized, but erasing userdata is not an
evidence-based remedy for the present touch/report problem.

## Diagnostic source and open hypotheses

Pinned Samsung source: 21b136df15332dfc3569223a3b5784f778ae8b40. Recovery identifies
HX83102E, max 10 points, 80-byte reports (56 + 24 SEC_PALM_FUNC metadata), with
IC/bundled firmware version 0A0853 matching. The first mainline patch added an
explicit board-compatible 80-byte profile and whole-stack reads. It compiled and
passed helpers/schema, but the actual trial still rejected the data.

Patch 0002 adds a separate RX scratch allocation matching vendor SPI organization
and at most three rejected raw 128-byte dumps. No invalid frame is accepted.
Its incremental GCC/W=1 build and six integrity tests pass; config/Module.symvers
and DTB remain unchanged. Image.gz SHA256 (NOT a final BOOT digest):
`8191b4c5a5c8aaac6b1ea79c7322316b0930118811be6db51cb4ac451f42c343`.

0x33a0 equals 56 * 0xEC. Samsung recognizes all-0xEC ESD/controller notifications,
but actual raw capture must confirm this hypothesis. Do not change the checksum
algorithm, accept an ESD notification as input, or claim the RX-buffer change fixed
hardware before testing. The runtime FDT has both inherited reset-gpios (active
low) and board enable-gpios (active high) referring to TLMM GPIO8. A panel probe
is deferred; actual ownership/causality is unresolved. Do not guess a GPIO level.

Sources: patches/mainline/input/7.3.3/0001* and 0002*,
native/mainline-touch-probe.c, native/mainline-recovery-deadline.c,
native/mainline-gpio-line-info.c. The GPIO tool queries ownership metadata only.
[Diagnostic build record](docs/build-records/input-graphics/touch-diagnostic-offline.json)
and [bounded trial procedure](docs/mainline-input-test-plan.md).

## Workspace and artifacts

| Resource | Location / status |
| --- | --- |
| Git checkout | /Users/siva/Development/Omarchy, origin/main |
| SSD sparsebundle | /Volumes/Siva/Development/OmarchyGate2/OmarchyGate2.sparsebundle |
| Mounted workspace | /Volumes/OmarchyGate2; verify presence before use |
| Native Docker volumes | omarchy-p613-gate2-kernel-work and omarchy-p613-gate2-rootfs-work |
| Kernel volume layout | /work/src and /work/out when volume mounted at /work |
| Build flags | Native ARM64 GCC 14.2.0, ARCH=arm64 W=1; one build at a time |
| Diagnostic export | build/input-diagnostic/kernel-export/Image.gz under mounted workspace |
| DTB/validation | build/input-diagnostic/device-tree, unchanged from input-fix validation |
| Diagnostic build log | logs/input-diagnostic-build.log |
| Patched build source | Docker source includes input patches 0001 AND 0002; reverse-check before applying again |
| SSD baseline source | source/linux-7.3.3 is a different snapshot; do not assume identical patch state |
| Static test tools | build/input-probes-mainline on SSD |
| Private input evidence | private/input-graphics-audit; native-touch-*.log/txt and native-touch-runtime.dtb |
| Current rollback set | private/input-graphics-audit/pre-touch-readbacks (BOOT is temperature baseline) |
| Earlier full backups | private/tablet-current/nondata-readbacks; private device material, never Git |
| Pinned USB SSH | private/recovery-keys/ssh_config and private keys; never disclose contents |

GPU stage: private/input-graphics-audit/gpu-firmware-stage. Six files comprise
pinned a630 SQE/GMU and byte-identical own-device ZAP metadata/segments. Metadata
uses the normal loader-requested .mbn filename; signed bytes are unchanged.
[Manifest](docs/build-records/input-graphics/gpu-firmware-preparation.json) pins
linux-firmware commit 599764611a8ac213c6aa6dad17c941c2f46b53cb and own-device hashes.
File presence is not firmware authentication or GPU hardware qualification.

## Operational lessons

`adb reboot download` from Lineage Recovery enters Samsung Download Mode without
buttons, and the 2026-12-24 flash and boot needed no cable replug.
A plain `adb reboot` from recovery returns to recovery. To boot mainline without
flashing: `adb reboot download`, then `heimdall download-pit` without `--no-reboot`.

USB can retain an old mode identity after transitions. Inspect descriptors/mode;
a tablet-only reconnect at the Mac end has helped. USBDeviceOpen 0xe00002d8 is
kIOReturnNotReady, not a signature refusal. Do not loop writes over a broken USB
session. Read-only PIT with --no-reboot requires --resume for the next Heimdall
operation in that same valid session; a reboot/reconnect invalidates that assumption.
`adb reboot bootloader` previously selected a different USB mode, not Samsung
Download Mode. Ask for the established button sequence only when physically needed.
Never reuse a stale physical disk number for ejection.

## Resume records

Latest shutdown/handoff baseline before this T3 documentation update: a5e51b4.
Other useful milestones: 0a47b54 source audit; 4929977 GPU preparation; fe30570
report/helper code; ea8a7be offline validation; 63f0eee first candidate;
8301ad1 failed hardware admission; 0db46a5 next diagnostic; 955ffe7 pause.
PROGRESS.md retains chronological history; this file describes current truth.

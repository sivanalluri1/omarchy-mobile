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
Native fallback does not migrate an already failed/running turn. These roles are
guidelines: any provider may build, flash and run tablet sessions (owner, 2026-12-24),
with one primary owning hardware and shared builds at a time.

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

This section is the current truth; dated records and PROGRESS.md are history.
The session of 2026-12-24 ended paused. Check the tablet, SSD and Docker state on
resume rather than assume it.

| Item | Last verified state |
| --- | --- |
| Installed BOOT | `3db7fe82…` (kernel #8: ufw matches and the qrtr patch, plus the persistent-root step); image in private/gate4-kernel8/candidate |
| Native boot/storage | Kernel `7.3.3-gta4xlve` #8 starts the installed system from `userdata`. 76 partitions, only `userdata` (and its disk `sda`, whose node is removed) writable; pinned USB SSH. The RAM rescue starts after three unfinished starts |
| Temperature | Earlier thermistor correction passed 20 exact ADC/lookup comparisons; managed charging remains unqualified |
| Touch | PASSED on mainline 7.3.3 (`8e67440d…`): 10s idle clean (0 events, 0 invalid reports); 70s gesture trial passed (`downs=16 ups=16 moves=774 frames=559 max_active=2 longest_active_frames=238 remaining=0 dropped=0 out_of_bounds=0`, 622 clean `spi6.0` IRQs, 0 invalid reports) |
| Graphics | Display + Adreno 618 GPU + Hyprland PASSED on mainline 7.3.3 (`8e67440d…`): `panel-himax-hx83102` bound, `OpenGL ES 3.2 Mesa 26.3.2-arch1.1`, `Vendor: freedreno`, `Renderer: FD618`, `5000000.gpu` `active` with `1592` hardware `gpu-irq`s, 0 auth rejections, non-root `Hyprland 0.57.2` live on `DSI-1 1200x2000@60Hz` (RAM-only Arch rootfs, zero KGSL/Zink bridges) |
| Critical partitions | `dtbo` `12146918…`, `recovery` `26aacf89…`, `vbmeta` `4f79fd04…`, `vbmeta_system` `55ed5925…`; unchanged through the trials. `boot` is the installed kernel #8 |
| Remoteprocs / Audio / Wi-Fi | 2026-12-24 RAM trial: MPSS/CDSP/ADSP running; both speaker amps probe cleanly and the owner heard both sides; `wlan0` up with own board file, joined the owner's 5 GHz network with its own MAC, DHCP and verified HTTPS at about 14 MB/s. The modem stalled on first start once in three boots and was restarted by the kernel. The qrtr patch in kernel #8 stopped that stall. [Record](docs/build-records/input-graphics/gate4-speaker-wifi-trial.json) |
| Next milestone | Gate 5 daily use: Bluetooth audio passes ([record](docs/build-records/input-graphics/gate5-bluetooth-trial.json)), clock without network, headset jack, rear camera, suspend, long sessions. S Pen passes ([record](docs/build-records/input-graphics/gate5-s-pen-trial.json)); its node is added by a module because kernel #9 with a new device tree (`ae432ab9…`) gave a black screen, cause not known: do not flash it again. The next kernel should take patches/mainline/dma/7.3.3/0001. Front camera passes ([record](docs/build-records/input-graphics/gate5-front-camera-trial.json)), also through modules; rear camera (S5K4HA) next. Paused 2026-12-24. First on resume: the USB network link to the Mac still drops (again with keepalive 0.2.11, a few minutes after a restart; the tablet kept answering on Wi-Fi and only a replug has helped so far). The headset jack waits for wired earphones. Built-in microphone and Bluetooth sound pass ([record](docs/build-records/input-graphics/gate5-microphone-trial.json)) |
| Desktop | Omamobile shell PASSED from RAM on 7.3.3 #6: home screen, touch, apps, gestures, keyboard, Wi-Fi and sound confirmed ([record](docs/build-records/input-graphics/gate4-omamobile-shell-ram-trial.json)) |
| Persistent install | Omamobile starts from `userdata` (sda31, ext4 `omamobile-root`) without a computer command; only sda and sda31 are writable. Android data was erased with owner approval. Owner confirmed screen, touch, Wi-Fi, PIN change, sound (16-bit samples only) and a cold start without the cable. The USB link is kept awake by a small packet every few seconds, which helps but is not enough: see Next milestone. [Record](docs/build-records/input-graphics/gate4-persistent-root-first-boot.json), [design](docs/gate4-device-package.md) |

Installed persistent-root BOOT, kernel #8 (100663296 bytes):
`3db7fe82b4d96b04ea2b4cb31271230babc012416df716797a5e4d7f334c3ca1`.

Previous persistent-root BOOT, kernel #7 (private/gate4-persistent/candidate, immediate rollback):
`0f3130f8a7ef7012b958c7d1a8d2e62f84c4dca2c6b42a1867dde79f8f4d2dc6`.

Previous Gate 4 RAM-only BOOT, kernel #6 (private/gate4-boot/candidate):
`da4116e8c26fcbeda32fbb90f8f0f97ebcb57b22fe38cb03148fb05506ab83ce`.

Previous RAM-only BOOT, kernel #6's rollback:
`8e67440d5325b37d4c61ac34abccf102006429cd963d0ef1b2b67320aceaf9e9`.

Do not flash kernel #9 (`ae432ab9…`, black screen). Older candidates and their hashes
are in docs/build-records/input-graphics and docs/build-records/temperature.

The touch and panel faults of 2026-12-21 are solved: the controller was sending its ESD
notification because the inherited panel reset GPIO fought the enable line. See patches
0001 to 0004 in patches/mainline/input/7.3.3.

## Workspace and artifacts

| Resource | Location / status |
| --- | --- |
| Git checkout | /Users/siva/Development/Omarchy, origin/main |
| SSD sparsebundle | /Volumes/Siva/Development/OmarchyGate2/OmarchyGate2.sparsebundle |
| Mounted workspace | /Volumes/OmarchyGate2; verify presence before use |
| Native Docker volumes | omarchy-p613-gate2-kernel-work and omarchy-p613-gate2-rootfs-work |
| Kernel volume layout | /work/src and /work/out when volume mounted at /work |
| Build flags | Native ARM64 GCC 14.2.0, ARCH=arm64 W=1; one build at a time |
| Patched build source | The Docker source already carries patches; reverse-check each before applying again |
| SSD baseline source | source/linux-7.3.3 is a different snapshot; do not assume identical patch state |
| Static test tools | build/input-probes-mainline on SSD |
| Private input evidence | private/input-graphics-audit; native-touch-*.log/txt and native-touch-runtime.dtb |
| Rollback images | private/gate4-persistent/candidate (kernel #7), private/gate4-boot/candidate (kernel #6) |
| Earlier backups | private/tablet-current; private device material, never Git. `nondata-readbacks` (2026-12-21, before the first mainline flash) holds 70 of the 74 partitions other than userdata/super. `nondata-readbacks-20261227` holds all 74, with the second xbl, xbl_config and pad as `<name>-<device>.img`; its boot and dtbo are the installed mainline ones. [Record](docs/build-records/partition-capture-20261227.json) |
| Stock firmware | /Volumes/Siva/Development/OmarchyGate2/stock-P613XXS8CYE1 (region XAC, 6.4 GB; keep it). Tool: tools/samloader-2.2.0 beside it |
| Flashing hold | Omamobile's maintainer asked on 2026-12-25 ([review](https://github.com/omamobile/omamobile/pull/1625#pullrequestreview-6510018250)): no writes to `boot` or `dtbo` until the tablet has a CONTRIBUTING.md §3.1 entry, and no `fastboot flash` test. Applies to every thread and provider |
| Pinned USB SSH | private/recovery-keys/ssh_config; `known_hosts` pins the recovery system, `known_hosts_shell` the installed one. Never disclose the keys |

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
`adb reboot bootloader` leads to the bootloader's own fastboot (`is-userspace: no`,
USB 18d1:d00d), not Samsung Download Mode. Identified 2026-12-24 with `getvar` only;
`fastboot boot` and `fastboot flash` are untested
([record](docs/build-records/bootloader-fastboot.json)). Lineage Recovery has fastbootd too
(Advanced, Enter fastboot). Ask for the established button sequence only when physically needed.
Never reuse a stale physical disk number for ejection.

## Resume records

PROGRESS.md retains chronological history; this file describes current truth.

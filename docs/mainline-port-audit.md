# SM-P613 mainline port: source audit

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Audit: 2026-12-18. Decision: **promising kernel candidate; not ready for our build/flash runbook without the blockers below being resolved.** This audit authorizes no build or hardware work.

## Inputs and verification boundary

- Candidate: [pliskin-industrie/gta4xlve-pmos](https://github.com/pliskin-industrie/gta4xlve-pmos/tree/ac40ad2236515ed363f589ae9ffce851e01a2290), commit `ac40ad2236515ed363f589ae9ffce851e01a2290`.
- Original mainline lineage: mikroffarad/linux `gta4xlve-dev`; branch head observed at `260d20b8d29a7aadf335e96e84b87b56436832da`. This observation does not audit that entire moving branch or establish equivalence with the exported series.
- Our archived baseline: `e0a154ad6b4a4219ed618279b6c2f1cb9dc5c572`, including revision-13 hardware records and the later unvalidated USB-input prototype.
- Vendor reference: Samsung/Lineage kernel `21b136df15332dfc3569223a3b5784f778ae8b40`; fetched only its SM5714 charger, fuel-gauge and MFD access implementation for comparison.
- Stable tags were resolved through the official kernel Git remote: `v7.3.3` → `d50d994bffa3c7c6db2d8bc4c5f0c55e3f46b0cd`; `v6.18.62` → `c3f63d70f236bb7685e6d11d1d9b5b351552e600`.

**Checked:** documentation, all patch subjects/affected paths, resulting changed source files, supplied configs, boot/DTBO tools, cross-series patch identities, and our records. For each stable base, fetched the 17 existing files the series modifies from the pinned GitHub stable mirror. New files were created only by applying the patches to that disposable source snapshot. Each of 25 patches passed `git apply --check` followed by sequential source application, on both bases (50 checks total). This is an applicability check, not proof of compilation, complete include resolution, schema validity, firmware compatibility or runtime support.

**Not performed:** kernel/rootfs builds, olddefconfig, dtc/schema compilation, image generation, execution of candidate boot tools, Docker startup, tablet access, partition writes or flashing. The new working copies are small source-only audit material. The previous binaries, backups and private keys remain deleted.

Machine-readable provenance, all patch/config hashes and sign-off observations: [mainline-port-audit.json](build-records/mainline-port-audit.json). Exact application results and base-file hashes: [mainline-patch-application.json](build-records/mainline-patch-application.json).

## Findings requiring action

### A1 — Charging driver needs correction and qualification before adoption (blocker)

Patch 14 introduces `sm5714-charger.c`; the final code still uses `reg_bits = 8`, **`val_bits = 16`**, little-endian. Our pinned Samsung MFD implementation, `drivers/mfd/sm/sm5714/sm5714_core.c`, uses `i2c_smbus_read_byte_data` / `write_byte_data` for charger-register reads and masked writes. A 16-bit regmap transaction is therefore a material access-width discrepancy. Its exact device effect has not been measured; it must not be dismissed because the gauge displays a percentage.

The inherited common DTS specifies 1300 mA input and charging current, 225 mA topoff and autostop. The driver programs these values and enables charging during probe. It does not show equivalent vendor float-voltage/watchdog/temperature/negotiated-input policy. Its property callback also ignores register-read errors and returns success, potentially reporting invalid status. Generic `CONFIG_THERMAL=y` and TSENS support do not establish battery/charger protection.

Required: resolve register width against the vendor implementation and hardware documentation; propagate I/O errors; identify float-voltage, input-source limits, temperature cutoffs, watchdog and safe shutdown behavior; validate the intended board values rather than inherit phone settings. No unattended charging or daily-driver claim follows from the available source. The gauge patch is separate from charging control.

Evidence: candidate patch 14, patch 13 common DTS, configs; vendor charger functions `chg_set_batreg`, `chg_set_wdt_enable`, and MFD `sm5714_update_reg`.

### A2 — Boot-image helper is not an acceptable general packager (blocker)

`tools/mkboot.py` checks Android magic/header v2/4096-byte pages, gzip kernel magic, DTB magic and the template ID. These are useful structural checks. But it preserves the template ramdisk and command line verbatim, with no root-selection/initramfs inputs, while the install instructions describe selecting an ext4 root and a boot without an initramfs. A normal Lineage template need not already have that boot contract. `CONFIG_INITRAMFS_SOURCE=""` only omits a built-in archive; it does not remove an external Android ramdisk.

It also treats all data following the old DTB as an opaque tail and appends it after differently sized components. It does not parse, regenerate or verify AVB/vbmeta/footer metadata. A footer or descriptor copied from the template can consequently have stale offsets, sizes or hashes. A fully padded 96 MiB template also makes the output size depend on differences between old/new component alignment; the tool only accepts output strictly smaller than its fixed limit. It does not explicitly reject nonzero second-stage/recovery-DTBO sections or provide comprehensive component-bound checks. Assertions can disappear under optimized Python execution.

Required: a reviewed, explicit header/ramdisk/cmdline/DTB/AVB contract, verified fresh template provenance and complete size/readback validation. Reuse the rigor of our old packaging/inspection approach, not its assumption that the old installed DTB can remain unchanged. Do not run either historical packager unchanged for this new kernel.

Evidence: candidate `tools/mkboot.py` versus `docs/install.md`; our `scripts/package-boot-experiment.py` and installed-image records.

### A3 — Different boot and storage changes require a new recovery design (blocker)

The candidate's documented path replaces **BOOT and DTBO**, and can use a persistent root on microSD or userdata. Our proven experiments changed BOOT and retained the installed DTBO, with a RAM root and no userdata mounting. Those results do not validate the new combination. The candidate documents ABL overlay resolution requiring base-tree symbols and a compatible overlay with fixups. Source inspection finds the `reserved_memory` label in patched `sc7180.dtsi`, so the overlay target has a source-level basis; no compiled overlay application or memory-overlap check was performed.

The overlay reserves a fixed 1 MiB ramoops region at `0xb4600000`. Validate it against the complete final memory map and our board before use. Preserve the original DTBO alongside BOOT and all identity/calibration backups in a future hardware session. Our prior private copies were deliberately deleted during shelving. Do not assume a spare A/B slot, working fastboot, or an automatic return to LineageOS.

Required: read-only partition/firmware inventory and fresh verified backups, a button-accessible recovery procedure, exact allowed writes, and an independent control/recovery path. Prefer an isolated RAM/initramfs test first if its boot contract can be reviewed; otherwise evaluate microSD without repartitioning internal storage. Neither external-root option is already proven by this audit.

### A4 — Bluetooth has the missing transport, but reproduction details are incomplete

The config enables HCI UART/serdev/QCA support as modules; patch 22 selects WCN3991 and patch 21 changes controller recovery and LE capability quirks. This directly addresses a missing layer in our 4.14 build. However, `local-bd-address` is an all-zero placeholder that must be provisioned privately per device.

Patch 21 adds `ibs_host_sleep` in hci_qca.c, default **true**. Gate 2 compilation confirms that this object belongs to **hci_uart.ko**, so the module option is `hci_uart.ibs_host_sleep` and the sysfs parameter is `/sys/module/hci_uart/parameters/ibs_host_sleep`. The patch explanation describes disabling controller sleep to avoid a wake failure. No supplied module-options file or runbook setting reproduces that workaround. Disabling it could affect drain and suspend; this is not automatically a power fix. The quirks affect multiple WCN399x variants and need appropriately scoped regression review.

Required: exact firmware filenames/hashes, device-address provisioning, explicit module-option policy, repeated initialization/pairing/audio/reconnect and sleep tests. No pairing or Bluetooth audio was independently tested here.

### A5 — Audio is plausible but not reproducible end to end yet

Patches 16–17 cover MI2S clock/frame setup and both codecs; patch 22 puts TAS2562 amplifiers on the tablet's actual I2C bus, uses the shared reset GPIO and SD1 playback. This aligns with our verified QUIN_MI2S_RX/TAS256X route and stereo testing, although our vendor mixer controls are not drop-in mainline UCM controls.

The maintainer's documented amplifier rebind service/script is missing, and the UCM profile is referenced as already installed rather than version-pinned/provisioned. Patch 16's title mentions quaternary/quinary links, but the actual diff on the stable base adds the quaternary case; the quinary case is already present. Assess final code, not just patch titles.

Required: complete boot-to-audio service ordering, firmware/topology and UCM provenance, controlled low-level stereo testing, microphone route/quality tests and post-resume coverage. Preserve our conservative playback levels and calibration discipline.

### A6 — Mainline loses some of our existing device capability

The final common DTS has `dr_mode = "peripheral"`; the config's dual-role capability does not override that. OTG is a missing Type-C/SM5714 role-control path, not merely our old udev classification issue. Our downstream kernel enumerated the keyboard/mouse/hub; this port explicitly does not support host mode.

The supplied patch series adds the Himax finger touchscreen, not an S Pen driver/node. Wacom touchscreen options are disabled; generic HID_WACOM/I2C-HID options do not establish compatibility with this tablet's proprietary pen path. Our old pen resolution metadata correction and measured pressure response remain useful reference evidence, not transferable mainline acceptance. Sensors/auto-rotation remain unsupported in the candidate's own report.

Patch 22 correctly distinguishes the cover Hall sensor from the pen-attachment Hall sensor, avoiding false lid-close sleeps. Our old init had no logind, so this is a credible future integration risk, not a proven explanation for our previous USB stalls.

### A7 — USB patch is a hypothesis worth testing, not our established stall fix

Patch 23 disables gadget USB2 LPM and sets QUSB2 PHY tuning. The documentation says the patch was not specifically retested on the claimed working kernel. Our stalls included macOS DHCP/interface disappearance and SSH timeouts while the desktop responded. Different host, kernel and transport paths mean there is no demonstrated common cause.

Required: capture host/device role, carrier, addresses/routes, DHCP, endpoint/kernel logs and reconnect behavior before/after the change; test both cold connection and post-suspend recovery. Keep recovery independent of the desktop and do not depend on a manually typed terminal relay.

### A8 — Battery improvements are credible, but reported capacity is partly modeled

Patch 25 uses the same VBAT, sign/magnitude current, x2.5 range and temperature arithmetic visible in our pinned vendor gauge, with standard uV/uA output and serialized SRAM reads. This is more appropriate than our downstream userspace unit normalization. It is not a charging fix.

`CHARGE_FULL` and `ENERGY_FULL` are design values; `CHARGE_NOW`/`ENERGY_NOW` are computed from SOC and those design values, not independently measured learned capacity or coulomb integration. They cannot certify battery health or precise standby drain. The current conversion also omits a vendor non-charging/AUX status clamp; characterize that difference. On SOC-read failure some properties compute from an uninitialized local before returning the error; error handling should return before the calculation. Charger status-read errors compound status reliability concerns.

Required: failure-path corrections, unit/sign/range comparisons, actual charging/discharging observations and sufficiently long drain measurements with stated resolution.

### A9 — Suspend and reproducible userspace are still open

The configs enable system sleep and the Hall correction removes one policy hazard, but the repository contains no measured suspend/resume/drain evidence comparable to our timed deep-sleep runs. Modern systemd compatibility removes an integration obstacle; it does not prove that this board reaches a low-power state. Do not equate a dark screen, s2idle entry and low drain.

There are no pmaports device packages, complete service manifests, pinned userspace/rootfs or full firmware extraction maps. GPU/USB/audio/remoteproc config options include modules, so the module set and firmware staging order must be part of the image design. A Wi-Fi-only product can still require modem-subsystem initialization for WLAN: patch 22 enables MPSS for that reason, consistent with our radio sequencing. The README's dismissal of a modem crash must not become a general rule to ignore remoteproc failures affecting Wi-Fi.

## Patch-by-patch disposition

Numbers refer to `patches/7.3.3/`; the 6.18.62 series has the same numbered subjects. Both apply to their pinned bases; stable patch IDs differ for 3, 4, 11, 13–20 because context/implementation varies. All raw hashes are recorded; do not interchange series by filename.

| Patch | Role | Comparison and disposition |
| --- | --- | --- |
| 01 | A618 speedbin 0x9f | Mainline GPU enablement; verify our actual speedbin/OPPs later, not an overclock authorization. |
| 02 | SC7180 GPU OPP mask/new bin | Pair with 01; inspect frequency/voltage and thermal behavior on SM7125. |
| 03 | A618 ZAP firmware name | Same firmware dependency class as our GPU bring-up; candidate for standard DRM path. |
| 04 | A618 hardware clock gating | New kernel-side setup; old KGSL tests do not qualify it. |
| 05 | CDSP remoteproc | DSP foundation; verify reserved memory and firmware identity. |
| 06 | GPI DMA descriptions | Bus/DMA foundation; needs complete DT/schema checks. |
| 07 | ADSP non-secure declaration | Relevant to our DSP/audio dependencies; board firmware and memory-assignment assumptions need validation. |
| 08 | Sound nodes | Mainline DSP/ASoC graph; not a substitute for userspace routing. |
| 09 | WLED IRQ balancing | General driver fix; our DCS-controlled panel still needs its own display sequence. |
| 10 | CDSP PD mapper entry | Kernel PD integration; do not blindly carry over our old userspace pd-mapper process. |
| 11 | SM7125 PD mapper entry | Same service-discovery problem space as our radio work, different mainline implementation. |
| 12 | tzmem SM7125 blacklist | Mainline shared-memory behavior change; retain rationale and test firmware/SCM paths, not a wholesale security disable. |
| 13 | Samsung phone/common DTS | Necessary base but inherits phone policies; audit every enabled node, especially charger, Type-C, Hall, regulators and memory. |
| 14 | SM5714 charger and gauge | Charging blocker A1; gauge is subsequently substantially corrected by 25. |
| 15 | Initial gta4xlve board | Incomplete alone; final board comes from 22–24 and the overlay contract. |
| 16 | MI2S clock setup | Final quinary case exists on base; quaternary addition is not a complete stereo fix. |
| 17 | MI2S framing/multiple codecs | Relevant to our stereo route; check both codecs and error propagation. |
| 18 | ISL98608 panel bias | Programs fixed vendor-derived +/-5.5 V on enable; sequencing matters, compare actual board before use. |
| 19 | Himax SPI/finger touch | Finger-only candidate; adds framing, chip-specific delays and event-stack draining. No S Pen acceptance. |
| 20 | BOE TV104WUM panel/DCS brightness | Strong match to our recorded 1200x2000 panel; replaces splash/scanout workarounds if verified. |
| 21 | QCA controller fixes/quirks | Plausible Bluetooth advancement; missing explicit IBS policy and power testing (A4). |
| 22 | Tablet hardware corrections | Central board integration: panel, bias, touch, amps, Hall, firmware and MPSS. Private BT address placeholder remains. |
| 23 | USB LPM/PHY | Candidate experiment for link stability; not a demonstrated fix for our macOS stalls. |
| 24 | Battery design node | 7040 mAh and design voltage/energy metadata; not charger limits or battery health measurement. |
| 25 | Gauge scaling, locking, properties | Vendor arithmetic matches in core paths; fix error paths and describe modeled capacity honestly (A8). |

## What to reuse, replace or retain only as evidence

| Our work | Treatment on the candidate |
| --- | --- |
| Kernel 4.14 + BusyBox/manual service supervision | Historical baseline; do not extend as the default target. Modern kernel permits a supported service architecture but still needs full runtime proof. |
| KGSL/SDE split, Zink bridge and fd-leak repair | Retain tests and source reasoning. Start with standard mainline DRM/Freedreno/Turnip; do not inject our old binary/library prefix or assume it is needed. |
| Isolated libudev 257 / Qt forkfd bootstrap | Legacy compatibility workarounds; try current normal userspace first. Retain only if a new reproducible failure justifies them. |
| Finger/S Pen measurements | Use as acceptance targets; keep raw pen capability/metadata lessons, not unconditional EVIOCSABS changes. |
| Radio sequencing, firmware maps, RMTFS read-only shadows | Re-audit for mainline remoteproc/PD/rmtfs APIs. Preserve device calibration/identity isolation; no old binaries or copied NV in Git. |
| ALSA/PipeWire routes | Preserve known physical routing and conservative tests; implement board-appropriate UCM/service integration anew. |
| Static Power worker / pm_async=0 workaround | Preserve measurement method and regression history; do not copy kernel-specific guards or policy to the new kernel. |
| USB input capability prototype | Still unvalidated on old kernel; insufficient for candidate's absent host-mode role control. |
| Omamobile shell snapshot/static recents workaround | Prefer current upstream packages; retest the race and memory behavior before carrying patches forward. |

## Decision and next artifact

Use this port as a **reviewed source candidate**, not a ready image or daily-driver baseline. First close A1–A3 and specify the missing service/firmware contract; then ask the owner to start the separately scoped build phase. Prefer initial reproduction of the maintainer-reported 7.3.3 baseline, since 6.18.62 is only reported built. Keep 6.18.62 as an explicitly untested LTS alternative; choose a maintained version again when builds are authorized, rather than upgrading or downgrading silently.

The next authorized deliverable is a no-device design packet: revised packaging specification, complete firmware/service matrix, charger review, full board-inheritance audit and Samsung single-slot integration design. [PLAN.md](../PLAN.md) gives the gates. Build, hardware validation and upstream support claims stay unchecked.

## Source references

All candidate paths above refer to the pinned source commit, not moving main:

- [README/status](https://github.com/pliskin-industrie/gta4xlve-pmos/blob/ac40ad2236515ed363f589ae9ffce851e01a2290/README.md)
- [7.3.3 patches](https://github.com/pliskin-industrie/gta4xlve-pmos/tree/ac40ad2236515ed363f589ae9ffce851e01a2290/patches/7.3.3)
- [Boot helper](https://github.com/pliskin-industrie/gta4xlve-pmos/blob/ac40ad2236515ed363f589ae9ffce851e01a2290/tools/mkboot.py)
- [Installation contract](https://github.com/pliskin-industrie/gta4xlve-pmos/blob/ac40ad2236515ed363f589ae9ffce851e01a2290/docs/install.md)
- [Missing workarounds and provisioning](https://github.com/pliskin-industrie/gta4xlve-pmos/blob/ac40ad2236515ed363f589ae9ffce851e01a2290/docs/hacks.md)
- [Samsung overlay behavior](https://github.com/pliskin-industrie/gta4xlve-pmos/blob/ac40ad2236515ed363f589ae9ffce851e01a2290/docs/abl-dtbo.md)
- [Our accepted hardware baseline](SHELVED.md), [input](input-bringup.md), [audio](audio-bringup.md), [power](power-bringup.md), [architecture](../ARCHITECTURE.md).

## Gate 1 follow-up

The subsequent [Gate 1 packet](gate1-review.md) adds matched source patches and a bounded diagnostic contract. It corrects byte access/error handling and removes charge programming, rather than claiming complete charging protection. Boot packaging is specified with a read-only preflight; actual generation stays in Gate 2. Original audit findings above remain historical evidence; runtime qualification and missing firmware/audio inputs remain open.

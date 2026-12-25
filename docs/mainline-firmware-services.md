# Gate 1 firmware and service reproduction contract

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Status: documented requirements, **not a provisioned payload or working service
package**. No proprietary files were downloaded/extracted in this gate, and no
firmware/keys/backups deleted during shelving were recovered. Missing runtime
hashes remain unknown. Do not treat historical hashes as the identity of a future
phone/ROM or repackage files simply because their basenames look right.

Sources: candidate port `ac40ad2236515ed363f589ae9ffce851e01a2290`, patched stable
7.3.3 source, our historical graphics/radio/power firmware manifests, and upstream
Omamobile `73b1ab7018082dfc0bc8adde093ff7330c97225f`. Source hashes for the upstream
integration review are in `build-records/gate1-upstream-review.json`.

## Required firmware map

All target paths below are relative to the root filesystem's `/lib/firmware`.
A requested path is not proof that a compatible file is available. A future
private manifest must record every source archive/partition hash, relative source
path, loader-format validation, any transformation and output hash. Missing hashes,
address provisioning or board-selection evidence fail the relevant service's
preflight. No guessing, network fetch at boot, or fallback to another device's NV.

| Consumer | Requested target/family | Source and unresolved reproduction work |
| --- | --- | --- |
| GPU SQE | `qcom/a630_sqe.fw` (loader can fall back to bare filename) | Our historical `/vendor/firmware/a630_sqe.fw` digest is in graphics-firmware.json. Re-extract/verify or use a separately pinned, appropriately licensed linux-firmware file; prove compatibility anew. |
| GPU GMU | `qcom/a630_gmu.bin` (bare-name fallback) | Candidate A618 catalog requests **a630_gmu.bin**, while our old vendor runtime recorded **a618_gmu.bin**. No identity equivalence established. Do not rename the old blob blindly. Obtain the exact compatible file and record provenance/hash. |
| GPU signed ZAP | `qcom/sm7125/gta4xlve/a615_zap.mbn` | Candidate DT overrides catalog path. Old vendor layout had a615_zap.mdt plus .b00/.b01/.b02. Mainline loader requires the documented ELF/MDT representation and matching segments. Inspect and use established format-preserving extraction/reassembly only when authorized; never concatenate without checking ELF program headers or alter signed firmware. |
| ADSP | `qcom/sm7125/gta4xlve/adsp.mbn` and any loader-requested segments | Source candidate: matching own Samsung NON-HLOS/modem firmware; our old adsp.mdt/adsp.bNN digests are historical only. Specify split versus complete ELF layout, verify segment coverage and authentication compatibility. |
| CDSP | `qcom/sm7125/gta4xlve/cdsp.mbn` and segments | Same source/format rules. Old public manifests do not give a complete confirmed mainline payload. Optional CDSP consumers stay off until this is supplied. |
| MPSS | `qcom/sm7125/gta4xlve/modem.mbn` and segments | Wi-Fi-only device still uses this remote subsystem for WLAN in candidate source. Need compatible own-device firmware, remoteproc resource/memory review and RMTFS shadow policy. A crash is not dismissed because the product lacks cellular service. |
| IPA | `qcom/sm7125/gta4xlve/ipa_fws.mbn` and segments | Historical ipa_fws.mdt + b00–b04 exist as metadata, not retained binaries. Confirm the new driver's loader representation and module/service ordering; do not reuse old `/dev/ipa` triggering unchanged. |
| Venus | `qcom/sm7125/gta4xlve/venus.mbn` and segments | Matching own firmware, format/hash validation; video acceleration is optional and unqualified. No camera/media support claim. |
| WLAN | `ath10k/WCN3990/hw1.0/` board/firmware files selected by the pinned ath10k/QMI loader and runtime board IDs | Source candidates: own vendor `wlan/qca_cld/bdwlan.bin{,1,2}`, modem `wlanmdsp.mbn`; old WCNSS ini/regdb are not automatically ath10k equivalents. `board-2.bin` may need a board-id-keyed container; raw bdwlan is not interchangeable. Finish exact request/API/board selection from driver and later request logs; record transformation/version/hash. Regulatory database must use the chosen kernel/cfg80211 distribution's matching signed data. |
| Bluetooth | `qca/crbtfw32.tlv`, `qca/crnv32u.bin` reported by candidate for its WCN3991/ROM version; driver patterns depend on actual version | Own vendor firmware is the source candidate. Confirm reported controller version and file identity; other ROM revisions may request different names. Provision the device's own address privately, validate six nonzero unicast bytes and required byte order. Never publish a tablet address or reuse a placeholder. |
| PD/service discovery | Firmware service `.jsn` metadata if a userspace implementation needs it | Old adspr/adsps/adspua.jsn hashes are recorded. Candidate patches add kernel PD mapper support; choose one provider per domain and verify whether JSN files are still needed. Do not run competing kernel/userspace mappers. |
| Audio topology/UCM | Kernel ASoC/DSP route requirements plus a versioned `Samsung/gta4xlve` UCM profile and card-name mapping | Own vendor mixer/topology data is reference, not a drop-in mainline config. Candidate workaround/profile is not fully supplied. Pin a complete redistributable UCM source/license or an explicitly private extraction manifest. |
| DBMDX voice/wake | Old dbmd8_va_fw.bin / dbmd8_va_asrp_fw.bin | Historical downstream experiment only; no accepted mainline DBMDX node/driver path. Do not autoload these just because they helped old suspend. |
| Touch/pen/sensors | No separate touch firmware request established by this series; no implemented pen/sensor stack | Do not transplant another Samsung tablet's Himax blob. Probe exact chip/firmware needs in the later hardware phase. No S Pen or rotation completion implied. |

`configs/mainline/firmware-requirements.json` is an inventory of these requirements,
not an install manifest. The historical radio/graphics manifests supply useful
source names/hashes, but **assembled .mbn, GMU, ath10k board container and Bluetooth
outputs have no freshly verified hashes yet**. Collection, format conversion and
provisioning remain future work, with no redistribution of proprietary payloads.

## Proposed service graph and admission checks

The initial diagnostic profile starts only init/storage checks, recovery USB/SSH,
logs and passive telemetry. Other services are disabled until their input
requirements pass. The names below describe planned units; no fabricated claim
is made that they are implemented or installed in this gate.

| Stage / service | Inputs, order and failure behavior |
| --- | --- |
| Initramfs storage guard | First, before udev/module autoload/root mounts; inspect internal whole disks + partitions + mapper aliases, empty writable allowlist, verify RO. Any unexpected writable internal device stops bring-up. No formatting/resizing/fallback writes. |
| Recovery USB NCM / SSH | Independent of the desktop and remoteproc. Root key-only server bound to USB address; passwords/forwarding disabled, owner-provisioned keys only. Disable Pixel no-host panic; remain alive with bounded logs. |
| Passive SM5714 telemetry | Corrected byte-read driver only. Report read errors honestly; gauge properties standard units. No register programming, charging service, power_supply setter or generic battery tuning. This does not disable inherited hardware charging. |
| Firmware manifest gate | Before starting firmware-consuming modules/remoteproc: exact file/hash/format/board/address checks. On missing input leave that subsystem off and report which requirement failed; do not continue with another model's blobs. |
| Remoteproc/PD/QRTR | After firmware gate and storage guard; ADSP/CDSP/MPSS/IPA as required by the new APIs. Test kernel PD mapper ownership before enabling old userspace qrtr-ns/pd-mapper. Logs include subsystem state and timeout. |
| RMTFS service | Own verified identity/NV snapshots into private RAM shadow storage, or a reviewed mainline-equivalent policy. Never open writable raw modemst/fsg/fsc partitions. Match remoteproc resource/ownership and helper ABI. No modem/identity files in Git. |
| WLAN / NetworkManager | After MPSS/ath10k and correct board data. D-Bus and NetworkManager before shell. USB unmanaged. Private profiles; no secrets in logs. WLAN SSH is opt-in, bounded, exact-address-bound and visibly expires. |
| Bluetooth / BlueZ | Default **off** in diagnostics. Before enabling: firmware+nonzero own address verified, UART/QCA modules present, explicit IBS policy. First test uses documented default sleep behavior; any keep-awake trial is opt-in with current/drain comparison, not silently enabled globally. |
| Audio / PipeWire / WirePlumber | After ADSP, sound card, codecs and complete UCM. No broad ALSA auto-probing across unqualified DSP nodes. Speakers start muted with conservative approved route/level. No amp gain/boost/calibration changes. |
| Seat/logind/udev / Hyprland / shell | After normal user-session infrastructure and display/input validation. Use current upstream packages; no old libudev/Qt binary injection by default. Key-only recovery must survive closing every app. |
| Power/lock policy | After measured suspend, sources, wake, thermal/battery correctness. Explicitly mask generic automatic lid/sleep actions until Hall polarity/pen attachment is validated; never assume our old pm_async/DBMDX workaround. |
| Unsupported features | Disable Pixel modem bridge/call apps, AoC/GSA services, Pixel fingerprint/GNSS/NFC, A/B boot-success updater, automatic boot writer/root grow, camera/Waydroid and unqualified charger/OTG policies. Wi-Fi MPSS support is not a reason to enable telephony. |

## Missing audio workaround: bounded design, not blind implementation

The maintainer describes `ton-fix.service` rebinding the two amplifier devices and
restarting PulseAudio when the sink is absent, but its script and complete tested
profile are not in the pinned port. We cannot recover that script from a claim.
The current diagnostic profile therefore keeps speaker playback off by default.

A future recovery helper may run **once**, only when the exact card/codecs and
addresses match, with streams stopped/muted and no enabled amplifier session. It
must preserve shared-reset ownership, cap retries, re-enumerate both codecs,
verify the expected sink, and leave playback muted on any failure. Do not restart
PulseAudio on our planned PipeWire stack, blindly poke gain/boost registers, or
loop rebinds. The preferred fix is correct ADSP/AFE and codec probe ordering, then
versioned UCM. This helper is a proposed interface awaiting the actual missing
source or a tested replacement; it is not delivered hardware support.

## Charging protection acceptance still required

Our source patches remove the actively unsafe register-programming path from the
first diagnostic design; they do not create complete charge management. Before
hardware, review bootloader-inherited charging and firmware/charger protections,
input-source negotiation, appropriate float/current/termination limits, sensor
fault response, hot/cold cutoffs, timer/watchdog, disconnect/reconnect and shutdown.
Numeric thresholds from the MediaTek Tab A7 Lite package must **not** be copied
to SM5714/this cell. Generic thermal driver presence is not a battery policy.

Before daily use, implement board-qualified charge control that fails closed on
sensor/source/I/O failure and stops safely when its service exits. A user-space
service alone is insufficient protection if it can hang. Hardware tests must
verify actual current/temperature/voltage/termination, not only `status=Charging`.

## Integration review

Pinned upstream already has a Samsung single-slot pattern: both reviewed Samsung
descriptors use ram-only/empty write lists, while the Tab A7 Lite explicitly sets
`INITRAMFS_USB_RECOVERY=no`. Its device package has system services for charge,
audio and suspend plus user-session hooks. Reuse that separation, not its
MediaTek register policies or Pixel defaults. The reviewed shared init has an
otherwise enabled USB-no-host SysRq panic intended to fall back to Pixel slot A;
our descriptor disables it. Its storage guard remains subject to complete
SM-P613 LUN/whole-disk verification. No stock fallback or guarded installer for
SM-P613 is established by copying this descriptor.

## Fresh recovery sources and first diagnostic boundary

The actual SM-P613's non-userdata/non-super partition sources have now been
captured privately with three-way checksums (70 partitions, ~1.83 GiB). Firmware,
identity and calibration sources are available; individual loader-format/path/hash
matching remains unprovisioned. No proprietary data was put in Git.

The first new-kernel test remains a short attended RAM diagnostic. Source review
confirms that the corrected SM5714 charger probe/property paths do not program
charging registers. The gauge's write is the SRAM read-address selector, followed
by data reads; no battery-model table programming is added. This preserves
inherited charging state rather than establishing qualified charge management.
The preflight Lineage Recovery observation is 22% capacity, 28.4 C and Charging;
raw current/voltage values are retained privately without inferring unverified
vendor-current units or protection thresholds.

Limit the first native diagnostic to roughly three minutes; if USB recovery does
not appear within about a minute, return to the unchanged recovery with physical
buttons. Check telemetry promptly and stop on invalid/error readings or unexpected
power behavior. Do not leave this profile unattended or describe it as validated
charging. Watchdog/cutoff/negotiation/termination and managed-charge protection
remain unqualified; those are explicit follow-up work, not facts established by a
successful short boot. Use the existing recovery for the interim, not a new
unqualified charge-control script or another tablet's limits.

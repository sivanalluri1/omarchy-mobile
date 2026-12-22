# Current handoff

## Owner's current request

Owner resumed tablet development using cloud and local models. Verify the BOOT
flash and complete the thermistor hardware test before desktop integration.
Use the local model only for bounded reviewed analysis; actual-device evidence
and supervising checks decide admission. The prior pause notes below are history.

## Latest verified hardware state

Recovery root ADB worked after tablet cable reconnect. Current BOOT SHA256 matches
pre-fix baseline7cb368b2…, not the thermistor candidate8024cf44…. DTBO, recovery,
vbmeta and vbmeta_system also match the original preflight inventory. Thus BOOT
completeness is now verified for the old image; the corrected kernel is not yet
installed. Five fresh recovery samples: battery299deciC, ADC12837, gauge430deciC.
`adb reboot bootloader` selected a different USB bootloader mode (18d1:d00d), not
Samsung Download Mode. Await owner entering Download Mode manually for the
reviewed BOOT-only update. No tablet partition was written during this preflight.
See docs/build-records/temperature/resume-recovery-verification.json.

Latest installation attempt: tool failed at USB open before starting any session
or BOOT upload. Read-only PIT queries fail likewise. Debug USBDeviceOpen error
0xe00002d8 is kIOReturnNotReady in the installed macOS SDK; not a permission or
signature rejection. No new partition write began. Owner has been asked to
restart Samsung Download Mode and reconnect its cable. Await "ready", then
confirm read-only access first. See resume-usb-blocker.json.

The older unknown/failed-flash notes below describe the state before this check.

## Important tablet state to repair on resume

The temperature fix is compiled, unit/schema checked, committed and pushed.
Recovery proved that battery28.9 C and gauge43.4–43.5 C are different sensor
readings. Ten raw-ADC samples match the actual board's thermistor table exactly.
The patch routes TBAT through PM6150 ADC5 channel0x4f and labels the gauge reading
separately via hwmon; it does not change charging control. Desktop remains paused.

**The new BOOT transfer failed at 54% with USB pipe-stall errors.** The device
stayed in Download Mode and the owner reported no red security/error text. After
cable reconnect, a retry was started, but its final outcome is NOT verified: both
external SSD/APFS workspace and tablet were subsequently disconnected. Never
assume BOOT is complete or advise a normal boot before repair/verification.
No DTBO/recovery/vbmeta/userdata/super write was requested in this temperature test.

On owner-requested hardware resume: reconnect SSD and tablet; inspect the stored
retry log and actual device state; use the verified restoration/candidate files
and normal supported recovery tools to complete/repair BOOT. Do not weaken boot
verification, change vbmeta/rollback/locks or work around a security-policy refusal.
Fresh backups exist on the SSD, including all 70 physical nondata partitions.

SSD workspace: `/Volumes/Siva/Development/OmarchyGate2/OmarchyGate2.sparsebundle`
mounted as `/Volumes/OmarchyGate2` when available. It is currently unmounted.
Private temperature outputs/logs: `/Volumes/OmarchyGate2/private/temperature-audit`.
Candidate: `partition-candidates/boot.img`; restoration: `pre-fix-readbacks/boot.img`.
Inspect `flash.log`, `flash-exit.txt`, `flash-retry.log`, `flash-retry-exit.txt`.
Client/host keys are private under `/Volumes/OmarchyGate2/private/recovery-keys`.
Do not put private images, calibration/identity or keys in Git.

Key commits: e81086d diagnosis; c8ffa0b compiled thermistor correction;
9537e9b BOOT-only candidate validation/preparation. `scripts/collect-p613-temperature-test.sh`
is prepared but has not completed a successful fixed-kernel hardware validation.

## Local model setup boundary

Mac: Apple M4, 10 CPU cores, 16 GiB unified RAM. Internal free space about19 GiB
before model downloads. Docker VM maximum was about7.75 GiB; no containers running.
Ollama0.40.25 and Codex CLI0.154.0 are already installed; Ollama initially had no
models. Codex supports profile files at `~/.codex/<name>.config.toml`, not legacy
nested profile tables. Keep cloud defaults/auth intact. Local work should use a
bounded context, one loaded model and shared Git/docs; no implicit shared chat
history or automatic cloud quota fallback should be claimed.

Local setup completed: use `scripts/codex-local.sh` (isolated
`~/.codex-omarchy-local`), not the cloud-default CLI. Qwen3.5-4B MLX tag
`omarchy-local:4b`, 64K context, local Responses API; independent three-test
smoke check passed. See docs/local-models for reproduction and limits. Desktop
picker integration remains optional/unconfigured. Unload model before builds
with `scripts/unload-local-model.sh`. Cloud default config hash was preserved.

SSD-backed multimodal update: owner reconnected devices for model setup. Hardware
work remains paused; no tablet commands were issued. Preferred launcher now
starts the owned native SSD service at 127.0.0.1:11435, requires /Volumes/Siva,
and uses /Volumes/Siva/Development/OmarchyModels/models. Cloud features off,
one model/request, two-minute idle unload. Text+image Codex and direct image
helper validated; source/usage/evidence in docs/local-models. Internal 4B store
retained as fallback. Stop project service with
`python3 scripts/local-model-server.py stop` before SSD removal. The service was
stopped after tests; launcher starts it again. Desktop integration and 9B remain
optional/unconfigured. The outstanding BOOT verification state above is unchanged.

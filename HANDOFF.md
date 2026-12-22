# Current handoff

## Current owner goal and verified state

Owner resumed tablet development using cloud and local models. BOOT verification
and the ambient thermistor test are now COMPLETE for one actual fixed-kernel boot.
No desktop integration was performed. Tablet is left in Lineage Recovery with
root ADB working after the test. Do not restore the old BOOT merely because older
historical notes describe failed transfers.

Corrected BOOT SHA256:
`8024cf44169999f0465d7c776d31d44a19a4a9c03e291c03b1d5d298e8f0120b`.
BOOT size100663296 bytes. DTBO/recovery/vbmeta/vbmeta_system hashes are unchanged
from the private pre-fix inventory; all five were verified natively and again
in Lineage Recovery. No userdata/super/firmware/calibration write occurred.
Normal boot currently selects the headless mainline diagnostic, not Android.

Twenty native TBAT samples30.2C exactly match each raw ADC value through the
board's23-pair lookup. The independently labelled gauge reads40.3–40.4C.
Recovery TBAT29.9C before/30.1C afterward. Kernel7.3.3-gta4xlve, systemd/udev/
recovery/storage guard active,82 nonvolatile block nodes RO, no internal mounts.
Public evidence: docs/build-records/temperature/hardware-validation.json.
Reproducible host evidence validator: scripts/validate-p613-temperature-log.py.
Four altered evidence cases were rejected. Sensor selection is resolved; safe
managed charging, thermal cutoffs and repeated boots are NOT established.

Collection stderr had a systemctl missing-bus warning during return. Recovery
was independently confirmed via root ADB and critical hashes. A subsequent
forced-reboot SSH command did not connect; do not claim it executed. The native
log has49 Himax checksum messages. Touch/firmware/input and all desktop behavior
remain unqualified on mainline, regardless of old vendor-kernel successes.

## Private workspace and normal recovery

External volume /Volumes/Siva; attached workspace /Volumes/OmarchyGate2 backed by
/Volumes/Siva/Development/OmarchyGate2/OmarchyGate2.sparsebundle.
Private evidence/images: /Volumes/OmarchyGate2/private/temperature-audit.
`latest-native-thermistor.json` identifies the raw log/stderr;
`post-thermistor-recovery-verification.json` records the final readback.
`confirmed-flash-*-result.json` records successful normal BOOT-only upload.
Candidate: partition-candidates/boot.img. Old restoration images and baseline
inventory: pre-fix-readbacks/. Fresh full nondata backups also exist on SSD.
Private pinned SSH config/keys: /Volumes/OmarchyGate2/private/recovery-keys.
Never commit keys, private firmware, raw device identity/calibration or images.

Earlier failed uploads are historical. Current successful sequence: manual fresh
Samsung Download Mode + cable reconnect; read-only PIT matched baseline using
--no-reboot; normal BOOT-only Heimdall flash used --resume and exited0. Mac USB
mode transitions sometimes need a tablet-only cable reconnect. USBDeviceOpen
0xe00002d8 means kIOReturnNotReady, not a security rejection. Do not change boot
trust/rollback/locks/vbmeta or seek a route around a security-policy refusal.
`adb reboot bootloader` selected18d1:d00d rather than Samsung Download Mode in
this session; use the attended Samsung button sequence when Download Mode is needed.

## Next work

Plan Gate3 still needs repeated boots/reconnects, firmware/module qualification,
managed charging/thermal behavior and mainline graphics/input proof. Review the
Himax firmware/checksum condition before claiming touch support. Stage only
provenance-checked private firmware and bounded diagnostic services. Then proceed
toward current Omamobile integration under PLAN.md; do not transfer old4.14 passes.

## Both-model workflow

Mac AppleM4/16GiB. Cloud supervises hardware/architecture/review. Local Qwen3.5-4B
reviewed only the public temperature collector; no hardware tools/private inputs.
Its comments were independently assessed, not treated as measured findings.
Preferred launcher scripts/codex-local.sh uses ~/.codex-omarchy-local and starts
SSD-backed loopback Ollama11435. One model/request,64K context,2-minute idle
unload; Ollama cloud off. Text/tools and a simple image smoke test passed. No9B
installed; desktop model-picker integration unconfigured. Original internal4B
store remains fallback and global cloud defaults/auth are unchanged.
Local model service is STOPPED after review. Unload before heavy builds; stop
scripts/local-model-server.py before SSD ejection. See docs/local-models/README.md.

Key source commits: e81086d diagnosis; c8ffa0b thermistor correction;9537e9b
BOOT-only candidate preparation. Latest progress/evidence commits follow these.

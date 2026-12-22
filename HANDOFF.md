# Current handoff

## Owner pause and shutdown request

Owner said stop now, shut down everything and eject drive. Development is PAUSED.
No more builds, flashing, input/GPU trials or tablet commands until owner resumes.
All source/evidence through0db46a5 was committed/pushed. Latest diagnostic0002 is
built only, NOT packaged/flashed. Installed BOOT remains first failed-input
candidate bc5523b647096bc12d35f131b23acfe20e1fa25271d98d26b7012e24e92ec010.
Temperature measurement was previously validated, but input is still FAILED.

Tablet returned to Lineage Recovery via the180-second native deadline worker.
ADB is unauthorized, so remote shutdown/post-return hash checks could not run.
Owner was asked to select recovery Power off manually. Host cleanup/ejection is
being completed; confirm actual mount/service state when resuming. Source and
all private backups/outputs remain intact. No userdata or touch firmware write.

On resume: attachSSD/mount workspace/start Docker as needed; verify tablet state
and post-return critical hashes first, then package/test diagnostic0002 using
fresh current readbacks. Do not rerun old candidate as a claimed fixed desktop.

Shutdown completion: owner confirmed tablet powered off. Docker Desktop and ADB
server stopped; project Ollama service was already off and native Ollama app/server
were stopped. /Volumes/OmarchyGate2 detached successfully; physical external disk4
(/Volumes/Siva) ejected successfully. It is safe to unplug the external drive.
Post-return recovery hashes remain unchecked because ADB was unauthorized before
manual power off. Do not infer a successful touch fix from shutdown completion.

## Newest offline diagnostic prepared (not packaged/flashed)

Input patch0002 adds separate aligned SPI RX allocation and at most three rejected
raw128-byte stack dumps; no integrity check is disabled. Applied after0001 in the
Docker source; GCC/W=1 Image.gz build succeeded incrementally, config/Module.symvers
unchanged, six integrity tests pass. Export /Volumes/OmarchyGate2/build/input-diagnostic,
source snapshot build/input-diagnostic-source (0001 stage kept unchanged).
Log /Volumes/OmarchyGate2/logs/input-diagnostic-build.log. DTB is unchanged from
fully schema-validated0001. Record touch-diagnostic-offline.json holds Image hash.
Read-only static GPIO metadata helper built under build/input-probes-mainline,
SHA25609a8cd25e302a637c443710517e80ddc51bd059b3cf057a41016f344ebed128e.
No live GPIO request/value/direction API is used by it.

New source clue:0x33a0 ==56*0xEC. Vendor driver recognizes all0xEC ESD events.
Actual raw capture is needed; do not mark this hypothesis proven or treat0xEC as
a valid touch. Native panel GPIO8 is both inherited reset-gpios (active low) and
board enable-gpios (active high); actual GPIO ownership still needs inspection.
Only these two node properties refer to tlmm8 in the captured runtime FDT.

Owner has a pending request to enable recovery ADB and reconnect after the bounded
failed first trial. ADB currently unauthorized. Once ready, verify post-return
critical hashes against bc5523b6… BOOT/current baseline, capture fresh current
readbacks/relocation, package diagnostic0002 BOOT-only, commit/push, then attended
Download Mode. No diagnostic0002 flash has started. All builds/model service idle.

## Latest actual hardware result — touch still FAILS

The candidate bc5523b647096bc12d35f131b23acfe20e1fa25271d98d26b7012e24e92ec010
was successfully flashed BOOT-only through matched read-only PIT/normal Heimdall.
Native SSH verified all five critical hashes, board-specific80-byte profile,
82 RO nodes and RAM-only mounts. BUT no valid idle frames appeared;64 rejected
80-byte reports were logged. No human touch trial or GPU firmware staging followed.
The detached180-second recovery worker was observed, and USB returned to Lineage
Recovery. ADB is currently unauthorized; owner asked to enable ADB and reconnect.
Post-recovery readback is pending. Never mark the report fix or desktop passed.

Raw native state is private/input-graphics-audit/native-touch-*.log/txt, runtime
FDT native-touch-runtime.dtb, GPIO/DRM state native-graphics-baseline.txt. Runtime
panel enable GPIO and inherited reset GPIO both reference tlmm8 (phandle0x3c).
Panel deferred; no DRM nodes. Actual touch and panel issues need further evidence.
Vendor SPI uses separately allocated RX buffer; port receives at scratch+3.
Investigate alignment/transport and add only bounded raw-data diagnostics with
full integrity validation. Do not change checksums or silently allow bad frames.
Current installed BOOT is the failed-input candidate; safe thermal baseline for
rollback remains pre-touch-readbacks/boot.img (8024cf44…). Root diagnostic itself
booted and its temperature stayed29.6–29.7C; charging remains unqualified.

## In-progress mainline input/graphics task

Owner requests graphics/input checks and fixing touch checksum errors using both
models, committing/pushing milestones. Tablet currently in Lineage Recovery; no
new input-fix candidate has yet been flashed. Touch source audit0a47b54 and GPU
firmware preparation4929977 are committed/pushed. Actual recovery HX83102E has
80-byte Samsung reports (56+24 SEC_PALM_FUNC), max10 points, IC/bin firmware0A0853
match; mainline was checking56 bytes. Local model bounded review completed and
was independently assessed; model service stopped before building.

Pending patch/tests are in patches/mainline/input/7.3.3 and tests/test_himax_report.py.
Six production-helper tests passed (legacy/extended/bit corruption/zero/size/tail).
Board-specific compatible selects80 bytes; full128-byte stack consumed per read,
checksum still covers exactly the report. Other generic formats remain56 bytes.
New binding schema meta/full schema-generation checks passed after avoiding
legacy compatibles already covered by trivial-touch.yaml. Full compiled DT validation now PASSED with zero schema diagnostics; config
and Module.symvers unchanged. Runtime fix remains UNPROVEN.

Patched build source is in Docker volume omarchy-p613-gate2-kernel-work at
/work/src, build at /work/out. Current build container omarchy-p613-input-build
uses native GCC14.2.0 with ARCH=arm64 W=1 -j4, matching original toolchain/flags.
Earlier Clang and GCC-without-W=1 attempts were stopped, not counted as passes.
Build log /Volumes/OmarchyGate2/logs/input-fix-build-gcc-w1.log. SSD source
/Volumes/OmarchyGate2/source/linux-7.3.3 remains the baseline for diff generation;
staged files /Volumes/OmarchyGate2/build/input-fix-source. Do not reapply patch
blindly to Docker source (reverse-check first). Full GCC/W=1 build completed successfully; source/header tests and compiled DT
validation passed. Export is /Volumes/OmarchyGate2/build/input-fix.
Static ARM64 read-only evdev probe built at build/input-probes-mainline on SSD;
source native/mainline-touch-probe.c, no actual input trial yet.

Fresh current recovery capture completed under private/input-graphics-audit/
pre-touch-readbacks (complete=true, all five three-way hashes). Recovery ADB
subsequently stopped responding; owner asked to reconnect tablet cable and
re-enable ADB. Cable reconnect restored root ADB. Fresh relocation observation and BOOT-only
packaging now PASSED: private/input-graphics-audit/touch-partition-candidates.
Current temperature-tested BOOT backup is pre-touch-readbacks/boot.img. Existing
DTBO payload matches new candidate overlay and remains unchanged. No flash yet. GPU stage under
private/input-graphics-audit/gpu-firmware-stage contains exact upstream SQE/GMU,
byte-identical own ZAP MDT under requested.mbn filename and original.bNN segments.
Manifest records pinned upstream release/commit and ELF/split-loader checks.
No GPU runtime admission yet. Earlier native log has panel enable-GPIO deferred
probe and GMU dependency pending: collect actual devices_deferred/DRM/GPIO state
in next bounded native test instead of assuming firmware alone fixes graphics.

Candidate SHA256 bc5523b647096bc12d35f131b23acfe20e1fa25271d98d26b7012e24e92ec010.
Latest read-only PIT attempt timed out waiting for a matching device: Mac still
reports old Lineage USB18d1:d001 although owner sees "Downloading". No session or
flash began. Owner asked to unplug tablet at Mac end10seconds/reconnect, keeping
Download screen/SSD. Await "reconnected" then inspect actual USB before query.
A static detached180-second RAM-only recovery deadline helper is built at
build/input-probes-mainline/mainline-recovery-deadline (SHA25679acb2d8a9d075e1655fbd3061cbb874cd89284491bdef96d3da3a7277e37ed9).
Root/invalid argument checks were exercised without arming a timer. It has NOT
been deployed/tested on tablet. Detailed trial plan docs/mainline-input-test-plan.md.

Next: attended Download Mode for reviewed BOOT-only touch candidate; offline
build/config/ABI/schema/packaging milestones are completed and pushed.
Then attended normal Download Mode flash, actual idle/tap/drag/release checks
with bounded RAM observer, firmware/DRM diagnostics and return to recovery.
Keep storage guard, thermal monitoring, trusted recovery and private payload rules.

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
board's23-pair lookup. The independently labelled gauge reads40.2–40.4C.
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

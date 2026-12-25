# Mainline input and graphics qualification

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Touch source audit: actual recovery detects HX83102E and max10 points. Its firmware
matches the bundled version0A0853. The pinned Samsung driver enables SEC_PALM_FUNC,
which appends24 bytes to the base56-byte coordinate report. Recovery logs confirm
80-byte touch information; its ordinary byte-sum check covers all80 bytes and
rejects all-zero data. The port reads/checks56 bytes and drains the remainder only
after that check succeeds, explaining a concrete protocol mismatch to fix/test.
Coordinates/count remain at their original offsets; Samsung major/minor fields
are appended. Do not invent a replacement firmware or accept an invalid frame.

The correction must select this board's extended format explicitly and preserve
other chips' legacy56-byte behavior. Validate report extent, checksum rejection,
stack consumption and press/move/release before desktop integration. Root ADB
recovery/source checks are not a touch-event hardware pass.

Cloud supervision obtained the pinned public vendor files and actual recovery
telemetry. Local Qwen reviewed a bounded public parser excerpt without hardware
access. Its useful layout/stack review was checked against source; suggestions
about polynomial changes/compiler packing were rejected rather than implemented.
Public provenance: docs/build-records/input-graphics/touch-source-audit.json.
Raw recovery logs stay on SSD. No firmware or tablet partition changed in audit.

GPU remains a separate qualification: this port requests a630_sqe.fw,
a630_gmu.bin and board a615_zap.mbn. Historical vendor a618_gmu.bin is not proof
of equivalence to a630_gmu.bin. Own-device signed segments must stay unchanged;
use format-checked established tooling and pinned provenance, with no security
policy workaround. Mainline firmware/module/DRM checks precede desktop claims.

GPU firmware preparation: the own-device apnhlos backup yielded a615_zap metadata
and three segments. All four hashes match our historical inventory. ELF segment
sizes and metadata layout were checked. The mainline MDT loader supports split
payloads and derives .bNN names from the requested basename; the metadata is
copied byte-for-byte to the requested a615_zap.mbn name, with unchanged segments.
No signed contents or trust policy is altered; authentication has not yet been
observed on hardware. a630 SQE/GMU and license were retrieved from linux-firmware
release20260221, pinned commit599764611a8ac213c6aa6dad17c941c2f46b53cb.
The actual a630_gmu.bin is provided; vendor a618_gmu.bin is not substituted.
Payloads remain private on SSD. This is an offline preparation pass, not a GPU
runtime pass. Manifest: docs/build-records/input-graphics/gpu-firmware-preparation.json.

## First actual corrected-frame trial failed

The candidate flashed normally and booted with its board-specific80-byte profile,
all five expected hashes,82 RO nodes and RAM-only mounts. However no valid idle
input frames appeared;64 invalid80-byte reports were rejected. No finger trial,
GPU firmware load or desktop followed. See touch-first-hardware-trial.json.
The report-size mismatch is a confirmed source issue, but correcting it alone
has not fixed the actual controller state.

The old0x33a0 sum equals56*0xec. Samsung's driver treats all0xEC reports as an ESD
state; this is a hypothesis pending raw capture, not a reason to accept the data.
A second offline-built diagnostic uses separately allocated RX scratch (vendor
SPI does this; the port used buffer+3), plus at most three invalid-packet dumps.
Integrity/zero-frame rejection remains intact. The diagnostic image is not yet
packaged/flashed; recovery ADB enable/reconnect is required first. GPIO read-only
line-ownership inspection will help diagnose the deferred panel; no GPIO direction
or value changes are added. Source/tests and DT/ABI evidence remain explicit.

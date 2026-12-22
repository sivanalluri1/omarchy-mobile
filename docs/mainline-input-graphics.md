# Mainline input and graphics qualification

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

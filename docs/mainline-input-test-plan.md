# Bounded actual-device input trial

Use only the reviewed touch candidate bc5523b647096bc12d35f131b23acfe20e1fa25271d98d26b7012e24e92ec010
and its matched unchanged DTBO. Saved rollback is the temperature-tested BOOT in
private/input-graphics-audit/pre-touch-readbacks. No touch-controller flash update
is planned. Normal boot/image trust policy stays unchanged.

1. Fresh Samsung Download Mode, functional read-only PIT query matching baseline,
   then normal Heimdall BOOT-only flash; save tool result. A failed USB open/query
   never authorizes a different write route or a security-policy workaround.
2. Pinned-key USB SSH, correct kernel/board compatible,82 RO nonvolatile nodes,
   RAM-only mounts and all critical digests verified before test tools run.
3. Copy static observer/deadline binaries into /run only; compare SHA256 with host.
   Arm a180-second detached recovery deadline. It uses the standard Linux restart2
   syscall with the existing recovery argument; no disk write/mount or lock change.
   The deadline source is separate from the read-only event observer and is not a
   persistent service. Actual deadline behavior still needs qualification.
4. Observe ten seconds idle without touch: no press/release/motion activity.
   Then allow a70-second interaction window for taps, a continuous drag, two-finger
   motion and complete release. It is a raw input test; no desktop is launched.
5. Check exact axes/counts, stable tracking throughout a drag, balanced presses/
   releases, no retained touches, SYN_DROPPED or out-of-bounds events. Compare kernel
   diagnostics before/after for BOTH old checksum messages and new invalid-report
   rejection messages; disappearance of the old text alone is not a pass.
6. Save battery/ADC telemetry and live DRM, deferred-probe/GPIO state. Only stage
   the six provenance-checked GPU firmware files in RAM under an explicit path.
   Do not treat file presence or bind attempts as accelerated rendering. Stop on
   signed-loader rejection; no alternate trust path is permitted.
7. Retrieve evidence before the deadline; return to unchanged Lineage Recovery,
   read all critical hashes and post-test battery values again. Keep a failed/
   incomplete interaction trial unchecked; user confirmation alone is insufficient.

Independent thermal monitoring stays bounded and attended. This is not charging,
suspend, S Pen or a usable desktop qualification. No old4.14 successes transfer.

# Bounded actual-device input trial

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

Apply this procedure to a freshly verified, explicitly identified diagnostic
candidate and matched retained DTBO. Panel-GPIO8 (15001a16…) bound the panel and
DRM nodes but hit disp_cc_mdss_pclk0_clk_src RCG failure and DSI video-done
timeouts (-110); missing MDSS core reset on splash handoff is the leading
hypothesis. The current MDSS-reset BOOT-only candidate is
8e67440d5325b37d4c61ac34abccf102006429cd963d0ef1b2b67320aceaf9e9 (100,663,296
bytes); retain installed DTBO 12146918… and do not flash generated DTBO 42ef9e16….
Saved thermal-baseline rollback is
private/input-graphics-audit/pre-touch-readbacks (BOOT 8024cf44…).
No touch-controller firmware update is currently justified. Standing development
and necessary OS/userdata replacement authority is recorded in AGENTS.md; these
bounded RAM diagnostics do not require a wipe or a boot-trust policy change.

1. Fresh Samsung Download Mode, functional read-only PIT query matching baseline,
   then normal Heimdall BOOT-only flash; save tool result. A failed USB open/query
   never authorizes a different write route or a security-policy workaround.
2. Pinned-key USB SSH, correct kernel/board compatible,82 RO nonvolatile nodes,
   RAM-only mounts and all critical digests verified before test tools run.
3. Copy static observer/deadline binaries into /run only; compare SHA256 with host.
   Arm a180-second detached recovery deadline. It uses the standard Linux restart2
   syscall with the existing recovery argument; no disk write/mount or lock change.
   The deadline source is separate from the read-only event observer and is not a
   persistent service. Its worker was observed and Lineage USB returned in the
   first trial; post-return recovery hashes were subsequently verified after
   reconnecting recovery ADB, and repeatability remains under test.
4. Observe ten seconds idle without touch: no press/release/motion activity.
   Stop and diagnose rejected reports before asking for gestures. Once reports
   are valid, allow a70-second interaction window for taps, a continuous drag, two-finger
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

Use Google as the hardware-session owner, bounded OpenCode offline workers,
Claude for assigned offline implementation/independent analysis, and focused Codex review per docs/T3-CODE-WORKFLOW.md. Basic panel/DRM diagnostics can
be needed to resolve the touch-controller state; they do not establish a working
GPU or authorize claiming desktop success without actual tests.

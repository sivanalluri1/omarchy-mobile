---
name: verification-before-completion
description: Check evidence before reporting a milestone complete, fixed, passing, or ready for integration, especially after delegated work or hardware trials.
---

# Verification before completion — project edition

Adapted from Superpowers; [MIT license](../../vendor/superpowers/LICENSE).
Use AGENTS.md for authority, provider ownership and commit/push requirements.

- Match each claim to its evidence: source diff, meaningful test result, build
  exit status, artifact digest or actual hardware observation. Inspect a worker's
  diff and results; its success message alone is not verification.
- Verify the changed behavior and relevant regressions. Read the actual outcome,
  exit code and diagnostics. Use checks appropriate to the change; do not add
  mirrored tests or rebuild a kernel for a documentation-only change.
- Evidence must apply to the exact source/artifact being discussed. Reuse a
  recorded passing receipt when its inputs remain unchanged; label it recorded,
  not newly run. Repeat only when inputs changed, evidence is stale/invalid or
  a failure/uncertainty calls for it. Do not rerun expensive checks per sentence.
- Distinguish a kernel Image.gz digest from a final BOOT digest, an offline build
  from a device test, and an attempted trial from a pass. On hardware, verify the
  actual image/state and the required recovery/readback checks. Preserve failed
  or unavailable observations explicitly.
- Report only the established scope and limitations. Do not infer a working
  desktop, safe charging or input from an unrelated successful check.
- Update progress/handoff and commit/push the verified milestone. State any
  uncompleted check and next action. Preserve raw/private evidence outside Git.

A useful receipt is: claim; exact input/commit/digest; command or observation;
exit/result; limits; evidence path. Keep full logs in their proper location and
show the decisive excerpt rather than replaying everything into every agent.

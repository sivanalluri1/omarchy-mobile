---
name: systematic-debugging
description: Diagnose a reproduced bug, failing test, or unexpected device behavior using evidence and a discriminating experiment before another fix.
---

# Systematic debugging — project edition

Adapted from Superpowers; [MIT license](../../vendor/superpowers/LICENSE).
AGENTS.md supplies authorization, ownership and hardware boundaries.

1. State the observed failure, expected behavior, exact source/artifact and test
   environment. Separate established facts from hypotheses. Reuse the saved
   evidence for an unchanged artifact; inspect live state before device writes.
2. Locate the failing boundary. Trace the relevant producer/consumer values and
   compare the pinned working reference. Read the relevant functions and data
   layout, not an entire kernel or unrelated reference tree by default.
3. Choose one hypothesis and the smallest experiment that can distinguish it
   from alternatives. Name the result that would reject it. Prefer a regression
   fixture when feasible; use bounded instrumentation for physical behavior that
   cannot be reproduced offline. A synthetic test is not hardware proof.
4. Change one causal variable when practical. Avoid unrelated refactors, guessed
   firmware substitutions and stacked speculative fixes. Preserve exact raw
   evidence separately from the short report.
5. Check the original failure and relevant regressions. If it persists, record
   that outcome and revise the hypothesis. Repeated failures require reassessing
   evidence, dependencies and architecture, not blindly flashing another image.
   Ask for missing facts/physical actions, not permission already granted.
6. Never make invalid device data acceptable to obtain a pass. A changed error
   message or successful compile does not prove functioning input or graphics.
   Use the verification skill at the completion milestone.

Return a concise record: observation, tested hypothesis, experiment/result,
remaining uncertainty and next discriminating action. Keep tests proportional to
risk; documentation-only edits do not require kernel builds or device trials.

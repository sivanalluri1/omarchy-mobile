---
name: compact-milestone
description: Scope a multi-provider task, reduce repeated context/log reads, or prepare a precise resumable milestone handoff without losing operational evidence.
---

# Compact milestone

Use existing AGENTS.md authority and provider roles. Keep detail where it is
needed, rather than shortening away error codes, units or recovery facts.

1. Define one objective, exact files and acceptance checks. Use one provider by
   default; delegate only a separable task whose benefit warrants another context.
   Give workers a bounded brief, not the entire conversation or project history.
2. The primary reads the relevant HANDOFF.md state/task sections. Offline workers
   use their supplied brief and selected evidence. Open PLAN.md at the relevant
   gate and PROGRESS.md at its current block; avoid the long historical log unless
   it answers a specific question. Read the T3 guide only for setup/routing help.
3. Search filenames/symbols first with rg, then read the relevant code/log ranges.
   Keep original complete evidence in its proper location. Preserve exact error
   values, artifact identity and measured units in excerpts; do not rewrite raw
   evidence to make a hypothesis look correct.
4. Let bounded build/test tools run without repeated model calls. Retrieve status,
   exit result and decisive diagnostics. Inspect more output when a failure needs
   it. Avoid duplicate reviews and repeated verification of unchanged inputs.
5. At a milestone or provider switch, replace stale HANDOFF.md state with actual
   installed versus built artifacts, last observation, pending check, resource/
   service/device state and next concrete action. Link detailed evidence once.
   Record which providers/models actually worked; never invent participation or
   a percentage quota saving. Use T3's measured usage when available.

Brief public updates should communicate outcome/blocker and next action clearly.
A few precise sentences are preferable to broken shorthand, generic summaries,
or compressing away information needed to keep the next hardware step correct.

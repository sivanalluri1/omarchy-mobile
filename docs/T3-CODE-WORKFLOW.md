# Continue SM-P613 development in T3 Code

## 1. Open the existing project and choose the primary provider

Open `/Users/siva/Development/Omarchy` in T3 Code. Use the existing checkout and
`origin/main`; do not initialize a new repository or rebuild the archived4.14
project. Read AGENTS.md and HANDOFF.md first.

Select your Google-connected provider (normally **Antigravity**) for the primary
thread and choose a model your signed-in account actually exposes. OpenCode,
Anthropic Claude and Codex can remain connected. Do not start the work in a Codex thread and expect
these documents to move its requests to Google automatically.

T3 is the interface to the agents. Each request uses the selected provider's
allowance; connecting the same Codex account does not create another allowance.
Check **Usage → Limits** and provider/model selection. OpenCode is an agent, not
the name of its free model; inspect the actual model selected. No local model or
Ollama startup is needed. These instructions change project policy, not your T3
account settings or provider-routing configuration.

## 2. Start a fresh Google primary thread with this prompt

```text
You are the Google/Antigravity primary worker for SM-P613. Read AGENTS.md and
HANDOFF.md's current hardware snapshot and immediate task. Load only the evidence
and plan gate needed for this milestone; do not import the old conversation or
read the entire progress history. Use an applicable shared skill from
.agents/SKILLS.md on demand, not all bodies at startup.

Follow the standing authorization, provider roles and recovery rules in AGENTS.md.
Use OpenCode/Claude only for separable scoped tasks and Codex for consequential
reviews. Select providers explicitly and record actual work; avoid duplicate
reviews or silently making Codex primary.

Inspect live resources and begin with the pending post-return critical-hash check.
The installed touch candidate failed; diagnostic0002 is built but not packaged/
flashed. Continue one bounded, evidence-backed milestone at a time. Do not claim
input/graphics or desktop success from an offline build. Ask only for missing
information or required physical actions, not scope already authorized.

Update HANDOFF.md/PROGRESS.md, commit and push verified milestones. Keep exact
artifact state, failures, remaining checks and next action clear.
```

## 3. Prepare the tablet and SSD when the primary needs them

1. Attach `/Volumes/Siva` and the tablet using its USB data cable. Prefer existing
   Lineage Recovery with **Advanced → Enable ADB** for the next verification.
   Do not deliberately boot an unqualified desktop or erase data just to start.
2. Let the primary inspect current mode/authorization and mounts. It can start
   Docker and mount the existing sparsebundle when needed. It must not create a
   missing external-volume directory on the internal disk or assume old disk IDs.
3. The next check compares current BOOT with the installed bc5523… candidate and
   the other four critical digests with saved baseline data. Fresh current backup/
   relocation evidence is needed for the new diagnostic template.
4. Necessary OS/userdata replacement is already authorized. The present touch
   fault needs evidence, not an automatic wipe. A later persistent-root operation
   must identify the correct partition/layout and preserve a recovery route.
5. Enter Download Mode only when the primary has prepared the concrete candidate
   and asks for that physical step. Do not choose lock/unlock/erase menu actions.
   Keep the external drive connected throughout builds and hardware captures.

Physical mode changes, touch gestures and a recovery ADB prompt still need you.
They are operational steps, not repeated requests to authorize development.
If devices are absent, the primary should complete independent offline work and
report the precise missing resource rather than claim a hardware pass.

## 4. Give OpenCode small tasks with explicit boundaries

Use T3's supported delegation with the **OpenCode** provider explicitly selected,
or open a separate OpenCode thread/worktree and paste this template. Give it only
sanitized source/text; never the private key directory or firmware binary contents.
One primary still owns shared build outputs and all tablet commands.

```text
You are an OpenCode worker on a bounded OFFLINE task for SM-P613.
Read AGENTS.md; use this assigned brief and selected evidence. Load a relevant
HANDOFF.md section only if needed, and an applicable shared skill on demand.

Task: [one concrete parser, focused test, documentation or utility change].
Files you may edit: [explicit paths in this worker's separate worktree].
Inputs: [public source or sanitized text fixtures supplied by the primary].
Acceptance: [exact expected behavior and relevant check commands].

Do not run ADB, Heimdall, tablet SSH, flashing, formats, GPIO writes, shared
kernel builds or services. Do not inspect private keys/proprietary payloads.
Do not change checksum rules, driver behavior or unrelated files for this task.
Run the relevant checks. Return a concise summary, changed files, test results,
limitations and the diff/commit reference for primary review. Do not push an
unintegrated branch to main or mark hardware tests passed.
```

A useful next small task is a parser for the diagnostic's bounded `HIMAX_DIAG128`
hex lines, using synthetic fixtures to flag incomplete captures, report exact
byte counts and identify uniform0xEC data. Preserve actual captured bytes; do not
invent missing packets or infer functioning touch from a successful parser test.
The primary must inspect/integrate the diff and verify the checks.

## 5. Use Anthropic Claude for scoped implementation or independent review

Select the **Claude** provider explicitly in T3, using the model available to your
connected Anthropic account. Google remains primary; Claude is not automatically
started by adding its name to these files. Use this role when it adds a useful
second implementation/analysis perspective, not as a compulsory duplicate review.

```text
You are the Anthropic Claude worker/reviewer for this SM-P613 milestone.
Read AGENTS.md/CLAUDE.md and only the relevant handoff/evidence sections.
Use the shared skill index when needed; do not preload every body.

Assigned role: [offline implementation / source analysis / independent review].
Task and allowed files: [one objective and explicit paths].
Evidence: [specific public source, diff, manifests or sanitized log fixtures].
Acceptance checks: [exact expected behavior and relevant commands].

Use a separate worktree for edits. For review-only assignments, do not edit.
Do not run ADB, Heimdall, tablet SSH, flashing, formats or shared kernel builds.
Do not inspect private keys/proprietary binary contents or weaken integrity checks.
Return the diff/commit reference, validation results, evidence-backed findings
and unresolved questions to the Google primary. Do not claim a hardware pass.
```

The primary verifies and integrates implementation results. Choose a focused
Claude or Codex review as the task needs; do not automatically send every change
to both and consume two allowances for identical work.

## 6. Use Codex for focused milestone reviews

Open a **Codex** review thread with the specific diff/commit range, sanitized
artifact manifests and concrete trial plan. A reviewer does not need this entire
conversation. Review significant kernel/DT changes and candidate/test evidence;
routine documentation edits do not need another expensive review loop.

```text
You are the Codex reviewer for this SM-P613 milestone. Read AGENTS.md and the
relevant HANDOFF.md/evidence sections. Review only:
[commit range / diff, public manifests, exact test plan].

Check the claimed root cause against source/evidence, buffer/frame bounds,
unchanged legacy behavior, config/module ABI, DT/schema/memory/identity checks,
artifact provenance, exact write scope, recovery and hardware acceptance criteria.
Distinguish offline tests, attempted hardware trials and observed passes.
Do not edit files, run builds/hardware commands, or read private keys/firmware.

Return blockers with file/line or evidence references, required checks and
remaining uncertainty. If no blocker is found, say what the evidence establishes
and its limits. This technical review does not grant additional hardware scope;
owner authorization is already recorded in AGENTS.md.
```

Google resolves findings and verifies the resulting milestone. Do not repeatedly
ask Codex to approve unchanged facts or every individual tool command.

## 7. Run one bounded milestone at a time

The immediate sequence is:

- Recovery/critical-hash verification and fresh current backups.
- Diagnostic0002 source/artifact verification and BOOT-only packaging/review.
- Normal supported upload, actual image/RO/RAM-root verification, bounded raw
  packet and GPIO-consumer capture, thermal monitoring and recovery return.
- Evidence-based controller/panel correction; idle/tap/drag/multi-touch/release
  trial only when reports are valid. Count all invalid-report messages, not just
  the old checksum text. A built diagnostic is not a fix.
- Normal GPU firmware-loader acceptance, panel/DRM/KMS/render checks; then current
  Omamobile desktop integration and remaining hardware/power/storage gates.

Use the existing GCC14.2/ARM64/W=1 baseline and one build at a time. Match patch
state in the Docker volume; do not blindly reapply patches or assume the SSD
baseline snapshot equals the patched Docker source. Let a build run as a tool;
retrieve short status/error excerpts instead of replaying full logs through every
model. No local inference competes for the Mac's16GiB RAM.

After a successful milestone the primary updates PROGRESS.md, replaces stale
HANDOFF.md state, commits task files and pushes. After a failure it records the
failure and next experiment without checking off unsupported hardware behavior.
Use the role/task record below; provider participation must reflect actual work.

```text
Milestone:
Primary provider/model and work performed:
Worker provider/model, task and output (or “not used”):
Reviewer provider/model, scope and findings (or “not required”):
Files/commits:
Validation commands/results:
Actual hardware observations and limits:
Installed image versus built candidates:
Next action / current tablet, services and mounts:
```

## 8. Resume, switch providers or stop

For a fresh thread, paste this compact resume prompt:

```text
Read AGENTS.md and the latest HANDOFF.md state/task sections, then only the
relevant current progress/evidence. Load shared skills on demand from .agents/SKILLS.md. Summarize the installed image, last actual test, pending check and
next action in a few lines. Inspect live devices/resources before acting, then
continue the next authorized milestone. Follow the Google/OpenCode/Claude/Codex roles;
no local model is required. Do not transfer historical4.14 passes to mainline.
```

At a provider limit, save the handoff and actual role/usage information. Use an
explicitly selected alternative provider if appropriate; do not silently make
Codex the primary for the rest of the project. Switching UI/provider does not
reset the same account's quota or automatically share complete chat history.

For shutdown:

```text
Stop development now. Save the exact installed/built/tested state, commit and
push the handoff. Shut down the tablet through authorized access or ask me for
the necessary recovery Power off action. Stop project services/builds, detach
the workspace and safely eject the verified external drive. Preserve artifacts.
```

References: [T3 provider overview](https://t3.codes/docs/faq),
[Google/Antigravity](https://t3.codes/docs/providers-antigravity),
[OpenCode](https://t3.codes/docs/providers-opencode),
[usage and limits](https://t3.codes/docs/usage),
[portable handoffs](https://t3.codes/docs/portable-handoffs).

Shared skills: [index](../.agents/SKILLS.md) and
[selection, discovery and usage notes](WORKSPACE-SKILLS.md). Their project scope
adds no hooks, proxy, daemon or automatic four-provider invocation.

# Project instructions for T3 Code agents

## Goal and standing authorization

Boot a usable native Arch Linux ARM / Omamobile (Omarchy mobile) environment on
Samsung Galaxy Tab S6 Lite 2022 Wi-Fi, SM-P613 / gta4xlveu. This is a dedicated
development tablet. The owner has backed up personal data and explicitly permits
replacing its previous OS and erasing/reformatting userdata when technically
needed for this goal. The earlier development pause is superseded.

Proceed with necessary source work, builds, recovery preparation, normal supported
flashing and bounded hardware trials when the required devices are available.
Do not repeatedly request permission for this existing scope. Request only missing
information, credentials entered by the owner, or physical actions such as cable,
Download Mode, touch and Power-button tests. Device availability is not evidence
of its current mode: inspect it before acting. Hardware work is allowed, not a
requirement to flash during every documentation or offline task.

Erasure permission is not an instruction to wipe everything. Identify the exact
device/partitions, purpose and recovery path before a necessary write or format.
Preserve unique calibration/identity data, private keys, firmware provenance and
restoration artifacts. Keep bootloader/recovery/trust/rollback policy intact;
use established tools and stop on authentication or security-policy rejection.
Never change verification policy or try another route around a refusal. Use the
smallest write scope that solves the current problem; unnecessary wipes do not
help diagnose touch or display faults.

## Read order and current truth

1. The primary reads HANDOFF.md's authoritative snapshot and immediate task;
   load its artifact/workspace details when that operation needs them.
2. A bounded offline worker uses its supplied task brief and selected evidence.
   Read a relevant HANDOFF.md section if context is missing, not the whole history.
3. Open PLAN.md at the relevant gate and PROGRESS.md at the current-status block.
   Read docs/T3-CODE-WORKFLOW.md for initial setup/provider routing, not every task.
4. Shared skills are indexed in .agents/SKILLS.md. Load only an applicable SKILL.md
   on demand; do not preload the vendor archive or every skill body. Native paths
   and licenses are documented in docs/WORKSPACE-SKILLS.md.

Keep these instructions as the shared authority rather than copying them into
all worker prompts. Read additional architecture/history only for a concrete need.

The old 4.14/BusyBox/KGSL desktop prototype is historical. Its touch/S Pen,
graphics/audio and suspend passes do not transfer to mainline 7.3.3. A successful
compile/schema/VM check, an agent statement, and a hardware pass are different
things. Preserve failed and incomplete trials as such.

## Provider responsibilities

Owner clarification, 2026-12-24: the roles below are guidelines. Any provider may
do any work, including builds, flashing and tablet sessions, depending on usage
limits. Where text below or in CLAUDE.md reserves work for Google, this wins. The
technical rules stand: one primary owns hardware and shared builds at a time.

- Google through the connected Antigravity provider is the primary worker in T3:
  owns planning, investigation, implementation, builds, integration and hardware
  sessions. Use the actual model exposed by the connected account; record it.
- OpenCode's selected free model handles small bounded offline tasks: synthetic
  log parsers, focused tests, documentation and utilities with explicit files and
  acceptance checks. It does not run tablet commands, flash, format, control the
  shared kernel build, or inspect private keys/proprietary payload contents.
- Anthropic Claude takes scoped offline implementation, deeper source analysis,
  test work or an explicitly requested independent review. Use a separate
  worktree for edits; return the diff, checks and uncertainties to Google. It
  does not control the tablet, flashing, formatting or shared build outputs.
- Codex reviews significant kernel/DT changes, candidate packaging, hardware test
  plans and milestone evidence. Default to a read-only review, with concise
  findings, required checks and remaining uncertainty. Do not send every command
  or routine edit through Codex. Review is a technical check, not another request
  for owner authorization already granted.

## Automatic task routing in this T3 project

Google is saved as this project's native default; Claude is the local T3 server's
native new-thread quota fallback. At the start of a primary milestone, classify
the task as small, implementation, analysis, review or hardware and run
`node scripts/t3-router.mjs <type> --refresh`. Use its live model selection and
reserve result; do not ask the owner to choose a worker. For small independent
work or a consequential review, use T3 `delegate_task` with that selection, an
explicit brief/checks and a separate worktree for edits. Exclude the implementer
for independent reviews (`--exclude=<key>`); exclude a failed free candidate
before selecting the next eligible route. For implementation or
analysis already on the selected primary, work in place without another agent.
For hard analysis, increase reasoning to high only when justified and supported.
A bounded worker must not recursively delegate or repeatedly poll quota.

At most one worker at a time. A free-model failure gets at most one attempt before
using the next eligible candidate; never replace it with a paid API model. If no
selection is eligible, preserve the handoff and report the blocker. Unknown/stale
paid quotas require a refresh, not an assumption of unlimited capacity. Stop on
provider access/security restrictions; do not rotate identities or alter limits.

Only Google owns hardware/shared builds. A Claude fallback primary coordinates
OFFLINE work and reviews, then leaves a precise handoff for Google. Never hand off
an in-flight device write, duplicate work or silently retry it. Native fallback
only selects new threads at reported exhaustion; it does not migrate a running
turn. Read docs/T3-AUTOMATIC-ROUTING.md for setup, failure limits and recovery.
Report actual provider use, not inferred participation. If native delegation is
absent, say so; the helper recommends but does not itself run another model.
Do not reinstall or start Ollama/local models; the owner removed them.

## Coordination and usage

One primary thread owns tablet commands, services, packaging decisions and shared
Docker build outputs. Use separate Git worktrees for simultaneous source edits;
a worktree alone does not isolate the SSD or Docker volumes. One kernel build at
a time on this Apple M4 / 16 GiB host. Match recorded GCC/ARCH/W flags to avoid
unnecessary full rebuilds; verify config and module ABI after changes.

Use only the providers needed for the milestone; do not run duplicate reviews
through every provider just to claim participation. Give each worker an
objective, exact files, constraints and acceptance commands.
The primary inspects the diff and verifies results before integration. Require
reviews at consequential milestones, not after every tool call. Start short
threads from a compact handoff instead of importing the entire old conversation.
Use T3 Usage/Limits and actual provider/model records when available; do not
invent quota savings or assume a different UI gives extra Codex allowance.
Builds and waiting loops should run as bounded tools, with concise status output
rather than repeated full compiler logs or model calls. Provider switching does
not automatically transfer complete session history.

## Evidence, files and milestones

Source checkout: /Users/siva/Development/Omarchy. External workspace is normally
/Volumes/Siva/Development/OmarchyGate2/OmarchyGate2.sparsebundle, mounted at
/Volumes/OmarchyGate2. Verify actual mounts before using them; do not create a
missing /Volumes path on the internal disk. Do not reuse old disk numbers for
mount/ejection. Preserve the existing project build volumes and unrelated data.

Keep source, tests, sanitized evidence and documentation in Git. Private firmware,
keys, raw logs/identifiers, calibration, images and large build outputs stay on
SSD. Do not paste secrets/proprietary binary contents into any model prompt.
Share only the minimal public source and sanitized evidence needed for review.

After each successful milestone, update PROGRESS.md and replace stale HANDOFF.md
state, commit only that task's files, and push. Record failures and blockers too;
do not check off an attempted trial. A hardware record needs artifact identity,
actual observations and remaining limits. Preserve the RAM-only/read-only guard
for diagnostics. The installed system's storage boundary (only userdata writable) is
in docs/gate4-device-package.md; do not relax either one by accident.

Finish sessions by recording installed BOOT versus merely built candidates,
tablet mode, verification gaps, active services/mounts, provider/task use and the
next concrete action. Honor an explicit stop/shutdown/eject request immediately.

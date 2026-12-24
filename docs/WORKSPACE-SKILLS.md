# Shared skills with a small context footprint

## Installed selection

Canonical skills live in `.agents/skills`. Only names/descriptions need discovery;
read a body when the task calls for it. The [small index](../.agents/SKILLS.md)
is the cross-agent fallback. AGENTS.md retains project authority and ownership.

| Skill | Source / scope | Purpose |
| --- | --- | --- |
| systematic-debugging | Compact project adaptation of Superpowers | Evidence and a discriminating experiment before another fix |
| verification-before-completion | Compact project adaptation of Superpowers | Prove the exact claim/artifact; distinguish recorded, offline and live checks |
| compact-milestone | Project-authored | Bounded work, targeted reads, concise evidence-linked handoffs |

The two upstream bodies were reviewed at commit
`522986dabe61efd8bee711a6ffe30df679cf6195`. Exact entrypoint snapshots and the MIT
license are retained under `.agents/vendor/superpowers` for audit, outside native
skill discovery. Supporting upstream scripts and the rest of the plugin were not
installed. `.agents/skills.lock.json` records sources, hashes and local adaptations.
The upstream author is Jesse Vincent; these adaptations are not an upstream release.

The project versions remove mandatory full-reference reads, missing cross-skill
dependencies, repeated per-statement test runs and automatic human approval loops.
They keep root-cause investigation and evidence-backed completion. Existing owner
authorization, meaningful proportional testing and hardware boundaries still apply.
An unchanged verified artifact can reuse its receipt; describe it as recorded,
not freshly tested. No invalid-frame or signature check is relaxed.

## Provider discovery

| Agent | Project path / fallback |
| --- | --- |
| Codex | `.agents/skills/<name>/SKILL.md` |
| Google / Antigravity | `.agents/skills`; read the index/path directly if the installed runtime does not discover it |
| OpenCode | `.agents/skills` compatibility source; same-ID Claude aliases intentionally point to identical files |
| Claude Code | `.claude/skills/<name>` relative symlinks to the canonical directories |

One copy is maintained. No `.gemini`/`.opencode` duplicate bodies, global skill
installation, hooks, MCP server, proxy, daemon, provider credential or permission
changes were made. Project aliases do not enable native plugins automatically.
Existing global skills/settings remain outside this project's control.

Start a fresh T3 project thread, or refresh the agent's skill catalog when supported.
The skills are available to subsequent turns in runtimes scanning this project;
this setup did not launch/bill four provider sessions to prove their live catalogs.
Filesystem targets/frontmatter/hash consistency were checked. Claude supports
symlinked skill folders; OpenCode resolves duplicate IDs by source precedence.
If a native skill tool is unavailable, tell the agent to read the linked SKILL.md.

Example request:

```text
Follow AGENTS.md. Use the shared systematic-debugging skill for this failure.
Load only relevant source/evidence. Test one discriminating hypothesis and give
an evidence-linked result; do not claim a hardware fix from a compile.
```

For handoff/context work:

```text
Use .agents/skills/compact-milestone/SKILL.md. Scope the next task and load only
its needed context. Preserve exact installed/built state and pending checks in
HANDOFF.md. Record actual provider use; keep full private logs outside prompts.
```

## Decisions on the supplied list

This is a scoped selection, not a security audit or ranking of all thirty names.
Several names have multiple similarly named repositories; none were installed
by guessing an author or running a marketplace installer.

| Candidates | Decision for this tablet project |
| --- | --- |
| Superpowers | Use the two reviewed, MIT-licensed adaptations above; skip the full framework/bootstrap/hooks |
| Matt Pocock Skills, ECC, Agent Skills, gstack, GSD, BMAD | Defer complete workflows/teams; the project already has provider ownership, milestones, tests and reviews |
| Karpathy Skills, Ponytail | Simplicity and surgical edits are useful principles already reflected in our scoped-work rules; no additional pack copied |
| Caveman, I Have ADHD, Humanizer | Keep precise concise language; do not impose compressed prose or add another always-on style layer |
| Claude-Mem, Headroom | Defer memory/proxy integrations; use Git handoffs and selected excerpts first, then measure whether additional infrastructure is justified |
| Graphify, Understand Anything, REA | Consider a specific navigation/research task later; do not index the whole kernel by default |
| Agent Reach, Last 30 Days, Career Ops | Outside the current source/hardware task |
| UI UX Pro Max, Taste, Archify, Impeccable, PPT Master, Diagram Design | Revisit relevant UI/visual skills once the native platform reaches that work |
| Skills by Anthropic | Select an individual document/tool skill when its task arises; do not preload the whole library |
| OpenMontage, HyperFrames, Marketing Skills | Outside the current task |

Repository identity/license metadata was checked for `mattpocock/skills` and the
community `multica-ai/andrej-karpathy-skills` as alternatives, but their complete
packs were not audited or installed. The latter is community material inspired
by Karpathy, not asserted to be an official Karpathy release. No code/text from
those alternatives was vendored.

## Evaluate effectiveness

We have not measured subscription-token savings or kernel-fix quality from these
skills. Shorter prose alone does not establish lower total usage. Compare similar
bounded milestones using T3 Usage: input/output/cache/reasoning totals where the
provider supplies them, number of retries, task completion and actual regressions.
Keep the same acceptance criteria. Drop a skill if its overhead exceeds its benefit.

The immediate practical changes are fewer mandatory full-document reads, no new
background services, no four-provider duplication, and on-demand concise bodies.
Do not omit needed hardware evidence merely to produce a smaller prompt.

References: [Superpowers](https://github.com/obra/superpowers),
[Claude skills](https://code.claude.com/docs/en/skills),
[OpenCode skills](https://opencode.ai/docs/skills/),
[Antigravity skill paths](https://t3.codes/docs/providers-antigravity),
[Codex skills](https://learn.chatgpt.com/docs/build-skills),
[T3 usage](https://t3.codes/docs/usage).

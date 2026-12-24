# T3 project routing

## Start working

Open `/Users/siva/Development/Omarchy` as **Omarchy** in T3 Code and start a
**new thread**, leaving its model on the saved project default. Enter your task,
for example: `Continue the next milestone from HANDOFF.md.` No provider names or
long bootstrap prompt are needed. Existing threads keep their selected models;
this setup does not silently replace them or resume tablet work.

The installed T3 Code is v0.1.17. Its live account catalog provided these IDs:

| Role | Provider / model | Default effort |
| --- | --- | --- |
| Primary | Antigravity / `gemini-4-neon` (Gemini Neon) | medium |
| Small independent offline task | OpenCode / `opencode/deepseek-v4.1-flash-free` | provider default |
| Offline implementation/analysis fallback | Claude / `claude-sonnet-5-6` | medium |
| Consequential independent review | Codex / `gpt-6.3-astra` | medium, standard tier |

These are actual account-exposed names, not assumed Gemini Pro/Sonnet aliases.
Model availability and free offers can change. Unknown models fail closed until
`config/t3-routing.json` is deliberately updated from the live catalog.

## What is automatic

1. **Native new-thread default:** Gemini Neon is saved on the Omarchy project
   record and its project settings override.
2. **Native quota fallback:** Claude Sonnet is saved as this local T3 server's
   fallback model. T3 v0.1.17 applies it to a new thread when the default model has
   a reported exhausted window and Claude is available. This setting is
   environment-wide, so it also applies to other projects on this server whose
   default runs out. Other projects' defaults were not changed.
3. **Agent-managed task routing:** AGENTS.md directs the primary to classify the
   work and use `scripts/t3-router.mjs` before a milestone. The helper checks live
   availability, exact model IDs, applicable quota windows and a 20% remaining
   reserve. The primary uses native T3 `delegate_task` for the selected bounded
   task. Normal implementation stays in the current Google thread to avoid
   duplicating context. Task complexity is assessed by that agent, not a second
   paid classifier call. Hard analysis may use higher supported reasoning.

The policy is in [config/t3-routing.json](../config/t3-routing.json).
Small work prefers the explicitly free model; implementation/analysis prefer
Google then Claude; reviews prefer Codex then Claude then Google. A reviewer must
be independent of the implementation; exclude its implementer when selecting.
Hardware work permits Google only. At most one worker runs alongside the primary.
Use one attempt on a failed free service, then the next eligible candidate; never
silently use a paid API endpoint.

## Limits that remain

This is **default + native fallback + agent-managed delegation**, not a
transparent per-token model proxy. AGENTS.md cannot force an agent to invoke a
tool, and the helper returns a recommendation rather than spawning models.
Native fallback is at reported exhaustion (100% used), not the helper's reserve.
An explicitly selected model bypasses native fallback. Missing/stale provider
quotas cannot prove headroom; OpenCode does not expose free quota here.

An active turn is not automatically migrated when it fails or runs out of quota.
Start a fresh default thread with the current handoff after that event. A
Google failure cannot run instructions to hand itself off. We have not installed
a background watcher or changed the provider harness to replay failed commands.
No unattended service retries a device write. A Claude fallback primary does
OFFLINE coordination/work only; hardware resumes with Google and inspected state.

Thus ordinary task selection can be a single prompt. Fully unattended continuity
through arbitrary provider outages or physical tablet actions is not guaranteed.
Cable/mode changes, password entry and visual observations still require the owner.

## Status helper and verification

The primary runs, for example:

```sh
node scripts/t3-router.mjs implementation --refresh
node scripts/t3-router.mjs small
node scripts/t3-router.mjs review --exclude=google
node --test tests/test_t3_router.mjs
```

Requires Node 22+ (this host has Node 24), the local running T3 desktop server and
`~/.t3/bin/t3`. Override `T3CODE_HOME`/`T3_ROUTER_CLI` only for another local install.
It uses a short-lived scoped CLI session, the normal authenticated WebSocket
protocol and then revokes the session. No credentials are saved in Git, prompts
or routing output. `--refresh` probes provider status/quotas; it does not invoke a
coding model, redeem reset credits or change quotas. A brief bounded local wait
handles asynchronous status publication; failed probes remain unknown.
No router daemon, API proxy, paid API key or local model is installed.

Validation and live smoke-test outcomes are recorded in
[evidence](evidence/t3-routing-setup-2026-12-24.md). Cached status and a saved default
are different from a real delegated task. No quota was deliberately exhausted
and no real hardware failure was replayed to test routing.

## Local configuration and rollback

The portable policy/instructions are in Git. Native project/server settings live
in `~/.t3/userdata/settings.json` and T3's own project record; cloning the repo on
another computer does not automatically install these settings. The pre-change
values are backed up privately at `~/.t3/userdata/omarchy-routing-before.json`.

To undo the native setup, use Settings scoped to Omarchy → default model → Inherit,
clear its project record model default, and restore the previous environment
fallback shown in the private backup (None before this setup). Do not overwrite
all T3 settings or delete its databases. To change routing roles, edit the policy
and AGENTS.md together, validate the catalog and tests, then update the saved
native default/fallback to match. Providers remain separately authenticated.

References: [T3 delegation](https://t3.codes/docs/subagents),
[project settings](https://t3.codes/docs/project-settings),
[usage](https://t3.codes/docs/usage). The installed v0.1.17 source/CLI was also
checked: current online documentation includes features absent from this version
(for example its CLI has no `t3 usage` command).

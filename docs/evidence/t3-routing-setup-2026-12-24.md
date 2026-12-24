# T3 routing setup receipt — 2026-12-24

Scope: configure model defaults/delegation for this project. No tablet, SSD,
firmware, Docker or build session was resumed.

## Native configuration

- Installed desktop and CLI: T3 Code v0.1.17.
- Omarchy added for `/Users/siva/Development/Omarchy`.
- Project record and settings override both read back as
  `antigravity/gemini-4-neon`, `thought_level=medium`.
- Local-server fallback read back as `claudeAgent/claude-sonnet-5-6`, `effort=medium`.
  This fallback setting has environment scope; other project defaults unchanged.
- Before-values saved privately in `~/.t3/userdata/omarchy-routing-before.json`.
- All four configured providers were installed, enabled and authenticated in live
  server status; the exact selected model IDs/options were present in the catalog.
- No provider identity rotation, credit redemption, permission-mode change, paid
  API endpoint, new daemon or proxy.

The installed source function `resolveNewThreadModelSelection` was exercised in
memory with fixtures. Its checks passed: 99% used retains Google; 100% used
selects available Claude; explicit model selection prevents fallback; exhausted
Claude is not chosen. No live quota or app source was modified for this check.
This proves the installed resolver behavior, not a real exhausted-account trial.

## Project policy and helper

`node --test tests/test_t3_router.mjs`: **7 tests passed**. Cases cover Google
priority, the quota reserve, hardware exclusivity, session/weekly scope, irrelevant
Antigravity third-party quota, stale/expired/malformed/unavailable/future quota,
unknown free quota, missing auth/model, review preference/fallback, and exclusion of the implementer/failed candidate.

The dependency-free Node status helper successfully requested a scoped short-lived
T3 CLI session, obtained a normal RPC WebSocket ticket, read live catalog/quota
status, and revoked the session. A refreshed implementation route selected Google;
a small-task route selected the explicitly free OpenCode model. Free-service
quota was reported unknown rather than unlimited. An initially stale Google
snapshot was excluded; the helper now includes a bounded wait for asynchronous
probe publication. Unknown paid headroom never becomes a guessed pass.

## Actual delegated execution

A new T3 thread was started **without an explicit provider/model flag**, with a
bounded setup-only prompt prohibiting builds, hardware, edits or service starts.
It ran on `antigravity/gemini-4-neon` (medium), and used native T3 `delegate_task`
to launch `opencode/deepseek-v4.1-flash-free` for a tiny arithmetic smoke test.

The parent reported success. Separately, T3 thread metadata and the actual child
assistant message were read: child provider `opencode`, exact free model,
`status=completed`, assistant result `42`. Parent metadata independently confirmed
Google's configured model and `status=completed`. This was real execution, not a
simulation or a claim inferred from configuration. Thread IDs/raw session details
remain local rather than in this public receipt.

The smoke prompt explicitly requested the free worker to verify delegation.
It does not prove that an agent will always classify arbitrary tasks correctly or
always obey a routing instruction. Automatic task classification is agent-managed;
the helper itself does not spawn or switch agents.

## Remaining boundaries

No live Claude exhaustion-fallback trial or active-turn migration was performed.
Native fallback applies to new threads and reported exhaustion, not the helper's
20% reserve. An already failed turn needs a new default thread/current handoff.
Provider status can be stale or absent, free offers can change, and all providers
can be unavailable. Hardware stays with Google; no fallback replays a flash.
The setup makes normal project startup one prompt, with these explicit limits.

import test from 'node:test';
import assert from 'node:assert/strict';
import {candidateStatus, route, policy} from '../scripts/t3-router.mjs';
const now = Date.parse('2026-12-24T20:00:00Z');
function provider(key, used = 10) {
  const s = policy.models[key];
  return {instanceId: s.instanceId, driver: s.instanceId, enabled: true, installed: true,
    auth: {status: 'authenticated'}, models: [{slug: s.model}], usageLimits: {
      checkedAt: new Date(now).toISOString(), windows: [{id: key === 'google' ? 'gemini-5h' : 'session', usedPercent: used, resetsAt: new Date(now + 3600000).toISOString()}]}};
}
test('Google is primary; reserve moves offline implementation to Claude', () => {
  assert.equal(route('implementation', [provider('google'), provider('claude')], now).selected.instanceId, 'antigravity');
  assert.equal(route('implementation', [provider('google', 81), provider('claude')], now).selected.instanceId, 'claudeAgent');
});
test('hardware never goes to another provider, including when all quota is gone', () => {
  assert.equal(route('hardware', [provider('google', 100), provider('claude')], now).selected, null);
});
test('weekly exhaustion wins over session quota; irrelevant Antigravity pool does not', () => {
  const p = provider('google');p.usageLimits.windows.push({id: '3p-weekly', usedPercent: 100});
  assert.equal(candidateStatus('google', [p], now).eligible, true);
  p.usageLimits.windows.push({id: 'gemini-weekly', usedPercent: 100});
  assert.equal(candidateStatus('google', [p], now).eligible, false);
});
test('stale, unavailable, expired, malformed or future-dated paid quotas fail closed', () => {
  for (const mutate of [
    p => p.usageLimits.checkedAt = new Date(now - 3600000).toISOString(),
    p => p.usageLimits.unavailable = {reason: 'probeFailed'},
    p => p.usageLimits.windows[0].resetsAt = new Date(now - 1000).toISOString(),
    p => p.usageLimits.windows[0].usedPercent = '0',
    p => p.usageLimits.checkedAt = new Date(now + 3600000).toISOString(),
  ]) {const p = provider('google');mutate(p);assert.equal(candidateStatus('google', [p], now).eligible, false);}
});
test('unknown free quota is explicit, not unlimited; missing model/auth blocks it', () => {
  const p = provider('free');p.usageLimits = {unavailable: {reason: 'unsupported'}, windows: []};
  assert.equal(route('small', [p], now).selected.model, policy.models.free.model);
  assert.equal(candidateStatus('free', [p], now).remainingPercent, null);
  p.auth.status = 'unauthenticated';assert.equal(route('small', [p], now).selected, null);
  p.auth.status = 'authenticated';p.models = [];assert.equal(route('small', [p], now).selected, null);
});
test('reviews prefer Codex, then Claude; no silent normal work fallback to Codex', () => {
  assert.equal(route('review', [provider('codex'), provider('claude')], now).selected.instanceId, 'codex');
  assert.equal(route('review', [provider('codex', 100), provider('claude')], now).selected.instanceId, 'claudeAgent');
  assert.equal(route('implementation', [provider('codex')], now).selected, null);
});

test('exclude the implementer or a failed free candidate without relaunching it', () => {
  assert.equal(route('review', [provider('codex'), provider('claude')], now, ['codex']).selected.instanceId, 'claudeAgent');
  assert.equal(route('small', [provider('free'), provider('google')], now, ['free']).selected.instanceId, 'antigravity');
});

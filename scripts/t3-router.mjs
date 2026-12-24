#!/usr/bin/env node
// Read-only T3 status and a routing recommendation. Never launches an agent.
import {readFileSync} from 'node:fs';
import {homedir} from 'node:os';
import {join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {execFileSync} from 'node:child_process';

export const policy = JSON.parse(readFileSync(new URL('../config/t3-routing.json', import.meta.url)));
const finite = value => typeof value === 'number' && Number.isFinite(value);

export function candidateStatus(key, providers, now = Date.now()) {
  const selection = policy.models[key];
  const p = providers.find(p => p.instanceId === selection.instanceId);
  const base = {key, selection};
  if (!p?.enabled || !p.installed || p.auth?.status !== 'authenticated')
    return {...base, eligible: false, reason: 'provider unavailable or unauthenticated'};
  if (!p.models?.some(m => m.slug === selection.model))
    return {...base, eligible: false, reason: 'configured model not in live catalog'};
  const quota = p.usageLimits;
  const checked = Date.parse(quota?.checkedAt);
  const ageMs = now - checked;
  const relevant = (quota?.windows ?? []).filter(w => {
    if (w.modelIds && !w.modelIds.includes(selection.model)) return false;
    if (w.providerIds && !w.providerIds.includes(selection.model.split('/')[0])) return false;
    if (p.driver === 'antigravity' && w.id.startsWith('3p-')) return false;
    // Claude model-specific weekly limits only apply to that model family.
    if (p.driver === 'claudeAgent' && w.id.startsWith('seven_day_') &&
        !selection.model.replaceAll('-', '_').includes(w.id.slice(10))) return false;
    if (p.driver === 'claudeAgent' && w.id === 'monthly_spend' &&
        quota.windows.some(v => ['five_hour', 'seven_day'].includes(v.id))) return false;
    return true;
  });
  const quotaKnown = !quota?.unavailable && !quota?.needsUsageAccess &&
    finite(checked) && ageMs >= -60_000 && ageMs <= policy.maxQuotaAgeMinutes * 60_000 &&
    relevant.length > 0 && relevant.every(w => finite(w.usedPercent) && w.usedPercent >= 0 && w.usedPercent <= 100 &&
      (!w.resetsAt || (finite(Date.parse(w.resetsAt)) && Date.parse(w.resetsAt) > now)));
  if (!quotaKnown) {
    // Free service quota is not exposed by this account; unknown is not unlimited.
    const free = key === 'free' && selection.model.endsWith('-free');
    return {...base, eligible: free, reason: free ? 'explicit free model; quota unknown, one bounded attempt' : 'quota unknown, stale, or expired; refresh before paid delegation', remainingPercent: null};
  }
  const remaining = Math.max(0, 100 - Math.max(...relevant.map(w => w.usedPercent)));
  return {...base, eligible: remaining >= policy.minimumRemainingPercent,
    remainingPercent: remaining, reason: remaining >= policy.minimumRemainingPercent ? 'quota reserve available' : 'below quota reserve'};
}

export function route(task, providers, now = Date.now(), exclude = []) {
  if (!Object.hasOwn(policy.routes, task)) throw new Error(`Unknown task type: ${task}`);
  const candidates = policy.routes[task].map(key => exclude.includes(key)
    ? {key, selection: policy.models[key], eligible: false, reason: 'excluded implementer or failed candidate'}
    : candidateStatus(key, providers, now));
  return {task, selected: candidates.find(c => c.eligible)?.selection ?? null,
    candidates, hardwareOwner: 'antigravity',
    note: 'Recommendation only. Primary uses T3 delegate_task; no active session is switched by this command.'};
}

const run = (cli, args) => execFileSync(cli, args, {encoding: 'utf8', timeout: 20_000, maxBuffer: 2 * 1024 * 1024, stdio: ['ignore', 'pipe', 'pipe']});

export async function readLiveConfig({refresh = false} = {}) {
  const base = process.env.T3CODE_HOME || join(homedir(), '.t3');
  const cli = process.env.T3_ROUTER_CLI || join(homedir(), '.t3/bin/t3');
  const runtime = JSON.parse(readFileSync(join(base, 'userdata/server-runtime.json')));
  const origin = new URL(runtime.origin);
  if (!['127.0.0.1', 'localhost', '[::1]'].includes(origin.hostname)) throw new Error('Router only connects to the local T3 server');
  let session, socket;
  const pending = new Map();
  try {
    session = JSON.parse(run(cli, ['auth', 'session', 'issue', '--base-dir', base, '--ttl', '2m', '--label', 'Omarchy routing status', '--scope', 'orchestration:read', '--scope', 'diagnostics:read', ...(refresh ? ['--scope', 'providers:manage'] : []), '--json']));
    const ticketResponse = await fetch(new URL('/api/auth/websocket-ticket/rpc', origin), {method: 'POST', headers: {Authorization: `Bearer ${session.token}`}, signal: AbortSignal.timeout(10_000)});
    if (!ticketResponse.ok) throw new Error(`T3 ticket request failed (${ticketResponse.status})`);
    const {ticket} = await ticketResponse.json();
    if (typeof ticket !== 'string' || !ticket) throw new Error('T3 ticket missing');
    const url = new URL('/ws', origin);url.protocol = origin.protocol === 'https:' ? 'wss:' : 'ws:';
    url.searchParams.set('orchestrationProtocol', '2');url.searchParams.set('wsTicket', ticket);
    socket = new WebSocket(url);
    let id = 0;
    socket.addEventListener('message', event => {
      for (const line of String(event.data).split('\n').filter(Boolean)) {
        let data;
        try { data = JSON.parse(line); } catch { continue; }
        if (data._tag === 'Ping') {socket.send(JSON.stringify({_tag: 'Pong'})); continue;}
        if (data._tag !== 'Exit') continue;
        const p = pending.get(String(data.requestId));if (!p) continue;
        pending.delete(String(data.requestId));clearTimeout(p.timer);
        if (data.exit?._tag === 'Success') p.resolve(data.exit.value);
        else p.reject(new Error('T3 RPC failed; check app permissions/provider status'));
      }
    });
    await new Promise((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('T3 WebSocket open timed out')), 10_000);
      socket.addEventListener('open', () => {clearTimeout(timer);resolve();}, {once: true});
      socket.addEventListener('error', () => {clearTimeout(timer);reject(new Error('T3 WebSocket connection failed'));}, {once: true});
    });
    const call = (tag, payload) => new Promise((resolve, reject) => {
      const rid = String(++id);
      const timer = setTimeout(() => {pending.delete(rid);reject(new Error(`T3 ${tag} timed out`));}, 20_000);
      pending.set(rid, {resolve, reject, timer});
      socket.send(JSON.stringify({_tag: 'Request', id: rid, tag, payload, headers: []}));
    });
    const probeStarted = Date.now();
    if (refresh) for (const instanceId of ['antigravity', 'claudeAgent', 'codex', 'opencode']) {
      await call('server.refreshProviders', {instanceId, limitsOnly: true, fresh: true, usageLimitsCommand: true, omitProviders: true});
    }
    let config = await call('server.getConfig', {});
    // Some provider refreshes publish asynchronously. One bounded local wait,
    // never a model-driven polling loop; an unsuccessful probe stays unknown.
    const deadline = Date.now() + 6_000;
    while (refresh && Date.now() < deadline && ['antigravity', 'claudeAgent', 'codex'].some(id =>
      !(Date.parse(config.providers.find(p => p.instanceId === id)?.usageLimits?.checkedAt) >= probeStarted))) {
      await new Promise(resolve => setTimeout(resolve, 300));
      config = await call('server.getConfig', {});
    }
    return config;
  } finally {
    for (const p of pending.values()) {clearTimeout(p.timer);p.reject(new Error('T3 status connection closed'));}
    socket?.close();
    if (session?.sessionId) run(cli, ['auth', 'session', 'revoke', '--base-dir', base, session.sessionId]);
  }
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  try {
    const args = process.argv.slice(2);
    const excluded = args.filter(a => a.startsWith('--exclude=')).map(a => a.slice(10));
    if (excluded.some(key => !Object.hasOwn(policy.models, key)) || args.some(a => !a.startsWith('--exclude=') && !['--refresh', ...Object.keys(policy.routes)].includes(a))) throw new Error('Usage: node scripts/t3-router.mjs [small|implementation|analysis|review|hardware] [--refresh] [--exclude=google|free|claude|codex]');
    const task = args.find(a => !a.startsWith('--')) ?? 'implementation';
    const config = await readLiveConfig({refresh: args.includes('--refresh')});
    console.log(JSON.stringify(route(task, config.providers, Date.now(), excluded), null, 2));
  } catch (error) {
    // Do not expose child-process stderr, URLs, bearer tokens or full config.
    console.error(error?.message?.startsWith('Command failed') ? 'T3 CLI failed; open T3 and check authentication.' : error.message);
    process.exitCode = 1;
  }
}

#!/usr/bin/env python3
"""Manage only the project's loopback SSD-backed Ollama instance."""
import argparse
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import time
import urllib.request

ROOT = Path('/Volumes/Siva/Development/OmarchyModels')
URL = 'http://127.0.0.1:11435'
STATE = Path.home() / '.codex-omarchy-local/server-state.json'


def request(path, data=None):
    body = None if data is None else json.dumps(data).encode()
    req = urllib.request.Request(URL + path, data=body,
                                 headers={'Content-Type': 'application/json'})
    with urllib.request.urlopen(req, timeout=10) as response:
        return json.load(response)


def signature(pid):
    result = subprocess.run(['ps', '-p', str(pid), '-o', 'lstart=', '-o', 'command='],
                            capture_output=True, text=True)
    return result.stdout.strip() if result.returncode == 0 else ''


def mounted():
    volume = Path('/Volumes/Siva')
    if not volume.is_mount() or not (ROOT / 'models').is_dir():
        raise SystemExit('Attach SSD /Volumes/Siva with OmarchyModels/models first.')


def state():
    try:
        return json.loads(STATE.read_text())
    except FileNotFoundError:
        return None


def running(owned):
    return owned and signature(owned['pid']) == owned['signature']


def unload():
    for model in request('/api/ps').get('models', []):
        request('/api/generate', {'model': model['name'], 'keep_alive': 0})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['start', 'status', 'stop', 'unload'])
    args = parser.parse_args()
    owned = state()
    if args.action == 'start':
        mounted()
        if running(owned):
            print('Already running:', URL)
            return
        try:
            request('/api/version')
        except Exception:
            pass
        else:
            raise SystemExit('Port 11435 is already occupied; refusing to reuse it.')
        exe = shutil.which('ollama')
        if not exe:
            raise SystemExit('Install Ollama first.')
        env = dict(os.environ, OLLAMA_HOST='127.0.0.1:11435',
                   OLLAMA_MODELS=str(ROOT / 'models'), OLLAMA_NO_CLOUD='1',
                   OLLAMA_NOPRUNE='1',
                   OLLAMA_NUM_PARALLEL='1', OLLAMA_MAX_LOADED_MODELS='1',
                   OLLAMA_MAX_QUEUE='2', OLLAMA_KEEP_ALIVE='2m',
                   OLLAMA_CONTEXT_LENGTH='65536')
        STATE.parent.mkdir(exist_ok=True)
        with (ROOT / 'server.log').open('ab') as log:
            child = subprocess.Popen([exe, 'serve'], env=env, stdin=subprocess.DEVNULL,
                                     stdout=log, stderr=log, start_new_session=True)
        time.sleep(0.3)
        sig = signature(child.pid)
        if child.poll() is not None or not sig:
            raise SystemExit('Server failed to start. Inspect SSD server.log.')
        STATE.write_text(json.dumps({'pid': child.pid, 'signature': sig}) + '\n')
        for _ in range(30):
            if child.poll() is not None:
                raise SystemExit('Server exited. Inspect SSD server.log.')
            try:
                print('Ready:', URL, request('/api/version'))
                return
            except Exception:
                time.sleep(0.5)
        raise SystemExit('Server not ready. Inspect SSD server.log.')
    elif args.action == 'status':
        print(json.dumps({'owned_server_running': bool(running(owned)),
                          'endpoint': URL}, indent=2))
        if running(owned):
            print(json.dumps(request('/api/ps'), indent=2))
    elif args.action in ('stop', 'unload'):
        if not running(owned):
            print('No owned project server running.')
            return
        try:
            unload()
        except Exception as exc:
            if args.action != 'stop':
                raise SystemExit('Unload failed: '+str(exc))
            print('Unload unavailable; stopping owned server:', exc)
        if args.action == 'stop':
            os.kill(owned['pid'], signal.SIGTERM)
            for _ in range(40):
                if not running(owned):
                    STATE.unlink(missing_ok=True)
                    print('Project server stopped. SSD may now be ejected after other users stop.')
                    return
                time.sleep(0.25)
            raise SystemExit('Still stopping; do not eject SSD yet.')
        print('Project models unloaded.')


if __name__ == '__main__':
    main()

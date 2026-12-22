#!/usr/bin/env python3
"""Inspect one PNG/JPEG locally; never send images to a cloud endpoint."""
import argparse
import base64
import json
from pathlib import Path
import urllib.request

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('image', type=Path)
parser.add_argument('prompt')
args = parser.parse_args()
if args.image.stat().st_size > 10 * 1024 * 1024:
    parser.error('Use an image smaller than 10 MiB; crop/resize large screenshots first.')
raw = args.image.read_bytes()
if not (raw.startswith(b'\x89PNG\r\n\x1a\n') or raw.startswith(b'\xff\xd8\xff')):
    parser.error('Only PNG and JPEG are supported by this helper.')
body = {'model': 'omarchy-local:4b', 'stream': False, 'think': False,
        'keep_alive': '2m', 'options': {'num_predict': 512, 'temperature': 0},
        'messages': [{'role': 'user', 'content': args.prompt,
                      'images': [base64.b64encode(raw).decode('ascii')]}]}
request = urllib.request.Request('http://127.0.0.1:11435/api/chat',
    data=json.dumps(body).encode(), headers={'Content-Type': 'application/json'})
try:
    with urllib.request.urlopen(request, timeout=180) as response:
        result = json.load(response)
except Exception as exc:
    raise SystemExit('Local image request failed; start local-model-server.py first: '+str(exc))
print(result['message']['content'])

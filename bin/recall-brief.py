#!/usr/bin/env python3
"""Create a nightly recall snapshot from the shared Hindsight bank."""
import json, subprocess, sys, urllib.request, urllib.error
from datetime import datetime, timezone
from pathlib import Path
def read_env(path):
    cfg = {}
    for raw in path.read_text(encoding='utf-8').splitlines():
        line = raw.strip()
        if line and not line.startswith('#') and '=' in line:
            k, v = line.split('=', 1); cfg[k.strip()] = v.strip().strip('"').strip("'")
    return cfg
def main():
    env_path = Path('/etc/memory-node.env')
    if not env_path.is_file(): print('Missing /etc/memory-node.env', file=sys.stderr); return 1
    cfg = read_env(env_path)
    try: ts_ip = subprocess.check_output(['tailscale','ip','-4'], text=True, timeout=5).strip().splitlines()[0]
    except Exception as exc: print(f'Tailscale unavailable: {exc}', file=sys.stderr); return 1
    bank = cfg.get('BANK','main'); endpoint = f'http://{ts_ip}:8888/v1/default/banks/{bank}/memories/recall'
    headers = {'Content-Type':'application/json'}
    if cfg.get('HINDSIGHT_API_KEY'): headers['Authorization'] = 'Bearer ' + cfg['HINDSIGHT_API_KEY']
    req = urllib.request.Request(endpoint, data=json.dumps({'query':'What changed, was decided, or remains pending in the last day?'}).encode(), headers=headers, method='POST')
    try:
        with urllib.request.urlopen(req, timeout=90) as response: result = json.loads(response.read().decode('utf-8'))
    except (urllib.error.URLError, TimeoutError, ValueError) as exc: print(f'Recall failed: {exc}', file=sys.stderr); return 1
    output_dir = Path(cfg.get('VAULT','/vault')).expanduser() / 'system-map'; output_dir.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime('%Y-%m-%d'); output = output_dir / f'nightly-recall-{stamp}.md'
    output.write_text('# Nightly recall brief ('+stamp+' UTC)\n\nVerify important details against original source documents.\n\n```json\n'+json.dumps(result, indent=2, ensure_ascii=False)+'\n```\n', encoding='utf-8')
    print(output); return 0
if __name__ == '__main__': raise SystemExit(main())
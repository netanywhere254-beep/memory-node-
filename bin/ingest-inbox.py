#!/usr/bin/env python3
"""Idempotently retain supported UTF-8 documents from Vault/inbox."""
import argparse, hashlib, json, os, subprocess, sys, urllib.request, urllib.error
from pathlib import Path
SUPPORTED = {'.md', '.txt', '.json', '.csv', '.log'}
def env_file(path):
    result = {}
    for raw in path.read_text(encoding='utf-8').splitlines():
        line = raw.strip()
        if line and not line.startswith('#') and '=' in line:
            key, value = line.split('=', 1); result[key.strip()] = value.strip().strip('"').strip("'")
    return result
def stable_id(relative):
    return 'vault-inbox-' + hashlib.sha256(relative.encode()).hexdigest()[:40]
def main():
    parser = argparse.ArgumentParser(); parser.add_argument('--dry-run', action='store_true'); args = parser.parse_args()
    config_path = Path('/etc/memory-node.env')
    if not config_path.is_file(): print(f'Missing {config_path}', file=sys.stderr); return 1
    cfg = env_file(config_path); bank = cfg.get('BANK', 'main')
    if bank != 'main': print("This node uses the single shared bank 'main'.", file=sys.stderr); return 1
    vault = Path(cfg.get('VAULT', '/vault')).expanduser().resolve(); inbox = (vault / 'inbox').resolve()
    state_path = Path(cfg.get('INGEST_STATE', '/var/lib/memory-node/ingest-state.json'))
    max_bytes = int(cfg.get('INGEST_MAX_FILE_MB', '8')) * 1024 * 1024
    if not inbox.is_dir(): print(f'Inbox not found: {inbox}'); return 0
    try: state = json.loads(state_path.read_text()) if state_path.exists() else {}
    except (OSError, json.JSONDecodeError) as exc: print(f'Cannot read state: {exc}', file=sys.stderr); return 1
    try: ts_ip = subprocess.check_output(['tailscale', 'ip', '-4'], text=True, timeout=5).strip().splitlines()[0]
    except Exception as exc: print(f'Tailscale unavailable: {exc}', file=sys.stderr); return 1
    endpoint = f'http://{ts_ip}:8888/v1/default/banks/{bank}/memories'; headers = {'Content-Type':'application/json'}
    if cfg.get('HINDSIGHT_API_KEY'): headers['Authorization'] = 'Bearer ' + cfg['HINDSIGHT_API_KEY']
    done = errors = 0
    for path in sorted(inbox.rglob('*')):
        if not path.is_file() or path.is_symlink() or path.suffix.lower() not in SUPPORTED: continue
        try:
            real = path.resolve(strict=True)
            if inbox not in real.parents: continue
            raw = path.read_bytes()
            if not raw or len(raw) > max_bytes: print(f'Skipping empty/oversized: {path}'); continue
            content = raw.decode('utf-8')
        except (OSError, UnicodeDecodeError) as exc: print(f'Skipping {path}: {exc}', file=sys.stderr); errors += 1; continue
        relative = path.relative_to(inbox).as_posix(); digest = hashlib.sha256(raw).hexdigest()
        if state.get(relative) == digest: continue
        if args.dry_run: print(f'Would ingest {relative}'); done += 1; continue
        item = {'content':content,'context':'Obsidian vault inbox document','document_id':stable_id(relative),'metadata':{'source':'obsidian-vault-inbox','relative_path':relative,'sha256':digest}}
        request = urllib.request.Request(endpoint, data=json.dumps({'items':[item]}, ensure_ascii=False).encode(), headers=headers, method='POST')
        try:
            with urllib.request.urlopen(request, timeout=120) as response: response.read()
            state[relative] = digest; state_path.parent.mkdir(parents=True, exist_ok=True)
            temp = state_path.with_suffix(state_path.suffix + '.tmp'); temp.write_text(json.dumps(state, indent=2, sort_keys=True), encoding='utf-8'); os.chmod(temp, 0o600); temp.replace(state_path)
            print(f'Ingested {relative}'); done += 1
        except (urllib.error.URLError, TimeoutError, OSError) as exc: print(f'Failed {relative}: {exc}', file=sys.stderr); errors += 1
    print(f'Completed: {done} processed, {errors} errors'); return 1 if errors else 0
if __name__ == '__main__': raise SystemExit(main())
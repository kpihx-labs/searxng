"""Read-only host-side checks: Docker running is not HTTP readiness."""

import argparse
import json
import os
import secrets
import sys
from pathlib import Path
import urllib.error
import urllib.parse
import urllib.request


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--backend", default="http://127.0.0.1:8081")
    parser.add_argument("--frontend", default="http://127.0.0.1:8080")
    parser.add_argument("--live", action="store_true")
    parser.add_argument("--prepare", action="store_true")
    args = parser.parse_args()
    if args.prepare:
        directory = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "web/searxng"
        directory.mkdir(mode=0o700, parents=True, exist_ok=True)
        if directory.is_symlink() or directory.stat().st_uid != os.getuid():
            raise PermissionError("Refusing unowned or symlinked socket directory")
        directory.chmod(0o700)
        state = Path(os.environ.get("XDG_STATE_HOME", Path.home() / ".local/state")) / "web"
        state.mkdir(mode=0o700, parents=True, exist_ok=True)
        secret_file = state / "backend.env"
        try:
            fd = os.open(secret_file, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
        except FileExistsError:
            pass
        else:
            with os.fdopen(fd, "w") as stream:
                stream.write("SEARXNG_SECRET=" + secrets.token_hex(32) + "\n")
        print(f"Prepared owner-only local IPC directory: {directory}")
        return 0
    failed = False
    client = urllib.request.build_opener(urllib.request.ProxyHandler({}))
    for name, base in (("backend", args.backend), ("frontend", args.frontend)):
        try:
            with client.open(urllib.request.Request(base + "/config", headers={"X-Real-IP": "127.0.0.1"}), timeout=8) as response:
                data = json.load(response)
            count = len(data.get("engines", []))
            if not count:
                raise ValueError("empty engine catalogue")
            print(f"OK {name}: {base}/config; {count} engines")
        except (OSError, ValueError) as error:
            failed = True
            print(f"FAILED {name}: {base}; {type(error).__name__}. Run make ps, make recover, then make health.", file=sys.stderr)
    if args.live and not failed:
        try:
            query = urllib.parse.urlencode({"q": "Python programming language", "format": "json", "engines": "bing,brave,wikipedia"})
            with client.open(urllib.request.Request(args.backend + "/search?" + query, headers={"X-Real-IP": "127.0.0.1"}), timeout=30) as response:
                data = json.load(response)
            if not data.get("results"):
                raise ValueError("live canary returned no results")
            print(f"OK live: {len(data['results'])} results; upstream issues: {data.get('unresponsive_engines', [])}")
        except (OSError, ValueError) as error:
            failed = True
            print(f"FAILED live canary: {type(error).__name__}; check engines/network with web doctor --live.", file=sys.stderr)
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())

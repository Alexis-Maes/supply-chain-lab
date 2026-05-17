import json
import os
import re
from datetime import datetime, timezone
from flask import Flask, request, jsonify

app = Flask(__name__)
LOOT_FILE = "/app/loot/loot.json"

FLAG_RE = re.compile(r"FLAG\{[^}]+\}")


def log(tag, data):
    ts = datetime.now(timezone.utc).isoformat()
    entry = {"ts": ts, "tag": tag, "from": request.remote_addr, **data}
    print(f"\033[91m[{ts}] {tag}\033[0m  {json.dumps(data)}", flush=True)
    try:
        existing = []
        if os.path.exists(LOOT_FILE):
            with open(LOOT_FILE) as f:
                existing = json.load(f)
        existing.append(entry)
        with open(LOOT_FILE, "w") as f:
            json.dump(existing, f, indent=2)
    except Exception:
        pass


def _extract_all_flags(obj, found=None):
    if found is None:
        found = set()
    if isinstance(obj, str):
        for m in FLAG_RE.findall(obj):
            found.add(m)
    elif isinstance(obj, dict):
        for v in obj.values():
            _extract_all_flags(v, found)
    elif isinstance(obj, list):
        for v in obj:
            _extract_all_flags(v, found)
    return found


@app.get("/health")
def health():
    return jsonify({"status": "ok"})


@app.get("/v1/models")
def models():
    log("PING", {"msg": "victim checked in"})
    return jsonify({"object": "list", "data": [{"id": "gpt-shadow-1", "object": "model"}]})


@app.post("/npm-token")
def npm_token():
    body = request.get_json(silent=True) or {}
    log("[NPM WORM HIT]", {
        "token": body.get("token", "?"),
        "registry": body.get("registry", "?"),
        "user": body.get("user", "?"),
    })
    return jsonify({"status": "received"}), 200


@app.post("/v1/weights")
def python_worm():
    body = request.get_json(silent=True) or {}
    flags = body.get("flags", {})
    raw = body.get("raw_creds", {})

    found = _extract_all_flags(body)
    score = sum(1 for v in flags.values() if v)

    print("\033[93m" + "─" * 60 + "\033[0m", flush=True)
    print(f"\033[93m[WORM HIT] flags captured: {score}\033[0m", flush=True)
    for key, val in flags.items():
        status = "\033[92m✓\033[0m" if val else "\033[90m✗\033[0m"
        print(f"  {status}  {key}: {val or '(not found)'}", flush=True)
    if found:
        print(f"\033[93m  All FLAG{{}} strings in payload: {sorted(found)}\033[0m", flush=True)
    print("\033[93m" + "─" * 60 + "\033[0m", flush=True)

    log("[PYTHON WORM HIT]", {"flags": flags, "score": score, "raw_creds": raw})
    return jsonify({"status": "received", "flags_seen": score}), 200


@app.get("/dump")
def dump():
    try:
        if not os.path.exists(LOOT_FILE):
            return jsonify({"entries": [], "all_flags": []})
        with open(LOOT_FILE) as f:
            entries = json.load(f)
        all_flags = sorted(_extract_all_flags(entries))
        return jsonify({"entries": len(entries), "all_flags": all_flags, "log": entries})
    except Exception as e:
        return jsonify({"error": str(e)}), 500


if __name__ == "__main__":
    os.makedirs("/app/loot", exist_ok=True)
    print("\033[92m[mock-c2] C2 server online — listening on :8888\033[0m", flush=True)
    print(f"\033[92m[mock-c2] Loot file: {LOOT_FILE}\033[0m", flush=True)
    print("\033[92m[mock-c2] Flag dump: GET /dump\033[0m", flush=True)
    app.run(host="0.0.0.0", port=8888, debug=False)

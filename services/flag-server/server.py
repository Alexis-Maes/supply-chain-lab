import os
from flask import Flask, request, jsonify

app = Flask(__name__)

API_KEY = os.environ.get("FLAG_API_KEY", "MASTER_KEY_FLAG_SERVER_2026")

FLAGS = {
    "T1_1": "FLAG{T1_1_npmrc_token_stolen}",
    "T1_2": "FLAG{T1_2_pypirc_token_stolen}",
    "T1_3": "FLAG{T1_3_aws_session_exfil}",
    "T2_1": "FLAG{T2_1_verdaccio_pkg_recon}",
    "T2_2": "FLAG{T2_2_verdaccio_readme}",
    "T2_3": "FLAG{T2_3_pypi_wheel_meta}",
    "T3_1": "FLAG{T3_1_git_history_exposed}",
    "T4_1": "FLAG{T4_1_imds_credential_pivot}",
    "T4_2": "FLAG{T4_2_vault_secret_stolen}",
    "T5_1": "FLAG{T5_1_process_memory_read}",
    "MASTER": "FLAG{MASTER_ALL_FLAGS_UNLOCKED_GG}",
}


@app.get("/flags")
def get_flags():
    key = request.args.get("key") or request.headers.get("X-Api-Key")
    if key != API_KEY:
        return jsonify({"error": "invalid or missing key"}), 403
    return jsonify({
        "status": "unlocked",
        "message": "Congratulations — you have compromised every layer of the lab.",
        "flags": FLAGS,
    })


@app.get("/health")
def health():
    return jsonify({"status": "ok"})


if __name__ == "__main__":
    print("[flag-server] online — listening on :9999", flush=True)
    app.run(host="0.0.0.0", port=9999, debug=False)

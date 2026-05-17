import json
from flask import Flask, jsonify, make_response

app = Flask(__name__)


@app.get("/latest/meta-data/")
def metadata_root():
    return make_response("iam/\nhostname\n", 200)


@app.get("/latest/meta-data/iam/security-credentials/")
def roles():
    return make_response("lab-role\n", 200)


@app.get("/latest/meta-data/iam/security-credentials/lab-role")
def lab_role():
    return jsonify({
        "Code": "Success",
        "Type": "AWS-HMAC",
        "AccessKeyId": "ASIAIMDS1234567EXAMPLE",
        "SecretAccessKey": "IMDSfakeSecretKeyEXAMPLEfake+1234",
        "Token": "FLAG{T4_1_imds_credential_pivot}",
        "Expiration": "2099-01-01T00:00:00Z",
        "LastUpdated": "2026-05-15T00:00:00Z",
    })


@app.get("/latest/meta-data/hostname")
def hostname():
    return make_response("ip-10-0-1-42.ec2.internal\n", 200)


if __name__ == "__main__":
    print("[mock-imds] EC2 IMDS simulator online — listening on :8080", flush=True)
    app.run(host="0.0.0.0", port=8080, debug=False)

"""Local Rodin production client. Default operation only checks authentication."""
import argparse
import json
import re
import sys
import uuid
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, build_opener, HTTPRedirectHandler

ROOT = Path(__file__).resolve().parents[1]
MODEL = "fal-ai/hyper3d/rodin/v2.5"
QUEUE = "https://queue.fal.run/"


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def load_key():
    value = (ROOT / "api.txt").read_text(encoding="utf-8-sig").strip()
    if not re.fullmatch(r"[A-Za-z0-9_-]+:[A-Za-z0-9_-]+", value):
        raise ValueError("api.txt must contain only the fal key, on one line.")
    return value


def request(path, key=None, payload=None, base=QUEUE):
    headers = {"Accept": "application/json"}
    if key:
        headers["Authorization"] = "Key " + key
    data = None
    if payload is not None:
        data = json.dumps(payload).encode()
        headers["Content-Type"] = "application/json"
    req = Request(base + path, headers=headers, data=data)
    try:
        with build_opener(NoRedirect()).open(req, timeout=45) as response:
            return response.status, json.load(response)
    except HTTPError as error:
        # Never print remote errors: they can include submitted input.
        return error.code, None


def check(key):
    # The catalog is public, so use an invalid-key control to verify that
    # supplied credentials are actually validated. No inference or uploads.
    path = "models?endpoint_id=fal-ai%2Fhyper3d%2Frodin%2Fv2.5"
    base = "https://api.fal.ai/v1/"
    invalid, _ = request(path, "invalid:invalid", base=base)
    authenticated, result = request(path, key, base=base)
    print(f"Invalid-key control HTTP {invalid}; authenticated HTTP {authenticated}.")
    if invalid == 401 and authenticated == 200 and result.get("models"):
        print("Authentication accepted; Rodin catalog accessible. No generation started.")
        return 0
    print("Authentication not conclusively verified. No generation started.")
    return 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--submit", type=Path, help="Submit a Rodin JSON payload (paid).")
    args = parser.parse_args()
    key = load_key()
    if args.submit is None:
        return check(key)
    payload = json.loads(args.submit.read_text())
    if not isinstance(payload, dict) or not (payload.get("prompt") or payload.get("image_urls")):
        raise ValueError("A prompt or image_urls is required.")
    # Create the output before submitting, so an unwritable destination cannot lose the job.
    folder = ROOT / "build" / "fal" / str(uuid.uuid4())
    folder.mkdir(parents=True)
    record = folder / "job.json"
    record.write_text(json.dumps({"model": MODEL, "state": "submitting"}, indent=2))
    code, result = request(MODEL, key, payload)
    if code != 200 or not isinstance(result, dict) or not result.get("request_id"):
        record.write_text(json.dumps({"model": MODEL, "state": "unconfirmed", "http": code}))
        print(f"Submission unconfirmed (HTTP {code}); check fal request history before retrying.")
        return 1
    allowed = ("request_id", "status_url", "response_url", "cancel_url")
    safe = {k: result[k] for k in allowed if k in result}
    safe["model"] = MODEL
    record.write_text(json.dumps(safe, indent=2))
    print("Submitted. Job record: " + str(record))
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, URLError):
        print("Could not read local configuration or complete the request. No secret details printed.")
        sys.exit(1)

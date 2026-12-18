# Super Brave — Google Colab launcher
# Starts the repository's GitHub Actions cloud build and retrieves its APK artifact.
# Requires a GitHub token with repo + workflow permissions. Never paste the token into a notebook cell.

import getpass, json, time, zipfile, io
from pathlib import Path
import requests

OWNER = "mdsabbirrajon75-code"
REPO = "super-brave"
WORKFLOW = "super-brave-ci.yml"
BRANCH = "main"
API = f"https://api.github.com/repos/{OWNER}/{REPO}"

print("SUPER BRAVE CLOUD BUILD LAUNCHER")
print("This notebook controls GitHub Actions; the build runs on its configured cloud runner.")
token = getpass.getpass("GitHub token (repo + workflow permissions): ")
if not token.strip():
    raise SystemExit("No token supplied.")

session = requests.Session()
session.headers.update({
    "Authorization": f"Bearer {token.strip()}",
    "Accept": "application/vnd.github+json",
    "X-GitHub-Api-Version": "2022-11-28",
})

def api(method, path, **kwargs):
    response = session.request(method, API + path, timeout=60, **kwargs)
    if not response.ok:
        raise RuntimeError(f"GitHub API {response.status_code}: {response.text[:1200]}")
    return response

# Confirm access and inspect the real build scripts before starting anything.
api("GET", "")
required = [
    "scripts/cloud/03_integrate_modules.sh",
    "scripts/cloud/04_build_and_package.sh",
]
for filename in required:
    raw = api("GET", f"/contents/{filename}?ref={BRANCH}").json()
    import base64
    content = base64.b64decode(raw["content"]).decode("utf-8", errors="replace")
    lower = content.lower()
    if "blocked pending" in lower or "placeholder" in lower or "exit 1" in lower:
        print(f"\nBUILD NOT STARTED: {filename} is still an unfinished placeholder.")
        print("The Brave + Termux integration/build implementation must be completed first.")
        raise SystemExit("Safe stop: no incomplete build was launched.")

# Remember current run IDs so the new run can be identified unambiguously.
before = api("GET", f"/actions/workflows/{WORKFLOW}/runs", params={
    "branch": BRANCH, "event": "workflow_dispatch", "per_page": 20
}).json()
old_ids = {item["id"] for item in before.get("workflow_runs", [])}

print("\nRequesting the Super Brave cloud build...")
api("POST", f"/actions/workflows/{WORKFLOW}/dispatches", json={
    "ref": BRANCH,
    "inputs": {"publish_release": "false"}
})

run = None
for _ in range(60):
    time.sleep(10)
    data = api("GET", f"/actions/workflows/{WORKFLOW}/runs", params={
        "branch": BRANCH, "event": "workflow_dispatch", "per_page": 10
    }).json()
    candidates = [x for x in data.get("workflow_runs", []) if x["id"] not in old_ids]
    if candidates:
        run = candidates[0]
        break
if run is None:
    raise SystemExit("Workflow dispatch was accepted, but its run could not be located. Check GitHub Actions.")

run_id = run["id"]
print("Workflow run:", run["html_url"])

while True:
    time.sleep(15)
    state = api("GET", f"/actions/runs/{run_id}").json()
    print("Status:", state["status"], "Conclusion:", state.get("conclusion"))
    if state["status"] == "completed":
        break

if state.get("conclusion") != "success":
    raise SystemExit("Cloud workflow did not complete successfully. Open the run URL above for logs.")

artifacts = api("GET", f"/actions/runs/{run_id}/artifacts").json().get("artifacts", [])
artifact = next((x for x in artifacts if x["name"] == "super-brave-verified-apk" and not x["expired"]), None)
if not artifact:
    raise SystemExit("Workflow succeeded but no verified APK artifact was uploaded. No APK is available.")

archive = api("GET", f"/actions/artifacts/{artifact['id']}/zip").content
out_dir = Path("/content/super-brave-output")
out_dir.mkdir(parents=True, exist_ok=True)
with zipfile.ZipFile(io.BytesIO(archive)) as zf:
    zf.extractall(out_dir)
apks = list(out_dir.rglob("*.apk"))
if not apks:
    raise SystemExit(f"Artifact downloaded but contains no APK: {out_dir}")

print("\nAPK artifact downloaded:")
for apk in apks:
    print(apk)
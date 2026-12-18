#!/usr/bin/env python3
"""Download and verify a historical Actions artifact for an upgrade rehearsal."""
import argparse, hashlib, json, os, re, shutil, tempfile, urllib.parse, urllib.request, zipfile
from pathlib import Path

REPO = "yasinniko/Ahangban"

def fail(message):
    raise SystemExit("historical artifact unavailable or unverifiable: " + message)

class SafeRedirect(urllib.request.HTTPRedirectHandler):
    """Keep the bearer token on GitHub API redirects only."""
    def redirect_request(self, req, fp, code, msg, headers, new_url):
        redirected = super().redirect_request(req, fp, code, msg, headers, new_url)
        if redirected is not None and urllib.parse.urlsplit(new_url).hostname != "api.github.com":
            redirected.remove_header("Authorization")
        return redirected

_OPENER = urllib.request.build_opener(SafeRedirect())

def request(url, token):
    req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "Ahangban-R005", "Authorization": "Bearer " + token})
    try:
        return _OPENER.open(req, timeout=60)
    except Exception as exc:
        fail(f"authenticated request failed: {type(exc).__name__}")

def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--run", required=True)
    parser.add_argument("--platform", choices=("linux", "windows"), required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    token = os.environ.get("GITHUB_TOKEN")
    if not token:
        fail("GITHUB_TOKEN is required; anonymous downloads are not accepted")
    manifest_path = Path(__file__).with_name("historical_artifacts.json")
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    entry = manifest.get(args.run, {}).get(args.platform)
    if not entry:
        fail(f"run {args.run} has no pinned {args.platform} entry")
    listing_url = f"https://api.github.com/repos/{REPO}/actions/runs/{args.run}/artifacts"
    with request(listing_url, token) as response:
        artifacts = json.load(response).get("artifacts", [])
    matches = [item for item in artifacts if item.get("name") == entry["artifact"] and item.get("workflow_run", {}).get("id") == int(args.run)]
    if len(matches) != 1:
        fail(f"expected one non-expired artifact named {entry['artifact']}, found {len(matches)} (retention may have expired)")
    artifact = matches[0]
    if artifact.get("expired"):
        fail(f"artifact {entry['artifact']} is expired")
    if artifact.get("digest", "").removeprefix("sha256:") != entry["digest"]:
        fail(f"API digest changed for {entry['artifact']}; expected pinned provenance {entry['digest']}")
    archive_url = artifact.get("archive_download_url", "")
    parsed = urllib.parse.urlsplit(archive_url)
    expected_path = rf"/repos/{re.escape(REPO)}/actions/artifacts/\d+/zip"
    if parsed.scheme != "https" or parsed.hostname != "api.github.com" or not re.fullmatch(expected_path, parsed.path) or parsed.query or parsed.fragment:
        fail("artifact download URL is not the expected GitHub API endpoint")
    args.output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as temp:
        archive = Path(temp) / "artifact.zip"
        with request(archive_url, token) as response, archive.open("wb") as stream:
            shutil.copyfileobj(response, stream)
        if sha256(archive) != entry["digest"]:
            fail(f"download digest mismatch for {entry['artifact']}")
        try:
            with zipfile.ZipFile(archive) as package:
                package.extractall(temp + "/files")
        except (OSError, zipfile.BadZipFile) as exc:
            fail(f"artifact archive is not readable: {exc}")
        files = list((Path(temp) / "files").rglob("*"))
        for name, expected in entry["files"].items():
            found = [path for path in files if path.is_file() and path.name == name]
            if len(found) != 1:
                fail(f"expected exactly one {name}, found {len(found)}")
            if sha256(found[0]) != expected:
                fail(f"package checksum mismatch for {name}")
            shutil.copy2(found[0], args.output / name)
    print(f"verified historical artifact: run={args.run} platform={args.platform} output={args.output}")

if __name__ == "__main__":
    main()

#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only
"""Prepare an explicit stable Synauta formula update from the official npm registry."""
import argparse
import base64
import hashlib
import io
import json
from pathlib import Path
import re
import tarfile
import urllib.request

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("version", help="Stable X.Y.Z version; prereleases are excluded")
args = parser.parse_args()
if not re.fullmatch(r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)", args.version):
    parser.error("expected a stable X.Y.Z version")
url = f"https://registry.npmjs.org/synauta/-/synauta-{args.version}.tgz"
with urllib.request.urlopen(f"https://registry.npmjs.org/synauta/{args.version}", timeout=30) as response:
    metadata = json.load(response)
assert metadata["name"] == "synauta" and metadata["version"] == args.version
assert metadata["dist"]["tarball"] == url, "Unexpected distribution host or path"
with urllib.request.urlopen(url, timeout=30) as response:
    archive = response.read(20 * 1024 * 1024 + 1)
assert len(archive) <= 20 * 1024 * 1024, "Review unexpectedly large distributions manually"
assert metadata["dist"]["integrity"] == "sha512-" + base64.b64encode(hashlib.sha512(archive).digest()).decode()
with tarfile.open(fileobj=io.BytesIO(archive), mode="r:gz") as package:
    manifest = json.load(package.extractfile("package/package.json"))
    assert manifest["name"] == "synauta" and manifest["version"] == args.version
    assert manifest["license"] == "AGPL-3.0-only", "Review any upstream license change before packaging"
    assert not manifest.get("scripts"), "Review newly added lifecycle scripts before packaging"
    lock = json.load(package.extractfile("package/npm-shrinkwrap.json"))
    assert lock["packages"][""]["version"] == args.version
    assert lock["packages"][""]["dependencies"] == manifest["dependencies"]
    for name in ("LICENSE", "NOTICE", "SOURCE.md", "LICENSES/Apache-2.0.txt"):
        assert package.getmember("package/" + name).isfile()
checksum = hashlib.sha256(archive).hexdigest()
formula = Path(__file__).resolve().parents[1] / "Formula/synauta.rb"
text = formula.read_text()
text, urls = re.subn(r'^  url "https://registry\.npmjs\.org/synauta/-/synauta-[^"]+\.tgz"$', f'  url "{url}"', text, flags=re.M)
text, hashes = re.subn(r'^  sha256 "[0-9a-f]{64}"$', f'  sha256 "{checksum}"', text, flags=re.M)
assert urls == hashes == 1, "Unexpected formula structure; no file was changed"
formula.write_text(text)
print(json.dumps({"version": args.version, "sha256": checksum, "node": manifest["engines"]["node"]}))
print("Review Node compatibility, README version/channel notes and both platform CI results before merging.")

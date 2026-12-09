#!/usr/bin/env python3
"""Describes how an .ipa is signed, as JSON, so builds from banane and from
Xcode can be compared (scripts/compare-signing.py).

For the app and each bundle inside it (app extensions, frameworks), in
signing order (innermost first): the code signing identifier, the signing
certificate, the team, the entitlements, and the embedded profile's name,
UUID and team. Uses `codesign` and `security`, so it runs on a Mac with
Xcode's tools and elsewhere with banane's.

Usage: scripts/signing-summary.py APP.ipa [OUT.json]
"""
import json
import os
import plistlib
import subprocess
import sys
import tempfile
import zipfile


def run(*cmd):
    return subprocess.run(cmd, capture_output=True, check=False)


def signature(bundle):
    out = run("codesign", "-dvv", bundle)
    info = {}
    for line in (out.stderr + out.stdout).decode(errors="replace").splitlines():
        key, _, value = line.partition("=")
        if key == "Identifier":
            info["identifier"] = value
        elif key == "Authority" and "authority" not in info:
            info["authority"] = value
        elif key == "TeamIdentifier":
            info["team"] = None if value == "not set" else value
        elif line.strip() == "Signature=adhoc":
            info["authority"] = "-"
    ent = run("codesign", "-d", "--entitlements", "-", "--xml", bundle).stdout
    start = ent.find(b"<?xml")
    info["entitlements"] = plistlib.loads(ent[start:]) if start >= 0 else {}
    return info


def profile(bundle):
    path = os.path.join(bundle, "embedded.mobileprovision")
    if not os.path.exists(path):
        return None
    out = run("security", "cms", "-D", "-i", path).stdout
    p = plistlib.loads(out)
    return {
        "name": p.get("Name"),
        "uuid": p.get("UUID"),
        "team": (p.get("TeamIdentifier") or [None])[0],
        "app_id": p.get("Entitlements", {}).get("application-identifier"),
    }


def bundles(app):
    """Nested bundles first, as they are signed."""
    found = []
    for sub in ("Frameworks", "PlugIns", "Extensions"):
        d = os.path.join(app, sub)
        if os.path.isdir(d):
            for name in sorted(os.listdir(d)):
                if name.endswith((".framework", ".appex", ".dylib")):
                    found.append(os.path.join(sub, name))
    return found + [""]


def summarize(ipa):
    with tempfile.TemporaryDirectory() as tmp:
        zipfile.ZipFile(ipa).extractall(tmp)
        payload = os.path.join(tmp, "Payload")
        app = os.path.join(payload, next(n for n in os.listdir(payload) if n.endswith(".app")))
        result = {"app": os.path.basename(app), "bundles": {}}
        for rel in bundles(app):
            path = os.path.join(app, rel) if rel else app
            entry = signature(path)
            prof = profile(path)
            if prof:
                entry["profile"] = prof
            result["bundles"][rel or "."] = entry
        return result


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    summary = json.dumps(summarize(sys.argv[1]), indent=2, sort_keys=True, default=str)
    if len(sys.argv) > 2:
        with open(sys.argv[2], "w") as f:
            f.write(summary + "\n")
    print(summary)


if __name__ == "__main__":
    main()

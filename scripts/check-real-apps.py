#!/usr/bin/env python3
"""Builds the real open-source apps in real/apps.json and ranks what failed.

Each app is cloned at its pinned commit (or generated, for Expo), prepared,
and archived for iphoneos with whatever `xcodebuild` is on PATH: banane's, or
Xcode's on a Mac. Failures are grouped into "missing" keys (an API, a module,
a symbol or a banane gap) and ranked by how many apps each one blocks, which
is the order to fix them in.

Usage:
  scripts/check-real-apps.py [--only NAME ...] [--work DIR] [--out DIR]

Writes <out>/<app>.log, <out>/results.json and <out>/report.md.
"""

import argparse
import collections
import json
import os
import pathlib
import re
import subprocess
import sys
import time

ROOT = pathlib.Path(__file__).resolve().parent.parent


def run(cmd, cwd, log, timeout=None, shell=False):
    log.write(f"\n$ {cmd if shell else ' '.join(map(str, cmd))}\n")
    log.flush()
    try:
        p = subprocess.run(cmd, cwd=cwd, stdout=log, stderr=subprocess.STDOUT,
                           timeout=timeout, shell=shell)
        return p.returncode
    except subprocess.TimeoutExpired:
        log.write("\n(timed out)\n")
        return 124


def fetch(app, work, log):
    """Returns the app's checkout, cloning or generating it if needed."""
    dest = work / app["name"]
    if app.get("generate") == "expo":
        if not (dest / "ios").exists():
            dest.mkdir(parents=True, exist_ok=True)
            e = app["expo"]
            name = "expoblank"
            if run(["npx", "--yes", f"create-expo-app@{e['create_expo_app']}", name,
                    "--template", e["template"]], dest.parent, log, 1800) != 0:
                return None
            # create-expo-app makes <work>/expoblank; keep it under the app's name.
            gen = dest.parent / name
            if gen != dest:
                for p in gen.iterdir():
                    p.rename(dest / p.name)
                gen.rmdir()
            if run(["npx", "--yes", "expo", "prebuild", "--platform", "ios", "--no-install"],
                   dest, log, 1800) != 0:
                return None
            if run(["pod", "install"], dest / "ios", log, 3600) != 0:
                return None
        return dest
    if not (dest / ".git").exists():
        dest.mkdir(parents=True, exist_ok=True)
        run(["git", "init", "-q"], dest, log)
        run(["git", "remote", "add", "origin", app["repo"]], dest, log)
    if run(["git", "fetch", "-q", "--depth", "1", "origin", app["commit"]], dest, log, 1800) != 0:
        return None
    run(["git", "checkout", "-q", "--force", app["commit"]], dest, log)
    run(["git", "clean", "-qfdx"], dest, log)
    for step in app.get("prepare", []):
        if run(step, dest, log, 3600, shell=True) != 0:
            return None
    return dest


# Compiler and linker messages, as a "missing" key. Most specific first.
PATTERNS = [
    (re.compile(r"no such module '([^']+)'"), lambda m: f"module {m[1]}"),
    (re.compile(r"module '([^']+)' has no member named '([^']+)'"), lambda m: f"{m[1]}.{m[2]}"),
    (re.compile(r"(?:value of )?type '(?:[A-Za-z_]+\.)?([^'<]+)(?:<[^']*>)?' has no member '([^']+)'"),
     lambda m: f"{m[1]}.{m[2]}"),
    (re.compile(r"cannot find (?:type )?'([^']+)' in scope"), lambda m: m[1]),
    (re.compile(r"unknown attribute '([^']+)'"), lambda m: f"@{m[1]}"),
    (re.compile(r"'([^']+)' file not found"), lambda m: f"header {m[1]}"),
    (re.compile(r"use of undeclared identifier '([^']+)'"), lambda m: m[1]),
    (re.compile(r"unknown type name '([^']+)'"), lambda m: m[1]),
    (re.compile(r"undefined symbol: (\S+)"), lambda m: f"symbol {m[1]}"),
]
GAP = re.compile(r"^banane: gap (\S+) (\S+) (\S+) (.*)$")
ERROR = re.compile(r"^(?P<loc>[^|\s][^:]*:\d+:\d+): error: (?P<msg>.*)$")


def classify(text):
    """The missing keys in a build log, with a count and an example each."""
    found = collections.Counter()
    examples = {}
    for line in text.splitlines():
        if (g := GAP.match(line)):
            key = f"gap {g[2]} {g[3]} {g[4]}"
        elif (e := ERROR.match(line)) or line.startswith(("ld64.lld: error:", "ld: error:")):
            msg = e["msg"] if e else line
            key = next((f(m) for p, f in PATTERNS if (m := p.search(msg))), None)
            if key is None:
                key = "other: " + re.sub(r"'[^']*'", "'…'", msg)[:120]
        else:
            continue
        found[key] += 1
        examples.setdefault(key, line.strip()[:300])
    return found, examples


def build(app, src, log):
    container = (["-workspace", app["workspace"]] if "workspace" in app
                 else ["-project", app["project"]])
    archive = src.parent / f"{app['name']}.xcarchive"
    cmd = ["xcodebuild", *container, "-scheme", app["scheme"], "-configuration", "Release",
           "-sdk", "iphoneos", "-destination", "generic/platform=iOS",
           "-archivePath", str(archive),
           "CODE_SIGN_IDENTITY=-", "CODE_SIGNING_REQUIRED=NO", "CODE_SIGNING_ALLOWED=NO",
           "archive"]
    return run(cmd, src, log, 7200) == 0


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--only", nargs="*", help="app names to build (default: all)")
    ap.add_argument("--work", type=pathlib.Path,
                    default=pathlib.Path(os.environ.get("XDG_CACHE_HOME", pathlib.Path.home() / ".cache"))
                    / "conformance-real")
    ap.add_argument("--out", type=pathlib.Path, default=ROOT / "real" / "out")
    args = ap.parse_args()

    apps = json.loads((ROOT / "real" / "apps.json").read_text())["apps"]
    if args.only:
        apps = [a for a in apps if a["name"] in args.only]
    args.work.mkdir(parents=True, exist_ok=True)
    args.out.mkdir(parents=True, exist_ok=True)

    results = []
    for app in apps:
        log_path = args.out / f"{app['name']}.log"
        start = time.time()
        with open(log_path, "w") as log:
            src = fetch(app, args.work, log)
            if src is None:
                status = "prepare-failed"
            else:
                status = "passed" if build(app, src, log) else "failed"
        found, examples = classify(log_path.read_text(errors="replace"))
        r = {"name": app["name"], "status": status, "seconds": round(time.time() - start),
             "missing": dict(found.most_common()), "examples": examples}
        results.append(r)
        print(f"{app['name']}: {status}, {len(found)} distinct problems", flush=True)

    (args.out / "results.json").write_text(json.dumps(results, indent=1) + "\n")
    (args.out / "report.md").write_text(report(results, apps))
    print(f"wrote {args.out / 'report.md'}")


def report(results, apps):
    covers = {a["name"]: a.get("covers", "") for a in apps}
    lines = ["# Real app results", "", "| App | Result | Problems | What it covers |",
             "| --- | --- | --- | --- |"]
    for r in results:
        lines.append(f"| {r['name']} | {r['status']} | {len(r['missing'])} | {covers[r['name']]} |")
    blocks = collections.defaultdict(set)
    total = collections.Counter()
    for r in results:
        for k, n in r["missing"].items():
            blocks[k].add(r["name"])
            total[k] += n
    ranked = sorted(blocks, key=lambda k: (-len(blocks[k]), -total[k], k))
    lines += ["", "## Missing, by apps blocked", "", "| Missing | Apps | Errors | Apps affected |",
              "| --- | --- | --- | --- |"]
    for k in ranked[:200]:
        lines.append(f"| `{k}` | {len(blocks[k])} | {total[k]} | {', '.join(sorted(blocks[k]))} |")
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    sys.exit(main())

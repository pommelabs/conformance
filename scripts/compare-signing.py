#!/usr/bin/env python3
"""Compares two signing summaries (scripts/signing-summary.py), such as one
from banane and one from Xcode for the same app, identity and profiles.
Prints each difference and exits 1 if there are any.

Usage: scripts/compare-signing.py EXPECTED.json ACTUAL.json
"""
import json
import sys


def flatten(value, prefix=""):
    if isinstance(value, dict):
        out = {}
        for k, v in value.items():
            out.update(flatten(v, f"{prefix}{k}/"))
        return out
    if isinstance(value, list):
        return {prefix.rstrip("/"): sorted(json.dumps(v, sort_keys=True) for v in value)}
    return {prefix.rstrip("/"): value}


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    expected, actual = (json.load(open(p)) for p in sys.argv[1:])
    a, b = flatten(expected), flatten(actual)
    diffs = []
    for key in sorted(set(a) | set(b)):
        if a.get(key) != b.get(key):
            diffs.append(f"{key}: expected {a.get(key)!r}, got {b.get(key)!r}")
    for d in diffs:
        print(d)
    if diffs:
        sys.exit(1)
    print("signing matches")


if __name__ == "__main__":
    main()

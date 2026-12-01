#!/usr/bin/env python3
"""Measures C/POSIX ABI facts of an iOS SDK without running anything.

    probe.py measure --clang CLANG --sdk DEVICE_SDK --sim-sdk SIM_SDK --out FILE.json
    probe.py diff REFERENCE.json OTHER.json
    probe.py --spec spec_apple measure ...   (frameworks, as Objective-C)

`measure` generates one C file from spec.py, compiles it to assembly for
arm64 iOS, arm64 simulator and x86_64 simulator, and reads every value back
from the data directives. Names a target lacks are recorded as missing
(each probe sits on its own line, so a compile error names the probe).

`diff` lists every value that differs, and names that one side lacks.

On a Mac with Xcode:

    python3 abi-probe/probe.py measure --clang "xcrun clang" \\
      --sdk "$(xcrun --sdk iphoneos --show-sdk-path)" \\
      --sim-sdk "$(xcrun --sdk iphonesimulator --show-sdk-path)" \\
      --out abi-probe/reference/xcode-27.2.json

Against cerise:

    python3 abi-probe/probe.py measure --clang clang \\
      --sdk ../cerise/sdk/iPhoneOS.sdk --sim-sdk ../cerise/sdk/iPhoneSimulator.sdk \\
      --out /tmp/cerise.json
    python3 abi-probe/probe.py diff abi-probe/reference/xcode-27.2.json /tmp/cerise.json

The output holds only numbers: sizes, offsets, constants and initializer
bytes. Nothing from the SDK's headers is copied.
"""
import argparse
import json
import os
import re
import shlex
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import importlib  # noqa: E402

spec = None  # set by main() from --spec

TARGETS = [
    ("arm64-apple-ios15.1", "sdk"),
    ("arm64-apple-ios15.1-simulator", "sim_sdk"),
    ("x86_64-apple-ios15.1-simulator", "sim_sdk"),
]

# _Generic codes for the C type a typedef or constant names.
CTYPES = ["other", "char", "signed char", "unsigned char", "short", "unsigned short",
          "int", "unsigned int", "long", "unsigned long", "long long",
          "unsigned long long", "_Bool", "float", "double", "long double", "void *",
          "__int128", "unsigned __int128"]
GENERIC = ("_Generic((X), char: 1, signed char: 2, unsigned char: 3, short: 4, "
           "unsigned short: 5, int: 6, unsigned int: 7, long: 8, unsigned long: 9, "
           "long long: 10, unsigned long long: 11, _Bool: 12, float: 13, double: 14, "
           "long double: 15, void *: 16, __int128: 17, unsigned __int128: 18, "
           "default: 0)")
# __builtin_classify_type results worth naming.
KINDS = {1: "integer", 2: "char", 4: "enum", 5: "pointer", 8: "real", 12: "struct",
         13: "union", 14: "array", 0: "void"}


def ctype(expr):
    return GENERIC.replace("X", expr)


def guard_name(h):
    return "HAVE_" + re.sub(r"[^A-Za-z0-9]", "_", h)


def lang():
    return getattr(spec, "LANG", "c")


def generate():
    """Returns (source, probes) where probes maps id -> (path, kind)."""
    headers = ["sys/types.h"]
    for h, _ in spec.TYPES + spec.CONSTS:
        if h not in headers:
            headers.append(h)
    for h, _, _ in spec.INITS:
        if h not in headers:
            headers.append(h)
    for h, _, _ in spec.EXPRS:
        if h not in headers:
            headers.append(h)
    for h, _ in spec.SYMS:
        if h not in headers:
            headers.append(h)
    header_of_type = {}
    for h, types in spec.TYPES:
        for t in types:
            header_of_type.setdefault(t, h)

    out = []
    for h in headers:
        g = guard_name(h)
        out.append(f"#if {g}\n#include <{h}>\n#endif")
    probes = []  # (path, kind, guard, expr or (type, init))

    def val(path, expr, g):
        probes.append((path, "value", g, expr))

    for h, types in spec.TYPES:
        g = guard_name(h)
        for t in types:
            lv = f"(*({t} *)0)"
            val(["types", t, "size"], f"sizeof({t})", g)
            val(["types", t, "align"], f"_Alignof({t})", g)
            val(["types", t, "kind"], f"__builtin_classify_type({lv})", g)
            val(["types", t, "ctype"], ctype(lv), g)
    for t, fields in spec.FIELDS:
        g = guard_name(header_of_type.get(t, "sys/types.h"))
        for f in fields:
            m = f"(((({t} *)0))->{f})"
            val(["fields", t, f, "offset"], f"__builtin_offsetof({t}, {f})", g)
            val(["fields", t, f, "size"], f"sizeof({m})", g)
            val(["fields", t, f, "ctype"], ctype(m), g)
    for h, names in spec.CONSTS:
        g = guard_name(h)
        for c in names:
            val(["consts", c, "value"], c, g)
            val(["consts", c, "ctype"], ctype(f"({c})"), g)
    for h, typ, init in spec.INITS:
        probes.append((["inits", init], "bytes", guard_name(h), (typ, init)))
    for h, name, expr in spec.EXPRS:
        val(["exprs", name], expr, guard_name(h))
    for h, expr in spec.SYMS:
        # The value is kept (so a variable is really read) unless the call
        # returns void; then the second form compiles instead.
        probes.append((["syms", expr], "syms", guard_name(h), expr))
        probes.append((["syms", expr], "symsv", guard_name(h), expr))

    first_line = sum(s.count("\n") + 1 for s in out) + 1
    body = []
    lines = {}
    for i, (path, kind, g, expr) in enumerate(probes):
        if kind == "value":
            text = (f"__attribute__((used)) const long long probe_{i} = "
                    f"(long long)(__INTPTR_TYPE__)({expr});")
        elif kind == "syms":
            text = (f"__attribute__((used)) void probe_{i}(void) "
                    f"{{ __auto_type __v = ({expr}); (void)__v; }}")
        elif kind == "symsv":
            text = (f"__attribute__((used)) void probe_{i}(void) "
                    f"{{ (void)({expr}); }}")
        else:
            typ, init = expr
            text = f"__attribute__((used)) const {typ} probe_{i} = {init};"
        body.append(f"#if {g}")
        body.append(text)
        body.append("#endif")
        lines[first_line + len(body) - 2] = i
    return out, body, probes, lines, headers


DIRECTIVES = {".quad": 8, ".long": 4, ".short": 2, ".byte": 1, ".8byte": 8,
              ".4byte": 4, ".2byte": 2}


def parse_syms(asm):
    """Returns {probe_N: sorted external symbols referenced} for functions.
    A symbol the assembly itself defines (a static inline function emitted
    at -O0) is marked "name (local)", so it is not mistaken for an export."""
    local = set(re.findall(r"^_?([A-Za-z_$][\w$]*):", asm, re.M))
    refs, cur = {}, None
    for raw in asm.splitlines():
        line = raw.split(";")[0].split("##")[0].strip()
        m = re.match(r"^_?(probe_\d+):$", line)
        if m:
            cur = m.group(1)
            refs[cur] = set()
            continue
        if cur is None:
            continue
        if line.startswith(".cfi_endproc"):
            cur = None
            continue
        for sym in re.findall(r"\b_([A-Za-z_$][\w$]*)(?:@[A-Z]+)?", line):
            if not sym.startswith("probe_") and not re.match(r"^_?LBB|^_?Ltmp", sym):
                refs[cur].add(sym + " (local)" if sym in local else sym)
    return {k: sorted(v) for k, v in refs.items()}


def parse_asm(asm):
    """Returns {symbol: bytes} for every probe_N data label."""
    data, cur = {}, None
    for raw in asm.splitlines():
        line = raw.split(";")[0].split("##")[0].strip()
        if not line:
            continue
        m = re.match(r"^_?(probe_\d+):$", line)
        if m:
            cur = m.group(1)
            data[cur] = bytearray()
            continue
        m = re.match(r"^\.zerofill\s+[^,]+,[^,]+,_?(probe_\d+),(\d+)", line)
        if m:
            data[m.group(1)] = bytearray(int(m.group(2)))
            continue
        if line.endswith(":") or line.startswith((".section", ".globl", ".p2align",
                                                    ".subsections_via", ".build_version",
                                                    ".private_extern", ".no_dead_strip",
                                                    ".text", ".const", ".data")):
            if line.endswith(":") or line.startswith((".section", ".text", ".const", ".data")):
                cur = None
            continue
        if cur is None:
            continue
        parts = line.split(None, 1)
        d = parts[0]
        if d in DIRECTIVES:
            size = DIRECTIVES[d]
            for v in parts[1].split(","):
                v = v.strip()
                n = int(v, 0) if re.match(r"^-?(0x[0-9a-fA-F]+|\d+)$", v) else None
                if n is None:
                    raise SystemExit(f"cannot read data directive: {raw}")
                data[cur] += (n % (1 << (8 * size))).to_bytes(size, "little")
        elif d in (".space", ".zero"):
            data[cur] += bytearray(int(parts[1].split(",")[0], 0))
        elif d in (".ascii", ".asciz"):
            s = parts[1].strip()[1:-1].encode().decode("unicode_escape").encode("latin-1")
            data[cur] += s + (b"\0" if d == ".asciz" else b"")
    return data


def usable_headers(clang, sdk, target, headers, workdir):
    """Headers that compile on their own (after sys/types.h) for this target."""
    ok = []
    cpath = os.path.join(workdir, "header.c")
    for h in headers:
        open(cpath, "w").write(f"#include <sys/types.h>\n#include <{h}>\n")
        cmd = shlex.split(clang) + ["-target", target, "-isysroot", sdk, "-std=gnu11",
                                    "-x", lang(), "-fsyntax-only", "-w", cpath]
        if h == "sys/types.h":
            open(cpath, "w").write("#include <sys/types.h>\n")
        if subprocess.run(cmd, capture_output=True).returncode == 0:
            ok.append(h)
    return ok


def compile_target(clang, sdk, target, head, body, lines, headers, workdir):
    ok = set(usable_headers(clang, sdk, target, headers, workdir))
    src_head = [f"#define {guard_name(h)} {1 if h in ok else 0}" for h in headers]
    src_head += head
    src_head = "\n".join(src_head).splitlines()
    lines = {ln + len(headers): i for ln, i in lines.items()}
    missing = set()
    for _ in range(40):
        text = list(body)
        for ln, i in lines.items():
            if i in missing:
                text[ln - (len(src_head) + 1)] = f"/* probe_{i} missing */"
        c = "\n".join(src_head) + "\n" + "\n".join(text) + "\n"
        cpath = os.path.join(workdir, "probe.c")
        spath = os.path.join(workdir, f"probe-{target}.s")
        open(cpath, "w").write(c)
        cmd = shlex.split(clang) + ["-target", target, "-isysroot", sdk, "-std=gnu11",
                                    "-x", lang(), "-O0", "-S", "-w", "-ferror-limit=0",
                                    cpath, "-o", spath]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode == 0:
            return open(spath).read(), missing
        new = set()
        other = []
        for m in re.finditer(r"^(.*?):(\d+):\d+: (?:fatal )?error: (.*)$", r.stderr, re.M):
            f, ln = m.group(1), int(m.group(2))
            if os.path.basename(f) == "probe.c" and ln in lines:
                new.add(lines[ln])
            else:
                other.append(m.group(0))
        if not new:
            sys.stderr.write(r.stderr[-4000:])
            raise SystemExit(f"{target}: compile failed outside the probes")
        missing |= new
    raise SystemExit(f"{target}: too many retries")


def measure(args):
    head, body, probes, lines, headers = generate()
    result = {}
    with tempfile.TemporaryDirectory() as work:
        for target, which in TARGETS:
            sdk = getattr(args, which)
            asm, missing = compile_target(args.clang, sdk, target, head, body, lines,
                                           headers, work)
            data = parse_asm(asm)
            funcs = parse_syms(asm)
            res = {"missing": []}
            for i, (path, kind, _, _) in enumerate(probes):
                key = f"probe_{i}"
                if kind in ("syms", "symsv"):
                    syms = res.setdefault("syms", {})
                    if i not in missing and key in funcs and path[1] not in syms:
                        syms[path[1]] = funcs[key]
                    continue
                if i in missing or key not in data:
                    res["missing"].append("/".join(path))
                    continue
                b = bytes(data[key])
                if kind == "value":
                    v = int.from_bytes(b[:8], "little", signed=True)
                    if path[-1] == "ctype":
                        v = CTYPES[v]
                    elif path[-1] == "kind":
                        v = KINDS.get(v, str(v))
                else:
                    v = b.hex()
                node = res
                for p in path[:-1]:
                    node = node.setdefault(p, {})
                node[path[-1]] = v
            for name, c in res.get("consts", {}).items():
                if c.get("ctype", "").startswith("unsigned") and c.get("value", 0) < 0:
                    c["value"] += 1 << 64
            res["missing"] += ["syms/" + e for h, e in spec.SYMS if e not in res.get("syms", {})]
            res["missing"] = sorted(set(res["missing"]))
            result[target] = res
            print(f"{target}: {len(probes) - len(missing)} of {len(probes)} probes",
                  file=sys.stderr)
    with open(args.out, "w") as f:
        json.dump(result, f, indent=1, sort_keys=True)
        f.write("\n")


def flatten(node, prefix=""):
    if isinstance(node, dict):
        for k, v in node.items():
            yield from flatten(v, f"{prefix}/{k}" if prefix else k)
    else:
        yield prefix, node


def diff(args):
    a, b = json.load(open(args.reference)), json.load(open(args.other))
    bad = 0
    for target in a:
        fa = {k: v for k, v in flatten(a[target]) if not k.startswith("missing")}
        fb = {k: v for k, v in flatten(b.get(target, {})) if not k.startswith("missing")}
        for k in sorted(fa):
            if k not in fb:
                if not args.only_mismatches:
                    print(f"{target}: missing {k} (reference {fa[k]})")
                    bad += 1
            elif fa[k] != fb[k]:
                print(f"{target}: {k}: reference {fa[k]}, got {fb[k]}")
                bad += 1
        for k in sorted(set(fb) - set(fa)):
            print(f"{target}: extra {k} = {fb[k]}")
    print(f"{bad} differences", file=sys.stderr)
    sys.exit(1 if bad else 0)


def main():
    global spec
    ap = argparse.ArgumentParser()
    ap.add_argument("--spec", default="spec",
                    help="spec module: spec (C and POSIX) or spec_apple (frameworks)")
    sub = ap.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("measure")
    m.add_argument("--clang", required=True)
    m.add_argument("--sdk", required=True)
    m.add_argument("--sim-sdk", required=True)
    m.add_argument("--out", required=True)
    d = sub.add_parser("diff")
    d.add_argument("reference")
    d.add_argument("other")
    d.add_argument("--only-mismatches", action="store_true",
                   help="ignore names the other side lacks")
    args = ap.parse_args()
    spec = importlib.import_module(args.spec)
    (measure if args.cmd == "measure" else diff)(args)


if __name__ == "__main__":
    main()

#!/bin/sh
# Fetches UTM SE's prebuilt dependencies into the upstream checkout (the
# current directory), as UTM's Documentation/iOSDevelopment.md says to: the
# Sysroot-ios-tci-arm64 artifact of UTM's own GitHub Actions run for the
# pinned tag. It holds QEMU built with its TCI interpreter (no JIT), glib,
# SPICE, gstreamer and the rest as frameworks: a 483 MB download, 3.1 GB
# unpacked into sysroot-ios-tci-arm64/, where the project's SYSROOT_DIR
# points.
#
# Needs `gh` signed in (GitHub only serves artifacts to signed-in users, so in
# GitHub Actions set GH_TOKEN). Artifacts expire 90 days after the run; after
# that, build the same sysroot on a Mac with UTM's
# `./scripts/build_dependencies.sh -p ios-tci -a arm64` (hours, see
# Documentation/iOSDevelopment.md) and set UTM_SYSROOT to its tarball.
set -eu
run=${UTM_SYSROOT_RUN:-44272292460}   # UTM's "Build" run for tag v5.0.9-2
[ -d sysroot-ios-tci-arm64 ] && exit 0
if [ -n "${UTM_SYSROOT:-}" ]; then
  tar xzf "$UTM_SYSROOT"
  exit 0
fi
tmp=$(mktemp -d)
gh run download "$run" -R utmapp/UTM -n Sysroot-ios-tci-arm64 -D "$tmp"
tar xzf "$tmp/sysroot.tgz"
rm -rf "$tmp"
[ -d sysroot-ios-tci-arm64 ] || { echo "prepare.sh: the artifact had no sysroot-ios-tci-arm64/" >&2; exit 1; }

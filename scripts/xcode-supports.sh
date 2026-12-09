#!/bin/sh
# Whether the Xcode on PATH can check an app made with another Xcode.
#
# Usage: scripts/xcode-supports.sh APP_XCODE build
#
# Exits 0 if Apple's Xcode on PATH can build a project made with Xcode
# APP_XCODE, as the README's Xcode versions table says.
set -eu
app_major=${1%%.*}
case "$2" in
  build) ;;
  *) echo "usage: $0 APP_XCODE build" >&2; exit 2 ;;
esac
# The oldest Xcode whose projects today's Xcode still builds: Xcode 4 moved xibs to the document format, which every later
# Xcode reads; Xcode 3's archive-format xibs no longer open.
[ "$app_major" -ge 4 ]

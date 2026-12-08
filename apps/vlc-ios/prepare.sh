#!/bin/sh
# Installs VLC for iOS's pods in the upstream checkout (the current
# directory), as its README says to before opening VLC.xcworkspace. The
# Podfile pins its git pods to commits and Podfile.lock pins the rest.
set -eu
# CocoaPods fails on paths in a non-UTF-8 locale.
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
pod install

#!/bin/sh
# Writes FreeDOS.utm, a UTM virtual machine that boots the FreeDOS 1.4
# LiveCD: an i386 PC (QEMU backend, one CPU, 64 MB, VGA, PS/2) with the CD on
# IDE. Copy FreeDOS.utm into UTM SE's Documents (on pomme, the app's data
# container) and it shows in UTM's list of VMs.
#
# Usage: make-freedos-vm.sh OUT_DIR [FD14LIVE.iso]
#
# Without an ISO it downloads FreeDOS's FD14-LiveCD.zip (281 MB) from
# ibiblio, checks it against the SHA-256 in FreeDOS's verify.txt and takes
# FD14LIVE.iso out of it. The ISO goes in the bundle's Data/ folder, which
# UTM resolves ImageName against.
set -eu
out=$1
iso=${2:-}
vm="$out/FreeDOS.utm"
mkdir -p "$vm/Data"
if [ -z "$iso" ]; then
  url=https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/distributions/1.4/FD14-LiveCD.zip
  sha256=2020ff6bb681967fd6eff8f51ad2e5cd5ab4421165948cef4246e4f7fcaf6339
  tmp=$(mktemp -d)
  curl -sSfL -o "$tmp/FD14-LiveCD.zip" "$url"
  got=$(python3 -c "import hashlib,sys; print(hashlib.sha256(open(sys.argv[1],'rb').read()).hexdigest())" "$tmp/FD14-LiveCD.zip")
  [ "$got" = "$sha256" ] || { echo "make-freedos-vm.sh: FD14-LiveCD.zip has SHA-256 $got, expected $sha256" >&2; exit 1; }
  python3 -c "import sys,zipfile; open(sys.argv[2],'wb').write(zipfile.ZipFile(sys.argv[1]).read('FD14LIVE.iso'))" \
    "$tmp/FD14-LiveCD.zip" "$vm/Data/FD14LIVE.iso"
  rm -rf "$tmp"
else
  cp "$iso" "$vm/Data/FD14LIVE.iso"
fi
cat > "$vm/config.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>Backend</key><string>QEMU</string>
	<key>ConfigurationVersion</key><integer>4</integer>
	<key>Information</key>
	<dict>
		<key>Name</key><string>FreeDOS</string>
		<key>Icon</key><string>msdos</string>
		<key>IconCustom</key><false/>
		<key>UUID</key><string>5F0D0514-0000-4000-8000-46524545444F</string>
	</dict>
	<key>System</key>
	<dict>
		<key>Architecture</key><string>i386</string>
		<key>Target</key><string>pc</string>
		<key>CPU</key><string>default</string>
		<key>CPUFlagsAdd</key><array/>
		<key>CPUFlagsRemove</key><array/>
		<key>CPUCount</key><integer>1</integer>
		<key>ForceMulticore</key><false/>
		<key>MemorySize</key><integer>64</integer>
		<key>JITCacheSize</key><integer>0</integer>
	</dict>
	<key>QEMU</key>
	<dict>
		<key>DebugLog</key><true/>
		<key>UEFIBoot</key><false/>
		<key>RNGDevice</key><false/>
		<key>BalloonDevice</key><false/>
		<key>TPMDevice</key><false/>
		<key>Hypervisor</key><false/>
		<key>TSO</key><false/>
		<key>RTCLocalTime</key><true/>
		<key>PS2Controller</key><true/>
		<key>AdditionalArguments</key><array/>
	</dict>
	<key>Input</key>
	<dict>
		<key>UsbBusSupport</key><string>Disabled</string>
		<key>UsbSharing</key><false/>
		<key>MaximumUsbShare</key><integer>3</integer>
	</dict>
	<key>Sharing</key>
	<dict>
		<key>DirectoryShareMode</key><string>None</string>
		<key>DirectoryShareReadOnly</key><false/>
		<key>ClipboardSharing</key><false/>
	</dict>
	<key>Display</key>
	<array>
		<dict>
			<key>Hardware</key><string>VGA</string>
			<key>DynamicResolution</key><false/>
			<key>UpscalingFilter</key><string>Nearest</string>
			<key>DownscalingFilter</key><string>Linear</string>
			<key>NativeResolution</key><false/>
		</dict>
	</array>
	<key>Drive</key>
	<array>
		<dict>
			<key>ImageName</key><string>FD14LIVE.iso</string>
			<key>ImageType</key><string>CD</string>
			<key>Interface</key><string>IDE</string>
			<key>InterfaceVersion</key><integer>0</integer>
			<key>Identifier</key><string>5F0D0514-0000-4000-8000-000000000001</string>
			<key>ReadOnly</key><true/>
		</dict>
	</array>
	<key>Network</key><array/>
	<key>Serial</key><array/>
	<key>Sound</key><array/>
</dict>
</plist>
PLIST
python3 -c "import plistlib,sys; plistlib.load(open(sys.argv[1],'rb'))" "$vm/config.plist"
echo "$vm"

# Lets fastlane drive an Xcode-compatible toolchain off macOS (banane on
# Linux or Windows), the way scripts/expo-scan-modules-off-macos.cjs lets
# Expo's tools run there.
#
# fastlane looks for Xcode only on macOS: off it, FastlaneCore's
# xcode_version is nil and every action that checks the Xcode version
# (install_provisioning_profile, gym) stops with "Unable to locate Xcode".
# This answers both from whatever `xcodebuild` and `xcode-select` are on
# PATH, as fastlane does on a Mac. Nothing else changes: fastlane still
# knows it isn't on macOS (match, for one, still skips the keychain).
#
# Loaded by signing/fastlane/Fastfile when not on macOS.

require "fastlane_core"

module FastlaneCore
  module Helper
    class << self
      def xcode_path
        path = `xcode-select -p 2>/dev/null`.strip
        path.empty? ? "" : "#{path}/"
      end

      def xcode_version
        return @banane_xcode_version if @banane_xcode_version

        line = `xcodebuild -version 2>/dev/null`.lines.first.to_s
        @banane_xcode_version = line.split(" ")[1]
      end
    end
  end
end

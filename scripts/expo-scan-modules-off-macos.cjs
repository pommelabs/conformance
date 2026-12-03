// Preloaded (NODE_OPTIONS) into Node during Expo app builds off macOS.
// expo-modules-autolinking's `generate-modules-provider`, which the
// "[Expo] Configure project" build phase runs, skips its @ExpoModule class
// scan unless the platform is darwin ("The scanner is a macOS binary"),
// though expo-modules-macros ships the scanner for Linux and Windows too.
// The build then fails: expo-modules-core has @ExpoModule classes in its
// sources and declares none. So that command sees darwin, but the scanner
// is still the one built for the real platform.
if (process.argv.includes("generate-modules-provider")) {
  const Module = require("module");
  const realPlatform = process.platform;
  const setPlatform = (value) =>
    Object.defineProperty(process, "platform", { value, configurable: true });

  const load = Module._load;
  Module._load = function (...args) {
    const exports = load.apply(this, args);
    if (
      exports &&
      typeof exports.scanModules === "function" &&
      typeof exports.getScannerBinaryPath === "function" &&
      !exports.scanModules.offMacOS
    ) {
      const scanModules = exports.scanModules;
      exports.scanModules = (paths, options = {}) => {
        setPlatform(realPlatform);
        let binaryPath;
        try {
          binaryPath = exports.getScannerBinaryPath();
        } finally {
          setPlatform("darwin");
        }
        return scanModules(paths, { binaryPath, ...options });
      };
      exports.scanModules.offMacOS = true;
    }
    return exports;
  };

  setPlatform("darwin");
}

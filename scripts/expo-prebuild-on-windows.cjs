// Preloaded into `expo prebuild` on Windows. Expo's CLI skips the iOS
// project on Windows ("Run npx expo prebuild again from macOS or Linux"),
// though writing it needs nothing from either. This hides the check by
// reporting another platform once Node has picked its Windows path module.
Object.defineProperty(process, "platform", { value: "linux" });

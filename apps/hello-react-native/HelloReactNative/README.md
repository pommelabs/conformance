# HelloReactNative

The React Native 0.88.1 app template (`npx @react-native-community/cli init
HelloReactNative --version 0.88.1`, plus `react-native-safe-area-context`), converted
to Swift Package Manager with `npx react-native spm add --deintegrate`. The
bundle identifier is changed to `dev.pommelabs.conformance.HelloReactNative`; nothing
else is edited. The `Podfile` is what `--deintegrate` leaves behind: CocoaPods
isn't used, but the React Native CLI looks for it to find the iOS project.

`node_modules/` and `ios/build/` (React Native's prebuilt xcframeworks,
codegen and autolinking packages) are not committed. Recreate them before
building:

```sh
npm ci
npx react-native spm update --yes   # on Linux, needs banane's plutil on PATH
```

`scripts/check-app.sh apps/hello-react-native` does this for you. On Linux it also sets
`HERMES_CLI_PATH` to the Linux `hermesc`.

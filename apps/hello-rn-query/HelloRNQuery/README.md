# HelloRNQuery

The React Native 0.88.1 app template (`npx @react-native-community/cli init
HelloRNQuery --version 0.88.1`, plus `react-native-safe-area-context`), converted
to Swift Package Manager with `npx react-native spm add --deintegrate`. The
native side is hello-rn's, renamed (bundle identifier
`dev.pommelabs.conformance.HelloRNQuery`). The JavaScript side replaces the
template screen with `App.tsx`: TanStack Query (`@tanstack/react-query`) fetches
three quotes from `https://dummyjson.com/quotes?limit=3&delay=1500`, a free API
that needs no key, with `fetch` (NSURLSession on iOS). While the server waits,
the screen shows a spinner and a timer that counts every 100 ms, so a request
that blocked the JavaScript thread would show up as a stalled count. The
template's `@react-native/new-app-screen` and its Jest test are removed. The `Podfile` is what `--deintegrate` leaves behind: CocoaPods
isn't used, but the React Native CLI looks for it to find the iOS project.

`node_modules/` and `ios/build/` (React Native's prebuilt xcframeworks,
codegen and autolinking packages) are not committed. Recreate them before
building:

```sh
npm ci
npx react-native spm update --yes   # on Linux, needs banane's plutil on PATH
```

`scripts/check-app.sh apps/hello-rn-query` does this for you. On Linux it also sets
`HERMES_CLI_PATH` to the Linux `hermesc`.

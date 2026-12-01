# Probe results 3: HelloAssets.app built entirely by banane (simulator)

Input: `../HelloAssets-banane-simulator.zip` (conformance e1ac7d2). It holds
an arm64 binary for the simulator platform (platform 7, minos 15.0, sdk 27.2)
plus banane's Assets.car, app icons and LaunchScreen.storyboardc. I signed it
ad hoc with `codesign -s - --force --deep` and ran it on an iPhone 17
simulator with iOS 27.2.

| Check | Result |
|---|---|
| Install | OK |
| Launch (`simctl launch --console-pty`) | OK, still running about 7 s after launch |
| Launch screen | SpringBoard built its launch snapshots from `LaunchScreen` (type Storyboard). `launch-transition.png` catches the opening animation: yellow BrandColor background with the logo |
| App after launch | yellow background, brown circle logo, "Hello, assets" (`app-after-launch.png`) |
| Home screen icon | shown, brown circle on yellow (`home.png`) |
| Crash reports | none |
| App process log | no error or fault entries; no "Could not load NIB" or "unknown class" |

Files:

- `launch.mp4`: screen recording of about 4 s around the launch.
- `launch-transition.png`: screenshot taken during the opening animation.
- `app-after-launch.png` and `home.png`.
- `app-process-log.txt`: the app process's log at Default level and above
  (277 lines; home directory paths replaced with `~`). The console pty
  printed nothing beyond the pid.

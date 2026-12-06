# Firefox for iOS: iOS Simulator reference screenshots

- App: Firefox for iOS 162.0 (Fennec scheme, Debug build, tag `firefox-v162.0`)
- Xcode 27.2 (27B52), iOS 27.2 simulator runtime (24B8117)
- Device: iPhone 16 Pro, 402x874 pt at 3x
- Appearance: light mode, locale en_US

These were taken by hand with `xcrun simctl io screenshot`, after real taps in
the Simulator, not by `scripts/capture-simulator.sh`. Reaching them takes a
swipe as well as taps, which `screens.json` can't describe yet, so this app has
no `screens.json` and pomme's visual check doesn't score it. The VPN sheet and
the survey banner were closed before `webpage.png`.

| File | Screen |
| --- | --- |
| `launch.png` | Launch |
| `homepage.png` | Homepage |
| `tab-tray.png` | Tab tray |
| `settings.png` | Settings (the toolbar's menu, then Settings) |
| `webpage.png` | A web page |

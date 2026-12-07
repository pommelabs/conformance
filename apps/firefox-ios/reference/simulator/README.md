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

## Scripted screens

The status bar was overridden to 9:41, full signal and full battery.

Each screen below was taken from a fresh install: the app was uninstalled and
installed again (`xcrun simctl uninstall` / `install`), so first-run onboarding
shows. The steps were driven by an XCUITest, and each tap was made on the
element's centre, which is the point given here. Points are in the 402x874
screen, top-left origin.

All of them start with the same onboarding steps, written **P** below:

1. Launch, wait 3 s.
2. Tap 201,726 (**Continue** on the Terms of Use screen), wait 2 s.
3. Tap 352,99 (**Skip** on the Set as Default Browser card), wait 3 s. This is
   the homepage.

Some also load a site, written **L(site)**:

1. **P**, then tap 209,762 (the address bar), wait 4 s. A "Search With Google
   Lens" hint shows above the bar.
2. Tap 365,431 (the hint's close button), wait 1 s.
3. Type the site one character at a time, then press Return. Wait 10 s.
4. The "Try Firefox's Built-In VPN" sheet is up. Tap 44,310 (its close
   button, top left of the sheet), wait 3 s.

The driver's first keystroke after the bar gained focus was often dropped
("xample.com"), so it cleared the bar (the × at 301,541) and typed the text
again. The screen it ends on is the same. No survey banner showed after any
of these page loads, so none had to be closed.

| File | Screen | Steps |
| --- | --- | --- |
| `search-empty.png` | The address bar focused on the homepage, before typing, with the Google Lens hint | **P**; tap 209,762; wait 4 s |
| `search-suggestions.png` | Search suggestions for "exam" | `search-empty`'s steps; tap 365,431 (close the hint); wait 1 s; type `exam`; wait 3 s |
| `vpn-sheet.png` | The "Try Firefox's Built-In VPN" sheet over example.com | **L(example.com)** up to step 3 (before closing the sheet). It closes with the × at 44,310; a downward swipe wasn't tried |
| `webpage-scrolled.png` | example.com scrolled, with the toolbar collapsed to a small address pill | **L(example.com)**; swipe 200,500 → 200,380; wait 2 s |
| `menu-homepage.png` | The toolbar's … menu on the homepage, with the "Make Firefox your default" banner | **P**; tap 282,816 (…); wait 3 s |
| `menu-webpage.png` | The … menu on example.com | **L(example.com)**; tap 282,816; wait 3 s |
| `settings-browsing.png` | Settings → Browsing | **P**; tap 282,816; wait 3 s; tap 201,796 (Settings); wait 3 s; tap 201,500 (Browsing); wait 3 s |
| `settings-search.png` | Settings → Search | As Browsing, but tap 58,552 (Search) |
| `settings-appearance.png` | Settings → Appearance | As Browsing, but tap 77,708 (Appearance) |
| `tab-tray-private.png` | The tab tray switched to Private | **P**; tap 362,816 (tabs); wait 3 s; tap 122,750 (Private); wait 3 s |
| `new-tab.png` | A new tab: the homepage with the address bar focused, the keyboard up, and the "Help us make Firefox better" survey prompt | **L(example.com)**; tap 201,816 (+ in the toolbar); wait 4 s |
| `bookmarks.png` | Bookmarks, from the … menu | **P**; tap 282,816; wait 3 s; tap 68,656 (Bookmarks); wait 3 s |
| `history.png` | History, from the … menu | **P**; tap 282,816; wait 3 s; tap 157,656 (History); wait 3 s |
| `google-consent.png` | google.com's cookie consent dialog | **L(google.com)** |
| `google.png` | google.com after rejecting cookies | `google-consent`'s steps; tap 201,604 (**Meer lezen**, "read more") three times, 2 s apart, until the buttons show; tap 201,524 (**Alles afwijzen**, "reject all"); wait 6 s |
| `wikipedia.png` | wikipedia.org | **L(wikipedia.org)** |
| `back-hint.png` | The back-history hint popover after tapping Back on example.com | **L(example.com)**; tap 41,816 (Back); wait 1 s; tap 121,816 (Forward); wait 3 s; tap 371,634 (close the "Help us make Firefox better" survey prompt); wait 2 s; tap 41,816 (Back); wait 1 s; tap 121,816 (Forward); wait 3 s. Firefox shows the hint on the second of two back/forward taps within 5 s, and not while the survey prompt is up, so a single Back tap is not enough |

The Mac that took these is in the Netherlands, so web content follows that
location even though the device is set to en_US. Google's consent dialog and
page are in Dutch, and the "exam" suggestions are Dutch. Suggestions, Google's
trending searches and Wikipedia's article counts come live from the network
and change over time.

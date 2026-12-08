# VLC for iOS: iOS Simulator reference screenshots

- App: VLC for iOS 4.0.0 (735), VLC-iOS-no-watch scheme, Debug build of
  vlc-ios `254b7bf4`
- Xcode 27.2 (27B52), iOS 27.2 simulator runtime (24B8117)
- Device: iPhone 17 Pro, 402x874 pt at 3x, light mode, locale en_US, status
  bar at 9:41

Taken with `scripts/capture-simulator.sh apps/vlc-ios` from `screens.json`
(the Debug build was passed in with `APP=`). Each screen starts from a fresh
install with `make-media.sh`'s files in Documents, so the first launch's
"File Sync" sheet shows every time and is closed with **Done** (350,100).
Two captures, the second while a build loaded the Mac, matched pixel for
pixel on 21 screens once the screens waited 4.5 s for VLC to launch;
`onboarding` differed by 0.01% of the screen.

| File | Screen | Steps after Done |
| --- | --- | --- |
| `onboarding.png` | First launch: the "File Sync" sheet | none (before Done) |
| `video.png` | Video library, grid | none |
| `video-empty.png` | Video library with nothing in Documents | none |
| `view-options.png` | The display and sort menu | View Options (252,84) |
| `video-list.png` | Video library as a list | View Options, then List (172,226) |
| `more-menu.png` | The … menu (Select, Add External Folder) | More (307,84) |
| `app-menu.png` | The cone menu (About, Documentation, Donate, Settings) | cone (38,84) |
| `settings.png` | Settings | cone, then Settings (110,276) |
| `settings-appearance.png` | The Theme menu in Settings | as Settings, then Theme's value (281,269) |
| `about.png` | About VLC | cone, then About VLC (110,93) |
| `audio-artists.png` | Audio, Artists | Audio tab (125,822) |
| `audio-albums.png` | Audio, Albums | Audio tab, then Albums (118,139) |
| `album.png` | The Night Signals album | as Albums, then the first album (104,265) |
| `audio-songs.png` | Audio, Songs | Audio tab, then Songs (202,139) |
| `playlists.png` | Playlists, empty | Playlists tab (200,822) |
| `browse.png` | Browse | Browse tab (270,822) |
| `on-air.png` | On Air | On Air tab (338,822) |
| `search.png` | Search, before typing | Search (364,84) |
| `search-results.png` | Search for "Co" | Search, then type `Co` |
| `video-player.png` | The video player, paused, controls showing | Color Bars (100,180), then pause (201,437) |
| `audio-player.png` | The audio player, paused | Songs, Concert A (150,250), then pause (201,791) |
| `mini-player.png` | The mini player over Songs, paused | Songs, Concert A, minimize (40,94), then pause (301,759) |

Masked, besides the status bar and home indicator:

- `browse`: the Local Network row, which lists the SMB servers on the
  Mac's network.
- `search` and `search-results`: the keyboard. The first time a Simulator
  shows the keyboard it also shows a "slide to type" tip.
- `video-player`: the video and the time slider (where it paused varies
  by a frame or a second).
- `audio-player`: the time slider and times.
- `mini-player`: the title, which scrolls, and the progress line.

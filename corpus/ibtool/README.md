# ibtool corpus

Storyboards written by us to pin down what `ibtool --compile` produces, one
feature group per file. `reference/xcode-<version>/` holds Xcode's compiled
output for each (`<Name>.storyboardc/`), made on a Mac with:

    xcrun ibtool --errors --warnings --notices --module Corpus \
      --target-device iphone --target-device ipad \
      --minimum-deployment-target 15.0 \
      --output-format human-readable-text \
      --compile reference/xcode-<version>/<Name>.storyboardc <Name>.storyboard

- `Labels.storyboard`: labels (system and bold fonts, sRGB and system
  colours, alignment, line count), constraints with constants, multipliers,
  relations and the safe area.
- `Splash.storyboard`: an Expo-style splash screen: storyboard identifier,
  full-size image view, named colour background, constraints written with an
  implicit first item.
- `Main.storyboard`: a custom view controller class with an outlet, a plain
  view with width/height constraints and a priority.

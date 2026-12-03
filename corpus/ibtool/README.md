# ibtool corpus

Storyboards written by us to pin down what `ibtool --compile` produces, one
feature group per file. `reference/xcode-<version>/` holds Xcode's compiled
output for each (`<Name>.storyboardc/`), made on a Mac with `make-references.sh`, which runs:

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

The `.xib` files (compiled to `<Name>.nib`; `make-references.sh` compiles
everything):

- `Owner.xib`: a File's Owner with a custom class and outlets, a top-level
  view with a label, custom view classes with and without a module.
- `Buttons.xib`: system and custom buttons, per-state titles, images and
  title colours, insets, actions for two events, an outlet collection, and
  `UIButton.Configuration` (filled, plain with an image).
- `Controls.xib`: text fields (placeholder, border styles, text input
  traits), a segmented control, a progress view, activity indicators, a text
  view and a switch.
- `Containers.xib`: a stack view with arranged labels, a scroll view with
  content and frame layout guides, a visual effect view with a blur.
- `Cells.xib`: top-level table view and collection view cells with custom
  classes, reuse identifiers and outlets; a table view and a collection view
  with a flow layout.

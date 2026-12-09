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
- `Text.xib`: every Dynamic Type text style, system font weights, italic
  and named (Courier New) fonts, Display P3, calibrated RGB and white
  colours, system colours, and label options (lines, line breaks, scaling,
  shadows, priorities).
- `Inputs.xib`: text fields with smart-typing traits, keyboard and return
  key types, clear button modes; buttons that are disabled, tagged, use
  system symbol images per state, edge insets and configurations with title
  fonts; a white large activity indicator; blurs in seven styles.
- `Lists.xib`: plain and grouped table views (row and section heights,
  separator colour and style, self-sizing), scroll view options (paging,
  bouncing, indicators, keyboard dismissal), a horizontal flow layout with
  spacing, a collection view cell with constraints and a custom size, a
  table view cell with a selection style, design-time user guides.
- `Extras.xib`: a File's Owner outlet to a constraint, a button state with a
  title shadow colour, a flow layout with header and footer reference sizes,
  a collection view cell whose constraints join its subviews, the cell and
  its safe area, with an outlet to one of them.
- `Web.xib`: a `UIWebView` with a tag and background colour, an animating
  activity indicator with a colour, and a collection view cell whose
  id-less content view has no safe area guide, with constraints to the cell.

- `Bars.xib`: sliders (default, and disabled, not continuous, with a range
  and track and thumb colours, with actions for two events) and toolbars
  (empty; black with system, flexible and fixed space, titled, done and
  disabled bar button items, with actions and outlets; one with bordered and
  plain image items, a plain system item and a tagged item).

- `Pages.xib`: standalone navigation bars (a navigation item with a titled
  bar button item and an action; black with a tint, a prompt and system left
  and right items; opaque with two stacked items) and page controls (default
  with an action; hiding for a single page, deferring display, on a current
  page, with a background colour; tagged, with indicator tint colours), as in
  iPhone OS 3 apps' views.
- `Window.xib` and `Tabs.xib`: an iPhone OS 3 style `MainWindow`: an
  application File's Owner whose delegate is a top-level custom object,
  with outlets to a window, a view controller loaded from another nib, a
  navigation controller with a black bar and a root view controller with a
  navigation item, or a tab bar controller with three view controllers (one
  with a view, one from another nib, one empty) and their tab bar items.

- `Maps.xib`: MapKit map views (standard with a delegate outlet; hybrid
  showing the user's location with zooming and scrolling off; satellite and
  not opaque) and the system button types iPhone OS 3 apps used: info light
  and dark, detail disclosure and contact add (with a font, title colour and
  an action).

`Navigation.storyboard`: a navigation controller presented as a form sheet,
with a root view controller relationship segue, a navigation item with a
system bar button item and an action, and a Display P3 background.

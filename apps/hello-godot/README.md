# hello-godot

A one-screen Godot 4.7 game for banane's conformance tests: a label and a
button that counts taps, in GDScript, with the Mobile renderer.

Godot's iOS export writes an Xcode project (`ios/HelloGodot.xcodeproj`) next to
prebuilt engine libraries, so neither is committed. `scripts/check-app.sh`
exports it first:

```sh
godot --headless --path . --import
godot --headless --path . --export-release iOS ios/HelloGodot.ipa
```

On Linux and Windows Godot can't build the `.ipa` itself, so it stops at the
Xcode project (`application/export_project_only`), which banane then builds.
The export needs Godot's iOS export template (`ios.zip` from the 4.7.2 export
templates) installed in Godot's `export_templates/4.7.2.stable` folder.

`application/app_store_team_id` is a placeholder: Godot requires one to
export, and the build is signed ad hoc.

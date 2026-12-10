# BSW: Data Cycle (Godot 4.3)

Native Android port of the HTML prototype. GDScript only, Compatibility renderer, portrait 1080x1920.

## Open and run
1. Godot 4.3 or newer: Import, pick `godot/project.godot`.
2. Press F5. On desktop it runs in a 540x960 window.
3. Optional: drop `JetBrainsMono-Regular.ttf` into `res://fonts/` for the intended look. Without it, a system monospace font is used.

## Export to Android
1. Editor, Manage Export Templates, download for your version.
2. Editor Settings, Export, Android: set Java SDK path (JDK 17), Android SDK path, debug keystore.
3. Project, Install Android Build Template (once).
4. Project, Export, Add, Android. Package: `com.soff.bswdatacycle`. Orientation portrait. Min SDK 24. Arm64 on.
5. Enable USB debugging on the phone, plug in, press the one-click deploy icon top right.
6. Release builds: make your own keystore, never commit it.

## Save
`user://save.json` (plus `backup.json`). Export/Import codes (`BSWDC1:` + base64 JSON) are the same format as the HTML version, so saves move between the two.

## Tuning
All numbers live in `scripts/balance.gd`, colours in `scripts/palette.gd`, process names and costs in `scripts/processes.gd`.

## Status
Written without a Godot binary to compile against. If the editor reports a script error, copy the message and fix that line.

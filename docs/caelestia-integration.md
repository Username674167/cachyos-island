# Caelestia integration

Caelestia's Quickshell config already exports `Players.active`, an MPRIS player. To integrate:

1. Copy `src/Island.qml` into `~/.config/quickshell/caelestia/modules/island/Island.qml`.
2. In `shell.qml`, add `import "modules/island"` and instantiate `Island {}` inside `ShellRoot`.
3. Run `qmllint` on both QML files, then reload/restart the Caelestia Quickshell process.

The island sits in the top layer and does not reserve panel space. If your bar occupies the top center, adjust `margins.top` in the module. No Caelestia source files need to be modified beyond the root import and instance.

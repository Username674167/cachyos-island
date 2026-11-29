# CachyOS Island

Apple-inspired floating media island for CachyOS, Hyprland and Quickshell. It reads playback metadata and controls the active MPRIS player (including Spotify).

## Features

- Floating top-center island with album art, title, artist and playback state.
- Expandable player with play/pause, previous/next and seek bar.
- Elapsed and total time, shuffle and repeat controls when the player supports them.
- Uses standard MPRIS, so other compatible media players work too.
- No Spotify API token, network service or additional daemon required.

## Requirements

- Quickshell with `Quickshell.Services.Mpris` and the Wayland layer-shell plugin.
- A Wayland compositor; the included example targets Hyprland.
- A media player exporting MPRIS. Spotify on Linux normally does this while running.

## Install into an existing Quickshell configuration

Copy `src/Island.qml` into a module directory in the configuration and instantiate `Island {}` from its root `ShellRoot`. The import `qs.services` must provide a singleton named `Players` with an `active` MPRIS player. Caelestia already provides this singleton; see `docs/caelestia-integration.md`.

For a standalone shell, adapt the short `Players` singleton in `src/qs/services/Players.qml` to your shell's QML module layout. Avoid copying Caelestia's full service: it depends on Caelestia-specific components and settings.

## Controls

- Click an unused area of the island to expand or collapse it.
- Click play/pause, previous/next, or the progress bar to control playback.
- Shuffle and repeat controls appear in expanded view and are disabled by MPRIS capability when unsupported.

## License

MIT. See [LICENSE](LICENSE).

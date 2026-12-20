# Infinite Drone Ammo: Quarantine Zone: The Last Check

A small [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) Lua mod that keeps the drone's guns loaded during drone missions.

- Weapon 1 (200 rounds) and Weapon 2 (14 rounds) never run out or reload.
- Weapon 3 (1 round) and the drone abilities work normally.
- Nothing in the save file is changed.
- **F6** turns the mod on or off in game.

The game is single-player and offline. The mod only runs on your own machine.

## Install or update on SteamOS (Legion Go S, Steam Deck)

**First time:** in Desktop Mode, open Konsole and run:

```bash
curl -fsSL -o /tmp/qz-updater.sh https://raw.githubusercontent.com/nosboss-909/qz-infinite-drone-ammo/main/steamos/qz-drone-ammo-updater.sh && bash /tmp/qz-updater.sh --install-shortcut
```

This adds a **QZ Drone Ammo Updater** shortcut to the Desktop and installs the latest release.

Then set the game's launch option in Steam (Properties > General > Launch Options):

```
WINEDLLOVERRIDES="dwmapi=n,b" %command%
```

**Every update after that:** double-click **QZ Drone Ammo Updater** on the Desktop. It checks for a newer release, installs it, and keeps the previous version in `ue4ss_previous`.

Other options: `--force` reinstalls, `--zip FILE` installs from a zip you already have, `--uninstall` removes the mod.

## Install on Windows

Download [`release/QZ-Infinite-Drone-Ammo.zip`](release/QZ-Infinite-Drone-Ammo.zip) (click **Download raw file**), then copy `dwmapi.dll` and the `ue4ss` folder into:

```
...\steamapps\common\Quarantine Zone The Last Check\QZSim\Binaries\Win64\
```

## When a game update breaks it

1. If the game crashes at launch, rename `dwmapi.dll` in the Win64 folder to play without the mod.
2. Fix the mod on the PC (usually a newer UE4SS in `UE4SS_VERSION`, or new weapon names in `mod/InfiniteDroneAmmo/Scripts/main.lua`).
3. Raise the number in `VERSION`, run `scripts/build-release.sh`, and commit the updated `release/` folder. (A GitHub release with the zip attached also works; the updater prefers one if it exists.)
4. On the Legion Go S, run the updater shortcut.

## Repository layout

| Path | What it is |
| --- | --- |
| `mod/InfiniteDroneAmmo/Scripts/main.lua` | The mod |
| `mod/mods.txt`, `mod/UE4SS-settings.ini` | UE4SS configuration |
| `steamos/qz-drone-ammo-updater.sh` | SteamOS installer and updater |
| `scripts/build-release.sh` | Builds the release zip |
| `release/` | The current zip and its version, which the updater downloads |
| `VERSION`, `UE4SS_VERSION` | Mod version and the UE4SS release it is built on |

UE4SS is MIT-licensed; its license is included in every release zip.

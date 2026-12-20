#!/usr/bin/env bash
# Infinite Drone Ammo updater for SteamOS (Legion Go S, Steam Deck).
# Downloads the latest release from GitHub and installs it into the game folder.
#
# Usage:
#   qz-drone-ammo-updater.sh                 install or update to the latest release
#   qz-drone-ammo-updater.sh --force         reinstall even if already up to date
#   qz-drone-ammo-updater.sh --zip FILE      install from a zip you already have
#   qz-drone-ammo-updater.sh --uninstall     remove the mod from the game folder
#   qz-drone-ammo-updater.sh --install-shortcut   add the Desktop shortcut

set -euo pipefail

REPO="nosboss-909/qz-infinite-drone-ammo"
APP_ID="3419520"
GAME_DIR_NAME="Quarantine Zone The Last Check"
WIN64_SUBPATH="QZSim/Binaries/Win64"
LAUNCH_OPTION='WINEDLLOVERRIDES="dwmapi=n,b" %command%'
MOD_VERSION_FILE="ue4ss/Mods/InfiniteDroneAmmo/VERSION"
STEAM_ROOT="${QZ_STEAM_ROOT:-$HOME/.local/share/Steam}"

say()  { printf '%s\n' "$*"; }
fail() { printf 'ERROR: %s\n' "$*" >&2; pause_if_terminal; exit 1; }
pause_if_terminal() {
    if [ -t 0 ] && [ -z "${QZ_NO_PAUSE:-}" ]; then
        read -r -p "Press Enter to close..." _ || true
    fi
}

# ---------------------------------------------------------------- game folder
find_win64() {
    local candidates=()
    local vdf="$STEAM_ROOT/steamapps/libraryfolders.vdf"
    candidates+=("$STEAM_ROOT")
    if [ -f "$vdf" ]; then
        while IFS= read -r line; do
            candidates+=("$line")
        done < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\(.*\)"[[:space:]]*$/\1/p' "$vdf")
    fi
    local lib dir
    for lib in "${candidates[@]}"; do
        dir="$lib/steamapps/common/$GAME_DIR_NAME/$WIN64_SUBPATH"
        if [ -f "$dir/QZSim-Win64-Shipping.exe" ]; then
            printf '%s\n' "$dir"
            return 0
        fi
    done
    return 1
}

# ------------------------------------------------------------- launch option
check_launch_option() {
    local found=0 cfg
    for cfg in "$STEAM_ROOT"/userdata/*/config/localconfig.vdf; do
        [ -f "$cfg" ] || continue
        if python3 - "$cfg" "$APP_ID" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8", errors="replace").read()
m = re.search(r'"%s"\s*\{' % re.escape(sys.argv[2]), text)
if not m:
    sys.exit(1)
depth, i = 1, m.end()
while i < len(text) and depth:
    depth += {"{": 1, "}": -1}.get(text[i], 0)
    i += 1
block = text[m.end():i]
lo = re.search(r'"LaunchOptions"\s*"([^"\\]*(?:\\.[^"\\]*)*)"', block)
sys.exit(0 if lo and "dwmapi" in lo.group(1) else 1)
PY
        then found=1; fi
    done
    if [ "$found" -eq 1 ]; then
        say "Launch option: set."
    else
        say ""
        say "IMPORTANT: the game's Steam launch option is not set (or Steam hasn't saved it yet)."
        say "In Steam: Quarantine Zone > Properties > General > Launch Options, enter:"
        say "    $LAUNCH_OPTION"
    fi
}

# ------------------------------------------------------------------ download
latest_release() {
    # Prints: <version>\t<zip download url>
    # Uses a GitHub release if one exists, otherwise the zip kept in the
    # repository's release/ folder.
    local api="https://api.github.com/repos/$REPO/releases/latest"
    local raw="https://raw.githubusercontent.com/$REPO/main/release"
    local json
    if json="$(curl -fsSL -H "Accept: application/vnd.github+json" "$api" 2>/dev/null)" &&
       printf '%s' "$json" | python3 -c '
import json, sys
r = json.load(sys.stdin)
zips = [a["browser_download_url"] for a in r.get("assets", []) if a["name"].endswith(".zip")]
if not zips:
    sys.exit(1)
print(r["tag_name"] + "\t" + zips[0])
'; then
        return 0
    fi
    local ver
    ver="$(curl -fsSL "$raw/VERSION" | tr -d '[:space:]')" || return 1
    [ -n "$ver" ] || return 1
    printf 'v%s\t%s\n' "$ver" "$raw/QZ-Infinite-Drone-Ammo.zip"
}

# ------------------------------------------------------------------- install
install_zip() {
    local zip="$1" win64="$2" tmp src
    tmp="$(mktemp -d)"
    python3 - "$zip" "$tmp" <<'PY'
import sys, zipfile, os
zf = zipfile.ZipFile(sys.argv[1])
dest = os.path.realpath(sys.argv[2])
for info in zf.infolist():
    target = os.path.realpath(os.path.join(dest, info.filename))
    if not target.startswith(dest + os.sep):
        sys.exit("unsafe path in zip: " + info.filename)
zf.extractall(dest)
PY
    src="$(find "$tmp" -maxdepth 2 -name dwmapi.dll -printf '%h\n' | head -n1)"
    [ -n "$src" ] && [ -d "$src/ue4ss" ] || fail "the zip doesn't contain dwmapi.dll and a ue4ss folder."

    if [ -d "$win64/ue4ss" ]; then
        rm -rf "$win64/ue4ss_previous"
        mv "$win64/ue4ss" "$win64/ue4ss_previous"
        say "Previous version kept in: $win64/ue4ss_previous"
    fi
    cp -f "$src/dwmapi.dll" "$win64/dwmapi.dll"
    cp -r "$src/ue4ss" "$win64/ue4ss"

    # Keep the Desktop shortcut's copy of this updater current.
    local bin="$HOME/.local/bin/qz-drone-ammo-updater.sh"
    if [ -f "$src/qz-drone-ammo-updater.sh" ] && [ -f "$bin" ]; then
        cp -f "$src/qz-drone-ammo-updater.sh" "$bin.new" && chmod +x "$bin.new" && mv -f "$bin.new" "$bin"
    fi
    rm -rf "$tmp"
}

installed_version() {
    local f="$1/$MOD_VERSION_FILE"
    [ -f "$f" ] && tr -d '[:space:]' < "$f" || echo "none"
}

# --------------------------------------------------------------- shortcut
install_shortcut() {
    local bin="$HOME/.local/bin/qz-drone-ammo-updater.sh"
    local desktop_dir
    desktop_dir="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
    mkdir -p "$HOME/.local/bin" "$desktop_dir" "$HOME/.local/share/applications"
    if [ "$(realpath "$0")" != "$(realpath -m "$bin")" ]; then
        cp -f "$0" "$bin"
    fi
    chmod +x "$bin"
    local entry
    entry="[Desktop Entry]
Type=Application
Name=QZ Drone Ammo Updater
Comment=Install or update the Infinite Drone Ammo mod for Quarantine Zone
Exec=$bin
Icon=system-software-update
Terminal=true
Categories=Game;"
    printf '%s\n' "$entry" > "$desktop_dir/qz-drone-ammo-updater.desktop"
    printf '%s\n' "$entry" > "$HOME/.local/share/applications/qz-drone-ammo-updater.desktop"
    chmod +x "$desktop_dir/qz-drone-ammo-updater.desktop"
    say "Shortcut added to your Desktop: QZ Drone Ammo Updater"
}

# ---------------------------------------------------------------------- main
main() {
    local mode="update" force=0 zip=""
    while [ $# -gt 0 ]; do
        case "$1" in
            --force) force=1 ;;
            --zip) zip="${2:-}"; shift ;;
            --uninstall) mode="uninstall" ;;
            --install-shortcut) mode="shortcut" ;;
            -h|--help) sed -n '2,11p' "$0"; exit 0 ;;
            *) fail "unknown option: $1" ;;
        esac
        shift
    done

    if [ "$mode" = "shortcut" ]; then
        install_shortcut
        mode="update"
    fi

    say "== Infinite Drone Ammo updater =="
    local win64
    win64="$(find_win64)" || fail "couldn't find Quarantine Zone: The Last Check. Is it installed through Steam?"
    say "Game folder: $win64"

    if [ "$mode" = "uninstall" ]; then
        rm -rf "$win64/ue4ss" "$win64/ue4ss_previous" "$win64/dwmapi.dll"
        say "Mod removed. Also clear the launch option in Steam."
        pause_if_terminal
        return 0
    fi

    local current
    current="$(installed_version "$win64")"
    say "Installed version: $current"

    if [ -n "$zip" ]; then
        [ -f "$zip" ] || fail "zip not found: $zip"
        install_zip "$zip" "$win64"
    else
        local info tag url tmpzip
        info="$(latest_release)" || fail "couldn't reach GitHub ($REPO). Check the internet connection."
        tag="${info%%$'\t'*}"
        url="${info#*$'\t'}"
        say "Latest version:    ${tag#v}"
        if [ "$force" -eq 0 ] && [ "${tag#v}" = "$current" ]; then
            say "Already up to date."
            check_launch_option
            pause_if_terminal
            return 0
        fi
        tmpzip="$(mktemp --suffix=.zip)"
        say "Downloading $tag..."
        curl -fL --progress-bar -o "$tmpzip" "$url" || fail "download failed."
        install_zip "$tmpzip" "$win64"
        rm -f "$tmpzip"
    fi

    say "Installed version: $(installed_version "$win64")"
    check_launch_option
    say "Done. Start the game from Steam as usual."
    pause_if_terminal
}

main "$@"

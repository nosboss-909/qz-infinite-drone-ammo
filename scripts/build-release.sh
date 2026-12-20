#!/usr/bin/env bash
# Builds dist/QZ-Infinite-Drone-Ammo.zip: UE4SS (version in UE4SS_VERSION)
# plus this repo's mod files, ready to copy into the game's Win64 folder.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
UE4SS_VERSION="$(tr -d '[:space:]' < "$ROOT/UE4SS_VERSION")"
WORK="$(mktemp -d)"
PKG="$WORK/QZ-Infinite-Drone-Ammo"
CACHE="$ROOT/.cache"

mkdir -p "$CACHE" "$PKG" "$ROOT/dist"
UE4SS_ZIP="$CACHE/UE4SS_$UE4SS_VERSION.zip"
if [ ! -f "$UE4SS_ZIP" ]; then
    curl -fsSL -o "$UE4SS_ZIP" \
        "https://github.com/UE4SS-RE/RE-UE4SS/releases/download/$UE4SS_VERSION/UE4SS_$UE4SS_VERSION.zip"
fi
python3 -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$UE4SS_ZIP" "$PKG"

# Mod files on top of a stock UE4SS
cp "$ROOT/mod/UE4SS-settings.ini" "$PKG/ue4ss/UE4SS-settings.ini"
cp "$ROOT/mod/mods.txt" "$PKG/ue4ss/Mods/mods.txt"
cp -r "$ROOT/mod/InfiniteDroneAmmo" "$PKG/ue4ss/Mods/"
printf '%s\n' "$VERSION" > "$PKG/ue4ss/Mods/InfiniteDroneAmmo/VERSION"

cp "$ROOT/dist-README.txt" "$PKG/README.txt"
cp "$ROOT/steamos/qz-drone-ammo-updater.sh" "$PKG/qz-drone-ammo-updater.sh"
chmod +x "$PKG/qz-drone-ammo-updater.sh"

rm -f "$ROOT/dist/QZ-Infinite-Drone-Ammo.zip"
(cd "$WORK" && python3 - <<'PY'
import os, zipfile
with zipfile.ZipFile("out.zip", "w", zipfile.ZIP_DEFLATED) as z:
    for base, dirs, files in os.walk("QZ-Infinite-Drone-Ammo"):
        dirs.sort()
        for f in sorted(files):
            p = os.path.join(base, f)
            info = zipfile.ZipInfo.from_file(p)
            if f.endswith(".sh"):
                info.external_attr = 0o100755 << 16
            with open(p, "rb") as fh:
                z.writestr(info, fh.read(), zipfile.ZIP_DEFLATED)
PY
)
mv "$WORK/out.zip" "$ROOT/dist/QZ-Infinite-Drone-Ammo.zip"
rm -rf "$WORK"

# Copy into release/, which the SteamOS updater downloads from.
mkdir -p "$ROOT/release"
cp "$ROOT/dist/QZ-Infinite-Drone-Ammo.zip" "$ROOT/release/QZ-Infinite-Drone-Ammo.zip"
printf '%s\n' "$VERSION" > "$ROOT/release/VERSION"
echo "Built release/QZ-Infinite-Drone-Ammo.zip (mod $VERSION, UE4SS $UE4SS_VERSION)"

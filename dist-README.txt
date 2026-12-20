Infinite Drone Ammo - Quarantine Zone: The Last Check
=====================================================

What it does
- Drone Weapon 1 (200 rounds) and Weapon 2 (14 rounds) never run out or reload.
- Weapon 3 (1 round) and the drone abilities work normally.
- Nothing in your save file is changed.
- F6 turns the mod on or off in game.

Built with UE4SS v4.0.0 (https://github.com/UE4SS-RE/RE-UE4SS).

Install on Windows
1. Copy everything in this folder (dwmapi.dll and the ue4ss folder) into:
   ...\steamapps\common\Quarantine Zone The Last Check\QZSim\Binaries\Win64\
   (the folder that contains QZSim-Win64-Shipping.exe)
2. Launch the game normally.

Install on Legion Go S / Steam Deck (SteamOS)
1. Switch to Desktop Mode.
2. Copy dwmapi.dll and the ue4ss folder into the game's Win64 folder:
   Internal storage:
     ~/.local/share/Steam/steamapps/common/Quarantine Zone The Last Check/QZSim/Binaries/Win64/
   microSD card:
     <card>/steamapps/common/Quarantine Zone The Last Check/QZSim/Binaries/Win64/
   (Tip: in Steam, Properties > Installed Files > Browse opens the game folder.)
3. In Steam, open the game's Properties > General > Launch Options and enter:
     WINEDLLOVERRIDES="dwmapi=n,b" %command%
4. Optional: in the game's controller settings (Steam Input), map the F6 key
   to a back button so you can toggle the mod without a keyboard.
5. Return to Game Mode and play.

Updating on SteamOS (Legion Go S / Steam Deck)
- Double-click "QZ Drone Ammo Updater" on the Desktop (Desktop Mode).
  It downloads the newest release and installs it into the game folder.
- No internet? Run: ./qz-drone-ammo-updater.sh --zip QZ-Infinite-Drone-Ammo.zip

Turn it off or uninstall
- Quick off: press F6 in game.
- Uninstall: delete dwmapi.dll and the ue4ss folder from the Win64 folder.
  On SteamOS, also clear the launch option.

After a game update
- If the game crashes at launch: delete or rename dwmapi.dll, then look for a
  newer UE4SS release.
- If drone ammo runs out again: the weapon names in
  ue4ss/Mods/InfiniteDroneAmmo/Scripts/main.lua probably changed.

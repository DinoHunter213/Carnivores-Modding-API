# Changelog

## 2.1.0 — Carnivores: Ice Age

### Carnivores: Ice Age

- **Carnivores: Ice Age** 2.0.1 joins the PC port: its 5 hunting areas
  and 17 animals (15 to hunt) — mammoth, smilodon, woolly rhinoceros, bear, wolf, megaloceros, titanis, the yeti and
  more — its weapons and the trophy room, with the same PC controls.
- **Plain and vanilla**: Ice Age is the full version, as the original full game was: everything is bought with credits
  from hunting, at the game's own prices and rules. No watch-a-video unlocks, no "Pro" upgrade, no ads.

### Both games in one program

- **One executable** for Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age. It starts the game played last
  (`--game dinohunter | iceage` chooses); each game has its own data folder (`data` / `data-iceage`) and its own saves
  and settings (`carnivores` / `carnivores-iceage`).
- **The setup takes either APK, or both at once**: drop the 2.0.1 APK of Carnivores: Dinosaur Hunter HD or of
  Carnivores: Ice Age (`.apk`, or an `.xapk` / `.apks` / `.apkm` bundle) onto the window. Each file is checked by its
  contents and the setup tells which game it is; its data is unpacked once into that game's folder, through a temporary
  folder, so an interrupted unpack never leaves a broken game. One game is enough. Without a window:
  `--extract-data <apk>` (the game is taken from the APK).
- **More → Switch to Ice Age / Switch to Dinosaur Hunter** restarts the program in the other game. When that game is
  not installed yet, the setup asks for its APK, and Back returns to the game you came from.
- **New main menus** in two columns, with **Quit** (the game saves on the way out). Dinosaur Hunter: Hunt, Survive,
  Trophy, Mods, More, Quit; Ice Age: Hunt, Trophy, More, Mods, Quit. **More** holds Options, Switch to … and About.

### Modding

- **Mods for both games**, from one `mods` folder: mod.json `"games": ["dinohunter", "iceage"]` (or just one of them)
  names the games a mod is made for, and each game loads only its own mods. A mod without `"games"` is a Dinosaur
  Hunter mod, so existing mods keep working unchanged. The mod menu (F1) lists every installed mod with its games.
- **Lua API version 2**: `game.id()` (`"dinohunter"` or `"iceage"`) tells a script which game it runs in, and
  `mods.list()` entries carry their `games`; a mod can ask for the new API with `"api": 2` in mod.json.
- **Ice Age's animals in scripts**: spawning, fights, teams and possession work with every Ice Age animal, with
  per-game species tables in the documentation. Content packs can change Ice Age's built-in animals, weapons, prices
  and rules; new hunt-menu entries from content packs are Dinosaur Hunter's only for now.
- **Examples for both games**: the eight script mods run in Ice Age too and pick its animals with `game.id()` — a boss
  mammoth with wolves, wolf waves, a pet wolf, arena fights between Ice Age's animals; the content-pack examples stay
  Dinosaur Hunter's.
- The documentation covers both games: the `games` tag, `game.id()`, what differs between the games, and Ice Age's
  files.

### Fixes

- Pressing M / Tab during the relocation countdown no longer sends the hunter to the map's top-left corner.
- Possessed creatures stand idle with their own calm idle animations (the T-Rex no longer roars non-stop).

## 2.0.1 — the first release

### The game

- Carnivores: Dinosaur Hunter HD 2.0.1 on **Windows and Linux**: every hunting area, dinosaur and weapon, Hunt and
  Survive, the trophy room and the camera.
- **PC controls**: mouse look, and every action rebindable to a key or a mouse button, two bindings each
  (Options → Controls; kept in `keybindings.json`). On-screen hints show your keys.
- Fullscreen at the desktop size, or a window of any size (`--windowed`, `--width`, `--height`).
- Esc opens the hunt's menu and closes it again.
- **No store, no ads**: no in-app purchases, ads, videos, cloud saves, online accounts, or the awards, help and privacy
  screens. Credits come from hunting and the daily reward; the shop sells relocations and resupplies for credits.
- **First-run setup**: drop the 2.0.1 APK (`.apk`, or an `.xapk` / `.apks` / `.apkm` bundle) onto the window. It is
  checked by its contents — package, version, game files and a fingerprint of key files — so any copy of 2.0.1 works,
  however it was named or packed. The game data is unpacked once. Without a window: `--extract-data <apk>`.

### Modding

- **File mods**: files with the game's names in a mod folder or zip replace the originals. The **MODS** screen
  switches mods on and off, orders them and shows what each one replaces.
- **Content packs**: new dinosaurs, weapons and maps in the hunt menu, and every price, reward and hunt rule, in JSON.
- **Script mods** in Lua 5.4, API version 1: events, creatures, the hunter, the world, the camera, HUD drawing and
  windows (Dear ImGui), the game's own HUD (hide or move its parts, open the menu), Esc as an event, images, sounds,
  keys, timers, settings, saved data, JSON, and mods talking to each other.
- The **mod menu** (F1), the **Lua console** (`) and **hot reload** (F9).
- **Multiplayer** for mods: host or join a hunt, a permission prompt per mod, an automatic sync of creatures and
  players, and messages of your own.
- The documentation: guides, the full API reference, the data file formats and a catalog of the game's files, as a
  website and in Markdown, with LuaLS definitions (`carnivores.d.lua`) for autocompletion — and twelve example mods.

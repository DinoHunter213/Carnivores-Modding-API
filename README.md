<div align="center">

<img src="docs/assets/hunt-labels.jpg" alt="A Dinosaur Hunter HD hunt on a PC, with a script mod's names and health bars over the dinosaurs" width="410">
<img src="docs/assets/android-labels.jpg" alt="A Dinosaur Hunter HD hunt on a phone: a script mod's boss bar, a T-Rex with its name and health bar, and the mod's BOSS button next to the touch controls" width="410">

# Carnivores Modding API

**Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age in one program, on Windows, Linux and Android — and mods for
everything.**

[**Download**](https://github.com/DinoHunter213/Carnivores-Modding-API/releases/latest) &nbsp;·&nbsp; [**Documentation**](https://dinohunter213.github.io/Carnivores-Modding-API/) &nbsp;·&nbsp; [Modding guide](modding/README.md) &nbsp;·&nbsp; [Example mods](examples) &nbsp;·&nbsp; [Community mods](https://dinohunter213.github.io/Carnivores-Community-Mods/) &nbsp;·&nbsp; [Changelog](CHANGELOG.md)

![Windows 10 / 11](https://img.shields.io/badge/Windows-10%20%7C%2011-2b6cb0)
![Linux x86-64](https://img.shields.io/badge/Linux-x86--64-c08a1e)
![Android 7.0+](https://img.shields.io/badge/Android-7.0%2B-3ddc84)
![Dinosaur Hunter HD + Ice Age](https://img.shields.io/badge/games-Dinosaur%20Hunter%20HD%20%2B%20Ice%20Age-2f7f8f)
![Lua 5.4 mods](https://img.shields.io/badge/mods-Lua%205.4-4a4aa8)
![Version](https://img.shields.io/badge/version-2.7.0-a33a2a)
[![Downloads](https://img.shields.io/github/downloads/DinoHunter213/Carnivores-Modding-API/total?label=downloads)](https://github.com/DinoHunter213/Carnivores-Modding-API/releases)
![Docs and examples: MIT](https://img.shields.io/badge/docs%20%26%20examples-MIT-555)

</div>

> **This project has served its purpose.** It's finished, and I've stepped back from it. Everything stays up
> and keeps working. [A note from the developer](A-NOTE-FROM-THE-DEVELOPER.md)

---

Tatem Games' **Carnivores: Dinosaur Hunter HD** and **Carnivores: Ice Age** (Android, version 2.0.1), both in one
program, for the PC and for phones. Hunt dinosaurs, or mammoths, smilodons and bears in the snow: every hunting area,
animal and weapon of both games, with mouse and keyboard on Windows and Linux or the original touch controls on Android,
and one mod API for both games that reaches from replacing a texture to whole new game modes in Lua.

**One mod runs everywhere:** a mod made on the PC runs on the phone unchanged, and the other way round.

> **Bring your own copy.** This project ships no game data. On the first start it asks for the **2.0.1 APK** of
> Carnivores: Dinosaur Hunter HD or of **Carnivores: Ice Age** (or both), checks what is inside and copies the game
> files from it, once per game. On a phone that has the original game installed, one tap is enough. One game is enough
> to play.

## Download

Every release has all three builds — the [latest release](https://github.com/DinoHunter213/Carnivores-Modding-API/releases/latest):

| System | File |
|---|---|
| **Windows** 10 / 11, 64-bit | `carnivores-pc-2.7.0-windows-x64.zip` |
| **Linux** x86-64 | `carnivores-pc-2.7.0-linux-x64.tar.gz` |
| **Android** 7.0 or newer (arm64-v8a, x86_64) | `carnivores-android-2.7.0.apk` |

## Features

| Feature | |
|---|---|
| 🎮 **Two games, one program** | Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age, each with its own saves, settings and trophies. Install one of them or both. |
| 🔀 **Switch anytime** | **More → Switch to Ice Age / Dinosaur Hunter** on the main menu restarts in the other game. Not set up yet? The setup asks for it first. |
| 🦖 **Dinosaur Hunter HD** | All hunting areas, dinosaurs and weapons of 2.0.1, Hunt and Survive, the trophy room and the camera. |
| 🦣 **Ice Age** | Its 5 hunting areas and 17 animals (15 to hunt): mammoth, smilodon, woolly rhinoceros, bear, wolf, the yeti and more, its weapons and the trophy room. |
| 🖱️ **On the PC** | Mouse look, every key and mouse button rebindable, game controllers and the Steam Deck, fullscreen or any window size, two-column main menus with Quit. Native Windows and Linux builds. |
| 👆 **On the phone** | The games' own touch controls and phone layout, lefty mode and firing options, landscape clear of the camera cutout. One-tap setup from the installed game; long-press the app icon to start either game. |
| 🚫 **No store, no ads** | No in-app purchases, ads, video unlocks, accounts or "Pro" upgrade in either game. Credits come from hunting, as in the original full games. |
| 🧩 **Community mods** | **MODS → Community mods** lists the mods shared on the [community site](https://dinohunter213.github.io/Carnivores-Community-Mods/) that run in your game: install, update or remove one with a tap. Share your own there too. |
| 🦕 **Carnivores 2 mods** | Put a mod for Carnivores 2 Modders Edition (MEE, the community engine by Ornithomimid1 and team) or an older Carnivores 2 mod into the mods folder, as a folder or a zip: it is converted once and plays as made — its maps, animals, weapons, menu art, spawn rules, swimming creatures and gun handling. The Mods screen marks it and lists what works differently. |
| 📁 **File mods** | Replace textures, models, sounds, maps and texts by dropping files with the game's names into a mod folder. |
| 🧊 **Models from Blender** | Creatures, weapons and objects made in Blender go into a mod as glTF (`.glb`), with their skeleton, animations and texture. |
| 📦 **Content packs** | New animals, weapons, maps and equipment in both games' hunt menus, every price and hunt rule, and where animals live — in herds or packs — in plain JSON. |
| 📜 **Lua scripting** | Every value of the creatures, weapons, the hunter, the weather and the hunt; events for everything; your own HUDs, windows and pages in the game's style; sounds, saves and settings, with a live console and hot reload. |
| 🧠 **Custom AI** | Give any creature a new brain in Lua, built from the game's own movement, senses and attacks — or another species' AI. Zones, territories, herds that flee together and packs that hunt together. |
| 🎨 **Shaders and weather** | Colour grades, night vision and thermal, toon shading, CRT and VHS screens, your own post shaders; rain, thunderstorms, snow and fog that fade in and out during a hunt. |
| 🌐 **Multiplayer mods** | Host or join a hunt: script mods get networking, and creatures and players are kept in sync. |

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/assets/menu.jpg" alt="The Dinosaur Hunter HD main menu"><br><sub><b>Dinosaur Hunter HD</b> — the main menu, with MODS and QUIT</sub></td>
    <td width="50%"><img src="docs/assets/iceage-hunt.jpg" alt="Two mammoths in a snowy forest in Carnivores: Ice Age"><br><sub><b>Ice Age</b> — the other game, in the same program</sub></td>
  </tr>
  <tr>
    <td><img src="docs/assets/iceage-huntmenu.jpg" alt="The Ice Age hunt menu with the mammoth selected"><br><sub><b>Ice Age's hunt menu</b> — 15 animals to hunt, from the wild boar to the yeti</sub></td>
    <td><img src="docs/assets/android-hunt.jpg" alt="A hunt with the touch controls"><br><sub><b>On the phone</b> — the original touch controls</sub></td>
  </tr>
  <tr>
    <td><img src="docs/assets/arena.jpg" alt="Dino Arena"><br><sub><b>Dino Arena</b> — a whole game mode in one Lua file</sub></td>
    <td><img src="docs/assets/android-mods-screen.jpg" alt="The Mods screen on a phone"><br><sub><b>The Mods screen</b> — installed mods, community mods, the mod menu, the Lua console</sub></td>
  </tr>
  <tr>
    <td><img src="docs/assets/mod-menu.jpg" alt="The mod menu"><br><sub><b>The mod menu (F1)</b> — a mod's own admin panel</sub></td>
    <td><img src="docs/assets/console.jpg" alt="The Lua console"><br><sub><b>The Lua console</b> — try the API while you play</sub></td>
  </tr>
</table>

## Play

### On Windows and Linux

1. **Download** `carnivores-pc-2.7.0-windows-x64.zip` or `carnivores-pc-2.7.0-linux-x64.tar.gz` from the
   [latest release](https://github.com/DinoHunter213/Carnivores-Modding-API/releases/latest).
2. **Unpack** it anywhere and start `carnivores.exe` (Windows) or `./carnivores` (Linux).
3. **Drop the 2.0.1 APK** of Carnivores: Dinosaur Hunter HD or of Carnivores: Ice Age onto the setup window (an
   `.apk`, or a `.xapk` / `.apks` bundle). Drop both at once to install both. The setup checks each file by what is
   inside, tells which game it is and unpacks its data (`data` / `data-iceage` next to the program), once per game.
4. **Play.** The program starts the game you played last (`--game dinohunter` or `--game iceage` chooses).

### On Android

1. **Download** `carnivores-android-2.7.0.apk` from the [latest release](https://github.com/DinoHunter213/Carnivores-Modding-API/releases/latest) on the phone.
2. **Open it.** Android asks once to allow installing apps from your browser or file manager.
3. **Start Carnivores (Modded).** If the original game (2.0.1) is installed, tap **Use the installed …**; otherwise
   choose the 2.0.1 APK of Carnivores: Dinosaur Hunter HD or Carnivores: Ice Age (an `.apk`, or an `.xapk` / `.apks`
   bundle). Its data is copied into the app once.
4. **Play.** The app starts the game you played last. It is not in the Play Store: to update, install the new APK over
   the old one — saves and mods stay.

On both, **More → Switch to …** on the main menu starts the other game, and asks for it first when it is not set up.

### Requirements

| System | Needs |
|---|---|
| **Windows** | 64-bit Windows 10 or 11, a current graphics driver (OpenGL ES 2.0 through WGL, or desktop OpenGL 4.3) |
| **Linux** | 64-bit, glibc 2.43 or newer (Ubuntu 26.04 or a distribution of the same age), OpenGL ES 2 through EGL (Mesa or a vendor driver), X11 or Wayland, PipeWire / PulseAudio / ALSA |
| **Android** | Android 7.0 or newer, 64-bit ARM (arm64-v8a) or x86_64, OpenGL ES 2.0; about 30 MB for the app, plus about 220 MB (Dinosaur Hunter HD) and 170 MB (Ice Age) for the copied game data |
| **Game data** | for each game you want to play, its 2.0.1 APK: Carnivores: Dinosaur Hunter HD (`com.tatem.dinhunterhd`), Carnivores: Ice Age (`com.tatemgames.iceage`) |

### Controls on the PC

The defaults, the same in both games — change any of them in **Options → Controls**. On a phone the games keep their
own touch controls.

| Key | Action | Key | Action |
|---|---|---|---|
| <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | move | <kbd>Shift</kbd> | run (hold) |
| mouse | look | left button | fire / take the picture |
| right button | binoculars (hold) | <kbd>B</kbd> | binoculars on / off |
| <kbd>Space</kbd> | jump | <kbd>1</kbd> … <kbd>9</kbd> | weapon slot |
| <kbd>R</kbd> | weapon out / away | <kbd>M</kbd> / <kbd>Tab</kbd> | map |
| <kbd>C</kbd> | call (hold: pick the species) | <kbd>Q</kbd> | resupply |
| <kbd>Esc</kbd> | the in-hunt menu, back | <kbd>Alt</kbd>+<kbd>F4</kbd> | quit |

**With a controller** — Xbox, PlayStation, Switch Pro and most other pads, and the Steam Deck (as it is, or as a
non-Steam game through Steam Input); plug one in or pair it at any time:

| Button | Action | Button | Action |
|---|---|---|---|
| left stick | move (a light push walks, a full one runs) | L3 | run (hold) |
| right stick | look | RT | fire / take the picture |
| LT (hold) | binoculars | R3 | binoculars on / off |
| A | jump | X | weapon out / away |
| Y | call (hold: pick the species) | LB / RB | previous / next weapon |
| D-pad down | resupply | Back / View | map (held: the mod menu) |
| Start / Menu | the in-hunt menu, back | | |

In the menus the left stick moves a cursor, the D-pad jumps it from button to button, A clicks and B goes back. The
hunt buttons can be changed like keys (Options → Controls, Controller column); the Controller tab has the deadzone,
look speed, invert Y, vibration and gyro aiming.

Saves and settings live in `%APPDATA%\carnivores` (Windows) or `~/.local/share/carnivores` (Linux), Ice Age's in
`carnivores-iceage`; on Android in the app's own storage, one set per game.

## Modding

Mods are folders (or zip files) in the `mods` folder — one folder for both games, and the same mods on every system. A
mod can mix three kinds of changes:

| | What it is | What it can do |
|---|---|---|
| **File mod** | files with the game's own names, or glTF models from Blender | new textures, models, sounds, maps, menu art, texts |
| **Content pack** | JSON files in `content/` (and `populations.json`) | new animals, weapons, maps and equipment in both games' hunt menus; every price, reward and hunt rule; where and how animals live: herds, packs, territories |
| **Script mod** | Lua code in `main.lua` | anything at run time: every value of the game's objects, custom AI, zones, game modes, HUDs (yours and the game's), menus and pages in the game's style, shops, events, multiplayer |

**Both games.** A mod's `mod.json` says which games it is made for: `"games": ["dinohunter", "iceage"]`, or just one
of them. Each game loads only its own mods; a mod without `"games"` is a Dinosaur Hunter mod. The Lua API is the same
in both games; `game.id()` (`"dinohunter"` or `"iceage"`) tells a script which game it runs in, and `game.platform()`
whether it runs on a phone (`"android"`).

A complete script mod that works in both games is two small files — `mods/hello/mod.json`:

```json
{ "name": "Hello Hunter", "version": "1.0", "author": "you", "description": "My first mod", "games": ["dinohunter", "iceage"] }
```

and `mods/hello/main.lua`:

```lua
local kills = 0
-- the big one: a T-Rex in Dinosaur Hunter, a mammoth in Ice Age
local BIG = { dinohunter = "trex", iceage = "mammoth" }

on("hunt_start", function()
  kills = 0
  game.message("Welcome back, hunter!")
end)

on("kill", function(e)
  if e.byHunter then kills = kills + 1 end
end)

-- press T: the big one appears 2000 units in front of you
keys.bind("T", function()
  if game.inHunt() then world.spawnNear(BIG[game.id()], 2000) end
end)

-- a HUD line, drawn every frame
on("draw", function(e)
  if game.inHunt() then
    draw.text(20, e.height - 40, "Kills: " .. kills, "yellow", 24)
  end
end)
```

**In the game on the PC:** **MODS** on the main menu switches mods on and off and sets their order (and its
**Community mods** tab installs mods from the [community site](https://dinohunter213.github.io/Carnivores-Community-Mods/)), **F1** opens the mod menu, **`** opens the Lua
console, and **F9** reloads every script — mid-hunt, too.

**On the phone:** the **MODS** screen has the same switches, the mod menu, the Lua console (with the phone's keyboard)
and **Reload scripts**; in a hunt, the menu's **MODS** cell or a three-finger tap opens the mod menu. Getting mods onto
the phone:

| | How |
|---|---|
| **Community mods** | **MODS** → **Community mods**, and tap **Install** on a mod from the [community site](https://dinohunter213.github.io/Carnivores-Community-Mods/) |
| **Import mod** | **MODS** → **Installed** → **Import mod (.zip)**, and pick the zip |
| **Open with** | tap a downloaded mod zip in the browser or in Files and choose **Carnivores (Modded)** |
| **Use a folder** | **MODS** → **Installed** → **Use a folder…**: a folder of your choice (e.g. `Documents/Carnivores Mods`), read again at every start and on **Reload scripts** — edit Lua on the phone and reload |

Mods that use keyboard keys can add on-screen buttons for them on a phone (`touch.*`); the documentation shows how.

### Documentation

The full documentation is on the **[documentation site](https://dinohunter213.github.io/Carnivores-Modding-API/)**, and in Markdown in [`modding/`](modding/README.md):

| Guide | What's in it |
|---|---|
| [Getting started](modding/getting-started.md) | a working mod in five minutes |
| [Mod folders, load order, file mods](modding/mods.md) | how mods are found, ordered and combined; replacing game files |
| [Both games](modding/mods.md#games) · [in scripts](modding/scripting.md#both-games) | the `games` tag, `game.id()`, what differs between Dinosaur Hunter and Ice Age |
| [Scripting basics](modding/scripting.md) | how a script runs: events, creatures, coordinates, menus and HUDs, the sandbox |
| [Content packs](modding/content.md) | new animals, weapons, maps and equipment; prices, rewards and hunt rules; one mod for both games |
| [Models from Blender (glTF)](modding/gltf.md) | creatures, weapons and objects made in Blender, with their skeletons and animations |
| [Game data](modding/data.md) | every value of creatures, species, weapons, the hunter, equipment, weather and the hunt, undone when a mod is switched off |
| [Creature behaviour and AI](modding/behaviour.md) | events around every creature, the game's own creature functions, brains, Ice Age's AI toolkit for both games |
| [Zones, populations, herds and packs](modding/world.md) | areas and triggers, where and when animals appear, groups that move, flee and hunt together |
| [Menus and pages](modding/menus.md) | buttons and whole screens in the game's own style, its sprites and fonts |
| [Shaders](modding/shaders.md) · [Weather](modding/weather.md) | colour, styles, screen effects and your own shaders; rain, storms, snow and fog |
| [Multiplayer and networking](modding/network.md) | hosting and joining, permission, messages, the automatic sync |
| [Lua API reference](modding/README.md#lua-api-reference) · [Events](modding/events.md) · [Types](modding/types.md) | every function, event and field |
| [Data file formats](modding/formats.md) · [The game's files](modding/files.md) | models, maps, sounds, textures, texts — and what every file is |
| [Examples](modding/examples.md) · [Troubleshooting](modding/troubleshooting.md) | recipes, and what to do when something does not work |

**Editor support:** [`modding/carnivores.d.lua`](modding/carnivores.d.lua) gives autocompletion and type checks for
the whole API in VS Code (with the *Lua* extension by sumneko) and any other editor using LuaLS.

**Tools:** [`tools/gltf`](tools/gltf) has three helpers for Blender: a creature of the game into a `.glb` to start
from, a glTF inspector, and a cleaner that removes your home folder from a `.blend` before you share it.

### Example mods

Twenty-four complete mods in [`examples/mods`](examples/mods), with a [gallery and screenshots](examples) — copy one into
your `mods` folder to try it. Most run in both games.

| Mod | Kind | What it does |
|---|---|---|
| [**Extra Dinos**](examples/mods/extra_dinos) | content + script + models | six new dinosaurs, each with its own model, animations, sounds and Lua brain: Compsognathus, Concavenator, Diplodocus, Therizinosaurus, Baryonyx, Giganotosaurus |
| [**Extra Guns**](examples/mods/extra_guns) | content + models | four new weapons with their own models, sounds and stats: Auto Shotgun, Lever-Action Rifle, Harpoon Gun, .577 Express Rifle |
| [**Swiftclaw**](examples/mods/blender_dino) | content + model | a dinosaur made entirely in Blender, with its `.blend` to open and change |
| [**Guard Pet**](examples/mods/guard_pet) | script | press K for a pet with its own Lua brain that protects you; G sends it at what you aim at |
| [**Pet Raptor**](examples/mods/pet_raptor) | script | press K for a tame raptor (Ice Age: a wolf) that follows you with the game's own walking and idles |
| [**Boss Rex**](examples/mods/boss_rex) | script | press B: an armoured boss — a T-Rex, or in Ice Age a mammoth — that enrages, roars, calls helpers and darkens the sky |
| [**Living Herds**](examples/mods/living_herds) | script | herds that graze near water and flee together, raptor (wolf) packs with a territory that hunt together |
| [**Dino Arena**](examples/mods/arena) | script | team fights between dinosaurs (Ice Age: its animals): pens, a shrinking ring, hazards, bets, tournaments, a results page |
| [**Survival Waves**](examples/mods/survival_waves) | script | waves of packs that hunt you; three lives; your best wave is saved |
| [**Shader Lab**](examples/mods/shader_lab) | script | every shader effect in one window: presets, a VHS camcorder, every value as a slider, an editor for the game's shaders |
| [**Nightfall**](examples/mods/nightfall) | content + script + model | a horror hunt: Manya Jungle at night in a storm, radio beacons to switch on before dawn, a flashlight on a battery, and something out there that answers your calls |
| [**Storm Chaser**](examples/mods/storm-chaser) | script | a hunt whose weather changes by itself: a thunderstorm rolls in and clears, then fog; in Ice Age snow and a blizzard |
| [**Flashlight & Weather**](examples/mods/flashlight_weather) | script | Nightfall's flashlight in every hunt (F), and the weather from the mod menu: presets that fade in, then rain, clouds, lightning, snow and darkness on sliders |
| [**Sandbox Panel**](examples/mods/sandbox_panel) | script | change creatures, species, your weapon, your movement and the weather live (F6); all undone when switched off |
| [**Admin Menu**](examples/mods/admin_menu) | script | spawning, world switches, every creature's brain and mood, species, weapons, weather and the hunter (F1) |
| [**Perk Shop**](examples/mods/perk_shop) | script | earn points for kills, buy perks in a shop page in the game's style: speed, jumps, health, heavy rounds, a second life |
| [**Creature Labels**](examples/mods/creature_labels) | script | names, health bars and moods over nearby creatures |
| [**Clean HUD**](examples/mods/clean_hud) | script | no MENU tab (Esc opens the menu), its own ammo counter, H or a menu cell hides the HUD |
| [**Alpha T-Rex**](examples/mods/alpha-trex) | content + script | a new species in each game — an Alpha T-Rex, an Alpha Sabertooth — with armour and a roar |
| [**Raptor Fjords**](examples/mods/raptor-fjords) | content | a new map in each game, with raptor (wolf) packs in dens and herds along the shores |
| [**Elephant Gun**](examples/mods/elephant-gun) | content | a heavy two-shot rifle in both games |
| [**Cheap Hunting**](examples/mods/cheap-hunting) | content | half prices, better trophies, more animals per hunt |
| [**Hunting Lodge**](examples/mods/ice-age-lodge) | content + script | Ice Age: the Dire Wolf, a fur cloak, and a LODGE page in the game's style |

## FAQ

**Which APK does it need?**
The 2.0.1 APK of Carnivores: Dinosaur Hunter HD (`com.tatem.dinhunterhd`) or of Carnivores: Ice Age
(`com.tatemgames.iceage`) — one of them, or both. The setup checks the file by its contents — package, version, game
files and a fingerprint of key files — so it does not matter how the file is named or how it was packed, and it tells
which game it is. The older non-HD *Carnivores: Dinosaur Hunter* is a different game and is refused. On a phone with
the original game installed, the app takes its data from there.

**Do I need both games?**
No. One game is enough: it plays whichever you set up. You can add the other one later with **More → Switch to …**,
which asks for it.

**Is it the original game?**
It plays exactly like it: the same game code, rules and balance, the same data from your own copy. What is different
is what it adds — mods, both games in one program, PC controls — and what it leaves out: store, ads, accounts, cloud
saves.

**Do PC mods work on the phone?**
Yes, the same files. Mods that use keyboard keys need an on-screen button on a phone; the documentation shows how. It
is most comfortable to write mods on a PC and copy them over.

**Do my mods work in Ice Age?**
A mod runs in the games its `mod.json` names in `"games"`; without it, it is a Dinosaur Hunter mod and Ice Age leaves
it alone. Script mods usually only need the tag and `game.id()` where they name species; file mods and content packs
name a game's own files and species, so most of them are made for one game. See [Both games](modding/mods.md#games).

**Is any game data included?**
No. The games' pictures, sounds and maps belong to Tatem Games. The program reads them from your own copy, on your
device.

**macOS or iPhone?**
Not at the moment: Windows, Linux and Android.

**Something doesn't work.**
See [Troubleshooting](modding/troubleshooting.md). To report a bug, [open an issue](https://github.com/DinoHunter213/Carnivores-Modding-API/issues/new/choose) — there
is a form for the PC and one for Android.

## Legal

Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age, their names and their data belong to Tatem Games. This project
is not affiliated with or endorsed by Tatem Games.

The documentation, the website, the example mods and the tools in this repository are released under the
[MIT License](LICENSE): use them, copy them into your own mods, change them. The license does not cover the games, their
names, their data or the screenshots of them (Tatem Games' art), nor the builds under Releases. The open-source
components of the builds and their licenses are listed in [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt).

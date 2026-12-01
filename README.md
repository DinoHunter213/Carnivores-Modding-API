<div align="center">

<img src="docs/assets/hunt-labels.jpg" alt="A Dinosaur Hunter HD hunt in the PC port, with a script mod's names and health bars over the dinosaurs" width="410">
<img src="docs/assets/iceage-hunt.jpg" alt="Two mammoths in a snowy forest in Carnivores: Ice Age, in the PC port" width="410">

# Carnivores: Dinosaur Hunter HD & Ice Age — PC port

**Two hunting classics in one program, on Windows and Linux: mouse and keyboard, any resolution, and mods for everything.**

[**Download**](https://github.com/DinoHunter213/Carnivores-PC/releases/latest) &nbsp;·&nbsp; [**Documentation**](https://dinohunter213.github.io/Carnivores-PC/) &nbsp;·&nbsp; [Modding guide](modding/README.md) &nbsp;·&nbsp; [Example mods](examples) &nbsp;·&nbsp; [Changelog](CHANGELOG.md) &nbsp;·&nbsp; [On Android](https://github.com/DinoHunter213/Carnivores-Android)

![Windows 10 / 11](https://img.shields.io/badge/Windows-10%20%7C%2011-2b6cb0)
![Linux x86-64](https://img.shields.io/badge/Linux-x86--64-c08a1e)
![Dinosaur Hunter HD + Ice Age](https://img.shields.io/badge/games-Dinosaur%20Hunter%20HD%20%2B%20Ice%20Age-2f7f8f)
![Lua 5.4 mods](https://img.shields.io/badge/mods-Lua%205.4-4a4aa8)
![Version](https://img.shields.io/badge/version-2.3.0-a33a2a)
![Docs and examples: MIT](https://img.shields.io/badge/docs%20%26%20examples-MIT-555)

</div>

---

The PC port of Tatem Games' **Carnivores: Dinosaur Hunter HD** and **Carnivores: Ice Age** (Android, version 2.0.1),
both in one program. Hunt dinosaurs, or mammoths, smilodons and bears in the snow: every hunting area, animal and
weapon of both games, with PC controls, a switch between the two on the main menu, and a modding system for both that
reaches from replacing a texture to writing whole new game modes in Lua.

> **Bring your own copy.** This project ships no game data. On the first start, the port asks for the
> **2.0.1 APK** of Carnivores: Dinosaur Hunter HD or of **Carnivores: Ice Age** (or both), checks what is inside and
> unpacks the game files from it, once per game. One program plays both; one game is enough.

> [!TIP]
> **On a phone?** [Carnivores (Modded) for Android](https://github.com/DinoHunter213/Carnivores-Android) plays both games with the same mod system: a mod
> made for the PC runs on the phone, and the other way round.

## Features

| Feature | |
|---|---|
| 🎮 **Two games, one program** | Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age in one executable, each with its own saves, settings and trophies. Install one of them or both. |
| 🔀 **Switch anytime** | **More → Switch to Ice Age / Dinosaur Hunter** on the main menu restarts in the other game. Not installed yet? The setup asks for its APK first. |
| 🦖 **Dinosaur Hunter HD** | All hunting areas, dinosaurs and weapons of 2.0.1, Hunt and Survive, the trophy room and the camera. |
| 🦣 **Ice Age** | Its 5 hunting areas and 17 animals (15 to hunt): mammoth, smilodon, woolly rhinoceros, bear, wolf, the yeti and more, its weapons and the trophy room. |
| 🖱️ **Made for PC** | Mouse look, every key and mouse button rebindable, fullscreen or any window size, new two-column main menus with Quit. Native Windows and Linux builds. |
| 🚫 **No store, no ads** | No in-app purchases, ads, video unlocks or online accounts in either game. Credits come from hunting; Ice Age is the full version, without the "Pro" upgrade. |
| 📁 **File mods** | Replace textures, models, sounds, maps and texts by dropping files with the game's names into a mod folder. |
| 📦 **Content packs** | New animals, weapons, maps and equipment in both games' hunt menus, every price and hunt rule, and where animals live — in herds or packs — in plain JSON. |
| 📜 **Lua scripting** | Every value of the creatures, weapons, the hunter, the weather and the hunt; events for everything; your own HUDs, windows and pages in the game's style; sounds, saves and settings, with a live console and hot reload. One mod can run in both games. |
| 🧠 **Custom AI** | Give any creature a new brain in Lua, built from the game's own movement, senses and attacks — or another species' AI. Zones, territories, herds that flee together and packs that hunt together. |
| 🎨 **Shaders and weather** | Colour grades, night vision and thermal, toon shading, CRT and VHS screens, your own post shaders and the game's GLSL edited live; rain, thunderstorms, snow and fog that fade in and out during a hunt. |
| 🌐 **Multiplayer mods** | Host or join a hunt: script mods get networking, and creatures and players are kept in sync. |

## Screenshots

<table>
  <tr>
    <td width="50%"><img src="docs/assets/menu.jpg" alt="The Dinosaur Hunter HD main menu"><br><sub><b>Dinosaur Hunter HD</b> — the new main menu, with MODS and QUIT</sub></td>
    <td width="50%"><img src="docs/assets/iceage-menu.jpg" alt="The Ice Age main menu"><br><sub><b>Ice Age</b> — the other game, in the same program</sub></td>
  </tr>
  <tr>
    <td><img src="docs/assets/iceage-huntmenu.jpg" alt="The Ice Age hunt menu with the mammoth selected"><br><sub><b>Ice Age's hunt menu</b> — 15 animals to hunt, from the wild boar to the yeti</sub></td>
    <td><img src="docs/assets/more-switch.jpg" alt="The More menu with Switch to Ice Age"><br><sub><b>More → Switch to Ice Age</b> — and back again</sub></td>
  </tr>
  <tr>
    <td><img src="docs/assets/arena.jpg" alt="Dino Arena"><br><sub><b>Dino Arena</b> — a whole game mode in one Lua file</sub></td>
    <td><img src="docs/assets/mod-menu.jpg" alt="The mod menu"><br><sub><b>The mod menu (F1)</b> — a mod's own admin panel</sub></td>
  </tr>
  <tr>
    <td><img src="docs/assets/setup.jpg" alt="The first start"><br><sub><b>The first start</b> — either APK in, or both; the game data out</sub></td>
    <td><img src="docs/assets/console.jpg" alt="The Lua console"><br><sub><b>The Lua console</b> — try the API while you play</sub></td>
  </tr>
</table>

## Play

1. **Download** the archive for your system from the [latest release](https://github.com/DinoHunter213/Carnivores-PC/releases/latest):
   `carnivores-pc-2.3.0-windows-x64.zip` or `carnivores-pc-2.3.0-linux-x64.tar.gz`.
2. **Unpack** it anywhere and start `carnivores.exe` (Windows) or `./carnivores` (Linux).
3. **Drop the 2.0.1 APK** of Carnivores: Dinosaur Hunter HD or of Carnivores: Ice Age onto the setup window (an
   `.apk`, or a `.xapk` / `.apks` bundle). Drop both at once to install both. The port checks each file by what is
   inside, tells which game it is and unpacks its data (`data` / `data-iceage` next to the game). It happens once per
   game.
4. **Play.** The program starts the game you played last (`--game dinohunter` or `--game iceage` chooses).
   **More → Switch to …** on the main menu starts the other game, and asks for its APK first when it is not installed.

### Requirements

| System | Needs |
|---|---|
| **Windows** | 64-bit Windows 10 or 11, a current graphics driver (OpenGL ES 2.0 through WGL, or desktop OpenGL 4.3) |
| **Linux** | 64-bit, glibc 2.43 or newer (Ubuntu 26.04 or a distribution of the same age), OpenGL ES 2 through EGL (Mesa or a vendor driver), X11 or Wayland, PipeWire / PulseAudio / ALSA |
| **Game data** | for each game you want to play, its 2.0.1 APK: Carnivores: Dinosaur Hunter HD (`com.tatem.dinhunterhd`), Carnivores: Ice Age (`com.tatemgames.iceage`) |

### Controls

The defaults, the same in both games — change any of them in **Options → Controls**.

| Key | Action | Key | Action |
|---|---|---|---|
| <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | move | <kbd>Shift</kbd> | run (hold) |
| mouse | look | left button | fire / take the picture |
| right button | binoculars (hold) | <kbd>B</kbd> | binoculars on / off |
| <kbd>Space</kbd> | jump | <kbd>1</kbd> … <kbd>9</kbd> | weapon slot |
| <kbd>R</kbd> | weapon out / away | <kbd>M</kbd> / <kbd>Tab</kbd> | map |
| <kbd>C</kbd> | call (hold: pick the species) | <kbd>Q</kbd> | resupply |
| <kbd>Esc</kbd> | the in-hunt menu, back | <kbd>Alt</kbd>+<kbd>F4</kbd> | quit |

Saves and settings live in `%APPDATA%\carnivores` (Windows) or `~/.local/share/carnivores` (Linux); Ice Age has its own,
`carnivores-iceage`.

## Modding

Mods are folders (or zip files) in the `mods` folder next to the game — one folder for both games. A mod can mix
three kinds of changes:

| | What it is | What it can do |
|---|---|---|
| **File mod** | files with the game's own names | new textures, models, sounds, maps, menu art, texts |
| **Content pack** | JSON files in `content/` (and `populations.json`) | new animals, weapons, maps and equipment in both games' hunt menus; every price, reward and hunt rule; where and how animals live: herds, packs, territories |
| **Script mod** | Lua code in `main.lua` | anything at run time: every value of the game's objects, custom AI, zones, game modes, HUDs (yours and the game's), menus and pages in the game's style, shops, events, multiplayer |

**Both games.** A mod's `mod.json` says which games it is made for: `"games": ["dinohunter", "iceage"]`, or just one
of them. Each game loads only its own mods; a mod without `"games"` is a Dinosaur Hunter mod, so older mods keep
working as they are. The Lua API is the same in both games; what differs is their content (species, maps, texts), and
`game.id()` (`"dinohunter"` or `"iceage"`) tells a script which game it runs in.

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

In the game: **MODS** on the main menu switches mods on and off and sets their order, **F1** opens the mod menu,
**`** opens the Lua console, and **F9** reloads every script — mid-hunt, too.

### Documentation

The full documentation is on the **[documentation site](https://dinohunter213.github.io/Carnivores-PC/)**, and in Markdown in [`modding/`](modding/README.md):

| Guide | What's in it |
|---|---|
| [Getting started](modding/getting-started.md) | a working mod in five minutes |
| [Mod folders, load order, file mods](modding/mods.md) | how mods are found, ordered and combined; replacing game files |
| [Both games](modding/mods.md#games) · [in scripts](modding/scripting.md#both-games) | the `games` tag, `game.id()`, what differs between Dinosaur Hunter and Ice Age |
| [Scripting basics](modding/scripting.md) | how a script runs: events, creatures, coordinates, menus and HUDs, the sandbox |
| [Content packs](modding/content.md) | new animals, weapons, maps and equipment; prices, rewards and hunt rules; one mod for both games |
| [Game data](modding/data.md) | every value of creatures, species, weapons, the hunter, equipment, weather and the hunt, undone when a mod is switched off |
| [Creature behaviour and AI](modding/behaviour.md) | events around every creature, the game's own creature functions, brains, Ice Age's AI toolkit for both games |
| [Zones, populations, herds and packs](modding/world.md) | areas and triggers, where and when animals appear, groups that move, flee and hunt together |
| [Menus and pages](modding/menus.md) | buttons and whole screens in the game's own style, its sprites and fonts |
| [Multiplayer and networking](modding/network.md) | hosting and joining, permission, messages, the automatic sync |
| [Lua API reference](modding/README.md#lua-api-reference) · [Events](modding/events.md) · [Types](modding/types.md) | every function, event and field |
| [Data file formats](modding/formats.md) · [The game's files](modding/files.md) | models, maps, sounds, textures, texts — and what every file is |
| [Examples](modding/examples.md) · [Troubleshooting](modding/troubleshooting.md) | recipes, and what to do when something does not work |

**Editor support:** [`modding/carnivores.d.lua`](modding/carnivores.d.lua) gives autocompletion and type checks for
the whole API in VS Code (with the *Lua* extension by sumneko) and any other editor using LuaLS.

### Example mods

Sixteen complete mods in [`examples/mods`](examples/mods), with a [gallery and screenshots](examples) — copy one into
your `mods` folder to try it. All but the Hunting Lodge run in both games.

| Mod | Kind | What it does |
|---|---|---|
| [**Guard Pet**](examples/mods/guard_pet) | script | press K for a pet with its own Lua brain that protects you; G sends it at what you aim at |
| [**Pet Raptor**](examples/mods/pet_raptor) | script | press K for a tame raptor (Ice Age: a wolf) that follows you with the game's own walking and idles |
| [**Boss Rex**](examples/mods/boss_rex) | script | press B: an armoured boss — a T-Rex, or in Ice Age a mammoth — that enrages, roars, calls helpers and darkens the sky |
| [**Living Herds**](examples/mods/living_herds) | script | herds that graze near water and flee together, raptor (wolf) packs with a territory that hunt together |
| [**Dino Arena**](examples/mods/arena) | script | team fights between dinosaurs (Ice Age: its animals): pens, a shrinking ring, hazards, bets, tournaments, a results page |
| [**Survival Waves**](examples/mods/survival_waves) | script | waves of packs that hunt you; three lives; your best wave is saved |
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
(`com.tatemgames.iceage`) — one of them, or both. The port checks the file by its contents — package, version, game
files and a fingerprint of key files — so it does not matter how the file is named or how it was packed, and it tells
which game it is. The older non-HD *Carnivores: Dinosaur Hunter* is a different game and is refused.

**Do I need both games?**
No. One game is enough: the port plays whichever you installed. You can add the other one later — drop its APK onto
the setup window, or pick **More → Switch to …**, which asks for it.

**Can I switch between the games?**
Yes, at any time on the main menu: **More → Switch to Ice Age** (or **Switch to Dinosaur Hunter**) restarts the
program in the other game. Each game keeps its own saves, settings and trophies. From the command line,
`--game dinohunter` or `--game iceage` chooses the game to start.

**Do my mods work in Ice Age?**
A mod runs in the games its `mod.json` names in `"games"`; without it, it is a Dinosaur Hunter mod and Ice Age leaves
it alone. Script mods usually only need the tag and `game.id()` where they name species; file mods and content packs
name a game's own files and species, so most of them are made for one game. See [Both games](modding/mods.md#games).

**Is any game data included?**
No. The games' pictures, sounds and maps belong to Tatem Games. The port reads them from your own APK, on your computer.

**macOS?**
Not at the moment: Windows and Linux only.

**Something doesn't work.**
See [Troubleshooting](modding/troubleshooting.md). To report a bug, [open an issue](https://github.com/DinoHunter213/Carnivores-PC/issues) with your system,
graphics card, which game, and the game's output (start it from a terminal, or `carnivores.exe > log.txt` on Windows).

## Legal

Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age, their names and their data belong to Tatem Games. This port is
not affiliated with or endorsed by Tatem Games.

The documentation, the website and the example mods in this repository are released under the [MIT License](LICENSE):
use them, copy them into your own mods, change them. The license does not cover the games, their names, their data or
the screenshots of them (Tatem Games' art), nor the builds under Releases. The open-source components of the builds and
their licenses are listed in [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt).

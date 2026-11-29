# Modding Carnivores: Dinosaur Hunter HD and Ice Age (PC)

The PC port of Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age loads **mods**: folders or zip files in the
`mods` folder, one folder for both games (a mod's mod.json says which games it is for: [Games](mods.md#games)).
A mod can do any mix of three things:

| | What it is | What it can do |
|---|---|---|
| **File mod** | game files with the same names as the originals | new textures, models, sounds, maps, menu art, texts |
| **Content pack** | JSON files in `content/` | new dinosaurs, weapons and maps in the hunt menu; every price, reward and hunt rule |
| **Script mod** | Lua code (`main.lua`) | anything at run time: spawn and control creatures, game modes, HUDs, menus, shops, events, multiplayer |

Mods combine: a "Velociraptor pack" can ship new models (files), make them huntable with prices (content) and give
them pack-hunting behaviour (script). In the game, **MODS** on the main menu switches mods on and off and orders them,
**F1** opens the mod menu (script mods' panels and settings), **`** opens the Lua console, **F9** reloads every script.

New here? Start with [Getting started](getting-started.md): a working mod in five minutes.


This is the Markdown edition of the documentation; the same, with search, is on the website.

## Guides

- [Getting started](getting-started.md)
- [Mod folders, load order, file mods](mods.md)
- [Scripting basics](scripting.md)
- [Examples](examples.md)
- [Content packs: species, weapons, maps, prices](content.md)
- [Multiplayer and networking](network.md)
- [Data file formats](formats.md)
- [The game's files](files.md)
- [Troubleshooting](troubleshooting.md)

## Lua API reference

- [Events](events.md): everything mods can react to
- [Globals and the sandbox](api/globals.md): print, require, on, inspect, class and the standard library a mod gets.
- [events (on, emit)](api/events.md): Listen for game events, add your own, talk to other mods.
- [game](api/game.md): The game's state: which game, stage, hunt, version, screen, messages.
- [player](api/player.md): The hunter: position, view, health, items.
- [world](api/world.md): Creatures: spawn, find, kill; fights, god mode; the ground.
- [camera](api/camera.md): A follow camera on any creature.
- [ui](api/ui.md): Windows, buttons, sliders, tabs, tables: Dear ImGui for mods, and the mod menu.
- [draw](api/draw.md): HUD drawing: text, shapes, bars, over the game.
- [hud](api/hud.md): The game's own HUD: hide, move or resize its parts, open and close the hunt's menu.
- [sound](api/sound.md): Play sounds, from the game or your mod.
- [keys](api/keys.md): Keyboard and mouse.
- [timer](api/timer.md): Run code later, or again and again.
- [mod](api/mod.md): Your own mod: files, saved data, settings, exports.
- [mods](api/mods.md): Other mods: their exports, the list, reloading.
- [net](api/net.md): Multiplayer: host, join, messages, the automatic sync, other players.
- [content](api/content.md): Species, weapons, maps, prices, rules and licences at run time; script AIs.
- [json](api/json.md): Read and write JSON.
- [math, string, table extras](api/extras.md): Helpers added to Lua's own libraries.
- [Types](types.md): Creature, Color, Species, Filter

**Editor support:** [carnivores.d.lua](carnivores.d.lua) gives VS Code (with the *Lua* extension) autocompletion and these docs while you type.

# Modding Carnivores: Dinosaur Hunter HD and Ice Age (PC)

Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age load **mods**, on Windows, Linux and Android alike: folders or
zip files in the `mods` folder, one folder for both games (a mod's mod.json says which games it is for: [Games](mods.md#games)).
A mod can do any mix of three things:

| | What it is | What it can do |
|---|---|---|
| **File mod** | game files with the same names as the originals, or glTF models from Blender ([glTF](gltf.md)) | new textures, models, sounds, maps, menu art, texts |
| **Content pack** | JSON files in `content/` | new dinosaurs, weapons and maps in the hunt menu; every price, reward and hunt rule |
| **Script mod** | Lua code (`main.lua`) | anything at run time: spawn and control creatures, game modes, HUDs, menus, shops, events, multiplayer |

Mods combine: a "Velociraptor pack" can ship new models (files), make them huntable with prices (content) and give
them pack-hunting behaviour (script). In the game, **MODS** on the main menu switches mods on and off and orders them,
**F1** opens the mod menu (script mods' panels and settings), **`** opens the Lua console, **F9** reloads every script.

New here? Start with [Getting started](getting-started.md): a working mod in five minutes. Script mods reach every
value of the game's objects (creatures, species, weapons, the hunter, the weather, the hunt): [Game data](data.md).

Creatures' minds are open too: [Creature behaviour and AI](behaviour.md) shows the events around every creature and the
hunter, the game's own creature functions, brains that replace a species' AI and Ice Age's AI toolkit for both games.
[Zones, populations, herds and packs](world.md) decide where and when animals live and let them move, flee and hunt in
groups, and [Menus and pages](menus.md) adds buttons and whole screens in the game's own style. The picture is open as
well: [Shaders](shaders.md) colours, styles and bends the world, adds screen effects and your own post shaders, and
replaces the game's shaders while it runs, and [Weather](weather.md) brings rain, thunderstorms, snow and fog, fading in
and out over the map's own weather.


This is the Markdown edition of the documentation; the same, with search, is on the website.

## Guides

- [Getting started](getting-started.md)
- [Mod folders, load order, file mods](mods.md)
- [Scripting basics](scripting.md)
- [Examples](examples.md)
- [Creature behaviour and AI](behaviour.md)
- [Content packs: species, weapons, maps, prices](content.md)
- [Menus and pages in the game's style](menus.md)
- [Game data: every field from Lua](data.md)
- [Shaders: the picture from Lua](shaders.md)
- [Models from Blender: glTF](gltf.md)
- [Multiplayer and networking](network.md)
- [Zones, populations, herds and packs](world.md)
- [Weather: rain, storms, snow and fog](weather.md)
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
- [touch](api/touch.md): On-screen buttons for a phone (since API 3).
- [timer](api/timer.md): Run code later, or again and again.
- [mod](api/mod.md): Your own mod: files, saved data, settings, exports.
- [mods](api/mods.md): Other mods: their exports, the list, reloading.
- [net](api/net.md): Multiplayer: host, join, messages, the automatic sync, other players.
- [content](api/content.md): Species, weapons, maps, prices, rules and licences at run time; script AIs.
- [json](api/json.md): Read and write JSON.
- [math, string, table extras](api/extras.md): Helpers added to Lua's own libraries.
- [weapons](api/weapons.md): Weapon definitions and the shot's spread, range and recoil (since API 3).
- [equipment](api/equipment.md): The hunter's equipment in this hunt: switch it on and off (since API 3).
- [hunt](api/hunt.md): This hunt: credits, cooldowns, resupplies, the call, trophies, statistics, ships, rules (since API 3).
- [profile](api/profile.md): The player's profile: credits, relocations, resupplies, trophies, statistics (since API 3).
- [ai](api/ai.md): The AI toolkit: brains, Ice Age's AI helpers for any creature, species brains.
- [menu](api/menu.md): The game's own menus: buttons in its style, pages, the game's buttons hidden or moved, menu events.
- [zone](api/zone.md): Named parts of the map: circles, boxes, polygons, terrain regions; enter / leave events (since API 3).
- [group](api/group.md): Herds and packs: groups that follow a leader, share alerts, flee and hunt together (since API 3).
- [population](api/population.md): Where and when species live: counts, places, herds and packs, respawns (since API 3).
- [shader](api/shader.md): The game's shaders: world and screen effects, your own post shaders, live GLSL.
- [weather](api/weather.md): Rain, thunderstorms, snow, fog and the cloud cover, with presets that fade the map's weather in and out (since API 4).
- [Types](types.md): Creature, Color, Species, Filter

**Editor support:** [carnivores.d.lua](carnivores.d.lua) gives VS Code (with the *Lua* extension) autocompletion and these docs while you type.

# Mod folders, load order, file mods

## Where mods live

Every mod is a **folder** or a **.zip file** in the `mods` folder next to the game's executable. Both games of the PC
port, Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age, share this one folder; each game loads only the mods made
for it ([Games](#games)):

```text
carnivores.exe            (or carnivores on Linux)
data/                     Dinosaur Hunter's own files (made by the first-run setup from your APK)
data-iceage/              Ice Age's own files
mods/
  modlist.txt             the load order (the game writes it)
  hello/                  a mod as a folder
    mod.json
    main.lua
  RaptorPack.zip          a mod as a zip (the same files inside)
```

A zip is unpacked by the game into `mods/.unpacked/` (again whenever the zip is newer). Its id is the zip's file name,
`RaptorPack.zip`. Inside the zip, `mod.json` and `main.lua` sit at the top, or in the one folder that holds the whole
mod (a zip made from the mod's folder): the game then reads the mod from that folder. A folder that holds nothing but
the mod's own folder (`mods/hello/hello/mod.json`) is read the same way. The game files a mod replaces may sit in any
folder inside it.

To delete a mod, select it in the Mods screen and press **Remove...**: its folder (or zip) goes, its saved data and
settings stay. A mod that came from the phone's *Use a folder* folder is deleted there instead.

### From the community site

The Mods screen's **Community mods** tab (from 2.5.0) lists the mods submitted to the
[community site](https://dinohunter213.github.io/Carnivores-Community-Mods/) that run in your game and its version:
Ice Age mods in Ice Age, nothing that needs a newer game (**All games and versions** shows the rest). **Install**
downloads a mod, checks it against the site's checksum and puts it into `mods/<id>/` (a folder named by its id on the
site), switched on at the end of the load order; the mods it requires come with it. **Update** appears when the site
has a newer version, **Remove** deletes it (its saved data and settings stay). The game contacts the site only once
you open the tab. On Linux it uses the system's libcurl, which nearly every desktop has.

When something keeps a mod from working, the Mods screen shows its name in orange; select it to read why (a `main.lua`
saved as `main.lua.txt`, a `mod.json` that is not valid JSON, the mod's folder buried deeper inside, a mod with nothing
but `mod.json`). The log says the same in lines starting `mods: <id>:`.

### On an Android phone

The Android edition keeps its mods folder in `Android/data/io.github.dinohunter213.carnivores/files/mods`, which file
managers cannot open on Android 11 and later (a computer over USB can). Three ways to get mods there:

- **Import mod (.zip)** in the MODS screen (Installed tab): pick the zip with the system's file picker.
- **Open with** / **Share**: tap a downloaded mod zip (in the browser's downloads or a file manager) and choose
  *Carnivores (Modded)*; the MODS screen opens and imports it.
- **Use a folder...** (for modders), in the same tab: pick a folder of your phone, e.g. `Download/mods`. Its mods
  (sub-folders and zips) are copied into the app's mods folder at every start and on *Reload scripts*: new and changed
  files are copied, files you deleted there are deleted from the copy. Keep the mods in that folder: a mod you delete
  there is deleted from the game too. Edit a mod's Lua in any editor app, then tap *Reload scripts*. *Stop using this
  folder* keeps the copies as they are.

An imported zip must be a mod: `mod.json` at its top (the zip is used as it is), or inside the one folder that holds
the mod (unpacked into a folder mod of that name). A mod of the same name is replaced only when you say so. After an
import, *Apply* loads it.

**The mods' buttons.** Script mods give their keys on-screen buttons on a phone. A button a mod puts in a place of its
own stays there; the others line up on the right, and when there are more than four of those, they go into the tray of
one **MODS** button there: tap it for the mods' buttons, grouped by mod (`<` and `>` turn the pages when they do not all
fit), tap a button to use it, or tap beside the tray to close it. **ARRANGE** in the tray (or the mod menu's
**Buttons** tab) chooses per mod: *Auto*, the *Mod's own* place on the screen, always in the *Tray*, or *Hidden*; the
arrows change the order of the mods, the number says how many lined-up buttons may stay on the screen (*all*: no
tray), and **Hide the MODS button** takes the button off the screen with its tray's buttons (the mods' tabs in the
mod menu stay). The choices are kept with the game's settings.

### Carnivores 2 mods (Modders Edition and classic)

A mod made for the 1999 PC game Carnivores 2, for its community *Modders Edition* engine or for the original, works as
it comes: put its folder or zip into `mods/` as you downloaded it (it needs no `mod.json`: its `HUNTDAT` folder with
`_RES.TXT`, a few folders deep at most, is enough). On the next start the game converts it once into
`mods/.converted/<name>/` (a second or two) and plays it like any mod: its animals on the game's AIs, its weapons, its
areas as maps, menu pictures rendered from its models, its main menu painting and its hunt and options screens behind
the game's menus, its start credits, equipment cards and prices, its decoy calls, and its footsteps and death screams in
place of the game's (while the mod is on). On its maps the hunter walks as in Carnivores 2: over its bridges and
platforms and onto low rocks, stopped by the same objects, sliding off the same slopes, at its walking, running and
swimming speeds and with its jump ([`classic_movement`, `walkable`, `bound_boxes`](formats.md#general)). The glass of a
weapon's sight is see-through (its reticle stays); a weapon with a magnifying scope (`optic` 2 or more) aims through
the sniper rifle's scope view. A changed mod is converted again. `IMPORT-<id>.md` in the converted folder lists what was carried over and what was not (spawn
tables, per-area and per-time changes are not yet; its fish, mosasaurs and ichthyornis take the
[swimming AIs](content.md#swimming-creatures)); its section "settings" names every setting of
`_RES.TXT` / `_MENU.TXT` that it does not carry over, that MEE itself ignores, or that no MEE engine reads (a typo; keys
are read the way MEE reads them: anywhere in the line, case-sensitive). In the Mods screen a converted mod carries a **MEE**
badge (**C2** for a mod of the original game), and its details say how much came over; **What is different** lists what
was left out.

**The hunt menu.** A Modders Edition mod's species page is its own hunt list, the characters of its `_MENU.TXT` (whatever the
mod lists there: categories such as "Small Herbivores" ... "Large Carnivores", or single dinosaurs): each entry is a
[hunt choice](content.md#hunt-choices) with the mod's name, price, card (`MENU/TXT/DINOn.TXM`, with the bars of its senses)
and picture (`MENU/PICS/DINOn.TGA`; without one, a picture of one of its animals). Licensing and picking one hunts it as
in MEE: on the mod's maps its spawn rules bring that entry's animals (per map and time of day), the decoy call is the
entry's (`CALLn`) and the animals whose `callNo` / `fearCall` name it come to it or flee, and the radar shows what the mod
marks for it (`radar = TRUE` in its `charN` blocks). The animals themselves are not in the menu: they come by the mod's
rules (a creature the mod brings only at night comes only at night, whatever is hunted), and each one with a trophy (`tropinfo`, `tropgroup`) is
a trophy when shot, at its full score, chosen or not. On another mod's map or the game's own the entries are drawn faded.
A mod without spawn tables, and a classic Carnivores 2 mod, keep one entry per hunt species.

**Add-on packs.** Many Carnivores 2 downloads are not whole mods but a creature or two to paste into the game's own
`_RES.TXT` ("insert the following text into the main _RES.txt file, replacing the lines for the Spinosaurus"): a
`HUNTDAT` with a `.CAR`, its calls and a `_RES.TXT` holding only creature blocks (and maybe weapon blocks), without
maps. Put it into `mods/` the same way: nothing needs pasting. Each creature is **added** as a new species, none of
the game's is replaced (the report says "add-on: N creatures added"). A hunt species (AI 10 and up) can be hunted on
every map, the game's and other mods', at the licence price of the species whose AI it uses (a creature of AI 16:
the Spinosaurus' price), with a card made from its stats and a picture of its model; when the add-on ships the calls
`CALLn_A/B/C.WAV`, a card `DINOn.TXM` or a picture `DINOn.TGA` of the 1999 hunt slot it takes the place of (n = AI - 9;
in any of its folders) they are used. Its ambient animals join the game's ambient animals, a resident (AI 6, the
Brachiosaurus kind) lives on the game's maps beside the Brachiosaurus. The game places the add-on's animals as its
own: license the species and it is in the hunt.

**Survival mode.** A Modders Edition mod that has MEE's survival mode (characters with a `survivalIndex`, the area's
`survivalPlayerX` / `Y` / `A` and `survivalDinoXMin` ... `YMax`, common `survivalArea`, `survivalWeapon`, `survivalDTM`)
gets one more map in the hunt menu after its own: *Area N Survival*. NEXT on its map page starts it at once, free (no
species or weapon page): the hunter stands at the mod's start place, facing its way, with the mod's survival weapon in
his hands and at its time of day, and waves of the mod's survival animals come for him from its spawn box, the next as
soon as every animal of the last is dead, until he dies; a page then shows the waves survived and the best so far
(kept with the mod). Each wave is bigger, as in MEE: wave w is worth 2^w points, the animal of `survivalIndex` i costs
3^(i-1), the dearest first. As in MEE he cannot walk or jump (he turns and shoots), the rounds never run out, no credits
are earned, there is no relocation or supply drop, the binoculars are off, no animal flees and the bodies sink into the
ground; the area's per-area and per-time changes and its snow apply. Different from MEE: the body of a hunt species is
taken by the drop ship as the game's trophy (worth nothing; a hunter who leaves alive keeps it), a plant eater comes at
him by the game's charge and kills only within its kill reach, within 12 cells of him an animal's own AI does the
attack, the view range is the game's own (MEE: its farthest), the weapon still sways and kicks and a scope does not
start raised, and a wave takes at most 254 animals (MEE stops with an error there). The mod's `charN` blocks see its
first hunt entry chosen (slot 0, MEE's own default).

## mod.json

Optional, but every published mod should have one:

```json
{
  "name": "Raptor Pack",
  "version": "1.2.0",
  "author": "Nedry",
  "description": "Smarter raptors that hunt in packs, and two new raptor species.",
  "games": ["dinohunter"],
  "main": "main.lua",
  "api": 1,
  "requires": ["uilib"],
  "optional": ["scoreboard"]
}
```

| Field | Meaning |
|---|---|
| `name` | shown in the Mods screen and the mod menu (default: the id) |
| `version` | any text; shown next to the name |
| `author` | shown in the Mods screen |
| `description` | shown in the Mods screen |
| `games` | the games the mod is made for: `["dinohunter"]`, `["iceage"]` or `["dinohunter", "iceage"]`; without it, Dinosaur Hunter only ([Games](#games)) |
| `main` | the Lua file that starts the mod (default `main.lua`); no main file = not a script mod |
| `api` | the lowest modding API version the mod needs (`game.apiVersion()`); an older game shows the mod as failed with the reason instead of running it |
| `requires` | ids of mods it cannot work without: it loads after them, and does not run when one is missing, off or failed |
| `optional` | ids of mods it uses when they are there: it loads after them |

JSON comments (`//`) and trailing commas are allowed in every JSON file the mod loader and the Lua API read.

## Games

The PC port runs two games: Carnivores: Dinosaur Hunter HD (`"dinohunter"`) and Carnivores: Ice Age (`"iceage"`).
Each is its own copy of the game; one `mods` folder serves both, and mod.json `"games"` says which game a mod is for:

```json
{ "name": "Creature Labels", "games": ["dinohunter", "iceage"] }
```

- A mod **without `"games"`** (or without a mod.json) is a Dinosaur Hunter mod: the mods made before Ice Age came keep
  working as they are, and Ice Age leaves them alone.
- Each game **sees only its own mods**: the Mods screen lists them, only they load (files, content packs, scripts),
  `mods.list()` returns them. The other game's mods stay in the folder and in `modlist.txt`, untouched; the mod menu's
  **Installed** tab (F1) lists every mod with its games.
- A mod for both games runs the same scripts in each; `game.id()` tells it which game it is in, so it can pick species
  (`"trex"` or `"mammoth"`), texts or maps. The species of each game are in the
  [species tables](api/world.md#species).
- File mods and content packs name game files and species, which differ between the games (Ice Age has its own
  animals, five maps, its own texts: [The game's files](files.md#ice-age)), so most of them are made for one game.

## Load order

The Mods screen (main menu → **MODS**) lists every mod with a checkbox (on / off) and arrows (order). **Apply** saves
the order to `mods/modlist.txt` and reloads the scripts. The file is plain text: one mod id per line, top first,
`-` in front of a switched-off mod:

```text
# Load order: later lines win. A leading '-' switches a mod off.
# One list for both games: each game loads the mods whose mod.json "games" names it.
HuntersPack.zip
hello
-old_test_mod
```

**Later wins.** When two mods have a file with the same name, the one lower in the list is used; the Mods screen shows
these conflicts. Scripts (`.lua`) and content packs' `.json` files are read from each mod's own folder, so every script
mod's `main.lua` is its own and never a conflict. Script mods load in list order too, and content packs apply in list order (a later pack overrides
the same entry of an earlier one). New mods are added at the end, switched on.

## File mods: replacing and adding game files

The game opens its files **by file name only**: the folders inside `data/` do not matter for lookups. So a mod file
named like a game file replaces it, wherever it sits in the mod:

```text
mods/BlueRex/tirex.cat        replaces the T-Rex (model, animations and sounds)
mods/QuietGun/shot1.wav       replaces a gunshot sound (example name)
```

A file with a new name is simply added; content packs and scripts use added files (new models, sounds, maps).

What can be replaced, and the formats: [The game's files](files.md) lists every file group, and
[Data file formats](formats.md) documents each format byte by byte.

**When changes apply:** files are looked up again when you switch a mod on or off, or press Look again, in the Mods
screen. Textures and sprite files the game already shows (the menu art, buttons, icons) change at once when the mods
are applied (a mod switched off gives the game's own back), and so do the sounds already loaded: the menu music
(`menumusic_cmpr.wav`) changes on the spot, and the hunter's sounds (`hwalk*`, `footw*`, `hum_die*` ...) and the other
loaded sounds play the new file from then on. The hunt menu, even when it is open, shows the maps, species and weapons
of the mods switched on at once; what you had chosen stays chosen while its mod is on, and a choice whose mod went
falls back as on a fresh menu (the first map, no species, the first weapon). Files loaded for a hunt (the current map,
species already in memory) change the next time the game loads them (the next hunt, for maps and creatures), fonts
after a restart.

Files a mod's scripts read with `mod.read`, or sounds it plays with `sound.play`, are found the same way, so a
script mod can ship its own `.wav` files and JSON data.

## Mod data and settings

Script mods save their data with `mod.save` into the game's save folder, `moddata/<id>.json`; settings declared with
`mod.setting` go to `moddata/<id>.settings.json`. The save folder is `%APPDATA%\carnivores` on Windows and
`~/.local/share/carnivores` on Linux; Ice Age has its own, `carnivores-iceage`, so a mod for both games keeps separate
data and settings in each. Deleting a mod's files there resets it.

## Publishing a mod

- Zip the mod's folder contents (or the folder) as `YourMod.zip`; players drop it into `mods`.
- Or submit it to the [community site](https://dinohunter213.github.io/Carnivores-Community-Mods/) (**Submit a mod**):
  once it is approved, players find it in the game's Community mods tab and install it with one tap.
- Never include the game's own files unchanged: players have them already, and they are Tatem's. Ship only your own
  or changed files.
- Give the mod a `mod.json` with a version and its `"games"`, and say in the description which other mods it needs.

# Content packs: species, weapons, maps, prices and rules

The game keeps every species, weapon and map, and every price and hunt rule, in a **content registry**. Each entry
has a string id. The game's own content comes first (the built-ins); then
every enabled mod adds entries or changes them with small JSON files. Mods can:

- **add** new dinosaurs (with their own model / animations / sounds, or the game's files reused), new weapons and new
  maps; they appear in the hunt menu, with licences, prices, cards, calls and trophies; and new [equipment](#equipment-contentequipmentjson)
  for the hunt menu's option buttons;
- **change** any field of a built-in or of another mod's entry: stats, prices, names, files, icons, spawning;
- change **the economy and the hunt rules**: every price, the credits a trophy is worth, spawn counts, bonus species.

No code is needed: content packs are JSON files. Scripts can do the same at run time with the
[`content`](api/content.md) table. Examples using only files the game already has are in `examples/mods/` (copy a
folder into `mods/`):

| Mod | Shows |
|---|---|
| `alpha-trex` | a new species in each game (`content/dinohunter/`, `content/iceage/`): a bigger, tougher T-Rex (the T-Rex's `tirex.cat` and AI) and an alpha sabertooth (Ice Age's `smilo.cat` and AI), each with its own name, card, price, score, tinted icon; a script gives it armour and a roar |
| `raptor-fjords` | a new map for both games: the Vengar Fjords as the Raptor Fjords, in Ice Age Dry Nodus Lake as the Wolf Fjords (shared fields in `content/maps/`, the rest in `content/dinohunter/` and `content/iceage/`), dawn / night only, its own ambient creatures and licensable species; its `populations.json` gives raptor packs (wolf packs) dens beside the water and herds that graze along the shores ([populations](world.md#populations)) |
| `elephant-gun` | a new weapon in the rifle's slot for both games, with its own `.cat` (each game's rifle model, the double-barrel shotgun's blast); the shared file holds the weapon, the game folders its price and card |
| `cheap-hunting` | rules for both games: a shared `rules.json` (half prices, better trophies, ten species per hunt) and each game's own (Dinosaur Hunter: a cheaper T-Rex, cheaper supplies, more dinosaurs; Ice Age: a cheaper bear and yeti, more animals) |
| `ice-age-lodge` | Ice Age: a new animal (the wolf's model, scaled up), a new piece of equipment, and a page of the menu API |

## Both games

Each game has its own registry with its own built-ins (the [ids](#ids) below); a content pack names the game it is
for in mod.json (`"games": ["iceage"]`, [Games](mods.md#games)), since its species, maps and files are a game's own; a
pack for both games puts what differs in per-game folders ([below](#one-mod-for-both-games)).
In **Carnivores: Ice Age** the registry holds its 17 animals, its 8 weapons, its 5 maps and its 4 pieces of equipment,
and everything on this page works as in Dinosaur Hunter: new animals, weapons and maps get cells in its hunt menu (on
further pages when the grid is full) with their names, cards, pictures and prices; changes of built-ins (stats,
senses, scale, flags, calls, names, cards, icons, prices); `rules.json` (score fields, `balance`, `priceScale`,
`ammoScale`, `maxSpecies`, the hunt rules); a map's `terrain` and `times`; trophies and the side file of the save. One
difference is the game's own: Ice Age has **no licences**. A price there is what choosing the entry costs a hunt, against
the hunter's credits (its hunt menu shows "cost" and "Your Account"; an entry the credits do not cover cannot be
chosen), and nothing is bought. `examples/mods/ice-age-lodge` is an Ice Age content pack; `alpha-trex`, `elephant-gun`,
`cheap-hunting` and `raptor-fjords` are made for both games ([below](#one-mod-for-both-games)).

### One mod for both games

A content pack for both games (`"games": ["dinohunter", "iceage"]`) keeps what the games share in `content/` and what
differs in `content/dinohunter/` and `content/iceage/`. These two folders have the same layout as `content/` (`species/`,
`weapons/`, `maps/`, `equipment/`, `rules.json`), and each game reads only its own:

```text
content/species/deinonychus.json             shared: name, file, price, card ...
content/dinohunter/species/deinonychus.json  {"ai": "velociraptor"}
content/iceage/species/deinonychus.json      {"ai": "wolf", "score": 20}
content/iceage/maps/frozen_valley.json       a map for Ice Age only
```

A game's file with the same name as a shared one is merged into it before it is read: its fields win, and objects
(`card`, `balance` ...) merge field by field. A game's file with a name of its own is one more file, for that game
only. Species, map and weapon ids are each game's own (the [ids](#ids) below), so an `"ai"`, `"copy"` or `"base"`
that names a built-in belongs in the game's folder. A new species with its own `"file"` and a script brain
([Behaviour](behaviour.md)) needs no game folder at all.

## Files

A mod is a folder (or zip) in `mods/` (see the Mods screen; `mods/modlist.txt` is the load order). Its content JSON:

```
mods/<mod>/content/species/*.json
mods/<mod>/content/weapons/*.json
mods/<mod>/content/maps/*.json
mods/<mod>/content/equipment/*.json
mods/<mod>/content/rules.json
```

- A file holds one entry (an object with `"id"`) or a list of entries. Files are read in name order, mods in load order;
  a later mod wins. `//` and `/* */` comments and trailing commas are allowed. Texts are UTF-8.
- **Same id = change.** Only the fields given change; everything else stays as the game (or an earlier mod) has it.
- **New id = add.** The new entry starts as a **copy of a template** and then takes its own fields:
  species copy `"copy"`, else their `"ai"` species; weapons copy `"copy"`, else their `"base"` weapon; maps copy
  `"copy"`, else the built-in map of their `"terrain"`. So a variant needs only the fields that differ.
- A new entry needs its defining field (species `"ai"`, `"copy"` or `"file"`; weapons `"base"`, `"copy"` or `"file"`;
  maps `"terrain"` or `"copy"`). Without one, the entry is taken as a change of an entry that is not there (its mod is
  off): the log says so and nothing happens.
- Other files of the mod (`.cat`, `.3dn`, `.ani`, `.wav`, `.tga`, `.man`, `.rst`, sprite `.cfg` ...) are found by
  their bare name like any mod file, wherever they sit in the mod. `content/**/*.json` is not put into that file index.
- The game's log prints a `content:` line per entry: new / changed, its type slot, file and the mod (start the game
  from a terminal to see it, or `print(content.report())` in the console).

## Ids

Lowercase; spaces become `_`. Built-ins of **Dinosaur Hunter**:

- species: `moschops gallimimus dimorphodon pteranodon dimetrodon brachiosaurus` (ambient), `parasaurolophus
  ankylosaurus stegosaurus allosaurus chasmosaurus velociraptor spinosaurus ceratosaurus trex pachycephalosaurus
  amargasaurus oviraptor troodon utahraptor carnotaurus gigantoraptor coelophysis iguanodon` (the 18 hunt dinosaurs,
  menu order), `dilophosaurus` (in the game's data but never used by it; the port's world API spawns it). Aliases:
  `t-rex`, `tyrannosaurus`, `pachycephallosaurus`, `raptor`.
- weapons: `pistol shotgun dbshotgun xbow rifle sniper camera revolver` (`camera` = the observer's photo camera,
  hidden in the menu). Aliases: `crossbow`, `double_barrel`.
- maps: `area1` (Delphaeus Hills) `area2` (Fort Ciskin) `area3` (Vengar Fjords) `area4` (Manya Jungle) `area5` (Mount
  Ravan) `area6` (Ravaren's Bridge) `area7` (Nibelungen Paradise).

Built-ins of **Ice Age**:

- species: `pig archaeopteryx` (ambient; the Archaeopteryx flies), `brontoteriy wildboar wolf rhinoceros diatryma deer
  smilodon mammoth bear indricothere hyaenodon bigfoot doedicurus andrewsarchus titanis` (the 15 hunt animals, types
  116-130, menu order). Aliases: `yeti`, `megaloceros`, `boar`, `wild_boar`, `hog`, `rhino`, `woolly_rhinoceros`,
  `indricotherium`, `brontotherium`, `sabertooth`. A new species without `"ai"` / `"copy"` copies the `wolf`.
- weapons: the same ids as Dinosaur Hunter.
- maps: `area1` (McRath Island) `area2` (Ravaren's Bridge) `area3` (Ring of Infernus) `area4` (Dry Nodus Lake) `area5`
  (The Giant's Boot); no residents. The rules' ambient species are `pig` and `archaeopteryx`, the bonus pool the
  first seven hunt animals (`brontoteriy` .. `smilodon`), as the game picks them.

## Common fields

| Field | Type | Meaning |
|---|---|---|
| `id` | string | required |
| `copy` | id | template of a new entry (see above) |
| `name` | text | menu / HUD name |
| `info` | text | the menu card (species: `%d` = the score) |
| `price` | int | licence price in credits (0 = free, unlocked) |
| `hidden` | bool | not in the hunt menu (built-ins too) |
| `order` | int | sort key of the added entries on the extra menu pages |
| `icon` | sprite / `.tga` | the menu cell picture (unlocked) |
| `iconLocked` | sprite / `.tga` | the locked picture (silhouette); default: `icon` |
| `iconColor` | `[r, g, b]` or `[r, g, b, a]` | tint of the menu cell (0-255) |

**Texts** are a string (`"Alpha T-Rex"`), an object by language (`{"en": "...", "de": "...", "fr": "...", "es":
"..."}`: the game's language, else English, else any), or a key of the game's `strings.csv` (`"STR_T_REX"`). The game's
fonts are Latin-1: other characters show as `?`. `\n` breaks lines (the cards are right-aligned, about 45 characters
wide).

**Icons**: the name of a sprite the game has (`button_dino_active_9` is the T-Rex's cell, `button_weapon_active_5` the
rifle's, `button_area_active_3` the third map; the `_inactive_` ones are the locked pictures), a sprite from a sprite file
of the mod (list it in rules.json `"sprites"`, the game's `.cfg` format: `sprite name { texture = "file" tc_x = 0 tc_y =
0 tc_width = 90 tc_height = 100 }`, textures are `.tga`), or a `.tga` file name (the whole picture fills the cell: 180 x 200
pixels like the game's own cell pictures, or 90 x 100).

## Species (`content/species/*.json`)

| Field | Type | Meaning (CharacterInfo field) |
|---|---|---|
| `ai` | species id, `"scripted"`, a swimming AI, or (Dinosaur Hunter) an Ice Age animal | whose AI drives it. It also decides the game's per-type rules (T-Rex shot / noise reactions, Brachiosaurus water places, the death camera of big predators, sound radii). The `.cat` must have the animations in **that species' order** (a copy of its `.cat` is the safe start). `"fish"`, `"mosasaurus"`, `"seabird"`: the built-in [swimming AIs](#swimming-creatures); `"wolf"`, `"mammoth"` ... in Dinosaur Hunter: [Ice Age's AIs](#ice-ages-ais-in-dinosaur-hunter) |
| `swim` | object | the swimming AI's fields ([below](#swimming-creatures)) |
| `scripted` | bool | a script drives it (`content.drive`); the base AI runs while no script takes it |
| `file` | string | `characters/<file>.cat`: model, animations, sounds (`"tirex"` reuses the T-Rex's) |
| `health` | number | health (`health0`; T-Rex 1024: only a shot in the eye kills it) |
| `score` | number | trophy points |
| `mass` | number | tons: trophy and binoculars weight x scale², world-API fight damage |
| `size` | number | metres: trophy length x scale |
| `radius` | number | body radius the hunter collides with |
| `smell`, `hearing`, `sight` | number | senses (about 0.3-1): higher notices the hunter from farther; the card's bars |
| `carryHeight` | number | drop ship carry height |
| `scale` | `[min, max]` or number | body scale range (`scale0`, `scaleA`); `scaleMin` / `scaleRange` set them apart |
| `flags` | int | 1 huntable (trophy), 2 dangerous (predator), 4 flying; or `huntable` / `dangerous` / `flying` booleans |
| `calls` | list of `.wav` names | its decoy calls (up to 3); without: the game's `call<N>_a/b/c` of its AI species |
| `callVariants` | int | how many of the game's calls it has (1-3) |
| `hunt` | bool | a hunt species: in the hunt menu, with licence, call and trophy (new species: true). `false`: not in the hunt menu and no licence of its own; still a trophy when `huntable` (in full: [below](#hunt-choices)) |
| `choice` | bool | a [hunt choice](#hunt-choices): a hunt-menu entry that is no creature (a new entry only) |
| `card` | object | composes the card when there is no `info`: `length`, `weight`, `diet`, `danger` texts; score and the senses' bars are added |
| `maps` | list of map ids | the maps it lives on (empty = every map); on other maps it cannot be picked |
| `spawnWeight` | number | chance to be picked among the hunt's species (1) |
| `skipChance` | number | a pick is dropped with this chance (T-Rex, Spinosaurus, Ceratosaurus 0.5) |
| `group` | `[min, max]` | group size (Coelophysis 3-5) |
| `groupChance` | number | a group spawns with this chance (Coelophysis 0.7) |
| `trophyPriority` | int | which trophy a new one replaces first when the trophy room is full (higher is kept; Parasaurolophus 0 .. T-Rex 17) |
| `bloodColor` | `[r, g, b]` or `"#rrggbb"` | its blood trail's colour in full light ([below](#looks-blood-radar-binoculars-trophy-pose); the game's red is `[102, 0, 0]`) |
| `radar` | bool | `true`: on the radar map whenever the radar is on, hunted or not; `false`: never, even when licensed. Without: the game's rule (the hunt's licensed species) |
| `radarColor` | `[r, g, b]` or `"#rrggbb"` | its mark on the radar map (the game's: a yellow dot) |
| `radarMark` | text | drawn on the radar map instead of the dot, in `radarColor`: `"?"` for a creature whose kind the hunter should not know (up to 8 characters) |
| `scannable` | bool | `false`: the binoculars (and the camera's viewfinder) show no name, weight or distance for it; they look past it |
| `trophyPose` | object or list | its pose in the trophy room: animation, turn, height ([below](#looks-blood-radar-binoculars-trophy-pose)); a list: its first trophy takes the first pose, the second the second ... |
| `walkSpeed`, `runSpeed`, `jumpSpeed`, `swimSpeed`, `flySpeed`, `glideSpeed` | number | how fast it moves while that animation plays, in units per millisecond times its scale ([below](#motion-speeds-kill-reach-calls-charge)); without: its AI's own |
| `fleeTurnSpeed` | number | its turning while alarmed (fleeing or charging), times its AI's (1) |
| `killRadius` | number | its AI kills the hunter this close (units, measured as its AI measures him); 0: never |
| `answersCalls`, `fearsCalls` | list of species ids | the decoy calls it answers (comes closer) / that alarm it; without: the game's rules |
| `charge`, `chargeWhen` | number, text | a plant eater that flees: while alarmed it runs at the hunter instead when he is this close, and kills him within `killRadius`; `"always"`, `"hurt"` (only once it is hurt), `"unhurt"` |
| `animSets` | object | animation sets: idle groups with chances, several death and kill animations (with the hunter's body in each kill), look / sniff / roar lists ([below](#animation-sets-and-the-kill-scene)); without: its AI's own |
| `killCamera` | object | where the death camera looks and how far it circles when this species kills the hunter, on land and in water; without: the game's |
| `hunterModel` | species id or list | the model the hunter's body has in this species' kills: the first listed species that lives on the hunt's map; without: the game's hunter |

A new species gets a free CharacterInfo slot (36 and up, not 41); the log names it. It is loaded when a hunt needs it
(and unloaded after), or when the world API / a script spawns it.

### Swimming creatures

The game has no water animals of its own; three built-in AIs, after those of the Carnivores 2 Modders Edition engine,
make any model one. A species picks one with `"ai"` and tunes it with `"swim"`:

- **`"fish"`** swims in water of its depth range, between the surface and the bottom, turns at the shores, now and then
  rises to the surface for an idle. A hunter swimming within its `range` makes it flee (with `"attacks": true` it hunts
  him instead and bites within `killRange`). Its body sinks to the bottom (`"floats": true`: it rises and floats belly up).
- **`"mosasaurus"`** (alias `"plesiosaurus"`): a fish with a large body and range that hunts a hunter who is in the water
  or at its edge, leaps at him from the surface (its leap animation) and bites (its bite animation; the game's attack:
  `creature_attack`, in the original game the hunter's death).
- **`"seabird"`** (alias `"ichthyornis"`) walks on the shore, swims on the surface, takes off when the hunter comes within
  `range` (and now and then by itself), climbs, glides, flies on and comes down again on the water or the shore. Shot in
  the air it falls; its body floats on the water.

```json
{"id": "mosasaurus", "ai": "mosasaurus", "file": "mosa", "name": "Mosasaurus", "health": 20, "huntable": true,
 "swim": {"minDepth": 800, "height": 400, "runSpeed": 1.5, "range": 15000, "killRange": 380}}
```

They live where they can: the game's placement (ambient animals, residents, hunt species), [populations](world.md#populations)
and `world.randomPoint{species = ...}` put fish and mosasaurs only into water of their depth range (`where.water` does not
matter for them) and seabirds on water or on land near it; a script's `world.spawn` on dry land moves a fish to the
nearest water of its kind. They see the hunter only in the water (sight, smell and noise do not reach them), are left
out of creature fights and possession, and shots reach them where the water lets bullets through: at the surface, when
they leap, or from a hunter under water. A wounded one bleeds, a shot one is alarmed (a fish flees, a mosasaurus comes);
`huntable` ones are trophies like any other.

**Animations.** Their `.cat` holds the animations in this order; only the first is needed. A slot past the end of a
shorter `.cat` takes the one named in brackets, or the AI does without it (no leap, bite, idle, shake or sleep).

| Slot | fish, mosasaurus | seabird |
|---|---|---|
| 0 | swim | walk |
| 1 | fast swim (flight, chase) [swim] | swim [walk] |
| 2 | dying: while it sinks [swim] | fly [walk] |
| 3 | dead on the bottom [dying] | glide [fly] |
| 4 | bite | take off [fly] |
| 5 | leap (mosasaurus) | land [glide] |
| 6 | idle at the surface | falling (shot in the air) [dead] |
| 7 | another idle | dead [walk] |
| 8 | | asleep (tranquilizer) |
| 9, 10 | | shaking itself dry on land, on the water |
| 11, 12 | | idles on land |
| 13 | | idle on the water |

**`swim` fields** (distances in game units, 128 = 1 m; speeds in units per millisecond, times the creature's scale, as
the game's AIs). Defaults: fish / mosasaurus / seabird.

| Field | Default | Meaning |
|---|---|---|
| `minDepth`, `maxDepth` | 400 / 800, any | the water depth it swims in (the cells around it too) |
| `height` | 100 / 400 | its body: it keeps half of it from the surface and the bottom |
| `walkSpeed`, `runSpeed` | 0.25, 0.6 / 0.428, 1.5 / 0.2 (walk) | slow swim and flight / chase; a seabird's walk |
| `jumpSpeed`, `jumpRange` | 1, 1424 (mosasaurus) | the leap: from about `jumpRange` x `jumpSpeed` x scale away, at the surface, facing him |
| `range` | 560 / 15000 / 1050 | a hunter in the water this close is noticed; a seabird takes off from any hunter this close |
| `attacks` | false / true | hunts the hunter (else flees him) |
| `killRange` | 0 / 380 | bites him this close to its head (x scale) and about level with him |
| `weave`, `weaveRange` | true / false, 0 | weaves while it chases him farther than `weaveRange` |
| `wander` | 1024 / 5048 | how far its next calm target lies |
| `idleChance` | 0.016 / 0.07 | per swim (walk) cycle: rises to the surface for an idle (a seabird: an idle on land; twice that on the water) |
| `floats` | false | its body floats instead of sinking |
| `swimSpeed`, `flySpeed`, `glideSpeed`, `takeoffSpeed`, `landSpeed` | 0.25, 2, 1.8, 1.5, 0.3 | a seabird's speeds |
| `floatDepth` | 40 | how deep a seabird sits in the water (x scale); it swims where the water is deeper |
| `flightHeight` | 4048 | how high a seabird flies over the water and the ground |

### Ice Age's AIs in Dinosaur Hunter

Since 2.7.0 a Dinosaur Hunter species may be driven by one of Ice Age's animal AIs: its `"ai"` names the animal by
its Ice Age [id](#ids) or alias (`"wolf"`, `"mammoth"`, `"sabertooth"` ...). A species or a mod's own species of that
id comes first; Ice Age's species ids name no species in Dinosaur Hunter, so they normally reach the AI.

```json
{"id": "dire_wolf", "ai": "wolf", "file": "direwolf", "name": "Dire Wolf", "price": 120}
```

- The AI is Ice Age's own: a wolf wanders, stands and idles, hunts the hunter it notices and bites him; a mammoth
  charges a hunter who comes close and flees one far away; the indricothere and the titanis swim in deep water. Its
  noticing (sight, smell, wind), sound radii and the world API (spawning, packs, fights, `c.mood`) are those of the
  animal in Ice Age.
- The `.cat` must have the animations of **Ice Age's own file of that animal, in its order** (Ice Age's `wolf.cat`
  has 9: walk, run, three idles, die, sleep, an unused eighth, the kill); with fewer the species is left out of the
  hunt (the log says why). Dinosaur Hunter has no Ice Age files, so `"file"` is required.
- A new species starts with Ice Age's values of the animal (health, score, mass, size, radius, senses, scale, flags,
  call variants; its English name, no card); `"copy"` takes another species' instead.
- When it kills the hunter, Dinosaur Hunter's hunter body falls (Ice Age's kill animations of the hunter are not in
  this game); the death camera stays on the body.
- Ice Age's own species are unchanged, and Ice Age cannot take Dinosaur Hunter's AIs.

| Animal (`"ai"`) | Animations | Phases |
|---|---|---|
| `pig` | 7 | walk, run, idle 1-3, die, sleep |
| `archaeopteryx` | 4 | flies |
| `brontoteriy`, `wildboar`, `rhinoceros`, `bear` | 8 | walk, run, idle 1-3, die, sleep, kill |
| `wolf`, `smilodon` | 9 | walk, run, idle 1-3, die, sleep, (unused), kill |
| `deer`, `mammoth` | 7 | walk, run, idle 1-2, die, sleep, kill |
| `diatryma` | 9 | as Ice Age's `diatr.cat` |
| `indricothere` | 12 | walk, run, idle 1-3, die, sleep, kill, idle, swim, idle, charge |
| `titanis` | 11 | walk, run, idle 1-2, die, sleep, kill, idle, swim, idle, lunge |
| `hyaenodon`, `doedicurus`, `andrewsarchus` | 11 | as Ice Age's own file |
| `bigfoot` | 8 | as Ice Age's `bigfoot.cat` |

### Looks: blood, radar, binoculars, trophy pose

Six keys change how a species shows beyond its model; a species without them looks as in the game (the game's own
species all do). The Carnivores 2 Modders Edition import fills them from an MEE character's `bloR` / `bloG` / `bloB`,
`radar` / `radR` / `radG` / `radB` / `Mystery`, `HideBinoc` and `tropinfo`.

```json
{"id": "cave_crab", "copy": "gallimimus", "file": "crab", "name": "Cave Crab",
 "bloodColor": [0, 100, 250], "radar": true, "radarColor": [240, 100, 240], "radarMark": "?", "scannable": false,
 "trophyPose": [{"anim": 8, "yaw": 90}, {"anim": 9, "yaw": -60, "offset": [0, 120, 0], "loop": true}]}
```

- **`bloodColor`**: a wounded animal leaves a trail of drops on the ground; this is their colour in full light (the game
  darkens them in shadow as its own red, `[102, 0, 0]`). MEE's usual red `[112, 0, 0]` is that red.
- **`radar`**, **`radarColor`**, **`radarMark`**: the radar map (the radar equipment on, the map open) shows the hunt's
  licensed species as yellow dots. `"radar": true` puts a species there whatever is hunted (a boss, an animal the
  hunter is meant to find), `false` keeps it off even when licensed. `radarColor` colours its dot, `radarMark` draws a
  text instead (`"?"`). Without `radar` the game's rule stays; a colour or mark then applies when it shows.
- **`scannable`**: `false` hides the animal from the binoculars' scan (its name, weight, distance): they show the next
  animal in view, or nothing.
- **`trophyPose`**: the trophy room puts each trophy on a stand, facing the hunter in the room's middle, in the first
  frame of animation 0 of its `.cat`. A pose changes that (every field optional):

| Field | Default | Meaning |
|---|---|---|
| `anim` | 0 | the animation of its `.cat` (MEE models carry trophy poses as extra animations) |
| `time` | 0 | seconds into it |
| `loop` | false | plays it over and over (else a still pose) |
| `yaw` | 0 | degrees added to its heading (as `c.yaw`): 90 turns its head to the hunter's left, -90 to his right |
| `pitch`, `roll` | 0 | degrees, the body tilted as on a slope |
| `offset` | `[0, 0, 0]` | `[side, up, forward]` in units (128 = 1 m): to the hunter's right, up, towards him |
| `scaleOffset` | `[0, 0, 0]` | more of the same for the biggest trophy of its size range (`scale`): none for the smallest, in proportion between |

A list of poses gives its trophies different poses: its first trophy in the room takes the first, the second the
second, and so on (cycling). Stands are 1536 units (12 m) apart: a long animal turned sideways reaches over its
neighbours'.

Scripts read and change all six on a species: `world.species(id).bloodColor = "#00ff00"`, `.radar = true`,
`.trophyPose = {anim = 3, loop = true}`; `nil` gives the definition's value back. They act at once (the trophy pose
when the trophy room is entered next) and go when the scripts unload ([SpeciesHandle](api/data.md)).

### Motion: speeds, kill reach, calls, charge

These keys change how a species moves and meets the hunter while its AI (`"ai"`) keeps doing everything else: its
way finding, turns, speeding up and slowing down, its idles and attacks. A species without them moves and behaves as
its AI's species. The Carnivores 2 Modders Edition import fills them from an MEE character's `runspd` `wlkspd`
`jmpspd` `swmspd` `flyspd` `gldspd`, `runrotatespeed`, `killdist`, `callNo`, `fearCall` / `dontFear`, `aggress`,
`defensive` and `fearShotHit`.

```json
[{"id": "swift_raptor", "copy": "velociraptor", "name": "Swift Raptor", "runSpeed": 1.6, "jumpSpeed": 1.8,
  "killRadius": 300, "answersCalls": ["velociraptor", "swift_raptor"]},
 {"id": "angry_stego", "copy": "stegosaurus", "name": "Angry Stegosaurus", "walkSpeed": 0.3,
  "charge": 4000, "chargeWhen": "hurt", "killRadius": 580, "fearsCalls": ["trex"]}]
```

- **Speeds** are in units per millisecond, times the creature's scale (as the game's AIs and MEE count them; 1 = 1000
  units, about 8 m, per second). Each applies while its AI plays that animation: `walk` and `run`, `jump` (the raptors'
  leap), `swim` (the predators in deep water), `fly` and `glide` (the flyers). The AI's own speeds:

  | AI | walk | run | other |
  |---|---|---|---|
  | moschops, dimetrodon | 0.3 | 0.6 | |
  | gallimimus | 0.36 | 0.9 | |
  | parasaurolophus, pachycephalosaurus | 0.4 | 1.6 | |
  | ankylosaurus / stegosaurus | 0.28 / 0.36 | 0.75 / 0.96 | |
  | chasmosaurus | 0.3 | 1.2 | |
  | amargasaurus / brachiosaurus | 0.18 / 0.2 | 0.8 / - | |
  | allosaurus, velociraptor | 0.428 | 1.2 | jump 1.1, swim 0.4 |
  | spinosaurus | 0.56 | 1.28 | jump 1.12, swim 0.4 |
  | ceratosaurus, dilophosaurus / t-rex | 0.75 / 0.76 | 2.2 / 2.49 | swim 0.5 / 0.7 |
  | dimorphodon, pteranodon | | | fly 1.5, glide 1.3 |
  | oviraptor ... iguanodon, Ice Age's animals | | | as `ai.anims(c)` lists them |

  The animations play at their own rate, so a model made for a speed (an MEE model at its `runspd`) sets its feet as it
  did there; a faster run on the game's model slides (`s:animFps` speeds an animation up).
- **`fleeTurnSpeed`** multiplies its turning while it is alarmed (2 turns twice as fast while fleeing or charging).
- **`killRadius`** is where its AI's attack reaches the hunter, measured as the AI measures him (the predators from a
  point a little in front of their feet; the game's own: Velociraptor 256, T-Rex 380). 0: its attacks never reach him.
  It works for every AI that attacks the hunter, and for a charging plant eater (below).
- **Calls**: the hunter's decoy call is a hunt species' call. Without `answersCalls` a creature answers its own
  species' call (it comes closer and one of them calls back); with it, the calls of the listed species. Without
  `fearsCalls` the game's rule alarms the animals that are neither huntable nor flying when a dangerous species' call
  sounds; with it, exactly the listed species' calls alarm it (an empty list: none).
- **Charge**: a species whose AI flees the hunter (the plant eaters but Chasmosaurus and Iguanodon, which charge by
  themselves) runs at him instead while it is alarmed and he is within `charge` units, and kills him within
  `killRadius` of its middle (the game's attack: `creature_attack`, god mode, `c.canKillHunter` apply). `chargeWhen`
  `"hurt"`: only once it was hurt (it flees until then); `"unhurt"`: until it is hurt.

Scripts read and change them on a species: `world.species("swift_raptor").runSpeed = 2` (a speed reads its AI's own
when the species sets none), `.killRadius`, `.fleeTurnSpeed`, `.answersCalls = {"velociraptor"}`, `.charge`,
`.chargeWhen`; `nil` gives the definition's value back; they go when the scripts unload.

### Animation sets and the kill scene

A species' AI plays its own animation numbers: its walk, a few idles, its death, its kill. `animSets` lets the species
show other animations of its `.cat` in those moments, picked the way the Carnivores 2 Modders Edition picks them, while
the AI keeps all its rules (it still walks, stands, notices the hunter and dies as before; the animation shown lasts as
long as it plays). Its kill types also set the scene of a kill: the hunter's body (in the model `hunterModel` names),
where it lies, whether it moves with the killer and is carried off. The MEE import fills them from a character's
`idlegroup`, `deathtype`, `killtype`, `lookAnim`, `smellAnim` and `roarAnim` (with the per-area / per-time / per-hunt
lists, below), `killCamera` from `CamYLand`, `CamYWater`, `CamBaseLand`, `CamBaseWater` and `waterLevel`, and
`hunterModel` from the mod's hunter (its character 0, a hidden species per model of its maps).

```json
[{"id": "moody_raptor", "copy": "velociraptor", "name": "Moody Raptor", "file": "moody_raptor",
  "animSets": {
    "idles": [{"anims": [8], "start": 0.04, "end": 1, "repeat": true},
              {"anims": [9, 10, 11], "start": 0.02, "end": 0.3, "randomStart": true, "randomEnd": true}],
    "deaths": [{"die": 5, "sleep": 7}, {"die": 12, "noSleep": true}],
    "kills": [{"anim": 6, "hunterAnim": 0, "hunterOffset": 170},
              {"anim": 13, "once": true, "scream": false, "hunterAnim": 5, "hunterSync": true, "carry": true,
               "hunterCarryAnim": 6}]},
  "killCamera": {"height": 500, "distance": 1200, "waterHeight": 256, "waterDistance": 824, "waterDepth": 140},
  "hunterModel": ["moody_hunter_snow", "moody_hunter"]},
 {"id": "moody_hunter", "file": "moody_hunter", "name": "Hunter", "hunt": false, "hidden": true},
 {"id": "moody_hunter_snow", "file": "moody_hunter_snow", "name": "Hunter", "hunt": false, "hidden": true,
  "maps": ["area5"]}]
```

- **`idles`**: idle groups. While the creature is calm and walks, at the end of each walk cycle every group may start
  (`start`: its chance, 0-1; when several do, the last one wins). A group plays its `anims`: the first (or a random one:
  `randomStart`), then random ones; at the end of each it ends with the chance `end` (only after its last animation,
  unless `randomEnd`), and the creature walks on; `repeat`: a group may start again at once. The groups replace the AI's
  own idle picks. An AI that never stands (the raptors, Allosaurus) stands still for them. Not for flyers.
- **`deaths`**: death types; each creature gets one at random when it spawns. `die`: its death animation (held on its
  last frame); `sleep`: tranquilized, after the death (looped); `fall`: a flyer falling from the sky; `noSleep`:
  tranquilized it stays as it fell. A missing one is the AI's own.
- **`kills`**: kill types; each creature gets one at random when it spawns. `anim`: its kill (eat) animation; `once`:
  it plays once, then the animal walks off (the camera stays with the hunter's body); `scream: false`: no death cry
  from the hunter. For the AIs that kill. The hunter's body:
  - `hunterAnim`: its animation (of the `hunterModel`'s model, else of the game's hunter: 0 the fall, 1 drowning, 3
    the T-Rex's grip); without, or one the model does not have: its AI's choice.
  - `hunterOffset`: it lies this far in front of the killer (units, times the killer's size); without: its AI's place.
  - `hunterSync`: while the killer plays this kill animation the body takes its place, heading, tilt, size and
    animation time (a hunter animation made to fit the killer's, as the Modders Edition's are).
  - `carry`: the body stays with the killer all along: an animal that walks off (`once`) carries it, in
    `hunterCarryAnim` once the kill animation is over (without: it keeps its last frame). Not in water, unless the
    killer swims.
- **`look`**, **`smell`**, **`roar`**: the T-Rex AI's moments (it sees and smells the hunter before it charges, then
  roars): a random look / sniff animation each time; one roar per creature (when it spawns). Other AIs have no such
  moments and ignore them.
- **`killCamera`** (units, 128 = 1 m): the death camera as the Modders Edition sets it up: it circles the hunter's
  body (the T-Rex AI: its own body) `distance` away, at least `height` above the body (else 128 above the ground), and
  looks at a point 400 below that; a kill where the water at the killer is deeper than `waterDepth` times its scale
  takes `waterHeight` / `waterDistance` (default: the land values; `waterDepth` 0: any water). Without it, the game's
  own camera: 512 above the ground, looking at a point 256 above the body (768 for the T-Rex AI's kills) from 824 away
  (1424).
- **`hunterModel`**: species whose model the hunter's body has in this species' kills (the first one that lives on the
  hunt's map: its `maps`); give them `"hunt": false, "hidden": true` and no spawn rules: they never appear as animals.
  An Ice Age AI in Dinosaur Hunter keeps its own kill animation of the body when the model has it (the game's hunter
  has not: the body falls).

All animation numbers are of the species' `.cat` (0-63; `s:anims()` lists them), the hunter's of its model's; one the
model does not have is left to the AI's own. With `CARNIVORES_ANIM_STATS=1` in the environment the game logs every
idle group start and end, death and kill type and kill scene (lines starting with `anims:` and `kill:`).

Scripts read and set the three on a species as tables of the same shape: `world.species("moody_raptor").animSets`,
`.killCamera = {height = 600, distance = 1000}`, `.hunterModel = {"moody_hunter"}` (an idle group's chance to end is
`["end"]` in Lua); `nil` gives the definition's back; a new value acts from the next animation it picks (a creature's
death / kill / roar type from its next spawn); they go when the scripts unload. A converted MEE mod sets `animSets` for
each hunt from its per-area / per-time / per-hunt-species blocks (`<prefix>_anims.lua`, loaded by its `main.lua`).

### Hunt choices

A **hunt choice** is an entry of the hunt menu's species page that is not a creature: the player licenses and picks it
like a species, and a script decides what it brings. A species file with `"choice": true` makes one (a new id only; it
cannot be turned into a creature, nor a creature into a choice):

```json
{"id": "big_game", "choice": true, "name": "Big Game", "price": 120,
 "info": "Every large plant eater of the valley.", "smell": 0.6, "hearing": 0.8, "sight": 0.7,
 "icon": "big_game.tga", "maps": ["valley"], "calls": ["big_game_a.wav", "big_game_b.wav"]}
```

- It takes the menu fields of a species: `name`, `info` (else the `card` fields), `price`, `icon` / `iconLocked` /
  `iconColor` (without `icon`: the game's plain map cell), `maps` (on other maps it is drawn faded and cannot be picked,
  its card says where it can be hunted), `hidden`, `order`, and a "copy" of another hunt choice. Its card is its text
  without a score line, then the bars of the senses it gives (`sight`, `smell`, `hearing`), as the hunt menus of the
  Carnivores 2 Modders Edition show their hunt list.
- Its licence is bought and saved like a species' (`carnivores.content.json`, by its id); it counts towards
  `maxSpecies`.
- In the hunt it stands in the hunt's licences: `hunt.licensed()` lists its id, `content.species(id).choice` is true.
  Its `calls` (and `callVariants`) are the hunter's decoy call while it is chosen; the call menu shows its icon, and the
  species that name it in `answersCalls` / `fearsCalls` answer / are alarmed by it (without `calls` the decoy is
  silent).
- It is never a creature: nothing of it is loaded or placed (the game's placement skips it, `world.spawn` refuses it,
  `world.species()` does not list it); `ai`, `file`, `swim` and `scripted` are ignored on it. What a hunt with it holds
  is the mods' own: a script reads `hunt.licensed()` at `hunt_start` and places the animals (the Carnivores 2 Modders
  Edition import does so with the mod's spawn tables).
- Trophies: an added species with `"hunt": false` has no licence of its own, so its trophies count in full (`score.unlicensed`
  is for a species the player could have licensed and did not); a mod whose menu offers hunt choices gives its animals
  `"hunt": false` (not in the menu, trophies when `huntable`).

## Weapons (`content/weapons/*.json`)

The hunter has 8 weapon slots, one per built-in weapon. A new weapon takes the slot of its **`base`** weapon and its
behaviour: the sniper's scope, the crossbow's falling arrows, the revolver's muzzle flash, the reload pattern, the
recoil. In the menu it is an entry of its own (licence, ammo price, card); in a hunt it replaces its base weapon (the
menu lets you pick one weapon per slot).

| Field | Type | Meaning (CharacterInfo field) |
|---|---|---|
| `base` | weapon id | the slot and behaviour (new weapons) |
| `file` | string | `<file>.cat`: model, 4 animations (take, idle/fire, put away, reload), sounds per animation |
| `power` | number | damage per hit (pistol 2, rifle 4, sniper 7, revolver 8) |
| `precision` | number | spread = 2 - precision |
| `pellets` | int | traces per shot (shotguns 6) |
| `loudness` | number | how far shots are heard, x 14592 units |
| `rate` | number | shots per second |
| `ammo` | int | shots per hunt |
| `magazine` | int | shots before a reload |
| `aimFov` | number | field of view while aiming |
| `aimTime` | number | aiming zoom time |
| `ammoPrice` | int | credits per hunt for its ammunition |
| `mapFiles` | object | another model on some maps: `{"<map id>": "<file>"}` (added weapons) |

**Handling** (since 2.7.0; what Carnivores 2 Modders Edition weapons need, any weapon can use it; older games ignore the keys). A weapon that
sets none of these keys handles exactly as its base weapon. The player's actions for them: **reload** (T, the
controller's B), **rack** (G, D-pad up) and **fire mode** (V, D-pad left), in Options -> Controls; on a phone, round
RELOAD / RACK / mode buttons appear left of the game's buttons while a weapon that has them is in hand.

| Field | Type | Meaning |
|---|---|---|
| `fireModes` | list | `"semi"` (one shot per press of fire) and / or `"auto"` (fire held keeps firing, at its rate); it starts in the first, the fire-mode action switches to the next (playing the `mode` animation). Without: the game's (a click fires once, a held touch button keeps firing) |
| `rateFromAnimation` | bool | the next shot waits until the fire animation has played: its length is the rate of fire (Carnivores 2, MEE) |
| `autoReload` | bool | `false`: an empty magazine is not reloaded by itself, the hunter reloads (the reload action); `true`: it is. Either way the reload action also tops up a magazine that is not empty. Without: the game's (reloads by itself, no reload action). The ammunition count shows "loaded / rest" |
| `rack` | `"manual"` / `"auto"` | after each shot the weapon must be racked (bolt, pump, cocking) before the next: by the rack action, or by itself when the shot's animation is over. Racking a loaded weapon throws its round out |
| `animations` | object | which animation of its `.cat` plays: `take`, `fire`, `put`, `reload` (default 0-3) and `reloadPartial` (reloading with rounds still in it, or fewer left than a magazine), `rack`, `mode` (switching the fire mode), `takeEmpty`, `putEmpty`, `idleEmpty` (the weapon empty or not racked) |
| `projectileSpeed` | number | units per second (a map cell is 256): its shots fly and hit when they get there; 0 / none: the game's instant shot |
| `projectileDrop` | number | units per second²: how fast its projectiles fall |
| `projectileModel` | string | `<file>.cat` drawn for each projectile (its first animation loops) |
| `retrieve` | bool | a projectile that sticks in the ground or an object stays there; walking near it picks it up again (a round back, up to `ammo`) |
| `retrieveRadius` | number | how near (units, 300) |
| `recoil` | number | each shot kicks the view up (and a little to a side), as MEE's `recoil`: 2 about 2 degrees, 3 about 4, 7 about 26. The hunter pulls it back down. Replaces the base weapon's kick |
| `sway` | number | the aim's sway when it is taken out (the game's 0.2, at most 4) |
| `swayGrowth` | number | how much the sway grows per second while it is out (the game's 0.033) |
| `aimZoom` | number | magnification while it is out, relative to the player's field of view (1 = none, 1.6 a holographic sight, 3 a scope); replaces `aimFov` |
| `aimOnlyReady` | bool | the zoom (and a scope) only while it is ready: not while it is taken out, reloaded, racked or switched |
| `canRun` | bool | the hunter keeps his full speed with it out |
| `muzzleFlash` | bool | the muzzle flash on each shot (the game's: the revolver only); with this key it shows as long as its animation |
| `muzzleFlashModel` | string | `<file>.cat` of its own muzzle flash model (first animation), instead of the game's |
| `crosshair` | bool or `[r, g, b]` | a small cross where its shots go (the sway moves it), in that colour (red) |
| `mortalHits` | bool | `false`: a hit in a vital spot does not kill at once, only its power counts |
| `tracker` | number | its hits mark the animal on the map for this many seconds (0: the rest of the hunt); its projectiles lying around show there too |
| `trackerColor` | `[r, g, b]` | the marks' colour |

## Maps (`content/maps/*.json`)

| Field | Type | Meaning |
|---|---|---|
| `terrain` | string | the files: `<terrain>.man`, `<terrain>.rst`, `<terrain>_dawn/_day/_night_shadowmap.tga`, `<terrain>_dawn/_day/_night_map.tga` (map screen). `"area3"` reuses the Vengar Fjords |
| `difficulty` | text | a line after the card |
| `times` | list | `"dawn"`, `"day"`, `"night"` it can be played at (empty = all; another choice falls back to the first) |
| `species` | list | residents that live there in every hunt, whatever the hunter licensed: `[{"id": "velociraptor", "count": [4, 7]}, ...]` or `{"velociraptor": [4, 7]}`. Built-in maps: 5 Brachiosaurus |
| `huntable` | list of ids | only these species can be picked for this map (empty = any that lives there) |
| `hunt` | object | hunt rules for this map (as rules.json `hunt`) |
| `loadout` | object | since API 5 (2.5.0): a fixed hunt, `{"weapons": ["pistol"], "equipment": []}`. NEXT on the map page starts the hunt at once, without the species and weapon pages: the hunter hunts the first `huntable` species, carries only these weapons (ids, one per hunter slot) and has only this equipment on (`camouflage`, `cover_scent`, `tranquilizer`, `radar` or a mod's; empty or left out = none), whatever licences he owns and without paying for them (the map's own licence still counts). Without a `huntable` species or a weapon the menu goes on as usual (the log says why); `null` or `false` takes it away. New maps only (a built-in map ignores it). Older games ignore it too: there the player picks the species and weapons as usual |

## Rules (`content/rules.json`)

| Field | Type | Meaning |
|---|---|---|
| `priceScale` | object | multipliers: `species`, `weapons`, `maps` (licences), `ammo` |
| `prices` | object | per entry: `{"species": {"trex": 500}, "weapons": {...}, "ammo": {"rifle": 10}, "maps": {...}}` |
| `startCredits` | int | credits of a new profile (`DEFAULT_CREDITS`) |
| `resupplyPrice`, `relocatePrice` | int | the in-hunt supply drop / relocation (`RESUPPLIES_COST`, `RELOCATIONS_COST`) |
| `runSpeed` | number | `PLAYER_FORWARD_SPEED_SCALE` |
| `score.multiplier` | number | every trophy's credits (1) |
| `score.unlicensed` | number | multiplier for a species shot without its licence (0.5; not for an added species with `"hunt": false`, which has none) |
| `score.combo` | number | + per trophy already taken in the hunt (0.1) |
| `score.flyer` | int | credits per shot flyer (1) |
| `score.bonus` | object | percent bonuses: `tranquilizer` 25, `noRadar` 30, `coverScent` -20, `camouflage` -15 |
| `maxSpecies` | int | species per hunt (the game: 9; at most 10) |
| `hunt` | object | hunt rules (below) |
| `balance` | object | any of the game's balance values by name, e.g. `"DINO_T_REX_HEALTH": 2048`, `"WEAPON_RIFLE_POWER": 5`, `"WATCH_VIDEO_CREDITS": 25`, `"IAP_SMALL_PACK_CREDITS": 1000` (the full list: `src/Sources/Game/BalanceManager.cpp`) |
| `sprites` | list | sprite `.cfg` files of the mod, loaded with the game's |

**Hunt rules** (`rules.json` `hunt`, or a map's `hunt`, which wins for that map):

| Field | Type | Default (the game's) |
|---|---|---|
| `ambientCount` | `[min, max]` | `[370, 420]` ambient creatures |
| `ambient` | `{"id": weight}` or list | moschops, gallimimus, dimorphodon, pteranodon, dimetrodon, 1 each (a pack's own ambient species are loaded for the hunt: up to 16, as the models allow) |
| `dinoCount` | `[min, max]` | `[16, 24]` picks among the hunt's species (bonus spawns included) |
| `bonus.count` | int | 2 random bonus species per hunt (they need no licence; they give half score) |
| `bonus.spawns` | int | 2 of each |
| `bonus.pool` | list of ids | parasaurolophus ... spinosaurus (the first 7) |
| `nearPlayer` | bool | true: the first pick after the bonus spawns starts near the hunter |

Without any hunt rule, map species or species spawn fields in play, the game's own placement code runs unchanged.

## Equipment (`content/equipment/*.json`)

The hunt menu's weapon page has four option buttons, the game's **equipment**: `camouflage` (animals see the hunter
1.5 times worse), `cover_scent` (they smell him 1.5 times worse), `tranquilizer` (shots put animals to sleep: no kills,
no blood trails) and `radar` (the hunt's species on the map). Each changes the credits of every trophy (the `score.bonus`
rules). A content pack changes them, hides them, or adds its own items: those get buttons of the same kind on further
pages of the four places (small arrows above them page through), with their own card. Aliases: `coverscent`,
`scent`, `tranquiliser`.

| Field | Type | Meaning |
|---|---|---|
| `id` | string | required; a new id adds an item |
| `copy` | id | a new item starts as a copy of this one |
| `name`, `info` | text | the card (as the weapon cards; `info`: `%d` = the score bonus) |
| `icon` | sprite | the picture on the button (`icon_camouflage`, `icon_cover_scent`, `icon_tranquilizer`, `icon_radar` or a mod's) |
| `price` | int | credits per hunt while it is on (the game's four: 0). Dinosaur Hunter adds it to what HUNT costs (paid with the ammunition), Ice Age to the hunt's cost against the credits |
| `scoreBonus` | number | percent on every trophy's credits while it is on (the game's four: their `SCORE_BONUS_*` balance values; the radar's bonus is for hunting **without** it) |
| `sight` | number | while it is on, animals see the hunter this many times worse (camouflage: 1.5) |
| `smell` | number | the same for smell (cover scent: 1.5) |
| `radar` | bool | added items: the hunt's species on the map (as the radar; no "no radar" bonus then) |
| `tranquilizer` | bool | added items: shots put animals to sleep (as the tranquilizer) |
| `default` | bool | switched on when the game starts (the game's: camouflage, cover scent and radar on) |
| `hidden` | bool | no button; a hidden item is off (the game's four too) |
| `order` | int | sort key of the added items |

```json
[
  {"id": "tranquilizer", "hidden": true},
  {"id": "camouflage", "price": 10, "sight": 2.0},
  {"id": "ghillie_suit", "name": "Ghillie suit", "info": "Dinosaurs see you half as well.\nScore %d% less.",
   "icon": "icon_camouflage", "sight": 2.0, "scoreBonus": -20, "price": 25}
]
```

Other effects are a script's: `content.equipped("night_goggles")` tells whether an item is on in the hunt being played
(`hunt_start`), `content.equipment()` lists them, `content.define("equipment", {...})` adds one at run time.

## The hunt menu

The game's hexagon grid has 7 map cells, 18 dinosaur cells and 7 weapon cells (Ice Age: 5 maps, 15 animals, 7 weapons).
Added entries go on extra pages of the same grid: two small hexagon buttons with arrows appear left of the dinosaur grid
and above the map / weapon grids, with a lamp per page under them (red: the page shown). Selections stay across pages.
Hidden built-ins leave an empty cell. Up to 128 entries per grid. Added equipment pages the four option buttons the same
way. A species that cannot be hunted on the chosen map (its `maps`, the map's `huntable`) keeps its picture (the
silhouette while it is not licensed) but is drawn faded, unlike a species that is only not licensed; tapping it shows
its card (licence price, BUY) headed by an amber line ("Not on <map>. Lives on: ..." or "Cannot be hunted on <map>."),
but it is never picked for that map. [Hunt choices](#hunt-choices) share the species pages and the same rule ("Hunted
on: ..."); entries without an `order` keep their mod's order, so a mod's choices stay together. Scripts add their own buttons, pages and checks to the menus with the
[menu API](menus.md).

## Saves

The game's save (`carnivores.st`) keeps licences of the built-ins and a trophy's character type. For added content a side
file **`carnivores.content.json`** next to it keeps the licences (by id), the id of each trophy of an added species and
the mod weapon each new trophy was taken with. When a mod is removed, its trophies leave the trophy room into the side
file's `orphans` (the save still loads); when the species is back, they return to free places. Licences of removed
entries stay in the side file.

## From scripts

The [`content`](api/content.md) table reads and changes the registry at run time, with the same fields as the
JSON: `content.define("species", {id = "night_raptor", copy = "velociraptor", name = "Night Raptor", price = 300})`,
`content.setPrice("weapon", "rifle", 50)`, `content.species("trex")`, `content.rules()`. The `price` that
`content.species()`, `content.weapons()` and `content.maps()` give (and `content.price`) is what the menu shows: after
the rules' `priceScale` (`ammoPrice` after `ammoScale`); `content.setPrice` sets the entry's own price, before them. Entries defined while the
menus are open appear at once. `content.drive(species, fn)` replaces a species' AI with a script function (with
`"ai": "scripted"` in the JSON the species uses its base AI until a script drives it).

**When changes apply:** content packs are read at start and again when you press **Apply** in the Mods screen (outside
a hunt). `print(content.report())` in the console lists every entry and which mod set it.

## Limits

- A new species needs a `.cat` whose animations follow its AI species' order; the AIs are the game's (or a script's,
  through `content.drive`), or the built-in swimming AIs with their own order ([above](#swimming-creatures): any number
  of animations from one up; a swimming species whose `.cat` cannot be used is left out, there is no base file).
- A `file` that cannot be used is an error in the log (`content: error: weapon elephant_gun: elephant_gun.cat cannot be
  used (...)`), and the entry loads its base's own file instead: a species its AI species' `.cat`, a weapon its base
  weapon's. That happens when the `.cat` or its model is not found, it has no animations, one of its `.ani` files is
  missing, or it has fewer animations than the base's file (the base's AI or weapon would play one that is not there).
  The entry keeps its other fields. If even the base's file does not load, the entry is left out of the hunt.
- A new weapon shares a slot with its base weapon: one of them per hunt. Up to about 980 added species + weapons in all
  (character types 36-1023; 2.7.0, before it 36-255, about 200: several converted Carnivores 2 mods bring 100-150
  species each), 128 models loaded at once (a hunt uses about 50). An entry past the limit is left out with an error
  in the log (`no free character slot`). A type number is not kept between starts: refer to a species by its id.
- A map's terrain files are the game's formats (`.man` / `.rst`); the port reads them by name but does not make them.
- Menu cards of added species compose English labels (Length / Weight / Diet / Score / Sight ...) unless `info` gives
  the whole text.
- Menu entries defined while the menu is open appear at once. Apply in the Mods screen re-reads the content packs
  (outside a hunt), as does `content.reload()`; buttons of entries that went away are then hidden.
- Survive mode keeps the game's own species and weapons.

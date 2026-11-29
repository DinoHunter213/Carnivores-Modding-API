# The game's files

A catalog of the game data the PC port extracts from your APK (1,532 files, 215 MB, in `data/`): every folder and
file group, what it is, which [format](formats.md) it uses, who loads it, and whether replacing it is safe. Names are
grouped by pattern; `<N>` is a number, `<area>` one of `area1` .. `area7`, `trophy`. This catalog is Carnivores:
Dinosaur Hunter HD's; Carnivores: Ice Age's data (`data-iceage/`) has the same formats and layout with its own
animals, maps and texts: [Ice Age](#ice-age) at the end lists what differs.

The game finds files **by bare name** (the folder does not matter, the spelling must match exactly), and a file in an
enabled mod replaces the game's file of the same name: see [How the game finds files](formats.md#how-the-game-finds-files).
These files are Tatem's: never put unchanged copies into a published mod.

**Replace?** column:

| Value | Meaning |
|---|---|
| **safe** | replace freely, within the format's rules |
| **care** | works, but the replacement must keep a structure the game relies on (slot order, counts, sizes, names) |
| **no** | not useful or not for modding (not read on PC, or a save / check file) |

---

## Folder layout

```text
data/
  common.tag  common_android.tag  dinhunter.tag  dinhunter_android.tag    start-up check files
  animations/characters/   215 .ani    creature animations
  animations/weapons/       28 .ani    weapon animations (+ the revolver's muzzle flash)
  animations/misc/           2 .ani    drop ship, supply bag
  areas/                    16         <area>.man + <area>.rst (7 hunting areas, the trophy room)
  characters/               36 .cat    creatures, weapons, hunter, ships, supply bag
  fonts/                     8         4 fonts (.fnt / .fnthd) + their textures
  Help/                     51         Android help pages (not used on PC)
  localizations/             2 .csv    strings.csv (all texts); strings_ia.csv (Ice Age's; not read here)
  lut/                       2 .tga    unused
  models/characters/        26 .3dn    creatures, hunter
  models/weapons/            8 .3dn    weapons with hands, muzzle flash
  models/misc/               6 .3dn    ships, supply bag, compass, sky sphere, wind (unused)
  models/objects/          205 .3dn    map objects (trees, rocks, ruins ...)
  shaders/                  45         GLSL ES vertex / fragment shaders
  sounds/ambients/         210 .wav    map ambients and random sounds
  sounds/calls/             52 .wav    decoy calls
  sounds/characters/       215 .wav    creature sounds
  sounds/hunter/             5 .wav    hunter death sounds, hunter1 body
  sounds/menu/               4 .wav    menu music (+ 3 unused)
  sounds/misc/              14 .wav    ships, supply bag, photo camera, under water
  sounds/steps/              9 .wav    footsteps, water steps, bushes
  sounds/weapons/           27 .wav    weapon sounds
  textures/characters/      26         creature textures
  textures/weapons/          8         weapon textures (with the hands)
  textures/misc/             3         ships, supply bag
  textures/objects/        176         map object textures, far-object sprite atlases
  textures/tiles/            8         ground tile atlases
  textures/maps/            48         shadow maps, map-screen pictures, grass masks
  textures/sky/             39         sky gradients, cloud layers, cloud shadows (.raw + .tga)
  textures/grass/            3         grass blade atlases
  textures/detail/           1         ground detail texture
  textures/fx/               2         particle, white
  textures/gui/             12         HUD atlases, binoculars, compass, viewfinder ...
  textures/menu/             4         menu atlases
  ui/                        9 .cfg    sprite definitions (menu / HUD art)
  user_privacy/              3         first-start consent texts
```

Texture formats in the data: 108 `.pkm` (ETC1), 137 `.crt` (raw RGBA), 84 `.tga`. Remember the lookup order
**.pkm, .tga, .crthd, .crt**: a `.tga` with the name of a shipped `.pkm` is never used
([details](formats.md#textures-tga-pkm-crt)).

---

## Characters and weapons

Each character is a [`.cat`](formats.md#characters-cat) naming a [model](formats.md#models-3dn), its
[animations](formats.md#animations-ani) and [sounds](formats.md#sounds-wav); the model names its texture. "Type" is the
character type the game uses internally (also in the Lua API). The game loads each `.cat` by the fixed name below
([content packs](content.md) can point a species at another `.cat`).

### Hunt dinosaurs (loaded at hunt start when selected, unloaded after)

| Type | Species (key) | `.cat` | Model (points / faces) | Texture (shipped, size) | Anims | Sounds | Replace? |
|---|---|---|---|---|---|---|---|
| 16 | Parasaurolophus (`STR_PARASAUROLOPHUS`) | `par2.cat` | `par2.3dn` (332 / 660) | `par2.pkm` 256 | 6 | 6 | care |
| 17 | Ankylosaurus | `ankylo1.cat` | `ankylo1.3dn` (451 / 902) | `ankylo1.pkm` 256 | 6 | 6 | care |
| 18 | Stegosaurus | `stego.cat` | `stego.3dn` (461 / 918) | `stego.pkm` 256 | 6 | 6 | care |
| 19 | Allosaurus | `allo.cat` | `allo.3dn` (330 / 661) | `allo.pkm` 256 | 8 | 7 | care |
| 20 | Chasmosaurus | `chasmosa.cat` | `chasmosa.3dn` (453 / 902) | `chasmosa.pkm` 256 | 7 | 7 | care |
| 21 | Velociraptor | `velo2.cat` | `velo2.3dn` (374 / 748) | `velo2.pkm` 256 | 8 | 7 | care |
| 22 | Spinosaurus | `spino.cat` | `spino.3dn` (441 / 878) | `spino.crt` 256 | 9 | 9 | care |
| 23 | Ceratosaurus | `cerato1.cat` | `cerato1.3dn` (445 / 886) | `cerato1.crt` 256 | 9 | 8 | care |
| 24 | T-Rex (`STR_T_REX`) | `tirex.cat` | `tirex.3dn` (409 / 814) | `tirex.crt` 256 | 10 | 9 | care |
| 25 | Pachycephalosaurus (`STR_PACHYCEPHALLOSAURUS`) | `pach.cat` | `pach.3dn` (337 / 670) | `pach.pkm` 256 | 7 | 6 | care |
| 26 | Amargasaurus | `amargasaurus.cat` | `amargasaurus.3dn` (1145 / 1916) | `amargasaurus.tga` 256 | 7 | 7 | care |
| 27 | Oviraptor | `oviraptor.cat` | `oviraptor.3dn` (860 / 1708) | `oviraptor.tga` 256 | 11 | 10 | care |
| 28 | Troodon | `troodon.cat` | `troodon.3dn` (780 / 1508) | `troodon.tga` 256 | 11 | 10 | care |
| 29 | Utahraptor | `utahraptor.cat` | `utahraptor.3dn` (937 / 1772) | `utahraptor.tga` 256 | 10 | 9 | care |
| 30 | Carnotaurus | `carnotaurus.cat` | `carnotaurus.3dn` (1031 / 2006) | `carnotaurus.tga` 256 | 11 | 10 | care |
| 31 | Gigantoraptor | `gigantoraptor.cat` | `gigantoraptor.3dn` (805 / 1574) | `gigantoraptor.tga` 256 | 11 | 10 | care |
| 32 | Coelophysis | `coelophysis.cat` | `coelophysis_model.3dn` (865 / 1654) | `coelophysis_model.tga` 256 | 11 | 11 | care |
| 33 | Iguanodon | `iguanodon.cat` | `iguanodon_model.3dn` (1023 / 2042) | `iguanodon_model.tga` 256 | 11 | 11 | care |

The localisation key of each name is `STR_` + the species in capitals unless shown; the menu card text is the same key
+ `_INFO`. Animation file names: `<cat name>_animation_<N>` for the older species, descriptive names
(`troodon_walk`, `troodon_die` ...) for the newer ones (Coelophysis and Iguanodon: `coelophisis_animation_<N>`,
`iguanodon_animation_<N>`). Sounds likewise: `<cat name>_sound_<N>` or descriptive names (`carnotaurus_kill`,
`gigantor_walk` ...): read the `.cat` for the exact names.

### Ambient creatures, hunter, vehicles (loaded once at game start)

| Type | What | `.cat` | Model | Texture (shipped) | Anims | Sounds | Replace? |
|---|---|---|---|---|---|---|---|
| 6 | the hunter's dead body | `hunter1.cat` | `hunter1.3dn` (475 / 948) | `hunter1.pkm` 256 | 4 | 1 | care |
| 7 | Moschops | `mosh.cat` | `mosh.3dn` | `mosh.pkm` 256 | 6 | 6 | care |
| 8 | Gallimimus | `gall.cat` | `gall.3dn` | `gall.pkm` 256 | 7 | 6 | care |
| 9 | Dimorphodon | `dimor2.cat` | `dimor2.3dn` | `dimor2.pkm` 256 | 4 | 4 | care |
| 10 | Pteranodon | `ptera.cat` | `ptera.3dn` | `ptera.pkm` 256 | 4 | 4 | care |
| 11 | Dimetrodon | `dimet.cat` | `dimet.3dn` | `dimet.pkm` 256 | 6 | 6 | care |
| 12 | Brachiosaurus | `brachi1.cat` | `brachi1.3dn` | `brachi1.pkm` 256 | 4 | 4 | care |
| 13 | drop ship | `ship2a.cat` | `ship2a.3dn` | `ship2a.tga` 256 | 1 | 6 | care |
| 14 | supply ship | `sship1.cat` | `sship1.3dn` | `sship1.tga` 256 | 0 | 2 | care |
| 15 | supply bag | `bag1.cat` | `bag1.3dn` | `bag1.pkm` 256 | 1 | 2 | care |

Changes to these take effect after a restart.

### Weapons (loaded at hunt start when taken, unloaded after)

| Slot | Type | Weapon (key) | `.cat` | Model | Texture (shipped) | Anims | Sounds | Replace? |
|---|---|---|---|---|---|---|---|---|
| 1 | 0 | Pistol (`STR_WEAPON1`) | `pistol.cat` | `pistol.3dn` | `pistol.pkm` 256 | 4 | 4 | care |
| 2 | 1 | Shotgun (`STR_WEAPON2`) | `shotgun.cat` | `shotgun.3dn` | `shotgun.pkm` 256 | 4 | 4 | care |
| 3 | 2 | Double-barrel shotgun (`STR_WEAPON3`) | `dbsgun.cat` | `dbsgun.3dn` | `dbsgun.pkm` 256 | 4 | 4 | care |
| 4 | 3 | Crossbow (`STR_WEAPON4`) | `x_bow.cat` | `x_bow.3dn` | `x_bow.pkm` 256 | 3 | 3 | care |
| 5 | 4 | Rifle (`STR_WEAPON5`) | `rifle.cat` | `rifle.3dn` | `rifle.pkm` 256 | 4 | 4 | care |
| 6 | 5 | Sniper rifle (`STR_WEAPON6`) | `sniper.cat` | `sniper.3dn` (not drawn) | `sniper.crt` 8 x 8 | 4 | 4 | care |
| 7 | 34 | Photo camera (`STR_PHOTO_CAMERA`) | `pistol.cat` again | (not drawn) | | | | - |
| 8 | 41 | Revolver (`STR_REVOLVER`) | `revolver.cat` | `revolver.3dn` | `revolver.crt` 512 | 4 | 4 | care |

The weapon models include the hunter's hands and arms ([details](formats.md#weapons-and-the-hunters-hands)). The
revolver also uses `muzzle_flash.3dn`, `muzzle_flash.tga` and `muzzle_flash_fire.ani`.

### Other character files

| File | Status |
|---|---|
| `dilophosaurus.cat` (+ `dilophosaurus.3dn`, `.tga`, 11 animations, 10 sounds) | never loaded by the game's own hunts; the PC port's script API and content packs use it (type 35, id `dilophosaurus`) |
| `bronto`, `hog`, `wolf`, `rhino`, `diatr`, `deer`, `smilo`, `mamm`, `bear`, `indricothere`, `hyaenodon`, `bigfoot`, `doedicurus`, `andrewsarchus`, `titanis` `.cat` | names the game knows (Ice Age species, types 116 .. 130) for species this game never offers; no such files exist |

### Animation slots

The AI of each species plays fixed slot numbers, so a replacement `.cat` must keep the slot order (and count) of the
shipped one. *Die* and *sleep* are the slots played when the creature dies (sleep = the pose after death when the hunt
has the tranquilizer option); walk, run, idle, roar, kill and jump are the slots each AI uses for these actions (the PC
port's script API uses the same). `-` = not used for that purpose. Slots not listed are used by the AI in other ways
(other idles, eating, swimming ...).

| Type | Species | Slots | Walk | Run | Idle | Roar | Kill | Jump | Die | Sleep |
|---|---|---|---|---|---|---|---|---|---|---|
| 7 | Moschops | 6 | 1 | 0 | 3 | 3 | - | - | 2 | 5 |
| 8 | Gallimimus | 7 | 1 | 0 | 4 | 4 | - | - | 3 | 6 |
| 9, 10 | Dimorphodon, Pteranodon | 4 | 1 | 0 | - | - | - | - | 2 (falling), then 3 (on the ground) | - |
| 11 | Dimetrodon | 6 | 0 | 1 | 2 | 2 | - | - | 4 | 5 |
| 12 | Brachiosaurus | 4 | 0 | 0 | 2 | - | - | - | (cannot die) | - |
| 16 | Parasaurolophus | 6 | 0 | 1 | 2 | 2 | - | - | 4 | 5 |
| 17 | Ankylosaurus | 6 | 1 | 0 | 2 | 2 | - | - | 4 | 5 |
| 18 | Stegosaurus | 6 | 1 | 0 | 3 | 3 | - | - | 2 | 5 |
| 19 | Allosaurus | 8 | 1 | 0 | - | - | 6 | 4 | 5 | 7 |
| 20 | Chasmosaurus | 7 | 1 | 0 | 3 | 3 | - | - | 5 | 6 |
| 21 | Velociraptor | 8 | 1 | 0 | - | - | 6 | 4 | 5 | 7 |
| 22 | Spinosaurus | 9 | 1 | 0 | 3 | 3 | 7 | 5 | 6 | 8 |
| 23 | Ceratosaurus | 9 | 0 | 1 | 2 | 4 | 7 | - | 5 | 6 |
| 24 | T-Rex | 10 | 1 | 0 | 2 | 4 | 9 | - | 8 | - |
| 25 | Pachycephalosaurus | 7 | 0 | 1 | 4 | 4 | - | - | 3 | 6 |
| 26 | Amargasaurus | 7 | 1 | 0 | 3 | 3 | - | - | 2 | 6 |
| 27 .. 33, 35 | Oviraptor, Troodon, Utahraptor, Carnotaurus, Gigantoraptor, Coelophysis, Iguanodon, Dilophosaurus | 10 or 11 | 0 | 1 | 2 | 4 | 7 | 9 | 5 | 6 |

For the 11-slot species the shipped file names tell the slots: 0 walk, 1 run, 2 idle (active), 3 idle (passive),
4 growl, 5 die, 6 sleep, 7 eat (the kill), 8 swim, 9 attack, 10 call. Utahraptor has no slot 10.

The hunter's body (`hunter1.cat`): slot 0 killed on land, slot 1 drowning followed by slot 2; slot 3 unknown.
Weapons: 0 take out, 1 fire, 2 put away, 3 reload ([details](formats.md#weapons-and-the-hunters-hands)).

---

## Models

| Pattern | Count | Used by | Replace? |
|---|---|---|---|
| `models/characters/*.3dn` | 26 | the `.cat` files above | care: keep the point count of the animations (or replace the `.ani` files too) |
| `models/weapons/<weapon>.3dn`, `muzzle_flash.3dn` | 8 | weapon `.cat` files, the revolver flash | care |
| `ship2a.3dn`, `sship1.3dn`, `bag1.3dn` | 3 | vehicle `.cat` files | care (`ship2a` is animated) |
| `compas.3dn` | 1 | the HUD compass (texture `compas`) | safe |
| `sky_sphere.3dn` | 1 | the sky dome of every map (texture from the `.rst`) | safe |
| `wind.3dn` | 1 | nothing | - |
| `models/objects/<area>_obj_<N>.3dn` | 33, 34, 21, 36, 24, 40 (areas 1-6) | the `[objects]` of that area's `.rst` (and `trophy.rst` uses area 1's) | safe (static; scale 2) |
| `models/objects/af_pbush_<N>`, `af_pig_00`, `af_plm_<N>`, `af_wot_<N>`, `monolith` | 16 | `area7.rst` | safe |
| `area6_obj_18` .. `_21`, `lilia` | 5 | nothing | - |

---

## Animations

| Pattern | Count | Used by | Replace? |
|---|---|---|---|
| `animations/characters/*.ani` | 215 | creature `.cat` files (names in the `.cat`) | care: point count = the model's, at least 2 frames |
| `coelophysis_<walk/run/...>.ani` | 11 | nothing (`coelophysis.cat` uses `coelophisis_animation_<N>`) | - |
| `animations/weapons/<weapon>_animation_<0..3>.ani`, `revolver_<up/fire/down/reload>.ani` | 27 | weapon `.cat` files | care |
| `muzzle_flash_fire.ani` | 1 | the revolver flash | care |
| `ship2a_animation_0.ani`, `bag1_animation_0.ani` | 2 | drop ship, supply bag | care |

---

## Maps

| Map | Files | Menu name (key) | Notes |
|---|---|---|---|
| `area1` | `area1.man`, `area1.rst` | Delphaeus Hills (`STR_AREA1`, card `STR_AREA1_INFO`) | dawn / day / night |
| `area2` | `area2.*` | Fort Ciskin (`STR_AREA2`) | |
| `area3` | `area3.*` | Vengar Fjords (`STR_AREA3`) | |
| `area4` | `area4.*` | Manya Jungle (`STR_AREA4`) | |
| `area5` | `area5.*` | Mount Ravan (`STR_AREA5`) | also the Survive mode map (day) |
| `area6` | `area6.*` | Ravaren's Bridge (`STR_AREA6`) | |
| `area7` | `area7.*` | Nibelungen Paradise (`STR_AREA7`) | all ground from the low-resolution tiles (`use_second_lod`) |
| `trophy` | `trophy.*` | the trophy room | start places set by the game; no map picture |

Replace? **care**: see [Maps](formats.md#maps-man) and [Map resources](formats.md#map-resources-rst). The list of
maps is fixed in the game (`area1` .. `area7`); a new map with its own name needs a [content pack](content.md).

Files each map loads (`<tod>` = `dawn`, `day`, `night`, the chosen time of day):

| File | Shipped as | Replace? |
|---|---|---|
| `<area>.man`, `<area>.rst` | binary / text | care |
| tiles atlas `<area>_tiles` (from `[tiles]`) | `.pkm` 512 x 512 (areas 1, 3, 7) or 1024 x 512 (2, 4, 5, 6); `trophy_tiles.tga` 256 | care: 64-pixel tiles, same tile indices |
| far-object sprites `<area>_sprites` | `.crt` 1024 x 512 / 512 x 512; `area7_sprites.tga` 1024 x 256; trophy uses `area1_sprites` | care: 128-pixel cells at the `lod_sprite_index` positions |
| grass atlas `area_grass_A` / `area_grass_B` | `.tga` 256 x 256 (2 x 2 cells) | safe |
| grass mask `<area>_grass_mask` | `.tga` (8 or 24-bit), size of the tiles atlas | safe |
| `<area>_<tod>_shadowmap` | `.pkm` 1024 x 1024; area7: one `area7_shadowmap.pkm`; trophy: `trophy_day_shadowmap.pkm` | care: a `.pkm` can only be replaced by a `.pkm` |
| `<area>_<tod>_map` (map screen) | `.crt` 256 x 256; area2: `.tga` | safe: exactly 256 x 256 |
| `detailmap_default` | `.pkm` 128 x 128 | safe |
| sky textures named in `[sky]` | `.tga` 256 x 256 (see below) | safe |
| cloud shadows `<clouds>.raw` + `<clouds>.tga` | 128 x 128 | safe |
| sounds named in `[sounds]` / `[ambients]` | `.wav` | safe |
| object models and textures named in `[objects]` | `.3dn` + textures | safe |
| `sky_sphere.3dn`, `a_underw.wav`, `white.tga` | shared | safe |

Sky textures used by the shipped maps: gradients `grad5`, `sunset_grad_3a`, `car_sunset_grad2`, `car_sunset_grad3`,
`car_night_grad1`, `car_night_grad2`, `car_sunset_sky`, `car_night_sky`; cloud layers `storm_sky_3`, `clear_sky_1`;
cloud shadows `area5_clouds`, `area6_clouds`, `car_clouds1`, `car_clouds2`. The other files in `textures/sky/` are not
used by any map.

---

## Textures

| Folder / pattern | Formats shipped | Used by | Replace? |
|---|---|---|---|
| `textures/characters/` | 14 `.pkm`, 9 `.tga`, 3 `.crt`, all 256 x 256 | creature and hunter models | safe (mind the `.pkm` rule) |
| `textures/weapons/` | `.pkm` 256 (pistol, shotgun, dbsgun, x_bow, rifle), `revolver.crt` 512, `sniper.crt` 8 x 8, `muzzle_flash.tga` 64 | weapon models (weapon and hands in one texture) | safe |
| `textures/misc/` | `bag1.pkm`, `ship2a.tga`, `sship1.tga` | vehicles | safe |
| `textures/objects/<area>_obj_<N>`, `af_*`, `monolith` | `.crt` / `.pkm` / `.tga`, mostly 256 x 256 | map object models (cut-outs need alpha: `.crt` / 32-bit `.tga`) | safe |
| `textures/objects/<area>_sprites` | `.crt` / `.tga` | far-object sprite atlases | care |
| `trophy_sprites.crt` | PVRTC 32 x 32 | nothing | - |
| `textures/tiles/` | `.pkm`, `trophy_tiles.tga` | ground tile atlases | care |
| `textures/maps/` | see [Maps](#maps) | | |
| `textures/sky/` | `.tga`, `.raw` | sky (see [Maps](#maps)) | safe |
| `textures/grass/` | `.tga` | grass atlases (`area_rock_A` unused) | safe |
| `textures/detail/detailmap_default.pkm` | `.pkm` 128 | ground detail | safe |
| `textures/fx/particle.crt` | 64 x 64 RGBA | every particle | safe |
| `textures/fx/white.tga` | 16 x 16 | plain fills, shadow map fallback | safe (keep it white) |
| `textures/gui/`, `textures/menu/` | see [Menu and HUD art](#menu-and-hud-art) | | |

---

## Sounds

All `.wav`, mostly IMA ADPCM mono 22050 Hz ([format](formats.md#sounds-wav)). Replace? **safe** for all; keep the
names.

| Pattern | Count | Loaded | Played |
|---|---|---|---|
| `sounds/characters/<name>.wav` | 215 | with the `.cat` that names them | by animation (`sound_index`) |
| `sounds/weapons/<weapon>_sound_<0..3>.wav`, `revolver_sound_<up/fire/down/reload>.wav` | 27 | weapon `.cat` | take out, fire, put away, reload |
| `sounds/calls/call<N>_a/b/c.wav` | 52 | game start | decoy call of hunt species type N + 15 (`call1` = Parasaurolophus ... `call18` = Iguanodon), and the answer; `_b` / `_c` only for species with 2 / 3 call variants (Coelophysis `call17` and Iguanodon `call18` have 2) |
| `sounds/ambients/<area>_ambient_sound_<N>.wav` | 60 | per map (`[ambients]`) | looping zone background |
| `sounds/ambients/<area>_random_sound_<N>.wav`, `b_*.wav` (area 7) | 150 | per map (`[sounds]`) | random sounds around the hunter |
| `hwalk1..3.wav` | 3 | game start | hunter footsteps |
| `footw1..3.wav` | 3 | game start | footsteps in water, entering / leaving water |
| `bush1..3.wav` | 3 | game start | walking through a bush (`make_noise` objects) |
| `hum_die1..4.wav` | 4 | game start | hunter death |
| `hunter1_sound_0.wav` | 1 | `hunter1.cat` | the hunter's body |
| `cam_shot_start.wav`, `cam_shot_fin.wav`, `cam_zoom.wav` | 3 | game start | photo camera |
| `ship2a_sound_<0..5>.wav`, `sship1_sound_<0..1>.wav`, `bag1_sound_<0..1>.wav` | 10 | game start | drop ship, supply ship, supply bag (by slot number) |
| `a_underw.wav` | 1 | per map | ambient under water |
| `menumusic_cmpr.wav` | 1 | game start | menu music (loops) |
| `menugo.wav`, `menugo2.wav`, `menumov.wav` | 3 | never | - |

Some files in `sounds/characters/` are not named by any `.cat` (for example the `coelophysis_*` set; the game uses
`coelophisis_sound_<N>`).

---

## Menu and HUD art

| File | Loaded | Replace? |
|---|---|---|
| `ui/sprites_backgrounds.cfg`, `sprites_buttons.cfg`, `sprites_game_gui.cfg`, `sprites_menu.cfg`, `sprites_free_to_play_shop.cfg`, `sprites_menu_dinhunter.cfg` | game start, in this order | care: keep every sprite name the game draws ([format](formats.md#menu-and-hud-art-sprite-cfg)) |
| `ui/sprites_menu_iceage.cfg`, `sprites_free_version.cfg`, `sprites_go.cfg` | never | - |
| `textures/menu/menu_02.tga` (1024 x 2048), `menu_01.pkm` (2048 x 2048; `menu_01.tga` is never used), `popup_backgrouds_01.crt` | through the sprite files | safe with the same layout |
| `textures/gui/gui.tga`, `gui_02.tga`, `gui_03.tga`, `gui_04.crt`, `gui_05.crt`, `save_load.tga`, `button_close.crt`, `viewfinder.crt`, `binoculars.crt` | through the sprite files | safe with the same layout |
| `vignette_screen.crt`, `binoculars.crt`, `photoframe.tga`, `compas.crt` | game start, by name | safe |

Sprite coordinates are in half texture pixels, top-left origin; an atlas repainted at the same size and layout needs no
`.cfg` change. Sprite names the game builds from numbers: `button_area_active_<1..7>` / `_inactive_`,
`button_dino_active_<1..18>` / `_inactive_` (species type - 15), `button_weapon_active_<1..8>` / `_inactive_`
(weapon slot), `game_weapon_button_<1..8>` (the HUD weapon icon). Other names are fixed in the game (for example
`menu_main_logo`, `binoculars_sight`, `binoculars_crosshair`, `player_on_map`, `character_on_map`,
`player_view_on_map`, `map_upper_border`, `game_call_circle`): keep every name the shipped `.cfg` files define.

---

## Fonts

| Font (name used by the game) | File | Texture | Replace? |
|---|---|---|---|
| `ccra14` | `ccra14.fnt` (1:1) | `ccra14.tga` 256 x 256 (declared 128 x 128) | safe |
| `lith18` | `lith18.fnthd` (HD, drawn at half size) | `lith18_hd.tga` 512 x 512 | safe |
| `ofs13` | `ofs13.fnthd` | `ofs26.tga` 512 x 256 | safe |
| `ofs15` | `ofs15.fnthd` | `ofs30.tga` 512 x 256 | safe |

Glyphs for codes 32 .. 255 (Windows-1252); not every font has every character. [Format](formats.md#fonts-fnt-fnthd).

---

## Localisation

`localizations/strings.csv`: 335 keys, columns `key,en,de,fr,es`, Windows-1252, CRLF. Read at game start; replace?
**care** (the whole file; keep the cell count of every line). `strings_ia.csv` is never read (it is Ice Age's: see
[Ice Age](#ice-age)).
[Format and rules](formats.md#localisation-stringscsv).

**Choosing the language:** the game asks the system once at start: on PC the variable `CARNIVORES_LANG`, else
`LC_ALL`, `LC_MESSAGES`, `LANG`, else the system's preferred language. `de`, `fr`, `es` / `es-MX` pick their column;
everything else picks `en`. Example: `CARNIVORES_LANG=fr ./carnivores`.

**The keys,** grouped (all start with `STR_`):

| Group | Keys |
|---|---|
| Species names | `PARASAUROLOPHUS ANKYLOSAURUS STEGOSAURUS ALLOSAURUS CHASMOSAURUS VELOCIRAPTOR SPINOSAURUS CERATOSAURUS T_REX PACHYCEPHALLOSAURUS AMARGASAURUS OVIRAPTOR TROODON UTAHRAPTOR CARNOTAURUS COELOPHYSIS IGUANODON GIGANTORAPTOR` (each with `_INFO`, the menu card), `MOSCHOPS GALLIMIMUS DIMORPHODON PTERANODON DIMETRODON BRACHIOSAURUS` (no card). Names below 32 bytes |
| Weapons | `WEAPON1` .. `WEAPON6` (pistol, shotgun, double-barrel, crossbow, rifle, sniper), `REVOLVER`, `PHOTO_CAMERA`; `_INFO` cards; `NO_WEAPON`, `NO_WEAPON_INFO`, `AMMO_COST`, `AMMO_COST_SHORT`, `OUT_OF_AMMO`. Names below 32 bytes |
| Areas | `AREA1` .. `AREA7` (below 32 bytes) with `_INFO`, `AREA_MAP`, `LOADING_AREA`, `NO_DINO`, `NO_DINO_INFO` |
| Time of day, modifiers | `DAWN_FULL DAWN_INFO DAY_FULL DAY_INFO NIGHT_FULL NIGHT_INFO OBSERVER_MODE OBSERVER_MODE_FULL OBSERVER_MODE_INFO RADAR_FULL RADAR_INFO CAMOUFLAGE_FULL CAMOUFLAGE_INFO COVER_SCENT_FULL COVER_SCENT_INFO TRANQUILIZER_FULL TRANQUILIZER_INFO MAX_DINOS_RESTRICT` |
| Hunt HUD and results | `BINOCULARS_DISTANCE BINOCULARS_WEIGHT PHOTOMODE_ZOOM PHOTOMODE_CAMERA_ROLL SPECIFY_DESTINATION SPECIFY_DESTINATION_POSITION GAME_RELOCATE GAME_RESUPPLY RELOCATE RELOCATION_1 RELOCATION_RECEIVED RESUPPLY_ON_THE_WAY RESUPPLY_RECEIVED SHOULD_PICK_UP_RESUPPLY NO_RESUPPLY_IN_WATER EVACUATION_1 EVACUATION_2 ESCAPED KILLED_*` (killed by a species, `KILLED_WATER`, `KILLED_FOG`; also Ice Age species never used), `TIME SCORE WAVE` |
| Statistics, trophies | `GAME_STATISTICS GAME_RESULTS STATISTICS_CONTINUE STATISTICS_HUNT STATISTICS_PLAY_AGAIN STATISTICS_SURVIVE SHOTS_MADE SHOTS_SUCCEED ACCURACY ACCURACY_SCORE SHOOTING_SCORE PATH_TRAVELED DINOSAURS_HUNTED CREDITS_EARNED CREDITS_TOTAL ARCADE_DINOS ARCADE_SCORE ARCADE_SCORE_TROPHY ARCADE_WAVES ARCADE_WAVES_TROPHY TROPHY TROPHY_NAME TROPHY_LENGTH TROPHY_WEIGHT TROPHY_SCORE TROPHY_RANGE TROPHY_WEAPON DELETE_TROPHY_ORLY DELETE_TROPHY_YES DELETE_TROPHY_NO PUBLISH_TROPHY PUBLISH_STATISTICS` |
| Menus | `HUNT SURVIVE TROPHY OPTIONS HELP HELP_CONTROLS HELP_DINOPEDIA HELP_HUNTING HELP_SCORING READ_HELP ABOUT MORE MORE_GAMES BACK NEXT GO OK YES NO CANCEL ON OFF GAME_MENU GAME_OPTIONS GAME_RESTART GAME_EXIT GAME_ESCAPE GAME_EDITION RESTART_ORLY RESTART_YES RESTART_NO ACHIEVEMENTS ACHIEVEMENT_UNLOCKED` |
| Options | `SOUND_VOLUME BRIGHTNESS SENSITIVITY ACCELERATION INVERT_HORIZONTAL INVERT_VERTICAL FIRING_METHOD QUICK_TAP LEFT_BUTTON MIDDLE_BUTTON LEFTY_MODE MEASUREMENT METRIC IMPERIAL BLOOD_TRAILS VISUAL_QUALITY LOW MEDIUM HIGH GRAPHICS GRAPHICS_AUTO GRAPHICS_BEST_QUALITY GRAPHICS_BEST_PERFORMANCE GRAPHICS_POWER_SAVING GRASS SHOW_FPS RESET_TO_DEFAULTS` |
| Shop, credits, offers | `SHOP_*` (25), `CREDITS CREDITS_RECEIVED COST LICENSE_COST BUY BUY_FULL_VERSION UPGRADE UPGRADE_NOW FREE FREE_FROM_ADS NO_ADS FULL_INFO PRO_BUNDLE PRO_BUNDLE_DESCRIPTION OFFERS OFFERS_DESCRIPTION DAILYOFFER_TITLE DAILYOFFER_TEXT FEW_PTS_POPUP_GET FEW_PTS_POPUP_SKIP GET_FREE_CONTENT_* GET_RELOCATE_AVAILABLE_TIME GET_RELOCATION_IN_GAME GET_RESUPPLY_IN_GAME UNLOCK_ITEM_DESCRIPTION REVIVE_* RESTORE_PURCHASES PURCHASES_RESTORED PURCHASE_ERROR_*` |
| Accounts, cloud, privacy (Android services) | `FACEBOOK_LOGIN FACEBOOK_LOGOUT GOOGLE_GAMES_SIGN_IN GOOGLE_GAMES_SIGN_OUT YOUR_ACCOUNT CLOUD_* SYNC_MESSAGE PROGRESS_SYNCHRONIZED OFFLINE UPDATE UPDATE_TITLE UPDATE_TEXT CARNIVORES_HD_MIGRATE PRIVACY_*` |
| PC port (optional, not in the file) | `PORT_LOCK_TROPHY PORT_UNLOCK_TROPHY PORT_DELETE_TROPHY` |

The species `_INFO` cards and `RADAR_INFO`, `CAMOUFLAGE_INFO`, `COVER_SCENT_INFO`, `TRANQUILIZER_INFO` may contain one
`%d`, replaced by a number from the game; never put `%s` into them (it reads a text that is not there). Cards must
stay below 512 bytes.

---

## Shaders

`shaders/sh_*.vsh` / `.fsh` (45 files): replace? **care**: a shader that does not compile ends the game
([details](formats.md#shaders-vsh-fsh)). Used by the game: `sh_world_compas`, `sh_gui_sprite`, `sh_world_sky_plane`,
`sh_model_diffuse`, `sh_world_model_shadow` (+ `_blend.fsh`), `sh_world_particles`, `sh_world_terrain`,
`sh_world_terrain_simple`, `sh_world_terrain_underwater`, `sh_world_water`, `sh_world_water_underwater`,
`sh_world_model` (+ `_nodiscard.fsh`), `sh_world_model_simple` (+ `_nodiscard.fsh`), `sh_world_sprite`
(+ `_blend.fsh`), `sh_world_sprite_blend_nobranch`, `sh_world_grass` (+ `_blend.fsh`), `sh_world_grass_blend_nobranch`,
`sh_gui_empty`. Not used: `sh_gui_postscreen`, `sh_world_clip_plane`.

---

## Other files

| File | What | Replace? |
|---|---|---|
| `common.tag`, `common_android.tag`, `dinhunter.tag`, `dinhunter_android.tag` | must exist or the game does not start | no |
| `user_privacy/user_privacy_config.json`, `PrivacyPolicy.txt`, `TermsOfUse.txt` | first-start consent dialog | no |
| `Help/*` (51 files: HTML in four languages, PNG pictures, CSS) | Android help pages; the PC port does not show them | no |
| `lut/lut.tga`, `lut/lut_normal.tga` | not read by the game | no |
| `localizations/strings_ia.csv` | not read | no |

Saves and settings are not in `data/` but in the save folder (`~/.local/share/carnivores/` on Linux,
`%APPDATA%\carnivores\` on Windows): `carnivores.st` (encrypted profile), `config_settings.json`,
`carnivores.content.json`, `moddata/`, `screenshots/`. They are not meant to be modded.

---

## Files the game asks for that do not exist

Normal, logged as "not found" at debug level: the texture fallbacks (`.pkm` / `.crthd` tried before the shipped
`.tga` / `.crt`), `<area>_shadowmap.tga` (fallback after the time-of-day shadow map), `area7_<tod>_shadowmap` and
`trophy_dawn/night_shadowmap` (area 7 and the trophy room use the fallbacks), `<name>.fnthd` for `ccra14`, and the
Ice Age `.cat` names listed above (only if such a species were requested). A mod can provide any of these names.

---

## Ice Age

Carnivores: Ice Age's data (from its 2.0.1 APK, in `data-iceage/` next to the executable: 1,189 files, 171 MB) uses the
same formats and folder layout as above; a mod for Ice Age replaces its files the same way (by bare name), from the same
`mods` folder, when its mod.json says `"games": ["iceage"]` ([Games](mods.md#games)). What differs:

| | Ice Age |
|---|---|
| start-up check files | `common.tag`, `common_android.tag`, `iceage.tag`, `iceage_android.tag` |
| maps | **5** hunting areas, `area1` .. `area5` (`.man` + `.rst`), and `trophy`: McRath Island, Ravaren's Bridge, Ring of Infernus, Dry Nodus Lake, The Giant's Boot (`STR_AREA1` .. `STR_AREA5`). At night half as many ambient animals. No residents (Dinosaur Hunter's five Brachiosaurus) |
| hunt animals (`characters/`, loaded at hunt start when selected) | `bronto` 116 Brontoteriy, `hog` 117 Wild Boar, `wolf` 118, `rhino` 119 Wooly Rhinoceros, `diatr` 120 Diatryma, `deer` 121 Megaloceros, `smilo` 122 Smilodon, `mamm` 123 Mammoth, `bear` 124, `indricothere` 125 Indricotherium, `hyaenodon` 126, `bigfoot` 127 The Yeti, `doedicurus` 128, `andrewsarchus` 129, `titanis` 130 (`.cat`; the number is the character type, the species ids are in the [species tables](api/world.md#species)) |
| ambient animals (loaded at game start) | `pig1` 107 (pig), `archeo` 108 (Archaeopteryx, a flyer) instead of Moschops ... Brachiosaurus |
| hunter | `hunter1` (the hunter's body), `hunter2` (type 40: the body when the Doedicurus killed him); `poacher.cat` is never loaded |
| weapons, ships, supply bag | the same eight weapons and files as Dinosaur Hunter (`pistol` .. `revolver`, `ship2a`, `sship1`, `bag1`) |
| animation slots | each animal's own order, read from its AI: walk 0, run 1, then idles, attack, lunge, swim, death (the [species tables](api/world.md#species) give the ones mods need) |
| calls | `call<N>_a/b/c.wav` with N = type - 115 (1 = Brontoteriy ... 15 = Titanis) |
| texts | `localizations/strings_ia.csv` (70 keys, LF line ends) is read **first**, then `strings.csv` (Ice Age's own copy) appended as one table: a key in `strings_ia.csv` wins. It holds the animals (`STR_ANIMAL1` .. `STR_ANIMAL15` = types 116 .. 130, each with `_INFO`; `STR_PIG`, `STR_ARCHAEOPTERYX`), the maps (`STR_AREA1` .. `STR_AREA5`), the weapons and the Ice Age wording of the hunt texts |
| balance values | the same keys for weapons and maps (`AREA1_PRICE` .. `AREA5_PRICE`); animals `DINO_<NAME>_HEALTH / _PRICE / _SCORE` with `BRONTOTERIY WILD_BOAR WOLF RHINOCEROS DIATRYMA DEER INDRICOTHERE DOEDICURUS SMILODON MAMMOTH TITANIS HYAENODON ANDREWSARCHUS BEAR BIGFOOT` |
| saves | `carnivores-iceage` instead of `carnivores` (`%APPDATA%\carnivores-iceage`, `~/.local/share/carnivores-iceage`): its own profile, trophies, mod data and settings |

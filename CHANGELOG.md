# Changelog

Windows, Linux and Android share one version number: every release has all three builds. Up to 2.3.0 the Android app
had a repository of its own (Carnivores-Android); its changes are listed here under **Android**.

## 2.7.0 — Carnivores 2 mods, view distance, the touch tray

### Carnivores 2 mods

- **Drop in and play**: a Carnivores 2 Modders Edition (MEE) mod, or an older Carnivores 2 mod, put into the mods folder
  as a folder or a zip is converted once on the next start (seconds) and loaded like any mod; the conversion is redone
  when the mod's files change. Its maps (terrain, objects, water, fog, ambient sounds), animals and weapons appear in
  the hunt menus with pictures rendered from their models; its menu art goes behind the game's own menus; its hunter
  sounds and menu music replace the game's while it is on.
- **Its rules**: MEE's spawn tables (groups, packs and herds, regions, avoided areas, animals that follow the hunter, per
  map, time of day and chosen species), per-map stat changes, snow, start credits and equipment prices and cards.
- **Its animals**: their speeds, turning, kill reach, calls (who answers, who flees), charging plant eaters, senses,
  idle groups with MEE's chances, several deaths and kills, the kill camera and the hunter's body in kills (the mod's
  hunter models, synced or carried away), blood colours, radar marks ("?" for mystery animals), binocular hiding and
  trophy poses. MEE's fish, sea reptiles and seabirds swim, leap and fly with AIs of their own; its wolves, bears,
  mammoths, deer, boars, rhinos and smilodons run on Ice Age's AIs.
- **Its guns**: full and semi auto with a mode switch, manual and auto racking, partial reloads, empty animations,
  projectiles with drop, retrievable bolts, recoil and sway, the mod's crosshair, muzzle flashes, faster running,
  hit trackers on the map, per-map models, clear sight glass, and the game's full-screen scope for its scoped rifles.
  New keys and the touch buttons RELOAD, RACK and MODE; keyboard T / G / V, controller B / D-pad.
- **Its survival mode**, where the mod defines one.
- **Its hunt menu**: the species page offers the mod's own hunt list from its `_MENU.TXT` (categories or single
  dinosaurs, whatever the mod lists), with its names, prices, cards and licence pictures; a choice hunts that MEE slot
  by the mod's rules, the other animals come by the mod's rules alone, and any trophy shot counts at full score. Radar
  and calls follow the chosen entry. For mods: a species with `"choice": true` is a hunt-menu entry that is no creature.
- **Its ground**: the hunter walks on bridges and objects, is stopped by their boxes and slides off slopes as in
  Carnivores 2, and walks, runs, swims and jumps at MEE's speeds, eye height and landing (`.rst` keys `walkable`,
  `bound_boxes`, `classic_movement`).
- **On the Mods screen** a converted mod carries an **MEE** or **C2** badge, a note and a **What is different** list
  from its import report; every MEE setting the game does not carry is named there, none is dropped silently.
- **Add-on packs**: a Carnivores 2 add-on made to be pasted into another `_RES.TXT` (creature blocks without maps,
  "replacing the lines for the Spinosaurus" and the like) is converted too: each creature joins the game's species on every
  map, at the licence price of the species whose AI it uses, with its own calls, card and picture when it has them.

### More

- **View distance**: Options → VIEW DISTANCE, Normal (the original 152 m), Far, Very far and Extreme (456 m); the
  ground, water, objects, creatures and fog follow it; from the next hunt.
- **Touch tray**: mods' touch buttons share one tray on the phone; a setting hides the MODS button.
- **Mods apply at once**: switching a mod on or off changes its textures, menus, sprites, sounds and music without a
  restart; the open hunt menu follows, keeping your choices.
- **Room for big mods**: 1024 character types (was 256: about 980 added animals and weapons), more UI elements, the
  hunt menu past 128 species.
- **Ice Age's AIs in Dinosaur Hunter**: a content pack species may name an Ice Age animal as its `"ai"`.
- **Modding API 7**: species fields for looks, motion and kills, `slot:rack`, `slot:switchMode`, `slot.fireMode`,
  `slot.chambered`, `weather.viewDistance` up to 58368; content keys for swimming creatures, weapon handling, looks,
  motion and animation sets.
- **Online play**: the network protocol is 2 (species numbers past 255); 2.6.0 and 2.7.0 do not connect.
- **Fixes**: the trophy room could crash after a first start that converted mods; the hunt menu's species and maps
  past the 128th could not be chosen (the 129th species was taken for a weapon); a map's own ambient species from a
  content pack were never placed (only ones already loaded for other reasons); on a phone, a look drag that started on
  the weapon button could open the weapon chooser and pick the camera (the call button's decoy menu the same).

## 2.6.0 — the final version: controller support and longevity polish

### Game controllers

- **Play with a controller**: Xbox, PlayStation, Switch Pro and most other pads, plugged in or paired at any time, and
  the **Steam Deck**, with its own controls or with Steam Input's controller when the game is added to Steam as a
  non-Steam game. Windows and Linux.
- **In a hunt**: the left stick moves (a light push walks, a full one runs; L3 runs), the right stick looks (a deadzone,
  slow for small pushes so you can aim, and the game's own sensitivity and invert options), RT fires, LT holds the
  binoculars, A jumps, X takes the weapon out or puts it away, LB / RB change weapons, Y calls (hold it, then pick the
  species with the D-pad and A), D-pad down resupplies, Back opens the map and Start the in-hunt menu. It rumbles when
  you shoot and when you are bitten. In the trophy room Y shows the photos, X locks a trophy, D-pad down deletes it.
- **In the menus** a cursor: the left stick moves it, the D-pad jumps it from button to button, A clicks (held: drags,
  for the sliders), B goes back. The Mods screen, the mod menu (hold Back), the console and the key bindings move with
  the D-pad, A selects and B goes back.
- **Options → Controls**: a Controller column to change the hunt's buttons like keys, and a Controller tab with the
  stick deadzone, the look speed, invert Y, vibration and **gyro aiming** (PlayStation and Switch Pro controllers, the
  Steam Deck without Steam Input; always, or with the binoculars up). The on-screen hints show the controller's buttons
  while you play with one.
- On a Steam Deck a text field (the console, the search of the community mods) opens Steam's on-screen keyboard.
- Keyboard, mouse and touch play exactly as before.
- **For mods**: a controller's buttons are `key` events named by position, `"Pad A"` (the bottom button, Cross on a
  PlayStation pad), `"Pad B"`, `"Pad X"`, `"Pad Y"`, `"Pad LB"`, `"Pad RB"`, `"Pad LT"`, `"Pad RT"`, `"Pad L3"`,
  `"Pad R3"`, `"Pad Back"`, `"Pad Start"`, `"Pad Up"`, `"Pad Down"`, `"Pad Left"`, `"Pad Right"` (the D-pad) and the
  back paddles `"Pad L4"` … `"Pad R5"`; `keys.bind("Pad Y", fn)` and `keys.down("Pad RT")` take them too. Two new game
  actions for `keys.binding`: `nextweapon` and `prevweapon`.

### Modding API 6

- **`menu.startHunt{map, time, observer, species, weapons, equipment}`**: a mod starts a hunt from the menus with a
  choice of its own, as if the player had picked it in the hunt menu and pressed HUNT (the same licences and checks,
  the ammunition paid the same way). A mod can draw a whole hunt screen of its own and start the hunt from it; Done
  after that hunt goes back to the main menu.
- **The `move` event**: a mod walks the hunter itself. Every frame it gets the keys, whether he is on the ground, his
  heading and his velocity, and gives back the velocity he moves with; the game's collisions, slopes and gravity
  still apply. Momentum, ice, air control, a jetpack: whatever walking a mod wants. **`player.worldVelocity()`** reads
  his velocity at any time.
- **`player.headBob(k)`**, **`player.aimTurn(k)`**, **`player.mouseSmoothing(n)`**: the view's bob (0: steady), how
  fast he turns with a weapon up (the game: half), and the mouse look's smoothing (1: raw).

### Longevity polish

- Mods' files are loaded more robustly: a damaged or malformed model, animation, picture or map in a mod is left out
  with a line in the log (a species then falls back to its base's files), and the game's own files load as before.
- A mod that gets stuck in a loop is now always stopped after a few seconds, wherever in its script it is stuck.
- Mods stay out of each other's way: one mod can no longer change the string functions or the menu items another mod
  uses.

### Fixes

- The Mods screen's details panel (a mod's page in Community mods and in Installed) no longer shakes when its page
  only just fits: its scrollbar came and went every frame. The scrollbar now always shows there.
- A hunt with more than 32 kills (only mods' hunts get there, e.g. a horde of spawned dinosaurs) no longer crashes:
  the game's list of the hunt's trophies holds 32, and the kills after that ran over memory beyond it. Later kills
  still pay their credits; the drop ship's queue holds 250.
- `game.screen()` and `ui.screen()` give the window's size from the first frame on: they gave -1 until the port had
  drawn a frame of its own (a mod's window, the mod menu, a `draw` handler), for instance on the main menu.

## 2.5.0 — community mods in the game, the game's own look, Nightfall

### Community mods in the game

- **The Mods screen has a Community mods tab**: the mods submitted to the community site that run in your game and its
  version (Ice Age mods in Ice Age, nothing that needs a newer game), with their pictures, descriptions and versions.
  **Install** with one tap: the mod is downloaded, checked against the site's checksum and switched on at once, with
  the mods it requires. **Update** when the site has a newer version, **Remove** to delete it. Windows, Linux (with the
  system's libcurl) and Android. The game contacts the site only once you open the tab.
- The Mods screen opens on that tab while no mods are installed. Mods shared anywhere else still go into the mods folder
  by hand (the Installed tab).
- Mods can use JPEG images too (`draw.image`, `ui.image`, glTF textures), not only PNG.

### The game's own look for the mod screens

- **The Mods screen, the mod menu, the console, the key bindings and your mods' windows look like the game now**:
  Dinosaur Hunter draws them with its hazard-striped popup frame, its stone buttons and its red lamps for check boxes;
  Ice Age with its icy stone. Buttons, tabs and titles are in the game's own lettering, text in the font of its hunt
  menu. It all comes from the game's files, so a mod that changes the menus' art changes these screens too. Text a
  mod draws on the HUD is in the game's font as well.
- **A new Installed tab**: every mod on a card with its picture, version and description, and the mod you pick in full
  beside the list: switch it on or off, **Remove** it, **Update** it when the community site has a newer version, open
  its page. Switching mods on and off and changing their order apply at once: there is no Apply any more.
- On the PC a mod's windows (`ui.window`) are bigger by as much as the new lettering is (the size the mod asks for,
  about 1.5 times), so what fitted before still fits, and a window that would reach past the screen's edge moves in.
- **On a phone** the mod screens scroll with a finger (drag and flick, as any list on the phone), their buttons are
  bigger and the buttons of a row that does not fit go on to the next line.

### Modding API 5

- **`sound.ambience(volume)`**: the map's own ambient sounds (the zone's background loop and the random birds, insects
  and frogs around the hunter) louder, quieter or off, for the hunt; your mod's sounds are not touched. Undone when
  the mod unloads. A mod for older games too checks first: `if sound.ambience then ... end`.
- **A map's `loadout`** in content packs: `"loadout": {"weapons": ["pistol"], "equipment": []}` makes a new map start
  its hunt from the map page: NEXT goes straight into the hunt, for the map's first `huntable` species, with only these
  weapons and this equipment, whatever licences the player owns and without paying for them. Older games ignore the
  field and show the species and weapon pages as usual. `content.maps()` entries have it too.
- **Touch buttons that look like the game's**: `touch.button{icon = "hud/light.png"}` draws the game's yellow disc with
  your picture cut out of it, like the game's own buttons (`touch.icon` changes it), and `replace = "binoculars"` (or
  `"call"`, `"weapon"`, `"fire"`, `"resupply"`) puts your button in the place of one of the game's: the game's makes
  way while yours is there. Older games ignore both: give the button a label too.

### Examples

- **Nightfall**: a horror hunt for Dinosaur Hunter, made only with the Mod API. On the map Nightfall (Manya Jungle at
  night) you are dropped off alone in a storm: switch on four radio beacons before the pickup at dawn, read the survey
  team's notes, keep your flashlight charged, and stay away from what answers your calls. On a phone its flashlight
  button takes the binoculars' place, and USE shows only when there is something to use. It is on the community site
  too: **MODS** → **Community mods** → **Install**.
- **Flashlight & Weather**: Nightfall's flashlight in every hunt (F, or its button on a phone), and the hunt's weather
  from the mod menu's **Weather** tab: presets that fade in, Nightfall's black rainy night among them, then the rain,
  the clouds, the lightning, the snow, how far you see and how dark it is.

### Documentation

- **A new look for the documentation website**: the API search in the header, the contents beside every page (a
  menu on a phone), every function on a card of its own. Prefer the old look? **Switch to the classic style** at the
  bottom of any page: the website remembers the choice, and the same link brings the new look back.
- The website links to the community mods site in its header.

### Fixes

- **Again** on a hunt's results (after dying, say) starts the new hunt for mods too: they get `hunt_end` and then
  `hunt_start`, as when a hunt begins from the menus. Mods that set up their hunt there (flocks, creatures they add or
  send away) were not set up for a hunt begun with Again.
- On a phone, `game.screen()`, `ui.screen()` and `draw.screen()` give the screen in the units mods draw and place
  windows in, as on PC and as the `draw` event's `e.width` / `e.height` (they gave its pixels, some 3 times more: a HUD
  placed from them was off the screen).

## 2.4.0 — models from Blender

### One home for PC and Android

- The Windows, Linux and Android builds are released together, from this repository (formerly Carnivores-PC), with one
  README, one changelog and one documentation website, now at dinohunter213.github.io/Carnivores-Modding-API. The
  Carnivores-Android repository keeps the older Android releases and points here.

### glTF models

- **The game loads glTF models** (`.glb`, or `.gltf` with its files), the format Blender and most 3D tools export: a
  creature, weapon or map object made in Blender goes into a mod as it is, with its skeleton, shape keys, animations
  and texture. A `.cat` names its parts like any model. Guide: Models from Blender (glTF).
- **Tools** (`tools/gltf/`): a game creature into Blender and out as glTF, a glTF inspector, and a cleaner that
  removes your home folder from a `.blend` before you share it.

### Examples

- New: **Extra Dinos**, six new dinosaurs for Dinosaur Hunter, each with its own model, animations, sounds, card,
  hunt-menu picture and Lua brain, all built on one shared brain module: packs of Compsognathus (2.5 m long) that
  shadow the hunter and nip when he stands still, a Therizinosaurus that guards its range with threat displays and
  bluff charges, Diplodocus herds with a whip tail, a Giganotosaurus that stalks the hunter by scent, a Baryonyx that
  lurks in the shallows, and a Concavenator that patrols, tracks the hunter's trail and searches where it lost him.
  They are on the hunt menu's second dinosaur page.
- New: **Extra Guns**, four new weapons for Dinosaur Hunter, each with its own model (with the hunter's hands),
  animations, sounds, stats, card and hunt-menu picture: an Auto Shotgun, a Lever-Action Rifle, a Harpoon Gun and a
  .577 Express Rifle. Each takes the slot of one of the game's weapons (the shotgun, the rifle, the crossbow, the
  double-barrelled shotgun), so all four can go on one hunt.
- New: **Swiftclaw**, a dinosaur made entirely in Blender (model, skeleton, texture, eight animations), with its
  `.blend` to open and change, as a hunt species with its own menu picture.

### Fixes

- The hunt menu's page arrows look like the game's own buttons: carved stone arrows on the hexagon cells and a lamp per
  page (red: the page shown) instead of "<", ">" and "1/2"; the equipment pager too.
- A mod's `.tga` hunt-menu picture fills its cell (it was drawn at half size in a corner); 180 x 200 pictures are as
  sharp as the game's own.
- `sound.play` / `sound.playAt` in a script's first frames (before the game's sound starts) return false instead of
  ending the game.
- The results screen names an animal that has no line of its own (an added species, or an ambient animal a script
  made dangerous): "YOU'VE BEEN KILLED BY MOSCHOPS!" instead of the poison fog's "melted in lava".
- An added species or weapon that uses one of the game's own models (a huntable Moschops made from `mosh.cat`) no
  longer breaks that model when the hunt ends: the map's own Moschops, Gallimimus and the other ambient animals look
  right in the next hunt instead of turning into a heap of polygons.

## 2.3.0 — shaders and weather

Mods can now change how the game looks and what the sky does: colour, style and shape of the world, effects over the
whole picture, their own shaders, and rain, thunderstorms, snow and fog that come and go during a hunt. Both games play
and look exactly as before; everything new is used only by mods. Mods ask for it with `"api": 4` in mod.json.

### Shaders

- **World effects** (`shader.world`): exposure, contrast, saturation, hue, temperature and tint; vision modes (night
  vision, thermal, depth, rainbow, blueprint, matrix); toon shading, posterize, dithering, sepia; a fog and a sonar ring
  by distance; waves, a world that curves away like a tiny planet, wobble, melting and PS1 vertex snapping. They work
  inside the game's own shaders, and `shader.targets` chooses which (terrain, water, models, plants, sky, particles,
  shadows, menus and HUD).
- **Screen effects** (`shader.screen`): blur, sharpen, bloom, outlines, halftone, chromatic aberration, a curved CRT
  screen, scanlines and the CRT mask, film grain, vignette, heat haze, double vision, zoom blur, kaleidoscope,
  letterbox, mirror, upside down, and an old VHS tape.
- **Your own post shaders** (`shader.post`): a fragment shader of a mod over the picture, with uniforms set from Lua.
- **Live shaders** (`shader.setSource`): a game shader's GLSL replaced while the game runs; a shader that does not
  compile is refused with the compiler's message, and the game keeps the one it had.
- **Safer shader mods**: a shader file shipped in a mod that does not compile no longer ends the game; the game's own
  file is used and the log says why.

### Weather

- **Rain** that the wind slants, with splashes and the sound of rain; **thunderstorms** with lightning bolts, flashes
  and thunder that comes later the farther away the strike was (the `lightning` event, `weather.strike`); a **cloud
  cover** that darkens the day; **snow in Dinosaur Hunter** (the same snowfall as Ice Age's).
- **Presets that fade** (`weather.set`): map, clear, overcast, fog, rain, storm, snow and blizzard, over as many
  seconds as a mod wants, worked out from each map's own weather (a night hunt stays dark).
- The sounds are made by the game itself (no new files); mods can replace them with their own `rain.wav` and
  `thunder.wav`. The map's own weather comes back when the mod is switched off.

### Examples

- New: **Shader Lab** (every shader effect in one window: 20 presets, a VHS button with the camcorder's PLAY and date,
  every value as a slider, an editor for the game's shaders) and **Storm Chaser** (the hunt's weather changes by
  itself: a thunderstorm rolls in and clears, then fog, in Ice Age snow and a blizzard).

### Fixes

- The programs no longer contain the folder names of the computer they were built on.
- A mod zipped together with its folder (`pet_raptor.zip` holding `pet_raptor/`) now works from "Use a folder" too; the
  Mods screen shows in orange what keeps a mod from working (a `main.lua.txt` from a phone's browser, a missing
  script, a broken mod.json ...), and **Remove...** deletes a mod.
- A mod switched on with the Mods screen while the game runs gets its hunt-menu pictures (no blank or faint cells).
- A content pack map whose terrain name is longer than 11 characters is refused with a log line (Android stopped the
  app).

## 2.2.0 — the modding update

The Lua modding API now reaches nearly the whole game: every value of the creatures, weapons, the hunter and the world,
the game's own creature behaviour, its menus, and where and how animals live. Mods can add a new animal that looks,
behaves, appears in the hunt menu and lives in the world like one of the game's own. Both games play exactly as before; everything new is used only by mods. Mods ask for
it with `"api": 3` in mod.json.

### Game data: every value from Lua

- **Creatures**: besides position, health, size and speed, what the game computes about them (visible, swimming,
  tilt, speed, how stuck they are, bleeding, skidding), and every value the game keeps per creature through
  `c:fields()` / `c:get()` / `c:set()`, checked so a bad value cannot freeze the game.
- **Species**: weight, size, score, senses, health and size ranges, flags, animation speeds and sounds, for the next
  spawn or for the animals already alive (`world.species(id)`).
- **Weapons**: power, precision, pellets, loudness, rate, ammunition, magazine, zoom (`weapons.get`), and the
  hunter's weapon slots: ammunition, loaded rounds, cooldown, sway; take out, hide, reload, fire, or give a weapon in
  the middle of a hunt (`player.slot`).
- **The hunter**: speed, run speed, jump, gravity, eye height (a crouch the animals notice less), regeneration,
  drowning and poison-fog damage, maximum health; evacuate, relocate and resupply by script.
- **Equipment, weather and wind**: camouflage, cover scent, radar, tranquilizer and binoculars mid-hunt; fog, sky,
  sun and shadow colours, clouds, Ice Age's snow, a shorter view distance; the wind's direction and strength, which can
  be held still; the time of day of the next hunt.
- **The hunt and the profile**: credits, relocation and resupply rules and counts, score rules and bonuses, trophies,
  statistics.
- **Undone by itself**: when a mod is switched off or the scripts reload, every species, weapon, weather and rule it
  changed goes back to the game's value; `game.changes()` lists what is changed and by which mod.

### Creature behaviour and AI

- **Events around every creature and the hunter**: damage from any source (changeable, cancellable), every death,
  despawns, attacks, a creature starting or stopping to hunt or flee the hunter, binoculars and map, resupply,
  relocation and evacuation requests and arrivals, reloading.
- **Non-lethal attacks**: a creature's bite can take health (`creature_attack` with `e.damage`) instead of killing.
- **The game's own creature functions** from Lua: walk or run to a point with the game's path finding, turn, see,
  smell or hear the hunter with the species' senses, attack the hunter or another creature, bite, take a hit, die
  properly, wander, flee, jump, roar.
- **Brains**: `c.brain` replaces a creature's AI with another species' AI, a ready-made `"prey"`, `"predator"` or
  `"defender"`, or a Lua function; Ice Age's AI building blocks (`ai.*`) work for any creature in both games.
- **Per creature**: move, turn and animation speed, armour, tame, cannot kill the hunter, and a safe mood
  (`c.mood = "calm" | "alert" | "hunt" | "flee"`).

### Zones, populations, herds and packs

- **Zones**: circles, boxes, polygons or areas of the terrain, with events when the hunter or a creature enters or
  leaves; usable as spawn areas, territories and places to avoid.
- **Populations** (`populations.json` or Lua): which animals appear on which maps, at which time of day, how many and
  in which groups, where (zones, near or away from water, height, slope, away from the hunter's start), respawning and
  caps. Mods can also change or cancel the game's own placement (`spawn_planned`).
- **Herds and packs**: groups with a leader and a formation that move together, share alarms, flee together and
  regroup; packs surround their prey, take turns attacking, feed at the kill and return to their territory. They steer
  the game's own AIs, so every animal keeps its original animations and movement.

### Menus and content

- **Ice Age's hunt menu takes content packs**: new animals, weapons and maps get cells, cards, pictures, prices and
  trophies, as in Dinosaur Hunter.
- **Equipment as content**: change the price, score bonus and sight and smell effect of camouflage, cover scent,
  tranquilizer and radar, or add new items with their own buttons.
- **Menus in the game's style** (`menu.*`): buttons in the main menu, More, the hunt menu and the in-hunt menu; hide or
  move the game's buttons; whole pages with the game's backgrounds, fonts, sprites and lists; events for menu clicks.
  `draw.sprite` and the game's fonts in scripts.
- **One mod for both games**: `content/dinohunter/` and `content/iceage/` hold what differs between the games and are
  merged into the shared files by name.
- **For phones**: mods can add on-screen buttons for their keys (`touch.*`), for the Android app (below), which runs
  the same mods.

### Examples

- New: **Guard Pet** (a pet with a Lua brain that protects the hunter and attacks what he aims at), **Sandbox Panel**
  (edit creatures, weapons, the hunter and the weather live), **Living Herds** (herds and packs), **Hunting Lodge** (an
  Ice Age animal, equipment and a page in the game's style).
- Every other example uses the new API: the **Pet Raptor** walks and idles with the game's own movement (in Dinosaur
  Hunter it is now a Utahraptor, whose AI has idle animations); the **Boss Rex** has armour, an enraged phase and a
  darker sky; the **Perk Shop** sells perks with real effects in a page in the game's style; the **Dino Arena** and
  **Survival Waves** use zones, packs and results pages; the **Admin Menu** edits every creature, species, weapon and
  the weather; **Creature Labels** show moods; **Clean HUD** adds a menu cell.
- **Alpha T-Rex**, **Elephant Gun**, **Cheap Hunting** and **Raptor Fjords** are now content packs for both games, with
  an Alpha Sabertooth and the Wolf Fjords in Ice Age.
- A gallery with a screenshot of each example in the repository's `examples` folder.

### Fixes

- Creatures killed by a script (`c:kill()`, `c.health = 0`) now fire the `kill` event and count for trophies and
  statistics.
- Shots into a creature's deadly spot now fire the `hit` event, so mods can change or block them.
- Mods only: a creature killed before its first AI step no longer hangs the game; the hunter is no longer left behind
  when a script skips the AI of a creature in a fight or of one near an invisible hunter.
- Mods only: a content-pack weapon or animal whose model file is missing or incomplete no longer freezes the game at
  the start of a hunt; it uses its base weapon's or animal's file, and the log names the error.
- The results screen names a content pack's animal that killed the hunter (with the line of the animal it is based on).
- Script mods: what a `spawn` handler sets (armour, tame, speed ...) is kept for creatures spawned by scripts too; god
  mode, invisibility, a frozen world, creature fights, a possession and the follow camera are switched off when the
  scripts reload or a mod is switched off.
- The Mods screen no longer reports every script mod's `main.lua` as a file another mod replaces.

### Android: the first release

- **Carnivores (Modded) for Android**: Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age in one app, with the same
  game code and mod system as the PC builds. Each game has its own data, saves and settings.
- **One-tap setup**: when version 2.0.1 of either game is installed on the phone, the setup copies its data from
  there; otherwise it takes the 2.0.1 APK you choose (`.apk`, or an `.xapk` / `.apks` bundle). Each file is checked by
  its contents; one game is enough.
- **More → Switch to Ice Age / Switch to Dinosaur Hunter** restarts the app in the other game; a game that is not set
  up yet opens the setup first. Long-press the app icon to start either game directly, or add it to the home screen.
- **No store, no ads**: no in-app purchases, ads, video unlocks, "Pro" upgrade, accounts or cloud saves; credits come
  from hunting.
- **On the phone**: the games' own touch controls and phone layout (lefty mode, firing method), landscape, clear of the
  camera cutout. Back closes popups, opens the in-hunt menu and asks before quitting, as in the original. The app
  pauses and saves when it goes to the background or a call comes in. The games follow the phone's language (English,
  German, French, Spanish), or the one chosen for the app in the system settings.
- **The same mods as on the PC**: file mods, content packs and Lua script mods, one `mods` folder for both games.
  **Import mod (.zip)** in the Mods screen, **Open with** for a downloaded mod zip, or **Use a folder…** of your choice
  that is read again at every start and on **Reload scripts**.
- **Mods by touch**: the main menu's **MODS** screen has the installed mods, the **mod menu**, the **Lua console**
  (with the phone's keyboard) and **Reload scripts**; the in-hunt menu has a **MODS** cell while a script mod runs; a
  three-finger tap opens the mod menu anywhere. Everything a mod draws comes out at the same physical size as on a PC
  monitor, and `game.platform()` returns `"android"`.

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

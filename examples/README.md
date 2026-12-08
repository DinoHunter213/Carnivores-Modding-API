# Example mods

Twenty-four complete mods for Carnivores: Dinosaur Hunter HD and Carnivores: Ice Age, each showing a different part
of the modding API. Every one is tested in the game, and all but five run in both games: the Hunting Lodge is for Ice
Age, the Swiftclaw, Extra Dinos, Extra Guns and Nightfall are for Dinosaur Hunter.

**To try one:** copy its folder from [`mods/`](mods) into the game's `mods` folder (on Android: **MODS** → **Installed**
→ **Import mod**, with the folder zipped), switch it on in **MODS**, and start a hunt. Then open its files and change
them. The [documentation](https://dinohunter213.github.io/Carnivores-Modding-API/guides/examples.html) explains each example line by line.

On a phone, every key below also has an on-screen button (its name in brackets).

## Creatures and AI

### [Guard Pet](mods/guard_pet)

<img src="screenshots/guard_pet.jpg" alt="A Utahraptor guarding the hunter while a Velociraptor roars at him" width="640">

A pet with its own Lua brain. It follows you, roars and attacks when a predator notices you or starts hunting you, and
goes after whatever you aim at. Your shots don't hurt it.
**Keys:** K summons it (PET), G sends it at the creature under the crosshair (SIC). **Shows:** `c.brain`, `c:attack`,
the hunt events, `player.aim()`.

### [Pet Raptor](mods/pet_raptor)

<img src="screenshots/pet_raptor.jpg" alt="A tame Utahraptor standing beside the hunter" width="640">

The simple pet: it follows you, walking, running and idling with the game's own movement and animations.
**Keys:** K calls it, or brings it back (PET). **Shows:** a Lua brain with `c:walkTo`, `c:runTo`, `c:idle`, `c.tame`.

### [Boss Rex](mods/boss_rex)

<img src="screenshots/boss_rex.jpg" alt="The Boss Rex under a darkened sky, with its health bar" width="640">

A huge armoured T-Rex (a boss mammoth in Ice Age) with a health bar. Its bite hurts instead of killing, until it is
wounded and enraged: then it grows, speeds up, roars and calls helpers. The fog closes in while it lives.
**Keys:** B (BOSS). **Shows:** `c.armor`, the `damage` event, non-lethal bites (`creature_attack`), `c.moveSpeed`,
`c:roar`, `world.weather`.

### [Living Herds](mods/living_herds)

<img src="screenshots/living_herds.jpg" alt="An Ice Age wolf pack closing in on a deer" width="640">

Herds that graze near water and flee together, and packs with a territory that hunt as a group, surround their prey
and take turns attacking. Ice Age: mammoth herds in a wedge and a wolf pack. **Shows:** `populations.json`, herds and
packs (`group.*`), zones.

## World

### [Storm Chaser](mods/storm-chaser)

<img src="screenshots/storm-chaser.jpg" alt="Lightning striking behind the trees in a rainstorm" width="640">

The hunt's weather changes by itself: clouds gather, a thunderstorm with rain and lightning rolls in over a minute and
clears again, then fog (Ice Age: snow and a blizzard). **Keys:** F3 switches the weather (WEATHER), F4 calls lightning
ahead (STRIKE), F5 stops and restarts the changes (AUTO). **Shows:** `weather.set` with fades, `weather.strike`, the
`lightning` event (API 4).

### [Flashlight & Weather](mods/flashlight_weather)

<img src="screenshots/flashlight_weather.jpg" alt="A rainy night in a Dinosaur Hunter forest, lit by the flashlight" width="640">

Nightfall's flashlight in every hunt (F; a phone: the flashlight button), with its battery, and the hunt's weather
from the mod menu's Weather tab: presets that fade in, Nightfall's black rainy night among them, then the rain, the
clouds, the lightning, the snow, how far you see and how dark it is. **Shows:** `shader.post` uniforms every frame,
`shader.world` grading, `weather.set`, `ui.panel` sliders, `mod.save`, a touch button with an icon (API 5).


## Game modes

### [Nightfall](mods/nightfall)

<img src="screenshots/nightfall.jpg" alt="Manya Jungle at night in the rain: a radio beacon by the water, lit by the flashlight, and someone lying beside it" width="640">

A horror hunt on its own map: Manya Jungle at night, in a storm. Switch on four radio beacons before the pickup at
dawn, read the survey team's notes, and stay away from what answers your calls. Dinosaur Hunter only. **Keys:** F the
flashlight, C crouch and hide, E switch on a beacon or read a page (phone: the flashlight button in the binoculars'
place, USE when there is something to use). **Shows:** a whole mode built on the API: a map and a species with a glTF
model, a Lua brain that stalks the hunter, shader grades and a post shader, weather fades and lightning, the hunter's
view, its own HUD and scenes (API 4, more on API 5).

### [Dino Arena](mods/arena)

<img src="screenshots/arena.jpg" alt="Two teams of raptors fighting inside a shrinking ring" width="640">

Team fights between dinosaurs (Ice Age's animals in Ice Age): pens, a shrinking ring and hazards as zones, handicaps,
kill cam, bets, tournaments, statistics and a results page. **Keys:** F7 opens it (ARENA), F1 for its panel.
**Shows:** `c:attack`, `zone.*`, the `damage` and `death` events, `menu.page`.

### [Survival Waves](mods/survival_waves)

<img src="screenshots/survival_waves.jpg" alt="The Survival results page in the game's style" width="640">

Endless waves of packs that hunt you, with three lives and your best wave saved. **Shows:** `world.randomPoint`,
packs (`group.create`), `c.mood`, the `death` event, a results page.

## Tools and HUD

### [Sandbox Panel](mods/sandbox_panel)

<img src="screenshots/sandbox_panel.jpg" alt="The Sandbox window with creature, weapon and hunter settings" width="640">

One window to change the creature you aim at and its species, the weapon in hand, your speed, jump and gravity, and
the fog, sky and wind, live. Everything goes back when the mod is switched off. **Keys:** F6 (SANDBOX), or its tab in
F1. **Shows:** the game data API: `world.species`, `weapons`, `player.slot`, the hunter's overrides, `world.weather`.

### [Admin Menu](mods/admin_menu)

<img src="screenshots/admin_menu.jpg" alt="The Admin tab of the mod menu with a creature table and settings" width="640">

A mod-menu tab with seven pages: spawning and world switches, a live creature table with each animal's brain, mood,
tameness and armour, species, weapons, weather, the hunter, and a list of everything mods have changed.
**Keys:** F1. **Shows:** `ui.*`, the game data API, `ai.brains`, `game.changes()`.

### [Credits & Relocations](mods/credits_relocations)

<img src="screenshots/credits_relocations.jpg" alt="The Credits tab of the mod menu with the account, credit buttons and relocations" width="640">

Your credits at any amount, relocations without the 60-second wait, and extra relocations (or never run out), from a
mod-menu tab and its settings. Ice Age does not count relocations: there it removes the wait. **Keys:** F1.
**Shows:** `profile.credits`, `profile.relocations`, `hunt.rules.relocateDelay`, `mod.setting`, `ui.inputInt`.

### [Perk Shop](mods/perk_shop)

<img src="screenshots/perk_shop.jpg" alt="The Perk Shop page in the game's style" width="640">

Earn points by hunting and buy perks that change the game: faster running, higher jumps, faster healing, more health,
heavier rounds, more ammunition, a second life. **Keys:** P (PERKS), or PERKS in the main menu. **Shows:**
`menu.page`, `player.speed` and the other overrides, `weapons.get`, saved data.

### [Creature Labels](mods/creature_labels)

<img src="screenshots/creature_labels.jpg" alt="Names, health bars and moods over Ice Age animals" width="640">

Names, distances and health bars over nearby creatures, and whether each one is alert, hunting you or fleeing. The
starter example: short and easy to change. **Shows:** the `draw` event, `world.creatures`, `c:screen()`, `c.mood`.

### [Clean HUD](mods/clean_hud)

<img src="screenshots/clean_hud.jpg" alt="The in-hunt menu with a HIDE HUD cell" width="640">

Hides, moves and scales the game's own HUD, adds a HIDE HUD cell to the in-hunt menu and draws the ammunition in the
game's font. **Keys:** H (HUD), Esc. **Shows:** `hud.*`, `menu.button`, the `gui` event.

### [Shader Lab](mods/shader_lab)

<img src="screenshots/shader_lab.jpg" alt="A thermal view of the forest with the Shader Lab window open" width="640">

Every shader effect in one window: 20 presets (night vision, thermal, film noir, PS1, comic book, CRT arcade,
tiny planet ...), a VHS button with the camcorder text, every value as a slider, and an editor that changes the
game's GLSL while it runs. **Keys:** F8 (LAB). **Shows:** `shader.world`, `shader.screen`, `shader.targets`,
`shader.setSource`, a window with tabs, sliders, colour pickers and a text editor (API 4).

## Content packs

### [Alpha T-Rex](mods/alpha-trex)

<img src="screenshots/alpha-trex.jpg" alt="The Alpha T-Rex's card in the hunt menu" width="640">

A new species in each game: a bigger, tougher T-Rex in Dinosaur Hunter and an Alpha Sabertooth in Ice Age, with their
own names, cards, prices and menu cells. A small script gives them armour and a roar. **Shows:** per-game folders
(`content/dinohunter/`, `content/iceage/`), new species.

### [Raptor Fjords](mods/raptor-fjords)

<img src="screenshots/raptor-fjords.jpg" alt="A Parasaurolophus herd at the water on the Raptor Fjords map" width="640">

A new map for both games: the Raptor Fjords, and the Wolf Fjords in Ice Age, where packs have dens beside the water
and herds graze along the shores. **Shows:** new maps, `populations.json` with territories and respawning.

### [Elephant Gun](mods/elephant-gun)

<img src="screenshots/elephant-gun.jpg" alt="The Elephant Gun's card in Ice Age's hunt menu" width="640">

A new double rifle in the rifle's slot, for both games, using each game's own rifle model. **Shows:** new weapons,
shared and per-game files.

### [Cheap Hunting](mods/cheap-hunting)

<img src="screenshots/cheap-hunting.jpg" alt="The hunt menu with the Elephant Gun at half price" width="640">

Half prices, better trophies, more animals and ten species per hunt, with each game's own changes. **Shows:**
`rules.json`, prices and balance values.

### [Swiftclaw](mods/blender_dino)

<img src="screenshots/blender_dino.jpg" alt="Two Swiftclaws, a dinosaur made in Blender, in a Dinosaur Hunter forest" width="640">

A new hunt species made entirely in Blender: the Swiftclaw's model, skeleton, texture and eight animations are one
glTF file the game loads as it is, with its `.blend` source to open and change. Dinosaur Hunter: it hunts with the
Velociraptor's AI and has its own hunt-menu picture. **Shows:** glTF models from Blender, a content-pack species with
its own `file`, `icon` and `card` (API 4).

### [Extra Dinos](mods/extra_dinos)

<img src="screenshots/extra_dinos.jpg" alt="A Giganotosaurus, a Concavenator, a Diplodocus, a Baryonyx, a Therizinosaurus and three Compsognathus on open ground" width="640">

Six new dinosaurs to hunt in Dinosaur Hunter, made in Blender, each with its own sounds and its own behaviour in Lua:
a Compsognathus pack that shadows you and nips when you stand still, a territorial Therizinosaurus, Diplodocus herds
with a whip tail, a Giganotosaurus that stalks you by scent, a Baryonyx that lurks in the shallows and a Concavenator
that tracks your trail. **Shows:** glTF models, content-pack species, Lua brains (`c.brain`, `c:stockAI`,
`c:senses`) built on one shared brain module (API 4).

### [Extra Guns](mods/extra_guns)

<img src="screenshots/extra_guns.jpg" alt="The Harpoon Gun in the hunter's hands: he slides a new harpoon into the barrel, a Concavenator on the ridge ahead" width="640">

Four new weapons for Dinosaur Hunter, made in Blender with the hunter's hands: an Auto Shotgun, a Lever-Action
Rifle, a Harpoon Gun and a .577 Express Rifle, each with its own animations, sounds and stats, in the slot of one of
the game's weapons, so you can take all four on a hunt. **Shows:** glTF weapon models, content-pack weapons, no script
(API 4).

### [Hunting Lodge](mods/ice-age-lodge)

<img src="screenshots/ice-age-lodge.jpg" alt="The Hunting Lodge page listing Ice Age's animals" width="640">

Ice Age: a new animal (the Dire Wolf), a fur cloak for the equipment, and a LODGE page in the game's style listing
every animal with its picture, price and score. **Shows:** a content pack with equipment, `menu.page`, `menu.list`,
`draw.sprite`.

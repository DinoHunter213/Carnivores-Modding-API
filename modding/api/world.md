# world

*Creatures: spawn, find, kill; fights, god mode; the ground.*

Creature functions work during a hunt; outside one they return nothing (`world.spawn` returns nil) or do nothing.
Species are given by id (`"trex"`, `"mammoth"`) or by type number (see the species tables below: each game has its own
species, `game.id()` tells which game runs). Mod species from content packs have ids too. Spawning, fights, teams and
possession work with every species of both games except the flyers (no fights, no possession).

## Functions

### `world.spawn(species, x, z, yaw?)` &rarr; `Creature|nil`

*Hunt only.*

Adds a creature. Species the hunt did not load are loaded first (a short pause). Fires `spawn`.

| Parameter | Type | |
|---|---|---|
| `species` | `Species` | species id or type, e.g. "trex" |
| `x` | `number` |  |
| `z` | `number` | (it stands on the ground) |
| `yaw` *(optional)* | `number` | heading in degrees (default: facing the hunter) |

| Returns | |
|---|---|
| `Creature` \| `nil` | the new creature, nil when it could not be added (logged) |

```lua
local x, _, z = player.pos()
local rex = world.spawn("trex", x + 3000, z)
rex.scale = 2
```

### `world.spawnNear(species, distance?)` &rarr; `Creature|nil`

*Hunt only.*

Adds a creature in front of the hunter, facing him.

| Parameter | Type | |
|---|---|---|
| `species` | `Species` | species id or type |
| `distance` *(optional)* | `number` | units in front of the hunter (default 1500) |

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

```lua
world.spawnNear("velociraptor", 1200)
```

### `world.inFront(distance?)` &rarr; `number, number, number`

*Hunt only.*

The point on the ground in front of the hunter.

| Parameter | Type | |
|---|---|---|
| `distance` *(optional)* | `number` | default 1000 |

| Returns | |
|---|---|
| `number` | x |
| `number` | y (ground) |
| `number` | z |

### `world.creatures(filter?)` &rarr; `table`

Finds creatures: living ones by default; `dead = true` for bodies only, `all = true` for both. Distances are from x, z when given, else from the hunter.

| Parameter | Type | |
|---|---|---|
| `filter` *(optional)* | `Filter` | species id, or {species=, radius=, x=, z=, team=, dead=, all=} |

| Returns | |
|---|---|
| `table` | a list of Creature, nearest first |

```lua
for _, c in ipairs(world.creatures({radius = 5000})) do
  print(c.name, math.floor(c.distance))
end
```

### `world.nearest(filter?)` &rarr; `Creature|nil`

The nearest matching creature.

| Parameter | Type | |
|---|---|---|
| `filter` *(optional)* | `Filter` | as world.creatures |

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

```lua
local rex = world.nearest("trex")
```

### `world.count(filter?)` &rarr; `integer`

How many living (or matching) creatures there are.

| Parameter | Type | |
|---|---|---|
| `filter` *(optional)* | `Filter` | as world.creatures |

| Returns | |
|---|---|
| `integer` |  |

### `world.get(index)` &rarr; `Creature|nil`

The creature in a slot (see Creature.index).

| Parameter | Type | |
|---|---|---|
| `index` | `integer` | a character index |

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

### `world.byId(id)` &rarr; `Creature|nil`

Finds a creature again by its id.

| Parameter | Type | |
|---|---|---|
| `id` | `integer` | a Creature.id |

| Returns | |
|---|---|
| `Creature` \| `nil` | nil when it no longer exists |

### `world.killAll()`

Every living creature dies.

### `world.removeAll()`

Every living creature disappears (bodies stay).

### `world.clearBodies()`

Every dead body disappears.

### `world.fights(on?)` &rarr; `boolean`

Creature fights: predators hunt the nearest prey (or other predators), creatures with teams hunt every other team. Bites deal damage over time; `creature_damage` fires for each.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` | switch |

| Returns | |
|---|---|
| `boolean` | whether creatures fight |

### `world.clearTeams()`

Every creature's team back to 0.

### `world.god(on?)` &rarr; `boolean`

God mode: the hunter takes no damage and cannot die.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` | switch |

| Returns | |
|---|---|
| `boolean` |  |

### `world.invisible(on?)` &rarr; `boolean`

Creatures do not notice the hunter (no sight, smell or hearing).

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` | switch |

| Returns | |
|---|---|
| `boolean` |  |

### `world.frozen(on?)` &rarr; `boolean`

Every creature stands still; the hunter still moves.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` | switch |

| Returns | |
|---|---|
| `boolean` |  |

### `world.possessed()` &rarr; `Creature|nil`

The creature the player drives (c:possess).

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

### `world.unpossess()`

Back to the hunter.

### `world.ground(x, z)` &rarr; `number`

*Hunt only.*

Terrain height.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

| Returns | |
|---|---|
| `number` | the ground height there |

### `world.water(x, z)` &rarr; `number?`

*Hunt only.*

Water at a point.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

| Returns | |
|---|---|
| `number?` | the water surface height, nothing on dry land |

### `world.species()` &rarr; `table`

Every species of this game that can be spawned (content packs' too). Ice Age's list has its animals, Dinosaur Hunter's the dinosaurs (the species tables below).

| Returns | |
|---|---|
| `table` | a list of {id, type, name, predator, loaded} |

### `world.trace(x1, y1, z1, x2, y2, z2)` &rarr; `string?, number?, number?, number?, Creature?`

*Hunt only.*

What a straight line hits first (the game's own shot tracer): line of sight, explosions, lasers.

| Parameter | Type | |
|---|---|---|
| `x1` | `number` |  |
| `y1` | `number` |  |
| `z1` | `number` |  |
| `x2` | `number` |  |
| `y2` | `number` |  |
| `z2` | `number` |  |

| Returns | |
|---|---|
| `string?` | "terrain", "water", "object" or "creature"; nothing when the line is free |
| `number?` | x of the point hit |
| `number?` | y |
| `number?` | z |
| `Creature?` | the creature hit |

```lua
-- can the T-Rex see the hunter?
local ex, ey, ez = player.eye()
local kind = world.trace(rex.x, rex.y + rex.height * 0.8, rex.z, ex, ey, ez)
if not kind then print("in plain view") end
```

## Creature

A handle to one creature of the hunt. Handles compare equal (`==`) when they are the same creature and can be table keys. A handle goes stale (`c.valid == false`) when the creature is removed or a new hunt begins; using a stale handle raises an error.

### Fields

| Field | Type | Access | |
|---|---|---|---|
| `index` | `integer` | read | its slot in the game's character list (reused by later creatures; prefer `id`) |
| `id` | `integer` | read | a number unique to this creature while it exists: store it, find it again with world.byId |
| `valid` | `boolean` | read | false once it was removed or a new hunt began (every other field then raises an error) |
| `alive` | `boolean` | read | true while its health is above 0 |
| `type` | `integer` | read | the game's character type number |
| `species` | `string` | read | the species id, e.g. "trex" (see the species table) |
| `name` | `string` | read | the species' name in the game's language |
| `x` | `number` | read / write | position |
| `y` | `number` | read / write | height (its feet) |
| `z` | `number` | read / write | position |
| `yaw` | `number` | read / write | heading in degrees (same convention as player.yaw) |
| `health` | `number` | read / write | health in the game's units (a T-Rex has 1024); 0 kills it |
| `maxHealth` | `number` | read | its species' full health (or more, if it had more) |
| `scale` | `number` | read / write | size factor: 1 = its model's size; trophies and the game's stats use it |
| `height` | `number` | read | the height of its model at its scale |
| `anim` | `integer` | read / write | the animation playing (0 = the first one of its model); setting it blends to the new one |
| `animTime` | `number` | read / write | seconds into the current animation |
| `animLength` | `number` | read | length of the current animation in seconds |
| `animName` | `string` | read | name of the current animation in its model |
| `animCount` | `integer` | read | how many animations its model has |
| `distance` | `number` \| `nil` | read | distance to the hunter on the ground (nil outside a hunt) |
| `team` | `integer` | read / write | its team for world.fights (0 = none) |
| `target` | `Creature` \| `nil` | read | creature fights: the creature it hunts |
| `attacking` | `boolean` | read | creature fights: attacking right now |
| `fleeing` | `boolean` | read | creature fights: running away |
| `kills` | `integer` | read | creature fights: its kills |
| `damageDealt` | `number` | read | creature fights: damage it dealt |
| `damageTaken` | `number` | read | creature fights: damage it took |
| `state` | `integer` | read / write | its AI's state number (species-specific; 0 = calm in most) |
| `afraid` | `number` | read / write | its AI's fear timer in seconds (it flees while above 0) |
| `targetX` | `number` | read / write | where its AI walks to (x); the AI may change it |
| `targetZ` | `number` | read / write | where its AI walks to (z) |
| `ai` | `boolean` | read / write | false = the game's AI no longer runs for it: your script moves and animates it |
| `predator` | `boolean` | read | whether its species hunts |
| `possessed` | `boolean` | read | whether the player drives it (c:possess()) |
| `data` | `table` | read / write | a table for your own data about this creature; dropped with the creature |
| `tint` | `Color` \| `nil` | read / write | a colour laid over its model (team colours, glowing bosses); the alpha is the strength; nil = none |
| `speed` | `number` | read / write | its time factor: its AI and animations run this much faster (2) or slower (0.5); 0 freezes it |
| `sight` | `number` | read / write | how well it sees the hunter (1 = its species' normal, 2 = twice as far, 0.5 = half) |
| `smell` | `number` | read / write | how well it smells the hunter |
| `hearing` | `number` | read / write | how far it hears noises (0 = deaf) |

### Methods

### `c:kill()` &rarr; `boolean`

It dies (its death animation; it leaves a body).

| Returns | |
|---|---|
| `boolean` | false when it was not alive |

### `c:remove()` &rarr; `boolean`

It disappears (alive or a body).

| Returns | |
|---|---|
| `boolean` |  |

### `c:teleport(x, z, y?)`

Moves it; its AI's walk target moves along.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `y` *(optional)* | `number` | height (default: the ground) |

### `c:face(x, z)`

Turns it towards a point.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

### `c:move(distance, yaw?)`

Moves it on the ground along its heading: for creatures whose AI you switched off.

| Parameter | Type | |
|---|---|---|
| `distance` | `number` | units forward (negative = back) |
| `yaw` *(optional)* | `number` | direction (default: its heading) |

### `c:distanceTo(other, z?)` &rarr; `number`

Distance to another creature or a point.

| Parameter | Type | |
|---|---|---|
| `other` | `Creature` \| `number` | a creature, or x |
| `z` *(optional)* | `number` | z, when x was given |

| Returns | |
|---|---|
| `number` | distance on the ground |

### `c:animate(dt?)` &rarr; `boolean`

Plays its current animation on: for creatures whose AI is off (with the AI on, the AI does this).

| Parameter | Type | |
|---|---|---|
| `dt` *(optional)* | `number` | seconds (default: this frame's) |

| Returns | |
|---|---|
| `boolean` | true when the animation wrapped around |

### `c:anims()` &rarr; `table`

The names of its model's animations.

| Returns | |
|---|---|
| `table` | names; names[i + 1] is animation i |

### `c:findAnim(name)` &rarr; `integer|nil`

Finds an animation by name.

| Parameter | Type | |
|---|---|---|
| `name` | `string` | part of an animation name, e.g. "run" (case does not matter) |

| Returns | |
|---|---|
| `integer` \| `nil` | the animation index |

```lua
local run = c:findAnim("run")
if run then c.anim = run end
```

### `c:possess()` &rarr; `boolean`

The player drives it: W/S, A/D turn, Shift runs, click attacks, Space jumps. Ends with world.unpossess() or its death.

| Returns | |
|---|---|
| `boolean` | false when it cannot be possessed (dead, a flyer, not in a hunt) |

### `c:follow(distance?)`

The camera follows it (camera.follow).

| Parameter | Type | |
|---|---|---|
| `distance` *(optional)* | `number` | camera distance |

### `c:alert(seconds?)`

It notices danger (flees or attacks, as its species does).

| Parameter | Type | |
|---|---|---|
| `seconds` *(optional)* | `number` | how long it stays alarmed (default 20) |

### `c:sound(n, volume?)`

Plays one of its species' sounds where it stands.

| Parameter | Type | |
|---|---|---|
| `n` | `integer` | the sound number in its model (0 = first) |
| `volume` *(optional)* | `number` | 0-1 |

### `c:screen()` &rarr; `number?, number?`

Where its head is on the screen, for labels.

| Returns | |
|---|---|
| `number?` | screen x of the top of its head (nothing when behind the camera) |
| `number?` | screen y |

```lua
local sx, sy = c:screen()
if sx then draw.text(sx, sy - 20, c.name, "white", 18, "center") end
```

### `c:pos()` &rarr; `number, number, number`

Its position in one call.

| Returns | |
|---|---|
| `number` | x |
| `number` | y |
| `number` | z |

<a id="species"></a>

## Species ids

Each game has its own species (`game.id()` tells which game a mod runs in). **Hunts**: hunts other creatures when fights are on. **Animations**: the animation numbers its AI uses (for `c.anim`).

### Dinosaur Hunter (`game.id() == "dinohunter"`)

| id | type | Species | Hunts | Animations |
|---|---|---|---|---|
| `moschops` | 7 | Moschops |  | walk 1, run 0, idle 3 4 |
| `gallimimus` | 8 | Gallimimus |  | walk 1, run 0, idle 4 5 |
| `dimorphodon` | 9 | Dimorphodon (flyer) |  | fly 1, 0 |
| `pteranodon` | 10 | Pteranodon (flyer) |  | fly 1, 0 |
| `dimetrodon` | 11 | Dimetrodon |  | walk 0, run 1, idle 2 3 |
| `brachiosaurus` | 12 | Brachiosaurus (cannot die) |  | walk 0, idle 1 2 3 |
| `parasaurolophus` | 16 | Parasaurolophus |  | walk 0, run 1, idle 2 3 |
| `ankylosaurus` | 17 | Ankylosaurus |  | walk 1, run 0, idle 2 3 |
| `stegosaurus` | 18 | Stegosaurus |  | walk 1, run 0, idle 3 4 |
| `allosaurus` | 19 | Allosaurus | yes | walk 1, run 0, attack 6, lunge 4 |
| `chasmosaurus` | 20 | Chasmosaurus |  | walk 1, run 0, idle 2 3 4 |
| `velociraptor` | 21 | Velociraptor | yes | walk 1, run 0, attack 6, lunge 4 |
| `spinosaurus` | 22 | Spinosaurus | yes | walk 1, run 0, idle 3 4, attack 7, lunge 5 |
| `ceratosaurus` | 23 | Ceratosaurus | yes | walk 0, run 1, idle 2 3 4, attack 7 |
| `trex` | 24 | Tyrannosaurus rex | yes | walk 1, run 0, idle 4 6, roar 2, attack 9 |
| `pachycephalosaurus` | 25 | Pachycephalosaurus |  | walk 0, run 1, idle 4 5 |
| `amargasaurus` | 26 | Amargasaurus |  | walk 1, run 0, idle 3 4 5 |
| `oviraptor` | 27 | Oviraptor | yes | walk 0, run 1, idle 2 3, attack 7, lunge 9 |
| `troodon` | 28 | Troodon | yes | walk 0, run 1, idle 2 3, attack 7, lunge 9 |
| `utahraptor` | 29 | Utahraptor | yes | walk 0, run 1, idle 2 3, attack 7, lunge 9 |
| `carnotaurus` | 30 | Carnotaurus | yes | walk 0, run 1, idle 2 3, attack 7, lunge 9 |
| `gigantoraptor` | 31 | Gigantoraptor | yes | walk 0, run 1, idle 2 3, attack 7, lunge 9 |
| `coelophysis` | 32 | Coelophysis | yes | walk 0, run 1, idle 2 3, attack 7, lunge 9 |
| `iguanodon` | 33 | Iguanodon |  | walk 0, run 1, idle 2 3, attack 7, lunge 9 |
| `dilophosaurus` | 35 | Dilophosaurus (unreleased in the original; its files ship with the game) | yes | walk 0, run 1, idle 2 3, attack 7, lunge 9 |

### Ice Age (`game.id() == "iceage"`)

| id | type | Species | Hunts | Animations |
|---|---|---|---|---|
| `pig` | 107 | Pig |  | walk 0, run 1, idle 2 3 4 |
| `archaeopteryx` | 108 | Archaeopteryx (flyer) |  | fly 1, 0 |
| `brontoteriy` | 116 | Brontoteriy |  | walk 0, run 1, idle 2 3 4, attack 7 |
| `wildboar` | 117 | Wild Boar |  | walk 0, run 1, idle 2 3 4, attack 7 |
| `wolf` | 118 | Wolf | yes | walk 0, run 1, idle 2 3 4, attack 8 |
| `rhinoceros` | 119 | Wooly Rhinoceros |  | walk 0, run 1, idle 2 3 4, attack 7 |
| `diatryma` | 120 | Diatryma | yes | walk 0, run 1, idle 2 3, attack 8, lunge 4 |
| `deer` | 121 | Megaloceros |  | walk 0, run 1, idle 2 3, attack 6 |
| `smilodon` | 122 | Smilodon | yes | walk 0, run 1, idle 2 3 4, attack 8 |
| `mammoth` | 123 | Mammoth |  | walk 0, run 1, idle 2 3, attack 6 |
| `bear` | 124 | Bear | yes | walk 0, run 1, idle 2 3 4, attack 7 |
| `indricothere` | 125 | Indricotherium |  | walk 0, run 1, idle 2 3 4 8 10, attack 7, lunge 11 |
| `hyaenodon` | 126 | Hyaenodon | yes | walk 0, run 1, idle 2 3, attack 6 |
| `bigfoot` | 127 | The Yeti | yes | walk 0, run 1, idle 3 2 4, attack 7 |
| `doedicurus` | 128 | Doedicurus |  | walk 0, run 1, idle 2 3 7 9, attack 10 |
| `andrewsarchus` | 129 | Andrewsarchus | yes | walk 0, run 1, idle 2 3 7 9, attack 6, lunge 10 |
| `titanis` | 130 | Titanis | yes | walk 0, run 1, idle 2 3 7 9, attack 6, lunge 10 |

---
[All of the API](../README.md#lua-api-reference)

# world

*Creatures: spawn, find, kill; fights, god mode; the ground.*

Creature functions work during a hunt; outside one they return nothing (`world.spawn` returns nil) or do nothing.
Species are given by id (`"trex"`, `"mammoth"`) or by type number (see the species tables below: each game has its own
species, `game.id()` tells which game runs). Mod species from content packs have ids too. Spawning, fights, teams and
possession work with every species of both games except the flyers (no fights, no possession).

The switches `world.fights`, `world.god`, `world.invisible` and `world.frozen`, a possession and `camera.follow` belong to
the scripts: when they unload or reload (F9, *Reload scripts*, a mod switched off in the Mods screen, quitting) they go
back to the game's own (all off, the camera on the hunter).

## Fields

| Field | Type | Access | |
|---|---|---|---|
| `world.weather` | `Weather` | read | The loaded map's weather (fields and methods on the Types page). |
| `world.wind` | `Wind` | read | The wind. |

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

### `world.species(id?)` &rarr; `table|SpeciesHandle`

Every species of this game that can be spawned (content packs' too). Ice Age's list has its animals, Dinosaur Hunter's the dinosaurs (the species tables below). Since API 3, `world.species(id)` returns the species itself, to read and change (SpeciesHandle).

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `Species` | since API 3: one species |

| Returns | |
|---|---|
| `table` \| `SpeciesHandle` | without id: a list of {id, type, name, predator, loaded}; with id: the species |

```lua
local rex = world.species("trex")
rex.mass = 12          -- heavier trophies
rex.health = 3000      -- the next ones spawned
rex:applyToLiving()    -- and the living ones
```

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

### `world.time()` &rarr; `string?`

*Hunt only.*

*Since API 3.*

The loaded map's time of day.

| Returns | |
|---|---|
| `string?` | "dawn", "day" or "night" |

### `world.nextTime(t?)` &rarr; `string?`

*Since API 3.*

The time of day of the hunts loaded from now on (switching it in a running hunt would need the sky, shadows and sounds loaded again). Kept until your mod unloads.

| Parameter | Type | |
|---|---|---|
| `t` *(optional)* | `string` | "dawn", "day", "night"; nil = the hunt menu's choice |

| Returns | |
|---|---|
| `string?` |  |

```lua
world.nextTime("night")   -- every hunt at night
```

### `world.randomPoint(opts?)` &rarr; `number?, number?`

*Hunt only.*

*Since API 3.*

A random point of the map (or of a zone) that meets the conditions: on land by default, never in water.

| Parameter | Type | |
|---|---|---|
| `opts` *(optional)* | `table` | conditions, all optional: `zone` (a Zone or its name), `water = true` (in water; default: on land), `nearWater` / `awayFromWater` (distances), `minHeight` / `maxHeight` (ground height), `maxSlope`, `minHunterDistance` / `maxHunterDistance`, `species` (a place that species can stand on, the game's own test) |

| Returns | |
|---|---|
| `number?` | x |
| `number?` | z (nothing when no point was found) |

```lua
local x, z = world.randomPoint({nearWater = 2000, minHunterDistance = 8000, species = "parasaurolophus"})
if x then world.spawn("parasaurolophus", x, z) end
```

### `world.slope(x, z)` &rarr; `number`

*Hunt only.*

*Since API 3.*

How steep the ground is at a point.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

| Returns | |
|---|---|
| `number` | ground rise per unit (0 flat, 1 = 45 degrees) |

### `world.nearWater(x, z, radius?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Whether there is water within radius of a point.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `radius` *(optional)* | `number` | default 1024 |

| Returns | |
|---|---|
| `boolean` |  |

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
| `health` | `number` | read / write | health in the game's units (a T-Rex has 1024); setting 0 kills it through the game's death path (the kill event, its death animation, a body) |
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
| `target` | `Creature` \| `nil` | read / write | the creature it hunts (world fights; or `c.target = other` / `c:attack(other)`: it goes after another creature with its own chase and attack, also while `world.fights` is off; nil stops it) |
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
| `visible` | `boolean` | read | drawn this frame (in view, near enough); the game recomputes it every frame |
| `swimming` | `boolean` | read | swimming in deep water (its AI's flag) |
| `pitch` | `number` | read | body pitch in degrees (the ground's slope; recomputed by its AI) |
| `roll` | `number` | read | body roll in degrees (recomputed by its AI) |
| `targetYaw` | `number` | read | the heading its AI turns to (degrees, the yaw convention) |
| `velocity` | `number` | read | forward speed in units per second (its AI eases it to its animation's speed) |
| `turnRate` | `number` | read | turn speed in degrees per second (eased by its AI) |
| `stuck` | `integer` | read | its blocked-path counter: above 12 it takes a detour |
| `cameraDistance` | `number` | read | distance to the camera, as the game measured it this frame |
| `blend` | `table` | read | the animation blend: {anim, time, t, active}: the animation it blends from, its time, the blend clock (above 0.25 s the blend ends) |
| `huntable` | `boolean` | read | its species gives a trophy |
| `dangerous` | `boolean` | read | its species is dangerous (a call scares the others) |
| `flyer` | `boolean` | read | its species flies (a credit per shot, no trophy) |
| `locked` | `boolean` | read | trophy room: this trophy is locked |
| `bleeding` | `number` | read / write | seconds of bleeding left (a wound adds 90; the blood trail) |
| `targetTime` | `number` | read / write | seconds on its walk target (above 30 its AI picks a new one) |
| `skid` | `table` | read / write | the skid after a hard turn at speed: {time (seconds), x, z} (raptors; Ice Age: Diatryma, Titanis) |
| `brain` | `string` \| `function` \| `nil` | read / write | what runs in place of its species' AI: a species id (that species' own AI, when the animations line up: `ai.compatible`), `"prey"`, `"predator"`, `"defender"` (Ice Age-style brains for any species) or `function(c, dt)` (your own, once per frame; the game still bleeds it, scales it by `c.speed`, runs its fights and `creature_after_ai`); nil = its own. Dead creatures always use their own death. See the behaviour guide |
| `tame` | `boolean` | read / write | it ignores the hunter: never notices, hunts, flees or attacks him (pets) |
| `mood` | `string` | read / write | `"calm"`, `"alert"` (it knows about the hunter), `"hunt"` (it chases him), `"flee"` (it runs from him) or `"dead"`. Setting it is the safe way to steer its AI: "calm" calms it, "alert" alarms it as a noise would (it reacts as its species does), "hunt" sends it at the hunter (a plant eater whose AI only flees flees), "flee" makes it run (predators and charging animals run for 12 s) |
| `alerted` | `boolean` | read | its AI knows about the hunter (alarm state or fear time) |
| `huntingPlayer` | `boolean` | read | it chases the hunter right now (its AI's way leads at him) |
| `chaser` | `Creature` \| `nil` | read | the nearest creature hunting it (fights, `c:attack`) |
| `fightMode` | `string` \| `nil` | read | this frame's fight plan: "attack", "charge", "flank", "flee", "watch"; nil = none |
| `jumping` | `boolean` | read | the leap of `c:jump` runs |
| `moveSpeed` | `number` | read / write | how far its AI moves it per frame (1 = the game's, 0 = on the spot, 2 = twice as far; 0-10) |
| `turnSpeed` | `number` | read / write | how fast its AI turns it (1 = the game's) |
| `animSpeed` | `number` | read / write | how fast its animations play under its AI (1 = the game's; the movement stays) |
| `armor` | `number` | read / write | the share of every damage it takes (1 = all, 0.5 = half, 0 = none), before the damage event |
| `canKillHunter` | `boolean` | read / write | false: its attacks on the hunter miss (no creature_attack event) |

### Methods

### `c:kill()` &rarr; `boolean`

It dies: the kill event (no killer), its death animation, a body. `c:die` names a killer or gives the trophy.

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

### `c:fields()` &rarr; `table`

*Since API 3.*

Every member of the creature's struct. The raw layer: every member of the game's struct by its friendly alias (`velocity`), or by the internal name `fields()` lists for members without one. `fields()` describes them (FieldInfo): name, alias, type, access (`r`, `rw`, or `rw!` = writable but the game recomputes or eases it), offset, min, max, recomputed (what overwrites it), note, games. Writes are checked: type, range and the field's own rule (an animation of its species, a time inside it ...); a bad value raises an error and changes nothing.

| Returns | |
|---|---|
| `table` | a list of FieldInfo |

```lua
for _, d in ipairs(c:fields()) do print(d.name, d.alias, d.access, c:get(d.name)) end
```

### `c:get(name)` &rarr; `any`

*Since API 3.*

Reads one member as the game stores it (radians, units per ms ...).

| Parameter | Type | |
|---|---|---|
| `name` | `string` | an alias ("velocity") or an internal name from fields() |

| Returns | |
|---|---|
| `any` | its raw value |

```lua
print(c:get("bleeding"))  -- ms of bleeding left
```

### `c:set(name, value)`

*Since API 3.*

Writes one member. Fields the game recomputes every frame are read-only (`r`); `rw!` ones take the value, but the game eases them back (an impulse). Health goes through `c.health` (the death path).

| Parameter | Type | |
|---|---|---|
| `name` | `string` | a member or its alias |
| `value` | `any` | checked: type, range, the field's rule |

```lua
c:set("noFind", 0)           -- aim at the target again now
c:set("velocity", 0.002)     -- a push forward
```

### `c:walkTo(x, z, opts?)` &rarr; `number, boolean`

*Hunt only.*

*Since API 3.*

One frame of walking toward a point the way the game's AIs walk: way finding around trees, rocks and water (LookForAWay; when the way stays blocked, by a cliff or a slope too steep, it turns aside for a moment before aiming at the point again, as the AIs do), turning, speeding up and slowing down, the terrain collision and tilt, its walk animation with its sound. Call it every frame (from a brain or a `frame` handler) for a creature whose AI you replaced.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `opts` *(optional)* | `table` | `arrive` (the radius it stops within, default 300), `speed` (units per second, default its species' walk), `water` (true: it may walk into water) |

| Returns | |
|---|---|
| `number` | distance left |
| `boolean` | arrived (it stands there, playing its idles) |

```lua
pet.brain = function(c, dt)
  local x, _, z = player.pos()
  c:walkTo(x, z, {arrive = 600})
end
```

### `c:runTo(x, z, opts?)` &rarr; `number, boolean`

*Hunt only.*

*Since API 3.*

As `c:walkTo`, running.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `opts` *(optional)* | `table` | as c:walkTo |

| Returns | |
|---|---|
| `number` | distance left |
| `boolean` | arrived |

### `c:idle()`

*Hunt only.*

*Since API 3.*

One frame standing: it slows down and plays its calm idles (another one now and then, with its sound); species without idles finish their step and hold it (`ai.setIdles` names some for them).

### `c:turnToward(x, z, degreesPerSecond?)` &rarr; `number`

*Since API 3.*

Turns it toward a point by at most this frame's share.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `degreesPerSecond` *(optional)* | `number` | default 180 |

| Returns | |
|---|---|
| `number` | degrees still to turn |

### `c:senses()` &rarr; `boolean, boolean, number, number`

*Since API 3.*

The game's own test (AI_CheckAfraid) for this creature now: the distance, where it looks, the wind, cover between them, camouflage and cover scent, its species' senses and `c.sight` / `c.smell`. It changes nothing.

| Returns | |
|---|---|
| `boolean` | it sees the hunter |
| `boolean` | it smells him |
| `number` | the sight measure (below 1 = noticed) |
| `number` | the smell measure |

### `c:sees()` &rarr; `boolean`

*Since API 3.*

Whether it sees the hunter now (c:senses).

| Returns | |
|---|---|
| `boolean` |  |

### `c:smells()` &rarr; `boolean`

*Since API 3.*

Whether it smells the hunter now (c:senses).

| Returns | |
|---|---|
| `boolean` |  |

### `c:hears(radius, x?, y?, z?)` &rarr; `boolean`

*Since API 3.*

Whether a noise reaches it (the game's test for shots, with `c.hearing`).

| Parameter | Type | |
|---|---|---|
| `radius` | `number` | how far the noise carries (a rifle shot: about 14600) |
| `x` *(optional)* | `number` | where the noise is (default: the hunter) |
| `y` *(optional)* | `number` |  |
| `z` *(optional)* | `number` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `c:attackHunter(force?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

The game's attack: when the hunter is within reach of its mouth it turns to him, plays its attack and kills him (AddDeadBody: `creature_attack` and `player_death` fire; god mode and `c.canKillHunter` apply).

| Parameter | Type | |
|---|---|---|
| `force` *(optional)* | `boolean` | true: from any distance |

| Returns | |
|---|---|
| `boolean` | true when it attacked (he was within reach) |

### `c:attack(other)` &rarr; `boolean`

*Since API 3.*

It goes after another creature with its own chase and attack (the fights' code), also while `world.fights` is off; the victim reacts as in fights (flees, fights back). It ends when either dies or is removed. The same as `c.target = other`; it works for creatures run by their AI or by a brain that calls `c:stockAI()`.

| Parameter | Type | |
|---|---|---|
| `other` | `Creature` \| `nil` | the victim; nil stops |

| Returns | |
|---|---|
| `boolean` | false when one of them cannot fight |

```lua
local rex = world.nearest("trex")
local raptor = world.nearest("velociraptor")
raptor:attack(rex)
```

### `c:bite(other, damage?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

A bite from a script, for creatures you drive: its attack animation now and the damage at once (creature_attack, creature_damage, damage, kill).

| Parameter | Type | |
|---|---|---|
| `other` | `Creature` | the victim |
| `damage` *(optional)* | `number` | default: a strong bite of its species |

| Returns | |
|---|---|
| `boolean` | true when the victim was within reach of its mouth |

### `c:hurt(amount, opts?)` &rarr; `number`

*Since API 3.*

It takes a hit as from a shot: the damage event, its health, the alarm (it flees or attacks as its species does) and a blood trail; at 0 it dies through the death path.

| Parameter | Type | |
|---|---|---|
| `amount` | `number` | damage in the game's health units |
| `opts` *(optional)* | `table` | `attacker` (a Creature), `byHunter` (the hunter's kill: trophy), `calm` (no alarm), `bleed` (default true: a blood trail) |

| Returns | |
|---|---|
| `number` | the damage it took (after c.armor and the damage event) |

```lua
c:hurt(3, {calm = true})
```

### `c:die(opts?)` &rarr; `boolean`

*Since API 3.*

It dies through the game's path: the kill event, its death animation, a body; the hunter's kill takes the trophy (the drop ship comes, `trophy` fires).

| Parameter | Type | |
|---|---|---|
| `opts` *(optional)* | `table` | `killer` (a Creature), `byHunter` (the hunter's kill: trophy, credits, statistics), `trophy` (the trophy whoever killed it) |

| Returns | |
|---|---|
| `boolean` | false when it was not alive |

```lua
boss:die({byHunter = true})
```

### `c:wander(radius?)` &rarr; `number?, number?`

*Hunt only.*

*Since API 3.*

Picks a new walk target the way its AI does (a good place within the radius: no steep slope, trees or water).

| Parameter | Type | |
|---|---|---|
| `radius` *(optional)* | `number` | default 8048 |

| Returns | |
|---|---|
| `number?` | x of its new walk target |
| `number?` | z |

### `c:fleeFrom(x, z, distance?)` &rarr; `number, number`

*Since API 3.*

Sets its walk target that far away from a point, as the AIs flee. With its own AI combine it with `c.mood = "flee"`; a brain then runs there with `c:runTo(c.targetX, c.targetZ)`.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `distance` *(optional)* | `number` | default 2048 |

| Returns | |
|---|---|
| `number` | x of its walk target |
| `number` | z |

### `c:nearby(radius, filter?)` &rarr; `table`

*Since API 3.*

The creatures near it.

| Parameter | Type | |
|---|---|---|
| `radius` | `number` |  |
| `filter` *(optional)* | `string` \| `table` | a species id, or {species =, predator = true / false, dead = true} |

| Returns | |
|---|---|
| `table` | the creatures around it (not itself), nearest first |

```lua
for _, o in ipairs(c:nearby(4000, {predator = true})) do print(o.name) end
```

### `c:jump()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Its jump / lunge animation with a leap forward (raptors, the Allosaurus, the Spinosaurus, Ice Age's Diatryma ...). Its AI, or c:walkTo / c:runTo, carry the leap on.

| Returns | |
|---|---|
| `boolean` | false when its species has no jump |

### `c:roar(face?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Its roar animation and sound (its AI pauses meanwhile); species without a roar call out with a sound of their own.

| Parameter | Type | |
|---|---|---|
| `face` *(optional)* | `Creature` | turn to this creature while roaring |

| Returns | |
|---|---|
| `boolean` | false when it has neither a roar nor a call sound |

### `c:stockAI(species?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

One frame of its species' own AI, from inside a brain: the game drives it when your brain has nothing better to do (its fights work then too).

| Parameter | Type | |
|---|---|---|
| `species` *(optional)* | `Species` | another species whose AI it runs (the animations must line up) |

| Returns | |
|---|---|
| `boolean` |  |

```lua
c.brain = function(c, dt)
  if c.target then return c:stockAI() end   -- its own chase and bite
  c:walkTo(homeX, homeZ)
end
```

### `c:threat()` &rarr; `table`

*Since API 3.*

What it means to the hunter now.

| Returns | |
|---|---|
| `table` | {predator, attacks, hunting, alerted, mood, distance, heading (1 = it faces the hunter), closing (units per second toward him), eta (seconds, while closing)} |

### `c:awareOfHunter()` &rarr; `string?`

*Since API 3.*

Whether it knows about the hunter, and what told it.

| Returns | |
|---|---|
| `string?` | "sight", "smell", "hearing", "shot", "hurt", "attack", "near", "script" or "unknown"; nothing while it is calm |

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

# player

*The hunter: position, view, health, items.*

Functions that read return nothing outside a hunt (`player.pos()` gives no values); functions that change the hunter
raise an error outside a hunt: check `game.inHunt()` first. **Yaw** is the game's heading in degrees: 0 looks along -z,
90 along +x, 180 along +z, 270 along -x (on the game's own map: east, south, west, north); creatures use the same yaw.

## Functions

### `player.exists()` &rarr; `boolean`

Whether the hunter exists.

| Returns | |
|---|---|
| `boolean` | true in a hunt |

### `player.pos()` &rarr; `number, number, number`

*Hunt only.*

The hunter's position.

| Returns | |
|---|---|
| `number` | x |
| `number` | y (the ground under him) |
| `number` | z |

```lua
local x, y, z = player.pos()
```

### `player.setPos(x, y, z)`

*Hunt only.*

Moves the hunter. `player.setPos(x, z)` puts him on the ground there.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `y` | `number` | height; with two arguments (x, z) he stands on the ground |
| `z` | `number` |  |

### `player.teleport(x, z)`

*Hunt only.*

Moves the hunter to x, z on the ground.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

### `player.yaw()` &rarr; `number`

*Hunt only.*

Where the hunter looks (the heading).

| Returns | |
|---|---|
| `number` | degrees 0-360 |

### `player.setYaw(yaw)`

*Hunt only.*

Turns the hunter.

| Parameter | Type | |
|---|---|---|
| `yaw` | `number` | degrees |

### `player.pitch()` &rarr; `number`

*Hunt only.*

How far up or down he looks.

| Returns | |
|---|---|
| `number` | degrees, + up / - down |

### `player.setPitch(pitch)`

*Hunt only.*

Tilts the view.

| Parameter | Type | |
|---|---|---|
| `pitch` | `number` | degrees (-89 to 89) |

### `player.forward()` &rarr; `number, number`

*Hunt only.*

The unit direction he looks along, on the ground.

| Returns | |
|---|---|
| `number` | dx |
| `number` | dz |

```lua
local dx, dz = player.forward()
local x, _, z = player.pos()
world.spawn("velociraptor", x + dx * 3000, z + dz * 3000)
```

### `player.health()` &rarr; `number`

*Hunt only.*

The hunter's health.

| Returns | |
|---|---|
| `number` | current health |

### `player.setHealth(health)`

*Hunt only.*

Sets his health (he dies only by the game's own causes).

| Parameter | Type | |
|---|---|---|
| `health` | `number` | above 0, at most player.maxHealth() |

### `player.maxHealth()` &rarr; `number`

The hunter's full health.

| Returns | |
|---|---|
| `number` |  |

### `player.alive()` &rarr; `boolean`

Whether the hunter is alive (false outside a hunt).

| Returns | |
|---|---|
| `boolean` |  |

### `player.weapon()` &rarr; `integer`

The current weapon.

| Returns | |
|---|---|
| `integer` | the weapon slot in hand, -1 = none |

### `player.ammo(slot?)` &rarr; `integer?, integer?`

A weapon's ammunition; nothing outside a hunt, without a weapon in hand, or for the photo camera.

| Parameter | Type | |
|---|---|---|
| `slot` *(optional)* | `integer` | a weapon slot (default: the one in hand) |

| Returns | |
|---|---|
| `integer?` | the ammunition left (what the HUD shows) |
| `integer?` | the rounds loaded |

```lua
local total, loaded = player.ammo()
if total then draw.text(20, 20, loaded .. " / " .. total) end
```

### `player.aim(distance?)` &rarr; `string?, number?, number?, number?, Creature?`

*Hunt only.*

What is under the crosshair: a ray from the hunter's eyes along his view.

| Parameter | Type | |
|---|---|---|
| `distance` *(optional)* | `number` | how far to look (default 20000) |

| Returns | |
|---|---|
| `string?` | "terrain", "water", "object" or "creature" (nothing when nothing is hit) |
| `number?` | x of the point hit |
| `number?` | y |
| `number?` | z |
| `Creature?` | the creature hit |

```lua
local kind, x, y, z, c = player.aim()
if c then draw.text(20, 60, "Target: " .. c.name, "white", 20) end
```

### `player.eye()` &rarr; `number, number, number`

*Hunt only.*

Where the hunter's eyes (the camera) are.

| Returns | |
|---|---|
| `number` | x |
| `number` | y |
| `number` | z |

### `player.credits()` &rarr; `integer`

The player's credits (the hunt menu's money).

| Returns | |
|---|---|
| `integer` |  |

### `player.addCredits(n)` &rarr; `integer`

Gives or takes credits (kept with the game's save): rewards, shops, bets.

| Parameter | Type | |
|---|---|---|
| `n` | `integer` | credits to give; negative takes (not below 0) |

| Returns | |
|---|---|
| `integer` | the new amount |

```lua
on("kill", function(e) if e.byHunter then player.addCredits(25) end end)
```

### `player.camouflage(on?)` &rarr; `boolean`

*Hunt only.*

The camouflage item: creatures see the hunter worse.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` | switch it on / off |

| Returns | |
|---|---|
| `boolean` | whether it is on |

### `player.scent(on?)` &rarr; `boolean`

*Hunt only.*

The cover-scent item: creatures smell the hunter worse.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` | switch it on / off |

| Returns | |
|---|---|
| `boolean` | whether it is on |

---
[All of the API](../README.md#lua-api-reference)

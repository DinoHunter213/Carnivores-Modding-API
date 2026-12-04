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

### `player.maxHealth(health?)` &rarr; `number`

The hunter's full health (128). Since API 3 a value sets it until your mod unloads: regeneration goes up to it and each hunt starts with it.

| Parameter | Type | |
|---|---|---|
| `health` *(optional)* | `number` | since API 3: his full health from now on (1-100000); nil = 128 again |

| Returns | |
|---|---|
| `number` | his full health |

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

### `player.slot(n?)` &rarr; `WeaponSlot|nil`

*Since API 3.*

A weapon slot of the hunter (`player.weapon()` stays the slot number).

| Parameter | Type | |
|---|---|---|
| `n` *(optional)* | `integer` | a slot 0-7 (default: the weapon in hand) |

| Returns | |
|---|---|
| `WeaponSlot` \| `nil` | nil without a weapon |

```lua
local s = player.slot()
if s then s.ammo = s.ammo + 10 end
```

### `player.weapons()` &rarr; `table`

*Since API 3.*

The slots he carries this hunt.

| Returns | |
|---|---|
| `table` | WeaponSlot list in the chooser's order |

### `player.setWeapon(n)`

*Hunt only.*

*Since API 3.*

Changes the weapon through the game's own change (the one in hand is put away first; `weapon_change` fires).

| Parameter | Type | |
|---|---|---|
| `n` | `integer` | a slot he carries |

### `player.velocity()` &rarr; `number, number, number`

*Hunt only.*

*Since API 3.*

How fast he moves (the game's own velocities).

| Returns | |
|---|---|
| `number` | forward (units/s) |
| `number` | sideways |
| `number` | vertical |

### `player.worldVelocity()` &rarr; `number, number, number`

*Hunt only.*

*Since API 6.*

His velocity in the world: what he really moved in his last step (walls and slopes count), and his vertical speed. The `move` event's vx, vz.

| Returns | |
|---|---|
| `number` | vx (units/s) |
| `number` | vy (vertical) |
| `number` | vz |

```lua
local x, _, z = player.worldVelocity()
print(math.sqrt(x * x + z * z))
```

### `player.swimming()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Swimming.

| Returns | |
|---|---|
| `boolean` |  |

### `player.underwater()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Under water (drowning, no call, weapon put away).

| Returns | |
|---|---|
| `boolean` |  |

### `player.inWater()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Standing in water.

| Returns | |
|---|---|
| `boolean` |  |

### `player.breath()` &rarr; `number`

*Hunt only.*

*Since API 3.*

How long he has been under water.

| Returns | |
|---|---|
| `number` | seconds |

### `player.scoped()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Looking through a scope.

| Returns | |
|---|---|
| `boolean` |  |

### `player.scanned()` &rarr; `Creature|nil`

*Hunt only.*

*Since API 3.*

The creature under the binocular or camera crosshair.

| Returns | |
|---|---|
| `Creature` \| `nil` |  |

### `player.killer()` &rarr; `string?, Creature?`

*Hunt only.*

*Since API 3.*

After his death: what killed him (nothing while he lives).

| Returns | |
|---|---|
| `string?` | the species id, "drowning" or "fog" |
| `Creature?` | the creature |

### `player.evacuating()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

The evacuation runs.

| Returns | |
|---|---|
| `boolean` |  |

### `player.relocating()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

A relocation runs.

| Returns | |
|---|---|
| `boolean` |  |

### `player.kick(amount)`

*Hunt only.*

*Since API 3.*

A recoil kick of the camera.

| Parameter | Type | |
|---|---|---|
| `amount` | `number` | camera units (a rifle shot: 64) |

### `player.jump(speed?)`

*Hunt only.*

*Since API 3.*

Launches him upwards (gravity takes him).

| Parameter | Type | |
|---|---|---|
| `speed` *(optional)* | `number` | upward speed (default: his standing jump, 800 x jumpPower) |

### `player.speed(k?)` &rarr; `number`

*Since API 3.*

A factor on his walking and swimming speed. Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0-20 (nil = 1) |

| Returns | |
|---|---|
| `number` |  |

### `player.runScale(k?)` &rarr; `number`

*Since API 3.*

A factor on the forward speed factor (balance PLAYER_FORWARD_SPEED_SCALE). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0-20 |

| Returns | |
|---|---|
| `number` |  |

### `player.jumpPower(k?)` &rarr; `number`

*Since API 3.*

A factor on his jumps (800 + forward speed x 800). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0-20 |

| Returns | |
|---|---|
| `number` |  |

### `player.gravity(g?)` &rarr; `number`

*Since API 3.*

Gravity (3000). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `g` *(optional)* | `number` | units/s² (0-100000) |

| Returns | |
|---|---|
| `number` |  |

### `player.eyeHeight(h?)` &rarr; `number`

*Since API 3.*

His standing eye height (256). 180 or lower is a crouch: creatures see him worse (the game's own rule), shots start lower. Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `h` *(optional)* | `number` | 16-2048 |

| Returns | |
|---|---|
| `number` |  |

### `player.headBob(k?)` &rarr; `number`

*Since API 6.*

A factor on the view's bob and roll as he walks or swims (1). The steps' sounds keep their rhythm. Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0-4 (0: a steady view) |

| Returns | |
|---|---|
| `number` |  |

### `player.aimTurn(k?)` &rarr; `number`

*Since API 6.*

How fast he turns with a weapon up, against the mouse (0.5: half; 1: as without a weapon). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0-2 |

| Returns | |
|---|---|
| `number` |  |

### `player.mouseSmoothing(frames?)` &rarr; `number`

*Since API 6.*

The mouse look averaged over this many frames (2). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `frames` *(optional)* | `integer` | 1-32 (1: raw) |

| Returns | |
|---|---|
| `number` |  |

### `player.regenRate(r?)` &rarr; `number`

*Since API 3.*

Regeneration (4/s). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `r` *(optional)* | `number` | health per second |

| Returns | |
|---|---|
| `number` |  |

### `player.drownRate(r?)` &rarr; `number`

*Since API 3.*

Health lost per second under water (12). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `r` *(optional)* | `number` |  |

| Returns | |
|---|---|
| `number` |  |

### `player.fogRate(r?)` &rarr; `number`

*Since API 3.*

Health lost per second in poisonous fog (64). Kept until your mod unloads (every hunt); nil puts the game's value back.

| Parameter | Type | |
|---|---|---|
| `r` *(optional)* | `number` |  |

| Returns | |
|---|---|
| `number` |  |

### `player.evacuate()` &rarr; `boolean, string?`

*Hunt only.*

*Since API 3.*

Starts the evacuation as the in-game menu's exit does (credits are paid at its end).

| Returns | |
|---|---|
| `boolean` | true when it started |
| `string?` | why not |

### `player.relocate(x, z)` &rarr; `boolean, string?`

*Hunt only.*

*Since API 3.*

Relocates him as the map's RELOCATE button: the cooldown, a relocation of the profile (Dinosaur Hunter), the fade. The target is kept inside the map.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

| Returns | |
|---|---|
| `boolean` | true when it started |
| `string?` | why not |

```lua
local ok, why = player.relocate(120000, -130000)
if not ok then game.message(why) end
```

### `player.resupply()` &rarr; `boolean, string?`

*Hunt only.*

*Since API 3.*

A resupply as the RESUPPLY button (one of hunt.resupplies; not in water unless hunt.rules.resupplyInWater).

| Returns | |
|---|---|
| `boolean` | true when the supply ship comes |
| `string?` | why not |

### `player.fields()` &rarr; `table`

*Since API 3.*

Every member of the hunter's struct (the raw layer).

| Returns | |
|---|---|
| `table` | FieldInfo list |

### `player.get(name)` &rarr; `any`

*Since API 3.*

One member (nothing outside a hunt).

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |

| Returns | |
|---|---|
| `any` |  |

```lua
print(player.get("breath"))
```

### `player.set(name, value)`

*Hunt only.*

*Since API 3.*

One member (health: above 0, at most maxHealth).

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |
| `value` | `any` |  |

---
[All of the API](../README.md#lua-api-reference)

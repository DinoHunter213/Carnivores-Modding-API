# content

*Species, weapons, maps, prices, rules and licences at run time; script AIs.*

The run-time side of [Content packs](../content.md): the same registry and the same fields. Kinds are
`"species"`, `"weapon"`, `"map"` (and `"rules"` for content.define). Equipment items (`content.equipment`) are the hunt menu's option buttons, also from content packs.

## Functions

### `content.species(id?)` &rarr; `table|nil`

Species of the registry. `price` is the licence price the menu shows: after the rules' `priceScale` (as `content.price`). `ai`: the id of the species whose AI drives it, a swimming AI (`"fish"` ...) or, in Dinosaur Hunter, an Ice Age animal's (`"wolf"` ...). Since API 7 the list holds the hunt choices too: `choice` = true for a hunt-menu entry that is no creature (a licence and a decoy call; nothing of it is placed: `world.species()` leaves them out).

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `Species` | one species (default: all) |

| Returns | |
|---|---|
| `table` \| `nil` | info, or a list of them: {id, type, name, ai, file, mod, builtin, scripted, hunt, hidden, price, unlocked, health, mass, size, radius, score, smell, hearing, sight, scaleMin, scaleRange, huntable, predator, flying, maps, spawnWeight, icon, iconColor, info} |

```lua
for _, s in ipairs(content.species()) do if s.hunt then print(s.id, s.price) end end
```

### `content.weapons(id?)` &rarr; `table|nil`

Weapons of the registry. `price` and `ammoPrice` are what the menu shows: after the rules' `priceScale` / `ammoScale`. Since 2.7.0 also the handling keys the weapon sets (fireModes, rateFromAnimation, autoReload, rack, animations, projectileSpeed, projectileDrop, projectileModel, retrieve, retrieveRadius, recoil, sway, swayGrowth, aimZoom, aimOnlyReady, canRun, muzzleFlash, muzzleFlashModel, crosshair, crosshairColor, mortalHits, tracker, trackerColor) and mapFiles: [Content packs](content.md), Weapons.

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `string` |  |

| Returns | |
|---|---|
| `table` \| `nil` | {id, type, slot, base, file, name, mod, builtin, hidden, price, ammoPrice, unlocked, power, precision, pellets, loudness, rate, ammo, magazine, aimFov, aimTime, icon, iconColor, info} |

### `content.maps(id?)` &rarr; `table|nil`

Maps of the registry. `price`: after the rules' `priceScale`.

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `string` |  |

| Returns | |
|---|---|
| `table` \| `nil` | {id, terrain, name, difficulty, mod, builtin, hidden, price, unlocked, times, residents, huntable, loadout, icon, iconColor, info}; loadout (since API 5): {weapons, equipment}, the map's fixed hunt (nil without one) |

### `content.currentMap()` &rarr; `string|nil`

The map of the hunt being played.

| Returns | |
|---|---|
| `string` \| `nil` |  |

### `content.weaponInSlot(slot)` &rarr; `string|nil`

The weapon the hunter has in a slot this hunt.

| Parameter | Type | |
|---|---|---|
| `slot` | `integer` |  |

| Returns | |
|---|---|
| `string` \| `nil` |  |

### `content.rules()` &rarr; `table`

The economy and hunt rules.

| Returns | |
|---|---|
| `table` | {scoreMultiplier, unlicensedScore, comboBonus, flyerCredits, speciesPriceScale, weaponPriceScale, mapPriceScale, ammoScale, maxSpecies} |

### `content.define(kind, fields)` &rarr; `string|nil`

Adds or changes an entry at run time (new ones appear in the hunt menu). A Dinosaur Hunter species may name an Ice Age animal's AI in `ai` (`"wolf"`, `"mammoth"`, `"bear"` ..., Ice Age's ids and aliases; a new one starts with Ice Age's values of the animal). A species entry with `choice = true` is a hunt choice (content.md "Hunt choices"): a new id only, with the menu's fields (name, info, price, icon, maps, calls, senses).

| Parameter | Type | |
|---|---|---|
| `kind` | `string` | "species", "weapon", "map", "equipment" or "rules" |
| `fields` | `table` | the fields of the content pack JSON |

| Returns | |
|---|---|
| `string` \| `nil` | the entry's id, or nil and an error |

```lua
content.define("species", {id = "night_raptor", copy = "velociraptor", name = "Night Raptor", health = 12, price = 300})
content.define("rules", {priceScale = 0.5})
```

### `content.price(kind, id)` &rarr; `integer`

A licence price as the menu shows it: after the rules' `priceScale`.

| Parameter | Type | |
|---|---|---|
| `kind` | `string` |  |
| `id` | `string` |  |

| Returns | |
|---|---|
| `integer` | -1 = unknown |

### `content.setPrice(kind, id, price)` &rarr; `boolean`

Sets a licence price: the entry's own price, before the rules' `priceScale` (as `price` in its JSON).

| Parameter | Type | |
|---|---|---|
| `kind` | `string` |  |
| `id` | `string` |  |
| `price` | `integer` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `content.ammoPrice(weapon)` &rarr; `integer`

A weapon's ammunition price, after the rules' `ammoScale`.

| Parameter | Type | |
|---|---|---|
| `weapon` | `string` |  |

| Returns | |
|---|---|
| `integer` |  |

### `content.setAmmoPrice(weapon, price)` &rarr; `boolean`

Sets it (before `ammoScale`).

| Parameter | Type | |
|---|---|---|
| `weapon` | `string` |  |
| `price` | `integer` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `content.balance(key)` &rarr; `number`

One of the game's balance values.

| Parameter | Type | |
|---|---|---|
| `key` | `string` | a balance value of the game, e.g. "RESUPPLIES_COST" |

| Returns | |
|---|---|
| `number` |  |

### `content.setBalance(key, value)` &rarr; `boolean`

Sets a balance value.

| Parameter | Type | |
|---|---|---|
| `key` | `string` |  |
| `value` | `number` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `content.unlocked(kind, id)` &rarr; `boolean`

Whether the player owns the licence.

| Parameter | Type | |
|---|---|---|
| `kind` | `string` |  |
| `id` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `content.unlock(kind, id, on?)`

Gives (or takes) a licence.

| Parameter | Type | |
|---|---|---|
| `kind` | `string` |  |
| `id` | `string` |  |
| `on` *(optional)* | `boolean` | default true |

### `content.drive(species, fn)`

Replaces the AI of every creature of a species with your function, every frame. Move and animate the creature there (`c:move`, `c.yaw`, `c.anim`, `c:animate(e.dt)`).

| Parameter | Type | |
|---|---|---|
| `species` | `Species` |  |
| `fn` | `function` \| `nil` | fn(e) with e.creature, e.dt; nil = the game's AI again |

```lua
content.drive("gallimimus", function(e)
  local c = e.creature
  c.yaw = c.yaw + 90 * e.dt   -- they run in circles
  c:move(600 * e.dt)
  c:animate(e.dt)
end)
```

### `content.reload()`

Reads every enabled mod's content packs again.

### `content.report()` &rarr; `string`

A report of the registry.

| Returns | |
|---|---|
| `string` | one line per entry and the mods that set it |

### `content.aiNames()` &rarr; `table`

The species whose AI a new species can use.

| Returns | |
|---|---|
| `table` | species ids |

### `content.equipment(id?)` &rarr; `table|nil`

*Since API 3.*

Equipment of the registry: the game's camouflage, cover_scent, tranquilizer and radar, and the mods' items. `on`: switched on in the hunt menu; `equipped`: on in the hunt being played.

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `string` | one item (default: all) |

| Returns | |
|---|---|
| `table` \| `nil` | {id, name, info, icon, mod, builtin, hidden, price, scoreBonus, sight, smell, radar, tranquilizer, default, order, on, equipped} |

```lua
for _, e in ipairs(content.equipment()) do print(e.id, e.on, e.price) end
```

### `content.equipped(id)` &rarr; `boolean`

*Since API 3.*

Whether the item is on in the hunt being played (false outside hunts and in observer mode): the place for effects of your own.

| Parameter | Type | |
|---|---|---|
| `id` | `string` | an equipment id |

| Returns | |
|---|---|
| `boolean` |  |

```lua
on("hunt_start", function()
  if content.equipped("night_goggles") then nightVision(true) end
end)
```

### `content.setEquipment(id, on)` &rarr; `boolean`

*Since API 3.*

Switches an item in the hunt menu (for the next hunt).

| Parameter | Type | |
|---|---|---|
| `id` | `string` |  |
| `on` | `boolean` |  |

| Returns | |
|---|---|
| `boolean` | true when it is so now |

---
[All of the API](../README.md#lua-api-reference)

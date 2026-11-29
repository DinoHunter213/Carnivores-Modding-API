# content

*Species, weapons, maps, prices, rules and licences at run time; script AIs.*

The run-time side of [Content packs](../content.md): the same registry and the same fields. Kinds are
`"species"`, `"weapon"`, `"map"` (and `"rules"` for content.define).

## Functions

### `content.species(id?)` &rarr; `table|nil`

Species of the registry.

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `Species` | one species (default: all) |

| Returns | |
|---|---|
| `table` \| `nil` | info, or a list of them: {id, type, name, ai, file, mod, builtin, scripted, hunt, hidden, price, unlocked, health, mass, size, radius, score, smell, hearing, sight, scaleMin, scaleRange, huntable, predator, flying, maps, spawnWeight} |

```lua
for _, s in ipairs(content.species()) do if s.hunt then print(s.id, s.price) end end
```

### `content.weapons(id?)` &rarr; `table|nil`

Weapons of the registry.

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `string` |  |

| Returns | |
|---|---|
| `table` \| `nil` | {id, type, slot, base, file, name, mod, builtin, hidden, price, ammoPrice, unlocked, power, precision, pellets, loudness, rate, ammo, magazine, aimFov, aimTime} |

### `content.maps(id?)` &rarr; `table|nil`

Maps of the registry.

| Parameter | Type | |
|---|---|---|
| `id` *(optional)* | `string` |  |

| Returns | |
|---|---|
| `table` \| `nil` | {id, terrain, name, difficulty, mod, builtin, hidden, price, unlocked, times, residents, huntable} |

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

Adds or changes an entry at run time (new ones appear in the hunt menu).

| Parameter | Type | |
|---|---|---|
| `kind` | `string` | "species", "weapon", "map" or "rules" |
| `fields` | `table` | the fields of the content pack JSON |

| Returns | |
|---|---|
| `string` \| `nil` | the entry's id, or nil and an error |

```lua
content.define("species", {id = "night_raptor", copy = "velociraptor", name = "Night Raptor", health = 12, price = 300})
content.define("rules", {priceScale = 0.5})
```

### `content.price(kind, id)` &rarr; `integer`

A licence price.

| Parameter | Type | |
|---|---|---|
| `kind` | `string` |  |
| `id` | `string` |  |

| Returns | |
|---|---|
| `integer` | -1 = unknown |

### `content.setPrice(kind, id, price)` &rarr; `boolean`

Sets a licence price.

| Parameter | Type | |
|---|---|---|
| `kind` | `string` |  |
| `id` | `string` |  |
| `price` | `integer` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `content.ammoPrice(weapon)` &rarr; `integer`

A weapon's ammunition price.

| Parameter | Type | |
|---|---|---|
| `weapon` | `string` |  |

| Returns | |
|---|---|
| `integer` |  |

### `content.setAmmoPrice(weapon, price)` &rarr; `boolean`

Sets it.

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

---
[All of the API](../README.md#lua-api-reference)

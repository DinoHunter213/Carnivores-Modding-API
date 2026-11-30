# zone

*Named parts of the map: circles, boxes, polygons, terrain regions; enter / leave events (since API 3).*

A **zone** is a named part of the map: a circle, a box, a polygon or the whole map, cut down by conditions (land or
water, near water, ground height, slope, a height range). The hunter and, when asked, creatures fire `zone_enter` /
`zone_leave` as they cross its edge. Zones also serve [populations](population.html) (where creatures live) and
[groups](group.html) (territories, zones they avoid).

Zones made by a script are its own: they go when the scripts are reloaded (make them in `main.lua`; they stay from hunt
to hunt). A mod's `zones.json` / `populations.json` makes them too (read again for every hunt). The guide:
[Zones, populations, herds and packs](../world.md).

## Functions

### `zone.create(def)` &rarr; `Zone`

*Since API 3.*

Makes a zone (or replaces the zone of that name).

| Parameter | Type | |
|---|---|---|
| `def` | `table` | the zone: `name`, a shape (`circle = {x, z, radius}`, `box = {x1, z1, x2, z2}`, `polygon = {{x, z}, ...}`, or none: the whole map), conditions (`water = true` / `land = true`, `nearWater`, `awayFromWater`, `minHeight` / `maxHeight` of the ground, `maxSlope`, `minY` / `maxY` of what is tested), `areas` / `maps` (only on these maps), tracking (`hunter = false`, `creatures = true` or `{species = {...}, team = n, group = id, predator = bool}`) |

| Returns | |
|---|---|
| `Zone` |  |

```lua
-- the lake shore of one map: land within 2 km of water, inside a box
zone.create{name = "shore", box = {x1 = 60000, z1 = -90000, x2 = 90000, z2 = -60000},
            nearWater = 2000, land = true, areas = {2}}
```

### `zone.circle(name, x, z, radius, opts?)` &rarr; `Zone`

*Since API 3.*

A circle zone. Also `zone.circle{name =, x =, z =, radius =, ...}`.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |
| `x` | `number` |  |
| `z` | `number` |  |
| `radius` | `number` |  |
| `opts` *(optional)* | `table` | more of the definition (conditions, tracking) |

| Returns | |
|---|---|
| `Zone` |  |

```lua
local x, _, z = player.pos()
local camp = zone.circle("camp", x, z, 3000, {creatures = {predator = true}})
```

### `zone.box(name, x1, z1, x2, z2, opts?)` &rarr; `Zone`

*Since API 3.*

A box zone (corners in any order).

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |
| `x1` | `number` |  |
| `z1` | `number` |  |
| `x2` | `number` |  |
| `z2` | `number` |  |
| `opts` *(optional)* | `table` | more of the definition |

| Returns | |
|---|---|
| `Zone` |  |

### `zone.polygon(name, points, opts?)` &rarr; `Zone`

*Since API 3.*

A polygon zone.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |
| `points` | `table` | {{x, z}, {x, z}, ...}: at least 3 corners |
| `opts` *(optional)* | `table` | more of the definition |

| Returns | |
|---|---|
| `Zone` |  |

### `zone.terrain(name, opts)` &rarr; `Zone`

*Since API 3.*

A terrain region: the whole map where the conditions hold.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |
| `opts` | `table` | its conditions (`water`, `nearWater`, `minHeight` ...) |

| Returns | |
|---|---|
| `Zone` |  |

```lua
zone.terrain("lakes", {water = true})
zone.terrain("highlands", {minHeight = 9000, maxSlope = 0.6})
```

### `zone.get(name)` &rarr; `Zone|nil`

*Since API 3.*

A zone by name.

| Parameter | Type | |
|---|---|---|
| `name` | `string` \| `Zone` |  |

| Returns | |
|---|---|
| `Zone` \| `nil` |  |

### `zone.list()` &rarr; `table`

*Since API 3.*

Every zone (of every mod, also the ones of other maps).

| Returns | |
|---|---|
| `table` | a list of Zone |

### `zone.remove(zone)` &rarr; `boolean`

*Since API 3.*

Removes a zone.

| Parameter | Type | |
|---|---|---|
| `zone` | `string` \| `Zone` |  |

| Returns | |
|---|---|
| `boolean` | false when there was no such zone |

### `zone.at(x, z)` &rarr; `table`

*Since API 3.*

The zones of this map that contain a point.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

| Returns | |
|---|---|
| `table` | a list of Zone |

## Zone

A handle to one zone (`zone.circle`, `zone.get` ...). Handles compare equal when they are the same zone.

### Fields

| Field | Type | Access | |
|---|---|---|---|
| `name` | `string` | read | its name (unique: a zone made with a name that exists replaces that one) |
| `kind` | `string` | read | "circle", "box", "polygon" or "map" (a terrain region) |
| `valid` | `boolean` | read | false once it was removed (or the scripts were reloaded) |
| `id` | `integer` | read | a number for it |
| `hunterInside` | `boolean` | read | the hunter is in it right now |
| `active` | `boolean` | read | it exists on this hunt's map (`areas` / `maps`) |
| `mod` | `string` | read | the mod that made it |
| `x` | `number?` | read / write | circle: its middle (writable) |
| `z` | `number?` | read / write | circle: its middle (writable) |
| `radius` | `number?` | read / write | circle: its radius (writable: a ring that shrinks, a camp that moves; who is inside is kept, and the next frame fires zone_enter / zone_leave for what the new circle takes in or leaves out) |

### Methods

### `z:contains(x, z, y?)` &rarr; `boolean`

*Since API 3.*

Whether a point is in the zone: its shape and all its conditions.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |
| `y` *(optional)* | `number` | a height for the height range (default: the ground) |

| Returns | |
|---|---|
| `boolean` |  |

### `z:creatures(filter?)` &rarr; `table`

*Hunt only.*

*Since API 3.*

The creatures in the zone (living ones by default).

| Parameter | Type | |
|---|---|---|
| `filter` *(optional)* | `string` \| `table` | a species, or `{species =, team =, dead =, all =}` |

| Returns | |
|---|---|
| `table` | a list of Creature |

### `z:count(filter?)` &rarr; `integer`

*Hunt only.*

*Since API 3.*

How many creatures are in the zone.

| Parameter | Type | |
|---|---|---|
| `filter` *(optional)* | `string` \| `table` | as z:creatures |

| Returns | |
|---|---|
| `integer` |  |

### `z:randomPoint(opts?)` &rarr; `number?, number?`

*Hunt only.*

*Since API 3.*

A random point of the zone that meets its conditions and these.

| Parameter | Type | |
|---|---|---|
| `opts` *(optional)* | `table` | conditions as world.randomPoint (on land by default) |

| Returns | |
|---|---|
| `number?` | x |
| `number?` | z |

### `z:center()` &rarr; `number, number`

*Since API 3.*

Its middle.

| Returns | |
|---|---|
| `number` | x |
| `number` | z |

### `z:bounds()` &rarr; `number, number, number, number`

*Since API 3.*

The box around it.

| Returns | |
|---|---|
| `number` | x1 |
| `number` | z1 |
| `number` | x2 |
| `number` | z2 |

### `z:set(fields)`

*Since API 3.*

Moves or resizes a circle zone in one call (as writing `z.x`, `z.z`, `z.radius`).

| Parameter | Type | |
|---|---|---|
| `fields` | `table` | `{x =, z =, radius =}`, any of them |

```lua
-- the arena's ring shrinks by 10 % every 20 seconds
timer.every(20, function() ring:set{radius = ring.radius * 0.9} end)
```

### `z:remove()` &rarr; `boolean`

*Since API 3.*

Removes the zone (as `zone.remove(z)`).

| Returns | |
|---|---|
| `boolean` | false when it was removed already |

---
[All of the API](../README.md#lua-api-reference)

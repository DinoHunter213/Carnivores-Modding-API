# group

*Herds and packs: groups that follow a leader, share alerts, flee and hunt together (since API 3).*

A **group** is a set of creatures with a leader. The others keep a formation (or a loose distance) around it and move
with it; when one member notices danger the whole group reacts; a **herd** flees together, a **pack** hunts together:
it spreads around its target, then attacks in turns while the others circle. A group can have a territory (a home
zone it returns to) and zones it avoids, and it regroups when it was split.

Groups steer the game's own AIs through their walk targets and alert state, so the creatures keep their own animations
and movement; script-driven members (`c.ai = false`) get the same targets (`c.targetX` / `c.targetZ`, `c.state`, or
`g:slot(c)`) and are moved by the group when it has `drive = true`. A script's groups end with a new hunt and with a
reload; [populations](population.html) make groups for every hunt. The guide: [Zones, populations, herds and
packs](../world.md).

## Functions

### `group.create(def)` &rarr; `Group`

*Hunt only.*

*Since API 3.*

Makes a group of creatures.

| Parameter | Type | |
|---|---|---|
| `def` | `table` | `kind` ("herd", "pack" or "group"), `members` = {creatures}, `leader` = a creature (default: the first member), `name`, and any options (see the guide): `formation`, `spacing`, `spread`, `sharedAlert`, `flee` ("together", "own", false), `hunt`, `huntHunter`, `prey` = {species}, `huntRange`, `surround`, `attackers`, `turnTime`, `ring`, `territory` (a Zone or its name), `leash`, `avoid` = {zones}, `regroup`, `wary`, `drive`, `feedTime`, `huntCooldown` |

| Returns | |
|---|---|
| `Group` |  |

```lua
local herd = {}
for i = 1, 5 do herd[i] = world.spawn("parasaurolophus", x + i * 400, z) end
local g = group.create{kind = "herd", members = herd, formation = "loose", wary = 2500}
```

### `group.of(c)` &rarr; `Group|nil`

*Since API 3.*

The group a creature belongs to.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `Group` \| `nil` |  |

### `group.get(id)` &rarr; `Group|nil`

*Since API 3.*

A group by id or name.

| Parameter | Type | |
|---|---|---|
| `id` | `integer` \| `string` | an id or a name |

| Returns | |
|---|---|
| `Group` \| `nil` |  |

### `group.list()` &rarr; `table`

*Since API 3.*

Every group.

| Returns | |
|---|---|
| `table` | a list of Group |

## Group

A handle to one group (`group.create`, `group.of` ...). Handles compare equal when they are the same group.

### Fields

| Field | Type | Access | |
|---|---|---|---|
| `id` | `integer` | read | a number for it |
| `valid` | `boolean` | read | false once it was disbanded (also: a new hunt, a reload for a script's group) |
| `kind` | `string` | read | "herd", "pack" or "group" |
| `name` | `string` | read / write | a name (default: kind and id) |
| `state` | `string` | read | "calm", "alert", "flee", "hunt", "feed" (a pack at its kill), "regroup" or "home" (walking back to its territory) |
| `formation` | `string` | read / write | "loose", "line", "column", "wedge", "circle" or "free" |
| `size` | `integer` | read | how many members |
| `leader` | `Creature` \| `nil` | read / write | the member the others follow; set it to another creature (it joins first) |
| `members` | `table` | read | a list of its creatures, the leader first |
| `target` | `Creature` \| `string` \| `nil` | read | what a pack hunts: a creature, "hunter", or nil |
| `territory` | `string` \| `nil` | read / write | its home zone's name; set a Zone, a name or nil |
| `rule` | `string` \| `nil` | read | the population that placed it (nil: a script made it) |

### Methods

### `g:add(c)` &rarr; `boolean`

*Since API 3.*

Adds a creature (it leaves its old group).

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `g:remove(c)` &rarr; `boolean`

*Since API 3.*

Takes a creature out of the group.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `g:has(c)` &rarr; `boolean`

*Since API 3.*

Whether a creature is a member.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `g:set(opts)`

*Since API 3.*

Changes behaviour options.

| Parameter | Type | |
|---|---|---|
| `opts` | `table` | options, as group.create's |

```lua
g:set{formation = "wedge", wary = 3000}
```

### `g:alert(threat?)`

*Hunt only.*

*Since API 3.*

As if a member noticed the threat: the group reacts (a herd flees, a pack hunts the hunter).

| Parameter | Type | |
|---|---|---|
| `threat` *(optional)* | `Creature` \| `string` | a creature, or "hunter" / nil for the hunter |

### `g:flee(from?)`

*Hunt only.*

*Since API 3.*

The group flees together.

| Parameter | Type | |
|---|---|---|
| `from` *(optional)* | `Creature` \| `string` | a creature, or "hunter" / nil |

### `g:hunt(target?)`

*Hunt only.*

*Since API 3.*

The group hunts: it spreads around the target, then attacks in turns while the others circle.

| Parameter | Type | |
|---|---|---|
| `target` *(optional)* | `Creature` \| `string` | a creature, or "hunter" / nil |

### `g:calm()`

*Since API 3.*

Ends a flight or a hunt; the members calm down.

### `g:moveTo(x, z)`

*Since API 3.*

The leader walks there (the others follow), then roams again.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `z` | `number` |  |

### `g:center()` &rarr; `number, number`

*Since API 3.*

The middle of its members.

| Returns | |
|---|---|
| `number` | x |
| `number` | z |

### `g:slot(c)` &rarr; `number?, number?`

*Since API 3.*

Where that member should be now (its place in the formation): for script-driven members.

| Parameter | Type | |
|---|---|---|
| `c` | `Creature` | a member |

| Returns | |
|---|---|
| `number?` | x |
| `number?` | z |

### `g:disband()`

*Since API 3.*

Ends the group (the creatures stay).

---
[All of the API](../README.md#lua-api-reference)

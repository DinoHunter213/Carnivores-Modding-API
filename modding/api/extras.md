# math, string, table extras

*Helpers added to Lua's own libraries.*

## Functions

### `math.clamp(v, lo, hi)` &rarr; `number`

v limited to lo..hi.

| Parameter | Type | |
|---|---|---|
| `v` | `number` |  |
| `lo` | `number` |  |
| `hi` | `number` |  |

| Returns | |
|---|---|
| `number` |  |

### `math.lerp(a, b, t)` &rarr; `number`

Linear blend from a to b.

| Parameter | Type | |
|---|---|---|
| `a` | `number` |  |
| `b` | `number` |  |
| `t` | `number` | 0-1 |

| Returns | |
|---|---|
| `number` |  |

### `math.round(v, step?)` &rarr; `number`

Rounds to the nearest step.

| Parameter | Type | |
|---|---|---|
| `v` | `number` |  |
| `step` *(optional)* | `number` | default 1 |

| Returns | |
|---|---|
| `number` |  |

### `math.sign(v)` &rarr; `integer`

The sign.

| Parameter | Type | |
|---|---|---|
| `v` | `number` |  |

| Returns | |
|---|---|
| `integer` | -1, 0 or 1 |

### `math.dist(x1, z1, x2, z2)` &rarr; `number`

Distance on the ground.

| Parameter | Type | |
|---|---|---|
| `x1` | `number` |  |
| `z1` | `number` |  |
| `x2` | `number` |  |
| `z2` | `number` |  |

| Returns | |
|---|---|
| `number` |  |

### `math.dist3(x1, y1, z1, x2, y2, z2)` &rarr; `number`

Distance in 3D.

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
| `number` |  |

### `math.yaw(x1, z1, x2, z2)` &rarr; `number`

The yaw that looks from point 1 to point 2.

| Parameter | Type | |
|---|---|---|
| `x1` | `number` |  |
| `z1` | `number` |  |
| `x2` | `number` |  |
| `z2` | `number` |  |

| Returns | |
|---|---|
| `number` | degrees |

```lua
local x, _, z = player.pos()
c.yaw = math.yaw(c.x, c.z, x, z)  -- face the hunter
```

### `math.forward(yaw)` &rarr; `number, number`

The direction of a yaw.

| Parameter | Type | |
|---|---|---|
| `yaw` | `number` | degrees |

| Returns | |
|---|---|
| `number` | dx |
| `number` | dz |

### `math.angleDiff(a, b)` &rarr; `number`

The shortest turn from yaw a to yaw b.

| Parameter | Type | |
|---|---|---|
| `a` | `number` |  |
| `b` | `number` |  |

| Returns | |
|---|---|
| `number` | -180..180 |

### `string.split(s, sep?, plain?)` &rarr; `table`

Splits a string.

| Parameter | Type | |
|---|---|---|
| `s` | `string` |  |
| `sep` *(optional)* | `string` | default "," |
| `plain` *(optional)* | `boolean` | false = sep is a Lua pattern |

| Returns | |
|---|---|
| `table` | the parts |

```lua
local parts = ("a,b,c"):split(",")  -- {"a", "b", "c"}
```

### `string.trim(s)` &rarr; `string`

Without spaces at both ends.

| Parameter | Type | |
|---|---|---|
| `s` | `string` |  |

| Returns | |
|---|---|
| `string` |  |

### `string.startsWith(s, prefix)` &rarr; `boolean`



| Parameter | Type | |
|---|---|---|
| `s` | `string` |  |
| `prefix` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `string.endsWith(s, suffix)` &rarr; `boolean`



| Parameter | Type | |
|---|---|---|
| `s` | `string` |  |
| `suffix` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `table.copy(t)` &rarr; `table`

A shallow copy.

| Parameter | Type | |
|---|---|---|
| `t` | `table` |  |

| Returns | |
|---|---|
| `table` |  |

### `table.deepcopy(t)` &rarr; `table`

A full copy (nested tables too).

| Parameter | Type | |
|---|---|---|
| `t` | `table` |  |

| Returns | |
|---|---|
| `table` |  |

### `table.keys(t)` &rarr; `table`

The keys as a list.

| Parameter | Type | |
|---|---|---|
| `t` | `table` |  |

| Returns | |
|---|---|
| `table` |  |

### `table.values(t)` &rarr; `table`

The values as a list.

| Parameter | Type | |
|---|---|---|
| `t` | `table` |  |

| Returns | |
|---|---|
| `table` |  |

### `table.count(t)` &rarr; `integer`

Number of entries (any keys).

| Parameter | Type | |
|---|---|---|
| `t` | `table` |  |

| Returns | |
|---|---|
| `integer` |  |

### `table.find(t, value)` &rarr; `any`



| Parameter | Type | |
|---|---|---|
| `t` | `table` |  |
| `value` | `any` |  |

| Returns | |
|---|---|
| `any` | its key, nil when absent |

### `table.contains(t, value)` &rarr; `boolean`



| Parameter | Type | |
|---|---|---|
| `t` | `table` |  |
| `value` | `any` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `table.map(t, fn)` &rarr; `table`



| Parameter | Type | |
|---|---|---|
| `t` | `table` | a list |
| `fn` | `function` | fn(value, index) -> new value |

| Returns | |
|---|---|
| `table` |  |

### `table.filter(t, fn)` &rarr; `table`



| Parameter | Type | |
|---|---|---|
| `t` | `table` | a list |
| `fn` | `function` | fn(value, index) -> keep? |

| Returns | |
|---|---|
| `table` |  |

### `table.shuffle(t)` &rarr; `table`



| Parameter | Type | |
|---|---|---|
| `t` | `table` | a list |

| Returns | |
|---|---|
| `table` | the same list, shuffled |

---
[All of the API](../README.md#lua-api-reference)

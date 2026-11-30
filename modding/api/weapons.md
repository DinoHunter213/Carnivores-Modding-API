# weapons

*Weapon definitions and the shot's spread, range and recoil (since API 3).*

`weapons.get(id)` returns a weapon's definition ([Weapon](../types.md#Weapon)): power, precision, pellets, loudness,
rate, ammunition, magazine, aim. Writes act at once (ammo and magazine: at the next hunt, resupply or reload) and are
undone when your mod unloads. The hunter's own slots, with their ammunition, are `player.slot(n)` / `player.weapons()`
([WeaponSlot](../types.md#WeaponSlot)). The [data guide](../data.md) has the whole picture.

## Functions

### `weapons.get(id)` &rarr; `Weapon`

*Since API 3.*

A weapon definition.

| Parameter | Type | |
|---|---|---|
| `id` | `string` \| `integer` | a weapon id ("rifle") or type |

| Returns | |
|---|---|
| `Weapon` |  |

```lua
local rifle = weapons.get("rifle")
rifle.power = rifle.power * 2
```

### `weapons.list()` &rarr; `table`

*Since API 3.*

Every weapon of the content registry.

| Returns | |
|---|---|
| `table` | Weapon list |

### `weapons.spreadScale(k?)` &rarr; `number`

*Since API 3.*

A factor on every shot's spread (0 = dead accurate). Kept until your mod unloads.

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0-100 (nil = 1) |

| Returns | |
|---|---|
| `number` |  |

### `weapons.rangeScale(k?)` &rarr; `number`

*Since API 3.*

A factor on the shot's range (76 cells).

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0.01-10 |

| Returns | |
|---|---|
| `number` |  |

### `weapons.recoilScale(k?)` &rarr; `number`

*Since API 3.*

A factor on the camera kick of each shot.

| Parameter | Type | |
|---|---|---|
| `k` *(optional)* | `number` | 0-100 |

| Returns | |
|---|---|
| `number` |  |

---
[All of the API](../README.md#lua-api-reference)

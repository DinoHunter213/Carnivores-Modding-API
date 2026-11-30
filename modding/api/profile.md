# profile

*The player's profile: credits, relocations, resupplies, trophies, statistics (since API 3).*

The saved profile. Credits, relocations and resupplies are writable; every write is logged (the console and the
game's log) and kept with the game's save, like the game's own purchases. Trophies and statistics are read only;
licences are `content.unlocked` / `content.unlock`; purchase flags are never written.

## Functions

### `profile.credits(n?)` &rarr; `integer`

*Since API 3.*

The credits (player.credits / addCredits too).

| Parameter | Type | |
|---|---|---|
| `n` *(optional)* | `integer` | 0-999999999 |

| Returns | |
|---|---|
| `integer` |  |

### `profile.relocations(n?)` &rarr; `integer`

*Since API 3.*

Relocations owned (Ice Age does not use them).

| Parameter | Type | |
|---|---|---|
| `n` *(optional)* | `integer` |  |

| Returns | |
|---|---|
| `integer` |  |

### `profile.resupplies(n?)` &rarr; `integer`

*Since API 3.*

Resupplies owned (Ice Age gives one per hunt).

| Parameter | Type | |
|---|---|---|
| `n` *(optional)* | `integer` |  |

| Returns | |
|---|---|
| `integer` |  |

### `profile.trophies()` &rarr; `table`

*Since API 3.*

The trophy room's trophies.

| Returns | |
|---|---|
| `table` | {slot, species, weapon, time, points, scale, range, locked}... |

### `profile.stats()` &rarr; `table`

*Since API 3.*

Lifetime statistics.

| Returns | |
|---|---|
| `table` | {timePlayed, distance, shots, hits, surviveScore, surviveWaves, surviveTime} |

### `profile.fields()` &rarr; `table`

*Since API 3.*

Every member of the profile (the raw layer).

| Returns | |
|---|---|
| `table` | FieldInfo list |

### `profile.get(name)` &rarr; `any`

*Since API 3.*

One member.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |

| Returns | |
|---|---|
| `any` |  |

### `profile.set(name, value)`

*Since API 3.*

One member (logged).

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |
| `value` | `any` |  |

---
[All of the API](../README.md#lua-api-reference)

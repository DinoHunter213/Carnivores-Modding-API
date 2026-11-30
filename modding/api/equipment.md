# equipment

*The hunter's equipment in this hunt: switch it on and off (since API 3).*

The items bought for the hunt, as switches: `equipment.radar(true)`. They belong to the hunt (the next one starts
with what the player chose). An item switched mid-hunt also changes the score bonus of the trophies taken after it.
The effect values (the camouflage's 1.5 ...) are the game's own.

## Functions

### `equipment.camouflage(on?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Camouflage: creatures see the hunter worse.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `equipment.scent(on?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Cover scent: creatures smell him worse.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `equipment.radar(on?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Radar: the map shows the hunt's species (no no-radar bonus).

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `equipment.tranquilizer(on?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Tranquilizer: kills are sleep (no blood, no drop ship; some AIs have their own death).

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `equipment.binoculars(on?)` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

The binoculars up.

| Parameter | Type | |
|---|---|---|
| `on` *(optional)* | `boolean` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `equipment.observer()` &rarr; `boolean`

*Hunt only.*

*Since API 3.*

Observer mode (camera only; chosen when the hunt starts).

| Returns | |
|---|---|
| `boolean` |  |

### `equipment.doubleScore()` &rarr; `boolean`

*Since API 3.*

The double-score purchase (read only).

| Returns | |
|---|---|
| `boolean` |  |

---
[All of the API](../README.md#lua-api-reference)

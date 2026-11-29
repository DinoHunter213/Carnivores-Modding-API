# sound

*Play sounds, from the game or your mod.*

Sound files are found by name like every game file: the game's own (e.g. `"hwalk1.wav"`) or `.wav` files your mod
ships (put `mysound.wav` anywhere in your mod's folder and play `"mysound.wav"`).

## Functions

### `sound.play(file, volume?)` &rarr; `boolean`

Plays a sound for the hunter (not positioned).

| Parameter | Type | |
|---|---|---|
| `file` | `string` | a .wav file name |
| `volume` *(optional)* | `number` | 0-1 (default 1) |

| Returns | |
|---|---|
| `boolean` | false when it could not be played |

```lua
sound.play("bell.wav", 0.8)
```

### `sound.playAt(file, x, y, z, volume?, radius?)` &rarr; `boolean`

Plays a sound at a point of the world.

| Parameter | Type | |
|---|---|---|
| `file` | `string` |  |
| `x` | `number` |  |
| `y` | `number` |  |
| `z` | `number` |  |
| `volume` *(optional)* | `number` |  |
| `radius` *(optional)* | `number` | how far it carries (default 8000) |

| Returns | |
|---|---|
| `boolean` |  |

```lua
local x, y, z = c:pos()
sound.playAt("roar.wav", x, y, z, 1, 20000)
```

---
[All of the API](../README.md#lua-api-reference)

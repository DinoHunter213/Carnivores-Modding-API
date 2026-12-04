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

### `sound.ambience(volume?)` &rarr; `number`

*Since API 5.*

The map's own ambient sounds, louder or quieter: the background loop of the zone the hunter is in and the random sounds around him (birds, insects, frogs). Your mod's sounds, the creatures' and the hunter's are not touched. Without an argument it only returns the factor. A definition: undone when your mod unloads.

| Parameter | Type | |
|---|---|---|
| `volume` *(optional)* | `number` | 0 silent .. 1 the game's; nil: the game's again |

| Returns | |
|---|---|
| `number` | the factor now |

```lua
-- a silent night for a horror map, the game's own everywhere else
on("hunt_start", function()
  if content.currentMap() == "my_night" then sound.ambience(0) else sound.ambience(nil) end
end)
-- a mod that should also run on games before API 5 checks first:
if sound.ambience then sound.ambience(0.2) end
```

---
[All of the API](../README.md#lua-api-reference)

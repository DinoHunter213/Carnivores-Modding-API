# timer

*Run code later, or again and again.*

Timers count real seconds and keep running in menus and while paused (check `game.paused()` if that matters).
Timer functions get their own id, so they can cancel themselves.

## Functions

### `timer.after(seconds, fn)` &rarr; `integer`

Runs fn once after a delay.

| Parameter | Type | |
|---|---|---|
| `seconds` | `number` |  |
| `fn` | `function` | fn(id) |

| Returns | |
|---|---|
| `integer` | timer id |

```lua
timer.after(10, function() world.spawnNear("trex", 3000) end)
```

### `timer.every(seconds, fn)` &rarr; `integer`

Runs fn again and again. A failing repeating timer is stopped.

| Parameter | Type | |
|---|---|---|
| `seconds` | `number` | interval |
| `fn` | `function` | fn(id) |

| Returns | |
|---|---|
| `integer` | timer id |

```lua
local wave = 0
timer.every(60, function(id)
  wave = wave + 1
  for i = 1, wave do world.spawnNear("velociraptor", 2500) end
  if wave == 10 then timer.cancel(id) end
end)
```

### `timer.cancel(id)` &rarr; `boolean`

Stops a timer.

| Parameter | Type | |
|---|---|---|
| `id` | `integer` |  |

| Returns | |
|---|---|
| `boolean` | true when it was running |

### `timer.now()` &rarr; `number`

Seconds since the scripts started.

| Returns | |
|---|---|
| `number` | seconds |

---
[All of the API](../README.md#lua-api-reference)

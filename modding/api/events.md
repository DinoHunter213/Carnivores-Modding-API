# events (on, emit)

*Listen for game events, add your own, talk to other mods.*

Everything that happens in the game reaches mods as an **event**. A handler is a function that gets one argument,
the **event table** `e`: its fields describe what happened (see the Events page for every event). Some fields are
**writable** (e.g. `e.damage` of `hit`): change them and the game uses your value. Setting `e.cancelled = true` on a
cancellable event stops what it announces (e.g. a key reaching the game). Handlers run in priority order, then in the
order they were added; later handlers see what earlier ones changed.

Custom events work the same way: `events.emit("mymod:boss_spawned", {creature = c})` reaches every mod's
`on("mymod:boss_spawned", ...)`. Prefix custom names with your mod's id.

## Functions

### `events.on(event, handler, priority?)` &rarr; `integer`

Calls `handler(e)` every time the event happens.

| Parameter | Type | |
|---|---|---|
| `event` | `string` | the event name |
| `handler` | `function` | fn(e) |
| `priority` *(optional)* | `integer` | higher runs earlier (default 0) |

| Returns | |
|---|---|
| `integer` | listener id |

```lua
local id = events.on("frame", function(e) elapsed = elapsed + e.dt end)
```

### `events.once(event, handler, priority?)` &rarr; `integer`

Like `events.on`, but only for the next time the event happens.

| Parameter | Type | |
|---|---|---|
| `event` | `string` | the event name |
| `handler` | `function` | fn(e) |
| `priority` *(optional)* | `integer` | higher runs earlier |

| Returns | |
|---|---|
| `integer` | listener id |

```lua
events.once("hunt_start", function() game.message("Good luck!") end)
```

### `events.off(id)` &rarr; `boolean`

Stops a listener.

| Parameter | Type | |
|---|---|---|
| `id` | `integer` | a listener id from on / once / keys.bind |

| Returns | |
|---|---|
| `boolean` | true when it was listening |

### `events.emit(event, data?)` &rarr; `table`

Fires a custom event at every mod's listeners, synchronously. `e.name` is set to the event name.

| Parameter | Type | |
|---|---|---|
| `event` | `string` | a custom event name, e.g. "mymod:wave" |
| `data` *(optional)* | `table` | the event table handlers get (a new one when left out) |

| Returns | |
|---|---|
| `table` | the event table after every handler ran (read what they set) |

```lua
local e = events.emit("arena:round_end", {winner = "red"})
if e.cancelled then print("someone vetoed the round end") end
```

### `events.has(event)` &rarr; `boolean`

Whether anybody listens: skip building expensive event data nobody wants.

| Parameter | Type | |
|---|---|---|
| `event` | `string` | the event name |

| Returns | |
|---|---|
| `boolean` | true when some mod listens |

---
[All of the API](../README.md#lua-api-reference)

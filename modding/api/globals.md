# Globals and the sandbox

*print, require, on, inspect, class and the standard library a mod gets.*

Every script mod runs in its own **sandbox**: a private global table with the safe parts of Lua's standard library
and the game API. Globals you create are yours alone; another mod cannot see or break them (use `mod.exports` and
`mods.get` to share). The API tables (`world`, `ui`, ...) are copies, so replacing `world.spawn` in your mod changes only
your own copy.

**Available:** `assert error ipairs next pairs pcall xpcall select tonumber tostring type rawequal rawget rawset rawlen
setmetatable getmetatable unpack _VERSION`, the libraries `string table math utf8 coroutine`, `os.clock os.time os.date
os.difftime` and `debug.traceback`.

**Not available:** `io`, the rest of `os` (no `execute`, `remove`, `exit`, `getenv`), `package`, `dofile`, `loadfile`,
the rest of `debug`, binary chunks. A mod reads files from its own folder with `mod.read`, and saves data with
`mod.save` / `mod.load`.

**Limits:** a single call into a mod (an event handler, a timer, the main chunk) may run for 3 seconds (10 when the mod
loads); after that it is stopped with the error *"the script ran for too long (an endless loop?)"*. All mods share 1 GB
of Lua memory. An event handler that fails 20 times in a row is removed (the console says so).

## Functions

### `print(...)`

Writes a line to the console (`` ` ``) and the game's log, prefixed with your mod's id: `[mymod] hello`.

| Parameter | Type | |
|---|---|---|
| `...` | `any` | values, converted with tostring and separated by spaces |

```lua
print("spawned", c, "at", c.x, c.z)
```

### `require(name)` &rarr; `any`

Loads a Lua file of your mod once and returns its result; later calls return the same value. The module runs in your mod's sandbox (its globals are your globals).

| Parameter | Type | |
|---|---|---|
| `name` | `string` | a module of your mod: "util" loads util.lua, "ai.raptor" loads ai/raptor.lua (or ai/raptor/init.lua); "@othermod/name" loads a module from another enabled mod's folder |

| Returns | |
|---|---|
| `any` | what the module returned (true when it returned nothing) |

```lua
-- util.lua:  local M = {} function M.double(x) return x * 2 end return M
local util = require("util")
print(util.double(21))  -- 42
```

### `load(text, chunkname?, mode?, env?)` &rarr; `function|nil, string?`

Compiles Lua code from a string (text only, never binary chunks).

| Parameter | Type | |
|---|---|---|
| `text` | `string` | Lua source code |
| `chunkname` *(optional)* | `string` | name shown in error messages |
| `mode` *(optional)* | `string` | ignored: only text is accepted |
| `env` *(optional)* | `table` | the chunk's global table (default: your sandbox) |

| Returns | |
|---|---|
| `function` \| `nil` | the compiled chunk |
| `string?` | the error when it does not compile |

```lua
local f = assert(load("return 1 + 2"))
print(f())  -- 3
```

### `on(event, handler, priority?)` &rarr; `integer`

Short for `events.on`: listen for a game event or a custom one.

| Parameter | Type | |
|---|---|---|
| `event` | `string` | an event name (see Events) |
| `handler` | `function` | called with the event table |
| `priority` *(optional)* | `integer` | higher runs earlier (default 0) |

| Returns | |
|---|---|
| `integer` | the listener id (for events.off) |

```lua
on("kill", function(e)
  if e.byHunter then game.message("Got one: " .. e.creature.name) end
end)
```

### `inspect(value, depth?)` &rarr; `string`

Readable text of any value, with tables expanded: handy with print and in the console.

| Parameter | Type | |
|---|---|---|
| `value` | `any` | anything |
| `depth` *(optional)* | `integer` | how deep tables are expanded (default 3) |

| Returns | |
|---|---|
| `string` | readable text |

```lua
print(inspect({a = 1, list = {1, 2, 3}}))  -- { a = 1, list = { 1, 2, 3 } }
```

### `class(parent?)` &rarr; `table`

A minimal class helper. Call the class to make an instance; `init` is its constructor; `Class.super` is the parent.

| Parameter | Type | |
|---|---|---|
| `parent` *(optional)* | `table` | a class to inherit from |

| Returns | |
|---|---|
| `table` | the new class |

```lua
local Boss = class()
function Boss:init(creature) self.c = creature; self.phase = 1 end
function Boss:enrage() self.c.scale = self.c.scale * 1.2 end
local b = Boss(world.nearest("trex"))
```

### `collectgarbage(option?)` &rarr; `number`

The safe subset of Lua's collectgarbage.

| Parameter | Type | |
|---|---|---|
| `option` *(optional)* | `string` | "count" (default), "step" or "collect" |

| Returns | |
|---|---|
| `number` | Lua memory in KB for "count" |

---
[All of the API](../README.md#lua-api-reference)

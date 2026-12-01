# mods

*Other mods: their exports, the list, reloading.*

## Functions

### `mods.get(id)` &rarr; `table|nil`

Another script mod's exports (call it in or after mods_loaded).

| Parameter | Type | |
|---|---|---|
| `id` | `string` | a mod id |

| Returns | |
|---|---|
| `table` \| `nil` | its mod.exports |

```lua
on("mods_loaded", function()
  local scores = mods.get("scoreboard")
  if scores then scores.addPoints(10) end
end)
```

### `mods.list()` &rarr; `table`

Every installed mod made for this game (the mods folder is shared; another game's mods are not listed).

| Returns | |
|---|---|
| `table` | a list of {id, name, version, author, description, games, enabled, scripted, loaded, files, problems}; games (since API 2): the mod.json "games" list; problems (API 3): what keeps the mod from working, as its files show (the Mods screen's warnings) |

### `mods.has(id)` &rarr; `boolean`

Whether a mod is installed and on.

| Parameter | Type | |
|---|---|---|
| `id` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `mods.reload()`

Reloads every script mod at the next frame (as F9).

---
[All of the API](../README.md#lua-api-reference)

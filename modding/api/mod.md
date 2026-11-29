# mod

*Your own mod: files, saved data, settings, exports.*

`mod` is your mod's own table (every mod has a different one).

## Fields

| Field | Type | Access | |
|---|---|---|---|
| `mod.id` | `string` | read | your mod's id: its folder or zip name |
| `mod.name` | `string` | read | the name from mod.json |
| `mod.version` | `string` | read | the version from mod.json |
| `mod.exports` | `table` | read / write | what other mods get with `mods.get("yourid")`: put functions and data here |
| `mod.settings` | `table` | read | the current values of your settings (see mod.setting) |

## Functions

### `mod.setting(key, default, options?)` &rarr; `any`

Declares a setting the player can change in the mod menu's Settings tab. Values are saved; read them from `mod.settings` (always current); the `setting` event tells you when one changed.

| Parameter | Type | |
|---|---|---|
| `key` | `string` |  |
| `default` | `boolean` \| `number` \| `string` | its type sets the widget |
| `options` *(optional)* | `table` | label, help (tooltip), min + max (a slider), options (a list of strings: a drop-down) |

| Returns | |
|---|---|
| `any` | the current value (saved from earlier, or the default) |

```lua
mod.setting("count", 3, {label = "Raptors per wave", min = 1, max = 20})
mod.setting("hard", false, {label = "Hard mode"})
-- later:
for i = 1, mod.settings.count do world.spawnNear("velociraptor", 2500) end
```

### `mod.save(value)` &rarr; `boolean|nil`

Saves data for your mod (JSON in the game's save folder, moddata/<id>.json). One value; use a table for many.

| Parameter | Type | |
|---|---|---|
| `value` | `any` | tables, strings, numbers, booleans |

| Returns | |
|---|---|
| `boolean` \| `nil` | true, or nil and an error |

### `mod.load()` &rarr; `any`

Loads what mod.save saved.

| Returns | |
|---|---|
| `any` | what mod.save saved, nil when nothing |

```lua
local data = mod.load() or {bestScore = 0}
```

### `mod.read(path)` &rarr; `string|nil, string?`

Reads a file of your mod (e.g. JSON data).

| Parameter | Type | |
|---|---|---|
| `path` | `string` | relative to your mod's folder |

| Returns | |
|---|---|
| `string` \| `nil` | the contents |
| `string?` | error |

```lua
local waves = json.decode(mod.read("waves.json"))
```

### `mod.exists(path)` &rarr; `boolean`

Whether your mod has the file.

| Parameter | Type | |
|---|---|---|
| `path` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `mod.files(folder?)` &rarr; `table`

Lists files of your mod.

| Parameter | Type | |
|---|---|---|
| `folder` *(optional)* | `string` | default: the mod's folder |

| Returns | |
|---|---|
| `table` | names, sorted; folders end in / |

### `mod.writeData(name, text)` &rarr; `boolean|nil`

Writes a file into your mod's data folder (moddata/<id>/ in the save folder): logs, exported data, many save slots.

| Parameter | Type | |
|---|---|---|
| `name` | `string` | a file name, may contain folders: "maps/arena1.json" |
| `text` | `string` | the contents (text or binary, up to 16 MB) |

| Returns | |
|---|---|
| `boolean` \| `nil` | true, or nil and an error |

### `mod.readData(name)` &rarr; `string|nil`

Reads a file of your data folder.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |

| Returns | |
|---|---|
| `string` \| `nil` |  |

### `mod.deleteData(name)` &rarr; `boolean`

Deletes a file of your data folder.

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |

| Returns | |
|---|---|
| `boolean` |  |

### `mod.dataFiles()` &rarr; `table`

Lists the files of your data folder.

| Returns | |
|---|---|
| `table` | names (with folders), sorted |

---
[All of the API](../README.md#lua-api-reference)

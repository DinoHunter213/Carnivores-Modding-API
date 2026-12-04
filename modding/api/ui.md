# ui

*Windows, buttons, sliders, tabs, tables: Dear ImGui for mods, and the mod menu.*

Mods build menus with **Dear ImGui** widgets. Widgets go inside `ui.window(title, fn)` (a window drawn in the `draw`
event) or inside `ui.panel(title, fn)` (a tab of the mod menu, F1). ImGui is *immediate mode*: your function runs every
frame and draws the widgets anew; a widget's return value tells you what the player did this frame. Keep your state in
your own variables:

```lua
local god = false
ui.panel("Cheats", function()
  god = ui.checkbox("God mode", god)
  world.god(god)
  if ui.button("Kill everything") then world.killAll() end
end)
```

During a hunt the mouse turns the view; a window the player should click needs `ui.cursor(true)` (shows the cursor,
pauses mouse look) and `ui.cursor(false)` afterwards. Window titles are kept apart per mod automatically. Widgets with
the same label in one window need `ui.id` or a `"label##unique"` suffix (ImGui shows the part before `##`).

## Functions

### `ui.window(title, fn, options?)` &rarr; `boolean`

A window. Call it from a `draw` handler every frame it should show. On the PC, from 2.5.0, w and h grow with the game's lettering of the mod screens (about 1.5 times: what fitted in 2.4 still fits), and a window that would reach past the screen's edge is moved in.

| Parameter | Type | |
|---|---|---|
| `title` | `string` | window title (also its identity) |
| `fn` | `function` | draws the widgets |
| `options` *(optional)* | `table` | x, y, w, h (first placement; with fixed = true every frame), alpha, closable, noTitle, noResize, noMove, noScroll, autoResize, noBackground, noInput, noCollapse, noFocus |

| Returns | |
|---|---|
| `boolean` | false when the player closed it (closable windows) |

```lua
local shopOpen = true
on("draw", function()
  if not shopOpen then return end
  shopOpen = ui.window("Shop", function()
    ui.text("Credits: 500")
    if ui.button("Buy ammo") then buyAmmo() end
  end, {x = 40, y = 120, w = 260, h = 160, closable = true})
end)
```

### `ui.panel(title, fn)`

Adds a tab to the mod menu (F1). Call once (e.g. at load); the function runs every frame the tab is shown. Calling again with the same title replaces it.

| Parameter | Type | |
|---|---|---|
| `title` | `string` | tab title |
| `fn` | `function` | draws the tab's widgets |

### `ui.removePanel(title)`

Removes one of your mod menu tabs.

| Parameter | Type | |
|---|---|---|
| `title` | `string` |  |

### `ui.cursor(on)`

Shows the mouse cursor during a hunt (mouse look pauses) so your windows can be clicked.

| Parameter | Type | |
|---|---|---|
| `on` | `boolean` |  |

### `ui.toast(text, seconds?, color?)`

A short message at the bottom right.

| Parameter | Type | |
|---|---|---|
| `text` | `string` |  |
| `seconds` *(optional)* | `number` | default 4 |
| `color` *(optional)* | `Color` |  |

### `ui.menuOpen()` &rarr; `boolean`

Whether the mod menu (F1) is open.

| Returns | |
|---|---|
| `boolean` |  |

### `ui.screen()` &rarr; `number, number`

The window size in UI units.

| Returns | |
|---|---|
| `number` | width |
| `number` | height |

### `ui.text(...)`

A line of text.

| Parameter | Type | |
|---|---|---|
| `...` | `any` | values joined by spaces |

```lua
ui.text("Health:", math.floor(c.health))
```

### `ui.textColored(color, text)`

Coloured text.

| Parameter | Type | |
|---|---|---|
| `color` | `Color` |  |
| `text` | `string` |  |

### `ui.textWrapped(text)`

Text wrapped at the window edge.

| Parameter | Type | |
|---|---|---|
| `text` | `string` |  |

### `ui.textDisabled(text)`

Greyed-out text (hints).

| Parameter | Type | |
|---|---|---|
| `text` | `string` |  |

### `ui.bullet(text)`

A bullet point.

| Parameter | Type | |
|---|---|---|
| `text` | `string` |  |

### `ui.heading(text)`

A separator line with a title.

| Parameter | Type | |
|---|---|---|
| `text` | `string` |  |

### `ui.button(label, w?, h?)` &rarr; `boolean`

A button.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `w` *(optional)* | `number` | width |
| `h` *(optional)* | `number` | height |

| Returns | |
|---|---|
| `boolean` | true the frame it was clicked |

### `ui.smallButton(label)` &rarr; `boolean`

A small button that fits into a line of text.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |

| Returns | |
|---|---|
| `boolean` | clicked |

### `ui.checkbox(label, value)` &rarr; `boolean, boolean`

A checkbox.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `value` | `boolean` | current value |

| Returns | |
|---|---|
| `boolean` | the value (changed when clicked) |
| `boolean` | true when it changed |

```lua
enabled = ui.checkbox("Enabled", enabled)
```

### `ui.radio(label, active)` &rarr; `boolean`

A radio button.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `active` | `boolean` | whether this option is the chosen one |

| Returns | |
|---|---|
| `boolean` | clicked |

```lua
if ui.radio("Easy", level == 1) then level = 1 end
ui.sameLine()
if ui.radio("Hard", level == 2) then level = 2 end
```

### `ui.slider(label, value, min, max, format?)` &rarr; `number, boolean`

A slider for numbers.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `value` | `number` |  |
| `min` | `number` |  |
| `max` | `number` |  |
| `format` *(optional)* | `string` | printf format, default "%.2f" |

| Returns | |
|---|---|
| `number` | the value |
| `boolean` | changed |

```lua
speed = ui.slider("Speed", speed, 0.5, 3)
```

### `ui.sliderInt(label, value, min, max)` &rarr; `integer, boolean`

A slider for whole numbers.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `value` | `integer` |  |
| `min` | `integer` |  |
| `max` | `integer` |  |

| Returns | |
|---|---|
| `integer` | value |
| `boolean` | changed |

### `ui.drag(label, value, speed?, min?, max?)` &rarr; `number, boolean`

A number changed by dragging.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `value` | `number` |  |
| `speed` *(optional)* | `number` | per pixel dragged (default 1) |
| `min` *(optional)* | `number` |  |
| `max` *(optional)* | `number` |  |

| Returns | |
|---|---|
| `number` | value |
| `boolean` | changed |

### `ui.input(label, text?, hint?)` &rarr; `string, boolean`

A text field (up to 4095 bytes).

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `text` *(optional)* | `string` | current text |
| `hint` *(optional)* | `string` | grey text while empty |

| Returns | |
|---|---|
| `string` | the text |
| `boolean` | changed |

### `ui.inputMultiline(label, text?, w?, h?)` &rarr; `string, boolean`

A multi-line text field (16 KB).

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `text` *(optional)* | `string` |  |
| `w` *(optional)* | `number` |  |
| `h` *(optional)* | `number` |  |

| Returns | |
|---|---|
| `string` | text |
| `boolean` | changed |

### `ui.inputNumber(label, value, step?)` &rarr; `number, boolean`

A number field.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `value` | `number` |  |
| `step` *(optional)* | `number` | +/- buttons step (default 1) |

| Returns | |
|---|---|
| `number` | value |
| `boolean` | changed |

### `ui.inputInt(label, value, step?)` &rarr; `integer, boolean`

A whole-number field.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `value` | `integer` |  |
| `step` *(optional)* | `integer` |  |

| Returns | |
|---|---|
| `integer` | value |
| `boolean` | changed |

### `ui.combo(label, index, items)` &rarr; `integer, boolean`

A drop-down list.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `index` | `integer` | the chosen item, 1-based |
| `items` | `table` | a list of strings |

| Returns | |
|---|---|
| `integer` | the chosen index |
| `boolean` | changed |

```lua
mode = ui.combo("Mode", mode, {"Classic", "Survival", "Arena"})
```

### `ui.selectable(label, selected?)` &rarr; `boolean`

A clickable line (lists).

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `selected` *(optional)* | `boolean` | shown highlighted |

| Returns | |
|---|---|
| `boolean` | clicked |

### `ui.color(label, color)` &rarr; `table, boolean`

A colour picker.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `color` | `Color` | current colour |

| Returns | |
|---|---|
| `table` | {r, g, b, a} 0-1 |
| `boolean` | changed |

### `ui.progress(fraction, label?, w?)`

A progress bar.

| Parameter | Type | |
|---|---|---|
| `fraction` | `number` | 0-1 |
| `label` *(optional)* | `string` | text on the bar |
| `w` *(optional)* | `number` | width |

### `ui.separator()`

A horizontal line.

### `ui.sameLine(offset?, spacing?)`

The next widget goes on the same line.

| Parameter | Type | |
|---|---|---|
| `offset` *(optional)* | `number` | x position |
| `spacing` *(optional)* | `number` |  |

### `ui.spacing()`

A little vertical space.

### `ui.newLine()`

An empty line.

### `ui.indent(w?)`

Indents the following widgets.

| Parameter | Type | |
|---|---|---|
| `w` *(optional)* | `number` |  |

### `ui.unindent(w?)`

Undoes ui.indent.

| Parameter | Type | |
|---|---|---|
| `w` *(optional)* | `number` |  |

### `ui.dummy(w, h)`

Empty space of a size.

| Parameter | Type | |
|---|---|---|
| `w` | `number` |  |
| `h` | `number` |  |

### `ui.collapsing(label, open?)` &rarr; `boolean`

A collapsible section header.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `open` *(optional)* | `boolean` | open at first |

| Returns | |
|---|---|
| `boolean` | true while open |

```lua
if ui.collapsing("Advanced") then
  debug = ui.checkbox("Debug", debug)
end
```

### `ui.tree(label, fn, open?)` &rarr; `boolean`

A tree node.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `fn` | `function` | draws the children |
| `open` *(optional)* | `boolean` | open at first |

| Returns | |
|---|---|
| `boolean` | open |

### `ui.tabs(id, fn)`

A tab bar.

| Parameter | Type | |
|---|---|---|
| `id` | `string` |  |
| `fn` | `function` | calls ui.tab for each tab |

```lua
ui.tabs("main", function()
  ui.tab("Stats", function() ui.text("Kills:", kills) end)
  ui.tab("Options", function() loud = ui.checkbox("Loud", loud) end)
end)
```

### `ui.tab(label, fn)` &rarr; `boolean`

One tab, inside ui.tabs.

| Parameter | Type | |
|---|---|---|
| `label` | `string` |  |
| `fn` | `function` | draws the tab |

| Returns | |
|---|---|
| `boolean` | true while this tab is shown |

### `ui.table(id, columns, fn, headers?)`

A table.

| Parameter | Type | |
|---|---|---|
| `id` | `string` |  |
| `columns` | `integer` | 1-64 |
| `fn` | `function` | fills it with ui.nextRow / ui.nextColumn |
| `headers` *(optional)* | `table` | column titles |

```lua
ui.table("dinos", 2, function()
  for _, c in ipairs(world.creatures()) do
    ui.nextRow(); ui.text(c.name)
    ui.nextColumn(); ui.text(math.floor(c.distance))
  end
end, {"Species", "Distance"})
```

### `ui.nextRow()`

Starts a table row (and its first cell).

### `ui.nextColumn()` &rarr; `boolean`

Moves to the next cell of the row.

| Returns | |
|---|---|
| `boolean` | whether the cell is visible |

### `ui.child(id, w?, h?, fn, border?)`

A scrolling region inside a window.

| Parameter | Type | |
|---|---|---|
| `id` | `string` |  |
| `w` *(optional)* | `number` | 0 = all |
| `h` *(optional)* | `number` | 0 = all |
| `fn` | `function` |  |
| `border` *(optional)* | `boolean` |  |

### `ui.group(fn)`

Groups widgets (so ui.sameLine treats them as one).

| Parameter | Type | |
|---|---|---|
| `fn` | `function` |  |

### `ui.id(id, fn)`

Widgets inside get a separate identity (loops with repeated labels).

| Parameter | Type | |
|---|---|---|
| `id` | `any` |  |
| `fn` | `function` |  |

```lua
for i, item in ipairs(items) do
  ui.id(i, function()
    if ui.button("Buy") then buy(item) end
  end)
end
```

### `ui.popup(id, fn)` &rarr; `boolean`

A popup, opened with ui.openPopup.

| Parameter | Type | |
|---|---|---|
| `id` | `string` |  |
| `fn` | `function` |  |

| Returns | |
|---|---|
| `boolean` | open |

### `ui.openPopup(id)`

Opens a popup.

| Parameter | Type | |
|---|---|---|
| `id` | `string` |  |

### `ui.closePopup()`

Closes the popup the code runs in.

### `ui.tooltip(text)`

A tooltip for the last widget when hovered.

| Parameter | Type | |
|---|---|---|
| `text` | `string` |  |

### `ui.hovered()` &rarr; `boolean`

Whether the mouse is over the last widget.

| Returns | |
|---|---|
| `boolean` |  |

### `ui.clicked()` &rarr; `boolean`

Whether the last widget was clicked.

| Returns | |
|---|---|
| `boolean` |  |

### `ui.width(w)`

Width of the next widget.

| Parameter | Type | |
|---|---|---|
| `w` | `number` |  |

### `ui.scale(factor)`

Text size of the current window.

| Parameter | Type | |
|---|---|---|
| `factor` | `number` |  |

### `ui.available()` &rarr; `number, number`

Space left in the window.

| Returns | |
|---|---|
| `number` | width |
| `number` | height |

### `ui.image(file, w?, h?)` &rarr; `boolean`

An image as a widget.

| Parameter | Type | |
|---|---|---|
| `file` | `string` | a PNG or TGA file of your mod (path in its folder), or a game file by name |
| `w` *(optional)* | `number` | width (default: the image's) |
| `h` *(optional)* | `number` | height (default: keeps the shape) |

| Returns | |
|---|---|
| `boolean` | false when the image could not be loaded (logged once) |

```lua
ui.image("icons/rex.png", 64)
```

---
[All of the API](../README.md#lua-api-reference)

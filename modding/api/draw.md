# draw

*HUD drawing: text, shapes, bars, over the game.*

Draws straight onto the screen, over the game and under every window. Call these from a `draw` event handler; they
draw for that one frame. Coordinates are UI units from the top-left corner (`draw.screen()` is the size). Colours: see
**Color** below.

**In the game's own GUI pass** (the `gui` event and a page's `draw` function, API 3) `draw.sprite`, `draw.text`, `draw.textSize`, `draw.fillRect`, `draw.rect`, `draw.line` and `draw.screen` use the game's renderer and its units instead: the screen 320 high, y from the top, the game's fonts; the other functions work only in `draw`.

## Functions

### `draw.text(x, y, text, color?, size?, align?, font?)`

Text with a soft shadow. In the `gui` event with the game's fonts, `size` = the text height in game units (default the font's).

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `y` | `number` |  |
| `text` | `any` |  |
| `color` *(optional)* | `Color` | default white |
| `size` *(optional)* | `number` | font size (default the UI font) |
| `align` *(optional)* | `string` | "left" (default), "center" or "right" of x |
| `font` *(optional)* | `string` | in the gui event: one of the game's fonts (ofs15 default, ofs13, lith18, ccra14) |

```lua
draw.text(20, 20, "Score: " .. score, "#ffd040", 26)
```

### `draw.textSize(text, size?, font?)` &rarr; `number, number`

The size text would take.

| Parameter | Type | |
|---|---|---|
| `text` | `string` |  |
| `size` *(optional)* | `number` |  |
| `font` *(optional)* | `string` | one of the game's fonts: the size in game units |

| Returns | |
|---|---|
| `number` | width |
| `number` | height |

### `draw.line(x1, y1, x2, y2, color?, thickness?)`

A line.

| Parameter | Type | |
|---|---|---|
| `x1` | `number` |  |
| `y1` | `number` |  |
| `x2` | `number` |  |
| `y2` | `number` |  |
| `color` *(optional)* | `Color` |  |
| `thickness` *(optional)* | `number` | default 1 |

### `draw.rect(x, y, w, h, color?, thickness?, rounding?)`

A rectangle outline.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `y` | `number` |  |
| `w` | `number` |  |
| `h` | `number` |  |
| `color` *(optional)* | `Color` |  |
| `thickness` *(optional)* | `number` |  |
| `rounding` *(optional)* | `number` | corner radius |

### `draw.fillRect(x, y, w, h, color?, rounding?)`

A filled rectangle.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `y` | `number` |  |
| `w` | `number` |  |
| `h` | `number` |  |
| `color` *(optional)* | `Color` |  |
| `rounding` *(optional)* | `number` |  |

### `draw.circle(x, y, r, color?, thickness?)`

A circle outline.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `y` | `number` |  |
| `r` | `number` | radius |
| `color` *(optional)* | `Color` |  |
| `thickness` *(optional)* | `number` |  |

### `draw.fillCircle(x, y, r, color?)`

A filled circle.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `y` | `number` |  |
| `r` | `number` |  |
| `color` *(optional)* | `Color` |  |

### `draw.fillTriangle(x1, y1, x2, y2, x3, y3, color?)`

A filled triangle (arrows, markers).

| Parameter | Type | |
|---|---|---|
| `x1` | `number` |  |
| `y1` | `number` |  |
| `x2` | `number` |  |
| `y2` | `number` |  |
| `x3` | `number` |  |
| `y3` | `number` |  |
| `color` *(optional)* | `Color` |  |

### `draw.bar(x, y, w, h, fraction, color?, background?)`

A filled bar: health bars, progress.

| Parameter | Type | |
|---|---|---|
| `x` | `number` |  |
| `y` | `number` |  |
| `w` | `number` |  |
| `h` | `number` |  |
| `fraction` | `number` | 0-1 |
| `color` *(optional)* | `Color` | default green |
| `background` *(optional)* | `Color` | default translucent black |

```lua
draw.bar(sx - 40, sy, 80, 8, c.health / c.maxHealth, "red")
```

### `draw.screen()` &rarr; `number, number`

The screen size in UI units.

| Returns | |
|---|---|
| `number` | width |
| `number` | height |

### `draw.image(file, x, y, w?, h?, color?)` &rarr; `boolean`

Draws an image: PNG (any common kind, not interlaced) or TGA. Loaded on first use and kept.

| Parameter | Type | |
|---|---|---|
| `file` | `string` | a PNG or TGA file of your mod (path in its folder), or a game file by name |
| `x` | `number` |  |
| `y` | `number` |  |
| `w` *(optional)* | `number` | width (default: the image's) |
| `h` *(optional)* | `number` | height (default: keeps the shape) |
| `color` *(optional)* | `Color` | tint, and alpha for transparency |

| Returns | |
|---|---|
| `boolean` | false when the image could not be loaded (logged once) |

```lua
draw.image("hud/compass.png", e.width - 140, 20, 120)
draw.image("hud/blood.png", 0, 0, e.width, e.height, {1, 1, 1, 0.4})
```

### `draw.imageSize(file)` &rarr; `integer?, integer?`

An image's size in pixels (nothing when it cannot be loaded).

| Parameter | Type | |
|---|---|---|
| `file` | `string` |  |

| Returns | |
|---|---|
| `integer?` | width |
| `integer?` | height |

### `draw.sprite(name, x, y, options?)`

*Since API 3.*

Draws one of the game's sprites. In the `gui` event in game units, inside the game's GUI; in the `draw` event in UI units, as large as the game shows it, over everything.

| Parameter | Type | |
|---|---|---|
| `name` | `string` | a sprite of the game (ui/*.cfg: button_dino_active_9, icon_radar ...), of your sprite file, or a .tga file |
| `x` | `number` | left edge (centre with center = true) |
| `y` | `number` | top edge |
| `options` *(optional)* | `table` | scale, w, h (size), color (tint), angle (degrees), center, flipX, flipY, layer (gui pass) |

```lua
on("gui", function() draw.sprite("button_weapon_active_5", 20, 40, {scale = 0.5}) end)
```

### `draw.spriteSize(name)` &rarr; `number|nil, number|nil`

*Since API 3.*

A sprite's size (as menu.spriteSize).

| Parameter | Type | |
|---|---|---|
| `name` | `string` |  |

| Returns | |
|---|---|
| `number` \| `nil` | width in game units |
| `number` \| `nil` | height |

---
[All of the API](../README.md#lua-api-reference)

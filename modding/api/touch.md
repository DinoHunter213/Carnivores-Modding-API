# touch

*On-screen buttons for a phone (since API 3).*

A phone has no keyboard: a mod that reacts to keys can put a button on the screen that presses its key, or calls a
function. Buttons show on Android only, drawn over the game's HUD in its colours (a dark disc, a yellow ring and label,
lit while pressed); the finger that presses one never reaches the game (no shot, no turn). On the PC they never show:
the keys are there. So one mod works on both, unchanged on the PC. (To try the phone's buttons on the PC, start the
game with `--touch`: it plays as on a phone, the left mouse button is the finger.)

**Where they go is the player's.** With many mods the screen would fill up, so the player arranges the buttons per mod
(the mod menu's Buttons tab). By default a button placed with `x` / `y` (or `replace`) stays where the mod put it;
the ones lined up on the right edge stay while there are a few, and when the mods have more than four of those they
move into the tray of one **MODS** button, grouped under each mod's name, in pages. The player can also keep a mod's
buttons in its own place, always in the tray, or hidden. The calls stay the same: give each button a short `label`
(its name in the tray too).

Places and sizes are in **mod pixels**, like `draw` (on a phone the screen's density makes them the same physical size
as on a PC screen). `x` / `y` below 0 count from the right / bottom edge, so `x = -100` stays 100 mod pixels from the
right on every screen. Without `x` / `y`, buttons line up along the right edge under the game's own buttons.

`when` says where a button shows: `"hunt"` (default: in a hunt while nothing covers the 3D view, no menu, map, popup or
statistics, the hunter alive), `"menus"` (outside hunts) or `"always"`. The buttons go with the mod when the scripts are
reloaded (F9, Reload scripts).

## Functions

### `touch.button(options)` &rarr; `integer`

*Since API 3.*

Adds an on-screen button (Android). It needs a key, an onTap function, or both. Without x and y it takes the next free place along the right edge, under the game's own buttons there, with the other buttons placed that way (a column further left when one is full; with many such buttons they go into the MODS button's tray); x / y below 0 count from the right / bottom edge. The player may move any button into the tray, or hide it (above). An icon is a picture on a clear background (PNG): its shape is cut out of the disc (its colours do not count), and it fills the disc's middle: keep it inside the circle that fits in the picture, a bold shape. Older games ignore icon and replace: give a label too.

| Parameter | Type | |
|---|---|---|
| `options` | `table` | label (text), key (a key name: a tap presses it, the mod's keys.bind runs), onTap (fn(id): called on a tap), x, y, size (default 72) or w, h (mod pixels), when ("hunt", "menus", "always"); since API 5: icon (an image of the mod: the button is then drawn the game's way: its yellow disc with the picture cut out of it), replace ("binoculars", "call", "weapon", "fire" or "resupply": the game's button of that name makes way, and this one takes its place and size while the game shows it) |

| Returns | |
|---|---|
| `integer` | button id |

```lua
keys.bind("B", spawnBoss)
touch.button({label = "BOSS", key = "B"})            -- or: keys.bind("B", spawnBoss, {touch = {label = "BOSS"}})

touch.button({label = "FLARE", x = -100, y = -260, size = 80, onTap = function() fireFlare() end})

-- API 5: a flashlight in the binoculars' place, drawn like the game's buttons
touch.button({label = "LIGHT", icon = "hud/light.png", replace = "binoculars", onTap = toggleLight})
```

### `touch.icon(id, file)`

*Since API 5.*

Changes a button's icon (a toggle can show its state).

| Parameter | Type | |
|---|---|---|
| `id` | `integer` | a button id |
| `file` | `string` | an image of the mod |

```lua
touch.icon(lightButton, on and "hud/light_on.png" or "hud/light.png")
```

### `touch.remove(id)` &rarr; `boolean`

*Since API 3.*

Removes a button.

| Parameter | Type | |
|---|---|---|
| `id` | `integer` | a button id |

| Returns | |
|---|---|
| `boolean` | true when it was there |

### `touch.label(id, text)`

*Since API 3.*

Changes a button's text (a toggle can show its state).

| Parameter | Type | |
|---|---|---|
| `id` | `integer` | a button id |
| `text` | `string` |  |

```lua
local god = false
local button
button = touch.button({label = "GOD: OFF", onTap = function()
  god = not god
  world.god(god)
  touch.label(button, god and "GOD: ON" or "GOD: OFF")
end})
```

### `touch.available()` &rarr; `boolean`

*Since API 3.*

Whether touch buttons show here.

| Returns | |
|---|---|
| `boolean` | true on a phone, where the buttons show (also the PC's --touch) |

```lua
if touch.available() then game.message("Tap BOSS to call the boss") else game.message("Press B to call the boss") end
```

---
[All of the API](../README.md#lua-api-reference)

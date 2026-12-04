# Flashlight & Weather

Nightfall's flashlight in every hunt, and the hunt's weather from the mod menu. For both games.

**The flashlight.** F turns it on and off (a phone: the flashlight button on the right, drawn like the game's own
buttons from 2.5.0). It is the one from [Nightfall](../nightfall): a small round spot with a hot centre that follows
your view a moment late, like a torch in the hand. It runs on a battery that drains while it shines and charges while
it is off; the meter shows top left while it matters, and **Flashlight battery** in the mod's settings switches it off.
Now and then the light stutters, often on a low battery. In daylight it is faint; at night, or in a dark weather, it
lights your way.

**The weather.** The mod menu's **Weather** tab (F1; a phone: MODS, Mod menu) fades in a preset: the map's own, clear,
overcast, fog, rain, a thunderstorm, snow, a blizzard, or **Night storm**, Nightfall's black and rainy night. In a hunt
you can then tune the rain, the clouds, the lightning, the snow, how far you see and how dark it is, or call a
lightning strike. What you choose stays for your next hunts, until **The map's own weather**.

With Nightfall on, Nightfall's own map keeps its night and its flashlight; this mod's come back on the other maps.

**Shows:** `shader.post` with uniforms set every frame and `shader.world` grading; `weather.set` fades and
`weather.strike` (API 4); `mod.setting`, `mod.save` / `mod.load`; `ui.panel` with a combo box and sliders; a touch
button with an icon (`touch.button{icon = ...}`, `touch.icon`, API 5; older games show a LIGHT button).

## Files

| File | What it is |
|---|---|
| `main.lua` | the flashlight, the weather and the Weather tab |
| `hud/` | the flashlight button's icons (off, on) |
| `sounds/` | the flashlight's clicks (made for Nightfall) |

## Credits

The flashlight's clicks and its icons were made for the Carnivores Mod API examples.

# Events

Everything that happens in the game reaches mods as an **event**. A handler is a function that gets one argument,
the **event table** `e`: its fields describe what happened (see the Events page for every event). Some fields are
**writable** (e.g. `e.damage` of `hit`): change them and the game uses your value. Setting `e.cancelled = true` on a
cancellable event stops what it announces (e.g. a key reaching the game). Handlers run in priority order, then in the
order they were added; later handlers see what earlier ones changed.

Custom events work the same way: `events.emit("mymod:boss_spawned", {creature = c})` reaches every mod's
`on("mymod:boss_spawned", ...)`. Prefix custom names with your mod's id.

| Event | When | Cancellable |
|---|---|---|
| [`mods_loaded`](#mods_loaded) | Once after every script mod has loaded (at start and after each reload). |  |
| [`unload`](#unload) | Before the scripts are unloaded: F9 / Apply in the Mods screen, or quitting the game. |  |
| [`frame`](#frame) | Every frame (about 60 times a second), in menus and hunts. |  |
| [`stage`](#stage) | The game screen changed (main menu, hunt menu, loading, hunt ...). |  |
| [`new_hunt`](#new_hunt) | A hunt is being set up, before the game places its creatures. |  |
| [`hunt_start`](#hunt_start) | The first frame of a hunt (the hunter is on the map). |  |
| [`hunt_end`](#hunt_end) | The hunt is over (back to the menus). |  |
| [`spawn`](#spawn) | A creature was added: by the game's hunt setup, a mod, or the world API. |  |
| [`shot`](#shot) | The hunter fired. |  |
| [`hit`](#hit) | A shot of the hunter hit a creature. | yes |
| [`creature_damage`](#creature_damage) | A creature hurt another one (creature fights: world.fights). | yes |
| [`kill`](#kill) | A creature died. |  |
| [`player_death`](#player_death) | The hunter is about to die. | yes |
| [`creature_ai`](#creature_ai) | Every frame, for every creature, before its AI runs. | yes |
| [`creature_after_ai`](#creature_after_ai) | Every frame, for every creature, after its AI (and the world API's fights / possession) ran. |  |
| [`key`](#key) | A key went down or up (menus and hunts; not while the mod menu or the console is open). | yes |
| [`back`](#back) | Esc was pressed: the game's back key (menus: back; hunt: the menu opens, or closes when it is open). | yes |
| [`draw`](#draw) | Every frame while some mod listens, inside the UI frame. |  |
| [`notice`](#notice) | A creature notices the hunter: it sees him, smells him, or hears a noise he made. | yes |
| [`noise`](#noise) | The hunter made a noise creatures can hear (a shot). | yes |
| [`trophy`](#trophy) | The hunter took a trophy (the drop ship picks the creature up). |  |
| [`call`](#call) | The hunter used the call (decoy). | yes |
| [`weapon_change`](#weapon_change) | The hunter changes weapons. | yes |
| [`player_damage`](#player_damage) | The hunter loses health to poisonous fog or drowning (every frame it goes on). | yes |
| [`mouse`](#mouse) | A mouse button went down or up, or the wheel turned (not while the mod menu or the console is open). | yes |
| [`net_joined`](#net_joined) | A player joined the session (see Multiplayer). |  |
| [`net_left`](#net_left) | A player left the session. |  |
| [`net_message`](#net_message) | A message from another game arrived (every topic; net.on(topic, fn) for one). |  |
| [`net_consent`](#net_consent) | The player answered a mod's net.request, or changed a permission in the Network tab. |  |
| [`setting`](#setting) | A player changed a setting of some mod in the mod menu. |  |

## mods_loaded

```lua
on("mods_loaded", function(e) ... end)
```

**When:** Once after every script mod has loaded (at start and after each reload).

The place for setup that needs other mods: `mods.get(id)` returns their exports by now.

```lua
on("mods_loaded", function()
  local lib = mods.get("uilib")
  if lib then lib.register("My mod") end
end)
```

## unload

```lua
on("unload", function(e) ... end)
```

**When:** Before the scripts are unloaded: F9 / Apply in the Mods screen, or quitting the game.

Save what you need with `mod.save` here; everything of the old run (timers, windows, listeners) is dropped right after.

## frame

```lua
on("frame", function(e) ... end)
```

**When:** Every frame (about 60 times a second), in menus and hunts.

For continuous logic. Keep it fast; for anything slower use `timer.every`.

| `e.` | Type | Access | |
|---|---|---|---|
| `dt` | `number` | read | real seconds since the last frame |

```lua
local t = 0
on("frame", function(e)
  t = t + e.dt
end)
```

## stage

```lua
on("stage", function(e) ... end)
```

**When:** The game screen changed (main menu, hunt menu, loading, hunt ...).

Stages: `menu_main menu_hunt menu_options menu_more menu_help menu_about menu_shop loading hunt menu_privacy privacy_terms privacy_policy`.

| `e.` | Type | Access | |
|---|---|---|---|
| `from` | `string` | read | the previous stage (game.stage names) |
| `to` | `string` | read | the new stage |

## new_hunt

```lua
on("new_hunt", function(e) ... end)
```

**When:** A hunt is being set up, before the game places its creatures.

Every creature handle of the previous hunt becomes invalid here. The game's own creatures then fire `spawn` before `hunt_start`.

## hunt_start

```lua
on("hunt_start", function(e) ... end)
```

**When:** The first frame of a hunt (the hunter is on the map).

World setup goes here: spawn creatures, change rules, open your HUD.

```lua
on("hunt_start", function()
  for i = 1, 3 do world.spawnNear("velociraptor", 2000 + i * 300) end
end)
```

## hunt_end

```lua
on("hunt_end", function(e) ... end)
```

**When:** The hunt is over (back to the menus).

## spawn

```lua
on("spawn", function(e) ... end)
```

**When:** A creature was added: by the game's hunt setup, a mod, or the world API.

Change its stats right away (scale, health, team) or give it data. During the game's hunt setup (before `hunt_start`) `world.spawn` returns nil; `c:kill()` / `c:remove()` inside this handler happen at the next frame.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the new creature |

```lua
on("spawn", function(e)
  if e.creature.species == "trex" then e.creature.scale = e.creature.scale * 1.5 end
end)
```

## shot

```lua
on("shot", function(e) ... end)
```

**When:** The hunter fired.

| `e.` | Type | Access | |
|---|---|---|---|
| `weapon` | `integer` | read | the weapon slot (0 = the first weapon of the hunt) |

## hit

```lua
on("hit", function(e) ... end)
```

**When:** A shot of the hunter hit a creature.

Every creature has the game's own health (a T-Rex has 1024).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature hit |
| `weapon` | `integer` | read | the weapon slot |
| `damage` | `number` | read / write | the damage the game will apply; change it |

**`e.cancelled = true`:** no damage at all

```lua
on("hit", function(e)
  if e.creature.species == "trex" then e.damage = e.damage * 0.5 end  -- tougher T-Rex
end)
```

## creature_damage

```lua
on("creature_damage", function(e) ... end)
```

**When:** A creature hurt another one (creature fights: world.fights).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the victim |
| `attacker` | `Creature` | read | the attacker |
| `damage` | `number` | read / write | the damage; change it |

**`e.cancelled = true`:** no damage

## kill

```lua
on("kill", function(e) ... end)
```

**When:** A creature died.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the dead creature (still valid: its body) |
| `killer` | `Creature` \| `nil` | read | the creature that killed it, nil otherwise |
| `byHunter` | `boolean` | read | true when the hunter's shot killed it |

```lua
on("kill", function(e)
  if e.byHunter then kills = kills + 1 end
end)
```

## player_death

```lua
on("player_death", function(e) ... end)
```

**When:** The hunter is about to die.

| `e.` | Type | Access | |
|---|---|---|---|
| `killer` | `Creature` \| `nil` | read | the creature attacking him, nil for drowning / poisonous fog |
| `cause` | `string` | read | "creature" or "environment" |

**`e.cancelled = true`:** the hunter lives: the creature's attack misses; after drowning or fog his health is full again

```lua
-- three lives
local lives = 3
on("player_death", function(e)
  if lives > 0 then lives = lives - 1; e.cancelled = true; game.message(lives .. " lives left") end
end)
```

## creature_ai

```lua
on("creature_ai", function(e) ... end)
```

**When:** Every frame, for every creature, before its AI runs.

For per-frame control of particular creatures. This runs very often (hundreds of creatures x 60 frames), so return quickly for creatures you do not care about. To take a creature over for good, `c.ai = false` is cheaper.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature |

**`e.cancelled = true`:** its AI does not run this frame (you move and animate it: c:move, c:animate)

## creature_after_ai

```lua
on("creature_after_ai", function(e) ... end)
```

**When:** Every frame, for every creature, after its AI (and the world API's fights / possession) ran.

Correct or hold what its AI did (positions, animations).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature |

## key

```lua
on("key", function(e) ... end)
```

**When:** A key went down or up (menus and hunts; not while the mod menu or the console is open).

F1, F9 and `` ` `` are taken by the mod menu, reload and the console. `keys.bind` is the easy way to react to one key. Esc comes here first, then as the `back` event.

| `e.` | Type | Access | |
|---|---|---|---|
| `key` | `string` | read | the key name, e.g. "G", "Space", "F5" (see Keys) |
| `scancode` | `integer` | read | the SDL scancode |
| `down` | `boolean` | read | true when pressed, false when released |

**`e.cancelled = true`:** (key down) the game does not see the key

## back

```lua
on("back", function(e) ... end)
```

**When:** Esc was pressed: the game's back key (menus: back; hunt: the menu opens, or closes when it is open).

Close your own window first, or give Esc a new job. Without a cancel the game does what it always does.

| `e.` | Type | Access | |
|---|---|---|---|
| `menuOpen` | `boolean` | read | whether the hunt's menu is open |

**`e.cancelled = true`:** the game does not see it

```lua
-- Esc closes the shop window before it opens the game's menu
on("back", function(e)
  if shopOpen then
    shopOpen = false
    e.cancelled = true
  end
end)
```

## draw

```lua
on("draw", function(e) ... end)
```

**When:** Every frame while some mod listens, inside the UI frame.

The only place (besides ui.panel functions) where `draw.*` and `ui.window` work.

| `e.` | Type | Access | |
|---|---|---|---|
| `width` | `number` | read | the window width in UI units |
| `height` | `number` | read | the window height |

```lua
on("draw", function(e)
  draw.text(e.width / 2, 20, "Wave " .. wave, "yellow", 28, "center")
end)
```

## notice

```lua
on("notice", function(e) ... end)
```

**When:** A creature notices the hunter: it sees him, smells him, or hears a noise he made.

Stealth mods start here. The strength of each sense per creature is `c.sight`, `c.smell`, `c.hearing`.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature |
| `sense` | `string` | read | "sight", "smell" or "hearing" |

**`e.cancelled = true`:** it does not notice him (this time)

```lua
-- raptors are blind: only smell and hearing give the hunter away
on("notice", function(e)
  if e.creature.species == "velociraptor" and e.sense == "sight" then e.cancelled = true end
end)
```

## noise

```lua
on("noise", function(e) ... end)
```

**When:** The hunter made a noise creatures can hear (a shot).

| `e.` | Type | Access | |
|---|---|---|---|
| `x` | `number` | read | where |
| `y` | `number` | read |  |
| `z` | `number` | read |  |
| `radius` | `number` | read / write | how far it carries; change it |

**`e.cancelled = true`:** nobody hears it

```lua
on("noise", function(e) e.radius = e.radius * 0.3 end)  -- silencers for everyone
```

## trophy

```lua
on("trophy", function(e) ... end)
```

**When:** The hunter took a trophy (the drop ship picks the creature up).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature |
| `points` | `integer` | read / write | points (= credits) it gives; change them |

```lua
on("trophy", function(e)
  if e.creature.scale > 1.2 then e.points = e.points * 2 end  -- big ones pay double
end)
```

## call

```lua
on("call", function(e) ... end)
```

**When:** The hunter used the call (decoy).

| `e.` | Type | Access | |
|---|---|---|---|
| `species` | `string` | read | the species the call imitates |

**`e.cancelled = true`:** no call

## weapon_change

```lua
on("weapon_change", function(e) ... end)
```

**When:** The hunter changes weapons.

| `e.` | Type | Access | |
|---|---|---|---|
| `from` | `integer` | read | the slot in hand (-1 = none) |
| `to` | `integer` | read | the slot he takes |

**`e.cancelled = true`:** he keeps what he has

```lua
-- pistols only
on("weapon_change", function(e) if e.to ~= 0 then e.cancelled = true end end)
```

## player_damage

```lua
on("player_damage", function(e) ... end)
```

**When:** The hunter loses health to poisonous fog or drowning (every frame it goes on).

Creatures' attacks do not hurt gradually: they kill (see `player_death`).

| `e.` | Type | Access | |
|---|---|---|---|
| `amount` | `number` | read / write | health lost this frame; change it |
| `cause` | `string` | read | "fog" or "drowning" |

**`e.cancelled = true`:** no damage this frame

## mouse

```lua
on("mouse", function(e) ... end)
```

**When:** A mouse button went down or up, or the wheel turned (not while the mod menu or the console is open).

In a hunt the left button fires and the right one holds the binoculars.

| `e.` | Type | Access | |
|---|---|---|---|
| `button` | `string` | read | "left", "right", "middle", "x1", "x2" or "wheel" |
| `down` | `boolean` | read | pressed (buttons) |
| `x` | `number` | read |  |
| `y` | `number` | read |  |
| `wheel` | `number` | read | wheel steps (+ away from you) |

**`e.cancelled = true`:** (press / wheel) the game does not see it

## net_joined

```lua
on("net_joined", function(e) ... end)
```

**When:** A player joined the session (see Multiplayer).

| `e.` | Type | Access | |
|---|---|---|---|
| `peer` | `integer` | read | their id |
| `playerName` | `string` | read |  |

## net_left

```lua
on("net_left", function(e) ... end)
```

**When:** A player left the session.

| `e.` | Type | Access | |
|---|---|---|---|
| `peer` | `integer` | read |  |
| `reason` | `string` | read |  |

## net_message

```lua
on("net_message", function(e) ... end)
```

**When:** A message from another game arrived (every topic; net.on(topic, fn) for one).

| `e.` | Type | Access | |
|---|---|---|---|
| `from` | `integer` | read | the sender's id |
| `topic` | `string` | read |  |
| `data` | `any` | read | string, number, boolean or table |
| `reliable` | `boolean` | read |  |

## net_consent

```lua
on("net_consent", function(e) ... end)
```

**When:** The player answered a mod's net.request, or changed a permission in the Network tab.

| `e.` | Type | Access | |
|---|---|---|---|
| `mod` | `string` | read | the mod's id |
| `allowed` | `boolean` | read |  |

## setting

```lua
on("setting", function(e) ... end)
```

**When:** A player changed a setting of some mod in the mod menu.

| `e.` | Type | Access | |
|---|---|---|---|
| `mod` | `string` | read | the mod's id |
| `key` | `string` | read | the setting |
| `value` | `any` | read | its new value |

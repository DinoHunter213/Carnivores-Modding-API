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
| [`hunt_end`](#hunt_end) | The hunt is over (back to the menus, or **Again**: then before `new_hunt`). |  |
| [`spawn`](#spawn) | A creature was added: by the game's hunt setup, a mod, or the world API. |  |
| [`shot`](#shot) | The hunter fired. |  |
| [`hit`](#hit) | A shot of the hunter hit a creature. | yes |
| [`creature_damage`](#creature_damage) | A creature hurt another one (creature fights: world.fights). | yes |
| [`kill`](#kill) | A creature died. |  |
| [`player_death`](#player_death) | The hunter is about to die. | yes |
| [`creature_ai`](#creature_ai) | Every frame, for every creature, before its AI runs. | yes |
| [`creature_after_ai`](#creature_after_ai) | Every frame, for every creature, after its AI (and the world API's fights / possession) ran. |  |
| [`key`](#key) | A key or a game controller's button went down or up (menus and hunts; not while the mod menu or the console is open). | yes |
| [`back`](#back) | Esc was pressed: the game's back key (menus: back; hunt: the menu opens, or closes when it is open). | yes |
| [`draw`](#draw) | Every frame while some mod listens, inside the UI frame. |  |
| [`notice`](#notice) | A creature notices the hunter: it sees him, smells him, or hears a noise he made. | yes |
| [`noise`](#noise) | The hunter made a noise creatures can hear (a shot). | yes |
| [`trophy`](#trophy) | The hunter took a trophy (the drop ship picks the creature up). |  |
| [`call`](#call) | The hunter used the call (decoy). | yes |
| [`weapon_change`](#weapon_change) | The hunter changes weapons. | yes |
| [`player_damage`](#player_damage) | The hunter loses health to poisonous fog or drowning (every frame it goes on). | yes |
| [`move`](#move) | The hunter walks: every frame of a hunt, before his steps (not while he swims or the game is paused). | yes |
| [`mouse`](#mouse) | A mouse button went down or up, or the wheel turned (not while the mod menu or the console is open). | yes |
| [`net_joined`](#net_joined) | A player joined the session (see Multiplayer). |  |
| [`net_left`](#net_left) | A player left the session. |  |
| [`net_message`](#net_message) | A message from another game arrived (every topic; net.on(topic, fn) for one). |  |
| [`net_consent`](#net_consent) | The player answered a mod's net.request, or changed a permission in the Network tab. |  |
| [`setting`](#setting) | A player changed a setting of some mod in the mod menu. |  |
| [`damage`](#damage) | A creature takes damage from any source: the hunter's shots, other creatures (fights, `c:attack`, `c:bite`) and scripts (`c:hurt`). The game has no falls or drowning for creatures. | yes |
| [`death`](#death) | A creature's death begins, whatever the cause (shots, fights, scripts, `world.killAll`): the frame after its health reached 0, before its death animation plays. |  |
| [`despawn`](#despawn) | A living creature leaves the world (`c:remove`, `world.removeAll`; the Brachiosaurus, which cannot die, on `c:kill`). |  |
| [`body_removed`](#body_removed) | A dead body leaves the world: the drop ship carried the trophy away, `world.clearBodies`, `c:remove` on a body, or the game took it (Survive's sinking bodies). |  |
| [`creature_attack`](#creature_attack) | A creature attacks: the hunter (its AI reached him: the game's attack, which kills at once) or another creature (a bite of the fights, `c:attack`, `c:bite`). | yes |
| [`creature_hunt`](#creature_hunt) | A creature starts hunting the hunter: its AI chases him (predators, Ice Age's charging animals, `c.mood = "hunt"`, the predator brain). | yes |
| [`creature_hunt_end`](#creature_hunt_end) | A creature stops hunting the hunter. |  |
| [`creature_flee`](#creature_flee) | A creature that is no predator starts running from the hunter (its fear timer runs and its way leads away from him), or any creature after `c.mood = "flee"`. | yes |
| [`creature_flee_end`](#creature_flee_end) | A creature stops running from the hunter. |  |
| [`equipment`](#equipment) | The hunter uses his equipment: the binoculars go up or down, the map (with the radar, when he has it) opens or closes. The call has its own event (`call`); cover scent and camouflage work by themselves (`player.scent`, `player.camouflage`). | yes |
| [`request`](#request) | The hunter asks for a resupply (the drop ship brings ammunition), a relocation (to the point chosen on the map) or the evacuation (the hunt ends). | yes |
| [`arrive`](#arrive) | What the hunter asked for arrives: the supply bag landed, he picked it up, he was relocated, the evacuation ship takes him. |  |
| [`reload`](#reload) | The weapon in hand is about to reload (its magazine is empty and ammunition is left). | yes |
| [`menu_ready`](#menu_ready) | The game's menus exist (once per script load, right after the game has set them up; after F9 at once). |  |
| [`menu_action`](#menu_action) | The player pressed one of the game's menu buttons (before the game acts on it). | yes |
| [`menu_select`](#menu_select) | The player picks a map, species or weapon cell in the hunt menu (before the game does). | yes |
| [`menu_open`](#menu_open) | A page was opened. |  |
| [`menu_close`](#menu_close) | A page was closed. |  |
| [`gui`](#gui) | Every frame while some mod listens, inside the game's own GUI pass (menus and the hunt's HUD). |  |
| [`zone_enter`](#zone_enter) | The hunter, or a creature the zone tracks (`creatures` in its definition), entered a zone. |  |
| [`zone_leave`](#zone_leave) | The hunter, or a creature the zone tracks, left a zone. |  |
| [`spawn_planned`](#spawn_planned) | Before creatures are placed: the game's own placement (`source` "game"), a population's ("population", "respawn", "script"). | yes |
| [`population_changed`](#population_changed) | The number of a population's living creatures changed. |  |
| [`group_alert`](#group_alert) | A member noticed danger and the group reacts (shared alertness), or `g:alert()`. |  |
| [`group_flee`](#group_flee) | A group starts to flee together. |  |
| [`group_regroup`](#group_regroup) | A group waits for members that were left behind. |  |
| [`group_hunt`](#group_hunt) | A pack starts to hunt (it noticed the hunter, found prey, or `g:hunt()`). |  |
| [`group_attack`](#group_attack) | A pack member's turn to attack begins. |  |
| [`group_kill`](#group_kill) | A pack killed its prey (then it stays at the kill for `feedTime`). |  |
| [`group_calm`](#group_calm) | A group's flight or hunt is over. |  |
| [`group_home`](#group_home) | A group starts to walk back to its territory. |  |
| [`lightning`](#lightning) | Lightning strikes: a random strike of `weather.lightning`, or `weather.strike`. | yes |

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

World setup goes here: spawn creatures, change rules, open your HUD. A hunt begun with **Again** after the last one also starts here (since 2.5.0; older games send only `new_hunt` for it: a mod for them can start its hunt on the first `frame` after `new_hunt` when no `hunt_start` came).

```lua
on("hunt_start", function()
  for i = 1, 3 do world.spawnNear("velociraptor", 2000 + i * 300) end
end)
```

## hunt_end

```lua
on("hunt_end", function(e) ... end)
```

**When:** The hunt is over (back to the menus, or **Again**: then before `new_hunt`).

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

Every creature has the game's own health (a T-Rex has 1024). `damage` fires after it for the same shot (after `c.armor`).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature hit |
| `weapon` | `integer` | read | the weapon slot |
| `damage` | `number` | read / write | the damage the game will apply; change it |
| `mortal` | `boolean` \| `nil` | read | true when the shot hit a deadly spot: `damage` is all its health (since API 3; before, those kills skipped this event) |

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

`damage` fires after it for the same bite.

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

Since API 3 `c:kill()`, `c.health = 0`, `c:hurt` and `c:die` fire it too (killer nil, or the attacker / the hunter they name). `death` fires for every death, whatever the cause.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the dead creature (still valid: its body) |
| `killer` | `Creature` \| `nil` | read | the creature that killed it, nil otherwise |
| `byHunter` | `boolean` | read | true when the hunter's shot killed it |
| `tranquilized` | `boolean` | read | the hunter's tranquilizer put it to sleep (since API 3) |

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

**When:** A key or a game controller's button went down or up (menus and hunts; not while the mod menu or the console is open).

F1, F9 and `` ` `` are taken by the mod menu, reload and the console. `keys.bind` is the easy way to react to one key. Esc comes here first, then as the `back` event.

| `e.` | Type | Access | |
|---|---|---|---|
| `key` | `string` | read | the key name, e.g. "G", "Space", "F5", or a controller's button, e.g. "Pad A", "Pad RT" (see Keys) |
| `scancode` | `integer` | read | the SDL scancode (a controller's button: 2000 + its SDL gamepad button, 2064 / 2065 the triggers) |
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

Stealth mods start here. The strength of each sense per creature is `c.sight`, `c.smell`, `c.hearing`. A tame creature (`c.tame`) never notices him. The generic brains (`c.brain = "predator"` ...) look for the hunter themselves and fire this event too.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature |
| `sense` | `string` | read | "sight", "smell" or "hearing" |
| `hunter` | `boolean` | read | always true: the one noticed is the hunter (since API 3) |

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

A creature's attack kills at once, unless a mod gives `creature_attack` a `damage`: then that bite comes here too (cause "creature").

| `e.` | Type | Access | |
|---|---|---|---|
| `amount` | `number` | read / write | health lost this frame; change it |
| `cause` | `string` | read | "fog", "drowning", or "creature" (a bite made non-lethal with `creature_attack`, since API 3) |

**`e.cancelled = true`:** no damage this frame

## move

```lua
on("move", function(e) ... end)
```

**When:** The hunter walks: every frame of a hunt, before his steps (not while he swims or the game is paused).

Cancel it and set `vx`, `vz` to walk the hunter yourself: momentum, friction, air control, ice, a jetpack. The game still moves him in its own steps, so trees, objects, slopes and the map's edge stop him as always; the next event's `vx`, `vz` are what he really moved. Without a cancel `vy` still counts (a jump of your own on any key). A Counter-Strike unit is about 4 of the game's (the hunter's eyes: 256 against 64).

| `e.` | Type | Access | |
|---|---|---|---|
| `dt` | `number` | read | seconds this step (the game's time: slow motion counts) |
| `forward` | `number` | read | the keys or the stick: -1 back to 1 forward (before the walk / run scale) |
| `strafe` | `number` | read | -1 left to 1 right |
| `run` | `boolean` | read | the run key held (touch controls: always) |
| `jump` | `boolean` | read | jump was pressed this frame (the game jumped already if it could: see vy) |
| `onGround` | `boolean` | read | on the ground (or less than 16 units above it, not rising) |
| `inWater` | `boolean` | read | standing in water |
| `height` | `number` | read | his feet above the ground, units (0 standing; running down a slope lifts him a little: a negative vy pulls him back down) |
| `yaw` | `number` | read | his heading, degrees |
| `fx` | `number` | read | forward on the ground: a unit vector (fx, fz) |
| `fz` | `number` | read |  |
| `rx` | `number` | read | right on the ground: a unit vector (rx, rz) |
| `rz` | `number` | read |  |
| `walkSpeed` | `number` | read | the game's top walking speed now, units/s (700; less with the weapon up) |
| `vx` | `number` | read / write | his velocity in the world, units/s: what he really moved last frame (walls, trees and slopes count); with the event cancelled, the velocity he moves with |
| `vz` | `number` | read / write |  |
| `vy` | `number` | read / write | his vertical speed (+ up); set it to jump or to stop a fall. Gravity (`player.gravity`) then pulls him as always |

**`e.cancelled = true`:** his walking: he moves with `vx`, `vz` instead

```lua
-- ice: he keeps sliding, the keys only push a little
on("move", function(e)
  e.vx = e.vx * 0.99 + (e.fx * e.forward + e.rx * e.strafe) * 600 * e.dt
  e.vz = e.vz * 0.99 + (e.fz * e.forward + e.rz * e.strafe) * 600 * e.dt
  e.cancelled = true
end)
```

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

## damage

```lua
on("damage", function(e) ... end)
```

**When:** A creature takes damage from any source: the hunter's shots, other creatures (fights, `c:attack`, `c:bite`) and scripts (`c:hurt`). The game has no falls or drowning for creatures.

Fires after `hit` / `creature_damage` for the same damage. Health is the game's own (a T-Rex has 1024).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature hurt |
| `amount` | `number` | read / write | the damage it will take, after `c.armor`; change it |
| `source` | `string` | read | "hunter", "creature" or "script" |
| `attacker` | `Creature` \| `nil` | read | the creature dealing it |
| `weapon` | `integer` \| `nil` | read | the hunter's weapon slot |

**`e.cancelled = true`:** no damage

```lua
-- the boss takes a quarter of every damage, whoever deals it
on("damage", function(e)
  if e.creature.data.boss then e.amount = e.amount / 4 end
end)
```

## death

```lua
on("death", function(e) ... end)
```

**When:** A creature's death begins, whatever the cause (shots, fights, scripts, `world.killAll`): the frame after its health reached 0, before its death animation plays.

`kill` fires at the killing blow (shots, fights, scripts); `death` once for every death. It comes the frame after the health reached 0: a check that runs every frame ("is the whole team dead?" from `c.alive` or `c.health`) can see the last creature dead before its `death` event has fired; count deaths in the event, or check again in it.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the dead creature (its body) |
| `killer` | `Creature` \| `nil` | read | the creature that killed it |
| `byHunter` | `boolean` | read | the hunter killed it |
| `cause` | `string` | read | "hunter", "creature", "other" (a script, the world API) or "unknown" |

## despawn

```lua
on("despawn", function(e) ... end)
```

**When:** A living creature leaves the world (`c:remove`, `world.removeAll`; the Brachiosaurus, which cannot die, on `c:kill`).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the creature, still valid during the event |
| `reason` | `string` | read | "script" or "nodeath" |

## body_removed

```lua
on("body_removed", function(e) ... end)
```

**When:** A dead body leaves the world: the drop ship carried the trophy away, `world.clearBodies`, `c:remove` on a body, or the game took it (Survive's sinking bodies).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the body, still valid during the event |
| `reason` | `string` | read | "ship", "clear", "script" or "game" |

## creature_attack

```lua
on("creature_attack", function(e) ... end)
```

**When:** A creature attacks: the hunter (its AI reached him: the game's attack, which kills at once) or another creature (a bite of the fights, `c:attack`, `c:bite`).

Not fired in god mode, while the player possesses a creature, for a tame creature or one with `c.canKillHunter = false` (their attacks miss anyway).

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the attacker |
| `target` | `Creature` \| `nil` | read | the creature attacked; nil when it is the hunter |
| `hunter` | `boolean` | read | the hunter is attacked |
| `damage` | `number` \| `nil` | read / write | the hunter only: nil = the game's kill; set a number and the bite takes that much health instead (he dies only when it is all he has left; `player_death` can still save him) |

**`e.cancelled = true`:** it misses: no kill, no bite damage (its attack animation still plays)

```lua
-- creatures bite instead of killing: 25 health a bite
on("creature_attack", function(e)
  if e.hunter then e.damage = 25 end
end)
```

## creature_hunt

```lua
on("creature_hunt", function(e) ... end)
```

**When:** A creature starts hunting the hunter: its AI chases him (predators, Ice Age's charging animals, `c.mood = "hunt"`, the predator brain).

Checked after every creature's AI, while some mod listens to one of the hunt / flee events.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read | the hunter's hunter |
| `cause` | `string` | read | what alarmed it: "sight", "smell", "hearing", "shot", "hurt", "attack", "near", "script" or "unknown" |
| `distance` | `number` | read | to the hunter |

**`e.cancelled = true`:** it calms down this time (its AI may notice him again later)

```lua
on("creature_hunt", function(e)
  game.message(e.creature.name .. " is coming for you (" .. e.cause .. ")", 3, "red")
end)
```

## creature_hunt_end

```lua
on("creature_hunt_end", function(e) ... end)
```

**When:** A creature stops hunting the hunter.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read |  |
| `reason` | `string` | read | "calm" (it gave up, was calmed or tamed), "died" or "hunter_dead" |
| `distance` | `number` | read | to the hunter |

## creature_flee

```lua
on("creature_flee", function(e) ... end)
```

**When:** A creature that is no predator starts running from the hunter (its fear timer runs and its way leads away from him), or any creature after `c.mood = "flee"`.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read |  |
| `cause` | `string` | read | what alarmed it (as creature_hunt) |
| `distance` | `number` | read | to the hunter |

**`e.cancelled = true`:** it calms down this time

## creature_flee_end

```lua
on("creature_flee_end", function(e) ... end)
```

**When:** A creature stops running from the hunter.

| `e.` | Type | Access | |
|---|---|---|---|
| `creature` | `Creature` | read |  |
| `reason` | `string` | read | "calm", "died" or "hunter_dead" |
| `distance` | `number` | read | to the hunter |

## equipment

```lua
on("equipment", function(e) ... end)
```

**When:** The hunter uses his equipment: the binoculars go up or down, the map (with the radar, when he has it) opens or closes. The call has its own event (`call`); cover scent and camouflage work by themselves (`player.scent`, `player.camouflage`).

| `e.` | Type | Access | |
|---|---|---|---|
| `item` | `string` | read | "binoculars" or "map" |
| `on` | `boolean` | read | going up / opening |
| `radar` | `boolean` \| `nil` | read | map: the radar shows the creatures |

**`e.cancelled = true`:** (on) the binoculars stay down / the map stays closed

```lua
-- hardcore: no binoculars
on("equipment", function(e) if e.item == "binoculars" then e.cancelled = true end end)
```

## request

```lua
on("request", function(e) ... end)
```

**When:** The hunter asks for a resupply (the drop ship brings ammunition), a relocation (to the point chosen on the map) or the evacuation (the hunt ends).

| `e.` | Type | Access | |
|---|---|---|---|
| `kind` | `string` | read | "resupply", "relocation" or "evacuation" |

**`e.cancelled = true`:** nothing is requested (no resupply or relocation is used up)

```lua
-- no leaving before the boss is dead
on("request", function(e)
  if e.kind == "evacuation" and bossAlive then
    e.cancelled = true
    game.message("Not before the T-Rex is dead!")
  end
end)
```

## arrive

```lua
on("arrive", function(e) ... end)
```

**When:** What the hunter asked for arrives: the supply bag landed, he picked it up, he was relocated, the evacuation ship takes him.

| `e.` | Type | Access | |
|---|---|---|---|
| `kind` | `string` | read | "resupply" (the bag landed), "pickup" (he took it: ammunition refilled), "relocation" or "evacuation" (the hunt ends) |

## reload

```lua
on("reload", function(e) ... end)
```

**When:** The weapon in hand is about to reload (its magazine is empty and ammunition is left).

| `e.` | Type | Access | |
|---|---|---|---|
| `weapon` | `integer` | read | the weapon slot |
| `rounds` | `integer` | read | rounds it will load |
| `ammo` | `integer` | read | ammunition left |

**`e.cancelled = true`:** not now: it stays empty and asks again next frame (a manual-reload mod lets it through later)

## menu_ready

```lua
on("menu_ready", function(e) ... end)
```

**When:** The game's menus exist (once per script load, right after the game has set them up; after F9 at once).

The place to measure: sprite and text sizes, the screen, the game's buttons (`menu.buttons`).

| `e.` | Type | Access | |
|---|---|---|---|
| `width` | `number` | read | the screen in game units |
| `height` | `number` | read |  |

## menu_action

```lua
on("menu_action", function(e) ... end)
```

**When:** The player pressed one of the game's menu buttons (before the game acts on it).

Not for your own buttons (they call their function).

| `e.` | Type | Access | |
|---|---|---|---|
| `menu` | `string` | read | main, more, hunt_area, hunt_species, hunt_weapon or game |
| `button` | `string` | read | its name (see the menu page), or an added equipment item's id |

**`e.cancelled = true`:** the game does not see the press

```lua
-- no Survive mode in this mod
on("menu_action", function(e)
  if e.menu == "main" and e.button == "survive" then
    game.message("Not in this mod")
    e.cancelled = true
  end
end)
```

## menu_select

```lua
on("menu_select", function(e) ... end)
```

**When:** The player picks a map, species or weapon cell in the hunt menu (before the game does).

| `e.` | Type | Access | |
|---|---|---|---|
| `menu` | `string` | read | hunt_area, hunt_species or hunt_weapon |
| `kind` | `string` | read | "map", "species" or "weapon" |
| `id` | `string` | read | its content id |
| `index` | `integer` | read | its cell (1 = the first) |
| `selected` | `boolean` | read | whether it is going to be chosen (false: un-chosen) |

**`e.cancelled = true`:** the cell stays as it is

## menu_open

```lua
on("menu_open", function(e) ... end)
```

**When:** A page was opened.

| `e.` | Type | Access | |
|---|---|---|---|
| `page` | `string` | read | its id |

## menu_close

```lua
on("menu_close", function(e) ... end)
```

**When:** A page was closed.

| `e.` | Type | Access | |
|---|---|---|---|
| `page` | `string` | read | its id |

## gui

```lua
on("gui", function(e) ... end)
```

**When:** Every frame while some mod listens, inside the game's own GUI pass (menus and the hunt's HUD).

Here `draw.sprite`, `draw.text` (with the game's fonts), `draw.fillRect`, `draw.rect` and `draw.line` draw with the game's renderer in game units (y from the top): under the game's popups and the mods' windows, over its menus (layer 1500; the game's buttons are 1000, popups 2000, pages 2900 and up).

| `e.` | Type | Access | |
|---|---|---|---|
| `menu` | `string` \| `nil` | read | the menu shown (as menu.current) |
| `page` | `string` \| `nil` | read | the open page |
| `width` | `number` | read | the screen in game units |
| `height` | `number` | read |  |

```lua
on("gui", function(e)
  if e.menu == "main" then
    draw.sprite("icon_radar", 10, 10)
    draw.text(40, 12, "Modded", "#ffe020", nil, "left", "ccra14")
  end
end)
```

## zone_enter

```lua
on("zone_enter", function(e) ... end)
```

**When:** The hunter, or a creature the zone tracks (`creatures` in its definition), entered a zone.

Checked every frame on this hunt's map. A creature that dies inside leaves without an event.

| `e.` | Type | Access | |
|---|---|---|---|
| `zone` | `Zone` | read | the zone |
| `creature` | `Creature?` | read | the creature (nil: the hunter) |
| `hunter` | `boolean` | read | the hunter crossed the edge |

```lua
on("zone_enter", function(e)
  if e.hunter and e.zone.name == "nest" then game.message("Raptor nest!") end
end)
```

## zone_leave

```lua
on("zone_leave", function(e) ... end)
```

**When:** The hunter, or a creature the zone tracks, left a zone.

| `e.` | Type | Access | |
|---|---|---|---|
| `zone` | `Zone` | read | the zone |
| `creature` | `Creature?` | read | the creature (nil: the hunter) |
| `hunter` | `boolean` | read | the hunter crossed the edge |

## spawn_planned

```lua
on("spawn_planned", function(e) ... end)
```

**When:** Before creatures are placed: the game's own placement (`source` "game"), a population's ("population", "respawn", "script").

During the hunt setup (before `hunt_start`) the hunter's position is not available to scripts.

| `e.` | Type | Access | |
|---|---|---|---|
| `species` | `string` | read / write | the species id (set another loaded species to change it) |
| `count` | `integer` | read / write | how many (a group placed together) |
| `x` | `number?` | read / write | where (nil for the game's own: it looks for a place itself; set x and z to choose) |
| `z` | `number?` | read / write |  |
| `source` | `string` | read | "game", "population", "respawn" or "script" |
| `rule` | `string?` | read | the population's id |
| `group` | `string?` | read | "herd", "pack" or "group" when they become one |
| `nearPlayer` | `boolean` | read | the game's own: its "near the hunter" placement |

**`e.cancelled = true`:** nothing is placed

```lua
on("spawn_planned", function(e)
  if e.source == "game" and e.species == "trex" then e.cancelled = true end   -- no T-Rex this time
end)
```

## population_changed

```lua
on("population_changed", function(e) ... end)
```

**When:** The number of a population's living creatures changed.

| `e.` | Type | Access | |
|---|---|---|---|
| `rule` | `string` | read | the population's id |
| `species` | `string` | read | its species |
| `count` | `integer` | read | how many live now |
| `change` | `integer` | read | + placed, - died or removed |
| `reason` | `string` | read | "spawn", "respawn", "death" or "removed" |
| `creature` | `Creature?` | read | the one that died |

## group_alert

```lua
on("group_alert", function(e) ... end)
```

**When:** A member noticed danger and the group reacts (shared alertness), or `g:alert()`.

Then a herd flees (`group_flee`), a pack hunts the hunter (`group_hunt`), other groups alert each member.

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |
| `creature` | `Creature` | read | the member that noticed it |
| `threat` | `Creature?` | read | the creature it noticed (nil: the hunter) |
| `hunter` | `boolean` | read | the hunter is the danger |
| `cause` | `string` | read | "hunter", "creature", "death" (a member died) or "script" |

## group_flee

```lua
on("group_flee", function(e) ... end)
```

**When:** A group starts to flee together.

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |
| `from` | `Creature?` | read | what it flees from (nil: the hunter) |
| `hunter` | `boolean` | read |  |
| `x` | `number` | read | where it runs to |
| `z` | `number` | read |  |

## group_regroup

```lua
on("group_regroup", function(e) ... end)
```

**When:** A group waits for members that were left behind.

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |
| `creature` | `Creature` | read | the leader |
| `distance` | `number` | read | the farthest member |
| `cause` | `string` | read | "split" |

## group_hunt

```lua
on("group_hunt", function(e) ... end)
```

**When:** A pack starts to hunt (it noticed the hunter, found prey, or `g:hunt()`).

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |
| `target` | `Creature?` | read | its prey (nil: the hunter) |
| `hunter` | `boolean` | read |  |

## group_attack

```lua
on("group_attack", function(e) ... end)
```

**When:** A pack member's turn to attack begins.

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |
| `creature` | `Creature` | read | the attacker |
| `target` | `Creature?` | read | the prey (nil: the hunter) |
| `hunter` | `boolean` | read |  |

## group_kill

```lua
on("group_kill", function(e) ... end)
```

**When:** A pack killed its prey (then it stays at the kill for `feedTime`).

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |
| `creature` | `Creature` | read | the prey |
| `killer` | `Creature?` | read | the member that killed it |

## group_calm

```lua
on("group_calm", function(e) ... end)
```

**When:** A group's flight or hunt is over.

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |

## group_home

```lua
on("group_home", function(e) ... end)
```

**When:** A group starts to walk back to its territory.

| `e.` | Type | Access | |
|---|---|---|---|
| `group` | `Group` | read | the group |
| `creature` | `Creature` | read | the leader |
| `x` | `number` | read | where it goes |
| `z` | `number` | read |  |
| `distance` | `number` | read |  |

## lightning

```lua
on("lightning", function(e) ... end)
```

**When:** Lightning strikes: a random strike of `weather.lightning`, or `weather.strike`.

Before the flash. A strike made in a lightning handler gets no event of its own.

| `e.` | Type | Access | |
|---|---|---|---|
| `x` | `number` | read | where it strikes |
| `z` | `number` | read |  |
| `distance` | `number` | read | from the hunter, in units (128 = 1 m) |
| `delay` | `number` | read | seconds until its thunder |
| `scripted` | `boolean` | read | it comes from weather.strike |

**`e.cancelled = true`:** no flash, no bolt, no thunder

```lua
on("lightning", function(e)
  if e.distance < 30000 then game.message("That was close!") end
end)
```

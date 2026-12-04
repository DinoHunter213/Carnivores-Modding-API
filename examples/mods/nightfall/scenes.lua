-- Nightfall: the scenes. main.lua requires this module and calls scenes.setup(ctx) once; the Caller's brain calls
-- scenes.claim(c) when it reaches the hunter. Three scenes, each the hunter's own view moved by the script (his
-- position, heading and pitch), the HUD hidden, letterbox bars and fades from main.lua (ctx):
--
--   the drop-off  (every Nightfall hunt, 11 s; Enter or Space skips, a phone has a SKIP button) black, the drop ship
--                 loud overhead; it climbs away and its sound fades; the picture comes up on the dark sky where it
--                 went, its lights shrinking; the title; his view sinks to the jungle; the radio; his first thought
--   the pickup    after dawn: the radio sends him to the landing zone, his thoughts point the way. At the landing zone,
--                 with the beacons on and once the pickup is due (2 minutes after dawn on a 12-minute night): the
--                 ship comes in loud over him, his view lifts to it, "You made it.", and the game's own evacuation
--                 (player.evacuate) ends the hunt with the results
--   the end       the Caller reached him (claim): he is knocked down and dragged backwards into the dark with it over
--                 him, the picture darkens to black, then the game's own attack (c:attackHunter) kills him: the hunt
--                 ends with the Caller as his killer
--
-- The ship is heard (the game's own drop ship sounds, played where it flies) and seen as its lights only (drawn
-- where it is on the screen).

local scenes = {}
local ctx

local M = 128                          -- units per metre
local DEBUG = false                    -- print each step of a scene (tests)
local function log(fmt, ...) if DEBUG then print(("scenes: " .. fmt):format(...)) end end

local abs, min, max, sqrt, sin, deg, atan = math.abs, math.min, math.max, math.sqrt, math.sin, math.deg, math.atan
local function clamp(v, a, b) return v < a and a or (v > b and b or v) end
local function lerp(a, b, k) return a + (b - a) * k end
local function smooth(a, b, t)         -- 0 before a, 1 after b, an S-curve between
  local k = clamp((t - a) / (b - a), 0, 1)
  return k * k * (3 - 2 * k)
end
local function wrap(a) return (a + 540) % 360 - 180 end                -- an angle as -180 .. 180
local function toward(a, b, k) return a + wrap(b - a) * min(1, k) end  -- a heading eased toward another

-- the game's drop ship: its engine (a loop, played again and again where the ship is), its whine while it hovers, the
-- thrust when it sets off, its winch
local ENGINE, WHINE, THRUST = "ship2a_sound_0.wav", "ship2a_sound_1.wav", "ship2a_sound_2.wav"
local WINCH, LATCH = "ship2a_sound_4.wav", "ship2a_sound_5.wav"
local SHIP_RANGE, WHINE_RANGE = 48000, 16000   -- full within a fifth of it (75 m, 25 m), silent beyond (375 m, 125 m)

-- ---------------------------------------------------------------------------------------------------------------
-- the scene's state, and what every scene does: the HUD away, the game's keys and the mouse held off, a clock that
-- stops while the game is paused

local scene                            -- the scene playing: {kind = "intro" | "pickup" | "end", t = seconds, ...}
local ship                             -- the drop ship while a scene has it: {x, y, z, heading, engine, lights, humAt}
local fade = {v = 0, to = 0, speed = 1}   -- main.lua's fade to black, followed here (the ship's lights dim with it)

local function fadeTo(k, seconds)
  ctx.fadeTo(k, seconds)
  fade.to, fade.speed = k, 1 / max(0.01, seconds or 0)
end

local hidden = {}                      -- the HUD's parts this module hid
local function hideHud()
  for _, e in ipairs(hud.elements()) do
    local name = e.name or e[1]
    if name and hud.shown(name) then
      hud.hide(name)
      hidden[#hidden + 1] = name
    end
  end
end
local function showHud()
  for _, name in ipairs(hidden) do hud.show(name) end
  hidden = {}
end

-- the game's keys that do something (jump, fire, weapons, the map ...) do nothing while a scene plays
local held = {}
local ACTIONS = {"jump", "fire", "zoom", "binoculars", "weapon", "map", "call", "resupply", "slot1", "slot2", "slot3",
                 "slot4", "slot5", "slot6", "slot7", "slot8", "slot9"}
local function holdKeys()
  held = {}
  for _, action in ipairs(ACTIONS) do
    local a, b = keys.binding(action)
    if a then held[a] = true end
    if b then held[b] = true end
  end
end

local function cue(s, name, at)        -- true once, the first frame the scene's clock is past `at`
  if s.done[name] or s.t < at then return false end
  s.done[name] = true
  log("%s %s at %.2f s", s.kind, name, s.t)
  return true
end

local function begin(kind)
  scene = {kind = kind, t = 0, done = {}}
  ctx.lock(true)
  hideHud()
  holdKeys()
  return scene
end

local function finish()
  scene, ship = nil, nil
  ctx.lock(false)
  showHud()
end

-- ---------------------------------------------------------------------------------------------------------------
-- the ship: its engine where it flies; its lights on the screen (a white strobe under it, red and green at its wing
-- tips), smaller and fainter with distance, gone in the fog

local function shipSounds()
  local now = scene and scene.t or 0
  if ship.engine > 0.02 and now >= ship.humAt then
    if not sound.playAt(ENGINE, ship.x, ship.y, ship.z, ship.engine, SHIP_RANGE) then log("no sound %s", ENGINE) end
    ship.humAt = now + 0.3
  end
end

local function shipAt(file, volume, range)
  if not sound.playAt(file, ship.x, ship.y, ship.z, volume, range or SHIP_RANGE) then log("no sound %s", file) end
end

local function rgba(rgb, a) return ("%s%02x"):format(rgb, math.floor(clamp(a, 0, 255))) end

local function drawLight(x, y, z, color, size, k)
  local sx, sy = game.project(x, y, z)
  if not sx then return end
  draw.fillCircle(sx, sy, size * 3.2, rgba(color, 34 * k))
  draw.fillCircle(sx, sy, size, rgba(color, 235 * k))
end

local function drawShip()
  local ex, ey, ez = player.eye()
  local d = sqrt((ship.x - ex) ^ 2 + (ship.y - ey) ^ 2 + (ship.z - ez) ^ 2)
  local k = ship.lights * (1 - fade.v) * clamp(1.2 - d / 42000, 0, 1)
  if k <= 0.01 then return end
  local size = clamp(6 * 3500 / max(d, 1), 1.3, 7)
  local t = scene and scene.t or 0
  local fx, fz = math.forward(ship.heading)
  local wx, wz = -fz * 700, fx * 700                     -- its wings, across its heading
  if t % 1.1 < 0.5 then drawLight(ship.x - wx, ship.y, ship.z - wz, "#ff3828", size, k) end   -- port: red
  if (t + 0.55) % 1.1 < 0.5 then drawLight(ship.x + wx, ship.y, ship.z + wz, "#40ff70", size, k) end   -- green
  if t % 1.6 < 0.09 then drawLight(ship.x, ship.y - 150, ship.z, "#f4f8ff", size * 1.5, k) end   -- the strobe
  drawLight(ship.x, ship.y - 120, ship.z, "#c8d4e8", size * 0.55, k * 0.6)                       -- its cabin
end

-- ---------------------------------------------------------------------------------------------------------------
-- 1. The drop-off. Black, bars: the ship hovers over him and leaves; the picture comes up on the sky where it went;
-- the title; his view sinks to the jungle; the radio; the bars go and his first thought comes.

local INTRO = {takeoff = 1.2, fadeIn = 2.4, title = 4.0, lower = 5.5, radio = 6.4, level = 10.2, bars = 10.0,
               out = 11.0}
local RADIO_DROP = "Drop-off confirmed. Pickup at dawn, 06:00. Keep your head down."
local FIRST_THOUGHT = "Just have to make it to dawn."
local skipKeys, skipButton = {}, nil

local function introEnd(skipped)
  local s = scene
  for _, id in ipairs(skipKeys) do events.off(id) end
  skipKeys = {}
  if skipButton then touch.remove(skipButton) skipButton = nil end
  if not s or s.kind ~= "intro" then return end
  log("intro over%s at %.2f s", skipped and " (skipped)" or "", s.t)
  if skipped then
    fadeTo(0, 0.4)
    ctx.barsTo(0, 0.5)
    player.setPitch(0)
    if not s.done.radio then ctx.radio(RADIO_DROP, 7) end
  end
  finish()
  timer.after(skipped and 1.2 or 0.6, function()
    if ctx.active() and player.alive() then ctx.think(FIRST_THOUGHT) end
  end)
end

function scenes.intro()
  local s = begin("intro")
  local x, _, z = player.pos()
  local ground = world.ground(x, z)
  s.yaw, s.track = player.yaw(), 62
  fadeTo(1, 0)
  ctx.barsTo(1, 0)
  -- the ship: right over him, off along the way he faces (a little to the side: its lights cross the view)
  local heading = s.yaw + 14
  local fx, fz = math.forward(heading)
  s.sx, s.sy, s.sz = x + fx * 300, ground + 20 * M, z + fz * 300
  ship = {x = s.sx, y = s.sy, z = s.sz, heading = heading, fx = fx, fz = fz, engine = 1, lights = 1, humAt = 0}
  player.setYaw(s.yaw)
  player.setPitch(s.track)
  -- skipping: Enter or Space (only now: the game keeps Space for jumping), a phone's SKIP button
  local function skip() if scene == s then introEnd(true) end end
  skipKeys = {keys.bind("Return", skip), keys.bind("Space", skip)}
  if touch.available() then skipButton = touch.button({label = "SKIP", onTap = skip}) end
end

local function introStep(s, dt)
  local t = s.t
  -- the ship: it hovers a moment, then climbs away and is gone (45 m/s after 3 s)
  local go = max(0, t - INTRO.takeoff)
  local dist = go < 3.2 and 0.5 * 1800 * go * go or 9216 + 5760 * (go - 3.2)
  ship.x, ship.z = s.sx + ship.fx * dist, s.sz + ship.fz * dist
  ship.y = s.sy + dist * 0.25
  ship.engine = 1 - smooth(7, 10.5, t)
  ship.lights = 1 - smooth(8.5, 10.5, t)
  shipSounds()
  if cue(s, "latch", 0.15) then sound.play(LATCH, 0.7) end        -- the winch lets go of him
  if cue(s, "thrust", INTRO.takeoff) then shipAt(THRUST, 1) end
  if cue(s, "fadeIn", INTRO.fadeIn) then fadeTo(0, 2.2) end
  if cue(s, "title", INTRO.title) then ctx.title("NIGHTFALL", "Manya Jungle, 21:00", 4.2) end
  if cue(s, "radio", INTRO.radio) then ctx.radio(RADIO_DROP, 7) end
  if cue(s, "breath", 9.6) then sound.play("nf_exhale.wav", 0.4) end   -- alone
  if cue(s, "bars", INTRO.bars) then ctx.barsTo(0, 1.2) end
  -- his view: up at the ship (it lags behind it), then down to the jungle at eye level
  local ex, ey, ez = player.eye()
  local h = sqrt((ship.x - ex) ^ 2 + (ship.z - ez) ^ 2)
  local elev = deg(atan(ship.y - ey, max(h, 1)))
  s.yaw = toward(s.yaw, math.yaw(ex, ez, ship.x, ship.z), dt * 1.2)
  s.track = s.track + (clamp(elev, 8, 70) - s.track) * min(1, dt * 1.1)
  player.setYaw(s.yaw)
  player.setPitch(lerp(s.track, 0, smooth(INTRO.lower, INTRO.level, t)))
  if t >= INTRO.out then introEnd(false) end
end

-- ---------------------------------------------------------------------------------------------------------------
-- 2. The pickup at dawn. The radio sends him to the landing zone; while he is far his thoughts say where it is. The
-- ship comes when it is due, he is there (30 m), the beacons are on and the Caller is not on him.

local LZ_NEAR = 30 * M
local HINT_EVERY = 20
local pk = {}                          -- this hunt's pickup: when dawn came, when the ship is due, what was said
local huntTime = 0                     -- seconds of this hunt (game time)

-- the Caller, as its brain says (nightfall:caller, every change of its state)
local callerState, callerC
local ON_HIM = {charge = true, last = true, roar = true, stagger = true, claimed = true, kill = true}
local function callerClear()
  local c = world.nearest("the_caller")
  if c and c.alive and (c.distance or 1e9) < 25 * M then return false end
  if callerC and callerC.valid and callerC.alive and ON_HIM[callerState] then return false end
  return true
end

local function where(x, z, lx, lz)
  local turn = wrap(math.yaw(x, z, lx, lz) - player.yaw())
  return abs(turn) < 45 and "straight ahead" or abs(turn) > 135 and "behind me"
    or turn > 0 and "off to my right" or "off to my left"
end

local PICKUP = {arrive = 6.0, title = 5.8, latch = 7.0, leave = 7.6, thrust = 8.6}

local function pickupStart()
  local s = begin("pickup")
  s.yaw, s.pitch = player.yaw(), player.pitch()
  ctx.barsTo(1, 1.5)
  local x, _, z = player.pos()
  local ground = world.ground(x, z)
  -- it comes in from ahead of him and a little to his right, low over the trees, and stops over him
  local from = s.yaw + 25
  local fx, fz = math.forward(from)
  s.ax, s.ay, s.az = x + fx * 330 * M, ground + 80 * M, z + fz * 330 * M
  s.bx, s.by, s.bz = x + fx * 4 * M, ground + 22 * M, z + fz * 4 * M
  ship = {x = s.ax, y = s.ay, z = s.az, heading = from + 180, engine = 0.3, lights = 1, humAt = 0}
  log("pickup: the ship comes from %.0f m", 330)
end

local function pickupStep(s, dt)
  local t = s.t
  local k = 1 - (1 - clamp(t / PICKUP.arrive, 0, 1)) ^ 2.2     -- fast, then slowing down over him
  ship.x, ship.y, ship.z = lerp(s.ax, s.bx, k), lerp(s.ay, s.by, k), lerp(s.az, s.bz, k)
  ship.engine = lerp(0.3, 1, smooth(0, 2, t))
  if s.arrived then                             -- the results are up: the ship is gone, its sound fades out
    ship.engine, ship.lights = max(0, 1 - (t - s.arrived) / 3), 0
  end
  shipSounds()
  if cue(s, "whine", PICKUP.arrive - 0.4) then shipAt(WHINE, 0.9, WHINE_RANGE) end
  if cue(s, "title", PICKUP.title) then ctx.title("You made it.", "06:00", 4.2) end
  if cue(s, "latch", PICKUP.latch) then sound.play(WINCH, 0.8) end
  if cue(s, "leave", PICKUP.leave) then
    local ok, why = player.evacuate()
    log("evacuate: %s %s", tostring(ok), tostring(why or ""))
    if ok or why == "already leaving" then
      fadeTo(1, 3.2)                            -- the game's evacuation: 3.7 s, then the results
    else
      -- refused (observer mode, or a mod refused the evacuation): the ship waits, the hunt's menu ends the hunt
      fadeTo(0, 0.5)
      ctx.barsTo(0, 0.8)
      finish()
      game.message("The ship is here: ESCAPE in the menu ends the hunt.", 10, "#9fd8a0")
      hud.openMenu()
      return
    end
  end
  if cue(s, "thrust", PICKUP.thrust) then shipAt(THRUST, 1) end
  -- his view lifts to the ship
  if t > 0.8 then
    local ex, ey, ez = player.eye()
    local h = sqrt((ship.x - ex) ^ 2 + (ship.z - ez) ^ 2)
    s.yaw = toward(s.yaw, math.yaw(ex, ez, ship.x, ship.z), dt * 1.3)
    s.pitch = s.pitch + (clamp(deg(atan(ship.y - ey, max(h, 1))), -10, 68) - s.pitch) * min(1, dt * 1.0)
  end
  player.setYaw(s.yaw)
  player.setPitch(s.pitch)
end

-- dawn has come and no scene plays: the radio, his thoughts, the ship when it is due
local function pickupWatch()
  if ctx.dawn() <= 0 or not player.alive() then return end
  if not pk.dawnAt then
    local night = (tonumber(mod.settings.nightMinutes) or 12) * 60
    pk.dawnAt = huntTime
    pk.due = night >= 600 and 120 or night >= 300 and 60 or 30     -- the ship is this many seconds out
    pk.words = pk.due == 120 and "two minutes" or pk.due == 60 and "one minute" or "thirty seconds"
    pk.hintAt = huntTime + 14
    log("dawn: the ship is due in %d s", pk.due)
  end
  local since = huntTime - pk.dawnAt
  local x, _, z = player.pos()
  local lx, lz = ctx.lz()
  local d = sqrt((x - lx) ^ 2 + (z - lz) ^ 2)
  local there, beacons = d <= LZ_NEAR, ctx.beaconsDone()
  if since >= 9 and not pk.eta then             -- (main.lua's own "06:00. First light." comes at dawn)
    pk.eta = true
    ctx.radio(("Pickup %s out. Get to the landing zone, hunter."):format(pk.words), 7)
  end
  if since >= 18 and not beacons and not pk.beacons then
    pk.beacons = true
    ctx.radio("We have no beacon signal, hunter. We can't set down blind. Get those beacons on.", 8)
  end
  if not there and since >= 14 and huntTime >= pk.hintAt then     -- the way to the landing zone
    pk.hintAt = huntTime + HINT_EVERY
    local w, m = where(x, z, lx, lz), d / M
    ctx.think(m > 150 and ("The landing zone is " .. w .. ". It's a long way.")
      or m > 60 and ("The landing zone is " .. w .. ".")
      or ("Almost there. The landing zone is " .. w .. "."))
  end
  if there and not beacons and not pk.noBeacons then
    pk.noBeacons = true
    ctx.think("The beacons... they can't find me without the beacons.")
  end
  if since >= pk.due and not pk.pressed and not (there and beacons) then   -- the ship is here and he is not
    pk.pressed = true
    ctx.radio(beacons and "We're over the landing zone, hunter. Where are you? We can't hold here forever."
      or "We're over the area, hunter, and there's still no beacon signal. We can't find you.", 8)
  end
  if there and beacons and since >= pk.due and not pk.came and callerClear() and not ctx.locked()
     and not player.evacuating() then
    pk.came = true                              -- (once: a refused evacuation does not bring it again)
    pickupStart()
  end
end

-- ---------------------------------------------------------------------------------------------------------------
-- 3. The end. The Caller has him: a jolt, he is knocked down, and it drags him backwards over the ground into the
-- dark in tugs, over him the whole time; the picture darkens to black and the game's attack kills him.

local FEET = 280                       -- the Caller stands this far from his eyes (over his feet)
local DRAG = 5 * M                     -- how far it drags him
local TUGS = {{0.55, 0.26}, {1.3, 0.22}, {2.0, 0.2}, {2.7, 0.18}, {3.35, 0.14}}   -- {when, share of DRAG}
local KILL_AT = 4.6
local LYING = 95                       -- his eyes, on his back, his head up a little
local SNARLS = {"nf_snarl1.wav", "nf_snarl2.wav", "nf_snarl3.wav"}
local GROWLS = {"nf_growl1.wav", "nf_growl3.wav", "nf_growl4.wav"}

-- the way to drag him: away from where it stands over him (at his feet), the nearest to straight behind him that is
-- clear: no tree, rock, steep ground or water on his way, nothing between his eyes and it (where the drag begins, ends)
local function dragWay(x, z, yaw)
  local g = world.ground(x, z)
  local best, bestScore
  for i, off in ipairs({0, 25, -25, 50, -50, 80, -80}) do
    local look = yaw + off                       -- it stands this way from him; he goes the other way
    local fx, fz = math.forward(look)
    local ex, ez = x - fx * (DRAG + 120), z - fz * (DRAG + 120)
    local eg = world.ground(ex, ez)
    local score = i * 0.1
    if world.water(ex, ez) or abs(eg - g) > 200 then score = score + 10 end
    local hit = world.trace(x, g + 70, z, ex, eg + 70, ez)
    if hit and hit ~= "creature" then score = score + 10 end
    for k = 0, 1 do
      local px, pz = x - fx * DRAG * k, z - fz * DRAG * k
      local cx, cz = px + fx * FEET, pz + fz * FEET
      local seen = world.trace(px, world.ground(px, pz) + LYING, pz, cx, world.ground(cx, cz) + 200, cz)
      if seen and seen ~= "creature" then score = score + 3 end
    end
    log("end: way %+d: %.1f", off, score)
    if not bestScore or score < bestScore then best, bestScore = look + 180, score end
  end
  return best
end

function scenes.claim(c)
  if not (ctx and ctx.active() and player.alive()) or scene or ctx.locked() then return false end
  if not (c and c.valid and c.alive) then return false end
  if world.god() or (equipment.observer and equipment.observer()) then return false end   -- it cannot kill him
  local s = begin("end")
  local x, _, z = player.pos()
  s.c, s.x, s.z = c, x, z
  s.yaw0, s.pitch0 = player.yaw(), player.pitch()
  s.away = dragWay(x, z, s.yaw0)                 -- where he goes
  s.look = s.away + 180                          -- where he looks: along his body, at it
  s.bx, s.bz = math.forward(s.away)
  s.shake = 1
  c.ai = false                                   -- (its brain waits; a stock AI must not move it either)
  c.anim = c:findAnim("kill") or 7
  c.animSpeed = 1
  sound.playAt(SNARLS[math.random(#SNARLS)], c.x, c.y + 250, c.z, 1, 18000)
  ctx.addDread(1)
  ctx.flinch(5)                                  -- the world shakes (main.lua)
  ctx.barsTo(1, 0.6)
  log("end: claimed at %.1f m, dragged toward %.0f (he faced %.0f)", c.distance and c.distance / M or -1,
      s.away % 360, s.yaw0 % 360)
  return true
end

-- the results come up over its kill (the game's death camera): the game draws its panel under main.lua's fade, so the
-- black lifts a little (they pause the game: this is asked every frame, paused or not)
local function endResults(s)
  if s.killed and not s.done.results and not player.alive() and player.evacuating() then
    s.done.results = true
    log("end: the results")
    fadeTo(0.3, 1.5)
    ctx.barsTo(0, 1)
  end
end

local function endRecover(s)
  -- he lived (a mod cancelled his death): the scene lets go of him
  log("end: he lives")
  fadeTo(0, 1.2)
  ctx.barsTo(0, 1)
  player.eyeHeight(nil)
  if s.c and s.c.valid then s.c.ai = true end
  finish()
  ctx.think("I'm alive... how am I still alive?", true)
end

local function endStep(s, dt)
  local t, c = s.t, s.c
  if s.killed then                               -- the game has him now (its death camera, in the dark)
    if c.valid then c:animate(dt) end
    if cue(s, "radio", s.killAt + 1.6) then ctx.radio("Hunter? Hunter, come in.", 5) end
    if t > s.killAt + 1 and player.alive() then endRecover(s) end
    return
  end
  if not (c.valid and c.alive) then return endRecover(s) end
  -- the drag, in tugs
  local dragged = 0
  for i, tug in ipairs(TUGS) do
    local k = clamp((t - tug[1]) / 0.32, 0, 1)
    dragged = dragged + tug[2] * (1 - (1 - k) ^ 2)
    if cue(s, "tug" .. i, tug[1]) then
      s.shake = 1
      sound.play(("bush%d.wav"):format(math.random(3)), 0.75)
      if i % 2 == 0 then sound.playAt(GROWLS[math.random(#GROWLS)], c.x, c.y + 250, c.z, 0.9, 6000) end
    end
  end
  local x, z = s.x + s.bx * DRAG * dragged, s.z + s.bz * DRAG * dragged
  player.setPos(x, z)
  player.eyeHeight(lerp(256, LYING, smooth(0, 0.35, t)) + 10 * sin(clamp((t - 0.35) / 0.25, 0, 1) * math.pi))
  -- it, at his feet, over him, biting
  local fx, fz = math.forward(s.look)
  c:teleport(x + fx * FEET, z + fz * FEET)
  c:face(x, z)
  c:animate(dt)
  -- his view: yanked down as he falls, then up at it, the trees and the sky; shaking with every tug
  s.shake = max(0.15, s.shake - dt * 2.2)
  local jy = s.shake * 6 * (sin(t * 37) + sin(t * 23.3)) * 0.5
  local jp = s.shake * 5 * (sin(t * 31.7) + sin(t * 19.1)) * 0.5
  local ex, ey, ez = player.eye()                -- up at it: its upper body (wherever the ground puts it)
  local aim = deg(atan(c.y + c.height * 0.6 - ey, max(1, sqrt((c.x - ex) ^ 2 + (c.z - ez) ^ 2))))
  s.aim = s.aim and s.aim + (aim - s.aim) * min(1, dt * 4) or aim
  local pitch = t < 0.3 and lerp(s.pitch0, -38, smooth(0, 0.3, t))
    or lerp(-38, s.aim, smooth(0.3, 1.1, t)) + 10 * smooth(1.1, 4.2, t)
  player.setYaw(lerp(s.yaw0, s.yaw0 + wrap(s.look - s.yaw0), smooth(0, 0.6, t)) + jy)
  player.setPitch(clamp(pitch + jp, -85, 85))
  shader.world.shake = s.shake * 2
  ctx.seen(1)                                    -- panic: his breath, the heartbeat racing, the blur
  if cue(s, "no", 0.4) then ctx.think("No. No, no, no...", true) end
  if cue(s, "dread", 2.0) then ctx.addDread(1) end
  if cue(s, "darken", 0.6) then fadeTo(0.5, 3.2) end
  if cue(s, "black", 3.8) then fadeTo(1, 0.7) end
  if cue(s, "snarl", 3.9) then sound.playAt(SNARLS[math.random(#SNARLS)], c.x, c.y + 250, c.z, 1, 18000) end
  if t >= KILL_AT then
    shader.world.shake = 0
    s.killed, s.killAt, s.free = true, t, true
    local ok = c:attackHunter(true)              -- the game's own kill: the death camera, the results
    log("end: attackHunter %s, dragged %.1f m", tostring(ok), sqrt((x - s.x) ^ 2 + (z - s.z) ^ 2) / M)
  end
end

-- ---------------------------------------------------------------------------------------------------------------

function scenes.setup(interface)
  ctx = interface

  on("hunt_start", function()
    scene, ship, pk, huntTime = nil, nil, {}, 0
    callerState, callerC = nil, nil
    fade = {v = 0, to = 0, speed = 1}
    if ctx.active() then scenes.intro() end
  end)

  on("hunt_end", function()
    if scene and scene.kind == "intro" then introEnd(false) end
    scene, ship = nil, nil
    shader.world.shake = 0
    showHud()
  end)

  on("nightfall:caller", function(e) callerState, callerC = e.to, e.creature end)

  -- the ship took him: the results come up. The game draws its panel under main.lua's fade: lift it
  on("arrive", function(e)
    if e.kind == "evacuation" and scene and scene.kind == "pickup" and not scene.arrived then
      scene.arrived, scene.free = scene.t, true
      if ship then ship.lights = 0 end              -- (the results pause the game: no more frames of the scene)
      log("pickup: evacuated at %.2f s", scene.t)
      fadeTo(0, 1.2)
      ctx.barsTo(0, 1)
    end
  end)

  on("frame", function(e)
    fade.v = fade.v < fade.to and min(fade.to, fade.v + e.dt * fade.speed) or max(fade.to, fade.v - e.dt * fade.speed)
    if not ctx.active() then return end
    if scene and scene.kind == "end" then endResults(scene) end
    if game.paused() then return end
    local dt = min(e.dt, 0.1)
    huntTime = huntTime + dt
    local s = scene
    if s then
      s.t = s.t + dt
      if s.kind == "intro" then introStep(s, dt)
      elseif s.kind == "pickup" then pickupStep(s, dt)
      elseif s.kind == "end" then endStep(s, dt) end
    else
      pickupWatch()
    end
  end)

  -- the ship's lights: under main.lua's bars, titles and thoughts (this runs first)
  on("draw", function()
    if ship and ctx.active() and game.inHunt() and not game.paused() then drawShip() end
  end, 10)

  -- while a scene plays the game's keys and the mouse do nothing (no shot, no jump, no binoculars); once the game
  -- has him (killed, taken aboard) they are the results' again
  on("key", function(e)
    if scene and not scene.free and e.down and held[e.key] then e.cancelled = true end
  end, -10)
  on("mouse", function(e)
    if scene and not scene.free then e.cancelled = true end
  end)
end

return scenes

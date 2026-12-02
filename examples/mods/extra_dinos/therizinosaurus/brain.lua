-- Therizinosaurus: a solitary, territorial plant eater, built on the pack's brain module (brains/common.lua: senses,
-- events, modes, the state helper with time limits and a watchdog). main.lua gives it to every Therizinosaurus; it runs
-- in place of the Gigantoraptor AI the species is built on and hands that AI what it does best: the charge (its run, the
-- way round trees, rocks and water, swimming, its lunge with the double slash of the claws, the kill with the
-- Gigantoraptor's death camera).
--
-- It keeps a home range: a circle of TERRITORY (60 m) around the place where it appeared. It notices the hunter the way
-- the original creatures do (the game's sight and smell test with the wind, camouflage and cover scent; sight 0.55,
-- smell 0.75: it sees and smells less than the predators), hears his running steps within 21 m and his walking ones
-- within 10 m, his shots as far as each weapon's noise carries. A hunter outside its territory is none of its business:
-- it watches him, then goes on browsing with an eye on him. Inside it, he gets threatened, and the closer and the more
-- stubborn he is, the harder:
--
--   browse      at a tree it knows (it finds the trees of its range as it goes, and keeps up to six in mind) or
--               anywhere: reaches high with the neck and claws, pulls a branch down, chews (eat); looks about now and
--               then (idle_active, idle_passive)
--   amble       a slow, heavy walk to another tree or spot of its range (70 % of its walk, the stride slowed to match);
--               it cannot get on (a lake shore, a cliff): the Gigantoraptor's walk, then somewhere else
--   rest        stands relaxed; now and then a booming territorial call (every 2.5-5 minutes)
--   watch       it noticed him outside its territory (or heard a shot from out there), or he is backing out of it:
--               stops, faces him, looks (while he backs out it lets him go; he stops or turns round: the displays)
--   wary        ... then browses where it stands, keeping track of him and glancing at him; he goes: back to calm
--               (and for 15 s the game's senses leave him alone: no watch-and-browse ping-pong)
--   warn        the threat display, facing him: it rears up, spreads the arms with the claws raised, hisses (display;
--               the first one with an alarm call). Then:
--                 he left its territory, or backs off 8 m: it watches him go
--                 he came 5 m closer (or 10 m over all its displays: his own steps, not its own), or is within CLOSE
--                 (20 m): it charges; when he is still beyond 35 m it makes a bluff charge first
--                 it has not perceived him for 8 s: wary
--                 he stays at the edge of its territory: it stares and displays again (and again)
--                 he stays deep inside it (within 45 m of its home or 30 m of it, or where he called): its patience
--                 lasts 3-4 displays, the last one after a bluff charge (when he is beyond 36 m)
--   stare       between displays: faces him, alert; a growl at him when he is within 40 m
--   bluff       a mock charge: it runs at him (with the charge bellow) and stops short, 9-13 m on and never closer
--               than 30 m, and displays again
--   charge      the Gigantoraptor's own attack (it lunges with the slash and kills within its reach; it starts at once,
--               not with the stock look-and-growl). It chases him only until he is LEASH (20 m) beyond its territory
--               (90 m beyond it while enraged); out of its senses it runs to where it last perceived him and has lost
--               him there (or after 14 s); no closer for 6 s near him: a straight run at him up to twice (a bank the
--               stock run slides back from); no closer for 15 s: it gives up
--   struck      it reached him: he died (the gloat), or he lived through it (god mode, a mod's bite damage): the slash
--               plays out, then it charges again while enraged or while he is within 20 m; he got out of its territory:
--               giveup; else it displays at him once more (the last warning)
--   gloat       over the hunter it killed: it slashes again, steps up until his body lies 2.5 m ahead (the game lays it
--               500 units ahead of a Gigantoraptor-type killer), rakes it twice and noses it (kill), rears up over it
--               (display), then walks home
--   giveup      he got away beyond its leash: one last display at him ...
--   home        ... then the walk back to the middle of its range, glancing back at him; he comes into its territory
--               again and it notices him: the displays start over
--   answer      the Therizinosaurus call (a rival in its range): it turns to it and, when the game picks it to answer,
--               calls back with the game's answer (call) ...
--   approach    ... and walks to the caller; for 2 minutes the place of the call counts as its territory (30 m around);
--               a ridge or a lake it cannot get past: it looks round where it is and goes home
--   look        at the place of the call (or toward a death near it): it looks round, then goes home
--
-- A hit is always answered: it charges at once, wherever the shooter stands, and stays enraged for 25 s (the wider
-- leash, no more displays: every survived slash is followed by the next). A hunter within 10 m is charged anywhere.
-- Every state has a time limit, the moving ones a watchdog. Distances are game units: 128 = 1 m.

local B = require("brains.common")
local M = B.M
local H = B.H
local sqrt, cos, sin, random, max = math.sqrt, math.cos, math.sin, math.random, math.max

local TERRITORY = 60 * M       -- its home range: a circle around where it appeared
local INNER = 45 * M           -- a hunter lingering within this of its home wears its patience out
local CLOSE = 20 * M           -- a hunter this close (in its territory) is charged
local PERSONAL = 10 * M        -- ... this close anywhere
local LEASH = 20 * M           -- it chases him until he is this far beyond its territory
local RAGE = 25                -- seconds a hit keeps it enraged ...
local RAGE_LEASH = 90 * M      -- ... with this leash beyond its territory (150 m from its home)
local ADVANCE = 5 * M          -- he came this much closer since the display began: he keeps coming
local CREEP = 10 * M           -- ... or this much over all its displays
local RETREAT = 8 * M          -- he backed off this much: it lets him go
local BLUFF_FAR = 35 * M       -- he keeps coming beyond this: a bluff charge first ...
local BLUFF_STOP = 30 * M      -- ... which stops this far from him at the closest (it slides on 3-4 m)
local DEEP = 30 * M            -- a hunter this close to it is deep in its territory too
local WATCH_EDGE = 35 * M      -- beyond its border it watches a hunter up to this far out (farther: a glance)
local CLAIM = 30 * M           -- the place of a rival's call counts as its territory this far round ...
local CLAIM_TIME = 120         -- ... for this long
local BODY = 500               -- the game lays the hunter's body this far (x scale) in front of a Gigantoraptor-type killer
local KILL_REACH = 2.5 * M     -- it stands with the body this far (x scale) in front: claws and beak reach it there
local AMBLE = 0.7              -- its calm walk: this much of the Gigantoraptor's (5.9 m/s at scale 1)

-- its animations (therizinosaurus.cat: the Gigantoraptor's slots 0-10, then its own)
local WALK, RUN, LOOK, REST, GROWL, EAT, ATTACK, CALL, DISPLAY, KILL = 0, 1, 2, 3, 4, 7, 9, 10, 11, 12
local STOCK_KILL = 7           -- the Gigantoraptor AI's kill slot (its eat here): the stock kill sets it

local CALLS = {"therizinosaurus_call_a.wav", "therizinosaurus_call_b.wav", "therizinosaurus_call_c.wav"}

local function distXZ(x1, z1, x2, z2)
  return sqrt((x1 - x2) ^ 2 + (z1 - z2) ^ 2)
end

local function voice(c, file, volume, range)
  sound.playAt(file, c.x, c.y + 4.5 * M * c.scale, c.z, volume or 1.0, range or 9000)
end

local function depth(x, z)
  local w = world.water(x, z)
  return w and (w - world.ground(x, z)) or 0
end

-- how far (x, z) lies beyond what it defends (its territory and, for a while, the place of a rival's call); < 0 inside
local function beyond(d, x, z)
  local b = distXZ(d.hx, d.hz, x, z) - TERRITORY
  if d.claimUntil > B.now then
    local bc = distXZ(d.claimX, d.claimZ, x, z) - CLAIM
    if bc < b then b = bc end
  end
  return b
end

local function enraged(d) return B.now < d.rageUntil end

-- The game speeds it up gently (walkTo / runTo: up to 2.5 s from a stand to the run) while the walk and run cycles are
-- made for their full speeds: until it gets there (and on its slow amble) the legs move only as fast as it goes, so the
-- feet do not slide.
local function stride(c, d, dt)
  local px, pz = d.px, d.pz
  d.px, d.pz = c.x, c.z
  if not px or dt <= 0 then return end
  local a = c.anim
  local k = 1
  if a == WALK or a == RUN then
    k = distXZ(c.x, c.z, px, pz) / dt / ((a == RUN and d.runV or d.walkV) * c.scale)
    k = k < 0.35 and 0.35 or (k > 1 and 1 or k)
  end
  c.animSpeed = k
  d.strided = true
end

local function unstride(c, d)
  if d.strided then
    c.animSpeed = 1
    d.strided = false
  end
  d.px = nil
end

-- the stock AI holds its kill slot (the eat animation here) for ever: out of it before the stock AI runs
local function unstick(c)
  if c.anim == STOCK_KILL then c.anim = WALK end
end

-- ... and before its charge also out of its idles and growl: from those it would first finish the look (up to 4 s)
-- and growl (2.3 s), the Gigantoraptor's look-and-roar when it notices him
local function toCharge(c)
  local a = c.anim
  if a ~= WALK and a ~= RUN and a ~= ATTACK then c.anim = WALK end
end

-- a progress watchdog for the walks to a point: no 3 m closer in `secs`: true (the module's watchdog only sees a
-- creature that stands; one that circles at a lake shore or a cliff keeps moving)
local function noProgress(d, left, secs)
  local now = B.now
  if not d.bestLeft or left < d.bestLeft - 3 * M then
    d.bestLeft, d.bestLeftAt = left, now
    return false
  end
  if now - d.bestLeftAt > secs then
    d.bestLeft, d.bestLeftAt = left, now
    return true
  end
  return false
end

-- the charge bellow (not again within 8 s)
local function bellow(c, d, volume)
  if B.now - d.bellowAt > 8 then
    d.bellowAt = B.now
    voice(c, "therizinosaurus_attack.wav", volume)
  end
end

-- how far he is from it, and how far he was at a point it remembers (both from where it stands now: its own steps,
-- a bluff charge, do not count as his)
local function hunterFrom(c, x, z) return distXZ(c.x, c.z, x, z) end

-- one frame toward (x, z) at `k` of its walk: B.goTo's way (land, shallows, swimming), with a speed
local DRY, WET = {arrive = 0, speed = 0}, {arrive = 0, speed = 0, water = true}
local function walk(c, d, x, z, arrive, k)
  if d.goStock or d.depth > d.swimAt then return B.stockTo(c, d, x, z) end
  local o = (d.depth > 20 or B.now - d.wetAt < 4) and WET or DRY
  o.arrive, o.speed = arrive, d.walkV * k * c.scale
  return c:walkTo(x, z, o)
end

-- ---- its range: the trees it browses ----

-- now and then a ray at the height of its head (4 m) in some direction: a tall object there is a tree it can browse,
-- standing 3.2 m short of where the ray met it (one trace every 1.5-3 s while it browses or rests, until it knows six)
local function scanTree(c, d)
  local now = B.now
  if now < d.scanAt or #d.trees >= 6 then return end
  d.scanAt = now + B.rnd(1.5, 3)
  local s = c.scale
  local a = random() * 2 * math.pi
  local ca, sa = cos(a), sin(a)
  local x1, z1 = c.x + ca * 5 * M * s, c.z + sa * 5 * M * s        -- (clear of its own head)
  local x2, z2 = c.x + ca * 32 * M, c.z + sa * 32 * M
  local h = 4 * M * s
  local kind, x, y, z = world.trace(x1, world.ground(x1, z1) + h, z1, x2, world.ground(x2, z2) + h, z2)
  if kind ~= "object" or y - world.ground(x, z) < 2.5 * M * s then return end
  local sx, sz = x - ca * 3.2 * M * s, z - sa * 3.2 * M * s
  if distXZ(d.hx, d.hz, sx, sz) > TERRITORY * 0.9 or depth(sx, sz) > 10 or world.slope(sx, sz) > 0.5 then return end
  for _, t in ipairs(d.trees) do
    if distXZ(t.x, t.z, x, z) < 6 * M then return end
  end
  d.trees[#d.trees + 1] = {x = x, z = z, sx = sx, sz = sz}
  B.log(c, d, "a tree %.0f m away (%d known)", distXZ(c.x, c.z, x, z) / M, #d.trees)
end

-- where it ambles next: a tree it knows (seven times in ten), else a good place of its range
local function pickSpot(c, d)
  local trees = d.trees
  d.fx = nil
  if #trees > 0 and random() < 0.7 then
    local t = trees[random(#trees)]
    if t ~= d.tree and distXZ(c.x, c.z, t.sx, t.sz) > 6 * M then
      d.tree, d.gx, d.gz, d.fx, d.fz = t, t.sx, t.sz, t.x, t.z
      return
    end
  end
  d.tree = nil
  for _ = 1, 8 do
    local a, r = random() * 2 * math.pi, TERRITORY * (0.15 + 0.6 * sqrt(random()))
    local x, z = d.hx + cos(a) * r, d.hz + sin(a) * r
    if distXZ(x, z, c.x, c.z) > 12 * M and ai.goodPlace(x, z, c.species) then
      d.gx, d.gz = x, z
      return
    end
  end
  d.gx, d.gz = d.hx + B.rnd(-10, 10) * M, d.hz + B.rnd(-10, 10) * M
end

-- back to its everyday business: the next hunter gets the whole warning again
local function settle(d)
  d.warnings, d.bluffed, d.firstX = 0, false, nil
  d.patience = random(3, 4)
end

local function calmTick(c, d)
  if distXZ(c.x, c.z, d.hx, d.hz) > TERRITORY and d.state ~= "amble" then
    return B.set(c, d, "amble", "strayed out of its range")
  end
  scanTree(c, d)
end

-- ---- what it does about him ----

-- he is in its face, or in what it defends: the threat display or the charge (true when it reacted)
local function react(c, d)
  if not d.sensed then return false end
  local hd = B.dist(c)
  local inside = beyond(d, d.lastX, d.lastZ) < 0
  if hd < PERSONAL or (inside and hd < CLOSE) or (inside and enraged(d)) then
    B.set(c, d, "charge", hd < PERSONAL and "he is too close" or "in its territory, close")
    return true
  end
  if inside or hd < CLOSE then
    B.set(c, d, "warn", inside and "in its territory" or "too close")
    return true
  end
  return false
end

-- after a display (and while it stares): what he did about it
local function verdict(c, d)
  local hd = hunterFrom(c, d.lastX, d.lastZ)
  if not B.knows(d, 8) then return "wary", "he hid" end
  if beyond(d, d.lastX, d.lastZ) >= 0 then
    if hd < PERSONAL then return "charge", "too close" end
    return "watch", "he left its territory"
  end
  if hd < CLOSE or enraged(d) then return "charge", "close" end
  if hd < hunterFrom(c, d.refX, d.refZ) - ADVANCE or hd < hunterFrom(c, d.firstX, d.firstZ) - CREEP then
    if hd > BLUFF_FAR and not d.bluffed then return "bluff", "he keeps coming" end
    return "charge", "he keeps coming"
  end
  if hd > hunterFrom(c, d.refX, d.refZ) + RETREAT then return "watch", "he backs off" end
  if distXZ(d.hx, d.hz, d.lastX, d.lastZ) < INNER or hd < DEEP
     or (d.claimUntil > B.now and distXZ(d.claimX, d.claimZ, d.lastX, d.lastZ) < CLAIM - 15 * M) then
    if d.warnings >= d.patience then return "charge", "out of patience" end
    if d.warnings >= d.patience - 1 and not d.bluffed and hd > BLUFF_STOP + 6 * M then   -- (room for a bluff)
      return "bluff", "last warning"
    end
  end
  return nil
end

local function afterDisplay(c, d)
  local to = verdict(c, d)
  return to or "stare"
end

-- he lived through the slash: at him again while enraged or while he stays close, else one more display (the next
-- one is the last)
local function afterStrike(c, d)
  if H.visible and (enraged(d) or B.dist(c) < CLOSE) then return "charge" end
  if beyond(d, H.x, H.z) >= 0 then return "giveup" end   -- he got away out of its territory: one more display
  d.warnings = max(d.warnings, d.patience - 1)
  return "warn"
end

-- the stock kill: where the game laid his body (BODY ahead of it, along its heading) and where it will stand over it
local function strike(c, d)
  local a = math.rad(c.yaw - 90)
  local fx, fz, s = cos(a), sin(a), c.scale
  d.bodyX, d.bodyZ = c.x + fx * BODY * s, c.z + fz * BODY * s
  d.standX, d.standZ = d.bodyX - fx * KILL_REACH * s, d.bodyZ - fz * KILL_REACH * s
  B.set(c, d, "struck", "reached him")
end

-- ---- the states ----

local states = {}

states.browse = {
  sense = 0.4, limit = 40, next = "amble",
  enter = function(c, d)
    settle(d)
    if d.prev ~= "amble" then d.fx = nil end          -- (it faces a tree only when it walked to one)
    d.loops, d.anim = random(2, 5), EAT
  end,
  run = function(c, d)
    if d.fx then c:turnToward(d.fx, d.fz, 90) end
    if B.play(c, d.anim) then
      if d.anim == EAT then d.loops = d.loops - 1 end
      if d.loops <= 0 then return B.set(c, d, random() < 0.75 and "amble" or "rest", "had enough here") end
      local r = random()
      d.anim = (r < 0.12 and LOOK) or (r < 0.27 and REST) or EAT
    end
  end,
  tick = calmTick,
}

states.amble = {
  sense = 0.4, limit = 60, next = "browse", stuck = 8,
  onStuck = function(c, d)
    if not d.goStock then d.goStock = true return end   -- the stock walk: round it, or through the water
    B.set(c, d, "browse", "no way there")
  end,
  enter = function(c, d)
    settle(d)
    unstick(c)
    pickSpot(c, d)
    d.bestLeft = nil
    d.giveUpAt = B.now + distXZ(c.x, c.z, d.gx, d.gz) / (3 * M) + 10
  end,
  run = function(c, d, dt)
    local left = c:distanceTo(d.gx, d.gz)
    if left < 2.5 * M or B.now > d.giveUpAt then
      if not d.fx and random() < 0.3 then return B.set(c, d, "rest", "there") end
      return B.set(c, d, "browse", d.fx and "at a tree" or "there")
    end
    if noProgress(d, left, 10) then
      if d.goStock then return B.set(c, d, "browse", "no way there") end
      d.goStock = true                                  -- the stock walk: round it, or through the water
    end
    walk(c, d, d.gx, d.gz, 2 * M, AMBLE)
    stride(c, d, dt)
  end,
  exit = unstride,
  tick = calmTick,
}

states.rest = {
  sense = 0.4, limit = 30, next = "amble",
  enter = function(c, d)
    settle(d)
    d.fx = nil
    d.restUntil, d.anim = B.now + B.rnd(6, 14), REST
    if B.now > d.callAt then                            -- a booming call: this is its range
      d.callAt, d.anim = B.now + B.rnd(150, 300), CALL
      voice(c, CALLS[random(#CALLS)], 1.0, 16000)
    end
  end,
  run = function(c, d)
    if B.play(c, d.anim) then
      if B.now > d.restUntil then return B.set(c, d, "amble", "rested") end
      d.anim = random() < 0.3 and LOOK or REST
    end
  end,
  tick = calmTick,
}

states.watch = {
  mode = "aware", track = true, sense = 0.3, limit = 30, next = "wary",
  enter = function(c, d, why)
    unstick(c)
    local far = beyond(d, d.lastX, d.lastZ) > WATCH_EDGE
    d.watchUntil = B.now + (far and B.rnd(3, 5) or B.rnd(10, 18))
    -- he is backing off (still in its territory): it watches him go, while he goes
    d.retreat = why == "he backs off"
    if d.retreat then d.refX, d.refZ, d.goneAt = d.lastX, d.lastZ, B.now end
  end,
  run = function(c, d)
    c:turnToward(d.lastX, d.lastZ, 60)
    B.play(c, LOOK)
  end,
  tick = function(c, d)
    if d.retreat and d.sensed then
      local hd, was = B.dist(c), hunterFrom(c, d.refX, d.refZ)
      if hd < CLOSE or hd < was - ADVANCE then
        d.retreat = false                               -- he turned round
      elseif hd > was + 3 * M then
        d.refX, d.refZ, d.goneAt = d.lastX, d.lastZ, B.now   -- still going
      elseif B.now - d.goneAt > 6 then
        d.retreat = false                               -- he stopped in its territory: the displays again
      end
    end
    if not d.retreat and react(c, d) then return end
    if not B.knows(d, 6) then return B.set(c, d, "wary", "lost sight of him") end
    if B.now > d.watchUntil then B.set(c, d, "wary", "he stays out") end
  end,
}

-- (back to browsing because he is far or keeps out of its way: it does not notice him again for a while)
local function relax(c, d, why)
  B.set(c, d, "browse", why)
  B.hush(c, d, 15)
end

states.wary = {
  mode = "aware", track = true, sense = 0.5, limit = 60,
  next = function(c, d) B.hush(c, d, 15) return "browse" end,
  enter = function(c, d)
    d.anim, d.glancing = EAT, false
    d.glanceAt = B.now + B.rnd(4, 8)
  end,
  run = function(c, d)
    if d.glancing then c:turnToward(d.lastX, d.lastZ, 50) end
    if B.play(c, d.anim) then
      if B.now > d.glanceAt and B.knows(d, 10) then
        d.anim, d.glancing, d.glanceAt = LOOK, true, B.now + B.rnd(8, 14)
      else
        d.anim, d.glancing = EAT, false
      end
    end
  end,
  tick = function(c, d)
    if react(c, d) then return end
    if not B.knows(d, 15) then return B.set(c, d, "browse", "he is gone") end
    if beyond(d, d.lastX, d.lastZ) > WATCH_EDGE + 30 * M then relax(c, d, "he is far away") end
  end,
}

states.warn = {
  mode = "aware", track = true, sense = 0.25, limit = 5, next = afterDisplay,
  enter = function(c, d)
    unstick(c)
    d.warnings = d.warnings + 1
    d.refX, d.refZ = d.lastX, d.lastZ                   -- where he stood when it began
    if not d.firstX then d.firstX, d.firstZ = d.lastX, d.lastZ end
    d.hissed = false
    if d.warnings == 1 then voice(c, "therizinosaurus_alert.wav", 0.9) end   -- the first one: an alarm call too
  end,
  run = function(c, d)
    c:turnToward(d.lastX, d.lastZ, 100)
    if not d.hissed and B.since(d) > 0.55 then           -- the hiss as the beak opens
      d.hissed = true
      voice(c, "therizinosaurus_hiss.wav")
    end
    if B.play(c, DISPLAY) then
      local to, why = verdict(c, d)
      B.set(c, d, to or "stare", why or "he stays")
    end
  end,
  tick = function(c, d)
    if d.sensed and (d.hd < PERSONAL or (d.hd < CLOSE * 0.6 and beyond(d, d.lastX, d.lastZ) < 0)) then
      B.set(c, d, "charge", "too close to finish the display")
    end
  end,
}

states.stare = {
  mode = "aware", track = true, sense = 0.25, limit = 10, next = "warn",
  enter = function(c, d)
    d.stareUntil = B.now + B.rnd(4, 7.5)
    d.anim = d.hd < 40 * M and GROWL or LOOK
  end,
  run = function(c, d)
    c:turnToward(d.lastX, d.lastZ, 60)
    if B.play(c, d.anim) then d.anim = LOOK end
  end,
  tick = function(c, d)
    local to, why = verdict(c, d)
    if to then return B.set(c, d, to, why) end
    if B.now > d.stareUntil then B.set(c, d, "warn", "he stays") end
  end,
}

local DASH = {arrive = 0}
local CLIMB = {arrive = 0, water = true}
states.bluff = {
  mode = "aware", track = true, sense = 0.2, limit = 4, next = "warn", stuck = 2,
  enter = function(c, d)
    unstick(c)
    d.bluffed = true
    d.bluffStop = max(BLUFF_STOP, B.dist(c) - B.rnd(9, 13) * M)
    bellow(c, d, 0.9)
  end,
  run = function(c, d, dt)
    c:runTo(d.lastX, d.lastZ, DASH)
    stride(c, d, dt)
  end,
  exit = unstride,
  tick = function(c, d)
    if d.hd < PERSONAL then return B.set(c, d, "charge", "he is too close") end
    if B.dist(c) <= d.bluffStop then B.set(c, d, "warn", "stops short") end
  end,
}

states.charge = {
  mode = "hunt", track = true, sense = 0.25, limit = 60, next = "giveup", stuck = 8,
  onStuck = function(c, d) B.set(c, d, "giveup", "cannot get at him") end,
  enter = function(c, d)
    toCharge(c)
    bellow(c, d)
    d.best, d.bestAt, d.climbs, d.climbUntil = B.dist(c), B.now, 0, nil
  end,
  run = function(c, d)
    if d.climbUntil then                                -- straight at him, up the bank (the stock run slides back)
      if B.now < d.climbUntil then
        c:runTo(H.x, H.z, CLIMB)
        return
      end
      d.climbUntil = nil
      toCharge(c)
    end
    B.hunt(c, d)
    if B.killing(c, d) then strike(c, d) end
  end,
  tick = function(c, d)
    local now = B.now
    if d.hd < d.best - 3 * M then d.best, d.bestAt = d.hd, now end
    -- no closer for 6 s, near him: a bank or a slope the stock run cannot take, a tree it circles: 3 s of a straight run
    if not d.climbUntil and d.climbs < 2 and now - d.bestAt > 6 and d.hd < 40 * M and d.sensed then
      d.climbs, d.climbUntil = d.climbs + 1, now + 3
      B.log(c, d, "climbs at him (%d)", d.climbs)
    end
    if beyond(d, d.lastX, d.lastZ) > (enraged(d) and RAGE_LEASH or LEASH) then
      return B.set(c, d, "giveup", "he is out of its range")
    end
    -- out of its senses: B.hunt runs to where it last perceived him; there (or after 14 s) it has lost him
    if not B.knows(d, 6) and d.hd > CLOSE
       and (distXZ(c.x, c.z, d.lastX, d.lastZ) < 10 * M or not B.knows(d, 14)) then
      return B.set(c, d, "giveup", "lost him")
    end
    if now - d.bestAt > 15 and d.hd > 10 * M then B.set(c, d, "giveup", "cannot get closer") end
  end,
}

states.struck = {
  mode = "hunt", keepDead = true, limit = 2.5, next = afterStrike,
  run = function(c, d)
    if not player.alive() then return B.set(c, d, "gloat", "killed him") end
    c:turnToward(H.x, H.z, 90)                         -- he lives: the slash plays out (not the stock kill slot)
    if B.play(c, ATTACK) then B.set(c, d, afterStrike(c, d), "he lives") end
  end,
}

local STEP = {arrive = 60}
states.gloat = {
  mode = "aware", keepDead = true, limit = 18, next = "home",
  enter = function(c, d)
    d.step = "slash"
    local fx, fz = d.standX - c.x, d.standZ - c.z      -- (a lunge that carried it past the spot: it stays)
    local a = math.rad(c.yaw - 90)
    if fx * cos(a) + fz * sin(a) < 0 then d.standX, d.standZ = c.x, c.z end
  end,
  run = function(c, d, dt)
    local step = d.step
    if step == "slash" then                             -- the slash again, over him as he falls
      c:turnToward(d.bodyX, d.bodyZ, 60)
      if B.play(c, ATTACK) then d.step, d.stepAt = "close", B.now end
    elseif step == "close" then                         -- steps up to the body
      local _, arrived = c:walkTo(d.standX, d.standZ, STEP)
      stride(c, d, dt)
      if arrived or B.now - d.stepAt > 3 then
        unstride(c, d)
        d.step, d.loops = "maul", 2
      end
    elseif step == "maul" then                          -- rakes it, noses it
      c:turnToward(d.bodyX, d.bodyZ, 60)
      if B.play(c, KILL) then
        d.loops = d.loops - 1
        if d.loops <= 0 then d.step = "rear" end
      end
    else                                                -- rears up over it
      c:turnToward(d.bodyX, d.bodyZ, 60)
      if B.play(c, DISPLAY) then B.set(c, d, "home", "leaves the body") end
    end
  end,
  exit = unstride,
}

states.giveup = {
  mode = "aware", track = true, limit = 5, next = "home",
  enter = function(c, d) d.hissed = false end,
  run = function(c, d)
    c:turnToward(d.lastX, d.lastZ, 90)
    if not d.hissed and B.since(d) > 0.55 then
      d.hissed = true
      voice(c, "therizinosaurus_hiss.wav")
    end
    if B.play(c, DISPLAY) then B.set(c, d, "home", "goes home") end
  end,
}

states.home = {
  sense = 0.4, limit = 120, next = "browse", stuck = 10,
  onStuck = function(c, d)
    if not d.goStock then d.goStock = true return end
    B.set(c, d, "browse", "no way home")
  end,
  enter = function(c, d)
    unstick(c)
    d.bestLeft = nil
    d.gx, d.gz = d.hx + B.rnd(-8, 8) * M, d.hz + B.rnd(-8, 8) * M
    d.glanceAt, d.glanceUntil = B.now + B.rnd(4, 7), nil
  end,
  run = function(c, d, dt)
    if d.glanceUntil then                               -- a look back at him
      if B.now < d.glanceUntil then
        c:turnToward(d.lastX, d.lastZ, 70)
        B.play(c, LOOK)
        return
      end
      d.glanceUntil, d.holding = nil, false
    end
    local left = c:distanceTo(d.gx, d.gz)
    if left < 10 * M then return B.set(c, d, "browse", "home") end
    if noProgress(d, left, 10) then
      if d.goStock then return B.set(c, d, "browse", "no way home") end
      d.goStock = true
    end
    walk(c, d, d.gx, d.gz, 4 * M, 0.85)
    stride(c, d, dt)
  end,
  exit = unstride,
  tick = function(c, d)
    if not d.glanceUntil and B.now > d.glanceAt and B.knows(d, 25) and H.visible then
      d.glanceAt = B.now + B.rnd(8, 13)
      d.glanceUntil, d.holding = B.now + B.rnd(1.5, 2.5), true
      unstride(c, d)
    end
    scanTree(c, d)
  end,
}

states.answer = {
  limit = 8, next = "approach",
  enter = function(c, d)
    unstick(c)
    -- the game answers a call with the call of the nearest calm creature of the species (3 times in 4), 2-4 s later:
    -- when that is this one, it calls with it
    local who, wait = hunt.get("callAnswer"), hunt.get("callAnswerTimer")
    d.answerAt = (who == c.index and wait and wait > 0) and B.now + max(0, wait - 0.3) or nil
    d.anim = LOOK
  end,
  run = function(c, d)
    c:turnToward(d.ix, d.iz, 70)
    if d.answerAt and B.now >= d.answerAt then d.answerAt, d.anim = nil, CALL end
    local looped = B.play(c, d.anim)
    if (looped and d.anim == CALL) or (not d.answerAt and d.anim == LOOK and B.since(d) > 1.5) then
      B.set(c, d, "approach", "comes to the call")
    end
  end,
}

states.approach = {
  limit = 90, next = "home", stuck = 8,
  onStuck = function(c, d)
    if not d.goStock then d.goStock = true return end
    B.set(c, d, "home", "no way there")
  end,
  enter = function(c, d)
    unstick(c)
    d.bestLeft = nil
    d.giveUpAt = B.now + distXZ(c.x, c.z, d.ix, d.iz) / (4 * M) + 15
  end,
  run = function(c, d, dt)
    local left = c:distanceTo(d.ix, d.iz)
    if left < 12 * M then return B.set(c, d, "look", "at the place of the call") end
    if B.now > d.giveUpAt then return B.set(c, d, "home", "gave up the way") end
    if noProgress(d, left, 10) then
      if d.goStock then return B.set(c, d, "look", "cannot get there") end
      d.goStock = true
    end
    walk(c, d, d.ix, d.iz, 6 * M, 1.0)
    stride(c, d, dt)
  end,
  exit = unstride,
}

states.look = {
  limit = 14, next = "home",
  enter = function(c, d)
    d.lookUntil = B.now + B.rnd(6, 10)
    d.la, d.lookTo = d.lookTo or random() * 2 * math.pi, nil
  end,
  run = function(c, d)
    c:turnToward(c.x + cos(d.la) * 2000, c.z + sin(d.la) * 2000, 35)
    if B.play(c, LOOK) then
      if B.now > d.lookUntil then return B.set(c, d, "home", "nothing there") end
      d.la = d.la + B.rnd(-1.8, 1.8)
    end
  end,
}

-- ---- what it perceives ----

local CALM = {browse = true, amble = true, rest = true, home = true, answer = true, approach = true, look = true}

local function onNotice(c, d, cause)
  if not CALM[d.state] then return end
  if d.state == "home" and d.hd > CLOSE and beyond(d, d.lastX, d.lastZ) >= 0 then
    B.hush(c, d, 8)                                     -- on its way home it lets him be (outside its territory)
    return
  end
  if react(c, d) then return end
  B.set(c, d, "watch", cause)
end

local function onNoise(c, d, noise)
  local s = d.state
  if s == "charge" or s == "struck" or s == "gloat" or s == "bluff" then return end
  if beyond(d, noise.x, noise.z) < 0 then                -- a shot in its territory: at him (it knows where he is)
    if noise.dist < CLOSE then return B.set(c, d, "charge", "a shot close by") end
    if s ~= "warn" then B.set(c, d, "warn", string.format("a shot %.0f m away", noise.dist / M)) end
    return
  end
  if noise.dist < PERSONAL then return B.set(c, d, "charge", "a shot close by") end
  if CALM[s] then B.set(c, d, "watch", "a shot") end    -- out there: it looks that way
end

local function onHit(c, d, hit)
  if hit.by ~= "hunter" then                           -- a fight or a script: it turns to where it came from
    if CALM[d.state] and d.state ~= "look" then
      d.lookTo = math.atan(hit.z - c.z, hit.x - c.x)
      B.set(c, d, "look", "hurt")
    end
    return
  end
  d.rageUntil = B.now + RAGE
  local s = d.state
  if s ~= "charge" and s ~= "struck" and s ~= "gloat" then B.set(c, d, "charge", "shot") end
end

local function onCall(c, d, call)
  local s = d.state
  if not (CALM[s] or s == "wary") or s == "answer" or s == "approach" then return end
  d.claimX, d.claimZ, d.claimUntil = call.x, call.z, B.now + CLAIM_TIME
  d.ix, d.iz = call.x + B.rnd(-8, 8) * M, call.z + B.rnd(-8, 8) * M
  B.set(c, d, "answer", string.format("a rival's call, %.0f m", call.dist / M))
end

local function onAlarm(c, d, alarm)
  if not CALM[d.state] or d.state == "look" then return end
  d.lookTo = math.atan(alarm.z - c.z, alarm.x - c.x)   -- a death near it: it looks that way
  B.set(c, d, "look", alarm.kind)
end

return B.define{
  species = "therizinosaurus",
  start = "browse",
  states = states,
  sense = 0.3,
  touch = 5 * M,
  hearSteps = 30 * M,                -- his running steps: x its hearing 0.7 = 21 m
  hearWalk = 14 * M,                 -- his walking ones: 10 m
  huntRange = 200 * M,               -- the Gigantoraptor AI chases everywhere: its run all the way
  huntStart = 1,                     -- it has displayed (or was shot): no look-and-roar first, the charge at once
  lunge = 800,                       -- the Gigantoraptor's reach (640 from a point 108 ahead), and a little
  chaseMemory = 5,
  keepNear = 25 * M,
  swimDepth = 560,                   -- the Gigantoraptor swims deeper water than this (x scale)
  deathNearby = 40 * M,
  calmHush = 3,
  killAnim = STOCK_KILL,
  onHit = onHit, onNoise = onNoise, onNotice = onNotice, onCall = onCall, onAlarm = onAlarm,
  onHunterGone = function(c, d)
    B.set(c, d, (d.state == "watch" or d.state == "wary") and "browse" or "home", "hunter gone")
  end,
  init = function(c, d)
    d.hx, d.hz = c.x, c.z                            -- its home: where it appeared (where it is after a reload)
    local A = ai.anims(c)
    d.walkV, d.runV = A.walkSpeed or 760, A.runSpeed or 2490   -- units per second at scale 1
    d.trees, d.scanAt = {}, B.now + B.rnd(1, 3)
    d.callAt = B.now + B.rnd(90, 240)
    d.rageUntil, d.claimUntil, d.bellowAt = -1, -1, -100
    d.warnings, d.patience, d.bluffed = 0, 3, false
    c.animSpeed = 1
  end,
}

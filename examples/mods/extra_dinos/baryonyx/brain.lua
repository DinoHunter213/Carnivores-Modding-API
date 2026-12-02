-- Baryonyx: a river ambusher, built on the pack's brain module (brains/common.lua: senses, events, modes, the state
-- helper with time limits and a watchdog). main.lua gives it to every Baryonyx; it runs in place of the Carnotaurus AI
-- the species is built on, and hands that AI the frames it does best: the walk into deep water and the swim (the
-- Carnotaurus swims water deeper than 1.1 m), and the whole attack: its run with the wobble, the way round trees and
-- rocks, the lunge (its "attack" animation in the Carnotaurus' jump slot) and the kill with the Carnotaurus' death
-- camera.
--
-- It notices the hunter the way the original creatures do (the game's sight and smell test with the wind,
-- camouflage and cover scent, the species' sight 0.75 / smell 0.6), hears his shots as far as each weapon's noise
-- carries, feels his steps on the bank within 14 m (running: 13 m x its hearing 0.7), answers the Baryonyx call and
-- comes to scavenge a kill near it.
--
-- Its life in the water:
--   seek        it looks for shallows within 150 m (0.8-1.08 m deep x its size, dry bank within 8 m), ten places a
--               frame, walking about meanwhile; none: it prowls
--   go          it walks to its place: the Carnotaurus' own walk (it swims where it is deep), the last 14 m wading
--               straight in (the stock walk turns away from a bank that shelves steeply); in a hurry far up the bank
--               it runs to its bank first
--   lurk        crouched in the shallows, the snout at the surface, eyes on the bank, the head sweeping slowly from
--               side to side; now and then:
--   fish          a sideways snap into the water, sometimes another, sometimes swallowing (eat)
--   surface       it stands up and looks about (turning to one side, looking over its bank from its full height),
--                 rests, rarely calls
--   shift         a few metres along the shore to another place (every 2-4 minutes)
--   bask          it wades out onto its bank and rests there a while (every 2.5-6 minutes), then back in
-- The ambush:
--   watch       it noticed the hunter: still crouched, it turns to him slowly and waits (it tracks him itself,
--               remembering him 12 s out of its senses). It bursts out when he is within 14 m; within 28 m the
--               moment he looks away from it (or after 1-2 s of his stare); within 40 m when he turns his back on it
--               or turns to go; and when he lingers in its reach (within 60 m of it or of its place) until its
--               patience runs out (7-12 s from when he came into its reach; it lasts while he comes closer, up to a
--               minute; 1.5-3 s after a shot in its reach): then the moment he looks away within 55 m, or 3-6 s later
--               anyway (after a shot also when it cannot see him: it heard where he is). Out of its reach it only
--               watches; he keeps away for 25-35 s or it loses him: it settles (wary).
--   glide       he lingers by the water within 70 m (the water reaching to within 22 m of him) and does not look
--               its way: it glides toward him through the water, crouched (swimming where it is deep),
--               freezing while he looks its way, and bursts out as above. Too shallow ahead, no closer in 8 s, he
--               left the water: it watches again.
--   startle     a shot from beyond its reach: it rears up and looks that way (2-3 s), then watches from low in the
--               water (or, one time in three, slips away)
--   slip        hit from beyond 90 m (the Carnotaurus' own range: farther it turns away), or startled: it slips away
--               through the water to another place at least 25 m farther from him, and lurks there, wary
-- The attack:
--   burst       it rears out of the water with a roar (burst), facing him, surging forward
--   charge      the Carnotaurus' own attack. Ashore beyond 55 m from the water it came out of (100 m for 30 s after
--               a hit), when he gets 25 m past that, when it lost him for 6 s (9 s hurt), or when it cannot get closer
--               for 14 s, it gives up (never within 10 m of him; without water, or setting off far from it: 100 m /
--               160 m from where it set off).
--               A bank or a tree in its way (no closer for 5 s, or the watchdog): a straight run at him (2.5 s, at
--               most three times).
--   feed        it killed him: the Carnotaurus' kill (it stays over his body tearing at it, the death camera); if he
--               lived through it (god mode, a mod's bite damage) it goes at him again
--   giveup      it growls at him (growl) ...
--   retreat     ... and walks back to the water, glancing back; he follows within 18 m: it charges again (twice)
--   (back in its place it re-submerges: lurk, wary - facing where he was for 40-70 s, no fishing)
-- Without water:
--   prowl       no water within 150 m: a land predator. It wanders (the Carnotaurus' walk) and rests, and looks for
--               water again every 1-2 minutes
--   stalk       it noticed him on land away from its water: it creeps after him (70 % of its walk), freezes while he
--               looks its way and springs at him from 28 m (hurt: no creeping, it springs from 45 m); it loses him
--               after 20 s
-- Others:
--   answer      the Baryonyx call: it turns to it (calling back when the game picks it to answer) ...
--   investigate ... and walks to the caller; a kill within 45 m: it goes to the body and feeds on it (eat); then back
--   look        a hit by another creature, or a kill seen from the water: it rises and looks that way
--
-- A hit by the hunter is always answered: within 90 m in the water it bursts out, on land it charges; farther it
-- slips away (in the water) or makes for its water (ashore), and without water stalks him, hurt. A shot within 28 m:
-- it attacks. Noticed on its bank or on the way: within 28 m it charges, else it hurries back into the water and
-- watches him from there. Every state has a time limit, the moving ones a watchdog and a progress check.
-- Distances are game units: 128 = 1 m.

local B = require("brains.common")
local M = B.M
local H = B.H
local sqrt, cos, sin, atan, random, floor, max, min = math.sqrt, math.cos, math.sin, math.atan, math.random,
                                                      math.floor, math.max, math.min

local STRIKE = 14 * M          -- the hunter this close: it bursts out at once
local AMBUSH = 28 * M          -- ... this close: the moment he looks away (or after its nerve gives under his stare)
local BACK_TURNED = 40 * M     -- ... this close, in its reach: when he turns his back on it or turns to go
local PATIENCE_BURST = 55 * M  -- out of patience: it bursts out at him this far the moment he looks away ...
local LAST_CHANCE = 65 * M     -- ... and this far 3-6 s later anyway (all of its reach)
local REACH = 60 * M           -- a hunter this close to its place is in its reach
local GLIDE_FROM = 70 * M      -- it glides toward a hunter at the water's edge this far
local GLIDE_EDGE = 22 * M      -- ... when the water reaches to within this of him
local LEASH = 55 * M           -- ashore, this far from its place it gives up ...
local LEASH_HURT = 100 * M     -- ... this far for RAGE s after a hit
local RAGE = 30
local HIT_CHARGE = 90 * M      -- hit from within this, it charges (the Carnotaurus' range); from farther it slips away
local SEARCH = 150 * M         -- how far it looks for water
local SHALLOW = {105, 138, 126} -- the depth it lurks in (min, max, best; units x its scale; it swims from 140):
                               -- about 1 m, so that crouched only its back ridge, eyes and snout show
local GLIDE_SPEED = 0.22       -- its glide (units per ms x scale; the water halves it: 0.86 m/s)
local LOOKS_AT = 0.94          -- he looks at it: it is within 20 degrees of his view
local BACK_AT = 0.2            -- his back is turned: it is more than 78 degrees off his view

-- its animations (baryonyx.cat: the Carnotaurus' slots 0-9, then its own)
local WALK, RUN, LOOK, REST, GROWL, EAT, SWIM, ATTACK = 0, 1, 2, 3, 4, 7, 8, 9
local CALL, LURK, FISH, BURST = 10, 11, 12, 13
local KILL = EAT                -- the Carnotaurus' kill slot

local CALLS = {"baryonyx_call_a.wav", "baryonyx_call_b.wav", "baryonyx_call_c.wav"}

local function depth(x, z)
  local w = world.water(x, z)
  return w and (w - world.ground(x, z)) or 0
end

local function distXZ(x1, z1, x2, z2)
  return sqrt((x1 - x2) ^ 2 + (z1 - z2) ^ 2)
end

-- (one radius for all its sounds: sound.playAt keeps the first call's radius for a file)
local function voice(c, name, volume)
  sound.playAt(name, c.x, c.y + 2 * M, c.z, volume or 1.0, 14000)
end

-- a progress check for the walks to a point: no 3 m closer in `secs` -> true (the module's watchdog only sees a
-- creature that stands; one that circles at a shore or a ridge keeps moving)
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

-- ---- finding shallows: ten places a frame, ring after ring ----

-- a lurking place at (x, z)? -> a score (lower is better), a point on the bank side to face and a spot on the bank.
-- Its bank must be gentle where it meets the water: it gets in and out there (the walk cannot climb down a cliff).
local function probe(scale, x, z)
  local w = world.water(x, z)
  if not w then return nil end
  local dep = (w - world.ground(x, z)) / scale
  if dep < SHALLOW[1] or dep > SHALLOW[2] then return nil end
  for k = 0, 7 do
    local a = k * 0.7853982
    local ca, sa = cos(a), sin(a)
    for r = 4, 8, 4 do
      local bx, bz = x + ca * r * M, z + sa * r * M
      if depth(bx, bz) < 20 then
        if world.slope(bx, bz) > 0.7 or world.slope(x + ca * (r - 2) * M, z + sa * (r - 2) * M) > 0.7 then break end
        return math.abs(dep - SHALLOW[3]) + r * 4, x + ca * 30 * M, z + sa * 30 * M,
               x + ca * (r + 3) * M, z + sa * (r + 3) * M
      end
    end
  end
  return nil
end

-- another Baryonyx has its place there already?
local function taken(c, x, z)
  for _, o in ipairs(B.members("baryonyx")) do
    local od = B.record(o)
    if o ~= c and od and od.hx and distXZ(od.hx, od.hz, x, z) < 25 * M then return true end
  end
  return false
end

-- its place (hx, hz), the point it looks at (fx, fz: 30 m out on the bank side) and its bank (bx, bz)
local function setHome(d, x, z, fx, fz, bx, bz)
  d.hx, d.hz, d.fx, d.fz, d.bx, d.bz = x, z, fx, fz, bx, bz
  d.lookA = atan(fz - z, fx - x)
  d.lx, d.lz = fx, fz
end

local function home(d) return d.hx ~= nil end

-- there: in the shallows (not on the bank beside them) within 10 m of its place
local function atHome(c, d)
  return d.depth > SHALLOW[1] * 0.6 * d.scale and c:distanceTo(d.hx, d.hz) < 10 * M
end

-- the search: rings of places round (cx, cz) from `from` to `to`, not near (avoidX, avoidZ), at least awayBy from
-- (awayX, awayZ) when given
local function startSearch(d, cx, cz, from, to)
  d.search = {cx = cx, cz = cz, r = from - 6 * M, rmax = to, k = 0, n = 0}
  return d.search
end

-- ten places of the search: "found" (its new place set), "none", or nil meanwhile
local function searchStep(c, d)
  local s = d.search
  local scale = d.scale
  for _ = 1, 10 do
    if s.k >= s.n then                                   -- the ring is done: its best place, or the next ring
      if s.bx then
        setHome(d, s.bx, s.bz, s.fx, s.fz, s.bankX, s.bankZ)
        return "found"
      end
      s.r = s.r + 6 * M
      if s.r > s.rmax then return "none" end
      s.n, s.k, s.a = max(8, floor(2 * math.pi * s.r / (6 * M))), 0, random() * 2 * math.pi
    end
    local a = s.a + 2 * math.pi * s.k / s.n
    s.k = s.k + 1
    local x, z = s.cx + cos(a) * s.r, s.cz + sin(a) * s.r
    local score, fx, fz, bankX, bankZ = probe(scale, x, z)
    if score and (not s.best or score < s.best) and not (s.avoidX and distXZ(x, z, s.avoidX, s.avoidZ) < 12 * M)
       and not (s.awayX and distXZ(x, z, s.awayX, s.awayZ) < s.awayBy) and not taken(c, x, z) then
      s.best, s.bx, s.bz, s.fx, s.fz, s.bankX, s.bankZ = score, x, z, fx, fz, bankX, bankZ
    end
  end
  return nil
end

-- ---- moving ----

-- one frame toward (x, z) of the stock walk, in any mode: it swims deep water (calm, so that its way leads where the
-- brain wants: the hunting Carnotaurus AI turns away from a hunter beyond 83 m; and 6 m past a near target: the stock
-- walk picks a place of its own within 3.6 m of its target)
local function swimTo(c, d, x, z)
  local dx, dz = x - c.x, z - c.z
  local l = sqrt(dx * dx + dz * dz) + 1e-3
  if l < 8 * M then x, z = x + dx / l * 6 * M, z + dz / l * 6 * M end
  local s, a = c.state, c.afraid
  c.state = 0
  B.stockTo(c, d, x, z)
  if d.mode ~= "calm" then c.state, c.afraid = s, max(a, c.afraid) end   -- (the calm stock AI zeroes c.afraid)
end

-- one frame toward a point on land: c:walkTo / c:runTo without their water avoidance (they get out of the shallows and
-- up the bank; into the water only toWater below takes it), the stock walk where the water is too deep to wade (or with
-- d.goStock: the stock walk crosses the water on its way)
local WADE = {arrive = 0, water = true}
local function move(c, d, x, z, run, arrive)
  if d.goStock or d.depth > d.swimAt then return swimTo(c, d, x, z) end
  WADE.arrive = arrive or 0
  if run then return c:runTo(x, z, WADE) end
  return c:walkTo(x, z, WADE)
end

-- one frame of a straight walk to (x, z) that wades into the water: c:walkTo / c:runTo cannot step into a water cell
-- at all (their collision test), and the stock walk's way finding turns away from a bank that shelves steeply into
-- the water (a drop of half a metre in a water cell is a wall to it)
local function wadeIn(c, d, x, z)
  c:turnToward(x, z, 120)
  B.play(c, WALK)
  local a = math.rad(c.yaw - 90)
  local step = d.walkV * game.dt()
  ai.moveCharacter(c, cos(a) * step, sin(a) * step, false)
end

-- one frame toward its place in the water: the last 14 m wading straight in; before that the stock walk (it swims deep
-- water), in a hurry far up the bank a run to its bank first
local TO_BANK = {arrive = 4 * M}
local function toWater(c, d, run)
  if d.depth <= d.swimAt and distXZ(c.x, c.z, d.hx, d.hz) < 14 * M then return wadeIn(c, d, d.hx, d.hz) end
  if run and not d.goStock and d.depth < 20 and distXZ(c.x, c.z, d.bx, d.bz) > 8 * M then
    return c:runTo(d.bx, d.bz, TO_BANK)
  end
  return swimTo(c, d, d.hx, d.hz)
end

-- one frame of an animation of its own, standing (or creeping at `speed`); in deep water (B.play would set it down on
-- the bottom) it swims to its place instead
local function hold(c, d, anim, speed)
  if d.depth > d.swimAt then
    if home(d) then toWater(c, d) else swimTo(c, d, c.x + 1000, c.z) end
    return false
  end
  return B.play(c, anim, speed)
end

-- before the stock AI's charge: out of its idles (it would finish the look and the rest first) and its own slots
local function toCharge(c)
  local a = c.anim
  if a ~= WALK and a ~= RUN and a ~= ATTACK and a ~= SWIM then c.anim = RUN end
end

-- ---- what it knows ----

local function inWater(d) return d.depth > 20 end

-- he is in its reach: near it, or near its place
local function inReach(d)
  if d.hd < REACH then return true end
  return home(d) and distXZ(d.hx, d.hz, d.lastX, d.lastZ) < REACH
end

-- where it goes on with its life
local function resume(c, d)
  if not home(d) then return "prowl" end
  if inWater(d) and distXZ(c.x, c.z, d.hx, d.hz) < 12 * M then return "lurk" end
  return "go"
end

-- back in the water after him: it lurks wary, facing where he was
local function wary(d, secs)
  d.waryUntil, d.wx, d.wz = B.now + (secs or B.rnd(40, 70)), d.lastX, d.lastZ
end

-- its bank fit to rest on? (dry, gentle, no tree there)
local function canBask(c, d)
  local x, z = d.bx, d.bz
  if not x or depth(x, z) > 5 or world.slope(x, z) > 0.45 then return false end
  local g = world.ground(x, z)
  return world.trace(x, g + 8 * M, z, x, g - 64, z) ~= "object"
end

-- deep enough to glide 3 m ahead on its way to (x, z)?
local function glideOn(c, d, x, z)
  local a = atan(z - c.z, x - c.x)
  return depth(c.x + cos(a) * 3 * M, c.z + sin(a) * 3 * M) >= SHALLOW[1] * 0.6 * d.scale
end

-- the water nearest him on the line from him to it, deep enough to hide in: d.px, d.pz (true), or false
local function approach(c, d)
  local hx, hz = d.lastX, d.lastZ
  local dx, dz = c.x - hx, c.z - hz
  local l = sqrt(dx * dx + dz * dz) + 1e-3
  local need = SHALLOW[1] * 0.8 * d.scale
  local stop = min(l - 4 * M, GLIDE_EDGE)
  local r = 2 * M
  while r <= stop do
    local x, z = hx + dx / l * r, hz + dz / l * r
    if depth(x, z) > need then
      d.px, d.pz = x, z
      return true
    end
    r = r + 2 * M
  end
  return false
end

-- ---- the states ----

local states = {}

local function burst(c, d, why)
  B.set(c, d, "burst", why)
  return true
end

-- watching him from the water (watch, glide): time to burst out? (true: it acted, or holds its breath)
local function ambush(c, d)
  local now = B.now
  local hd = d.hd
  if d.prevHd then                                      -- he comes closer (> 0) or goes away (< 0), units / s
    d.closing = d.closing * 0.6 + (d.prevHd - hd) / max(0.05, now - d.prevT) * 0.4
  end
  d.prevHd, d.prevT = hd, now
  if not d.sensed then
    d.facedAt = nil
    return false
  end
  if hd < STRIKE then return burst(c, d, "he is right there") end
  local looking = B.lookedAt(c, LOOKS_AT)
  if hd < AMBUSH then
    if not looking then return burst(c, d, "he looks away") end
    d.facedAt = d.facedAt or now
    if now - d.facedAt > d.nerve then return burst(c, d, "he stares at it") end
    return true                                         -- (it holds still under his eyes)
  end
  d.facedAt = nil
  if hd < BACK_TURNED then
    if not B.lookedAt(c, BACK_AT) then return burst(c, d, "his back is turned") end
    if d.closing < -0.8 * M and not looking then return burst(c, d, "he turns to go") end
  end
  return false
end

states.seek = {
  limit = 20, next = "prowl",
  enter = function(c, d)
    d.homeTries = d.homeTries + 1
    local s = startSearch(d, c.x, c.z, 8 * M, SEARCH)
    if d.avoidX then s.avoidX, s.avoidZ, d.avoidX = d.avoidX, d.avoidZ, nil end
  end,
  run = function(c, d)
    B.stockCalm(c, d)                                   -- it walks about meanwhile (or swims)
    local found = searchStep(c, d)
    if found == "found" then
      B.set(c, d, "go", string.format("shallows %.0f m away", distXZ(c.x, c.z, d.hx, d.hz) / M))
    elseif found == "none" then
      d.hx = nil
      B.set(c, d, "prowl", "no water within 150 m")
    end
  end,
}

-- it cannot get to its place: another one (not this one), or a land predator
local function goFail(c, d, why)
  if d.homeTries > 3 then
    d.hx, d.homeTries = nil, 0
    return B.set(c, d, "prowl", "no way to the water")
  end
  d.avoidX, d.avoidZ = d.hx, d.hz
  B.set(c, d, "seek", why)
end

states.go = {
  limit = 120, next = "seek", stuck = 6,
  onStuck = function(c, d)
    if not d.goStock then d.goStock = true return end   -- the stock walk: round it, or swimming
    goFail(c, d, "stuck on the way")
  end,
  enter = function(c, d) d.bestLeft = nil end,
  exit = function(c, d) d.hurry, d.afterGo = nil, nil end,
  run = function(c, d)
    if atHome(c, d) then
      d.homeTries = 0
      local after = d.afterGo
      if after == "watch" and not (B.knows(d, 10) and H.visible) then after = nil end
      return B.set(c, d, after or "lurk", "in the shallows")
    end
    local left = c:distanceTo(d.hx, d.hz)
    if noProgress(d, left, 10) then
      if d.goStock then return goFail(c, d, "no way there") end
      d.goStock = true
    end
    toWater(c, d, d.hurry)
  end,
}

states.lurk = {
  sense = 0.4, limit = 400, next = "shift",
  enter = function(c, d)
    local now = B.now
    d.fishAt = now + B.rnd(6, 18)
    d.surfaceAt = d.surfaceAt or now + B.rnd(30, 80)
    d.shiftAt = d.shiftAt or now + B.rnd(120, 240)
    d.baskAt = d.baskAt or now + B.rnd(150, 360)
    d.scanAt = now + B.rnd(4, 10)
    d.recharges = 0
  end,
  run = function(c, d)
    if d.depth > d.swimAt then return toWater(c, d) end   -- (drifted out into deep water: back)
    local now = B.now
    local isWary = d.waryUntil > now
    if isWary then c:turnToward(d.wx, d.wz, 30) else c:turnToward(d.lx, d.lz, 12) end
    B.play(c, LURK)
    if isWary then return end                           -- (tense: no fishing, no wandering)
    if now > d.shiftAt then
      d.shiftAt = nil
      B.set(c, d, "shift")
    elseif now > d.baskAt then
      d.baskAt = nil
      if canBask(c, d) then return B.set(c, d, "bask") end
      d.baskAt = now + B.rnd(150, 360)
    elseif now > d.surfaceAt then
      d.surfaceAt = nil
      B.set(c, d, "surface")
    elseif now > d.fishAt then
      B.set(c, d, "fish")
    end
  end,
  tick = function(c, d)
    local now = B.now
    if d.depth < 15 then return B.set(c, d, "go", "not in the water") end
    if now > d.scanAt then                              -- the head sweeps along the bank, slowly
      d.scanAt = now + B.rnd(6, 16)
      local a = d.lookA + B.rnd(-0.6, 0.6)
      d.lx, d.lz = d.hx + cos(a) * 30 * M, d.hz + sin(a) * 30 * M
    end
  end,
}

states.fish = {
  limit = 8, next = "lurk",
  enter = function(c, d) d.snaps = 1 end,
  run = function(c, d)
    if hold(c, d, FISH) then
      if d.snaps < 2 and random() < 0.35 then
        d.snaps = d.snaps + 1
      elseif random() < 0.4 then
        B.set(c, d, "eat", "caught one")
      else
        B.set(c, d, "lurk")
      end
    end
  end,
}

states.eat = {
  limit = 6, next = "lurk",
  run = function(c, d)
    if hold(c, d, EAT) then B.set(c, d, "lurk") end
  end,
}

-- standing up (surface, bask) it looks out over its bank: the game's sight test from its eyes (2.8 m up; the game's
-- own looks from 1.7 m, and a bank hides the hunter from that)
local EYE_LIFT = 2.8 * M - 220
local function lookOut(c, d)
  if not H.visible or d.hd > 70 * M or d.hushUntil > B.now or c.tame then return end
  local y = c.y
  c.y = y + EYE_LIFT * d.scale
  local sees = c:senses()
  c.y = y
  if sees then
    d.cause, d.knownAt, d.lastX, d.lastZ, d.sensed = "sight", B.now, H.x, H.z, true
    d.def.onNotice(c, d, "sight")
  end
end

states.surface = {
  limit = 10, next = "lurk", tick = lookOut,
  enter = function(c, d)
    local r = random()
    d.anim = (r < 0.15 and CALL) or (r < 0.6 and LOOK) or REST
    d.loops = d.anim == REST and random(2, 3) or 1
    if d.anim == CALL then voice(c, CALLS[random(#CALLS)], 0.6) end
    -- it looks round, turning slowly to one side, up to a right angle off its bank (and back as it lurks again)
    local a = d.lookA + B.rnd(0.5, 1.6) * (random() < 0.5 and -1 or 1)
    d.sx, d.sz = d.hx + cos(a) * 30 * M, d.hz + sin(a) * 30 * M
  end,
  run = function(c, d)
    c:turnToward(d.sx, d.sz, 25)
    if hold(c, d, d.anim) then
      d.loops = d.loops - 1
      if d.loops <= 0 then B.set(c, d, "lurk") end
    end
  end,
}

states.shift = {
  limit = 6, next = "lurk",
  enter = function(c, d)
    local s = startSearch(d, d.hx, d.hz, 10 * M, 30 * M)
    s.avoidX, s.avoidZ = d.hx, d.hz
  end,
  run = function(c, d)
    hold(c, d, LURK)
    local found = searchStep(c, d)
    if found == "found" then
      B.set(c, d, "go", "along the shore")
    elseif found == "none" then
      B.set(c, d, "lurk", "stays")
    end
  end,
}

states.bask = {
  limit = 75, next = "go", stuck = 10, tick = lookOut,
  onStuck = function(c, d) B.set(c, d, "go", "cannot get out") end,
  enter = function(c, d) d.baskUntil, d.bestLeft = nil, nil end,
  run = function(c, d)
    local now = B.now
    if not d.baskUntil then                             -- out onto the bank
      local left = c:distanceTo(d.bx, d.bz)
      if left < 1.5 * M then
        d.baskUntil, d.anim = now + B.rnd(20, 45), REST
      elseif noProgress(d, left, 8) then
        return B.set(c, d, "go", "cannot get out")
      else
        return move(c, d, d.bx, d.bz, false, M)
      end
    end
    d.holding = true
    if now > d.baskUntil then return B.set(c, d, "go", "back into the water") end
    c:turnToward(d.hx, d.hz, 8)                         -- slowly round to face the water
    if B.play(c, d.anim) then d.anim = random() < 0.75 and REST or LOOK end
  end,
}

states.watch = {
  mode = "aware", track = true, sense = 0.25, limit = 90,
  next = function(c, d) wary(d) return "lurk" end,
  enter = function(c, d)
    local now = B.now
    if d.prev ~= "glide" then                           -- (its patience starts when he comes into its reach)
      d.patience, d.reachAt = d.patienceFor and now + d.patienceFor, nil
      d.glides, d.closing, d.prevHd = 0, 0, nil
    elseif d.patienceFor then
      d.patience = min(d.patience or 1e9, now + d.patienceFor)
    end
    d.patienceFor, d.facedAt, d.lastChance, d.outSince = nil, nil, nil, nil
    d.nerve = B.rnd(1.0, 2.2)
    d.boredAfter = B.rnd(25, 35)
    d.planAt = 0
  end,
  run = function(c, d)
    c:turnToward(d.lastX, d.lastZ, 35)
    hold(c, d, LURK)
  end,
  tick = function(c, d)
    if ambush(c, d) then return end
    local now = B.now
    -- he lingers at the water's edge, not looking its way: it glides closer under cover of the water
    if d.sensed and d.hd < GLIDE_FROM and d.closing < 0.3 * M and d.glides < 3 and now > d.planAt
       and not B.lookedAt(c, LOOKS_AT) then
      d.planAt = now + 1
      if approach(c, d) and distXZ(c.x, c.z, d.px, d.pz) > 8 * M and glideOn(c, d, d.px, d.pz) then
        return B.set(c, d, "glide", "he lingers by the water")
      end
    end
    if B.knows(d, 10) then
      if inReach(d) then
        d.outSince = nil
        d.reachAt = d.reachAt or now
        d.patience = d.patience or now + B.rnd(7, 12)
        -- he comes closer: it waits for him (its patience lasts, up to a minute in all)
        if d.closing > 0.5 * M then
          d.patience, d.lastChance = min(max(d.patience, now + 2), d.reachAt + 60), nil
        end
        local looking = d.sensed and B.lookedAt(c, LOOKS_AT)
        if now > d.patience and (d.sensed or now - d.shotAt < 12) then
          if not looking and d.hd < PATIENCE_BURST then return burst(c, d, "out of patience") end
          d.lastChance = d.lastChance or now + B.rnd(3, 6)
          if now > d.lastChance and d.hd < LAST_CHANCE then return burst(c, d, "out of patience") end
        end
      elseif d.sensed then
        d.outSince = d.outSince or now
        if now - d.outSince > d.boredAfter then        -- he keeps away: it settles, an eye on him
          wary(d)
          B.set(c, d, "lurk", "he keeps away")
          B.hush(c, d, 20)
          return
        end
      end
    end
    if not B.knows(d, 12) or (d.hd > 110 * M and not d.sensed) then
      wary(d)
      B.set(c, d, "lurk", "lost him")
    end
  end,
}

states.glide = {
  mode = "aware", track = true, sense = 0.25, limit = 30, next = "watch", stuck = 6,
  onStuck = function(c, d) B.set(c, d, "watch", "cannot get closer") end,
  enter = function(c, d)
    d.glides = d.glides + 1
    d.frozen, d.glideAgain, d.bestLeft = false, 0, nil
    d.planAt = B.now + 1.5
  end,
  exit = function(c, d) d.frozen = false end,
  run = function(c, d)
    if d.frozen then                                    -- he looks its way: still as a log
      d.holding = true
      c:turnToward(d.lastX, d.lastZ, 20)
      return hold(c, d, LURK)
    end
    d.holding = false
    if d.depth > d.swimAt then return move(c, d, d.px, d.pz) end   -- it swims where it is deep
    c:turnToward(d.px, d.pz, 40)
    B.play(c, LURK, GLIDE_SPEED)
  end,
  tick = function(c, d)
    if ambush(c, d) then return end
    local now = B.now
    if not B.knows(d, 8) then return B.set(c, d, "watch", "lost sight of him") end
    local looked = d.sensed and B.lookedAt(c, 0.9)
    if looked and not d.frozen and now > d.glideAgain then
      d.frozen, d.frozenUntil = true, now + B.rnd(3, 6)
    elseif d.frozen and (not looked or now > d.frozenUntil) then
      d.frozen, d.glideAgain = false, now + B.rnd(2, 4)
    end
    if now > d.planAt then                              -- he moves: the water nearest him again
      d.planAt = now + 1.5
      if not approach(c, d) then return B.set(c, d, "watch", "he left the water") end
    end
    local left = distXZ(c.x, c.z, d.px, d.pz)
    if left < 3 * M then return B.set(c, d, "watch", "as close as the water goes") end
    if not glideOn(c, d, d.px, d.pz) then return B.set(c, d, "watch", "too shallow ahead") end
    if not d.frozen and noProgress(d, left, 8) then return B.set(c, d, "watch", "no closer") end
  end,
}

states.startle = {
  mode = "aware", sense = 0.3, limit = 4, next = "watch",
  enter = function(c, d) d.startleUntil = B.now + B.rnd(2, 3) end,
  run = function(c, d)
    c:turnToward(d.lastX, d.lastZ, 90)
    hold(c, d, LOOK)
    if B.now > d.startleUntil then
      if random() < 0.33 and home(d) then return B.set(c, d, "slip", "slips away from the shot") end
      d.patienceFor = B.rnd(10, 16)
      B.set(c, d, "watch", "sinks low")
    end
  end,
}

states.slip = {
  mode = "aware", sense = 0.4, limit = 8,
  next = function(c, d) wary(d) return "lurk" end,
  enter = function(c, d)
    local s = startSearch(d, c.x, c.z, 12 * M, 70 * M)
    s.avoidX, s.avoidZ = d.hx, d.hz
    s.awayX, s.awayZ, s.awayBy = d.lastX, d.lastZ, distXZ(c.x, c.z, d.lastX, d.lastZ) + 25 * M
  end,
  run = function(c, d)
    local a = atan(c.z - d.lastZ, c.x - d.lastX)        -- it turns away from him, low in the water
    c:turnToward(c.x + cos(a) * 1000, c.z + sin(a) * 1000, 60)
    hold(c, d, LURK)
    local found = searchStep(c, d)
    if found == "found" then
      wary(d)
      d.hurry = true
      B.set(c, d, "go", "slips away")
    elseif found == "none" then
      wary(d)
      B.set(c, d, "lurk", "nowhere to go")
    end
  end,
}

states.burst = {
  mode = "hunt", limit = 3, next = "charge",
  enter = function(c, d)
    if d.depth < 20 or d.depth > d.swimAt then return B.set(c, d, "charge", "ashore") end
  end,
  run = function(c, d)
    c:turnToward(H.x, H.z, 240)
    if B.play(c, BURST, 0.5) then
      c.anim = RUN                                      -- (the burst ends in the run's first pose)
      B.set(c, d, "charge", "out of the water")
    end
  end,
}

-- one frame of the chase: the stock AI's (B.hunt), but in the water beyond its range or out of its senses the wade
-- or the swim (B.hunt's c:runTo cannot move in water)
local function chase(c, d)
  local def = d.def
  if d.depth > 20 then
    if not B.knows(d, def.chaseMemory) then return move(c, d, d.lastX, d.lastZ, true) end
    if d.hd > def.huntRange then return move(c, d, H.x, H.z, true) end
  end
  B.hunt(c, d)
end

local CLIMB = {arrive = 0, water = true}   -- c:runTo straight at him, up a steep bank (the stock run slides back)

states.charge = {
  mode = "hunt", track = true, sense = 0.25, limit = 75, next = "giveup", stuck = 5,
  onStuck = function(c, d)
    if d.climbs < 3 and d.hd < 60 * M then
      d.climbs, d.climbUntil = d.climbs + 1, B.now + 2.5
    else
      B.set(c, d, "giveup", "stuck")
    end
  end,
  enter = function(c, d)
    toCharge(c)
    if d.prev ~= "burst" and d.prev ~= "feed" then voice(c, "baryonyx_attack.wav") end
    d.best, d.bestAt, d.climbs, d.climbUntil = d.hd, B.now, 0, nil
    -- its leash runs from the water it came out of (its place, or where it glided to); far from its water (it came
    -- to a call, a kill) or without water, from here as a land predator's
    if d.prev ~= "feed" or not d.ax then
      d.ax, d.az, d.dryLeash = c.x, c.z, not home(d)
      if d.depth <= 20 and home(d) then
        if distXZ(c.x, c.z, d.hx, d.hz) < LEASH then d.ax, d.az = d.hx, d.hz else d.dryLeash = true end
      end
    end
  end,
  exit = function(c, d) d.climbUntil = nil end,
  run = function(c, d)
    if d.climbUntil then
      if B.now < d.climbUntil then
        c:runTo(H.x, H.z, CLIMB)
        return
      end
      d.climbUntil = nil
      toCharge(c)
    end
    chase(c, d)
    if B.killing(c, d) then B.set(c, d, "feed", "caught him") end
  end,
  tick = function(c, d)
    local now = B.now
    if d.hd < d.best - 3 * M then d.best, d.bestAt = d.hd, now end
    -- no closer for 5 s near him (a bank the stock run slides back from, a tree it circles): straight at him
    if not d.climbUntil and d.climbs < 3 and now - d.bestAt > 5 and d.hd < 40 * M and d.sensed then
      d.climbs, d.climbUntil = d.climbs + 1, now + 2.5
      B.log(c, d, "climbs at him (%d)", d.climbs)
    end
    local raging = now < d.rageUntil
    local out = distXZ(c.x, c.z, d.ax, d.az)
    if d.hd < 10 * M then                               -- (on him: no leash)
    elseif not d.dryLeash then
      local leash = raging and LEASH_HURT or LEASH
      if out > leash and d.depth < 20 then return B.set(c, d, "giveup", "too far from the water") end
      if out > 15 * M and distXZ(H.x, H.z, d.ax, d.az) > leash + 25 * M then
        return B.set(c, d, "giveup", "he got away from the water")
      end
    elseif out > (raging and 160 or 100) * M then
      return B.set(c, d, "giveup", "far enough")
    end
    if not B.knows(d, raging and 9 or 6) and d.hd > 20 * M then return B.set(c, d, "giveup", "lost him") end
    if now - d.bestAt > 14 and d.hd > 8 * M then return B.set(c, d, "giveup", "cannot get closer") end
  end,
}

states.feed = {
  mode = "hunt", keepDead = true, limit = 600, next = function(c, d) return resume(c, d) end,
  -- (entering a hunt state gives the stock AI the "just noticed" 2, which sends the Carnotaurus AI into its run: out
  -- of the kill, and with the hunter dead it would walk off from his body)
  enter = function(c, d) c.state = 1 end,
  run = function(c, d)
    c:stockAI()                                         -- the Carnotaurus' kill: it stays in its kill animation
    if H.alive and B.since(d) > 1.6 then               -- he lived through it: at him again
      c.anim = RUN
      B.set(c, d, "charge", "he is still alive")
    end
  end,
}

-- after giving up: back to its water; without one, hurt, it stalks him on; else it prowls
local function afterGiveup(c, d)
  if home(d) then return "retreat" end
  return B.now < d.rageUntil and "stalk" or "prowl"
end

states.giveup = {
  mode = "aware", track = true, limit = 5,
  next = function(c, d) return afterGiveup(c, d) end,
  run = function(c, d)
    c:turnToward(d.lastX, d.lastZ, 60)
    if hold(c, d, GROWL) then B.set(c, d, afterGiveup(c, d), "turns back") end
  end,
}

states.retreat = {
  mode = "aware", track = true, sense = 0.4, limit = 90, stuck = 10,
  next = function(c, d) wary(d) return "go" end,
  onStuck = function(c, d) wary(d) B.set(c, d, "go", "stuck") end,
  enter = function(c, d)
    d.bestLeft = nil
    d.glanceAt, d.glanceUntil = B.now + B.rnd(3, 6), nil
  end,
  run = function(c, d)
    if d.glanceUntil then                               -- a look back at him
      if B.now < d.glanceUntil then
        c:turnToward(d.lastX, d.lastZ, 70)
        hold(c, d, REST)
        return
      end
      d.glanceUntil, d.holding = nil, false
    end
    local left = c:distanceTo(d.hx, d.hz)
    if inWater(d) or left < 6 * M then                  -- at the water: in (calm: it re-submerges)
      wary(d)
      return B.set(c, d, "go", "back in the water")
    end
    if noProgress(d, left, 12) then
      wary(d)
      return B.set(c, d, "go", "no way back")
    end
    toWater(c, d, false)
  end,
  tick = function(c, d)
    if d.sensed and d.hd < 18 * M and d.recharges < 2 then
      d.recharges = d.recharges + 1
      return B.set(c, d, "charge", "he follows it")
    end
    if not d.glanceUntil and B.now > d.glanceAt and d.sensed then
      d.glanceAt = B.now + B.rnd(5, 9)
      d.glanceUntil, d.holding = B.now + B.rnd(1.2, 2), true
    end
  end,
}

states.prowl = {
  limit = 600, next = "seek",
  enter = function(c, d)
    d.seekAt = B.now + B.rnd(60, 120)
    d.restAt, d.restUntil = B.now + B.rnd(15, 40), 0
  end,
  run = function(c, d)
    local now = B.now
    if now < d.restUntil then return c:idle() end
    if now > d.restAt then
      d.restUntil, d.restAt = now + B.rnd(4, 10), now + B.rnd(25, 50)
    end
    B.stockCalm(c, d)
  end,
  tick = function(c, d)
    if B.now > d.seekAt then B.set(c, d, "seek", "looks for water again") end
  end,
}

local CREEP = {arrive = 0, speed = 0}
states.stalk = {
  mode = "aware", track = true, sense = 0.25, limit = 90, stuck = 10,
  next = function(c, d) return (B.knows(d, 5) and d.hd < 60 * M) and "charge" or resume(c, d) end,
  onStuck = function(c, d)                              -- no way to creep on: it springs from here, or gives up
    if B.knows(d, 5) and d.hd < 60 * M then return B.set(c, d, "charge", "springs early") end
    B.set(c, d, resume(c, d), "no way on")
  end,
  enter = function(c, d)
    d.frozen, d.creepUntil, d.bestLeft = false, 0, nil
  end,
  exit = function(c, d)
    d.frozen = false
    c.animSpeed = 1
  end,
  run = function(c, d)
    if d.frozen then
      c.animSpeed = 1
      c:turnToward(d.lastX, d.lastZ, 40)
      return B.play(c, REST)
    end
    if d.depth > 20 then                                -- a stream on the way: it wades (swims)
      c.animSpeed = 1
      return move(c, d, d.lastX, d.lastZ)
    end
    local k = B.now < d.rageUntil and 1 or 0.7          -- hurt: its full walk
    c.animSpeed = k
    CREEP.arrive, CREEP.speed = AMBUSH * 0.7, d.walkV * k
    c:walkTo(d.lastX, d.lastZ, CREEP)
  end,
  tick = function(c, d)
    local raging = B.now < d.rageUntil
    if d.sensed and (d.hd < AMBUSH or (raging and d.hd < 45 * M)) then return B.set(c, d, "charge", "springs") end
    if not B.knows(d, 20) then return B.set(c, d, resume(c, d), "lost him") end
    if not d.frozen and noProgress(d, distXZ(c.x, c.z, d.lastX, d.lastZ), 12)
       and distXZ(c.x, c.z, d.lastX, d.lastZ) > AMBUSH then
      return states.stalk.onStuck(c, d)
    end
    -- he looks its way: it freezes (4-8 s), then creeps on for a while even if he keeps looking
    local looked = not raging and d.sensed and d.hd < 90 * M and B.lookedAt(c, 0.92)
    local now = B.now
    if looked and not d.frozen and now > d.creepUntil then
      d.frozen, d.frozenUntil = true, now + B.rnd(4, 8)
    elseif d.frozen and (not looked or now > d.frozenUntil) then
      d.frozen, d.creepUntil = false, now + B.rnd(3, 5)
    end
    d.holding = d.frozen                               -- (the watchdog waits while it freezes)
  end,
}

states.answer = {
  limit = 7, next = "investigate",
  enter = function(c, d)
    -- the game answers a call with the call of the nearest calm creature of the species (3 times in 4), 2-4 s later:
    -- when that is this one, it calls with it
    local who, wait = hunt.get("callAnswer"), hunt.get("callAnswerTimer")
    d.answerAt = (who == c.index and wait and wait > 0) and B.now + max(0, wait - 0.3) or nil
    d.anim = LOOK
  end,
  run = function(c, d)
    c:turnToward(d.ix, d.iz, 60)
    if d.answerAt and B.now >= d.answerAt then d.answerAt, d.anim = nil, CALL end
    local looped = hold(c, d, d.anim)
    if (looped and d.anim == CALL) or (not d.answerAt and d.anim == LOOK and B.since(d) > 1.5) then
      B.set(c, d, "investigate", "comes to the call")
    end
  end,
}

states.investigate = {
  limit = 150, next = function(c, d) return resume(c, d) end, stuck = 10,
  onStuck = function(c, d)                              -- in its way: the Carnotaurus' walk round it (or swimming)
    if d.goStock then return B.set(c, d, resume(c, d), "no way there") end
    d.goStock = true
  end,
  enter = function(c, d)
    d.arrivedAt, d.loops, d.bestLeft = nil, 0, nil
    d.giveUpAt = B.now + distXZ(c.x, c.z, d.ix, d.iz) / (2 * M) + 20
  end,
  run = function(c, d)
    local now = B.now
    if d.arrivedAt then                                 -- there: it looks round, or feeds on the body
      d.holding = true
      local carrion = d.ikind == "carrion"
      if carrion then c:turnToward(d.ix, d.iz, 60) end
      if hold(c, d, (carrion and d.loops > 0) and EAT or LOOK) then
        d.loops = d.loops + 1
        if d.loops >= (carrion and 4 or 1) then B.set(c, d, resume(c, d), carrion and "fed" or "nothing there") end
      end
      return
    end
    local left = c:distanceTo(d.ix, d.iz)
    if left < d.iarrive then
      d.arrivedAt = now
    elseif now > d.giveUpAt or noProgress(d, left, 15) then
      B.set(c, d, resume(c, d), "gave up the way")
    else
      move(c, d, d.ix, d.iz, false, d.iarrive * 0.8)
    end
  end,
}

states.look = {
  limit = 5, next = function(c, d) return d.afterLook or resume(c, d) end,
  enter = function(c, d) d.lookUntil = B.now + B.rnd(2.5, 4) end,
  exit = function(c, d) d.afterLook = nil end,
  run = function(c, d)
    c:turnToward(d.ix, d.iz, 60)
    hold(c, d, LOOK)
    if B.now > d.lookUntil then B.set(c, d, d.afterLook or resume(c, d), "looked") end
  end,
}

-- ---- what it perceives ----

-- the states in the water (where it watches and bursts out), the calm ones (they answer a call, go to a kill)
local WATER = {lurk = true, fish = true, eat = true, surface = true, shift = true, watch = true, glide = true,
               startle = true, slip = true}
local CALM = {lurk = true, fish = true, eat = true, surface = true, shift = true, bask = true, prowl = true,
              seek = true}
local ATTACK = {burst = true, charge = true, feed = true}

local function onHit(c, d, hit)
  local s = d.state
  if hit.by ~= "hunter" then                           -- a fight or a script: it looks where it came from
    if CALM[s] or s == "go" then
      d.ix, d.iz = hit.x, hit.z
      B.set(c, d, "look", "hurt")
    end
    return
  end
  d.rageUntil = B.now + RAGE
  if ATTACK[s] then return end
  if d.hd > HIT_CHARGE then                            -- out of its range: away (the Carnotaurus turns away too)
    if not home(d) then
      if s ~= "stalk" then B.set(c, d, "stalk", "shot from afar") end
    elseif inWater(d) and distXZ(c.x, c.z, d.hx, d.hz) < 25 * M then
      if s ~= "slip" then B.set(c, d, "slip", "shot from afar") end
    else
      wary(d)
      d.hurry = true
      if s ~= "go" then B.set(c, d, "go", "shot from afar: to the water") end
    end
    return
  end
  B.set(c, d, "burst", "shot")                          -- (burst: on land at once the charge)
end

local function onNoise(c, d, noise)
  local s = d.state
  if ATTACK[s] or s == "giveup" then return end
  if noise.dist < AMBUSH then return B.set(c, d, "burst", "a shot close by") end
  if WATER[s] then
    if s == "glide" or s == "slip" or s == "startle" then return end
    local reach = noise.dist < REACH or (home(d) and distXZ(d.hx, d.hz, noise.x, noise.z) < REACH)
    if reach then                                       -- he gave himself away in its reach: it loses patience
      d.shotAt = B.now
      if s == "watch" then
        d.patience = min(d.patience or 1e9, B.now + B.rnd(1.5, 3))
        return
      end
      d.patienceFor = B.rnd(1.5, 3)
      return B.set(c, d, "watch", string.format("a shot %.0f m away", noise.dist / M))
    end
    if s == "watch" then return end
    return B.set(c, d, "startle", string.format("a shot %.0f m away", noise.dist / M))
  end
  if s == "stalk" or s == "retreat" then return end
  if home(d) and (s ~= "prowl" and s ~= "investigate" or distXZ(c.x, c.z, d.hx, d.hz) < 50 * M) then
    if s ~= "go" then B.set(c, d, "go", "a shot: into the water") end
    d.hurry, d.afterGo = true, "watch"                  -- ashore: back into the water, then it watches him
    return
  end
  B.set(c, d, "stalk", "a shot")
end

local function onNotice(c, d, cause)
  local s = d.state
  if not CALM[s] and s ~= "go" and s ~= "investigate" and s ~= "answer" and s ~= "look" then return end
  if WATER[s] and inWater(d) then
    if d.hd < STRIKE then return B.set(c, d, "burst", cause) end
    return B.set(c, d, "watch", cause)
  end
  if d.hd < AMBUSH then return B.set(c, d, "charge", cause) end
  if home(d) and distXZ(c.x, c.z, d.hx, d.hz) < 50 * M then
    -- on its bank or on the way: it hurries back into the water and watches him from there
    if s == "bask" then voice(c, "baryonyx_alert.wav", 0.8) end
    if s == "go" then
      B.hush(c, d, 4)
    else
      B.set(c, d, "go", "into the water: " .. cause)
    end
    d.hurry, d.afterGo = true, "watch"
    return
  end
  B.set(c, d, "stalk", cause)                           -- prowl, seek, far from its water
end

local function onCall(c, d, call)
  if not CALM[d.state] then return end
  d.ix, d.iz, d.iarrive, d.ikind = call.x + B.rnd(-14, 14) * M, call.z + B.rnd(-14, 14) * M, 6 * M, "call"
  B.set(c, d, "answer", string.format("the call, %.0f m", call.dist / M))
end

local function onAlarm(c, d, alarm)
  local s = d.state
  if not CALM[s] then return end
  d.ix, d.iz = alarm.x, alarm.z
  if alarm.kind == "kill" then                          -- a kill near it: carrion (it looks first from the water)
    d.ikind, d.iarrive = "carrion", 5 * M
    if WATER[s] then
      d.afterLook = random() < 0.6 and "investigate" or nil
      return B.set(c, d, "look", "a kill nearby")
    end
    return B.set(c, d, "investigate", "a kill nearby")
  end
  B.set(c, d, "look", alarm.kind)                      -- one of its kind died: it looks that way
end

local function onHunterGone(c, d)
  if not H.alive and ATTACK[d.state] and d.hd < 12 * M then return B.set(c, d, "feed", "killed him") end
  B.set(c, d, resume(c, d), "hunter gone")
end

return B.define{
  species = "baryonyx",
  start = "seek",
  states = states,
  sense = 0.3,
  hearSteps = 18 * M,                -- his running steps: x its hearing 0.7 = 13 m
  touch = 4 * M,
  hearWalk = 20 * M,                 -- lurking, it feels a walking hunter's steps on the bank within 14 m
  huntRange = 72 * M,                -- the Carnotaurus AI chases within 83 m of its jaws (it walks away beyond)
  keepNear = 25 * M,                 -- charging, it keeps him within 25 m whatever its senses say
  chaseMemory = 5,
  lunge = 760,                       -- the Carnotaurus' reach (600 from a point 108 ahead), and a little
  deathNearby = 45 * M,
  killAnim = KILL,
  calmHush = 5,                      -- back in the shallows it settles before it watches again
  onHit = onHit, onNoise = onNoise, onNotice = onNotice, onCall = onCall, onAlarm = onAlarm,
  onHunterGone = onHunterGone,
  init = function(c, d)
    d.homeTries, d.recharges, d.glides, d.closing = 0, 0, 0, 0
    d.rageUntil, d.waryUntil, d.shotAt = -1, -1, -1e9
    d.walkV = (ai.anims(c).walkSpeed or 300) * c.scale  -- units / s
    c.animSpeed = 1
  end,
}

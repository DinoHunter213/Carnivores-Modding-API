-- Diplodocus: a gentle giant in small herds, built on the pack's brain module (brains/common.lua: senses, events,
-- modes, the state helper with time limits and a watchdog). main.lua gives it to every Diplodocus; it runs in place of
-- the Amargasaurus AI the species is built on and hands that AI what it does best: the elder's wandering walk with its
-- idles (it stops now and then to raise its neck, browse, stand) and the way round trees, rocks and slopes.
--
-- It notices the hunter the way the original plant eaters do (the game's sight and smell test with the wind,
-- camouflage and cover scent; poor eyes, sight 0.45, smell 0.55), feels a hunter within 24 m, hears him run within
-- 36 m and his shots as far as each weapon's noise carries, answers the Diplodocus call and is alarmed by a death in
-- its herd.
--
-- The herd: the Diplodocus within 70 m of each other; the oldest of them (the lowest id) is the elder, and stays a
-- member's elder up to 150 m (a herd scattered by a stampede comes together again). The elder grazes and roams, the
-- others keep their own place behind its left or right flank (14-21 m off) and follow it.
--
--   graze     long spells at one place (25-70 s): the head down to low plants (eat), the neck high to browse and look
--             round (idle_active), standing (idle_passive); every 10-25 s a few steps on (3-6 s). A herd member
--             whose elder moved on follows it 0.5-4 s later.
--   roam      the elder walks to a new place 30-90 m away as the Amargasaurus AI picks one (a good place: no steep
--             slope, water or trees; away from where it last knew the hunter), with the Amargasaurus' own walk and
--             its idles; rarely a contact call as it sets out
--   follow    a herd member walks to its place beside the elder, waits when it got ahead, catches up at its heavy
--             amble when it fell behind (40 m), calls when left far behind; blocked, it takes the elder's own way,
--             then the stock walk; it cannot reach the herd: it goes its own way for a minute or two
--   approach  the Diplodocus call: the elder leads the herd to 20-30 m of the caller, then grazes there, looking round
--   alert     it noticed the hunter (beyond 24 m), heard a shot beyond its stampede range, or a herd member looked up:
--             it stops, turns to him and raises its neck (4-8 s; its herd looks up too, a moment later). He keeps
--             coming, stays within 60 m or it heard a shot: the herd moves off; he is gone: it grazes again
--   leave     the herd walks away from him together (20-35 s, one way for all of them: the elder's), then grazes
--   warn      a hunter within 24 m: it stops and rumbles (diplodocus_threat), turns its tail to him and walks slowly
--             away. Close behind it or beside its flank (within 12 m of its hips, not in front of its shoulders):
--   whip      the tail lashes to his side (whip_left / whip_right, the crack of diplodocus_whip, often an angry
--             bellow): a lash still in reach as it passes (0.25-0.55 s) takes 70 health (creature_attack below; the
--             hunter has 128: a full-health hunter survives one). One lash per creature per 3.5 s, one hit per 2 s
--             for all of them. Then it warns again or moves off.
--   rear      hurt: it rears up on its hind legs with a bellow (rear), then stampedes
--   startle   its herd stampedes, a herd member died, a shot close by (within 45 m, or half the shot's reach): the head
--             comes up, after 0.2-1.1 s (some bellow) it stampedes
--   flee      the stampede: its run (a heavy fast amble) away from the danger, the herd in one direction (each also
--             away from him itself: none runs past him; a member far from the elder drawn back to it), 20-32 s
--   settle    it slows down, turns and looks back (5-9 s): the hunter still near: the herd moves off; else it grazes
--
-- The ways it chooses (leave, flee, walking away from him, steps, a member's place, the call) lead over ground the
-- game's own place test accepts (no water, steep slope or wood), turned up to 90 degrees to find it; on the way, no
-- headway for 1.6 s turns it further (the watchdog, seconds later, too). Every state has a time limit, the moving ones
-- a watchdog. A hit is always answered (rear and stampede). Distances are game units: 128 = 1 m; the creature's reach
-- scales with its size (c.scale 0.91-1.09).

local B = require("brains.common")
local M = B.M
local H = B.H
local sqrt, sin, cos, rad, abs, max, min, random = math.sqrt, math.sin, math.cos, math.rad, math.abs, math.max,
                                                   math.min, math.random

local SPECIES = "diplodocus"

-- its animations (diplodocus.cat: the Amargasaurus' slots 0-6, then this brain's)
local RUN, WALK, IDLE_ACTIVE, IDLE_PASSIVE, EAT = 0, 1, 3, 4, 5
local WHIP_LEFT, WHIP_RIGHT, REAR = 7, 8, 9

local WARN_DIST = 24 * M         -- the hunter this close (x scale): it warns him
local WHIP_REACH = 12 * M        -- ... this close to its hips, not in front of its shoulders: the whip
local HIT_REACH = 13.5 * M       -- he is hit if still this close to its hips when the lash passes
local HIT_FROM, HIT_TO = 0.25, 0.55   -- the part of the whip where the lash sweeps past (seconds into it)
local SHOULDERS = 2.5 * M        -- the shoulders are this far in front of its middle (x scale)
local HIPS = 2.0 * M             -- the hips are this far behind it
local WHIP_DAMAGE = 70           -- health one lash takes (the hunter has 128)
local WHIP_COOLDOWN = 3.5        -- seconds before the same Diplodocus lashes again
local LASH_PAUSE = 2             -- seconds between two hits of any Diplodocus (a herd lashing at once hits once)
local STAMPEDE_SHOT = 45 * M     -- a shot this close (or within half of its reach) makes the herd stampede
local FOLLOW_DIST = 70 * M       -- herd members this close follow the elder ...
local KEEP_DIST = 150 * M        -- ... and keep following it this far
local HERD_DIST = 90 * M         -- a stampede reaches the herd members this close
local STOCK_SAFE = 36 * M        -- the Amargasaurus' calm AI bolts from a hunter within 31.6 m: closer, it walks itself

local MOVING = {roam = true, approach = true, follow = true, leave = true}
local CALM = {graze = true, roam = true, follow = true, approach = true}
local PANIC = {rear = true, startle = true, flee = true}
-- grazing: mostly eating low plants, now and then the neck high or just standing
local GRAZE = {EAT, EAT, EAT, EAT, IDLE_PASSIVE, IDLE_PASSIVE, IDLE_ACTIVE, IDLE_ACTIVE}
local CALLS = {"diplodocus_call_a.wav", "diplodocus_call_b.wav", "diplodocus_call_c.wav"}

local HERD_LEAVES = "the herd moves off"   -- (a leave for this reason is not passed on: no chain through a crowd)
local lastLash = -100            -- when a lash last hit the hunter (B.now)

-- ---- helpers ----

local function voice(c, name, volume, radius)
  sound.playAt(name, c.x, c.y + 4 * M, c.z, volume or 1.0, radius or 16000)
end

-- its heading (x, z) from its yaw (the same convention as player.forward)
local function forward(c)
  local y = rad(c.yaw)
  return sin(y), -cos(y)
end

-- the Amargasaurus AI may run this frame (it runs from a hunter within 31.6 m, whatever the brain wants)
local function stockSafe(c)
  local dx, dz = c.x - H.x, c.z - H.z
  return dx * dx + dz * dz > STOCK_SAFE * STOCK_SAFE
end

-- one frame toward (x, z) (B.goTo: the toolkit's walk / run round obstacles, wading through shallows); the stock
-- walk (d.goStock, a watchdog's fallback) only where the Amargasaurus AI will not bolt
local function go(c, d, x, z, run, arrive)
  local stock = d.goStock
  if stock and not run and not stockSafe(c) then d.goStock = nil end
  B.goTo(c, d, x, z, run, arrive)
  d.goStock = stock
end

-- a place it may walk to (the game's own test, as for the places its AI picks: no water, no steep slope, no trees)
local goodPlace = ai.goodPlace
local TYPE = 0                   -- (its character type, set by init)
local function good(x, z) return goodPlace(x, z, TYPE) end

-- a direction near (ax, az) whose way (dist) leads over good ground (no water, cliff or wood 6 m on, at a third, two
-- thirds and the end of it): straight on, else turned 30, 60, 90 degrees (to the side `side` first); none: straight on
-- (B.goTo wades through shallows; the watchdog turns it on)
local TURNS = {0, 0.5, 1.0, 1.6}
local function openWay(x, z, ax, az, dist, side)
  for i = 1, #TURNS do
    for k = 1, i == 1 and 1 or 2 do
      local a = TURNS[i] * (k == 1 and side or -side)
      local ca, sa = cos(a), sin(a)
      local bx, bz = ax * ca - az * sa, ax * sa + az * ca
      if good(x + bx * 6 * M, z + bz * 6 * M) and good(x + bx * dist, z + bz * dist)
         and good(x + bx * dist * 0.66, z + bz * dist * 0.66) and good(x + bx * dist * 0.33, z + bz * dist * 0.33) then
        return bx, bz
      end
    end
  end
  return ax, az
end

-- a standing animation to go on with (an idle it plays now, else standing)
local function standing(c)
  local a = c.anim
  if a == EAT or a == IDLE_ACTIVE or a == IDLE_PASSIVE then return a end
  return IDLE_PASSIVE
end

-- turns to face (x, z) as a big animal does: a few steps round (its walk, on the spot) while it is far off (more
-- than 40 degrees, on to 8), else it stands with anim (no turning: no sliding round on the spot)
local function face(c, d, x, z, anim)
  local turning = d.turning
  local left = c:turnToward(x, z, turning and 70 or 0)
  if turning then turning = left > 8 else turning = left > 40 end
  d.turning = turning
  return B.play(c, turning and WALK or anim)
end

-- ---- the herd ----

-- the elder: the oldest (lowest id) living Diplodocus within FOLLOW_DIST, itself when none is older; its own elder
-- stays its elder within KEEP_DIST (a herd scattered by a stampede comes together again); looked up every 4-6 s (or
-- when the elder died)
local function elderOf(c, d)
  local e = d.elder
  local now = B.now
  if e and now < d.herdAt and (e == c or (e.valid and e.alive)) then return e end
  d.herdAt = now + 4 + 2 * random()
  local best, bid = c, c.id
  local x, z, r2, k2 = c.x, c.z, FOLLOW_DIST * FOLLOW_DIST, KEEP_DIST * KEEP_DIST
  for _, o in ipairs(B.members(SPECIES)) do
    local oid = o.id
    if oid < bid then
      local d2 = (o.x - x) ^ 2 + (o.z - z) ^ 2
      if d2 < r2 or (o == e and d2 < k2) then best, bid = o, oid end
    end
  end
  d.elder = best
  return best
end

-- the herd's way away from danger: decided once per alarm by the first member (seen from the elder), kept in the
-- elder's record for 10 s, so that the herd runs one way
local function herdWay(c, d)
  local e = elderOf(c, d)
  local h = B.record(e) or d
  local now = B.now
  if h.wayAt and now - h.wayAt < 10 then return h end
  local ax, az = e.x - d.lastX, e.z - d.lastZ
  local l = sqrt(ax * ax + az * az)
  if l < M then
    ax, az = forward(e)
    l = 1
  end
  h.wayX, h.wayZ, h.wayAt, h.waySide = ax / l, az / l, now, random() < 0.5 and -1 or 1
  return h
end

-- a target dist away from the danger (d.lastX / Z: where it knows him, the shot, the body): the herd's way, its own way
-- away from him mixed in (more where the herd's way leads toward him: none runs past him), a herd member far from its
-- elder drawn to it (not toward him), turned by d.bend (round what blocked it)
local function awayTarget(c, d, dist)
  local x, z = c.x, c.z
  local ax, az = x - d.lastX, z - d.lastZ
  local l = sqrt(ax * ax + az * az) + 1
  ax, az = ax / l, az / l
  local h = herdWay(c, d)
  local wx, wz = h.wayX, h.wayZ
  local own = (ax * wx + az * wz < 0.2) and 1.5 or 0.5
  local e = d.elder
  ax, az = wx + ax * own, wz + az * own
  if e and e ~= c and e.valid and e.alive then
    local ex, ez = e.x - x, e.z - z
    local el = sqrt(ex * ex + ez * ez) + 1
    if el > 20 * M and (ex * (x - d.lastX) + ez * (z - d.lastZ)) / el > -0.3 * l then
      local w = min(1.2, (el - 20 * M) / (25 * M))
      ax, az = ax + ex / el * w, az + ez / el * w
    end
  end
  local bend = d.bend
  if bend then
    local cb, sb = cos(bend), sin(bend)
    ax, az = ax * cb - az * sb, ax * sb + az * cb
  end
  l = sqrt(ax * ax + az * az) + 1e-3
  ax, az = openWay(x, z, ax / l, az / l, dist, h.waySide or 1)
  d.tx, d.tz = x + ax * dist, z + az * dist
end

-- its own quick check on the way (the watchdog waits seconds): no headway over 4 sense ticks (moving less than `step`
-- a tick: walled in by a slope, wood, water) -> the next way turned 45-80 degrees further (at most 115 off its way)
local function headway(c, d, step)
  local x, z, px, pz = d.x, d.z, d.px, d.pz            -- (d.x / d.z: where the module's tick found it now)
  d.px, d.pz = x, z
  if not px then return end
  if (x - px) ^ 2 + (z - pz) ^ 2 < step * step then
    d.slow = d.slow + 1
    if d.slow >= 4 then
      local bend = (d.bend or 0) + (random() < 0.5 and -1 or 1) * B.rnd(0.8, 1.4)
      d.slow, d.bend, d.retargetAt = 0, max(-2, min(2, bend)), 0
    end
  else
    d.slow = 0
  end
end

-- a herd member's place: beside and behind the elder's flank (d.slotA: radians off its heading, d.slotR: distance);
-- while the herd walks it aims a little ahead of it (walking beside the elder), waits when it got ahead, catches up
-- when it fell behind; at a standing elder it goes to its place and grazes
local function followTarget(c, d)
  local e = elderOf(c, d)
  if e == c then return B.set(c, d, "graze", "leads the herd now") end
  local ed = B.record(e)
  local moving = ed and MOVING[ed.state]
  local fx, fz = forward(e)
  local ca, sa = cos(d.slotA), sin(d.slotA)
  local r = d.slotR
  local sx, sz = e.x + (fx * ca - fz * sa) * r, e.z + (fx * sa + fz * ca) * r
  if not good(sx, sz) then sx, sz = (sx + e.x) * 0.5, (sz + e.z) * 0.5 end   -- no ground for it: nearer the elder
  if d.direct then sx, sz = e.x, e.z end                -- (the watchdog: the way the elder went)
  local dx, dz = sx - c.x, sz - c.z
  local left = sqrt(dx * dx + dz * dz)
  if d.direct and left < d.slotR then d.direct = false end
  if moving then
    d.wait = left < 14 * M and dx * fx + dz * fz < -4 * M
    d.tx, d.tz = sx + fx * 8 * M, sz + fz * 8 * M
  else
    if left < 4 * M then return B.set(c, d, "graze", "with the herd") end
    d.wait = false
    d.tx, d.tz = sx, sz
  end
  if d.catchUp then d.catchUp = left > 10 * M else d.catchUp = left > 40 * M end
  d.holding = d.wait or left < 5 * M                     -- (the watchdog waits while it stands at its place)
  if d.catchUp and left > 40 * M and B.now - d.calledAt > 90 and random() < 0.3 then
    d.calledAt = B.now
    voice(c, CALLS[random(#CALLS)], 0.5, 24000)          -- left behind: a contact call
  end
end

-- the elder's next place: as the Amargasaurus AI picks one (c:wander: 30-90 m off, a good place); knowing where the
-- hunter was in the last 3 minutes it takes the farthest from there of three
local function pickPlace(c, d)
  local avoid = B.knows(d, 180)
  local best, bx, bz
  for _ = 1, avoid and 3 or 1 do
    local x, z = c:wander(8048)
    if x then
      local score = avoid and -((x - d.lastX) ^ 2 + (z - d.lastZ) ^ 2) or 0
      if not best or score < best then best, bx, bz = score, x, z end
    end
  end
  if not bx then return false end
  d.tx, d.tz = bx, bz
  return true
end

-- ---- the states ----

local states = {}

states.graze = {
  sense = 0.5, limit = 150,
  next = function(c, d) return elderOf(c, d) == c and "roam" or "graze" end,
  enter = function(c, d)
    local now = B.now
    local p = d.prev
    d.anim = (MOVING[p] or p == "settle") and IDLE_ACTIVE or GRAZE[random(#GRAZE)]   -- arriving: it looks round
    d.grazeUntil = now + B.rnd(25, 70)
    d.stepAt = now + B.rnd(10, 25)
    d.sx, d.followAt = nil, nil
    local e = elderOf(c, d)
    d.ex, d.ez, d.leads = e.x, e.z, e == c
  end,
  run = function(c, d)
    if d.sx then                                        -- a few steps on to new plants
      if B.now < d.stepUntil then return go(c, d, d.sx, d.sz, false, 3 * M) end
      d.sx = nil
    end
    if B.play(c, d.anim) then
      local now = B.now
      if d.leads and now > d.grazeUntil then return B.set(c, d, "roam", "done grazing") end
      if now > d.stepAt then                            -- (toward a point well ahead, a few seconds: no circling)
        d.stepAt = now + B.rnd(10, 25)
        local a = rad(c.yaw) + B.rnd(-0.35, 0.35)
        local sx, sz = c.x + sin(a) * 20 * M, c.z - cos(a) * 20 * M
        if good(sx, sz) and good((sx + c.x) * 0.5, (sz + c.z) * 0.5) then
          d.sx, d.sz, d.stepUntil = sx, sz, now + B.rnd(3, 6)
        end
      end
      d.anim = GRAZE[random(#GRAZE)]
    end
  end,
  tick = function(c, d)
    local e = elderOf(c, d)
    d.leads = e == c
    if d.leads then return end
    local now = B.now
    if d.followAt then
      if now >= d.followAt then B.set(c, d, "follow", "the herd moves on") end
      return
    end
    local ex, ez = e.x, e.z
    if (ex - d.ex) ^ 2 + (ez - d.ez) ^ 2 > (16 * M) ^ 2 or (ex - c.x) ^ 2 + (ez - c.z) ^ 2 > (34 * M) ^ 2 then
      d.followAt = now + B.rnd(0.5, 4)                  -- a moment later it lifts its head and follows
    end
  end,
}

states.roam = {
  sense = 0.5, limit = 150, next = "graze", stuck = 15,
  onStuck = function(c, d) B.set(c, d, "graze", "no way there") end,
  enter = function(c, d)
    if not pickPlace(c, d) then return B.set(c, d, "graze", "no place to go") end
    if c.anim ~= WALK then c.anim = WALK end            -- it sets out (the stock AI would finish its idles first)
    if B.now - d.calledAt > 90 and random() < 0.12 then
      d.calledAt = B.now
      voice(c, CALLS[random(#CALLS)], 0.45, 24000)
    end
  end,
  run = function(c, d)
    local tx, tz = d.tx, d.tz
    local dx, dz = tx - c.x, tz - c.z
    if dx * dx + dz * dz < (7 * M) ^ 2 then return B.set(c, d, "graze", "arrived") end
    if stockSafe(c) then
      B.stockTo(c, d, tx, tz)                           -- the Amargasaurus' walk, its idles now and then
      d.holding = c.anim ~= WALK
    else
      d.holding = nil
      go(c, d, tx, tz, false, 3 * M)
    end
  end,
}

states.follow = {
  sense = 0.4, limit = 240, next = "graze", stuck = 8,
  onStuck = function(c, d)                              -- water, a cliff between: the elder's own way, the stock walk,
    d.turns = d.turns + 1                               -- then it gives up
    if d.turns == 1 then
      d.direct = true
    elseif d.turns == 2 then
      d.goStock = true
    else                                                -- it goes its own way for a while (and may find the herd)
      d.elder, d.herdAt = c, B.now + B.rnd(60, 120)
      B.set(c, d, "graze", "cannot reach the herd")
    end
  end,
  enter = function(c, d)
    d.catchUp, d.wait, d.direct, d.turns = false, false, false, 0
    followTarget(c, d)
  end,
  run = function(c, d)
    if d.wait then return B.play(c, standing(c)) end
    go(c, d, d.tx, d.tz, d.catchUp, 2 * M)
  end,
  tick = followTarget,
  exit = function(c, d) d.wait, d.holding = false, nil end,
}

states.approach = {
  sense = 0.4, limit = 240, next = "graze", stuck = 12,
  onStuck = function(c, d)                              -- the stock walk's own way, then it gives up
    if d.goStock then return B.set(c, d, "graze", "no way to the call") end
    d.goStock = true
  end,
  enter = function(c, d)
    d.giveUpAt = B.now + c:distanceTo(d.cx, d.cz) / (1.2 * M) + 30
  end,
  run = function(c, d)
    local dx, dz = d.cx - c.x, d.cz - c.z
    if dx * dx + dz * dz < (6 * M) ^ 2 then return B.set(c, d, "graze", "came to the call") end
    if B.now > d.giveUpAt then return B.set(c, d, "graze", "gave up the way") end
    go(c, d, d.cx, d.cz, false, 4 * M)
  end,
}

states.alert = {
  mode = "aware", track = true, sense = 0.4, limit = 20, next = "leave",
  enter = function(c, d)
    local now = B.now
    d.lookAt = now + (d.alertDelay or 0)
    d.alertDelay = nil
    d.alertUntil = d.lookAt + B.rnd(4, 8)
    d.alertHd = d.hd
  end,
  run = function(c, d)
    if B.now < d.lookAt then return B.play(c, standing(c)) end
    face(c, d, d.lastX, d.lastZ, IDLE_ACTIVE)           -- to him, the neck high, looking
  end,
  tick = function(c, d)
    if d.sensed and d.hd < WARN_DIST * d.scale then return B.set(c, d, "warn", "he came close") end
    local now = B.now
    if d.sensed and d.hd < d.alertHd - 8 * M then return B.set(c, d, "leave", "he comes closer") end
    if now < d.alertUntil then return end
    if B.knows(d, 3) then
      if d.hd < 60 * M then return B.set(c, d, "leave", "he is too near") end
      d.alertUntil = now + 3                            -- it keeps an eye on him (at the limit it moves off)
    elseif d.shot then
      B.set(c, d, "leave", "a shot")
    elseif not B.knows(d, 5) then
      B.set(c, d, "graze", "nothing there")
    end
  end,
  exit = function(c, d) d.shot = nil end,
}

states.leave = {
  mode = "aware", track = true, sense = 0.4, limit = 60, next = "graze", stuck = 6, keepDead = true,
  enter = function(c, d, why)
    d.leaveUntil, d.retargetAt, d.bend, d.turns, d.px, d.slow = B.now + B.rnd(20, 35), 0, nil, 0, nil, 0
    if why ~= HERD_LEAVES and d.prev ~= "warn" and d.prev ~= "whip" then   -- its herd goes too (the elder's way)
      B.alarm(SPECIES, c.x, c.z, FOLLOW_DIST, {kind = "leave", x = d.lastX, z = d.lastZ, from = c})
    end
  end,
  onStuck = function(c, d)                              -- something in the way: another heading
    d.turns = d.turns + 1
    if d.turns > 3 then return B.set(c, d, "graze", "no way on") end
    d.bend, d.retargetAt = (random() < 0.5 and -1 or 1) * B.rnd(0.8, 1.6), 0
  end,
  run = function(c, d)
    local now = B.now
    if now >= d.retargetAt then
      d.retargetAt = now + 4
      awayTarget(c, d, 60 * M)
    end
    go(c, d, d.tx, d.tz, false, 4 * M)
  end,
  tick = function(c, d)
    if d.sensed and d.hd < WARN_DIST * d.scale and not c.tame then return B.set(c, d, "warn", "he came close") end
    if c.anim == WALK then headway(c, d, 0.2 * M) end
    if B.now > d.leaveUntil then
      if B.knows(d, 4) and d.hd < 45 * M and B.since(d) < 45 then
        d.leaveUntil = B.now + 8                        -- he is still near: on a little further
      else
        B.set(c, d, "graze", "moved off")
      end
    end
  end,
}

states.warn = {
  mode = "aware", track = true, sense = 0.25, limit = 40, next = "leave",
  enter = function(c, d)
    local now = B.now
    if d.prev == "whip" then
      d.awayAt, d.warnAt = now, now - 1                 -- after a lash it walks on at once
    else
      d.awayAt, d.warnAt = now + B.rnd(1.2, 1.8), now
    end
    d.retargetAt, d.farSince = 0, nil
    if now - d.rumbleAt > 10 then
      d.rumbleAt = now
      voice(c, "diplodocus_threat.wav", 1.0, 12000)
    end
  end,
  run = function(c, d)
    local now = B.now
    if H.visible and now >= d.coolUntil and now - d.warnAt > 0.8 and not d.tame then
      -- he is close behind it or beside its flank (not in front of its shoulders): the whip
      local s = d.scale
      local fx, fz = forward(c)
      local dx, dz = H.x - c.x, H.z - c.z
      if dx * fx + dz * fz < SHOULDERS * s and abs(H.y - c.y) < 8 * M then
        local px, pz = dx + fx * HIPS * s, dz + fz * HIPS * s
        if px * px + pz * pz < (WHIP_REACH * s) ^ 2 then
          d.whip = (dx * fz - dz * fx) >= 0 and WHIP_LEFT or WHIP_RIGHT   -- (its left: (forward.z, -forward.x))
          return B.set(c, d, "whip", string.format("%.1f m from its hips, on its %s", sqrt(px * px + pz * pz) / M,
                                                   d.whip == WHIP_LEFT and "left" or "right"))
        end
      end
    end
    if now < d.awayAt then                              -- it stops and rumbles, turning its tail to him
      return face(c, d, 2 * c.x - H.x, 2 * c.z - H.z, IDLE_PASSIVE)
    end
    if now >= d.retargetAt then                         -- then walks slowly away from him (its tail to him)
      d.retargetAt = now + 3
      local x, z = c.x, c.z
      local ax, az = x - H.x, z - H.z
      local l = sqrt(ax * ax + az * az) + 1
      ax, az = openWay(x, z, ax / l, az / l, 30 * M, d.slotA > 0 and 1 or -1)
      d.tx, d.tz = x + ax * 30 * M, z + az * 30 * M
    end
    go(c, d, d.tx, d.tz, false, 3 * M)
  end,
  tick = function(c, d)
    d.tame = c.tame
    if d.hd > WARN_DIST * d.scale * 1.3 then
      d.farSince = d.farSince or B.now
      if B.now - d.farSince > 2 then return B.set(c, d, B.knows(d, 4) and "leave" or "graze", "he keeps away") end
    else
      d.farSince = nil
    end
    if not B.knows(d, 6) then B.set(c, d, "graze", "lost him") end
  end,
}

states.whip = {
  mode = "aware", limit = 3, next = "warn",
  enter = function(c, d)
    d.hit = false
    if c.anim == d.whip then c.anim = IDLE_PASSIVE end   -- (a lash to the same side as the last one starts anew)
    if random() < 0.7 then voice(c, "diplodocus_attack.wav", 1.0, 12000) end
  end,
  exit = function(c, d) d.coolUntil = B.now + WHIP_COOLDOWN end,
  run = function(c, d)
    local anim = d.whip
    if B.play(c, anim) then
      return B.set(c, d, B.dist(c) < WARN_DIST * d.scale * 1.3 and "warn" or "leave", "whip done")
    end
    if d.hit or c.anim ~= anim then return end
    local t = c.animTime
    if t < HIT_FROM or t > HIT_TO or B.now - lastLash < LASH_PAUSE or not H.alive then return end
    -- the lash sweeps past: a hit when he is still in reach (the attack turns it to him: its heading is kept)
    local s = d.scale
    local fx, fz = forward(c)
    local dx, dz = H.x - c.x, H.z - c.z
    local px, pz = dx + fx * HIPS * s, dz + fz * HIPS * s
    if dx * fx + dz * fz < SHOULDERS * s and px * px + pz * pz < (HIT_REACH * s) ^ 2 and abs(H.y - c.y) < 6 * M then
      d.hit, lastLash = true, B.now
      local yaw = c.yaw
      if c:attackHunter(true) then B.log(c, d, "the lash hits him") end
      c.yaw = yaw
    end
  end,
}

states.rear = {
  mode = "hunt", keepDead = true, limit = 4, next = "flee",
  enter = function(c, d)
    if c.anim == REAR then c.anim = IDLE_PASSIVE end
  end,
  run = function(c, d)
    if B.play(c, REAR) then B.set(c, d, "flee", "after rearing") end   -- (its bellow: the rear's own sound)
  end,
}

states.startle = {
  mode = "hunt", keepDead = true, limit = 2, next = "flee",
  enter = function(c, d)
    d.goAt = B.now + B.rnd(0.2, 1.1)
    d.bellow = random() < 0.4
  end,
  run = function(c, d)
    B.play(c, IDLE_ACTIVE)                              -- the head comes up
    if B.now >= d.goAt then
      if d.bellow and B.now - d.bellowAt > 4 then
        d.bellowAt = B.now
        voice(c, "diplodocus_alert.wav")
      end
      B.set(c, d, "flee", "startled")
    end
  end,
}

states.flee = {
  mode = "hunt", keepDead = true, sense = 0.4, limit = 45, next = "settle", stuck = 5,
  enter = function(c, d)
    d.fleeUntil = B.now + (d.fleeTime or B.rnd(20, 28))
    d.fleeTime, d.retargetAt, d.bend, d.turns, d.px, d.slow = nil, 0, nil, 0, nil, 0
  end,
  onStuck = function(c, d)                              -- cornered: another heading, then the stock AI's own flight
    d.turns = d.turns + 1
    if d.turns > 2 then d.goStock = true end
    d.bend, d.retargetAt = (random() < 0.5 and -1 or 1) * B.rnd(0.9, 1.6), 0
  end,
  run = function(c, d)
    local now = B.now
    if now >= d.retargetAt then
      d.retargetAt = now + 2.5
      awayTarget(c, d, 45 * M)
    end
    go(c, d, d.tx, d.tz, true, 6 * M)
  end,
  tick = function(c, d)
    if d.fromHunter and H.visible and d.hd < 90 * M then d.lastX, d.lastZ = H.x, H.z end   -- it knows where he is
    if c.anim == RUN then headway(c, d, 0.6 * M) end
    if B.now > d.fleeUntil then B.set(c, d, "settle", "calms down") end
  end,
}

states.settle = {
  mode = "aware", track = true, sense = 0.4, limit = 14, next = "graze", keepDead = true,
  enter = function(c, d)
    local now = B.now
    d.slowUntil, d.settleUntil = now + 2.5, now + B.rnd(7, 11)
  end,
  run = function(c, d)
    if B.now < d.slowUntil and d.tx then return go(c, d, d.tx, d.tz, false, 3 * M) end   -- it slows to a walk
    face(c, d, d.lastX, d.lastZ, IDLE_ACTIVE)           -- and looks back
  end,
  tick = function(c, d)
    if d.sensed and d.hd < WARN_DIST * d.scale and not c.tame then return B.set(c, d, "warn", "he followed") end
    if B.now > d.settleUntil then
      if B.knows(d, 4) and d.hd < 60 * M then return B.set(c, d, "leave", "he is still near") end
      B.set(c, d, "graze", "calm again")
    end
  end,
}

-- ---- what it perceives ----

-- a stampede from (x, z) (fromHunter: he is the danger, it runs from where he is), secs long; one in flight already
-- runs on, longer
local function stampede(c, d, why, x, z, fromHunter, secs)
  d.lastX, d.lastZ, d.fromHunter = x, z, fromHunter
  if PANIC[d.state] then
    d.fleeTime = max(d.fleeTime or 0, secs)
    if d.state == "flee" then d.fleeUntil = max(d.fleeUntil, B.now + secs) end
    return
  end
  d.fleeTime = secs
  B.set(c, d, "startle", why)
end

local function herdAlarm(c, x, z, byHunter)
  B.alarm(SPECIES, c.x, c.z, HERD_DIST, {kind = "herd", x = x, z = z, byHunter = byHunter, from = c})
end

local function onHit(c, d, hit)
  local byHunter = hit.by == "hunter"
  local x, z = hit.x, hit.z
  local s = d.state
  if s == "flee" and B.since(d) > 1 then                -- running already: it bellows and runs on, longer
    if B.now - d.bellowAt > 4 then
      d.bellowAt = B.now
      voice(c, "diplodocus_alert.wav")
    end
    stampede(c, d, "hurt", x, z, byHunter, B.rnd(24, 32))
  elseif s ~= "rear" then                               -- it rears (also out of a startle), then stampedes
    d.lastX, d.lastZ, d.fromHunter, d.fleeTime = x, z, byHunter, B.rnd(24, 32)
    B.set(c, d, "rear", byHunter and "shot" or "hurt")
  end
  herdAlarm(c, x, z, byHunter)
end

local function onNoise(c, d, noise)
  local s = d.state
  if PANIC[s] then
    if s == "flee" then d.fleeUntil = max(d.fleeUntil, B.now + 8) end
    return
  end
  local reach = noise.radius * d.hearing
  if noise.dist < max(STAMPEDE_SHOT, reach * 0.5) then
    -- the original's fear time for a shot ((radius - distance) / 256 + 10 s), kept within 14-28 s
    local secs = min(28, max(14, (noise.radius - noise.dist) / 256 + 10))
    stampede(c, d, string.format("a shot %.0f m away", noise.dist / M), noise.x, noise.z, true, secs)
    herdAlarm(c, noise.x, noise.z, true)
  elseif s ~= "warn" and s ~= "whip" then
    d.shot = true
    if s ~= "alert" then B.set(c, d, "alert", string.format("a shot %.0f m away", noise.dist / M)) end
  end
end

local function onNotice(c, d, cause)
  if not CALM[d.state] then return end
  if cause == "near" or d.hd < WARN_DIST * d.scale then return B.set(c, d, "warn", cause) end
  B.set(c, d, "alert", cause)
  B.alarm(SPECIES, c.x, c.z, FOLLOW_DIST, {kind = "alert", x = H.x, z = H.z, from = c})   -- the herd looks up
end

local function onAlarm(c, d, alarm)
  local kind, s = alarm.kind, d.state
  if kind == "herd" or kind == "death" then
    local x, z = alarm.x, alarm.z
    if alarm.byHunter and H.visible then x, z = H.x, H.z end
    stampede(c, d, kind == "death" and "one of the herd died" or "the herd stampedes", x, z, alarm.byHunter == true,
             B.rnd(20, 30))
  elseif kind == "leave" then
    if CALM[s] or s == "alert" then
      d.lastX, d.lastZ = alarm.x, alarm.z
      B.set(c, d, "leave", HERD_LEAVES)
    end
  elseif CALM[s] then                                   -- "alert" (a herd member looked up), "kill" (a death nearby)
    d.lastX, d.lastZ = alarm.x, alarm.z
    d.alertDelay = B.rnd(0.3, 1.5)
    B.set(c, d, "alert", kind == "alert" and "the herd looks up" or "a death nearby")
  end
end

local function onCall(c, d, call)
  if not CALM[d.state] or elderOf(c, d) ~= c then return end   -- the elder leads the herd to the caller
  local ax, az = c.x - call.x, c.z - call.z
  local l = sqrt(ax * ax + az * az) + 1
  local r = B.rnd(20, 30) * M
  d.cx, d.cz = call.x + ax / l * r + B.rnd(-5, 5) * M, call.z + az / l * r + B.rnd(-5, 5) * M
  if not good(d.cx, d.cz) then d.cx, d.cz = call.x + ax / l * 12 * M, call.z + az / l * 12 * M end
  B.set(c, d, "approach", string.format("the call, %.0f m", call.dist / M))
end

-- the whip takes WHIP_DAMAGE health instead of the hunter's life (he dies only when that is all he has left)
on("creature_attack", function(e)
  if e.hunter and e.creature.species == SPECIES then e.damage = WHIP_DAMAGE end
end)

return B.define{
  species = SPECIES,
  start = "graze",
  states = states,
  sense = 0.4,
  touch = WARN_DIST,                 -- a hunter within 24 m is felt whatever its senses say
  hearSteps = 36 * M,                -- his running steps (x c.hearing)
  deathAlarm = HERD_DIST,
  deathNearby = 40 * M,              -- another creature dying this close: it looks up
  calmHush = 4,                      -- back to grazing it settles before it notices again
  huntStart = 1,                     -- (its "hunt" mode is the flight: c.state 1, c.mood "flee")
  swimDepth = 400,                   -- a 4 m high animal wades: only deeper water takes the stock walk
  onHit = onHit, onNoise = onNoise, onNotice = onNotice, onCall = onCall, onAlarm = onAlarm,
  init = function(c, d)
    c.turnSpeed = 0.5                -- a slow turn for its size (a reload drops it: init runs again)
    d.hearing = c.hearing
    TYPE = c.type
    d.slotA = (c.id % 2 == 0 and 1 or -1) * B.rnd(2.0, 2.6)   -- its place: behind the elder's left or right flank
    d.slotR = B.rnd(14, 21) * M
    d.herdAt, d.rumbleAt, d.bellowAt, d.calledAt, d.coolUntil = 0, -100, -100, -100, 0
    d.fromHunter = false
  end,
}

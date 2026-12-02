-- Giganotosaurus: the apex stalker, built on the pack's brain module (brains/common.lua: senses, events, modes, the
-- state helper with time limits and a watchdog). main.lua gives it to every Giganotosaurus; it runs in place of the
-- T-Rex AI the species is built on and hands that AI what it does best: the calm walk with its looks and displays, the
-- T-Rex's own noticing (it turns to the hunter, displays or bellows - or scents him - and roars), and the whole attack
-- (its run with the wobble, the way round trees, rocks and cliffs, swimming, the kill with the T-Rex's death camera:
-- the hunter in its jaws).
--
-- It notices the hunter as the original creatures do (the game's sight and smell test with the wind, camouflage and
-- cover scent; sight 0.75, smell 0.95: a hunter upwind is smelled at 60-115 m, a standing one seen at 45-65 m), hears
-- his shots as far as each weapon's noise carries and his running steps within 22 m, answers the Giganotosaurus call
-- and comes to a kill within 70 m. Once it knows about him it tests its senses itself, a little more generously (a
-- hunter it knows about is kept with the game's measures up to 1.6 for sight - with a clear line from its eyes - and
-- 1.45 for smell), and remembers him for 20 s out of its senses.
--
--   roam        the T-Rex's own calm walk and idles (look, display), with a long leg (up to 170 m) every 40-90 s, a pause
--               to scent the air every 30-70 s and, rarely, a distant call
--   scent       that pause: it stops, faces into the wind and sniffs (a keen nose: his scent is found 1.8 x as far)
--   investigate the call (it walks to the caller, as a T-Rex comes to one), a kill or a dead Giganotosaurus near it: it
--               goes there and looks round; the game's senses work on the way
--   alert       it caught his scent, heard him or a shot, or saw him beyond 50 m: it stops and turns to him, sniffing
--               (or staring), with a low huff - then stalks
--   stalk       it follows him by scent at a distance that shrinks from 80 m (or where it found him) to 40 m at 0.6 m/s,
--               then, while it cannot see him, by 0.3 m/s down to 22 m; at a creeping walk (55 % of its walk) on its side
--               of him, drifting round to his downwind side (it keeps his scent); at its full walk while he walks away;
--               it stands and watches when he comes closer than it wants and freezes, staring back, while he looks its
--               way (3-6 s, then it creeps on for a while even if he keeps looking); a low growl now and then
--   sniff       every 7-13 s of the stalk: it stops, head up, sniffing toward him (the keen nose)
--   roar        it sees him within 50 m, finds him within 24 m by scent, sees him run within 60 m, or he shot it: it roars,
--               then charges. Seeing him while calm (30-50 m): the T-Rex's own notice (it turns to him, displays or
--               bellows, roars: 5-8 s); finding him by scent: the T-Rex's own scenting (it sniffs at him, roars);
--               otherwise (stalking, shot, closer than 30 m) it whirls round to him with a roar (2.5 s). Within 9 m it
--               breaks off and charges; within 14 m it does not roar at all.
--   charge      the T-Rex's own attack, relentless: it keeps him within 30 m whatever its senses say and remembers him
--               8 s out of its senses (12 s once hurt); when the T-Rex's way finding keeps turning it away within 45 m
--               (trees, a bank: no closer for 4 s) it dashes straight at him for 1.5 s; when he is close by but out of
--               its reach (more than 4.7 m above or below it: a rock, a bank) it holds him at bay, roaring, and tries the
--               way again every 5-8 s; it searches when it lost him or cannot get closer for 20 s
--   kill        the T-Rex's kill (the hunter in its jaws, the death camera); if he lived through it (god mode, a mod's
--               bite damage) it goes at him again
--   search      lost him: it goes where it last knew him (running after a charge), sniffs there and at three spots
--               round it (five once hurt), downwind first; perceiving him it stalks again (or charges); then it roams
--
-- Hurt: every hit makes it 7 % faster (up to 35 %) and angrier: it no longer stalks (any trace of him: roar and charge)
-- and searches longer. It never flees. Every state has a time limit, the moving ones a watchdog.
--
-- Its own eyes: the game's sight test traces the line of sight from 1.7 m above the feet, where every bump in the ground
-- hides the hunter from a 13 m animal. Its own sense tests (aware states, the calm look-out within 75 m, the sniffs) run
-- the game's test (c:senses: distance, facing, stance, camouflage, wind, cover scent, trees) from 4.6 m up.
-- Distances are game units: 128 = 1 m.

local B = require("brains.common")
local M = B.M
local H = B.H
local sqrt, cos, sin, atan, random, min, max, abs = math.sqrt, math.cos, math.sin, math.atan, math.random, math.min,
                                                   math.max, math.abs
local TAU = 2 * math.pi

-- its animations (giganotosaurus.cat: the T-Rex's slots 0-9, then its own sniff)
local RUN, WALK, ROAR, LOOK, SCENT, KILL, SNIFF = 0, 1, 2, 6, 7, 9, 10

local STALK_FAR, STALK_NEAR = 80 * M, 40 * M   -- the stalking distance it starts at (at most), and closes to ...
local CLOSE_IN, CLOSE_IN_HURT = 0.6 * M, 1.2 * M   -- ... at this pace (units / s)
local CREEP_IN = 0.3 * M      -- below 40 m, while it cannot see him, it creeps in at this pace ...
local NEAREST = 22 * M        -- ... down to this
local CHARGE_SEEN = 50 * M    -- it sees him this close: roar and charge
local FOUND = 24 * M          -- perceived this close, unseen (by scent): it has found him
local BOLT = 60 * M           -- it sees him run this close: the chase instinct
local TOO_CLOSE = 14 * M      -- no roar this close: it charges
local DISPLAY_FROM = 30 * M   -- the T-Rex's long display (5-8 s) only from this far; closer, its short roar
local STALK_MEMORY = 20       -- seconds out of its senses before the stalk becomes a search
local CHARGE_MEMORY, CHARGE_MEMORY_HURT = 8, 12
local DASH = 45 * M           -- charging, no closer for 4 s within this: it dashes straight at him (1.5 s)
local REACH_UP = 600          -- the T-Rex's kill reaches him this far above or below it (x scale; the game's 640)
local CREEP_GAIT = 0.55       -- the creeping walk: this share of its walk's speed and stride rate
local DRIFT = 0.05            -- radians per plan (1.5 s) its stalking place drifts round him toward his downwind side
local HURT_STEP, HURT_MAX = 0.07, 1.35
local ROAM_LEG = 22000        -- a long leg of its roaming: a place 86-172 m away
local KEEP_SIGHT, KEEP_SMELL = 1.6, 1.45   -- knowing about him, it keeps him with these measures (the game notices < 1)
local SNIFF_SMELL = 1.8       -- sniffing (head up), it finds his scent with this measure
local EYE = 4.6 * M           -- its eyes above its feet (x scale)
local EYE_LIFT = EYE - 220    -- the game's sight test looks from 220 units above the feet: this much higher
local LOOK_OUT = 75 * M       -- calm, it looks out for him (its own eyes) within this

local CALLS = {"giganotosaurus_call_a.wav", "giganotosaurus_call_b.wav", "giganotosaurus_call_c.wav"}

local function distXZ(x1, z1, x2, z2)
  return sqrt((x1 - x2) ^ 2 + (z1 - z2) ^ 2)
end

local function wrapPi(a)
  return (a + math.pi) % TAU - math.pi
end

local function depthAt(x, z)
  local w = world.water(x, z)
  return w and (w - world.ground(x, z)) or 0
end

local function cry(c, name, volume, radius)
  sound.playAt(name, c.x, c.y + 4 * M, c.z, volume or 1.0, radius or 24000)
end

-- its pace: c.moveSpeed (each hit makes it faster) and c.animSpeed (the strides match it; the creeping walk is slower)
local function pace(c, d, gait)
  local k = d.k
  if d.paceK ~= k or d.gait ~= gait then
    d.paceK, d.gait = k, gait
    c.moveSpeed, c.animSpeed = k, k * gait
  end
end

-- B.play (one frame of a standing animation), true when it has played to its end. Hurt, it animates faster
-- (c.animSpeed), and the game may then wrap the animation's clock after the brain ran, where B.play does not see it:
-- that wrap counts too.
local function play(c, d, anim, speed)
  local wrapped = c.anim == anim and d.playA == anim and c.animTime < d.playT
  local looped = B.play(c, anim, speed)
  d.playA, d.playT = c.anim, c.animTime
  return looped or wrapped
end

-- A point upwind of it (where scent comes from); no wind: ahead of it
local function upwind(c)
  local wx, wz, ws = B.wind()
  if ws > 1 then return c.x - wx * 20 * M, c.z - wz * 20 * M end
  local a = (90 - c.yaw) * math.pi / 180
  return c.x + cos(a) * 20 * M, c.z - sin(a) * 20 * M
end

-- ---- its senses ----

-- The game's sight and smell test (c:senses: distance, where it looks, the wind, his stance, camouflage, cover scent,
-- the trees on the line) from its own eyes: the game traces the line of sight from 1.7 m above the feet, where every
-- bump in the ground hides the hunter from a 13 m animal; its eyes are 4.6 m up (x its size).
local function senses(c, d)
  local y = c.y
  c.y = y + EYE_LIFT * d.scale
  local sees, smells, sight, smell = c:senses()
  c.y = y
  return sees, smells, sight, smell
end

-- One test (an aware state's tick): the game's measures from its eyes, kept a little more generously for a hunter it
-- is following (a sight measure below keepSight with a clear line from its eyes: the game traces the line only below
-- 1; a smell measure below keepSmell), his running steps, a hunter within touch. d.sees: the game's own "sees him";
-- d.sensed, d.knownAt, d.lastX, d.lastZ as B.track keeps them.
local function sense(c, d, keepSmell, keepSight)
  d.sees = false
  if not H.visible then
    d.sensed = false
    return false
  end
  local sees, smells, sight, smell = senses(c, d)
  local ok = sees or smells or smell < (keepSmell or KEEP_SMELL)
  if not ok and sight < (keepSight or KEEP_SIGHT) then
    local hit = world.trace(c.x, c.y + EYE * d.scale, c.z, H.x, H.y + 1.2 * M, H.z)
    ok = hit ~= "terrain" and hit ~= "object"
  end
  if not ok then
    local def = d.def
    ok = d.hd < def.touch or (H.running and c:hears(def.hearSteps))
  end
  d.sees = sees
  if ok then
    d.knownAt, d.lastX, d.lastZ, d.sensed = B.now, H.x, H.z, true
  else
    d.sensed = false
  end
  return ok
end

-- it perceives him: is it time to attack? -> the roar's kind, or nil (stalk on)
local function attackDue(d)
  if d.hits > 0 then return "roar" end                                 -- hurt: no more stalking
  if d.sees and d.hd < CHARGE_SEEN then return "roar" end
  if d.hd < FOUND then return d.sees and "roar" or "scent" end
  if H.running and d.hd < BOLT and (d.sees or d.hd < 30 * M) then return "roar" end   -- prey that runs is chased
  return nil
end

-- roar (of a kind: "display", "scent" - the T-Rex's own - or "roar", its whirl round), then charge
local function attack(c, d, kind, why)
  if d.hd < TOO_CLOSE then return B.set(c, d, "charge", why) end
  if kind == "display" and d.hd < DISPLAY_FROM then kind = "roar" end
  d.roarKind = kind
  B.set(c, d, "roar", why)
end

-- ---- moving ----

local CREEP = {arrive = 0, speed = 0}

-- one frame of its creeping walk toward (x, z) (in and by water: B.goTo, which wades and swims)
local function creep(c, d, x, z)
  if d.goStock or d.depth > 20 or B.now - d.wetAt < 4 then
    pace(c, d, 1)
    return B.goTo(c, d, x, z, false, 0)
  end
  pace(c, d, CREEP_GAIT)
  CREEP.speed = d.walkSpeed * CREEP_GAIT
  return c:walkTo(x, z, CREEP)
end

-- the stalking place: d.want from where it knows him to be, on its side of him, drifting round toward his downwind side
-- (his scent drifts there), on dry ground
local function plan(c, d)
  d.planAt = B.now + 1.5
  local hx, hz = d.lastX, d.lastZ
  local a = atan(c.z - hz, c.x - hx)
  local wx, wz, ws = B.wind()
  if ws > 1 then
    local diff = wrapPi(atan(wz, wx) - a)
    a = a + max(-DRIFT, min(DRIFT, diff))
  end
  a = a + d.swing * d.side
  local r = d.want
  for k = 0, 4 do
    local b = a + (k % 2 == 0 and 1 or -1) * math.ceil(k / 2) * 0.4
    local x, z = hx + cos(b) * r, hz + sin(b) * r
    if depthAt(x, z) < 20 then
      d.tx, d.tz = x, z
      return
    end
  end
  d.tx, d.tz = hx + cos(a) * r, hz + sin(a) * r
end

-- ---- the states ----

local states = {}
local onNotice   -- (below)

-- calm (roam, scent, investigate): the game looks for him with its sight and smell every frame; its sight looks from
-- 1.7 m: within LOOK_OUT the same test from its eyes, on every sense tick
local function lookOut(c, d)
  if d.hd < LOOK_OUT and H.visible and d.hushUntil <= B.now and not c.tame and senses(c, d) then
    d.cause = "sight"
    d.knownAt, d.lastX, d.lastZ, d.sensed = B.now, H.x, H.z, true
    onNotice(c, d, "sight")
    return true
  end
  return false
end

states.roam = {
  limit = 600, next = "roam",
  enter = function(c, d)
    local now = B.now
    d.legAt = now + B.rnd(20, 60)
    d.scentAt = now + B.rnd(25, 60)
    d.callAt = d.callAt or now + B.rnd(90, 240)
  end,
  run = function(c, d)
    pace(c, d, 1)
    B.stockCalm(c, d)
  end,
  tick = function(c, d)
    if lookOut(c, d) then return end
    local now = B.now
    if now > d.legAt then                               -- a long leg of its roaming
      d.legAt = now + B.rnd(40, 90)
      c:wander(ROAM_LEG)
    end
    if now > d.callAt then                              -- now and then a call that carries far
      d.callAt = now + B.rnd(150, 300)
      if random() < 0.5 then cry(c, CALLS[random(#CALLS)], 1.0, 40000) end
    end
    if now > d.scentAt and c.anim == WALK and d.depth < 20 then
      d.scentAt = now + B.rnd(30, 70)
      B.set(c, d, "scent", "scents the air")
    end
  end,
}

states.scent = {
  limit = 5, next = "roam",
  enter = function(c, d) d.fx, d.fz = upwind(c) end,
  tick = lookOut,
  run = function(c, d)
    pace(c, d, 1)
    c:turnToward(d.fx, d.fz, 40)
    if not play(c, d, SNIFF) then return end
    if H.visible and not c.tame then                    -- the sniff: a keen nose
      local _, smells, _, smell = senses(c, d)
      if smells or smell < SNIFF_SMELL then
        d.cause = "smell"
        d.knownAt, d.lastX, d.lastZ, d.sensed = B.now, H.x, H.z, true
        return onNotice(c, d, "scent")
      end
    end
    B.set(c, d, "roam", "nothing on the wind")
  end,
}

states.investigate = {
  limit = 150, next = "roam", stuck = 10,
  onStuck = function(c, d)                              -- a lake or a cliff in the way: the T-Rex's walk swims
    if d.goStock then return B.set(c, d, "roam", "no way there") end
    d.goStock = true
  end,
  enter = function(c, d)
    d.arrivedAt, d.loops = nil, 0
    d.giveUpAt = B.now + distXZ(c.x, c.z, d.ix, d.iz) / (4 * M) + 20
  end,
  tick = lookOut,
  run = function(c, d)
    pace(c, d, 1)
    if d.arrivedAt then                                 -- there: it looks round, sniffs
      d.holding = true
      if play(c, d, d.loops == 0 and SNIFF or LOOK) then
        d.loops = d.loops + 1
        if d.loops >= 2 then B.set(c, d, "roam", "nothing there") end
      end
      return
    end
    if c:distanceTo(d.ix, d.iz) < d.iarrive then
      d.arrivedAt = B.now
    elseif B.now > d.giveUpAt then
      B.set(c, d, "roam", "gave up the way")
    else
      B.goTo(c, d, d.ix, d.iz, false, 3 * M)            -- purposeful: no idles on the way
    end
  end,
}

states.alert = {
  mode = "aware", limit = 6, next = "stalk", sense = 0.25,
  enter = function(c, d)
    d.huffAt = B.now + 0.8
    d.alertAnim = (d.cause == "smell" or d.cause == "scent") and SNIFF or LOOK
  end,
  run = function(c, d)
    pace(c, d, 1)
    c:turnToward(d.lastX, d.lastZ, 60)
    if d.huffAt and B.now > d.huffAt then
      d.huffAt = nil
      cry(c, "giganotosaurus_alert.wav", 0.9, 20000)
    end
    if play(c, d, d.alertAnim) or (d.alertAnim == LOOK and B.since(d) > 3) then B.set(c, d, "stalk", "has him") end
  end,
  tick = function(c, d)
    if sense(c, d) then
      local due = attackDue(d)
      if due then return attack(c, d, due, "close") end
    end
  end,
}

states.stalk = {
  mode = "aware", sense = 0.25, limit = 150, stuck = 10,
  next = function(c, d) return (B.knows(d, 5) and d.hd < 90 * M) and "roar" or "search" end,
  onStuck = function(c, d)                              -- no way on: the T-Rex's walk; then from the other side
    d.stucks = d.stucks + 1
    if not d.goStock then
      d.goStock = true
    elseif d.stucks < 4 then
      d.side, d.swing, d.planAt = -d.side, d.swing + 0.6, 0
    elseif B.knows(d, 5) and d.hd < 70 * M then
      attack(c, d, "roar", "no way to creep on")
    else
      B.set(c, d, "search", "no way on")
    end
  end,
  exit = function(c, d) d.frozen = false end,
  enter = function(c, d)
    local now = B.now
    if d.prev ~= "sniff" then
      d.want = max(STALK_NEAR, min(STALK_FAR, distXZ(c.x, c.z, d.lastX, d.lastZ) - 5 * M))
      d.side, d.swing, d.stucks = random() < 0.5 and -1 or 1, 0, 0
      d.sniffAt = now + B.rnd(5, 9)
    else
      d.sniffAt = now + B.rnd(7, 13)
    end
    d.frozen, d.creepUntil, d.planAt = false, 0, 0
    d.growlAt = now + B.rnd(10, 20)
  end,
  run = function(c, d, dt)
    local w = d.want                                    -- the distance it wants shrinks
    d.want = max(NEAREST, w - (w > STALK_NEAR and (d.hits > 0 and CLOSE_IN_HURT or CLOSE_IN) or CREEP_IN) * dt)
    local kd = distXZ(c.x, c.z, d.lastX, d.lastZ)
    if d.frozen or kd < d.want - 6 * M then             -- frozen, or he is closer than it wants: it watches him
      d.holding = true
      pace(c, d, 1)
      c:turnToward(d.lastX, d.lastZ, 30)
      play(c, d, LOOK)
      return
    end
    d.holding = false
    if B.now > d.planAt then plan(c, d) end
    if kd > d.want + 25 * M then                        -- he got away from it: its full walk
      pace(c, d, 1)
      B.goTo(c, d, d.tx, d.tz, false, 0)
    elseif distXZ(c.x, c.z, d.tx, d.tz) > 4 * M then
      creep(c, d, d.tx, d.tz)
    else                                                -- at its place: it waits for the next one
      d.holding = true
      pace(c, d, 1)
      c:turnToward(d.lastX, d.lastZ, 30)
      play(c, d, LOOK)
    end
  end,
  tick = function(c, d)
    if sense(c, d) then
      local due = attackDue(d)
      if due then return attack(c, d, due, due == "scent" and "found him" or "sees him") end
    end
    local now = B.now
    if not B.knows(d, STALK_MEMORY) then return B.set(c, d, "search", "lost his scent") end
    -- he looks its way (it sees him): it freezes, then creeps on for a while even if he keeps looking
    local looked = d.sensed and d.hd < 90 * M and B.lookedAt(c, 0.94)
    if looked and not d.frozen and now > d.creepUntil then
      d.frozen, d.frozenUntil = true, now + B.rnd(3, 6)
    elseif d.frozen and (not looked or now > d.frozenUntil) then
      d.frozen, d.creepUntil = false, now + B.rnd(4, 7)
    end
    if now > d.growlAt then                              -- a low growl now and then as it closes in
      d.growlAt = now + B.rnd(12, 25)
      if d.hd < 60 * M then cry(c, "giganotosaurus_threat.wav", 0.7, 16000) end
    end
    if not d.frozen and now > d.sniffAt then B.set(c, d, "sniff", "sniffs the air") end
  end,
}

states.sniff = {
  mode = "aware", sense = 0.25, limit = 5, next = "stalk",
  run = function(c, d)
    pace(c, d, 1)
    c:turnToward(d.lastX, d.lastZ, 35)
    if play(c, d, SNIFF) then B.set(c, d, "stalk", "goes on") end
  end,
  tick = function(c, d)
    if sense(c, d, SNIFF_SMELL) then                    -- head up, sniffing: a keen nose
      local due = attackDue(d)
      if due then return attack(c, d, due, due == "scent" and "found him" or "sees him") end
    end
  end,
}

states.roar = {
  mode = "hunt", track = true, sense = 0.25, limit = 12, next = "charge",
  enter = function(c, d)
    d.kind, d.roarKind, d.roared = d.roarKind or "roar", nil, false
    if d.kind == "display" then
      c.state = 2                                       -- the T-Rex's own: turns to him, displays or bellows, roars
    elseif d.kind == "scent" then
      c.state = 3                                       -- ... looks or scents at him, roars
    end
  end,
  run = function(c, d)
    pace(c, d, 1)
    if d.kind == "roar" then                            -- it whirls round to him, roaring
      c:turnToward(H.x, H.z, 120)
      if play(c, d, ROAR) then B.set(c, d, "charge", "roared") end
      return
    end
    c:stockAI()
    if B.killing(c, d) then return B.set(c, d, "kill", "caught him") end
    local a = c.anim
    if a == ROAR then
      d.roared = true
    elseif d.roared or a == RUN then
      B.set(c, d, "charge", "roared")
    end
  end,
  tick = function(c, d)
    if d.hd < 9 * M then B.set(c, d, "charge", "he is upon it") end
  end,
}

states.charge = {
  mode = "hunt", track = true, sense = 0.25, limit = 120, stuck = 10,
  next = function(c, d) return B.knows(d, 3) and "charge" or "search" end,
  enter = function(c, d)
    -- after its own roar, a display broken off or a kill: the T-Rex's "at him now" (its run from the first step)
    if c.anim ~= RUN and c.anim ~= WALK then c.state = 5 end
    if d.prev ~= "roar" and d.prev ~= "charge" and d.prev ~= "kill" then cry(c, "giganotosaurus_attack.wav") end
    d.best, d.bestAt = d.hd, B.now
  end,
  onStuck = function(c, d)
    if d.hd > 15 * M then B.set(c, d, "search", "cannot get through") end   -- (close by, the lunge settles it)
  end,
  run = function(c, d)
    pace(c, d, 1)
    d.holding = false
    if d.bayUntil then
      if B.now < d.bayUntil then                        -- he is out of its reach: it holds him at bay, roaring
        d.holding = true
        c:turnToward(H.x, H.z, 90)
        if play(c, d, d.bayAnim) then d.bayAnim = LOOK end
        return
      end
      d.bayUntil, d.retryUntil = nil, B.now + 5         -- then it tries the way again
    end
    if d.dashUntil and B.now < d.dashUntil then
      -- the T-Rex's way finding keeps turning it away (trees, a bank): straight at him for a moment, its run
      c:turnToward(H.x, H.z, 150)
      play(c, d, RUN, d.runSpeed)
      if d.hd < 8 * M and c:attackHunter() then B.set(c, d, "kill", "caught him") end
      return
    end
    B.hunt(c, d)
    if B.killing(c, d) then B.set(c, d, "kill", "caught him") end
  end,
  exit = function(c, d) d.dashUntil, d.closerAt, d.bayUntil, d.highSince = nil, nil, nil, nil end,
  tick = function(c, d)
    local now = B.now
    if d.hd < d.best - 3 * M then d.best, d.bestAt = d.hd, now end
    -- closer than a moment ago? (no: dash, when it perceives him close by)
    if not d.closerAt or d.hd < d.closerD - 2 * M then d.closerAt, d.closerD = now, d.hd end
    -- close by but out of its reach (on a rock, down a bank): it holds him at bay, now and then trying the way again
    local high = abs(H.y - c.y) > REACH_UP * d.scale
    if high and d.hd < 15 * M then
      d.highSince = d.highSince or now
      if not d.bayUntil and now - d.highSince > 2 and now > (d.retryUntil or 0) then
        d.bayUntil, d.bayAnim = now + B.rnd(5, 8), ROAR
      end
    else
      d.highSince, d.bayUntil = nil, nil
    end
    if now - d.closerAt > 4 and d.hd < DASH and d.sensed and not high and not B.killing(c, d) then
      d.dashUntil, d.closerAt = now + 1.5, now
      B.log(c, d, "dashes at him")
    end
    if not B.knows(d, d.hits > 0 and CHARGE_MEMORY_HURT or CHARGE_MEMORY) and d.hd > d.def.keepNear then
      return B.set(c, d, "search", "lost him")
    end
    if now - d.bestAt > 20 and d.hd > 15 * M then B.set(c, d, "search", "cannot get closer") end
  end,
}

states.kill = {
  mode = "hunt", keepDead = true, limit = 600, next = "roam",
  enter = function(c, d)
    d.paceK = nil
    c.moveSpeed, c.animSpeed = 1, 1                     -- the kill at its own pace
  end,
  run = function(c, d)
    c:stockAI()                                         -- the T-Rex's kill: it stays in its kill animation
    if H.alive and B.since(d) > 1.6 then                -- he lived through it: at him again
      c.anim = RUN
      B.set(c, d, "charge", "he is still alive")
    end
  end,
}

-- the search stops to sniff and look round for a few seconds (facing into the wind)
local function searchStop(c, d, secs)
  d.sniffUntil = B.now + secs
  d.lookX, d.lookZ = upwind(c)
end

states.search = {
  mode = "aware", sense = 0.3, limit = 75, next = "roam", stuck = 8,
  onStuck = function(c, d)                              -- out of its way: the T-Rex's walk, then the next spot
    if not d.goStock then d.goStock = true else searchStop(c, d, 0) end
  end,
  enter = function(c, d)
    d.spot, d.sx, d.sz, d.sniffUntil = 0, d.lastX, d.lastZ, nil
    d.srun = d.prev == "charge" or d.prev == "roar" or d.prev == "kill"
  end,
  run = function(c, d)
    local now = B.now
    pace(c, d, 1)
    if d.sniffUntil then                                -- sniffing, looking round
      d.holding = true
      c:turnToward(d.lookX, d.lookZ, 40)
      play(c, d, d.spot % 2 == 0 and SNIFF or LOOK)
      if now < d.sniffUntil then return end
      d.holding = false
      d.spot = d.spot + 1
      if d.spot > (d.hits > 0 and 5 or 3) then return B.set(c, d, "roam", "gave up the search") end
      local wx, wz, ws = B.wind()                       -- the next spot: downwind of him first (his scent), then round
      local a = (d.spot == 1 and ws > 1) and atan(wz, wx) or random() * TAU
      local r = B.rnd(10, 22) * M
      d.sx, d.sz, d.sniffUntil = d.lastX + cos(a) * r, d.lastZ + sin(a) * r, nil
      return
    end
    local left = distXZ(c.x, c.z, d.sx, d.sz)
    if left < 4 * M then
      searchStop(c, d, B.rnd(3, 4.5))
    else
      B.goTo(c, d, d.sx, d.sz, d.srun and left > 25 * M, 3 * M)
    end
  end,
  tick = function(c, d)
    -- it has lost him: only what would make it notice him finds him again (and its nose while it sniffs)
    if sense(c, d, d.sniffUntil and SNIFF_SMELL or 1, 1) then
      local due = attackDue(d)
      if due then return attack(c, d, due, "found him") end
      B.set(c, d, "stalk", d.sees and "sees him" or "found his scent")
    end
  end,
}

-- ---- what it perceives ----

local CALM = {roam = true, scent = true, investigate = true}

local function onHit(c, d, hit)
  if hit.by ~= "hunter" then                           -- a fight or a script: it goes to see
    if CALM[d.state] then
      d.ix, d.iz, d.iarrive = hit.x, hit.z, 8 * M
      B.set(c, d, "investigate", "hurt")
    end
    return
  end
  d.hits = d.hits + 1
  d.k = min(HURT_MAX, 1 + HURT_STEP * d.hits)
  local s = d.state
  if s == "charge" or s == "kill" then return end
  if s == "roar" then
    if d.kind ~= "roar" then B.set(c, d, "charge", "shot") end   -- the T-Rex's display broken off: at him
    return
  end
  attack(c, d, "roar", "shot")
end

local function onNoise(c, d, noise)
  local s = d.state
  if s == "roar" or s == "charge" or s == "kill" then return end
  if d.hits > 0 or noise.dist < 40 * M then return attack(c, d, "roar", "a shot close by") end
  if s == "stalk" or s == "sniff" or s == "alert" then
    d.want = max(STALK_NEAR, min(d.want or STALK_FAR, noise.dist - 10 * M))   -- now it knows: closer
    return
  end
  if s == "search" then return B.set(c, d, "stalk", "heard him") end
  B.set(c, d, "alert", string.format("a shot %.0f m away", noise.dist / M))
end

onNotice = function(c, d, cause)
  if not CALM[d.state] then return end
  if d.hits > 0 or cause == "near" or cause == "steps" then return attack(c, d, "roar", cause) end
  if cause == "sight" and d.hd < CHARGE_SEEN then return attack(c, d, "display", "sees him") end
  if d.hd < FOUND then return attack(c, d, "scent", cause) end
  B.set(c, d, "alert", cause)
end

local function onCall(c, d, call)
  if d.state ~= "roam" and d.state ~= "scent" then return end
  d.ix, d.iz, d.iarrive = call.x + B.rnd(-12, 12) * M, call.z + B.rnd(-12, 12) * M, 5 * M
  B.set(c, d, "investigate", string.format("the call, %.0f m", call.dist / M))
end

local function onAlarm(c, d, alarm)
  if d.state == "roam" or d.state == "scent" then
    d.ix, d.iz, d.iarrive = alarm.x, alarm.z, 10 * M     -- (it stops by the body)
    B.set(c, d, "investigate", alarm.kind)
  end
end

local idlesSet = false

local module = B.define{
  species = "giganotosaurus",
  start = "roam",
  states = states,
  sense = 0.3,
  touch = 6 * M,
  hearSteps = 22 * M,
  keepSight = 1.3, keepSmell = 1.3,   -- (B.track, in the roar and the charge)
  keepNear = 30 * M,                  -- charging, it does not lose him within 30 m
  chaseMemory = 6,
  huntRange = 1e9,                    -- the T-Rex AI chases him anywhere (it swims, it wobbles beyond 44 m)
  huntStart = 1,                      -- the roar sets the T-Rex's own noticing state itself
  lunge = 640,                        -- the T-Rex's reach (380 from a point 108 ahead), and a little
  swimDepth = 560,
  deathAlarm = 80 * M,
  deathNearby = 70 * M,
  calmHush = 3,
  killAnim = KILL,
  onHit = onHit, onNoise = onNoise, onNotice = onNotice, onCall = onCall, onAlarm = onAlarm,
  init = function(c, d)
    d.hits, d.k, d.paceK = 0, 1, nil
    local A = ai.anims(c)
    d.walkSpeed = (A.walkSpeed or 760) * c.scale                 -- units / s
    d.runSpeed = (A.runSpeed or 2490) / 1000                      -- units / ms (x scale): B.play's speed
    c.moveSpeed, c.animSpeed = 1, 1
    if not idlesSet then                                -- c:idle (a walk that arrived): no display in a stalk
      idlesSet = true
      ai.setIdles("giganotosaurus", {LOOK, SNIFF, SCENT})
    end
  end,
}

-- The T-Rex AI marks its own notices apart: by smell c.state 3 (by sight 2), a hit 5. The module reads a notice as 2:
-- outside the hunt states both are handed to it as 2 (the hit's damage event arrives on its own); in the hunt states
-- they are the T-Rex AI's own business (its scenting, its "at him now").
local brain = module.brain
module.brain = function(c, dt)
  local s = c.state
  if s == 3 or s == 5 then
    local d = B.record(c)
    if d and d.mode ~= "hunt" then c.state = 2 end
  end
  return brain(c, dt)
end

return module

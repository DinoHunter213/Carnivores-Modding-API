-- Compsognathus: a skittish pack scavenger, built on the pack's brain module (brains/common.lua: senses, events,
-- modes, the state helper with time limits and a watchdog). main.lua gives it to every Compsognathus; it runs in place
-- of the Coelophysis AI the species is built on and uses the game for what it does best: the walk and the run with
-- their way round trees, rocks and water (c:walkTo / c:runTo; the stock walk swims), the idles (c:idle), the game's
-- sight and smell test with the wind and the cover (sight 0.8, smell 0.6, hearing 0.85), its noise of shots, the
-- decoy call, and the bite (c:attackHunter: the game's attack and death camera; the creature_attack event below makes
-- it 8 health, not his life).
--
-- The creatures of a spawn group form a pack (up to 8 within 30 m of each other as they appear). A pack has one mood,
-- worked out for all of it by whichever member's sense tick comes first (a few times a second, every pack at its own
-- moment); the members read it and each does its own part:
--
--   roam     calm. The pack forages in one place for 30-90 s: each member by itself pecks at the ground (eat), looks
--            about (look), stands or rests (the Coelophysis idles), now and then takes a few steps to another spot near
--            the others. Then it moves on as one, the way small animals do: the first member scampers off to a place
--            12-30 m away (the game's choice of a good place), the others dash after it one by one, each to its own
--            spot there (one move in eight is a stroll of 4-8 m). A pack beyond 90 m of the hunter moves every second
--            frame, beyond 140 m every fourth (c.speed keeps its pace: at that range nobody sees it, the CPU does).
--   alert    one of them noticed the hunter (the game's sight and smell test, his running steps within 22 m, his
--            walking ones within 8 m, a shot far off): an alarm cry, and they all stop and stare his way for
--            1.4-2.6 s. Then: he is within 9 m -> scatter; they perceive him within 80 m -> trail; else roam.
--   trail    they shadow him 12-22 m off (closer while he stands, farther when he comes on), keeping to his back: the
--            side of him they keep turns round behind him as he turns (20 degrees a second). Each member has its own
--            place there; 4.5 m off it, it darts there at a run, then stops and watches him (look, idle, a peck).
--            The pack follows him with the game's senses, two members a tick by turns; lost for 15 s (or 95 m off)
--            they go to where they last knew him and roam.
--     stare    a member he looks at (within 25 degrees, 45 m) freezes and stares at him until he looks away; he comes
--              4 m closer within 26 m (12 m closer farther off), or keeps looking for 14 s: it backs off (retreat)
--     retreat  it runs out to 20-26 m from him, then takes its place again
--     dart     he stands still for 3 s, or is wounded: every 9-16 s (6-11 s wounded; the first 6-12 s after they
--              began to trail him) the member best placed behind him (sometimes two) darts in at a run to his heel,
--              lunges at him (nip) from 3.3 m and bites within 2.0 m (at its size 2.5: its reach, the room it keeps
--              by the others and its place at a body go with its size) ...
--     nip      ... the snap, then it runs off (retreat). He turns to face it within 8 m first: it breaks off.
--            A member that comes into his view within 9 m backs off; within 10 m it does not stare, it backs off.
--   scatter  a shot within 90 m, a hit, one of them killed, he turns on one of them within 9 m (or walks at it), runs
--            at them: most hop (startled, turning in the air), the others turn on the spot, and each runs 28-40 m off
--            its own way (the hit one farther), then turns to watch him; he comes within 16 m: it runs on.
--   regroup  after 4.5-7.5 s they gather where most of them ran (30-60 m from the danger), chirping often; most of
--            them there (or 9-15 s later) they come back to trailing him if they still know where he is, go back to a
--            body they know of, or roam.
--   feed     a body within 45 m of a roaming pack (a kill within 70 m: the module's deathNearby), the hunter 22 m
--            from it or more: they eat at it, each from its own side, looking up now and then, squabbling over a
--            place (a hiss, then another side). He comes near (within 28 m of the body, walking or close to them):
--            heads up, they watch him; within 13 m of the body they back off to 15-18 m and watch him (a hiss); he
--            leaves: they eat again. Sated after 60-150 s they move on (and leave that body for 2.5 minutes); a
--            member that cannot get at it (a slope too steep to walk) waits by, and when none of them gets at it for
--            25 s they leave it for 5 minutes. If the hunter dies near a pack that knows him, they feed on him.
--   ashore   (a member alone) in deep water: it swims for the nearest dry ground with a shallow shelf (the stock
--            swim; from the shallows the module's walk steps out), another one when it gets nowhere, then rejoins
--            the pack's mood.
--
-- They chirp to each other (one calls, another answers): every 5-14 s roaming, more often trailing, every 1-3 s while
-- they regroup, never while they scatter, and only within 90 m of the hunter (sound.playAt once per chirp). The decoy
-- call brings a roaming pack: it goes (at a run from beyond 40 m) to 22 m short of the caller (no way there: two
-- other ways round him) and forages there; on the way the game's senses find him.
--
-- Cost: the pack's work is done once per pack a few times a second (no scans of all creatures; bodies are looked for
-- with one c:nearby per pack every 5-8 s); each member does one movement call a frame and one sense tick every
-- 0.2-0.8 s; c:senses runs for at most two members of a pack a tick (aware packs; the game tests calm ones). A step
-- (walk or run: the way finding) costs 4-6 us, standing with c:idle a tenth of that, so they stand most of the time
-- and cover ground at a run rather than at the slow walk (the stock speeds x its size: walk 1.3 m/s, run 9.8 m/s at
-- 2.5; the last metres to a spot at a walk: the run cannot turn onto it). Every state has a time limit, the moving
-- ones the module's watchdog and a check that they get closer (on a hillside the way finding can run them in
-- circles): no way there, another place. They keep out of water (their places are dry, c:walkTo / c:runTo do not
-- step in).
-- Distances are game units: 128 = 1 m.

local B = require("brains.common")
local M = B.M
local H = B.H
local sqrt, atan, cos, sin, random, abs, min, max = math.sqrt, math.atan, math.cos, math.sin, math.random, math.abs,
                                                     math.min, math.max
local TAU = 2 * math.pi

local SPECIES = "compsognathus"
-- its animations (compsognathus.cat: the Coelophysis AI's slots 0-10, then the brain's own)
local IDLE_A, IDLE_P, EAT, LOOK, HOP, NIP = 2, 3, 7, 11, 12, 13
local KILL = 7                     -- the Coelophysis' kill is its slot 7 (eat)
local CHIRP, ALERT, THREAT = "compsognathus_chirp.wav", "compsognathus_alert.wav", "compsognathus_threat.wav"

local PACK_JOIN = 30 * M           -- a new Compsognathus this close to a pack (fewer than 8) joins it
local LOD_NEAR, LOD_FAR = 90 * M, 140 * M    -- a roaming pack this far moves every 2nd / 4th frame
local TRAIL = 17 * M               -- the trail distance (12-22 m with what he does)
local STARE = 45 * M               -- a member he looks at this close stares back
local TURNED_ON = 9 * M            -- he faces one this close: the pack scatters
-- (sizes: a member's own scale d.scale, 2.27-2.73 in a hunt; the Compsognathus is about 2.5 m long at 2.5)
local BITE, LUNGE = 0.4, 0.65      -- a darting member bites within (BITE + LUNGE x scale) m of him, and lunges
                                   -- from 1.3 m farther (2.0 / 3.3 m at scale 2.5)
local SPACE = 1.2                  -- members keep (1.2-3.6) x SPACE x scale m round their pack's place
local NIP_DAMAGE = 8               -- health per nip (the hunter has 128)
local SHOT_NEAR = 90 * M           -- a shot this close scatters a pack; farther, it alerts a roaming one
local LOSE_AFTER = 15              -- seconds without perceiving him: a trailing pack loses him
local FORGET_FAR = 95 * M          -- ... and beyond this sooner
local FEED_FIND = 45 * M           -- a roaming pack finds bodies this close
local BODY_CLEAR = 13 * M          -- the hunter this close to the body: the feeders back off
local CHIRP_HEARD = 90 * M         -- chirps are played only this close to the hunter
local DEAD = {dead = true}

local function dist(x1, z1, x2, z2) return sqrt((x1 - x2) ^ 2 + (z1 - z2) ^ 2) end

local function wrapAngle(a) return (a + math.pi) % TAU - math.pi end

-- water deeper than about 0.2 m at a point (they keep out of it when they choose where to go)
local function wet(x, z)
  local w = world.water(x, z)
  return w ~= nil and w - world.ground(x, z) > 25
end

-- a dry point r from (x, z) in direction a, or as near that direction as there is one
local SPREAD = {0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6}
local function dryPoint(x, z, a, r)
  for i = 1, #SPREAD do
    local b = a + SPREAD[i]
    local px, pz = x + cos(b) * r, z + sin(b) * r
    if not wet(px, pz) then return px, pz end
  end
  return x + cos(a) * r, z + sin(a) * r
end

-- the hunter faces the point (x, z) within acos(c)
local function facing(x, z, c)
  local dx, dz = x - H.x, z - H.z
  local l = sqrt(dx * dx + dz * dz) + 1e-3
  return (dx * H.fx + dz * H.fz) / l > c
end

-- the frame count (staggered steps far off), and when the hunter last turned (14 degrees or more since the last turn)
local Frame = 0
local Turn = {fx = 0, fz = 1, at = -1e9}
on("frame", function()
  Frame = Frame + 1
  local fx, fz = H.fx, H.fz
  if fx * Turn.fx + fz * Turn.fz < 0.97 then Turn.fx, Turn.fz, Turn.at = fx, fz, B.now end
end)

-- whether the hunter is hurt (read twice a second at most, by the packs that need it)
local Hurt = {at = -1, yes = false}
local function wounded()
  if B.now > Hurt.at then
    Hurt.at = B.now + 0.5
    Hurt.yes = player.health() < player.maxHealth()
  end
  return Hurt.yes
end

-- ---- packs ----

local Packs = {}
local packCount = 0
local MOOD_STATE = {roam = "roam", alert = "alert", trail = "trail", scatter = "flee", regroup = "regroup",
                    feed = "feed"}

local function plog(P, fmt, ...)
  if B.debug then print(string.format("compsognathus pack %d (%d): " .. fmt, P.id, P.n, ...)) end
end

-- drop the dead and the gone; the first one left leads
local function prune(P)
  local ms, rs, n = P.members, P.recs, 0
  for i = 1, #ms do
    local m = ms[i]
    if m.valid and m.alive and rs[i].pack == P then
      n = n + 1
      ms[n], rs[n] = m, rs[i]
    end
  end
  for i = #ms, n + 1, -1 do ms[i], rs[i] = nil, nil end
  P.n = n
  return n
end

local function newPack(c, now)
  packCount = packCount + 1
  local x, z = c.x, c.z
  local P = {id = packCount, members = {}, recs = {}, n = 0, mood = "roam", moodAt = now, moodUntil = now,
             cx = x, cz = z, minHd = 1e9, nearest = 1, lod = 1, nextTick = now, tickAt = now,
             plan = "forage", planUntil = now + B.rnd(10, 40), tx = x, tz = z, scamper = false,
             moveBest = 1e12, moveAt = now,
             knownAt = -1e9, lastX = x, lastZ = z, senseK = 0, bearing = 0, dist = TRAIL,
             threatX = x, threatZ = z, rx = x, rz = z,
             nipAt = now + B.rnd(5, 10), chirpAt = now + B.rnd(2, 12),
             bodyScan = now + B.rnd(1, 6), feedUntil = 0, fedUntil = 0, wary = false, waryAt = now, callAt = -1e9}
  Packs[#Packs + 1] = P
  return P
end

local function join(c, d)
  local now = B.now
  local x, z, best = c.x, c.z, nil
  for i = #Packs, 1, -1 do
    local P = Packs[i]
    if prune(P) == 0 then
      table.remove(Packs, i)
    elseif not best and P.n < 8 and P.mood == "roam" and (P.cx - x) ^ 2 + (P.cz - z) ^ 2 < PACK_JOIN ^ 2 then
      best = P
    end
  end
  local P = best or newPack(c, now)
  local k = P.n + 1
  P.members[k], P.recs[k], P.n = c, d, k
  d.pack = P
  d.oa = ((k - 1) % 5 - 2) * 0.28 + (random() - 0.5) * 0.2   -- trailing: its angle beside the others (radians)
  d.orr = 0.85 + 0.35 * random()                              -- ... and its distance (x the pack's)
  local sc = d.scale
  d.bite, d.lunge = (BITE + LUNGE * sc) * M, (BITE + 1.3 + LUNGE * sc) * M   -- its reach (see BITE)
  d.space = SPACE * sc * M                                    -- its room by the others
  d.mouth = (0.25 + 0.4 * sc) * M                             -- its centre from what it eats
  d.slow = (1 + 1.6 * sc) * M                                 -- it walks the last metres to a spot (its run is
  d.near = 0.3 * sc * M                                       -- 4 m/s x its size: too fast to turn onto it)
  local ox, oz = x - P.tx, z - P.tz                           -- roaming, regrouping: its spot by the others (where
  if ox * ox + oz * oz > (4 * d.space) ^ 2 then               -- it appeared, when that is near them)
    local a, r = random() * TAU, B.rnd(1, 3) * d.space
    ox, oz = cos(a) * r, sin(a) * r
  end
  d.ox, d.oz = ox, oz
  d.side = random() * TAU                                     -- feeding: its side of the body
  d.lodSlot, d.lodK = random(0, 3), 1
end

local function chirp(m, file, volume)
  sound.playAt(file or CHIRP, m.x, m.y + 40, m.z, volume or (0.7 + 0.3 * random()), 45 * M)
end

-- the pack's mood, and every member's state with it
local function setMood(P, mood, why, secs)
  local now = B.now
  if P.mood ~= mood then plog(P, "%s -> %s (%s) at %.0f m", P.mood, mood, why or "", P.minHd / M) end
  if mood == "trail" and P.mood ~= "trail" then P.nipAt = max(P.nipAt, now + B.rnd(6, 12)) end   -- (watch first)
  P.mood, P.moodAt, P.moodUntil = mood, now, now + (secs or 0)
  local state = MOOD_STATE[mood]
  for i = 1, P.n do
    local m, r = P.members[i], P.recs[i]
    if m.valid and m.alive and r.state ~= state and r.state ~= "ashore" then B.set(m, r, state, why) end
  end
end

local function moodNext(c, d)
  local P = d.pack
  if B.now > P.moodUntil + 25 and P.mood ~= "roam" and P.mood ~= "trail" and P.mood ~= "feed" then
    return "roam"                                         -- (a mood that should have ended long ago)
  end
  return MOOD_STATE[P.mood] or "roam"
end

local function scatter(P, x, z, why)
  local now = B.now
  P.threatX, P.threatZ = x, z
  P.nipAt = max(P.nipAt, now + 12)
  P.wary = false
  if P.mood == "scatter" then
    P.moodUntil = max(P.moodUntil, now + B.rnd(3, 5))      -- (they keep running)
    return
  end
  setMood(P, "scatter", why, B.rnd(4.5, 7.5))
end

local function alertPack(P, c, why)
  if P.mood ~= "roam" then return end
  chirp(c, ALERT, 1.0)
  setMood(P, "alert", why, B.rnd(1.4, 2.6))
end

-- ---- bodies ----

local reach = {}                     -- species -> half its body's size (a member eats d.mouth farther out)
local function bodyReach(species)
  local r = reach[species]
  if not r then
    local ok, info = pcall(content.species, species)
    local radius = ok and type(info) == "table" and info.radius or 128
    r = min(2.6 * M, 0.5 * radius)
    reach[species] = r
  end
  return r
end

local function startFeed(P, b, x, z, r, why)
  P.body, P.bx, P.bz, P.br = b, x, z, r
  P.feedUntil, P.feedOk = B.now + B.rnd(60, 150), B.now
  P.wary = false
  setMood(P, "feed", why)
end

local function edible(P, b, now)
  return b and b.valid and not b.alive and b.species ~= SPECIES and (b ~= P.fedBody or now > P.fedUntil)
end

local function findBody(P, now)
  local hint = P.bodyHint
  if hint then
    P.bodyHint = nil
    if edible(P, hint, now) and (not H.alive or dist(hint.x, hint.z, H.x, H.z) > 22 * M) then
      return startFeed(P, hint, hint.x, hint.z, bodyReach(hint.species), "a kill")
    end
  end
  local list = P.members[1]:nearby(FEED_FIND, DEAD)
  for i = 1, #list do
    local b = list[i]
    if edible(P, b, now) and (not H.alive or dist(b.x, b.z, H.x, H.z) > 22 * M) then
      return startFeed(P, b, b.x, b.z, bodyReach(b.species), "a body")
    end
  end
end

local function endFeed(P, why)
  P.fedBody, P.fedUntil = P.body, max(P.fedUntil, B.now + 150)
  P.body, P.wary = nil, false
  if B.now - P.knownAt < 5 and P.minHd < 60 * M and H.visible then
    P.bearing = atan(P.cz - H.z, P.cx - H.x)
    return setMood(P, "trail", why)
  end
  P.plan, P.planUntil = "forage", B.now + B.rnd(2, 6)
  setMood(P, "roam", why)
end

-- ---- the pack's tick ----

-- it keeps track of him: close by they know, else two members' senses by turns
local function packSense(P, now)
  if not H.visible then return end
  if P.minHd < 11 * M then
    P.knownAt, P.lastX, P.lastZ = now, H.x, H.z
    return
  end
  local n = P.n
  for _ = 1, min(2, n) do
    local k = P.senseK % n + 1
    P.senseK = k
    if B.track(P.members[k], P.recs[k]) then
      P.knownAt, P.lastX, P.lastZ = now, H.x, H.z
      return
    end
  end
end

-- he turns on one of them close by, or comes at it (not the one that darts at him or runs off after a nip), or runs
-- at them
local BUSY = {dart = true, nip = true, retreat = true}
local function turnedOn(P)
  if not H.visible then return false end
  local turning = B.now - Turn.at < 1.2 or H.speed > M
  for i = 1, P.n do
    local r = P.recs[i]
    if r.hd < TURNED_ON and not BUSY[r.state] and facing(r.x, r.z, 0.82) then
      if turning then
        scatter(P, H.x, H.z, H.speed > M and "he comes at it" or "he turned on it")
        return true
      end
      if r.state == "trail" or r.state == "stare" then     -- it came into his view too close: it backs off
        B.set(P.members[i], r, "retreat", "too close in his view")
      end
    end
  end
  if H.running and P.minHd < 20 * M and facing(P.cx, P.cz, 0.8) then
    scatter(P, H.x, H.z, "he runs at them")
    return true
  end
  return false
end

local shorePoint
local function roamTick(P, now)
  local mh = P.minHd
  P.lod = mh < LOD_NEAR and 1 or mh < LOD_FAR and 2 or 4
  local L = P.recs[1]
  if P.plan == "forage" then
    if wet(P.tx, P.tz) then                             -- (their place is in the water: the nearest dry ground)
      local x, z = shorePoint(P.tx, P.tz)
      if x then P.tx, P.tz = x, z end
    end
    if now > P.planUntil then                           -- on to another place: mostly a scamper, now and then a stroll
      local stroll = random() < 0.12
      local x, z = P.members[1]:wander((stroll and B.rnd(4, 8) or B.rnd(12, 30)) * M)
      if x then
        P.plan, P.tx, P.tz, P.scamper, P.callTries = "move", x, z, not stroll, nil
        P.moveBest, P.moveAt = 1e12, now
        for i = 1, P.n do                               -- the leader goes first, the others follow one by one
          local r = P.recs[i]
          r.act, r.startAt = nil, now + (i == 1 and 0 or B.rnd(0.2, 1.6))
        end
      else
        P.planUntil = now + 4
      end
    end
  else
    local left = dist(L.x, L.z, P.tx, P.tz)
    if left < P.moveBest - 2 * M then
      P.moveBest, P.moveAt = left, now
    elseif now - P.moveAt > (P.scamper and 6 or 20) then  -- the leader gets no closer:
      if P.callTries and P.callTries < 2 then             -- on its way to a call, another way round to the caller
        P.callTries = P.callTries + 1
        P.callA = P.callA + (P.callTries == 1 and 0.7 or -1.4)
        P.tx, P.tz = dryPoint(P.callX, P.callZ, P.callA, P.callR)
        P.moveBest, P.moveAt = 1e12, now
      else                                                -- else they stay here a while
        P.plan, P.planUntil, P.tx, P.tz, P.callTries = "forage", now + B.rnd(8, 20), L.x, L.z, nil
      end
    end
  end
  if now > P.bodyScan then
    P.bodyScan = now + B.rnd(5, 8)
    findBody(P, now)
  end
end

local MOODS = {}

MOODS.alert = function(P, now)
  if now < P.moodUntil then return end
  if H.visible and P.minHd < TURNED_ON then return scatter(P, H.x, H.z, "he is too close") end
  if H.visible and now - P.knownAt < 3 and P.minHd < 80 * M then
    P.bearing = atan(P.cz - H.z, P.cx - H.x)
    return setMood(P, "trail", "follows him")
  end
  setMood(P, "roam", "nothing more")
end

MOODS.trail = function(P, now, dt)
  local known = now - P.knownAt
  if known > LOSE_AFTER or (P.minHd > FORGET_FAR and known > 3) or not H.visible then
    -- lost him: they go and look where they last knew him
    P.plan, P.tx, P.tz, P.scamper = "move", P.lastX, P.lastZ, dist(P.cx, P.cz, P.lastX, P.lastZ) > 25 * M
    P.moveBest, P.moveAt = 1e12, now
    return setMood(P, "roam", "lost him")
  end
  if turnedOn(P) then return end
  -- the side of him the pack keeps: within 55 degrees of his back; he turns further, it goes round after him
  local behind = atan(-H.fz, -H.fx)
  local off = wrapAngle(behind - P.bearing)
  if abs(off) > 0.96 then
    local step = min(abs(off) - 0.96, 0.35 * dt)
    P.bearing = wrapAngle(P.bearing + (off > 0 and step or -step))
  end
  -- its distance: closer while he stands, bolder when he is hurt, farther while he walks their way
  local want = TRAIL
  if H.still > 4 then want = 12 * M
  elseif wounded() then want = 14 * M
  elseif H.speed > M and facing(P.cx, P.cz, 0.7) then want = 22 * M end
  P.dist = P.dist + (want - P.dist) * min(1, dt * 0.6)
  -- the nips: he stands still (or is hurt), they know where he is, now and then
  if now > P.nipAt and known < 1.5 then
    local hurt = wounded()
    if not (H.still > 3 or hurt) then
      P.nipAt = now + 0.5
      return
    end
    local best, bs, second, ss = nil, 1e9, nil, 1e9
    for i = 1, P.n do
      local r = P.recs[i]
      if r.state == "trail" and r.hd < 28 * M then
        local dx, dz = r.x - H.x, r.z - H.z
        local l = sqrt(dx * dx + dz * dz) + 1
        local score = (dx * H.fx + dz * H.fz) / l + l / (30 * M)   -- behind him and near first
        if score < bs then
          best, bs, second, ss = i, score, best, bs
        elseif score < ss then
          second, ss = i, score
        end
      end
    end
    if best then
      B.set(P.members[best], P.recs[best], "dart", hurt and "he is hurt" or "he stands still")
      if second and random() < 0.35 then B.set(P.members[second], P.recs[second], "dart", "a second one") end
      P.nipAt = now + (hurt and B.rnd(6, 11) or B.rnd(9, 16))
    else
      P.nipAt = now + 2
    end
  end
end

MOODS.scatter = function(P, now)
  if now < P.moodUntil then return end
  -- the rally point: where most of them ran, away from the danger (30-60 m from it, dry)
  local ox, oz = P.threatX, P.threatZ
  if H.visible then ox, oz = H.x, H.z end
  local r = min(60 * M, max(B.rnd(30, 38) * M, dist(ox, oz, P.cx, P.cz)))
  P.rx, P.rz = dryPoint(ox, oz, atan(P.cz - oz, P.cx - ox), r)
  setMood(P, "regroup", "rally", B.rnd(9, 15))
end

MOODS.regroup = function(P, now)
  if turnedOn(P) then return end
  local there = 0
  for i = 1, P.n do
    if P.recs[i].there then there = there + 1 end
  end
  if now < P.moodUntil and (there < P.n * 0.7 or now - P.moodAt < 6) then return end
  local b = P.body or P.bodyHint
  P.body, P.bodyHint = nil, nil
  if edible(P, b, now) and (not H.visible or dist(b.x, b.z, H.x, H.z) > 25 * M) then
    return startFeed(P, b, b.x, b.z, bodyReach(b.species), "back to the body")
  end
  if H.visible and now - P.knownAt < 25 and P.minHd < FORGET_FAR then
    P.bearing = atan(P.cz - H.z, P.cx - H.x)
    return setMood(P, "trail", "back after him")
  end
  P.plan, P.planUntil = "forage", now + B.rnd(5, 15)
  setMood(P, "roam", "regrouped")
end

MOODS.feed = function(P, now)
  local b = P.body
  if b and not (b.valid and not b.alive) then return endFeed(P, "the body is gone") end
  if now > P.feedUntil then return endFeed(P, "sated") end
  local eating, stuck = 0, 0
  for i = 1, P.n do
    local r = P.recs[i]
    if r.eating then eating = eating + 1 elseif (r.fails or 0) >= 3 then stuck = stuck + 1 end
  end
  if eating > 0 or P.wary then P.feedOk = now end
  if eating == 0 and not P.wary and (stuck == P.n or now - P.feedOk > 25) then
    P.fedUntil = now + 300                               -- (and they leave it alone for 5 minutes)
    return endFeed(P, "cannot get at it")
  end
  if not H.visible then
    P.wary, P.heads = false, false
    return
  end
  local hb = dist(H.x, H.z, P.bx, P.bz)
  local known = now - P.knownAt < 2.5
  P.heads = known and hb < 28 * M and (H.speed > M or P.minHd < 18 * M)   -- he comes near: heads up, they watch him
  if known and hb < BODY_CLEAR then
    if not P.wary then
      P.wary, P.waryAt = true, now
      local m = P.members[P.nearest]
      if m and P.minHd < CHIRP_HEARD then chirp(m, THREAT, 1.0) end
      plog(P, "the hunter at the body (%.0f m): they back off", hb / M)
    end
    if P.minHd < 7 * M then return scatter(P, H.x, H.z, "he came at them") end
  elseif P.wary and (hb > BODY_CLEAR + 4 * M or not known) and now - P.waryAt > 2 then
    P.wary = false
    plog(P, "the hunter left the body: they eat again")
  end
end

local function chirps(P, now)
  local by = P.answerBy
  if by and now >= P.answerAt then
    P.answerBy = nil
    if by.valid and by.alive and P.minHd < CHIRP_HEARD then chirp(by) end
  end
  if now < P.chirpAt then return end
  local mood = P.mood
  P.chirpAt = now + (mood == "regroup" and B.rnd(1.2, 3) or mood == "roam" and B.rnd(5, 14) or B.rnd(3.5, 9))
  if mood == "scatter" or mood == "alert" or P.minHd > CHIRP_HEARD then return end
  chirp(P.members[random(P.n)])
  if P.n > 1 and random() < 0.8 then P.answerAt, P.answerBy = now + B.rnd(0.3, 0.9), P.members[random(P.n)] end
end

local function packTick(P)
  local now = B.now
  local n = prune(P)
  if n == 0 then return end
  local dt = min(1.5, now - P.tickAt)
  P.tickAt = now
  local recs = P.recs
  local sx, sz, mn, mi = 0, 0, 1e12, 1
  for i = 1, n do
    local r = recs[i]
    sx, sz = sx + r.x, sz + r.z
    if r.hd < mn then mn, mi = r.hd, i end
  end
  P.cx, P.cz, P.minHd, P.nearest = sx / n, sz / n, mn, mi
  local mood = P.mood
  if mood == "roam" then
    P.nextTick = now + 0.8 + 0.4 * random()
    roamTick(P, now)
  else
    P.nextTick = now + 0.25 + 0.1 * random()
    if mood ~= "scatter" then packSense(P, now) end
    MOODS[mood](P, now, dt)
  end
  if P.n > 0 then chirps(P, now) end
end

-- ---- the members ----

local states = {}

-- on its way to (x, z): true when it has not come 2 m closer for `secs` (on a hillside the way finding can send a
-- runner round in circles; the module's watchdog only sees that it moves). Called from the sense ticks.
local function noWay(d, x, z, secs)
  local l, now = dist(d.x, d.z, x, z), B.now
  if d.pgX ~= x or d.pgZ ~= z or l < d.pgBest - 2 * M then
    d.pgX, d.pgZ, d.pgBest, d.pgAt = x, z, l, now
    return false
  end
  return now - d.pgAt > secs
end

-- standing: c:idle() plays the species' idles (set below: idle_active, idle_passive, look, eat), starting with the
-- one given (a tenth of the cost of a step; it may change to another after a loop or two)
local function stand(c, d, anim, secs)
  d.act, d.actEnd, d.holding = "idle", B.now + (secs or 0), true
  if anim then c.anim = anim end
end

-- roaming: what a member does next at the pack's place (where they go, or where they forage)
local FORAGE = {EAT, EAT, EAT, EAT, LOOK, LOOK, IDLE_A, IDLE_A, IDLE_A, IDLE_P}
local LENGTH = {[EAT] = {4.5, 9}, [LOOK] = {2.4, 4.8}, [IDLE_A] = {2.5, 5}, [IDLE_P] = {5, 9}}
local function roamChoose(c, d, P)
  local now = B.now
  local move = P.plan == "move"
  if move and now < (d.startAt or 0) then return stand(c, d, LOOK, d.startAt - now) end
  local gx, gz = P.tx + d.ox, P.tz + d.oz
  local far = dist(c.x, c.z, gx, gz)
  local near = 2 * d.space + M                                    -- (7 m at scale 2.5)
  if far > max(near, d.slow) and (P.scamper or not move or far > 2 * near) then   -- a dash after the others
    d.act, d.gx, d.gz, d.run, d.actEnd, d.holding = "go", gx, gz, true, now + far / (3 * M) + 5, false
  elseif far > near then                                          -- a stroll with them
    d.act, d.gx, d.gz, d.run, d.actEnd, d.holding = "go", gx, gz, false, now + far / (0.4 * M) + 5, false
  elseif not move and random() < 0.1 then                         -- a few steps to another spot by the others
    local a, r = random() * TAU, B.rnd(1, 3) * d.space
    d.ox, d.oz = cos(a) * r, sin(a) * r
    d.act, d.gx, d.gz, d.run, d.actEnd, d.holding = "go", P.tx + d.ox, P.tz + d.oz, false, now + 15, false
  else                                                            -- pecks, looks about, stands, rests
    local anim = FORAGE[random(#FORAGE)]
    local len = LENGTH[anim]
    stand(c, d, anim, B.rnd(len[1], len[2]))
  end
end

states.roam = {
  sense = 0.8, limit = 600, next = "roam", stuck = 20,
  enter = function(c, d) d.act = nil end,
  exit = function(c, d)
    if d.lodK ~= 1 then
      c.speed = 1
      d.lodK = 1
    end
  end,
  onStuck = function(c, d)                              -- it cannot get there: another spot
    local P = d.pack
    if P.members[1] == c and P.plan == "move" then
      P.plan, P.planUntil, P.tx, P.tz = "forage", B.now + B.rnd(3, 8), d.x, d.z
    end
    local a, r = random() * TAU, B.rnd(1, 3) * d.space
    d.ox, d.oz = cos(a) * r, sin(a) * r
    d.act = nil
  end,
  run = function(c, d)
    local P = d.pack
    local k = P.lod
    if k ~= d.lodK then                                 -- far off: it moves every k-th frame, k times as far
      c.speed = k
      d.lodK = k
    end
    if k > 1 and (Frame + d.lodSlot) % k ~= 0 then return end
    local act = d.act
    if act == "idle" then
      if B.now < d.actEnd then return c:idle() end
    elseif act == "go" then
      local _, arrived = B.goTo(c, d, d.gx, d.gz, d.run, 0.8 * d.space)
      if arrived then d.act = nil end
      return
    end
    if P.plan == "move" and P.members[1] == c then      -- the leader: on to the place
      d.act, d.holding = "lead", false
      local _, arrived = B.goTo(c, d, P.tx, P.tz, P.scamper, 1.5 * M)
      if arrived then
        P.plan, P.planUntil, P.callTries = "forage", B.now + B.rnd(30, 90), nil
        d.act = nil
      end
      return
    end
    roamChoose(c, d, P)
    if d.act == "go" then
      B.goTo(c, d, d.gx, d.gz, d.run, 0.8 * d.space)
    else
      c:idle()
    end
  end,
  tick = function(c, d)
    local now = B.now
    if d.act == "go" then
      if dist(d.x, d.z, d.gx, d.gz) < d.space then
        d.act = nil
      elseif now > d.actEnd or noWay(d, d.gx, d.gz, 4) then  -- no way there: another spot next time
        d.act = nil
        local a, r = random() * TAU, B.rnd(1, 3) * d.space
        d.ox, d.oz = cos(a) * r, sin(a) * r
      end
    end
  end,
}

states.alert = {
  mode = "aware", sense = 0.3, limit = 6, next = moodNext,
  enter = function(c, d)
    d.holding = true
    c.anim = LOOK
  end,
  run = function(c, d)
    local P = d.pack
    c:turnToward(P.lastX, P.lastZ, 360)
    c:idle()
  end,
}

-- trailing: its place by him (dry); it darts there when it is off it, and watches him from there
local HOLD = {LOOK, LOOK, LOOK, LOOK, IDLE_A, IDLE_A, EAT}
local function trailPlace(d, P)
  local a, r = P.bearing + d.oa, P.dist * d.orr
  local x, z = H.x + cos(a) * r, H.z + sin(a) * r
  if wet(x, z) then x, z = dryPoint(H.x, H.z, a, r) end
  d.sx, d.sz = x, z
end

states.trail = {
  mode = "aware", sense = 0.3, limit = 120, next = moodNext, stuck = 7,
  enter = function(c, d)
    d.dash, d.holding, d.far = false, true, true
    c.anim = LOOK
    trailPlace(d, d.pack)
  end,
  onStuck = function(c, d)                              -- its place is out of reach: another one
    d.oa = d.oa + (random() < 0.5 and -0.6 or 0.6)
    d.dash, d.holding = false, true
  end,
  run = function(c, d)
    if d.dash then
      local _, arrived = B.goTo(c, d, d.sx, d.sz, d.far, 1.2 * M)
      if arrived then
        d.dash, d.holding = false, true
        c.anim = HOLD[random(#HOLD)]
      end
      return
    end
    c:turnToward(H.x, H.z, 220)
    c:idle()
  end,
  tick = function(c, d)
    local P = d.pack
    if P.mood ~= "trail" then return B.set(c, d, moodNext(c, d), P.mood) end
    if d.hd < STARE and B.lookedAt(c, 0.9) then return B.set(c, d, "stare", "he looks at it") end
    trailPlace(d, P)
    local off = dist(d.x, d.z, d.sx, d.sz)
    d.far = off > 0.6 * d.slow                            -- (a run, and the last metres at a walk)
    if not d.dash then
      if off > 4.5 * M or d.hd < P.dist * 0.55 then d.dash, d.holding, d.pgX = true, false, nil end
    elseif off < 1.5 * M or noWay(d, d.sx, d.sz, 3) then
      if off >= 1.5 * M then d.oa = d.oa + (random() < 0.5 and -0.5 or 0.5) end   -- (no way there: another place)
      d.dash, d.holding = false, true
      c.anim = HOLD[random(#HOLD)]
    end
  end,
}

states.stare = {
  mode = "aware", sense = 0.25, limit = 14, next = "retreat",
  enter = function(c, d) d.stareD, d.stareEnd, d.holding = d.hd, nil, true end,
  run = function(c, d)
    c:turnToward(H.x, H.z, 300)
    B.play(c, LOOK)
  end,
  tick = function(c, d)
    local P = d.pack
    if P.mood ~= "trail" then return B.set(c, d, moodNext(c, d), P.mood) end
    if d.hd < 10 * M then return B.set(c, d, "retreat", "too close to him") end
    if d.hd < d.stareD - 4 * M and (d.hd < 26 * M or d.hd < d.stareD - 12 * M) then
      return B.set(c, d, "retreat", "he comes closer")
    end
    if B.lookedAt(c, 0.86) then
      d.stareEnd = nil
    else
      d.stareEnd = d.stareEnd or B.now + B.rnd(0.4, 1.4)
      if B.now > d.stareEnd then B.set(c, d, "trail", "he looks away") end
    end
  end,
}

states.retreat = {
  mode = "aware", sense = 0.3, limit = 8, next = moodNext, stuck = 3,
  enter = function(c, d)
    local a = atan(c.z - H.z, c.x - H.x) + B.rnd(-0.5, 0.5)
    d.rx, d.rz = dryPoint(H.x, H.z, a, B.rnd(20, 26) * M)
    d.turned = false
  end,
  onStuck = function(c, d) B.set(c, d, moodNext(c, d), "stuck") end,
  run = function(c, d)
    if not d.turned then                                -- it turns on the spot first (its run cannot turn short)
      d.turned = c:turnToward(d.rx, d.rz, 540) < 30
      return c:idle()
    end
    local _, arrived = B.goTo(c, d, d.rx, d.rz, true, 1.5 * M)
    if arrived then B.set(c, d, moodNext(c, d), "backed off") end
  end,
  tick = function(c, d)
    if noWay(d, d.rx, d.rz, 2.5) then B.set(c, d, moodNext(c, d), "no way back") end
  end,
}

states.dart = {
  mode = "hunt", sense = 0.2, limit = 7, next = "retreat", stuck = 3,
  onStuck = function(c, d) B.set(c, d, "retreat", "no way in") end,
  run = function(c, d)
    local hd = B.dist(c)
    if hd < d.lunge then                                -- the lunge: it faces him and snaps forward, biting at him
      if hd < d.bite and c:attackHunter() then return B.set(c, d, "nip", "nips him") end
      c:turnToward(H.x, H.z, 720)
      B.play(c, NIP, 0.3)
      return
    end
    B.goTo(c, d, H.x - H.fx * 0.6 * M, H.z - H.fz * 0.6 * M, true, 0)   -- to his heel
  end,
  tick = function(c, d)
    if not H.alive then return B.set(c, d, moodNext(c, d), "he is dead") end
    if d.hd < 8 * M and B.since(d) > 0.4 and B.lookedAt(c, 0.8) then return B.set(c, d, "retreat", "he turned") end
    if d.hd > 32 * M then return B.set(c, d, moodNext(c, d), "he got away") end
    if noWay(d, H.x - H.fx * 0.6 * M, H.z - H.fz * 0.6 * M, 2.5) then B.set(c, d, "retreat", "no way to him") end
  end,
}

states.nip = {
  mode = "aware", sense = 0.3, limit = 1.5, next = "retreat",
  run = function(c, d)
    c:turnToward(H.x, H.z, 300)
    if B.play(c, NIP) then B.set(c, d, "retreat", "nipped") end   -- (out of the sticky kill animation)
  end,
}

-- scattering: a point r away from the danger at (x, z), its own way
local function fleePoint(d, px, pz, x, z, r)
  local a = atan(pz - z, px - x) + (random() - 0.5) * 1.9
  d.fx, d.fz = dryPoint(px, pz, a, r)
end

states.flee = {
  mode = "aware", sense = 0.3, limit = 12, next = moodNext, stuck = 3,
  enter = function(c, d)
    local P = d.pack
    fleePoint(d, c.x, c.z, P.threatX, P.threatZ, d.hitFar and B.rnd(45, 55) * M or B.rnd(28, 40) * M)
    d.hitFar = nil
    d.hopAt = B.now + random() * 0.35                   -- they do not all jump in the same frame
    d.hopping = random() < 0.65
    d.safe, d.turned = false, false
  end,
  onStuck = function(c, d) fleePoint(d, d.x, d.z, H.x, H.z, B.rnd(20, 30) * M) end,
  run = function(c, d)
    local now = B.now
    if now < d.hopAt then return c:idle() end
    if d.hopping then
      c:turnToward(d.fx, d.fz, 720)
      if B.play(c, HOP, 0.15) or now - d.hopAt > 0.8 then d.hopping = false end
      return
    end
    if not d.turned then                                -- (the others turn on the spot first)
      d.turned = c:turnToward(d.fx, d.fz, 540) < 30
      return c:idle()
    end
    if d.safe then
      c:turnToward(H.x, H.z, 200)
      return c:idle()
    end
    local _, arrived = B.goTo(c, d, d.fx, d.fz, true, max(2 * M, 0.5 * d.slow))
    if arrived then
      d.safe, d.holding = true, true
      c.anim = LOOK
    end
  end,
  tick = function(c, d)
    if d.safe then
      if H.visible and d.hd < 16 * M then              -- he comes on: it runs on
        d.safe, d.holding = false, false
        fleePoint(d, d.x, d.z, H.x, H.z, B.rnd(20, 30) * M)
      end
    elseif not d.hopping and noWay(d, d.fx, d.fz, 2) then   -- no way there: another way
      fleePoint(d, d.x, d.z, H.x, H.z, B.rnd(20, 30) * M)
    end
  end,
}

states.regroup = {
  mode = "aware", sense = 0.3, limit = 20, next = moodNext, stuck = 6,
  enter = function(c, d) d.there, d.far = false, true end,
  exit = function(c, d) d.there = nil end,
  onStuck = function(c, d)                              -- it waits where it is
    d.there, d.holding = true, true
    c.anim = LOOK
  end,
  run = function(c, d)
    local P = d.pack
    if d.there then
      c:turnToward(P.lastX, P.lastZ, 160)
      return c:idle()
    end
    local _, arrived = B.goTo(c, d, P.rx + d.ox, P.rz + d.oz, d.far, 1.2 * M)
    if arrived then
      d.there, d.holding = true, true
      c.anim = LOOK
    end
  end,
  tick = function(c, d)
    local P = d.pack
    if P.mood ~= "regroup" then return B.set(c, d, moodNext(c, d), P.mood) end
    if not d.there then
      local gx, gz = P.rx + d.ox, P.rz + d.oz
      local l = dist(d.x, d.z, gx, gz)
      d.far = l > d.slow                                 -- runs, and walks the last steps
      if l < 1.5 * d.space or noWay(d, gx, gz, 3) then
        d.there, d.holding = true, true
        c.anim = LOOK
      end
    end
  end,
}

states.feed = {
  mode = "aware", keepDead = true, sense = 0.4, limit = 90, next = moodNext, stuck = 8,
  enter = function(c, d) d.eating, d.farFood, d.stand, d.at, d.fails = false, true, nil, nil, 0 end,
  exit = function(c, d) d.stand, d.at, d.fails = nil, nil, nil end,
  onStuck = function(c, d)                              -- its side of the body is out of reach: another one
    d.side, d.fails = random() * TAU, d.fails + 1
  end,
  run = function(c, d)
    local P = d.pack
    if P.wary then                                      -- he is at the body: it waits farther off, watching him
      d.eating = false
      if d.at then
        c:turnToward(H.x, H.z, 200)
        return c:idle()
      end
      if not d.stand then
        local a = atan(P.bz - H.z, P.bx - H.x) + (d.side % 2.0) - 1.0
        d.stand, d.wx, d.wz = true, dryPoint(P.bx, P.bz, a, B.rnd(15, 18) * M)
      end
      local _, arrived = B.goTo(c, d, d.wx, d.wz, true, 1.5 * M)
      if arrived then
        d.at, d.holding = true, true
        c.anim = LOOK
      end
      return
    end
    d.stand, d.at = nil, nil
    if d.fails >= 3 then                                -- it cannot get at the body (a steep slope): it waits by
      c:turnToward(P.bx, P.bz, 150)
      return c:idle()
    end
    if d.eating then
      if P.heads then c:turnToward(H.x, H.z, 200) else c:turnToward(P.bx, P.bz, 150) end
      return c:idle()                                   -- (eats; now and then looks up, stands a moment)
    end
    local r = P.br + d.mouth
    local _, arrived = B.goTo(c, d, P.bx + cos(d.side) * r, P.bz + sin(d.side) * r, d.farFood, d.near)
    if arrived then
      d.eating, d.holding, d.up = true, true, EAT
      c.anim = EAT
    end
  end,
  tick = function(c, d)
    local P = d.pack
    if P.mood ~= "feed" then return B.set(c, d, moodNext(c, d), P.mood) end
    local r = P.br + d.mouth
    local gx, gz = P.bx + cos(d.side) * r, P.bz + sin(d.side) * r
    local l = dist(d.x, d.z, gx, gz)
    d.farFood = l > d.slow                              -- it runs to its place, then steps up to the body
    if not d.eating and not P.wary and d.fails < 3 and noWay(d, gx, gz, 3) then
      d.side, d.fails = random() * TAU, d.fails + 1
      if d.fails >= 3 then
        d.holding = true
        c.anim = LOOK
      end
    end
    if d.eating then
      local up = P.heads and LOOK or EAT
      if up ~= d.up then                                  -- heads up while he comes near, then on eating
        d.up = up
        c.anim = up
      end
      if P.n > 1 and not P.heads and random() < 0.012 then   -- squabbles over its place: a hiss, another side
        if P.minHd < CHIRP_HEARD then chirp(c, THREAT, 0.8) end
        d.side = d.side + B.rnd(1.0, 2.0) * (random() < 0.5 and -1 or 1)
        d.eating, d.holding = false, false
      end
    elseif not P.wary and l < 1.5 * d.near then
      d.eating, d.holding, d.up = true, true, EAT
      c.anim = EAT
    end
  end,
}

-- in deep water (spawned there, pushed in): it swims for the nearest dry ground with a shallow shelf before it (the
-- stock swim cannot climb a steep bank; from the shallows the module's walk steps out), another one when it gets
-- nowhere, then rejoins the pack
local function depthAt(x, z)
  local w = world.water(x, z)
  return w and w - world.ground(x, z) or 0
end

function shorePoint(x, z)
  for r = 4, 100, 6 do
    local a0 = random() * TAU
    for k = 0, 15 do
      local a = a0 + k * TAU / 16
      local ca, sa = cos(a), sin(a)
      local px, pz = x + ca * r * M, z + sa * r * M
      if depthAt(px, pz) < 10 and depthAt(px - ca * 4 * M, pz - sa * 4 * M) < 70 then return px, pz end
    end
  end
  return nil
end

states.ashore = {
  sense = 0.4, limit = 40, next = moodNext, stuck = 6,
  enter = function(c, d)
    d.ax, d.az = shorePoint(d.x, d.z)
    if not d.ax then d.ax, d.az = d.x, d.z end
  end,
  onStuck = function(c, d)
    local x, z = shorePoint(d.x, d.z)
    if x then d.ax, d.az = x, z end
  end,
  run = function(c, d) B.goTo(c, d, d.ax, d.az, true, 0.5 * M) end,   -- (the stock swim, then out at a run)
  tick = function(c, d)
    if d.depth < 20 and B.now - d.wetAt > 1 then return B.set(c, d, moodNext(c, d), "ashore") end
    if noWay(d, d.ax, d.az, 5) then                     -- that bank is too steep: another one
      local x, z = shorePoint(d.x, d.z)
      if x then d.ax, d.az = x, z end
    end
  end,
}

-- ---- what it perceives (each member for itself; the pack answers once) ----

local function onHit(c, d, hit)
  local P = d.pack
  if hit.by == "hunter" then P.knownAt, P.lastX, P.lastZ = B.now, hit.x, hit.z end
  d.hitFar = true                                       -- the hit one runs farther
  if P.mood == "scatter" then
    P.threatX, P.threatZ = hit.x, hit.z
    return B.set(c, d, "flee", "hit")
  end
  scatter(P, hit.x, hit.z, "hit")
end

local function onNoise(c, d, noise)
  local P = d.pack
  P.knownAt, P.lastX, P.lastZ = B.now, noise.x, noise.z
  if noise.dist < SHOT_NEAR then return scatter(P, noise.x, noise.z, "a shot") end
  alertPack(P, c, "a shot far off")
end

local function onNotice(c, d, cause)
  local P = d.pack
  P.knownAt, P.lastX, P.lastZ = B.now, H.x, H.z
  if d.hd < 8 * M then return scatter(P, H.x, H.z, cause .. ", close by") end
  alertPack(P, c, cause)
end

local function onCall(c, d, call)
  local P = d.pack
  local now = B.now
  if P.mood ~= "roam" or now < P.callAt + 5 then return end
  P.callAt = now
  -- they go to have a look: to 22 m short of the caller, on their side
  local dx, dz = P.cx - call.x, P.cz - call.z
  local l = sqrt(dx * dx + dz * dz) + 1
  P.callX, P.callZ, P.callA, P.callR, P.callTries = call.x, call.z, atan(dz, dx), min(l, 22 * M), 0
  P.tx, P.tz = dryPoint(call.x, call.z, P.callA, P.callR)
  P.plan, P.scamper = "move", l > 40 * M
  P.moveBest, P.moveAt = 1e12, now
  for i = 1, P.n do P.recs[i].act, P.recs[i].startAt = nil, now + (i == 1 and 0 or B.rnd(0.2, 1.6)) end
  plog(P, "the call, %.0f m: they go to look", l / M)
end

local function onAlarm(c, d, alarm)
  local P = d.pack
  if alarm.kind == "death" then                         -- one of their kind died near them
    if alarm.byHunter and H.visible then
      P.knownAt, P.lastX, P.lastZ = B.now, H.x, H.z
      return scatter(P, H.x, H.z, "one of them killed")
    end
    return scatter(P, alarm.x, alarm.z, "one of them died")
  elseif alarm.kind == "kill" then                      -- another creature died near them: food, later
    if P.mood ~= "feed" and edible(P, alarm.from, B.now) then P.bodyHint = alarm.from end
  end
end

local function onHunterGone(c, d)
  local P = d.pack
  if P.mood == "feed" then return B.set(c, d, "feed", "keeps eating") end
  -- (asked of the game itself, by his health: right after a reload of the scripts B.H is not filled in until the
  -- next frame, and player.alive() is false in that frame)
  local health = player.health()
  if health and health <= 0 and B.now - P.knownAt < 10 and P.minHd < 50 * M then
    local x, _, z = player.pos()
    if x then return startFeed(P, nil, x, z, 0.3 * M, "the hunter is dead") end
  end
  P.plan, P.planUntil = "forage", B.now + B.rnd(3, 8)
  setMood(P, "roam", "hunter gone")
end

-- their bite takes a little health, not the hunter's life
on("creature_attack", function(e)
  if e.hunter and e.creature.species == SPECIES then e.damage = NIP_DAMAGE end
end)

-- one shot dead far off: its death plays at the normal pace
on("death", function(e)
  local c = e.creature
  local d = c and B.record(c)
  if d and d.lodK and d.lodK ~= 1 and c.valid then
    c.speed = 1
    d.lodK = 1
  end
end)

-- c:idle(): the two idles of the Coelophysis, the head-tilt look and pecking at the ground
pcall(ai.setIdles, SPECIES, {IDLE_A, IDLE_P, LOOK, EAT})

return B.define{
  species = SPECIES,
  start = "roam",
  states = states,
  sense = 0.5,
  touch = 6 * M,                     -- a hunter this close is noticed whatever its senses say
  hearSteps = 26 * M,                -- his running steps (x its hearing 0.85: 22 m)
  hearWalk = 9 * M,                  -- his walking ones (8 m)
  keepSight = 1.35, keepSmell = 1.3, -- a pack that follows him keeps him in view a little longer
  deathAlarm = 60 * M,
  deathNearby = 70 * M,              -- a kill this close: food
  calmHush = 3,
  huntStart = 1,                     -- (the dart runs no stock AI)
  swimDepth = 90,                    -- the Coelophysis swims from 0.9 m x its size
  killAnim = KILL,
  onHit = onHit, onNoise = onNoise, onNotice = onNotice, onCall = onCall, onAlarm = onAlarm,
  onHunterGone = onHunterGone,
  init = function(c, d) join(c, d) end,
  tick = function(c, d)
    local P = d.pack
    if B.now >= P.nextTick then packTick(P) end
    if d.depth > d.swimAt and d.state ~= "ashore" and not d.fight then
      return B.set(c, d, "ashore", "in deep water")
    end
    if d.fight and d.lodK ~= 1 then                      -- a fight: its own AI at the normal pace
      c.speed = 1
      d.lodK = 1
    end
  end,
}

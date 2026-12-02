-- Concavenator: the big aggressive patroller, built on the pack's brain module (brains/common.lua: senses, events, modes,
-- the state helper with time limits and a watchdog). main.lua gives it to every Concavenator; it runs in place of the
-- Ceratosaurus AI the species is built on and hands that AI what it does best: the calm walk with its idles (look, call,
-- roar) and the attack (its run with the wobble, the way round trees, rocks and water, swimming, the kill with the
-- Ceratosaurus' death camera).
--
-- It notices the hunter as the original creatures do (the game's sight and smell test with the wind, camouflage and
-- cover scent; sight 0.85, smell 0.9: a keen nose), hears his shots as far as each weapon's noise carries and his
-- running steps within 18 m, answers the Concavenator call and comes to a kill within 60 m. Its nose does more than the
-- game's test: a faint scent on the wind (the game's smell measure below 1.6; it notices below 1) makes it stop and
-- sniff, and his trail on the ground (where he walked in the last 90 s, 35 s with cover scent; water and a relocation
-- break it) is something it can follow.
--
--   patrol      its beat: five posts 50-120 m round the place where it appeared, walked in turn with the Ceratosaurus'
--               own walk and idles. A post it cannot reach is moved; after a chase it goes back to the nearest one.
--   mark        at each post: it sniffs the ground (its mark) and looks round; at some posts, every 1.5-3.5 minutes, a
--               territorial call that carries far (another Concavenator within 250 m may call back: answer)
--   whiff       patrolling, it caught a faint scent of him on the wind (it stops, faces into the wind and sniffs) or
--               crossed his fresh trail (nose to the ground): then it tracks, or walks on when the scent was nothing
--   track       it follows his scent: on the wind in legs toward where it comes from (the error shrinks as the scent
--               gets stronger), a sniff with the head up after each leg; weaker than before: it casts across the wind,
--               side to side; three weak sniffs: it gives up. Or along his trail, mark by mark, nose down, faster while
--               the trail is fresh. It smelled him for sure (the game's measure below 1, beyond 35 m): the same, surer,
--               at a fast walk. Seeing him, or his scent within 26 m: the display (or the charge)
--   investigate a shot (it runs to where its ears put it: 8 % of the distance off), a kill or a dead Concavenator near it
--               (runs), the Concavenator call (walks). At a shot's place it sniffs for his trail and tracks it; at a body
--               it feeds (scavenge); at the place of a call it looks round and calls itself
--   scavenge    feeds at a body (bite, pull, shake; looks up now and then) for 40-80 s
--   answer      the Concavenator call: it turns to it and, when the game picks it to answer, calls back with the
--               game's answer, then comes (investigate); a rival's territorial call: it calls back from where it is
--   display     it noticed him beyond 14 m: it turns to him with a bark and rears with the back arched under its hump,
--               roaring (twice, with a stare between, when he is beyond 50 m). He runs, comes within 10 m, or shoots:
--               it charges at once
--   charge      the Ceratosaurus' own attack (a bark as it starts, a snarl as it closes in), relentless: it keeps him
--               within 20 m whatever its senses say and remembers him 7 s out of its senses (11 s once hurt). Badly hurt
--               (half its health gone) it does not run straight at a hunter who can shoot it: it weaves from 30 m out.
--               He is above or below its reach (a rock, a bank): it holds him at bay (circle). No closer for 4 s near
--               him (a tree, a rock in the way: the stock run presses on in place): it goes round him and comes in from
--               another side (circle). Lost him near: it presses him (circle); far: it searches
--   bite        the Ceratosaurus' kill (the death camera). He died: feed. He lived through the bite (god mode, a mod's
--               bite damage): after one bite-pull-shake it lets go (release)
--   feed        over the hunter it killed: the Ceratosaurus' kill to its end, then it feeds on him, looking up now and
--               then (the stock AI would wander off with the death camera)
--   release     it lets go of him and rears over him with the display (or roars), then lunges again; every second time
--               it first circles him close, growling (circle)
--   circle      round a place, growling now and then, stopping to stare: where he hid (12-20 m out; every 7-11 s it
--               rushes at the spot with a snarl to flush him out; he runs or it perceives him: the charge; after
--               28-38 s it searches), under a hunter out of its reach (9 m out, roaring up at him; the charge again
--               every 6-9 s), round a hunter it could not get at (9-13 m, 3.5-6 s), or close round a hunter who lived
--               through its bite (7-9 m, 3-5 s, then the lunge). Circling where he hid, it may cross his trail leading
--               away: it searches along it at once
--   search      to where it lost him (running after a chase), sniffs there for his trail and follows it; no trail (or
--               it breaks off): spots in the way he was going, downwind of the place (his scent drifts there), then a
--               widening ring, sniffing and looking round at each. Finding him: the charge (close or hurt) or the
--               display; after 70 s (100 s hurt) it goes back to its beat
--
-- A hit is always answered: it charges the shooter at once wherever he is; each hit makes it 6 % faster (up to 18 %),
-- and once hurt it no longer displays (it charges what it notices) and searches longer. It never flees. Every state has
-- a time limit, the moving ones a watchdog and a check that they get closer. Its strides are the Ceratosaurus' speeds
-- x 0.55 (c.moveSpeed): walk 3.2 m/s, run 9.5 m/s at scale 1; its fast walk (tracking) 1.3 x the walk.
-- Its eyes: the game's sight test looks from 1.7 m above the feet, its own tests from its eyes (2.2 m).
-- Distances are game units: 128 = 1 m.

local B = require("brains.common")
local M = B.M
local H = B.H
local sqrt, cos, sin, atan, random, min, max, abs = math.sqrt, math.cos, math.sin, math.atan, math.random, math.min,
                                                   math.max, math.abs
local TAU = 2 * math.pi

local SPECIES = "concavenator"

-- its animations (concavenator.cat: the Ceratosaurus' slots 0-8, then its own)
local WALK, RUN, LOOK, CALL, ROAR, KILL, DISPLAY, SEARCH = 0, 1, 2, 3, 4, 7, 9, 10

local MOVE_FACTOR = 0.55       -- c.moveSpeed (tools/gltf/make_concavenator.py)
local FAST = 1.3               -- its fast walk: this much of its walk (speed and stride)
local EYE = 2.2 * M            -- its eyes above its feet (x scale) ...
local EYE_LIFT = EYE - 220     -- ... the game's sight test looks from 220 units

-- its beat
local POSTS = 5
local POST_NEAR, POST_FAR = 50 * M, 120 * M
local AT_POST = 6 * M          -- a post is reached this close (the stock walk picks a place of its own within 3.6 m)
local RIVAL_HEARS = 250 * M    -- its territorial call reaches the other Concavenators this far (the sound: 281 m)

-- its nose
local WHIFF = 1.6              -- the game's smell measure (it notices below 1): below this a whiff of him on the wind
local SNIFF_FOUND = 1.25       -- sniffing (head up), it has him with this measure
local SCENT_LOST = 2.4         -- a sniff weaker than this: the scent is gone
local TRAIL_STEP = 4 * M       -- his trail: a mark every 4 m of his way ...
local TRAIL_N = 100            -- ... the last 100 of them
local TRAIL_LIFE = 90          -- seconds his trail keeps (with cover scent x 0.4)
local TRAIL_PICK = 4 * M       -- patrolling, it picks up a trail this close (fresher than 0.6 x its life)

-- the attack
local CHARGE_NOW = 14 * M      -- noticed this close: no display, the charge
local SCENT_FAR = 35 * M       -- smelled (not seen) beyond this: it tracks him by scent
local SCENT_NEAR = 26 * M      -- tracking him, his scent this close: it has him
local LOSE_AFTER, LOSE_AFTER_HURT = 7, 11   -- seconds out of its senses before the charge has lost him
local LOSE_FAR = 135 * M       -- beyond this the charge has lost him
local HIDE_NEAR = 35 * M       -- lost him this close to where it last had him: it presses him there (circle)
local REACH = 300              -- he is out of its reach this far above or below it (x scale; the kill's 256 + a bit)
local BITE_TIME = 1.25         -- one bite of the kill animation (bite, pull, shake: a third of it)
local BODY = 320               -- the game lays the hunter's body this far (x scale) in front of a Ceratosaurus type
local HURT_STEP, HURT_MAX = 0.06, 1.18
local CAREFUL = 0.5            -- below this share of its health it weaves on its charge

local CALLS = {"concavenator_call_a.wav", "concavenator_call_b.wav", "concavenator_call_c.wav"}
-- (sound.playAt keeps the first radius it was given for a file: one per file)
local RANGE = {["concavenator_bark.wav"] = 14000, ["concavenator_attack.wav"] = 14000,
               ["concavenator_threat.wav"] = 12000, ["concavenator_call_a.wav"] = 36000,
               ["concavenator_call_b.wav"] = 36000, ["concavenator_call_c.wav"] = 36000}

local RUN_AT = {arrive = 0}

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

local function cry(c, file, volume)
  sound.playAt(file, c.x, c.y + EYE * c.scale, c.z, volume or 1.0, RANGE[file] or 14000)
end

local function bark(c, d)
  if B.now - d.barkAt > 4 then
    d.barkAt = B.now
    cry(c, "concavenator_bark.wav")
  end
end

local function snarl(c, d)
  if B.now - d.snarlAt > 4 then
    d.snarlAt = B.now
    cry(c, "concavenator_attack.wav")
  end
end

-- its pace: c.moveSpeed and c.animSpeed (the strides match), k x its own
local function pace(c, d, k)
  if d.paceK ~= k then
    d.paceK = k
    c.moveSpeed, c.animSpeed = MOVE_FACTOR * k, k
  end
end

-- the stock AI holds its kill slot for ever: out of it before the stock AI walks it
local function unstick(c)
  if c.anim == KILL then c.anim = WALK end
end

-- ... and the charge from a stand, a display or the kill: the run at once
local function toCharge(c)
  local a = c.anim
  if a ~= WALK and a ~= RUN then c.anim = RUN end
end

-- One frame of a standing animation (B.play's way: the game's blend and clock), its own sound only with the chance given
-- (nil: always). True when it has just played to its end; with c.animSpeed ~= 1 the game may wrap the clock after the
-- brain ran, where ai.animate does not see it: that wrap counts too.
local function play(c, d, anim, chance)
  local was = c.anim
  local wrapped = was == anim and d.playA == anim and c.animTime < d.playT and B.now - d.playAt < 0.25
  ai.begin(c)
  local looped = ai.animate(c) or wrapped
  ai.phaseChanging(c, anim, false, chance)
  ai.thinkSpeed(c, 0)
  d.playA, d.playT, d.playAt = c.anim, c.animTime, B.now
  return looped and was == anim
end

-- A routine: steps {anim, from, to, sound chance} played in turn (from / to: seconds into the animation; to nil: its
-- end). routine() starts one, runRoutine() plays a frame of it: true when it is done.
local function routine(d, steps)
  d.rt, d.ri, d.rStart = steps, 1, nil
end

local function runRoutine(c, d)
  local s = d.rt and d.rt[d.ri]
  if not s then return true end
  if not d.rStart then                                  -- the step's first frame: its length in seconds
    d.rStart = B.now
    play(c, d, s[1], s[4])
    if s[2] > 0 and c.anim == s[1] then c.animTime = s[2] end
    d.rDur = ((s[3] or c.animLength) - s[2]) / max(0.2, c.animSpeed) - 0.02
    return false
  end
  play(c, d, s[1], s[4])
  if B.now - d.rStart >= d.rDur then
    d.ri, d.rStart = d.ri + 1, nil
    return d.rt[d.ri] == nil
  end
  return false
end

local QUIET = 0.001                                     -- (a sound chance: as good as never)
local SNIFF_GROUND = {SEARCH, 0, 1.9, QUIET}            -- nose down, sniffing from side to side
local SNIFF_AIR = {SEARCH, 1.8, nil, QUIET}             -- head up, sniffing to the left and the right
local SNIFF_FULL = {SEARCH, 0, nil, 0.4}                -- both, now and then with a bark and a growl
local LOOK_ROUND = {LOOK, 0, 3.6, 0.3}                  -- head up, looks left, right
local LOOK_SHORT = {LOOK, 0, 2.0, QUIET}
local ROAR_UP = {ROAR, 0, 2.9}                          -- the roar's wide-open part
local EAT = {KILL, 0, nil, 0.5}                         -- bite, pull, shake (the kill animation)
local CALL_FULL = {CALL, 0, nil, QUIET}                 -- calls twice (the brain plays the calls)
local CALL_ONCE = {CALL, 0, 2.6, QUIET}

-- a progress watchdog for the walks to a point: no 3 m closer in `secs`: true (the module's watchdog only sees a
-- creature that stands; one that circles at a lake shore or a ridge keeps moving)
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

-- one frame toward (x, z) the way that works where it is (B.goTo: land, shallows, swimming); the stock walk would calm
-- an aware creature: it stays aware
local function go(c, d, x, z, run)
  B.goTo(c, d, x, z, run, 0)
  if d.mode == "aware" and c.afraid < 3 then c.afraid = 8 end
end

-- a point upwind of it (where scent comes from); no wind: ahead of it
local function upwind(c)
  local wx, wz, ws = B.wind()
  if ws > 1 then return c.x - wx * 20 * M, c.z - wz * 20 * M end
  local a = math.rad(c.yaw - 90)
  return c.x + cos(a) * 20 * M, c.z + sin(a) * 20 * M
end

local function know(d)
  d.knownAt, d.lastX, d.lastZ, d.sensed = B.now, H.x, H.z, true
end

-- the way he was going when it last had him (d.hvx / d.hvz), from where it had him
local function noteHeading(d)
  local px, pz = d.hpx, d.hpz
  if not px then
    d.hpx, d.hpz = d.lastX, d.lastZ
    return
  end
  local dx, dz = d.lastX - px, d.lastZ - pz
  local l2 = dx * dx + dz * dz
  if l2 > (3 * M) ^ 2 then
    local l = sqrt(l2)
    d.hvx, d.hvz, d.hpx, d.hpz = dx / l, dz / l, d.lastX, d.lastZ
  end
end

-- ---- its senses ----

-- One test of an aware state's tick: the game's sight and smell measures from its eyes (B.senses: distance, where it
-- looks, the wind, his stance, camouflage, cover scent, the cover between them), with these limits (the game notices
-- below 1); a sight measure under keepSight above 1 counts when the line from its eyes to him is clear. His running
-- steps within def.hearSteps, a hunter within def.touch. d.sees: it sees him; d.smell: the smell measure.
local function sense(c, d, keepSmell, keepSight)
  d.sees, d.smell = false, 99
  if not H.visible then
    d.sensed = false
    return false
  end
  local def = d.def
  local ok = d.hd < def.touch
  if not ok then
    local sees, smells, sight, smell = B.senses(c, d)
    d.smell = smell
    ok = sees or smells or smell < (keepSmell or 1)
    if not ok and keepSight and keepSight > 1 and sight < keepSight then
      local hit = world.trace(c.x, c.y + EYE * d.scale, c.z, H.x, H.y + 1.2 * M, H.z)
      sees = hit ~= "terrain" and hit ~= "object"
      ok = sees
    end
    d.sees = sees
    if not ok and H.running then ok = c:hears(def.hearSteps) end
  end
  if ok then
    know(d)
    noteHeading(d)
  else
    d.sensed = false
  end
  return ok
end

-- ---- his trail: where he walked, a mark every TRAIL_STEP (none in water; a jump starts a new piece) ----

local Trail = {head = 0, seg = 0, gap = true}
local TX, TZ, TT, TS = {}, {}, {}, {}         -- ring buffers: mark k is at slot (k - 1) % TRAIL_N + 1

on("frame", function()
  if not H.visible then
    Trail.gap = true
    return
  end
  local x, z = H.x, H.z
  local lx, lz = Trail.lx, Trail.lz
  if lx then
    local dd = (x - lx) ^ 2 + (z - lz) ^ 2
    if dd < TRAIL_STEP * TRAIL_STEP then return end
    if dd > (4 * TRAIL_STEP) ^ 2 then Trail.gap = true end   -- a jump (relocated, moved by a script): no scent between
  end
  Trail.lx, Trail.lz = x, z
  if depthAt(x, z) > 40 then                          -- wading, swimming: the water takes it
    Trail.gap = true
    return
  end
  if Trail.gap then Trail.seg, Trail.gap = Trail.seg + 1, false end
  local k = Trail.head + 1
  local i = (k - 1) % TRAIL_N + 1
  TX[i], TZ[i], TT[i], TS[i] = x, z, B.now, Trail.seg
  Trail.head = k
end)

local function mark(k)
  local i = (k - 1) % TRAIL_N + 1
  return TX[i], TZ[i], TT[i], TS[i]
end

local function oldest() return max(1, Trail.head - TRAIL_N + 1) end

local function trailLife()
  return (H.alive and player.scent()) and TRAIL_LIFE * 0.4 or TRAIL_LIFE
end

-- the first mark of his trail laid after `since`, within `radius` of (x, z), that still smells and leads on (the next
-- mark is on the same piece: a lone mark before a jump is no trail) - its number, or nil
local function findTrail(x, z, since, radius)
  local now, life, r2 = B.now, trailLife(), radius * radius
  for k = oldest(), Trail.head - 1 do
    local tx, tz, tt, ts = mark(k)
    if tt >= since and now - tt < life and (tx - x) ^ 2 + (tz - z) ^ 2 < r2 and select(4, mark(k + 1)) == ts then
      return k
    end
  end
end

-- patrolling: a fresh mark of his trail where it walks (the fresher, the likelier it notices it)
local function crossTrail(c)
  local now = B.now
  local fresh = trailLife() * 0.6
  local r2 = TRAIL_PICK * TRAIL_PICK
  local x, z = c.x, c.z
  for k = Trail.head, oldest(), -1 do
    local tx, tz, tt = mark(k)
    local age = now - tt
    if age > fresh then return nil end
    if (tx - x) ^ 2 + (tz - z) ^ 2 < r2 then
      if random() < 1 - age / fresh then return k end
      return nil
    end
  end
end

-- one frame along his trail (d.tk: the mark it heads for): "lost" where it breaks off (too old here, a jump, water),
-- "end" at its newest mark, else nil
local function followTrail(c, d)
  local k = d.tk
  if k < oldest() then return "lost" end
  local x, z, t, s = mark(k)
  local now = B.now
  local age = now - t
  if age > trailLife() then return "lost" end
  if c:distanceTo(x, z) < 4 * M then
    if k >= Trail.head then return "end" end
    local _, _, _, ns = mark(k + 1)
    if ns ~= s then return "lost" end
    d.tk, d.marks = k + 1, d.marks + 1
    d.bestLeft = nil
    return nil
  end
  -- it walks the line: toward the mark after it (on the same piece), faster while the trail is fresh
  local tx, tz = x, z
  if k < Trail.head then
    local nx, nz, _, ns = mark(k + 1)
    if ns == s then tx, tz = nx, nz end
  end
  pace(c, d, age < 40 and FAST or 1)
  go(c, d, tx, tz, false)
  return nil
end

-- ---- its beat ----

local function postAt(c, d, a)
  for _ = 1, 8 do
    local b, r = a + B.rnd(-0.4, 0.4), B.rnd(POST_NEAR, POST_FAR)
    local x, z = d.homeX + cos(b) * r, d.homeZ + sin(b) * r
    if ai.goodPlace(x, z, c.type) then return {x = x, z = z, a = b, calls = random() < 0.5} end
  end
end

local function makeBeat(c, d)
  local posts, a0 = {}, random() * TAU
  for k = 0, POSTS - 1 do
    local p = postAt(c, d, a0 + k * TAU / POSTS)
    if p then posts[#posts + 1] = p end
  end
  d.posts, d.post = posts, 1
end

local function nearestPost(c, d)
  local best, bk = 1e18, 1
  for k, p in ipairs(d.posts) do
    local dd = (p.x - c.x) ^ 2 + (p.z - c.z) ^ 2
    if dd < best then best, bk = dd, k end
  end
  return bk
end

-- a post it cannot get to: another place in that part of its beat (or none), and on to the next one
local function movePost(c, d, why)
  local p = d.posts[d.post]
  if p then
    local q = postAt(c, d, p.a)
    if q then d.posts[d.post] = q else table.remove(d.posts, d.post) end
    B.log(c, d, "post %d moved (%s)", d.post, why)
  end
  if #d.posts > 0 then d.post = d.post % #d.posts + 1 end
  d.bestLeft = nil
end

-- ---- the states ----

local states = {}
local onNotice   -- (below)

-- it has him (noticed, found, seen): the display, or the charge at once (close, he runs, it is hurt)
local function attack(c, d, why, now)
  if now or d.hits > 0 or d.hd < CHARGE_NOW or (H.running and d.hd < 40 * M) then
    return B.set(c, d, "charge", why)
  end
  B.set(c, d, "display", why)
end

-- calm, on its beat: its nose (a whiff on the wind every 1.2-1.8 s, his trail where it walks)
local function calmTick(c, d)
  local now = B.now
  if c.tame or not H.visible or d.hushUntil > now or now < d.noseAt then return end
  d.noseAt = now + B.rnd(1.2, 1.8)
  if now > d.whiffCool and d.hd < 185 * M then
    local _, _, _, smell = B.senses(c, d)
    if smell < 1 then
      know(d)
      d.cause = "smell"
      return onNotice(c, d, "smell")
    end
    if smell < WHIFF then
      d.wkind, d.scent = "wind", smell
      return B.set(c, d, "whiff", string.format("a whiff of him (%.2f)", smell))
    end
  end
  local k = crossTrail(c)
  if k then
    d.wkind, d.tk = "trail", k
    B.set(c, d, "whiff", string.format("his trail, %.0f s old", now - select(3, mark(k))))
  end
end

states.patrol = {
  sense = 0.4, limit = 300, next = "patrol", stuck = 25,
  onStuck = function(c, d) movePost(c, d, "stuck") end,
  enter = function(c, d)
    unstick(c)
    pace(c, d, 1)
    if d.prev ~= "mark" and #d.posts > 0 then                -- back on its beat: the nearest post (or the next one)
      d.post = nearestPost(c, d)
      local p = d.posts[d.post]
      if c:distanceTo(p.x, p.z) < AT_POST * 1.5 then d.post = d.post % #d.posts + 1 end
    end
    d.bestLeft = nil
    local p = d.posts[d.post]
    if p then c.targetX, c.targetZ = p.x, p.z end
  end,
  -- the Ceratosaurus' own walk and idles toward its post (no beat where it lives: its own wandering); the post is
  -- set and checked on the sense ticks (every 0.4 s: 1.5 m of its walk, short of the 3.6 m where the stock walk would
  -- pick a place of its own)
  run = function(c, d) B.stockCalm(c, d) end,
  tick = function(c, d)
    local p = d.posts[d.post]
    if p then
      local left = c:distanceTo(p.x, p.z)
      if left < AT_POST then return B.set(c, d, "mark", "at its post") end
      if noProgress(d, left, 30) then
        movePost(c, d, "no closer")
        p = d.posts[d.post]
      end
      if p then c.targetX, c.targetZ = p.x, p.z end
    end
    calmTick(c, d)
  end,
}

states.mark = {
  sense = 0.4, limit = 16, next = "patrol",
  enter = function(c, d)
    local p = d.posts[d.post]
    d.calling, d.called = false, 0
    if p and p.calls and B.now > d.callAt then
      d.calling, d.callAt = true, B.now + B.rnd(90, 210)
      routine(d, {SNIFF_GROUND, CALL_FULL})
    else
      routine(d, {SNIFF_GROUND, random() < 0.5 and LOOK_ROUND or SNIFF_AIR})
    end
    if #d.posts > 0 then d.post = d.post % #d.posts + 1 end
  end,
  run = function(c, d)
    d.holding = true
    if d.calling and c.anim == CALL then              -- calls as the jaws open (twice in the animation)
      local t = c.animTime
      if (d.called == 0 and t > 1.1) or (d.called == 1 and t > 3.2) then
        d.called = d.called + 1
        cry(c, CALLS[random(#CALLS)])
        if d.called == 1 then
          B.log(c, d, "a territorial call")
          B.alarm(SPECIES, c.x, c.z, RIVAL_HEARS, {kind = "rival", x = c.x, z = c.z, from = c})
        end
      end
    end
    if runRoutine(c, d) then B.set(c, d, "patrol", "marked it") end
  end,
  tick = calmTick,
}

states.whiff = {
  sense = 0.3, limit = 6, next = "patrol",
  enter = function(c, d)
    pace(c, d, 1)
    if d.wkind == "trail" then                          -- nose down, facing along his way
      local x, z = mark(d.tk)
      if d.tk < Trail.head then x, z = mark(d.tk + 1) end
      d.fx, d.fz = x, z
      routine(d, {SNIFF_GROUND})
    else                                                -- head up into the wind
      d.fx, d.fz = upwind(c)
      routine(d, {SNIFF_AIR})
    end
  end,
  run = function(c, d)
    d.holding = true
    c:turnToward(d.fx, d.fz, 70)
    if not runRoutine(c, d) then return end
    if d.wkind == "trail" then
      d.tkind = "trail"
      return B.set(c, d, "track", "follows his trail")
    end
    local _, _, _, smell = B.senses(c, d)
    if not H.visible then smell = 99 end
    if smell < SNIFF_FOUND then
      know(d)
      d.cause = "smell"
      return onNotice(c, d, "smell")
    end
    if smell < WHIFF * 1.15 then
      d.tkind, d.scent = "wind", smell
      return B.set(c, d, "track", string.format("follows the scent (%.2f)", smell))
    end
    d.whiffCool = B.now + B.rnd(30, 50)
    B.set(c, d, "patrol", "nothing on the wind")
  end,
}

-- the next leg of following his scent on the wind: toward where it comes from (as well as its nose can tell: the error
-- shrinks as the scent gets stronger; a little into the wind), or across the wind when the last sniff was weaker
-- (casting, side to side)
local function planLeg(c, d, cast)
  d.legAt, d.bestLeft = B.now, nil
  local hx, hz = H.x, H.z                               -- (the scent comes from him: its plume points back to him)
  if d.tsure then hx, hz = d.lastX, d.lastZ end
  local a = atan(hz - c.z, hx - c.x)
  local wx, wz, ws = B.wind()
  local len
  if cast then
    d.castSide = -(d.castSide or (random() < 0.5 and 1 or -1))
    local up = ws > 1 and atan(-wz, -wx) or a
    a = up + d.castSide * B.rnd(1.2, 1.6)
    len = B.rnd(10, 15) * M
  else
    if ws > 1 then a = a + max(-0.35, min(0.35, wrapPi(atan(-wz, -wx) - a))) * 0.5 end
    local err = d.tsure and 0.12 or min(0.6, 0.15 + 0.4 * max(0, (d.scent or WHIFF) - 1))
    a = a + B.rnd(-err, err)
    len = max(8 * M, min(d.tsure and 30 * M or 24 * M, distXZ(c.x, c.z, hx, hz) * 0.55))
  end
  for k = 0, 4 do                                       -- a dry end, turned up to 70 degrees to find one
    local b = a + (k % 2 == 0 and 1 or -1) * math.ceil(k / 2) * 0.6
    local x, z = c.x + cos(b) * len, c.z + sin(b) * len
    if depthAt(x, z) < 20 then
      d.tx, d.tz = x, z
      return
    end
  end
  d.tx, d.tz = c.x + cos(a) * len, c.z + sin(a) * len
end

-- it lost his scent or trail: a sure track goes on as a search, an unsure one back to its beat
local function trackLost(c, d, why)
  if d.tsure then return B.set(c, d, "search", why) end
  d.whiffCool = B.now + B.rnd(30, 50)
  B.set(c, d, "patrol", why)
end

-- after a sniff on the wind: stronger -> on toward it; weaker -> across the wind; three weak ones: lost
local function afterSniff(c, d)
  local _, _, _, smell = B.senses(c, d)
  if not H.visible then smell = 99 end
  if smell < SNIFF_FOUND then
    know(d)
    if d.hd < SCENT_NEAR then return attack(c, d, "found him by scent") end
    d.tsure, d.tkind, d.weak = true, "scent", 0
  end
  if smell < (d.scent or 99) - 0.04 or smell < SNIFF_FOUND then
    d.weak, d.scent = 0, smell
    return planLeg(c, d, false)
  end
  d.weak = d.weak + 1
  if smell > SCENT_LOST or d.weak >= 3 then return trackLost(c, d, "lost the scent") end
  planLeg(c, d, true)
end

states.track = {
  mode = "aware", sense = 0.3, limit = 120, stuck = 10,
  next = function(c, d) return d.tsure and "search" or "patrol" end,
  onStuck = function(c, d)
    if not d.goStock then
      d.goStock = true
    elseif d.tkind == "trail" then
      trackLost(c, d, "no way along his trail")
    else
      planLeg(c, d, true)
    end
  end,
  enter = function(c, d)
    unstick(c)
    d.tsure = d.tkind == "scent" or (d.tkind == "trail" and B.knows(d, 20))
    d.sniffing, d.weak, d.marks, d.bestLeft = false, 0, 0, nil
    if d.tkind ~= "trail" then planLeg(c, d, false) end
  end,
  run = function(c, d)
    if d.sniffing then
      d.holding = true
      c:turnToward(d.fx, d.fz, 60)
      if not runRoutine(c, d) then return end
      d.sniffing, d.holding = false, false
      if d.tkind ~= "trail" then return afterSniff(c, d) end
      return
    end
    if d.tkind == "trail" then
      local r = followTrail(c, d)
      if r == "lost" or r == "end" then
        if d.tsure or r == "end" then
          d.lastX, d.lastZ = c.x, c.z                    -- (the search starts where the trail gave out)
          d.tsure = true
          return B.set(c, d, "search", r == "end" and "at the end of his trail" or "his trail breaks off")
        end
        return trackLost(c, d, "lost his trail")
      end
      if d.marks >= 6 then                              -- now and then nose to the ground
        d.marks, d.sniffing = 0, true
        d.fx, d.fz = mark(d.tk)
        routine(d, {SNIFF_GROUND})
      end
      return
    end
    local left = c:distanceTo(d.tx, d.tz)
    if left < 3 * M or B.now - d.legAt > 10 or noProgress(d, left, 5) then
      pace(c, d, 1)
      d.sniffing = true
      if d.tsure then d.fx, d.fz = d.lastX, d.lastZ else d.fx, d.fz = upwind(c) end
      routine(d, {SNIFF_AIR})
      return
    end
    pace(c, d, d.tsure and FAST or 1)
    go(c, d, d.tx, d.tz, false)
  end,
  exit = function(c, d) pace(c, d, 1) end,
  tick = function(c, d)
    if sense(c, d, 1, 1) then
      if d.sees then return attack(c, d, "sees him") end
      if d.hd < SCENT_NEAR then return attack(c, d, "his scent close by") end
      if not d.tsure then
        d.tsure = true
        if d.tkind == "wind" then d.tkind = "scent" end
        B.log(c, d, "sure of him now (%.0f m)", d.hd / M)
      end
    end
    if d.tsure and d.tkind ~= "trail" and not B.knows(d, 15) then B.set(c, d, "search", "lost his scent") end
  end,
}

-- ---- investigating ----

local function investigate(c, d, kind, x, z, run, why, arrive, body)
  d.ikind, d.ix, d.iz, d.irun, d.iarrive, d.ibody, d.iAt = kind, x, z, run, arrive or 5 * M, body, B.now
  B.set(c, d, "investigate", why)
end

local bodyRadius = {}
local function reachOf(b)
  local r = bodyRadius[b.species]
  if not r then
    local ok, info = pcall(content.species, b.species)
    r = ok and type(info) == "table" and info.radius or 200
    bodyRadius[b.species] = r
  end
  return 3 * M + min(4 * M, 0.5 * r * b.scale)
end

local function arrived(c, d)
  d.arrived = true
  local k = d.ikind
  local b = d.ibody
  if k == "kill" and b and b.valid and not b.alive and b.species ~= SPECIES then
    return B.set(c, d, "scavenge", "a body")
  end
  local a = atan(d.iz - c.z, d.ix - c.x)
  d.fx, d.fz = c.x + cos(a) * 20 * M, c.z + sin(a) * 20 * M
  if k == "call" then
    routine(d, {SNIFF_AIR, CALL_ONCE})
    d.calling, d.called = true, 0
  else
    routine(d, {SNIFF_GROUND, LOOK_ROUND})
  end
end

states.investigate = {
  sense = 0.3, limit = 90, next = "patrol", stuck = 10,
  onStuck = function(c, d)
    if d.goStock then return B.set(c, d, "patrol", "no way there") end
    d.goStock = true
  end,
  enter = function(c, d)
    unstick(c)
    pace(c, d, 1)
    d.arrived, d.bestLeft, d.calling = false, nil, false
    d.giveUpAt = B.now + distXZ(c.x, c.z, d.ix, d.iz) / ((d.irun and 6 or 2.5) * M) + 15
  end,
  run = function(c, d)
    if d.arrived then
      d.holding = true
      c:turnToward(d.fx, d.fz, 50)
      if d.calling and c.anim == CALL and d.called == 0 and c.animTime > 1.1 then
        d.called = 1
        cry(c, CALLS[random(#CALLS)])
      end
      if not runRoutine(c, d) then return end
      if d.ikind == "shot" then                         -- where he shot from: his trail
        local k = findTrail(c.x, c.z, d.iAt - 8, 14 * M)
        if k then
          d.tkind, d.tk = "trail", k
          return B.set(c, d, "track", "picks up his trail")
        end
      end
      return B.set(c, d, "patrol", "nothing there")
    end
    local b = d.ibody
    if b and b.valid then d.ix, d.iz = b.x, b.z end
    local left = c:distanceTo(d.ix, d.iz)
    if left < (b and b.valid and reachOf(b) + 3 * M or d.iarrive) then return arrived(c, d) end
    if B.now > d.giveUpAt then return B.set(c, d, "patrol", "gave up the way") end
    if noProgress(d, left, 12) then
      if d.goStock then return arrived(c, d) end
      d.goStock = true
    end
    go(c, d, d.ix, d.iz, d.irun and left > 12 * M)
  end,
  tick = function(c, d)
    if not d.irun then calmTick(c, d) end                -- walking (to a call) its nose works as on its beat
  end,
}

states.scavenge = {
  sense = 0.4, limit = 100, next = "patrol", stuck = 12,
  onStuck = function(c, d) d.atBody = true end,
  enter = function(c, d)
    pace(c, d, 1)
    d.feedUntil, d.eats, d.atBody, d.bestLeft = B.now + B.rnd(40, 80), 0, false, nil
  end,
  run = function(c, d)
    local b = d.ibody
    if not (b and b.valid and not b.alive) then return B.set(c, d, "patrol", "the body is gone") end
    if not d.atBody then
      local left = c:distanceTo(b.x, b.z)
      if left < reachOf(b) or noProgress(d, left, 6) then
        d.atBody = true
        routine(d, {EAT})
      else
        go(c, d, b.x, b.z, false)
      end
      return
    end
    d.holding = true
    c:turnToward(b.x, b.z, 40)
    if not runRoutine(c, d) then return end
    if B.now > d.feedUntil then return B.set(c, d, "patrol", "had enough") end
    d.eats = d.eats + 1
    routine(d, {d.eats % 3 == 0 and LOOK_SHORT or EAT})  -- looks up now and then
  end,
}

states.answer = {
  sense = 0.3, limit = 9,
  next = function(c, d) return d.akind == "call" and "investigate" or "patrol" end,
  enter = function(c, d)
    pace(c, d, 1)
    unstick(c)
    d.called = 0
    if d.akind == "rival" then                          -- a rival's call: it calls back itself
      d.answerAt = B.now + B.rnd(1.5, 3)
    else                                                -- the hunter's call: the game picks who answers, 2-4 s later
      local who, wait = hunt.get("callAnswer"), hunt.get("callAnswerTimer")
      d.answerAt = (who == c.index and wait and wait > 0) and B.now + max(0, wait - 0.3) or nil
    end
    d.aAnim = LOOK
  end,
  run = function(c, d)
    d.holding = true
    c:turnToward(d.ix, d.iz, 70)
    if d.answerAt and B.now >= d.answerAt then d.answerAt, d.aAnim = nil, CALL end
    local looped = play(c, d, d.aAnim, QUIET)
    if d.aAnim == CALL and d.akind == "rival" and d.called == 0 and c.animTime > 1.1 then
      d.called = 1
      cry(c, CALLS[random(#CALLS)])
    end
    local called = d.aAnim == CALL and (looped or c.animTime > 2.6)
    if called or (not d.answerAt and d.aAnim == LOOK and B.since(d) > 1.5) then
      if d.akind == "call" then return investigate(c, d, "call", d.ix, d.iz, false, "comes to the call", 6 * M) end
      B.set(c, d, "patrol", "answered")
    end
  end,
}

-- ---- the attack ----

states.display = {
  mode = "aware", track = true, sense = 0.25, limit = 8, next = "charge",
  enter = function(c, d)
    unstick(c)
    pace(c, d, 1)
    d.rounds = d.hd > 50 * M and 2 or 1
    d.dstep, d.dAt = "turn", B.now
    bark(c, d)
  end,
  run = function(c, d)
    d.holding = true
    local step = d.dstep
    if step == "turn" then                              -- round to him (stepping)
      local left = c:turnToward(d.lastX, d.lastZ, 200)
      play(c, d, WALK)
      if left < 15 or B.now - d.dAt > 1.2 then d.dstep = "rear" end
    elseif step == "rear" then                          -- rears up, the back arched under the hump, and roars
      c:turnToward(d.lastX, d.lastZ, 120)
      if play(c, d, DISPLAY) then
        d.rounds = d.rounds - 1
        if d.rounds <= 0 then return B.set(c, d, "charge", "displayed") end
        d.dstep, d.dAt = "stare", B.now
      end
    else                                                -- a stare between two displays
      c:turnToward(d.lastX, d.lastZ, 90)
      play(c, d, LOOK, QUIET)
      if B.now - d.dAt > 1.2 then d.dstep = "rear" end
    end
  end,
  tick = function(c, d)
    if d.sensed then noteHeading(d) end
    if d.hd < 10 * M then return B.set(c, d, "charge", "he came close") end
    if H.running and d.sensed and d.hd < 50 * M then return B.set(c, d, "charge", "he runs") end
    if not B.knows(d, 3) then B.set(c, d, "search", "lost him") end
  end,
}

local function circle(c, d, kind, why)
  d.ckind = kind
  B.set(c, d, "circle", why)
end

-- the charge lost him: near where it last had him it presses him there, else it searches
local function lost(c, d, why)
  if distXZ(c.x, c.z, d.lastX, d.lastZ) < HIDE_NEAR and B.knows(d, 12) then return circle(c, d, "hidden", why) end
  B.set(c, d, "search", why)
end

states.charge = {
  mode = "hunt", track = true, sense = 0.25, limit = 90, stuck = 10,
  next = function(c, d) return B.knows(d, 3) and "charge" or "search" end,
  onStuck = function(c, d)
    if d.hd > 15 * M then lost(c, d, "cannot get through") end   -- (close by, the lunge settles it)
  end,
  enter = function(c, d)
    toCharge(c)
    pace(c, d, d.k)
    local p = d.prev
    if p ~= "display" and p ~= "release" and p ~= "charge" and p ~= "circle" and p ~= "bite" then bark(c, d) end
    d.best, d.bestAt, d.snarled, d.highSince, d.weaving, d.weaveAt = d.hd, B.now, false, nil, false, nil
    d.closerAt, d.closerD = B.now, d.hd
  end,
  run = function(c, d)
    if d.weaving then                                   -- hurt, it weaves on its way at him
      c:runTo(d.wx, d.wz, RUN_AT)
      return
    end
    B.hunt(c, d)
    if B.killing(c, d) then B.set(c, d, "bite", "caught him") end
  end,
  exit = function(c, d) d.weaving = false end,
  tick = function(c, d)
    local now = B.now
    if d.sensed then noteHeading(d) end
    if d.hd < d.best - 3 * M then d.best, d.bestAt = d.hd, now end
    if d.hd < d.closerD - 1.5 * M or d.hd > d.closerD + 4 * M then d.closerAt, d.closerD = now, d.hd end
    if not d.snarled and d.hd < 16 * M and d.sensed then
      d.snarled = true
      snarl(c, d)
    end
    -- badly hurt: from 30 to 100 m it does not run straight at a hunter it sees (who can shoot it)
    if d.careful and d.sensed and d.hd > 30 * M and d.hd < 100 * M then
      if not d.weaveAt or now > d.weaveAt then
        d.weaveSide = -(d.weaveSide or 1)
        d.weaveAt = now + B.rnd(1.1, 1.7)
        local a = atan(H.z - c.z, H.x - c.x) + d.weaveSide * B.rnd(0.45, 0.7)
        d.wx, d.wz = c.x + cos(a) * 25 * M, c.z + sin(a) * 25 * M
      end
      d.weaving = true
    elseif d.weaving then
      d.weaving = false
      toCharge(c)
    end
    -- close by and no closer for 4 s (a tree, a rock in its way: the stock run presses on in place): it goes round
    -- him and comes in from another side
    if d.hd < 16 * M and now - d.closerAt > 4 and not d.weaving and not B.killing(c, d) then
      return circle(c, d, "round", "blocked")
    end
    -- close by, out of its reach (a rock, a bank): it holds him at bay
    if d.sensed and d.hd < 14 * M and abs(H.y - c.y) > REACH * d.scale then
      d.highSince = d.highSince or now
      if now - d.highSince > 2 then return circle(c, d, "bay", "he is out of its reach") end
    else
      d.highSince = nil
    end
    if not B.knows(d, d.hits > 0 and LOSE_AFTER_HURT or LOSE_AFTER) and d.hd > d.def.keepNear then
      return lost(c, d, "lost him")
    end
    if d.hd > LOSE_FAR then return B.set(c, d, "search", "he is too far") end
    if now - d.bestAt > 15 and d.hd > 10 * M then
      if d.sensed and d.hd < 25 * M then return circle(c, d, "bay", "cannot get at him") end
      B.set(c, d, "search", "cannot get closer")
    end
  end,
}

-- he lived through the bite: it lets go (release), or chases him when he is already running off
local function afterBite(c, d)
  if not H.alive then return "feed" end
  if H.running and B.dist(c) > 6 * M then return "charge" end
  return "release"
end

states.bite = {
  mode = "hunt", keepDead = true, limit = 3, next = afterBite,
  enter = function(c, d)
    pace(c, d, 1)
    d.bites = d.bites + 1
    local a = math.rad(c.yaw - 90)                      -- where the game lays his body: BODY ahead of it
    d.bodyX, d.bodyZ = c.x + cos(a) * BODY * c.scale, c.z + sin(a) * BODY * c.scale
  end,
  run = function(c, d)
    c:stockAI()                                         -- the Ceratosaurus' kill: bent over him, bite, pull, shake
    if not H.alive then return B.set(c, d, "feed", "killed him") end
    if B.since(d) > BITE_TIME then B.set(c, d, afterBite(c, d), "he is still alive") end
  end,
}

-- over the hunter it killed: the Ceratosaurus' kill to its end (the death camera on it), then it feeds there, looking
-- up now and then (the stock AI would wander off with the camera)
states.feed = {
  mode = "hunt", keepDead = true, limit = 600, next = "patrol",
  enter = function(c, d)
    pace(c, d, 1)
    d.fed, d.eats = false, 0
  end,
  run = function(c, d)
    if H.alive then                                     -- (a new life: a respawn mod)
      if B.since(d) > 2 then B.set(c, d, "charge", "he is alive") end
      return c:stockAI()
    end
    if not d.fed then
      c:stockAI()
      if c.anim == KILL and B.since(d) < 3.6 then return end
      d.fed = true
      routine(d, {EAT})
    end
    d.holding = true
    c:turnToward(d.bodyX, d.bodyZ, 40)
    if runRoutine(c, d) then
      d.eats = d.eats + 1
      routine(d, {d.eats % 3 == 0 and LOOK_ROUND or EAT})
    end
  end,
}

states.release = {
  mode = "aware", track = true, sense = 0.25, limit = 4.5,
  next = function(c, d) return d.bites % 2 == 0 and "circle" or "charge" end,
  enter = function(c, d)
    d.ckind = "sizeup"
    d.relAnim = d.bites % 2 == 1 and DISPLAY or ROAR    -- rears over him, or roars at him
  end,
  run = function(c, d)
    d.holding = true
    c:turnToward(H.x, H.z, 90)
    local done = play(c, d, d.relAnim)
    if done or (d.relAnim == ROAR and c.anim == ROAR and c.animTime > 2.9) then
      if d.bites % 2 == 0 then return circle(c, d, "sizeup", "sizes him up") end
      B.set(c, d, "charge", "at him again")
    end
  end,
  tick = function(c, d)
    if H.running and d.hd > 5 * M then B.set(c, d, "charge", "he runs") end
  end,
}

-- the next point of its circle round (d.cx, d.cz), on dry, walkable ground (else it turns back)
local function nextPoint(c, d)
  d.bestLeft = nil
  local a = atan(c.z - d.cz, c.x - d.cx)
  for k = 0, 3 do
    local b = a + d.cdir * (0.55 + 0.15 * k)
    local x, z = d.cx + cos(b) * d.cr, d.cz + sin(b) * d.cr
    if depthAt(x, z) < 20 and world.slope(x, z) < 0.6 then
      d.px, d.pz = x, z
      return
    end
  end
  d.cdir = -d.cdir
  local b = a + d.cdir * 0.55
  d.px, d.pz = d.cx + cos(b) * d.cr, d.cz + sin(b) * d.cr
end

states.circle = {
  mode = "aware", track = true, sense = 0.25, limit = 40, stuck = 8,
  next = function(c, d) return d.ckind == "hidden" and "search" or "charge" end,
  onStuck = function(c, d)
    d.cdir = -d.cdir
    nextPoint(c, d)
  end,
  enter = function(c, d)
    unstick(c)
    pace(c, d, 1)
    local kind = d.ckind
    if kind == "hidden" then d.cx, d.cz = d.lastX, d.lastZ else d.cx, d.cz = H.x, H.z end
    local r = distXZ(c.x, c.z, d.cx, d.cz)
    d.cr = (kind == "hidden" and max(12 * M, min(20 * M, r))) or (kind == "bay" and 9 * M)
           or (kind == "round" and max(9 * M, min(13 * M, r + 2 * M))) or B.rnd(7, 9) * M
    d.cdir = random() < 0.5 and 1 or -1
    d.cUntil = B.now + ((kind == "hidden" and B.rnd(28, 38)) or (kind == "bay" and B.rnd(6, 9))
                        or (kind == "round" and B.rnd(3.5, 6)) or B.rnd(3, 5))
    d.flushAt = kind == "hidden" and B.now + B.rnd(4, 7) or nil
    d.flushing, d.pausing, d.legs = nil, nil, 0
    d.growlAt = B.now + B.rnd(0.5, 2)
    nextPoint(c, d)
  end,
  run = function(c, d)
    local now = B.now
    if d.flushing then                                  -- the rush at his hiding place
      local left = c:distanceTo(d.cx, d.cz)
      if left < 3 * M or now > d.flushing then
        d.flushing, d.flushAt = nil, now + B.rnd(7, 11)
        pace(c, d, 1)
        return nextPoint(c, d)
      end
      pace(c, d, d.k)
      c:runTo(d.cx, d.cz, RUN_AT)
      return
    end
    if d.pausing then                                   -- it stops and stares at the place (or roars up at him)
      d.holding = true
      c:turnToward(d.cx, d.cz, 80)
      if runRoutine(c, d) or now > d.pausing then
        d.pausing, d.holding = nil, false
        nextPoint(c, d)
      end
      return
    end
    local left = c:distanceTo(d.px, d.pz)
    if left < 2.5 * M then
      d.legs = d.legs + 1
      if d.legs % 2 == 0 then
        d.pausing = now + 3.5
        local kind = d.ckind
        local hid = random() < 0.5 and SNIFF_GROUND or LOOK_SHORT
        routine(d, {(kind == "bay" and ROAR_UP) or (kind == "hidden" and hid) or LOOK_SHORT})
        return
      end
      return nextPoint(c, d)
    end
    if noProgress(d, left, 4) then
      d.cdir = -d.cdir
      return nextPoint(c, d)
    end
    go(c, d, d.px, d.pz, false)
  end,
  exit = function(c, d) pace(c, d, 1) end,
  tick = function(c, d)
    local now = B.now
    if d.sensed then noteHeading(d) end
    if now > d.growlAt then
      d.growlAt = now + B.rnd(5, 8)
      cry(c, "concavenator_threat.wav", 0.8)
    end
    local kind = d.ckind
    if kind == "hidden" then
      if d.sensed then return B.set(c, d, "charge", "found him") end
      local k = findTrail(c.x, c.z, d.knownAt - 3, TRAIL_PICK)   -- his trail, leading away from there
      if k then
        local tx, tz, tt, ts = mark(k)
        B.log(c, d, "his trail: mark %d of %d (piece %d), %.1f s after it had him, %.1f m off, %.1f m from the place",
              k, Trail.head, ts, tt - d.knownAt, distXZ(c.x, c.z, tx, tz) / M, distXZ(d.cx, d.cz, tx, tz) / M)
        d.startTrail = k
        return B.set(c, d, "search", "his trail leads away")
      end
      if now > d.cUntil then return B.set(c, d, "search", "not there") end
      if not d.flushing and now > d.flushAt then        -- it rushes at the place: is he there?
        d.flushing, d.pausing, d.holding = now + 4, nil, false
        snarl(c, d)
      end
      return
    end
    d.cx, d.cz = H.x, H.z                               -- (he is in view: round him)
    if kind == "bay" then
      if d.hd > 25 * M or (d.sensed and abs(H.y - c.y) < (REACH - 60) * d.scale) then
        return B.set(c, d, "charge", "at him again")
      end
      if now > d.cUntil then B.set(c, d, "charge", "tries again") end
    else                                                -- sizing him up (a bite he lived through), going round
      if d.hd > d.cr + 5 * M or (H.running and d.hd > 5 * M) then return B.set(c, d, "charge", "he moves off") end
      if now > d.cUntil then B.set(c, d, "charge", "lunges again") end
    end
  end,
}

-- ---- the search ----

-- the next spot of its sweep round d.scx / d.scz: first the way he was going, then downwind of it (his scent drifts
-- there), then a widening ring; dry ground
local function nextSpot(c, d)
  d.spot = d.spot + 1
  d.sphase, d.bestLeft, d.goStock = "go", nil, nil
  local n = d.spot
  local wx, wz, ws = B.wind()
  local a, r
  if n == 1 and d.hvx then
    a, r = atan(d.hvz, d.hvx), B.rnd(14, 22) * M
  elseif n <= 2 and ws > 1 then
    a, r = atan(wz, wx), B.rnd(12, 20) * M
  else
    a, r = d.sweepA + n * 2.3, (8 + 5 * n) * M
  end
  for k = 0, 4 do
    local b = a + (k % 2 == 0 and 1 or -1) * math.ceil(k / 2) * 0.7
    local x, z = d.scx + cos(b) * r, d.scz + sin(b) * r
    if depthAt(x, z) < 20 then
      d.sx, d.sz = x, z
      return
    end
  end
  d.sx, d.sz = d.scx + cos(a) * r, d.scz + sin(a) * r
end

-- at a spot: nose down and a look round (into the wind)
local function searchSniff(c, d)
  d.sphase = "sniff"
  d.fx, d.fz = upwind(c)
  routine(d, {d.spot == 0 and SNIFF_GROUND or SNIFF_FULL})
end

states.search = {
  mode = "aware", sense = 0.3, limit = 110, next = "patrol", stuck = 8,
  onStuck = function(c, d)
    if not d.goStock then
      d.goStock = true
    elseif d.sphase == "trail" then
      d.scx, d.scz = c.x, c.z
      nextSpot(c, d)
    else
      searchSniff(c, d)
    end
  end,
  enter = function(c, d)
    unstick(c)
    pace(c, d, 1)
    local p = d.prev
    d.srun = p == "charge" or p == "circle" or p == "display" or p == "release" or p == "track"
    d.sphase, d.sx, d.sz, d.spot = "go", d.lastX, d.lastZ, 0
    d.scx, d.scz, d.sweepA = d.lastX, d.lastZ, random() * TAU
    d.sUntil = B.now + (d.hits > 0 and 100 or 70)
    d.since0 = d.knownAt                                -- (his trail from when it lost him)
    d.bestLeft, d.marks = nil, 0
    if d.startTrail then                                -- (circling, it came upon his trail: along it at once)
      d.sphase, d.tk, d.startTrail = "trail", d.startTrail, nil
    end
  end,
  run = function(c, d)
    local ph = d.sphase
    if ph == "sniff" then
      d.holding = true
      c:turnToward(d.fx, d.fz, 50)
      if not runRoutine(c, d) then return end
      d.holding = false
      if d.spot == 0 then                               -- where it lost him: his trail?
        local k = findTrail(c.x, c.z, d.since0 - 3, 14 * M)
        if k then
          d.sphase, d.tk, d.marks = "trail", k, 0
          return B.log(c, d, "on his trail (mark %d)", k)
        end
      end
      if d.spot >= (d.hits > 0 and 7 or 5) then return B.set(c, d, "patrol", "gave up the search") end
      return nextSpot(c, d)
    end
    if ph == "trail" then
      local r = followTrail(c, d)
      if r then                                         -- (it broke off: it looks round there)
        d.scx, d.scz = c.x, c.z
        if d.tk > 1 then
          local px, pz = mark(d.tk - 1)
          local x, z = mark(d.tk)
          local l = distXZ(px, pz, x, z)
          if l > 1 then d.hvx, d.hvz = (x - px) / l, (z - pz) / l end
        end
        d.spot = 0
        return nextSpot(c, d)
      end
      if d.marks >= 6 then
        d.marks = 0
        d.sphase = "nose"
        d.fx, d.fz = mark(d.tk)
        routine(d, {SNIFF_GROUND})
      end
      return
    end
    if ph == "nose" then                                -- a sniff on his trail, then on along it
      d.holding = true
      c:turnToward(d.fx, d.fz, 60)
      if runRoutine(c, d) then d.sphase, d.holding = "trail", false end
      return
    end
    local left = c:distanceTo(d.sx, d.sz)
    if left < 4 * M then return searchSniff(c, d) end
    if noProgress(d, left, 10) then return searchSniff(c, d) end   -- (as near as it gets)
    pace(c, d, 1)
    go(c, d, d.sx, d.sz, d.srun and left > 20 * M)
  end,
  exit = function(c, d) pace(c, d, 1) end,
  tick = function(c, d)
    -- it has lost him: what would make it notice him finds him again (and its nose while it sniffs)
    if sense(c, d, d.sphase == "sniff" and SNIFF_FOUND or 1, 1) then
      if d.sees or d.hd < SCENT_NEAR or d.hits > 0 then
        return attack(c, d, d.sees and "sees him" or "found him", d.hd < 25 * M)
      end
      d.tkind = "scent"
      return B.set(c, d, "track", "found his scent")
    end
    if B.now > d.sUntil then B.set(c, d, "patrol", "gave up the search") end
  end,
}

-- ---- what it perceives ----

local CALM = {patrol = true, mark = true, whiff = true, investigate = true, scavenge = true, answer = true}
local BUSY = {charge = true, bite = true, feed = true}

local function onHit(c, d, hit)
  local s = d.state
  if hit.by ~= "hunter" then                           -- a fight or a script: it goes to see
    if CALM[s] and s ~= "investigate" then investigate(c, d, "hurt", hit.x, hit.z, true, "hurt") end
    return
  end
  d.hits = d.hits + 1
  d.k = min(HURT_MAX, 1 + HURT_STEP * d.hits)
  d.careful = c.health <= CAREFUL * c.maxHealth
  if s == "charge" then
    pace(c, d, d.k)
    return snarl(c, d)
  end
  if BUSY[s] then return end
  B.set(c, d, "charge", "shot")
end

local function onNoise(c, d, noise)
  local s = d.state
  if BUSY[s] or s == "display" or s == "release" then return end
  local far = noise.dist
  if not CALM[s] or d.hits > 0 or far < 25 * M then   -- it knows about him: at him
    return B.set(c, d, "charge", far < 25 * M and "a shot close by" or "heard him shoot")
  end
  local e = far * 0.08                                  -- where its ears put the shot
  investigate(c, d, "shot", noise.x + B.rnd(-e, e), noise.z + B.rnd(-e, e), true,
              string.format("a shot %.0f m away", far / M), 6 * M)
end

onNotice = function(c, d, cause)
  if not CALM[d.state] then return end
  d.hd = B.dist(c)                                      -- (the tick's distance may be old)
  if cause == "smell" and d.hd > SCENT_FAR and d.hits == 0 then
    d.tkind = "scent"
    return B.set(c, d, "track", "smells him")
  end
  attack(c, d, cause, cause == "near" or cause == "steps")
end

local function onCall(c, d, call)
  local s = d.state
  if not (s == "patrol" or s == "mark" or s == "whiff" or (s == "investigate" and not d.irun)) then return end
  d.akind, d.ix, d.iz = "call", call.x + B.rnd(-14, 14) * M, call.z + B.rnd(-14, 14) * M
  d.ikind, d.irun, d.iarrive, d.ibody, d.iAt = "call", false, 6 * M, nil, B.now   -- (answer goes on to investigate)
  B.set(c, d, "answer", string.format("the call, %.0f m", call.dist / M))
end

local function onAlarm(c, d, alarm)
  local s = d.state
  if alarm.kind == "rival" then                         -- another Concavenator's territorial call
    B.log(c, d, "a rival's call %.0f m away", distXZ(c.x, c.z, alarm.x, alarm.z) / M)
    if (s == "patrol" or s == "mark") and random() < 0.75 then
      d.akind, d.ix, d.iz = "rival", alarm.x, alarm.z
      B.set(c, d, "answer", "a rival's call")
    end
    return
  end
  if s == "patrol" or s == "mark" or s == "whiff" or (s == "investigate" and not d.irun) then
    investigate(c, d, "kill", alarm.x, alarm.z, true, alarm.kind, 9 * M, alarm.from)
  end
end

return B.define{
  species = SPECIES,
  start = "patrol",
  states = states,
  sense = 0.3,
  hearSteps = 22 * M,                -- his running steps: x its hearing 0.8 = 18 m
  touch = 5 * M,
  keepSight = 1.3, keepSmell = 1.25, -- (B.track, in the display, the charge, the circle)
  keepNear = 20 * M,                 -- charging, it does not lose him within 20 m
  huntRange = 105 * M,               -- the Ceratosaurus AI chases within 119 m of its jaws (walks away beyond)
  lunge = 560,                       -- the Ceratosaurus' reach (350 from a point 108 ahead), and a little
  deathNearby = 60 * M,
  calmHush = 3,
  eyeLift = EYE_LIFT,
  killAnim = KILL,
  onHit = onHit, onNoise = onNoise, onNotice = onNotice, onCall = onCall, onAlarm = onAlarm,
  onHunterGone = function(c, d) B.set(c, d, "patrol", "hunter gone") end,
  init = function(c, d)
    d.hits, d.k, d.paceK, d.bites = 0, 1, nil, 0
    d.careful = c.health <= CAREFUL * c.maxHealth
    d.homeX, d.homeZ = c.x, c.z                      -- its beat: round where it appeared (where it is after a reload)
    makeBeat(c, d)
    d.callAt = B.now + B.rnd(30, 120)
    d.noseAt, d.whiffCool = B.now + B.rnd(1, 3), 0
    d.barkAt, d.snarlAt = -10, -10
    d.playA, d.playT, d.playAt = -1, 0, -1
    c.moveSpeed, c.animSpeed = MOVE_FACTOR, 1
  end,
}

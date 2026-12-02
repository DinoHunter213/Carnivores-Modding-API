-- Extra Dinos: the shared brain module. Every <species>/brain.lua of the pack is built on it:
--
--   local B = require("brains.common")
--   return B.define{species = "baryonyx", start = "lurk", states = {...}, onHit = ..., onNotice = ...}
--
-- B.define returns {brain = fn(c, dt), spawn = fn(c)}, which main.lua gives every creature of the species (on spawn,
-- and to the creatures already in the world when the scripts are reloaded).
--
-- ==== How a brain works ====
--
-- With c.brain set, the species' AI (the game's AI_<Species> function) does not run: the brain is called once a frame
-- and must sense, decide and move. What the game still does for it every frame:
--   * AI_CheckAfraid, the original's sight and smell test (distance, where it looks, the wind, cover between them,
--     camouflage, cover scent and the other equipment, the species' sight and smell, c.sight / c.smell). It runs for a
--     creature while c.afraid <= 0 and c.state ~= 1; when it notices the hunter it sets c.state = 2 and c.afraid > 0.
--   * a shot's noise (MakeNoise: radius = the weapon's loudness x 14592 x c.hearing) sets c.state = 2 and c.afraid.
--   * a hit sets c.state = 2 and c.afraid = 60 (and the damage event fires).
--   * a decoy call moves the walk target (c.targetX / Z) of calm creatures of the called species near the hunter.
--   * the blood trail, c.speed, c.moveSpeed / turnSpeed / animSpeed. A creature in a fight (world.fights,
--     c:attack) is handed to its stock AI, which chases and bites (checked on every tick).
-- This module turns all of that into calls of the brain's handlers (below) and keeps c.state / c.afraid in the
-- "mode" the brain wants, so the game's own noticing keeps working where it should and stays quiet where it should.
--
-- The best movement is the game's own: c:stockAI() runs one frame of the species' original AI (its wandering with
-- idles, its chase with the wobble, LookForAWay round trees, rocks and cliffs, swimming, jumps, its kill with the
-- right death camera). B.stockCalm / B.stockTo / B.hunt use it; c:walkTo / c:runTo (the game's path finding, but
-- they never step into water) and B.play (an animation of the brain's own, standing) do the rest.
--
-- ==== Modes (st.mode): what the game's AI state says while a state runs ====
--
--   "calm"   c.state 0, c.afraid 0: the game looks for the hunter every frame (sight, smell) exactly as for the
--            original creatures; the stock AI wanders; calls move it. A notice arrives as onNotice.
--   "aware"  c.state 0, c.afraid > 0: it knows about the hunter; the game does not test it any more (no repeated notice
--            events, no line-of-sight traces every frame). States that need to follow him set `track = true`: on
--            every sense tick B.track tests the senses once (c:senses, the same test, a little more generous: a
--            creature that knows where he is keeps him in view longer) and updates d.lastX / d.lastZ / d.knownAt.
--            Do not run the stock AI calm in this mode (it would zero c.afraid): move with walkTo / runTo / play.
--   "hunt"   c.state 1, c.afraid > 0: the stock AI chases him (B.hunt). The mood is "hunt". Entering it gives the
--            stock AI the game's "just noticed" (c.state 2) once, so that it starts its attack its own way at once (the
--            raptors and the Carnotaurus / Ceratosaurus break off an idle and run; the T-Rex and the Gigantoraptor look
--            at him and roar first when they face him); def.huntStart = 1 skips that.
-- B.hush(c, d, s) keeps a calm creature from noticing again for s seconds (after a notice the brain ignored).
--
-- ==== The definition (B.define{...}) ====
--
--   species      the species id
--   start        the first state (and where a state without `next` goes after its limit)
--   states       name -> {
--                  run = fn(c, d, dt)      every frame (required)
--                  enter = fn(c, d, why)   on entering (may call B.set to go on at once)
--                  exit = fn(c, d, to)     on leaving
--                  mode = "calm" | "aware" | "hunt"   (default "calm")
--                  limit = seconds         the longest it may stay; then `next` (a state name or fn(c, d) -> name)
--                                          or `start`. Every state should have one: no state can hang.
--                  stuck = seconds         the watchdog: it moved less than 2 m in this long -> the state's
--                                          onStuck(c, d), def.onStuck(c, d) or `next` (only for states that move it)
--                  onStuck = fn(c, d)      see stuck
--                  tick = fn(c, d)         on every sense tick of this state
--                  track = true            follow the hunter with the senses on every tick (aware / hunt states)
--                  sense = seconds         its tick period in this state (default def.sense)
--                  keepDead = true         stay in this state when the hunter is dead (the kill)
--                }
--   killAnim     its species' kill animation (ai.anims(c).kill): B.killing tests it
--   init(c, d)   once per creature (animations, home, c.moveSpeed); runs again after a script reload (a reload drops
--                c.moveSpeed and the other factors)
--   sense        seconds between sense ticks (default 0.3; each creature gets its own offset)
--   tick(c, d)   on every sense tick, after the module's own work
--   touch        a hunter this close is noticed whatever its senses say (default 4 m)
--   hearSteps    the hunter running is heard this far (x c.hearing; default 18 m)
--   hearWalk     ... and walking (default 0: only the game's sight and smell find a walking hunter)
--   keepSight, keepSmell   B.track's limits for the game's sight / smell measure (default 1.2 / 1.15; the game
--                notices below 1)
--   huntStart    see the "hunt" mode (default 2)
--   lunge        see B.hunt (units at scale 1; default 0: none)
--   chaseMemory  see B.hunt (default 4 s)
--   keepNear     in the hunt mode B.track keeps a hunter this close whatever its senses say (default 20 m): a
--                charging predator does not lose him behind a bump in the ground
--   swimDepth    deeper than this (x scale) B.goTo lets the stock AI swim (default 140, the Carnotaurus' and the
--                Ceratosaurus'; the T-Rex and the Gigantoraptor 560, the Coelophysis 90)
--   huntRange    B.hunt runs at him with c:runTo beyond this, the stock AI within (the stock AI walks away from
--                a hunter beyond its own range: the Carnotaurus' 10640, the Ceratosaurus' 15200 ...)
--   deathAlarm   a creature of the same species dying this close alarms it (onAlarm "death"; default 60 m)
--   deathNearby  any creature dying this close alarms it (onAlarm "kill": predators come to a kill; default 0)
--   callRange    a call of its species is heard this far (default the game's 34048 x c.hearing)
--   calmHush     seconds without notices after it went back to a calm state from an aware / hunt one (default 2)
--   noticeStates the game's c.state values that mean "it noticed him" (default {2}). The T-Rex / Gigantoraptor AIs
--                mark a smell notice with 3 and a hit with 5: species built on them use {2, 3, 5}, or their stock
--                calm AI starts its own look-roar-chase from those
--   eyeLift      B.track / B.senses test the senses from this much higher (units at scale 1; default 0). The game's
--                test looks from 220 units above the feet: a tall animal on uneven ground would not see over a bump
--   handlers (each optional; called at the start of the creature's frame, before the state's run):
--     onHit(c, d, hit)        hurt: hit.by ("hunter", "creature", "script"), hit.amount, hit.x / hit.z (the
--                             shooter / attacker), hit.attacker (a Creature or nil). A hit is always answered.
--     onNoise(c, d, noise)    a shot it heard: noise.x / y / z (the hunter when he fired), noise.radius, noise.dist
--     onNotice(c, d, cause)   the hunter noticed: "sight", "smell", "steps" (heard him run), "near" (touch), or the
--                             game's other causes ("hearing", "script" ...)
--     onCall(c, d, call)      the hunter's decoy call of its species: call.x / call.z (the hunter), call.dist
--     onAlarm(c, d, alarm)    alarm.kind ("death": one of its kind died; "kill": another creature died near it; or a
--                             brain's own kind sent with B.alarm), alarm.x / alarm.z, alarm.byHunter, alarm.from
--     onHunterGone(c, d)      the hunter died (not in a keepDead state) or vanished (invisible): default B.set(start)
--     onStuck(c, d)           the watchdog fired (default: `next` or start)
--   A handler that leaves the state unchanged leaves the mode as it was (the game's alarm is undone).
--
-- ==== The creature's record d (c.data.brain; other scripts read c.data.state, the state's name) ====
--
--   d.state, d.prev, d.since (B.now when it entered)     d.mode ("calm" / "aware" / "hunt")
--   d.hd       distance to the hunter on the ground (updated every tick; B.dist(c) for an exact one)
--   d.x, d.z   where it was at the last tick; d.depth the water's depth there (0 on land), d.wetAt when it was last
--              in water
--   d.knownAt  when it last perceived the hunter (B.now; -1e9 never), d.lastX / d.lastZ where he was then
--   d.sensed   it perceived him on the last tracking tick
--   d.cause    what told it last ("sight", "shot", "hit" ...)
--   anything a brain adds (keep names apart from these)
--
-- ==== Helpers ====
--
--   B.M (128 units = 1 m), B.now (game seconds; stands while paused), B.H (the hunter, once a frame: x, y, z, fx, fz,
--   alive, visible (alive and not hidden from the creatures), speed (units/s), running, still (seconds standing))
--   B.set(c, d, state, why)     change state (exit, enter, mode, log)
--   B.since(d)                  seconds in the current state
--   B.knows(d, secs)            it perceived the hunter within the last secs
--   B.track(c, d)               one sense test now (see "aware"); true when it perceives him
--   B.senses(c, d)              c:senses() from its eyes (def.eyeLift): sees, smells, sight, smell
--   B.lookedAt(c, cos)          the hunter looks at it (within acos(cos) of his view; default 0.9 = 25 degrees)
--   B.hush(c, d, secs)          no notices from the game for secs (calm mode)
--   B.play(c, anim [, speed [, walk]])   one frame of animation anim standing (or creeping at speed, units per ms x
--                               scale), the game's blend and its sound; true when it has just played to its end
--   B.stockCalm(c, d)           one frame of the species' own calm AI (wanders with its idles, answers calls)
--   B.stockTo(c, d, x, z)       ... walking to (x, z) (into water too; it swims deep water). Stop calling it within
--                               4 m of the point: the stock AI picks a new place of its own there.
--   B.goTo(c, d, x, z, run, arrive)   one frame toward (x, z) the way that works where it is: on land c:walkTo /
--                               c:runTo (round trees, rocks, water); in shallow water and for 4 s after it (the
--                               shore: their water avoidance would turn it round) the same without the water
--                               avoidance (they step out of water even up a steep bank); in water it swims (deeper
--                               than def.swimDepth x scale) the stock walk. d.goStock = true (e.g. in a state's
--                               onStuck) makes it use the stock walk for the rest of the state.
--                               c:walkTo / c:runTo never step INTO water: to get into it use B.stockTo.
--   B.hunt(c, d)                one frame of the chase: the stock AI (state 1: its run, wobble, way finding, jumps and
--                               its kill with the death camera) within def.huntRange, c:runTo beyond; while it has
--                               not perceived him for def.chaseMemory s (a tracking state), c:runTo to where it last
--                               did (the stock AI would follow him anywhere: it always knows). Entering the hunt mode
--                               with him perceived within 10 s counts as perceiving him. With def.lunge
--                               it also bites a hunter it has stood within that distance of for 1.2 s without the
--                               stock AI's kill (he stands on a rock, behind a stump: the last half metre)
--   B.killing(c, d)             the stock AI started its kill animation (the hunter is dead or bitten)
--   d.holding = true            the state stands still on purpose (a freeze, a look): the watchdog waits
--   B.alarm(species, x, z, radius, alarm)   onAlarm for the creatures of a species near a point
--   B.members(species)          the living creatures of a species that run a brain of this module (a list; do not keep)
--   B.wind()                    the direction the wind blows to (x, z) and its speed
--   B.rnd(a, b)                 a random number in [a, b)
--   B.log(c, d, fmt, ...)       a line in the log while debugging
--   B.record(c)                 a creature's record d (nil when it runs no brain of this module)
--
-- ==== What the original AIs do (src/Sources/Game/AI.cpp), worth knowing when you hand them frames ====
--
--   * Calm: walk to tgx / tgz; within 456 units (1224 the T-Rex) of it a new place within 8048 (SetNewTargetPlace,
--     a "good place": no steep slope, water or trees). After each animation loop an idle with a chance of 18 in 128.
--     AI_Process also gives every creature a new place when its target has not been set for 30 s (setting
--     c.targetX / Z resets that clock). The calm predators zero c.afraid every frame.
--   * State 2 ("just noticed") -> 1. Predators then head for the hunter every frame within their range (Carnotaurus
--     10640 from a point 108 x scale in front of the jaws, Ceratosaurus 15200, Coelophysis 10000 while afraid;
--     T-Rex and Gigantoraptor everywhere), with a wobble of sin(t x 1.2) x 0.25 rad beyond 1648; beyond the range
--     they turn away and calm down when c.afraid runs out. They always know where he is.
--   * LookForAWay every frame: 20 probes of 64 units along the heading (slope > 100 per 64 units, water flags,
--     trees); blocked, it fans out 15..330 degrees; after 12 blocked frames it keeps the free heading 16-36 frames.
--   * Their lunge (the jump slot) when facing him within 0.2 rad at medium range (Carnotaurus 600-824 x scale);
--     the kill (AddDeadBody with the species' death camera) within its reach (Ceratosaurus / Coelophysis 350,
--     Carnotaurus 600, Gigantoraptor 640, T-Rex 380 from that front point) and his height. Their kill animation is
--     sticky: with the hunter alive after it (god mode, a mod's bite damage) the stock AI stays in it for ever, so a
--     brain must take it out (c.anim = run).
--   * In water deeper than 140 x scale (Coelophysis 90, T-Rex / Gigantoraptor 560) they swim; their MoveCharacter
--     ignores water. c:walkTo / c:runTo (the toolkit's movement) are blocked by water cells: they cannot step in.
--   * Plant eaters (Amargasaurus): a calm one within 4048 is alarmed for 3-9 s and runs straight away from him
--     (wobble 0.33); hits and shots give 60 s / (radius - distance) / 256 + 10 s of fear. Their stock calm AI does
--     that whatever the brain wants: B.stockCalm / B.stockTo only with him farther away (about 36 m).
--   * The decoy call: calm creatures (state 0, afraid 0) of the called species within 34048 walk to within 1800 of
--     the hunter; the nearest of them (each with a chance of 3 in 4) answers 2-4 s later (the game plays it). A
--     call of a dangerous species alarms the ambient animals.
--   * TraceLook (cover between eye and hunter) walks every cell of the box between them: expensive at range. The
--     game runs it only while its cheap estimate says "seen"; brains should not trace every frame.
--
-- ==== Debugging and tests ====
--
--   B.debug = true (or events.emit("extra_dinos:debug", {on = true}) from any mod) logs every state change with its
--   reason and distance. While some mod listens to "extra_dinos:state" every state change is also sent as that event
--   ({creature, species, from, to, why, distance}).
--
-- Cost: one table lookup, one field read (c.state) and a few comparisons a frame, plus the state's own work; senses
-- every 0.3 s per creature at its own offset, never all at once; no scans of all creatures (each species keeps its own
-- list, read only when an event needs it).

local B = {}

local M = 128
B.M = M

local sqrt, random, atan, cos, sin = math.sqrt, math.random, math.atan, math.cos, math.sin

B.debug = false
B.now = 0

-- ---- the hunter, once a frame ----

local H = {x = 0, y = 0, z = 0, fx = 0, fz = 1, alive = false, visible = false, speed = 0, running = false, still = 0}
B.H = H
if game.inHunt() and player.alive() then           -- loaded mid-hunt (a reload): where he is now, before any frame
  H.x, H.y, H.z = player.pos()
  H.fx, H.fz = player.forward()
  H.alive, H.visible = true, not world.invisible()
end
local RUNNING = 4.2 * M        -- faster than this (units/s) he runs (his walk is about 2.5 m/s, his run about 6 m/s)
local WALKING = 1.0 * M        -- faster than this he walks

on("frame", function()
  local dt = game.dt()
  B.now = B.now + dt
  local alive = player.alive()
  H.alive = alive
  if not alive then
    H.visible, H.running, H.speed = false, false, 0
    return
  end
  local x, y, z = player.pos()
  if dt > 0 then
    local v = sqrt((x - H.x) ^ 2 + (z - H.z) ^ 2) / dt
    if v > 40 * M then v = 0 end                      -- a teleport, not a run
    H.speed = H.speed + (v - H.speed) * math.min(1, dt * 6)
    H.still = H.speed < 0.3 * M and H.still + dt or 0
  end
  H.x, H.y, H.z = x, y, z
  H.fx, H.fz = player.forward()
  H.visible = not world.invisible()
  H.running = H.speed > RUNNING
end)

-- ---- what happened in the world (events), read by each creature at its next frame ----

local Noise = {t = -1, x = 0, y = 0, z = 0, radius = 0}   -- the last shot
local Call = {t = -1, species = "", x = 0, z = 0}         -- the last decoy call

local S = setmetatable({}, {__mode = "k"})   -- creature handle -> its record d (fast: no c.data lookup a frame)
local Defs = {}                              -- species id -> definition
local Reg = {}                               -- species id -> list of creatures with this module's brain

function B.members(species)
  local list, live = Reg[species], {}
  if not list then return live end
  local n = 0
  for i = 1, #list do
    local c = list[i]
    if c.valid and c.alive and S[c] then
      n = n + 1
      list[n] = c
      live[n] = c
    end
  end
  for i = #list, n + 1, -1 do list[i] = nil end
  return live
end

function B.rnd(a, b) return a + random() * (b - a) end

function B.wind()
  local w = world.wind
  return w.dirX, w.dirZ, w.speed
end

-- ---- logging ----

local function hunterDist(c)
  return sqrt((c.x - H.x) ^ 2 + (c.z - H.z) ^ 2)
end
B.dist = hunterDist

function B.log(c, d, fmt, ...)
  if B.debug or (d and d.def.debug) then
    print(string.format("%s #%d %s: " .. fmt, d and d.def.species or "?", c.id % 100000, d and d.state or "-", ...))
  end
end

-- ---- modes ----

local AWARE, HUNTING = 8, 30   -- c.afraid kept in the aware / hunt modes (any value > 0 stops the game's noticing)

local function applyMode(c, d, mode, entering)
  d.mode = mode
  if mode == "hunt" then
    c.state, c.afraid = entering and d.def.huntStart or 1, HUNTING
  elseif mode == "aware" then
    c.state, c.afraid = 0, AWARE
  else
    c.state = 0
    c.afraid = (d.hushUntil > B.now) and 0.5 or 0
  end
end

function B.hush(c, d, secs)
  d.hushUntil = math.max(d.hushUntil, B.now + secs)
  if d.mode == "calm" then c.afraid = 0.5 end
end

-- ---- states ----

local setDepth = 0

function B.set(c, d, name, why)
  local def = d.def
  local st = def.states[name]
  if not st then error("brain " .. def.species .. ": no state \"" .. tostring(name) .. "\"", 2) end
  setDepth = setDepth + 1
  if setDepth > 8 then
    setDepth = 0
    error("brain " .. def.species .. ": states keep changing (" .. tostring(d.state) .. " -> " .. name .. ")", 2)
  end
  local old = d.st
  if old and old.exit then old.exit(c, d, name) end
  local from, wasMode = d.state, d.mode
  d.prev, d.state, d.st, d.since = from, name, st, B.now
  d.cdata.state = name                                  -- c.data.state: what it does, for other scripts
  d.wdT, d.wdX, d.wdZ = B.now, c.x, c.z
  d.goStock, d.holding, d.nearSince = nil, nil, nil
  local mode = st.mode or "calm"
  -- back to calm from knowing about him: a short hush, so that the game's next notice does not send it straight back
  -- (no ping-pong between a calm and an aware state while he stays at the edge of its senses)
  if mode == "calm" and wasMode and wasMode ~= "calm" and def.calmHush > 0 then
    d.hushUntil = math.max(d.hushUntil, B.now + def.calmHush)
  end
  applyMode(c, d, mode, true)
  if mode == "hunt" and wasMode ~= "hunt" and B.now - d.knownAt < 10 then
    d.knownAt = B.now                                   -- the attack starts with a fix on where it knows him to be
  end
  if B.debug or def.debug then
    print(string.format("%s #%d: %s -> %s (%s) at %.0f m", def.species, c.id % 100000, tostring(from), name,
                        why or "", hunterDist(c) / M))
  end
  if events.has("extra_dinos:state") then
    events.emit("extra_dinos:state", {creature = c, species = def.species, from = from, to = name, why = why,
                                      distance = hunterDist(c)})
  end
  if st.enter then st.enter(c, d, why) end
  setDepth = setDepth - 1
end

function B.since(d) return B.now - d.since end

function B.knows(d, secs) return B.now - d.knownAt < secs end

local function nextOf(c, d, st)
  local n = st.next
  if type(n) == "function" then n = n(c, d) end
  return n or d.def.start
end

-- ---- senses ----

function B.lookedAt(c, cosLimit)
  local dx, dz = c.x - H.x, c.z - H.z
  local l = sqrt(dx * dx + dz * dz) + 1e-3
  return (dx * H.fx + dz * H.fz) / l > (cosLimit or 0.9)
end

local function known(d)
  d.knownAt, d.lastX, d.lastZ, d.sensed = B.now, H.x, H.z, true
end

function B.senses(c, d)
  local lift = d.def.eyeLift
  if lift == 0 then return c:senses() end
  local y = c.y
  c.y = y + lift * d.scale                           -- (for this one test: its eyes, not 220 units over its feet)
  local sees, smells, sight, smell = c:senses()
  c.y = y
  return sees, smells, sight, smell
end

function B.track(c, d)
  local def = d.def
  if not H.visible then
    d.sensed = false
    return false
  end
  local ok = d.hd < (d.mode == "hunt" and def.keepNear or def.touch)   -- charging, it does not lose him close by
  if not ok then
    local sees, smells, sight, smell = B.senses(c, d)
    ok = sees or smells or sight < def.keepSight or smell < def.keepSmell
    if not ok and H.running then ok = c:hears(def.hearSteps) end
  end
  if ok then known(d) else d.sensed = false end
  return ok
end

-- ---- moving and animating ----

local playTime, playAt = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})

function B.play(c, anim, speed, walk)
  local was = c.anim
  -- with c.animSpeed ~= 1 the game wraps the clock after the brain (World's speed factors), where ai.animate cannot
  -- see it: a clock that went back since the last frame of B.play is a loop too
  local wrapped = playAt[c] and B.now - playAt[c] < 0.25 and c.animTime < playTime[c]
  ai.begin(c)
  local looped = ai.animate(c) or wrapped
  ai.phaseChanging(c, anim, false)
  ai.thinkSpeed(c, speed or 0, walk)
  playTime[c], playAt[c] = c.animTime, B.now
  return looped and was == anim
end

function B.stockCalm(c, d)
  c:stockAI()
  if d.hushUntil > B.now then c.afraid = 0.5 end   -- the calm AI zeroes it: the hush goes on
end

function B.stockTo(c, d, x, z)
  c.targetX, c.targetZ = x, z
  c:stockAI()
  if d.hushUntil > B.now then c.afraid = 0.5 end
end

local RUN_AT = {arrive = 0}
local WADE, DRY = {arrive = 0, water = true}, {arrive = 0}

function B.goTo(c, d, x, z, run, arrive)
  if d.goStock or d.depth > d.swimAt then return B.stockTo(c, d, x, z) end
  local o = (d.depth > 20 or B.now - d.wetAt < 4) and WADE or DRY
  o.arrive = arrive or 300
  if run then return c:runTo(x, z, o) end
  return c:walkTo(x, z, o)
end

function B.hunt(c, d)
  local def = d.def
  if B.now - d.knownAt > def.chaseMemory then           -- out of its senses: to where it last perceived him
    c:runTo(d.lastX, d.lastZ, RUN_AT)
    return
  end
  if d.hd > def.huntRange then
    c:runTo(H.x, H.z, RUN_AT)
    return
  end
  c:stockAI()
  local near = d.nearSince
  if near and B.now - near > 1.2 and c.anim ~= d.def.killAnim and math.abs(H.y - c.y) < 300 then
    d.nearSince = nil
    c:attackHunter(true)                               -- the last half metre: the game's attack, its kill
  end
end

function B.killing(c, d)
  return c.anim == d.def.killAnim
end

-- ---- the creature's frame ----

local function perceive(c, d, def, gameState)
  local now = B.now
  local state = d.state
  local handled = false
  if d.hitAt > d.hitSeen then                        -- hurt (the damage event)
    d.hitSeen = d.hitAt
    handled = true
    d.cause = "hit"
    if d.hit.by == "hunter" and H.alive then known(d) end
    if def.onHit then def.onHit(c, d, d.hit) end
  end
  if Noise.t > d.noiseSeen then                     -- a shot: heard as far as the game's noise carries
    d.noiseSeen = Noise.t
    if not handled and H.visible and c:hears(Noise.radius, Noise.x, Noise.y, Noise.z) then
      handled = true
      d.cause = "shot"
      d.knownAt, d.lastX, d.lastZ = now, Noise.x, Noise.z
      Noise.dist = sqrt((c.x - Noise.x) ^ 2 + (c.z - Noise.z) ^ 2)
      if def.onNoise then def.onNoise(c, d, Noise) end
    end
  end
  local hunting = d.mode == "hunt"                  -- (in the hunt mode a 2 is the stock AI's start: its own)
  local noticed = def.notice[gameState]
  if noticed and not handled and not hunting then   -- the game noticed him (sight, smell; a script's alarm)
    local cause = c:awareOfHunter() or "unknown"
    if H.visible then
      handled = true
      d.cause = cause
      known(d)
      if def.onNotice then def.onNotice(c, d, cause) end
    end
  end
  if Call.t > d.callSeen then                       -- the decoy call of its species
    d.callSeen = Call.t
    if Call.species == def.species and H.alive then
      local dist = sqrt((c.x - Call.x) ^ 2 + (c.z - Call.z) ^ 2)
      if dist <= def.callRange and c:hears(def.callRange, Call.x, H.y, Call.z) then
        Call.dist = dist
        d.cause = "call"
        if def.onCall then def.onCall(c, d, Call) end
      end
    end
  end
  if d.alarmAt > d.alarmSeen then                   -- B.alarm: a group member died, a kill nearby ...
    d.alarmSeen = d.alarmAt
    if def.onAlarm then def.onAlarm(c, d, d.alarm) end
  end
  -- the game's alarm (c.state 2, c.afraid) is consumed: back to the mode of the state it is in now
  if noticed and d.state == state and not hunting and c.valid then applyMode(c, d, d.mode) end
end

local function tick(c, d, def, now)
  local st = d.st
  d.tick = now + (st.sense or def.sense) * (0.85 + 0.3 * random())
  local x, z = c.x, c.z
  d.x, d.z = x, z
  local dx, dz = H.x - x, H.z - z
  d.hd = sqrt(dx * dx + dz * dz)
  local w = world.water(x, z)
  d.depth = w and (w - world.ground(x, z)) or 0
  if d.depth > 20 then d.wetAt = now end
  -- a fight with another creature (world.fights, c:attack): its own AI chases and bites (see the brain function)
  d.fight = c.target ~= nil
  local mode = d.mode
  -- the modes need upkeep: the stock AI changes c.state / c.afraid as it goes
  if mode == "hunt" then
    if H.alive then
      if c.state == 0 then c.state = 1 end
      if c.afraid < 10 then c.afraid = HUNTING end
    end
    if def.lunge > 0 and d.hd < def.lunge * d.scale then d.nearSince = d.nearSince or now else d.nearSince = nil end
  elseif mode == "aware" then
    if c.afraid < 3 then c.afraid = AWARE end
  elseif d.hushUntil > 0 and now >= d.hushUntil then
    d.hushUntil = 0
    c.afraid = 0
  end
  -- the hunter gone (dead, hidden): back to calm unless the state waits at the kill
  if mode ~= "calm" and not H.visible and not st.keepDead then
    if def.onHunterGone then def.onHunterGone(c, d) else B.set(c, d, def.start, "hunter gone") end
    return
  end
  if st.track then
    B.track(c, d)
  elseif mode == "calm" and H.visible and d.hushUntil <= now then
    -- what the game's sight / smell test does not cover: a hunter it bumps into, his running steps
    local cause = (d.hd < def.touch and "near")
                  or (H.running and d.hd < def.hearSteps * 1.5 and c:hears(def.hearSteps) and "steps")
                  or (H.speed > WALKING and d.hd < def.hearWalk * 1.5 and c:hears(def.hearWalk) and "steps")
    if cause and not c.tame then
      d.cause = cause
      known(d)
      if def.onNotice then def.onNotice(c, d, cause) end
      if d.st ~= st then return end
    end
  end
  -- the watchdog: a moving state that does not get anywhere
  local stuck = st.stuck
  if stuck then
    if d.holding or (x - d.wdX) ^ 2 + (z - d.wdZ) ^ 2 > (2 * M) ^ 2 then
      d.wdT, d.wdX, d.wdZ = now, x, z
    elseif now - d.wdT > stuck then
      d.wdT, d.wdX, d.wdZ = now, x, z
      B.log(c, d, "stuck for %.0f s", stuck)
      if st.onStuck then st.onStuck(c, d)
      elseif def.onStuck then def.onStuck(c, d)
      else B.set(c, d, nextOf(c, d, st), "stuck") end
      return
    end
  end
  if def.tick then def.tick(c, d) end
  if st.tick and d.st == st then st.tick(c, d) end
end

local function attach(c, def)
  local now = B.now
  local d = {def = def, hitAt = -1, hitSeen = -1, noiseSeen = Noise.t, callSeen = Call.t, alarmAt = -1, alarmSeen = -1,
             hushUntil = 0, knownAt = -1e9, lastX = c.x, lastZ = c.z, x = c.x, z = c.z, hd = 1e9,
             tick = now + random() * def.sense, wdT = now, wdX = c.x, wdZ = c.z, sensed = false, depth = 0,
             wetAt = -1e9, scale = c.scale}
  d.swimAt = def.swimDepth * d.scale
  S[c] = d
  d.cdata = c.data
  d.cdata.brain = d
  local list = Reg[def.species]
  list[#list + 1] = c
  if def.init then def.init(c, d) end
  d.hd = hunterDist(c)
  B.set(c, d, def.start, "spawn")
  return d
end

function B.alarm(species, x, z, radius, alarm)
  local list = Reg[species]
  if not list then return end
  local now = B.now
  for _, c in ipairs(B.members(species)) do
    local d = S[c]
    if d and (c.x - x) ^ 2 + (c.z - z) ^ 2 < radius * radius and alarm.from ~= c then
      d.alarmAt, d.alarm = now, alarm
    end
  end
end

-- ---- the events ----

on("damage", function(e)
  local c = e.creature
  local d = S[c]
  if not d or e.amount <= 0 then return end
  local hit = {by = e.source, amount = e.amount, attacker = e.attacker}
  if e.attacker and e.attacker.valid then
    hit.x, hit.z = e.attacker.x, e.attacker.z
  else
    hit.x, hit.z = H.x, H.z
  end
  d.hitAt, d.hit = B.now, hit
end)

on("noise", function(e)
  Noise.t, Noise.x, Noise.y, Noise.z, Noise.radius = B.now, e.x, e.y, e.z, e.radius
end)

on("call", function(e)
  Call.t, Call.species, Call.x, Call.z = B.now, tostring(e.species), H.x, H.z
end)

on("death", function(e)
  local body = e.creature
  if not body or not body.valid then return end
  local x, z, species = body.x, body.z, body.species
  local alarm = {kind = "death", x = x, z = z, byHunter = e.byHunter, from = body, species = species}
  for id, def in pairs(Defs) do
    if id == species and def.deathAlarm > 0 then
      B.alarm(id, x, z, def.deathAlarm, alarm)
    elseif id ~= species and def.deathNearby > 0 then
      B.alarm(id, x, z, def.deathNearby, {kind = "kill", x = x, z = z, byHunter = e.byHunter, from = body,
                                          species = species})
    end
  end
end)

on("extra_dinos:debug", function(e) B.debug = e.on ~= false end)

-- ---- the definition ----

function B.define(def)
  assert(def.species and def.states and def.start, "B.define: species, states and start are needed")
  def.sense = def.sense or 0.3
  def.touch = def.touch or 4 * M
  def.hearSteps = def.hearSteps or 18 * M
  def.keepSight = def.keepSight or 1.2
  def.keepSmell = def.keepSmell or 1.15
  def.huntRange = def.huntRange or 70 * M
  def.deathAlarm = def.deathAlarm or 60 * M
  def.deathNearby = def.deathNearby or 0
  def.callRange = def.callRange or 34048
  def.calmHush = def.calmHush or 2
  def.huntStart = def.huntStart or 2
  def.lunge = def.lunge or 0
  def.chaseMemory = def.chaseMemory or 4
  def.keepNear = def.keepNear or 20 * M
  def.swimDepth = def.swimDepth or 140
  def.hearWalk = def.hearWalk or 0
  def.eyeLift = def.eyeLift or 0
  def.notice = {}
  for _, v in ipairs(def.noticeStates or {2}) do def.notice[v] = true end
  for name, st in pairs(def.states) do
    assert(type(st.run) == "function", "B.define: state " .. name .. " has no run function")
    st.name = name
  end
  Defs[def.species] = def
  Reg[def.species] = Reg[def.species] or {}

  local function brain(c, dt)
    local d = S[c]
    if not d then d = attach(c, def) end
    local gameState = c.state
    if def.notice[gameState] or d.hitAt > d.hitSeen or Noise.t > d.noiseSeen or Call.t > d.callSeen
       or d.alarmAt > d.alarmSeen then
      perceive(c, d, def, gameState)
    end
    local now = B.now
    if now >= d.tick then tick(c, d, def, now) end
    if d.fight then return c:stockAI() end
    local st = d.st
    local limit = st.limit
    if limit and now - d.since > limit then
      B.set(c, d, nextOf(c, d, st), "time limit")
      st = d.st
    end
    st.run(c, d, dt)
  end

  local function spawn(c)
    if not S[c] then attach(c, def) end
  end

  return {brain = brain, spawn = spawn, def = def, B = B}
end

-- a creature's record (nil when it has no brain of this module)
function B.record(c) return S[c] end

return B

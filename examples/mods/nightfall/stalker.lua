-- Nightfall: the Caller's brain and the night's events. main.lua requires this module at its very end and calls
-- stalker.setup(ctx) once; from then on everything about the Caller is here: it is placed, moved and heard only by
-- this file (the map's dinoCount is 0), one Caller per Nightfall hunt. Other hunts are left alone.
--
-- What main.lua gives (ctx): active() a Nightfall hunt runs; progress() the night 0..1 (21:00 .. 06:00; >= 1 dawn;
-- the night is 2-20 minutes long: everything here is in progress, the seconds scale with the night's length);
-- lightOn() the flashlight, battery() its charge (0..1), winded() he is out of breath, busy() he is switching a beacon
-- on, hidden() he hides (crouched, the light off, still), crouched(); scene() a scene plays (the drop-off, the
-- pickup, the death drag); claim(c) it has reached him: a death scene takes it over (true) or not (false); addDread(x)
-- a scare (it fades); near(level) how present the Caller is now and seen(level) how much of it he sees now (both
-- every frame: the heartbeat, the picture, his panic); flinch(degrees) the view jolts; think(text, urgent) a thought of
-- his typed out on the screen; radio(text, seconds); reveal(x, z) a lightning strike there (its strobe lights the world
-- for a split second). The optional ones (all but the first five) are used only when main.lua has them.
--
-- ==== The rules it keeps ====
--
-- It never does two things at once, and every move has a reason the hunter can feel. It closes in slowly: first he
-- only hears it, far off, then close by; then he catches it peeking from behind a tree; only then does it show itself.
-- Between episodes it is "away": beyond the fog and behind him, where he cannot see it; the quiet stretches between
-- episodes are long and sparse at first (about 48 s) and shrink through the night (14 s near its end), with the
-- flashlight on (a lit hunter is easier to find: it finds him a third sooner), when its senses have him (the game's own
-- sight and smell test, c:senses) and when it is angry (each hit: x 0.8). Every episode is chosen at random among
-- those its stage allows, weighed by what he does (walking: it can follow his steps; standing still: steps can come
-- up behind him), and placed where he is and looks now.
-- What he can see is measured, not guessed: the screen position of its body (game.project, so the view's width and
-- the beam count), a line of sight from his eyes (world.trace: hills and trees hide it), and how far the dark lets him
-- see now (the fog main.lua sets: about 40 m, 44 m in the beam, 80 m at dawn, everything in a lightning flash). Until
-- it shows itself, the episodes that must not be seen end the moment it comes near his view; it moves only while he
-- cannot see it, except when it means to be seen. While he sees it, ctx.seen says how much (a sliver of a peek far
-- off 0.25, a peek 0.35, a glimpse 0.45, a lightning reveal 0.6, frozen in his beam close by 0.8, the loom, a
-- charge, the dawn roar 1); at the night's turns he thinks a line (each once a night: the first far footsteps, a
-- branch, rustling close by, his echoed steps, its breath, steps behind him, the scream, the first peek, the first
-- glimpse, the loom, the first charge, a hit, hiding from it).
-- Hiding is a real defence: hidden (ctx.hidden), it loses him - no attack can start, a stalk, test or charge becomes
-- a search round the place where he hid (it walks from spot to spot, 4-12 m round it, stopping to listen, growling,
-- for 20-35 s; he hears its steps) and then it gives up and goes away. He gives himself away by moving, standing up or
-- turning the light on: then it attacks (from 0.6) or stalks him again. Not a perfect shield late in the night: within
-- 4 m when he hides, or when its search comes within 4 m of him, it may find him anyway (0.6 on).
-- Scenes (ctx.scene): it starts nothing, and backs off out of sight from anything close (a charge, a test ...). When
-- it reaches him, a death scene may take it (ctx.claim): from then on the brain leaves it alone (claimed).
--
-- ==== The night (progress) and its stages ====
--
--   0.00-0.03  nothing: the drop-off (and nothing while its scene plays)
--   1  0.03-   far off, sound only (sparse): someone walking out there (it passes, stops, walks on), a branch
--              snapping, a bush stirring, a dinosaur's call far away. The first episode is the footsteps.
--   2  0.15-   closer, still nothing to see: it shadows him and his own steps are echoed behind him, rustling close
--              by, its breath right behind him, his steps coming up behind him while he stands still
--   3  0.28-   the first sightings: it peeks out from behind a tree, a bush or a rise, a sliver of it showing (far at
--              first, 25-34 m; closer later, down to 13-22 m). The sounds go on.
--   4  0.42-   once he has seen it peek twice (from 0.5 once, or after five peeks; from 0.6 anyway): it shows
--              itself openly too (glimpses
--              at the edge of the dark, lightning), stalks him (closer as the night goes on, 40 m to 17 m); it tests
--              him from 0.55 (it comes up behind him) and attacks from 0.6 when he is vulnerable (reloading, busy at
--              a beacon, running or out of breath, his light failing or off for a while, in the open after a scare);
--              when he hides it searches for him
--   Each new stage opens with its own kind of episode (2: the shadow while he walks, else rustling close by; 3: a
--   peek; 4: a glimpse); after that, random choices among the stage's kinds.
--   0.93-1.00  the lull: nothing new before dawn
--   >= 1       dawn: its last stand, openly; now it can die (a trophy)
--
-- ==== Its states ====
--
--   away     out of the picture: beyond the fog behind him, standing; kept within 70-110 m of him (moved while he
--            cannot see it). The director: when the quiet is over it picks the next episode (above).
--   mimic    sounds from a place he cannot see (at least 30 degrees outside his view, or beyond what the dark shows):
--            footsteps out there (46-58 m in stage 1, 32-44 m later: it walks 10-18 m across his line, a step every
--            0.6-0.7 s, stops for 2-4.5 s on the way); a branch snapping (35-50 m, later 15-26 m; sometimes leaves
--            and a step or two after it); rustling (28-42 m, later 10-18 m beside or behind him); a dinosaur's call
--            (60-80 m, later 40-60 m; its throat sac swells); his own steps coming up behind him while he stands
--            still (20 m to 11 m); its breath 7-9 m behind him; a human scream far away (rare). Before it shows
--            itself, it leaves the moment it comes near his view; later, caught in the act, it runs.
--   shadow   it follows him unseen (26-32 m, later 20-26 m, well outside his view) and answers each of his steps
--            with one at its place, a little behind his rhythm; when he stops, one or two more, then silence. He
--            turns (it would be in his view): nothing there, it is gone.
--   peek     cover found as he would see it: lines from his eyes across his view end on a tree, a rock, a bush or a
--            rise; just behind it and a little to one side it stands so that its chest is hidden and only its head,
--            a shoulder or an arm shows (tested with lines from his eyes); it faces him, standing tall, and
--            tilts its head once he has seen it. It pulls back (hide: it turns and slinks off low behind the cover) a
--            moment or two after he has seen it, at once when he walks toward it, puts the beam on it or aims at it;
--            when he never looks its way it leaves after 8-14 s. Out of his sight it is gone: there is nothing there
--            when he gets there.
--   glimpse  a pale shape standing still at the edge of what he can see, off to the side (25-32 m, 16-33 degrees
--            off his view, outside the beam); sometimes it calls from there, its throat swelling. The moment he
--            looks straight at it, it is gone (it moves far away, out of sight); he walks at it: it backs into the
--            dark; he never turns its way: after a while it simply leaves
--   flash    a lightning reveal: it stands in his view, too far in the dark to be seen (35-42 m), and the strike (a
--            storm's, or its own right behind it: ctx.reveal) shows it for a split second; after the flash it is gone
--   stalk    it follows him out of sight at a distance that shrinks through the night: a place on a ring round him,
--            hidden (behind cover first: trees, the ground; else behind him or beyond the fog), near where it is,
--            not across his view. It moves while he cannot see it (creeping the last metres, walking, hurrying
--            unseen; it slips round him unseen when the trees block its way) and stands while he can. His steps are
--            echoed as in the shadow (later in the night, more behind his rhythm). A stalk can turn into a test or an
--            attack.
--   freeze   he looks at it (it is in his view, nothing between them, close enough for the dark): it stands still,
--            stares, for 0.6-1.6 s (shorter when angry); he looks away: it moves again; he keeps looking: slip;
--            he aims at it: slip at a run
--   slip     out of his view: to the nearest place near it that he cannot see (cover first), walking (running when
--            far, aimed at or angry); out of sight: the stalk again
--   test     it comes up close behind him (10-14 m), low (crawling), out of his view, round him when he turns,
--            and waits there, hunched; it follows when he walks (it moves up unseen when it falls behind). He does not
--            turn: a step behind him (7 s), rustling (13 s), a breath (19 s), a growl (25 s), then it leaves (or
--            attacks, when he is vulnerable). He turns and sees it: loom (close) or it slips away (seen from beyond
--            24 m).
--   loom     it is standing there, tall (unfold, then stand) for a heartbeat, its throat clicking: a big scare
--            (dread +0.6, a flinch); then bolt. He holds his gun on it once it stands: bolt at once.
--   bolt     gone at a run, away from him; when he can no longer see it, away
--   fade     it walks off into the dark (the end of a stalk or a glimpse); out of sight: away
--   search   he hid (see above): it looks for him round the place where it lost him
--   claimed  a death scene has it (ctx.claim): the scene moves and animates it, the brain does nothing
--   charge   the attack, from out of sight 9-30 m off, with a clear run at him: a snarl (the warning), 0.8 s,
--            then it runs at him at 9.5 m/s, its footfalls loud (about 3 s from 30 m: time to turn and shoot); within
--            reach main.lua's death scene (ctx.claim) or the game's attack (c:attackHunter: the kill and the death
--            camera). It gives up when it gets no closer for 3 s or after 9 s.
--   kill     he is dead: the game's kill plays on (its stock AI keeps the kill)
--   hurt     shot before dawn (a real hit: the damage event from the hunter): it flinches with a grunt of pain and
--            a snarl, then flees (bolt, farther) and comes back angrier: shorter pauses, closer stalking, sooner
--            attacks, shorter freezes. It cannot die before dawn: every hit leaves it at least 1 health; it heals
--            while away.
--   dawn     first light: it stops whatever it did (6 s for the radio), then comes: walks out openly at him from
--            40-55 m, roars at 28 m, charges (last). A hit staggers it (stagger) and it comes on; no more fleeing.
--            Now its health is real: killed, it is a trophy like any other.
--
-- Every state has a time limit; the moving ones also give up when they get nowhere.
--
-- ==== Animations ====
--
-- The Caller's model (species "ai": "ceratosaurus") has the Ceratosaurus slots (0 walk, 1 run, 2 idle / look, 3 call,
-- 4 roar, 5 die, 6 sleep, 7 kill, 8) and extras found by name: stalk, unfold, stand, tilt, mimic, flinch. The stand-in
-- (a pale Velociraptor: walk 1, run 0, kill 6) has none of the extras; its spare animations 2 (upright) and 3
-- (crouched) stand in for stand and look. Missing ones fall back (stand -> look; tilt -> look; mimic -> call; unfold,
-- flinch: none). Its standing animations are played silent (the brain makes its sounds); its creeping uses the stalk
-- animation (or its walk), silent too; its runs play the model's run sound (the hunter hears it run).
--
-- ==== For tests and recordings ====
--
-- events.emit("nightfall:debug", {on = true}) logs every state change (with the time, the night and the distance);
-- while some mod listens to "nightfall:caller" every state change is sent as that event ({creature, from, to, why,
-- distance, progress}; to = "kill": it killed him, "dead": it was killed at dawn).
-- events.emit("nightfall:episode", {kind = "walker" | "snap" | "rustle" | "call" | "shadow" | "steps" | "breath" |
-- "peek" | "glimpse" | "flash" | "stalk" | "test" | "charge" | "scream"}) starts that episode now (from away, whatever
-- the stage; a showcase can pick its scares).
--
-- Distances are game units: 128 = 1 m.

local stalker = {}

local M = 128
local sqrt, cos, sin, atan, random, min, max, abs = math.sqrt, math.cos, math.sin, math.atan, math.random, math.min,
                                                   math.max, math.abs
local PI, TAU = math.pi, 2 * math.pi
local SPECIES = "the_caller"
local MAP, EDGE = 262144, 24 * M          -- the map's size; it keeps this far from its edges

-- the night (progress 0..1): it closes in by stages, each with time to build; within a stage the choices are random
local FIRST_AT = 0.03       -- the first sound
local NEAR_FROM = 0.15      -- the sounds come closer: his steps echoed, rustling nearby, its breath
local PEEK_FROM = 0.28      -- the first sightings: it peeks out from behind cover
local OPEN_FROM = 0.42      -- it shows itself (glimpses, lightning) and stalks him, once he has seen it peek ...
local PEEKS_SEEN = 2        -- ... this many times (from 0.5 once, or after PEEKS_TRIED peeks; from 0.6 anyway: a
local PEEKS_TRIED = 5       -- hunter who never looks the right way, a short night)
local TEST_FROM = 0.55
local ATTACK_FROM = 0.6
local LULL = 0.93           -- nothing new from here to dawn

-- how far the hunter sees it (the Caller's model, pale, measured in the game: in the dark clear at 20 m, faint at 30 m,
-- gone at 40 m; the beam only adds light: in it to about 40 m)
local SEEN_DARK = 0.68      -- x the fog's end (58 m at night, 117 m at dawn, everything in a flash): seen within this
local SEEN_BEAM = 0.75      -- ... in the beam
local BEAM = 0.21           -- the beam's edge (screen heights from its centre, as main.lua's post shader draws it)
local LOOKED = 0.13         -- he looks straight at it: its body this close to the middle of his view (about 7 deg)
local MARGIN = math.rad(15) -- a place this far outside his view is out of it (he may turn a little)

-- speeds (units per second), and its strides (units per second at c.animSpeed 1, at scale 1): the Caller's model
-- (tools/gltf/make_caller.py) walks 1.3 m/s, runs 7.5 m/s, stalks 0.45 m/s, crawls 1.5 m/s; its stride is matched to
-- the speed (c.animSpeed 0.5-2). The stand-in uses its AI species' speeds.
local CREEP = 0.75 * M      -- stalking, the last metres (the stalk)
local WALK = 2.0 * M        -- following, slipping away, walking off (the walk)
local CRAWL = 1.9 * M       -- coming up behind him, low (the crawl)
local HURRY = 5.3 * M       -- catching up where he cannot see it (a slow run, silent)
local CHARGE = 9.5 * M      -- the attack: about 3 s from 30 m (the snarl first)
local STRIDE = {walk = 166, run = 960, stalk = 58, crawl = 192}
local HUNCHED, TALL = 284, 439   -- its height hunched and standing, at scale 1

-- distances
local STALK_FAR, STALK_NEAR = 40 * M, 17 * M   -- the stalking distance early and late in the night
local TEST_NEAR, TEST_FAR = 10 * M, 14 * M     -- testing: this far behind him
local ATTACK_NEAR, ATTACK_FAR = 9 * M, 30 * M  -- it attacks from this far
local AWAY_NEAR, AWAY_FAR = 70 * M, 110 * M    -- where it waits between episodes

-- times
local ATTACK_GAP = 70       -- seconds between attacks (x 0.75 per hit it took)
local TEST_GAP = 45         -- ... between tests
local FLASH_GAP = 35        -- ... between lightning reveals
local DARK_FOR = 35         -- the light off this long (s): he is vulnerable (x 0.8 per hit)

-- its sounds: the game's own and the mod's (sounds/nf_*.wav: recordings for its voice - snarls, growls, the breath,
-- the roar, pain, death -, clicks, step and snap synthesized; the model has none of its own). sound.playAt keeps the
-- first radius it was given for a file: one per file (full volume within a fifth of it)
local STEPS = {"hwalk1.wav", "hwalk2.wav", "hwalk3.wav"}
local BUSH = {"bush1.wav", "bush2.wav", "bush3.wav"}
local SCREAMS = {"hum_die1.wav", "hum_die2.wav", "hum_die3.wav", "hum_die4.wav"}
local SNARLS = {"nf_shriek.wav", "nf_snarl1.wav", "nf_snarl2.wav", "nf_snarl3.wav"}   -- (recordings, CC0)
local GROWLS = {"nf_growl1.wav", "nf_growl2.wav", "nf_growl3.wav", "nf_growl4.wav"}
local HURTS = {"nf_hurt1.wav", "nf_hurt2.wav"}
local CALLS = {1, 2, 5}     -- the calls it imitates unasked: Parasaurolophus, Ankylosaurus, Chasmosaurus (callN_a/b)
local RANGE = {["nf_breath.wav"] = 4500, ["nf_clicks.wav"] = 5000, ["nf_shriek.wav"] = 18000,
               ["nf_step.wav"] = 12000, ["nf_roar.wav"] = 30000, ["nf_snap.wav"] = 16000}
local function rangeOf(file)
  if RANGE[file] then return RANGE[file] end
  if file:find("^hwalk") then return 9000 end
  if file:find("^bush") then return 6000 end
  if file:find("^hum_die") then return 40000 end
  if file:find("^nf_snarl") then return 18000 end
  if file:find("^nf_growl") then return 6000 end
  if file:find("^nf_hurt") then return 12000 end
  if file == "nf_death.wav" then return 20000 end
  return 30000                                    -- the calls (the game's own reach 180 m)
end

local ctx                   -- main.lua's interface (setup)
local debug = false

-- ---------------------------------------------------------------------------------------------------------------
-- small helpers

local function rnd(a, b) return a + random() * (b - a) end
local function clamp(v, a, b) return v < a and a or (v > b and b or v) end
local function wrapPi(a) return (a + PI) % TAU - PI end
local function dist2(x1, z1, x2, z2) return sqrt((x1 - x2) ^ 2 + (z1 - z2) ^ 2) end
local function pick(list) return list[random(#list)] end

local now = 0               -- game seconds (it stands while the game is paused)
local nightPace = 1         -- the night's length / 12 minutes (2-20 minutes: 0.17-1.67), from how fast progress runs

-- seconds of the 12-minute night at this night's pace (never below `floor`: what a hunter needs to notice something)
local function sc(t, floor) return max(floor or 0, t * nightPace) end

local function active() return ctx ~= nil and ctx.active() end
local function night() return ctx and ctx.progress() or 0 end

local function log(fmt, ...)
  if debug then print(string.format("[%6.1f s, night %.2f] " .. fmt, now, night(), ...)) end
end

-- ---------------------------------------------------------------------------------------------------------------
-- the hunter, once a frame: where he is and looks, how fast he goes, his steps, what makes him vulnerable

local H = {x = 0, y = 0, z = 0, ex = 0, ey = 0, ez = 0, fx = 0, fz = 1, face = 0, alive = false, speed = 0,
           running = false, still = 0, bob = 0, bobD = 0, stepAt = -1e9, lightOff = 0, reloadAt = -1e9,
           shotAt = -1e9, open = false, openAt = -1e9, movedAt = -1e9, bobLow = 0, hidden = false, hidAt = -1e9,
           hidX = 0, hidZ = 0}

local tanHalf = 0.83        -- tan of half his view's width (measured from game.project; 0.83 = 40 degrees)
local halfFov = atan(tanHalf)
local fogEnd = 7500         -- how far the fog lets him see now (main.lua sets it every frame; a flash pushes it out)

local onHunterStep          -- (the echo, below)

local function readHunter()
  H.x, H.y, H.z = player.pos()
  H.ex, H.ey, H.ez = player.eye()
  H.fx, H.fz = player.forward()
  H.face = atan(H.fz, H.fx)
  H.alive = player.alive()
end

local function updateHunter(dt)
  local alive = player.alive()
  H.alive = alive
  if not alive then
    H.speed, H.running = 0, false
    return
  end
  local x, y, z = player.pos()
  if dt > 0 then
    local v = dist2(x, z, H.x, H.z) / dt
    if v > 40 * M then v = 0 end                          -- a relocation, not a run
    H.speed = H.speed + (v - H.speed) * min(1, dt * 6)
    H.still = H.speed < 0.3 * M and H.still + dt or 0
    if H.speed > 1.0 * M then H.movedAt = now end
  end
  H.x, H.y, H.z = x, y, z
  H.ex, H.ey, H.ez = player.eye()
  H.fx, H.fz = player.forward()
  H.face = atan(H.fz, H.fx)
  H.running = H.speed > 4.2 * M
  H.lightOff = ctx.lightOn() and 0 or H.lightOff + dt
  -- he hides (main.lua: crouched, the light off, still for 2 s): where, since when
  local hidden = ctx.hidden ~= nil and ctx.hidden() or false
  if hidden and not H.hidden then H.hidAt, H.hidX, H.hidZ = now, x, z end
  H.hidden = hidden
  -- his steps: the game plays one at each top of its bob of his view (his eyes' height over his feet, less the eye
  -- height main.lua sets for its own head bob), every 0.67 s walking
  local bob = H.ey - y - player.eyeHeight()
  local d = bob - H.bob
  if d < 0 and H.bobD >= 0 and H.speed > 0.6 * M and abs(bob) < 40 and H.bob - H.bobLow > 3
     and now - H.stepAt > 0.35 then
    H.stepAt, H.bobLow = now, H.bob
    onHunterStep()
  end
  H.bob, H.bobD = bob, d
  if bob < H.bobLow then H.bobLow = bob end
end

-- the view's width (binoculars narrow it): where a point 20 degrees off his view lands on the screen
local function measureView()
  local a = H.face + math.rad(20)
  local sx = game.project(H.ex + cos(a) * 20 * M, H.ey, H.ez + sin(a) * 20 * M)
  if sx then
    local w = ctx.screen()
    local off = abs(sx / w - 0.5)
    if off > 0.02 then
      tanHalf = math.tan(math.rad(20)) / (2 * off)
      halfFov = atan(tanHalf)
    end
  end
end

-- in the open: no trees, rocks or rising ground round him within 10 m (8 lines at knee height; at most one blocked)
local function measureOpen()
  local hits = 0
  for k = 0, 7 do
    local a = k * PI / 4
    local kind = world.trace(H.x, H.y + 120, H.z, H.x + cos(a) * 10 * M, H.y + 120, H.z + sin(a) * 10 * M)
    if kind == "object" or kind == "terrain" then hits = hits + 1 end
  end
  H.open, H.openAt = hits <= 1, now
end

-- ---------------------------------------------------------------------------------------------------------------
-- what he can see

-- a point on his screen: its distance from the beam's centre (in screen heights; main.lua's beam sits at 0.47 of the
-- height), nil when it is not on the screen
local function screenD(x, y, z)
  local sx, sy = game.project(x, y, z)
  if not sx then return nil end
  local w, h = ctx.screen()
  if sx < -0.02 * w or sx > 1.02 * w or sy < -0.02 * h or sy > 1.02 * h then return nil end
  return sqrt(((sx / w - 0.5) * w / h) ^ 2 + (sy / h - 0.47) ^ 2)
end

-- something between his eyes and that point (the ground, a tree, a rock)
local function blocked(x, y, z)
  local kind = world.trace(H.ex, H.ey, H.ez, x, y, z)
  return kind == "terrain" or kind == "object"
end

-- how far he sees at a place of his view (d: screen heights from the beam's centre; nil: not on the screen)
local function seenRange(d)
  if fogEnd > 30000 then return fogEnd end                      -- a lightning flash: everything
  if ctx.lightOn() and (d == nil or d < BEAM) then return fogEnd * SEEN_BEAM end   -- (nil: he may turn the beam there)
  return fogEnd * SEEN_DARK
end

-- ---------------------------------------------------------------------------------------------------------------
-- the Caller's record

local K = {}                -- per hunt (reset): the creature, its state, the director's memory
local V = {}                -- how the hunter sees it now (observe, once a frame)
local states = {}
local state, st, since = nil, nil, 0

local function reset()
  K = {c = nil, anger = 0, quiet = 0, episodes = 0, last = nil, attackAt = -1e9, testAt = -1e9, flashAt = -1e9,
       screams = 0, screamAt = -1e9, scareAt = -1e9, answered = 0, shotAt = -1e9, shotSeen = -1e9, near = 0,
       echo = false, echoQueue = {}, echoTail = 0, echoLag = 0.1, echoDone = 0, spawnTry = 0, healDue = false,
       stalkStart = 0, stalkEnd = 0, testRoll = false, answerUntil = 0, stepAt = 0, laneAt = 0, peeks = 0,
       peeksSeen = 0, breathAt = -1e9, thoughts = {}}
  V = {d = nil, blocked = false, dist = 1e9, seen = false, seenFor = 0, unseenFor = 0, traceAt = 0, aimed = false,
       aimAt = 0, aimFor = 0, onIt = false, wasIn = false, off = PI, exposed = false}
  state, st, since = nil, nil, 0
end
reset()

local function caller()
  local c = K.c
  if c and c.valid and c.alive then return c end
  return nil
end

-- Something between his eyes and every part of a creature of height h standing at (x, y, z): its chest, its head,
-- and both sides of its head and shoulders (a sliver past a trunk). The Caller's own body is taken out of the way of
-- these lines (else they end on it before the cover).
local function covered(x, y, z, h)
  local c = K.c
  local cy = c and c.valid and c.y
  if cy then c.y = cy - 100000 end
  local ux, uz = x - H.x, z - H.z
  local l = sqrt(ux * ux + uz * uz) + 1e-3
  local px, pz = -uz / l * 0.3 * M, ux / l * 0.3 * M
  local hidden = blocked(x, y + 0.55 * h, z) and blocked(x, y + 0.92 * h, z)
                 and blocked(x + px, y + 0.8 * h, z + pz) and blocked(x - px, y + 0.8 * h, z - pz)
  if cy then c.y = cy end
  return hidden
end

-- one frame of how the hunter sees it: on his screen (its feet, chest and head), a line of sight (every 0.12 s while
-- on the screen), close enough for the dark; seen / unseen for how long; his crosshair on it
local function observe(c, dt)
  local h = K.h or K.height                     -- (its height in the pose it is in: standing, or hunched)
  V.dist = dist2(c.x, c.z, H.x, H.z)
  local d = min(screenD(c.x, c.y + 0.55 * h, c.z) or 9, screenD(c.x, c.y + 0.92 * h, c.z) or 9,
                screenD(c.x, c.y + 0.15 * h, c.z) or 9)
  V.d = d < 9 and d or nil
  -- on his screen or close to its edge (a small turn brings it in): is there something between them?
  V.off = abs(wrapPi(atan(c.z - H.z, c.x - H.x) - H.face))
  local nearView = V.d ~= nil or V.off < halfFov + 0.25
  if nearView then
    if not V.wasIn or now >= V.traceAt then
      V.traceAt = now + 0.12
      V.blocked = covered(c.x, c.y, c.z, h)
    end
  else
    V.blocked = false
  end
  V.wasIn = nearView
  -- exposed: he sees it now, or would with a small turn (the states that must not be seen yet leave at once)
  V.exposed = H.alive and nearView and not V.blocked and V.dist < seenRange(V.d) + 4 * M
  local seen = H.alive and V.d ~= nil and not V.blocked and V.dist < seenRange(V.d)
  if seen then
    V.seenFor, V.unseenFor = V.seenFor + dt, 0
  else
    V.seenFor, V.unseenFor = 0, V.unseenFor + dt
  end
  V.seen = seen
  if seen and V.d < 0.2 and player.weapon() >= 0 then
    if now >= V.aimAt then
      V.aimAt = now + 0.1
      local _, _, _, _, hit = player.aim(V.dist + 4 * M)
      V.onIt = hit ~= nil and hit == c
    end
    V.aimFor = V.onIt and V.aimFor + dt or 0
  else
    V.onIt, V.aimFor = false, 0
  end
  V.aimed = V.aimFor > 0.25                       -- his gun held on it, not a sweep across it
end

-- would it be out of his sight at (x, z)? -> true and how ("fog", "behind", "cover"), or false
local function hiddenAt(x, z, margin)
  local dist = dist2(x, z, H.x, H.z)
  if dist > seenRange(nil) + 4 * M then return true, "fog" end
  local off = abs(wrapPi(atan(z - H.z, x - H.x) - H.face))
  if off > halfFov + (margin or MARGIN) then return true, "behind" end
  if covered(x, world.ground(x, z), z, K.height) then return true, "cover" end
  return false
end

-- ground it may stand on: on the map, dry, not too steep, not in a tree (the game's own test). In thick jungle that
-- test fails almost everywhere: the searches below then try again with `relaxed` (dry and not too steep is enough).
local relaxed = false
local function standable(x, z)
  if x < EDGE or x > MAP - EDGE or z > -EDGE or z < -(MAP - EDGE) then return false end
  if world.water(x, z) then return false end
  if not relaxed then return ai.goodPlace(x, z, SPECIES) end
  local y = world.ground(x, z)
  for k = 0, 3 do
    local a = k * PI / 2
    if abs(world.ground(x + cos(a) * 192, z + sin(a) * 192) - y) > 160 then return false end
  end
  return true
end

-- a search twice: on the ground its AI would choose, then on any dry, not too steep ground
local function twice(search, ...)
  relaxed = false
  local r = {search(...)}
  if r[1] == nil then
    relaxed = true
    r = {search(...)}
    relaxed = false
  end
  return table.unpack(r)
end

-- a clear run at him from (x, z): nothing on the straight line at knee height (trees, rocks, the ground), and no
-- step on the way steeper than 1.5 m in 4 m (its way finding would turn it aside there)
local function lane(x, y, z)
  local kind = world.trace(x, y + 100, z, H.x, H.y + 100, H.z)
  if kind == "object" or kind == "terrain" then return false end
  local n = math.floor(dist2(x, z, H.x, H.z) / (4 * M))
  local last = world.ground(x, z)
  for i = 1, n do
    local gy = world.ground(x + (H.x - x) * i / n, z + (H.z - z) * i / n)
    if abs(gy - last) > 1.5 * M then return false end
    last = gy
  end
  return true
end

-- ---------------------------------------------------------------------------------------------------------------
-- places

-- where it waits between episodes: behind him, beyond the fog (and beyond 70 m)
local function awaySpot0()
  local r0 = max(AWAY_NEAR, fogEnd * 1.2)
  for k = 1, 24 do
    local a = H.face + PI + rnd(-1, 1) * (PI - halfFov - math.rad(35))
    local r = rnd(r0, max(r0 + 10 * M, AWAY_FAR))
    local x, z = H.x + cos(a) * r, H.z + sin(a) * r
    if standable(x, z) and (k > 16 or hiddenAt(x, z, math.rad(30))) then return x, z end
  end
  if relaxed then
    local a = H.face + PI
    return H.x + cos(a) * r0, H.z + sin(a) * r0
  end
end
local function awaySpot() return twice(awaySpot0) end

-- a place round him that he cannot see, between r1 and r2, scored: cover best, then behind him, then near the bearing
-- `prefer` (radians; nil: none); places in his view and the ways across it are avoided
local function hiddenSpot0(r1, r2, prefer, tries, needLane, margin)
  local best, bx, bz
  for k = 1, tries or 16 do
    local a = prefer and (prefer + rnd(-1, 1) * PI * min(1, k / 10)) or rnd(-PI, PI)
    local r = rnd(r1, r2)
    local x, z = H.x + cos(a) * r, H.z + sin(a) * r
    if standable(x, z) then
      local hid, how = hiddenAt(x, z, margin)
      if hid and (not needLane or lane(x, world.ground(x, z), z)) then
        local off = abs(wrapPi(a - H.face))
        local s = (how == "cover" and 2.5 or 0) + off / PI * 2 - (prefer and abs(wrapPi(a - prefer)) * 1.2 or 0)
        if not best or s > best then best, bx, bz = s, x, z end
      end
    end
  end
  return bx, bz
end
-- (needLane: with a clear run at him from there; margin: this far outside his view at least, default MARGIN)
local function hiddenSpot(r1, r2, prefer, tries, needLane, margin)
  return twice(hiddenSpot0, r1, r2, prefer, tries, needLane, margin)
end

-- the stalking distance now: shrinks through the night, closer when it is angry; never inside 14 m
local function stalkDist()
  local p = clamp((night() - OPEN_FROM) / (0.9 - OPEN_FROM), 0, 1)
  return max(14 * M, (STALK_FAR + (STALK_NEAR - STALK_FAR) * p) * 0.88 ^ K.anger)
end

-- does the way from bearing b0 to b (round him) cross his view?
local function crosses(b0, b)
  local span = wrapPi(b - b0)
  local n = max(1, math.ceil(abs(span) / 0.2))
  for i = 1, n - 1 do
    if abs(wrapPi(b0 + span * i / n - H.face)) < halfFov then return true end
  end
  return false
end

-- the next place of the stalk: on the ring round him at the stalking distance (or D), hidden (out of his view by
-- margin at least), near where it is now, not across his view; K.tx, K.tz (nothing hidden: behind him beyond the fog)
local stalkPlan
function stalkPlan(c, D, margin)
  K.planAt = now + 0.7
  D = D or stalkDist()
  local b0 = atan(c.z - H.z, c.x - H.x)
  local best
  for k = -6, 6 do
    local b = b0 + k * 0.26
    local r = D * rnd(0.92, 1.08)
    local x, z = H.x + cos(b) * r, H.z + sin(b) * r
    if standable(x, z) then
      local hid, how = hiddenAt(x, z, margin)
      if hid then
        local s = (how == "cover" and 2.5 or 0) + abs(wrapPi(b - H.face)) / PI * 2 - abs(k) * 0.26 * 1.2
        if crosses(b0, b) then s = s - 2 end
        if not best or s > best then best, K.tx, K.tz = s, x, z end
      end
    end
  end
  if not best and not relaxed then
    relaxed = true
    stalkPlan(c, D, margin)
    relaxed = false
    return
  end
  if not best then
    local a, r = H.face + PI + rnd(-0.5, 0.5), max(D, fogEnd + 6 * M)
    K.tx, K.tz = H.x + cos(a) * r, H.z + sin(a) * r
  end
end

-- a place near it (5-16 m) that he cannot see (cover first, then the nearest), not closer to him than it is now
local function coverNear0(c)
  local best, bx, bz
  local here = V.dist
  for k = 1, 18 do
    local a, r = rnd(-PI, PI), rnd(5, 16) * M
    local x, z = c.x + cos(a) * r, c.z + sin(a) * r
    if dist2(x, z, H.x, H.z) > here * 0.85 and standable(x, z) then
      local hid, how = hiddenAt(x, z, math.rad(8))
      if hid then
        local s = (how == "cover" and 30 * M or 0) - r
        if not best or s > best then best, bx, bz = s, x, z end
      end
    end
  end
  return bx, bz
end
local function coverNear(c) return twice(coverNear0, c) end

-- a place in his view at a distance, d (screen heights from the beam's centre) within [d1, d2], nothing between
local function inView0(r1, r2, d1, d2)
  local h = K.height
  for k = 1, 28 do
    local a = H.face + rnd(-1, 1) * halfFov * 0.95
    local r = rnd(r1, r2)
    local x, z = H.x + cos(a) * r, H.z + sin(a) * r
    if standable(x, z) then
      local y = world.ground(x, z)
      local d = screenD(x, y + 0.55 * h, z)
      if d and d >= d1 and d <= d2 and not blocked(x, y + 0.6 * h, z) and not blocked(x, y + 0.9 * h, z) then
        return x, z
      end
    end
  end
  return nil
end
local function inView(r1, r2, d1, d2)
  local x, z = twice(inView0, r1, r2, d1, d2)
  if not x then x, z = twice(inView0, r1 * 0.75, r2 * 1.2, d1 * 0.7, min(0.85, d2 * 1.25)) end   -- wider
  return x, z
end

-- A peek: only a sliver of it shows from where he stands. Standing (tall) at (x, z): on his screen, its chest hidden
-- (behind the trunk, the bush, the rise), but its head or the shoulder on the open side (sx, sz: the way out from
-- behind the cover) in sight. -> how many of those three show (0: not a peek)
local function partly(x, z, sx, sz)
  local y = world.ground(x, z)
  local t = K.tall
  if not screenD(x, y + 0.8 * t, z) then return 0 end
  if not blocked(x, y + 0.55 * t, z) then return 0 end
  local e = 0.3 * M
  local n = 0
  if not blocked(x, y + 0.9 * t, z) then n = n + 1 end                       -- its head, over the cover
  if not blocked(x + sx * e, y + 0.85 * t, z + sz * e) then n = n + 1 end     -- its head and neck, past the edge
  if not blocked(x + sx * e, y + 0.6 * t, z + sz * e) then n = n + 1 end      -- a shoulder, an arm
  return n
end

-- Cover for a peek, found as he would find it: lines from his eyes across his view (toward its chest height,
-- r1..r2 + 6 m out) that end on a tree, a rock, a bush ("object") or a rise of the ground ("terrain") between 0.6 x r1
-- and r2. Behind the hit (1-1.8 m; 2-3.5 m behind a rise) and a little to one side (0.1-0.9 m: palm trunks are thin)
-- a place where only a sliver of it shows. -> x, z, the cover (kind, hx, hz), the way out (sx, sz)
local PEEK_SIDE = {0.1, 0.25, 0.4, 0.6, 0.9}
local peekStats = {}
local function peekSpot0(r1, r2)
  local st = {lines = 0, hits = 0, ground = 0}
  local full                                   -- a place where all of the three show (if no sliver is found)
  peekStats[#peekStats + 1] = st
  for k = 1, 48 do
    local a = H.face + rnd(-1, 1) * halfFov * 0.85
    local r = rnd(r1, r2) + 6 * M
    local tx, tz = H.x + cos(a) * r, H.z + sin(a) * r
    local kind, hx, _, hz = world.trace(H.ex, H.ey, H.ez, tx, world.ground(tx, tz) + 0.55 * K.tall, tz)
    local hd = hx and dist2(hx, hz, H.x, H.z) or 0
    st.lines = st.lines + 1
    st[kind or "clear"] = (st[kind or "clear"] or 0) + 1
    if (kind == "object" or kind == "terrain") and hd >= r1 * 0.6 and hd <= r2
       and dist2(hx, hz, K.peekX or 0, K.peekZ or 0) > 8 * M then            -- (not the cover of the last peek)
      st.hits = st.hits + 1
      local ux, uz = (hx - H.x) / hd, (hz - H.z) / hd           -- along his line of sight
      local px, pz = -uz, ux                                     -- across it
      local first = random() < 0.5 and 1 or -1
      for i = 1, 2 do
        local side = i == 1 and first or -first
        for _, off in ipairs(PEEK_SIDE) do
          local back = (kind == "terrain" and rnd(2, 3.5) or rnd(1, 1.8)) * M
          local x, z = hx + ux * back + px * side * off * M, hz + uz * back + pz * side * off * M
          if standable(x, z) then
            st.ground = st.ground + 1
            local n = partly(x, z, px * side, pz * side)
            if n == 1 or n == 2 then return x, z, kind, hx, hz, px * side, pz * side end   -- a sliver
            if n == 3 and not full then full = {x, z, kind, hx, hz, px * side, pz * side} end
          end
        end
      end
    end
  end
  if full then return table.unpack(full) end
end
local function peekSpot(r1, r2)
  peekStats = {}
  local c = K.c
  local y = c.y
  c.y = y - 100000                             -- (its own body out of the way of the lines)
  local r = {twice(peekSpot0, r1, r2)}
  c.y = y
  if not r[1] and debug then
    for i, st in ipairs(peekStats) do
      log("peek search %d: %d lines (%s), %d hits at %.0f-%.0f m, %d places on ground, none partly hidden", i, st.lines,
          (inspect(st, 1):gsub("%s+", " ")), st.hits, r1 / M, r2 / M, st.ground)
    end
  end
  return table.unpack(r)
end

-- ---------------------------------------------------------------------------------------------------------------
-- moving and animating

local SILENT = 1e-4         -- phaseChanging's sound chance: its model's sound practically never

local function place(c, x, z)
  c:teleport(x, z)
  c:face(H.x, H.z)
  K.wdT, K.wdX, K.wdZ = now, x, z
  V.wasIn, V.seen, V.exposed = false, false, false    -- (the next frame tests his sight anew)
end

-- its stride matches its speed (c.animSpeed): the animation's own speed (K.stride)
local function pace(c, speed, anim)
  local k = clamp(speed / (K.stride[anim] or speed), 0.5, 2)
  if abs(c.animSpeed - k) > 0.01 then c.animSpeed = k end
end

-- one frame standing in an animation of its own, silent unless `loud` (its model's sound); true when it has just
-- played to its end. nil: it stands (c:idle: a species without idles holds its step)
local function pose(c, anim, loud)
  if c.animSpeed ~= 1 then c.animSpeed = 1 end
  local A = K.A
  K.h = (anim == A.stand or anim == A.tilt or anim == A.unfold or anim == A.roar) and K.tall or K.height
  if not anim then
    c:idle()
    return true
  end
  local was = c.anim
  ai.begin(c)
  local looped = ai.animate(c)
  ai.phaseChanging(c, anim, false, loud and -1 or SILENT)
  ai.thinkSpeed(c, 0)
  return looped and was == anim
end

-- one frame toward (x, z) at a speed (units / s), silent: the AIs' way round trees, rocks and water (the toolkit);
-- the gait by the speed (stalk, walk, run) unless `anim` is given. Returns the distance left.
local function go(c, x, z, speed, anim)
  local A = K.A
  K.h = K.height
  anim = anim or (speed <= CREEP * 1.2 and (A.stalk or A.walk)) or (speed <= WALK * 1.3 and A.walk) or A.run
  c.targetX, c.targetZ = x, z
  ai.begin(c)
  ai.selectWay(c, 0)
  ai.animate(c)
  ai.phaseChanging(c, anim, true, SILENT)
  local left = ai.rotate(c, true)
  local k = speed / 1000 / c.scale                       -- the toolkit's speed: units per ms (x scale)
  if left > 90 then k = k * max(0, 2 - left / 90) end    -- turning on the spot first
  ai.thinkSpeed(c, k, A.walk)
  pace(c, speed, anim)
  return dist2(c.x, c.z, x, z)
end

-- a sound at its place (or at x, y, z)
local function cry(c, file, volume, x, y, z)
  if not x then x, y, z = c.x, c.y + K.height * 0.8, c.z end
  if not sound.playAt(file, x, y, z, volume or 1, rangeOf(file)) then log("could not play %s", file) end
end

-- its footfalls when it runs or walks openly (its model has no sounds of its own): two a cycle of the animation
local function footfalls(c, volume)
  local cycle = c.animLength / max(0.3, c.animSpeed)
  if now - K.stepAt >= cycle * 0.5 then
    K.stepAt = now
    cry(c, "nf_step.wav", volume, c.x, c.y + 40, c.z)
  end
end

-- a run with its model's run (he hears it: its footfalls)
local RUN = {arrive = 0, speed = nil}
local function run(c, x, z, speed)
  K.h = K.height
  RUN.speed = speed or K.stride[K.A.run]
  pace(c, RUN.speed, K.A.run)
  footfalls(c, 0.9)
  return c:runTo(x, z, RUN)
end

local function facing(c, rate) c:turnToward(H.x, H.z, rate or 120) end

-- how present it is now (main.lua: the heartbeat, the picture); smoothed a little
local function presence(level) K.near = K.near + (level - K.near) * 0.15 end

-- his thoughts at the night's turns (ctx.think: typed out on his screen), each once a night
local function thought(key, text, urgent)
  if K.thoughts[key] or not ctx.think then return end
  K.thoughts[key] = true
  ctx.think(text, urgent)
  log("he thinks: %s%s", text, urgent and " (urgent)" or "")
end

-- how much of it he sees while he sees it (ctx.seen, every frame he does: main.lua's panic): a sliver of a peek far
-- off 0.25 .. it in front of him, tall, coming 1; frozen in his beam close by 0.8
local SIGHT = {peek = 0.35, hide = 0.35, glimpse = 0.45, flash = 0.6, freeze = 0.5, slip = 0.5, stalk = 0.5,
               search = 0.6, test = 0.5, fade = 0.4, bolt = 0.6, mimic = 0.4, loom = 1, charge = 1, last = 1,
               roar = 1, back = 0.9, stagger = 1, come = 0.7, dawn = 0.5, hurt = 0.8, kill = 1}
local function sightLevel()
  local l = SIGHT[state] or 0.4
  if (state == "peek" or state == "hide") and V.dist > 22 * M then l = 0.25 end
  if ctx.lightOn() and V.d and V.d < BEAM and V.dist < 15 * M then l = max(l, 0.8) end
  return l
end

-- ---------------------------------------------------------------------------------------------------------------
-- the states

local DAWN = {dawn = true, come = true, roar = true, last = true, stagger = true, back = true}
local CALM = {away = true, stalk = true, freeze = true, slip = true, test = true, glimpse = true, fade = true,
              mimic = true, shadow = true, peek = true, hide = true, search = true}

local depth = 0

local function set(name, why, arg)
  local c = K.c
  local s = states[name]
  if not s then error("stalker: no state \"" .. tostring(name) .. "\"", 2) end
  depth = depth + 1
  if depth > 8 then
    depth = 0
    error("stalker: states keep changing (" .. tostring(state) .. " -> " .. name .. ")", 2)
  end
  if st and st.exit then st.exit(c, name) end
  local from = state
  state, st, since = name, s, now
  K.wdT, K.wdX, K.wdZ, K.holding = now, c.x, c.z, nil
  K.limit = type(s.limit) == "function" and s.limit() or s.limit
  if c.valid then c.data.state = name end
  log("%s -> %s (%s) at %.0f m", tostring(from), name, why or "", V.dist / M)
  if events.has("nightfall:caller") then
    events.emit("nightfall:caller", {creature = c, from = from, to = name, why = why, distance = V.dist,
                                     progress = night()})
  end
  if s.enter then s.enter(c, why, arg) end
  depth = depth - 1
end

-- the quiet before the next episode: long and sparse at first (about 48 s), shorter through the night (14 s near the
-- end) and when it is angry
local function quietFor()
  local p = clamp(night() / 0.9, 0, 1)
  return sc((48 + (14 - 48) * p) * rnd(0.8, 1.2) * 0.8 ^ K.anger, 3)
end

-- it goes away (out of sight now, or meant to vanish): beyond the fog behind him, and waits `quiet` seconds
local function vanish(why, quiet)
  set("away", why, quiet)
end

-- ---- what makes him vulnerable (an attack's reason) ----

local function vulnerable()
  if now - H.reloadAt < 2.5 then return "reloading" end
  if ctx.busy and ctx.busy() then return "busy at a beacon" end
  if ctx.winded and ctx.winded() then return "out of breath" end
  if H.running then return "running" end
  if ctx.lightOn() and ctx.battery and ctx.battery() < 0.2 then return "his light is failing" end
  if H.lightOff > sc(DARK_FOR, 8) * 0.8 ^ K.anger then return "in the dark" end
  if now - K.scareAt < 12 then
    if now - H.openAt > 1 then measureOpen() end
    if H.open then return "in the open after a scare" end
  end
  return nil
end

local function attackReady()
  local p = night()
  if p < ATTACK_FROM or p >= LULL or not H.alive or H.hidden then return nil end   -- (hidden: it has lost him)
  if ctx.scene and ctx.scene() then return nil end
  if now - K.attackAt < sc(ATTACK_GAP, 15) * 0.75 ^ K.anger then return nil end
  if V.seen or V.dist < ATTACK_NEAR or V.dist > ATTACK_FAR then return nil end
  local why = vulnerable()
  if not why or now < K.laneAt then return nil end
  K.laneAt = now + 0.3
  local c = K.c
  if not lane(c.x, c.y, c.z) then return nil end         -- trees between: it waits for a clear run at him
  return why
end

-- ---- the echo: his steps answered at its place ----

local ECHO = 0.67           -- his walk's step (s)

local function echoStep(c, volume)
  cry(c, pick(STEPS), volume or (H.running and 0.85 or 0.7), c.x, c.y + 30, c.z)
  log("step at its place, %.0f m from him (%s)", V.dist / M, V.seen and "seen" or "unseen")
end

-- one of his steps: one of its own a little later (later in the night, later still: from an echo to a follower)
function onHunterStep()
  if not K.echo then return end
  local lag = 0.09 + 0.16 * clamp(night(), 0, 1) + rnd(-0.02, 0.02)
  K.echoQueue[#K.echoQueue + 1] = now + lag
  K.echoLag, K.echoDone = lag, 0
  K.echoTail = random() < 0.5 and 1 or 2                  -- when he stops: one or two more
end

local function runEcho(c)
  local q = K.echoQueue
  for i = #q, 1, -1 do
    if now >= q[i] then
      table.remove(q, i)
      if K.echo then echoStep(c) end
    end
  end
  -- he stopped (no step of his for longer than his stride): its last one or two steps in his rhythm, then silence
  if K.echo and K.echoTail > 0 and #q == 0 and now - H.stepAt > ECHO + 0.12
     and now >= H.stepAt + K.echoLag + ECHO * (K.echoDone + 1) then
    K.echoTail, K.echoDone = K.echoTail - 1, K.echoDone + 1
    echoStep(c, 0.6)
    log("echo: one more step after he stopped")
    thought("echo", "Those aren't my steps.")
  end
end

-- ---- the director: the next episode ----

-- how far it has come for him: 1 sounds far off, 2 sounds close by, 3 it peeks out from cover, 4 it shows itself
local function stage()
  local p = night()
  if p < NEAR_FROM then return 1 end
  if p < PEEK_FROM then return 2 end
  if p >= OPEN_FROM and (K.peeksSeen >= PEEKS_SEEN or (p >= 0.5 and (K.peeks >= PEEKS_TRIED or K.peeksSeen >= 1))
                         or p >= 0.6) then return 4 end
  return 3
end

-- the kinds of episode and their weights now: by the stage, and by what he does (walking: it can follow his steps;
-- standing still: steps can come up behind him)
local function weights(p)
  local s, w = stage(), {}
  local still, moving = H.still > 1.5, now - H.movedAt < 8
  if s == 1 then                                   -- far off: someone walking out there, a branch, a bush, a call
    w.walker = 3
    if p >= 0.05 then w.snap, w.rustle = 1.5, 1.0 end
    if p >= 0.07 then w.call = 0.8 end
  elseif s == 2 then                               -- closer: his steps echoed, rustling nearby, its breath
    w.walker, w.snap, w.call, w.rustle = 1.2, 1.2, 0.4, 1.5
    w.shadow = moving and 3 or 0.8
    if still then w.steps = 2 end
    if p >= 0.2 and now - K.breathAt > sc(50, 8) then w.breath = 1.0 end
  else                                             -- it peeks out; then it shows itself, stalks, tests him
    w.peek = s == 3 and 9 or 2
    w.snap, w.call, w.rustle = 0.6, 0.3, 0.8
    if s == 3 then w.shadow = moving and 1.5 or 0.4 end
    if still then w.steps = s == 3 and 1.5 or 1 end
    if now - K.breathAt > sc(50, 8) then w.breath, w.growl = 0.8, 0.8 end
    if p >= 0.35 and p <= 0.85 and K.screams < 2 and now - K.screamAt > sc(120, 20) then w.scream = 0.5 end
    if s == 4 then
      w.glimpse = p < 0.75 and 1.5 or 0.6
      if p < 0.85 and now - K.flashAt > sc(FLASH_GAP, 8) then w.flash = 1.0 end
      if H.hidden then                         -- it has lost him: it looks for him where he was
        if now - H.hidAt > sc(5, 2) then w.search = 2.5 end
      else
        w.stalk = 2 + 3 * clamp((p - OPEN_FROM) / 0.25, 0, 1)
        if p >= TEST_FROM and now - K.testAt > sc(TEST_GAP, 10) then w.test = 2.2 end
      end
    end
  end
  if K.last and w[K.last] then w[K.last] = w[K.last] * 0.3 end
  return w
end

local SIGNATURE = {[2] = "near", [3] = "peek", [4] = "glimpse"}

local function choose()
  K.episodes = K.episodes + 1
  if K.episodes == 1 then K.stageSeen = 1 return "walker" end   -- the first: footsteps, somewhere out there
  -- a new stage opens with its own kind: close by (his steps echoed while he walks, else rustling), a peek, a glimpse
  local s = stage()
  if s > (K.stageSeen or 1) then
    K.stageSeen = s
    local kind = SIGNATURE[s]
    if kind == "near" then kind = now - H.movedAt < 8 and "shadow" or "rustle" end
    if kind then return kind end
  end
  local w, total = weights(night()), 0
  for _, v in pairs(w) do total = total + v end
  local r = random() * total
  for kind, v in pairs(w) do
    r = r - v
    if r <= 0 then return kind end
  end
  return "walker"
end

local MIMIC = {call = true, rustle = true, steps = true, scream = true, walker = true, snap = true, breath = true,
               growl = true}

local function start(kind, why)
  K.last = kind
  if MIMIC[kind] then return set("mimic", why or "the next episode", kind) end
  if kind == "flash" then return set("flash", why or "the next episode", "reveal") end   -- (its own lightning)
  if kind == "stalk" then                      -- the episode: its length, and whether it may turn into a test
    K.stalkStart, K.stalkEnd, K.testRoll = now, now + sc(rnd(45, 80), 12), random() < 0.5
  end
  if kind == "charge" then
    K.attackAt = now
    local x, z = hiddenSpot(24 * M, 32 * M, H.face + PI, 24, true)
    if x and V.unseenFor > 0.2 then place(K.c, x, z) end
    return set("charge", why or "an attack")
  end
  set(kind, why or "the next episode")
end

-- ---- away ----

states.away = {
  enter = function(c, why, quiet)
    local x, z = awaySpot()
    place(c, x, z)
    K.echo = false
    K.quiet = quiet or quietFor()
    K.checkAt = now + 1
    if K.healDue then
      c.health = c.maxHealth                    -- it heals in the dark
      K.healDue = false
    end
  end,
  run = function(c, dt)
    pose(c, K.A.look)
    presence(0)
    if not active() then return end
    local p = night()
    -- out of the picture: re-placed while he cannot see it when he went too far, came too close, or turned to it
    if now >= K.checkAt then
      K.checkAt = now + 1
      if (V.dist > AWAY_FAR + 30 * M or V.dist < max(fogEnd * 1.05, 40 * M) or V.d) and not V.seen then
        local x, z = awaySpot()
        place(c, x, z)
      end
      -- its senses: it sees or smells him from here (the game's test) -> it finds him sooner
      local sees, smells = c:senses()
      K.found = sees or smells
    end
    local rate = (ctx.lightOn() and 1.35 or 1) + (K.found and 0.3 or 0)
    K.quiet = K.quiet - dt * rate
    if K.quiet <= 0 and p >= FIRST_AT and p < LULL and H.alive and not (ctx.scene and ctx.scene()) then
      start(choose())
    end
  end,
}

-- ---- glimpse ----

states.glimpse = {
  limit = function() return sc(14, 6) end,
  next = "fade",
  enter = function(c)
    local x, z = inView(fogEnd * 0.42, fogEnd * 0.55, 0.3, 0.65)   -- at the edge of the dark, off to the side
    if not x then return vanish("no place for a glimpse", 6) end
    place(c, x, z)
    K.gDist = dist2(x, z, H.x, H.z)
    K.outFor, K.everIn = 0, false
    K.callAt = random() < (night() > 0.15 and 0.45 or 0.2) and now + rnd(1.2, 2.5) or nil
    K.mimicUntil = 0
    K.tiltAt = now + rnd(2, 3.5)
  end,
  run = function(c, dt)
    if V.d and V.d < LOOKED and not V.blocked then
      ctx.addDread(0.1)
      return vanish("he looked straight at it")
    end
    if V.dist < K.gDist * 0.6 then return set("bolt", "he came at it") end
    if K.callAt and now >= K.callAt then
      K.callAt = nil
      local n = pick(CALLS)
      cry(c, "call" .. n .. "_a.wav", 0.8)
      K.mimicUntil = now + 2.5
    end
    if now < K.mimicUntil then
      pose(c, K.A.mimic)
    elseif K.tiltAt and now >= K.tiltAt and K.A.tilt ~= K.A.stand then
      if pose(c, K.A.tilt) then K.tiltAt = now + rnd(3, 5) end
    else
      pose(c, K.A.stand)
    end
    facing(c, 40)
    if V.d then
      K.everIn, K.outFor = true, 0
    else
      K.outFor = K.outFor + dt
    end
    if V.seen and V.seenFor > 0.6 then thought("glimpse", "There. Something pale.") end
    if K.outFor > sc(5, 2) and now - since > sc(6, 3) then return vanish("not seen") end
    presence(V.d and 0.12 or 0)
  end,
}

-- ---- flash: a lightning reveal ----

states.flash = {
  limit = 1.5,
  next = "away",
  enter = function(c, why, kind)
    local x, z = inView(fogEnd * 0.6, fogEnd * 0.72, 0, 0.45)     -- just too far for the dark (35-42 m)
    if not x then return vanish("no place for a flash", 6) end
    place(c, x, z)
    K.flashAt = now
    if kind == "reveal" then                    -- its own strike, right behind it: it stands against the bolt
      local a = atan(z - H.z, x - H.x) + rnd(-0.12, 0.12)
      ctx.reveal(x + cos(a) * 15 * M, z + sin(a) * 15 * M)
    end
    K.flashDread = now + 0.15
  end,
  run = function(c)
    pose(c, K.A.stand)
    facing(c, 60)
    if K.flashDread and now >= K.flashDread then
      K.flashDread = nil
      if V.d and V.d < 0.4 then
        ctx.addDread(0.25)
        ctx.flinch(2.5)
      end
    end
    presence(0.15)
    if now - since > 0.45 then vanish("the flash is over") end
  end,
}

-- ---- stalk, freeze, slip ----

states.stalk = {
  limit = 120,
  next = "fade",
  stuck = 6,
  enter = function(c, why)
    K.echo, K.planAt = true, 0
    -- (re)started from away or far off: a hidden place at the stalking distance behind him
    if V.dist > stalkDist() + 25 * M and V.unseenFor > 0.3 then
      local x, z = hiddenSpot(stalkDist(), stalkDist() + 8 * M, H.face + PI)
      if x then place(c, x, z) end
    end
  end,
  exit = function() K.echo = false end,
  onStuck = function(c)
    stalkPlan(c)
    if V.unseenFor > 0.5 and K.tx and hiddenAt(K.tx, K.tz) then place(c, K.tx, K.tz) end
  end,
  run = function(c, dt)
    if V.seen then return set("freeze", "seen") end
    local why = attackReady()
    if why then
      K.attackAt = now
      return set("charge", why)
    end
    if K.testRoll and night() >= TEST_FROM and now - K.stalkStart > sc(15, 4) and now - K.testAt > sc(TEST_GAP, 10)
       and not H.hidden then
      K.testRoll = false
      return set("test", "it comes closer")
    end
    if now > K.stalkEnd then return set("fade", "enough for now") end
    -- far behind (he walked on) where he cannot see it: it catches up at once
    if V.dist > max(stalkDist() * 2, fogEnd + 12 * M) and V.unseenFor > 0.5 then
      local x, z = hiddenSpot(stalkDist(), stalkDist() + 6 * M, atan(c.z - H.z, c.x - H.x))
      if x then place(c, x, z) end
    end
    if now >= K.planAt then stalkPlan(c) end
    local left = dist2(c.x, c.z, K.tx, K.tz)
    if left > 2 * M then
      go(c, K.tx, K.tz, left > 5 * M and (V.dist > seenRange(nil) and HURRY or WALK) or CREEP)
    else
      pose(c, K.A.look)
      facing(c, 60)
      K.holding = true
    end
    if left > 2 * M then K.holding = nil end
    runEcho(c)
    presence(clamp(1.05 - V.dist / (40 * M), 0.2, 0.55))
  end,
}

states.freeze = {
  limit = 6,
  next = "slip",
  enter = function(c)
    K.freezeFor = rnd(0.6, 1.6) * 0.85 ^ K.anger
    K.lost = 0
  end,
  run = function(c, dt)
    pose(c, K.A.stand)
    if V.aimed then return set("slip", "aimed at", true) end
    if not V.seen then
      K.lost = K.lost + dt
      if K.lost > 0.25 then return set("stalk", "he looked away") end
    else
      K.lost = 0
    end
    if now - since > K.freezeFor then return set("slip", "watched") end
    presence(clamp(1.2 - V.dist / (40 * M), 0.35, 0.75))
  end,
}

states.slip = {
  limit = 7,
  next = "bolt",
  enter = function(c, why, hurry)
    local x, z = coverNear(c)
    if not x then x, z = c:fleeFrom(H.x, H.z, 25 * M) end
    K.tx, K.tz = x, z
    K.hurry = hurry or K.anger >= 2 or dist2(c.x, c.z, x, z) > 10 * M
  end,
  run = function(c)
    if V.unseenFor > 0.4 then return set("stalk", "out of his sight") end
    if V.aimed then K.hurry = true end
    local left
    if K.hurry then left = run(c, K.tx, K.tz) else left = go(c, K.tx, K.tz, WALK) end
    if left < 2 * M then return set("bolt", "nowhere to hide") end
    presence(0.5)
  end,
}

-- ---- fade, bolt ----

states.fade = {
  limit = 12,
  next = "bolt",
  enter = function(c)
    local a = atan(c.z - H.z, c.x - H.x)
    K.tx, K.tz = c.x + cos(a) * 40 * M, c.z + sin(a) * 40 * M
    if not standable(K.tx, K.tz) then K.tx, K.tz = c:fleeFrom(H.x, H.z, 40 * M) end
  end,
  run = function(c)
    if V.unseenFor > 0.5 then return vanish("gone into the dark") end
    go(c, K.tx, K.tz, WALK, K.A.walk)
    presence(0.1)
  end,
}

states.bolt = {
  limit = 8,
  next = function() return V.seen and "bolt" or "away" end,
  enter = function(c, why, far)
    K.tx, K.tz = c:fleeFrom(H.x, H.z, (far and 70 or 50) * M)
    K.echo = false
  end,
  run = function(c)
    if (V.unseenFor > 0.35 and V.dist > 18 * M) or V.dist > fogEnd * 1.05 then
      return vanish("out of sight", K.boltQuiet)
    end
    run(c, K.tx, K.tz)
    presence(clamp(1 - V.dist / (40 * M), 0, 0.6))
  end,
  exit = function() K.boltQuiet = nil end,
}

-- ---- mimic: sounds ----

-- the call files of a species (its own calls; a content pack's species without calls has its AI species')
local function callFiles(species)
  local info = content.species(species)
  if info and not info.builtin and info.ai then info = content.species(info.ai) or info end
  local n = info and info.type and info.type - 15
  if not n or n < 1 or n > 18 then return nil end
  return {"call" .. n .. "_a.wav", "call" .. n .. "_b.wav"}
end

local UNSEEN = math.rad(30)   -- the sounds come from at least this far outside his view (he may turn a little)

states.mimic = {
  limit = 24,
  next = "away",
  enter = function(c, why, kind)
    local s = stage()
    local far = s == 1
    K.kind, K.cues, K.mimicUntil, K.walking = kind, {}, 0, nil
    K.unseen = s < 4                           -- nothing to see yet: it leaves before he could see it
    local x, z
    if kind == "walker" then                   -- someone walking out there: passing by, stopping, walking on
      local r = far and rnd(46, 58) or rnd(32, 44)
      x, z = hiddenSpot(r * M, (r + 6) * M, nil, 16, false, UNSEEN)
      if x then
        local a = atan(z - H.z, x - H.x) + (random() < 0.5 and 1 or -1) * PI / 2 + rnd(-0.5, 0.5)
        local len, n = rnd(10, 18) * M, random(7, 12)
        K.walking = {tx = x + cos(a) * len, tz = z + sin(a) * len, n = n, next = now + rnd(0.6, 1.4),
                     pauseAt = random(3, n - 3), pause = rnd(2, 4.5), step = rnd(0.58, 0.7), vol = far and 0.8 or 0.9}
      end
    elseif kind == "snap" then                 -- a branch snaps under a foot; leaves stir; a step or two
      local r = far and rnd(35, 50) or rnd(15, 26)
      x, z = hiddenSpot(r * M, (r + 5) * M, nil, 16, false, UNSEEN)
      K.cues = {{at = now + 0.6, file = "nf_snap.wav", vol = far and 0.9 or 0.8, dread = far and 0.04 or 0.08,
                 think = {"snap", "What was that?"}}}
      if random() < 0.6 then K.cues[#K.cues + 1] = {at = now + 1.1, file = pick(BUSH), vol = 0.6} end
      if random() < 0.5 then
        K.cues[#K.cues + 1] = {at = now + 1.8, file = pick(STEPS), vol = 0.8}
        K.cues[#K.cues + 1] = {at = now + 2.45, file = pick(STEPS), vol = 0.7}
      end
    elseif kind == "call" then                 -- a dinosaur's call from the dark (its throat sac swells)
      local r = s <= 2 and rnd(60, 80) or rnd(40, 60)
      x, z = hiddenSpot(r * M, (r + 6) * M, nil, 16, false, UNSEEN)
      local n = pick(CALLS)
      K.cues = {{at = now + 1.2, file = "call" .. n .. "_a.wav", vol = 0.8, mimic = 2.5},
                {at = now + rnd(4.5, 6), file = "call" .. n .. "_b.wav", vol = 0.8, mimic = 2.5}}
    elseif kind == "rustle" then               -- something moving in the bushes: far off at first, then close by
      if far then
        x, z = hiddenSpot(28 * M, 42 * M, nil, 16, false, UNSEEN)
      else
        x, z = hiddenSpot(10 * M, 18 * M, H.face + PI * (random() < 0.5 and 0.6 or -0.6), 16, false, UNSEEN)
      end
      K.cues = {{at = now + 0.6, file = pick(BUSH), vol = 0.8, dread = far and 0.03 or 0.08,
                 think = not far and {"rustle", "Something's moving."} or nil},
                {at = now + 1.1, file = pick(BUSH), vol = 0.7}, {at = now + 1.9, file = pick(BUSH), vol = 0.6}}
    elseif kind == "steps" then                -- his own steps behind him, coming closer while he stands
      x, z = hiddenSpot(20 * M, 24 * M, H.face + PI, 16, false, UNSEEN)
      K.walking = {n = random(4, 6), next = now + 0.8}
    elseif kind == "breath" then               -- its breath, close behind him
      x, z = hiddenSpot(7 * M, 9 * M, H.face + PI, 16, false, math.rad(35))
      K.cues = {{at = now + 0.5, file = "nf_breath.wav", vol = 0.9, dread = 0.12,
                 think = {"breath", "Breathing. Right behind me."}}}
      K.breathAt = now
    elseif kind == "growl" then                -- a low growl close by, out of his sight
      x, z = hiddenSpot(10 * M, 16 * M, H.face + PI * (random() < 0.5 and 0.7 or -0.7), 16, false, UNSEEN)
      K.cues = {{at = now + 0.6, file = pick(GROWLS), vol = 0.8, dread = 0.12}}
      K.breathAt = now
    elseif kind == "scream" then
      x, z = hiddenSpot(85 * M, 110 * M, nil, 16, false, UNSEEN)
      K.cues = {{at = now + 0.8, file = pick(SCREAMS), vol = 0.35, dread = 0.15, think = {"scream", "That was a man."}}}
      K.screams, K.screamAt = K.screams + 1, now
    end
    if not x then return vanish("no hidden place for " .. tostring(kind), 5) end
    place(c, x, z)
    K.doneAt = nil
  end,
  run = function(c)
    if K.unseen and V.exposed then return vanish("not yet: it stays out of his sight", quietFor() * 0.5) end
    if not K.unseen and V.seen and V.seenFor > 0.15 then return set("bolt", "caught in the act") end
    for i = #K.cues, 1, -1 do
      local q = K.cues[i]
      if now >= q.at then
        table.remove(K.cues, i)
        cry(c, q.file, q.vol)
        if q.mimic then K.mimicUntil = now + q.mimic end
        if q.dread then ctx.addDread(q.dread) end
        if q.think then
          local th = q.think
          timer.after(1.2, function() if active() and H.alive then thought(th[1], th[2]) end end)
        end
        log("mimic: %s from %.0f m", q.file, V.dist / M)
      end
    end
    local w = K.walking
    if w and w.n > 0 and w.tx then             -- the walker: along its way, a step every 0.6-0.7 s, one stop
      if now < (w.resume or 0) then
        pose(c, K.A.look)
      else
        go(c, w.tx, w.tz, WALK, K.A.walk)
        if now >= w.next then
          w.next, w.n = now + w.step, w.n - 1
          cry(c, pick(STEPS), w.vol, c.x, c.y + 30, c.z)
          if w.n == w.pauseAt then                                          -- it stops, listening
            w.resume = now + w.pause
            thought("walker", "...footsteps? Out here?")
          end
        end
      end
    elseif w and w.n > 0 then                  -- his steps: it walks toward him, a step every 0.67 s
      go(c, H.x, H.z, WALK, K.A.walk)
      if now >= w.next then
        w.next, w.n = now + ECHO, w.n - 1
        echoStep(c, 0.75)
        if w.n == 0 then
          ctx.addDread(0.15)
          thought("behind", "Someone's behind me.")
        end
      end
    else
      pose(c, now < K.mimicUntil and K.A.mimic or K.A.look)
      facing(c, 60)
    end
    if #K.cues == 0 and not (w and w.n > 0) then
      K.doneAt = K.doneAt or now
      if now - K.doneAt > 2.5 then return vanish("done: " .. K.kind) end
    end
    presence((K.kind == "steps" or K.kind == "breath") and 0.3 or 0.05)
  end,
}

-- ---- shadow: it follows him unseen and his steps are echoed (the sounds come closer; nothing to see yet) ----

local SHADOW_MARGIN = math.rad(30)

states.shadow = {
  limit = 50,
  next = "away",
  stuck = 6,
  enter = function(c)
    K.echo, K.planAt = true, 0
    K.shadowEnd = now + sc(rnd(25, 42), 10)
    K.shadowD = (stage() <= 2 and rnd(26, 32) or rnd(20, 26)) * M
    local x, z = hiddenSpot(K.shadowD, K.shadowD + 5 * M, H.face + PI, 16, false, SHADOW_MARGIN)
    if x and V.unseenFor > 0.3 then place(c, x, z) end
  end,
  exit = function() K.echo = false end,
  onStuck = function(c)
    stalkPlan(c, K.shadowD, SHADOW_MARGIN)
    if V.unseenFor > 0.5 and K.tx and hiddenAt(K.tx, K.tz, SHADOW_MARGIN) then place(c, K.tx, K.tz) end
  end,
  run = function(c)
    if V.exposed then return vanish("he turned: nothing there", quietFor() * 0.5) end
    if now > K.shadowEnd then return vanish("it lets him go, for now") end
    if V.dist > K.shadowD * 2 and V.unseenFor > 0.5 then      -- he walked on: behind him again, where he cannot see
      local x, z = hiddenSpot(K.shadowD, K.shadowD + 4 * M, H.face + PI, 12, false, SHADOW_MARGIN)
      if x then place(c, x, z) end
    end
    if now >= K.planAt then stalkPlan(c, K.shadowD, SHADOW_MARGIN) end
    local left = dist2(c.x, c.z, K.tx, K.tz)
    if left > 2 * M then
      go(c, K.tx, K.tz, left > 5 * M and (V.dist > seenRange(nil) and HURRY or WALK) or CREEP)
      K.holding = nil
    else
      pose(c, K.A.look)
      facing(c, 60)
      K.holding = true
    end
    runEcho(c)
    presence(0.15)
  end,
}

-- ---- peek: it watches him from behind cover, a sliver of it showing ----

states.peek = {
  limit = 20,
  next = "away",
  enter = function(c)
    local k = clamp((night() - PEEK_FROM) / 0.5, 0, 1)
    local r1 = (25 - 12 * k) * M                       -- far at first (25-34 m), closer later (13-22 m)
    local x, z, kind, hx, hz, sx, sz = peekSpot(r1, r1 + 9 * M)
    if not x then x, z, kind, hx, hz, sx, sz = peekSpot(max(10 * M, r1 * 0.5), r1 + 18 * M) end   -- (wider)
    if not x then return vanish("no cover in his view", sc(6, 2)) end
    place(c, x, z)
    K.peeks = K.peeks + 1
    K.pSeen, K.pDist, K.pWait, K.pStay = false, dist2(x, z, H.x, H.z), sc(rnd(8, 14), 4), rnd(1.0, 2.2)
    K.pPose = K.A.stand
    K.tiltAt = nil
    K.peekX, K.peekZ = hx, hz
    local y = c.y
    c.y = y - 100000
    log("peek from behind %s at %.0f m (%d of 3 showing)", kind, K.pDist / M, partly(x, z, sx, sz))
    c.y = y
  end,
  run = function(c)
    facing(c, 30)
    if V.seen and not K.pSeen then             -- he has seen it
      K.pSeen, K.pSeenAt = true, now
      K.peeksSeen = K.peeksSeen + 1
      K.tiltAt = now + rnd(0.3, 0.8)
      ctx.addDread(0.18)
      log("he sees it peek (%d)", K.peeksSeen)
      if V.dist < 26 * M and random() < 0.6 then
        timer.after(0.6, function() local c2 = caller() if c2 then cry(c2, pick(GROWLS), 0.7) end end)
      end
      timer.after(1.5, function() if active() and H.alive then thought("peek", "Is something... watching me?") end end)
    end
    local why
    if K.pSeen and now - K.pSeenAt > K.pStay then why = "a moment is enough"
    elseif V.dist < K.pDist - 3 * M then why = "he comes closer"
    elseif ctx.lightOn() and V.seen and V.d < BEAM then why = "the beam is on it"
    elseif V.aimed then why = "he aims at it" end
    if why then return set("hide", why) end
    if not K.pSeen and now - since > K.pWait then return vanish("he never looked its way", quietFor() * 0.6) end
    if K.tiltAt and now >= K.tiltAt and K.A.tilt ~= K.A.stand then
      if pose(c, K.A.tilt) then K.tiltAt = nil end            -- its head tilts, once
    else
      pose(c, K.pPose)
    end
    presence(K.pSeen and 0.3 or 0.08)
  end,
}

-- it pulls back: it turns away and slinks off low (crawling), onto the line from his eyes through its cover and
-- along it, behind the cover and on into the dark (moved by the brain itself: the AIs' way finding would turn it
-- aside, across his view); out of his sight (or his view) it is gone, and when he gets close and is not looking right
-- at it it is gone too (there is nothing there when he gets there); still in his sight after 3.5 s, it runs
states.hide = {
  limit = 3.5,
  next = function() return V.seen and "bolt" or "away" end,
  run = function(c, dt)
    if V.unseenFor > 0.25 or not V.d then return vanish("behind the cover, gone") end
    if V.dist < 10 * M and V.d > LOOKED * 2 then return vanish("gone when he got there") end
    local cx, cz = K.peekX, K.peekZ                                   -- the cover
    local l = dist2(cx, cz, H.x, H.z) + 1
    local ux, uz = (cx - H.x) / l, (cz - H.z) / l                     -- his line of sight through it
    local along = (c.x - cx) * ux + (c.z - cz) * uz
    local tx, tz = cx + ux * (along + M), cz + uz * (along + M)       -- on that line, a metre farther
    local left = c:turnToward(tx, tz, 300)
    pose(c, K.A.crawl or K.A.look)
    if left < 40 then c:move((K.stride[K.A.crawl] or WALK) * dt) end                 -- (along its heading)
    presence(0.3)
  end,
}

-- ---- search: he hid; it looks for him round the place where it lost him ----

-- it has him again: it attacks when attacks are due (it found him), else it stalks him again
local function found(c, why)
  local p = night()
  K.keptAt = now                               -- (it has him: his hiding no longer counts)
  if p >= ATTACK_FROM and p < LULL and V.dist <= ATTACK_FAR + 10 * M and not (ctx.scene and ctx.scene()) then
    K.attackAt = now
    return set("charge", why)
  end
  K.stalkStart, K.stalkEnd, K.testRoll = now, now + sc(rnd(30, 50), 10), false
  set("stalk", why)
end

states.search = {
  limit = function() return sc(rnd(20, 35), 10) end,
  next = function()                            -- it gives up and goes away (the fear stays with him)
    ctx.addDread(0.1)
    return "fade"
  end,
  stuck = 4,
  onStuck = function(c) K.sx, K.lookUntil = nil, nil end,
  enter = function(c)
    K.lkX, K.lkZ = H.hidX, H.hidZ                 -- where it lost him
    K.sx, K.lookUntil, K.growlAt, K.sniffed, K.echo = nil, nil, now + rnd(1, 3), false, false
    if V.dist > 35 * M and V.unseenFor > 0.3 then  -- (from away: it comes to where it last had him, unseen)
      local x, z = hiddenSpot(18 * M, 26 * M, nil, 16)
      if x then place(c, x, z) end
    end
    timer.after(2, function()
      if active() and H.alive and H.hidden then thought("search", "Don't move. Don't breathe.") end
    end)
  end,
  run = function(c)
    if not H.hidden then return found(c, "he gave himself away") end
    if V.dist < 4 * M and night() >= ATTACK_FROM and not K.sniffed then     -- close by late in the night
      K.sniffed = true
      if random() < 0.4 then return found(c, "it smells him out") end
    end
    -- from place to place round where it lost him (4-12 m), stopping at each to listen
    if K.sx and not K.lookUntil and dist2(c.x, c.z, K.sx, K.sz) < 1.5 * M then K.lookUntil = now + rnd(1, 2.5) end
    if K.lookUntil and now >= K.lookUntil then K.sx, K.lookUntil = nil, nil end
    if not K.sx then
      relaxed = true
      for k = 1, 10 do
        local a, r = rnd(-PI, PI), rnd(4, 12) * M
        local x, z = K.lkX + cos(a) * r, K.lkZ + sin(a) * r
        if standable(x, z) then K.sx, K.sz = x, z break end
      end
      relaxed = false
      K.sx, K.sz = K.sx or K.lkX, K.sz or K.lkZ
    end
    if K.lookUntil then
      pose(c, K.A.look)
      K.holding = true
    else
      K.holding = nil
      go(c, K.sx, K.sz, WALK, K.A.walk)
      footfalls(c, 0.45)
    end
    if now >= K.growlAt then
      cry(c, pick(GROWLS), 0.7)
      K.growlAt = now + rnd(4, 7)
    end
    presence(clamp(1.1 - V.dist / (25 * M), 0.3, 0.7))
  end,
}

-- ---- test, loom ----

states.test = {
  limit = function() return sc(50, 18) end,
  next = "fade",
  stuck = 4,
  onStuck = function(c)
    if V.unseenFor > 0.5 and K.htx then
      local x, z = hiddenSpot(K.testR, K.testR + 3 * M, atan(K.htz - H.z, K.htx - H.x), 12)
      if x then place(c, x, z) end
    end
  end,
  enter = function(c)
    K.testAt = now
    K.testR = rnd(TEST_NEAR, TEST_FAR)
    K.side = rnd(-3, 3) * M
    K.holdSince, K.prompt, K.hopAt = nil, 0, 0
    K.echo = true
    if (V.dist > 35 * M or V.dist < 8 * M) and not V.seen then
      local x, z = hiddenSpot(26 * M, 32 * M, H.face + PI)
      if x then place(c, x, z) end
    end
  end,
  exit = function() K.echo = false end,
  run = function(c, dt)
    if V.seen then
      if V.d < 0.5 and V.dist < 24 * M then return set("loom", "he turned round") end
      if V.seenFor > 1.2 then                -- far, or at the edge of his view: it slips away (a stalk again)
        return set("slip", V.dist < 24 * M and "seen at the edge of his view" or "seen from afar")
      end
      pose(c, K.A.look)                        -- at the edge of his view: still, low
      presence(0.5)
      return
    end
    local why = K.prompt >= 1 and attackReady()      -- (not before its first warning: the step behind him)
    if why then
      K.attackAt = now
      return set("charge", why)
    end
    -- behind him (where he does not look), at its distance, a little to one side
    local bx, bz = -H.fx, -H.fz
    local tx, tz = H.x + bx * K.testR - bz * K.side, H.z + bz * K.testR + bx * K.side
    if not standable(tx, tz) then
      tx, tz = H.x + bx * K.testR + bz * K.side * 2, H.z + bz * K.testR - bx * K.side * 2
    end
    K.htx, K.htz = tx, tz
    -- far behind him (he walked on): up to 15-18 m behind him at once, where he cannot see it. (Not when he only
    -- turned: then it is near him and he may see it, as he should.)
    if V.dist > 20 * M and V.unseenFor > 1 and now >= K.hopAt then
      K.hopAt = now + 2
      local x, z = hiddenSpot(15 * M, 18 * M, H.face + PI, 20)
      if x then place(c, x, z) end
    end
    -- he turned: round him to his back, never across close by him (40 degrees of the circle at a time)
    local bc, bt = atan(c.z - H.z, c.x - H.x), atan(tz - H.z, tx - H.x)
    local turn = wrapPi(bt - bc)
    if abs(turn) > 0.7 then
      local b, r = bc + (turn > 0 and 0.7 or -0.7), max(K.testR, V.dist)
      tx, tz = H.x + cos(b) * r, H.z + sin(b) * r
    end
    local left = dist2(c.x, c.z, tx, tz)
    if left > 2.5 * M then
      K.holding = nil
      go(c, tx, tz, CRAWL, K.A.crawl or K.A.walk)
      K.holdSince = nil
    else
      pose(c, K.A.look)
      facing(c, 90)
      K.holding = true
      K.holdSince = K.holdSince or now
      local held = (now - K.holdSince) / max(nightPace, 0.4)  -- (its warnings come sooner on a short night)
      -- he does not turn: a step behind him, rustling, a breath, then it leaves (or attacks him)
      if K.prompt == 0 and held > 7 then
        K.prompt = 1
        echoStep(c, 0.7)
      elseif K.prompt == 1 and held > 13 then
        K.prompt = 2
        cry(c, pick(BUSH), 0.7)
      elseif K.prompt == 2 and held > 19 then
        K.prompt = 3
        cry(c, "nf_breath.wav", 0.9)
        ctx.addDread(0.1)
      elseif K.prompt == 3 and held > 25 then
        K.prompt = 4
        cry(c, pick(GROWLS), 0.9)
        ctx.addDread(0.12)
      elseif K.prompt == 4 and held > 31 then
        return set("fade", "he never turned")
      end
    end
    runEcho(c)
    presence(clamp(1.1 - V.dist / (25 * M), 0.3, 0.6))
  end,
}

states.loom = {
  limit = 4,
  next = "bolt",
  enter = function(c)
    c:face(H.x, H.z)
    K.unfolded = K.A.unfold == nil
    K.standUntil = K.unfolded and now + 0.9 or nil
    ctx.addDread(0.6)
    ctx.flinch(7)
    cry(c, "nf_clicks.wav", 1.0)
    cry(c, pick(GROWLS), 0.9)
    K.scareAt = now
    thought("loom", "RUN.", true)
  end,
  run = function(c)
    if V.aimed and K.unfolded then return set("bolt", "he aims at it") end
    if not K.unfolded then
      if pose(c, K.A.unfold) then
        K.unfolded, K.standUntil = true, now + 0.6
      end
    else
      pose(c, K.A.stand)
      if now >= K.standUntil then return set("bolt", "a heartbeat") end
    end
    presence(1)
  end,
}

-- ---- charge, kill ----

-- it reaches him: main.lua's death scene takes it over when there is one (ctx.claim: it drags him off and calls the
-- game's attack itself), else the game's attack now. true: he is taken (or bitten)
local function reach(c, force)
  if ctx.claim and V.dist < 4.5 * M and (force or V.dist < 3.5 * M) and ctx.claim(c) then
    set("claimed", "the death scene takes it")
    return false
  end
  return c:attackHunter(force)
end

-- claimed by the death scene: the scene moves and animates it; the brain does nothing at all
states.claimed = {run = function() end}

states.charge = {
  limit = 9,
  next = "bolt",
  enter = function(c, why)
    K.attackAt = now
    cry(c, pick(SNARLS), 0.95)
    ctx.addDread(0.35)
    thought("charge", "It's coming!", true)
    K.closest, K.closerAt, K.nearSince, K.biting = V.dist, now, nil, false
    K.echo = false
    K.goAt = now + 0.8                          -- the snarl first: then it comes
  end,
  run = function(c)
    if not H.alive then return set("kill", "he is dead") end
    if now < K.goAt then
      pose(c, K.A.stand, false)
      facing(c, 360)
      presence(0.7)
      return
    end
    if K.biting then
      -- its kill animation played and he lives (god mode): it lets go and runs
      if now - K.biteAt > 2.5 then
        c.anim = K.A.run
        return set("bolt", "he lived through it")
      end
      if K.A.kill then pose(c, K.A.kill, true) end
      return
    end
    run(c, H.x, H.z, CHARGE)
    if V.dist < 4.5 * M then                 -- within reach the game's attack; pressed against him, at once
      K.nearSince = V.dist < 3 * M and (K.nearSince or now) or nil
      if reach(c, K.nearSince ~= nil and now - K.nearSince > 0.8) then
        K.biting, K.biteAt = true, now
        log("charge: it reaches him")
      end
      if st ~= states.charge then return end      -- (claimed by the death scene)
    else
      K.nearSince = nil
    end
    if V.dist < K.closest - 1.5 * M then
      K.closest, K.closerAt = V.dist, now
    elseif now - K.closerAt > 3 then
      return set("bolt", "no closer")
    end
    presence(clamp(1.2 - V.dist / (30 * M), 0.6, 1))
  end,
}

states.kill = {
  enter = function(c)
    K.echo = false
    c.animSpeed = 1
  end,
  run = function(c)
    c:stockAI()                                -- the game's kill plays on (its death camera)
    presence(1)
  end,
}

-- ---- hurt (before dawn) ----

states.hurt = {
  limit = 1.5,
  next = "bolt",
  enter = function(c)
    K.anger = K.anger + 1
    K.healDue = true
    K.echo = false
    cry(c, pick(HURTS), 1.0)
    timer.after(0.5, function() local c2 = caller() if c2 then cry(c2, pick(SNARLS), 0.8) end end)
    timer.after(3, function() if active() and H.alive then thought("hit", "Did I hit it?") end end)
    ctx.addDread(0.15)
    K.flinched = K.A.flinch == nil
  end,
  run = function(c)
    if not K.flinched then
      if pose(c, K.A.flinch) then K.flinched = true end
    else
      pose(c, K.A.stand)
      if now - since > 0.35 then
        K.boltQuiet = quietFor() * 0.6
        return set("bolt", "it flees", true)
      end
    end
    presence(0.6)
  end,
}

-- ---- dawn: the last stand ----

states.dawn = {
  limit = 6,
  next = "come",
  enter = function(c)
    c.health = c.maxHealth                     -- whole again; from now on its health is real
    K.echo = false
  end,
  run = function(c)
    pose(c, K.A.stand)
    if V.seen then facing(c, 60) end
    presence(0.2)
  end,
}

local COME = {arrive = 0, speed = 2.3 * M}

states.come = {
  limit = 12,
  next = "roar",
  stuck = 3,
  onStuck = function(c) set("roar", "the way is blocked") end,
  enter = function(c)
    -- openly: out of the trees ahead of him, 40-55 m
    if V.dist > 60 * M or V.dist < 30 * M or not V.seen then
      local x, z = inView(40 * M, 55 * M, 0.15, 0.6)
      if not x then x, z = hiddenSpot(40 * M, 55 * M, H.face) end
      if x then place(c, x, z) end
    end
  end,
  run = function(c)
    pace(c, COME.speed, K.A.walk)
    c:walkTo(H.x, H.z, COME)
    footfalls(c, 0.6)
    if V.dist < 28 * M then return set("roar", "close enough") end
    presence(clamp(1.1 - V.dist / (50 * M), 0.2, 0.6))
  end,
}

states.roar = {
  limit = 4,
  next = "last",
  enter = function(c)
    c:face(H.x, H.z)
    ctx.addDread(0.4)
    cry(c, "nf_roar.wav", 1.0)
  end,
  run = function(c)
    if K.A.roar then
      if pose(c, K.A.roar) then return set("last", "roared") end
    else
      pose(c, K.A.stand)
      if now - since > 2.2 then return set("last", "roared") end
    end
    presence(0.7)
  end,
}

states.last = {
  limit = 15,
  next = "back",
  enter = function(c)
    K.closest, K.closerAt, K.nearSince, K.biting = V.dist, now, nil, false
    cry(c, pick(SNARLS), 1.0)
  end,
  run = function(c)
    if not H.alive then return set("kill", "he is dead") end
    if K.biting then
      if now - K.biteAt > 2.5 then
        c.anim = K.A.run
        return set("back", "he lived through it")
      end
      if K.A.kill then pose(c, K.A.kill, true) end
      return
    end
    run(c, H.x, H.z, CHARGE)
    if V.dist < 4.5 * M then
      K.nearSince = V.dist < 3 * M and (K.nearSince or now) or nil
      if reach(c, K.nearSince ~= nil and now - K.nearSince > 0.8) then K.biting, K.biteAt = true, now end
      if st ~= states.last then return end
    else
      K.nearSince = nil
    end
    if V.dist < K.closest - 1.5 * M then
      K.closest, K.closerAt = V.dist, now
    elseif now - K.closerAt > 4 then
      return set("back", "no closer")
    end
    presence(clamp(1.2 - V.dist / (30 * M), 0.6, 1))
  end,
}

-- it backs off to 20-26 m (and roars and comes again)
states.back = {
  limit = 5,
  next = "roar",
  enter = function(c)
    local a = atan(c.z - H.z, c.x - H.x) + rnd(-0.6, 0.6)
    local r = rnd(20, 26) * M
    K.tx, K.tz = H.x + cos(a) * r, H.z + sin(a) * r
    if not standable(K.tx, K.tz) then K.tx, K.tz = c:fleeFrom(H.x, H.z, r) end
  end,
  run = function(c)
    if run(c, K.tx, K.tz) < 3 * M or V.dist > 19 * M then return set("roar", "far enough") end
    presence(0.6)
  end,
}

states.stagger = {
  limit = 1,
  next = "last",
  enter = function(c)
    cry(c, pick(HURTS), 1.0)
    K.flinched = K.A.flinch == nil
  end,
  run = function(c)
    if not K.flinched then
      if pose(c, K.A.flinch) then K.flinched = true end
    else
      pose(c, K.A.stand)
      if now - since > 0.4 then return set("last", "on again") end
    end
    presence(0.8)
  end,
}

states.dead = {run = function() end}

-- ---------------------------------------------------------------------------------------------------------------
-- the brain: once a frame in place of its species' AI

local CLOSE = {charge = true, test = true, loom = true, last = true, roar = true, come = true, back = true,
               stagger = true, freeze = true, slip = true, stalk = true, search = true, peek = true, hide = true,
               glimpse = true, flash = true, mimic = true, shadow = true, fade = true, hurt = true, dawn = true}
local HUNTS = {stalk = true, test = true, freeze = true, slip = true, charge = true}

local function brain(c, dt)
  if c ~= K.c then return end                   -- a Caller of an earlier hunt (or a second one): not ours
  if state == "claimed" then                    -- the death scene moves and animates it now
    -- he lived (a mod cancelled his death): the scene gave it back, it runs
    if c.ai and player.alive() and not (ctx.scene and ctx.scene()) then set("bolt", "the scene let it go") end
    return
  end
  if not st then set("away", "start") end
  observe(c, dt)
  local p = night()
  local scene = ctx.scene and ctx.scene()
  if scene and CLOSE[state] then                -- a scene plays (the drop-off, the pickup): it backs off out of sight
    if V.seen or V.dist < 30 * M then set("bolt", "a scene plays") else vanish("a scene plays") end
  elseif not H.alive and state ~= "kill" then
    set("kill", "he is dead")
  elseif active() and p >= 1 and not DAWN[state] and state ~= "kill" and not scene then
    set("dawn", "first light")
  elseif H.hidden and HUNTS[state] then         -- he hides: it loses him (very close late in the night it may not)
    if V.dist < 4 * M and p >= ATTACK_FROM and (K.keptAt or 0) < H.hidAt and random() < 0.5 then
      K.keptAt = now
      log("he hid too close: it still has him")
    elseif (K.keptAt or 0) < H.hidAt then
      set("search", "he hid")
    end
  elseif H.hidden and state == "shadow" then
    vanish("his steps are gone: it lost him", quietFor() * 0.5)
  end
  if state == "claimed" then return end
  -- a hit (the hit / damage events): before dawn it flees; at dawn it staggers and comes on
  if K.shotAt > K.shotSeen then
    K.shotSeen = K.shotAt
    if DAWN[state] then
      if state == "last" or state == "come" or state == "roar" then set("stagger", "hit") end
    elseif state ~= "kill" and state ~= "hurt" then
      set("hurt", "hit")
    end
  end
  -- a shot at it that missed (it was in his crosshair): it goes (from behind its cover: back behind it)
  if K.missAt and CALM[state] and state ~= "away" then
    K.missAt = nil
    if state == "peek" then set("hide", "shot at")
    elseif state ~= "mimic" and state ~= "hide" then set("bolt", "shot at") end
  end
  K.missAt = nil
  if K.limit and now - since > K.limit then
    local n = st.next
    if type(n) == "function" then n = n() end
    set(n or "away", "time limit")
  end
  -- the watchdog: a moving state that gets nowhere
  if st.stuck then
    if K.holding or dist2(c.x, c.z, K.wdX, K.wdZ) > 2 * M then
      K.wdT, K.wdX, K.wdZ = now, c.x, c.z
    elseif now - K.wdT > st.stuck then
      K.wdT = now
      log("stuck in %s", state)
      if st.onStuck then st.onStuck(c) else set("bolt", "stuck") end
    end
  end
  st.run(c, dt)
  -- the game's own noticing stays quiet (its AI does not run; a fear time > 0 stops its sight and smell test)
  if state ~= "kill" and c.afraid < 3 then c.state, c.afraid = 0, 8 end
  -- it cannot die before dawn
  if not DAWN[state] and c.health < 1 then c.health = 1 end
end

-- ---------------------------------------------------------------------------------------------------------------
-- the Caller appears: one per hunt, placed by the brain; the animations of its model (or the stand-in's)

local function anims(c)
  local A = ai.anims(c) or {}
  local info = content.species(SPECIES)
  local base = info and info.ai
  local a = {walk = A.walk or 0, run = A.run or A.walk or 0, kill = A.kill, roar = A.roar}
  local look, call
  if base == "velociraptor" then                -- the stand-in: the raptor's spare animations
    look, a.standIn = 3, 2
  elseif base == "ceratosaurus" and c.animCount >= 9 then   -- the Caller's model: the Ceratosaurus slots
    look, call, a.roar = 2, 3, a.roar or 4
  else
    look = A.idle or (A.idles and A.idles[1])
  end
  local function find(name)
    local i = c:findAnim(name)
    return i
  end
  a.look = look
  a.stand = find("stand") or a.standIn or look
  a.stalk = find("stalk")
  a.unfold = find("unfold")
  a.tilt = find("tilt") or look
  a.mimic = find("mimic") or call or a.stand
  a.flinch = find("flinch")
  a.crawl = find("crawl")
  a.roar = find("roar") or a.roar
  return a
end

local function attach(c)
  K.c = c
  K.A = anims(c)
  local A = ai.anims(c) or {}
  local a = K.A
  K.stride = {}
  if a.stalk then                                          -- the Caller's model
    K.stride[a.walk], K.stride[a.run], K.stride[a.stalk] = STRIDE.walk * c.scale, STRIDE.run * c.scale,
                                                           STRIDE.stalk * c.scale
    if a.crawl then K.stride[a.crawl] = STRIDE.crawl * c.scale end
    K.height = HUNCHED * c.scale                           -- its sight lines: hunched (it is, mostly)
    K.tall = TALL * c.scale                                -- (standing, when it peeks)
  else
    K.stride[a.walk], K.stride[a.run] = (A.walkSpeed or 400) * c.scale, (A.runSpeed or 1200) * c.scale
    K.height = max(200, c.height)
    K.tall = K.height
  end
  V.dist = dist2(c.x, c.z, H.x, H.z)
  c.data.nightfall = true
  c.brain = brain
  state, st = nil, nil
  log("the Caller: anims %s, strides walk %.1f m/s, run %.1f m/s; %.1f m tall (the model: %.1f m)",
      (inspect(K.A, 1):gsub("%s+", " ")), K.stride[a.walk] / M, K.stride[a.run] / M, K.height / M, c.height / M)
end

local function spawnCaller()
  if not (active() and game.inHunt() and H.alive) or caller() then return end
  local x, z = awaySpot()
  local c = world.spawn(SPECIES, x, z)
  if not c then
    log("could not place the Caller at %.0f, %.0f", x, z)
    return
  end
  attach(c)
  set("away", "it is out there", sc(20, 2))
end

-- ---------------------------------------------------------------------------------------------------------------
-- events

local function frame()
  local dt = game.dt()
  if dt <= 0 or not active() or not game.inHunt() then return end
  now = now + dt
  local p = night()
  if K.lastP and p > K.lastP then
    local r = (p - K.lastP) / dt                      -- progress per second
    if not K.rate or r < K.rate * 4 then K.rate = K.rate and K.rate + (r - K.rate) * min(1, dt) or r end
    nightPace = clamp(1 / K.rate / 720, 1 / 6, 20 / 12)
  end
  K.lastP = p
  local wc = weather.current()
  if wc then fogEnd = wc.fogEnd end
  updateHunter(dt)
  if K.viewAt == nil or now >= K.viewAt then
    K.viewAt = now + 1
    measureView()
  end
  local c = caller()
  if c and V.seen and ctx.seen then                                  -- (V: the brain's own test of his sight)
    local l = sightLevel()
    ctx.seen(l)
    if debug and (l ~= K.seenLog or now - (K.seenLogAt or 0) > 1) then
      K.seenLog, K.seenLogAt = l, now
      log("he sees it: %.2f (%s, %.0f m)", l, tostring(state), V.dist / M)
    end
  end
  if not c then
    if K.c and K.c.valid and not K.c.alive then K.dead = true end   -- (its death event comes a frame later)
    if not K.dead and now >= K.spawnTry then             -- (killed at dawn: its body may be gone with the ship)
      K.spawnTry = now + 2
      spawnCaller()
    end
    return
  end
  ctx.near(K.near)
end

function stalker.setup(interface)
  ctx = interface

  on("frame", frame)

  on("hunt_start", function()
    reset()
    now = 0
    H.stepAt, H.reloadAt, H.lightOff, H.openAt = -1e9, -1e9, 0, -1e9
    if active() then K.spawnTry = 0.5 end         -- the next frames place it (once he stands on the map)
    K.lastP, K.rate = nil, nil
  end)

  on("hunt_end", function()
    reset()
  end)

  -- it cannot die before dawn: every hit leaves it at least 1 health (the hit event: the hunter's shots, a deadly
  -- spot too; the damage event: every source)
  on("hit", function(e)
    local c = caller()
    if not c or e.creature ~= c then return end
    if not (active() and night() >= 1) and e.damage > c.health - 1 then e.damage = max(0, c.health - 1) end
    K.shotAt = now
  end)
  on("damage", function(e)
    local c = caller()
    if not c or e.creature ~= c then return end
    if not (active() and night() >= 1) and e.amount > c.health - 1 then e.amount = max(0, c.health - 1) end
    if e.source == "hunter" then K.shotAt = now end
  end)

  -- a shot that missed it while it was in his crosshair
  on("shot", function()
    H.shotAt = now
    if caller() and V.seen and V.d and V.d < 0.15 then K.missAt = now end
  end)

  on("reload", function() H.reloadAt = now end)

  -- his decoy call (main.lua refuses it on Nightfall: cancelled, there is nothing to answer): answered from where it
  -- is, 3-6 s later (its throat swells), and it comes to him
  on("call", function(e)
    local c = caller()
    if e.cancelled then return end                   -- main.lua refuses the call on Nightfall: nothing to answer
    if not (c and active()) or not CALM[state] or night() < 0.03 or now < K.answerUntil then return end
    local files = callFiles(e.species)
    if not files then return end
    K.answerUntil = now + 10                         -- one answer to a burst of calls
    timer.after(rnd(3, 6), function()
      local c2 = caller()
      if not (c2 and active() and CALM[state]) or V.seen then return end
      cry(c2, files[1], 0.85)
      K.mimicUntil = now + 2.5
      log("it answers his call (%s) from %.0f m", files[1], V.dist / M)
      if state == "away" then K.quiet = min(K.quiet, 8) end
      K.answered = K.answered + 1
      if K.answered == 1 then
        timer.after(6, function()
          if active() and H.alive then
            ctx.radio("Stop using the call, hunter. Something out there is answering you.", 7)
          end
        end)
      end
    end)
  end)

  -- lightning (a storm's): once it shows itself (the last stage) it may stand in the flash; otherwise the flash must
  -- not show it where it waits or makes its sounds: out of the way first (the event comes before the flash)
  on("lightning", function(e)
    local c = caller()
    if not (c and active()) or e.scripted then return end
    local p = night()
    if state == "away" and stage() == 4 and p < 0.85 and now - K.flashAt > FLASH_GAP and random() < 0.6
       and H.alive then
      K.last = "flash"
      set("flash", "lightning", "storm")
    elseif V.d and not V.blocked then
      if state == "away" then
        local x, z = awaySpot()
        place(c, x, z)
      elseif state == "mimic" and K.unseen or state == "shadow" then
        vanish("the lightning would show it", quietFor() * 0.5)
      end
    end
  end)

  on("kill", function(e)
    if K.c and e.creature == K.c then K.dead = true end
  end)

  on("player_death", function(e)
    if caller() and e.killer and e.killer == K.c then log("it killed him") end
  end)

  on("death", function(e)
    if K.c and e.creature == K.c then
      log("the Caller is dead (%s)", tostring(e.cause))
      if K.c.valid then cry(K.c, "nf_death.wav", 1.0) end
      if events.has("nightfall:caller") then
        events.emit("nightfall:caller", {creature = K.c, from = state, to = "dead", why = tostring(e.cause),
                                         distance = V.dist, progress = night()})
      end
      state, st, K.dead = "dead", states.dead, true
      if active() and night() >= 1 then
        timer.after(5, function()
          if active() and H.alive then ctx.radio("Whatever it was, it's down. Hold your position, hunter.", 7) end
        end)
      end
    end
  end)

  on("nightfall:debug", function(e) debug = e.on ~= false end)

  -- tests and recordings: an episode now (from away)
  on("nightfall:episode", function(e)
    if not (caller() and active()) then return end
    if state ~= "away" then set("away", "for an episode", 0) end
    start(e.kind or "glimpse", "asked for")
  end)

  -- the scripts were reloaded during a Nightfall hunt: the Caller that is out there gets its brain again
  if game.inHunt() and content.currentMap() == "nightfall" then
    local c = world.nearest(SPECIES)
    if c then
      readHunter()
      attach(c)
      set("away", "the scripts reloaded", 15)
    end
  end
end

return stalker

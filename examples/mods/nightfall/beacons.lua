-- Nightfall: the radio beacons. The survey team set up four beacons around the landing zone before it went silent;
-- the pickup can only find him at dawn if all of them are on. main.lua requires this module and calls beacons.setup.
--
-- Each night they stand somewhere else, on dry, walkable ground, each with a carcass beside it: the first 20-30 m
-- ahead of him at the drop-off (he learns on it), the other three 110-220 m around the landing zone and apart from each
-- other. He finds them in the dark by their light (a red blink on top of the pole and a faint red signal beam up into
-- the clouds, pulsing with each beep; hills hide them) and, close, their soft beep (heard from about 70 m); lost, he
-- thinks of which way the nearest one should be. E (a phone: USE) at a beacon starts switching it on: 4 s of radio
-- static, and walking away breaks it off (main.lua tells the Caller's brain: a vulnerable moment). Each beacon has the
-- survey team's log on it, one entry each; the last brings the radio's all-clear.

local M = {}
local ctx

local COUNT = 4                                               -- the first by the drop-off, three out in the dark
local NEAR_MIN, NEAR_MAX = 20 * 128, 30 * 128                 -- the first: this far ahead of him at the drop-off
local MIN_D, MAX_D, APART = 110 * 128, 220 * 128, 70 * 128   -- the others: from the landing zone; between beacons
local REACH, BREAK = 3.5 * 128, 2 * 128                       -- close enough to use it; walking away this far breaks it off
local WORK = 4                                                -- seconds to switch one on
local POLE = 190                                              -- the light's height above the ground
local BEAM, BEAM_SEGS, BEAM_SEEN = 60 * 128, 8, 320 * 128     -- its signal beam: how high, in parts, seen from

-- the survey team's notes: a page on the ground by each beacon. Read in the order he finds them, they tell what
-- happened to the team; after some of them he thinks of what he read
local NOTES = {
  {"DAY 1", "We set the beacons out around the landing zone before dark, like the manual says. Four of them, one "
    .. "right by the clearing so the pilot can't miss it.\n\nThe ship left and the jungle went quiet. Not calm. Quiet. "
    .. "No birds, no frogs, nothing, like everything out there was holding its breath.\n\nRuiz says it's the storm "
    .. "coming. Okafor didn't say anything."},
  {"DAY 2", "Footsteps around the camp last night. Slow, heavy, on two legs. They stopped every time we stopped."
    .. "\n\nIn the morning there were no tracks. Just the grass pressed flat in a ring around the tents, like something "
    .. "had walked around us all night.\n\nOkafor thinks it's a big cat. Cats don't walk on two legs."},
  {"DAY 3", "Ruiz heard me calling his name from the trees, so he went to look. I was in my tent the whole time. I "
    .. "never said a word.\n\nHe came back white. He said it was my voice, but wrong, like someone who had only ever "
    .. "heard me through a wall.\n\nOkafor wants the ship back early. The radio's been nothing but static since noon."},
  {"DAY 4", "Ruiz is gone. Okafor went after him and didn't come back.\n\nI've seen it now. It stands behind the "
    .. "trees and watches, taller than a man, pale as a root. It pulls back when you look at it. But every time, it's "
    .. "a little closer.\n\nIf you're reading this, the beacons still work. Switch them on. Don't stop looking. "
    .. "Don't wait for me."},
}
local AFTER = {[2] = "On two legs...", [3] = "If something calls my name out here... don't answer.",
               [4] = "Don't stop looking."}
local NOTE_REACH = 2.2 * 128                                  -- close enough to pick a note up
local NOTE_W, NOTE_L = 19, 25                                 -- half its width and length (a page, 0.3 x 0.4 m)
local CARCASSES = {"gallimimus", "moschops", "dimetrodon", "moschops"}
local BEEP_EVERY, BEEP_VOLUME, BEEP_RANGE = 3.5, 0.45, 70 * 128   -- a soft blip, heard close (the beam is for far)
local WORDS = {"one", "two", "three", "four", "five"}

local beacons, working, workT, done = {}, nil, 0, 0
local reading, read = nil, 0                                  -- the note he is reading ({n, at, x, z}); how many read
local seenAt, hintAt = 0, 0                                   -- when a beacon's light was last in sight; the last hint
local traceNext = 1                                           -- whose beam is traced again this frame

local function dist(x1, z1, x2, z2) return math.sqrt((x1 - x2) ^ 2 + (z1 - z2) ^ 2) end

-- dry, not too steep ground
local function goodGround(x, z)
  if world.water(x, z) then return false end
  local g = world.ground(x, z)
  for _, o in ipairs({{300, 0}, {-300, 0}, {0, 300}, {0, -300}}) do
    if world.water(x + o[1], z + o[2]) or math.abs(world.ground(x + o[1], z + o[2]) - g) > 220 then return false end
  end
  return true
end

local function place(lx, lz, facing)
  beacons = {}
  local turn = math.random() * 360
  for i = 1, COUNT do
    local spot
    for try = 1, 60 do
      local yaw, d
      if i == 1 then                           -- the first: just ahead of him at the drop-off (he learns on it)
        yaw = facing + 5 + (math.random() - 0.5) * (30 + try * 5)
        d = NEAR_MIN + math.random() * (NEAR_MAX - NEAR_MIN)
      else                                     -- the others around the landing zone, a third of the circle each
        yaw = turn + (i - 2) * 120 + (math.random() - 0.5) * 70
        d = MIN_D + math.random() * (MAX_D - MIN_D)
      end
      local fx, fz = math.forward(yaw)
      local x, z = lx + fx * d, lz + fz * d
      local apart = true
      for _, b in ipairs(beacons) do
        if dist(x, z, b.x, b.z) < APART then apart = false end
      end
      if apart and goodGround(x, z) then spot = {x = x, z = z} break end
    end
    if spot then
      spot.on, spot.beepAt = false, timer.now() + i * 1.1
      beacons[#beacons + 1] = spot
      -- the survey team's luck, or what was left of it
      local body = world.spawn(CARCASSES[i], spot.x + 260, spot.z - 180)
      if body then body:kill() end
      spot.i = i
      -- and a page of their notes, dropped a few steps away (on dry, level ground, away from the carcass)
      local g = world.ground(spot.x, spot.z)
      for _ = 1, 16 do
        local fx, fz = math.forward(150 + math.random() * 160)
        local r = 200 + math.random() * 120
        spot.nx, spot.nz = spot.x + fx * r, spot.z + fz * r
        local ng = world.ground(spot.nx, spot.nz)
        local level = math.abs(ng - g) < 60
        for _, o in ipairs({{40, 0}, {-40, 0}, {0, 40}, {0, -40}}) do
          if math.abs(world.ground(spot.nx + o[1], spot.nz + o[2]) - ng) > 12 then level = false end
        end
        if level and not world.water(spot.nx, spot.nz) then break end
      end
      spot.nyaw, spot.taken = math.random() * 360, false
    end
  end
  print(("Nightfall: %d beacons, %s"):format(#beacons, table.concat((function()
    local t = {}
    for _, b in ipairs(beacons) do t[#t + 1] = ("%.0f m"):format(dist(lx, lz, b.x, b.z) / 128) end
    return t
  end)(), ", ")))
end

-- which way a point is from where he looks
local function where(x, z)
  local px, _, pz = player.pos()
  local turn = ((math.yaw(px, pz, x, z) - player.yaw() + 540) % 360) - 180
  return math.abs(turn) < 45 and "ahead of me" or math.abs(turn) > 135 and "behind me"
    or turn > 0 and "off to my right" or "off to my left"
end

local function howFar(d)
  local m = d / 128
  return m > 120 and ", a long way off" or m > 60 and ", not too far" or ", close"
end

local function nearest()
  local x, _, z = player.pos()
  local best, bd
  for _, b in ipairs(beacons) do
    local d = dist(x, z, b.x, b.z)
    if not b.on and (not bd or d < bd) then best, bd = b, d end
  end
  return best, bd
end

-- the page within his reach, if any (the closest not yet taken)
local function noteHere()
  local x, _, z = player.pos()
  local best, bd
  for _, b in ipairs(beacons) do
    local d = b.nx and not b.taken and dist(x, z, b.nx, b.nz)
    if d and d <= NOTE_REACH and (not bd or d < bd) then best, bd = b, d end
  end
  return best
end

local function openNote(b)
  b.taken, read = true, read + 1
  local x, _, z = player.pos()
  reading = {n = math.min(read, #NOTES), at = timer.now(), x = x, z = z}
  sound.play("nf_paper.wav", 0.8)
end

local function closeNote()
  if not reading then return end
  local n = reading.n
  reading = nil
  sound.play("nf_paper_down.wav", 0.7)
  if AFTER[n] then timer.after(1.2, function() if ctx.active() and player.alive() then ctx.think(AFTER[n]) end end) end
end

-- the text in lines no wider than `width` (paragraphs at "\n\n")
local function wrap(text, size, width)
  local lines = {}
  for para in (text .. "\n\n"):gmatch("(.-)\n\n") do
    local line = ""
    for word in para:gmatch("%S+") do
      local try = line == "" and word or line .. " " .. word
      if line ~= "" and draw.textSize(try, size) > width then
        lines[#lines + 1] = line
        line = word
      else
        line = try
      end
    end
    lines[#lines + 1] = line
    lines[#lines + 1] = ""
  end
  lines[#lines] = nil
  return lines
end

-- a page on the ground: a pale sheet with lines of writing, drawn where it lies (hidden behind hills and bushes;
-- brighter in the flashlight)
local function drawPage(b, ex, ey, ez)
  local d = dist(ex, ez, b.nx, b.nz)
  if d > 30 * 128 then return end
  local g = world.ground(b.nx, b.nz)
  local hit, hx, _, hz = world.trace(ex, ey, ez, b.nx, g + 8, b.nz)
  if hit == "object" or hit == "terrain" and dist(hx, hz, b.nx, b.nz) > 100 then return end   -- (not its own ground)
  local fx, fz = math.forward(b.nyaw)
  local function at(u, v)                                     -- across, along the page (-1 .. 1)
    local x, z = b.nx + fz * NOTE_W * u + fx * NOTE_L * v, b.nz - fx * NOTE_W * u + fz * NOTE_L * v
    return game.project(x, world.ground(x, z) + 4, z)
  end
  local x1, y1 = at(-1, -1)
  local x2, y2 = at(1, -1)
  local x3, y3 = at(1, 1)
  local x4, y4 = at(-1, 1)
  if not (x1 and x2 and x3 and x4) then return end
  local k = math.min(1, 1.3 - d / (30 * 128)) * ((ctx.lightOn and ctx.lightOn() and d < 18 * 128) and 1 or 0.55)
  local paper = ("#cfc8b0%02x"):format(math.floor(210 * k))
  draw.fillTriangle(x1, y1, x2, y2, x3, y3, paper)
  draw.fillTriangle(x1, y1, x3, y3, x4, y4, paper)
  for j = 1, 5 do                                             -- the writing
    local v = -0.65 + j * 0.24
    local ax, ay = at(-0.7, v)
    local bx, by = at(j == 5 and 0.1 or 0.7, v)
    if ax and bx then draw.line(ax, ay, bx, by, ("#3a3428%02x"):format(math.floor(150 * k)), 1) end
  end
end

-- the page he reads, over the picture (the game goes on around him)
local function drawReading(w, h)
  local a = math.min(1, (timer.now() - reading.at) / 0.25)
  local note = NOTES[reading.n]
  if not reading.lines then                                   -- laid out once: smaller on a small screen
    local size, lh, pw = 17, 25, math.min(540, w - 32)
    local lines = wrap(note[2], size, pw - 64)
    if 112 + #lines * lh > h - 24 then
      size, lh, pw = 13, 18, math.min(640, w - 24)
      lines = wrap(note[2], size, pw - 48)
    end
    reading.lines, reading.size, reading.lh, reading.pw = lines, size, lh, pw
  end
  local lines, size, lh, pw = reading.lines, reading.size, reading.lh, reading.pw
  local ph = 104 + #lines * lh
  local px, py = (w - pw) / 2, math.max(8, (h - ph) / 2)
  local pad = pw > 560 and 24 or 32
  local function c(rgb, alpha) return ("%s%02x"):format(rgb, math.floor(alpha * a)) end
  draw.fillRect(0, 0, w, h, c("#000000", 150))
  draw.fillRect(px + 5, py + 7, pw, ph, c("#000000", 110), 3)
  draw.fillRect(px, py, pw, ph, c("#cdc4a8", 250), 3)
  draw.rect(px, py, pw, ph, c("#8f866c", 255), 1, 3)
  draw.text(px + pad, py + 24, note[1], c("#2b261d", 255), size + 3)
  for i, line in ipairs(lines) do draw.text(px + pad, py + 58 + (i - 1) * lh, line, c("#2b261d", 240), size) end
  draw.text(px + pw / 2, py + ph - 32, game.platform() == "android" and "USE: put it down" or "E: put it down",
    c("#5a5244", 230), size - 3, "center")
end

local function finish(b)
  b.on, working = true, nil
  done = done + 1
  sound.play("nf_beep.wav", 0.6)
  if done == #beacons then
    timer.after(5, function()
      ctx.radio("All the beacons are up, hunter. The ship can find you now. "
        .. (ctx.dawn() and "Get to the landing zone." or "Be at the landing zone at dawn."), 8)
    end)
  else
    local n = done
    timer.after(4, function() ctx.radio(("Beacon %d is up. %d to go."):format(n, #beacons - n), 5) end)
    if done == 1 then                             -- the first one done: the rest are out in the dark
      timer.after(10, function()
        if not (ctx.active() and player.alive()) then return end
        ctx.think("That's one. The others will be further out... look for their light.")
        local nb, nd = nearest()
        if nb then ctx.think("The next one should be " .. where(nb.x, nb.z) .. howFar(nd) .. ".") end
        hintAt = timer.now()
      end)
    end
  end
end

function M.setup(c)
  ctx = c

  if ctx.active() then                            -- the scripts were reloaded during a Nightfall hunt
    local saved = ctx.saved and ctx.saved()
    if type(saved) == "table" and #saved > 0 then
      for _, s in ipairs(saved) do
        beacons[#beacons + 1] = {x = s.x, z = s.z, on = s.on, i = s.i, beepAt = timer.now() + #beacons + 1,
                                 nx = s.nx, nz = s.nz, nyaw = s.nyaw, taken = s.taken}
        if s.on then done = done + 1 end
        if s.taken then read = read + 1 end
      end
    else
      local lx, lz = ctx.lz()
      place(lx, lz, player.yaw())
    end
    seenAt, hintAt = timer.now(), timer.now()
  end

  on("hunt_start", function()
    beacons, working, done, reading, read = {}, nil, 0, nil, 0
    seenAt, hintAt = timer.now() + 30, timer.now() + 30
    if not ctx.active() then return end
    timer.after(0.5, function()
      if not ctx.active() then return end
      local lx, lz = ctx.lz()
      place(lx, lz, player.yaw())                 -- (the drop-off's view ends about the way he faces now)
      -- the briefing, once the drop-off is over; then he thinks of the first one (unless it is on already)
      timer.after(14, function()
        if not (ctx.active() and player.alive()) then return end
        ctx.radio(("The survey team left %s radio beacons around the landing zone, one right by the drop-off. "
          .. "Switch them all on, or the ship won't find you."):format(WORDS[#beacons] or #beacons), 10)
        timer.after(8, function()
          if not (ctx.active() and player.alive()) or done > 0 then return end
          ctx.think("There's one close. Look for the red light, listen for the beep.")
          local b, d = nearest()
          if b then ctx.think("It should be " .. where(b.x, b.z) .. howFar(d) .. ".") end
          hintAt = timer.now()
        end)
      end)
    end)
  end)

  -- E on a PC; a phone gets a USE button during a Nightfall hunt
  local function use()
    if ctx.locked() then return false end
    if reading then closeNote() return true end   -- he puts it down
    local note = not working and noteHere()
    if note then openNote(note) return true end
    if working then
      working = nil                               -- he breaks it off himself
      return true
    end
    local b, d = nearest()
    if b and d <= REACH then
      working, workT = b, 0
      sound.play("nf_static.wav", 0.7)
      return true
    end
    return false                                  -- nothing here: the game gets the key
  end
  keys.bind("E", function()
    if not ctx.active() then return false end
    if not use() then return false end
  end)
  -- the USE button: during a Nightfall hunt, only while there is something to use (a page, a beacon within reach, a
  -- page in his hands, a beacon being switched on), not while a scene plays
  local useButton
  local function showUse(on)
    if on and not useButton then useButton = touch.button({label = "USE", onTap = use})
    elseif not on and useButton then touch.remove(useButton) useButton = nil end
  end
  local function usable()
    if reading or working or noteHere() then return true end
    local b, d = nearest()
    return b ~= nil and d <= REACH
  end
  on("hunt_end", function() showUse(false) end)

  on("frame", function(e)
    showUse(ctx.active() and not ctx.locked() and touch.available() and player.alive() and usable())
    if not ctx.active() or #beacons == 0 or not player.alive() then return end
    local now = timer.now()
    local x, _, z = player.pos()
    -- the beeps, at each beacon still off (it carries about 160 m)
    for _, b in ipairs(beacons) do
      if not b.on and now >= b.beepAt then
        sound.playAt("nf_beep.wav", b.x, world.ground(b.x, b.z) + POLE, b.z, BEEP_VOLUME, BEEP_RANGE)
        b.beepAt, b.beepedAt = now + BEEP_EVERY, now
      end
    end
    -- lost: no beacon light in sight for a while, he thinks of where the nearest one should be
    local nb, nd = nearest()
    if nb and nd > 40 * 128 and now - seenAt > 25 and now - hintAt > 30 and not ctx.locked() then
      ctx.think("The nearest beacon should be " .. where(nb.x, nb.z) .. howFar(nd) .. "...")
      hintAt = now
    end
    -- reading: walking off or a scene puts it down
    if reading and (dist(x, z, reading.x, reading.z) > 1.5 * 128 or ctx.locked()) then closeNote() end
    -- switching one on
    if working then
      if dist(x, z, working.x, working.z) > REACH + BREAK or ctx.locked() then
        working = nil
        ctx.think("Not now...")
      else
        workT = workT + e.dt
        if workT >= WORK then finish(working) end
      end
    end
  end)

  -- in the world (the pages, the beams, the lights): under the HUD, his thoughts and the radio (before main.lua's draw)
  on("draw", function()
    if not ctx.active() or #beacons == 0 or ctx.locked() or not player.alive() then return end
    local now = timer.now()
    local ex, ey, ez = player.eye()
    local rx, rz = math.forward(player.yaw() + 90)            -- across the view: how wide a metre is there
    for _, b in ipairs(beacons) do
      if b.nx and not b.taken then drawPage(b, ex, ey, ez) end
    end
    for i, b in ipairs(beacons) do
      local gy = world.ground(b.x, b.z) + POLE
      local sx, sy = game.project(b.x, gy, b.z)
      local d = dist(ex, ez, b.x, b.z)
      -- its signal beam, up into the clouds: brightest at each beep, fading as it rises; hills hide parts of it
      -- (one beacon's beam is traced again each frame)
      if not b.on and d < BEAM_SEEN then
        if not b.beam or i == traceNext then
          b.beam = {}
          for s = 0, BEAM_SEGS do                -- hidden behind a hill, dim through trees and bushes
            local hit = world.trace(ex, ey, ez, b.x, gy + BEAM * s / BEAM_SEGS, b.z)
            b.beam[s] = hit == "terrain" and 0 or hit == "object" and 0.6 or 1
          end
        end
        local px = sx and game.project(b.x + rx * 128, gy, b.z + rz * 128)
        local perM = px and math.abs(px - sx) or 1
        local pulse = (0.4 + 0.6 * math.exp(-(now - (b.beepedAt or 0)) * 1.4))
          * math.min(1, 1.25 - d / BEAM_SEEN)
        local x1, y1 = sx, sy
        for s = 1, BEAM_SEGS do
          local x2, y2 = game.project(b.x, gy + BEAM * s / BEAM_SEGS, b.z)
          local through = x1 and x2 and math.min(b.beam[s - 1], b.beam[s]) or 0
          if through > 0 then
            local a = pulse * through * (1 - (s - 1) / BEAM_SEGS) ^ 1.3
            draw.line(x1, y1, x2, y2, ("#ff2818%02x"):format(math.floor(60 * a)), math.max(7, math.min(36, perM * 1.6)))
            draw.line(x1, y1, x2, y2, ("#ff5038%02x"):format(math.floor(170 * a)), math.max(2, math.min(8, perM * 0.35)))
            seenAt = now
          end
          x1, y1 = x2, y2
        end
      end
      local hit = sx and d < 260 * 128 and world.trace(ex, ey, ez, b.x, gy, b.z)
      if sx and d < 260 * 128 and hit ~= "terrain" then          -- hills hide it; through leaves it glimmers
        local k = hit == "object" and 0.45 or 1
        local r = math.max(2.5, math.min(9, 9 * 3000 / math.max(d, 1)))
        local function a(v) return string.format("%02x", math.floor(v * k)) end
        if b.on then                                -- on: a steady, dim green
          draw.fillCircle(sx, sy, r * 0.7, "#40ff60" .. a(150))
        elseif (now + b.x * 0.0001) % 1.4 < 0.22 then   -- off: a red blink with a glow round it
          draw.fillCircle(sx, sy, r * 3, "#ff3020" .. a(40))
          draw.fillCircle(sx, sy, r, "#ff4030" .. a(235))
          if not b.on then seenAt = now end
        end
      end
    end
    traceNext = traceNext % #beacons + 1
  end, 10)

  -- at a beacon: what to do, and the work's progress; a page he reads (over everything)
  on("draw", function()
    if not ctx.active() or #beacons == 0 or ctx.locked() or not player.alive() then return end
    local w, h = ctx.screen()
    if reading then return drawReading(w, h) end
    local b, d = nearest()
    local phone = game.platform() == "android"
    if working then
      local y = h * 0.62
      draw.text(w / 2, y - 26, "Switching on the beacon...", "#d8d4c8d0", 16, "center")
      draw.fillRect(w / 2 - 80, y, 160, 6, "#00000090", 2)
      draw.fillRect(w / 2 - 80, y, 160 * math.min(1, workT / WORK), 6, "#d8c890e0", 2)
    elseif noteHere() then
      draw.text(w / 2, h * 0.62 - 26, phone and "USE: pick up the page" or "E: pick up the page", "#d8d4c8c0", 16, "center")
    elseif b and d <= REACH then
      draw.text(w / 2, h * 0.62 - 26, phone and "USE: switch on the beacon" or "E: switch on the beacon", "#d8d4c8c0",
        16, "center")
    end
  end)
end

function M.done() return #beacons > 0 and done >= #beacons end
function M.count() return done, #beacons end                  -- switched on, of how many
function M.state()                                            -- for main.lua's save (a reload keeps them)
  local t = {}
  for _, b in ipairs(beacons) do
    t[#t + 1] = {x = b.x, z = b.z, on = b.on, i = b.i, nx = b.nx, nz = b.nz, nyaw = b.nyaw, taken = b.taken}
  end
  return t
end
function M.busy() return working ~= nil or reading ~= nil end   -- head down over a beacon or a page

return M

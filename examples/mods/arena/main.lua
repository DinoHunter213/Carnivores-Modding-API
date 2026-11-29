-- Dino Arena: team fights between dinosaurs (Ice Age: its animals), made only with the modding API.
-- F7 in a hunt (or the Arena tab of the mod menu) starts a match with the current setup.

local TEAM = { { name = "RED", color = "#ff4a3a", tint = { 1, 0.35, 0.3, 0.75 } },
               { name = "BLUE", color = "#4a8cff", tint = { 0.35, 0.55, 1, 0.75 } } }

-- per game (game.id()): the first hunt species' type (the dinosaurs 16-33, Ice Age's animals 116-130) and the
-- default match
local GAMES = {
  dinohunter = { firstType = 16, red = "velociraptor", blue = "allosaurus" },
  iceage = { firstType = 116, red = "wolf", blue = "bear" },
}
local G = GAMES[game.id()]

local speciesIds, speciesNames = {}, {}
for _, s in ipairs(world.species()) do
  if s.type >= G.firstType then speciesIds[#speciesIds + 1] = s.id; speciesNames[#speciesNames + 1] = s.name end
end
local function speciesIndex(id) for i, v in ipairs(speciesIds) do if v == id then return i end end return 1 end

local setup = { speciesIndex(G.red), speciesIndex(G.blue) }   -- red / blue species
local counts = { 4, 2 }
local handicap = { 100, 100 }                                                -- damage in percent
local options = { zone = true, hazards = true, killcam = true, director = true, tournament = false }
local bet = { team = 1, amount = 100 }

local stats = mod.load() or { species = {} }
local arena = nil  -- the running match

local function record(id, won)
  local s = stats.species[id] or { wins = 0, games = 0 }
  s.games = s.games + 1
  if won then s.wins = s.wins + 1 end
  stats.species[id] = s
end

local function fighters(team)
  local out = {}
  for _, c in ipairs(arena.fighters) do
    if c.valid and c.alive and (not team or c.team == team) then out[#out + 1] = c end
  end
  return out
end

local function stop()
  if not arena then return end
  world.fights(false)
  camera.follow(nil)
  game.timeScale(1)
  arena = nil
end

local function start(redSpecies, redCount, blueSpecies, blueCount)
  if not game.inHunt() then game.message("Start a hunt first") return end
  stop()
  world.removeAll(); world.clearBodies(); world.fights(false)
  world.invisible(true); world.god(true)
  local cx, _, cz = world.inFront(5000)
  local dx, dz = player.forward()
  arena = { x = cx, z = cz, fighters = {}, phase = "setup", t = 0, zone = 7000, hazards = {}, nextHazard = 12,
            pens = { { x = cx - dz * 1800, z = cz + dx * 1800 }, { x = cx + dz * 1800, z = cz - dx * 1800 } },
            species = { redSpecies, blueSpecies }, bet = nil }
  for team = 1, 2 do
    local pen = arena.pens[team]
    for i = 1, team == 1 and redCount or blueCount do
      local c = world.spawn(arena.species[team], pen.x + math.random(-500, 500), pen.z + math.random(-500, 500))
      if c then
        c.team, c.tint = team, TEAM[team].tint
        arena.fighters[#arena.fighters + 1] = c
      end
    end
  end
  if bet.amount > 0 and player.credits() >= bet.amount then
    player.addCredits(-bet.amount)
    arena.bet = { team = bet.team, amount = bet.amount }
  end
  camera.follow(arena.fighters[1], 3500)
  game.message("Arena: " .. redCount .. " x " .. redSpecies .. " vs " .. blueCount .. " x " .. blueSpecies, 5)
end

local function startFromSetup()
  start(speciesIds[setup[1]], counts[1], speciesIds[setup[2]], counts[2])
end

local function randomDuel()
  local a, b = speciesIds[math.random(#speciesIds)], speciesIds[math.random(#speciesIds)]
  start(a, 1, b, 1)
end

keys.bind("F7", startFromSetup)

-- pens: until the release, nobody leaves its pen
on("creature_after_ai", function(e)
  if not arena or arena.phase == "fight" or arena.phase == "over" then return end
  local c = e.creature
  if c.team ~= 1 and c.team ~= 2 then return end
  local pen = arena.pens[c.team]
  local d = c:distanceTo(pen.x, pen.z)
  if d > 700 then
    c.x = pen.x + (c.x - pen.x) * 700 / d
    c.z = pen.z + (c.z - pen.z) * 700 / d
  end
end)

-- handicaps
on("creature_damage", function(e)
  if arena and e.attacker and (e.attacker.team == 1 or e.attacker.team == 2) then
    e.damage = e.damage * handicap[e.attacker.team] / 100
  end
end)

-- kill cam: slow motion on the winner of a duel
on("kill", function(e)
  if not arena or arena.phase ~= "fight" or not options.killcam then return end
  if e.killer and e.killer.valid then
    camera.follow(e.killer, 2200)
    game.timeScale(0.3)
    arena.killcamUntil = timer.now() + 1.2
  end
end)

local function finish(winner)
  arena.phase, arena.t = "over", 0
  arena.winner = winner
  world.fights(false)
  for team = 1, 2 do record(arena.species[team], winner == team) end
  mod.save(stats)
  if arena.bet then
    if arena.bet.team == winner then
      player.addCredits(arena.bet.amount * 2)
      game.message("You won the bet: +" .. arena.bet.amount * 2 .. " credits", 6, "yellow")
    else
      game.message("You lost the bet", 4, "gray")
    end
  end
end

on("frame", function(e)
  if not arena then return end
  if not game.inHunt() then arena = nil return end
  local dt = e.dt
  arena.t = arena.t + dt
  if arena.killcamUntil and timer.now() > arena.killcamUntil then game.timeScale(1); arena.killcamUntil = nil end

  if arena.phase == "setup" and arena.t > 3 then
    arena.phase, arena.t = "countdown", 0
  elseif arena.phase == "countdown" and arena.t > 3 then
    arena.phase, arena.t = "fight", 0
    world.fights(true)
    game.message("FIGHT!", 2, "orange")
  elseif arena.phase == "fight" then
    local red, blue = #fighters(1), #fighters(2)
    if red == 0 or blue == 0 then finish(red > 0 and 1 or (blue > 0 and 2 or 0)) return end
    if options.zone then  -- the zone shrinks; outside it, creatures lose health
      arena.zone = math.max(1500, arena.zone - 60 * dt)
      for _, c in ipairs(fighters()) do
        if c:distanceTo(arena.x, arena.z) > arena.zone then c.health = math.max(0, c.health - c.maxHealth * 0.08 * dt) end
      end
    end
    if options.hazards and arena.t > arena.nextHazard then  -- a strike: marked first, then it hits
      local a, r = math.random() * 360, math.random() * arena.zone * 0.7
      local hx, hz = math.forward(a)
      arena.hazards[#arena.hazards + 1] = { x = arena.x + hx * r, z = arena.z + hz * r, at = arena.t + 2 }
      arena.nextHazard = arena.t + 8 + math.random() * 6
    end
    for i = #arena.hazards, 1, -1 do
      local h = arena.hazards[i]
      if arena.t >= h.at then
        for _, c in ipairs(fighters()) do
          if c:distanceTo(h.x, h.z) < 600 then c.health = math.max(0, c.health - c.maxHealth * 0.4) end
        end
        sound.playAt("dbsgun_sound_0.wav", h.x, world.ground(h.x, h.z), h.z, 1, 30000)
        table.remove(arena.hazards, i)
      end
    end
    if options.director and not arena.killcamUntil and arena.t - (arena.lastCut or -10) > 6 then  -- the director: cut to the action
      local best, bestScore = nil, -1
      for _, c in ipairs(fighters()) do
        local score = (c.attacking and 100 or 0) + c.damageDealt
        if score > bestScore then best, bestScore = c, score end
      end
      if best then camera.follow(best, 2600); arena.lastCut = arena.t end
    end
  elseif arena.phase == "over" and arena.t > 5 then
    if options.tournament then randomDuel() else stop() end
  end
end)

-- a world-space circle on the screen
local function circle(x, z, radius, color, thickness)
  local px, py
  for i = 0, 48 do
    local dx, dz = math.forward(i * 7.5)
    local wx, wz = x + dx * radius, z + dz * radius
    local sx, sy = game.project(wx, world.ground(wx, wz) + 60, wz)
    if sx and px then draw.line(px, py, sx, sy, color, thickness) end
    px, py = sx, sy
  end
end

on("draw", function(e)
  if not arena then return end
  for _, c in ipairs(fighters()) do  -- health bars in team colours
    local sx, sy = c:screen()
    if sx then
      draw.text(sx, sy - 26, c.name, TEAM[c.team].color, 17, "center")
      draw.bar(sx - 36, sy - 6, 72, 7, c.health / c.maxHealth, TEAM[c.team].color)
    end
  end
  if options.zone and arena.phase == "fight" then circle(arena.x, arena.z, arena.zone, "#ffd04099", 3) end
  for _, h in ipairs(arena.hazards) do circle(h.x, h.z, 600, "#ff2020", 2) end
  local w = e.width
  draw.fillRect(w / 2 - 190, 10, 380, 34, "#00000099", 6)
  draw.text(w / 2, 15, string.format("RED %d   vs   %d BLUE", #fighters(1), #fighters(2)), "white", 22, "center")
  if arena.phase == "countdown" then
    draw.text(w / 2, e.height * 0.35, tostring(3 - math.floor(arena.t)), "white", 96, "center")
  elseif arena.phase == "setup" then
    draw.text(w / 2, e.height * 0.35, "Get ready", "white", 48, "center")
  elseif arena.phase == "over" then
    local text = arena.winner == 0 and "DRAW" or (TEAM[arena.winner].name .. " WINS")
    draw.text(w / 2, e.height * 0.35, text, arena.winner == 0 and "white" or TEAM[arena.winner].color, 72, "center")
  end
end)

ui.panel("Arena", function()
  if not game.inHunt() then ui.textDisabled("Start a hunt, then set up a match here (or press F7).") end
  ui.table("teams", 2, function()
    for team = 1, 2 do
      ui.nextColumn()
      ui.id(team, function()
        ui.textColored(TEAM[team].color, TEAM[team].name)
        setup[team] = ui.combo("Species", setup[team], speciesNames)
        counts[team] = ui.sliderInt("Count", counts[team], 1, 12)
        handicap[team] = ui.sliderInt("Damage %", handicap[team], 25, 300)
      end)
    end
  end)
  ui.heading("Options")
  options.zone = ui.checkbox("Shrinking zone", options.zone); ui.sameLine()
  options.hazards = ui.checkbox("Hazard strikes", options.hazards); ui.sameLine()
  options.killcam = ui.checkbox("Kill cam", options.killcam)
  options.director = ui.checkbox("Director camera", options.director); ui.sameLine()
  options.tournament = ui.checkbox("Auto tournament (random 1v1s)", options.tournament)
  ui.heading("Bet (credits: " .. player.credits() .. ")")
  if ui.radio("Red", bet.team == 1) then bet.team = 1 end; ui.sameLine()
  if ui.radio("Blue", bet.team == 2) then bet.team = 2 end; ui.sameLine()
  ui.width(160); bet.amount = ui.sliderInt("Stake", bet.amount, 0, 1000)
  if ui.button("Start match (F7)") then startFromSetup() end; ui.sameLine()
  if ui.button("Random duel") then randomDuel() end; ui.sameLine()
  if arena and ui.button("Stop") then stop() end
  if ui.collapsing("Species win rates") then
    local rows = {}
    for id, s in pairs(stats.species) do rows[#rows + 1] = { id = id, s = s } end
    table.sort(rows, function(a, b) return a.s.wins / a.s.games > b.s.wins / b.s.games end)
    ui.table("rates", 3, function()
      for _, r in ipairs(rows) do
        ui.nextRow(); ui.text(r.id)
        ui.nextColumn(); ui.text(r.s.wins .. " / " .. r.s.games)
        ui.nextColumn(); ui.progress(r.s.wins / r.s.games)
      end
    end, { "Species", "Wins", "Rate" })
    if ui.smallButton("Reset") then stats.species = {}; mod.save(stats) end
  end
end)

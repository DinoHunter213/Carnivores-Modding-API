-- Dino Arena: team fights between dinosaurs (Ice Age: its animals), made only with the modding API. F7 in a hunt
-- (phone: ARENA; or the Arena tab of the mod menu) starts a match. API 3: c:attack pairs the fighters, the pens, the ring
-- and the hazards are zones, the damage / death events feed handicaps, kill cam and statistics, menu.page the results.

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

local function fighter(c) return arena and c and c.valid and (c.team == 1 or c.team == 2) end

local function fighters(team)
  local out = {}
  for _, c in ipairs(arena.fighters) do
    if c.valid and c.alive and (not team or c.team == team) then out[#out + 1] = c end
  end
  return out
end

-- ends the match: the fighters (living and dead) leave, and the rest goes back as it was (also at the hunt's end and
-- when the mod is switched off)
local function stop()
  if not arena then return end
  for _, c in ipairs(arena.fighters) do if c.valid then c:remove() end end
  for _, z in ipairs(arena.zones) do zone.remove(z) end  -- (false for a hazard that struck already)
  world.invisible(false); world.god(false); camera.follow(nil); game.timeScale(1)
  if game.inHunt() then player.teleport(arena.hx, arena.hz) end  -- the follow camera took him along: back he goes
  arena = nil
end

local function start(redSpecies, redCount, blueSpecies, blueCount)
  if not game.inHunt() then game.message("Start a hunt first") return end
  stop()
  world.removeAll(); world.clearBodies(); world.invisible(true); world.god(true)
  local cx, _, cz = world.inFront(5000)
  local dx, dz = player.forward()
  local hx, _, hz = player.pos()
  arena = { x = cx, z = cz, hx = hx, hz = hz, fighters = {}, phase = "setup", t = 0, radius = 7000, hazards = {},
            nextHazard = 12, species = { redSpecies, blueSpecies }, kills = { 0, 0 }, started = timer.now() }
  -- a pen per team: a zone that tracks that team's creatures (zone_leave keeps them in), and the ring
  arena.pens = { zone.circle("arena:red", cx - dz * 1800, cz + dx * 1800, 700, { hunter = false, creatures = { team = 1 } }),
                 zone.circle("arena:blue", cx + dz * 1800, cz - dx * 1800, 700, { hunter = false, creatures = { team = 2 } }) }
  arena.ring = zone.circle("arena:ring", cx, cz, arena.radius, { hunter = false })
  arena.zones = { arena.pens[1], arena.pens[2], arena.ring }
  for team = 1, 2 do
    for i = 1, team == 1 and redCount or blueCount do
      local x, z = arena.pens[team]:randomPoint({ species = arena.species[team] })  -- a place it can stand on
      local c = world.spawn(arena.species[team], x or arena.pens[team].x, z or arena.pens[team].z)
      if c then
        c.team, c.tint, c.data.dealt, c.data.kills = team, TEAM[team].tint, 0, 0
        arena.fighters[#arena.fighters + 1] = c
      end
    end
  end
  if #fighters(1) == 0 or #fighters(2) == 0 then stop(); game.message("No room for an arena here") return end
  if bet.amount > 0 and player.credits() >= bet.amount then
    player.addCredits(-bet.amount)
    arena.bet = { team = bet.team, amount = bet.amount }
  end
  camera.follow(arena.fighters[1], 3500)
  player.setPitch(-20)  -- looking down: the follow camera stays above the fight
  game.message("Arena: " .. redCount .. " x " .. redSpecies .. " vs " .. blueCount .. " x " .. blueSpecies, 5)
end

local function startFromSetup() start(speciesIds[setup[1]], counts[1], speciesIds[setup[2]], counts[2]) end
local function randomDuel() start(speciesIds[math.random(#speciesIds)], 1, speciesIds[math.random(#speciesIds)], 1) end

keys.bind("F7", startFromSetup, { touch = { label = "ARENA" } })

-- the pairings: a fighter without a target goes for the nearest enemy nobody fights yet, else the nearest one
-- (c:attack: its species' own chase and bite; world fights stay off, nothing else on the map joins in)
local function pairUp()
  local taken = {}
  for _, c in ipairs(fighters()) do
    local foe = c.target
    if not foe then
      local best = math.huge
      for _, o in ipairs(fighters(3 - c.team)) do
        local d = c:distanceTo(o) + ((taken[o] or o.chaser) and 6000 or 0)
        if d < best then foe, best = o, d end
      end
      if foe then c:attack(foe) end
    end
    if foe then taken[foe] = true end
  end
end

-- before the release nobody leaves its pen: one that crosses the edge is put back inside it
on("zone_leave", function(e)
  local c = e.creature
  local pen = fighter(c) and arena.pens[c.team]
  if pen and e.zone == pen and (arena.phase == "setup" or arena.phase == "countdown") then
    local d = c:distanceTo(pen.x, pen.z)
    c.x, c.z = pen.x + (c.x - pen.x) * 660 / d, pen.z + (c.z - pen.z) * 660 / d
  end
end)

-- handicaps and the damage statistics: every damage a fighter deals, whoever takes it
on("damage", function(e)
  if fighter(e.attacker) then
    e.amount = e.amount * handicap[e.attacker.team] / 100
    e.attacker.data.dealt = e.attacker.data.dealt + e.amount
  end
end)

local function record(id, key)  -- the saved statistics: games, wins and kills per species
  stats.species[id] = stats.species[id] or { wins = 0, games = 0, kills = 0 }
  stats.species[id][key] = (stats.species[id][key] or 0) + 1
end

on("death", function(e)  -- kills per fighter, team and species; kill cam: slow motion on the winner of a duel
  local k = e.killer
  if not (fighter(e.creature) and fighter(k)) then return end
  k.data.kills, arena.kills[k.team] = k.data.kills + 1, arena.kills[k.team] + 1
  record(k.species, "kills")
  if options.killcam and arena.phase == "fight" and k.alive then
    camera.follow(k, 2200); game.timeScale(0.3)
    arena.killcamUntil = timer.now() + 1.2
  end
end)

-- the results, a page in the game's style (the hunt waits while it is open)
local results = menu.page("arena:results", { title = "Arena", back = "CLOSE" })
local resultText = results:text("", { width = 380 })
results:button("REMATCH", function() results:close(); startFromSetup() end)
results:button("RANDOM DUEL", function() results:close(); randomDuel() end, { textScale = 0.8 })

local function finish(winner)
  arena.phase, arena.t, arena.winner, arena.time = "over", 0, winner, timer.now() - arena.started
  for team = 1, 2 do record(arena.species[team], "games") end
  if winner > 0 then record(arena.species[winner], "wins") end
  if arena.bet then
    local won = arena.bet.team == winner
    if won then player.addCredits(arena.bet.amount * 2) end
    arena.bet.text = won and ("You won the bet: +" .. arena.bet.amount * 2 .. " credits") or "You lost the bet"
    game.message(arena.bet.text, 6, won and "yellow" or "gray")
  end
end

local function summary()  -- the results page's text (a few seconds after the end: the last bites' deaths have come)
  local best = arena.fighters[1]
  for _, c in ipairs(arena.fighters) do if c.data.dealt > best.data.dealt then best = c end end
  return string.format("%s\n\n%s against %s, %d s\nKills: red %d, blue %d\nBest fighter: %s (%s), damage %d, kills %d%s",
                       arena.winner == 0 and "DRAW" or TEAM[arena.winner].name .. " WINS", arena.species[1], arena.species[2],
                       math.floor(arena.time), arena.kills[1], arena.kills[2], best.name, TEAM[best.team].name:lower(),
                       math.floor(best.data.dealt), best.data.kills, arena.bet and ("\n\n" .. arena.bet.text) or "")
end

on("frame", function(e)
  if not arena or not game.inHunt() then return end
  local dt = e.dt
  arena.t = arena.t + dt
  if arena.killcamUntil and timer.now() > arena.killcamUntil then game.timeScale(1); arena.killcamUntil = nil end

  if arena.phase == "setup" and arena.t > 3 then
    arena.phase, arena.t = "countdown", 0
  elseif arena.phase == "countdown" and arena.t > 3 then
    arena.phase, arena.t = "fight", 0
    game.message("FIGHT!", 2, "orange")
  elseif arena.phase == "fight" then
    local red, blue = #fighters(1), #fighters(2)
    if red == 0 or blue == 0 then finish(red > 0 and 1 or (blue > 0 and 2 or 0)) return end
    pairUp()
    if options.zone then  -- the ring shrinks (a zone made with its name replaces it); outside it, creatures lose health
      arena.radius = math.max(1500, arena.radius - 60 * dt)
      zone.circle("arena:ring", arena.x, arena.z, arena.radius, { hunter = false })
      for _, c in ipairs(fighters()) do
        if not arena.ring:contains(c.x, c.z) then c:hurt(c.maxHealth * 0.08 * dt, { calm = true, bleed = false }) end
      end
    end
    if options.hazards and arena.t > arena.nextHazard then  -- a strike: a small zone, marked first, hits 2 s later
      local hx, hz = math.forward(math.random() * 360)
      local r = math.random() * arena.radius * 0.7
      local h = zone.circle("arena:hazard" .. #arena.zones, arena.x + hx * r, arena.z + hz * r, 600, { hunter = false })
      arena.zones[#arena.zones + 1], arena.hazards[h] = h, arena.t + 2
      arena.nextHazard = arena.t + 8 + math.random() * 6
    end
    for h, at in pairs(arena.hazards) do
      if arena.t >= at then
        for _, c in ipairs(h:creatures()) do if fighter(c) then c:hurt(c.maxHealth * 0.4, { calm = true }) end end
        sound.playAt("dbsgun_sound_0.wav", h.x, world.ground(h.x, h.z), h.z, 1, 30000)
        h:remove(); arena.hazards[h] = nil
      end
    end
    if options.director and not arena.killcamUntil and arena.t - (arena.lastCut or -10) > 6 then  -- the director: cut to the action
      local best, bestScore = nil, -1
      for _, c in ipairs(fighters()) do
        local score = (c.attacking and 100 or 0) + c.data.dealt
        if score > bestScore then best, bestScore = c, score end
      end
      if best then camera.follow(best, 2600); arena.lastCut = arena.t end
    end
  elseif arena.phase == "over" and arena.t > 4 then
    mod.save(stats)
    if options.tournament then randomDuel() else resultText:setText(summary()); stop(); results:open() end
  end
end)

on("hunt_end", stop)
on("unload", stop)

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
  if not arena or not game.inHunt() then return end
  for _, c in ipairs(fighters()) do  -- health bars in team colours
    local sx, sy = c:screen()
    if sx then
      draw.text(sx, sy - 26, c.name, TEAM[c.team].color, 17, "center")
      draw.bar(sx - 36, sy - 6, 72, 7, c.health / c.maxHealth, TEAM[c.team].color)
    end
  end
  if options.zone and arena.phase == "fight" then circle(arena.x, arena.z, arena.radius, "#ffd04099", 3) end
  for h in pairs(arena.hazards) do circle(h.x, h.z, 600, "#ff2020", 2) end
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
    for id, s in pairs(stats.species) do if s.games > 0 then rows[#rows + 1] = { id = id, s = s } end end
    table.sort(rows, function(a, b) return a.s.wins / a.s.games > b.s.wins / b.s.games end)
    ui.table("rates", 4, function()
      for _, r in ipairs(rows) do
        ui.nextRow(); ui.text(r.id)
        ui.nextColumn(); ui.text(r.s.wins .. " / " .. r.s.games)
        ui.nextColumn(); ui.text(r.s.kills or 0)
        ui.nextColumn(); ui.progress(r.s.wins / r.s.games)
      end
    end, { "Species", "Wins", "Kills", "Rate" })
    if ui.smallButton("Reset") then stats.species = {}; mod.save(stats) end
  end
end)

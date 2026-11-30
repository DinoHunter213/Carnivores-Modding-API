-- Survival Waves: every round sends more predators at the hunter; survive as long as you can.
-- Shows: waves placed with world.randomPoint (away from the hunter, where the species can stand), packs that hunt the
-- hunter together (group.create, g:hunt) or a lone hunter (c.mood = "hunt"), the death event for counting, lives with
-- player_death, saved data, a HUD and a results page in the game's style (menu.page); one mod for both games.

-- the predators of each game ("games" in mod.json lists both) and how far away a wave starts (Ice Age's smilodon
-- runs off from a hunter farther than about 36 m, so its waves start closer)
local ATTACKERS = {
  dinohunter = { "velociraptor", "utahraptor", "troodon", "allosaurus" },
  iceage = { "wolf", "hyaenodon", "smilodon", "titanis" },
}
local START = { dinohunter = { 4000, 6000 }, iceage = { 2200, 3600 } }
local attackers, start = ATTACKERS[game.id()], START[game.id()]

mod.setting("interval", 45, { label = "Seconds between waves", min = 15, max = 120 })
mod.setting("lives", 3, { label = "Lives", min = 1, max = 9 })
mod.setting("species", attackers[1], { label = "Attackers", options = attackers })

local save = mod.load() or { best = 0 }
local wave, lives, alive, kills, nextWave, running = 0, 0, 0, 0, 0, false

-- a place out of sight where the species can stand (the game's own test: no trees, water or steep ground close by);
-- where the ground near the hunter has none (a forest, a lake), farther out, else any dry ground
local function placeFor(species)
  for _, try in ipairs({ { start[2], species }, { start[2] * 2, species }, { start[2] } }) do
    local x, z = world.randomPoint({ minHunterDistance = start[1], maxHunterDistance = try[1], species = try[2] })
    if x then return x, z end
  end
end

-- a pack of up to four from one spot; together they surround the hunter and attack in turns
local function spawnPack(size)
  local species = mod.settings.species
  local x, z = placeFor(species)
  if not x then return end
  local pack = {}
  for i = 1, size do
    local c = world.spawn(species, x + math.random(-300, 300), z + math.random(-300, 300))
    if c then
      c.data.wave = wave
      pack[#pack + 1] = c
    end
  end
  if #pack > 1 then
    group.create({ kind = "pack", members = pack, attackers = 2 }):hunt()   -- (no target: the hunter)
  elseif pack[1] then
    pack[1].mood = "hunt"                                                    -- a lone one comes straight at him
  end
  alive = alive + #pack
end

local function spawnWave()
  wave = wave + 1
  local count = 2 + wave
  for first = 1, count, 4 do spawnPack(math.min(4, count - first + 1)) end
  game.message("Wave " .. wave .. ": " .. count .. " attackers!", 4, "orange")
  if wave > save.best then
    save.best = wave
    mod.save(save)
  end
end

-- the death event counts every wave creature that dies, whatever killed it
on("death", function(e)
  if running and e.creature.data.wave then alive, kills = alive - 1, kills + 1 end
end)
on("despawn", function(e)
  if running and e.creature.data.wave then alive = alive - 1 end
end)

on("hunt_start", function()
  wave, lives, alive, kills, running = 0, mod.settings.lives, 0, 0, true
  nextWave = timer.now() + 10
  game.message("Survival: first wave in 10 seconds", 5)
end)

on("hunt_end", function() running = false end)
on("unload", function()   -- switched off (or reloaded): the waves leave with the mod
  if not game.inHunt() then return end
  for _, c in ipairs(world.creatures()) do if c.data.wave then c:remove() end end
end)

on("frame", function()
  if not running or not game.inHunt() or game.paused() then return end
  if timer.now() >= nextWave then
    spawnWave()
    nextWave = timer.now() + mod.settings.interval
  end
end)

-- the results, a page in the game's style (shown over the hunt, which waits)
local results = menu.page("survival:results", { title = "Survival", back = "OK" })
local resultText = results:text("", { width = 340 })

on("player_death", function(e)
  if not running then return end
  lives = lives - 1
  if lives > 0 then
    e.cancelled = true
    game.message(lives .. (lives == 1 and " life" or " lives") .. " left!", 4, "red")
    if e.killer then e.killer:kill() end       -- the attacker pays for it
  else
    running = false
    resultText:setText(string.format("Game over at wave %d\n\nPredators killed: %d\nYour best wave: %d", wave, kills, save.best))
    timer.after(2, function() results:open() end)
  end
end)

on("draw", function(e)
  if not running then return end
  local left = math.max(0, math.ceil(nextWave - timer.now()))
  draw.fillRect(e.width / 2 - 170, 8, 340, 34, "#00000088", 6)
  draw.text(e.width / 2, 13, string.format("Wave %d   |   %d left   |   next in %ds   |   lives %d", wave, alive, left, lives),
            "white", 20, "center")
end)

ui.panel("Survival", function()
  ui.text("Best wave:", save.best)
  if ui.button("Reset best") then save.best = 0; mod.save(save) end
  if running and ui.button("Next wave now") then nextWave = timer.now() end
end)

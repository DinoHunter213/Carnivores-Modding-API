-- Survival Waves: every round sends more predators at the hunter; survive as long as you can.
-- Shows: timers, spawning around the player, player_death (lives), kill counting, saved data, a HUD,
-- one mod for both games (game.id() picks the attackers).

-- the predators of each game ("games" in mod.json lists both) and how far away a wave starts (Ice Age's smilodon
-- runs off from a hunter farther than about 36 m, so its waves start closer)
local ATTACKERS = {
  dinohunter = { "velociraptor", "utahraptor", "troodon", "allosaurus" },
  iceage = { "wolf", "hyaenodon", "smilodon", "titanis" },
}
local START = { dinohunter = 3500, iceage = 2500 }
local attackers = ATTACKERS[game.id()]

mod.setting("interval", 45, { label = "Seconds between waves", min = 15, max = 120 })
mod.setting("lives", 3, { label = "Lives", min = 1, max = 9 })
mod.setting("species", attackers[1], { label = "Attackers", options = attackers })

local save = mod.load() or { best = 0 }
local wave, lives, alive, nextWave, running = 0, 0, {}, 0, false

local function spawnWave()
  wave = wave + 1
  local x, _, z = player.pos()
  local count = 2 + wave
  for i = 1, count do
    local angle = (i / count) * 360 + math.random(-15, 15)
    local dx, dz = math.forward(angle)
    local distance = START[game.id()] + math.random(0, 1500)
    local c = world.spawn(mod.settings.species, x + dx * distance, z + dz * distance)
    if c then
      c:alert()                      -- they know where you are
      alive[#alive + 1] = c
    end
  end
  game.message("Wave " .. wave .. ": " .. count .. " attackers!", 4, "orange")
  if wave > save.best then
    save.best = wave
    mod.save(save)
  end
end

on("hunt_start", function()
  wave, lives, alive, running = 0, mod.settings.lives, {}, true
  nextWave = timer.now() + 10
  game.message("Survival: first wave in 10 seconds", 5)
end)

on("hunt_end", function() running = false end)

on("frame", function()
  if not running or not game.inHunt() or game.paused() then return end
  for i = #alive, 1, -1 do
    if not alive[i].valid or not alive[i].alive then table.remove(alive, i) end
  end
  if timer.now() >= nextWave then
    spawnWave()
    nextWave = timer.now() + mod.settings.interval
  end
end)

on("player_death", function(e)
  if not running then return end
  lives = lives - 1
  if lives > 0 then
    e.cancelled = true
    game.message(lives .. (lives == 1 and " life" or " lives") .. " left!", 4, "red")
    if e.killer then e.killer:kill() end       -- the attacker pays for it
  else
    game.message("Game over at wave " .. wave .. " (best: " .. save.best .. ")", 8, "red")
    running = false
  end
end)

on("draw", function(e)
  if not running then return end
  local left = math.max(0, math.ceil(nextWave - timer.now()))
  draw.fillRect(e.width / 2 - 170, 8, 340, 34, "#00000088", 6)
  draw.text(e.width / 2, 13, string.format("Wave %d   |   %d left   |   next in %ds   |   lives %d", wave, #alive, left, lives),
            "white", 20, "center")
end)

ui.panel("Survival", function()
  ui.text("Best wave:", save.best)
  if ui.button("Reset best") then save.best = 0; mod.save(save) end
  if running and ui.button("Next wave now") then nextWave = timer.now() end
end)

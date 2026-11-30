-- Alpha T-Rex: each game's alpha predator comes from the content pack (content/dinohunter/species/alpha_trex.json,
-- content/iceage/species/alpha_smilodon.json); this script gives it what a JSON file cannot: armour against body shots,
-- a roar when a shot wounds it, and a warning when it starts hunting you. (When it gets you, the results screen shows
-- the line of its AI species, the T-Rex's or the sabertooth's, by itself.) Shows: one script for both games next to
-- per-game content, c.armor, c:roar, the damage and creature_hunt events (API 3).

local ALPHA = game.id() == "iceage" and "alpha_smilodon" or "alpha_trex"

local lastRoar = {}  -- creature -> timer.now() of its last roar
local warned = {}    -- creature -> true once the hunter was warned about it

on("spawn", function(e)
  if e.creature.species == ALPHA then
    e.creature.armor = 0.5  -- half damage from body shots; a shot into the head or heart still kills at once
  end
end)

-- a wounded alpha roars back (once every 15 seconds); its AI carries on after the roar
on("damage", function(e)
  local c = e.creature
  if c.species ~= ALPHA or e.source ~= "hunter" or e.amount >= c.health then return end
  local now = timer.now()
  if now - (lastRoar[c] or -100) > 15 then
    lastRoar[c] = now
    timer.after(0.3, function()
      if c.valid and c.alive then c:roar() end
    end)
  end
end)

on("creature_hunt", function(e)
  local c = e.creature
  if c.species == ALPHA and not warned[c] then
    warned[c] = true
    game.message(c.name .. " is hunting you!", 4, "#ff6040")
  end
end)

on("new_hunt", function() lastRoar, warned = {}, {} end)

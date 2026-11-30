-- Creature Labels: a name, distance and health bar over every creature near the hunter, and what it thinks of him.
-- Shows: the draw event, world.creatures with a filter, c:screen(), draw.text / draw.bar, settings, c.mood (API 3).

mod.setting("enabled", true, { label = "Show labels" })
mod.setting("range", 6000, { label = "Range", min = 1000, max = 20000, help = "How far away creatures get a label" })
mod.setting("dead", false, { label = "Label dead bodies too" })

-- c.mood: "calm", "alert" (it knows he is there), "hunt" (it chases him), "flee" (it runs from him)
local MOODS = { alert = { "alert", "#ffd040" }, hunt = { "HUNTING YOU", "#ff5040" }, flee = { "fleeing", "#80c8ff" } }

local function healthColor(f)
  if f > 0.6 then return "#5fd35f" elseif f > 0.3 then return "#f0c040" else return "#e04a3a" end
end

on("draw", function()
  if not (game.inHunt() and mod.settings.enabled) or game.paused() or not player.alive() then return end
  for _, c in ipairs(world.creatures({ radius = mod.settings.range, all = mod.settings.dead })) do
    local sx, sy = c:screen()
    if sx and c.alive then
      local f = c.health / c.maxHealth
      draw.text(sx, sy - 26, string.format("%s  %dm", c.name, math.floor(c.distance / 128)), "white", 18, "center")
      draw.bar(sx - 40, sy - 6, 80, 7, f, healthColor(f))
      local mood = MOODS[c.mood]
      if mood then draw.text(sx, sy - 46, mood[1], mood[2], 16, "center") end
    elseif sx then
      draw.text(sx, sy - 26, c.name .. " (dead)", "gray", 18, "center")
    end
  end
end)

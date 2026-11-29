-- Creature Labels: a name and a health bar over every creature near the hunter.
-- Shows: the draw event, world.creatures with a filter, c:screen(), draw.text / draw.bar, settings.

mod.setting("enabled", true, { label = "Show labels" })
mod.setting("range", 6000, { label = "Range", min = 1000, max = 20000, help = "How far away creatures get a label" })
mod.setting("dead", false, { label = "Label dead bodies too" })

local function healthColor(f)
  if f > 0.6 then return "#5fd35f" elseif f > 0.3 then return "#f0c040" else return "#e04a3a" end
end

on("draw", function()
  if not (game.inHunt() and mod.settings.enabled) then return end
  local filter = { radius = mod.settings.range, all = mod.settings.dead }
  for _, c in ipairs(world.creatures(filter)) do
    local sx, sy = c:screen()
    if sx then
      local f = c.alive and c.health / c.maxHealth or 0
      local label = c.alive and string.format("%s  %dm", c.name, math.floor(c.distance / 128)) or (c.name .. " (dead)")
      draw.text(sx, sy - 26, label, c.alive and "white" or "gray", 18, "center")
      if c.alive then draw.bar(sx - 40, sy - 6, 80, 7, f, healthColor(f)) end
    end
  end
end)

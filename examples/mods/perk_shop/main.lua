-- Perk Shop: points for kills, a shop window (press P) to buy perks. Points are saved between sessions.
-- Shows: an interactive ui.window with ui.cursor, saved data, the hit and player_death events, a HUD radar.

local data = mod.load() or { points = 0 }
local perks = { radar = false, heavy = false, life = false }
local shopOpen = false

local catalog = {
  { id = "radar", name = "Radar", cost = 50, text = "An arrow to the nearest creature" },
  { id = "heavy", name = "Heavy rounds", cost = 120, text = "Your shots deal 50% more damage" },
  { id = "life", name = "Second life", cost = 200, text = "Survive one deadly attack" },
}

local function setShop(open)
  shopOpen = open
  ui.cursor(open)                       -- the mouse cursor shows while the shop is open
end

keys.bind("P", function() if game.inHunt() then setShop(not shopOpen) end end)
on("hunt_end", function() setShop(false); perks = { radar = false, heavy = false, life = false } end)

on("kill", function(e)
  if e.byHunter then
    local reward = e.creature.predator and 40 or 15
    data.points = data.points + reward
    mod.save(data)
    game.message("+" .. reward .. " points", 2, "yellow")
  end
end)

on("hit", function(e)
  if perks.heavy then e.damage = e.damage * 1.5 end
end)

on("player_death", function(e)
  if perks.life then
    perks.life = false
    e.cancelled = true
    game.message("Second life used!", 4, "orange")
  end
end)

on("draw", function(e)
  if not game.inHunt() then return end
  draw.text(e.width - 20, 20, data.points .. " points  (P: shop)", "yellow", 20, "right")

  if perks.radar then
    local target = world.nearest()
    if target then
      local x, _, z = player.pos()
      local turn = math.angleDiff(player.yaw(), math.yaw(x, z, target.x, target.z))
      local cx, cy, r = e.width / 2, e.height - 90, 34
      local dx, dz = math.forward(turn)
      draw.circle(cx, cy, r, "#ffffff66", 2)
      draw.line(cx, cy, cx + dx * r, cy + dz * r, "#ffd040", 3)
      draw.text(cx, cy + r + 4, target.name .. "  " .. math.floor(target.distance / 128) .. " m", "white", 16, "center")
    end
  end

  if shopOpen then
    shopOpen = ui.window("Perk shop", function()
      ui.text("Points:", data.points)
      ui.separator()
      for _, item in ipairs(catalog) do
        ui.id(item.id, function()
          ui.text(item.name .. "  (" .. item.cost .. ")")
          ui.textDisabled(item.text)
          if perks[item.id] then
            ui.textColored("green", "bought")
          elseif ui.button("Buy") then
            if data.points >= item.cost then
              data.points = data.points - item.cost
              perks[item.id] = true
              mod.save(data)
            else
              game.message("Not enough points", 2, "red")
            end
          end
          ui.spacing()
        end)
      end
    end, { x = e.width / 2 - 170, y = 120, w = 340, h = 330, closable = true })
    if not shopOpen then setShop(false) end
  end
end)

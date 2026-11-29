-- Admin Menu: a tab in the mod menu (F1) with world tools and a live creature table.
-- Shows: ui.panel, combo / sliders / checkboxes / tables / collapsing headers, the world API, camera and possession.

local speciesList = world.species()
local names = {}
for i, s in ipairs(speciesList) do names[i] = s.name end
local chosen, distance, count, team = 1, 2000, 1, 0

ui.panel("Admin", function()
  if not game.inHunt() then
    ui.textDisabled("Start a hunt to use the world tools.")
    return
  end

  ui.heading("Spawn")
  chosen = ui.combo("Species", chosen, names)
  distance = ui.slider("Distance", distance, 500, 8000, "%.0f")
  count = ui.sliderInt("How many", count, 1, 20)
  team = ui.sliderInt("Team (fights)", team, 0, 4)
  if ui.button("Spawn") then
    for i = 1, count do
      local c = world.spawnNear(speciesList[chosen].id, distance + (i - 1) * 300)
      if c and team > 0 then c.team = team end
    end
  end

  ui.heading("World")
  local god, changed = ui.checkbox("God mode", world.god())
  if changed then world.god(god) end
  ui.sameLine()
  local inv; inv, changed = ui.checkbox("Invisible", world.invisible())
  if changed then world.invisible(inv) end
  ui.sameLine()
  local frozen; frozen, changed = ui.checkbox("Frozen", world.frozen())
  if changed then world.frozen(frozen) end
  ui.sameLine()
  local fights; fights, changed = ui.checkbox("Creature fights", world.fights())
  if changed then world.fights(fights) end
  if ui.button("Kill all") then world.killAll() end
  ui.sameLine()
  if ui.button("Remove all") then world.removeAll() end
  ui.sameLine()
  if ui.button("Clear bodies") then world.clearBodies() end
  if camera.following() or world.possessed() then
    ui.sameLine()
    if ui.button("Back to the hunter") then camera.follow(nil); world.unpossess() end
  end

  if ui.collapsing("Creatures (" .. world.count() .. " alive)", true) then
    ui.table("creatures", 6, function()
      for _, c in ipairs(world.creatures({ radius = 20000 })) do
        ui.id(c.id, function()
          ui.nextRow(); ui.text(c.name)
          ui.nextColumn(); ui.text(math.floor(c.distance / 128) .. " m")
          ui.nextColumn(); ui.progress(c.health / c.maxHealth, tostring(math.floor(c.health)))
          ui.nextColumn(); ui.text(c.team)
          ui.nextColumn(); if ui.smallButton("Watch") then camera.follow(c, 1800) end
          ui.nextColumn(); if ui.smallButton("Drive") then c:possess(); camera.follow(c) end
        end)
      end
    end, { "Species", "Distance", "Health", "Team", "", "" })
  end
end)

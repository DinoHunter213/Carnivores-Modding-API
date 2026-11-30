-- Admin Menu: a tab in the mod menu (F1) with world tools, a live creature table with tools for the selected creature,
-- the species, weapon, weather and hunter values, and the list of what is changed.
-- Shows: ui.panel with ui.tabs, combo boxes, sliders, checkboxes, tables; the world API, camera and possession; and
-- API 3: creature behaviour (c.brain, c.mood, c.tame, c.armor), species and weapon definitions, world.weather /
-- world.wind, the hunter's overrides and game.changes(). Switched off, the mod leaves nothing behind (see "unload").

-- small helpers ------------------------------------------------------------------------------------------------------

-- a slider for each {field, label, min, max [, "int" | format]} of an object (a species, a weapon, the weather ...)
local function sliders(object, fields)
  for _, f in ipairs(fields) do
    local value, changed
    if f[5] == "int" then
      value, changed = ui.sliderInt(f[2], object[f[1]], f[3], f[4])
    else
      value, changed = ui.slider(f[2], object[f[1]], f[3], f[4], f[5] or "%.2f")
    end
    if changed then object[f[1]] = value end
  end
end

local function names(list, key)
  local out = {}
  for i, item in ipairs(list) do out[i] = item[key] end
  return out
end

-- World: spawning and the world's switches ---------------------------------------------------------------------------

local speciesList = world.species()  -- {id, name ...} of every species of this game, content packs' too
local speciesNames = names(speciesList, "name")
local spawnChoice, distance, count, team = 1, 2000, 1, 0

-- the world switches this mod turned on, with the value they had (put back by the unload handler)
local switched = {}
local function switch(label, fn)
  local on, changed = ui.checkbox(label, fn())
  if changed then
    if switched[fn] == nil then switched[fn] = not on end
    fn(on)
  end
end

local function drawWorld()
  ui.heading("Spawn")
  spawnChoice = ui.combo("Species", spawnChoice, speciesNames)
  distance = ui.slider("Distance", distance, 500, 8000, "%.0f")
  count = ui.sliderInt("How many", count, 1, 20)
  team = ui.sliderInt("Team (fights)", team, 0, 4)
  if ui.button("Spawn") then
    for i = 1, count do
      local c = world.spawnNear(speciesList[spawnChoice].id, distance + (i - 1) * 300)
      if c and team > 0 then c.team = team end
    end
  end

  ui.heading("World")
  switch("God mode", world.god); ui.sameLine()
  switch("Invisible", world.invisible); ui.sameLine()
  switch("Frozen", world.frozen); ui.sameLine()
  switch("Creature fights", world.fights)
  if ui.button("Kill all") then world.killAll() end
  ui.sameLine()
  if ui.button("Remove all") then world.removeAll() end
  ui.sameLine()
  if ui.button("Clear bodies") then world.clearBodies() end
  if camera.following() or world.possessed() then
    ui.sameLine()
    if ui.button("Back to the hunter") then camera.follow(nil); world.unpossess() end
  end
end

-- Creatures: the table, and the selected creature's behaviour ---------------------------------------------------------

local selected  -- a Creature
local MOODS = { "calm", "alert", "hunt", "flee" }

-- a Lua brain (c.brain = function): follow the hunter, keep some distance, stand still near him
local function followBrain(c, dt)
  local x, _, z = player.pos()
  local d = c:distanceTo(x, z)
  if d > 2500 then c:runTo(x, z, { arrive = 800 })
  elseif d > 900 then c:walkTo(x, z, { arrive = 800 })
  else c:idle() end
end

-- the brains to choose from: its own AI, the Lua brain above, the generic brains and every species' AI (ai.brains())
local brains = { { label = "its own AI", value = nil }, { label = "follow me (a Lua brain)", value = followBrain } }
for _, b in ipairs(ai.brains()) do brains[#brains + 1] = { label = b, value = b } end
local brainLabels = names(brains, "label")

local function brainIndex(c)
  for i, b in ipairs(brains) do
    if b.value == c.brain then return i end
  end
  return 1
end

local function drawSelected(c)
  ui.heading(string.format("%s #%d", c.name, c.id))
  ui.text(string.format("health %.0f / %.0f   mood %s   %s", c.health, c.maxHealth, c.mood, c:awareOfHunter() or ""))
  if not c.alive then return end

  local i, changed = ui.combo("Brain", brainIndex(c), brainLabels)
  if changed then
    local ok, why = true, nil
    if type(brains[i].value) == "string" then ok, why = ai.compatible(c, brains[i].value) end
    if ok then c.brain = brains[i].value else ui.toast("Not this brain: " .. tostring(why)) end
  end
  for _, mood in ipairs(MOODS) do
    if ui.radio(mood, c.mood == mood) then c.mood = mood end  -- the safe way to steer its AI
    ui.sameLine()
  end
  ui.text("(mood)")
  local tame
  tame, changed = ui.checkbox("Tame (ignores the hunter)", c.tame)
  if changed then c.tame = tame end
  local v
  v, changed = ui.slider("Armor: damage taken", c.armor, 0, 1)
  if changed then c.armor = v end
  v, changed = ui.slider("Move speed", c.moveSpeed, 0, 3)
  if changed then c.moveSpeed = v end
  if ui.button("Roar") then c:roar() end
  ui.sameLine()
  if ui.button("Watch") then camera.follow(c, 1800) end
  ui.sameLine()
  if ui.button("Drive") then c:possess(); camera.follow(c) end
  ui.sameLine()
  if ui.button("Deselect") then selected = nil end
end

local function drawCreatures()
  if ui.button("Select the creature under the crosshair") then
    local _, _, _, _, c = player.aim(30000)
    if c then selected = c end
  end
  if selected and selected.valid then drawSelected(selected) end

  ui.heading(world.count() .. " alive")
  ui.table("creatures", 5, function()
    for _, c in ipairs(world.creatures({ radius = 20000 })) do
      ui.id(c.id, function()
        ui.nextRow(); if ui.selectable(c.name, c == selected) then selected = c end
        ui.nextColumn(); ui.text(math.floor(c.distance / 128) .. " m")
        ui.nextColumn(); ui.progress(c.health / c.maxHealth, tostring(math.floor(c.health)))
        ui.nextColumn(); ui.text(c.mood)
        ui.nextColumn(); ui.text(c.team)
      end)
    end
  end, { "Species (click: select)", "Distance", "Health", "Mood", "Team" })
end

-- Species and weapons: the definitions (the game puts them back when the mod is switched off) ------------------------

local SPECIES_FIELDS = {
  { "health", "Health (new ones)", 1, 5000, "%.0f" },
  { "mass", "Mass (tons)", 0.01, 50 },
  { "size", "Length (m)", 0.5, 40, "%.1f" },
  { "score", "Score", 0, 500, "%.0f" },
  { "sight", "Sight", 0.01, 5 },
  { "smell", "Smell", 0.01, 5 },
  { "scaleMin", "Smallest size", 0.2, 5 },
}
local speciesChoice = 1

local function drawSpecies()
  speciesChoice = ui.combo("Species", speciesChoice, speciesNames)
  local s = world.species(speciesList[speciesChoice].id)
  sliders(s, SPECIES_FIELDS)
  local danger, changed = ui.checkbox("Dangerous (a predator)", s.dangerous)
  if changed then s.dangerous = danger end
  if game.inHunt() and ui.button("Apply to the living ones") then
    ui.toast(s:applyToLiving() .. " creature(s) updated")
  end
  if game.inHunt() then ui.sameLine() end
  if ui.button("The game's values") then s:reset() end
end

local WEAPON_FIELDS = {
  { "power", "Power", 0.1, 50, "%.1f" },
  { "precision", "Precision", 0, 2 },
  { "pellets", "Pellets", 1, 64, "int" },
  { "rate", "Shots per second", 0.2, 20, "%.1f" },
  { "ammo", "Rounds per hunt", 0, 500, "int" },
  { "magazine", "Magazine", 1, 100, "int" },
  { "loudness", "Loudness", 0, 5 },
}
local weaponList = weapons.list()
local weaponNames = names(weaponList, "name")
local weaponChoice = 1

local function drawWeapons()
  weaponChoice = ui.combo("Weapon", weaponChoice, weaponNames)
  local w = weaponList[weaponChoice]
  sliders(w, WEAPON_FIELDS)
  if ui.button("The game's values") then w:reset() end
  ui.separator()
  local v, changed = ui.slider("Spread (all weapons)", weapons.spreadScale(), 0, 5)
  if changed then weapons.spreadScale(v) end
  v, changed = ui.slider("Recoil (all weapons)", weapons.recoilScale(), 0, 5)
  if changed then weapons.recoilScale(v) end
end

-- Weather and wind: the loaded map's (a new hunt loads its map's own) ------------------------------------------------

local WEATHER_FIELDS = {
  { "fogStart", "Fog starts at", 0, 20000, "%.0f" },
  { "fogEnd", "Fog complete at", 500, 25000, "%.0f" },
  { "viewDistance", "View distance (lower only)", 2000, 19456, "%.0f" },
  { "cloudsSpeed", "Clouds speed", 0, 10, "%.1f" },
}
local WIND_FIELDS = {
  { "yaw", "Wind towards (yaw)", 0, 360, "%.0f" },
  { "speed", "Wind speed", 0, 40, "%.1f" },
}
local TIMES = { "the menu's choice", "dawn", "day", "night" }

local function drawWeather()
  local w = world.weather
  ui.text("Time of day: " .. tostring(world.time()))
  sliders(w, WEATHER_FIELDS)
  if w.snow then sliders(w, { { "snow", "Snow", 0, 1 } }) end  -- Ice Age only
  for _, c in ipairs({ { "skyColor", "Sky and fog" }, { "sunColor", "Sunlight" }, { "shadowColor", "Shadows" } }) do
    local color, changed = ui.color(c[2], w[c[1]])
    if changed then w[c[1]] = color end
  end
  local locked, changed = ui.checkbox("Hold the wind (the game stops changing it)", world.wind.locked)
  if changed then world.wind.locked = locked end
  sliders(world.wind, WIND_FIELDS)
  local t = 1
  for i, name in ipairs(TIMES) do if world.nextTime() == name then t = i end end
  local choice
  choice, changed = ui.combo("Next hunts at", t, TIMES)
  if changed then world.nextTime(choice > 1 and TIMES[choice] or nil) end
end

-- Hunter: his overrides (each a function: f() reads, f(value) sets, f(nil) gives the game's value back) --------------

local HUNTER = {
  { player.speed, "Walking speed", 0.25, 5 },
  { player.runScale, "Running factor", 0.25, 5 },
  { player.jumpPower, "Jump", 0.25, 5 },
  { player.gravity, "Gravity", 300, 9000, "%.0f" },
  { player.eyeHeight, "Eye height (180: crouch)", 60, 400, "%.0f" },
  { player.regenRate, "Regeneration per second", 0, 100, "%.0f" },
  { player.maxHealth, "Full health", 1, 1000, "%.0f" },
}

local function drawHunter()
  for _, h in ipairs(HUNTER) do
    local v, changed = ui.slider(h[2], h[1](), h[3], h[4], h[5] or "%.2f")
    if changed then h[1](v) end
  end
  if ui.button("The game's values") then
    for _, h in ipairs(HUNTER) do h[1](nil) end
  end
end

-- Changes: every definition the scripts changed, its game value and who changed it ----------------------------------

local function show(value)
  if type(value) == "table" then
    return string.format("%.2f %.2f %.2f", value.r or value[1] or 0, value.g or value[2] or 0, value.b or value[3] or 0)
  elseif type(value) == "number" then
    return string.format("%.4g", value)
  end
  return tostring(value)
end

local function drawChanges()
  local list = game.changes()
  if #list == 0 then
    ui.textDisabled("Nothing changed: every definition has the game's value.")
    return
  end
  ui.textWrapped(#list .. " definition(s) changed. Each goes back when the mods that changed it are switched off.")
  ui.table("changes", 3, function()
    for _, c in ipairs(list) do
      ui.nextRow(); ui.text(c.what)
      ui.nextColumn(); ui.text(show(c.original))
      ui.nextColumn(); ui.text(table.concat(c.mods, ", "))
    end
  end, { "What", "The game's value", "Changed by" })
end

-- the tab ------------------------------------------------------------------------------------------------------------

local function inHunt(fn)
  return function()
    if game.inHunt() then fn() else ui.textDisabled("Start a hunt to use these.") end
  end
end

ui.panel("Admin", function()
  ui.tabs("admin", function()
    ui.tab("World", inHunt(drawWorld))
    ui.tab("Creatures", inHunt(drawCreatures))
    ui.tab("Species", drawSpecies)
    ui.tab("Weapons", drawWeapons)
    ui.tab("Weather", inHunt(drawWeather))
    ui.tab("Hunter", drawHunter)
    ui.tab("Changes", drawChanges)
  end)
end)

on("new_hunt", function() selected = nil end)

-- Switched off (or F9): definitions, overrides, brains, tame and armor go back by themselves; the world switches,
-- the camera and the possession are put back here.
on("unload", function()
  for fn, before in pairs(switched) do fn(before) end
  if game.inHunt() then
    camera.follow(nil)
    world.unpossess()
  end
end)

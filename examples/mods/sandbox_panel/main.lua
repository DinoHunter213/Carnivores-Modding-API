-- Sandbox Panel: the data layer (API 3) in one window. F6 opens it in a hunt (a phone: the SANDBOX button), and the
-- mod menu (F1) has it as the Sandbox tab. Shows: world.species(id) handles, creature fields, weapon definitions and
-- slots, the hunter's overrides, world.weather / world.wind, and that nothing outlives the mod: definitions are put
-- back by the game when the mod is switched off (game.changes() lists them), the creatures it edited by the unload
-- handler below.

local open = false
local target            -- the creature picked with the crosshair
local edited = {}       -- creature -> its values before the panel changed them (put back on unload)

local function remember(c)
  if not edited[c] then edited[c] = {scale = c.scale, ai = c.ai} end
end

-- the creature under the crosshair, else the one nearest to the view direction (within 15 degrees, 8000 units)
local function pick()
  local _, _, _, _, c = player.aim(30000)
  if not c then
    local x, _, z = player.pos()
    local best = 15
    for _, o in ipairs(world.creatures({radius = 8000})) do
      local off = math.abs(math.angleDiff(player.yaw(), math.yaw(x, z, o.x, o.z)))
      if off < best then best, c = off, o end
    end
  end
  if c then target = c end
end

local function section(title, fn)
  if ui.collapsing(title, true) then fn() end
end

local function slider(label, value, lo, hi, fmt)
  local v, changed = ui.slider(label, value, lo, hi, fmt or "%.2f")
  return changed and v or nil
end

local function drawCreature()
  if ui.button("Pick the creature under the crosshair") then pick() end
  if not (target and target.valid) then
    ui.textDisabled("Nothing picked: aim at a creature and press the button (or open the panel while aiming).")
    return
  end
  local c = target
  ui.text(string.format("%s  #%d  %s", c.name, c.index, c.alive and "" or "(dead)"))
  ui.text(string.format("health %.0f / %.0f   speed %.0f u/s   %s%s", c.health, c.maxHealth, c.velocity,
    c.visible and "visible" or "hidden", c.swimming and ", swimming" or ""))
  local v = slider("Size", c.scale, 0.2, 5)
  if v then remember(c); c.scale = v end
  v = slider("Health", c.health, 0, c.maxHealth * 2, "%.0f")
  if v and c.alive then c.health = math.max(1, v) end
  local ai, changed = ui.checkbox("AI on", c.ai)
  if changed then remember(c); c.ai = ai end
  if ui.button("Wound it (bleeds 30 s)") then c.bleeding = c.bleeding + 30; c:alert(20) end
  ui.sameLine()
  if ui.button("Calm it") then c.afraid = 0; c.state = 0 end

  ui.separator()
  local s = world.species(c.species)
  ui.text("Species " .. s.id .. " (all of them; undone when the mod is off)")
  v = slider("Mass (t)", s.mass, 0.01, 50)
  if v then s.mass = v end
  v = slider("Sight", s.sight, 0.1, 5)
  if v then s.sight = v end
  v = slider("Smell", s.smell, 0.1, 5)
  if v then s.smell = v end
  v = slider("Health of new ones", s.health, 1, 5000, "%.0f")
  if v then s.health = v end
  if ui.button("Apply to the living ones") then ui.toast(s:applyToLiving() .. " creature(s) updated") end
  ui.sameLine()
  if ui.button("Reset species") then s:reset() end
end

local function drawWeapon()
  local slot = player.slot()
  if not slot then
    ui.textDisabled("No weapon in hand.")
  else
    local w = slot.weapon
    ui.text(string.format("%s: %d rounds, %d loaded, %s", w.name, slot.ammo, slot.loaded, slot.state))
    local v = slider("Power", w.power, 0.1, math.max(50, w.power * 4), "%.1f")
    if v then w.power = v end
    v = slider("Shots per second", w.rate, 0.2, 20, "%.1f")
    if v then w.rate = v end
    local n, changed = ui.sliderInt("Rounds", slot.ammo, 0, 500)
    if changed then slot.ammo = n end
    if ui.button("Reset weapon") then w:reset() end
  end
  local v = slider("Spread", weapons.spreadScale(), 0, 5)
  if v then weapons.spreadScale(v) end
  v = slider("Recoil", weapons.recoilScale(), 0, 5)
  if v then weapons.recoilScale(v) end
end

local function drawHunter()
  local v = slider("Speed", player.speed(), 0.25, 5)
  if v then player.speed(v) end
  v = slider("Jump", player.jumpPower(), 0.25, 5)
  if v then player.jumpPower(v) end
  v = slider("Gravity", player.gravity(), 300, 9000, "%.0f")
  if v then player.gravity(v) end
  v = slider("Eye height (180 or lower: crouch)", player.eyeHeight(), 60, 400, "%.0f")
  if v then player.eyeHeight(v) end
  v = slider("Regeneration /s", player.regenRate(), 0, 100, "%.0f")
  if v then player.regenRate(v) end
  if ui.button("Hunter back to normal") then
    for _, f in ipairs({player.speed, player.jumpPower, player.gravity, player.eyeHeight, player.regenRate}) do f(nil) end
  end
end

local function drawWorld()
  local w = world.weather
  ui.text("Time of day: " .. tostring(world.time()))
  local v = slider("Fog start", w.fogStart, 0, 20000, "%.0f")
  if v then w.fogStart = v end
  v = slider("Fog end", w.fogEnd, 500, 25000, "%.0f")
  if v then w.fogEnd = v end
  local color, changed = ui.color("Sky", w.skyColor)
  if changed then w.skyColor = color end
  color, changed = ui.color("Sun light", w.sunColor)
  if changed then w.sunColor = color end
  v = slider("View distance", w.viewDistance, 2000, 58368, "%.0f")
  if v then w.viewDistance = v end
  if w.snow then
    v = slider("Snow", w.snow, 0, 1)
    if v then w.snow = v end
  end
  local wind = world.wind
  local locked
  locked, changed = ui.checkbox("Hold the wind", wind.locked)
  if changed then wind.locked = locked end
  v = slider("Wind towards (yaw)", wind.yaw, 0, 360, "%.0f")
  if v then wind.yaw = v end
  v = slider("Wind speed", wind.speed, 0, 40, "%.1f")
  if v then wind.speed = v end
  local night = world.nextTime() == "night"
  local on
  on, changed = ui.checkbox("Next hunts at night", night)
  if changed then world.nextTime(on and "night" or nil) end
end

local function drawPanel()
  if not game.inHunt() then
    ui.textDisabled("Start a hunt to use the sandbox.")
    return
  end
  section("Creature", drawCreature)
  section("Weapon", drawWeapon)
  section("Hunter", drawHunter)
  section("Weather and wind", drawWorld)
  ui.textDisabled(#game.changes() .. " change(s) to the game's definitions; switched off, the mod undoes them.")
end

ui.panel("Sandbox", drawPanel)

local function toggle()
  if not game.inHunt() then return end
  open = not open
  if open then pick() end
  ui.cursor(open)
end
keys.bind("F6", toggle, {touch = {label = "SANDBOX"}})

on("draw", function()
  if not open then return end
  if not game.inHunt() then open = false; ui.cursor(false); return end
  open = ui.window("Sandbox", drawPanel, {x = 30, y = 80, w = 430, h = 620, closable = true})
  if not open then ui.cursor(false) end
end)

on("new_hunt", function() target = nil; edited = {} end)

-- the creatures this panel edited get their size and AI back (definitions come back by themselves)
on("unload", function()
  for c, o in pairs(edited) do
    if c.valid then
      c.scale = o.scale
      c.ai = o.ai
    end
  end
end)

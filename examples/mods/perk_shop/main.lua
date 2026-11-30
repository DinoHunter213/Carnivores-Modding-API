-- Perk Shop: kills earn points, and a shop page in the game's own style sells perks that change the game's values: the
-- hunter's speed, jump, healing and health, every weapon's power and rounds. Points and perks are saved between
-- sessions; a bought perk can be switched off and on again.
-- Shows (API 3): the hunter's overrides (player.speed, jumpPower, regenRate, maxHealth), weapon definitions
-- (weapons.get), the journal (switched off, the mod leaves the game's own values behind by itself), menu.page with a
-- list and a button, menu.button in the main menu and the hunt's menu, the gui event with the game's font, saved data
-- (mod.save), cancelling player_death, a touch button.

local data = mod.load() or {}
data.points = data.points or 0
data.perks = data.perks or {}           -- perk id -> true (bought, on) or false (bought, switched off)

-- each weapon's own values, read before a perk changes them
local base = {}
for _, w in ipairs(weapons.list()) do base[w.id] = { power = w.power, ammo = w.ammo } end
local function eachWeapon(fn)
  for id, b in pairs(base) do fn(weapons.get(id), b) end
end

-- apply(on): the perk's change, or (on = false) the game's own value again; nil gives the hunter's overrides back
local PERKS = {
  { id = "sprint", name = "Sprinter", cost = 40, text = "You walk, run and swim 30% faster.",
    apply = function(on) player.speed(on and 1.3 or nil) end },
  { id = "jump", name = "Spring legs", cost = 30, text = "You jump 60% higher.",
    apply = function(on) player.jumpPower(on and 1.6 or nil) end },
  { id = "medic", name = "Field medic", cost = 50, text = "Your wounds heal three times as fast.",
    apply = function(on) player.regenRate(on and 12 or nil) end },
  { id = "tough", name = "Thick hide", cost = 80, text = "Half again as much health.",
    apply = function(on) player.maxHealth(on and 192 or nil) end },
  { id = "heavy", name = "Heavy rounds", cost = 120, text = "Every weapon hits 50% harder.",
    apply = function(on) eachWeapon(function(w, b) w.power = on and b.power * 1.5 or b.power end) end },
  { id = "belt", name = "Ammo belt", cost = 60, text = "Half again as many rounds for every weapon, from the next hunt or resupply on.",
    apply = function(on) eachWeapon(function(w, b) w.ammo = on and math.floor(b.ammo * 1.5) or b.ammo end) end },
  { id = "life", name = "Second life", cost = 200, text = "Once a hunt, you survive an attack that would kill you.",
    apply = function() end },  -- player_death below
}
for _, p in ipairs(PERKS) do
  if data.perks[p.id] then p.apply(true) end
end

on("kill", function(e)
  if e.byHunter then
    local reward = e.creature.predator and 40 or 15
    data.points = data.points + reward
    mod.save(data)
    game.message("+" .. reward .. " points", 2, "yellow")
  end
end)

local lifeUsed = false
on("hunt_start", function() lifeUsed = false end)
on("player_death", function(e)
  if data.perks.life and not lifeUsed then
    lifeUsed = true
    e.cancelled = true
    game.message("Second life used!", 4, "orange")
  end
end)

-- the shop: a page in the game's style (positions in game units: the screen is 320 high), built when it opens
local shop, points, list, info, action
local chosen = 1

local function rowText(p)
  local owned = data.perks[p.id]
  return p.name .. "   " .. (owned == nil and p.cost .. " points" or owned and "ON" or "off")
end

local function rows()
  local t = {}
  for i, p in ipairs(PERKS) do t[i] = rowText(p) end
  return t
end

local function refresh()
  list:setRows(rows())
  local p, owned = PERKS[chosen], data.perks[PERKS[chosen].id]
  points:setText("Points: " .. data.points .. ".  A kill earns 15, a predator 40.")
  info:setText(p.name .. "\n\n" .. p.text)
  action:setText(owned == nil and "BUY" or owned and "SWITCH OFF" or "SWITCH ON")
  action:setEnabled(owned ~= nil or data.points >= p.cost)
end

local function press()
  local p = PERKS[chosen]
  if data.perks[p.id] == nil then
    if data.points < p.cost then return end
    data.points = data.points - p.cost
    data.perks[p.id] = true
  else
    data.perks[p.id] = not data.perks[p.id]
  end
  p.apply(data.perks[p.id])
  mod.save(data)
  refresh()
end

shop = menu.page("perk_shop:shop", {
  title = "Perk shop",
  onOpen = function()
    shop:clear()
    local w = menu.screen()
    points = shop:text("", { x = w / 2, y = 46, width = 400 })
    list = shop:list(rows(), function(i) chosen = i; refresh() end,
      { x = w / 2 - 105, y = 168, width = 210, rows = 7, selected = chosen })
    info = shop:text("", { x = w / 2 + 135, y = 100, width = 200 })
    action = shop:button("BUY", press, { x = w / 2 + 135, y = 250, sound = "menugo.wav" })
    refresh()
  end,
})

local function toggleShop()
  if shop:isOpen() then shop:close() else shop:open() end
end
keys.bind("P", function() if game.inHunt() then toggleShop() end end, { touch = { label = "PERKS" } })
menu.button("main", "PERKS", toggleShop, { sound = "menugo.wav" })
menu.button("game", "Perks", toggleShop)    -- the hunt's menu (Esc), beside ESCAPE / RESTART / OPTIONS

-- the points at the top of the hunt, beside its MENU tab (the corners hold the game's own HUD), in its yellow font
on("gui", function(e)
  if game.inHunt() and not e.menu then
    draw.text(e.width / 2 + 36, 6, data.points .. " points", "#ffe020", nil, "left", "ccra14")
  end
end)

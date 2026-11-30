-- Boss Rex: a giant armoured T-Rex with a boss health bar, a darker sky while it lives, and an enraged second phase.
-- In Ice Age (game.id() == "iceage") the boss is a giant mammoth with wolves at its side.
-- Shows (API 3): c.armor, the damage event for phases, c.moveSpeed / c.animSpeed and c:roar, a bite that hurts
-- instead of killing (creature_attack's e.damage), c.mood, world.weather; per-creature data (c.data), a top-of-screen
-- HUD, a touch button, cleaning up in unload, one mod for both games.

local BOSSES = {
  -- health: about six of its kind (the game's T-Rex has 1024, a mammoth 16); distance: where it appears
  dinohunter = { species = "trex", helper = "velociraptor", health = 6000, distance = 6000, name = "BOSS REX",
                 title = "the Boss Rex", Title = "The Boss Rex" },
  iceage = { species = "mammoth", helper = "wolf", health = 100, distance = 3500, name = "BOSS MAMMOTH",
             title = "the Boss Mammoth", Title = "The Boss Mammoth" },
}
local B = BOSSES[game.id()]
local boss = nil
local dark = false       -- the boss darkened the sky

local function alive(c) return c and c.valid and c.alive end

-- a darker, closer world while the boss lives: closer fog, and each light of the map times these red, green, blue
-- factors. The game puts the weather back by itself when the mod is switched off; the boss's death puts it back here
-- (world.weather:reset(): the map's own weather again)
local DARK = { skyColor = { 0.6, 0.4, 0.4 }, skyPlaneColor = { 0.45, 0.3, 0.3 }, sunColor = { 0.6, 0.55, 0.55 },
               shadowColor = { 0.6, 0.5, 0.5 } }
local function darken()
  local w = world.weather
  w.fogStart, w.fogEnd = w.fogStart * 0.3, w.fogEnd * 0.6
  for field, k in pairs(DARK) do
    local c = w[field]
    w[field] = { r = c.r * k[1], g = c.g * k[2], b = c.b * k[3], a = c.a }
  end
  dark = true
end
local function brighten()
  if dark then
    world.weather:reset()
    dark = false
  end
end

local function spawnBoss()
  if alive(boss) then
    game.message("The boss is already hunting you")
    return
  end
  boss = world.spawnNear(B.species, B.distance)
  if not boss then return end
  boss.scale = boss.scale * 1.8
  boss.health = B.health
  boss.armor = 0.75                                  -- thick skin: it takes three quarters of every damage
  boss.data.maxHealth = B.health
  boss.data.phase = 1
  boss.mood = "hunt"                                 -- straight at the hunter
  darken()
  game.message(B.Title .. " is coming...", 5, "red")
end

-- B on a PC; on a phone a BOSS button in the hunt that presses B
keys.bind("B", function()
  if game.inHunt() then spawnBoss() end
end, { touch = { label = "BOSS" } })

-- phase two below half health: bigger, faster, a roar, and helpers. The damage event comes for every damage (the
-- hunter's shots, other creatures, scripts), after the armour
local function enrage()
  boss.data.phase = 2
  boss.scale = boss.scale * 1.15
  boss.moveSpeed, boss.animSpeed = 1.3, 1.3          -- its AI moves and animates it 30% faster
  boss:roar()
  game.message(B.Title .. " is ENRAGED!", 5, "red")
  for i = 1, 3 do
    local helper = world.spawn(B.helper, boss.x + math.random(-800, 800), boss.z + math.random(-800, 800))
    if helper then helper.mood = "hunt" end
  end
end

on("damage", function(e)
  if e.creature == boss and boss.data.phase == 1 and boss.health - e.amount < boss.data.maxHealth / 2 then
    enrage()
  end
end)

-- its bite: a heavy blow while it is calm (the hunter has 128 health), the game's kill once it is enraged
on("creature_attack", function(e)
  if e.hunter and e.creature == boss and boss.data.phase == 1 then e.damage = 50 end
end)

-- dead (or taken away by a script): the sky clears
local function gone(e)
  if e.creature == boss then
    if e.byHunter then game.message("You killed " .. B.title .. "!", 8, "yellow") end
    boss = nil
    brighten()
  end
end
on("death", gone)
on("despawn", gone)

on("hunt_end", function() boss, dark = nil, false end)   -- the next map comes with its own weather

-- the mod switched off (or the scripts reloaded): its armour and speed go by themselves, the boss goes with them
on("unload", function()
  if alive(boss) then boss:remove() end
end)

on("draw", function(e)
  if not alive(boss) then return end
  local w = e.width * 0.5
  local x = (e.width - w) / 2
  local y = e.height * 0.14                           -- below the game's health bar and other mods' top lines
  local enraged = boss.data.phase == 2
  draw.text(e.width / 2, y, enraged and B.name .. "  (enraged)" or B.name, "white", 22, "center")
  draw.bar(x, y + 30, w, 16, boss.health / boss.data.maxHealth, enraged and "#ff3020" or "#d06020", "#000000aa")
  draw.text(e.width / 2, y + 50, math.floor(boss.distance / 128) .. " m away", "#dddddd", 16, "center")
end)

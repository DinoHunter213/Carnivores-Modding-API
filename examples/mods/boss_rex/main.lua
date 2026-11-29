-- Boss Rex: a giant T-Rex with a boss health bar, an enraged second phase and raptor helpers.
-- In Ice Age (game.id() == "iceage") the boss is a giant mammoth with wolves at its side.
-- Shows: per-creature data (c.data), the hit event changing damage, creature fields, sounds, a top-of-screen HUD,
-- one mod for both games.

local BOSSES = {
  -- health: about six of its kind (the game's T-Rex has 1024, a mammoth 16); distance: where it appears (a mammoth
  -- charges only within about 30 m, so it comes closer)
  dinohunter = { species = "trex", helper = "velociraptor", health = 6000, distance = 6000, name = "BOSS REX",
                 title = "the Boss Rex", Title = "The Boss Rex" },
  iceage = { species = "mammoth", helper = "wolf", health = 100, distance = 3500, name = "BOSS MAMMOTH",
             title = "the Boss Mammoth", Title = "The Boss Mammoth" },
}
local B = BOSSES[game.id()]
local boss = nil

local function spawnBoss()
  if boss and boss.valid and boss.alive then
    game.message("The boss is already hunting you")
    return
  end
  boss = world.spawnNear(B.species, B.distance)
  if not boss then return end
  boss.scale = boss.scale * 1.8
  boss.health = B.health
  boss.data.maxHealth = B.health
  boss.data.phase = 1
  boss:alert(60)
  game.message(B.Title .. " is coming...", 5, "red")
end

keys.bind("B", function()
  if game.inHunt() then spawnBoss() end
end)

on("hit", function(e)
  if e.creature ~= boss then return end
  e.damage = e.damage * 0.75                         -- thick skin
  local after = boss.health - e.damage
  if boss.data.phase == 1 and after < boss.data.maxHealth / 2 then
    boss.data.phase = 2
    boss.scale = boss.scale * 1.15
    game.message(B.Title .. " is ENRAGED!", 5, "red")
    boss:sound(0, 1)                                 -- its first sound (a roar for most species)
    for i = 1, 3 do
      local helper = world.spawn(B.helper, boss.x + math.random(-800, 800), boss.z + math.random(-800, 800))
      if helper then helper:alert() end
    end
  end
end)

on("kill", function(e)
  if e.creature == boss then
    game.message("You killed " .. B.title .. "!", 8, "yellow")
    boss = nil
  end
end)

on("draw", function(e)
  if not (boss and boss.valid and boss.alive) then return end
  local w = e.width * 0.5
  local x = (e.width - w) / 2
  local y = e.height * 0.1                            -- below other mods' top-of-screen lines
  draw.text(e.width / 2, y, boss.data.phase == 2 and B.name .. "  (enraged)" or B.name, "white", 22, "center")
  draw.bar(x, y + 30, w, 16, boss.health / boss.data.maxHealth, boss.data.phase == 2 and "#ff3020" or "#d06020", "#000000aa")
  draw.text(e.width / 2, y + 50, math.floor(boss.distance / 128) .. " m away", "#dddddd", 16, "center")
end)

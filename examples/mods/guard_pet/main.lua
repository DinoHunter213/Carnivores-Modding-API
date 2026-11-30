-- Guard Pet: a creature with a Lua brain that follows the hunter and fights the predators coming for him.
-- Shows: c.brain (a script's AI loop), c.tame, c:walkTo / c:runTo / c:idle, c:attack (one creature against another,
-- world fights off), c:stockAI (its own chase and bite), c:roar, c:jump, the creature_hunt / notice / death events,
-- player.aim(), cancelling hit, a HUD warning, touch buttons. Both games (Ice Age: a wolf).

local PETS = {
  dinohunter = { species = "utahraptor", text = "Your Utahraptor is here. It will guard you." },
  iceage = { species = "wolf", text = "Your wolf is here. It will guard you." },
}
local P = PETS[game.id()]

mod.setting("radius", 6000, { label = "Guard radius (units)", min = 2000, max = 12000 })
mod.setting("warnings", true, { label = "Show threat warnings" })

local pet = nil          -- the guard (nil before K, or once it is gone)
local lost = false       -- it died: gone for this hunt
local threat = nil       -- what it is fighting
local warning = nil      -- {text, until}
local leapt = false      -- one leap per attack

local function alive(c) return c and c.valid and c.alive end

local function warn(text, color)
  if mod.settings.warnings then warning = { text = text, color = color or "#ff5040", t = timer.now() + 3 } end
end

-- send the guard at a creature (the world's fight code drives its chase and bite through c:stockAI below)
local function sic(target, why)
  if not alive(pet) or not alive(target) or target == pet then return false end
  if pet:attack(target) then
    threat = target
    leapt = false
    pet:roar(target)
    warn(why .. ": " .. target.name, "#ffb030")
    return true
  end
  return false
end

-- the brain: runs every frame in place of its species' AI (the game still bleeds it, runs its fights and
-- creature_after_ai); `c` is the pet, `dt` the frame time
local function brain(c, dt)
  if alive(threat) and c.target == threat then
    -- a leap at it when it is close in front, then the species' own chase and bite (fights code: c:attack)
    local d = c:distanceTo(threat)
    if not leapt and d < 1400 and d > 700 then
      leapt = c:jump() or true
    end
    c:stockAI()
    return
  end
  threat = nil
  -- follow the hunter: run to catch up, walk when close, stand by him with its idles
  local x, _, z = player.pos()
  local d = c:distanceTo(x, z)
  if d > 2500 then
    c:runTo(x, z, { arrive = 600 })
  elseif d > 900 then
    c:walkTo(x, z, { arrive = 600 })
  else
    c:idle()
  end
end

local function summon()
  if not game.inHunt() then return end
  if lost then game.message("Your guard is gone for this hunt.", 3, "gray") return end
  if alive(pet) then
    local x, _, z = world.inFront(600)
    pet:teleport(x, z)  -- it comes back to you
    return
  end
  pet = world.spawnNear(P.species, 900)
  if not pet then return end
  pet.tame = true              -- it never notices, hunts or attacks the hunter
  pet.health = pet.health * 3  -- a sturdy guard
  pet.armor = 0.6
  pet.brain = brain
  pet.data.guard = true
  game.message(P.text, 4, "green")
end

-- G: attack the creature under the crosshair
local function command()
  if not alive(pet) then return end
  local kind, _, _, _, target = player.aim(30000)
  if target and target ~= pet then
    sic(target, "Attack")
  else
    pet:attack(nil)
    threat = nil
    game.message("Back to me!", 2, "white")
  end
end

keys.bind("K", summon, { touch = { label = "PET" } })
keys.bind("G", command, { touch = { label = "SIC" } })

-- predators coming for the hunter: the game's own detection (notice) and its hunt (creature_hunt)
local function guard(c, why)
  if not alive(pet) or alive(threat) or not alive(c) or c == pet or not c.predator then return end
  if c.distance and c.distance < mod.settings.radius then sic(c, why) end
end
on("creature_hunt", function(e) guard(e.creature, "Coming for you") end)
on("notice", function(e) guard(e.creature, "It noticed you") end)
-- and a look around every half second (predators already on their way when the guard arrived)
timer.every(0.5, function()
  if not alive(pet) or alive(threat) or not game.inHunt() then return end
  for _, c in ipairs(world.creatures({ radius = mod.settings.radius })) do
    if c ~= pet and c.predator and c.huntingPlayer then
      sic(c, "Coming for you")
      return
    end
  end
end)

-- the hunter's shots do not hurt it
on("hit", function(e)
  if e.creature == pet then e.cancelled = true end
end)

on("death", function(e)
  if e.creature == pet then
    lost = true
    pet = nil
    game.message("Your guard has fallen. It is gone for this hunt.", 5, "red")
  elseif e.creature == threat then
    warn("Threat down: " .. e.creature.name, "#80ff80")
  end
end)
on("despawn", function(e) if e.creature == pet then pet = nil end end)

on("hunt_start", function() pet, lost, threat, warning = nil, false, nil, nil end)
on("hunt_end", function() pet, threat = nil, nil end)

-- the HUD: the warning, a marker on the threat, the guard's health
on("draw", function(e)
  if not game.inHunt() then return end
  if warning and timer.now() < warning.t then
    draw.text(e.width / 2, e.height * 0.22, warning.text, warning.color, 28, "center")
  end
  if alive(threat) then
    local sx, sy = threat:screen()
    if sx then draw.circle(sx, sy - 10, 14, "#ff5040", 3) end
  end
  if alive(pet) then
    draw.text(20, e.height - 120, "Guard", "#c0ffc0", 18)
    draw.bar(20, e.height - 98, 140, 8, pet.health / pet.maxHealth, "#40d060")
  end
end)

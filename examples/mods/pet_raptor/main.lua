-- Pet Raptor: a tame Utahraptor (Ice Age: a wolf) that follows the hunter and stands by him when he stops.
-- Shows: a Lua brain (c.brain) that moves a creature with the game's own walking and running (c:walkTo, c:runTo),
-- standing with its idle animations (c:idle) and turning (c:turnToward); c.tame; cancelling hit; cleaning up in
-- unload; a touch button for phones; one mod for both games. Guard Pet is the bigger version of this mod.

-- the pet of each game (the Velociraptor has no idle animations: it could not stand still in a natural way)
local PETS = {
  dinohunter = { species = "utahraptor", name = "raptor" },
  iceage = { species = "wolf", name = "wolf" },
}
local P = PETS[game.id()]
local pet = nil

local function alive(c) return c and c.valid and c.alive end

-- the brain: runs every frame in place of its species' AI; c is the pet, dt the frame time
local function follow(c, dt)
  local x, _, z = player.pos()
  local d = c:distanceTo(x, z)
  if d > 2500 then
    c.data.resting = false
    c:runTo(x, z, { arrive = 700 })                     -- far behind: run (way finding, run animation, sound)
  elseif d > 1300 or not c.data.resting then
    local _, arrived = c:walkTo(x, z, { arrive = 700 })  -- walk up to the hunter...
    c.data.resting = arrived
  else
    c:idle()                                             -- ...then stand by him, playing its idles
    c:turnToward(x, z, 60)                               -- and keep an eye on him
  end
end

local function callPet()
  if not game.inHunt() then return end
  if alive(pet) then
    local x, _, z = world.inFront(700)
    pet:teleport(x, z)                                   -- lost it? It comes back to you
    return
  end
  pet = world.spawnNear(P.species, 900)
  if not pet then return end
  pet.tame = true                                        -- it never notices, hunts or attacks the hunter
  pet.brain = follow                                     -- our function instead of its species' AI
  game.message("Your " .. P.name .. " is here. Good boy.", 4, "green")
end

keys.bind("K", callPet, { touch = { label = "PET" } })   -- K on a PC, a PET button on a phone

-- your shots do not hurt it
on("hit", function(e)
  if e.creature == pet then e.cancelled = true end
end)

-- other predators can still kill it: then it is gone (K calls a new one)
on("death", function(e)
  if e.creature == pet then
    pet = nil
    game.message("Your " .. P.name .. " has died.", 4, "red")
  end
end)

-- the mod switched off (or the scripts reloaded): without its brain and tameness the pet would be a wild predator
-- next to the hunter, so it leaves with the mod
on("unload", function()
  if alive(pet) then pet:remove() end
end)

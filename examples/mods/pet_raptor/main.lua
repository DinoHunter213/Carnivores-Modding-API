-- Pet Raptor: a Velociraptor (Ice Age: a wolf) whose AI is switched off; the script makes it follow the hunter.
-- Shows: c.ai = false, choosing animations, c:move / c.yaw / c:animate, per-frame control, one mod for both games.

-- the pet of each game and its animations (the species tables of the modding reference: walk, run, first idle)
local PETS = {
  dinohunter = { species = "velociraptor", walk = 1, run = 0, idle = nil, text = "Your raptor is here. Good boy." },
  iceage = { species = "wolf", walk = 0, run = 1, idle = 2, text = "Your wolf is here. Good boy." },
}
local P = PETS[game.id()]
local pet, walk, run, idle = nil, nil, nil, nil

local function callPet()
  if pet and pet.valid and pet.alive then pet:remove() end
  pet = world.spawnNear(P.species, 800)
  if not pet then return end
  pet.ai = false                          -- the game's AI no longer moves it: we do
  pet.team = 0
  walk = pet:findAnim("walk") or P.walk   -- by name when the .cat names them, else the table above
  run = pet:findAnim("run") or P.run
  idle = pet:findAnim("idle") or pet:findAnim("stand") or P.idle or walk
  pet.anim = idle
  game.message(P.text, 4, "green")
end

keys.bind("K", function() if game.inHunt() then callPet() end end)

on("frame", function(e)
  if not (pet and pet.valid and pet.alive) or game.paused() then return end
  local x, _, z = player.pos()
  local d = pet:distanceTo(x, z)
  local wanted = idle
  if d > 600 then
    local speed = d > 2000 and 1400 or 450          -- units per second: run to catch up, walk when close
    wanted = d > 2000 and run or walk
    local goal = math.yaw(pet.x, pet.z, x, z)
    pet.yaw = pet.yaw + math.clamp(math.angleDiff(pet.yaw, goal), -240 * e.dt, 240 * e.dt)
    pet:move(speed * e.dt)
  end
  if pet.anim ~= wanted then pet.anim = wanted end
  pet:animate(e.dt)
end)

on("hunt_end", function() pet = nil end)

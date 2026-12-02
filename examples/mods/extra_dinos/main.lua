-- Extra Dinos: six new hunt species. Each lives in its own folder (model, animations, sounds, menu pictures) with
-- its behaviour in <id>/brain.lua; this file gives every creature of those species its brain: when it spawns, and to
-- the creatures already in the world when the scripts are (re)loaded in a hunt (F9, the Mods screen's Apply).
--
-- A brain module returns a table:
--   brain = function(c, dt)    runs every frame in place of the species' AI (see docs: Creature behaviour and AI)
--   spawn = function(c)        optional: once when a creature of the species appears (scale, senses, data)
-- and may listen to events itself with on(...). The brains built on brains/common.lua (the pack's shared brain
-- module: senses, events, states with time limits and a watchdog) return what its B.define makes.

local DINOS = {"compsognathus", "concavenator", "diplodocus", "therizinosaurus", "baryonyx", "giganotosaurus"}

local brains = {}
for _, id in ipairs(DINOS) do
  local ok, module = pcall(require, id .. ".brain")
  if ok and type(module) == "table" then
    brains[id] = module
  else
    print("Extra Dinos: no brain for " .. id .. " (" .. tostring(module) .. "): it keeps its base AI")
  end
end

local function give(c, module)
  if module.spawn then module.spawn(c) end
  if module.brain then c.brain = module.brain end
end

-- room for big bodies: the game places a group's members 1.25-2.5 m apart (right for its own dinosaurs), so a herd of
-- 24 m Diplodocus would appear inside each other. One that spawns closer than ROOM to another of its kind moves out
-- beside that one, 1 - 1.3 x ROOM away, onto ground its kind may stand on (the game's own test); its herd brain keeps
-- them together from there. (Only at spawn: a reload leaves the living where they are.)
local ROOM = {diplodocus = 32 * 128}

local function crowding(c, x, z, room)
  for _, other in ipairs(world.creatures({species = c.species})) do
    if other ~= c and other.alive and (other.x - x) ^ 2 + (other.z - z) ^ 2 < room * room then return other end
  end
end

local function makeRoom(c, room)
  local near = crowding(c, c.x, c.z, room)
  if not near then return end
  local a0 = math.random() * 2 * math.pi
  for k = 0, 11 do
    local a, r = a0 + k * math.pi / 6, room * (1 + 0.3 * math.random())
    local x, z = near.x + math.cos(a) * r, near.z + math.sin(a) * r
    if ai.goodPlace(x, z, c.type) and not crowding(c, x, z, room) then
      c.x, c.z, c.y = x, z, world.ground(x, z)
      return
    end
  end
end

on("spawn", function(e)
  local c = e.creature
  if ROOM[c.species] then makeRoom(c, ROOM[c.species]) end
  local module = brains[c.species]
  if module then give(c, module) end
end)

-- the scripts were (re)loaded during a hunt: a reload drops every creature's brain, so the living ones get theirs
-- again (a module that does this itself has already given it: those are left alone)
if game.inHunt() then
  for id, module in pairs(brains) do
    for _, c in ipairs(world.creatures({species = id})) do
      if c.alive and c.brain == nil then give(c, module) end
    end
  end
end

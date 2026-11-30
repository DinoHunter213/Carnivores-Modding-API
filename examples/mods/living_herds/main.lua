-- Living Herds: the herds come from populations.json (read for every hunt). The pack is placed here, because its
-- territory is chosen for each hunt: a stretch of land 16000-22000 units (125-170 m) from where the hunter starts
-- (farther out, or any dry land, when there is none), so the raptors do not smell him the moment the hunt begins.
local IA = game.id() == "iceage"
local PACK = IA and "wolf" or "velociraptor"
local PREY = IA and {"deer", "wildboar"} or {"parasaurolophus", "gallimimus"}
local NAME = IA and "wolves" or "raptors"

-- a place for the pack's territory: ground its species can stand on, 16000-22000 units away; near forests or water
-- there may be none, so farther out next, then any dry land at a distance
local TRIES = {
  {minHunterDistance = 16000, maxHunterDistance = 22000, species = PACK, maxSlope = 0.4},
  {minHunterDistance = 14000, maxHunterDistance = 30000, species = PACK},
  {minHunterDistance = 14000, species = PACK},   -- anywhere on the map its species can stand
  {minHunterDistance = 14000},                   -- any dry land
}
local function territoryPlace()
  for i, opts in ipairs(TRIES) do
    local x, z = world.randomPoint(opts)
    if x then
      if i > 1 then print(string.format("the %s' territory: fallback %d of %d", NAME, i, #TRIES)) end
      return x, z
    end
  end
end

on("hunt_start", function()
  local x, z = territoryPlace()
  if not x then
    print("no place for the " .. NAME .. "' territory on this map")
    return
  end
  local home = zone.circle("living:territory", x, z, 4500)
  population.add{
    id = "living:pack", species = PACK,
    pack = {size = {3, 4}, prey = PREY, huntRange = 7000, attackers = 1, turnTime = 5, territory = home.name,
            leash = 3000},
    where = {zone = home.name, minHunterDistance = 12000},   -- never right beside the hunter's start
  }
end)

on("hunt_end", function()
  population.remove("living:pack")  -- a new territory next hunt
end)

-- a word now and then about what the animals do (the console shows it too)
on("group_flee", function(e)
  if e.group.kind == "herd" and e.group.leader then
    local d = e.group.leader.distance
    if d and d < 12000 then game.message(string.format("A herd of %s flees (%d m away)", e.group.leader.name, math.floor(d / 128))) end
  end
end)
on("group_hunt", function(e)
  if e.group.rule == "living:pack" then
    game.message(e.hunter and ("The " .. NAME .. " are hunting you!") or ("The " .. NAME .. " are on the hunt"))
  end
end)
on("group_kill", function(e)
  if e.group.rule == "living:pack" then print("the " .. NAME .. " killed a " .. e.creature.name) end
end)

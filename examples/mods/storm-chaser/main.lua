-- Storm Chaser: the hunt's weather changes by itself. Clouds gather, a thunderstorm rolls in over a minute with rain and
-- lightning, then it clears; later fog, or snow (Ice Age: snow and a blizzard, then a storm). F3 switches to the next
-- weather (phone: WEATHER), F4 calls a lightning strike somewhere ahead (STRIKE), F5 stops and restarts the changes
-- (AUTO). Lightning close by gets a message.
-- Shows (API 4): weather.set with fades, weather.current, weather.strike, the lightning event; keys with touch buttons;
-- the map's own weather back by itself when the mod is switched off.

local IA = game.id() == "iceage"

-- the program: each step fades to a preset in `fade` seconds and keeps it `hold` seconds
local PROGRAM = IA and {
  {preset = "map", fade = 0, hold = 30},
  {preset = "overcast", fade = 30, hold = 30},
  {preset = "snow", fade = 40, hold = 60},
  {preset = "blizzard", fade = 30, hold = 40},
  {preset = "overcast", fade = 40, hold = 30},
  {preset = "storm", fade = 60, hold = 90},
  {preset = "clear", fade = 60, hold = 90},
} or {
  {preset = "map", fade = 0, hold = 30},
  {preset = "overcast", fade = 30, hold = 30},
  {preset = "storm", fade = 60, hold = 90},
  {preset = "rain", fade = 30, hold = 60},
  {preset = "clear", fade = 60, hold = 90},
  {preset = "fog", fade = 40, hold = 60},
  {preset = "clear", fade = 40, hold = 90},
}
-- F3 goes through these
local CYCLE = {"clear", "overcast", "rain", "storm", "fog", "snow", "blizzard", "map"}

local step, auto, timerId = 0, true, nil
local strikes, closest = 0, nil

local function say(text, color) game.message(text, 4, color or "#c8d8ff") end

local function nextStep()
  timerId = nil
  if not auto or not game.inHunt() then return end
  step = step % #PROGRAM + 1
  local s = PROGRAM[step]
  weather.set(s.preset, s.fade)
  if s.fade > 0 then say("The weather turns: " .. s.preset .. " in " .. s.fade .. " s") end
  timerId = timer.after(s.fade + s.hold, nextStep)
end

local function startProgram()
  if timerId then timer.cancel(timerId) end
  step = 0
  nextStep()
end

on("hunt_start", function()
  strikes, closest = 0, nil
  auto = true
  startProgram()
end)

-- F3: the next weather of the list, over 8 seconds (the program pauses)
keys.bind("F3", function()
  if not game.inHunt() then return end
  auto = false
  if timerId then timer.cancel(timerId); timerId = nil end
  local now = weather.current().preset
  local i = 0
  for k, name in ipairs(CYCLE) do if name == now then i = k end end
  local preset = CYCLE[i % #CYCLE + 1]
  weather.set(preset, 8)
  say("Weather: " .. preset .. " (F5: back to the automatic changes)")
end, {touch = {label = "WEATHER"}})

-- F4: a strike half a kilometre to two kilometres ahead
keys.bind("F4", function()
  if not game.inHunt() then return end
  local x, _, z = player.pos()
  local fx, fz = player.forward()
  local d = math.random(64000, 256000)
  local side = math.random(-30000, 30000)
  weather.strike(x + fx * d - fz * side, z + fz * d + fx * side)
end, {touch = {label = "STRIKE"}})

-- F5: the automatic changes off / on again (from the start of the program)
keys.bind("F5", function()
  if not game.inHunt() then return end
  auto = not auto
  if auto then
    startProgram()
    say("Automatic weather on")
  else
    if timerId then timer.cancel(timerId); timerId = nil end
    say("Automatic weather off: it stays " .. weather.current().preset)
  end
end, {touch = {label = "AUTO"}})

-- every strike, the game's random ones and F4's: a message when it is close (distances: 128 units = 1 m)
on("lightning", function(e)
  strikes = strikes + 1
  local metres = math.floor(e.distance / 128)
  if not closest or metres < closest then closest = metres end
  if metres < 400 then
    say(string.format("Lightning %d m away! Thunder in %.1f s", metres, e.delay), "#fff0a0")
  end
end)

on("hunt_end", function()
  if timerId then timer.cancel(timerId); timerId = nil end
  if strikes > 0 then print(string.format("%d strikes this hunt, the closest %d m away", strikes, closest)) end
end)

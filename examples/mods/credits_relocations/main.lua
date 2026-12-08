-- Credits & Relocations: your account's credits set to any amount, relocations without the wait, and as many of them
-- as you like.
--
-- The mod menu's Credits tab (F1; a phone: MODS, Mod menu) sets the credits and adds relocations. The Settings tab has
-- the wait between relocations (0: none; the game waits 60 seconds) and, in Dinosaur Hunter, a switch that gives back
-- every relocation you use. Ice Age does not count relocations (they are free there): only the wait applies.
--
-- Shows: the saved profile (profile.credits, profile.relocations: written like a purchase, every write logged), a hunt
-- rule as a session value (hunt.rules.relocateDelay: the game's own again when the mod is off), hunt.relocateCooldown,
-- mod.setting and the setting event, ui.panel with ui.inputInt (API 3).

local IA = game.id() == "iceage"
local MAX_CREDITS, MAX_RELOCATIONS = 999999999, 999999

mod.setting("wait", 0, {label = "Seconds between relocations", min = 0, max = 60,
  help = "How long the map's RELOCATE waits after a relocation. 0: not at all; 60: the game's own wait."})
if not IA then
  mod.setting("keep", false, {label = "Never run out of relocations",
    help = "Every relocation you use is given back, so the count never goes down."})
end

-- ---------------------------------------------------------------------------------------------------------------
-- the wait: a session rule the game uses for every relocation from now on; switched off, the mod leaves the game's

local function applyWait()
  hunt.rules.relocateDelay = mod.settings.wait
  if game.inHunt() and hunt.relocateCooldown() > mod.settings.wait then
    hunt.relocateCooldown(mod.settings.wait)  -- (a wait already running is cut short too)
  end
end

applyWait()
on("hunt_start", applyWait)

-- ---------------------------------------------------------------------------------------------------------------
-- relocations (Dinosaur Hunter): the profile's count, which every relocation lowers by one

local keepAt = nil  -- "never run out": the count to keep (at least 1, or the map's RELOCATE refuses)

local function startKeeping()
  keepAt = (not IA and mod.settings.keep) and math.max(1, profile.relocations()) or nil
end

local function addRelocations(n)
  local count = math.min(MAX_RELOCATIONS, profile.relocations() + n)
  profile.relocations(count)
  if keepAt then keepAt = math.max(keepAt, count) end
end

startKeeping()
on("setting", function(e)
  if e.mod ~= mod.id then return end
  if e.key == "wait" then applyWait() end
  if e.key == "keep" then startKeeping() end
end)

on("frame", function()
  if keepAt and game.inHunt() and profile.relocations() < keepAt then
    profile.relocations(keepAt)  -- (a relocation was used: given back)
  end
end)

-- ---------------------------------------------------------------------------------------------------------------
-- the mod menu's tab

local function thousands(n)
  local s = tostring(math.floor(n))
  return (s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
end

local function setCredits(n)
  profile.credits(math.max(0, math.min(MAX_CREDITS, math.floor(n))))
end

local amount, adding = nil, 10  -- the fields: the credits SET gives (it starts at the account's), relocations to add

ui.panel("Credits", function()
  local have = profile.credits()
  ui.heading("Credits")
  ui.text("Your account: " .. thousands(have) .. " credits")
  local typed = ui.inputInt("Credits##amount", amount or have, 1000)
  amount = math.max(0, math.min(MAX_CREDITS, typed))
  ui.sameLine()
  if ui.button("Set") then setCredits(amount) end
  for i, step in ipairs({1000, 10000, 100000, 1000000}) do
    if i > 1 then ui.sameLine() end
    if ui.button("+" .. thousands(step)) then
      setCredits(have + step)
      amount = profile.credits()
    end
  end

  ui.heading("Relocations")
  if IA then
    ui.textWrapped("Ice Age does not count relocations: the map's RELOCATE is free in every hunt.")
  else
    ui.text("You have " .. thousands(profile.relocations()) .. " relocations.")
    local typed = ui.inputInt("Relocations##add", adding)
    adding = math.max(1, math.min(MAX_RELOCATIONS, typed))
    ui.sameLine()
    if ui.button("Add") then addRelocations(adding) end
    if keepAt then ui.textDisabled("Never running out: every relocation you use is given back.") end
  end
  local wait = mod.settings.wait
  ui.text("Wait between relocations: " .. (wait == 0 and "none" or (wait .. " seconds")))
  if game.inHunt() and hunt.relocateCooldown() > 0 then
    ui.sameLine()
    ui.textDisabled(string.format("(the next in %.0f s)", hunt.relocateCooldown()))
  end
  ui.textDisabled("The wait" .. (IA and "" or " and \"never run out\"") .. ": the Settings tab.")
end)

-- Clean HUD: changes the game's own HUD. No MENU tab (Esc opens the menu, and closes it again), the ammo count replaced
-- by a counter of its own (loaded / total) in the game's HUD font, the compass bigger and higher, and H hides every part
-- of the HUD for screenshots (also HIDE HUD in the hunt's menu, and a HUD button on a phone).
-- Shows: hud.hide / hud.offset / hud.scale, player.ammo, the back event, settings that apply at once; and API 3: the gui
-- event (drawing inside the game's own GUI with its fonts), a cell in the hunt's menu (menu.button "game"),
-- hud.closeMenu, a touch button for the key.

mod.setting("menuTab", false, { label = "Show the MENU tab" })
mod.setting("ammo", true, { label = "Own ammo counter" })
mod.setting("compassSize", 1.4, { label = "Compass size", min = 0.5, max = 3 })
mod.setting("compassUp", 0, { label = "Compass higher by", min = 0, max = 400 })

local screenshot = false  -- everything hidden

local function apply()
  hud.reset()
  if screenshot then
    hud.hide("all")
    return
  end
  if not mod.settings.menuTab then hud.hide("menu") end
  if mod.settings.ammo then hud.hide("ammo") end
  hud.scale("compass", mod.settings.compassSize)
  hud.offset("compass", 0, -mod.settings.compassUp)
end
apply()

local function setScreenshot(on)
  screenshot = on
  apply()
end

on("setting", function(e)
  if e.mod == mod.id then apply() end
end)

-- H on a PC; on a phone a HUD button (it shows while nothing covers the 3D view)
keys.bind("H", function()
  if game.inHunt() then setScreenshot(not screenshot) end
end, { touch = { label = "HUD" } })

-- the same from the hunt's menu (ESCAPE / RESTART / OPTIONS): one more cell of the game's kind, which closes the menu
menu.button("game", "HIDE HUD", function()
  hud.closeMenu()
  setScreenshot(true)
end)

-- Esc while the HUD is hidden brings it back instead of opening the menu
on("back", function(e)
  if screenshot and game.inHunt() and not e.menuOpen then
    setScreenshot(false)
    e.cancelled = true
  end
end)

-- the ammo counter, drawn in the game's own GUI pass: its yellow HUD font, in game units (the screen is 320 high),
-- under the game's popups like the count it replaces
on("gui", function(e)
  if screenshot or not (mod.settings.ammo and game.inHunt()) or hud.menuOpen() then return end
  local total, loaded = player.ammo()
  if not total then return end
  local text = string.format("%d / %d", loaded, total)
  local w, h = draw.textSize(text, 16, "ccra14")
  local x, y = e.width - 14, e.height - 34
  draw.fillRect(x - w - 8, y - 4, w + 16, h + 8, { 0, 0, 0, 0.45 }, 4)
  draw.text(x, y, text, total == 0 and "#ff6040" or "#ffd040", 16, "right", "ccra14")
end)

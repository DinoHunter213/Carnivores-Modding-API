-- Clean HUD: changes the game's own HUD. No MENU tab (Esc opens the menu, and closes it again), the ammo count replaced
-- by a counter of its own (loaded / total), the compass bigger and higher, and H hides every part of the HUD for
-- screenshots. Shows: hud.hide / hud.offset / hud.scale, player.ammo, the back event, settings that apply at once.

mod.setting("menuTab", false, { label = "Show the MENU tab" })
mod.setting("ammo", true, { label = "Own ammo counter" })
mod.setting("compassSize", 1.4, { label = "Compass size", min = 0.5, max = 3 })
mod.setting("compassUp", 0, { label = "Compass higher by", min = 0, max = 400 })

local screenshot = false  -- H: everything hidden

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

on("setting", function(e)
  if e.mod == mod.id then apply() end
end)

keys.bind("H", function()
  if not game.inHunt() then return end
  screenshot = not screenshot
  apply()
end)

-- Esc while the HUD is hidden brings it back instead of opening the menu
on("back", function(e)
  if screenshot and game.inHunt() and not e.menuOpen then
    screenshot = false
    apply()
    e.cancelled = true
  end
end)

on("draw", function(e)
  if screenshot or not (mod.settings.ammo and game.inHunt()) or hud.menuOpen() then return end
  local total, loaded = player.ammo()
  if not total then return end
  local text = string.format("%d / %d", loaded, total)
  local w = draw.textSize(text, 26)
  local x, y = e.width - 28, e.height - 58
  draw.fillRect(x - w - 18, y - 8, w + 32, 44, { 0, 0, 0, 0.45 }, 8)
  draw.text(x, y, text, total == 0 and "#ff6040" or "#ffd040", 26, "right")
end)

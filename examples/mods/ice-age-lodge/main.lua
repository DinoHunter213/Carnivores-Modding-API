-- The hunting lodge: a page in the game's own style (its background, fonts, buttons) opened from a LODGE button in the
-- main menu. It lists the animals of the hunt menu, the Dire Wolf of this mod's content pack among them, and shows the
-- chosen one's menu picture, price and score. Positions are game units: the screen is 320 high, y from the top.
local lodge             -- the page (below)
local animals = {}      -- the hunt menu's animals, as the content registry has them
local shown = 1         -- the one picked in the list

local function collect()
  animals = {}
  for _, s in ipairs(content.species()) do
    if s.hunt and not s.hidden then animals[#animals + 1] = s end
  end
  table.sort(animals, function(a, b) return a.price < b.price end)
end

local list, details
local function show(i)
  shown = i
  local s = animals[i]
  if not s then return end
  details:setText(string.format("%s\n\nPrice: %d credits\nScore: %d\nHealth: %d", s.name, s.price,
    math.floor(s.score + 0.5), math.floor(s.health + 0.5)))
end

local function build()
  lodge:clear()
  collect()
  local w, h = menu.screen()
  local rows = {}
  for _, s in ipairs(animals) do rows[#rows + 1] = s.name end
  lodge:text("The animals of the hunt menu, cheapest first. Pick one.", {y = 46, x = w / 2, width = 360})
  list = lodge:list(rows, function(i) show(i) end, {x = w / 2 - 110, y = 168, width = 200, rows = 7, selected = shown})
  details = lodge:text("", {x = w / 2 + 120, y = 190, align = "left", width = 150})
  show(shown)
end

lodge = menu.page("lodge", {
  title = "Hunting lodge",
  onOpen = build,
  -- the chosen animal's menu cell, drawn with the game's renderer above the details
  draw = function()
    local s = animals[shown]
    if not s or s.icon == "" then return end
    local w = menu.screen()
    draw.sprite(s.icon, w / 2 + 165, 130, {center = true, scale = 0.9, color = s.iconColor})
  end,
})

menu.button("main", "LODGE", function() lodge:open() end, {sound = "menugo.wav"})

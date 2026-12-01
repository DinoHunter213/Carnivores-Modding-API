-- Shader Lab: the shader API (API 4) in one window. F8 (LAB on a phone) opens it; it is also a tab of the mod menu (F1).
-- Shows: shader.world / shader.screen / shader.targets (:set, :get, :reset), shader.files, shader.source,
-- shader.setSource and shader.revert, ui.window with tabs, sliders, combo boxes, colour pickers and a text editor, and
-- the draw event for the VHS camcorder text.

local W, S, T = shader.world, shader.screen, shader.targets

-- ---- presets: each starts from the game's own picture ----
local PRESETS = {
  {"Original", {}, {}},
  {"Night vision", {vision = "night"}, {vignette = 0.9, grain = 0.35, bloom = 0.4, bloomThreshold = 0.5}},
  {"Thermal", {vision = "thermal"}, {blur = 1, grain = 0.1}},
  {"Film noir", {saturation = 0, contrast = 1.25, exposure = 0.3}, {vignette = 0.8, grain = 0.25, letterbox = 0.1}},
  {"Old photo", {sepia = 1, contrast = 0.85}, {vignette = 1, grain = 0.3, blur = 0.6}},
  {"PS1", {snap = 80, posterize = 24, dither = 1}, {pixelate = 3}},
  {"Comic book", {toon = 5, saturation = 1.5, contrast = 1.15}, {outlines = 0.9, outlineThreshold = 0.35}},
  {"CRT arcade", {}, {barrel = 0.6, scanlines = 0.7, crtMask = 0.6, chromatic = 2, vignette = 0.6, bloom = 0.3}},
  {"Drunk", {wobble = 1, wave = 0.15, waveFrequency = 3}, {ghost = 18, blur = 1, haze = 0.6}},
  {"Dreamy", {temperature = 0.4, saturation = 1.15, exposure = -0.2}, {bloom = 0.5, bloomThreshold = 0.6, blur = 1, vignette = 0.5}},
  {"Sonar", {sonarStrength = 1.2, sonarSpeed = 6000, exposure = -0.8, saturation = 0.3}, {scanlines = 0.3}},
  {"Toxic", {hue = 120, saturation = 1.8, contrast = 1.2}, {chromatic = 3, haze = 0.3}},
  {"Underwater", {fogAmount = 0.9, fog = {0.05, 0.35, 0.45}, fogStart = 500, fogEnd = 9000, tintAmount = 0.6,
                  tint = {0.3, 0.8, 1}, wave = 0.04, waveFrequency = 12}, {haze = 1}},
  {"Pixel art", {posterize = 6, dither = 1, saturation = 1.3}, {pixelate = 6}},
  {"Rainbow", {vision = "rainbow", visionMix = 0.75}, {bloom = 0.5}},
  {"Blueprint", {vision = "blueprint"}, {outlines = 0.7, outlineColor = {0.9, 0.97, 1}, outlineThreshold = 0.3, vignette = 0.4}},
  {"Matrix", {vision = "matrix"}, {scanlines = 0.4, bloom = 0.6, bloomThreshold = 0.3}},
  {"Tiny planet", {curve = 1.6, saturation = 1.3}, {vignette = 0.4}},
  {"Kaleidoscope", {saturation = 1.5, hue = 40}, {kaleidoscope = 8}},
  {"Melting", {melt = 0.6, wave = 0.05, temperature = 0.8}, {haze = 0.8}},
}
local presetNames = {}
for i, p in ipairs(PRESETS) do presetNames[i] = p[1] end
local preset = 1

local function applyPreset(i)
  local vhs = S.vhs                    -- the VHS button is its own switch: presets keep it
  W:reset() S:reset()
  W:set(PRESETS[i][2]) S:set(PRESETS[i][3])
  S.vhs = vhs and i ~= 1               -- Original: the tape too
  preset = i
end

-- ---- widgets bound to a field ----
local function slider(t, key, label, min, max, fmt)
  local v, changed = ui.slider(label, t[key], min, max, fmt or "%.2f")
  if changed then t[key] = math.max(min, math.min(max, v)) end
end
local function color(t, key, label)
  local c, changed = ui.color(label, t[key])
  if changed then t[key] = c end
end
local function check(t, key, label)
  local v, changed = ui.checkbox(label, t[key])
  if changed then t[key] = v end
end

local VISIONS = {"none", "night", "thermal", "depth", "rainbow", "blueprint", "matrix"}
local VISION_LABELS = {"None", "Night vision", "Thermal", "Depth", "Rainbow", "Blueprint", "Matrix"}

local function colourTab()
  slider(W, "exposure", "Exposure (stops)", -3, 3)
  slider(W, "brightness", "Brightness", -0.5, 0.5)
  slider(W, "contrast", "Contrast", 0, 3)
  slider(W, "saturation", "Saturation", 0, 3)
  slider(W, "gamma", "Gamma", 0.3, 3)
  slider(W, "hue", "Hue shift", -180, 180, "%.0f deg")
  slider(W, "temperature", "Temperature", -1, 1)
  slider(W, "tintAmount", "Tint", 0, 1)
  color(W, "tint", "Tint colour")
  slider(W, "pulse", "Pulse", 0, 1)
  slider(W, "pulseSpeed", "Pulse speed", 0.1, 8, "%.1f Hz")
end

local function styleTab()
  local index = 1
  for i, name in ipairs(VISIONS) do if W.vision == name then index = i end end
  local chosen, changed = ui.combo("Vision", index, VISION_LABELS)
  if changed then W.vision = VISIONS[chosen] end
  slider(W, "visionMix", "Vision mix", 0, 1)
  slider(W, "toon", "Toon bands", 0, 8, "%.0f")
  slider(W, "posterize", "Posterize", 0, 32, "%.0f levels")
  slider(W, "dither", "Dither", 0, 2)
  slider(W, "sepia", "Sepia", 0, 1)
  slider(W, "invert", "Invert", 0, 1)
  ui.heading("Fog")
  slider(W, "fogAmount", "Fog", 0, 1)
  color(W, "fog", "Fog colour")
  slider(W, "fogStart", "Fog start", 0, 40000, "%.0f")
  slider(W, "fogEnd", "Fog end", 0, 40000, "%.0f")
  ui.heading("Sonar")
  slider(W, "sonarStrength", "Sonar", 0, 3)
  color(W, "sonar", "Sonar colour")
  slider(W, "sonarSpeed", "Sonar speed", 0, 20000, "%.0f")
  slider(W, "sonarWidth", "Sonar width", 20, 3000, "%.0f")
  slider(W, "depthRange", "Depth range", 1000, 40000, "%.0f")
end

local function shapeTab()
  slider(W, "wave", "Wave", 0, 0.5)
  slider(W, "waveFrequency", "Wave frequency", 0.5, 40)
  slider(W, "waveSpeed", "Wave speed", 0, 10)
  slider(W, "curve", "World curve", -2, 2)
  slider(W, "wobble", "Wobble", 0, 3)
  slider(W, "twist", "Twist", -3, 3)
  slider(W, "melt", "Melt", 0, 1)
  slider(W, "stretchX", "Stretch X", 0.25, 2.5)
  slider(W, "stretchY", "Stretch Y", 0.25, 2.5)
  slider(W, "shake", "Shake", 0, 2)
  slider(W, "snap", "PS1 snap", 0, 240, "%.0f")
end

local function screenTab()
  slider(S, "pixelate", "Pixelate", 0, 24, "%.0f px")
  slider(S, "blur", "Blur", 0, 6, "%.1f px")
  slider(S, "sharpen", "Sharpen", 0, 3)
  slider(S, "chromatic", "Chromatic", 0, 12, "%.1f px")
  slider(S, "bloom", "Bloom", 0, 2)
  slider(S, "bloomThreshold", "Bloom threshold", 0, 1)
  slider(S, "outlines", "Outlines", 0, 1)
  color(S, "outlineColor", "Outline colour")
  slider(S, "outlineThreshold", "Outline threshold", 0.02, 1)
  slider(S, "halftone", "Halftone", 0, 16, "%.0f px")
  slider(S, "barrel", "Barrel / CRT", -1, 1.5)
  slider(S, "vignette", "Vignette", 0, 1.5)
  slider(S, "grain", "Film grain", 0, 1)
  slider(S, "scanlines", "Scanlines", 0, 1)
  slider(S, "crtMask", "CRT mask", 0, 1)
  slider(S, "jitter", "Jitter", 0, 3)
  slider(S, "haze", "Heat haze", 0, 3)
  slider(S, "ghost", "Double vision", 0, 40, "%.0f px")
  slider(S, "zoomBlur", "Zoom blur", 0, 2)
  slider(S, "kaleidoscope", "Kaleidoscope", 0, 16, "%.0f")
  slider(S, "letterbox", "Letterbox", 0, 0.3)
  check(S, "mirror", "Mirror") ui.sameLine() check(S, "flip", "Upside down")
end

local TARGETS = {{"terrain", "Terrain"}, {"water", "Water"}, {"models", "Models (dinosaurs, objects, weapons)"},
                 {"plants", "Plants and sprites"}, {"sky", "Sky"}, {"particles", "Particles"},
                 {"shadows", "Shadows"}, {"interface", "Interface (menus, HUD, compass)"}}
local function targetsTab()
  ui.textDisabled("The world effects change these shader groups:")
  local counts = {}
  for _, p in ipairs(shader.programs()) do counts[p.target] = (counts[p.target] or 0) + 1 end
  for _, t in ipairs(TARGETS) do check(T, t[1], string.format("%s (%d)", t[2], counts[t[1]] or 0)) end
  ui.separator()
  ui.textDisabled(#shader.programs() .. " programs, " .. #shader.files() .. " shader files")
end

-- ---- the editor: a game shader's GLSL, changed while the game runs ----
local files, fileIndex, text, message, failed = nil, 1, nil, nil, false
local function editorTab()
  files = files or shader.files()
  if #files == 0 then ui.textDisabled("No shaders loaded yet.") return end
  local i, changed = ui.combo("File", fileIndex, files)
  if changed or not text then fileIndex, text, message = i, shader.source(files[i]), nil end
  text = ui.inputMultiline("##glsl", text, -1, 320)
  if ui.button("Compile") then
    local ok, err = shader.setSource(files[fileIndex], text)
    failed, message = not ok, ok and "Compiled: the game draws with it now." or err
  end
  ui.sameLine()
  if ui.button("Revert to the game's") then
    shader.revert(files[fileIndex])
    text, failed, message = shader.source(files[fileIndex]), false, "The game's own shader again."
  end
  if message then
    ui.textColored(failed and "#ff7070" or "#80ff80", failed and ("Refused, the game keeps the last good one:\n" .. message) or message)
  else
    ui.textWrapped("Change the GLSL and press Compile. A shader that does not compile is refused with the error.")
  end
end

-- ---- the window ----
local function lab()
  local chosen, changed = ui.combo("Preset", preset, presetNames)
  if changed then applyPreset(chosen) end
  ui.sameLine()
  if ui.smallButton("Reset") then applyPreset(1) end
  if ui.button(S.vhs and "VHS  ON" or "VHS") then S.vhs = not S.vhs end
  if ui.hovered() then ui.tooltip("An old tape: wobble, smeared colour, tracking noise, PLAY and the date") end
  ui.tabs("lab", function()
    ui.tab("Colour", colourTab)
    ui.tab("Style", styleTab)
    ui.tab("Shape", shapeTab)
    ui.tab("Screen", screenTab)
    ui.tab("Targets", targetsTab)
    ui.tab("Editor", editorTab)
  end)
end

local open = false
local function toggle()
  open = not open
  ui.cursor(open)
end
keys.bind("F8", toggle, {touch = {label = "LAB"}})
ui.panel("Shader Lab", lab)

-- the camcorder text of an old tape
local MONTHS = {"JAN.", "FEB.", "MAR.", "APR.", "MAY", "JUN.", "JUL.", "AUG.", "SEP.", "OCT.", "NOV.", "DEC."}
local function camcorder(e)
  local size = e.height / 15
  local x, y = e.height * 0.06, e.height * 0.06
  draw.text(x, y, "PLAY", "#f0f0ea", size)
  local w = draw.textSize("PLAY ", size)
  local h = size * 0.62
  draw.fillTriangle(x + w, y + size * 0.18, x + w, y + size * 0.18 + h, x + w + h * 0.9, y + size * 0.18 + h / 2, "#f0f0ea")
  draw.text(x, y + size * 1.1, "SP", "#f0f0ea", size)
  local t = os.date("*t")
  local hour = (t.hour + 11) % 12 + 1
  draw.text(x, e.height - y - size * 2.1, string.format("%s %2d:%02d", t.hour < 12 and "AM" or "PM", hour, t.min), "#f0f0ea", size)
  draw.text(x, e.height - y - size * 1.05, string.format("%s %2d %d", MONTHS[t.month], t.day, t.year), "#f0f0ea", size)
end

on("draw", function(e)
  if S.vhs then camcorder(e) end
  if open then
    open = ui.window("Shader Lab", lab, {x = e.width - 400, y = 20, w = 380, h = 600, closable = true})
    if not open then ui.cursor(false) end
  end
end)

-- other mods (and the tests) can use the lab: mods.get("shader_lab").preset("CRT arcade")
mod.exports = {
  presets = presetNames,
  preset = function(name)
    for i, n in ipairs(presetNames) do if n == name then applyPreset(i) return true end end
    return false
  end,
  open = function(on) if on ~= open then toggle() end end,
}

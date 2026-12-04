-- Flashlight & Weather: Nightfall's flashlight in every hunt, and the hunt's weather from the mod menu.
--
-- F turns the flashlight on and off (a phone: the flashlight button, drawn like the game's own). It is Nightfall's: a
-- small round spot with a hot centre and a soft edge that follows your view a moment late, a torch in the hand; it
-- clicks; it runs on a battery that drains while it shines and charges while it is off (the meter top left shows while
-- it matters; the mod's settings switch the battery off); now and then it stutters, often on a low battery. In
-- daylight it is faint; at night and in the dark weathers it lights your way.
--
-- The mod menu's Weather tab (F1; a phone: MODS, Mod menu) sets the hunt's weather: a preset fades in, among them
-- Nightfall's black, rainy night; then the rain, the clouds, the lightning, the snow, how far you see and how dark it
-- is, one by one. What you choose stays for your next hunts, until "The map's own weather".
--
-- Shows: shader.post with uniforms set every frame and shader.world grading; weather.set fades and weather.strike;
-- mod.setting, mod.save / mod.load; ui.panel; a touch button with an icon (API 5; older games show a LIGHT button).

local IA = game.id() == "iceage"

-- ---------------------------------------------------------------------------------------------------------------
-- the flashlight (Nightfall's)

mod.setting("battery", true, {label = "Flashlight battery",
  help = "On: the light drains a battery and charges while it is off, as in Nightfall. Off: it shines as long as you like."})

-- the beam: a hot centre, a soft edge, a faint ring of the reflector; it only adds light. The same pass darkens the
-- screen's edges in the dark weathers (one full-screen pass costs the least on a phone).
local beam = shader.post([[
  uniform float power;
  uniform vec2 aim;
  uniform float vignette;
  void main() {
    vec3 c = texture2D(screen, uv).rgb;
    vec2 q = (uv - 0.5) * vec2(resolution.x / resolution.y, 1.0);
    c *= 1.0 - vignette * smoothstep(0.35, 1.0, length(q));
    vec2 p = (uv - aim) * vec2(resolution.x / resolution.y, 1.0);
    float d = length(p);
    float spot = smoothstep(0.21, 0.11, d);
    float hot = smoothstep(0.08, 0.0, d);
    float ring = smoothstep(0.022, 0.0, abs(d - 0.16)) * 0.25;
    c *= 1.0 + power * (spot * 2.0 + hot * 0.8 + ring);
    c *= mix(vec3(1.0), vec3(1.05, 1.0, 0.86), power * spot);
    gl_FragColor = vec4(c, 1.0);
  }]])
if beam then beam.enabled = false end

local BATTERY_LIFE, BATTERY_CHARGE = 75, 40   -- seconds of light from full; seconds off to charge from empty
local BATTERY_MIN = 0.15                     -- a dead light comes on again only with this much
local lightOn, lit, flicker, battery, meter = false, 0, 0, 1, 0

-- Nightfall's own map has Nightfall's flashlight: this one keeps out of its way there
local function nightfallHere()
  return mods.has("nightfall") and content.currentMap and content.currentMap() == "nightfall"
end

local function usable() return game.inHunt() and player.alive() and not nightfallHere() end

-- where the beam points: it follows the view a moment late (degrees; the screen is about 80 x 50 degrees)
local aim = {yaw = nil, pitch = 0}
local function aimBeam(dt)
  local vy, vp = player.yaw(), player.pitch()
  if not aim.yaw then aim.yaw, aim.pitch = vy, vp end
  local k = math.min(1, dt * 7)
  aim.yaw = aim.yaw + (((vy - aim.yaw + 540) % 360) - 180) * k
  aim.pitch = aim.pitch + (vp - aim.pitch) * k
  local x = math.max(-0.3, math.min(0.3, (((aim.yaw - vy + 540) % 360) - 180) / 80))
  local y = math.max(-0.3, math.min(0.3, (aim.pitch - vp) / 50))
  beam:set("aim", 0.5 + x, 0.47 + y)
end

local function toggleLight()
  if not usable() then return false end
  if not lightOn and mod.settings.battery and battery < BATTERY_MIN then
    sound.play("fw_light_on.wav", 0.3)          -- a click, and nothing
    meter = 1
    return
  end
  lightOn = not lightOn
  sound.play(lightOn and "fw_light_on.wav" or "fw_light_off.wav", 0.6)
end

keys.bind("F", function() if not usable() then return false end toggleLight() end)

-- a phone: the flashlight button among the mods' buttons on the right (API 5: drawn like the game's; its rays while
-- the light is on). Not on Nightfall's map: Nightfall's own is there.
local button, buttonIcon
local function placeButton()
  if not touch.available() then return end
  if not nightfallHere() and not button then
    button = touch.button({label = "LIGHT", icon = "hud/light.png", onTap = toggleLight})
    buttonIcon = "hud/light.png"
  elseif nightfallHere() and button then
    touch.remove(button)
    button = nil
  end
end
placeButton()
local function iconFollows()
  if not button or not touch.icon then return end
  local icon = lightOn and "hud/light_on.png" or "hud/light.png"
  if icon ~= buttonIcon then
    touch.icon(button, icon)
    buttonIcon = icon
  end
end

-- the battery, top left (a phone: top middle, beside the game's menu tab; the compass is top left): five cells, shown
-- while it matters, then faded; empty, it blinks red (Nightfall's meter)
local CELLS = 5
local function alpha(rgb, a, show) return string.format("%s%02x", rgb, math.floor(a * show)) end
local function drawBattery(x, y, show)
  if show <= 0.01 then return end
  local w, h = 50, 20
  local dead = not lightOn and battery < BATTERY_MIN
  local frame = dead and (math.floor(timer.now() * 3) % 2 == 0 and "#d04030" or "#7a2018") or "#c8d0c0"
  draw.rect(x, y, w, h, alpha(frame, 190, show), 2, 3)
  draw.fillRect(x + w, y + 6, 4, h - 12, alpha(frame, 190, show), 1)
  local charging = not lightOn and battery < 1
  local cells = charging and math.floor(battery * CELLS + 0.001) or math.ceil(battery * CELLS - 0.001)
  local cw = (w - 6 - (CELLS - 1) * 2) / CELLS
  for i = 1, CELLS do
    local cx = x + 3 + (i - 1) * (cw + 2)
    if i <= cells then
      draw.fillRect(cx, y + 3, cw, h - 6, alpha(cells == 1 and "#e07838" or "#e8c878", 220, show), 1)
    elseif charging and i == cells + 1 then
      local pulse = 0.25 + 0.35 * (0.5 + 0.5 * math.sin(timer.now() * 5))
      draw.fillRect(cx, y + 3, cw, h - 6, alpha("#e8c878", 220 * pulse, show), 1)
    end
  end
end

-- ---------------------------------------------------------------------------------------------------------------
-- the weather

local PRESETS = {"map", "clear", "overcast", "fog", "rain", "storm", "snow", "blizzard", "night storm"}
local NAMES = {map = "The map's own", clear = "Clear", overcast = "Overcast", fog = "Fog", rain = "Rain",
               storm = "Thunderstorm", snow = "Snow", blizzard = "Blizzard", ["night storm"] = "Night storm (Nightfall)"}
-- Nightfall's night: a black sky and fog close by, rain, a cold moon on the creatures (and the darkness below)
local NIGHT = {preset = "storm", fogStart = 2500, fogEnd = 7500, skyColor = "#030406", sunColor = "#6c7690",
               shadowColor = "#262c3a", cover = 1, rain = 0.6, lightning = 2}

-- what the player chose: a preset, the values changed from it, how dark, how long a change fades (kept for the next hunts)
local look = mod.load() or {}
look.preset = look.preset or "map"
look.custom = look.custom or {}
look.darkness = look.darkness or 0
look.fade = look.fade or 10
local function save() mod.save(look) end

-- the preset with the player's own values over it
local function target()
  local w = {}
  if look.preset == "night storm" then
    for k, v in pairs(NIGHT) do w[k] = v end
  else
    w.preset = look.preset
  end
  for k, v in pairs(look.custom) do w[k] = v end
  if look.custom.sight then w.fogStart, w.fogEnd, w.sight = look.custom.sight * 0.33, look.custom.sight, nil end
  return w
end

local function apply(seconds)
  if game.inHunt() and not nightfallHere() then weather.set(target(), seconds) end
end

-- the darkness: the world graded down (Nightfall's night at 1), faded to the chosen one; the screen's edges darker
local darkNow = 0
local function grade(dt, fade)
  local to = nightfallHere() and 0 or look.darkness
  local step = fade > 0 and dt / fade or 1
  darkNow = darkNow < to and math.min(to, darkNow + step) or math.max(to, darkNow - step)
  if nightfallHere() then return end
  if darkNow > 0.001 then
    local d = darkNow
    shader.world:set{exposure = 1 - 0.4 * d, saturation = 1 - 0.65 * d, temperature = -0.5 * d, contrast = 1 + 0.15 * d}
  else
    shader.world:reset()
  end
end

on("hunt_start", function()
  lightOn, lit, flicker, aim.yaw = false, 0, 0, nil
  placeButton()
  apply(0)
  darkNow = look.darkness
end)

on("frame", function(e)
  if not game.inHunt() then return end
  grade(e.dt, look.fade)
  -- the battery
  if mod.settings.battery then
    if lightOn then
      battery = math.max(0, battery - e.dt / BATTERY_LIFE)
      if battery <= 0 then                        -- it dies
        lightOn = false
        sound.play("fw_light_off.wav", 0.3)
      end
    else
      battery = math.min(1, battery + e.dt / BATTERY_CHARGE)
    end
  else
    battery = 1
  end
  meter = (mod.settings.battery and (lightOn or battery < 1)) and 1 or math.max(0, meter - e.dt / 1.5)
  if not usable() then lightOn = false end
  -- quick on and off; now and then it stutters (often, and dimmer, on a low battery)
  local full = math.min(1, 0.4 + battery * 3)
  local want = lightOn and full or 0
  if lightOn then
    if flicker > 0 then
      flicker = flicker - e.dt
      want = math.random() < 0.4 and 0.1 or full
    elseif math.random() < e.dt / (battery < 0.2 and 5 or 45) then
      flicker = 0.3 + math.random() * 0.5
    end
  end
  lit = lit + (want - lit) * math.min(1, e.dt * 14)
  iconFollows()
  if beam then
    -- in daylight a faint spot; at night (the map's, or a dark weather) the full light
    local night = (world.time and world.time() == "night") and 1 or 0
    local strength = 0.3 + 0.7 * math.max(night, darkNow)
    local edges = darkNow * 0.45
    beam.enabled = not nightfallHere() and (lit > 0.003 or edges > 0.003)
    beam:set("power", lit * strength)
    beam:set("vignette", edges)
    aimBeam(e.dt)
  end
end)

on("draw", function(e)
  if not game.inHunt() or nightfallHere() then return end
  if touch.available() then
    drawBattery(e.width / 2 + 50, 8, meter)
  else
    drawBattery(14, 14, meter)
  end
end)

-- ---------------------------------------------------------------------------------------------------------------
-- the mod menu's Weather tab

local function indexOf(list, value)
  for i, v in ipairs(list) do if v == value then return i end end
  return 1
end

-- a slider for one of the weather's values: from the weather now; moved, it fades there in a second and is kept
local function tune(label, key, value, lo, hi, fmt, toWeather)
  local v, changed = ui.slider(label, value, lo, hi, fmt)
  if changed then
    look.custom[key] = toWeather and toWeather(v) or v
    local w = {}
    if key == "sight" then w.fogStart, w.fogEnd = look.custom.sight * 0.33, look.custom.sight else w[key] = look.custom[key] end
    if game.inHunt() and not nightfallHere() then weather.set(w, 1) end
    save()
  end
end

ui.panel("Weather", function()
  local names = {}
  for i, p in ipairs(PRESETS) do names[i] = NAMES[p] end
  local i, changed = ui.combo("Weather", indexOf(PRESETS, look.preset), names)
  if changed then
    look.preset, look.custom = PRESETS[i], {}
    look.darkness = PRESETS[i] == "night storm" and 1 or 0
    apply(look.fade)
    save()
  end
  local fade
  fade, changed = ui.slider("Fade (seconds)", look.fade, 0, 60, "%.0f")
  if changed then look.fade = fade save() end
  if nightfallHere() then
    ui.textDisabled("Nightfall's own map keeps Nightfall's night: the weather here comes back on other maps.")
    return
  end
  if not game.inHunt() then
    ui.textDisabled("The weather you choose starts with your next hunt. In a hunt, it can be tuned here too.")
    return
  end

  ui.heading("Tune it")
  local now = weather.current() or {}
  tune("Rain", "rain", now.rain or 0, 0, 1, "%.2f")
  tune("Clouds", "cover", now.cover or 0, 0, 1, "%.2f")
  tune("Lightning (a minute)", "lightning", now.lightning or 0, 0, 20, "%.0f")
  tune("Snow", "snow", now.snow or 0, 0, 1, "%.2f")
  tune("How far you see (m)", "sight", (now.fogEnd or 20000) / 128, 20, 400, "%.0f", function(m) return m * 128 end)
  local dark
  dark, changed = ui.slider("Darkness", look.darkness, 0, 1, "%.2f")
  if changed then look.darkness = dark save() end
  if ui.button("Lightning now") then weather.strike() end
  ui.sameLine()
  if ui.button("The map's own weather") then
    look.preset, look.custom, look.darkness = "map", {}, 0
    weather.set("map", look.fade)
    save()
  end
  ui.textDisabled(touch.available() and "The flashlight: its button on the right." or "F: the flashlight.")
end)

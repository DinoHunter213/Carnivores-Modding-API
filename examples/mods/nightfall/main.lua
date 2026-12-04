-- Nightfall: a horror hunt. On the map Nightfall (Manya Jungle, night only) the night is black, a storm comes and
-- goes, and something out there answers your calls. Survive till dawn. Every other map plays as the game does.
-- F turns the flashlight on and off (phone: the flashlight button).
-- Shows: shader.world / shader.screen grades driven every frame, a post shader (the flashlight's beam), weather fades
-- and the lightning event, keys with touch buttons, the hunter's view moved by the script (head bob), a HUD drawn by
-- the script (the watch, the radio).

local NIGHT = 720                 -- seconds from 21:00 to 06:00 (the setting below, read at each drop-off)
mod.setting("nightMinutes", 12, {label = "Night length (minutes)", min = 2, max = 20,
  help = "From the drop-off to dawn. 2 runs the whole night quickly (a trailer, a test)"})
local active = false              -- this hunt is a Nightfall hunt
local clockTime = 0               -- seconds of the night played (game time: a pause stops the night)

-- ---------------------------------------------------------------------------------------------------------------
-- the look. Without the flashlight: black, only shapes against a sky as dark as the fog. With it: the world comes
-- up, black fog closes in at about 25 m (near things lit, far ones gone) and everything outside the beam stays dark.

local DARK = {exposure = 0.6, fogStart = 2500, fogEnd = 7500}
local DAWN = {exposure = 1.4, fogStart = 4000, fogEnd = 15000}   -- the night's look at 06:00

-- the screen in the units of draw.* and game.project. On a phone before 2.5.0, game.screen() gave its pixels (some
-- 3 times more): the draw event's own size says by how much
local pixelsPerUnit = 1
on("draw", function(e)
  local w = game.screen()
  if e.width and e.width > 0 then pixelsPerUnit = w / e.width end
end, 100)                         -- (before the other draws)
local function screen()
  local w, h = game.screen()
  return w / pixelsPerUnit, h / pixelsPerUnit
end

local lit, strobe = 0, 0          -- the flashlight's share now (0..1); a lightning flash (0..1)
local dawn = 0                    -- 0 night .. 1 dawn has come (it fades in over 45 s after 06:00)
local panic, adrenaline = 0, 0    -- seeing it (0..1); seconds of adrenaline left

-- ---------------------------------------------------------------------------------------------------------------
-- his thoughts: a line typed out letter by letter (a little pause after a comma or a dot), held, then faded; bottom
-- centre (a phone: the middle, its controls are at the bottom). One at a time, the next waits; the same line not
-- again within 40 s.

local thoughts, thought, thoughtSaid = {}, nil, {}
local hasIntro = false            -- scenes.lua plays the drop-off (and says its lines)
local reloaded = nil              -- after a reload during a hunt: what was saved (the clock, the beacons)
local beacons                     -- beacons.lua (required at the end; the save below needs it)
local lz = {x = 0, z = 0, checkAt = 0}       -- the landing zone (the drop-off, the pickup)

local function think(text, urgent)
  if (thoughtSaid[text] or -100) > timer.now() - 40 then return end
  thoughtSaid[text] = timer.now()
  if urgent then                    -- it cuts in; the lines it pushes aside may come again
    for _, dropped in ipairs(thoughts) do thoughtSaid[dropped] = nil end
    if thought then thoughtSaid[thought.text] = nil end
    thoughts, thought = {}, nil
  end
  thoughts[#thoughts + 1] = text
end

local function typed(text, t)    -- how much of the line is out after t seconds
  local at = 0
  for i = 1, #text do
    local ch = text:sub(i, i)
    at = at + 0.045 + ((ch == "," or ch == ".") and 0.12 or 0)
    if at > t then return text:sub(1, i - 1), false end
  end
  return text, at
end

local function drawThought()
  local now = timer.now()
  if not thought then
    if #thoughts == 0 then return end
    thought = {text = table.remove(thoughts, 1), at = now}
  end
  local shown, doneAt = typed(thought.text, now - thought.at)
  local a = 1
  if doneAt then
    local hold = now - thought.at - doneAt
    if hold > 2.6 then a = math.max(0, 1 - (hold - 2.6) / 0.8) end
    if a <= 0 then thought = nil return end
  end
  local w, h = screen()
  local y = game.platform() == "android" and h * 0.5 + 40 or h - 92
  local function col(rgb, k) return string.format("%s%02x", rgb, math.floor(k * a)) end
  draw.text(w / 2 + 2, y + 2, shown, col("#000000", 200), 20, "center")
  draw.text(w / 2, y, shown, col("#e8e4dc", 235), 20, "center")
end

local fogNow = {0, 0}               -- the fog last given to the weather

local function hex(a, b, k)       -- a colour between two "#rrggbb"
  local s = "#"
  for i = 2, 6, 2 do
    local x, y = tonumber(a:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
    s = s .. string.format("%02x", math.floor(x + (y - x) * k + 0.5))
  end
  return s
end

local function grade()
  local function base(key) return DARK[key] + (DAWN[key] - DARK[key]) * dawn end
  shader.world.exposure = math.min(5, base("exposure") + strobe * 2.2)
  -- the distance: the weather's fog, whose colour is the (black) sky; only when it changed
  local fs, fe = base("fogStart") + strobe * 20000, base("fogEnd") + strobe * 30000
  if math.abs(fs - fogNow[1]) > 40 or math.abs(fe - fogNow[2]) > 40 or (dawn > 0 and dawn < 1) then
    local w = {fogStart = fs, fogEnd = fe}
    if dawn > 0 then                            -- the sky and the moon turn to dawn's
      w.skyColor, w.sunColor = hex("#030406", "#4a3c44", dawn), hex("#6c7690", "#b09484", dawn)
      w.cover, w.rain = 1 - dawn * 0.5, 0.15 * (1 - dawn)
    end
    weather.set(w, 0)
    fogNow = {fs, fe}
  end
end

-- the map's own ambience (the jungle's loop, its birds and insects) is silent on Nightfall: only the mod's sounds,
-- the storm and the creatures. It comes back at dawn. sound.ambience is API 5 (2.5.0): on an older game it is not
-- there, and the night keeps the map's ambience.
local ambienceNow = nil
local function ambience(k)
  if not sound.ambience or k == ambienceNow then return end
  if k and ambienceNow and math.abs(k - ambienceNow) < 0.02 then return end
  sound.ambience(k)
  ambienceNow = k
end

local function setLook()
  ambience(0)
  shader.world:set{saturation = 0.35, temperature = -0.5, contrast = 1.15}
  shader.screen:reset()                             -- vignette, grain and fringes are the beam shader's: one pass
  weather.set({preset = "fog", fogStart = DARK.fogStart, fogEnd = DARK.fogEnd, skyColor = "#030406", cover = 1,
               rain = 0.15, sunColor = "#6c7690", shadowColor = "#262c3a"}, 0)   -- a cold moon lights the creatures
  fogNow = {DARK.fogStart, DARK.fogEnd}
  grade()
end

-- nothing between you and the dark: no compass, no resupply hint, no MENU tab (Esc still pauses; a phone keeps the
-- tab, it has no Esc)
local HIDDEN = game.platform() == "android" and {"compass", "keyhints"} or {"compass", "keyhints", "menu"}

local function clearLook()
  ambience(nil)
  shader.world:reset()
  shader.screen:reset()
  pcall(weather.set, "map")                         -- (at hunt_end the map has its weather back: it refuses)
  for _, name in ipairs(HIDDEN) do hud.show(name) end
end

-- the beam: a small round spot like a real flashlight's (a hot centre, a soft edge, a faint ring of the reflector).
-- It only adds light: outside it the night stays as the moon shows it. It points where `aim` says (it lags behind
-- the view, a torch in the hand). The same pass does the rest of the picture (one full-screen pass costs the least
-- on a phone or a big screen): the colour fringes and double vision of fear, the vignette, and the film grain last,
-- so the light does not magnify the grain.
local beam = shader.post([[
  uniform float power;
  uniform vec2 aim;
  uniform float grain;
  uniform float vignette;
  uniform float fringe;    // 0 .. 1: colour fringes, and at the top double vision
  uniform float blur;      // 0 .. 1: panic blurs his sight
  uniform float black;     // 0 .. 1: a scene's fade to black
  float hash(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
  }
  void main() {
    vec3 c;
    if (fringe > 0.001) {
      vec2 o = (uv - 0.5) * fringe * 0.014;
      c = vec3(texture2D(screen, uv + o).r, texture2D(screen, uv).g, texture2D(screen, uv - o).b);
      float ghost = max(0.0, fringe - 0.6) * 0.6;
      c = mix(c, texture2D(screen, uv + vec2(0.012, 0.004) * sin(time * 1.7)).rgb, ghost);
    } else {
      c = texture2D(screen, uv).rgb;
    }
    if (blur > 0.01) {
      vec2 b = vec2(resolution.y / resolution.x, 1.0) * blur * 0.006;
      vec3 s = texture2D(screen, uv + b).rgb + texture2D(screen, uv - b).rgb
             + texture2D(screen, uv + vec2(b.x, -b.y)).rgb + texture2D(screen, uv + vec2(-b.x, b.y)).rgb;
      c = mix(c, s * 0.25, min(1.0, blur * 1.5));
    }
    vec2 q = (uv - 0.5) * vec2(resolution.x / resolution.y, 1.0);
    c *= 1.0 - vignette * smoothstep(0.35, 1.0, length(q));
    vec2 p = (uv - aim) * vec2(resolution.x / resolution.y, 1.0);
    float d = length(p);
    float spot = smoothstep(0.21, 0.11, d);
    float hot = smoothstep(0.08, 0.0, d);
    float ring = smoothstep(0.022, 0.0, abs(d - 0.16)) * 0.25;
    c *= 1.0 + power * (spot * 2.0 + hot * 0.8 + ring);
    c *= mix(vec3(1.0), vec3(1.05, 1.0, 0.86), power * spot);
    float n = hash(gl_FragCoord.xy + vec2(fract(time * 7.31) * 311.0, fract(time * 3.17) * 173.0));
    c += (n - 0.5) * grain;
    c *= 1.0 - black;
    gl_FragColor = vec4(c, 1.0);
  }]])
if beam then beam.enabled = false end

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
  local now = timer.now()                       -- a panicking hand shakes the light
  x = x + panic * 0.012 * (math.sin(now * 13.1) + math.sin(now * 7.7)) * 0.5
  y = y + panic * 0.012 * (math.sin(now * 11.3) + math.sin(now * 5.9)) * 0.5
  beam:set("aim", 0.5 + x, 0.47 + y)
end

local lightOn, flicker = false, 0

local function stutter(seconds) flicker = math.max(flicker, seconds) end

-- ---------------------------------------------------------------------------------------------------------------
-- the scenes' tools (scenes.lua: the drop-off, the pickup, the end): a fade to black, letterbox bars, a title, and
-- the hunter held still (no walking, no bob, no meters) while a scene moves his view

local cine = {black = 0, blackTo = 0, blackSpeed = 1, bars = 0, barsTo = 0, barsSpeed = 1, title = nil, locked = false}
local function fadeTo(k, seconds) cine.blackTo, cine.blackSpeed = k, 1 / math.max(0.01, seconds or 0) end
local function barsTo(k, seconds) cine.barsTo, cine.barsSpeed = k, 1 / math.max(0.01, seconds or 0) end
local function title(text, sub, seconds) cine.title = {text = text, sub = sub, at = timer.now(), hold = seconds or 4} end

local function cineStep(dt)
  local function toward(v, to, speed) return v < to and math.min(to, v + dt * speed) or math.max(to, v - dt * speed) end
  cine.black = toward(cine.black, cine.blackTo, cine.blackSpeed)
  cine.bars = toward(cine.bars, cine.barsTo, cine.barsSpeed)
end

local function drawCine(w, h)
  if cine.bars > 0.001 then
    local bh = math.floor(h * 0.11 * cine.bars)
    draw.fillRect(0, 0, w, bh, "#000000ff")
    draw.fillRect(0, h - bh, w, bh, "#000000ff")
  end
  local ti = cine.title
  if ti then
    local age = timer.now() - ti.at
    local a = math.min(1, age / 0.8) * math.max(0, math.min(1, (ti.hold + 1 - age)))
    if a <= 0 and age > 1 then cine.title = nil return end
    draw.text(w / 2, h * 0.40, ti.text, string.format("#e8e4dc%02x", math.floor(235 * a)), 40, "center")
    if ti.sub then draw.text(w / 2, h * 0.40 + 52, ti.sub, string.format("#a8aca0%02x", math.floor(200 * a)), 18, "center") end
  end
end

-- hiding: C crouches (on a PC): low and slow, and the game itself sees a crouching hunter worse. Crouched,
-- still and with the light off for 2 s he is hidden: the Caller can lose him (its brain asks ctx.hidden()).
local crouched, stillFor = false, 0
local function applySpeed() player.speed(cine.locked and 0 or crouched and 0.45 or nil) end
local touchButtons                       -- (below: a phone's LIGHT, gone while a scene plays)
local function lock(on)
  cine.locked = on
  applySpeed()
  touchButtons(active and not on)
end

-- ---------------------------------------------------------------------------------------------------------------
-- the flashlight's battery and the hunter's breath. The light drains the battery and it charges again while the
-- light is off; running drains his stamina, and out of breath he cannot run until he has got some of it back.

local BATTERY_LIFE, BATTERY_CHARGE = 75, 40   -- seconds of light from full; seconds off to charge from empty
local BATTERY_MIN = 0.15                     -- a dead light comes on again only with this much
local SPRINT_TIME, BREATH_TIME = 7, 9        -- seconds of running from full; seconds to get it all back
local BREATH_MIN = 0.35                      -- out of breath: he runs again only with this much
local battery, stamina, winded, runSlowed = 1, 1, false, false
local meters = {light = 0, run = 0}          -- how much each meter shows (while in use or not full, then it fades)

local function toggleLight()
  if not lightOn and battery < BATTERY_MIN then
    sound.play("nf_light_on.wav", 0.3)          -- a click, and nothing
    meters.light = 1
    return
  end
  lightOn = not lightOn
  sound.play(lightOn and "nf_light_on.wav" or "nf_light_off.wav", 0.6)
end

local function toggleCrouch()
  if cine.locked then return end
  crouched = not crouched
  applySpeed()
  if crouched then think("Stay low. Stay quiet.") end
end

-- F and C on a PC (other hunts: the game gets them; C is its call key). A phone gets a LIGHT button during a Nightfall
-- hunt: from 2.5.0 (API 5) a flashlight drawn like the game's buttons, in the binoculars' place (no use for them in
-- the dark); older games put a LIGHT button on the right. (No HIDE on a phone: fewer buttons in the dark.)
keys.bind("F", function() if not active then return false end toggleLight() end)
keys.bind("C", function() if not active then return false end toggleCrouch() end)
local lightButton, lightIcon = nil, nil
function touchButtons(on)
  if lightButton then touch.remove(lightButton) end
  lightButton, lightIcon = nil, nil
  if on and touch.available() then
    lightButton = touch.button({label = "LIGHT", icon = "hud/light.png", replace = "binoculars", onTap = toggleLight})
  end
end
-- the button's picture follows the light (its rays while it is on; the battery may switch it off)
local function lightButtonIcon()
  if not lightButton or not touch.icon then return end
  local icon = lightOn and "hud/light_on.png" or "hud/light.png"
  if icon ~= lightIcon then
    touch.icon(lightButton, icon)
    lightIcon = icon
  end
end

-- running: faster than his walk (455 units/s; a run is about 910), with the run key or a phone's stick pushed far.
-- `pace` is his speed smoothed (bobView measures it): some frames show no movement at all, and they are no rest.
local pace = 0
local function running() return pace > 650 end

local function resources(dt)
  stillFor = pace < 30 and stillFor + dt or 0
  if lightOn then
    battery = math.max(0, battery - dt / BATTERY_LIFE)
    if battery <= 0 then                        -- it dies
      lightOn = false
      sound.play("nf_light_off.wav", 0.3)
      think("No, no, no... come on.", true)
    end
  else
    battery = math.min(1, battery + dt / BATTERY_CHARGE)
  end
  local run = running()
  if run and not winded then
    stamina = math.max(0, stamina - dt / SPRINT_TIME * (adrenaline > 0 and 0.4 or 1))   -- adrenaline: 2.5x
    winded = stamina <= 0
    if winded then think("I can't... keep running.") end
  else
    stamina = math.min(1, stamina + dt / BREATH_TIME * (pace < 50 and 1.4 or 1))    -- faster standing still
    if winded and stamina >= BREATH_MIN then winded = false end
  end
  -- out of breath he staggers: half his pace (a run is a walk) until he has got enough breath back
  if winded ~= runSlowed then
    player.runScale(winded and 0.5 or nil)
    runSlowed = winded
  end
  if lightOn and battery < 0.2 and battery + dt / BATTERY_LIFE >= 0.2 then think("The battery won't last much longer.") end
  meters.light = (lightOn or battery < 1) and 1 or math.max(0, meters.light - dt / 1.5)
  meters.run = (run or stamina < 1) and 1 or math.max(0, meters.run - dt / 1.5)
end

-- the meters, top left, no words: the flashlight's battery as a battery with five cells, the breath as a slim bar
-- under it. Each shows while in use or not full and fades out after. Empty, they blink red.
local function alpha(rgb, a, show) return string.format("%s%02x", rgb, math.floor(a * show)) end
local function blink() return math.floor(timer.now() * 3) % 2 == 0 end

local CELLS = 5
local function batteryMeter(x, y, value, show, charging, dead)
  if show <= 0.01 then return end
  local w, h = 50, 20
  local frame = dead and (blink() and "#d04030" or "#7a2018") or "#c8d0c0"
  draw.rect(x, y, w, h, alpha(frame, 190, show), 2, 3)
  draw.fillRect(x + w, y + 6, 4, h - 12, alpha(frame, 190, show), 1)          -- the terminal
  -- draining: a cell stays lit while any of it is left; charging: only the full ones, and the next one pulses
  local cells = charging and math.floor(value * CELLS + 0.001) or math.ceil(value * CELLS - 0.001)
  local cw = (w - 6 - (CELLS - 1) * 2) / CELLS
  for i = 1, CELLS do
    local cx = x + 3 + (i - 1) * (cw + 2)
    if i <= cells then
      local color = cells == 1 and "#e07838" or "#e8c878"                       -- the last one turns orange
      draw.fillRect(cx, y + 3, cw, h - 6, alpha(color, 220, show), 1)
    elseif charging and i == cells + 1 then                                     -- the next one fills, pulsing
      local pulse = 0.25 + 0.35 * (0.5 + 0.5 * math.sin(timer.now() * 5))
      draw.fillRect(cx, y + 3, cw, h - 6, alpha("#e8c878", 220 * pulse, show), 1)
    end
  end
end

local function staminaMeter(x, y, value, show, empty)
  if show <= 0.01 then return end
  local color = empty and (blink() and "#d04030" or "#7a2018") or "#c8d0d8"
  draw.fillRect(x, y, 54, 4, alpha("#000000", 130, show), 2)
  draw.fillRect(x, y, 54 * value, 4, alpha(color, 210, show), 2)
end

-- ---------------------------------------------------------------------------------------------------------------
-- the hunter's view. His eyes dip a little with each step and rise and fall with his breath while he stands: the
-- eye height, not the view's angle (a tilting view makes people seasick, and fights the game's camera on slopes).
-- Fear adds a tremble to the angle; each frame adds only its change, so the mouse keeps aiming as always. The mod
-- menu (F1, Settings) turns the bob off.

mod.setting("headBob", true, {label = "Head bob", help = "His eyes dip with each step and rise and fall with his breath"})
local EYE, CROUCH = 256, 150      -- the game's eye height; crouched (180 or lower: the game sees him worse)
local eyeBase = EYE

local dread = 0                   -- 0 calm .. 1 terrified: the scares and the Caller's presence (each frame)
local fright, presence, presenceAt = 0, 0, 0    -- the scares (they fade); how present the Caller is (its brain says)
local jolt = 0                                  -- a flinch's shake of the picture, dying away
local view = {pitch = 0, yaw = 0, phase = 0, x = nil, z = nil}

local function addDread(x) fright = math.min(1, fright + x) end
local seenLevel, seenAt = 0, 0
local function seen(level) seenLevel, seenAt = math.max(0, math.min(1, level)), timer.now() end
local function near(level) presence, presenceAt = math.max(0, math.min(1, level)), timer.now() end

-- What fear does. Dread (the scares, its presence) brings the heartbeat, a rougher picture and colour fringes.
-- Panic is seeing it: it comes at once and goes slowly once it is out of sight; his sight blurs with each heartbeat,
-- the picture shakes, the light shakes in his hand (and fails: the frame handler), he breathes hard, and at the first real sight of it adrenaline fills his breath and
-- makes it last (14 s, at most every 40 s). Out of breath he pants too; when it is over, a long breath out.
local nextBeat, beatPulse, nextPant, pantN, panting, adrenalineAt = 0, 0, 0, 1, false, -100
local function fear(dt)
  if not player.alive() then shader.world.shake = 0 return end   -- it is over: no heartbeat, no breath
  local now = timer.now()
  -- the picture shakes: a jolt (flinch) dies away fast; seeing it, it shakes as long as the panic lasts
  jolt = math.max(0, jolt - dt * 12)
  shader.world.shake = math.max(jolt, panic > 0.3 and (panic - 0.3) * 2 or 0)
  fright = math.max(0, fright - dt * 0.06)
  if now - presenceAt > 0.5 then presence = math.max(0, presence - dt * 0.5) end
  if now - seenAt > 0.3 then seenLevel = 0 end
  if seenLevel > panic then panic = panic + (seenLevel - panic) * math.min(1, dt * 6)
  else panic = math.max(0, panic - dt / 9) end
  if panic > 0.45 and now - adrenalineAt > 40 then
    adrenalineAt, adrenaline = now, 14
    think("Run. Just run.", true)
    stamina, winded = math.max(stamina, 0.85), false
  end
  adrenaline = math.max(0, adrenaline - dt)
  dread = dread + (math.max(fright, presence * 0.9, panic) - dread) * math.min(1, dt * 3)
  beatPulse = math.max(0, beatPulse - dt * 5)
  if beam then beam:set("blur", panic * (0.45 + 0.55 * beatPulse)) end
  local gasp = math.max(panic, winded and 0.7 or 0)
  if gasp > 0.2 and now >= nextPant then
    sound.play(pantN == 1 and "nf_pant1.wav" or "nf_pant2.wav", math.min(0.9, 0.25 + gasp * 0.6))
    pantN, panting = 3 - pantN, true
    nextPant = now + 1.3 - gasp * 0.45                         -- quicker as it gets worse
  elseif panting and gasp <= 0.1 then
    sound.play("nf_exhale.wav", 0.45)
    panting = false
  end
  if beam then
    beam:set("grain", 0.035 + dread * 0.07)
    beam:set("vignette", 0.55 + dread * 0.35)
    beam:set("fringe", math.max(0, dread - 0.5) * 2)
  end
  if dread > 0.25 and timer.now() >= nextBeat then
    sound.play("nf_heartbeat.wav", math.min(1, 0.2 + dread * 0.7))
    beatPulse = 1
    nextBeat = timer.now() + 60 / (58 + dread * 92)              -- 58 to 150 beats a minute
  end
end

local function bobView(dt)
  local x, _, z = player.pos()
  local speed = view.x and math.sqrt((x - view.x) ^ 2 + (z - view.z) ^ 2) / math.max(dt, 0.001) or 0
  view.x, view.z = x, z
  pace = pace + (math.min(speed, 2000) - pace) * math.min(1, dt * 5)
  local gait = math.min(2, pace / 455)                        -- 0 standing, 1 walking, 2 running
  local steps = math.min(1, gait / 0.6)                       -- from breathing to steps
  view.phase = view.phase + dt * (steps * (4.4 + gait * 1.8) + (1 - steps) * (1 + dread * 1.5))
  local eye = 0
  if mod.settings.headBob ~= false then
    local step = math.abs(math.sin(view.phase)) * (3.5 + 3 * math.max(0, gait - 1))   -- a dip each step
    local breath = math.sin(view.phase) * (1.2 + dread * 1.5)
    eye = -step * steps + breath * (1 - steps)
  end
  eyeBase = eyeBase + ((crouched and CROUCH or EYE) - eyeBase) * math.min(1, dt * 8)
  player.eyeHeight(eyeBase + eye)
  local now = timer.now()                                     -- fear's tremble
  local shake = dread * 0.25 * (math.sin(now * 5.3) + math.sin(now * 3.1)) * 0.5
  player.setPitch(math.max(-89, math.min(89, player.pitch() + shake - view.pitch)))
  player.setYaw(player.yaw() + shake * 0.6 - view.yaw)
  view.pitch, view.yaw = shake, shake * 0.6
end

-- a jolt: something made him flinch
local function flinch(strength)
  view.pitch = view.pitch - strength          -- next frame's change throws the view up by `strength` degrees
  jolt = math.min(5, strength)                -- the picture shakes (fear() lets it settle)
end

-- ---------------------------------------------------------------------------------------------------------------
-- the night: the watch, the radio, the weather's cycle

local function clock()
  local t = math.min(1, clockTime / NIGHT)
  local minutes = math.floor(21 * 60 + t * 9 * 60) % (24 * 60)
  return string.format("%02d:%02d", math.floor(minutes / 60), minutes % 60), t
end

local function radio(text, seconds)
  game.message("RADIO: " .. text, seconds or 6, "#9fd8a0")
end

-- the objective, under the watch. When it changes (a moment after the radio said so) it is written in: the scratch
-- of a pencil, the letters one by one, bright for a while
local goal = {from = 0}
local function objective()
  local on, of = 0, 0
  if beacons and beacons.count then on, of = beacons.count() end
  if of == 0 then return nil end
  if on < of then return ("Switch on the beacons (%d/%d)"):format(on, of), 1.5 end
  if dawn > 0 then return "Get to the landing zone", 3 end
  return "Survive until dawn", 6                    -- (the radio's all-clear comes 5 s after the last beacon)
end
local function goalStep()
  local text, delay = objective()
  if text ~= goal.want then goal.want, goal.wantAt = text, timer.now() + (goal.text and delay or 0) end
  if goal.want and goal.want ~= goal.text and timer.now() >= math.max(goal.wantAt, goal.from) and not cine.locked then
    goal.text, goal.at = goal.want, timer.now()
    sound.play("nf_write.wav", 0.7)
  end
end
local function drawGoal(right)
  if not goal.text then return end
  local text = "Objective: " .. goal.text
  local age = timer.now() - goal.at
  local fresh = 1 - math.min(1, math.max(0, age - 3) / 2)
  draw.text(right - draw.textSize(text, 14), 34, text:sub(1, math.floor(#text * math.min(1, age / 1.1))),
    ("#e0d6bc%02x"):format(math.floor(150 + 90 * fresh)), 14)
end

local nextStorm = 1
local STORMS = {                         -- {at this share of the night, the weather, fade (s of a 12-minute night)}
  {0.21, {rain = 0.4, lightning = 5}, 50},  --   the fog stays the light's. The rain stays moderate: its sound
  {0.40, {rain = 0.15, lightning = 0}, 60}, --   follows it, everywhere at once, and heavy rain drowns out the
  {0.65, {rain = 0.5, lightning = 8}, 40},  --   steps and the Caller
  {0.83, {rain = 0.25, lightning = 0}, 60},
}

on("hunt_start", function()
  active = content.currentMap() == "nightfall"
  if beam then beam.enabled = false end
  if not active then
    clearLook()
    player.eyeHeight(nil)
    return
  end
  NIGHT = math.floor((tonumber(mod.settings.nightMinutes) or 12) * 60 + 0.5)
  clockTime, nextStorm, lit, strobe, lightOn, dread, fright, presence, dawn = 0, 1, 0, 0, false, 0, 0, 0, 0
  mod.save({clock = 0})
  battery, stamina, winded, meters = 1, 1, false, {light = 0, run = 0}
  panic, adrenaline, adrenalineAt, seenLevel, panting = 0, 0, -100, 0, false
  crouched, stillFor, eyeBase = false, 0, EYE
  cine = {black = 0, blackTo = 0, blackSpeed = 1, bars = 0, barsTo = 0, barsSpeed = 1, title = nil, locked = false}
  player.speed(nil)
  player.runScale(nil)
  runSlowed = false
  view = {pitch = 0, yaw = 0, phase = 0}
  aim.yaw = nil
  touchButtons(true)
  setLook()
  for _, name in ipairs(HIDDEN) do hud.hide(name) end
  thoughts, thought, thoughtSaid = {}, nil, {}
  goal = {from = timer.now() + 15}                  -- the first one comes with the radio's briefing
  jolt = 0
  if not hasIntro then
    timer.after(2, function() radio("Drop-off confirmed. Pickup at dawn, 06:00. Keep your head down.", 7) end)
    timer.after(9, function() if active then think("Just have to make it to dawn.") end end)
  end
  local px, _, pz = player.pos()
  lz.x, lz.z, lz.checkAt = px, pz, timer.now() + 20
end)

on("hunt_end", function()
  if active then
    active = false
    if beam then beam.enabled = false end
    clearLook()
    player.runScale(nil)
    player.eyeHeight(nil)
    player.speed(nil)
    runSlowed, crouched, cine.locked = false, false, false
    touchButtons(false)
  end
end)

-- no map, no binoculars, no call: you are on your own, and you had better stay quiet
local noteAt = {}                  -- each message at most every 4 s
local function note(text)
  if timer.now() > (noteAt[text] or 0) then
    game.message(text, 2.5, "#a0a8a0")
    noteAt[text] = timer.now() + 4
  end
end
on("equipment", function(e)
  if not (active and e.on) then return end
  if e.item == "map" then
    e.cancelled = true
    note("MAP: no signal")
  elseif e.item == "binoculars" then
    e.cancelled = true
    note("Too dark for the binoculars")
  end
end)
on("call", function(e)
  if active then
    e.cancelled = true
    note("Not tonight. Something out there is listening.")
  end
end)
-- and no supply drop: what you brought is what you have
on("key", function(e)
  if not (active and e.down) then return end
  local a, b = keys.binding("resupply")
  if e.key == a or e.key == b then
    e.cancelled = true
    note("No supply drops tonight.")
  end
end)

-- lightning: the game's flash is lost in this dark, so ours: two quick white strobes, brighter when close
local flashes = {}
on("lightning", function(e)
  if not active then return end
  local k = math.max(0.35, math.min(1, 1.6 - e.distance / 40000))
  flashes[#flashes + 1] = {at = timer.now(), k = k}
  flashes[#flashes + 1] = {at = timer.now() + 0.13, k = k * 0.7}
end)

-- the landing zone: the drop-off is the pickup. Too far from it he says so, and which way it is (no map, no
-- compass: this is how he knows)
local function lzCheck()
  local now = timer.now()
  if now < lz.checkAt then return end
  lz.checkAt = now + 2
  local x, _, z = player.pos()
  local d = math.sqrt((x - lz.x) ^ 2 + (z - lz.z) ^ 2) / 128
  if d < 300 then return end
  local turn = ((math.yaw(x, z, lz.x, lz.z) - player.yaw() + 540) % 360) - 180
  local where = math.abs(turn) < 45 and "ahead of me" or math.abs(turn) > 135 and "behind me"
    or turn > 0 and "off to my right" or "off to my left"
  if d > 420 then
    think("I don't think I'm going the right way... the landing zone is " .. where .. ".")
  else
    think("I'm getting too far from the landing zone.")
  end
end

local saveAt = 0
on("frame", function(e)
  if not active then return end
  if not game.paused() then clockTime = clockTime + e.dt end
  while nextStorm <= #STORMS and clockTime >= STORMS[nextStorm][1] * NIGHT do
    weather.set(STORMS[nextStorm][2], math.max(5, STORMS[nextStorm][3] * NIGHT / 720))
    nextStorm = nextStorm + 1
  end
  if timer.now() > saveAt then                  -- the night's clock survives a reload of the scripts (F9)
    mod.save({clock = clockTime, night = NIGHT, lzx = lz.x, lzz = lz.z, beacons = beacons and beacons.state() or nil})
    saveAt = timer.now() + 5
  end
  -- the flashlight's share: quick on and off, and now and then it stutters (often, and dimmer, on a low battery)
  local full = math.min(1, 0.4 + battery * 3)
  local target = lightOn and full or 0
  -- near it the light fails on its own: the more of it he sees and the closer it is, the more often (and at worst it
  -- goes out for a moment)
  local spook = math.max(panic, presence * 0.8)
  if lightOn then
    if flicker > 0 then
      flicker = flicker - e.dt
      target = math.random() < 0.4 + spook * 0.2 and (spook > 0.5 and 0 or 0.1) or full
    else
      local every = battery < 0.2 and 5 or 45
      if spook > 0.3 then every = math.min(every, 3.2 - spook * 2) end      -- at worst every 1.2 s
      if math.random() < e.dt / every then stutter(0.3 + math.random() * 0.5) end
    end
  end
  lit = lit + (target - lit) * math.min(1, e.dt * 14)
  lightButtonIcon()
  if beam then
    beam.enabled = true                         -- the grain needs it with the light off too
    beam:set("power", lit * (1 - strobe * 0.85))  -- a lightning flash outshines the flashlight
    aimBeam(e.dt)
  end
  -- lightning strobes
  strobe = 0
  local now = timer.now()
  for i = #flashes, 1, -1 do
    local age = now - flashes[i].at
    if age > 0.12 then table.remove(flashes, i)
    elseif age >= 0 then strobe = math.max(strobe, flashes[i].k * (1 - age / 0.12)) end
  end
  -- dawn: from 06:00 the night lifts over 45 s
  if clockTime >= NIGHT and dawn < 1 then
    if dawn == 0 then
      radio("06:00. First light. Pickup is inbound, hold on.", 7)
      timer.after(4, function() think("Light... finally.") end)
    end
    dawn = math.min(1, dawn + e.dt / 45)
    ambience(dawn * 0.7)                        -- the jungle wakes up
  end
  grade()
  fear(e.dt)
  goalStep()
  cineStep(e.dt)
  if beam then beam:set("black", cine.black) end
  if player.alive() and not game.paused() and not cine.locked then
    bobView(e.dt)
    resources(e.dt)
    lzCheck()
  end
end)

on("draw", function()
  if not (active and game.inHunt()) then return end
  local w, h = screen()
  if not cine.locked and cine.bars < 0.01 then
    local right = game.platform() == "android" and w - 110 or w - 14   -- (a phone: left of the call and weapon buttons)
    draw.text(right, 10, clock(), "#c8d0c0b0", 18, "right")
    drawGoal(right)
    local x = game.platform() == "android" and w / 2 + 50 or 14         -- (a phone: beside the game's menu tab)
    batteryMeter(x, 12, battery, meters.light, not lightOn and battery < 1, battery < BATTERY_MIN and not lightOn)
    staminaMeter(x, 38, stamina, meters.run, winded)
  end
  drawCine(w, h)
  drawThought()
end)

-- ---------------------------------------------------------------------------------------------------------------
-- the Caller

-- the scripts were reloaded (F9, the Mods screen) during a Nightfall hunt: carry on where the night was
if game.inHunt() and content.currentMap() == "nightfall" then
  active = true
  local saved = mod.load()
  reloaded = type(saved) == "table" and saved or {}
  lz.x, lz.z = tonumber(reloaded.lzx) or player.pos(), tonumber(reloaded.lzz) or select(3, player.pos())
  lz.checkAt = timer.now() + 10
  clockTime = type(saved) == "table" and tonumber(saved.clock) or 0
  NIGHT = type(saved) == "table" and tonumber(saved.night) or NIGHT
  while nextStorm <= #STORMS and clockTime >= STORMS[nextStorm][1] * NIGHT do nextStorm = nextStorm + 1 end
  setLook()
  for _, name in ipairs(HIDDEN) do hud.hide(name) end
  touchButtons(true)
end

-- the radio beacons he must switch on for the pickup are beacons.lua's
local bok
bok, beacons = pcall(require, "beacons")
if bok and type(beacons) == "table" and beacons.setup then
  beacons.setup({
    screen = screen,                                          -- its size in draw.* units
    active = function() return active end,
    lz = function() return lz.x, lz.z end,
    locked = function() return cine.locked end,
    dawn = function() return dawn > 0 end,
    lightOn = function() return lightOn end,
    think = think, radio = radio,
    saved = function() return reloaded and reloaded.beacons end,   -- after a reload: where they were
  })
else
  if not bok then print("Nightfall: no beacons.lua (" .. tostring(beacons) .. ")") end
  beacons = nil
end

-- the scenes (the drop-off, the pickup at dawn, the end) are scenes.lua's
local sok, scenes = pcall(require, "scenes")
if sok and type(scenes) == "table" and scenes.setup then
  hasIntro = scenes.intro ~= nil
  scenes.setup({
    active = function() return active end,
    progress = function() return active and clockTime / NIGHT or 0 end,
    dawn = function() return dawn end,                        -- 0 .. 1 once 06:00 has come
    lz = function() return lz.x, lz.z end,                    -- the landing zone (the drop-off point)
    fadeTo = fadeTo, barsTo = barsTo, title = title,          -- fade to black, letterbox bars, a title
    lock = lock,                                              -- hold him still for a scene (true / false)
    locked = function() return cine.locked end,
    think = think, radio = radio, flinch = flinch, addDread = addDread, seen = seen,
    lightOn = function() return lightOn end,
    beaconsDone = function() return not beacons or beacons.done() end,   -- all three on (no module: no beacons)
  })
elseif not sok then
  print("Nightfall: no scenes.lua yet (" .. tostring(scenes) .. ")")
end

-- its brain and the night's events are stalker.lua's; this is what they get from here
local ok, stalker = pcall(require, "stalker")
if ok and type(stalker) == "table" and stalker.setup then
  stalker.setup({
    screen = screen,                                          -- its size in draw.* units
    active = function() return active end,
    progress = function() return active and clockTime / NIGHT or 0 end,   -- >= 1: dawn
    lightOn = function() return lightOn end,
    battery = function() return battery end,                  -- the flashlight's charge, 0..1
    winded = function() return winded end,                    -- out of breath: he cannot run
    addDread = addDread,
    near = near,
    seen = seen,                                              -- how much of it he sees now (call each frame)
    flinch = flinch,
    radio = radio,
    think = think,                                            -- a thought of his, typed out on the screen
    reveal = function(x, z) weather.strike(x, z) end,        -- the lightning event brings the strobe
    scene = function() return cine.locked end,                -- a scene is playing: start nothing
    hidden = function() return crouched and not lightOn and stillFor >= 2 end,   -- he hides: it can lose him
    crouched = function() return crouched end,
    busy = function() return beacons ~= nil and beacons.busy() end,   -- switching a beacon on: busy, half-turned
    -- it reached him: the end is a scene (it drags him off); false = no scene, use c:attackHunter() as before
    claim = function(c) return sok and type(scenes) == "table" and scenes.claim and scenes.claim(c) or false end,
  })
elseif not ok then
  print("Nightfall: no stalker.lua yet (" .. tostring(stalker) .. ")")
end


-- Barajas v3 para PortMaster (LÖVE 11.5) — colección propia de Smok.
-- v3 (2026-12-23): diez juegos —los seis de la
-- v2.1 más Tute, Chinchón, Pocha y Burro—, menú principal rediseñado
-- en rejilla 2x5 y melodías el doble de largas con frases que varían.
-- La pantalla de carga retro de la v2.1 se conserva.
-- Diez juegos de baraja española en un paquete. Núcleo compartido: menú,
-- 5 barajas dibujadas por código, música generada por código por juego
-- (normalizada, sin assets de terceros) y efectos.
-- Controles: una sola fuente, botones crudos H700 corregidos en consola
-- (A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11) + cruceta por hat/ejes.
-- L1/R1 volumen, Select silencio, Select+Start sale, B en el título de
-- cada juego vuelve al menú principal. Sin shaders.

local W, H = 640, 480
local SUITS = { "Oros", "Copas", "Espadas", "Bastos" }

BARAJAS = { W = W, H = H, fonts = {}, held = {}, annotateMus = false, markStyle = "hint" }
local B = BARAJAS

B.DECKS = {
  { id = "clasica", name = "Clásica", desc = "Orla y figuras" },
  { id = "minimal", name = "Minimalista", desc = "Limpia, sin adornos" },
  { id = "oscura", name = "Oscura", desc = "Oscura y dorada" },
  { id = "taller", name = "Del taller", desc = "Madera y fieltro" },
  { id = "fiesta", name = "Fiesta", desc = "Colores y confeti" },
}
local deckIdx = 1

-- Opciones compartidas: baraja, volumen, silencio y veces abierto cada juego.
local music = { vol = 0.8, muted = false, src = nil, theme = nil, cache = {} }
local plays = {}
local function saveOpts()
  local parts = { B.DECKS[deckIdx].id, tostring(music.vol), music.muted and "1" or "0" }
  for _, g in ipairs({ "mus", "pueblo", "siete", "brisca", "escoba", "cinquillo",
                       "tute", "chinchon", "pocha", "burro" }) do
    parts[#parts + 1] = tostring(plays[g] or 0)
  end
  pcall(function() love.filesystem.write("barajas-v2.txt", table.concat(parts, " ")) end)
end
local function loadOpts()
  local ok, d = pcall(function() return love.filesystem.read("barajas-v2.txt") end)
  if ok and d then
    local f = {}
    for w in d:gmatch("%S+") do f[#f + 1] = w end
    for i, x in ipairs(B.DECKS) do if x.id == f[1] then deckIdx = i end end
    music.vol = math.max(0, math.min(1, tonumber(f[2]) or 0.8))
    music.muted = (f[3] == "1")
    local ids = { "mus", "pueblo", "siete", "brisca", "escoba", "cinquillo",
                  "tute", "chinchon", "pocha", "burro" }
    for i, g in ipairs(ids) do plays[g] = tonumber(f[3 + i]) or 0 end
  end
end
function B.deckIndex() return deckIdx end
function B.deckName() return B.DECKS[deckIdx].name end
function B.setDeck(id)
  for i, x in ipairs(B.DECKS) do if x.id == id then deckIdx = i end end
  saveOpts()
end
function B.musicRef() return music end
function B.musicLabel()
  return "Música " .. (music.muted and "silenciada" or math.floor(music.vol * 100 + 0.5) .. "%")
    .. " · L1/R1 volumen · Select silencio"
end

-- Música generada por código -------------------------------------------------
-- Un tema por juego: progresión, melodía y tempo propios. Se genera al
-- entrar (32 s en la v3, el doble que en la v2, 22050 Hz) y se
-- normaliza el pico a 0,9 para que suene presente sin saturar.
-- La melodía base de 8 notas se desarrolla en 4 frases: normal,
-- desplazada, una octava arriba y al revés, para que el bucle largo
-- no se haga repetitivo.
local THEMES = {
  menu      = { bpm = 96,  chords = { { 110, 164.81, 220, 261.63 }, { 87.31, 130.81, 174.61, 220 },
                                       { 98, 146.83, 196, 246.94 }, { 110, 164.81, 220, 329.63 } },
                mel = { 440, 523.25, 659.25, 523.25, 587.33, 440, 392, 440 } },
  mus       = { bpm = 84,  chords = { { 98, 146.83, 196, 246.94 }, { 87.31, 130.81, 174.61, 261.63 },
                                       { 82.41, 123.47, 164.81, 246.94 }, { 98, 146.83, 196, 293.66 } },
                mel = { 392, 493.88, 587.33, 493.88, 440, 392, 329.63, 392 } },
  pueblo    = { bpm = 112, chords = { { 130.81, 196, 261.63, 329.63 }, { 98, 146.83, 196, 246.94 },
                                       { 110, 164.81, 220, 261.63 }, { 98, 146.83, 196, 293.66 } },
                mel = { 523.25, 659.25, 783.99, 659.25, 587.33, 523.25, 440, 523.25 } },
  siete     = { bpm = 92,  chords = { { 110, 164.81, 220, 261.63 }, { 87.31, 130.81, 174.61, 220 },
                                       { 98, 146.83, 196, 246.94 }, { 110, 164.81, 220, 329.63 } },
                mel = { 440, 523.25, 659.25, 523.25, 587.33, 440, 392, 440 } },
  brisca    = { bpm = 104, chords = { { 146.83, 220, 293.66, 349.23 }, { 110, 164.81, 220, 261.63 },
                                       { 98, 146.83, 196, 246.94 }, { 110, 164.81, 220, 329.63 } },
                mel = { 587.33, 698.46, 880, 698.46, 659.25, 587.33, 523.25, 587.33 } },
  escoba    = { bpm = 100, chords = { { 87.31, 130.81, 174.61, 220 }, { 110, 164.81, 220, 261.63 },
                                       { 98, 146.83, 196, 246.94 }, { 130.81, 196, 261.63, 329.63 } },
                mel = { 349.23, 440, 523.25, 440, 493.88, 440, 392, 349.23 } },
  cinquillo = { bpm = 118, chords = { { 130.81, 196, 261.63, 329.63 }, { 110, 164.81, 220, 261.63 },
                                       { 87.31, 130.81, 174.61, 220 }, { 98, 146.83, 196, 293.66 } },
                mel = { 523.25, 587.33, 659.25, 783.99, 659.25, 587.33, 523.25, 440 } },
  tute      = { bpm = 88,  chords = { { 98, 146.83, 196, 293.66 }, { 110, 164.81, 220, 261.63 },
                                       { 87.31, 130.81, 174.61, 220 }, { 82.41, 123.47, 164.81, 246.94 } },
                mel = { 392, 440, 493.88, 587.33, 523.25, 493.88, 440, 392 } },
  chinchon  = { bpm = 100, chords = { { 110, 164.81, 220, 329.63 }, { 98, 146.83, 196, 246.94 },
                                       { 87.31, 130.81, 174.61, 261.63 }, { 98, 146.83, 196, 293.66 } },
                mel = { 440, 659.25, 523.25, 659.25, 587.33, 493.88, 440, 392 } },
  pocha     = { bpm = 108, chords = { { 130.81, 196, 261.63, 392 }, { 110, 164.81, 220, 261.63 },
                                       { 98, 146.83, 196, 246.94 }, { 87.31, 130.81, 174.61, 220 } },
                mel = { 523.25, 783.99, 659.25, 523.25, 587.33, 659.25, 587.33, 440 } },
  burro     = { bpm = 126, chords = { { 146.83, 220, 293.66, 440 }, { 130.81, 196, 261.63, 329.63 },
                                       { 110, 164.81, 220, 261.63 }, { 98, 146.83, 196, 293.66 } },
                mel = { 587.33, 587.33, 698.46, 587.33, 523.25, 587.33, 880, 698.46 } },
}
local function makeTheme(id)
  local th = THEMES[id] or THEMES.menu
  local rate, secs = 22050, 32
  local beat = 60 / th.bpm
  local mel32 = {}
  for i = 1, 8 do mel32[i] = th.mel[i] end
  for i = 1, 8 do mel32[8 + i] = th.mel[(i + 1) % 8 + 1] end
  for i = 1, 8 do mel32[16 + i] = th.mel[i] * (i <= 4 and 2 or 1) end
  for i = 1, 8 do mel32[24 + i] = th.mel[9 - i] end
  local samples, peak = {}, 0
  for i = 0, rate * secs - 1 do
    local t = i / rate
    local bar = math.floor(t / (beat * 4)) % 4 + 1 -- progresión de 4 compases
    local bt = (t % (beat * 4)) / beat -- 0..4 dentro del compás
    local chord = th.chords[bar]
    -- bajo en tiempos 1 y 3, arpegio en corcheas, melodía en negras
    local bass = chord[1] / 2
    local benv = math.exp(-(bt % 2) * 2.2)
    local arpIdx = math.floor(bt * 2) % 4 + 1
    local af = chord[arpIdx] * 2
    local aenv = math.exp(-((bt * 2) % 1) * 3.5)
    local mf = mel32[(math.floor(t / beat) % 32) + 1]
    local menv = math.exp(-((t / beat) % 1) * 2.6)
    local s = math.sin(2 * math.pi * bass * t) * benv * 0.55
      + (math.sin(2 * math.pi * af * t) + 0.3 * math.sin(4 * math.pi * af * t)) * aenv * 0.30
      + (math.sin(2 * math.pi * mf * t) + 0.25 * math.sin(4 * math.pi * mf * t)) * menv * 0.38
    local fade = math.min(1, t / 0.4, (secs - t) / 0.4)
    s = s * fade
    samples[i + 1] = s
    if math.abs(s) > peak then peak = math.abs(s) end
  end
  local sd = love.sound.newSoundData(rate * secs, rate, 16, 1)
  local gain = peak > 0 and (0.9 / peak) or 1
  for i = 1, #samples do sd:setSample(i - 1, math.max(-1, math.min(1, samples[i] * gain))) end
  local src = love.audio.newSource(sd, "static")
  src:setLooping(true)
  return src
end
local function playTheme(id)
  if music.theme == id and music.src then return end
  local ok, src = pcall(function()
    if not music.cache[id] then music.cache[id] = makeTheme(id) end
    return music.cache[id]
  end)
  if not ok then print("[barajas] música no disponible: " .. tostring(src)); return end
  if music.src then music.src:stop() end
  music.src, music.theme = src, id
  music.src:setVolume(music.muted and 0 or music.vol)
  music.src:play()
  print("[barajas] tema " .. id .. " vol=" .. music.vol .. " muted=" .. tostring(music.muted))
end
local function applyVol()
  if music.src then music.src:setVolume(music.muted and 0 or music.vol) end
  saveOpts()
end

-- Efectos cortos generados por código
local sfxCache = {}
local function makeSfx(name)
  local rate = 22050
  local notes = {
    select = { { 660, 0.07 } }, play = { { 330, 0.06 }, { 440, 0.08 } },
    deal = { { 520, 0.05 }, { 390, 0.05 }, { 520, 0.07 } },
    win = { { 523.25, 0.12 }, { 659.25, 0.12 }, { 783.99, 0.22 } },
    lose = { { 392, 0.16 }, { 329.63, 0.16 }, { 261.63, 0.26 } },
  }
  local seq = notes[name] or notes.select
  local total = 0
  for _, n in ipairs(seq) do total = total + n[2] end
  local sd = love.sound.newSoundData(math.floor(rate * total), rate, 16, 1)
  local pos = 0
  for _, n in ipairs(seq) do
    local len = math.floor(rate * n[2])
    for i = 0, len - 1 do
      local t = i / rate
      local env = math.exp(-t * 9)
      sd:setSample(pos + i, math.sin(2 * math.pi * n[1] * t) * env * 0.7)
    end
    pos = pos + len
  end
  return love.audio.newSource(sd, "static")
end
function B.sfx(name)
  if music.muted then return end
  local ok = pcall(function()
    if not sfxCache[name] then sfxCache[name] = makeSfx(name) end
    local s = sfxCache[name]:clone()
    s:setVolume(math.min(1, music.vol + 0.15))
    s:play()
  end)
  if not ok then print("[barajas] sfx " .. name .. " no disponible") end
end

-- Entrada compartida: una sola fuente (botones crudos H700) ------------------
local prevBtn, framePressed, frameNo, polledFrame = {}, {}, 0, -1
function B.poll()
  if polledFrame == frameNo then return framePressed end
  polledFrame = frameNo
  local now = { a = false, b = false, x = false, y = false, l1 = false, r1 = false,
                select = false, start = false, left = false, right = false, up = false, down = false }
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if j:isDown(4) then now.a = true end      -- A físico
    if j:isDown(5) then now.b = true end      -- B físico
    if j:isDown(7) then now.x = true end      -- X físico
    if j:isDown(6) then now.y = true end      -- Y físico
    if j:isDown(8) then now.l1 = true end
    if j:isDown(9) then now.r1 = true end
    if j:isDown(10) then now.select = true end
    if j:isDown(11) then now.start = true end
    local hat = (j:getHatCount() >= 1 and j:getHat(1)) or "c"
    local lx = (j:getAxisCount() >= 1 and j:getAxis(1)) or 0
    local ly = (j:getAxisCount() >= 2 and j:getAxis(2)) or 0
    if hat == "l" or hat == "lu" or hat == "ld" or lx < -0.45 then now.left = true end
    if hat == "r" or hat == "ru" or hat == "rd" or lx > 0.45 then now.right = true end
    if hat == "u" or hat == "lu" or hat == "ru" or ly < -0.45 then now.up = true end
    if hat == "d" or hat == "ld" or hat == "rd" or ly > 0.45 then now.down = true end
  end
  local kb = love.keyboard.isDown
  if kb("return") or kb("z") then now.a = true end
  if kb("backspace") or kb("x") then now.b = true end
  if kb("c") then now.x = true end
  if kb("v") then now.y = true end
  if kb("q") then now.l1 = true end
  if kb("e") then now.r1 = true end
  if kb("m") then now.select = true end
  if kb("left") then now.left = true end
  if kb("right") then now.right = true end
  if kb("up") then now.up = true end
  if kb("down") then now.down = true end
  framePressed = {}
  for k, v in pairs(now) do framePressed[k] = v and not prevBtn[k] end
  prevBtn, B.held = now, now
  return framePressed
end

-- Dibujo compartido ----------------------------------------------------------
function B.setColor(r, g, b, a) love.graphics.setColor(r, g, b, a or 1) end
function B.text(s, x, y, font, align, w)
  love.graphics.setFont(font or B.fonts.mid)
  if align then love.graphics.printf(s, x, y, w or W, align)
  else love.graphics.print(s, x, y) end
end
local setColor, text = B.setColor, B.text

local SUIT_COLOR = { { 0.85, 0.62, 0.05 }, { 0.75, 0.15, 0.20 }, { 0.15, 0.30, 0.75 }, { 0.12, 0.55, 0.25 } }
local function palette()
  local id = B.DECKS[deckIdx].id
  if id == "oscura" then return { bg = { 0.10, 0.10, 0.16 }, edge = { 0.85, 0.68, 0.25 }, ink = { 0.95, 0.90, 0.75 }, back = { 0.16, 0.16, 0.28 }, backInk = { 0.85, 0.68, 0.25 } } end
  if id == "minimal" then return { bg = { 1, 1, 1 }, edge = { 0.75, 0.75, 0.75 }, ink = { 0.15, 0.15, 0.15 }, back = { 0.15, 0.35, 0.55 }, backInk = { 1, 1, 1 } } end
  if id == "taller" then return { bg = { 0.96, 0.89, 0.74 }, edge = { 0.42, 0.27, 0.13 }, ink = { 0.30, 0.20, 0.10 }, back = { 0.07, 0.32, 0.16 }, backInk = { 0.95, 0.80, 0.35 } } end
  if id == "fiesta" then return { bg = { 1, 0.98, 0.94 }, edge = { 0.80, 0.20, 0.55 }, ink = { 0.25, 0.15, 0.35 }, back = { 0.55, 0.15, 0.60 }, backInk = { 0.25, 0.90, 0.85 } } end
  return { bg = { 0.98, 0.94, 0.82 }, edge = { 0.55, 0.35, 0.15 }, ink = { 0.25, 0.18, 0.10 }, back = { 0.55, 0.12, 0.18 }, backInk = { 0.95, 0.80, 0.35 } }
end

local function drawSuit(suit, cx, cy, s)
  local id = B.DECKS[deckIdx].id
  local c = SUIT_COLOR[suit]
  if id == "oscura" and suit == 3 then c = { 0.55, 0.70, 1.0 } end
  if id == "oscura" and suit == 4 then c = { 0.35, 0.85, 0.45 } end
  setColor(c[1], c[2], c[3])
  local adorned = id ~= "minimal"
  if suit == 1 then -- oro: moneda con orla y cara
    love.graphics.circle("fill", cx, cy, s)
    setColor(1, 0.9, 0.4); love.graphics.circle("fill", cx, cy, s * 0.74)
    setColor(c[1], c[2], c[3]); love.graphics.circle("line", cx, cy, s * 0.56)
    love.graphics.circle("fill", cx, cy, s * 0.30)
    setColor(1, 0.95, 0.6); love.graphics.circle("fill", cx - s * 0.35, cy - s * 0.35, s * 0.14)
    if adorned then
      setColor(c[1], c[2], c[3])
      for i = 0, 11 do local a = i * math.pi / 6
        love.graphics.circle("fill", cx + math.cos(a) * s * 0.87, cy + math.sin(a) * s * 0.87, s * 0.08) end
    end
  elseif suit == 2 then -- copa: cáliz con vino, pie y asas
    love.graphics.polygon("fill", cx - s, cy - s, cx + s, cy - s, cx + s * 0.45, cy + s * 0.35, cx - s * 0.45, cy + s * 0.35)
    if adorned then
      setColor(0.45, 0.08, 0.18); love.graphics.polygon("fill", cx - s * 0.88, cy - s * 0.82, cx + s * 0.88, cy - s * 0.82, cx + s * 0.62, cy - s * 0.30, cx - s * 0.62, cy - s * 0.30)
      setColor(1, 0.85, 0.45); love.graphics.rectangle("fill", cx - s, cy - s, s * 2, s * 0.18)
      setColor(c[1], c[2], c[3])
      love.graphics.arc("line", "open", cx - s * 0.95, cy - s * 0.35, s * 0.38, math.pi * 0.5, math.pi * 1.5)
      love.graphics.arc("line", "open", cx + s * 0.95, cy - s * 0.35, s * 0.38, -math.pi * 0.5, math.pi * 0.5)
    end
    love.graphics.rectangle("fill", cx - s * 0.16, cy + s * 0.35, s * 0.32, s * 0.55)
    love.graphics.circle("fill", cx, cy + s * 0.62, s * 0.22)
    love.graphics.polygon("fill", cx - s * 0.75, cy + s * 1.12, cx + s * 0.75, cy + s * 1.12, cx + s * 0.45, cy + s * 0.88, cx - s * 0.45, cy + s * 0.88)
  elseif suit == 3 then -- espada: hoja con filo, guarda, pomo y borla
    love.graphics.polygon("fill", cx, cy - s * 1.3, cx + s * 0.26, cy + s * 0.45, cx - s * 0.26, cy + s * 0.45)
    if adorned then
      setColor(1, 1, 1, 0.55); love.graphics.polygon("fill", cx, cy - s * 1.3, cx + s * 0.10, cy + s * 0.45, cx - s * 0.02, cy + s * 0.45)
      setColor(0.75, 0.15, 0.20); love.graphics.polygon("fill", cx + s * 0.14, cy + s * 0.69, cx + s * 0.55, cy + s * 1.05, cx + s * 0.14, cy + s * 1.0)
    end
    setColor(0.85, 0.62, 0.05)
    love.graphics.rectangle("fill", cx - s * 0.9, cy + s * 0.45, s * 1.8, s * 0.24)
    love.graphics.circle("fill", cx - s * 0.9, cy + s * 0.57, s * 0.16)
    love.graphics.circle("fill", cx + s * 0.9, cy + s * 0.57, s * 0.16)
    love.graphics.rectangle("fill", cx - s * 0.14, cy + s * 0.69, s * 0.28, s * 0.42)
    love.graphics.circle("fill", cx, cy + s * 1.22, s * 0.20)
  else -- basto: garrote con nudos y hojas
    love.graphics.polygon("fill", cx - s * 0.30, cy + s * 1.15, cx + s * 0.30, cy + s * 1.15,
      cx + s * 0.58, cy - s * 0.55, cx, cy - s * 1.2, cx - s * 0.58, cy - s * 0.55)
    setColor(0.45, 0.28, 0.10)
    love.graphics.rectangle("fill", cx - s * 0.45, cy + s * 0.25, s * 0.9, s * 0.2)
    love.graphics.rectangle("fill", cx - s * 0.38, cy + s * 0.75, s * 0.76, s * 0.16)
    if adorned then
      love.graphics.circle("fill", cx - s * 0.25, cy - s * 0.45, s * 0.16)
      love.graphics.circle("fill", cx + s * 0.28, cy - s * 0.05, s * 0.14)
      setColor(0.12, 0.55, 0.25)
      love.graphics.polygon("fill", cx, cy - s * 1.2, cx - s * 0.55, cy - s * 1.45, cx - s * 0.15, cy - s * 0.95)
      love.graphics.polygon("fill", cx, cy - s * 1.2, cx + s * 0.55, cy - s * 1.45, cx + s * 0.15, cy - s * 0.95)
    end
  end
end

-- Figuras originales dibujadas por código, más trabajadas que en v1:
-- rey con corona, barba y manto; caballo con crin y brida; sota con
-- gorra, cara y pañuelo. Sin copiar barajas comerciales.
local function drawFigure(card, cx, cy, s)
  local c = SUIT_COLOR[card.suit]
  if card.rank == 12 then -- rey
    setColor(c[1], c[2], c[3]) -- manto
    love.graphics.polygon("fill", cx - s * 0.95, cy + s * 1.15, cx - s * 0.55, cy + s * 0.15, cx + s * 0.55, cy + s * 0.15, cx + s * 0.95, cy + s * 1.15)
    setColor(1, 0.85, 0.45); love.graphics.rectangle("fill", cx - s * 0.95, cy + s * 0.95, s * 1.9, s * 0.2)
    setColor(0.96, 0.80, 0.62); love.graphics.circle("fill", cx, cy - s * 0.18, s * 0.46) -- cara
    setColor(0.92, 0.90, 0.85) -- barba
    love.graphics.polygon("fill", cx - s * 0.42, cy - s * 0.05, cx + s * 0.42, cy - s * 0.05, cx, cy + s * 0.75)
    setColor(0.25, 0.18, 0.10)
    love.graphics.circle("fill", cx - s * 0.17, cy - s * 0.28, s * 0.06)
    love.graphics.circle("fill", cx + s * 0.17, cy - s * 0.28, s * 0.06)
    setColor(0.85, 0.62, 0.05) -- corona
    love.graphics.polygon("fill", cx - s * 0.55, cy - s * 0.45, cx - s * 0.55, cy - s * 1.05, cx - s * 0.25, cy - s * 0.62, cx, cy - s * 1.2, cx + s * 0.25, cy - s * 0.62, cx + s * 0.55, cy - s * 1.05, cx + s * 0.55, cy - s * 0.45)
    setColor(0.75, 0.15, 0.20); love.graphics.circle("fill", cx, cy - s * 0.58, s * 0.13)
    setColor(0.15, 0.30, 0.75); love.graphics.circle("fill", cx - s * 0.35, cy - s * 0.58, s * 0.09)
    love.graphics.circle("fill", cx + s * 0.35, cy - s * 0.58, s * 0.09)
  elseif card.rank == 11 then -- caballo
    setColor(0.45, 0.28, 0.10) -- crin
    love.graphics.polygon("fill", cx - s * 0.85, cy + s * 1.1, cx - s * 0.55, cy - s * 0.5, cx - s * 0.05, cy - s * 1.05, cx + s * 0.15, cy - s * 0.4, cx - s * 0.25, cy + s * 1.1)
    setColor(0.72, 0.50, 0.30) -- cabeza
    love.graphics.polygon("fill", cx - s * 0.55, cy + s * 1.1, cx - s * 0.30, cy - s * 0.35, cx + s * 0.15, cy - s * 1.05, cx + s * 0.55, cy - s * 0.80, cx + s * 1.0, cy - s * 0.05, cx + s * 0.60, cy + s * 0.30, cx + s * 0.15, cy + s * 0.12, cx + s * 0.35, cy + s * 1.1)
    setColor(0.60, 0.40, 0.22); love.graphics.polygon("fill", cx + s * 0.10, cy - s * 1.0, cx + s * 0.02, cy - s * 1.35, cx + s * 0.38, cy - s * 1.02) -- oreja
    setColor(1, 1, 1); love.graphics.circle("fill", cx + s * 0.28, cy - s * 0.48, s * 0.14)
    setColor(0.2, 0.15, 0.1); love.graphics.circle("fill", cx + s * 0.30, cy - s * 0.48, s * 0.07)
    love.graphics.circle("fill", cx + s * 0.82, cy + s * 0.08, s * 0.08) -- ollar
    setColor(c[1], c[2], c[3]) -- brida
    love.graphics.setLineWidth(math.max(2, s * 0.09))
    love.graphics.line(cx + s * 0.05, cy - s * 0.85, cx + s * 0.85, cy + s * 0.05)
    love.graphics.line(cx - s * 0.25, cy - s * 0.1, cx + s * 0.55, cy + s * 0.28)
    love.graphics.setLineWidth(1)
    setColor(0.85, 0.62, 0.05); love.graphics.circle("fill", cx + s * 0.42, cy - s * 0.18, s * 0.11)
  elseif card.rank == 10 then -- sota
    setColor(c[1], c[2], c[3]) -- jubón
    love.graphics.polygon("fill", cx - s * 0.85, cy + s * 1.15, cx - s * 0.45, cy + s * 0.30, cx + s * 0.45, cy + s * 0.30, cx + s * 0.85, cy + s * 1.15)
    setColor(1, 0.85, 0.45); love.graphics.rectangle("fill", cx - s * 0.85, cy + s * 0.92, s * 1.7, s * 0.18)
    setColor(0.96, 0.80, 0.62); love.graphics.circle("fill", cx, cy - s * 0.12, s * 0.44) -- cara
    setColor(0.25, 0.18, 0.10)
    love.graphics.circle("fill", cx - s * 0.16, cy - s * 0.20, s * 0.06)
    love.graphics.circle("fill", cx + s * 0.16, cy - s * 0.20, s * 0.06)
    love.graphics.arc("line", "open", cx, cy + s * 0.02, s * 0.18, math.pi * 0.15, math.pi * 0.85)
    setColor(0.75, 0.15, 0.20) -- pañuelo
    love.graphics.polygon("fill", cx - s * 0.45, cy + s * 0.28, cx + s * 0.45, cy + s * 0.28, cx, cy + s * 0.72)
    setColor(c[1], c[2], c[3]) -- gorra
    love.graphics.polygon("fill", cx - s * 0.85, cy - s * 0.38, cx - s * 0.45, cy - s * 1.0, cx + s * 0.50, cy - s * 1.15, cx + s * 0.90, cy - s * 0.45, cx + s * 0.20, cy - s * 0.30)
    setColor(0.85, 0.62, 0.05); love.graphics.rectangle("fill", cx - s * 0.9, cy - s * 0.48, s * 1.8, s * 0.22)
    love.graphics.circle("fill", cx + s * 0.50, cy - s * 1.15, s * 0.17) -- pompón
  end
end

-- Disposición tradicional de pips para 1..7 (fracciones de la carta)
local PIPS = {
  [2] = { { 0.5, 0.24 }, { 0.5, 0.76 } },
  [3] = { { 0.28, 0.22 }, { 0.5, 0.5 }, { 0.72, 0.78 } },
  [4] = { { 0.28, 0.24 }, { 0.72, 0.24 }, { 0.28, 0.76 }, { 0.72, 0.76 } },
  [5] = { { 0.28, 0.22 }, { 0.72, 0.22 }, { 0.5, 0.5 }, { 0.28, 0.78 }, { 0.72, 0.78 } },
  [6] = { { 0.28, 0.20 }, { 0.72, 0.20 }, { 0.28, 0.5 }, { 0.72, 0.5 }, { 0.28, 0.80 }, { 0.72, 0.80 } },
  [7] = { { 0.28, 0.18 }, { 0.72, 0.18 }, { 0.5, 0.34 }, { 0.28, 0.5 }, { 0.72, 0.5 }, { 0.28, 0.82 }, { 0.72, 0.82 } },
}
local function rankLabel(c)
  if c.rank == 10 then return "S" elseif c.rank == 11 then return "C"
  elseif c.rank == 12 then return "R" else return tostring(c.rank) end
end

function B.drawCard(x, y, w, h, card, faceUp, marked, cursor)
  local pal = palette()
  local id = B.DECKS[deckIdx].id
  setColor(0, 0, 0, 0.35); love.graphics.rectangle("fill", x + 3, y + 4, w, h, 8, 8)
  if cursor then setColor(1, 0.85, 0.2); love.graphics.rectangle("fill", x - 4, y - 4, w + 8, h + 8, 10, 10) end
  setColor(pal.bg[1], pal.bg[2], pal.bg[3])
  love.graphics.rectangle("fill", x, y, w, h, 8, 8)
  if id == "fiesta" then
    local cols = { { 0.85, 0.2, 0.3 }, { 0.95, 0.65, 0.1 }, { 0.2, 0.7, 0.35 }, { 0.2, 0.45, 0.9 }, { 0.65, 0.3, 0.85 } }
    for i = 0, 9 do
      local cc = cols[i % 5 + 1]; setColor(cc[1], cc[2], cc[3])
      love.graphics.rectangle("fill", x + i * w / 10, y, w / 10, 5)
      love.graphics.rectangle("fill", x + i * w / 10, y + h - 5, w / 10, 5)
    end
  end
  setColor(pal.edge[1], pal.edge[2], pal.edge[3]); love.graphics.rectangle("line", x, y, w, h, 8, 8)
  if id == "clasica" or id == "taller" then
    love.graphics.rectangle("line", x + 4, y + 4, w - 8, h - 8, 6, 6)
    if w >= 60 then
      for _, p in ipairs({ { x + 4, y + 4 }, { x + w - 4, y + 4 }, { x + 4, y + h - 4 }, { x + w - 4, y + h - 4 } }) do
        love.graphics.circle("fill", p[1], p[2], 3)
      end
    end
  end
  if not faceUp then
    setColor(pal.back[1], pal.back[2], pal.back[3]); love.graphics.rectangle("fill", x + 5, y + 5, w - 10, h - 10, 6, 6)
    setColor(pal.backInk[1], pal.backInk[2], pal.backInk[3])
    if id == "taller" then
      for i = 0, 3 do love.graphics.circle("line", x + w / 2, y + h / 2, 6 + i * 6) end
      text("S", x, y + h / 2 - 14, B.fonts.big, "center", w) -- monograma del taller
    elseif id == "fiesta" then
      local cols = { { 0.95, 0.8, 0.25 }, { 0.25, 0.9, 0.85 }, { 1, 0.45, 0.65 }, { 0.55, 0.95, 0.45 } }
      for i = 1, 14 do
        local cc = cols[i % 4 + 1]; setColor(cc[1], cc[2], cc[3])
        local px = x + 10 + ((i * 37 + i * i * 11) % math.max(10, w - 20))
        local py = y + 10 + ((i * 53 + i * i * 7) % math.max(10, h - 20))
        love.graphics.circle("fill", px, py, 3)
      end
    elseif id == "minimal" then
      love.graphics.circle("line", x + w / 2, y + h / 2, math.min(w, h) * 0.28)
    else
      for i = 0, 3 do love.graphics.circle("line", x + w / 2, y + h / 2, 6 + i * 6) end
      if w >= 60 then
        for i = 0, 7 do local a = i * math.pi / 4
          love.graphics.circle("fill", x + w / 2 + math.cos(a) * w * 0.34, y + h / 2 + math.sin(a) * h * 0.34, 2.5) end
      end
    end
    return
  end
  local c = SUIT_COLOR[card.suit]
  if id == "oscura" and card.suit == 3 then c = { 0.55, 0.70, 1.0 } end
  if id == "oscura" and card.suit == 4 then c = { 0.35, 0.85, 0.45 } end
  setColor(c[1], c[2], c[3])
  text(rankLabel(card), x + 6, y + 3, w >= 70 and B.fonts.big or B.fonts.mid)
  if B.annotateMus and card.rank == 3 then text("=R", x + w - 30, y + 6, B.fonts.small) end
  if B.annotateMus and card.rank == 2 then text("=1", x + w - 30, y + 6, B.fonts.small) end
  if id ~= "minimal" and card.rank >= 10 and w >= 56 then
    -- panel de figura con fondo suave
    setColor(c[1], c[2], c[3], 0.14)
    love.graphics.rectangle("fill", x + w * 0.14, y + h * 0.16, w * 0.72, h * 0.52, 8, 8)
    setColor(c[1], c[2], c[3], 0.55)
    love.graphics.rectangle("line", x + w * 0.14, y + h * 0.16, w * 0.72, h * 0.52, 8, 8)
    drawFigure(card, x + w / 2, y + h * 0.42, w * 0.25)
    drawSuit(card.suit, x + w / 2, y + h * 0.73, w * 0.11)
  elseif card.rank == 1 then
    drawSuit(card.suit, x + w / 2, y + h * 0.52, w * (id == "minimal" and 0.32 or 0.28))
  elseif PIPS[card.rank] and w >= 56 and id ~= "minimal" then
    for _, p in ipairs(PIPS[card.rank]) do
      drawSuit(card.suit, x + w * p[1], y + h * (0.16 + p[2] * 0.58), w * 0.115)
    end
  else
    drawSuit(card.suit, x + w / 2, y + h * 0.52, w * (id == "minimal" and 0.30 or 0.24))
  end
  if w >= 70 then
    setColor(pal.ink[1], pal.ink[2], pal.ink[3])
    text(SUITS[card.suit], x, y + h - 24, B.fonts.small, "center", w)
  end
  if marked and B.markStyle == "discard" then
    setColor(0.85, 0.1, 0.1, 0.85)
    love.graphics.setLineWidth(5)
    love.graphics.line(x + 8, y + 8, x + w - 8, y + h - 8)
    love.graphics.line(x + w - 8, y + 8, x + 8, y + h - 8)
    love.graphics.setLineWidth(1)
    text("DESCARTA", x, y - 22, B.fonts.small, "center", w)
  elseif marked then -- pista / carta jugable / combinación elegida
    setColor(0.35, 0.95, 0.45)
    love.graphics.setLineWidth(4)
    love.graphics.rectangle("line", x + 2, y + 2, w - 4, h - 4, 8, 8)
    love.graphics.setLineWidth(1)
    love.graphics.circle("fill", x + w - 10, y + 10, 5)
  end
end

function B.drawDeckScreen(sel)
  setColor(0.07, 0.32, 0.16); love.graphics.rectangle("fill", 0, 0, W, H)
  setColor(1, 0.9, 0.5); text("Elige baraja", 0, 22, B.fonts.big, "center", W)
  local bw, x = 114, 20
  for i, d in ipairs(B.DECKS) do
    if i == sel then setColor(1, 0.85, 0.2); love.graphics.rectangle("fill", x, 66, bw, 62, 8, 8); setColor(0, 0, 0)
    else setColor(0, 0, 0, 0.35); love.graphics.rectangle("fill", x, 66, bw, 62, 8, 8); setColor(1, 1, 1) end
    text(d.name, x, 72, B.fonts.small, "center", bw)
    text(d.desc, x + 4, 94, B.fonts.small, "center", bw - 8)
    x = x + bw + 8
  end
  local prev = { { suit = 1, rank = 12 }, { suit = 2, rank = 11 }, { suit = 3, rank = 10 }, { suit = 4, rank = 7 } }
  for i, c in ipairs(prev) do B.drawCard(52 + (i - 1) * 112, 170, 92, 118, c, true) end
  B.drawCard(500, 170, 92, 118, nil, false)
  setColor(1, 1, 1); text("Rey de oros · Caballo de copas · Sota de espadas · 7 de bastos · dorso", 0, 300, B.fonts.small, "center", W)
  text(B.musicLabel(), 0, 378, B.fonts.small, "center", W)
  text("Izq/Der cambia (se guarda para todos los juegos)    A/B = Volver", 0, 420, B.fonts.mid, "center", W)
end

-- Menú principal -------------------------------------------------------------
local GAMES = {
  { id = "mus", name = "Mus", desc = "Parejas, lances y órdagos", card = { suit = 1, rank = 12 } },
  { id = "pueblo", name = "Mus del pueblo", desc = "Torneo con personajes", card = { suit = 2, rank = 11 } },
  { id = "siete", name = "Siete y media", desc = "Tú contra la banca", card = { suit = 3, rank = 7 } },
  { id = "brisca", name = "Brisca", desc = "Bazas y triunfo", card = { suit = 1, rank = 1 } },
  { id = "escoba", name = "Escoba", desc = "Captura sumando 15", card = { suit = 1, rank = 7 } },
  { id = "cinquillo", name = "Cinquillo", desc = "Secuencias por palo", card = { suit = 4, rank = 5 } },
  { id = "tute", name = "Tute", desc = "Asistir, montar y cantar", card = { suit = 2, rank = 12 } },
  { id = "chinchon", name = "Chinchón", desc = "Ligar y cerrar", card = { suit = 3, rank = 10 } },
  { id = "pocha", name = "Pocha", desc = "Pide tus bazas", card = { suit = 4, rank = 3 } },
  { id = "burro", name = "Burro", desc = "Junta 4 iguales", card = { suit = 1, rank = 11 } },
}
local menuSel, current, currentId = 1, nil, nil
local modules = {}

local function loadModule(id)
  if modules[id] then return modules[id] end
  local m
  if id == "mus" then m = require("games.mus")
  elseif id == "pueblo" then m = require("games.pueblo")
  elseif id == "siete" then m = require("games.siete")
  elseif id == "brisca" or id == "escoba" or id == "cinquillo" then
    local nuevos = require("games.nuevos")
    modules.brisca, modules.escoba, modules.cinquillo = nuevos.brisca, nuevos.escoba, nuevos.cinquillo
    m = modules[id]
  else
    local v3 = require("games.v3")
    modules.tute, modules.chinchon, modules.pocha, modules.burro =
      v3.tute, v3.chinchon, v3.pocha, v3.burro
    m = modules[id]
  end
  modules[id] = m
  return m
end

local function enterGame(id)
  current = loadModule(id)
  currentId = id
  B.annotateMus = (id == "mus" or id == "pueblo")
  B.markStyle = B.annotateMus and "discard" or "hint"
  plays[id] = (plays[id] or 0) + 1
  saveOpts()
  playTheme(id)
  current.load()
  B.sfx("select")
  print("[barajas] entra en " .. id)
end
local function backToMenu()
  current, currentId = nil, nil
  B.annotateMus = false
  playTheme("menu")
  B.sfx("select")
  print("[barajas] menú principal")
end

local function musicKeys(pr)
  if pr.l1 then music.vol = math.max(0, music.vol - 0.1); if music.vol > 0 then music.muted = false end; applyVol() end
  if pr.r1 then music.vol = math.min(1, music.vol + 0.1); music.muted = false; applyVol() end
  if pr.select and not B.held.start then music.muted = not music.muted; applyVol() end
end

local function drawMenu()
  -- v3: rejilla 2x5 para los diez juegos, todo visible sin scroll.
  setColor(0.05, 0.24, 0.12); love.graphics.rectangle("fill", 0, 0, W, H)
  setColor(0.72, 0.52, 0.16); love.graphics.ellipse("fill", W / 2, 262, 318, 208)
  setColor(0.07, 0.32, 0.16); love.graphics.ellipse("fill", W / 2, 262, 312, 202)
  setColor(1, 0.9, 0.5); text("BARAJAS", 0, 8, B.fonts.title, "center", W)
  setColor(1, 1, 1); text("Diez juegos de baraja española · v3", 0, 70, B.fonts.small, "center", W)
  for i, g in ipairs(GAMES) do
    local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
    local x, y = 34 + col * 292, 94 + row * 64
    local fg = { 1, 1, 1 }
    if i == menuSel then setColor(1, 0.85, 0.2); love.graphics.rectangle("fill", x - 3, y - 3, 282, 62, 10, 10); fg = { 0, 0, 0 }
    else setColor(0, 0, 0, 0.35); love.graphics.rectangle("fill", x - 3, y - 3, 282, 62, 10, 10) end
    B.drawCard(x + 4, y + 3, 38, 50, g.card, true)
    setColor(fg[1], fg[2], fg[3])
    text(g.name, x + 52, y + 4, B.fonts.big)
    local desc = g.desc
    if (plays[g.id] or 0) > 0 then desc = desc .. " · " .. plays[g.id] .. "×" end
    text(desc, x + 52, y + 36, B.fonts.small)
  end
  setColor(1, 1, 1)
  text("Cruceta elige · A jugar · X baraja: " .. B.deckName(), 0, 420, B.fonts.mid, "center", W)
  text(B.musicLabel() .. " · Select+Start sale", 0, 448, B.fonts.small, "center", W)
end

-- Pantalla de carga retro (v2.1, conservada en v3) --------------------------------------------
-- Guiño a los microordenadores de cinta: franjas laterales que corren
-- (como al cargar de casete), LOAD "BARAJAS", cartas de los cuatro palos
-- que se van revelando, barra de progreso por bloques y READY. al final.
-- Todo dibujado por código, sin shaders ni assets. Dura ~1,9 s, se puede
-- saltar con A/Start pasado un instante, y la música del menú arranca al
-- terminar (así la generación del tema no congela la animación).
local LOAD_SECS, LOAD_SKIP_AFTER = 1.9, 0.35
local loadingT = nil
local function startLoading() loadingT = 0 end
local function finishLoading(skipped)
  loadingT = nil
  playTheme("menu")
  print("[barajas] carga " .. (skipped and "saltada" or "completa") .. ", menú principal")
end

local function drawLoading()
  local t = loadingT or 0
  local p = math.min(1, t / LOAD_SECS)
  -- franjas de cinta en los laterales, corriendo hacia abajo
  local phase = math.floor(t / 0.4) % 2
  local stripeCols = phase == 0 and { { 0.85, 0.15, 0.15 }, { 0.20, 0.80, 0.85 } }
                                or { { 0.95, 0.80, 0.15 }, { 0.15, 0.30, 0.85 } }
  local bandH, off = 16, math.floor(t * 140) % 32
  for side = 0, 1 do
    local x = side == 0 and 0 or W - 30
    for y = -32, H, bandH do
      local c = stripeCols[math.floor((y + off) / bandH) % 2 + 1]
      setColor(c[1], c[2], c[3])
      love.graphics.rectangle("fill", x, y + off, 30, bandH)
    end
  end
  -- pantalla del microordenador
  setColor(0.04, 0.04, 0.20); love.graphics.rectangle("fill", 30, 0, W - 60, H)
  setColor(0.45, 0.55, 1.0); love.graphics.setLineWidth(3)
  love.graphics.rectangle("line", 42, 14, W - 84, H - 28)
  love.graphics.setLineWidth(1)
  setColor(0.45, 1.0, 0.55)
  text('LOAD "BARAJAS",8,1', 58, 30, B.fonts.mid)
  text("64K", W - 98, 30, B.fonts.mid)
  setColor(1, 0.85, 0.20); text("BARAJAS", 0, 56, B.fonts.title, "center", W)
  setColor(1, 1, 1); text("Diez juegos de baraja española", 0, 122, B.fonts.mid, "center", W)
  -- los cuatro ases se revelan según avanza la carga
  local revealAt = { 0.15, 0.38, 0.61, 0.84 }
  for suit = 1, 4 do
    local x = 145 + (suit - 1) * 92
    if p >= revealAt[suit] then B.drawCard(x, 158, 74, 96, { suit = suit, rank = 1 }, true)
    else B.drawCard(x, 158, 74, 96, nil, false) end
  end
  -- barra de progreso por bloques, como los de cinta
  local bx, bw, blocks = 110, 420, 24
  local filled = math.floor(p * blocks + 0.0001)
  setColor(1, 1, 1); love.graphics.rectangle("line", bx - 3, 283, bw + 6, 32)
  local blockCols = { { 0.85, 0.62, 0.05 }, { 0.80, 0.20, 0.25 }, { 0.25, 0.45, 0.90 }, { 0.15, 0.65, 0.30 } }
  for i = 1, blocks do
    if i <= filled then
      local c = blockCols[(i - 1) % 4 + 1]
      setColor(c[1], c[2], c[3])
      love.graphics.rectangle("fill", bx + (i - 1) * bw / blocks + 1, 286, bw / blocks - 2, 26)
    end
  end
  local status
  if p < 0.12 then status = 'SEARCHING FOR "BARAJAS"'
  elseif p < 0.92 then status = "LOADING" .. string.rep(".", math.floor(t * 3) % 4)
  else status = "READY." end
  setColor(0.45, 1.0, 0.55)
  text(status .. "   " .. math.floor(p * 100) .. "%", 0, 328, B.fonts.big, "center", W)
  -- líneas de terminal que van apareciendo
  local lines = { "READY." }
  if p > 0.08 then lines[#lines + 1] = 'LOAD "BARAJAS"' end
  if p > 0.30 then lines[#lines + 1] = "FOUND BARAJAS" end
  if p > 0.92 then lines[#lines + 1] = "READY." end
  for i, s in ipairs(lines) do text(s, 58, 362 + (i - 1) * 20, B.fonts.small) end
  if math.floor(t * 2) % 2 == 0 then -- cursor parpadeante
    love.graphics.rectangle("fill", 58, 362 + #lines * 20, 10, 14)
  end
  if t >= LOAD_SKIP_AFTER then
    setColor(1, 1, 1, 0.65 + 0.35 * math.sin(t * 5))
    text("A / START · SALTAR", 0, 442, B.fonts.small, "center", W)
  end
  -- scanlines suaves de CRT, sin shaders
  setColor(0, 0, 0, 0.10)
  for y = 0, H - 1, 4 do love.graphics.rectangle("fill", 30, y, W - 60, 1) end
end

function love.load()
  math.randomseed(os.time())
  B.fonts.small = love.graphics.newFont(14)
  B.fonts.mid = love.graphics.newFont(18)
  B.fonts.big = love.graphics.newFont(26)
  B.fonts.title = love.graphics.newFont(56)
  for _, j in ipairs(love.joystick.getJoysticks()) do
    print("[barajas] joystick:", j:getName(), "buttons=" .. j:getButtonCount(),
          "axes=" .. j:getAxisCount(), "hats=" .. j:getHatCount())
  end
  loadOpts()
  startLoading() -- la música del menú arranca al terminar la carga
  print("[barajas] Barajas v3, 640x480, baraja=" .. B.DECKS[deckIdx].id
        .. " vol=" .. music.vol .. " muted=" .. tostring(music.muted))
end

function love.update(dt)
  frameNo = frameNo + 1
  local pr = B.poll()
  if B.held.select and B.held.start then love.event.quit(); return end
  musicKeys(pr)
  if loadingT then
    loadingT = loadingT + math.min(dt, 0.05)
    if (B.held.a or B.held.start) and loadingT >= LOAD_SKIP_AFTER then finishLoading(true)
    elseif loadingT >= LOAD_SECS then finishLoading(false) end
    return -- el toque que salta se consume aquí, no entra en el menú
  end
  if not current then
    if pr.left or pr.right then menuSel = menuSel + (menuSel % 2 == 1 and 1 or -1); B.sfx("select")
    elseif pr.up then menuSel = (menuSel - 3) % 10 + 1; B.sfx("select")
    elseif pr.down then menuSel = (menuSel + 1) % 10 + 1; B.sfx("select")
    elseif pr.x then
      deckIdx = deckIdx % #B.DECKS + 1; saveOpts(); B.sfx("play")
    elseif pr.a or pr.start then enterGame(GAMES[menuSel].id) end
    return
  end
  -- B en el título de un juego vuelve al menú principal
  local _, screen = current.getState()
  if pr.b and screen == "title" then backToMenu(); return end
  current.update(dt)
end

function love.draw()
  if loadingT then drawLoading(); return end
  if not current then drawMenu(); return end
  current.draw()
  local _, screen = current.getState()
  if screen == "title" and currentId ~= "siete" then
    setColor(0, 0, 0, 0.55); love.graphics.rectangle("fill", 0, 452, W, 28)
    setColor(1, 1, 1)
    text("B menú principal · " .. B.musicLabel(), 0, 457, B.fonts.small, "center", W)
  end
end

-- Para el harness de pruebas en Oracle (no se usa en consola).
_G.BARAJAS_API = {
  enter = enterGame, back = backToMenu,
  current = function() return currentId, current end,
  menuSel = function() return menuSel end,
  setDeck = B.setDeck, deckIndex = B.deckIndex,
  music = function() return music end,
  loading = function() return loadingT and (loadingT / LOAD_SECS) or nil end,
  showLoading = startLoading,
}

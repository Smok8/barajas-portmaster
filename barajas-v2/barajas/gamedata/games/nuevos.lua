-- nuevos.lua
-- Brisca, Escoba y Cinquillo para Barajas v2 (LÖVE 11.5, 640x480).
-- Juegos propios de Smok, sin assets ni shaders: todo se dibuja con el
-- núcleo a través de la tabla global BARAJAS.
--
-- Contrato con el núcleo:
--   BARAJAS.W/H, BARAJAS.fonts{small,mid,big,title}
--   BARAJAS.poll() -> pulsaciones por flanco; BARAJAS.held -> mantenidos
--   BARAJAS.drawCard(x,y,w,h,card,faceUp,marked,cursor)
--   BARAJAS.text(s,x,y,font,align,w), BARAJAS.setColor(r,g,b,a)
--   BARAJAS.sfx(nombre), BARAJAS.deckName()
-- La música, el volumen (L1/R1), el silencio (Select) y la salida
-- (Select+Start) los gestiona el núcleo: aquí no se usan L1/R1/Select/Start.
-- En la pantalla título, B lo intercepta el núcleo para volver al menú
-- principal, así que en título B no hace nada en este módulo.
--
-- Cada juego devuelve load(), update(dt), draw(), getState() y autoStep().
-- getState() devuelve (estado, pantalla) con pantalla en
-- "title"|"game"|"help"|"gameover", pensado para el harness de pruebas.
-- autoStep() juega automáticamente el turno humano (o acelera el de la IA)
-- para que el harness pueda recorrer partidas enteras sin mando.

local SUITS = { "Oros", "Copas", "Espadas", "Bastos" }
local RANKS = { 1, 2, 3, 4, 5, 6, 7, 10, 11, 12 }
local RANK_INDEX = {}
for i, r in ipairs(RANKS) do RANK_INDEX[r] = i end

local function rankName(rank)
  if rank == 1 then return "As" end
  if rank == 10 then return "Sota" end
  if rank == 11 then return "Caballo" end
  if rank == 12 then return "Rey" end
  return tostring(rank)
end

local function cardName(card)
  if not card then return "-" end
  return rankName(card.rank) .. " de " .. SUITS[card.suit]:lower()
end

local function rand(n)
  if love and love.math and love.math.random then
    return love.math.random(n)
  end
  return math.random(n)
end

local function newDeck()
  local deck = {}
  for suit = 1, 4 do
    for _, rank in ipairs(RANKS) do
      deck[#deck + 1] = { suit = suit, rank = rank }
    end
  end
  for i = #deck, 2, -1 do
    local j = rand(i)
    deck[i], deck[j] = deck[j], deck[i]
  end
  return deck
end

local function sortHand(hand)
  table.sort(hand, function(a, b)
    if a.suit ~= b.suit then return a.suit < b.suit end
    return RANK_INDEX[a.rank] < RANK_INDEX[b.rank]
  end)
end

local function cardNames(cards)
  local out = {}
  for i, c in ipairs(cards or {}) do out[i] = cardName(c) end
  return out
end

-- ---------------------------------------------------------------------------
-- Dibujo común
-- ---------------------------------------------------------------------------

local function fonts() return BARAJAS.fonts end

local function text(s, x, y, font, align, w)
  BARAJAS.setColor(1, 1, 1, 1)
  BARAJAS.text(s, x, y, font or fonts().small, align or "left", w)
end

local function rect(x, y, w, h, r, g, b, a, mode)
  BARAJAS.setColor(r, g, b, a or 1)
  love.graphics.rectangle(mode or "fill", x, y, w, h, 6, 6)
end

local function background()
  rect(0, 0, BARAJAS.W, BARAJAS.H, 0.08, 0.28, 0.16, 1)
  rect(0, 0, BARAJAS.W, 40, 0.05, 0.18, 0.10, 1)
end

local function panel(x, y, w, h)
  rect(x, y, w, h, 0.04, 0.12, 0.07, 0.92)
  BARAJAS.setColor(0.85, 0.75, 0.45, 1)
  love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", x, y, w, h, 8, 8)
  love.graphics.setLineWidth(1)
end

local function cursorMarker(x, y, w)
  BARAJAS.setColor(1, 0.85, 0.25, 1)
  local cx = x + w / 2
  love.graphics.polygon("fill", cx - 9, y, cx + 9, y, cx, y + 11)
end

local MODES = {
  { id = "guided", label = "Aprende jugando (guiado)",
    desc = "Consejos y carta sugerida." },
  { id = "classic", label = "Clásico",
    desc = "Sin consejos. X pide pista." },
}

local function drawTitle(m, title, subtitle, lines)
  background()
  text(title, 0, 52, fonts().title, "center", BARAJAS.W)
  text(subtitle, 0, 112, fonts().mid, "center", BARAJAS.W)
  local y = 148
  for _, line in ipairs(lines) do
    text(line, 0, y, fonts().small, "center", BARAJAS.W)
    y = y + 20
  end
  panel(150, 212, 340, 118)
  for i, mode in ipairs(MODES) do
    local my = 228 + (i - 1) * 52
    if m.modeIndex == i then
      rect(164, my - 4, 312, 44, 0.16, 0.42, 0.24, 1)
      text(">", 176, my + 2, fonts().mid, "left", 24)
    end
    text(mode.label, 204, my, fonts().mid, "left", 272)
    text(mode.desc, 204, my + 24, fonts().small, "left", 272)
  end
  text("Baraja: " .. tostring(BARAJAS.deckName()), 0, 344, fonts().small, "center", BARAJAS.W)
  text("Cruceta arriba/abajo: elegir modo    A: jugar    Y: ayuda", 0, 396, fonts().mid, "center", BARAJAS.W)
  text("B: volver al menú principal", 0, 428, fonts().small, "center", BARAJAS.W)
end

local HELP_VISIBLE = 17

local function drawHelp(m, title, lines)
  background()
  text(title, 0, 8, fonts().big, "center", BARAJAS.W)
  panel(36, 52, 568, 372)
  local maxScroll = math.max(0, #lines - HELP_VISIBLE)
  if m.helpScroll > maxScroll then m.helpScroll = maxScroll end
  local y = 64
  for i = m.helpScroll + 1, math.min(#lines, m.helpScroll + HELP_VISIBLE) do
    local line = lines[i]
    if line:sub(1, 2) == "# " then
      text(line:sub(3), 56, y, fonts().mid, "left", 528)
    else
      text(line, 56, y, fonts().small, "left", 528)
    end
    y = y + 21
  end
  if maxScroll > 0 then
    text("Cruceta arriba/abajo: leer más  (" ..
      tostring(m.helpScroll + 1) .. "/" .. tostring(maxScroll + 1) .. ")",
      0, 430, fonts().small, "center", BARAJAS.W)
  end
  text("B: volver", 0, 452, fonts().mid, "center", BARAJAS.W)
end

local function drawGameOver(title, lines)
  background()
  text(title, 0, 66, fonts().title, "center", BARAJAS.W)
  panel(120, 150, 400, 210)
  local y = 172
  for _, line in ipairs(lines) do
    text(line, 0, y, fonts().mid, "center", BARAJAS.W)
    y = y + 30
  end
  text("A: volver al título      X: otra partida", 0, 404, fonts().mid, "center", BARAJAS.W)
end

-- ---------------------------------------------------------------------------
-- Entrada común. poll() se llama una sola vez por update en cada juego.
-- ---------------------------------------------------------------------------

local function baseModule()
  return {
    screen = "title",
    modeIndex = 1,
    mode = "guided",
    showHint = true,
    helpScroll = 0,
    helpReturn = "title",
    message = "",
    phase = "title",
    cursor = 1,
    timer = 0,
  }
end

-- Devuelve "start" si se pulsa A en el título; gestiona modo y ayuda.
-- B en título no hace nada aquí: lo intercepta el núcleo.
local function titleInput(m, p)
  if p.up or p.down then
    m.modeIndex = (m.modeIndex == 1) and 2 or 1
    BARAJAS.sfx("select")
  elseif p.y then
    m.helpReturn = "title"
    m.helpScroll = 0
    m.screen = "help"
    BARAJAS.sfx("select")
  elseif p.a then
    m.mode = MODES[m.modeIndex].id
    m.showHint = (m.mode == "guided")
    return "start"
  end
  return nil
end

local function helpInput(m, p, lineCount)
  local maxScroll = math.max(0, lineCount - HELP_VISIBLE)
  if p.down and m.helpScroll < maxScroll then
    m.helpScroll = m.helpScroll + 1
  elseif p.up and m.helpScroll > 0 then
    m.helpScroll = m.helpScroll - 1
  elseif p.b then
    m.screen = m.helpReturn
    BARAJAS.sfx("select")
  end
end

local function openHelp(m)
  m.helpReturn = "game"
  m.helpScroll = 0
  m.screen = "help"
  BARAJAS.sfx("select")
end

-- Devuelve "title", "rematch" o nil en la pantalla de fin de partida.
local function gameOverInput(m, p)
  if p.a then
    m.screen = "title"
    m.phase = "title"
    BARAJAS.sfx("select")
    return "title"
  elseif p.x then
    m.mode = MODES[m.modeIndex].id
    m.showHint = (m.mode == "guided")
    return "rematch"
  end
  return nil
end

local function moveCursor(m, p, count)
  if count <= 0 then m.cursor = 1 return end
  if p.left then
    m.cursor = m.cursor - 1
    if m.cursor < 1 then m.cursor = count end
    BARAJAS.sfx("select")
  elseif p.right then
    m.cursor = m.cursor + 1
    if m.cursor > count then m.cursor = 1 end
    BARAJAS.sfx("select")
  end
  if m.cursor > count then m.cursor = count end
  if m.cursor < 1 then m.cursor = 1 end
end

-- ===========================================================================
-- BRISCA
-- ===========================================================================

local BRISCA_POINTS = { [1] = 11, [3] = 10, [12] = 4, [11] = 3, [10] = 2 }
local BRISCA_STRENGTH = {
  [1] = 10, [3] = 9, [12] = 8, [11] = 7, [10] = 6,
  [7] = 5, [6] = 4, [5] = 3, [4] = 2, [2] = 1,
}

local function briscaPoints(card) return BRISCA_POINTS[card.rank] or 0 end

local function briscaBeats(card, led, trumpSuit)
  if card.suit == led.suit then
    return BRISCA_STRENGTH[card.rank] > BRISCA_STRENGTH[led.rank]
  end
  return card.suit == trumpSuit
end

-- Coste de desprenderse de una carta: puntos, fuerza y ser triunfo penalizan.
local function briscaCost(card, trumpSuit)
  local cost = briscaPoints(card) * 4 + BRISCA_STRENGTH[card.rank]
  if card.suit == trumpSuit then cost = cost + 25 end
  return cost
end

-- Elección razonable compartida por la IA y por el consejo del modo guiado.
-- led == nil cuando toca salir. Devuelve índice en la mano y un motivo.
local function briscaChoose(hand, led, trumpSuit)
  if #hand == 0 then return nil, "" end
  if not led then
    local best, bestCost = 1, math.huge
    for i, card in ipairs(hand) do
      local cost = briscaCost(card, trumpSuit)
      if cost < bestCost then best, bestCost = i, cost end
    end
    local card = hand[best]
    if card.suit == trumpSuit then
      return best, "no queda otra que salir de triunfo, y sale el más flojo"
    elseif briscaPoints(card) > 0 then
      return best, "sale la carta con menos puntos que tienes"
    end
    return best, "salir flojo y sin puntos guarda los triunfos y las figuras"
  end

  local trickPoints = briscaPoints(led)
  local winIdx, winCost = nil, math.huge
  local dumpIdx, dumpCost = nil, math.huge
  for i, card in ipairs(hand) do
    local cost = briscaCost(card, trumpSuit)
    if briscaBeats(card, led, trumpSuit) then
      -- Para ganar, prefiere no gastar triunfo si puede con el palo de salida.
      local winScore = briscaPoints(card) * 3 + BRISCA_STRENGTH[card.rank]
      if card.suit == trumpSuit and led.suit ~= trumpSuit then
        winScore = winScore + 14
      end
      if winScore < winCost then winIdx, winCost = i, winScore end
    end
    if cost < dumpCost then dumpIdx, dumpCost = i, cost end
  end

  if winIdx then
    local card = hand[winIdx]
    local worth = false
    if trickPoints >= 2 and briscaPoints(card) <= trickPoints + 3 then
      worth = true
    elseif trickPoints >= 4 and briscaPoints(card) == 0 then
      worth = true -- triunfo flojo que se lleva una baza con puntos
    elseif trickPoints == 0 and briscaPoints(card) == 0
        and card.suit == led.suit and BRISCA_STRENGTH[card.rank] <= 6 then
      worth = true -- baza gratis y te quedas la salida
    end
    -- Si todas las cartas ganan la baza, gana con la más barata.
    if not worth and dumpIdx == winIdx then worth = true end
    if worth then
      if card.suit == trumpSuit and led.suit ~= trumpSuit then
        return winIdx, "falla con un triunfo flojo y se lleva los puntos de la baza"
      end
      return winIdx, "gana la baza gastando lo justo"
    end
  end
  local card = hand[dumpIdx]
  if briscaPoints(card) > 0 or card.suit == trumpSuit then
    return dumpIdx, "la baza no compensa: suelta lo menos valioso que tiene"
  end
  return dumpIdx, "la baza vale poco: no regala puntos ni triunfos"
end

local BRISCA_HELP = {
  "# Cómo se juega",
  "Tú contra la IA, con 3 cartas cada uno. La carta descubierta",
  "bajo el mazo marca el palo de triunfo y se roba la última.",
  "Sale quien ganó la baza anterior (empiezas tú). No hay que",
  "servir al palo: puedes echar la carta que quieras.",
  "Gana la baza la carta más fuerte del palo de salida, salvo",
  "que alguien falle con un triunfo, que gana a todo lo demás.",
  "Tras cada baza roba primero quien la ganó. En las últimas",
  "bazas ya no queda mazo y no se roba.",
  "# Valores y fuerza",
  "Puntos: As 11, Tres 10, Rey 4, Caballo 3, Sota 2, resto 0.",
  "Fuerza: As > Tres > Rey > Caballo > Sota > 7 > 6 > 5 > 4 > 2.",
  "Hay 120 puntos en la baraja: gana quien pase de 60.",
  "Si quedáis 60 a 60, la partida queda en empate.",
  "# Controles",
  "Cruceta izquierda/derecha: elegir carta.  A: jugarla.",
  "X: mostrar u ocultar el consejo.  Y: esta ayuda (B vuelve).",
  "En el modo guiado la carta sugerida va marcada.",
}

local function newBrisca()
  local m = baseModule()
  m.deck, m.playerHand, m.aiHand = {}, {}, {}
  m.table = {}
  m.trump, m.trumpSuit = nil, nil
  m.leader, m.turn = "player", "player"
  m.scores = { player = 0, ai = 0 }
  m.tricks = { player = 0, ai = 0 }
  m.wins = { player = 0, ai = 0, draws = 0 }
  m.winner = nil

  local function startGame()
    m.deck = newDeck()
    m.trump = m.deck[1] -- bajo el mazo: será la última en robarse
    m.trumpSuit = m.trump.suit
    m.playerHand, m.aiHand, m.table = {}, {}, {}
    for _ = 1, 3 do
      m.playerHand[#m.playerHand + 1] = table.remove(m.deck)
      m.aiHand[#m.aiHand + 1] = table.remove(m.deck)
    end
    m.scores = { player = 0, ai = 0 }
    m.tricks = { player = 0, ai = 0 }
    m.leader, m.turn = "player", "player"
    m.cursor = 1
    m.winner = nil
    m.phase = "player"
    m.screen = "game"
    m.message = "Triunfo: " .. SUITS[m.trumpSuit] .. ". Sales tú, elige carta."
    BARAJAS.sfx("deal")
  end

  local function finishGame()
    if m.scores.player > 60 then
      m.winner = "player"
      m.wins.player = m.wins.player + 1
      BARAJAS.sfx("win")
    elseif m.scores.ai > 60 then
      m.winner = "ai"
      m.wins.ai = m.wins.ai + 1
      BARAJAS.sfx("lose")
    else
      m.winner = "draw"
      m.wins.draws = m.wins.draws + 1
    end
    m.phase = "over"
    m.screen = "gameover"
  end

  local function resolveTrick()
    local ledWho = m.leader
    local led = m.table[ledWho]
    local otherWho = (ledWho == "player") and "ai" or "player"
    local other = m.table[otherWho]
    local winner = ledWho
    if briscaBeats(other, led, m.trumpSuit) then winner = otherWho end
    local points = briscaPoints(led) + briscaPoints(other)
    m.scores[winner] = m.scores[winner] + points
    m.tricks[winner] = m.tricks[winner] + 1
    if winner == "player" then
      m.message = "Baza tuya: +" .. points .. " puntos."
      BARAJAS.sfx("win")
    else
      m.message = "Baza de la IA: +" .. points .. " puntos."
      BARAJAS.sfx("lose")
    end
    m.table = {}
    if #m.playerHand == 0 and #m.aiHand == 0 and #m.deck == 0 then
      finishGame()
      return
    end
    -- Roba primero quien ganó la baza.
    local loser = (winner == "player") and "ai" or "player"
    local hands = { player = m.playerHand, ai = m.aiHand }
    if #m.deck > 0 then hands[winner][#hands[winner] + 1] = table.remove(m.deck) end
    if #m.deck > 0 then hands[loser][#hands[loser] + 1] = table.remove(m.deck) end
    m.leader, m.turn = winner, winner
    m.cursor = 1
    if winner == "player" then
      m.phase = "player"
      m.message = m.message .. " Sales tú."
    else
      m.phase = "ai"
      m.timer = 0.8
      m.message = m.message .. " Sale la IA..."
    end
  end

  local function playPlayer(index)
    if m.phase ~= "player" or not m.playerHand[index] then return false end
    m.table.player = table.remove(m.playerHand, index)
    BARAJAS.sfx("play")
    if m.leader == "player" then
      m.phase, m.turn, m.timer = "ai", "ai", 0.8
      m.message = "Has salido de " .. cardName(m.table.player) .. ". La IA piensa..."
    else
      m.phase, m.timer = "trick", 1.1
      m.message = "Juegas " .. cardName(m.table.player) .. "."
    end
    return true
  end

  local function aiMove()
    local led = (m.leader == "player") and m.table.player or nil
    local index = briscaChoose(m.aiHand, led, m.trumpSuit)
    if not index then return end
    m.table.ai = table.remove(m.aiHand, index)
    BARAJAS.sfx("play")
    if m.leader == "ai" then
      m.phase, m.turn = "player", "player"
      m.cursor = 1
      m.message = "La IA sale de " .. cardName(m.table.ai) .. ". Tu turno."
    else
      m.phase, m.timer = "trick", 1.1
      m.message = "La IA responde con " .. cardName(m.table.ai) .. "."
    end
  end

  local function tick(dt)
    if m.screen ~= "game" then return end
    if m.phase == "ai" or m.phase == "trick" then
      m.timer = m.timer - dt
      if m.timer <= 0 then
        if m.phase == "ai" then aiMove() else resolveTrick() end
      end
    end
  end

  function m.load()
    m.screen, m.phase, m.modeIndex, m.helpScroll = "title", "title", 1, 0
  end

  function m.update(dt)
    local p = BARAJAS.poll()
    if m.screen == "title" then
      if titleInput(m, p) == "start" then startGame() end
    elseif m.screen == "help" then
      helpInput(m, p, #BRISCA_HELP)
    elseif m.screen == "gameover" then
      if gameOverInput(m, p) == "rematch" then startGame() end
    elseif m.screen == "game" then
      if p.y then
        openHelp(m)
      elseif p.x then
        m.showHint = not m.showHint
        BARAJAS.sfx("select")
      elseif m.phase == "player" then
        moveCursor(m, p, #m.playerHand)
        if p.a then playPlayer(m.cursor) end
      end
      tick(dt)
    end
  end

  function m.draw()
    if m.screen == "title" then
      drawTitle(m, "Brisca", "Tú contra la IA: a pasar de 60 puntos", {
        "Triunfo descubierto, bazas con puntos y robo tras cada baza.",
        "Partidas ganadas: tú " .. m.wins.player .. " - IA " .. m.wins.ai ..
          " (empates " .. m.wins.draws .. ")",
      })
      return
    elseif m.screen == "help" then
      drawHelp(m, "Brisca: ayuda", BRISCA_HELP)
      return
    elseif m.screen == "gameover" then
      local title = "Empate a 60"
      if m.winner == "player" then title = "¡Has ganado!" end
      if m.winner == "ai" then title = "Gana la IA" end
      drawGameOver(title, {
        "Puntos: tú " .. m.scores.player .. " - IA " .. m.scores.ai,
        "Bazas: tú " .. m.tricks.player .. " - IA " .. m.tricks.ai,
        "Partidas: tú " .. m.wins.player .. " - IA " .. m.wins.ai ..
          " (empates " .. m.wins.draws .. ")",
      })
      return
    end

    background()
    text("Brisca", 16, 8, fonts().mid, "left", 140)
    text("Tú " .. m.scores.player .. " pts (" .. m.tricks.player .. " bazas)   IA " ..
      m.scores.ai .. " pts (" .. m.tricks.ai .. " bazas)",
      170, 8, fonts().mid, "right", 454)

    -- Mano de la IA, boca abajo.
    local aiW, aiH, aiGap = 54, 76, 62
    local aiX = (BARAJAS.W - (#m.aiHand * aiGap - (aiGap - aiW))) / 2
    for i, card in ipairs(m.aiHand) do
      BARAJAS.drawCard(aiX + (i - 1) * aiGap, 48, aiW, aiH, card, false, false, false)
    end
    text("IA", 0, 126, fonts().small, "center", BARAJAS.W)

    -- Triunfo y mazo.
    text("Triunfo", 24, 142, fonts().small, "center", 76)
    if #m.deck > 0 then
      BARAJAS.drawCard(28, 162, 68, 96, m.trump, true, false, false)
      BARAJAS.drawCard(108, 162, 68, 96, m.deck[#m.deck], false, false, false)
      text("Quedan " .. #m.deck, 96, 262, fonts().small, "center", 92)
    else
      text(SUITS[m.trumpSuit or 1], 24, 190, fonts().mid, "center", 76)
      text("Sin mazo", 96, 190, fonts().small, "center", 92)
    end

    -- Baza en curso.
    if m.table.ai then
      BARAJAS.drawCard(268, 150, 80, 112, m.table.ai, true, false, false)
      text("IA", 268, 264, fonts().small, "center", 80)
    end
    if m.table.player then
      BARAJAS.drawCard(376, 150, 80, 112, m.table.player, true, false, false)
      text("Tú", 376, 264, fonts().small, "center", 80)
    end
    if not m.table.ai and not m.table.player then
      text("Mesa vacía: sale " .. (m.leader == "player" and "tú" or "la IA"),
        240, 196, fonts().small, "center", 300)
    end

    text(m.message, 20, 288, fonts().mid, "center", 600)

    local hintIdx, hintReason = nil, ""
    if m.showHint and m.phase == "player" then
      local led = (m.leader == "ai") and m.table.ai or nil
      hintIdx, hintReason = briscaChoose(m.playerHand, led, m.trumpSuit)
      if hintIdx then
        text("Consejo: " .. cardName(m.playerHand[hintIdx]) .. ", porque " .. hintReason .. ".",
          20, 314, fonts().small, "center", 600)
      end
    end

    local w, h, gap = 84, 112, 98
    local x0 = (BARAJAS.W - (#m.playerHand * gap - (gap - w))) / 2
    for i, card in ipairs(m.playerHand) do
      local x = x0 + (i - 1) * gap
      if m.phase == "player" and i == m.cursor then cursorMarker(x, 332, w) end
      BARAJAS.drawCard(x, 346, w, h, card, true,
        hintIdx == i, m.phase == "player" and i == m.cursor)
    end
    text("Cruceta: elegir   A: jugar   X: consejo   Y: ayuda",
      0, 462, fonts().small, "center", BARAJAS.W)
  end

  function m.getState()
    return {
      game = "brisca", mode = m.mode, phase = m.phase, turn = m.turn,
      leader = m.leader, cursor = m.cursor, message = m.message,
      trumpSuit = m.trumpSuit, trump = cardName(m.trump),
      deckCount = #m.deck,
      playerHand = cardNames(m.playerHand), aiHand = cardNames(m.aiHand),
      table = { player = cardName(m.table.player), ai = cardName(m.table.ai) },
      scores = { player = m.scores.player, ai = m.scores.ai },
      tricks = { player = m.tricks.player, ai = m.tricks.ai },
      wins = { player = m.wins.player, ai = m.wins.ai, draws = m.wins.draws },
      winner = m.winner,
    }, m.screen
  end

  function m.autoStep()
    if m.screen == "title" then
      m.mode = MODES[m.modeIndex].id
      m.showHint = (m.mode == "guided")
      startGame()
      return "start"
    elseif m.screen == "help" then
      m.screen = m.helpReturn
      return "back"
    elseif m.screen == "gameover" then
      m.screen, m.phase = "title", "title"
      return "title"
    elseif m.phase == "player" then
      local led = (m.leader == "ai") and m.table.ai or nil
      local index = briscaChoose(m.playerHand, led, m.trumpSuit)
      if index and playPlayer(index) then return "play" end
    elseif m.phase == "ai" or m.phase == "trick" then
      m.timer = 0
      tick(0.01)
      return "advance"
    end
    return nil
  end

  return m
end

-- ===========================================================================
-- ESCOBA
-- ===========================================================================

-- Para sumar 15 las figuras valen: Sota 8, Caballo 9, Rey 10.
local function escobaValue(card)
  if card.rank == 10 then return 8 end
  if card.rank == 11 then return 9 end
  if card.rank == 12 then return 10 end
  return card.rank
end

-- Todas las combinaciones de la mesa que con la carta jugada suman 15.
-- La poda por suma evita explorar subconjuntos imposibles.
local function escobaOptions(tableCards, played)
  local target = 15 - escobaValue(played)
  local results, current = {}, {}
  local function search(start, sum)
    if sum == target then
      local copy = {}
      for i, idx in ipairs(current) do copy[i] = idx end
      results[#results + 1] = copy
      return
    end
    if sum > target then return end
    for i = start, #tableCards do
      current[#current + 1] = i
      search(i + 1, sum + escobaValue(tableCards[i]))
      current[#current] = nil
    end
  end
  if target > 0 then search(1, 0) end
  return results
end

local function escobaOptionScore(tableCards, played, option)
  local score = #option * 4
  if #option == #tableCards then score = score + 100 end -- escoba
  local cards = { played }
  for _, idx in ipairs(option) do cards[#cards + 1] = tableCards[idx] end
  for _, card in ipairs(cards) do
    if card.suit == 1 then score = score + 6 end
    if card.rank == 7 then score = score + 8 end
    if card.suit == 1 and card.rank == 7 then score = score + 30 end
  end
  return score
end

-- Mejor jugada de una mano: captura más valiosa o descarte menos dañino.
-- Devuelve índice en la mano y combinación elegida (nil si descarta).
local function escobaChoose(hand, tableCards)
  local bestIdx, bestOption, bestScore = nil, nil, -math.huge
  for i, card in ipairs(hand) do
    local options = escobaOptions(tableCards, card)
    for _, option in ipairs(options) do
      local score = escobaOptionScore(tableCards, card, option)
      if score > bestScore then bestIdx, bestOption, bestScore = i, option, score end
    end
  end
  if bestIdx then return bestIdx, bestOption end
  local dumpIdx, dumpPenalty = 1, math.huge
  for i, card in ipairs(hand) do
    local penalty = escobaValue(card) * 2
    if card.suit == 1 then penalty = penalty + 16 end
    if card.rank == 7 then penalty = penalty + 18 end
    if penalty < dumpPenalty then dumpIdx, dumpPenalty = i, penalty end
  end
  return dumpIdx, nil
end

local ESCOBA_HELP = {
  "# Cómo se juega",
  "Tú contra la IA. Partida a 11 puntos, sumando manos.",
  "En cada mano hay 4 cartas en la mesa y repartos de 3",
  "cartas para cada uno hasta agotar el mazo de 40.",
  "En tu turno juegas una carta: si con cartas de la mesa",
  "suma 15, las capturas todas; si no, tu carta queda en mesa.",
  "Ojo con las figuras: para sumar 15 la Sota vale 8,",
  "el Caballo 9 y el Rey 10. El resto vale su número.",
  "Si al capturar dejas la mesa vacía, haces escoba (+1),",
  "salvo en la última jugada de la mano, que no cuenta.",
  "Al acabar la mano, las cartas que queden en la mesa son",
  "para quien capturó por última vez.",
  "# Puntos de cada mano",
  "1 por cada escoba, 1 por tener más cartas, 1 por más oros,",
  "1 por el siete de oros y 1 por tener más sietes.",
  "En caso de empate en una categoría, nadie se lleva el punto.",
  "Simplificación: no hay escoba inicial con las 4 de la mesa.",
  "# Controles",
  "Cruceta: elegir carta.  A: marcarla para jugar.",
  "Si puede capturar, cruceta elige la combinación y A confirma;",
  "B cancela la selección. Sin captura, A otra vez la deja en mesa.",
  "X: consejo.  Y: esta ayuda (B vuelve).",
}

local function newEscoba()
  local m = baseModule()
  m.deck, m.tableCards, m.playerHand, m.aiHand = {}, {}, {}, {}
  m.match = { player = 0, ai = 0 }
  m.handNumber, m.starter, m.turn = 1, "player", "player"
  m.captured = {}
  m.lastCapturer = nil
  m.selected, m.options, m.optionIndex = nil, nil, 1
  m.handSummary, m.winner = {}, nil
  m.wins = { player = 0, ai = 0 }

  local function emptyCaptured()
    return { count = 0, oros = 0, sevens = 0, sevenOros = false, escobas = 0 }
  end
  m.captured = { player = emptyCaptured(), ai = emptyCaptured() }

  local function addCaptured(who, cards)
    local cap = m.captured[who]
    for _, card in ipairs(cards) do
      cap.count = cap.count + 1
      if card.suit == 1 then cap.oros = cap.oros + 1 end
      if card.rank == 7 then cap.sevens = cap.sevens + 1 end
      if card.suit == 1 and card.rank == 7 then cap.sevenOros = true end
    end
  end

  local function deal(n)
    for _ = 1, n do
      if #m.deck > 0 then m.playerHand[#m.playerHand + 1] = table.remove(m.deck) end
      if #m.deck > 0 then m.aiHand[#m.aiHand + 1] = table.remove(m.deck) end
    end
  end

  local function startHand()
    m.deck = newDeck()
    m.tableCards, m.playerHand, m.aiHand = {}, {}, {}
    for _ = 1, 4 do m.tableCards[#m.tableCards + 1] = table.remove(m.deck) end
    deal(3)
    m.captured = { player = emptyCaptured(), ai = emptyCaptured() }
    m.lastCapturer = nil
    m.selected, m.options, m.optionIndex = nil, nil, 1
    m.cursor = 1
    m.turn = m.starter
    m.screen = "game"
    if m.turn == "player" then
      m.phase = "select"
      m.message = "Mano " .. m.handNumber .. ": empiezas tú. Suma 15 para capturar."
    else
      m.phase, m.timer = "ai", 0.8
      m.message = "Mano " .. m.handNumber .. ": empieza la IA..."
    end
    BARAJAS.sfx("deal")
  end

  local function startGame()
    m.match = { player = 0, ai = 0 }
    m.handNumber, m.starter, m.winner = 1, "player", nil
    m.handSummary = {}
    startHand()
  end

  local function endHand()
    if #m.tableCards > 0 and m.lastCapturer then
      addCaptured(m.lastCapturer, m.tableCards)
      m.message = "Las cartas de la mesa van para " ..
        (m.lastCapturer == "player" and "ti" or "la IA") ..
        ", que capturó por última vez."
    else
      m.message = "Fin de la mano."
    end
    m.tableCards = {}
    local p, a = m.captured.player, m.captured.ai
    local pp, ap = p.escobas, a.escobas
    local lines = {
      "Escobas: tú " .. p.escobas .. " - IA " .. a.escobas,
      "Cartas: tú " .. p.count .. " - IA " .. a.count,
      "Oros: tú " .. p.oros .. " - IA " .. a.oros,
      "Sietes: tú " .. p.sevens .. " - IA " .. a.sevens,
      "Siete de oros: " .. (p.sevenOros and "tuyo" or (a.sevenOros and "de la IA" or "de nadie")),
    }
    if p.count > a.count then pp = pp + 1 elseif a.count > p.count then ap = ap + 1 end
    if p.oros > a.oros then pp = pp + 1 elseif a.oros > p.oros then ap = ap + 1 end
    if p.sevens > a.sevens then pp = pp + 1 elseif a.sevens > p.sevens then ap = ap + 1 end
    if p.sevenOros then pp = pp + 1 elseif a.sevenOros then ap = ap + 1 end
    m.match.player = m.match.player + pp
    m.match.ai = m.match.ai + ap
    lines[#lines + 1] = "Mano: tú +" .. pp .. " - IA +" .. ap
    lines[#lines + 1] = "Partida: tú " .. m.match.player .. " - IA " .. m.match.ai ..
      " (a 11)"
    m.handSummary = lines

    local leader = nil
    if m.match.player > m.match.ai then leader = "player" end
    if m.match.ai > m.match.player then leader = "ai" end
    if leader and m.match[leader] >= 11 then
      m.winner = leader
      m.wins[leader] = m.wins[leader] + 1
      m.phase = "over"
      m.screen = "gameover"
      BARAJAS.sfx(leader == "player" and "win" or "lose")
    else
      m.phase = "hand_over"
    end
  end

  local function afterMove(nextWho)
    m.selected, m.options = nil, nil
    if #m.playerHand == 0 and #m.aiHand == 0 then
      if #m.deck > 0 then
        deal(3)
        m.cursor = 1
        m.message = m.message .. " Nuevo reparto de 3 cartas."
        BARAJAS.sfx("deal")
      else
        endHand()
        return
      end
    end
    m.turn = nextWho
    if nextWho == "player" then
      m.phase = "select"
      if m.cursor > #m.playerHand then m.cursor = math.max(1, #m.playerHand) end
    else
      m.phase, m.timer = "ai", 0.8
    end
  end

  -- option: lista de índices de la mesa que se capturan, o nil para dejarla.
  local function applyMove(who, handIndex, option)
    local hand = (who == "player") and m.playerHand or m.aiHand
    local played = table.remove(hand, handIndex)
    if not played then return false end
    local whoText = (who == "player") and "Juegas" or "La IA juega"
    if option then
      local captured = { played }
      local sorted = {}
      for i, idx in ipairs(option) do sorted[i] = idx end
      table.sort(sorted, function(x, y) return x > y end)
      for _, idx in ipairs(sorted) do
        captured[#captured + 1] = table.remove(m.tableCards, idx)
      end
      addCaptured(who, captured)
      m.lastCapturer = who
      local isLastPlay = (#m.deck == 0 and #m.playerHand == 0 and #m.aiHand == 0)
      if #m.tableCards == 0 and not isLastPlay then
        m.captured[who].escobas = m.captured[who].escobas + 1
        m.message = whoText .. " " .. cardName(played) .. " y hace ¡escoba!"
        BARAJAS.sfx(who == "player" and "win" or "lose")
      else
        m.message = whoText .. " " .. cardName(played) ..
          " y captura " .. (#captured - 1) .. " de la mesa."
        BARAJAS.sfx("play")
      end
    else
      m.tableCards[#m.tableCards + 1] = played
      m.message = whoText .. " " .. cardName(played) .. " y queda en la mesa."
      BARAJAS.sfx("play")
    end
    afterMove(who == "player" and "ai" or "player")
    return true
  end

  local function aiMove()
    local index, option = escobaChoose(m.aiHand, m.tableCards)
    if index then applyMove("ai", index, option) end
  end

  local function nextHand()
    m.handNumber = m.handNumber + 1
    m.starter = (m.starter == "player") and "ai" or "player"
    startHand()
  end

  local function tick(dt)
    if m.screen ~= "game" then return end
    if m.phase == "ai" then
      m.timer = m.timer - dt
      if m.timer <= 0 then aiMove() end
    end
  end

  function m.load()
    m.screen, m.phase, m.modeIndex, m.helpScroll = "title", "title", 1, 0
  end

  function m.update(dt)
    local p = BARAJAS.poll()
    if m.screen == "title" then
      if titleInput(m, p) == "start" then startGame() end
    elseif m.screen == "help" then
      helpInput(m, p, #ESCOBA_HELP)
    elseif m.screen == "gameover" then
      if gameOverInput(m, p) == "rematch" then startGame() end
    elseif m.screen == "game" then
      if p.y then
        openHelp(m)
      elseif p.x then
        m.showHint = not m.showHint
        BARAJAS.sfx("select")
      elseif m.phase == "hand_over" then
        if p.a then nextHand() end
      elseif m.phase == "select" then
        moveCursor(m, p, #m.playerHand)
        if p.a and m.playerHand[m.cursor] then
          m.selected = m.cursor
          local played = m.playerHand[m.cursor]
          m.options = escobaOptions(m.tableCards, played)
          table.sort(m.options, function(x, y)
            return escobaOptionScore(m.tableCards, played, x) >
              escobaOptionScore(m.tableCards, played, y)
          end)
          m.optionIndex = 1
          BARAJAS.sfx("select")
          if #m.options > 0 then
            m.phase = "choose_capture"
          else
            m.phase = "confirm_discard"
          end
        end
      elseif m.phase == "choose_capture" then
        if p.left or p.up then
          m.optionIndex = m.optionIndex - 1
          if m.optionIndex < 1 then m.optionIndex = #m.options end
          BARAJAS.sfx("select")
        elseif p.right or p.down then
          m.optionIndex = m.optionIndex + 1
          if m.optionIndex > #m.options then m.optionIndex = 1 end
          BARAJAS.sfx("select")
        elseif p.b then
          m.phase, m.selected, m.options = "select", nil, nil
          BARAJAS.sfx("select")
        elseif p.a then
          applyMove("player", m.selected, m.options[m.optionIndex])
        end
      elseif m.phase == "confirm_discard" then
        if p.b then
          m.phase, m.selected, m.options = "select", nil, nil
          BARAJAS.sfx("select")
        elseif p.a then
          applyMove("player", m.selected, nil)
        end
      end
      tick(dt)
    end
  end

  function m.draw()
    if m.screen == "title" then
      drawTitle(m, "Escoba", "Partida a 11 puntos sumando manos", {
        "Suma 15 para capturar: Sota 8, Caballo 9, Rey 10.",
        "Partidas ganadas: tú " .. m.wins.player .. " - IA " .. m.wins.ai,
      })
      return
    elseif m.screen == "help" then
      drawHelp(m, "Escoba: ayuda", ESCOBA_HELP)
      return
    elseif m.screen == "gameover" then
      local lines = {}
      for i, line in ipairs(m.handSummary) do lines[i] = line end
      drawGameOver(m.winner == "player" and "¡Has ganado!" or "Gana la IA", lines)
      return
    end

    background()
    text("Escoba · mano " .. m.handNumber, 16, 8, fonts().mid, "left", 220)
    text("Partida: tú " .. m.match.player .. " - IA " .. m.match.ai .. " (a 11)",
      240, 8, fonts().mid, "right", 384)

    local aiW, aiH, aiGap = 46, 64, 54
    local aiX = (BARAJAS.W - (#m.aiHand * aiGap - (aiGap - aiW))) / 2
    for i, card in ipairs(m.aiHand) do
      BARAJAS.drawCard(aiX + (i - 1) * aiGap, 44, aiW, aiH, card, false, false, false)
    end
    local pc, ac = m.captured.player, m.captured.ai
    text("IA: " .. ac.count .. " cartas, " .. ac.oros .. " oros, " ..
      ac.sevens .. " sietes, " .. ac.escobas .. " escobas",
      0, 110, fonts().small, "center", BARAJAS.W)
    text("Mazo: " .. #m.deck, 540, 110, fonts().small, "right", 84)

    if m.phase == "hand_over" then
      panel(110, 138, 420, 238)
      text("Fin de la mano " .. m.handNumber, 0, 150, fonts().big, "center", BARAJAS.W)
      local y = 192
      for _, line in ipairs(m.handSummary) do
        text(line, 0, y, fonts().small, "center", BARAJAS.W)
        y = y + 22
      end
      text(m.message, 40, 384, fonts().small, "center", 560)
      text("A: siguiente mano", 0, 430, fonts().mid, "center", BARAJAS.W)
      return
    end

    -- Mesa en rejilla; la combinación en curso va marcada.
    local marked = {}
    if m.phase == "choose_capture" and m.options and m.options[m.optionIndex] then
      for _, idx in ipairs(m.options[m.optionIndex]) do marked[idx] = true end
    end
    if #m.tableCards == 0 then
      text("Mesa vacía", 0, 190, fonts().mid, "center", BARAJAS.W)
    else
      local cols = math.min(#m.tableCards, 8)
      local rows = math.ceil(#m.tableCards / 8)
      -- Si la mesa crece mucho, las cartas se encogen para que quepa.
      local w, h, gapX, gapY = 62, 86, 70, 94
      if rows == 3 then w, h, gapX, gapY = 50, 58, 58, 62 end
      if rows > 3 then w, h, gapX, gapY = 44, 44, 52, 48 end
      local x0 = (BARAJAS.W - (cols * gapX - (gapX - w))) / 2
      for i, card in ipairs(m.tableCards) do
        local col = (i - 1) % 8
        local row = math.floor((i - 1) / 8)
        BARAJAS.drawCard(x0 + col * gapX, 134 + row * gapY, w, h, card,
          true, marked[i] or false, false)
      end
    end

    local status = m.message
    if m.phase == "choose_capture" and m.selected then
      local played = m.playerHand[m.selected]
      local names = {}
      for _, idx in ipairs(m.options[m.optionIndex]) do
        names[#names + 1] = cardName(m.tableCards[idx])
      end
      status = cardName(played) .. " + " .. table.concat(names, " + ") ..
        " = 15  (captura " .. m.optionIndex .. " de " .. #m.options .. ")"
    elseif m.phase == "confirm_discard" and m.selected then
      status = cardName(m.playerHand[m.selected]) ..
        " no captura nada: A para dejarla en la mesa, B para cancelar."
    end
    text(status, 16, 320, fonts().small, "center", 608)

    local hintIdx, hintOption = nil, nil
    if m.showHint and m.phase == "select" then
      hintIdx, hintOption = escobaChoose(m.playerHand, m.tableCards)
      if hintIdx then
        local hint
        if hintOption then
          hint = "Consejo: captura con " .. cardName(m.playerHand[hintIdx]) .. "."
          if #hintOption == #m.tableCards then hint = hint .. " ¡Y es escoba!" end
        else
          hint = "Consejo: deja el " .. cardName(m.playerHand[hintIdx]) ..
            ", es lo que menos regala."
        end
        text(hint, 16, 340, fonts().small, "center", 608)
      end
    end

    local w, h, gap = 68, 92, 80
    local x0 = (BARAJAS.W - (#m.playerHand * gap - (gap - w))) / 2
    for i, card in ipairs(m.playerHand) do
      local x = x0 + (i - 1) * gap
      local isCursor = (m.phase == "select" and i == m.cursor)
        or (m.selected == i)
      if isCursor then cursorMarker(x, 354, w) end
      BARAJAS.drawCard(x, 366, w, h, card, true,
        hintIdx == i or m.selected == i, isCursor)
    end
    text("Tú: " .. pc.count .. " cartas, " .. pc.oros .. " oros, " ..
      pc.sevens .. " sietes, " .. pc.escobas .. " escobas",
      16, 464, fonts().small, "left", 330)
    local controls = "Cruceta: carta   A: jugar   X: consejo   Y: ayuda"
    if m.phase == "choose_capture" then
      controls = "Cruceta: combinación   A: capturar   B: cancelar"
    elseif m.phase == "confirm_discard" then
      controls = "A: dejar en mesa   B: cancelar"
    end
    text(controls, 330, 464, fonts().small, "right", 294)
  end

  function m.getState()
    local function capState(cap)
      return { count = cap.count, oros = cap.oros, sevens = cap.sevens,
        sevenOros = cap.sevenOros, escobas = cap.escobas }
    end
    return {
      game = "escoba", mode = m.mode, phase = m.phase, turn = m.turn,
      cursor = m.cursor, message = m.message, handNumber = m.handNumber,
      deckCount = #m.deck,
      table = cardNames(m.tableCards),
      playerHand = cardNames(m.playerHand), aiHand = cardNames(m.aiHand),
      selected = m.selected,
      optionCount = m.options and #m.options or 0,
      optionIndex = m.optionIndex,
      match = { player = m.match.player, ai = m.match.ai },
      captured = { player = capState(m.captured.player), ai = capState(m.captured.ai) },
      lastCapturer = m.lastCapturer, winner = m.winner,
      wins = { player = m.wins.player, ai = m.wins.ai },
    }, m.screen
  end

  function m.autoStep()
    if m.screen == "title" then
      m.mode = MODES[m.modeIndex].id
      m.showHint = (m.mode == "guided")
      startGame()
      return "start"
    elseif m.screen == "help" then
      m.screen = m.helpReturn
      return "back"
    elseif m.screen == "gameover" then
      m.screen, m.phase = "title", "title"
      return "title"
    elseif m.phase == "hand_over" then
      nextHand()
      return "next_hand"
    elseif m.phase == "select" then
      local index, option = escobaChoose(m.playerHand, m.tableCards)
      if index and applyMove("player", index, option) then return "play" end
    elseif m.phase == "choose_capture" then
      if applyMove("player", m.selected, m.options[m.optionIndex]) then
        return "capture"
      end
    elseif m.phase == "confirm_discard" then
      if applyMove("player", m.selected, nil) then return "discard" end
    elseif m.phase == "ai" then
      m.timer = 0
      tick(0.01)
      return "advance"
    end
    return nil
  end

  return m
end

-- ===========================================================================
-- CINQUILLO
-- ===========================================================================

local CINQUILLO_HELP = {
  "# Cómo se juega",
  "Tú contra 3 IA. Se reparte toda la baraja: 10 cartas cada uno.",
  "Empieza quien tenga el 5 de oros, colocándolo en la mesa.",
  "Después, en cada turno puedes poner un 5 de cualquier palo",
  "o seguir la secuencia de un palo por arriba o por abajo:",
  "del 5 salen el 4 y el 6, luego el 3 y el 7, y así hasta",
  "el As por abajo y el Rey por arriba (Sota, Caballo, Rey).",
  "Si no tienes ninguna carta que encaje, pasas turno: sale un",
  "aviso y pasas solo, o al momento si pulsas A o B.",
  "Gana quien se quede antes sin cartas. Las victorias se",
  "acumulan entre partidas en el marcador del título.",
  "# Controles",
  "Cruceta izquierda/derecha: elegir carta de tu mano.",
  "Las cartas que puedes poner van marcadas.  A: ponerla.",
  "X: consejo.  Y: esta ayuda (B vuelve).",
  "Tu mano va ordenada por palo y número.",
}

local function newCinquillo()
  local m = baseModule()
  m.players = {
    { name = "Tú", hand = {}, ai = false },
    { name = "IA 1", hand = {}, ai = true },
    { name = "IA 2", hand = {}, ai = true },
    { name = "IA 3", hand = {}, ai = true },
  }
  m.board = {}
  for suit = 1, 4 do m.board[suit] = { low = nil, high = nil, placed = {} } end
  m.current, m.firstMove, m.winner = 1, true, nil
  m.victories = { 0, 0, 0, 0 }

  local function isPlayable(card)
    if m.firstMove then
      return card.suit == 1 and card.rank == 5
    end
    local idx = RANK_INDEX[card.rank]
    if idx == 5 then return true end -- cualquier cinco abre su palo
    local row = m.board[card.suit]
    if not row.low then return false end
    return idx == row.low - 1 or idx == row.high + 1
  end

  local function playableIndices(playerIndex)
    local out = {}
    for i, card in ipairs(m.players[playerIndex].hand) do
      if isPlayable(card) then out[#out + 1] = i end
    end
    return out
  end

  -- La IA pone en cuanto puede; prefiere cerrar un extremo (As o Rey,
  -- que no abren jugada nueva) y cartas cuya siguiente también tiene.
  local function chooseFor(playerIndex)
    local hand = m.players[playerIndex].hand
    local best, bestScore = nil, -math.huge
    for _, i in ipairs(playableIndices(playerIndex)) do
      local card = hand[i]
      local idx = RANK_INDEX[card.rank]
      local score = 0
      if card.rank == 1 or card.rank == 12 then score = score + 30 end
      if idx == 5 then score = score + 6 end
      for _, other in ipairs(hand) do
        if other.suit == card.suit
            and math.abs(RANK_INDEX[other.rank] - idx) == 1 then
          score = score + 10
        end
      end
      if score > bestScore then best, bestScore = i, score end
    end
    return best
  end

  local advanceTurn -- declaración adelantada

  local function applyPlay(playerIndex, handIndex)
    local player = m.players[playerIndex]
    local card = table.remove(player.hand, handIndex)
    if not card then return false end
    local row = m.board[card.suit]
    local idx = RANK_INDEX[card.rank]
    row.placed[card.rank] = card
    if not row.low then
      row.low, row.high = idx, idx
    else
      if idx < row.low then row.low = idx end
      if idx > row.high then row.high = idx end
    end
    m.firstMove = false
    BARAJAS.sfx("play")
    if #player.hand == 0 then
      m.winner = playerIndex
      m.victories[playerIndex] = m.victories[playerIndex] + 1
      m.phase = "over"
      m.screen = "gameover"
      BARAJAS.sfx(playerIndex == 1 and "win" or "lose")
      return true
    end
    m.message = player.name .. (playerIndex == 1 and " pones " or " pone ") ..
      cardName(card) .. "."
    advanceTurn()
    return true
  end

  advanceTurn = function()
    m.current = m.current % 4 + 1
    if m.current == 1 then
      m.cursor = 1
      if #playableIndices(1) > 0 then
        m.phase, m.turn = "player", "player"
        m.message = m.message .. " Tu turno."
      else
        m.phase, m.turn, m.timer = "player_pass", "player", 1.4
        m.message = m.message .. " No puedes poner ninguna: pasas turno."
      end
    else
      m.phase, m.turn, m.timer = "ai", "ai", 0.8
    end
  end

  local function passCurrent()
    local player = m.players[m.current]
    m.message = player.name .. (m.current == 1 and " pasas." or " pasa.")
    advanceTurn()
  end

  local function startGame()
    local deck = newDeck()
    for _, player in ipairs(m.players) do player.hand = {} end
    for i = 1, 40 do
      local player = m.players[(i - 1) % 4 + 1]
      player.hand[#player.hand + 1] = deck[i]
    end
    for _, player in ipairs(m.players) do sortHand(player.hand) end
    m.board = {}
    for suit = 1, 4 do m.board[suit] = { low = nil, high = nil, placed = {} } end
    m.firstMove, m.winner, m.cursor = true, nil, 1
    m.current = 1
    for i, player in ipairs(m.players) do
      for _, card in ipairs(player.hand) do
        if card.suit == 1 and card.rank == 5 then m.current = i end
      end
    end
    m.screen = "game"
    local starter = m.players[m.current]
    if m.current == 1 then
      m.phase, m.turn = "player", "player"
      -- Cursor sobre el 5 de oros para empezar sin buscar.
      for i, card in ipairs(starter.hand) do
        if card.suit == 1 and card.rank == 5 then m.cursor = i end
      end
      m.message = "Tienes el 5 de oros: empiezas tú, ponlo con A."
    else
      m.phase, m.turn, m.timer = "ai", "ai", 0.8
      m.message = starter.name .. " tiene el 5 de oros y empieza."
    end
    BARAJAS.sfx("deal")
  end

  local function tick(dt)
    if m.screen ~= "game" then return end
    if m.phase == "ai" then
      m.timer = m.timer - dt
      if m.timer <= 0 then
        local index = chooseFor(m.current)
        if index then applyPlay(m.current, index) else passCurrent() end
      end
    elseif m.phase == "player_pass" then
      m.timer = m.timer - dt
      if m.timer <= 0 then passCurrent() end
    end
  end

  function m.load()
    m.screen, m.phase, m.modeIndex, m.helpScroll = "title", "title", 1, 0
  end

  function m.update(dt)
    local p = BARAJAS.poll()
    if m.screen == "title" then
      if titleInput(m, p) == "start" then startGame() end
    elseif m.screen == "help" then
      helpInput(m, p, #CINQUILLO_HELP)
    elseif m.screen == "gameover" then
      if gameOverInput(m, p) == "rematch" then startGame() end
    elseif m.screen == "game" then
      if p.y then
        openHelp(m)
      elseif p.x then
        m.showHint = not m.showHint
        BARAJAS.sfx("select")
      elseif m.phase == "player" then
        moveCursor(m, p, #m.players[1].hand)
        if p.a then
          local card = m.players[1].hand[m.cursor]
          if card and isPlayable(card) then
            applyPlay(1, m.cursor)
          elseif card then
            m.message = "El " .. cardName(card) .. " todavía no encaja."
            BARAJAS.sfx("select")
          end
        end
      elseif m.phase == "player_pass" then
        if p.a or p.b then passCurrent() end
      end
      tick(dt)
    end
  end

  local function victoriesText()
    return "Victorias: tú " .. m.victories[1] ..
      " · IA 1: " .. m.victories[2] ..
      " · IA 2: " .. m.victories[3] ..
      " · IA 3: " .. m.victories[4]
  end

  function m.draw()
    if m.screen == "title" then
      drawTitle(m, "Cinquillo", "Tú contra 3 IA: a quedarte sin cartas", {
        "Empieza quien tenga el 5 de oros y se siguen las secuencias.",
        victoriesText(),
      })
      return
    elseif m.screen == "help" then
      drawHelp(m, "Cinquillo: ayuda", CINQUILLO_HELP)
      return
    elseif m.screen == "gameover" then
      local title = (m.winner == 1) and "¡Has ganado!"
        or ("Gana " .. m.players[m.winner].name)
      local lines = { victoriesText() }
      for i, player in ipairs(m.players) do
        if i ~= m.winner then
          lines[#lines + 1] = player.name .. ": le quedaban " ..
            #player.hand .. " cartas"
        end
      end
      drawGameOver(title, lines)
      return
    end

    background()
    text("Cinquillo", 16, 8, fonts().mid, "left", 140)
    local counts = {}
    for i = 2, 4 do
      local mark = (m.current == i) and ">" or " "
      counts[#counts + 1] = mark .. m.players[i].name .. ": " ..
        #m.players[i].hand
    end
    text(table.concat(counts, "    "), 200, 8, fonts().mid, "right", 424)

    -- Tablero: una fila por palo, cada carta en su casilla de la secuencia.
    for suit = 1, 4 do
      local y = 52 + (suit - 1) * 64
      text(SUITS[suit], 12, y + 16, fonts().small, "left", 76)
      local row = m.board[suit]
      for idx, rank in ipairs(RANKS) do
        local x = 96 + (idx - 1) * 44
        local card = row.placed[rank]
        if card then
          BARAJAS.drawCard(x, y, 40, 56, card, true, false, false)
        else
          local playableSlot = (not m.firstMove) and
            (idx == 5 or (row.low and (idx == row.low - 1 or idx == row.high + 1)))
          rect(x, y, 40, 56, 1, 1, 1, playableSlot and 0.20 or 0.07)
          if idx == 5 then
            text("5", x, y + 18, fonts().small, "center", 40)
          end
        end
      end
    end

    text(m.message, 16, 314, fonts().mid, "center", 608)

    local hand = m.players[1].hand
    local hintIdx = nil
    if m.showHint and m.phase == "player" then
      hintIdx = chooseFor(1)
      if hintIdx then
        text("Consejo: pon el " .. cardName(hand[hintIdx]) .. ".",
          16, 340, fonts().small, "center", 608)
      end
    end

    local w, h, gap = 52, 74, 56
    local x0 = (BARAJAS.W - (#hand * gap - (gap - w))) / 2
    for i, card in ipairs(hand) do
      local x = x0 + (i - 1) * gap
      local isCursor = (m.phase == "player" and i == m.cursor)
      if isCursor then cursorMarker(x, 356, w) end
      BARAJAS.drawCard(x, 370, w, h, card, true,
        isPlayable(card) or hintIdx == i, isCursor)
    end
    local controls = "Cruceta: elegir   A: poner   X: consejo   Y: ayuda"
    if m.phase == "player_pass" then
      controls = "Sin jugada: A o B para pasar (o espera un momento)"
    end
    text(controls, 0, 452, fonts().small, "center", BARAJAS.W)
  end

  function m.getState()
    local board = {}
    for suit = 1, 4 do
      local row = m.board[suit]
      board[SUITS[suit]] = {
        low = row.low and RANKS[row.low] or nil,
        high = row.high and RANKS[row.high] or nil,
      }
    end
    local playable = {}
    for _, i in ipairs(playableIndices(1)) do
      playable[#playable + 1] = cardName(m.players[1].hand[i])
    end
    local counts = {}
    for i, player in ipairs(m.players) do counts[i] = #player.hand end
    return {
      game = "cinquillo", mode = m.mode, phase = m.phase, turn = m.turn,
      current = m.current, cursor = m.cursor, message = m.message,
      firstMove = m.firstMove, winner = m.winner,
      handCounts = counts,
      playerHand = cardNames(m.players[1].hand),
      playable = playable, board = board,
      victories = { m.victories[1], m.victories[2], m.victories[3], m.victories[4] },
    }, m.screen
  end

  function m.autoStep()
    if m.screen == "title" then
      m.mode = MODES[m.modeIndex].id
      m.showHint = (m.mode == "guided")
      startGame()
      return "start"
    elseif m.screen == "help" then
      m.screen = m.helpReturn
      return "back"
    elseif m.screen == "gameover" then
      m.screen, m.phase = "title", "title"
      return "title"
    elseif m.phase == "player" then
      local index = chooseFor(1)
      if index and applyPlay(1, index) then return "play" end
      -- Sin jugada posible no debería pasar (eso es player_pass), pero
      -- por seguridad se pasa turno para no bloquear el harness.
      passCurrent()
      return "pass"
    elseif m.phase == "player_pass" then
      passCurrent()
      return "pass"
    elseif m.phase == "ai" then
      m.timer = 0
      tick(0.01)
      return "advance"
    end
    return nil
  end

  return m
end

return {
  brisca = newBrisca(),
  escoba = newEscoba(),
  cinquillo = newCinquillo(),
}

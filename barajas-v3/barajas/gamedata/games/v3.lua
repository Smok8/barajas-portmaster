-- v3.lua — Tute, Chinchón, Pocha y Burro para Barajas v3 (LÖVE 11.5).
-- Juegos propios de Smok sobre el núcleo BARAJAS, mismo contrato que
-- nuevos.lua: load/update/draw/getState/autoStep, título con modos
-- guiado/clásico, ayuda con Y, X consejo, B en título lo intercepta el
-- núcleo para volver al menú. Sin shaders ni assets.

local SUITS = { "Oros", "Copas", "Espadas", "Bastos" }
local RANKS = { 1, 2, 3, 4, 5, 6, 7, 10, 11, 12 }
local RANK_INDEX = {}
for i, r in ipairs(RANKS) do RANK_INDEX[r] = i end
local POINTS = { [1] = 11, [3] = 10, [12] = 4, [11] = 3, [10] = 2 }
local STRENGTH = { [1] = 10, [3] = 9, [12] = 8, [11] = 7, [10] = 6,
                   [7] = 5, [6] = 4, [5] = 3, [4] = 2, [2] = 1 }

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
  if love and love.math and love.math.random then return love.math.random(n) end
  return math.random(n)
end
local function newDeck()
  local deck = {}
  for suit = 1, 4 do
    for _, rank in ipairs(RANKS) do deck[#deck + 1] = { suit = suit, rank = rank } end
  end
  for i = #deck, 2, -1 do local j = rand(i); deck[i], deck[j] = deck[j], deck[i] end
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
local function points(card) return POINTS[card.rank] or 0 end

local function fonts() return BARAJAS.fonts end
local function text(s, x, y, font, align, w)
  BARAJAS.setColor(1, 1, 1, 1)
  BARAJAS.text(s, x, y, font or fonts().small, align or "left", w)
end
local function rect(x, y, w, h, r, g, b, a)
  BARAJAS.setColor(r, g, b, a or 1)
  love.graphics.rectangle("fill", x, y, w, h, 6, 6)
end
local function background()
  rect(0, 0, BARAJAS.W, BARAJAS.H, 0.08, 0.28, 0.16, 1)
  rect(0, 0, BARAJAS.W, 40, 0.05, 0.18, 0.10, 1)
end
local function panel(x, y, w, h)
  rect(x, y, w, h, 0.04, 0.12, 0.07, 0.92)
  BARAJAS.setColor(0.85, 0.75, 0.45, 1); love.graphics.setLineWidth(2)
  love.graphics.rectangle("line", x, y, w, h, 8, 8); love.graphics.setLineWidth(1)
end
local function cursorMarker(x, y, w)
  BARAJAS.setColor(1, 0.85, 0.25, 1)
  local cx = x + w / 2
  love.graphics.polygon("fill", cx - 9, y, cx + 9, y, cx, y + 11)
end
local MODES = {
  { id = "guided", label = "Aprende jugando (guiado)", desc = "Consejos y carta sugerida." },
  { id = "classic", label = "Clásico", desc = "Sin consejos. X pide pista." },
}
local function drawTitle(m, title, subtitle, lines)
  background()
  text(title, 0, 52, fonts().title, "center", BARAJAS.W)
  text(subtitle, 0, 112, fonts().mid, "center", BARAJAS.W)
  local y = 148
  for _, line in ipairs(lines) do text(line, 0, y, fonts().small, "center", BARAJAS.W); y = y + 20 end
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
    if line:sub(1, 2) == "# " then text(line:sub(3), 56, y, fonts().mid, "left", 528)
    else text(line, 56, y, fonts().small, "left", 528) end
    y = y + 21
  end
  if maxScroll > 0 then
    text("Cruceta arriba/abajo: leer más  (" .. (m.helpScroll + 1) .. "/" .. (maxScroll + 1) .. ")",
      0, 430, fonts().small, "center", BARAJAS.W)
  end
  text("B: volver", 0, 452, fonts().mid, "center", BARAJAS.W)
end
local function drawGameOver(title, lines)
  background()
  text(title, 0, 66, fonts().title, "center", BARAJAS.W)
  panel(110, 150, 420, 210)
  local y = 172
  for _, line in ipairs(lines) do text(line, 0, y, fonts().mid, "center", BARAJAS.W); y = y + 30 end
  text("A: volver al título      X: otra partida", 0, 404, fonts().mid, "center", BARAJAS.W)
end
local function baseModule()
  return { screen = "title", modeIndex = 1, mode = "guided", showHint = true,
           helpScroll = 0, helpReturn = "title", message = "", phase = "title",
           cursor = 1, timer = 0 }
end
local function titleInput(m, p)
  if p.up or p.down then
    m.modeIndex = (m.modeIndex == 1) and 2 or 1; BARAJAS.sfx("select")
  elseif p.y then
    m.helpReturn, m.helpScroll, m.screen = "title", 0, "help"; BARAJAS.sfx("select")
  elseif p.a then
    m.mode = MODES[m.modeIndex].id; m.showHint = (m.mode == "guided"); return "start"
  end
  return nil
end
local function helpInput(m, p, lineCount)
  local maxScroll = math.max(0, lineCount - HELP_VISIBLE)
  if p.down and m.helpScroll < maxScroll then m.helpScroll = m.helpScroll + 1
  elseif p.up and m.helpScroll > 0 then m.helpScroll = m.helpScroll - 1
  elseif p.b then m.screen = m.helpReturn; BARAJAS.sfx("select") end
end
local function openHelp(m) m.helpReturn, m.helpScroll, m.screen = "game", 0, "help"; BARAJAS.sfx("select") end
local function gameOverInput(m, p)
  if p.a then m.screen, m.phase = "title", "title"; BARAJAS.sfx("select"); return "title"
  elseif p.x then
    m.mode = MODES[m.modeIndex].id; m.showHint = (m.mode == "guided"); return "rematch"
  end
  return nil
end
local function moveCursor(m, p, count)
  if count <= 0 then m.cursor = 1; return end
  if p.left then m.cursor = m.cursor - 1; if m.cursor < 1 then m.cursor = count end; BARAJAS.sfx("select")
  elseif p.right then m.cursor = m.cursor + 1; if m.cursor > count then m.cursor = 1 end; BARAJAS.sfx("select") end
  if m.cursor > count then m.cursor = count end
  if m.cursor < 1 then m.cursor = 1 end
end
-- Mano del jugador centrada abajo; devuelve x de cada carta vía callback.
local function drawHand(hand, y, w, h, gap, cursor, marked, showCursor)
  local x0 = (BARAJAS.W - (#hand * gap - (gap - w))) / 2
  for i, card in ipairs(hand) do
    local x = x0 + (i - 1) * gap
    if showCursor and i == cursor then cursorMarker(x, y - 14, w) end
    BARAJAS.drawCard(x, y, w, h, card, true, marked and marked[i] or false,
      showCursor and i == cursor or false)
  end
end
local function drawBacks(n, y, w, h, gap)
  if n <= 0 then return end
  local x0 = (BARAJAS.W - (n * gap - (gap - w))) / 2
  for i = 1, n do BARAJAS.drawCard(x0 + (i - 1) * gap, y, w, h, nil, false, false, false) end
end

-- ===========================================================================
-- TUTE (2 jugadores, obligación de asistir/montar/fallar, cantes y tute)
-- ===========================================================================
local TUTE_HELP = {
  "# Cómo se juega",
  "Tú contra la IA, 8 cartas cada uno y triunfo descubierto",
  "bajo el mazo. Tras cada baza roba primero quien la ganó;",
  "el triunfo se roba el último. La última baza vale +10.",
  "# Obligación (lo que lo distingue de la Brisca)",
  "Hay que asistir al palo de salida y montar (ganar) si se",
  "puede. Si no tienes del palo, hay que fallar con triunfo",
  "si tienes. Solo si no puedes hacer ninguna de las dos",
  "cosas puedes echar la carta que quieras.",
  "Las cartas que puedes jugar van marcadas; si intentas",
  "otra, te avisa de por qué no vale.",
  "# Cantes y tute",
  "Al ganar una baza, si tienes Rey y Caballo de un palo",
  "cantas: 40 si es el triunfo, 20 si es otro palo. Se canta",
  "una vez por palo y suma al momento (aquí se canta solo).",
  "Si juntas los 4 Reyes o los 4 Caballos tienes tute:",
  "ganas la partida al momento.",
  "# Valores",
  "As 11, Tres 10, Rey 4, Caballo 3, Sota 2, resto 0.",
  "Fuerza: As > Tres > Rey > Caballo > Sota > 7 > 6 > 5 > 4 > 2.",
  "Gana quien más puntos sume con bazas, cantes y última baza.",
  "# Controles",
  "Cruceta: elegir carta.  A: jugarla.  X: consejo.  Y: ayuda.",
}

-- Cartas legales según la obligación del tute. led=nil al salir.
local function tuteLegal(hand, led, trumpSuit)
  local legal = {}
  if not led then
    for i in ipairs(hand) do legal[i] = true end
    return legal
  end
  local same, sameBeat, trumps, trumpBeat = {}, {}, {}, {}
  for i, c in ipairs(hand) do
    if c.suit == led.suit then
      same[#same + 1] = i
      if STRENGTH[c.rank] > STRENGTH[led.rank] then sameBeat[#sameBeat + 1] = i end
    elseif c.suit == trumpSuit then
      trumps[#trumps + 1] = i
      trumpBeat[#trumpBeat + 1] = i -- cualquier triunfo gana a palo que no sea triunfo
    end
  end
  local pool
  if #same > 0 then pool = (#sameBeat > 0) and sameBeat or same
  elseif #trumps > 0 then pool = trumps
  else pool = {}; for i in ipairs(hand) do pool[#pool + 1] = i end end
  for _, i in ipairs(pool) do legal[i] = true end
  return legal
end
local function tuteCost(card, trumpSuit)
  local cost = points(card) * 4 + STRENGTH[card.rank]
  if card.suit == trumpSuit then cost = cost + 25 end
  if card.rank == 12 or card.rank == 11 then cost = cost + 6 end -- guardar para cantar
  return cost
end
local function tuteChoose(hand, led, trumpSuit)
  local legal = tuteLegal(hand, led, trumpSuit)
  local best, bestCost = nil, math.huge
  for i, c in ipairs(hand) do
    if legal[i] then
      local cost = tuteCost(c, trumpSuit)
      -- Si la baza lleva puntos y se puede ganar barato, compensa montar.
      if led and points(led) >= 4 then cost = cost - points(c) * 2 end
      if cost < bestCost then best, bestCost = i, cost end
    end
  end
  local why = "es la legal que menos vale y guarda triunfos y figuras"
  if led then why = "cumple la obligación gastando lo justo" end
  return best, why
end
local function hasTute(hand)
  local kings, knights = 0, 0
  for _, c in ipairs(hand) do
    if c.rank == 12 then kings = kings + 1 end
    if c.rank == 11 then knights = knights + 1 end
  end
  if kings == 4 then return "los 4 Reyes" end
  if knights == 4 then return "los 4 Caballos" end
  return nil
end

local function newTute()
  local m = baseModule()
  m.deck, m.playerHand, m.aiHand, m.table = {}, {}, {}, {}
  m.trump, m.trumpSuit, m.leader = nil, nil, "player"
  m.scores, m.tricks, m.sung = { player = 0, ai = 0 }, { player = 0, ai = 0 }, { player = {}, ai = {} }
  m.wins, m.winner, m.tuteText = { player = 0, ai = 0, draws = 0 }, nil, nil

  local function finishGame()
    if m.tuteText then
      m.winner = m.tuteText.who
    elseif m.scores.player > m.scores.ai then m.winner = "player"
    elseif m.scores.ai > m.scores.player then m.winner = "ai"
    else m.winner = "draw" end
    if m.winner == "draw" then m.wins.draws = m.wins.draws + 1
    else m.wins[m.winner] = m.wins[m.winner] + 1 end
    BARAJAS.sfx(m.winner == "player" and "win" or "lose")
    m.phase, m.screen = "over", "gameover"
  end
  local function checkTute(who)
    local hand = (who == "player") and m.playerHand or m.aiHand
    local what = hasTute(hand)
    if what then
      m.tuteText = { who = who, what = what }
      m.message = (who == "player" and "¡Tute! Tienes " or "La IA tiene tute: ") .. what .. "."
      finishGame()
      return true
    end
    return false
  end
  local function sing(who)
    local hand = (who == "player") and m.playerHand or m.aiHand
    for suit = 1, 4 do
      if not m.sung[who][suit] then
        local king, knight = false, false
        for _, c in ipairs(hand) do
          if c.suit == suit and c.rank == 12 then king = true end
          if c.suit == suit and c.rank == 11 then knight = true end
        end
        if king and knight then
          m.sung[who][suit] = true
          local value = (suit == m.trumpSuit) and 40 or 20
          m.scores[who] = m.scores[who] + value
          m.message = m.message .. " " .. (who == "player" and "Cantas las " or "La IA canta las ")
            .. value .. " de " .. SUITS[suit]:lower() .. " (+" .. value .. ")."
          BARAJAS.sfx("win")
        end
      end
    end
  end
  local function startGame()
    m.deck = newDeck()
    m.trump = m.deck[1]; m.trumpSuit = m.trump.suit
    m.playerHand, m.aiHand, m.table = {}, {}, {}
    for _ = 1, 8 do
      m.playerHand[#m.playerHand + 1] = table.remove(m.deck)
      m.aiHand[#m.aiHand + 1] = table.remove(m.deck)
    end
    sortHand(m.playerHand)
    m.scores, m.tricks = { player = 0, ai = 0 }, { player = 0, ai = 0 }
    m.sung, m.leader, m.cursor, m.winner, m.tuteText = { player = {}, ai = {} }, "player", 1, nil, nil
    m.phase, m.screen = "player", "game"
    m.message = "Triunfo: " .. SUITS[m.trumpSuit] .. ". Sales tú; recuerda asistir y montar."
    BARAJAS.sfx("deal")
    if checkTute("player") then return end
    checkTute("ai")
  end
  local function resolveTrick()
    local ledWho, otherWho = m.leader, (m.leader == "player") and "ai" or "player"
    local led, other = m.table[ledWho], m.table[otherWho]
    local otherWins
    if other.suit == led.suit then otherWins = STRENGTH[other.rank] > STRENGTH[led.rank]
    else otherWins = other.suit == m.trumpSuit end
    local winner = otherWins and otherWho or ledWho
    local pts = points(led) + points(other)
    local last = (#m.playerHand == 0 and #m.aiHand == 0 and #m.deck == 0)
    if last then pts = pts + 10 end
    m.scores[winner] = m.scores[winner] + pts
    m.tricks[winner] = m.tricks[winner] + 1
    m.message = (winner == "player" and "Baza tuya: +" or "Baza de la IA: +") .. pts
      .. (last and " (con las 10 de última)." or " puntos.")
    BARAJAS.sfx(winner == "player" and "win" or "lose")
    m.table = {}
    sing(winner)
    if last then finishGame(); return end
    local loser = (winner == "player") and "ai" or "player"
    local hands = { player = m.playerHand, ai = m.aiHand }
    if #m.deck > 0 then hands[winner][#hands[winner] + 1] = table.remove(m.deck) end
    if #m.deck > 0 then hands[loser][#hands[loser] + 1] = table.remove(m.deck) end
    sortHand(m.playerHand)
    if checkTute("player") or checkTute("ai") then return end
    m.leader, m.cursor = winner, 1
    if winner == "player" then
      m.phase = "player"; m.message = m.message .. " Sales tú."
    else
      m.phase, m.timer = "ai", 0.8; m.message = m.message .. " Sale la IA..."
    end
  end
  local function playPlayer(index)
    if m.phase ~= "player" or not m.playerHand[index] then return false end
    local led = (m.leader == "ai") and m.table.ai or nil
    if not tuteLegal(m.playerHand, led, m.trumpSuit)[index] then
      m.message = "Esa no vale: hay que asistir y montar, o fallar con triunfo."
      BARAJAS.sfx("select")
      return false
    end
    m.table.player = table.remove(m.playerHand, index)
    BARAJAS.sfx("play")
    if m.leader == "player" then
      m.phase, m.timer = "ai", 0.8
      m.message = "Sales de " .. cardName(m.table.player) .. ". La IA piensa..."
    else
      m.phase, m.timer = "trick", 1.1
      m.message = "Juegas " .. cardName(m.table.player) .. "."
    end
    return true
  end
  local function aiMove()
    local led = (m.leader == "player") and m.table.player or nil
    local index = tuteChoose(m.aiHand, led, m.trumpSuit)
    if not index then return end
    m.table.ai = table.remove(m.aiHand, index)
    BARAJAS.sfx("play")
    if m.leader == "ai" then
      m.phase, m.cursor = "player", 1
      m.message = "La IA sale de " .. cardName(m.table.ai) .. ". Asiste y monta si puedes."
    else
      m.phase, m.timer = "trick", 1.1
      m.message = "La IA responde con " .. cardName(m.table.ai) .. "."
    end
  end
  local function tick(dt)
    if m.screen ~= "game" then return end
    if m.phase == "ai" or m.phase == "trick" then
      m.timer = m.timer - dt
      if m.timer <= 0 then if m.phase == "ai" then aiMove() else resolveTrick() end end
    end
  end
  function m.load() m.screen, m.phase, m.modeIndex, m.helpScroll = "title", "title", 1, 0 end
  function m.update(dt)
    local p = BARAJAS.poll()
    if m.screen == "title" then if titleInput(m, p) == "start" then startGame() end
    elseif m.screen == "help" then helpInput(m, p, #TUTE_HELP)
    elseif m.screen == "gameover" then if gameOverInput(m, p) == "rematch" then startGame() end
    elseif m.screen == "game" then
      if p.y then openHelp(m)
      elseif p.x then m.showHint = not m.showHint; BARAJAS.sfx("select")
      elseif m.phase == "player" then
        moveCursor(m, p, #m.playerHand)
        if p.a then playPlayer(m.cursor) end
      end
      tick(dt)
    end
  end
  function m.draw()
    if m.screen == "title" then
      drawTitle(m, "Tute", "Bazas con obligación, cantes de 40/20 y tute", {
        "Asistir, montar y fallar: como la Brisca, pero con reglas.",
        "Partidas: tú " .. m.wins.player .. " - IA " .. m.wins.ai .. " (empates " .. m.wins.draws .. ")",
      }); return
    elseif m.screen == "help" then drawHelp(m, "Tute: ayuda", TUTE_HELP); return
    elseif m.screen == "gameover" then
      local title = m.winner == "player" and "¡Has ganado!" or (m.winner == "ai" and "Gana la IA" or "Empate")
      local lines = {
        "Puntos: tú " .. m.scores.player .. " - IA " .. m.scores.ai,
        "Bazas: tú " .. m.tricks.player .. " - IA " .. m.tricks.ai,
        "Partidas: tú " .. m.wins.player .. " - IA " .. m.wins.ai,
      }
      if m.tuteText then
        table.insert(lines, 1, "Tute de " .. m.tuteText.what ..
          (m.tuteText.who == "player" and ": tuyo." or ": de la IA."))
      end
      drawGameOver(title, lines); return
    end
    background()
    text("Tute", 16, 8, fonts().mid, "left", 100)
    text("Tú " .. m.scores.player .. " pts (" .. m.tricks.player .. " bazas)   IA "
      .. m.scores.ai .. " pts (" .. m.tricks.ai .. " bazas)", 170, 8, fonts().mid, "right", 454)
    drawBacks(#m.aiHand, 44, 42, 58, 46)
    text("IA", 0, 104, fonts().small, "center", BARAJAS.W)
    text("Triunfo", 24, 126, fonts().small, "center", 76)
    if #m.deck > 0 then
      BARAJAS.drawCard(28, 146, 68, 96, m.trump, true, false, false)
      BARAJAS.drawCard(108, 146, 68, 96, m.deck[#m.deck], false, false, false)
      text("Quedan " .. #m.deck, 96, 246, fonts().small, "center", 92)
    else
      text(SUITS[m.trumpSuit or 1], 24, 176, fonts().mid, "center", 76)
      text("Sin mazo", 96, 176, fonts().small, "center", 92)
    end
    if m.table.ai then
      BARAJAS.drawCard(268, 140, 80, 112, m.table.ai, true, false, false)
      text("IA", 268, 254, fonts().small, "center", 80)
    end
    if m.table.player then
      BARAJAS.drawCard(376, 140, 80, 112, m.table.player, true, false, false)
      text("Tú", 376, 254, fonts().small, "center", 80)
    end
    if not m.table.ai and not m.table.player then
      text("Mesa vacía: sale " .. (m.leader == "player" and "tú" or "la IA"),
        240, 188, fonts().small, "center", 300)
    end
    text(m.message, 16, 282, fonts().small, "center", 608)
    local marked, hintIdx = nil, nil
    if m.phase == "player" then
      local led = (m.leader == "ai") and m.table.ai or nil
      marked = tuteLegal(m.playerHand, led, m.trumpSuit)
      if m.showHint then
        local why
        hintIdx, why = tuteChoose(m.playerHand, led, m.trumpSuit)
        if hintIdx then
          text("Consejo: " .. cardName(m.playerHand[hintIdx]) .. ", porque " .. why .. ".",
            16, 304, fonts().small, "center", 608)
        end
      end
    end
    local w = #m.playerHand > 6 and 62 or 76
    drawHand(m.playerHand, 346, w, 104, w + 8, m.cursor, marked, m.phase == "player")
    text("Marcadas = legales   Cruceta: elegir   A: jugar   X: consejo   Y: ayuda",
      0, 462, fonts().small, "center", BARAJAS.W)
  end
  function m.getState()
    return { game = "tute", phase = m.phase, leader = m.leader, cursor = m.cursor,
      message = m.message, trumpSuit = m.trumpSuit, deckCount = #m.deck,
      playerHand = cardNames(m.playerHand), aiHand = cardNames(m.aiHand),
      scores = { player = m.scores.player, ai = m.scores.ai },
      tricks = { player = m.tricks.player, ai = m.tricks.ai },
      winner = m.winner, tute = m.tuteText and m.tuteText.what or nil }, m.screen
  end
  function m.autoStep()
    if m.screen == "title" then
      m.mode = MODES[m.modeIndex].id; m.showHint = (m.mode == "guided"); startGame(); return "start"
    elseif m.screen == "help" then m.screen = m.helpReturn; return "back"
    elseif m.screen == "gameover" then m.screen, m.phase = "title", "title"; return "title"
    elseif m.phase == "player" then
      local led = (m.leader == "ai") and m.table.ai or nil
      local index = tuteChoose(m.playerHand, led, m.trumpSuit)
      if index and playPlayer(index) then return "play" end
    elseif m.phase == "ai" or m.phase == "trick" then
      m.timer = 0; tick(0.01); return "advance"
    end
    return nil
  end
  return m
end

-- ===========================================================================
-- CHINCHÓN (ligar escaleras/tríos, cerrar con 5 o menos, a 100 se pierde)
-- ===========================================================================
local CHINCHON_HELP = {
  "# Cómo se juega",
  "Tú contra la IA, 7 cartas cada uno. En tu turno robas",
  "del mazo o la carta descubierta del descarte, y luego",
  "descartas una carta boca arriba.",
  "# Ligadas",
  "Liga un trío/cuarteto del mismo número o una escalera",
  "de 3 o más del mismo palo (As-2-3 ... 6-7-Sota-Caballo-Rey).",
  "Las cartas ligadas van marcadas y abajo ves tus puntos",
  "sin ligar: As 1, 2-7 su número, Sota 8, Caballo 9, Rey 10.",
  "# Cerrar",
  "Si tras descartar te quedan 5 puntos o menos sin ligar,",
  "puedes cerrar: A cierra, B descarta sin cerrar.",
  "Al cerrar, cada uno suma sus puntos sin ligar a su total",
  "(quien cierra suma los suyos también, salvo que cierre",
  "con 0, que resta 10). Llegar a 100 pierde la partida.",
  "Una escalera de 7 del mismo palo es chinchón: ganas",
  "la partida al momento, cierres o no.",
  "# Controles",
  "Al robar: cruceta elige mazo/descarte, A roba.",
  "Al descartar: cruceta elige carta, A descarta.",
  "X: consejo.  Y: esta ayuda (B vuelve).",
}
local function chinValue(card)
  if card.rank == 10 then return 8 end
  if card.rank == 11 then return 9 end
  if card.rank == 12 then return 10 end
  return card.rank
end
-- Mejor combinación de ligadas: devuelve puntos sin ligar y set de índices ligados.
local function chinEvaluate(hand)
  local n = #hand
  local melds = {}
  -- tríos/cuartetos
  local byRank = {}
  for i, c in ipairs(hand) do
    byRank[c.rank] = byRank[c.rank] or {}
    byRank[c.rank][#byRank[c.rank] + 1] = i
  end
  for _, idxs in pairs(byRank) do
    if #idxs >= 3 then
      -- todos los subconjuntos de 3 y el de 4 si existe
      for a = 1, #idxs do for b = a + 1, #idxs do for c = b + 1, #idxs do
        melds[#melds + 1] = { idxs[a], idxs[b], idxs[c] }
      end end end
      if #idxs == 4 then melds[#melds + 1] = { idxs[1], idxs[2], idxs[3], idxs[4] } end
    end
  end
  -- escaleras por palo
  local bySuit = {}
  for i, c in ipairs(hand) do
    bySuit[c.suit] = bySuit[c.suit] or {}
    bySuit[c.suit][RANK_INDEX[c.rank]] = i
  end
  for _, pos in pairs(bySuit) do
    for start = 1, 8 do
      local run = {}
      for k = start, 10 do
        if pos[k] then
          run[#run + 1] = pos[k]
          if #run >= 3 then
            local copy = {}
            for i, v in ipairs(run) do copy[i] = v end
            melds[#melds + 1] = copy
          end
        else break end
      end
    end
  end
  local total = 0
  for _, c in ipairs(hand) do total = total + chinValue(c) end
  local bestDead, bestSet = total, {}
  local used, chosen = {}, {}
  local function search(mi, meldedValue)
    local dead = total - meldedValue
    if dead < bestDead then
      bestDead = dead
      bestSet = {}
      for _, meld in ipairs(chosen) do for _, i in ipairs(meld) do bestSet[i] = true end end
    end
    for j = mi, #melds do
      local meld, ok, value = melds[j], true, 0
      for _, i in ipairs(meld) do
        if used[i] then ok = false; break end
        value = value + chinValue(hand[i])
      end
      if ok then
        for _, i in ipairs(meld) do used[i] = true end
        chosen[#chosen + 1] = meld
        search(j + 1, meldedValue + value)
        chosen[#chosen] = nil
        for _, i in ipairs(meld) do used[i] = nil end
      end
    end
  end
  search(1, 0)
  return bestDead, bestSet
end
local function isChinchon(hand)
  if #hand ~= 7 then return false end
  local suit, idxs = hand[1].suit, {}
  for _, c in ipairs(hand) do
    if c.suit ~= suit then return false end
    idxs[#idxs + 1] = RANK_INDEX[c.rank]
  end
  table.sort(idxs)
  for i = 2, 7 do if idxs[i] ~= idxs[i - 1] + 1 then return false end end
  return true
end
-- Mejor descarte de una mano de 8: índice, puntos sin ligar resultantes.
local function chinBestDiscard(hand)
  local bestIdx, bestDead = 1, math.huge
  for i = 1, #hand do
    local rest = {}
    for j, c in ipairs(hand) do if j ~= i then rest[#rest + 1] = c end end
    local dead = chinEvaluate(rest)
    -- a igualdad, soltar la carta que más vale
    if dead < bestDead or (dead == bestDead and chinValue(hand[i]) > chinValue(hand[bestIdx])) then
      bestIdx, bestDead = i, dead
    end
  end
  return bestIdx, bestDead
end

local function newChinchon()
  local m = baseModule()
  m.deck, m.discard, m.playerHand, m.aiHand = {}, {}, {}, {}
  m.totals, m.handNumber, m.starter = { player = 0, ai = 0 }, 1, "player"
  m.wins, m.winner, m.summary = { player = 0, ai = 0 }, nil, {}
  m.drawChoice, m.pendingDiscard = 1, nil -- 1=mazo 2=descarte

  local function reshuffle()
    if #m.discard <= 1 then return false end
    local top = table.remove(m.discard)
    m.deck = m.discard
    m.discard = { top }
    for i = #m.deck, 2, -1 do local j = rand(i); m.deck[i], m.deck[j] = m.deck[j], m.deck[i] end
    m.message = m.message .. " (Se baraja el descarte.)"
    return true
  end
  local function drawCard()
    if #m.deck == 0 then reshuffle() end
    if #m.deck == 0 then return nil end
    return table.remove(m.deck)
  end
  local function endMatch(winner, why)
    m.winner = winner
    m.wins[winner] = m.wins[winner] + 1
    m.summary = { why,
      "Totales: tú " .. m.totals.player .. " - IA " .. m.totals.ai,
      "Manos jugadas: " .. m.handNumber,
      "Partidas: tú " .. m.wins.player .. " - IA " .. m.wins.ai }
    BARAJAS.sfx(winner == "player" and "win" or "lose")
    m.phase, m.screen = "over", "gameover"
  end
  local function closeHand(closer)
    local pDead = chinEvaluate(m.playerHand)
    local aDead = chinEvaluate(m.aiHand)
    local pAdd, aAdd = pDead, aDead
    if closer == "player" and pDead == 0 then pAdd = -10 end
    if closer == "ai" and aDead == 0 then aAdd = -10 end
    m.totals.player = math.max(0, m.totals.player + pAdd)
    m.totals.ai = math.max(0, m.totals.ai + aAdd)
    m.summary = {
      (closer == "player" and "Cierras tú" or "Cierra la IA") .. " la mano " .. m.handNumber .. ".",
      "Sin ligar: tú " .. pDead .. " - IA " .. aDead,
      "Sumáis: tú " .. (pAdd >= 0 and "+" or "") .. pAdd .. " - IA " .. (aAdd >= 0 and "+" or "") .. aAdd,
      "Totales: tú " .. m.totals.player .. " - IA " .. m.totals.ai .. " (a 100 se pierde)",
    }
    BARAJAS.sfx(closer == "player" and "win" or "lose")
    if m.totals.player >= 100 and m.totals.ai >= 100 then
      endMatch(m.totals.player < m.totals.ai and "player" or "ai", "Ambos pasáis de 100: pierde el que más suma.")
    elseif m.totals.player >= 100 then endMatch("ai", "Llegas a 100: pierdes la partida.")
    elseif m.totals.ai >= 100 then endMatch("player", "La IA llega a 100: ganas la partida.")
    else m.phase = "hand_over" end
  end
  local function startHand()
    m.deck = newDeck()
    m.playerHand, m.aiHand, m.discard = {}, {}, {}
    for _ = 1, 7 do
      m.playerHand[#m.playerHand + 1] = table.remove(m.deck)
      m.aiHand[#m.aiHand + 1] = table.remove(m.deck)
    end
    m.discard[1] = table.remove(m.deck)
    sortHand(m.playerHand)
    m.cursor, m.drawChoice, m.pendingDiscard = 1, 1, nil
    m.screen = "game"
    if isChinchon(m.playerHand) then endMatch("player", "¡Chinchón de salida! Escalera de 7 del mismo palo."); return end
    if isChinchon(m.aiHand) then endMatch("ai", "La IA sale con chinchón: escalera de 7."); return end
    if m.starter == "player" then
      m.phase = "draw"
      m.message = "Mano " .. m.handNumber .. ": roba del mazo o del descarte."
    else
      m.phase, m.timer = "ai", 0.9
      m.message = "Mano " .. m.handNumber .. ": empieza la IA..."
    end
    BARAJAS.sfx("deal")
  end
  local function startGame()
    m.totals, m.handNumber, m.starter, m.winner = { player = 0, ai = 0 }, 1, "player", nil
    startHand()
  end
  local function afterPlayerDiscard(closed)
    if isChinchon(m.playerHand) then endMatch("player", "¡Chinchón! Escalera de 7 del mismo palo."); return end
    if closed then closeHand("player"); return end
    m.phase, m.timer = "ai", 0.9
    m.message = m.message .. " Turno de la IA..."
  end
  local function playerDiscard(index, closed)
    local card = table.remove(m.playerHand, index)
    m.discard[#m.discard + 1] = card
    sortHand(m.playerHand)
    m.cursor = 1
    m.message = "Descartas " .. cardName(card) .. "."
    BARAJAS.sfx("play")
    afterPlayerDiscard(closed)
  end
  local function aiTurn()
    -- ¿Le compensa la del descarte?
    local top = m.discard[#m.discard]
    local _, deadNow = chinBestDiscard((function()
      local h = {}; for i, c in ipairs(m.aiHand) do h[i] = c end
      h[#h + 1] = top; return h
    end)())
    local deadHand = chinEvaluate(m.aiHand)
    local tookDiscard = false
    if top and deadNow < deadHand then
      m.aiHand[#m.aiHand + 1] = table.remove(m.discard)
      tookDiscard = true
    else
      local c = drawCard()
      if not c then closeHand("ai"); return end
      m.aiHand[#m.aiHand + 1] = c
    end
    local idx, dead = chinBestDiscard(m.aiHand)
    local card = table.remove(m.aiHand, idx)
    m.discard[#m.discard + 1] = card
    BARAJAS.sfx("play")
    m.message = "La IA " .. (tookDiscard and "coge del descarte" or "roba del mazo")
      .. " y descarta " .. cardName(card) .. "."
    if isChinchon(m.aiHand) then endMatch("ai", "La IA hace chinchón: escalera de 7."); return end
    if dead <= 5 then closeHand("ai"); return end
    m.phase, m.drawChoice = "draw", 1
    m.message = m.message .. " Tu turno: a robar."
  end
  local function tick(dt)
    if m.screen ~= "game" then return end
    if m.phase == "ai" then
      m.timer = m.timer - dt
      if m.timer <= 0 then aiTurn() end
    end
  end
  function m.load() m.screen, m.phase, m.modeIndex, m.helpScroll = "title", "title", 1, 0 end
  function m.update(dt)
    local p = BARAJAS.poll()
    if m.screen == "title" then if titleInput(m, p) == "start" then startGame() end
    elseif m.screen == "help" then helpInput(m, p, #CHINCHON_HELP)
    elseif m.screen == "gameover" then if gameOverInput(m, p) == "rematch" then startGame() end
    elseif m.screen == "game" then
      if p.y then openHelp(m)
      elseif p.x then m.showHint = not m.showHint; BARAJAS.sfx("select")
      elseif m.phase == "hand_over" then
        if p.a then
          m.handNumber = m.handNumber + 1
          m.starter = (m.starter == "player") and "ai" or "player"
          startHand()
        end
      elseif m.phase == "draw" then
        if p.left or p.right then
          m.drawChoice = (m.drawChoice == 1) and 2 or 1; BARAJAS.sfx("select")
        elseif p.a then
          local card
          if m.drawChoice == 2 and #m.discard > 0 then
            card = table.remove(m.discard)
            m.message = "Coges " .. cardName(card) .. " del descarte. Descarta una."
          else
            card = drawCard()
            m.message = "Robas del mazo. Descarta una carta."
          end
          if card then
            m.playerHand[#m.playerHand + 1] = card
            sortHand(m.playerHand)
            m.cursor, m.phase = 1, "discard"
            BARAJAS.sfx("deal")
          end
        end
      elseif m.phase == "discard" then
        moveCursor(m, p, #m.playerHand)
        if p.a and m.playerHand[m.cursor] then
          local rest = {}
          for j, c in ipairs(m.playerHand) do if j ~= m.cursor then rest[#rest + 1] = c end end
          local dead = chinEvaluate(rest)
          if dead <= 5 then
            m.pendingDiscard, m.phase = m.cursor, "confirm_close"
            m.message = "Descartando esa te quedan " .. dead .. " sin ligar: puedes cerrar."
          else
            playerDiscard(m.cursor, false)
          end
        end
      elseif m.phase == "confirm_close" then
        if p.a then playerDiscard(m.pendingDiscard, true)
        elseif p.b then playerDiscard(m.pendingDiscard, false) end
        m.pendingDiscard = nil
      end
      tick(dt)
    end
  end
  function m.draw()
    if m.screen == "title" then
      drawTitle(m, "Chinchón", "Liga escaleras y tríos; a 100 se pierde", {
        "Roba, liga y cierra con 5 puntos o menos sin ligar.",
        "Partidas: tú " .. m.wins.player .. " - IA " .. m.wins.ai,
      }); return
    elseif m.screen == "help" then drawHelp(m, "Chinchón: ayuda", CHINCHON_HELP); return
    elseif m.screen == "gameover" then
      drawGameOver(m.winner == "player" and "¡Has ganado!" or "Gana la IA", m.summary); return
    end
    background()
    text("Chinchón · mano " .. m.handNumber, 16, 8, fonts().mid, "left", 220)
    text("Totales: tú " .. m.totals.player .. " - IA " .. m.totals.ai .. " (a 100 se pierde)",
      240, 8, fonts().mid, "right", 384)
    drawBacks(#m.aiHand, 44, 42, 58, 46)
    text("IA (" .. #m.aiHand .. " cartas)", 0, 104, fonts().small, "center", BARAJAS.W)
    if m.phase == "hand_over" then
      panel(100, 138, 440, 220)
      text("Fin de la mano", 0, 152, fonts().big, "center", BARAJAS.W)
      local y = 198
      for _, line in ipairs(m.summary) do
        text(line, 0, y, fonts().small, "center", BARAJAS.W); y = y + 26
      end
      -- mano de la IA al descubierto para que se vea qué ligaba
      local aiDead, aiSet = chinEvaluate(m.aiHand)
      drawHand(m.aiHand, 300, 44, 60, 48, 0, aiSet, false)
      text("Mano de la IA (" .. aiDead .. " sin ligar)   A: siguiente mano",
        0, 424, fonts().small, "center", BARAJAS.W)
      return
    end
    -- mazo y descarte
    text("Mazo (" .. #m.deck .. ")", 196, 128, fonts().small, "center", 84)
    BARAJAS.drawCard(200, 148, 76, 104, nil, false, false,
      m.phase == "draw" and m.drawChoice == 1)
    text("Descarte", 360, 128, fonts().small, "center", 84)
    local top = m.discard[#m.discard]
    if top then
      BARAJAS.drawCard(364, 148, 76, 104, top, true, false,
        m.phase == "draw" and m.drawChoice == 2)
    end
    text(m.message, 16, 264, fonts().small, "center", 608)
    local dead, meldSet = chinEvaluate(m.playerHand)
    local hintIdx = nil
    if m.showHint and m.phase == "discard" then
      local bestDead
      hintIdx, bestDead = chinBestDiscard(m.playerHand)
      text("Consejo: descarta " .. cardName(m.playerHand[hintIdx])
        .. " y te quedan " .. bestDead .. " sin ligar.", 16, 286, fonts().small, "center", 608)
    elseif m.showHint and m.phase == "draw" and top then
      local h = {}
      for i, c in ipairs(m.playerHand) do h[i] = c end
      h[#h + 1] = top
      local _, withTop = chinBestDiscard(h)
      text(withTop < dead and "Consejo: la del descarte te liga, cógela."
        or "Consejo: roba del mazo, la del descarte no te mejora.",
        16, 286, fonts().small, "center", 608)
    end
    local marked = {}
    for i in pairs(meldSet) do marked[i] = true end
    if hintIdx then marked[hintIdx] = true end
    drawHand(m.playerHand, 330, 62, 92, 70, m.cursor, marked, m.phase == "discard")
    text("Sin ligar: " .. dead .. " (marcadas = ligadas)",
      16, 432, fonts().small, "left", 300)
    local controls = "Cruceta/A · X consejo · Y ayuda"
    if m.phase == "confirm_close" then controls = "A: ¡cerrar! · B: sin cerrar" end
    text(controls, 324, 432, fonts().small, "right", 300)
    text("", 0, 456, fonts().small, "center", BARAJAS.W)
  end
  function m.getState()
    return { game = "chinchon", phase = m.phase, handNumber = m.handNumber,
      message = m.message, deckCount = #m.deck, discardCount = #m.discard,
      discardTop = cardName(m.discard[#m.discard]),
      playerHand = cardNames(m.playerHand), aiHand = cardNames(m.aiHand),
      playerDead = chinEvaluate(m.playerHand), aiDead = chinEvaluate(m.aiHand),
      totals = { player = m.totals.player, ai = m.totals.ai },
      winner = m.winner }, m.screen
  end
  function m.autoStep()
    if m.screen == "title" then
      m.mode = MODES[m.modeIndex].id; m.showHint = (m.mode == "guided"); startGame(); return "start"
    elseif m.screen == "help" then m.screen = m.helpReturn; return "back"
    elseif m.screen == "gameover" then m.screen, m.phase = "title", "title"; return "title"
    elseif m.phase == "hand_over" then
      m.handNumber = m.handNumber + 1
      m.starter = (m.starter == "player") and "ai" or "player"
      startHand(); return "next_hand"
    elseif m.phase == "draw" then
      local top = m.discard[#m.discard]
      local h = {}
      for i, c in ipairs(m.playerHand) do h[i] = c end
      h[#h + 1] = top
      local _, withTop = chinBestDiscard(h)
      local card
      if top and withTop < chinEvaluate(m.playerHand) then card = table.remove(m.discard)
      else card = drawCard() end
      if not card then return nil end
      m.playerHand[#m.playerHand + 1] = card
      sortHand(m.playerHand)
      m.phase = "discard"
      return "draw"
    elseif m.phase == "discard" then
      local idx, dead = chinBestDiscard(m.playerHand)
      playerDiscard(idx, dead <= 5)
      return "discard"
    elseif m.phase == "confirm_close" then
      playerDiscard(m.pendingDiscard, true); m.pendingDiscard = nil; return "close"
    elseif m.phase == "ai" then
      m.timer = 0; tick(0.01); return "advance"
    end
    return nil
  end
  return m
end

-- ===========================================================================
-- POCHA (4 jugadores, pedir bazas; partida corta 1..6..1)
-- ===========================================================================
local POCHA_HELP = {
  "# Cómo se juega",
  "Tú contra 3 IA. Partida corta: manos de 1, 2, 3, 4, 5 y 6",
  "cartas, y vuelta bajando hasta 1 (11 manos).",
  "Cada mano se descubre una carta que marca el triunfo.",
  "# Pedir bazas",
  "Antes de jugar, cada uno pide cuántas bazas cree que",
  "hará (de 0 al número de cartas). El último en pedir no",
  "puede hacer que los pedidos sumen justo las bazas que",
  "hay: alguien tiene que fallar, esa es la gracia.",
  "Con cruceta izquierda/derecha ajustas tu pedido y con",
  "A lo confirmas. El pedido prohibido se marca y no vale.",
  "# Jugar",
  "Hay que asistir al palo de salida si se puede; si no,",
  "puedes fallar con triunfo o echar otra carta. Gana la",
  "baza el triunfo más fuerte o la carta más fuerte del palo.",
  "Fuerza: As > Tres > Rey > Caballo > Sota > 7 > 6 > 5 > 4 > 2.",
  "# Puntos",
  "Si aciertas tu pedido: 10 + 5 por cada baza hecha.",
  "Si fallas: -5 por cada baza de diferencia.",
  "Gana la partida quien más puntos sume al final.",
  "# Controles",
  "Cruceta: pedir / elegir carta.  A: confirmar / jugar.",
  "X: consejo.  Y: esta ayuda (B vuelve).",
}
local POCHA_SIZES = { 1, 2, 3, 4, 5, 6, 5, 4, 3, 2, 1 }
local function pochaEstimate(hand, trumpSuit)
  local est = 0
  for _, c in ipairs(hand) do
    if c.suit == trumpSuit then
      if STRENGTH[c.rank] >= 8 then est = est + 1
      elseif STRENGTH[c.rank] >= 6 then est = est + 0.6
      else est = est + 0.3 end
    elseif STRENGTH[c.rank] >= 9 then est = est + 0.8
    elseif STRENGTH[c.rank] == 8 then est = est + 0.4 end
  end
  return est
end
local function pochaLegal(hand, led)
  local legal, hasSuit = {}, false
  if led then
    for _, c in ipairs(hand) do if c.suit == led.suit then hasSuit = true end end
  end
  for i, c in ipairs(hand) do
    legal[i] = (not led) or (not hasSuit) or c.suit == led.suit
  end
  return legal
end

local function newPocha()
  local m = baseModule()
  m.players = {
    { name = "Tú", hand = {}, bid = nil, tricks = 0, score = 0, ai = false },
    { name = "IA 1", hand = {}, bid = nil, tricks = 0, score = 0, ai = true },
    { name = "IA 2", hand = {}, bid = nil, tricks = 0, score = 0, ai = true },
    { name = "IA 3", hand = {}, bid = nil, tricks = 0, score = 0, ai = true },
  }
  m.handIdx, m.dealer, m.trump, m.trumpSuit = 1, 4, nil, nil
  m.bidder, m.leader, m.current, m.trick = 1, 1, 1, {}
  m.wins, m.winner, m.summary, m.bidChoice = { player = 0, ai = 0 }, nil, {}, 0

  local function handSize() return POCHA_SIZES[m.handIdx] end
  local function forbiddenBid()
    -- solo para el último en pedir
    local asked, sum = 0, 0
    for _, pl in ipairs(m.players) do
      if pl.bid ~= nil then asked = asked + 1; sum = sum + pl.bid end
    end
    if asked == 3 then return handSize() - sum end
    return nil
  end
  local function startHand()
    local deck = newDeck()
    local n = handSize()
    for _, pl in ipairs(m.players) do pl.hand, pl.bid, pl.tricks = {}, nil, 0 end
    for _ = 1, n do
      for _, pl in ipairs(m.players) do pl.hand[#pl.hand + 1] = table.remove(deck) end
    end
    m.trump = table.remove(deck)
    m.trumpSuit = m.trump.suit
    sortHand(m.players[1].hand)
    m.trick = {}
    m.bidder = m.dealer % 4 + 1
    m.leader, m.current = m.bidder, m.bidder
    m.screen = "game"
    m.message = "Mano de " .. n .. (n == 1 and " carta" or " cartas")
      .. ". Triunfo: " .. SUITS[m.trumpSuit] .. ". A pedir bazas."
    BARAJAS.sfx("deal")
    m.phase, m.timer = "bid_ai", 0.7
    if m.bidder == 1 then
      m.phase = "bid_player"
      m.bidChoice = math.max(0, math.min(n, math.floor(pochaEstimate(m.players[1].hand, m.trumpSuit) + 0.5)))
    end
  end
  local function startGame()
    m.handIdx, m.dealer, m.winner = 1, 4, nil
    for _, pl in ipairs(m.players) do pl.score = 0 end
    startHand()
  end
  local function beginPlay()
    m.leader = m.dealer % 4 + 1 -- sale el primero que pidió
    m.current, m.trick = m.leader, {}
    local total = 0
    for _, pl in ipairs(m.players) do total = total + pl.bid end
    m.message = "Pedidos: suman " .. total .. " para " .. handSize()
      .. " bazas. Sale " .. m.players[m.leader].name .. "."
    if m.current == 1 then m.phase, m.cursor = "player", 1
    else m.phase, m.timer = "ai", 0.8 end
  end
  local function nextBidder()
    local asked = 0
    for _, pl in ipairs(m.players) do if pl.bid ~= nil then asked = asked + 1 end end
    if asked >= 4 then beginPlay(); return end
    m.bidder = m.bidder % 4 + 1
    if m.bidder == 1 then
      m.phase = "bid_player"
      local n = handSize()
      m.bidChoice = math.max(0, math.min(n, math.floor(pochaEstimate(m.players[1].hand, m.trumpSuit) + 0.5)))
      if m.bidChoice == forbiddenBid() then
        m.bidChoice = (m.bidChoice < n) and m.bidChoice + 1 or m.bidChoice - 1
      end
      m.message = m.message .. " Te toca pedir."
    else
      m.phase, m.timer = "bid_ai", 0.7
    end
  end
  local function aiBid()
    local pl = m.players[m.bidder]
    local n = handSize()
    local bid = math.max(0, math.min(n, math.floor(pochaEstimate(pl.hand, m.trumpSuit) + 0.5)))
    if bid == forbiddenBid() then bid = (bid < n) and bid + 1 or bid - 1 end
    pl.bid = bid
    m.message = pl.name .. " pide " .. bid .. "."
    BARAJAS.sfx("select")
    nextBidder()
  end
  local function playerBid()
    if m.bidChoice == forbiddenBid() then
      m.message = "Ese pedido no vale: haría que los pedidos sumaran justo las bazas."
      BARAJAS.sfx("select")
      return false
    end
    m.players[1].bid = m.bidChoice
    m.message = "Pides " .. m.bidChoice .. "."
    BARAJAS.sfx("play")
    nextBidder()
    return true
  end
  local function trickWinner()
    local best, bestWho = nil, nil
    for who, card in pairs(m.trick) do
      if not best then best, bestWho = card, who
      else
        local ledSuit = m.trick[m.leader].suit
        local function rank(c)
          if c.suit == m.trumpSuit then return 100 + STRENGTH[c.rank] end
          if c.suit == ledSuit then return STRENGTH[c.rank] end
          return 0
        end
        if rank(card) > rank(best) then best, bestWho = card, who end
      end
    end
    return bestWho
  end
  local function endHand()
    local lines = { "Mano de " .. handSize() .. (handSize() == 1 and " carta" or " cartas") .. " · triunfo " .. SUITS[m.trumpSuit] }
    for _, pl in ipairs(m.players) do
      local delta
      if pl.tricks == pl.bid then delta = 10 + 5 * pl.tricks
      else delta = -5 * math.abs(pl.tricks - pl.bid) end
      pl.score = pl.score + delta
      lines[#lines + 1] = pl.name .. ": pidió " .. pl.bid .. ", hizo " .. pl.tricks
        .. " (" .. (delta >= 0 and "+" or "") .. delta .. ") · total " .. pl.score
    end
    m.summary = lines
    if m.handIdx >= #POCHA_SIZES then
      local best, bestScore = 1, -math.huge
      for i, pl in ipairs(m.players) do
        if pl.score > bestScore then best, bestScore = i, pl.score end
      end
      m.winner = best
      if best == 1 then m.wins.player = m.wins.player + 1 else m.wins.ai = m.wins.ai + 1 end
      BARAJAS.sfx(best == 1 and "win" or "lose")
      m.phase, m.screen = "over", "gameover"
    else
      m.phase = "hand_over"
    end
  end
  local function resolveTrick()
    local winner = trickWinner()
    m.players[winner].tricks = m.players[winner].tricks + 1
    m.message = "Baza para " .. m.players[winner].name .. "."
    BARAJAS.sfx(winner == 1 and "win" or "lose")
    m.trick = {}
    if #m.players[1].hand == 0 then endHand(); return end
    m.leader, m.current = winner, winner
    if winner == 1 then
      m.phase, m.cursor = "player", 1
      m.message = m.message .. " Sales tú."
    else
      m.phase, m.timer = "ai", 0.8
    end
  end
  local function playCard(who, index)
    local pl = m.players[who]
    local card = table.remove(pl.hand, index)
    if not card then return false end
    m.trick[who] = card
    BARAJAS.sfx("play")
    local played = 0
    for _ in pairs(m.trick) do played = played + 1 end
    if played >= 4 then
      m.phase, m.timer = "trick", 1.2
      m.message = pl.name .. (who == 1 and " juegas " or " juega ") .. cardName(card) .. "."
    else
      m.current = m.current % 4 + 1
      if m.current == 1 then
        m.phase, m.cursor = "player", 1
        m.message = pl.name .. " juega " .. cardName(card) .. ". Tu turno."
      else
        m.phase, m.timer = "ai", 0.7
      end
    end
    return true
  end
  local function aiChoose(who)
    local pl = m.players[who]
    local led = m.trick[m.leader]
    local legal = pochaLegal(pl.hand, led)
    local needs = pl.tricks < pl.bid
    local best, bestCost = nil, math.huge
    for i, c in ipairs(pl.hand) do
      if legal[i] then
        local cost = STRENGTH[c.rank] + (c.suit == m.trumpSuit and 20 or 0)
        if led and needs then
          -- si puede ganar la baza de momento, que le salga barato
          local saved = m.trick[who]
          m.trick[who] = c
          local wins = trickWinner() == who
          m.trick[who] = saved
          if wins then cost = cost - 30 end
        end
        if not needs then cost = -cost end -- soltar lo fuerte si no quiere bazas
        if cost < bestCost then best, bestCost = i, cost end
      end
    end
    return best
  end
  local function tick(dt)
    if m.screen ~= "game" then return end
    if m.phase == "bid_ai" or m.phase == "ai" or m.phase == "trick" then
      m.timer = m.timer - dt
      if m.timer <= 0 then
        if m.phase == "bid_ai" then aiBid()
        elseif m.phase == "ai" then playCard(m.current, aiChoose(m.current))
        else resolveTrick() end
      end
    end
  end
  function m.load() m.screen, m.phase, m.modeIndex, m.helpScroll = "title", "title", 1, 0 end
  function m.update(dt)
    local p = BARAJAS.poll()
    if m.screen == "title" then if titleInput(m, p) == "start" then startGame() end
    elseif m.screen == "help" then helpInput(m, p, #POCHA_HELP)
    elseif m.screen == "gameover" then if gameOverInput(m, p) == "rematch" then startGame() end
    elseif m.screen == "game" then
      if p.y then openHelp(m)
      elseif p.x then m.showHint = not m.showHint; BARAJAS.sfx("select")
      elseif m.phase == "hand_over" then
        if p.a then
          m.handIdx = m.handIdx + 1
          m.dealer = m.dealer % 4 + 1
          startHand()
        end
      elseif m.phase == "bid_player" then
        if p.left then m.bidChoice = math.max(0, m.bidChoice - 1); BARAJAS.sfx("select")
        elseif p.right then m.bidChoice = math.min(handSize(), m.bidChoice + 1); BARAJAS.sfx("select")
        elseif p.a then playerBid() end
      elseif m.phase == "player" then
        moveCursor(m, p, #m.players[1].hand)
        if p.a and m.players[1].hand[m.cursor] then
          local led = m.trick[m.leader]
          if pochaLegal(m.players[1].hand, led)[m.cursor] then
            playCard(1, m.cursor)
          else
            m.message = "Hay que asistir al palo de salida."
            BARAJAS.sfx("select")
          end
        end
      end
      tick(dt)
    end
  end
  local function scoreLine()
    local parts = {}
    for _, pl in ipairs(m.players) do
      parts[#parts + 1] = pl.name .. " " .. pl.score
        .. (pl.bid ~= nil and (" (pide " .. pl.bid .. ", lleva " .. pl.tricks .. ")") or "")
    end
    return table.concat(parts, " · ")
  end
  function m.draw()
    if m.screen == "title" then
      drawTitle(m, "Pocha", "Pide tus bazas... y acierta, si puedes", {
        "Tú contra 3 IA, manos de 1 a 6 cartas y vuelta.",
        "Partidas: tú " .. m.wins.player .. " - IA " .. m.wins.ai,
      }); return
    elseif m.screen == "help" then drawHelp(m, "Pocha: ayuda", POCHA_HELP); return
    elseif m.screen == "gameover" then
      local lines = {}
      for i, line in ipairs(m.summary) do lines[i] = line end
      drawGameOver(m.winner == 1 and "¡Has ganado!" or ("Gana " .. m.players[m.winner].name), lines)
      return
    end
    background()
    text("Pocha · mano " .. m.handIdx .. "/11 (" .. handSize() .. " cartas)",
      16, 8, fonts().mid, "left", 300)
    text("Triunfo: " .. SUITS[m.trumpSuit or 1], 440, 8, fonts().mid, "right", 184)
    text(scoreLine(), 16, 44, fonts().small, "center", 608)
    if m.phase == "hand_over" then
      panel(90, 92, 460, 240)
      text("Fin de la mano", 0, 106, fonts().big, "center", BARAJAS.W)
      local y = 150
      for _, line in ipairs(m.summary) do
        text(line, 0, y, fonts().small, "center", BARAJAS.W); y = y + 28
      end
      text("A: siguiente mano", 0, 356, fonts().mid, "center", BARAJAS.W)
      return
    end
    -- rivales arriba/lados como dorsos con su pedido
    for i = 2, 4 do
      local pl = m.players[i]
      local x = 70 + (i - 2) * 190
      text(pl.name .. (pl.bid ~= nil and (" pide " .. pl.bid .. " · " .. pl.tricks) or " pide..."),
        x, 72, fonts().small, "center", 150)
      drawBacks(0, 0, 0, 0, 0)
      local n = #pl.hand
      if n > 0 then
        local gap = math.min(30, 140 / n)
        for k = 1, n do
          BARAJAS.drawCard(x + 75 - (n * gap) / 2 + (k - 1) * gap, 92, 28, 40, nil, false, false, false)
        end
      end
    end
    -- triunfo descubierto
    if m.trump then
      BARAJAS.drawCard(28, 150, 58, 82, m.trump, true, false, false)
      text("Triunfo", 16, 236, fonts().small, "center", 82)
    end
    -- baza en curso: 4 huecos
    for i = 1, 4 do
      local x = 150 + (i - 1) * 96
      local card = m.trick[i]
      if card then BARAJAS.drawCard(x, 150, 76, 104, card, true, false, false)
      else rect(x, 150, 76, 104, 1, 1, 1, 0.10) end
      text(m.players[i].name, x, 258, fonts().small, "center", 76)
    end
    text(m.message, 16, 286, fonts().small, "center", 608)
    if m.phase == "bid_player" then
      local forb = forbiddenBid()
      text("¿Cuántas bazas harás?  < " .. m.bidChoice .. " >"
        .. (forb ~= nil and ("   (no vale pedir " .. forb .. ")") or ""),
        0, 314, fonts().big, "center", BARAJAS.W)
      if m.showHint then
        text("Consejo: tu mano vale unas "
          .. string.format("%.1f", pochaEstimate(m.players[1].hand, m.trumpSuit)) .. " bazas.",
          0, 348, fonts().small, "center", BARAJAS.W)
      end
    elseif m.showHint and m.phase == "player" then
      local idx = aiChoose(1)
      if idx then
        text("Consejo: " .. cardName(m.players[1].hand[idx]) .. ".",
          16, 310, fonts().small, "center", 608)
      end
    end
    local led = m.trick[m.leader]
    local marked = (m.phase == "player") and pochaLegal(m.players[1].hand, led) or nil
    drawHand(m.players[1].hand, 356, 68, 96, 76, m.cursor, marked, m.phase == "player")
    text("Cruceta: pedir/elegir   A: confirmar/jugar   X: consejo   Y: ayuda",
      0, 462, fonts().small, "center", BARAJAS.W)
  end
  function m.getState()
    local bids, tricks, scores = {}, {}, {}
    for i, pl in ipairs(m.players) do
      bids[i], tricks[i], scores[i] = pl.bid, pl.tricks, pl.score
    end
    return { game = "pocha", phase = m.phase, handIdx = m.handIdx,
      handSize = handSize(), trumpSuit = m.trumpSuit, message = m.message,
      bids = bids, tricks = tricks, scores = scores, winner = m.winner,
      playerHand = cardNames(m.players[1].hand) }, m.screen
  end
  function m.autoStep()
    if m.screen == "title" then
      m.mode = MODES[m.modeIndex].id; m.showHint = (m.mode == "guided"); startGame(); return "start"
    elseif m.screen == "help" then m.screen = m.helpReturn; return "back"
    elseif m.screen == "gameover" then m.screen, m.phase = "title", "title"; return "title"
    elseif m.phase == "hand_over" then
      m.handIdx = m.handIdx + 1; m.dealer = m.dealer % 4 + 1; startHand(); return "next_hand"
    elseif m.phase == "bid_player" then
      if m.bidChoice == forbiddenBid() then
        m.bidChoice = (m.bidChoice < handSize()) and m.bidChoice + 1 or m.bidChoice - 1
      end
      playerBid(); return "bid"
    elseif m.phase == "player" then
      local idx = aiChoose(1)
      if idx and playCard(1, idx) then return "play" end
    elseif m.phase == "bid_ai" or m.phase == "ai" or m.phase == "trick" then
      m.timer = 0; tick(0.01); return "advance"
    end
    return nil
  end
  return m
end

-- ===========================================================================
-- BURRO (4 jugadores, juntar 4 iguales pasando carta; rondas a 3)
-- ===========================================================================
local BURRO_HELP = {
  "# Cómo se juega",
  "Tú contra 3 IA, 4 cartas cada uno. El objetivo es",
  "juntar las 4 cartas del mismo número (4 Reyes, 4 Ases...).",
  "# Pasar cartas",
  "Cada ronda todos pasan a la vez una carta al jugador",
  "de su izquierda: tú eliges cuál sueltas con la cruceta",
  "y A, y las IA eligen la suya sin ver la tuya.",
  "Quédate con las que se repiten y suelta las sueltas:",
  "abajo ves cuántas tienes de cada número en tu mano.",
  "Quien junte 4 iguales gana la ronda y suma un punto.",
  "Si en 40 pases nadie lo consigue, gana la ronda quien",
  "más iguales tenga (en empate, tú). Partida a 3 rondas.",
  "Adaptación para jugar solo: en mesa se pone la mano en",
  "el centro y el último en copiarse se lleva una letra;",
  "aquí es una carrera por rondas contra las tres IA.",
  "# Controles",
  "Cruceta: elegir carta a pasar.  A: pasarla.",
  "X: consejo.  Y: esta ayuda (B vuelve).",
}
local function burroCounts(hand)
  local counts = {}
  for _, c in ipairs(hand) do counts[c.rank] = (counts[c.rank] or 0) + 1 end
  return counts
end
local function burroBest(hand)
  local counts, best = burroCounts(hand), 0
  for _, n in pairs(counts) do if n > best then best = n end end
  return best
end
local function burroChoose(hand)
  -- soltar una carta que no sea del grupo mayor (con algo de azar)
  local counts = burroCounts(hand)
  local best = burroBest(hand)
  local options = {}
  for i, c in ipairs(hand) do
    if counts[c.rank] < best then options[#options + 1] = i end
  end
  if #options == 0 then options = { 1, 2, 3, 4 } end
  return options[rand(#options)]
end

local function newBurro()
  local m = baseModule()
  m.players = {
    { name = "Tú", hand = {}, rounds = 0, ai = false },
    { name = "IA 1", hand = {}, rounds = 0, ai = true },
    { name = "IA 2", hand = {}, rounds = 0, ai = true },
    { name = "IA 3", hand = {}, rounds = 0, ai = true },
  }
  m.round, m.passes, m.winner, m.summary = 1, 0, nil, {}
  m.wins = { player = 0, ai = 0 }
  m.lastPass = nil

  local function startRound()
    -- 4 números al azar, sus 4 palos: así siempre se puede completar
    local ranks = {}
    for _, r in ipairs(RANKS) do ranks[#ranks + 1] = r end
    for i = #ranks, 2, -1 do local j = rand(i); ranks[i], ranks[j] = ranks[j], ranks[i] end
    local deck = {}
    for k = 1, 4 do
      for suit = 1, 4 do deck[#deck + 1] = { suit = suit, rank = ranks[k] } end
    end
    for i = #deck, 2, -1 do local j = rand(i); deck[i], deck[j] = deck[j], deck[i] end
    for _, pl in ipairs(m.players) do pl.hand = {} end
    for i = 1, 16 do
      local pl = m.players[(i - 1) % 4 + 1]
      pl.hand[#pl.hand + 1] = deck[i]
    end
    sortHand(m.players[1].hand)
    m.passes, m.lastPass, m.cursor = 0, nil, 1
    m.phase, m.screen = "player", "game"
    m.message = "Ronda " .. m.round .. ": junta 4 iguales. Elige carta a pasar a tu izquierda."
    BARAJAS.sfx("deal")
    -- nadie puede salir ya con 4 iguales por el reparto rotativo, pero se comprueba
    for i, pl in ipairs(m.players) do
      if burroBest(pl.hand) == 4 then
        m.message = pl.name .. " sale ya con 4 iguales."
        m.phase = "round_over"
        m.summary = { pl.name .. " gana la ronda de salida." }
        pl.rounds = pl.rounds + 1
        break
      end
    end
  end
  local function startGame()
    m.round, m.winner = 1, nil
    for _, pl in ipairs(m.players) do pl.rounds = 0 end
    startRound()
  end
  local function endRound(winnerIdx, why)
    local pl = m.players[winnerIdx]
    pl.rounds = pl.rounds + 1
    m.summary = {
      why,
      "Rondas: tú " .. m.players[1].rounds .. " · IA 1: " .. m.players[2].rounds
        .. " · IA 2: " .. m.players[3].rounds .. " · IA 3: " .. m.players[4].rounds,
      "Pases en esta ronda: " .. m.passes,
    }
    BARAJAS.sfx(winnerIdx == 1 and "win" or "lose")
    if pl.rounds >= 3 then
      m.winner = winnerIdx
      if winnerIdx == 1 then m.wins.player = m.wins.player + 1 else m.wins.ai = m.wins.ai + 1 end
      m.phase, m.screen = "over", "gameover"
    else
      m.phase = "round_over"
    end
  end
  local function passRound(playerIndex)
    -- elección simultánea: se decide todo antes de mover ninguna carta
    local chosen = { playerIndex,
      burroChoose(m.players[2].hand), burroChoose(m.players[3].hand), burroChoose(m.players[4].hand) }
    local moving = {}
    for i = 1, 4 do moving[i] = table.remove(m.players[i].hand, chosen[i]) end
    for i = 1, 4 do
      local dest = i % 4 + 1 -- a la izquierda
      m.players[dest].hand[#m.players[dest].hand + 1] = moving[i]
    end
    sortHand(m.players[1].hand)
    m.passes = m.passes + 1
    m.cursor = 1
    m.lastPass = moving
    BARAJAS.sfx("play")
    m.message = "Pase " .. m.passes .. ": sueltas " .. cardName(moving[1])
      .. " y te llega " .. cardName(moving[4]) .. "."
    for i, pl in ipairs(m.players) do
      if burroBest(pl.hand) == 4 then
        local rank
        for r, n in pairs(burroCounts(pl.hand)) do if n == 4 then rank = r end end
        endRound(i, pl.name .. (i == 1 and " juntas " or " junta ")
          .. "4 de " .. rankName(rank) .. ": ¡burro evitado!")
        return true
      end
    end
    if m.passes >= 40 then
      local bestIdx, best = 1, burroBest(m.players[1].hand)
      for i = 2, 4 do
        local b = burroBest(m.players[i].hand)
        if b > best then best, bestIdx = b, i end
      end
      endRound(bestIdx, "40 pases sin completar: gana quien más iguales tiene ("
        .. best .. "), " .. m.players[bestIdx].name .. ".")
      return true
    end
    return true
  end
  function m.load() m.screen, m.phase, m.modeIndex, m.helpScroll = "title", "title", 1, 0 end
  function m.update(dt)
    local p = BARAJAS.poll()
    if m.screen == "title" then if titleInput(m, p) == "start" then startGame() end
    elseif m.screen == "help" then helpInput(m, p, #BURRO_HELP)
    elseif m.screen == "gameover" then if gameOverInput(m, p) == "rematch" then startGame() end
    elseif m.screen == "game" then
      if p.y then openHelp(m)
      elseif p.x then m.showHint = not m.showHint; BARAJAS.sfx("select")
      elseif m.phase == "round_over" then
        if p.a then m.round = m.round + 1; startRound() end
      elseif m.phase == "player" then
        moveCursor(m, p, #m.players[1].hand)
        if p.a and m.players[1].hand[m.cursor] then passRound(m.cursor) end
      end
    end
  end
  function m.draw()
    if m.screen == "title" then
      drawTitle(m, "Burro", "Junta 4 iguales pasando cartas a la izquierda", {
        "Tú contra 3 IA, rondas rápidas; partida a 3 rondas.",
        "Partidas: tú " .. m.wins.player .. " - IA " .. m.wins.ai,
      }); return
    elseif m.screen == "help" then drawHelp(m, "Burro: ayuda", BURRO_HELP); return
    elseif m.screen == "gameover" then
      local lines = {}
      for i, line in ipairs(m.summary) do lines[i] = line end
      drawGameOver(m.winner == 1 and "¡Has ganado!" or ("Gana " .. m.players[m.winner].name), lines)
      return
    end
    background()
    text("Burro · ronda " .. m.round .. " · pase " .. m.passes,
      16, 8, fonts().mid, "left", 300)
    text("Rondas: tú " .. m.players[1].rounds .. " · IA1 " .. m.players[2].rounds
      .. " · IA2 " .. m.players[3].rounds .. " · IA3 " .. m.players[4].rounds,
      320, 8, fonts().mid, "right", 304)
    for i = 2, 4 do
      local pl = m.players[i]
      local x = 70 + (i - 2) * 190
      text(pl.name,
        x, 48, fonts().small, "center", 170)
      for k = 1, #pl.hand do
        BARAJAS.drawCard(x + 15 + (k - 1) * 36, 72, 32, 46, nil, false, false, false)
      end
    end
    if m.phase == "round_over" then
      panel(90, 140, 460, 190)
      text("Fin de la ronda " .. m.round, 0, 154, fonts().big, "center", BARAJAS.W)
      local y = 198
      for _, line in ipairs(m.summary) do
        text(line, 0, y, fonts().small, "center", BARAJAS.W); y = y + 28
      end
      -- manos al descubierto
      for i = 1, 4 do
        local x = 40 + (i - 1) * 150
        text(m.players[i].name, x, 282, fonts().small, "center", 140)
        for k, card in ipairs(m.players[i].hand) do
          BARAJAS.drawCard(x + (k - 1) * 36, 304, 32, 46, card, true, false, false)
        end
      end
      text("A: siguiente ronda", 0, 372, fonts().mid, "center", BARAJAS.W)
      drawHand(m.players[1].hand, 404, 44, 60, 48, 0, nil, false)
      return
    end
    text(m.message, 16, 140, fonts().mid, "center", 608)
    local counts = burroCounts(m.players[1].hand)
    local parts = {}
    for _, c in ipairs(m.players[1].hand) do
      local label = rankName(c.rank) .. " x" .. counts[c.rank]
      local seen = false
      for _, q in ipairs(parts) do if q == label then seen = true end end
      if not seen then parts[#parts + 1] = label end
    end
    text("Tu mano: " .. table.concat(parts, " · "), 0, 176, fonts().mid, "center", BARAJAS.W)
    local hintIdx = nil
    if m.showHint then
      hintIdx = burroChoose(m.players[1].hand)
      text("Consejo: suelta " .. cardName(m.players[1].hand[hintIdx])
        .. ", que no es de tu grupo mayor.", 16, 206, fonts().small, "center", 608)
    end
    local marked = {}
    for i, c in ipairs(m.players[1].hand) do
      if counts[c.rank] == burroBest(m.players[1].hand) and counts[c.rank] > 1 then marked[i] = true end
    end
    if hintIdx then marked[hintIdx] = true end
    drawHand(m.players[1].hand, 250, 84, 116, 96, m.cursor, marked, true)
    text("Marcadas = tu grupo mayor   Cruceta: elegir   A: pasar a la izquierda",
      0, 386, fonts().small, "center", BARAJAS.W)
    text("X: consejo   Y: ayuda   (todos pasan a la vez)", 0, 410, fonts().small, "center", BARAJAS.W)
  end
  function m.getState()
    local rounds, bests = {}, {}
    for i, pl in ipairs(m.players) do rounds[i], bests[i] = pl.rounds, burroBest(pl.hand) end
    return { game = "burro", phase = m.phase, round = m.round, passes = m.passes,
      message = m.message, rounds = rounds, bests = bests, winner = m.winner,
      playerHand = cardNames(m.players[1].hand) }, m.screen
  end
  function m.autoStep()
    if m.screen == "title" then
      m.mode = MODES[m.modeIndex].id; m.showHint = (m.mode == "guided"); startGame(); return "start"
    elseif m.screen == "help" then m.screen = m.helpReturn; return "back"
    elseif m.screen == "gameover" then m.screen, m.phase = "title", "title"; return "title"
    elseif m.phase == "round_over" then
      m.round = m.round + 1; startRound(); return "next_round"
    elseif m.phase == "player" then
      passRound(burroChoose(m.players[1].hand)); return "pass"
    end
    return nil
  end
  return m
end

return {
  tute = newTute(),
  chinchon = newChinchon(),
  pocha = newPocha(),
  burro = newBurro(),
}

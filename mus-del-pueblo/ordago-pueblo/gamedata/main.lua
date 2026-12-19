-- Mus del pueblo para PortMaster (LÖVE 11.5) — juego propio de Smok, v1.
-- Homenaje inspirado en el mus pueblerino de los 90: sin código ni assets de Órdago (1991).
-- Mus español a 8 reyes: los 3 cuentan como reyes y los 2 como ases.
-- 4 jugadores: tú + compañero IA contra dos rivales IA. Tanteo a 40.
-- Controles: una sola fuente, botones crudos H700 corregidos en consola (A=4 B=5 Y=6 X=7
-- Select=10 Start=11) + cruceta por hat/ejes. Select+Start sale.
-- Sin shaders y sin audio: nada que la Mali o el firmware puedan rechazar.

local W, H = 640, 480
local SUITS = { "Oros", "Copas", "Espadas", "Bastos" }
local RANKS = { 1, 2, 3, 4, 5, 6, 7, 10, 11, 12 }
local NAMES = { "Tú", "Rival der", "Compañero", "Rival izq" }
local CHARS={
 {name="Don Prudencio",role="el alcalde",skill=0.04,bluff=0.02,phrase="¡Orden en la mesa!"},
 {name="Don Anselmo",role="el cura",skill=0.02,bluff=0.00,phrase="Paciencia, hijos."},
 {name="Carmen",role="la tabernera",skill=0.06,bluff=0.05,phrase="Aquí mando yo."},
 {name="Paco",role="el herrero",skill=0.00,bluff=0.03,phrase="A martillazos."},
 {name="Lucía",role="la maestra",skill=0.08,bluff=0.01,phrase="Todo calculado."},
 {name="Tomás",role="el pastor",skill=-0.02,bluff=0.06,phrase="El campo enseña."},
 {name="Roque",role="el alguacil",skill=0.03,bluff=0.04,phrase="Sin trampas, ¿eh?"},
 {name="Remedios",role="la viuda",skill=0.05,bluff=0.08,phrase="Ay, qué inocentes."},
}
local partnerSel=3; local MATCH=nil; local tourneyNames={"Torneo de Fiestas","Torneo del Frontón","Torneo de la Plaza","Torneo del Hogar"}
local MODES={
 {id="torneo",name="Torneo del pueblo",desc="Semifinal y final · a 3 juegos",target=40,kings=8,mus=true,games=3,tournament=true},
 {id="partida3",name="Partida a 3 juegos",desc="Elige compañero · gana 2",target=40,kings=8,mus=true,games=3},
 {id="partida5",name="Partida a 5 juegos",desc="Elige compañero · gana 3",target=40,kings=8,mus=true,games=5},
 {id="aprende",name="Aprende jugando",desc="Guiado y con señas explicadas · a 30",target=30,kings=8,mus=true,games=1,guide=true},
}
local mode=MODES[1]; local TARGET=30; local modeSel=1; local tutPage=1
local DIFFS={{name="Fácil",call=0.58,bet=0.85,bluff=0.01},{name="Normal",call=0.42,bet=0.72,bluff=0.04},{name="Pro",call=0.34,bet=0.64,bluff=0.09}}
local diff=DIFFS[2]; local diffSel=2
-- Barajas dibujadas por codigo (sin assets de terceros): clasica espanola
-- con orla y figuras, minimalista y oscura. La eleccion se guarda.
local DECKS={
 {id="clasica",name="Clásica española",desc="Orla, figuras y palos tradicionales"},
 {id="minimal",name="Minimalista",desc="Limpia, palo grande y sin adornos"},
 {id="oscura",name="Oscura",desc="Fondo oscuro, dorados y rojos"},
}
local deckSel=1; local deck=DECKS[1]
local function saveDeck() pcall(function() love.filesystem.write("ordago-pueblo-baraja.txt", deck.id) end) end
local function loadDeck()
  local ok,data=pcall(function() return love.filesystem.read("ordago-pueblo-baraja.txt") end)
  if ok and data then for i,d in ipairs(DECKS) do if d.id==data:gsub("%s","") then deckSel=i; deck=d end end end
end

local fonts = {}
local startLance
local G = nil -- estado de partida
local screen = "title" -- title | help | game | tanteo | gameover
local helpFrom = "title"

local function teamOf(p) return (p % 2 == 1) and 1 or 2 end
local function effRank(c) if c.rank==3 and mode.kings==8 then return 12 elseif c.rank==2 then return 1 else return c.rank end end
local function juegoVal(c) local e = effRank(c); if e >= 10 then return 10 else return e end end
local function rankLabel(c)
  if c.rank == 1 then return "1" elseif c.rank == 10 then return "S"
  elseif c.rank == 11 then return "C" elseif c.rank == 12 then return "R"
  else return tostring(c.rank) end
end
local function cardName(c) return rankLabel(c) .. " de " .. SUITS[c.suit] end

-- Evaluación de una mano de 4 cartas -------------------------------------
local function evalHand(hand)
  local effs, sum = {}, 0
  for i, c in ipairs(hand) do effs[i] = effRank(c); sum = sum + juegoVal(c) end
  local desc, asc = {}, {}
  for i, e in ipairs(effs) do desc[i] = e; asc[i] = e end
  table.sort(desc, function(a, b) return a > b end)
  table.sort(asc)
  local counts = {}
  for _, e in ipairs(effs) do counts[e] = (counts[e] or 0) + 1 end
  local pairsList = {}
  for e, n in pairs(counts) do if n >= 2 then pairsList[#pairsList + 1] = { rank = e, n = n } end end
  table.sort(pairsList, function(a, b) return a.rank > b.rank end)
  local pares = nil
  if #pairsList == 2 or (pairsList[1] and pairsList[1].n == 4) then
    pares = { kind = "Duples", pts = 3, key = { 3, pairsList[1].rank, pairsList[2] and pairsList[2].rank or pairsList[1].rank } }
  elseif pairsList[1] and pairsList[1].n == 3 then
    pares = { kind = "Medias", pts = 2, key = { 2, pairsList[1].rank, 0 } }
  elseif pairsList[1] then
    pares = { kind = "Pareja", pts = 1, key = { 1, pairsList[1].rank, 0 } }
  end
  local juegoRank = ({ [31] = 8, [32] = 7, [40] = 6, [37] = 5, [36] = 4, [35] = 3, [34] = 2, [33] = 1 })[sum]
  local reyes, ases = 0, 0
  for _, e in ipairs(effs) do if e == 12 then reyes = reyes + 1 elseif e == 1 then ases = ases + 1 end end
  return { desc = desc, asc = asc, pares = pares, sum = sum,
           juego = juegoRank ~= nil, juegoRank = juegoRank or 0,
           juegoPts = (sum == 31) and 3 or 2, reyes = reyes, ases = ases }
end

local function cmpKey(a, b) -- 1 si a>b, -1 si a<b, 0 empate
  for i = 1, math.max(#a, #b) do
    local x, y = a[i] or 0, b[i] or 0
    if x ~= y then return x > y and 1 or -1 end
  end
  return 0
end

-- Clave de comparación de un jugador en un lance (mayor = mejor)
local function lanceKey(ev, kind)
  if kind == "grande" then return ev.desc
  elseif kind == "chica" then local k = {}; for i, e in ipairs(ev.asc) do k[i] = -e end; return k
  elseif kind == "pares" then return ev.pares and ev.pares.key or { 0, 0, 0 }
  elseif kind == "juego" then return { ev.juegoRank }
  else return { ev.sum } end -- punto
end

-- Ganador de un lance entre equipos; empate: gana el equipo de la mano.
local function lanceWinner(kind)
  local best = {}
  for p = 1, 4 do
    local ev = evalHand(G.hands[p])
    local k = lanceKey(ev, kind)
    local t = teamOf(p)
    if not best[t] or cmpKey(k, best[t].key) > 0 then best[t] = { key = k, player = p, ev = ev } end
  end
  local c = cmpKey(best[1].key, best[2].key)
  if c > 0 then return 1, best elseif c < 0 then return 2, best
  else return teamOf(G.mano), best end
end

local function extraPts(kind, best, t)
  if kind == "pares" then return best[t].ev.pares and best[t].ev.pares.pts or 0
  elseif kind == "juego" then return best[t].ev.juegoPts
  else return 0 end
end

-- Fuerza IA 0..1 por lance (heurística, sin señas ni memoria) -------------
local function strength(p, kind)
  local ev = evalHand(G.hands[p])
  if kind == "grande" then
    return math.min(1, ev.reyes * 0.30 + (ev.desc[2] >= 11 and 0.15 or 0) + (ev.desc[1] == 11 and 0.25 or 0) + (ev.desc[1] == 10 and 0.15 or 0))
  elseif kind == "chica" then
    return math.min(1, ev.ases * 0.32 + (ev.asc[2] <= 4 and 0.12 or 0) + (ev.asc[1] == 4 and 0.18 or 0))
  elseif kind == "pares" then
    if not ev.pares then return 0 end
    return math.min(1, 0.35 + ev.pares.pts * 0.18 + (ev.pares.key[2] == 12 and 0.15 or 0))
  elseif kind == "juego" then
    if ev.juego then return 0.55 + ev.juegoRank * 0.055 end
    return ev.sum / 30 * 0.55
  else return ev.sum / 30 * 0.8 end
end

local function signFor(p)
 local ev=evalHand(G.hands[p])
 if ev.sum==31 then return {gesture="guiña un ojo",meaning="31",power=0.35,kind="juego"}
 elseif ev.juego then return {gesture="lanza un beso al aire",meaning="juego",power=0.25,kind="juego"}
 elseif ev.pares and ev.pares.kind=="Duples" then return {gesture="levanta las cejas",meaning="duples",power=0.30,kind="pares"}
 elseif ev.pares and ev.pares.kind=="Medias" then return {gesture="tuerce la boca",meaning="medias",power=0.20,kind="pares"}
 elseif ev.reyes>=2 then return {gesture="se muerde el labio",meaning=ev.reyes.." reyes",power=0.22,kind="grande"}
 elseif ev.ases>=2 then return {gesture="saca la lengua",meaning=ev.ases.." ases",power=0.22,kind="chica"}
 elseif ev.sum>=29 then return {gesture="levanta los hombros",meaning=ev.sum.." al punto",power=0.15,kind="punto"}
 else return {gesture="cierra los ojos",meaning="ciego",power=-0.10,kind=nil} end
end
local function teamSignBonus(p,kind)
 if not G.signs then return 0 end
 local partner=(p+1)%4+1; local sg=G.signs[partner]
 if sg and (sg.kind==kind or (kind=="juego" and sg.kind=="punto")) then return sg.power end
 return 0
end
local function aiWantsMus(p)
  local ev = evalHand(G.hands[p])
  if ev.sum == 31 or ev.sum == 32 then return false end
  if ev.pares and ev.pares.pts >= 3 then return false end
  if ev.pares and ev.pares.pts == 2 and ev.pares.key[2] == 12 then return false end
  if ev.reyes >= 3 then return false end
  if ev.reyes == 2 and ev.juego then return false end
  if ev.reyes == 2 and ev.ases >= 1 and math.random() < 0.5 then return false end
  return true
end

local function aiDiscards(p)
  local ev = evalHand(G.hands[p])
  local pairRanks = {}
  if ev.pares then
    local counts = {}
    for _, c in ipairs(G.hands[p]) do local e = effRank(c); counts[e] = (counts[e] or 0) + 1 end
    for e, n in pairs(counts) do if n >= 2 then pairRanks[e] = true end end
  end
  local out = {}
  for i, c in ipairs(G.hands[p]) do
    local e = effRank(c)
    local keep = (e == 12) or pairRanks[e] or (e == 1) or (ev.juego and juegoVal(c) == 10)
      or (e >= 10 and ev.sum >= 26)
    if not keep then out[#out + 1] = i end
  end
  if #out == 0 then -- descarta la peor carta que no sea rey
    local worst, wi = 99, 1
    for i, c in ipairs(G.hands[p]) do local e = effRank(c); if e ~= 12 and e < worst then worst, wi = e, i end end
    out = { wi }
  end
  return out
end

-- Estado y flujo -----------------------------------------------------------
local function log(msg)
  G.log[#G.log + 1] = msg
  while #G.log > 6 do table.remove(G.log, 1) end
  print("[ordago-pueblo]", msg)
end

local function newDeck()
  local d = {}
  for s = 1, 4 do for _, r in ipairs(RANKS) do d[#d + 1] = { suit = s, rank = r } end end
  for i = #d, 2, -1 do local j = math.random(i); d[i], d[j] = d[j], d[i] end
  return d
end

local function sortHand(p)
  table.sort(G.hands[p], function(a, b)
    local ea, eb = effRank(a), effRank(b)
    if ea ~= eb then return ea > eb end
    return a.suit < b.suit
  end)
end

local function dealHand()
  G.deck = newDeck(); G.discardPile = {}; G.hands = { {}, {}, {}, {} }
  for _ = 1, 4 do for p = 1, 4 do G.hands[p][#G.hands[p] + 1] = table.remove(G.deck) end end
  for p = 1, 4 do sortHand(p) end
  G.mano = G.dealer % 4 + 1
  G.results = {}; G.musRound = 1
  G.phase = mode.mus and "mus" or "lance"; G.turnOrder = {}
  for i = 0, 3 do G.turnOrder[#G.turnOrder + 1] = (G.mano + i - 1) % 4 + 1 end
  G.turnPos = 1; G.musVotes = {}
  G.current = G.turnOrder[1]
  G.aiTimer = 0.8
  log("Mano nueva. Reparte " .. NAMES[G.dealer] .. ", mano " .. NAMES[G.mano] .. ".")
  if mode.mus then log("¿Mus? Habla " .. NAMES[G.current] .. ".") else startLance(1) end
end

local function assignChars(partner,rivals)
 MATCH.chars={[1]=nil,[2]=rivals[1],[3]=partner,[4]=rivals[2]}
 NAMES={"Tú",rivals[1].name,partner.name,rivals[2].name}
end
local function randomRivals(exclude)
 local pool={}; for _,c in ipairs(CHARS) do if c~=exclude then pool[#pool+1]=c end end
 local a=table.remove(pool,math.random(#pool)); local b=table.remove(pool,math.random(#pool)); return {a,b}
end
local newGame
local function startMatch(m,partner)
 mode=m; TARGET=m.target
 MATCH={games={0,0},needed=math.floor(m.games/2)+1,stage=m.tournament and "Semifinal" or "Partida",tourney=tourneyNames[math.random(#tourneyNames)],partner=partner}
 assignChars(partner,randomRivals(partner))
 if m.tournament then screen="bracket" else newGame(m) end
end
newGame = function(m)
  if m then mode=m; TARGET=m.target end
  G = { scores = { 0, 0 }, dealer = math.random(4), log = {}, handNo = 0,
        fast = G and G.fast or false, autoHuman = G and G.autoHuman or false, mode=mode }
  G.handNo = 1
  dealHand()
  screen = "game"
end

local function drawCards(p, idxs)
  table.sort(idxs, function(a, b) return a > b end)
  for _, i in ipairs(idxs) do
    G.discardPile[#G.discardPile + 1] = table.remove(G.hands[p], i)
  end
  for _ = 1, #idxs do
    if #G.deck == 0 then -- baraja los descartes
      G.deck = G.discardPile; G.discardPile = {}
      for i = #G.deck, 2, -1 do local j = math.random(i); G.deck[i], G.deck[j] = G.deck[j], G.deck[i] end
      log("Se barajan los descartes.")
    end
    G.hands[p][#G.hands[p] + 1] = table.remove(G.deck)
  end
  sortHand(p)
end

local LANCES = { "grande", "chica", "pares", "juego" }
local LANCE_NAME = { grande = "Grande", chica = "Chica", pares = "Pares", juego = "Juego", punto = "Punto" }

local closeLance, nextLanceOrTanteo, applyTanteo

local function eligiblePlayers(kind)
  local list = {}
  for _, p in ipairs(G.turnOrder) do
    local ev = evalHand(G.hands[p])
    if kind == "pares" then if ev.pares then list[#list + 1] = p end
    elseif kind == "juego" then if ev.juego then list[#list + 1] = p end
    else list[#list + 1] = p end
  end
  return list
end

startLance = function(idx)
  if idx==1 then G.signs={}; for p=1,4 do G.signs[p]=signFor(p) end
    log(NAMES[3].." te hace una seña: "..G.signs[3].gesture..(mode.guide and (" ("..G.signs[3].meaning..").") or "."))
  end
  G.lanceIdx = idx
  local kind = LANCES[idx]
  if kind == "juego" then
    local any = false
    for p = 1, 4 do if evalHand(G.hands[p]).juego then any = true end end
    if not any then kind = "punto" end
  end
  G.kind = kind
  G.phase = "lance"
  G.pending = nil; G.passCount = 0
  G.speakers = eligiblePlayers(kind)
  G.speakPos = 1
  if kind == "pares" then
    local teams = {}
    for _, p in ipairs(G.speakers) do teams[teamOf(p)] = true end
    if not teams[1] and not teams[2] then
      G.results[#G.results + 1] = { label = "Pares", team = nil, points = 0, desc = "Nadie tiene pares." }
      log("Pares: nadie tiene pares.")
      return nextLanceOrTanteo()
    elseif not (teams[1] and teams[2]) then
      local t = teams[1] and 1 or 2
      local _, best = lanceWinner("pares")
      local pts = extraPts("pares", best, t)
      G.results[#G.results + 1] = { label = "Pares", team = t, points = pts,
        desc = "Solo " .. (t == 1 and "vosotros" or "ellos") .. ": " .. best[t].ev.pares.kind .. " (" .. pts .. ")." }
      log("Pares: solo un equipo, " .. pts .. " al tanteo.")
      return nextLanceOrTanteo()
    end
  end
  if kind == "juego" then
    local teams = {}
    for _, p in ipairs(G.speakers) do teams[teamOf(p)] = true end
    if not (teams[1] and teams[2]) then
      local t = teams[1] and 1 or 2
      local _, best = lanceWinner("juego")
      local pts = extraPts("juego", best, t)
      G.results[#G.results + 1] = { label = "Juego", team = t, points = pts,
        desc = "Solo " .. (t == 1 and "vosotros" or "ellos") .. " con juego " .. best[t].ev.sum .. " (" .. pts .. ")." }
      log("Juego: solo un equipo, " .. pts .. " al tanteo.")
      return nextLanceOrTanteo()
    end
  end
  -- Anuncio de pares/juego como en la mesa
  if kind == "pares" or kind == "juego" then
    for _, p in ipairs(G.turnOrder) do
      local ev = evalHand(G.hands[p])
      if kind == "pares" then log(NAMES[p] .. ": " .. (ev.pares and ev.pares.kind or "sin pares") .. ".")
      else log(NAMES[p] .. ": " .. (ev.juego and "juego" or "no") .. ".") end
    end
  end
  G.current = G.speakers[1]
  G.menuSel = 1; G.betAmount = 2
  G.aiTimer = 0.9
  log(LANCE_NAME[kind] .. ": habla " .. NAMES[G.current] .. ".")
end

nextLanceOrTanteo = function()
  if G.lanceIdx < 4 then startLance(G.lanceIdx + 1)
  else applyTanteo() end
end

closeLance = function(mode, betTeam, payout)
  local kind = G.kind
  local winner, best = lanceWinner(kind)
  local label, pts, desc
  if mode == "noquiero" then
    winner = betTeam
    pts = payout + extraPts(kind, best, winner)
    label = LANCE_NAME[kind]
    desc = "No querido: " .. payout .. (extraPts(kind, best, winner) > 0 and (" + " .. extraPts(kind, best, winner)) or "") .. " para " .. (winner == 1 and "vosotros" or "ellos") .. "."
  elseif mode == "quiero" then
    pts = G.pending.amount + extraPts(kind, best, winner)
    label = LANCE_NAME[kind]
    desc = "Envido de " .. G.pending.amount .. " querido: gana " .. NAMES[best[winner].player] .. " (" .. pts .. ")."
  else -- todos paso
    if kind == "pares" then pts = extraPts(kind, best, winner)
    elseif kind == "juego" then pts = extraPts(kind, best, winner)
    else pts = 1 end
    label = LANCE_NAME[kind]
    desc = "En paso: gana " .. NAMES[best[winner].player] .. " (" .. pts .. ")."
  end
  G.results[#G.results + 1] = { label = label, team = winner, points = pts, desc = desc }
  log(label .. ": " .. desc)
  G.pending = nil
  nextLanceOrTanteo()
end

applyTanteo = function()
  G.phase = "tanteo"
  G.applied = {}
  for _, r in ipairs(G.results) do
    if G.scores[1] >= TARGET or G.scores[2] >= TARGET then break end
    if r.team and r.points > 0 then G.scores[r.team] = G.scores[r.team] + r.points end
    G.applied[#G.applied + 1] = r
  end
  screen = "tanteo"
  G.aiTimer = 0.7
  log("Tanteo: Nosotros " .. G.scores[1] .. " - Ellos " .. G.scores[2] .. ".")
end

local function gameOver(winnerTeam)
  G.winner = winnerTeam
  G.scores[winnerTeam] = math.max(G.scores[winnerTeam], TARGET)
  if MATCH then MATCH.games[winnerTeam]=MATCH.games[winnerTeam]+1 end
  log("Juego para "..(winnerTeam==1 and "vosotros" or "ellos")..".")
  if MATCH and mode.tournament and MATCH.stage=="Semifinal" and winnerTeam==1 and MATCH.games[1]>=MATCH.needed then
    MATCH.stage="Final"; assignChars(MATCH.partner,randomRivals(MATCH.partner)); screen="bracket"; return
  end
  if MATCH and MATCH.games[1]<MATCH.needed and MATCH.games[2]<MATCH.needed then screen="between"
  else screen="gameover" end
end

-- Acciones de apuesta -------------------------------------------------------
local function respondersFor(team)
  local list = {}
  for _, p in ipairs(G.speakers) do if teamOf(p) ~= team then list[#list + 1] = p end end
  -- orden desde el siguiente al que envida
  table.sort(list, function(a, b)
    local da = (a - G.current) % 4; local db = (b - G.current) % 4
    return da < db
  end)
  return list
end

local function doBetAction(p, action, amount)
  local t = teamOf(p)
  if action == "paso" then
    log(NAMES[p] .. ": paso.")
    G.passCount = G.passCount + 1
    if G.passCount >= #G.speakers then return closeLance("paso") end
    G.speakPos = G.speakPos + 1
    G.current = G.speakers[G.speakPos]
  elseif action == "envido" or action == "ordago" then
    local prev = G.pending and G.pending.amount or 0
    G.pending = { amount = amount or 0, team = t, ordago = action == "ordago", prev = prev, by = p }
    if action == "ordago" then log(NAMES[p] .. ": ¡ÓRDAGO!")
    else log(NAMES[p] .. ": envido " .. amount .. ".") end
    G.responders = respondersFor(t)
    G.respPos = 1
    G.current = G.responders[1]
    G.betAmount = (G.pending.amount or 0) + 2
  elseif action == "quiero" then
    log(NAMES[p] .. ": quiero.")
    if G.pending.ordago then
      local winner = lanceWinner(G.kind)
      log("Órdago querido en " .. LANCE_NAME[G.kind] .. ".")
      return gameOver(winner)
    end
    return closeLance("quiero")
  elseif action == "noquiero" then
    log(NAMES[p] .. ": no quiero.")
    if G.respPos < #G.responders then
      G.respPos = G.respPos + 1
      G.current = G.responders[G.respPos]
      log("Habla " .. NAMES[G.current] .. ".")
    else
      local payout = math.max(1, G.pending.prev or 0)
      return closeLance("noquiero", G.pending.team, payout)
    end
  end
  G.menuSel = 1
  if G.current == 1 and not G.autoHuman then G.betAmount = G.pending and (G.pending.amount + 2) or 2 end
  G.aiTimer = G.fast and 0.05 or 0.9
end

local function aiBetDecision(p)
  local s = math.max(0,math.min(1,strength(p, G.kind)+teamSignBonus(p,G.kind)+((MATCH and MATCH.chars[p] and MATCH.chars[p].skill) or 0)))
  local need = TARGET - math.max(G.scores[1], G.scores[2])
  if G.pending then
    local bet = G.pending.ordago and 40 or G.pending.amount
    if G.pending.ordago then
      if s > 0.92 then return "quiero" else return "noquiero" end
    end
    if s > 0.90 and bet < 6 then return "envido", bet + 2 end
    if s > diff.call + bet * 0.025 then return "quiero" end
    return "noquiero"
  else
    if s > 0.97 and need <= 6 and math.random() < 0.5 then return "ordago" end
    if s > diff.bet or (s > diff.bet-0.17 and math.random() < 0.45) or math.random() < diff.bluff+((MATCH and MATCH.chars[p] and MATCH.chars[p].bluff) or 0) then
      return "envido", 2 + (s > 0.92 and 2 or (s > 0.82 and 1 or 0))
    end
    return "paso"
  end
end

-- Mus / descarte -------------------------------------------------------------
local function afterMusVote()
  for _, v in pairs(G.musVotes) do
    if not v then
      log("Se corta el mus. A jugar.")
      return startLance(1)
    end
  end
  G.phase = "discard"
  G.discardPos = 1 -- índice en turnOrder
  G.marks = {}
  G.cursor = 1
  G.current = G.turnOrder[1]
  G.aiTimer = 0.8
  log("Mus: a descartar (ronda " .. G.musRound .. ").")
end

local function musVote(p, wants)
  G.musVotes[p] = wants
  log(NAMES[p] .. ": " .. (wants and "mus." or "no hay mus (corta)."))
  if not wants then return afterMusVote() end
  G.turnPos = G.turnPos + 1
  if G.turnPos > 4 then return afterMusVote() end
  G.current = G.turnOrder[G.turnPos]
  G.aiTimer = G.fast and 0.05 or 0.8
end

local function afterDiscard(p, idxs)
  log(NAMES[p] .. " descarta " .. #idxs .. ".")
  drawCards(p, idxs)
  G.discardPos = G.discardPos + 1
  if G.discardPos > 4 then
    G.musRound = G.musRound + 1
    G.phase = "mus"; G.turnPos = 1; G.musVotes = {}
    G.current = G.turnOrder[1]
    G.aiTimer = G.fast and 0.05 or 0.8
    log("¿Mus otra vez? Habla " .. NAMES[G.current] .. ".")
  else
    G.current = G.turnOrder[G.discardPos]
    G.marks = {}; G.cursor = 1
    G.aiTimer = G.fast and 0.05 or 0.8
  end
end

-- Entrada: botones crudos H700, una sola fuente ----------------------------
local prevBtn, held = {}, {}
local function pollInput()
  local now = { a = false, b = false, x = false, y = false, select = false, start = false,
                left = false, right = false, up = false, down = false }
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if j:isDown(4) then now.a = true end      -- A físico (corregido v2)
    if j:isDown(5) then now.b = true end      -- B físico (corregido v2)
    if j:isDown(7) then now.x = true end      -- X físico (corregido v2)
    if j:isDown(6) then now.y = true end      -- Y físico (corregido v2)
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
  if kb("left") then now.left = true end
  if kb("right") then now.right = true end
  if kb("up") then now.up = true end
  if kb("down") then now.down = true end
  local pressed = {}
  for k, v in pairs(now) do pressed[k] = v and not prevBtn[k] end
  prevBtn, held = now, now
  return pressed
end

local function humanTurn()
  return G and screen == "game" and G.current == 1 and not G.autoHuman
end

local function menuOptions()
  if G.pending then
    if G.pending.ordago then return { { id = "quiero", label = "Quiero el órdago" },
                                      { id = "noquiero", label = "No quiero" } } end
    return { { id = "quiero", label = "Quiero (" .. G.pending.amount .. ")" },
             { id = "noquiero", label = "No quiero" },
             { id = "envido", label = "Subo a " .. G.betAmount },
             { id = "ordago", label = "¡Órdago!" } }
  end
  return { { id = "paso", label = "Paso" },
           { id = "envido", label = "Envido " .. G.betAmount },
           { id = "ordago", label = "¡Órdago!" } }
end

local function handlePress(pr)
  if held.select and held.start then love.event.quit() end
  if screen == "title" then
    if pr.up then modeSel=(modeSel-2)%#MODES+1
    elseif pr.down then modeSel=modeSel%#MODES+1
    elseif pr.left then diffSel=(diffSel-2)%#DIFFS+1; diff=DIFFS[diffSel]
    elseif pr.right then diffSel=diffSel%#DIFFS+1; diff=DIFFS[diffSel]
    elseif pr.a or pr.start then screen="chars"
    elseif pr.x then screen="decks"
    elseif pr.y then tutPage=1; screen="tutorial" end
    return
  end
  if screen == "chars" then
    if pr.up then partnerSel=(partnerSel-2)%#CHARS+1
    elseif pr.down then partnerSel=partnerSel%#CHARS+1
    elseif pr.left then partnerSel=(partnerSel-5)%#CHARS+1
    elseif pr.right then partnerSel=(partnerSel+3)%#CHARS+1
    elseif pr.b then screen="title"
    elseif pr.a or pr.start then startMatch(MODES[modeSel],CHARS[partnerSel]) end
    return
  end
  if screen == "bracket" or screen == "between" then
    if pr.a or pr.start then newGame(mode) elseif pr.b then screen="title" end
    return
  end
  if screen == "decks" then
    if pr.left then deckSel=(deckSel-2)%#DECKS+1; deck=DECKS[deckSel]; saveDeck()
    elseif pr.right then deckSel=deckSel%#DECKS+1; deck=DECKS[deckSel]; saveDeck()
    elseif pr.a or pr.b then screen="title" end
    return
  end
  if screen == "tutorial" then
    if pr.a or pr.right then if tutPage<4 then tutPage=tutPage+1 else screen="title" end
    elseif pr.b or pr.left then if tutPage>1 then tutPage=tutPage-1 else screen="title" end end
    return
  end
  if screen == "help" then
    if pr.b or pr.a then screen = helpFrom end
    return
  end
  if screen == "gameover" then
    if pr.a then screen = "title" end
    return
  end
  if screen == "tanteo" then
    if pr.a then
      if G.scores[1] >= TARGET or G.scores[2] >= TARGET then
        gameOver(G.scores[1] >= TARGET and 1 or 2)
      else
        G.dealer = G.dealer % 4 + 1
        G.handNo = G.handNo + 1
        screen = "game"
        dealHand()
      end
    elseif pr.y then helpFrom = "tanteo"; screen = "help" end
    return
  end
  if not humanTurn() then return end
  if G.phase == "mus" then
    if pr.x then local sg=signFor(1); log("Haces una seña a "..NAMES[3]..": "..sg.gesture.." ("..sg.meaning..").")
    elseif pr.a then musVote(1, true)
    elseif pr.b then musVote(1, false)
    elseif pr.y then helpFrom = "game"; screen = "help" end
  elseif G.phase == "discard" then
    if pr.left then G.cursor = (G.cursor - 2) % 4 + 1
    elseif pr.right then G.cursor = G.cursor % 4 + 1
    elseif pr.a then G.marks[G.cursor] = not G.marks[G.cursor] or nil
    elseif pr.b then G.marks = {}
    elseif pr.x then
      local idxs = {}
      for i = 1, 4 do if G.marks[i] then idxs[#idxs + 1] = i end end
      if #idxs == 0 then log("Marca al menos una carta con A y descarta con X.")
      else afterDiscard(1, idxs) end
    end
  elseif G.phase == "lance" then
    local opts = menuOptions()
    if pr.up then G.menuSel = (G.menuSel - 2) % #opts + 1
    elseif pr.down then G.menuSel = G.menuSel % #opts + 1
    elseif pr.left then G.betAmount = math.max((G.pending and G.pending.amount + 1) or 2, G.betAmount - 1)
    elseif pr.right then G.betAmount = math.min(40, G.betAmount + 1)
    elseif pr.a then
      local o = opts[G.menuSel]
      doBetAction(1, o.id, G.betAmount)
    elseif pr.b then
      doBetAction(1, G.pending and "noquiero" or "paso")
    elseif pr.x then
      if G.pending and not G.pending.ordago then doBetAction(1, "quiero")
      elseif not G.pending then doBetAction(1, "envido", G.betAmount) end
    elseif pr.y then
      if not (G.pending and G.pending.ordago) then doBetAction(1, "ordago") end
    end
  end
end

local function aiStep()
  local p = G.current
  if G.phase == "mus" then musVote(p, aiWantsMus(p))
  elseif G.phase == "discard" then afterDiscard(p, aiDiscards(p))
  elseif G.phase == "lance" then
    local action, amount = aiBetDecision(p)
    doBetAction(p, action, amount)
  end
end

function love.load()
  math.randomseed(os.time())
  fonts.small = love.graphics.newFont(14)
  fonts.mid = love.graphics.newFont(18)
  fonts.big = love.graphics.newFont(26)
  fonts.title = love.graphics.newFont(46)
  for _, j in ipairs(love.joystick.getJoysticks()) do
    print("[ordago-pueblo] joystick:", j:getName(), "buttons=" .. j:getButtonCount(),
          "axes=" .. j:getAxisCount(), "hats=" .. j:getHatCount())
  end
  loadDeck(); print("[ordago-pueblo] Mus del pueblo v1, 640x480, baraja="..deck.id)
end

function love.update(dt)
  local pr = pollInput()
  handlePress(pr)
  if screen == "game" and G and (G.current ~= 1 or G.autoHuman) then
    G.aiTimer = (G.aiTimer or 0) - dt
    if G.aiTimer <= 0 then aiStep() end
  end
  if screen == "tanteo" and G and G.autoHuman then
    G.aiTimer = (G.aiTimer or 0) - dt
    if G.aiTimer <= 0 then handlePress({ a = true }) end
  end
end

-- Dibujo ---------------------------------------------------------------------
local function setColor(r, g, b, a) love.graphics.setColor(r, g, b, a or 1) end
local function text(s, x, y, font, align, w)
  love.graphics.setFont(font or fonts.mid)
  if align then love.graphics.printf(s, x, y, w or W, align)
  else love.graphics.print(s, x, y) end
end

local SUIT_COLOR = { { 0.85, 0.62, 0.05 }, { 0.75, 0.15, 0.20 }, { 0.15, 0.30, 0.75 }, { 0.12, 0.55, 0.25 } }

local function deckPalette()
  if deck.id=="oscura" then return {bg={0.10,0.10,0.16},edge={0.85,0.68,0.25},ink={0.95,0.90,0.75},back={0.16,0.16,0.28},backInk={0.85,0.68,0.25}} end
  if deck.id=="minimal" then return {bg={1,1,1},edge={0.75,0.75,0.75},ink={0.15,0.15,0.15},back={0.15,0.35,0.55},backInk={1,1,1}} end
  return {bg={0.98,0.94,0.82},edge={0.55,0.35,0.15},ink={0.25,0.18,0.10},back={0.55,0.12,0.18},backInk={0.95,0.80,0.35}}
end

local function drawSuit(suit, cx, cy, s)
  local c = SUIT_COLOR[suit]
  if deck.id=="oscura" and suit==3 then c={0.55,0.70,1.0} end
  if deck.id=="oscura" and suit==4 then c={0.35,0.85,0.45} end
  setColor(c[1], c[2], c[3])
  local clasica = deck.id=="clasica"
  if suit == 1 then -- oro: moneda con orla
    love.graphics.circle("fill", cx, cy, s)
    setColor(1, 0.9, 0.4); love.graphics.circle("fill", cx, cy, s * 0.72)
    setColor(c[1], c[2], c[3]); love.graphics.circle("line", cx, cy, s * 0.55)
    love.graphics.circle("fill", cx, cy, s * 0.30)
    if clasica then for i=0,7 do local a=i*math.pi/4; love.graphics.circle("fill",cx+math.cos(a)*s*0.85,cy+math.sin(a)*s*0.85,s*0.09) end end
  elseif suit == 2 then -- copa: caliz con pie
    love.graphics.polygon("fill", cx - s, cy - s, cx + s, cy - s, cx + s * 0.45, cy + s * 0.35, cx - s * 0.45, cy + s * 0.35)
    if clasica then setColor(1,0.85,0.45); love.graphics.rectangle("fill",cx-s,cy-s,s*2,s*0.18); setColor(c[1],c[2],c[3]) end
    love.graphics.rectangle("fill", cx - s * 0.16, cy + s * 0.35, s * 0.32, s * 0.55)
    love.graphics.polygon("fill", cx-s*0.75,cy+s*1.12, cx+s*0.75,cy+s*1.12, cx+s*0.45,cy+s*0.88, cx-s*0.45,cy+s*0.88)
  elseif suit == 3 then -- espada: hoja, guarda y pomo
    love.graphics.polygon("fill", cx, cy - s * 1.3, cx + s * 0.26, cy + s * 0.45, cx - s * 0.26, cy + s * 0.45)
    if clasica then setColor(1,1,1,0.55); love.graphics.polygon("fill",cx,cy-s*1.3,cx+s*0.10,cy+s*0.45,cx-s*0.02,cy+s*0.45) end
    setColor(0.85, 0.62, 0.05)
    love.graphics.rectangle("fill", cx - s * 0.9, cy + s * 0.45, s * 1.8, s * 0.24)
    love.graphics.rectangle("fill", cx - s * 0.14, cy + s * 0.69, s * 0.28, s * 0.42)
    love.graphics.circle("fill", cx, cy + s * 1.22, s * 0.20)
  else -- basto: garrote con nudos
    love.graphics.polygon("fill", cx - s * 0.30, cy + s * 1.15, cx + s * 0.30, cy + s * 1.15,
      cx + s * 0.58, cy - s * 0.55, cx, cy - s * 1.2, cx - s * 0.58, cy - s * 0.55)
    setColor(0.45, 0.28, 0.10)
    love.graphics.rectangle("fill", cx - s * 0.45, cy + s * 0.25, s * 0.9, s * 0.2)
    if clasica then love.graphics.circle("fill",cx-s*0.25,cy-s*0.45,s*0.16); love.graphics.circle("fill",cx+s*0.28,cy-s*0.05,s*0.14) end
  end
end

-- Figuras originales dibujadas por codigo: corona (rey), caballo, gorra (sota)
local function drawFigure(card, cx, cy, s)
  local c=SUIT_COLOR[card.suit]; setColor(c[1],c[2],c[3])
  if card.rank==12 then -- corona
    love.graphics.polygon("fill",cx-s,cy+s*0.7,cx-s,cy-s*0.5,cx-s*0.45,cy+s*0.05,cx,cy-s*0.85,cx+s*0.45,cy+s*0.05,cx+s,cy-s*0.5,cx+s,cy+s*0.7)
    setColor(0.85,0.62,0.05); love.graphics.rectangle("fill",cx-s,cy+s*0.7,s*2,s*0.28)
    setColor(0.75,0.15,0.20); love.graphics.circle("fill",cx,cy+s*0.35,s*0.20)
  elseif card.rank==11 then -- cabeza de caballo
    love.graphics.polygon("fill",cx-s*0.7,cy+s,cx-s*0.35,cy-s*0.2,cx+s*0.1,cy-s,cx+s*0.55,cy-s*0.75,cx+s*0.95,cy-s*0.1,cx+s*0.55,cy+s*0.25,cx+s*0.15,cy+s*0.1,cx+s*0.35,cy+s)
    setColor(1,1,1); love.graphics.circle("fill",cx+s*0.25,cy-s*0.45,s*0.13)
    setColor(0.2,0.15,0.1); love.graphics.circle("fill",cx+s*0.25,cy-s*0.45,s*0.06)
  elseif card.rank==10 then -- gorra de sota
    love.graphics.polygon("fill",cx-s*0.85,cy+s*0.25,cx-s*0.5,cy-s*0.65,cx+s*0.45,cy-s*0.85,cx+s*0.9,cy+s*0.1,cx+s*0.2,cy+s*0.35)
    setColor(0.85,0.62,0.05); love.graphics.rectangle("fill",cx-s*0.9,cy+s*0.25,s*1.8,s*0.24)
    love.graphics.circle("fill",cx+s*0.45,cy-s*0.85,s*0.18)
  end
end

local function drawCard(x, y, w, h, card, faceUp, marked, cursor)
  local pal=deckPalette()
  setColor(0,0,0,0.35); love.graphics.rectangle("fill",x+3,y+4,w,h,8,8)
  if cursor then setColor(1, 0.85, 0.2); love.graphics.rectangle("fill", x - 4, y - 4, w + 8, h + 8, 10, 10) end
  setColor(pal.bg[1],pal.bg[2],pal.bg[3])
  love.graphics.rectangle("fill", x, y, w, h, 8, 8)
  setColor(pal.edge[1],pal.edge[2],pal.edge[3]); love.graphics.rectangle("line", x, y, w, h, 8, 8)
  if deck.id=="clasica" then love.graphics.rectangle("line", x+4, y+4, w-8, h-8, 6, 6) end
  if not faceUp then
    setColor(pal.back[1],pal.back[2],pal.back[3]); love.graphics.rectangle("fill", x + 5, y + 5, w - 10, h - 10, 6, 6)
    setColor(pal.backInk[1],pal.backInk[2],pal.backInk[3])
    for i = 0, 3 do love.graphics.circle("line", x + w / 2, y + h / 2, 6 + i * 6) end
    return
  end
  local c = SUIT_COLOR[card.suit]
  setColor(c[1], c[2], c[3])
  text(rankLabel(card), x + 6, y + 3, w >= 70 and fonts.big or fonts.mid)
  if card.rank == 3 then text("=R", x + w - 30, y + 6, fonts.small) end
  if card.rank == 2 then text("=1", x + w - 30, y + 6, fonts.small) end
  if deck.id~="minimal" and card.rank>=10 and w>=60 then
    drawFigure(card, x+w/2, y+h*0.40, w*0.26)
    drawSuit(card.suit, x + w / 2, y + h * 0.70, w * 0.13)
  else
    drawSuit(card.suit, x + w / 2, y + h * 0.52, w * (deck.id=="minimal" and 0.30 or 0.24))
  end
  if w >= 70 then
    setColor(pal.ink[1],pal.ink[2],pal.ink[3])
    text(SUITS[card.suit], x, y + h - 24, fonts.small, "center", w)
  end
  if marked then
    setColor(0.85, 0.1, 0.1, 0.85)
    love.graphics.setLineWidth(5)
    love.graphics.line(x + 8, y + 8, x + w - 8, y + h - 8)
    love.graphics.line(x + w - 8, y + 8, x + 8, y + h - 8)
    love.graphics.setLineWidth(1)
    text("DESCARTA", x, y - 22, fonts.small, "center", w)
  end
end

local function drawBacks(x, y, w, h, gap, vertical)
  for i = 0, 3 do
    if vertical then drawCard(x, y + i * gap, w, h, nil, false)
    else drawCard(x + i * gap, y, w, h, nil, false) end
  end
end

local function handSummary()
  local ev = evalHand(G.hands[1])
  local s = "Reyes: " .. ev.reyes .. " · Ases: " .. ev.ases .. " · "
    .. (ev.pares and ev.pares.kind or "Sin pares") .. " · "
    .. (ev.juego and ("Juego " .. ev.sum) or ("Punto " .. ev.sum))
  return s
end

local function guideText()
 if not mode.guide or G.current~=1 then return nil end
 if G.phase=="mus" then local ev=evalHand(G.hands[1]); return ev.reyes>=2 and "Consejo: tienes "..ev.reyes.." reyes, corta con B." or "Consejo: mano floja, pide mus con A." end
 if G.phase=="discard" then return "Consejo: quédate reyes/ases y descarta lo del medio." end
 if G.phase=="lance" then local st=strength(1,G.kind); local what={grande="cartas altas",chica="cartas bajas",pares="tu pareja",juego="tu suma",punto="tu suma"}
  return "Se juega a "..(what[G.kind] or "")..". Fuerza: "..math.floor(st*100).."% -> "..(st>0.65 and "envida con X" or st>0.4 and "paso prudente con B" or "pasa con B").."." end
end
local function promptText()
  if G.current ~= 1 then return "Habla " .. NAMES[G.current] .. "…" end
  if G.phase == "mus" then return "¿Mus?  A = Mus    B = Corto    X = Seña a tu compañero    Y = Ayuda" end
  if G.phase == "discard" then return "Cruceta elige · A marca · X descarta y roba · B limpia" end
  if G.phase == "lance" then
    return "Cruceta + A elige · izq/der cantidad · B paso/no · X envido/quiero · Y órdago"
  end
  return ""
end

local function drawGame()
  setColor(0.07, 0.32, 0.16); love.graphics.rectangle("fill", 0, 0, W, H)
  setColor(0.72,0.52,0.16); love.graphics.ellipse("fill", W/2,235,306,191)
  setColor(0.05,0.24,0.12); love.graphics.ellipse("fill", W/2,235,300,185)
  setColor(1,1,1,0.05); love.graphics.ellipse("fill", W/2,210,240,130)
  -- cabecera tanteo
  setColor(0, 0, 0, 0.45); love.graphics.rectangle("fill", 0, 0, W, 38)
  setColor(1, 1, 1)
  text("NOSOTROS " .. G.scores[1], 14, 7, fonts.big)
  text("juegos "..MATCH.games[1].."-"..MATCH.games[2].." · mano "..G.handNo, 0, 10, fonts.small, "center", W)
  text("ELLOS " .. G.scores[2], W - 150, 7, fonts.big)
  -- compañero arriba, rivales a los lados
  setColor(1, 1, 1)
  text(NAMES[3].." · "..MATCH.chars[3].role .. (G.mano == 3 and " (mano)" or ""), 0, 42, fonts.small, "center", W)
  drawBacks(248, 60, 34, 48, 38, false)
  text(NAMES[4]:gsub("^Don ",""), 2, 104, fonts.small); text(MATCH.chars[4].role, 2, 122, fonts.small)
  drawBacks(8, 156, 34, 48, 30, true)
  text(NAMES[2]:gsub("^Don ",""), W-92, 104, fonts.small, "right", 90); text(MATCH.chars[2].role, W-92, 122, fonts.small, "right", 90)
  drawBacks(W - 42, 156, 34, 48, 30, true)
  if G.current == 3 then setColor(1, 0.85, 0.2); love.graphics.rectangle("line", 244, 56, 152, 56) end
  if G.current == 4 then setColor(1, 0.85, 0.2); love.graphics.rectangle("line", 4, 152, 42, 142) end
  if G.current == 2 then setColor(1, 0.85, 0.2); love.graphics.rectangle("line", W - 46, 152, 42, 142) end
  -- panel central
  setColor(0, 0, 0, 0.55); love.graphics.rectangle("fill", 92, 118, 456, 176, 10, 10)
  setColor(1, 0.9, 0.5)
  local head = "¿Mus?"
  if G.phase == "discard" then head = "Descarte"
  elseif G.phase == "lance" then
    head = LANCE_NAME[G.kind]
    if G.pending then head = head .. (G.pending.ordago and " · ¡ÓRDAGO!" or (" · envido " .. G.pending.amount)) end
  end
  text(head, 92, 124, fonts.big, "center", 456)
  setColor(1, 1, 1)
  local ly = 158
  local logMax = (humanTurn() and G.phase == "lance") and 36 or 58
  for _, line in ipairs(G.log) do
    if #line > logMax then
      local cut = logMax - 1
      while cut > 0 and line:byte(cut + 1) and line:byte(cut + 1) >= 128 and line:byte(cut + 1) < 192 do cut = cut - 1 end
      line = line:sub(1, cut) .. "…"
    end
    text(line, 108, ly, fonts.small); ly = ly + 18
  end
  -- menú de apuesta del humano
  if humanTurn() and G.phase == "lance" then
    local opts = menuOptions()
    local my = 158
    for i, o in ipairs(opts) do
      local x = 400
      if i == G.menuSel then setColor(1, 0.85, 0.2); love.graphics.rectangle("fill", x - 6, my - 2, 140, 24, 5, 5); setColor(0, 0, 0)
      else setColor(1, 1, 1) end
      text(o.label, x, my, fonts.small)
      my = my + 26
    end
  end
  -- prompt + resumen + cartas del humano
  setColor(0, 0, 0, 0.55); love.graphics.rectangle("fill", 0, 300, W, 44)
  setColor(1, 1, 1)
  text(promptText(), 0, 304, fonts.small, "center", W)
  setColor(1, 0.9, 0.5)
  text(guideText() or handSummary(), 0, 322, fonts.small, "center", W)
  for i, c in ipairs(G.hands[1]) do
    local x = 118 + (i - 1) * 104
    local marked = G.phase == "discard" and G.marks and G.marks[i]
    local cursor = humanTurn() and G.phase == "discard" and G.cursor == i
    drawCard(x, 352, 92, 118, c, true, marked, cursor)
  end
  setColor(1, 1, 1)
  text("Tú" .. (G.mano == 1 and " (mano)" or ""), 14, 400, fonts.mid)
end

local function drawTitle()
  setColor(0.07,0.32,0.16); love.graphics.rectangle("fill",0,0,W,H)
  setColor(1,0.9,0.5); text("MUS DEL PUEBLO",0,28,fonts.title,"center",W)
  setColor(1,1,1); text("Cruceta arriba/abajo modo · izq/der IA: "..diff.name.." · A jugar",0,104,fonts.mid,"center",W)
  local y=142
  for i,m in ipairs(MODES) do
    if i==modeSel then setColor(1,0.85,0.2); love.graphics.rectangle("fill",92,y-4,456,46,8,8); setColor(0,0,0)
    else setColor(0,0,0,0.35); love.graphics.rectangle("fill",92,y-4,456,46,8,8); setColor(1,1,1) end
    text(m.name,112,y,fonts.mid); text(m.desc,112,y+22,fonts.small); y=y+54
  end
  setColor(1,1,1); text("A = Jugar   X = Baraja: "..deck.name.."   Y = Tutorial",0,424,fonts.mid,"center",W)
end

local function drawChars()
 setColor(0.07,0.32,0.16); love.graphics.rectangle("fill",0,0,W,H)
 setColor(1,0.9,0.5); text("Elige compañero",0,22,fonts.big,"center",W)
 setColor(1,1,1); text(MODES[modeSel].name.." · IA "..diff.name,0,58,fonts.small,"center",W)
 for i,c in ipairs(CHARS) do local col=(i-1)%2; local row=math.floor((i-1)/2); local x=54+col*286; local y=92+row*72
  if i==partnerSel then setColor(1,0.85,0.2); love.graphics.rectangle("fill",x,y,246,62,8,8); setColor(0,0,0)
  else setColor(0,0,0,0.35); love.graphics.rectangle("fill",x,y,246,62,8,8); setColor(1,1,1) end
  -- retrato original dibujado por código
  setColor(0.96,0.76,0.58); love.graphics.circle("fill",x+30,y+28,17)
  setColor(0.15,0.10,0.08); love.graphics.circle("fill",x+24,y+26,2); love.graphics.circle("fill",x+36,y+26,2)
  love.graphics.arc("line","open",x+30,y+31,7,0.15,math.pi-0.15)
  if i%3==1 then setColor(0.12,0.12,0.12); love.graphics.rectangle("fill",x+10,y+8,40,7,3,3); love.graphics.rectangle("fill",x+18,y-2,24,12,3,3)
  elseif i%3==2 then setColor(0.45,0.25,0.10); love.graphics.arc("fill","pie",x+30,y+24,18,math.pi,2*math.pi)
  else setColor(0.75,0.15,0.20); love.graphics.polygon("fill",x+13,y+18,x+47,y+18,x+30,y+2) end
  setColor(0.25+((i*37)%50)/100,0.18,0.35); love.graphics.rectangle("fill",x+12,y+44,36,16,5,5)
  setColor(i==partnerSel and 0 or 1,i==partnerSel and 0 or 1,i==partnerSel and 0 or 1)
  text(c.name,x+58,y+6,fonts.mid); text(c.role,x+58,y+32,fonts.small)
 end
 setColor(1,1,1); text("«"..CHARS[partnerSel].phrase.."»",0,392,fonts.mid,"center",W)
 text("Cruceta elige · A jugar · B atrás",0,432,fonts.mid,"center",W)
end
local function drawBracket()
 setColor(0.07,0.32,0.16); love.graphics.rectangle("fill",0,0,W,H)
 setColor(1,0.9,0.5); text(MATCH.tourney,0,54,fonts.big,"center",W)
 setColor(1,1,1); text(MATCH.stage,0,104,fonts.big,"center",W)
 text("Tú + "..NAMES[3],0,176,fonts.mid,"center",W); text("contra",0,214,fonts.small,"center",W)
 text(NAMES[4].." + "..NAMES[2],0,246,fonts.mid,"center",W)
 text("Partida a 3 juegos · tanteo a 40 · con señas",0,312,fonts.small,"center",W)
 text("A = A la mesa · B = Título",0,410,fonts.mid,"center",W)
end
local function drawBetween()
 setColor(0.07,0.32,0.16); love.graphics.rectangle("fill",0,0,W,H)
 setColor(1,0.9,0.5); text(G.winner==1 and "¡Juego vuestro!" or "Juego para ellos",0,90,fonts.big,"center",W)
 setColor(1,1,1); text("Juegos: "..MATCH.games[1].." — "..MATCH.games[2].." (gana quien llegue a "..MATCH.needed..")",0,170,fonts.mid,"center",W)
 text("Tú + "..NAMES[3].." contra "..NAMES[4].." + "..NAMES[2],0,224,fonts.small,"center",W)
 text("A = Siguiente juego · B = Título",0,380,fonts.mid,"center",W)
end
local function drawDecks()
  setColor(0.07,0.32,0.16); love.graphics.rectangle("fill",0,0,W,H)
  setColor(1,0.9,0.5); text("Elige baraja",0,26,fonts.big,"center",W)
  local x=70
  for i,d in ipairs(DECKS) do
    if i==deckSel then setColor(1,0.85,0.2); love.graphics.rectangle("fill",x-8,78,166,58,8,8); setColor(0,0,0)
    else setColor(0,0,0,0.35); love.graphics.rectangle("fill",x-8,78,166,58,8,8); setColor(1,1,1) end
    text(d.name,x-8,84,fonts.small,"center",166); text(d.desc,x-8,106,fonts.small,"center",166); x=x+178
  end
  -- vista previa: rey de oros, caballo de copas, sota de espadas, as de bastos y dorso
  local prev={{suit=1,rank=12},{suit=2,rank=11},{suit=3,rank=10},{suit=4,rank=1}}
  for i,c in ipairs(prev) do drawCard(52+(i-1)*112,180,92,118,c,true) end
  drawCard(500,180,92,118,nil,false)
  setColor(1,1,1); text("Oros · Copas · Espadas · Bastos · dorso",0,316,fonts.small,"center",W)
  text("Izq/Der cambia (se guarda)    A/B = Volver",0,420,fonts.mid,"center",W)
end

local TUT={
 {"1. La idea","Sois dos parejas. Cada uno recibe 4 cartas.","Se juegan 4 lances por mano: grande, chica,","pares y juego. Gana quien llegue antes al tanteo.","","En 8 reyes: el 3 vale como rey y el 2 como as."},
 {"2. Mus y descarte","Si los cuatro decís mus, descartáis cartas","malas y robáis nuevas. Si alguien corta,","se juega con las cartas que hay.","","Quédate reyes para grande y ases para chica."},
 {"3. Los lances","GRANDE: cartas más altas. CHICA: más bajas.","PARES: pareja, medias o duples.","JUEGO: sumar 31 o más; el 31 es lo mejor.","Sin juego: punto, suma más alta.","","Figuras y 3 (en 8 reyes) valen 10 para juego."},
 {"4. Apostar","Paso: no apuestas. Envido: apuestas piedras.","Quiero: aceptáis y se ve quién gana.","No quiero: el otro se lleva 1 (o lo anterior).","Órdago: si se quiere, decide la partida.","","Señas: X en el mus; tu compañero te guiña,",
"se muerde el labio, levanta cejas… Apréndelas."},
}
local function drawTutorial()
 setColor(0.05,0.20,0.10); love.graphics.rectangle("fill",0,0,W,H)
 local pg=TUT[tutPage]; setColor(1,0.9,0.5); text(pg[1],0,54,fonts.big,"center",W)
 setColor(1,1,1); local y=130; for i=2,#pg do text(pg[i],0,y,fonts.mid,"center",W); y=y+34 end
 text("A = Siguiente    B = Atrás    ("..tutPage.."/4)",0,420,fonts.mid,"center",W)
end

local HELP = {
  "MUS A 8 REYES — los 3 son reyes y los 2 son ases.",
  "Parejas: tú + compañero IA contra los dos rivales IA.",
  "1) MUS: si los cuatro queréis, descartáis y robáis.",
  "   Si alguien corta, se juega con esas cartas.",
  "2) GRANDE: cartas más altas.  3) CHICA: las más bajas.",
  "4) PARES: duples (3) > medias (2) > pareja (1).",
  "   Solo hablan quienes tienen pares.",
  "5) JUEGO: sumar 31 o más (figuras y 3 valen 10).",
  "   31 es lo mejor; luego 32, 40, 37…33. Vale 3 el 31",
  "   y 2 los demás. Sin juego de nadie: PUNTO, la suma",
  "   más alta, vale 1.",
  "APUESTAS: paso, envido (mínimo 2), quiero, no quiero",
  "(el que envidó se lleva 1, o la apuesta anterior si",
  "hubo subida) y órdago: si se quiere, quien gane el",
  "lance gana la partida. En paso, grande/chica/punto",
  "valen 1; pares y juego valen sus puntos. Envido",
  "querido: la apuesta, más los puntos de pares/juego.",
  "Empate en un lance: gana el equipo de la mano.",
  "Tanteo a 40.  B o A para volver.",
}

local function drawHelp()
  setColor(0.05, 0.20, 0.10); love.graphics.rectangle("fill", 0, 0, W, H)
  setColor(1, 0.9, 0.5); text("Cómo se juega", 0, 14, fonts.big, "center", W)
  setColor(1, 1, 1)
  local y = 56
  for _, line in ipairs(HELP) do text(line, 52, y, fonts.small); y = y + 20 end
end

local function drawTanteo()
  setColor(0.07, 0.32, 0.16); love.graphics.rectangle("fill", 0, 0, W, H)
  setColor(1, 0.9, 0.5); text("Tanteo de la mano", 0, 10, fonts.big, "center", W)
  setColor(1, 1, 1)
  text("Nosotros " .. G.scores[1] .. "  —  Ellos " .. G.scores[2] .. "   (a "..TARGET..")", 0, 44, fonts.mid, "center", W)
  -- manos descubiertas
  for p = 1, 4 do
    local y = 76 + (p - 1) * 62
    setColor(1, 1, 1); text(NAMES[p], 16, y + 18, fonts.small)
    for i, c in ipairs(G.hands[p]) do drawCard(130 + (i - 1) * 48, y, 42, 56, c, true) end
    local ev = evalHand(G.hands[p])
    setColor(1, 0.9, 0.5)
    text((ev.pares and ev.pares.kind or "Sin pares") .. " · " .. (ev.juego and ("Juego " .. ev.sum) or ("Punto " .. ev.sum)),
         340, y + 18, fonts.small)
  end
  local y = 332
  setColor(0, 0, 0, 0.55); love.graphics.rectangle("fill", 40, y - 6, 560, 104, 8, 8)
  for _, r in ipairs(G.applied or G.results) do
    setColor(1, 1, 1)
    text(r.label .. ": " .. r.desc, 56, y, fonts.small)
    y = y + 20
  end
  setColor(1, 1, 1)
  text("A = Siguiente mano      Y = Ayuda      Select+Start = Salir", 0, 448, fonts.small, "center", W)
end

local function drawGameOver()
  setColor(0.07, 0.32, 0.16); love.graphics.rectangle("fill", 0, 0, W, H)
  setColor(1, 0.9, 0.5)
  text(mode.tournament and (G.winner==1 and "¡CAMPEONES!" or "ELIMINADOS") or (G.winner == 1 and "¡GANÁIS!" or "GANAN ELLOS"), 0, 140, fonts.title, "center", W)
  setColor(1, 1, 1)
  text("Juegos "..MATCH.games[1].." — "..MATCH.games[2].." · último tanteo "..G.scores[1].." — "..G.scores[2], 0, 240, fonts.big, "center", W)
  text("A = Volver al título", 0, 320, fonts.mid, "center", W)
end

function love.draw()
  if screen == "title" then drawTitle()
  elseif screen=="chars" then drawChars()
  elseif screen=="bracket" then drawBracket()
  elseif screen=="between" then drawBetween()
  elseif screen=="decks" then drawDecks()
  elseif screen=="tutorial" then drawTutorial()
  elseif screen == "help" then drawHelp()
  elseif screen == "tanteo" then drawTanteo()
  elseif screen == "gameover" then drawGameOver()
  elseif G then drawGame() end
end

-- Para el harness de pruebas en Oracle (no se usa en consola).
_G.ORDAGO = {
  evalHand = evalHand, newGame = newGame, effRank = effRank,
  getState = function() return G, screen end, MODES=MODES, getMode=function() return mode,modeSel,tutPage end, getDiff=function() return diff,diffSel end, CHARS=CHARS, getMatch=function() return MATCH,partnerSel end, startMatch=startMatch, signFor=signFor, gameOver=gameOver, DECKS=DECKS, getDeck=function() return deck,deckSel end,
  setFast = function(v) if G then G.fast = v end end,
  setAuto = function(v) if G then G.autoHuman = v; G.aiTimer = 0.01 end end,
}

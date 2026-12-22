-- Siete y media para PortMaster (LÖVE 11.5) — juego propio de Smok, v1.
-- Baraja española de 40: figuras valen 0,5. Tú contra la banca IA.
-- Controles crudos H700 corregidos: A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11.
local W,H=640,480
local SUITS={"Oros","Copas","Espadas","Bastos"}
local RANKS={1,2,3,4,5,6,7,10,11,12}
local MODES={
 {id="aprende",name="Aprende jugando",desc="Consejos en mesa · 100 fichas · meta 200",chips=100,goal=200,guide=true,tiePush=true},
 {id="clasico",name="Clásico",desc="100 fichas · llega a 300 · empate banca",chips=100,goal=300},
 {id="rapido",name="Rápido",desc="50 fichas · llega a 150",chips=50,goal=150},
 {id="libre",name="Mesa libre",desc="200 fichas · sin meta, a tu ritmo",chips=200,goal=0},
}
local DIFFS={{name="Fácil",stand=5.5,err=0.25},{name="Normal",stand=6.5,err=0.08},{name="Pro",stand=7,err=0}}
local DECKS=BARAJAS.DECKS
local mode,modeSel=MODES[1],1
local diff,diffSel=DIFFS[2],2
local deck,deckSel=DECKS[1],1
local fonts={}; local G=nil; local screen="title"; local tutPage=1; local helpFrom="title"
local music=BARAJAS.musicRef() -- vol/muted compartidos con el núcleo
local function saveOpts() BARAJAS.setDeck(deck.id) end
local function loadOpts() deckSel=BARAJAS.deckIndex(); deck=DECKS[deckSel] end
local function rankLabel(c) if c.rank==10 then return "S" elseif c.rank==11 then return "C" elseif c.rank==12 then return "R" else return tostring(c.rank) end end
local function val(c) return c.rank>=10 and 0.5 or c.rank end
local function total(hand) local s=0; for _,c in ipairs(hand) do s=s+val(c) end; return s end
local function fmt(n) if n==math.floor(n) then return tostring(math.floor(n)) else return string.format("%.1f",n):gsub("%.",",") end end
local function newDeck() local d={}; for s=1,4 do for _,r in ipairs(RANKS) do d[#d+1]={suit=s,rank=r} end end
 for i=#d,2,-1 do local j=math.random(i); d[i],d[j]=d[j],d[i] end; return d end
local function log(m) G.log[#G.log+1]=m; while #G.log>5 do table.remove(G.log,1) end; print("[sieteymedia]",m) end
local function newGame(m) mode=m or mode; G={chips=mode.chips,bet=10,phase="bet",player={},bank={},deck=newDeck(),log={},round=1,wins=0,losses=0,auto=false,fast=false,timer=0}
 screen="game"; log("Mesa abierta. Elige apuesta y pulsa A.") end
local function deal() if G.bet>G.chips then G.bet=G.chips end; G.chips=G.chips-G.bet; G.player={table.remove(G.deck)}; G.bank={table.remove(G.deck)}
 G.phase="player"; G.doubled=false; log("Tu carta: "..rankLabel(G.player[1]).." de "..SUITS[G.player[1].suit].." ("..fmt(total(G.player)).."). ¿Pides o te plantas?") end
local finish
local function bankPlay() G.phase="bank"; G.timer=G.fast and 0.05 or 0.9; log("La banca descubre su carta: "..fmt(total(G.bank))..".") end
local function bankStep() local bt=total(G.bank); local pt=total(G.player)
 local want=bt<diff.stand and bt<pt
 if bt>=7 then want=false end
 if math.random()<diff.err then want=not want and bt<7 end
 if want then local c=table.remove(G.deck); G.bank[#G.bank+1]=c; log("La banca pide: "..rankLabel(c).." de "..SUITS[c.suit].." -> "..fmt(total(G.bank)).."."); G.timer=G.fast and 0.05 or 0.9
  if total(G.bank)>7.5 then finish() end
 else log("La banca se planta con "..fmt(bt).."."); finish() end end
finish=function() local pt,bt=total(G.player),total(G.bank); local pay=0; local msg
 if pt>7.5 then msg="Te pasaste con "..fmt(pt)..". Gana la banca."; G.losses=G.losses+1
 elseif bt>7.5 then pay=G.bet*2; msg="¡La banca se pasa! Ganas "..G.bet.." fichas."; G.wins=G.wins+1
 elseif pt>bt then local bonus=(pt==7.5) and G.bet or 0; pay=G.bet*2+bonus; msg=(pt==7.5 and "¡SIETE Y MEDIA! Premio doble. " or "").."Ganas "..(G.bet+bonus).." fichas."; G.wins=G.wins+1
 elseif pt==bt and mode.tiePush then pay=G.bet; msg="Empate a "..fmt(pt)..": recuperas la apuesta."
 else msg="Banca "..fmt(bt).." contra tu "..fmt(pt)..". Gana la banca."; G.losses=G.losses+1 end
 G.chips=G.chips+pay; G.phase="result"; G.result=msg; log(msg)
 if mode.goal>0 and G.chips>=mode.goal then G.phase="won" elseif G.chips<=0 then G.phase="broke" end end
local function hit() local c=table.remove(G.deck); G.player[#G.player+1]=c; log("Pides: "..rankLabel(c).." de "..SUITS[c.suit].." -> "..fmt(total(G.player))..".")
 if total(G.player)>7.5 then finish() elseif total(G.player)==7.5 then log("¡Siete y media! Turno de la banca."); bankPlay() end end
local function double() if #G.player~=1 or G.chips<G.bet then log("Doblar: solo con 1 carta y fichas suficientes."); return end
 G.chips=G.chips-G.bet; G.bet=G.bet*2; G.doubled=true; log("¡Doblas a "..G.bet.."! Una carta y te plantas."); hit(); if G.phase=="player" then bankPlay() end end
local function nextRound() if #G.deck<12 then G.deck=newDeck(); log("Baraja nueva.") end
 G.player={};G.bank={};G.round=G.round+1;G.phase="bet"; if G.bet>G.chips then G.bet=math.max(5,G.chips) end; log("Ronda "..G.round..". Elige apuesta.") end
local prevBtn,held={},{}
local function pollInput()
  local pr = BARAJAS.poll(); held = BARAJAS.held; return pr
end


local function handlePress(pr)
 if held.select and held.start then love.event.quit() end
 if screen=="title" then
  if pr.up then modeSel=(modeSel-2)%#MODES+1 elseif pr.down then modeSel=modeSel%#MODES+1
  elseif pr.left then diffSel=(diffSel-2)%#DIFFS+1;diff=DIFFS[diffSel]
  elseif pr.right then diffSel=diffSel%#DIFFS+1;diff=DIFFS[diffSel]
  elseif pr.a or pr.start then newGame(MODES[modeSel])
  elseif pr.x then screen="decks" elseif pr.y then tutPage=1;screen="tutorial" end; return end
 if screen=="decks" then if pr.left then deckSel=(deckSel-2)%#DECKS+1;deck=DECKS[deckSel];saveOpts()
  elseif pr.right then deckSel=deckSel%#DECKS+1;deck=DECKS[deckSel];saveOpts()
  elseif pr.a or pr.b then screen="title" end; return end
 if screen=="tutorial" then if pr.a or pr.right then if tutPage<4 then tutPage=tutPage+1 else screen="title" end
  elseif pr.b or pr.left then if tutPage>1 then tutPage=tutPage-1 else screen="title" end end; return end
 if screen=="help" then if pr.a or pr.b then screen=helpFrom end; return end
 if not G then return end
 if G.phase=="won" or G.phase=="broke" then if pr.a then screen="title" end; return end
 if G.phase=="bet" then
  if pr.left then G.bet=math.max(5,G.bet-5) elseif pr.right then G.bet=math.min(G.chips,G.bet+5)
  elseif pr.up then G.bet=math.min(G.chips,G.bet+25) elseif pr.down then G.bet=math.max(5,G.bet-25)
  elseif pr.a then deal() elseif pr.b then screen="title" elseif pr.y then helpFrom="game";screen="help" end
 elseif G.phase=="player" then
  if pr.a then hit() elseif pr.b then bankPlay() elseif pr.x then double() elseif pr.y then helpFrom="game";screen="help" end
 elseif G.phase=="result" then if pr.a then nextRound() elseif pr.b then screen="title" end end
end
local function modLoad() math.randomseed(os.time()); fonts.small=love.graphics.newFont(14); fonts.mid=love.graphics.newFont(18)
 fonts.big=love.graphics.newFont(26); fonts.title=love.graphics.newFont(54)
 for _,j in ipairs(love.joystick.getJoysticks()) do print("[sieteymedia] joystick:",j:getName(),j:getButtonCount()) end
 loadOpts(); print("[sieteymedia] Barajas v2 baraja="..deck.id) end
local function modUpdate(dt) local pr=pollInput(); handlePress(pr)
 if screen=="game" and G then
  if G.auto and G.phase=="bet" then deal() elseif G.auto and G.phase=="player" then if total(G.player)<6 then hit() else bankPlay() end
  elseif G.auto and G.phase=="result" then nextRound() end
  if G.phase=="bank" then G.timer=G.timer-dt; if G.timer<=0 then bankStep() end end end end
local function setColor(r,g,b,a) love.graphics.setColor(r,g,b,a or 1) end
local function text(s,x,y,font,align,w) love.graphics.setFont(font or fonts.mid)
  if align then love.graphics.printf(s, x, y, w or W, align)
  else love.graphics.print(s, x, y) end
end

-- Dibujo de cartas del núcleo compartido (5 barajas, figuras y pips mejorados).
local function drawCard(x,y,w,h,card,faceUp,marked,cursor)
  BARAJAS.drawCard(x,y,w,h,card,faceUp,marked,cursor)
end
local function drawBacks(x,y,w,h,gap,vertical)
  for i=0,3 do
    if vertical then drawCard(x,y+i*gap,w,h,nil,false)
    else drawCard(x+i*gap,y,w,h,nil,false) end
  end
end

local function chipsDraw(x,y,n) for i=1,math.min(8,math.floor(n/10)+1) do setColor(i%2==0 and 0.8 or 0.2,i%2==0 and 0.15 or 0.35,0.25); love.graphics.circle("fill",x+(i-1)*18,y,8); setColor(1,1,1); love.graphics.circle("line",x+(i-1)*18,y,8) end end
local function guide() if not mode.guide or not G then return nil end
 if G.phase=="player" then local t=total(G.player); if t<=5 then return "Consejo: con "..fmt(t).." pide carta (A), aún hay margen."
  elseif t<=6.5 then return "Consejo: con "..fmt(t).." pedir es arriesgado; valora plantarte (B)."
  else return "Consejo: con "..fmt(t).." plántate (B), casi seguro te pasas." end
 elseif G.phase=="bet" then return "Consejo: apuesta poco al principio; el 7,5 exacto paga doble." end end
local function drawGame() setColor(0.07,0.32,0.16);love.graphics.rectangle("fill",0,0,W,H)
 setColor(0.72,0.52,0.16);love.graphics.ellipse("fill",W/2,245,306,196); setColor(0.05,0.24,0.12);love.graphics.ellipse("fill",W/2,245,300,190)
 setColor(0,0,0,0.45);love.graphics.rectangle("fill",0,0,W,38); setColor(1,1,1)
 text("FICHAS "..G.chips,14,7,fonts.big); text(mode.name.." · "..diff.name..(mode.goal>0 and (" · meta "..mode.goal) or ""),150,10,fonts.small,"center",340)
 text("APUESTA "..G.bet,W-160,7,fonts.big); chipsDraw(430,58,G.bet)
 setColor(1,1,1); text("BANCA"..(#G.bank>0 and G.phase~="player" and (" · "..fmt(total(G.bank))) or ""),0,44,fonts.mid,"center",W)
 if #G.bank==0 then drawCard(274,72,92,118,nil,false) else
  for i,c in ipairs(G.bank) do drawCard(320-((#G.bank-1)*52)-46+(i-1)*104,72,92,118,c,G.phase~="player") end end
 setColor(0,0,0,0.55);love.graphics.rectangle("fill",70,202,500,92,10,10); setColor(1,1,1)
 local ly=210; for _,line in ipairs(G.log) do text(line,86,ly,fonts.small); ly=ly+18 end
 setColor(1,0.9,0.5); text(guide() or (G.phase=="player" and ("Llevas "..fmt(total(G.player)).." de 7,5") or ""),0,300,fonts.small,"center",W)
 if #G.player==0 then drawCard(274,330,92,118,nil,false) else
  for i,c in ipairs(G.player) do drawCard(320-((#G.player-1)*52)-46+(i-1)*104,330,92,118,c,true) end end
 setColor(1,1,1); text("TÚ"..(#G.player>0 and (" · "..fmt(total(G.player))) or ""),14,380,fonts.big)
 setColor(0,0,0,0.55);love.graphics.rectangle("fill",0,452,W,28); setColor(1,1,1)
 local prompt="Izq/Der apuesta · Arriba/Abajo ±25 · A repartir · B título"
 if G.phase=="player" then prompt="A pedir · B plantarse · X doblar · Y ayuda"
 elseif G.phase=="bank" then prompt="La banca juega…"
 elseif G.phase=="result" then prompt="A siguiente ronda · B título"
 elseif G.phase=="won" then prompt="¡META ALCANZADA! A título"
 elseif G.phase=="broke" then prompt="Sin fichas. A título" end
 text(prompt.."   "..BARAJAS.musicLabel(),0,457,fonts.small,"center",W) end
local function drawTitle() setColor(0.07,0.32,0.16);love.graphics.rectangle("fill",0,0,W,H)
 setColor(1,0.9,0.5);text("SIETE Y MEDIA",0,24,fonts.title,"center",W); setColor(1,1,1)
 text("Arriba/Abajo modo · Izq/Der banca: "..diff.name.." · A jugar",0,92,fonts.mid,"center",W)
 local y=128; for i,m in ipairs(MODES) do if i==modeSel then setColor(1,0.85,0.2);love.graphics.rectangle("fill",92,y-4,456,46,8,8);setColor(0,0,0)
  else setColor(0,0,0,0.35);love.graphics.rectangle("fill",92,y-4,456,46,8,8);setColor(1,1,1) end
  text(m.name,112,y,fonts.mid);text(m.desc,112,y+22,fonts.small);y=y+54 end
 setColor(1,1,1);text("A Jugar · X Baraja: "..deck.name.." · Y Tutorial",0,352,fonts.mid,"center",W)
 text(BARAJAS.musicLabel().." · B menú principal",0,386,fonts.small,"center",W)
 drawCard(120,404,52,66,{suit=1,rank=7},true); drawCard(190,404,52,66,{suit=2,rank=12},true); drawCard(400,404,52,66,nil,false) end
local function drawDecks() BARAJAS.drawDeckScreen(deckSel) end

local TUT={{"1. La idea","Acércate a 7,5 sin pasarte.","Figuras (sota, caballo, rey) valen 0,5.","El resto vale su número.","","7 + figura = siete y media, la mejor jugada."},
{"2. Apostar","Eliges apuesta en fichas y te dan una carta.","La banca recibe otra, boca abajo.","","A pide carta, B te plantas.","X dobla la apuesta: una carta y te plantas."},
{"3. La banca","Al plantarte, la banca descubre y pide","hasta acercarse a 7,5 o superarte.","Si se pasa, ganas. Si te pasas tú, pierdes.","","Empate: gana la banca (en Aprende, se devuelve)."},
{"4. Premios","Ganar paga tu apuesta.","El 7,5 exacto paga el doble de beneficio.","Llega a la meta de fichas del modo elegido.","","Empieza en Aprende jugando: te aconseja."}}
local function drawTutorial() setColor(0.05,0.20,0.10);love.graphics.rectangle("fill",0,0,W,H)
 local pg=TUT[tutPage];setColor(1,0.9,0.5);text(pg[1],0,54,fonts.big,"center",W);setColor(1,1,1)
 local y=130;for i=2,#pg do text(pg[i],0,y,fonts.mid,"center",W);y=y+34 end
 text("A siguiente · B atrás ("..tutPage.."/4)",0,420,fonts.mid,"center",W) end
local HELP={"SIETE Y MEDIA — baraja española de 40 cartas.","Figuras valen 0,5; el resto, su número.","Apuesta, recibe una carta y pide (A) o plántate (B).","X dobla con una sola carta: una más y te plantas.","La banca descubre su carta y pide hasta acercarse","a 7,5 o superarte, según su nivel de IA.","Pasarte de 7,5 pierde al momento.","Ganar paga 1 a 1; el 7,5 exacto, doble beneficio.","Empate: gana la banca, salvo en Aprende jugando.","L1/R1 volumen de la música · Select silencio.","Select+Start sale.  A/B volver."}
local function drawHelp() setColor(0.05,0.20,0.10);love.graphics.rectangle("fill",0,0,W,H)
 setColor(1,0.9,0.5);text("Cómo se juega",0,20,fonts.big,"center",W);setColor(1,1,1)
 local y=80;for _,l in ipairs(HELP) do text(l,52,y,fonts.mid);y=y+28 end end
local function modDraw() if screen=="title" then drawTitle() elseif screen=="decks" then drawDecks()
 elseif screen=="tutorial" then drawTutorial() elseif screen=="help" then drawHelp() elseif G then drawGame() end end
return { load=modLoad, update=modUpdate, draw=modDraw,
  getState=function() return G, screen end,
  api={ total=total, val=val, newGame=newGame, MODES=MODES, DIFFS=DIFFS,
    setAuto=function(v) if G then G.auto=v; G.fast=true end end } }

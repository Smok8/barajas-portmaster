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
local DECKS={{id="clasica",name="Clásica española",desc="Orla, figuras y palos tradicionales"},{id="minimal",name="Minimalista",desc="Limpia, palo grande"},{id="oscura",name="Oscura",desc="Fondo oscuro, dorados"}}
local mode,modeSel=MODES[1],1
local diff,diffSel=DIFFS[2],2
local deck,deckSel=DECKS[1],1
local fonts={}; local G=nil; local screen="title"; local tutPage=1; local helpFrom="title"
local music={vol=0.5,muted=false,src=nil}
local function saveOpts() pcall(function() love.filesystem.write("sieteymedia-opciones.txt",deck.id.." "..music.vol.." "..(music.muted and 1 or 0)) end) end
local function loadOpts() local ok,d=pcall(function() return love.filesystem.read("sieteymedia-opciones.txt") end)
 if ok and d then local id,v,m=d:match("(%S+)%s+([%d%.]+)%s+(%d)"); for i,x in ipairs(DECKS) do if x.id==id then deckSel=i;deck=x end end
  music.vol=math.max(0,math.min(1,tonumber(v) or 0.5)); music.muted=(m=="1") end end
-- Música generada por código: arpegio andaluz suave, sin assets de terceros.
local function makeMusic()
 local rate=22050; local secs=16; local sd=love.sound.newSoundData(rate*secs,rate,16,1)
 local chords={{110,164.81,220,261.63},{87.31,130.81,174.61,220},{98,146.83,196,246.94},{110,164.81,220,329.63}}
 local mel={440,523.25,659.25,523.25,587.33,440,392,440}
 for i=0,rate*secs-1 do local t=i/rate; local bar=math.floor(t/4)%4+1; local beat=t%4
  local idx=math.floor(beat*2)%4+1; local f=chords[bar][idx]; local lt=(beat*2)%1
  local env=math.exp(-lt*3)*0.16
  local mf=mel[(math.floor(t)%8)+1]; local menv=math.exp(-(t%1)*4)*0.05
  local s=(math.sin(2*math.pi*f*t)+0.35*math.sin(4*math.pi*f*t))*env+math.sin(2*math.pi*mf*t)*menv
  local fade=math.min(1,t/0.5,(secs-t)/0.5); sd:setSample(i,math.max(-1,math.min(1,s*fade))) end
 music.src=love.audio.newSource(sd,"static"); music.src:setLooping(true); music.src:setVolume(music.muted and 0 or music.vol); music.src:play()
end
local function setVol(d) music.vol=math.max(0,math.min(1,music.vol+d)); if music.vol>0 then music.muted=false end
 if music.src then music.src:setVolume(music.muted and 0 or music.vol) end; saveOpts() end
local function toggleMute() music.muted=not music.muted; if music.src then music.src:setVolume(music.muted and 0 or music.vol) end; saveOpts() end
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
local function pollInput() local now={a=false,b=false,x=false,y=false,l1=false,r1=false,select=false,start=false,left=false,right=false,up=false,down=false}
 for _,j in ipairs(love.joystick.getJoysticks()) do
  if j:isDown(4) then now.a=true end; if j:isDown(5) then now.b=true end
  if j:isDown(7) then now.x=true end; if j:isDown(6) then now.y=true end
  if j:isDown(8) then now.l1=true end; if j:isDown(9) then now.r1=true end
  if j:isDown(10) then now.select=true end; if j:isDown(11) then now.start=true end
  local hat=(j:getHatCount()>=1 and j:getHat(1)) or "c"; local lx=(j:getAxisCount()>=1 and j:getAxis(1)) or 0; local ly=(j:getAxisCount()>=2 and j:getAxis(2)) or 0
  if hat=="l" or hat=="lu" or hat=="ld" or lx<-0.45 then now.left=true end
  if hat=="r" or hat=="ru" or hat=="rd" or lx>0.45 then now.right=true end
  if hat=="u" or hat=="lu" or hat=="ru" or ly<-0.45 then now.up=true end
  if hat=="d" or hat=="ld" or hat=="rd" or ly>0.45 then now.down=true end end
 local kb=love.keyboard.isDown
 if kb("return") or kb("z") then now.a=true end; if kb("backspace") or kb("x") then now.b=true end
 if kb("c") then now.x=true end; if kb("v") then now.y=true end
 if kb("q") then now.l1=true end; if kb("e") then now.r1=true end; if kb("m") then now.select=true end
 if kb("left") then now.left=true end; if kb("right") then now.right=true end
 if kb("up") then now.up=true end; if kb("down") then now.down=true end
 local pr={}; for k,v in pairs(now) do pr[k]=v and not prevBtn[k] end; prevBtn,held=now,now; return pr end
local function handlePress(pr)
 if held.select and held.start then love.event.quit() end
 if pr.l1 then setVol(-0.1) end; if pr.r1 then setVol(0.1) end
 if pr.select and not held.start then toggleMute() end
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
function love.load() math.randomseed(os.time()); fonts.small=love.graphics.newFont(14); fonts.mid=love.graphics.newFont(18)
 fonts.big=love.graphics.newFont(26); fonts.title=love.graphics.newFont(54)
 for _,j in ipairs(love.joystick.getJoysticks()) do print("[sieteymedia] joystick:",j:getName(),j:getButtonCount()) end
 loadOpts(); local ok,err=pcall(makeMusic); print("[sieteymedia] v1 baraja="..deck.id.." musica="..tostring(ok).." "..tostring(err or "")) end
function love.update(dt) local pr=pollInput(); handlePress(pr)
 if screen=="game" and G then
  if G.auto and G.phase=="bet" then deal() elseif G.auto and G.phase=="player" then if total(G.player)<6 then hit() else bankPlay() end
  elseif G.auto and G.phase=="result" then nextRound() end
  if G.phase=="bank" then G.timer=G.timer-dt; if G.timer<=0 then bankStep() end end end end
local function setColor(r,g,b,a) love.graphics.setColor(r,g,b,a or 1) end
local function text(s,x,y,font,align,w) love.graphics.setFont(font or fonts.mid)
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
  if card.rank>=10 then text("0,5", x + w - 34, y + 6, fonts.small) end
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
 text(prompt.."   Musica "..(music.muted and "off" or math.floor(music.vol*100).."%").." L1/R1 · Select silencio",0,457,fonts.small,"center",W) end
local function drawTitle() setColor(0.07,0.32,0.16);love.graphics.rectangle("fill",0,0,W,H)
 setColor(1,0.9,0.5);text("SIETE Y MEDIA",0,24,fonts.title,"center",W); setColor(1,1,1)
 text("Arriba/Abajo modo · Izq/Der banca: "..diff.name.." · A jugar",0,92,fonts.mid,"center",W)
 local y=128; for i,m in ipairs(MODES) do if i==modeSel then setColor(1,0.85,0.2);love.graphics.rectangle("fill",92,y-4,456,46,8,8);setColor(0,0,0)
  else setColor(0,0,0,0.35);love.graphics.rectangle("fill",92,y-4,456,46,8,8);setColor(1,1,1) end
  text(m.name,112,y,fonts.mid);text(m.desc,112,y+22,fonts.small);y=y+54 end
 setColor(1,1,1);text("A Jugar · X Baraja: "..deck.name.." · Y Tutorial",0,352,fonts.mid,"center",W)
 text("Musica  Música "..(music.muted and "silenciada" or math.floor(music.vol*100).."%").." · L1/R1 volumen · Select silencio",0,386,fonts.small,"center",W)
 drawCard(120,404,52,66,{suit=1,rank=7},true); drawCard(190,404,52,66,{suit=2,rank=12},true); drawCard(400,404,52,66,nil,false) end
local function drawDecks() setColor(0.07,0.32,0.16);love.graphics.rectangle("fill",0,0,W,H)
 setColor(1,0.9,0.5);text("Elige baraja",0,26,fonts.big,"center",W); local x=70
 for i,d in ipairs(DECKS) do if i==deckSel then setColor(1,0.85,0.2);love.graphics.rectangle("fill",x-8,78,166,58,8,8);setColor(0,0,0)
  else setColor(0,0,0,0.35);love.graphics.rectangle("fill",x-8,78,166,58,8,8);setColor(1,1,1) end
  text(d.name,x-8,84,fonts.small,"center",166);text(d.desc,x-8,106,fonts.small,"center",166);x=x+178 end
 local prev={{suit=1,rank=12},{suit=2,rank=11},{suit=3,rank=10},{suit=4,rank=1}}
 for i,c in ipairs(prev) do drawCard(52+(i-1)*112,180,92,118,c,true) end; drawCard(500,180,92,118,nil,false)
 setColor(1,1,1);text("Izq/Der cambia (se guarda) · A/B volver",0,420,fonts.mid,"center",W) end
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
function love.draw() if screen=="title" then drawTitle() elseif screen=="decks" then drawDecks()
 elseif screen=="tutorial" then drawTutorial() elseif screen=="help" then drawHelp() elseif G then drawGame() end end
_G.SIETE={total=total,val=val,newGame=newGame,getState=function() return G,screen end,getMusic=function() return music end,
 setAuto=function(v) if G then G.auto=v;G.fast=true end end,MODES=MODES,DIFFS=DIFFS}

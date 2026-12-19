# Mus para PortMaster — cómo se hizo (POC v1, 2026-12-18)

## Por qué propio

No hay un port libre claro de mus para PortMaster: lo que se encuentra
son prototipos Unity/Unreal y un SUMUS en Java viejo. En vez de portar
eso, juego propio en LÖVE 11.5 (runtime `love_11.5` de PortMaster, como
Lady Bug / Not Tetris 2): un solo `main.lua` (~900 líneas), baraja
española dibujada por código, sin assets de terceros, sin shaders y sin
audio (nada que la Mali o el firmware puedan rechazar). Código y
gráficos de Smok, MIT.

## Reglas implementadas (8 reyes)

- Baraja de 40: oros, copas, espadas, bastos; 1-7, sota, caballo, rey.
  **Los 3 cuentan como reyes y los 2 como ases** en todo (grande, chica,
  pares y juego; en la carta se marca `3=R` / `2=1`).
- 4 jugadores: tú (abajo) + compañero IA (arriba) contra dos rivales IA.
  Reparte uno por mano, la mano rota; se habla desde la mano.
- **Mus/descarte**: votación en orden; si alguien corta se juega. Si hay
  mus, cada uno descarta 1-4 y roba; se repite la votación. Si se acaba
  el mazo, se barajan los descartes.
- **Grande, chica, pares, juego/punto** en ese orden, con anuncio de
  pares/juego. Pares: duples 3 > medias 2 > pareja 1 (cuatro iguales =
  duples), solo hablan quienes tienen; si solo un equipo tiene, puntos
  directos al tanteo. Juego: 31 lo mejor (vale 3), luego 32, 40, 37…33
  (valen 2); figuras y 3 valen 10, el 2 vale 1. Sin juego de nadie:
  punto, suma más alta, vale 1. Empate de lance: gana el equipo de la
  mano.
- **Apuestas** por lance: paso, envido (mínimo 2, cantidad ajustable),
  quiero, no quiero, subida y órdago. No querido paga 1 o la apuesta
  anterior si hubo subida. En paso: grande/chica/punto 1, pares/juego
  sus puntos. Envido querido: la apuesta más los puntos de pares/juego
  del ganador. Órdago querido: quien gane el lance gana la partida.
  Simplificación declarada: responde cada rival por turno y el «no
  quiero» solo cierra cuando lo dicen los dos.
- **Tanteo a 40**, aplicado en orden grande→juego y parando al llegar;
  pantalla de tanteo con las cuatro manos descubiertas.

## IA (límites honestos)

Heurística por lance: fuerza 0-1 según reyes/ases, tipo de pares y
juego; envida 2-4 con mano fuerte, quiere según fuerza y cantidad,
sube solo con mano muy fuerte, órdago raro y solo cerca del final,
farol ocasional (~4 %). En el mus corta con 31/32, duples, medias de
reyes o 3 reyes; al descartar guarda reyes, pares, ases y cartas de
juego. **No hace ni entiende señas, no recuerda manos ni cuenta
cartas, y el compañero no se coordina contigo**: decide solo con su
mano. Es una POC jugable, no un mus de bar.

## Controles (una sola fuente, crudos H700)

B=4, A=5, X=6, Y=7, Select=10, Start=11 + cruceta por hat/ejes; sin
mezclar la API gamepad SDL (lección Not Tetris 2 v1). Rótulos físicos:
A confirma/mus/marca, B corta/paso/no quiero, X envido/quiero y en el
descarte descarta y roba, Y órdago (ayuda en el título), cruceta elige
y ajusta la cantidad, **Select+Start sale** (también en el juego, sin
depender de gptokeyb). Teclado de respaldo para escritorio: flechas,
Enter/Z=A, Retroceso/X=B, C=X, V=Y.

## UI 640×480

Mesa verde, compañero y rivales de espaldas con el turno resaltado,
panel central con lance, apuesta y registro de la mesa, menú de
apuesta, prompt de controles siempre visible, resumen de tu mano
(reyes/ases/pares/juego) y tus 4 cartas grandes (92×118) con rango,
palo dibujado y nombre del palo. Portada propia generada con PIL
(`mus/cover.png`), captura real del harness como `screenshot.png`.

## Prueba en Oracle (antes de entregar)

Copia en `~/mise-test/mus/` del Oracle, contenedor desechable
`mise-love-test` (Debian trixie, LÖVE 11.5) bajo Xvfb 640×480, harness
solo en esa copia (`oracle-test/harness.lua`, mando falso 17 botones /
4 ejes / 1 hat; **no va en el zip**, verificado por diff). 25 PASS:
reglas unitarias (duples de reyes+ases, 31 vale 3, medias de reyes,
punto, cuatro reyes), título→ayuda→volver, B en título no sale,
A→mus, B corta→grande, cruceta ajusta cantidad, X envido 3 y responde
la IA, descarte con cruceta/A/X, Y órdago respondido por la IA,
**partida automática completa hasta 40** (8 manos, 45-34 con semilla
fija) y A en fin de partida→título. Capturas en `oracle-test/shots/`.

Fallos cazados en la prueba: la IA escalaba envidos 5→10→15 (partidas
de 5 manos y 21 puntos en una mano) → envidos 2-4 y subida +2 con mano
muy fuerte; flechas ←→ sin glifo en la fuente por defecto → texto;
registro tapado por el menú de apuesta → truncado seguro UTF-8.

No prueba: rótulos físicos reales, hat/ejes del mando real, Mali ni
Knulli/ROCKNIX; eso lo confirma la RG40XX H. El log
(`mus/log.txt`) registra el joystick detectado y cada acción de mesa.

## Paquete

`mus-portmaster-v1.zip` (97 KB): `Mus.sh` (lanzador tipo Lady Bug, busca
`mus/gamedata/main.lua`, log en `mus/log.txt`), `port.json` (schema
version 4, sin reqs), `gameinfo.xml`, `README.md`, `screenshot.png` y
`mus/` con portada, `gamedata/` y licencia. Validador
`autoinstall-check.py`: **OK**. MD5 en el informe de entrega.
Instalación: copiar el zip en `ports/autoinstall` y abrir PortMaster.
Sin publicar en el canal: primero su prueba en hardware.

## v3 (2026-12-18): selector de barajas

Smok pidió elegir tipos de baraja con dibujitos más parecidos a la
española original. Tres barajas dibujadas por código, sin assets de
terceros: **Clásica española** (orla doble, corona/caballo/gorra en
figuras, oro con orla de puntos, copa con pie, espada con guarda y
pomo, basto con nudos), **Minimalista** (palo grande sin adornos) y
**Oscura** (fondo oscuro, dorados/rojos). Pantalla «Elige baraja» con
X en el título, vista previa rey de oros/caballo de copas/sota de
espadas/as de bastos + dorso, izq/der cambia y **se guarda** en
`mus-baraja.txt` (love.filesystem, identity `mus`). Enviado por el bot
solo completo con descripción completa, sin parche, a petición de
Smok. Oracle: harness ampliado (X→decks, der→minimal guardada,
der→oscura guardada, izq×2→clásica, A→título) + partida completa,
**ALL PASS**; capturas `oracle-test/shots-v3/` revisadas a ojo.
`mus-portmaster-v3.zip` MD5 `add9da2e7b9202a8d55bc62277d03772`,
validador OK. Publicado en el canal el 2026-12-18.

# Siete y media — cómo se hizo

Juego propio de Smok en LÖVE 11.5 para PortMaster (runtime `love_11.5`),
a partir del Mus v3: misma baraja española dibujada por código (clásica,
minimalista, oscura), mismos controles crudos H700 corregidos
(A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11).

Reglas: 40 cartas, figuras 0,5. Apuestas con fichas, pedir/plantarse,
doblar con una carta, banca IA Fácil/Normal/Pro, 7,5 exacto paga doble
beneficio. Modos: Aprende jugando (consejos, empate devuelve, meta 200),
Clásico (meta 300), Rápido (meta 150), Mesa libre. Tutorial 4 páginas.

Música: generada por código al arrancar (SoundData, arpegio andaluz de
16 s en bucle, sin assets). L1/R1 volumen, Select silencio; volumen,
silencio y baraja se guardan en `sieteymedia-opciones.txt`. Si el audio
falla, pcall lo aisla y el juego sigue.

Prueba Oracle: contenedor `mise-love-test` Xvfb 640x480, mando falso,
22 PASS (reglas, volumen/mute, tutorial, barajas, apuesta, pedir,
plantarse, banca, doblar, partida automática hasta ruina/meta).
Audio dummy en Oracle (ALSOFT_DRIVERS=null): no prueba altavoz Knulli
ni rótulos físicos; publicado en el canal el 2026-12-18.

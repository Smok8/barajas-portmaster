# Barajas v2 — cómo se ha hecho

Propuesta de Smok (2026-12-22): mejorar Mus, Mus del pueblo y
Siete y media, música en cada juego, cartas no minimalistas mejores y
algún diseño más, tres juegos nuevos de baraja española y menú principal
que centralice todo en una versión v2 única. Aprobada tal cual con
Brisca, Escoba y Cinquillo como juegos nuevos.

## Arquitectura

Un solo paquete LÖVE (`barajas/gamedata/`) con núcleo compartido en
`main.lua` y un módulo por juego en `games/`:

- `main.lua` — menú principal (rejilla 2×3), entrada única (botones
  crudos H700 A=4 B=5 Y=6 X=7 L1=8 R1=9 Select=10 Start=11 + hat/ejes,
  flancos calculados una vez por frame y compartidos), 5 barajas
  dibujadas por código, música y efectos generados por código,
  opciones guardadas (`barajas-v2.txt`: baraja, volumen, silencio y
  veces abierto cada juego). L1/R1 volumen, Select silencio,
  Select+Start sale, B en el título de un juego vuelve al menú.
- `games/mus.lua`, `games/pueblo.lua`, `games/siete.lua` — los juegos
  v3/v1/v1 anteriores convertidos en módulos por `transform_old.py`
  sin tocar su lógica: se sustituyen barajas, música, entrada y dibujo
  de cartas por el núcleo y `love.load/update/draw` pasan a ser
  `load/update/draw` de la tabla devuelta. Así conservan modos, IA,
  tutoriales y tanteos.
- `games/nuevos.lua` — Brisca, Escoba y Cinquillo escritos para la v2
  sobre la misma API del núcleo (`BARAJAS.poll/drawCard/text/sfx`).

## Música

Antes solo Siete y media tenía, con amplitud ~0,2 y volumen por
defecto 0,5: al 100 % se oía bajita. Ahora cada juego (y el menú)
tiene tema propio generado por código —progresión, melodía y tempo
distintos, bajo + arpegio + melodía—, generado al entrar (16 s,
22050 Hz, cacheado) y **normalizado con pico 0,9**. Volumen por
defecto 0,8, compartido y guardado. Efectos cortos generados:
seleccionar, jugar carta, repartir, ganar y perder. Todo con pcall:
si el audio falla, el juego sigue.

## Cartas

Cinco diseños originales dibujados por código, sin copiar barajas
comerciales: clásica española (orla y esquinas), minimalista, oscura,
**del taller** (madera, fieltro verde, monograma S en el dorso) y
**fiesta** (borde de colores y dorso de confeti). Mejoras sobre v1:
figuras más trabajadas (rey con corona, barba y manto; caballo con
crin, oreja y brida; sota con gorra, cara y pañuelo) sobre panel con
tinte del palo, pips con disposición tradicional para 2–7, palos con
más detalle (vino y asas en copas, borla en espadas, hojas en bastos,
orla de puntos en oros) y dorsos propios por diseño. En Mus y Mus del
pueblo se mantienen las anotaciones =R / =1.

## Juegos nuevos

- **Brisca**: tú contra IA, 3 cartas, triunfo descubierto, valores
  As 11, Tres 10, Rey 4, Caballo 3, Sota 2; roba quien gana la baza.
- **Escoba**: captura sumando 15 (sota 8, caballo 9, rey 10), escobas,
  puntos por cartas, oros, siete de oros y sietes; partida a 11.
  Selección de carta y de combinación con cruceta + A, B cancela.
- **Cinquillo**: tú contra tres IA, 10 cartas, empieza el 5 de oros,
  secuencias por palo, pasa quien no puede poner.

Cada uno con título, modos, ayuda (Y) y fin de partida, como los
demás. Reglas simplificadas documentadas en su propia ayuda.

## Paquete

`Barajas.sh` + `barajas/` (gamedata, cover.png, licenses), port.json
versión de esquema 4, gameinfo.xml, README y screenshot del menú.
Portada dibujada por código con PIL (`make_cover.py`). Empaquetado
con `build.py`; validación con el validador autoinstall del taller.

## Pruebas

- Oracle con mando falso (harness.lua, solo copia de prueba): menú,
  navegación, cambio de baraja con guardado, volumen/silencio,
  entrar/salir de los seis juegos, tutorial y barajas del Mus,
  partida automática de Mus hasta el tanteo, rondas automáticas de
  Siete y media y avance automático de los tres juegos nuevos,
  con capturas de cada pantalla.
- El Oracle prueba la lógica; rótulos físicos, audio real de Knulli y
  legibilidad los confirma la RG40XX H.

## Pendiente

- Veredicto en hardware favorable: la v2 se publicó en canal/repo/índice
  el 2026-12-22.

## v2.1 — pantalla de carga retro (2026-12-22, noche)

Smok pidió una pantalla de carga al estilo de los juegos antiguos;
la v2 enviada por el bot no la traía. La v2.1 la añade solo al
arrancar (sin micro-pantallas al entrar a cada juego, para no alargar
la navegación):

- Estilo microordenador/cinta dibujado por código, sin shaders ni
  assets: franjas laterales que corren (rojo/cian y amarillo/azul,
  como cargando de casete), `LOAD "BARAJAS",8,1`, título, los cuatro
  ases revelándose por palos (dorso hasta su turno, con la baraja
  elegida), barra de progreso por bloques de colores, porcentaje,
  líneas de terminal (`READY.` / `FOUND BARAJAS`), cursor parpadeante
  y scanlines suaves.
- Dura 1,9 s; se salta con A o Start a partir de 0,35 s (vale
  mantener pulsado) y el toque se consume: no se cuela al menú ni
  entra en un juego. Select+Start sigue saliendo y L1/R1/Select
  ajustan volumen/silencio durante la carga.
- La música del menú arranca al terminar la carga, así la generación
  del tema no congela la animación. Opciones y guardado intactos
  (mismo `barajas-v2.txt`).
- Versión visible v2.1 en menú, README, port.json, Barajas.sh y
  screenshot del paquete; `build.py` genera
  `barajas-portmaster-v2.1.zip` y comprueba que la pantalla de carga
  está en el código. La v2 ya enviada se conserva intacta. Zip
  completo (el autoinstall de PortMaster no admite parche parcial
  fiable).

### Pruebas v2.1

- El SSH al Oracle quedó bloqueado por egress en la sesión que hizo
  la v2.1 (403), así que la regresión corrió en local con el mismo
  LÖVE 11.5, Xvfb 640×480, audio dummy y el mismo harness con mando
  falso: **52 PASS, FAILS=0**, exit 0. Incluye carga al arrancar,
  captura a mitad (`shots-v2.1/loading.png`), fin natural de la carga
  con tema del menú, salto con A y con Start sin entrar en juego, y
  la regresión completa de los seis juegos (menú, barajas, volumen,
  tutorial/ayudas, partidas automáticas).
- Captura del menú posterior en `shots-v2.1/menu.png` (también es el
  `screenshot.png` del paquete).
- Validador autoinstall del taller sobre el zip v2.1: ver informe.
- Veredicto en la RG40XX H favorable («Chulísimo»): la v2.1 sustituye
  a la v2 en el canal y se suma como release v2.1, conservando la v2.
  En el futuro se meterán más juegos sobre el mismo núcleo.

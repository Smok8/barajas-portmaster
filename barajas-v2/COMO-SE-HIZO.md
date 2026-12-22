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
  legibilidad los confirma la RG40XX H de Smok.

## Pendiente

- Publicada en canal y repo el 2026-12-22 tras el visto bueno en
  hardware. ROCKNIX sin probar.

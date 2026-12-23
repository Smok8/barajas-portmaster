# Barajas para PortMaster — cómo se hizo la colección

Tres juegos de cartas españoles propios, hechos desde cero en
**LÖVE 11.5** el 2026-12-18 y publicados en el canal de Smok ese día.
No son ports: no había un mus libre claro para PortMaster, así que se
escribieron. Cada juego lleva su propio `COMO-SE-HIZO.md` en su
carpeta; esto es el resumen de la base común.

## Base común

- **Un solo `main.lua` por juego**, sin assets: la baraja española se
  dibuja por código (oros, copas, espadas, bastos; 1-7, sota, caballo,
  rey) en 3 estilos — clásica española, minimalista y oscura — y la
  elección se guarda entre sesiones.
- **640×480** exacto, sin shaders (nada que la Mali pueda rechazar) y
  runtime `love_11.5` de PortMaster: el zip solo lleva el juego.
- **Controles de una sola fuente**: botones crudos H700, sin mezclar la
  API gamepad de SDL (lección aprendida en otros ports: mezclarlas
  duplica eventos y cierra el juego). Rótulos físicos en los README.
- **Tutorial dentro del juego** y modo **Aprende jugando** con consejos
  en mesa: la colección está pensada también para quien no sabe jugar.
- **IA heurística honesta**: valora su mano y farolea un poco según el
  nivel (Fácil/Normal/Pro); no recuerda manos ni cuenta cartas.

## Los tres juegos

- **Mus v3** ([mus/COMO-SE-HIZO.md](mus/COMO-SE-HIZO.md)): mus a 8
  reyes (los 3 cuentan como reyes y los 2 como ases), compañero IA
  contra dos rivales IA, 5 modos, tanteo a 40. La v1 era el juego
  base; la v2 añadió modos, niveles de IA y tutorial tras corregir los
  controles cruzados en hardware; la v3, el selector de barajas.
- **Mus del pueblo v1**
  ([mus-del-pueblo/COMO-SE-HIZO.md](mus-del-pueblo/COMO-SE-HIZO.md)):
  homenaje al mus pueblerino de los 90 hecho desde el Mus propio, sin
  descargar ni ejecutar ningún binario antiguo y sin copiar código,
  gráficos ni textos: 8 personajes originales, torneo y señas.
- **Siete y media v1**
  ([siete-y-media/COMO-SE-HIZO.md](siete-y-media/COMO-SE-HIZO.md)):
  contra la banca IA, apuestas con fichas, doblar y música de fondo
  generada por código (arpegio en bucle, sin assets de audio).

## Pruebas

Cada juego se probó antes de entregar en un contenedor LÖVE 11.5 bajo
Xvfb 640×480 con mando falso recorriendo título, tutorial, partida
completa automática y salida (detalle y PASS en cada
`COMO-SE-HIZO.md`). Eso prueba la lógica y los estados; los rótulos
físicos y el altavoz los confirma la consola real. Los tres se
publicaron en el canal el 2026-12-18 (Mus /384, Mus del pueblo /386,
Siete y media /388 en t.me/smok008).

## Qué puede venir

Más juegos de baraja española sobre la misma base (candidatos
naturales: brisca, tute, escoba, cinquillo…), señas también en el Mus
clásico, sonido en el mus y mejoras de IA. Cada juego nuevo entra como
carpeta propia con su README de cómo se juega y su cómo se hizo.

## Barajas v2 y v2.1 (2026-12-22)

La colección pasó a un solo paquete con menú principal y núcleo
compartido, sumando Brisca, Escoba y Cinquillo, música normalizada en
todos los juegos y dos barajas nuevas (del taller y fiesta). La v2.1,
esa misma noche, añadió la pantalla de carga retro estilo
microordenador de cinta al arrancar (1,9 s, saltable con A/Start).
Detalle completo, arquitectura y pruebas en
[barajas-v2/COMO-SE-HIZO.md](barajas-v2/COMO-SE-HIZO.md). Las carpetas
y zips anteriores se conservan tal cual, y en el futuro se meterán
más juegos sobre el mismo núcleo.

## Barajas v3 (2026-12-23)

Diez juegos: entran Tute, Chinchón, Pocha y Burro en
`games/v3.lua`, menú principal rediseñado en rejilla 2×5 y
melodías el doble de largas (32 s con frases que varían). Detalle
completo, reglas de cada juego y pruebas en
[barajas-v3/COMO-SE-HIZO.md](barajas-v3/COMO-SE-HIZO.md). Confirmado
en RG40XX H/Knulli y publicado en canal y repo el 2026-12-23; en el
futuro se meterán más juegos sobre el mismo núcleo.

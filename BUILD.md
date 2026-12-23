# Cómo se empaqueta cada juego

No hay compilación: LÖVE 11.5 lo aporta el runtime `love_11.5` de
PortMaster. Cada carpeta de juego es el paquete tal cual; el zip de la
release se hace comprimiendo su contenido **en la raíz del zip**
(lanzador `.sh`, `port.json`, `gameinfo.xml`, `README.md`,
`screenshot.png` y la carpeta del juego con `cover.png`,
`gamedata/main.lua`, `gamedata/conf.lua` y `licenses/`).

Notas de la casa:

- `port.json` lleva `"version": 4` fijo: es la versión de esquema de
  PortMaster, no la del juego. La versión del juego va en el nombre
  del zip (`mus-portmaster-v3.zip`, etc.). Un valor mayor que 4 hace
  que el autoinstall falle sin extraer.
- `attr.reqs` es para requisitos de hardware, no para runtimes: estos
  juegos no piden ninguno (`"reqs": []`).
- Antes de publicar un zip se pasa el validador de autoinstall de la
  casa y se comprueba el MD5 del zip final; los MD5 de la primera
  release están en [RELEASE.md](RELEASE.md).
- Las capturas y portadas (`screenshot.png`, `cover.png`, 640×480) van
  dentro de cada zip. En el repo pueden subirse a `screenshots/` desde
  la web de GitHub.
- Para probar en escritorio: `love <carpeta>/gamedata` con LÖVE 11.5,
  o el zip en `ports/autoinstall` de una consola con PortMaster.

## Barajas v2 / v2.1 (paquete único)

La v2.1 vive en `barajas-v2/` (la v2 era el mismo paquete sin la
pantalla de carga retro): un solo paquete LÖVE con núcleo
compartido (`barajas/gamedata/main.lua`) y un módulo por juego en
`barajas/gamedata/games/` (mus, pueblo, siete, nuevos). El zip de la
release v2.1 se hace comprimiendo el contenido de `barajas-v2/` en la
raíz del zip, sin el `COMO-SE-HIZO.md` de la carpeta. Antes de
publicar: validador autoinstall de la casa y regresión LÖVE 640×480
con mando falso recorriendo menú y los seis juegos.

## Barajas v3 (diez juegos)

La v3 vive en `barajas-v3/`: mismo núcleo que la v2.1 con un módulo
más, `games/v3.lua` (Tute, Chinchón, Pocha y Burro), menú en
rejilla 2×5 y temas de 32 s. El zip de la release v3 se hace
comprimiendo el contenido de `barajas-v3/` en la raíz del zip, sin
el `COMO-SE-HIZO.md` de la carpeta. Antes de publicar: validador
autoinstall de la casa y regresión LÖVE 640×480 con mando falso
(85 comprobaciones en local y en servidor ARM, con partidas
completas de los cuatro juegos nuevos).

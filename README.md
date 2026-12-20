# 🃏 Barajas para PortMaster

Juegos de cartas españoles propios de **Smok** en **LÖVE 11.5** para
consolas PortMaster (probados pensando en la RG40XX H, 640×480, mando):
baraja española dibujada por código, sin assets de terceros, sin
conexión y con IA para jugar solo. Código y gráficos **MIT**.

La idea de la colección: ir sumando juegos de baraja española
(tradicionales y de pueblo) y mejorar los que ya están, todos con la
misma base — 3 barajas a elegir (clásica española, minimalista y
oscura), tutorial dentro del juego y controles de mando de verdad.

## 📸 Capturas

| Mus | Mus del pueblo | Siete y media |
|---|---|---|
| ![Mus](screenshots/mus.png) | ![Mus del pueblo](screenshots/mus-del-pueblo.png) | ![Siete y media](screenshots/siete-y-media.png) |

## 🎴 Los juegos

| Juego | Versión | Qué es | Cómo se juega |
|---|---|---|---|
| [Mus](mus/README.md) | v3 | Mus a 8 reyes: tú y tu compañero IA contra dos rivales IA. 5 modos (Aprende jugando, Clásico 8/4 reyes, Rápido, Sin mus), IA Fácil/Normal/Pro y tutorial. | [mus/README.md](mus/README.md) |
| [Mus del pueblo](mus-del-pueblo/README.md) | v1 | Mus pueblerino con 8 personajes originales, torneo semifinal/final, partidas a 3 o 5 juegos y señas del compañero. Homenaje inspirado en el mus de los 90, sin código ni assets de ningún juego comercial. | [mus-del-pueblo/README.md](mus-del-pueblo/README.md) |
| [Siete y media](siete-y-media/README.md) | v1 | Siete y media contra la banca IA: apuestas con fichas, doblar, 7,5 exacto paga doble, modos y música generada por código. | [siete-y-media/README.md](siete-y-media/README.md) |

## 📦 Instalación

Descarga el zip del juego que quieras desde
[Releases](../../releases), cópialo en `ports/autoinstall` de la SD,
abre PortMaster y se instala solo. Usa el runtime `love_11.5` que ya
trae PortMaster: no hay que instalar nada más.

Zips de la primera release y sus MD5 en [RELEASE.md](RELEASE.md).

## 🎮 Controles (rótulos físicos H700)

Comunes a la colección, con matices por juego en su README:

- **Cruceta**: elegir carta, modo, compañero o apuesta.
- **A**: confirmar / pedir carta / marcar para descartar.
- **B**: atrás / paso / no quiero / plantarse.
- **X**: envido/quiero en el mus; doblar en siete y media; en el título,
  elegir baraja.
- **Y**: órdago en el mus; en el título, tutorial.
- **Select+Start**: salir.

## 🗂️ Estructura del repo

El **código vive en el repo** y los **zips jugables en Releases**:

```text
mus/             Mus v3 (código LÖVE + lanzador PortMaster)
mus-del-pueblo/  Mus del pueblo v1
siete-y-media/   Siete y media v1
screenshots/     capturas y portadas de cada juego (SVG 640×480)
```

Cada carpeta es el paquete PortMaster tal cual (lanzador `.sh`,
`port.json`, `gameinfo.xml` y `gamedata/` con `main.lua`), más su
README de cómo se juega y su `COMO-SE-HIZO.md` con el proceso, las
pruebas y los límites honestos de la IA. Para añadir un juego nuevo:
carpeta nueva con la misma estructura y fila en la tabla de arriba.

Cómo se empaqueta cada zip: [BUILD.md](BUILD.md). ·
Cómo se hizo la colección: [COMO-SE-HIZO.md](COMO-SE-HIZO.md).

## 📜 Licencia

MIT (ver [LICENSE](LICENSE)). La baraja y los personajes se dibujan
por código; no se incluye ningún asset de terceros. El motor LÖVE 11.5
lo aporta el runtime de PortMaster (zlib).

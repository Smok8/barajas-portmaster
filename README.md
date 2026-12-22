# 🃏 Barajas v2.1 para PortMaster

![Portada de Barajas v2.1](screenshots/barajas-v2-cover.png)

Seis juegos de cartas españoles propios de **Smok** en **LÖVE 11.5**
para consolas PortMaster, en un solo paquete con menú principal:
**Mus**, **Mus del pueblo**, **Siete y media**, **Brisca**, **Escoba**
y **Cinquillo**. Baraja española dibujada por código, música generada
por código, sin assets de terceros, sin conexión y con IA para jugar
solo. Código, gráficos y música **MIT**.

Probado en RG40XX H con Knulli (640×480, mando). ROCKNIX sin probar.

## 📸 Capturas

| Carga retro v2.1 | Menú principal | Brisca |
| :---: | :---: | :---: |
| [![Carga retro](screenshots/barajas-v2-loading.png)](screenshots/barajas-v2-loading.png) | [![Menú](screenshots/barajas-v2-menu.png)](screenshots/barajas-v2-menu.png) | [![Brisca](screenshots/barajas-v2-brisca.png)](screenshots/barajas-v2-brisca.png) |
| **Escoba** | **Cinquillo** | **Las cinco barajas** |
| [![Escoba](screenshots/barajas-v2-escoba.png)](screenshots/barajas-v2-escoba.png) | [![Cinquillo](screenshots/barajas-v2-cinquillo.png)](screenshots/barajas-v2-cinquillo.png) | [![Barajas](screenshots/barajas-v2-barajas.png)](screenshots/barajas-v2-barajas.png) |

Capturas reales del paquete v2.1 en regresión LÖVE 640×480 con mando
falso; la portada va dibujada por código.

## ✨ Qué trae la v2.1

- **Pantalla de carga retro al arrancar** 📼, estilo microordenador de
  cinta: franjas laterales que corren, `LOAD "BARAJAS",8,1`, los cuatro
  ases revelándose, barra de progreso por bloques con porcentaje y
  `READY.` Dura 1,9 s, se salta con **A** o **Start** sin que el toque
  se cuele al menú, y la música entra al acabar la carga.

## ✨ Qué trajo la v2

- **Menú principal único** que centraliza los seis juegos; **B** en el
  título de cada juego vuelve al menú, sin salir del paquete.
- **Tres juegos nuevos**: Brisca (bazas y triunfo, a pasar de 60),
  Escoba (capturar sumando 15, partida a 11 puntos) y Cinquillo
  (secuencias por palo, tú contra tres IA, empieza el 5 de oros).
  Cada uno con modos, ayuda con **Y** y consejo con **X**.
- **Mus, Mus del pueblo y Siete y media** reutilizados como módulos
  sin tocar su lógica: modos, IA, tutoriales y tanteos intactos.
- **Música en todos los juegos**: un tema generado por código por
  juego, normalizado para que se oiga bien —la de Siete y media
  sonaba bajita—, más efectos de jugar, repartir, ganar y perder.
  **L1/R1** volumen y **Select** silencio, guardado entre sesiones.
- **Cinco barajas dibujadas por código**: clásica española,
  minimalista, oscura y dos nuevas, **del taller** (madera y fieltro)
  y **fiesta** (colores y confeti). Figuras —sota, caballo y rey—
  más trabajadas y pips con disposición tradicional. La elección se
  guarda y vale para todos los juegos.

## 🎴 Los juegos

| Juego | Qué es |
|---|---|
| Mus | Mus a 8 reyes: tú y tu compañero IA contra dos rivales IA, envidos y órdago. |
| Mus del pueblo | Mus pueblerino con 8 personajes originales, torneo y señas del compañero. |
| Siete y media | Contra la banca IA: apuestas con fichas, doblar y 7,5 exacto que paga doble. |
| Brisca | Bazas y triunfo contra la IA; valores As 11, Tres 10, Rey 4, Caballo 3, Sota 2. |
| Escoba | Captura de la mesa sumando 15 (sota 8, caballo 9, rey 10), escobas y puntos por cartas, oros y sietes. |
| Cinquillo | Secuencias por palo contra tres IA; quien no puede poner, pasa. |

Cada juego explica sus reglas en su tutorial (**Y**) y en pantalla
durante la partida.

## 📦 Instalación

Descarga `barajas-portmaster-v2.1.zip` desde
[Releases](../../releases), cópialo en `ports/autoinstall` de la SD,
abre PortMaster y se instala solo. Usa el runtime `love_11.5` que ya
trae PortMaster: no hay que instalar nada más.

Las releases anteriores (v2 sin pantalla de carga, y Mus v3,
Mus del pueblo v1 y Siete y media v1 en zips separados) se conservan
en Releases y en sus carpetas.

## 🎮 Controles (rótulos físicos H700)

- **Cruceta**: elegir juego, modo y carta.
- **A**: confirmar / jugar; en la carga, saltarla (también **Start**).
  **B**: atrás; en el título de un juego,
  volver al menú principal.
- **X**: cambiar de baraja en el menú y en el título; consejo en los
  juegos nuevos.
- **Y**: tutorial / ayuda en cada juego.
- **L1/R1**: volumen de la música. **Select**: silencio.
- **Select+Start**: salir del paquete.

## 🗂️ Estructura del repo

El **código vive en el repo** y los **zips jugables en Releases**:

```text
barajas-v2/      paquete v2.1 único (seis juegos, menú y núcleo)
mus/             Mus v3 (versión anterior, conservada)
mus-del-pueblo/  Mus del pueblo v1 (conservada)
siete-y-media/   Siete y media v1 (conservada)
screenshots/     capturas y portadas
```

Cómo se hicieron la v2 y la v2.1: [barajas-v2/COMO-SE-HIZO.md](barajas-v2/COMO-SE-HIZO.md).
Cómo se empaqueta: [BUILD.md](BUILD.md). ·
Releases y MD5: [RELEASE.md](RELEASE.md).

## 📜 Licencia

MIT (ver [LICENSE](LICENSE)). La baraja, los personajes y la música
se generan por código; no se incluye ningún asset de terceros ni
diseños de barajas comerciales. El motor LÖVE 11.5 lo aporta el
runtime de PortMaster (zlib).

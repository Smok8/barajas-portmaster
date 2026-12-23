# 🃏 Barajas v3 para PortMaster

![Portada de Barajas v3](screenshots/barajas-v3-cover.png)

Diez juegos de cartas españoles propios de **Smok** en **LÖVE 11.5**
para consolas PortMaster, en un solo paquete con menú principal:
**Mus**, **Mus del pueblo**, **Siete y media**, **Brisca**, **Escoba**,
**Cinquillo**, **Tute**, **Chinchón**, **Pocha** y **Burro**. Baraja
española dibujada por código, música generada por código, sin assets
de terceros, sin conexión y con IA para jugar solo. Código, gráficos
y música **MIT**.

Probado en RG40XX H con Knulli (640×480, mando). ROCKNIX sin probar.

📦 **Descarga directa:**
[barajas-portmaster-v3.zip](https://github.com/Smok8/barajas-portmaster/releases/download/v3/barajas-portmaster-v3.zip)
· [Release v3](https://github.com/Smok8/barajas-portmaster/releases/tag/v3)

## 📸 Capturas

| Menú de diez juegos | Tute | Chinchón |
| :---: | :---: | :---: |
| [![Menú](screenshots/barajas-v3-menu.png)](screenshots/barajas-v3-menu.png) | [![Tute](screenshots/barajas-v3-tute.png)](screenshots/barajas-v3-tute.png) | [![Chinchón](screenshots/barajas-v3-chinchon.png)](screenshots/barajas-v3-chinchon.png) |
| **Pocha** | **Burro** | **Carga retro** |
| [![Pocha](screenshots/barajas-v3-pocha.png)](screenshots/barajas-v3-pocha.png) | [![Burro](screenshots/barajas-v3-burro.png)](screenshots/barajas-v3-burro.png) | [![Carga retro](screenshots/barajas-v3-loading.png)](screenshots/barajas-v3-loading.png) |

Capturas reales del paquete v3 en regresión LÖVE 640×480 con mando
falso; la portada va dibujada por código.

## ✨ Qué trae la v3

- **Cuatro juegos nuevos**, cada uno con modo guiado con consejos,
  modo clásico, ayuda con **Y**, consejo con **X** y tema propio:
  - **Tute**: asistir, montar y fallar con obligación completa y
    cartas legales marcadas, cantes de 40/20 y tute con los 4 Reyes
    o Caballos.
  - **Chinchón**: robar de mazo o descarte, ligadas detectadas y
    marcadas, cerrar con 5 o menos, a 100 se pierde y escalera de
    7 = chinchón.
  - **Pocha**: tú contra 3 IA pidiendo bazas, manos de 1 a 6 cartas
    y vuelta, con la regla de que el último pedido no puede cuadrar.
  - **Burro**: juntar 4 iguales pasando carta a la izquierda todos
    a la vez, rondas a 3.
- **Menú principal rediseñado** en rejilla 2×5: los diez juegos a la
  vista sin scroll, con carta, descripción y veces abierto.
- **Melodías el doble de largas**: temas de 32 s (antes 16) con la
  melodía desarrollada en cuatro frases que varían; temas nuevos
  para los cuatro juegos.
- Se conserva la **pantalla de carga retro** de la v2.1 y las
  opciones guardadas (baraja, volumen y silencio) de versiones
  anteriores.

## ✨ Qué trajeron la v2.1 y la v2

- **Pantalla de carga retro al arrancar** 📼 (v2.1), estilo
  microordenador de cinta: 1,9 s, se salta con **A** o **Start**.
- **Menú principal único** (v2) que centraliza los juegos; **B** en
  el título de cada juego vuelve al menú, sin salir del paquete.
- **Brisca, Escoba y Cinquillo** (v2), con modos, ayuda y consejo.
- **Música en todos los juegos**, normalizada, con efectos;
  **L1/R1** volumen y **Select** silencio, guardado entre sesiones.
- **Cinco barajas dibujadas por código**: clásica, minimalista,
  oscura, del taller y fiesta. La elección se guarda y vale para
  todos los juegos.

## 🎴 Los juegos

| Juego | Qué es |
|---|---|
| Mus | Mus a 8 reyes: tú y tu compañero IA contra dos rivales IA, envidos y órdago. |
| Mus del pueblo | Mus pueblerino con 8 personajes originales, torneo y señas del compañero. |
| Siete y media | Contra la banca IA: apuestas con fichas, doblar y 7,5 exacto que paga doble. |
| Brisca | Bazas y triunfo contra la IA; valores As 11, Tres 10, Rey 4, Caballo 3, Sota 2. |
| Escoba | Captura de la mesa sumando 15 (sota 8, caballo 9, rey 10), escobas y puntos por cartas, oros y sietes. |
| Cinquillo | Secuencias por palo contra tres IA; quien no puede poner, pasa. |
| Tute | Obligación de asistir/montar/fallar, cantes de 40/20 y tute de Reyes o Caballos. |
| Chinchón | Ligar escaleras y tríos, cerrar con 5 o menos; a 100 se pierde. |
| Pocha | Pedir bazas contra 3 IA, manos de 1 a 6 y vuelta. |
| Burro | Juntar 4 iguales pasando carta a la izquierda, rondas a 3. |

Cada juego explica sus reglas en su tutorial (**Y**) y en pantalla
durante la partida.

## 📦 Instalación

Descarga `barajas-portmaster-v3.zip` desde
[Releases](../../releases), cópialo en `ports/autoinstall` de la SD,
abre PortMaster y se instala solo. Usa el runtime `love_11.5` que ya
trae PortMaster: no hay que instalar nada más.

Las releases anteriores (v2.1 y v2 con seis juegos, y Mus v3,
Mus del pueblo v1 y Siete y media v1 en zips separados) se conservan
en Releases y en sus carpetas.

## 🎮 Controles (rótulos físicos H700)

- **Cruceta**: elegir juego, modo, carta o pedido.
- **A**: confirmar / jugar; en la carga, saltarla (también **Start**).
  **B**: atrás; en el título de un juego, volver al menú principal.
- **X**: cambiar de baraja en el menú y en el título; consejo en los
  juegos nuevos.
- **Y**: tutorial / ayuda en cada juego.
- **L1/R1**: volumen de la música. **Select**: silencio.
- **Select+Start**: salir del paquete.

## 🗂️ Estructura del repo

El **código vive en el repo** y los **zips jugables en Releases**:

```text
barajas-v3/      paquete v3 único (diez juegos, menú y núcleo)
barajas-v2/      paquete v2.1 (seis juegos, conservado)
mus/             Mus v3 (versión anterior, conservada)
mus-del-pueblo/  Mus del pueblo v1 (conservada)
siete-y-media/   Siete y media v1 (conservada)
screenshots/     capturas y portadas
```

Cómo se hizo la v3: [barajas-v3/COMO-SE-HIZO.md](barajas-v3/COMO-SE-HIZO.md).
Cómo se hicieron la v2 y la v2.1: [barajas-v2/COMO-SE-HIZO.md](barajas-v2/COMO-SE-HIZO.md).
Cómo se empaqueta: [BUILD.md](BUILD.md). ·
Releases y MD5: [RELEASE.md](RELEASE.md).

En el futuro se meterán más juegos sobre el mismo núcleo.

## 📜 Licencia

MIT (ver [LICENSE](LICENSE)). La baraja, los personajes y la música
se generan por código; no se incluye ningún asset de terceros ni
diseños de barajas comerciales. El motor LÖVE 11.5 lo aporta el
runtime de PortMaster (zlib).

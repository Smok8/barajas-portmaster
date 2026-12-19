# 🃏 Mus para PortMaster (v3)

![Mus](../screenshots/mus.svg)

Mus español **a 8 reyes** (los 3 cuentan como reyes y los 2 como ases),
juego propio en LÖVE 11.5 de Smok. Tú y tu **compañero IA** contra dos
**rivales IA**, sin conexión. Baraja española dibujada por código en
640×480, tanteo a **40**.

## Modos e IA

- **Aprende jugando**: guiado, con consejos en mesa según tu mano, a 30.
- **Clásico 8 reyes** a 40 · **Clásico 4 reyes** (solo reyes de verdad) a 40.
- **Rápido** a 30 · **Sin mus** (directo a los lances) a 40.
- IA **Fácil / Normal / Pro** (cruceta ←→ en el título) y tutorial de
  4 páginas con **Y** en el título, pensado para quien no sabe jugar.

## Cómo se juega

1. **Mus**: si los cuatro queréis mus, descartáis y robáis; si alguien
   corta, se juega con esas cartas.
2. **Grande** (cartas más altas), **chica** (las más bajas),
   **pares** (duples 3 > medias 2 > pareja 1; solo hablan quienes
   tienen) y **juego** (sumar 31 o más; 31 vale 3 y es lo mejor, luego
   32, 40, 37…33 valen 2). Sin juego de nadie se juega al **punto**
   (suma más alta, vale 1).
3. Apuestas en cada lance: **paso, envido** (mínimo 2), **quiero, no
   quiero** (quien envidó se lleva 1, o la apuesta anterior si hubo
   subida) y **órdago** (si se quiere, quien gane el lance gana la
   partida). En paso, grande/chica/punto valen 1 y pares/juego sus
   puntos; envido querido paga la apuesta más los puntos de
   pares/juego. Empate: gana el equipo de la mano.

La ayuda dentro del juego (Y en el título) resume las reglas.

## Barajas (X en el título)

Tres barajas dibujadas por código, sin assets de terceros: **Clásica
española** (orla, corona/caballo/gorra en figuras y palos
tradicionales), **Minimalista** y **Oscura**. Izquierda/derecha cambia
con vista previa de oros/copas/espadas/bastos y la elección se guarda.

## Controles (rótulos físicos H700)

- **Cruceta**: elegir carta/opción; ←→ ajusta la cantidad del envido.
- **A**: confirmar / mus / marcar carta para descartar.
- **B**: cortar el mus / paso / no quiero.
- **X**: envido / quiero; en el descarte, descartar y robar.
- **Y**: órdago; en el título, tutorial.
- **X en el título**: elegir baraja.
- **Select+Start**: salir.

## Instalación

Copia `mus-portmaster-v3.zip` en `ports/autoinstall` de la SD, abre
PortMaster y se instala solo. Usa el runtime `love_11.5` de PortMaster.

## Límites de esta POC

- IA heurística: valora su mano en cada lance y farolea un poco, pero
  **no hace ni entiende señas**, no recuerda manos anteriores ni cuenta
  cartas. Tu compañero decide solo, sin coordinarse contigo.
- Sin sonido, sin guardado de partida y sin multijugador.
- Simplificación: responde a un envido cada rival por turno; el
  «no quiero» solo cierra cuando lo dicen los dos.

Código y gráficos propios (MIT, ver `mus/licenses/LICENSE.txt`).

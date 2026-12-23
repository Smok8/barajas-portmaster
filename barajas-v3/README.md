# Barajas v3 para PortMaster 🃏

Diez juegos de baraja española contra la IA en un solo paquete, con menú
principal: **Mus**, **Mus del pueblo**, **Siete y media**, **Brisca**,
**Escoba**, **Cinquillo**, **Tute**, **Chinchón**, **Pocha** y **Burro**.
Colección propia de Smok en LÖVE, sin assets de terceros: las cartas se
dibujan por código y la música se genera por código, un tema por juego.

## Qué trae la v3

- **Cuatro juegos nuevos**: Tute (asistir, montar y fallar, con cantes
  de 40/20 y tute de Reyes o Caballos), Chinchón (ligar escaleras y
  tríos, cerrar con 5 o menos, a 100 se pierde), Pocha (tú contra 3 IA
  pidiendo bazas, manos de 1 a 6 cartas y vuelta) y Burro (juntar 4
  iguales pasando carta a la izquierda, rondas a 3). Cada uno con modo
  guiado con consejos, modo clásico, ayuda con **Y** y tema propio.
- **Menú principal rediseñado** en rejilla 2×5: los diez juegos a la
  vista sin scroll, con su carta y descripción.
- **Melodías más largas**: cada tema dura ahora 32 segundos (el doble)
  y la melodía se desarrolla en cuatro frases que varían, para que el
  bucle no se haga repetitivo.
- Se conserva la **pantalla de carga retro** de la v2.1 (se salta con
  **A** o **Start**), las cinco barajas dibujadas (clásica, minimalista,
  oscura, del taller y fiesta) y las opciones guardadas: baraja,
  volumen y silencio valen para todos los juegos y se mantiene lo
  guardado de versiones anteriores.

## Instalación

Copia `barajas-portmaster-v3.zip` en `ports/autoinstall` y abre
PortMaster. Pensado para RG40XX H con Knulli y cualquier consola
PortMaster con runtime LÖVE 11.5 (640×480).

## Controles (rótulos físicos H700)

- **Cruceta**: elegir juego, modo, carta o pedido.
- **A**: confirmar / jugar; en la pantalla de carga, saltarla
  (también con **Start**). **B**: atrás; en el título de un juego,
  volver al menú principal.
- **X**: cambiar de baraja en el menú; consejo dentro de cada juego.
- **Y**: tutorial / ayuda en cada juego.
- **L1/R1**: volumen de la música. **Select**: silencio.
- **Select+Start**: salir del paquete.

Cada juego explica sus reglas en su ayuda (Y) y en pantalla durante
la partida.

## Licencia

Código, gráficos y música propios de Smok, licencia MIT (ver
`barajas/licenses/LICENSE.txt`). Sin diseños de barajas comerciales.
El motor LÖVE 11.5 lo aporta el runtime de PortMaster (zlib).

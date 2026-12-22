# Barajas v2.1 para PortMaster 🃏

Seis juegos de baraja española contra la IA en un solo paquete, con menú
principal: **Mus**, **Mus del pueblo**, **Siete y media**, **Brisca**,
**Escoba** y **Cinquillo**. Colección propia de Smok en LÖVE, sin assets
de terceros: las cartas se dibujan por código y la música se genera por
código, un tema por juego.

## Qué trae la v2.1

- **Pantalla de carga retro al arrancar**, estilo microordenador de
  cinta: franjas laterales que corren, `LOAD "BARAJAS"`, los cuatro
  ases revelándose, barra de progreso por bloques y `READY.` al final.
  Dura unos 2 segundos y se salta con **A** o **Start**.

- Menú principal que centraliza los seis juegos; **B** en el título de
  cada juego vuelve al menú.
- Tres juegos nuevos: Brisca (bazas y triunfo), Escoba (capturar
  sumando 15, a 11 puntos) y Cinquillo (secuencias por palo, tú contra
  tres IA).
- Música en todos los juegos, normalizada para que se oiga bien, con
  efectos de jugar, repartir, ganar y perder.
- Cinco barajas dibujadas: clásica española, minimalista, oscura, del
  taller y fiesta. Figuras (sota, caballo y rey) más trabajadas y pips
  con disposición tradicional. La elección se guarda y vale para todos.
- Volumen y silencio compartidos y guardados entre sesiones.

## Instalación

Copia `barajas-portmaster-v2.1.zip` en `ports/autoinstall` y abre
PortMaster. Probado en RG40XX H con Knulli; debería ir en cualquier
consola PortMaster con runtime LÖVE 11.5 (640×480).

## Controles (rótulos físicos H700)

- **Cruceta**: elegir juego, modo y carta.
- **A**: confirmar / jugar; en la pantalla de carga, saltarla
  (también con **Start**). **B**: atrás; en el título de un juego,
  volver al menú principal.
- **X**: cambiar de baraja (en el menú y en el título de cada juego).
- **Y**: tutorial / ayuda en cada juego.
- **L1/R1**: volumen de la música. **Select**: silencio.
- **Select+Start**: salir del paquete.

Cada juego explica sus reglas en su tutorial (Y) y en pantalla durante
la partida.

## Licencia

Código, gráficos y música propios de Smok, licencia MIT (ver
`barajas/licenses/LICENSE.txt`). Sin diseños de barajas comerciales.
El motor LÖVE 11.5 lo aporta el runtime de PortMaster (zlib).

# Barajas v3 — cómo se ha hecho

Pedido del 2026-12-23: mejorar Barajas hasta **diez juegos**
(los recomendados en el estudio de la mañana), melodías más largas,
menú principal que quepa bien con tantos juegos, revisar y probar
todo en el Oracle, y probarlo en la RG40XX H antes de publicar.

## Juegos nuevos (`games/v3.lua`, mismo contrato que `nuevos.lua`)

Título con modos guiado/clásico, ayuda con Y, X consejo, B en el
título vuelve al menú (lo intercepta el núcleo), `getState` y
`autoStep` para el harness. Sin shaders ni assets.

- **Tute**: tú contra IA, 8 cartas, triunfo descubierto bajo el mazo,
  robo tras cada baza y última baza +10. Obligación completa: asistir
  y montar si se puede, fallar con triunfo si no se tiene del palo;
  las cartas legales van marcadas y si intentas otra avisa. Cantes
  automáticos al ganar baza con Rey+Caballo (40 triunfo / 20 otro
  palo, una vez por palo) y tute con los 4 Reyes o los 4 Caballos,
  que gana al momento. IA legal que guarda triunfos y figuras.
- **Chinchón**: 7 cartas, robar de mazo o descarte y descartar.
  Detección de ligadas por búsqueda exhaustiva de la mejor
  combinación (tríos/cuartetos y escaleras), cartas ligadas marcadas
  y puntos sin ligar en pantalla. Cerrar con 5 o menos (A cierra,
  B descarta sin cerrar); quien cierra con 0 resta 10; a 100 se
  pierde; escalera de 7 del mismo palo = chinchón y gana la partida.
  Si se agota el mazo se baraja el descarte. IA que coge del descarte
  solo si le mejora la mano y cierra en cuanto puede.
- **Pocha**: tú contra 3 IA, partida corta de manos 1-2-3-4-5-6-5-4-3-2-1
  (11 manos). Pedidos con la regla de que el último no puede hacer
  que sumen justo las bazas (el pedido prohibido se marca y no se
  acepta), triunfo descubierto, obligación de asistir, puntuación
  10+5 por baza si aciertas y −5 por baza de diferencia si fallas.
  IA que estima su mano para pedir y juega a cumplir su pedido.
- **Burro**: tú contra 3 IA, 4 cartas de 4 números al azar (siempre
  completable). Todos pasan a la vez una carta a la izquierda —tú
  eliges, las IA deciden sin ver la tuya—; quien junta 4 iguales gana
  la ronda, partida a 3 rondas, y si en 40 pases nadie completa gana
  quien más iguales tenga. Adaptación para jugar solo documentada en
  la ayuda (en mesa sería poner la mano en el centro y llevarse letra
  el último en copiarse).

El quinto candidato del estudio (solitario español) queda para una
futura ampliación: con estos cuatro se llega a los diez pedidos.

## Menú y música

- Menú rediseñado en rejilla 2×5: los diez juegos visibles sin
  scroll, tarjeta con carta, nombre, descripción y veces abierto.
  Navegación con envoltura en las dos direcciones (abajo desde Burro
  vuelve a Mus del pueblo, arriba desde Mus va a Pocha).
- Melodías el doble de largas: temas de **32 s** (antes 16) y la
  melodía base de 8 notas se desarrolla en cuatro frases —normal,
  desplazada, octava arriba y al revés— sobre la misma progresión.
  Temas nuevos para Tute, Chinchón, Pocha y Burro. Generación al
  entrar en cada juego y cacheada, normalizada a pico 0,9 como antes.
- Portada regenerada a v3/diez juegos; captura del paquete = menú de
  diez; pantalla de carga retro de la v2.1 conservada (ahora dice
  «Diez juegos»). Opciones guardadas compatibles: mismo
  `barajas-v2.txt`, los cuatro juegos nuevos empiezan a 0 veces.

## Pruebas

- Regresión con mando falso (botones crudos H700) en local y en el
  **Oracle** (contenedor `mise-love-test:local` reconstruido, Debian
  trixie + LÖVE 11.5 + Xvfb 640×480; la imagen se había podado en la
  limpieza de diciembre): **85 PASS, FAILS=0** en ambos. Incluye carga
  y salto con A/Start, barajas, volumen/silencio, navegación del menú
  de diez con envoltura, los seis juegos anteriores (Mus automático
  hasta el tanteo, Siete y media varias rondas, Brisca/Escoba/
  Cinquillo avanzando) y **partidas completas hasta fin de partida**
  de Tute, Chinchón, Pocha y Burro con `autoStep`, con capturas de
  título, ayuda, juego y fin de cada uno (`oracle-shots/`).
- Validador autoinstall del taller sobre el zip: OK.
- El Oracle prueba la lógica; rótulos físicos, audio real de Knulli,
  legibilidad del menú de diez y duración de las melodías los
  confirma la RG40XX H. Confirmado en hardware
  el 2026-12-23 y publicado en canal y repo ese día.

## Paquete

`barajas-portmaster-v3.zip` (zip completo; el autoinstall no admite
parche parcial fiable), generado con `build.py` desde `src/`.

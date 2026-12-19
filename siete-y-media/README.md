# Siete y media para PortMaster

![Siete y media](../screenshots/siete-y-media.svg)

Juego propio de Smok en LÖVE 11.5 (runtime incluido en PortMaster).

Baraja española de 40 cartas: las figuras valen 0,5. Apuesta tus fichas,
pide carta o plántate y acércate a 7,5 sin pasarte. La banca IA juega
después que tú; el 7,5 exacto paga doble beneficio.

## Cómo se juega

1. **Apuesta** fichas con la cruceta y reparte con **A**: recibes una carta.
2. **Pide** carta con A o **plántate** con B. Las cartas 1-7 valen su
   número; sota, caballo y rey valen **0,5**. Pasarse de 7,5 pierde.
3. **Dobla** con X: doblas la apuesta y recibes exactamente una carta.
4. Al plantarte juega la **banca IA**: si se pasa o suma menos que tú,
   ganas tu apuesta; el **7,5 exacto paga doble beneficio**. En Aprende
   jugando, el empate devuelve la apuesta y hay consejos en mesa.
5. Llega a la meta de fichas del modo antes de quedarte a cero.

## Modos y banca
- Aprende jugando (consejos, empate se devuelve, meta 200)
- Clásico (100 fichas, meta 300) · Rápido (50, meta 150) · Mesa libre
- Banca Fácil / Normal / Pro (cruceta izq/der en el título)

## Controles
- Cruceta: modo, banca y apuesta (←→ ±5, ↑↓ ±25)
- A: jugar / repartir / pedir carta / siguiente
- B: plantarse / atrás
- X: doblar apuesta (una carta) · en el título, elegir baraja
- Y: tutorial / ayuda
- L1/R1: volumen de la música · Select: silencio
- Select+Start: salir

Tres barajas dibujadas por código (clásica española, minimalista, oscura)
y música de fondo generada por código, sin assets de terceros. Código MIT.

Instalación: copia `sieteymedia-portmaster-v1.zip` en `ports/autoinstall` de la SD, abre PortMaster y se instala solo.

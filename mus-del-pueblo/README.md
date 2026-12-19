# Mus del pueblo para PortMaster

![Mus del pueblo](../screenshots/mus-del-pueblo.svg)

Homenaje jugable al mus pueblerino de los 90, hecho desde cero en LÖVE por Smok. **No contiene código, gráficos, textos ni binario de Órdago (1991)**; los personajes son originales.

## Qué trae

- 8 personajes pueblerinos originales: alcalde, cura, tabernera, herrero, maestra, pastor, alguacil y viuda, cada uno con habilidad y farol propios.
- Torneo del pueblo: semifinal y final.
- Partidas a 3 o 5 juegos, tanteo a 40, y modo Aprende jugando.
- Señas del compañero (guiño=31, beso=juego, cejas=duples, labio=reyes, lengua=ases…); la IA las entiende y tú puedes hacer la tuya con X durante el mus.
- Mus/descarte, grande, chica, pares, juego/punto, envidos y órdago a 8 reyes.
- IA Fácil/Normal/Pro y 3 barajas dibujadas por código.

## Cómo se juega

Es el mus de siempre (ver [../mus/README.md](../mus/README.md): mus y
descarte, grande, chica, pares, juego/punto, envidos, subidas y órdago
a 8 reyes, tanteo a 40), con capa de pueblo encima:

1. **Elige compañero** entre los 8 personajes; los rivales salen al azar.
   Cada personaje tiene frase, habilidad y tendencia al farol.
2. **Torneo**: semifinal y final, cada una a 3 juegos (gana quien llegue
   a 2). También partidas sueltas a 3 o 5 juegos y **Aprende jugando**.
3. **Señas**: tu compañero te enseña la suya al cortar el mus
   (guiño = 31, beso = juego, cejas = duples, boca torcida = medias,
   labio = reyes, lengua = ases, hombros = 29/30, ojos cerrados =
   ciego) y la IA la tiene en cuenta al apostar. Tú haces la tuya con
   **X** durante el mus.
4. Tutorial con **Y** en el título y 3 barajas con **X** en el título.

## Controles

Cruceta elige/ajusta · A confirma/mus · B corta/paso/no quiero · X envido/quiero y seña en el mus · Y órdago/tutorial · Select+Start sale.

Instalación: copia `ordago-pueblo-portmaster-v1.zip` en `ports/autoinstall` de la SD, abre PortMaster y se instala solo. Usa el runtime `love_11.5` de PortMaster.

Código y gráficos propios (MIT, ver `ordago-pueblo/licenses/LICENSE.txt`).

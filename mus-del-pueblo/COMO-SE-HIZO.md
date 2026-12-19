# Mus del pueblo — cómo se hizo (v1, 2026-12-18)

Origen: clon/homenaje del Órdago de mus de 1991. Investigación en descripciones públicas (Pixelmaníacos y Blog de un jugador): personajes pueblerinos con humor, pantalla de torneo/personajes, elegir compañero, rivales al azar, partidas a 3 o 5 juegos, torneo con semifinal/final y señas tras el mus corrido inicial.

**Sin ingeniería inversa ni binario**: no se descargó ni ejecutó el abandonware, y no se copiaron código, gráficos, nombres de personajes ni textos. Se partió del Mus v3 propio de Smok (LÖVE 11.5, MIT) y se añadió:

- 8 personajes originales (alcalde, cura, tabernera, herrero, maestra, pastor, alguacil, viuda) con retratos dibujados por código, frase, habilidad y tendencia al farol.
- Selector de compañero; rivales aleatorios.
- Torneo del pueblo: semifinal y final, cada una a 3 juegos (gana quien llegue a 2), tanteo a 40.
- Partidas a 3 o 5 juegos y modo Aprende jugando.
- Señas: guiño=31, beso=juego, cejas=duples, boca torcida=medias, labio=reyes, lengua=ases, hombros=29/30, ojos cerrados=ciego. El compañero te la muestra al cortar el mus; tú haces la tuya con X durante el mus. La IA suma la fuerza de la seña de su compañero al decidir envidos/quieros.
- Se mantienen 3 barajas, IA Fácil/Normal/Pro, tutorial y controles crudos H700 corregidos.

Oracle: contenedor LÖVE 11.5/Xvfb 640×480, mando falso. Harness recorre título→compañero→bracket semifinal→mesa, seña del jugador con X, corte y seña del compañero, semifinal automática completa, siguiente juego, transición a final al ganar 2, eliminación al perder 0-2, partida a 5 (needed=3) y guiño=31: **ALL PASS**. Capturas en `oracle-test/shots/` revisadas a ojo; se corrigieron solapes de nombres y flechas sin glifo.

No prueba rótulos físicos, Mali ni Knulli/ROCKNIX: publicado en el canal el 2026-12-18.

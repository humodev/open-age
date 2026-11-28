# Etapa 35: torneo de expertos (estilos de jugador)

## Pedido

> «Me interesa que probemos y testeemos torneos de otra manera, simulando varios expertos de AoE diferentes jugando entre ellos, y dando feedback todos con diferentes civs. Armemos la cantidad necesaria de diferentes expertos, para tener diferentes estilos de juego, y luego que cada uno juegue con varias civs, de manera eficiente, y que nos den feedback todos en base a lo que estamos buscando del juego. Pero sin dejar de lado ni perder de vista al jugador del día a día que no es pro.»

> «No creo que sea necesario que los principiantes y los regulares jueguen contra expertos, se van a quejar del matchmaking y no necesitamos eso.»

Viene de la lectura del orquestador en la etapa 34: el torneo puntuaba la edad, la IA no rusheaba ni amurallaba y los lotes de 12 eran ruido.

## Dos niveles que no se cruzan

| nivel | quiénes | cruces | partidas |
|---|---|---|---|
| experto | rush, boom, castillo rápido, tortuga, hostigador, control del mapa (dificultad experta) | los 15 pares sin espejo × 12 (se pensó en 24; ver Método) | 180 de 45 min |
| día a día | regular, principiante, IA fácil, IA normal | regular–regular, regular–principiante, regular–fácil, regular–normal, principiante–fácil, principiante–normal × 24 | 144 de 45 min |

Los pueblos rotan: en cada cruce, el primero recorre los 6 jugables cuatro veces y el segundo se corre uno por vuelta, y los lados se alternan.

## Los estilos (`data/estilos_ia.json`)

Cada estilo parte de una dificultad y de un estilo de `reglas.estilos_ia`, les cambia claves (`nivel`, `estilo`) y trae su `plan`: decisiones nuevas que la IA lee (ver `_doc` del archivo). La IA los toma con `SimAI.set_style(clave)`; la partida a medida y la línea de comandos aceptan las claves nuevas (`--estilo=rush`). Sin estilo de este archivo, la IA juega igual que antes (el hash de `test_determinism` no cambió).

| estilo | qué hace | lo propio del pueblo |
|---|---|---|
| **rush** | primer cuartel con 8 aldeanos, no ahorra para el hito hasta el minuto 7, ataca desde las 4:00 con 7 y repite cada 30 s; después sube | entrena primero el choque y la línea, también el choque propio (guerrero montado etíope, infantería montada mapuche…) |
| **boom** | hasta 130 aldeanos y 4 centros desde la edad I (con 18, 32 y 48 aldeanos), ejército mínimo, no ataca antes del 22 | — |
| **castillo rápido** | ahorro continuo con 3 de ejército en la II, ahorra con 12/17 aldeanos, 12 constructores en el hito, un solo centro | — |
| **tortuga** | muralla desde la II sin esperar a que lo ataquen (empalizada si su pueblo no tiene muralla de piedra), torres después del lienzo, más piedra; no ataca la base hasta la IV; maravilla | empalizada de mapuches y Palmares |
| **hostigador** | incursiones de 7 cada 30 s solo a aldeanos y comerciantes lejos de los centros rivales; no ataca la base | prefiere montados y distancia (boleador, zagaieiro, jinete) |
| **control del mapa** | guarnición de 5 por sitio (hasta 70 % del ejército), va al sitio rival con menos guardia con el doble de lo que ve, grupos de 10, más comercio; oleadas recién con 40 | — |
| **regular** | dificultad normal que piensa cada 4 s (no 1 s), reparte aldeanos una de cada tres pensadas (ociosos un rato), 36 aldeanos, sube a la II desde el 9, a la III desde el 20 y a la IV desde el 32; ataca con 14 cada 2,5 min desde el 16; sin incursiones, sin maravilla | — |
| **principiante** | el plan de `tools/primera_victoria.gd` llevado a la IA: fácil, 20 aldeanos, hito a los 8, no pasa de la II, no sale sin 2 arietes y 15 soldados; piensa cada 10 s; no se rinde | — |

El principiante es una aproximación: el guion de `primera_victoria` está escrito para los guaraníes (karai, guerrero, hondero) y no sirve para seis pueblos; acá sus decisiones son parámetros de la IA.

## Método

- `tools/torneo_estilos.gd`: arma los cruces de un nivel, juega cada partida con su `Sim` y escribe una línea JSON. Cada proceso juega varias partidas a la vez en hilos (cada hilo, su partida; solo se protege la creación de la `Sim` y la salida). `tools/torneo_estilos.sh` reparte en procesos, junta y llama a `tools/torneo_estilos_resumen.py`.
- **Al reloj (45 min) gana el de más `Sim.score`**, no la edad × 1000.
- Por partida: ganador y cómo (conquista, sitios, maravilla, rendición o puntaje y la parte del puntaje que más lo separó), minuto, edades y minuto de cada una, puntaje al 15 (remontada: iba atrás al 15 y ganó), tropa en la base rival (minuto en que llega con 5 o más a 25 casillas de la capital), centros, tramos de muralla y torres nuevos, aldeanos y comerciantes rivales que mató, minutos con sitios, y las trabas: sin recursos (alimento y madera bajo 50), población llena y 3 o más aldeanos ociosos (veces y minutos).
- **Verificación de cada estilo** (`verifica` en el JSON): rush llega con 5 antes del 9; boom tiene 3 centros antes del 22 y no llega a la base rival antes del 18; castillo rápido en la III antes del 15; tortuga levanta 6 tramos o más y 2 torres; hostigador mata 8 aldeanos o más; control tiene sitios 10 minutos o más.

## Ajustes antes del torneo (partidas de 25 min, 2 por par)

`datos/ajuste-1.jsonl`, `ajuste-2.jsonl` y `ajuste-3.jsonl`.

1. **La tortuga no amurallaba** (2 de 10). Las torres gastaban la piedra en el mismo turno en que se trazaba el lienzo: la orden llegaba sin piedra, no se ponía ningún tramo y no se volvía a intentar. Ahora las torres de la tortuga esperan al lienzo, vuelve a trazar si no quedó ningún tramo y junta más piedra en la II. Mapuches y Palmares, sin muralla de piedra, levantan la empalizada.
2. **El contador de muralla contaba lo que trae el mapa** (16 tramos de empalizada al empezar) y los caminos incas: ahora cuenta lo nuevo, sin lo transitable.
3. **El hostigador mataba 2 aldeanos por partida**: iba a la presa más cercana, casi siempre un almacén o junto al centro rival. Ahora solo aldeanos y comerciantes a más de 9 casillas de un centro rival (12 por partida en la prueba).
4. **El control tenía sitios menos minutos que los demás** (1 de 7): sus oleadas se llevaban la tropa. Oleadas recién con 40 y guarnición de 5 (6 de 10 después).

## Reanudación sobre main (2026-11-28)

La etapa quedó parada a mitad del torneo de expertos (324 partidas, sin terminar, guardadas en [`datos/experto-premerge.jsonl`](datos/experto-premerge.jsonl) y [`datos/premerge/`](datos/premerge/)). Desde entonces main cambió mucho: las respuestas del autor, los tamaños (59), el movimiento (60), el balance (61) y el arte nuevo. Se fusionó main y **se volvió a jugar todo el torneo sobre lo fusionado**. Los datos de antes quedan solo para comparar.

- Fusión: un conflicto en `src/game/main.gd`. Main había sacado la carga de repeticiones de `_new_game` y la había llevado a `src/game/guardado.gd`. Se tomó la versión de main y se llevó `set_style` a `guardado.gd`, para que una partida guardada o repetida con un estilo de este archivo lo recupere.
- **Error de la rama:** `var cores: Array[SimEntity] = _enemy_cores() if … else []` da un SCRIPT ERROR en cada incursión de un estilo sin `presa_lejos`, porque `[]` no tiene tipo, y corta el resto del turno militar de la IA. Se arregló con un `if`. Los datos de antes de la fusión pueden tener ese error.
- **Hilos:** ocho partidas de 10 minutos dan exactamente las mismas líneas con 8 hilos y con 1. Por el pedido de memoria (un solo Godot por vez), el torneo corre en un solo proceso de 8 hilos, en partes una detrás de otra (`--parte=i/4`, unos 50 minutos cada una, menos de 1 GB).
- **Tamaño:** 12 partidas por cruce (180) en lugar de 24. Así cada estilo juega 60 partidas y cada celda estilo × pueblo, 10. Con 60 partidas, una victoria mueve 1,7 puntos y el ruido es de unos ±6.
- `tools/torneo_estilos_resumen.py` suma, para el nivel experto: el estilo dominante (meta ≤ 65 %), los cruces que quedan entre 30/70 y 70/30, la duración por tramos y la edad al terminar.

- El nivel del día a día ([`datos/dia-resumen.md`](datos/dia-resumen.md), 144 partidas) se jugó antes de la fusión y no se repitió: el pedido de esta vuelta era el nivel experto, y el autor decidió que los dos niveles no se cruzan.

Determinismo después de la fusión: **hash 3617052205**, igual que main.

## Resultados: torneo de expertos (180 partidas de 45 min)

Archivo completo: [`datos/experto-resumen.md`](datos/experto-resumen.md); partidas, en [`datos/experto.jsonl`](datos/experto.jsonl).

### Estilos

| estilo | victorias | lo mejor | lo peor | cómo gana |
|---|---|---|---|---|
| **hostigador** | **70 %** (42/60) **dominante** | 10/12 al castillo rápido, 9/12 al rush | 5/12 al boom | sitios 32 de 42 |
| boom | 63 % (38/60) | 9/12 al castillo rápido | 5/12 al hostigador | sitios 20, maravilla 6 |
| tortuga | 51 % (31/60) | 8/12 a rush y a castillo rápido | 4/12 a boom y hostigador | sitios 12, conquista 7 |
| rush | 45 % (27/60) | 9/12 al castillo rápido | 3/12 al hostigador | **conquista 13**: el único que gana destruyendo |
| control del mapa | 38 % (23/60) | 7/12 al castillo rápido | 4/12 a boom y hostigador | sitios 12 |
| castillo rápido | **31 %** (19/60) | 7/12 al control | 2/12 al hostigador | sitios 8, puntaje 7 |

- **Un estilo dominante: el hostigador, 70 %.** Pasa la meta del 65 %. Antes de la fusión daba 69 %, así que no es ruido. En sus victorias mata 45 aldeanos (mediana) y termina con 85 de ejército contra 36. No pelea la batalla grande, se queda con el ejército y gana por sitios.
- **El castillo rápido no paga: 31 %.** Llega a la III a los 10 minutos y a la IV a los 17, antes que nadie, pero con un solo centro y 46 de ejército. A la IV llegan todos (86 a 93 % de los estilos), así que llegar antes no le da nada que dure.
- **Cada estilo hizo lo que dice:** el rush llega a la base rival a los 8 minutos (91 %), el boom levanta 4 centros, el hostigador mata 34 aldeanos por partida y el control tiene sitios 18 minutos. Lo que menos se cumple es la muralla de la tortuga: 22 de 60 partidas llegan a 6 tramos.

### Pueblos entre expertos

| pueblo | victorias | aldeanos al minuto 15 | ejército máx. | IV (mediana, % que llega) |
|---|---|---|---|---|
| Tawantinsuyu | **70 %** | 56 | 75 | 19 (85 %) |
| Mapuches | **68 %** | **75** | 83 | 17 (93 %) |
| Etiopía | 58 % | 52 | 47 | 22 (65 %) |
| Guaraníes | 46 % | 48 | 67 | 22 (81 %) |
| Ayutthaya | 36 % | 39 | 49 | 22 (80 %) |
| Palmares | **20 %** | **26** | 42 | 24 (56 %) |

Entre IA normales (torneo 61) los seis quedaban entre 35 y 65 %. Entre expertos, la banda se abre a 20–70 %. **Lo que más pesa es cómo crece cada economía cuando se puede expandir.** El lof mapuche es un centro barato: los mapuches tienen 75 aldeanos al minuto 15. Palmares no tiene centro que entrene aldeanos (la gente llega por la fama), así que la expansión de la experta no hace nada y se queda con 26.

### Cruces, duración y edad al terminar

- **Diversidad de cruces:** 11 de 15 cruces quedan entre 30/70 y 70/30. Los cuatro que no: boom 9–3 al castillo rápido, hostigador 10–2 al castillo rápido, rush 9–3 al castillo rápido y hostigador 9–3 al rush. Tres de los cuatro son contra el castillo rápido.
- **Cómo terminan:** sitios 90, puntaje al reloj 40, conquista 31, maravilla 17 y rendición 2. **El 78 % termina en el mapa antes del minuto 45** (en la etapa 34, 1 de 12 partidas).
- **Duración:** mediana de 38 minutos.

| minuto | 0–15 | 15–20 | 20–25 | 25–30 | 30–35 | 35–40 | 40–45 | al reloj |
|---|---|---|---|---|---|---|---|---|
| partidas | 2 | 2 | 5 | 32 | 24 | 36 | 39 | 40 |

- **Edad al terminar:** en 174 de 180 partidas, alguno de los dos ya está en la IV. Cuando terminan con edades distintas, **gana el de más edad 74 de 76 veces**.
- **Lo que predice al ganador:** gana el de más ejército máximo 161 de 180 veces, el que mató más aldeanos 158 de 178 y el que tuvo sitios más minutos 146 de 168. Hay 35 remontadas (iba atrás en el puntaje al minuto 15).

## El panel

Mismo formato que la [revisión 3 de la etapa 34](../34-hacia-esport/06-revision-iteracion-3.md). **V** es un veterano competitivo de AoE4 y **A**, un analista de esports que comenta torneos. Son voces simuladas a partir de estos datos.

- **A:** «Por primera vez la vara mide estrategias, no la carrera de edades. Cinco de seis estilos quedan entre 31 y 63 %, el rush gana destruyendo, el boom gana con la economía y la tortuga aguanta. Para un esport eso es la base: más de un plan sirve. Y el 78 % de las partidas termina en el mapa.»
- **V:** «Pero el estilo que gana es el que no pelea. El hostigador mata 45 aldeanos y se sienta en los sitios con 85 de ejército. En AoE4 eso tiene respuesta: campana, torres en los campamentos, una empalizada. Acá la IA toca la campana solo si el enemigo está a 16 casillas de un centro, y el hostigador caza a más de 9. Una parte es la IA que se defiende, no el diseño. Pero un humano va a hacer lo mismo que el hostigador.»
- **A:** «El castillo rápido me preocupa más. Llega a la IV a los 17, antes que todos, y pierde 2 de cada 3. Si subir rápido no da un pico de fuerza, el abanico se achica a "boom o acoso". Y la IV es el final de todas: 174 de 180.»
- **V:** «Y el que tiene más ejército gana 161 de 180. Todavía no hay defensa que pague: la tortuga amuralla en 22 de 60 partidas, y las torres no frenan a nadie.»

### La vara (de 0 a 10)

| Área | Etapa 34 (it. 3) | **Ahora** | Por qué |
|---|---|---|---|
| Diversidad de estrategias | 5 | **6** | Seis planes jugados y cinco viables (31 a 63 %, salvo el hostigador). El rush existe y gana destruyendo. Pero la IV es el final de todas y el castillo rápido no paga |
| Contadores y contrajuego | 5 | **5** | El acoso no tiene respuesta: el que mató más aldeanos gana 158 de 178. La campana de la IA no llega a los campamentos |
| Información y scouting | 6 | **6** | Sin cambios medidos |
| Control del mapa | 6 | **6** | Los sitios deciden la mitad de las partidas (90 de 180) y el que los tiene más tiempo gana 146 de 168. Pero los sitios son del ejército más grande, no del que juega mejor el mapa (el control, 38 %) |
| Techo de habilidad | 6 | **6** | El hostigador muestra que el acoso rinde mucho: es techo de habilidad, siempre que tenga respuesta |
| Ritmo y decisiones | 4 | **6** | Mediana de 38 minutos, el 78 % termina en el mapa y el rush cierra en 15–25 minutos. Antes, 11 de 12 partidas iban al reloj |
| Asimetría | 6 | **5** | Entre IA normales, 35–65 %. Entre expertos, 20–70 %: Palmares no escala y los mapuches con el lof sí |
| Varianza | 6 | **6** | 35 remontadas de 180 (19 %) |
| **Promedio** | **5,5** | **5,75** | Meta: 6,5. No se cumple, pero por primera vez la vara mide lo que hay que medir |

### Los cambios de diseño, en orden

| # | Cambio | Qué dicen los datos | Meta medible | Estado |
|---|---|---|---|---|
| 1 | **Respuesta al acoso:** la campana de la experta llega a los campamentos | El hostigador caza a más de 9 casillas de los centros; la campana mira 16 | El hostigador ≤ 60 % y el que mató más aldeanos gana ≤ 140 de 178 | **Hecho, en datos**: radio de la campana en `reglas.ia_campana` (16/20, como antes) y la experta a 26/30. Efecto chico (abajo) |
| 2 | **Palmares escala con la expansión** | 1 centro, 26 aldeanos al minuto 15 (los otros, 39 a 75), 20 % | Palmares ≥ 35 % entre expertos | **Probado y vuelto atrás**: `ia_edificios` con 4 mocambos (eran 2) sube a Palmares de 26 a 33 % entre expertos, pero entre IA normales pierde 2 de las mismas 10 partidas (50 a 30 %). Hace falta que sea solo de la experta (código) o que la fama escale con la expansión |
| 3 | **Pico de fuerza de la III** para que el castillo rápido pague | III a los 10 y IV a los 17, y aun así 31 % | Castillo rápido ≥ 40 %; ningún cruce contra él peor que 3–9 | Propuesto. Probar primero un bono de los hitos de la III (no está claro en qué número: pide medición dirigida) |
| 4 | **La IV no es el final de todas** | 174 de 180 terminan con alguien en la IV y el de más edad gana 74 de 76 | ≤ 80 % de las partidas con la IV; el de más edad gana ≤ 85 % | Propuesto: la IV más cara o más lenta entre expertos. Toca el balance normal: va con su torneo |
| 5 | **Que la defensa pague y el lof no sea un centro barato** | El de más ejército gana 161 de 180; tortuga con muralla en 22 de 60. Mapuches: 75 aldeanos al minuto 15 y 68–80 % | Tortuga ≥ 50 % con muralla en 40 de 60; mapuches ≤ 62 % entre expertos | Propuesto: torre y empalizada más baratas en la II, y un tope o un costo más alto para el lof en la expansión de la experta |

**V y A no coinciden en el orden.** V pone primero el acoso («un humano lo hace el primer día»). A pone primero el castillo rápido y la IV («sin eso, el abanico de estrategias se cierra»).

## Cambios y nueva medición

- `src/sim/sim_ai.gd` (`_alarm`): los radios de la campana (16 000 y 20 000 en el código) pasan a `data/reglas.json → ia_campana`. La dificultad los cambia con `campana_radio` y `campana_defensa_radio`. Con los mismos valores, el hash no cambia.
- `data/reglas.json`, experta: `campana_radio` 26 000 y `campana_defensa_radio` 30 000.
- `data/civs/palmares.json`: `ia_edificios` con 4 mocambos (eran 2). **Medido y vuelto atrás** (abajo).

Una sola medición, con los dos cambios puestos y las mismas 90 partidas (las 6 primeras semillas de cada cruce) antes y después: [`datos/experto-antes-90-resumen.md`](datos/experto-antes-90-resumen.md) y [`datos/experto-despues-resumen.md`](datos/experto-despues-resumen.md).

| mismas 90 partidas | antes | después |
|---|---|---|
| hostigador | 60 % | 60 % |
| boom · tortuga · control · rush · castillo rápido | 60 · 53 · 46 · 36 · 43 % | 63 · 56 · 43 · 46 · 30 % |
| aldeanos que mata el hostigador (mediana) | 35 | 32 |
| Palmares | 26 % | **33 %** |
| Mapuches · Tawantinsuyu | 76 · 66 % | 80 · 63 % |
| cruces entre 30/70 y 70/30 | 14 de 15 | 13 de 15 |
| minuto mediano · al reloj | 37 · 19 | 38 · 19 |

**Lectura:** los dos cambios van en la dirección buscada, pero mueven poco. Con 30 partidas por estilo, una diferencia de menos de 10 puntos es ruido. El acoso sigue sin una respuesta real: la campana más ancha baja un poco las muertes (35 a 32), pero el aldeano que la oye camina al edificio más cercano, y en un campamento lejos no hay. Palmares sube 7 puntos con los mismos aldeanos al minuto 15 (25): los mocambos le dan más ejército (47 contra 42 de mediana) y más fama, pero no más gente temprano. Para los dos hace falta lo que no es solo datos: que la IA defienda sus campamentos (cambio 1, segunda parte) y que la fama de Palmares escale con la expansión. Los mapuches, en 80 %, son ahora el borde más claro (cambio 5).

**Palmares vuelve atrás.** En el torneo de la IA normal (`tests/torneo.gd --seeds=2`), 28 de las 30 partidas salen igual que las mismas semillas del torneo 61. Las 2 que cambian son de Palmares, y las dos pasan a derrota: con la IA normal, los dos mocambos de más le cuestan madera y aldeanos que no recupera ([salida con los mocambos](pruebas/torneo_con_mocambos.txt)). Como entre expertos la mejora (+7) entra en el ruido, se volvió a 2 mocambos. Queda solo el cambio de la campana, que es de la experta y no toca a la IA normal.

## Pruebas (sobre lo fusionado, con el cambio de la campana)

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK, **hash 3617052205**, igual que main ([salida](pruebas/determinismo.txt)) |
| `tests/bench.gd` | 9,92 ms por tick de promedio, el peor 72,9 (el 61 daba 10,05 y 73,7) ([salida](pruebas/bench.txt)) |
| `tests/civ_smoke.gd` | Sin errores, también después de volver atrás Palmares ([salida](pruebas/civ_smoke.txt)) |
| `tests/campaign_smoke.gd` | 30 escenarios, sin errores ([salida](pruebas/campaign_smoke.txt)) |
| `tests/tutorial_letra.gd` | Al pie de la letra, victoria a las 9:31. Indefenso, derrota con motivo a las 7:55. Igual que el 61 ([letra](pruebas/tutorial_letra.txt), [indefenso](pruebas/tutorial_indefenso.txt)) |
| `tests/movimiento_qol.gd --estricto` | MOVIMIENTO: OK, 12 de 12 salen del lado de la reunión ([salida](pruebas/movimiento_qol.txt)) |
| `tests/salud_ia.gd` | 2 avisos, los mismos que en el 60 y el 61: guaraníes sin mercado al minuto 15 y Palmares con recursos parados ([salida](pruebas/salud_ia.txt)) |
| `tests/torneo.gd --minutes=30 --seeds=2` | Las 30 partidas, **iguales a las mismas semillas del torneo 61**: Ayutthaya 60 %, Etiopía 20 %, guaraníes 50 %, mapuches 70 %, Palmares 50 %, Tawantinsuyu 50 %; la IV en 26 de 30 ([salida](pruebas/torneo.txt)). La IA normal no cambió. Con 2 semillas, Etiopía y los mapuches salen de la banda, igual que en esas semillas del 61; la banda de 35 a 65 % del 61 es con 4 semillas, y sigue valiendo porque las partidas son idénticas |

No hubo cambios en la interfaz: no hizo falta el autotest con ventana.

## Tropiezos

- La etapa estaba parada con 324 partidas sin terminar y medidas antes de la fusión. Se guardaron aparte y se volvió a jugar todo.
- El conflicto de `main.gd`: main había llevado la carga de repeticiones a `guardado.gd`. Sin pasar `set_style` ahí, una repetición con estilo habría jugado con la IA de siempre.
- El SCRIPT ERROR del `Array` sin tipo apareció recién al mirar la salida de error de una prueba corta: `tools/torneo_estilos.sh` la manda a `/dev/null` y la escondía.
- Un `python3 - <<…` que leía `/dev/stdin` pisó el README de la etapa. Se recuperó con `git checkout`.
- Los 4 mocambos de Palmares parecían un arreglo solo para expertos, pero `ia_edificios` vale para todas las dificultades. El torneo normal lo mostró y se volvió atrás.
- Memoria: un solo Godot por vez, en `systemd-run --scope` con 4 GB. El torneo de 8 hilos usó menos de 1 GB, y siempre quedaron más de 12 GB libres.

## Commits

- `9ff0a90`, `392fe6d`, `16980cb`: los estilos, el ajuste y el documento inicial (antes de la pausa).
- «WIP etapa 35»: los datos que habían quedado sin commitear.
- La fusión con main (la carga de partidas usa `set_style`).
- El commit de este README: el arreglo del `Array`, la campana en datos, el torneo de 180 partidas, la nueva medición, el panel y las pruebas.

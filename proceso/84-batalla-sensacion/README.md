# 84 · Sensación de batalla (oleada 2, parte 1)

> **Pedido (2026-12-07):** del documento `docs/diseno/30-mecanicas-tipo-aoe4.md`, lo que no necesita respuesta del autor: **A1** (el «baile» de izquierda a derecha cuando chocan enemigos, una falla), **A2** (el cuerpo a cuerpo rodea al blanco en puestos, como el AoE4; la distancia guarda su separación) y **A3** (la formación marcha al mismo paso y se suelta al contacto; cada uno va a su velocidad; vuelve a formar con una orden nueva). Y la **animación de combate** que acompaña: correr para entrar, guardia antes del golpe, dos o tres variantes por clase de arma elegidas sin azar (id y cuenta de golpes), reacciones al recibir un golpe, el lancero que se planta ante la caballería, la recarga visible de hondas, arcos y arcabuces y el apuntar antes del tiro, todo con los clips de KayKit y los propios (`proceso/71`) y sincronizado con el golpe de la simulación.
>
> **No se hizo** (esperan C-128 a C-131): A4 carga, A5 aceleración, B1 muralla, B2 ingenieros. Quedaron los ganchos: `Sim._al_contacto(e, t)` (la unidad llega al alcance de su blanco: ahí entra el golpe de la carga) y `Sim.paso_vel(e)` (la velocidad de cada paso propio: ahí entran la aceleración, el frenado y la carrera de la carga).
>
> **Quiénes:** el equipo de batalla. **V**, veterano competitivo de AoE4, y **A**, analista de esports (sensación y competencia); los **historiadores** (qué pueblo hace qué); y la parte de **animación** del equipo de arte. Voces simuladas, como en `proceso/35`, `69` y `83`.

## Resultado

Batalla de cerca, mapuches contra Tawantinsuyu, nueve por tipo con ataque en movimiento (`tools/aldeanos_animados.gd --modo=batalla --zoom=9`). Arriba, antes; abajo, después. Antes, un solo montón en el centro que se empuja; después, una pelea más ancha, con los que llegan rodeando a los que ya pelean:

![Batalla antes y después](img/tira_batalla.jpg)

De cerca (zoom 4), después: guardias, variantes del golpe, reacciones, caídos:

![Batalla de cerca](img/tira_cerca.jpg)

El lancero plantado ante los montados (`Lanza_firme`, vitrina de tropas de costado: la lanza baja hacia adelante, el cuerpo inclinado):

![Lancero plantado](img/lancero_firme.jpg)

### Movimiento (`tests/movimiento_qol.gd --estricto`)

Tres casos nuevos de combate. **vaivénL**: cambios de lado del paso de costado respecto del blanco, por unidad y minuto peleando; **temblorL**: milésimas de costado por tick; **deriva**: milésimas por tick que se mueve el que ya pelea; **a la vez**: cuántos pegan a la vez a un mismo blanco (máximo); **suelta**: del primero del grupo que entra en pelea a que pelean todos.

| Caso | Antes | Después |
|---|---|---|
| `choque_frontal_40` (20 contra 20 de cuerpo a cuerpo, de frente) | vaivénL **72,6** · temblorL 11,8 · deriva **10,9** · 1.er golpe 9,0 s · vivos 9 contra 0 | vaivénL **9,2** · temblorL 7,4 · deriva **2,5** · 1.er golpe 9,0 s · vivos 6 contra 0 |
| `rodear_12` (12 guerreros contra 3 lanceros quietos) | pegaron **5/12** · a la vez **2** | pegaron **12/12** · a la vez **4** |
| `formacion_suelta` (16 en formación contra 12 lanceros) | suelta **nunca** · 1.er golpe del guerrero **36,7 s** (jinete 12,1) | suelta **0,0 s** · guerrero **14,8 s** (jinete 12,0) |

Los casos de antes también mejoran, sobre todo el vaivén (la separación de a un tick): depósito 8,91 → 0,45, hueco 13,19 → 4,05 (y trabada 116 → 75 s de unidad), multitud 1,07 → 0,69, bosque 8,16 → 0,51, puerta 3,71 → 2,66, reunión 4,30 → 1,08. Topes nuevos en `--estricto`: vaivénL ≤ 20 y deriva ≤ 5 en el choque, al menos 3 a la vez y 10 que pegan en el rodeo, suelta ≤ 2 s. Salidas: [antes](pruebas/movimiento_antes.txt), [después](pruebas/movimiento_despues.txt).

El 9 contra 0 (y 6 contra 0) de un choque en espejo es el orden de turno (el jugador 0 mueve primero en cada tick); estaba antes y no se tocó acá.

### Rendimiento

| | Antes | Después |
|---|---|---|
| `bench` (200 peleando, ms por tick) | 10,31 · peor 73 | **12,59** · peor 84 ([salida](pruebas/bench.txt)) |
| Batalla de 200 en pantalla (`--modo=fps --soldados=200 --marchan=0 --pelean=200`) | 59,0 FPS · vista 4,82 ms | **60,1 FPS** · vista 4,76 ms ([antes](pruebas/fps_200_antes.txt), [después](pruebas/fps_200_despues.txt)) |

De los 2,3 ms del `bench`: 0,9 son la separación en cada tick (medido con la de a dos ticks, 11,59) y el resto los puestos. La primera versión tenía un pico de **283 ms** en el tick 0: el grupo de 100 que se suelta pedía 183 caminos A* en el mismo tick (ver tropiezos).

### Combates chicos (`tests/micro.gd`)

Los contadores se mantienen: el guerrero le gana a la distancia, el lancero al guerrero (6 vivos de 10, antes 8: rodear ayuda al guerrero), la distancia al lancero, el jinete a la distancia ([antes](pruebas/micro_antes.txt), [después](pruebas/micro.txt)). El kiteo de los honderos dura más (57 s contra 32) y sigue perdiendo.

### Torneo corto (`tests/torneo.gd -- --minutes=30 --seeds=2`, 30 partidas, 4 partes en paralelo)

Antes y después con las mismas semillas (antes: los archivos de la simulación y la vista de `HEAD`):

| Pueblo | Antes | Después |
|---|---|---|
| Ayutthaya | 30 % | 40 % |
| Etiopía | 60 % | **30 %** |
| Guaraníes | 70 % | 60 % |
| Mapuches | 60 % | 70 % |
| Palmares | 40 % | 50 % |
| Tawantinsuyu | 40 % | 50 % |
| Por destrucción | 7 de 30 (minuto 24,7) | 7 de 30 (minuto 24,4) |

Nada se dio vuelta: cinco pueblos se mueven una partida de diez. **Etiopía baja tres** (de 6 a 3 de 10): con diez partidas por pueblo es poco para decir que es el rodeo, pero es lo primero a mirar en el torneo del hito (oleada 3), junto con el jinete noble, que ahora ocupa dos puestos. Salidas: `pruebas/torneo_antes_*.txt` y `pruebas/torneo_despues_*.txt`.

### Hash

`tests/test_determinism.gd`: **OK**, hash **960404** (antes 3519689149). Cambia porque cambian las posiciones: la separación (esquive solo entre aliados, tolerancia entre enemigos, el que pelea no se corre, de a un tick con la mitad del empujón), los puestos alrededor del blanco, el grupo que se suelta al contacto y el acercamiento derecho al blanco (sin A* con la línea despejada, y no más de 16 caminos nuevos hacia un blanco por tick).

## La revisión del panel

**V (veterano):** «Lo primero que se veía en una pelea era el molinete: dos que se buscan y giran uno alrededor del otro. Ya no está. Ahora la línea de adelante se planta y pega, y los de atrás buscan un lugar alrededor, no se meten empujando. Rodear a un lancero suelto con tres guerreros se puede, y una línea de lanceros ya no se atraviesa de a uno. Lo que me falta para que se sienta AoE4 es la carga (A4): ahora el jinete llega antes, pero llega igual que un guerrero.»

**A (analista):** «Para la competencia, la suelta al contacto es la que más cambia: antes el grupo con ataque en movimiento atravesaba la pelea esperando al ancla y los guerreros llegaban a los 37 s; ahora entran todos juntos y el jinete primero. La orden de mover sigue siendo la retirada limpia (micro G y H iguales). Lo que miro en el torneo es que no se den vuelta los contadores; en el micro, el lancero sigue ganándole al guerrero, por menos. El costo en el `bench` (+2,3 ms con 200) entra de sobra en el presupuesto.»

**Historiadores:** «Nada de esto es propio de un pueblo: rodear, plantarse y soltarse son del combate de cualquiera. El lancero que se planta contra los montados vale para todos los que tienen lanceros (el awqa inca, el lancero mapuche, la lanza etíope, la de Palmares y la de Ayutthaya): la lanza contra el caballo está documentada en la resistencia mapuche desde fines del siglo XVI [verificar en las fichas] y en las demás es la respuesta obvia de la infantería con lanza. No es un gesto religioso ni ritual. La honda se recarga con la mano a la bolsa de piedras que ya llevan los honderos incas (`proceso/77`).»

**Animación:** «El ciclo ya no es un reloj que se corrige: sale de lo que le falta al cooldown. Después del golpe, el resto de la animación (el remate; en la distancia, la recarga); después, la guardia (el quieto con el arma lista del soldado, o quedarse apuntando con el arco o el arcabuz tensado); y la preparación de la variante que sigue, a 1,3× (arcos 1,8×, hondas y arcabuces 1,6×), apurada si la cadencia no alcanza, de modo que el impacto cae cuando la simulación pega. De lejos (esqueleto compartido), el ciclo de antes.»

## Cómo se hizo

### A1 · El baile (`Sim._separate`, `reglas.movimiento.separacion`)

- **Esquive de costado solo entre aliados** (los de la naturaleza cuentan como aliados para moverse). Entre enemigos, solo el empuje de centro a centro, y desde una tolerancia más ancha (`tolerancia_enemigo` 120 milésimas, la de siempre es 30): dos que se pegan no se empujan.
- **Lado fijo del par:** cuando dos aliados se cruzan de frente, cada uno se corre a un lado de la recta que los une (el de id menor siempre al mismo lado). El documento proponía guardar el lado unos ticks (`esquive_mantiene_ticks`); no hizo falta: el lado sale de la geometría del par, no de «su derecha», que giraba con cada paso recalculado.
- **El que pelea no se corre:** con orden de ataque y anclado al alcance, se lleva `peleando_pct` (0) del empujón; el resto, el otro.
- **De a un tick** (`separacion_cada_ticks` 1) con la mitad del empujón (`empuje_pct` 35, era 60 de a dos ticks).
- **Vista** (`world_view.gd`): la foto de cada unidad guarda si se movió con **un paso propio** (`mv_tick`). Un empujón la desliza sin girarla ni sumarle pasos de caminar; en combate (anclada con blanco) **mira siempre al blanco**.

### A2 · Rodear al blanco (`Sim._approach_slot`, `reglas.movimiento.rodear`)

- Cada blanco tiene un **anillo de puestos**: el más grande de 12, 8 o 6 (rumbos de una tabla entera, `DIRS12` y `SimGroups.DIRS`) cuya cuerda deja pasar a dos del radio de referencia. Un guerrero rodea a otro con 8, un montado con 8, un elefante con 12.
- A 2,5 casillas o menos, el que pega **reserva el puesto libre más cercano a él** (en orden de turno) y camina hasta ahí; pega cuando está al alcance y en su puesto (o ya peleaba, o está trabado). Los puestos sobre algo sólido no cuentan. Los **montados y elefantes ocupan dos**.
- Sin puesto libre, **espera en un segundo anillo**; si el blanco lo eligió la unidad, cada 5 ticks busca **otro enemigo con lugar** a 3 casillas.
- La reserva no se borra a mano: un puesto está libre si quien lo tenía ya no le pega a ese blanco. Cada 100 ticks se borran los anillos de los muertos. Todo entra en la foto del estado (`SimEstado` recorre las variables).
- La distancia y los edificios, como antes.

### A3 · Soltarse al contacto (`SimGroups.soltar_contacto`, `reglas.grupo.suelta`)

- Con **ataque en movimiento**, cuando un miembro ve a un enemigo (o un miembro recibe el golpe de una unidad), se suelta todo el grupo: cada uno toma su blanco (el más importante a su visión + 3 casillas; si no ve ninguno, el del primero) y va **a su velocidad**. El grupo se borra.
- Con **orden de mover** no se suelta: retirada limpia.
- Después de la pelea cada uno sigue suelto hacia el destino (`resume_amove`); **una orden nueva lo vuelve a formar**.
- Para que soltar 100 a la vez no cueste: con la línea despejada hasta el blanco (a 12 casillas o menos), derecho sin A*; y no más de 16 caminos nuevos hacia un blanco por tick (el que no tiene turno camina derecho y lo pide en el siguiente).

### Animación de combate (`AldeanoAnimado._combate`, `data/arte_animaciones.json → combate`)

- **Correr para entrar:** el cuerpo a cuerpo con orden de ataque que camina usa `Running_A` (el paso sigue a la distancia, no patina). Los de tiro caminan.
- **Ciclo desde el cooldown:** remate o recarga → guardia → preparación de la siguiente variante, con su impacto en el momento del golpe de la simulación. Si la cadencia no alcanza para la animación a su velocidad, se apura (sin guardia).
- **Variantes** (`combate.golpes`), elegidas con el id y la cuenta de golpes (`_h(id, n)`, sin `randf`):

| Golpe | Variantes |
|---|---|
| una mano (`golpe_1m`) | tajo, **tajo alto** (el torso se tuerce y la cadera baja), estocada |
| dos manos (`golpe_2m`) | tajo, **barrido** (el pecho gira de lado a lado), estocada a dos manos |
| lanza (`estocada`) | estocada, **estocada baja** (inclinado, la cadera baja y adelante), **estocada alta** |
| lanza a dos manos | estocada, estocada baja, tajo |
| dos armas | tajo doble, tajo, tajo alto |
| honda y jabalina (`lanzar`) | tiro, **tiro de costado**; los dos con la **recarga** (`Recarga_tiro`: la mano a la bolsa y otra vez arriba) |
| arco | tiro y **tiro alto**; guardia: tensado («fin» del ciclo) |
| arcabuz | tiro, recarga y apuntar; guardia: apuntando |

- **Reacciones** (`combate.reacciones`): con escudo, bloquea en el 60 % de los golpes; si no, sacudida (`Hit_A`), sacudida fuerte (`Hit_B`) o **paso atrás** (`Retroceso`: la cadera hacia atrás y vuelve). Sin azar (id y cuenta de golpes recibidos; antes era `randf`). Solo si le da el tiempo antes de su golpe.
- **Lancero plantado:** con un montado enemigo que avanza a 5 casillas o menos (la vista junta los montados que se movieron en el tick), los lanceros quietos o en guardia pasan a `Lanza_firme`.
- Los clips nuevos son capas sobre los de KayKit en `clips_propios` (sin Blender ni paquetes nuevos). Los ciclos encadenados que usan un clip propio (tiro + recarga) se arman después de los clips propios.

## Tropiezos

- **Pico de 283 ms en el `bench`:** al soltarse los dos grupos de 100 en el tick 0, cada miembro pedía su camino A* hacia el blanco (183 caminos, 230 ms). Primero se probó ir derecho con la línea despejada: no alcanzó (el mapa del `bench` tiene árboles en el medio). Lo que lo arregló es el turno de caminos por tick (`caminos_por_tick`). Peor tick: 75–84 ms, como antes.
- **La cadena tiro + recarga salía sin la recarga:** los ciclos encadenados se armaban antes de los clips propios y `_encadenar` salteaba la animación que faltaba. Se arman en dos pasadas.
- **Un `_doc` adentro de `acciones`** rompía la lectura (todas las acciones se leen como diccionarios): se sacó.
- **La lanza del lancero plantado** apuntaba para atrás (giro de muñeca de 100°) y después casi parada (212°); con 245° queda baja y hacia adelante. Se miró en la vitrina de costado.
- **Comandos con variables** del lado de la terminal los frena el aislamiento del árbol de trabajo: las corridas van en guiones del scratchpad.
- `tests/combate_vista.gd` falla «el recuerdo se dibuja» **también antes** de esta etapa (con los archivos de antes): no es de acá ([salida](pruebas/combate_vista.txt)).

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **960404** (antes 3519689149) ([salida](pruebas/determinismo.txt)) |
| `tests/bench.gd` | 12,59 ms por tick, peor 84 (antes 10,31 y 73) ([salida](pruebas/bench.txt)) |
| `tests/movimiento_qol.gd --estricto` | **MOVIMIENTO: OK**, con los topes nuevos de combate ([salida](pruebas/movimiento_despues.txt)) |
| `tests/civ_smoke.gd` | sin errores ([salida](pruebas/civ_smoke.txt)) |
| `tests/campaign_smoke.gd` | sin errores ([salida](pruebas/campaign_smoke.txt)) |
| `tests/arte_guerra.gd` | **OK**, las cinco ganadas ([salida](pruebas/arte_guerra.txt)) |
| `tests/tutorial_letra.gd` (letra e indefenso) | **OK** los dos ([letra](pruebas/tutorial_letra.txt), [indefenso](pruebas/tutorial_indefenso.txt)) |
| `tests/combate_vista.gd` | una falla, «el recuerdo se dibuja», **la misma con los archivos de antes** ([salida](pruebas/combate_vista.txt)) |
| `tests/salud_ia.gd` | 4 pueblos con avisos (antes 3): el ejército del minuto 12 de Ayutthaya (1) y guaraníes (5) es una foto justo después de una pelea; los avisos de mercado y recursos parados, los de siempre ([después](pruebas/salud_ia.txt), [antes](pruebas/salud_ia_antes.txt)) |
| `tests/grupos.gd`, `tests/ordenes.gd`, `tests/micro.gd` | OK, OK, contadores iguales ([grupos](pruebas/grupos.txt), [órdenes](pruebas/ordenes.txt), [micro](pruebas/micro.txt)) |
| Autotest con ventana, mapuches en llano | **AUTOTEST: OK** a la primera ([salida](pruebas/autotest_mapuches.txt)); captura del comienzo revisada |
| Batalla de 200 (`tools/aldeanos_animados.gd --modo=fps`) | 60,1 FPS (antes 59,0) |
| Torneo corto (30 partidas) | ver arriba |

## Archivos

- `src/sim/sim.gd`: `_separate` (A1), `_approach_slot` y los puestos (A2), suelta al contacto y golpe a un miembro (A3), `_approach` derecho y turno de caminos, ganchos `_al_contacto` y `paso_vel`.
- `src/sim/sim_groups.gd`: `soltar_contacto`. `src/sim/sim_entity.gd`: `slot_t`, `slot_i`.
- `data/reglas.json`: `separacion_cada_ticks`, `movimiento.separacion` (tolerancia_enemigo, peleando_pct, empuje_pct), `movimiento.rodear`, `grupo.suelta`.
- `src/game/world_view.gd`: paso propio, mirar al blanco, montados que avanzan.
- `src/game/aldeano_animado.gd`: `_combate`, `_reaccion`, `_variantes`, correr al atacar, plantarse; `data/arte_animaciones.json`: `combate`, acciones y clips nuevos.
- `tests/movimiento_qol.gd`: casos `choque_frontal_40`, `rodear_12`, `formacion_suelta`.

## Commits

- El de este README: A1–A3, animación de combate, pruebas, proceso, índice y estado.

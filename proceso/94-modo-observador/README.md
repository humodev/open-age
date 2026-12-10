# 94 · Modo observador y de relato (2026-12-10)

> **Pedido:** una capa de observador y relator para mirar partidas (IA contra IA, repeticiones y, más
> adelante, partidas en red) que se lea como las transmisiones del AoE4 (`docs/analisis/aoe4-videos-1v1-y-civs.md`,
> §3.2 y la brecha más grande que encontró; pilar P13 «Momentos y relato» de `docs/diseno/32`). Barra
> comparada por jugador (de 2 a 8, compacta para muchos), colas de producción, páginas de estadísticas,
> relojes de victoria grandes (el hito de la IV lo ve el observador, no los jugadores: C-142 c), contador de
> la mecánica de cada pueblo, visión por jugador y ejércitos en el minimapa, cámara del relator (sobre
> `--cine`), línea de tiempo con marcas, tarjetas de los jugadores y vista limpia. Equipo de interfaz con
> los expertos del AoE (lidera el analista de esport). **Solo interfaz: el hash no cambia.**

## Qué hay

![1 contra 1, minuto 13: Palmares contra Ayutthaya, página de economía](capturas/1v1.jpg)

**Barra comparada arriba.** En el 1 contra 1, un bloque a cada lado y el centro del AoE4: reloj,
aldeanos contra aldeanos, militares contra militares y la **tira y afloja** (puntaje, valor del ejército o
ingreso por minuto; `T` o clic la cambia). Cada bloque: estandarte con el color del jugador y la **faja
tejida de su pueblo** (la de `proceso/68`), nombre, pueblo, edad y, si levanta un hito, la barra «II → III
64 %»; los cuatro recursos con su **ingreso por minuto** y la pastilla de **aldeanos en cada uno**; el
recurso propio con su tope (mit'a, fama); aldeanos y **ociosos**, militares, **valor del ejército**,
población y el **contador de la mecánica propia**. Clic en el estandarte: la cámara va a ese jugador.

**Colas de producción** debajo de cada bloque (`Q` las esconde): lo que entrena, investiga o levanta,
los hitos y la maravilla primero (con borde dorado y el tiempo que les falta al ritmo de ahora), con la
barra de avance y el tiempo. Clic: la cámara va al edificio.

![Todos contra todos de 8, minuto 13: barra compacta, tira de puntaje, página de combate, ejércitos en el minimapa](capturas/ffa8.jpg)

**De 3 a 8 jugadores**, la barra se vuelve compacta: una columna por jugador ordenada por equipo, con los
mismos datos en chico y la tira de todos abajo, junto al reloj.

**Páginas de estadísticas** (abajo a la derecha; `Tab` o las pestañas): *Economía* (juntado, ingreso
por minuto, tiempo ocioso de los aldeanos, aldeanos muertos, comercio), *Combate* (bajas, muertes, valor
destruido, valor perdido, valor del ejército) y *Progreso* (minuto de la II, la III y la IV, mejoras,
sitios tenidos/total · tomados, puntaje). El mejor de cada columna va resaltado: es lo que el relator lee
en voz alta.

**Relojes de victoria**, grandes y debajo de la barra: sitios sagrados (quién los tiene y cuánto falta),
maravilla en pie o en obra, **hito de la IV en obra** (el observador lo ve aunque los jugadores no: C-142 c),
**hitos caídos** de un jugador («cayeron 2 de 3») y tiempo límite con quién gana si termina ahora.

**Contador de la mecánica de cada pueblo** (`data/observador.json → mecanicas`): Mit'a con su tope
(Tawantinsuyu), Kawiñ hechos y ganado en los corrales (mapuches), Fama (Palmares), avance de la corte
nueva y mudanzas (Etiopía), elefantes y barrios (Ayutthaya), rozas y la vía elegida, misión o monte
(guaraníes).

**Visión** (arriba del minimapa, o `0` y `1`–`8`): todo, o la niebla de cada jugador (lo que él ve, en el
mundo y en el minimapa). **Fuerza de los ejércitos en el minimapa** (`M`): un círculo por celda de 8
casillas y jugador, del tamaño de la raíz del valor; con la niebla de un jugador, solo lo que él ve.

**Cámara del relator.** `F` sigue la pelea más grande (calor de los golpes recientes por celda, que se
apaga en 3 s); `C` es el director: va a la pelea si la hay, si no al último suceso de menos de 20 s, y si
no recorre a los jugadores (su ejército o su base) cada 14 s; `Espacio` salta a los sucesos, del más nuevo
al más viejo. El movimiento es el suavizado de `--cine` (`Cine.suave`, compartido). Mover la cámara a
mano apaga el modo.

![Repetición en el minuto 11: marcas sobre la línea de tiempo, corte nueva al 78 %](capturas/repeticion.jpg)

**Línea de tiempo con marcas**: edades, hitos en obra (el de la IV en rojo), hitos caídos, sitios,
maravillas, **peleas** (6 muertes o más en una celda de 14 casillas sin pausas de más de 12 s),
**incursiones** (4 aldeanos muertos en la misma pelea), derrotas y victoria; cada una con el color del
jugador y su ícono. En vivo, clic lleva la cámara; en la repetición, **salta 10 s antes** de ese momento
y la cámara queda ahí. Las marcas van **en la repetición** (`obs`), así que abre con la línea entera.

![Tarjetas de los jugadores, 3 contra 3](capturas/tarjetas.jpg)

**Tarjetas de los jugadores** al empezar (7 s; `P` las vuelve a abrir): estandarte, emblema, pueblo,
su frase, equipo, y si es IA, su estilo y dificultad. **Vista limpia:** la tecla del modo foto (`O`).

**Entradas:** «Mirar IA contra IA» del menú, las repeticiones y `--observador` (sale solo con `--aivai`;
`--observador=0` vuelve al HUD de antes). Tema claro y estilo pintado de fábrica (`proceso/91`, `68`).

## Cómo lee la partida (y cuánto cuesta)

- `src/game/observador/obs_resumen.gd`: **una pasada** por las entidades cada 5 ticks (0,5 s de juego):
  recursos, aldeanos por recurso, ociosos, militares y su valor, colas, hitos en obra, contadores, sitios
  y el ejército por celda. El ingreso por minuto es el de `PanelDatos` (que ya muestreaba la interfaz).
- `src/game/observador/obs_registro.gd`: los **sucesos** de cada tick (muertes, edades, hitos, sitios…)
  para lo que la simulación no lleva (aldeanos muertos, valor destruido y perdido, hitos caídos, kawiñ,
  mudanzas, tiempo ocioso) y para las marcas. Corre en toda partida (una pasada por los sucesos), también
  al re-simular una repetición o con `--adelantar`; se guarda en la repetición con muestras cada 10 s, y al
  saltar vuelve desde la muestra más cercana.
- `src/game/observador/observador.gd`: el dibujo (seis lienzos a 4 por segundo) y la cámara.
- La foto de la interfaz que prepara otro agente (`proceso/89`) todavía no estaba en `main`; se leyó con
  los accesos de siempre (`PanelDatos`, `CuentaGrande`, `sim.score`), sin tocar la simulación.

**Costo, todos contra todos de 8 en el minuto 10–11** (`--perf`, misma semilla, ventana real):

| | FPS (tres lecturas de 5 s) |
|---|---|
| HUD de antes (`--observador=0`) | 48 · 45 · 46 · 41 · 46 · 46 |
| Observador | 37 · 48 · 46 (antes del arreglo del estandarte: 40 · 40 · 43) |

El resumen tarda **3,1 ms cada 0,5 s** (0,15 ms por cuadro en promedio) y el dibujo y la lógica de la
capa **1,2 ms por cuadro**. Cuesta de 2 a 3 FPS en el peor caso (ocho jugadores), con ruido de ±4.

## Revisión de los expertos

**Analista de esport (lidera):** «Por fin se puede contar una partida sin abrir paneles. La tira y afloja
con tres medidas es lo que pedía el §3.2, y lo resaltado en las páginas es exactamente lo que se lee en
voz alta ("valor destruido 2,7 k contra 935"). El hito de la IV en obra como reloj grande arma la carrera
de bases. Falta lo que el AoE4 tampoco tiene y los relatores piden: gráficos en vivo de ejército y
bajas, y aldeanos muertos en los últimos 60 s; y un informe de la repetición que encuentre las vueltas
(las marcas ya son el material).»

**Veterano:** «Las colas con tiempo dicen el plan ("tres tecnologías y ningún aldeano en cola"). En el FFA
de 8, las colas compactas muestran cinco cosas: alcanza para leer quién se arma. El director funciona,
pero salta de base en base cuando no pasa nada; está bien, el relator llena los silencios.»

**Jugador nuevo:** «Entendí quién iba ganando mirando la tira, y el contador de Palmares ("Fama 21/300")
me dijo que ese pueblo juega distinto sin leer la ficha.»

**Arte:** «Los estandartes con la faja de cada pueblo hacen la asimetría visible desde lejos. Las
tarjetas usan los emblemas de la elección de pueblo; con los retratos de las guías quedarían mejor.»

## Tropiezos

- `-1 << 40` no compila en GDScript 4.7 (solo operandos positivos): `-(1 << 40)`.
- Las lambdas de varias líneas dentro de un arreglo literal (`[rect, func(): …, "ayuda"]`) son ambiguas para
  el analizador: pasaron a métodos.
- El HUD del jugador local seguía asomando (la barra de paneles, el puntaje y los sucesos chicos de la
  derecha son de `panel_partida`, no del HUD): se ocultan aparte.
- El panel de estadísticas se salía por la derecha y la línea de tiempo en vivo lo pisaba: la línea va
  entre el minimapa y el panel, y en la repetición el panel sube por encima de su barra.
- Las partidas de IA contra IA no se guardaban como repetición; para probar se agregó
  `--guardar-repe=ruta` (también guarda `obs`), que la repetición borra de sus argumentos al cargarse.
- La faja del estandarte dibujada vuelta por vuelta sumaba cientos de objetos por cuadro con 8
  jugadores: ahora es un solo rectángulo repetido.
- Durante la prueba se corrió una captura con 4 instancias de prueba abiertas (no se esperó el turno una
  vez); las demás esperaron.

## Pruebas

| Prueba | Resultado |
|---|---|
| `test_opciones`, `test_paleta`, `iconos`, `grilla` | OK ([pruebas/](pruebas/)) |
| `test_determinism` | OK, hash 960404 (la simulación no se tocó) |
| `test_replay` | OK |
| `guardado` | 1 fallo: «foto igual false» en la campaña de Etiopía 1 (la foto, no el observador: no usa nada de lo tocado salvo `Guardado.avanzar` sin llamada); lo demás OK |
| Autotest con ventana (`--autotest --civ=guaranies --terreno=llano`) | AUTOTEST: OK (263 controles) |

Capturas: `--aivai --adelantar=S --shot=… --obs=sin_tarjetas,pagina=1,pelea`; la repetición, de una
partida de 16 minutos guardada con `--guardar-repe` y abierta con `--replay=… --desde=6600`.

## Lo que falta

- Partidas en red como observador (necesita un lugar de espectador en la sala).
- Gráficos en vivo (ejército, bajas, aldeanos muertos en los últimos 60 s) y chat con hora.
- Guardar las partidas de «Mirar IA contra IA» en la lista de repeticiones (hoy solo con `--guardar-repe`).
- Pasar el resumen a la foto de la interfaz de `proceso/89` cuando entre.

## Commits

- Proceso 94: modo observador y de relato.

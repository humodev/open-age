# 95 · Barrido de errores (2026-12-10)

## Pedido

Del equipo técnico: arreglar las fallas conocidas que dejaron las últimas fusiones (con su causa, sin aflojar pruebas salvo que una decisión documentada las haya dejado viejas), correr toda la batería sin ventana (menos `galeria_grilla.gd`, que se cuelga sin ventana) y un autotest con ventana sin `SCRIPT ERROR`.

Cambios chicos y puntuales: hay otros agentes en paralelo (rendimiento de `src/sim`, mapas, observador). El hash de determinismo **no cambió**: 599034214 después de fusionar `main` (960404 antes de la fusión, igual al de `proceso/93`).

## Fallas, causa y arreglo

### 1 · Cinco `SCRIPT ERROR` de la fauna en `WorldView.dibujar`

- **Síntoma** (`proceso/93`, autotest con ventana): `Trying to assign invalid previously freed instance` en la línea de `_fauna_viva` de `dibujar`. `tests/mundo_capturas.gd` lo repite sin ventana (28 veces).
- **Causa**: la caza viva está en dos listas de la vista, `_rocas` y `_fauna_viva` (`proceso/63` y `79`). Cuando un animal salvaje se va sin morir —un rebaño salvaje que se reclama (`Sim`, evento `absorbed` y `animal_reclamado`) o `remove_quietly`— el evento `absorbed` liberaba el nodo pero dejaba la entrada en las dos listas; recién la limpiaba el siguiente `_publicar`. Con la simulación en hilo (`proceso/79`), `dibujar` corre **antes** de publicar los ticks del cuadro, así que cada animal reclamado daba un cuadro con el nodo liberado (los cinco errores del autotest: cinco animales); en pausa, uno por cuadro. Se encontró con una traza temporal: los ids eran animales muertos, fuera de `visuals` y todavía en `_rocas`.
- **Arreglo** (`src/game/world_view.gd`): `absorbed` y `_on_died` sacan el id de `_rocas` y de `_fauna_viva` en el momento.
- **Resultado**: `mundo_capturas.gd` sin errores de la fauna (quedan los de `save_png`, que sin ventana no tiene imagen: la prueba es para correr con ventana); autotest con ventana, abajo.

### 2 · `tests/combate_vista.gd`: «el recuerdo se dibuja»

- **Causa**: la prueba de `proceso/72` cambiaba la niebla y llamaba a `render` esperando que el edificio se actualizara en el cuadro. Desde `proceso/79` los edificios se actualizan **en el tick** (`on_tick` → `_publicar` → `_tick_edificio`), no en cada cuadro; en el juego la niebla solo cambia con un tick, que siempre llama a `on_tick`. La vista hace lo correcto; la prueba quedó vieja por esa decisión.
- **Arreglo** (`tests/combate_vista.gd`): la prueba llama a `view.on_tick([])` antes de `render`, como el juego. No se aflojó ninguna comprobación.
- **Resultado**: `RESULTADO: OK` (18 de 18).

### 3 · `tests/casillas.gd`: 8 fallas del lof y el mocambo

- **Causa**: error real de la interfaz. El lof (mapuches) y el mocambo (Palmares) llegan a **12 investigaciones** desde que son almacén de más recursos (`proceso/85`, la ruka y el nuevo papel del lof; el mocambo junta las del almacén y las militares). El submenú «Investigaciones» tiene 11 casillas (V es Volver), así que una quedaba sin casilla y **no se podía investigar**: el saber propio `makun` del lof y los `fojos_estrepes` del mocambo.
- **Arreglo** (`Controller._ubicar_investigaciones`): si son más de 11, las primeras (las militares: marcha) quedan en la grilla de afuera, en sus casillas libres, y el submenú lleva el resto. El nombre del submenú cuenta lo que muestra.
- **Resultado**: `CASILLAS: 652 grillas revisadas, OK`. Lof: `Q aldeano · W explorador · E guerrero · R guardia · X guía · V expulsar · C Investigaciones (11) · A marcha`.

### 4 · `tests/guardado.gd`: «foto campaña etiopía 1»

- **Causa**: error real de la simulación, no un detalle de bytes. El caché de caminos de `SimMap.find_path` (`_pcache`) guardaba **el mismo arreglo** que devolvía; la unidad lo consume y lo vaciaba también en el caché. Una foto (`SimEstado`) copia los arreglos por valor, así que en la partida cargada el caché quedaba lleno y en la original vacío: después la cargada podía enganchar un camino donde la original hacía un A* nuevo. En la campaña de Etiopía la diferencia quedó en el caché (hash igual), pero podía desincronizar una reconexión en red o una partida guardada.
- **Arreglo** (`src/sim/sim_map.gd`): el caché guarda una copia (`r.duplicate()`). Hash igual: en la partida de prueba la entrada vaciada nunca se volvía a usar.
- **Resultado**: `foto campaña etiopía 1 … foto igual true → OK`; `GUARDADO: OK`.

### 5 · `tests/salud_ia.gd`: cuatro pueblos con avisos

Se midió con una prueba aparte (mismas partidas, semilla 901): militares hechos y muertos por minuto.

| Pueblo | Aviso | Hechos / muertos al 12 | Lectura |
|---|---|---|---|
| Mapuches | ejército 0, sin mercado | 30 / 30 (contra Tawantinsuyu, que hizo 58) | pierde las peleas: balance |
| Guaraníes | ejército 0, sin mercado | 23 / 23 (contra Etiopía, 30) | igual |
| Ayutthaya | ejército 7 | 23 / 16 (contra Palmares, 45) | foto justo después de una pelea |
| Palmares | sin mercado, recursos parados | 45 hechos | economía (los avisos de siempre) |

La IA entrena en los cuatro; el mercado espera 20 aldeanos en la II (`SimAI`), que con peleas constantes no llegan. **Ninguno es un error**: son de balance y quedan para el torneo del próximo hito.

### 6 · Lo demás de la batería

- **`tests/equidad.gd` y `tests/sitios.gd` se morían sin memoria** (código 137, el `MemoryMax=4G` del scope; el diario dice `oom-kill`). Cada `Sim` queda viva por sus ciclos (IA, módulos, comercio) hasta `soltar()`, y estas pruebas arman 50 a 150 partidas seguidas. Ahora sueltan cada una al terminar de medirla: `EQUIDAD: OK` y `SITIOS: OK` en 66 y 99 s.
- `tests/mundo_capturas.gd` sin ventana: los `save_png` sobre null son del modo sin ventana (no es una falla).

## Batería completa

Sin ventana, una a la vez, cada una en `systemd-run --scope -p MemoryMax=4G`, en este worktree y **después de fusionar `main`** (cinco mapas, observador, materiales): [pruebas/despues_de_main.txt](pruebas/despues_de_main.txt).

| Prueba | Resultado |
|---|---|
| test_determinism | OK, hash **599034214** (el de `main`) |
| casillas, combate_vista, guardado | OK con los arreglos 2 a 4 |
| equidad, sitios | OK con `soltar()` (antes, sin memoria) |
| bench, civ_smoke, campaign_smoke, mapas_validos, test_paleta, test_replay, tutorial_letra, verificar, arte_guerra, asedio, cierre, comercio, depositos_lejos, facil_sitios, grilla, grupos, hitos_unicos, iconos, juego_tardio, jugabilidad, lecciones, maravilla, materiales_utileria, micro, movimiento_qol, opciones_partida, ordenes, red, red_condiciones, red_relevo, respuestas_mecanicas, saberes, seleccion_pueblo, sonido_civ, test_opciones | OK, sin `SCRIPT ERROR` |
| salud_ia | 4 pueblos con avisos, de balance (punto 5; [salida](pruebas/salud_ia.txt)) |
| mundo_capturas | sin errores de la fauna; quedan 5 `save_png` sobre null, propios del modo sin ventana |

Las largas (ai_match, carga_4v4 —30 min: 552 s → 1,1 s—, economia, equipos, escenarios_caben, estilos_ia, mapas_smoke y torneo con `--minutes=10 --seeds=1`) corrieron antes de la fusión, todas OK y sin `SCRIPT ERROR`; no se repitieron después porque sus archivos no cambiaron con la fusión salvo el generador de mapas, que cubre `mapas_validos`. Ojo: una parte de esa primera vuelta pudo correr en otro worktree (abajo, tropiezos).

## Autotest con ventana

`godot --path . -- --autotest --civ=tawantinsuyu --terreno=llano`, una vez: **AUTOTEST: OK** a la primera, **0 `SCRIPT ERROR`** (antes, cinco de la fauna) ([salida](pruebas/autotest.txt)).

![Captura del autotest: Tawantinsuyu en la IV, con el panel de construcción por edad](img/autotest.jpg)

## Tropiezos

- El worktree no tenía `.godot/`: las pruebas no encontraban las clases globales hasta importar (`--import`).
- El primer arreglo de la fauna (solo en `_on_died`) no alcanzaba: la traza mostró que los animales se iban por `absorbed`, no por `died`.
- Con tres pruebas de otros agentes corriendo, cada corrida esperó lugar (`free -g` y `pgrep`).
- **La carpeta de borradores se compartía con otro agente**: escribió su propio `g.sh` (el lanzador de Godot) encima del mío y algunas corridas fueron a su worktree (se notó porque un error citaba una mejora, `ingenieria_asedio`, que acá no existe; es de su trabajo en curso: un efecto `habilita` sin `edificios`, que `Controller.effects_text` no aguanta). Desde ahí todo corre con un lanzador propio que antes de empezar comprueba que el worktree tiene los cambios de esta etapa, y se repitió la batería. Para la falla 4 se confirmó acá mismo: sin la copia, la foto vuelve a dar bytes distintos; con la copia, iguales.

## Commits

- `WIP proceso 95: barrido de errores` y la fusión con `main`.
- `Proceso 95: barrido de errores` (este README, índice y estado).

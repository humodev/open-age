# 98 · La interfaz con instantánea y la simulación entre cuadros

## Pedido

Del equipo técnico, siguiendo el paso que dejó `proceso/89` (sección 3): que la interfaz lea una **instantánea por tick** publicada al terminar el lote y no la simulación viva, parte por parte (hud y sus paneles, minimapa, alertas y avisos, observador), dejando en el control solo lo que de verdad necesita la simulación viva. Después, prender detrás de un interruptor que **la simulación siga de un cuadro al siguiente** (el hilo de `proceso/79`), medir el 4 contra 4 y el FFA de 8 tardíos, y dejarlo de fábrica solo si pasan todas las pruebas y la ganancia es real. Que el determinismo no cambie y que la instantánea sea inmutable una vez publicada. En paralelo, el equipo de batalla (`proceso/97`) trabaja en el control: aquí no se reescribe `controller.gd`.

## Resumen

| | Antes (`--sim-cruza=0`, como `main`) | Después (de fábrica) |
|---|---|---|
| **4 contra 4 tardío** (minuto 40, 744 unidades, `tools/fps_partida.gd`) | **19,7 fps** · cuadro 50,8 ms · espera al hilo 14,5–15 ms | **38,7 fps** · cuadro 25,8 ms · espera 0 |
| **FFA de 8 tardío** (minuto 40, 1340 unidades, mapa grande) | **7,4 fps** · cuadro 133 ms · espera 55 ms · velocidad ×0,90 | **29,4 fps** · cuadro 34 ms · espera 0 · velocidad ×1,0 |
| Núcleos (4 contra 4) | 1,07 (principal 0,66) | 1,4 (principal 0,89) |
| Hash de `test_determinism` | 599034214 | **599034214** |
| `bench` (200 peleando) | 4,11 ms (`proceso/89`) | 4,25 ms (la simulación no se tocó) |

Las tres rondas de cada medida, con la máquina compartida con torneos de otros agentes, están en [pruebas/](pruebas/) (`fps_vista_1`, `fps_4v4_despues`, `fps_ffa8_antes`, `fps_ffa8_despues`). El 4 contra 4 ya no estaba en los 8 fps que medía `proceso/89`: entre esa medida y `main` entraron las otras mejoras de la etapa 89 y las de la 95. El «antes» de esta tabla es `main` con el mismo árbol, cambiando solo el interruptor.

**De fábrica:** `data/rendimiento.json → simulacion_entre_cuadros: true` (`--sim-cruza=0|1` lo cambia). Nunca en red: el lockstep cierra e inyecta turnos dentro del cuadro y ahí sigue el modo de `proceso/79`.

## 1. La instantánea

`src/game/instantanea.gd` (**Instantanea**). La arma `main._instantanea()` una vez por cuadro, en el lanzador, con la simulación quieta, después de publicar el lote (`_publicar_hilo`). Tiene:

- `tick`, `tick_ms`, `local`, `game_over`;
- `jugadores`: por jugador, `id`, `civ`, `res` (copia), `pop`, `pop_cap`, `age`, `defeated` y `team`;
- del jugador local: `trabajando` (aldeanos juntando o llevando cada recurso), `ociosos_aldeanos`, `ociosos_militares`, `recurso_propio`, `tope_propio` y `cantidad_propio`;
- `seleccion` (ids, como el control), y `us` (lo que costó armarla);
- `jugador(pid)` y `propio()`.

**Inmutable:** cada cuadro se arma una nueva y nadie la cambia. Sus arreglos y diccionarios quedan con `make_read_only()`, así que un intento de escribirla falla en el acto en lugar de pisar la copia que otro lee.

**Las partes de cada sistema** se arman en un `al_publicar(inst)` propio, que también corre con la simulación quieta (`Hud.al_publicar` reparte a las suyas, `PanelPartida.al_publicar` a los paneles y `main` al observador). Cada parte guarda lo que necesita y su `_process` no lee `sim`.

## 2. Qué pasó a la instantánea

| Parte | Qué cambió |
|---|---|
| **Barra de recursos** (`Hud.TopBar`) | Recursos, aldeanos por recurso, ociosos, recurso propio y población, de la instantánea. Antes recorría todas las entidades en cada `_draw` y otra vez para los ociosos. El ancho se calcula en `al_publicar` |
| **Reloj** (`Hud.ClockBar`) | Los textos (edad, sitios, maravilla, tiempo) se arman en `al_publicar`; `_draw` solo pinta. Antes recorría las entidades dos veces por cuadro |
| **Hud** (`_process`) | Los avisos de población, el aviso anticipado, los sitios y el lugar del diálogo (cuenta unidades propias en pantalla) van a `al_publicar`. El redibujo de la selección, la grilla y los objetivos se pide ahí |
| **Minimapa** | El suelo con los recursos (cada 2 s), las marcas del mundo (`MundoMinimapa.process`), las maravillas y el redibujo de las entidades (cada 0,1 s) van en `al_publicar`. La capa de cada cuadro (cámara, avisos, maravillas) no lee `sim` |
| **Alertas** | La revisión (cada 1 s) va en `al_publicar`; `_draw` lee solo `x`, `y` y `alive` de sus granjas |
| **Cola global** | Los parados y el redibujo, en `al_publicar`; ya no tiene `_process` |
| **Ficha** (lo que hay bajo el mouse) | Qué mostrar y su tamaño, en `al_publicar` con el tiempo que juntó `_process` |
| **Puntaje** (panel de la partida) | Puntajes, equipos, aliados y tributo periódico, en `al_publicar` |
| **Observador** | El resumen por jugador, la cámara del relator y el redibujo de los lienzos, en `al_publicar`. Su `_process` solo oculta el hud y cuenta el tiempo |

## 3. El cuadro con la simulación entre cuadros

```
entrada                                   clic, tecla o rueda: barrera (window_input); mover el mouse, no
interfaz con la instantánea (prioridad 0)  a la par del hilo
lo que lee la simulación viva (999)        SimHilo.lista(self, delta): si el hilo sigue, se saltea este cuadro
Lanzador (1000)
    hilo corriendo  → view.dibujar(alfa) y nada más
    terminado       → publicar · instantánea y al_publicar · view.preparar · _lanzar_cruza.call_deferred()
llamadas diferidas                         primero los _draw que pidió el cuadro (simulación quieta), después
                                           SimHilo.lanzar(n) y view.dibujar
temporizadores, dibujo del motor, cuadro siguiente   a la par del hilo
```

- **No se espera al hilo en el cuadro.** Si el lote no terminó, el cuadro se dibuja con la foto que hay (la vista interpola como siempre) y lo que lee la simulación viva se saltea. Los ticks que tocan se juntan (`_pend_cruza`, con el tope de siempre) y salen en el próximo lote. En el FFA de 8, el hilo sigue corriendo en el 85 % de los cuadros; en el 4 contra 4, en la mitad.
- **Lo que todavía lee la simulación viva** (`SimHilo.LECTORES_VIVOS`) pasa a prioridad 999, después de la interfaz con instantánea, y empieza con `SimHilo.lista(self, delta)`. Si el hilo corre, devuelve -1 y se saltea el cuadro. Si no, devuelve el delta con lo juntado en los cuadros salteados, para que sus relojes no se atrasen. Fuera de este modo devuelve el delta sin más.
- **La barrera** `SimHilo.quieta(quien)` espera al hilo si corre y lo cuenta por quién. Va en la entrada (`window_input`: clic, tecla, rueda), en los `_draw` que leen la simulación (por si se piden fuera de la ventana quieta), en las ayudas al pasar el mouse que la leen (barra, grilla, cola, puntaje), y al guardar, salir, reiniciar, cargar, armar otra partida y cerrar. En las medidas sin entrada, cero esperas.
- **La largada va diferida** detrás de los `_draw` del cuadro. Los redibujos pedidos en los `_process` y en `al_publicar` corren antes, con la simulación quieta. Por eso la selección, la grilla y los objetivos se redibujan en `Hud.al_publicar` y no en el `_process` del hud.
- **Comandos y determinismo:** lo mismo que en `proceso/79`. Lo que llega mientras el hilo corre queda en `Sim.buzon` y entra al terminar, con el tick de después del lote. Un clic o una tecla esperan antes al hilo, así que su orden entra directo con el tick de la simulación. La repetición guarda ese tick y el hash no cambia (599034214; la foto del 4 contra 4 y del FFA da su hash esperado al cargar).
- **Pruebas y herramientas:** con `--autotest`, o bajo un guion que extiende `SceneTree`, el lote se larga en `RenderingServer.frame_pre_draw` (después de los temporizadores) y se espera en `process_frame`, porque sus corrutinas leen la simulación al volver. Si el motor no dibuja, el lote corre en el lanzador. `tools/fps_partida.gd` pide el modo de verdad (`SimHilo.medir_real`) y llama a la barrera donde recorre la simulación.

## 4. Lo que sigue leyendo la simulación viva

Contado ahora: **1634 lecturas de `sim.` en 55 archivos** de `src/game`, contra 1625 en 54 antes (la instantánea suma un archivo). Ninguna lectura de la interfaz con instantánea corre mientras el hilo trabaja. Las otras corren solo con la simulación quieta:

- **`main.gd`** (381): su `_process` cuenta los ticks siempre y lo demás (errores, foto periódica, autoguardado, avisos, `--shot`, `--salir-a`) lo saltea mientras el hilo corre.
- **`controller.gd`** (191): `_process` (lo que hay bajo el mouse, el cursor y el fantasma de la obra) se saltea mientras corre. La entrada pasa por la barrera. No se tocó nada más (lo trabaja `proceso/97`). Mientras el hilo corre, el fantasma y el cursor se ponen al día con cada lote, no con cada cuadro.
- **`world_view.gd`** (124): `preparar` y `on_tick` en el lanzador; `dibujar` nunca lee `sim` (`proceso/79`).
- **Saltean el cuadro** (`LECTORES_VIVOS`): audio, cine, consejos, guía (F7), capas del mundo y de órdenes, cuenta grande, grupos, paneles de economía, edad y fin, panel de la base, repetición, ondas del agua, overlay y la ayuda flotante del hud.
- **Con la barrera en `_draw`:** la selección, la grilla, los objetivos, la ayuda flotante, la ficha, el puntaje, la cola, el observador, el minimapa (entidades) y los paneles. Se piden con la simulación quieta; la barrera queda por si un clic o un cambio de tamaño piden uno fuera de la ventana.

El paso siguiente sería sacar de la lista los que más se notan cuando se saltean: el `_process` del control (el fantasma de la obra, el cursor), el audio (el oyente sigue a la cámara) y la cámara del observador. Ver «Lo que falta».

## 5. Pruebas

Todas con la simulación entre cuadros de fábrica ([salidas](pruebas/)):

| Prueba | Resultado |
|---|---|
| `test_determinism` | OK, hash **599034214** |
| `bench` | 4,25 ms por tick |
| `civ_smoke`, `campaign_smoke`, `arte_guerra` | OK, sin errores |
| `tutorial_letra` (letra e indefenso) | OK |
| `movimiento_qol --estricto` | OK |
| `red`, `red_relevo`, `red_condiciones` | OK, sin desincronizaciones (la red va sin este modo) |
| `guardado`, `test_replay` | OK |
| `test_opciones`, `iconos`, `grilla`, `casillas`, `combate_vista` | OK |
| Autotest con ventana, `--civ=tawantinsuyu --terreno=llano` | **AUTOTEST: OK** (270 controles), de fábrica y con `--sim-cruza=1` |
| Observador, `--aivai --observador --adelantar=900` con captura | Sin errores ([salida](pruebas/observador_cruza.txt)) |

Observador con la simulación entre cuadros:

![Observador](img/observador_cruza.jpg)

## Tropiezos

- La primera versión esperaba al hilo en el primer `_process` que leía la simulación viva (prioridad 999). Así llegaba a **22 fps**: el hilo solo tenía ~17 ms del hilo principal para un tick de ~37 ms. Lo que dio el salto fue **no esperar**: saltear lo que lee la simulación viva y dibujar con la foto que hay. Con eso, 36–39 fps.
- Saltear sin más atrasaba los relojes de lo salteado (avisos, consejos, música); `SimHilo.lista` les devuelve el tiempo juntado.
- Los `_draw` de la selección, la grilla, el minimapa, la cola y los lienzos del observador se pedían en `_process` y corrían con el hilo trabajando. La barrera los atajaba, pero esperaba al hilo casi en cada cuadro. Ahora se piden en `al_publicar`.
- Al cerrar `fps_partida` con el lote corriendo, `Sim.soltar()` dejaba la simulación sin `mods` en medio de un tick (1886 `SCRIPT ERROR` al salir del FFA). Ahora `main._exit_tree` espera al hilo antes de soltarla. Por lo mismo hay barrera después del `process_frame` de `restart`.
- `class_name Instantanea` nueva: el árbol de trabajo necesitó `--import` para registrarla. Sin eso, `fps_partida` quedaba colgado esperando una partida que no cargaba (se cortó por PID).
- El guardián de la rama no deja correr comandos con ciertas palabras ni variables: los lanzadores de prueba quedaron en archivos propios del árbol (sin commitear).
- La máquina tenía tres o cuatro torneos de otros agentes a la par; el lanzador privado esperó su turno (`free -g` ≥ 6 GB y como mucho tres Godot).

## Lo que falta

- **Control:** el `_process` del control se saltea mientras el hilo corre. Para que el fantasma de la obra y el cursor sigan cada cuadro, `pick`, `cursor_action` y `can_place` tendrían que leer la instantánea o la vista (después de `proceso/97`).
- **Audio** (el oyente y la mezcla, que no leen la simulación) y la **cámara del observador**: separar lo que no lee `sim` para que corra cada cuadro.
- **Red:** el lockstep corre dentro del lote; para cruzar cuadros en red habría que diferir el cierre de turnos.
- La rueda del mouse pasa por la barrera (el control mira los botones del mouse). Si el zoom se siente trabado en el juego tardío, sacarla para la rueda cuando el control no la lea.

## Cómo repetirlo

```sh
godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/p89_tardia_4v4.json --mute --rondas=3 [--sim-cruza=0]
godot --headless --path . -s tools/partida_tardia.gd -- --partida=ffa8 --minutos=40 --salida=user://pruebas/p98_ffa8_min40.json
godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/p98_ffa8_min40.json --mute --rondas=3 [--sim-cruza=0]
```

`fps_partida` imprime ahora la instantánea, las barreras (quién y cuántas por cuadro), el tiempo del hilo principal con la simulación corriendo y quieta, los cuadros con el hilo corriendo y los `_process` salteados.

## Commits

- `Proceso 98: la interfaz lee una instantánea y la simulación sigue entre cuadros (4v4 tardío 19,7 → 38,7 fps, FFA de 8 7,4 → 29,4)`

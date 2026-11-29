# 70 · Rendimiento y red

## Pedido

Sensación de juego, parte 1: rendimiento y robustez.

1. **Rendimiento con mucha gente:** niveles de detalle (LOD) para la gente de Meshy y los edificios locales (diezmado en Blender, 2–3 niveles, y rangos de visibilidad o LOD de malla de Godot); animación por distancia (lejos o fuera de la pantalla, el esqueleto se actualiza menos o se congela); ver si MultiMesh sirve para lo fijo (árboles, rocas, granjas, muros); medir FPS con 200 y 500 unidades y un 4 contra 4 tardío, antes y después. La meta: la fluidez del AoE4 en una placa de video media.
2. **Menú de gráficos:** presets y opciones sueltas (sombras, escala de resolución, distancia del detalle, calidad de la animación, efectos, sincronización vertical y tope de cuadros), guardados en `user://opciones.cfg`, con los valores en `data/`. Sin romper `tests/test_opciones.gd`.
3. **Prueba de resistencia:** 2 horas de IA contra IA con ventana (8 jugadores), midiendo la memoria en el tiempo (pérdidas de nodos, materiales, texturas), los FPS, y guardar y cargar en el minuto 60. Arreglar las pérdidas.
4. **Red en condiciones reales:** el lockstep por ENet y el relevo con demora, vaivén y pérdida de paquetes en 127.0.0.1 (`tc netem` si anda sin sudo; si no, una capa de simulación solo para pruebas); 150 y 300 ms, 2 y 5 % de pérdida, una caída y vuelta en medio de la partida; que no se desincronice, que el retardo de entrada se adapte y cómo se siente.
5. **Versión de Windows:** exportarla con `tools/publicar.sh` (sin `--subir`) y correrla con Wine: que arranque, juegue 2 minutos y se conecte al relevo.

## Resumen

| | Antes | Después |
|---|---|---|
| 200 aldeanos de Meshy en pantalla | 44,4 fps · 9,3 M triángulos · 2.640 llamadas | **51,2 fps** · 4,7 M · 1.616 |
| 200 soldados de Meshy (mitad pelea) | 48,6 fps | **57,9 fps** · 3,9 M triángulos |
| 500 personas (250 + 250) | 20,9 fps | **28,6 fps** |
| 4 contra 4 tardío (minuto 40, 786 unidades, preset bajo) | 6,2 fps · vista 45 ms por cuadro | **7,3 fps** · vista 28 ms |
| Memoria de texturas al empezar un 4 contra 4 | 1.614 MB | **1.027 MB** |
| 2 horas de IA contra IA con 8 jugadores | — | sin pérdidas de memoria; guardar y cargar con hash igual |
| Red, 300 ms de ping | se frena 112 s de 120, en 1.196 tirones | **0,1 s** en 11 |
| Red, 300 ms y 5 % de pérdida | tirones de hasta 4,4 s, retardo hasta 1 s | **peor 97 ms**, retardo fijo de 300 ms |
| Desincronizaciones (18 partidas de red, 2 versiones) | 0 | 0 |
| Windows con Wine | — | arranca, juega 2 min y juega por el relevo contra Linux con los mismos hashes |

Medido en la máquina del autor (RTX 2060 SUPER, 12 hilos), sin sincronización vertical ni tope. **Lo que no se alcanzó:** el 4 contra 4 tardío sigue a 7 fps, y no por la placa de video: la simulación se lleva unos 60 ms por cuadro y la vista y la interfaz otros 50 (ver «4 contra 4 tardío»). La meta del AoE4 en el juego tardío pide sacar la simulación del hilo principal; queda como consulta (C-122).

## 1. Rendimiento

### Cómo se mide

- **Escena fija de gente:** `tools/aldeanos_animados.gd --modo=fps` (de `proceso/57` y `62`), ahora con el desglose del cuadro: simulación, render en CPU, llamadas de dibujo y triángulos. Tres casos: 200 aldeanos, 200 soldados (la mitad marchando, la otra peleando) y 250 + 250.
- **4 contra 4 tardío:** `tools/partida_tardia.gd` arma sin ventana un 4 contra 4 de IA difícil hasta el minuto 40 (786 unidades, 5.565 entidades; 14 minutos) y lo guarda; `tools/fps_partida.gd` lo carga, pone la cámara donde hay más gente y mide cinco tramos de 4 s, con el desglose de la vista (unidades, animación, edificios). Los argumentos pasan al juego: `--graficos=bajo`, `--lod_personas=0`.
- Las primeras medidas se tomaron con el autor jugando AoE4 y un torneo de otro agente al lado (la placa al 95 %): no sirven como número absoluto. Las de las tablas son de después, con la placa libre, y las comparaciones se corrieron intercaladas. Las salidas están en [pruebas/](pruebas/).

### Dónde se iba el tiempo

Con 200 aldeanos el cuadro era de 22 ms y la placa trabajaba 7,6: el resto era CPU. Y la placa dibujaba **9,3 millones de triángulos**: 200 figuras de 15.000 triángulos, cada una cuatro veces más en las cuatro cascadas de la sombra del sol. Sin sombras bajaban a 2 millones. El LOD automático de Godot (`generate_lods` ya estaba prendido en los 243 GLB) no alcanza a la gente: la piel se calcula con todos los vértices y la malla lejos sigue siendo la entera.

### Qué se hizo

**LOD de la gente de Meshy** (`tools/lod_personas.py`, `AldeanoAnimado.poner_lod`). Cada uno de los 35 modelos (12 aldeanos y 23 soldados; los jinetes usan los mismos) tiene dos mallas más, diezmadas en Blender con el colapso de aristas después de soldar las costuras de UV: **_lod1 de 5.000 triángulos y _lod2 de 1.800**, con el mismo esqueleto, los mismos pesos y las mismas UV, sin textura (usan la del modelo entero y su máscara del equipo). 18 MB en total. La figura cambia de malla y de piel según su distancia a la cámara (en la escala del zoom: desde 17 y desde 31, con 1,5 de margen para no titilar), y con el detalle más bajo no proyecta sombra. Una línea en `data/graficos.json → lod_personas` lo apaga.

**Edificios y naturaleza:** ya tenían el LOD de malla de Godot (generado al importar). Se deja así y el menú mueve su umbral (`mesh_lod_threshold`). No se hicieron mallas de Blender para los 149 edificios: son quietos, y el LOD automático de Godot hace lo mismo que el diezmado sin duplicar archivos.

**Texturas comprimidas en la placa:** las 210 texturas de los modelos 3D se importaban «sin pérdida» (RGBA sin comprimir: 22 MB cada una de 2048). Ahora van comprimidas para la placa (S3TC/BPTC, `compress/mode=2`); las máscaras del equipo quedan sin pérdida.

**Animación por distancia:** ya estaba (`proceso/27`): fuera de la pantalla no se anima; lejos, a la mitad de cuadros; con muchas en pantalla, por turnos (`max_por_cuadro`), y las que hacen lo mismo comparten esqueleto. Ahora la calidad de la animación del menú multiplica esos valores.

**CPU de la vista** (`WorldView`), lo que más pesaba en el juego tardío:

- Escribir la posición, la rotación o la escala de un nodo avisa a todos sus hijos. Se escribían en cada cuadro aunque no cambiaran: la escala del cuerpo de cada unidad, la escala de cada edificio (un recinto tiene decenas de piezas), la escala y el material de cada roca y el material de cada bandera. Ahora solo si cambian.
- **Gente escondida en el monte:** para saber si se ve a un mapuche escondido, la vista llamaba a `SimMods.detected_by`, que recorre todas las entidades activas por cada escondido. En el 4 contra 4 tardío eran **30 ms por cuadro**. La vista reparte una vez por tick lo propio en cubos de 8 casillas y mira solo los cercanos (mismo resultado). La simulación usa la misma función para elegir blancos (`sim.gd`, línea 3715): no se tocó, pero es candidata (C-122).
- **Minimapa:** redibujaba en cada cuadro las 5.000 entidades (unos 35 ms con la interfaz entera). Ahora lo que se mueve en cada cuadro (lo que ve la cámara, los avisos, las bengalas y lo señalado) va en una capa aparte, y las entidades se redibujan cada 0,1 s (`data/interfaz.json → minimapa.redibujo_s`).

**MultiMesh:** árboles, arbustos, rocas y pasto ya van en MultiMesh por trozos (`WorldView`, `_trees`, `_bushes`). Los muros, empalizadas y campos (`piezas.gd`) son mallas únicas que siguen el suelo casilla por casilla, así que no se pueden instanciar; y el render en CPU no pasa de 2,6 ms con 1.600 llamadas de dibujo. No hace falta.

### Resultados

Escena fija (Tawantinsuyu, llano, preset alto; [antes](pruebas/fps_antes_a200.txt), [después](pruebas/fps_despues_a200.txt)):

| | FPS antes | FPS después | Cuadro después | Triángulos | Llamadas |
|---|---|---|---|---|---|
| 200 aldeanos | 44,4 | **51,2** (+15 %) | 19,8 ms | 9,3 M → 4,7 M | 2.640 → 1.616 |
| 200 soldados | 48,6 | **57,9** (+19 %) | 16,8 ms | → 3,9 M | → 1.642 |
| 250 + 250 | 20,9 | **28,6** (+37 %) | 34,8 ms | → 4,7 M | → 2.094 |

4 contra 4 tardío, minuto 40, 786 unidades, la cámara sobre la mayor pelea ([pruebas/tardia_*.txt](pruebas/)):

| | FPS | Cuadro | Vista | Simulación | Triángulos |
|---|---|---|---|---|---|
| Código de antes, preset bajo, sin LOD | 6,2 | 157 ms | 45,4 ms | 62 ms | 2,5 M |
| Alto, sin LOD de la gente | 7,2 | 138 ms | 28,6 ms | 60 ms | 5,1 M |
| Alto | 7,4 | 136 ms | 28,3 ms | 59 ms | 3,7 M |
| Medio | 7,3 | 137 ms | 28,5 ms | 59 ms | 2,2 M |
| Bajo | 7,4 | 135 ms | 28,1 ms | 59 ms | 2,0 M |

En el juego tardío el preset no cambia nada: la placa sobra y el cuadro es todo CPU. La simulación da unos 2 ticks por cuadro a 30 ms cada uno; la vista otros 28 ms (18 de las unidades, 11 de los edificios); y lo que queda es la interfaz. Antes de arreglar el minimapa, apagar toda la interfaz bajaba el cuadro de 200 a 139 ms (medido con la placa ocupada); el minimapa era la mitad de eso. Para llegar a 60 fps hacen falta tres cosas grandes, fuera de esta etapa: la simulación en otro hilo (es pura, sin nodos: se puede, con doble búfer de lo que lee la vista), la vista sin recorrer todas las entidades en cada cuadro (solo las que se mueven o están en pantalla) y la interfaz sin recorridos completos por cuadro (`mundo_capa`, paneles). Consulta C-122.

## 2. Menú de gráficos

En Opciones, el botón **Gráficos** cambia el diálogo al panel nuevo (`src/game/ui/graficos.gd`), como el de Teclas:

![Opciones · Gráficos](img/opciones_graficos.jpg)

- **Preset:** Bajo, Medio, Alto (el de fábrica, igual a lo de antes más el LOD) y Ultra. Si se cambia una opción a mano, pasa a «Personalizado».
- **Sombras** (sin sombras, bajas, medias, altas, ultra): tamaño del mapa de sombras, cascadas, distancia, suavizado, y si la gente proyecta sombra (lejos, solo en ultra).
- **Distancia del detalle** (corta, normal, larga): multiplica las distancias del LOD de la gente y el umbral del LOD de Godot.
- **Calidad de la animación** (baja, media, alta): multiplica cuántas figuras con esqueleto propio se actualizan por cuadro y las distancias de los esqueletos compartidos.
- **Efectos** (bajos, medios, altos): oclusión ambiental, brillo, MSAA y FXAA.
- **Escala de la resolución 3D** (50 a 100 %, con FSR 1 por debajo de 100), **sincronización vertical** y **tope de cuadros** (sin tope, 30 a 240).
- Abajo, los cuadros por segundo de ahora y la placa.

Todo se aplica al momento y se guarda en `user://opciones.cfg`, sección `[graficos]`. Los niveles están en `data/graficos.json`. `--graficos=bajo|medio|alto|ultra` lo elige desde la línea de comandos sin guardarlo, y `--abrir=graficos` abre el panel (para capturas). `tests/test_opciones.gd` suma cinco comprobaciones: el preset de fábrica, cada preset reconocido, ida y vuelta por el archivo, «personalizado» y un nivel que no existe.

## 3. Prueba de resistencia

`tools/soak.gd`: una partida de IA contra IA con ventana, 8 jugadores de IA difícil (4 contra 4, llano), 2 horas reales. Cada minuto anota la memoria del proceso (RSS), la estática de Godot, objetos, nodos, recursos, nodos huérfanos, memoria de video y de texturas, FPS y el peor cuadro ([soak.csv](pruebas/soak.csv)). A los 60 minutos guarda la partida, la carga como «Cargar» del menú y compara el hash. Si una partida termina, empieza otra con otra semilla. La cámara salta cada 20 s a la gente de algún jugador. `tools/soak_grafico.py` hace la curva.

Corrió las 2 horas (8 jugadores de IA difícil, 4 contra 4, llano, semilla 7070), sola en la máquina salvo un torneo de otro agente ([soak.txt](pruebas/soak.txt)):

![Memoria, objetos y FPS en 2 horas](img/soak.jpg)

- **Partidas:** la 1 terminó en el minuto 52 de juego (gana el segundo equipo; la 3, también), la 3 en el 49 y la 5 iba por el minuto 9 al cortar. (La «2» y la «4» son un tropiezo de la herramienta: ver abajo.)
- **Guardar y cargar a los 60 minutos:** hash igual (la partida 3, tick 2.933; la foto se volcó en 0,9 s). La partida tardía de 4 contra 4 (minuto 40) también carga con hash igual en cada medida de `fps_partida`.
- **Sin pérdidas de memoria:** al terminar cada partida, los nodos vuelven de 25.000 a 5.200–6.300, los objetos de 55.000 a 22.000–25.000, la memoria estática de 718 a 495 MB y los huérfanos quedan en 36 (los moldes de esqueleto y similares, desde el minuto 15 de la primera). El proceso queda en 1.676 MB después de la primera partida y en 1.733 después de la segunda: +57 MB, de los modelos nuevos que entran a las cachés (recursos +69, texturas +41 MB) y no vuelven a crecer con lo ya visto. No hubo nada que arreglar.
- **Texturas:** con las texturas 3D comprimidas, al empezar un 4 contra 4 la memoria de texturas es de 1.027 MB (antes 1.614) y llega a 2.280 MB con todo cargado (video total 2,5 GB). Para placas de 4 GB convendría bajar a 1024 las texturas de los edificios lejanos.
- **FPS:** 80–90 al empezar; 30 a los 10 minutos; **7–8 desde el minuto 25** con 2.000 entidades activas, y 5 al final de una partida de 50 minutos (la CPU, como en el 4 contra 4 tardío). El juego se atrasa respecto del reloj en esa parte (52 minutos de juego en 55 reales).
- **Errores:** 4, todos de la herramienta (al terminar una partida pedía reiniciar dos veces porque el reinicio tarda un cuadro); arreglado en `tools/soak.gd` después de la corrida.

## 4. Red en condiciones reales

### Cómo

`tc netem` anda sin sudo **adentro de un espacio de red propio**: `unshare -rn` da un espacio de usuario y de red donde uno es dueño de su `lo` y le puede poner demora, vaivén y pérdida. `tools/red_netem.sh <demora> <vaivén> <pérdida> -- comando` lo arma y corre el comando adentro; todo lo que pasa por 127.0.0.1 ahí (ENet, el relevo) sufre la red de verdad, con los reenvíos de ENet y todo. No hizo falta la capa de simulación en el transporte.

`tests/red_condiciones.gd` juega a velocidad real (10 ticks por segundo, como `main.gd`), no a toda velocidad como `tests/red.gd`: dos instancias sin ventana, IA de los dos lados, 2 minutos (1.200 ticks). Mide cuánto se frena el juego esperando el turno del otro (cuadros sin poder dar ningún tick), en cuántos tramos y el peor, cómo cambia el retardo de entrada, y compara los hashes. `tools/red_condiciones.sh` corre los nueve casos; la demora es por cada paso por `lo` (ping = el doble), y por el relevo hay dos pasos por sentido.

### Lo que se encontró

1. **Con 300 ms de ping el juego daba los ticks a los tirones** (se frenaba en 1.196 de 1.200 ticks): el que va adelante arranca una ida antes que el otro, guardaba hasta 8 ticks de atraso cuando le faltaba el turno y quedaba para siempre pegado al turno del otro. Ahora guarda a lo sumo un tick (`data/red.json → atraso_al_frenar_ticks`, `SesionRed.acumulado_al_frenar`, en `main.gd` y en la prueba): se corre atrás lo que esperó y los dos quedan a destiempo sin chocar.
2. **Con pérdida, ENet tarda en reenviar** (y espacia los reenvíos): tirones de hasta 4–7 s con 5 %. Además el ping se medía con mensajes confiables, así que un ping perdido medía el reenvío y el retardo de entrada subía a 1 s. Ahora cada turno sale confiable como siempre y, además, una **ráfaga sin reenvío** con los últimos 4 turnos propios (`rafaga_turnos`; los repetidos se ignoran: `Lockstep._guardar` ya los descartaba); y el ping y el pong van sin reenvío (`ping_sin_reenvio`). El relevo va por TCP: ahí no hay envío sin reenvío y sigue confiable. `RedValidar` revisa la ráfaga (solo turnos válidos del otro, como mucho `max_rafaga`).

### Resultados (antes y después, intercalados; [antes](pruebas/red_antes/red_resumen.txt), [después](pruebas/red_despues/red_resumen.txt))

| Caso | Antes: frenado (tramos, peor) · retardo | Después: frenado (tramos, peor) · retardo |
|---|---|---|
| 127.0.0.1 sin demora | 0 · 200 ms | 0 · 200 ms |
| 150 ms | 0 · 200 ms | 0 · 200 ms |
| 300 ms | 111,6 s (1.196, 216 ms) · 300 ms | **0,1 s** (11, 21 ms) · 300 ms |
| 150 ms, 2 % de pérdida | 47,5 s (854, 676 ms) · 200–300 ms | **0,0 s** (4, 14 ms) · 200 ms |
| 300 ms, 5 % | 32,2 s (165, **4,4 s**) · hasta 1 s | **0,2 s** (6, 97 ms) · 300 ms |
| 150 ms, 2 %, caída y vuelta | 77,6 s (759, 3,4 s) · hasta 900 ms | 3,0 s (1 tramo: la caída) · 200 ms |
| 300 ms, 5 %, caída y vuelta | 44,3 s (176, 5,2 s) · hasta 1 s | 3,8 s (9, la caída 3,6 s) · 300 ms |
| Relevo, 150 ms, 2 % | 3,2 s (42, 166 ms) | 1,7 s (27, 173 ms) |
| Relevo, 300 ms, 5 %, caída | 62,5 s (744, 3,3 s) | 9,7 s (65, 2,7 s) |

- **Sin desincronización** en ninguno de los 18 (hashes iguales al tick 1.200), ni con caída y vuelta por la foto.
- **El retardo se adapta:** 200 ms con 150 de ping, 300 ms con 300; con la medida sin reenvío ya no salta a 1 s por un paquete perdido.
- **Cómo se siente:** hasta 300 ms y 5 % directo, la partida corre pareja; las órdenes tardan lo que dice el retardo (0,2–0,3 s), como en el AoE4 con ese ping. La caída se siente como una pausa de 3–4 s (1,5 s fuera, reconexión y foto). Por el relevo con 300 ms y 5 % todavía hay tirones de hasta 2,7 s: TCP espera el paquete perdido y frena todo lo de atrás. Para el relevo convendría UDP (C-123).
- `tests/red.gd` (nueve casos) y `tests/red_relevo.gd`: OK ([red_gd.txt](pruebas/red_gd.txt), [red_relevo_gd.txt](pruebas/red_relevo_gd.txt)).

## 5. Versión de Windows

`tools/publicar.sh` (sin `--subir`) exportó Linux y Windows (2026.11.29-5c90d69; zip de 426 y 435 MB), y pasaron sus pruebas: versión, 30 s sin ventana, determinismo y relevo ([publicar.txt](pruebas/publicar.txt)). Con **Wine 11.20**:

- `raices.exe --headless -- --imprimir-version` da la misma versión.
- `raices.exe --headless -- --preset=1v1 --salir-a=2 --speed=2`: juega los 2 minutos (guaraníes y Palmares, valle de 128) sin errores ([windows_wine_2min.txt](pruebas/windows_wine_2min.txt)).
- **Relevo:** `server/relevo.py` en Linux, anfitrión con la versión de Linux y el invitado con la de Windows en Wine, por la sala del menú (`--menu --abrir=red --red-relevo=… --red-relevo-crear=1` y `--red-relevo-unirse=CÓDIGO`): entran a la sala, juegan 2 minutos y **los hashes coinciden hasta el tick 1.200** entre Linux y Windows ([anfitrión](pruebas/windows_relevo_anfitrion_linux.txt), [invitado](pruebas/windows_relevo_invitado_wine.txt), [relevo](pruebas/windows_relevo_servidor.txt)).
- Falta: con ventana en Wine no se probó (el autor estaba usando la placa); en una Windows de verdad, abrir `raices.exe` y entrar a una sala del relevo.

## Pruebas

- `test_determinism`: OK, hash **3617052205**, el mismo (la simulación no cambió) ([determinismo.txt](pruebas/determinismo.txt)).
- `bench`: 200 unidades, promedio 13,0 ms por tick, peor 95 ms ([bench.txt](pruebas/bench.txt)). `civ_smoke`: sin errores ([civ_smoke.txt](pruebas/civ_smoke.txt)).
- `test_opciones`: OK, con las cinco nuevas. `red.gd` y `red_relevo.gd`: OK.
- Autotest con ventana, `--civ=tawantinsuyu --terreno=llano`: **AUTOTEST: OK** a la primera, 258 comprobaciones ([autotest_tawantinsuyu.txt](pruebas/autotest_tawantinsuyu.txt)). Captura del inicio revisada (el minimapa con la capa de la cámara se ve igual).

## Tropiezos

- La máquina estaba compartida: un torneo de otro agente con 4 hilos, ComfyUI, otra medida de FPS al mismo tiempo y, un rato, el autor jugando AoE4 (la placa al 95 %). Una medida con 1 aldeano dio 7 fps por eso. Las comparaciones se hicieron intercaladas y las tablas son de cuando la placa estaba libre.
- `systemd-run --user` no anda adentro de `unshare -rn` (no ve el bus del usuario): va afuera, envolviendo a `red_netem.sh`. Y en `bash -c` el primer argumento es `$0`: el primer `shift 3` se comía el comando.
- La primera medida de «frenado» de la red contaba cuadros con atraso aunque se diera algún tick, y daba 82 s de 120 en la caída. Se cambió a «cuadros sin ningún tick» y se repitieron las dos tandas.
- Una partida de espectador guardada volvía **con niebla** (`_build_scene(repe)` recibía falso): las medidas del 4 contra 4 tardío son con niebla, como juega una persona. Arreglado al final (`_build_scene(repe or aivai)`).
- Las medidas con `--graficos=bajo` **guardaron el preset en el `opciones.cfg` del autor** (el juego guarda las opciones al salir). Se borró la sección `[graficos]` que quedó y ahora `--graficos` y las herramientas de medición no escriben el archivo.
- Blender: la ruta relativa del GLB fallaba con «Please select a file» después de `read_factory_settings`; con ruta absoluta anda. `export_texcoord` no existe en el exportador de Blender 5.2.
- `tools/soak.gd` pedía reiniciar dos veces al terminar una partida (el reinicio de `main.gd` espera un cuadro y la partida vieja seguía terminada): cuatro errores en la corrida y dos partidas fantasma en la cuenta. Ahora espera a la partida nueva.
- El minimapa de antes dibujaba todo en un solo `_draw`; para redibujar las entidades menos seguido hubo que pasar lo que se mueve en cada cuadro a una capa hija.

## Cómo repetirlo

```sh
# LOD de un modelo nuevo (de a uno, con 7 GB libres)
blender --background --python tools/lod_personas.py -- /ruta/absoluta/x.glb /ruta/absoluta/x 5000 1800
# Escena fija y 4 contra 4 tardío
godot --path . -s tools/aldeanos_animados.gd -- --modo=fps --aldeanos=200 --civ=tawantinsuyu --terreno=llano --nofog --mute
godot --headless --path . -s tools/partida_tardia.gd -- --minutos=40
godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/tardia_4v4.json --mute [--graficos=bajo] [--lod_personas=0]
# Resistencia (2 h, sola y con 10 GB libres)
godot --path . -s tools/soak.gd -- --aivai --jugadores=ia:mapuches:1:dificil,ia:etiopia:2:dificil,… --terreno=llano --mute --minutos=120 --guardar_min=60 --csv=…/soak.csv
python3 tools/soak_grafico.py …/soak.csv …/soak.jpg
# Red con netem, sin sudo (los nueve casos; --antes=1 con los valores de antes)
tools/red_condiciones.sh proceso/70-rendimiento-y-red/pruebas/red_despues 1200
tools/red_netem.sh 150 20 5 -- godot --headless --path . -s tests/red_condiciones.gd -- --ticks=1200 --caida=400
```

## Commits

- `9242864` Etapa 70 (en curso): LOD de personas, menú de gráficos, texturas comprimidas, red con ráfaga y netem, prueba de resistencia
- `5c90d69` Etapa 70: red en condiciones reales, antes y después
- `Etapa 70: resistencia de 2 horas, Windows con Wine, documentación`

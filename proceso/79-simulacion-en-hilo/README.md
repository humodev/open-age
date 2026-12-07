# 79 · La simulación en su propio hilo (C-122 a)

## Pedido

Del equipo técnico, con la respuesta del autor a C-122 (opción a): llevar la simulación a un hilo propio con un doble búfer de lo que lee la vista, y que la vista y la interfaz solo recorran lo que se mueve o está en pantalla. Que el hash no cambie (3519689149), que sigan andando la red (lockstep), los guardados, las repeticiones, el autotest, `--shot`, `--cine`/`--explorar` y las herramientas sin ventana, con un interruptor para volver a un solo hilo. Después, los recorridos de la vista y la interfaz por cuadro (solo lo visible o lo que se mueve, los edificios quietos por eventos, el minimapa en tandas) y lo barato de la simulación (como `detected_by` al elegir blancos), con resultados idénticos. Medir el 4 contra 4 tardío, 200 y 500 unidades, hasta qué minuto alcanza ×4 y el uso de núcleos.

## Resumen

| | Antes | Después |
|---|---|---|
| 4 contra 4 tardío (minuto 40, 785 unidades, `tools/fps_partida.gd`) | **7,7 fps** · cuadro 130 ms · vista 26 ms · simulación 60 ms por cuadro | **13,3 fps** · cuadro 75 ms · vista 8 ms (a la par del hilo) · simulación 40 ms por cuadro |
| La interfaz (`_process`) en ese cuadro | 11,3 ms (minimapa 4,1, control 2,0, ondas 1,1) | 6,1 ms (minimapa 0,5, control 0,8, ondas 0,4) |
| 200 aldeanos de Meshy (`tools/aldeanos_animados.gd --modo=fps`) | 44,3 fps (cuadro 22,6 ms) | **49,2 fps** (20,3 ms) |
| 500 personas (250 aldeanos + 250 soldados) | 20,0 fps (50 ms) | **24,0 fps** (41,7 ms) |
| ×4 en la simulación sola (`perfil_sim --plano`, 4v4, semilla 42) | hasta el minuto 13 (34,6 ms por tick) | minuto 12 (36,6 ms, máquina más cargada); mismo hash |
| ×4 en el juego, 4 contra 4 en el minuto 15 | — | ×2,0 con hilo, ×1,6–1,7 en un hilo |
| Núcleos (4 contra 4 tardío) | 1 (el hilo principal al 95 %) | 2,1 en total, el principal al 50 % |
| Hash de `test_determinism` | 3519689149 | **3519689149** |

Medido en la máquina del autor (12 hilos, RTX 2060 SUPER), con otros agentes usando la máquina: las corridas de una misma tabla se hicieron seguidas, pero hay ruido de ±10 % (ver «Tropiezos»). Las salidas están en [pruebas/](pruebas/).

**Lo que no se alcanzó:** el hilo, solo, gana poco. La interfaz lee la simulación viva desde unos treinta lugares (procesos, `_draw`, temporizadores, llamadas diferidas y la entrada), así que el hilo tiene que terminar dentro del cuadro: corre a la par del dibujo de la vista, que después de esta etapa es chico (8 ms), y el cuadro sigue esperando a la simulación (35 ms por cuadro en el minuto 40). Casi toda la mejora del 4 contra 4 tardío vino de la vista y la interfaz. Para que la simulación siga de un cuadro al otro (y el juego tardío llegue a 25–30 fps con la simulación en 50 ms por tick) falta que la interfaz también lea una foto; queda como paso siguiente (ver «Qué falta»).

## Diseño

### El cuadro con el hilo

```
entrada, interfaz, control, main._process      lee la simulación quieta; main cuenta los ticks que tocan
Lanzador (process_priority 1000, el último):
    view.preparar()                            lo del cuadro que lee la simulación (bandera, aros, niebla)
    SimHilo.lanzar(n)                          n pasos en un hilo del WorkerThreadPool
    view.dibujar(alfa)                         mientras tanto: interpolar, girar y animar con la foto
    SimHilo.esperar()                          termina el hilo; se abre el buzón de comandos
    view.on_tick(eventos de cada tick)         publicar la foto nueva; hud, audio y cine con sus eventos
llamadas diferidas, temporizadores, _draw, dibujo del motor y la entrada del cuadro siguiente: simulación quieta
```

- `src/game/sim_hilo.gd` (**SimHilo**) lanza los pasos del cuadro con `WorkerThreadPool.add_task` y los espera. En el hilo hace lo mismo que el bucle de un solo hilo: el lockstep antes y después de cada paso, la telemetría del tick lento, y guarda los eventos de cada tick y, con dos o más ticks, las posiciones antes del último (para interpolar igual que en un solo hilo).
- `main.gd` cuenta los ticks como antes (`_planear_hilo`) y el **Lanzador**, un nodo con `process_priority = 1000`, hace el resto. Todo nodo nuevo de la interfaz queda antes del lanzador: por defecto, nada lee la simulación mientras corre el hilo.
- **Doble búfer** (`src/game/vista_foto.gd`, `WorldView._publicar`): en cada tick publicado, cada unidad guarda su posición previa y actual y una sombra (`SimEntity` aparte) con lo que leen las figuras: orden, blanco, anclada, enfriamiento, carga, comercio, velocidad de su grupo. `VistaFoto` tiene `by_id` (sombras de los blancos), `groups` y `tick_ms` con los mismos nombres de `Sim`, así `AldeanoAnimado.actualizar` y `CuadrupedoAnimado.actualizar` no cambiaron (solo el tipo de su parámetro `sim`). `dibujar` no lee `sim` en ningún lado. Se dibuja con la foto del cuadro anterior: un cuadro de demora.
- **Comandos** (`src/sim/sim_buzon.gd`): mientras corre el hilo, `Sim.push_command` desde el hilo principal deja el comando en el buzón (con cerrojo, en orden de llegada); al terminar se entrega con el tick que tendría en un solo hilo (el de después de los pasos del cuadro). Lo que ordena la IA o el lockstep desde adentro del paso va directo. `SimRed.push_command` mira el buzón primero. El buzón no es estado: no entra en el hash, y `SimEstado` (fotos, guardados, reconexión) no lo guarda.
- **Red:** el lockstep corre en el hilo (cierra e inyecta turnos antes de cada paso, compara hashes después); lo que hay que mandar queda en `lock.salida` y sale al terminar (`SesionRed.diferir_envio`, `enviar_salida`). La foto del anfitrión se vuelca en el hilo principal antes de lanzar. El aviso de desincronización va diferido al hilo principal (`CONNECT_DEFERRED`).
- **Interruptor:** `--sim-hilo=0|1` o `data/rendimiento.json → simulacion_en_hilo`. En un solo hilo el bucle es el de siempre y la vista hace `preparar` y `dibujar` seguidos. Se conserva al cargar una partida (estaba en la lista de argumentos que se pisan).

### Por qué el hilo termina dentro del cuadro

Se probó en papel dejar el hilo corriendo de un cuadro al siguiente. Los lugares que leen la simulación fuera de los `_process` de la interfaz (los `_draw` que se hacen en la llamada diferida del final del cuadro, los `SceneTreeTimer` del autotest y de la interfaz, los `call_deferred`, los tweens y la entrada del cuadro siguiente) corren todos después del último nodo y antes del siguiente cuadro. En GDScript, leer un `Dictionary` o un `Array` mientras otro hilo lo agranda tira el juego; con la espera dentro del cuadro, todo eso ve la simulación quieta y no hay que tocar la interfaz. El costo: el hilo solo se superpone con `dibujar`.

### Solo lo que se mueve o se ve

- **Unidades** (`WorldView.dibujar`): una lista de las unidades vivas que se rehace en cada tick, no un recorrido de todas las visuales con `sim.by_id`. Fuera de la pantalla (los planos de la cámara con un margen de `data/rendimiento.json → vista.margen_pantalla`, 2,5 casillas) se ubican una vez por tick, sin girar ni animar; al volver, siguen desde ahí sin contar el salto como paso. La niebla, la edad, el sigilo y el blanco al que miran se calculan en el tick, no en cada cuadro; lejos de la pantalla (margen + 6) solo la posición y la niebla.
- **Edificios:** se redibujan en el tick solo si cambió su firma (vida, obra, edad del dueño, dueño del sitio, niebla, estandarte). El asentarse al terminar (la escala) va cuadro a cuadro solo mientras dura. Los anillos: solo lo elegido y lo que está bajo el mouse. **Recursos con malla:** firma de cantidad y niebla; la caza pasta cuadro a cuadro.
- **Minimapa:** el marco y el suelo, y la niebla, en dos capas de atrás que no se redibujan. El suelo se arma una vez (y otra si cambia el agua); cada 2 s se le pintan los recursos en bytes en lugar de 65.000 `set_pixel`. La niebla es la textura de la vista con un sombreador (`minimapa_niebla.gdshader`), en lugar de rearmar una imagen píxel por píxel cada medio segundo. Las entidades van en tandas: un `draw_multiline_colors` para todas las unidades y uno por alto de edificio, con la niebla mirada una vez por entidad.
- **Control:** `pick` (el que está bajo el mouse, dos veces por cuadro) recorre las unidades que la vista dibuja en pantalla, no las 2.000 activas con su niebla. **Barras de vida:** las de fuera de la pantalla se descartan antes de mirar la niebla. **Ondas del agua:** solo las unidades.
- **Simulación:** `SimMods.detected_by` (al elegir blancos, por cada escondido en el monte) recorre `owned(viewer)` en lugar de `actives`: es `actives` filtrado por dueño, en el mismo orden, y el dueño no cambia nunca. Mismo resultado.

## Medidas

### 4 contra 4 tardío ([antes](pruebas/antes_tardia.txt), [después](pruebas/despues_tardia_por_script.txt))

`tools/fps_partida.gd -- --cargar=user://pruebas/tardia_4v4.json` (la partida de `proceso/70`, minuto 40), cámara sobre la mayor pelea. La herramienta suma ahora `--por_script` (el `_process` de cada nodo, medido aparte), lo que espera el hilo principal, lo que cuesta publicar, los núcleos usados (de `/proc`) y la velocidad lograda.

| Ronda | Antes | Después |
|---|---|---|
| fps | 7,5 · 7,6 · 8,3 · 7,9 · 7,7 | 14,3 · 12,6 · 13,3 |
| cuadro | 120–133 ms | 70–79 ms |
| vista | 25,6–28,2 ms (unidades 12,4–13,1, edificios 7,0–10,0) | 7,3–8,2 ms en el hilo principal mientras corre la simulación (unidades 4,7–5,2, edificios 0,02) |
| publicar el tick | — | 6–7 ms por cuadro (unidades 3,1–3,6, edificios 2,4–2,6) |
| espera al hilo | — | 32–37 ms por cuadro |

![4 contra 4 tardío, después](img/tardia_4v4.jpg)

Con la máquina más cargada (otro juego y el menú del autor abiertos), corridas intercaladas con y sin hilo ([ab_*](pruebas/)): con hilo 8,4 · 7,8 · 8,1 y 8,0 · 6,4 · 6,7 fps; en un solo hilo 8,3 · 6,9 · 6,7 y 7,2 · 6,1 · 7,3. El hilo suma alrededor de 5–10 %, dentro del ruido de esa hora.

### 200 y 500 unidades

| | Antes | Después |
|---|---|---|
| 200 aldeanos | 44,3 fps · 22,6 ms | 49,2 fps · 20,3 ms |
| 250 aldeanos + 250 soldados | 20,0 fps · 50 ms | 24,0 fps · 41,7 ms |

Ahí la simulación pesa poco (1,5–8 ms por cuadro): la mejora es de la vista y la interfaz.

### ×4

- **Simulación sola** (`tools/perfil_sim.gd --partida=4v4 --minutos=40 --plano`): ver [antes](pruebas/antes_plano.txt) y [después](pruebas/despues_plano.txt). Mismo hash final a los 40 minutos (**3106520773**: `detected_by` por dueño da lo mismo). Antes: promedio 34,6 ms por tick, ×4 hasta el minuto 13. Después: 36,6 ms, ×4 hasta el minuto 12, corrido con la máquina más cargada (carga 4,5 contra 2,5): la diferencia es de la máquina, no del código; el recorrido que se ahorra solo pesa con escondidos en el monte cerca de una pelea. El hilo no cambia esto: mide la simulación sola.
- **En el juego**, la partida del minuto 15 (`tools/partida_tardia.gd --minutos=15`, 527 unidades) a ×4: logra ×1,6–2,1 con hilo y ×1,4–1,7 en un solo hilo; a ×1, 18–21 fps. En el minuto 40 a ×4 logra ×1,1–1,4. La simulación pide unos 40 ms por tick en el minuto 15 de esta semilla: ×4 necesita 25.

### Núcleos

En el 4 contra 4 tardío, en un solo hilo el proceso usa 1,0 núcleo (el principal al 85–95 %); con hilo, 2,1 núcleos, con el principal al 45–55 % (el resto: la simulación en un hilo del grupo y los hilos del motor, que reparten su trabajo en el mismo `WorkerThreadPool`). La placa de video sigue sobrada (10–35 ms de GPU, según la cámara).

## Pruebas

- `test_determinism`: OK, hash **3519689149** ([test_determinism.txt](pruebas/test_determinism.txt)). `bench`: 200 unidades, 10,9 ms por tick ([bench.txt](pruebas/bench.txt)).
- `civ_smoke`, `campaign_smoke`, `tutorial_letra` (letra e indefenso), `arte_guerra`, `movimiento_qol`, `salud_ia`, `cierre`: OK.
- `red.gd` (nueve casos), `red_relevo.gd` y `red_condiciones.gd`: OK, sin desincronizaciones.
- `guardado.gd`: todo OK salvo «foto campaña etiopía 1 · foto igual false», que **falla igual en main sin estos cambios** (la foto vuelta a tomar no da los mismos bytes en la misión; el hash sí es igual). Queda anotado en `docs/09-estado.md`.
- Autotest con ventana, `--civ=tawantinsuyu --terreno=llano`, con hilo: la primera vez 263 de 264 («el escolta va con la patrulla (a 4661)»: espera 600 cuadros, no ticks, y el escolta todavía alcanzaba al líder); la segunda, **AUTOTEST: OK** ([1](pruebas/autotest_1.txt), [2](pruebas/autotest_2.txt)).
- Captura de una partida normal a ×4 (niebla en el minimapa con el sombreador, cámara, marco):

![Captura con niebla](img/captura_tawantinsuyu.jpg)

## Tropiezos

- La máquina estaba compartida con otros agentes (pruebas de red, otro juego con ventana, el menú del autor): las medidas absolutas se movieron hasta un 40 % de una hora a la otra (el mismo 4 contra 4 dio 13 fps a medianoche y 7–8 a la una). Las comparaciones se hicieron seguidas o intercaladas.
- `Camera3D.get_frustum()` devuelve un `Array` sin tipo: asignarlo a `Array[Plane]` daba un error y dejaba la lista vacía, así que en la primera medida «después» no se descartaba nada fuera de la pantalla. Con `assign` sí.
- Los arreglos empaquetados se copian al sacarlos de otro arreglo: las tandas del minimapa se llenaban en copias y `draw_multiline_colors` recibía arreglos vacíos.
- `SimEstado` guarda todas las variables de `Sim`: el buzón (con su `Mutex`) habría roto las fotos y los guardados. Se salta por nombre.
- `--sim-hilo=0` no llegaba a una partida cargada: `_cargar` reemplaza los argumentos por los del guardado. Ahora se conserva.
- `fps_partida --por_script` llamaba al lanzador desde la herramienta, antes que la interfaz: se excluye (no tiene ruta de guión).
- El directorio de trabajo temporal es compartido con otros agentes de la misma sesión: unas salidas de pruebas se mezclaron con las de otro y se repitieron en un directorio propio.

## Qué falta

1. **Que la interfaz lea una foto** y el hilo siga de un cuadro al siguiente: el hud, los paneles, el control y el minimapa leen la simulación en unos treinta lugares. Con eso el 4 contra 4 tardío quedaría en el costo del hilo principal (unos 35–40 ms por cuadro hoy) y no en la suma con la simulación.
2. La simulación misma: 50–65 ms por tick en el minuto 40 (`proceso/45`). Ningún hilo hace llegar ×4 ahí.
3. `publicar` cuesta 6–7 ms por tick con 785 unidades y 1.000 edificios: se puede repartir (los edificios quietos cada pocos ticks, por eventos de golpe y obra).

## Cómo repetirlo

```sh
godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/tardia_4v4.json --mute [--por_script] [--sim-hilo=0] [--speed=4]
godot --headless --path . -s tools/partida_tardia.gd -- --minutos=15 --salida=user://pruebas/p79_4v4_min15.json
godot --path . -s tools/aldeanos_animados.gd -- --modo=fps --aldeanos=200 --civ=tawantinsuyu --terreno=llano --nofog --mute
godot --path . -s tools/aldeanos_animados.gd -- --modo=fps --aldeanos=250 --soldados=250 --civ=tawantinsuyu --terreno=llano --nofog --mute
godot --headless --path . -s tools/perfil_sim.gd -- --partida=4v4 --minutos=40 --plano
```

## Commits

- `Proceso 79: la simulación en su propio hilo, la vista y la interfaz solo con lo que se ve (C-122 a)`

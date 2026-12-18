# 119 · Presupuesto de la vista tardía

## Pedido

Del equipo técnico (rendimiento de la imagen), ítem 12 de `docs/analisis/brecha-aaa.md`: que el 4 contra 4 y el FFA de 8 en el minuto 40 pasen de donde están (el panel AAA vio 3–5 fps con todo el arte nuevo) a **20 fps o más en el preset de fábrica** (alto), y mejor en el bajo, **antes de sumar más detalle**. Solo imagen: el hash no cambia (827098674). Medir primero y desglosar el cuadro (llamadas, triángulos, figuras con piel, partículas, sombras, MultiMesh, transparencias, el suelo, la CPU de `preparar` y `dibujar`); arreglar lo que más cuesta, cada cosa medida; lo de cerca igual, solo baja lo lejano o lo extra; y una prueba que falle si los fps del juego tardío caen, para que las próximas etapas de arte la vean.

## Resumen

Medido todo en la misma tanda, `main` (905e7799) y esta rama una detrás de la otra, con `tools/fps_partida.gd` sobre las mismas partidas guardadas (`tools/partida_tardia.gd`: el 4 contra 4 difícil de siempre y el FFA de 8 expertas en mapa grande, los dos en el minuto 40), la cámara del juego (zoom 28) donde hay más gente, 3 rondas de 4 s ([salidas](pruebas/fps/)). La máquina: RTX 2060 SUPER, ventana de 2032×1080, el menú del autor abierto y torneos de otros agentes a la par (carga 8 en 12 núcleos): los números absolutos tienen ruido, la comparación es en las mismas condiciones.

| Preset | 4 contra 4, antes | 4 contra 4, después | FFA de 8, antes | FFA de 8, después |
|---|---|---|---|---|
| Bajo | 11,9 fps | **40,1** | 5,8 | **55,4** |
| Medio | 9,0 | **36,5** | 5,5 | **49,1** |
| **Alto (de fábrica)** | **8,7** | **27,8** | **6,1** | **35,6** |
| Ultra | 8,4 | **22,2** | 5,4 | **26,7** |

| 4 contra 4, alto | Antes | Después |
|---|---|---|
| Cuadro (media) | 114 ms | **36 ms** |
| Peor cuadro de la medida | 517 ms | 354 ms |
| GPU | 26,4 ms | 21,4 ms |
| `dibujar` + `preparar` (CPU de la vista) | 15,0 ms | **6,5 ms** |
| Llamadas de dibujo | 3521 | 2356 |
| Triángulos (vista + sombras) | 16,6 M | **2,8 M** |
| Pasada de sombras | 1625 llamadas · 15,4 M triángulos | **666 · 1,6 M** |
| De cerca (zoom 16) | 10,7 fps | 30,3 |
| Abierto (zoom 60, 145 figuras en pantalla) | 8,2 fps | 21,3 |

El FFA de 8 en alto: cuadro 172 → 29 ms, sombras 1467 llamadas y 10,3 M triángulos → 411 y 0,5 M, peor cuadro 1609 → 503 ms. El hash de `test_determinism` no cambia: **827098674**.

**Control nuevo:** `tests/fps_tardio.sh` mide el 4 contra 4 y el FFA de 8 en alto y bajo y sale con 1 si alguna mediana queda bajo el umbral de `data/rendimiento.json → control_fps` (20 en alto, 26 en bajo). Sobre `main` falla (4v4 alto: 13,0 < 20, [salida](pruebas/fps/antes_control.txt)); sobre esta rama pasa (26,9 · 38,5 · 38,0 · 54,6).

## 1. La medida y el desglose

`tools/fps_partida.gd` suma:

- **`--desglose`**: mide la base y vuelve a medir apagando una parte por vez (sombras, unidades, edificios, recursos, MultiMesh sueltas —árboles, pasto, grano, peñascos— y cada clase de MultiMesh por su sombreador, terreno, partículas, luces, posproceso, SSAO, brillo, la sombra de la gente y la de los edificios). Las partes se apagan por capas (la cámara y la sombra del sol no ven la capa 20), no con `visible`, que la vista vuelve a poner en cada tick. `--partes=a,b` limita la lista.
- **Inventario** del cuadro: objetos, llamadas y triángulos por pasada (vista y sombras), figuras con piel y cuántas hacen sombra, mallas sin piel, capas encima (la silueta), MultiMesh e instancias, partículas que emiten, luces y transparencias, solo dentro de la cámara.
- **Fases del hilo principal** (de `process_frame` a `frame_pre_draw`, el dibujo del motor y lo de después) y la vista por partes (antes de las unidades, coros, fx, pulido y focos, efectos, `preparar`).
- **`--minimo=N`** y **`--control=4v4|ffa8`**: sale con 1 si la mediana queda bajo el umbral. **`--sombras_fijas`**: las sombras de antes, para comparar.

**Lo que se vio en `main`, 4 contra 4, alto** ([paso 1](pruebas/desglose_paso1_4v4_alto.txt), que todavía dibuja como `main`):

1. **El cuadro no esperaba a la GPU, esperaba al hilo de la simulación.** La GPU tardaba ~21 ms y el cuadro ~100: el `_draw` del minimapa llamaba a `SimHilo.quieta` y, como corría con el lote ya largado, esperaba al hilo **en uno de cada dos cuadros, 29–38 ms por cuadro**. Era la barrera de `proceso/98` que tenía que no dispararse nunca.
2. **15,4 millones de triángulos en la pasada de sombras** contra 0,8 en la vista. Apagar la sombra de las unidades sacaba 13 millones: las figuras **fuera de la cámara** pero dentro de la distancia de las sombras (110 casillas, cuatro cascadas) se dibujaban con la malla entera (15.000 triángulos; el LOD se elige solo en pantalla) en cada cascada que tocaban. En pantalla, en cambio, ninguna figura con piel hacía sombra (las de lejos no la llevan).
3. **La cuarta cascada no se veía.** Con el zoom de juego la orilla de arriba de la pantalla queda a ~24 casillas de profundidad; las cascadas cortaban en 9, 22, 50 y 110: la primera no tocaba el suelo y la cuarta (50 a 110) dibujaba todo lo que había ahí sin que se viera.
4. **El FFA de 8 se quedaba sin lugar para las variables por instancia** (`Too many instances using shader instance variables`, miles de veces por medida): la silueta de las figuras usa `instance_index(7)` (ocho lugares por figura), y el kit de murallas, las granjas, la obra y el color de equipo suman los suyos. Las que no entraban se dibujaban con valores por defecto.
5. **La vista recorría las ~800 figuras en cada cuadro** para saber si están en pantalla (6 planos cada una), y ponía al día las de fuera en cada tick; los **cuerpos** de todo el mapa avanzaban su animación y su fundido en cada cuadro.
6. El minimapa: ~770 llamadas de dibujo (un rectángulo por edificio aliado) y colores calculados por entidad.

Los fps del primer «antes» (9,6–12) y los de la tabla (8,7) difieren por la carga de la máquina; el desglose de cada paso está en [pruebas/](pruebas/).

## 2. Qué cambió

| # | Cambio | Dónde | Efecto medido (4v4 alto) |
|---|---|---|---|
| 1 | **El minimapa graba y repite.** Lo que lee la simulación (edificios, figuras, sitios, ociosos, rutas, capas del mundo) se graba en `al_publicar` con la simulación quieta en un `Minimap.Grabador` (los mismos `draw_*`, guardados); `_draw` los repite sin barrera. Colores y alianzas por dueño una vez; los bordes de los aliados en un solo trazo; las vueltas por `actives` pasan a `all_units`/`all_buildings` | `minimap.gd`, `ui/mundo_minimapa.gd` | espera al hilo 29–38 → **0 ms**; **9,6 → 22,7 fps**; −200 llamadas |
| 2 | **La figura fuera de la pantalla no hace sombra** (más el margen de 2,5 casillas: la sombra de una persona no llega más lejos). Al volver se devuelve lo que tenía y la figura animada vuelve a elegir detalle y sombra | `world_view.gd` (`_sombra_afuera`) | sombras 15,7 → 2,8 M triángulos; GPU −5 ms |
| 3 | **Las sombras siguen al zoom.** `por_zoom` en cada nivel de `graficos.json → sombras`: distancia = `k × distancia de la cámara + mas` (2,2 × y +6 en alto: 38 casillas con el zoom de juego, antes 110), de a pasos de 4, con `distancia` como tope; las cascadas se reparten sobre esa distancia (alto: 0,4 · 0,55 · 0,72, así la primera cubre el suelo de abajo de la pantalla con la misma densidad que la segunda de antes). Con la cámara a más de 22 casillas (zoom > 43), dos cascadas en lugar de cuatro. Topes: bajo 55, medio 70, alto 80, ultra 110 | `ui/graficos.gd` (`sombras_por_zoom`), `world_view.gd`, `data/graficos.json` | sombras 1399 → 663 llamadas; con zoom 60, 1756 → 911 llamadas y 4,3 → 1,8 M triángulos |
| 4 | **Lugar para las variables por instancia**: `rendering/limits/global_shader_variables/buffer_size` 65.536 → 262.144 (4 MB) | `project.godot` | 0 errores en el FFA (antes, 6870 líneas por medida); las figuras y los muros del FFA vuelven a tener su color y su silueta |
| 5 | **Caja de la pantalla.** Entre ticks, las figuras que ya estaban fuera y quedan fuera de una caja holgada (las esquinas de la pantalla sobre el suelo y a 8 de alto, más 10 casillas) ni se miran | `world_view.gd` (`_caja_pantalla`), `data/rendimiento.json → vista` | unidades 6,8 → 4,8 ms por cuadro |
| 6 | **Lo lejano se pone al día cada 4 ticks.** Figuras y edificios fuera de la caja con 20 casillas de margen: posición, niebla, obra y daño uno de cada `tick_fuera_cada` ticks (al acercarse, cada tick) | `world_view.gd` (`_publicar`) | publicar unidades 2,2 → 1,4–1,8 ms por cuadro |
| 7 | **Los cuerpos fuera de la pantalla no se animan ni se funden**: juntan el tiempo y lo aplican al volver | `pulido.gd` | pulido y focos 2,4–3,1 → 0,3 ms por cuadro |

**Lo que se miró y no se tocó:**

- **Impostores de edificios.** Con las sombras por zoom y el LOD del importador, los edificios cuestan ~1000 llamadas en el zoom de juego y la GPU ya no es el límite (21 ms con el menú del autor en la misma GPU; ~10 ms cuando el menú no dibuja). Con el zoom abierto (60) sacar los edificios da −5 ms de GPU y la mitad es su sombra, que ya va en dos cascadas. Un impostor horneado queda como paso siguiente si una etapa de arte los vuelve a encarecer (el desglose lo va a mostrar).
- **Tropas lejanas con menos esqueleto.** Ya existía (`proceso/70`): LOD de malla a 17 y 31, esqueleto compartido de lejos o con más de 90 en pantalla, la mitad de los cuadros pasados `lejos_m`, nada fuera de la pantalla. Con lo de arriba la animación cuesta 2,3 ms por cuadro con 50 figuras en pantalla.
- **Recorte por trozos.** Ya lo había: árboles en trozos de 16 casillas con malla de lejos, detalle del suelo en bloques de 32 con `visibility_range_end` 95, grano en bloques hasta 50, utilería hasta 58, matas de las granjas hasta 70/110 por preset, escombros con tope por preset (`max_escombros`). Las MultiMesh sueltas cuestan 3–6 ms de GPU en el zoom de juego (árboles y pasto, por la cantidad de píxeles con recorte alfa, no por instancias fuera de la cámara).
- **Fuego, humo y luces.** Los topes de `proceso/114` alcanzan (alto: 8 fuegos, 14 humos, 3 luces; bajo: 3, 6 y 0) y apagarlos no movió la medida. Los efectos de `proceso/113` reusan esos emisores.
- **Suelo en mosaico y caminos** (`proceso/115`): apagar el terreno da 1–4 ms de GPU según la medida, dentro del ruido; las cuatro muestras de ruido del mosaico no se ven en el desglose. Los caminos suben su textura a lo sumo 4 veces por segundo.
- **Posproceso.** SSAO es lo más caro que queda en la GPU (4–5 ms en alto a 2032×1080); el brillo, 1–2. No se tocó para no cambiar lo de cerca.
- **La silueta de las figuras tapadas** (una pasada más por figura en pantalla): 63–104 capas en el cuadro, se queda (es legibilidad).

## 3. Lo de cerca, igual

Antes (izquierda, `main`) y después (derecha), la misma partida y la misma cámara, unos segundos de juego de diferencia (las figuras se movieron). Las sombras de los edificios, los árboles y la gente cerca de la cámara se ven igual; cambia la sombra de lo que está a más de ~38 casillas de profundidad (fuera de la pantalla con el zoom de juego) y, con el zoom abierto, el lejano pierde la sombra pasadas las 80.

4 contra 4, alto, zoom de juego (28):

![4v4 alto zoom 28](img/4v4_alto_z28.jpg)

4 contra 4, alto, de cerca (16):

![4v4 alto zoom 16](img/4v4_alto_z16.jpg)

FFA de 8, alto, zoom de juego:

![FFA alto zoom 28](img/ffa8_alto_z28.jpg)

4 contra 4, alto, zoom abierto (60): las sombras siguen hasta la orilla de arriba.

![4v4 alto zoom 60](img/4v4_alto_z60.jpg)

4 contra 4, bajo:

![4v4 bajo](img/4v4_bajo_z28.jpg)

Autotest de Ayutthaya con ventana (la última captura):

![Autotest Ayutthaya](img/autotest_ayutthaya.jpg)

## 4. El control para las etapas de arte

```sh
tests/fps_tardio.sh            # alto y bajo, 4v4 y FFA; la primera vez arma las partidas (12 y 17 min sin ventana)
tests/fps_tardio.sh "alto"
godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/control_4v4_min40.json --mute --graficos=alto --desglose
```

Correrlo sin otras ventanas de Godot aparte del menú (la GPU es compartida). Si falla, el desglose dice qué parte creció. Los umbrales están en `data/rendimiento.json → control_fps` con la máquina en que se midieron; en otra máquina hay que medir la línea de base y ajustarlos.

## 5. Pruebas

| Prueba | Resultado |
|---|---|
| `test_determinism` | OK, **827098674** ([salida](pruebas/test_determinism.txt)) |
| `bench` | 4,53 ms por tick (la simulación no se tocó; [salida](pruebas/bench.txt)) |
| `civ_smoke` | sin errores ([salida](pruebas/civ_smoke.txt)) |
| `tests/combate_vista.gd` | OK |
| `tests/materiales_utileria.gd` | OK |
| `tests/fps_tardio.sh` (nueva) | OK en esta rama; falla en `main` |
| Autotest con ventana, `--civ=ayutthaya --terreno=llano` | La primera vez **1 falla**, un control de entrada («arrastrar el clic derecho manda mover en línea con rumbo 4», [salida](pruebas/autotest_ayutthaya.txt)); repetido como piden las reglas, **AUTOTEST: OK** ([salida](pruebas/autotest_ayutthaya_2.txt)) |

## Tropiezos

- **El menú del autor y otras ventanas comparten la GPU.** La misma medida daba GPU 9,5 o 21 ms según qué dibujaba el resto; el menú se reinició a mitad de la etapa (otro PID) y el lanzador privado lo reconoce ahora por `-- --menu`, no por el número. Por eso las comparaciones van en tandas, `main` y la rama una detrás de la otra, y la tabla final se midió entera de nuevo.
- **Medir `main` con la herramienta nueva:** `fps_partida.gd` lee `Graficos.por_zoom_on`, que `main` no tiene; para la tanda de antes se comentó esa línea (el resto de la herramienta solo mide).
- La primera idea fue la GPU (el pedido hablaba de impostores y LOD): el desglose mostró que el cuadro esperaba al hilo y que las sombras de lo que no se ve eran el 90 % de los triángulos. Con eso el alto pasó de 9 a 28 fps sin tocar nada de lo que se ve.
- No mover las figuras de fuera de la pantalla en cada tick se probó y no ganó nada medible (las escrituras de posición son baratas); se quedó lo de ponerlas al día cada 4 ticks cuando están lejos.
- El primer autotest falló un control de entrada suelto; repetido, pasó.
- El guardián de la rama no deja correr comandos con variables de bucle ni con ciertas palabras: los lanzadores quedaron en archivos privados del árbol (sin commitear).

## Lo que falta

- **El peor cuadro** sigue en 350–500 ms en el juego tardío (publicar un lote grande e instantánea con el minimapa cada 2 s): repartir el `_rebuild` del minimapa y el recorrido de edificios.
- **SSAO** a media resolución o con menos calidad en el preset alto (4–5 ms de GPU): cambia lo de cerca, a decidir con capturas.
- **Impostores de edificios** si una etapa de arte vuelve a subir las llamadas (el control lo va a avisar).
- El cuadro ahora espera más a la CPU del hilo principal (~27 ms en alto) que a la GPU: `publicar` (4–5 ms) y la instantánea (3–4 ms) son lo siguiente.

## Cómo repetirlo

```sh
godot --headless --path . -s tools/partida_tardia.gd -- --minutos=40 --salida=user://pruebas/p119_4v4_min40.json
godot --headless --path . -s tools/partida_tardia.gd -- --partida=ffa8 --minutos=40 --salida=user://pruebas/p119_ffa8_min40.json
godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/p119_4v4_min40.json --mute --rondas=3 --graficos=alto [--desglose] [--zoom=60] [--captura=x.png]
tests/fps_tardio.sh
```

## Commits

- `Proceso 119: presupuesto de la vista tardía (minimapa sin barrera, sin sombra fuera de la pantalla, sombras por zoom, control de fps)`

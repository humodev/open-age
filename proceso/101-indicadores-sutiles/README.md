# 101 · Indicadores sutiles en el mundo

> **Pedido (2026-12-10):** «Me gustaría que la UI de líneas de marcación y de indicación mejoren. Tenemos un diseño muy duro y poco confluyente con el ambiente; queda demasiado resaltante y no se mezcla suficiente con el ambiente. Debería ser claro, pero menos invasivo, para mantener ese realismo.»

Lo hizo el equipo de interfaz, con el equipo de arte y los expertos en AoE revisando. Solo imagen: la simulación no se tocó (hash **827098674**, igual).

## Qué cambió, en una línea

Todo lo que se marca en el mundo dejó de ser una línea plana de 2D dibujada **encima de todo** y pasó a ser **tinta en el suelo**: pinceladas finas, de borde quebrado y carga de pintura que varía, pegadas al relieve, tapadas por las figuras y los edificios, con colores llevados al tono de la escena. Lo importante (el enemigo, el blanco, lo que no se puede) se mezcla menos. Las líneas de las órdenes se ven enteras un momento y bajan a un reposo tenue. Para quien quiera más, **Opciones → Interfaz → «Indicadores marcados»**.

![Órdenes: antes y después](detalle_ordenes.jpg)

*Ataque en movimiento (naranja, con la cruz del destino), punto de reunión del cuartel (dorado) y el enemigo bajo el mouse. Antes: líneas de 2 px con borde negro encima de todo; después: pinceladas punteadas en el suelo que corren hacia el destino y nacen transparentes junto a la tropa.*

## Referencia: AoE4

En las capturas del AoE4 (`aoe screens/construccion_y_hud.jpg` y las demás, que no se suben) las marcas son finas, suaves y proyectadas sobre el suelo; el plano de obra es un holograma dorado claro; las líneas de movimiento son flechas tenues que duran poco. La cuadrícula aparece solo cerca del cursor.

## Principios

1. **En el suelo, no flotando.** Un `MeshInstance3D` por capa (`src/game/ui/tinta_suelo.gd`) arma en cada cuadro una sola malla con todas las pinceladas, muestreando el relieve cada media casilla (`indicadores.tinta.paso`). Se dibuja con prueba de profundidad: las figuras y los edificios la tapan. Un sesgo corto hacia la cámara (`sesgo`, 0,2 casillas) evita que la ladera la entierre.
2. **Finas, de borde suave y con poco alfa, de pincel.** `shaders/tinta_suelo.gdshader`: núcleo de tinta con el borde quebrado por ruido (`rugosidad`), la carga de pintura que varía a lo largo (`pincel`), y un **halo oscuro muy tenue** alrededor (`halo_alfa` 0,26) que la hace leer sobre la tierra clara del altiplano sin gritar en la selva. Ancho mínimo en pantalla (`px_min`) para que no desaparezca al alejar la cámara. Los aros (`ring.gdshader`) llevan el mismo pincel, el mismo halo y el mismo sesgo.
3. **Colores de la escena.** Cada color se lleva un 35 % hacia un crema de tierra (`neutro`, `mezcla`); lo importante solo un 12 % (`mezcla_alerta`). Sin primarios saturados salvo el blanco enemigo y lo que no se puede. El color del equipo solo donde dice algo (la ruta del comercio, el sitio sagrado tomado, la vida ajena).
4. **Lo que avisa, dura poco.** La marca del clic es chica, fina, se cierra y se apaga en 0,6 s. Las líneas de las órdenes se ven enteras 1,5 s después de ordenar (o de elegir) y en 1 s bajan al 45 %; con Mayús, enteras (se está armando la cola).
5. **Cuadrícula solo cerca del cursor**, más chica (radio 5) y tenue.
6. **Opción «Indicadores marcados»**: alfa ×1,6, ancho ×1,8, halo ×1,8 y la mitad de mezcla con el suelo. Lo sutil es lo de fábrica.
7. **Ningún número en el código**: todo en `data/interfaz.json → indicadores` (y `construccion`, `mundo.anillo`).

## Cada indicador, antes y después

| Indicador | Antes | Después | Datos |
|---|---|---|---|
| Aro de lo elegido | blanco al 72 %, 0,035 casillas | crema al 52 %, 0,024, de pincel con halo y sesgo | `mundo.anillo` |
| Aro bajo el mouse | 38 % | 24 % | `mundo.anillo.alfa_mouse` |
| Blanco de lo elegido | rojo puro que late fuerte, 0,07 | ladrillo al 72 % ± 22 %, 0,04, late poco | `indicadores.foco` |
| Destello del blanco al ordenar | aro de 0,16 | 0,06 al 70 % | `indicadores.destello` |
| Marca del clic | aro de 1,2 casillas y 0,1 de grueso, 0,55 s | 0,9 casillas, 0,045, se cierra y se apaga en 0,6 s; toma el alto del relieve (antes podía quedar bajo la loma) | `indicadores.clic` |
| Mover, atacar, ataque en movimiento, obra, guarnición, recolectar | líneas 2D de 2 px con borde negro, encima de todo; con más de 12 elegidas, líneas llenas | pinceladas punteadas en el suelo que corren al destino, nacen transparentes junto a la tropa, se apagan a un reposo; colores de la escena | `indicadores.ordenes` |
| Destino | disco con borde negro; cruz 2D en el ataque en movimiento | aro chico de pincel; cruz de pincel; con muchas elegidas, la marca a la mitad | `destino_r`, `cruz`, `muchas_destino_k` |
| Órdenes en cola (puntos de paso, patrulla) | discos numerados de 6,5 px | aro chico en el suelo y el número en letra chica con contorno suave | `cola_r`, `numero_px`, `numero_alfa` |
| Punto de reunión | línea acento que corre, disco | pincelada dorada que corre, aro | `reunion`, `reunion_alfa` |
| Rumbo al arrastrar el clic derecho | flecha 2D de 4 px verde | pincelada en el suelo con punta, del color de mover | `indicadores.rumbo` |
| Bengala | arcos 2D de 5 px | aros que se abren en el suelo; el mástil y la frase quedan | `indicadores.bengala` |
| Ruta del comercio | punteada 2D del color del jugador con flechas | pincelada punteada en el suelo que corre hacia el mercado propio, flechas de pincel | `indicadores.ordenes` |
| Alcances, auras, campana, separación | contorno 2D con sombra y relleno plano | borde fino de pincel y una **banda que se apaga hacia adentro**, como una aguada | `indicadores.alcance` |
| Sitio sagrado | zona con contorno 2D y anillo de avance de 4–6 px | zona en el suelo y avance de pincel | `indicadores.sitio` |
| Plano del edificio (fantasma) | relleno 0,22, filo 0,95, rayas 0,3 | holograma dorado claro: relleno 0,11, filo 0,55, rayas 0,16, trama 0,1 | `construccion` |
| Cuadrícula al colocar | radio 7, alfa 0,5, líneas 2D de 1 px encima de todo | radio 5, alfa 0,32, pinceladas de 0,025 casillas en el suelo | `construccion.cuadricula_*` |
| Huella (casillas libres, ladera, bloqueadas) y contorno de lápiz | polígonos 2D y doble trazo de 2,5 px | casillas en el suelo (10 %, 28 %, 32 %) y contorno de pincel con las líneas de construcción | `indicadores.huella` |
| Obras en cola (Mayús) | rayado y contorno 2D que late | plano en el suelo: relleno tenue, rayado diagonal que corre, contorno que late | `indicadores.planeada` |
| Barra de avance de la obra | 54 × 6 px con marco | 40 × 3 px, sin marco | `construccion.avance_*` |
| Arrastre del muro | fantasmas del plano | los mismos, con el holograma claro; los huecos del muro, casillas rojas en el suelo | `construccion`, `huella.hueco_alfa` |
| Huella de lo que cayó (reconstruir) | polígono 2D celeste | relleno y contorno en el suelo | `huella.fantasma` |
| Marca del asedio de área | aro 0,07 y relleno 0,16 → 0,34 | aro 0,04 de pincel al 70 % y relleno 0,05 → 0,14; al alto del relieve | `indicadores.asedio_area` |
| Aviso de baja (observador y jugador) | aro de 0,08 al 90 % | 0,04 al 50 % | `indicadores.baja` |
| Barras de vida | fondo negro 45–70 %, edificio 64 × 5 px, obra 3 px | fondo 38–55 %, edificio 46 × 4, obra 2, colores un 18 % hacia la escena | `indicadores.barras` |

El adarve (proceso/97) no tiene marca propia: la gente sobre el muro lleva su aro, que con el sesgo se ve sobre el tramo. La obra del ariete y del mantelete se coloca con el mismo plano y la misma huella.

## Capturas (tres biomas)

`tools/indicadores_fotos.gd` arma seis escenas en lugares abiertos y saca las tomas (`--sufijo=antes|despues`, `--marcados`). «Antes» es el mismo código de `main` sin esta etapa, con la misma semilla. Izquierda antes, derecha después.

### Llano (pasto)

![Llano, 30 tropas que caminan](llano_seleccion.jpg)
![Llano, ataque en movimiento y reunión](llano_ataque.jpg)
![Llano, modo de construir con obras en cola](llano_construccion.jpg)
![Llano, arrastre del muro](llano_muralla.jpg)
![Llano, batalla de 25 contra 25](llano_batalla.jpg)
![Llano, asedio de área](llano_asedio.jpg)

### Altiplano (tierra clara y seca)

![Altiplano, selección](altiplano_seleccion.jpg)
![Altiplano, ataque y reunión](altiplano_ataque.jpg)
![Altiplano, construcción](altiplano_construccion.jpg)
![Altiplano, muralla](altiplano_muralla.jpg)
![Altiplano, batalla](altiplano_batalla.jpg)
![Altiplano, asedio](altiplano_asedio.jpg)

### Selva (verde oscuro)

![Selva, selección](selva_seleccion.jpg)
![Selva, ataque y reunión](selva_ataque.jpg)
![Selva, construcción](selva_construccion.jpg)
![Selva, muralla](selva_muralla.jpg)
![Selva, batalla](selva_batalla.jpg)
![Selva, asedio](selva_asedio.jpg)

### De cerca

![Selección y destinos](detalle_seleccion.jpg)
![Construcción](detalle_construccion.jpg)
![Batalla en la selva](detalle_batalla.jpg)
![Asedio](detalle_asedio.jpg)
![Muralla](detalle_muralla.jpg)

### Sutiles (de fábrica) y marcados (la opción)

![Marcados, selección](marcados_seleccion.jpg)
![Marcados, ataque y reunión](marcados_ataque.jpg)
![Marcados, construcción](marcados_construccion.jpg)
![Marcados, batalla](marcados_batalla.jpg)

## Revisiones

**Equipo de arte.** «Ahora la marca es de la misma familia que el gouache: borde que se quiebra, pintura que se carga y se descarga, nada de negro de contorno. El halo oscuro está bien en la dosis: en el altiplano claro sostiene la línea, en la selva no se nota. El plano dorado dejó de ser un bloque y se ve el edificio a través. Pedimos (y quedó): que el crema de las líneas de mover no sea blanco puro y que el rojo del enemigo sea ladrillo, no el rojo de la interfaz.»

**Expertos en AoE.** «Leer una batalla sigue siendo fácil: el aro del blanco se distingue del aro propio (ΔE 50 en todas las visiones) y late poco; las barras más finas ya no tapan a las figuras. Lo que más pedíamos: que las líneas de orden no queden siempre al 100 % y que no pasen por encima de los techos; ahora bajan a un reposo y las tapan los edificios. Con 30 elegidas, los destinos chicos evitan la nube de discos. La cruz del ataque en movimiento se lee; con la opción marcada, como en AoE4 con "indicadores grandes".» Observación que queda: la línea de reunión sobre tierra muy clara es tenue en el modo sutil (se ve con la opción marcada); si el autor la quiere más fuerte, es `ordenes.reunion_alfa`.

**Equipo de interfaz.** Lo sutil es lo de fábrica; la opción vive junto a las de barras. La tinta no se dibuja con la capa oculta (modo foto, menú). El modo de muchas elegidas muestrea el relieve cada 1,5 casillas en vez de 0,5.

## Paso a paso

1. Capturas de antes con una herramienta nueva (`tools/indicadores_fotos.gd`) en llano, altiplano y selva, sobre el código sin tocar.
2. `Indicadores` (`src/game/ui/indicadores.gd`): lee `data/interfaz.json → indicadores`, aplica «marcados», lleva los colores al tono de la escena y carga el pincel en los materiales.
3. `TintaSuelo` (`src/game/ui/tinta_suelo.gd`) y `shaders/tinta_suelo.gdshader`: líneas, aros, cruces, flechas, rellenos con rayado y bandas que se apagan, sobre el relieve.
4. `mundo_capa.gd`: alcances, sitios, colocación, cuadrícula, huella, obras planeadas, huellas fantasma, huecos, rutas y órdenes pasan a la tinta; las líneas de las órdenes llevan su «frescura» por unidad. `ordenes_capa.gd`: rumbo y bengalas.
5. `ring.gdshader` con pincel, halo y sesgo; `world_view.gd` y `efectos_combate.gd`: aro elegido (grosor y alfa por cuadro, para la opción), clic, destello, asedio de área, blanco y baja con los datos nuevos. Los valores de aspecto que estaban en `vista_combate.json` y `respuesta.json` se mudaron a `interfaz.json → indicadores` (los tiempos quedaron donde estaban).
6. `plano.gdshader` y `construccion.gd`: el holograma claro, con el alfa de rayas y trama en los datos y la opción marcada.
7. `overlay.gd`: barras más finas y con menos fondo.
8. `opciones.gd`: «Indicadores marcados» (guardada en `interfaz/indicadores_marcados`).
9. Pruebas: `test_opciones` (la opción) y `test_paleta` (los colores de los indicadores entre sí y sobre seis suelos, sutiles y marcados, en las cuatro visiones).
10. Ajuste mirando las capturas: las líneas quedaban demasiado tenues (alfa 0,6 → 0,85, nacen al 30 %, ancho mínimo 1,8 px, halo un poco más ancho); el ataque en movimiento y el blanco, más fuertes sobre tierra clara (lo pidió `test_paleta` en protanopía).

## Tropiezos

- **Las capturas de antes.** La herramienta tiene que andar con y sin esta etapa: la opción se prende con `GDScript.set` para no romper el código viejo.
- **El clic derecho de las capturas** con formación juntaba primero la tropa (líneas cortas a sus lugares): la escena da la orden suelta, como un clic con la marca.
- **El arrastre del muro** no arrancaba: el punto de partida caía bajo los avisos de arriba. Las escenas se arman ahora en coordenadas de pantalla (`_g`), lejos de los paneles, y cada una en su propio lugar abierto (sin los restos de la anterior).
- **Líneas finas casi invisibles**: con 2 px de ancho el suavizado del borde (`fwidth`) se comía la mitad del alfa; el suavizado quedó entre 0,05 y 0,3.
- **`autotest` en pampa**: falla «guardar en el tick 18 … y cargar llega al mismo hash», **también sin esta etapa** (misma falla con el código de `main`: [sin cambios](pruebas/autotest_pampa_sin_cambios.txt)). La otra falla de la primera corrida («se agota la veta») no se repitió. Queda para el equipo técnico.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash 827098674 (igual) ([salida](pruebas/test_determinism.txt)) |
| `tests/test_opciones.gd` | **OK**, con la opción nueva ([salida](pruebas/test_opciones.txt)) |
| `tests/test_paleta.gd` | **OK**, con 22 reglas nuevas de indicadores ([salida](pruebas/test_paleta.txt)) |
| `tests/iconos.gd` | OK (969 grillas, 148 íconos) |
| `tests/grilla.gd` | OK |
| `tests/casillas.gd` | OK (700 grillas) |
| `tests/combate_vista.gd` | OK ([salida](pruebas/combate_vista.txt)) |
| `tests/control_cruza.gd` | OK (1167 iguales, 0 distintos) |
| `--autotest --civ=guaranies --terreno=pampa` (con ventana) | 262 de 263, igual que sin la etapa; la falla es anterior a esta etapa ([con la etapa](pruebas/autotest_pampa.txt), [sin la etapa](pruebas/autotest_pampa_sin_cambios.txt)) |

## Archivos

- Nuevos: `src/game/ui/indicadores.gd`, `src/game/ui/tinta_suelo.gd`, `src/game/shaders/tinta_suelo.gdshader`, `tools/indicadores_fotos.gd`.
- Cambiados: `src/game/ui/mundo_capa.gd`, `src/game/ui/ordenes_capa.gd`, `src/game/overlay.gd`, `src/game/world_view.gd` (solo aros y marcas), `src/game/efectos_combate.gd` (blanco y baja), `src/game/meshes.gd` (material del aro), `src/game/shaders/ring.gdshader`, `src/game/shaders/plano.gdshader`, `src/game/ui/construccion.gd`, `src/game/ui/opciones.gd`, `data/interfaz.json`, `data/vista_combate.json`, `data/respuesta.json`, `tests/test_opciones.gd`, `tests/test_paleta.gd`.

## Commits

- Proceso 101: indicadores sutiles en el mundo (tinta en el suelo, aros de pincel, opción «Indicadores marcados»).

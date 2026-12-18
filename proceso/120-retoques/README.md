# 120 · Retoques de arte e interfaz

**Pedido:** el paquete de retoques de `PENDIENTES.md` (T1–T4, T6, T10, M3, M4), solo imagen e interfaz; el hash no cambia (**827098674**, igual que `main`). T5 quedó para la etapa 118 (siluetas).

**Estado:** hecho. Se cortó a la mitad por la mudanza del repo (2026-12-11) y se retomó el 2026-12-18 en otra copia: `main` fusionado (118 y 119) sin conflictos, reimportado, capturas de antes y después, dos arreglos (M4 no se veía; las tomas del sigilo y la escalinata no mostraban lo que tenían que mostrar) y todas las pruebas.

## Qué se hizo

| # | Hecho | Dónde |
|---|---|---|
| T1 | Sendas más angostas, oscuras y con eje marcado, que aparecen antes (por_paso 10 → 24, umbral 40 → 24, lleno 420 → 300, vecino 45 → 22 %, color 7a583c, borde y oscuro del eje nuevos); anillo de pasto gastado más chico (130 %, fuerza 40) | `data/ambiente.json → sendas, mosaico.desgaste`, `ground.gdshader` |
| T2 | Lindero bajo (6 → 3 cm) y redondeado; agua del arrozal visible de cerca (`canopia_pct` 25) con matas de arroz más paradas y separadas; malla de cerca de las matas (hojas con nervio, 3 tarjetas cruzadas, más hojas en tef y arroz) hasta 30 de distancia | `granjas.gd`, `granja_suelo.gdshader`, `base_linda.gd`, `data/arte_granjas.json` |
| T3 | Herramienta propia al cosechar por pueblo (`acciones.cosechar.por_civ`: chakitaqlla andina, hoz nueva para arroz, tef y trigo); entre hileras camina con pasos (sin la histéresis de la animación) | `aldeano_animado.gd`, `world_view.gd`, `data/arte_animaciones.json` |
| T4 | Ariete rehecho en Blender: cumbrera más alta, faldones que no tapan las ruedas, cueros claros y oscuros, faja del equipo a lo largo de cada faldón, tronco que asoma con cabeza de hierro, ruedas más grandes (6,6 k triángulos) | `tools/murallas/asedio.py` → `assets/generados/asedio/ariete.glb` |
| T6 | El recinto sin piezas en el patio (casa colonial de Castilla y Portugal) lleva andamio alrededor del cerco; antes no llevaba ninguno | `pulido.gd`, `data/arte_estado_edificio.json → obra.recintos.andamio_sin_piezas` |
| T10 | `tests/control_cruza.gd` usa los argumentos de su encabezado si no se le pasan | `tests/control_cruza.gd` |
| M3 | Velo de hojas que tiembla (brillo en el contorno y manchas de luz) sobre el oculto, para el dueño y sus aliados, nunca para el rival | `shaders/sigilo_velo.gdshader`, `world_view.gd`, `data/interfaz.json → mundo.sigilo` |
| M4 | Escalinatas del Qhapaq Ñan en las laderas (III y IV): gradas a altura constante en el empedrado con losa, solo con pendiente | `ground.gdshader`, `world_view.gd`, `data/arte_piezas.json → caminos.escalinata` |

## Antes y después

### T1 · Sendas al minuto 2

| Antes | Después |
|---|---|
| ![](capturas/antes_caminos_m2_cerca.jpg) | ![](capturas/despues_caminos_m2_cerca.jpg) |

Al minuto 2 el tránsito llegaba a 148 de 420 y casi no se pintaba; ahora las sendas se ven oscuras y separadas del pasto gastado.

### T2 · Granja (lindero, agua del arrozal, matas)

| Antes | Después |
|---|---|
| ![](capturas/granja_arrozal_antes_cerca.jpg) | ![](capturas/granja_arrozal_despues_cerca.jpg) |
| ![](capturas/granja_tef_antes_cerca.jpg) | ![](capturas/granja_tef_despues_cerca.jpg) |

El lindero deja de ser un murito de caras planas; en el arrozal se ve el agua entre matas paradas y separadas; el tef de cerca tiene más hojas y tarjetas cruzadas.

### T3 · Granjero inca con su herramienta

| Antes | Después |
|---|---|
| ![](capturas/granjero_inca_antes_cerca.jpg) | ![](capturas/granjero_inca_despues_cerca.jpg) |

Antes, la azada común; ahora la chakitaqlla (palo largo con estribo). En Ayutthaya y Etiopía, la hoz (en las tomas de arriba).

### T4 · Ariete

| Antes | Después |
|---|---|
| ![](capturas/ariete_antes_cerca.jpg) | ![](capturas/ariete_despues_cerca.jpg) |

De una caja marrón a un techo de cueros con la faja del equipo a lo largo; se lee también de lejos (`ariete_despues_quietos.jpg`, `ariete_despues_andando.jpg`).

### T6 · Obra de la casa de Castilla

Antes (sin andamio):

![](capturas/obra_castilla_zoom_antes.jpg)

Después (postes y travesaños alrededor del cerco, del 0 al 50 % de la obra):

![](capturas/obra_castilla_zoom.jpg)

Desde la cámara del juego el andamio queda bajo (llega a la altura del cerco), pero ya no es una obra sin andamio.

### M3 · El velo del sigilo

| Antes (translúcido al 45 %, casi no se nota) | Después (velo de hojas, para el dueño y sus aliados) |
|---|---|
| ![](capturas/sigilo_velo0.jpg) | ![](capturas/sigilo_velo1.jpg) |

El rival no ve el velo: `world_view._foto_unidad` solo mira si está oculto cuando el que mira no es enemigo del dueño (`not sim.enemies(local, e.owner)`, y nunca con `local < 0`); para el enemigo el oculto ya no se dibuja (detección de la simulación, sin cambios).

### M4 · Escalinatas del Qhapaq Ñan

| Edad | Sin escalinata | Con escalinata |
|---|---|---|
| III | ![](capturas/escalinata_e3_k0.jpg) | ![](capturas/escalinata_e3_k1.jpg) |
| IV | ![](capturas/escalinata_e4_k0.jpg) | ![](capturas/escalinata_e4_k1.jpg) |

Las gradas aparecen solo en el tramo de ladera (arriba a la derecha); en lo llano, el empedrado sigue igual.

## Paso a paso (retomada)

1. `git reset --hard` a la rama de la etapa (WIP 8bfcaeb6), `git merge main` (118 y 119): sin conflictos. Reimportado.
2. Capturas de después con `lote.sh`, y las de antes de T2 y T3 con los archivos de `main` puestos un rato en la copia (sin tocar el repo del autor).
3. **M4 no se veía.** La pendiente se medía con `1 − normal.y`, que en las cuestas del cerro da menos de 0,08 (el umbral): forzándolo a 0 las gradas salían, así que el efecto andaba pero no llegaba nunca. Ahora se mide con el seno (`length(normal.xz)`), umbral 6 %, fuerza 90 % y contrahuella un poco más ancha. Además, en la III (losa 0,55) el corte `smoothstep(0.5, 0.75)` dejaba un 6 %: ahora `smoothstep(0.45, 0.6)`.
4. **Tomas:** `tools/escalinata_foto.gd` caía en tramos que corrían a lo largo de la ladera o tapados por copas: ahora elige el tramo con más desnivel (ladera + 8 × desnivel), lejos del borde, y despeja los recursos a 4 casillas. `tools/sigilo_foto.gd` sacaba la foto cuando los aldeanos volvían a dejar la madera (0 de 6 ocultos): ahora espera hasta que la mayoría esté oculta y mira a los ocultos.
5. JPG ≤ 300 KB, pruebas y documentación.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK, hash **827098674** (igual que `main`) — `pruebas/test_determinism.txt` |
| `tests/civ_smoke.gd` | OK |
| `tests/test_paleta.gd` | PALETA: OK |
| `tests/materiales_utileria.gd` | RESULTADO: OK |
| `tests/control_cruza.gd` (sin argumentos) | OK: 1145 iguales, 166 no se sabe, 0 distintos |
| `tests/mecanicas.gd` | MECANICAS: OK (0 avisos) |
| `tests/fps_tardio.sh` | OK: 4v4 alto 30,2 · bajo 39,7; FFA de 8 alto 43,1 · bajo 51,1 (con un torneo de 117 corriendo al lado) |
| Autotest con ventana `--civ=tawantinsuyu --terreno=cerro` | AUTOTEST: OK |

## Tropiezos

- Las tomas de granja con `--cam=demo,4,5` caían en las bayas: se pasó a `brecha_fotos.gd` con el blanco `granja`.
- La toma del sigilo con el blanco `monte` no tenía gente: se hizo `tools/sigilo_foto.gd`, que manda a talar a seis aldeanos; después hubo que esperar a que estuvieran junto al árbol.
- Sin `--seed`, cada corrida de `escalinata_foto` armaba otro mapa: las comparaciones van con `--seed=100`.
- La escalinata estaba bien escrita y no se veía nunca (ver paso 3): sin la captura no se hubiera notado.
- T6: el andamio sube hasta el alto del cerco (la casa va en la utilería, fuera de la caja), así que de arriba se lee como postes bajos. Queda así: hacerlo más alto pide revelar la casa con el andamio, otra etapa.

## Commits

- `8bfcaeb6` Proceso 120 (WIP): retoques en código y datos.
- Fusión de `main` (118, 119).
- WIP: escalinatas que se ven y tomas del sigilo y la escalinata.
- Cierre: capturas, pruebas y documentación.

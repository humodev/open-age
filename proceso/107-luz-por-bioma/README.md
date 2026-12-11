# 107 · Luz por bioma (2026-12-10)

## Pedido

> El autor, con los cinco biomas a la misma cámara: en el AoE4 la luz del sol de algunos biomas es muy de color, amarilla y brillante; la nuestra se ve grisácea y los cinco biomas se ven casi iguales. Aprobó la dirección: una luz propia y con carácter por bioma, y un sol más cálido y direccional en todos.

Lo hace el **equipo de arte** (iluminación y color), con los **expertos de AoE** mirando. Solo imagen: `src/sim/` no se tocó y el hash da igual (**827098674**).

## Qué hace el AoE4 (en palabras, de las capturas del autor)

Sol dorado de costado: el suelo al sol queda pardo cálido (color medio `857860`, saturación 0,30–0,34, tibieza +0,12), y el pasto, verde vivo en manchas. Las sombras son oscuras y limpias, de un gris apenas tibio, y no son negras. La luz da más del doble que la sombra (razón 1,8–2,7), y los claros llegan a 0,65–0,70 de luminancia (p95). Ver `pruebas/medidas.txt` y `tools/medir_luz.py`.

## 1. Medir lo de antes

`tools/medir_luz.py` (nuevo) mide sobre el centro de la captura, sin la interfaz: la saturación media, el histograma de luminancia (percentiles y 8 franjas) y el color medio del suelo al sol (percentiles 65–92) y a la sombra (6–22), con su saturación y su tibieza ((R − B) / suma). Cámara de juego (zoom 24) en la base, mapa *pampa*, semilla 7 y 1600×900, un bioma por captura.

| Antes | sat | lum | p95 | suelo al sol | razón luz/sombra |
|---|---|---|---|---|---|
| andino | 0,34 | 0,37 | 0,53 | `847460` | 1,75 |
| etiope | 0,31 | 0,37 | 0,51 | `7d735f` | 1,75 |
| siames | 0,37 | 0,28 | 0,41 | `5d593f` | 1,82 |
| mapuche | 0,27 | 0,28 | 0,40 | `5b5b49` | 1,92 |
| atlantico | 0,43 | 0,27 | 0,39 | `565536` | 1,62 |
| AoE4 (19 capturas) | 0,25–0,29 | 0,33–0,42 | 0,59–0,70 | `857860` | 1,8–2,7 |

Ningún píxel pasa de 0,63 de luminancia: **no hay claros**. Los cinco biomas forman dos pares casi iguales (andino y etiope; siames y atlántico), y mapuche es un etiope más oscuro.

### Las causas probables, verificadas

1. **Niebla gris azulada al 45–55 %: no es la causa.** La niebla es por distancia y empieza a 47 casillas (55 × 85 %). Con la cámara de juego, el borde de arriba de la pantalla está a unas 24 casillas (12 con el zoom 24 y la lente de 55°), así que no llega ni con el zoom más alejado (0,3 %). Medido: con la niebla en 0, la misma captura da los mismos números (sat 0,307 contra 0,308).
2. **Relleno azulado y ambiente alto: en parte.** El ambiente (0,51) venía todo del cielo gris azulado (`bdc7cc` en el horizonte) y aplanaba la luz y la sombra.
3. **Sol casi blanco: sí.** `fff2dc` y `fffaf0`, apenas entibiados (`sol_calido` 7).
4. **Suelo desaturado: sí.** El realismo de `proceso/76` dejaba el suelo al 54 % de saturación (84 × 64 %) y al 66 % de valor.
5. **La causa global: el tonemap AgX con el contraste de fábrica.** Godot 4.7 trae `tonemap_agx_contrast` en 1,25: el AgX comprime los claros y le saca color a todo lo brillante. Medido: con solo subirlo a 1,6, la saturación pasa de 0,31 a 0,42 y la razón luz/sombra de 1,75 a 2,24. ACES aclara (lum 0,48) sin dar color, y Filmic lava (sat 0,28). Se arregla una vez para todos, en `realismo.post.agx_contraste`.

## 2. La luz viva

Todo va en `data/ambiente.json`. Cada mapa tiene un bloque `"viva"` que pisa su luz. El bloque se mezcla de `base`, del mapa de `"como"` y del propio, y después corre el ajuste de realismo de siempre. Los biomas heredan la luz viva de su mapa clásico (andino de altiplano, etiope de valle, siames de delta, mapuche de bosque templado y atlántico de selva), así que esos clásicos también la tienen.

**Para todos (`base.viva`):** AgX con contraste 1,45; sol más fuerte (1,75 × 104 %) y más dorado (`sol_calido` 8); ambiente más bajo (0,52 × 68 %), con un 35 % que no viene del cielo sino de un azul (`ambiente_color` `7d98c8`) para que las sombras salgan frías; relleno a la mitad (0,14 × 50 %); niebla más baja (28 %); exposición 112; suelo con más color (74 % en vez de 64 %), más claro (80 % en vez de 72 %) y entibiado (`suelo_tibio` 10); pasto más verde. La identidad de gouache (proceso/78) sigue: las texturas y los tintes por bioma son los mismos y se subió el color, no se cambiaron.

| Bioma | Carácter | Lo que cambia |
|---|---|---|
| **Andino** | Luz de altura, dura y limpia | Sol casi blanco y muy fuerte (2,0), sombras nítidas (desenfoque 0,5), cielo hondo (`1a4a9a`), sombras azules (70 % de `4f78d0`), casi sin niebla (10 %), más contraste |
| **Etiope** | Dorada y seca, de meseta alta | Sol dorado (`ffdcaa`, 1,85), exposición 120, horizonte y niebla ocre, suelo seco pajizo, pasto seco dorado |
| **Siames** | Cálida y húmeda, con bruma dorada suave | Sol dorado (`ffd28c`), sombras blandas (desenfoque 3), una bruma dorada pareja desde cerca (`f2dcae`, 30 %, curva 100), dispersión del sol en la bruma |
| **Mapuche** | Templada, fría y verde, con el sol bajo | Sol a 24° (sombras largas), relleno verde agua, sombras verde azuladas (`6f9a98`), pasto y monte verde frío, exposición 134 |
| **Atlántico** | Verde exuberante y saturado, con sol cálido | Sol tibio (`fff0d0`, 1,75), saturación 118 × 86 %, pasto y monte verde vivo |

Claves nuevas (documentadas en `base._doc_viva`): `ambiente_cielo` y `ambiente_color`, `niebla.curva`, `realismo.suelo_tibio`, `realismo.post.agx_contraste` y `agx_blanco`. Con `ambiente_cielo`, la luz de ambiente usa la fuente «fondo» de Godot, porque con la fuente «cielo» Godot no hace la mezcla.

| Después | sat | lum | p95 | suelo al sol (tibieza) | razón |
|---|---|---|---|---|---|
| andino | 0,42 | 0,44 | 0,61 | `a08a6a` (+0,13) | 1,76 |
| etiope | 0,50 | 0,41 | 0,55 | `977b54` (+0,19) | 1,63 |
| siames | 0,54 | 0,33 | 0,47 | `776437` (+0,23) | 1,58 |
| mapuche | 0,38 | 0,31 | 0,45 | `68684a` (+0,11) | 2,48 |
| atlantico | 0,49 | 0,31 | 0,47 | `65673a` (+0,16) | 1,73 |

Los cinco se separan: el andino es el más claro y frío, el etiope el más dorado, el siames el más cálido y brumoso, el mapuche el de más contraste y el atlántico el más verde. Los mapas clásicos ganan de 0,07 a 0,10 de saturación y de 0,03 a 0,06 de luminancia (`pruebas/medidas.txt`).

![Los cinco biomas, antes y después](img/biomas.jpg)

### Mapas clásicos

Tenían el mismo gris. Ahora todos tienen la luz viva de base, y altiplano, valle, delta, bosque templado y selva tienen además la de su bioma.

![Clásicos 1](img/clasicos_1.jpg)
![Clásicos 2](img/clasicos_2.jpg)

### De cerca y en batalla

Base etíope de cerca (`--demo=base_completa`) y la batalla de `--demo=batalla` (mapuches contra Etiopía, llano). La batalla avanza distinto entre una corrida y otra, así que el encuadre no es el mismo. En la captura, el rojo y el azul de los equipos se siguen leyendo contra el suelo. El suelo queda más tibio, pero no más claro que la gente. `test_paleta` da OK en los cinco modos. Los indicadores de `proceso/101` (aros y tinta en el suelo) no se capturaron aparte, y conviene mirarlos jugando en el siames, el bioma más claro y amarillo.

![Base y batalla](img/base_batalla.jpg)

## 3. «Luz suave (la de antes)»

En Opciones → Gráficos, aparte de los presets (es un gusto y no cuesta cuadros). Se guarda en `[graficos] luz_suave`, el valor de fábrica está en `data/graficos.json → luz_suave_inicial` (false) y `--luz=suave|viva` lo pisa. Cambiarla en la partida rehace la luz, el cielo, la niebla, el posproceso y el suelo; el pasto la toma en la partida siguiente. Con la luz suave las capturas dan lo mismo que antes: la diferencia media por píxel es de 1–2 / 255, lo que se mueve el pasto con el viento.

![La opción](img/opcion_luz.jpg)

**Presets:** la luz viva no agrega efectos (el contraste del AgX y la mezcla del ambiente son gratis). El preset bajo (sin SSAO ni brillo) se ve así:

![Bajo, mapuche](img/bajo_mapuche.jpg)

## Herramientas

- `tools/medir_luz.py`: saturación, histograma y color de la luz y de la sombra.
- `tools/hoja_luz.py`: hoja de contactos de antes y después en JPG de menos de 300 KB.
- `--ambiente-datos=ruta`: otro `ambiente.json`, para probar luces sin tocar el de `data/`.

## Pruebas

| Prueba | Resultado |
|---|---|
| `test_determinism` | OK, hash **827098674** (igual) |
| `test_paleta` | OK |
| `test_opciones` | OK; tres verificaciones nuevas: la luz viva de fábrica, que la luz suave se guarda sin cambiar el preset, y que la suave es la de antes |
| `tests/materiales_utileria.gd` | OK |
| `tests/combate_vista.gd` | OK |
| Autotest con ventana, `--autotest --civ=etiopia --terreno=cerro` | AUTOTEST: OK, a la primera |

Salidas en `pruebas/`.

## Tropiezos

- La primera vuelta (sol con `sol_calido` 26, AgX en 1,6 y el suelo entibiado al 14 %) quedó sepia: saturación 0,8. Las tres palancas se multiplican, así que hubo que bajarlas todas juntas.
- Con `ambient_light_source = SKY`, Godot ignora `ambient_light_sky_contribution`: el tinte de las sombras no hacía nada hasta pasar a la fuente «fondo».
- La niebla, que parecía la causa, no llega a la cámara de juego (medido arriba). La «bruma dorada» del siames necesitó una curva propia (`niebla.curva` 100) y empezar desde 0.

## Commits

- Luz por bioma: luz viva por mapa, AgX con contraste, sombras frías, «Luz suave» en Opciones (este).

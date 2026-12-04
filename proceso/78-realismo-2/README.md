# 78 · Realismo 2: vegetación, suelo, rocas, detalle de los modelos y posproceso (2026-12-04)

## Pedido

> «Se ve muy bien, pero en gráficos, realismo y detalle aún tenemos un largo camino para ser como AoE4. Continuemos.»

Medir primero (nuestras capturas contra las del AoE4, por zona) y arreglar en orden de impacto: (1) vegetación realista por bioma y por región de cada pueblo, con tarjetas, viento, LOD y MultiMesh, sin plantas anacrónicas ni sagradas, con los altos de `proceso/64`; (2) materiales PBR del suelo; (3) rocas y recursos; (4) detalle de la superficie de los modelos; (5) antialias y posproceso; (6) rendimiento por preset y memoria de texturas. Identidad intacta: seis pueblos, reglas históricas, color del equipo.

Solo imagen: `src/sim/` no se tocó y el determinismo da OK.

## 1 · Qué falta contra el AoE4 (medido, en palabras)

`tools/medir_imagen.py` (nuevo) mide el centro de la pantalla sin la interfaz, a 960 px: valor medio, contraste (desvío del valor), saturación, **detalle** (energía del Laplaciano: grano fino) y fracción de verde. Las 18 capturas del autor (`/home/humodev/_01_Projects/aoe screens/`, no se suben) contra las nuestras:

| | Valor | Contraste | Saturación | Detalle |
|---|---|---|---|---|
| AoE4 (16 capturas de juego) | 0,36–0,48 | 0,13–0,21 | 0,22–0,29 | 5,4–12,3 (mediana ≈ 9,6) |
| Nuestro, antes (base, batalla, río, sierra, seis biomas) | 0,37–0,52 | 0,07–0,14 | 0,24–0,47 | 3,9–7,6 |

Por zona, de mayor a menor distancia:

1. **Vegetación (lo que más se nota).** Los árboles eran chupetines de Meshy: una masa lisa de un solo verde saturado sobre un palo, sin ramas a la vista, sin huecos ni luz que pase entre las hojas, quietos, y las mismas cinco especies en todos los mapas (los cipreses en Etiopía, las palmeras del Guairá en Ayutthaya). En el AoE4 la copa se arma con muchas hojas sueltas, tiene volumen y agujeros, se mueve, y el sotobosque (helechos, matas secas) la une al suelo.
2. **Suelo.** Texturas de 512 px, lisas y borrosas de cerca, sin relieve: de lejos «pintado». El del AoE4 tiene grano: piedritas, grietas, tierra pisada con huellas, pasto en matas, y los bordes entre materiales son irregulares (asoman las piedras). Nuestro detalle de alta frecuencia es un 35 % menor y el contraste un 40 % menor.
3. **Rocas y recursos.** Las vetas de piedra eran bultos blancos e hinchados; la arcilla, un blob naranja de juguete. En el AoE4 la piedra es una roca gris con caras y grietas, con piedras sueltas alrededor.
4. **Superficie de los modelos.** Los edificios tienen solo color: sin relieve en tejas, juntas ni vetas, y limpios hasta el suelo. Los del AoE4 tienen relieve y mugre al pie.
5. **Saturación.** Los biomas verdes (selva, mata atlántica) pasaban de 0,45 de saturación; el AoE4 no llega a 0,30.

## 2 · Qué cambió

### Vegetación de tarjetas por región (`src/game/vegetacion.gd`, `data/arte_vegetacion.json`)

- **Región de cada árbol:** la del terreno si tiene paisaje propio (altiplano → andino, bosque templado → mapuche) o la del pueblo de la base más cercana, como la fauna. Cada región da una especie por arquetipo (el índice de `reglas.json → terrenos.*.arboles`, que la simulación no lee):

| Región | Especies |
|---|---|
| Andina (Tawantinsuyu y rivales andinos) | queñua (*Polylepis*), molle (*Schinus molle*); ichu en el sotobosque |
| Mapuche | coigüe (*Nothofagus dombeyi*), pewen (*Araucaria araucana*); helechos |
| Guaraní | árbol de la mata atlántica, kuri'y (*Araucaria angustifolia*, en candelabro), pindó (*Syagrus romanzoffiana*) |
| Etiopía | tsid (*Juniperus procera*), grar (*Vachellia abyssinica*, copa plana); pastos secos |
| Palmares | mata atlántica y babaçu (*Attalea speciosa*) |
| Ayutthaya | yang (*Dipterocarpus alatus*), bambú, tan (*Borassus flabellifer*, palma de azúcar de hojas en abanico) |

  Fuera, a propósito: el eucalipto (llegó a Etiopía en 1895), el canelo/foye (sagrado mapuche) y la higuera de las pagodas (sagrada en Ayutthaya). Los arrozales ya estaban (`proceso/64`).
- **Armado:** tronco curvo o torcido y ramas de corteza (cilindros con la corteza de Poly Haven), y racimos de tres tarjetas cruzadas con la ramita de la especie, puestos según la forma: copa (con pisos en el coigüe), pisos de araucaria (verticilos arriba, candelabro en el kuri'y), paraguas (acacia), cono irregular (enebro), llorona (molle), varios troncos torcidos y copa baja (queñua), palmera con frondas en arco hechas de tiras, palma de abanico, mata de cañas (bambú) y arbusto. **Normales esféricas** desde el centro de la copa (luz de volumen), oclusión por vértice (oscuro adentro y abajo), **translucidez** a contraluz y variación de color por árbol (la de `proceso/76`). Dos variantes por especie, cada una con un nivel de cerca y otro de lejos (menos racimos, más grandes, sin ramas finas): cientos de triángulos por árbol contra 1.300–1.400 de los de Meshy (en el monte, 4 a 5 veces menos triángulos en total).
- **Hojas:** 14 atlas de 2 × 2 ramitas, pintadas con **FLUX schnell en local** (ComfyUI aislado, 60 imágenes de 768 px, 20–80 s cada una) sobre negro y recortadas por el valor, con el color corrido hacia afuera para que los mipmaps no hagan halo (`tools/vegetacion_texturas.py`). Las frondas de palmera se giran solas para quedar a lo largo de la tarjeta. WebP con pérdida, 190–450 KB cada atlas.
- **Viento** en el sombreador (`viento.gdshaderinc`, compartido por corteza y hojas: la copa y el tronco se doblan juntos con el cuadrado del alto, con ráfagas que recorren el mapa, y cada racimo aletea). **Niebla** en el propio sombreador (el `material_overlay` de `proceso/72` dibujaría las tarjetas enteras), igual que el pasto.
- **LOD:** dos MultiMesh por trozo de 16 casillas, el de cerca hasta 34 de distancia y el de lejos desde ahí (`arte_vegetacion.json → lod`, por la «distancia del detalle» del menú). El paisaje de afuera del mapa (`borde_mapa.gd`) usa el de lejos, de la región que le toca.
- **Sotobosque:** ichu o helechos junto al monte (una planta por árbol, por región y en el borde), sin sombra, con viento.
- **Altos:** los mismos de `proceso/64` (3,8–4,8 aldeanos; las especies usan los mismos topes de `NATURE`). Los árboles siguen siendo `arbol` en la simulación: se talan, dejan el tocón y la silueta del equipo los atraviesa igual.
- **Arbusto de bayas:** tarjetas de una mata con frutos y 13 bayas rojas grandes encima, para que se lea como comida.

### Suelo PBR (`ground.gdshader`, `tools/suelo_pbr.py`)

- Ocho capas de **Poly Haven (CC0)** en dos `Texture2DArray`: color con la altura en el alfa a **2K por capa** y normal + rugosidad + oclusión a 1K (con una repetición cada 2,2 casillas siguen siendo más de 400 píxeles por casilla). Capas: pasto, pasto seco, tierra con piedritas (las calvas), tierra pisada, roca, arena, barro y orilla de canto rodado. El color medio de cada capa se lleva al de la textura de antes, así los tintes de cada bioma (`ambiente.json`) siguen dando lo mismo.
- **Mezcla por altura** (en el borde asoma lo más alto: las piedras sobre el pasto), **roca triplanar** en las laderas, **variación grande** de valor contra el mosaico, **normal de detalle** de cerca, rugosidad y oclusión de la textura, orilla húmeda con canto rodado y lecho de arena y canto.
- `calidad` por preset (`graficos.json → efectos.*.suelo`): 0 una muestra por capa sin triplanar (bajo: menos lecturas que antes), 1 mezcla por altura y triplanar (medio), 2 más la normal de cerca (alto y ultra).

### Rocas y recursos (`Meshes._roca_realista`, `tools/rocas_blender.py`)

- Escaneos de Poly Haven diezmados en Blender (soldar y colapso de aristas, de 57.000–90.000 a 1.500–3.000 triángulos) con su color y su normal de 1K: **piedra** = un canto de granito y un juego de piedras grises, con tinte frío y claro (se lee gris, como la piedra del AoE4); **arcilla** = una barranca rojiza aplastada con vasijas de barro; **peñasco** = un bloque escaneado. Las piezas y tintes están en `arte_vegetacion.json → rocas`.
- No hay peces en la simulación; no se hicieron.

### Superficie de los modelos

- **Normales derivadas del color** para los 167 edificios (`tools/normales_modelos.py`: pasa-altos de la luminancia y Sobel, 512 px, 15 MB): relieve de tejas, juntas, vigas y vetas. `WorldView._matte` la usa si está `<textura>_n.jpg`. No hay modelos de alta para hornear (Meshy y el pipeline dan una sola malla), así que no hubo horneado en Blender.
- **Mugre al pie:** una calcomanía por edificio que pinta solo las paredes (el cimiento pasó a su propia capa visual), con tierra y salpicaduras, fuerte abajo y que se apaga a los 32 cm (`ambiente.json → modelos.mugre`). Anda con cualquier material, también con el del color del equipo.
- La rugosidad de los modelos sigue fija (mate, `proceso/76`): sin textura de rugosidad propia.

### Antialias, sombras y agua (`graficos.json`, `graficos.gd`, `water.gdshader`)

| Preset | Antialias | Sombras | Agua |
|---|---|---|---|
| Bajo | FXAA (como antes) | como antes | como antes |
| Medio | MSAA ×2 (como antes) | como antes | como antes |
| Alto | MSAA ×2 + **SMAA** (más nítido que FXAA) | sol de 0,5° (**sombra blanda lejos del pie**, como PCSS), fundido entre cascadas y cortes para la cámara del RTS (8, 20 y 45 % de 110 casillas) | **reflejos de pantalla** |
| Ultra | **temporal de FSR 2** a resolución completa con nitidez 0,25 (calma el titilar de las hojas recortadas) | sol de 0,8°, filtro 4, cortes 7/18/42 % | reflejos de pantalla |

El SSR de Godot no anda en lo transparente: el agua tiene su propio trazado de rayos en pantalla (24 pasos sobre la profundidad), que refleja la orilla, los árboles y los edificios y deja el cielo donde no encuentra nada.

### Herramientas

- `--cam=monte,ZOOM`: la cámara de la captura en el borde del monte más cercano a la base (para las capturas por bioma).
- `--perf` ahora imprime triángulos, memoria de texturas y de video; `--sin-tope` mide sin sincronización ni tope.

## 3 · Capturas (antes · después)

Mismas semillas y cámaras que `proceso/76` (`seed=7`, 1920×1020 reducidas a 1280).

**Base** (mapuches, llano)

![Base, antes](img/base_antes.jpg)
![Base, después](img/base_despues.jpg)

**Batalla**

![Batalla, antes](img/batalla_antes.jpg)
![Batalla, después](img/batalla_despues.jpg)

**Borde del mapa**

![Borde, antes](img/borde_antes.jpg)
![Borde, después](img/borde_despues.jpg)

**Bosque** (el borde lejano del monte)

![Bosque, antes](img/bosque_antes.jpg)
![Bosque, después](img/bosque_despues.jpg)

**Río** (con los reflejos de pantalla del preset alto)

![Río, antes](img/rio_antes.jpg)
![Río, después](img/rio_despues.jpg)

**Sierra**

![Sierra, antes](img/sierra_antes.jpg)
![Sierra, después](img/sierra_despues.jpg)

### Un bioma por pueblo (`--cam=monte,30`)

**Andino** (Tawantinsuyu, altiplano): queñuas de tronco rojizo y torcido, ichu, piedra gris

![Andino, antes](img/andino_antes.jpg)
![Andino, después](img/andino_despues.jpg)

**Mapuche** (bosque templado): coigües y pewen

![Mapuche, antes](img/mapuche_antes.jpg)
![Mapuche, después](img/mapuche_despues.jpg)

**Guaraní** (selva): mata atlántica y pindó

![Guaraní, antes](img/guarani_antes.jpg)
![Guaraní, después](img/guarani_despues.jpg)

**Etiopía** (valle): enebros y acacias de copa plana, la arcilla con vasijas

![Etiopía, antes](img/etiopia_antes.jpg)
![Etiopía, después](img/etiopia_despues.jpg)

**Palmares** (sierra): mata atlántica y babaçu

![Palmares, antes](img/palmares_antes.jpg)
![Palmares, después](img/palmares_despues.jpg)

**Ayutthaya** (delta): yang, bambú y palma de azúcar

![Ayutthaya, antes](img/ayutthaya_antes.jpg)
![Ayutthaya, después](img/ayutthaya_despues.jpg)

### De cerca (recortes 1:1)

![Andino de cerca, antes](img/cerca_andino_antes.jpg)
![Andino de cerca, después](img/cerca_andino_despues.jpg)
![Guaraní de cerca, antes](img/cerca_guarani_antes.jpg)
![Guaraní de cerca, después](img/cerca_guarani_despues.jpg)
![Etiopía de cerca, antes](img/cerca_etiopia_antes.jpg)
![Etiopía de cerca, después](img/cerca_etiopia_despues.jpg)

### Medido después

| Captura | Antes: valor · contraste · sat. · detalle | Después |
|---|---|---|
| Base | 0,484 · 0,082 · 0,301 · 6,0 | **0,391** · 0,085 · 0,349 · 5,8 |
| Batalla | 0,485 · 0,078 · 0,327 · 7,4 | **0,390** · 0,077 · 0,391 · 7,4 |
| Río | 0,424 · 0,069 · 0,241 · 3,9 | **0,379** · 0,045 · 0,263 · 3,6 |
| Sierra | 0,373 · 0,118 · 0,373 · 6,4 | 0,281 · 0,112 · 0,411 · 5,3 |
| Etiopía (monte) | 0,483 · 0,123 · 0,362 · 6,1 | **0,422** · 0,114 · 0,388 · 6,1 |
| AoE4 | 0,36–0,48 · 0,13–0,21 · 0,22–0,29 · ≈ 9,6 | |

El valor del suelo ya cae en el rango del AoE4. **Lo que no mejoró en número:** el detalle de alta frecuencia y el contraste siguen abajo, y la saturación subió en los biomas verdes (el pasto nuevo y las hojas son más verdes). El grano nuevo del suelo se ve de cerca pero a la distancia de la cámara los mipmaps lo promedian; en el AoE4 el grano lo dan sobre todo objetos sueltos en todo el mapa (piedritas, matas secas, helechos). Es lo siguiente (C-127).

## 4 · Rendimiento y memoria

RTX 2060 SUPER, la máquina sin otro trabajo en la placa. «Antes» es `main` sin cambios (copia fuera del repositorio).

**200 aldeanos de Meshy** (`tools/aldeanos_animados.gd --modo=fps`, mediana de fps):

| Preset | Llano antes | Llano después | Bosque antes | Bosque después |
|---|---|---|---|---|
| Bajo (dos corridas) | 58,1 · 57,8 | 55,8 · 56,7 | 55,4 · 56,5 | 56,5 · 56,9 |
| Medio | 55,9 | 53,9 | 56,9 | 52,9 |
| Alto | 50,3 | 51,0 | 50,2 | 50,2 |
| Ultra | 48,9 | 46,6 | 46,7 | 46,7 |

En el bosque, alto: **6,25 → 3,37 millones de triángulos**, 1.382 → 1.785 llamadas, GPU 7,7 → 8,8 ms. El bajo queda dentro del ruido (±1,5 fps).

**El monte de cerca** (bosque, cámara amplia sobre el monte, `--perf --sin-tope`; el bajo, medio y alto topan en 144 fps, el refresco del monitor):

| Preset | fps antes → después | Triángulos | Memoria de texturas | Video total |
|---|---|---|---|---|
| Bajo | 144 → 144 | 2,33 M → **0,45 M** | 300 → 410 MB | 372 → 499 MB |
| Medio | 144 → 144 | 2,79 M → 0,61 M | 412 → 507 MB | 489 → 601 MB |
| Alto | 144 → 144 | 3,97 M → 0,83 M | 522 → 652 MB | 603 → 749 MB |
| Ultra | 129 → **113** | 5,15 M → 1,27 M | 565 → 765 MB | 646 → 867 MB |

El ultra paga el temporal de FSR 2 y los reflejos del agua (−13 %). **Texturas nuevas en la placa:** suelo 45 MB (color 2K × 8 en BC7) + 11 MB (normal 1K × 8), hojas ≈ 21 MB (15 atlas de 1K), cortezas 2 MB, rocas ≈ 8 MB, normales de edificios 0,35 MB cada una (solo las de los pueblos en juego). La suba de 100–200 MB por preset incluye además los modelos del pueblo con su normal y los búferes del temporal en ultra. En disco: 17,4 MB del suelo, 4,5 MB de hojas, 6,5 MB de rocas y 15 MB de normales.

El 4 contra 4 tardío (`tools/fps_partida.gd`) no se midió: limita la CPU (C-122) y los cambios son de la placa.

## 5 · Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK (`src/sim/` sin cambios) |
| `tests/test_paleta.gd` | OK |
| `tests/test_opciones.gd` | OK (presets con los campos nuevos) |
| `tests/iconos.gd` | OK (816 grillas) |
| `tests/grilla.gd` | OK |
| `tests/combate_vista.gd` | RESULTADO: OK (17 comprobaciones) |
| `--autotest --civ=etiopia --terreno=llano` (con ventana, una vez) | AUTOTEST: OK a la primera, sin SCRIPT ERROR |

Salidas en `pruebas/` (también las de fps).

## 6 · Fuentes y licencias

- **Poly Haven, CC0** (https://polyhaven.com/license): ocho texturas de suelo, cuatro cortezas y cuatro rocas; lista exacta en `assets/CREDITOS.md`. Las bajadas grandes quedaron en `/home/humodev/_01_Projects/raices_realismo2/` (fuera de git).
- **FLUX schnell local** (ComfyUI aislado, una tanda, apagado al final y verificado con `pgrep` anclado): las 15 texturas de hojas. Material generado por IA, marcado en los créditos. Sin créditos de Meshy.
- ambientCG no hizo falta: Poly Haven tenía todo en CC0 y con las vistas aéreas que sirven para una cámara de RTS.

## 7 · Tropiezos

- **Clase nueva:** `Vegetacion` no existía para el juego hasta reimportar. Y `borde_mapa.gd` dejó de compilar por una variable `n` repetida (el juego entero no arrancaba): `--check-only` lo encontró.
- **Atlas de 2K en WebP:** la primera versión pesaba 21 + 20 MB: el alfa de WebP es sin pérdida si no se le da calidad, y el ruido de la normal no se comprime. Quedó con alfa con pérdida y la normal a 1K: 12 + 5,4 MB. Un atlas de 2048 × 16384 no entraba en WebP (máximo 16383): grilla de 4 × 2.
- **FLUX no conoce la araucaria:** la pintó con hojas pinadas. Con otro pedido («sogas verdes cubiertas de escamas») salió bien (`araucaria2`). Las frondas de palmera salían en diagonal: se giran con el eje principal del alfa.
- **Troncos negros:** las caras de las ramas estaban al revés (se veía el interior a contraluz) y la normal de la corteza sin tangentes oscurecía todo. Se dio vuelta el orden y la corteza usa la normal solo como relieve en el color.
- **Rocas chatas y chicas:** el ajuste por alto y ancho a la vez dejaba los cantos escaneados (más anchos que altos) en 0,3–0,45 casillas; se les da un estirado vertical por pieza.
- **La mugre pintaba un cuadrado oscuro:** la calcomanía pintaba también el cimiento hundido, que asoma alrededor de los modelos más chicos que su huella. El cimiento pasó a la capa visual 3, que la mugre no pinta.
- **Normales derivadas en los modelos locales:** sus texturas son proyecciones planas y el pasa-altos marca sobre todo los bordes de las islas de UV; se dejó la fuerza en 60 %. En los de Meshy (más pintura de detalle) se notan más.
- **La niebla de `proceso/72` (material encima) dibujaba las tarjetas como cuadros:** la vegetación nueva hace su niebla en el sombreador y no lleva ese material.
- FLUX corrió a 20–80 s por imagen (la placa compartida con las medidas); la tanda de 56 llevó 40 minutos.
- Lo que queda: los yerbales guaraníes siguen siendo el modelo de Meshy; la saturación de los biomas verdes; el grano suelto en todo el suelo; la rugosidad propia de los modelos.

## Cómo repetirlo

```sh
python3 tools/suelo_pbr.py                         # suelo (fuente: Poly Haven 2K en _01_Projects/raices_realismo2/suelo)
python3 tools/vegetacion_texturas.py generar       # hojas con FLUX (ComfyUI aislado; 14 GB libres)
python3 tools/vegetacion_texturas.py armar         # recorte y atlas
python3 tools/vegetacion_texturas.py corteza       # cortezas de Poly Haven
blender --background --python tools/rocas_blender.py -- /ruta/roca_1k.gltf /ruta/salida.glb 1500
python3 tools/normales_modelos.py                  # normales derivadas de los edificios
python3 tools/medir_imagen.py captura.png ...      # medir contra el AoE4
godot --path . -- --civ=guaranies --rival=palmares --terreno=selva --seed=7 --nofog --shot-at=3 --cam=monte,30 --shot=x.png
godot --path . -- --terreno=bosque --nofog --cam=118,70,60 --perf --sin-tope --graficos=alto
```

## Commits

- `Proceso 78: realismo 2 (vegetación de tarjetas por región, suelo PBR, rocas escaneadas, normales y mugre de los edificios, SMAA/FSR2, sombras blandas y reflejos del agua)`

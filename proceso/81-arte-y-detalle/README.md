# 81 · Arte y detalle: grano del suelo, verde apagado, la mancha del lof, la gente que faltaba y los guías (2026-12-06)

## Pedido

El equipo de arte (artista, *prompter* e historiadores de América Latina, África y Asia), con la respuesta por defecto a **C-127 (a)**: seguir con lo mismo.

1. **Suelo, C-127 a:**
   - grano suelto en todo el mapa: piedritas, matas secas, helechos chicos y flores por bioma, pocos y naturales, con MultiMesh y según el preset;
   - bajar el verde sobresaturado, medido con `tools/medir_imagen.py` contra las capturas del AoE4 (la nueva `construccion_y_hud.jpg`: caminos de tierra, campos, pasto mezclado, color saturado pero natural, sombras nítidas);
   - **arreglar la mancha negra bajo los edificios** (debajo del lof mapuche se veía como una mancha de alquitrán): que sea tierra pisada o mugre en degradé;
   - más detalle fino y contraste, sin perder la identidad.
2. **Gente:**
   - ropa nueva para las unidades que seguían con figuras de KayKit (`proceso/77` solo les agrandó las armas);
   - el escudo de palma y el facão de Palmares;
   - arte de verdad para las seis unidades que toman los sitios (`proceso/69`): retrato e ícono en gouache (FLUX, receta de `proceso/42` y `49`) y 3D con la receta local, sin créditos de Meshy, con las reglas de los historiadores.
3. **Caballos:** un par de pelajes con el modelo que ya hay.

Cero créditos de Meshy. Solo imagen: `src/sim/` no se tocó y el hash da igual (3519689149). Los otros agentes trabajaban al mismo tiempo en las pasadas de `world_view` (simulación) y en el menú y el modo de construcción: acá solo cambian materiales, calcomanías, vegetación y modelos de las unidades, más tres enganches de una línea en `world_view.gd` y uno en `ui/graficos.gd`.

## 1 · Suelo

### Medido (centro de la pantalla sin interfaz, a 960 px)

| Captura | Antes: valor · contraste · sat. · detalle | Después |
|---|---|---|
| Base (mapuches, llano) | 0,391 · 0,085 · 0,350 · 5,8 | 0,377 · 0,091 · **0,286** · **6,6** |
| Batalla | 0,389 · 0,077 · 0,393 · 7,5 | 0,387 · 0,083 · **0,315** · **8,3** |
| Borde del mapa | 0,255 · 0,138 · 0,461 · 6,9 | 0,241 · 0,143 · 0,398 · 7,4 |
| Bosque | 0,255 · 0,144 · 0,451 · 5,3 | 0,242 · 0,150 · 0,388 · 5,8 |
| Río | 0,379 · 0,045 · 0,263 · 3,7 | 0,374 · 0,050 · 0,243 · 4,2 |
| Sierra | 0,281 · 0,112 · 0,411 · 5,3 | 0,266 · 0,117 · 0,363 · 6,1 |
| Selva (guaraníes, el monte) | 0,311 · 0,104 · 0,520 · 6,0 | 0,287 · 0,108 · 0,453 · 6,5 |
| Etiopía (la corte) | 0,389 · 0,112 · 0,348 · 6,4 | 0,367 · 0,123 · **0,292** · **7,1** |
| De cerca (llano, zoom 10) | 0,428 · 0,061 · 0,339 · 8,4 | 0,431 · 0,067 · **0,268** · **9,1** |
| **AoE4** (las 16 de juego y `construccion_y_hud.jpg`) | 0,35–0,48 · 0,12–0,21 · 0,17–0,29 (0,39 la nueva) · 3,5–12,9 (mediana ≈ 9,6) | |

- **Saturación:** el llano, la batalla y Etiopía ya entran en la banda del AoE4 (0,29–0,32 contra 0,35–0,39). Los biomas verdes bajaron un 12–14 % pero siguen arriba (selva 0,45): ahí manda el follaje, y apagarlo más lo vuelve gris (se probó).
- **Detalle fino:** +7 a +15 % en todas. Sigue debajo de la mediana del AoE4 salvo de cerca (9,1).
- **Contraste:** apenas se movió (+0,005). Nuestro suelo es parejo de valor; el del AoE4 tiene caminos claros, campos y sombras de casas apretadas. Es lo que queda (ver *Lo que queda*).

### Grano suelto (`src/game/grano_suelo.gd`, `data/arte_vegetacion.json → grano`)

- Seis cosas, más chicas que el detalle del suelo de la etapa 16: **piedritas** (octaedros aplastados de ocho caras), **matas secas**, **pastitos**, **helechos chicos** (frondas con folíolos), **florcitas** con los colores del bioma y **hojarasca** con dos ramitas.
- Qué sale y cuánto, en datos:
  - los pesos de terreno húmedo y de terreno seco se mezclan por lo seco de cada terreno (`reglas.json → terrenos.*.seco`): el altiplano da piedras y matas, la selva y el bosque templado, helechos y hojarasca;
  - las laderas y la roca dan piedritas;
  - los colores salen del bioma (`ambiente.json → detalle`), apagados al 68 %.
- **Por preset** (`graficos.json → efectos.*.grano`): bajo 1, medio 2, alto y ultra 3 (1,0 · 2,0 · 3,2 cosas por casilla). Cada objeto tiene su nivel y cada MultiMesh dibuja solo hasta el del preset (`visible_instance_count`): cambiar el preset no rehace nada. Trozos de 16 casillas que se dejan de dibujar a 50 de la cámara, sin sombra, con el viento, la niebla y el recuerdo del detalle del suelo (mismo material).
- Bajo los edificios nuevos se esconde y sigue al suelo cuando se aplana un cimiento (dos llamadas en `world_view.gd`).

### Verde apagado

| Dónde | Antes | Después |
|---|---|---|
| Hojas de los árboles (`follaje.gdshader`, uniforme nueva `saturacion`) | 100 % | `hojas_saturacion_pct` 72 % |
| Pasto, matas y juncos del detalle (`grass.gdshader`) | 100 % | `pasto_saturacion_pct` 74 % |
| Suelo (`ambiente.json → realismo.suelo_sat_pct`) | 85 % | 64 % |
| Variación grande de valor del suelo (`suelo_pbr.macro_pct`) | 16 | 40 |
| Contraste del ajuste común (`realismo.contraste_delta`) | 8 | 13 |

La saturación general de la imagen (`realismo.saturacion_pct`, 86) **no se tocó**: el color de los equipos sigue igual de vivo, como en el AoE4 (el suelo apagado y los equipos fuertes).

### La mancha negra bajo los edificios

Eran tres capas juntas: la **sombra de contacto** (negra al 55 %, un cuarto más grande que la huella), el **suelo pisado** del pueblo (la tierra negra mapuche, `4e4234` al 80 %) y la tierra pintada. Bajo un modelo más chico que su huella, como el lof (3×3), quedaba un parche negro que salía del edificio.

- Sombra de contacto: tierra oscura (`2e241a`) al 30 %, del tamaño de la huella (`ambiente.json → modelos.contacto`).
- Suelo pisado: un **degradé** que es fuerte al pie y se abre hacia afuera, roto por el ruido, con grano de huellas y terrones; la tierra mapuche pasa a un pardo oscuro de suelo (`6e5e4a`) y todos al 62 % (`arte_piezas.json → pisada`).
- Mugre de las paredes, más suave: `4a3a2a` al 40 %, 30 cm.

![Lof, antes](img/lof_antes.jpg)
![Lof, después](img/lof_despues.jpg)

## 2 · Capturas (antes · después)

Mismas semillas y cámaras que `proceso/76` y `78` (`seed=7`, 1920×1020, reducidas a 1280; preset alto). El «antes» es `main` sin cambios (copia fuera del repositorio, en disco).

**Base** (mapuches, llano)

![Base, antes](img/base_antes.jpg)
![Base, después](img/base_despues.jpg)

**Batalla**

![Batalla, antes](img/batalla_antes.jpg)
![Batalla, después](img/batalla_despues.jpg)

**Borde del mapa**

![Borde, antes](img/borde_antes.jpg)
![Borde, después](img/borde_despues.jpg)

**Bosque**

![Bosque, antes](img/bosque_antes.jpg)
![Bosque, después](img/bosque_despues.jpg)

**Río**

![Río, antes](img/rio_antes.jpg)
![Río, después](img/rio_despues.jpg)

**Sierra**

![Sierra, antes](img/sierra_antes.jpg)
![Sierra, después](img/sierra_despues.jpg)

**Selva** (guaraníes, el borde del monte)

![Selva, antes](img/selva_antes.jpg)
![Selva, después](img/selva_despues.jpg)

**Etiopía** (la corte)

![Etiopía, antes](img/etiopia_antes.jpg)
![Etiopía, después](img/etiopia_despues.jpg)

**De cerca** (recorte 1:1, el grano suelto)

![De cerca, antes](img/cerca_antes.jpg)
![De cerca, después](img/cerca_despues.jpg)

## 3 · Gente

### Las figuras de KayKit que quedaban

Además de las que nombraba `proceso/77` (leva, galgueros, arcabuceros, guarnição), seguían en KayKit el **explorador** y las dos **guardias de la IV** de los seis pueblos, la infantería montada mapuche al pie y el *ka'aguygua*. Dos caminos, según quién es la unidad:

- **Gente del pueblo → un modelo de Meshy de su gente.** `modelos.soldados[pueblo][tipo] = "modelo@tipo"`: el mismo modelo de otra unidad (malla, esqueleto y animaciones compartidos; `AldeanoAnimado._modelo_id`) con la legibilidad de **su** tipo: tela, armadura pintada, parte del equipo y piezas (`legibilidad.soldados.por_civ`). Así cada uno se distingue del modelo del que sale:
  - **Tawantinsuyu:** la leva (*awqa*), con vincha y hombros acolchados, sin el casco de caña del lancero; los galgueros, con la piedra grande; el chaski; y la guardia, con armadura de láminas, casco de caña y penacho.
  - **Mapuches:** la guardia, con coselete de cuero y casco ancho; el weichafe montado, a pie.
  - **Guaraníes:** la milicia arcabucera, con bolsa de pólvora; el *ka'aguygua*, con macana y cinco plumas; la guardia, con peto de cuero y plumas altas.
  - **Etiopía:** el mosquetero, sobre el *chewa*; la guardia, sobre el de *gaša*.
  - **Palmares:** la guarnição, con acolchado y el escudo de palma; el capitão, con penacho y hombreras (sin corona ni insignia, como pidió `proceso/49`); la guardia.
  - **Ayutthaya:** la guardia, sobre el *ngao*, con casco de punta más alto.
- **Tropas extranjeras → KayKit con armadura y tabardo.** La compañía portuguesa, la japonesa y los defensores chinos de Suan Phlu no son gente de Ayutthaya, así que no toman un modelo siamés.
  - Llevan lo mismo que los de Meshy (`TropaAnimada._ropa_kaykit`, `legibilidad.kaykit`): coraza (de acero que brilla en la portuguesa, lacada oscura en la japonesa), tabardo del color del equipo adelante y atrás (no todo el cuerpo) y piezas: morrión de ala ancha, kabuto de ala ancha, hombreras.
  - Las mismas piezas de `proceso/77` sirven en KayKit con las medidas de la plantilla.

![Palmares: gente de guerra, capitão, guarnição, batedor y las dos guardias](img/unidades_palmares.jpg)

![KayKit con armadura (portuguesa, japonesa, Suan Phlu) y la leva, los galgueros y la guardia incas](img/unidades_kaykit.jpg)

### Escudo de palma y facão (Palmares)

`proceso/49-arte-palmares`: «suben … el escudo de palma, el facão».
- **Facão:** hoja ancha de un filo que se ensancha hacia la punta, con el lomo oscuro y el mango de madera oscura (`_arma`, `"facao"`).
- **Escudo de palma:** óvalo largo de tablillas de paja de dos tonos, con el borde oscuro y una franja del color del equipo en las dos caras (`_escudo`, `"palma"`; el color de la paja en `legibilidad.armas.colores.palma`).

Los llevan la gente de guerra y el capitão; la guarnição, el escudo con su lanza.

### Las seis unidades que toman los sitios (C-119, C-124)

**Reglas de los historiadores** (las de `proceso/69`, aplicadas al arte):
- no pelea ni cura;
- respetuosa, de edad madura;
- nada sagrado como espectáculo ni como objeto en la mano: sin cruces, libros, íconos, cuentas, maracas (*mbaraka*), bastón ritual (*yvyra'i*), kultrun, rewe, imágenes del Buda, amuletos ni tatuajes rituales;
- donde `proceso/69` eligió a **una persona mayor en lugar del especialista de lo sagrado** (kimche en vez de machi, tujá en vez de karai, mais-velho en vez de calundu o nganga), es una persona mayor común y corriente.

| Pueblo | Unidad | Retrato | 3D |
|---|---|---|---|
| Tawantinsuyu | Umu [verificar] | Anciano andino, unku pardo y manto claro, bastón llano | Aldeano inca, tela cruda clara, bastón |
| Mapuches | Kimche (sabia) [verificar] | Anciana con küpam negro, rebozo gris y trenzas canosas; **sin platería** (el trapelakucha tiene sentido propio) | Aldeana mapuche, tela carbón, canas, bastón |
| Guaraníes | Tujá (anciano) [verificar] | Anciano con tipoy de algodón y las manos juntas; **sin bastón** (no confundirlo con el yvyra'i), sin plumas ni mbaraka | Aldeano guaraní, algodón crudo, canas; en el 3D lleva bastón: ver la consulta |
| Etiopía | Monje (*mänäkos*) [verificar] | Monje anciano con hábito ocre amarillo, gorro redondo y *netela* blanca, bastón llano; sin cruz de mano ni libro | Aldeano etíope, hábito ocre y gorro |
| Palmares | Mais-velho (ancião) [verificar] | Anciano con camisa y pantalón de algodón crudo, bastón; **sin cuentas ni collares** (los fios de contas son religiosos) | Aldeano de Palmares, crudo, canas, bastón |
| Ayutthaya | Monje (*phra*) [verificar] | Monje theravada con la cabeza rapada y el hábito azafrán sobre el hombro izquierdo, las manos juntas en reposo; sin imagen, amuletos ni cuenco | Aldeano siamés, hábito azafrán |

**Retrato e ícono:**
- FLUX schnell local, receta de `proceso/42`. Una tanda de seis en ComfyUI aislado, 22–40 s cada una; apagado al final y verificado con `pgrep` anclado.
- Piezas en [`guias/armar_piezas.py`](guias/armar_piezas.py) y página en [`guias/index.html`](guias/index.html).
- `tools/arte_pueblo.py` arma el retrato y el ícono (`assets/ui/arte/<pueblo>/gouache/guia*.webp`, `data/arte_pueblos.json → unidades.guia`).
- Sin zona roja: el retrato no lleva prenda del equipo (el fondo del retrato ya es del color del jugador).
- **FLUX no entiende las negaciones** («no cross» dibuja una cruz): los pedidos solo describen lo que hay.

![Los seis retratos](guias/img/grilla_1.jpg)

**3D:**
- La figura de maqueta (`CivMeshes._person`, «religioso») pasa al **aldeano de Meshy de su pueblo** (`"aldeano@guia"`), animado.
- El bastón va parado en la mano, quieta y caminando (las poses del arma lista).
- La legibilidad propia está en `legibilidad.guias`: el color del equipo solo en una **faja apagada** (como la del aldeano), sin armadura ni tabardo, y la tela de su hábito.
- **Canas** para las personas mayores: un gorro gris bajo del color del pelo canoso. Los monjes etíopes llevan el gorro ocre de su hábito.
- Sin créditos de Meshy ni Hunyuan: no hacía falta otra malla y así no hubo que cargar la placa con el pipeline.

![Las seis guías en 3D: Tawantinsuyu, mapuches, guaraníes, Etiopía, Palmares y Ayutthaya](img/unidades_guias.jpg)

**Para la consulta (C-124, Q-29), además de los nombres:**
- si la faja del color del equipo sobre el hábito del *phra* y del *mänäkos* es aceptable, o si el color debe ir solo en el aro y el ícono;
- si el bastón del tujá puede leerse como *yvyra'i* (en el retrato se sacó; en el 3D sigue porque es lo que se ve de lejos);
- el umu del retrato salió con barba blanca, rara en los hombres andinos: rehacer con «clean-shaven» en la próxima tanda.

### Pelajes del caballo criollo

`arte_cuadrupedos.json → modelos.caballo_criollo.pelajes`: **alazán** (el del modelo), **zaino** y **tostado**, elegidos por el id de la unidad (sin azar: la repetición se ve igual). Es un tinte sobre la textura; el material se comparte por tinte, no uno por caballo (`CuadrupedoAnimado.pelaje`).

## 4 · Rendimiento

RTX 2060 SUPER, `--perf --sin-tope` (el bajo, medio y alto topan en ~145, el refresco). **Con la placa compartida:** la instancia del menú del autor estaba abierta y usaba la placa al 94 %. Por eso se midió intercalado (antes, después, antes, después; dos vueltas) y se da la mediana de las seis lecturas de cada uno. Salidas en [`pruebas/fps.txt`](pruebas/fps.txt).

| Escena · preset | fps antes → después (mediana) | Triángulos (miles) antes → después |
|---|---|---|
| Llano (base, zoom 34) · bajo | 145 → **145** | 371 → 417 |
| Llano (base, zoom 34) · medio | 134 → **130** | 455 → 520 |
| Llano (base, zoom 34) · alto | 88 → **96** | 706 → 792 |
| Llano (base, zoom 34) · ultra | 73 → **58** | 1282 → 1423 |
| Bosque (monte, zoom 60) · bajo | 144 → **142** | 362 → 477 |
| Bosque (monte, zoom 60) · medio | 114 → **120** | 462 → 653 |
| Bosque (monte, zoom 60) · alto | 138 → **133** | 668 → 918 |
| Bosque (monte, zoom 60) · ultra | 103 → **98** | 1109 → 1393 |

Con la placa compartida el ruido es grande (el llano en alto da menos que en ultra «antes»): las diferencias de bajo, medio y alto están dentro de ese ruido. **Lo que sí se ve: el ultra en el llano, 73 → 58** (el grano más denso con el temporal de FSR 2, que mueve los vértices con el viento). Si se confirma con la máquina libre, el ultra puede bajar a `grano: 2`.

**Triángulos:** el grano suma 46–141 mil en el llano y 115–284 mil en el bosque, según el preset (trozos de 16 casillas y corte a 50 de la cámara, después de una primera versión con trozos de 32 y corte a 70). **Texturas:** +38 MB, los modelos de Meshy que ahora usan el explorador y las guardias desde el comienzo.

## 5 · Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK, hash 3519689149** (el mismo: solo imagen) |
| `tests/test_paleta.gd` | **OK**. Las telas y armaduras nuevas entran en la prueba de daltonismo del 77; la primera vez fallaron cuatro (un casco dorado inca contra el rojo, el pardo rojizo de los galgueros contra el verde oscuro): se cambiaron por los de su pueblo |
| `tests/iconos.gd` | OK (816 grillas) |
| `tests/grilla.gd` | OK |
| `tests/combate_vista.gd` | RESULTADO: OK |
| `tests/civ_smoke.gd` | Sin errores (las IA entrenan sus guías) |
| `--autotest --civ=palmares --terreno=llano` (con ventana, una vez) | **AUTOTEST: OK** a la primera, sin SCRIPT ERROR |

![Comienzo de Palmares](img/autotest_palmares.jpg)

## 6 · Fuentes y licencias

- `proceso/69-diseno-competitivo` (las reglas de la unidad que toma los sitios), `proceso/77` (legibilidad), `proceso/49-arte-palmares` (escudo de palma, facão, capitão sin insignia), `docs/investigacion/*.md`. Todos los nombres siguen con [verificar] hasta la consulta.
- Pelajes: nombres rioplatenses del criollo (alazán, zaino, tostado) [verificar en la Asociación de Criadores de Caballos Criollos].
- Retratos: **FLUX schnell local**, material generado por IA (marcado en `assets/CREDITOS.md`). Sin créditos de Meshy.

## 7 · Tropiezos

- **El «antes» se contaminó:** las capturas de referencia corrían sobre la misma copia mientras se editaba, y la clase nueva (`GranoSuelo`) rompía el juego hasta reimportar. Se sacó una copia de `main` en disco (`/home/humodev/_01_Projects/raices_antes81`, con su `.godot`) para el «antes» y las mediciones.
- **El grano salía negro:** con `cull_disabled`, una cara vista de atrás se dibuja con la normal dada vuelta. Godot toma como frente el orden horario visto desde la cámara: las hojas caídas y las piedritas se arman así (`_cara`, `_tri_arriba`).
- **Doble liberación al cerrar:** el alias comparte el esqueleto de su modelo y `soltar()` lo liberaba dos veces (`SCRIPT ERROR` al salir). Se saltea a los alias.
- **El color del escudo de palma:** los colores de `legibilidad.armas.colores` ya llegan convertidos; `Color("…")` sobre un `Color` daba error.
- **Lo que mide la placa:** con el menú del autor abierto, la misma corrida dio 54 y 123 fps; de ahí la medición intercalada.

## Lo que queda

- **Contraste** (0,09 contra 0,13–0,21): caminos de tierra entre edificios y campos, como en `construccion_y_hud.jpg`. Es trabajo de la pasada del suelo pisado (`world_view`), que hoy toca otro agente.
- **Selva y mata atlántica**, todavía con saturación 0,45: el follaje; probar otra tanda de hojas de FLUX más oliva en vez de apagarlas más.
- **Detalle fino** a la distancia normal (6,6 contra ≈ 9,6): sombras de contacto de los objetos sueltos y más variedad de hojarasca.
- **Retrato del umu** sin barba; y la consulta de C-124 sobre la faja en los hábitos y el bastón del tujá.
- Las tropas de campaña sin modelo propio siguen en KayKit sin legibilidad.

## Cómo repetirlo

```sh
python3 tools/medir_imagen.py captura.png ...
python3 proceso/81-arte-y-detalle/guias/armar_piezas.py
$PY tools/arte_gouache.py proceso/81-arte-y-detalle/guias          # FLUX local, una tanda; después --comfy-apagar
cp <comfyui>/output/guias_gouache/guia_<pueblo>_<semilla>.png <fuente del pueblo>/guia_<semilla>.png
python3 tools/arte_pueblo.py --pueblo=<pueblo>
godot --path . -s tools/aldeanos_animados.gd -- --modo=tropas --accion=quieto --tipos=guia --paso=0.55   # --tipos y --paso: nuevos
godot --path . -- --civ=mapuches --rival=guaranies --terreno=llano --seed=7 --nofog --shot-at=3 --cam=b0,b0,13 --shot=x.png
godot --path . -- --terreno=bosque --nofog --cam=118,70,60 --perf --sin-tope --graficos=alto --salir-a=0.75
python3 proceso/66-todo-en-3d-local/catalogo.py
```

## Commits

- `Proceso 81: arte y detalle (grano suelto del suelo, verde apagado, sin la mancha bajo los edificios, KayKit a la gente de su pueblo, escudo de palma y facão, retratos y 3D de las guías, pelajes)`

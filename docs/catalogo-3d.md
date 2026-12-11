# Catálogo 3D

Todas las piezas 3D del juego: de dónde salen, con qué receta, cómo toman el color del equipo y qué tan urgente es rehacerlas en Meshy. Lo genera `proceso/66-todo-en-3d-local/catalogo.py` desde los datos; la versión para máquinas es `data/catalogo_3d.json`. No editar a mano: las debilidades y prioridades se cambian en `NOTAS` del script.

| Grupo | Fuente | Piezas |
|---|---|---|
| aldeano | meshy | 12 |
| animal | procedural | 18 |
| edificio | pipeline_local | 90 |
| kaykit | kaykit | 1 |
| montado | meshy | 2 |
| montado | pipeline_local | 10 |
| paisaje | meshy | 10 |
| paisaje | poly_haven | 4 |
| paisaje | procedural | 13 |
| pieza | kit_blender | 23 |
| pieza | procedural | 20 |
| recinto | recinto | 140 |
| sin_uso | meshy | 24 |
| sin_uso | pipeline_local | 58 |
| soldado | meshy | 23 |

## Para rehacer primero en Meshy (prioridad alta)

- `sol_ayutthaya_guerrero` (ayutthaya): rehacer en Meshy con armadura (pecho desnudo, chong kraben oscuro, paño de cabeza rojo (el color del equipo)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_ayutthaya_hondero` (ayutthaya): rehacer en Meshy con armadura (chaqueta corta roja, chong kraben oscuro, banda cruzada); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_ayutthaya_lancero` (ayutthaya): rehacer en Meshy con armadura (chaqueta roja (el color del equipo) cerrada, chong kraben oscuro, casco de punta lacado [verificar]); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_ayutthaya_ngao` (ayutthaya): rehacer en Meshy con armadura (chaqueta roja, casco de punta lacado con borde dorado [verificar], chong kraben oscuro); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_etiopia_guerrero_gasa` (etiopia): rehacer en Meshy con armadura (piel de colobo sobre los hombros, shamma con guarda roja; sin melena de león (es del siglo XIX)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_etiopia_hondero` (etiopia): rehacer en Meshy con armadura (shamma blanca corta con guarda roja, vincha); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_etiopia_lancero` (etiopia): rehacer en Meshy con armadura (shamma blanca con la guarda roja en el borde (el color del equipo) y faja; sin casco (era raro: proceso/25, Etiopía 30), escudo gasha grande con borde de metal); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_guaranies_guerrero` (guaranies): rehacer en Meshy con armadura (sin armadura documentada: tipoy de algodón crudo, vincha de plumas (el rojo, en las plumas y la faja)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_guaranies_hondero` (guaranies): rehacer en Meshy con armadura (sin armadura: tipoy crudo corto, vincha de plumas, carcaj a la espalda); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_guaranies_lancero` (guaranies): rehacer en Meshy con armadura (peto de cuero (de buey, como los cañones de 1754), tipoy crudo, vincha de plumas); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_mapuches_guerrero` (mapuches): rehacer en Meshy con armadura (coselete de cuero crudo en bandas atadas (cuero de lobo marino; después de vacuno), casco de cuero, makuñ oscuro); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_mapuches_hondero` (mapuches): rehacer en Meshy con armadura (sin armadura: makuñ oscuro corto, trarilonko); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_mapuches_incendiarios` (mapuches): rehacer en Meshy con armadura (sin armadura: makuñ oscuro, vincha, bolsa de las brasas); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_mapuches_lancero` (mapuches): rehacer en Meshy con armadura (coselete de cuero en bandas, casco de cuero con ala, makuñ oscuro); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_palmares_arcabucero` (palmares): rehacer en Meshy con armadura (sin armadura: túnica cruda, gorro oscuro, bandolera y bolsa de pólvora); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_palmares_guerrero` (palmares): rehacer en Meshy con armadura (peto de cuero, túnica de algodón crudo, vincha; facão y escudo de palma (piezas)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_palmares_hondero` (palmares): rehacer en Meshy con armadura (sin armadura: túnica cruda corta, vincha); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_palmares_lancero` (palmares): rehacer en Meshy con armadura (peto de cuero, túnica cruda, vincha); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_palmares_zagaieiro` (palmares): rehacer en Meshy con armadura (sin armadura: túnica cruda, vincha, haz de azagayas a la espalda); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_tawantinsuyu_boleador` (tawantinsuyu): rehacer en Meshy con armadura (sin armadura: unku corto pardo, vincha, bolsa a la cadera); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_tawantinsuyu_guerrero` (tawantinsuyu): rehacer en Meshy con armadura (unku acolchado de algodón crudo con costuras en rombo, casco de caña tejida con penacho, hombros acolchados); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_tawantinsuyu_hondero` (tawantinsuyu): rehacer en Meshy con armadura (sin armadura (tropa ligera): unku corto de lana parda, la honda trenzada en la cabeza, bolsa de piedras a la cadera); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas
- `sol_tawantinsuyu_lancero` (tawantinsuyu): rehacer en Meshy con armadura (unku acolchado de algodón crudo, casco de caña tejida); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

## Cómo recrear

**Pipeline local** (edificios, caballo, animales del proceso 47): la receta entera está en la pieza (`receta.archivo_piezas`, clave `receta.clave`).

```
python3 tools/gen3d_flux_lote.py --archivo <archivo_piezas> <clave>     # la referencia con FLUX (ComfyUI aislado)
python3 tools/gen3d_pipeline.py --piezas <archivo_piezas> <clave>       # forma, limpieza, textura, mezcla, final, máscara
python3 proceso/66-todo-en-3d-local/conectar_66.py <grupo>              # o el renglón a mano en estilo.modelos
```

Requisitos: ComfyUI solo con `/mnt/games/01_Projects/comfyui/arrancar_aislado.sh` (el lote lo arranca y lo apaga); Hunyuan en `systemd-run --user --scope -p MemoryMax=12G` con 14 GB libres (lo hace el pipeline); Blender con 4 GB de tope y 7 libres. Un trabajo de GPU a la vez.

**Meshy** (aldeanos, soldados, elefantes, paisaje, los primeros centros y casas): `receta.imagenes` son las entradas de `multi-image-to-3d` y `receta.prompt` el texto con que se pintaron.

```
python3 tools/generar_modelos.py            # edificios y unidades del registro (texto → concepto → 3D)
python3 tools/generar_naturaleza.py modelos # paisaje
proceso/62-soldados-meshy/procesar.sh <pueblo>_<unidad>   # optimizar, rig, máscara y JPEG de una persona
```

Para rehacer en Meshy un edificio del pipeline local: usar `receta.referencia` (la imagen de FLUX, con el rojo plano que da el color del equipo) como entrada de `multi-image-to-3d`, y después correr solo los pasos `final` y `mascara` del pipeline sobre el GLB nuevo (`tools/gen3d_pipeline.py --piezas … --desde final`), así conserva el tamaño del juego y la máscara.

**Recintos** (`recinto/<clave>`): no hay GLB; se arman al cargar con `src/game/recintos.gd` desde `data/arte_recintos.json`. Rehacer = editar la entrada (o `python3 proceso/66-todo-en-3d-local/recintos_66.py` para los del proceso 66). En Meshy se rehace pieza por pieza (`receta.piezas`), nunca el conjunto: Meshy y Hunyuan cierran los patios en cajas.

**Procedural** (piezas por casillas, animales): `src/game/piezas.gd` con `data/arte_piezas.json`; animales con `tools/exportar_animales.gd` y `tools/gen3d_rig_cuadrupedo.py`.

**KayKit**: `tools/kaykit_extraer.py` (CC0).

## Edificios (modelo suelto)

### `local/adal_cuartel`

- **Usos:** adal · `cuartel` (Cuartel)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/adal_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/adal_cuartel_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A walled army camp shelter: a long low building of rough ochre-plastered stone with a flat roof on wooden beams, an open front with wooden posts, spears and round hide shields leaning on the wall. Architecture of Harar and the Adal Sultanate in the Horn of Africa, 16th century: rectangular houses of rough stone set in mud, plastered in ochre and white, flat roofs with a low parapet, small wooden doors and tiny windows; tents of woven goat hair for the army. No domes on houses, no gothic arches, no tiles. Team-color details, large and clearly visible from above: cloth hanging between the front posts and a flag on the roof, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `adal_cuartel` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.12})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (8.7 %)
- **Debilidades:** bajo y chato; se lee como un galpón
- **Rehacer en Meshy:** baja — bajo y chato; se lee como un galpón

### `local/adal_torre`

- **Usos:** adal · `torre` (Torre del Jugol)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/adal_torre.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/adal_torre_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A gate tower of the Jugol wall of Harar: a square tower of rough stone plastered in ochre, flat roof with a low parapet, a big arched gateway through the bottom with a wooden door, small slit windows. Architecture of Harar and the Adal Sultanate in the Horn of Africa, 16th century: rectangular houses of rough stone set in mud, plastered in ochre and white, flat roofs with a low parapet, small wooden doors and tiny windows; tents of woven goat hair for the army. No domes on houses, no gothic arches, no tiles. Team-color details, large and clearly visible from above: a cloth band under the parapet and a flag on the roof, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `adal_torre` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.12})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (21.1 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/andes_casa_bahareque`

- **Usos:** caranquis · `casa` (Casa redonda); canaris · `casa` (Casa redonda)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/andes_casa_bahareque.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/andes_casa_bahareque_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A round house of wattle and daub plastered in light brown mud, about as tall as a person, one low doorway, under a tall steep conical roof of thick golden straw thatch with a short wooden finial. Pre-Inca architecture of the northern and central Andes: round houses on a circular plan, walls of fieldstone or wattle and daub, steep conical roofs of thick golden ichu straw thatch with a ragged edge, one low trapezoidal doorway. No tiles, no shingles, no windows with frames, no crenellations. Team-color details, large and clearly visible from above: a woven cloth curtain in the doorway and a woven band around the wall just under the thatch, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `andes_casa_bahareque` (Hunyuan hy-mini-turbo, 4000 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/andes_casa_piedra`

- **Usos:** chankas · `casa` (Casa redonda)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/andes_casa_piedra.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/andes_casa_piedra_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A round house of grey fieldstone set in mud, about as tall as a person, one low trapezoidal doorway, under a steep conical roof of thick golden ichu straw thatch with a ragged edge. Pre-Inca architecture of the northern and central Andes: round houses on a circular plan, walls of fieldstone or wattle and daub, steep conical roofs of thick golden ichu straw thatch with a ragged edge, one low trapezoidal doorway. No tiles, no shingles, no windows with frames, no crenellations. Team-color details, large and clearly visible from above: a woven cloth curtain in the doorway and a woven band around the wall just under the thatch, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `andes_casa_piedra` (Hunyuan hy-mini-turbo, 4000 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (21.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_almacen_mina`

- **Usos:** ayutthaya · `almacen_mina` (Khlang din)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_almacen_mina.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_almacen_mina_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An open-sided shed on posts with a dark tiled roof and a round brick kiln, rows of drying bricks. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_almacen_mina` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (16.4 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_barrio_chinos`

- **Usos:** ayutthaya · `barrio_chinos` (Barrio chino)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_barrio_chinos.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_barrio_chinos_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A Chinese-style shophouse of grey brick with a curved dark grey tiled roof and wooden shutters. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: cloth lanterns and cloth banners at the door, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_barrio_chinos` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (9.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_barrio_japones`

- **Usos:** ayutthaya · `barrio_japones` (Barrio japonés)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_barrio_japones.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_barrio_japones_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A Japanese-style wooden house with a dark grey tiled roof and paper screens. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: noren cloth curtains hanging in the doorway, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_barrio_japones` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (14.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_barrio_portugues`

- **Usos:** ayutthaya · `barrio_portugues` (Barrio portugués)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_barrio_portugues.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_barrio_portugues_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A whitewashed Portuguese-style two-story house with a dark brown tiled roof and wooden balconies. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_barrio_portugues` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (13.4 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_campo_tiro`

- **Usos:** ayutthaya · `campo_tiro` (Sanam ying thanu)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_campo_tiro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_campo_tiro_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A teak archery pavilion on stilts with a dark shingle roof, bows and quivers hanging, two straw targets on stands beside it. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_campo_tiro` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (26.0 %)
- **Debilidades:** reemplazado en el juego por recinto/ayutthaya_campo_tiro_kit (proceso/118): una casa sin patio
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/ayutthaya_campo_tiro_kit (proceso/118): una casa sin patio

### `local/ayutthaya_casa`

- **Usos:** ayutthaya · `casa` (Ruean)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_casa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_casa_rojo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A single house of teak planks raised on tall wooden stilts with a steep gable roof with curved finials and a ladder to the veranda. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: a cloth awning over the veranda, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_casa_rojo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (19.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_centro`

- **Usos:** ayutthaya · `centro` (Wang (palacio))
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_centro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_centro_rojo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A royal audience hall of whitewashed brick on a raised base with a tiered roof of dark grey tiles with curved finials. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_centro_rojo` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (14.1 %)
- **Debilidades:** reemplazado en el juego por recinto/ayutthaya_centro_kit (proceso/118): el pabellón dentro del muro encalado se leía como fortaleza
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/ayutthaya_centro_kit (proceso/118): el pabellón dentro del muro encalado se leía como fortaleza

### `local/ayutthaya_cuartel`

- **Usos:** ayutthaya · `cuartel` (Cuartel de la guardia)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_cuartel_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long barracks of whitewashed brick with a dark tiled roof and a veranda, swords and spears in racks under it. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_cuartel` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (9.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_guardia_extranjera`

- **Usos:** ayutthaya · `guardia_extranjera` (Guardia extranjera)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_guardia_extranjera.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_guardia_extranjera_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A barracks hall of whitewashed brick with a tiered dark roof and a parade veranda, two small cannons in front. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_guardia_extranjera` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (14.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/ayutthaya_junco_tributo`

- **Usos:** ayutthaya · `junco_tributo` (Junco de tributo)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_junco_tributo.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_junco_tributo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A large Chinese-style junk ship with sails of stiff battened matting and a high stern, alone on a short wooden wharf. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: pennants at the mast tops, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_junco_tributo` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (9.8 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/ayutthaya_kraal`

- **Usos:** ayutthaya · `kraal` (Kraal de elefantes)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_kraal.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_kraal_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A square stockade of thick upright teak logs with a narrow gate and a small raised watching pavilion with a dark roof at one corner. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_kraal` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (13.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_kraal_real`

- **Usos:** ayutthaya · `kraal_real` (Kraal real)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_kraal_real.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_kraal_real_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A royal pavilion of teak on tall stilts with a tiered dark roof, beside a short section of thick teak log stockade. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_kraal_real` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (23.9 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/ayutthaya_maravilla`

- **Usos:** ayutthaya · `maravilla` (Krung Si Ayutthaya y Pom Phet)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_maravilla.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_maravilla_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Pom Phet: a large octagonal fort of whitewashed brick with leaf-shaped merlons and cannons, a tiered-roof gate tower on top. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: flags on tall poles on the fort and the gate, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_maravilla` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (4.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/ayutthaya_mercado`

- **Usos:** ayutthaya · `mercado` (Mercado)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_mercado.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_mercado_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A riverside market yard: three teak market stalls under dark shingle roofs around a small brick-paved yard with fruit, rice and pottery on low tables. Seen as a whole compound with its yard, wide and low, the buildings filling about two thirds of the yard. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: cloth awnings over two stalls, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_mercado` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (15.4 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_puerto_real`

- **Usos:** ayutthaya · `puerto_real` (Puerto real)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_puerto_real.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_puerto_real_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A royal warehouse of teak raised on stilts with a dark roof, standing on a short wooden wharf with large brown glazed jars. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_puerto_real` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (26.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/ayutthaya_taller`

- **Usos:** ayutthaya · `taller` (Taller de asedio)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_taller.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_taller_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An open teak workshop on posts with a dark tiled roof, logs, solid wooden wheels and a half-built gun carriage inside. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Team-color details, large and clearly visible from above: plain rectangular cloth flags on two tall poles, a wide cloth band under the eaves and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_taller` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (26.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/ayutthaya_wat`

- **Usos:** ayutthaya · `wat` (Wat Mahathat)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/ayutthaya_wat.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/ayutthaya_wat_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A Khmer-style corncob-shaped tower (prang) of brick and white stucco on a tall stepped base. Secular architecture of 17th-century Ayutthaya in Siam: teak houses raised on stilts with steep gable roofs with curved finials, whitewashed brick buildings with tiered roofs; all roofs covered with dark grey-brown weathered shingles or dark tiles, never red or orange; leaf-shaped merlons (bai sema) only on forts. No statues, no Buddha images, no neighbouring houses. Natural tones only, no red anywhere. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `ayutthaya_wat` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.08})
- **Color del equipo:** sin color (sagrado): solo el estandarte del juego
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/birmanos_cuartel`

- **Usos:** birmanos · `cuartel` (Cuartel)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/birmanos_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/birmanos_cuartel_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long Burmese barracks hall of dark teak on short stilts, open sides with wooden railings, a steep gable roof of dark thatch, spears and round shields leaning on the posts. Burmese architecture of the Toungoo and Konbaung kingdoms on the Irrawaddy: dark brown teak wood, houses raised on stilts, steep gable roofs of dark wooden shingles or thatch, tiered roofs (pyatthat) with carved wooden finials, white and gold bell-shaped stupas. Not Thai: no prang towers. Roofs never red or orange. Team-color details, large and clearly visible from above: cloth hanging along the railings and a pennant on a pole, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `birmanos_cuartel` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.12})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (25.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/colonial_casa_ladrillo`

- **Usos:** holanda · `casa` (Casa)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/colonial_casa_ladrillo.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/colonial_casa_ladrillo_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A narrow two-storey Dutch colonial town house of dark brown-grey brick (never red brick) with a stepped gable facing the front, white window frames, a heavy wooden door and a steep roof of dark grey tiles. Iberian and Dutch colonial architecture of 16th and 17th century South America: thick whitewashed adobe or rubble walls, small barred windows, heavy wooden doors, roofs of weathered dark brown clay tiles (never orange or red), plain wooden beams. No gothic spires, no ornate baroque facade. Team-color details, large and clearly visible from above: a cloth awning over the door, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `colonial_casa_ladrillo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 8, "faja": 0.12})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (16.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/colonial_casa_taipa`

- **Usos:** paulistas · `casa` (Casa)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/colonial_casa_taipa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/colonial_casa_taipa_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A rural Paulista house (casa bandeirista): low thick walls of ochre rammed earth (taipa de pilao), a deep front veranda between two small rooms under one wide hipped roof of dark brown clay tiles, wooden shutters. Iberian and Dutch colonial architecture of 16th and 17th century South America: thick whitewashed adobe or rubble walls, small barred windows, heavy wooden doors, roofs of weathered dark brown clay tiles (never orange or red), plain wooden beams. No gothic spires, no ornate baroque facade. Team-color details, large and clearly visible from above: a cloth hanging over the veranda rail, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `colonial_casa_taipa` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 8, "faja": 0.15})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (13.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/colonial_cuartel`

- **Usos:** invasores · `cuartel` (Cuartel); castilla · `cuartel` (Cuartel); portugal · `cuartel` (Cuartel); holanda · `cuartel` (Cuartel); francia · `cuartel` (Cuartel); paulistas · `cuartel` (Cuartel)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/colonial_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/colonial_cuartel_43.png` (semilla 43)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long one-storey colonial guardhouse (corpo da guarda) with whitewashed walls, an arcade of three round arches on the front, a gabled roof of dark brown tiles, and a wooden rack of pikes and muskets by the door. Iberian and Dutch colonial architecture of 16th and 17th century South America: thick whitewashed adobe or rubble walls, small barred windows, heavy wooden doors, roofs of weathered dark brown clay tiles (never orange or red), plain wooden beams. No gothic spires, no ornate baroque facade. Team-color details, large and clearly visible from above: a flag on a pole by the door and cloth hanging under the arches, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building as a 3D model reference: three-quarter view from above at about 40 degrees, so the top, the front and one side are all visible and the depth reads clearly; the whole building visible and centered, isolated on a plain flat dark charcoal grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `colonial_cuartel` (Hunyuan hy-mini-turbo, 5000 caras, textura 2048 px, mezcla; máscara {"tono": 8, "faja": 0.12})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (17.2 %)
- **Debilidades:** el encalado sale gris y la pared del fondo incompleta
- **Rehacer en Meshy:** media — el encalado sale gris y la pared del fondo incompleta

### `local/colonial_garita`

- **Usos:** invasores · `torre` (Baluarte); castilla · `torre` (Baluarte); portugal · `torre` (Baluarte); holanda · `torre` (Baluarte); francia · `torre` (Baluarte); paulistas · `torre` (Baluarte)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/colonial_garita.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/colonial_garita_42.png` (semilla 42)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small square colonial bastion of grey stone masonry, as tall as two men, with a sloping base, a stone parapet with two cannon embrasures and a round stone sentry box (garita) with a little domed top on one corner. Iberian and Dutch colonial architecture of 16th and 17th century South America: thick whitewashed adobe or rubble walls, small barred windows, heavy wooden doors, roofs of weathered dark brown clay tiles (never orange or red), plain wooden beams. No gothic spires, no ornate baroque facade. Team-color details, large and clearly visible from above: a flag on a pole on the bastion, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat dark charcoal grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `colonial_garita` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 8, "faja": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (1.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_alianza_65a`

- **Usos:** etiopia · `alianza` (Alianza con armas de fuego)
- **Fuente:** pipeline_local (proceso 65)
- **GLB:** `assets/generados/modelos/local/etiopia_alianza_65a.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_65/etiopia_alianza_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Ethiopian royal camp of the 17th century: one large round royal tent of plain off-white undyed cotton cloth with a conical top and a short wooden finial, the whole tent white and cream; beside it open wooden crates of muskets and two small bronze cannons on wooden carriages. No cross on the tent, no star, no gothic arches. Team-color details, large and clearly visible from above: one wide cloth band wrapped around the white tent just above the door and two cloth pennants on the tent pole, painted in one flat uniform pure bright red, the only red in the picture; everything else keeps its natural tones. The tent itself is white, never red. One single building as a 3D model reference: three-quarter view from above at about 40 degrees, so the top, the front and one side are all visible and the depth reads clearly; the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/65-recintos-locales/piezas_65.json` → `etiopia_alianza_65a` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 15})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (3.1 %)
- **Debilidades:** queda alta (se estira hasta el alto de hito); broche dorado chico en la faja
- **Rehacer en Meshy:** media — queda alta (se estira hasta el alto de hito); broche dorado chico en la faja

### `local/etiopia_almacen_alimento`

- **Usos:** etiopia · `almacen_alimento` (Gotära)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_almacen_alimento.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_almacen_alimento_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A tall woven basket granary plastered with mud on a round stone base, with a small conical grass thatch roof, sacks of grain beside it. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_almacen_alimento` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (23.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_almacen_madera`

- **Usos:** etiopia · `almacen_madera` (Inchet bet)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_almacen_madera.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_almacen_madera_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An open-sided shed on wooden posts with a conical grass thatch roof, stacks of juniper logs under it. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_almacen_madera` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_almacen_mina`

- **Usos:** etiopia · `almacen_mina` (Dängay bet)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_almacen_mina.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_almacen_mina_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A round stone workshop with a conical grass thatch roof and piles of cut stone blocks in front. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_almacen_mina` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (18.9 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_amba`

- **Usos:** etiopia · `amba` (Amba fortificada)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_amba.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_amba_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A flat-topped rock mesa with sheer cliffs as a fortress, a brown stone wall along the rim and round houses on top. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: cloth pennants on poles along the wall, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_amba` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (6.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/etiopia_casa`

- **Usos:** etiopia · `casa` (Gojjo bet)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_casa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_casa_rojo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A single round house with a low wall of brown fieldstone and mud and a steep conical grass thatch roof, one wooden doorway. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_casa_rojo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_centro`

- **Usos:** etiopia · `centro` (Kätäma (corte))
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_centro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_centro_rojo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A royal pavilion: one large round tent of heavy white cotton cloth on a central pole with a smaller round thatched house joined to its side. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: cloth pennants on the tent pole and a wide cloth band around the tent, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_centro_rojo` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (16.4 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/etiopia_corte_nueva`

- **Usos:** etiopia · `corte_nueva` (Corte nueva (cimiento))
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_corte_nueva.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_corte_nueva_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A half-raised large round tent of white cotton cloth on poles with rolled tents, tent poles and bundles of supplies piled against it in one tight cluster, no symbols on the cloth. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: cloth pennants on the tent poles and a wide cloth band around the tent, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_corte_nueva` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (10.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_cuartel`

- **Usos:** etiopia · `cuartel` (Campamento de chewa)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_cuartel_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long low barracks building of brown fieldstone with a steep grass thatch roof seen from the side at a low angle, round hide shields hanging on its wall. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: cloth pennants on the spear tips and the door flaps of the tents, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_cuartel` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (36.3 %)
- **Debilidades:** reemplazado en el juego por recinto/etiopia_cuartel_kit (proceso/118): una choza redonda como las casas
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/etiopia_cuartel_kit (proceso/118): una choza redonda como las casas

### `local/etiopia_establo`

- **Usos:** etiopia · `establo` (Färäs bet)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_establo.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_establo_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long low stable building of brown fieldstone with a steep grass thatch roof and open stall doorways, seen from the side at a low angle. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: saddle cloths on the rail, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_establo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (11.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_gondar`

- **Usos:** etiopia · `gondar` (Recinto de Gondar)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_gondar.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_gondar_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A two-story castle of brown stone with round corner towers topped by small domes and a taller square tower. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: cloth awnings over the windows of the upper floor, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_gondar` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (19.8 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/etiopia_iglesia`

- **Usos:** etiopia · `iglesia` (Iglesia)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_iglesia.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_iglesia_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A round church of the highlands: a large round building with a gallery of wooden posts around it and a steep conical grass thatch roof. No cross and no symbols on the roof. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Natural tones only, no red anywhere. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_iglesia` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** sin color (sagrado): solo el estandarte del juego
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/etiopia_mercado`

- **Usos:** etiopia · `mercado` (Mercado)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_mercado.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_mercado_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A market yard: one round open-sided market hall with a conical grass thatch roof and two small thatched sunshades on poles, low tables with salt bars, sacks of grain and clay pots. Seen as a whole compound with its yard, wide and low, the buildings filling about two thirds of the yard. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: cloth shades over two stalls, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_mercado` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.8 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_monasterio`

- **Usos:** etiopia · `monasterio` (Monasterio)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_monasterio.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_monasterio_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A group of three small round stone cells with conical thatch roofs joined by a low stone wall, close together. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Natural tones only, no red anywhere. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_monasterio` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** sin color (sagrado): solo el estandarte del juego
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/etiopia_taller`

- **Usos:** etiopia · `taller` (Taller de asedio)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_taller.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_taller_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A rectangular workshop building of brown fieldstone with a steep grass thatch gable roof and a wide open front, wooden wheels and logs leaning against it. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth awnings over the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_taller` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (21.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/etiopia_torre`

- **Usos:** etiopia · `torre` (Torre de la amba)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/etiopia_torre.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/etiopia_torre_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A tall round tower of brown fieldstone in the Gondar style with a small stone dome on top, small windows and a wooden door at the base, no battlements. Ethiopian highland architecture of the 16th and 17th centuries: round houses with walls of brown fieldstone or wattle and daub and steep conical grass thatch roofs; royal tents; in Gondar, castles of brown stone with round corner towers topped by small domes. No gothic arches, no roof tiles, no European crenellated keeps. Team-color details, large and clearly visible from above: a cloth pennant on a pole on top, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `etiopia_torre` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.15, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (15.9 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_almacen_madera`

- **Usos:** guaranies · `almacen_madera` (Tapyi); tupies · `deposito` (Depósito)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_almacen_madera.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_almacen_madera_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An open-sided shelter on four forked posts with a steep palm thatch roof, a big neat stack of firewood logs under it. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_almacen_madera` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (20.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_almacen_mina`

- **Usos:** guaranies · `almacen_mina` (Ñai'ũ renda)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_almacen_mina.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_almacen_mina_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An open-sided thatched shelter on posts with rows of large clay pots drying under it and a heap of red clay beside it. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_almacen_mina` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (17.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_aty_guasu`

- **Usos:** guaranies · `aty_guasu` (Aty guasu)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_aty_guasu.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_aty_guasu_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A large round open-sided meeting house on many posts with a huge conical grass thatch roof, wooden benches in a ring underneath. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_aty_guasu` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (18.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/guaranies_campo_tiro`

- **Usos:** guaranies · `campo_tiro` (Guyrapa róga)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_campo_tiro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_campo_tiro_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small square thatched shelter on four posts with long hardwood bows and bundles of cane arrows hanging under the roof, a straw target on a post beside it. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_campo_tiro` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.3 %)
- **Debilidades:** reemplazado en el juego por recinto/guaranies_campo_tiro_kit (proceso/118): una choza chica sin patio
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/guaranies_campo_tiro_kit (proceso/118): una choza chica sin patio

### `local/guaranies_casa`

- **Usos:** guaranies · `casa` (Oga); tupies · `casa` (Oca)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_casa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_casa_rojo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small house with walls of tacuara bamboo canes and mud and a steep palm thatch roof, one low doorway. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a cotton hammock tied under the eave and a cloth awning over the doorway, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_casa_rojo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (19.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_centro`

- **Usos:** guaranies · `centro` (Oga guasu)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_centro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_centro_rojo_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A very long communal house (oga guasu): a huge steep grass thatch roof reaching almost to the ground over forked wooden posts, several low doorways along its side. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_centro_rojo` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (12.8 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/guaranies_cuartel`

- **Usos:** guaranies · `cuartel` (Aty de guerra); tupies · `cuartel` (Cuartel)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_cuartel_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long open-sided shelter on forked posts with a steep grass thatch roof, racks of long bows, spears and flat hardwood clubs under it. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_cuartel` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (17.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_karai_palabra`

- **Usos:** guaranies · `karai_palabra` (Casa del karai)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_karai_palabra.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_karai_palabra_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A very large communal house with a steep grass thatch roof reaching the ground and a ring of low wooden stools in front of its door. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Natural tones only, no red anywhere. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_karai_palabra` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** sin color (sagrado): solo el estandarte del juego
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/guaranies_maravilla`

- **Usos:** guaranies · `maravilla` (La plaza y el cabildo de la tava)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_maravilla.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_maravilla_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A two-story town hall (cabildo) of yellow-brown sandstone with a long upper gallery on wooden columns and a dark grey weathered tile roof. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: cloth awnings along the upper gallery, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_maravilla` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (23.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/guaranies_maravilla_monte`

- **Usos:** guaranies · `maravilla_monte` (Aldea grande del monte)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_maravilla_monte.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_maravilla_monte_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A great communal house of the forest: a huge very long house with a steep grass thatch roof reaching the ground, many low doorways, the biggest house of all. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_maravilla_monte` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (32.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_mercado`

- **Usos:** guaranies · `mercado` (Mercado); tupies · `mercado` (Mercado)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_mercado.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_mercado_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A market yard: two open thatched shelters on forked posts facing each other across a swept yard, clay pots, cotton cloth and baskets of manioc on mats. Seen as a whole compound with its yard, wide and low, the buildings filling about two thirds of the yard. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: the folded cotton cloths, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_mercado` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (14.9 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_mision`

- **Usos:** guaranies · `mision` (Pueblo de misión)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_mision.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_mision_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long mission house of adobe with a dark grey weathered tile roof and a wide veranda on wooden columns, a loom under the veranda. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: cloth awnings between the veranda columns, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_mision` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (20.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/guaranies_monte`

- **Usos:** guaranies · `monte` (Monte libre)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_monte.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_monte_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Three low thatched shelters on posts close together in one cluster, a cotton hammock tied between two posts. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: the cotton hammock and a cloth hanging on a shelter, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_monte` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.9 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/guaranies_taller`

- **Usos:** guaranies · `taller` (Taller de tacuara)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_taller.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_taller_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An open thatched workshop on posts with piles of thick giant bamboo poles and a bamboo tube cannon on a wooden frame under it. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: a wide cotton cloth band tied around the house under the eaves and cotton cloth awnings over the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_taller` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (17.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/guaranies_tava`

- **Usos:** guaranies · `tava` (Tava fortificada)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_tava.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_tava_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A two-story mission house of yellow-brown sandstone with a dark grey weathered tile roof and a wooden upper gallery, behind a short log palisade with a gate. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: cloth bands tied around the gate posts and cloth awnings on the verandas, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_tava` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (19.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/guaranies_yvy_marane`

- **Usos:** guaranies · `yvy_marane` (Ñande retã)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/guaranies_yvy_marane.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/guaranies_yvy_marane_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A defensive earthwork: a short curved earth bank topped by a log palisade, two bamboo tube cannons wrapped in rawhide aimed over it. Guarani architecture of the Parana forest: long houses on forked wooden posts with walls of tacuara bamboo canes and mud and steep roofs of grass and palm thatch reaching almost to the ground. No stone masonry, no red roof tiles, no crenellations, no windows with glass. Team-color details, large and clearly visible from above: cloth bands tied around the palisade posts, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `guaranies_yvy_marane` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.12, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (8.4 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/mapuches_casa`

- **Usos:** mapuches · `casa` (Ruka)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/mapuches_casa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58/mapuches_casa_rojo_7.png` (semilla 7)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A single large oval Mapuche house with a thick rounded thatched roof of golden grass reaching almost to the ground, a small low doorway. Team-color details, large and clearly visible from above: large woolen blankets draped over a pole rail in front of the door and long cloth pennants on two tall cane lances, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building as a 3D model reference: three-quarter view from slightly above, the whole building visible and centered, isolated on a plain flat light grey background. No ground, no terrain, no grass, no hill, no water, no trees, no people, no animals, no cast shadow. Only this one building: no other houses, huts or sheds around it. Mapuche architecture of southern Chile: oval houses with thick rounded roofs of golden grass thatch reaching almost to the ground, walls of wooden poles and woven branches, rough wooden pole fences.
- **Receta:** `data/gen3d_piezas.json` → `mapuches_casa_rojo` (Hunyuan hy-mini-turbo, 4500 caras, textura 1024 px; máscara {"tono": 18, "faja": 0.2})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (27.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/mapuches_cuartel`

- **Usos:** mapuches · `cuartel` (Junta de guerra)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/mapuches_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58/mapuches_cuartel_7.png` (semilla 7)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long open-sided shelter of wooden posts with a thatched gable roof, a rack of long cane lances leaning against it. Team-color details, large and clearly visible from above: cloth pennants on the tips of the lances and a woolen blanket over the rack, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building as a 3D model reference: three-quarter view from slightly above, the whole building visible and centered, isolated on a plain flat light grey background. No ground, no terrain, no grass, no hill, no water, no trees, no people, no animals, no cast shadow. Only this one building: no other houses, huts or sheds around it. Mapuche architecture of southern Chile: oval houses with thick rounded roofs of golden grass thatch reaching almost to the ground, walls of wooden poles and woven branches, rough wooden pole fences.
- **Receta:** `data/gen3d_piezas.json` → `mapuches_cuartel` (Hunyuan hy-mini-turbo, 4500 caras, textura 1024 px; máscara {"tono": 18, "faja": 0.2})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (17.2 %)
- **Debilidades:** reemplazado en el juego por recinto/mapuches_cuartel_kit (proceso/118): en grises era una casa
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/mapuches_cuartel_kit (proceso/118): en grises era una casa

### `local/mapuches_fortaleza`

- **Usos:** mapuches · `fortaleza` (Pukara)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/mapuches_fortaleza.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/mapuches_fortaleza_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A compact Mapuche frontier fort: one tall wooden lookout platform on poles behind a short curved section of sharpened log palisade on an earth bank. Mapuche architecture of southern Chile: oval ruka houses of wooden poles and woven branches with a thick rounded roof of golden grass thatch reaching almost to the ground, one low doorway; rough unworked wooden pole fences. No stone masonry, no roof tiles, no gable roofs of planks, no crenellations, no windows. Team-color details, large and clearly visible from above: cloth pennants on two lances on the lookout platform, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `mapuches_fortaleza` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.2})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (14.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/mapuches_lof`

- **Usos:** mapuches · `lof` (Lof)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/mapuches_lof.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58/mapuches_lof_rojo_7.png` (semilla 7)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A Mapuche family settlement: three large oval thatched houses close together around a small yard, joined by a low wooden pole fence. Team-color details, large and clearly visible from above: large woolen blankets draped over a pole rail in front of the door and long cloth pennants on two tall cane lances, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building as a 3D model reference: three-quarter view from slightly above, the whole building visible and centered, isolated on a plain flat light grey background. No ground, no terrain, no grass, no hill, no water, no trees, no people, no animals, no cast shadow. Only this one building: no other houses, huts or sheds around it. Mapuche architecture of southern Chile: oval houses with thick rounded roofs of golden grass thatch reaching almost to the ground, walls of wooden poles and woven branches, rough wooden pole fences.
- **Receta:** `data/gen3d_piezas.json` → `mapuches_lof_rojo` (Hunyuan hy-mini-turbo, 6000 caras, textura 1024 px; máscara {"tono": 18, "faja": 0.2})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (18.7 %)
- **Debilidades:** reemplazado en el juego por recinto/mapuches_lof_kit (proceso/118): dos rukas chicas iguales, sin masa central
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/mapuches_lof_kit (proceso/118): dos rukas chicas iguales, sin masa central

### `local/mapuches_mercado`

- **Usos:** mapuches · `mercado` (Mercado)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/mapuches_mercado.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/mapuches_mercado_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long open-sided shelter on wooden posts with a thick grass thatch gable roof, woven ponchos, cattle hides and clay jars on a low bench underneath. Mapuche architecture of southern Chile: oval ruka houses of wooden poles and woven branches with a thick rounded roof of golden grass thatch reaching almost to the ground, one low doorway; rough unworked wooden pole fences. No stone masonry, no roof tiles, no gable roofs of planks, no crenellations, no windows. Team-color details, large and clearly visible from above: the folded woven ponchos, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `mapuches_mercado` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.2})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (14.9 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/mapuches_rewe_lonko`

- **Usos:** mapuches · `rewe_lonko` (Nguillatuwe del rewe)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/mapuches_rewe_lonko.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/mapuches_rewe_lonko_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. The largest oval ruka of the valley, long and tall, with a thick grass thatch roof reaching the ground and two low doorways. Mapuche architecture of southern Chile: oval ruka houses of wooden poles and woven branches with a thick rounded roof of golden grass thatch reaching almost to the ground, one low doorway; rough unworked wooden pole fences. No stone masonry, no roof tiles, no gable roofs of planks, no crenellations, no windows. Natural tones only, no red anywhere. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `mapuches_rewe_lonko` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.2})
- **Color del equipo:** sin color (sagrado): solo el estandarte del juego
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/mapuches_rewe_monte`

- **Usos:** mapuches · `rewe_monte` (Pewenal)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/mapuches_rewe_monte.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/mapuches_rewe_monte_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Three tall araucaria trees with straight bare grey trunks and flat dark green umbrella-shaped crowns only at the very top, a small oval ruka between the trunks. Mapuche architecture of southern Chile: oval ruka houses of wooden poles and woven branches with a thick rounded roof of golden grass thatch reaching almost to the ground, one low doorway; rough unworked wooden pole fences. No stone masonry, no roof tiles, no gable roofs of planks, no crenellations, no windows. Team-color details, large and clearly visible from above: woolen blankets draped over the baskets, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `mapuches_rewe_monte` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.2})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (27.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/palmares_almacen_alimento`

- **Usos:** palmares · `almacen_alimento` (Paiol)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_almacen_alimento.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_almacen_alimento_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A granary of wattle and palm thatch raised on wooden stilts with a ladder, ears of maize and sacks of manioc flour beside it. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_almacen_alimento` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (28.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/palmares_almacen_mina`

- **Usos:** palmares · `almacen_mina` (Olaria)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_almacen_mina.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_almacen_mina_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An open palm-thatched shed on posts with a dome-shaped clay kiln and rows of clay pots. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_almacen_mina` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (29.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/palmares_casa`

- **Usos:** palmares · `casa` (Casa de palha)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_casa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_casa_rojo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small rectangular house of wattle and daub with a steep palm-leaf thatch roof, one doorway. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_casa_rojo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (18.3 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/palmares_centro`

- **Usos:** palmares · `centro` (Cerca real)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_centro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_centro_rojo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A large house of wattle and daub with a long veranda on wooden posts and a very high palm-leaf thatch roof, the biggest house of the town. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_centro_rojo` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (21.8 %)
- **Debilidades:** reemplazado en el juego por recinto/palmares_centro_kit (proceso/118): la casa alta en la estacada se leía como fortaleza
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/palmares_centro_kit (proceso/118): la casa alta en la estacada se leía como fortaleza

### `local/palmares_cerca_real`

- **Usos:** palmares · `cerca_real` (Cerca real en anillos)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_cerca_real.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_cerca_real_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A tall gate made only of thick sharpened tree logs with a palm-thatched lookout above it, short sections of log palisade on both sides; no stone. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: cloth bands tied around the gate posts, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_cerca_real` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (28.6 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/palmares_cuartel`

- **Usos:** palmares · `cuartel` (Casa de guerra)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_cuartel_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long palm-thatched house with open sides on posts, spears and bows in racks and round woven shields on the posts. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_cuartel` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (8.7 %)
- **Debilidades:** reemplazado en el juego por recinto/palmares_cuartel_kit (proceso/118): en grises era una casa
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/palmares_cuartel_kit (proceso/118): en grises era una casa

### `local/palmares_ferraria`

- **Usos:** palmares · `ferraria` (Ferraria grande)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_ferraria.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_ferraria_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A large open forge shed with a palm-thatched roof on posts, a charcoal forge with bowl bellows and an iron anvil under it. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: cloth tied on the roof posts, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_ferraria` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (31.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/palmares_fortaleza`

- **Usos:** palmares · `fortaleza` (Baluarte da cerca)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_fortaleza.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_fortaleza_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A wooden stockade fort: a square palisade of thick sharpened logs with a log gate and a raised wooden fighting platform inside, a palm-thatched hut in the yard; no stone at all. Seen as a whole compound with its yard, wide and low, the buildings filling about two thirds of the yard. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: cloth bands tied around the tallest logs and a cloth pennant on the platform, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_fortaleza` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (6.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/palmares_guerra_zumbi`

- **Usos:** palmares · `guerra_zumbi` (Guerra de Zumbi)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_guerra_zumbi.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_guerra_zumbi_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A war house of wattle and daub with a high palm-thatched roof and a large wooden drum beside its door. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: cloth bands tied around the gate posts, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_guerra_zumbi` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (13.9 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/palmares_mercado`

- **Usos:** palmares · `mercado` (Mercado)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_mercado.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_mercado_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A market yard: two open palm-thatched shelters on posts facing each other across a swept yard, clay pots, palm baskets, manioc flour and iron tools on mats. Seen as a whole compound with its yard, wide and low, the buildings filling about two thirds of the yard. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: cloth laid under the goods, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_mercado` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (9.2 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/palmares_mocambo`

- **Usos:** palmares · `mocambo` (Mocambo)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_mocambo.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_mocambo_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Two small palm-thatched houses of wattle and daub joined by a shared veranda. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_mocambo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (16.1 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/palmares_mocambo_guerra`

- **Usos:** palmares · `mocambo_guerra` (Mocambo de guerra)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_mocambo_guerra.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_mocambo_guerra_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A tall lookout platform made only of wooden poles and lashed logs with a small palm-thatched roof on top, rows of sharpened stakes slanting out at its foot; no stone. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: cloth pennant on the lookout platform and cloth curtains in the hut doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_mocambo_guerra` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (30.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/palmares_pacto_cucau`

- **Usos:** palmares · `pacto_cucau` (Pacto de Cucaú)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_pacto_cucau.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_pacto_cucau_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Two rectangular palm-thatched houses of wattle and daub side by side in a straight row, a granary on stilts at the end. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_pacto_cucau` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (12.0 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/palmares_quilombo_central`

- **Usos:** palmares · `quilombo_central` (Macaco)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/palmares_quilombo_central.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/palmares_quilombo_central_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A large house of wattle and daub with a long veranda on wooden posts and a very high palm-leaf thatch roof, a council house. Architecture of the 17th-century quilombo of Palmares in northeastern Brazil: rectangular houses of wattle and daub (pau a pique) with steep roofs of palm-leaf thatch, palisades of sharpened logs. No stone masonry, no roof tiles, no crenellations, no baroque churches. Team-color details, large and clearly visible from above: a wide cloth band wrapped around the walls just under the thatch and cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `palmares_quilombo_central` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 18, "faja": 0.1, "cumbrera": 0.05})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (19.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/tawantinsuyu_almacen_madera_65b`

- **Usos:** tawantinsuyu · `almacen_madera` (Llant'a wasi)
- **Fuente:** pipeline_local (proceso 65)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_almacen_madera_65b.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_65/tawantinsuyu_almacen_madera_32.png` (semilla 32)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Inca firewood store of the Andes: a big square stack of split firewood logs, as deep as it is wide, with the round cut ends showing on the front and the side, resting on a low base of grey fieldstone, under a small low hip roof of thick bundled golden ichu straw thatch held by four rough wooden posts at the corners; the logs fill most of the picture and the roof only covers the top. No walls, no house, no crenellations, no tiles, no shingles, no chimney. Team-color details, large and clearly visible from above: a woven cloth band tied around the four posts just under the thatch, painted in one flat uniform pure bright red, the only red in the picture; everything else keeps its natural tones. One single building as a 3D model reference: three-quarter view from above at about 40 degrees, so the top, the front and one side are all visible and the depth reads clearly; the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/65-recintos-locales/piezas_65.json` → `tawantinsuyu_almacen_madera_65b` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.12, "cumbrera": 0.08})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (28.8 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/tawantinsuyu_almacen_mina`

- **Usos:** tawantinsuyu · `almacen_mina` (Qhuya wasi)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_almacen_mina.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_almacen_mina_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small fieldstone workshop with a steep ichu thatch roof beside a big stepped pile of large cut grey stone blocks, lumps of green copper ore at its foot. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: a wide woven cloth band wrapped around the walls just under the thatch and woven cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_almacen_mina` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/tawantinsuyu_campo_tiro`

- **Usos:** tawantinsuyu · `campo_tiro` (Warak'a kancha)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_campo_tiro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_campo_tiro_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small rectangular fieldstone shelter with a steep ichu thatch roof and an open front, slings hanging from a wooden pole beside it and a heap of round sling stones. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: braided slings and cloth hanging from the wooden pole rack, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_campo_tiro` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (22.7 %)
- **Debilidades:** reemplazado en el juego por recinto/tawantinsuyu_campo_tiro_kit (proceso/118): una choza chica sin patio
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/tawantinsuyu_campo_tiro_kit (proceso/118): una choza chica sin patio

### `local/tawantinsuyu_casa`

- **Usos:** tawantinsuyu · `casa` (Kancha)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_casa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_casa_rojo_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small rectangular one-room house of grey fieldstone with one trapezoidal doorway and two trapezoidal wall niches, a very steep gable roof of thick ichu straw thatch. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: a wide woven cloth band wrapped around the walls just under the thatch and woven cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_casa_rojo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (20.1 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/tawantinsuyu_centro`

- **Usos:** tawantinsuyu · `centro` (Llaqta)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_centro.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_centro_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A large Inca great hall (kallanka) of finely fitted stone blocks, long and tall, with a row of four tall trapezoidal doorways on its long side and a huge steep hipped roof of thick ichu straw thatch. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: a wide woven cloth band wrapped around the walls just under the thatch and woven cloth curtains in the doorways, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_centro` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (18.4 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/tawantinsuyu_cuartel`

- **Usos:** tawantinsuyu · `cuartel` (Kallanka)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_cuartel.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_cuartel_rojo_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A long rectangular barracks hall of grey fieldstone with five trapezoidal doorways along its long side and a steep gable roof of thick ichu straw thatch; long wooden spears lean against the wall. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: woven cloth curtains in every doorway and square cloth-covered shields hanging beside the doors, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_cuartel_rojo` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (17.5 %)
- **Debilidades:** reemplazado en el juego por recinto/tawantinsuyu_cuartel_kit (proceso/118): en grises era una casa
- **Rehacer en Meshy:** baja — reemplazado en el juego por recinto/tawantinsuyu_cuartel_kit (proceso/118): en grises era una casa

### `local/tawantinsuyu_qollqa`

- **Usos:** tawantinsuyu · `qollqa` (Qollqa)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_qollqa.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_qollqa_22.png` (semilla 22)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A row of three small round fieldstone storehouses with conical ichu straw thatch roofs, standing side by side on a low stone terrace, each with one small square opening. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: woven cloth curtains over the small openings, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_qollqa` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (10.3 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/tawantinsuyu_taller_tejido`

- **Usos:** tawantinsuyu · `taller_tejido` (Taller de tejido)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_taller_tejido.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_taller_tejido_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small square fieldstone house with a steep ichu thatch roof and an open trapezoidal doorway, a large upright wooden backstrap loom frame standing against its front wall. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: the half-woven cloth on the loom and the skeins of wool, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_taller_tejido` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (19.5 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

### `local/tawantinsuyu_torre`

- **Usos:** tawantinsuyu · `torre` (Pukara)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_torre.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_torre_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A small Inca lookout post: a square terraced platform of three stepped fieldstone levels with a stair, a small square fieldstone hut with a steep ichu thatch roof on the top level. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: a wide cloth band around the walls of the hut and a cloth pennant on a pole beside it, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_torre` (Hunyuan hy-mini-turbo, 4500 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (17.5 %)
- **Debilidades:** se parece a la fortaleza (terrazas escalonadas)
- **Rehacer en Meshy:** baja — se parece a la fortaleza (terrazas escalonadas)

### `local/tawantinsuyu_ushnu`

- **Usos:** tawantinsuyu · `ushnu` (Ushnu y plaza)
- **Fuente:** pipeline_local (proceso 58)
- **GLB:** `assets/generados/modelos/local/tawantinsuyu_ushnu.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_58_v2/tawantinsuyu_ushnu_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. An ushnu: a stepped square platform of three levels of finely fitted stone blocks with a central staircase and a low stone seat on top. Inca architecture: walls of grey fieldstone or finely fitted polygonal stone blocks, trapezoidal doorways and trapezoidal niches, steep roofs of thick bundled golden ichu straw thatch with visible thickness and ragged edges. No crenellations, no battlements, no round towers, no conical tower caps, no timber framing, no wooden shingles, no roof tiles, no chimneys, no windows with frames. Team-color details, large and clearly visible from above: a cloth band along the edge of each step level, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people.
- **Receta:** `data/gen3d_piezas.json` → `tawantinsuyu_ushnu` (Hunyuan hy-mini-turbo, 6000 caras, textura 2048 px, mezcla; máscara {"tono": 22, "faja": 0.15, "cumbrera": 0.1})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (18.1 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** media — edificio que define al pueblo (centro, hito o maravilla): ganaría con una malla limpia y textura nítida

### `local/tupies_mirador`

- **Usos:** tupies · `torre` (Torre)
- **Fuente:** pipeline_local (proceso 66)
- **GLB:** `assets/generados/modelos/local/tupies_mirador.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/edificios_66/tupies_mirador_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. A tall wooden lookout platform on four rough tree-trunk posts lashed with vines, a ladder of poles, a small platform with a low railing on top under a little roof of palm thatch. Tupi architecture of the Brazilian Atlantic coast forest: wooden posts, walls of palm thatch, roofs of palm leaves reaching almost to the ground. No stone, no tiles, no crenellations. Team-color details, large and clearly visible from above: a cloth band tied around the railing and a pennant on top, painted in one flat uniform pure bright red, the only red in the picture; roofs, walls, wood and stone keep their natural tones. One single building, three-quarter view from a low angle just above eye level, the whole building visible and centered, isolated on a plain flat light grey background, no ground, no grass, no terrain, no people, no cast shadow.
- **Receta:** `proceso/66-todo-en-3d-local/piezas_66.json` → `tupies_mirador` (Hunyuan hy-mini-turbo, 4000 caras, textura 2048 px, mezcla; máscara {"tono": 15, "faja": 0.12})
- **Color del equipo:** máscara roja (tools/mascara_equipo_3d.py --edificio) + equipo_3d.gdshader (24.7 %)
- **Debilidades:** Hunyuan desde una sola vista: el fondo del modelo lo inventa; Paint oscurece y suaviza la textura
- **Rehacer en Meshy:** baja — edificio chico o repetido; el modelo local se lee bien a la distancia de la cámara

## Recintos (armados por partes)

### `recinto/adal_casa_kit`

- **Usos:** adal · `casa` (Casa de patio)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.adal_casa_kit` — Casa de Harar hecha a mano en Blender (proceso/100, segunda tanda): piedra revocada en ocre claro, dos cuerpos de techo plano con pretil y vigas que asoman, puerta de tablas con el toldo del equipo.
- **Piezas:** `kit/harar_casa`
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** casa de Harar hecha a mano en Blender (proceso/100, segunda tanda): revoque ocre gastado, techo plano con pretil
- **Rehacer en Meshy:** baja — casa de Harar hecha a mano en Blender (proceso/100, segunda tanda): revoque ocre gastado, techo plano con pretil

### `recinto/adal_centro`

- **Usos:** adal · `centro` (Campamento del imán)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.adal_centro` — Campamento del imán: tiendas de pelo de cabra, la grande en el medio, caballos, lanzas con banderola y estandartes, cerco bajo de palos (la guerra se hacía desde campamentos móviles).
- **Piezas:** `local/adal_tienda`
- **Utilería (Recintos._prop):** caballo, estandarte, tienda
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/adal_deposito`

- **Usos:** adal · `deposito` (Depósito)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.adal_deposito` — Depósito: patio de piedra con una casa de techo plano, fardos, sacos, vasijas y piedras.
- **Piezas:** `local/adal_casa`
- **Utilería (Recintos._prop):** fardos, piedras, vasijas
- **Muros:** jugol
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/adal_fortaleza`

- **Usos:** adal · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.adal_fortaleza` — Fortaleza del Jugol: muro de piedra revocada con torres y la puerta torre del pipeline, casas de techo plano adentro.
- **Piezas:** `local/adal_casa`, `local/adal_torre`
- **Utilería (Recintos._prop):** canon, estandarte
- **Muros:** jugol
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/adal_hito_economia_kit`

- **Usos:** adal · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.adal_hito_economia_kit` — Hito de la abundancia (proceso/100, segunda tanda): barrio de Harar con casas de piedra revocada de techo plano hechas a mano (kit/harar_casa por reemplazo de local/adal_casa), el mercado y la mezquita encalada con su alminar (sagrada: sin color del equipo ni símbolos).
- **Piezas:** `kit/harar_mezquita`, `local/adal_casa`
- **Utilería (Recintos._prop):** fardos, puesto, vasijas
- **Muros:** jugol
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** barrio de Harar con la mezquita y las casas hechas a mano en Blender (proceso/100, segunda tanda)
- **Rehacer en Meshy:** baja — barrio de Harar con la mezquita y las casas hechas a mano en Blender (proceso/100, segunda tanda)

### `recinto/adal_hito_guerra`

- **Usos:** adal · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.adal_hito_guerra` — Hito de la guerra: el campamento del imán con mosqueteros y cañones otomanos (desde 1541), tiendas, caballos y estandartes.
- **Piezas:** `local/adal_cuartel`, `local/adal_tienda`
- **Utilería (Recintos._prop):** caballo, canon, estandarte, tienda
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/adal_maravilla_kit`

- **Usos:** adal · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.adal_maravilla_kit` — Harar (proceso/100, segunda tanda): el Jugol en anillo irregular con torres, la puerta torre, la mezquita encalada con su alminar al medio (sagrada: sin color del equipo ni símbolos) y el caserío de techos planos (kit/harar_casa) alrededor del mercado.
- **Piezas:** `kit/harar_mezquita`, `local/adal_casa`, `local/adal_torre`
- **Utilería (Recintos._prop):** puesto
- **Muros:** jugol
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** Harar con la mezquita y las casas hechas a mano en Blender (proceso/100, segunda tanda); el alminar es uno solo y cuadrado [verificar la forma del siglo XVI]
- **Rehacer en Meshy:** baja — Harar con la mezquita y las casas hechas a mano en Blender (proceso/100, segunda tanda); el alminar es uno solo y cuadrado [verificar la forma del siglo XVI]

### `recinto/adal_mercado`

- **Usos:** adal · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.adal_mercado` — Mercado de Harar: plaza con puestos de toldo, casas de piedra de techo plano, fardos, vasijas y caballos.
- **Piezas:** `local/adal_casa`
- **Utilería (Recintos._prop):** caballo, fardos, puesto, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/ayutthaya_fortaleza`

- **Usos:** ayutthaya · `fortaleza` (Pom)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.ayutthaya_fortaleza` — Pom: fuerte poligonal de ladrillo encalado con almenas en hoja (bai sema) y baluartes, el cuartel de la guardia, el polvorín y cañones.
- **Piezas:** `local/ayutthaya_almacen_mina`, `local/ayutthaya_casa`, `local/ayutthaya_cuartel`
- **Utilería (Recintos._prop):** canon, estandarte, piedras
- **Muros:** ladrillo_encalado
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** torres y puertas son cajas con color por vértice
- **Rehacer en Meshy:** media — torres y puertas son cajas con color por vértice

### `recinto/ayutthaya_fortaleza_rio_kit`

- **Usos:** ayutthaya · `fortaleza_rio` (Fortaleza de la isla)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.ayutthaya_fortaleza_rio_kit` — Fortaleza de la isla (proceso/100), armada con el kit de murallas: un pom de ladrillo encalado de seis lados con bai sema y seis baluartes, cañones, la orilla con dos barcas, el cuartel y el polvorín.
- **Piezas:** `local/ayutthaya_almacen_mina`, `local/ayutthaya_casa`, `local/ayutthaya_cuartel`
- **Utilería (Recintos._prop):** agua, canoa, canon, estandarte, piedras
- **Muros:** ladrillo_encalado
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** pom de seis lados armado con el kit de ladrillo encalado (proceso/100); el agua es una lámina, no toca el río del mapa
- **Rehacer en Meshy:** baja — pom de seis lados armado con el kit de ladrillo encalado (proceso/100); el agua es una lámina, no toca el río del mapa

### `recinto/ayutthaya_torre_kit`

- **Usos:** ayutthaya · `torre` (Fortín de río)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.ayutthaya_torre_kit` — Torre de Ayutthaya (proceso/100, segunda tanda): la torre de ladrillo encalado del kit con bai sema, revoque gastado y paños del equipo, sobre un zócalo, con el pabellón de vigía de madera y techo de teja oscura en dos tramos. Reemplaza al recinto chico del pipeline que no daba el encalado.
- **Piezas:** `kit/pom_torre`
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** torre de ladrillo encalado del kit con pabellón de vigía hecha en Blender (proceso/100, segunda tanda); sigue alta y angosta para la huella
- **Rehacer en Meshy:** baja — torre de ladrillo encalado del kit con pabellón de vigía hecha en Blender (proceso/100, segunda tanda); sigue alta y angosta para la huella

### `recinto/birmanos_casa_kit`

- **Usos:** birmanos · `casa` (Ein)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_casa_kit` — Casa birmana sobre pilotes hecha a mano en Blender (proceso/100, segunda tanda): postes de teca, piso de tablas con galería, paredes de esterilla de caña, techo de paja pardo a dos aguas (el de antes salió azul oscuro y se confundía con el equipo azul) y el toldo del equipo.
- **Piezas:** `kit/birmana_casa`
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** casa sobre pilotes hecha a mano en Blender (proceso/100, segunda tanda), techo de paja pardo; las esterillas son planos sin tejido en relieve
- **Rehacer en Meshy:** baja — casa sobre pilotes hecha a mano en Blender (proceso/100, segunda tanda), techo de paja pardo; las esterillas son planos sin tejido en relieve

### `recinto/birmanos_centro`

- **Usos:** birmanos · `centro` (Myo)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_centro` — Myo: plaza amurallada de ladrillo con la sala de audiencias de teca bajo el pyatthat (pipeline local), casas sobre pilotes y una zedi chica en el patio (sagrada: sin color).
- **Piezas:** `local/birmanos_casa`, `local/birmanos_pyatthat`, `local/birmanos_zedi`
- **Utilería (Recintos._prop):** estandarte, fardos
- **Muros:** ladrillo_birmano
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/birmanos_deposito`

- **Usos:** birmanos · `deposito` (Depósito)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_deposito` — Depósito: galpón de teca sobre pilotes con fardos de arroz, vasijas y leña.
- **Piezas:** `local/birmanos_casa`
- **Utilería (Recintos._prop):** fardos, pila_lena, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/birmanos_fortaleza`

- **Usos:** birmanos · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_fortaleza` — Fortaleza: muro de ladrillo con almenas y torres, el cuartel de teca, una casa y cañones.
- **Piezas:** `local/birmanos_casa`, `local/birmanos_cuartel`
- **Utilería (Recintos._prop):** canon, estandarte
- **Muros:** ladrillo_birmano
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/birmanos_hito_economia`

- **Usos:** birmanos · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_hito_economia` — Kyaung: el monasterio de teca (pipeline local) en su cerco, con un patio barrido. Sagrado: sin faja, sin paños y la pieza sin color; queda solo el estandarte del juego.
- **Piezas:** `local/birmanos_kyaung`
- **Utilería (Recintos._prop):** canelo
- **Muros:** palos
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/birmanos_hito_guerra`

- **Usos:** birmanos · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_hito_guerra` — Zedi de la victoria: los reyes levantaban estupas en memoria de sus campañas. La zedi blanca y dorada sobre una terraza de ladrillo. Sagrada: sin faja ni paños.
- **Piezas:** `local/birmanos_zedi`
- **Muros:** ladrillo_birmano
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/birmanos_maravilla`

- **Usos:** birmanos · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_maravilla` — Ciudad real: muro de ladrillo con torres, el palacio bajo el pyatthat, el kyaung y la zedi (sagrados: sin color) y casas sobre pilotes.
- **Piezas:** `local/birmanos_casa`, `local/birmanos_kyaung`, `local/birmanos_pyatthat`, `local/birmanos_zedi`
- **Utilería (Recintos._prop):** estandarte
- **Muros:** ladrillo_birmano
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/birmanos_mercado`

- **Usos:** birmanos · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_mercado` — Mercado del Irrawaddy: puestos con toldo, casas de teca sobre pilotes, fardos y canoas.
- **Piezas:** `local/birmanos_casa`
- **Utilería (Recintos._prop):** canoa, fardos, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/birmanos_torre`

- **Usos:** birmanos · `torre` (Fuerte de troncos)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.birmanos_torre` — Fuerte de troncos (1765–1767): estacada cuadrada con atalayas, una casa de la guardia y un cañón.
- **Piezas:** `local/birmanos_casa`
- **Utilería (Recintos._prop):** canon
- **Muros:** empalizada
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/canaris_centro`

- **Usos:** canaris · `centro` (Guapondélig)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_centro` — Guapondélig: recinto cañari de pirca con casas redondas alrededor de una plaza, la casa grande del señor al fondo y una platea (planta circular cañari, distinta de la inca).
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** fogon, platea
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/canaris_cuartel`

- **Usos:** canaris · `cuartel` (Cuartel)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_cuartel` — Cuartel: patio de pirca con dos casas redondas, lanzas con banderola, fogón y leña.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** fogon, lanza, pila_lena
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/canaris_deposito`

- **Usos:** canaris · `deposito` (Depósito)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_deposito` — Depósito: depósitos redondos de piedra sobre una plataforma baja, con vasijas y fardos.
- **Piezas:** `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** fardos, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/canaris_fortaleza`

- **Usos:** canaris · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_fortaleza` — Pukara: tres anillos de pirca en terrazas sobre un cerro, casas redondas en cada terraza y depósitos; la puerta abajo.
- **Piezas:** `local/andes_casa_bahareque`, `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** estandarte, piedras
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/canaris_hito_economia`

- **Usos:** canaris · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_hito_economia` — Hito de la abundancia: plataforma de pirca con hileras de depósitos redondos, casas del cuidador y vasijas.
- **Piezas:** `local/andes_casa_bahareque`, `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** fardos, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/canaris_hito_guerra`

- **Usos:** canaris · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_hito_guerra` — Hito de la guerra: campamento de pirca con casas redondas, lanzas, estandartes y fogones.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** estandarte, fogon, lanza
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/canaris_maravilla`

- **Usos:** canaris · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_maravilla` — Tumipampa cañari: un gran recinto de pirca con muchas casas redondas y la casa del señor.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** estandarte, fogon, llama
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/canaris_mercado`

- **Usos:** canaris · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_mercado` — Plaza de intercambio: puestos de paja, llamas de carga, vasijas y dos casas redondas.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** fardos, llama, puesto, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/canaris_torre`

- **Usos:** canaris · `torre` (Torre)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.canaris_torre` — Puesto de altura: dos anillos de pirca en terraza con una casa redonda arriba y el estandarte.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** estandarte
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/caranquis_centro`

- **Usos:** caranquis · `centro` (Tola)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_centro` — Tola caranqui: montículo de tierra con la casa del señor encima (Cochasquí, Zuleta) y casas redondas al pie, con cerco de palos (Salomon, 1986).
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** estandarte, fogon, vasijas
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/caranquis_cuartel`

- **Usos:** caranquis · `cuartel` (Cuartel)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_cuartel` — Cuartel: patio de pirca con dos casas redondas, lanzas con banderola, fogón y leña.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** fogon, lanza, pila_lena
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/caranquis_deposito`

- **Usos:** caranquis · `deposito` (Depósito)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_deposito` — Depósito: depósitos redondos de piedra sobre una plataforma baja, con vasijas y fardos.
- **Piezas:** `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** fardos, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/caranquis_fortaleza`

- **Usos:** caranquis · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_fortaleza` — Pukara: tres anillos de pirca en terrazas sobre un cerro, casas redondas en cada terraza y depósitos; la puerta abajo.
- **Piezas:** `local/andes_casa_bahareque`, `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** estandarte, piedras
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/caranquis_hito_economia`

- **Usos:** caranquis · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_hito_economia` — Hito de la abundancia: plataforma de pirca con hileras de depósitos redondos, casas del cuidador y vasijas.
- **Piezas:** `local/andes_casa_bahareque`, `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** fardos, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/caranquis_hito_guerra`

- **Usos:** caranquis · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_hito_guerra` — Hito de la guerra: campamento de pirca con casas redondas, lanzas, estandartes y fogones.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** estandarte, fogon, lanza
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/caranquis_maravilla`

- **Usos:** caranquis · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_maravilla` — Cochasquí: la tola grande con la casa del señor y el templo, rodeada de casas redondas y un cerco de palos.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** estandarte, fogon, vasijas
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/caranquis_mercado`

- **Usos:** caranquis · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_mercado` — Plaza de intercambio: puestos de paja, llamas de carga, vasijas y dos casas redondas.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** fardos, llama, puesto, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/caranquis_torre`

- **Usos:** caranquis · `torre` (Fuerte de cresta)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.caranquis_torre` — Fuerte de cresta (Pambamarca, Connell y Gifford): dos anillos de pirca en terraza con una casa arriba y el estandarte.
- **Piezas:** `local/andes_casa_bahareque`
- **Utilería (Recintos._prop):** estandarte
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/castilla_centro`

- **Usos:** castilla · `centro` (Fuerte)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.castilla_centro` — Fuerte (castilla): muro con cuatro baluartes, cuerpo de guardia, capilla, almacén y casas; cañones y la bandera de la potencia (colores fijos; el color del equipo va en la faja y los paños de la puerta).
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, barriles, canon, capilla, casa_colonial
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/castilla_fortaleza`

- **Usos:** castilla · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.castilla_fortaleza` — Fortaleza abaluartada: muro alto con cuatro baluartes en punta, cuerpo de guardia, almacén de pólvora y cañones en las cortinas.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/castilla_hito_economia`

- **Usos:** castilla · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.castilla_hito_economia` — Hito de la abundancia: el engenho con la casa de moenda, la casa grande, la capilla chica, haces de caña y barriles.
- **Piezas:** `local/colonial_ingenio`
- **Utilería (Recintos._prop):** barriles, caballo, cana, capilla, casa_colonial
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/castilla_hito_guerra`

- **Usos:** castilla · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.castilla_hito_guerra` — Hito de la guerra: plaza de armas amurallada con el cuerpo de guardia, dos garitas, cañones, lanzas y estandartes.
- **Piezas:** `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon, estandarte, lanza
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/castilla_maravilla`

- **Usos:** castilla · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.castilla_maravilla` — Ciudad colonial: muro con baluartes, la plaza con la iglesia (sin realce: sin color y sin más altura), el cabildo, el almacén y casas en manzana, la fuente y la bandera.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, capilla, casa_colonial, fuente
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/castilla_mercado`

- **Usos:** castilla · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.castilla_mercado` — Plaza de mercado colonial: puestos con toldo del equipo, almacén y casas alrededor, barriles y fardos.
- **Piezas:** `local/colonial_almacen`
- **Utilería (Recintos._prop):** bandera, barriles, casa_colonial, fardos, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/chankas_centro`

- **Usos:** chankas · `centro` (Aldea de la cumbre)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_centro` — Aldea de la cumbre chanka: casas redondas de piedra en lo alto de un cerro, con una pirca en anillo; sin capital única (Bauer, Kellett y Aráoz, 2010).
- **Piezas:** `local/andes_casa_piedra`
- **Utilería (Recintos._prop):** estandarte, fogon, llama
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/chankas_cuartel`

- **Usos:** chankas · `cuartel` (Cuartel)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_cuartel` — Cuartel: patio de pirca con dos casas redondas, lanzas con banderola, fogón y leña.
- **Piezas:** `local/andes_casa_piedra`
- **Utilería (Recintos._prop):** fogon, lanza, pila_lena
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/chankas_deposito`

- **Usos:** chankas · `deposito` (Depósito)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_deposito` — Depósito: depósitos redondos de piedra sobre una plataforma baja, con vasijas y fardos.
- **Piezas:** `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** fardos, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/chankas_fortaleza`

- **Usos:** chankas · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_fortaleza` — Pukara: tres anillos de pirca en terrazas sobre un cerro, casas redondas en cada terraza y depósitos; la puerta abajo.
- **Piezas:** `local/andes_casa_piedra`, `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** estandarte, piedras
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/chankas_hito_economia`

- **Usos:** chankas · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_hito_economia` — Hito de la abundancia: plataforma de pirca con hileras de depósitos redondos, casas del cuidador y vasijas.
- **Piezas:** `local/andes_casa_piedra`, `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** fardos, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/chankas_hito_guerra`

- **Usos:** chankas · `hito_guerra` (Imagen de Uscovilca)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_hito_guerra` — Imagen de Uscovilca (Betanzos, 1551): la huaca del fundador, que los chankas llevaban a la guerra, sobre una platea, rodeada de lanzas y estandartes. La huaca es sagrada: va sin color; el color del equipo queda en las lanzas y el muro.
- **Piezas:** `local/andes_casa_piedra`, `local/neutral_huanca`
- **Utilería (Recintos._prop):** estandarte, lanza, platea
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/chankas_maravilla`

- **Usos:** chankas · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_maravilla` — La cumbre de los chankas: un cerro con dos anillos de pirca y muchas casas redondas de piedra.
- **Piezas:** `local/andes_casa_piedra`
- **Utilería (Recintos._prop):** estandarte, fogon, llama
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/chankas_mercado`

- **Usos:** chankas · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_mercado` — Plaza de intercambio: puestos de paja, llamas de carga, vasijas y dos casas redondas.
- **Piezas:** `local/andes_casa_piedra`
- **Utilería (Recintos._prop):** fardos, llama, puesto, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/chankas_torre`

- **Usos:** chankas · `torre` (Torre)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.chankas_torre` — Puesto de altura: dos anillos de pirca en terraza con una casa redonda arriba y el estandarte.
- **Piezas:** `local/andes_casa_piedra`
- **Utilería (Recintos._prop):** estandarte
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/colonial_almacen_kit`

- **Usos:** invasores · `deposito` (Depósito); castilla · `deposito` (Depósito); portugal · `deposito` (Depósito); holanda · `deposito` (Depósito); francia · `deposito` (Depósito); paulistas · `deposito` (Depósito)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.colonial_almacen_kit` — Almacén colonial hecho a mano en Blender (proceso/100): adobe encalado gastado, techo de teja de canal y cobija, portón abierto con cajones y bolsas y el paño del equipo arriba.
- **Piezas:** `kit/colonial_almacen`
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** almacén hecho a mano en Blender (proceso/100); el portón abierto deja ver un fondo oscuro plano
- **Rehacer en Meshy:** baja — almacén hecho a mano en Blender (proceso/100); el portón abierto deja ver un fondo oscuro plano

### `recinto/colonial_casa_castilla`

- **Usos:** castilla · `casa` (Casa)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.colonial_casa_castilla` — Casa colonial encalada (castilla): paredes de adobe encalado, techo de teja parda a dos aguas y un toldo del color del equipo sobre la puerta. Procedural: el pipeline no dio las paredes blancas.
- **Utilería (Recintos._prop):** casa_colonial
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial): adobe bajo el revoque, teja de canal y cobija, reja y toldo del equipo
- **Rehacer en Meshy:** baja — casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial): adobe bajo el revoque, teja de canal y cobija, reja y toldo del equipo

### `recinto/colonial_casa_francia`

- **Usos:** francia · `casa` (Casa)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.colonial_casa_francia` — Casa colonial encalada (francia): paredes de adobe encalado, techo de teja parda a dos aguas y un toldo del color del equipo sobre la puerta. Procedural: el pipeline no dio las paredes blancas.
- **Utilería (Recintos._prop):** casa_colonial
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial)
- **Rehacer en Meshy:** baja — casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial)

### `recinto/colonial_casa_invasores`

- **Usos:** invasores · `casa` (Casa)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.colonial_casa_invasores` — Casa colonial encalada (invasores): paredes de adobe encalado, techo de teja parda a dos aguas y un toldo del color del equipo sobre la puerta. Procedural: el pipeline no dio las paredes blancas.
- **Utilería (Recintos._prop):** casa_colonial
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial)
- **Rehacer en Meshy:** baja — casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial)

### `recinto/colonial_casa_portugal`

- **Usos:** portugal · `casa` (Casa)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.colonial_casa_portugal` — Casa colonial encalada (portugal): paredes de adobe encalado, techo de teja parda a dos aguas y un toldo del color del equipo sobre la puerta. Procedural: el pipeline no dio las paredes blancas.
- **Utilería (Recintos._prop):** casa_colonial
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial)
- **Rehacer en Meshy:** baja — casa encalada hecha a mano en Blender (proceso/100, prop casa_colonial)

### `recinto/etiopia_centro_gondar_kit`

- **Usos:** etiopia · `centro` (Centro (edad 4))
- **Fuente:** recinto (proceso 116)
- **Receta:** `data/arte_recintos.json → recintos.etiopia_centro_gondar_kit` — Centro etíope de la edad IV, la corte en Gondar (proceso/116): hecho a mano en Blender con la gramática del centro (docs/diseno/33 §3.2): la sala de piedra parda de dos pisos con balcón de madera y cúpula encalada baja, dos tukul bajos y simétricos, la plaza delantera con el fogón y el mástil alto con el estandarte del equipo atrás al centro. Sin anillo ni almenas: un anillo se lee como fortaleza. Reemplaza a la caja blanca con cúpulas.
- **Piezas:** `kit/etiopia_centro`
- **Utilería (Recintos._prop):** fardos, pila_lena, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** centro etíope de la edad IV hecho a mano en Blender (proceso/116) con la gramática del centro: sala de dos pisos con cúpula baja, dos tukul, fogón y mástil con el estandarte; reemplaza a la caja blanca con cúpulas
- **Rehacer en Meshy:** baja — centro etíope de la edad IV hecho a mano en Blender (proceso/116) con la gramática del centro: sala de dos pisos con cúpula baja, dos tukul, fogón y mástil con el estandarte; reemplaza a la caja blanca con cúpulas

### `recinto/etiopia_fortaleza`

- **Usos:** etiopia · `fortaleza` (Fortaleza de amba)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.etiopia_fortaleza` — Fortaleza de amba: muro en anillo de piedra parda con torres redondas, gojjo bet y la torre del señor en el patio.
- **Piezas:** `local/etiopia_almacen_alimento`, `local/etiopia_casa`, `local/etiopia_torre`
- **Utilería (Recintos._prop):** fardos, fogon, lanza
- **Muros:** pirca_parda
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/etiopia_gult`

- **Usos:** etiopia · `gult` (Gult)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.etiopia_gult` — Gult (derecho de tributo): un campo de tef en surcos con el gojjo bet del que cobra, cerco bajo de palos, sacos de grano y el estandarte del equipo en la entrada.
- **Piezas:** `local/etiopia_casa`
- **Utilería (Recintos._prop):** estandarte, fardos, surcos
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/etiopia_maravilla_kit`

- **Usos:** etiopia · `maravilla` (Fasil Gəbbi)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.etiopia_maravilla_kit` — Fasil Gəbbi (proceso/100, segunda tanda): el castillo de Fasilädäs hecho a mano en Blender (dos pisos de piedra parda, torres redondas con cúpula, la torre cuadrada alta, almenas de la edad de Gondar, ventanas en arco, escalera de afuera, toldos y gallardete del equipo) dentro del muro del recinto con el kit de la amba. Sin las iglesias del recinto.
- **Piezas:** `kit/fasil`
- **Utilería (Recintos._prop):** caballo, fardos, tienda
- **Muros:** pirca_parda
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** castillo de Fasilädäs hecho a mano en Blender dentro del muro del kit (proceso/100, segunda tanda); falta el castillo de Iyasu I y los balcones de madera
- **Rehacer en Meshy:** baja — castillo de Fasilädäs hecho a mano en Blender dentro del muro del kit (proceso/100, segunda tanda); falta el castillo de Iyasu I y los balcones de madera

### `recinto/etiopia_remonta`

- **Usos:** etiopia · `remonta` (Remonta)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.etiopia_remonta` — Remonta: corral de piedra parda con el establo (färäs bet) al fondo, caballos, forraje y bebedero.
- **Piezas:** `local/etiopia_casa`, `local/etiopia_establo`
- **Utilería (Recintos._prop):** abrevadero, caballo, fardos
- **Muros:** pirca_parda_baja
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/francia_centro`

- **Usos:** francia · `centro` (Fuerte)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.francia_centro` — Fuerte (francia): muro con cuatro baluartes, cuerpo de guardia, capilla, almacén y casas; cañones y la bandera de la potencia (colores fijos; el color del equipo va en la faja y los paños de la puerta).
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, barriles, canon, capilla, casa_colonial
- **Muros:** sillar_gris
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/francia_fortaleza`

- **Usos:** francia · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.francia_fortaleza` — Fortaleza abaluartada: muro alto con cuatro baluartes en punta, cuerpo de guardia, almacén de pólvora y cañones en las cortinas.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon
- **Muros:** sillar_gris
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/francia_hito_economia`

- **Usos:** francia · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.francia_hito_economia` — Hito de la abundancia: el engenho con la casa de moenda, la casa grande, la capilla chica, haces de caña y barriles.
- **Piezas:** `local/colonial_ingenio`
- **Utilería (Recintos._prop):** barriles, caballo, cana, capilla, casa_colonial
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/francia_hito_guerra`

- **Usos:** francia · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.francia_hito_guerra` — Hito de la guerra: plaza de armas amurallada con el cuerpo de guardia, dos garitas, cañones, lanzas y estandartes.
- **Piezas:** `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon, estandarte, lanza
- **Muros:** sillar_gris
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/francia_maravilla`

- **Usos:** francia · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.francia_maravilla` — Ciudad colonial: muro con baluartes, la plaza con la iglesia (sin realce: sin color y sin más altura), el cabildo, el almacén y casas en manzana, la fuente y la bandera.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, capilla, casa_colonial, fuente
- **Muros:** sillar_gris
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/francia_mercado`

- **Usos:** francia · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.francia_mercado` — Plaza de mercado colonial: puestos con toldo del equipo, almacén y casas alrededor, barriles y fardos.
- **Piezas:** `local/colonial_almacen`
- **Utilería (Recintos._prop):** bandera, barriles, casa_colonial, fardos, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/guaranies_fortaleza`

- **Usos:** guaranies · `fortaleza` (Trinchera de tacuara)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.guaranies_fortaleza` — Trinchera de tacuara: doble empalizada con foso y estrepes alrededor de un patio con dos óga y la casa de guerra.
- **Piezas:** `local/guaranies_casa`, `local/guaranies_cuartel`
- **Utilería (Recintos._prop):** fogon, pila_lena, vasijas
- **Muros:** empalizada_foso, tacuara
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/holanda_centro`

- **Usos:** holanda · `centro` (Fuerte)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.holanda_centro` — Fuerte (holanda): muro con cuatro baluartes, cuerpo de guardia, capilla, almacén y casas; cañones y la bandera de la potencia (colores fijos; el color del equipo va en la faja y los paños de la puerta).
- **Piezas:** `local/colonial_almacen`, `local/colonial_casa_ladrillo`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, barriles, canon, capilla
- **Muros:** ladrillo_holandes
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/holanda_fortaleza`

- **Usos:** holanda · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.holanda_fortaleza` — Fortaleza abaluartada: muro alto con cuatro baluartes en punta, cuerpo de guardia, almacén de pólvora y cañones en las cortinas.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon
- **Muros:** ladrillo_holandes
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/holanda_hito_economia`

- **Usos:** holanda · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.holanda_hito_economia` — Hito de la abundancia: el engenho con la casa de moenda, la casa grande, la capilla chica, haces de caña y barriles.
- **Piezas:** `local/colonial_casa_ladrillo`, `local/colonial_ingenio`
- **Utilería (Recintos._prop):** barriles, caballo, cana, capilla
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/holanda_hito_guerra`

- **Usos:** holanda · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.holanda_hito_guerra` — Hito de la guerra: plaza de armas amurallada con el cuerpo de guardia, dos garitas, cañones, lanzas y estandartes.
- **Piezas:** `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon, estandarte, lanza
- **Muros:** ladrillo_holandes
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/holanda_maravilla`

- **Usos:** holanda · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.holanda_maravilla` — Ciudad colonial: muro con baluartes, la plaza con la iglesia (sin realce: sin color y sin más altura), el cabildo, el almacén y casas en manzana, la fuente y la bandera.
- **Piezas:** `local/colonial_almacen`, `local/colonial_casa_ladrillo`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, capilla, fuente
- **Muros:** ladrillo_holandes
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/holanda_mercado`

- **Usos:** holanda · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.holanda_mercado` — Plaza de mercado colonial: puestos con toldo del equipo, almacén y casas alrededor, barriles y fardos.
- **Piezas:** `local/colonial_almacen`, `local/colonial_casa_ladrillo`
- **Utilería (Recintos._prop):** bandera, barriles, fardos, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/invasores_centro`

- **Usos:** invasores · `centro` (Fuerte)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.invasores_centro` — Fuerte (invasores): muro con cuatro baluartes, cuerpo de guardia, capilla, almacén y casas; cañones y la bandera de la potencia (colores fijos; el color del equipo va en la faja y los paños de la puerta).
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, barriles, canon, capilla, casa_colonial
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/invasores_fortaleza`

- **Usos:** invasores · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.invasores_fortaleza` — Fortaleza abaluartada: muro alto con cuatro baluartes en punta, cuerpo de guardia, almacén de pólvora y cañones en las cortinas.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/invasores_hito_economia`

- **Usos:** invasores · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.invasores_hito_economia` — Hito de la abundancia: el engenho con la casa de moenda, la casa grande, la capilla chica, haces de caña y barriles.
- **Piezas:** `local/colonial_ingenio`
- **Utilería (Recintos._prop):** barriles, caballo, cana, capilla, casa_colonial
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/invasores_hito_guerra`

- **Usos:** invasores · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.invasores_hito_guerra` — Hito de la guerra: plaza de armas amurallada con el cuerpo de guardia, dos garitas, cañones, lanzas y estandartes.
- **Piezas:** `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon, estandarte, lanza
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/invasores_maravilla`

- **Usos:** invasores · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.invasores_maravilla` — Ciudad colonial: muro con baluartes, la plaza con la iglesia (sin realce: sin color y sin más altura), el cabildo, el almacén y casas en manzana, la fuente y la bandera.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, capilla, casa_colonial, fuente
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/invasores_mercado`

- **Usos:** invasores · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.invasores_mercado` — Plaza de mercado colonial: puestos con toldo del equipo, almacén y casas alrededor, barriles y fardos.
- **Piezas:** `local/colonial_almacen`
- **Utilería (Recintos._prop):** bandera, barriles, casa_colonial, fardos, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/mapuches_corral`

- **Usos:** mapuches · `corral` (Corral)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.mapuches_corral` — Corral mapuche: cerco de palos sin labrar con caballos y ovejas, bebedero y forraje; paños del equipo en la tranquera.
- **Utilería (Recintos._prop):** abrevadero, caballo, estandarte, fardos, oveja
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/mapuches_kawellu_kit`

- **Usos:** mapuches · `rewe_caballeria` (Kawellu)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.mapuches_kawellu_kit` — Kawellu (proceso/100, segunda tanda): el corral grande de la caballada con su cerco de palos sin labrar y los paños del equipo en la tranquera, una ruka chica del cuidador, bebedero y forraje. Reemplaza al galpón bajo que quedaba chato en 4×4.
- **Piezas:** `local/mapuches_casa`
- **Utilería (Recintos._prop):** abrevadero, caballo, fardos
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** corral de la caballada armado con utilería del juego y la ruka del pipeline (proceso/100, segunda tanda)
- **Rehacer en Meshy:** baja — corral de la caballada armado con utilería del juego y la ruka del pipeline (proceso/100, segunda tanda)

### `recinto/mapuches_maravilla`

- **Usos:** mapuches · `maravilla` (El gran koyagtun)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.mapuches_maravilla` — El gran koyagtun: el campo grande de parlamento con seis rukas en ronda, bancos de troncos, el rewe y el canelo al centro y lanzas con banderolas de cada lof.
- **Piezas:** `local/mapuches_casa`
- **Utilería (Recintos._prop):** canelo, fogon, lanza, rewe, tronco
- **Muros:** palos
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** en 6×6 las rukas quedan chicas
- **Rehacer en Meshy:** media — en 6×6 las rukas quedan chicas

### `recinto/mapuches_parlamento`

- **Usos:** mapuches · `parlamento` (Parlamento)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.mapuches_parlamento` — Parlamento (koyagtun): un campo abierto con bancos de troncos alrededor del canelo, rukas al fondo y lanzas con banderolas; cerco bajo de palos.
- **Piezas:** `local/mapuches_casa`
- **Utilería (Recintos._prop):** canelo, fogon, lanza, rewe, tronco
- **Muros:** palos
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/mapuches_rewe_malon_kit`

- **Usos:** mapuches · `rewe_malon` (Malón del toqui)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.mapuches_rewe_malon_kit` — Malón del toqui (proceso/100, segunda tanda): la ruka grande del toqui hecha a mano en Blender (paja hasta el suelo, en hileras, puerta baja con alero), caballetes con las lanzas de colihue y sus banderolas del equipo, monturas, el fogón de afuera y la caballada. Sin rewe: el altar es sagrado y no va junto a las armas.
- **Piezas:** `kit/toqui_ruka`
- **Utilería (Recintos._prop):** caballo
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** ruka del toqui y caballetes de lanzas hechos a mano en Blender (proceso/100, segunda tanda); la paja es una superficie lisa con hileras, sin mechones
- **Rehacer en Meshy:** baja — ruka del toqui y caballetes de lanzas hechos a mano en Blender (proceso/100, segunda tanda); la paja es una superficie lisa con hileras, sin mechones

### `recinto/mapuches_weichan_kit`

- **Usos:** mapuches · `weichan` (Gran weichan)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.mapuches_weichan_kit` — Gran weichan (proceso/100, segunda tanda): el campo del alzamiento hecho a mano en Blender: ramada redonda de postes con techo cónico de paja, el ruedo de troncos alrededor del fogón y el anillo de lanzas de colihue clavadas con banderolas del equipo; la caballada afuera. Sin kultrun ni rewe (son de la machi y de la rogativa).
- **Piezas:** `kit/weichan`
- **Utilería (Recintos._prop):** caballo
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** ramada, ruedo y anillo de lanzas hechos a mano en Blender (proceso/100, segunda tanda)
- **Rehacer en Meshy:** baja — ramada, ruedo y anillo de lanzas hechos a mano en Blender (proceso/100, segunda tanda)

### `recinto/neutral_altura`

- **Usos:** neutral · `mercado_neutral_altura` (Feria)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.neutral_altura` — Feria de altura (mercado neutral, estilo altura): plaza con pirca baja, puestos de paja, llamas de carga, vasijas y una casa redonda de piedra. Sin color del equipo.
- **Piezas:** `local/andes_casa_piedra`
- **Utilería (Recintos._prop):** bandera, fardos, llama, puesto, vasijas
- **Muros:** pirca_parda_baja
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/neutral_feria`

- **Usos:** neutral · `mercado_neutral_feria` (Feria)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.neutral_feria` — Feria de nadie (mercado neutral, estilo feria): puestos en ronda con mercadería de colores, fardos, vasijas, barriles y un banderín ocre fijo. Sin color del equipo.
- **Utilería (Recintos._prop):** bandera, barriles, fardos, puesto, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/neutral_ingenio`

- **Usos:** neutral · `ingenio` (Ingenio (neutral))
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.neutral_ingenio` — Ingenio azucarero de la colonia (neutral, con guardia): la casa de moenda del pipeline local, la casa de purgar, haces de caña, barriles de melaza, bueyes y un cerco de palos. Sin color.
- **Piezas:** `local/colonial_ingenio`
- **Utilería (Recintos._prop):** barriles, caballo, cana, casa_colonial
- **Muros:** palos
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/neutral_lalibela_kit`

- **Usos:** neutral · `sitio_lalibela` (Lalibela)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.neutral_lalibela_kit` — Lalibela hecha a mano en Blender (proceso/100): la iglesia en cruz griega tallada en la toba con la cruz escalonada en el techo, ventanas en dos hileras, zócalo de tres escalones, y la roca alrededor que forma el foso (la iglesia queda al ras de la roca, como Bete Giyorgis). Sagrada: sin color del equipo.
- **Piezas:** `kit/lalibela`
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** Lalibela hecha a mano en Blender (proceso/100): la iglesia en cruz tallada con la roca y el foso; falta el pasaje de bajada en trinchera y las ventanas de arco de herradura
- **Rehacer en Meshy:** baja — Lalibela hecha a mano en Blender (proceso/100): la iglesia en cruz tallada con la roca y el foso; falta el pasaje de bajada en trinchera y las ventanas de arco de herradura

### `recinto/neutral_puerto`

- **Usos:** neutral · `mercado_neutral_puerto` (Feria)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.neutral_puerto` — Puerto de río (mercado neutral, estilo puerto): muelle de tablas sobre el agua al fondo, canoas, un almacén colonial, puestos y fardos. Sin color del equipo.
- **Piezas:** `local/colonial_almacen`
- **Utilería (Recintos._prop):** agua, bandera, barriles, canoa, fardos, muelle, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/neutral_sitio`

- **Usos:** neutral · `sitio_sagrado` (Sitio sagrado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.neutral_sitio` — Sitio sagrado del mapa: círculo de piedras paradas alrededor de una huanca (piedra sagrada del pipeline local) con ofrendas. Es de nadie y sagrado: sin color del equipo.
- **Piezas:** `local/neutral_huanca`
- **Utilería (Recintos._prop):** fogon, monolito, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/palmares_maravilla`

- **Usos:** palmares · `maravilla` (Cerca do Outeiro da Barriga)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.palmares_maravilla` — Cerca do Outeiro da Barriga: el cerro con tres anillos de estacada aguzada, casas de pau a pique en las laderas y la casa del rey arriba.
- **Piezas:** `local/palmares_almacen_alimento`, `local/palmares_casa`, `local/palmares_centro`
- **Utilería (Recintos._prop):** canelo, pila_lena
- **Muros:** empalizada, empalizada_foso
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/paulistas_centro`

- **Usos:** paulistas · `centro` (Arraial)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.paulistas_centro` — Arraial paulista: empalizada con casas de taipa de pilão, la capilla y el cuerpo de guardia.
- **Piezas:** `local/colonial_casa_taipa`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** barriles, capilla, estandarte, fogon
- **Muros:** empalizada
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/paulistas_fortaleza`

- **Usos:** paulistas · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.paulistas_fortaleza` — Fortaleza abaluartada: muro alto con cuatro baluartes en punta, cuerpo de guardia, almacén de pólvora y cañones en las cortinas.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** canon
- **Muros:** taipa
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/paulistas_hito_economia`

- **Usos:** paulistas · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.paulistas_hito_economia` — Hito de la abundancia: el engenho con la casa de moenda, la casa grande, la capilla chica, haces de caña y barriles.
- **Piezas:** `local/colonial_casa_taipa`, `local/colonial_ingenio`
- **Utilería (Recintos._prop):** barriles, caballo, cana, capilla
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/paulistas_hito_guerra`

- **Usos:** paulistas · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.paulistas_hito_guerra` — Hito de la guerra: plaza de armas amurallada con el cuerpo de guardia, dos garitas, cañones, lanzas y estandartes.
- **Piezas:** `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** canon, estandarte, lanza
- **Muros:** taipa
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/paulistas_maravilla`

- **Usos:** paulistas · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.paulistas_maravilla` — Ciudad colonial: muro con baluartes, la plaza con la iglesia (sin realce: sin color y sin más altura), el cabildo, el almacén y casas en manzana, la fuente y la bandera.
- **Piezas:** `local/colonial_almacen`, `local/colonial_casa_taipa`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** capilla, fuente
- **Muros:** taipa
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/paulistas_mercado`

- **Usos:** paulistas · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.paulistas_mercado` — Plaza de mercado colonial: puestos con toldo del equipo, almacén y casas alrededor, barriles y fardos.
- **Piezas:** `local/colonial_almacen`, `local/colonial_casa_taipa`
- **Utilería (Recintos._prop):** barriles, fardos, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/portugal_centro`

- **Usos:** portugal · `centro` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.portugal_centro` — Fuerte (portugal): muro con cuatro baluartes, cuerpo de guardia, capilla, almacén y casas; cañones y la bandera de la potencia (colores fijos; el color del equipo va en la faja y los paños de la puerta).
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, barriles, canon, capilla, casa_colonial
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/portugal_fortaleza`

- **Usos:** portugal · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.portugal_fortaleza` — Fortaleza abaluartada: muro alto con cuatro baluartes en punta, cuerpo de guardia, almacén de pólvora y cañones en las cortinas.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/portugal_hito_economia`

- **Usos:** portugal · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.portugal_hito_economia` — Hito de la abundancia: el engenho con la casa de moenda, la casa grande, la capilla chica, haces de caña y barriles.
- **Piezas:** `local/colonial_ingenio`
- **Utilería (Recintos._prop):** barriles, caballo, cana, capilla, casa_colonial
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/portugal_hito_guerra`

- **Usos:** portugal · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.portugal_hito_guerra` — Hito de la guerra: plaza de armas amurallada con el cuerpo de guardia, dos garitas, cañones, lanzas y estandartes.
- **Piezas:** `local/colonial_cuartel`, `local/colonial_garita`
- **Utilería (Recintos._prop):** bandera, canon, estandarte, lanza
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/portugal_maravilla`

- **Usos:** portugal · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.portugal_maravilla` — Ciudad colonial: muro con baluartes, la plaza con la iglesia (sin realce: sin color y sin más altura), el cabildo, el almacén y casas en manzana, la fuente y la bandera.
- **Piezas:** `local/colonial_almacen`, `local/colonial_cuartel`
- **Utilería (Recintos._prop):** bandera, capilla, casa_colonial, fuente
- **Muros:** revoque_colonial
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/portugal_mercado`

- **Usos:** portugal · `mercado` (Mercado)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.portugal_mercado` — Plaza de mercado colonial: puestos con toldo del equipo, almacén y casas alrededor, barriles y fardos.
- **Piezas:** `local/colonial_almacen`
- **Utilería (Recintos._prop):** bandera, barriles, casa_colonial, fardos, puesto
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/tawantinsuyu_aqllawasi`

- **Usos:** tawantinsuyu · `aqllawasi` (Aqllawasi)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_aqllawasi` — Casa de las escogidas: kancha rectangular de piedra fina con salas alrededor del patio; telares y vasijas.
- **Piezas:** `local/tawantinsuyu_casa`, `local/tawantinsuyu_kallanka`, `local/tawantinsuyu_taller_tejido`
- **Utilería (Recintos._prop):** telar, vasijas
- **Muros:** piedra_fina
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** kallanka hecha a mano en Blender (proceso/100, segunda tanda); el taller y la casa siguen siendo del pipeline
- **Rehacer en Meshy:** baja — kallanka hecha a mano en Blender (proceso/100, segunda tanda); el taller y la casa siguen siendo del pipeline

### `recinto/tawantinsuyu_fortaleza`

- **Usos:** tawantinsuyu · `fortaleza` (Hatun pukara)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_fortaleza` — Hatun pukara: muros en dientes como Saqsaywaman, una terraza adentro con la atalaya, casas y depósitos.
- **Piezas:** `local/tawantinsuyu_casa`, `local/tawantinsuyu_qollqa`, `local/tawantinsuyu_torre`
- **Utilería (Recintos._prop):** lanza, piedras
- **Muros:** pirca, pirca_terraza
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/tawantinsuyu_kallanka_real`

- **Usos:** tawantinsuyu · `kallanka_real` (Kallanka real)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_kallanka_real` — Kallanka real: un galpón muy largo de pirca y paja que da a una plaza con su ushnu, cerrada por una pirca baja.
- **Piezas:** `local/tawantinsuyu_kallanka`
- **Utilería (Recintos._prop):** estandarte, lanza, platea
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** la kallanka de adentro es la hecha a mano en Blender (proceso/100, segunda tanda; reemplazo de local/tawantinsuyu_kallanka): pirca, puertas trapezoidales, sin ventanas, ichu a dos aguas
- **Rehacer en Meshy:** baja — la kallanka de adentro es la hecha a mano en Blender (proceso/100, segunda tanda; reemplazo de local/tawantinsuyu_kallanka): pirca, puertas trapezoidales, sin ventanas, ichu a dos aguas

### `recinto/tawantinsuyu_maravilla_kit`

- **Usos:** tawantinsuyu · `maravilla` (Ollantaytambo)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_maravilla_kit` — Ollantaytambo hecho a mano en Blender (proceso/100, segunda tanda): cinco andenes de pirca con la escalera al medio, la portada trapezoidal, el muro de los seis monolitos de riolita rosada con las lajas entre ellos (sagrado: sin color), bloques sin terminar y dos salas de pirca con techo de ichu (cortinas del equipo). Ancho y bajo para la huella de 4×4, sin estirar.
- **Piezas:** `kit/ollantaytambo`
- **Utilería (Recintos._prop):** llama, vasijas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** Ollantaytambo hecho a mano en Blender (proceso/100, segunda tanda): andenes, escalera, portada, los seis monolitos y salas de ichu; ancho y bajo para 4×4. Falta el pueblo de abajo (las kancha del llano) y los depósitos del cerro
- **Rehacer en Meshy:** baja — Ollantaytambo hecho a mano en Blender (proceso/100, segunda tanda): andenes, escalera, portada, los seis monolitos y salas de ichu; ancho y bajo para 4×4. Falta el pueblo de abajo (las kancha del llano) y los depósitos del cerro

### `recinto/tawantinsuyu_mercado`

- **Usos:** tawantinsuyu · `mercado` (Mercado)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_mercado` — Plaza de intercambio (qhatu): suelo apisonado con puestos de paja, telas y vasijas, llamas de carga y un depósito al fondo. Sin muro.
- **Piezas:** `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** fardos, llama, puesto, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/tawantinsuyu_pukara_mayor`

- **Usos:** tawantinsuyu · `pukara_mayor` (Pukara de frontera)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_pukara_mayor` — Pukara de frontera: tres anillos de pirca en terrazas sobre el cerro, casas y depósitos en las terrazas.
- **Piezas:** `local/tawantinsuyu_casa`, `local/tawantinsuyu_qollqa`
- **Utilería (Recintos._prop):** estandarte, piedras
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/tawantinsuyu_qorikancha_kit`

- **Usos:** tawantinsuyu · `qorikancha` (Qorikancha)
- **Fuente:** recinto (proceso 100)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_qorikancha_kit` — Templo del Sol: muro curvo de piedra fina con la faja de oro, recintos de culto alrededor de un patio enlosado con su pila. Sagrado: sin color del equipo (solo el estandarte del juego). Proceso 100: el muro en D es de piedra ajustada poligonal (kit «fina») y la sala del fondo, la kancha_sala hecha a mano (sin ventanas, puertas y hornacinas trapezoidales, techo de ichu).
- **Piezas:** `kit/kancha_sala`, `local/tawantinsuyu_casa`
- **Utilería (Recintos._prop):** fuente, vasijas
- **Muros:** piedra_fina_oro
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** muro de piedra ajustada poligonal del kit y sala del fondo hecha a mano (proceso/100); las dos casas de adentro siguen siendo las del pipeline
- **Rehacer en Meshy:** baja — muro de piedra ajustada poligonal del kit y sala del fondo hecha a mano (proceso/100); las dos casas de adentro siguen siendo las del pipeline

### `recinto/tawantinsuyu_vilcabamba`

- **Usos:** tawantinsuyu · `vilcabamba` (Espíritu Pampa)
- **Fuente:** recinto (proceso 65)
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_vilcabamba` — Espíritu Pampa: conjunto de casas de pirca con paja dentro de un muro irregular, en la selva; depósitos y fogones.
- **Piezas:** `local/tawantinsuyu_casa`, `local/tawantinsuyu_qollqa`, `local/tawantinsuyu_taller_tejido`
- **Utilería (Recintos._prop):** canelo, fogon, vasijas
- **Muros:** pirca
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** muros, torres y puertas del kit de murallas de Blender (proceso/100); las piezas de adentro siguen siendo modelos del pipeline más chicos
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/trampa_fojo`

- **Usos:** palmares · `hoyo` (Fojo con estrepes)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.trampa_fojo` — Fojo con estrepes (Palmares, 1×1): pozo con estrepes de madera tapado con ramas.
- **Utilería (Recintos._prop):** estacas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** baja — el recinto ya se arma por partes y sigue la huella; Meshy no daría el patio

### `recinto/trampa_hoyo`

- **Usos:** mapuches · `hoyo` (Hoyo con estacas)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.trampa_hoyo` — Hoyo con estacas (trampa mapuche, 1×1): pozo oscuro con puntas que asoman.
- **Utilería (Recintos._prop):** estacas
- **Color del equipo:** sin faja ni paños (neutral o sagrado); piezas con su máscara salvo "equipo": false
- **Debilidades:** casi no se ve (a propósito: es una trampa)
- **Rehacer en Meshy:** baja — casi no se ve (a propósito: es una trampa)

### `recinto/tupies_centro`

- **Usos:** tupies · `centro` (Taba)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.tupies_centro` — Taba tupí: ocas (casas largas comunales) en ronda alrededor de la plaza, con doble empalizada (como las aldeias de São Paulo; Monteiro, 1994).
- **Piezas:** `local/guaranies_casa`
- **Utilería (Recintos._prop):** canelo, fogon, pila_lena, vasijas
- **Muros:** empalizada, tacuara
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/tupies_fortaleza`

- **Usos:** tupies · `fortaleza` (Fortaleza)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.tupies_fortaleza` — Caiçara: empalizada de troncos con foso y una segunda de tacuara, atalayas y ocas adentro (la misma obra que la trinchera guaraní: pueblos parientes).
- **Piezas:** `local/guaranies_casa`, `local/guaranies_cuartel`
- **Utilería (Recintos._prop):** fogon, pila_lena, vasijas
- **Muros:** empalizada_foso, tacuara
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/tupies_hito_economia`

- **Usos:** tupies · `hito_economia` (Hito de la abundancia)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.tupies_hito_economia` — Hito de la abundancia: roza de mandioca con ocas, fardos y canoas.
- **Piezas:** `local/guaranies_casa`
- **Utilería (Recintos._prop):** canoa, fardos, surcos, vasijas
- **Muros:** palos
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/tupies_hito_guerra`

- **Usos:** tupies · `hito_guerra` (Hito de la guerra)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.tupies_hito_guerra` — Hito de la guerra: campamento de la bandeira tupí con empalizada, mirador, ocas, lanzas y fogones.
- **Piezas:** `local/guaranies_casa`, `local/tupies_mirador`
- **Utilería (Recintos._prop):** estandarte, fogon, lanza
- **Muros:** empalizada
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/tupies_maravilla`

- **Usos:** tupies · `maravilla` (Maravilla)
- **Fuente:** recinto (proceso 66)
- **Receta:** `data/arte_recintos.json → recintos.tupies_maravilla` — Taba grande: ocho ocas en ronda alrededor de una plaza grande, con doble empalizada.
- **Piezas:** `local/guaranies_casa`
- **Utilería (Recintos._prop):** estandarte, fogon, vasijas
- **Muros:** empalizada_foso, tacuara
- **Color del equipo:** faja en el muro y paños de la puerta (Recintos._mat_equipo); piezas con su máscara
- **Debilidades:** las piezas de adentro son modelos del pipeline más chicos; muros, torres y puertas son mallas simples con color por vértice
- **Rehacer en Meshy:** media — conjunto grande y a la vista; Meshy daría piezas interiores propias (cada una por separado), el cerco queda procedural

### `recinto/ayutthaya_campo_tiro_kit`

- **Usos:** ayutthaya · `local/ayutthaya_campo_tiro` (reemplaza a local/ayutthaya_campo_tiro)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/ayutthaya_campo_tiro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.ayutthaya_campo_tiro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Campo de tiro de Ayutthaya: la sala abierta de pilares de teca con techo de teja oscura sobre un piso bajo encalado, atrás; el patio abierto adelante con las dianas.
- **Piezas:** `kit/ayutthaya_campo_tiro_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/ayutthaya_centro_kit`

- **Usos:** ayutthaya · `local/ayutthaya_centro` (reemplaza a local/ayutthaya_centro)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/ayutthaya_centro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.ayutthaya_centro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Centro de Ayutthaya como sala de audiencias: zócalo alto encalado con escalinata, sala de teca con galería de columnas encaladas y techo de teja oscura en dos tramos (sin chofa ni remates de templo), dos salas bajas y simétricas. Sin el muro encalado alrededor (se leía como fortaleza).
- **Piezas:** `kit/ayutthaya_centro_kit`
- **Utilería (Recintos._prop):** vasijas
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/etiopia_campo_tiro_kit`

- **Usos:** etiopia · `campo_tiro` (campo_tiro (nuevo de la etapa 2: listo, sin conectar))
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/etiopia_campo_tiro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.etiopia_campo_tiro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Campo de tiro etíope: cobertizo de piedra parda con techo de paja de un agua, abierto al frente; el patio con las dianas. Listo para la etapa 2 (data/arte_siluetas.json → nuevos): todavía no está en el juego.
- **Piezas:** `kit/etiopia_campo_tiro_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/etiopia_centro_sala_kit`

- **Usos:** etiopia · `recinto/etiopia_centro_gondar_kit` (reemplaza a recinto/etiopia_centro_gondar_kit)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/etiopia_centro_sala.glb`
- **Receta:** `data/arte_recintos.json → recintos.etiopia_centro_sala_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Centro etíope de la edad IV como sala central: la nave de piedra parda de dos pisos, larga y baja, con el cuerpo de la entrada adelantado, la cúpula encalada baja y ancha, el balcón de las audiencias y dos tukul bajos y simétricos que enmarcan la plaza. Reemplaza a la torre de proceso/116, que se leía como torre. El mástil y el fogón son la señal común.
- **Piezas:** `kit/etiopia_centro_sala`
- **Utilería (Recintos._prop):** fardos, vasijas
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/etiopia_cuartel_kit`

- **Usos:** etiopia · `local/etiopia_cuartel` (reemplaza a local/etiopia_cuartel)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/etiopia_cuartel_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.etiopia_cuartel_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Cuartel etíope: la casa larga rectangular de piedra parda de los chewa (las casas son redondas: tukul), techo de paja a dos aguas y un alero de postes, atrás; el patio adelante con el armero.
- **Piezas:** `kit/etiopia_cuartel_kit`
- **Utilería (Recintos._prop):** fardos
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/guaranies_campo_tiro_kit`

- **Usos:** guaranies · `local/guaranies_campo_tiro` (reemplaza a local/guaranies_campo_tiro)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/guaranies_campo_tiro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.guaranies_campo_tiro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Campo de tiro guaraní: la ramada abierta de tacuara y palma, larga y baja, atrás; el patio abierto adelante con las dianas.
- **Piezas:** `kit/guaranies_campo_tiro_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/guaranies_establo_kit`

- **Usos:** guaranies · `establo` (establo (nuevo de la etapa 2: listo, sin conectar))
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/guaranies_establo_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.guaranies_establo_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Establo guaraní (si la etapa 2 lo pide para la rama de la misión, C-155 a): cobertizo bajo de palma sobre postes de tacuara; el cerco y el bebedero adelante (la señal común). Listo para la etapa 2 (data/arte_siluetas.json → nuevos): todavía no está en el juego.
- **Piezas:** `kit/guaranies_establo_kit`
- **Utilería (Recintos._prop):** caballo
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/mapuches_campo_tiro_kit`

- **Usos:** mapuches · `campo_tiro` (campo_tiro (nuevo de la etapa 2: listo, sin conectar))
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/mapuches_campo_tiro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.mapuches_campo_tiro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Campo de tiro mapuche: ramada de colihue con techo de paja de un agua, abierta al frente; el patio con las dianas. Listo para la etapa 2 (data/arte_siluetas.json → nuevos): todavía no está en el juego.
- **Piezas:** `kit/mapuches_campo_tiro_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/mapuches_cuartel_kit`

- **Usos:** mapuches · `local/mapuches_cuartel` (reemplaza a local/mapuches_cuartel)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/mapuches_cuartel_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.mapuches_cuartel_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Cuartel mapuche: la ruka larga de la junta de guerra, muros bajos de varas y barro y techo de paja alto a dos aguas, atrás; el patio adelante con el armero.
- **Piezas:** `kit/mapuches_cuartel_kit`
- **Utilería (Recintos._prop):** tronco
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/mapuches_lof_kit`

- **Usos:** mapuches · `local/mapuches_lof` (reemplaza a local/mapuches_lof)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/mapuches_lof_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.mapuches_lof_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). El lof (3×3) con la gramática del centro: la ruka grande del lonko atrás y al medio, dos rukas chicas, bajas y simétricas, y la plaza delantera. Antes eran dos rukas chicas iguales.
- **Piezas:** `kit/mapuches_lof_kit`
- **Utilería (Recintos._prop):** fardos
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/mapuches_taller_kit`

- **Usos:** mapuches · `taller` (taller (nuevo de la etapa 2: listo, sin conectar))
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/mapuches_taller_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.mapuches_taller_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Taller mapuche: armazón de troncos de roble con techo de paja sobre la mitad de atrás; la grúa en A adelante. Listo para la etapa 2 (data/arte_siluetas.json → nuevos): todavía no está en el juego.
- **Piezas:** `kit/mapuches_taller_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/palmares_campo_tiro_kit`

- **Usos:** palmares · `campo_tiro` (campo_tiro (nuevo de la etapa 2: listo, sin conectar))
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/palmares_campo_tiro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.palmares_campo_tiro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Campo de tiro de Palmares: cobertizo de pau-a-pique con techo de palma de un agua, abierto al frente; el patio con las dianas. Listo para la etapa 2 (data/arte_siluetas.json → nuevos): todavía no está en el juego.
- **Piezas:** `kit/palmares_campo_tiro_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/palmares_centro_kit`

- **Usos:** palmares · `local/palmares_centro` (reemplaza a local/palmares_centro)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/palmares_centro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.palmares_centro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Centro de Palmares como sala: la casa del rei de pau-a-pique sobre una plataforma de tierra, techo de palma alto a cuatro aguas, alpendre de postes al frente y dos casas bajas y simétricas. Sin la estacada alrededor (se leía como fortaleza).
- **Piezas:** `kit/palmares_centro_kit`
- **Utilería (Recintos._prop):** pila_lena, vasijas
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/palmares_cuartel_kit`

- **Usos:** palmares · `local/palmares_cuartel` (reemplaza a local/palmares_cuartel)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/palmares_cuartel_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.palmares_cuartel_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Cuartel de Palmares: la casa de guerra, nave larga de pau-a-pique con techo de palma a dos aguas y una galería de postes a lo largo, atrás; el patio adelante con el armero.
- **Piezas:** `kit/palmares_cuartel_kit`
- **Utilería (Recintos._prop):** tronco
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/palmares_taller_kit`

- **Usos:** palmares · `taller` (taller (nuevo de la etapa 2: listo, sin conectar))
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/palmares_taller_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.palmares_taller_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Taller de Palmares: armazón de maderas del monte con techo de palma sobre la mitad de atrás y muro bajo de pau-a-pique; la grúa en A adelante. Listo para la etapa 2 (data/arte_siluetas.json → nuevos): todavía no está en el juego.
- **Piezas:** `kit/palmares_taller_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/tawantinsuyu_campo_tiro_kit`

- **Usos:** tawantinsuyu · `local/tawantinsuyu_campo_tiro` (reemplaza a local/tawantinsuyu_campo_tiro)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/tawantinsuyu_campo_tiro_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_campo_tiro_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Campo de tiro inca: el cobertizo bajo de pirca con techo de ichu de un agua, abierto al frente, atrás; el patio abierto adelante con las dianas.
- **Piezas:** `kit/tawantinsuyu_campo_tiro_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/tawantinsuyu_cuartel_kit`

- **Usos:** tawantinsuyu · `local/tawantinsuyu_cuartel` (reemplaza a local/tawantinsuyu_cuartel)
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/tawantinsuyu_cuartel_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_cuartel_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Cuartel inca: la kallanka, el galpón largo de pirca (2,4:1) con cuatro puertas trapezoidales y techo de ichu alto a dos aguas, atrás; el patio adelante con el armero (la señal común). Antes era una casa a dos aguas.
- **Piezas:** `kit/tawantinsuyu_cuartel_kit`
- **Utilería (Recintos._prop):** fardos
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

### `recinto/tawantinsuyu_taller_kit`

- **Usos:** tawantinsuyu · `taller` (taller (nuevo de la etapa 2: listo, sin conectar))
- **Fuente:** recinto (proceso 118)
- **GLB:** `assets/generados/arquitectura/tawantinsuyu_taller_kit.glb`
- **Receta:** `data/arte_recintos.json → recintos.tawantinsuyu_taller_kit` — Gramática de siluetas (proceso/118, docs/diseno/33 §3.2), hecho a mano en Blender (tools/murallas/arquitectura_4.py). Taller inca: armazón de troncos con techo de ichu sobre la mitad de atrás y muro bajo de pirca; la grúa en A adelante. Listo para la etapa 2 (data/arte_siluetas.json → nuevos): todavía no está en el juego.
- **Piezas:** `kit/tawantinsuyu_taller_kit`
- **Código:** `tools/murallas/arquitectura_4.py (bmesh)`
- **Color del equipo:** paños y toldos del modelo (superficie «equipo»); la señal de papel lleva el resto
- **Debilidades:** hecho a mano en Blender con la gramática de siluetas (proceso/118); LOD del importador. Paja lisa con hileras, sin mechones sueltos
- **Rehacer en Meshy:** baja — silueta por regla; Hunyuan cierra los patios y los galpones abiertos

## Piezas por casillas

### `muro:sillar`

- **Usos:** —
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/sillar.glb`
- **Receta:** `data/arte_kit_murallas.json → estilos.sillar; medidas en data/arte_piezas.json → muros`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `muro:pirca`

- **Usos:** —
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/pirca.glb`
- **Receta:** `data/arte_kit_murallas.json → estilos.pirca; medidas en data/arte_piezas.json → muros`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `muro:amba`

- **Usos:** —
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/amba.glb`
- **Receta:** `data/arte_kit_murallas.json → estilos.amba; medidas en data/arte_piezas.json → muros`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `muro:ladrillo`

- **Usos:** —
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/ladrillo.glb`
- **Receta:** `data/arte_kit_murallas.json → estilos.ladrillo; medidas en data/arte_piezas.json → muros`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `muro:jugol`

- **Usos:** —
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/jugol.glb`
- **Receta:** `data/arte_kit_murallas.json → estilos.jugol; medidas en data/arte_piezas.json → muros`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `empalizada:troncos`

- **Usos:** _defecto · `empalizada` (troncos)
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/troncos.glb`
- **Receta:** `data/arte_kit_murallas.json → empalizadas.troncos; medidas en data/arte_piezas.json → empalizadas`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `empalizada:palos`

- **Usos:** mapuches · `empalizada` (palos)
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/palos.glb`
- **Receta:** `data/arte_kit_murallas.json → empalizadas.palos; medidas en data/arte_piezas.json → empalizadas`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `empalizada:tacuara_doble`

- **Usos:** guaranies · `empalizada` (tacuara_doble)
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/tacuara_doble.glb`
- **Receta:** `data/arte_kit_murallas.json → empalizadas.tacuara_doble; medidas en data/arte_piezas.json → empalizadas`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `empalizada:estacada`

- **Usos:** palmares · `empalizada` (estacada)
- **Fuente:** kit_blender (proceso 100)
- **GLB:** `assets/generados/murallas/estacada.glb`
- **Receta:** `data/arte_kit_murallas.json → empalizadas.estacada; medidas en data/arte_piezas.json → empalizadas`
- **Código:** `tools/murallas/kit_murallas.py (bmesh) → src/game/muralla_kit.gd`
- **Color del equipo:** paños del equipo en torres y puertas (superficie «equipo», uniforme por instancia)
- **Debilidades:** kit de Blender piedra por piedra con AO y LOD (proceso/100); el apoyo en el suelo es un corte lineal por medio tramo (en laderas muy quebradas la piedra se inclina); en el preset bajo vuelven los muros de proceso/64
- **Rehacer en Meshy:** baja — ya es modular y de alto detalle; Meshy no da piezas que empalmen

### `empalizada:puerta`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → empalizadas.puerta`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** paño del equipo en torres y puertas (torre_paño)
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:inca`

- **Usos:** tawantinsuyu · `camino` (inca)
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.inca`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:inca_1`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.inca_1`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:inca_2`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.inca_2`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:inca_3`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.inca_3`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:inca_4`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.inca_4`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:escombro`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.escombro`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:empedrado`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.empedrado`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:tierra`

- **Usos:** _defecto · `camino` (tierra)
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.tierra`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `camino:piedra`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → caminos.piedra`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `campo:maiz`

- **Usos:** canaris · `granja` (maiz); caranquis · `granja` (maiz); guaranies · `granja` (maiz); paulistas · `granja` (maiz)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → cultivos.maiz`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** campo común para todos (proceso/109): lindero de tierra con pasto y estacas, tierra arada PBR con surcos en relieve, matas instanciadas con viento y etapas atadas al alimento, canopia en el suelo de lejos; las matas son tarjetas cruzadas (de muy cerca se ven planas)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:papa`

- **Usos:** tawantinsuyu · `granja` (papa); chankas · `granja` (papa)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → cultivos.papa`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** campo común para todos (proceso/109): lindero de tierra con pasto y estacas, tierra arada PBR con surcos en relieve, matas instanciadas con viento y etapas atadas al alimento, canopia en el suelo de lejos; las matas son tarjetas cruzadas (de muy cerca se ven planas)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:trigo`

- **Usos:** mapuches · `granja` (trigo); castilla · `granja` (trigo); portugal · `granja` (trigo); francia · `granja` (trigo); holanda · `granja` (trigo); invasores · `granja` (trigo)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → cultivos.trigo`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** campo común para todos (proceso/109): lindero de tierra con pasto y estacas, tierra arada PBR con surcos en relieve, matas instanciadas con viento y etapas atadas al alimento, canopia en el suelo de lejos; las matas son tarjetas cruzadas (de muy cerca se ven planas)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:tef`

- **Usos:** etiopia · `granja` (tef)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → cultivos.tef`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** campo común para todos (proceso/109): lindero de tierra con pasto y estacas, tierra arada PBR con surcos en relieve, matas instanciadas con viento y etapas atadas al alimento, canopia en el suelo de lejos; las matas son tarjetas cruzadas (de muy cerca se ven planas)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:arroz`

- **Usos:** ayutthaya · `granja` (arroz); birmanos · `granja` (arroz)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → cultivos.arroz`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** campo común para todos (proceso/109): lindero de tierra con pasto y estacas, tierra arada PBR con surcos en relieve, matas instanciadas con viento y etapas atadas al alimento, canopia en el suelo de lejos; las matas son tarjetas cruzadas (de muy cerca se ven planas)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:mandioca`

- **Usos:** tupies · `granja` (mandioca); palmares · `granja` (mandioca)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → cultivos.mandioca`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** campo común para todos (proceso/109): lindero de tierra con pasto y estacas, tierra arada PBR con surcos en relieve, matas instanciadas con viento y etapas atadas al alimento, canopia en el suelo de lejos; las matas son tarjetas cruzadas (de muy cerca se ven planas)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:sorgo`

- **Usos:** adal · `granja` (sorgo)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → cultivos.sorgo`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** campo común para todos (proceso/109): lindero de tierra con pasto y estacas, tierra arada PBR con surcos en relieve, matas instanciadas con viento y etapas atadas al alimento, canopia en el suelo de lejos; las matas son tarjetas cruzadas (de muy cerca se ven planas)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:arrozal`

- **Usos:** ayutthaya · `granja` (arrozal)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → especiales.arrozal`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** arrozal: agua entre bordos de tierra, matas trasplantadas en cuadrícula (mecánica: bono_agua_pct)
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `campo:anden`

- **Usos:** tawantinsuyu · `anden` (anden)
- **Fuente:** procedural (proceso 109)
- **Receta:** `data/arte_granjas.json → especiales.anden`
- **Código:** `src/game/granjas.gd (suelo con Piezas.campo, lindero, matas en MultiMesh)`
- **Color del equipo:** sin color
- **Debilidades:** andén: las terrazas de pirca de proceso/64 con el suelo y las matas nuevas (mecánica: permite_ladera); el muro es la maqueta con dibujo de pirca, no el kit de Blender
- **Rehacer en Meshy:** baja — Meshy no da campos que sigan el suelo; las matas podrían pasar a mallas de Blender con más hojas

### `andén:muro`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_piezas.json → andenes.muro`
- **Código:** `src/game/piezas.gd`
- **Color del equipo:** sin color
- **Debilidades:** se arma por casilla con sus vecinos y el terreno: tramos, esquinas, T y diagonales salen del mismo código
- **Rehacer en Meshy:** baja — Meshy no da piezas modulares que empalmen; mejor un patrón de shader nuevo

### `asedio:ariete`

- **Usos:** todos · `ariete` (ariete); todos · `ariete_campo` (ariete_campo)
- **Fuente:** kit_blender (proceso 116)
- **GLB:** `assets/generados/asedio/ariete.glb`
- **Receta:** `data/arte_asedio.json (pieles por pueblo)`
- **Código:** `tools/murallas/asedio.py (bmesh) → src/game/asedio_modelo.gd`
- **Rig:** partes con pivote: rueda_<i>, tronco, brazo, cano (las mueve world_view con lo andado, la carga y el golpe)
- **Color del equipo:** paños y gallardete (superficie «equipo», uniforme por instancia)
- **Debilidades:** armazón de vigas sobre cuatro ruedas de tablas, techo de cueros cosidos con comba, tronco colgado de sogas con cabeza de hierro y zunchos; común a todos con piel por pueblo (docs/diseno/33). Sin dotación: la máquina va sola
- **Rehacer en Meshy:** baja — hecho a mano en Blender con LOD del importador; Meshy no da partes móviles

### `asedio:catapulta`

- **Usos:** todos · `catapulta` (catapulta)
- **Fuente:** kit_blender (proceso 116)
- **GLB:** `assets/generados/asedio/catapulta.glb`
- **Receta:** `data/arte_asedio.json (pieles por pueblo)`
- **Código:** `tools/murallas/asedio.py (bmesh) → src/game/asedio_modelo.gd`
- **Rig:** partes con pivote: rueda_<i>, tronco, brazo, cano (las mueve world_view con lo andado, la carga y el golpe)
- **Color del equipo:** paños y gallardete (superficie «equipo», uniforme por instancia)
- **Debilidades:** mangonel de torsión sobre ruedas: haz de sogas, brazo con cuchara de cuero y piedra, tope acolchado, torno; común a todos con piel por pueblo (docs/diseno/33). Sin dotación: la máquina va sola
- **Rehacer en Meshy:** baja — hecho a mano en Blender con LOD del importador; Meshy no da partes móviles

### `asedio:canon`

- **Usos:** etiopia · `catapulta` (catapulta); ayutthaya · `catapulta` (catapulta); birmanos · `catapulta` (catapulta); guaranies · `catapulta` (catapulta); guaranies · `ariete` (ariete)
- **Fuente:** kit_blender (proceso 116)
- **GLB:** `assets/generados/asedio/canon.glb`
- **Receta:** `data/arte_asedio.json (pieles por pueblo)`
- **Código:** `tools/murallas/asedio.py (bmesh) → src/game/asedio_modelo.gd`
- **Rig:** partes con pivote: rueda_<i>, tronco, brazo, cano (las mueve world_view con lo andado, la carga y el golpe)
- **Color del equipo:** paños y gallardete (superficie «equipo», uniforme por instancia)
- **Debilidades:** cureña de dos gualderas con ruedas de rayos, caño con refuerzos (hierro, bronce o tacuara según la piel), cajón de munición; común a todos con piel por pueblo (docs/diseno/33). Sin dotación: la máquina va sola
- **Rehacer en Meshy:** baja — hecho a mano en Blender con LOD del importador; Meshy no da partes móviles

### `cerco_centro:kit`

- **Usos:** todos · `centro` (cerco)
- **Fuente:** kit_blender (proceso 116)
- **GLB:** `assets/generados/murallas/<estilo>.glb`
- **Receta:** `data/arte_kit_murallas.json → cercos; data/arte_edades.json → cerco`
- **Código:** `src/game/civ_meshes.gd → cerco_kit`
- **Color del equipo:** paños del equipo en la puerta del kit
- **Debilidades:** el cerco de los centros con las piezas del kit de murallas (antes cajas lisas sin material); en el preset bajo vuelven las cajas
- **Rehacer en Meshy:** baja — es el kit modular

### `senal:mastil`

- **Usos:** todos · `centro, lof` (centro)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** solo el estandarte del mástil (superficie «equipo»)
- **Debilidades:** mástil alto con el estandarte colgado del equipo (el del juego, no un emblema), riendas y base de piedras; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:fogon`

- **Usos:** todos · `centro, lof` (centro)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** fogón de la plaza: piedras, leños y brasas; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:armero`

- **Usos:** todos · `cuartel` (cuartel)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** caballete con once lanzas apoyadas y tres escudos redondos colgados; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:dianas`

- **Usos:** todos · `campo_tiro` (tiro); todos · `mocambo` (mocambo)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** dos dianas de anillos sobre caballetes, inclinadas para verse de arriba, flechas clavadas y un fardo; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:cerco`

- **Usos:** todos · `corral, establo, kraal` (establo)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** esquina de cerco de palos y trancas, bebedero con agua, pesebre con forraje y una montura; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:grua`

- **Usos:** todos · `taller` (taller)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** cabria en A con torno, roldana, la viga colgada y troncos labrados; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:pila_madera`

- **Usos:** todos · `almacen_madera` (lenera)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** troncos apilados con el corte claro hacia la cámara, tocón con hacha; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:pila_piedra`

- **Usos:** todos · `almacen_mina` (mina)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** bloques de piedra en bruto, pico y canasto; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:pila_grano`

- **Usos:** todos · `almacen_alimento, qollqa` (granero)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** costales, canastos llenos y una vasija; la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

### `senal:pila_mixta`

- **Usos:** todos · `deposito` (deposito); todos · `mocambo` (mocambo)
- **Fuente:** kit_blender (proceso 118)
- **GLB:** `assets/generados/senales/senales.glb`
- **Receta:** `data/arte_siluetas.json (papeles, pieles por pueblo)`
- **Código:** `tools/murallas/senales.py (bmesh) → src/game/senales.gd`
- **Color del equipo:** sin color: la piel del pueblo por superficie
- **Debilidades:** troncos, piedras, costales y un canasto (el depósito que recibe todo); la misma forma en los seis pueblos (docs/diseno/33 §3.2), el material de cada uno. Más grande que el natural para leerse de lejos
- **Rehacer en Meshy:** baja — señal común hecha a mano; LOD del importador

## Aldeanos

### `ayutthaya_f`

- **Usos:** ayutthaya · `aldeano` (aldeano (f))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/ayutthaya_f.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `ayutthaya_m`

- **Usos:** ayutthaya · `aldeano` (aldeano (m)); ayutthaya · `guia` (guia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/ayutthaya_m.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `etiopia_f`

- **Usos:** etiopia · `aldeano` (aldeano (f))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/etiopia_f.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `etiopia_m`

- **Usos:** etiopia · `aldeano` (aldeano (m)); etiopia · `guia` (guia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/etiopia_m.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `guaranies_f`

- **Usos:** guaranies · `aldeano` (aldeano (f))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/guaranies_f.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `guaranies_m`

- **Usos:** guaranies · `aldeano` (aldeano (m)); guaranies · `guia` (guia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/guaranies_m.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `inca_f`

- **Usos:** tawantinsuyu · `aldeano` (aldeano (f))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/inca_f.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `inca_m`

- **Usos:** tawantinsuyu · `aldeano` (aldeano (m)); tawantinsuyu · `guia` (guia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/inca_m.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `mapuches_f`

- **Usos:** mapuches · `aldeano` (aldeano (f)); mapuches · `guia` (guia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/mapuches_f.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `mapuches_m`

- **Usos:** mapuches · `aldeano` (aldeano (m))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/mapuches_m.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `palmares_f`

- **Usos:** palmares · `aldeano` (aldeano (f))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/palmares_f.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

### `palmares_m`

- **Usos:** palmares · `aldeano` (aldeano (m)); palmares · `guia` (guia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_aldeanos/palmares_m.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas
- **Rehacer en Meshy:** baja — ya es de Meshy

## Soldados

### `sol_ayutthaya_guerrero`

- **Usos:** ayutthaya · `guerrero` (guerrero)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/ayutthaya_guerrero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (pecho desnudo, chong kraben oscuro, paño de cabeza rojo (el color del equipo)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_ayutthaya_hondero`

- **Usos:** ayutthaya · `hondero` (hondero); ayutthaya · `explorador` (explorador (mismo modelo)); ayutthaya · `guardia_distancia` (guardia_distancia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/ayutthaya_hondero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (chaqueta corta roja, chong kraben oscuro, banda cruzada); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_ayutthaya_lancero`

- **Usos:** ayutthaya · `lancero` (lancero)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/ayutthaya_lancero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (chaqueta roja (el color del equipo) cerrada, chong kraben oscuro, casco de punta lacado [verificar]); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_ayutthaya_ngao`

- **Usos:** ayutthaya · `ngao` (ngao); ayutthaya · `guardia` (guardia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/ayutthaya_ngao.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (chaqueta roja, casco de punta lacado con borde dorado [verificar], chong kraben oscuro); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_etiopia_guerrero_gasa`

- **Usos:** etiopia · `guerrero_gasa` (guerrero_gasa); etiopia · `guardia` (guardia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/etiopia_guerrero_gasa.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (piel de colobo sobre los hombros, shamma con guarda roja; sin melena de león (es del siglo XIX)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_etiopia_hondero`

- **Usos:** etiopia · `hondero` (hondero); etiopia · `explorador` (explorador (mismo modelo)); etiopia · `guardia_distancia` (guardia_distancia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/etiopia_hondero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (shamma blanca corta con guarda roja, vincha); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_etiopia_lancero`

- **Usos:** etiopia · `lancero` (lancero); etiopia · `arcabucero` (arcabucero (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/etiopia_lancero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (shamma blanca con la guarda roja en el borde (el color del equipo) y faja; sin casco (era raro: proceso/25, Etiopía 30), escudo gasha grande con borde de metal); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_guaranies_guerrero`

- **Usos:** guaranies · `guerrero` (guerrero); guaranies · `kaaguygua` (kaaguygua (mismo modelo)); guaranies · `guardia` (guardia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/guaranies_guerrero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura documentada: tipoy de algodón crudo, vincha de plumas (el rojo, en las plumas y la faja)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_guaranies_hondero`

- **Usos:** guaranies · `hondero` (hondero); guaranies · `explorador` (explorador (mismo modelo)); guaranies · `guardia_distancia` (guardia_distancia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/guaranies_hondero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura: tipoy crudo corto, vincha de plumas, carcaj a la espalda); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_guaranies_lancero`

- **Usos:** guaranies · `lancero` (lancero); guaranies · `arcabucero` (arcabucero (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/guaranies_lancero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (peto de cuero (de buey, como los cañones de 1754), tipoy crudo, vincha de plumas); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_mapuches_guerrero`

- **Usos:** mapuches · `guerrero` (guerrero); mapuches · `infanteria_montada` (infanteria_montada (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/mapuches_guerrero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (coselete de cuero crudo en bandas atadas (cuero de lobo marino; después de vacuno), casco de cuero, makuñ oscuro); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_mapuches_hondero`

- **Usos:** mapuches · `hondero` (hondero); mapuches · `explorador` (explorador (mismo modelo)); mapuches · `guardia_distancia` (guardia_distancia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/mapuches_hondero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura: makuñ oscuro corto, trarilonko); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_mapuches_incendiarios`

- **Usos:** mapuches · `incendiarios` (incendiarios)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/mapuches_incendiarios.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura: makuñ oscuro, vincha, bolsa de las brasas); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_mapuches_lancero`

- **Usos:** mapuches · `lancero` (lancero); mapuches · `guardia` (guardia (mismo modelo)); mapuches · `arcabucero` (arcabucero (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/mapuches_lancero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (coselete de cuero en bandas, casco de cuero con ala, makuñ oscuro); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_palmares_arcabucero`

- **Usos:** palmares · `arcabucero` (arcabucero)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/palmares_arcabucero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura: túnica cruda, gorro oscuro, bandolera y bolsa de pólvora); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_palmares_guerrero`

- **Usos:** palmares · `guerrero` (guerrero); palmares · `capitao_mocambo` (capitao_mocambo (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/palmares_guerrero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (peto de cuero, túnica de algodón crudo, vincha; facão y escudo de palma (piezas)); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_palmares_hondero`

- **Usos:** palmares · `hondero` (hondero); palmares · `explorador` (explorador (mismo modelo)); palmares · `guardia_distancia` (guardia_distancia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/palmares_hondero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura: túnica cruda corta, vincha); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_palmares_lancero`

- **Usos:** palmares · `lancero` (lancero); palmares · `guarnicao_cerca` (guarnicao_cerca (mismo modelo)); palmares · `guardia` (guardia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/palmares_lancero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (peto de cuero, túnica cruda, vincha); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_palmares_zagaieiro`

- **Usos:** palmares · `zagaieiro` (zagaieiro)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/palmares_zagaieiro.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura: túnica cruda, vincha, haz de azagayas a la espalda); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_tawantinsuyu_boleador`

- **Usos:** tawantinsuyu · `boleador` (boleador)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/tawantinsuyu_boleador.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura: unku corto pardo, vincha, bolsa a la cadera); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_tawantinsuyu_guerrero`

- **Usos:** tawantinsuyu · `guerrero` (guerrero)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/tawantinsuyu_guerrero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (unku acolchado de algodón crudo con costuras en rombo, casco de caña tejida con penacho, hombros acolchados); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_tawantinsuyu_hondero`

- **Usos:** tawantinsuyu · `hondero` (hondero); tawantinsuyu · `galgueros` (galgueros (mismo modelo)); tawantinsuyu · `explorador` (explorador (mismo modelo)); tawantinsuyu · `guardia_distancia` (guardia_distancia (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/tawantinsuyu_hondero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (sin armadura (tropa ligera): unku corto de lana parda, la honda trenzada en la cabeza, bolsa de piedras a la cadera); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

### `sol_tawantinsuyu_lancero`

- **Usos:** tawantinsuyu · `lancero` (lancero); tawantinsuyu · `awqa` (awqa (mismo modelo)); tawantinsuyu · `guardia` (guardia (mismo modelo)); tawantinsuyu · `arcabucero` (arcabucero (mismo modelo))
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/meshy_soldados/tawantinsuyu_lancero.glb`
- **Referencia:** `hoja FLUX (proceso/57 o 62): comfyui/output/<pueblo>_gouache/hoja_*_31.png` (semilla None)
- **Rig:** tools/gen3d_rig.py --normalizar --cabeza-rigida: 19 huesos con nombres de KayKit; animaciones de assets/animaciones/kaykit/personas_kaykit.glb retargeteadas (AldeanoAnimado)
- **Color del equipo:** máscara roja de la ropa (tools/mascara_equipo_3d.py --metodo=rojo) + equipo_3d.gdshader
- **Debilidades:** vistas de frente y espalda que no siempre coinciden (Meshy usa la de frente); manos y caras simplificadas; ropa casi toda roja y sin armadura: de lejos se parece al aldeano (hoy lo tapan las regiones y piezas del proceso 77)
- **Rehacer en Meshy:** alta — rehacer en Meshy con armadura (unku acolchado de algodón crudo, casco de caña tejida); hoja nueva: la armadura dibujada en la hoja y el rojo plano solo en el tabardo (una franja de adelante y atrás, del pecho a medio muslo) y la faja; el resto de la ropa en su color natural; el arma, el escudo y el carcaj siguen como piezas

## Montados

### `elefante_guerra_local`

- **Usos:** varios · `elefante_guerra_local` (elefante_guerra_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_elefante_guerra.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/elefante_guerra_101.png` (semilla 101)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single Asian war elephant from Siam, a large bull with long curved ivory tusks, a domed head and small ears, seen from the side in profile, the whole body visible from the tip of the trunk to the tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no howdah, no saddle, no cloth, no harness, no rider, bare back. Dark grey wrinkled skin with a few pale pink spots on the ears and trunk. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `elefante_guerra` (Hunyuan hy-mini-turbo, 5000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `llama_local`

- **Usos:** varios · `llama_local` (llama_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_llama.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/llama_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single Andean llama, a domestic camelid with a long upright neck, long banana-shaped ears and a thick woolly coat, seen from the side in profile, the whole body visible from the ears to the hooves and the short tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no saddle, no load, no rope, no rider. Cream white wool with a light brown head. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `llama` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `guanaco_local`

- **Usos:** varios · `guanaco_local` (guanaco_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_llama.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/llama_21.png` (semilla 21)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single Andean llama, a domestic camelid with a long upright neck, long banana-shaped ears and a thick woolly coat, seen from the side in profile, the whole body visible from the ears to the hooves and the short tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no saddle, no load, no rope, no rider. Cream white wool with a light brown head. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `llama` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `buey_local`

- **Usos:** varios · `buey_local` (buey_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_buey.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/buey_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single zebu ox, a sturdy humped working ox with a big hump over the shoulders, a hanging dewlap and short curved horns, seen from the side in profile, the whole body visible from the horns to the hooves and the tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no yoke, no saddle, no rope, no rider. Light grey-brown coat. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `buey` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `bufalo_local`

- **Usos:** varios · `bufalo_local` (bufalo_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_buey.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/buey_31.png` (semilla 31)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single zebu ox, a sturdy humped working ox with a big hump over the shoulders, a hanging dewlap and short curved horns, seen from the side in profile, the whole body visible from the horns to the hooves and the tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no yoke, no saddle, no rope, no rider. Light grey-brown coat. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `buey` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `venado_local`

- **Usos:** varios · `venado_local` (venado_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_venado.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/venado_41.png` (semilla 41)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single deer, a slender wild deer stag with branching antlers and long thin legs, seen from the side in profile, the whole body visible from the antlers to the hooves and the short tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no rider, nothing else. Warm reddish brown coat with a pale belly. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `venado` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `cabra_local`

- **Usos:** varios · `cabra_local` (cabra_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_cabra.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/cabra_51.png` (semilla 51)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single domestic goat with short curved horns, a small beard and a short tail, seen from the side in profile, the whole body visible from the horns to the hooves and the tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no rope, no rider. Dark brown and black coat. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `cabra` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `cerdo_local`

- **Usos:** varios · `cerdo_local` (cerdo_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_cerdo.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/cerdo_61.png` (semilla 61)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single domestic pig, a stocky village pig with a long snout, small ears and short legs, seen from the side in profile, the whole body visible from the snout to the hooves and the curly tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no rope, nothing else. Pinkish brown skin with sparse dark bristles. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `cerdo` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `pecari_local`

- **Usos:** varios · `pecari_local` (pecari_local)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/animal_cerdo.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/cerdo_61.png` (semilla 61)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single domestic pig, a stocky village pig with a long snout, small ears and short legs, seen from the side in profile, the whole body visible from the snout to the hooves and the curly tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no rope, nothing else. Pinkish brown skin with sparse dark bristles. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `cerdo` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `caballo_criollo`

- **Usos:** varios · `caballo_criollo` (caballo_criollo)
- **Fuente:** pipeline_local (proceso 47-54)
- **GLB:** `assets/generados/modelos/local/caballo_criollo.glb`
- **Referencia:** `/mnt/games/01_Projects/comfyui/output/gen3d/caballo_11.png` (semilla 11)
- **Prompt:** Gouache painting for a historical strategy game, flat opaque color shapes, simple graphic forms, matte paper texture, limited palette. Reference for 3D modeling: one single Criollo horse, a sturdy compact South American horse with a short back, a thick neck and strong legs, seen from the side in profile, the whole body visible from the ears to the hooves and the tail, walking slowly so all four legs are clearly visible and separated, the near legs and the far legs apart, head up, no saddle, no bridle, no rider. Bay coat, warm reddish brown, with black mane, black tail and black lower legs. Even flat studio light, plain light grey background, no shadow on the ground.
- **Receta:** `data/gen3d_piezas.json` → `caballo` (Hunyuan hy-mini-turbo, 4000 caras, textura 1024 px)
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** caballo del pipeline desde una vista: patas finas, crin simple
- **Rehacer en Meshy:** media — lo ven en todas las batallas; una malla de Meshy tendría patas y cabeza más limpias

### `elefante_guerra`

- **Usos:** varios · `elefante_guerra` (elefante_guerra)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/montados/elefante_guerra.glb`
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** un solo rig de cuadrúpedo para todos; el busabok del elefante del rey va rígido
- **Rehacer en Meshy:** baja — ya es de Meshy

### `elefante_rey`

- **Usos:** varios · `elefante_rey` (elefante_rey)
- **Fuente:** meshy
- **GLB:** `assets/generados/modelos/montados/elefante_rey.glb`
- **Rig:** tools/gen3d_rig_cuadrupedo.py (quieto, caminar, galope, ataque, golpeado, morir; tiempos en data/arte_cuadrupedos.json)
- **Color del equipo:** manta del equipo y jinete de Meshy con su máscara (CuadrupedoAnimado)
- **Debilidades:** un solo rig de cuadrúpedo para todos; el busabok del elefante del rey va rígido
- **Rehacer en Meshy:** baja — ya es de Meshy

## Animales

### `bufalo`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/bufalo.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `bushbuck`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/bushbuck.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `cabra`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/cabra.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `cebu`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/cebu.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `cerdo`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/cerdo.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `chilihueque`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/chilihueque.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `guanaco`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/guanaco.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `huemul`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/huemul.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `llama`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/llama.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `orix`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/orix.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `oveja`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/oveja.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `pecari`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/pecari.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `sambar`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/sambar.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `tapir`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/tapir.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `taruka`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/taruka.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `vaca`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/vaca.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `venado`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/venado.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

### `walia`

- **Usos:** —
- **Fuente:** procedural
- **GLB:** `assets/generados/modelos/animales/walia.glb`
- **Código:** `src/game/animales.gd (silueta por especie, data/arte_animales.json)`
- **Rig:** tools/gen3d_rig_cuadrupedo.py: quieto, pastar, caminar, galope, golpeado, morir
- **Color del equipo:** sin color (el rebaño propio lleva el anillo del equipo)
- **Debilidades:** silueta de cajas y cilindros: se lee de lejos, de cerca es una maqueta
- **Rehacer en Meshy:** media — los rebaños y la caza están en todas las partidas; Meshy daría pelaje y cabeza reales

## Paisaje

### `araucaria`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/araucaria.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `arbusto`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/arbusto.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `arcilla`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/arcilla.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `copa_plana`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/copa_plana.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `latifoliada`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/latifoliada.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `palmera`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/palmera.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `penasco`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/penasco.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `pino`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/pino.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `roca`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/roca.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `yerbal`

- **Usos:** —
- **Fuente:** meshy
- **GLB:** `assets/generados/naturaleza/yerbal.glb`
- **Código:** `tools/generar_naturaleza.py`
- **Color del equipo:** sin color
- **Debilidades:** mallas livianas para MultiMesh (600–3000 triángulos, 256–512 px)
- **Rehacer en Meshy:** baja — ya es de Meshy

### `barreal`

- **Usos:** —
- **Fuente:** poly_haven
- **GLB:** `assets/generados/naturaleza/realista/barreal.glb`
- **Receta:** `data/arte_vegetacion.json → rocas`
- **Código:** `tools/rocas_blender.py`
- **Color del equipo:** sin color (la piedra gris, la arcilla rojiza)
- **Debilidades:** escaneo diezmado a 1.500–3.000 triángulos con su color y su normal de 1K
- **Rehacer en Meshy:** baja — escaneo real: Meshy no lo mejora

### `penasco`

- **Usos:** —
- **Fuente:** poly_haven
- **GLB:** `assets/generados/naturaleza/realista/penasco.glb`
- **Receta:** `data/arte_vegetacion.json → rocas`
- **Código:** `tools/rocas_blender.py`
- **Color del equipo:** sin color (la piedra gris, la arcilla rojiza)
- **Debilidades:** escaneo diezmado a 1.500–3.000 triángulos con su color y su normal de 1K
- **Rehacer en Meshy:** baja — escaneo real: Meshy no lo mejora

### `piedra_grande`

- **Usos:** —
- **Fuente:** poly_haven
- **GLB:** `assets/generados/naturaleza/realista/piedra_grande.glb`
- **Receta:** `data/arte_vegetacion.json → rocas`
- **Código:** `tools/rocas_blender.py`
- **Color del equipo:** sin color (la piedra gris, la arcilla rojiza)
- **Debilidades:** escaneo diezmado a 1.500–3.000 triángulos con su color y su normal de 1K
- **Rehacer en Meshy:** baja — escaneo real: Meshy no lo mejora

### `piedras`

- **Usos:** —
- **Fuente:** poly_haven
- **GLB:** `assets/generados/naturaleza/realista/piedras.glb`
- **Receta:** `data/arte_vegetacion.json → rocas`
- **Código:** `tools/rocas_blender.py`
- **Color del equipo:** sin color (la piedra gris, la arcilla rojiza)
- **Debilidades:** escaneo diezmado a 1.500–3.000 triángulos con su color y su normal de 1K
- **Rehacer en Meshy:** baja — escaneo real: Meshy no lo mejora

### `vegetacion:queñua`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.queñua`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Queñua (Polylepis): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:molle`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.molle`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Molle (Schinus molle): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:coigüe`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.coigüe`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Coigüe (Nothofagus dombeyi): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:pewen`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.pewen`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Pewen (Araucaria araucana): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:kuri`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.kuri`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Kuri'y (Araucaria angustifolia): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:mata_atlantica`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.mata_atlantica`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Árbol de la mata atlántica: tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:pindo`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.pindo`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Pindó (Syagrus romanzoffiana): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:babacu`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.babacu`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Babaçu (Attalea speciosa): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:tsid`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.tsid`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Tsid, enebro africano (Juniperus procera): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:grar`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.grar`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Grar, acacia de copa plana (Vachellia abyssinica): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:yang`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.yang`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Yang (Dipterocarpus alatus): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:bambu`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.bambu`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Bambú (Bambusa): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

### `vegetacion:tan`

- **Usos:** —
- **Fuente:** procedural
- **Receta:** `data/arte_vegetacion.json → especies.tan`
- **Código:** `src/game/vegetacion.gd`
- **Color del equipo:** sin color
- **Debilidades:** Tan, palma de azúcar (Borassus flabellifer): tronco y ramas de corteza y racimos de tarjetas con viento; dos niveles de detalle
- **Rehacer en Meshy:** baja — las tarjetas con hojas de FLUX ya son más realistas que una malla de Meshy

## KayKit

### `personas_kaykit`

- **Usos:** ayutthaya · `arcabucero` (arcabucero); ayutthaya · `compania_japonesa` (compania_japonesa); ayutthaya · `defensores_suan_phlu` (defensores_suan_phlu)
- **Fuente:** kaykit
- **GLB:** `assets/animaciones/kaykit/personas_kaykit.glb`
- **Rig:** esqueleto de KayKit (el de referencia de los nuestros)
- **Color del equipo:** figura de respaldo con la ropa del equipo (CivMeshes)
- **Debilidades:** estilo genérico: desde el proceso 81 solo lo usan las tropas extranjeras (compañías portuguesa y japonesa, defensores chinos de Suan Phlu; con armadura, tabardo y piezas de legibilidad.kaykit) y los rivales de campaña sin modelo propio
- **Rehacer en Meshy:** baja — es la biblioteca de animaciones; no se reemplaza

## GLB sin uso (versiones viejas e intentos)

Intentos del pipeline descartados antes del 3D (la referencia queda para Meshy):

- `colonial_casa`: 41: prisma de tejas (el alfa se comió las paredes blancas); 42 (fondo oscuro, de frente): lámina; 43 (40°): techo roto sin paredes. Va procedural (utilería casa_colonial) (referencia `/mnt/games/01_Projects/comfyui/output/edificios_66/colonial_casa_43.png`)
- `colonial_iglesia`: 42 y 43 de frente: cáscara abierta. Va procedural (utilería capilla) (referencia `/mnt/games/01_Projects/comfyui/output/edificios_66/colonial_iglesia_43.png`)
- `neutral_lalibela`: 41: losa vista desde arriba; 42: torre en T. Va procedural (utilería iglesia_cruz) (referencia `/mnt/games/01_Projects/comfyui/output/edificios_66/neutral_lalibela_42.png`)
- `adal_mezquita`: FLUX pintó una cruz las dos veces (41 y 42, con «no cross» en el prompt): no se genera el 3D (referencia `/mnt/games/01_Projects/comfyui/output/edificios_66/adal_mezquita_42.png`)

Quedan en el repo y en la historia; ningún dato los nombra.

`ayutthaya_aldeano`, `ayutthaya_casa`, `ayutthaya_centro`, `ayutthaya_elefante`, `etiopia_aldeano`, `etiopia_casa`, `etiopia_centro`, `etiopia_jinete`, `guaranies_aldeano`, `guaranies_arquero`, `guaranies_casa`, `guaranies_centro`, `local/adal_casa`, `local/adal_tienda`, `local/ayutthaya_aldeano`, `local/ayutthaya_casa_v1`, `local/ayutthaya_centro_v1`, `local/ayutthaya_fortaleza`, `local/ayutthaya_fortaleza_rio`, `local/ayutthaya_infanteria_dap`, `local/ayutthaya_torre`, `local/birmanos_casa`, `local/birmanos_kyaung`, `local/birmanos_pyatthat`, `local/birmanos_zedi`, `local/colonial_almacen`, `local/colonial_casa`, `local/colonial_iglesia`, `local/colonial_ingenio`, `local/etiopia_aldeano`, `local/etiopia_alianza`, `local/etiopia_casa_v1`, `local/etiopia_centro_v1`, `local/etiopia_chewa`, `local/etiopia_fortaleza`, `local/etiopia_maravilla`, `local/etiopia_remonta`, `local/guaranies_aldeano`, `local/guaranies_casa_v1`, `local/guaranies_centro_v1`, `local/guaranies_fortaleza`, `local/guaranies_guerrero_macana`, `local/mapuches_aldeano`, `local/mapuches_casa_v1`, `local/mapuches_lof_v1`, `local/mapuches_maravilla`, `local/mapuches_parlamento`, `local/mapuches_rewe_caballeria`, `local/mapuches_rewe_caballeria_65b`, `local/mapuches_rewe_malon`, `local/mapuches_weichafe`, `local/mapuches_weichan`, `local/neutral_huanca`, `local/palmares_aldeano`, `local/palmares_casa_v1`, `local/palmares_centro_v1`, `local/palmares_gente_de_guerra`, `local/palmares_maravilla`, `local/tawantinsuyu_aldeano`, `local/tawantinsuyu_almacen_madera`, `local/tawantinsuyu_aqllawasi`, `local/tawantinsuyu_casa_v1`, `local/tawantinsuyu_fortaleza`, `local/tawantinsuyu_kallanka`, `local/tawantinsuyu_kallanka_real`, `local/tawantinsuyu_maravilla`, `local/tawantinsuyu_mercado`, `local/tawantinsuyu_pukara_mayor`, `local/tawantinsuyu_qorikancha`, `local/tawantinsuyu_vilcabamba`, `mapuches_aldeano`, `mapuches_casa`, `mapuches_jinete`, `mapuches_lof`, `palmares_aldeano`, `palmares_casa`, `palmares_centro`, `palmares_flecheiro`, `tawantinsuyu_aldeano`, `tawantinsuyu_casa`, `tawantinsuyu_centro`, `tawantinsuyu_hondero`


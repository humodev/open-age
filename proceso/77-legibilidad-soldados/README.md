# 77 · Legibilidad de soldados y aldeanos

## Pedido (2026-12-02)

El autor, jugando: la ropa de los soldados es casi toda del color del equipo (algunos, blancos con color), no tienen armadura, se parecen demasiado a los aldeanos y las armas no se leen. Cuesta distinguir un soldado de un aldeano.

Objetivo: legibilidad como la del AoE4, sin gastar créditos de Meshy:

1. **Jerarquía del color del equipo:** el aldeano, con el color solo de acento (una faja, apagado) y el resto de la ropa en tela natural; el soldado, con el color fuerte pero en piezas (tabardo, faja, escudo, vincha o penacho), no en todo el cuerpo. Con máscaras por región y la ropa roja de afuera pintada de tela natural por pueblo. Todo en datos.
2. **Armadura y silueta por pueblo y tipo**, con fuentes y sin nada sagrado, colgada de los huesos.
3. **Armas que se leen:** más grandes (el AoE4 las agranda 1,3–1,6×), de materiales que contrastan, y en alto al estar quieto y al caminar.
4. Capturas a la distancia del juego (las filas de cada pueblo en dos colores, una mezcla de aldeanos trabajando al lado de un ejército y una batalla grande) y la prueba de daltonismo.
5. En `docs/catalogo-3d.md`, cada soldado con «rehacer en Meshy con armadura», prioridad alta, y cómo cambiar la hoja.

Otro agente hacía al mismo tiempo la pasada de realismo (anillos, barras de vida, borde del mapa, luz, suelo, materiales): eso no se tocó.

## Resultado

Filas quietas a la distancia del juego (cámara del juego, zoom 24, el inicial), azul y rojo, recortadas al doble sin suavizar. De izquierda a derecha: aldeano, aldeana y los soldados a pie de cada pueblo. Arriba, antes; abajo, después.

![Tawantinsuyu](img/fila_tawantinsuyu.jpg)
![Mapuches](img/fila_mapuches.jpg)
![Guaraníes](img/fila_guaranies.jpg)
![Etiopía](img/fila_etiopia.jpg)
![Palmares](img/fila_palmares.jpg)
![Ayutthaya](img/fila_ayutthaya.jpg)

Aldeanos talando al lado de dos ejércitos (uno quieto y otro que pasa), guaraníes:

![Mezcla](img/mezcla_guaranies.jpg)

Batalla grande, mapuches contra Etiopía, nueve por tipo:

![Batalla a los 5 s](img/batalla_05.0.jpg)
![Batalla a los 8 s](img/batalla_08.0.jpg)

De cerca (vitrina de `tools/aldeanos_animados.gd --modo=tropas`), quietos y caminando con el arma lista:

![Quietos](img/vitrina_quieto.jpg)
![Caminando](img/vitrina_caminar.jpg)

Lo que cambia de lejos:
- **Antes:** todos del color del equipo de pies a cabeza; aldeano y soldado eran la misma mancha de color, con un palito.
- **Después:**
  - el aldeano es de tela natural (pardo, crudo, blanco o carbón según el pueblo) con una faja del color del equipo, apagada;
  - el soldado lleva el tabardo y el cinto del color del equipo sobre la armadura o la tela, el escudo con la cara del equipo y casco, vincha o plumas;
  - lanzas paradas y más altas que la cabeza, mazas y espadas en alto, escudos adelante, macanas y arcos más grandes.

Las figuras de KayKit (las unidades que no son de Meshy: leva, arcabuceros, galgueros, guarnição…) solo ganan las armas más grandes y las poses; su ropa queda como estaba.

## Cómo se hizo

### 1. Regiones del cuerpo y color del equipo por partes

La máscara de cada modelo (`tools/mascara_equipo_3d.py`) marca toda la ropa roja de la hoja. Para limitar el color a una parte no hizo falta volver a Blender ni tocar las texturas:
- **`AldeanoAnimado.regiones`** (al cargar cada modelo y cada nivel de detalle) guarda en el color de cada vértice dónde está en el cuerpo en reposo:
  - R, el alto (0 los pies, 1 la coronilla);
  - G, el peso del tronco (hips, spine, chest);
  - B, el lado.
- **`equipo_3d.gdshader`**, con `regiones`, decide por texel:
  1. la ropa roja de afuera de la parte del equipo toma la **tela natural** (`tela`, con la luz de la tela original, así quedan los pliegues);
  2. encima va la **armadura pintada** sobre el tronco, con su dibujo: acolchado (costuras en rombo), cuero (bandas atadas) o láminas;
  3. arriba de todo, el **color del equipo** en la parte (`equipo`, y `equipo2` para una segunda): un rango de alto, un medio ancho, un peso mínimo de tronco, una inclinación para fajas cruzadas y la saturación.

Todos los números están en `data/arte_animaciones.json → legibilidad` (lo común, por pueblo y por tipo, unidos en ese orden):
- **aldeanos:** faja de 0,49 a 0,61 del alto, saturación 0,8, y la tela de cada pueblo:
  - inca, pardo de lana;
  - mapuche, carbón;
  - guaraní, algodón crudo;
  - etíope, blanco de shamma;
  - Palmares, crudo;
  - Ayutthaya, pardo.
- **soldados:** tabardo de adelante y de atrás (del 0,40 al 0,83 del alto, medio ancho 0,07) y cinto; en Ayutthaya, la chaqueta entera (la «chaqueta roja» de la tropa, `proceso/49`); en Etiopía, también la guarda de la shamma en el borde.

Al principio la región iba en una imagen chica por modelo (`_regiones.png`). Se cambió por el color de los vértices (ver tropiezos): da lo mismo, porque esa imagen era la interpolación de los vértices, y así no hay archivos nuevos ni memoria de placa.

`tools/regiones_equipo.py` (sin Blender) mide la cabeza (centro, radio, coronilla) y el pecho de cada GLB. Esas medidas están en `modelos.lista.<id>.medidas` y las usan las piezas.

### 2. Armadura y silueta por pueblo

Las piezas (`TropaAnimada._piezas_modelo`) se arman directo en el esqueleto del modelo con sus medidas y cuelgan de su hueso: `casco`, `casco_cana`, `casco_cuero`, `casco_punta`, `vincha`, `plumas` o `penacho` (del color del equipo), `hombreras` y `bolsa`. Qué lleva cada uno está en `legibilidad.soldados.por_civ`.

| Pueblo | Elección | Fuente |
|---|---|---|
| Tawantinsuyu | Guerrero y lancero: **unku acolchado de algodón** (crudo, costuras en rombo), **casco de caña** y hombros acolchados; el guerrero, con penacho del equipo. Hondero y boleador sin armadura (tropa ligera), con vincha del equipo y **bolsa de piedras** | `docs/investigacion/tawantinsuyu.md` (armas; escudos acolchados de algodón tras 1532, [verificar en Hemming]); casco de caña tejida en las hojas de `proceso/62`. Cascos de madera o caña y algodón acolchado: Cobo y Guaman Poma [verificar] |
| Mapuches | Guerrero y lancero: **coselete de cuero crudo en bandas**, **casco de cuero**; makuñ carbón. Arquero e incendiarios, sin armadura y con vincha | `docs/investigacion/mapuches.md`: «armadura de cuero de lobo marino y madera, y después de varios cueros de vacuno cosidos» (Landa y Tapia 2020, p. 305, por González de Nájera y Bibar) |
| Guaraníes | Sin armadura documentada: tipoy de algodón crudo y **plumas del color del equipo** en la vincha (las hojas ya traen la vincha de plumas de loro; no es el yvyra'i ni la mbaraka). El lancero, peto de cuero | Cuero de buey en los cañones de 1754 (Henis, `docs/investigacion/guaranies.md`); el peto es una extensión [verificar] |
| Etiopía | **Sin casco** (era raro: el noble se distinguía por el escudo adornado, la shamma y la capa) y **sin melena de león** (es sobre todo del siglo XIX). Shamma blanca con la guarda del color del equipo; **escudo redondo grande** con borde oscuro y umbo de metal; el de gaša, con la piel de colobo y hombreras oscuras | `proceso/25-revision-historica/02-africa.md`, fila 30; `docs/investigacion/etiopia.md` H42 (gasha de antebrazo) |
| Palmares | Guerrero y lancero, **peto de cuero**; todos con vincha del equipo; espingardeiro con bolsa | Escudo de palma y facão en `proceso/49-arte-palmares` (las piezas siguen con la maza y el escudo redondo: ver lo que queda) |
| Ayutthaya | La **chaqueta del color del equipo** (la chaqueta roja de la tropa), chong kraben pardo oscuro; lancero y ngao con **casco de punta lacado** con borde dorado; el dap, pecho desnudo y vincha | `proceso/49-arte-ayutthaya` («chaqueta roja con el casco de punta y después el casco lacado de la guardia»), [verificar] la forma del casco |

Nada sagrado: sin cruces, sin tabot, sin kultrun, rewe ni machi, sin yvyra'i ni mbaraka, sin sak yant.

### 3. Armas que se leen

`legibilidad.armas`:
- **escala** por arma: 1,45 en general; lanza 1,2 y además 135 % de largo, así la punta pasa la cabeza; honda y boleadoras 1,6; arco 1,35;
- **escudo** 1,5× y con la cara del equipo **de los dos lados** (en los modelos de Meshy se veía la de atrás); **carcaj** 1,4×;
- **colores** que contrastan: madera oscura `#3b2918`, metal claro `#dcdee2`, piedra clara `#c2bbae`, cuerda clara, borde del escudo oscuro.

**Poses con el arma lista** (`legibilidad.poses`, por golpe): clips nuevos en `clips_propios`.
- `Idle_listo`: antebrazo adelante y la muñeca girada, con el arma parada.
- `Idle_guardia`: lo mismo, con el brazo izquierdo de `Melee_Blocking` (el escudo adelante).
- `Idle_tiro`: la honda o la jabalina en alto.
- Los caminares `Walking_listo`, `Walking_guardia`, `Walking_tiro`, `Walking_2m` y `Walking_arco`: los brazos de esas poses sobre el paso de `Walking_A`, con la opción nueva `brazos_de` de los clips propios.

Los tipos que ya tenían su quieto (a dos manos, arco, arma de fuego) lo conservan y solo ganan el caminar.

### 4. Daltonismo

`tests/test_paleta.gd` mide ahora también la **tela natural y la armadura contra cada equipo** (ΔE de 18 con los equipos 1–4 y de 14 con los 5–8, en visión normal y en la del modo) y la **faja apagada del aldeano** entre los equipos 1–4 (15, en las cuatro visiones).
- La primera vez falló en 79 pares: los pardos naturales caen sobre el ciruela en tritanopía, sobre el coral y el salmón en protanopía, y sobre la mostaza y el oliva en tritanopía.
- **Arreglo:** en los modos para daltonismo la tela va más gris (`legibilidad.daltonismo.tela_sat` 0,3) y en tritanopía, un gris claro único (`tela_fija`). El material se cachea por equipo y modo.
- **Resultado: PALETA OK.** Peor caso: 15,2 (oliva contra cuero, visión normal) y 17,6 en la faja.

## Pruebas

Ver [`pruebas/`](pruebas/).

- `test_determinism`: **OK**, hash 3519689149, el mismo de antes (solo imagen) ([determinismo.txt](pruebas/determinismo.txt)).
- `civ_smoke` sin errores, `iconos` OK (816 grillas), `grilla` OK, `test_paleta` **OK** con las reglas nuevas ([pruebas/](pruebas/)).
- `tests/combate_vista.gd` no existe en el repositorio: no se corrió.
- Autotest con ventana (`--civ=etiopia --terreno=llano`): **AUTOTEST: OK** a la primera ([autotest_etiopia.txt](pruebas/autotest_etiopia.txt)); captura del comienzo revisada.
- 200 soldados del Tawantinsuyu (`tools/aldeanos_animados.gd --modo=fps --soldados=200 --aldeanos=0`), en la misma tanda, con la PC compartida con otros agentes: **39,0 FPS** de mediana con legibilidad contra **41,1** sin ella (`--legibilidad=0`), un 5 % menos (las piezas y las armas más grandes, y el shader con regiones). La vista: 7,91 contra 7,88 ms ([fps_despues.txt](pruebas/fps_despues.txt), [fps_antes.txt](pruebas/fps_antes.txt)). Los números absolutos están por debajo de los del proceso 70 porque la máquina estaba cargada.

## Tropiezos

- **El script de Godot del scratchpad lo pisó otro agente**: el scratchpad es el mismo para los dos. Mis primeras corridas (la «antes» de Etiopía, tres `--import`) fueron al proyecto de otro (`open-age-merge72`), por eso la importación «no hacía nada». Se pasó a un script propio con `--path` absoluto y se borró lo que había quedado allá.
- Las imágenes de regiones (`_regiones.png`) agregaban 7 MB al repositorio y una textura por modelo en la placa. Se cambiaron por el color de los vértices, armado al cargar.
- La primera versión metía las regiones en el alfa de la máscara: cada máscara pasaba de 450 KB a 1,4 MB (33 MB en total). Se descartó.
- Las armas, con el antebrazo adelante, quedaban **para abajo** (la lanza con la punta en el suelo): el +y del `handslot` apunta al revés en esa pose. Se probaron seis giros de muñeca en la vitrina; el de 180° deja la maza y la lanza paradas.
- La prueba de daltonismo nueva encontró que los pardos naturales se confunden con equipos de los modos para daltonismo (ver la sección 4).
- El catálogo 3D estaba desactualizado (el generador no se había vuelto a correr desde el proceso 71) y contaba los niveles de detalle del proceso 70 como «GLB sin uso». El generador ahora los junta con su modelo.

## Lo que queda

- Las figuras de KayKit siguen con la ropa de antes (tela con faja del equipo).
- Palmares: el escudo de palma y el facão como piezas propias (hoy, maza y escudo redondo).
- Con créditos de Meshy: rehacer los 23 soldados con la armadura en la hoja y el rojo solo en el tabardo (`docs/catalogo-3d.md`, prioridad alta; la receta de la hoja está en cada soldado).

## Cómo repetirlo

```sh
python3 tools/regiones_equipo.py <modelo>.glb /tmp/regiones.png        # medidas de cabeza y pecho (y una imagen para mirar)
godot --path . -s tools/legibilidad.gd -- --modo=fila --civ=etiopia --rival=etiopia --terreno=llano --nofog --mute [--antes]
godot --path . -s tools/legibilidad.gd -- --modo=mezcla --civ=guaranies --rival=guaranies --terreno=llano --nofog --mute
godot --path . -s tools/legibilidad.gd -- --modo=batalla_grande --civ=mapuches --rival=etiopia --terreno=llano --nofog --mute
godot --path . -s tools/aldeanos_animados.gd -- --modo=tropas --accion=quieto|caminar
python3 proceso/77-legibilidad-soldados/hojas.py                          # las imágenes de este README
python3 proceso/66-todo-en-3d-local/catalogo.py                           # el catálogo 3D
```

Para volver atrás: `legibilidad.activo: false` (o `--legibilidad=0` en `aldeanos_animados.gd`, `--antes` en `legibilidad.gd`).

## Commits

- Proceso 77: legibilidad de soldados y aldeanos (regiones del color del equipo, tela natural, armadura pintada, piezas, armas grandes en alto, daltonismo y catálogo)

# 121 · Estandartes de tela y emblema del jugador (2026-12-18)

## Pedido

La respuesta del autor a **C-163** (2026-12-18): «La bandera del centro es malísima comparada con lo que tiene AoE como parte del modelo. Además tiene objetos que aparecen en el centro que son customizables por jugador; el resto lo veo bien.»

Equipo de arte e interfaz con los historiadores. **Solo imagen e interfaz: el hash no cambia (827098674).**

1. **Estandartes integrados en el centro de cada pueblo** (todas las edades): telas con forma, viento y color del equipo, con dibujos de la tradición textil de cada uno, revisados por los historiadores y sin nada sagrado. Otra vez la prueba de lectura a ciegas de `proceso/118` para los centros (meta: 90 % o más). La misma tela en los demás edificios de producción.
2. **Emblema del jugador:** de 12 a 20 emblemas simples y no sagrados; se elige en la partida personalizada y en Opciones; se ve en los estandartes, en las banderas de los demás edificios, en el puntaje y en las barras del observador; en red viaja con la preparación de la partida.
3. Tomas de cerca de los seis centros antes y después, el selector de emblemas y una base en dos colores con dos emblemas.

## En corto

| | Antes (118) | Después (121) |
|---|---|---|
| Bandera del centro | mástil suelto atrás, con una caja de color | **paños colgados del frente** (o del cerco), **bandera en el techo** y pendones en la plaza, con la tela de cada pueblo, viento y el emblema del jugador |
| Demás edificios de producción | caja de color en la esquina | bandera de tela en un asta, la misma tela y el mismo emblema |
| Emblema del jugador | no había | **18**, elegidos en Opciones, en la partida personalizada y en la sala de red; la IA recibe uno de la semilla, sin repetir |
| Prueba de lectura a ciegas (24 recortes en grises) | 24 de 24, seguridad 2,33 | **24 de 24, seguridad 2,92**; los seis centros, 6 de 6 |
| Hash | 827098674 | **827098674** |

## Las tomas

Antes y después, en la edad IV (cámara de cerca, el mismo centro y la misma semilla):

![Centros, antes y después, edad IV](img/centros_antes_despues.jpg)

Lo mismo en la edad I (el centro etíope de la I es la tienda real: sin paño colgado de la lona, con dos pendones a los lados de la entrada):

![Centros, antes y después, edad I](img/centros_antes_despues_e1.jpg)

Los seis, más grandes, en la IV:

![Los seis centros en la edad IV](img/centros_edad4.jpg)

Las telas (el campo azul o rojo es el del equipo; ahí va el emblema):

![Las telas de cada pueblo](img/telas.jpg)

Los emblemas, sobre dos colores de equipo:

![Los 18 emblemas](img/emblemas.jpg)

El selector en la partida personalizada (columna «Emblema»; está también en Opciones → Interfaz → «Tu emblema» y en la sala de red):

![El selector de emblemas](img/selector_emblema.jpg)

Una base etíope de la edad III con dos colores y dos emblemas (arriba azul con el escudo; abajo rojo con el elefante). El puntaje de arriba a la derecha muestra el emblema de cada jugador:

![Una base en dos colores y con dos emblemas](img/base_dos_equipos.jpg)

## Paso a paso

### 1. Las piezas de tela (Blender)

`tools/murallas/estandartes.py` arma tres piezas con su vara o su asta → `assets/generados/estandartes/estandartes.glb`:

| Pieza | Qué es | Triángulos |
|---|---|---|
| `colgante` | paño colgado de una vara contra el muro, con dos cordones al clavo | 326 |
| `pendon` | paño colgado de un travesaño en lo alto de un asta: en la plaza o en el techo | 308 |
| `bandera` | bandera de asta, sujeta por un lado | 246 |

El remate es una perilla lisa: ni cruz, ni media luna, ni rueda. La tela tiene UV (u a lo ancho, v desde donde se sujeta), y el viento la mueve más lejos de la vara.

### 2. Las telas de cada pueblo

`tools/murallas/telas.py` dibuja una tela por pueblo (256 × 384): el color de la tela y su borde (flecos, dientes o punta) en el alfa, y una máscara para el campo del equipo. El campo es grande, como en el AoE4: el color se lee de lejos. Lo propio de cada pueblo va en las guardas y en el borde de abajo:

| Pueblo | Tela | Borde |
|---|---|---|
| Tawantinsuyu | cumbi con una hilera de tocapu arriba y otra abajo, en cochinilla, amarillo, negro y algodón | flecos alternados |
| Mapuches | guardas laterales de ñimin (rombos escalonados en cadena) en negro, crudo y rojo | flecos negros |
| Guaraníes | paño de algodón crudo con líneas rojas y negras (las de la cerámica tupiguaraní) y el zigzag de la cestería | dientes |
| Etiopía | algodón blanco con tibeb arriba y abajo (rombos y triángulos en rojo, azul y oro) | zela (flecos blancos) |
| Palmares | paño de rafia con la trama a la vista, guardas de cuadros y zigzag en pardo y rojo de tukula | fleco largo de rafia |
| Ayutthaya | seda con rombos de ikat (de bordes corridos) en rojo, añil y oro, e hilos de oro a los lados | punta (banderín largo) |
| Rivales de la IA | guarda lisa oscura | flecos |

### 3. El sombreado

`src/game/shaders/estandarte.gdshader`: la tela del pueblo, el color del equipo donde dice la máscara, el emblema del jugador adentro de su caja (claro u oscuro según el color del equipo), el viento (dos ondas, con una fase por edificio), una sombra de pliegue que se mueve y luz que pasa a través de la tela. El asta y los cordones toman la piel de las señales (`Senales`).

### 4. Dónde va cada pieza

`src/game/estandartes.gd` y `data/arte_estandartes.json`. No hay coordenadas a mano por modelo: **un rayo encuentra el muro o el techo**.

- `en: frente`: un rayo desde adelante, a la altura `y` (fracción del alto del modelo), encuentra el muro (o el cerco: en la empalizada guaraní los paños cuelgan de la estacada) y cuelga la vara ahí.
- `en: techo`: un rayo desde arriba planta el asta en el techo.
- `en: suelo`: la planta en la huella.

Los lugares se buscan en el marco propio del modelo, una vez por modelo: valen para todas las edades y tamaños. El renglón `centro` (dos paños al frente y la bandera en el techo) sirve a los centros de los seis pueblos y de los rivales; `modelos` pisa a los que lo necesitan: el lof mapuche (dos pendones a los lados de la plaza y una bandera, sin nada colgado de las rukas), la tienda real etíope de las edades I a III (pendones a los lados de la entrada), la sala etíope de la IV (paños del piso alto) y la sala siamesa (pendones al pie de la escalinata). Los demás edificios de producción, los hitos y la maravilla llevan la **bandera de tela** donde antes iba la caja (`produccion`).

**El mástil suelto se fue** (`data/arte_siluetas.json → papeles.centro`); el fogón de la plaza queda.

### 5. El emblema

- `data/emblemas.json`: 18 emblemas, cada uno con la nota de los historiadores. `tools/murallas/emblemas.py` dibuja cada uno con primitivas, escribe un SVG por emblema (`assets/generados/estandartes/emblemas/<id>.svg`) y la hoja PNG que lee el sombreado (6 × 3 celdas de 128).
- `src/game/emblemas.gd`: lo elegido gana; a quien no elige (la IA, los otros en una partida a medida) le toca uno de la semilla, sin repetir mientras alcancen. Los neutrales no llevan.
- **Dónde se elige:** Opciones → Interfaz → «Tu emblema» (`user://opciones.cfg`, `interfaz/emblema`); la columna «Emblema» de la partida personalizada (por jugador; «Al azar» es el de Opciones para «Vos» y el de la semilla para la IA); la sala de red (cada uno el suyo).
- **Por dónde viaja:** en los argumentos de la partida (`emblemas`, también `--emblemas=3,7`), en la meta de las repeticiones y en los guardados. En red va en `hola` y `elijo` (campo opcional: un cliente sin él sigue andando) y en los argumentos que manda el anfitrión. **No es estado de la simulación.**
- **Dónde se ve:** los estandartes y las banderas, el puntaje (F8: un cuadrito con el color y el emblema antes del nombre) y el observador (en los estandartes de los bloques, de las tiras y de la tarjeta final).

## La prueba del jugador nuevo

La misma de `proceso/118` (las 24 tomas de su «después», ahora con las telas y sin mástil; `lectura.py`), con otro jugador nuevo a ciegas y otro orden. Respuestas: [`pruebas/lectura.json`](pruebas/lectura.json); puntaje: [`pruebas/lectura.md`](pruebas/lectura.md).

**24 de 24 (100 %)**, seguridad media **2,92** (en 118 era 2,33). Los seis centros, 6 de 6, cinco con seguridad 3. Lo que dijo de los centros: «tall flag carrying an emblem, a fire pit… the main hub», «several standards on poles», «a big emblem flag… clearly the main building», «banners, a fire pit and a busy yard». El estandarte se nombra en los seis. Los cuarteles subieron a seguridad 3: su bandera de tela ayuda.

![La hoja de la prueba, en grises](img/hoja_lectura_grises.jpg)

## Notas de los historiadores

Un panel aparte (agente sin el contexto del diseño) revisó la primera vuelta de las telas y los emblemas. Se cambió:

- **Trenza (Palmares):** los cuatro lazos en cruz se leían como cruz o como el cosmograma kongo. Ahora es una **trenza lineal**.
- **Lanzas (común):** en aspa recordaban la cruz de Borgoña de la bandera española. Ahora son **paralelas, sin travesaño**.
- **«Kuba» → `rafia`:** el reino kuba (Kasai) no fue origen de Palmares; se atribuye al paño de rafia del Kongo y Loango (*libongo*), que también fue moneda [verificar: Martin 1986; Vansina].
- **Tela etíope:** verde, oro y rojo juntos se leían como la tricolor de hoy: **sin verde**.
- **Tela inca:** una hilera de cuadros de muchos colores puede leerse como wiphala: **menos colores** (sin verde).
- **Tela guaraní:** el *typoi* es ropa de las misiones (colonial): ahora es «paño de algodón», y las líneas de urucum y genipa llevan [verificar] (se documentan sobre todo como pintura del cuerpo).
- Citas corregidas: Frame 2007 (*Revista Andina* 44), Willson 1992 (*Textilería mapuche*). Llevan [verificar] el tibeb multicolor (siglos XIX y XX), el cuero del escudo etíope (búfalo o hipopótamo), el nombre de Palmares por las palmeras, el ikat en Ayutthaya (más propio de Isan y Laos; la corte usaba mucha tela india) y el origen kongo y mbundu del quilombo (Anderson 1996; Gomes 2005).
- La mazorca queda como emblema común (en Etiopía y Siam el maíz llega en los siglos XVII y XVIII).
- **Nada sagrado:** ni chakana, ni inti, ni kultrun, ni wünelfe, ni rewe, ni dikenga, ni nkisi, ni loto, ni rueda, ni naga, ni león de Judá, ni banderas de hoy (ni el wenufoye). Los centros del tocapu y del ñimin son un cuadro, no una cruz. `tests/emblemas.gd` lo controla por nombre.
- Cada pueblo tiene al menos dos emblemas propios (Tawantinsuyu 4, Guaraníes 3, Palmares 3, Mapuches, Etiopía y Ayutthaya 2): si se cambia uno de esos tres últimos, hay que reponerlo.

## Rendimiento

Cada centro suma de 3 a 5 piezas (250 a 330 triángulos cada una) y cada edificio de producción, una (antes, una caja). Los rayos se tiran una vez por modelo (y por tamaño del cerco), no por edificio. El viento va en el sombreado de vértices.

## Tropiezos

- **El equipo blanco.** El asta usa el sombreado de las murallas (`kit_muro`), que declara antes otros tres parámetros por instancia. Los parámetros por instancia van **por índice**: el «equipo» de la tela leía el «tinte» del otro (blanco). Con `instance_index(3)`, el mismo lugar que en `kit_muro`.
- **El paño adentro del techo:** a 62 % del alto, el rayo del centro inca daba en el alero. Los paños van al 36 %.
- **La empalizada guaraní tapaba los paños** del muro de la casa, porque el cerco se arma aparte. Ahora el centro arma sus estandartes al final y los rayos ven el cerco: los paños cuelgan de la estacada.
- **El balcón etíope:** el rayo daba en el toldo del balcón de las audiencias y el paño quedaba en el aire. La sala de la IV tiene sus lugares propios (piso alto).
- **Rehacer los lugares en cada edad** (el modelo cambia de escala) habría trabado un cuadro. Se buscan en el marco propio del modelo, una vez.
- El primer `--import` de la copia de trabajo se cayó (señal 11 en `propagate_notification`). Se copió el `.godot` del repo y se reimportó.
- `red` falló una vez en el caso `reconexion` (el cliente recuperó en el tick 298 y la prueba pide 300 o más; los hashes iguales): fue la carga de la máquina, con torneos de otras etapas. Al repetirla, **OK**.

## Pruebas

| Prueba | Resultado |
|---|---|
| `test_determinism` | **hash 827098674**, el mismo de `main` ([salida](pruebas/test_determinism.txt)) |
| `civ_smoke` | OK ([salida](pruebas/civ_smoke.txt)) |
| `test_opciones` | OK ([salida](pruebas/test_opciones.txt)) |
| `test_paleta` | OK ([salida](pruebas/test_paleta.txt)) |
| `iconos` | 969 grillas, 148 íconos, OK ([salida](pruebas/iconos.txt)) |
| `siluetas` | OK: ahora controla además que cada centro lleve sus estandartes con el emblema del jugador y cada edificio de producción su bandera de tela ([salida](pruebas/siluetas.txt)) |
| `emblemas` (nueva) | OK: 12 a 20 emblemas con su SVG, su celda y su nota; el reparto sin repetir en tres semillas; lo elegido gana; las telas y las piezas; el emblema en la partida a medida y en la validación de la red ([salida](pruebas/emblemas.txt)) |
| `red` | OK en la segunda vuelta (ver «Tropiezos») ([salida](pruebas/red.txt)) |
| `red_relevo` | OK ([salida](pruebas/red_relevo.txt)) |
| Autotest con ventana (`--civ=etiopia --terreno=llano`) | **AUTOTEST: OK**, 273 controles, sin SCRIPT ERROR ([salida](pruebas/autotest.txt)); captura de control: [shot](pruebas/shot_etiopia.jpg) |

## Herramientas

- `capturas.py`: el centro solo, de cerca (`--tipos=centro`), por pueblo y edad.
- `hoja.py`: la grilla de los seis y el «antes y después».
- `lectura.py`: las 24 tomas de la prueba de `proceso/118`, los recortes a ciegas, el puntaje y la hoja en grises.
- `pruebas.sh`: las pruebas, una a la vez, con el lanzador privado.
- `--emblemas=i,j` en la línea de comandos; `--desplegar_emblema` (con `--abrir=partida`) abre la lista para las capturas.

## Consultas

- **C-164** · ¿Se aprueban los estandartes de tela y los 18 emblemas?

## Commits

- Proceso 121: arranque.
- Proceso 121: estandartes de tela en el modelo del centro, telas por pueblo, emblema del jugador (en curso).
- Proceso 121: lugares en el marco del modelo, cerco en los rayos, revisión de los historiadores.
- Proceso 121: tomas, prueba de lectura, pruebas y documentos.

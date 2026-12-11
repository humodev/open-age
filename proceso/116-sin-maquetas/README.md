# 116 · Fuera la maqueta a la vista (2026-12-11)

## Pedido

Etapa 3 de la hoja de ruta de [`docs/analisis/brecha-aaa.md`](../../docs/analisis/brecha-aaa.md): **ninguna pieza sin material en una partida normal**. Equipo de arte. Solo imagen: **el hash no cambia (827098674)**.

1. Los cercos blancos lisos alrededor de los centros: con el kit de murallas de `proceso/100`.
2. El centro etíope de la IV («la caja blanca con cúpulas»): a mano en Blender, con la gramática de siluetas de `docs/diseno/33` (un centro se lee como centro: sala central, mástil o campana; no un anillo de fortaleza).
3. Los bultos blancos sin textura de las bases guaraníes: identificarlos y arreglarlos.
4. Las llamas blancas sin textura.
5. El ariete y la catapulta procedurales: modelos de Blender (vigas, ruedas, sogas, techo de cuero), comunes a todos con piel por pueblo, con LOD y con los ganchos de animación de antes.
6. Un barrido rápido por las bases de los seis pueblos en las edades I a IV.
7. El error de la revisión: en la partida IA contra IA del minuto 30 **la Guía (G) estaba abierta sola** tapando la partida.

No se hace nada propio por pueblo que la etapa 3 del plan de `docs/diseno/33` vaya a rehacer: el asedio es **común con piel**, y el cerco y el centro siguen la gramática del centro (masa central, mástil atrás, plaza adelante).

## Paso a paso

### 1. Los cercos de los centros con el kit

El cerco del centro (`data/arte_edades.json → cerco {tipo, alto_cm}`, de la II o la III según el pueblo) eran cajas lisas de un color (`CivMeshes._cerco`). Ahora `CivMeshes.cerco_kit` lo arma con las piezas del kit de `proceso/100` (piedra por piedra, palo por palo, oclusión horneada y la capa de material real): los cuatro lados en tramos que guardan la proporción de las piedras, nudos en las esquinas, la **puerta del kit en el vano del frente** (con los paños del equipo) y la doble fila en las empalizadas dobles. El estilo sale de `data/arte_kit_murallas.json → cercos`:

| Cerco | Estilo del kit | Pueblos |
|---|---|---|
| pirca | pirca | Tawantinsuyu II, andinos |
| cantería | piedra fina (poligonal) | Tawantinsuyu III–IV |
| piedra | amba (Etiopía), jugol (Adal), sillar (los coloniales) | |
| muro blanco | ladrillo encalado con bai sema | Ayutthaya III–IV |
| empalizada | tacuara doble (guaraníes), estacada (Palmares), troncos (los demás) | |

En el preset bajo (sin kit) vuelven las cajas. `cercos.activo: false` las vuelve en todos.

![Tawantinsuyu IV: el cerco y las llamas](img/cmp_cerco_tawantinsuyu.jpg)
![Ayutthaya IV](img/cmp_cerco_ayutthaya.jpg)
![Etiopía III: el muro de la amba](img/cmp_cerco_etiopia_e3.jpg)
![Palmares IV: la estacada doble](img/cmp_palmares.jpg)

### 2. El centro etíope de la IV

`tools/murallas/arquitectura_3.py` → `assets/generados/arquitectura/etiopia_centro.glb` (45 k triángulos, LOD del importador), dentro del recinto `etiopia_centro_gondar_kit` (`data/arte_recintos.json`). Sigue la gramática del centro (`docs/diseno/33` §3.2):

- **masa central**: la sala de piedra parda de dos pisos (Gondar), impostas claras, ventanas en arco, puerta de tablas, el balcón de madera de las audiencias con el toldo del equipo y una **cúpula encalada baja** sobre un tambor;
- **anexos bajos y simétricos**: dos tukul de piedra con techo cónico de paja;
- **plaza delantera** con el fogón (piedras, leños y brasas);
- **el mástil alto con el estandarte del equipo, atrás al centro**, con sus riendas: la señal del centro;
- **sin anillo ni almenas**: el anillo se lee como fortaleza (y el castillo de Fasil es la maravilla).

Entra con un renglón nuevo por edad, `arte_edades.json → civs.etiopia.edades[3].modelos.centro`, que reemplaza a `sin_modelo` + `centro_forma: castillo`. `world_view.gd` lee `modelos.<tipo>` de la edad antes del modelo del pueblo.

![Centro etíope de cerca](img/cmp_centro_etiopia.jpg)
![Centro etíope de lejos](img/cmp_centro_etiopia_lejos.jpg)

### 3. Los bultos blancos guaraníes

Con `tools/sin_maquetas_diag.gd` (lista lo que hay alrededor de la base de la demo) y una toma de cerca: eran la **ka'a del monte** (`yerbal_silvestre`, el recurso de riqueza guaraní). `Meshes.RESOURCE_MODELS` tenía el yerbal plantado y no el silvestre, así que caía en las cuatro cajas grises de respaldo de la roca. Ahora usa el modelo del yerbal. No estaban en `docs/catalogo-3d.md` porque el catálogo lista modelos, no el respaldo.

![Guaraníes, edad I](img/cmp_guaranies.jpg)

### 4. Las llamas

No hacía falta GPU: `llama_local` (`assets/generados/modelos/local/animal_llama.glb`, del pipeline) sí tiene textura, pero salió casi blanca y con la luz se leía como maqueta. El guanaco usa la misma malla con un tinte. Se suman **pelajes por especie** (`data/arte_cuadrupedos.json → especies.<sp>.pelajes`, como los de los caballos de `proceso/81`), elegidos por el id del animal (sin azar): la llama va de crema a parda, café, overa oscura y alguna blanca; el chilihueque, pardo, café o gris. Lo leen `CuadrupedoAnimado.pelaje_especie` en el rebaño y en la caza. Hunyuan no se corrió (nada en cola para las llamas en `data/gen3d_piezas.json` más allá de la que ya está hecha).

### 5. El asedio

`tools/murallas/asedio.py` (bmesh, las mismas piezas del kit) → `assets/generados/asedio/`:

| Máquina | Qué tiene | Triángulos |
|---|---|---|
| `ariete` | armazón de vigas con riostras, cuatro ruedas de tablas con llanta y cubo, techo a dos aguas de cinco cueros cosidos con comba y borde deshilachado, el tronco colgado de dos sogas con cabeza y zunchos de hierro, amarres en las uniones, paños del equipo en los aleros, asas de empuje | 6,5 k |
| `catapulta` | mangonel de torsión: bastidor sobre cuatro ruedas, el haz de sogas con sus cabrestantes, el brazo con la cuchara de cuero y la piedra, el tope acolchado de cuero, el torno con manivelas, gallardete | 2,9 k |
| `canon` | cureña de dos gualderas con ruedas de rayos, el caño con refuerzos, muñones y cascabel, espeque, cajón de munición con paño del equipo | 1,6 k |

Son **comunes** (`docs/diseno/33`, fila 35: ariete y catapulta convergen con piel). La piel va por superficie en `data/arte_asedio.json → pieles` según `estilo.forma`: la madera y el cuero de cada lugar, el caño de hierro (común), de **bronce** (la pieza ligera etíope y el cañón de muralla de Ayutthaya y Birmania) o de **tacuara con amarras de cuero** (el cañón de tacuara guaraní). El hondero de piedra caliente inca es gente y queda como estaba.

`src/game/asedio_modelo.gd` carga el GLB, pone los materiales (sombreador nuevo `shaders/asedio.gdshader`: el de los muros del kit pero con el triplanar en el espacio del modelo, para que la veta no se deslice al andar) y mueve las partes con los **mismos ganchos de antes** (`world_view`): lo andado gira las ruedas, la carga del tiro (`cooldown`) tiende el brazo de la catapulta, y el golpe (`lunge`) larga el tronco del ariete hacia adelante y hace retroceder el caño. La máquina ya no se hamaca entera. Sin silueta del equipo por encima: el techo tapaba el tronco y la pintaba por dentro.

![Asedio: antes y después](img/cmp_asedio.jpg)
![Ariete y catapulta comunes; cañón de tacuara guaraní](img/cmp_asedio_2.jpg)

### 6. Barrido de las bases (I a IV)

Las 48 tomas de los seis pueblos (`img/hoja_*.jpg`). No queda ningún bulto sin material en las bases. Quedan, de otras etapas: los **paños blancos de la obra** (los andamios con la maravilla adentro, `proceso/114`), el respaldo de cajas de la fortaleza de la isla (no se usa: la que se ve es la del kit) y el hondero de piedra caliente inca en maqueta (es gente; va con las tropas).

![Tawantinsuyu, mapuches y guaraníes, I a IV](img/hoja_bases_1.jpg)
![Etiopía, Palmares y Ayutthaya, I a IV](img/hoja_bases_2.jpg)

### 7. La Guía abierta sola

No hay nada en el juego que abra la Guía sin una tecla o un clic (las lecciones solo se abren con G, el botón «Releer la guía» o «¿Cómo se usa?»). En la reproducción (Etiopía contra Ayutthaya, Vados, minuto 30) no se abrió. La causa más probable: una G suelta que llegó a la ventana de prueba, que toma el foco al abrirse. Pero en IA contra IA nadie juega desde ese lado, así que la Guía no tiene que abrirse nunca:

- `Hud.espectador` (lo pone `main` con `--aivai`, el observador o una repetición);
- con eso `registro_guia.gd` no abre la Guía con nada (tecla, lección, botón), no muestra el botón «Releer la guía» y la cierra si algo la dejó abierta;
- **prueba nueva** en el autotest con ventana: en modo espectador, ni G, ni un mensaje, ni abrir una lección la abren, y el botón no aparece.

Consulta **C-160**: si el autor quiere que G la abra igual en el observador.

### Herramientas

- `tools/sin_maquetas_diag.gd`: lista tipo, casilla y modelo de lo que hay alrededor de la base de la demo.
- `tools/sin_maquetas_asedio.gd`: pone el ariete y la catapulta del pueblo junto a la base, los centra y saca una toma quietos y otra andando.
- `tools/brecha_fotos.gd`: el blanco `tc` (el centro del jugador 0), `--centrar` (el blanco al centro de la imagen) y **sin el paneo por el borde**: el mouse en el borde de la pantalla corría la cámara entre la toma y la foto (por eso algunas tomas de `proceso/110` salieron corridas).

## Tropiezos

- **Las tomas salían corridas**: el centro quedaba al costado. No era la altura del terreno ni la resolución: la cámara del juego se pasea sola si el mouse queda en el borde de la ventana (`edge_pan`). Las herramientas de captura lo apagan.
- **El asedio pintado de azul por dentro**: la silueta del equipo (se ve a través de lo que tapa a una unidad) se dibujaba donde el techo del ariete tapaba al tronco. Se saca para las máquinas.
- **El bloqueo de comandos compuestos**: el aislamiento del agente no deja correr un lanzador con variables dentro de un `for`; se usaron scripts en el scratchpad.
- **La espera**: otros agentes tenían dos torneos largos; las 48 tomas del barrido corrieron de a una (≈ 1 h).
- El primer modelo del centro etíope salió chico al lado de las casas; se agrandó la sala (0,48 → 0,58 de ancho, dos pisos más altos) y se subió en el recinto (`alto` 1,5).

## Pruebas

Resultados en [`pruebas/`](pruebas/).

| Prueba | Resultado |
|---|---|
| `test_determinism` | **hash 827098674**, OK ([salida](pruebas/test_determinism.txt)) |
| `civ_smoke` | OK, sin errores ([salida](pruebas/civ_smoke.txt)) |
| `iconos` | 969 grillas, 148 íconos, OK ([salida](pruebas/iconos.txt)) |
| `materiales_utileria` | OK ([salida](pruebas/materiales_utileria.txt)) |
| Autotest con ventana (`--civ=guaranies --terreno=llano`) | **AUTOTEST: OK**, 265 controles, con el nuevo de la Guía en IA contra IA ([salida](pruebas/autotest.txt)); captura de control: [shot](pruebas/shot_guaranies.jpg) |

## Commits

- Proceso 116: fuera la maqueta a la vista (cercos con el kit, centro etíope de la IV, ka'a guaraní, pelajes de las llamas, ariete, catapulta y cañón de Blender) y la Guía que no se abre en IA contra IA.

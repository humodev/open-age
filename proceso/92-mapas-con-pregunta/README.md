# 92 · Mapas con pregunta (2026-12-10)

## Pedido

> C-141 a (respuesta del autor): «Los cinco, con el bioma elegible aparte». `docs/diseno/32`, N6: cinco mapas definidos por la pregunta que le hacen al jugador, cada uno con cualquier bioma, con forma (no una llanura), justos para 2 a 8 jugadores, con validador, menú, IA que no se traba y torneo de estilos por mapa para ver que mapas distintos favorecen estilos distintos.

Lo miran los **expertos de AoE** (diseño de mapas), el **equipo de arte** y los **historiadores** (biomas por región).

## Los cinco mapas

| Mapa | Pregunta | Qué lo hace |
|---|---|---|
| **Pampa abierta** (`pampa`) | ¿Atacás temprano? | Lomas suaves, arroyos de agua baja que se vadean por las costuras (la mediatriz entre bases vecinas), una laguna por costura, isletas de monte y pocos peñascos. Nada frena ni esconde |
| **Cerro del medio** (`cerro`) | ¿Quién tiene la altura? | Cerro de tres niveles al centro con paredes de peña y **una subida por base** (con 2 jugadores, también por las costuras), estribos con cresta de peñas que arman un valle por base. **Un solo sitio, en la cima**, y neutral (no Lalibela: el consejo de `diseno/32` pide que ningún lugar sagrado vivo sea el único sitio) |
| **Río con vados** (`vados`) | ¿Por dónde se cruza? | Ríos anchos por todas las costuras; se cruzan solo por el **vado del centro** (isla con el sitio), una **isla al medio** de cada río (sitio y arcilla disputada) y una **isla de afuera** (piedra). Barrancas cortadas y monte de galería lejos de los cruces |
| **Monte cerrado** (`monte`) | ¿Dónde te esconden? | Monte espeso (82 % × bioma) que hace muralla, **picadas** de 3–4 casillas de cada base al centro y en anillo, claros con los sitios y las vetas, lagunas en el monte. Claro de 27 casillas alrededor de cada base |
| **Riqueza al medio** (`riqueza`) | ¿Cuánto arriesgás? | Casa pobre (piedra y arcilla al 55 %); **hoya** al centro rodeada de barrancas con pasos por cada base y cada costura, con vetas ricas (1600) y caza grande por base; vetas lejanas ×2,2 en los bordes |

Biomas (`reglas.json → biomas`, la piel, aparte del mapa; los historiadores eligieron la región de cada uno con `proceso/78`): **Andes** (queñua, molle, ichu; suelo seco), **Wallmapu** (coigüe, pewen, helechos), **Mata atlántica** (pindó, kuri'y; monte ×1,25), **Tierras altas etíopes** (enebro, acacia de copa plana; más lomas) y **Llanura siamesa** (yang, bambú, palma de azúcar). El bioma retoca la forma (`bosques_pct`, `lomas_delta`) y pone la imagen: ambiente (`ambiente.json`, cada bioma parte de un mapa con `"como"`), vegetación (`arte_vegetacion.json → por_terreno`), suelo, fauna y feria. «Al azar» elige el bioma de alguno de los pueblos de la partida, con la semilla.

## Paso a paso

1. **Generador por marco de base** (`src/sim/sim_formas.gd`, nuevo). Cada casilla se mide desde la base más cercana: *adelante* hacia el centro, *costado* sin signo (la forma es simétrica de los dos lados del eje y empalma en la costura con la de la vecina), distancia al centro, a la costura y a la base, en coordenadas dobles y décimas de casilla. Con 2 jugadores la casilla del lado de la base 1 se mide como su espejo: simetría puntual exacta. Ruido entero de `Sim` (`_vnoise`, `_lattice`) muestreado en ese marco. Solo enteros; determinista.
2. **Las cinco formas** con sus números en `reglas.json → terrenos.<t>.forma` (ninguno en el código). Relieve, agua y peñas antes de las bases; el monte (`plant`) al final, con dos casillas de aire alrededor de vetas, sitios y edificios.
3. **Sitios y vetas disputadas** sobre las costuras, en los claros e islas que deja la forma (`place_sites`, `place_contested`), en lugar de los lugares fijos de antes que con un río caían en la orilla de uno solo.
4. **Picadas automáticas**: si algo (veta, sitio, base, mercado) queda encerrado por el monte planeado, se abre el camino más corto sacando árboles del plan.
5. **Pasillos de equidad**: la subida de cada base al centro y el camino a los sitios de sus dos costuras quedan sin peñas ni monte (ver tropiezos).
6. **Menú** (`partida_a_medida.gd`): los cinco primero, los de antes como «· clásico»; selector **Bioma** (al azar + cinco) y una línea con la pregunta, la descripción y el bioma. `--bioma=` en la línea de comandos; la repetición y la revancha guardan el bioma.
7. **Imagen por piel**: `sim.skin` (el bioma, o el terreno en los clásicos) reemplaza a `sim.terrain` en lo que es solo imagen (`world_view`, `grano_suelo`, `borde_mapa`, ambiente). En los mapas clásicos la piel es el terreno: se ven igual.
8. **Herramientas**: `tests/mapas_validos.gd` (nuevo), `--terreno=`/`--bioma=` en `tools/torneo_estilos.gd`, `tests/salud_ia.gd` y `tools/vista_mapas.gd`; `tools/torneo_mapas_resumen.py` (nuevo).

**Mapas viejos:** los trece siguen, se eligen por nombre y las campañas los usan igual (`campaign_smoke` y `escenarios_caben` OK). Solo el «al azar» cambió: ahora sale uno de los cinco (`reglas.mapas_azar`).

## Capturas

El generador visto de arriba (2, 4 y 8 jugadores; filas: pampa, cerro, vados, monte, riqueza; blanco las bases, magenta sitios y mercados, gris las peñas):

![Generador](img/generador.jpg)

Alejado, en el juego (2 jugadores, dos biomas por mapa):

| | |
|---|---|
| ![Pampa, Andes](img/pampa-andino.jpg) Pampa abierta · Andes | ![Pampa, siamés](img/pampa-siames.jpg) Pampa abierta · Llanura siamesa |
| ![Cerro, Andes](img/cerro-andino.jpg) Cerro del medio · Andes | ![Cerro, etíope](img/cerro-etiope.jpg) Cerro del medio · Tierras altas etíopes |
| ![Vados, siamés](img/vados-siames.jpg) Río con vados · Llanura siamesa | ![Vados, atlántico](img/vados-atlantico.jpg) Río con vados · Mata atlántica |
| ![Monte, atlántico](img/monte-atlantico.jpg) Monte cerrado · Mata atlántica | ![Monte, mapuche](img/monte-mapuche.jpg) Monte cerrado · Wallmapu |
| ![Riqueza, etíope](img/riqueza-etiope.jpg) Riqueza al medio · Tierras altas etíopes | ![Riqueza, mapuche](img/riqueza-mapuche.jpg) Riqueza al medio · Wallmapu |

Ocho jugadores (Río con vados, Mata atlántica) y el cerro de cerca:

![Vados con 8](img/vados-8j-atlantico.jpg)

![Cerro de cerca](img/cerro-etiope-cerca.jpg)

La partida personalizada con el bioma y la pregunta del mapa:

![Partida a medida](img/partida-a-medida.jpg)

## Validador (`tests/mapas_validos.gd`)

5 mapas × 5 biomas × 2, 4 y 8 jugadores × 2 semillas = **150 mapas**. Distancias con un Dijkstra octil desde el borde de cada capital (simétrico: no depende de qué casilla de salida elige cada uno). Mide caminos entre todas las bases, rival más cerca, sitios (cantidad, al del centro y al más cercano), recursos a 30 casillas, lo disputado del medio e inalcanzables. Peor diferencia entre la mejor y la peor base, en %:

| Mapa | Jug. | Caminos | Rival | Sitios | Al centro | Sitio cerca | Recursos (comida/piedra/arcilla) | Medio (vetas, por jugador) | Inalcanzables |
|---|---|---|---|---|---|---|---|---|---|
| pampa | 2 / 4 / 8 | 0 / 0 / 1 | 0 / 0 / 0 | 3 / 5 / 9 | 0 / 2 / 4 | 0 / 0 / 2 | 0 / 0 / 0 | 1 por costura, 1000 | 0 |
| cerro | 2 / 4 / 8 | 0 / 0 / 1 | 0 | 1 | 0 / 2 / 4 | — | 0 / 0 / 0 | 1 por costura, 1000 | 0 |
| vados | 2 / 4 / 8 | 0 / 0 / 1 | 0 / 0 / 2 | 3 / 5 / 9 | 0 / 2 / 4 | 0 / 0 / 3 | 0 / 0 / 0 | 1 por costura, 1000 | 0 |
| monte | 2 / 4 / 8 | 0 / 0 / 1 | 0 / 0 / 1 | 3 / 5 / 9 | 0 / 2 / 4 | 0 / 0 / 2 | 0 / 0 / 0 | 1 por costura, 1000 | 0 |
| riqueza | 2 / 4 / 8 | 0 / 0 / 1 | 0 | 3 / 5 / 9 | 0 / 2 / 4 | 0 / 0 / 1 | 0 / 0 / 0 | 3 por base, 3750 | 0 |

**MAPAS VALIDOS: OK** (umbral 12 % en caminos y sitios, 15 % en piedra y arcilla). Los árboles a 30 casillas se informan pero no fallan: con 8 bases en un mapa cuadrado, las de los lados tienen el monte del borde y las de las diagonales no (hasta 65 %; ya pasaba en todos los mapas para N). Generar un mapa: 0,4–0,7 s con 2 jugadores, 1,5–4,5 s con 8. [Salida completa](pruebas/mapas_validos.txt).

## Torneo de estilos por mapa

`tools/torneo_estilos.gd -- --nivel=experto --minutes=30 --por=2 --hilos=4 --terreno=<mapa>`: los 15 cruces de los seis estilos expertos, 30 partidas por mapa (150 en total, 28–32 min por mapa, un proceso de 4 hilos a la vez). % de victorias de cada estilo (10 partidas por estilo y mapa):

| Mapa | boom | control | fast_castle | hostigador | rush | tortuga | gana más | sitios / conquista / puntaje |
|---|---|---|---|---|---|---|---|---|
| Pampa abierta | **80 %** | 40 % | 20 % | 50 % | 60 % | 50 % | boom | 3 / 1 / 26 |
| Cerro del medio | 50 % | 40 % | **70 %** | 60 % | 60 % | 20 % | fast_castle | **13** / 2 / 14 |
| Río con vados | 60 % | **70 %** | 20 % | 60 % | 50 % | 40 % | control | 2 / 4 / 24 |
| Monte cerrado | 60 % | 60 % | 20 % | 50 % | 50 % | 60 % | boom (empate con control y tortuga) | 1 / 2 / 27 |
| Riqueza al medio | 70 % | 70 % | 10 % | 60 % | 40 % | 50 % | boom (empate con control) | 2 / **7** / 21 |

**El estilo que más gana es distinto en 3 de 5 mapas** (la meta del hito 3 de `diseno/32`). Lo que se lee:

- **Cerro del medio**: 13 de 30 partidas terminan por el sitio de la cima (en los otros mapas, 1 a 3): es el rey de la colina. Gana el que sube rápido de edad (fast_castle 70 %) y la tortuga cae a 20 %: encerrarse no sirve si el otro tiene el cerro.
- **Río con vados**: el control (el que toma y sostiene puntos) sube a 70 % y el fast_castle cae a 20 %: los cruces se defienden.
- **Riqueza al medio**: la mayor cantidad de conquistas (7 de 30): hay que salir a la hoya y ahí se pelea.
- **Pampa abierta**: el boom (80 %) por encima del rush (60 %). El rush gana más que en el cerro o en el monte, pero la pregunta «¿atacás temprano?» todavía la contesta mejor quien no ataca: la IA rush no castiga la codicia como en el AoE4.
- **Monte cerrado**: todo parejo (50–60 %) salvo el fast_castle; el monte frena a todos por igual. Los estilos de emboscada que favorecería todavía no existen en la IA.
- Con 10 partidas por estilo y mapa, un ±15 % es ruido; el cerro y los vados se separan más que eso.

Partidas: `pruebas/estilos-<mapa>.jsonl`; tabla: [pruebas/estilos-por-mapa.md](pruebas/estilos-por-mapa.md).

## Pruebas

- `test_determinism`: **OK**, hash nuevo **599034214** (antes 960404). Cambió porque la partida por defecto no pide mapa y el «al azar» ahora elige entre los cinco; con un mapa clásico por nombre todo sale igual.
- `bench`: 5,11 ms de promedio (presupuesto 100).
- `civ_smoke` (sale Cerro del medio por defecto), `campaign_smoke` y `escenarios_caben`: OK, sin errores.
- `mapas_validos`: OK (150 mapas).
- `salud_ia --terreno=<mapa>` en los cinco y en `llano` para comparar: la IA no se traba en ningún mapa (todas suben a la II salvo Palmares en pampa y vados; ver tropiezos). En `llano` también avisan 4 de 6 (ejército chico, sin mercado al 15): la prueba ya no daba OK antes de esta etapa. [Salida](pruebas/salud_ia.txt).
- Autotest con ventana, `--autotest --civ=etiopia --terreno=cerro --bioma=etiope`: **OK** a la primera.

## Tropiezos

- **El redondeo del giro cierra pasos.** Con 8 bases, las cuñas entre ríos son angostas cerca del centro; un árbol de galería de más en una cuña y de menos en otra mandaba a unas bases a dar toda la vuelta para llegar al sitio del centro (92 contra 218 casillas). Lo mismo con un manchón de monte en el Cerro (95 contra 336) y en la Riqueza (422 contra 508). Arreglo: ni monte ni barrancas donde la tierra entre ríos es angosta (`neck`), y **pasillos limpios** de cada base al centro y a sus dos sitios vecinos.
- **Las vetas del medio encerraban el sitio.** Con 8 vetas a 4 casillas del centro, el sitio quedaba rodeado y se llegaba solo por algunas rendijas. Ahora el radio crece con la cantidad de costuras (`center_r`) y la isla del centro con él.
- **Un sitio en un arroyo.** El sitio de la costura caía en el agua baja de la Pampa y la espiral lo corría a un lado. El claro del sitio ahora seca el agua.
- **Mercados encerrados en el Monte** con 2 jugadores: se ponían después del monte. En los mapas con forma van antes y las picadas llegan a ellos.
- **El validador también mentía.** Medir desde una casilla de salida y hasta la primera casilla libre junto al sitio daba 10 % de diferencia en un mapa exactamente espejado; el círculo de 25 casillas cortaba justo la veta media de piedra (a 25). Pasó a distancias desde todo el borde de la capital y círculo de 30. Y la comida «desigual» era el pueblo (los guaraníes traen más caza): el validador usa un solo pueblo.
- **La simetría se lee.** Con 6 u 8 bases el mapa es un caleidoscopio (`diseno/32` ya lo decía de los mapas para N). Es el precio de la equidad exacta; con 2 jugadores es un espejo diagonal, como los mapas de torneo del AoE4.
- **El relieve se ve poco desde arriba**: 1,7 m por nivel (`world_view.LEVEL_H`, del agente de rendimiento) aplana el cerro en la toma alejada; de costado (captura de cerca) sí se lee.
- **Palmares no llega a la II** en la semilla 901 de salud_ia en Pampa y Río con vados (en llano llega a las 9:18): lo para la incursión temprana del rival en mapa abierto. Queda para el balance.
- `tests/salud_ia.gd` no daba OK ni en `llano` antes de esta etapa (4 de 6 avisos).

## Commits

- Mapas con pregunta: cinco mapas por forma con bioma aparte, validador, menú y torneo por mapa (este).

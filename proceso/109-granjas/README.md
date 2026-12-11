# 109 · Granjas: un campo común, como el AoE4

> **Pedido (2026-12-10):** «Las granjas están bastante mal comparadas con AoE.» En el AoE4 una granja es una parcela con borde claro: hileras de cultivo con alto y volumen que se mecen, tierra arada con surcos, un cerco o borde bajo, una etapa de crecimiento o cosecha que se ve, y el granjero que trabaja a lo largo de las hileras. Se lee de lejos de un vistazo y de cerca se ve rica.
>
> **Cambio de rumbo del autor (en medio de la etapa):** hacer todo distinto por pueblo es demasiado. El AoE4 comparte casi todo (las granjas son iguales para todos) y solo algunos pueblos tienen algo propio. Entonces: **UN sistema de granja común** que se lea igual para todos, que cambie por pueblo solo con parámetros baratos (el cultivo y su color, el tinte de la tierra por bioma), y **a lo sumo uno o dos campos distintos, solo donde respaldan una diferencia de juego**.

Equipo de arte con los historiadores y los expertos en AoE revisando. **Solo imagen: la huella y la simulación no cambian; hash 827098674.**

## 1. Diagnóstico (antes)

Capturas de las seis bases con 20 granjas (`--demo=granjas`, nuevo) a distancia de juego, de cerca y en las lomas:

(Las capturas de antes van a la izquierda en las comparaciones de la sección 4.)

Lo que estaba mal, comparado con la captura del AoE4 (`aoe screens/granja2x2.png`: parcelas con cerco bajo de palos, tierra clara con surcos y matas ralas):

| # | Problema | Por qué se nota |
|---|---|---|
| 1 | Las granjas pegadas forman **una alfombra**: sin borde, solo una raya oscura entre campo y campo | de lejos no se cuentan las granjas |
| 2 | **Tierra marrón lisa** con rayas pintadas, sin relieve ni grano | de cerca parece plástico |
| 3 | Las matas son **brotes chatos** de tres hojas, todas del mismo alto y en fila perfecta | ningún cultivo tiene volumen; el maíz no es más alto que la quinua |
| 4 | Todas las granjas **en la misma etapa** (el ciclo empezaba igual), y el barbecho al dejarla | no se lee qué granja rinde ni cuál se cosechó |
| 5 | El granjero queda **en el borde**, mirando al centro | no trabaja las hileras |
| 6 | Andenes de cajas con el escalón pintado | se leen bien de lejos; el muro es la maqueta (el kit de Blender no los cubre) |

## 2. La decisión: un campo común y dos especiales

Como pidió el autor, y por la misma razón por la que el AoE4 lo hace: **la granja es una pieza de lectura del juego** (dónde está la comida, cuánto rinde, quién trabaja), y eso tiene que leerse igual en todos los pueblos. Lo distinto confunde si no dice algo del juego.

- **Común para todos:** parcela con **lindero** bajo de tierra con pasto y estacas en las cuatro esquinas, **tierra arada** con textura PBR (Poly Haven `farm_soil`, CC0) y **surcos con relieve** que dibuja el sombreador, **matas instanciadas** (una MultiMesh por campo) con alto, viento y **etapas atadas al alimento**, color del cultivo sobre el suelo desde lejos (canopia) y LOD por preset.
- **Lo que cambia por pueblo (parámetros):** el cultivo (forma de la mata, alto, paso entre hileras, colores de hoja, maduro, espiga y rastrojo) y el tinte de la tierra por bioma (el de `ambiente.json → suelo.tierra` y `arte_granjas.json → por_bioma`). Misma silueta y mismo trazado.
- **Distintos, y solo porque respaldan una mecánica:**
  - **Arrozal** (Ayutthaya; `bono_agua_pct`: +25 % junto al agua): agua entre bordos de tierra en cuatro paños y arroz trasplantado.
  - **Andén** (Tawantinsuyu; ya es mecánica: `anden` con `permite_ladera` y `bono_ladera_pct` 60): las terrazas de pirca de `proceso/64` con el suelo y las matas nuevas.
- **No se hicieron:** el kokue guaraní con tocones, la huerta de la ruka, la maresha con bueyes y las palmeras de Palmares. El kokue sí es mecánica (se agota y deja capuera), pero eso ya se ve con el campo común: **las etapas siguen al alimento que queda**, así que el kokue se va cosechando hilera por hilera hasta quedar en rastrojo.

## 3. Cómo

- `data/arte_granjas.json`: todo lo de arriba (colores, medidas, etapas, presets, cultivo por pueblo, especiales). `activo: false` vuelve a los campos de `proceso/64`.
- `src/game/granjas.gd`: material del suelo (por cultivo y bioma), el lindero y las estacas (otra superficie de la misma malla del suelo, que sigue el terreno), las matas en MultiMesh con `INSTANCE_CUSTOM` (orden de cosecha en zigzag y azar), las siete mallas de mata y el estado por etapa.
- `src/game/shaders/granja_suelo.gdshader`: tierra con la textura empaquetada (detalle en R, normal en GB), surcos con el mismo reparto que las hileras (las matas quedan en los lomos) y relieve por la normal (con tangentes en la malla), el agua del arrozal y la canopia: desde lejos, donde las matas se dejan de dibujar, el suelo toma el color del cultivo según la etapa; las hileras cosechadas, el del rastrojo.
- `src/game/shaders/granja_cultivo.gdshader`: alto por etapa, espigas que aparecen al madurar, hileras cortadas en rastrojo, seco sin trabajar, viento con ráfagas que recorren el mapa (se dobla con el cuadrado del alto).
- `tools/materiales/campos.py`: la textura `assets/generados/materiales/campo_tierra.jpg` (créditos en `assets/CREDITOS.md` y `data/fuentes_assets.json`).
- `Piezas.campo` acepta el material del suelo y arma tangentes; `WorldView` usa `Granjas.campo` y `BaseLinda` las etapas nuevas.

### Cultivos (los historiadores)

| Pueblo | Cultivo | Nota |
|---|---|---|
| Tawantinsuyu | papa en la chacra; **maíz en el andén** | la papa en las chacras de altura y el maíz en las terrazas de los valles [verificar] |
| Mapuches | trigo | adoptado en el siglo XVI y ya central en la época; va con la mejora «Trigo y manzana» [verificar] |
| Guaraníes | maíz (avati) | el kokue era de maíz y mandioca; un solo cultivo por campo |
| Palmares | mandioca | |
| Etiopía | tef, al voleo | sin hileras marcadas: se siembra al voleo sobre la tierra que abrió la maresha; la panoja suelta toma el pardo rojizo |
| Ayutthaya | arroz, en el arrozal | |
| Birmanos | arroz | sin agua: su granja no tiene el bono del agua [verificar el arroz de secano] |
| Adal | sorgo | panoja rojiza |
| Castilla, Portugal, Francia, Holanda, invasores | trigo | |
| Chankas | papa | Cañaris, Caranquis y paulistas, maíz; tupíes, mandioca |

Ningún campo lleva color del equipo (como en el AoE4). Las cercas de palos de la captura del AoE4 no van: un cerco europeo en todos los pueblos sería falso; el **lindero de tierra con pasto** es lo que tiene todo campo, y las estacas de las esquinas lo marcan de lejos.

### Etapas atadas al alimento

`arte_granjas.json → etapas`. En los campos que se agotan (el kokue, con `cantidad`) la etapa sale de **lo que queda**; en los infinitos, de **lo cosechado en el ciclo** (`ciclo_s` de juego trabajado). Semilla (brotes), joven, madura (las espigas a la vista y el color maduro) y cosecha: las hileras se cortan una por una en zigzag y queda el rastrojo. Sin trabajar, el campo se queda como está y se seca de a poco. Un campo nuevo empieza en semilla, así que los campos hechos en momentos distintos están en etapas distintas.

### El granjero entre los surcos

Era barato y se hizo: `WorldView._entre_surcos` pone la figura del que trabaja la granja en el **frente de la carpida o de la cosecha** (recorre las hileras en zigzag mientras crece y otra vez al cosechar), en saltos de un cuarto de hilera a paso corto, y mirando a lo largo de la hilera. Solo la figura: la simulación lo deja donde está, y al irse vuelve a su lugar al mismo paso. Lo que no se hizo: la herramienta sigue siendo la azada del clip «cosechar» (no la chakitaqlla ni la hoz), y en los saltos la figura se desliza sin pasos.

### LOD y presets

`graficos.json → efectos.*.granjas`: bajo = 1 (la mitad de las matas, una hilera de cada dos, mallas de menos hojas, sin sombras, hasta 70 de distancia), medio y alto = 2 (todas, sin sombras de las matas, hasta 110) y ultra = 3 (con sombras). Más lejos se ve la canopia del suelo. 0 vuelve a los campos de `proceso/64`. `--granjas-arte=0|1` compara en la misma partida.

## 4. Después

Base con 20 granjas a distancia de juego (zoom 26), antes a la izquierda y después a la derecha. Las capturas son a los 40 s de juego: las granjas están entre semilla y joven.

![Tawantinsuyu (papa)](img/cmp_juego_tawantinsuyu.jpg)
![Mapuches (trigo)](img/cmp_juego_mapuches.jpg)
![Guaraníes (maíz)](img/cmp_juego_guaranies.jpg)
![Etiopía (tef)](img/cmp_juego_etiopia.jpg)
![Palmares (mandioca)](img/cmp_juego_palmares.jpg)
![Ayutthaya (arrozal)](img/cmp_juego_ayutthaya.jpg)

La base mapuche con 20 granjas, sola:

![20 granjas mapuches a distancia de juego](img/juego_mapuches_despues.jpg)

De cerca (zoom 7), antes y después con la misma cámara:

![De cerca: Tawantinsuyu](img/cmp_cerca_tawantinsuyu.jpg)
![De cerca: Etiopía](img/cmp_cerca_etiopia.jpg)
![De cerca: Ayutthaya](img/cmp_cerca_ayutthaya.jpg)

Los seis de cerca, con el mismo campo y otro cultivo (papa, trigo, maíz; tef, mandioca, arrozal):

![Los seis de cerca](img/cerca_seis.jpg)
![Trigo mapuche de cerca](img/cerca_mapuches_despues.jpg)

Las cuatro etapas en la misma granja (6, 26, 46 y 72 s de juego): semilla, joven, madura y cosecha hilera por hilera, con el rastrojo detrás del granjero:

![Etapas: trigo mapuche](img/etapas_mapuches.jpg)
![Etapas: arrozal](img/etapas_ayutthaya.jpg)

En las lomas (cerro; arriba el andén inca antes y después, abajo el trigo mapuche antes y el arrozal después):

![Ladera](img/cmp_ladera.jpg)

Rivales de la IA (Castilla trigo, Adal sorgo, Birmania arroz sin agua). La cámara quedó corrida y se ve una granja de cada uno:

![Rivales](img/rivales.jpg)

Lo que todavía falta, mirado contra el AoE4: el lindero claro se lee bien de lejos, pero de cerca parece un murito; en el arrozal la canopia verde tapa el agua y se lee más como campo que como agua; las matas son tarjetas cruzadas (de muy cerca se ven planas, sobre todo el tef).

## 5. Rendimiento

25 granjas mapuches (trigo, el cultivo con más matas) con su aldeano, a distancia de juego, 1080p ([salidas](pruebas/)). La GPU la compartían el juego del autor y capturas de otros agentes: lo firme son los triángulos; los fps varían entre corridas.

| Preset | Granjas | fps | Triángulos | Video |
|---|---|---|---|---|
| Bajo | de proceso/64 | 55–60 | 0,78–0,81 M | 583 MB |
| Bajo | nuevas (nivel 1) | **60** | 0,82–0,83 M | 580 MB |
| Alto | de proceso/64 | 53–61 | 1,50 M | 843 MB |
| Alto | nuevas con sombras de las matas | 41–50 | 2,61–2,65 M | 840 MB |
| Alto | nuevas sin sombras (nivel 2, el que quedó) | 34–39 | 1,74–1,75 M | 840 MB |

En el bajo el campo nuevo cuesta casi nada (+4 % de triángulos, mismo tope de 60). En el alto las sombras de las matas eran 0,9 M de triángulos y quedaron solo en ultra (nivel 3). La última medición del alto se hizo con otra ventana de Godot corriendo al lado, así que los fps de esa fila no se pueden comparar con las otras (hay que repetirla con la GPU libre).

## 6. Pruebas ([salidas](pruebas/))

- `test_determinism`: hash **827098674**, OK.
- `civ_smoke`, `test_paleta`, `materiales_utileria`: OK.
- Autotest con ventana (`--civ=ayutthaya --terreno=llano`): **AUTOTEST: OK**, sin fallos.
- Después de fusionar `main` (con 111, 112, 114 y 116): `test_determinism` otra vez **827098674**, OK ([salida](pruebas/determinism_tras_main.txt)); los scripts cargan sin errores.

## Herramientas nuevas

- `--demo=granjas --granjas=N [--ladera=1]` (en `main.gd`): N granjas con su aldeano alrededor del centro o en las lomas.
- `--serie=t1,t2 --cams=a;b`: varias capturas en una partida, cada una con su cámara.
- `capturas.py` (lotes `par`, `etapas`, `ladera`, `rivales`) y `hoja.py`. El lanzador privado (tope de 4 GB, espera memoria y pocas instancias) no se commitea.

## Tropiezos

- La clase `Granjas` no existía para Godot hasta reimportar (`--import`): las primeras capturas «antes» de la ladera y los rivales salieron con el juego roto y se repitieron.
- La primera cámara de cerca caía en el centro, no en las granjas.
- El lindero salió blanco como un murito: se oscureció y se acercó al pasto.
- Las pruebas y capturas esperaron mucho: la regla de no pasar de tres instancias de prueba con torneos de otros agentes corriendo dejó la cola parada por largos ratos.

## Commits

- (este) Proceso 109: granjas como el AoE4, un campo común con lindero, tierra arada PBR con surcos, matas instanciadas con viento y etapas atadas al alimento; arrozal y andén como especiales.

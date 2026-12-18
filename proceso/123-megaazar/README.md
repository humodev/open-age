# 123 · Megaazar y Megaazar de tierra (2026-12-18)

## Pedido

> El autor: «Deberíamos tener un megarandom y un megarandom de tierra consistentes, como tiene el AoE4.»

En el AoE4, el *MegaRandom* sortea un mapa de un montón de generadores y piezas (agua o no, barrancos, ríos, montes, reparto de recursos) para que nadie llegue con la partida planeada; el *Land MegaRandom* saca el agua y lo naval. «Consistente» quiere decir que toda tirada es justa y jugable: lo mismo por jugador, distancias parejas a los sitios y a lo disputado, ninguna base encerrada, ninguna salida rota.

Lo miran el **equipo de diseño de mapas** y el **analista de esports del AoE4**. Los nombres («Megaazar», «Megaazar de tierra», la pregunta «¿Qué te tocó?») quedan para que los vean los historiadores y la interfaz (C-165).

## Qué se hizo

**Dos terrenos nuevos en datos** (`data/reglas.json → terrenos.megaazar` y `terrenos.megaazar_tierra`, con `"megaazar": "agua"` o `"tierra"`) y la receta en `reglas.megaazar`. Con la semilla de la partida se sortea **una opción por rasgo**, con su peso, en este orden:

| Rasgo | Opciones (peso) | De qué mapa sale la pieza |
|---|---|---|
| centro | llanura (4), cerro (3), hoya (3) | Cerro del medio, Riqueza al medio |
| agua | seca (3), arroyos (3), río con vados (3), islas (2, solo con agua) | Pampa abierta, Río con vados; las islas son nuevas: un foso alrededor del centro con un bajío en el eje de cada base y brazos por las costuras |
| relieve | llano (2), lomas (3), quebradas (2) | las lomas de los cinco |
| monte | ralo (2), isletas (3), monte cerrado con picadas (2), galería (3, solo con agua) | Pampa, Monte cerrado, Río con vados |
| peñas | no (3), peñascos (2), crestas a los dos lados de cada costura (2) | Pampa, Cerro (estribos) |
| lagunas | no (3), sí (2; no con río ni islas) | Pampa |
| recursos | parejo (4), vetas ricas al medio (2; no con cerro), vetas lejanas ricas (2), piedra disputada (2) | Riqueza al medio, Monte cerrado |
| bioma | los cinco, parejo (o el que se pida) | proceso/92 |

Las reglas entre opciones están en datos: `excluye` (no salen juntas), `requiere` (la galería, solo si hay agua) y `solo` (las islas, solo en la versión con agua). La versión de tierra **prohíbe las islas** y cambia el río por un **río vadeable**: no llega al centro (pasa por tierra), es más angosto y tiene tres vados por costura, el del sitio con su isla incluido.

**Las piezas se arman en el marco de cada base** (`src/sim/sim_formas.gd`, tipo `mega`), como los cinco mapas con pregunta: cada base recibe lo mismo con 2 a 8 jugadores. Las orillas de cada vado quedan sin monte ni peñas.

**Consistencia, antes de poner nada** (`SimFormas.consistent`). La receta se esculpe en memoria y se prueba:

- desde cada base, por lo que no es agua honda, peña ni el monte que se va a plantar, se llega a las demás bases, al centro y a cada sitio de las costuras;
- el **rodeo** que pone el terreno (el camino octil dividido por la distancia en línea recta) al centro, al sitio más cercano y a las demás bases, y el camino a la base vecina más cercana, no difieren entre la mejor y la peor base más que `reglas.megaazar.consistencia` (10 %).

Si no pasa, se sortea otra receta con el mismo rng (determinista), hasta `intentos` (6); si ninguna pasa, sale la de `respaldo` (llanura con lomas e isletas). Lo demás lo valida `tests/mapas_validos.gd -- --megaazar` con las mismas reglas de proceso/92 y proceso/105.

**Se lee la receta.** «Megaazar de tierra: cerro con río vadeable, quebradas, monte de galería y crestas de peña, bioma siamés» sale como aviso al arrancar (nombre arriba, receta abajo), en la pantalla de carga de una partida guardada y en el resumen del final, en lugar de «mapa megaazar». También queda en la consola (`MEGAAZAR:`).

**Menú, sala y pruebas.** Los dos aparecen solos en la partida personalizada, el menú rápido y la sala de red, después de los cinco mapas con pregunta y sin la marca «· clásico». Con el Megaazar, el bioma «al azar» es cualquiera de los cinco. `--terreno=megaazar` y `--terreno=megaazar_tierra` andan en el juego y en las pruebas. **No entran** al «al azar» (sigue siendo uno de los cinco) ni a las campañas.

## Paso a paso

1. **Datos**: los dos terrenos, `reglas.megaazar` (orden, rasgos con peso, `excluye`, `requiere` y `solo`, versiones, consistencia, intentos y respaldo) y `corto` en cada bioma («etíope», «siamés») para la receta.
2. **Sorteo** (`Sim._mega_roll`): una opción por rasgo, entre las que permiten la versión y lo ya elegido. Arma el terreno (la forma base más la forma de cada opción; listas reemplazadas, diccionarios mezclados) y el texto. `Sim.mega` guarda la versión, lo elegido, el terreno, el texto, cuántas recetas se sortearon y si salió la de respaldo. `terrain_def()` devuelve el terreno armado.
3. **Generador**: `SimFormas.carve()` se partió en `sculpt()` (todo en memoria) y `apply()` (a la grilla), sin cambiar el orden de nada para los demás mapas. `_mega()` junta las piezas; `trace_rivers()` dibuja los ríos.
4. **Consistencia** (`Sim._mega_sculpt`, `SimFormas.consistent`): Dijkstra octil desde cada base sobre lo esculpido y el monte planeado.
5. **Interfaz**: aviso al arrancar y en la carga (`main.gd`), resumen (`panel_fin.gd`) y la línea del bioma en la partida personalizada.
6. **Pruebas y herramientas**: `tests/mapas_validos.gd -- --megaazar[=…] [--semillas=300]` (la semilla k juega con 2 + k % 7 jugadores; al final, el reparto de las recetas, cuántas recetas hizo falta sortear y el **rodeo por agua honda** en la versión de tierra: el camino entre bases con el agua y como si fuera tierra no puede diferir más de 25 %). `tests/guardado.gd` (una partida en cada Megaazar se guarda y se carga igual; la receta, armada dos veces, sale igual con 2 y 6 jugadores). `tests/sitios.gd` suma los dos Megaazar. `tests/salud_ia.gd -- --semilla=`. `tests/mapas_smoke.gd` los pone al final para que los demás mapas sigan con su semilla y sus pueblos. `tools/megaazar_hoja.gd` y `tools/megaazar_hoja.py` (hoja de contactos).

## Hoja de 24 tiradas

Las dos versiones alternadas, de 2 a 8 jugadores (`tools/megaazar_hoja.gd -- --tiradas=24 --semilla0=12301`). Verde a ocre, la altura; azul, agua honda; celeste, vado; gris oscuro, peñas; verde oscuro, árboles; blanco, capitales; magenta, sitios; amarillo, arcilla; gris claro, piedra; rojo, comida; marrón, mercados e ingenios. Las recetas, en [pruebas/hoja-recetas.tsv](pruebas/hoja-recetas.tsv).

![24 tiradas](img/hoja-24-tiradas.jpg)

En el juego:

| | |
|---|---|
| ![Receta al arrancar](img/juego-tierra-receta-al-arrancar.jpg) Al arrancar, la receta en el aviso (Megaazar de tierra, Palmares) | ![Islas](img/juego-agua-islas-2j.jpg) Megaazar, 2 jugadores: llanura con islas (el foso y los bajíos), bioma siamés |
| ![Río con vados](img/juego-agua-rio-4j.jpg) Megaazar, 4 jugadores: río con vados, quebradas, isletas y peñascos, bioma atlántico | ![Hoya](img/juego-tierra-hoya-6j.jpg) Megaazar de tierra, 6 jugadores: hoya con río vadeable y quebradas, vetas ricas al medio, bioma etíope |

## Validador: 300 tiradas por versión

`tests/mapas_validos.gd -- --megaazar=megaazar` y `--megaazar=megaazar_tierra`: 300 semillas cada una, de 2 a 8 jugadores (43 por cantidad; 42 con 8). Peor diferencia entre la mejor y la peor base, en %, con los mismos umbrales que los cinco mapas (12 % caminos y sitios, 15 % piedra y arcilla):

| Versión | Jug. | Tiradas | Caminos | Rival | Sitios (cant.) | Al centro | Sitio cerca | Sitios en orden | Piedra / arcilla a 30 | Sitio-sitio mín. (cas.) | Sitio-capital mín. | Cubre máx. | Inalcanzables | ms |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| agua | 2 | 43 | 0 | 0 | 3 | 0 | 0 | 0 | 0 / 0 | 31.8 | 52.3 | 1 | 0 | 561 |
| agua | 3 | 43 | 3 | 6 | 4 | 10 | 0 | 10 | 0 / 0 | 31.1 | 44.2 | 1 | 0 | 1095 |
| agua | 4 | 43 | 0 | 0 | 5 | 2 | 0 | 2 | 0 / 0 | 32.0 | 42.6 | 1 | 0 | 1463 |
| agua | 5 | 43 | 4 | 6 | 6 | 10 | 3 | 10 | 0 / 0 | 32.5 | 42.4 | 1 | 0 | 2153 |
| agua | 6 | 43 | 2 | 5 | 7 | 9 | 7 | 9 | 0 / 0 | 37.5 | 44.0 | 1 | 0 | 2822 |
| agua | 7 | 43 | 2 | 6 | 8 | 10 | 5 | 8 | 0 / 0 | 36.7 | 46.0 | 1 | 0 | 3965 |
| agua | 8 | 42 | 3 | 9 | 9 | 4 | 3 | 3 | 0 / 0 | 33.9 | 48.8 | 1 | 0 | 4866 |
| tierra | 2 | 43 | 0 | 0 | 3 | 0 | 0 | 0 | 0 / 0 | 31.8 | 52.3 | 1 | 0 | 577 |
| tierra | 3 | 43 | 3 | 6 | 4 | 10 | 0 | 10 | 0 / 0 | 31.1 | 44.2 | 1 | 0 | 1115 |
| tierra | 4 | 43 | 0 | 0 | 5 | 2 | 0 | 2 | 0 / 0 | 32.0 | 42.6 | 1 | 0 | 1491 |
| tierra | 5 | 43 | 2 | 3 | 6 | 10 | 3 | 10 | 0 / 0 | 32.5 | 42.4 | 1 | 0 | 2134 |
| tierra | 6 | 43 | 1 | 5 | 7 | 9 | 7 | 9 | 0 / 0 | 37.5 | 44.0 | 1 | 0 | 3055 |
| tierra | 7 | 43 | 1 | 6 | 8 | 10 | 5 | 7 | 0 / 0 | 36.7 | 46.0 | 1 | 0 | 4047 |
| tierra | 8 | 42 | 1 | 5 | 9 | 4 | 2 | 3 | 0 / 0 | 33.9 | 48.8 | 1 | 0 | 5148 |

**Las dos: MAPAS VALIDOS OK**, sin avisos. Ningún edificio que tira cubre dos sitios (cubre máx. 1 en las 600 tiradas), ningún sitio bajo una capital, nada inalcanzable, ni agua honda ni peñas a 16 casillas de una base. Salidas completas: [agua](pruebas/mapas_validos-megaazar-agua.txt), [tierra](pruebas/mapas_validos-megaazar-tierra.txt).

**Variedad** (tiradas por opción, de 300 por versión):

| Rasgo | Opción | Megaazar | De tierra |
|---|---|---|---|
| agua | arroyos | 79 | 101 |
| agua | islas | 63 | — |
| agua | rio | 75 | 106 |
| agua | seca | 83 | 93 |
| bioma | andino | 64 | 71 |
| bioma | atlantico | 54 | 52 |
| bioma | etiope | 59 | 66 |
| bioma | mapuche | 61 | 52 |
| bioma | siames | 62 | 59 |
| centro | cerro | 98 | 93 |
| centro | hoya | 91 | 88 |
| centro | llano | 111 | 119 |
| lagunas | no | 239 | 228 |
| lagunas | si | 61 | 72 |
| monte | galeria | 56 | 51 |
| monte | manchones | 101 | 112 |
| monte | murallas | 71 | 67 |
| monte | ralo | 72 | 70 |
| penas | crestas | 85 | 89 |
| penas | no | 135 | 125 |
| penas | penascos | 80 | 86 |
| recursos | lejos_ricos | 59 | 62 |
| recursos | medio_rico | 42 | 51 |
| recursos | pareja | 143 | 132 |
| recursos | piedra_al_frente | 56 | 55 |
| relieve | llano | 92 | 69 |
| relieve | lomas | 130 | 149 |
| relieve | quebrado | 78 | 82 |

- Megaazar: **271 recetas distintas de 300** (sin contar el bioma; la que más se repite, 5 veces).
- De tierra: **265 recetas distintas de 300** (sin contar el bioma; la que más se repite, 3 veces).
- Rodeo máximo que impone el agua honda entre bases en la versión de tierra: **17 %** (tope de la prueba: 25 %).

**Recetas sorteadas por tirada**: Megaazar { 1: 299, 2: 1 }, de tierra { 1: 300 } (cantidad de recetas sorteadas: tiradas); de respaldo, 0. La prueba de consistencia casi nunca rechaza: las piezas se arman en el marco de cada base y son justas por construcción; lo que rechaza son los redondeos del giro con 5 a 8 bases. Generar un mapa: 0,6 s con 2 jugadores, 5 s con 8 (columna ms; los cinco mapas con pregunta, 0,5 y 3,7 s: la prueba de consistencia es lo que suma).

## Pruebas

- `test_determinism`: **OK, hash 2450488439, el mismo de antes**. Los 18 mapas de antes con 2, 4 y 8 jugadores y el «al azar» salen con el mismo hash de estado que antes de esta etapa ([pruebas/hash-mapas-de-antes.txt](pruebas/hash-mapas-de-antes.txt), comparado contra el arranque de la rama).
- `bench`: 6,5 ms de promedio (presupuesto 100).
- `mapas_validos` normal (los cinco × cinco biomas × 2 a 8): **OK** ([salida](pruebas/mapas_validos.txt)), con el aviso que ya estaba (monte con 7).
- `mapas_validos --megaazar`: **OK** en las dos versiones (arriba).
- `mapas_smoke`: **OK**; los dos Megaazar juegan 20 minutos y llegan a la III ([salida](pruebas/mapas_smoke.txt)).
- `sitios`: **OK** (con los dos Megaazar, 3 a 8 jugadores).
- `equidad -- --terrenos=megaazar,megaazar_tierra`: **OK** (caminos a las otras bases, peor 6 %; [salida](pruebas/equidad.txt)).
- `civ_smoke`: sin errores ([salida](pruebas/civ_smoke.txt)).
- `guardado`: **OK**, también una partida en cada Megaazar y la receta sorteada dos veces ([salida](pruebas/guardado.txt)).
- `salud_ia` (semilla 901) en Megaazar y Megaazar de tierra, con Pampa abierta para comparar: la IA no se traba; todas suben a la II (4:33–7:23) y los avisos son los mismos que en Pampa (sin mercado al 15, los mapuches sin ejército porque los incas los atacan temprano) ([salida](pruebas/salud_ia.txt)).
- Autotest con ventana, `--autotest --civ=palmares --terreno=megaazar_tierra`: **OK** a la primera ([salida](pruebas/autotest-palmares-megaazar_tierra.txt)).

## Tropiezos

- **Con 4 vecinos, la base en diagonal quedaba lejos.** La primera prueba de consistencia usaba caminos de 4 vecinos: con 3 y 5 jugadores rechazaba todas las recetas, también la de respaldo, porque una base en diagonal queda un 40 % más lejos que una de frente. Pasó a Dijkstra octil y, aun así, con 5 bases en llano el centro queda a 672 de una y a 740 de otra por dónde cae cada base en el círculo. Ahora se mide el **rodeo** (camino / distancia en línea recta), que es lo que pone el terreno.
- **El mercado neutral en el vado de afuera.** Con 8 jugadores, río y monte cerrado, tres bases tenían al vecino a 1012 y las demás a 822: el mercado neutral (sobre la costura, a 10 casillas del borde) caía junto al vado de afuera y, con el monte cerrado alrededor, unas bases cruzaban y otras daban la vuelta. Arreglo: las orillas de cada vado quedan sin monte ni peñas (`orilla_vado`); el vecino quedó a 742–758. La prueba de consistencia también mira ahora el monte planeado y la base vecina más cercana.
- **Venados encerrados.** Con la hoya y «vetas ricas al medio», la caza caía pegada a la barranca (3 jugadores), y con río hasta el centro, sobre una lengua de tierra entre el río y el vado (6 jugadores). La caza va más adentro y más cerca del eje (`venado_pct` 24, `venado_costado` 3, una clave nueva de la forma que vale 7 si no está: Riqueza al medio no cambia).
- **Cambiar datos con una prueba larga andando** la rompe: las pruebas releen `data/reglas.json` en cada partida y una lectura a medio escribir falla. El validador se volvió a correr entero.
- **`mapas_smoke` corría los mapas en el orden del JSON**: con los Megaazar en el medio, los mapas de después cambiaban de semilla y de pueblos (y aparecía un mapuche trabado en Bosque que no era del mapa). Ahora los Megaazar van al final.
- Con la misma semilla, las dos versiones sortean casi lo mismo (el sorteo es el mismo hasta el agua). El validador usa semillas distintas para cada una.

## Consultas

- **C-165**: nombres. «Megaazar» y «Megaazar de tierra», con la pregunta «¿Qué te tocó?». ¿Van, o preferís otro nombre (por ejemplo «Mapa sorpresa»)?

## Commits

- Proceso 123: arranque.
- Proceso 123: megaazar (en curso).
- Proceso 123: Megaazar y Megaazar de tierra consistentes (este).

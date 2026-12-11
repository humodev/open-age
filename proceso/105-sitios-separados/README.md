# 105 · Sitios separados (2026-12-10)

## Pedido

Observación del autor:

> «Los sitios sagrados en los mapas están demasiado cerca: con un castillo en el medio de dos defendés 2, o con un buen edificio defensivo.»

Lo miran el **equipo de diseño de mapas** y los **expertos de AoE**. En el AoE4 los sitios están repartidos para que ninguna torre ni torreón cubra dos: tener varios obliga a partir el ejército, y eso da tensión en el mapa y oportunidades de remontar.

Tareas: medir en cada mapa × bioma × jugadores (2 a 8) la distancia entre sitios y cuántos cubre un solo edificio que tira; una regla (ningún lugar de ningún edificio defensivo cubre dos sitios; ningún sitio dentro de la defensa de una base; distancia pareja a cada jugador) con sus números en `data/`; el generador que la cumpla sin perder la pregunta de cada mapa; el validador que la chequee; imágenes antes y después; y un torneo corto de expertos.

## La regla

**Ningún edificio que tira, puesto en cualquier casilla del mapa, cubre dos sitios.** «Cubrir» es que su alcance, medido desde su borde como en el juego (`Sim.find_enemy`, D-037), llegue al cuadro del sitio.

El alcance sale de `data/`, con todas las mejoras. `tests/mapas_validos.gd` lo recalcula por pueblo: el alcance de cada edificio que tira, más todos los `edificio_alcance` de sus tecnologías y de sus hitos.

| Ancho | El que más lejos tira | Alcance con mejoras |
|---|---|---|
| 4 × 4 | fortaleza, hitos con flechas (8000) | **11 000**: fortaleza 8000 + vigías 1000 + puntería de las torres 1000 + la fortaleza de la isla de Ayutthaya 1000 |
| 2 × 2 | torre (7500) | 10 500 |
| 1 × 1 | torre de muralla (7000) | 10 000 |
| 3 × 3 | ingenio (6000; es neutral y no cuenta) | 8000 |

La guarnición suma flechas y no alcance, y la altura suma daño, no alcance. Lo único que tira más lejos desde arriba es la tropa en el adarve (+1000): no es un edificio y no entra.

Los números van en `data/reglas.json → sitios.separacion`:

| Clave | Valor | Para qué |
|---|---|---|
| `alcance_max` | 11 000 | el alcance más largo; la prueba falla si alguien lo pasa en `data/` |
| `ancho_max` | 4 | el edificio que tira más ancho |
| `margen` | 4000 | dos casillas de aire entre las zonas de dos sitios, para que se lea en el mapa |

Distancia mínima de centro a centro entre dos sitios (`Sim.site_gap()`): 2 × 11 + (4 + 2) × √2 + 4 = **34,5 casillas**. El √2 es el peor caso: el edificio y los sitios cruzados en diagonal. Los sitios de las costuras también quedan a esa distancia del sitio del centro y del centro de cada base. La capital no llega a ninguno.

## Medida antes (`pruebas/antes-mapas_validos.txt`, `pruebas/antes-clasicos.txt`)

5 mapas × 5 biomas × 2 a 8 jugadores. «Cubre» es cuántos sitios cubre, como mucho, un edificio puesto en cualquier casilla. Distancia de borde a borde entre los dos sitios más cercanos, en casillas:

| Mapa | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|
| Pampa abierta | 22,6 · **cubre 2** | 21,2 · **cubre 2** | 27,0 | 28,3 | 32,5 | 31,3 | 29,7 |
| Cerro del medio | un sitio | un sitio | un sitio | un sitio | un sitio | un sitio | un sitio |
| Río con vados | 28,3 | 26,9 · **cubre 2** | 33,0 | 35,4 | 39,6 | 38,9 | 36,8 |
| Monte cerrado | 29,0 | 28,3 | 34,0 | 36,8 | 42,0 | 40,2 | 38,2 |
| Riqueza al medio | 31,8 | 31,1 | 37,0 | 39,6 | 45,3 | 43,8 | 42,0 |

Pasaba lo que dice el autor donde más se juega: **en el 1 contra 1 de la Pampa, una fortaleza entre el sitio del centro y uno de los costados cubría los dos** (sitios a 26 casillas del centro, el 46 % de la distancia a la base). También con 3 jugadores en Pampa y Vados. En Vados y Monte con 2, la distancia quedaba a una o dos casillas del límite.

**Los mapas de antes** («· clásico», que ya no salen al azar) estaban mucho peor. Con 2 y 3 jugadores los sitios de los costados iban a 20 casillas fijas del centro: cubre 2 en llano, montaña, altiplano, mesetas, sierra, fortines, valle, selva y delta. En **islas, con 3 a 8 jugadores, un edificio cubría de 4 a 8 sitios**: si el lugar caía en el agua, se acercaba al centro hasta entrar. Con 4 jugadores, valle, bosque templado y delta, cubre 2.

## Paso a paso

1. **Medir** (`tests/mapas_validos.gd`). El alcance se recalcula de `data/` y la búsqueda es exhaustiva: cada lugar de cada ancho alrededor de cada sitio, en cualquier casilla, sin mirar si se puede edificar (más estricto que el juego). Por mapa sale la distancia mínima entre sitios, la distancia mínima de un sitio a una capital y cuántos sitios cubre como mucho un edificio. La equidad mide el camino de cada base al 1.º, 2.º y 3.º sitio más cercano (antes solo al del centro y al más cercano). Los jugadores van de 2 a 8 (antes 2, 4 y 8) con una semilla: 175 mapas. `--clasicos` mide lo mismo en los trece mapas de antes.
2. **La regla en data** (`sitios.separacion`) y `Sim.site_gap()`.
3. **El generador** (`src/sim/sim_formas.gd`). `_site_pct()` arranca en `sitios_pct` de la forma y sube de a 1 % hasta que el sitio de una costura queda a `site_gap()` del centro y de los sitios de las costuras vecinas. Todo con `seam_point`, en enteros. El corrimiento (`site_shift`) lo siguen las partes de la forma marcadas `con_sitio`, así la pregunta de cada mapa no cambia:
   - **Pampa abierta** (46 % → 61 % con 2 jugadores, 60 % con 3, 54 % con 4, 47 % con 5 y con 8): la laguna de la costura y la veta de arcilla lejana se corren con el sitio. Sigue abierta.
   - **Río con vados** (56 % → 61 % con 2 y 60 % con 3): la isla del medio del río se corre con el sitio y la arcilla de su orilla también. El sitio sigue en la isla y se cruza por el vado.
   - **Monte cerrado** (58 % → 61 % con 2 y 60 % con 3): el anillo de picadas sigue pasando por los claros de los sitios, y las vetas del claro y la laguna se corren con él.
   - **Riqueza al medio** (62 %): ya cumplía y no cambia. La hoya sigue al centro con su sitio.
   - **Cerro del medio**: **un solo sitio, en la cima**. Es la pregunta del mapa («¿quién tiene la altura?»): uno solo no se cubre con otro.

   Con 4 a 8 jugadores el mapa es más grande y en Vados, Monte y Riqueza `sitios_pct` ya alcanzaba. La Pampa se corre con todos. Los % son la distancia del sitio de costura al centro, medida en el mapa generado (semilla 101), en % de la distancia a la base.
4. **Los mapas de antes** (`src/sim/sim.gd`, `_site_far` y `_site_spot_ok`). En 1 contra 1, los dos sitios de los costados se corren por la recta desde el centro hasta `site_gap()`. El segundo es el espejo del primero si entra. Con 3 a 8 jugadores, el de cada costura se corre hacia afuera en lugar de hacia el centro. Si por la recta no entra en 24 casillas (islas con 6 a 8), va al lugar libre y seco más cercano que cumpla. Si ni así entra, queda como antes. Las campañas no ponen sitios (`sin_sitios`): no cambian.
5. **Imagen**: `tools/sitios_vista.gd` (nuevo) dibuja los cinco mapas con la zona de cada sitio, donde puede ir el centro de una fortaleza que lo cubre. En amarillo, la zona de un sitio; en rojo, donde un edificio cubre dos.

## Antes y después

Bioma andino, semilla 101. Magenta: los sitios; blanco: las capitales; amarillo: la zona de un sitio; **rojo: un edificio ahí cubre dos**. De izquierda a derecha: pampa, cerro, vados, monte, riqueza.

**1 contra 1, antes.** En la Pampa, rojo entre el centro y los dos costados; en Vados y Monte las zonas se tocan:

![1 contra 1, antes](img/sitios-2j-antes.jpg)

**1 contra 1, después.** Aire entre todas las zonas:

![1 contra 1, después](img/sitios-2j-despues.jpg)

**4 contra 4, antes y después.** Con 8 jugadores el mapa mide 240 y los sitios ya estaban separados. Solo la Pampa se corre un poco:

![4 contra 4, antes](img/sitios-8j-antes.jpg)

![4 contra 4, después](img/sitios-8j-despues.jpg)

**2 contra 2, antes y después** (donde más se ve en la Pampa):

![2 contra 2, antes](img/sitios-4j-antes.jpg)

![2 contra 2, después](img/sitios-4j-despues.jpg)

## Medida después (`pruebas/mapas_validos.txt`, `pruebas/clasicos.txt`)

Distancia de borde a borde entre los dos sitios más cercanos (casillas). **En ninguno de los 175 mapas un edificio cubre más de un sitio:**

| Mapa | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|
| Pampa abierta | 31,8 | 31,1 | 32,0 | 31,1 | 32,5 | 31,6 | 32,5 |
| Río con vados | 31,8 | 31,1 | 33,0 | 35,4 | 39,6 | 38,9 | 36,8 |
| Monte cerrado | 31,8 | 31,1 | 34,0 | 36,8 | 42,0 | 40,2 | 38,2 |
| Riqueza al medio | 31,8 | 31,1 | 37,0 | 39,6 | 45,3 | 43,8 | 42,0 |

El límite exacto es 26 casillas de borde a borde (2 × 11 de alcance + 4 de fortaleza); el margen deja 5 a 6 más. De un sitio a la capital más cercana hay 40 casillas o más (el alcance es 11). **Equidad**: el camino de cada base a su 1.º, 2.º y 3.º sitio difiere 0 % con 2 jugadores, 2–4 % con 4 y 8, y hasta 10 % con 3, 5 y 7 (bases a 120°, 72° o 51° en un mapa cuadrado; el tope es 12 %). Los mapas de antes también pasan: ningún edificio cubre dos sitios con 2 a 8 jugadores en los trece.

## Torneo corto de expertos

El torneo de estilos de los expertos, corto y dirigido: `tools/torneo_estilos.gd -- --nivel=experto --minutes=45 --por=1 --hilos=4 --terreno=pampa,vados,monte --registro=…`. Son los 15 cruces de los seis estilos en los tres mapas donde los sitios se movieron en 1 contra 1: 45 partidas, una corrida de 70 minutos, después de juntar con `main`. La comparación es con los expertos de `proceso/99` (`despues/expertos`, 45 partidas por mapa):

| Mapa | Partidas | Terminan por sitios | Otras formas de terminar | Duración (mediana) | `proceso/99` |
|---|---|---|---|---|---|
| Pampa abierta | 15 | **33 %** (5) | puntaje 6, conquista 3, maravilla 1 | 38:54 | sitios 68 %, 37:27 |
| Río con vados | 15 | **33 %** (5) | puntaje 8, conquista 1, rendición 1 | 45:00 | sitios 51 %, 40:19 |
| Monte cerrado | 15 | **46 %** (7) | puntaje 6, conquista 2 | 42:02 | — |
| Total | 45 | **37 %** | puntaje 44 %, conquista 13 % | 42:02 | 68 % en Pampa, Cerro y Vados |

**Lectura de los expertos.** Los sitios dejan de comerse la partida: en Pampa bajan de 68 a 33 %, en Vados de 51 a 33 %. Ningún final pasa del 45 % en esos dos mapas, que era la meta del hito 3 de `diseno/32`. Con tres sitios que no se cubren entre sí, el que lidera tiene que repartir guarnición y el otro encuentra uno flojo: más partidas llegan al reloj (puntaje) y duran un poco más (Pampa +1:30, Vados al tope de 45:00). La contracara es que el reloj gana mucho en Vados (8 de 15). Habrá que ver si las oleadas y la remontada de `proceso/103` lo convierten en peleas.

**Cuidado al leerlo**: son 15 partidas por mapa (±13 % de ruido), y entre `proceso/99` y esta corrida entraron a `main` otras etapas (106 a 112). El hash de la prueba es el mismo, pero no es un A/B limpio. Partidas: [`pruebas/estilos.jsonl.gz`](pruebas/estilos.jsonl.gz), salida: [`pruebas/estilos.txt.gz`](pruebas/estilos.txt.gz).

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **827098674** (igual, también después de juntar con `main`). La partida de la prueba sale en Riqueza al medio 1 contra 1 (semillas 1234 y 99), donde los sitios ya estaban al 62 % y no se mueven. Con otro mapa o más jugadores, la partida sí cambia |
| `tests/mapas_validos.gd` | **OK** (también después de juntar con `main`), 175 mapas (5 × 5 biomas × 2 a 8 jugadores). Un aviso: Monte con 7, el rival más cerca 13 % (ya estaba antes de esta etapa y 7 jugadores no se validaba; ver tropiezos) |
| `tests/mapas_validos.gd -- --clasicos` | **OK**, 91 mapas |
| `tests/mapas_smoke.gd` | **MAPAS: OK** |
| `tests/sitios.gd` | **SITIOS: OK** (al menos un sitio por jugador en islas, río, fortines, bosque, delta y llano con 3 a 8) |
| `tests/equidad.gd` | **EQUIDAD: OK** |
| `tests/civ_smoke.gd`, `tests/campaign_smoke.gd` | sin errores de script. Las campañas no ponen sitios (`sin_sitios`). `campaign_smoke` deja al salir un aviso de Godot, «15 resources still in use at exit», que no viene de la simulación |
| `tests/guardado.gd` | **GUARDADO: OK** (también después de juntar con `main`) |
| `tests/bench.gd` | 4,62 ms de promedio (presupuesto 100) |
| Autotest con ventana, `--autotest --civ=etiopia --terreno=cerro` | **AUTOTEST: OK** a la primera ([salida](pruebas/autotest_etiopia_cerro.txt)) |

## Tropiezos

- **El límite exacto es más chico que la cuenta del generador.** Una fortaleza entre dos sitios en línea recta los cubre a 26 casillas de borde a borde. Cruzados en diagonal hacen falta 30,5 de centro a centro. El generador usa el caso diagonal más el margen. El validador busca en cada casilla y por eso con 4 jugadores la Pampa de antes (27 casillas) pasaba justo.
- **Con margen de 2 casillas las zonas se tocaban** en Vados, Monte y Pampa 1 contra 1: cumplía, pero no se leía. Con 4 se ve el aire.
- **Islas con 6 a 8** (mapa de antes): por la recta de la costura todo es agua honda. Primero quedaba el lugar de antes, junto al centro, con un edificio cubriendo 7 sitios. Ahora, si la recta no sirve, va al lugar que cumple más cercano.
- **Bosque con 2 jugadores** (mapa de antes) no ponía ningún sitio: `nearest_free` no encontraba lugar de 2 × 2 en el monte. Con la búsqueda nueva tiene sus tres.
- **El validador ahora mide 3, 5, 6 y 7 jugadores**, que `proceso/92` no medía. Monte con 7 da 13 % en el camino al rival más cerca (tope 12 %): ya pasaba antes de esta etapa y no tiene que ver con los sitios. Con esos números de jugadores, lo que no es de los sitios avisa (⚠) en lugar de fallar. Queda para el equipo de mapas.
- **El hash no cambió.** La partida de `test_determinism` cae en Riqueza 1 contra 1, el único mapa con sitios de costura que ya cumplía con 2 jugadores.
- **Coordinación con `proceso/103`.** No se tocó `src/sim/ai*`. El cambio vive en `sim_formas.gd`, en los sitios de los mapas de antes en `sim.gd` y en `data/reglas.json`.

## Commits

- `48e03dcd` Proceso 105: sitios separados (ningún edificio que tira cubre dos), regla en data, validador de 2 a 8 jugadores, imágenes.
- `a45875e1` Merge main en la etapa 105.
- Proceso 105: torneo corto de expertos con los sitios separados (este).

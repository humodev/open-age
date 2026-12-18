# 117 · Sacar el ruido y la II a 400/200 (2026-12-11)

> **Pedido:** con las respuestas del autor del 2026-12-11 (C-148 a: el plan «lo común y lo propio» aprobado, en su
> orden; C-158 a: maravilla común con piel, sin efecto propio; C-159 c: ningún saber se junta ni se saca; C-143 b:
> la II a 400/200 y la IA que no sube sin su mínimo de aldeanos y tropa, con un torneo para rebalancear), hacer
> **la etapa 1 del plan** (`docs/diseno/33` §5: «sacar el ruido», solo datos) más la fila 30 (maravillas), **la II
> barata con el mínimo de la IA por dificultad**, y el **torneo del hito** (PENDIENTES M1: con todo lo fusionado
> hoy, camino por edad, potirõ, las cuatro promesas, sitios separados, remontadas): línea de base sobre `main`,
> después, pase de balance por datos con causa medida. Metas: cada pueblo 40–60 % con la IA normal, ningún estilo
> arriba del 65 % entre expertos, guaraníes (23 %) y Tawantinsuyu (77 %) adentro, Kraal real (78 %) y Wat Mahathat
> (10 %) razonables, la II a las 4:30–5:00 y la primera escaramuza antes de las 5:00. Equipo de balance y sistemas
> con el panel de expertos del AoE (**V**, veterano; **A**, analista de esports). Voces simuladas a partir de los datos.

## En corto

> **Terminada (2026-12-18).** Se cortó el 2026-12-11 por la mudanza del repositorio y se retomó sobre la misma
> rama: se juntó `main` (118, 119 y la mudanza, sin conflictos y sin tocar la simulación: el hash sigue en
> 2450488439) y se corrió el torneo de expertos entero (90 partidas, §7). **Ningún estilo pasa el 65 %** (el más
> alto, hostigador 63 %) y **ningún pueblo baja del 40 %** (el más bajo, 44 %): no hizo falta otro pase de balance.
> La II tardía del parcial (8:38–9:07 para Ayutthaya y Etiopía) **no es el mínimo de la experta**: es el estilo
> rush, que sube tarde a propósito (8:55, era 9:06 en la línea de base), y en las primeras 36 partidas esos dos
> pueblos jugaban rush.

| | Línea de base (`main 905e7799`) | **Después** |
|---|---|---|
| Pueblos, IA normal (180) | **22–68 %** (guaraníes 22, Palmares 68, Tawantinsuyu 65) | **45–60 %** |
| Pueblos, expertos (90) | 40–56 % | **44–72 %** (guaraníes 72 % en 18 partidas; los otros cinco 44–60) |
| Estilos, expertos (90) | rush **77 %**, hostigador 67 %, castillo rápido 27 % | **30–63 %**: rush 43, hostigador 63, castillo rápido 60, boom 30 |
| Kraal real · Wat Mahathat (expertos, gana cuando sale) | **75 %** (27/36) · **0 %** (0/21) | **61 %** (22/36) · **14 %** (3/21) |
| Edad II, IA normal | 5:47 | **5:14** |
| Primera escaramuza, IA normal | 6:22 | **5:34** |
| Gana el de más edad · el de más ejército · remontadas (normal) | 95 · 79 · 21 % | 90 · 85 · 25 % |
| Edad II · primera escaramuza, expertos | 5:43 · 4:39 | **5:17** · 4:39 |
| Gana el de más edad · el de más ejército · remontadas (expertos) | 100 · 88 · 32 % | **94 · 85 · 36 %** |

Decisión nueva: **D-042** (`docs/04-decisiones.md`). Hash de `test_determinism`: **827098674 → 2450488439**
(la II más barata y el mínimo de la IA cambian la partida de la prueba). Guardado versión 4.

## 1 · La etapa 1: qué se hizo con cada fila

Todo en `data/`. Cada cambio deja un `_doc_p117` en el dato con lo que había antes.

| Fila (`diseno/33` §4.1) | Qué cambió | Antes |
|---|---|---|
| 1 · Centro | El oga guasu refugia a 15, la cerca real tiene 2400 de vida, el wang tira 2 flechas (los del centro común). El lof y el kätäma son firma y quedan (filas 2 y 3). Afina D-037 | 20 · 2800 · 3 |
| 7 · Roça | La vida de la granja común | 500 |
| 15 · Barrero siamés | Recibe piedra y riqueza, como el común | solo riqueza |
| 24 · Torre inca | La torre común: desde la II, 1200 de vida, 2 de armadura, 50 de madera y 100 de piedra | desde la I, 1500, 5, piedra y 20 de mit'a |
| 25 · Pirca y kamphaeng | La muralla común | 2100 · 1700 con 12 de piedra y 10 de madera |
| 27 · Empalizada mapuche | El costo común (8 de madera) | 4 |
| 29 · Fortalezas de madera | Vida y costo comunes; la madera (piel) y las espinas de Palmares (firma, C-153 a) quedan | 3500 y 3700 de vida; 300/200 y 250/225 |
| 30 · Maravillas | **Sin efecto propio** (C-158 a): inundación, sitios protegidos, obra colectiva, sigilo del monte, renta de gult y corte fija, fama sin tope y acogida, crecida. Nombre, arte, historia, la Cerca que no cae y el Pacto que la impide quedan | seis efectos (siete con la del monte) |
| 31 · Unidades comunes | Weichafe, lanza larga y kona (velocidad y costos); arquero y lancero guaraníes; jabalinero y chewa etíopes; guerrero y flecheiro de Palmares; guerrero siamés: los números comunes. El jinete noble etíope y la honda inca son firma y quedan; la carga del kona y del jinete etíope (C-128 a) queda | 17 números propios |
| 35 · Catapultas | La etíope y la siamesa, con los números comunes | 18 y 7500 · 13, 6500 y 1300 de área |
| 36 · Arcabuceros | El costo común (60/70); la edad en que llegan es firma y queda | Palmares 60/65 · Ayutthaya 110 de riqueza |
| 39 · Ava | Las tasas del aldeano común. La roza (kokue) y la yerba (ka'a), que solo junta el ava, quedan con las de antes (900 y 800) en la tasa común, porque son la firma del kokue (C-151 a, C-156 a) | 7 tasas propias |
| 44 · Tiro desde la cerca | Se saca a mapuches y guaraníes; queda en Palmares con las cercas con estrepes (C-150 a, C-151 a, C-153 a) | 3 pueblos |

**Lo que no entró, y por qué:**

- **Fila 45, el hoyo mapuche:** sacarlo saca su saber (`hoyos_estacas`, que solo lo habilita), y C-159 c deja cada
  árbol como hoy. Queda; va con las firmas (etapa 4) si el autor quiere revisarlo.
- **Fila 35 para el Tawantinsuyu y los guaraníes:** su «ariete» de la II es una pieza que tira de lejos (el hondero
  de piedra caliente, el cañón de tacuara) y su catapulta de la III lo reemplaza y es la que rompe edificios (×7 y
  ×6). Con los números comunes se quedaban **sin asedio contra edificios** desde la III. Va con el taller común de
  la etapa 2 (C-155 a: el ariete común para todos).
- **Los saberes repetidos** (filas 46–49) no estaban en la etapa 1, y C-159 c los deja como están.

## 2 · La II a 400/200 y el mínimo para subir (C-143 b)

`data/edades.json`: la II cuesta 400 de alimento y 200 de riqueza (era 500/300). `reglas.json →
dificultades.<nivel>.subir_minimo`: aldeanos y tropa por paso (I→II, II→III, III→IV) y una espera máxima. En
`src/sim/sim_ai.gd` (`_climb_min`, `_climb_short`): **el hito se ahorra igual, pero no se pone** sin el mínimo; la
tropa que falta sale **antes** que lo apartado para el hito (si no, salía solo de lo que sobraba); si en 45 s desde
que el hito alcanza no lo junta, sube igual, para que el mínimo no trabe la partida. Palmares pide el 80 % de los
aldeanos (`ia_subir_aldeanos_pct`): su gente llega por la fama.

| Dificultad | Aldeanos (I→II · II→III · III→IV) | Tropa |
|---|---|---|
| Fácil | 12 · 16 · 22 | 1 · 3 · 6 |
| Normal | 16 · 22 · 30 | 1 · 5 · 10 |
| Difícil | 16 · 24 · 32 | 2 · 8 · 14 |
| Experta | 17 · 26 · 34 | 2 · 8 · 14 |

**Cómo se llegó**, con [`ritmo.gd`](ritmo.gd) (los 15 cruces de la IA normal en Pampa, 9 minutos, sin torneo; cuándo
pone el hito, con qué, cuándo llega, qué tiene al minuto 8; salidas en [`experimentos/`](experimentos/)):

| Variante (60 partidas por fila salvo la primera, 30) | Pone el hito | Aldeanos · tropa al poner | Llega a la II | Aldeanos · tropa al 8 |
|---|---|---|---|---|
| Línea de base (500/300) | 4:37 | 20 · 2 | **5:49** | 26 · 8 |
| 400/200, sin mínimo | 3:47 | 16 · 1 | 5:03 | 25 · 8 |
| 400/200, mínimo de aldeanos **al empezar a ahorrar** (16) y tropa 2 | 5:19 | 20 · 4 | 6:22 | 26 · 7 |
| … el mínimo de aldeanos **al poner el hito** | 4:21 | 18 · 3 | 5:37 | 26 · 8 |
| … tropa 1 | 4:04 | 17 · 2 | 5:17 | 25 · 8 |
| … Palmares al 80 % | 3:57 | 17 · 2 | 5:10 | 25 · 9 |
| … espera 45 s (la de ahora) | 3:58 | 17 · 2 | **5:09** | 26 · 8 |

- Pedir los aldeanos **antes de empezar a ahorrar** atrasaba todo un minuto: mientras no ahorra, la IA gasta en
  otra cosa. Pedirlos **al poner** el hito cuesta poco: los aldeanos salen igual mientras se ahorra.
- **Palmares** no entrena aldeanos: con el mínimo entero esperaba 90 s (la II a las 6:48 contra 5:10).
- **Los guaraníes** ponían el hito con 0 de tropa después de esperar: a las 4:00 tenían 6–7 rozas, 80 de madera y
  ninguna casa del arco en 9 de 10 partidas (las rozas se comen la madera). La espera de 45 s (era 90) y el kokue a
  60 (abajo) los traen a 5:10.

## 3 · La línea de base (main `905e7799`)

Torneo de la IA normal, 180 partidas (`tests/torneo.gd -- --minutes=30 --seeds=4 --terreno=pampa,cerro,vados
--hilos=4 --registro=…`) y de expertos, 90 (`tools/torneo_estilos.gd -- --nivel=experto --minutes=45 --por=2
--hilos=4 --terreno=pampa,cerro,vados --registro=…`), en una copia congelada del árbol (`.cache/base`, fuera del
repositorio). Informes: [normal](linea_base/normal/informe.md) · [expertos](linea_base/expertos/informe.md).

**`--por=2` y no 3 entre expertos:** las partidas de 45 minutos de la experta tardan ~17 minutos cada una con 4
hilos; `--por=3` eran ~10 h por torneo (se cortó a las 4 partidas). Con `--por=2`, 90 partidas, como `proceso/103`.

## 4 · Mediciones dirigidas (los pueblos en riesgo, antes del torneo)

Las mismas 30 partidas de cada pueblo de la línea de base (`--civ=… --seeds=2`, tres mapas). Detalle:
[guaraníes](experimentos/guaranies.txt) · [Palmares](experimentos/palmares.txt) ·
[Etiopía](experimentos/etiopia.txt) · [Ayutthaya y la prueba de las rozas](experimentos/ayutthaya_y_rozas.txt).

| Guaraníes (30) | Gana | II | Tropa al 5 · al 8 |
|---|---|---|---|
| Línea de base | 7 (23 %) | 6:11 | 0 · 5,5 |
| v1: etapa 1 + II + mínimo (tropa 1, espera 90 s) | **1** | 5:36 | 2,5 · 3 |
| v2: v1 sin los datos guaraníes de la etapa 1 | 4 | 5:43 | 2 · 6 |
| v3: v1 con la yerba a 800 | 3 | 5:54 | 2 · 3 |
| v4: v3 + kokue a 60 + espera 45 s | 8 (27 %) | 5:08 | 0,5 · 3 |
| v6: v4 + jinete noble 90/45 | 11 (37 %) | 5:08 | 0,5 · 3 |
| v7: v6 + Kraal y Wat + rozas desde 14 aldeanos (**no aplicado**) | 13 (43 %) | 6:07 | 2 · 4,5 |

- **La caída de v1 tiene dos partes:** la II barata con el mínimo (sin los datos guaraníes: 4 de 30) y la yerba a
  700 (su riqueza): las dos cosas juntas, 1 de 30.
- **Rozas desde 14 aldeanos** (que la IA cace antes de abrir rozas): ganó 13, pero contra los cinco que no son
  Ayutthaya bajó de 10 a 7 de 24 y la II se atrasó un minuto. No se aplicó.
- **Palmares** (30): 18 → 10 (60 → 33 %). Los otros suben a la II 40 s antes y Palmares no (5:10 los dos); y pierde
  el centro de 2800, el guerrero de 130 y el flecheiro de 8. En el torneo entero quedó en 50 %: no hizo falta tocarlo.
- **Etiopía** (30): 15 → 20 (50 → 67 %), **12 de 12 contra los guaraníes** y 90 % en los vados: el jabalinero con el
  alcance común (5500, era 4000) y la II barata la hacen la primera en subir (5:00) con el plan montado. Con el
  jinete noble a 90/45: 13 (43 %).

## 5 · El pase de balance (por datos, con causa medida)

| Qué (archivo) | Antes → después | Causa medida |
|---|---|---|
| Yerba y roza en la tasa común (`unidades.json`) | — → 800 y 900 (las del ava) | La ka'a es la riqueza guaraní y solo la junta el ava: con 700, 1 de 30 (v1) |
| Kokue (`guaranies.json`) | 90 → 60 de madera (la granja común) | A las 4:00, 11 de 19 en la madera y 254 de alimento contra 400 del hito: la roza nueva cada 500 de alimento se comía la madera |
| Espera del mínimo (`reglas.json`) | 90 → 45 s | Los guaraníes ponían el hito con 0 de tropa a los 90 s: sin casa del arco no podían juntarla |
| Jinete noble (`etiopia.json`) | 80/40 → 90/45 | Etiopía 67 % con la normal (12 de 12 contra los guaraníes); en sus 30 cruces, 67 → 43 % |
| Kraal real (`ayutthaya.json`) | elefante cada 120 → 150 s; entrena al 60 → 75 % | 75 % entre expertos cuando sale (27 de 36) en la línea de base; con 120 s ya era 78 % en `proceso/103` |
| Wat Mahathat (`ayutthaya.json`) | aura de 40 % solo al alimento → 15 % al alimento, la madera y la riqueza | 0 de 21 entre expertos en la línea de base (0–14 % en tres torneos). Con 25 % pasó a 83 % con la normal (24 de 29, torneo cortado); con 15 %, 53 % en los 30 cruces de Ayutthaya |

Nada de esto cambia cómo se juega un pueblo: el kokue se agota y se quema igual, el noble sigue desde la I, el corral
sigue trayendo elefantes y el wat sigue siendo el hito de la economía.

## 6 · Después: la IA normal (las mismas 180 partidas)

[Informe](despues/normal/informe.md) · [comparación y cruces](experimentos/normal_final.txt) ·
[remontadas antes](experimentos/remontadas_base_normal.txt) y [después](experimentos/remontadas_final_normal.txt).

| Pueblo | Línea de base | **Después** | cerro · pampa · vados | II (antes → después) |
|---|---|---|---|---|
| Ayutthaya | 45 % | **52 %** | 50 · 65 · 40 | 6:13 → 5:36 |
| Etiopía | 48 % | **47 %** | 35 · 65 · 40 | 5:20 → 5:09 |
| Guaraníes | **22 %** | **45 %** | 30 · 30 · 75 | 6:11 → 5:14 |
| Mapuches | 50 % | **47 %** | 45 · 50 · 45 | 5:54 → 5:17 |
| Palmares | **68 %** | **50 %** | 65 · 40 · 45 | 5:13 → 5:17 |
| Tawantinsuyu | **65 %** | **60 %** | 75 · 50 · 55 | 5:30 → 4:44 |

**Los seis entre 45 y 60 %** (antes 22–68 %). Hitos de Ayutthaya con la normal: Kraal real 38 → 50 %, Wat 50 → 54 %.

| Métrica (normal) | `proceso/103` final | Línea de base | **Después** |
|---|---|---|---|
| Edad II (mediana, Q1–Q3) | 5:42 | 5:47 (5:19–6:13) | **5:14** (4:55–5:32) |
| Primera escaramuza | 6:29 | 6:22 | **5:34** |
| Gana el de más edad | 94 % | 95 % | **90 %** |
| Gana el de más ejército | 85 % | 79 % | 85 % |
| Remontadas | 19 % | 21 % | **25 %** |
| El primero en la II gana la partida | — | 66 % | **55 %** |
| El que va atrás ataca la base del líder después del 20 y gana | 2 % | 9 % | 2 % |
| Aldeanos · tropa al minuto 8 | 24 · 7 | 24 · 7 | 25 · 7 |
| IDE por plan | 0,78 | 0,75 | 0,80 |

## 7 · Después: expertos

90 partidas, las mismas de la línea de base (`tools/torneo_estilos.gd -- --nivel=experto --minutes=45 --por=2
--hilos=4 --terreno=pampa,cerro,vados`), corridas el 2026-12-18 sobre la rama con `main` ya junto. [Informe](despues/expertos/informe.md) ·
[comparación](experimentos/expertos_final.txt) · [remontadas antes](experimentos/remontadas_base_expertos.txt) y
[después](experimentos/remontadas_final_expertos.txt). Las primeras 36 salieron iguales al parcial del 2026-12-11.

| Pueblo | Línea de base | **Después** | Estilo | Línea de base | **Después** |
|---|---|---|---|---|---|
| Ayutthaya (57) | 47 % | **44 %** | rush | **77 %** | **43 %** |
| Etiopía (60) | 55 % | **48 %** | hostigador | 67 % | **63 %** |
| Guaraníes (18) | 50 % | **72 %** | castillo rápido | **27 %** | **60 %** |
| Mapuches (18) | 56 % | **44 %** | control | 53 % | 53 % |
| Palmares (15) | 40 % | **60 %** | tortuga | 40 % | 50 % |
| Tawantinsuyu (12) | 42 % | **50 %** | boom | 37 % | **30 %** |

| Métrica (expertos) | Línea de base | **Después** |
|---|---|---|
| Edad II (mediana, Q1–Q3) | 5:43 (5:08–6:58) | **5:17** (4:59–7:20) |
| Edad II sin el rush · el rush | — · 9:06 | 5:01–5:25 por estilo · 8:55 |
| Edad III · IV | 15:28 · 24:21 | 15:36 · 25:17 |
| Primera escaramuza · primera pelea grande · la que decide | 4:39 · 16:58 · 26:53 | 4:39 · 16:33 · 25:44 |
| Gana el de más edad · el de más ejército | 100 · 88 % | **94 · 85 %** |
| Remontadas | 32 % | **36 %** |
| El primero en la II gana la partida | — | 56 % |
| Kraal real · Wat Mahathat (gana cuando sale) | 75 % · 0 % (0/21) | **61 %** (22/36) · **14 %** (3/21) |
| Finales: sitios · reloj · conquista · maravilla | 60 · 21 · 7 · 1 | 53 · 27 · 6 · 4 |

- **Las metas de la etapa:** ningún estilo arriba del 65 % (antes el rush 77 %): **sí**. Pueblos entre 40 y 60 %
  con la normal: **sí** (45–60). Entre expertos, cinco de seis entre 44 y 60 %.
- **Guaraníes 72 % (13 de 18)** pasa el 65 % de `diseno/33`, pero son 6 cruces de 3 partidas y casi todo es un solo
  cruce: tortuga contra el boom etíope, 0 → 3 de 3 (los dos que ya ganaban 3 de 3 siguen igual; contra el hostigador
  etíope, 1 → 0 de 3). Con la normal, en 180 partidas, quedan en 45 %. No se tocó: con 18 partidas no hay causa
  medida; se mira en el torneo de la etapa 2 (`PENDIENTES`).
- **La II tardía del parcial era el rush.** Sin contar el rush, Ayutthaya sube a las 5:01 (era 5:19); Etiopía, a las
  5:39 (era 5:02): es la única que sube más tarde, por el jinete noble más caro (90/45) y el mínimo de la experta
  (17 aldeanos y 2 de tropa). Dentro de la espera de 45 s; queda anotado.
- **El boom bajó a 30 %** (37): es el estilo que más sufre la carga del hostigador y la II barata de los demás. No
  pasa ningún límite de las metas; va al pase de la etapa 2.
- **Kraal real 75 → 61 %** y **Wat 0 → 14 %** (3 de 21): el Kraal ya no decide solo; el Wat sigue flojo entre
  expertos (con la normal, 54 %).

## 8 · La lectura del panel

**A (analista):** «La banda se cerró de 22–68 a 45–60 con la normal, y por primera vez los guaraníes están adentro
sin tocar su motor: les devolvimos la tasa de su riqueza, abaratamos la roza y frenamos a Etiopía, que se los comía.
Lo que más me importa es otro número: **el primero en la II gana el 55 %** (era 66): la II barata no decide.»
**V (veterano):** «La II a las 5:14 y la primera escaramuza a las 5:34 todavía no son el AoE4 (4:30, 4:50), pero
ganamos medio minuto sin que nadie llegue a la II pelado: el mínimo pide 16 aldeanos y un soldado. Con el mínimo
puesto al ahorrar, la II se iba a las 6:22; puesto al colocar el hito, cuesta 6 segundos.»
**A:** «"Gana el de más edad" baja de 95 a 90 y las remontadas suben de 21 a 25. No es la meta (< 80 %, ≥ 30 %),
pero va para el lado correcto con una etapa de solo datos. El de más ejército sube a 85: con la II antes, el que
arranca la tropa antes llega con ventaja.»
**V:** «El Wat: tres torneos seguidos casi en cero entre expertos. Tocar el porcentaje del arroz no alcanzaba; el aura
a toda la recolección sí lo mueve (con 25 % se pasó, 83 %). Con 15 % la normal lo gana la mitad; entre expertos pasó de 0 a 3 de
21: sale del cero, no de la cola.»
**A (expertos):** «El rush bajó de 77 a 43 y el castillo rápido subió de 27 a 60: con la II a 400/200, subir rápido
vuelve a ser un plan, y el rush ya no gana solo por llegar primero. Los seis estilos entre 30 y 63.»
**V (expertos):** «Los guaraníes a 72 me hacen ruido, pero es un cruce que se dio vuelta en 3 partidas. No toco nada
con 18 partidas; lo miro en el próximo torneo.»

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **2450488439** (era 827098674) ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 200 unidades, 600 ticks: **4,66 ms** por tick, peor 57,6 (presupuesto 100) ([salida](pruebas/bench.txt)) |
| `tests/civ_smoke.gd` | sin errores ([salida](pruebas/civ_smoke.txt)) |
| `tests/campaign_smoke.gd` | igual que la línea de base, línea por línea ([salida](pruebas/campaign_smoke.txt), [antes](pruebas/campaign_smoke_linea_base.txt)) |
| `tests/guardado.gd` | **GUARDADO: OK**; la versión del guardado pasa a 4 (lo guardado antes no llega al mismo hash) ([salida](pruebas/guardado.txt)) |
| `tests/mecanicas.gd` | **MECANICAS: OK** (0 avisos de diseño) ([salida](pruebas/mecanicas.txt)) |
| `tests/salud_ia.gd` | Los avisos de siempre (mercado; mapuches con 1 de tropa al 12, tenían 3); Ayutthaya sube a la II a las 7:20 en esta semilla (12:58 en la línea de base) ([salida](pruebas/salud_ia.txt), [antes](pruebas/salud_ia_linea_base.txt)) |
| `tests/tutorial_letra.gd`, modos letra e indefenso | **OK** y **OK** ([letra](pruebas/tut_letra.txt), [indefenso](pruebas/tut_indefenso.txt)) |
| `tests/arte_guerra.gd` | **OK** |
| `tests/maravilla.gd` | **OK**, al día con C-158 a (ninguna maravilla da efecto; la corte se muda con Fasil Gəbbi en pie) |
| `tests/asedio.gd`, `tests/saberes.gd` | **OK** (el kamphaeng ya no pide madera: la prueba mira el costo común) |
| Autotest con ventana, `--civ=guaranies --terreno=pampa` | **AUTOTEST: OK** (264), después de poner al día una cuenta de la prueba; repetido al retomar, con `main` junto: OK al primer intento ([salida](pruebas/autotest_guaranies_pampa.txt)) |

Al retomar (2026-12-18), con `main` junto, se repitieron `test_determinism` (**2450488439**, igual), `guardado`
(OK), `bench`, `civ_smoke`, `campaign_smoke` (igual línea por línea), `mecanicas`, `tutorial_letra` en los dos modos
y el autotest con ventana: todo OK.

![Autotest con ventana, guaraníes en pampa](img/autotest_guaranies_pampa.jpg)

![La partida al segundo 3, con main junto (guaraníes en pampa)](img/partida_tras_main.jpg)

## Tropiezos

- **Al retomar, `.cache/res` ya no estaba** (la copia vieja se borró con la mudanza): los registros salieron de
  `registros/*.jsonl.gz` y `archivar.sh` ahora saltea lo que falta (las mediciones dirigidas de Ayutthaya y la
  prueba de las rozas quedan como se archivaron). La copia nueva no tenía `.godot`: hubo que importar el proyecto
  una vez (`--import`, ~850 MB) antes de las pruebas.
- **El autotest falló en una sola casilla**, «la ficha del hito en obra dice cuánto falta con 4» (0:45 contra 1:30):
  no era el entorno ni esta etapa. La prueba calculaba el potirõ con la cuenta de antes de `proceso/111` (que ahora
  suma sobre la regla común); se puso al día en `src/game/main.gd` y pasó.
- **El mínimo de aldeanos al empezar a ahorrar** atrasó la II un minuto (5:19 en lugar de 3:47 para poner el hito):
  la IA que no ahorra gasta. Se pasó al momento de poner el hito.
- **El Wat con 25 %** se pasó de largo (83 % con la normal): se cortó el torneo a las 44 partidas y se midió 15 %
  en los 30 cruces de Ayutthaya antes de repetir el torneo entero.
- **El torneo de expertos con `--por=3` iba a tardar ~10 h** cada vez: se hizo con `--por=2` (§3).
- **Los datos se leen en cada partida:** la línea de base corrió en una copia congelada (`.cache/base`) y en el árbol
  no se tocó `data/` con un torneo corriendo.
- La prueba de la caída guaraní mezcló dos causas (la II con el mínimo y la yerba): se separaron con v2 (sin los
  datos guaraníes) y v3 (con la yerba de antes).

## Archivos

- `data/edades.json` (la II), `data/reglas.json` (`subir_minimo` por dificultad), `data/unidades.json` (roza y
  yerba en la tasa común), `data/edificios.json` (la maravilla sin efecto), `data/civs/*.json` (las filas de §1 y el
  pase de §5).
- `src/sim/sim_ai.gd`: `_climb_min`, `_climb_short`, el hito que espera el mínimo en `_buildings`, la tropa antes que
  lo del hito en `_production`, `_min_army` con el mínimo.
- `src/game/guardado.gd` (versión 4), `src/game/main.gd` (la cuenta del potirõ en el autotest), `tests/maravilla.gd`,
  `tests/asedio.gd`.
- `docs/04-decisiones.md` (D-042), `docs/diseno/33` (etapa 1 hecha), `docs/09-estado.md`, `proceso/PENDIENTES.md`,
  `proceso/EN-CURSO.md` y `proceso/README.md`.
- Esta carpeta: `ritmo.gd` (la subida partida por partida), `comparar.py` y `cruces.py` (los registros antes y
  después), `lanzar.sh`, `pruebas.sh`, `archivar.sh`, `experimentos/`, `linea_base/`, `despues/`, `registros/`
  (comprimidos), `pruebas/`, `img/`.

## Commits

- Proceso 117 (en curso): etapa 1 de lo común y lo propio, la II a 400/200 con el mínimo de la IA para subir, pase
  de balance por datos.
- Proceso 117 (WIP, en pausa por la mudanza del repositorio): IA normal medida; expertos cortados a las 36 de 90.
- Merge de `main` (118, 119, la mudanza) en la etapa 117.
- Proceso 117: torneo de expertos entero (estilos 30–63 %, pueblos 44–72 %), §7, documentos al día.

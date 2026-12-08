# 86 · Defensa del centro (y si nerfeamos de más a los mapuches)

> **Pedido (2026-12-08):** dos tareas del autor.
> 1. «Verifiquemos si no los nerfeamos demasiado. Analicemos si esos valores están bien.» (la ruka a 50 de madera y 50 de alimento y el lof a 150 y 100, `proceso/85`).
> 2. Defensa del centro, «muy importante para el early game»: como en AoE4, el centro pega más, unos pueblos tienen centros más fuertes que otros y con muchos aldeanos adentro tira más flechas. Que la incursión temprana se conteste refugiando, sin que el centro sea una fortaleza que mata todo, y que la IA use la campana.
>
> **Quiénes:** los expertos de AoE4 (un veterano y un analista de torneos) y los historiadores.
>
> **Decisión:** D-037 (`docs/04-decisiones.md`).

## Resultado

1. **Un error de alcance que explicaba casi todo.** El edificio medía el alcance de sus flechas desde su medio, pero la interfaz lo dibuja desde el borde (`mundo_capa._draw_reach`), como el AoE4. El centro de 4×4 tiraba a 5 casillas de su pared y no a 7, y el lof a 4,5 y no a 6: **el hondero (alcance 5,5) le ganaba en alcance a todos los centros**. Con 15 aldeanos adentro, el centro tardaba 55 a 87 s en matar a 8 honderos que se le paraban al lado. Ahora mide desde el borde (`Sim.find_enemy`), como lo muestra la pantalla; vale para todo edificio que dispara (las torres ganan una casilla, la fortaleza dos).
2. **Centro más fuerte y guarnición con tope, como el AoE4**: dos flechas propias de 8 (antes 5) y una flecha de 6 por cada alojado, hasta 10 (antes una de 5 por alojado, sin tope). Con 15 adentro tira 12 flechas (antes 17): no es una fortaleza.
3. **Diferencias por pueblo** con base histórica (tabla «Por pueblo»).
4. **Mapuches**: el lof sube un poco y sigue siendo el centro más flojo; **la ruka refugia a 5** con la campana; y la ruka baja a **50 de madera y 25 de alimento**. Veredicto de la primera tarea: en los primeros 10 minutos sí los habíamos nerfeado de más (sección «Mapuches»).
5. **La campana de la IA**: suena con un tiempo de reacción por dificultad (fácil 8 s, normal 4, difícil 2, experta 1). La campana también por los depósitos lejanos se probó y quedó apagada: el hostigador mataba el triple de aldeanos. El aviso de la campana dice cuántos se refugian, que cada uno suma una flecha y que la misma tecla (B) llama a calma; la ayuda lo dice.

![El lof elegido: el círculo de alcance se dibuja desde el borde (6 casillas) y ahora la simulación mide igual; el panel dice «Guarnición 0/10 · 2 flechas»](img/lof_alcance.jpg)

## AoE4: los números

Fuente: los datos del juego que publica [aoe4world](https://data.aoe4world.com/) ([`buildings/all-unified.json`](https://github.com/aoe4world/data), bajado el 2026-12-08; la ficha del centro trae las armas en la variante del centro capital de la Orden del Temple, que es la del centro común con un arma de más) y las notas del parche 9.2.628 ([aoe4world, Zhu Xi](https://aoe4world.com/explorer/civs/zhuxi/patches/patch-92628)). Los mongoles: [aoe4world, ger](https://aoe4world.com/explorer/civs/mongols/buildings/ger), [ageofempires.com](https://www.ageofempires.com/games/age-of-empires-iv/civilizations/mongols/).

| | Vida | Arma propia | Flechas de la guarnición | Guarnición | Costo, tiempo |
|---|---|---|---|---|---|
| Centro capital (el de arranque) | 7000 (Temple 8000) | arco, **8** de daño, cada **1,875 s**, alcance **8** | **una por alojado**, **6** de daño cada 3,875 s, alcance 8 (6 en los hitos-centro desde el 9.2.628) | **15** | — |
| Centro común | 2500 | el mismo arco | una por alojado | **8** (abasí y ayubí, 10) | 400 madera y 300 piedra, 165 s (chinos 82,5 s; mongoles 750 de madera) |
| Puesto avanzado (outpost) | 750 | ninguna hasta la mejora (arco 10 cada 1,125 s, alcance 6) | 6 cada 3,875 s por alojado | 5 | 100 de madera, 60 s |
| Torre de muralla de piedra | 3000 | balista 60 cada 3,875 s, alcance 9 | — | — | 250 de piedra, 90 s |
| Torreón (keep) | 5000 | arco 12 en ráfagas de 3, alcance 8 | sí | 15 | 900 de piedra, 180 s |
| Casa de Delhi y tughlaq | 750 | — | 6 por alojado, hasta 5 | 5 | 50 de madera |

Diferencias entre civilizaciones del AoE4: los bizantinos tienen 75 de armadura a distancia en el centro (los demás 50); el abasí y el ayubí guardan 10 en el centro común; los japoneses suman aspilleras con los hitos (mansión y palacio del daimio); el castillo y los torreones-hito (Lancaster, Valdemar) tiran mucho más (flecha de guarnición de 10 cada 2,6 s, hasta 20); los mongoles no tienen torres de piedra y su centro común sale 750 de madera. La relación que copiamos: **una flecha por alojado, más floja que la del arco propio, con tope**; el centro solo pega poco y el refugio lo vuelve peligroso.

## Antes y después

Nuestro centro: `data/edificios.json → centro`. El alcance «efectivo» es desde la pared del edificio.

| | Antes | Después |
|---|---|---|
| Flechas propias | 2 de **5** | 2 de **8** |
| Por alojado | 1 de 5, **sin tope** (15 adentro: 17 flechas) | 1 de **6**, **hasta 10** (15 adentro: 12 flechas) |
| Alcance | 7 desde el medio = **5 desde la pared** | **7 desde la pared** |
| Daño por andanada, 15 adentro, contra armadura 0 | 85 | 76 |
| Contra el jinete (armadura a distancia 4) | 17 (1 por flecha) | 32 |

Incursión de 8 honderos (`tools/defensa_centro.gd`, 90 s; A: llegan al pie del centro con N aldeanos adentro; B: 20 aldeanos trabajan a 4–9 casillas del lado por donde llegan y la campana suena cuando el primero entra a 16 casillas). Llaqta (los otros centros comunes dan lo mismo):

| | Antes | Después |
|---|---|---|
| A, 0 adentro | 4 de 8 muertos | 8 de 8 en 76 s |
| A, 5 adentro | 8 de 8 en 67 s | 8 de 8 en **25 s** |
| A, 10 adentro | 8 de 8 en 72 s | 8 de 8 en **17 s** |
| A, 15 adentro | 8 de 8 en 55 s | 8 de 8 en 17 s (el tope) |
| B, sin campana | 20 aldeanos perdidos, 3 incursores muertos | 20 perdidos, **8 muertos** |
| B, con campana | 5 perdidos, 8 muertos | 5 perdidos, 8 muertos |

Lof mapuche, antes y después: A con 8 adentro, 8 en 72 s → con 10 adentro, 8 en 20 s; B con campana, 12 aldeanos perdidos → 10 (en la prueba no hay rukas: en la partida, la ruka refugia a los que no entran en el lof).

Seis jinetes (armadura a distancia 4) contra la llaqta: con 15 adentro morían 3 de 6 y le sacaban 1276 de vida; ahora mueren los 6 en 77 s y le sacan 840. **Lo que queda:** sin guarnición, 6 jinetes le sacan al centro 1500 de vida en 90 s (el choque pega 45 % a los edificios). En el AoE4 el jinete casi no le hace nada a un centro: es otro tema (contadores contra edificios), anotado en C-135.

Salidas: [antes, honderos](pruebas/defensa_antes_honderos.txt) · [antes, jinetes](pruebas/defensa_antes_jinetes.txt) · [primer ajuste](pruebas/defensa_v1_honderos.txt) · [después, honderos](pruebas/defensa_despues_honderos.txt) · [después, jinetes](pruebas/defensa_despues_jinetes.txt).

## Por pueblo

| Pueblo | Centro | Cambio | Por qué |
|---|---|---|---|
| Tawantinsuyu | Llaqta | el común | Centro administrativo del Qhapaq Ñan; lo fuerte del inca es el *hatun pukara* (su fortaleza) y la pirca, no la llaqta |
| Guaraníes | Oga guasu | **refugia a 20** (el común, 15); flechas con el tope común | La casa grande del linaje, con decenas de familias bajo un techo y empalizada alrededor (Montoya, 1639; Melià, 1986 [verificar los pasajes]) |
| Etiopía | Kätäma (la corte que se muda) | **7 por alojado, hasta 12** | Un campamento sin muralla, con los regimientos (*chewa*) acampados en orden fijo alrededor de la tienda real (Pankhurst, 1967 y 1982 [verificar los pasajes]): lo fuerte es la gente adentro |
| Ayutthaya | Wang (palacio) | **3 flechas propias** | El palacio real dentro de la ciudad isla, con muros de ladrillo almenados y baluartes (*pom*) (Baker y Phongpaichit, 2017 [verificar el pasaje]) |
| Palmares | Cerca real | **2800 de vida** (el común, 2400); flechas comunes | La cerca de palos del Macaco, con portones y fosos con estrepes, que resistió las entradas (Blaer, 1645; relación de 1694 [verificar]). Sus aldeanos llegan por la fama: la cerca no entrena gente |
| Mapuches | Lof (centro chico, hay varios) | **2 de 7** (antes 2 de 4), **6 por alojado hasta 8**, guarnición 10 (antes 8), 1600 de vida y alcance 6; **la ruka refugia a 5** | El lof no tenía cerca: contra el malón y la maloca la defensa era dispersarse y esconderse, y cada familia en su ruka. Más flojo que el común, pero repartido |

Lo que quedó afuera a propósito: la amba etíope es un sitio de altura, no la corte (no se toca); un lof que se desarma y se muda como la kätäma pide una unidad nueva (consulta C-136).

## Mapuches: ¿los nerfeamos de más?

`tools/infra_temprana.gd`: las 30 partidas del torneo (mismas semillas, lados y terreno) hasta el minuto 15; en los minutos 5, 10 y 15, aldeanos, lo juntado y el alimento y la madera gastados en casas, depósitos y centros (la ruka va a «casas», el lof a «centros»). Promedio de los 10 juegos de cada pueblo.

| Minuto 5 / 10 / 15 | Aldeanos | Militar (pob.) | Infraestructura (A+M) | Primer lof nuevo |
|---|---|---|---|---|
| Mapuches antes de `proceso/85` (lof almacén a 110) | 21,0 / 30,3 / 40,4 | 4,6 / 12,4 / 23,1 | 343 / 470 / 555 | a los 0:42, en 10 de 10 |
| **Mapuches en `proceso/85`** (ruka 50+50) | **18,9 / 25,6 / 37,9** | **1,1 / 8,2 / 19,0** | **491 / 833 / 1122** | a los 4:18, en 5 de 10 |
| Mapuches, este paso (ruka 50+50, con la defensa nueva) | 20,7 / 27,9 / 35,6 | 1,1 / 9,9 / 15,4 | 481 / 823 / 1050 | a los 4:18, en 5 de 10 |
| Tawantinsuyu (`proceso/85`) | 20,7 / 28,9 / 35,5 | 3,9 / 8,3 / 25,3 | 270 / 460 / 675 | — |
| Etiopía | 20,4 / 28,9 / 40,3 | 1,8 / 11,0 / 22,8 | 205 / 455 / 720 | — |
| Guaraníes | 20,8 / 31,5 / 38,0 | 0,8 / 10,1 / 21,3 | 262 / 470 / 695 | — |
| Ayutthaya | 17,3 / 25,3 / 35,5 | 2,7 / 12,4 / 16,9 | 170 / 305 / 380 | — |
| Palmares (sin aldeanos del centro) | 13,0 / 20,9 / 32,7 | 6,3 / 10,0 / 15,2 | 185 / 290 / 533 | mocambo a los 0:30 |

Tablas completas: [antes de 85](pruebas/infra_pre85.txt), [85](pruebas/infra_base85.txt), [este paso, primer ajuste](pruebas/infra_v1.txt) (resumen con `python3 tools/infra_temprana_resumen.py`). La IA de prueba no se expande con centros nuevos en 15 minutos: los demás pueblos tienen 0 de 10.

**Lectura de los expertos.** En `proceso/85` el mapuche gasta en infraestructura **casi el doble** que los demás a los 10 minutos (833 contra 305–470), y casi todo es la ruka (580): cada 10 de población le cuesta 100 y no 50, y además levanta rukas como depósito. A los 5 minutos tiene el menor ejército (1,1) y dos aldeanos menos que el inca y el etíope a los 10. Para el minuto 15 se recupera (lo juntado está entre los más altos). El mongol del AoE4, que es el modelo, paga **cero** en casas (arranca con la población máxima) y 100 de madera por *ger*: por 3 depósitos y la población, 300. El mapuche pagaba las dos cosas. **Sí: en los primeros 10 minutos estaban nerfeados de más; en el total, no** (torneo de `proceso/85`: 50 %). El lof (150 + 100, +45 %) está bien: el primero nuevo sale a los 4–5 minutos en la mitad de las partidas, que es la expansión temprana que el autor quería frenar.

**Ajuste:** la ruka baja a **50 de madera y 25 de alimento** (75: más que la casa común de 50, menos que el *ger* de 100). Torneo dirigido (`--civ=mapuches --seeds=4`, 20 partidas, con la defensa nueva): 7 de 20 con 50 + 50 (35 %, dentro del torneo del hito v1) → [**13 de 20**](pruebas/torneo_mapuches_v2.txt) con 50 + 25 (con la campana por los depósitos todavía prendida); en el torneo del hito final, **60 %**.

## La campana

- **Jugador.** Ya había campana con un botón en el centro (Z) y una tecla global (B), con el toque de calma en la misma tecla, y el panel del centro ya decía «Guarnición 5/15 · 7 flechas». Faltaba que se entendiera qué hace: el aviso ahora dice «¡Campana! 14 aldeanos se refugian: cada uno suma una flecha al centro · B otra vez: toque de calma», la ayuda (F9) nombra la tecla global y la descripción del botón dice que cada alojado suma una flecha.
- **IA** (`sim_ai._alarm`). Antes tocaba en cuanto veía 2 soldados enemigos (y más que los propios) cerca de un centro, solo al pensar (la fácil, cada 3 s). Ahora:
  - **Reacción por dificultad** (`dificultades.*.campana_reaccion_ticks`): fácil 80 ticks (8 s), normal 40, difícil 20, experta 10. La amenaza tiene que seguir ahí ese tiempo.
  - **En los depósitos: probado y apagado** (`campana_en_depositos`, en `false` en las cuatro dificultades). La idea era que sonara cuando el hostigador caza aldeanos junto al almacén lejano. En el torneo de estilos fue al revés: los aldeanos de ese almacén corrían hasta 25 casillas al centro por delante de la incursión y el hostigador mató una mediana de 44,5 aldeanos por partida (antes 15) y ganó el 70 %. Apagado: 13,5 y 50 %. El código queda, por si un refugio cerca del depósito (la ruka) lo vuelve útil.
  - Los aldeanos que suben al toque siguen siendo los más amenazados (`campana_por_enemigo`), y la calma, igual: 5 s sin enemigos cerca.

## Torneos

**Torneo del hito** (`tools/torneo_paralelo.sh SALIDA 30 4 4` = `tests/torneo.gd -- --minutes=30 --seeds=4`, 60 partidas, 4 procesos):

| Pueblo | Antes (`proceso/85`, 4 semillas) | v1 (defensa, ruka 50+50) | v2 (ruka 50+25, campana por depósitos) | **Final** (sin campana por depósitos) |
|---|---|---|---|---|
| Ayutthaya | 25 % | 40 % | 30 % | **45 %** |
| Etiopía | 30 % | 45 % | 35 % | **60 %** |
| Guaraníes | 65 % | 60 % | 55 % | **50 %** |
| Mapuches | 60 % | 35 % | 65 % | **60 %** |
| Palmares | **70 %** | 50 % | 45 % | **45 %** |
| Tawantinsuyu | 50 % | 70 % | 70 % | **40 %** |
| Por destrucción | 17 de 60 | 10 de 60 | 7 de 60 | 12 de 60 |

Salidas: [antes](pruebas/torneo_hito_antes.txt) · [v1](pruebas/torneo_hito_v1.txt) · [v2](pruebas/torneo_hito_v2.txt) · [final](pruebas/torneo_hito.txt).

**Los seis entre 40 y 60 %.** Palmares baja de 70 a 45 % (su incursión de honderos ya no le gana en alcance a los centros) y Etiopía sube de 30 a 60 %. La campana por los depósitos, que en la v2 dejaba al Tawantinsuyu en 70 % y a Ayutthaya en 30 %, hacía correr aldeanos por delante de la incursión: apagada, los dos vuelven al rango. Con 20 partidas por pueblo el error es de ±11 puntos.

Mapuches contra Palmares sigue 0 de 4, pero ahora las cuatro llegan al reloj y se deciden por puntos (en `proceso/85` la incursión mataba 8 aldeanos y encerraba al resto en el lof).

**Torneo de estilos** (`tools/torneo_estilos.gd -- --nivel=experto --minutes=45 --por=6 --con=hostigador --hilos=4`: los 30 cruces del hostigador contra los otros cinco estilos, mismas semillas en las tres columnas; la base, en un worktree aparte con `proceso/85`):

| | Antes (`proceso/85`) | Con la campana por los depósitos | **Final** |
|---|---|---|---|
| Hostigador | 60 % (18 de 30) | 70 % (21 de 30) | **50 % (15 de 30)** |
| Aldeanos que mata el hostigador (mediana por partida) | 15 | 44,5 | 13,5 |
| Aldeanos que le matan al hostigador | 12,5 | 1 | 11,5 |
| Aldeanos del rival al minuto 15 (mediana) | 41 | 42,5 | **45** |

El 63 % de `proceso/69` era sobre 90 partidas; en estas 30 la base daba 60 %. Final: el hostigador queda en 50 % y ningún cruce pasa de 4 de 6. Salidas: [antes](pruebas/estilos_antes-resumen.md) · [con depósitos](pruebas/estilos_v1-resumen.md) · [final](pruebas/estilos_final-resumen.md) (y los `.jsonl`).

## Tropiezos

- **La prueba de la incursión no medía nada al principio.** Los incursores aparecían dentro del bosque que rodea la base (sin camino) o iban al medio del centro (casilla sólida) y se quedaban quietos. Ahora buscan un lado por donde se llega caminando (una sonda con `_set_goal`) y van al pie del centro.
- **Ese mismo error escondía el del alcance**: con los honderos quietos a 11 casillas parecía que el centro no les llegaba por la distancia del lado; recién con los incursores encima se vio que el centro no los alcanzaba ni al pie.
- `tests/tutorial_letra.gd --modo=indefenso` **gana** (con 3 aldeanos), igual que en `proceso/84` (también ganaba con 3). La prueba acepta las dos salidas; la incursión del tutorial sigue matando casi a todos los aldeanos del que no se defiende, pero el pedido de que «pierda» ya no se cumplía antes de este paso. Anotado en C-137.
- Dos baselines en worktrees aparte en disco (`p86-base85`, `p86-pre85`), no en `/tmp`, para no tocar los datos mientras corrían las mediciones.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **960404** (igual: 5 minutos con los pueblos por defecto, sin combate junto a un centro ni rukas) ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 14,6 ms de promedio, peor 83 ms (presupuesto 100; antes 14,5 y 87) ([salida](pruebas/bench.txt)) |
| `tests/civ_smoke.gd` | Los tres cruces juegan ([salida](pruebas/civ_smoke.txt)) |
| `tests/campaign_smoke.gd` | Las 30 misiones abren y avanzan ([salida](pruebas/campaign_smoke.txt)) |
| `tests/arte_guerra.gd` | **OK**, arte-5 con oro ([salida](pruebas/arte_guerra.txt)) |
| `tests/tutorial_letra.gd` | letra: victoria a las 9:46; indefenso: victoria a las 12:25 con 3 aldeanos, igual que en `proceso/84` (ver tropiezos y C-137) ([letra](pruebas/tutorial_letra.txt), [indefenso](pruebas/tutorial_indefenso.txt)) |
| `tests/movimiento_qol.gd` | **OK** ([salida](pruebas/movimiento_qol.txt)) |
| `tests/salud_ia.gd` | 3 pueblos con avisos (antes 4); mapuches **OK** (II a las 6:07) ([salida](pruebas/salud_ia.txt)) |
| `tests/respuestas_mecanicas.gd` | **OK** ([salida](pruebas/respuestas_mecanicas.txt)) |
| Autotest con ventana, `--civ=mapuches --terreno=llano` | **OK**, 237 controles, entre ellos «la campana refugia aldeanos» y «B toca la campana sin elegir el centro, y otra vez la calma» ([salida](pruebas/autotest_mapuches.txt)) |
| `tools/defensa_centro.gd` (nuevo) | Tablas de arriba |
| `tools/infra_temprana.gd` (nuevo) | Tabla de los mapuches |
| Torneo del hito, dirigido y de estilos | Tablas de arriba |

## Commits

- Proceso 86: defensa del centro (alcance desde el borde, flechas de la guarnición con tope, centros por pueblo, campana de la IA) y la ruka a 50 + 25, D-037.

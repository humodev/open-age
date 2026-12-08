# 85 · Mapuches: la ruka recibe los recursos (camino mongol)

> **Pedido (2026-12-08):** el autor cambió C-26 a: «Prefiero el camino mongol, donde la casa recibe los recursos. Y ajustar los precios: el lof es probablemente demasiado barato (solo madera y poca), hace que expandirse sea muy fácil.»
>
> **Quiénes:** los expertos de AoE4 (economía, IA, torneo) y los historiadores (qué guardaba la ruka y qué era el lof).
>
> **Decisión:** D-036 (`docs/04-decisiones.md`), que reemplaza a C-26 a.

## Resultado

La ruka es casa y depósito, como el ger mongol del AoE4: recibe todos los recursos y da población. El lof deja de ser el almacén con el que se expandía el mapuche y pasa a ser un centro chico (gente, población, territorio), más caro y con alimento en el costo.

![La grilla del che: la ruka como «Casa y depósito», primera casilla de Economía](img/ruka_ayuda.jpg)

| | Antes | Después |
|---|---|---|
| Ruka | 50 de madera, 18 s, +10 de población | **50 de madera y 50 de alimento**, 22 s, +10 de población, **recibe alimento, madera, piedra y riqueza** |
| Lof | 110 de madera; el segundo 159, el tercero 209 | **150 de madera y 100 de alimento**; el segundo 217 y 145, el tercero 285 y 190 (`costo_sube_pct` 45, igual) |
| IA | levantaba lof como almacenes junto a los recursos lejanos (hasta 3) | levanta **rukas** junto a los recursos lejanos (como los almacenes de los demás) y pone las rukas de población junto al recurso con más gente lejos; los lof siguen con `ia_edificios` (dos más) |

Viaje medio al depósito, mapuches contra Tawantinsuyu, llano, semilla 901 (`tools/viajes.gd`; la cuenta es de casillas, en el tramo de 5 minutos):

| Minuto | Antes (alim/mad/riq) | Después (alim/mad/riq) | Depósitos antes → después |
|---|---|---|---|
| 5 | 2 / 1 / 7 | 1 / 1 / 2 | 2 lof → 1 lof y 4 rukas |
| 10 | 9 / 3 / 1 | 1 / 2 / 1 | 3 lof → 2 lof y 7 rukas |
| 15 | 2 / 3 / 14 | 0 / 1 / 0 | 3 lof → 2 lof y 8 rukas |
| 20 | 2 / 4 / 14 | 1 / 2 / 0 | 3 lof → 2 lof y 11 rukas |

## Paso a paso

1. **Mecánica.** La simulación ya aceptaba `deposito` en cualquier edificio (`Sim._accepts`, `nearest_dropoff`): bastó con darle a la ruka `deposito` en `data/civs/mapuches.json → edificios.casa`. El nombre común de la grilla es «Casa y depósito», y la ayuda dice «Recibe alimento, madera, piedra y riqueza».
2. **IA** (`src/sim/sim_ai.gd`).
   - `_dropsite_for` ya elegía el edificio más barato que recibe (sin almacenes puros, el alternativo hasta `almacen_alternativo_max`): ahora es la ruka (100) y no el lof.
   - Las casas de población no cuentan para el tope `almacen_max` (8): con 8 rukas la IA dejaba de levantar depósitos. Cuentan solo las útiles (`almacen_utiles`).
   - `_try_build("casa")`: si la casa recibe recursos, va junto al recurso con más aldeanos lejos de todo depósito (`_site_far_gatherers`, umbral en `reglas.ia_economia.casa_deposito_lejos` = 2); si no hay, junto al centro como siempre. Para las demás civs no cambia nada.
   - La expansión con lof sigue igual (`ia_edificios`: dos lof más), con el costo nuevo de `build_cost`.
3. **Precios, por medición** (torneo dirigido, `tests/torneo.gd -- --civ=mapuches --seeds=4`, 20 partidas):

| Versión | Ruka | Lof | Mapuches | Contra Palmares |
|---|---|---|---|---|
| Antes (`HEAD`) | 50 m | 110 m | **60 %** (12 de 20) | 3 de 4 |
| v1 | 75 m + 25 a, 22 s | 150 m + 100 a | 55 % (11 de 20) | 0 de 4 |
| v2 | 75 m + 25 a | 125 m + 75 a | 55 % (11 de 20) | 0 de 4 |
| **Final** | **50 m + 50 a**, 22 s | **150 m + 100 a** | **60 %** (12 de 20) | 0 de 4 |

   La economía no explotó: con la ruka como depósito los mapuches quedan donde estaban (55–60 %), así que **no hizo falta tocar la tasa de recolección**. La ruka cobra el depósito en alimento y no en madera: en v1 la madera era el cuello (al minuto 4 la IA tenía 615 de alimento y no levantaba el cuartel). Abaratar el lof (v2) no cambió nada: se quedó en 150 + 100, como pide el autor.
4. **Textos.** Ficha de elección (`seleccion`): un bono nuevo («Ruka: la casa recibe todos los recursos…», con el costo de los datos), descripción, motivo de la dificultad y el primer paso de «cómo jugarla». La descripción del lof y de la ruka. La misión 1 (`mapuches-1`): el objetivo ya no dice «depósitos separados» y los recursos de arranque suben (250/400 → 400/550 de alimento y madera) para que fundar los dos lof siga siendo el primer paso.
5. **Tutorial y Arte de la Guerra:** usan el Tawantinsuyu (`data/campanas/tutorial.json` y `arte_guerra.json → civ`). No cambian.

## Historia

- La ruka era la casa de la familia extensa, y la economía mapuche era de cada familia: no había almacén del lonko ni tributo en especie. Lo que se cosechaba y juntaba quedaba en la ruka (Bengoa, *Historia de los antiguos mapuches del sur*, 2003 [verificar el pasaje]). Por eso la ruka como depósito es más fiel que el lof como depósito: el lof es una comunidad de parentesco en su territorio, no un edificio con granero.
- El lof como «centro chico» que entrena gente y marca tierra sigue la ficha (`investigacion/mapuches.md`, M3) y D-023 (los lof cuentan como centros).

## Torneo del hito (`tests/torneo.gd -- --minutes=30 --seeds=2`, 30 partidas, 4 partes)

| Pueblo | Antes (`proceso/84`) | v1 | Final |
|---|---|---|---|
| Ayutthaya | 40 % | 30 % | 30 % |
| Etiopía | 30 % | 40 % | 30 % |
| Guaraníes | 60 % | 40 % | 60 % |
| Mapuches | 70 % | 60 % | **50 %** |
| Palmares | 50 % | 70 % | **70 %** |
| Tawantinsuyu | 50 % | 60 % | 60 % |
| Por destrucción | 7 de 30 | 9 de 30 | 8 de 30 |

Mapuches bajan de 70 a 50 %: lo que se buscaba (expandirse ya no es tan fácil). **Efecto lateral: Palmares sube a 70 %**, y dos de esas victorias son contra los mapuches.

## Tropiezos

- **El torneo de antes se contaminó.** `Sim.new` vuelve a leer `data/` en cada partida: edité `mapuches.json` con el torneo de antes corriendo y lo tuve que tirar y repetir. Los cambios de código no molestan (el script se compila al arrancar), los de datos sí: no se tocan los datos mientras corre una medición.
- **Mapuches contra Palmares: 0 de 4 (antes 3 de 4).** Diagnóstico (semillas 1155 y 1156): la incursión de honderos de Palmares llega a los 4–6 minutos, mata 8 aldeanos y encierra al resto en el lof, que no tiene ejército al lado; la economía queda parada. Antes, los lof que la IA levantaba como almacenes (a 110 y 159) eran además flechas y guarnición repartidas junto a los recursos. Con las rukas, el único lof temprano es el de la capital. Probé sacar la ubicación lejana de las rukas (`casa_deposito_lejos` = 999) y abaratar el lof (v2): no cambia, así que no es eso. Queda para la próxima etapa de balance: defensa temprana de la IA mapuche contra la incursión (es de la IA, no de los precios).
- `tests/salud_ia.gd`: mapuches OK. Los avisos de los otros pueblos ya estaban (4 en `proceso/84`); el nuevo del Tawantinsuyu («ejército de 9») es la foto del minuto 12 justo después de pelear con un mapuche que ahora tiene 28.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **960404** (igual: la prueba juega con los pueblos por defecto, sin mapuches) ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 14,5 ms de promedio, peor 87 ms (presupuesto 100) ([salida](pruebas/bench.txt)) |
| `tests/civ_smoke.gd` | Los tres cruces juegan; mapuches a la II con 2 lof, 7 rukas, corrales y tropa ([salida](pruebas/civ_smoke.txt)) |
| `tests/campaign_smoke.gd` | Las cuatro misiones mapuches abren y avanzan ([salida](pruebas/campaign_smoke.txt)) |
| `tests/escenarios_caben.gd` | **OK**, 30 misiones sin faltantes ([salida](pruebas/escenarios_caben.txt)) |
| `tests/salud_ia.gd` | Mapuches **OK** (II a las 6:12, viajes 1/2/1/2) ([salida](pruebas/salud_ia.txt)) |
| `tests/movimiento_qol.gd` | **OK** ([salida](pruebas/movimiento_qol.txt)) |
| `tests/seleccion_pueblo.gd` | **OK** ([salida](pruebas/seleccion_pueblo.txt)) |
| Autotest con ventana, `--civ=mapuches --terreno=llano` | **OK**, 237 controles; «en la grilla, casa dice que recibe alimento (común «Casa y depósito»…)» ([salida](pruebas/autotest_mapuches.txt)) |
| Torneo dirigido (antes, v1, v2, final) | [antes](pruebas/torneo_mapuches_antes.txt) · [v1](pruebas/torneo_mapuches_v1.txt) · [v2](pruebas/torneo_mapuches_v2.txt) · [final](pruebas/torneo_mapuches_final.txt) |
| Torneo del hito | [v1](pruebas/torneo_hito_v1.txt) · [final](pruebas/torneo_hito.txt) |
| Viajes | [antes](pruebas/viajes_antes.txt) · [después](pruebas/viajes_despues.txt) |

## Commits

- Proceso 85: mapuches por el camino mongol (la ruka recibe los recursos, el lof más caro), D-036.

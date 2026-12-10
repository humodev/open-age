# 89 · Rendimiento del juego tardío

## Pedido

Del equipo técnico, tras el análisis del FFA de AoE4 (`docs/analisis/aoe4-video-ffa.md`, sección 10, punto 1): la simulación tardía es lo que más frena. En la partida de 8 IA expertas en mapa grande de `proceso/88`, desde el minuto 20 un tick costaba 109–146 ms de mediana (el presupuesto es 100). Medir por sistema, bajar el costo por entidad con resultados idénticos donde se pueda, la otra mitad del hilo (que la simulación se superponga con más del cuadro) y medir antes y después.

**Cambio de alcance del autor, a mitad de camino:** los 400 de población del video salen de un modo de AoE4 que suma tope por rey muerto; **la meta es el tope normal de 200**. Metas: 1 contra 1 y 4 contra 4 fluidos con 200, también el 4 contra 4 en el minuto 40; un FFA de 8 con 200 con **mediana del tick bajo 60 ms y p95 bajo 100**; ×4 que aguante más. Lo hecho para 400 quedó solo como la medida inicial.

## Resumen

| | Antes | Después |
|---|---|---|
| **FFA de 8 con 200, minuto 40** (mediana / p95 del minuto) | 96 / 117 ms | **58 / 79 ms** |
| FFA de 8, el peor minuto (mediana / p95) | 96 / 117 (m40) | **58 / 85** (m35 / m29) |
| FFA de 8, toda la partida (promedio · p95 · peor) | 52,9 · 102,4 · 230 ms | **32,8 · 68,2 · 164 ms** |
| FFA de 8, ×4 alcanza hasta | minuto 12 | **minuto 17** |
| **4 contra 4, minuto 40** (mediana / p95) | 89 / 121 ms | **55 / 85 ms** |
| 4 contra 4, ×4 alcanza hasta | minuto 11 | **minuto 16** |
| 4 contra 4 tardío en pantalla (fps) | PENDIENTE | PENDIENTE |
| `bench` (200 peleando) | 12,6 ms | PENDIENTE |
| Hash de `test_determinism` (1 contra 1) | 960404 | **960404** |

Medido con `tools/perfil_sim.gd --plano` (solo la simulación, sin envoltorios) en la máquina del autor (12 hilos). **Ojo con el ruido:** desde la segunda hora corrían a la par pruebas y torneos de otros agentes (`carga_4v4`, `torneo_estilos`, `economia`, `equipos`); las cifras de «después» se tomaron con la máquina más cargada que las de «antes», así que la mejora real es igual o mayor.

En dos pasos:

1. **Resultados idénticos** (pasos 1 y 2): el mismo hash a los 40 minutos en el FFA de 8 (3556673219) y en `test_determinism` (960404). Minuto 40: mediana **96 → 69 ms**, p95 117 → 96.
2. **La pensada liviana de la IA** (paso 3, `reglas.ia_turnos`): con 6 IA o más, una de cada dos pensadas es completa y la otra solo reparte aldeanos, entrena aldeanos, levanta casas y mira la campana. **Cambia el resultado** de las partidas de 6 o más IA (hash nuevo del FFA de 8: 2847384268; del 4 contra 4: 2473846138); en 1 contra 1 y hasta 5 IA no cambia nada (960404). Minuto 40: **69 → 58 ms**.

## 1. Medida inicial

Herramienta: `tools/perfil_sim.gd -- --partida=ffa8` (nueva): la partida de `proceso/88` sin ventana: `--civs=tawantinsuyu,mapuches,guaranies,etiopia,palmares,ayutthaya,azar,azar` (los azar salen ayutthaya y guaraníes con la semilla 11, como en `main.gd`), mapa grande (296 casillas), 8 IA expertas, estilo normal, todos contra todos. `--pob=400` repite la de 400. La herramienta suma ahora la mediana, el p95 y el peor tick de cada minuto, las entidades cada 5 minutos y el costo de cada sistema en los minutos 10, 20, 30 y 40.

**Con 400** ([datos](datos/antes_perfil_pob400.txt), con envoltorios de detalle, que inflan): mediana del minuto 40 112 ms, p95 134; 1310 unidades, 970 edificios. Coincide con lo que midió `proceso/88` dentro del juego (109–146).

**Con 200** ([perfil](datos/antes_ffa8_perfil.txt), [sin envoltorios](datos/antes_ffa8_plano.txt)), ms por tick de cada sistema (el perfil suma ~10 % por los envoltorios):

| Sistema | min 10 | min 20 | min 30 | min 40 |
|---|---|---|---|---|
| IA (`think` de las 8) | 7,6 | 19,5 | 26,7 | **32,1** |
| Recolección (juntar, entregar, construir) | 4,0 | 9,1 | 13,1 | **13,8** |
| Resto (el paso: recorrer, limpiar muertos) | 1,8 | 5,1 | 6,8 | 7,5 |
| Separación | 2,1 | 5,1 | 6,7 | 7,4 |
| Movimiento | 1,8 | 4,3 | 6,0 | 6,3 |
| Combate | 0,4 | 3,0 | 2,0 | 6,0 |
| Tablas (búsqueda de vecinos) | 1,4 | 3,6 | 4,9 | 5,9 |
| Buscar recurso | 0,5 | 1,6 | 3,3 | 4,6 |
| Jugadores (población, auras) | 0,8 | 2,5 | 3,5 | 4,3 |
| Niebla | 0,8 | 2,2 | 2,7 | 3,6 |
| Edificios | 0,8 | 2,4 | 2,8 | 3,3 |
| Blancos (`find_enemy`) | 0,5 | 1,2 | 2,1 | 2,5 |
| Cada segundo (módulos, sitios, auras) | 0,8 | 1,5 | 2,0 | 2,4 |
| Caminos (A*) | 0,1 | 0,5 | 0,8 | 0,9 |
| **Mediana del tick** | 23 | 62 | 83 | **102** |
| Unidades · edificios · recursos | 358 · 209 · 5406 | 859 · 623 · 4951 | 1161 · 907 · 4396 | 1388 · 1012 · 3807 |

Los proyectiles (`shells`) no aparecen: el asedio de área es raro y cuesta nada. Los sitios sagrados y las auras van dentro de «cada segundo» y «jugadores»; los efectos nuevos de los hitos (`proceso/87`) no pesan solos.

Dentro de la IA (promedio de la partida, ms por tick): campana 3,6 · militar 3,1 (picos de 39) · recolectores lejos 1,6 · producción 1,5 · amenaza 1,2 · investigaciones 1,0 · ejército rival 0,7 · edificios 0,6 · herrería 0,6 · niveles 0,5.

## 2. Qué cambió

### Paso 1 y 2: mismos resultados

| # | Cambio | Dónde |
|---|---|---|
| 1 | **Campana:** juntaba a todos los militares del mapa por cada edificio que mira (centros, vigías); ahora la lista de enemigos una vez y se descarta por la caja antes de medir | `SimAI._alarm` |
| 2 | **Lista de militares enemigos del tick** (`_enemy_military`): la usan la campana, la herrería, el orden contra el rival, el asedio de área, la vida enemiga junto a los sitios y la ayuda al aliado; antes cada una recorría los ~400 militares de los 8 | `SimAI` |
| 3 | **Amenaza:** las celdas cerca de los edificios propios (~10.000 escrituras por pensada con 120 edificios) se guardan mientras no cambien los edificios del jugador (`Sim.bver_of`) | `SimAI._threat_calc` |
| 4 | **Recolectores lejos:** «lejos» es «el depósito más cercano a más de `almacen_lejos`», y esa distancia es la misma con la que se eligió: alcanza con saber si alguno está cerca (descarte por caja, una vez por fuente y por pensada) | `SimAI._far_gatherers` |
| 5 | **Investigaciones:** `Sim.can_research` en lugar de armar el texto del motivo de `research_block` por cada tecnología y pensada; el camino de la escuela solo si la tecnología lo pide; el orden de las tecnologías una vez | `Sim`, `SimAI._research` |
| 6 | **Maravillas** en su lista (antes, los ~1000 edificios por pensada, dos veces); ejército rival a la vista por dueño enemigo; sin aliados no se busca a quién ayudar; cuentas por tipo en la producción | `Sim`, `SimAI` |
| 7 | **Limpieza de muertos:** con 48 muertes o menos en el tick se sacan de cada lista con `erase` (nativo, mantiene el orden); antes se rearmaban las ~7000 entidades por tick | `Sim._cleanup`, `_died` |
| 8 | **Tablas de vecinos:** los edificios no se mueven; su tabla se rehace solo cuando aparece o muere uno. `_ehash` queda con las unidades (en el mismo orden entre ellas) y `find_enemy` mira las dos | `Sim._rebuild_hashes` |
| 9 | **Población y auras** por las listas de cada dueño en lugar de dos vueltas por `actives` | `Sim._update_players` |
| 10 | **Recolección:** los modificadores del dueño se leen una vez y el «ya está al alcance» va en línea; sin arreglos vacíos nuevos por consulta de depósito | `Sim._do_gather`, `_accepts`, `nearest_dropoff` |
| 11 | **Cura de los hitos:** por los dueños que no son enemigos, con descarte por caja | `Sim._aura_heal` |

Resultado: mismo hash ([paso 1](datos/paso1_ffa8_plano.txt), [paso 2](datos/paso2_ffa8_plano.txt)). Minuto 40: 96 → 73 → **69 ms**; p95 117 → 96.

### Paso 3: la pensada liviana

Con eso la IA seguía siendo un cuarto del tick ([perfil del paso 1](datos/paso1_ffa8_perfil.txt)). Ya estaba repartida entre ticks (`Sim._spread_ai`, `proceso/32`): 8 IA que piensan cada 5 ticks son 1,6 pensadas por tick. Lo que queda es pensar menos. Dos pruebas:

| Variante | Mediana / p95 min 40 | Población al minuto 20 (los 8) |
|---|---|---|
| Igual que antes | 69 / 96 | 891 |
| Todo cada 10 ticks en lugar de 5 ([datos](datos/probado_ia_cada10_ffa8_plano.txt)) | 52 / 86 | 729 (−18 %) |
| Liviana sin casas ([datos](datos/probado_liviana_sin_casas_ffa8_plano.txt)) | 59 / 76 (m37: 63) | 788 |
| **Liviana con casas** (la elegida, [datos](datos/paso3_ffa8_plano.txt)) | **58 / 79** (ningún minuto sobre 58) | 755 |

La liviana (`SimAI._think_light`) hace lo que no puede esperar medio segundo más: reparte los aldeanos ociosos, entrena aldeanos en los centros (con lo apartado en la última completa fuera del presupuesto), levanta casas y mira la campana. Edificios, tropa, investigaciones, mercado, comercio, sitios y el resto van en la completa, una de cada dos (`reglas.ia_turnos.completa_cada`). Solo desde 6 IA (`desde_ias`): el 1 contra 1, el 2 contra 2 y el 1 contra 4 no cambian.

La población del minuto 20 es más baja en las dos partidas «después», pero es otra partida (otro hash): en el minuto 40 los ocho llegan a 1372 de población contra 1459. PENDIENTE salud y civ_smoke.

## 3. La otra mitad del hilo

`proceso/79` dejó la simulación en un hilo que corre mientras la vista se mueve con la foto (`dibujar`, ~8 ms) y se espera dentro del cuadro, porque la interfaz lee la simulación viva desde unos treinta lugares (y en realidad son más: `main.gd` la nombra 364 veces, `controller.gd` 190, `hud.gd` 98).

PENDIENTE

## 4. Pruebas

PENDIENTE

## Tropiezos

- `tools/perfil_sim.gd` no cargaba: `_hit` había sumado un parámetro (`alojada`, `proceso/86`) y el envoltorio de `--detalle` tenía la firma vieja.
- Las medidas «antes» se tomaron con la simulación de `main` puesta a mano en el árbol de trabajo mientras corrían (Godot carga los guiones al empezar); entre una corrida y otra no se tocó `src/sim/`.
- Los envoltorios del perfil cuestan: con `--detalle` (unos 2,5 µs por llamada envuelta, cinco por aldeano) la recolección parecía el doble. Las comparaciones de tiempo van sin envoltorios (`--plano`).
- El cambio de alcance (200 en lugar de 400) llegó con la primera medida de 400 hecha: se rehízo todo con 200.
- Otros agentes corrían pruebas pesadas a la par desde la segunda hora (ver Resumen).
- Pensar todo cada 10 ticks bajaba el tick a 52 ms pero dejaba a las IA con 18 % menos población al minuto 20 (entrenaban aldeanos y casas cada un segundo): se descartó por la liviana.

## Cómo repetirlo

```sh
godot --headless --path . -s tools/perfil_sim.gd -- --partida=ffa8 --minutos=40 --plano     # FFA de 8, 200
godot --headless --path . -s tools/perfil_sim.gd -- --partida=ffa8 --minutos=40 --ia-detalle  # por sistema
godot --headless --path . -s tools/perfil_sim.gd -- --partida=ffa8 --pob=400 --minutos=40      # la de proceso/88
godot --headless --path . -s tools/perfil_sim.gd -- --partida=4v4 --minutos=40 --plano
```

## Commits

- `Proceso 89: rendimiento del juego tardío (mismos resultados, pensada liviana de la IA, simulación mientras el motor dibuja)`

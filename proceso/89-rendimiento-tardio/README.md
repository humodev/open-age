# 89 · Rendimiento del juego tardío

## Pedido

Del equipo técnico, tras el análisis del FFA de AoE4 (`docs/analisis/aoe4-video-ffa.md`, sección 10, punto 1): la simulación tardía es lo que más frena. En la partida de 8 IA expertas en mapa grande de `proceso/88`, desde el minuto 20 un tick costaba 109–146 ms de mediana (el presupuesto es 100). Medir por sistema, bajar el costo por entidad con resultados idénticos donde se pueda, la otra mitad del hilo (que la simulación se superponga con más del cuadro) y medir antes y después.

**Cambio de alcance del autor, a mitad de camino:** los 400 de población del video salen de un modo de AoE4 que suma tope por rey muerto; **la meta es el tope normal de 200**. Metas: 1 contra 1 y 4 contra 4 fluidos con 200, también el 4 contra 4 en el minuto 40; un FFA de 8 con 200 con **mediana del tick bajo 60 ms y p95 bajo 100**; ×4 que aguante más. Lo hecho para 400 quedó solo como la medida inicial.

## Resumen

Medido sobre `main` después de mezclarlo (mapas de `proceso/92`, observador): «antes» es la simulación de `main`, «después» la de esta rama, las dos con `tools/perfil_sim.gd --plano` (solo la simulación) en la misma tanda, con la máquina más tranquila (carga 4: un torneo de otro agente y el menú del autor).

| | Antes (`main`) | Después |
|---|---|---|
| **FFA de 8 con 200, minuto 40** (mediana / p95 del minuto) | 94 / 117 ms | **59 / 76 ms** |
| FFA de 8, minutos 10 · 20 · 30 (mediana / p95) | 19/26 · 51/65 · 74/95 | **12/17 · 30/39 · 52/70** |
| FFA de 8, el peor minuto (mediana / p95) | 94 / 117 (m40) | **62 / 85** (m34) |
| FFA de 8, toda la partida (promedio · p95 · peor tick) | 51,9 · 101,0 · 216 ms | **33,0 · 69,1 · 231 ms** |
| FFA de 8, ×4 alcanza hasta | minuto 12 | **minuto 16** |
| **4 contra 4, minuto 40** (mediana / p95) | 83 / 110 ms | **49 / 74 ms** |
| 4 contra 4, el peor minuto (mediana / p95) | 83 / 110 (m40) | **57 / 86** (m35) |
| 4 contra 4, ×4 alcanza hasta | minuto 11 | **minuto 17** |
| 4 contra 4 tardío en pantalla, ×1 (`tools/fps_partida.gd`, antes de mezclar) | 5,9 fps · simulación 105 ms por cuadro | **8,0 fps** · 61 ms |
| `bench` (200 peleando) | 5,10 ms | **4,11 ms** |
| Hash de `test_determinism` | 599034214 | **599034214** |

**La meta del FFA** (mediana bajo 60, p95 bajo 100): el p95 queda bajo 100 en toda la partida (el peor minuto, 85); la mediana, bajo 60 en el minuto 40 y en todo lo anterior al 32, y en **60–62 entre el 32 y el 35** (la partida tiene ahí ~1300 unidades y ~1000 edificios). El 4 contra 4 queda bajo 60 de mediana en toda la partida.

Dos pasos:

1. **Resultados idénticos** (cambios 1 a 11 de la sección 2): el mismo hash que `main` en el FFA de 8 a 15 minutos (4138529596) y, antes de mezclar, a 40 (3556673219), y 599034214 en `test_determinism`. Solo eso: FFA minuto 40 de 96 a 69 ms, el promedio de 15 minutos de 16,6 a 12,8.
2. **Lo que cambia resultados:**
   - **la pensada liviana de la IA** (`reglas.ia_turnos`, solo con 6 IA o más): una de cada dos pensadas es completa;
   - **la caché de caminos guarda una copia** (arregla una diferencia entre la partida continua y la cargada de una foto, sección 4).

   Hash nuevo del FFA de 8: 2696431502; del 4 contra 4: 2130169221. El 1 contra 1 no cambia: 599034214.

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

La población del minuto 20 es más baja en las partidas «después», pero es otra partida (otro hash); en el minuto 40 los ocho suman 1372 de población contra 1459. Las IA siguen sanas: `civ_smoke`, `hitos_unicos` y `salud_ia` dan lo mismo que en `main` (`salud_ia` marca los mismos 4 avisos que en `main`, que ya estaban). Esas pruebas tienen menos de 6 IA, así que no pasan por la liviana. En partidas de 6 o más IA, la medida está en la tabla de arriba.

## 3. La otra mitad del hilo

`proceso/79` dejó la simulación en un hilo que corre mientras la vista se mueve con la foto (`dibujar`, ~11 ms) y se espera dentro del cuadro, porque la interfaz lee la simulación viva. Contado ahora: **1625 lecturas de `sim.` en 54 archivos** de `src/game` (`main` 381, `controller` 191, `world_view` 124, `hud` 100, `panel_fin` 59, `consejos` 58, las capas del mundo, la ficha, los paneles y el observador nuevo). Pasar todo eso a una foto no entra en esta etapa.

Lo que se probó, en `main.gd` y `SimHilo` (`--sim-solapa=dibujo|vista`, `data/rendimiento.json → simulacion_mientras_dibuja`):

- **Lanzar los ticks en `RenderingServer.frame_pre_draw` y esperarlos en `frame_post_draw`.** Para entonces ya corrieron los procesos, las llamadas diferidas, los `_draw` y los temporizadores, y hasta el cuadro siguiente nada de la interfaz lee `sim`. Así la simulación corre mientras el motor dibuja. Se publica al terminar el dibujo, antes de la entrada del cuadro siguiente.
- **Si el motor no dibuja** (ventana minimizada o sin ventana), el lote corre al cuadro siguiente como antes.

Medido en el 4 contra 4 tardío ([con dibujo](pruebas/fps_despues_dibujo.txt), [con vista](pruebas/fps_despues_vista.txt)): **8,0 contra 7,9 fps**. En el hilo principal el dibujo del motor cuesta ~5 ms (la GPU va aparte) y mover la vista ~11, así que no se gana nada. Queda apagado por defecto y como opción.

Lo que sí subió los cuadros fue la simulación: [antes](pruebas/fps_antes.txt) 5,9 fps con 105 ms de simulación por cuadro, [después](pruebas/fps_despues_vista.txt) 8,0 con 61 ms. La espera al hilo bajó de 95 a 54 ms por cuadro. El cuadro sigue esperando a la simulación, y para pasar de ahí hace falta que la interfaz lea una foto.

**Paso siguiente** (una etapa propia): una foto por sistema de la interfaz, armada al publicar el tick. El hud necesita recursos, población, edad, colas y avisos. El control, lo elegido y lo que está bajo el mouse (ya usa las sombras de la vista). Los paneles y el observador, las cuentas por jugador. El minimapa ya lee la vista. Las órdenes ya van por el buzón. Con eso el hilo puede seguir de un cuadro al otro.

## 4. Pruebas

Todas sobre la rama mezclada con `main` ([salidas](pruebas/)):

| Prueba | Resultado |
|---|---|
| `test_determinism` | OK, hash **599034214** (igual que `main`) |
| `bench` | 4,11 ms por tick (`main`: 5,10) |
| `civ_smoke`, `campaign_smoke`, `arte_guerra`, `hitos_unicos` (0 fallas) | OK |
| `tutorial_letra` (letra e indefenso), `movimiento_qol --estricto` | OK |
| `red`, `red_relevo`, `red_condiciones` | OK, sin desincronizaciones |
| `guardado` | **OK, todas**: también «foto campaña etiopía 1», que fallaba desde `proceso/79` (la caché de caminos, ver Tropiezos) |
| `salud_ia` | Los mismos 4 avisos que en `main` (ejército chico o sin mercado al minuto 15) |
| Autotest con ventana, `--civ=tawantinsuyu --terreno=llano` | **AUTOTEST: OK** |

Captura de una partida normal (tawantinsuyu, llano):

![Captura](img/captura.jpg)

## Tropiezos

- `tools/perfil_sim.gd` no cargaba: `_hit` había sumado un parámetro (`alojada`, `proceso/86`) y el envoltorio de `--detalle` tenía la firma vieja.
- Las medidas «antes» se tomaron con la simulación de `main` puesta a mano en el árbol de trabajo mientras corrían (Godot carga los guiones al empezar); entre una corrida y otra no se tocó `src/sim/`.
- Los envoltorios del perfil cuestan: con `--detalle` (unos 2,5 µs por llamada envuelta, cinco por aldeano) la recolección parecía el doble. Las comparaciones de tiempo van sin envoltorios (`--plano`).
- El cambio de alcance (200 en lugar de 400) llegó con la primera medida de 400 hecha: se rehízo todo con 200.
- Otros agentes corrían pruebas pesadas a la par desde la segunda hora (ver Resumen).
- Pensar todo cada 10 ticks bajaba el tick a 52 ms, pero dejaba a las IA con 18 % menos población al minuto 20 (entrenaban aldeanos y casas cada un segundo). Se descartó por la liviana. La primera liviana no levantaba casas, y las IA quedaban topadas.
- **`tests/guardado.gd` falló en «foto 4v4»** (la foto de la partida continua y la de la cargada no daban los mismos bytes, aunque sí el mismo hash). `tools/foto_diff.gd` (nueva) compara las dos fotos variable por variable y encontró la caché de caminos de `SimMap`. El camino que se guarda es el mismo arreglo que pasa a ser `e.path` de quien lo pidió, y `e.path.clear()` vaciaba el guardado. En la partida cargada de una foto son dos arreglos distintos, así que siguen distinto. El error venía de antes: es el mismo de «foto campaña etiopía 1», que fallaba en `main` desde `proceso/79`. Con una copia en la caché, las dos dan OK. Es un riesgo real de desincronización al reconectar en red.
- Un corte por límite de uso detuvo la última tanda de medidas. Mientras tanto, `main` sumó los mapas de `proceso/92`, el observador, los materiales y los paneles: se mezcló y se volvió a medir todo sobre `main`. El FFA de 8 y el 4 contra 4 de `perfil_sim` dan en `main` el mismo hash que antes (los mapas nuevos no tocan el llano grande).
- `perfil_sim` envolvía `_enemy_military`, que `main` no tiene, y no cargaba con la simulación de `main`: se sacó ese envoltorio.

## Cómo repetirlo

```sh
godot --headless --path . -s tools/perfil_sim.gd -- --partida=ffa8 --minutos=40 --plano     # FFA de 8, 200
godot --headless --path . -s tools/perfil_sim.gd -- --partida=ffa8 --minutos=40 --ia-detalle  # por sistema
godot --headless --path . -s tools/perfil_sim.gd -- --partida=ffa8 --pob=400 --minutos=40      # la de proceso/88
godot --headless --path . -s tools/perfil_sim.gd -- --partida=4v4 --minutos=40 --plano
godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/p89_tardia_4v4.json --mute --rondas=4 [--sim-solapa=dibujo]
godot --headless --path . -s tools/foto_diff.gd     # qué variable hace distintas dos fotos del mismo estado
```

## Commits

- `Proceso 89: rendimiento del juego tardío (mismos resultados, pensada liviana de la IA, simulación mientras el motor dibuja)`

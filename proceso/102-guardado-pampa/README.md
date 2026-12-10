# 102 · Guardar y cargar en pampa (2026-12-10)

## Pedido

Del equipo técnico. El autotest con ventana `--autotest --civ=guaranies --terreno=pampa` fallaba en un solo control, «guardar y cargar llega al mismo hash», sobre `main` sin cambios ([salida de `proceso/101`](../101-indicadores-sutiles/pruebas/autotest_pampa_sin_cambios.txt)); con `--civ=etiopia --terreno=llano` pasaba, y `tests/guardado.gd` sin ventana también. Encontrar el estado que no se guarda o no vuelve, arreglarlo y ampliar `tests/guardado.gd` a varios pueblos y mapas y a guardados en medio de murallas, carga y asedio. El hash de determinismo no tenía que cambiar salvo que el error fuera de la simulación.

## Paso a paso

1. **Sospechosos.** El estado nuevo de `proceso/97` (gente en el adarve, obras de asedio de campo, carga, aceleración, antorcha), el mapa de `proceso/92`, la instantánea y la simulación entre cuadros de `proceso/98`, y lo propio de los guaraníes. El control del autotest no usa fotos: arma la partida en el tick 0 desde el `.json`, re-simula los comandos grabados hasta el tick del guardado (18) y compara con el hash escrito. Con un comando y 18 ticks, lo más probable era que la partida armada **ya naciera distinta**.
2. **Reproducción sin ventana** ([salida](pruebas/reproduccion.txt)). Un guion temporal arma la partida como `main.gd` (`Sim.new` con lo pedido, la IA, la meta) y la carga como `Guardado.armar`. En pampa falla ya en el tick 18; en llano, no; sin terreno pedido, también falla. No hace falta ningún pueblo en especial: cualquiera en un mapa con forma.
3. **Causa.** `Sim.new` sortea con su `rng` lo que no se pide: el terreno (si no se pide, `reglas.mapas_azar`) y, en los mapas con forma de `proceso/92` (pampa, cerro, vados, monte, riqueza), el **bioma** (`Sim._pick_biome`, entre los de los pueblos de la partida). `main.gd → _new_game` escribía después en las opciones de la meta lo **sorteado** (`opts["terreno"] = sim.terrain`, `opts["bioma"] = sim.biome`, «la repetición rearma el mismo bioma»). Al cargar, `Guardado.armar` llamaba a `Sim.new` con el bioma ya pedido: no se sorteaba, el `rng` quedaba **un número atrás** y el mapa y todo lo demás salían distintos desde el tick 0 (mismo bioma, otra pampa). En llano no hay forma ni bioma, por eso etiopía en llano pasaba; `tests/guardado.gd` armaba siempre llano y con la meta escrita a mano, por eso no lo veía. El terreno al azar tenía el mismo error desde las primeras repeticiones (`6aa61b1`), sin prueba que lo mirara. No era estado de `proceso/97` ni de `98`: la simulación es correcta y el hash no cambia.
4. **Arreglo** (`src/game/guardado.gd`, `src/game/main.gd`):
   - `Guardado.meta_escaramuza(semilla, opts, ias, ia_cfg)`: la meta de una escaramuza lleva las opciones **como se pidieron**. Con la misma semilla y lo mismo pedido, `Sim.new` vuelve a sortear igual. Lo sorteado sigue en el guardado aparte (`datos()`: `terreno` y `bioma`), para la lista de partidas. `main.gd` la usa y ya no pisa `opts` con lo sorteado.
   - `args_revancha` («Jugar contra Normal») tenía el mismo error: pedía el terreno y el bioma sorteados, así que la revancha «de la misma partida» salía en otro mapa. Ahora deja lo pedido (con la misma semilla se sortea igual); el control del autotest compara contra lo pedido.
   - `Guardado.VERSION` 2 → 3, para distinguir los guardados nuevos. Los viejos de un mapa con forma y bioma sorteado cargan bien desde su `.foto` (no re-simulan); lo que re-simula desde el tick 0 (un guardado viejo sin `.foto`, o el salto en una repetición vieja a antes de la primera foto) sigue dando otra partida.
5. **Prueba ampliada** (`tests/guardado.gd`, [salida](pruebas/guardado.txt)):
   - **6 · armada como `main.gd`** con `meta_escaramuza`, seis casos: guaraníes en pampa, etiopía en llano, Tawantinsuyu sin terreno pedido (sale vados), Adal en cerro, Palmares en pampa con el bioma pedido (mapuche) y mapuches en vados. Guardar en el tick 600, cargar por JSON, mismo hash, y las dos siguen iguales hasta el 1200.
   - **7 · fotos en medio de `proceso/97`**, con las escenas de `tools/murallas_asedio.gd` (sin bases, medio despejado): 6 lanceros etíopes **en el adarve** con un ariete de campo yendo a la puerta; un **ariete y un mantelete en obra** (etíopes y guaraníes con Ingeniería de asedio); 8 jinetes mapuches **en carrera de carga**; 6 jinetes con la **antorcha** contra una casa. La foto se vuelca en la partida armada en el tick 0 y las dos siguen 300 ticks: mismo hash y la misma foto byte a byte. Las cuatro dan OK: ese estado ya entraba en la foto (que recorre las variables por reflexión).
   - El guardado a mitad de lote de `proceso/98` no hizo falta tocarlo: `guardar_partida` espera al hilo (`SimHilo.quieta`) antes de escribir.

## Resultados

| Prueba | Resultado |
|---|---|
| `tests/guardado.gd` | **OK** (18 casos; los 10 nuevos) · [salida](pruebas/guardado.txt) |
| `tests/test_determinism.gd` | **OK, hash 827098674** (igual) · [salida](pruebas/test_determinism.txt) |
| `tests/test_replay.gd` | OK · [salida](pruebas/test_replay.txt) |
| `tests/red.gd` | OK · [salida](pruebas/red.txt) |
| `tests/civ_smoke.gd` | OK · [salida](pruebas/civ_smoke.txt) |
| `--autotest --civ=guaranies --terreno=pampa` (con ventana) | **AUTOTEST: OK**, 263 de 263 (antes, 1 fallo) · [salida](pruebas/autotest_pampa.txt) |
| `--autotest --civ=etiopia --terreno=llano` (con ventana) | AUTOTEST: OK, 272 de 272 · [salida](pruebas/autotest_etiopia_llano.txt) |

Sin capturas: no cambia nada de lo que se ve.

## Tropiezos

- La sospecha natural era el estado nuevo de `proceso/97` o la simulación entre cuadros de `proceso/98`; la reproducción mostró que la partida cargada era otra **desde el tick 0**, antes de que existiera ese estado. Las pruebas de fotos de la sección 7 lo confirman: todo eso se guarda y vuelve.
- Los guardados viejos no tienen cómo saber si el bioma de la meta fue pedido o sorteado; por eso no se intentó un arreglo para ellos (la `.foto` los cubre en la carga normal).

## Commits

- Proceso 102: guardar y cargar en pampa (la meta con lo pedido, no lo sorteado) y `guardado` con mapas, pueblos y fotos de murallas, asedio, carga y antorcha.

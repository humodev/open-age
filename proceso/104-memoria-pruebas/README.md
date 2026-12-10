# 104 · Memoria de las pruebas (2026-12-10)

## Pedido

Del equipo técnico (tester). En `proceso/99`, `tests/equidad.gd`, `tests/sitios.gd` y `tests/mapas_validos.gd` pasaban de 8 GB y el núcleo los mataba. Medir la memoria de cada una en el tiempo (con tope de 4 GB y 1 GB de intercambio), encontrar la causa, arreglarla para que cada prueba quede bajo 2 GB —mejor si es una fuga real del juego— y correr toda la batería sin ventana (menos `galeria_grilla.gd` y `mundo_capturas.gd`) de a una prueba.

**Hash de determinismo igual: 827098674.** El arreglo no toca el estado de la partida, solo lo que pasa cuando se la suelta.

## Cómo se midió

Cada prueba corre sola con `systemd-run --user --scope -p MemoryMax=4G -p MemorySwapMax=1G` y un lanzador privado del worktree que mira la memoria anónima del grupo (`memory.stat → anon`) cada 2 s; antes de cada corrida, `free -g` (≥ 6 GB disponibles) y `pgrep -c godot`. Las curvas están en `pruebas/*.rss` (segundos, MB anónimos, MB de intercambio).

## Antes y después

| Prueba | Antes | Después |
|---|---|---|
| `sitios` | sube ~50 MB/s: 592 MB a los 16 s, 3,1 GB a los 48 s; **muerta a los 75 s** (4 GB + 907 MB de intercambio) | **OK** en 102 s, techo de **395 MB** |
| `equidad` | 3,5 GB a los 18 s; **muerta a los 34 s** (4 GB + 972 MB) | **OK** en 74 s, techo de **372 MB** |
| `mapas_validos` | sube ~13 MB/s: 1 GB a los 34 s, 3,7 GB a los 211 s; **muerta a los 251 s** con 5 de 15 filas | **OK** en 920 s (150 mapas), plana en **380–443 MB** |
| `soltar_partida` (nueva) | **16 de 16 partidas quedan vivas**; 41 030 objetos colgados al salir | 16 de 16 se liberan, sin objetos colgados |

## La causa: una fuga del juego, no de la prueba

`proceso/95` ya había hecho que estas pruebas llamaran a `Sim.soltar()` después de cada mapa, y con eso pasaban (66 y 99 s). Volvieron a pasar los 8 GB porque **`proceso/97` sumó tres objetos que guardan la partida y `soltar()` no los soltaba**:

- `Sim.muros` (`SimMuro`, adarve, asedio de campo, mantelete, antorcha) guarda `sim`;
- `Sim.carga` (`SimCarga`, carga y aceleración) guarda `sim`;
- cada IA tiene una `muro_ia` (`SimAIMuro`) que guarda **la IA y la partida**: un ciclo IA ↔ `muro_ia` que además retenía la `Sim`.

Con cualquiera de esos tres, la `Sim` nunca llega a cero referencias: su mapa, su niebla, sus entidades y sus cachés (incluidos los de `proceso/89`) quedan enteros en memoria. Cada mapa de 8 jugadores pesa decenas de MB, y estas pruebas arman 144 (`sitios`), ~150 (`equidad`) y 150 (`mapas_validos`).

No era el generador de `proceso/92` ni las cachés de `proceso/89` (no hay variables estáticas que crezcan: la única es `Sim._vivas`, de referencias débiles), ni los modelos de `proceso/100` (las tres pruebas no arman vista).

**Afecta al juego:** `main.gd` llama a `soltar()` en cada **reinicio o revancha** (`restart`) y al **salir al menú** (`_exit_tree`), y `SesionRed` al reconectar. Desde `proceso/97`, cada una de esas veces la partida anterior quedaba entera en memoria: en una sesión larga con varias revanchas, una partida tardía colgada por cada una (las de 8 jugadores, cientos de MB). En una partida sola no cambia nada: la fuga es al soltarla.

## El arreglo

- **`Sim.soltar()`** (`src/sim/sim.gd`) corta también `muros.sim`, `carga.sim`, el `muro_ia` de cada IA (su `sim` y su `ai`) y `_formas` por si quedó a medio armar. Hash igual.
- **Prueba nueva `tests/soltar_partida.gd`:** arma una partida por terreno (llano, islas, fortines y los cinco mapas con forma), con y sin IA, la hace andar 60 ticks, la suelta y mira que la referencia débil quede vacía. Antes del arreglo, **16 de 16 quedaban vivas**; ahora, ninguna. Si otra etapa suma un objeto con `sim` y no lo suelta, esta prueba lo dice en 10 s.
- **Pruebas que no soltaban** (se encontraron al medir toda la batería; no son fugas del juego, solo partidas que la prueba ya no usa y deja vivas hasta el final): `campaign_smoke` y `escenarios_caben` (una por misión), `mapas_smoke` (una por terreno), `guardado` (las de cada caso), `opciones_partida` (entre partes) y `materiales_utileria` (una por pueblo) llaman a `soltar()` al terminar con cada partida.

## La batería entera

Sin ventana, de a una prueba, con tope de 4 GB. «Techo» es la memoria anónima máxima; con flecha, antes y después de soltar en la prueba. `torneo` corrió corto (`--minutes=3 --seeds=1 --civ=guaranies`), como humo: los torneos de balance los corre otro agente. Ninguna prueba con `SCRIPT ERROR`. Todas bajo 2 GB ([resumen](pruebas/suite_resumen.txt), [repetidas](pruebas/suite_repetidas.txt)).

| Prueba | Resultado | Tiempo | Techo (MB) |
|---|---|---|---|
| `ai_match` | OK | 72 s | 157 |
| `arte_guerra` | OK | 22 s | 294 |
| `asedio` | OK | 14 s | 618 |
| `bench` | OK (5,07 ms de media, peor 57,5) | 6 s | 165 |
| `campaign_smoke` | OK | 101 s | 1528 → **257** |
| `carga_4v4` | OK | 860 s | 766 |
| `casillas` | OK | 14 s | 570 |
| `cierre` | OK | 20 s | 658 |
| `civ_smoke` | OK | 52 s | 249 |
| `combate_vista` | OK | 14 s | 605 |
| `comercio` | OK | 8 s | 602 |
| `control_cruza` | Sin argumentos, FALLA (todo «no se sabe»); **con los de su encabezado** (`--civ=guaranies --terreno=llano --nofog --mute`), **OK**: 1170 iguales, 165 no se sabe, 0 distintos ([sin](pruebas/control_cruza_sin_args.txt), [con](pruebas/control_cruza_args.txt)) | 18 s | 630 |
| `depositos_lejos` | OK | 16 s | 398 |
| `economia` | OK | 921 s | 725 |
| `equidad` | OK | 62 s | 377 |
| `equipos` | OK | 1570 s | 971 |
| `escenarios_caben` | OK | 8 s | 1443 → **256** |
| `estilos_ia` | OK | 361 s | 515 |
| `facil_sitios` | OK | 38 s | 240 |
| `grilla` | OK | 8 s | 307 |
| `grupos` | OK | 4 s | 196 |
| `guardado` | OK | 146 s | 1940 → **688** |
| `hitos_unicos` | OK | 18 s | 195 |
| `iconos` | OK | 16 s | 779 |
| `juego_tardio` | OK | 2 s | — |
| `jugabilidad` | OK | 11 s | 758 |
| `lecciones` | OK | 8 s | 309 |
| `mapas_smoke` | OK | 750 s | 1013 → **239** |
| `mapas_validos` | OK | 940 s | 444 |
| `maravilla` | OK | 6 s | 393 |
| `materiales_utileria` | OK | 32 s | 1680 → **1134** (el resto son modelos y materiales de la vista) |
| `micro` | OK | 6 s | 460 |
| `movimiento_qol` | OK | 10 s | 466 |
| `opciones_partida` | OK | 60 s | 1920 → **1432** |
| `ordenes` | OK | 14 s | 676 |
| `red_condiciones` | OK | 111 s | 616 |
| `red` | OK | 168 s | 624 |
| `red_relevo` | OK | 28 s | 632 |
| `respuestas_mecanicas` | OK | 4 s | 268 |
| `saberes` | OK | 8 s | 295 |
| `salud_ia` | OK | 78 s | 248 |
| `seleccion_pueblo` | OK | 8 s | 308 |
| `sitios` | OK | 109 s | 396 |
| `soltar_partida` (nueva) | OK | 10 s | 213 |
| `sonido_civ` | OK | 66 s | 578 |
| `test_determinism` | **OK, hash 827098674** | 70 s | 227 |
| `test_opciones` | OK | 8 s | 298 |
| `test_paleta` | OK | 10 s | 321 |
| `test_replay` | OK | 6 s | 195 |
| `torneo` (corto) | OK | 14 s | 392 |
| `tutorial_letra` | OK | 10 s | 153 |
| `verificar` | OK | 18 s | 799 |

## Tropiezos

- `/usr/bin/time` no está instalado y `pgrep` no encontraba el proceso dentro del scope: se midió la memoria anónima del grupo de systemd, que además es lo que cuenta el tope.
- `control_cruza` falla si se corre sin argumentos (el terreno y la niebla de fábrica dejan todo «no se sabe»); con los de su encabezado pasa. No es de esta etapa; queda anotado para quien arme la batería.
- Las pruebas que arman cientos de partidas dependen de que `soltar()` corte **todo** lo que guarda la partida. La regla nueva: un objeto con `var sim: Sim` se agrega también a `Sim.soltar()`, y `tests/soltar_partida.gd` lo controla.

## Archivos

- `src/sim/sim.gd` (`soltar()`), `tests/soltar_partida.gd` (nueva).
- `tests/campaign_smoke.gd`, `tests/escenarios_caben.gd`, `tests/mapas_smoke.gd`, `tests/guardado.gd`, `tests/opciones_partida.gd`, `tests/materiales_utileria.gd`: sueltan cada partida al terminar con ella.
- `pruebas/`: curvas de memoria antes y después (`*_antes.rss`, `*_despues.rss`), salida de `soltar_partida` antes y después, `mapas_validos` entero, la batería y `control_cruza`.

## Commits

- Proceso 104: `Sim.soltar()` suelta muros, carga y la IA de muro (fuga de `proceso/97`); pruebas bajo 2 GB.

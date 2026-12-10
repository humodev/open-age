# 96 · Medir la diversidad (2026-12-10)

> **Pedido:** las herramientas para medir la diversidad estratégica, así cada cambio de diseño se juzga
> con ellas (propuesta N1 de `docs/diseno/32`, «medir la diversidad primero»; hito 1). Un registro por
> partida (determinista y barato, escrito por los torneos, sin tocar la simulación), las métricas (índice de
> diversidad, planes ganadores por pueblo, hitos, duración, finales, remontadas, «gana el de más ejército» y
> «gana el de más edad», ritmo 1v1 contra el AoE4), tipo de mapa y bioma en `tools/torneo_estilos.gd` y
> `tests/torneo.gd`, y un generador de informe con tablas y gráficos. Validar con una corrida chica (20
> partidas); la línea de base completa va en el torneo del hito. Analista de esport con el veterano del AoE.
> **Solo herramientas: el hash no cambia.**

## Cómo se usa

```sh
# Torneo de estilos por terreno, con el registro de cada partida
godot --headless --path . -s tools/torneo_estilos.gd -- --nivel=experto --minutes=45 --por=24 \
    --terreno=llano,rio,montana --registro=salida/registros.jsonl [--bioma=x] [--hilos=2]
# Torneo de pueblos (IA normal), igual
godot --headless --path . -s tests/torneo.gd -- --minutes=30 --seeds=2 --terreno=llano --registro=salida/torneo.jsonl
# Métricas e informe (Markdown + PNG + metricas.json); acepta varios .jsonl
python3 tools/diversidad.py salida/registros.jsonl --salida=proceso/NN-etapa/diversidad --titulo="…"
```

- `--terreno=a,b`: tipo de mapa (`data/reglas.json` → `terrenos`). Con varios, cada cruce se juega en cada
  uno con la misma semilla. Sin `--terreno`, todo queda como antes (la Sim lo elige por semilla; en
  `tests/torneo.gd` las mismas partidas y semillas de siempre).
- `--bioma=x`: va a la Sim como `opts.bioma` (hoy el bioma lo da el terreno; si el generador de mapas lo
  separa, ya llega) y queda en el registro. Sin `--bioma`, el registro anota el terreno.
- `--registro=f.jsonl`: una línea JSON por partida. Las salidas de siempre (`PARTIDA {...}`, la tabla de
  `tests/torneo.gd`) no cambian.

Para otra herramienta que juegue una Sim de dos: `const Diversidad := preload("res://tools/diversidad.gd")`,
`var reg := Diversidad.new(s, {...})`, `reg.paso()` después de cada `s.step()` y `reg.cerrar()` al final.

## El registro por partida (`tools/diversidad.gd`)

Solo lee la Sim (enteros; no la cambia). Muestra cada 5 s y cuenta minuto a minuto. Umbrales en
`data/diversidad.json` (la simulación no lo lee).

| Campo | Qué es |
|---|---|
| `civs`, `estilos`, `terreno`, `bioma`, `semilla`, `fuente`, `nivel` | La partida |
| `j[n].edades_s` | Segundo en que llega a la II, III y IV (−1 si no llega) |
| `j[n].hitos` | Hitos levantados, en orden |
| `j[n].ejercito` | Por minuto: soldados por clase (`choque`, `distancia`, `linea`, `asedio`, `montado`, `polvora`, `carga`) |
| `j[n].aldeanos`, `j[n].puntaje` | Por minuto |
| `j[n].ejercito_max`, `aldeanos_max` | Picos |
| `peleas[]` | Racimos de muertes entre los dos: `t0`/`t1` (s), `x`,`y` (casilla), `zona` (`base_j0`, `base_j1`, `medio`), `tipo` (`escaramuza`, `pelea`, `pelea_grande`, `incursion`), `tropa` de cada lado al empezar, `bajas` por lado (soldados, aldeanos, edificios, valor en costo) y `gana` (−1 pareja) |
| `j[n].incursiones`, `aldeanos_en_incursiones`, `aldeanos_que_mato`, `soldados_que_mato` | Acoso |
| `j[n].expansiones` | Cada centro nuevo terminado: segundo y casilla |
| `j[n].sitios_s`, `sitios_primero_s` | Segundos con algún sitio sagrado, y el primero |
| `j[n].maravilla` | Segundo en que empieza, se termina y cae |
| `j[n].llega_s`, `muralla_max`, `torres_max` | Para la apertura |
| `fin` | Ganador, cómo (`conquista`, `sitios`, `maravilla`, `rendicion`…; `puntaje`/`reloj` al tope de minutos: gana el de más `Sim.score`), segundo, edades y puntaje |
| `lider` | Cambios de líder en el puntaje por minuto, líder al minuto 15 y `remontada` |
| `j[n].plan` | `apertura/edad/mezcla` (abajo) |

**El plan de cada jugador** (`clave`, p. ej. `castillo/III/choque+distancia`):
- **apertura:** la primera que cumple: `rush` (5 soldados en la base rival antes del 8:00), `boom` (un
  centro más antes del 9:00), `castillo` (III antes del 13:00), `tortuga` (6 tramos de muralla o 2 torres
  antes del 15:00); si no, `estandar`.
- **edad:** la más alta al minuto 20.
- **mezcla:** el ejército sumado minuto a minuto por clase; la clase que pasa del 55 %, o las dos primeras.

## Las métricas (`tools/diversidad.py`)

| Métrica | Definición |
|---|---|
| **IDE por plan** | Entropía de Shannon de los planes (`apertura/edad/mezcla`) de los ganadores, normalizada por log(K), con K = planes distintos jugados por todos. 0 = siempre gana el mismo plan; 1 = ganan todos los que se juegan, parejo |
| **IDE del diseño** | Igual, sobre *estilo × plan de hitos (estrategia de cada hito) × forma de terminar*, la definición de `diseno/32` |
| IDE por parte | Lo mismo para apertura, edad y mezcla por separado: dice qué parte se concentra |
| **Planes ganadores por pueblo** | Planes distintos con al menos una victoria, de los jugados; y los estilos que ganan ≥ 40 % con ese pueblo con ≥ 8 partidas (`min_partidas_plan`) |
| **Dispersión de hitos** | Por pueblo y edad, \|2·elegidas(A) − llegadas\| / llegadas; la media (0 = mitad y mitad, 1 = siempre el mismo). Y cuántas opciones quedan bajo el 25 % |
| **Duración** | Mediana, Q1–Q3 e histograma |
| **Formas de terminar** | Parte de cada final; meta: ninguna > 45 % |
| **Remontadas** | De las decididas que pasan del minuto 15 con líder al 15, las que gana el que iba atrás |
| **Gana el de más ejército máximo** | De las decididas con picos distintos (meta ≤ 80 %; hoy 161/180) |
| **Gana el de más edad** | De las que terminan en edades distintas (hoy 48/50) |
| Otros predictores | Más aldeanos muertos, más sitios, más aldeanos, más expansiones |
| **Ritmo 1v1** | Mediana y Q1–Q3 de II, III, IV, primera escaramuza (primer racimo con un soldado muerto), primera pelea grande, la pelea que decide (la que ganó el ganador con más valor perdido por el rival) y la duración, al lado de los rangos del AoE4 (`docs/analisis/aoe4-videos-1v1-y-civs.md`, en `data/diversidad.json` → `aoe4`) |
| Por terreno | Apertura del ganador en cada terreno |
| Peleas | Racimos por partida y por tipo, dónde, incursiones y aldeanos muertos en ellas, expansiones y maravillas |

## La corrida de validación (20 partidas)

`torneo_estilos --nivel=experto --minutes=40 --por=1 --max=20 --hilos=2 --terreno=llano,rio`: diez cruces de
estilos en llano y en río, 2.792 s con 2 hilos. **No es la línea de base:** con `--por=1` Ayutthaya juega 11
de 20 (el primer pueblo de la rotación) y 40 minutos cortan la mitad de las partidas al reloj. Sirve para ver
que las herramientas andan y que los números tienen sentido. Todo en [`validacion/`](validacion/):
`registros.jsonl`, [`informe.md`](validacion/informe.md), `metricas.json` y los gráficos.

| Métrica | Validación | Antes (otros torneos) |
|---|---|---|
| IDE por plan | 0,87 (14 planes ganadores de 18 jugados) | — |
| IDE del diseño | 0,80 (14 de 25) | — |
| Gana el de más ejército máximo | 85 % (17/20) | 161/180 (89 %) |
| Gana el de más edad | 100 % (11/11) | 48/50 |
| Gana el que mató más aldeanos / tuvo más sitios | 90 % / 90 % | 158/178, 146/168 |
| Remontadas | 30 % (6/20) | 19–25 % |
| Final más común | reloj 65 % (sitios 30 %, conquista 5 %) | — |
| Dispersión de hitos | 0,52, 8 opciones bajo el 25 % | `proceso/87`: ninguna en 0 sobre 90 |

![Ritmo 1v1 contra el AoE4](validacion/ritmo.png)

**Lectura del veterano (A) y del analista (V), con la salvedad de la muestra:**
- **V:** «La herramienta repite lo que ya sabíamos por otros caminos: el de más ejército gana 85 %, el de más
  edad 11 de 11. Es buena señal: mide lo mismo que `proceso/35` y `69`, ahora en una tabla.»
- **A:** «El ritmo es el hallazgo. La II llega a las 6:33 de mediana (el AoE4 a las 4:18–4:40) y la primera
  escaramuza a las 6:42 (allá desde el 1:20). La III y la pelea grande caen dentro de los rangos, la que
  decide también (33:07). Nos falta la apertura: los primeros seis minutos no pasa nada.»
- **V:** «El IDE alto con 20 partidas engaña: con pocos ganadores casi todos los planes ganan una vez. Hay que
  leerlo con 180 o más. Lo que ya se ve: `estandar` y `castillo` ganan 15 de 20; `rush` se juega 2 veces (con
  el umbral de 5 soldados en la base antes del 8:00) y no gana.»
- **A:** «Etiopía elige siempre monasterio y Gondar, Palmares siempre quilombo y pacto, Tawantinsuyu siempre
  ushnu y Vilcabamba: con 2–4 partidas no prueba nada, pero es lo primero a mirar en la línea de base.»

![Ejército por clase](validacion/ejercito.png)

## Tropiezos

- El worktree no tenía `.godot/`: sin `godot --headless --import` las clases globales (`Sim`, `SimData`) no
  existen y el torneo no compila.
- GDScript no infiere el tipo de un elemento de un arreglo literal (`["I", "II"][k]`): hay que tiparlo.
- `tests/torneo.gd` decide «por puntos» con su fórmula de siempre (edad, población, bajas) y el registro con
  `Sim.score`, como el torneo de estilos: en la prueba chica guaraníes «gana por puntos» la tabla y mapuches
  el registro. Para medir vale el registro.
- `tools/torneo_estilos.gd` imprime `PARTIDA` como antes; el registro va aparte (`--registro`) para no
  romper `tools/torneo_estilos_resumen.py` ni `tools/hitos_resumen.py`.
- `proceso/92` (mapas con pregunta) agregó a la vez `--terreno=` y `--bioma=` a `tools/torneo_estilos.gd`. Al
  juntar quedan las dos cosas: su `--bioma` (la piel, `s.biome`, que ahora va también al registro) y de esta
  etapa los varios terrenos separados por coma y `--registro`. Después de juntar se repitió una corrida chica
  (2 partidas, llano y río) y `tests/torneo.gd` en montaña: andan. **La validación de 20 partidas es de antes de
  los mapas nuevos**; la línea de base se mide ya con ellos.

## Pruebas

- `tests/test_determinism.gd`: hash igual (solo herramientas): 960404 en la base de la etapa y 599034214
  después de juntar con `main` (los mapas nuevos de `proceso/92` cambiaron el de fábrica).
- `tests/civ_smoke.gd`: sin errores.
- `tools/torneo_estilos.gd` con `--terreno` y `--registro` (la validación de arriba) y `tests/torneo.gd`
  chico con `--terreno=montana --registro=…`: ver [`validacion/torneo_chico.txt`](validacion/torneo_chico.txt).

## Lo que sigue

- **Línea de base** en el torneo del hito: las 90 partidas de `proceso/87` con registro y un torneo por tres
  terrenos (llano, río, montaña) con `--por=24` y 45 minutos (`docs/diseno/32`, hito 1).
- Leer el IDE solo con muestras grandes (≥ 180 ganadores) y por pueblo con ≥ 8 partidas.
- Si el autor quiere, sumar `--registro` a `tools/experta_edades.gd` (hoy el ritmo sale del torneo de estilos).

## Commits

- Proceso 96: herramientas para medir la diversidad estratégica.

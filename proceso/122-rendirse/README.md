# 122 · Rendirse como un jugador, y torneos sin reloj (2026-12-18)

> **Pedido del autor:** «En la escalera y en las partidas profesionales los jugadores no suelen jugar hasta el
> final: cuando se dan cuenta de que no tienen manera de volver, abandonan. Los profesionales de las pruebas
> deberían imitar eso para que los torneos de prueba sean más realistas.» Sobre el ejército: «El tamaño depende: a
> veces un ejército más chico con mejoras poderosas puede ganar.» Y **C-162 c**: los torneos de medición van **sin
> tiempo límite** (terminan por conquista, sitios, maravilla o rendición); el reloj de la partida para el jugador
> queda como está. Pendientes R6, R5 y R2. Equipo de IA y balance con el analista de esports (**A**).

## En corto

- **Toda IA se rinde** (fácil a experta; las misiones no) cuando ve la partida perdida **varios minutos seguidos**
  y su poder no sube. Compara **poder, no tamaño**: ejército por costo y calidad contra la mezcla rival (mejoras,
  bonos, contadores), economía, edad; suma lo que un jugador lee como perdido (edades de menos, centros e hitos
  caídos, sin producción, sin aldeanos, la cuenta rival de sitios o de maravilla). El estilo da el aguante. En
  equipo, solo si el equipo entero está perdido. Contra una persona, con «GG» en el aviso y en el final.
  Decisión **D-044**. Todo en `data/reglas.json → ia_rendicion`.
- **Torneos sin reloj** (`tests/torneo.gd`, `tools/torneo_estilos.gd`, y sus `.sh`): tope de seguridad de 90
  minutos que se cuenta aparte («tope»); `--minutes=N` vuelve al reloj de antes, `--sin_rendicion=1` apaga la
  rendición. El registro guarda cómo terminó, quién se rindió y por qué, y el **poder** de cada uno minuto a minuto.
- **Resultado** (antes = `proceso/117`, mismo código y semillas con el reloj de 30/45; después = sin reloj y con
  rendición):

| | Normal antes | **Normal después** | Expertos antes | **Expertos después** |
|---|---|---|---|---|
| Finales | reloj 79 · sitios 10 · conquista 10 · rendición 1 % | **rendición 95** · conquista 3 · sitios 2 % · tope 0 | sitios 59 · reloj 30 · conquista 7 · maravilla 4 % | **rendición 82** · sitios 12 · maravilla 3 · conquista 1 · tope 1 % |
| Duración (mediana, Q1–Q3) | 30:00 (cortadas) | **36:50** (27:00–44:30) | 36:06 (28:59–45:00) | **32:00** (25:34–43:50) |
| Se rinde (mediana) | — | 36:50 | — | **31:20** |
| Terminan antes del 30 | 21 % | 29 % | 27 % | **41 %** |
| Remontadas | 25 % | **33 %** | 36 % | **40 %** |
| Gana el de más edad (al final) | 90 % | 97 % | 94 % | 96 % |
| Gana el de más ejército (máx.) | 85 % | 95 % | 85 % | 88 % |
| Gana el de más tropa al 15 · al 20 | 76 · 73 % | 70 · 67 % | 76 · 78 % | 77 · 80 % |
| **Gana el de más poder** al 15 · al 20 | (sin dato) | 70 · **79 %** | (sin dato) | 66 · 76 % |
| Pueblos | 45–60 % | **38–57 %** (Etiopía 38) | 44–72 % | **42–67 %** (guaraníes 67, 18 partidas) |
| Estilos (expertos) | — | — | 30–63 % | **27–60 %** |

**AoE4, para comparar:** la mediana de la escalera 1v1 es de **25–26 minutos** ([inglés, 150 714 partidas, 26,2
min](https://aoe4world.com/stats/rm_1v1/civilizations/english); [rus, 68 560, 25,1 min](https://aoe4world.com/stats/rm_1v1/civilizations/rus)),
y en las partidas profesionales que analizamos (`docs/analisis/aoe4-videos-1v1-y-civs.md` §3.1 y §3.4) la mediana
es de 37 minutos (27–62) y **casi todas terminan por rendición** (al menos cinco de ocho). aoe4world no publica la
parte de rendiciones; Steam solo dice cuántos jugadores tienen el logro de cada victoria (hitos 55 %, sitios 29 %,
maravilla 27 % de los jugadores, [logros](https://steamcommunity.com/stats/1466860/achievements)), no cómo termina
cada partida. **Expertos: 32 minutos de mediana y 82 % por rendición**, entre la escalera y los profesionales.

![El final cuando la IA se rinde](img/fin_rendicion.jpg)

*El final con la IA que se rinde (`--panel=fin-victoria`): «Ganaste: … se rindió («GG»): no veía manera de volver.»
En la partida, el aviso dice «Rojo: «GG». Se rinde: no ve manera de volver».*

## 1 · Cómo decide rendirse (`src/sim/sim_ai_rendicion.gd`)

Cada 10 s, desde el minuto 6, la IA mira (`SimAIRendicion.mira`, llamado en cada pensada, antes de mirar si tiene
centro: sin centro también se rinde):

1. **Poder** de su equipo y del rival (`SimAIRendicion.poder`, solo enteros):
   - **Ejército:** por tipo, `cantidad × costo × calidad`; la calidad es la raíz de *vida que le queda con las
     mejoras × golpe contra la mezcla rival ÷ golpe que le da la mezcla rival*, todo contra la misma tropa sin
     mejoras, sin bonos ni armaduras (1000 = la tropa pelada). Usa las cuentas de la pelea (`effective_attack`,
     `attack_bonus`, `counter_mult`, `effective_armor`): las mejoras, los contadores y la armadura del rival entran
     solas. Un ejército chico con herrería y élite contra lanceros pelados vale más que su número.
   - **Economía:** lo juntado por minuto en los últimos 2 minutos (todos los orígenes: aldeanos, motores, sitios,
     comercio), × 4.
   - **Edad:** +15 % por edad.
2. **Puntos** de lo que un jugador lee como perdido: poder debajo del 40 % (2) o del 20 % (3); ejército debajo del
   33 % con el rival con 1200 o más (1); economía debajo del 50 % (1); cada edad de menos (1); sin centro (2) o con
   un centro perdido (1); un hito perdido (1); sin edificio que haga tropa (1); menos de 10 aldeanos (1).
3. **La ve perdida** con el poder debajo del 40 % **y** 4 puntos o más; o si la cuenta rival de sitios (3 min) o de
   maravilla (5 min) está por terminar y su ejército no llega al 70 % del rival.
4. **Se rinde** si la sigue viendo perdida **3 minutos** (1 minuto si es la cuenta) y su poder **no subió** más del
   10 % en los últimos 2 minutos. No es una mala pelea: es estar abajo varios minutos.
5. **Aguante del estilo** (`rendicion_aguante_pct`): estira el tiempo y baja los cortes. Rush 140, agresiva 130,
   acosadora (hostigador) 115, tortuga 110, equilibrada y control 100, castillo rápido 90, pacífica 85, boom 75.
6. **En equipo** suma el poder de todos los que siguen en pie de cada lado: con el aliado entero no se rinde.
7. La rendición de siempre (edificios perdidos con tropa en la base; la fácil, con la capital a la mitad) sigue.

Contra una persona es la misma cuenta: mira la tropa, el ingreso y la edad del rival, tenga IA o no. El comando
`resign` lleva la causa (`poder` o `base`) en el suceso; la interfaz muestra el «GG».

**Cuánto tarda en rendirse desde que la partida se ve perdida** ([demora.txt](experimentos/demora.txt)): desde que su
poder queda para siempre debajo del 40 % del ganador, **3,8 minutos** (normal) y **3,2** (expertos) de mediana. La
duración no la pone la regla: las partidas de la normal se deciden tarde (debajo del 40 % desde el minuto 32).

**Por estilo, entre expertos** (quién se rinde y cuándo):

| Estilo | Se rinde | Minuto (mediana) |
|---|---|---|
| boom (75) | 19 de 30 | 26,5 |
| tortuga (110) | 12 de 30 | 27,5 |
| control (100) | 12 de 30 | 28,1 |
| castillo rápido (90) | 9 de 30 | 30,3 |
| hostigador (115) | 10 de 30 | 38,4 |
| rush (140) | 12 de 30 | **42,8** |

Los agresivos aguantan más (el rush se rinde 16 minutos más tarde que el boom); el boom, que es el que más pierde,
se rinde antes.

## 2 · Torneos sin reloj (C-162 c)

| Herramienta | Antes | Ahora |
|---|---|---|
| `tests/torneo.gd` | `--minutes=30` por defecto | sin reloj, `--tope=90`; `--minutes=N` el reloj de antes; `--sin_rendicion=1` |
| `tools/torneo_estilos.gd` | `--minutes=45` | igual; el final al tope dice «tope» (y `decidio` «tope:…») |
| `tools/torneo_estilos.sh`, `tools/torneo_paralelo.sh` | 45 y 30 | 0 (sin reloj) |
| `tools/diversidad.gd` (registro) | `fin.como` | además `reloj`, `rendicion` {quién, causa, segundo}, `poder`, `poder_ejercito` e `ingreso_min` por minuto y `fin.poder` |

En el juego no cambia nada del reloj: es opción de partida como siempre.

## 3 · Medición, antes y después

Mismas partidas y semillas que `proceso/117` (IA normal: `tests/torneo.gd -- --seeds=4 --terreno=pampa,cerro,vados
--hilos=4`, 180; expertos: `tools/torneo_estilos.gd -- --nivel=experto --por=2 --hilos=4
--terreno=pampa,cerro,vados`, 90). Antes: los registros de `proceso/117` (el mismo código de la simulación con el
reloj de 30 y 45; hash igual). Herramientas: [`finales.py`](finales.py) (finales, duración, predictores, poder),
[`demora.py`](demora.py), [`civ_tiempo.py`](civ_tiempo.py) y `proceso/117-ruido-y-ritmo/comparar.py`. Salidas en
[`experimentos/`](experimentos/), registros en [`registros/`](registros/). Tiempos: la normal, 2 h 45 min; los
expertos, 1 h 55 min (4 hilos).

### IA normal (180)

| Pueblo | Antes (reloj 30) | **Después** | cerro · pampa · vados |
|---|---|---|---|
| Ayutthaya | 52 % | **55 %** | 50 · 65 · 50 |
| Etiopía | 47 % | **38 %** | 30 · 55 · 30 |
| Guaraníes | 45 % | **53 %** | 45 · 40 · 75 |
| Mapuches | 47 % | **42 %** | 35 · 50 · 40 |
| Palmares | 50 % | **57 %** | 70 · 45 · 55 |
| Tawantinsuyu | 60 % | **55 %** | 70 · 45 · 50 |

- **Etiopía 38 %** (23 de 60), una partida debajo de la banda. Pierde el juego largo: contra Palmares 9 → 4 de 12 y
  contra Ayutthaya 2 → 0. Con el reloj, de las 23 veces que iba adelante en el puntaje al minuto 30, ganaba las 23
  (el reloj se las daba); sin reloj, de 22 gana 15 ([detalle](experimentos/etiopia_normal.txt)). No se tocó:
  esta etapa es la medición; va al pase de balance de la etapa 2 (PENDIENTES R8).
- **Edad III 16:25, IV 26:49** (antes 16:27 y 25:02); la pelea que decide, 28:48 (antes 22:38: el reloj cortaba).

### Expertos (90)

| Pueblo | Antes | **Después** | Estilo | Antes | **Después** |
|---|---|---|---|---|---|
| Ayutthaya (57) | 44 % | **49 %** | rush | 43 % | **53 %** |
| Etiopía (60) | 48 % | **48 %** | hostigador | 63 % | **60 %** |
| Guaraníes (18) | 72 % | **67 %** | castillo rápido | 60 % | **60 %** |
| Mapuches (18) | 44 % | **44 %** | control | 53 % | **50 %** |
| Palmares (15) | 60 % | **53 %** | tortuga | 50 % | **50 %** |
| Tawantinsuyu (12) | 50 % | **42 %** | boom | 30 % | **27 %** |

- **Ningún estilo pasa el 65 %** (el más alto, 60). El boom baja a 27 %: es el que más se rinde y el que antes, con
  el reloj de 45, ganaba algunas por puntos.
- **Guaraníes 67 %** (12 de 18): bajan de 72, siguen arriba del 65. En el torneo de expertos solo cruzan con
  Ayutthaya (7 de 9) y Etiopía (5 de 9), y ganan rápido (4 de 5 antes del 25) ([detalle](experimentos/guaranies_expertos.txt)):
  sigue siendo el cruce de `117`, sin causa medida con 18 partidas. Queda anotado (R1).
- **Sitios 59 → 12 %**: sin el reloj de 45, la cuenta de sitios ya no es lo único que termina; las partidas de
  sitios que quedan duran lo mismo (32:46).
- Kraal real 61 → 69 %, Wat 14 % (igual).

### Lo que cuentan los predictores (R2)

| | Normal antes | Normal después | Expertos antes | Expertos después |
|---|---|---|---|---|
| Remontadas (atrás en el puntaje al 15 y gana) | 25 % | **33 %** | 36 % | **40 %** |
| El líder del puntaje al 15 gana | — | 69 % | — | 62 % |
| De más edad al final | 90 % | 97 % | 94 % | 96 % |
| De más ejército (máximo de la partida) | 85 % | 95 % | 85 % | 88 % |
| De más tropa al 15 · al 20 | 76 · 73 % | 70 · 67 % | 76 · 78 % | 77 · 80 % |
| **De más poder** al 10 · 15 · 20 | — | 65 · 70 · **79 %** | — | 64 · 66 · 76 % |

- **Remontadas: cumplen la meta (≥ 30 %) en los dos niveles** por primera vez con la normal: el reloj de 30 le daba
  la partida al que iba adelante al 15 (y el puntaje acumulado).
- **«De más edad» y «de más ejército» suben** (97 y 95 % con la normal): sin reloj, el que pierde termina sin nada y
  con menos edad; el máximo de la partida y la edad final miden el final, no lo que lo decidió. Para R2 sirven más
  los que miran un minuto fijo: la tropa al 20 gana el 67 % con la normal; **el poder al 20, el 79 %**.
- **El matiz del autor, medido:** al minuto 15, de las 47 partidas de la normal que ganó el que tenía **menos**
  tropa, en 12 (26 %) tenía más poder de ejército; entre expertos, 2 de 19. El poder por calidad explica algo de las
  victorias del más chico, pero no la mayoría: en el resto lo dio la economía, la edad o una pelea posterior.

## 4 · La lectura del panel

**A (analista):** «Ahora los torneos terminan como el AoE4: el 95 % de la normal y el 82 % de los expertos por
rendición, y nadie se queda jugando con tres aldeanos. Los expertos duran 32 minutos de mediana: más que la
escalera (25–26) y menos que las partidas profesionales que vimos (37). La normal, 37: la normal es más lenta, y la
regla no la estira (se rinde 3,8 minutos después de quedar debajo del 40 %).»
**A:** «Lo más importante es lo que sacamos: el reloj ya no decide. Con el reloj, el que iba adelante en el puntaje
al minuto 30 ganaba siempre (Etiopía, 23 de 23); sin reloj, hay que terminar la partida. Por eso las remontadas
suben a 33 y 40 %, y por eso Etiopía baja: su ventaja temprana no se convierte.»
**A:** «El rush aguanta: se rinde al minuto 43 de mediana, el boom al 26. Es lo que se ve en la escalera: el
agresivo busca la última pelea, el que juega a la economía lee el puntaje y se va.»
**A (sobre R2):** «"Gana el de más edad" al final no sirve más como meta: sin reloj, el que pierde siempre termina con
menos de todo. La meta tiene que mirar un minuto fijo (el 15 o el 20), y ahí el poder predice mejor que la cantidad.»

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **2450488439** (igual: la rendición actúa desde el minuto 6 y la prueba juega 5) ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 200 unidades, 600 ticks: **4,51 ms** por tick, peor 59,9 (antes 4,66 y 57,6) ([salida](pruebas/bench.txt)) |
| `tests/rendicion.gd` (nueva) | **OK**: 1v1 se rinde (12:00, causa poder, fin «rendicion»); 2v2 con el aliado entero no se rinde; 2v2 con el equipo entero perdido se rinden los dos (11:50); con `sin_rendicion`, no ([salida](pruebas/rendicion.txt)) |
| `tests/civ_smoke.gd` | sin errores ([salida](pruebas/civ_smoke.txt)) |
| `tests/campaign_smoke.gd` | igual que en `117` línea por línea (las misiones no usan la rendición) ([salida](pruebas/campaign_smoke.txt)) |
| `tests/guardado.gd` | **OK** ([salida](pruebas/guardado.txt)) |
| `tests/mecanicas.gd` | **OK** ([salida](pruebas/mecanicas.txt)) |
| `tests/salud_ia.gd` | **OK** ([salida](pruebas/salud_ia.txt)) |
| `tests/tutorial_letra.gd`, letra e indefenso | **OK** y **OK** ([letra](pruebas/tut_letra.txt), [indefenso](pruebas/tut_indefenso.txt)) |
| Autotest con ventana, mapuches en cerro | **AUTOTEST: OK** ([salida](pruebas/autotest_mapuches_cerro.txt)) |

## Tropiezos

- La primera versión miraba solo cuando `tick % 100` coincidía con la pensada: con pensadas cada 5, 10 o 30 ticks y
  su fase, a veces nunca coincidía. Ahora mira cuando pasaron 10 s desde la última vez.
- `SimAIRendicion` guarda la IA y la IA la guarda a ella: el mismo ciclo que `muro_ia` (`proceso/104`); se suelta en
  `Sim.soltar` (sin eso, «14 resources still in use»).
- La prueba «contra una persona» con el jugador 0 sin IA no servía: sin IA su economía se para y la IA golpeada lo
  pasa (y no se rinde, con razón). Quedó como 1v1 entre IA; la cuenta no distingue persona de IA.
- El coordinador avisó que `main` ya tenía D-043 (megaazar): la decisión es **D-044**. Junté `main` antes de cerrar
  (conflicto solo en `docs/04-decisiones.md`; el hash sigue igual).

## Commits

- `Proceso 122: arranque`
- `Proceso 122: la IA se rinde por poder en todas las dificultades; torneos de medición sin reloj (tope 90)`
- `Proceso 122: D-044 (renumerada), herramientas de medición`
- `Merge branch 'main' …`
- `Proceso 122: torneos antes y después, documentos y pruebas`

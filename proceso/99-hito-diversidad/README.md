# 99 · El hito de la diversidad (2026-12-10)

> **Pedido:** el hito después de las oleadas 1 y 2 (`docs/diseno/32`, hitos 1 y 2). (1) La **línea de base** con
> las herramientas nuevas de `proceso/96`: torneo de la IA normal (`tests/torneo.gd --minutes=30 --seeds=4`) y
> torneo de estilos de expertos (45 min), los dos en tres mapas y con `--registro`: índice de diversidad,
> planes ganadores por pueblo, «gana el de más ejército» y «gana el de más edad», remontadas, formas de
> terminar y el ritmo 1v1 contra el AoE4. (2) **Balance por datos con causa medida**: los seis pueblos entre 35
> y 65 % con la IA normal, ningún estilo arriba del 65 % entre expertos, los hitos flojos de Ayutthaya (Kraal
> real y Fortaleza de la isla), la II trabada de Palmares en pampa y vados (semilla 901, `proceso/92`), el
> vaivén del choque frontal bajo el tope de 20 (`proceso/97`: 16,5) y, si hace falta, el ritmo temprano. (3) La
> **revisión del panel** (vara competitiva y pilares de `diseno/32`). (4) **Testers** (veterano, jugador nuevo,
> jugador de historia) con partidas en ventana, capturas y lectura de la interfaz; lo barato se arregla.
> Panel: el veterano del AoE (**V**) y el analista de esports (**A**); balance; testers: **T** (veterano), **N**
> (nuevo) y **H** (historia). Voces simuladas a partir de estos datos.

## En corto

| | Antes (línea de base) | Después |
|---|---|---|
| Pueblos, IA normal (180 partidas, registro) | **30–68 %** (Palmares 30, Tawantinsuyu 68) | **43–61 %** |
| Pueblos, IA normal (tabla del torneo, con puntos) | 37–63 % | 35–60 % |
| Pueblos entre expertos (135) | 30–74 % | **42–66 %** |
| Estilo más alto entre expertos | hostigador **86 %** | hostigador **64 %** (los seis entre 40 y 64 %) |
| Kraal real / Fortaleza de la isla, gana cuando sale | 20 % / 40 % (normal) · 41 % / 15 % (expertos) | 58 % / 54 % (normal) · 77 % / 38 % (expertos) |
| Palmares: aldeanos al minuto 15 · II | 23 · 6:50 | 35 · 5:13 |
| Vaivén del choque frontal | 16,5 | **16,45** (tope 20) |
| Hash de `test_determinism` | 827098674 | **827098674** (igual: la prueba no llega a la II ni usa lo cambiado) |

Todo el balance va en `data/` (D-039). Lo que no se aplicó: **la II más barata** acerca el ritmo al AoE4 pero
hunde a los guaraníes; queda en **C-143**.

## 1 · La línea de base

Torneo de la IA normal: `tests/torneo.gd -- --minutes=30 --seeds=4 --terreno=pampa,cerro,vados --registro=…`
en 4 partes (180 partidas, 60 por mapa, cada pueblo 60). Torneo de estilos: `tools/torneo_estilos.gd --
--nivel=experto --minutes=45 --por=3 --hilos=4 --terreno=<mapa> --registro=…`, un mapa por vez (135 partidas,
45 por mapa; cada estilo 15 por mapa y 45 en total). Los tres mapas son los de `proceso/92` que hacen preguntas
distintas: **Pampa abierta**, **Cerro del medio** y **Río con vados**. Informes completos (Markdown, gráficos,
`metricas.json` y los registros comprimidos): [normal](linea_base/normal/informe.md) ·
[expertos](linea_base/expertos/informe.md).

| Métrica | IA normal (180) | Expertos (135) | Meta (`diseno/32`) |
|---|---|---|---|
| **IDE por plan** (apertura/edad/mezcla) | **0,78** (30 planes ganan de 38) | **0,79** (30 de 42) | más alto |
| IDE del diseño (estilo × hitos × final) | 0,89 (56 de 65) | 0,85 (73 de 129) | más alto |
| IDE por parte: apertura · edad · mezcla | 0,73 · **0,37** · 0,77 | 0,79 · **0,50** · 0,77 | — |
| **Gana el de más ejército máximo** | 79 % (141/179) | **89 %** (120/135) | ≤ 80 % (antes 161/180) |
| **Gana el de más edad** | **94 %** (119/127) | **95 %** (77/81) | ≤ 85 % (antes 48/50) |
| Gana el que mató más aldeanos | 83 % (143/172) | 84 % (108/128) | ≤ 80 % |
| Gana el de más sitios | 82 % | 90 % | — |
| **Remontadas** (atrás al minuto 15 y gana) | 22 % (38/175) | 23 % (31/134) | subir de 19–25 % |
| **Formas de terminar** | reloj 76 · sitios 10 · conquista 9 · rendición 6 % | **sitios 67** · reloj 22 · conquista 8 · rendición 3 % | ninguna > 45 % |
| Duración (Q1–Q3) | 30:00 (tope) | 36:42 (28:19–42:56) | AoE4 ~37:00 |
| Dispersión de hitos · opciones < 25 % | 0,19 · 1 (Pacto de Cucaú, 21 %) | 0,28 · 2 (Parlamento 11 %, Aqllawasi 0 %) | — |

**Ritmo 1v1 contra el AoE4** (mediana y Q1–Q3; AoE4 de `docs/analisis/aoe4-videos-1v1-y-civs.md`):

| Momento | IA normal | Expertos | AoE4 |
|---|---|---|---|
| Edad II | **6:20** (5:37–7:00) | **6:05** (5:01–7:48) | 4:18–4:40 |
| Edad III | 16:23 | 16:00 | 8:40–17:00 |
| Edad IV | 24:50 (36 % llega) | 24:59 (64 % llega) | 13:00–33:00 |
| Primera escaramuza | **6:22** (4:30–6:43) | **6:24** (4:33–7:32) | 1:20–4:50 |
| Primera pelea grande | 13:10 | 16:27 | 12:00–25:00 |
| La pelea que decide | 21:21 | 27:31 | 25:00–35:00 |

![Ritmo, expertos](linea_base/expertos/ritmo.png)

**Pueblos y estilos** (registro: gana el de más `Sim.score` al reloj):

| Pueblo | Normal | cerro · pampa · vados | Expertos | cerro · pampa · vados |
|---|---|---|---|---|
| Ayutthaya | 41 % | 35 · 40 · 50 | **30 %** | 28 · 33 · 28 |
| Etiopía | 56 % | 45 · 65 · 60 | 62 % | 63 · 59 · 57 |
| Guaraníes | 56 % | 55 · 60 · 55 | 46 % | 52 · 52 · 34 |
| Mapuches | 46 % | 45 · 55 · 40 | **74 %** (27 partidas) | 66 · 77 · 77 |
| Palmares | **30 %** | 35 · 35 · 20 | 41 % (24) | 37 · 25 · 62 |
| Tawantinsuyu | **68 %** | **85** · 45 · 75 | 61 % (21) | 57 · 57 · 71 |

| Estilo (45 partidas) | Gana | cerro · pampa · vados |
|---|---|---|
| **Hostigador** | **86 %** | 86 · 86 · 86 |
| Boom | 51 % | 53 · 40 · 60 |
| Tortuga | 48 % | 46 · 53 · 46 |
| Control | 46 % | 40 · 40 · 60 |
| Rush | 37 % | 40 · 53 · 20 |
| Castillo rápido | 28 % | 33 · 26 · 26 |

(Con `--por=3` los pueblos no salen parejos entre expertos: la rotación da 63–69 partidas a Ayutthaya,
Etiopía y guaraníes y 21–27 a los otros tres.)

**Planes ganadores por pueblo** (expertos; `apertura/edad/mezcla`, ganados/jugados): Ayutthaya 8 de 15
(`estandar/III/choque+distancia` 6/11); Etiopía 10 de 17 (`estandar/III/distancia+montado` 8/10,
`estandar/III/montado` 7/8, `tortuga/III/montado` 6/11); guaraníes 4 de 7 (`estandar/III/distancia` 18/38); mapuches
11 de 12 (boom y castillo con choque y distancia); Palmares 6 de 6 (`estandar/II/distancia` 3/14); Tawantinsuyu
4 de 6 (`boom/III/distancia` 7/9). Con la IA normal: mapuches 11 de 18, Ayutthaya 10 de 13, Tawantinsuyu 9 de 12,
Palmares 7 de 9, Etiopía 6 de 9, guaraníes 6 de 6. El IDE es alto, pero la **edad** casi no varía (0,37–0,50): el
que gana está en la III al minuto 20 en el 75–80 % de las veces.

**Lectura del panel:**
- **A:** «Dos números del panel se confirman con 315 partidas: el de más ejército gana 79 % y 89 %, el de más
  edad 94 % y 95 %. Y entre expertos un solo final se come la partida: **sitios 67 %**. Con la IA normal parece
  distinto (reloj 76 %), pero es el tope de 30 minutos.»
- **V:** «El hostigador al 86 % no es acoso: mata 42 aldeanos por partida, le matan 10, y **junta 73 de ejército
  contra 34** porque nunca sale a la pelea grande. Los otros estilos tiran oleadas contra su base y las pierden;
  él se sienta en los sitios y gana por reloj (28 de sus 39). El estilo no hace lo que dice su ficha.»
- **A:** «El ritmo es el de `proceso/96`, ahora con 315 partidas: la II a las 6:05–6:20 contra 4:18–4:40, la
  primera escaramuza a las 6:22. Lo de después cae en los rangos del AoE4. Los primeros seis minutos siguen vacíos.»
- **V:** «Palmares no se traba más en la II con la semilla 901: llega a las 7:26 en pampa y vados (antes no
  llegaba). Lo arregló `proceso/97` sin quererlo (los campamentos y el tiro desde la cerca). Pero sigue último:
  **20 aldeanos al minuto 15 contra 38** y la comida parada.»

## 2 · El balance, por datos y con causa

Mediciones dirigidas en una copia sin arte del árbol (`.cache/exp`, fuera del repositorio), con las mismas
semillas que la línea de base, así el «antes» es el mismo juego. Resúmenes: [`experimentos/`](experimentos/).

### El ritmo temprano: probado y no aplicado (C-143)

| Prueba (45 partidas, las mismas) | II (mediana) | 1.ª escaramuza | Ayutthaya · guaraníes |
|---|---|---|---|
| Antes (500/300, 150 s) | 6:16 | 6:27 | 33 · 46 % |
| II a 400/200 (el precio del AoE4) y 120 s | **4:50** | 5:52 | **86 · 13 %** |
| II a 400/200 | 5:06 | 5:35 | 80 · **0 %** |
| Solo 120 s de obra | 6:01 | 6:27 | 40 · 46 % |

La II barata acerca el ritmo al AoE4, pero la IA sube **apenas le alcanza** y llega a la II con menos aldeanos
y tropa: los guaraníes (los que suben últimos y viven de la economía temprana) pasan de 30 a 23 aldeanos al
minuto 8 y de 8 a 5 soldados, y pierden casi todas. No es un número: es la IA. **No se aplica**; la propuesta
(con la IA que no sube sin su mínimo) va en **C-143**. [Detalle](experimentos/ritmo.txt).

### Los cambios aplicados

| Qué (archivo) | Antes → después | Causa medida |
|---|---|---|
| **Kraal real** trae un elefante domado (`ayutthaya.json`, `genera`) | — → un *chang suek* cada 100 s | La IA normal **no entrenaba elefantes**: en la semilla 1022 el corral sale a las 6:30 y el primer elefante a los **24 minutos**, con el alimento en 14–58 de los minutos 10 a 22 ([diagnóstico](experimentos/kraal_semilla_1022.txt)). Por eso el descuento no movía nada: con −40 % de costo y 50 % de tiempo, las 12 partidas con el corral siguieron 1 de 12. Como la remonta etíope trae jinetes, el corral real trae lo que capturaba el *phaniat* |
| **Fortaleza de la isla** (`ayutthaya.json`) | armadura junto al agua +2 a 3 casillas → +3 a 4; vida +10 → +15 % | Entre expertos gana 15 % cuando sale (5 de 32) contra 45 % sin ella, con el mismo ejército al minuto 15 (12 contra 13): el hito de defensa no devolvía lo que costaba |
| **Palmares**: acogida (`palmares.json`) | 34 → **28** de fama por persona; el centro 24 → 30 por minuto | 20 aldeanos al 15 contra 38; en la partida en ventana, a las 10:00, 19 personas contra 37 y **1120 de alimento parado** con la fama en 18. Probado por partes: el centro solo (+6 por minuto) no movió nada (+2,6 personas en 15 min); con la acogida a 28, 20 → 34 aldeanos al 15 en las mismas 90 partidas |
| **Tawantinsuyu**: honda y mit'a (`tawantinsuyu.json`) | alcance del hondero 6000 → 5750 (el común, 5500); mit'a de la II 4 → 3 por runa | 68 %, y 85 % en el Cerro, donde su distancia (57–63 % del ejército) tira desde arriba. Con la honda sola, 76 → 70 % en 90 partidas: hacía falta un poco más, sin tocar su motor |
| **La IA cuida los campamentos** (`reglas.json → ia_campamentos`) | 100 % de los que llegan, entre 3 y 5 → **150 %, entre 3 y 10** | Las incursiones del hostigador son de 7 (`estilos_ia.json`): la defensa mandaba 5 y los perdía. En pampa, los aldeanos muertos en la base rival bajan de 324 a 123 en las mismas 15 partidas ([detalle](experimentos/hostigador_pampa.txt)) |
| **Vigías más cerca** (`reglas.json → ia_vigias.lejos`) | desde 12 → **9** casillas del centro | Más campamentos con puesto, que es lo que activa la defensa de arriba |
| **Disputa con el reloj corriendo** (`reglas.json → ia_disputa_sitios.fuerza_pct_cuenta`) | 200 → **120 %** de la vida de la guardia | Con el reloj de sitios del rival en marcha, la IA pedía **más** fuerza que sin reloj (200 contra 150 %) y se quedaba mirando: el hostigador ganaba 28 de sus 39 por sitios con un ejército el doble |

Nada de esto cambia cómo se juega un pueblo: Palmares sigue sin entrenar aldeanos, el inca sigue con la honda
más larga y la mit'a, Ayutthaya con sus elefantes caros (ahora también los que llegan del corral).

### Después: torneo de la IA normal (las mismas 180 partidas)

| Pueblo | Antes | **Después** | cerro · pampa · vados | Tabla del torneo (con puntos) |
|---|---|---|---|---|
| Ayutthaya | 41 % | **50 %** | 40 · 55 · 55 | 37 → 53 % |
| Etiopía | 56 % | **43 %** | 30 · 55 · 45 | 52 → 35 % |
| Guaraníes | 56 % | **46 %** | 65 · 45 · 30 | 63 → 60 % |
| Mapuches | 46 % | **51 %** | 40 · 55 · 60 | 50 → 45 % |
| Palmares | **30 %** | **46 %** | 55 · 45 · 40 | 38 → 57 % |
| Tawantinsuyu | **68 %** | **61 %** | 70 · 45 · 70 | 60 → 50 % |

| Hito | Antes | Después |
|---|---|---|
| Kraal real | 20 % (5/24) | **58 %** (14/24) |
| Fortaleza de la isla | 40 % (13/32) | **54 %** (19/35) |
| Mocambo de guerra | 16 % (3/18) | **44 %** (8/18) |

| Métrica (normal) | Antes | Después |
|---|---|---|
| IDE por plan · del diseño | 0,78 · 0,89 | 0,75 · 0,89 |
| Gana el de más ejército · el de más edad | 79 % · 94 % | 79 % · 93 % |
| **Remontadas** | 22 % (38/175) | **28 %** (50/180) |
| Edad II (mediana) | 6:20 | 5:47 (Palmares a las 5:13) |
| Opciones de hito bajo el 25 % | 1 | **0** |

[Informe completo](despues/normal/informe.md). Etiopía queda en el borde de la banda en la tabla del torneo
(35 %); en el registro, 43 %.

### Después: torneo de estilos (las mismas 135 partidas)

| Estilo | Antes | **Después** | cerro · pampa · vados |
|---|---|---|---|
| Hostigador | **86 %** | **64 %** | 66 · 66 · 60 |
| Control | 46 % | 55 % | 60 · 53 · 53 |
| Rush | 37 % | 51 % | 53 · 53 · 46 |
| Tortuga | 48 % | 46 % | 33 · 53 · 53 |
| Boom | 51 % | 42 % | 46 · 40 · 40 |
| Castillo rápido | **28 %** | 40 % | 40 · 33 · 46 |

| Pueblo | Antes | **Después** | Estilos ≥ 40 % (con ≥ 8 partidas) |
|---|---|---|---|
| Ayutthaya | **30 %** | 49 % | rush, hostigador, boom |
| Etiopía | 62 % | 43 % | rush, castillo, tortuga, hostigador |
| Guaraníes | 46 % | 46 % | rush, boom, hostigador |
| Mapuches (27) | **74 %** | 66 % | control |
| Palmares (24) | 41 % | 66 % | control |
| Tawantinsuyu (21) | 61 % | 42 % | — |

| Métrica (expertos) | Antes | Después | Meta del hito 2 |
|---|---|---|---|
| Hostigador | 86 % | **64 %** | ≤ 60 % |
| Ningún estilo arriba del 65 % | no (86) | **sí** (64) | sí |
| Gana el de más ejército máximo | 89 % (120/135) | 84 % (113/134) | ≤ 80 % |
| Gana el que mató más aldeanos | 84 % | 88 % | ≤ 80 % |
| Gana el de más edad | 95 % (77/81) | 99 % (71/72) | ≤ 85 % |
| Hostigador: aldeanos que mata · le matan | 42 · 10 | 31 · 20 | — |
| Remontadas | 23 % | 26 % | subir |
| Sitios como final | 67 % | 69 % | ≤ 45 % (hito 3) |
| IDE por plan · del diseño | 0,79 · 0,85 | 0,78 · 0,84 | +20 % (hito 3) |
| Edad II (mediana) | 6:05 | 5:35 | 4:18–4:40 |
| Kraal real · Wat Mahathat (gana cuando sale) | 41 % · 14 % | **77 %** · 11 % | — |
| Fortaleza de la isla · Puerto real | 15 % · 48 % | 38 % · 64 % | — |

[Informe completo](despues/expertos/informe.md). Mapuches y Palmares quedan en 66 % con 24–27 partidas
(un punto arriba de la banda que pide el hito 4, con la muestra chica de la rotación). **Lo que hay que
mirar:** el Kraal real pasó de flojo a fuerte entre expertos (77 %) y ahora el flojo es el **Wat Mahathat**
(11 %, ya era 14 %). Ayutthaya como pueblo quedó en 49 %: la elección pesa demasiado. Si el próximo torneo lo
confirma, el elefante del corral cada 120 s en lugar de 100.

## 3 · La revisión del panel

**V (veterano):** «Por primera vez en cinco etapas el hostigador baja del 65 %: 86 → 64. Y no porque lo
tocamos a él, sino porque los otros se defienden: la IA manda el doble de gente a los campamentos y, cuando
corre el reloj de los sitios, sale a buscarlos en vez de mirar. Sigue juntando 69 de ejército contra 40 y
ganando por sitios (27 de sus 29), así que el agujero de fondo sigue: las oleadas que se tiran contra una base
llena.»

**A (analista):** «La banda se cerró en los dos torneos: 43–61 con la IA normal, 42–66 entre expertos (antes
30–68 y 30–74). El castillo rápido sube de 28 a 40. Pero los predictores no se mueven: el de más edad gana 93 y
99 %, el de más ejército 79 y 84 %. Eso no se arregla con números de balance; es el hito 2 entero (que la edad
traiga opciones y no solo fuerza, N5, y las ventanas).»

**V:** «El Kraal ahora sí es un plan: el elefante llega aunque la economía no dé, que es justo lo que le pasaba
a la IA. Me preocupa el 77 %: con Ayutthaya en 49, el Wat quedó de adorno.»

**A:** «El ritmo es el dato nuevo y es feo: seis minutos sin contacto. La II barata lo arregla en el reloj pero
rompe a los guaraníes, porque la IA no sabe subir con criterio. Bien no aplicarla a ciegas.»

**Vara competitiva** (de 0 a 10, como `proceso/87`):

| Área | `proceso/87` | **Ahora** | Por qué |
|---|---|---|---|
| Diversidad de estrategias | 8 | **8** | IDE por plan 0,75–0,78 con 28–31 planes que ganan; pero la edad del ganador casi no varía (IDE de la edad 0,33–0,50) |
| Contadores y contrajuego | 5 | **6** | El hostigador baja a 64 % (primera vez bajo 65 en cinco etapas); los campamentos se defienden |
| Información y scouting | 6 | **6** | Sin cambios |
| Control del mapa | 7 | **7** | Los sitios se disputan con el reloj corriendo; igual cierran 69 % entre expertos |
| Techo de habilidad | 6 | **6** | Sin cambios de micro en esta etapa (la carga y el adarve de `proceso/97` ya estaban) |
| Ritmo y decisiones | 7 | **6** | Medido por primera vez con 315 partidas: la II a las 6:05–6:20 y la primera escaramuza a las 6:22, dos minutos tarde contra el AoE4 |
| Asimetría | 6 | **7** | Los seis pueblos entre 42 y 66 % en los dos torneos (antes 26–80 entre expertos); los hitos flojos dejaron de perder |
| Varianza | 6 | **7** | Remontadas 26–28 % (antes 19–25) |
| **Promedio** | **6,4** | **6,6** | Meta 7,5 (hito 4): la edad y el ejército siguen decidiendo, y el comienzo vacío |

**Pilares de `diseno/32`** (de 1 a 5; la auditoría daba 2,7):

| Pilar | Antes | Ahora | Lo medido acá |
|---|---|---|---|
| P1 Economía con disyuntivas | 3 | 3 | Sin cambios |
| P2 Funciones y contadores | 3 | 3 | El de más ejército gana 79–84 % (antes 89 % entre expertos): mejor, no alcanza |
| P3 Objetivos de mapa | 3 | 3 | Sitios 69 % de los finales entre expertos |
| P4 Pueblos que cambian el cómo | 4 | 4 | Banda 42–66 %; Ayutthaya, Etiopía y guaraníes con 3–4 estilos ≥ 40 %; mapuches y Palmares con uno, Tawantinsuyu con ninguno |
| P5 Hitos que fijan el plan | 4 | 4 | 0 opciones bajo el 25 % con la IA normal; entre expertos, Aqllawasi 0 de 17 y Parlamento 21 %; el Kraal arreglado, el Wat flojo |
| P6 Tempo y ventanas | 2 | 2 | El de más edad gana 93–99 %; el comienzo, 2 minutos lento (C-143) |
| P7 Defensa contra la agresión | 2 | **3** | Hostigador 86 → 64 %; aldeanos que mata 42 → 31 |
| P8 Remontadas | 2 | 2 | 26–28 % (antes 22–23 %); la edad sigue decidiendo |
| P9 Modos y victorias | 2 | 2 | Sin cambios |
| P10 Mapas | 2 | 2 | El hostigador gana en los tres mapas (60–66 %); la apertura del ganador es la misma en los tres |
| P11 Información | 3 | 3 | Sin cambios |
| P12 Micro | 3 | 3 | Sin cambios en esta etapa |
| P13 Momentos y relato | 2 | **3** | La capa del observador (`proceso/94`) ya muestra la barra comparada y el reloj grande de los sitios (captura abajo) |
| **Promedio** | **2,7** | **2,8** | |

**Hito 2 de `diseno/32`** (meta → ahora): hostigador ≤ 60 % → 64 % (casi); ningún estilo > 65 % → **sí**; el
de más ejército ≤ 80 % → 79 % normal, 84 % expertos; el que mató más aldeanos ≤ 80 % → 83–88 %; el de más edad
≤ 85 % → 93–99 %; vara de contrajuego ≥ 6 → **6**. Dos de seis, uno casi.

## 4 · Los testers

Cuatro partidas en ventana (IA contra IA a ×8 con la capa del observador, capturas cada pocos minutos), la
pantalla de elección de pueblo, el autotest con ventana de Palmares en pampa y la lectura de las fichas y los
consejos.

| | |
|---|---|
| ![Palmares a las 10:00](img/palmares-10min.jpg) Palmares contra Tawantinsuyu en Pampa (semilla 901), **antes** del cambio: 19 personas contra 37, 1120 de alimento parado | ![Palmares a las 15:00](img/palmares-15min.jpg) La misma, a las 15:00: 30 contra 42, «Sin producción» |
| ![Ayutthaya con el corral](img/ayutthaya-kraal-19min.jpg) Ayutthaya contra mapuches en Río con vados, **después**: «Elefantes 4» arriba y un elefante en la base | ![Cerro](img/tawantinsuyu-cerro-18min.jpg) Tawantinsuyu contra Etiopía en el Cerro: el reloj grande «Sitios sagrados · Azul los tiene todos 8:44» |
| ![Ficha de Palmares](img/ficha-palmares.jpg) La ficha de Palmares (antes de sumarle los números de la fama) | ![Autotest](img/autotest-palmares-pampa.jpg) Autotest con ventana, Palmares en pampa: **OK** (262 de 262) |

**T (veterano):**
- «Los primeros seis minutos no pasa nada; en la pampa, que pregunta "¿atacás temprano?", tampoco.» → C-143.
- «El hostigador junta setenta soldados y no los usa: así no se acosa, se tortuga con caballos.» → abajo, lo que queda.
- **Error encontrado:** al guardar y cargar una partida en los mapas nuevos sin elegir bioma, la partida
  rearmada **no llega al mismo estado** (el autotest falla en «guardar en el tick 19 … y cargar llega al mismo
  hash», con Palmares y con Etiopía en pampa; en el cerro de `proceso/92` pasaba porque se elegía el bioma). Causa:
  el «al azar» del bioma sale de la semilla y gasta un número del azar; el guardado lo anotaba como elegido y la
  partida rearmada se lo salteaba. Lo arreglamos acá (el bioma solo se anota si se eligió, también en la
  revancha) y en paralelo lo arregló `proceso/102` (`Guardado.meta_escaramuza`, guardado v3, con
  `tests/guardado.gd` ampliado). Al juntar con `main` **quedó la versión de `proceso/102`** y la nuestra se
  descartó; `guardado` y `test_determinism` se repitieron después de juntar.

**N (jugador nuevo):**
- «Con Palmares tenía la comida en mil y no sabía qué hacer: la ficha dice que la fama la dan el centro, los
  mocambos y las casas, pero no cuánto.» → **Arreglado**: la ficha dice cuánto da cada uno (con los números de
  los datos: 30, 15 y 2 por minuto).
- «En la barra del observador Palmares dice "Sin producción" aunque le llega gente.» → queda (abajo).
- «Los íconos rosas de pelea se amontonan sobre las granjas y no sé qué son.» → queda.
- **Arreglo de la prueba de íconos:** el ariete y la Ingeniería de asedio (de `proceso/97`) compartían el ícono
  en el taller de Ayutthaya; la mejora pasa a `ariete+madera` («arma el ariete con madera»). `tests/iconos.gd` OK.

**H (jugador de historia):**
- «Que el corral real traiga elefantes domados es más fiel que un descuento: el *phaniat* era la captura y la
  doma de elefantes salvajes para el rey (La Loubère, 1691; Baker y Pasuk, 2017 [verificar el pasaje]).»
- «La honda inca más corta que antes sigue más larga que la común: la *warak'a* sigue siendo su arma.»
- «La ficha de Palmares nombra la fama, la acogida y la liberación: se entiende que la gente llega, no se
  fabrica.»

**Lo que queda (no barato):**
1. El hostigador: que las oleadas de los otros estilos miren el ejército rival antes de salir (hoy se tiran
   contra una base con 70) y que el hostigador gaste lo que junta. Es IA (código), no datos.
2. «Gana el de más edad» 93–99 % y «el de más ejército» 79–84 %: lo que pide el hito 2 de `diseno/32` sigue lejos.
   El Kraal real fuerte (77 %) y el Wat Mahathat flojo (11 %) entre expertos: mirar en el próximo torneo.
3. El ritmo temprano (C-143).
4. «Sin producción» para Palmares en la barra del observador: mostrar la acogida como cola.
5. Los íconos de pelea amontonados sobre la base, sin leyenda.
6. `tests/equidad.gd`, `tests/sitios.gd` y `tests/mapas_validos.gd` pasan de 8 GB de memoria y el núcleo los
   mata (generan cientos de mapas; lo de esta etapa no toca el generador). No se corrieron sin tope por la regla
   de RAM: hay que mirar si el generador suelta la memoria entre mapa y mapa.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **827098674** (igual) ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 5,18 ms por tick, peor 68,8 (con el torneo de estilos corriendo al lado) ([salida](pruebas/bench.txt)) |
| `tests/movimiento_qol.gd --estricto` | **MOVIMIENTO: OK**; vaivén del choque frontal **16,45** (tope 20) ([salida](pruebas/movimiento_qol.txt)) |
| `tests/civ_smoke.gd`, `tests/campaign_smoke.gd` | sin errores |
| `tests/salud_ia.gd` (semilla 901) | Palmares sube a la II a las **6:04 en pampa y 6:06 en vados** (al empezar la etapa, 7:27 y 7:26; en `proceso/92`, nunca) y a las 5:18 en el mapa de fábrica. Ayutthaya en pampa pasa de 7:42 a 9:15 en esta semilla (en el torneo, 6:52 de media). Los avisos son los de siempre (mercado, ejército del minuto 12) ([pampa](pruebas/salud_pampa_despues.txt), [vados](pruebas/salud_vados_despues.txt), [de fábrica](pruebas/salud_ia.txt), [antes en pampa](pruebas/salud_pampa_antes.txt), [antes en vados](pruebas/salud_vados_antes.txt)) |
| La batería entera, sin ventana (menos `galeria_grilla` y `torneo`) | 50 pruebas: **46 pasan** (`iconos` después del arreglo del ícono; `equipos` con más tiempo, 1466 s, con el torneo al lado: **EQUIPOS: OK**); `mundo_capturas` saca capturas y sin ventana no tiene imagen (5 `save_png` sobre nada, lo esperado); `equidad`, `sitios` y `mapas_validos` se quedan sin memoria con tope de 8 GB (ver «Lo que queda») ([resumen](pruebas/suite_resumen.txt), [repetidas](pruebas/repetidas.txt)) |
| Autotest con ventana, `--civ=palmares --terreno=pampa` | **AUTOTEST: OK** (262 de 262) después del arreglo del bioma; antes, 1 falla real (no del entorno) ([salida](pruebas/autotest_palmares_pampa.txt), [antes](pruebas/autotest_antes_del_arreglo.txt)) |
| Después de juntar con `main` (`proceso/100`–`102`) | `tests/guardado.gd`: **GUARDADO: OK** ([salida](pruebas/guardado_tras_juntar.txt)); `tests/test_determinism.gd`: **OK**, hash **827098674** |
| Torneos | arriba |

## Tropiezos

- **El torneo de estilos a 45 minutos es lento:** 60 partidas por mapa iban a tardar 2 horas y media cada mapa
  con el resto de la máquina ocupada. Se cortó a las 13 partidas y se hizo con `--por=3` (45 por mapa).
- **Los datos se leen en cada partida:** cada `Sim.new` carga `data/` del disco, así que tocar los JSON con un
  torneo corriendo lo contamina. Las pruebas de balance se hicieron en una copia sin arte (`.cache/exp`, con
  `.gdignore` en `.cache/` para que Godot no la vea) y los arreglos de texto con el torneo andando, con
  escritura atómica.
- **Con 15 partidas por pueblo, el ruido tapa todo:** el mismo dato (solo 30 s menos de obra) movió a
  Tawantinsuyu de 66 a 86 %. Las decisiones se tomaron con 90 partidas o más.
- **Más fama no es más gente:** el centro con 30 por minuto no cambió nada en 15 minutos (son 90 de fama, 2,6
  personas); lo que mueve es el precio de cada persona.
- **El descuento del Kraal no movía nada** porque la IA no hacía elefantes: hubo que mirar una partida por
  dentro (cuántos de cada tipo cada 2 minutos) antes de tocar otro número.
- **La traba de Palmares de `proceso/92` ya no estaba:** con la semilla 901 sube a la II a las 7:26 en pampa y
  vados desde `proceso/97`.
- **El autotest falló en una sola casilla, dos veces seguidas:** no era el entorno (no fallaban muchas a la
  vez); con Etiopía en pampa fallaba igual, y en llano no: era el bioma al azar.
- Tres pruebas de mapas se quedan sin memoria aun con 8 GB (ver arriba).

## Archivos

- `data/civs/ayutthaya.json` (Kraal real con `genera`, Fortaleza de la isla), `data/civs/palmares.json`
  (acogida, fama del centro y la ficha con los números), `data/civs/tawantinsuyu.json` (honda, mit'a de la II),
  `data/reglas.json` (`ia_campamentos`, `ia_vigias.lejos`, `ia_disputa_sitios.fuerza_pct_cuenta`),
  `data/tecnologias.json` (ícono de la Ingeniería de asedio).
- `src/game/main.gd`: sin cambios propios al final (el arreglo del guardado con bioma al azar quedó el de
  `proceso/102`).
- `docs/04-decisiones.md` (D-039), `proceso/CONSULTAS.md` (C-143), `docs/09-estado.md`, `proceso/README.md`.
- Esta carpeta: `linea_base/`, `despues/`, `experimentos/`, `pruebas/`, `img/`.

## Commits

- Proceso 99: hito de la diversidad (línea de base, balance por datos, panel, testers).

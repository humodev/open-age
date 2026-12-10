# Después: torneo de la IA normal

Partidas: **180** (torneo 180) · terrenos: cerro 60, pampa 60, vados 60 · decididas: 180

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.75** (28 ganadores en 38 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.89** (50 de 60) | más alto es mejor |
| Gana el de más ejército máximo | 79 % (142/179) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 93 % (127/137) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 28 % (50/180) | subir de 19–25 % |
| Final más común | 82 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 30:00 (30:00–30:00) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.206 · opciones < 25 %: 0 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 1 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 5:47 (5:19–6:43) | 360 de 360 | 4:18–4:40 |
| Edad III | 16:33 (14:40–18:39) | 324 de 360 | 8:40–17:00 |
| Edad IV | 24:39 (22:45–26:50) | 150 de 360 | 13:00–33:00 |
| Primera escaramuza | 6:22 (3:30–6:43) | 180 de 180 | 1:20–4:50 |
| Primera pelea grande | 11:54 (9:16–15:19) | 177 de 180 | 12:00–25:00 |
| Pelea que decide | 21:59 (17:32–25:34) | 180 de 180 | 25:00–35:00 |
| Duración | 30:00 (30:00–30:00) | 180 de 180 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| reloj | 82 % (148/180) |
| sitios | 10 % (18/180) |
| conquista | 7 % (12/180) |
| rendicion | 1 % (2/180) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 79 % (142/179) |
| mas edad al final | 93 % (127/137) |
| mas aldeanos muertos | 81 % (141/175) |
| mas sitios | 81 % (145/179) |
| mas aldeanos max | 52 % (80/155) |
| mas expansiones | 50 % (62/125) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.72 | estandar 211, rush 99, boom 49, castillo 1 | estandar 96, rush 59, boom 24, castillo 1 |
| edad | 0.33 | III 260, II 96, IV 3, I 1 | III 157, II 19, IV 3, I 1 |
| mezcla | 0.70 | distancia 149, choque+distancia 115, distancia+montado 52, distancia+linea 16, choque 11, choque+linea 8, montado 8, linea 1 | distancia 68, choque+distancia 65, distancia+montado 21, distancia+linea 9, choque 8, montado 5, choque+linea 4 |

Los planes que más ganan: `estandar/III/distancia` 34, `estandar/III/choque+distancia` 25, `rush/III/choque+distancia` 21, `estandar/III/distancia+montado` 16, `rush/III/distancia` 14, `boom/III/choque+distancia` 10, `boom/III/distancia` 8, `estandar/III/choque` 6

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 7 / 10 | ia_normal | `rush/III/choque+distancia` 10/10, `estandar/III/choque+distancia` 6/14, `estandar/III/choque` 6/8 |
| etiopia | 5 / 8 | ia_normal | `estandar/III/distancia+montado` 16/36, `rush/III/distancia+montado` 4/7, `estandar/III/montado` 3/4 |
| guaranies | 5 / 5 | ia_normal | `estandar/III/distancia` 18/38, `estandar/III/choque+distancia` 7/10, `rush/III/choque+distancia` 1/1 |
| mapuches | 13 / 21 | ia_normal | `estandar/III/choque+distancia` 8/11, `boom/III/choque+distancia` 7/12, `rush/III/choque+distancia` 3/5 |
| palmares | 8 / 9 | ia_normal | `rush/III/distancia` 9/16, `rush/II/distancia` 5/18, `estandar/III/distancia` 5/9 |
| tawantinsuyu | 8 / 12 | ia_normal | `estandar/III/distancia` 11/15, `boom/III/distancia` 7/14, `estandar/III/choque+distancia` 4/4 |

**Apertura del ganador por terreno:** cerro: estandar 32, rush 20, boom 7, castillo 1 · pampa: estandar 34, rush 19, boom 7 · vados: estandar 30, rush 20, boom 10

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 60 % (36/60) | kraal_real | 40 % (24/60) |
| ayutthaya | III | puerto_real | 38 % (21/56) | fortaleza_rio | 62 % (35/56) |
| ayutthaya | IV | junco_tributo | 33 % (8/24) | guardia_extranjera | 67 % (16/24) |
| etiopia | II | iglesia | 45 % (27/60) | remonta | 55 % (33/60) |
| etiopia | III | monasterio | 36 % (20/55) | amba | 64 % (35/55) |
| etiopia | IV | gondar | 50 % (6/12) | alianza | 50 % (6/12) |
| guaranies | II | karai_palabra | 55 % (33/60) | aty_guasu | 45 % (27/60) |
| guaranies | III | mision | 66 % (35/53) | monte | 34 % (18/53) |
| guaranies | IV | tava | 50 % (19/38) | yvy_marane | 50 % (19/38) |
| mapuches | II | rewe_malon | 50 % (30/60) | rewe_lonko | 50 % (30/60) |
| mapuches | III | rewe_caballeria | 44 % (22/50) | rewe_monte | 56 % (28/50) |
| mapuches | IV | parlamento | 64 % (14/22) | weichan | 36 % (8/22) |
| palmares | II | quilombo_central | 70 % (42/60) | mocambo_guerra | 30 % (18/60) |
| palmares | III | cerca_real | 65 % (35/54) | ferraria | 35 % (19/54) |
| palmares | IV | pacto_cucau | 27 % (8/30) | guerra_zumbi | 73 % (22/30) |
| tawantinsuyu | II | ushnu | 55 % (33/60) | pukara_mayor | 45 % (27/60) |
| tawantinsuyu | III | qorikancha | 43 % (24/56) | kallanka_real | 57 % (32/56) |
| tawantinsuyu | IV | aqllawasi | 33 % (8/24) | vilcabamba | 67 % (16/24) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 30.9 · por tipo: escaramuza 2828, incursion 96, pelea 1810, pelea_grande 820
- Dónde (sin escaramuzas): base_j0 562, base_j1 607, medio 1557
- Incursiones por jugador: 0.27 · aldeanos muertos en ellas por jugador: 2.4
- Expansiones (centros nuevos) por jugador: 0.66
- Maravillas: 38 empezadas, 0 terminadas

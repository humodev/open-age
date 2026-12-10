# Línea de base: torneo de la IA normal

Partidas: **180** (torneo 180) · terrenos: cerro 60, pampa 60, vados 60 · decididas: 180

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.78** (30 ganadores en 38 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.89** (56 de 65) | más alto es mejor |
| Gana el de más ejército máximo | 79 % (141/179) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 94 % (119/127) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 22 % (38/175) | subir de 19–25 % |
| Final más común | 76 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 30:00 (30:00–30:00) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.192 · opciones < 25 %: 1 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 1 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 6:20 (5:37–7:00) | 360 de 360 | 4:18–4:40 |
| Edad III | 16:23 (14:42–18:26) | 306 de 360 | 8:40–17:00 |
| Edad IV | 24:50 (22:42–26:39) | 131 de 360 | 13:00–33:00 |
| Primera escaramuza | 6:22 (4:30–6:43) | 180 de 180 | 1:20–4:50 |
| Primera pelea grande | 13:10 (10:22–15:46) | 177 de 180 | 12:00–25:00 |
| Pelea que decide | 21:21 (15:59–25:05) | 180 de 180 | 25:00–35:00 |
| Duración | 30:00 (30:00–30:00) | 180 de 180 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| reloj | 76 % (136/180) |
| sitios | 10 % (18/180) |
| conquista | 9 % (16/180) |
| rendicion | 6 % (10/180) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 79 % (141/179) |
| mas edad al final | 94 % (119/127) |
| mas aldeanos muertos | 83 % (143/172) |
| mas sitios | 82 % (146/179) |
| mas aldeanos max | 54 % (85/158) |
| mas expansiones | 60 % (75/126) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.73 | estandar 211, rush 92, boom 53, castillo 4 | estandar 105, rush 46, boom 26, castillo 3 |
| edad | 0.37 | III 247, II 110, IV 3 | III 159, II 18, IV 3 |
| mezcla | 0.77 | distancia 146, choque+distancia 99, distancia+montado 47, distancia+linea 25, choque+linea 18, choque 12, montado 12, choque+montado 1 | distancia 69, choque+distancia 49, distancia+montado 25, distancia+linea 13, choque+linea 12, montado 8, choque 3, choque+montado 1 |

Los planes que más ganan: `estandar/III/distancia` 36, `estandar/III/distancia+montado` 22, `estandar/III/choque+distancia` 16, `rush/III/choque+distancia` 15, `rush/III/distancia` 14, `boom/III/distancia` 8, `estandar/III/choque+linea` 7, `boom/III/choque+distancia` 7

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 10 / 13 | ia_normal | `rush/III/choque+distancia` 8/8, `rush/III/distancia+linea` 3/3, `estandar/III/choque+distancia` 3/9 |
| etiopia | 6 / 9 | ia_normal | `estandar/III/distancia+montado` 22/37, `estandar/III/montado` 6/8, `rush/III/distancia+montado` 3/7 |
| guaranies | 6 / 6 | ia_normal | `estandar/III/distancia` 21/34, `estandar/III/choque+distancia` 5/10, `estandar/III/distancia+linea` 3/3 |
| mapuches | 11 / 18 | ia_normal | `estandar/III/choque+linea` 5/7, `boom/III/choque+linea` 4/4, `boom/III/choque+distancia` 3/8 |
| palmares | 7 / 9 | — | `rush/II/distancia` 4/20, `rush/III/distancia` 4/8, `rush/III/choque+distancia` 3/3 |
| tawantinsuyu | 9 / 12 | ia_normal | `estandar/III/distancia` 12/15, `boom/III/distancia` 8/11, `rush/III/distancia` 8/10 |

**Apertura del ganador por terreno:** cerro: estandar 34, rush 16, boom 9, castillo 1 · pampa: estandar 34, rush 16, boom 9, castillo 1 · vados: estandar 37, rush 14, boom 8, castillo 1

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 60 % (36/60) | kraal_real | 40 % (24/60) |
| ayutthaya | III | puerto_real | 37 % (19/51) | fortaleza_rio | 63 % (32/51) |
| ayutthaya | IV | junco_tributo | 37 % (7/19) | guardia_extranjera | 63 % (12/19) |
| etiopia | II | iglesia | 45 % (27/60) | remonta | 55 % (33/60) |
| etiopia | III | monasterio | 39 % (22/56) | amba | 61 % (34/56) |
| etiopia | IV | gondar | 60 % (6/10) | alianza | 40 % (4/10) |
| guaranies | II | karai_palabra | 55 % (33/60) | aty_guasu | 45 % (27/60) |
| guaranies | III | mision | 63 % (34/54) | monte | 37 % (20/54) |
| guaranies | IV | tava | 48 % (16/33) | yvy_marane | 52 % (17/33) |
| mapuches | II | rewe_malon | 50 % (30/60) | rewe_lonko | 50 % (30/60) |
| mapuches | III | rewe_caballeria | 49 % (25/51) | rewe_monte | 51 % (26/51) |
| mapuches | IV | parlamento | 59 % (13/22) | weichan | 41 % (9/22) |
| palmares | II | quilombo_central | 70 % (42/60) | mocambo_guerra | 30 % (18/60) |
| palmares | III | cerca_real | 41 % (15/37) | ferraria | 59 % (22/37) |
| palmares | IV | pacto_cucau | 21 % (4/19) | guerra_zumbi | 79 % (15/19) |
| tawantinsuyu | II | ushnu | 55 % (33/60) | pukara_mayor | 45 % (27/60) |
| tawantinsuyu | III | qorikancha | 39 % (22/57) | kallanka_real | 61 % (35/57) |
| tawantinsuyu | IV | aqllawasi | 43 % (12/28) | vilcabamba | 57 % (16/28) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 29.7 · por tipo: escaramuza 2771, incursion 72, pelea 1759, pelea_grande 741
- Dónde (sin escaramuzas): base_j0 494, base_j1 547, medio 1531
- Incursiones por jugador: 0.2 · aldeanos muertos en ellas por jugador: 1.6
- Expansiones (centros nuevos) por jugador: 0.64
- Maravillas: 26 empezadas, 0 terminadas

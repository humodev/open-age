# Después, expertos (proceso/117, --por=2)

Partidas: **90** (torneo_estilos 90) · terrenos: cerro 30, pampa 30, vados 30 · decididas: 90

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.77** (26 ganadores en 40 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.85** (59 de 102) | más alto es mejor |
| Gana el de más ejército máximo | 85 % (76/89) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 94 % (48/51) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 36 % (32/89) | subir de 19–25 % |
| Final más común | 59 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 36:47 (28:59–45:00) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.367 · opciones < 25 %: 4 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 2 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 5:17 (4:59–7:20) | 179 de 180 | 4:18–4:40 |
| Edad III | 15:36 (13:37–17:36) | 171 de 180 | 8:40–17:00 |
| Edad IV | 25:17 (22:25–27:09) | 113 de 180 | 13:00–33:00 |
| Primera escaramuza | 4:39 (3:48–5:43) | 90 de 90 | 1:20–4:50 |
| Primera pelea grande | 16:33 (12:55–19:18) | 89 de 90 | 12:00–25:00 |
| Pelea que decide | 25:44 (21:35–31:32) | 90 de 90 | 25:00–35:00 |
| Duración | 36:47 (28:59–45:00) | 90 de 90 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| sitios | 59 % (53/90) |
| reloj | 30 % (27/90) |
| conquista | 7 % (6/90) |
| maravilla | 4 % (4/90) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 85 % (76/89) |
| mas edad al final | 94 % (48/51) |
| mas aldeanos muertos | 89 % (79/89) |
| mas sitios | 92 % (82/89) |
| mas aldeanos max | 58 % (49/85) |
| mas expansiones | 49 % (38/77) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.87 | estandar 90, tortuga 43, castillo 27, rush 11, boom 9 | estandar 39, tortuga 20, castillo 18, rush 7, boom 6 |
| edad | 0.31 | III 145, II 25, IV 9, I 1 | III 80, II 5, IV 5 |
| mezcla | 0.76 | distancia 47, choque+distancia 41, montado 31, distancia+montado 26, distancia+linea 11, choque 10, choque+linea 9, linea 2, choque+montado 2, linea+montado 1 | distancia 26, choque+distancia 22, montado 21, distancia+montado 7, choque+linea 5, choque 4, distancia+linea 3, linea 1, linea+montado 1 |

Los planes que más ganan: `estandar/III/distancia` 13, `tortuga/III/montado` 12, `castillo/III/choque+distancia` 9, `estandar/III/choque+distancia` 9, `boom/III/distancia` 6, `castillo/III/montado` 5, `estandar/III/montado` 4, `tortuga/III/distancia+montado` 4

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 14 / 23 | rush, boom, fast_castle | `estandar/III/choque+distancia` 7/12, `castillo/III/choque+linea` 3/3, `rush/III/choque` 2/5 |
| etiopia | 6 / 11 | fast_castle, tortuga | `tortuga/III/montado` 12/17, `castillo/III/montado` 5/5, `estandar/III/montado` 4/7 |
| guaranies | 2 / 3 | — | `estandar/III/distancia` 10/14, `estandar/IV/distancia` 3/3 |
| mapuches | 4 / 8 | control | `castillo/III/choque+distancia` 4/5, `estandar/III/choque+distancia` 2/6, `estandar/III/distancia` 1/2 |
| palmares | 5 / 5 | — | `castillo/III/choque+distancia` 3/3, `estandar/III/distancia` 2/6, `rush/II/distancia` 2/2 |
| tawantinsuyu | 1 / 3 | — | `boom/III/distancia` 6/8 |

**Apertura del ganador por terreno:** cerro: estandar 14, tortuga 7, castillo 5, rush 2, boom 2 · pampa: estandar 13, tortuga 7, castillo 5, rush 3, boom 2 · vados: estandar 12, castillo 8, tortuga 6, rush 2, boom 2

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 37 % (21/57) | kraal_real | 63 % (36/57) |
| ayutthaya | III | puerto_real | 37 % (20/54) | fortaleza_rio | 63 % (34/54) |
| ayutthaya | IV | junco_tributo | 35 % (13/37) | guardia_extranjera | 65 % (24/37) |
| etiopia | II | iglesia | 43 % (26/60) | remonta | 57 % (34/60) |
| etiopia | III | monasterio | 50 % (29/58) | amba | 50 % (29/58) |
| etiopia | IV | gondar | 38 % (11/29) | alianza | 62 % (18/29) |
| guaranies | II | karai_palabra | 50 % (9/18) | aty_guasu | 50 % (9/18) |
| guaranies | III | mision | 67 % (12/18) | monte | 33 % (6/18) |
| guaranies | IV | tava | 31 % (5/16) | yvy_marane | 69 % (11/16) |
| mapuches | II | rewe_malon | 71 % (12/17) | rewe_lonko | 29 % (5/17) |
| mapuches | III | rewe_caballeria | 12 % (2/16) | rewe_monte | 88 % (14/16) |
| mapuches | IV | parlamento | 20 % (2/10) | weichan | 80 % (8/10) |
| palmares | II | quilombo_central | 80 % (12/15) | mocambo_guerra | 20 % (3/15) |
| palmares | III | cerca_real | 62 % (8/13) | ferraria | 38 % (5/13) |
| palmares | IV | pacto_cucau | 44 % (4/9) | guerra_zumbi | 56 % (5/9) |
| tawantinsuyu | II | ushnu | 75 % (9/12) | pukara_mayor | 25 % (3/12) |
| tawantinsuyu | III | qorikancha | 25 % (3/12) | kallanka_real | 75 % (9/12) |
| tawantinsuyu | IV | aqllawasi | 0 % (0/12) | vilcabamba | 100 % (12/12) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 50.6 · por tipo: escaramuza 2462, incursion 210, pelea 1185, pelea_grande 693
- Dónde (sin escaramuzas): base_j0 328, base_j1 227, medio 1533
- Incursiones por jugador: 1.17 · aldeanos muertos en ellas por jugador: 12.2
- Expansiones (centros nuevos) por jugador: 2.58
- Maravillas: 65 empezadas, 42 terminadas

# Después: torneo de estilos (expertos)

Partidas: **135** (torneo_estilos 135) · terrenos: cerro 45, pampa 45, vados 45 · decididas: 135

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.78** (31 ganadores en 48 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.84** (71 de 130) | más alto es mejor |
| Gana el de más ejército máximo | 84 % (113/134) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 99 % (71/72) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 26 % (35/135) | subir de 19–25 % |
| Final más común | 69 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 36:18 (27:37–43:46) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.302 · opciones < 25 %: 2 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 2 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 5:35 (4:59–7:12) | 269 de 270 | 4:18–4:40 |
| Edad III | 15:56 (13:11–17:44) | 250 de 270 | 8:40–17:00 |
| Edad IV | 24:58 (22:30–27:19) | 178 de 270 | 13:00–33:00 |
| Primera escaramuza | 6:24 (4:45–7:28) | 135 de 135 | 1:20–4:50 |
| Primera pelea grande | 16:06 (12:42–19:12) | 133 de 135 | 12:00–25:00 |
| Pelea que decide | 26:53 (21:46–33:06) | 133 de 135 | 25:00–35:00 |
| Duración | 36:18 (27:37–43:46) | 135 de 135 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| sitios | 69 % (93/135) |
| reloj | 20 % (27/135) |
| conquista | 11 % (15/135) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 84 % (113/134) |
| mas edad al final | 99 % (71/72) |
| mas aldeanos muertos | 88 % (115/131) |
| mas sitios | 90 % (121/135) |
| mas aldeanos max | 64 % (83/129) |
| mas expansiones | 58 % (66/113) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.83 | estandar 140, castillo 46, boom 44, rush 24, tortuga 16 | estandar 66, boom 26, castillo 20, rush 18, tortuga 5 |
| edad | 0.46 | III 194, II 55, IV 20, I 1 | III 108, IV 17, II 10 |
| mezcla | 0.80 | distancia 111, choque+distancia 54, montado 38, distancia+montado 27, choque+linea 15, distancia+linea 14, choque 10, linea 1 | distancia 47, choque+distancia 35, montado 19, choque+linea 12, distancia+montado 10, choque 10, distancia+linea 2 |

Los planes que más ganan: `estandar/III/distancia` 26, `estandar/III/choque+distancia` 10, `estandar/III/choque` 8, `castillo/III/choque+distancia` 8, `castillo/III/choque+linea` 7, `boom/IV/choque+distancia` 7, `rush/III/choque+distancia` 7, `estandar/II/distancia` 7

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 8 / 16 | rush, hostigador, boom | `estandar/III/choque` 8/8, `castillo/III/choque+linea` 5/8, `castillo/III/choque+distancia` 5/9 |
| etiopia | 10 / 17 | rush, fast_castle, tortuga, hostigador | `boom/III/montado` 6/9, `estandar/III/distancia+montado` 5/8, `estandar/III/montado` 4/11 |
| guaranies | 5 / 7 | rush, boom, hostigador | `estandar/III/distancia` 24/47, `estandar/II/distancia` 4/14, `rush/II/distancia` 2/2 |
| mapuches | 8 / 12 | control | `boom/IV/choque+distancia` 7/7, `estandar/III/choque+distancia` 3/3, `rush/III/choque+distancia` 2/2 |
| palmares | 7 / 8 | control | `estandar/III/choque+distancia` 3/3, `estandar/II/distancia` 3/5, `estandar/IV/distancia` 3/3 |
| tawantinsuyu | 3 / 8 | — | `boom/III/distancia` 4/7, `boom/IV/distancia` 4/5, `boom/III/distancia+linea` 1/1 |

**Apertura del ganador por terreno:** cerro: estandar 25, boom 7, castillo 6, rush 5, tortuga 2 · pampa: estandar 20, boom 10, rush 7, castillo 7, tortuga 1 · vados: estandar 21, boom 9, castillo 7, rush 6, tortuga 2

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 43 % (27/63) | kraal_real | 57 % (36/63) |
| ayutthaya | III | puerto_real | 45 % (28/62) | fortaleza_rio | 55 % (34/62) |
| ayutthaya | IV | junco_tributo | 36 % (17/47) | guardia_extranjera | 64 % (30/47) |
| etiopia | II | iglesia | 41 % (27/66) | remonta | 59 % (39/66) |
| etiopia | III | monasterio | 41 % (24/59) | amba | 59 % (35/59) |
| etiopia | IV | gondar | 38 % (11/29) | alianza | 62 % (18/29) |
| guaranies | II | karai_palabra | 56 % (38/68) | aty_guasu | 44 % (30/68) |
| guaranies | III | mision | 56 % (35/63) | monte | 44 % (28/63) |
| guaranies | IV | tava | 31 % (14/45) | yvy_marane | 69 % (31/45) |
| mapuches | II | rewe_malon | 56 % (15/27) | rewe_lonko | 44 % (12/27) |
| mapuches | III | rewe_caballeria | 32 % (7/22) | rewe_monte | 68 % (15/22) |
| mapuches | IV | parlamento | 21 % (4/19) | weichan | 79 % (15/19) |
| palmares | II | quilombo_central | 62 % (15/24) | mocambo_guerra | 38 % (9/24) |
| palmares | III | cerca_real | 61 % (14/23) | ferraria | 39 % (9/23) |
| palmares | IV | pacto_cucau | 33 % (7/21) | guerra_zumbi | 67 % (14/21) |
| tawantinsuyu | II | ushnu | 71 % (15/21) | pukara_mayor | 29 % (6/21) |
| tawantinsuyu | III | qorikancha | 29 % (6/21) | kallanka_real | 71 % (15/21) |
| tawantinsuyu | IV | aqllawasi | 0 % (0/17) | vilcabamba | 100 % (17/17) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 43.5 · por tipo: escaramuza 3011, incursion 220, pelea 1587, pelea_grande 1053
- Dónde (sin escaramuzas): base_j0 482, base_j1 369, medio 2009
- Incursiones por jugador: 0.81 · aldeanos muertos en ellas por jugador: 9.0
- Expansiones (centros nuevos) por jugador: 2.12
- Maravillas: 97 empezadas, 60 terminadas

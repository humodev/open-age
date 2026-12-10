# Línea de base: torneo de estilos (expertos)

Partidas: **135** (torneo_estilos 135) · terrenos: cerro 45, pampa 45, vados 45 · decididas: 135

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.79** (30 ganadores en 42 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.85** (73 de 129) | más alto es mejor |
| Gana el de más ejército máximo | 89 % (120/135) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 95 % (77/81) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 23 % (31/134) | subir de 19–25 % |
| Final más común | 67 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 36:42 (28:19–42:56) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.279 · opciones < 25 %: 2 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 2 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 6:05 (5:01–7:48) | 270 de 270 | 4:18–4:40 |
| Edad III | 16:00 (13:43–18:06) | 248 de 270 | 8:40–17:00 |
| Edad IV | 24:59 (22:52–27:32) | 173 de 270 | 13:00–33:00 |
| Primera escaramuza | 6:24 (4:33–7:32) | 135 de 135 | 1:20–4:50 |
| Primera pelea grande | 16:27 (11:30–18:41) | 135 de 135 | 12:00–25:00 |
| Pelea que decide | 27:31 (23:13–34:19) | 135 de 135 | 25:00–35:00 |
| Duración | 36:42 (28:19–42:56) | 135 de 135 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| sitios | 67 % (90/135) |
| reloj | 22 % (30/135) |
| conquista | 8 % (11/135) |
| rendicion | 3 % (4/135) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 89 % (120/135) |
| mas edad al final | 95 % (77/81) |
| mas aldeanos muertos | 84 % (108/128) |
| mas sitios | 90 % (121/135) |
| mas aldeanos max | 74 % (96/129) |
| mas expansiones | 72 % (81/113) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.79 | estandar 139, castillo 45, boom 42, tortuga 24, rush 20 | estandar 75, boom 26, tortuga 12, castillo 12, rush 10 |
| edad | 0.50 | III 204, II 52, IV 13, I 1 | III 106, II 16, IV 12, I 1 |
| mezcla | 0.77 | distancia 118, choque+distancia 53, montado 35, distancia+montado 28, distancia+linea 20, choque+linea 12, choque 3, choque+montado 1 | distancia 53, choque+distancia 27, montado 25, distancia+montado 15, choque+linea 9, distancia+linea 3, choque 2, choque+montado 1 |

Los planes que más ganan: `estandar/III/distancia` 26, `estandar/III/choque+distancia` 12, `estandar/II/distancia` 12, `estandar/III/distancia+montado` 8, `boom/III/distancia` 8, `estandar/III/montado` 7, `tortuga/III/montado` 6, `tortuga/III/distancia+montado` 6

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 8 / 15 | hostigador | `estandar/III/choque+distancia` 6/11, `rush/III/choque+linea` 3/3, `estandar/III/distancia+linea` 2/4 |
| etiopia | 10 / 17 | rush, boom, fast_castle, tortuga, hostigador | `estandar/III/distancia+montado` 8/10, `estandar/III/montado` 7/8, `tortuga/III/montado` 6/11 |
| guaranies | 4 / 7 | rush, boom, hostigador | `estandar/III/distancia` 18/38, `estandar/II/distancia` 9/19, `estandar/III/choque+distancia` 3/4 |
| mapuches | 11 / 12 | control | `boom/III/choque+distancia` 4/7, `castillo/III/choque+distancia` 3/3, `boom/IV/choque+distancia` 3/3 |
| palmares | 6 / 6 | — | `estandar/II/distancia` 3/14, `estandar/III/distancia` 3/4, `rush/II/distancia` 1/3 |
| tawantinsuyu | 4 / 6 | — | `boom/III/distancia` 7/9, `estandar/III/distancia` 3/5, `boom/IV/distancia` 2/3 |

**Apertura del ganador por terreno:** cerro: estandar 26, boom 8, rush 4, castillo 4, tortuga 3 · pampa: estandar 25, boom 8, rush 4, tortuga 4, castillo 4 · vados: estandar 24, boom 10, tortuga 5, castillo 4, rush 2

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 43 % (27/63) | kraal_real | 57 % (36/63) |
| ayutthaya | III | puerto_real | 48 % (29/61) | fortaleza_rio | 52 % (32/61) |
| ayutthaya | IV | junco_tributo | 36 % (14/39) | guardia_extranjera | 64 % (25/39) |
| etiopia | II | iglesia | 41 % (27/66) | remonta | 59 % (39/66) |
| etiopia | III | monasterio | 42 % (27/65) | amba | 58 % (38/65) |
| etiopia | IV | gondar | 49 % (19/39) | alianza | 51 % (20/39) |
| guaranies | II | karai_palabra | 57 % (39/69) | aty_guasu | 43 % (30/69) |
| guaranies | III | mision | 55 % (34/62) | monte | 45 % (28/62) |
| guaranies | IV | tava | 45 % (22/49) | yvy_marane | 55 % (27/49) |
| mapuches | II | rewe_malon | 56 % (15/27) | rewe_lonko | 44 % (12/27) |
| mapuches | III | rewe_caballeria | 30 % (7/23) | rewe_monte | 70 % (16/23) |
| mapuches | IV | parlamento | 11 % (2/18) | weichan | 89 % (16/18) |
| palmares | II | quilombo_central | 62 % (15/24) | mocambo_guerra | 38 % (9/24) |
| palmares | III | cerca_real | 62 % (10/16) | ferraria | 38 % (6/16) |
| palmares | IV | pacto_cucau | 60 % (6/10) | guerra_zumbi | 40 % (4/10) |
| tawantinsuyu | II | ushnu | 71 % (15/21) | pukara_mayor | 29 % (6/21) |
| tawantinsuyu | III | qorikancha | 29 % (6/21) | kallanka_real | 71 % (15/21) |
| tawantinsuyu | IV | aqllawasi | 0 % (0/18) | vilcabamba | 100 % (18/18) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 44.3 · por tipo: escaramuza 3062, incursion 237, pelea 1676, pelea_grande 1009
- Dónde (sin escaramuzas): base_j0 531, base_j1 335, medio 2056
- Incursiones por jugador: 0.88 · aldeanos muertos en ellas por jugador: 10.5
- Expansiones (centros nuevos) por jugador: 2.17
- Maravillas: 98 empezadas, 52 terminadas

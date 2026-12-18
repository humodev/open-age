# Línea de base, expertos (main 905e7799, --por=2)

Partidas: **90** (torneo_estilos 90) · terrenos: cerro 30, pampa 30, vados 30 · decididas: 90

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.84** (30 ganadores en 39 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.81** (47 de 89) | más alto es mejor |
| Gana el de más ejército máximo | 88 % (78/89) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 100 % (47/47) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 32 % (29/90) | subir de 19–25 % |
| Final más común | 67 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 36:30 (27:16–44:17) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.371 · opciones < 25 %: 5 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 2 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 5:43 (5:08–6:58) | 180 de 180 | 4:18–4:40 |
| Edad III | 15:28 (13:29–16:36) | 167 de 180 | 8:40–17:00 |
| Edad IV | 24:21 (22:35–26:20) | 123 de 180 | 13:00–33:00 |
| Primera escaramuza | 4:39 (3:53–5:48) | 90 de 90 | 1:20–4:50 |
| Primera pelea grande | 16:58 (14:32–19:55) | 89 de 90 | 12:00–25:00 |
| Pelea que decide | 26:53 (21:55–32:47) | 90 de 90 | 25:00–35:00 |
| Duración | 36:30 (27:16–44:17) | 90 de 90 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| sitios | 67 % (60/90) |
| reloj | 23 % (21/90) |
| conquista | 8 % (7/90) |
| rendicion | 1 % (1/90) |
| maravilla | 1 % (1/90) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 88 % (78/89) |
| mas edad al final | 100 % (47/47) |
| mas aldeanos muertos | 88 % (77/88) |
| mas sitios | 90 % (81/90) |
| mas aldeanos max | 64 % (56/88) |
| mas expansiones | 65 % (49/75) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.92 | estandar 85, castillo 34, tortuga 25, boom 21, rush 15 | estandar 38, tortuga 16, rush 13, boom 12, castillo 11 |
| edad | 0.51 | III 144, II 26, IV 10 | III 75, IV 9, II 6 |
| mezcla | 0.84 | distancia 47, choque+distancia 38, montado 38, distancia+linea 18, distancia+montado 16, choque 12, choque+linea 8, choque+montado 3 | montado 24, choque+distancia 21, distancia 19, choque 11, distancia+montado 7, choque+linea 6, choque+montado 2 |

Los planes que más ganan: `estandar/III/choque+distancia` 13, `tortuga/III/montado` 9, `estandar/III/choque` 6, `estandar/III/distancia` 6, `rush/III/choque` 5, `estandar/III/montado` 5, `rush/III/choque+distancia` 4, `tortuga/III/distancia+montado` 4

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 9 / 13 | rush | `estandar/III/choque+distancia` 7/15, `estandar/III/choque` 6/6, `rush/III/choque` 5/5 |
| etiopia | 12 / 17 | boom, rush, tortuga | `tortuga/III/montado` 9/14, `estandar/III/montado` 5/6, `tortuga/III/distancia+montado` 4/5 |
| guaranies | 4 / 4 | — | `estandar/III/distancia` 5/9, `estandar/II/distancia` 2/6, `estandar/IV/distancia` 1/2 |
| mapuches | 5 / 10 | control | `estandar/III/choque+distancia` 5/6, `rush/III/choque+distancia` 2/2, `castillo/III/choque+linea` 1/2 |
| palmares | 3 / 6 | — | `estandar/IV/distancia` 3/3, `rush/II/distancia` 2/3, `castillo/III/choque+distancia` 1/2 |
| tawantinsuyu | 4 / 5 | — | `boom/III/distancia` 2/6, `tortuga/III/distancia` 1/2, `boom/IV/distancia` 1/1 |

**Apertura del ganador por terreno:** cerro: estandar 11, castillo 6, boom 5, rush 4, tortuga 4 · pampa: estandar 14, tortuga 6, boom 5, rush 4, castillo 1 · vados: estandar 13, tortuga 6, rush 5, castillo 4, boom 2

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 37 % (21/57) | kraal_real | 63 % (36/57) |
| ayutthaya | III | puerto_real | 45 % (25/56) | fortaleza_rio | 55 % (31/56) |
| ayutthaya | IV | junco_tributo | 33 % (13/39) | guardia_extranjera | 67 % (26/39) |
| etiopia | II | iglesia | 43 % (26/60) | remonta | 57 % (34/60) |
| etiopia | III | monasterio | 50 % (27/54) | amba | 50 % (27/54) |
| etiopia | IV | gondar | 32 % (12/37) | alianza | 68 % (25/37) |
| guaranies | II | karai_palabra | 50 % (9/18) | aty_guasu | 50 % (9/18) |
| guaranies | III | mision | 60 % (9/15) | monte | 40 % (6/15) |
| guaranies | IV | tava | 21 % (3/14) | yvy_marane | 79 % (11/14) |
| mapuches | II | rewe_malon | 67 % (12/18) | rewe_lonko | 33 % (6/18) |
| mapuches | III | rewe_caballeria | 12 % (2/17) | rewe_monte | 88 % (15/17) |
| mapuches | IV | parlamento | 25 % (3/12) | weichan | 75 % (9/12) |
| palmares | II | quilombo_central | 80 % (12/15) | mocambo_guerra | 20 % (3/15) |
| palmares | III | cerca_real | 54 % (7/13) | ferraria | 46 % (6/13) |
| palmares | IV | pacto_cucau | 36 % (4/11) | guerra_zumbi | 64 % (7/11) |
| tawantinsuyu | II | ushnu | 75 % (9/12) | pukara_mayor | 25 % (3/12) |
| tawantinsuyu | III | qorikancha | 17 % (2/12) | kallanka_real | 83 % (10/12) |
| tawantinsuyu | IV | aqllawasi | 0 % (0/10) | vilcabamba | 100 % (10/10) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 46.3 · por tipo: escaramuza 2229, incursion 164, pelea 1107, pelea_grande 671
- Dónde (sin escaramuzas): base_j0 340, base_j1 255, medio 1347
- Incursiones por jugador: 0.91 · aldeanos muertos en ellas por jugador: 9.4
- Expansiones (centros nuevos) por jugador: 2.31
- Maravillas: 60 empezadas, 38 terminadas

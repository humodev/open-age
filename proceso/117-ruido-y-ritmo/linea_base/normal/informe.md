# Línea de base, IA normal (main 905e7799)

Partidas: **180** (torneo 180) · terrenos: cerro 60, pampa 60, vados 60 · decididas: 179

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.75** (28 ganadores en 41 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.88** (51 de 62) | más alto es mejor |
| Gana el de más ejército máximo | 79 % (141/178) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 95 % (121/128) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 21 % (36/174) | subir de 19–25 % |
| Final más común | 77 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 30:00 (30:00–30:00) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.219 · opciones < 25 %: 2 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 1 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 5:47 (5:19–6:13) | 359 de 360 | 4:18–4:40 |
| Edad III | 16:29 (14:38–18:34) | 308 de 360 | 8:40–17:00 |
| Edad IV | 24:09 (22:12–25:57) | 154 de 360 | 13:00–33:00 |
| Primera escaramuza | 6:22 (3:31–6:44) | 180 de 180 | 1:20–4:50 |
| Primera pelea grande | 12:22 (9:32–14:56) | 177 de 180 | 12:00–25:00 |
| Pelea que decide | 22:03 (16:05–25:18) | 176 de 179 | 25:00–35:00 |
| Duración | 30:00 (30:00–30:00) | 180 de 180 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| reloj | 77 % (138/180) |
| conquista | 11 % (19/180) |
| sitios | 10 % (18/180) |
| rendicion | 3 % (5/180) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 79 % (141/178) |
| mas edad al final | 95 % (121/128) |
| mas aldeanos muertos | 85 % (143/168) |
| mas sitios | 83 % (148/178) |
| mas aldeanos max | 54 % (86/159) |
| mas expansiones | 49 % (57/117) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.71 | estandar 192, rush 115, boom 44, castillo 9 | rush 88, estandar 73, boom 16, castillo 2 |
| edad | 0.40 | III 246, II 107, IV 6, I 1 | III 147, II 26, IV 6 |
| mezcla | 0.72 | distancia 154, choque+distancia 101, distancia+montado 54, distancia+linea 18, choque+linea 14, choque 12, montado 6, distancia+polvora 1 | distancia 66, choque+distancia 60, distancia+montado 25, distancia+linea 13, choque+linea 8, montado 4, choque 2, distancia+polvora 1 |

Los planes que más ganan: `rush/III/choque+distancia` 28, `estandar/III/distancia` 21, `estandar/III/distancia+montado` 19, `rush/III/distancia` 18, `estandar/III/choque+distancia` 16, `rush/II/distancia` 14, `estandar/III/distancia+linea` 7, `boom/III/distancia` 7

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 9 / 15 | ia_normal | `rush/III/choque+distancia` 11/15, `estandar/III/choque+distancia` 4/9, `rush/III/distancia+linea` 3/3 |
| etiopia | 6 / 7 | ia_normal | `estandar/III/distancia+montado` 19/39, `rush/III/distancia+montado` 4/4, `estandar/III/montado` 2/2 |
| guaranies | 4 / 7 | — | `estandar/III/distancia` 10/31, `estandar/II/distancia` 1/17, `castillo/III/distancia` 1/6 |
| mapuches | 9 / 18 | ia_normal | `estandar/III/choque+distancia` 7/11, `estandar/III/distancia+linea` 5/5, `boom/III/choque+distancia` 4/6 |
| palmares | 9 / 11 | ia_normal | `rush/III/choque+distancia` 11/12, `rush/III/distancia` 10/13, `rush/II/distancia` 9/16 |
| tawantinsuyu | 9 / 12 | ia_normal | `estandar/III/distancia` 9/11, `rush/III/distancia` 8/9, `boom/III/distancia` 7/10 |

**Apertura del ganador por terreno:** cerro: rush 31, estandar 20, boom 7, castillo 1 · pampa: rush 30, estandar 25, boom 4, castillo 1 · vados: estandar 28, rush 27, boom 5

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 60 % (36/60) | kraal_real | 40 % (24/60) |
| ayutthaya | III | puerto_real | 40 % (22/55) | fortaleza_rio | 60 % (33/55) |
| ayutthaya | IV | junco_tributo | 24 % (6/25) | guardia_extranjera | 76 % (19/25) |
| etiopia | II | iglesia | 45 % (27/60) | remonta | 55 % (33/60) |
| etiopia | III | monasterio | 39 % (22/57) | amba | 61 % (35/57) |
| etiopia | IV | gondar | 60 % (9/15) | alianza | 40 % (6/15) |
| guaranies | II | karai_palabra | 58 % (34/59) | aty_guasu | 42 % (25/59) |
| guaranies | III | mision | 65 % (32/49) | monte | 35 % (17/49) |
| guaranies | IV | tava | 54 % (13/24) | yvy_marane | 46 % (11/24) |
| mapuches | II | rewe_malon | 50 % (30/60) | rewe_lonko | 50 % (30/60) |
| mapuches | III | rewe_caballeria | 56 % (24/43) | rewe_monte | 44 % (19/43) |
| mapuches | IV | parlamento | 63 % (19/30) | weichan | 37 % (11/30) |
| palmares | II | quilombo_central | 70 % (42/60) | mocambo_guerra | 30 % (18/60) |
| palmares | III | cerca_real | 61 % (33/54) | ferraria | 39 % (21/54) |
| palmares | IV | pacto_cucau | 24 % (9/37) | guerra_zumbi | 76 % (28/37) |
| tawantinsuyu | II | ushnu | 55 % (33/60) | pukara_mayor | 45 % (27/60) |
| tawantinsuyu | III | qorikancha | 44 % (22/50) | kallanka_real | 56 % (28/50) |
| tawantinsuyu | IV | aqllawasi | 39 % (9/23) | vilcabamba | 61 % (14/23) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 28.4 · por tipo: escaramuza 2617, incursion 107, pelea 1651, pelea_grande 737
- Dónde (sin escaramuzas): base_j0 430, base_j1 624, medio 1441
- Incursiones por jugador: 0.3 · aldeanos muertos en ellas por jugador: 2.6
- Expansiones (centros nuevos) por jugador: 0.62
- Maravillas: 42 empezadas, 1 terminadas

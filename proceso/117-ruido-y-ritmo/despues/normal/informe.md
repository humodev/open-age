# Después, IA normal (proceso/117)

Partidas: **180** (torneo 180) · terrenos: cerro 60, pampa 60, vados 60 · decididas: 180

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.80** (32 ganadores en 37 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.91** (52 de 58) | más alto es mejor |
| Gana el de más ejército máximo | 85 % (150/176) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 90 % (114/126) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 25 % (43/175) | subir de 19–25 % |
| Final más común | 79 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 30:00 (30:00–30:00) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.179 · opciones < 25 %: 0 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 2 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 5:14 (4:55–5:32) | 359 de 360 | 4:18–4:40 |
| Edad III | 16:27 (14:37–18:44) | 302 de 360 | 8:40–17:00 |
| Edad IV | 25:02 (22:37–27:32) | 154 de 360 | 13:00–33:00 |
| Primera escaramuza | 5:34 (3:29–5:58) | 180 de 180 | 1:20–4:50 |
| Primera pelea grande | 12:55 (10:49–15:57) | 176 de 180 | 12:00–25:00 |
| Pelea que decide | 22:38 (18:13–26:30) | 177 de 180 | 25:00–35:00 |
| Duración | 30:00 (30:00–30:00) | 180 de 180 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| reloj | 79 % (142/180) |
| sitios | 10 % (18/180) |
| conquista | 10 % (18/180) |
| rendicion | 1 % (2/180) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 85 % (150/176) |
| mas edad al final | 90 % (114/126) |
| mas aldeanos muertos | 84 % (144/172) |
| mas sitios | 81 % (146/180) |
| mas aldeanos max | 50 % (77/154) |
| mas expansiones | 50 % (56/111) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.68 | estandar 216, rush 117, boom 16, castillo 11 | estandar 89, rush 78, castillo 8, boom 5 |
| edad | 0.47 | III 233, II 116, IV 10, I 1 | III 140, II 31, IV 9 |
| mezcla | 0.66 | distancia 152, choque+distancia 114, distancia+montado 48, distancia+linea 19, choque 12, montado 11, choque+linea 2, choque+montado 1, distancia+polvora 1 | distancia 68, choque+distancia 65, distancia+montado 18, distancia+linea 14, montado 9, choque 4, choque+linea 1, choque+montado 1 |

Los planes que más ganan: `estandar/III/choque+distancia` 29, `rush/III/choque+distancia` 23, `estandar/III/distancia` 22, `rush/III/distancia` 14, `rush/II/distancia` 13, `estandar/III/distancia+montado` 10, `rush/III/distancia+linea` 7, `rush/III/distancia+montado` 7

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 7 / 11 | ia_normal | `estandar/III/choque+distancia` 11/15, `rush/III/choque+distancia` 10/13, `rush/III/distancia+linea` 5/5 |
| etiopia | 6 / 7 | ia_normal | `estandar/III/distancia+montado` 10/26, `rush/III/distancia+montado` 7/12, `estandar/III/montado` 5/6 |
| guaranies | 10 / 11 | ia_normal | `estandar/III/distancia` 9/18, `estandar/IV/distancia` 4/5, `castillo/III/distancia` 3/5 |
| mapuches | 9 / 10 | ia_normal | `estandar/III/choque+distancia` 12/19, `rush/III/choque+distancia` 5/6, `estandar/III/distancia+linea` 2/4 |
| palmares | 10 / 11 | ia_normal | `rush/II/distancia` 8/18, `rush/III/distancia` 6/10, `estandar/III/choque+distancia` 5/7 |
| tawantinsuyu | 12 / 14 | ia_normal | `estandar/III/distancia` 8/10, `rush/III/distancia` 7/7, `rush/III/choque+distancia` 7/7 |

**Apertura del ganador por terreno:** cerro: rush 26, estandar 26, castillo 5, boom 3 · pampa: rush 29, estandar 29, castillo 1, boom 1 · vados: estandar 34, rush 23, castillo 2, boom 1

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 59 % (35/59) | kraal_real | 41 % (24/59) |
| ayutthaya | III | puerto_real | 41 % (22/54) | fortaleza_rio | 59 % (32/54) |
| ayutthaya | IV | junco_tributo | 40 % (12/30) | guardia_extranjera | 60 % (18/30) |
| etiopia | II | iglesia | 45 % (27/60) | remonta | 55 % (33/60) |
| etiopia | III | monasterio | 37 % (22/59) | amba | 63 % (37/59) |
| etiopia | IV | gondar | 56 % (5/9) | alianza | 44 % (4/9) |
| guaranies | II | karai_palabra | 55 % (33/60) | aty_guasu | 45 % (27/60) |
| guaranies | III | mision | 62 % (30/48) | monte | 38 % (18/48) |
| guaranies | IV | tava | 56 % (24/43) | yvy_marane | 44 % (19/43) |
| mapuches | II | rewe_malon | 50 % (30/60) | rewe_lonko | 50 % (30/60) |
| mapuches | III | rewe_caballeria | 52 % (23/44) | rewe_monte | 48 % (21/44) |
| mapuches | IV | parlamento | 52 % (12/23) | weichan | 48 % (11/23) |
| palmares | II | quilombo_central | 70 % (42/60) | mocambo_guerra | 30 % (18/60) |
| palmares | III | cerca_real | 62 % (31/50) | ferraria | 38 % (19/50) |
| palmares | IV | pacto_cucau | 31 % (8/26) | guerra_zumbi | 69 % (18/26) |
| tawantinsuyu | II | ushnu | 55 % (33/60) | pukara_mayor | 45 % (27/60) |
| tawantinsuyu | III | qorikancha | 45 % (21/47) | kallanka_real | 55 % (26/47) |
| tawantinsuyu | IV | aqllawasi | 30 % (7/23) | vilcabamba | 70 % (16/23) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 30.6 · por tipo: escaramuza 2863, incursion 95, pelea 1818, pelea_grande 734
- Dónde (sin escaramuzas): base_j0 412, base_j1 642, medio 1593
- Incursiones por jugador: 0.26 · aldeanos muertos en ellas por jugador: 2.3
- Expansiones (centros nuevos) por jugador: 0.66
- Maravillas: 39 empezadas, 2 terminadas

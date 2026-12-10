# Validación: 20 partidas de expertos, llano y río, 40 minutos

Partidas: **20** (torneo_estilos 20) · terrenos: llano 10, rio 10 · decididas: 20

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.87** (14 ganadores en 18 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.80** (14 de 25) | más alto es mejor |
| Gana el de más ejército máximo | 85 % (17/20) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 100 % (11/11) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 30 % (6/20) | subir de 19–25 % |
| Final más común | 65 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 40:00 (38:35–40:00) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.522 · opciones < 25 %: 8 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 2 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 6:33 (5:01–9:01) | 40 de 40 | 4:18–4:40 |
| Edad III | 15:44 (11:04–18:07) | 40 de 40 | 8:40–17:00 |
| Edad IV | 24:10 (21:49–27:04) | 29 de 40 | 13:00–33:00 |
| Primera escaramuza | 6:42 (3:43–7:37) | 20 de 20 | 1:20–4:50 |
| Primera pelea grande | 18:42 (15:11–20:38) | 20 de 20 | 12:00–25:00 |
| Pelea que decide | 33:07 (26:42–35:11) | 20 de 20 | 25:00–35:00 |
| Duración | 40:00 (38:35–40:00) | 20 de 20 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| reloj | 65 % (13/20) |
| sitios | 30 % (6/20) |
| conquista | 5 % (1/20) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 85 % (17/20) |
| mas edad al final | 100 % (11/11) |
| mas aldeanos muertos | 90 % (18/20) |
| mas sitios | 90 % (18/20) |
| mas aldeanos max | 70 % (14/20) |
| mas expansiones | 75 % (15/20) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.77 | estandar 17, castillo 14, boom 5, rush 2, tortuga 2 | estandar 9, castillo 6, boom 3, tortuga 2 |
| edad | 0.67 | III 32, II 4, IV 4 | III 15, IV 3, II 2 |
| mezcla | 0.90 | choque+distancia 17, distancia 8, choque+linea 5, choque 4, montado 3, distancia+linea 2, distancia+montado 1 | distancia 6, choque+distancia 5, montado 3, choque 2, choque+linea 2, distancia+linea 1, distancia+montado 1 |

Los planes que más ganan: `estandar/III/distancia` 4, `tortuga/III/montado` 2, `estandar/III/choque` 2, `castillo/III/choque+distancia` 2, `estandar/III/distancia+linea` 1, `estandar/II/distancia` 1, `boom/III/choque+distancia` 1, `boom/II/distancia` 1

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 5 / 9 | boom | `estandar/III/choque` 2/4, `castillo/IV/choque+linea` 1/1, `castillo/III/choque+distancia` 1/5 |
| etiopia | 3 / 3 | — | `tortuga/III/montado` 2/2, `boom/III/distancia+montado` 1/1, `castillo/IV/montado` 1/1 |
| guaranies | 1 / 1 | — | `estandar/III/distancia` 3/4 |
| mapuches | 2 / 4 | — | `estandar/III/distancia+linea` 1/1, `castillo/III/choque+distancia` 1/1 |
| palmares | 3 / 3 | — | `estandar/II/distancia` 1/2, `estandar/III/choque+distancia` 1/1, `estandar/III/distancia` 1/1 |
| tawantinsuyu | 2 / 2 | — | `boom/III/choque+distancia` 1/1, `boom/II/distancia` 1/1 |

**Apertura del ganador por terreno:** llano: estandar 5, boom 2, castillo 2, tortuga 1 · rio: estandar 4, castillo 4, tortuga 1, boom 1

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 27 % (6/22) | kraal_real | 73 % (16/22) |
| ayutthaya | III | puerto_real | 36 % (8/22) | fortaleza_rio | 64 % (14/22) |
| ayutthaya | IV | junco_tributo | 33 % (4/12) | guardia_extranjera | 67 % (8/12) |
| etiopia | II | iglesia | 50 % (2/4) | remonta | 50 % (2/4) |
| etiopia | III | monasterio | 100 % (4/4) | amba | 0 % (0/4) |
| etiopia | IV | gondar | 100 % (4/4) | alianza | 0 % (0/4) |
| guaranies | II | karai_palabra | 50 % (2/4) | aty_guasu | 50 % (2/4) |
| guaranies | III | mision | 50 % (2/4) | monte | 50 % (2/4) |
| guaranies | IV | tava | 33 % (1/3) | yvy_marane | 67 % (2/3) |
| mapuches | II | rewe_malon | 50 % (2/4) | rewe_lonko | 50 % (2/4) |
| mapuches | III | rewe_caballeria | 50 % (2/4) | rewe_monte | 50 % (2/4) |
| mapuches | IV | parlamento | 0 % (0/4) | weichan | 100 % (4/4) |
| palmares | II | quilombo_central | 100 % (4/4) | mocambo_guerra | 0 % (0/4) |
| palmares | III | cerca_real | 50 % (2/4) | ferraria | 50 % (2/4) |
| palmares | IV | pacto_cucau | 100 % (4/4) | guerra_zumbi | 0 % (0/4) |
| tawantinsuyu | II | ushnu | 100 % (2/2) | pukara_mayor | 0 % (0/2) |
| tawantinsuyu | III | qorikancha | 0 % (0/2) | kallanka_real | 100 % (2/2) |
| tawantinsuyu | IV | aqllawasi | 0 % (0/2) | vilcabamba | 100 % (2/2) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 49.9 · por tipo: escaramuza 514, incursion 46, pelea 282, pelea_grande 155
- Dónde (sin escaramuzas): base_j0 88, base_j1 64, medio 331
- Incursiones por jugador: 1.15 · aldeanos muertos en ellas por jugador: 13.6
- Expansiones (centros nuevos) por jugador: 1.77
- Maravillas: 18 empezadas, 11 terminadas

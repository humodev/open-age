# Después, expertos (proceso/117, --por=2)

Partidas: **13** (torneo_estilos 13) · terrenos: cerro 5, pampa 5, vados 3 · decididas: 13

## Tablero

| Métrica | Valor | Meta (diseno/32) |
|---|---|---|
| IDE por plan (apertura/edad/mezcla) | **0.77** (9 ganadores en 14 planes jugados) | más alto es mejor |
| IDE del diseño (estilo × hitos × final) | **0.79** (11 de 19) | más alto es mejor |
| Gana el de más ejército máximo | 85 % (11/13) | ≤ 80 % (hoy 161/180) |
| Gana el de más edad (terminan en edades distintas) | 100 % (8/8) | bajar de 48/50 |
| Remontadas (atrás en el puntaje al minuto 15 y gana) | 33 % (4/12) | subir de 19–25 % |
| Final más común | 62 % | ninguno > 45 % |
| Duración: mediana (Q1–Q3) | 37:51 (26:13–44:07) | AoE4 ~37:00 |
| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | 0.815 · opciones < 25 %: 9 | más bajo es mejor |
| Cambios de líder por partida (mediana) | 3 | |

## Ritmo 1v1 contra el AoE4

| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |
|---|---|---|---|
| Edad II | 8:46 (5:13–9:16) | 25 de 26 | 4:18–4:40 |
| Edad III | 16:15 (14:51–17:39) | 22 de 26 | 8:40–17:00 |
| Edad IV | 25:29 (24:34–27:58) | 14 de 26 | 13:00–33:00 |
| Primera escaramuza | 3:48 (3:42–4:38) | 13 de 13 | 1:20–4:50 |
| Primera pelea grande | 13:44 (5:36–16:19) | 13 de 13 | 12:00–25:00 |
| Pelea que decide | 24:36 (20:18–25:42) | 13 de 13 | 25:00–35:00 |
| Duración | 37:51 (26:13–44:07) | 13 de 13 | 26:53–61:55 |

![Ritmo](ritmo.png)

![Duración](duracion.png)

![Ejército por clase](ejercito.png)

![Peleas](peleas.png)

## Cómo terminan

| Final | Partidas |
|---|---|
| sitios | 62 % (8/13) |
| reloj | 15 % (2/13) |
| conquista | 15 % (2/13) |
| maravilla | 8 % (1/13) |

## Qué predice al ganador

| El que tiene más… | gana |
|---|---|
| mas ejercito max | 85 % (11/13) |
| mas edad al final | 100 % (8/8) |
| mas aldeanos muertos | 92 % (12/13) |
| mas sitios | 83 % (10/12) |
| mas aldeanos max | 62 % (8/13) |
| mas expansiones | 50 % (5/10) |

## Planes ganadores

Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):

| Parte | IDE | jugados | ganados |
|---|---|---|---|
| apertura | 0.83 | estandar 14, tortuga 5, rush 5, castillo 2 | estandar 7, rush 3, tortuga 2, castillo 1 |
| edad | 0.25 | III 21, II 4, I 1 | III 12, II 1 |
| mezcla | 0.82 | distancia 7, choque 6, distancia+montado 5, montado 3, choque+distancia 2, linea 2, choque+linea 1 | choque 4, distancia 4, distancia+montado 2, montado 1, choque+distancia 1, linea 1 |

Los planes que más ganan: `estandar/III/distancia` 4, `rush/III/choque` 2, `estandar/III/montado` 1, `estandar/III/choque` 1, `estandar/III/distancia+montado` 1, `tortuga/III/choque` 1, `tortuga/III/distancia+montado` 1, `castillo/III/choque+distancia` 1

| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 % (≥ 8 partidas) | Los que más ganan |
|---|---|---|---|
| ayutthaya | 4 / 5 | rush | `rush/III/choque` 2/4, `estandar/III/choque` 1/1, `tortuga/III/choque` 1/1 |
| etiopia | 3 / 5 | — | `estandar/III/montado` 1/2, `estandar/III/distancia+montado` 1/2, `tortuga/III/distancia+montado` 1/2 |
| guaranies | 1 / 2 | — | `estandar/III/distancia` 4/5 |
| mapuches | 1 / 3 | — | `castillo/III/choque+distancia` 1/2 |

**Apertura del ganador por terreno:** cerro: estandar 2, rush 2, castillo 1 · pampa: estandar 2, tortuga 2, rush 1 · vados: estandar 3

## Hitos elegidos

| Pueblo | Edad | Opción A | elegida | Opción B | elegida |
|---|---|---|---|---|---|
| ayutthaya | II | wat | 0 % (0/8) | kraal_real | 100 % (8/8) |
| ayutthaya | III | puerto_real | 0 % (0/7) | fortaleza_rio | 100 % (7/7) |
| ayutthaya | IV | junco_tributo | 0 % (0/4) | guardia_extranjera | 100 % (4/4) |
| etiopia | II | iglesia | 38 % (3/8) | remonta | 62 % (5/8) |
| etiopia | III | monasterio | 29 % (2/7) | amba | 71 % (5/7) |
| etiopia | IV | gondar | 20 % (1/5) | alianza | 80 % (4/5) |
| guaranies | II | karai_palabra | 100 % (6/6) | aty_guasu | 0 % (0/6) |
| guaranies | III | mision | 100 % (6/6) | monte | 0 % (0/6) |
| guaranies | IV | tava | 75 % (3/4) | yvy_marane | 25 % (1/4) |
| mapuches | II | rewe_malon | 0 % (0/3) | rewe_lonko | 100 % (3/3) |
| mapuches | III | rewe_caballeria | 0 % (0/2) | rewe_monte | 100 % (2/2) |
| mapuches | IV | parlamento | 100 % (1/1) | weichan | 0 % (0/1) |

## Peleas, incursiones, expansiones y maravillas

- Racimos de muertes por partida: 47.2 · por tipo: escaramuza 322, incursion 33, pelea 155, pelea_grande 103
- Dónde (sin escaramuzas): base_j0 57, base_j1 40, medio 194
- Incursiones por jugador: 1.27 · aldeanos muertos en ellas por jugador: 13.8
- Expansiones (centros nuevos) por jugador: 2.5
- Maravillas: 7 empezadas, 4 terminadas

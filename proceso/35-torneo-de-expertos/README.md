# Etapa 35: torneo de expertos (estilos de jugador)

## Pedido

> «Me interesa que probemos y testeemos torneos de otra manera, simulando varios expertos de AoE diferentes jugando entre ellos, y dando feedback todos con diferentes civs. Armemos la cantidad necesaria de diferentes expertos, para tener diferentes estilos de juego, y luego que cada uno juegue con varias civs, de manera eficiente, y que nos den feedback todos en base a lo que estamos buscando del juego. Pero sin dejar de lado ni perder de vista al jugador del día a día que no es pro.»

> «No creo que sea necesario que los principiantes y los regulares jueguen contra expertos, se van a quejar del matchmaking y no necesitamos eso.»

Viene de la lectura del orquestador en la etapa 34: el torneo puntuaba la edad, la IA no rusheaba ni amurallaba y los lotes de 12 eran ruido.

## Dos niveles que no se cruzan

| nivel | quiénes | cruces | partidas |
|---|---|---|---|
| experto | rush, boom, castillo rápido, tortuga, hostigador, control del mapa (dificultad experta) | los 15 pares sin espejo × 24 | 360 de 45 min |
| día a día | regular, principiante, IA fácil, IA normal | regular–regular, regular–principiante, regular–fácil, regular–normal, principiante–fácil, principiante–normal × 24 | 144 de 45 min |

Los pueblos rotan: en cada cruce, el primero recorre los 6 jugables cuatro veces y el segundo se corre uno por vuelta, y los lados se alternan.

## Los estilos (`data/estilos_ia.json`)

Cada estilo parte de una dificultad y de un estilo de `reglas.estilos_ia`, les cambia claves (`nivel`, `estilo`) y trae su `plan`: decisiones nuevas que la IA lee (ver `_doc` del archivo). La IA los toma con `SimAI.set_style(clave)`; la partida a medida y la línea de comandos aceptan las claves nuevas (`--estilo=rush`). Sin estilo de este archivo, la IA juega igual que antes (el hash de `test_determinism` no cambió).

| estilo | qué hace | lo propio del pueblo |
|---|---|---|
| **rush** | primer cuartel con 8 aldeanos, no ahorra para el hito hasta el minuto 7, ataca desde las 4:00 con 7 y repite cada 30 s; después sube | entrena primero el choque y la línea, también el choque propio (guerrero montado etíope, infantería montada mapuche…) |
| **boom** | hasta 130 aldeanos y 4 centros desde la edad I (con 18, 32 y 48 aldeanos), ejército mínimo, no ataca antes del 22 | — |
| **castillo rápido** | ahorro continuo con 3 de ejército en la II, ahorra con 12/17 aldeanos, 12 constructores en el hito, un solo centro | — |
| **tortuga** | muralla desde la II sin esperar a que lo ataquen (empalizada si su pueblo no tiene muralla de piedra), torres después del lienzo, más piedra; no ataca la base hasta la IV; maravilla | empalizada de mapuches y Palmares |
| **hostigador** | incursiones de 7 cada 30 s solo a aldeanos y comerciantes lejos de los centros rivales; no ataca la base | prefiere montados y distancia (boleador, zagaieiro, jinete) |
| **control del mapa** | guarnición de 5 por sitio (hasta 70 % del ejército), va al sitio rival con menos guardia con el doble de lo que ve, grupos de 10, más comercio; oleadas recién con 40 | — |
| **regular** | dificultad normal que piensa cada 4 s (no 1 s), reparte aldeanos una de cada tres pensadas (ociosos un rato), 36 aldeanos, sube a la II desde el 9, a la III desde el 20 y a la IV desde el 32; ataca con 14 cada 2,5 min desde el 16; sin incursiones, sin maravilla | — |
| **principiante** | el plan de `tools/primera_victoria.gd` llevado a la IA: fácil, 20 aldeanos, hito a los 8, no pasa de la II, no sale sin 2 arietes y 15 soldados; piensa cada 10 s; no se rinde | — |

El principiante es una aproximación: el guion de `primera_victoria` está escrito para los guaraníes (karai, guerrero, hondero) y no sirve para seis pueblos; acá sus decisiones son parámetros de la IA.

## Método

- `tools/torneo_estilos.gd`: arma los cruces de un nivel, juega cada partida con su `Sim` y escribe una línea JSON. Cada proceso juega varias partidas a la vez en hilos (cada hilo, su partida; solo se protege la creación de la `Sim` y la salida). `tools/torneo_estilos.sh` reparte en procesos, junta y llama a `tools/torneo_estilos_resumen.py`.
- **Al reloj (45 min) gana el de más `Sim.score`**, no la edad × 1000.
- Por partida: ganador y cómo (conquista, sitios, maravilla, rendición o puntaje y la parte del puntaje que más lo separó), minuto, edades y minuto de cada una, puntaje al 15 (remontada: iba atrás al 15 y ganó), tropa en la base rival (minuto en que llega con 5 o más a 25 casillas de la capital), centros, tramos de muralla y torres nuevos, aldeanos y comerciantes rivales que mató, minutos con sitios, y las trabas: sin recursos (alimento y madera bajo 50), población llena y 3 o más aldeanos ociosos (veces y minutos).
- **Verificación de cada estilo** (`verifica` en el JSON): rush llega con 5 antes del 9; boom tiene 3 centros antes del 22 y no llega a la base rival antes del 18; castillo rápido en la III antes del 15; tortuga levanta 6 tramos o más y 2 torres; hostigador mata 8 aldeanos o más; control tiene sitios 10 minutos o más.

## Ajustes antes del torneo (partidas de 25 min, 2 por par)

`datos/ajuste-1.jsonl`, `ajuste-2.jsonl` y `ajuste-3.jsonl`.

1. **La tortuga no amurallaba** (2 de 10). Las torres gastaban la piedra en el mismo turno en que se trazaba el lienzo: la orden llegaba sin piedra, no se ponía ningún tramo y no se volvía a intentar. Ahora las torres de la tortuga esperan al lienzo, vuelve a trazar si no quedó ningún tramo y junta más piedra en la II. Mapuches y Palmares, sin muralla de piedra, levantan la empalizada.
2. **El contador de muralla contaba lo que trae el mapa** (16 tramos de empalizada al empezar) y los caminos incas: ahora cuenta lo nuevo, sin lo transitable.
3. **El hostigador mataba 2 aldeanos por partida**: iba a la presa más cercana, casi siempre un almacén o junto al centro rival. Ahora solo aldeanos y comerciantes a más de 9 casillas de un centro rival (12 por partida en la prueba).
4. **El control tenía sitios menos minutos que los demás** (1 de 7): sus oleadas se llevaban la tropa. Oleadas recién con 40 y guarnición de 5 (6 de 10 después).

## Resultados

(pendiente)

## Pruebas

(pendiente)

## Commits

(pendiente)

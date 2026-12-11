# 111 · Revisión de mecánicas y el Qhapaq Ñan rehecho

> **Pedido (2026-12-10):** «Quiero revisar todo lo que hicimos hasta ahora y asegurarnos de que funciona como se pensó dentro del juego.» El ejemplo del autor fue el Qhapaq Ñan: ¿acelera de verdad, como los ovoo y las torres mongolas? ¿Hay que pasar justo encima o alcanza con andar cerca? Además, no parece destructible y la tropa casi nunca lo usa.
>
> **Después, con las respuestas a C-144 a C-147:** el camino acelera solo al dueño y a sus aliados. Es destruible y dañable como los acueductos bizantinos del AoE4, con banda ancha. Crece con cada edad y cada edad tiene su aspecto. Los cuatro edificios que prometían de más ahora cumplen lo que dicen.

Lo hizo el equipo de QA: un tester veterano, un diseñador de sistemas y un veterano del AoE4. Cada mecánica se midió en una partida armada a mano, sin ventana y con la API de la simulación. Se midió el efecto de verdad: unidades que caminan, pelean, juntan y construyen. Leer los datos no alcanzaba. La prueba nueva, reutilizable, es `tests/mecanicas.gd`: 55 controles, todos OK ([salida](mecanicas.txt)).

## El Qhapaq Ñan: medido, rehecho y medido otra vez

### Lo que había (medido)

| Prueba | Antes |
|---|---|
| Velocidad sobre el tramo | +35 % (121 → 163) |
| A 1, 2 o 3 casillas del tramo | **+0 %**: el camino tiene una casilla de ancho y había que pisarla justo |
| ¿El buscador de caminos lo prefiere? | **No**: desde 1 o 3 casillas del tramo, 0 pasos sobre el camino |
| Formación de 12 por el camino | **236 ticks, igual que sin camino**: la formación va al paso del más lento y los costados no pisan el tramo |
| Enemigo sobre el camino | +34 %: acelera a cualquiera |
| ¿Se rompe? | Sí, pero solo con orden directa. Un guerrero tarda 31 s por tramo. No se veía el daño y un tramo roto no cambiaba nada alrededor |

Era el «roto» más claro de la revisión. El bono existía, pero la tropa no lo tomaba sola y la formación no lo aprovechaba.

### Lo que quedó

- **Banda de influencia.** El bono vale sobre el tramo y a 1–3 casillas de cada lado, según la edad (`modulos.caminos.por_edad[].banda`). Se pinta como una orilla de tierra pisada hasta donde llega.
- **El buscador lo toma solo.** `SimMap._road_route` se fija si hay un tramo útil cerca del origen y otro cerca del destino. Si lo hay, busca la ruta que sube al camino, lo sigue (Dijkstra sobre los tramos) y baja. La usa si le gana un 5 % a la directa (`reglas.movimiento.camino_ruta`). No da vueltas en los viajes cortos. El A* con pesos no servía: su heurística no admite casillas más baratas que 1.
- **La formación marcha al paso del camino.** El bono se mira en el ancla del grupo, no en cada soldado (`SimMods.speed_en`, `SimGroups`).
- **Solo para el dueño y sus aliados (C-144 b).** El enemigo no se acelera ni lo busca. Las mejoras propias (Kallanka real +20, Q'eswa chaka +5) siguen siendo del dueño.
- **Destruible y dañable, como los acueductos bizantinos.** Cada tramo tiene vida y la vida crece con la edad.
  - Un tramo bajo el 50 % de vida (`corte_pct`) **corta el paso rápido** en su banda.
  - Si lo destruyen, queda el **escombro**, que sigue cortando hasta que lo rehacen.
  - Un runa lo repara con clic derecho y el paso vuelve.
  - El tramo dañado pierde las losas y el escombro se ve como tierra revuelta.
  - No es blanco automático, así que el ejército no pierde tiempo rompiendo caminos solo.
  - El clic derecho del rival sobre el camino es «atacar» a propósito (C-147 a), con el cursor de atacar y el aviso «Rompiendo el camino enemigo…».
- **Crece con la edad, solo (sin investigar).** Se eligió así porque el camino es la identidad del pueblo. Una mejora más en la qollqa sería otra tarea para un pueblo que ya tiene que atender mit'a, caminos y talleres. Además, así funciona la arquitectura por edad del AoE4. Todo está en `modulos.caminos.por_edad`:

| Edad | Aspecto (`arte_piezas.json → caminos.inca_N`) | Bono | Banda | Vida del tramo | Además |
|---|---|---|---|---|---|
| I | Senda de tierra pisada | +25 % | 1 | 200 | — |
| II | Camino con cordón de piedra y tierra adentro | +30 % | 2 | 250 | aldeano cargado +15 % más |
| III | Empedrado de losas con desagüe al costado | +35 % | 2 | 350 | ídem |
| IV | El Qhapaq Ñan entero: más ancho, piedra canteada grande y desagüe | +45 % | 3 | 500 | ídem; la gente propia fuera de combate sana 2 por segundo en el camino (el abasto de los tambos) |

- **Señal sutil, como en `proceso/101`.** La tropa propia que va más rápido por el camino deja detrás dos trazos cortos de pincel, del color del polvo, que nacen transparentes (`interfaz.json → indicadores.camino`).
- **Todos los números están en los datos:** `reglas.movimiento.camino_banda`, `camino_ruta`, `modulos.caminos.por_edad`, `corte_pct`, `arte_piezas.json → caminos` e `interfaz.json → indicadores.camino`.

**Medido después:**
- **Bono y banda por edad:** I +25 % a 1 casilla, II +30 % a 2, III +35 % a 2, IV +45 % a 3. Una casilla más afuera, nada.
- **Viaje real:**
  - Un guerrero que sale a 4 casillas del camino llega en 194 ticks en vez de 227.
  - Una formación de 12 llega en 189 ticks en vez de 236.
  - Desde 3 casillas, 24 de los 30 pasos van sobre el camino.
  - El enemigo da 0 pasos sobre el camino.
- **Daño y reparación:** un guerrero enemigo lo deja bajo la mitad en 16 s, y desde ahí el bono cae a 0. Rompe el tramo en 31 s. Rehecho, el bono vuelve, y un runa repara el tramo roto.
- **Costo:** una partida de IA inca de 15 minutos gasta 2,9 ms por tick, con 79 búsquedas por camino. `bench`: 5,1 ms de promedio con 200 unidades, igual que antes.

### Las cuatro edades y el tramo roto

En cada captura, la tropa de arriba sale a 2 casillas del camino y lo toma sola. La de la derecha va lejos de él y queda atrás (`--demo=camino --edad=N`).

![Edad I: senda de tierra](camino_edad1.jpg)
*Edad I: senda de tierra pisada.*

![Edad II: cordón de piedra](camino_edad2.jpg)
*Edad II: cordón de piedra con tierra adentro; detrás de la tropa se ven los trazos de la estela.*

![Edad III: empedrado con desagüe](camino_edad3.jpg)
*Edad III: empedrado de losas con desagüe al costado.*

![Edad IV: el Qhapaq Ñan entero](camino_edad4.jpg)
*Edad IV: más ancho, de piedra canteada grande; la tropa ya va por la mitad.*

![Tramo roto y escombro](camino_roto.jpg)
*Arriba, un tramo destruido: queda el escombro de tierra revuelta y el corte. Abajo, un tramo bajo la mitad de vida: pierde las losas (se ve la tierra) y su barra de vida.*

**Historia.** Lo documentado en `docs/investigacion/tawantinsuyu.md` (Hyslop 1984; UNESCO):
- tambos a una jornada de marcha;
- puentes colgantes;
- chaski que llevaban información, no tropa;
- en el camino importaba la reposición, no correr.

El juego lo usa así:
- la curación de la IV es «el abasto de los tambos»;
- el chaski sigue siendo la mejora de visión.

Que el camino pase de tierra a empedrado con la edad **es una abstracción del juego**, como la arquitectura por edad. El camino real cambiaba con el terreno, no con el tiempo: empedrado y con desagüe en la sierra, escalinatas en las laderas, tierra con muretes en el desierto (Hyslop [verificar capítulos]). Las escalinatas no están pintadas.

## Tabla de mecánicas

Estados:
- **OK**: hace lo que dice.
- **flojo**: funciona, pero casi no se nota.
- **roto**: no funciona o se aparta del diseño.
- **poco claro**: funciona, pero nada en la interfaz ni en el mundo lo muestra.

| Mecánica (pueblo) | Diseño y datos | Medido | Estado | Arreglo o recomendación |
|---|---|---|---|---|
| Qhapaq Ñan, velocidad (inca) | «acelera a quien lo transite», +35 % | +35 % solo en la casilla exacta; formación +0 % | **roto** → OK | Banda, ruta y ancla del grupo (arriba) |
| Qhapaq Ñan, el buscador (inca) | — | 0 pasos sobre el camino | **roto** → OK | `SimMap._road_route` |
| Qhapaq Ñan, el enemigo (inca) | Investigación M4: «también al enemigo» | +34 % al rival | decidido | C-144 b: solo dueño y aliados |
| Qhapaq Ñan, destruirlo (inca) | «cortar caminos frena todo» | Se rompía con orden (31 s), sin efecto alrededor ni daño visible | **poco claro** → OK | Corte, escombro, reparar, daño visible, aviso (C-147 a) |
| Qhapaq Ñan, conexión a la capital (inca) | +20 % de producción | 120 unido, 100 suelto | OK | — |
| Mit'a (inca) | 4 por aldeano por minuto en la I, tope 200 + 50 por centro + 100 por qollqa | 39 en 1 min con 10 aldeanos; el tope se respeta | OK | — |
| Taller de tejido (inca) | 30 de mit'a por minuto → 22 de riqueza | 21 por minuto | OK | — |
| Qollqa (inca) | «leva escuadrones al instante» | Entrenaba la awqa en 5 s | **roto** → OK | C-146 a: `entrena_pct` 900, 0,5 s |
| Kallanka real (inca) | +20 en el camino, sana la tropa | +20 medido (121 → 175 en la I) | OK | — |
| Fama (Palmares) | Centro 30 por minuto | 31 | OK | — |
| Mocambo de guerra (Palmares, II) | «+1 de ataque» | No lo daba | **roto** → OK | C-146 a: +1 (11 → 12) |
| Ruka (mapuches) | Recibe los cuatro recursos, refugia a 5 | Depósito de los cuatro, guarnición 5 | OK | — |
| Relevo (mapuches) | Sana 5 % por segundo tras 6 s fuera de combate | +24 en 10 s (esperado ~24) | OK | — |
| Lof (mapuches) | Cada lof encarece el siguiente un 45 % | 150 → 217 de madera | OK | — |
| Arreo (mapuches) | Atacar la casa enemiga trae ganado | 3 cabezas en 60 s | OK | — |
| Sigilo y emboscada (guaraníes) | Oculto junto al monte; primer golpe +50 % | El rival a más de 3000 no lo elige; 100 → 150 | OK, **poco claro** | Es solo un filtro de blancos y no afecta la niebla. Recomendado: que el oculto se vea en el mundo (un velo en la figura) |
| Potirõ (guaraníes) | «cada aldeano de más suma 8 %; en los demás pueblos, cada uno suma menos» | 4 juntos: ×1,24, contra ×2 en los demás pueblos (**al revés**) | **roto** → OK | Sobre la regla común: ×2,48 (C-145; falta el torneo) |
| Riego en la roza (guaraníes) | Riego I–III, +20/+20/+15 % a las granjas | La roza tiene tasa propia: **sin efecto** | **roto** → OK | La roza suma la tasa de las granjas: 95 → 111 de alimento en 2 min |
| Tasa «*» (hito económico, Pacto de Cucaú) | «Toda la recolección» | No llegaba a la carne ni a la yerba | **roto** → OK | Ya suma `carne` y `yerba` |
| Defensa de altura (Etiopía) | −25 % al que pega desde abajo | 100 → 75 | OK | — |
| Iglesia (Etiopía, II) | «aloja 10» | No tenía guarnición | **roto** → OK | C-146 a: refugio de 10, sin flechas |
| Remonta (Etiopía, II) | «jinetes más rápidos» | Solo los entrenaba más rápido | **roto** → OK | C-146 a: +10 % de velocidad a los jinetes nobles y a la caballería (189 → 207); efecto `velocidad_pct` por `tipos` |
| Defensa del centro | 2 flechas + 1 por alojado, con tope | 2 → 8 con 6 adentro | OK | — |
| Boleadoras | El blanco anda al 55 % | 157 → 86 | OK | — |
| Galgas | En el llano, la mitad | 50 % | OK | — |
| Carga de los montados | +10 y frena; el lancero plantado la anula y devuelve | +10; el jinete pierde 19 | OK | — |
| Sitio sagrado | Lo toma el guía en la II, no en la I ni un guerrero | Dueño 0 en 20 s (`sitios.gd`: OK en todas) | OK | — |
| Adarve, mantelete, antorcha, ingenieros, asedio de campo | `proceso/97` | `asedio.gd`: 59 controles OK | OK | — |
| Saberes de los seis pueblos | `proceso/26` | `saberes.gd`: 203 controles OK | OK | — |
| Hitos únicos (36) | `docs/diseno/31` | `hitos_unicos.gd`: 245 controles OK | OK | Las cuatro promesas sin cumplir, arriba |
| Comercio | Más lejos, más gana; espera a distancia segura | `comercio.gd`: 52 controles OK | OK | — |
| Maravilla | 15 min, efectos por pueblo | `maravilla.gd`: OK | OK | — |
| Pacto, liberación, tratado oromo, reparar, decaimiento de la captura | `proceso/53` | `respuestas_mecanicas.gd`: OK | OK | — |
| Jugabilidad (formaciones, auras de los hitos) | `proceso/21` | `jugabilidad.gd`: OK | OK | — |

## Lo que queda para el autor (más grande)

1. **La IA inca casi no aprovecha el camino** (informe para `proceso/103`; no se tocó `src/sim/sim_ai*`). Traza tramos como conectores, de la capital al primer edificio desconectado, no como rutas por donde marcha. En 15 minutos de IA contra IA, 79 búsquedas encontraron caminos cerca y solo 2 rutas por camino convinieron. Además:
   - no repara los tramos rotos;
   - el rival nunca los corta adrede (no son blanco automático y no tiene una orden para eso).

   Recomendado:
   - trazar el camino hacia el frente y los sitios;
   - una regla de la IA rival: cortar el tramo de la conexión con la capital cuando incursiona;
   - que los runa ociosos reparen los tramos bajo el corte.
2. **Balance:** el potirõ arreglado (×2,48 con 4), las cuatro promesas de los hitos y el camino por edad (+25 a +45 %, banda ancha, curación en la IV) piden el torneo del hito. No se corrió acá porque hay torneos de otros equipos en marcha.
3. **El sigilo es invisible.** Solo filtra los blancos del rival; ni el dueño ve que su gente está oculta. Recomendado: un velo sutil sobre la figura oculta.
4. **`cantidad_pct` solo vale para las granjas nuevas** (las que ya están no cambian), y **la trepanación no vale con el pisotón ni con el daño de área**. Son detalles: se anotan.
5. **Las escalinatas en las laderas** (III y IV) no están pintadas. Haría falta mirar la pendiente en el sombreador del suelo.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/mecanicas.gd` (nueva) | 55 OK ([salida](mecanicas.txt)) |
| `test_determinism` | OK, hash **827098674** (igual: la partida de la prueba no tiene incas ni los pueblos tocados) |
| Partida de IA inca contra guaraní, 15 min, cerro (dos iguales) | Determinista; hash 3177105019 → **2420233099** (cambia: el camino por edad, la ruta y la ancla del grupo) |
| `bench` | 5,11 ms de promedio con 200 unidades (antes, 5,47) |
| `civ_smoke`, `campaign_smoke`, `guardado` | OK |
| `asedio`, `saberes`, `hitos_unicos`, `comercio`, `maravilla`, `respuestas_mecanicas`, `sitios`, `jugabilidad` | OK |
| Autotest con ventana, `--civ=tawantinsuyu --terreno=cerro` | AUTOTEST: OK, 270 controles, sin `SCRIPT ERROR` |

Cambian las partidas con incas (el camino), con guaraníes (el potirõ y el riego), con Etiopía (la Iglesia y la Remonta), con Palmares (el Mocambo de guerra y la tasa «*») y con el hito económico común.

## Tropiezos

- La primera prueba de la mit'a dio 0: las casas que la prueba pone lejos no eran capital, así que el jugador quedaba derrotado y no juntaba nada.
- El primer intento de pintar el cordón de piedra (edad II) hacía cruces de piedra en las uniones entre tramos. Se arregló: ahora cada píxel toma el borde del tramo más cercano, no el máximo de todos.
- La orilla de tierra con la fuerza de la primera versión tapaba todo el pasto de la banda. Ahora es un 7 % del canal: se ve en manchas sueltas.
- Una ruta inca de 4 casillas de rodeo no paga en la I (+25 %). Está bien así: la prueba del viaje se hace en la III.

## Commits

- Proceso 111: revisión de mecánicas medidas en el juego (`tests/mecanicas.gd`), el Qhapaq Ñan rehecho (banda, ruta, formación, solo propio y aliado, destruible con corte y escombro, por edad con cuatro aspectos), potirõ, riego en la roza, tasa «*» y las cuatro promesas de los hitos (C-144 a C-147).

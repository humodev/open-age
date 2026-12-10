# 97 · Murallas, asedio de campo y carga (oleada 2, parte 2)

> **Pedido (2026-12-10):** lo que quedaba de `docs/diseno/30` con las respuestas del autor: **B1** (C-130 a, gente sobre la muralla: adarve visible), **B2** (C-131 a, ingenieros de asedio: la infantería arma el ariete en el campo; incas y guaraníes, un mantelete), **A4** (C-128 a, carga de caballería; el elefante de guerra pisotea) y **A5** (C-129 b, aceleración y frenado para todos, a pie casi inmediata). B1 y B2 juntas, como pedían los expertos. Además, **C-135** («Veamos cómo es en AoE… ¿Qué tendría más sentido para nosotros?»: la antorcha) y la **IA que defiende sus campamentos** y sale contra el ariete (`docs/diseno/32`, N3). Animación de la carga, del pisotón, de la gente en el muro y del asedio en obra.
>
> **Orden:** un agente de rendimiento estaba cambiando el movimiento (`proceso/89`). Primero lo que no toca el movimiento (B1, B2, antorcha, IA); la carrera de la carga y la aceleración, después de juntar con `main`.
>
> **Quiénes:** el equipo de batalla. **V**, veterano competitivo de AoE4; **A**, analista de esports; los **historiadores**; y la parte de **animación** del equipo de arte. Voces simuladas, como en `proceso/84`.

## Resultado

Muralla etíope con jabalineros y lanceros en el adarve; la infantería guaraní arma el **mantelete** (la obra se levanta como la máquina misma) y asalta la puerta detrás de él:

![Muralla etíope y mantelete guaraní](img/tira_muralla.jpg)

Pirca inca con honderos arriba; los lanceros etíopes arman el **ariete de campo** y van a la puerta:

![Pirca y ariete de campo](img/tira_pirca_ariete.jpg)

FASE2_IMAGENES

### Casos dirigidos (`tools/murallas_asedio.gd`, sin IA)

| Caso | Sin | Con |
|---|---|---|
| Muro de Ayutthaya, 8 arqueros contra 8 arqueros, 60 s | abajo: defensores vivos 0/8, atacantes muertos 5/8 | **arriba: vivos 2/8, muertos 8/8** |
| Lo mismo con 6 de infantería que le pegan al muro | abajo: 0/8, muertos 2/14 | arriba: 0/8, muertos 5/14 (los de arriba le tiran a la infantería del pie y los arqueros rivales tiran libres) |
| Puerta: 4 lanceros etíopes contra 1 ariete y 4 guerreros mapuches | abajo, detrás de la puerta: lanceros muertos 4/4, guerreros muertos 0/4, puerta en 40 | **arriba de la puerta: lanceros vivos 4/4, guerreros muertos 4/4**, puerta en 64, ariete en 112/340 |
| 2 arietes de campo y 6 guerreros guaraníes contra la puerta, 6 arqueros etíopes arriba, 90 s | sin mantelete: puerta rota a los 67 s, 3/6 guerreros vivos, 579 de daño recibido | **con mantelete: rota a los 51 s, 5/6 vivos, 359** |
| Armar en el campo, 4 lanceros | sin la mejora: no hay obra | ariete de campo en 15 s (Etiopía); mantelete en 10 s (Tawantinsuyu) |
| Antorcha, 90 s (C-135) | 6 jinetes al centro: 1044 · a una casa: cae a los 29 s · 6 guerreros al centro: 519 · 6 honderos: 69 | 1044 · **casa a los 15 s** · 692 · 69 |
| Centro vacío de `proceso/86` (`tools/defensa_centro.gd --tipo=jinete --n=6`) | 1524 de vida en 90 s | **1524** (con 10 adentro: los 6 muertos en 77 s, −876) |
| IA · campamento con puesto, 4 jinetes | aldeanos vivos 2/8 | **7/8**, 3 en el puesto, 3 soldados mandados, los 4 jinetes muertos |
| IA · ariete contra un almacén, 8 aldeanos y sin tropa | almacén destruido | **ariete quemado a los 16 s**, almacén entero |
| IA · adarve con amenaza | 0/6 suben | 6/6 suben |

Salidas: [fase 1](pruebas/casos_fase1.txt), [antorcha antes](pruebas/antorcha_antes.txt), [centro antes](pruebas/defensa_centro_jinetes_antes.txt), [centro ahora](pruebas/defensa_centro_jinetes_ahora.txt)FASE2_SALIDAS.

FASE2_TABLAS

## La revisión del panel

**V (veterano):** «La muralla ya no es un tapón: arriba, ocho arqueros le ganan a ocho de abajo sin perder la mitad, y cuatro lanceros parados sobre la puerta matan a los que escoltan al ariete. Eso pide asedio, y ahora el asedio está en la II sin taller: cuatro de a pie arman un ariete en quince segundos. El mantelete se nota: la puerta cae 16 s antes y llegan cinco de seis. Las dos juntas, como se pidió.»

**A (analista):** «La tortuga tenía el 70 % en `proceso/69` sin rompe-muros temprano; con B1 sola se iba arriba. Con Ingeniería de asedio el rush y el castillo rápido tienen una respuesta de 75 + 75 y 150 de madera. Lo que miro en el torneo: que la tortuga no suba y que el hostigador baje (la IA ya refugia a los del campamento y manda tres soldados). La antorcha no mueve el centro (1524 en 90 s, igual), mueve las casas: el hostigador montado quema la economía de madera el doble de rápido, y eso hay que mirarlo junto con los campamentos.»

**Historiadores:** «Adarve solo donde hay muro de piedra: pircas de los pukaras, muros de amba, kamphaeng de ladrillo [verificar en las fichas]. Los de empalizada no suben, pero tiran desde la cerca (la Cerca do Macaco, 1694; las trincheras de tacuara de las misiones; las palizadas de los fuertes de frontera que enfrentaban los mapuches) [verificar]. No inventamos un ariete inca: el mantelete es el escudo grande de los asaltos a las pukaras [verificar]. Para la antorcha, el material y no la clase: el malón quemaba estancias y fuertes de madera; la piedra no arde con una tea.»

**Animación:** «La gente arriba se dibuja al alto del muro de su estilo (pirca 1,1 m de paso de ronda, kamphaeng 1,45, torre +0,4) y mira al blanco como en el suelo. La obra de campo no es un cimiento: es la máquina misma (el ariete o el mantelete de cañas) que sube por cortes mientras los soldados trabajan. El mantelete es nuevo: nueve cañas atadas, inclinadas hacia adelante, con la franja del equipo arriba.»

FASE2_PANEL

## Cómo se hizo

### B1 · Adarve (`src/sim/sim_muro.gd`, `reglas.adarve`)

- Los tramos con `adarve` (muralla 2, puerta de piedra 2, torre de muralla 3 lugares) se suben con clic derecho: la orden es `GARRISON` con el tramo de blanco; camina hasta el pie (`subir_alcance`) y queda **parada en el tramo** (`SimEntity.muro`, la lista `adarve` del tramo), a la vista, con cuatro lugares fijos dentro de la casilla.
- Arriba no corre la máquina de estados: `SimMuro.paso` la hace caminar por la cadena o pelear. **Caminar por el muro:** búsqueda en anchura sobre las casillas de los tramos propios (8 vecinos, orden fijo, `busca_tramo` casillas de tope), sin otro mapa de caminos; pasa de un tramo al otro a su velocidad.
- **Órdenes a quien está arriba** (`SimMuro.preparar`, antes del `match` de `_apply`): mover o clic derecho en un tramo unido, camina por el muro; clic derecho en un enemigo, lo toma desde arriba; cualquier otra cosa, baja del lado del destino y sigue con la orden.
- **Bonos:** la distancia, +`alcance_extra`; recibe `recibe_distancia_pct` de la distancia y `recibe_asedio_pct` del asedio. El cuerpo a cuerpo de abajo no la elige en `find_enemy` y, si se la mandan, le pega al tramo. El de arriba pega a los del pie a `cuerpo_alcance` del centro del tramo con `cuerpo_pct` del golpe (defiende la puerta).
- **Cae el tramo:** bajan a una casilla libre de al lado con `cae_pct` de daño. Quien está arriba no entra en la separación.
- **Tiro desde la cerca** (`tiro_cerca` en mapuches, guaraníes y Palmares): la distancia propia junto a una empalizada o puerta de madera propia que queda entre ella y el tirador (producto escalar entero) recibe `recibe_distancia_pct`.

### B2 · Ingenieros de asedio (`reglas.ingenieros`, `tecnologias.json → ingenieria_asedio`)

- Mejora de la II en el cuartel. Con ella, la tropa de a pie de cuerpo a cuerpo (`choque` y `linea`, sin montados ni elefantes) tiene **Armar** en su grilla (casilla 11): pone la obra (`obra_ariete` u `obra_mantelete` según `obra_campo` del pueblo) y la levantan los soldados, con el mismo rendimiento decreciente que los aldeanos. Al terminarla, se vuelve la unidad (`se_arma`). Los aldeanos no la ponen.
- **Ariete de campo** (`ariete_campo`): el común, 150 de madera, 340 de vida. **Mantelete**: no pega, armadura de distancia 10; la gente propia a `mantelete.radio` con el mantelete del lado del tirador recibe `recibe_pct`.

### C-135 · Antorcha (`reglas.antorcha`, propuesta para confirmar)

Ver la nota en `proceso/CONSULTAS.md` (C-135). En `_hit`: contra un edificio, el cuerpo a cuerpo (y el aldeano) pega su antorcha (`por_edad`, por `material_pct`, sin la armadura); los tramos de piedra no arden; el aldeano quema el asedio con `aldeano_asedio`.

### IA (`src/sim/sim_ai_muro.gd`)

- **Adarve** (`ia_adarve`): con una amenaza, la distancia cerca sube a los tramos con lugar junto a la amenaza; mientras dure, no la sacan a perseguir; baja con la oleada siguiente.
- **Asedio de campo** (`ia_asedio_campo`): si el rival tiene 8 o más tramos, puertas o empalizadas, compra la mejora y arma hasta 2 piezas junto al punto de reunión antes de salir (la oleada espera hasta 45 s).
- **Campamentos** (`ia_campamentos`, N3): con enemigos junto a un puesto de vigía, los aldeanos de ese campamento se refugian en el puesto y van 3 a 5 soldados; con la calma, salen y vuelven.
- **Contra el ariete** (`ia_contra_ariete`, N3): un ariete pegándole a un edificio propio sin tropa propia cerca recibe hasta 8 aldeanos que lo queman.

FASE2_COMO

## Tropiezos

- **La «carga» ya existía:** `carga` era la capacidad del aldeano (`unidades.json`); la carga de caballería se llama `carga_monta`. La campaña lo mostró con nueve errores de guión.
- **Los casos sin edificios pierden:** en las pruebas armadas a mano, un jugador sin edificios que cuenten queda derrotado y la simulación ignora sus órdenes (la caminata por el muro «no andaba»). Las pruebas ponen una casa con `capital` o usan `sin_base_inicial`.
- **El guerrero etíope es el jinete noble:** el primer caso de «armar» no armaba nada porque mandaba a jinetes. Se arma con lanceros.
- **La cola de mejoras pendientes** no es un arreglo: `asedio_campo` la casteaba y la IA se cortaba en `civ_smoke`.
- La primera medición del centro con la antorcha renombrada en `reglas.json` se colgó por el `class_name` nuevo sin importar: `defensa_centro.gd` ganó `--sin_antorcha`, que no toca los datos del disco.
FASE2_TROPIEZOS

## Pruebas

FASE2_PRUEBAS

## Archivos

- `src/sim/sim_muro.gd` (nuevo): adarve, tiro desde la cerca, ingenieros, mantelete, antorcha. `src/sim/sim_ai_muro.gd` (nuevo): la IA. `src/sim/sim_carga.gd` (nuevo): carga, pisotón, aceleración.
- `src/sim/sim.gd`: ganchos en `_apply`, `_update_unit`, `_cmd_target`, `_do_garrison`, `reach_of`, `_do_attack`, `find_enemy`, `_hit`, `_kill`, `_complete`, `_do_build`, `_cmd_build`, `_separate`, `state_hash`FASE2_SIM. `src/sim/sim_entity.gd`: `muro`, `adarve`, `carga_d`, `vel`. `src/sim/sim_ai.gd`: llamadas al módulo.
- `data/reglas.json`: `adarve`, `tiro_cerca`, `ingenieros`, `mantelete`, `antorcha`, `carga`, `aceleracion`, `ia_adarve`, `ia_asedio_campo`, `ia_campamentos`, `ia_contra_ariete`. `data/edificios.json`: `adarve` en las piezas de piedra, `obra_ariete`, `obra_mantelete`. `data/unidades.json`: `ariete_campo`, `mantelete`. `data/tecnologias.json`: `ingenieria_asedio`. `data/civs/*`: `obra_campo`, `tiro_cerca`, `carga_monta`, `pisoton`.
- `src/game/controller.gd`: botón Armar y su colocación, cursor de subir. `src/game/world_view.gd`: alto del adarve, la obra como máquina, efectos de la carga. `src/game/civ_meshes.gd`: mantelete y ariete de campo. `src/game/cuadrupedo_animado.gd`: la lanza baja en la carrera. `data/vista_combate.json` (`adarve`, `carga`), `data/arte_animaciones.json` (`montados.carga_lanza_d`).
- `tools/murallas_asedio.gd` (nuevo), `tools/defensa_centro.gd` (`--sin_antorcha`), `tools/aldeanos_animados.gd` (`--modo=muralla`FASE2_MODOS), `tests/asedio.gd` (§8).

## Commits

- Los de esta etapa en la rama del agente: «Proceso 97 (en curso): …» y el final con este README.

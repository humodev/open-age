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

**Carga** (A4): ocho kona montados mapuches al galope contra diez guerreros de Palmares; la lanza baja en la carrera, el polvo y el golpe fuerte al chocar (nueve cargas de diez):

![Carga mapuche](img/tira_carga.jpg)

**Pisotón** del elefante de guerra de Ayutthaya (el elefante del rey no lo tiene): llega, pisotea en una casilla alrededor y sigue:

![Pisotón](img/tira_pisoton.jpg)

### Casos dirigidos (`tools/murallas_asedio.gd`, sin IA)

| Caso | Sin | Con |
|---|---|---|
| Muro de Ayutthaya, 8 arqueros contra 8 arqueros, 60 s | abajo: defensores vivos 0/8, atacantes muertos 4/8 | **arriba: vivos 2/8, muertos 8/8** |
| Lo mismo con 6 de infantería que le pegan al muro | abajo: 0/8, muertos 1/14 | arriba: 0/8, muertos 5/14 (los de arriba le tiran a la infantería del pie y los arqueros rivales tiran libres) |
| Puerta: 4 lanceros etíopes contra 1 ariete y 4 guerreros mapuches, 60 s | abajo, detrás de la puerta (salen a pelear): lanceros muertos 4/4, guerreros muertos 1/4, puerta en 1223, ariete entero | **arriba de la puerta: lanceros vivos 4/4, guerreros muertos 4/4**, ariete en 70/340 (la puerta cae a los 64 s) |
| 2 arietes de campo y 6 guerreros guaraníes contra la puerta, 6 arqueros etíopes arriba, 90 s | sin mantelete: puerta rota a los 49 s, 1/6 guerreros vivos, 794 de daño recibido | **con mantelete: rota a los 49 s, 5/6 vivos, 350** |
| Armar en el campo, 4 lanceros | sin la mejora: no hay obra | ariete de campo en 16 s (Etiopía); mantelete en 11 s (Tawantinsuyu) |
| Antorcha, 90 s (C-135) | 6 jinetes al centro: 1044 · a una casa: cae a los 29 s · 6 guerreros al centro: 519 · 6 honderos: 69 | 1036 · **casa a los 15 s** · 688 · 73 |
| Centro vacío de `proceso/86` (`tools/defensa_centro.gd --tipo=jinete --n=6`) | 1524 de vida en 90 s | **1524** (con 10 adentro: los 6 muertos en 77 s, −876) |
| IA · campamento con puesto, 4 jinetes | aldeanos vivos 1/8 | **7/8**, 3 en el puesto, 3 soldados mandados, los 4 jinetes muertos |
| IA · ariete contra un almacén, 8 aldeanos y sin tropa | almacén destruido | **ariete quemado a los 16 s**, almacén entero |
| IA · adarve con amenaza | 0/6 suben | 6/6 suben |

Salidas: [todos los casos, al final](pruebas/casos.txt), [la fase 1, antes de la aceleración](pruebas/casos_fase1.txt), [antorcha antes](pruebas/antorcha_antes.txt), [centro antes](pruebas/defensa_centro_jinetes_antes.txt), [centro ahora](pruebas/defensa_centro_jinetes_ahora.txt), [carga antes](pruebas/carga_antes.txt), [carga ahora](pruebas/carga.txt).

### Carga y aceleración (`tools/murallas_asedio.gd --caso=carga`, edad III, 60 s)

| 10 contra 10 | Antes (sin carga ni aceleración) | Ahora |
|---|---|---|
| Kona montado contra lanceros | vivos 0 contra 7, 23 s | **0 contra 10**: 8 cargas frenadas por los lanceros, que devuelven el golpe |
| Kona montado contra guerreros | 7 contra 0, 27 s | 7 contra 0, 27 s, **9 cargas** |
| Jinete noble etíope contra lanceros | 0 contra 5, 26 s | 0 contra 6, 24 s, 8 frenadas |
| Jinete noble etíope contra guerreros | 7 contra 0, 26 s | **8 contra 0, 25 s**, 8 cargas |
| 4 elefantes de guerra contra 10 guerreros | 3 contra 0, 39 s | 3 contra 0, **31 s**, 3 pisotones |

El triángulo se marca más: el lancero ya no solo gana, sale entero; el jinete contra la infantería que no es lancera llega con el golpe de la carga. El elefante gana igual, más rápido.

### Movimiento (`tests/movimiento_qol.gd --estricto`)

**MOVIMIENTO: OK** con la aceleración para todos. Los casos de combate: `choque_frontal_40` vaivénL 16,5 (tope 20; `proceso/84`: 9,2), deriva 2,7; `rodear_12` pegan 12/12, 4 a la vez; `formacion_suelta` suelta 0,0 s, primer golpe del jinete 12,1 s (antes 12,0) y del guerrero 14,8 s (igual). La primera versión (a pie 50 % por tick y al 70 % en el giro) dejaba el choque en 18,6 y el rodeo en 52,7 de vaivén: a pie quedó en 60 % y 85 %, «casi inmediata». [Salida](pruebas/movimiento.txt).

### Rendimiento y hash

- `bench` (200 peleando): **4,46 ms** por tick, peor 59,6 (`proceso/89`: 4,11). [Salida](pruebas/bench.txt).
- `test_determinism`: **OK, hash 827098674** (antes 599034214). Cambia por la aceleración (todos los pasos), la carga y la antorcha.

### Torneo corto (`tests/torneo.gd -- --minutes=30 --seeds=2`, 30 partidas, 3 partes)

«Antes» es el mismo código con `--sin=antorcha,carga,aceleracion,tiro_cerca,ia_adarve,ia_asedio_campo,ia_campamentos,ia_contra_ariete` (la opción nueva del torneo: juega sin esas claves de `reglas.json`), con las mismas semillas.

| Pueblo | Antes | Después |
|---|---|---|
| Ayutthaya | 40 % | 30 % |
| Etiopía | 70 % | 60 % |
| Guaraníes | 50 % | 50 % |
| Mapuches | 60 % | 50 % |
| Palmares | **10 %** | **40 %** |
| Tawantinsuyu | 70 % | 70 % |
| Por destrucción | 9 de 30 (minuto 25,2) | 8 de 30 (minuto 22,9) |

Nada se da vuelta; Palmares sube tres partidas (su distancia tira desde la cerca y la IA cuida los campamentos con puesto), los demás se mueven una. Con diez partidas por pueblo es poco: el torneo del hito, con las herramientas de diversidad (`proceso/96`), dirá qué plan gana. [Resumen](pruebas/torneo_resumen.txt), [antes](pruebas/torneo_antes_0.txt) ([1](pruebas/torneo_antes_1.txt), [2](pruebas/torneo_antes_2.txt)), [después](pruebas/torneo_despues_0.txt) ([1](pruebas/torneo_despues_1.txt), [2](pruebas/torneo_despues_2.txt)); y el de la fase 1, antes de juntar con `proceso/89` ([0](pruebas/torneo_fase1_0.txt), [1](pruebas/torneo_fase1_1.txt)).

## La revisión del panel

**V (veterano):** «La muralla ya no es un tapón: arriba, ocho arqueros le ganan a ocho de abajo sin perder la mitad, y cuatro lanceros parados sobre la puerta matan a los que escoltan al ariete. Eso pide asedio, y ahora el asedio está en la II sin taller: cuatro de a pie arman un ariete en dieciséis segundos. El mantelete se nota: con la puerta cayendo al mismo tiempo, llegan cinco guerreros de seis en lugar de uno. Las dos juntas, como se pidió.»

**A (analista):** «La tortuga tenía el 70 % en `proceso/69` sin rompe-muros temprano; con B1 sola se iba arriba. Con Ingeniería de asedio el rush y el castillo rápido tienen una respuesta de 75 + 75 y 150 de madera. Lo que miro en el torneo: que la tortuga no suba y que el hostigador baje (la IA ya refugia a los del campamento y manda tres soldados). La antorcha no mueve el centro (1524 en 90 s, igual), mueve las casas: el hostigador montado quema la economía de madera el doble de rápido, y eso hay que mirarlo junto con los campamentos.»

**Historiadores:** «Adarve solo donde hay muro de piedra: pircas de los pukaras, muros de amba, kamphaeng de ladrillo [verificar en las fichas]. Los de empalizada no suben, pero tiran desde la cerca (la Cerca do Macaco, 1694; las trincheras de tacuara de las misiones; las palizadas de los fuertes de frontera que enfrentaban los mapuches) [verificar]. No inventamos un ariete inca: el mantelete es el escudo grande de los asaltos a las pukaras [verificar]. Para la antorcha, el material y no la clase: el malón quemaba estancias y fuertes de madera; la piedra no arde con una tea.»

**Animación:** «La gente arriba se dibuja al alto del muro de su estilo (pirca 1,1 m de paso de ronda, kamphaeng 1,45, torre +0,4) y mira al blanco como en el suelo. La obra de campo no es un cimiento: es la máquina misma (el ariete o el mantelete de cañas) que sube por cortes mientras los soldados trabajan. El mantelete es nuevo: nueve cañas atadas, inclinadas hacia adelante, con la franja del equipo arriba.»

**V, sobre la carga:** «Ahora sí: el jinete llega al galope, baja la lanza y el primer golpe se nota (+10, +12 el färäsäñña y la caballería de las misiones). Contra lanceros plantados es un suicidio, como tiene que ser. La micro es la del AoE4: diez segundos sin pelear y vuelve a cargar; el que retira y vuelve gana.»

**A, sobre la aceleración:** «A pie no se siente (60 % por tick: en dos ticks va a pleno) y el kiteo de la distancia sigue. El montado tarda medio segundo y el elefante casi uno: eso le da espacio a la carga y peso al elefante. El vaivén del choque subió de 9 a 16 (tope 20): lo dejamos anotado para el torneo del hito.»

**Historiadores:** «Cargan los que tenían caballería de choque documentada: la mapuche del XVII, la etíope (jinete noble, färäsäñña, la caballería oromo aliada), la de las misiones y la de Manco después de 1536 [verificar en las fichas]. El elefante de guerra siamés pisotea; el elefante del rey (*chang luang*) es de rango y de ceremonia y no lo hace. Palmares no tiene montados: su respuesta a la carga son los lanceros y, después, los estrepes (E1).»

**Animación:** «La carrera la cuenta la simulación (`carga_d`) y la vista la lee: con 1,5 casillas de carrera hacia el blanco, el jinete pasa a la pose de la lanza baja (la del lancero plantado, `Lanza_firme`) mientras el caballo galopa; al pegar, polvo y el destello fuerte del golpe; el lancero que la frena hace saltar astillas. El pisotón levanta polvo en el círculo. El galope ya salía de la velocidad: con la aceleración, el caballo pasa de paso a galope en vez de arrancar galopando.»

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

### A4 · Carga (`src/sim/sim_carga.gd`, `reglas.carga`, `carga_monta` y `pisoton` en las civs)

- En cada paso propio (`step_toward_speed`), quien tiene `carga_monta` o `pisoton` y va a atacar suma a `carga_d` lo que avanza si el paso va casi derecho al blanco (coseno ≥ 0,9); si se desvía lejos del blanco (a más de `libre_dist`), vuelve a cero; a menos de 2 casillas puede abrirse hacia su puesto alrededor (A2) sin perderla. Parado, se pierde.
- En `_hit`, si la carrera llega a `min_dist` y lleva `recarga_ms` sin pelear: **lancero a pie plantado** (función línea, sin caminar) → la carga se anula y él devuelve su golpe; **elefante de guerra** → pisotón (`pct` de su golpe con su armadura a cada enemigo a `radio` de él, y frenada); los demás → +`extra` al golpe y frenada al blanco. Sucesos `carga`, `carga_frenada` y `pisoton` para la vista.
- El kona de waiki (`carga_golpe`, de `proceso/26`) y el guerrero de gaša siguen con la suya.

### A5 · Aceleración (`SimCarga.vel`, `reglas.aceleracion`)

- Un gancho en `step_toward_speed` (vale también para la marcha en grupo, que pasa la velocidad del grupo): la velocidad actual (`SimEntity.vel`) sube `acel_pct` de la pedida por tick, baja `pierde_pct` por cada tick sin paso propio (frenado), cae a `giro_pct` en un giro más cerrado que `giro_coseno`, y con orden de mover frena al final del camino (`frena_dist`, `frena_pct`). Todo entero; la configuración se lee una vez al crear la partida, así el camino caliente no toca diccionarios de reglas.

## Tropiezos

- **La «carga» ya existía:** `carga` era la capacidad del aldeano (`unidades.json`); la carga de caballería se llama `carga_monta`. La campaña lo mostró con nueve errores de guión.
- **Los casos sin edificios pierden:** en las pruebas armadas a mano, un jugador sin edificios que cuenten queda derrotado y la simulación ignora sus órdenes (la caminata por el muro «no andaba»). Las pruebas ponen una casa con `capital` o usan `sin_base_inicial`.
- **El guerrero etíope es el jinete noble:** el primer caso de «armar» no armaba nada porque mandaba a jinetes. Se arma con lanceros.
- **La cola de mejoras pendientes** no es un arreglo: `asedio_campo` la casteaba y la IA se cortaba en `civ_smoke`.
- La primera medición del centro con la antorcha renombrada en `reglas.json` se colgó por el `class_name` nuevo sin importar: `defensa_centro.gd` ganó `--sin_antorcha`, que no toca los datos del disco.
- **Una carga cada diez:** la primera regla reiniciaba la carrera en cualquier paso torcido, y al llegar todos se abren hacia su puesto alrededor del blanco (A2). Con la «carrera libre» a menos de 2 casillas, cargan 9 de 10.
- **El vaivén del choque, al borde:** la aceleración a pie (50 % y giro al 70 %) subió el vaivén lateral del choque frontal a 18,6 (tope 20) y el del rodeo a 52,7. Con 60 % y giro al 85 % (a pie no se nota) quedó en 16,5 y 10,7.
- **El elefante perdía:** arrancando de cero en cada parada (en el montón se para y arranca todo el tiempo) los 4 elefantes pasaron de ganar 3 a 0 a perder 1 a 4. El frenado pasó a ser una pérdida por tick quieto (`pierde_pct`), no un cero: ganan 3 a 0 en 31 s.
- **El mantelete en el paso:** en el primer caso dirigido, el mantelete se paraba frente a la puerta y los arietes, trabados, se iban a pegarle al muro (la puerta no caía). Va al costado, delante de la infantería.
- **Lanzadores compartidos:** el lanzador de Godot estaba en el scratchpad común y otro agente lo pisó; ahora es privado en el árbol de trabajo (sin subir).

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **827098674** (antes 599034214) ([salida](pruebas/det.txt)) |
| `tests/bench.gd` | 4,46 ms por tick, peor 59,6 ([salida](pruebas/bench.txt)) |
| `tests/movimiento_qol.gd --estricto` | **MOVIMIENTO: OK** ([salida](pruebas/movimiento.txt)) |
| `tests/civ_smoke.gd` | sin errores ([salida](pruebas/civ.txt)) |
| `tests/campaign_smoke.gd` | sin errores ([salida](pruebas/camp.txt)) |
| `tests/asedio.gd` | **ASEDIO: OK**, con la §8 nueva: adarve (subir, alcance, caminar por la cadena, el cuerpo a cuerpo no la elige, lo que recibe, caer), ingenieros, mantelete y antorcha ([salida](pruebas/asedio.txt)) |
| `tests/arte_guerra.gd` | **OK** ([salida](pruebas/arte.txt)) |
| `tests/tutorial_letra.gd` | **OK** los dos: letra gana a las 9:49; el indefenso **ahora pierde** a las 8:18 (la prueba acepta las dos salidas; con la antorcha los saqueadores queman y matan más; ver C-137) ([letra](pruebas/tut_letra.txt), [indefenso](pruebas/tut_indef.txt)) |
| `tests/hitos_unicos.gd` | **FALLAS: 0** ([salida](pruebas/hitos.txt)) |
| `tests/salud_ia.gd` | 3 pueblos con avisos (en la fase 1, 4; `proceso/85`, 4): el ejército del minuto 12 y el mercado, los de siempre ([salida](pruebas/salud.txt), [fase 1](pruebas/salud_ia_fase1.txt)) |
| Autotest con ventana, Etiopía en llano | **AUTOTEST: OK** a la primera ([salida](pruebas/autotest_etiopia.txt)); captura del comienzo revisada |
| Casos dirigidos | ver arriba ([salida](pruebas/casos.txt)) |
| Torneo corto (30 partidas) | ver arriba |

## Archivos

- `src/sim/sim_muro.gd` (nuevo): adarve, tiro desde la cerca, ingenieros, mantelete, antorcha. `src/sim/sim_ai_muro.gd` (nuevo): la IA. `src/sim/sim_carga.gd` (nuevo): carga, pisotón, aceleración.
- `src/sim/sim.gd`: ganchos en `_apply`, `_update_unit`, `_cmd_target`, `_do_garrison`, `reach_of`, `_do_attack`, `find_enemy`, `_hit`, `_kill`, `_complete`, `_do_build`, `_cmd_build`, `_separate`, `state_hash`, `step_toward_speed` (aceleración y carrera de la carga). `src/sim/sim_entity.gd`: `muro`, `adarve`, `carga_d`, `vel`. `src/sim/sim_ai.gd`: llamadas al módulo.
- `data/reglas.json`: `adarve`, `tiro_cerca`, `ingenieros`, `mantelete`, `antorcha`, `carga`, `aceleracion`, `ia_adarve`, `ia_asedio_campo`, `ia_campamentos`, `ia_contra_ariete`. `data/edificios.json`: `adarve` en las piezas de piedra, `obra_ariete`, `obra_mantelete`. `data/unidades.json`: `ariete_campo`, `mantelete`. `data/tecnologias.json`: `ingenieria_asedio`. `data/civs/*`: `obra_campo`, `tiro_cerca`, `carga_monta`, `pisoton`.
- `src/game/controller.gd`: botón Armar y su colocación, cursor de subir. `src/game/world_view.gd`: alto del adarve, la obra como máquina, efectos de la carga. `src/game/civ_meshes.gd`: mantelete y ariete de campo. `src/game/cuadrupedo_animado.gd`: la lanza baja en la carrera. `data/vista_combate.json` (`adarve`, `carga`), `data/arte_animaciones.json` (`montados.carga_lanza_d`).
- `tools/murallas_asedio.gd` (nuevo), `tools/defensa_centro.gd` (`--sin_antorcha`), `tools/aldeanos_animados.gd` (`--modo=muralla` y `--modo=carga`), `tests/torneo.gd` (`--sin`), `tests/asedio.gd` (§8).

## Commits

- Los de esta etapa en la rama del agente: «Proceso 97 (en curso): …» y el final con este README.

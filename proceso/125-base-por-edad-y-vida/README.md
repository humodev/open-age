# 125 · La base que crece por edad y la vida ambiente

## Pedido

Del equipo de arte con los historiadores, ítems 9 («La base que crece por edad y su utilería») y 11 («Vida ambiente») de `docs/analisis/brecha-aaa.md`. Solo imagen y sonido: el hash no cambia.

1. **Que la IV se vea más rica que la I sin mirar el número.** En la III y la IV: techos y muros de mejor material, por pueblo y con fundamento histórico (la cantería fina inca, la paja renovada, la piedra con cal etíope); patios enlosados o empedrados alrededor del centro; más utilería alrededor de cada edificio que se suma con la edad (carros, sacos, leña, vasijas, cercos bajos, secaderos, ropa tendida, puestos de mercado), por pueblo y en los datos; estandartes que se multiplican en los hitos. Medir con capturas de la misma base en la I y la IV.
2. **Vida ambiente:** bandadas que levantan vuelo cuando pasa tropa (solo imagen, semilla propia, fuera del minimapa); humo de los fogones de las casas; aves de corral, perros o cuyes por pueblo cerca de las casas; polvo de viento en los biomas secos; de vez en cuando un aldeano quieto que acomoda la utilería; aleteo con la mezcla del ambiente (proceso/93 y 113). Todo con tope y LOD; el preset bajo sigue rápido.

Base I contra IV de los seis pueblos y una tira de vida ambiente, en JPG de 300 KB o menos.

## Resumen

- **La base crece por edad** (todo en los datos, todo dentro del cuerpo del edificio, que ya se rehacía al subir de edad):
  - **Materiales de la III y la IV** (`data/materiales_edificio.json → por_edad`). Cantería fina en lo estatal inca desde la III, nunca en la casa común. Paja renovada en la IV (Andes, mapuches, Etiopía). Piedra con cal en Gondar. Revoque de cal y teja en los edificios del rey de Ayutthaya. Frentes de tabla guaraníes. Cuatro clases nuevas reusan texturas que ya estaban, con `valor_pct` (se aclaran también de lejos).
  - **Plazas alrededor del centro** (`data/arte_edades.json → plazas`, texturas de `tools/plazas.py`). Losas en los Andes, empedrado en Gondar, ladrillo en Ayutthaya. Tierra barrida y apisonada entre guaraníes, mapuches y en Palmares.
  - **Utilería que se suma con la edad** (`data/utileria.json → por_edad`), en un segundo anillo:
    - nueve piezas nuevas de Blender: puesto de mercado, ropa tendida, secadero, cerco de pirka, leña atada, fardo, manta al sol, hamaca y witral;
    - un montón de vasijas;
    - la casa pasa de 6 a 14 piezas en la IV (~2900 a ~6100 triángulos, una sola llamada de dibujo);
    - con reglas por pueblo: sin rueda fuera de Ayutthaya y Birmania, la manta en lugar de la cuerda en los Andes, la hamaca guaraní, el witral mapuche.
  - **Estandartes que se multiplican** en los hitos (2 en la III, 6 en la IV) y en el centro (+1 y +3), salvo en lo sagrado (`data/arte_estandartes.json → por_edad`).
- **Vida ambiente** (`src/game/vida_ambiente.gd`, `data/vida_ambiente.json`, preset `efectos.*.vida`):
  - **bandadas** en una MultiMesh que bate las alas en el sombreador; se posan en suelo libre de la pantalla y levantan vuelo cuando pasa gente que se ve;
  - **humo de fogones** que atraviesa la paja de las casas más cercanas al centro de la pantalla;
  - **corral** por pueblo: cuyes y patos criollos en los Andes, patos entre guaraníes y tupíes, gallinas en el resto y perros en todos;
  - **polvo de viento** en el altiplano, las mesetas, el valle etíope y las sierras;
  - un **aldeano quieto** que de vez en cuando se agacha a acomodar la utilería;
  - **aleteo** sintetizado (`tools/audio/aleteo.py`) que suena en el bus del ambiente, con su volumen de Opciones.

  Cada cosa tiene un tope por preset (en el bajo, una bandada, dos fogones, cuatro animales y nada de polvo). Nada de esto existe con la cámara lejos (zoom > 62) ni va al minimapa. El azar es propio, con semilla fija.
- **Pruebas:**
  - `test_determinism`: hash **2450488439**, igual que `main` (el de la 117);
  - `civ_smoke` sin errores; `test_paleta` OK;
  - `materiales_utileria` OK, con 19 controles nuevos de la edad;
  - `tools/vida_fotos.gd` (nueva, con ventana) OK en los tres pueblos;
  - autotest con ventana: 264 OK y 0 fallas;
  - `tests/fps_tardio.sh` **falla en esta máquina hoy**: el autor tenía el Age of Empires IV abierto y la GPU estaba al 100 % (`nvidia-smi`; 380–460 ms de GPU por cuadro). El A/B en las mismas condiciones está en el §5.

## 1. Lo que se hizo

### 1.1 Materiales por edad

`MaterialEdificio.edad` es la edad del dueño mientras `WorldView._build_struct` pide el modelo (también los recintos, que arman sus piezas con `glb_edificio`). `clases_de(nombre, edad)` busca el prefijo más largo de `por_edad` y suma las edades de la II a la actual. Un prefijo con `{}` deja el modelo como está: la misión y la tava guaraníes, el ushnu, el rewe, el kraal y el junco.

Las clases nuevas (`paja_nueva`, `palma_nueva`, `piedra_cal`, `revoque_cal`) usan la textura de otra con `textura`. El sombreador suma `valor`: aclara muro o techo también fuera del alcance del detalle, así la cal y la paja nueva se leen de lejos. Con el nivel 0 (preset bajo) no hay capas, como antes.

### 1.2 Utilería por edad

`Utileria.vestir(raíz, e, pueblo, edad)` ahora va dentro del cuerpo del edificio (antes iba en `_settle_building`, una sola vez). Arma lo del papel más lo de `lista_edad`, que acumula de la II a la edad del dueño y aplica las reglas de `cambiar` y `quitar` del pueblo. Las piezas de la edad van en un segundo anillo, 35–95 cm afuera de la huella. Las piezas largas (cercos, puestos, cuerdas, hamacas, telar, secadero) se alinean con el lado. El tope va por preset y por edad (`por_nivel_edad`: en el bajo, 3 → 4). Sigue siendo **una malla por edificio**, compartida por los iguales, con su rango de visibilidad (58).

Piezas nuevas en `tools/materiales/utileria_blender.py`, con las texturas de material que ya tenía el atlas (madera, tela, caña, piedra tosca): el atlas no cambia.

### 1.3 Plazas y estandartes

`BasePorEdad.plaza` pone una calcomanía que solo pinta el suelo, encima de la tierra pisada. Tiene la textura del tipo (`assets/generados/plazas/<tipo>.png` y su relieve) y el tono del pueblo. Crece de la III a la IV (`sale_cm`).

`BasePorEdad.estandartes` planta en la huella, con la media vuelta del modelo, los pendones y banderas de `por_edad` (las piezas de la 121, con tela, emblema y viento).

### 1.4 Vida ambiente

`VidaAmbiente` es un nodo de la vista con dos pasos:

- **`al_tick`**, con la simulación quieta. Copia la gente visible que se movió en los dos últimos ticks (cada 3 ticks), los lugares libres de la pantalla (cada 20) y las casas visibles (cada 25). Lee la niebla del jugador: ni las aves ni los fogones delatan a un enemigo oculto.
- **`paso`**, en el cuadro, sin leer la simulación. Mueve todo.

| Parte | Cómo | Topes bajo · medio · alto |
|---|---|---|
| Bandadas | Una MultiMesh de 50 pájaros con el aleteo en el vértice (`INSTANCE_CUSTOM`). Estados: posada (saltitos), vuela (sube, gira), baja (planea a otro lugar libre a 6–24 casillas), fuera (vuelve volando desde el borde) | 1 · 3 · 5 bandadas de 6–10 |
| Humo | GPUParticles con caja de emisión ancha a la altura del techo (sin chimenea), repartidos cada 1,5 s a las casas más cercanas al centro de la pantalla | 2 · 5 · 9 |
| Corral | Una MultiMesh por especie (gallina, pato, perro, cuy; mallas de cajas con color por vértice). Rondan la casa por el mismo lado, picotean y esperan | 4 · 10 · 18 |
| Polvo | Un GPUParticles que sigue al foco de la cámara, nubes grandes y tenues con el viento; solo en los terrenos secos | 0 · 14 · 24 (× bioma) |

Con el zoom > 52 se achica y con > 62 se apaga todo.

El **aleteo** sale por la señal `sonido_combate("aleteo", …)` que ya oía `GameAudio`. Usa dos voces propias en el bus *Ambiente*: atenuadas por la distancia como las del mundo, con el volumen del ambiente de Opciones (`_amb_db`) y más fuerte con más pájaros.

El **aldeano quieto** usa `acciones.quieto.interaccion` (`data/arte_animaciones.json`): uno de cada 5 quietos, elegido por el número de la unidad, es *Juntar*; la tropa no.

## 2. Reglas de los historiadores

Lo nuevo sigue las de `proceso/58` y `proceso/93`. Lo que no tiene cita en ficha queda con [verificar] en los datos.

| Tema | Regla |
|---|---|
| Cantería fina | Solo en lo estatal inca (cuartel, qollqa, kallanka, centro, torre) desde la III. **Nunca en la casa común**, que sigue en pirka (la prueba lo controla). |
| Paja | Se renovaba en el techado comunal: en la IV, más clara y apretada (Andes, mapuches, Etiopía); palma nueva entre guaraníes y en Palmares. |
| Etiopía | Piedra en la III, piedra con cal en la IV (Gondar). |
| Ayutthaya | Revoque de cal y teja desde la III en lo del rey; casa de tablas de teca en la IV. Teja nueva solo ahí (la prueba lo controla). |
| Plazas | Andes: **losas alrededor del centro, no una plaza enlosada entera** (la gran plaza del Cusco era de tierra con arena de la costa; las calles y los patios de las kanchas sí iban enlosados). Gondar empedrado; Ayutthaya ladrillo; guaraníes, mapuches y Palmares **tierra barrida**, nunca empedrado. |
| Carros | **Sin rueda fuera de Ayutthaya y Birmania** (la consigna pedía carros: en los demás se vuelven fardos y sacos; en los Andes la carga iba en llamas, en Etiopía en mulas). |
| Ropa tendida | Cuerda solo en Etiopía, Palmares, Ayutthaya y Birmania. Andes: la manta extendida sobre piedras. Guaraníes y tupíes: la hamaca (kyha) entre horcones. Mapuches: el witral al aire libre. |
| Cercos bajos | Pirka en los Andes y Etiopía, caña donde la caña es la casa, palos en el resto. |
| Corral | Cuy en los Andes, pato criollo (domesticado en Sudamérica) en los Andes, guaraníes y tupíes, gallinas en el resto (en Chile y Paraguay desde el siglo XVI) y perros en todos [verificar]. |
| Estandartes | Nada en lo sagrado (templos, iglesias, wat, Qorikancha), como en la 121. |
| Humo | Sin chimeneas: las casas de los seis pueblos no la tenían y el humo atravesaba la paja; por eso sale de todo el techo. |

## 3. Base I contra IV

La misma base de la demo (`--demo=base`, el mismo mapa y la misma semilla) en la I y en la IV, de cerca y desde la altura del juego. Las tomas sueltas están en [capturas/](capturas/); las juntadas, en [comparar/](comparar/) (`lado_a_lado.py`).

**Tawantinsuyu**: losas alrededor del centro, puestos, cantería en el cuartel y la qollqa, paja nueva, mantas, cerco de pirka, más estandartes en el hito.

![Tawantinsuyu I y IV](comparar/tawantinsuyu_cerca_I_IV.jpg)
![Tawantinsuyu I y IV, de lejos](comparar/tawantinsuyu_base_I_IV.jpg)

**Mapuches**: tierra barrida, witral, secaderos, cerco de caña, paja nueva.

![Mapuches I y IV](comparar/mapuches_cerca_I_IV.jpg)
![Mapuches I y IV, de lejos](comparar/mapuches_base_I_IV.jpg)

**Guaraníes**: tierra barrida grande, hamaca, frentes de tabla, palma nueva.

![Guaraníes I y IV](comparar/guaranies_cerca_I_IV.jpg)
![Guaraníes I y IV, de lejos](comparar/guaranies_base_I_IV.jpg)

**Etiopía**: empedrado de Gondar, piedra con cal, ropa tendida, cerco de pirka.

![Etiopía I y IV](comparar/etiopia_cerca_I_IV.jpg)
![Etiopía I y IV, de lejos](comparar/etiopia_base_I_IV.jpg)

**Palmares**: terreiro barrido, secaderos, ropa tendida, palma nueva.

![Palmares I y IV](comparar/palmares_cerca_I_IV.jpg)
![Palmares I y IV, de lejos](comparar/palmares_base_I_IV.jpg)

**Ayutthaya**: patio de ladrillo, revoque de cal y teja, carretas, puestos.

![Ayutthaya I y IV](comparar/ayutthaya_cerca_I_IV.jpg)
![Ayutthaya I y IV, de lejos](comparar/ayutthaya_base_I_IV.jpg)

## 4. Vida ambiente

`tools/vida_fotos.gd` (con ventana) mira las casas, espera una bandada posada, manda la tropa a pasar por al lado y saca la toma del vuelo. Cuenta lo que hubo y controla que con la cámara lejos no quede nada. Tawantinsuyu en el altiplano, guaraníes en el llano y Etiopía en el valle: los tres OK ([salidas](pruebas/)).

![Vida ambiente](comparar/vida_ambiente_tira.jpg)

Se ven el humo de los fogones, los perros, los patos, los cuyes y las gallinas, y el polvo en el altiplano. **Las bandadas casi no se leen en una toma quieta**: con el zoom del juego un pájaro mide pocos píxeles y la toma del vuelo sale cuando ya subieron. Se ven en movimiento; la prueba cuenta el vuelo y el aleteo.

## 5. Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | ticks=3000, hash **2450488439**, igual que `main` ([salida](pruebas/test_determinism.txt)) |
| `tests/civ_smoke.gd` | sin errores ([salida](pruebas/civ_smoke.txt)) |
| `tests/test_paleta.gd` | PALETA: OK ([salida](pruebas/test_paleta.txt)) |
| `tests/materiales_utileria.gd` | OK, con 19 controles nuevos ([salida](pruebas/materiales_utileria.txt)). Reglas de las listas por edad (rueda, cuerda, pirka). Materiales de la III y la IV (la casa inca sigue en pirka, la teja nueva solo en Ayutthaya). En la vista: la casa suma utilería al pasar a la IV (2922 → 6118 triángulos), las losas aparecen alrededor del centro inca en la IV, el hito suma estandartes, la vida tiene semilla propia y con el nivel 0 no hay nada. |
| `tools/vida_fotos.gd` (ventana) | OK en los tres pueblos ([salidas](pruebas/)) |
| Autotest con ventana, guaraníes, llano | AUTOTEST: OK, 264 controles, 0 fallas ([salida](pruebas/autotest.txt), [captura](capturas/autotest_guaranies.jpg)) |
| `tests/fps_tardio.sh` | **FALLA en esta máquina hoy** ([salida](pruebas/fps_tardio.txt)). Ver abajo. |

**El control de cuadros.** Corrió mientras el autor jugaba al Age of Empires IV (RelicCardinal.exe, 2,7 GB de la GPU, utilización 100 %), con un torneo de 4 hilos de otro agente (carga 20 en 12 núcleos). La GPU tardaba 380–460 ms por cuadro y la simulación 90–150 ms: medianas de 1,9–12 fps, con todo y sin esto. Para separar lo de esta etapa, el A/B de `ab_125` (privado) apaga por datos la utilería de la edad, las plazas, los estandartes de la edad y la vida. Mide en las mismas condiciones, alternado ([salidas](pruebas/fps/)):

| 4v4, minuto 40, ronda 3 | Con la 125 | Sin la 125 | Diferencia |
|---|---|---|---|
| Alto, vuelta 1 | 1,7 fps · 3117 llamadas · 4,51 M triángulos | 1,7 fps · 3058 · 4,31 M | +59 llamadas (+2 %), +0,20 M triángulos (+5 %) |
| Alto, vuelta 2 | 2,0 fps · 3261 · 4,36 M | 1,7 fps · 3059 · 4,31 M | +202 llamadas (+7 %), +0,06 M (+1 %) |
| Bajo, vuelta 1 | 9,1 fps · 2243 · 1,65 M | 8,5 fps · 2254 · 1,70 M | dentro del ruido |
| Bajo, vuelta 2 | 8,8 fps · 2277 · 1,69 M | 7,0 fps · 2213 · 1,61 M | +64 llamadas (+3 %), +0,08 M (+5 %) |

Con la GPU tomada, los fps no se pueden comparar: el ruido es mayor que la diferencia. Lo que sí se mide es lo que la etapa suma al cuadro: **2–7 % de llamadas y 1–5 % de triángulos en alto, casi nada en bajo**. Es la utilería de la edad (una malla más grande por edificio, que se deja de dibujar a 58), las plazas (una calcomanía por centro) y los emisores de humo. La vida no suma más de 6 llamadas: dos MultiMesh y unos pocos emisores. En la 119 el control pasaba con margen (26,9 en el 4v4 alto contra 20 de umbral).

Hay que volver a correr `tests/fps_tardio.sh` con la GPU libre antes de fusionar (queda en PENDIENTES).

## 6. Tropiezos

- **La utilería no cambiaba con la edad**: se ponía una vez, al asentar el edificio. Pasó al cuerpo, que ya se rehacía al subir. La prueba buscaba la malla en el nodo y encontraba la del cuerpo viejo, que se estaba yendo: ahora mira `struct`.
- **Las texturas de las plazas** salieron primero como baldosas blancas y lisas. Se oscurecieron por pueblo, con losas más chicas (13 por lado), juntas más marcadas y alfa 0,85.
- **Los animales del corral eran diminutos**: `alto` escalaba mallas que no miden 1 (el cuy mide 0,55). Se agrandaron todos.
- **El aleteo no sonaba a veces**: con las dos voces ocupadas por un vuelo anterior, o con la bandada fuera del alcance del oído, el de ahora no suena, y está bien. La prueba cuenta el aleteo en toda la corrida.
- **Esperas largas** por los Godot de prueba de otros agentes (torneo de 4 horas, mapas, rendición): cada toma esperó lugar, con el lanzador privado y `tools/brecha_capturas.sh`.

## 7. Commits

- `Proceso 125: arranque` (vacío, para que la limpieza no se lleve la copia).
- `Proceso 125: base que crece por edad (materiales, utilería, plazas, estandartes) y vida ambiente (bandadas, humo, corral, polvo, aleteo)`.
- `Proceso 125: pruebas, capturas, A/B de cuadros y documentos`.

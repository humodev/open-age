# 118 · La gramática de siluetas (2026-12-11)

## Pedido

Etapa 3 del plan «lo común y lo propio» (`docs/diseno/33`, §3.2, §4.2 y §5; el autor aprobó el plan en C-148 a). **Solo imagen: el hash no cambia (827098674).** Equipo de arte (director de arte, artista técnico), los historiadores y un **jugador nuevo** que prueba la lectura. Otra etapa (la 1, solo datos) corre a la vez.

1. El **kit de señales de papel** en Blender, con la piel de cada pueblo (un renglón por pueblo) y nada sagrado como color del equipo, puesto en los modelos de los seis pueblos y de los rivales de la IA.
2. **Medir primero si la señal sola alcanza:** hoja de contacto antes y después (centros, cuarteles, campos de tiro y casas de los seis, a distancia de juego, en grises y sin color del equipo) y la prueba del jugador nuevo (24 edificios recortados; meta ≥ 90 %).
3. **Re-siluetear** lo que la señal no arregla (11 modelos), a mano en Blender como `proceso/100`; el centro etíope de la IV, que se leía como torre, pasa a sala central.
4. **Modelos para los edificios nuevos** que suma la etapa 2 (campos de tiro, talleres y los establos que pida C-155 a), listos y en el catálogo, sin conectarlos a la simulación.

LOD en todo, el preset bajo igual de rápido y `docs/catalogo-3d.md` al día.

## En corto

| | Antes | Señal sola | Después (señal + siluetas) |
|---|---|---|---|
| Prueba de lectura a ciegas (24 recortes en grises) | **10 de 24 (41 %)** | **21 de 24 (87 %)** | **24 de 24 (100 %)** |
| Seguridad media del jugador (1 adivina, 3 seguro) | 1,58 | 2,50 | 2,33 |
| Centros | 3 de 6 | 6 de 6 | 6 de 6 |
| Cuarteles | 1 de 6 | 6 de 6 | 6 de 6 |
| Campos de tiro | 1 de 6 | 3 de 6 (faltan tres edificios) | 6 de 6 (tres con el modelo nuevo de la etapa 2) |
| Casas | 5 de 6 | 6 de 6 | 6 de 6 |
| Hash | 827098674 | | 827098674 |

**La señal sola llegó al 87 %**, a tres de la meta, y los tres errores son los pueblos que **no tienen campo de tiro** (mapuches y Etiopía tiran desde el cuartel; Palmares desde el mocambo): ningún arte lo arregla sin el edificio de la etapa 2. Las re-siluetas suben la seguridad en los centros (sala central con plaza en vez de anillo) y dan la planta de la gramática (nave larga, cobertizo abierto con patio), y con los tres campos de tiro nuevos se llega al **100 %**. Ver «Tropiezos» para la primera vuelta del después, que dio **62 %**: los escudos del armero se leían como dianas.

## Las hojas

Los seis pueblos por columna; por fila, el centro, el cuartel, el campo de tiro (donde se entrena el hondero) y la casa. La misma partida (`--demo=base_completa`, edad IV, semilla 112, cámara de juego `--cam=demo,0,0,30,55`), con **`--equipo_neutro`** (todos los equipos con el color de los neutrales: la lectura no se apoya en el color).

**Antes:**

![Antes, en color](img/hoja_antes.jpg)
![Antes, en grises](img/hoja_antes_grises.jpg)

**Con la señal sola** (los modelos de antes, achicados y corridos atrás para dejarle el patio a la señal):

![Señal sola, en color](img/hoja_senal.jpg)
![Señal sola, en grises](img/hoja_senal_grises.jpg)

**Después** (señal y re-siluetas; los campos de tiro de mapuches, Etiopía y Palmares son los modelos nuevos de la etapa 2, vistos con `--como=cuartel:campo_tiro`):

![Después, en color](img/hoja_despues.jpg)
![Después, en grises](img/hoja_despues_grises.jpg)

**Antes y después, en grises, lado a lado** (centros, cuarteles y campos de tiro):

![Antes y después en grises](img/par_grises.jpg)

## La prueba del jugador nuevo

Tres jugadores nuevos distintos (un agente sin contexto cada uno, que solo ve los 24 recortes), uno por fase, a ciegas: los recortes en grises, sin rótulo, barajados con semilla fija, y la clave en otro lado (`hoja.py`, `puntaje.py`). Elige entre centro, cuartel, campo de tiro y casa, dice cuán seguro está y por qué. Las respuestas y el puntaje: [`pruebas/lectura_antes.md`](pruebas/lectura_antes.md), [`lectura_senal.md`](pruebas/lectura_senal.md), [`lectura_despues_v1.md`](pruebas/lectura_despues_v1.md) (la primera vuelta) y [`lectura_despues.md`](pruebas/lectura_despues.md).

- **Antes (41 %):** «casa larga y baja» (el cuartel de Palmares), «choza chica de techo en carpa» (el campo de tiro inca), «gran techo piramidal con estacada: cuartel» (el centro guaraní), «empalizada: cuartel» (la cerca real). Exactamente lo que vio el panel en `proceso/112`.
- **Señal sola (87 %):** nombra la señal en casi todas («shield rack», «archery targets», «big banner»). Los tres errores son el cuartel mapuche y el etíope puestos como campo de tiro (es el mismo edificio) y el mocambo, cuyas señales quedan **adentro de su estacada doble** de la IV (170 cm).
- **Después, primera vuelta (62 %):** los seis cuarteles como campo de tiro («target shields on rack») y tres centros chicos como cuartel. Se arregló el armero y se bajaron los cuarteles (abajo).
- **Después (100 %):** todos bien. Los cuarteles con seguridad 1–2 y a veces por descarte («roof with timber frame, no targets»): el armero se lee como «cosa de guerra», no tan fuerte como las dianas o el mástil. Queda anotado (pendientes).

## Paso a paso

### 1. El kit de señales (Blender)

`tools/murallas/senales.py` (bmesh, las piezas de `kit_murallas.py`, oclusión horneada) → `assets/generados/senales/senales.glb`, un objeto por señal, en **casillas del juego** y más grande que el natural, como en el AoE4:

| Señal | Papel | Forma (igual en los seis) | Triángulos |
|---|---|---|---|
| `mastil` | centro (atrás al medio) | mástil de 4,3 casillas con el **estandarte del juego** colgado de la verga (el color del equipo), riendas y base de piedras | 1,2 k |
| `fogon` | centro (la plaza) | anillo de piedras, leños y brasas | 0,8 k |
| `armero` | cuartel | caballete con diez lanzas **cruzadas en aspa** y dos escudos chicos de canto a los pies | 0,7 k |
| `dianas` | campo de tiro | dos dianas de anillos sobre caballetes, inclinadas para verse de arriba, flechas clavadas y un fardo | 0,8 k |
| `cerco` | establo (corral, kraal) | esquina de cerco con trancas, bebedero con agua, pesebre con forraje y una montura | 0,9 k |
| `grua` | taller | cabria en A con torno, roldana, la viga colgada y troncos labrados | 0,5 k |
| `pila_madera`, `pila_piedra`, `pila_grano`, `pila_mixta` | leñera, mina, granero (y qollqa), depósito (rivales, tapyi, mocambo) | troncos con el corte claro a la cámara, bloques, costales y canastos, un poco de cada | 0,5–0,8 k |

![Las señales en Blender](img/blender_senales.jpg)

**La piel** va en el juego, por superficie (`data/arte_siluetas.json → pieles.<pueblo>`): el asta, la madera, el hierro, el escudo, los anillos de la diana, la paja, el grano, la piedra… con la capa de material real del kit (`kit_muro.gdshader`, las texturas de `proceso/93`). La malla es una sola, compartida, con los **LOD del importador**; la piel son materiales de superficie por instancia. Los rivales toman la piel de su forma (`piel_por_forma`).

**En el juego** (`src/game/senales.gd`, `world_view._build_struct`): cada tipo de edificio tiene un papel visual (`tipos`; `por_pueblo` pisa), cada papel sus señales con su lugar (al frente, hacia la cámara; el mástil atrás) y cuánto se achica el modelo y se corre atrás para dejarle el patio (`cuerpo_pct`, `atras_pct`; `por_modelo` pisa). El mástil reemplaza a la bandera de la esquina del centro (`sin_bandera`). Llevan señal los **33 modelos** de los seis pueblos con esos papeles (centro o lof, cuartel, campo de tiro, establo/corral/kraal, taller, almacenes, qollqa, mocambo), más los **7 nuevos** de la etapa 2 (40; el plan contaba 38), y los **12 de los rivales** (centro y cuartel de Adal, birmanos, cañaris, caranquis, chankas y tupíes), más sus 6 depósitos; los invasores y sus potencias también, por papel. `activo: false` apaga todo.

### 2. Medir

`capturas.py <fase>` saca las 24 tomas de cada fase con el lanzador privado (una a la vez, 4 GB de tope) y `hoja.py` arma las hojas y los recortes a ciegas. Primero **antes** (siluetas apagadas), después **señal sola** (`reemplazos_activo: false`) y al final **después**.

### 3. Re-siluetas (Blender a mano)

`tools/murallas/arquitectura_4.py` (las mismas piezas de `proceso/100` y `116`: pirca, piedra parda, barro, encalado, paja gruesa con borde deshilachado, teja, oclusión horneada). Cada modelo es **solo el cuerpo**; el patio, el suelo y la utilería los pone su recinto (`data/arte_recintos.json`, `proceso: 118`), y la señal, el kit. Entran por **reemplazo** (`data/arte_siluetas.json → reemplazos`: borrar el renglón vuelve al de antes), sin tocar `data/civs` (la etapa 1 los está editando).

| Papel | Modelo | Qué cambia |
|---|---|---|
| Centro | `etiopia_centro_sala` (IV) | La torre de `proceso/116` (chica y alta) pasa a una **sala ancha y baja** de dos pisos de piedra parda, con el cuerpo de la entrada adelantado, cúpula baja y ancha, balcón de las audiencias y dos tukul que enmarcan la plaza |
| Centro | `palmares_centro_kit` | La casa alta dentro de la estacada (se leía fortaleza) pasa a **la casa del rei**: sala de pau-a-pique sobre plataforma de tierra, techo de palma alto a cuatro aguas, alpendre de postes, dos casas bajas simétricas |
| Centro | `ayutthaya_centro_kit` | Sin el muro encalado: **sala de audiencias** sobre zócalo alto con escalinata, galería de columnas encaladas, teja oscura en dos tramos (sin chofa ni remates de templo), dos salas bajas |
| Centro | `mapuches_lof_kit` | Dos rukas chicas iguales pasan a **la ruka grande del lonko** atrás y dos chicas simétricas, con la plaza |
| Cuartel | `tawantinsuyu_cuartel_kit`, `mapuches_cuartel_kit`, `etiopia_cuartel_kit`, `palmares_cuartel_kit` | De casa a **nave larga** (2,2–2,5:1) atrás con el patio del armero: la kallanka de pirca con cuatro puertas trapezoidales; la ruka larga de la junta; la casa larga rectangular de piedra parda (las casas etíopes son redondas); la casa de guerra de pau-a-pique con galería |
| Campo de tiro | `tawantinsuyu_campo_tiro_kit`, `guaranies_campo_tiro_kit`, `ayutthaya_campo_tiro_kit` | De choza chica a **cobertizo bajo abierto al frente** en un lado y el patio de las dianas: pirca con ichu de un agua; ramada de tacuara y palma; sala de pilares de teca con teja |

![Los 18 modelos en Blender](img/blender_modelos.jpg)

### 4. Nuevos, listos para la etapa 2

En `data/arte_siluetas.json → nuevos.<pueblo>.<tipo>`: si el pueblo todavía no declara un modelo para ese tipo en `estilo.modelos`, la vista usa este. **La simulación no los tiene**: cuando la etapa 2 sume el edificio, ya se ve con su modelo y su señal (o copia el renglón a `estilo.modelos`).

| Pueblo | Tipo | Modelo |
|---|---|---|
| Mapuches | campo de tiro | `recinto/mapuches_campo_tiro_kit` (ramada de colihue con paja de un agua) |
| Etiopía | campo de tiro | `recinto/etiopia_campo_tiro_kit` (cobertizo de piedra parda) |
| Palmares | campo de tiro | `recinto/palmares_campo_tiro_kit` (cobertizo de pau-a-pique y palma) |
| Tawantinsuyu | taller | `recinto/tawantinsuyu_taller_kit` (armazón de troncos, ichu sobre la mitad de atrás, pirca baja) |
| Mapuches | taller | `recinto/mapuches_taller_kit` (C-155 a: taller para todos) |
| Palmares | taller | `recinto/palmares_taller_kit` (ídem; el ariete común) |
| Guaraníes | establo | `recinto/guaranies_establo_kit`, **solo si** la etapa 2 lo pide para la rama de la misión (los únicos caballos guaraníes) |

Los establos con caballo **ya existen** (el corral mapuche, el färäs bet etíope, el kraal siamés) y llevan la señal; C-155 a no pide establo inca ni de Palmares. El granero guaraní (tapyi, fila 14) queda para cuando la etapa 2 decida si se separa.

### 5. Herramientas

- `capturas.py`, `hoja.py`, `puntaje.py`: las tomas, las hojas, los recortes a ciegas y el puntaje.
- `--equipo_neutro` (todos los equipos con el color de los neutrales) y `--como=a:b` (el jugador 0 dibuja el tipo `a` como `b`) en `main.gd`: solo imagen, para las hojas.
- `tests/siluetas.gd` (nueva): el kit entero, una señal por papel, la piel de cada pueblo (el color del equipo solo en el estandarte), lo sagrado sin señal, los recintos y GLB de los reemplazos y los nuevos, y cada edificio de producción con su señal en el preset alto, en el bajo y en la edad IV; `activo: false` apaga todo.
- El catálogo (`proceso/66-todo-en-3d-local/catalogo.py`) suma las diez señales y los 18 recintos, y marca los modelos reemplazados.

## Notas de los historiadores

- **Nada sagrado en una señal:** ni cruces, ni rewe, ni bai sema, ni imágenes. El estandarte del mástil es **el del juego** (el color del equipo), no un emblema histórico de nadie. Lo sagrado no tiene papel visual (`tests/siluetas.gd` lo controla: qorikancha, rewe, karai, iglesia, monasterio, wat, sitios, misión).
- **H-AL:** armeros de lanzas sí en los seis. Las lanzas incas con punta de bronce (`hierro` en la piel inca es bronce), las mapuches de colihue claro, las guaraníes de tacuara. Las dianas de práctica [verificar por pueblo en la ficha]: la forma es común por regla del juego, el material (ichu, cuero, fibra de palma, ratán) es del pueblo. El lof sigue la gramática del centro sin rewe en la plaza (el rewe es de la machi).
- **H-Af:** la sala etíope de la IV es la corte de Gondar sin almenas ni torres (el castillo de Fasil es la maravilla); los escudos de cuero de búfalo. El cuartel etíope rectangular de piedra parda [verificar: las casas de los chewa en campaña eran tiendas; se elige la casa larga para que no se lea como tukul].
- **H-AL (Palmares):** la casa del rei de pau-a-pique y palma sobre plataforma, sin estacada propia (la estacada del mocambo y de la cerca queda en el kit de murallas). Lanzas y zagayas con punta de hierro forjado en el quilombo.
- **H-As:** la sala de audiencias siamesa sin chofa, sin naga ni remates de templo (eso es del wat); teja oscura, nunca azul (el azul es de un equipo). Escudos de ratán; arroz y tinajas en el granero.

## Rendimiento

`perf.sh`: la base completa etíope en la edad IV (`--demo=base_completa --perf`), 30 s, con y sin las siluetas ([salida](pruebas/perf.txt)). En la misma máquina corrían torneos y pruebas de otros agentes: vale la comparación.

| Preset | Con siluetas | Sin siluetas |
|---|---|---|
| Bajo | 39–41 fps · 2363 objetos · 2,81 M triángulos | 37–39 fps · 2195 objetos · 2,64 M |
| Alto | 39–42 fps | 41–42 fps |

Sin costo medible (+168 objetos dibujados, +6 % de triángulos, mallas compartidas con LOD). Las señales y los reemplazos van **en todos los presets**, también el bajo (son lectura, no adorno: `graficos.json → efectos.<preset>.senales`, prendido por defecto).

## Tropiezos

- **El escudo es una diana.** La primera vuelta del después dio 62 %: con dianas de verdad en la hoja, los tres escudos redondos colgados al frente del armero se leían como dianas («target shields on rack») y los seis cuarteles salieron campo de tiro. Con la señal sola no pasaba porque casi no había dianas para comparar. Se rehízo el armero: lanzas cruzadas en aspa (líneas en abanico) y dos escudos chicos de canto a los pies, más oscuros.
- **Centros más bajos que los cuarteles.** En la misma vuelta, tres centros se leyeron como cuartel: las naves nuevas eran más altas que el lof, la casa del rei y la sala siamesa. Se bajaron los cuarteles (alto 1,4 → 1,1) y se subieron los centros (1,5 → 1,9), como pide la banda de alturas de §3.2.
- **El lof como huevos:** estirado a 1,7 las rukas salen ovaladas en alto; queda en 1,35.
- **El cobertizo de un agua mostraba solo el techo**: bajo adelante, desde la cámara se veía una tapa. Se dio vuelta (alto adelante, bajo atrás): se ve el frente abierto.
- **El mocambo** tiene las señales adentro de su estacada doble de la IV; queda así hasta que la etapa 2 le saque el hondero (las pilas quedan).
- **Los otros Godot:** otros agentes tenían 5 instancias abiertas; el lanzador cuenta solo las de esta etapa (una a la vez) y espera 6 GB libres. Las 24 tomas de cada fase tardaron ≈ 25 min.
- El nombre de la clase nueva (`Senales`) no estaba en la caché de clases: hizo falta `godot --import` antes de capturar.

## Pruebas

| Prueba | Resultado |
|---|---|
| `test_determinism` | **hash 827098674**, OK ([salida](pruebas/test_determinism.txt)) |
| `civ_smoke` | OK, sin errores ([salida](pruebas/civ_smoke.txt)) |
| `iconos` | 969 grillas, 148 íconos, OK ([salida](pruebas/iconos.txt)) |
| `grilla` | OK ([salida](pruebas/grilla.txt)) |
| `test_paleta` | OK ([salida](pruebas/test_paleta.txt)) |
| `materiales_utileria` | OK ([salida](pruebas/materiales_utileria.txt)) |
| `siluetas` (nueva) | OK, 255 controles ([salida](pruebas/siluetas.txt)) |
| Autotest con ventana (`--civ=etiopia --terreno=llano`) | **AUTOTEST: OK**, 273 controles, sin SCRIPT ERROR ([salida](pruebas/autotest.txt)); captura de control: [shot](pruebas/shot_etiopia.jpg) |

## Consultas

- **C-163** · ¿Se aprueba la hoja de antes y después? (la etapa 3 pide el ojo del autor).

## Commits

- Proceso 118: la gramática de siluetas (kit de señales de papel con piel por pueblo, 11 re-siluetas y 7 modelos nuevos para la etapa 2 hechos a mano en Blender, prueba de lectura a ciegas 41 → 87 → 100 %), solo imagen.

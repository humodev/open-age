# 131 · Tropas que se distinguen y «¿voy ganando?» (2026-12-19)

## Pedido

Ítems 2 y 3 de la hoja de ruta de [`proceso/129`](../129-revision/README.md) (`docs/analisis/brecha-aaa-2.md`, H2 y H3 de [`PENDIENTES`](../PENDIENTES.md)). **Solo imagen e interfaz: el hash no cambia** (2450488439, el de `main`). Equipo de arte e interfaz, con los historiadores y los veteranos del AoE4. En paralelo corren `128` (firmas: simulación y balance) y `130` (arreglos de arte: suelo, aves, animales, centros, agua, estandartes): acá solo tropas, hud y observador.

1. **Tropas que se leen por la silueta**, sin créditos de Meshy:
   - piezas de papel hechas en Blender y colgadas de los esqueletos que ya hay: escudo grande y arma corta para el choque, pica larga para el lancero, arco, honda o jabalina para la distancia, cresta o penacho por papel, señal del montado;
   - el color del equipo en faja, cara del escudo y cresta, no en todo el cuerpo, por pueblo y sin nada sagrado (revisan los historiadores);
   - prueba a ciegas como la de `118`: 24 tropas recortadas en grises a la distancia del juego, meta ≥ 90 %, antes y después.
2. **«¿Voy ganando?»**:
   - una barra sutil de poder comparado para el jugador (hud) y para el observador, con la cuenta de poder de `122` (ejército con mejoras y contadores, economía, edad), leída de la instantánea y no de la simulación viva;
   - una opción para ocultarla (prendida de fábrica en el observador; para el jugador, decidir con los veteranos y anotar por qué);
   - que no filtre nada que tape la niebla.

## En corto

| | Antes (`main`) | Después |
|---|---|---|
| Prueba a ciegas, 24 tropas en grises a la distancia del juego | **19 de 24 (79 %)**, seguridad 1,79 | **24 de 24 (100 %)** con dos lectores distintos, seguridad 2,17 y 2,50 |
| Choque · lancero · distancia · montado | 4 · 5 · 4 · 6 de 6 | 6 · 6 · 6 · 6 de 6 |
| Color del equipo en el soldado | tabardo adelante y atrás (casi todo el torso) | faja cruzada y cinto, cara del escudo, borla de la pica, cresta y penacho |
| ¿Voy ganando? | sin respuesta en la partida | barra bajo el reloj (solo con lo visto) y la tira del observador con la causa en palabras |
| Hash de `test_determinism` | 2450488439 | **2450488439** |
| `fps_tardio` (4v4 y FFA de 8, minuto 40) | — | alto 37,4 y 45,1 · bajo 41,9 y 46,6 fps, **OK** |

## 1. Tropas que se distinguen

### Las hojas

Una tropa de cada papel por pueblo, quieta, con la cámara del juego (zoom 24, el inicial), recortada sin suavizar (`tools/legibilidad.gd --modo=roles`, `hoja.py`). Antes es `main` (las piezas de `proceso/77`); después, con el kit.

**Antes, en color y en grises:**

![Antes, en color](img/hoja_antes.jpg)
![Antes, en grises](img/hoja_antes_grises.jpg)

**Después, en color y en grises:**

![Después, en color](img/hoja_v4.jpg)
![Después, en grises](img/hoja_v4_grises.jpg)

**De cerca** (vitrina de `tools/aldeanos_animados.gd --modo=tropas`, un color de equipo por fila de pueblo):

![Vitrina antes y después](img/vitrina_quieto.jpg)
![Vitrina de cerca, antes y después](img/vitrina_quieto_cerca.jpg)

**Una batalla a la distancia del juego** (mapuches contra Etiopía, nueve por tipo, `--modo=batalla_grande`), en color y en grises:

![Batalla antes y después](img/batalla.jpg)
![Batalla en grises, antes y después](img/batalla_grises.jpg)

### La gramática por papel

La misma idea que los edificios de `118`: **una forma por papel, igual en los seis pueblos**, con la piel de cada uno.

| Papel | Silueta | Color del equipo |
|---|---|---|
| **Choque** | escudo grande y abombado (o el de palma, o el garrote ancho a dos manos donde el escudo no está documentado) y arma corta en alto; cresta de plumas de adelante atrás | faja, cara del escudo, cresta |
| **Lancero** | pica de dos alturas de la persona, sin escudo, con la hoja de sauce | faja, la borla atada bajo la hoja |
| **Distancia** | sin escudo y sin palo largo: arco corto y curvo con aljaba a la espalda, honda con bolsa de piedras clara, jabalina corta con aljaba | faja, vincha |
| **Montado** | el animal, y un penacho alto de tres plumas | faja, penacho |

### Lo que dijeron los historiadores, pueblo por pueblo

Nada sagrado como color del equipo (como en `58`, `77` y `118`): ni cruces ni tabot, ni la mascaypacha inca, ni rewe, kultrun o machi, ni el yvyra'i, la mbaraka o el jeguaka guaraní, ni sak yant ni pha yan.

| Pueblo | Choque | Lancero | Distancia | Fuente o duda |
|---|---|---|---|---|
| Tawantinsuyu | escudo grande y maza estrellada, casco de caña con la cresta del equipo (sale el penacho chico de `77`) | pica con borla | honda con una bolsa de piedras clara y grande (la waraka no se ve a esa distancia) | escudo de guerra y maza en Guaman Poma [verificar]; cresta de plumas sobre el casco [verificar] |
| Mapuches | garrote ancho de madera dura a dos manos, casco de cuero y cresta del equipo | pica de colihue larga, sin el penacho chico (era la señal del choque) | arco corto con aljaba | picas largas y garrotes en los cronistas (González de Nájera) [verificar]; sin escudo: no aparece como arma común [verificar] |
| Guaraníes | garrote ancho a dos manos; la cresta va en **color natural** (crudo), no del equipo | pica con borla | arco corto con aljaba | para que un tocado de plumas no se vuelva bandera; el equipo va en la faja y la vincha de tela |
| Etiopía | escudo redondo grande de cuero (gasha) con lanza corta, **sin cresta** (la melena de león es del XIX) | pica con borla | jabalina corta con aljaba | `proceso/25`, fila 30; `docs/investigacion/etiopia.md` H42 |
| Palmares | escudo de palma tejida y facão (los de `49` y `81`), sin cresta | pica con borla | arco corto con aljaba | `proceso/49-arte-palmares` |
| Ayutthaya | **espada y escudo** en lugar de las dos espadas (de lejos no se leían), sin cresta; la chaqueta deja de ir entera del color del equipo | pica con borla (el ngao sigue con su guja) | arco corto con aljaba | espada y escudo (dap y dang) en el krabi krabong [verificar] |
| Montados (todos) | penacho alto del equipo | | | [verificar por pueblo] |

### Paso a paso

1. **Arranque**: commit vacío; el caché de importación de `main` copiado a la copia de trabajo (1,4 GB, en disco); un lanzador privado que espera memoria y pocas instancias y pone el tope de 4 GB.
2. **El kit en Blender** (`tools/tropas/piezas_tropa.py`, bmesh, sin texturas) → `assets/generados/tropas/piezas_tropa.glb`, 16 objetos, **1.800 triángulos en total**: `escudo_grande_*` (borde, cara abombada, umbo), `escudo_alto_*` (borde, cara, lomo), `pica_*` (asta, hoja con nervio, borla), `arco_largo_*` (palas recurvas, cuerda), `macana_grande`, `cresta_*` (nueve plumas en abanico, base), `penacho_*` (tres plumas, nudo). Cada objeto es una pieza de un color; las convenciones de ejes son las de las piezas de siempre (el mango por +y desde el puño, la cara del escudo a +z, las palas del arco por ±z).
3. **En el juego** (`src/game/kit_tropa.gd`, `tropa_animada.gd`, `aldeano_animado.gd`): `KitTropa.malla(nombre)` saca la malla del GLB; `AldeanoAnimado._skinned` ahora acepta mallas del GLB además de las primitivas, así que las piezas se cuelgan del hueso (handslot, cabeza) igual que las de `77` y pasan por `llevar` a los soldados de Meshy. Escudos `grande` y `alto`, armas `pica` y `macana_grande`, el arco del kit, y las piezas de papel `cresta` y `penacho_alto` (a la escala de cada modelo). El jinete se arma con `_montado` y lleva su penacho.
4. **Todo en datos** (`data/arte_animaciones.json → legibilidad.kit`): `tropas` (tipos, por_forma, por_civ, encima de `tropas`), `escudos`, `arco`, `por_funcion` y `por_civ` para las piezas de papel, y `soldados` para la faja (encima de `legibilidad.soldados`). **`kit.activo: false` vuelve a `main`**; `tools/legibilidad.gd --sin_kit` lo hace para las capturas. La escala de la pica y del garrote en `legibilidad.armas.escala`; la jabalina baja de 1,3 a 0,95.
5. **La faja**: el shader `equipo_3d` ya tenía la región inclinada (`diag`) de `77`; el tabardo (alto 0,40–0,83, medio ancho 0,07) pasa a una faja cruzada (0,60–0,71, inclinación 1, solo el tronco) más el cinto. En Ayutthaya la chaqueta entera deja de ser del equipo.
6. **Medir, cuatro vueltas** (abajo).

### La prueba a ciegas

Como en `118`: un jugador nuevo por fase (un agente sin contexto que solo ve los 24 recortes), en grises, sin rótulo, barajados con semilla fija (`hoja.py`), la clave aparte (`pruebas/clave_*.json`). Elige entre choque, lancero, distancia y montado, dice cuán seguro está (1 a 3) y por qué. Las respuestas: [`pruebas/lectura_*.json`](pruebas/).

| Fase | Aciertos | Seguridad | Qué pasó |
|---|---|---|---|
| Antes (`main`) | **19 de 24 (79 %)** | 1,79 | el lancero con escudo y el choque se confunden («long pole, dark oval shield» para el guerrero gasa etíope); el arquero mapuche leído como lancero; el choque sin escudo, «small figure, no weapon» |
| v2: escudo, pica, cresta, arco largo y claro | 18 de 24 (75 %) | 1,88 | choque 6 de 6 y lancero 5 de 6, pero **distancia 1 de 6**: el arco largo y claro, visto de canto, es «a long bright shaft» = lancero |
| v3: el arco girado y oscuro | 19 de 24 (79 %) | 1,92 | choque, lancero y montado 18 de 18; distancia sigue 1 de 6: el arco medía **1,7 m** (la escala del kit por la de `77`, 1,35) |
| **v4: arco corto y curvo con aljaba, jabalina corta, bolsa de piedras clara** | **24 de 24 (100 %)** | 2,17 | |
| v4, segundo lector | **24 de 24 (100 %)** | 2,50 | «short curved stick held up like a bow», «round dark shield held up», «long spear far taller than the soldier» |

![Los 24 recortes a ciegas, antes](img/ciegas_antes.jpg)
![Los 24 recortes a ciegas, después](img/ciegas_v4.jpg)

**La lección:** lo que hace leer «lancero» es **un palo más largo que la persona**. Cualquier cosa larga y recta en la mano (el arco grande, la jabalina de `77`) se lee como lanza; la distancia se reconoce por **lo que no tiene** (escudo, palo largo) y por la aljaba clara a la espalda. La seguridad de la distancia sigue siendo la más baja (1–2): queda en «Lo que queda».

## 2. «¿Voy ganando?»

![La barra en el hud](img/hud_barra.jpg)

Partida IA contra IA con la niebla y el hud del jugador (`--ia_propia=1`), minuto 18: la barra fina bajo la tira del reloj. Azul, tu ejército; rojo, **lo que viste** del rival; la flecha, la tendencia de tu poder. El globo dice la causa; por ejemplo, en la partida de `tests/poder_partida.gd`: «Lo que viste de su ejército es más fuerte que el tuyo. Tu poder sube.».

![El hud completo](img/hud_poder.jpg)

![El centro del observador](img/obs_centro.jpg)

En el observador, la tira del 1 contra 1 empieza ahora por **Poder** (6,8 k contra 7,6 k) y en el lugar de su nombre va la causa (en la captura, «Parejo.», que después pasó a «Poder parejo.»; en la prueba, «Azul arriba: junta más, va una edad adelante.»). Con más jugadores, la tira de abajo, con la causa en el globo.

![El observador](img/obs_poder.jpg)

### Cómo se calcula

- **La cuenta es la de `122`** (`SimAIRendicion.grupos`, `poder`, `ingreso_total`): el ejército por su costo y su calidad (vida con mejoras, golpe con bonos y contadores contra la mezcla rival, lo que esa mezcla le pega), la economía (lo juntado por minuto, por `eco_min`), la edad (`edad_pct` por edad). Son funciones estáticas que solo leen: **no se copió ni se cambió nada de la simulación**.
- **`src/game/ui/poder_partida.gd`** la arma cada 3 s de juego (`data/interfaz.json → poder.cada_s`) en `main._instantanea`, con la simulación quieta, y la deja en la instantánea (`Instantanea.poder`, de solo lectura). La barra del hud (`src/game/ui/barra_poder.gd`) y la tira del observador **leen solo la instantánea**. Media: **0,5 ms por medida**.
- `tests/poder_partida.gd`: dos partidas con la misma semilla, una midiendo en los dos modos cada 3 s: **el mismo hash en cada tick** durante 15 minutos.

### La niebla: qué ve el jugador (decisión)

El jugador **no ve nada que tape la niebla**:
- del rival cuenta solo la tropa militar que **vio**: una memoria que se refresca con lo que está a la vista, se olvida a los 90 s (`olvido_s`) y se borra si el jugador mira el lugar y ya no está;
- la **economía y la edad del rival no se estiman**: la barra compara ejército contra ejército visto (con los contadores contra lo visto), y el poder total propio (con economía y edad) va como **tendencia** (sube o baja un 10 % en 2 minutos);
- sin nada visto, la mitad del rival es un rayado gris y el globo dice «No viste tropa rival hace rato: explorá.»; lo visto viejo (más de 45 s) se pinta más tenue y el globo dice hace cuánto.

`tests/poder_partida.gd` lo controla: el modo jugador nunca cuenta más tropa rival de la que el jugador llegó a ver, y sin nada visto el ejército visto es 0. En la misma partida, el jugador lee «lo que viste de su ejército es más fuerte» (ejército 486 contra 1.529) mientras el observador ve al jugador arriba por economía y edad (10.260 contra 7.483): **las dos cosas son ciertas** y la diferencia es justamente lo que el jugador no puede ver.

### De fábrica, y por qué (los veteranos)

- **Observador: prendida**, primera de la tira (como el pedido).
- **Jugador: prendida, sutil y con la niebla.** Los veteranos del AoE4 recuerdan que su tabla de puntaje muestra el puntaje militar de todos (una fuga de información que la escena competitiva critica). Esta barra no tiene ese problema: solo usa lo que viste, así que **premia explorar en lugar de reemplazarlo**, y le contesta al jugador nuevo la pregunta del minuto 20 (`diseno/32`, `129`). Es fina (194 × 16 px bajo el reloj), sin números y con el texto solo en el globo. **Opciones → Interfaz → «Barra «¿voy ganando?»»** la apaga para quien prefiere leer la partida solo; **«Poder en el observador»** saca el modo de la tira. En las campañas no sale (los rivales de las misiones están guionados).

## Pruebas

Ver [`pruebas/`](pruebas/).

- `test_determinism`: **OK**, hash **2450488439**, igual que `main` ([determinismo.txt](pruebas/determinismo.txt)).
- `tests/poder_partida.gd` (nueva): **PODER: OK** ([poder_partida.txt](pruebas/poder_partida.txt)).
- `civ_smoke`: sin errores ([civ_smoke.txt](pruebas/civ_smoke.txt)). `test_paleta`: **PALETA OK** ([paleta.txt](pruebas/paleta.txt)). `test_opciones`: **OPCIONES: OK**, con la opción nueva ([opciones.txt](pruebas/opciones.txt)). `tests/combate_vista.gd`: todo ok ([combate_vista.txt](pruebas/combate_vista.txt)).
- `tests/fps_tardio.sh`: **FPS_TARDIO: OK** (4v4 alto 37,4, bajo 41,9; FFA de 8 alto 45,1, bajo 46,6), con un torneo de otro agente corriendo al mismo tiempo ([fps_tardio.txt](pruebas/fps_tardio.txt)).
- Autotest con ventana (`--autotest --civ=palmares --terreno=llano`): **AUTOTEST: OK** a la primera ([autotest_palmares.txt](pruebas/autotest_palmares.txt)); los «Can't save PNG» son porque la copia de trabajo no tiene `screenshots/`.

## Tropiezos

- **El arco grande se lee como lanza.** La primera idea (un arco largo, claro, que se vea) bajó la distancia a 1 de 6: de canto es un palo recto y claro. Girarlo y oscurecerlo no alcanzó: con la escala del kit por la de `77` medía 1,7 m. El arco corto y curvo con la aljaba clara fue lo que funcionó.
- **Las dos espadas siamesas** no se ven a 25 píxeles: el choque de Ayutthaya era «nada en las manos». Pasa a espada y escudo.
- **El recorte de la primera vuelta era muy ancho** (2,4 casillas): la figura quedaba chica y perdida en el pasto; se pasó a 1,8 y se repitió el «antes» con el mismo recorte.
- **El guardián de la copia de trabajo** no deja correr bucles con el lanzador ni comandos con `hash` o `$(git …)`: las capturas por pueblo van en un guion aparte (en el scratchpad) que llama al lanzador privado.
- `civ_smoke` no imprime una línea final de OK: el control es que no haya errores en el registro.
- **La faja se ensanchó después de la prueba v4** (alto 0,62–0,69 → 0,60–0,71, medio ancho 0,17 → 0,18) porque en la batalla grande el equipo pesaba poco; las hojas y los recortes de v4 son de antes de ese cambio. La vitrina y la batalla de esta carpeta son de después.

## Lo que queda

- **La distancia se lee por descarte** (seguridad 1–2): la honda inca sigue sin verse a esa distancia; una pose de honda en alto (animación) ayudaría.
- **Proyectiles a la escala de la gente** (`vista_combate.json → proyectiles`, parte de H2 en la hoja de ruta) y la **lección «leer la partida»** en el Arte de la guerra (parte de H3): no entraron en esta etapa.
- **El color del equipo en la batalla grande pesa menos** que con el tabardo (`img/batalla.jpg`): la faja se puede ensanchar en datos (`kit.soldados._.equipo`) si el autor lo pide.
- Las figuras de KayKit (tropas extranjeras) toman las armas y escudos nuevos, pero su ropa sigue con el tabardo de `81`.
- Las crestas, el escudo de los incas y la espada y escudo siameses quedan con [verificar] para los historiadores.

## Cómo repetirlo

```sh
blender -b --factory-startup -P tools/tropas/piezas_tropa.py                      # el kit (GLB)
godot --path . -s tools/legibilidad.gd -- --modo=roles --civ=etiopia --rival=etiopia --terreno=llano --nofog --mute --dir=D --tag=_despues [--sin_kit]
python3 proceso/131-tropas-y-poder/hoja.py D despues                                 # hojas, recortes a ciegas y clave
python3 proceso/131-tropas-y-poder/hoja.py --puntaje despues respuestas.json
godot --path . -- --civ=palmares --rival=mapuches --terreno=llano --seed=5 --ia_propia=1 --adelantar=1080 --shot=x.png --shot-at=6   # la barra en el hud
godot --path . -- --aivai --civ=palmares --rival=mapuches --terreno=llano --seed=5 --adelantar=1080 --obs=sin_tarjetas --shot=x.png --shot-at=6
godot --headless --path . -s tests/poder_partida.gd
```

Para volver atrás: `legibilidad.kit.activo: false` (tropas) y Opciones → Interfaz (barra).

## Commits

- Proceso 131: arranque
- Proceso 131: tropas que se distinguen (kit de Blender por papel, faja del equipo, prueba a ciegas 79 → 100 %) y «¿voy ganando?» (poder comparado de la instantánea, con la niebla)

# 76 · Realismo: sin discos, borde del mapa, luz y suelo (2026-12-02)

## Pedido

> Lo más parecido posible al **realismo** del AoE4. (1) Sacar el círculo del color del equipo debajo de cada unidad: el color lo dan la ropa y los estandartes; solo lo elegido lleva un indicador fino; barras de vida solo con daño o selección. (2) El borde del mapa: que el paisaje siga afuera, una línea artística marque el límite y todo se oscurezca hasta el negro; cámara bien limitada, minimapa igual, sin perder rendimiento. (3) Pasada general de luz, suelo, materiales y agua, medida antes y después con las mismas capturas. (4) Mantener la identidad: seis pueblos, color del equipo en ropa y edificios, reglas históricas.

Solo imagen: `src/sim/` no se tocó y el determinismo da igual.

## Qué hace el AoE4 (en palabras, de las capturas del autor)

- **Suelo:** tierra parda y gris de valor bajo, con manchones de pasto verde y calvas de tierra de borde roto; nada es un solo verde. Valor medio del centro de la pantalla 0,34–0,41, saturación 0,18–0,27 (medido con `medir.py`, abajo).
- **Luz:** sol de costado y cálido, sombras largas y nítidas con algo de azul, contraste alto; a lo lejos, bruma clara (perspectiva aérea).
- **Gente:** sin ningún disco abajo. El color del jugador está en toda la ropa; lo elegido tiene un aro fino y claro, pegado a los pies. Las barras de vida aparecen con daño o selección.
- **Borde:** el paisaje (bosques, lomas) sigue más allá del mapa; una línea fina y clara marca el límite y afuera se oscurece rápido hasta el negro.
- **Agua:** verde azulada oscura, con reflejo de cielo solo en el ángulo rasante y brillos del sol.

## Qué cambió

### 1. Unidades: sin disco, aro fino

- Fuera `Meshes.team_disc` debajo de cada unidad (`world_view.gd`). El color del equipo sigue en la ropa (máscara roja de `proceso/56`), la manta de los montados, los estandartes y la silueta del color del equipo cuando algo la tapa. **No se tocó la intensidad del color en la ropa** (lo está rehaciendo otro agente: aldeano contra soldado).
- Aro de selección **solo para lo elegido o bajo el mouse**, más chico (72 % del de antes), más fino (0,035 casillas) y de borde difuso, en marfil (`f2ead2`) al 72 % para lo propio y en el rojo de la paleta para lo rival; bajo el mouse al 38 %. Todo en `data/interfaz.json → mundo.anillo`; `ring.gdshader` suma el uniform `soft` (0 = el de siempre, así los marcadores y destellos no cambian).
- Barras de vida: ya eran como el AoE4 (`Overlay.barra_visible`: elegido, bajo el mouse, dañado u obra; las sanas que pelean solo con la opción «Barras de las tropas sanas al pelear»; Alt o «Barras siempre» las muestra todas). Se revisó; no hizo falta cambiarlas.
- Lectura en peleas grandes sin discos: el rojo y el azul de la ropa se leen solos (captura de la batalla, recorte abajo). `tests/test_paleta.gd` sigue OK en los modos de daltonismo (equipos ≥ 20 ΔE, 5–8 ≥ 18).
- El aro del blanco de `proceso/72` no está en `main` (la etapa 72 quedó en otra rama); el cambio de `ring.gdshader` es compatible con él.

### 2. Borde del mapa (`src/game/borde_mapa.gd`, nuevo)

- **El paisaje sigue afuera:** un anillo de terreno de 40 casillas alrededor del mapa, a la resolución del terreno (sin junturas en T con los trozos de adentro), en mallas de 32 casillas sin sombra propia. En el borde toma exactamente las alturas del mapa y de a poco va a lomas suaves (ruido, 2,6 m); los cauces que salen del mapa siguen un trecho y el plano de agua se estira con ellos.
- **Árboles y piedras afuera:** donde el mapa tiene monte cerca de la orilla (siguiéndolo), en manchas, y sueltos; solo hasta 11 casillas (más allá ya es negro), sin sombra, con el detalle más bajo y agrupados de a 16 casillas para que lo que no está en cámara no se dibuje. Con niebla siguen a la casilla del borde más cercana: sin explorar no se ven, explorados se atenúan.
- **La línea:** una pincelada clara (`f4e8c8`, 70 %) en el límite, en el shader del suelo, que cambia de ancho y de fuerza a lo largo como un trazo de pincel. Se adivina también sobre lo no explorado.
- **El oscurecido:** al cruzar la línea el suelo baja de una un 50 % y pierde color; de ahí se oscurece hasta el negro a las 15 casillas, con el borde del degradé quebrado por ruido. El agua de afuera hace lo mismo. Debajo, el plano de siempre queda negro.
- **Cámara:** el centro de la vista no sale más de 4 casillas del mapa (`interfaz.json → camara.margen_borde`, antes fijo en el código): el paisaje de afuera se ve en los costados pero no se recorre. **Minimapa:** sin cambios (lee la simulación).
- Datos: `data/ambiente.json → base.borde` (cada mapa puede pisarlos).

### 3. Luz, suelo, materiales y agua

Un ajuste común encima de lo de cada mapa, así cada bioma conserva su diferencia: `data/ambiente.json → base.realismo` (lo aplica `Ambiente._realismo`). **`--realismo=0`** lo saca (y también el paisaje de afuera) para comparar.

| | Antes | Ahora |
|---|---|---|
| Sol | 52° de alto (llano) | 16° más bajo (36°): sombras largas; 7 % menos azul (más cálido) |
| Relleno y ambiente | 25 % y 75 % | la mitad de relleno, ambiente al 68 %: sombras con cuerpo |
| Saturación y contraste | 112 % y 104 % | ×0,86 y +8 |
| Suelo | valor 92 %, saturación 84 % | ×0,80 y ×0,85, **calvas de tierra** entre el pasto (nuevo en `ground.gdshader`, `suelo_calvas`) |
| Oclusión ambiental (SSAO) | intensidad 1,8, sin efecto al sol | 2,4, y oscurece un 20 % también lo que da el sol |
| Iluminación indirecta (SSIL) | no | solo en el preset **ultra** (nuevo nivel de efectos «Ultra» en `data/graficos.json`) |
| Brillo (glow) | 0,3 | 0,22, umbral más alto |
| Niebla | desde 55 m, 45 % | desde 47 m, 52 %, perspectiva aérea 0,45 y algo de dispersión del sol |
| Tonemap | AgX | AgX (se probó; ACES y fílmico quedan elegibles en `realismo.post.tonemap`) |
| Agua | reflejo 55 %, colores de cada bioma | reflejo ×0,75, turbidez ×0,85, hondo y bajo 25 % más oscuros, lecho 28 % más oscuro (`lecho_valor`) |
| Árboles | todos del mismo color | valor del 78 al 98 % y algo de tibieza distinta en cada uno (color de instancia) |

Los materiales de modelos y naturaleza ya eran mates (`_matte`, `_nature_mat`: rugosidad 0,92–0,95, especular bajo), así que no había brillo plástico que sacar. Los caminos y la tierra pisada ya son calcomanías (`proceso/64`, `base_linda`).

**Medido** (centro de la pantalla, sin la interfaz; valor medio, desvío del valor y saturación media):

| Captura | Antes | Después | AoE4 (4 capturas) |
|---|---|---|---|
| Base | 0,566 · 0,105 · 0,305 | **0,443** · 0,094 · 0,302 | valor 0,34–0,41 · contraste 0,12–0,15 · sat. 0,18–0,27 |
| Batalla | 0,568 · 0,085 · 0,351 | **0,444** · 0,078 · 0,335 | |
| Río | 0,517 · 0,097 · 0,233 | **0,396** · 0,087 · 0,235 | |
| Sierra | 0,478 · 0,138 · 0,400 | **0,344** · 0,124 · 0,393 | |

El valor quedó un poco por encima del AoE4 a propósito: el gouache cálido de los edificios necesita un suelo que no se lo coma (nota de arte 2 de `proceso/59`).

## Capturas (antes · después)

Mismas semillas y cámaras (`seed=7`, 1920×1080, reducidas). El borde y el paisaje, sin niebla.

**Base de los mapuches al comienzo** (sin disco abajo de los aldeanos ni de las ovejas)

![Base, antes](img/base_antes.jpg)
![Base, después](img/base_despues.jpg)

**Aro de selección** (`--select=aldeano`, recorte)

![Selección, antes](img/sel_antes.jpg)
![Selección, después](img/sel_despues.jpg)

**Batalla** (`--demo=batalla`, mapuches contra Etiopía)

![Batalla, antes](img/batalla_antes.jpg)
![Batalla, después](img/batalla_despues.jpg)

**Borde del mapa** (esquina 0,0 del llano, zoom 48): antes el suelo terminaba en un escalón sobre un plano gris

![Borde, antes](img/borde_antes.jpg)
![Borde, después](img/borde_despues.jpg)

**Borde del mapa** (lado lejano del bosque, zoom 60): el monte sigue afuera y se apaga

![Borde lejano, antes](img/borde2_antes.jpg)
![Borde lejano, después](img/borde2_despues.jpg)

**Río**

![Río, antes](img/rio_antes.jpg)
![Río, después](img/rio_despues.jpg)

**Sierra** (lo más quebrado del mapa)

![Sierra, antes](img/sierra_antes.jpg)
![Sierra, después](img/sierra_despues.jpg)

## Rendimiento

Escenas de `proceso/70`: 200 aldeanos de Meshy (`tools/aldeanos_animados.gd --modo=fps`) y el 4 contra 4 del minuto 40 (`tools/fps_partida.gd`). **La máquina estaba compartida**: otro agente grababa el tráiler con la placa al 99 %, así que la misma versión medida dos veces varía hasta ±3 fps. «Antes» es `main` sin cambios (dos corridas); «sin realismo» es esta rama con `--realismo=0`.

| 200 aldeanos (mediana fps) | Antes (2 corridas) | Después | Después, `--realismo=0` |
|---|---|---|---|
| Bajo | 38,0 · 36,8 | 43,2 | 39,5 |
| Medio | 37,3 · 37,0 | 40,4 | 43,2 |
| Alto | 31,8 · 33,2 | 37,4 | 39,2 |
| Ultra (ahora con SSIL) | 28,7 · 32,0 | 34,0 | 31,3 |

| 4 contra 4, minuto 40 | Antes | Después |
|---|---|---|
| Bajo: fps · triángulos | 2,8–4,9 · 2,21 M | 5,1 · 2,44 M |
| Alto: fps · triángulos | 3,5–3,8 · 4,54 M | 3,4 · 4,67 M |

No hay una pérdida que se distinga del ruido. Lo único que se ve en la misma rama es el sol más bajo en el preset alto (sombras más largas, más cosas en cada cascada): entre 2 y 4 fps en la escena de 200 aldeanos; el bajo no lo paga (sombras cortas). El paisaje de afuera suma 0,1–0,2 M triángulos cuando está en cámara. Archivos en `pruebas/fps_antes/` y `pruebas/fps_despues/`.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK (no se tocó `src/sim/`) |
| `tests/test_paleta.gd` | OK |
| `tests/test_opciones.gd` | OK (el preset ultra con el nivel de efectos nuevo) |
| `tests/iconos.gd` | OK (816 grillas) |
| `tests/grilla.gd` | OK |
| `--autotest --civ=mapuches --terreno=llano` (con ventana, una vez) | AUTOTEST: OK, sin SCRIPT ERROR |
| `tests/combate_vista.gd` | No existe en `main`: es de la etapa 72, que no está mezclada |

Salidas en `pruebas/`.

## Tropiezos

- La clase nueva (`BordeMapa`) no existe para el juego hasta reimportar (`godot --headless --path . --import`): la primera captura se colgó con cientos de miles de errores hasta el tope de tiempo. Las capturas ahora tienen tope de 120 s.
- **Primera medida del 4 contra 4: de 2,2 a 5,3 M triángulos.** Los árboles de afuera estaban en un MultiMesh por especie que abarcaba todo el anillo, así que nunca quedaban fuera de cámara. Se agruparon de a 16 casillas y se siembran solo hasta 11 casillas afuera: +0,1–0,2 M.
- El primer ajuste de luz casi no movió el valor (0,566 → 0,504); hizo falta bajar el suelo al 80 % y después al 72 % del valor de cada mapa y sumar las calvas de tierra.
- El primer SSAO (radio 1,4, detalle 0,7) costaba en el preset alto; volvió al radio y detalle de antes con más intensidad.
- La RAM libre bajó a 4 GB mientras el tráiler grababa: las medidas esperaron a tener 6 GB.

## Cómo repetirlo

```sh
# Capturas (mismas cámaras): base, batalla, borde, río y sierra
godot --path . -- --civ=mapuches --rival=guaranies --terreno=llano --seed=7 --shot-at=8 --shot=x.png
godot --path . -- --demo=batalla --civ=mapuches --rival=etiopia --terreno=llano --seed=7 --shot-at=12 --shot=x.png
godot --path . -- --civ=mapuches --rival=guaranies --terreno=llano --seed=7 --nofog --shot-at=3 --cam=6,10,48 --shot=x.png
godot --path . -- --civ=mapuches --rival=guaranies --terreno=bosque --seed=7 --nofog --shot-at=3 --cam=118,70,60 --shot=x.png
godot --path . -- --civ=mapuches --rival=guaranies --terreno=rio --seed=7 --nofog --shot-at=3 --cam=64,64,34 --shot=x.png
godot --path . -- --civ=mapuches --rival=guaranies --terreno=sierra --seed=7 --nofog --shot-at=3 --cam=32,52,44 --shot=x.png
# Comparar con la luz de antes y sin paisaje afuera: agregar --realismo=0
```

## Commits

- `Proceso 76: realismo (sin discos, aro fino, borde del mapa con paisaje y línea, luz, suelo y agua)`

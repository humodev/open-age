# 72 · Combate y niebla que se leen (la sensación del juego, parte 3)

## Pedido

Que el combate y la niebla se lean con la claridad del AoE4, solo en la imagen y el sonido (nada en `src/sim/`):

1. **Efectos del combate**: chispas o polvo en los golpes cuerpo a cuerpo y un destello en el que recibe; tiros que se lean (piedras de honda, flechas, jabalinas, balas con su humo, piedras de asedio con sombra y polvo al caer); marca en el suelo del asedio de área; aviso de baja; números de daño sutiles. Con reserva de partículas, por datos y con calidad baja.
2. **Sonido por acción**: elegir por tipo y por pueblo (corto, sin nada sagrado); golpes por material (madera, metal, cuerpo, piedra); tiros e impactos; edificio golpeado y derrumbe; bucles de trabajo (hacha, pico, azada, martillo). Una pasada de mezcla: buses, la música que baja en la pelea, distancia a la cámara y tope de voces.
3. **Lectura**: anillos, color del equipo y barras claros en batallas grandes; el blanco de lo elegido marcado; líneas de ataque en movimiento y de reunión; peleas en el minimapa; tooltip rápido sobre un enemigo.
4. **Niebla con carácter**: lo explorado y fuera de la vista desaturado y oscuro como el AoE4, con bordes suaves, y los edificios vistos como recuerdo; lo no explorado negro con una veladura pintada al gouache.

Otros agentes trabajan a la vez en diseño, rendimiento, red y animación: este paso no toca clips, etapas de obra, daño ni fuego de edificios, ni muertes.

## Antes y después

**Batalla de cerca** (Palmares contra Etiopía, edad III, `tools/aldeanos_animados.gd --modo=batalla --zoom=9`, a los 2,5, 5, 8 y 12 s):

| Antes | Después |
|---|---|
| ![antes](capturas/batalla_antes_tira.jpg) | ![después](capturas/batalla_despues_tira.jpg) |

Después: los tiros se distinguen (jabalina larga, flecha con plumas, piedra, bala con su humo), el que recibe se aclara un instante, salen chispas y polvo según el material, y los números de daño son chicos y sin el contorno grueso.

**Batalla de la demo** (`--demo=batalla --civ=palmares --rival=mapuches`, 9 s):

| Antes | Después |
|---|---|
| ![antes](capturas/antes_batalla.jpg) | ![después](capturas/despues_batalla.jpg) |

**Lectura**: la mitad de la tropa ataca a un enemigo (aro rojo que late sobre el blanco) y la otra mitad va en ataque en movimiento (línea naranja cuyos trazos corren hacia el destino, cruz al final). El mouse sobre un enemigo muestra enseguida el tooltip rápido, con nombre, pueblo, vida y si tu selección le gana o le pierde:

![lectura](capturas/legible_tooltip_foco.jpg)

**Niebla** sin explorar (guaraníes, llano, a los 3 s):

| Antes | Después |
|---|---|
| ![antes](capturas/antes_niebla.jpg) | ![después](capturas/despues_niebla.jpg) |

Antes, un gris plano con escalones de casilla y los lagos que se adivinaban. Ahora, el borde se quiebra como una pincelada, la franja explorada es gris y fría, y lo no explorado es un pardo casi negro, con trazos de pincel en diagonal y una veladura cálida que entra tres casillas desde el borde. Los lagos sin explorar ya no se ven.

**Niebla** con el mapa explorado (`--explorado=si`):

| Antes | Después |
|---|---|
| ![antes](capturas/antes_niebla_explorado.jpg) | ![después](capturas/despues_niebla_explorado.jpg) |

Antes, los árboles fuera de la vista seguían verdes y brillantes. Ahora el suelo, el pasto, los árboles, los arbustos, la piedra y los edificios se desaturan y se apagan igual (saturación 0,22, valor 0,56 y un tinte frío).

## Paso a paso

### 1. Efectos del combate (`src/game/efectos_combate.gd`, `data/vista_combate.json`)

- **Partículas con reserva.** Hay dos `MultiMesh`: uno de mezcla (polvo, humo y astillas, con borde de gouache en `shaders/particula.gdshader`) y otro de luz sumada (chispas y fogonazos, `shaders/chispa.gdshader`). Las partículas viven en arreglos empaquetados. Cuando una se muere, la última viva ocupa su lugar, y se dibujan con `visible_instance_count`. Cada cuadro se orientan a la cámara desde el código. El tope sale de la calidad: 700 partículas en «Altos» y 160 en «Bajos».
- **Golpes por material.** El material sale del arma del que pega (`golpe.arma_material`: espada, katana, guja, dap y hacha son metal; macana, maza, vara y lanza son madera) o del edificio que recibe (piedra si cuesta piedra, madera si no). Cada material tiene su color de chispa y de polvo, su velocidad y su vida. El ariete pega más fuerte.
- **Destello del que recibe.** Va en el mismo pase de la silueta (`shaders/silueta.gdshader`), con un `instance uniform golpe` por figura. En la figura que se ve pinta un tono crema que se apaga en 0,16 s. En el tiro, el destello sale cuando llega el proyectil, no cuando sale.
- **Tiros por clase** (`proyectiles.clases`): flecha (con punta y plumas), jabalina, piedra, bola, bala y asedio. La clase sale del arma (`arma_proyectil`), de una parte del nombre de la unidad (`tipo_proyectil`), de si es edificio (flecha) o de la función asedio. Cada clase tiene forma, largo, grosor, velocidad, arco y estela. La bala echa humo y fogonazo. La piedra del asedio lleva una sombra en el suelo que se achica al bajar. Al llegar, cada tiro levanta polvo de su material. Los nodos de los tiros se sacan de una reserva por clase y vuelven a ella: no se crean nodos en la pelea (`tests/combate_vista.gd` lo mide). El tope es de 160 tiros en el aire en «Altos» y 60 en «Bajos».
- **Marca del asedio de área.** Antes era un aro que se achicaba. Ahora es un relleno translúcido que se llena a medida que el tiro se acerca, del 16 al 34 %, y late suave: se lee cuánto falta para esquivarlo. El polvo de la caída sale de la reserva (antes eran seis nodos por tiro).
- **Aviso de baja.** Al caer una unidad que se ve, sale polvo bajo los pies. Si la perdió o la tiró el jugador, aparece además un aro chico en el suelo que se abre y se apaga: rojo si es propia, dorado si es enemiga. El suceso `died` ya trae `by`.
- **Números sutiles** (`numeros`): 13 px, alfa 0,8, contorno fino, 0,9 s y a lo sumo 6 a la vez. Siguen saliendo solo en los golpes fuertes (12 % de la vida) y con la opción de siempre (el perfil AoE4 los apaga).
- **Calidad** (Opciones → Pantalla → «Efectos de combate», `--efectos=alta|baja`). «Bajos» usa menos partículas y saca el destello, el humo y las sombras.

### 2. Sonido por acción (`src/game/audio.gd`, `tools/audio/generar_combate.py`)

- **La vista avisa lo que se oye.** `WorldView.sonido_combate(tipo, clase, pos)` sale solo de lo que se ve: el mismo filtro de niebla que los efectos. Antes, el sonido escuchaba los sucesos de la simulación y se oían golpes, derrumbes y muertes detrás de la niebla.
- **Golpes por material, tiros, impactos, edificio golpeado (con su probabilidad) y derrumbe**, con los archivos de `sonido` en los datos. El impacto suena cuando el tiro llega, no cuando sale.
- **Elegir por tipo y por pueblo.** Si lo elegido es tropa, `Respuesta.subtipo` busca la mayoría (distancia, montado o asedio) y suena `<civ>_elegir_<tipo>.ogg`. La tropa a pie sigue con el elegir_tropa de siempre. Son 18 archivos nuevos, con los mismos instrumentos que el elegir de cada pueblo y las reglas de 4h. No hay voces ni palabras: queda como consulta (C-126; en la rama era C-122).
- **Bucles de trabajo.** Hay cuatro reproductores en bucle (hacha, pico, azada y martillo). Cada uno suena en el centro de los aldeanos propios que trabajan cerca de la cámara, más fuerte cuantos más son (lleno con 6) y con un fundido de 0,6 s. Reemplazan los golpes sueltos de antes, que quedan si falta un archivo.
- **Mezcla** (`mezcla`): ver la tabla de abajo.

### 3. Lectura

- **Anillo de selección** fino (0,05 casillas): en un montón se leen los bordes.
- **Aro del blanco** (`legibilidad.foco`): sobre cada blanco de lo que tenés elegido (orden de atacar), un aro rojo que late, a lo sumo 6.
- **Barras en batallas grandes**: con más de 40 barras de unidad en pantalla, la barra engorda un píxel y el borde se oscurece.
- **Ataque en movimiento**: los trazos de la línea corren hacia el destino (26 px/s) y el destino es una cruz, como en el AoE4. La línea del punto de reunión también corre (18 px/s).
- **Minimapa**: donde se ve una pelea que no es tuya (aliados o rivales entre sí), late una cruz naranja, una por zona de 8 casillas cada 3 s. Donde te atacan sigue el rojo. Los edificios que cayeron en la niebla y todavía se recuerdan se dibujan a medias.
- **Tooltip rápido** (`tooltip_rapido`): sale enseguida (0,05 s), con el nombre, el pueblo, la vida en número y en barra y «Tu selección le gana / le pierde / pelea pareja». La cuenta usa los mismos contadores y bonos que la ficha. Se apaga cuando aparece la ficha completa.

### 4. Niebla con carácter (`shaders/niebla.gdshaderinc`, `recuerdo.gdshader`, `niebla_objeto.gdshader`)

- **Una sola niebla** para el suelo, el agua y el pasto (un `#include`). El borde se difumina con 5 muestras a 0,85 casillas y se quiebra con ruido, como una pincelada.
- **Lo explorado fuera de la vista** se desatura, se oscurece y se enfría (`saturacion`, `valor`, `tinte`). Los árboles y arbustos llevan el mismo tratamiento en un pase superpuesto que lee la pantalla. Antes, los árboles fuera de la vista seguían verdes y brillantes; ahora el árbol entero toma el estado de su casilla. La piedra, los recursos y los edificios en la niebla usan `recuerdo.gdshader`: la figura ya dibujada, desaturada y apagada. Antes era un velo negro al 55 %.
- **Lo no explorado** es un pardo casi negro con trazos de pincel en diagonal sobre el grano del papel (`papel`). Una veladura cálida (`veladura`) entra 3 casillas desde lo explorado, como el borde de una aguada. El agua sin explorar no se dibuja, así el lago no deja su forma.
- **Memoria**: un edificio enemigo levantado donde no mirabas no aparece hasta que lo ves; visto una vez, queda con lo último que se vio. Si cae sin que lo veas, queda como fantasma hasta que volvés a ver su lugar, y entonces se va con un poco de polvo. Es como en el AoE4. Lo propio, lo aliado y lo neutral se ven como antes.

## Sonidos nuevos

Todos son **obra propia, sintetizados** con `tools/audio/generar_combate.py` (numpy y ffmpeg con libvorbis, semillas fijas: salen iguales). No hay grabaciones de terceros, así que no hace falta verificar ninguna licencia externa. Están en `assets/CREDITOS.md` (audio sintetizado) y en la pantalla de créditos (`data/creditos.json`). La sonoridad de cada archivo queda en `tools/audio/medidas_combate.json`.

| Archivo | Cómo está hecho | Uso | Licencia |
|---|---|---|---|
| `combate/golpe_metal_{1,2,3}.ogg` | modos inarmónicos altos y chasquido | golpe de espada, katana, guja, dap, hacha | obra propia |
| `combate/golpe_madera_{1,2}.ogg` (+ `mundo_golpe_escudo`) | toc seco medio grave | macana, maza, vara, lanza | obra propia (+ CC0 de antes) |
| `combate/golpe_cuerpo_1.ogg` (+ `mundo_golpe_cuerpo_1/2`) | golpe sordo contra ropa acolchada, sin sangre | sin arma conocida | obra propia (+ CC0 de antes) |
| `combate/golpe_piedra_{1,2}.ogg` | toc duro y gravilla | contra edificios de piedra | obra propia |
| `combate/tiro_jabalina_{1,2}.ogg` | soplo grave que pasa | jabalina, estólica, zagaia | obra propia |
| `combate/tiro_honda_2.ogg` (+ `mundo_honda_disparo`) | honda que gira dos veces y suelta | honda, boleadoras | obra propia (+ CC0) |
| `combate/tiro_arcabuz_{1,2}.ogg` | cazoleta, estampido y eco de campo | arcabuz, espingarda | obra propia |
| `combate/tiro_asedio_1.ogg` | crujido de madera y el brazo contra el tope | catapulta | obra propia |
| `combate/impacto_piedra_{1,2}.ogg`, `impacto_bala_{1,2}.ogg`, `impacto_asedio_{1,2}.ogg` | golpe sordo, chasquido, retumbo con tierra que cae | llegada del tiro | obra propia |
| `combate/edificio_{madera,piedra}_{1,2}.ogg` | madera grande que retumba, piedra con gravilla | edificio golpeado (30 %) | obra propia |
| `combate/derrumbe_2.ogg` | crujido, rugido grave, vigas y piedras (3,2 s) | edificio que cae | obra propia |
| `combate/trabajo_{hacha,pico,azada,martillo}_loop.ogg` | varios aldeanos a su ritmo, 6 s; la cola de la reverberación vuelve al principio y el bucle no salta | bucles de trabajo | obra propia |
| `civ/<civ>/<civ>_elegir_{distancia,montado,asedio}.ogg` (18) | quena y sikus · kull-kull, kakelkultrun y trutruka · mimby y angu'apu · krar y masenqo · kisanji, ngongi y marimba · ranat y khong; sin kebero ni ching en los clics, sin mbaraka, takuapu, begena ni berimbau (4h) | elegir tropa por tipo | obra propia |
| `ui/ui_elegir_{distancia,montado,asedio}.ogg` | golpes de madera | pueblos sin sonido propio | obra propia |

Se pensó en Kenney, OpenGameArt CC0 y los paquetes GDC de Sonniss. No hizo falta: la síntesis da golpes por material más parejos con el resto, y no hay licencias que verificar.

## Mezcla

| Ajuste | Valor (`data/vista_combate.json → mezcla`) |
|---|---|
| Buses | `Musica`, `Efectos` (el mundo), `Interfaz`, `Ambiente`, todos al Master; `audio.gd` los crea si no existen |
| Voces del mundo | 28 `AudioStreamPlayer3D`; si se llenan, se corta la de menos prioridad y más vieja, siempre que no sea más importante que la nueva |
| Prioridades | derrumbe 9, asedio 8, bala 7, muerte 5, golpe 4, edificio 4, tiro 3, impacto 2, trabajo 1 |
| Tope por clase | golpe 6, tiro 5, impacto 5, muerte 3, edificio 3, derrumbe 2, asedio 3, bala 4 |
| Voces de la interfaz | 10 |
| Distancia | el oyente está en el centro de la cámara, 6 m arriba, mirando hacia donde mira ella; alcance = zoom × 0,9 casillas; en el borde, −16 dB; paneo 0,55 |
| Música en la pelea | baja hasta −7 dB con 6 golpes por segundo a la vista; entra en 0,4 s y vuelve en 2,5 s; el ambiente baja −4 dB |
| Opciones | el volumen de «Efectos» mueve los buses Efectos e Interfaz; la música y el ambiente, como antes |

En la prueba, una ráfaga de 120 golpes en el mismo lugar deja 6 voces sonando (el tope de la clase): 114 se cortan por el tope y ninguna roba voz.

## Rendimiento

| Prueba | Antes | Después |
|---|---|---|
| Batalla de 200 soldados, todos los efectos en «Altos» (`--modo=fps --soldados=200 --marchan=0 --pelean=200`, sin niebla), 5 rondas | 41,2–44,7 FPS (proceso 55–69 ms) | 47,2–48,6 FPS (proceso 36–40 ms) |
| Partida con niebla y mapa explorado (`--perf`, guaraníes, llano) | 90 y 113 FPS · 753 objetos | 132 y 103 FPS · 769 objetos |

La batalla va más rápido que antes porque el polvo y los tiros ya no crean ni borran nodos en cada golpe. La niebla nueva (5 muestras más 4 para la veladura y el pase de los árboles) no se nota en la medición, que es ruidosa: entra en la variación de una corrida a otra. Agrega 16 objetos dibujados.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK, hash **3617052205** (igual: solo imagen y sonido) |
| `tests/civ_smoke.gd` | OK, sin errores |
| `tests/test_paleta.gd` | PALETA: OK |
| `tests/iconos.gd` | 780 grillas, 145 íconos, OK |
| `tests/grilla.gd` | GRILLA: OK |
| `tests/sonido_civ.gd` (con la parte nueva: 63 archivos cargan, bucle de 6 s, tope de voces, golpe lejos que no suena, la música baja) | RESULTADO: OK |
| `tests/combate_vista.gd` (nueva: memoria de la niebla, fantasma, topes de partículas y tiros, nodos que se reusan, clases y materiales) | RESULTADO: OK |
| Autotest con ventana, `--autotest --civ=guaranies --terreno=llano` | AUTOTEST: OK, 251 comprobaciones, dos veces (la segunda, después de los árboles en la niebla) |

## Tropiezos

- **Las figuras salieron negras** en la primera captura. El cuerpo animado ya usa un `instance uniform` («tono», `aldeano_animado.gd`) y Godot le da a cada uno un índice por orden: el «golpe» del pase superpuesto leía el tono (1,0) y pintaba la figura entera. Se arregló con `instance_index(7)`.
- **Reproductores 2D y 3D en el mismo arreglo tipado** al callar el sonido: errores de `TypedArray`. Ahora es un arreglo sin tipo.
- **El bucle de hacha duraba 8,4 s** en lugar de 6: la reverberación alargaba la cola. Ahora la cola vuelve al principio (`_plegar`) y el bucle no salta.
- **`generar_respuesta.py` no corre** desde que `KULL` salió de `generar_sonidos.py` (C-53 a). El generador nuevo define su propio `KULL` (247 Hz, 4h). El viejo queda así; no hacía falta regenerarlo.
- **Flechas enormes** cerca de la cámara en la primera tanda: arco alto, grosor 0,035 y plumas de 3 veces el grosor. Se bajaron (flecha de 0,4 por 0,022, arco 0,1; jabalina de 0,75) y los aros de baja se achicaron (0,9, crecen la mitad).
- **El tooltip no salía en la captura**: el enemigo elegido quedaba bajo la barra de arriba y la herramienta corre con el controlador apagado. Ahora la herramienta elige un enemigo lejos del HUD y fija el «bajo el mouse» a mano.
- **Capturas que no se guardan** en el autotest (`screenshots/` no existe en la copia de trabajo): es del entorno, no del juego.

- **Fusión tardía (2026-12-02)**: esta rama no había entrado a main por error; se fusionó después de las etapas 70, 71, 73, 74, 75 y 76 (`merge-72`). Conflictos resueltos así: queda el aro fino de selección de la 76 (`_ring_sel`, `interfaz.json → mundo.anillo`) y sale el más grueso de esta etapa (`vista_combate.json → legibilidad.anillo`, borrado); el aro rojo del blanco sigue. Al morir: primero los fantasmas de edificios, el aviso de baja y los sonidos de muerte y derrumbe de esta etapa, después los cuerpos y derrumbes de `Pulido` (71). En el cuadro corren `pulido.render`, `_render_focos()` y `efectos.paso()`. Árboles: el tono propio de cada árbol (76) siempre, y la niebla la pone `niebla_objeto.gdshader`. Suelo: la niebla de `niebla_aplicar()` y la pincelada del límite de la 76, que se adivina también en lo no explorado (`max(luz, 0.3)`). La consulta C-122 de esta etapa pasó a **C-126** (la 70 ya usaba C-122). Hash igual (3519689149); determinismo, paleta, combate_vista, sonido_civ, íconos, grilla, opciones, civ_smoke y autotest en OK. Capturas: `capturas/fusion_batalla.jpg`, `capturas/fusion_niebla_borde.jpg`.

## Pendiente y consultas

- **C-126** (era C-122): ¿palabras breves en la lengua de cada pueblo al elegir y al ordenar, grabadas por hablantes? Hoy son golpes y notas, sin voz.
- La memoria de la niebla deja ver el edificio con el aspecto de la última vez. No muestra la obra que avanzó ni el daño nuevo, como en el AoE4.
- El daño y el fuego de los edificios, las etapas de obra y las muertes son de otro agente (animación). Este paso no los toca.

## Commits

- `Etapa 72: combate y niebla que se leen` (rama `worktree-agent-a5ce3d0f42f7f709d`; con los WIP previos)
- `Fusión de la etapa 72 en main` (rama `merge-72`, 2026-12-02)

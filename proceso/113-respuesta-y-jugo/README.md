# 113 · Respuesta y jugo (2026-12-10)

## Pedido

> Jugo al nivel del AoE4: cada acción del jugador y cada suceso importante tiene una respuesta inmediata, en capas y con gusto. Solo imagen y sonido: la simulación y el hash no cambian (827098674).

El equipo de *game feel* (diseño de la experiencia, sonido y efectos), con los veteranos del AoE4 revisando y las reglas de los historiadores: **nada de gritos de guerra ni de idiomas inventados**; foley, herramientas, materiales e instrumentos del pueblo. En orden:

1. **Acuse de la orden**: un sonido corto por tipo de orden (mover, atacar, juntar, construir, refugiarse, orden inválida), variado y sin palabras, con espera para que cuarenta unidades no lo apilen; la marca del clic (de `proceso/101`); un sonido al elegir por clase.
2. **Producción y economía**: la unidad que sale con polvo y sonido; investigación, edad y obra terminada (sonido y polvo); el +N al entregar (opcional).
3. **Combate**: reacción al golpe (estremecerse o aclararse), chispas o polvo por material (sangre opcional y apagada de fábrica), impactos de flechas y piedras, una sacudida de cámara solo con los impactos grandes cerca (opción para apagarla) y la muerte sin gritos (el cuerpo que cae, el arma que se suelta).
4. **Edificios dañados**: humo bajo el 50 %, fuego bajo el 25 %, polvo al derrumbarse.
5. **Mezcla y accesibilidad**: prioridades y realce para que lo importante (ataque, edad) se oiga; volumen por categoría en Opciones; destellos y sacudida que se apagan (fotosensibilidad).

## Lista de control: antes y después

Medida contra el árbol de `main` al empezar (35f80d3d), leyendo el código y en el juego. ✔ hecho, ◐ a medias, ✘ no había.

| # | Qué | Antes | Después |
|---|---|---|---|
| 1a | Sonido de la orden por **tipo** | ◐ solo por función de la tropa (civil, a pie, montado, asedio), el instrumento del pueblo; ningún sonido distinto para mover, atacar, juntar, construir o refugiarse; atacar-mover, patrulla, suelo y refugio desde la grilla callados | ✔ capa de foley por acción (tela, aire del arma, herramienta, tabla, puerta) **debajo** del instrumento; la acción sale de la misma regla que el cursor; también atacar-mover, patrulla, suelo y «refugio» de la grilla |
| 1b | Orden inválida | ◐ solo sin nada propio elegido o cimiento donde no entra | ✔ además la orden que no puede hacer nada (ariete contra gente, refugio lleno): error en lugar del acuse |
| 1c | Que no se apile | ✔ instrumento con espera 0,35 s | ✔ capa con su espera (0,12 s): 40 órdenes en un cuadro → **1** sonido (prueba) |
| 1d | Marca del clic | ✔ `proceso/101` (fina, se cierra) | ✔ sin cambios: ya era la pedida |
| 1e | Sonido al elegir por clase | ✔ aldeano, tropa, distancia, montado, asedio, edificio, del pueblo | ✔ sin cambios |
| 2a | Unidad que sale | ◐ el instrumento «entrenado» (interfaz); nada en el mundo | ✔ polvo a los pies (si se ve) y tela con un paso en el lugar (solo las propias) |
| 2b | Investigación / edad | ✔ sonido de interfaz / fanfarria del pueblo y número que sube | ✔ y ahora **cortan la mezcla** (realce) |
| 2c | Obra terminada | ◐ sonido de martillo y campana, el «pop» del modelo | ✔ el polvo alrededor de la huella lo trae `proceso/114` (`EstadoEdificio.polvo_fin`); esta etapa no lo duplica |
| 2d | +N al entregar | ◐ siempre, con valores en el código | ✔ opción «Números de recursos al entregar», valores en datos; un tic muy bajo de cuentas o tablita (espera 0,6 s) |
| 3a | Reacción al golpe | ✔ gesto de recibir (gente animada) y destello del cuerpo | ✔ el destello se apaga con «Destellos» |
| 3b | Chispas o polvo por material | ✔ metal, madera, cuerpo, piedra | ✔ + **sangre opcional** (dos gotas oscuras que caen; apagada de fábrica) |
| 3c | Impactos de flecha y piedra | ✔ polvo y sonido por clase de tiro | ✔ sin cambios |
| 3d | Sacudida de cámara | ✘ | ✔ solo asedio que cae y derrumbe, cerca del centro; apenas (≤ 0,22 casillas a zoom 28); «Sacudida de cámara» |
| 3e | Muerte sin gritos | ✘ eran quejidos de dolor (`mundo_muerte_*`, «death pain grunts») | ✔ cuerpo que cae en la tierra + el arma que se suelta según su material (madera o metal) |
| 4a | Humo y fuego del edificio | ◐ humo bajo el 66 %, fuego bajo el 33 % | ✔ de `proceso/114` (`EstadoEdificio.danio`, `data/arte_estado_edificio.json`): humo leve bajo el 75 %, humo bajo el **50 %**, humo con fuego, chispas y brasas bajo el **25 %** (lo pedido); se reusa, no se duplica |
| 4b | Polvo del derrumbe | ✔ dos tandas de polvo y escombros | ✔ + sacudida si está cerca |
| 5a | Prioridades | ✔ voces con prioridad y tope por clase; la música baja en la pelea | ✔ clases nuevas con su prioridad y su tope |
| 5b | Lo importante se oye | ✘ | ✔ **realce**: fanfarria, alarma, alertas, campana y edad propia bajan música (−9 dB), ambiente (−8) y mundo (−6) un momento; la interfaz no baja |
| 5c | Volumen por categoría | ◐ general, música, efectos, ambiente (la interfaz iba con los efectos) | ✔ + **Interfaz** aparte |
| 5d | Destellos y sacudida que se apagan | ✘ | ✔ «Destellos» (destello del golpe, fogonazo, parpadeo del aro del blanco) y «Sacudida de cámara» |

## Paso a paso

### 1 · La orden: capa de foley por acción

`src/game/controller.gd`, `respuesta.gd`, `audio.gd`, `data/respuesta.json → sonido.accion`.

- El clic derecho calcula la acción con **la misma regla que el cursor** (`Controller._accion_blanco`: mover, atacar, recolectar_…, construir, reparar, refugio, depositar) y se la pasa al sonido. Atacar-mover, patrulla, atacar el suelo y «refugio» desde la grilla ahora también suenan (antes, callados).
- `GameAudio.orden(función, acción)`: el **instrumento del pueblo** de siempre (dice de quién es; `proceso/24`) y, debajo, la **capa de foley** de la acción (−9 dB, variación de tono ±6 %), con su espera de 0,12 s: cuarenta elegidas dan **un** sonido.
- Si la acción es «no» (el ariete contra gente, el refugio lleno), suena el **error** en lugar del acuse.

### 2 · Producción y economía

`world_view.gd` (`_aparece`), `audio.gd` (`_jugo_mundo`), `ui/mundo_capa.gd`, `data/vista_combate.json → jugo`.

- **Unidad que sale**: cuatro nubecitas a los pies (si se ve y está cerca de la pantalla) y, si es propia, tela y un paso en el lugar (voz 3D, tope 2).
- **Obra terminada**: el martillo con campana de siempre; el polvo alrededor de la huella es el de `proceso/114` (`EstadoEdificio.polvo_fin`, al irse el andamio). Esta etapa tenía uno propio (`_obra_lista`) y se sacó al fusionar `main`, para no duplicarlo.
- **Entrega**: un tic de cuentas o tablita a −19 dB, uno cada 0,6 s como mucho, y el +N de siempre con sus valores en datos y la opción «Números de recursos al entregar».
- Investigación y edad: sus sonidos ya estaban; ahora **realzan** (paso 5).

### 3 · Combate

`efectos_combate.gd`, `world_view.gd`, `rts_camera.gd`, `main.gd`.

- **Muerte sin quejidos**: la lista `sonido.muerte` era de «death pain grunts»; ahora es el cuerpo que cae (golpes sordos filtrados) y, con 70 % de probabilidad, el arma que se suelta según `golpe.arma_material` (madera o metal; los de cuerpo y piedra no sueltan nada que suene). Los quejidos viejos quedan solo en el camino sin vista (`audio.gd → WORLD`), que el juego no usa.
- **Sangre opcional** (`EfectosCombate.sangre`): dos gotas oscuras (#5e1c17) de 6 cm que caen en medio segundo, en golpes y tiros a gente que se ve. **Apagada de fábrica**; Opciones → «Sangre (sutil)».
- **Sacudida** (`RtsCamera.sacudir`): la vista emite `sacudida` con el asedio que cae (suceso `area` y la piedra que llega) y con el derrumbe; la cámara tiembla solo si pasa a menos de `zoom × 0,7` del centro, con fuerza que baja con la distancia (asedio 0,09, derrumbe 0,16, tope 0,22 casillas a zoom 28), 19 Hz y decae en ~0,3 s. Mueve el plano de la imagen (`h_offset`, `v_offset`), no el foco. No en el fondo del menú. Opciones → «Sacudida de cámara».
- El destello del golpe, la reacción y las chispas por material ya estaban (`proceso/72`); el destello y el fogonazo se apagan con «Destellos».

### 4 · Edificios dañados

Lo hizo `proceso/114-obra-y-derrumbe` en paralelo, con funciones para reusar (`src/game/estado_edificio.gd`: `zocalos`, `emisor`, `capa`, `escombros`): tres niveles con `umbrales_pct` 75, 50 y 25 (humo leve; humo, hollín y restos; humo con fuego, chispas, brasas y luz). Eso cumple lo pedido (humo bajo el 50 %, más bajo el 25 %), así que esta etapa **no** agrega fuego propio: había bajado los umbrales del daño viejo (`arte_pulido.json → danio`, 66/33 → 50/25) y ese cambio se deshizo al fusionar, porque `Pulido.danio` ya delega en `EstadoEdificio.danio`. El derrumbe con polvo y escombros por material también es de 114; esta etapa le suma la sacudida y el sonido sin quejidos de alrededor.

### 5 · Mezcla y accesibilidad

`audio.gd`, `ui/opciones.gd`, `data/vista_combate.json → mezcla.realce`.

- **Realce**: la fanfarria, la alarma del pueblo, las alertas de ataque (`alerta_*`, `aviso_sitios`), la campana y el aviso de edad propio bajan la música 9 dB, el ambiente 8 y el mundo 6 (por la fuerza de cada uno), entran en 0,06 s, se quedan 1,4 s y vuelven en 1,2 s. La interfaz no baja. Se suma al «duck» de la pelea de `proceso/72`.
- **Interfaz** con su volumen (antes iba con los efectos).
- Opciones → Pantalla: «Destellos», «Sacudida de cámara», «Sangre (sutil)», «Números de recursos al entregar», con su ayuda; se guardan y «Restablecer» las vuelve a fábrica (sangre apagada).
- Para las capturas: `--sangre=1`, `--sacudida=0`, `--destellos=0`; y la escena `--demo=jugo` (dos casas enemigas dañadas, asedio propio si el pueblo lo tiene, dos grupos que chocan, una obra casi lista y un cuartel que entrena).

## Sonidos nuevos

23 archivos, **149 KB** en total (OGG mono, 5–9 KB cada uno), en `assets/audio/jugo/`, hechos con `tools/audio/jugo.py` de bajadas **CC0 de OpenGameArt** que ya estaban fuera del repositorio (licencia verificada en cada página con `tools/audio/oga_bajar.py`; se volvieron a verificar `rpg-sound-pack` y `68-workshop-sounds`). Créditos en `assets/CREDITOS.md`, `data/fuentes_assets.json` y la pantalla de créditos (`data/creditos.json`: se suma *bart*). Sonoridad por categoría con el ebur128 de ffmpeg (medidas en `tools/audio/medidas_jugo.json`).

| Archivos | Qué | De dónde (CC0) | LUFS |
|---|---|---|---|
| `orden_mover_1..3` | tela, tela pesada, cuero liviano | *RPG Sound Pack* (artisticdude) | −24 |
| `orden_atacar_1..3` | el aire de un arma con un roce de tela | *RPG Sound Pack* | −24 |
| `orden_juntar_1..2` | una tablita, una herramienta | *RPG Sound Pack*, *100 CC0 metal and wood* (rubberduck) | −24 |
| `orden_construir_1..2` | un golpe de martillo en madera | *100 CC0 metal and wood* | −24 |
| `orden_refugio_1..2` | puerta de madera que se cierra | *100 CC0 SFX*, *100 CC0 metal and wood* (rubberduck) | −24 |
| `aparece_1..2` | tela pesada y un paso sordo | *RPG Sound Pack*, *100 CC0 SFX* | −24 |
| `entrega_1..2` | cuentas, tablita aguda | *RPG Sound Pack* | −27 |
| `caida_1..3` | cuerpo que cae en la tierra (golpes sordos filtrados y bajados de tono) | *68 workshop sounds* (bart), *100 CC0 SFX* | −21 |
| `arma_madera_1..2`, `arma_metal_1..2` | el arma que se suelta | *68 workshop sounds* | −23 |

Ninguna voz. La identidad de cada pueblo sigue en su instrumento (la orden, la fanfarria, la alarma, el entrenado: `proceso/24`, 4g y 4h), que suena arriba de la capa de foley. Kenney sigue respondiendo 403 a la bajada automática (como en `proceso/93`): no hizo falta.

## Capturas (antes · después)

`--demo=jugo --civ=tawantinsuyu --nofog --seed=7`, 1920 × 1020, una por segundo de juego (`--serie`), recortes reducidos al 60 %. El «antes» es el mismo árbol con el polvo de la unidad que sale apagado y sin sacudida (el humo y el fuego ya usan los umbrales nuevos en los dos). Crudos fuera del repositorio (`/home/humodev/_01_Projects/raices_113_crudo/`).

**El asedio voltea una casa enemiga** al 22 %: humo y fuego, polvo y escombros (de `proceso/71`, igual en las dos; capturas de antes de fusionar `proceso/114`, que rehízo el daño y el derrumbe). Abajo la cámara además tiembla (en el cuadro de los 8 s se ve el corrimiento de unos píxeles; en movimiento se siente más que se ve).

![Derrumbe, antes arriba y después abajo](capturas/tira_derrumbe.jpg)

**La pelea**, arriba sin sangre (de fábrica) y abajo con «Sangre (sutil)»: dos gotas oscuras por golpe que caen en medio segundo; en una captura casi no se ven, como se buscaba.

![Pelea, sin y con sangre](capturas/tira_pelea_sangre.jpg)

![La escena a los 8 s](capturas/escena_jugo_8s.jpg)

## Pruebas

Después de la última fusión con `main` (con `proceso/109` y `114`; salidas en `pruebas/`):

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **DETERMINISMO: OK**, hash **827098674** (igual) |
| `tests/bench.gd` | 200 unidades, 600 ticks: promedio 4,75 ms, peor 66 ms (presupuesto 100) |
| `tests/combate_vista.gd` | RESULTADO: OK |
| `tests/test_opciones.gd` | OPCIONES: OK |
| `tests/test_paleta.gd` | PALETA: OK |
| `tests/sonido_civ.gd` | RESULTADO: OK (antes de fusionar) |
| `tests/jugo.gd` (nueva) | RESULTADO: OK: 23 sonidos cargan y son cortos, muerte sin quejidos, las 10 acciones del cursor con capa, 40 órdenes → 1 capa, realce que baja la música y vuelve, sacudida solo cerca, nunca con un golpe común ni con la opción apagada, polvo al salir, sangre y destellos según Opciones, ida y vuelta de las opciones |
| Autotest con ventana, `--autotest --civ=palmares --terreno=llano` | **AUTOTEST: OK**, 263 controles, sin `SCRIPT ERROR` (ver tropiezos) |

Captura del juego a los 3 s (Palmares, llano): ![Palmares a los 3 s](capturas/captura_palmares_3s.jpg)

## Tropiezos

- **La sacudida y el autotest.** La primera corrida del autotest falló en tres controles de la huella fantasma de `fluidez 2`: el autotest tira una casa propia a unas casillas de la cámara, el derrumbe sacudía la imagen, y el punto de pantalla que calcula un cuadro no era el mismo dos cuadros después. Con `--sacudida=0` esos tres pasan. Dos arreglos: `RtsCamera.ground_at` calcula con la cámara quieta (el punto del clic no tiembla aunque la imagen sí) y el autotest corre sin sacudida (mide la puntería del mouse cuadro a cuadro). Después, **AUTOTEST: OK** a la primera. En la corrida sin sacudida falló una vez el «aviso anticipado de población» (temporización; pasó en las otras dos).
- **Palmares no tiene asedio** (`sin_unidades: catapulta`): la escena `--demo=jugo` se cortaba al crear la catapulta. Ahora solo la pone si el pueblo la tiene, y las tiras se sacaron con Tawantinsuyu.
- `seq` con la configuración regional en español escribe «1,5»: la lista de `--serie` salía rota (95 capturas). Con `LC_ALL=C`, una por segundo.
- El nombre `b` ya estaba en `_demo`: la escena nueva usa `jb`, `jc`, `jfoe`.
- La prueba nueva tenía una cámara viva cuando miraba el polvo, y la vista recorta por el cuadro de la cámara: se quita antes.
- Kenney sigue con 403 a la bajada automática: alcanzó con los paquetes CC0 de OpenGameArt que ya estaban bajados.
- En una captura la sangre casi no se ve (dos gotas de 6 cm que duran medio segundo): es lo buscado («restringida»). La sacudida tampoco se aprecia en cuadros sueltos.
- Falta: una tira de la unidad que sale (el cuartel de la escena quedó fuera del cuadro; lo cubre `tests/jugo.gd`) y un video corto con sonido para escuchar la mezcla.

## Commits

- `c51ca0c7` Proceso 113 (en curso): respuesta y jugo
- `4330bc73` Merge main en la etapa 113
- `fa5db4aa` arreglos del autotest, escena `--demo=jugo`, capturas, pruebas e índice
- `2f300a4b` Merge main (con `proceso/109` y `114`)
- el de este cierre: se reusa el daño y el polvo de obra de `proceso/114` (sin duplicar), pruebas repetidas

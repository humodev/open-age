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
| 2c | Obra terminada | ◐ sonido de martillo y campana, el «pop» del modelo | ✔ y polvo alrededor de la huella |
| 2d | +N al entregar | ◐ siempre, con valores en el código | ✔ opción «Números de recursos al entregar», valores en datos; un tic muy bajo de cuentas o tablita (espera 0,6 s) |
| 3a | Reacción al golpe | ✔ gesto de recibir (gente animada) y destello del cuerpo | ✔ el destello se apaga con «Destellos» |
| 3b | Chispas o polvo por material | ✔ metal, madera, cuerpo, piedra | ✔ + **sangre opcional** (dos gotas oscuras que caen; apagada de fábrica) |
| 3c | Impactos de flecha y piedra | ✔ polvo y sonido por clase de tiro | ✔ sin cambios |
| 3d | Sacudida de cámara | ✘ | ✔ solo asedio que cae y derrumbe, cerca del centro; apenas (≤ 0,22 casillas a zoom 28); «Sacudida de cámara» |
| 3e | Muerte sin gritos | ✘ eran quejidos de dolor (`mundo_muerte_*`, «death pain grunts») | ✔ cuerpo que cae en la tierra + el arma que se suelta según su material (madera o metal) |
| 4a | Humo y fuego del edificio | ◐ humo bajo el 66 %, fuego bajo el 33 % | ✔ humo bajo el **50 %**, fuego bajo el **25 %** (lo pedido) |
| 4b | Polvo del derrumbe | ✔ dos tandas de polvo y escombros | ✔ + sacudida si está cerca |
| 5a | Prioridades | ✔ voces con prioridad y tope por clase; la música baja en la pelea | ✔ clases nuevas con su prioridad y su tope |
| 5b | Lo importante se oye | ✘ | ✔ **realce**: fanfarria, alarma, alertas, campana y edad propia bajan música (−9 dB), ambiente (−8) y mundo (−6) un momento; la interfaz no baja |
| 5c | Volumen por categoría | ◐ general, música, efectos, ambiente (la interfaz iba con los efectos) | ✔ + **Interfaz** aparte |
| 5d | Destellos y sacudida que se apagan | ✘ | ✔ «Destellos» (destello del golpe, fogonazo, parpadeo del aro del blanco) y «Sacudida de cámara» |

## Paso a paso

PASOS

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

CAPTURAS

## Pruebas

PRUEBAS

## Tropiezos

TROPIEZOS

## Commits

COMMITS

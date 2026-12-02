# 75 · Tráiler (2026-12-02)

> **Pedido:** un tráiler del juego para mostrar: 60 a 90 s, 1080p a 30 cuadros, con la identidad del juego (seis pueblos del sur global, 1400–1800), la elección de pueblo, las bases, la gente trabajando, una batalla, montados y el elefante, obras, fuego y derrumbe, sitios sagrados, el terreno, la interfaz pintada, una maravilla y el cartel final «Raíces». Con un modo de cinemática por datos, carteles en el estilo pintado, música que se pueda redistribuir y un script que lo rehaga todo.
>
> **Corrección del autor a mitad de camino:** las bases ya armadas con la gente quieta no sirven. El tráiler tiene que parecer **juego de verdad**: casi todo sale de partidas de IA contra IA adelantadas al momento justo y grabadas a velocidad normal, con la cámara detrás de la acción, dos o tres tomas con la interfaz y órdenes dadas, y muy pocas tomas de vitrina. Se rehízo el guion entero.

## Los videos

Fuera del repositorio, en `/home/humodev/_01_Projects/raices-trailer/`:

| archivo | qué es |
|---|---|
| `trailer_1080p.mp4` | 1920×1080, 30 cuadros, H.264 CRF 18, AAC 256k: **1:19 (78,6 s)**, 131 MB |
| `trailer_redes.mp4` | 1280×720, CRF 23 con tope de 3 Mb/s, AAC 160k, para redes: 78,6 s, 25 MB |
| `trailer_cuadrado.mp4` | 1080×1080 (el centro de la imagen), para redes: 78,6 s, 48 MB |

Hoja de contactos (un cuadro por toma, en orden):

![Hoja de contactos](img/hoja.jpg)

Tres cuadros:

![Tawantinsuyu en la sierra, minuto 11](img/tawantinsuyu.jpg)

![La pelea del minuto 15 en la sierra](img/batalla.jpg)

![La maravilla guaraní en obra](img/maravilla.jpg)

## Guion (storyboard)

Unos 79 s en 19 tomas, con fundidos de medio segundo. Lo que se ve sale casi todo de tres partidas de IA contra IA en dificultad difícil: **A** Tawantinsuyu contra guaraníes en la sierra (semilla 3), **B** Etiopía contra Palmares en las mesetas (semilla 5) y **C** Ayutthaya contra mapuches en la llanura (semilla 7). Los momentos los encontró `--explorar` (abajo).

| # | toma | s | qué se ve | de dónde |
|---|---|---|---|---|
| 1 | apertura | 3,5 | Cartel: los seis estandartes, «Seis pueblos del sur global · 1400 – 1800» | cartel |
| 2 | pueblos | 5,5 | La pantalla de elección de pueblo pasa por los estandartes y sus fichas (con la interfaz) | menú, vitrina |
| 3 | tawantinsuyu | 4,2 | La base inca en la sierra, minuto 10:50: andenes, caminos, la kallanka real en obra, gente que va y viene | A |
| 4 | guaranies | 3,8 | La base guaraní, minuto 11, con el monte en obra | A |
| 5 | etiopia | 3,8 | La base etíope en las mesetas, minuto 6:40, establo e iglesia empezados | B |
| 6 | palmares | 3,8 | El mocambo de Palmares, minuto 5:40, el quilombo central en obra | B |
| 7 | ayutthaya | 3,8 | La base de Ayutthaya, minuto 5, con agua | C |
| 8 | mapuches | 3,8 | La base mapuche, minuto 5:30 | C |
| 9 | trabajo | 4,5 | Cerca: aldeanos incas con su carga, la cámara los sigue | A, minuto 1:12 |
| 10 | paisaje | 5,0 | Vuelo alto sobre la sierra: lomas, bosque, quebradas | A, minuto 10 |
| 11 | jugar | 5,5 | **Con interfaz:** se eligen tres aldeanos, la grilla en «construir», los cimientos de una casa y después la tropa elegida y mandada; los recursos corren | A, minuto 8:25, el jugador 0 sin IA |
| 12 | defender | 2,4 | Cartel «Defender lo propio» con la faja inca | cartel |
| 13 | batalla | 6,0 | La primera pelea grande (46 golpes en 5 s): galgueros, boleadores, honderos; la cámara sigue la pelea | A, minuto 15 |
| 14 | jugar_tropa | 4,5 | **Con interfaz:** el ejército elegido en medio de la pelea tardía | A, minuto 26 |
| 15 | montados | 5,5 | Elefantes de Ayutthaya y jinetes contra la infantería montada mapuche; la cámara sigue a los elefantes | demo de batalla poblada |
| 16 | fuego | 6,0 | Asedio guaraní: el puesto de vigía inca arde, con humo, y la tropa pasa | A, minuto 27:40 |
| 17 | sitio | 4,5 | Un sitio sagrado de la sierra, tranquilo, hasta que se levanta la bandera de quien lo cuida | A, minuto 6:20 |
| 18 | maravilla | 6,0 | La maravilla guaraní del monte en obra, con la gente trabajando y el pueblo atrás | A, minuto 36 |
| 19 | final | 6,0 | Cartel «Raíces · Estrategia en tiempo real · 1400 – 1800», las seis fajas y los créditos de la música | cartel |

**Criterios de respeto** (las reglas de los historiadores, `proceso/25`): ninguna pelea es de un pueblo contra el que lo sometió de verdad (nada de coloniales contra pueblos originarios ni de Palmares arrasado: la partida B tenía a Etiopía tirando abajo el mocambo y el quilombo central y **no se usó**); las peleas son entre pueblos del juego que no se cruzaron o en partidas inventadas, cortas y de lejos, sin cámara lenta ni cuerpos de cerca. Lo sagrado no es espectáculo: el sitio sagrado va quieto y sin pelea, el rewe mapuche no se enfoca y la música no usa la pifilka (ceremonial, C-08 a). Los textos son descriptivos.

## Cómo se hace

### La cinemática (`--cine`)

`src/game/cine.gd` (nuevo) lee una toma de `data/trailer.json` y la graba: `godot --path . --write-movie x.png --fixed-fps 30 -- --cine=<toma>`.

- **Los argumentos de la toma** (`args`) son los mismos de la línea de comandos (`aivai`, `civ`, `rival`, `terreno`, `seed`, `dificultad`, `demo`, `menu`, `abrir`…) y se suman a los de verdad (`main.gd`, al leer los argumentos).
- **`previo_s`:** antes de armar la vista se simula la partida esos segundos sin dibujar (36 minutos de la partida A tardan unos 3 minutos). Así el Movie Maker no graba el camino.
- **`entrada`:** segundos que se graban antes de que empiece la cámara (cargas, aparición de la gente, la cámara que alcanza la acción) y que se cortan al editar.
- **Cámara:** `claves` con foco, zoom, giro (`yaw`, nuevo en `RtsCamera.yaw_cine`) e inclinación; el tiempo se suaviza entero (`suave` o `muy_suave`) y las claves se interpolan. El foco es relativo a `desde` (la base, la capital, la del jugador 1, el centro, el sitio sagrado o la maravilla más cercanos, la cámara de una demo) o a un `punto` del mapa.
- **`seguir`:** la cámara va detrás de la pelea (los golpes de los últimos 2,5 s dentro de un radio, que `main.gd` le pasa en cada paso), de unidades de unos tipos (los elefantes, los aldeanos de un jugador) o del ejército de un jugador, con un retardo suave.
- **Acciones**, por el camino normal de los controles: `seleccionar` (como un clic), `construir` (aldeanos, grilla en «construir» y el fantasma en el lugar libre más cercano) y `colocar` (el clic que pone los cimientos), `orden` (clic derecho), `pueblo` (la tarjeta de la elección), y las de vitrina `marcha`, `danar` y `derribar`. `sin_ia_local` saca la IA del jugador 0 para que lo manejen las acciones.
- **Sin interfaz** salvo `hud: true`. La música del juego se apaga (va al editar) y quedan los efectos, que el Movie Maker graba junto con la imagen.
- **`--vista=ruta.png`** (sin Movie Maker): tres capturas por toma, para armar las claves sin grabar.

Solo dibuja: `src/sim/` no cambió. Lo que la cinemática le toca a la simulación (tropa que aparece, daño, derrumbe) es lo mismo que ya hacían las demos de `main.gd`, y solo corre con `--cine`. `--cine` y `--explorar` no leen ni escriben las opciones del jugador ni guardan partidas.

### Buscar los momentos (`--explorar`)

`godot --headless --path . -- --aivai --civ=tawantinsuyu --rival=guaranies --terreno=sierra --seed=3 --dificultad=dificil --explorar=1800 --registro=a.jsonl` juega la partida sin dibujar y anota, con su segundo y su lugar: la pelea más fuerte de cada ventana de 5 s (golpes y tipos que pelean), las obras empezadas, las edades, los sitios tomados, las maravillas y los edificios que caen. Con eso se eligió el `previo_s` y el `punto` de cada toma. Como la toma corre la misma partida con los mismos argumentos, lo que pasa es lo mismo (la simulación es determinista).

| partida | lo que se usó |
|---|---|
| A · Tawantinsuyu y guaraníes, sierra, semilla 3 | obras de 1:10 en adelante, kallanka real 10:50, sitio del centro 6:25, pelea de 46 golpes 15:05, pelea tardía 26:15, asedio 27:40, maravilla del monte desde 28:36 |
| B · Etiopía y Palmares, mesetas, semilla 5 | iglesia y establo 6:37, quilombo central 5:24 (el asedio de 17:45 a 19:30 contra Palmares no se usa) |
| C · Ayutthaya y mapuches, llanura, semilla 7 | el wat a los 5:45; los elefantes no salieron en 25 minutos, por eso la toma de montados es una demo poblada |

### Carteles, rótulos y montaje

`tools/trailer.py` (lo llama `tools/trailer.sh`):

1. **grabar:** cada toma con el Movie Maker, de a una y con tope de memoria (`systemd-run`, 6 GB; espera a tener 8 GB libres), a PNG y WAV en `raices-trailer/tmp/<toma>/`; enseguida se pasa a H.264 casi sin pérdida (CRF 12) cortando la entrada, y se borran los PNG.
2. **carteles:** con Pillow, sobre el papel pintado de la interfaz (`assets/ui/hud/superficie.webp`, con viñeta), las fajas tejidas de los pueblos (`assets/ui/hud/<pueblo>/faja.png`, de `proceso/68`), los estandartes de `proceso/74` y la letra de la interfaz (Fira Sans). Los rótulos de abajo a la izquierda son una placa del mismo papel con la faja del pueblo.
3. **montar:** ffmpeg con un solo grafo: fundidos encadenados (`xfade` y `acrossfade`), rótulos que entran y salen, un grado de color suave (contraste y saturación un poco arriba, sombras apenas frías y luces cálidas), fundido de negro al principio y al final, la música por tramos y los sonidos del juego debajo, normalizado a −15 LUFS. Después, la versión para redes y la cuadrada.
4. **hoja:** un cuadro del medio de cada toma para la hoja de contactos (≤300 KB) y las tres fotos de este README.

### Cómo se rehace

```
tools/trailer.sh                      # todo (unos 45 minutos)
tools/trailer.sh grabar batalla,fuego # rehacer tomas sueltas
tools/trailer.sh montar               # volver a editar sin grabar
tools/trailer.sh vista batalla        # tres capturas para ajustar las claves
```

Cuando cambie el arte o la luz (la pasada de realismo que viene), alcanza con `tools/trailer.sh`. Si cambia la simulación o la IA, la partida de cada semilla es otra: hay que buscar los momentos de nuevo con `--explorar` y corregir `previo_s` y `punto` en `data/trailer.json`. Ninguna toma enmarca el borde del mapa (las de las bases del jugador 1, que está en la esquina lejana, miran hacia el centro con el giro de 210–240°).

## Música

Todas se pueden redistribuir sin pedir permiso; igual van en el cartel final.

| tramo | pista | autor | licencia |
|---|---|---|---|
| de la apertura a «Defender lo propio» | «Peru Style 3» (`tawantinsuyu/musica_andes_flauta_de_pan_1.ogg`), https://opengameart.org/content/peru-style-3 | Tozan | CC0 |
| de la batalla al asedio | «March of Manganda» (`musica_marcha_batalla.ogg`), https://opengameart.org/content/march-of-manganda | Eldritch Grim | CC0 |
| del sitio sagrado al final | ngoma y marimba sintetizadas (`palmares/musica_palmares_ngoma_marimba_1.ogg`) | obra propia del proyecto (`tools/audio/`) | la del juego |

No se usaron las pistas CC BY-SA (sikuri) ni CC BY (masenqo), así el tráiler no arrastra esas licencias, ni la pifilka mapuche (uso ceremonial). Los efectos son los del juego, grabados con cada toma.

## Tropiezos

- **Primer corte descartado por el autor:** las bases de `--demo=base_completa` se veían lindas pero muertas. Se cambió a partidas de verdad y se agregaron `--explorar`, `seguir`, las órdenes por los controles y `sin_ia_local`.
- **El Movie Maker graba a 6 % del tiempo real** (19 s por cada 3 s): casi todo es la escritura de PNG. Por eso `--vista` para armar las claves y la toma entera solo al final.
- **El fantasma de la casa salía rojo** («El lugar está ocupado»): `construir` ahora busca el lugar libre más cercano y pone el cursor en su centro.
- **El aldeano que se seguía estaba adentro de un edificio:** `seguir` deja afuera a los que están guarecidos.
- **El borde del mapa** asomaba arriba en las bases del jugador 1 y en la maravilla con la cámara baja: giro hacia el centro e inclinación más alta.
- **El derrumbe no entró:** el almacén que cae a los 27:49 queda fuera de cuadro cuando la cámara mira el puesto de vigía que arde, y el rótulo pasó a «Asedio y fuego». Para el próximo corte: seguir el edificio que cae (`seguir` con un tipo de edificio) o la acción `derribar` de la demo de base.
- **La maravilla a los 30 minutos era un cimiento vacío:** se adelantó a los 36.
- **La IA de Ayutthaya no hizo elefantes en 25 minutos**, así que montados y elefantes salen de la demo de batalla con dos grupos más que se atacan.
- La letra serif del sistema (Noto Serif Display) no estaba en la versión pedida y quedó la de la interfaz, Fira Sans: además es la misma del juego.

## Pruebas

En `pruebas/`, todas en OK y sin SCRIPT ERROR:

- `test_determinism`: hash 3519689149, la salida idéntica a la de `proceso/74` (no se tocó `src/sim`).
- `civ_smoke`, `test_opciones` (816 grillas en `iconos`) y el autotest con ventana de los guaraníes (`AUTOTEST: OK`): el juego normal no cambia con `--cine` ni con `--explorar`.

Cada toma se revisó antes de editar (cuatro cuadros y cuánto cambia la imagen entre ellos); se regrabaron siete: las bases del jugador 1 por el borde del mapa, los aldeanos, la casa que no entraba, el fuego más cerca y la maravilla dos veces.

## Commits

- Proceso 75: tráiler (cinemática por datos, buscador de momentos, carteles, montaje y storyboard)

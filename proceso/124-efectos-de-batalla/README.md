# 124 · Efectos de batalla que se leen (2026-12-18)

## Pedido

> Efectos de batalla al nivel del AoE4 que se lean desde la cámara del juego: lluvia de flechas con estela visible de lejos, piedras de honda y boleadoras con su arco; polvo de la carga, del choque y de la caballería que corre; humo blanco de la pólvora (cañones de Etiopía y Ayutthaya, arcabuceros) que se queda y se va con el viento; esquirlas de piedra y astillas de madera cuando pega el asedio; columna de humo del edificio que arde visible de lejos (y una marca sutil en el minimapa); polvo al caer un cuerpo; polvo del pisotón del elefante; salpicaduras en los vados. Solo imagen: el hash no cambia.

Ítem 6 de `docs/analisis/brecha-aaa.md` (A6 de `PENDIENTES.md`). El equipo de efectos con los veteranos del AoE4.

## Qué se hizo

**Reservas fijas de `GPUParticles3D`** (`src/game/efectos_batalla.gd`, hijo de `EfectosCombate`). Una reserva por clase, armada al empezar con el tamaño de la calidad alta (106 emisores de una tanda); cada efecto toma el emisor siguiente de su clase (el más viejo si están todos ocupados) y lo vuelve a disparar. Nada se crea ni se borra en la pelea, como las reservas de `proceso/72`. Los MultiMesh de chispas y polvo chico de `proceso/72` siguen igual; esto va encima.

**Atlas propio** (`assets/vfx/atlas_batalla.png`, 512 × 512, 113 KB): `tools/vfx/atlas_batalla.py`, obra propia hecha con código (numpy, semilla fija), sin IA ni material de terceros, así que no hizo falta ComfyUI ni la GPU. 4 × 4 cuadros en gris con alfa (el color lo pone la partícula): bocanadas de humo con luz de arriba, nubes de polvo bajas y rotas, esquirlas de piedra facetadas, astillas de madera con veta, gotas y abanicos de rocío.

| Efecto | Dónde sale | Clase en `batalla.clases` |
|---|---|---|
| Humo blanco de la pólvora, que dura 6 s, crece y se va con el viento | arcabuz (`humo` del tiro «bala») y la pieza de asedio que se dibuja como cañón (`data/arte_asedio.json → por_pueblo`: Etiopía, Ayutthaya, Birmanos, guaraníes), con nube 1,9 veces más grande | `polvora` |
| Tiro del cañón: bala oscura y chata con estela, humo y fogonazo; al caer, polvo y sacudida como el asedio | `WorldView._clase_tiro` (asedio de área y tiro directo) | tiro `canon` en `proyectiles.clases` |
| Polvo de la carga y de la carga frenada | `_on_carga` | `polvo_carga` |
| Pisotón del elefante | `_on_carga` («pisoton») | `pisoton` |
| Polvo del choque cuerpo a cuerpo (no en cada golpe: 30 % en alta, 12 % en baja) | `_on_hit` sin distancia contra gente | `polvo_choque` |
| Polvo detrás de la caballería que corre y del elefante que anda | muestra cada 0,2 s de los montados y elefantes que se mueven a la vista, en cuadro y a menos de 75 m de la cámara; tope por muestra | `polvo_galope`, `polvo_elefante` |
| Salpicaduras al cruzar el vado | la misma muestra: quien se mueve en una casilla de agua | `salpicadura` |
| Esquirlas de piedra o astillas de madera | el asedio que pega en un edificio (al llegar el tiro), el ariete y el asedio de área (según el material del edificio, como el sonido) | `esquirlas_piedra`, `astillas_madera` |
| Polvo cuando el cuerpo toca el suelo (0,35 s después de la baja; montados y elefantes más tarde y más grande) | `EfectosCombate.baja` | `polvo_caida` |
| Columna de humo del edificio que arde: alta (caja de 16 m), oscura abajo y gris arriba, torcida por el viento | el nivel con fuego de `EstadoEdificio.danio` (`proceso/114`); su LOD propio llega más lejos que el humo bajo (160 m en alta, 90 en baja; tope 8 y 3) | `columna` |
| Marca en el minimapa: brasa y voluta gris corrida con el viento | `mundo_minimapa.gd`, edificios a la vista en el nivel con fuego | `minimapa` |
| Estela de flechas y jabalinas más clara y larga, que engorda con la distancia a la cámara (hasta 2,6 veces) | `_paso_tiros` | `estelas` |
| Honda y boleadoras con más arco; las boleadoras son tres bolas que giran | `proyectiles.clases.piedra`, `bola` (forma `bolas`) | — |

Todos los números en `data/vista_combate.json → batalla` (y `proyectiles`). **Calidad alta y baja** (`batalla.calidad`): la baja (Opciones → Pantalla → «Efectos de combate» baja, o el preset gráfico «Bajos») usa menos de la mitad de los emisores, la mitad de partículas por tanda, 3 rastros por muestra en lugar de 10, sin fundido con el suelo (proximity fade) y 3 columnas hasta 90 m. Viento común (`batalla.viento`), con el mismo rumbo que el humo de `proceso/114`. `--efectos_batalla=0` apaga todo (para las tiras de «antes»). `--demo=batalla --por_lado=N` (de fábrica 30) arma la batalla de 200.

## Antes y después

`tools/efectos_batalla_tiras.gd` (Etiopía en vados y Ayutthaya en llano, 1920 × 1080, `--nofog`), con la **cámara del juego (zoom 28)**; «antes» es el mismo árbol con `--efectos_batalla=0` (los arcos nuevos de honda y boleadoras, la forma de las boleadoras y la estela clara quedan en los dos). Recortes y JPG con `tools/vfx/tiras_antes_despues.py`. Los sucesos se disparan por la vista (`WorldView.on_tick`) como en el juego.

**Andanada** (14 tiradores, dos tandas; 0,12 – 0,75 s): la estela clara y más gruesa de lejos se lee como lluvia de flechas; piedras y boleadoras suben más.

![andanada](capturas/tira_andanada.jpg)

**Pólvora** (6 arcabuceros y el cañón; 0,25 – 7 s): antes la nube se iba en un segundo; ahora queda una cortina blanca que crece y se corre con el viento.

![pólvora](capturas/tira_polvora.jpg)

**Carga** (6 jinetes al galope contra lanceros; 0,9 – 4 s): polvo detrás de los caballos, nube del choque y polvo de los que caen.

![carga](capturas/tira_carga.jpg)

**Asedio** (dos cañones contra una torre de piedra y un ariete contra una casa; 0,3 – 1,3 s): el humo de los cañones abajo, y astillas y polvo donde pega el ariete. Las esquirlas de la torre todavía se leen poco con este zoom.

![asedio](capturas/tira_asedio.jpg)

**Columna de humo** (casa al 18 %, zoom 28, 40, 55 y 70): con zoom 70 la columna sigue a la vista.

![columna](capturas/tira_columna.jpg)

**Vado** (8 que cruzan; 1,5 – 5,6 s): salpicaduras en el agua baja.

![vado](capturas/tira_vado.jpg)

**Elefantes** (Ayutthaya, tres chang suek que andan y pisan): polvo al andar y el pisotón.

![elefante](capturas/tira_elefante.jpg)

## Cuadros por segundo

La batalla de 200 (`--demo=batalla --por_lado=100`, Etiopía en llano, sin niebla), 12 s de pelea después de 6 s, sin tope ni sincronía (`tools/efectos_batalla_tiras.gd --modo=fps`):

| Preset | Sin efectos de batalla | Con efectos de batalla |
|---|---|---|
| Alto | 35,6 fps (peor décimo 29,3) | 34,7 fps (28,9) |
| Bajo | 37,6 fps (30,6) | 37,1 fps (29,8) |

Cuestan 2–3 % en alto y 1 % en bajo: el trabajo de las partículas va en la GPU y la muestra de rastros cada 0,2 s es corta. `tests/fps_tardio.sh` sigue en OK (minuto 40, ver Pruebas).

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | DETERMINISMO OK, hash **2450488439** (igual que `main`) |
| `tests/combate_vista.gd` (13 controles nuevos: reservas que no crecen, tope por calidad, pólvora del arcabuz y del cañón, esquirlas al llegar, polvo de la caída con retraso, columna, `--efectos_batalla=0`) | OK |
| `tests/jugo.gd` | OK |
| `tests/test_opciones.gd` | OK |
| `tests/test_paleta.gd` | OK |
| `tests/fps_tardio.sh` | OK: 4v4 alto 38,2 y bajo 41,3 fps; FFA de 8 alto 45,8 y bajo 55,6 (umbrales 20 y 26) |
| Autotest con ventana (`--autotest --civ=etiopia --terreno=llano`) | AUTOTEST: OK, a la primera |

Salidas en `pruebas/` (del autotest, solo el resumen: el resto eran avisos viejos de la grilla, `controller.gd:499`, que no son de esta etapa). Los cuadros crudos de las tiras quedan fuera del repositorio.

## Tropiezos

- **Sin lugar para Godot.** La regla es menos de 3 instancias de prueba fuera del menú; con los torneos, mapas y capturas de las etapas 122, 123, 125 y 126, la primera prueba esperó unas cuatro horas. Las corridas se hicieron en lotes (`.lote*_124.sh`, privados) con un lanzador que espera lugar cada 150 s, de a una.
- **Esquirlas del asedio que no se leían.** En la primera tira el tiro caía arriba del recorte y el humo que quedaba de la escena de la pólvora entraba por la esquina; la escena se movió a otro lugar y se encuadró en la torre. Con el zoom del juego las esquirlas de 10–22 cm no se veían: pasaron a 24–55 cm, más cantidad, y salen con una nube de polvo del golpe (`batalla.esquirlas_polvo`). Las astillas del ariete en la casa ahora se ven; las de la torre siguen sutiles a zoom 28 (queda para un retoque: quizás un destello del impacto).
- **El cuadro del atlas.** `anim_offset` elige el cuadro (de 0 a 15) y `anim_speed` 0 lo deja fijo; las esquirlas son un solo trozo por cuadro (con racimos, cada partícula parecía muchas).
- Sin ventana las tandas de una vez no terminan solas: la prueba apaga los emisores a mano antes de contar los de la calidad baja.

## Archivos

- `src/game/efectos_batalla.gd` (nuevo), `efectos_combate.gd`, `world_view.gd`, `estado_edificio.gd`, `ui/mundo_minimapa.gd`, `main.gd` (`--efectos_batalla`, `--por_lado`)
- `data/vista_combate.json → batalla`, `proyectiles.clases.canon`, `bola`, `piedra`, `flecha`, `sonido.tiro.canon`, `sonido.impacto.canon`
- `assets/vfx/atlas_batalla.png`; `tools/vfx/atlas_batalla.py`, `tools/vfx/tiras_antes_despues.py`, `tools/efectos_batalla_tiras.gd`
- `tests/combate_vista.gd`

## Commits

- `70b628c0` arranque
- `4a2cc06b` efectos de batalla (código, datos, atlas, prueba)
- el de este README: pruebas, tiras, cuadros por segundo y documentos

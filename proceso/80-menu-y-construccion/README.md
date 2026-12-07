# 80 · Menú colorido y construcción como el AoE4

> **Pedido (2026-12-06):** un menú principal nuevo como el del AoE4, pero **colorido**: «mejores colores, evitar colores oscuros cercanos al negro; prefiero un tema más colorido, que es la verdadera naturaleza de América Latina». Paleta de día sacada de los tejidos y la pintura de los seis pueblos, un fondo grande pintado, la jerarquía del AoE4 (botones grandes, chicos y un panel destacado), botones con las fajas de cada pueblo y la misma paleta en las pantallas de campañas, partida a medida, red, opciones y créditos. Contraste legible de 1366×768 a 4K. Al final, una **variante clara del HUD**, apagada por defecto, para que el autor decida. Además, el **modo de construir** como el AoE4: plano del edificio que se lee (válido y no válido), cuadrícula solo al colocar, obras encoladas con Mayús que quedan como planos hasta que se levantan, la línea del aldeano a la obra, la huella y el trazo del muro, y la barra de avance de las obras. Los paneles de construcción por edad con Q/W/E/R van como consulta (C-128), sin tocar las teclas.

Referencias del autor (no van al repositorio, se describen): la pantalla de inicio del AoE4 (una ilustración grande, la columna de botones a la izquierda, noticias a la derecha) y una captura del AoE4 en modo de construir: planos dorados y holográficos, la cuadrícula de casillas alrededor del edificio, las obras planeadas como fantasmas, la línea del camino del aldeano y los paneles de construcción agrupados por edad I/II/III/IV con Q/W/E/R.

## Cómo quedó

### El menú

![Menú, 1080p (fondo de los Andes)](capturas/menu-1080.jpg)

- **Fondo pintado en gouache**, uno por pueblo y uno común, hechos con FLUX en local (una tanda, 14 imágenes en 18 min; ComfyUI con `arrancar_aislado.sh` y apagado al terminar, verificado con `pgrep` anclado). Se elige uno al azar al abrir (o `--fondo=clave`, o fijo en `menu_colorido.fondo`); el mismo sigue en las pantallas de adentro. Abajo a la derecha, el pie dice qué es.
- **Velo de algodón** a la izquierda (`menu_colorido.velo`): la tinta del título y los botones chicos se lee sobre cualquier fondo.
- **Cuatro botones grandes** (Jugar, Campañas, Arte de la guerra, Multijugador), de color pleno con el grano del papel de `proceso/68`, título y subtítulo en blanco y la **faja tejida de un pueblo** a la izquierda: *pallay* (Jugar), *tibeb* (Campañas), *witral* (Arte de la guerra), *lai prajam yam* (Multijugador). **Tres chicos** de algodón (Opciones con la sarga guaraní, Créditos con la rafia de Palmares, Salir con el cordón común).
- **Panel destacado** (las noticias del AoE4): la próxima misión de campaña que te toca, con su lámina, la campaña, el número, el lugar y el año, y «Seguir la campaña». Si están todas ganadas, un consejo (`menu_colorido.destacado.consejos`).
- **Jugar** abre la página de la escaramuza de siempre: los mismos desplegables, estandartes (`proceso/74`), lugares y opciones de partida, con Volver, A medida, Escaramuza, Mirar IA contra IA, la semilla, Cargar, Repeticiones y Red. **No se perdió ninguna entrada**: Campañas, Arte de la guerra y Red (Multijugador) pasaron a botones grandes del inicio; Red sigue también en Jugar.
- **Teclado:** el foco arranca en Jugar; flechas arriba y abajo recorren los siete botones, Intro elige y el foco se ve (filo de azafrán más grueso, no solo color). En Jugar, Esc vuelve al inicio. La pantalla de pueblos conserva su teclado.

![Jugar, 1080p](capturas/jugar-1080.jpg)

Otro fondo (mapuches) y 1366×768:

![Menú con el fondo de la pradera y el volcán](capturas/menu-mapuches-1080.jpg)
![Menú a 1366×768](capturas/menu-768.jpg)
![Jugar a 1366×768](capturas/jugar-768.jpg)

Antes (el menú de `proceso/74`, oscuro sobre la partida de fondo): [`../74-seleccion-de-pueblo/capturas/menu.jpg`](../74-seleccion-de-pueblo/capturas/menu.jpg)

![Antes](../74-seleccion-de-pueblo/capturas/menu.jpg)

### Las pantallas de adentro

El mismo tema claro (`Palette.tema("claro")`): papel de algodón con el cuadro del fondo apenas debajo, una tira con los colores de la paleta arriba, tinta oscura y los paneles pintados de `proceso/68` en su versión clara (la faja no cambia).

![Campañas](capturas/campanas-1080.jpg)
![Arte de la guerra](capturas/arte-guerra-1080.jpg)
![Partida a medida](capturas/a-medida-1080.jpg)
![Red](capturas/red-1080.jpg)
![Opciones](capturas/opciones-1080.jpg)
![Créditos](capturas/creditos-1080.jpg)
![Elegí tu pueblo](capturas/pueblos-1080.jpg)
![Campañas a 1366×768](capturas/campanas-768.jpg)
![Pueblos a 1366×768](capturas/pueblos-768.jpg)

Las capturas: `godot --path . -- --menu [--abrir=jugar|campanas|arte_guerra|partida|red|opciones|creditos|pueblos] [--fondo=clave] --shot=x.png --shot-at=4` (y `--ventana=1366x768`).

## La paleta y sus fuentes

Sin fondos cerca del negro: el más oscuro es el algodón `e2d3b6`. La tinta (`2b2233`) es solo para texto. Todo en `data/interfaz.json → temas.claro` (con la fuente de cada color) y la hoja sale de `tools/menu_colorido.py --hoja`.

![Paleta](capturas/paleta.jpg)

| Color | Hex | De dónde viene |
|---|---|---|
| Algodón | `f6eedd` | El blanco cálido de la *shamma* y la *netela* etíopes y del algodón hilado guaraní (*aó poí*): el papel de todo el menú |
| Cochinilla | `b0204e` | Rojos y magentas de la cochinilla del aguayo y la *lliklla* (Cusco, Q'ero) · botón Jugar |
| Turquesa | `0b6f74` | Cuentas y tintes de cobre andinos; aguas del Paraná · botón Campañas |
| Añil | `33429a` | Índigo de Ayutthaya (*pha khram*) y de África occidental y central, llegado a Palmares; azul de los ponchos mapuches · Arte de la guerra |
| Verde selva | `1f6e45` | Selva paranaense y mata atlántica de Palmares · Multijugador |
| Verde andino | `5d8a2e` | Ichu y andenes de maíz; lana teñida con chilca |
| Ocre | `c47a1c` | Tierras de la pintura mural y la cerámica; arcilla roja de Misiones (el destacado va en un ocre tostado, `8f4f0e`, para que el blanco se lea) |
| Azafrán | `e2a41f` | Azafrán y cúrcuma de las telas de Ayutthaya; *qolle* de los tintes andinos · el filo del foco y el plano de construir |
| Oro siamés | `c9a04a` | Laca dorada (*lai rot nam*) y *benjarong*, el mismo de la faja de Ayutthaya |
| Rojo de *tibeb* | `b8322a` | Rayas del *tibeb* y faja mapuche (*trariwe*) |

Colores de estado en el tema claro: bueno `006078` (turquesa profunda; el verde no se separaba del rojo con protanopía), malo `b0241c`, acento `8a4b00`, neutro `2c4f96`.

## Construcción como el AoE4

![Modo de construir, 1080p](capturas/obra-1080.jpg)

- **Plano del edificio** (`src/game/shaders/plano.gdshader`): el modelo del edificio en azafrán translúcido con un **filo de luz en los contornos** (como el holograma dorado del AoE4, pero de pincel), rayas que suben despacio y un rayado diagonal de lápiz. No se puede: bermellón. Lo usan el fantasma y cada tramo del muro que se arrastra (la puerta en el acento).
- **Huella**: casillas en azafrán (libre), turquesa (ladera que rinde) o bermellón (bloquea), y el **contorno como un boceto**: dos trazos corridos y las líneas de construcción que se pasan de las esquinas.
- **Cuadrícula solo al colocar**: la del suelo baja a casi nada (`cuadricula_global_alfa` 0,035) y una fuerte se dibuja alrededor del cursor, siguiendo el relieve y apagándose hacia el borde (radio 7 casillas). Se apaga al salir del modo.
- **Obras planeadas con Mayús**: cada cimiento propio que nadie empezó lleva rayado y contorno de lápiz que late, hasta que lo empiezan. Ya existía la cola en orden (`proceso/30`); ahora se ve.
- **Barra de avance** sobre cada obra propia sin terminar (además de las etapas de `proceso/71`).
- **Línea del aldeano a la obra**: sigue el camino y corre hacia el sitio, en el color del plano; las obras en cola, numeradas y del mismo color (antes salían en el naranja del ataque).
- Todo en `data/interfaz.json → construccion`. Solo imagen: el hash no cambia.

A 1366×768:

![Modo de construir a 1366×768](capturas/obra-768.jpg)

Captura: `-- --civ=guaranies --terreno=llano --seed=7 --colocar=cuartel --planeadas=3 --planear=casa --shot=x.png --shot-at=4` (`--planeadas=N` es nuevo: encola N obras con Mayús alrededor del centro de la pantalla).

### Paneles por edad con Q/W/E/R

El AoE4 agrupa lo que se construye por edad (I, II, III, IV) y elige el grupo con Q/W/E/R. Nuestra grilla (`proceso/52`) agrupa por función: Q economía, W militar y defensa, y dentro cada casilla tiene su tecla fija de la grilla Q W E R / A S D F / Z X C V. No cambié las teclas: va como **C-128**.

## Variante clara del HUD (apagada)

`data/interfaz.json → hud_estilo.tema_hud`: `"oscuro"` (por defecto) o `"claro"`; para probar sin tocar los datos, `--tema_hud=claro`. Usa la misma paleta: papel de algodón, tinta, los botones claros y las fajas de siempre.

![HUD claro (borrador)](capturas/hud-claro-1080.jpg)

Es un borrador para decidir (C-129): se lee la barra de recursos, el reloj, la selección y la grilla, pero faltan cosas si se elige: las letras de las teclas en las casillas quedan claras sobre claro, la ayuda «¿Cómo se usa?» se pierde, el minimapa sigue oscuro y algunos fondos fijos del HUD (pastillas, cola) son oscuros a mano.

## Revisión

**Veterano del AoE4.** «La jerarquía es la del AoE4: lo que más se usa, grande y arriba, el resto chico abajo, y algo para seguir a la derecha. Jugar en dos pasos (inicio → escaramuza) es como el AoE4; con el foco en Jugar e Intro se entra igual de rápido.» Ajuste: el foco arranca en Jugar y en Escaramuza al entrar a la página, para que dos Intro arranquen una partida.

**Analista de esports.** «El plano se tiene que leer en medio de la pelea: el filo de luz y el bermellón de lo que no se puede bastan; la cuadrícula fuerte en todo el mapa ensuciaba.» Ajuste: la cuadrícula del suelo bajó de 0,09 a 0,035 y la fuerte quedó alrededor del cursor. «La línea a la obra en naranja se confundía con el ataque en movimiento.» Ajuste: va en azafrán, como el plano.

**Artista.** «Los botones de color pleno parecían planos.» Ajuste: grano del papel de `proceso/68` encima y luz arriba; la faja pasó de 16 a 22 px para que se vea el dibujo. Un tropiezo: la faja salía **blanca** (la textura se cargaba en cada dibujo y se liberaba antes de pintarse); ahora queda guardada.

**Prompter.** FLUX schnell a 1344×768, una tanda con dos semillas por pueblo: «bright gouache painting, vivid daylight colours, flat opaque paint with visible brush strokes, … no text, no people in foreground» y un paisaje de la vida diaria por pueblo (andenes y llamas; pradera, casas de paja, caballos y volcán; monte, barranca roja y canoas; altiplano con tef, casas redondas y mulas; cerros, palmeras y roza; río, casas sobre pilotes, arrozales y elefantes, «no temples»). Una de Etiopía falló en ComfyUI; sobró la otra semilla. Elegidas: `fuentes/`.

**Historiadores.**
- *América Latina:* «En el de los mapuches los árboles salieron pinos genéricos, no araucarias.» Ajuste: el pie dice «bosque», no «araucarias». «En Palmares las casas salieron de madera con techo a dos aguas; las de los mocambos eran de *pau-a-pique* con techo de palma.» Se eligió la semilla con las casas chicas y lejos, y queda la consulta C-130 para rehacerla. Andes y guaraníes: sin observaciones (andenes, *qollqa*, camino de piedra; canoas monóxilas).
- *África:* «Etiopía: casas redondas, campos de tef y mulas, sin iglesias ni cruces: bien. El monte no es la *amba* de cima plana, pero no dice lo contrario.» Sin ajuste.
- *Asia:* «Ayutthaya sin templos ni estupas, con casas sobre pilotes, botes y elefantes de trabajo: bien.» Se descartó la semilla con más casas grandes de techo naranja (se veían de otro lugar).
- Las fajas y estandartes son los de `proceso/68` y `74`, con sus fuentes; la consulta a comunidades (C-74) vale también para estos fondos.

## Pruebas

Resultados en [`pruebas/`](pruebas/).

| Prueba | Resultado |
|---|---|
| `tests/test_paleta.gd` | OK. **Nuevo:** el tema claro: contraste WCAG de texto, atenuado, acento, bueno, malo y neutro sobre el papel más oscuro (`papel_min`, el peor 4,57:1) y sobre el fondo del tema; bueno contra malo y el neutro en las cuatro visiones (ΔE ≥ 40); el blanco sobre cada botón de color, también con el ratón encima (el peor, Campañas, 4,6:1); y ninguna textura clara más oscura que `papel_min` |
| `tests/test_opciones.gd` | OK |
| `tests/iconos.gd` | OK (816 grillas, 145 íconos) |
| `tests/grilla.gd` | OK |
| `tests/casillas.gd` | FALLO (8), **igual en `main` sin esta etapa** (probado en un worktree limpio): el lof mapuche y el mocambo anuncian «Investigaciones (12)» y muestran 11. No es de la interfaz |
| `tests/seleccion_pueblo.gd` | OK |
| `tests/test_determinism.gd` | OK, hash **3519689149** (igual: solo interfaz) |
| Autotest con ventana, guaraníes en llano | AUTOTEST: OK, a la primera |

A 4K no se pudo sacar captura (el monitor es de 1080). Todo va en unidades de la interfaz (base 1920×1080); los fondos están a 1920 y se estiran cubriendo, las fajas y botones al doble.

## Cómo se hace

- `tools/menu_colorido.py`: papel de algodón (`assets/ui/menu/superficie_clara.webp`, el grano del papel de `proceso/68` llevado al algodón), botones claros en cuatro estados y los fondos desde `fuentes/` (algo más de luz y color, a 1920).
- `src/game/palette.gd`: los colores de la interfaz pasan a variables y `Palette.tema("oscuro"|"claro")` los toma de `temas`; `velo()` y `hover_texto()` reemplazan los blancos fijos de los botones.
- `src/game/ui/marco_hud.gd`: con el tema claro, `hud_estilo.claro` se funde encima (superficie, botones, fondos). `estilo_pintado.gd` reconoce el fondo del tema.
- `src/game/ui/menu_colorido.gd` (nuevo): fondo y velo, papel de las pantallas, fajas, el StyleBox de los botones tejidos y el tema de los controles.
- `src/game/menu.gd`: inicio y página Jugar, panel destacado, teclado. `campaign_ui.gd`, `arte_guerra.gd`, `partida_a_medida.gd`, `net/sala.gd`, `creditos.gd`, `opciones.gd` y `seleccion_pueblo.gd` toman el tema claro.
- `src/game/hud.gd`: la partida vuelve al tema de `tema_hud`.
- Construcción: `src/game/ui/construccion.gd` y `src/game/shaders/plano.gdshader` (nuevos), `controller.gd` (material del plano y `planear_para_captura`), `ui/mundo_capa.gd` (cuadrícula, boceto, planeadas, barra, línea), `ui/mundo_cola.gd` (obra en cola marcada), `world_view.gd` (solo el alfa de la cuadrícula del suelo) y `main.gd` (solo `--planeadas`).

## Tropiezos

- **Faja blanca**: las texturas dibujadas por RID se liberaban antes de pintarse si nadie las retenía. Quedan guardadas en `MenuColorido.tex()`.
- **Las obras planeadas no aparecían en la captura**: `--colocar` corre justo al sacar la foto y los cimientos llegan un tick después. `--planeadas` espera 3 s.
- **Verde contra rojo** con protanopía en el tema claro (ΔE 12): el «bueno» pasó a turquesa profunda.
- **Interruptores apagados invisibles** sobre el algodón (botón blanco sobre papel): un juego por tema.
- `--resolution 1366x768` no achica la ventana maximizada: hay que pasar `--ventana=1366x768`.
- El scratchpad lo compartía con otro agente (pisó un script): los míos van en `ui80/`.
- El menú sigue corriendo la partida de IA contra IA detrás del cuadro (ya no se ve). Pausarla es cambio de `main.gd`, que es de otra etapa: queda anotado.

## Commits

- `Proceso 80: menú colorido (tema claro, fondos en gouache, botones tejidos, destacado) y construcción como el AoE4 (plano, cuadrícula, obras planeadas, avance)`

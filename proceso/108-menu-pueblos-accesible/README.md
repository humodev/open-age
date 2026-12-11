# 108 · La pantalla de pueblos, accesible

2026-12-10. Equipo de interfaz y accesibilidad. Solo interfaz: el hash no cambia (827098674).

## Pedido

> «Miremos el menú que muestra qué hace cada pueblo y busquemos problemas de accesibilidad y de contraste en los ítems con hover.»

La pantalla es **«Elegí tu pueblo»** (`src/game/ui/seleccion_pueblo.gd`, proceso/74): las tarjetas de los seis pueblos y «al azar», la ficha del elegido (motor, bonos, cómo jugarla, unidades, edificios, hitos por edad, pico de la III, sitios) y los botones Volver, Elegir y Jugar. La abren el menú («Ver pueblos», «Ver» del rival), la partida a medida y la sala de red. No hay comparación de pueblos ni enciclopedia aparte, y los rivales solo de la IA (`solo_ia`) no se muestran: la ficha es la única pantalla que explica qué hace cada pueblo.

## Paso a paso

1. **Captura de todos los estados** (`src/game/ui/capturas_pueblos.gd`, nuevo). Mueve el ratón, aprieta, pasa el foco con Tab, con las flechas y con la cruz del mando, deshabilita, espera el tooltip y guarda:
   - una captura: `godot --path . -- --menu --abrir=pueblos --pueblo=etiopia --hover=tarjeta:mapuches --captura=x.png` (también `--apretar=`, `--foco=`, `--apagar=`, `--mando=1`; ITEM es `tarjeta:<clave>`, `boton:volver|elegir|jugar` o `ayuda:<n>`, el n-ésimo con ayuda en la ficha);
   - la serie: `godot --path . -- --menu --ventana=1366x768 --capturas=dir` hace las siete fichas (arriba y abajo), 12 estados en los temas claro y oscuro, con texto normal y grande, y la ficha en los cinco modos de color: 83 capturas por corrida. No lee ni escribe `user://opciones.cfg`.
2. **Auditoría con números y con capturas**: los pares del tema calculados con la fórmula de WCAG 2.2 y la letra sobre el hito pintado medida píxel por píxel en cada cuadro y en las capturas (tabla abajo).
3. **Arreglos en el tema y en los datos**, no uno por uno: `data/interfaz.json → estados_menu` (por tema) dice el color y el grosor del hover, apretado, foco, elegida y deshabilitado de tarjetas, botones de papel, botones de color con faja, ayudas y chips; `MenuColorido.estados()` los lee y `MenuColorido.estados_en_tema()` los pone en el tema de todas las pantallas del menú. La pantalla de pueblos pasó de `Opciones.tema()` (el del HUD) a `MenuColorido.tema()`.
4. **`tests/menu_contraste.gd`**, nuevo: mide cada par (normal, hover, apretado, foco, deshabilitado) en claro y oscuro y en los cinco modos de color, contra los dos extremos del fondo, más la letra sobre el hito de cada pueblo; falla debajo de 4,5:1 (texto), 3:1 (bordes, anillos de foco) y si el hover baja el contraste.

## Hallazgos y arreglos

Medidos con la fórmula de WCAG 2.2 sobre el papel más oscuro del tema (`e2d3b6`) o, en el oscuro, sobre el más claro (`2f2a24`); «captura» es el píxel medido en la imagen.

| Pantalla | Ítem | Estado | Antes | Problema | Arreglo | Después |
|---|---|---|---|---|---|---|
| Pueblos | Tarjeta | hover | filete 2,51:1 (captura 2,71), relleno 1,18:1 | solo cambia el tono, el filete no llega a 3:1 | filete de tinta de 2 px + subrayado bajo el nombre | 7,66:1 (captura) / 8,84:1 oscuro |
| Pueblos | Tarjeta | foco (teclado y mando) | sin anillo propio: igual que «elegida» | no se sabe dónde está el foco | anillo de 3 px afuera, separado 2 px del marco | 12,76:1 / 14,21:1 |
| Pueblos | Tarjeta | ayuda | tooltip gris de Godot, en un renglón, cruza la pantalla y tapa la ficha y las tarjetas | tapa lo que describe; sin tema | ayuda del tema (papel pleno, filete del acento) en renglones de 56 letras | texto 14,63:1, borde 4,61:1 |
| Pueblos | Elegir/Volver/Jugar | foco | **el texto desaparece** (color de foco por defecto de Godot, claro sobre papel) | texto invisible | `font_focus_color` de tinta + anillo de 3 px afuera | 12,76:1 |
| Pueblos | Elegir/Volver/Jugar | deshabilitado | 1,06:1 (gris por defecto de Godot) | no se lee | `apagado_texto` + filete fino | 4,03:1 / 4,77:1 |
| Pueblos | Elegir/Volver/Jugar | hover | filete 2,51 → 2,06:1 | el hover **baja** el contraste y solo cambia el color | filete de tinta de 2 px | 10,31:1 |
| Menú | Botón de color (Jugar, Campañas…) | hover | blanco 5,70 → 4,64:1 (Campañas) | el hover aclaraba el color: bajaba el contraste | el hover oscurece (los de papel aclaran): siempre sube | Campañas 5,70 → 6,65:1 |
| Menú | Botón de color | hover/foco | anillo azafrán 1,14–1,53:1 sobre el algodón | no se ve sobre el papel | hover: filete azafrán sobre los oscuros (≥4,13:1), acento sobre los de papel (4,96:1); foco: anillo de tinta afuera | 12,76:1 |
| Menú | Botón de color | deshabilitado | blanco 2,93:1 | no se lee | gris más oscuro (`apagado_gris`) | ≥5,33:1 |
| Ficha | Letra sobre el hito pintado | normal | acento 2,90:1, atenuado 3,1:1 (oscuro); captura 3,58:1 | texto sobre la pintura sin respaldo | velo del papel encima del hito (`ficha_velo_alfa`) | 4,59:1 peor caso; captura 4,92:1 |
| Ficha | Unidades, edificios, hitos, edad, dificultad | teclado y mando | solo con el ratón (tooltip) | la información no llega sin ratón | se enfocan con Tab, con anillo; la **pista** de abajo (o de arriba, si taparía) muestra la ayuda | anillo 12,76:1 |
| Ficha | Los mismos | hover | sin señal | no se sabe qué tiene ayuda | filete de tinta de 2 px | 10,31:1 |
| Pueblos | Mando | B | no hacía nada | no se podía volver con el mando | B (`ui_cancel`) vuelve | — |

Sin problema: la dificultad ya se dice con puntos **y** con palabra («●●○ Media»); la elegida tiene marco grueso y muesca (no solo color). La pantalla no usa colores de equipo ni de edad: los cinco modos de color dan la misma imagen (`*_paleta_*`). Con texto grande nada se corta a 768p (la ficha pasa a una columna). Los blancos de toque miden 44 px o más (WCAG 2.5.8 pide 24).

Quedan como límite de Godot: los tooltips no se pueden «recorrer» con el ratón (se van al salir del control) y Esc cierra la pantalla, no el tooltip; por eso la pista del teclado repite la ayuda sin depender del ratón.

### Antes y después

Hover y ayuda de la tarjeta (Mapuches):

![](capturas/tarjeta_hover_y_ayuda.jpg)

Foco del teclado en «Elegir» (antes, el texto desaparecía) y «Elegir» deshabilitado:

![](capturas/boton_foco.jpg)

![](capturas/boton_apagado.jpg)

Ayuda de una unidad con el ratón:

![](capturas/ayuda_unidad.jpg)

Letra sobre el hito pintado, claro (Mapuches) y oscuro (Etiopía):

![](capturas/letra_sobre_hito.jpg)

![](capturas/letra_sobre_hito_oscuro.jpg)

Tema oscuro, hover en «Volver»:

![](capturas/oscuro_boton_hover.jpg)

Foco con la cruz del mando (Palmares):

![](capturas/tarjeta_foco_mando.jpg)

Texto grande, ayuda de un edificio:

![](capturas/texto_grande_ayuda_hito.jpg)

Nuevo: la pista del teclado (Tab hasta «Guerrero de gaša»):

![](capturas/pista_teclado.jpg)

Ventana grande y un modo de color (deuteranopía):

![](capturas/pantalla_grande.jpg)

![](capturas/paleta_deuteranopia.jpg)

## Tropiezos

- **1440p**: el compositor (Wayland) achica la ventana de 2560×1440 al escritorio (1920×1052). La interfaz se arma en 1920×1080 y se estira (`Opciones.factor`): a 1440p es la misma de 1080p por 4/3, así que las capturas `1052p_*` la representan.
- Las ayudas de Godot no cortan renglones solas: `MenuColorido.envolver()` los corta con `ayuda.columnas`.
- La pista, con `autowrap`, se armaba con ancho cero y quedaba como un cuadro vacío enorme; ahora usa el texto ya cortado.
- Las ayudas de la ficha que estaban debajo del borde no salían en la serie: la captura las trae a la vista antes de pasarles el ratón.
- Los recursos: la PC estuvo con 3–5 instancias de Godot de otros agentes todo el tiempo; las corridas esperaron lugar con un lanzador privado (`systemd-run`, 4 GB de tope), una por vez.

## Pruebas

En `pruebas/`:

- `menu_contraste.txt`: **OK** (toda la tabla de pares, claro y oscuro, cinco modos de color).
- `test_opciones.txt`: OK. `test_paleta.txt`: OK. `iconos.txt`: OK (969 grillas).
- `test_determinism.txt`: OK, **hash 827098674** (igual).
- Una corrida con ventana del menú por la pantalla de pueblos (la serie de capturas, a 1366×768 y a la ventana grande): 83 + 83 capturas, sin errores.

## Archivos

- `data/interfaz.json → estados_menu` (nuevo): colores y grosores por tema y estado.
- `src/game/ui/menu_colorido.gd`: `estados()`, `est()`, `anillo()`, `envolver()`, `fill_hover()`, `borde_tejido()`, `EstiloEstado` y `estados_en_tema()`; los botones de color oscurecen en el hover y tienen anillo de foco.
- `src/game/ui/seleccion_pueblo.gd`: tema del menú, tarjetas con hover, foco y elegida distintos, chips enfocables con pista, velo sobre el hito, B del mando.
- `src/game/ui/capturas_pueblos.gd` (nuevo) y `src/game/main.gd` (`--capturas`, `--hover=`…).
- `tests/menu_contraste.gd` (nuevo).

## Commits

- `441f8219` Capturas de la pantalla de pueblos con hover, apretado, foco, mando y tooltips.
- El de los arreglos, la prueba y este registro (ver `git log`).

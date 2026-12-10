# 106 · HUD compacto, como el AoE4

> **Pedido del autor (2026-12-10):** «The UI now is too much. If you take a look at AoE4, they combined the resources menu with the menu on the bottom, and every button is smaller, which is good, and the map on the right, without a rectangle of colour surrounding the minimap. A lot cleaner, clearing the view for the actual game, and taking advantage of space to show key information.»
>
> **Dos pedidos más en el camino:** (1) los botones de la grilla **coloreados por categoría**, como el AoE4 (el mismo glifo dorado, el fondo dice qué clase de orden es), con la edad legible de otra manera y una opción «Colores por edad (clásico)»; (2) los avisos y los sucesos **a la derecha, encima del minimapa**, apilados hacia arriba, y la grilla **hacia el centro**, al lado de la selección y lejos del minimapa.

Lo hizo el equipo de interfaz, con los expertos en AoE y el equipo de arte revisando. Solo interfaz: la simulación no se tocó (hash **827098674**, igual).

## Qué cambió, en una línea

Una sola banda abajo: **recursos a la izquierda** (cantidad, aldeanos por recurso, población y ociosos), **la selección pegada a ellos**, la **grilla chica al lado** (casillas de 48 en vez de 62, solo glifo dorado y tecla, fondo por categoría) y el **minimapa sin marco abajo a la derecha**, su rombo directo sobre la escena. Arriba queda **una tira fina** (edad, reloj, sitios, botonera F5–F9 y la cola global) y el puntaje chico a la derecha. Los avisos son tostadas angostas encima del minimapa. **El HUD tapa 17,0 % → 10,1 % de la pantalla a 1080p** con aldeanos elegidos, y **8,3 % → 4,4 %** sin nada elegido. El de antes queda en **Opciones → Interfaz → «Disposición del HUD» → HUD clásico**.

![Antes y después, guaraníes a 1080p](capturas/par-guaranies.jpg)

## La referencia: AoE4

La captura del autor (`aoe screens/construccion_y_hud.jpg`, no se sube) muestra un HUD de **una banda fina abajo**: a la izquierda, en la misma banda, los recursos en columna con el número de aldeanos en cada uno y los ociosos arriba; al medio, el retrato y lo elegido; después una grilla de **botones cuadrados chicos** (íconos dorados sobre fondos de color por clase: verde las mejoras, azul verdoso lo que se construye, otro tono lo que se entrena, violeta las habilidades); el **minimapa abajo a la derecha, pegado a la esquina, sin marco ni fondo de color**: el rombo del mapa sobre la escena. Arriba casi nada: la edad y el reloj al centro; el puntaje en letra chica a la derecha; los avisos son tiras angostas que aparecen y se van.

## Medida: cuánto tapa el HUD

`Hud.cobertura()` (nuevo) muestrea la pantalla cada 4 px y cuenta lo que cae dentro de algo visible del HUD fijo (sin avisos ni ayudas, que van y vienen), con su forma: el minimapa sin marco cuenta su rombo, la cola global y los grupos sus íconos. Cada captura con `--shot` lo imprime (`HUD_COBERTURA:`). Datos crudos en [`pruebas/cobertura-antes.txt`](pruebas/cobertura-antes.txt) y [`pruebas/cobertura-despues.txt`](pruebas/cobertura-despues.txt).

| Caso | Antes | Después |
|---|---|---|
| 1080p, seis aldeanos elegidos (los seis pueblos) | 17,0–17,3 % | **10,1 %** |
| 1080p, nada elegido | 8,3 % | **4,4 %** |
| 1080p, texto grande, centro con cola | 17,3 % | **10,2 %** |
| 768p (1606×903 lógicos), aldeanos | 25,4 % | **14,8 %** |
| 768p con texto grande | 25,4 % | **14,9 %** |
| Observador (solo el minimapa) | 2,9 % | **1,1 %** |

Por pieza a 1080p con aldeanos (antes → después): selección 6,0 → 4,1; minimapa 2,9 → 1,1; grilla 2,7 → 1,6; recursos 2,3 → 1,5; reloj 1,2 → 0,4; botonera 0,5 → 0,3; puntaje y sucesos igual (0,7 y 0,5). La meta era la del AoE4, 15–18 % o menos: queda en 10 %.

## Paso a paso

### 1 · Una sola banda abajo

- **Recursos** (`Hud.TopBar._draw_compacto`): el bloque de 200 × 160 abajo a la izquierda, pegado al borde. Arriba, la población (ámbar antes de llenarse, roja llena) y los **dos botones de ociosos** (aldeanos, con el borde que late, y militares); debajo, un renglón por recurso con la cantidad y la pastilla de aldeanos (clic: los elige). El recurso propio (mit'a, fama…) va en un quinto renglón y los renglones se achican para que entre. Los mismos botones y ayudas que la barra clásica (el autotest los busca por nombre, no por lugar).
- **Selección** (`SelectionPanel`): pegada a los recursos, 540 × 160 (antes 600 × 210). Todas sus medidas salen ahora de `hud_estilo.seleccion` (retrato, renglones, cola, retratos de varias); la compacta trae las suyas y la clásica sigue con las de antes por defecto. Retrato de 80, cola de casillas de 46, dos filas de retratos de 40 para varias (hasta 20 uno por uno; más, uno por tipo). Los renglones de ayuda y la vida se achican si no entran (nunca por debajo de 11 px).
- **Grilla** (`CommandCard`): casillas de 48 con hueco de 4 (`grilla_hud`), **solo el glifo y la letra de la tecla**; el nombre está en la ayuda. Va **al lado de la selección, hacia el centro, con un hueco de 12** y por lo menos 24 hasta el minimapa; en pantallas angostas se achica la selección.
- Las tres piezas llevan la **faja fina** del pueblo (no la ancha) y sin rombos: más livianas.

### 2 · El minimapa sin marco

- **Abajo a la derecha, pegado a la esquina** (`Minimap.aplicar_tamano`), tamaños 180 / 220 / 280 con el botón ±.
- **Sin panel ni fondo de color**: el rombo del mapa directo sobre la escena, con un **halo oscuro muy suave** (tres capas al 16, 8 y 5 %) y un **filete de tinta fino** en el borde.
- **Fuera del rombo se ve y se toca el mundo**: `Minimap.tapa()` (y su `_has_point`) solo toma el rombo y los botones; `Hud.blocks` lo usa.
- Los botones R M E $ y ± son **chicos (16 px) y discretos**, en las esquinas vacías del cuadro.
- En el **observador** el minimapa vuelve abajo a la izquierda: a la derecha están sus páginas.

### 3 · Arriba, una tira fina

- `ClockBar` compacta: un renglón de 30 px pegado arriba a la izquierda: **Edad I · nombre · reloj (×velocidad) · Sitios 0/3 · maravilla**; el ancho sigue al texto.
- Al lado, la **botonera F5 · F6 · F9** chica (24 px) y la **cola global** con íconos de 30 (antes 38): **la producción en curso y las mejoras pendientes** quedan siempre a la vista.
- El **puntaje** chico arriba a la derecha (300 de ancho).
- Los **sucesos (F7)** y los **avisos del momento** van **abajo a la derecha, encima del minimapa**: los sucesos pegados arriba del minimapa y crecen hacia arriba al abrirse; los avisos encima, **apilados hacia arriba** (el más nuevo, el más cerca del minimapa) y más angostos (440 en vez de 560). El botón «Llenar granjas» pasa a la izquierda del minimapa.

![Arriba: la tira; abajo: la banda, la grilla al centro y los avisos encima del minimapa](capturas/despues-tawantinsuyu.jpg)

### 4 · La grilla por categoría (segundo pedido)

El fondo de cada casilla dice **qué clase de orden es**, como el AoE4, con el **mismo glifo dorado** en todas:

| Categoría | Qué | Fondo | Luminancia |
|---|---|---|---|
| investigar | investigaciones, mejoras, herrería, escuela | verde `#1b7717` | 0,14 |
| construir | edificios y los paneles por edad Q W E R | verde azulado oscuro `#10343e` | 0,03 |
| entrenar | unidades | rojizo oscuro `#5c2412` | 0,04 |
| habilidad | campana, kawiñ, cumbi, regimiento, desarmar/armar la corte, desalojar | violeta `#702694` | 0,07 |
| neutro | detener, reparar, refugio, formaciones, patrulla, comercio, volver | gris tierra `#5e574d` | 0,10 |

- Los mismos fondos en el tema claro y el oscuro (son oscuros: el glifo dorado y el texto claro leen igual sobre el papel y sobre la tierra).
- **La edad** ya no es la franja entera: queda en **una marca corta abajo a la izquierda** del color de la edad (con borde oscuro), además de la pastilla «II» de lo que pide una edad y la ayuda.
- **Los estados siguen legibles encima**: falta recurso (borde ámbar y la franja con lo que falta), bloqueado (fondo oscurecido al 50 %, rayado claro, glifo dorado apagado y candado), en curso (borde y tilde), tope y población llena (su pastilla). Sobre los fondos oscuros los bordes usan los colores de los estados del HUD oscuro también con el tema claro.
- Con la categoría, el **arte pintado** de los edificios deja lugar al glifo dorado; con la opción clásica vuelve.
- **Opciones → Interfaz → «Colores por edad (clásico)»**: la casilla de papel con la franja de la edad, como antes. `--colores_grilla=edad` para capturas.
- Todo en `data/iconos.json → categorias` (fondos, glifo, texto, qué clase de orden va en cada categoría). `tests/test_paleta.gd` suma `_medir_categorias`: los cinco fondos a **ΔE ≥ 20 en las cuatro visiones** (peor caso 21,5: investigar/entrenar en deuteranopía) y separados por luminosidad; el glifo a 3:1 o más (peor 3,4:1 sobre el verde) y el texto a 4,5:1 (peor 5,1:1); lo bloqueado igual; los bordes de los estados a ΔE ≥ 25 del fondo.

| Pueblo | Colores por edad (antes) | Por categoría (después) |
|---|---|---|
| Etiopía | ![](capturas/grilla-edad-etiopia.jpg) | ![](capturas/grilla-categoria-etiopia.jpg) |
| Mapuches | ![](capturas/grilla-edad-mapuches.jpg) | ![](capturas/grilla-categoria-mapuches.jpg) |
| Palmares | ![](capturas/grilla-edad-palmares.jpg) | ![](capturas/grilla-categoria-palmares.jpg) |

![El centro de Etiopía con la cola, tema oscuro](capturas/grilla-centro-oscuro.jpg)

### 5 · El HUD clásico queda como opción

- **Opciones → Interfaz → «Disposición del HUD»**: «Compacta (una banda abajo)» (de fábrica) o «HUD clásico» (`user://opciones.cfg → interfaz.disposicion_hud`; se aplica en la próxima partida). `--hud=clasico` para capturas y pruebas.
- `Hud.compacto` lo fija `Hud.setup`; `marco_hud.gd` pone `hud_estilo.compacta` encima de `hud_estilo` (como ya hacía con `claro`), así que **todos los números** de la compacta están en `data/interfaz.json → hud_estilo.compacta` y el clásico sigue con los suyos sin tocar.

![HUD clásico, elegido en Opciones](capturas/despues-clasico.jpg)

## Antes y después, los seis pueblos

Semilla 7, llano, seis aldeanos elegidos y tres avisos de muestra (`--avisos`), 1080p.

| Pueblo | Antes | Después |
|---|---|---|
| Guaraníes | ![](capturas/antes-guaranies.jpg) | ![](capturas/despues-guaranies.jpg) |
| Tawantinsuyu | ![](capturas/antes-tawantinsuyu.jpg) | ![](capturas/despues-tawantinsuyu.jpg) |
| Mapuches | ![](capturas/antes-mapuches.jpg) | ![](capturas/despues-mapuches.jpg) |
| Etiopía | ![](capturas/antes-etiopia.jpg) | ![](capturas/despues-etiopia.jpg) |
| Palmares | ![](capturas/antes-palmares.jpg) | ![](capturas/despues-palmares.jpg) |
| Ayutthaya | ![](capturas/antes-ayutthaya.jpg) | ![](capturas/despues-ayutthaya.jpg) |

## Legibilidad

| Caso | Antes | Después |
|---|---|---|
| 768p (1366×768) | ![](capturas/antes-guaranies-768.jpg) | ![](capturas/despues-guaranies-768.jpg) |
| 768p con texto grande | ![](capturas/antes-texto-grande-768.jpg) | ![](capturas/despues-texto-grande-768.jpg) |
| Texto grande, centro con cola (Palmares) | ![](capturas/antes-texto-grande.jpg) | ![](capturas/despues-texto-grande.jpg) |
| Deuteranopía | ![](capturas/antes-deuteranopia.jpg) | ![](capturas/despues-deuteranopia.jpg) |
| Tema oscuro (antes, sin nada elegido) | ![](capturas/antes-oscuro.jpg) | ![](capturas/despues-oscuro.jpg) |
| Nada elegido | ![](capturas/antes-vacio.jpg) | ![](capturas/despues-vacio.jpg) |
| Observador | ![](capturas/antes-observador.jpg) | ![](capturas/despues-observador.jpg) |

- **1440p:** la interfaz se dibuja en 1920×1080 lógicos y se estira (`Opciones.aplicar_escala`), así que a 1440p es la misma disposición a escala 1,33. Esta pantalla es de 1080p: la ventana de 2560×1440 la recorta el sistema a 1970×1080 lógicos (la captura `despues-guaranies-1440` sale igual a la de 1080p). La escala de la interfaz (Opciones) sigue funcionando: a 150 % la banda mide 1140 px lógicos de 1280 y la selección se achica sola si no entra.
- **768p**: entra todo sin pisarse; la selección se achica para dejar el hueco con el minimapa.
- **Texto grande**: los renglones largos de la selección (la acogida de Palmares, «2800 / 2800») se achican hasta 11 px en vez de cortarse.
- **Daltonismo**: los recursos y las pastillas no cambian; la grilla por categoría pasa `test_paleta` en las cuatro visiones.
- **Tema oscuro**: la banda, la tira y el minimapa (filete negro en vez de tinta) funcionan igual.

## Tropiezos

- **El autotest con ventana falló en masa la primera vez** (34 controles: F5, F6, teclas, la grilla que «dibuja —»). Era el entorno (la ventana no dibujaba mientras corrían otras pruebas): reimportado y repetido, quedaron dos fallas reales: la prueba pasaba el mouse por coordenadas fijas de la barra de arriba (`Vector2(60 + i × 115, 30)`) para ver la ayuda de los recursos. Ahora usa dónde quedó dibujado cada recurso (`TopBar._celdas`, también en `autotest_produccion.gd`), sirve para las dos disposiciones.
- **Las pestañas de la edad** («EDAD I · Esc vuelve · I Q · II W…») sobresalían hacia la izquierda cuando la grilla estaba pegada al minimapa y tapaban «¿Cómo se usa?». Con la grilla al lado de la selección vuelven a salir hacia la derecha, como en la clásica.
- **Los estados del tema claro son tinta oscura**: sobre los fondos oscuros de las categorías un borde ámbar oscuro no se veía. Sobre la categoría se usan los colores de los estados del HUD oscuro (`EstadoCasilla.estado_sobre`).
- **Los colores de las categorías** salieron de una búsqueda: cinco familias de tono (verde, verde azulado, rojizo, violeta, gris) y la luminosidad libre, con el glifo a 3:1 y la letra a 4,5:1; la mejor da ΔE ≥ 21,5 en las cuatro visiones.

## Pruebas

Todas en [`pruebas/`](pruebas/), corridas de a una con memoria acotada (`systemd-run … MemoryMax=4G`).

| Prueba | Resultado |
|---|---|
| `test_opciones` | OK |
| `test_paleta` (con las categorías nuevas) | OK |
| `iconos` | OK (969 grillas) |
| `grilla` | OK |
| `casillas` | OK (700 grillas) |
| `control_cruza -- --civ=guaranies --terreno=llano --nofog --mute` | OK, 0 distintos |
| `tutorial_letra --modo=letra` | OK, victoria 09:49 |
| `tutorial_letra --modo=indefenso` | OK, derrota con motivo |
| `test_determinism` | OK, hash **827098674** (igual) |
| autotest con ventana, Ayutthaya | **OK** (268 controles; la primera corrida falló en masa por el entorno, ver Tropiezos) |
| autotest con ventana, Palmares | **OK** (262 controles) |

## Commits

- «Proceso 106: HUD compacto como el AoE4 (una banda abajo, minimapa sin marco, grilla por categoría); HUD clásico y colores por edad como opción» (este commit, en la rama del agente).

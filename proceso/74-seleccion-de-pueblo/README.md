# 74 · Selección de pueblo

> **Pedido (2026-12-02):** una buena pantalla de elección de civilización, como la del AoE4: un estandarte o emblema por pueblo (no una bandera política moderna ni nada sagrado), la descripción del pueblo y viñetas de cómo funciona (bonos, unidades propias, edificios propios, hitos por edad con sus opciones, el motor económico, el pico de la III, la unidad religiosa de los sitios), con un «cómo jugarla» corto. Todo desde los datos; los textos a mano, en los datos de cada pueblo. Integrada en la escaramuza (tu pueblo y el rival), la partida a medida y la sala de red, con teclado y ratón, en el estilo pintado de `proceso/68`, de 1366×768 a 4K, con texto grande y sin depender del color.

## Cómo quedó

![Guaraníes, 1080p](capturas/guaranies-1080.jpg)

A la izquierda, los siete estandartes (seis pueblos y «al azar»), con el nombre y la dificultad en puntos **y** en palabra (●○○ Fácil, ●●○ Media, ●●● Difícil). El elegido lleva marco dorado grueso y una muesca arriba: se distingue sin el color. Abajo, **Volver**, **Elegir** y, cuando se elige tu pueblo para una escaramuza, **Jugar**.

A la derecha, la ficha, sobre el papel pintado con **la faja tejida de ese pueblo** (`proceso/68`) y, de fondo, **su hito pintado** en gouache (`proceso/48` y `49`), oscurecido para que el texto se lea:

- cabecera: estandarte, nombre, nombre original y en castellano, época y región, dificultad (la ayuda dice por qué) y los **retratos del aldeano y la aldeana**;
- la descripción (2 o 3 oraciones);
- **Su motor** (la riqueza propia: `riqueza_nombre` y `riqueza_desc`), **Bonos clave** (2 a 4), **Cómo jugarla** (apertura, medio juego, final) y **Flojo en** (`debilidad`);
- **Unidades propias** y **Edificios propios** con su ícono pintado y la edad (la ayuda dice qué hacen), **Hitos: uno de dos por edad** (II, III y IV con las dos opciones), **Su pico de la III** (`proceso/69`, C-116) y **Toma los sitios sagrados** (la unidad religiosa, C-119 y C-124).

Con poco ancho la ficha pasa a una columna y se desplaza con la rueda; las tarjetas se achican para que las siete entren sin barra.

### Los seis pueblos (1080p)

Ventana de 1920×1052 (el monitor no da 1080 justos, como en `proceso/68`). A 4K no se pudo sacar captura: todo va en unidades de la interfaz (base 1920×1080) y los estandartes están al doble, así que a 4K quedan 1:1.

![Tawantinsuyu](capturas/tawantinsuyu-1080.jpg)
![Mapuches](capturas/mapuches-1080.jpg)
![Etiopía](capturas/etiopia-1080.jpg)
![Palmares](capturas/palmares-1080.jpg)
![Ayutthaya](capturas/ayutthaya-1080.jpg)

### 1366×768 y texto grande

![Palmares a 1366×768](capturas/palmares-768.jpg)
![Etiopía con texto grande](capturas/etiopia-grande.jpg)

### Dónde se abre

![Menú con los estandartes junto a los desplegables](capturas/menu.jpg)
![Partida a medida: un estandarte por jugador](capturas/partida-a-medida.jpg)

- **Menú, escaramuza:** junto a «Tu pueblo» («Ver pueblos») y «Rival» («Ver») hay un botón con el estandarte del pueblo elegido. El de tu pueblo trae **Jugar** (elige y arranca la escaramuza); el del rival, **Elegir**. En las partidas de equipos, cada IA de la columna de lugares tiene el suyo.
- **Partida a medida:** un botón por jugador, al lado de su pueblo.
- **Sala de red:** al lado del pueblo de cada jugador (solo abre el propio: el del otro está deshabilitado).
- Los **desplegables quedan** como reserva y como estaban: el botón solo selecciona en el desplegable y emite su señal, así todo lo que ya escuchaba sigue igual. El ícono del botón sigue al desplegable también cuando lo cambia la red.
- Capturas: `godot --path . -- --menu --abrir=pueblos --pueblo=etiopia --shot=x.png --shot-at=4`.

**Teclado:** flechas (izquierda y derecha de a uno, arriba y abajo de a fila), Intro confirma (Jugar o Elegir), Esc vuelve, Tab recorre las tarjetas y los botones. **Ratón:** clic elige, doble clic confirma, la rueda desplaza la ficha.

## Los estandartes

![Los siete estandartes](capturas/estandartes.jpg)

`tools/emblemas.py` arma cada uno con Pillow, **sin FLUX**: todo sale de lo que ya estaba. Un estandarte que cuelga de una vara, con la tela del color del pueblo y el grano del papel pintado (`assets/ui/hud/superficie.webp`), la **faja tejida del pueblo** (`assets/ui/hud/<pueblo>/faja.png`, `proceso/68`) en los bordes y, al centro, una **carga a dos tonos sacada del arte en gouache del juego**: la silueta del dibujo, su luz en tres valores y un filete de tinta, como una pieza heráldica. Tres formas de tela (recta con flecos, en punta, en cola). Al doble (300×400), en `assets/ui/emblemas/`. Los datos de cada uno están en `data/civs/<pueblo>.json → seleccion.emblema` (motivo, arte, campo, carga, forma, fuente y por qué).

| Pueblo | Carga | Fuente | Por qué se puede usar |
|---|---|---|---|
| Tawantinsuyu | Llama | La llama de las caravanas y los rebaños del ayllu y del Estado, el animal de carga del Qhapaq Ñan (Murra, 1975). Arte: la llama del juego | Animal de uso diario, no una huaca ni una figura de culto. **Sin** chakana, Inti, tocapu ni **wiphala** (símbolo posterior). Campo rojo de cochinilla, como el *pallay* |
| Mapuches | Jinete (*kawellu*) | El caballo, tomado y criado desde fines del siglo XVI: la caballería de la frontera (Boccara, *Los vencedores*, 2007; la evidencia de la mejora *Kawellu*). Arte: el kona montado | Secular y documentado. **Sin** kultrun, rewe, machi ni la **wenufoye** (bandera de 1992, política y moderna). Negro y blanco del *witral* |
| Guaraníes | Remos de canoa (*ygá*) | Cartas anuas; Furlong, *Misiones y sus pueblos de guaraníes* (1962); la flota de Mbororé (1641). Arte: la mejora *Ygá (canoas)* | Herramienta diaria del pueblo de río. **Sin** karai, mbaraka, opy ni la cruz de las misiones. Campo de fibra natural, como la sarga |
| Etiopía | Mula de las caravanas de *amole* (barras de sal) | Pankhurst, *An Introduction to the Economic History of Ethiopia* (1961); Álvares (1540): la sal como moneda, en caravanas. Es su riqueza en el juego. Arte: la mejora *Caravanas de amole* | Secular: el comercio que sostenía la corte. **Sin** cruces, **León de Judá** (emblema real y religioso) ni la **tricolor** (bandera moderna). Algodón blanco, como la *netela* del *tibeb* |
| Palmares | Palmera (*pindoba*) | Las palmeras nativas que dieron el nombre: Blaer (1645); *Relação das guerras feitas aos Palmares* (1678); Carneiro (1947). **Dibujada en código** (no hay arte de una palmera sola) | El nombre del lugar, de uso diario (fibra, techo, fruto). **Nada religioso** (calundu, nganga) ni el cosmograma kongo. Óxido y rafia, como la faja |
| Ayutthaya | Elefante de guerra (*chang suek*) | La Loubère (1691); Baker y Pasuk, *A History of Ayutthaya* (2017). Arte: el chang suek | Militar y secular. **No** es el elefante blanco (*chang phueak*, real y sagrado) **ni la bandera de 1855–1916** (elefante blanco sobre rojo): elefante en oro sobre laca negra, como el *lai prajam yam*. Sin Buda ni templos |
| Al azar | «?» sobre una franja con los seis campos | — | Faja común (cordón), campo de tierra |

Las reglas de los historiadores (`proceso/25`, `proceso/58`): nada sagrado como adorno, nada de banderas nacionales o políticas modernas, nada que estereotipe. Para mapuches y Palmares, pueblos vivos, la consulta a comunidades (C-74) también vale para estos estandartes.

## Contenido: qué sale de los datos y qué está escrito a mano

`src/game/ui/ficha_pueblo.gd` (`FichaPueblo.de(data, clave)`) arma todo desde la tabla fusionada del pueblo (`SimData`, ya sin «[verificar]»):

- **De los datos, sin texto a mano:** nombre, región y época, motor (`riqueza_nombre`, `riqueza_desc`), unidades propias (`unidades_nuevas`, con su edad y élite), edificios propios (`edificios_nuevos` que no son hitos ni maravilla), los hitos de cada edad (`hitos`, con el nombre de la edad), la unidad de los sitios (`unidades.guia`), la debilidad, los retratos y los íconos (`data/arte_pueblos.json`; sin arte, el ícono o el glifo de la grilla).
- **A mano, en `data/civs/<pueblo>.json → seleccion`:** nombre original y en castellano, descripción, dificultad y su motivo, bonos clave, cómo jugarla, el pico de la III (la clave de la mejora o la unidad), el hito de fondo y el estandarte. Los números de los bonos **no están escritos**: van como `{modulos.caminos.velocidad_pct}` o `{edificios.corral.ganado.cria_ms|/1000}` y se llenan con los datos, así un cambio de balance cambia el texto solo.
- La forma de la pantalla (tamaños, el ancho de la columna de las tarjetas, el alfa del fondo, la regla de la dificultad y el estandarte de «al azar») está en `data/interfaz.json → seleccion_pueblo`.

Cada afirmación se revisó contra los datos. Dos contradicciones encontradas y corregidas en el texto (los números de los datos mandan):

- Tawantinsuyu, `riqueza_desc`: decía 24 de riqueza por minuto por taller; el taller da **22** (`taller_tejido.conversion`).
- Palmares, `riqueza_desc`: decía 15 por minuto por puesto; son **20** (`modulos.oficios.por_min` y la descripción del mocambo).
- La `descripcion` de Palmares dice «mocambos ocultos», pero ningún dato oculta al mocambo (solo el fojo tiene `oculto`): la pantalla no lo dice.

### Dificultad

Escrita a mano y revisada con la cuenta de mecánicas propias (módulos + edificios propios que no son hitos + unidades propias no élite; desde 6, media; desde 10, difícil). `tests/seleccion_pueblo.gd` imprime las dos:

| Pueblo | Cuenta | Dificultad | Por qué |
|---|---|---|---|
| Guaraníes | 3 | Fácil | Economía cercana a la común; lo propio se aprende jugando |
| Etiopía | 7 | Media | Rinde sin aldeanos, pero hay que decidir cuándo y adónde mudar la corte |
| Mapuches | 9 | Media | Ganado que crece solo y lof repartidos; pide malones y relevos |
| Ayutthaya | 9 | Media | Elefantes caros, arrozales junto al agua y barrios que se alquilan |
| Tawantinsuyu | 11 | Difícil | Recurso con tope, caminos que trazar y un taller que convierte |
| Palmares | 11 | Difícil | La gente no se entrena: llega por la fama; siete reglas propias |

La cuenta y la escrita coinciden en los seis; queda para que el autor la mire jugando (C-125).

## Archivos

- `src/game/ui/seleccion_pueblo.gd` (nuevo): la pantalla (`SeleccionPueblo.abrir`) y el botón con el estandarte para cualquier desplegable (`SeleccionPueblo.boton_para`).
- `src/game/ui/ficha_pueblo.gd` (nuevo): la ficha desde los datos y el relleno de los `{datos}`.
- `src/game/menu.gd`, `src/game/ui/partida_a_medida.gd`, `src/net/sala.gd`: el botón junto a los desplegables; `menu.open_pueblos()`.
- `src/game/main.gd`: `--abrir=pueblos` y `--pueblo=`; el autotest prueba la pantalla (`_autotest_pueblos`).
- `data/civs/*.json → seleccion`, `data/interfaz.json → seleccion_pueblo`.
- `tools/emblemas.py` (nuevo) y `assets/ui/emblemas/*.png` (siete, unos 110 KB cada uno).
- `tests/seleccion_pueblo.gd` (nuevo).

## Pruebas

Resultados en [`pruebas/`](pruebas/).

| Prueba | Resultado |
|---|---|
| `tests/seleccion_pueblo.gd` (nueva) | OK: en los seis, todos los `{datos}` se llenan, nombre original y en castellano, 2 o 3 oraciones, 2 a 4 bonos, 3 pasos, unidades, hitos de a dos, pico de la III que es de la III, unidad de los sitios, estandarte, hito de fondo y retratos. Sin ícono pintado: solo el barrio chino de Ayutthaya (va su glifo) |
| `tests/test_opciones.gd` | OK |
| `tests/iconos.gd` | OK (816 grillas, 145 íconos) |
| `tests/grilla.gd` | **FALLO, de antes**: en los seis, el puesto de vigía (`proceso/69`, C-115) está en la casilla 11 de la grilla militar, que es la de Volver (`data/interfaz.json → grilla.militar.puesto_vigia`). No lo toca esta etapa; queda anotado en C-125 |
| `tests/test_paleta.gd` | OK |
| `tests/test_determinism.gd` | OK, hash **3519689149** (el mismo de `proceso/69`: solo interfaz y textos) |
| Autotest con ventana, guaraníes en llano | **AUTOTEST: OK**, a la primera, con los 8 controles nuevos ([salida](pruebas/autotest_guaranies.txt), [captura](capturas/autotest-pueblos.jpg)) |

Controles nuevos del autotest (`_autotest_pueblos`): siete estandartes con textura; abre con el pueblo pedido; la flecha derecha pasa al siguiente; clic en Etiopía muestra su ficha; la ficha cabe en la ventana; Intro elige; «al azar» al final; Esc vuelve sin elegir.

## Tropiezos

- **Valores con decimales en los datos.** El primer umbral para limpiar la arena del arte de los remos era 0,62: `SimData` no acepta decimales en `data/civs` (D-014). Pasó a `quitar_claro_pct: 62`.
- **El arado etíope no se leía.** La primera carga de Etiopía fue el arado y la gavilla de ṭef (*maresha*): en silueta era una mancha. Se cambió por la mula de las caravanas de sal, que además es su riqueza.
- **Las clases nuevas** (`class_name`) no existían para el juego hasta reimportar: la primera captura falló con «SeleccionPueblo not declared». Hay que correr `--import` después de sumar un archivo con `class_name`.
- **La faja del pueblo en un menú.** El marco pintado guarda el pueblo en una variable estática (la del HUD); la ficha lo cambia solo mientras dibuja y lo devuelve.
- **La muesca del elegido** tapaba la dificultad de la tarjeta; pasó arriba.
- **El botón con texto** dibujaba el estandarte encima de «Ver pueblos» (ícono centrado); va a la izquierda. En la partida a medida, la columna «Pueblo» de la cabecera se corrió con el botón nuevo: se ensanchó.
- `--pueblo=` primero no llegaba: la pantalla se abre desde el botón, que lee el desplegable. Ahora el menú pone el pueblo en el desplegable y después abre.

## Commits

- `Proceso 74: pantalla de elección de pueblo (estandartes, ficha desde los datos, menú, partida a medida y red)`

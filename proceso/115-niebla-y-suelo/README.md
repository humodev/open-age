# 115 · Niebla como el AoE4 y suelo en mosaico (2026-12-11)

## Pedido

Las etapas 1 y 2 de la hoja de ruta de `proceso/110` (`docs/analisis/brecha-aaa.md`), por el **equipo de arte** (artista de terreno y artista técnico). Solo imagen: el hash no cambia (**827098674**).

1. **Niebla como el AoE4.** La niebla parda de gouache se leía como barro. Dos estilos elegibles en los datos y en Opciones: (a) un gouache refinado que conserve la identidad sin leerse como barro, y (b) una niebla pizarra, negro azulado, más cerca del AoE4 (lo explorado y no visible, desaturado y apagado; lo no explorado, casi negro con un borde blando pintado). Bordes blandos que se muevan apenas, el minimapa igual, y las dos lado a lado en tres biomas para que el autor elija (C-161).
2. **Suelo en mosaico y caminos que se forman.** Tres a cinco materiales por pantalla en manchas grandes, cascajo o tierra pelada alrededor de los recursos, pasto gastado alrededor de los edificios, y caminos de tierra que se forman desde la edad I con el tránsito de las unidades (en la vista, no en la simulación) y se borran si no se usan. Contraste del suelo de 0,09 a 0,14 o más. El preset bajo, igual de rápido; los valores, en `data/ambiente.json`. Respetar la luz por bioma de `proceso/107` y que los indicadores de `proceso/101` se sigan leyendo.

## Paso a paso

1. **Capturas de antes**, de `main` en una copia de trabajo aparte (en disco, borrada al terminar) con el mismo lote que las de después: `lote.sh` (cinco biomas sin niebla, la niebla en el frente en tres biomas y una partida IA contra IA a los minutos 2 y 15). Usa el lanzador con tope de memoria de `proceso/110` (`tools/brecha_capturas.sh`).
2. **Niebla** (`niebla.gdshaderinc`, `data/vista_combate.json → niebla.estilos`):
   - Dos estilos que pisan lo de siempre: `pizarra` (de fábrica) y `gouache`. Se eligen en Opciones → Gráficos → «Niebla», se guardan en `[graficos] niebla_estilo` y se pueden pisar con `--niebla=pizarra|gouache`. Cambiarlo en la partida rehace todos los materiales con niebla (suelo, agua, pasto, árboles, peñascos), el recuerdo de los edificios y el minimapa.
   - **Borde blando y ancho:** un segundo anillo de cuatro muestras en diagonal (`borde_ancho`, 2–2,4 casillas) suma a las cinco de antes.
   - **Se mueve apenas:** el quiebre del borde se corre con el tiempo (`animacion`, 0,14–0,18 casillas por segundo). La simulación no se entera.
   - **Lo no explorado, parejo:** sin relieve ni brillo (la normal, la rugosidad y el especular se apagan con la luz que deja la niebla). Antes se veían las piedritas y las lomas a través del negro.
   - **La «línea clara» que cruzaba la niebla** (`niebla_borde` en `proceso/110`) eran los **peñascos**: su MultiMesh no tenía niebla. Ahora llevan el mismo `niebla_objeto.gdshader` que los árboles, que además pinta el negro de la niebla en lo no explorado. La línea del borde del mapa en lo no explorado bajó de 0,3 a 0,05–0,08 (`linea_mapa`).
   - **Pizarra:** negro `#080b11`, papel casi liso (0,14), una veladura fría `#1f2a3b` que entra 2,2 casillas, lo explorado al 60 % de valor y 32 % de saturación con tinte frío.
   - **Gouache refinada:** el mismo casi negro, pero tibio (`#16141a`), con el papel a la vista (0,5), una veladura gris tibia `#4a4650` más angosta (1,6 casillas) y lo explorado algo más claro y tibio. El pardo `#1b1611` y la veladura `#5a4632` de antes eran lo que se leía como barro.
   - **Minimapa:** el color y las opacidades salen del estilo (`minimapa`), así la niebla del minimapa es la misma que la de la vista.
3. **Suelo en mosaico** (`ground.gdshader`, `data/ambiente.json → mosaico`):
   - Cuatro materiales en manchas grandes sobre el pasto, con capas que ya estaban en el arreglo: **tierra húmeda oscura** (barro), **arena** (arena), **musgo** (el pasto, más verde y oscuro) y **ocre seco** (pasto seco). Cada uno tiene su máscara de ruido a dos escalas, su color, cuánto cubre y su valor (lo que da el contraste). El borde de cada mancha se mezcla por altura, como el resto del suelo.
   - **Por bioma:** los cinco mapas clásicos (y los biomas que salen de ellos) tienen su mezcla: el altiplano con más arena y ocre, la selva y el bosque templado con más musgo y tierra húmeda, el valle con más ocre, el delta con arena y tierra húmeda. La luz de `proceso/107` no se tocó.
   - **Alrededor de los recursos** (un canal nuevo en la segunda mezcla, que se arma una vez): **cascajo** de canto rodado alrededor de la piedra y la riqueza (3,2 casillas) y **suelo desnudo** con tierra y hojarasca junto a los árboles, las bayas y los yerbales (1,6 casillas).
   - **Pasto gastado** alrededor de cada edificio y de la base inicial: un anillo de pasto seco 1,75 veces más ancho que la tierra pisada.
   - **Preset bajo:** las manchas solo tiñen lo que ya hay, sin leer más texturas.
4. **Caminos que se forman** (`base_linda.gd`, `data/ambiente.json → sendas`): el mapa de tránsito de la vista (era `arte_base.json → pisada`, que pintaba tierra para siempre) ahora:
   - pinta en su propio canal (el A de la mezcla), con una tierra apisonada propia (`color`, `umbral_suelo`);
   - cuenta a todas las unidades a la vista (los aldeanos al 100 %, el resto al 30 %), y reparte en los ocho vecinos, que es el ancho mínimo;
   - **se borra si no se usa**: cada 4 s lo acumulado pierde un 4 % (vida media de un minuto, más o menos), con un tope para que una senda vieja también se vaya.
5. **Ajuste con medidas** (`tools/medir_imagen.py`, ocho vueltas de prueba con `prueba.sh`).
6. **Herramientas:** `tools/brecha_fotos.gd` apaga el paneo por el borde de la ventana (el cursor movía la cámara y las tomas salían corridas) y deja esperar más de un minuto de juego (`--esperar=900`). `hojas.py` arma las hojas de contacto de esta carpeta.

## Niebla: a) gouache contra b) pizarra (C-161)

En el frente de la niebla a distancia de juego, en tres biomas. La columna de la izquierda es la de antes.

![niebla](niebla.jpg)

La base con la niebla alrededor:

![niebla base](niebla_base.jpg)

Las dos se leen como niebla y no como tierra. La pizarra es la del AoE4 (frío, parejo); la gouache conserva el papel y un humo tibio en el borde. Quedó **pizarra de fábrica** y la pregunta va a C-161.

| Frente de la niebla | Valor | Contraste | Saturación |
|---|---|---|---|
| Antes (andino · mapuche · atlántico) | 0,20 · 0,13 · 0,17 | 0,15 · 0,14 · 0,16 | 0,41 · 0,39 · 0,44 |
| Gouache | 0,12 · 0,08 · 0,09 | 0,19 · 0,14 · 0,16 | 0,22 · 0,27 · 0,30 |
| Pizarra | 0,11 · 0,07 · 0,09 | 0,18 · 0,14 · 0,16 | 0,17 · 0,20 · 0,19 |

Lo no explorado pasa de un pardo con relieve a casi negro, y la saturación de la pantalla baja a la mitad (lo que tenía color era el pardo).

## Suelo: antes y después

Base de mapuches en la pampa, semilla 7, zoom 34, sin niebla. Andino, mapuche y atlántico:

![suelo 1](suelo_1.jpg)

Etiope y siames:

![suelo 2](suelo_2.jpg)

De cerca (zoom 18), mapuche, etiope y siames:

![suelo cerca](suelo_cerca.jpg)

| Contraste (desvío del valor) | Antes | Después |
|---|---|---|
| Andino | 0,171 | **0,198** |
| Mapuche | 0,125 | **0,140** |
| Atlántico | 0,108 | **0,125** |
| Etiope | 0,128 | **0,155** |
| Siames | 0,093 | **0,096** |
| Media | 0,125 | **0,143** |

La media pasa la meta de 0,14 y tres de cinco biomas la pasan solos. El **siames** casi no se mueve aunque las manchas se ven: su bruma dorada desde cerca (`proceso/107`) aplana todo lo que hay en pantalla. Bajarla es tocar la luz del bioma, que esta etapa tenía que respetar: queda anotado. El atlántico queda en 0,125.

## Caminos a los minutos 2 y 15

IA contra IA (mapuches contra Etiopía, pampa, bioma mapuche, semilla 5), con la vista corriendo a ×6 para que el tránsito se cuente:

![caminos](caminos.jpg)

Al minuto 15 los pasillos entre los campos y los edificios tienen tierra apisonada, y lo que dejó de usarse se fue borrando. **Lo que falta, dicho sin vueltas:** al minuto 2 la senda casi no se distingue del anillo de pasto gastado y la tierra pisada alrededor del centro, que ocupan el mismo lugar; los caminos se leen como zonas gastadas más que como sendas finas. Afinarlos (una senda más angosta y más oscura con más peso en el eje, y un anillo de pasto gastado más chico en la base inicial) queda para una vuelta corta, o para la etapa 9 de la hoja de ruta (la base que crece).

## Rendimiento

- **Niebla:** cuatro lecturas más de la textura de niebla por píxel de suelo, agua, pasto y follaje con niebla; ninguna con la niebla apagada.
- **Suelo, alto y medio:** cuatro muestras de ruido por píxel y, solo donde hay mancha, la capa que toca (como las calvas).
- **Suelo, bajo:** las mismas cuatro de ruido; ninguna textura más.
- **Caminos:** el tránsito se suma en arreglos empaquetados y la imagen se sube cada 1,5 s; el borrado recorre solo los píxeles que tienen tránsito.
- **Al cargar:** el cascajo y el suelo desnudo se pintan una vez.

## Tropiezos

- **Las capturas salían corridas.** El cursor quedaba en el borde de la ventana y la cámara se paneaba sola mientras se esperaban los cuadros; con más cuadros, más corrida. `brecha_fotos.gd` ahora apaga el paneo por el borde. Las capturas de antes se sacaron con 20 cuadros y casi no se corrieron, pero la comparación de los números tiene ese margen.
- **Manchas que no aparecían.** La mezcla de dos ruidos se junta cerca de 0,5, así que con los umbrales de la primera vuelta la arena y el ocre no salían nunca. Se abrió la distribución (×2,4) antes de umbralar.
- **Tierra húmeda demasiado negra** en el bosque templado, a la sombra de la tarde: se subió su valor (74 %) y se aclaró su color.
- **Después de fusionar `main`** (con 105, 109, 111, 114 y 116) el juego no arrancaba: faltaban en la caché de clases las nuevas (`Granjas`, `EstadoEdificio`, `AsedioModelo`). Se arregló con `godot --headless --import`. Después, `test_determinism` volvió a dar **827098674** y una captura de la niebla y el suelo salió igual que antes de fusionar.
- **Godot en cola.** Otros siete agentes con torneos y capturas: cada vuelta esperó a que hubiera menos de 3 Godot de prueba.

## Pruebas

Ver `pruebas/` (salida completa de cada una).

| Prueba | Resultado |
|---|---|
| `test_determinism` | OK, hash **827098674** (igual) |
| `test_paleta` | OK (los cinco modos) |
| `tests/materiales_utileria.gd` | OK |
| `test_opciones` | OK; dos verificaciones nuevas: la niebla de fábrica es la pizarra y la gouache se guarda sin cambiar el preset |
| `bench` | OK: 200 unidades, 600 ticks, promedio 4,5 ms (presupuesto 100) |
| `--autotest --civ=mapuches --terreno=pampa` (ventana) | AUTOTEST: OK a la primera. Las capturas del autotest no se guardaron (la copia de trabajo no tenía `screenshots/`); la imagen se revisó con las de esta carpeta |

## Commits

- Proceso 115: niebla pizarra y gouache (Opciones → Gráficos → Niebla, minimapa, peñascos con niebla), suelo en mosaico con cascajo y pasto gastado, y caminos que se forman y se borran.

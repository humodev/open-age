# 91 · Paneles por edad, HUD claro y el fondo de Palmares (2026-12-10)

> **Pedido:** aplicar tres respuestas del autor del 2026-12-10 en `CONSULTAS.md`:
> **C-132 b** (construir por edad como el AoE4: Q = edad I, W = II, E = III, R = IV, con una opción en
> Teclas para volver a la grilla por función), **C-133 b** (el HUD claro de `proceso/80` pasa a ser el de
> fábrica, después de pulirlo; el oscuro queda como opción) y **C-134 a** (rehacer con FLUX el fondo del
> menú de Palmares con casas de *pau-a-pique* y techo de palma). Equipo de interfaz, con la revisión de
> los expertos del AoE; el arte de FLUX, una sola tanda. Solo interfaz: el hash no cambia.

Referencia del autor (no va al repositorio, se describe): una captura del AoE4 en la edad IV con un
aldeano elegido. Abajo a la derecha, cuatro paneles uno al lado del otro con su cabecera «I Q», «II W»,
«III E», «IV R» (el de la I, de 4×3; el de la II, de 3×3; el de la III, de 2×3; el de la IV, una columna);
cada panel tiene sus edificios con el número de los que hay arriba a la izquierda y el hito de esa edad
abajo a la derecha; a la izquierda, las órdenes del aldeano (atacar, detener, reparar, refugiarse) en su
propia grilla; un minimapa redondo con su marco y los recursos en una columna a la izquierda.

## 1 · Construir por edad (C-132 b)

![Raíz del aldeano: Q W E R son las edades; las que no llegaron, en gris](capturas/claro-guaranies.jpg)

- **En la raíz del aldeano**, `Q W E R` son cuatro botones con el número romano en un medallón del
  color de la edad (el I II III IV del AoE4). Las edades que todavía no llegaron se ven **en gris con la
  edad que piden** (rayado, candado y la pastilla «II»), pero **se abren igual para mirar**: adentro,
  cada edificio dice «Requiere edad II». La ayuda lo dice: «Se construye desde la edad II: se abre para
  mirar». `S` detiene, `D` repara la zona, `F` refugia y los hitos siguen en `Z` y `X` (la maravilla en `C`).
- **Adentro**, una pestaña con las cuatro edades al lado del título («EDAD I · Esc vuelve · I Q · II W ·
  III E · IV R»), la abierta en su color. Los comunes tienen **casilla fija en todos los pueblos**
  (`data/interfaz.json → grilla.por_edad`: casa Q, granja W, leñera E, depósito de mina R, cuartel A,
  campo de tiro S, establo D, torre F, empalizada Z, puerta X, puesto de vigía C; en la II centro Q,
  mercado W, taller A, muralla Z…); los propios entran en orden (economía primero). `V` vuelve si sobra
  lugar: el Tawantinsuyu y Etiopía tienen 12 edificios en la I y ahí `V` es el último (Esc o clic
  derecho vuelven). La maravilla que se puede levantar también va en el panel de la IV.

![Edad I del Tawantinsuyu: los doce](capturas/panel-edad1.jpg)
![Edad II de Etiopía abierta en la I, para mirar, con la ayuda del taller](capturas/panel-edad2.jpg)

- **Opciones → Teclas → «Construir por edad»** (Sí/No, `Teclas.construir_por_edad`, guardado en
  `user://opciones.cfg`, sección `controles`). Con «No» vuelve la grilla de siempre: `Q` Economía, `W`
  Militar y defensa. Los dos perfiles (de fábrica y AoE4) lo traen prendido.

![Opciones · Teclas con el interruptor nuevo](capturas/teclas.jpg)
![Por función (la de antes), con «Construir por edad: No»](capturas/panel-economia.jpg)

- **Textos que siguen al modo.** Dos marcadores nuevos en `RegistroGuia.texto`: `{construir:tipo}` →
  «Q abre la edad I y Q otra vez elige» (o «Q abre Economía y …») y `{panel:tipo}` → «la edad II (W)».
  Los usan el tutorial (casa, almacén, cuartel y granja), el Arte de la guerra (almacén) y las
  lecciones de la muralla; el HUD los reemplaza en los objetivos, los avisos y la Guía. El aviso de
  «depósito lejos» dice «(Q Edad I → E)» (`Grilla.ruta_texto`). La hoja de atajos (F12), la ayuda del
  HUD, la ayuda de la selección y **Mi pueblo (F9)** dicen las teclas del modo elegido
  (`Grilla.ayuda_construir`). `docs/07-arte-y-ui.md` actualizado.
- **Autotest:** «Q abre el panel de la edad I», «en la edad I, Q es la casa y no hay nada de la edad II»,
  «en la raíz, W es la edad II en gris con la edad que pide», «W abre la edad II para mirar: sus 3
  edificios, todos con Requiere edad II» y, con la opción apagada, «por función: Q abre el submenú de
  economía». La empalizada y el almacén de comida se buscan por `Grilla.ruta`, en el modo que esté.
- `tests/grilla.gd`: cada edificio en el panel de su edad, una sola vez, sin pisarse, los comunes en su
  casilla en los seis pueblos y la ruta de cada uno lleva a su panel. `tests/iconos.gd` recorre también
  los cuatro paneles.

## 2 · El HUD claro, de fábrica (C-133 b)

Antes: el borrador de `proceso/80` (las letras de las teclas en tinta sobre negro, el «¿Cómo se usa?»
negro, el minimapa negro, casillas vacías que no se veían) y el oscuro de siempre.

![Antes: el borrador claro](capturas/antes-hud-claro-borrador.jpg)
![Antes: el oscuro, de fábrica hasta ahora](capturas/antes-hud-oscuro.jpg)

Después, en tres pueblos:

![Guaraníes, con avisos](capturas/claro-guaranies.jpg)
![Palmares, con la ayuda de la edad I](capturas/claro-palmares.jpg)
![Ayutthaya: el palacio con tres en la cola](capturas/claro-ayutthaya.jpg)

Lo que se pulió:

- **Letras de las teclas**: pastilla de papel con filete y tinta (14:1). Casillas de papel claro con
  filete; lo bloqueado, con un gris de tinta (no negro) y el glifo y el nombre a 4:1 y 5:1.
- **«¿Cómo se usa?»**: fondo de papel, el «?» con la letra que le toca al acento y la tecla en su casilla.
- **Minimapa**: la niebla es **sepia** (`hud_estilo.claro.minimapa_niebla`, uniforme nueva en
  `minimapa_niebla.gdshader`), como un mapa de papel; el marco y sus filetes, en tinta.
- **Avisos**: fondo de papel; el ícono, el punto y «Espacio» en el color del tipo llevado a tinta
  (`Palette.legible`, 4,5:1 sobre el papel más oscuro).
- **Ayuda flotante (ficha)**: papel, filete de acento, barras y retrato sobre papel; los estados de color
  (alimento que queda, carga) en su color oscurecido.
- **Cola de producción** (la del edificio y la global): casillas de papel; los segundos que faltan en
  pastilla de papel. De paso: decían «1650 s» (se multiplicaba dos veces por el tick); ahora 17 s.
- **Pastillas de recursos**: el recurso propio (la fama de Palmares, «91 /300») en su color legible;
  la pastilla de lo que falta en papel con el número oscurecido hasta 4,5:1.
- **La banda de la selección** (retratos de la gente elegida, cabecera y ayudas): bordes y fondos de los
  retratos en tinta; el botón del panel abierto (Economía, Edad, Mi pueblo) en papel dorado con el
  acento, no en marrón oscuro.
- **Estados y edades en tinta** para el papel: `data/iconos.json → estados_claro` (falta, bloquea,
  hecho, tope, puede, débil, recomendado) y `edades.texto_claro`; `Iconos.color_estado` y
  `texto_edad` los toman con el tema claro.
- **Opciones → Interfaz → «HUD de la partida»**: Claro (de fábrica) u Oscuro (el de antes), en
  `user://opciones.cfg` (`interfaz.tema_hud`); cambia en la próxima partida. `--tema_hud=oscuro` para
  probar. El oscuro sale igual que antes (las funciones nuevas de `Palette` devuelven sus colores):

![El oscuro, con los paneles por edad](capturas/oscuro-edad1.jpg)

A 1366×768 y con texto grande (la pestaña del panel se ensancha para que «Esc vuelve» no pise el título):

![1366×768](capturas/claro-768.jpg)
![Texto grande, 1080p](capturas/claro-texto-grande.jpg)
![Texto grande a 1366×768](capturas/claro-texto-grande-768.jpg)

**`tests/test_paleta.gd`, parte nueva (`_medir_hud_claro`)**, en los cinco modos de color (normal,
deuteranopía, protanopía, tritanopía y relativa): cada estado, el texto de cada edad y cada recurso
escrito a 4,5:1 sobre el papel más oscuro (`papel_min`, e2d3b6; el peor, falta a 4,52 y bloquea a
4,57); la tinta sobre la pastilla 14,3:1; el nombre de lo bloqueado 5,1:1 y su glifo 4,1:1 (pide 3);
hecho contra bloquea ΔE ≥ 40, tope contra bloquea y falta contra hecho ≥ 25 y las edades vecinas ≥ 12 en
las cuatro visiones; y los equipos 1 a 4 contra el papel ≥ 25. Tropiezos: «recomendado» (8a5a00, 4,0:1)
pasó a 744a00; el gris de lo bloqueado bajó de 0,5 a 0,3 y el glifo a 5a534a; el texto de la IV (2f5670)
se confundía con el de la III en tritanopía (ΔE 8,7) y pasó a 2a3442.

## 3 · El fondo de Palmares (C-134 a)

![Menú con el fondo nuevo](capturas/menu-palmares.jpg)

Una tanda de FLUX schnell (Q4, 1344×768, semillas 31 a 34, 4 min), con ComfyUI arrancado con
`arrancar_aislado.sh` después de mirar `nvidia-smi` (2,8 GB ocupados de 8) y apagado al terminar
(`systemctl --user stop` de su scope; el puerto 8188 ya no responde). El prompt pide, sobre el estilo de
`proceso/80`, «a cluster of small low one-storey huts with walls of wattle and daub, reddish-brown clay
plastered over a lattice of thin wooden poles, steep thatched roofs of dry palm fronds hanging low over
the clay walls, no planks, no wooden houses, no second floor», la cerca de troncos, la roza de mandioca y
maíz entre tocones, bananeros y palmeras (babaçu, pindoba), como piden las notas de los historiadores
de `proceso/49` y `80`.

![Las cuatro semillas](capturas/palmares-tanda.jpg)

Elegida la **33** (abajo a la izquierda): las cuatro salieron de barro rojo con techo de palma; la 34
trae una firma en la esquina y una olla al fuego en primer plano, la 32 tiene la roza naranja que tapa el
menú y la 31 casas más grandes. La fuente queda en [`fuentes/palmares_33.jpg`](fuentes/palmares_33.jpg)
(`menu_colorido.fondos.palmares.carpeta`, que `tools/menu_colorido.py` ahora entiende) y el pie dice
«Mocambo de barro y palma entre los cerros de la mata atlántica».

## Revisión

**Veterano del AoE4.** «Es el flujo del AoE4: Q Q casa, Q A cuartel, W Q centro en la II. Que las edades
que no llegaron se abran es lo que hace el AoE4 (ves lo que viene). Los cuatro paneles a la vista a la vez
no entran en nuestra grilla de 4×3; la pestaña con I Q · II W · III E · IV R da la misma orientación.»
Ajuste: la casa, la granja, el cuartel, la empalizada y la puerta en la misma casilla en los seis pueblos
(antes del ajuste, el cuartel caía en A o en D según el pueblo).

**Analista de esports.** «La tecla de un edificio cambia de un pueblo a otro solo en los propios; los
comunes no. Para el que juega por memoria muscular, la opción por función sigue ahí.» Sin ajuste.

**Jugador nuevo.** «"Edad II" en gris con el candado dice que todavía no; que se abra igual me sirvió
para ver qué trae.» Ajuste: la ayuda dice «se abre para mirar» en ámbar, no «No se puede» en rojo.

**Artista.** «El HUD claro ya es del mismo libro que el menú. El minimapa negro era un agujero; en sepia
parece un mapa dibujado.» Ajuste: el panel abierto arriba a la derecha estaba en marrón oscuro con el
texto en acento (no se leía); pasó a papel dorado.

**Historiadores (América Latina).** «Ahora son casas de barro sobre varas con techo de palma, chicas y
de un piso, con la roza entre tocones: eso es un mocambo. La cerca es baja; la de Macaco era de palos
gruesos, pero esto es un mocambo de la sierra, no la capital.» Sin ajuste; la consulta a comunidades
(C-74) vale también para este fondo.

## Pruebas

Resultados en [`pruebas/`](pruebas/).

| Prueba | Resultado |
|---|---|
| `tests/test_opciones.gd` | OK |
| `tests/test_paleta.gd` | OK, con el HUD claro en los cinco modos (arriba) |
| `tests/iconos.gd` | OK (916 grillas con los paneles por edad, 145 íconos) |
| `tests/grilla.gd` | OK, con los paneles por edad |
| `tests/casillas.gd` | FALLO (8), los mismos de `proceso/80` (lof y mocambo: «Investigaciones (12)» muestra 11), que no son de esta etapa |
| `tests/seleccion_pueblo.gd` | OK |
| `tests/tutorial_letra.gd --modo=letra` | Victoria a las 9:49 |
| `tests/tutorial_letra.gd --modo=indefenso` | Termina (victoria a las 12:34, sin trabarse) |
| `tests/arte_guerra.gd` | Las cinco, con oro |
| `tests/lecciones.gd`, `tests/depositos_lejos.gd` | OK |
| `tests/test_determinism.gd` | OK, hash **3519689149** (igual: solo interfaz) |
| Autotest con ventana, guaraníes en llano | AUTOTEST: OK, a la primera |

Capturas: `-- --civ=X --terreno=llano --seed=7 --select=aldeano [--grilla=edad_2] [--ayuda=N]
[--tema_hud=oscuro] [--texto=grande] [--ventana=1366x768]`. Nuevos para las capturas: `--cola=N` (N en la
cola de lo elegido) y `--avisos` (tres avisos de muestra).

## Tropiezos

- `RegistroGuia` no tiene `class_name`: desde el HUD va por `Hud.REGISTRO_GUIA`.
- La primera prueba de los íconos falló porque las dos maravillas guaraníes (una por vía) compartían el
  panel de la IV con el mismo ícono: el panel lleva solo la que se puede levantar, como la raíz.
- `--cola` necesita esperar un momento: la captura salía antes de que la simulación tomara el pedido.
- Con texto grande, «Esc vuelve» pisaba el título de la pestaña.

## Commits

- `Proceso 91: paneles de construcción por edad (C-132 b), HUD claro de fábrica (C-133 b) y fondo de Palmares de barro y palma (C-134 a)`

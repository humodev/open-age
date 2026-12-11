# Análisis: la brecha con un AAA (AoE4), área por área, y lo que sigue

> **Qué es.** Revisión de imagen, sensación y sonido de `main` (commit `35f80d3d`, 2026-12-10) contra el AoE4, hecha por un panel: dirección de arte AAA, artista técnico, diseño de sensación e interfaz, dirección de sonido y dos veteranos del AoE4. Las capturas son nuestras y están en `proceso/110-brecha-aaa/` (hoja de contacto en su README). Las del AoE4 son las 21 del autor (`/home/humodev/_01_Projects/aoe screens/`) y los análisis de video de esta carpeta: **se describen con palabras y no se copian**.
>
> **No es una decisión.** Las etapas de la hoja de ruta son candidatas; las que piden algo del autor llevan la marca **[autor]**. Las granjas las rehace otra etapa (`proceso/109`) y la convergencia entre lo común y lo propio de cada pueblo, `proceso/112`: acá solo se las nombra donde tocan.

## 1. Cómo se mira

- **Capturas nuevas**, todas de `main` con `tools/brecha_fotos.gd` (varias tomas por corrida) y `tools/brecha_capturas.sh` (tope de 4 GB, una corrida por vez): la base de los seis pueblos en las edades I a IV a distancia de juego (zoom 34) y de cerca (zoom 14), batalla (`--demo=batalla`), asedio, obras en sus tres etapas, bosque, animales, maravilla, partida con niebla (borde de la niebla, borde del mapa, HUD), y tres partidas IA contra IA adelantadas a los minutos 18, 25 y 30 en Río, Monte y Vados, con el modo observador, río, granjas, monte y bordes.
- **Lo que hace el AoE4**, de las capturas del autor: el suelo es un mosaico de cuatro o cinco materiales por pantalla (tierra oscura húmeda, arena con ondas de viento, manchas de musgo verde, matas ocres secas, cascajo alrededor de la piedra y el oro), con caminos de tierra que se forman solos entre los edificios y empedrado en la IV. Sombras largas de sol bajo, contacto oscuro al pie de cada cosa. Edificios cargados de detalle y utilería (carros, bolsas, leña, cercos) con el color del jugador **plano y saturado** solo en banderas y paños; en la obra, el andamio de madera oscura con el contorno dorado del edificio que va a ser. Tropas chicas pero con el color del jugador que se lee en bloque. Interfaz pizarra y oro, minimapa redondo con brújula, grilla por edad con Q/W/E/R, cartel central para los sucesos grandes.
- **Escala de la nota**: 10 es el AoE4 en esa área; 5 es «se entiende y no molesta, pero se nota que es otro escalón».

## 2. Notas por área

| Área | Nota | Qué vimos en lo nuestro | La brecha concreta |
|---|---|---|---|
| **Suelo** (mezcla, calcos, caminos, barrancas, orillas) | **4** | Shader de 8 capas PBR con mezcla por altura y roca triplanar (`ground.gdshader`), tierra pisada por tránsito, caminos incas empedrados que se ven bien a media partida (`ia18_base`). Pero a distancia de juego la pantalla es **una llanura oliva pareja**: un solo material domina, sin manchas grandes de otro color ni de otro valor | Contraste 0,09 contra 0,13–0,21 del AoE4 (`proceso/88`). Falta la macrovariación de materiales (manchas de tierra húmeda, arena con ondas, musgo, ocre seco), el cascajo alrededor de los recursos, los caminos de tierra entre edificios en las edades I–II, y la orilla (arena, espuma, juncos densos). Barrancas casi no hay (el AoE4 tampoco, pero tiene lomas con ladera de roca) |
| **Vegetación** (árboles, pasto, viento, densidad) | **6** | Lo mejor del paisaje: bosques densos con tarjetas pintadas, viento, sotobosque y palmeras que de cerca convencen (`bosque_cerca`, `ia25_monte`) | El pasto suelto es **escaso y de matas altas y puntiagudas** que de cerca parecen de otra época (`base_*_cerca`); no hay alfombra de pasto corto ni flores en manchas. El borde del bosque es un corte; el AoE4 lo ensucia con matas, troncos caídos y ocres. Falta pasto que se aplasta al pasar tropa |
| **Agua** | **4** | Agua oscura teal con reflejo rasante y trazado propio (`ia18_agua_cerca`) | Plana y gris azulada a distancia de juego; sin bajío turquesa, sin espuma de orilla ni ondas alrededor de lo que la toca. En Ayutthaya el río se ve como una franja gris (`base_ayutthaya_e4_lejos`). Naval fuera de alcance (D-020): con eso, el agua es decorado y conviene invertir poco y bien |
| **Edificios** (silueta, materiales, escala, obra, daño, destrucción) | **4** | Unos 90 modelos del pipeline con color del equipo; casas y centros de media distancia convincentes; destrucción con hundimiento y polvo | **Lo que más baja la nota son los restos de maqueta a la vista**: el cerco del centro en la IV es un muro de cajas blancas sin material (inca, Ayutthaya, Etiopía, `base_*_e4_cerca`); el centro etíope de la IV es «la caja blanca con cúpulas»; los bultos blancos sin textura en las bases guaraníes (`base_guaranies_*`, `niebla_hud`). La **obra** es un andamio con paños blancos translúcidos y el edificio ya entero adentro (`obras_cerca`), no algo que sube. La **edad** casi no cambia la base de muestra (I y IV casi iguales salvo el centro). Poca utilería alrededor: cada edificio está solo sobre el pasto. El color del equipo va en techos enteros (Ayutthaya rojo) o en manchones (mapuche azul) en lugar de en banderas y paños |
| **Unidades** (modelos, animación, variedad, color, lectura de lejos, muerte, cuerpos) | **4** | Esqueleto compartido con 10 estados, reacciones al golpe, muertes y cuerpos 7 s; el rojo y el azul se leen en la batalla (`batalla_cerca`) | Las tropas son **del mismo cuerpo y casi la misma silueta**: de lejos no se distingue un lancero de un guerrero. El asedio sigue en maqueta procedural (`asedio_cerca`). Los animales del pipeline esperan GPU: las llamas y alpacas son **blancas sin textura** (`animales_cerca`, `base_tawantinsuyu_e1_cerca`). A zoom 34 la gente mide 8–10 px: falta el tamaño o el contraste que da el AoE4 con el color en bloque |
| **Efectos de combate** (tiros, impactos, fuego, humo, polvo, sangre) | **3** | Chispas y polvo por material, tiros por clase con sombra, humo y fuego en edificios dañados (`proceso/72`) | En las capturas de batalla y asedio casi no se ve nada: un poco de polvo gris. Faltan las lluvias de flechas con estela, el polvo que levanta una carga, el humo blanco de la pólvora, los escombros que saltan al pegar la piedra, el fuego con volumen (el del AoE4 tampoco es gran cosa) y la columna de humo que se ve desde lejos. Sangre: no hay, y no hace falta (el AoE4 casi no tiene); sí una opción de «salpicadura de polvo» al caer |
| **Luz y posproceso** | **6** | La etapa 107 dio sol cálido, sombras frías y luz por bioma; sombras limpias y AO | Las altas luces todavía no llegan (p95 0,45–0,61 contra 0,59–0,70). Falta el contacto oscuro al pie de edificios y piedras (el AoE4 lo marca mucho) y la bruma de lejos que da profundidad a las vistas abiertas |
| **Clima y hora** | **6** | No hay | El AoE4 tampoco tiene clima ni ciclo de día en partida: tiene **una luz por mapa**. Con la luz por bioma ya estamos cerca. Recomendación: **no invertir** en lluvia ni noche; a lo sumo nubes que pasan (sombras móviles) en el menú y las campañas |
| **Niebla y bordes del mapa** | **3** | Niebla con memoria, borde quebrado y recuerdo desaturado (`proceso/72`); afuera del mapa el paisaje sigue 40 casillas | Lo inexplorado es un **pardo oscuro con veladura cálida** (elegido por el gouache) que en pantalla se lee como barro que se confunde con tierra (`niebla_frente`, `base_*_e1_lejos`), con una línea clara que la cruza (`niebla_borde`). El AoE4: negro azulado con borde blando, lo explorado no visible desaturado y apagado, y el óvalo de luz que lleva el explorador |
| **Vida ambiente** (animales, pájaros, utilería de aldeanos) | **4** | Fauna por región cerca de las bases, ambientes sonoros por bioma | No hay pájaros que vuelen, ni humo de fogones, ni ropa tendida, ni aldeanos que carguen algo visible fuera del trabajo. Los animales sin textura restan |
| **Cámara** (zoom, inclinación, borde, suavizado) | **6** | Lente de 55°, zoom suave, borde, arrastre, marcadores F1–F4 como AoE4 | El paneo no acelera ni frena (arranca y para seco); el zoom no va hacia el cursor; a zoom máximo no se abre la inclinación (vista panorámica). Pequeño trabajo, gran sensación |
| **Interfaz** (HUD, menús, íconos, letra, transiciones) | **6** | Banda compacta (`proceso/106`), papel pintado con fajas por pueblo, letra Fira Sans, observador completo | El papel crema es coherente pero claro y pesado al lado del pizarra y oro del AoE4; con el observador, las dos fajas de arriba tapan un 15 % de la pantalla (`ia18_obs`). En la partida IA contra IA del minuto 30 **la Guía apareció abierta sola** y tapa la partida (`ia30_*`; causa a confirmar). Faltan transiciones (paneles que aparecen sin animación) y un cartel central para los sucesos grandes |
| **Respuesta y «jugo»** (selección, acuse de órdenes, reacción al golpe, temblor, sonido por acción) | **4** | Tinta en el suelo (`proceso/101`), marca del clic, sonido de elegir y ordenar por pueblo, reacciones al golpe | Sin voz ni ladrido al ordenar (C-126), sin temblor de cámara en impactos de asedio y derrumbes, sin destello al entrenar, sin cuenta que «salte» al juntar recursos. El AoE4 confirma cada clic con voz, sonido y marca a la vez |
| **Sonido** (voces, cobertura, música, mezcla, espacio) | **4** | 223 archivos, 34 grabados CC0, mezcla por buses a LUFS, música propia por pueblo (19 pistas) | Sin voces. Falta el relincho, el galope real, las pisadas de la marcha, el ruido de batalla grande que crece con el tamaño. Las pistas por pueblo son 1–4 y se repiten. Los bucles de trabajo grabados no se escucharon con gente (`proceso/93`) |
| **Aprender a jugar** | **5** | Tutorial que se gana, Arte de la guerra con medallas, Guía, consejos | El AoE4 tiene campañas-tutorial con video y un «arte de la guerra» con voz. Falta un pueblo fácil marcado (C-125), lecciones de defensa contra arietes y de leer al rival, y la pregunta del jugador nuevo: «¿voy ganando?» |
| **Fluidez** | **5** | 1v1 a 60–140 fps según calidad; base completa etíope a 60 en «alta» | El 4v4 tardío cae a 3–5 fps y el FFA de 8 pasa el presupuesto del tick. Cada mejora de detalle de esta hoja de ruta cuesta: va primero el presupuesto de la vista tardía |

**Promedio: 4,6.** El salto más barato está en lo que se ve en todas las pantallas (suelo, niebla, maqueta que queda) y en la respuesta a cada clic; el más caro, en las tropas y las voces.

**Silueta de lejos** (`siluetas_*_todo`, todos los edificios de cada pueblo a zoom 58, sin interfaz). Dentro de un pueblo, casi todo es choza o casa de techo de paja del mismo tamaño: el cuartel, el campo de tiro y la casa se confunden; lo único que destaca son el centro y los hitos. Entre pueblos no hay un lenguaje de formas común (una torre, un cuartel con bandera de guerra, un establo con corral) que deje reconocer un edificio rival de cualquier pueblo de un vistazo. El AoE4 resuelve eso con siluetas por función iguales en todas las civilizaciones y la piel encima. Lo decide `proceso/112`; desde la imagen, alcanza con un **marcador de función** común (bandera de guerra en lo militar, corral en lo montado, plataforma en lo defensivo) y escalas más distintas entre casa y producción.

**Menú** (`menu_principal`): el gouache del fondo y los botones de color se ven terminados; es lo más cerca del escalón AAA que tenemos (7).

## 3. Los cinco problemas que más se ven

1. **El suelo parejo**. Es el 60 % de cada captura y es de un solo color. Es lo que hace que una captura nuestra se vea «vacía» al lado de una del AoE4 aunque haya los mismos edificios.
2. **La maqueta que queda a la vista**: muros de caja blanca, el centro etíope, bultos blancos, llamas sin textura, asedio procedural. Uno solo de estos en pantalla hace que todo lo demás se lea como prototipo.
3. **La niebla marrón**. Se confunde con tierra mojada y ocupa media pantalla en los primeros minutos, que es lo primero que ve el que prueba el juego.
4. **La obra que no sube**. Se ve en toda la partida; el AoE4 la convirtió en un momento lindo.
5. **La batalla muda de efectos**. Las peleas son la razón de ser del género, y en la captura no hay polvo, ni flechas que se vean volar, ni humo.

## 4. Hoja de ruta: 15 etapas por impacto sobre esfuerzo

Esfuerzo: **C** (un día de agente), **M** (dos a cuatro), **L** (una semana o más). Todo con los pipelines que ya tenemos salvo donde dice **[autor]**. Cada etapa se mide con capturas en la misma cámara antes y después (`tools/brecha_fotos.gd`) y, cuando es imagen, con `tools/medir_imagen.py` y `tools/medir_luz.py`.

| # | Etapa | Impacto | Esfuerzo |
|---|---|---|---|
| 1 | Niebla como el AoE4 | Alto | C |
| 2 | Suelo en mosaico y caminos que se forman | Muy alto | M |
| 3 | Fuera la maqueta a la vista | Muy alto | M |
| 4 | La obra que sube | Alto | C–M |
| 5 | Respuesta a cada clic | Alto | C–M |
| 6 | Efectos de batalla que se leen | Alto | M |
| 7 | Color del equipo en banderas y paños | Alto | C |
| 8 | Cámara con peso | Medio | C |
| 9 | La base que crece por edad y su utilería | Alto | M |
| 10 | Agua y orillas | Medio | C–M |
| 11 | Vida ambiente | Medio | C |
| 12 | Presupuesto de la vista tardía | Habilitante | M–L |
| 13 | Sonido completo | Medio–alto | M [autor] |
| 14 | Tropas que se distinguen | Alto | L [autor] |
| 15 | Interfaz: pizarra, transiciones y observador | Medio | M |

### 1 · Niebla como el AoE4 (C)
- **Meta**: lo inexplorado negro azulado con borde blando y ancho; lo explorado no visible, desaturado y un punto más oscuro; sin la línea clara que la cruza.
- **Cómo**: casi todo es dato. El pardo es una elección de `proceso/72` (gouache: `negro` `#1b1611` con textura de papel y una `veladura` cálida `#5a4632` que entra 3 casillas), en `data/vista_combate.json → niebla` y `shaders/niebla.gdshaderinc`. Probar un negro frío (azul pizarra), la veladura más angosta y menos cálida, el papel más suave, y averiguar la línea clara que cruza lo inexplorado (`niebla_borde`). Medir con capturas `niebla_*` en la misma semilla y mostrarle al autor las dos.
- **Riesgos**: el autor puede preferir el pardo por la identidad pintada: dejarlo como opción. Lo explorado no debe quedar tan oscuro que no se lean los edificios recordados; probar los cinco modos de color (`tests/test_paleta.gd`).
- **Autor**: elegir entre el pardo y el pizarra con las dos capturas delante.

### 2 · Suelo en mosaico y caminos que se forman (M)
- **Meta**: tres a cinco materiales por pantalla en manchas grandes (tierra húmeda oscura, arena con ondas de viento, musgo, ocre seco), cascajo alrededor de piedra, arcilla y riqueza, y caminos de tierra entre los edificios desde la edad I. Contraste de 0,09 a 0,14 o más.
- **Cómo**: macromáscaras de ruido de dos escalas en `ground.gdshader` que eligen entre capas que ya están en el arreglo; dos capas nuevas de Poly Haven o ambientCG (arena con ondas, hojarasca) con `tools/suelo_pbr.py`; calcos de cascajo y piedritas por recurso con el `grano` de `arte_vegetacion.json`; los caminos salen del mapa de tránsito de `BaseLinda` con más peso y un ancho mínimo. Todo por bioma en `data/ambiente.json`.
- **Riesgos**: que el suelo compita con las tropas (medir el contraste de las figuras sobre el suelo nuevo); el costo en «bajo».
- **Autor**: nada.

### 3 · Fuera la maqueta a la vista (M)
- **Meta**: ninguna pieza sin material en una partida normal.
- **Cómo**: cercos de los centros con el kit de murallas de Blender (`tools/murallas/kit_murallas.py`, `muralla_kit.gd`), que ya hace piedra por piedra; centro etíope de la IV con `arquitectura_2.py` (Fasil ya está); los bultos blancos guaraníes identificados en `docs/catalogo-3d.md` y rehechos o quitados; los animales del pipeline local que esperan en `data/gen3d_piezas.json` (Hunyuan3D con 14 GB libres, nunca junto a un torneo ni a ComfyUI); el ariete y la catapulta por kit en Blender (madera, cuero, ruedas), que son formas simples. Una prueba que recorra `catalogo_3d.json` y falle si un modelo en uso no tiene textura.
- **Riesgos**: RAM de Hunyuan; tiempo de GPU compartido con otras etapas.
- **Autor**: nada (sin Meshy).

### 4 · La obra que sube (C–M)
- **Meta**: el edificio crece de los cimientos hacia arriba dentro del andamio, con un borde de corte que se ve como obra (tablas, polvo), sin los paños blancos; el contorno del edificio terminado en tinta dorada fina, como el plano de `proceso/101`.
- **Cómo**: un recorte por altura en `edificio_material.gdshader` (uniforme con el avance, sin tocar la simulación), el andamio de `arte_edades.json` a la altura del corte, polvo con las reservas de `efectos_combate.gd`.
- **Riesgos**: modelos con piezas flotantes; sombras del recorte (usar el mismo recorte en la pasada de sombra).
- **Autor**: nada.

### 5 · Respuesta a cada clic (C–M)
- **Meta**: cada orden se confirma con tres cosas a la vez: marca en el suelo, sonido de la acción y un gesto de la tropa (girar la cabeza, levantar el arma). Temblor de cámara chico y opcional en derrumbes e impactos de asedio cercanos. Destello al terminar de entrenar y la cuenta que salta al sumar recursos.
- **Cómo**: todo en la vista (`audio.gd`, `controller.gd`, `data/respuesta.json`), con una opción «Temblor de cámara» en Opciones.
- **Riesgos**: el ruido de interfaz en batallas grandes: tope de sonidos por segundo por tipo.
- **Autor**: nada (las voces van en la 13).

### 6 · Efectos de batalla que se leen (M)
- **Meta**: lluvia de flechas con estela visible de lejos, polvo que levanta la carga y el choque, humo blanco de la pólvora (cañones etíopes y de Ayutthaya), esquirlas al pegar la piedra, columna de humo de lo que se quema visible desde el minimapa, polvo al caer el cuerpo.
- **Cómo**: `GPUParticles3D` con atlas de humo y fuego hechos en local (ComfyUI para hojas de cuadros, o Kenney y CC0 de OpenGameArt), reservas fijas como las de `proceso/72`, todo en `data/vista_combate.json`; calidad alta y baja.
- **Riesgos**: fluidez en peleas de 200 (medir con `--demo=batalla` y el bench de la vista).
- **Autor**: nada; si se quiere un pack de efectos pago, sería **[autor]**.

### 7 · Color del equipo en banderas y paños (C)
- **Meta**: el color del jugador plano y saturado en banderas, paños, faja y cimera, y **no** en techos enteros ni en manchones; se lee en bloque a 300 contra 300.
- **Cómo**: revisar las máscaras rojas (`tools/mascara_equipo_3d.py`) de los edificios donde el color se come el techo (Ayutthaya, mapuches) y sumar una bandera de kit a cada edificio de producción. En las tropas, más superficie de color en la ropa con el mismo esqueleto. Se coordina con `proceso/112` (qué silueta es común y qué es propia).
- **Riesgos**: daltonismo (`tests/test_paleta.gd`).
- **Autor**: nada.

### 8 · Cámara con peso (C)
- **Meta**: paneo con aceleración y frenado cortos, zoom hacia el cursor, inclinación que se abre al alejar (vista panorámica opcional), doble tecla para ir al último aviso.
- **Cómo**: `rts_camera.gd` con los números en `data/interfaz.json → camara`. Correr el `--autotest` con ventana real.
- **Riesgos**: el arrastre y los marcadores que ya existen; el mareo con el suavizado (que se pueda apagar).
- **Autor**: probarlo a mano y decir si le gusta.

### 9 · La base que crece por edad y su utilería (M)
- **Meta**: que la IV se vea más rica que la I sin mirar el número: techos y muros de otro material, banderas, cercos de piedra, patios empedrados; y utilería alrededor de cada edificio (carros, bolsas, leña, vasijas, cercos bajos, ropa tendida) que se suma al subir.
- **Cómo**: `data/arte_edades.json` y `src/game/utileria.gd` (13 escaneos de Poly Haven y 8 piezas de Blender ya andan); piezas nuevas con `tools/materiales/utileria_blender.py`. Medir con las capturas `base_*_e1` contra `e4` de esta etapa.
- **Riesgos**: triángulos en el juego tardío: depende de la 12.
- **Autor**: nada.

### 10 · Agua y orillas (C–M)
- **Meta**: bajío claro y turquesa en los biomas cálidos, espuma fina que respira en la orilla, ondas al pasar gente por los vados, juncos y nenúfares densos.
- **Cómo**: `water.gdshader` con la profundidad que ya hay (franja de espuma por distancia a la orilla), juncos del `grano`; ondas con `ondas_agua.gd`. Por bioma en `ambiente.json`.
- **Riesgos**: poco; el naval sigue fuera (D-020).
- **Autor**: nada.

### 11 · Vida ambiente (C)
- **Meta**: bandadas que levantan vuelo cuando pasa tropa, humo de fogones en las casas, aves de corral y perros que deambulan, polvo de viento en los biomas secos.
- **Cómo**: bandadas en `MultiMesh` con un vuelo simple (solo vista, sin azar de la simulación: semilla propia), humo con las reservas de partículas. Sonido de aleteo con el de ambiente.
- **Riesgos**: confusión con tropas en el minimapa (las aves no van al minimapa).
- **Autor**: nada.

### 12 · Presupuesto de la vista tardía (M–L)
- **Meta**: que el 4v4 del minuto 40 pase de 3–5 a 20+ fps antes de sumar más detalle.
- **Cómo**: impostores o LOD lejanos de edificios (atlas horneados en Blender), tropas lejanas con esqueleto a menos cuadros o animación por textura, recorte por chunk de utilería y pasto. Medir con `perfil_sim` y las tomas de `proceso/89`.
- **Riesgos**: la etapa más técnica; tocar la vista sin cambiar el hash.
- **Autor**: nada.

### 13 · Sonido completo (M) [autor]
- **Meta**: voces breves al elegir y ordenar (C-126), relincho y galope reales, pisadas de la marcha, el rumor de batalla que crece con el tamaño, más música por pueblo para que no se repita.
- **Cómo**: Freesound por la API (falta la clave), Sonniss GDC y Kenney bajados a mano; voces grabadas por hablantes de cada lengua (quechua, mapudungun, guaraní, amárico, portugués de Brasil y kimbundu, tailandés), o solo ladridos sin palabras si no hay. Mezcla y LUFS como en `proceso/93`.
- **Riesgos**: lo sagrado y lo histórico en las palabras (revisión como en `proceso/25`).
- **Autor**: **decidir C-126**, crear `FREESOUND_API_KEY` y bajar lo que da 403. Si hay voces, conseguir hablantes (comunidades, `docs/diseno/29`) o pagar actores. Músicos de cada tradición si se quiere más que CC.

### 14 · Tropas que se distinguen (L) [autor]
- **Meta**: lancero, guerrero, arquero, jinete y asedio con siluetas que se leen de lejos sin mirar el color, y los ~23 soldados de prioridad alta de `docs/catalogo-3d.md` con armadura y equipo propio.
- **Cómo**: primero la silueta por función con el mismo esqueleto (escudo grande, lanza larga, arco, tocado alto: piezas de Blender sobre KayKit), y lo que pida `proceso/112` sobre qué es común. Después, mallas nuevas: Meshy solo malla con nuestro rig (la receta de la memoria del proyecto) o Hunyuan3D.
- **Riesgos**: RAM y GPU; costo de créditos.
- **Autor**: **créditos de Meshy** para las ~23 mallas, o aceptar Hunyuan local con menos calidad.

### 15 · Interfaz: pizarra, transiciones y observador (M)
- **Meta**: un tema oscuro de pizarra con el papel pintado solo en los marcos (opción, sin perder la identidad), paneles que entran con un fundido corto, cartel central para edad e hitos, el observador con fajas más bajas, y la Guía que no se abra sola en IA contra IA (visto en `ia30_*`).
- **Cómo**: `EstiloPintado` y `data/interfaz.json → hud_estilo`; el arreglo de la Guía en `registro_guia.gd`. Comparar con `tests/menu_contraste.gd`.
- **Riesgos**: el autor eligió el papel pintado (`proceso/68`): es una propuesta de tema extra, no un reemplazo.
- **Autor**: decir si quiere probar un tema oscuro.

## 5. Lo que no conviene hacer

- **Clima y ciclo de día** en partida: el AoE4 no los tiene y costarían fluidez y legibilidad.
- **Sangre**: no suma a la lectura y choca con el tono histórico; alcanza con polvo y caída.
- **Más pueblos o más piezas únicas antes de cerrar la maqueta**: cada pieza nueva sin terminar baja la nota de todo (ver `proceso/112`).
- **Subir el detalle sin la etapa 12**: el juego tardío ya está en el límite.

## 6. Cómo volver a medir

```
tools/brecha_capturas.sh <dir> <prefijo> --civ=<pueblo> --demo=base --edad=4 --tomas=lejos@base@34,cerca@base@14@38
tools/brecha_capturas.sh <dir> ia18_ --aivai --civ=tawantinsuyu --rival=mapuches --terreno=rio --bioma=andino --seed=5 --adelantar=1080 --tomas=obs@pelea@40,base@base@34,agua@agua@30
```

Blancos de las tomas: `base`, `base1`, `demo`, `monte`, `agua`, `borde`, `pelea`, `granja`, `frente` (borde de la niebla), `centro` o `x;z`. Las listas completas de esta revisión están en `proceso/110-brecha-aaa/README.md`.

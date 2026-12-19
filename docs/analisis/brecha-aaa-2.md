# Análisis: la brecha con un AAA, segunda vuelta (después de las etapas 111 a 127)

> **Qué es.** La misma revisión de [`brecha-aaa.md`](brecha-aaa.md) (`proceso/110`, 2026-12-10, nota media **4,6**), repetida sobre `main` (`df6b9c67`, 2026-12-19) con el mismo juego de capturas y la misma escala, y sumada a una nueva lectura competitiva. Dos paneles:
> - **AAA:** dirección de arte, artista técnico, diseño de sensación e interfaz, dirección de sonido y dos veteranos del AoE4.
> - **Competitivo:** el veterano del AoE (**V**) y el analista de esports (**A**), con los torneos de `proceso/122` y `proceso/127`.
>
> Las capturas (98 tomas y 10 hojas de contacto) están en `proceso/129-revision/`. Las del AoE4 son las 21 del autor y los análisis de video de esta carpeta: **se describen con palabras y no se copian**.
>
> **No es una decisión.** La hoja de ruta (§5) es candidata; lo que pide algo del autor lleva **[autor]**.

## 1. Cómo se mira

- **Capturas** con `tools/brecha_fotos.gd` y el lanzador `tools/brecha_capturas.sh` (tope de 4 GB, una corrida por vez), con las mismas tomas que `proceso/110`: las bases de los seis pueblos en las edades I a IV a zoom 34 y de cerca (zoom 14) en la I y la IV; batalla (30 y 100 por lado), asedio, obras, bosque, animales, maravilla; una partida con niebla (frente, borde del mapa, HUD); tres partidas IA contra IA adelantadas a los minutos 18 (Río), 25 (Monte) y 30 (Vados) con el observador; siluetas a zoom 58; el menú. **Además:** los dos Megaazar a los 15 minutos, las granjas nuevas (llano y andenes en ladera), los estandartes de cerca en los seis centros de la IV, la partida personalizada con la columna de emblemas y el final por rendición.
- **Diferencia con 110:** el mapa de la demo cambia de bioma según el pueblo y el rival de muestra es otro; las tomas no son píxel a píxel. La hoja `hoja_antes_despues.jpg` pone seis pares lado a lado.
- **Mediciones de imagen** (`tools/medir_imagen.py`, las 12 bases de lejos de la I y la IV): contraste medio 0,155 → **0,158**, saturación 0,39 → **0,46**, detalle fino 6,9 → **6,4**. En la vista de la base pesan los edificios: el mosaico del suelo (`proceso/115`, 0,125 → 0,143 en el suelo solo) casi no mueve el contraste de la toma completa. La saturación subió: los biomas cálidos y las plazas de ladrillo; hay que vigilarla (§3).

## 2. Notas por área: antes y ahora

Escala de `proceso/110`: 10 es el AoE4 en esa área; 5 es «se entiende y no molesta, pero se nota que es otro escalón».

| Área | 110 | **Ahora** | Cambio | Qué lo movió | La brecha concreta que queda |
|---|---|---|---|---|---|
| **Suelo** | 4 | **6** | +2 | Mosaico de cuatro materiales por bioma, cascajo junto a la piedra, pasto gastado, sendas que se forman y se borran (115, 120), plazas por pueblo en la III y la IV (125), escalinatas incas | Las manchas de **tierra húmeda** salen casi negras y con borde duro: de lejos se leen como pasto quemado o un agujero (`base_mapuches_e1_lejos`, `batalla200_cerca`). La **plaza siamesa** de ladrillo es un naranja parejo y saturado que se lee como piso de baldosa (`base_ayutthaya_e4_*`). El siamés sigue chato por su bruma |
| **Vegetación** | 6 | **6** | = | Sin trabajo propio | Las **matas altas y puntiagudas** siguen siendo el pasto de cerca (`base_mapuches_e4_cerca`); no hay alfombra corta ni flores en manchas; el borde del monte es un corte; en el monte cerrado hay helechos en espiral gigantes (`bosque_cerca`) |
| **Agua** | 4 | **6** | +2 | Bajío por bioma, espuma que respira, anillos en los vados, nenúfares y juncos, orilla mojada (126) | Una **línea de espuma recta** cruza el río en el borde del vado y se lee como costura (`ia18_agua_cerca`). El lago de Megaazar es un óvalo perfecto (`mega_agua_agua`). Naval fuera (D-020): está bien así |
| **Edificios** | 4 | **6** | +2 | Fuera la maqueta (116: cercos con el kit, centro etíope de la IV, yerbal, asedio de Blender); obra que sube con andamio por material, daño en tres niveles y derrumbe (114); gramática de siluetas con prueba a ciegas 41 → **100 %** (118, 121); estandartes de tela y emblema (121); materiales, utilería y estandartes por edad (125); edificios nuevos de producción con modelo (127) | El **lof mapuche** son tres domos lisos sin textura que se leen como maqueta (`base_mapuches_e4_cerca`). El **cimiento** de la obra es una bandeja beige plana (`obras_cerca`). El color del equipo sigue en franjas anchas de muro (inca) y en techos (siamés). **Demasiadas banderas** en la IV (seis a ocho alrededor del centro mapuche: bosque de astas). Detalle de material todavía por debajo del AoE4 de cerca |
| **Unidades** | 4 | **5** | +1 | El color del equipo se lee en bloque en la batalla de 200 (`batalla200_cerca`); las llamas con pelaje (116); el asedio de Blender | **Misma silueta para todas las tropas** de un pueblo: el rojo inca es una figura pintada entera del color del equipo, sin faja ni escudo que la distinga. Los **proyectiles** (lanzas, flechas) son más largos que la gente. Los animales del corral (125) son bloques blancos sin textura (`base_mapuches_e1_cerca`). Es el ítem 14 de 110, sin empezar |
| **Efectos de combate** | 3 | **6** | +3 | Reservas de partículas con atlas propio (124): pólvora que se queda, polvo de carga, choque y galope, esquirlas, columna de humo con marca en el minimapa, estelas de lejos; sacudida y destellos con llave (113) | En la toma quieta la pelea se lee, pero el polvo es gris claro y parejo (bolas blancas, `batalla200_lejos`); falta el polvo que toma el color del suelo y algo de escala en el humo del choque grande |
| **Luz y posproceso** | 6 | **6** | = | Sin trabajo propio | La **bruma dorada siamesa** con el zoom abierto lava toda la toma (`siluetas_ayutthaya_todo`). Falta el contacto oscuro al pie de los edificios que marca el AoE4 |
| **Clima y hora** | 6 | **6** | = | — | Igual que en 110: no invertir |
| **Niebla y bordes** | 3 | **7** | +4 | Pizarra de fábrica (C-161 b), borde blando y ancho que se mueve, lo no explorado parejo, minimapa del mismo color, peñascos con niebla (115) | Manchas grises borrosas dentro del negro (`niebla_frente`) y una **línea parda** donde termina el mapa (`niebla_borde`). Falta el óvalo de luz del explorador |
| **Vida ambiente** | 4 | **5** | +1 | Bandadas, humo de fogones, corral, polvo de viento, aldeano que acomoda (125) | Las **aves** son siluetas negras planas, grandes para la escala, que de quietas parecen sombras o un error (`base_tawantinsuyu_e4_lejos`). **Humo en todas las casas** a la vez: en el juego tardío la base parece incendiada (`ia30_base`). El corral blanco, arriba |
| **Cámara** | 6 | **7** | +1 | Aceleración y frenado, zoom al cursor, inclinación al alejar, vista panorámica, doble Espacio, seguir (126) | **El autor no la probó a mano** todavía; la nota sube a 8 si la mano la confirma |
| **Interfaz** | 6 | **6** | = | Emblemas en el puntaje y el observador (121), grilla igual en los seis con página «Más» (127), la Guía ya no se abre sola (116), relojes grandes y carteles de maravilla e hito de la IV | El **observador tapa el 12–15 %** de arriba y otro tanto abajo (`ia*_obs`). Sin transiciones ni tema pizarra (A15). **Íconos rosas** de recurso sobre las granjas (`ia18_base`), visto ya en `proceso/99` |
| **Respuesta y «jugo»** | 4 | **6** | +2 | Capa de foley por acción, orden inválida, polvo al salir la tropa, muertes sin quejidos, sacudida, realce de la mezcla (113) | Sin **voz** (C-126). La cuenta de recursos no «salta» |
| **Sonido** | 4 | **5** | +1 | 23 sonidos CC0, volumen de interfaz aparte, realce, aleteo (113, 125) | Sin voces; sin galope ni relincho reales; el rumor de batalla no crece con el tamaño; 1–4 pistas por pueblo |
| **Aprender a jugar** | 5 | **5** | = | Lecciones al día con el núcleo común (127) | La pregunta del jugador nuevo, **«¿voy ganando?»**, sigue sin respuesta en la partida, aunque desde `proceso/122` la IA calcula el **poder** de cada lado |
| **Fluidez** | 5 | **7** | +2 | 4v4 tardío en alto 8,7 → 27,8 fps y FFA de 8 6,1 → 35,6 (119); `tests/fps_tardio.sh` como control | El peor cuadro (350–500 ms), el SSAO en alto (4–5 ms), y `fps_tardio` sin volver a correr con la GPU libre después de 125 |
| **Promedio** | **4,6** | **5,9** | **+1,3** | | |

**Menú** (fuera del promedio, como en 110): 7 → **7**. La partida personalizada suma la columna de emblemas sin romper el papel (`menu_partida_emblema`).

**Silueta de lejos.** Resuelto en edificios: la prueba a ciegas pasó de 10 a 24 de 24 (118) y la seguridad de 2,33 a 2,92 (121), con el mismo lenguaje de papeles en los seis pueblos (127). Lo que queda de silueta está en las **tropas**.

### Lo que más subió y lo que no se movió

- **Subió:** la niebla (+4), los efectos (+3) y lo que se ve en todas las pantallas (suelo, agua, edificios, fluidez: +2 cada uno). Es exactamente lo que 110 pidió primero.
- **No se movió:** vegetación, luz, interfaz y aprender a jugar; las unidades y el sonido subieron solo un punto. Las cinco son las áreas que ahora **más separan** la captura nuestra de una del AoE4.

## 3. Los cinco problemas que más se ven ahora

1. **Las tropas iguales.** Con el resto de la toma ordenada, la figura pintada entera de un color es lo que más delata. Es el ítem más caro y el que más se nota en las peleas, que son el corazón del género.
2. **Lo nuevo que delata** (cada uno barato, juntos bajan una nota entera): tierra húmeda casi negra, aves negras planas, humo en todas las casas, corral blanco, lof de domos lisos, plaza siamesa saturada, la línea del vado, la línea del borde del mapa, los íconos rosas, la bruma siamesa de lejos.
3. **El pasto de matas altas.** Es lo que más se ve de cerca en las seis bases.
4. **El observador que tapa** y la interfaz sin transiciones: la pantalla que van a ver los que miren una partida.
5. **Sin voz ni «¿voy ganando?».** Lo que el jugador nuevo nota en el primer minuto (respuesta) y en el minuto 20 (lectura).

## 4. El panel competitivo

Datos: `proceso/122` (sin reloj, con rendición; normal 180, expertos 90) y `proceso/127` (el núcleo de producción común; los mismos torneos). Metas de `docs/diseno/32`.

| Medida | `proceso/99` (base de 6,6) | `122` | **`127` (último)** | Meta |
|---|---|---|---|---|
| Finales | reloj 76 / sitios 67 % | rendición 95 · 82 % | **rendición 98 · 82 %** (expertos: maravilla 11, sitios 4, conquista 1, tope 1) | ninguna forma > 45 % sin contar la rendición |
| Duración (mediana, Q1–Q3) | 30:00 (tope) · 36:42 | 36:50 · 32:00 | **37:15 (28:10–45:30) · 35:20 (26:30–46:37)** | 25–35, rango ≥ 15 |
| Terminan antes del 30 | — | 29 · 41 % | **28 · 37 %** | hay partidas cortas |
| Remontadas (atrás al 15 y gana) | 22 · 23 % | 33 · 40 % | **31 · 27 %** | ≥ 30 % |
| Gana el de más poder al 20 | — | 79 · 76 % | **82 · 74 %** | (predictor nuevo) |
| Gana el de más tropa al 20 | — | 67 · 80 % | — | — |
| Pueblos, IA normal | 43–61 % | 38–57 % | **42–55 %** (Palmares 42) | 40–60 % |
| Estilos, expertos | 40–64 % | 27–60 % | **33–60 %** (rush 60, tortuga 33) | ninguno > 65 % |
| Pueblos, expertos | 42–66 % | 42–67 % | 27–75 % **con sesgo** (R9: 12–18 partidas y solo contra dos pueblos) | 35–65 % |
| II · primera escaramuza | 6:20 · 6:22 | 5:14 · — | **5:05–5:16** · 4:39–5:34 (117) | AoE4 4:18–4:40 · 1:20–4:50 |

**V:** «Lo de la rendición es lo mejor que pasó desde el 99: ya no termina el reloj, termina el que no ve cómo volver, como en la escalera. Los expertos en 35 minutos están entre la escalera y las profesionales. Y el núcleo común se nota en la lectura: todos tienen campo de tiro y taller, sé qué esperar de cada base.»
**A:** «La banda de pueblos es la más angosta que tuvimos con la normal, 42–55. Entre expertos no la puedo leer: el torneo sigue sesgado (R9). Y las remontadas de los expertos bajaron de 40 a 27 con 127: las partidas largas se van a la maravilla (de 3 a 10 de 90). No es grave, pero es la señal de que falta un cierre en el juego tardío que no sea esperar.»
**A:** «El predictor nuevo es el bueno: el de más **poder** al 20 gana 74–82 %. Es alto, como en el AoE4, pero ya mide calidad y no cantidad. Y lo tenemos calculado: hay que mostrarlo.»
**V:** «El techo de habilidad no se movió: la micro es la de siempre (R3) y la IA inca sigue sin usar sus caminos (M2).»

### Vara competitiva (0 a 10, como `proceso/87` y `99`)

| Área | 99 | **Ahora** | Por qué |
|---|---|---|---|
| Diversidad de estrategias | 8 | **8** | Estilos 33–60 %, pueblos 42–55 %; el IDE no se volvió a medir desde 99 |
| Contadores y contrajuego | 6 | **7** | El hostigador bajó de 64 a 50 %; la rendición por **poder** (calidad contra la mezcla) mide que la mezcla importa; el núcleo común hace legible qué entrena cada uno |
| Información y scouting | 6 | **6** | Sin cambios de juego (los emblemas son identidad) |
| Control del mapa | 7 | **7** | Los sitios ya no cierran la partida (4 %) pero pesan en el poder; el Megaazar suma mapas que no se planean |
| Techo de habilidad | 6 | **6** | La cámara mejora la mano; la micro y la IA de combate siguen igual |
| Ritmo y decisiones | 6 | **7** | La II a las 5:05–5:16 (a 40 s del AoE4), escaramuza antes de las 5 entre expertos, duración con rango de 17–20 minutos |
| Asimetría | 7 | **7** | Normal 42–55 %; expertos sin leer por el sesgo; Palmares 42 % y su arquero en el campo de tiro (R10) |
| Varianza | 7 | **7** | Remontadas 31 % (normal) y 27 % (expertos, bajó de 40) |
| **Promedio** | **6,6** | **6,9** | Meta 7,5 (hito 4) |

### Pilares de `docs/diseno/32` (1 a 5)

| Pilar | 99 | **Ahora** | Lo medido |
|---|---|---|---|
| P1 Economía con disyuntivas | 3 | **3** | El gult arreglado (R8); el Megaazar trae vetas ricas al medio o lejos (N7 en parte) |
| P2 Funciones y contadores | 3 | **3** | El núcleo común aclara los papeles; el de más poder al 20 gana 74–82 % |
| P3 Objetivos de mapa | 3 | **3** | Sitios 4 % de los finales entre expertos; la maravilla sube a 11 % |
| P4 Pueblos que cambian el cómo | 4 | **4** | Banda angosta; la etapa 4 (firmas) sin empezar |
| P5 Hitos que fijan el plan | 4 | **4** | Aty guasu arreglado (R1); Kraal 61 %, Wat 14 % entre expertos (R4) |
| P6 Tempo y ventanas | 2 | **3** | La II barata (117) y el acoso temprano (103): la II a las 5:05, el primero en la III gana 52 % |
| P7 Defensa contra la agresión | 3 | **3** | Hostigador 50 %, rush 60 % (el más alto) |
| P8 Remontadas | 2 | **3** | 31 % con la normal (meta cumplida); 27 % entre expertos |
| P9 Modos y victorias | 2 | **2** | La rendición es un final real, pero sigue un solo modo; la maravilla es el 65 % de lo que no termina por rendición entre expertos (11 de 17) |
| P10 Mapas | 2 | **3** | Megaazar y Megaazar de tierra (123) con 265–271 recetas distintas en 300 tiradas; falta medir si el estilo ganador cambia por mapa (hito 3) |
| P11 Información | 3 | **3** | Sin cambios |
| P12 Micro | 3 | **3** | Sin cambios (R3) |
| P13 Momentos y relato | 3 | **3** | «GG» y la rendición con causa, columna de humo en el minimapa, carteles de maravilla e hito; sin informe de la repetición |
| **Promedio** | **2,8** | **3,1** | |

**Hito 3 de `diseno/32`:** duración 25–35 (normal 37:15, expertos 35:20: casi), rango ≥ 15 (**sí**), partidas cortas (**sí**: 28–37 % terminan antes del 30), tope < 5 % (**sí**, 1 %), ninguna forma > 45 % sin contar la rendición (**no**: la maravilla, 11 de las 17 partidas de expertos que no terminan por rendición), el estilo ganador distinto en 3 de 5 mapas (**sin medir**). Tres de seis.

## 5. Hoja de ruta: 12 etapas por impacto sobre esfuerzo

Esfuerzo: **C** (un día de agente), **M** (dos a cuatro), **L** (una semana o más). **[autor]** marca lo que necesita al autor. «Imagen» no toca el hash; «sim» lo cambia y pide torneo (por hito, no por cambio).

| # | Etapa | Tipo | Impacto | Esfuerzo | Autor |
|---|---|---|---|---|---|
| 1 | Lo que delata | imagen | Alto | C–M | — |
| 2 | Tropas que se distinguen, con el kit | imagen | Muy alto | M | — |
| 3 | «¿Voy ganando?» y el primer partido | interfaz | Alto | C–M | — |
| 4 | Prueba cerrada con gente | todo | Muy alto | C (técnico) | **[autor]** VPS, testers, dinero |
| 5 | Firmas (etapa 4 de lo común y lo propio) con el torneo sin sesgo | sim | Alto | L | C-166 y las firmas pendientes |
| 6 | Pasto, borde del monte y luz de contacto | imagen | Medio–alto | M | — |
| 7 | Observador e interfaz: fajas bajas, transiciones, tema pizarra | interfaz | Medio | M | **[autor]** decir si quiere el tema |
| 8 | Micro e IA de combate (R3 + M2) | sim | Medio–alto | M–L | — |
| 9 | Voces y sonido de batalla | sonido | Medio–alto | M | **[autor]** C-126, hablantes o permiso para voces sintéticas, Freesound |
| 10 | Mapas que preguntan, medido (hito 3) | sim | Medio | M | — |
| 11 | Fluidez: peor cuadro, SSAO, control con la GPU libre | técnico | Habilitante | C | — |
| 12 | Tropas con mallas nuevas | imagen | Alto | L | **[autor]** créditos de Meshy (quedan 48) o dinero |

### 1 · Lo que delata (C–M)
- **Meta**: ninguna de las cosas de §3.2 en una partida normal. Cada una es un dato o un ajuste chico:
  - tierra húmeda con valor más alto y borde mezclado (`ambiente.json → mosaico`);
  - aves más chicas, con tono del bioma y sombreado, y solo en vuelo (`vida_ambiente.json`);
  - humo en **una de cada tres o cuatro** casas, con tope por pantalla;
  - corral con modelo o textura (o sacarlo hasta tenerlo);
  - el lof mapuche con material (paja de ruka, como las rukas de la base);
  - plaza siamesa con variación de ladrillo y menos saturación;
  - la espuma del vado que siga la orilla y no una recta; la línea parda del borde del mapa en la niebla;
  - los íconos rosas de recurso sobre las granjas, más chicos o solo con la granja elegida;
  - la bruma siamesa que baje con el zoom abierto;
  - menos estandartes alrededor de los centros (tope por edificio).
- **Cómo medir**: las mismas tomas de esta carpeta, antes y después (`tools/brecha_capturas.sh`), y `medir_imagen.py` (que la saturación vuelva a 0,40–0,42).

### 2 · Tropas que se distinguen, con el kit (M)
- **Meta**: lancero, guerrero, tirador, jinete y asedio que se reconozcan en grises a zoom de juego, sin créditos. Prueba a ciegas como la de 118 (meta ≥ 90 %).
- **Cómo**: piezas de Blender por papel sobre el esqueleto de KayKit (escudo grande, lanza larga, arco o honda visibles, tocado alto para la élite), y el color del equipo **en faja, escudo y tocado**, no en todo el cuerpo (máscaras de `tools/mascara_equipo_3d.py`). Los proyectiles a la escala de la gente (`vista_combate.json → proyectiles`).
- **Autor**: nada. Las mallas nuevas, en la 12.

### 3 · «¿Voy ganando?» y el primer partido (C–M)
- **Meta**: una barra de poder comparado (la misma cuenta de `SimAIRendicion.poder`, que ya es entera y determinista) en el puntaje y en el observador, con la causa en palabras («su ejército te gana a distancia», «tu economía es el doble»); una lección de «leer la partida» en el Arte de la guerra; el pueblo fácil marcado al elegir (C-125 ya lo dio).
- **Por qué primero**: lo pidieron el jugador nuevo (`diseno/32`, N) y el analista; el cálculo existe desde 122. Sube aprender a jugar, P11 y P13 a la vez.

### 4 · Prueba cerrada con gente [autor] (C técnico)
- **Meta**: las primeras partidas de personas contra la IA y entre sí, con registro: qué hitos eligen los humanos (P5), si la IA normal es pareja, cuánto duran, qué no se entiende.
- **Qué falta del autor**: **crear el VPS** del relevo (Hetzner CX22, 4–6 USD por mes, C-102 c; guía en `proceso/44`, UDP 47900 de `proceso/82`), **conseguir testers** (amigos, comunidades de `docs/diseno/29`) y las claves de descarga de itch.io. Del lado de los agentes: `tools/publicar.sh --subir`, un formulario corto y la lectura de los registros.
- **Por qué tan arriba**: todas las notas de este documento son de un panel simulado; la vara de la etapa 4 de `diseno/32` («el jugador nuevo dice qué hace su pueblo») solo se cumple con gente.

### 5 · Firmas, con el torneo sin sesgo (L, sim)
- **Meta**: la etapa 4 de `docs/diseno/33` (la leva de Ayutthaya y la junta del malón, R7; las filas 37, 38 y 45), con **R9** primero (`torneo_estilos --por=6` o los dos primeros pueblos rotando) y **R10** (Palmares 42 %, remontadas entre expertos 27 %, maravillas).
- **Metas medibles**: hito 4 de `diseno/32` (cada pueblo con 3 estilos ≥ 40 %, pueblos entre expertos 35–65 % sin sesgo).
- **Autor**: C-166 (empalizada inca) y las firmas que siguen abiertas.

### 6 · Pasto, borde del monte y luz de contacto (M)
- **Meta**: alfombra de pasto corto con manchas de flores en lugar de matas altas; borde del monte con matas, troncos caídos y ocres; pasto que se aplasta al pasar tropa; contacto oscuro al pie de edificios y piedras.
- **Riesgo**: costo en el preset bajo; correr `tests/fps_tardio.sh`.

### 7 · Observador e interfaz [autor] (M)
- **Meta**: las dos fajas del observador en la mitad de alto (o plegables), paneles que entran con un fundido corto, cartel central de edad para el jugador (como el del observador), cuenta de recursos que salta, y un **tema pizarra** opcional (A15) si el autor lo quiere.

### 8 · Micro e IA de combate (M–L, sim)
- **Meta**: R3 (foco, kiteo, lanceros adelante, retirar heridos) y M2 (la IA inca usa, repara y corta caminos). Sube el techo de habilidad y P12. Torneo del hito al final.

### 9 · Voces y sonido de batalla [autor] (M)
- **Meta**: voces breves al elegir y ordenar (C-126 b), galope y relincho reales, pisadas de la marcha, rumor de batalla que crece con el tamaño, más pistas por pueblo.
- **Autor**: C-126 respondió b) y preguntó si se pueden **crear con IA**. Hace falta decidir: hablantes con consentimiento y crédito (después de C-74) o voces sintéticas revisadas por hablantes; y la clave de Freesound (`FREESOUND_API_KEY`). Si se paga a actores o músicos, es dinero del autor.

### 10 · Mapas que preguntan, medido (M, sim)
- **Meta**: el hito 3 de `diseno/32` medido: el estilo que más gana, distinto en al menos 3 de los 5 mapas con pregunta y en los dos Megaazar; ninguna forma de terminar (sin la rendición) arriba del 45 %.

### 11 · Fluidez (C)
- `tests/fps_tardio.sh` con la GPU libre (después de 124, 125 y 126), el peor cuadro de 350–500 ms al publicar y el SSAO de 4–5 ms en alto. Antes de las etapas 2, 6 y 12, que suben el costo.

### 12 · Tropas con mallas nuevas [autor] (L)
- **Meta**: los ~23 soldados de prioridad alta de `docs/catalogo-3d.md` con malla propia (receta: Meshy solo malla, rig propio).
- **Autor**: quedan **48 créditos de Meshy** (C-107: unos 30 por modelo con tocado): alcanzan para uno o dos. Las ~23 mallas piden comprar créditos, o aceptar el pipeline local (Hunyuan3D) con menos calidad. La 2 da la mayor parte de la lectura sin gastar.

## 6. Lo que sigue sin convenir

Lo mismo que en 110: clima y ciclo de día en partida, sangre de fábrica, más pueblos o piezas únicas antes de cerrar las firmas, y subir el detalle sin pasar `tests/fps_tardio.sh`. Además: **no sumar más vida ambiente ni más estandartes** hasta que la etapa 1 les ponga tope; ya son ruido en el juego tardío.

## 7. Cómo volver a medir

El lote de esta revisión está en `proceso/129-revision/README.md` (§ «Cómo se sacaron»). La hoja de contacto, con `proceso/129-revision/hoja.py`.

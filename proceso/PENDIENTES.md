# Pendientes

Lo que dejaron como deuda las etapas 100 a 116, junto, con una recomendación de orden. Se actualiza cuando una etapa cierra algo o deja algo nuevo. Lo que está en curso va en [`EN-CURSO.md`](EN-CURSO.md); las decisiones del autor, en [`CONSULTAS.md`](CONSULTAS.md).

**Última actualización:** 2026-12-18
**Última actualización:** 2026-12-19 (127 terminada)
**Última actualización:** 2026-12-19 (129: hoja de ruta nueva, sección 0; reemplaza la recomendación de orden de abajo)
**Última actualización:** 2026-12-19 (130: H1 hecha)

## 0. Hoja de ruta de la segunda revisión (de `129`)

La revisión de `proceso/129` ([análisis](../docs/analisis/brecha-aaa-2.md)): **AAA 4,6 → 5,9**, **competitivo 6,6 → 6,9**, pilares 2,8 → 3,1. Las etapas, por impacto sobre esfuerzo. Lo de las secciones 1 a 5 que sigue abierto entra acá donde se indica.

| # | Etapa | Toma de | Impacto | Tamaño | Autor |
|---|---|---|---|---|---|
| H1 | ~~**Lo que delata**~~ **Hecha en `130`** (queda: repetir la prueba a ciegas de `118` con el lof nuevo, [verificar] aves y pelajes, medir la saturación de las 12 bases): tierra húmeda casi negra, aves negras planas, humo en todas las casas, corral blanco, lof mapuche de domos lisos, plaza siamesa saturada, espuma recta del vado, línea del borde del mapa en la niebla, íconos rosas sobre las granjas, bruma siamesa de lejos, tope de estandartes | A11, P5, nuevo | alto | C–M | — |
| H2 | **Tropas que se distinguen, con el kit**: piezas de Blender por papel sobre KayKit, color del equipo en faja, escudo y tocado (no en todo el cuerpo), proyectiles a escala; prueba a ciegas ≥ 90 % | A14 (parte sin créditos), A7 | muy alto | M | — |
| H3 | **«¿Voy ganando?»**: barra de poder comparado con la cuenta de `122` y su causa en palabras, lección de leer la partida | nuevo | alto | C–M | — |
| H1 | **Lo que delata**: tierra húmeda casi negra, aves negras planas, humo en todas las casas, corral blanco, lof mapuche de domos lisos, plaza siamesa saturada, espuma recta del vado, línea del borde del mapa en la niebla, íconos rosas sobre las granjas, bruma siamesa de lejos, tope de estandartes | A11, P5, nuevo | alto | C–M | — |
| H2 | ✅ **hecho en `131`** (prueba a ciegas 79 → 100 %; quedan los proyectiles a escala y la honda en alto) · **Tropas que se distinguen, con el kit**: piezas de Blender por papel sobre KayKit, color del equipo en faja, escudo y tocado (no en todo el cuerpo), proyectiles a escala; prueba a ciegas ≥ 90 % | A14 (parte sin créditos), A7 | muy alto | M | — |
| H3 | ✅ **hecho en `131`** (barra del jugador con la niebla y tira del observador; queda la lección «leer la partida») · **«¿Voy ganando?»**: barra de poder comparado con la cuenta de `122` y su causa en palabras, lección de leer la partida | nuevo | alto | C–M | — |
| H4 | **Prueba cerrada con gente**: versiones con `tools/publicar.sh --subir`, relevo en el VPS, formulario y lectura de registros (qué hitos eligen las personas) | — | muy alto | C | **sí: crear el VPS (4–6 USD/mes), conseguir testers, claves de itch.io** |
| H5 | **Firmas** (etapa 4 de lo común y lo propio): R7, filas 37, 38 y 45; antes R9 (torneo sin sesgo) y R10 (Palmares, remontadas de expertos, maravillas) | R7, R9, R10, P4 | alto | L | C-166 |
| H6 | Pasto corto con flores, borde del monte sucio, pasto que se aplasta, contacto oscuro al pie | nuevo | medio–alto | M | — |
| H7 | Observador con fajas más bajas, transiciones, cartel de edad para el jugador, cuenta que salta, tema pizarra opcional | A15 | medio | M | decir si quiere el tema |
| H8 | Micro e IA de combate | R3, M2 | medio–alto | M–L | — |
| H9 | Voces breves, galope y relincho, pisadas, rumor de batalla que crece, más música | A13 | medio–alto | M | **sí: C-126 (hablantes con consentimiento o voces sintéticas revisadas), `FREESOUND_API_KEY`; dinero si hay actores o músicos** |
| H10 | Mapas que preguntan, medido: estilo ganador por mapa (5 con pregunta y los dos Megaazar), ninguna forma de terminar sin la rendición > 45 % | nuevo (hito 3) | medio | M | — |
| H11 | Fluidez: `fps_tardio` con la GPU libre, peor cuadro, SSAO | A12, A9, T7 | habilitante | C | — |
| H12 | Tropas con mallas nuevas (~23) | A14 | alto | L | **sí: créditos de Meshy (quedan 48, uno o dos modelos) o dinero** |

**Orden recomendado:** H1, H2 y H3 en paralelo (imagen e interfaz, no tocan el hash); H11 antes de fusionar H2 y H6; H5 es lo siguiente de la simulación (con R9 primero); H4 en cuanto el autor cree el VPS. H9 y H12 cuando el autor conteste.

## 1. Mecánicas (de `111 · Revisión de mecánicas`)

| # | Pendiente | Tamaño | Autor |
|---|---|---|---|
| M1 | ~~**Torneo de balance**~~ **hecho en `117`** (normal 180: pueblos 45–60 %; expertos 90: estilos 30–63 %, pueblos 44–72 %). Era el torneo de lo que cambió el 2026-12-10: camino por edad (+25 a +45 %, banda ancha, curación en la IV), potirõ (×2,48 con 4), Iglesia, Mocambo de guerra, Remonta, Qollqa, sitios separados (105) y remontadas (103) | M (solo CPU) | — |
| M2 | **La IA inca casi no usa el camino**: lo traza como conector, no como ruta al frente y a los sitios (2 rutas en 15 min); no repara tramos rotos; el rival nunca los corta | M | — |
| M3 | ~~**El sigilo es invisible**: ni el dueño ve que su gente está oculta. Un velo sutil sobre la figura~~ hecho en `120` (velo de hojas, solo dueño y aliados) | C | — |
| M4 | ~~Escalinatas del camino en las laderas (III y IV) sin pintar~~ hecho en `120` | C | — |
| M5 | Detalles: `cantidad_pct` solo vale para granjas nuevas; la trepanación no vale con el pisotón ni el daño de área | C | — |

## 2. Remontadas (de `103`, sin fusionar)

| # | Pendiente | Tamaño | Autor |
|---|---|---|---|
| R1 | ~~**Regresión guaraní**~~ cerrada en `117` y **en `127`**: el camino del Aty guasu ganaba 22 de 27 con la normal y 12 de 14 entre expertos (un arquero gratis cada 40 s); con uno cada 90 s y la emboscada +10 %, guaraníes expertos 67 → **56 %** y normal 52 % | — | — |
| R2 | Metas sin cumplir, medidas sin reloj (`122`): el de más edad al final gana el 97 % (normal) y 96 % (expertos), el de más ejército (máximo) el 95 y 88 %; **remontadas 33 y 40 % (cumplen)**. Sin reloj, la edad y el ejército *al final* miden el final (el que pierde termina sin nada): conviene que la meta mire un minuto fijo, donde la tropa al 20 gana el 67 % (normal) y el **poder** al 20 el 79 %. La carga temprana ya no: 77 → 43 % (`117`). Entre expertos el boom quedó en 27 % y Etiopía sube a la II a las 5:39 sin el rush (era 5:02) | L | — |
| R3 | La micro en la pelea (foco, kiteo, lanceros adelante, retirar heridos): el punto de reunión ya está, el intercambio no mejoró | M | — |
| R4 | Kraal real 75 → 61 % y Wat 0 → 14 % entre expertos (`117`); con la normal 50 y 54 %. El Wat sigue flojo entre expertos | C | — |
| R5 | ~~C-162~~ contestada (c) y **hecha en `122`**: `tests/torneo.gd` y `tools/torneo_estilos.gd` sin reloj, con tope de 90 min contado aparte («tope») | — | — |

| R6 | ~~**Rendirse como los jugadores reales**~~ **hecho en `122`** (D-044): toda IA se rinde cuando su poder (ejército por calidad contra la mezcla rival, economía, edad) queda debajo del 40 % con 4 puntos de «partida perdida» durante 3 minutos y no sube; aguante por estilo, en equipo solo si el equipo entero está perdido, «GG» contra el jugador. Sin reloj terminan por rendición el 95 % (normal) y el 82 % (expertos), con mediana de 37 y 32 minutos (AoE4: 25–26 en la escalera, 37 en las profesionales). Queda: **Etiopía 38 % con la normal** (R8) | — | — |
| R8 | ~~**Etiopía 38 % con la normal sin reloj**~~ **hecho en `127`**: su ingreso era el único que bajaba después del minuto 15 (8–11 aldeanos en la arcilla, granjas a la mitad: el motor no los liberaba); el gult rinde 24 (era 17) y llega a 5 en la III y 7 en la IV: **37 → 52 %** | — | — |
| R9 | **El torneo de expertos está sesgado** (`127`): con `--por=2` el primer pueblo es siempre Ayutthaya o Etiopía, así que guaraníes, mapuches, Palmares y el Tawantinsuyu juegan 12–18 partidas y solo contra esos dos (en `127`: Tawantinsuyu 75 % en 12, Palmares 27 % en 15). Pasar a `--por=6` con menos mapas, o rotar los dos pueblos | C | — |
| R10 | Entre expertos, **remontadas 40 → 27 %** y **maravillas 3 → 10 de 90** (mediana 52:33) después de la etapa 2 (`127`); con la normal, remontadas 31 % (en la meta). **Palmares 42 %** con la normal, el más bajo: pierde con guaraníes (3 de 12) y mapuches (4 de 12) desde que su arquero necesita el campo de tiro | C | — |

## 3. Lo común y lo propio (de `112`)

| # | Pendiente | Tamaño | Autor |
|---|---|---|---|
| P1 | **Aprobar el plan (C-148)** y las firmas por pueblo (C-149 a C-159). Sin eso no arranca ninguna de las 5 etapas | — | **sí** |
| P2 | ~~Etapa 1: sacar el ruido~~ **hecha en `117`** (D-042). Quedan la fila 45 (hoyo mapuche) y el asedio inca y guaraní de la fila 35, para la etapa 2 | — | — |
| P3 | ~~Etapa 3: siluetas~~ hecha en `118` (41 → 87 → 100 % en la prueba a ciegas). Queda: que el autor apruebe la hoja (C-163) | — | **sí** |
| P4 | ~~Etapa 2: el núcleo de producción común~~ **hecha en `127`** (D-045): los modelos de `118` conectados, el hondero de Palmares a su campo de tiro. Quedan: C-166 (empalizada inca), las filas 37 y 38 (galgueros, defensores de Suan Phlu) para la etapa 4, y el establo guaraní de `118` sin usar | — | **C-166** |
| P5 | Siluetas, lo que quedó: el armero se lee con menos seguridad que las dianas y el mástil; los toldos del mercado y el zócalo de los hitos (las otras dos señales del plan); la señal del mocambo queda adentro de su estacada doble; el granero guaraní ya está (`127`: el modelo del tapyi con la pila de grano; un modelo propio, a futuro) | C–M | — |

| R7 | **La leva de Ayutthaya** (C-140 a: los *phrai* por su *krom*, desde la III, pagada en alimento) y **algo parecido para los mapuches con el malón** (pedido del autor): la junta de los lof, por acuerdo y no por leva, con su propia forma. Va con la etapa 4 (firmas) | M | — |

## 4. Brecha AAA (de `110`, ítems 6 a 15 sin empezar)

| # | Ítem | Impacto | Tamaño | Autor |
|---|---|---|---|---|
| A12 | ~~Presupuesto de la vista tardía~~ **hecho en `119`** (4v4 alto 8,7 → 27,8 fps, FFA 6,1 → 35,6; control `tests/fps_tardio.sh`). Queda: el peor cuadro (350–500 ms al publicar), SSAO en alto (4–5 ms de GPU), impostores si el arte vuelve a subir las llamadas | habilitante | C | — |
| A6 | ~~Efectos de batalla que se leen~~ **hecho en `124`** (pólvora, polvo de carga, choque, galope y elefante, esquirlas, columna de humo con marca en el minimapa, vados, estelas de lejos; batalla de 200 con 1–3 % de costo). Queda: decir si el viento debería salir del bioma (`ambiente.json`) en lugar de uno común, y humo del cañón también en barcos si llegan | alto | M | — |
| A7 | Color del equipo en banderas y paños, no en techos enteros | alto | C | — |
| A9 | ~~La base que crece por edad y su utilería~~ **hecho en `125`** (materiales, plazas, utilería y estandartes por edad, por pueblo y en los datos). Queda: volver a correr `tests/fps_tardio.sh` con la GPU libre; fichas con cita de las reglas con [verificar] | alto | M | — |
| A8 | Cámara con peso (aceleración, zoom al cursor, inclinación al alejar) | medio | C | probar a mano |
| A10 | Agua y orillas (bajío turquesa, espuma, ondas en los vados) | medio | C–M | — |
| A11 | ~~Vida ambiente~~ **hecho en `125`** (bandadas, humo, corral, polvo, aleteo, aldeano con la utilería). Queda: bandadas más legibles en una toma quieta (hoy se leen en movimiento) | medio | C | — |
| A9 | La base que crece por edad y su utilería | alto | M | — |
| A8 | ~~Cámara con peso~~ **hecho en `126`** (aceleración y frenado, zoom al cursor, inclinación al alejar, vista panorámica, doble Espacio, seguir con I, «Suavizado de cámara» en Opciones). Queda: que el autor la pruebe a mano | medio | C | probar a mano |
| A10 | ~~Agua y orillas~~ **hecho en `126`** (bajío por bioma, espuma que respira, anillos en los vados, nenúfares y juncos densos, arena mojada o barro, reflejos por preset). Queda: nenúfares en los brazos quietos del delta (hoy toda el agua del delta es corriente) | medio | C–M | — |
| A11 | Vida ambiente (bandadas, humo de fogones, perros y aves de corral) | medio | C | — |
| A13 | Sonido completo: voces (C-126), Freesound | medio–alto | M | **sí** |
| A14 | Tropas que se distinguen por silueta (~23 mallas) | alto | L | **créditos de Meshy** |
| A15 | Tema de pizarra, transiciones, cartel central de edad | medio | M | decir si quiere |

## 5. Retoques que dejaron las etapas de arte

| # | Pendiente | De |
|---|---|---|
| T1 | ~~Senderos al minuto 2: se confunden con el pasto gastado del centro~~ hecho en `120` | 115 |
| T2 | ~~Granja: el lindero de cerca parece un murito; en el arrozal la canopia tapa el agua; las matas son tarjetas planas de muy cerca (tef)~~ hecho en `120` | 109 |
| T3 | ~~Granjeros: sin herramienta propia (chakitaqlla, hoz) y se deslizan entre puestos~~ hecho en `120` | 109 |
| T4 | ~~Ariete: de lejos es una caja marrón plana, sin detalle ni paño del equipo~~ hecho en `120` | 116 |
| T5 | ~~Centro etíope IV: chico y alto, se lee como torre~~ hecho en `118` (sala ancha) | 116 |
| T6 | ~~Andamio chico del recinto de Castilla que no aparece~~ hecho en `120` (bajo, a la altura del cerco) | 114 |
| T7 | Fps de las granjas en preset alto, a medir sin otra ventana en la GPU (en el 4v4 tardío van dentro de los 27,8 fps de `119`) | 109 |
| T8 | Tira de la tropa que sale y un video con sonido para escuchar la mezcla | 113 |
| T9 | Torre de Ayutthaya alta y fina; tienda de la alianza estirada; maravillas de ~50 mil triángulos | 100 |
| T10 | ~~`tests/control_cruza.gd` falla sin argumentos~~ hecho en `120` | 104 |

## Recomendación de orden

> Desde `129`, la que vale es la de la **sección 0**. Esta queda como historia.

1. ~~Cerrar el juego primero~~: **M1**, **R1** y **R4** hechos en `117` (y la etapa 1 del plan, P2). La **etapa 2** (P4) quedó hecha en `127`; lo siguiente de la simulación es la **etapa 4** (las firmas), con R9 (el sesgo del torneo de expertos) y R10 antes del torneo.
2. **En paralelo, lo que no toca la simulación:**
   - **A12** hecho (`119`). Cada etapa de arte corre `tests/fps_tardio.sh` antes de fusionar; si falla, `fps_partida --desglose` dice qué creció.
   - ~~**Retoques T1–T4, T6, T10 y M3–M4** en una sola etapa chica.~~ Hecho en `120`.
   - **A7 + A9** color del equipo y base que crece por edad (ojo: lo que dependa de las siluetas espera a P1).
3. **Después del torneo:** **M2** (la IA y el camino) y **R3** (micro en la pelea), juntos, porque los dos son la IA de combate.
4. **Cuando el autor conteste:** P2 y P3 (plan de lo común y lo propio), A13 (voces), A14 (créditos), A15 (tema oscuro).
5. **Después:** A6, A10, A11, A8.

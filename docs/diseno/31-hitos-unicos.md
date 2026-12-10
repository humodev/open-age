# 31 · Hitos únicos

> Pedido del autor (2026-12-09): «Los hitos para pasar de edad son medio débiles, todos parecen hacer lo mismo en cada civ; necesitamos mejoras específicas para cada civ.»
> Registro del trabajo, mediciones y panel: `proceso/87-hitos-unicos/README.md`. Decisión: D-038 (`04-decisiones.md`).
> Los números viven en `data/civs/<pueblo>.json → edificios_nuevos.<hito>` (regla 3 del índice); acá van la intención, el plan que abre cada uno y su base histórica.

## 1. Qué pasaba

De los 36 hitos, **32** tenían como efecto principal un porcentaje genérico: +10–25 % de recolección (9), +1–3 de ataque, armadura, vida o velocidad (18) o +25–30 % de vida de los edificios (5). Solo cuatro hacían algo del motor del pueblo (el parlamento, el puerto real, el Macaco y la misión). Y la IA elegía **siempre** el mismo de cada par (económico en la II y la IV, militar en la III; el estilo agresivo, siempre militar): 18 de los 36 no se levantaban nunca en el torneo.

## 2. Lo que hace un hito del AoE4 (estudio en `proceso/87`, con fuentes)

1. **Es un edificio útil**: entrena (el Council Hall es un campo de tiro que produce el doble de rápido), cura (la Abbey of Kings), dispara y aloja (el Kremlin, la Spasskaya), comercia (la Chamber of Commerce) o trae tropa sola (la escuela militar otomana).
2. **Los dos de cada edad abren planes distintos**: economía contra guerra, o defensa contra mapa.
3. **Se siente en la partida**: lo que entrena, lo que llega solo, el aura alrededor, el mercado que rinde.

## 3. Herramientas nuevas (todas en datos)

| Clave en el hito | Qué hace | Código |
|---|---|---|
| `estrategia` | El plan que abre: `economia`, `militar`, `defensa` o `mapa`. La tarjeta lo dice («Plan: …») y la IA elige con él | `SimAI._hito_type`, `reglas.ia_hitos` |
| `entrena_pct` | Lo que se entrena en el hito sale ese % más rápido | `Sim._update_building` |
| `genera` | `{unidad, cada_ms}`: llega una unidad sin costo cada tanto, si hay lugar en la población | `Sim._generate` |
| `aura.produccion_pct` | Los edificios propios cerca entrenan más rápido | `Sim._aura_production` |
| efecto `entrena_tipo_pct` | Un tipo de edificio entrena más rápido en todo el mapa | `mod entrena_t:<tipo>` |
| efecto `acogida_pct`, `saqueo_pct` | Palmares: la acogida cuesta menos; el saqueo de edificios rinde más fama | `SimMods._welcome`, `SimMods` (saqueo) |

Lo que ya existía y ahora usan los hitos: `aura` propia (recolección de un recurso, radio), `renta`, `conversion` (taller), `maximo_extra`, `guarnicion` y flechas, y los efectos de los saberes (motor, corral, arreo, relevo, emboscada, monte, potirõ, gult, altura, oficios, espinas, comercio, suai, río, costo de unidades y edificios). La regla C-76 a sigue: los bonos de combate de los hitos militares de la III y la IV valen en su aura.

## 4. Los 36

Eje: la tecla (Z economía, X militar) y el color de la tarjeta. Plan: la `estrategia`.

### Tawantinsuyu (mit'a, qhapaq ñan, chaski)

| Edad | Op. | Hito | Qué hace | Plan | Base histórica |
|---|---|---|---|---|---|
| II | A | Ushnu y plaza | Entrena runa y chaski (segundo centro); el motor de tejido rinde más | economía: boom | La plaza con el ushnu era donde se convocaba y repartía la mit'a (Hyslop, *Inka Settlement Planning*, 1990 [verificar]) |
| II | B | Pukara de frontera | Fortaleza adelantada con andanadas; la leva y los honderos salen más rápido y baratos | guerra: presión temprana | Los pukara de frontera, como los del Collasuyu y el norte (Hyslop 1990) |
| III | A | Qorikancha | Aura grande de alimento (chacras y andenes); los andenes cuestan la mitad | economía: chacras | Los ceques salían del Qorikancha y ordenaban tierras y aguas (Bauer, *The Sacred Landscape of the Inca*, 1998). Sigue en la III (C-40 b); no da combate |
| III | B | Kallanka real | Entrena toda la tropa inca más rápido; más velocidad en los caminos; la tropa sana sola | guerra: ejército móvil | Las kallanka alojaban a la tropa en el qhapaq ñan (Gasparini y Margolies, 1980) |
| IV | A | Aqllawasi | Gran taller: vuelve mit'a en riqueza; dos talleres de tejido más | economía: riqueza | Las aqlla tejían el cumbi del Estado (Murra, 1962) |
| IV | B | Espíritu Pampa | Reducto con guarnición; jinetes y arcabuces tomados, más baratos; la tropa cerca aguanta más | defensa: resistencia | Manco y sus hijos en Vilcabamba, 1537–1572 (Titu Cusi, 1570; Hemming, 1970) |

### Mapuches (movilidad, malón, lof y ruka)

| Edad | Op. | Hito | Qué hace | Plan | Base histórica |
|---|---|---|---|---|---|
| II | A | Nguillatuwe del rewe | Cría más rápida, corrales más grandes y uno más | economía: ganado | La rogativa por la abundancia del lof; no da combate |
| II | B | Malón del toqui | Entrena el weichafe montado; choque más rápido; más arreo | guerra: malón | El toqui convocaba el malón (Góngora Marmolejo, 1575) |
| III | A | Pewenal | Renta de alimento (piñones); relevo más fuerte; emboscada más fuerte | mapa: el monte | El piñón del pewen, reserva de invierno (Aldunate, 1996 [verificar]) |
| III | B | Kawellu | Entrena montados más rápido y suma un jinete cada tanto; el choque cerca aguanta más | guerra: caballería | La remonta de los caballos tomados y criados desde el siglo XVI (León Solís, 1991) |
| IV | A | Parlamento | Entrena conchavadores; renta; vende y comercia mejor; un corral más | economía: feria | Los parlamentos con agasajo y feria, desde Quilín (1641) (Zavala, 2015) |
| IV | B | Gran weichan | Lof, corrales y cuartel entrenan mucho más rápido; los incendiarios queman más | guerra: alzamiento | Curalaba y el alzamiento de 1598 (Rosales, c. 1674) |

### Guaraníes (rozas, la misión o el monte)

| Edad | Op. | Hito | Qué hace | Plan | Base histórica |
|---|---|---|---|---|---|
| II | A | Casa del karai | Potirõ más fuerte, rozas que duran más, aura de alimento y madera | economía: rozas | El karai convocaba el trabajo colectivo (Melià, 1986). Sin mbaraka en el modelo (C-74 a) |
| II | B | Aty guasu | Las aldeas aliadas mandan un arquero cada tanto; emboscada más fuerte | guerra: arcos | La asamblea de varias aldeas para la guerra (Montoya, 1639) |
| III | A | Pueblo de misión | Base fija con ganado, milicias y guarnición; comercio de yerba; abre la vía misión | economía: vía misión | Las reducciones y sus estancias (Wilde, 2009) |
| III | B | Monte libre | Entrena ka'aguygua; emboscada mucho más fuerte; la tropa sana junto al monte; abre la vía del monte | mapa: guerrilla | Los que siguieron libres en el monte (Susnik; Melià) |
| IV | A | Tava fortificada | Entrena ava; aloja y dispara; aura de recolección; +1 flecha en todo lo que dispara | defensa: pueblo armado | Los pueblos se defendían con su propia milicia (Ganson, 2003) |
| IV | B | Ñande retã | Guerreros, arqueros y lanceros mucho más baratos; cuartel y campo de tiro más rápidos | guerra: todo el pueblo | La defensa del territorio en la Guerra Guaranítica (Golin, 1998) |

### Etiopía (la corte que se muda, la amba, la sal)

La remonta baja a la II y el monasterio sube a la III: así cada edad tiene un hito de guerra y el monasterio no es militar (C-69).

| Edad | Op. | Hito | Qué hace | Plan | Base histórica |
|---|---|---|---|---|---|
| II | A | Iglesia | Los gult rinden más; aloja 10 | economía: gult | Las tierras de la iglesia y el gult (Crummey, 2000). Sin combate (C-69) |
| II | B | Remonta | Jinetes nobles más rápidos, más baratos y con más vida | guerra: caballería | Los caballos como tributo y la caballería noble (Pankhurst, 1961) |
| III | A | Monasterio | Renta de riqueza; mejoras de la III más baratas | economía: saber | Monasterios con tierras y escribas (Taddesse Tamrat, 1972). Se ve como Debre Damo (C-69); no da combate |
| III | B | Amba fortificada | Guarnición y andanadas; mucha más defensa en altura; armadura cerca | defensa: la altura | Wähni y las amba reales (Bruce, 1790); sin Debre Damo en la mecánica |
| IV | A | Recinto de Gondar | Capital fija que extrae más riqueza; los talleres cerca entrenan más rápido | economía: la corte asentada | Fasilides funda Gondar hacia 1636 (Pankhurst, 1982) |
| IV | B | Alianza con armas de fuego | Entrena mosqueteros y piezas; llega un mosquetero cada tanto; más baratos | guerra: pólvora | Las armas por Massawa y las alianzas (Pankhurst [verificar]) |

### Palmares (fama, mocambos)

| Edad | Op. | Hito | Qué hace | Plan | Base histórica |
|---|---|---|---|---|---|
| II | A | Macaco | Renta de fama; la acogida cuesta menos | economía: gente | El mocambo del rey (Blaer, 1645) |
| II | B | Mocambo de guerra | Entrena guerreros, flecheiros y zagaieiros más rápido; +1 de ataque; el saqueo da más fama | guerra: entradas | Las entradas contra engenhos (Gomes, 2005) |
| III | A | Ferraria grande | Oficios más rendidores; mejoras de la III más baratas; entrena espingardeiros | economía: oficios | La forja de los mocambos (Childs y Killick, 1993; Lara, 2021) |
| III | B | Cerca real en anillos | Guarnición y andanadas; espinas más dañinas; la tropa cerca, más armadura | defensa: aguantar | La cerca de palos, fosos y estrepes (relación de 1694 [verificar]) |
| IV | A | Pacto de Cucaú | +25 % de recolección, con la acogida a la mitad y la liberación a la mitad (C-68 a) | economía, con precio | El pacto de Gana Zumba, 1678 |
| IV | B | Guerra de Zumbi | Entrena y suma capitães cada tanto; la tropa cerca pega y aguanta más | guerra: rechazar el pacto | Zumbi rechaza el pacto (Lara, 2021) |

### Ayutthaya (elefantes, comercio, barrios)

| Edad | Op. | Hito | Qué hace | Plan | Base histórica |
|---|---|---|---|---|---|
| II | A | Wat Mahathat | Aura grande de alimento (arrozales); más suai | economía: arroz | Las tierras del wat (Baker y Pasuk, 2017). Sin imagen del Buda; no da combate |
| II | B | Kraal real | Chang suek más rápidos y baratos | guerra: elefantes | El *phaniat* y los establos reales (La Loubère, 1691) |
| III | A | Puerto real | Entrena cargadores; renta; comercio más rendidor; un elefante del rey más | economía: comercio | El Phra Khlang (Cushman, 1993) |
| III | B | Fortaleza de la isla | Guarnición y andanadas; edificios con más alcance; armadura junto al agua | defensa: el río | Pom Phet y las murallas de Krung Si Ayutthaya |
| IV | A | Junco de tributo | Renta de riqueza; más suai por elefante | economía: tributo | Las misiones de tributo a China (Sarasin Viraphol, 1977) |
| IV | B | Guardia extranjera | Compañías japonesas y portuguesas más rápidas y baratas | guerra: compañías | Japoneses y portugueses al servicio del rey (Cushman, 2000) |

## 5. La IA

`reglas.ia_hitos`: cada opción suma los puntos de la personalidad y del plan del estilo (`hitos_prefiere`), de la situación (amenazada, con ventaja, con pocos aldeanos) y un azar entero tomado de la semilla de la partida (no gasta el RNG). La elección queda al poner el cimiento. Sin estilo, cada opción sale entre un tercio y dos tercios de las veces.

## 6. Revisión histórica (quién y qué)

- Nada sagrado se volvió arma: el Qorikancha, el nguillatuwe, la iglesia, el monasterio y el wat dan solo economía. Lalibela sigue siendo un sitio neutral (C-69). La amba es Wähni, no Debre Damo.
- Se respetaron C-40 b (Qorikancha en la III), C-68 a (el Pacto de Cucaú y su precio), C-69 a y C-74 a (sin mbaraka).
- Quedan `[verificar]` los pasajes marcados en las tablas; van con las consultas de `docs/diseno/29`.

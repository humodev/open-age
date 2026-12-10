# 100 · Modelos mejores: murallas de verdad y los edificios duros

> **Pedido (2026-12-10):** «Veo aún muchos modelos que podrían estar mejor, con mejores modelos, texturas y materiales, sobre todo edificios. ¿Podemos generar localmente mejores murallas, por ejemplo, y edificios que aún no llegamos a hacer bien y están con modelos duros y feos?» Solo local, sin créditos de Meshy.

Equipo de arte (artista, prompter, historiador) con los historiadores revisando. **Solo imagen: el hash no cambia (827098674).**

## 1. Triage

Con las debilidades del catálogo (`docs/catalogo-3d.md`) y capturas nuevas de cerca de la base de cada pueblo y de los rivales de la IA (más abajo, el «antes» a la izquierda). Ordenados por lo que se ve en una partida:

| # | Pieza | Problema | Camino | Estado |
|---|---|---|---|---|
| 1 | Muros de pirca inca (y su puerta y torre) | caras planas con el dibujo pintado; lajas como tablones; la torre con almenas (prohibido en lo inca) | kit de Blender | hecho |
| 2 | Muro de la amba (Etiopía) | caja con dibujo de piedra | kit | hecho |
| 3 | Kamphaeng de ladrillo (Ayutthaya y Birmania) | ladrillo pintado, rojo plano, almenas de pirámide | kit | hecho |
| 4 | Jugol de Harar (Adal) | caja crema | kit | hecho |
| 5–8 | Empalizadas: troncos, palos mapuches, tacuara doble guaraní, estacada de Palmares | cilindros de 6 lados lisos, sin corte ni atadura | kit | hecho |
| 9 | Cercos de los recintos (≈ 100 entradas: pukaras, fortalezas, hitos y maravillas de 18 pueblos) | «muros, torres y puertas son mallas simples con color por vértice» | kit escalado (MultiMesh) | hecho para pirca, piedra fina, piedra parda, sillar, ladrillo encalado y visto, jugol, revoque colonial y toba |
| 10 | Torres y puertas de los recintos | cilindros y cajas | kit escalado | hecho |
| 11 | Piedra ajustada del Qorikancha | «se lee como sillería pareja, no poligonal» | kit «fina» (Voronoi) | hecho |
| 12 | Sala de adentro del Qorikancha | la kallanka con ventanas europeas | a mano en Blender | hecho |
| 13 | Casa colonial encalada (Castilla, Portugal, Francia, invasores) | cajas | a mano en Blender | hecho |
| 14 | Capilla colonial | cajas | a mano en Blender | hecho |
| 15 | Almacén colonial (6 pueblos) | Paint agrisó el encalado, caja simple | a mano en Blender | hecho |
| 16 | Lalibela | cajas en un foso pintado | a mano en Blender | hecho |
| 17 | Fortaleza de la isla (Ayutthaya) | Hunyuan de una vista | recinto armado con el kit (kitbash) | hecho |
| 18 | Maravillas inca y etíope estiradas a 4×4 | más altas que anchas | a mano en Blender | hecho (segunda tanda) |
| 19 | Rewe del malón y weichan | ruka agrandada | a mano en Blender | hecho (segunda tanda) |
| 20 | Mezquita de Harar (hito y maravilla de Adal) | sin mezquita | a mano en Blender | hecho (segunda tanda) |

Los tres pendientes piden modelos nuevos de cuerpo entero; se hicieron a mano en Blender en la segunda tanda (abajo).

## 2. Murallas y empalizadas: el kit

`tools/murallas/kit_murallas.py` (bmesh, sin nodos de geometría, determinista por semilla) arma cada estilo **piedra por piedra**:

- **Aparejos:** pirca (piedra de campo trabada, Voronoi irregular, más grande al pie), poligonal (la piedra ajustada inca: Voronoi con juntas de 3 mm y cara almohadillada), tosca (la amba: Voronoi achatado, piedra parda en barro), hiladas (sillares) y ladrillo.
- **Cada piedra:** el polígono se encoge por la junta, se bisela, se abomba con un anillo intermedio y un centro, con inclinación y salida propias según lo rústico; detrás, el núcleo hundido de la junta (barro o mortero) que se ve entre piedras.
- **Talud** (la pendiente hacia adentro) en el muro, las torres y los nudos; la torre redonda envuelve el aparejo.
- **Revoque gastado** (Ayutthaya, Harar, lo colonial): una piel con grosor sobre la piedra o el ladrillo, con huecos de borde irregular (grilla con vértices compartidos movidos con ruido), más caída al pie por la humedad, chorreado y canto oscuro; debajo solo se arman las piedras que se ven.
- **Remates:** lajas irregulares de plano (pirca, sin almenas), almenas toscas (amba), almenas con su tapa (sillar, colonial), bai sema en hoja (ladrillo) y redondas (jugol), con parapeto a los dos lados y el adarve visible.
- **Puertas:** trapecio con dintel monolítico (inca), arco con dovelas (amba, ladrillo, sillar), recta con viga (jugol); hojas de tablas con herrajes y clavos; paños del equipo en las dos caras.
- **Torres:** cuadradas o redondas, cornisa, saeteras (en lo inca, hornacinas trapezoidales y sin almenas), paños del equipo.
- **Empalizadas:** cada palo con anillos de corteza, punta de hachazos en madera clara (o corte recto en los palos mapuches, torcidos y atados con varas), tacuara con nudos y corte en bisel, ataduras, terraplén y estrepes.
- **Oclusión ambiental** horneada por vértice (24 rayos contra la pieza y el suelo) y multiplicada por el tono de cada piedra en el color por vértice.
- **Piezas por estilo:** tres variantes de medio tramo (0,5) y de medio tramo diagonal (0,7071), nudo, puerta y torre. Un GLB por estilo (`assets/generados/murallas/`); **los LOD los genera el importador de Godot**.

En el juego (`src/game/muralla_kit.gd`) se mantiene la lógica de uniones de `Piezas` (tramo, esquina, T, punta, diagonal, puerta, torre). Cada pieza es una **malla compartida**: el apoyo en el suelo va en el sombreador (`kit_muro.gdshader`): cada vértice sube lo que sube el terreno en el comienzo, el medio y el fin del tramo (uniformes por instancia), y la obra achica el alto. No se arma ningún vértice en GDScript. El sombreador pone el color del estilo (de `arte_edades.json → muros`), la capa de material real de proceso/93 en triplanar (piedra, barro, adobe, revoque, troncos, caña, tela), mugre al pie y el color del equipo en los paños.

En los recintos (`recintos.gd`) el contorno se junta en tramos del largo que guarda la proporción de las piedras, con un nudo en cada quiebre, y todo va en una MultiMesh por pieza; la puerta y las torres del kit se escalan al vano y al radio del recinto. Sin banderas ni faja, la puerta y las torres van **sin paños** (lo sagrado no lleva color). El color del material del recinto tiñe la piedra.

**Interruptores de una línea:** `data/arte_kit_murallas.json → activo` (todo), `graficos.json → efectos.<preset>.murallas_kit` (el bajo sigue con los muros de proceso/64), `recintos.por_material` (cada material de recinto).

![Pirca inca: antes y después](img/cmp_muros_tawantinsuyu.jpg)
![Muro de la amba](img/cmp_muros_etiopia.jpg)
![Kamphaeng de Ayutthaya](img/cmp_muros_ayutthaya.jpg)
![Jugol de Harar](img/cmp_muros_adal.jpg)
![Palos mapuches](img/cmp_muros_mapuches.jpg)
![Tacuara doble guaraní](img/cmp_muros_guaranies.jpg)
![Estacada de Palmares](img/cmp_muros_palmares.jpg)
![Troncos (tupíes)](img/cmp_muros_tupies.jpg)

## 3. Los edificios flojos

`tools/murallas/arquitectura.py`, con las mismas piezas del kit (piedra biselada, revoque gastado, AO), hecho a mano para la arquitectura que los generativos no dan:

- **Casa colonial:** adobe bajo el encalado gastado, zócalo de piedra, techo de teja de canal y cobija con tablazón y grosor, alero, caballete, hastiales, puerta de tablas con herrajes, ventanas con reja y alféizar, toldo del equipo, banco y cántaro. Entra por el prop `casa_colonial` (todas las casas coloniales).
- **Capilla:** encalada, contrafuertes, puerta en arco, ventanas altas, espadaña con dos campanas y cruz de hierro. Prop `capilla`, sin color del equipo.
- **Almacén colonial:** largo, portón de dos hojas abierto, cajones y bolsas, paño del equipo. Recinto `colonial_almacen_kit` (el depósito de los seis pueblos coloniales).
- **Lalibela:** la iglesia en cruz griega tallada en la toba (zócalo de tres escalones, dos hileras de ventanas, la cruz escalonada del techo) y la roca alrededor que forma el foso: la iglesia queda al ras de la roca, como Bete Giyorgis. Recinto `neutral_lalibela_kit`.
- **Sala del Qorikancha (`kancha_sala`):** piedra ajustada poligonal con talud, puertas y hornacinas trapezoidales, sin ventanas, techo de ichu empinado y grueso con el borde deshilachado. En `tawantinsuyu_qorikancha_kit`, con el muro en D de piedra fina del kit.
- **Fortaleza de la isla:** un pom de seis lados de ladrillo encalado con bai sema y seis baluartes del kit, cañones, la orilla con dos barcas, el cuartel y el polvorín (`ayutthaya_fortaleza_rio_kit`).

Cada uno se conecta con un renglón: `data/civs/<pueblo>.json → estilo.modelos` (depósito, qorikancha, fortaleza_rio), `data/arte_base.json → modelos_neutrales.sitio_lalibela` y `data/arte_kit_murallas.json → modelos.<nombre>.prop`.

![Casa y almacén coloniales de cerca](img/cerca_colonial.jpg)
![Qorikancha y Lalibela](img/cmp_nuevos_1.jpg)
![Fortaleza de la isla y la base de Castilla](img/cmp_nuevos_2.jpg)

## 4. Antes y después por pueblo

Bases completas en la edad IV (izquierda antes, derecha después):

![Tawantinsuyu](img/cmp_bases_tawantinsuyu.jpg)
![Mapuches](img/cmp_bases_mapuches.jpg)
![Guaraníes](img/cmp_bases_guaranies.jpg)
![Etiopía](img/cmp_bases_etiopia.jpg)
![Palmares](img/cmp_bases_palmares.jpg)
![Ayutthaya](img/cmp_bases_ayutthaya.jpg)

Rivales de la IA:

![Castilla](img/cmp_rivales_castilla.jpg)
![Portugal](img/cmp_rivales_portugal.jpg)
![Adal](img/cmp_rivales_adal.jpg)
![Birmania](img/cmp_rivales_birmanos.jpg)
![Chankas](img/cmp_rivales_chankas.jpg)
![Tupíes](img/cmp_rivales_tupies.jpg)

Dos colores de equipo (violeta):

![Tawantinsuyu y Ayutthaya en violeta](img/cmp_colores.jpg)

## 5. Notas de los historiadores

- **Inca:** sin almenas en ningún lado; la torre de pirca remata con lajas y la de antes las tenía (se sacan). Las aberturas de las torres son hornacinas trapezoidales. Piedra ajustada poligonal solo en lo estatal (Qorikancha); la pirca común es piedra de campo. La sala del Qorikancha sin ventanas y con techo de ichu.
- **Etiopía:** la amba en piedra parda asentada en barro, achatada. Las almenas toscas se aceptan para el muro de la edad de Gondar, no para antes [verificar fecha del muro en la ficha].
- **Ayutthaya y Birmania:** bai sema solo en ellos. Ayutthaya revocada y encalada con el ladrillo a la vista donde se cayó; los recintos birmanos quedan de ladrillo visto (como estaban), con su propio estilo (`ladrillo_visto`).
- **Harar:** el jugol de piedra revocada en ocre claro, torres redondas; las almenas redondas quedan como estaban en los datos [verificar].
- **Mapuches:** palos sin labrar, sin punta, desparejos y atados con varas. **Guaraníes:** doble empalizada de tacuara con terraplén. **Palmares:** estacada aguzada con estrepes al pie.
- **Colonial:** teja parda solo en lo colonial; la capilla, sin color del equipo.
- **Lalibela:** sagrada, sin color del equipo; la iglesia al ras de la roca.
- Lo sagrado nunca lleva color: la puerta y las torres del kit van sin paños en los recintos sin banderas ni faja.

## 6. Rendimiento

`perf.sh`: la demo de piezas con un recinto de 30 casillas de Ayutthaya (el estilo más pesado) en la sierra ([salida](pruebas/perf.txt)). En la misma GPU estaba el juego del autor y torneos de otro agente: lo que vale es la comparación.

| Preset | Muros | fps | Video |
|---|---|---|---|
| Bajo | los de proceso/64 (el preset apaga el kit) | 57–60 (tope) | 667 MB |
| Medio | kit | 56–75 | 786 MB |
| Alto | kit | 45–48 | 935 MB |
| Alto | sin kit | 27–44 | 930 MB |

El kit suma ≈ 5 MB de video (mallas compartidas) y no baja los fps en alto: más objetos dibujados, pero mallas con LOD en vez de una malla por casilla.

## 7. Pruebas

- `test_determinism`: hash **827098674**, OK ([salida](pruebas/determinism.txt)).
- `civ_smoke`, `iconos`, `grilla`, `test_paleta`, `materiales_utileria`: OK ([salidas](pruebas/)).
- Autotest con ventana (`--civ=tawantinsuyu --terreno=cerro`): 269 OK y **1 FALLO, «guardar en el tick 21 y cargar llega al mismo hash»**, que ya falla igual sin cambios en el `main` de hoy (lo registró `proceso/101`, «igual sin la etapa»); esta etapa no toca la simulación ([salida](pruebas/autotest.txt)).

## 8. Segunda tanda

> **Pedido:** terminar los tres pendientes del triage (maravillas inca y etíope estiradas, rewe del malón y weichan, la mezquita de Harar) y después rehacer los ~6 edificios más flojos y más a la vista de un triage nuevo. Solo imagen: **hash 827098674 igual**.

### Triage nuevo

Hitos y maravilla (arriba) y edificios del aldeano (abajo) de los seis pueblos en la edad IV, con la cámara de la demo (`capturas.py hitos|edificios`):

![Triage: hitos](img/triage2_hitos.jpg)
![Triage: edificios](img/triage2_edificios.jpg)

| # | Pieza | Problema | Camino | Estado |
|---|---|---|---|---|
| 21 | Kallanka (en la kallanka real, el aqllawasi y los recintos que la usan) | galpón europeo de ventanas con marco y teja naranja | a mano en Blender | hecho |
| 22 | Casa de Adal (sola y en todos los recintos de Harar) | Paint corrió el ocre al naranja; techo a cuatro aguas en vez de plano | a mano en Blender | hecho |
| 23 | Torre de Ayutthaya | recinto chico con almenas europeas (el pipeline no dio el encalado) | kit de ladrillo + pabellón en Blender | hecho |
| 24 | Kawellu (rewe de la caballería) | galpón bajo y largo, chato en 4×4 | recinto armado (corral de palos, caballada, ruka) | hecho |
| 25 | Casa birmana | techo azul oscuro: se confunde con el equipo azul | a mano en Blender | hecho |
| — | Centro de Etiopía, alianza etíope | caja blanca con cúpulas; carpa alta | — | quedan (la alianza es alta por el modelo, no por el estiramiento: el tope por modelo no cambió nada y se sacó) |

### Cómo

`tools/murallas/arquitectura_2.py` (Blender 5.3, bmesh, mismo kit: piedra biselada, revoque gastado, oclusión horneada por vértice, superficies con nombre que el juego pinta con las capas de material real de proceso/93 — relieve, rugosidad y mugre al pie — y el color del equipo solo en la superficie `equipo`). Godot genera los LOD al importar. Hunyuan 2mv no hizo falta: los diez son arquitectura de formas claras que sale mejor a mano.

| Modelo | Qué es | Triángulos |
|---|---|---|
| `ollantaytambo` | cinco andenes de pirca con lajas de remate y tierra de cultivo, escalera al medio, portada trapezoidal de jambas monolíticas, el muro de los seis monolitos de riolita rosada con las lajas entre ellos y las protuberancias de tallado, bloques sin terminar, dos salas de pirca con techo de ichu | 51 k |
| `fasil` | castillo de Fasilädäs: dos pisos de piedra parda, impostas claras, ventanas en arco, torres redondas con cúpula, torre cuadrada alta, almenas toscas, escalera de afuera, toldos y gallardete del equipo | 50 k |
| `toqui_ruka` | ruka grande con la paja hasta el suelo en hileras, fleco, puerta baja con alero, caballetes con lanzas de colihue y banderolas, monturas, fogón | 3 k |
| `weichan` | ramada de postes con techo cónico de paja, ruedo de troncos, fogón, anillo de 22 lanzas clavadas con banderolas | 2 k |
| `harar_mezquita` | sala encalada de techo plano con pretil y gárgolas, puerta en arco, postigos, alminar cuadrado con galería y remate cerrado, pila de abluciones | 19 k |
| `harar_casa` | piedra revocada de ocre claro, dos cuerpos de techo plano con pretil y vigas que asoman, toldo del equipo | 21 k |
| `kallanka` | galpón de pirca sin ventanas, cuatro puertas trapezoidales con dintel, hornacinas en los hastiales de piedra, ichu a dos aguas grueso con la cumbrera atada, cortinas del equipo | 16 k |
| `pom_torre` | la torre de ladrillo encalado del kit (bai sema, paños del equipo) más baja, zócalo, pabellón de vigía con techo de teja oscura en dos tramos | 18 k |
| `birmana_casa` | pilotes de teca, piso y galería de tablas, esterillas de caña con montantes, techo de paja pardo, escalera, toldo del equipo | 3 k |

**Interruptores de una línea:**

- Cada pueblo: `data/civs/<pueblo>.json → estilo.modelos` apunta al recinto nuevo (`tawantinsuyu_maravilla_kit`, `etiopia_maravilla_kit`, `mapuches_rewe_malon_kit`, `mapuches_weichan_kit`, `mapuches_kawellu_kit`, `adal_hito_economia_kit`, `adal_maravilla_kit`, `adal_casa_kit`, `ayutthaya_torre_kit`, `birmanos_casa_kit`); volver al renglón de antes vuelve al GLB del pipeline.
- Piezas de recinto: `data/arte_kit_murallas.json → modelos.<nombre>.reemplaza` cambia una pieza GLB (`local/tawantinsuyu_kallanka`, `local/adal_casa`, `local/birmanos_casa`) en **todos** los recintos que la usan (`MurallaKit.modelo_de_pieza`). En el preset bajo se quedan los GLB de antes (como el kit de muros).
- Los recintos no se estiran: el ancho y el alto son los del modelo.

### Antes y después

![Ollantaytambo](img/cmp2_tawantinsuyu_maravilla.jpg)
![Fasil Gəbbi](img/cmp2_etiopia_maravilla.jpg)
![Malón del toqui](img/cmp2_mapuches_rewe_malon.jpg)
![Gran weichan](img/cmp2_mapuches_weichan.jpg)
![Hito de la abundancia de Harar, con la mezquita](img/cmp2_adal_hito_economia.jpg)
![Harar, con la mezquita](img/cmp2_adal_maravilla.jpg)
![Kallanka real](img/cmp2_tawantinsuyu_kallanka_real.jpg)
![Aqllawasi](img/cmp2_tawantinsuyu_aqllawasi.jpg)
![Casa de Adal](img/cmp2_adal_casa.jpg)
![Kawellu](img/cmp2_mapuches_rewe_caballeria.jpg)
![Torre de Ayutthaya](img/cmp2_ayutthaya_torre.jpg)
![Casa birmana](img/cmp2_birmanos_casa.jpg)

### Notas de los historiadores

- **Lo sagrado sin color:** el muro de los seis monolitos y la portada de Ollantaytambo no llevan la superficie `equipo` (las cortinas van solo en las dos salas). La mezquita de Harar entra con `"equipo": false` y **sin símbolos** (ni media luna ni nada que FLUX pudiera volver cruz): el alminar remata con una cúpula cerrada y una aguja lisa.
- **Nada sagrado en uso de guerra:** el Malón del toqui y el Gran weichan **no tienen rewe** (es el altar de la rogativa) ni kultrun (es de la machi); las lanzas van en caballetes y clavadas en el campo, lejos de todo lo ceremonial.
- **Inca:** sin almenas ni ventanas; puertas y hornacinas trapezoidales; ichu grueso. La kallanka a dos aguas con hastiales de piedra (como las de Huánuco Pampa) [verificar el techo a dos aguas frente al de cuatro aguas en las kallanka grandes].
- **Fasil Gəbbi:** almenas toscas, de la edad de Gondar, como se aceptó para el muro; sin las iglesias del recinto (lo dice la ficha).
- **Harar:** un solo alminar cuadrado y bajo [verificar la forma en el siglo XVI: los alminares de la Jami de hoy son posteriores].
- **Birmania y Ayutthaya:** techos pardos o de teja oscura; nunca azul ni rojo (son colores de equipo).

### Rendimiento

Los modelos van en una malla compartida por recinto con los LOD del importador; los más pesados (Ollantaytambo y Fasil, ≈ 50 k triángulos) hay uno por jugador. Las casas de Harar (21 k) se repiten hasta nueve en la maravilla de Adal: con el LOD caen a una fracción a la distancia de la cámara. En el preset bajo, los reemplazos de pieza (`reemplaza`) se apagan y vuelven los GLB del pipeline. No se midieron fps nuevos en esta tanda (la GPU la usaban el juego del autor y otro agente).

### Pruebas ([salidas](pruebas/segunda/))

- `test_determinism`: hash **827098674**, OK.
- `civ_smoke`, `iconos`, `grilla`, `test_paleta`, `materiales_utileria`: OK.
- Autotest con ventana (`--civ=mapuches --terreno=llano`): **AUTOTEST: OK**, 241 OK y ningún fallo (esta vez también pasó «guardar y cargar llega al mismo hash»).

### Tropiezos de la segunda tanda

- La primera captura de cerca (zoom 11) mostraba solo una pared de la maravilla: se pasó a zoom 20 con `--cam=demo,dx,dz,zoom,inclinación` (cámara relativa a la de la demo, nuevo en `main.gd`).
- Un «antes» del Kawellu salió con los datos nuevos (se conectaron mientras corrían las capturas); se repitió con el renglón viejo.
- La primera ruka del malón y la ramada del weichan quedaban chicas en 4×4: se agrandaron y las lanzas engrosaron (de 3 a 4,5 mm del modelo).
- La torre de Ayutthaya del kit mide lo de una torre de muralla: suelta en 2×2 quedaba un palo; se bajó `torre_extra` solo para este modelo.
- Los techos planos salían del color de la junta (casi negros): pasan a la superficie `tierra`.
- El tope de estiramiento por modelo para la alianza etíope no cambió nada (la carpa es alta en el modelo): se sacó.

## Tropiezos

- El primer encogido de las piedras (intersección de lados corridos) daba púas con lados casi paralelos: se cambió por la intersección de semiplanos y los anillos se proyectan desde el centro (misma cantidad de vértices).
- El revoque en grilla dejaba huecos en escalones: vértices compartidos y movidos con ruido.
- Las piedras salían por el revoque: el revoque va por encima de lo más salido de la piedra.
- `--graficos` usa los presets `bajo/medio/alto/ultra` (no los nombres de los efectos).
- Los recintos birmanos quedaron blancos: el ladrillo tomaba el gris por defecto; el color de la «piedra» del estilo vale para el ladrillo.
- Los hastiales salían rectangulares: el revoque y el núcleo se bajan hasta el plano del techo.

## Herramientas

- `tools/murallas/kit_murallas.py`, `tools/murallas/arquitectura.py` (Blender 5.3, `lanzar.sh 900 blender -b --factory-startup -P …`).
- `capturas.py` (lotes muros, bases, rivales, nuevos, colores; segunda tanda: hitos, edificios, cerca), `hoja.py` (hojas de contacto y comparaciones), `perf.sh`, `pruebas.sh`, `lanzar.sh` (tope de 4 GB, espera 6 GB libres).
- `tools/murallas/arquitectura_2.py` (segunda tanda: ollantaytambo, fasil, toqui_ruka, weichan, harar_mezquita, harar_casa, kallanka, pom_torre, birmana_casa).

## Commits

- (este) Proceso 100: kit de murallas y empalizadas en Blender, recintos con el kit, casa, capilla y almacén coloniales, Lalibela, sala del Qorikancha y fortaleza de la isla.
- (segunda tanda) Proceso 100, segunda tanda: Ollantaytambo, Fasil Gəbbi, malón y weichan mapuches, mezquita y casas de Harar, kallanka, torre de Ayutthaya, Kawellu y casa birmana.

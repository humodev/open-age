# 93 · Materiales, utilería y sonido grabado (2026-12-10)

## Pedido

> «¿Podemos bajar materiales, modelos y texturas que acerquen los gráficos al AoE4, y mejorar el sonido (gritos de guerra, etc.)?»

Sí, solo con licencias libres compatibles con un juego. El equipo de arte y el de sonido, con los historiadores revisando:

1. **Materiales de los edificios** (CC0, ambientCG y Poly Haven): piedra ajustada, pirka, adobe, barro, paja, madera, caña y bambú, palma, teja solo donde la hubo, revoque y tela de algodón, como capas de detalle encima de cada modelo local, por clase de material en datos, sin perder el gouache ni las máscaras del equipo.
2. **Utilería** (escaneos CC0): cestos, vasijas, sacos, troncos, leña, fogón, morteros y batanes, cercos y carreta (sin ruedas donde no las hubo), alrededor de los edificios, por pueblo y con las reglas de los historiadores, respetando los presets (LOD).
3. **Sonido**: golpes por material, flechas, impactos, esfuerzo y gentío **sin palabras**, grito de carga sin palabras, galope y relinchos, el barrito del elefante, obra, derrumbe, fuego, trabajo y un ambiente por bioma. **Ningún grito de guerra de un pueblo** (ni de películas ni de estereotipos): la identidad de cada pueblo sigue en sus instrumentos y, más adelante, en hablantes reales (C-126). Mezcla por categoría a una sonoridad meta.

Solo imagen y sonido: `src/sim/` no se tocó y el hash sigue en **960404**.

## Paso a paso

### 1 · Materiales de los edificios

`src/game/material_edificio.gd`, `src/game/shaders/edificio_material.gdshader`, `data/materiales_edificio.json`, `tools/materiales/{bajar,fuentes_lista,materiales}.py`.

- **Trece clases**, una textura por clase (1024 px, JPG): R = el **detalle del valor** (la luminancia del escaneo dividida por su media borrosa: queda el grano —juntas, fibras, grietas, vetas— sin la luz grande del escaneo), G y B = la **normal** del escaneo. En la placa, BPTC (7,6 MB en disco).

| Clase | Fuente | Dónde |
|---|---|---|
| piedra ajustada | Poly Haven `japanese_stone_wall` | arquitectura estatal inca: centro, kallanka, torre, ushnu, maravilla |
| piedra tosca (pirka) | Poly Haven `stone_wall` | casa y almacenes incas, casas andinas, Gondar, iglesias y torres etíopes, Adal, misiones |
| adobe | Poly Haven `clay_block_wall` | taller de tejido inca, ferraria de Palmares |
| barro | Poly Haven `clay_plaster` | casas guaraníes, etíopes, de Palmares, bahareque andino, taipa colonial |
| revoque | Poly Haven `white_plaster_rough_01` | wat, palacio, fortaleza y torres de Ayutthaya, barrios portugués y chino, lo colonial |
| paja | Poly Haven `reed_roof_04` | techos andinos, mapuches y etíopes |
| palma | Poly Haven `thatch_roof_angled` | techos guaraníes, tupíes, de Palmares y de Ayutthaya |
| madera | Poly Haven `rough_wood` | Ayutthaya, Birmania, rewe |
| troncos | Poly Haven `wood_trunk_wall` | empalizadas mapuches y de Palmares, kraal |
| caña | Poly Haven `bamboo_wall` | ruka mapuche (colihue) |
| bambú tejido | Poly Haven `bamboo_wall_02` | casa de Ayutthaya |
| teja | Poly Haven `clay_roof_tiles_02` | Ayutthaya, misiones y tava guaraníes, lo colonial |
| tela | ambientCG `Fabric030` | lo pintado con la máscara del equipo |

![Las trece texturas de detalle (canal R)](img/materiales_detalle.jpg)

- **Cómo se mezcla.** Dos capas por modelo: **muro** (caras de pie) y **techo** (caras que miran arriba; umbral y suavizado en datos), en **triplanar con coordenadas del mundo** (las texturas de los modelos locales son proyecciones planas con islas de UV: el detalle por UV se rompía en los bordes). El detalle **multiplica el valor** del color propio del modelo y suma relieve a la normal: el color sigue siendo el gouache del modelo, el material solo pone la textura. Lo pintado con la máscara del equipo toma el color del jugador (igual que `equipo_3d.gdshader`) y el detalle de la **tela**, no el del muro. Se apaga con la distancia (`lejos_m`). Mismos números de mate que `WorldView._matte` (rugoso, sin metal, cara doble, tinte 1,18/1,15/1,1) y conserva la normal derivada de `proceso/78`.
- **Por datos.** `por_prefijo` (el más largo gana) y `por_modelo`: clase de muro y de techo de cada modelo local; `clases.*`: escala en metros, fuerza del valor, fuerza del relieve y tinte opcional (0: el tono es el del modelo).
- **Presets** (`graficos.json → efectos.*.materiales`): bajo 0 (el material de siempre, sin costo), medio 1 (solo el detalle del valor), alto y ultra 2 (valor y relieve).
- Enganche de una línea en `WorldView.glb_edificio` (lo usan también las piezas de los recintos) y una en `ui/graficos.gd`.

### 2 · Utilería

`src/game/utileria.gd`, `data/utileria.json`, `tools/materiales/{utileria_blender,utileria}.py`.

- **Trece escaneos de Poly Haven** (cesto y canasto de mimbre, vasija de barro, cuenco y batea de madera, tronco, tocón, ramas secas, astillas, fogón de piedras, batatas, bananas y una losa), diezmados en Blender a 150–700 triángulos (dos quedan en 1.900–2.400: el diezmado no junta sus piezas sueltas), y **ocho piezas hechas en Blender** con las texturas de los materiales: sacos, pila de troncos, mortero de tronco, batán, montón de piedras, cerco de palos, cerco de caña y carreta de bueyes. Todo en **un atlas** de 2560 × 2048 (1 MB) y un JSON con las mallas (1,4 MB).
- **Qué va dónde** (`por_papel`): casa, centro y lof, almacenes, depósito, mercado, taller, cuartel, establo y corrales, qollqa, mocambo, ferraria, kraal, puerto y barrios. **Nada alrededor de lo sagrado ni de lo ceremonial.**
- **Por pueblo** (`por_pueblo`): cambiar, quitar o poner piezas (ver las notas de los historiadores).
- **Rendimiento.** Va como hija del nodo del edificio: sigue la niebla y la memoria de la vista (un edificio enemigo no visto no muestra su patio) y se va con él. Todas las piezas de un edificio son **una sola malla** (una llamada de dibujo), compartida por los edificios del mismo pueblo, tipo, tamaño, variante (tres) y nivel; **rango de visibilidad** (deja de dibujarse a 58 casillas de la cámara, con fundido: es su LOD). Cuántas piezas según el preset (`efectos.*.utileria`: 3, 6 o 10 por edificio); sombra solo de medio para arriba. No hace falta un MultiMesh por pieza: con la utilería pegada al edificio, la malla única por edificio ya es una llamada, y un MultiMesh global no sabría de la niebla de cada edificio.

![Atlas de la utilería](img/utileria_atlas.jpg)

### 3 · Sonido grabado

`tools/audio/{oga_bajar,commons_bajar,grabados,fuentes_audio,montaje}.py`, `assets/audio/grabado/` (34 archivos, 1,3 MB), `src/game/audio.gd`, `data/vista_combate.json → sonido`, `data/audio.json → ambiente`.

- **Fuentes.** OpenGameArt **CC0** (16 páginas: la licencia se verifica en cada página al bajar; una con doble licencia CC0 u OGA-BY 3.0, se usa la CC0) y Wikimedia Commons (barrito **CC0**; ranas **CC BY 4.0**, con su atribución en la pantalla de créditos). Lo que no se pudo bajar está en la lista del autor.
- **Qué se hizo** (`tools/audio/grabados.py`, semillas fijas):
  - golpes de **metal** (choques de espada), **madera** (astas contra astas) y **cuerpo**; silbido de **flecha**;
  - **esfuerzo**: seis gruñidos sin palabras, que salen a veces (12 %) con un golpe cerca de la cámara;
  - **grito de carga**: catorce gritos sin palabras superpuestos con la altura corrida (una tropa, no una persona), cuando la pelea a la vista arranca, uno cada 25 s como mucho;
  - **gentío de la pelea**: un bucle de 16 s con 70 gritos y gruñidos sin palabras y 55 choques lejanos, con aire y filtro de lejanía, que sube con los golpes a la vista cerca de la cámara;
  - **derrumbe**: madera que cruje, se rompe y cae, con el crepitar del fuego al final;
  - **galope**: el trote grabado, apurado, en bucle donde se mueve la caballería a la vista (la propia y la ajena que se ve: nada detrás de la niebla);
  - **barrito**: dos, sueltos, cuando un elefante a la vista se mueve o pelea;
  - **bucles de trabajo** (hacha, martillo con serrucho, azada y pico) hechos con golpes grabados, en el lugar de los sintetizados de `proceso/72`;
  - **ambientes por bioma**: pájaros del monte (bosques, selva, sierra), ranas de noche (delta, ríos, islas), grillos de sabana (valle etíope); el viento sintetizado de antes queda en el altiplano, la montaña y las mesetas; el resto sigue con los pájaros de siempre.
- **Mezcla.** Cada archivo se lleva a la sonoridad de su categoría con el ebur128 de ffmpeg (los cortos se miden repetidos): golpes −20,5 LUFS (la de los golpes sintetizados), tiros −22, esfuerzo −21, carga −18, gentío −24, derrumbe −16, galope −22, barrito −16, trabajo −24 (la de los bucles sintetizados), ambientes −28; pico a −1 dBFS (los golpes muy picudos se redondean hasta 8 dB y quedan 1,5–2 dB abajo de la meta). Así los grabados y los sintetizados comparten lista y `db`. Medidas en `tools/audio/medidas_grabados.json`. Los ambientes quedan cerca de −40 LUFS efectivos con su `db`.
- **Buses, tope de voces y distancia de `proceso/72`, iguales.** Las clases nuevas tienen su prioridad y su tope (`esfuerzo` 2/3, `carga` 6/1, `barrito` 6/1, `relincho` 3/2); los dos bucles nuevos (gentío y galope) van al bus Efectos con fundido, como los de trabajo, y se callan con el resto.
- **Montaje de escucha** (45 s: una base y una batalla, solo con archivos del juego y sus `db`): [`montaje_base_y_batalla.ogg`](montaje_base_y_batalla.ogg) (526 KB).

## Capturas (antes · después)

Preset alto, 1920 × 1020 reducidas a 1280, `seed=7`, `--nofog`. El «antes» es el mismo árbol con `activo: false` en los dos archivos de datos nuevos (sin capas ni utilería).

**Etiopía de cerca** (`--demo=base_completa --civ=etiopia --cam=b0,b8,14`): fibras en la paja, cestos, vasijas y cuencos al pie de la casa.

![Etiopía de cerca, recorte 1:1 (antes a la izquierda)](img/cerca_etiopia_recorte.jpg)
![Etiopía, antes](img/cerca_etiopia_antes.jpg)
![Etiopía, después](img/cerca_etiopia_despues.jpg)

**Ayutthaya de cerca**: bambú, teja y revoque; pila de troncos y canasto.

![Ayutthaya de cerca, recorte 1:1](img/cerca_ayutthaya_recorte.jpg)
![Ayutthaya, antes](img/cerca_ayutthaya_antes.jpg)
![Ayutthaya, después](img/cerca_ayutthaya_despues.jpg)

**Tawantinsuyu de cerca**: paja con fibra en la kallanka, troncos y fogón junto al almacén.

![Tawantinsuyu de cerca, recorte 1:1](img/cerca_tawantinsuyu_recorte.jpg)
![Tawantinsuyu, antes](img/cerca_tawantinsuyu_antes.jpg)
![Tawantinsuyu, después](img/cerca_tawantinsuyu_despues.jpg)

**Base** (mapuches, llano, al empezar): a esta distancia el cambio es chico: la fibra de la paja del lof y su utilería (fogón, batea, cesto, vasija) alrededor del cerco.

![Base, antes](img/base_antes.jpg)
![Base, después](img/base_despues.jpg)

## Rendimiento y memoria

RTX 2060 SUPER, con otros agentes usando la máquina (ruido ±3 fps). Base completa etíope (todos los edificios de la IV), cámara amplia (`--cam=b0,b6,30`), `--perf --sin-tope`, dos lecturas por preset. Archivos en `pruebas/perf_antes.txt` y `perf_despues.txt`.

| Preset | fps antes → después | Triángulos | Memoria de texturas | Video total |
|---|---|---|---|---|
| Bajo | 131–133 → 129–132 | 923 mil → 940 mil | 751 → 754 MB | 858 → 863 MB |
| Medio | 106–109 → 103–107 | 1.180 mil → 1.253 mil | 848 → 862 MB | 960 → 978 MB |
| Alto | 61–62 → 59–60 | 2.037 mil → 2.206 mil | 992 → 1.006 MB | 1.108 → 1.126 MB |
| Ultra | 43–45 → 41–43 | 3,1 M → 3,3 M | 1.106 → 1.120 MB | 1.229 → 1.247 MB |

Costo: 1–3 fps y 14–18 MB de video en medio, alto y ultra; nada en bajo (sin capas; la utilería en su mínimo y sin sombra). Objetos dibujados: +8 a +35 (una malla por edificio).

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **DETERMINISMO: OK**, hash 960404 (igual) |
| `tests/sonido_civ.gd` | RESULTADO: OK (el chequeo de la ráfaga ahora suma el tope del esfuerzo al de los golpes: 120 golpes → 9 voces = 6 golpes + 3 esfuerzos) |
| `tests/combate_vista.gd` | 1 FALLA, «el recuerdo se dibuja»: **ya fallaba antes** (mismo resultado con `world_view.gd` de `HEAD` y con lo nuevo apagado); no es de esta etapa |
| `tests/test_paleta.gd` | PALETA: OK |
| `tests/iconos.gd` | 820 grillas, 145 íconos, OK (`pruebas/iconos.txt`) |
| `tests/civ_smoke.gd` | sin errores (`pruebas/civ_smoke.txt`) |
| `tests/materiales_utileria.gd` (nueva; `pruebas/materiales_utileria.txt`) | RESULTADO: OK: reglas de los historiadores en las listas, teja solo donde va, la casa de los seis pueblos con el material de capas y su utilería en una malla con rango de visibilidad, y nada con el nivel 0 |
| Autotest con ventana, `--autotest --civ=tawantinsuyu --terreno=llano` (una vez) | **AUTOTEST: OK** a la primera. Cinco `SCRIPT ERROR` en `WorldView.dibujar` (línea de `_fauna_viva`: un animal liberado), que no es código de esta etapa (`pruebas/autotest.txt`) |

## Notas de los historiadores

- **Teja**: solo donde la hubo. Ayutthaya (wat, palacio y fortalezas con teja de barro, vidriada en los templos), las misiones jesuíticas guaraníes y lo colonial. **No en Gondar**: el pedido la nombraba, pero los castillos de Fasil Ghebbi tienen techos de piedra y cal, en terraza o en cúpula, no de teja; van en piedra tosca arriba y abajo. Tampoco en los Andes.
- **Piedra ajustada** solo en la arquitectura estatal inca (kallanka, ushnu, centro, torre, maravilla). La casa común andina es de **pirka** (piedra tosca con barro) y techo de ichu: piedra tosca y paja.
- **Ruedas**: la carreta de bueyes solo en Ayutthaya y Birmania (el *kwian* siamés). En América antes del contacto no hubo carros de rueda, y en el altiplano etíope la carga iba en mulas: ningún otro pueblo tiene carreta ni rastra.
- **Moler**: batán y su piedra de mano en los Andes, en Etiopía (*wefcho*), en Adal y entre los mapuches (*kudi*); mortero de tronco entre los guaraníes (*angu'a*), en Palmares (*pilão*, de raíz angoleña) y en Ayutthaya (*khrok*).
- **Frutos**: batata (camote, *jety*) solo en América; bananas en Palmares (llegaron a Brasil en el siglo XVI) y en el Sudeste asiático.
- **Nada sagrado** como utilería (ni ofrendas ni instrumentos rituales), y nada alrededor del rewe, el karai, las iglesias, los monasterios, el wat, el qorikancha, el ushnu ni el aqllawasi.
- **Sonido**: ningún grito de guerra atribuido a un pueblo, nada de películas ni de estereotipos. El esfuerzo, el grito de carga y el gentío son voces humanas genéricas **sin palabras** (gruñidos y gritos sueltos de un banco CC0, superpuestos). La identidad de cada pueblo sigue en sus instrumentos sintetizados (`proceso/24` 4g y 4h, `proceso/25`) y en hablantes reales cuando se graben (C-126). El galope es de caballo de silla genérico; el barrito, de un elefante asiático (Ayutthaya usa elefantes asiáticos).

## Para el autor: lo que hay que bajar a mano

Sitios o archivos que respondieron 403 o 429 a la bajada automática; no se buscó otro camino.

| Qué | Dónde | Para qué |
|---|---|---|
| **Kenney, audio** (CC0): «Impact Sounds», «RPG Audio», «Foley Sounds» (zip) | https://kenney.nl/assets/impact-sounds · https://kenney.nl/assets/rpg-audio · https://kenney.nl/assets/category:Audio | más golpes por material, pasos, cuero y madera |
| **Kenney, modelos** (CC0): «Survival Kit», «Nature Kit» (zip) | https://kenney.nl/assets/survival-kit · https://kenney.nl/assets/nature-kit | utilería extra (fogatas, cajones, herramientas) |
| **Sonniss GDC Game Audio Bundle** (sin regalías para juegos; leer el texto de la licencia del año) | https://sonniss.com/gameaudiogdc — solo los paquetes de batalla, armas, multitudes, foley y ambientes | gentío de batalla real, caballos, choques |
| **Freesound** | crear una clave de API y guardarla en `.secrets/freesound.env` como `FREESOUND_API_KEY=…` (no hay `.secrets/` en el repositorio todavía) | relinchos, galope y ambientes de bioma con licencia por archivo |
| `Wiehern.ogg` (relincho, dominio público) | https://commons.wikimedia.org/wiki/File:Wiehern.ogg | `sonido.relincho` está vacío hasta tenerlo |
| `Six Horses Galloping By.ogg` (CC0) | https://commons.wikimedia.org/wiki/File:Six_Horses_Galloping_By.ogg | galope de verdad (hoy es un trote apurado) |

Con los archivos en `/home/humodev/_01_Projects/raices_assets/audio/`, `tools/audio/grabados.py` los procesa y `tools/audio/fuentes_audio.py` los anota en `data/fuentes_assets.json`.

## Tropiezos

- **Utilería negra**: Blender da los triángulos en el sentido contrario al de Godot; con cara doble se veía la cara de atrás con la normal hacia adentro. `utileria.py` invierte el orden.
- **El centro mapuche es `lof`**, no `centro`: la base mapuche salía sin utilería. Se sumaron `lof` y los tipos propios que no son sagrados (qollqa, mocambo, ferraria, kraal, corrales, puerto, barrios).
- **Los golpes de madera quedaban 5 dB abajo** de la meta (picos muy altos con poca energía): se redondean los picos con `tanh` hasta 8 dB.
- **ebur128 da −70 LUFS** en lo que dura menos de 400 ms: se mide el archivo repetido siete veces.
- **El canal de color de la textura empaquetada** no puede ir en BC1 (mezcla los canales): se importa en BPTC de alta calidad.
- **Poly Haven** rechaza el agente por defecto de Python; su API pide un agente propio (`raices-asset-fetch/1.0`). **Wikimedia** limitó a la tercera bajada (429): dos archivos quedan para el autor. **Kenney** y **Sonniss** respondieron 403: para el autor.
- `tests/combate_vista.gd` («el recuerdo se dibuja») ya fallaba en `HEAD`; queda anotado, no se tocó.
- Los bucles de trabajo grabados reemplazan a los sintetizados en los datos sin haberlos escuchado en el juego con gente: si suenan peor, alcanza con volver los cuatro `archivo` de `sonido.trabajo` a `combate/trabajo_*_loop.ogg`.

## Cómo repetirlo

```sh
python3 tools/materiales/fuentes_lista.py          # lista de texturas y modelos (autores de la API de Poly Haven)
python3 tools/materiales/bajar.py                  # bajadas crudas a /home/humodev/_01_Projects/raices_assets/
python3 tools/materiales/materiales.py             # texturas de detalle empaquetadas
blender --background --factory-startup --python tools/materiales/utileria_blender.py -- /home/humodev/_01_Projects/raices_assets/props/utileria_crudo.json
python3 tools/materiales/utileria.py /home/humodev/_01_Projects/raices_assets/props/utileria_crudo.json
python3 tools/audio/oga_bajar.py <páginas…>        # OpenGameArt, solo si la página ofrece CC0
python3 tools/audio/commons_bajar.py               # Wikimedia Commons, CC0/PD/CC BY
python3 tools/audio/grabados.py                    # recorte, superposición, bucles y sonoridad
python3 tools/audio/fuentes_audio.py               # fuentes del audio en data/fuentes_assets.json
python3 tools/audio/montaje.py proceso/93-materiales-y-sonido/montaje_base_y_batalla.ogg
godot --headless --path . -s tests/materiales_utileria.gd
```

## Commits

- `Proceso 93: materiales reales en los edificios, utilería por pueblo y sonido grabado (CC0 y CC BY)`

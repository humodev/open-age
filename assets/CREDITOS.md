# Créditos de assets de terceros

Los archivos de `audio/` y `texturas/` que vienen de terceros son **CC0 / dominio público**, salvo **tres pistas de música con licencia CC BY-SA 4.0 y CC BY 3.0** (C-07 a y C-24 c, `proceso/51-respuestas-del-autor/`), que piden atribución y van en la tabla «Música con atribución» de abajo y en la pantalla de créditos del juego (`data/creditos.json`). Para lo CC0 no hay atribución obligatoria; se registra igual por trazabilidad. Los sonidos de los pueblos (`audio/civ/`) y la música de paz sintetizada de Etiopía, Palmares y Ayutthaya son **obra propia**, sintetizada con código; están al final de la sección de audio. Las fuentes de `assets/fonts/` no están en esta tabla.

Los archivos fueron recortados, mezclados, normalizados y convertidos a Ogg Vorbis (sonidos en mono a 44,1 kHz). Las texturas se reescalaron a 512×512.

## Audio: interfaz (`audio/ui/`)

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| ui_clic.ogg | https://opengameart.org/content/interface-sounds (`kenney_interfaceSounds.zip` → `click_001.ogg`) | Kenney (kenney.nl) | CC0 |
| ui_clic_2.ogg | https://opengameart.org/content/51-ui-sound-effects-buttons-switches-and-clicks (`UI_SFX_Set.zip` → `click1.wav`) | Kenney (kenney.nl) | CC0 |
| ui_hover.ogg | https://opengameart.org/content/51-ui-sound-effects-buttons-switches-and-clicks (`UI_SFX_Set.zip` → `rollover1.wav`) | Kenney (kenney.nl) | CC0 |
| ui_hover_2.ogg | https://opengameart.org/content/interface-sounds (`tick_001.ogg`) | Kenney (kenney.nl) | CC0 |
| ui_error.ogg | https://opengameart.org/content/interface-sounds (`error_006.ogg`) | Kenney (kenney.nl) | CC0 |
| ui_aviso_edad.ogg | https://opengameart.org/content/100-cc0-sfx (`100-CC0-SFX_0.zip` → `gong_01.ogg`) | rubberduck | CC0 |
| ui_investigacion_terminada.ogg | https://opengameart.org/content/interface-sounds (`confirmation_002.ogg`) | Kenney (kenney.nl) | CC0 |
| ui_investigacion_terminada_2.ogg | https://opengameart.org/content/completion-sound (`gmae.wav`) | HaelDB | CC0 (doble licencia CC0 / OGA-BY 3.0; se usa bajo CC0) |
| ui_alerta_ataque.ogg | https://opengameart.org/content/their-coming-generic-horn-sound (`theircoming3.ogg`) | StumpyStrust | CC0 |
| ui_campana.ogg | https://opengameart.org/content/100-cc0-sfx (`bell_03.ogg`) | rubberduck | CC0 |
| ui_campana_suave.ogg | https://opengameart.org/content/bell-dingschimes (`bell_ding1.wav`) | PWL | CC0 |
| ui_elegir_{aldeano,tropa,edificio}.ogg, ui_cimiento.ogg | obra propia, sintetizada con `tools/audio/generar_respuesta.py` (golpes de madera; etapa 30, frente 3) | Raíces | CC0 |

## Audio: mundo (`audio/mundo/`)

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| mundo_hacha_1.ogg | https://opengameart.org/content/50-rpg-sound-effects (`RPGsounds_Kenney.zip` → `chop.ogg`) | Kenney (kenney.nl) | CC0 |
| mundo_hacha_2.ogg | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx (`bfh1_wood_hit_01.ogg`) | rubberduck | CC0 |
| mundo_hacha_3.ogg | https://opengameart.org/content/100-cc0-sfx-2 (`sfx100v2_wood_hit_01.ogg`) | rubberduck | CC0 |
| mundo_pico_1.ogg, mundo_pico_2.ogg, mundo_pico_3.ogg | https://opengameart.org/content/mining-sample (`mining_1.ogg`, recortes de 0,1 s, 2,1 s y 4,1 s) | jordan4ibanez | CC0 |
| mundo_pico_4.ogg | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx (`bfh1_rock_hit_01.ogg`) | rubberduck | CC0 |
| mundo_arbusto_1.ogg, mundo_arbusto_2.ogg | https://opengameart.org/content/20-rustles-dry-leaves (`qubodup-rustle.7z` → `rustle02.flac`, `rustle05.flac`) | qubodup | CC0 |
| mundo_martillo_1.ogg, mundo_martillo_2.ogg | https://opengameart.org/content/100-cc0-metal-and-wood-sfx (`wood_hammer_01.ogg`, `wood_hammer_02.ogg`) | rubberduck | CC0 |
| mundo_martillo_3.ogg | https://opengameart.org/content/100-cc0-metal-and-wood-sfx (`hammer_02.ogg`) | rubberduck | CC0 |
| mundo_edificio_terminado.ogg | Mezcla de https://opengameart.org/content/100-cc0-metal-and-wood-sfx (`wood_hammer_01/02.ogg`) y https://opengameart.org/content/100-cc0-sfx (`bell_02.ogg`) | rubberduck | CC0 |
| mundo_edificio_destruido.ogg | Mezcla de https://opengameart.org/content/35-wooden-crackshitsdestructions (`crack02`), https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx (`bfh1_breaking_01.ogg`) y https://opengameart.org/content/100-cc0-metal-and-wood-sfx (`wood_falling_01.ogg`) | qubodup (Independent.nu ljudbank) y rubberduck | CC0 |
| mundo_edificio_dano.ogg | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx (`bfh1_wood_breaking_03.ogg`) | rubberduck | CC0 |
| mundo_paso_1.ogg … mundo_paso_4.ogg | https://opengameart.org/content/50-rpg-sound-effects (`footstep00`–`footstep03.ogg`) | Kenney (kenney.nl) | CC0 |
| mundo_golpe_cuerpo_1.ogg, mundo_golpe_cuerpo_2.ogg | https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes (`sword.1.ogg`, `sword.3.ogg`) | StarNinjas | CC0 |
| mundo_golpe_escudo.ogg | https://opengameart.org/content/10-impactshield-blocks (`impact.2.ogg`) | StarNinjas | CC0 |
| mundo_impacto_3.ogg | https://opengameart.org/content/10-impactshield-blocks (`impact.5.ogg`) | StarNinjas | CC0 |
| mundo_arco_disparo_1.ogg | https://opengameart.org/content/battle-sound-effects (`Bow.wav`) | Ogrebane | CC0 (multilicencia CC0 / CC-BY / CC-BY-SA / GPL; se usa bajo CC0) |
| mundo_honda_disparo.ogg | https://opengameart.org/content/battle-sound-effects (`swish_3.wav`) | Ogrebane | CC0 (ídem) |
| mundo_arco_disparo_2.ogg | https://opengameart.org/content/medieval-sound-effects-weapon-textures (`Scythian Recurve Shoot.wav`, primer disparo) | MedicineStorm | CC0 |
| mundo_impacto_1.ogg, mundo_impacto_2.ogg | https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx (`bfh1_hit_01.ogg`, `bfh1_hit_02.ogg`) | rubberduck | CC0 |
| mundo_muerte_1.ogg, mundo_muerte_2.ogg, mundo_muerte_3.ogg | https://opengameart.org/content/grunts-male-death-and-pain (`death pain grunts.wav`, recortes de 3,9 s, 9,95 s y 20,3 s) | thebardofblasphemy | CC0 |
| mundo_ariete_1.ogg | https://opengameart.org/content/35-wooden-crackshitsdestructions (`impactwood01`) | qubodup (Independent.nu ljudbank) | CC0 |
| mundo_ariete_2.ogg | https://opengameart.org/content/100-cc0-sfx (`slam_02.ogg`) | rubberduck | CC0 |

## Audio: ambiente (`audio/ambiente/`)

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| ambiente_pajaros_loop.ogg | https://opengameart.org/content/park-ambiences (`park_ambience_birds.wav`, 60 s con fundido cruzado para que repita sin corte) | Thimras | CC0 |
| ambiente_viento_loop.ogg | https://opengameart.org/content/park-ambiences (`park_ambience_wind.wav`, 60 s con fundido cruzado para que repita sin corte) | Thimras | CC0 |

## Audio: música (`audio/musica/`)

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| musica_tribal.ogg | https://opengameart.org/content/tribal | Of Far Different Nature | CC0 |
| musica_krakatoa_loop.ogg | https://opengameart.org/content/krakatoa | Kistol | CC0 |
| musica_flauta_de_pan.ogg | https://opengameart.org/content/pan-flute | mart | CC0 |
| musica_marcha_batalla.ogg | https://opengameart.org/content/march-of-manganda | Eldritch Grim | CC0 |

## Audio: música por civilización (`audio/musica/<civ>/`)

Todas CC0 o dominio público, salvo las de la tabla siguiente. Convertidas a Ogg Vorbis estéreo 44,1 kHz (calidad 4) y normalizadas a −16 LUFS. Qué pista va a qué momento: `audio/musica/README.md`.

### Música con atribución (CC BY-SA 4.0 y CC BY 3.0)

Aceptadas por el autor: CC BY-SA para la música (C-07 a, C-24 c). **Licencia de las versiones del juego:** las dos pistas de sikuri son obra derivada de grabaciones CC BY-SA 4.0 y se distribuyen bajo **CC BY-SA 4.0** (https://creativecommons.org/licenses/by-sa/4.0/); la licencia alcanza a esas pistas, no al resto del juego. La del masenqo deriva de una grabación CC BY 3.0 (https://creativecommons.org/licenses/by/3.0/) y se distribuye bajo la misma. Licencias verificadas en la página de cada archivo el 2026-11-24.

| archivo | obra y fuente (URL exacta) | autor | licencia | cambios |
|---|---|---|---|---|
| tawantinsuyu/musica_tawantinsuyu_sikuri_29_de_setiembre.ogg | «29 de setiembre», maqueta con pareja de sikus malta y bombo (proyecto Sikuri Sumaq Taqi, Azángaro, Puno, con los sikuris de la Asociación Cultural Sangre Indomable): https://commons.wikimedia.org/wiki/File:Interpretaci%C3%B3n_del_tema_%2229_de_setiembre%22_-_Maqueta_ejecutada_con_pareja_de_sikus_Malta_y_bombo.wav | Abel Christian Apaza Amanqui | CC BY-SA 4.0 | Recorte del silencio inicial y final, de WAV a Ogg Vorbis 44,1 kHz, normalizada a −16 LUFS |
| tawantinsuyu/musica_tawantinsuyu_sikuri_mula_lunthata.ogg | «Mula Lunthata», maqueta con pareja de sikus malta y bombo (mismo proyecto): https://commons.wikimedia.org/wiki/File:Interpretaci%C3%B3n_del_tema_%22Mula_Lunthata%22_-_Maqueta_ejecutada_con_pareja_de_sikus_Malta_y_bombo.wav | Abel Christian Apaza Amanqui | CC BY-SA 4.0 | Ídem |
| etiopia/musica_etiopia_masenqo_azmari_1.ogg | «Man Playing A Masenqo in Ethiopia» (azmari con masenqo, video de 2016): https://commons.wikimedia.org/wiki/File:Man_Playing_A_Masenqo_in_Ethiopia.webm | Miez Production (YouTube) | CC BY 3.0 | Solo el audio, de 2:50 a 4:48; filtro de graves (140 Hz) para el viento, fundidos de 2,5 s, normalizada a −16 LUFS |

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| tawantinsuyu/musica_andes_flauta_de_pan_1.ogg | https://opengameart.org/content/peru-style-3 (`perustyle3_0.ogg`) | Tozan | CC0 |
| tawantinsuyu/musica_andes_charango_1.ogg | https://archive.org/details/conMiCharango (`ConMiCharango.wav`) | pjgrau | CC0 1.0 |
| mapuche/musica_mapuche_pifilka_1.ogg | https://archive.org/details/InstrumentosMapuches (`PifillkasGrupal01.mp3`) | Juan Huichal | Dominio público (dedicación del autor, http://creativecommons.org/licenses/publicdomain/) |
| mapuche/musica_mapuche_pifilka_2.ogg | https://archive.org/details/InstrumentosMapuches (`PifillkasGrupal02.mp3`) | Juan Huichal | Dominio público (ídem) |
| guarani/musica_guarani_selva_generica_1.ogg | https://opengameart.org/content/your-average-jungle-day (`an_average_day_in_the_jungle.wav`) | Umplix | CC0 |
| quilombo/musica_quilombo_berimbau_iuna_1.ogg | https://commons.wikimedia.org/wiki/File:I%C3%BAna.ogg (filtro de ruido suave) | Djino (fuente declarada: Mestre Tucano Preto) | Dominio público (PD-self) |
| quilombo/musica_quilombo_berimbau_angola_1.ogg | https://commons.wikimedia.org/wiki/File:Toque-de-angola.ogg (mono pasado a estéreo) | Andrew (usuario Aarchiba) | Dominio público (PD-self) |
| quilombo/musica_quilombo_ijexa_1.ogg | https://commons.wikimedia.org/wiki/File:Ixeja.ogg | LeRoc | Dominio público (PD-self) |
| quilombo/musica_quilombo_tambores_combate_1.ogg | https://opengameart.org/content/tropical-loop (`Tropical.wav`) | wipics | CC0 |
| ayutthaya/musica_ayutthaya_xilofono_1.ogg | https://opengameart.org/content/kingdom-of-a-million-elephants-under-a-white-parasol | Spring Spring | CC0 |
| ayutthaya/musica_ayutthaya_combate_xilofono_1.ogg | https://opengameart.org/content/bamboo-blitz (`bamboo_blitz.flac`) | Tsorthan Grove | CC0 |

## Audio sintetizado: obra propia (`audio/civ/` y la música de paz de `audio/musica/etiopia/`, `palmares/` y `ayutthaya/`)

Sin muestras grabadas ni material de terceros: osciladores, ruido y filtros escritos para el proyecto (`tools/audio/dsp.py`), un modelo por instrumento (`tools/audio/instrumentos.py`) y una partitura por sonido (`tools/audio/generar_sonidos.py`). Se regeneran con `python3 tools/audio/generar_sonidos.py [civ …]` (numpy y ffmpeg con libvorbis) y salen iguales, porque las semillas son fijas. Ogg Vorbis calidad 4, a 44,1 kHz: los efectos en mono a −16 LUFS (fanfarria y alarma), −18 (entrenado) o con pico a −4,5 dBFS (orden, demasiado corta para medir LUFS); la música en estéreo a −16 LUFS. La sonoridad de cada archivo queda en `tools/audio/medidas.json`. Son obra propia del proyecto y se distribuyen con la misma licencia que el resto del juego. Diseño y fuentes de cada instrumento: `proceso/24-tras-la-segunda-ronda/4g-sonido.md`; los instrumentos que se cambiaron para no usar objetos sagrados en sonidos de tropa, en `proceso/24-tras-la-segunda-ronda/4h-sonido-con-respeto.md`.

| archivo | instrumentos que imita | uso |
|---|---|---|
| civ/tawantinsuyu/tawantinsuyu_{fanfarria,alarma,entrenado,orden}.ogg | quena, tropa de sikus, wankara | edad, ataque, unidad lista, orden |
| civ/mapuches/mapuches_{fanfarria,alarma,entrenado,orden}.ogg | kultrun y trutruka (C-53 a: vuelve el sonido de 4g; consultar con una organización mapuche antes de publicar) | ídem |
| civ/guaranies/guaranies_{…}.ogg | mimby (flauta), angu'apu (tambor de tronco) | ídem |
| civ/etiopia/etiopia_{…}.ogg | nagarit (fanfarria y alarma, C-73 a), kebero (entrenado), masenqo, krar | ídem |
| civ/palmares/palmares_{…}.ogg | ngoma, ngongi (campana doble), marimba, kisanji | ídem |
| civ/ayutthaya/ayutthaya_{…}.ogg | khong wong yai, ranat ek, ching; la alarma con sang, klong chana y pi chawa (C-73 a) | ídem |
| musica/etiopia/musica_etiopia_krar_kebero_1.ogg | krar, masenqo, kebero (34,6 s, loop) | música de paz de Etiopía |
| musica/palmares/musica_palmares_ngoma_marimba_1.ogg | ngongi, ngoma, marimba (27,4 s, loop; C-73 a) | música de paz de Palmares |
| musica/ayutthaya/musica_ayutthaya_khong_ranat_1.ogg | khong wong, ranat ek, ching (32 s, loop; C-73 a) | música de paz de Ayutthaya |
| civ/<civ>/<civ>_elegir_{distancia,montado,asedio}.ogg | los mismos instrumentos que el elegir de cada pueblo, sin kebero ni ching (4h): quena y sikus, kull-kull, kakelkultrun y trutruka, mimby y angu'apu, krar y masenqo, kisanji, ngongi y marimba, ranat y khong (`tools/audio/generar_combate.py`, proceso/72) | elegir tropa por tipo |
| ui/ui_elegir_{distancia,montado,asedio}.ogg | golpes de madera (`generar_combate.py`) | elegir por tipo, pueblos sin sonido propio |
| combate/golpe_{metal,madera,cuerpo,piedra}_N.ogg | modos inarmónicos, ruido filtrado y gravilla (`generar_combate.py`) | golpe cuerpo a cuerpo por material |
| combate/tiro_{jabalina,honda,arcabuz,asedio}_N.ogg | soplo, honda que gira, estampido con eco, brazo de madera que golpea el tope | tiros por clase |
| combate/impacto_{piedra,bala,asedio}_N.ogg | golpe sordo, chasquido, retumbo con tierra que cae | llegada del tiro |
| combate/edificio_{madera,piedra}_N.ogg, combate/derrumbe_2.ogg | madera grande, piedra con gravilla, derrumbe de 3,2 s | edificio golpeado y caído |
| combate/trabajo_{hacha,pico,azada,martillo}_loop.ogg | golpes de varios aldeanos a su ritmo, 6 s en bucle sin salto | bucles de trabajo |

## Texturas (`texturas/`)

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| pasto_color.jpg, pasto_normal.jpg | https://ambientcg.com/view?id=Grass001 | ambientCG (Lennart Demes) | CC0 |
| tierra_pasto_color.jpg, tierra_pasto_normal.jpg | https://ambientcg.com/view?id=Ground037 | ambientCG (Lennart Demes) | CC0 |

Los mapas normales están en formato OpenGL (`NormalGL`), que es el que usa Godot.

## Arte generado con IA (C-03)

Generado con Meshy (`tools/meshy_api.py`, modelo de imagen `nano-banana-2`) a partir de prompts propios, sin nombres de juegos ni obras ajenas como entrada. Cada tarea, con su prompt completo y los créditos usados, queda en `assets/generados/registro.jsonl`. Es material generado por IA y se marca como tal.

| Archivo | Uso |
|---|---|
| `generados/laminas/<civ>.jpg` | Láminas de las seis civilizaciones: menú de campañas, introducción y epílogo de misión, elección de pueblo |
| `generados/modelos/*.glb` | Modelos 3D de edificios y unidades emblemáticas (texto → imagen de concepto → `multi-image-to-3d`) |
| `generados/naturaleza/*.glb` | Modelos del paisaje: pino (ciprés), latifoliada, araucaria, palmera (pindó), copa plana (queñua), arbusto, roca, arcilla con vasijas, peñasco y yerbal (`tools/generar_naturaleza.py`: concepto → `multi-image-to-3d`, y `remesh` en los de hoja fina; optimizados con Blender) |
| `generados/conceptos/naturaleza/*.png` | Imágenes de concepto de esos modelos |
| `generados/modelos/<civ>_aldeano.glb`, `tawantinsuyu_hondero.glb`, `guaranies_arquero.glb`, `etiopia_jinete.glb` | Aldeanos de los seis pueblos y tres unidades características (`tools/generar_unidades.py`: concepto → `multi-image-to-3d` con remesh a ~2500 triángulos; textura a 512 px con Blender) |
| `generados/conceptos/<civ>_aldeano.png`, etc. | Imágenes de concepto de esas unidades |

## Texturas del suelo (CC0, ambientCG)

| Archivo | Fuente | Licencia |
|---|---|---|
| `texturas/suelo/pasto_*` | https://ambientcg.com/view?id=Ground037 | CC0 |
| `texturas/suelo/pasto_seco_*` | https://ambientcg.com/view?id=Grass004 | CC0 |
| `texturas/suelo/tierra_*` | https://ambientcg.com/view?id=Ground054 | CC0 |
| `texturas/suelo/barro_*` | https://ambientcg.com/view?id=Ground049C | CC0 |
| `texturas/suelo/roca_*` | https://ambientcg.com/view?id=Rock030 | CC0 |

## Realismo 2: suelo PBR, cortezas y rocas (CC0, Poly Haven; `proceso/78-realismo-2`)

Licencia de Poly Haven: CC0 (https://polyhaven.com/license). Se bajaron en 2K (suelo) y 1K (cortezas y rocas) a `/home/humodev/_01_Projects/raices_realismo2/` (fuera del repositorio) y en el juego van empaquetados y reducidos.

| Archivo | Fuente | Autor | Licencia |
|---|---|---|---|
| `texturas/suelo2/suelo_color.webp`, `suelo_normal.webp` (capas 0 a 7, `tools/suelo_pbr.py`) | https://polyhaven.com/a/forrest_ground_01 (pasto), https://polyhaven.com/a/withered_grass (pasto seco), https://polyhaven.com/a/rocky_trail (tierra), https://polyhaven.com/a/dirt_floor (tierra pisada), https://polyhaven.com/a/aerial_rocks_02 (roca), https://polyhaven.com/a/coast_sand_01 (arena), https://polyhaven.com/a/brown_mud_02 (barro), https://polyhaven.com/a/river_small_rocks (orilla) | Poly Haven (Rob Tuytel y otros, ver cada página) | CC0 |
| `generados/vegetacion/corteza.jpg`, `corteza_n.jpg` (`tools/vegetacion_texturas.py corteza`) | https://polyhaven.com/a/bark_brown_02, https://polyhaven.com/a/pine_bark, https://polyhaven.com/a/palm_tree_bark, https://polyhaven.com/a/bark_platanus | Poly Haven | CC0 |
| `generados/naturaleza/realista/piedra_grande.glb` | https://polyhaven.com/a/namaqualand_boulder_05 (diezmada a 1.500 triángulos, `tools/rocas_blender.py`) | Poly Haven | CC0 |
| `generados/naturaleza/realista/piedras.glb` | https://polyhaven.com/a/rock_moss_set_02 (3.000 triángulos) | Poly Haven | CC0 |
| `generados/naturaleza/realista/barreal.glb` | https://polyhaven.com/a/namaqualand_boulder_03 (1.500 triángulos) | Poly Haven | CC0 |
| `generados/naturaleza/realista/penasco.glb` | https://polyhaven.com/a/boulder_01 (1.800 triángulos) | Poly Haven | CC0 |

## Materiales de los edificios y utilería (CC0, Poly Haven y ambientCG; `proceso/93-materiales-y-sonido`)

Licencias: Poly Haven CC0 (https://polyhaven.com/license), ambientCG CC0 (https://docs.ambientcg.com/license/). Bajadas en 1K a `/home/humodev/_01_Projects/raices_assets/` (fuera del repositorio) con `tools/materiales/bajar.py`; autores leídos de la API de Poly Haven. La lista legible por máquina es `data/fuentes_assets.json`.

| Archivo | Fuente | Autor | Licencia |
|---|---|---|---|
| `generados/materiales/piedra_ajustada.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/japanese_stone_wall | Rico Cilliers, Charlotte Baglioni, Dario Barresi | CC0 |
| `generados/materiales/piedra_tosca.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/stone_wall | Dario Barresi, Charlotte Baglioni | CC0 |
| `generados/materiales/adobe.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/clay_block_wall | Amal Kumar | CC0 |
| `generados/materiales/barro.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/clay_plaster | Amal Kumar | CC0 |
| `generados/materiales/campo_tierra.jpg` (tierra arada de las granjas, detalle y normal empaquetados, `tools/materiales/campos.py`; proceso/109) | https://polyhaven.com/a/farm_soil | Amal Kumar | CC0 |
| `generados/materiales/revoque.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/white_plaster_rough_01 | Rob Tuytel | CC0 |
| `generados/materiales/paja.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/reed_roof_04 | Rob Tuytel | CC0 |
| `generados/materiales/palma.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/thatch_roof_angled | Rob Tuytel, Dimitrios Savva | CC0 |
| `generados/materiales/madera.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/rough_wood | Rob Tuytel | CC0 |
| `generados/materiales/troncos.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/wood_trunk_wall | Amal Kumar | CC0 |
| `generados/materiales/cana.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/bamboo_wall | Amal Kumar | CC0 |
| `generados/materiales/bambu.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/bamboo_wall_02 | Amal Kumar | CC0 |
| `generados/materiales/teja.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://polyhaven.com/a/clay_roof_tiles_02 | Amal Kumar | CC0 |
| `generados/materiales/tela.jpg` (detalle y normal empaquetados, `tools/materiales/materiales.py`) | https://ambientcg.com/view?id=Fabric030 | Lennart Demes (ambientCG) | CC0 |
| `generados/utileria/utileria.json` (pieza «cesto») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/wicker_basket_02 | Kuutti Siitonen | CC0 |
| `generados/utileria/utileria.json` (pieza «canasto») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/wicker_basket_01 | Kuutti Siitonen | CC0 |
| `generados/utileria/utileria.json` (pieza «vasija») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/planter_pot_clay | Amal Kumar | CC0 |
| `generados/utileria/utileria.json` (pieza «cuenco») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/wooden_bowl_01 | Oliver Harries | CC0 |
| `generados/utileria/utileria.json` (pieza «batea») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/carved_wooden_plate | Jan Martens | CC0 |
| `generados/utileria/utileria.json` (pieza «tronco») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/dead_tree_trunk_02 | Jenelle van Heerden, Rico Cilliers | CC0 |
| `generados/utileria/utileria.json` (pieza «toconcillo») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/tree_stump_01 | Rob Tuytel | CC0 |
| `generados/utileria/utileria.json` (pieza «ramas») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/dry_branches_medium_01 | Rico Cilliers | CC0 |
| `generados/utileria/utileria.json` (pieza «astillas») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/bark_debris_01 | Greg Zaal, Jenelle van Heerden | CC0 |
| `generados/utileria/utileria.json` (pieza «fogon») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/stone_fire_pit | Sebastian Platen | CC0 |
| `generados/utileria/utileria.json` (pieza «batata») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/sweet_potato | Jan Martens | CC0 |
| `generados/utileria/utileria.json` (pieza «bananas») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/bananas | Alexander Shulha | CC0 |
| `generados/utileria/utileria.json` (pieza «losa») y su casilla de `atlas.jpg` (`tools/materiales/utileria_blender.py`, `utileria.py`) | https://polyhaven.com/a/rock_07 | Jenelle van Heerden | CC0 |

Las piezas «sacos», «troncos_pila», «mortero», «batan», «piedras», «cerco_palos», «cerco_cana» y «carreta» son obra propia (primitivas de Blender) con las texturas de tela, madera, piedra tosca y caña de arriba.

## Sonidos grabados (`audio/grabado/`; `proceso/93-materiales-y-sonido`)

Bajados con `tools/audio/oga_bajar.py` (verifica que la página de OpenGameArt ofrezca CC0) y `tools/audio/commons_bajar.py` (licencia leída de la API de Wikimedia Commons; solo CC0, dominio público o CC BY). Recortados, superpuestos, en bucle y llevados a la sonoridad de su categoría con `tools/audio/grabados.py`. Nada de gritos de guerra de un pueblo: solo esfuerzo y gentío sin palabras (regla de los historiadores).

| Archivos | Fuente | Autor | Licencia |
|---|---|---|---|
| `grabado/golpe_metal_1..4.ogg`, `grabado/pelea_bucle.ogg` | https://opengameart.org/content/20-sword-sound-effects-attacks-and-clashes | StarNinjas | CC0 |
| `grabado/golpe_madera_1..3.ogg`, `grabado/pelea_bucle.ogg` | https://opengameart.org/content/medieval-sound-effects-weapon-impacts | MedicineStorm | CC0 |
| `grabado/golpe_cuerpo_1.ogg` | https://opengameart.org/content/3-melee-sounds | remaxim | CC0 |
| `grabado/golpe_cuerpo_2.ogg`, `grabado/golpe_cuerpo_3.ogg` | https://opengameart.org/content/100-cc0-sfx | rubberduck | CC0 |
| `grabado/derrumbe_1.ogg`, `grabado/derrumbe_2.ogg`, `grabado/trabajo_martillo_bucle.ogg` | https://opengameart.org/content/100-cc0-metal-and-wood-sfx | rubberduck | CC0 |
| `grabado/tiro_flecha_1..3.ogg` | https://opengameart.org/content/swishes-sound-pack | artisticdude | CC0 |
| `grabado/esfuerzo_1..6.ogg`, `grabado/carga_1.ogg`, `grabado/carga_2.ogg`, `grabado/pelea_bucle.ogg` | https://opengameart.org/content/male-gruntyelling-sounds | HaelDB | CC0 — doble licencia en OpenGameArt (CC0 u OGA-BY 3.0): se usa la CC0 |
| `grabado/derrumbe_1.ogg`, `grabado/derrumbe_2.ogg` | https://opengameart.org/content/35-wooden-crackshitsdestructions | qubodup (de Independent Nu Ljudbank) | CC0 |
| `grabado/derrumbe_1.ogg`, `grabado/derrumbe_2.ogg` | https://opengameart.org/content/fire-crackling | AntumDeluge | CC0 |
| `grabado/galope_bucle.ogg` | https://opengameart.org/content/horse-trotting | EZduzziteh | CC0 |
| `grabado/trabajo_hacha_bucle.ogg` | https://opengameart.org/content/tree-chop-fall-thud | kheetor | CC0 |
| `grabado/trabajo_martillo_bucle.ogg` | https://opengameart.org/content/saw-or-wood-impact | StarNinjas | CC0 |
| `grabado/trabajo_azada_bucle.ogg` | https://opengameart.org/content/shovel-sound | themightyglider | CC0 |
| `grabado/trabajo_pico_bucle.ogg` | https://opengameart.org/content/breaking-rock | themightyglider | CC0 |
| `grabado/ambiente_monte_loop.ogg` | https://opengameart.org/content/ambient-bird-sounds | isaiah658 | CC0 |
| `grabado/ambiente_sabana_loop.ogg` | https://opengameart.org/content/crickets-ambient-noise-loopable | Wolfgang_ | CC0 |
| `grabado/barrito_1.ogg`, `grabado/barrito_2.ogg` | https://commons.wikimedia.org/wiki/File:Elephant_voice_-_trumpeting.ogg | தகவலுழவன் (Wikimedia Commons) | CC0 |
| `grabado/ambiente_ranas_loop.ogg` | https://commons.wikimedia.org/wiki/File:Night_Chorus_of_Frogs_and_Toads_in_Niger_Delta.ogg | ElemePodcast (Wikimedia Commons) | CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/) |

## Respuesta y jugo (`audio/jugo/`; `proceso/113-respuesta-y-jugo`)

Foley corto y sin palabras para la orden (debajo del instrumento del pueblo), la unidad que sale, la entrega en el depósito y la muerte sin gritos (cuerpo que cae y arma que se suelta). De las mismas bajadas CC0 de OpenGameArt (licencia verificada en cada página por `tools/audio/oga_bajar.py`), recortados, filtrados y llevados a la sonoridad de su categoría con `tools/audio/jugo.py` (medidas en `tools/audio/medidas_jugo.json`).

| Archivos | Fuente | Autor | Licencia |
|---|---|---|---|
| `jugo/orden_mover_1..3.ogg`, `jugo/orden_atacar_1..3.ogg`, `jugo/orden_juntar_1.ogg`, `jugo/aparece_1..2.ogg`, `jugo/entrega_1..2.ogg` | https://opengameart.org/content/rpg-sound-pack | artisticdude | CC0 |
| `jugo/orden_juntar_2.ogg`, `jugo/orden_construir_1..2.ogg`, `jugo/orden_refugio_2.ogg` | https://opengameart.org/content/100-cc0-metal-and-wood-sfx | rubberduck | CC0 |
| `jugo/orden_refugio_1.ogg`, `jugo/aparece_1..2.ogg`, `jugo/caida_2..3.ogg` | https://opengameart.org/content/100-cc0-sfx | rubberduck | CC0 |
| `jugo/caida_1.ogg`, `jugo/arma_madera_1..2.ogg`, `jugo/arma_metal_1..2.ogg` | https://opengameart.org/content/68-workshop-sounds | bart | CC0 |

## Realismo 2: hojas de la vegetación (generadas con IA, local)

| Archivo | Uso |
|---|---|
| `generados/vegetacion/<clave>.webp` (queñua, molle, coigüe, araucaria2, mata atlántica, enebro, acacia, tropical, bambú, palma pinada, palma en abanico, ichu, helecho, arbusto) | Atlas de 2 × 2 ramitas por especie, pintadas con FLUX schnell en local (ComfyUI) sobre negro y recortadas (`tools/vegetacion_texturas.py`; prompts en `data/arte_vegetacion.json → texturas`). Material generado por IA, se marca como tal |
| `ui/arte/<pueblo>/gouache/guia*.webp` (umu, kimche, tujá, mänäkos, mais-velho, phra) | Retratos e íconos en gouache de la unidad que toma los sitios, pintados con FLUX schnell en local (ComfyUI; `proceso/81-arte-y-detalle/guias`). Material generado por IA, se marca como tal |
| `generados/modelos/**/*_Image_0_n.jpg` | Normales derivadas del color de los edificios (`tools/normales_modelos.py`): obra propia a partir de las texturas generadas |

## Relieve y agua de lugares reales (`data/relieve/`)

Los mapas de las misiones con nombre se arman con `tools/relieve_real.py` a partir de dos fuentes:

- **Elevación**: Copernicus DEM GLO-30. © DLR e.V. 2010-2014 y © Airbus Defence and Space GmbH 2014-2018, provisto bajo COPERNICUS por la Unión Europea y la ESA. El uso es libre con esta atribución.
- **Ríos, canales y lagos**: © colaboradores de OpenStreetMap, bajo licencia ODbL (https://www.openstreetmap.org/copyright). Las capas de agua de `data/relieve/*.json` derivan de OSM y se distribuyen bajo la misma licencia ODbL.

Cada archivo guarda el centro del recorte, su lado en km y la fuente. En los lugares discutidos o estimados, la nota del lugar dice «aprox».

## Animaciones (`animaciones/kaykit/`)

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| personas_kaykit.glb | https://kaylousberg.itch.io/kaykit-character-animations (KayKit Character Animations 1.1, descarga gratuita «Free 1.1», `KayKit_Character_Animations_1.1.zip`): esqueleto `Rig_Medium` con el maniquí, y 29 de sus 161 animaciones (las 13 de los aldeanos: Idle_A, Walking_A, Running_A, Chopping, Pickaxing, Digging, Working_A, Hammering, Interact, PickUp, Hit_A, Death_A, Melee_1H_Attack_Chop; y las de los soldados: Death_B, Hit_B, Throw, Melee_1H_Attack_Stab, Melee_2H_Attack_Chop, Melee_2H_Attack_Stab, Melee_2H_Idle, Melee_Dualwield_Attack_Slice, Melee_Block_Hit, Melee_Blocking, Ranged_Bow_Draw, Ranged_Bow_Release, Ranged_Bow_Idle, Ranged_2H_Shoot, Ranged_2H_Reload, Ranged_2H_Aiming), juntadas en un solo glTF con `tools/kaykit_extraer.py` (antes `aldeano_kaykit.glb`, proceso/27-animaciones) | Kay Lousberg (www.kaylousberg.com) | CC0 1.0 (texto en `animaciones/kaykit/License.txt`; el crédito no es obligatorio) |

El cuerpo del aldeano (ropa, tocados, herramientas) es obra propia, armado con código en `src/game/aldeano_animado.gd`; del paquete se usa el esqueleto y el movimiento. La orientación de la herramienta en la mano sigue la de las armas de KayKit Character Pack: Adventurers (https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0, CC0), que solo se miró y no se incluye.

## Íconos de la interfaz (`ui/iconos/`)

Siluetas de [game-icons.net](https://game-icons.net), con licencia **CC BY 3.0** (https://creativecommons.org/licenses/by/3.0/). **Cambios:** se recolorearon con la paleta del juego (material neutro, o el color natural del recurso), se encuadraron en un marco fijo, se les agregó un contorno oscuro y una luz desde arriba a la izquierda, y se exportaron a PNG de 32 y 64 px con `tools/iconos_render.py`. Las siluetas originales están en `ui/iconos/fuentes/` y el pedido en `ui/iconos/catalogo.json`. La atribución que pide la licencia: «Ícono de <autor>, game-icons.net, CC BY 3.0».

| archivo | fuente (URL exacta) | autor | licencia |
|---|---|---|---|
| alimento_32.png, alimento_64.png | https://game-icons.net/1x1/delapouite/corn.html | Delapouite | CC BY 3.0 |
| madera_32.png, madera_64.png | https://game-icons.net/1x1/delapouite/wood-pile.html | Delapouite | CC BY 3.0 |
| piedra_32.png, piedra_64.png | https://game-icons.net/1x1/delapouite/stone-pile.html | Delapouite | CC BY 3.0 |
| riqueza_32.png, riqueza_64.png | https://game-icons.net/1x1/lorc/cut-diamond.html | Lorc | CC BY 3.0 |
| atacar_32.png, atacar_64.png | https://game-icons.net/1x1/lorc/crossed-swords.html | Lorc | CC BY 3.0 |
| patrullar_32.png, patrullar_64.png | https://game-icons.net/1x1/lorc/cycle.html | Lorc | CC BY 3.0 |
| campana_32.png, campana_64.png | https://game-icons.net/1x1/lorc/ringing-bell.html | Lorc | CC BY 3.0 |
| investigar_32.png, investigar_64.png | https://game-icons.net/1x1/lorc/magnifying-glass.html | Lorc | CC BY 3.0 |
| vida_32.png, vida_64.png | https://game-icons.net/1x1/zeromancer/heart-plus.html | Zeromancer | CC BY 3.0 |
| velocidad_32.png, velocidad_64.png | https://game-icons.net/1x1/lorc/run.html | Lorc | CC BY 3.0 |
| escudo_32.png, escudo_64.png | https://game-icons.net/1x1/sbed/shield.html | Sbed | CC BY 3.0 |
| carga_32.png, carga_64.png | https://game-icons.net/1x1/lorc/swap-bag.html | Lorc | CC BY 3.0 |
| hacha_32.png, hacha_64.png | https://game-icons.net/1x1/lorc/wood-axe.html | Lorc | CC BY 3.0 |
| pico_32.png, pico_64.png | https://game-icons.net/1x1/lorc/mining.html | Lorc | CC BY 3.0 |
| canasta_32.png, canasta_64.png | https://game-icons.net/1x1/delapouite/basket.html | Delapouite | CC BY 3.0 |
| martillo_32.png, martillo_64.png | https://game-icons.net/1x1/lorc/claw-hammer.html | Lorc | CC BY 3.0 |
| yunque_32.png, yunque_64.png | https://game-icons.net/1x1/lorc/anvil.html | Lorc | CC BY 3.0 |
| engranaje_32.png, engranaje_64.png | https://game-icons.net/1x1/lorc/cog.html | Lorc | CC BY 3.0 |
| riego_32.png, riego_64.png | https://game-icons.net/1x1/delapouite/watering-can.html | Delapouite | CC BY 3.0 |
| arco_32.png, arco_64.png | https://game-icons.net/1x1/lorc/pocket-bow.html | Lorc | CC BY 3.0 |
| vigia_32.png, vigia_64.png | https://game-icons.net/1x1/lorc/semi-closed-eye.html | Lorc | CC BY 3.0 |

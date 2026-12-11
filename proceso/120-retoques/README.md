# 120 · Retoques de arte e interfaz (EN CURSO, WIP)

**Pedido:** el paquete de retoques de `PENDIENTES.md` (T1–T4, T6, T10, M3, M4), solo imagen e interfaz; el hash no cambia (827098674). T5 queda para la etapa 118 (siluetas).

**Estado:** se cortó a pedido del coordinador (el repo se muda de disco). El código está hecho; **faltan** las capturas de después (salvo T1), las pruebas y la documentación (`PENDIENTES.md`, índice, `docs/09-estado.md`).

## Qué se hizo (código y datos)

| # | Hecho | Dónde | Verificado |
|---|---|---|---|
| T1 | Sendas más angostas, oscuras y con eje marcado, que aparecen antes (por_paso 10 → 24, umbral 40 → 24, lleno 420 → 300, vecino 45 → 22 %, color 7a583c, borde y oscuro del eje nuevos); anillo de pasto gastado más chico (130 %, fuerza 40) | `data/ambiente.json → sendas, mosaico.desgaste`, `ground.gdshader` | Sí: al minuto 2 el tránsito llegaba a 148 de 420 y casi no se pintaba; ahora se ven sendas oscuras (`capturas/antes_caminos_m2_*.jpg` y `despues_caminos_m2_*.jpg`) |
| T2 | Lindero bajo (6 → 3 cm) y redondeado; agua del arrozal visible de cerca (`canopia_pct` 25) con matas de arroz más paradas y separadas; malla de cerca de las matas (hojas con nervio, 3 tarjetas cruzadas, más hojas en tef y arroz) hasta 30 de distancia | `granjas.gd`, `granja_suelo.gdshader`, `base_linda.gd`, `data/arte_granjas.json` | Falta captura |
| T3 | Herramienta propia al cosechar por pueblo (`acciones.cosechar.por_civ`: chakitaqlla andina, hoz nueva para arroz, tef y trigo); entre hileras camina con pasos (sin la histéresis de la animación) | `aldeano_animado.gd`, `world_view.gd`, `data/arte_animaciones.json` | Falta captura |
| T4 | Ariete rehecho en Blender: cumbrera más alta, faldones que no tapan las ruedas, cueros claros y oscuros con manchas, faja del equipo a lo largo de cada faldón, tronco que asoma 0,3 adelante con cabeza de hierro, ruedas más grandes (6,6 k triángulos) | `tools/murallas/asedio.py` → `assets/generados/asedio/ariete.glb` | Antes: `capturas/ariete_antes_*.jpg`; falta después |
| T6 | El recinto sin piezas en el patio (casa colonial de Castilla y Portugal) lleva andamio alrededor del cerco; antes no llevaba ninguno | `pulido.gd`, `data/arte_estado_edificio.json → obra.recintos.andamio_sin_piezas` | Antes: `capturas/obra_castilla_antes.jpg`; falta después |
| T10 | `tests/control_cruza.gd` usa los argumentos de su encabezado si no se le pasan | `tests/control_cruza.gd` | Sí: sin argumentos, 1146 iguales, 163 no se sabe, 0 distintos, **OK** |
| M3 | Velo de hojas que tiembla (brillo en el contorno y manchas de luz) sobre el oculto, para el dueño y sus aliados, nunca para el rival | `shaders/sigilo_velo.gdshader`, `world_view.gd`, `data/interfaz.json → mundo.sigilo` | Falta captura (`tools/sigilo_foto.gd`) |
| M4 | Escalinatas del Qhapaq Ñan en las laderas (III y IV): gradas a altura constante en el empedrado con losa, solo con pendiente | `ground.gdshader`, `world_view.gd`, `data/arte_piezas.json → caminos.escalinata` | Falta captura (`tools/escalinata_foto.gd`) |

## Para retomar

- Reimportar (`godot --headless --import`) por el GLB del ariete y el sombreador nuevo.
- Capturas: `proceso/120-retoques/lote.sh` (lanzador privado en `LANZAR`), `tools/sigilo_foto.gd` (`--velo=0` para el antes) y `tools/escalinata_foto.gd` (`--escalinata=0` para el antes). Pasar las PNG a JPG ≤ 300 KB.
- Pruebas: test_determinism (hash 827098674), civ_smoke, test_paleta, materiales_utileria, control_cruza, mecanicas y un autotest con ventana (`--civ=tawantinsuyu --terreno=cerro`). Ninguna corrida todavía salvo control_cruza.
- Después: marcar en `PENDIENTES.md`, índice `proceso/README.md` y `docs/09-estado.md`.

## Tropiezos

- Las tomas de granja con `--cam=demo,4,5` caían en las bayas: se pasó a `brecha_fotos.gd` con el blanco `granja`.
- La toma del sigilo con el blanco `monte` no tenía gente: se hizo `tools/sigilo_foto.gd`, que manda a talar a seis aldeanos.

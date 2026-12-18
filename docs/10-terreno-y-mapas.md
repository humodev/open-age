# 10 — Terreno y mapas (plan)

Pedido del autor (2026-11-13): mejorar mucho el terreno y los tipos de mapa; que los mapas se parezcan a sitios geográficos reales (sin nombre en escaramuza, con nombre en las campañas); y que los modelos 3D se vean como una continuación del suelo, como en AoE, y no como un bloque apoyado encima.

## 1. Relieve real para las campañas
- **Datos de elevación abiertos**: Copernicus DEM GLO-30 (30 m, licencia abierta con atribución) o SRTM (dominio público). Para cada misión se recorta el área real (Ollantaytambo, Curalaba, Serra da Barriga, la isla de Ayutthaya, Gondar, Mbororé…) y se reduce a la grilla del mapa.
- **Agua real**: los ríos se toman de la hidrografía (OpenStreetMap, ODbL, con atribución) o se tallan desde el modelo de elevación.
- **Dos niveles de detalle**: la imagen usa el relieve continuo de alta resolución; la simulación sigue usando niveles enteros derivados de él, para el bono de altura, la pendiente de los andenes y el determinismo.
- El escalado vertical se ajusta para que se lea como juego y no como maqueta plana.

## 2. Tipos de mapa para escaramuza inspirados en geografías reales
Generados por ruido, pero calibrados para parecerse a paisajes reales sin nombrarlos:
- Valle andino con terrazas, quebradas y un río encajonado.
- Altiplano: llano alto, lagunas y cerros aislados.
- Bosque templado: araucarias, claros y lluvia de volcanes.
- Selva y río: monte denso, ríos anchos con islas y bañados.
- Meseta con ambas: mesetas de laderas abruptas y valles.
- Delta: llanura aluvial con canales, arrozales y crecidas.
- Sierra con mata atlántica: lomas suaves y bosque húmedo.

Cada uno tiene su paleta, su vegetación y su distribución de recursos.

## 3. Materiales del suelo
- **Mezcla por textura** (splat map): pasto, tierra, roca, arena, barro, nieve y pasto seco, elegida por pendiente, altura, humedad y bioma, con texturas CC0 (ambientCG, Poly Haven).
- **Proyección triplanar** en barrancos, para que la roca no se estire.
- **Detalle en el suelo**: pasto, flores, piedras y ramas instanciados, que se desvanecen con la distancia.

## 4. Modelos integrados al suelo
- **Huella aplanada con transición**: el terreno se aplana bajo el edificio y se funde suavemente con el entorno (hoy exige terreno parejo y queda un escalón).
- **Suelo pisado pintado en la mezcla** alrededor de cada edificio: tierra, piedra, caminos de entrada. El edificio "asienta" en lugar de flotar.
- **Hundir unos centímetros** cada modelo y sumar oclusión de contacto (calcomanía de sombra).
- **Modelos generados sin base propia**: el prompt pide "sin plataforma ni suelo", porque varios conceptos salieron con base de diorama. Los que la traen se recortan en Blender.
- **Caminos, campos y huellas** como pintura del suelo, no como objetos.
- **Escala coherente**, observación del autor del 2026-11-13 en una partida de Palmares. Las casas y edificios chicos se ven diminutos al lado de los aldeanos, mientras el centro, que es un modelo generado, se ve grande. Se resuelve así:
  - Una tabla de alturas de referencia en `data/`: aldeano, casa, edificio de producción, capital y torre, en metros y en casillas.
  - Cada modelo, procedural o generado, se escala por esa altura y no solo por su huella.
  - La regla de un aldeano adulto mide alrededor de un tercio de la altura de una casa.
  - Se valida con una captura de lado a lado de cada civilización.
- **Velocidad de las unidades**, la misma observación: los aldeanos parecen moverse demasiado rápido. Esa prueba corría a ×4, pero igual hay que medirla a ×1 contra el tamaño visual. Hoy el aldeano anda 1,25 casillas por segundo. Si la escala cambia, se revisan las velocidades en `data/unidades.json` y la cadencia de los pasos de la animación.

## Estado (2026-11-13)
- Hecho: materiales del suelo y edificios asentados; 11 tipos de mapa con relieve continuo; relieve real en las 24 misiones (`tools/relieve_real.py`, `data/relieve/`); huella aplanada; detalle del suelo por bioma.
- Hecho también: escala coherente (`reglas.json` → `escala_visual`), velocidad al 90 %, zancada atada a la distancia, y tres modelos de Meshy regenerados sin base.
- Falta: mirar con el autor si la escala y la velocidad quedaron bien a ×1.

## 5. Orden propuesto
1. Mezcla de materiales y edificios integrados al suelo (es lo que más cambia la imagen).
2. Relieve continuo en la imagen y tipos de mapa nuevos.
3. Recortes reales para las 24 misiones con su atribución.
4. Detalle en el suelo y vegetación por bioma.
5. Escala y velocidad (sección 4), junto con la regeneración de modelos sin base, para medir todos los modelos una sola vez.

## 6. Megaazar y Megaazar de tierra (proceso/123, D-043)
Pedido del autor (2026-12-18): «un megarandom y un megarandom de tierra consistentes, como tiene el AoE4».
- **Qué es**: dos terrenos más (`megaazar`, `megaazar_tierra`) que con la semilla de la partida sortean una **receta**: un centro (llanura, cerro, hoya), un agua (seca, arroyos, río con vados, islas), un relieve, un monte (ralo, isletas, monte cerrado con picadas, galería), unas peñas (peñascos, crestas), lagunas o no, un reparto de recursos (parejo, vetas ricas al medio, vetas lejanas ricas, piedra disputada) y un bioma (cualquiera de los cinco). Todo en `data/reglas.json → megaazar`: pesos, exclusiones (`excluye`, `requiere`, `solo`) y lo que cambia cada versión.
- **De tierra**: sin islas; el río sale «vadeable» (no llega al centro y tiene tres vados por costura); lagunas y arroyos sí.
- **Las piezas** son las de los cinco mapas con pregunta, armadas en el marco de cada base (`src/sim/sim_formas.gd`, tipo `mega`): todas las bases reciben lo mismo, con 2 a 8 jugadores.
- **Consistente**: antes de poner nada, la receta esculpida pasa por `SimFormas.consistent` (toda base llega a las demás, al centro y a los sitios; el rodeo que pone el terreno al centro, al sitio más cercano y a las demás bases no difiere entre bases más que `consistencia`). Si no pasa, se sortea otra con el mismo rng; después de `intentos`, sale la de `respaldo`. Lo demás (sitios separados de proceso/105, recursos por base, inalcanzables, claro de las bases) lo valida `tests/mapas_validos.gd -- --megaazar` sobre cientos de tiradas.
- **Se lee**: la receta («Megaazar: cerro con río con vados y monte cerrado, bioma etíope») sale al arrancar, en la carga de una partida guardada y en el resumen final. Guardar y cargar la vuelve a sortear igual (sale entera de la semilla).
- Las campañas y los demás mapas no cambian; el «al azar» sigue siendo uno de los cinco mapas con pregunta.

## Riesgos
- **Rendimiento**: la malla de 256×256, la mezcla de texturas y el detalle instanciado entran en el presupuesto actual (140 fps a ×6), pero hay que medirlos.
- **Determinismo**: los recortes de elevación son archivos de datos; la simulación usa solo sus niveles enteros.
- **Licencias**: Copernicus y OpenStreetMap exigen atribución en `assets/CREDITOS.md`.

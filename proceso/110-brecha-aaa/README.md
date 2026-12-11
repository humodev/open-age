# 110 · La brecha con un AAA (2026-12-10)

## Pedido

> El autor: «¿Qué tenemos por delante, de acuerdo al equipo, para seguir acercándonos en look and feel a un juego AAA como AoE? Las granjas están bastante mal (eso ya lo hace `proceso/109`). Además de esto, ¿seguimos viendo por dónde crecer?»

Lo hace un **panel**: dirección de arte AAA, artista técnico, diseño de sensación e interfaz, dirección de sonido y dos veteranos del AoE4. **Solo revisión**: no se tocó el juego ni los datos; se sumó una herramienta de capturas. La comparación con lo común y lo propio de cada pueblo la hace `proceso/112`.

El resultado está en **[`docs/analisis/brecha-aaa.md`](../../docs/analisis/brecha-aaa.md)**: la nota de cada área contra el AoE4, los cinco problemas que más se ven y la hoja de ruta de 15 etapas.

## Paso a paso

1. **Lectura**: `CLAUDE.md`, `docs/09-estado.md`, `docs/diseno/32`, `docs/catalogo-3d.md`, `docs/analisis/aoe4-*.md` y las etapas 76, 78, 81, 93, 100, 101, 106 y 107.
2. **Herramienta de capturas** (nueva):
   - `tools/brecha_fotos.gd` saca varias tomas de una misma partida en una sola corrida. Cada toma es `nombre@blanco@zoom[@inclinación]`. Los blancos son `base`, `base1`, `demo`, `monte`, `agua`, `borde`, `pelea` (la celda con más unidades de dos dueños), `granja`, `frente` (borde de la niebla), `centro` o `x;z`. Solo mira: no toca la simulación.
   - `tools/brecha_capturas.sh` es el lanzador privado. Corre con tope de 4 GB (`systemd-run`) y no arranca con menos de 6 GB libres ni con 3 Godot de prueba ya corriendo.
3. **81 capturas de `main`**, a 1400 de ancho y de menos de 300 KB cada una, en `capturas/`:
   - la base de los seis pueblos en las edades I a IV, a distancia de juego (zoom 34) y de cerca (zoom 14) en la I y la IV;
   - batalla, asedio, obras, bosque, animales y maravilla;
   - una partida con niebla: su borde, el borde del mapa y el HUD;
   - tres partidas IA contra IA adelantadas a los minutos 18 (Río), 25 (Monte) y 30 (Vados), en modo observador;
   - la silueta de todos los edificios de cada pueblo (zoom 58, sin interfaz);
   - el menú.
4. **Comparación** con las 21 capturas del AoE4 del autor (descritas con palabras en el análisis, nunca copiadas) y con los dos análisis de video.
5. **Notas y hoja de ruta** en `docs/analisis/brecha-aaa.md`.

## Hoja de contacto

Las bases, edades I a IV de izquierda a derecha (Tawantinsuyu, mapuches, guaraníes):

![bases 1](hoja_bases_lejos.jpg)

Etiopía, Palmares, Ayutthaya:

![bases 2](hoja_bases_lejos_2.jpg)

De cerca, edad I de los seis y edad IV:

![cerca](hoja_bases_cerca.jpg)
![cerca 2](hoja_bases_cerca_2.jpg)

Batalla (arriba) y asedio (abajo):

![combate](hoja_combate.jpg)

Obras, bosque, animales y maravilla:

![escenas](hoja_escenas.jpg)

Niebla, borde del mapa, HUD, menú y observador:

![niebla y hud](hoja_niebla_hud.jpg)

Partidas de IA a los minutos 18, 30 y 25: bases, granjas, agua, borde y monte:

![partidas](hoja_partidas.jpg)

Todos los edificios de cada pueblo, de lejos (silueta):

![siluetas](hoja_siluetas.jpg)

## Lo que dijo el panel, en corto

**Nota media: 4,6 sobre 10** contra el AoE4.

| Nota | Áreas |
|---|---|
| 7 | Menú |
| 6 | Luz, vegetación, cámara, interfaz y clima (el AoE4 tampoco tiene clima) |
| 4 a 5 | Suelo, agua, edificios, unidades, vida ambiente, respuesta, sonido, aprender a jugar y fluidez |
| 3 | Efectos de combate y niebla |

Lo que más se ve:

1. El suelo parejo, de un solo color.
2. La maqueta que queda a la vista: los cercos de caja blanca de los centros de la IV, el centro etíope, los bultos blancos guaraníes, las llamas sin textura y el asedio procedural.
3. La niebla parda que se lee como barro.
4. La obra que no sube.
5. Las peleas casi sin efectos.

Las primeras cinco etapas propuestas son:

1. La niebla.
2. El suelo en mosaico.
3. Sacar la maqueta.
4. La obra que sube.
5. La respuesta a cada clic.

## Tropiezos

- **Los lotes encadenados se esperaban a sí mismos.** Para encadenar los lotes usé `while pgrep -f lote_bases.sh`, pero ese texto estaba en la propia línea de comandos del que esperaba, así que nunca terminaba. Lo corté y corrí los lotes uno detrás del otro en el mismo comando. Para la próxima: anclar el `pgrep` o esperar por un archivo.
- **La espera por recursos.** Otros agentes tenían 3 Godot de prueba (torneos, `guardado`) y el lanzador esperó varias veces hasta que bajaron. Cada corrida tarda 25–60 s; las de IA adelantada, más.
- **La Guía abierta.** En la partida IA contra IA del minuto 30 apareció abierta sola y tapa las capturas `ia30_*`. Se dejó como hallazgo (etapa 15 de la hoja de ruta).
- **El cache de importación.** La copia de trabajo no tenía `.godot/`; se copió el de `main` (1,4 GB, en disco, no en `/tmp`).

## Pruebas

No se tocó `src/` ni `data/`, así que el hash no cambia (no se corrieron las pruebas de simulación). La herramienta corrió 42 veces sin errores.

## Commits

- Proceso 110: revisión de la brecha con un AAA (capturas, notas por área y hoja de ruta) y `tools/brecha_fotos.gd`.

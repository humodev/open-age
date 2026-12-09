# 88 · Análisis de un FFA de AoE4 a 400 de población (2026-12-09)

> **Pedido:** mirar un video de 49 minutos de un jugador de punta de AoE4 (Beastyqt: todos contra todos de 8, mapa grande con mucha agua, se muda de base y arma un ejército de 400) con los expertos de AoE (veterano y analista de torneos), el equipo de arte (artista, prompter, historiador) y un jugador nuevo; comparar gráficos, mapa, forma de jugar y escala con una partida nuestra de 8 en mapa grande, y decir qué nos falta, cuánto cuesta y qué es lo que más nos frena.
>
> **Análisis completo:** [`docs/analisis/aoe4-video-ffa.md`](../../docs/analisis/aoe4-video-ffa.md).
>
> El video es contenido ajeno: se usó solo para el análisis y **no hay ningún cuadro suyo en el repositorio**; todo lo de AoE4 está descrito con palabras. Las imágenes de esta página son todas nuestras. Solo documentos: no se tocó código ni datos.

## Resultado

- **Lo que más nos frena: el rendimiento de la simulación tardía.** En nuestra partida de 8 IA expertas en mapa grande, pasado el minuto 20 un tick cuesta **109–146 ms de mediana** (presupuesto: 100 ms) con **170–190 de población por jugador**; el video juega con 400. Sin esto no hay FFA grande, ni 400, ni transmisión, ni red a 8, y no se puede medir el resto. Argumento completo en la sección 8 del análisis.
- **Cinco brechas principales:** (1) rendimiento tardío, crítico; (2) la IA no escala: 167/190 al minuto 35 con tope 400, no termina a nadie y no se muda, alto; (3) mapas sin forma: el llano de 8 alejado es una planicie parda casi vacía, alto; (4) lectura en masa: el color del equipo por partes de la ropa no se lee en peleas de 300, alto; (5) macro de producción e interfaz de FFA (cola global con 27 cuarteles, avisos de 7 rivales que tapan lo propio), alto.
- **Lo que ya está cerca:** la base de cerca (luz, suelo, cultivos, color del equipo en los edificios), la lista de jugadores con edad y puntaje, los avisos con lugar y motivo, la maravilla como reloj.
- **Lo que no se copia:** la guerra naval (D-020). La primera mitad del video es en el mar; para nosotros es un hueco a llenar con ríos, vados y canoas.

## Paso a paso

1. **Cuadros del video**, fuera de git en `/home/humodev/_01_Projects/aoe-video-analisis/`: uno cada 15 s a 1280 px (196 cuadros) y dos ráfagas de uno cada 2 s (la batalla grande en v43:10 y el ataque a la base vieja en v24:10). Hojas de 4×3 con el minuto impreso (`hoja.py`, Pillow): 19 hojas en vez de 220 imágenes; cuatro cuadros leídos a tamaño completo (interfaz, 27 cuarteles, la batalla).
2. **El reloj del juego va 3:17 adelante del video** (el video corta la exploración). El análisis da los dos tiempos.
3. **Nuestra partida**: `--aivai --civs=tawantinsuyu,mapuches,guaranies,etiopia,palmares,ayutthaya,azar,azar --tamano=grande --pob=400 --dificultad=experta --terreno=llano --seed=11 --speed=8 --serie=120,300,600,900,1500 --shot=… --shot-at=2100`, dentro de `systemd-run --scope -p MemoryMax=4G`. Mapa de 296 casillas. `--pob=400` funciona desde la línea de comandos (el menú llega a 300).
4. **Velocidad y ticks**: de los horarios de las capturas y de la telemetría (`tick_lento`). Aparte, `--demo=batalla` y una toma alejada al minuto 12 (`--cam=b0,b0,70`).
5. Análisis por áreas (gráficos, mapa, cómo juega un profesional, cómo lo vive un jugador común), brechas con gravedad y esfuerzo, oportunidades y pasos.

## Nuestra partida de 8, minuto a minuto

| Minuto | Población (inca) | Edad | Velocidad real (pedida ×8) | Tick, mediana |
|---|---|---|---|---|
| 2 | 15/20 | I | ×4,0 (2–5) | 32 ms (0–10) |
| 5 | 31/40 | I | ×2,6 (5–10) | |
| 10 | 48/55 | II (2 sitios) | ×2,3 (10–15) | 56 ms (10–20) |
| 15 | 85/90 | III | ×1,1 (15–25) | |
| 25 | 139/170 | III | ×0,8 (25–35) | 109 ms (20–25), 146 ms (25–30) |
| 35 | 167/190 | III (dos rivales en la IV) | | 116 ms (30–35), picos de 186 |

Un torneo de otro agente corría al mismo tiempo en la máquina: las velocidades son una cota baja, pero los ticks de más de 100 ms aparecen también en `proceso/79` (4 contra 4 tardío, 50–65 ms con la mitad de jugadores).

En el video, a la misma hora del juego: 48/50 en el 10, 83/90 en el 15, 136/170 en el 25 y **400 en el 36**, con 27 edificios militares y más de 20 000 de alimento en banca. **Hasta el 25 nuestra IA va a la par; la diferencia se abre después** (136 → 400 contra 139 → 167).

**Minuto 2.** La base inca de arranque: kancha, almacenes, llamas, la lista de los 8 arriba a la derecha.

![Minuto 2, FFA de 8](img/min02.jpg)

**Minuto 5.**

![Minuto 5](img/min05.jpg)

**Minuto 10.**

![Minuto 10](img/min10.jpg)

**Minuto 12, cámara alejada al máximo.** El mapa de 8 visto de arriba: una llanura parda casi lisa con bosquecitos sueltos; la base compacta en el medio. En el video, cada pantalla tiene costa, monte cerrado, lagos o caminos.

![Minuto 12, alejado](img/min12_lejos.jpg)

**Minuto 15.** Edad III (de 48 a 85 de población en 5 minutos), 85/90, andenes con cultivo. Avisos: sitio sagrado tomado, «¡Nos atacan!».

![Minuto 15](img/min15.jpg)

**Minuto 25.** 139/170. Los avisos dicen dónde y por qué (ruta a la feria cortada, aldeanos atacados lejos de la base).

![Minuto 25](img/min25.jpg)

**Minuto 35.** 167/190 con tope de partida de 400; los ocho siguen vivos.

![Minuto 35](img/min35.jpg)

**Una pelea** (`--demo=batalla`, unas 40 unidades, mapuches contra Ayutthaya): el color del equipo se lee de cerca; a 300 por bando, como en el video, no está medido.

![Batalla de la demo](img/batalla.jpg)

## Próximos pasos recomendados

1. Bajar el costo por entidad del tardío (interfaz con foto, IA cada N ticks, movimiento y recolección en tandas), con esta partida de 8 como línea de base. **Crítico, L.**
2. La IA a escala: usar el tope de la partida, 20+ edificios de producción, terminar a los débiles en FFA, mudarse una vez. **Alto, M.**
3. Interfaz de FFA: avisos de los otros en un grupo aparte, minimapa más grande. **Alto, M.**
4. Macro de producción: cola común al elegir muchos edificios, reunión a una unidad o un grupo. **Alto, M.**
5. Lectura en masa: color del equipo más plano y saturado en el LOD lejano. **Alto, S–M.**
6. Un mapa de río grande para 6–8 con vados, islas y tierras mejores lejos. **Alto, L.**
7. Modo espectador sobre repeticiones y `--cine`. **Medio, M.**
8. Política de FFA en la IA. **Medio, M.**
9. 400 en el menú cuando el paso 1 lo permita. **Bajo, S.**

## Tropiezos

- Dos esperas con `pgrep -f` se encontraban a sí mismas (el patrón estaba en la línea de comandos del propio shell); se esperó por PID con `kill -0`.
- `--demo=batalla` arma unas 40 unidades, no las 200 del `bench`; sirve para ver la lectura de cerca, no la masa.

## Pruebas

Solo documentos; no se corrieron pruebas de la simulación. La partida de 8 terminó sin errores (telemetría en `user://telemetria/2026-12-09T19-19-06-11.jsonl`: 421 muestras de tick lento, 198 de producción ociosa, 77 trabadas).

## Commits

- Proceso 88: análisis de un FFA de AoE4 a 400 de población contra una partida nuestra de 8.

---

# Segunda parte · Once videos 1v1 y dos pueblos nuevos (2026-12-09)

> **Pedido:** con el mismo panel (expertos de AoE, equipo de arte, historiadores para el diseño de pueblos y un jugador nuevo), mirar los demás videos que bajó el autor: siete partidas 1v1 relatadas por Aussie_Drongo, dos de Beastyqt (una relatada y un stream con los pueblos nuevos) y las presentaciones de los Vikingos y los Escoceses. Foco: el 1v1 competitivo, relatar y mirar (requisitos de un modo observador), cómo se diseña un pueblo nuevo y el ritmo. Sin repetir el FFA.
>
> **Análisis completo:** [`docs/analisis/aoe4-videos-1v1-y-civs.md`](../../docs/analisis/aoe4-videos-1v1-y-civs.md). Contenido ajeno: **ningún cuadro en el repositorio**; todo descrito con palabras. Solo documentos.

## Resultado

- **El 1v1 del AoE4, en números:** II a las 4:18–4:40 (5:50 con segundo centro), III de 8:40 a 17, IV de 13 a 33; primera escaramuza entre 1:20 y 4:50, primera pelea grande entre el 12 y el 25, la que decide entre el 25 y el 35; partidas de 27 a 62 minutos (mediana ~37). **Los sitios sagrados deciden o fuerzan el final en cinco de ocho partidas**, y casi todas terminan por rendición.
- **Lo que más nos sirve: una capa de observador.** El relator vive de la barra comparada (recursos, ingreso, aldeanos por recurso, aldeanos y militares contra, barra de tira y afloja), las colas del rival, las estadísticas que se alternan (ocioso, destruido, aldeanos muertos, valor del ejército), los relojes de victoria, el contador de la mecánica propia de cada pueblo y el chat. Tenemos las piezas (repeticiones, IA contra IA, `--cine`); falta la capa.
- **Diseño de pueblos nuevos:** un giro de la economía que saca una tarea (aldeanos automáticos vikingos, ganado escocés con tope), un edificio propio que se personaliza (casa larga, casa torre), misiones visibles (sagas), hitos que son edificios y **convocatorias** de tropa instantánea, que son lo que le da premio al castillo rápido. Nuestro estilo de castillo rápido gana el 31 % (`proceso/35`): le falta un premio al llegar, y no puede ser sagrado.
- **Diez próximos pasos** en el §6 del análisis; el primero es medir nuestro ritmo 1v1 con `tools/experta_edades.gd` para ponerlo al lado del de ellos.

## Paso a paso

1. Esperar a que terminaran de bajar seis de los videos (vigilancia cada 5 minutos) y procesar cada uno al completarse.
2. Por video: cuadros cada 30 s (20 s en el corto, 40–45 s en las presentaciones) a 1280 px y hojas de contacto de 4×3 con la hora; cuadros sueltos a tamaño completo para leer la interfaz del observador y los paneles de diseño (sagas, hitos).
3. Transcripción local del audio con Whisper (`small.en`, en la GPU con `faster-whisper`, ~1 minuto por partida) para leer lo que dicen los relatores y cuándo. Nada se subió a ningún servicio.
4. Una sección por video con tiempos, la síntesis por foco (1v1, observador, diseño de pueblos, ritmo), las brechas con gravedad y esfuerzo, las oportunidades y los diez pasos.

## Tropiezos

- La carpeta de trabajo compartida con el análisis del FFA (`aoe-video-analisis/`) se borró al terminar ese análisis, con las transcripciones y cuadros de esta parte adentro; se rehízo todo en una carpeta propia (`/home/humodev/_01_Projects/aoe-1v1-analisis/`).
- Whisper en el procesador iba a 0,5× el tiempo real (cuatro torneos de otro agente ocupaban la máquina); en la GPU, ~40× más rápido.
- `faster-whisper` con la versión de PyAV instalada no abre audio (`metadata_errors`); se lee el WAV con `wave` y se le pasa el arreglo.
- El video «You Forced Him to Trade» está roto: imagen hasta 3:57 y audio hasta 3:20; solo se analizó la apertura.
- El stream de 82 minutos casi no tiene relato (1 700 palabras); se leyó por las hojas y las pocas frases.

## Pruebas

Solo documentos; no se corrió el juego ni las pruebas. Cuadros y transcripciones (160 MB) quedan fuera de git en `/home/humodev/_01_Projects/aoe-1v1-analisis/` para consulta interna; el entorno de Whisper se borró.

## Commits

- Proceso 88, segunda parte: once videos 1v1 de AoE4 y las presentaciones de Vikingos y Escoceses (observador, diseño de pueblos, ritmo).

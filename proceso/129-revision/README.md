# 129 · Segunda revisión: la brecha con un AAA y el panel competitivo (2026-12-19)

## Pedido

> Repetir la revisión de `proceso/110` (nota media 4,6) sobre el `main` de hoy, después de las etapas 111 a 127, con dos paneles: **AAA** (dirección de arte, artista técnico, sensación e interfaz, sonido y dos veteranos del AoE4) y **competitivo** (el veterano del AoE y el analista de esports). Recapturar el mismo juego de tomas, más el Megaazar, las granjas nuevas, los estandartes y emblemas y la rendición; volver a poner nota a cada área contra el AoE4 (antes, ahora, cambio); una nota competitiva nueva contra el 6,6 de `proceso/99` y los pilares de `docs/diseno/32` con los últimos torneos (`122` y `127`); y una hoja de ruta de 8 a 12 etapas por impacto sobre esfuerzo, marcando lo que necesita al autor. **Solo revisión: no se tocó el juego ni los datos.**

El resultado completo está en **[`docs/analisis/brecha-aaa-2.md`](../../docs/analisis/brecha-aaa-2.md)**.

## En corto

| | `110` / `99` | **Ahora** |
|---|---|---|
| Nota AAA media (16 áreas) | **4,6** | **5,9** |
| Vara competitiva (8 áreas) | **6,6** | **6,9** (meta 7,5) |
| Pilares de `diseno/32` (13) | **2,8** | **3,1** |
| Menú (fuera del promedio) | 7 | 7 |

Lo que más subió: la niebla (+4), los efectos de combate (+3), el suelo, el agua, los edificios, la respuesta y la fluidez (+2). Lo que no se movió: vegetación, luz, interfaz y aprender a jugar; tropas y sonido, solo +1.

## Hojas de contacto

Las bases, edades I a IV de izquierda a derecha (Tawantinsuyu, mapuches, guaraníes):

![bases 1](hoja_bases_lejos.jpg)

Etiopía, Palmares, Ayutthaya:

![bases 2](hoja_bases_lejos_2.jpg)

De cerca, la edad I de los seis y la IV:

![cerca I](hoja_bases_cerca.jpg)
![cerca IV](hoja_bases_cerca_2.jpg)

Los estandartes de tela y los emblemas de los seis centros de la IV (`121`):

![estandartes](hoja_estandartes.jpg)

Batalla de 30 por lado (arriba), de 100 por lado (medio) y asedio (abajo):

![combate](hoja_combate.jpg)

Obras, bosque, animales y maravilla:

![escenas](hoja_escenas.jpg)

Niebla (frente, de cerca, borde del mapa, HUD), menú, partida personalizada con la columna de emblemas, y el observador en los minutos 18, 25 y 30:

![niebla, menú y observador](hoja_niebla_hud.jpg)

Partidas de IA a los minutos 18 (Río, Tawantinsuyu contra mapuches), 25 (Monte, Etiopía contra Palmares) y 30 (Vados, Ayutthaya contra guaraníes):

![partidas](hoja_partidas.jpg)

Lo nuevo: los dos Megaazar a los 15 minutos (de 4 y de 2 jugadores), las granjas en llano y los andenes en ladera, el final por rendición, las siluetas inca y siamesa (la bruma siamesa lava la toma con el zoom abierto) y el centro del mapa en el minuto 30:

![nuevo](hoja_nuevo.jpg)

**Antes (`110`, izquierda) y ahora (derecha):** el centro etíope de la IV, la base guaraní de la I, el frente de la niebla, las obras, la batalla y la base inca del minuto 18:

![antes y después](hoja_antes_despues.jpg)

Las 98 tomas sueltas, en [`capturas/`](capturas/) (1400 de ancho, ≤ 300 KB).

## Notas AAA: antes, ahora, cambio

| Área | 110 | **Ahora** | Cambio | Lo que queda (detalle en el análisis) |
|---|---|---|---|---|
| Suelo | 4 | **6** | +2 | Tierra húmeda casi negra que se lee como quemado; plaza siamesa saturada |
| Vegetación | 6 | **6** | = | Matas altas y puntiagudas; borde del monte cortado |
| Agua | 4 | **6** | +2 | Línea de espuma recta en el vado |
| Edificios | 4 | **6** | +2 | Lof mapuche de domos lisos; cimiento plano; demasiadas banderas en la IV |
| Unidades | 4 | **5** | +1 | Misma silueta, color del equipo en todo el cuerpo; proyectiles más largos que la gente; corral blanco |
| Efectos de combate | 3 | **6** | +3 | Polvo gris parejo, sin el color del suelo |
| Luz y posproceso | 6 | **6** | = | Bruma siamesa de lejos; contacto al pie |
| Clima y hora | 6 | **6** | = | No invertir |
| Niebla y bordes | 3 | **7** | +4 | Manchas grises en el negro; línea parda del borde del mapa |
| Vida ambiente | 4 | **5** | +1 | Aves negras planas; humo en todas las casas |
| Cámara | 6 | **7** | +1 | Falta que el autor la pruebe a mano |
| Interfaz | 6 | **6** | = | Observador que tapa el 12–15 % arriba; sin transiciones; íconos rosas sobre las granjas |
| Respuesta y «jugo» | 4 | **6** | +2 | Sin voz |
| Sonido | 4 | **5** | +1 | Sin voces, galope ni rumor de batalla que crezca |
| Aprender a jugar | 5 | **5** | = | Sin «¿voy ganando?» |
| Fluidez | 5 | **7** | +2 | Peor cuadro; SSAO; `fps_tardio` con la GPU libre |
| **Promedio** | **4,6** | **5,9** | **+1,3** | |

## Panel competitivo

| Área de la vara | 99 | **Ahora** |
|---|---|---|
| Diversidad de estrategias | 8 | 8 |
| Contadores y contrajuego | 6 | **7** |
| Información y scouting | 6 | 6 |
| Control del mapa | 7 | 7 |
| Techo de habilidad | 6 | 6 |
| Ritmo y decisiones | 6 | **7** |
| Asimetría | 7 | 7 |
| Varianza | 7 | 7 |
| **Promedio** | **6,6** | **6,9** |

Pilares de `diseno/32`: **2,8 → 3,1** (suben P6 tempo, P8 remontadas y P10 mapas, de 2 a 3). Datos (último torneo, `127`, normal · expertos): rendición 98 · 82 %, mediana 37:15 · 35:20, remontadas 31 · 27 %, gana el de más poder al 20 82 · 74 %, pueblos 42–55 % con la normal, estilos 33–60 % entre expertos; los pueblos entre expertos no se pueden leer por el sesgo del torneo (R9). Hito 3: tres metas de seis.

## Hoja de ruta (12 etapas)

| # | Etapa | Impacto | Esfuerzo | Autor |
|---|---|---|---|---|
| 1 | **Lo que delata** (tierra húmeda, aves, humo, corral, lof, plaza siamesa, vado, borde del mapa, íconos rosas, bruma, banderas) | Alto | C–M | — |
| 2 | **Tropas que se distinguen, con el kit** (piezas de Blender por papel, color en faja y escudo, proyectiles a escala; prueba a ciegas) | Muy alto | M | — |
| 3 | **«¿Voy ganando?»** (barra de poder con la cuenta de `122`, lección de leer la partida) | Alto | C–M | — |
| 4 | **Prueba cerrada con gente** | Muy alto | C | **[autor]** crear el VPS (4–6 USD/mes), conseguir testers, claves |
| 5 | **Firmas** (etapa 4 de lo común y lo propio) con R9 y R10 | Alto | L | C-166 |
| 6 | Pasto, borde del monte y luz de contacto | Medio–alto | M | — |
| 7 | Observador e interfaz (fajas bajas, transiciones, tema pizarra) | Medio | M | **[autor]** si quiere el tema |
| 8 | Micro e IA de combate (R3 + M2) | Medio–alto | M–L | — |
| 9 | Voces y sonido de batalla | Medio–alto | M | **[autor]** C-126 (hablantes o voces sintéticas), Freesound |
| 10 | Mapas que preguntan, medido (hito 3) | Medio | M | — |
| 11 | Fluidez (peor cuadro, SSAO, `fps_tardio` con la GPU libre) | Habilitante | C | — |
| 12 | Tropas con mallas nuevas | Alto | L | **[autor]** créditos de Meshy (quedan 48: uno o dos modelos) o dinero |

## Cómo se sacaron

1. **Arranque**: commit vacío; el caché de importación de `main` copiado a la copia de trabajo (1,4 GB, en disco).
2. **Lote** de 45 corridas con `tools/brecha_capturas.sh` (tope de 4 GB, una por vez, espera si hay menos de 6 GB libres o 3 Godot de prueba), en un lanzador privado fuera del repositorio. Las mismas tomas que `110` más las nuevas:
   ```
   tools/brecha_capturas.sh <dir> base_<pueblo>_e<N>_ --civ=<pueblo> --demo=base --edad=<N> --ancho=1400 \
       --tomas=lejos@base@34[,cerca@base@14@38][,estandarte@tc@13@36]
   … --demo=batalla (y --por_lado=100), --demo=asedio, --demo=obras, --demo=bosque, --demo=animales, --demo=maravilla
   … --demo=granjas --granjas=16 [--ladera=1]
   … --civ=guaranies --terreno=llano --seed=3 --esperar=25 --tomas=frente@frente@34,frente_cerca@frente@16@40,borde@borde@34,hud@base@34
   … --demo=base_completa --sin-hud=1 --tomas=todo@base@58
   … --aivai --civ=tawantinsuyu --rival=mapuches --terreno=rio --bioma=andino --seed=5 --adelantar=1080
   … --aivai --civ=etiopia --rival=palmares --terreno=monte --seed=7 --adelantar=1500
   … --aivai --civ=ayutthaya --rival=guaranies --terreno=vados --seed=9 --adelantar=1800
   … --aivai --civs=palmares,mapuches,etiopia,guaranies --terreno=megaazar --seed=21 --adelantar=900
   … --aivai --civs=ayutthaya,tawantinsuyu --terreno=megaazar_tierra --seed=33 --adelantar=900
   ```
   El menú, la partida personalizada (`--menu --abrir=partida`) y el final por rendición (`--panel=fin-victoria`) con `--shot`.
3. **Hojas de contacto** con [`hoja.py`](hoja.py) (rótulo por toma, baja la calidad hasta quedar bajo 300 KB).
4. **Mediciones** con `tools/medir_imagen.py` sobre las 12 bases de lejos (I y IV), contra las de `110`: contraste 0,155 → 0,158, saturación 0,39 → 0,46, detalle 6,9 → 6,4.
5. **Lectura** de `proceso/99`, `110`, `111` a `127`, `docs/diseno/32` y `33`, `PENDIENTES` y `CONSULTAS`; notas, panel competitivo y hoja de ruta en el análisis.

## Tropiezos

- **El guardián de la copia de trabajo** no deja correr comandos con variables en lugar del programa ni bucles con rutas calculadas: el lote quedó en un archivo aparte y las hojas se armaron con rutas escritas a mano.
- **Las tomas no son las mismas píxel a píxel que las de 110**: la demo de cada pueblo cae hoy en otro bioma y con otro rival de muestra. Para comparar se armó la hoja de antes y después con las seis tomas que sí coinciden en encuadre.
- **La primera toma del estandarte** (zoom 9) quedó tapada por la propia bandera; se pasó a zoom 13.
- No hubo esperas por recursos: con un solo Godot de prueba aparte del menú del autor, cada corrida tardó 30–90 s.

## Pruebas

No se tocó `src/` ni `data/`: el hash no cambia y no se corrieron las pruebas de simulación ni el autotest. Las 47 corridas de Godot terminaron sin errores.

## Commits

- `Proceso 129: arranque`
- `Proceso 129: segunda revisión AAA y competitiva (capturas, hojas, notas, hoja de ruta)`

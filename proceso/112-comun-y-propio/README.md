# 112 · Lo común y lo propio (2026-12-10)

> **La decisión del autor:** «Ir por el camino de AoE4: una base común grande, igual para todos, y cada pueblo con algunas cosas propias, no todos con el mismo tipo de cosa propia (como el explorador de los escoceses). Que los centros, cuarteles y arquerías se lean igual. Eso da la simplicidad y el lado de esports que necesitamos, sin ser una copia exacta de AoE4.»
>
> **Pedido:** solo análisis y plan, sin tocar el juego. La matriz de lo común y lo propio para los seis pueblos (y los rivales solo de IA), ruido contra firma, el modelo objetivo (núcleo común, gramática de siluetas, firmas por pueblo de tipos distintos), cuánto cambia (juego y arte) y un plan por etapas.
>
> **Panel** (voces simuladas): director del juego, diseñador de sistemas, veterano del AoE4 y analista, director de arte, artista técnico y los historiadores de América Latina, África y Asia.
>
> **Documento:** [`docs/diseno/33-comun-y-propio.md`](../../docs/diseno/33-comun-y-propio.md). **Decisión:** P-007 en `docs/04-decisiones.md` (decidida en lo general; el plan espera C-148). **Consultas:** C-148 a C-159.

## En corto

| | Hoy | Objetivo |
|---|---|---|
| Elementos de la matriz (× 6 pueblos) | 55 | 55 |
| Común · piel · variante · único · hueco | 61 · 113 · 75 · 33 · 48 | ≈ 130 · 134 · 10 · 26 · 30 (aproximado) |
| Cosas distintas de la base por pueblo | **15–22** | **6–9** (firmas + hitos + unidades propias) |
| Tipos de cosa propia que tienen **todos** | 6 (centro propio, motor de riqueza, 3–5 unidades, 8–10 saberes, maravilla con efecto, hitos) | 1 (los hitos, como el AoE4) |
| Saberes propios | 51 | ≈ 20 + 3 comunes con piel |
| Edificios de producción con papel común | cuartel en 6, campo de tiro en 3, establo en 3, taller en 3 | cuartel, campo de tiro y taller en 6; establo según C-155 |

## La matriz, contada

`matriz.py` (en esta carpeta) clasifica cada elemento y escribe las tablas. **C** común · **P** piel (mismo papel, huella y números) · **V** variante (otros números o reglas) · **U** único · **—** no lo tiene.

| Pueblo | C | P | V | U | — | Distinto (V+U) |
|---|---|---|---|---|---|---|
| Tawantinsuyu | 10 | 21 | 10 | 6 | 8 | 16 |
| Mapuches | 9 | 15 | 14 | 6 | 11 | 20 |
| Guaraníes | 10 | 19 | 15 | 4 | 7 | 19 |
| Etiopía | 12 | 22 | 11 | 5 | 5 | 16 |
| Palmares | 9 | 15 | 16 | 6 | 9 | 22 |
| Ayutthaya | 11 | 21 | 9 | 6 | 8 | 15 |
| **Total** | 61 | 113 | 75 | 33 | 48 | 108 |

Los rivales solo de IA (Adal, Birmania, cañaris, caranquis, chankas, tupíes y los invasores con sus cinco potencias) ya son casi todo base: hitos genéricos y un cuartel que entrena todo. No ganan firmas; siguen la gramática de siluetas porque el jugador los lee de enemigo.

## La hoja de contacto: lo que hoy no se lee igual

Los seis pueblos, el mismo papel, en la misma partida y con la misma cámara (`--demo=base_completa`, zoom de juego, `capturas.py` y `hoja.py`). En cada fila, de izquierda a derecha: Tawantinsuyu, mapuches, guaraníes, Etiopía, Palmares, Ayutthaya.

![Los seis centros y los seis cuarteles](img/hoja_centros_cuarteles.jpg)

![Las seis arquerías y las seis casas](img/hoja_arquerias_casas.jpg)

![Centros, cuarteles y arquerías sin color (la silueta sola)](img/hoja_grises.jpg)

**Lo que se ve** (panel de arte):

- **Seis centros, seis tipos de edificio.** Un techo piramidal sobre un patio (inca), dos rukas chicas (el lof, 3×3), una pirámide dentro de una empalizada (guaraní), un castillo blanco con cúpulas dentro de un muro (Etiopía), una casa alta dentro de una estacada (Palmares) y un pabellón oscuro dentro de un muro encalado (Ayutthaya). Tres son **anillos**: se leen como fortaleza, no como centro. El inca y el guaraní son la misma pirámide. Ninguno tiene una señal que diga «acá salen los aldeanos».
- **Los cuarteles se leen como casas.** Una sola casa a dos aguas o una choza redonda, sin patio, armero ni nada de guerra; en grises, el cuartel inca, el mapuche y el de Palmares son casas.
- **No hay arquería que se lea arquería.** En tres pueblos no existe (mapuches y Etiopía tiran desde el cuartel: es el mismo modelo dos veces; Palmares desde el mocambo, que es otra estacada). Las tres que hay son otra choza chica, sin dianas.
- **Las casas sí se leen:** chicas, de un volumen y sin estandarte; es la única regla de `docs/07` que ya se cumple en los seis.
- **AD:** «Es exactamente lo que pidió el autor que no pase: para saber qué es cada cosa hay que conocer el pueblo. Con la señal de papel (mástil en el centro, armero en el cuartel, dianas en la arquería) los doce de arriba se leen; los anillos y el lof necesitan otra silueta.»


## Ruido y firma (de `proceso/99`)

| Cosa propia | Medido | |
|---|---|---|
| Kraal real con elefantes | 58 % normal, **77 %** expertos | firma |
| Fama y acogida de Palmares | 30 → 46 % al bajar la acogida | firma |
| Honda inca | 85 % en el Cerro con 6000 de alcance | firma (con el número cuidado) |
| Maravillas con efecto | cierran 3 de 90 | ruido |
| Saberes de granja | **en los seis árboles** (además del `riego` común) | ruido |
| Cura y remedios · venta y comercio | en cinco árboles cada uno | ruido |
| Sigilo · tiro desde la cerca | el mismo módulo en tres pueblos | ruido por repetido |
| ±1 de ataque, 115 contra 140 de vida, 3 flechas contra 2 | 26 casos; ningún informe los nombra | ruido |

## Las firmas propuestas (C-149 a C-154)

| Pueblo | Firmas (tipo) |
|---|---|
| Tawantinsuyu | qhapaq ñan (**camino**), mit'a (**recurso propio**), chaski (**explorador**), warak'a (unidad) |
| Mapuches | lof (**asentamiento disperso**), ruka (**casa-depósito**), corral y malón (**riqueza que camina**), relevo (**combate**) |
| Guaraníes | kokue (**granja propia**), potirõ (**construcción**), misión o monte (**rama**), monte (**sigilo**), ygá (transporte) |
| Etiopía | kätäma (**capital que se muda**), gult (**territorio**), altura (**terreno**), nobles a caballo desde la I (**tempo**) |
| Palmares | fama y acogida (**población**), mocambos (**asentamiento que crece**), cercas con estrepes (**defensa pasiva**), entradas (**saqueo**) |
| Ayutthaya | elefante del rey (**depósito móvil**), barrio extranjero (**mercenarios**), chang suek (unidad), khlong (**agua**) |

**Desacuerdos del panel** (consultas): establo para todos (C-155), cuántos motores de riqueza (C-156), quién tiene el sigilo (C-157), el centro de Palmares y el lof (C-150, C-153).

## Cuánto cambia

| Acción | Casillas de la matriz (≈) |
|---|---|
| Convergir a lo común | 56 |
| Juntar | 9 |
| Sacar | 10 |
| Quedar como firma | 26 |
| Quedar como piel | el resto |

| Arte | Piezas | Camino |
|---|---|---|
| Re-silueta (modelo nuevo): 4 centros, 4 cuarteles, 3 arquerías | **11** | pipeline local con la gramática en el prompt; Blender a mano para anillos y playones |
| Nuevos (campos de tiro, taller, granero, establos según C-155) | **5–8** | pipeline local |
| Señal de papel (sin rehacer el modelo) | **1 kit** (9 señales × 6 materiales) → 38 modelos + 12 de los rivales | Blender, como `kit_murallas.py` |
| Nada | ≈ 50 (hitos, maravillas, murallas, granjas, recintos, unidades) | — |
| Meshy | 0 (reserva de ≈ 110 créditos para 3 piezas que salgan mal en local) | — |

≈ **5 a 6 etapas de arte** en total.

## El plan

1. **Sacar el ruido** (solo datos): números comunes en unidades y edificios comunes; torneo normal y de estilos contra `proceso/99`.
2. **El núcleo de producción común:** cuartel, campo de tiro, establo y taller con los mismos papeles; IA, tutorial y guardado.
3. **La gramática de siluetas:** kit de señales, re-siluetas, hoja de antes y después, prueba de lectura (≥ 90 %). Hash igual.
4. **Las firmas:** juntar, sacar y afinar para tres planes que ganan por pueblo.
5. **Que se lea:** «Lo propio» en la pantalla de pueblos, contador en el observador, tutorial.

## Paso a paso

1. Leí `CLAUDE.md`, `docs/00`, `04`, `07`, `diseno/30`, `31`, `32`, `catalogo-3d.md` y los datos de los 18 pueblos (`data/civs/*.json`), `edificios`, `unidades`, `tecnologias`, `reglas` (claves), `arte_pueblos`, `interfaz.json → grilla`, y `proceso/58`, `87`, `99` y `100`.
2. Resumí cada pueblo con scripts de lectura (en el scratchpad): qué reemplaza, qué produce cada edificio, qué no tiene, qué es nuevo, sus módulos, sus saberes y de dónde sale cada modelo (`data/catalogo_3d.json`).
3. Armé la matriz en `matriz.py` (55 filas) y la conté.
4. Crucé lo propio con lo que mide `proceso/99` (qué decide partidas) para separar ruido de firma.
5. Escribí el modelo objetivo, la lista de cambios con su costo y el plan en `docs/diseno/33`.
6. Saqué las capturas de los cuatro papeles en los seis pueblos con el lanzador privado (`lanzar.sh`: 4 GB de tope, ≥ 6 GB libres y como mucho tres procesos de Godot, el menú del autor incluido) y armé las hojas (`hoja.py`, JPG ≤ 300 KB).
7. Consultas C-148 a C-159, P-007, `docs/09-estado.md` y el índice.

## Tropiezos

- **La copia del árbol no tenía la importación de Godot** (`.godot/`): la primera captura iba a reimportar todo. Copié `.godot` del repositorio principal (1,4 GB, en disco; queda fuera de git).
- **Las capturas esperaron** porque otros agentes tenían tres instancias de prueba abiertas; el lanzador espera a que haya lugar en vez de abrir una cuarta.
- **Los números de las consultas** (C-148 en adelante) pueden chocar con otra etapa que se fusione antes; si pasa, se renumeran al juntar.

## Pruebas

Solo documentos y capturas: no se tocó la simulación ni los datos. No hacen falta `test_determinism` ni torneos. `tools/consultas_html.py` regeneró `proceso/consultas.html` con las doce consultas nuevas.

## Archivos

- `docs/diseno/33-comun-y-propio.md` (nuevo), `docs/04-decisiones.md` (P-007), `docs/09-estado.md`, `proceso/CONSULTAS.md`, `proceso/consultas.html`, `proceso/README.md`.
- Esta carpeta: `matriz.py`, `capturas.py`, `hoja.py`, `lanzar.sh`, `img/`.

## Commits

- Proceso 112: lo común y lo propio (matriz, modelo objetivo, costos y plan; P-007, C-148 a C-159).

# 87 · Hitos únicos

> **Pedido (2026-12-09):** «Los hitos para pasar de edad son medio débiles, todos parecen hacer lo mismo en cada civ; necesitamos mejoras específicas para cada civ.»
>
> **Quiénes:** los expertos de AoE4 (un veterano y un analista de torneos), los historiadores de América Latina, África y Asia, y el equipo de arte para lo visual (no hizo falta arte nuevo: nombres y modelos quedan).
>
> **Diseño:** [`docs/diseno/31-hitos-unicos.md`](../../docs/diseno/31-hitos-unicos.md) (la tabla completa). **Decisión:** D-038.

## Resultado

1. **Auditoría:** 32 de los 36 hitos tenían como efecto principal un porcentaje genérico, y la IA levantaba siempre el mismo de cada par: **18 de 36 no se veían nunca**.
2. **Los 36 son edificios con papel propio** y con algo del motor de su pueblo: entrenan (algunos más rápido o más barato), traen gente sola, alojan y disparan, tienen aura propia, renta o taller. Los dos de cada edad abren planes distintos (economía, guerra, defensa o mapa), y la tarjeta lo dice.
3. **La IA elige por estilo, situación y azar**: con la misma IA, cada opción sale entre un cuarto y tres cuartos de las veces.
4. **Torneo del hito:** los seis entre 40 y 60 % (sección «Mediciones»).

## 1. Auditoría (antes)

Datos de `data/civs/<pueblo>.json → edificios_nuevos` en `4f5d423`. «Elegido» es la IA del torneo (`SimAI._hito_type` de entonces: la económica para la II y la IV, la militar para la III; la agresiva, siempre la militar). Sin dos opciones elegidas, no hay tasa de victoria por opción: esa medición recién existe ahora.

| Pueblo | Edad | Opción A (economía) | Hacía | Opción B (militar) | Hacía | IA del torneo |
|---|---|---|---|---|---|---|
| Tawantinsuyu | II | Ushnu y plaza | +10 % alimento | Pukara de frontera | +1 armadura; entrena, aloja | siempre A |
| | III | Qorikancha | +10 % todo | Kallanka real | +2 ataque; entrena | siempre B |
| | IV | Aqllawasi | +20 % riqueza, +1 taller | Espíritu Pampa | +20 % vida; entrena, aloja | siempre A |
| Mapuches | II | Nguillatuwe del rewe | +10 % todo, cría | Malón del toqui | +10 % velocidad del choque | siempre A |
| | III | Pewenal | +1 armadura | Kawellu | +15 % vida del choque; entrena | siempre B |
| | IV | Parlamento | +1 corral | Gran weichan | +3 ataque | siempre A |
| Guaraníes | II | Casa del karai | +10 % todo | Aty guasu | +2 ataque a distancia | siempre A |
| | III | Pueblo de misión | +25 % vida de edificios; vía, ganado | Monte libre | +12 % velocidad, +10 % vida | siempre B |
| | IV | Tava fortificada | +2 armadura; aloja | Ñande retã | +3 ataque | siempre A |
| Etiopía | II | Iglesia | +10 % todo, aloja 10 | Monasterio | +25 % vida de edificios | siempre A |
| | III | Amba fortificada | +1 armadura; aloja | Remonta | +20 % vida del choque | siempre B |
| | IV | Recinto de Gondar | +30 % vida de edificios; capital fija | Alianza | +2 ataque | siempre A |
| Palmares | II | Macaco | renta de fama | Mocambo de guerra | +1 ataque | siempre A |
| | III | Cerca real | +30 % vida de edificios; aloja | Ferraria grande | +2 ataque, +1 armadura | siempre B |
| | IV | Pacto de Cucaú | +25 % todo, con precio | Guerra de Zumbi | +3 ataque, +15 % vida | siempre A |
| Ayutthaya | II | Wat Mahathat | +12 % todo | Kraal real | +15 % vida del choque | siempre A |
| | III | Puerto real | +1 elefante del rey | Fortaleza de la isla | +25 % vida de edificios; aloja | siempre B |
| | IV | Junco de tributo | +15 % todo, tope de tributo | Guardia extranjera | +2 ataque | siempre A |

**Superposición:** 9 eran «+X % de recolección», 18 «+X de ataque, armadura, vida o velocidad» y 5 «+X % de vida de los edificios»: **32 de 36** genéricos. Solo cuatro tocaban el motor del pueblo (parlamento, puerto real, Macaco, misión). Y como la IA elegía por la edad, **18 de 36 no se levantaban nunca** (la agresiva solo cambiaba cuáles).

## 2. Estudio del AoE4

Fuentes: [aoe4world, explorador de edificios](https://aoe4world.com/explorer/buildings) ([Abbey of Kings](https://aoe4world.com/explorer/civs/english/buildings/abbey-of-kings), [Spasskaya Tower](https://aoe4world.com/explorer/civs/rus/buildings/spasskaya-tower), [Military School](https://aoe4world.com/explorer/civs/ottomans/buildings/military-school), [japoneses](https://aoe4world.com/explorer/civs/japanese/buildings), [bizantinos](https://aoe4world.com/explorer/civs/byzantines/buildings)); [wiki, Landmark](https://ageofempires.fandom.com/wiki/Landmark); [wiki, Chamber of Commerce](https://ageofempires.fandom.com/wiki/Chamber_of_Commerce); [foro: «Landmark Balance: Why it's hurting the game»](https://forums.ageofempires.com/t/landmark-balance-why-its-hurting-the-game-and-what-to-do-about-it/202914).

| Hito (AoE4) | Qué hace | Patrón |
|---|---|---|
| Council Hall (ingleses, II) | Es un campo de tiro que entrena el doble de rápido | Edificio de producción con bono |
| Abbey of Kings (ingleses, II) | Cura a la tropa cerca fuera de combate; corona un rey | Aura |
| Kremlin (rus, II) | Fortaleza de madera con aspilleras | Aloja y dispara |
| Spasskaya (rus, IV) | Torreón con todas las armas; abre las murallas de piedra | Defensa y desbloqueo |
| Chamber of Commerce (franceses) | Es un mercado; un comerciante gratis por cada mejora económica | Comercio y unidades gratis |
| School of Cavalry (franceses, II) | Es un establo; todos los establos entrenan 20 % más rápido | Producción en todo el mapa |
| Military School (otomanos) | Produce un tipo de unidad sin costo, más lento | Unidades que llegan solas |
| Koka Township / Floating Gate (japoneses) | Abre una unidad propia; elegir entre dos religiones | Desbloqueo con identidad |
| Cistern of the First Hill (bizantinos) | Cisterna con cura fuerte | Motor propio del pueblo |

**Patrones que usamos:** (1) el hito es un edificio útil; (2) los dos de la edad abren planes distintos; (3) el efecto se ve en la partida. El foro de AoE4 se queja justo de lo que teníamos: hitos que nadie elige porque el otro siempre rinde más.

## 3. El rediseño

La tabla de los 36, con el plan y la base histórica de cada uno, está en `docs/diseno/31-hitos-unicos.md` §4. Herramientas nuevas, todas en datos: `estrategia`, `entrena_pct`, `genera`, `aura.produccion_pct`, y los efectos `entrena_tipo_pct`, `acogida_pct` y `saqueo_pct` (§3 del documento). Datos escritos por `tools/hitos_unicos.py` (reemplaza solo el papel y el efecto de cada hito; nombres, arte, costo y vida quedan).

**Historiadores.** Revisaron cada uno:
- **América Latina:** el Qorikancha sigue en la III (C-40 b) y da solo economía (los ceques, Bauer 1998); el nguillatuwe da ganado, no combate; la Casa del karai sin mbaraka (C-74 a); Espíritu Pampa como reducto de Manco (armas tomadas, no oro); el Pacto de Cucaú con su precio intacto (C-68 a).
- **África:** la iglesia sigue sin combate (C-69 a); el monasterio no podía ser el hito militar de la II: **la remonta baja a la II y el monasterio sube a la III** como economía (tierras y escribas); la amba es Wähni, sin Debre Damo en la mecánica; Lalibela sigue siendo sitio neutral.
- **Asia:** el wat da arrozales y suai, sin imagen del Buda ni combate; la guardia extranjera nombra japoneses y portugueses (Cushman 2000); el junco es la misión de tributo (Sarasin Viraphol 1977).

**IA** (`SimAI._hito_type`, `reglas.ia_hitos`, `estilos_ia.json → plan.hitos_prefiere`): puntos por personalidad y estilo (el boom va a la economía, la tortuga a la defensa, el control al mapa, el rush a la guerra), por la situación (amenazada → defensa; con ventaja → guerra; pocos aldeanos → economía) y un azar entero de la semilla. La elección queda al poner el cimiento.

**Interfaz:** la tarjeta del hito (panel de la edad) dice el plan y su papel como edificio («Entrena: … (50 % más rápido)», «Cada 40 s llega …», «A 14 casillas: …», «Aloja 15 y tira 4 flechas», «Taller: …»); la ficha del pueblo dice «lleva a la edad II» (antes decía «desde la edad I») y el plan; los textos de «cómo jugarla» nombran los dos caminos de cada edad.

## 4. Mediciones

![El panel de la edad (F6) con Etiopía: la Iglesia y la Remonta dicen su plan, lo que entrenan y cuánto más rápido](img/panel_edad_etiopia.jpg)

### Torneo del hito

`tests/torneo.gd -- --minutes=30 --seeds=4` (60 partidas, 4 procesos con tope de 4 GB). Ahora cada línea dice qué hitos levantó cada uno y `tools/hitos_resumen.py` saca cuánto se elige y cuánto gana cada opción.

| Pueblo | Antes (`proceso/86`) | v1 | v2 | v3 | **Final** |
|---|---|---|---|---|---|
| Ayutthaya | 45 % | 35 % | 30 % | 40 % | **40 %** |
| Etiopía | 60 % | 55 % | 45 % | 45 % | **50 %** |
| Guaraníes | 50 % | 40 % | 50 % | 60 % | **60 %** |
| Mapuches | 60 % | 60 % | 60 % | 55 % | **55 %** |
| Palmares | 45 % | 70 % | 75 % | 45 % | **50 %** |
| Tawantinsuyu | 40 % | 40 % | 40 % | 55 % | **45 %** |
| Por destrucción | 12 de 60 | 14 | 17 | 10 | **10** |

v1: el diseño; v2: Palmares a la baja, Ayutthaya al alza, la IA sin «mapa» por ventaja; v3: el eje cuenta solo para el estilo, el azar de 3 a 4, Palmares y Ayutthaya otra vez; final: la amenaza suma solo a la defensa, el kraal, el mocambo de guerra y la fortaleza de la isla un poco más fuertes. **Los seis entre 40 y 60 %.** Salidas: [v1](pruebas/torneo_hito_v1.txt) · [v2](pruebas/torneo_hito_v2.txt) · [v3](pruebas/torneo_hito_v3.txt) · [final](pruebas/torneo_hito.txt) (con la tabla de hitos al pie).

### Cuánto se elige cada hito

Antes: 18 de 36 en 0 %. Ahora, con la misma IA (torneo final, 60 partidas) y con los estilos (90 partidas):

| | Torneo del hito | Torneo de estilos | Las dos juntas |
|---|---|---|---|
| Opciones por debajo del 25 % | 2 de 36: Tava fortificada (2 de 12) y Junco de tributo (1 de 6) | **0 de 36** | Tava 29 %, Junco 23 % |
| La más elegida | Guardia extranjera y Ñande retã, 83 % | Vilcabamba, Guardia extranjera, 72–75 % | — |

Las dos que quedan abajo son de la IV, con pocas partidas que llegan (6 y 12): las dos pierden contra un hito de guerra cuando la IA llega a la IV con ventaja. Tabla completa por opción, con la tasa de victoria: [final](pruebas/torneo_hito.txt), [estilos](pruebas/estilos-hitos.md).

**Lo que dice la tasa de victoria por opción** (n chico; sirve para mirar, no para decidir): el Kraal real (12 % en el torneo, 29 % en estilos) y la Fortaleza de la isla (9 % y 11 %) pierden casi siempre: Ayutthaya gana cuando va por el Wat y el Puerto. El Ushnu gana 25 % en el torneo y 77 % entre expertos: con la IA común el segundo centro no se aprovecha. Ferraria, Puerto real y Monasterio ganan 83–100 % cuando salen.

### Torneo de estilos

`tools/torneo_estilos.gd -- --nivel=experto --minutes=45 --por=6 --hilos=4` (90 partidas, un proceso de 4 hilos con tope de 4 GB). [Resumen](pruebas/estilos-resumen.md) · [partidas](pruebas/estilos.jsonl).

| Estilo | `proceso/69` (90) | **Ahora** (90) | Hitos distintos elegidos | Plan de sus hitos (eco / guerra / def. / mapa) |
|---|---|---|---|---|
| Hostigador | 63 % | **66 %** | 35 | 29 / 47 / 14 / 8 |
| Control | 43 % | **53 %** | 28 | 17 / 52 / 19 / 10 |
| Boom | 50 % | **50 %** | 27 | 74 / 17 / 2 / 5 |
| Castillo rápido | 40 % | **46 %** | 32 | 55 / 23 / 16 / 3 |
| Rush | 46 % | **43 %** | 27 | 10 / 63 / 17 / 8 |
| Tortuga | 56 % | **40 %** | 30 | 50 / 21 / 26 / 1 |

El hostigador queda **un punto arriba del 65 %** pedido (20 de 30; en `proceso/86`, con 30 partidas, 50 %): no se ajustó acá porque no depende de los hitos (gana 13 de 20 por sitios y es el mismo hostigador). Cada estilo levanta entre 27 y 35 de los 36 hitos y su plan se nota: el boom va 74 % a la economía, el rush 63 % a la guerra, la tortuga es la que más defensa elige. Pueblos entre expertos: **Tawantinsuyu 80 %**, Etiopía y mapuches 56 %, guaraníes 46 %, Palmares 33 %, Ayutthaya 26 %: la banda de los pueblos entre expertos sigue abierta (ya lo estaba: 20–70 % en la etapa 35).

### Panel (de 0 a 10)

**V**, veterano competitivo de AoE4; **A**, analista de esports. Voces simuladas a partir de estos datos.

- **V:** «Por fin la tecla Z o X es una decisión. El Kawellu que te regala un jinete, la Alianza que te manda un mosquetero, el Ushnu que es un segundo centro: eso se siente en la partida. Antes elegía el que daba +10 % y listo.»
- **A:** «Los 36 aparecen: ninguno en cero en 150 partidas. Y la elección se lee en el resultado: Ayutthaya pierde con el kraal y la fortaleza y gana con el wat y el puerto. Eso es una señal de balance que antes no teníamos, porque nadie elegía.»
- **V:** «Lo que falta: el Kraal y la Fortaleza de la isla están flojos, el inca entre expertos gana 80 % y el hostigador sigue arriba.»
- **A:** «El torneo del hito cerró los seis entre 40 y 60. Entre expertos la banda es más ancha que nunca.»

| Área | `proceso/69` | **Ahora** | Por qué |
|---|---|---|---|
| Diversidad de estrategias | 7 | **8** | Dos planes por edad que se usan; 27–35 hitos distintos por estilo |
| Contadores y contrajuego | 5 | **5** | El acoso sigue arriba (66 %) |
| Información y scouting | 6 | **6** | Sin cambios |
| Control del mapa | 7 | **7** | Dos hitos de mapa (Pewenal y Monte libre, elegidos la mitad de las veces); los sitios siguen decidiendo (55 de 90) |
| Techo de habilidad | 6 | **6** | Elegir el hito según la partida suma una decisión; la IA ya la toma |
| Ritmo y decisiones | 6 | **7** | Cada edad es una decisión con consecuencias que se ven (entrena, llega solo, aura) |
| Asimetría | 5 | **6** | Cada hito usa el motor de su pueblo; la banda entre expertos sigue ancha (26–80 %) |
| Varianza | 6 | **6** | 23 remontadas de 90 |
| **Promedio** | **6,0** | **6,4** | Meta 6,5: el acoso, la banda entre expertos y los hitos flojos |

## Tropiezos

- **Las elecciones de la II salían idénticas en dos torneos** con datos distintos: la situación al decidir la II es la misma en las dos versiones y el azar viene de la semilla. Es lo esperado (determinista), no un error.
- **El eje como desempate inclinaba todo a la guerra**: la amenaza sumaba al eje militar y el Monte libre salía el 85 % (v1, v2). Ahora el eje solo cuenta para el estilo, y la amenaza suma solo a la defensa.
- **Palmares subió a 70–75 %** en las dos primeras vueltas: los demás perdieron su +10 % de recolección de la II y Palmares nunca lo tuvo. Se bajó la acogida del Macaco (−25 → −10 %), el capitão llega cada 70 s (no 50) y el mocambo de guerra perdió el +1 de ataque; Ayutthaya y el ushnu subieron un poco.
- Comandos con heredoc que el aislamiento del worktree no deja correr: los cambios de datos van por `tools/hitos_unicos.py`.
- **`tests/asedio.gd` probaba los hitos viejos** (la kallanka con +2 de ataque en el aura, la pukara con +1 de armadura global). Ahora prueba el aura con la amba (+1 de armadura cerca, solo cerca) y lo global de la II con la remonta (+10 % de vida del choque: 160 → 176).
- **`test_determinism` da el mismo hash (960404)**: son 5 minutos con los pueblos por defecto y nadie termina un hito. Las partidas más largas sí cambian (el torneo lo muestra).
- `tests/salud_ia.gd` marca un pueblo más que en `proceso/86` (4 de 6, avisos de ejército chico y sin mercado al minuto 15): con hitos económicos la IA a veces llega al 15 con menos tropa. Son avisos, no fallas.

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **960404** (igual; ver tropiezos) ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 11,95 ms de promedio, peor 71,9 ms (presupuesto 100) ([salida](pruebas/bench.txt)) |
| `tests/hitos_unicos.gd` (nueva) | **OK**, 243 controles: los 36 llevan a su edad, sus efectos entran, entrenan lo que dicen (y más rápido), los `genera` traen su unidad, cada par tiene planes distintos y una tecla Z y una X, la IA sin estilo elige los dos y la del boom y la del rush el suyo ([salida](pruebas/hitos_unicos.txt)) |
| `tests/civ_smoke.gd` | Los tres cruces juegan ([salida](pruebas/civ_smoke.txt)) |
| `tests/campaign_smoke.gd` | Las 30 misiones abren y avanzan; las que piden «hito» o «edad» usan el disparador genérico, no un hito por nombre ([salida](pruebas/campaign_smoke.txt)) |
| `tests/arte_guerra.gd` | **OK**, arte-5 con oro ([salida](pruebas/arte_guerra.txt)) |
| `tests/tutorial_letra.gd` | letra: victoria a las 9:49; indefenso: victoria a las 12:34, como en `proceso/86` (C-137) ([letra](pruebas/tutorial_letra.txt), [indefenso](pruebas/tutorial_indefenso.txt)) |
| `tests/saberes.gd` | **OK** ([salida](pruebas/saberes.txt)) |
| `tests/respuestas_mecanicas.gd` | **OK**, entre ellas «C-69: la iglesia no da combate» ([salida](pruebas/respuestas_mecanicas.txt)) |
| `tests/seleccion_pueblo.gd` | **OK** ([salida](pruebas/seleccion_pueblo.txt)) |
| `tests/salud_ia.gd` | 4 pueblos con avisos (antes 3) ([salida](pruebas/salud_ia.txt)) |
| `tests/asedio.gd`, `jugabilidad.gd`, `juego_tardio.gd`, `maravilla.gd` | **OK** ([asedio](pruebas/asedio.txt), [jugabilidad](pruebas/jugabilidad.txt), [juego tardío](pruebas/juego_tardio.txt), [maravilla](pruebas/maravilla.txt)) |
| Autotest con ventana, `--civ=etiopia --terreno=llano` | **OK**, 268 controles, a la primera ([salida](pruebas/autotest_etiopia.txt)) |

## Lo que queda

- **Kraal real y Fortaleza de la isla**: ganan 9–29 % cuando se eligen. Medir con `--civ=ayutthaya` antes de tocarlos.
- **Entre expertos**, Tawantinsuyu 80 % y Ayutthaya 26 %; el hostigador 66 %.
- Los pasajes marcados `[verificar]` en `docs/diseno/31` §4, a las consultas de `docs/diseno/29`.

## Commits

- Este paso, en la rama del agente (`worktree-agent-ac8d5a44887f0aa2c`).

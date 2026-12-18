# 32 · Mecánicas núcleo y diversidad de partidas

> **La corrección del autor (2026-12-09), que manda en este documento.** El FFA del análisis (`docs/analisis/aoe4-video-ffa.md`) llegó a 400 de población solo porque ese modo suma 50 de población por cada rey enemigo caído (el video termina en 450/450, `ffa` v44:30–47:45). **Eso no es una meta.** Lo que muestran los videos es la **diversidad** de partidas que permite el AoE4, y esa diversidad sale de **mecánicas núcleo fuertes**. «Eso es en lo que necesitamos enfocarnos: buen diseño de juego, que sea divertido y diverso.»
>
> **Quiénes.** Un consejo de diseño con voces simuladas, como en `docs/diseno/30` y `proceso/35`: **V**, veterano competitivo de AoE4; **A**, analista de esports; los **historiadores** de América Latina (**H-AL**), África (**H-Af**) y Asia (**H-As**); y **N**, un jugador nuevo que hace de tester.
>
> **Reglas.** Solo diseño: no se tocó código ni se corrió el juego. Valen las reglas cerradas: simulación en enteros y sin azar (`docs/06`), los números en `data/` (las cifras de acá son **mediciones** nuestras o del AoE4, no balance), nada sagrado como mecánica (`diseno/30`, D-034), sin combate naval (D-020), asimetría (D-003: lo de un pueblo no se regala a todos), y ninguna ayuda directa al que va perdiendo (el autor la rechazó en `proceso/34`, iteración 2). Las condiciones de victoria son de la capa común (`01`, `05`): un modo nuevo vale para todos, aunque cada pueblo lo viva a su manera.
>
> **Fuentes.** Los videos se citan con el nombre corto del análisis (`demu`, `simcity`, `algoritmo`, `trash`, `comercio`, `fc-escoces`, `historia`, `arabia`, `resp-vikingos`, `vikingos`, `escoceses`, `ladder-dlc`, `ffa`) y el minuto del video (`v12:30`). Las transcripciones y los cuadros quedan fuera de git (`/home/humodev/_01_Projects/aoe-1v1-analisis/`). Nuestras mediciones: `proceso/34`, `35`, `69`, `84`, `86`, `87` y `88`. Proceso de esta etapa: `proceso/90-diseno-nucleo`. Consultas nuevas: C-139 a C-142.

## Resumen

- **Por qué el AoE4 da partidas tan distintas:** cada opción fuerte tiene un **costo que se ve y se puede castigar**, y cada castigo tiene **respuesta**. Eso se repite en todos los pilares: la codicia económica contra el primer caballero, el hito en obra contra el asedio, el reloj de los sitios contra la tortuga. El mapa y el modo deciden **qué preguntas** se hace cada partida.
- **Raíces, pilar por pilar:** fuerte en asimetría y en hitos (4 de 5), flojo en tempo, defensa contra el acoso, remontadas, mapas, modos y relato (2 de 5). Promedio **2,7 de 5**.
- **Lo primero:** medir la diversidad (§5, hito 1), después batalla y defensa (C-128 a C-131 y la IA que defiende), después mapas que hacen preguntas y relojes visibles, y al final una mecánica de pueblo que cambie el cómo (la convocatoria) y un modo nuevo con base histórica (el **mando**).
- **No perseguir:** la población alta, el FFA de 8 como meta, el agua, las reliquias, la ayuda al que pierde y copiar cada truco de pueblo del AoE4.

---

# 1. Los pilares de la diversidad del AoE4

Cada pilar tiene **qué es**, **la evidencia** de los videos y **por qué da diversidad** (el mecanismo, no el adorno).

## P1. Economía con disyuntivas reales

**Qué es.** Dónde juntar, cuándo expandirse y cuánto arriesgar. Las fuentes no rinden igual ni están igual de seguras.

**Evidencia.**
- `algoritmo` v5:00–6:36: el abasí levanta un segundo centro en la piedra y un **tercero en el oro antes del minuto 7**; el maliense va todo militar. Las dos economías son opuestas y viables, y la partida es el choque entre las dos («uno muy agresivo contra uno muy defensivo», v10:18).
- `demu` v1:38: el francés abre con *survival techniques* y caza **adelantada**, lejos del centro; `resp-vikingos` v11:36: el jabalí que lo saca del alcance del centro es «comida expuesta, no segura».
- `resp-vikingos` v4:16–7:28: dos jinetes demoran un minuto el segundo centro del vikingo, «que es como matarle tres aldeanos».
- `fc-escoces` v1:06: el ganado escocés no compone como un aldeano: no hacerlo pierde lo que no se ganó, no la partida.
- `comercio` v1:05–3:17: el maliense tiene una veta de oro **expuesta** y el rival va directo ahí; cambia el plan entero.
- `trash` v19:10: un maliense con 5 reliquias y 3 sitios tiene la misma economía con 32 aldeanos menos.

**Por qué da diversidad.** La misma economía se puede armar **segura y lenta** o **expuesta y rápida**, y el rival decide si cobra el riesgo. Sin riesgo, la mejor economía es una sola.

## P2. Funciones y contadores legibles, con micro

**Qué es.** Piedra, papel y tijera que se lee en la pantalla y se cuenta en recursos, y un margen de micro que cambia el resultado.

**Evidencia.**
- `demu` v17:24: «tres lanceros (80) valen un caballero (240)»: el relator hace la cuenta en voz alta.
- `simcity` v3:46: el otomano «ya hace la unidad que contrarresta la que tu rival va a hacer»: una ventaja natural que se lee.
- `fc-escoces` v19:56–24:53: contra los hombres de armas escoceses, pocos ganan los de armas, algunos los ballesteros, muchos otra vez los de armas: **el contador depende de la escala**.
- `resp-vikingos` v19:30–28:06: springalds con fuego contra la masa de infantería: «derriten».
- Síntesis del análisis (§3.1): «el cambio de composición es la segunda historia de cada partida, después del tempo».

**Por qué da diversidad.** Si cada composición tiene contra, ningún ejército gana solo por ser más grande, y la partida obliga a mirar al rival y cambiar.

## P3. Objetivos de mapa que fuerzan el contacto

**Qué es.** Algo en el mapa que vale tanto que alguien **tiene** que ir a buscarlo: sitios, reliquias, comercio.

**Evidencia.**
- Los **sitios sagrados deciden o fuerzan el final en cinco de las ocho partidas** (análisis 1v1, §3.1): `demu` v26:51–35:00 (gana el que estaba abajo, porque el reloj lo obligó a atacar y pisó el sitio a 1:17 del final), `simcity` v29:19 y v34:54, `algoritmo` v37:18, `trash` v50:42 («saquen los relojes»: los tres sitios cambian de mano una y otra vez), `arabia` v6:12.
- `arabia` v6:12: un solo jinete parado en el lugar justo le cierra los sitios a Delhi: «si Delhi no tiene sitios, no juega».
- Las reliquias se cantan como marcador (5–0, 4–1, 3–2).
- `demu` v27:24: «no hay comercio en este mapa tampoco»: **el mapa decide qué objetivos existen**.

**Por qué da diversidad.** El objetivo le da al que va abajo un camino distinto de ganar la pelea grande, y al que va arriba una razón para salir de su base.

## P4. Pueblos que cambian el cómo, no solo los números

**Qué es.** Una mecánica que cambia un hábito del jugador.

**Evidencia.**
- `vikingos` v3:53: aldeanos automáticos y gratis hasta un tope: «no tenés que acordarte de hacer aldeanos».
- `escoceses` v2:44: ganado que se elige como un aldeano y come bayas sin gastarlas.
- `vikingos` v0:36: siete sagas con barra que premian el estilo del pueblo (incursión, caza, infantería).
- `fc-escoces` v8:18: el salón de reunión **convoca 12 jinetes de una vez**; `fc-escoces` v27:00: guardar cargas y «llamar un ejército entero de la nada».
- `simcity` v31:00–34:24: la Horda que re-maxea en un minuto contra las escuelas militares otomanas que dan tropa gratis: dos economías de producción que no se parecen.
- El costo: `ladder-dlc` v66:05: un top 20 elige el hito escocés «sin saber qué hace». Dificultad 1 de 3 (vikingos) y 2 de 3 (escoceses).

**Por qué da diversidad.** El cruce entre dos pueblos ya es una partida distinta antes del primer clic; y dentro de un pueblo, la mecánica abre planes (castillo rápido escocés para cobrar la convocatoria, muchos centros vikingos porque los aldeanos salen gratis).

## P5. Elegir el hito fija una estrategia

**Qué es.** La subida de edad es una apuesta: qué edificio te ahorrás y qué plan abrís.

**Evidencia.**
- `historia` v4:28: fuerte Baugr (el hito **es** un cuartel). `resp-vikingos` v8:30: la Torre del Cuerno de Oro cubre la caza y las bayas.
- `demu` v16:17–22:34: la Barbacana china en el medio del mapa y el Palacio Rojo francés **adelantado**, cancelado y vuelto a poner («you cheeky devil»).
- `trash` v3:12–10:13: combos de hitos con nombre («Exodia»: tortuga y boom a la vez); `trash` v11:50: el corral Fulani como **momento** de la partida.

**Por qué da diversidad.** Dos opciones por edad, que se ponen en el mapa y se pueden tirar, multiplican los caminos por cuatro edades.

## P6. Ventanas de tempo y ataques a tiempo

**Qué es.** Momentos en que un plan es más fuerte que el otro y hay que cobrarlo antes de que se cierre.

**Evidencia.**
- La II llega entre 4:18 y 4:40 en casi todas las partidas; la III de 8:40 a 17; la IV de 13 a 33 (análisis 1v1, §3.4).
- `demu` v2:11: el poder del francés es «flexear el primer caballero» y sacar al rival de sus tiempos (la piedra del segundo centro, v4:50).
- `historia` v4:59: «el pico de fuerza del japonés es la III; nunca cambió».
- `arabia` v22:06: el relator define el tempo: sin sitios **antes**, la subida llega tarde, los lanceros tarde, menos incursiones, y el rival crece de más. `arabia` v24:45, regla uno: «no pelees mientras subís de edad».
- `resp-vikingos` v12:08: imperial rápido al 13, que pierde contra 39 bondi y 25 berserkers.

**Por qué da diversidad.** Si cada plan tiene su ventana, la misma partida cambia de dueño varias veces; sin ventanas, gana el que llega primero a la última edad.

## P7. Defensa que hace de la agresión un riesgo calculado

**Qué es.** Herramientas que castigan al que ataca mal, sin anular al que ataca bien.

**Evidencia.**
- `algoritmo` v12:01–15:52: contra los arietes, **tres trabajos de los aldeanos**: reparar el centro, entrar para sumar flechas y salir a quemar el ariete; «perder aldeanos es mejor que perder el centro».
- `resp-vikingos` v4:16: Beasty lee *textiles* sin aldeanos en cola, espera a los bondi y no pierde a nadie.
- `algoritmo` v28:33: fortaleza abasí cancelada al 90 %.
- `demu` v5:24: «hay causa y hay efecto»: el segundo centro chino sale a salvo porque el francés tardó, y el centro nuevo mata caballeros. `demu` v7:01, la trampa china: «segundo centro, Song, oficiales, mejoras… y te morís».

**Por qué da diversidad.** Con defensa que paga, atacar y no atacar son decisiones; sin ella, el acoso gana siempre o nunca.

## P8. Remontadas

**Qué es.** El que va abajo tiene caminos reales para volver, sin que el juego le regale nada.

**Evidencia.**
- `algoritmo` v30:13: la vuelta abasí, 74 militares contra 18 con 18 000 recolectados de diferencia **en contra**; v42:37: «siempre hay una vuelta en esta partida».
- `demu` v26:51–35:00: el francés va abajo, pero el reloj del sitio obliga al chino a defender en campo abierto, y el francés lo da vuelta.
- `simcity` v31:00: 31 aldeanos perdidos y 200/200 otra vez en un minuto: «con 15 000 flotando, perder 20 aldeanos es más regalo que castigo».
- `fc-escoces` v36:16: 84 aldeanos muertos contra 15 **a favor** del escocés, y aun así pierde contra los cañones de Lancaster.

**Por qué da diversidad.** Las remontadas salen de los otros pilares: contadores baratos contra élite caros, relojes que sacan al líder de su base, defensa fuerte en casa y la codicia del que va arriba. No hay una regla de «ayuda»; hay mecánicas que no se dejan acumular.

## P9. Modos y condiciones de victoria

**Qué es.** Cómo se gana cambia qué se juega.

**Evidencia.**
- `demu` v0:00: rey de la colina, **un solo sitio** en el centro: otra partida que la de tres sitios.
- `simcity` v34:54: el observador muestra a la vez «Sacred Victory Approaching 02:47» y «Landmark Victory Approaching (3/4)»: la carrera de bases es un final con nombre.
- `ffa`: maravilla con cuenta de 12 minutos (v43:30) y un modo con reyes que suman población; la sala muestra partidas «4v4 400», «nómade» y «MegaRandom» (v48:15–48:30).
- Casi todas terminan por **rendición** (al menos cinco de ocho, análisis 1v1, §3.1), y dejar de producir ya es la señal.

**Por qué da diversidad.** Cada modo hace otra pregunta con el mismo motor; para el jugador es variedad gratis.

## P10. Mapas que cambian la estrategia

**Qué es.** El mapa decide qué plan es bueno.

**Evidencia.**
- `algoritmo` v1:40–2:11: el relator abre con **estadísticas de mapa**: qué pueblos y planes salen en Arabia seca («el abasí hace segundo centro antes del 7 en el 70 %»).
- `historia` v0:00: el mapa del torneo, con bayas en pares, es «hecho para los vikingos».
- `trash` v3:44: «el mapa es Gorge: cinco reliquias, tres sitios».
- `arabia`, `simcity`, `fc-escoces`: Arabia seca, tierra abierta, agresión y tempo; `demu`: rey de la colina; `ffa`: agua y una mudanza de base.

**Por qué da diversidad.** El mapa es la primera variable de la partida; con mapas que piden cosas distintas, el mismo cruce de pueblos se juega distinto.

## P11. Exploración e información

**Qué es.** Saber lo que hace el rival vale, y esconderlo también.

**Evidencia.**
- `demu` v8:40: «valor destruido 65: mató un explorador y nada más; juega a ciegas».
- `algoritmo` v2:11–3:20: el explorador confirma el ala económica del abasí antes de que termine.
- `resp-vikingos` v4:16: leer la cola del rival (textiles sin aldeanos) predice el ataque.
- `trash` v40:48: el maliense sale del sigilo cuesta abajo: la emboscada es información negada.

**Por qué da diversidad.** Con niebla y lectura, el plan del rival se responde en el momento; sin información, cada uno juega su guion.

## P12. La micro que explota el que juega bien

**Qué es.** Lo que separa al bueno del muy bueno con el mismo ejército.

**Evidencia.**
- `simcity` v25:31: rodear a los mangoneles; el otomano escapa con la masa de ballesteros.
- `simcity` v4:19: Batu Khan cazando aldeanos; `demu` v22:34: el francés mata casi todos los trebuchets que tiran su hito.
- `trash` v40:48: los mangoneles tiran «desde la tercera cuerda» (desde arriba).
- `vikingos` v14:45: curarse comiendo: sacar a los heridos.

**Por qué da diversidad.** La micro hace que el mismo plan dé resultados distintos según quién lo juega, y abre peleas que se ganan en inferioridad.

## P13. Momentos y relato (lo que hace gritar al relator)

**Qué es.** No es una mecánica: es lo que las mecánicas tienen que **producir y mostrar**.

**Evidencia.** En el análisis 1v1, §3.2, el relator levanta la voz con: la asimetría (agresivo contra defensivo), el **reloj** corriendo, la **vuelta**, la carrera de bases, la fortaleza cancelada al 90 %, el hito que cae, la emboscada desde el sigilo, el **ejército convocado** de la nada (`fc-escoces` v30:17: «tantos momentos en que miré a los escoceses y dije: qué bueno»), el fuego que derrite una masa y la codicia castigada. Y el ritmo deja **silencios**: en `simcity` no hay pelea grande hasta el 24, y el relator la vende como «una partida pareja que se carga». `trash` v51:16: el propio relator busca «cómo aumentar la diversidad de las partidas» que elige.

**Por qué importa.** Si el juego produce esos momentos pero nadie los ve (sin relojes grandes, sin barra comparada, sin contador de la mecánica propia), para el que mira no existen.

## Lo que tienen en común

**V:** «Todos los pilares son lo mismo visto desde distintos lados: una opción fuerte con un costo que el rival puede cobrar. El tercer centro antes del 7 es fuerte si nadie lo castiga; el castillo rápido es fuerte si cobra algo al llegar; la tortuga es fuerte si no hay reloj.»
**A:** «Y el mapa y el modo deciden qué opciones existen. Por eso los relatores abren con estadísticas de mapa: el mapa es el primer dato de la partida.»

---

# 2. Auditoría de Raíces por pilar

Nota de 1 a 5 (5: como el AoE4). La evidencia es nuestra: los torneos de estilos (`proceso/35`, `69`, `87`), el torneo de la IA normal y la vara del panel (de 0 a 10, `proceso/87`: **6,4**).

| Pilar | Nota | Lo que tenemos | Lo que falta o está flojo |
|---|---|---|---|
| **P1** Economía con disyuntivas | **3** | Seis motores propios (cumbi, kulliñ, ka'a, amole, oficios, suai), arcilla de casa que se agota, ingenios neutrales, techo de lo disputado, comercio con bloqueo, rukas junto a lo lejano (D-036), puesto de vigía y ropa acolchada (C-115) | El generador es **simétrico por giro** y reparte parejo: no hay «comida expuesta» ni veta rica en un lugar peligroso. Expandirse es una palanca enorme (mapuches con 75 aldeanos al 15 y 68–80 %, Palmares con 26 y 20–33 %, `proceso/35`, `69`), pero de un solo sentido: no hay un costo visible que el rival cobre |
| **P2** Funciones y contadores | **3** | Triángulo choque > distancia > línea (D-007), bonos planos, asedio de área esquivable y ataque al suelo (D-031), rodeo, formación que se suelta (`proceso/84`), lancero desde la I, `tests/micro.gd` | **El de más ejército máximo gana 161 de 180** (`proceso/35`): el tamaño pesa más que la mezcla. Problemas de escala (30 honderos contra 13 jinetes, `proceso/34`). Sin carga ni contra-carga (C-128). Dentro de una misma función las unidades se parecen |
| **P3** Objetivos de mapa | **3** | Tres sitios con renta y reloj de 10 min, que solo toma la unidad que no pelea (D-034, C-119): tomar un sitio ya es una decisión; feria y comercio; ingenios | Un solo tipo de objetivo cierra la partida: **sitios en 46 de 90** (`proceso/69`) y 55 de 90 (`proceso/87`). El hostigador gana 13 de 20 por sitios **sin pelear la grande**. Sin reliquias (bien, son sagradas), no hay un segundo objetivo de mapa que dé algo distinto de riqueza |
| **P4** Pueblos que cambian el cómo | **4** | Lo más fuerte del juego: Palmares no entrena aldeanos (fama, acogida, oficios), lof disperso y ruka depósito, corte que se muda y gult, bifurcación misión o monte, barrios de Ayutthaya y elefante del rey que cobra, mit'a y caminos | La banda entre expertos es ancha: **Tawantinsuyu 80 %, Ayutthaya 26 %, Palmares 33 %** (`proceso/87`); un pueblo que no escala no da partidas distintas, da derrotas. Ningún pueblo tiene un «momento» propio que se vea desde lejos (la convocatoria, la saga); falta el contador de la mecánica propia y la dificultad visible (C-125, pendiente) |
| **P5** Hitos que fijan el plan | **4** | D-038: los 36 son edificios con papel propio; **0 de 36** por debajo del 25 % en el torneo de estilos; cada estilo levanta 27–35 hitos distintos; el boom va 74 % a la economía, el rush 63 % a la guerra | Kraal real y Fortaleza de la isla ganan 9–29 % cuando salen. Falta saber si un humano los elige distinto que la IA. Ningún hito se pone **adelante** como fortificación todavía (la IA no lo hace) |
| **P6** Tempo y ventanas | **2** | Castillo rápido 46 %, rush 43 % (gana destruyendo), boom 50 % (`proceso/87`); la III con pico propio (C-116); la IV más cara (C-117, D-035) | **Gana el de más edad 48 de 50** cuando terminan en edades distintas (`proceso/69`). Alguien llega a la IV en 83 de 90. No hay ventana en la que una edad menor le gane a una mayor con un plan. No tenemos la tabla de nuestro ritmo 1v1 (análisis 1v1, §4) |
| **P7** Defensa contra la agresión | **2** | Centro con flechas por alojado y campana (D-037), torres y fortalezas más baratas (C-118), puesto de vigía, reparar lo propio más rápido | **El hostigador gana entre el 50 y el 70 % en cuatro etapas seguidas, y arriba del 60 % en tres** (`proceso/35`: 70 %; `69`: 63 %; `86`: 50 % en 30 partidas; `87`: 66 %) y mata unos 31 aldeanos por partida. La campana en los depósitos empeoró las cosas (`proceso/86`). La vara de contrajuego está **clavada en 5 de 10** desde `proceso/34`. Faltan los rompe-muros tempranos (C-131) y la gente sobre la muralla (C-130) |
| **P8** Remontadas | **2** | 19–25 % de remontadas (35 de 180; 23 de 90); los sitios piden una unidad que se puede cortar; el aura militar de los hitos vale solo cerca (C-76 a) | La edad decide (48 de 50). Lo que predice al ganador es lo mismo que hace ganar: más ejército (161/180), más aldeanos muertos (158/178), más sitios (146/168). Nada se deja de acumular salvo el techo de lo disputado |
| **P9** Modos y victorias | **2** | Conquista, hitos, sitios, maravilla, rendición y tiempo límite, todo elegible en el menú; diseño del modo nómade (`diseno/28`) | Un solo modo con interruptores. La maravilla cierra 3 de 90. No hay modo de un sitio, ni carrera de hitos visible («3/4»), ni un modo con identidad propia. Los relojes no se ven como reloj grande para los dos |
| **P10** Mapas | **2** | 13 terrenos (llano, montaña, río, bosque, valle, altiplano, bosque templado, selva, mesetas, delta, sierra, islas, fortines), relieve con bono de altura (D-027), ríos con vados | Son **biomas**, no preguntas: nunca medimos si un mapa cambia qué estilo gana (`tools/torneo_estilos.gd` ni siquiera elige terreno). El llano alejado es «una llanura parda casi lisa» (`proceso/88`). Simetría por giro que se lee artificial |
| **P11** Información | **3** | Niebla, explorador a pie, sigilo propio de tres pueblos, puesto con visión, IA que solo usa lo que ve | No se lee la actividad del rival al verla (si su centro produce, qué investiga). Sin estadísticas del observador. La vara: 6 de 10 sin cambios en cinco etapas |
| **P12** Micro | **3** | Rodeo, suelta, esquivar el asedio, ataque al suelo, emboscada, altura | Sin carga para retirar y volver a cargar (C-128), sin peso en los montados (C-129), sin premio por sacar heridos (cura en el campamento, `diseno/30` C2) |
| **P13** Momentos y relato | **2** | IA contra IA, repeticiones con línea de tiempo, `--cine`, avisos de sitios a 120 y 60 s | Ni barra comparada, ni relojes grandes, ni contador de la mecánica propia, ni informe de la repetición que encuentre las vueltas (análisis 1v1, §4–5) |
| **Promedio** | **2,7** | | |

**A:** «Nuestro techo no es la asimetría: es que las partidas se deciden por la misma variable. Más ejército, más edad, más sitios: el que va arriba en una va arriba en las tres.»
**V:** «Y el acoso sin respuesta es el agujero más viejo. Tres de las últimas cuatro etapas con el hostigador arriba del 60 %. Mientras eso siga, todos los planes compiten contra uno.»
**N:** «Yo no sé cuándo voy ganando. En el AoE4 el relator me lo dice con un número; acá tengo que adivinar.»

---

# 3. Propuestas que encajan con Raíces

Prioridad: **1** (lo primero), **2**, **3**. Costo: **S** (días), **M** (una o dos etapas), **L** (varias). Cada propuesta dice qué pilar refuerza y de qué depende. Ninguna lleva números: los puntos de partida van a `data/` y se miden.

## 3.1 Medir antes de diseñar

### N1. Índice de diversidad y ritmo 1v1 · P6, P8, P9, P10, P13 · S · prioridad 1

Sin esto, todo lo demás es opinión. Sobre `tools/torneo_estilos.gd` y la telemetría:

- **Índice de diversidad de estrategias (IDE):** entropía normalizada de los ganadores por la combinación *estilo × plan de hitos × forma de terminar* (de 0 a 1). Hoy se puede calcular con los JSON de `proceso/87`.
- **Planes ganadores por pueblo:** cuántos estilos ganan el 40 % o más con ese pueblo (con al menos 8 partidas).
- **Formas de terminar:** la parte de sitios, conquista, maravilla, puntaje y rendición. Meta: ninguna pasa del 45 %. **Cambio de `proceso/122` (D-044, C-162 c):** los torneos de medición van sin reloj y la IA se rinde como un jugador, así que la rendición es el final normal (en el AoE4, casi todas terminan así). La meta de los 45 % vale para los otros finales (conquista, sitios, maravilla), contados sobre las partidas que no terminan por rendición; el tope de seguridad (90 min) no pasa del 5 %.
- **Edad contra resultado:** «gana el de más edad» (hoy 48 de 50).
- **Ritmo 1v1:** subidas, primera escaramuza, primera pelea grande, duración (mediana y rango intercuartil) y forma de terminar, en la misma tabla que el análisis 1v1, §3.4 (con `tools/experta_edades.gd`).
- **Por mapa:** `--terreno=` en el torneo de estilos, para saber si el estilo que gana cambia con el mapa.

**A:** «Es lo que hace el relator antes de cada partida: estadísticas de mapa y de cruce (`algoritmo` v1:40). Nosotros las tenemos en JSON y no las miramos así.»

## 3.2 Batalla, defensa y tempo

### N2. Responder C-128 a C-131 y hacer la oleada · P2, P7, P12 · M · prioridad 1

Ya están diseñadas en `diseno/30` y esperan al autor. El consejo recomienda las opciones por defecto, en este orden y por estos pilares:

1. **B2, ingenieros de asedio (C-131 a):** es el rompe-tortuga temprano que falta y el que más mueve el contrajuego.
2. **B1, gente sobre la muralla (C-130 a):** solo **con** B2 (la tortuga sola ya llegó al 70 % en `proceso/69`).
3. **A4, carga (C-128 a):** le da al lancero un papel que se ve y al jinete una micro (retirar y volver a cargar); el pisotón del elefante es un momento de relato.
4. **A5, aceleración de montados y elefantes (C-129 a):** el peso que pide la carga.

Depende de: las respuestas del autor. Se mide con `movimiento_qol`, `micro` y un torneo dirigido (`--con=tortuga,rush,fast_castle`), como decía `diseno/30`.

### N3. La IA que defiende sus campamentos y los tres trabajos · P7, P8 · M · prioridad 1

El hostigador no tiene respuesta porque **la IA no la da**, no porque el juego no la tenga (`proceso/35`, `69`, `86`). Lo que hace un humano en el AoE4 (`algoritmo` v12:01, `resp-vikingos` v4:16):
- mandar 3 a 5 de tropa al campamento atacado cuando hay un puesto que avisa, y volver;
- los **tres trabajos** contra el ariete: reparar, alojarse y salir a quemar;
- leer la cola del rival **solo con lo que ve** (sin trampa): si vio la mejora de aldeanos sin aldeanos en cola, prepara lanceros.

Meta: hostigador ≤ 60 % y «el que mató más aldeanos gana» ≤ 80 %. Y el Arte de la guerra suma una lección con los tres trabajos (análisis 1v1, §5.8).

### N4. Ventanas visibles: el hito de la IV se anuncia · P6, P8, P13 · S · prioridad 2

La IV cuesta más y tarda más (C-117), pero el que va atrás no sabe **cuándo** pegar. En el AoE4 la regla uno es «no pelees mientras subís» (`arabia` v24:45), y el hito en obra es el blanco que todos buscan. Propuesta: cuando alguien **pone el cimiento** del hito de la IV, todos lo saben (aviso y un punto en el minimapa, sin revelar lo que hay alrededor). El hito en obra ya tiene la mitad de la vida (`proceso/34`, 3a) y la experta ya sabe ir a buscarlo (`ia_hito_en_obra`). Es una ventana para el que va atrás que **no le regala nada**: tiene que ganar la pelea. Consulta **C-142**.

**V:** «No es ayuda: es información. El que sube tiene que defender su obra o subir donde no lo vean llegar.»

### N5. La edad trae opciones, no solo fuerza · P6, P8 · M · prioridad 2

Gana el de más edad 48 de 50 aunque D-035 ya achicó lo que da la IV. El problema no es el número, es que la IV **suma** sin cambiar nada. Siguiendo el patrón del AoE4 (la tropa común con mejoras sigue sirviendo: «tres lanceros valen un caballero», `demu` v17:24), dos herramientas a medir, sin tocar D-035:
- **La línea común cambia de papel en cada edad** en lugar de solo subir números: la élite de la III y la herrería deben dejar a la tropa común como respuesta barata a la élite cara (el contador por costo).
- **Las mejoras de la IV como elecciones** (la opción c de C-117, que no se eligió): de a pares, como los hitos, para que llegar a la IV sea un plan y no un premio. Depende de N1 (saber si la edad sigue decidiendo después de N2 y N3). **No** abre consulta todavía: se mide primero.

## 3.3 Mapas que hacen preguntas

### N6. Cinco mapas por función, no por bioma · P10, P1, P3 · M–L · prioridad 2

Cada mapa hace **una pregunta** al jugador. El bioma (llano, selva, altiplano) sigue siendo la piel; la pregunta es la forma:

| Mapa (nombre de trabajo) | Pregunta | Qué lo hace | A quién favorece (a medir) | Base geográfica |
|---|---|---|---|---|
| **Pampa abierta** | ¿Atacás temprano? | Tierra abierta con relieve suave y lomas que dan altura; recursos repartidos; pocos embudos. Nuestra Arabia seca, pero sin el «llano vacío» de `proceso/88` | rush, hostigador, montados | La pampa y la llanura del Chaco |
| **Cerro del medio** | ¿Quién tiene la altura? | Un solo sitio en la cima central, con laderas y dos o tres subidas; el bono de altura (D-027) decide la pelea | control, tortuga, Etiopía (altura), honderos | Un pukara, una amba |
| **Río con vados** | ¿Por dónde se cruza? | Río ancho con pocos vados como embudos; recursos ricos del otro lado; comercio a lo largo del río | Ayutthaya y guaraníes (canoas, khlong), tortuga | Paraná, Chao Phraya |
| **Monte cerrado** | ¿Dónde te esconden? | Monte que hace muralla, picadas angostas, claros con los sitios | mapuches, guaraníes y Palmares (sigilo), emboscada | Mata atlántica, la selva paranaense, la Araucanía |
| **Riqueza al medio** | ¿Cuánto arriesgás? | Casa pobre en riqueza y piedra; vetas ricas y caza grande lejos, en el medio y en los bordes | boom contra hostigador; la expansión se cobra | Las minas y salinas disputadas (el amole, los ingenios) |

- **Equidad:** `tests/equidad.gd` sigue valiendo, pero para la **casa**; lo del medio es igual para todos por construcción.
- **Rey de la colina** del AoE4 (`demu` v0:00) entra como el **Cerro del medio**, con un solo sitio. En el sitio del centro ya existe Lalibela para Etiopía (C-69); el consejo pide **no** poner un lugar sagrado vivo de ningún pueblo como el único sitio de la cima: el sitio del cerro es un lugar neutral (una *apacheta* no, por sagrada, `diseno/30` D4; un mirador o un paso).
- Se mide con N1: un mapa «hace su pregunta» si el estilo que más gana ahí **no** es el que más gana en otro mapa.
- Consulta **C-141** (qué conjunto y si la riqueza al medio entra).

**H-AL:** «Los nombres de trabajo describen paisajes, no pueblos: ningún mapa se llama como un territorio en disputa hoy.»
**N:** «Que el menú diga la pregunta en una línea: "Río con vados: los cruces son todo". Así elijo sabiendo.»

### N7. Riesgo y premio en los recursos de todos los mapas · P1 · S–M · prioridad 2

Aunque C-141 elija no hacer la Riqueza al medio, en todos los mapas: la caza grande y una veta rica **lejos y expuestas**, más rendidoras que las de casa (como el ciervo adelantado del francés, `demu` v1:38, y el jabalí «expuesto», `resp-vikingos` v11:36). En datos del generador (`recursos_mapa`). Va con **D1, arreo con el explorador** (`diseno/30`, S): el explorador tiene trabajo en el arranque y se pueden robar animales del rival.

## 3.4 Modos y condiciones de victoria

### N8. Relojes grandes y carrera de hitos visible · P9, P3, P13 · S · prioridad 1

Ya está casi todo en la simulación (análisis 1v1, §5.3): cuenta grande de sitios y de maravilla arriba al centro, para los dos y para el observador; contador de hitos caídos («3/4»); aviso en la repetición. Es lo que convierte nuestros finales en momentos (`simcity` v34:54).

### N9. Modo «Mando» (la versión respetuosa del regicidio) · P9, P4, P13 · M · prioridad 3

**La pregunta.** ¿Hay un modo de «proteger al rey» que sea históricamente plausible y respetuoso para seis pueblos que en buena parte **no tenían rey**? El consejo lo discutió.

**H-AL:** «Un "matá al Inca" reproduce Cajamarca: la captura de Atawallpa en 1532 es el relato del conquistador, el que dice que un imperio cae porque le quitan la cabeza. Y para los mapuches es al revés de la historia: el *toqui* se elegía para la guerra, y cuando caía uno se nombraba otro; por eso la Corona no pudo con ellos [verificar en la ficha]. Palmares tenía rey en el Macaco, pero la muerte de Zumbi en 1695 es hoy una memoria viva (el 20 de noviembre en Brasil): no puede ser una condición de victoria.»
**H-Af:** «En Etiopía sí hay base: el rey estaba en la corte que se movía con el ejército, y la muerte del rey en batalla desarmaba al ejército (Gälawdewos, 1559 [verificar]).»
**H-As:** «En Ayutthaya también: el rey peleaba sobre el elefante y el duelo de elefantes (*yutthahatthi*) de Naresuan en Nong Sarai, 1593, terminó la batalla [verificar]. Pero el nombre del rey no va en la unidad.»
**V:** «Entonces la mecánica es la asimetría: decapitar a un Estado centralizado es fácil de entender y difícil de hacer; decapitar a una confederación es imposible, hay que ganarle a todos sus jefes.»

**La regla común:** cada jugador tiene su **mando** y pierde cuando cae todo su mando. Lo que es el mando lo dice cada pueblo, con base histórica y **sin nombres de personas reales**:

| Pueblo | Su mando (propuesta, [verificar] todo) | Cómo se juega |
|---|---|---|
| Etiopía | La **corte** (*kätäma*) con el rey adentro: el edificio que ya se muda | Un blanco que camina: la corte se arma en otro lado; fuerte pero único |
| Ayutthaya | El **jefe sobre el elefante** de guerra (no el *chang luang*, que es el almacén; un elefante de mando aparte) | Pelea en el frente y es muy fuerte; si cae, se pierde: arriesgarlo es la decisión |
| Tawantinsuyu | Los ***apu*** (generales) de los *suyu*: **cuatro**, uno por cada cuarto [verificar] | Ni el Sapa Inka ni el inca en andas: el Estado se mantiene mientras quede un *apu* |
| Mapuches | Un ***lonko* por lof** (más lof, más mando) y el *toqui* no cuenta | El mando más difuso: hay que barrer los lof |
| Guaraníes | El ***mburuvicha*** de cada aldea y la asamblea (*aty guasu*) | Varios, como los mapuches, pero con las aldeas juntas |
| Palmares | Un ***capitão* por mocambo** | Como la confederación de mocambos: sin un rey que matar |

- El mando **no** es la unidad de los sitios (la guía no se toca, D-034) ni algo sagrado: ningún *umu*, machi, karai ni monje es mando.
- Balance esperable: los pueblos de un solo mando lo tienen más fuerte y protegido; los de muchos, más frágil y repartido. Se mide con N1 (la parte de partidas que terminan por mando).
- Es un **modo de partida** (como la maravilla, se elige en el menú), no la regla de siempre.
- Depende de: la consulta a comunidades (`diseno/29`) para los nombres; la IA que protege y caza el mando.
- Consulta **C-139**.

### N10. El modo nómade, con la mudanza como mecánica · P9, P4, P10 · M–L · prioridad 3

`diseno/28` ya fija lo que falta (capital al fundar, `bases[pid]` móvil, IA que elige lugar, tope para fundar). Encaja con cuatro pueblos (lof, corte, tekoha, mocambos) y con el pedido del análisis del FFA de «mudarse a tierras mejores» sin barcos. Va después de N6: sin mapas con lugares mejores y peores, fundar en cualquier lado da lo mismo.

## 3.5 Mecánicas de pueblo que cambian el cómo

### N11. Una convocatoria para un solo pueblo · P4, P6, P13 · M · prioridad 2

El «tema» de la expansión del AoE4 (`fc-escoces` v8:18, v27:00; `vikingos` v20:53): un ejército que llega en segundos, con cargas limitadas y pagado con un recurso. Es un **momento** para el relator y le da al castillo rápido algo que cobrar al llegar (`proceso/35`: «no le falta velocidad: le falta un premio»).

**Para un pueblo** (D-003). El consejo propone **Ayutthaya**, con la **leva de los *phrai***: en Ayutthaya el poder era el control de la gente, no de la tierra; los *phrai* estaban inscritos en un *krom* (departamento) y servían por turnos, y el rey los llamaba a la guerra [verificar: Baker y Pasuk, 2017; La Loubère, 1691]. En el juego: desde la III, el hito o el centro convoca de una vez una tanda de su línea común, con cargas que suben con los barrios o los *krom* (edificios) que tenga. Encaja con su motor (los barrios ya alquilan compañías) sin repetirlo: las compañías se pagan en riqueza; la leva, en alimento (el arroz que mantiene a los *phrai*).

**Por qué Ayutthaya:** es el pueblo más bajo entre expertos (26 %, `proceso/87`) y su IV de guerra (Guardia extranjera) es la más elegida: le falta un pico en la III. Alternativas que el consejo ve plausibles: el *kitet* etíope (el llamado general a las armas de la corte [verificar la época]) y la junta del malón mapuche (pero los mapuches ya tienen relevo, arreo y malón, y están arriba). El Tawantinsuyu no: ya leva escuadrones desde las *qollqa* y está en 80 %. Consulta **C-140**.

### N12. Contador de la mecánica propia y metas visibles · P4, P13 · S–M · prioridad 2

El patrón de las sagas, **sin lo sagrado**: cada pueblo tiene **un número que se ve** en su esquina y en el observador, con 3 a 5 marcas que dan algo al cumplirse. Con lo que ya existe:
- Palmares: la **fama** con umbrales («la gente llega») y las correrías que liberan;
- mapuches: cabezas en los corrales y cabezas arreadas;
- Tawantinsuyu: tramos de camino conectados y talleres;
- guaraníes: la vía elegida y la yerba;
- Etiopía: los gult y las mudanzas de la corte;
- Ayutthaya: el suai y los barrios.

El jugador nuevo tiene un objetivo en la I (**N:** «lo de las sagas sí lo entendí al toque»), y el observador, lo asimétrico para contar. Va con la dificultad visible en la selección (C-125, pendiente del autor).

### N13. Que cada pueblo tenga al menos tres planes que ganan · P4, P5 · M · prioridad 2

La meta de D-009 medida con N1: por pueblo, al menos **tres estilos** que ganan el 40 % o más entre expertos. Hoy Palmares y Ayutthaya no llegan con casi ninguno. Las palancas ya identificadas, sin mecánicas nuevas: Palmares, que la fama escale con la expansión **temprana** (`proceso/35`, `69`); Ayutthaya, el Kraal real y la Fortaleza de la isla (`proceso/87`) y la convocatoria (N11); Tawantinsuyu a la baja entre expertos sin tocar la IA normal. **Se balancea por planes, no por pueblos**: un pueblo al 50 % con un solo plan que gana es un pueblo aburrido.

## 3.6 Información, micro y relato

### N14. Ver lo que hace el rival cuando se lo ve · P11 · S · prioridad 3

Cuando un edificio del rival está a la vista, se ve **si trabaja** (humo, gente, la pieza que se arma) y, con el explorador cerca, la **línea** que produce (un ícono chico sobre el edificio). Es la lectura de la cola del AoE4 (`resp-vikingos` v4:16) hecha con la vista, no con un panel; la IA ya usa solo lo que ve (`08`).

### N15. Capa del observador para 1v1 · P13, P11 · M · prioridad 2

La del análisis 1v1 (§5.1, §6.2–6.5): barra comparada (recursos, ingreso, aldeanos por recurso, aldeanos y militares contra, tira y afloja), estadísticas que se alternan (ocioso, destruido, aldeanos muertos, valor del ejército, el neto «recolectado menos destruido»), contador de N12 y tarjeta de los dos pueblos con su faja. Más el **informe de la repetición** que encuentra vueltas, hitos caídos y fortalezas canceladas, para elegir las buenas sin saber el final (`trash` v10:45).

### N16. Cura en el campamento y estrepes de Palmares · P12, P4 · S–M · prioridad 3

Las dos de `diseno/30` que suman micro sin nada sagrado: **C2**, la tropa fuera de combate se cura despacio junto a un edificio militar propio (premia sacar heridos); **E1**, los estrepes de Palmares, el contrajuego del pueblo sin caballería a la carga de N2. Van detrás de N2.

## 3.7 La tabla

| ID | Propuesta | Pilares | Costo | Depende de | Prioridad |
|---|---|---|---|---|---|
| N1 | Índice de diversidad, ritmo 1v1 y torneo por mapa | P6, P8, P9, P10, P13 | S | — | **1** |
| N2 | Carga, aceleración, adarve e ingenieros (C-128 a C-131) | P2, P7, P12 | M | respuestas del autor | **1** |
| N3 | La IA defiende campamentos; los tres trabajos; lectura de la cola | P7, P8 | M | — | **1** |
| N8 | Relojes grandes y carrera de hitos «3/4» | P9, P3, P13 | S | — | **1** |
| N4 | El hito de la IV se anuncia a todos | P6, P8, P13 | S | C-142 | 2 |
| N5 | La edad trae opciones (mejoras de la IV de a pares) | P6, P8 | M | N1, N2, N3 medidas | 2 |
| N6 | Cinco mapas por función | P10, P1, P3 | M–L | N1 (torneo por mapa), C-141 | 2 |
| N7 | Riesgo y premio en los recursos; arreo con el explorador | P1, P11 | S–M | — | 2 |
| N11 | Convocatoria de un pueblo (Ayutthaya, por defecto) | P4, P6, P13 | M | C-140, historiadores | 2 |
| N12 | Contador de la mecánica propia y metas visibles | P4, P13 | S–M | C-125 | 2 |
| N13 | Tres planes que ganan por pueblo | P4, P5 | M | N1 | 2 |
| N15 | Capa del observador e informe de la repetición | P13, P11 | M | N12 | 2 |
| N9 | Modo «Mando» | P9, P4, P13 | M | C-139, consulta a comunidades | 3 |
| N10 | Modo nómade | P9, P4, P10 | M–L | N6, `diseno/28` | 3 |
| N14 | Ver lo que hace el rival cuando se lo ve | P11 | S | — | 3 |
| N16 | Cura en el campamento y estrepes | P12, P4 | S–M | N2 | 3 |

---

# 4. Lo que no hay que perseguir

- **La población alta.** Los 400 del FFA son un premio del modo, no del juego. El tope de siempre (200) alcanza para todos los pilares; subirlo cuesta rendimiento (`proceso/88`: ticks de 109–146 ms pasado el minuto 20 a 170–190 por jugador) y no agrega ninguna decisión.
- **El FFA de 8 como formato de referencia.** El 1v1 y el 2v2 son donde se ven los pilares. El FFA queda como modo, con lo que ya hay (lista de jugadores, tributo, puntaje).
- **El agua.** Sin combate naval (D-020). Lo que el agua le da al AoE4 (embudos, mudanza, otra economía) lo dan los ríos con vados, el monte cerrado y la canoa.
- **Las reliquias y lo sagrado como moneda** (`diseno/30`, C1 y D4). El segundo objetivo de mapa sale de la geografía (el cerro, el vado, la veta) y del comercio.
- **La ayuda directa al que va perdiendo.** El autor la rechazó (`proceso/34`); las remontadas tienen que salir de ventanas, contadores y relojes.
- **Copiar cada truco de pueblo del AoE4.** Aldeanos automáticos para todos, curarse comiendo, sagas para todos, convocatorias para todos: le sacan lo propio a cada pueblo (D-003).
- **Sumar capas a un pueblo que ya tiene muchas.** El costo de la complejidad se vio en `ladder-dlc` v66:05. Antes de sumar, mostrar lo que hay (N12).
- **Balancear de a un punto antes de medir la diversidad.** Un pueblo al 50 % con un solo plan no es un éxito.
- **Unidades con nombre de personas reales que se matan para ganar** (N9).
- **Más números en los hitos.** D-038 los hizo edificios con papel; volver a «+10 %» deshace lo ganado.

---

# 5. Hoja de ruta

Torneos **por hito, no por cambio**: cada hito se cierra con un torneo de estilos (90 partidas, como `proceso/69` y `87`) y, si toca la IA normal, el torneo del hito (`tests/torneo.gd --minutes=30 --seeds=4`). Entre medio, mediciones dirigidas (`--con=`, `--civ=`).

## Hito 1 · Medir la diversidad (S) · N1, N8

**Se entrega:** el IDE, los planes ganadores por pueblo, las formas de terminar, edad contra resultado, la tabla de ritmo 1v1 al lado de la del AoE4 y `--terreno=` en el torneo de estilos; relojes grandes y «3/4».
**Resultado medible:** la línea de base publicada, sobre las 90 partidas de `proceso/87` y un torneo por 3 terrenos (llano, río, montaña). Ninguna meta de juego todavía: es la vara.

## Hito 2 · Batalla y defensa (M) · N2, N3, N4

**Resultado medible:**
- hostigador ≤ 60 % y ningún estilo > 65 %;
- «el de más ejército máximo gana» ≤ 80 % (hoy 161 de 180, 89 %);
- «el que mató más aldeanos gana» ≤ 80 % (hoy 158 de 178);
- «gana el de más edad» ≤ 85 % (hoy 48 de 50, 96 %);
- vara de contrajuego del panel ≥ 6 de 10 (hoy 5).

**Estado (2026-12-11, `proceso/103-remontadas`; metas del pedido: de más edad < 80 %, de más ejército < 75 %, remontadas ≥ 30 %, primera escaramuza < 5:00).** El diagnóstico con 315 registros dice que **la edad no gana peleas** (47–56 %) y que **la ventaja del defensor ya decide** (el que ataca una base gana 1–30 %): la bola de nieve era la IA (oleadas por cantidad, sin retirada) y el puntaje acumulado del reloj (C-162). Con la IA que va atrás prudente, el acoso temprano y el punto de reunión (D-041): primera escaramuza 6:25 → **3:44–4:39** (cumple); remontadas **30 %** entre expertos (cumple) y 20 % con la normal; el primero en la III gana 52 % (antes 65 %); de más edad 90–93 % y de más ejército 84–86 % (no cumplen: miden la economía mientras el reloj cuente lo juntado); rush 73 %; guaraníes 1 de 30 con la normal (pendiente urgente); vaivén 16,45. La II se atrasó 27–33 s.

## Hito 3 · Mapas y modos con pregunta (M–L) · N5, N6, N7, N15

**Resultado medible:**
- en al menos 3 de los 5 mapas, el estilo que más gana es distinto;
- ninguna forma de terminar pasa del 45 % (hoy sitios 51–61 %), sin contar la rendición, que desde `proceso/122` es el final normal (ver N1);
- duración, **sin reloj** (`proceso/122`): mediana de 25 a 35 minutos (AoE4: 25–26 en la escalera 1v1, 37 en las partidas profesionales analizadas), rango intercuartil de 15 minutos o más, con partidas que terminan antes del 25 (con el reloj de 30, casi ninguna: 9 de 180 en `proceso/35`), y el tope de 90 en menos del 5 %;
- IDE: +20 % sobre la línea de base del hito 1.

## Hito 4 · Pueblos que se juegan distinto (M–L) · N11, N12, N13, N9 (si C-139), N10

**Resultado medible:**
- cada pueblo con **al menos 3 estilos** que ganan el 40 % o más entre expertos;
- pueblos entre expertos entre 35 y 65 % (hoy 26–80 %);
- reparto de elección de hitos: ninguna opción por debajo del 25 % ni por encima del 75 % (hoy 23–83 %);
- panel ≥ 7,5 de 10 (hoy 6,4) y el jugador nuevo (N) que dice qué hace su pueblo después de una partida, con el contador de N12 a la vista.

**A:** «Si el hito 1 dice que la diversidad ya es buena y lo que falla es otra cosa, cambiamos el orden. Para eso es el hito 1.»

---

# 6. Consultas

En `proceso/CONSULTAS.md`, sección «Mecánicas núcleo y diversidad»:

- **C-139** · Modo «Mando»: ¿se hace, y con qué forma? (N9)
- **C-140** · La convocatoria: ¿para qué pueblo? (N11)
- **C-141** · Mapas por función: ¿qué conjunto, y entra la Riqueza al medio? (N6, N7)
- **C-142** · ¿Se anuncia a todos el cimiento del hito de la IV? (N4)

Y siguen esperando las de la oleada de batalla: **C-128 a C-131** (N2), con la recomendación de este consejo de ir por las opciones por defecto, B2 y B1 juntas.

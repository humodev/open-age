# 103 · Por qué gana siempre el que va adelante (2026-12-10)

> **Pedido:** la queja principal del panel después de `proceso/99`: el de más edad gana 93–99 %, el de más
> ejército 79–84 %, las remontadas son 22–23 %, la primera escaramuza llega a las 6:22 (AoE4: 1:20–4:50) y la II
> a las 6:05–6:20 (AoE4: 4:18–4:40). Diagnosticar con los registros (`--registro`) **por qué** gana el que va
> adelante (bolas de nieve, ventaja del defensor, contadores, saltos de edad, la IA que no se retira ni castiga,
> la presión temprana) y hacer cambios dirigidos de mecánica y de datos, cada uno medido. Metas del hito 2 de
> `docs/diseno/32`: el de más edad < 80 %, el de más ejército < 75 %, remontadas ≥ 30 %, primera escaramuza
> < 5:00, pueblos 40–60 %, ningún estilo > 65 %, vaivén bajo 20; y mirar el Kraal real (77 % entre expertos) y el
> Wat Mahathat (11 %). Equipo de diseño con el panel (**V**, veterano del AoE; **A**, analista de esports) y
> balance. Voces simuladas a partir de estos datos.

## En corto

Dos momentos medidos: **v5** (la IA prudente del que va atrás y el acoso temprano; antes de juntar con `main`) y
**final** (además el punto de reunión, la salida con los sitios del rival, y lo de `main` de `proceso/104` a `112`:
sitios más separados, cambios de Etiopía, Palmares y Tawantinsuyu). Las mismas 90 + 90 partidas de la línea de base.

| | Línea de base | v5 | **Final** | Meta |
|---|---|---|---|---|
| **Remontadas**, expertos | 27 % | 34 % | **30 %** | ≥ 30 % ✔ |
| Remontadas, IA normal | 30 % | 26 % | 20 % | ≥ 30 % ✘ |
| **Primera escaramuza**, expertos · normal | 6:28 · 6:25 | 4:39 · 3:44 | **4:39 · 3:44** | < 5:00 ✔ |
| Gana el de más edad, expertos · normal | 98 % · 91 % | 91 % · 94 % | **93 % · 90 %** | < 80 % ✘ |
| Gana el de más ejército, expertos · normal | 84 % · 80 % | 81 % · 78 % | 84 % · 86 % | < 75 % ✘ |
| El primero en la III gana (expertos) | 65 % (135) | 51 % | **52 %** | — |
| Sitios como final, expertos | 68 % | 52 % | **57 %** | ≤ 45 % (hito 3) |
| Edad II, expertos · normal | 5:16 · 5:49 | 5:43 · 6:31 | 5:43 · 6:22 | AoE4 4:18–4:40 (peor) |
| Pueblos, normal | 33–77 % | 33–63 % | **3–77 %** (guaraníes 1 de 30) | 40–60 % ✘ |
| Pueblos, expertos | 39–73 % | 33–60 % | 27–63 % | 40–60 % ✘ |
| Estilo más alto, expertos | control 70 % | hostigador 73 % | **rush 73 %** (hostigador 60 %) | ≤ 65 % ✘ |
| Llegada de la oleada (p50, normal · experta) | 34 · 56 s | — | **24 · 8 s** | (pedido del autor) |
| Kraal real · Wat Mahathat (gana cuando sale, expertos) | 78 % · 10 % | 61 % · 14 % | 78 % · 10 % | — |
| Vaivén del choque frontal | 16,45 | 16,45 | 16,45 | < 20 ✔ |
| Hash de `test_determinism` | 827098674 | — | **2660807969** | (la IA acosa en los primeros 5 min) |

**Segunda vuelta (§6):** la IA normal deja el acoso y la espera (siguen en la difícil y la experta) y los guaraníes
vuelven de 1 a **7 de 30** (23 %; 33 % en la línea de base). Lo de abajo es la primera vuelta.

**El problema que dejaba la primera vuelta:** los **guaraníes caían a 1 de 30** con la IA normal. Medido por partes (30
partidas de sus cruces, [detalle](experimentos/v8_guaranies_sin_reunion.txt)): sin el punto de reunión ganan 6 de
30 (20 %); en v5, antes de juntar con `main`, 33 %; en la línea de base, 33 %. Las oleadas que llegan juntas y lo
de `main` les pegan a los dos; es lo primero de la etapa siguiente (§4).

**Lo principal no es un número:** el diagnóstico muestra que la edad **no** decide las peleas y que la ventaja del
defensor **ya** es enorme. Lo que hacía la bola de nieve era la IA (oleadas por cantidad, sin mirar ni retirarse) y,
en el torneo de 30 minutos, el **puntaje acumulado** del reloj. Lo primero se arregló a medias; lo segundo va a
consulta (**C-162**).

## 1 · El diagnóstico

Herramienta nueva: [`tools/remontadas.py`](../../tools/remontadas.py) lee los registros y mide los lazos de bola de
nieve. Sobre las 315 partidas de `proceso/99` (después): [salida completa](diagnostico/linea_base.txt).

| Pregunta | IA normal (180) | Expertos (135) | Lectura |
|---|---|---|---|
| **El que ataca una base gana la pelea** | 4–22 % | 1–30 % | La ventaja del defensor (centro que tira, guarnición, torres, campana) **ya decide**: no falta defensa |
| El que va **atrás** ataca la base del líder después del 20 | gana **4 %**, pierde 1065 contra 239 por pelea | gana **1 %**, pierde 1299 contra 223 | **El que va atrás se suicida contra la base del otro**: le regala el valor |
| El que va adelante ataca la base del otro | gana 17–22 % | 19–30 % | También pierde: eso es lo que da las pocas remontadas |
| El que pierde una pelea pierde el 80 % de su tropa o más | 86 % de las veces | 82 % | **Nadie se retira** |
| Gana la pelea el lado de **más edad** | 47 % | 56 % | La edad **no** gana peleas: el salto de poder no es el problema |
| … en menor número | 28 % | 35 % | |
| El primero en la II gana la partida | 49 % | 48 % | La II no decide |
| El primero en la III gana la partida | 73 % | 65 % | La III sí, porque llega con la economía |
| Líder en puntaje al minuto 5 · 10 · 15 · 20 gana | 49 · 68 · 74 · 80 % | 56 · 70 · 76 · 86 % | **La bola de nieve se arma entre el 8 y el 20**, y es económica |
| Remontadas según el final | reloj 32 %, sitios 6 %, conquista 8 % | puntaje 48 %, sitios 20 %, conquista 20 % | Cuando la partida termina por sitios o conquista, gana el de adelante casi siempre |
| Ejército al minuto 3 · 4 · 5 | 1 · 2 · 5 | 0 · 2 · 4 | **No hay presión temprana**: nadie tiene con qué |

**Las causas, en orden:**
1. **La oleada por cantidad.** La IA larga la oleada cuando junta 7 + 4 por oleada (normal; 16 + 6 la experta)
   cada 50–60 s, **sin mirar** qué la espera, y **pelea hasta el último**. El que va atrás tira su ejército contra
   la base del líder y lo pierde entero (1 %); el líder cosecha bajas y sigue juntando. No falta ventaja del
   defensor: falta que la IA la respete.
2. **La economía y el reloj.** El 76–82 % de las partidas de la IA normal terminan al minuto 30 por puntaje, y el
   puntaje es lo **juntado en toda la partida** (`Sim.score`: recursos / 10 + bajas × 6 + edad × 150). El que lleva
   la economía adelante al 15 ya tiene la diferencia hecha: «gana el de más edad» y «el de más ejército» miden lo
   mismo que «el de más economía».
3. **Sin presión temprana.** 1–2 soldados al minuto 4: la IA ahorra todo para la II y el primer soldado sale al
   minuto 5. No hay acoso barato que demore la subida del otro.
4. **No el salto de edad ni los contadores.** El de más edad gana 47–56 % de las peleas; el de menos tropa, 28–32 %.

**V:** «Lo que veíamos en las partidas: oleadas de doce que se van a morir al pie del centro rival, una detrás de
otra. Eso no es agresión, es donación.»

**A:** «Y el dato que nadie esperaba: la edad no gana peleas. Gana partidas porque llega con la economía.»

## 2 · Los cambios, cada uno medido

Cada variante se jugó con **las mismas 90 partidas** de la IA normal (`tests/torneo.gd --seeds=2`, tres mapas) y
se comparó con las mismas partidas de la línea de base. Resúmenes en [`experimentos/`](experimentos/).

| Variante (normal, 90) | Remontadas | Más ejército | Más edad | II | 1.ª escaramuza | Lo que enseñó |
|---|---|---|---|---|---|---|
| Línea de base | 30 % | 80 % | 91 % | 5:49 | 6:25 | — |
| v1: espera, retirada y acoso, para todos | 20 % | 79 % | 95 % | **7:09** | 3:44 | La II se atrasa 80 s |
| v2: espera contra todo el ejército rival, retirada antes | 20 % | 75 % | 90 % | 6:56 | 3:44 | La espera casi no salta: la defensa estaba mal contada |
| v3: espera **solo el que va atrás** | 19 % | 81 % | 93 % | 6:30 | 3:44 | Etiopía reponía la tropa del acoso con lo de la II (subía a las 11:23) |
| v4: v3 **sin acoso** | 20 % | 76 % | 94 % | 5:49 | 6:23 | El acoso **no** es lo que baja las remontadas: es la retirada |
| **v5: retirada también solo el que va atrás** | **26 %** | 78 % | 94 % | 6:31 | **3:44** | |
| **Final:** v5 + punto de reunión + sale con 2 sitios rivales + `main` (`proceso/104`–`112`) | 20 % | 86 % | 90 % | 6:22 | 3:44 | Guaraníes 1 de 30 (§4) |

**El hallazgo de las variantes:** con la retirada para los dos, el que iba adelante dejaba de estrellarse contra la
base del otro, y **esas** derrotas eran las remontadas. La IA lista para los dos hace el juego **más** previsible.
Por eso la prudencia (esperar y retirarse) es del que va atrás, que es lo que hace un humano que va perdiendo.

### Lo que quedó

| Qué (dónde) | Cómo | Causa medida |
|---|---|---|
| **La oleada con juicio** (`sim_ai.gd → _wave_worth`; `reglas.json → ia_oleada`; dificultades normal, difícil y experta con `oleada_con_juicio`) | Si su puntaje es menos que el del rival (`solo_atras_pct` 100), antes de salir compara la vida de la oleada con la defensa del blanco: militares a 10 casillas, **120 de vida por cada flecha** de los edificios que tiran (las de la guarnición incluidas) y el **resto del ejército rival** (vuelve a defender). Sale si la iguala (`ventaja_pct` 100) o con 60 soldados (`sale_igual_con`) | El que va atrás ganaba el 1–4 % de las peleas en la base del líder |
| **La oleada frenada hostiga** (`_military`) | Si la oleada no sale, por 60 s hace incursiones de 5 cada 45 s a aldeanos y depósitos a **8 casillas o más** de un centro rival (`incursion_*`, `presa_lejos`); los estilos con `incursiones: no` (boom, castillo, tortuga) no | El control del mapa arriesgado del que va atrás, en lugar de la oleada perdida |
| **La retirada** (`_wave_retreat`; `ia_oleada.retirada`) | Cada 2 s, si la oleada del que va atrás perdió 20 % de su vida y la propia cerca es menos del 80 % de la defensa (militares y flechas), vuelve a juntarse (marcha, no ataque) | El que perdía una pelea perdía el 80 % o más en el 82–86 % |
| **El acoso temprano** (`_early_harass`; `reglas.json → ia_acoso_temprano`; dificultades con `acoso_temprano`, apagado en boom, castillo y tortuga) | Entre 3:00 y 8:00, cada 30 s, con 2 militares ociosos o más, los 3 más rápidos van al aldeano rival más cercano que trabaje a 7 casillas o más de un centro. En la I, el ejército mínimo mientras ahorra es 3 **hasta el primer acoso** (sale antes que lo del hito; después no se repone) | 1–2 soldados al minuto 4; primera escaramuza a las 6:22 |
| **El acoso no rompe el ahorro** (`_production`) | Con el acoso temprano, la IA atacada no gasta lo del hito en tropa si su tropa alcanza contra los enemigos a 10 casillas de la amenaza (`ahorro_si_alcanza_pct` 100) | Con el acoso, la atacada gastaba lo de la II en tropa |
| **Sale igual si el rival junta sitios** (`ia_oleada.sale_si_rival_tiene_sitios` 2) | Con 2 sitios o más del rival, la oleada del que va atrás no espera | Con la espera, el hostigador ganaba **73 %** sentado en los sitios; sin la espera de la experta, 63 % (30 partidas dirigidas, [detalle](experimentos/v6_hostigador_sin_juicio_experta.txt)) |
| **Punto de reunión** (`_attack`, `_stage_step`, `_launch`; `reglas.json → ia_escala`; **todas las dificultades, también la fácil**) | La oleada va primero a 14 casillas del blanco, del lado propio (fuera de la vista de los edificios), y sale cuando llegó el 80 % de los vivos (a 5 casillas) o a los 40 s; mientras se junta no hace otra cosa. La marcha ya era en grupo al paso del más lento y con bandas (línea adelante, distancia atrás, montados en las alas: `Sim.groups`, `proceso/21`) | Observación del autor: «llegan y pelean de a uno». Medido con `tools/llegada_oleadas.gd` (abajo) |
| **Kraal real** (`ayutthaya.json`) | el elefante domado cada 100 → **120 s** | Ganaba el 77 % entre expertos cuando salía (`proceso/99`) |
| **Wat Mahathat** (`ayutthaya.json`) | aura de los arrozales 14 → **16 casillas** y 30 → **40 %** | Ganaba el 10–11 % entre expertos cuando salía |
| `tests/torneo.gd --hilos=K` | K partidas a la vez en un proceso (como `tools/torneo_estilos.gd`), y suelta cada partida (`proceso/104`) | Un solo torneo a la vez, con 4 hilos |
| El registro anota `oleadas_frenadas` y `retiradas` por jugador (`tools/diversidad.gd`) | | Para ver si la IA nueva actúa |

Nada de esto es ayuda al que va perdiendo (regla de `diseno/32`): ninguna regla del juego cambia según el puntaje;
es **la IA** la que decide distinto, como un jugador que mira la pestaña del puntaje (F6) y no se tira contra una
base más fuerte. Ningún pueblo cambia lo que es; los dos cambios de Ayutthaya son números de sus hitos.

**La llegada de las oleadas** ([`tools/llegada_oleadas.gd`](../../tools/llegada_oleadas.gd), 6 partidas de 20
minutos por fila, las mismas con y sin punto de reunión; [salida](experimentos/llegada_oleadas.txt)). Dispersión:
segundos entre el primero y el p90 de la oleada que entra en pelea. Las expertas de antes **no** se juntaban: su
dispersión era la peor (56 s), porque son las de oleadas más grandes.

| Dificultad | Dispersión, mediana · p75 (antes → después) | Minuto siguiente: muertos rivales / de la oleada (antes → después) |
|---|---|---|
| Fácil | 10 · 24 s → **0 · 3 s** | 311 / 259 → 236 / 174 (1,20 → **1,36**) |
| Normal | 34 · 51 s → **24 · 35 s** | 256 / 263 → 246 / 265 (0,97 → 0,93) |
| Experta | 56 · 68 s → **8 · 36 s** | 153 / 127 → 154 / 149 (1,20 → 1,03) |

Llegan juntas, pero **el cambio de bajas no mejora** en la normal y la experta: juntarse no alcanza si al llegar
cada uno pelea por su cuenta. Lo que falta es la micro (lista al final de §4).

![El acoso temprano: mapuches con 4 soldados contra 0 a las 3:45](img/acoso-345.jpg)

*IA contra IA en Pampa (semilla 1011), con la capa del observador: a las 3:45 los mapuches ya tienen 4 soldados
afuera (antes, 0 hasta el minuto 5).*

## 3 · Después: los dos torneos

**IA normal** (90 partidas, 30 min, Pampa, Cerro y Vados; [v5](experimentos/v5_normal.txt) ·
[final](experimentos/v7_normal.txt) · [diagnóstico final](diagnostico/despues_normal.txt)):

| Métrica | Antes | v5 | **Final** |
|---|---|---|---|
| Gana el de más ejército · el de más edad | 80 % · 91 % | 78 % · 94 % | 86 % · 90 % |
| Gana el que mató más aldeanos · el de más sitios | 83 % · 82 % | 81 % · 78 % | 84 % · 81 % |
| Remontadas | 30 % | 26 % | 20 % |
| Primera escaramuza · primera pelea grande · la que decide | 6:25 · 11:30 · 21:53 | 3:44 · 13:06 · 21:17 | **3:44** · 12:23 · 20:40 |
| Edad II · III · IV | 5:49 · 16:49 · 24:47 | 6:31 · 16:25 · 24:09 | 6:22 · 16:15 · 24:25 |
| Finales (reloj · conquista · sitios) | 73 · 7 · 10 | 75 · 9 · 6 | 65 · **16** · 7 |
| El que ataca la base del líder después del 20 gana | 4 % (1065 contra 239) | 5 % | 2 % (779 contra 106) |
| Oleadas frenadas · retiradas por jugador | — | 1,3 · 0,5 | 0,5 · 0,7 |
| Ayutthaya · Etiopía · guaraníes · mapuches · Palmares · Tawantinsuyu | 50 · 43 · 33 · 60 · 37 · 77 % | 47 · 63 · 33 · 50 · 47 · 60 % | 37 · **70** · **3** · 53 · 60 · **77** % |

**Expertos** (90 partidas, 45 min, `--por=2`, los tres mapas; [v5](experimentos/v5_expertos.txt) ·
[final](experimentos/v7_expertos.txt) · [diagnóstico final](diagnostico/despues_expertos.txt)):

| Métrica | Antes | v5 | **Final** |
|---|---|---|---|
| Gana el de más ejército · el de más edad | 84 % · 98 % | 81 % · 91 % | 84 % · 93 % |
| Gana el que mató más aldeanos · el de más sitios | 87 % · 90 % | 89 % · 88 % | 93 % · 93 % |
| **Remontadas** | 27 % | 34 % | **30 %** |
| El primero en la III gana la partida | (65 % en las 135) | 51 % | **52 %** |
| Líder en puntaje al 15 · al 20 gana | (76 · 86 % en las 135) | 70 · 72 % | 77 · 77 % |
| Primera escaramuza · primera pelea grande · la que decide | 6:28 · 16:19 · 27:30 | 4:39 · 16:36 · 26:31 | **4:39** · 16:15 · 26:25 |
| Edad II · III · IV | 5:16 · 15:39 · 24:33 | 5:43 · 15:32 · 24:47 | 5:43 · 15:32 · 24:38 |
| Finales (sitios · reloj · conquista) | 68 · 20 · 12 % | 52 · 32 · 13 % | 57 · 23 · 17 % |
| IDE por plan | 0,81 | 0,82 | 0,81 |

| Estilo (30 partidas) | Antes | v5 | **Final** |
|---|---|---|---|
| Rush | 57 % | 47 % | **73 %** |
| Hostigador | 53 % | 73 % | **60 %** |
| Control | 70 % | 47 % | 47 % |
| Tortuga | 43 % | 60 % | 43 % |
| Castillo rápido | 40 % | 33 % | 40 % |
| Boom | 37 % | 40 % | 37 % |

| Pueblo (expertos) | Antes | v5 | **Final** |
|---|---|---|---|
| Ayutthaya (57) | 53 % | 44 % | 53 % |
| Etiopía (60) | 40 % | 58 % | 63 % |
| Guaraníes (18) | 39 % | 33 % | 33 % |
| Mapuches (18) | 67 % | 50 % | 44 % |
| Palmares (15) | 73 % | 60 % | 27 % |
| Tawantinsuyu (12) | 50 % | 50 % | 33 % |

| Hito (gana cuando sale) | Expertos: antes · v5 · final | Normal: antes · v5 · final |
|---|---|---|
| Kraal real | 78 · 61 · 78 % (36) | 67 · 33 · 25 % (12) |
| Wat Mahathat | 10 · 14 · 10 % (21) | 39 · 56 · 44 % (18) |

Con 12–36 partidas por hito, el Kraal y el Wat se mueven dentro del ruido entre expertos; con la normal, el Wat
pasa a ganar más que el Kraal. Los cambios quedan (la causa de `proceso/99` era medida); se miran en el próximo
torneo grande.

## 4 · Lo que no cerró

- **Guaraníes 1 de 30 con la IA normal** (el problema mayor que deja la etapa). Por partes: el punto de reunión
  les saca 17 puntos (6 de 30 sin él) y la fusión con `main` otros 13 (33 % en v5). Viven de la economía temprana
  y de la emboscada en el monte: contra oleadas que llegan juntas y el acoso del minuto 3, su IA no tiene
  respuesta. Lo siguiente es de IA, no de números: que la IA guaraní defienda en el monte (emboscada, trampas)
  y no salga a pelear al llano; medir con `tests/torneo.gd --civ=guaranies --hilos=4`.
- **Rush 73 % entre expertos:** su oleada de la edad I ahora llega junta. Hay que probar el punto de reunión solo
  desde la II, o que el acoso de la I sea el único golpe del rush antes de subir.
- **Gana el de más edad (90–93 %) y el de más ejército (84–86 %).** Miden la economía: el 65–75 % de las partidas
  normales terminan por el **puntaje acumulado** del reloj, que no se da vuelta matando lo que el otro ya juntó.
  **C-162** pregunta si el puntaje del tiempo límite debería medir lo que hay en pie.
- **La II se atrasó** 27–33 s (5:16 → 5:43 entre expertos, 5:49 → 6:22 con la normal): la tropa del acoso cuesta y
  la campana mete a la gente al centro. La primera escaramuza ya está en el rango del AoE4; la II se aleja (C-143).
- **Etiopía 63–70 %** (sus jinetes llegan primero al acoso) y Tawantinsuyu 77 % con la normal.
- **Remontadas con la normal: 20 %.** Entre expertos cruzan la meta (30 %), pero con la normal, que termina por
  reloj, bajan: es el puntaje acumulado (C-162).
- **Caminos del Qhapaq Ñan** (de la revisión de `proceso/111`): la IA inca los pone, pero casi nadie camina por
  ellos, nadie los repara y el rival nunca los corta. No entró en esta etapa: (1) que la oleada inca marche por
  el camino cuando existe (el grupo ya sigue un A*; darle al camino el peso que tiene en la grilla), (2) aldeanos
  que reparan tramos dañados como cualquier edificio, (3) que la IA rival tenga «cortar el camino» como blanco de
  incursión (la consulta C-144 de `main` decide si el camino acelera también al enemigo).
- `tools/primera_victoria.gd` contra la fácil: **gana 4 de 4** partidas terminadas; la quinta semilla corta por un
  error de la herramienta (`vnow[6]` con menos de 7 aldeanos; [salida](pruebas/primera_victoria_facil.txt)).
- El autotest con ventana pasa, pero `autotest_fluidez2.gd:120` tira un error de script (anterior a esta etapa:
  la casa de los mapuches viene como diccionario en `construye`).

**Lo que queda del pedido del autor sobre el control del ejército** (oleadas juntas y micro; la fácil también,
más fácil por otras palancas). Hecho: el punto de reunión para todas las dificultades y la marcha en grupo (ya
estaba). Pendiente, en este orden, cada una con su medición (`tools/llegada_oleadas.gd` y el cambio de bajas a
igual valor de ejército):
1. **Refuerzos al grupo:** la tropa nueva va al punto de reunión o a la oleada en marcha, no a la pelea de a uno.
2. **Fuego concentrado:** la distancia elige al herido o al más caro a su alcance (hoy cada uno el más cercano).
3. **Kiting:** la distancia retrocede cuando el cuerpo a cuerpo llega a la mitad de su alcance (en enteros, por
   la tabla de 16 rumbos de `Sim.groups`).
4. **Lanceros adelante contra montados:** la banda de línea ya va adelante en la marcha; falta que se ponga
   delante de la caballería rival al chocar.
5. **Sacar al muy herido** (menos de 25 % de vida) hacia atrás del grupo.
6. **Asedio protegido** detrás de la línea y solo contra edificios (hoy el ariete ya tiene `solo_edificios`).
7. **Retirada al punto de reunión** en lugar del punto propio, y para todos cuando la pelea se pierde por
   mucho (hoy solo el que va atrás, D-041; probar un umbral mayor para el líder sin perder las remontadas).
8. **La fácil, más fácil por otras palancas:** hoy ya tiene economía y tope de ejército menores, reacción lenta
   y ataques tardíos (`dificultades.facil`); con el punto de reunión su cambio de bajas subió de 1,20 a 1,36,
   así que hay que medir `tools/primera_victoria.gd` (el principiante tiene que seguir ganando).

## 5 · La revisión del panel

**A (analista):** «Por primera vez una etapa ataca la causa y no el síntoma. Entre expertos las remontadas llegan
a la meta (27 → 30 %; 34 % en v5) y el primero en la III gana la mitad (65 → 52 %): la III dejó de decidir sola.
Con la normal no se mueven porque el reloj decide por lo juntado en 30 minutos: eso es C-162, no la IA.»

**V (veterano):** «Lo que más me gusta es el hallazgo de la v4: la IA "lista" para los dos hacía todo más
previsible, porque las remontadas salían de los errores del líder. Es el AoE4: el que va adelante se pasa de
confiado y lo castigan en casa. Y el acoso al 3:44 se siente como una partida, aunque la II tarde un poco más.»

**V:** «Que lleguen juntos era lo que pedía el autor y se ve: de 56 a 8 segundos con la experta. Pero juntarse no
es ganar: el cambio de bajas no mejora hasta que haya micro (la lista de §4). Y el rush de la I, que ahora llega
entero, pasa a 73 %.»

**A:** «Los guaraníes en 1 de 30 no pueden quedar así. No es un número: es una IA que sale al llano contra oleadas
que ya no llegan de a una.»

**Vara competitiva** (de 0 a 10, como `proceso/99`):

| Área | `proceso/99` | **Ahora** | Por qué |
|---|---|---|---|
| Diversidad de estrategias | 8 | 8 | IDE 0,77–0,81 |
| Contadores y contrajuego | 6 | 6 | La oleada del que va atrás ya no se regala; el rush vuelve a 73 % |
| Información y scouting | 6 | 6 | — |
| Control del mapa | 7 | 7 | Sitios 68 → 57 % de los finales entre expertos; el que va atrás hostiga |
| Techo de habilidad | 6 | 6 | Llegan juntos, sin micro todavía |
| Ritmo y decisiones | 6 | **7** | Primera escaramuza 6:25 → 3:44–4:39 (dentro del AoE4); la II, 27–33 s más tarde |
| Asimetría | 7 | **6** | Guaraníes 3 % con la normal; Etiopía 63–70 % |
| Varianza | 7 | 7 | Remontadas 30 % entre expertos, 20 % con la normal |
| **Promedio** | **6,6** | **6,6** | |

**Pilares de `diseno/32`:** P6 (tempo) 2 → **3** (contacto a tiempo; la III ya no decide sola entre expertos); P7
(defensa) 3 → 3 (ya estaba: faltaba que la IA la respete); P8 (remontadas) 2 → 2 (30 % entre expertos, 20 % con la
normal); P4 (pueblos) 4 → **3** (guaraníes). Promedio 2,8 → 2,8.

**Metas del pedido** (hito 2 de `diseno/32`): primera escaramuza < 5:00 **sí**; remontadas ≥ 30 % **sí entre
expertos** (30 %), no con la normal (20 %); el de más edad < 80 % no (90–93 %); el de más ejército < 75 % no
(84–86 %); pueblos 40–60 % no (3–77 %); ningún estilo > 65 % no (rush 73 %); vaivén bajo 20 **sí** (16,45).

## 6 · La caída guaraní (segunda vuelta, 2026-12-11)

El coordinador no junta la etapa con los guaraníes en 1 de 30. Todo medido con sus 30 cruces de la IA normal
(`tests/torneo.gd --civ=guaranies --hilos=4`, tres mapas, ya con `main` de `proceso/104` a `116`);
[detalle](experimentos/guaranies_por_partes.txt). En la línea de base, **esas mismas 30 partidas ya daban 10 de 30
(33 %)**.

| Variante (guaraníes, 30) | Gana | Su tropa al 10 · la del rival | Aldeanos que le matan |
|---|---|---|---|
| Final de la primera vuelta (todo prendido) | 1 | 6 · 14 | 8,5 |
| Sin punto de reunión | 6 | 7 · 13 | 6 |
| Punto de reunión **en el borde del monte** (sigilo) y la IA rival **no ve al aldeano oculto** | 8 | 6,5 · 13 | 8,5 |
| … y sin el acoso temprano guaraní | 4 | 6,5 · 12 | 7 |
| … y gasta en tropa aunque ahorre | 4 | 8 · 13 | 6,5 |
| … sin acoso de nadie con la normal | 7 | 8 · 12 | 9,5 |
| … sin la espera de nadie con la normal | 6 | 6,5 · 12 | 6,5 |
| … con la campana en sus almacenes | 4 | 5 · 13 | 6,5 |
| … la IA guaraní sin nada de la etapa (solo los rivales) | 3 | 7 · 12 | 8 |
| **Todo apagado** (acoso, espera y punto de reunión) | **10** | **12 · 11** | **2** |

**La causa:** no es el sigilo roto ni la economía del kokue esperando, ni el tiempo de espera: es **la presión de
los rivales**, sumada. Cada mecánica sola le saca 2 a 4 partidas (dentro del ruido de 30); juntas, los rivales
llegan al minuto 10 con el doble de tropa y le matan 6–9 aldeanos en lugar de 2, porque su gente trabaja lejos del
centro, en las rozas del monte. Lo que hace la IA guaraní cambia poco (apagarle todo a ella sola: 3 de 30).

**Lo que quedó** (torneo de 90, [comparación](experimentos/v10_normal_final.txt)):
- **La normal sin acoso temprano ni espera** (`dificultades.normal`: `acoso_temprano` y `oleada_con_juicio` en
  false); siguen en la difícil y la experta, donde dieron las remontadas (30 %) y la primera escaramuza a las 4:39.
  El punto de reunión sigue en todas (pedido del autor).
- **El monte como punto de reunión** para quien tiene sigilo (`ia_escala.monte_radio` 6) y **nadie elige de presa al
  aldeano oculto** que no ve (acoso e incursiones: `SimMods.detected_by`). Es lo que da el sigilo a la IA rival.
- **El acoso vuelve** (código `_harass_step` con `ia_acoso_temprano.dura_ticks`; sin el número en los datos no
  actúa: queda para medirlo en la difícil).

| IA normal, 90 partidas | Línea de base | Final de la primera vuelta | **Final** |
|---|---|---|---|
| Guaraníes | 33 % | 3 % | **23 %** |
| Ayutthaya · Etiopía · mapuches · Palmares · Tawantinsuyu | 50 · 43 · 60 · 37 · 77 % | 37 · 70 · 53 · 60 · 77 % | 37 · 50 · 53 · 60 · **77** % |
| Remontadas · de más ejército · de más edad | 30 · 80 · 91 % | 20 · 86 · 90 % | 19 · 85 · 94 % |
| Primera escaramuza · Edad II | 6:25 · 5:49 | 3:44 · 6:22 | 6:29 · 5:42 |

**Qué viene de esta etapa:** con la normal ya no quedan el acoso ni la espera; lo que sigue de la etapa es el punto
de reunión, que entre los 30 cruces guaraníes cuesta unas 3 partidas (todo apagado 10, sin punto de reunión 6,
con todo 8 en la mejor variante). **No viene de esta etapa:** Tawantinsuyu 77 % (77 % en la línea de base) y los
guaraníes por debajo del 35 % (33 % en la línea de base, en las mismas 30 partidas). Ayutthaya 37 % (50 % antes):
se mueve en el ruido de 30 partidas y el Kraal más lento la toca.

**Lo que sigue (no cerró):** guaraníes en 23 % (meta 35–65 %) y Tawantinsuyu en 77 %. Para los guaraníes, lo que
pide la causa medida es una economía que se defiende en el monte (rozas más cerca del centro o del almacén con
torre de vigía, la campana que llama a los honderos al monte), no un número de ataque. La primera escaramuza con la
normal vuelve a 6:29: el acoso temprano sigue en la difícil y la experta (4:39).

## Pruebas

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | **OK**, hash **827098674** al final (la normal ya no acosa; con el acoso en la normal era 2660807969) ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 200 unidades, 600 ticks: **4,93 ms** por tick, peor 59,4 (presupuesto 100) ([salida](pruebas/bench.txt)) |
| `tests/civ_smoke.gd`, `tests/campaign_smoke.gd` | sin errores ([civ](pruebas/civ_smoke.txt), [campañas](pruebas/campaign_smoke.txt)) |
| `tests/arte_guerra.gd` | **OK** |
| `tests/tutorial_letra.gd`, modos letra e indefenso | **OK** y **OK** |
| `tests/salud_ia.gd` (después de juntar con `main`) | Avisos: Palmares sin mercado (el de siempre) y **Ayutthaya sube a la II a las 12:09** en esta semilla (en `proceso/99`, 9:34; antes de juntar, 8:19) con 7 de ejército; las otras cuatro OK ([salida](pruebas/salud_ia.txt)) |
| `tests/guardado.gd` | **GUARDADO: OK** (repetida al final) |
| `tests/movimiento_qol.gd --estricto` | **MOVIMIENTO: OK**, vaivén del choque frontal **16,45** |
| Autotest con ventana, `--civ=mapuches --terreno=cerro` | **AUTOTEST: OK** a la primera ([salida](pruebas/autotest_mapuches_cerro.txt)) |
| Torneos | arriba; uno a la vez, 4 hilos, con tope de 4 GB |

## Tropiezos

- **La espera contaba mal la defensa:** solo los militares junto al blanco. La oleada salía igual (0,8 frenadas por
  partida) y el defensor seguía ganando el 82 %: el ejército rival vuelve a su base. Con el resto del ejército
  rival en la cuenta, salta.
- **La II se atrasaba 80 s y no era el acoso:** era Etiopía reponiendo la tropa del acoso con lo que juntaba para la
  II (11:23 en una semilla). Con una partida mirada por dentro cada 30 s se vio; el grupito se junta una sola vez.
- **La IA lista para los dos bajó las remontadas** (30 → 20 %, tres variantes seguidas). Hizo falta la v4 (sin
  acoso) para ver que no era el acoso sino la retirada del líder.
- Los datos se leen en cada partida: no se tocó `data/` con un torneo corriendo; entre variante y variante, se
  esperó al final.
- La fusión con `main` (`proceso/104`) trabó por tres `.uid` sin seguimiento que `main` ya tenía.

## Archivos

- `src/sim/sim_ai.gd`: `_wave_cfg`, `_defense_at`, `_wave_worth`, `_wave_retreat`, `_early_harass`,
  `_early_troop_short`, `_early_troop_wanted`, `_attack_target` (sacado de `_attack`), el ahorro en `_production`
  y las incursiones de la oleada frenada en `_military`.
- `data/reglas.json` (`ia_oleada`, `ia_acoso_temprano`, `oleada_con_juicio` y `acoso_temprano` en normal, difícil
  y experta), `data/estilos_ia.json` (boom, castillo y tortuga sin acoso), `data/civs/ayutthaya.json` (Kraal, Wat).
- `tests/torneo.gd` (`--hilos`, suelta cada partida, oleadas en la línea), `tools/diversidad.gd` (frenadas y
  retiradas en el registro), `tools/remontadas.py` (nuevo).
- `docs/04-decisiones.md` (D-041), `proceso/CONSULTAS.md` (C-162), `docs/diseno/32` (estado del hito 2),
  `docs/09-estado.md`, `proceso/README.md`.
- `tools/llegada_oleadas.gd` (nuevo): la llegada de las oleadas con y sin punto de reunión.
- Esta carpeta: `diagnostico/`, `experimentos/`, `pruebas/`, `img/`, `registros/` (los dos torneos finales).

## Commits

- Proceso 103 (en curso): oleada con juicio, retirada, acoso temprano y torneo con hilos.
- Proceso 103 (en curso): punto de reunión, sale si el rival junta sitios, documentación y torneo final de expertos.
- Merge main en la etapa 103 (la consulta del reloj pasa a C-162).
- Proceso 103: remontadas (diagnóstico, IA prudente del que va atrás, acoso temprano, punto de reunión, Kraal y Wat).
- Merge main en la etapa 103 (D-041 y C-161 → C-162).
- Proceso 103: guaraníes (bosque como punto de reunión, sin ver al oculto, acoso que vuelve), la normal sin acoso ni espera.

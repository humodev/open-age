# 04 — Registro de decisiones

Las decisiones cerradas no se reabren sin una entrada "Propuesta" aprobada. Formato: identificador, fecha, decisión, motivo.

## Cerradas

| ID | Fecha | Decisión | Motivo |
|---|---|---|---|
| D-001 | 2026-11-10 | La referencia de calidad, interfaz y experiencia es Age of Empires IV, no el II | Decisión del autor |
| D-002 | 2026-11-10 | El juego cubre c. 1400–1800 | Final de partida más rico: caballo, pólvora, resistencia y rebelión |
| D-003 | 2026-11-10 | Asimetría radical: cada civilización tiene orden de construcción y forma de jugar muy distintos | Decisión del autor; es lo que distingue al AoE4 del AoE2 |
| D-004 | 2026-11-10 | Lo desarrolla una sola persona con agentes de IA; la documentación es modular y vive en el repositorio | Los agentes trabajan mejor con archivos cortos y una sola fuente de verdad |
| D-005 | 2026-11-10 | Proyecto con conciencia militante y meta comercial eventual | Decisión del autor |
| D-006 | 2026-11-10 | Cuatro recursos comunes: alimento, madera, piedra, riqueza | Capa común aprendible; "riqueza" evita asumir oro y moneda |
| D-007 | 2026-11-10 | Triángulo de contadores por función: choque, distancia, línea | Permite civilizaciones sin caballería sin romper el balance |
| D-008 | 2026-11-10 | Los números de balance viven en archivos de datos, no en documentos | Evita que diseño y juego se desincronicen |
| D-009 | 2026-11-10 | Cada civilización admite varias aperturas y órdenes de construcción viables, descubribles por la comunidad; el diseño no prescribe un orden | Decisión del autor; así funciona la escena de AoE4 |
| D-010 | 2026-11-10 | El motor es Godot | Decisión del autor; proyecto en archivos de texto, apto para agentes |
| D-011 | 2026-11-10 | Las cuatro civilizaciones iniciales son Tawantinsuyu, mapuches, guaraníes y Etiopía | Decisión del autor: priorizar a América Latina, que casi nunca está representada |
| D-012 | 2026-11-13 | Simulación determinista separada de la presentación, en GDScript y con estado solo en enteros (era P-001) | Delegada por el autor |
| D-013 | 2026-11-13 | Tick de 100 ms con interpolación visual (era P-002) | Delegada por el autor |
| D-014 | 2026-11-13 | Datos de balance en JSON con unidades enteras (era P-003) | Delegada por el autor |
| D-015 | 2026-11-13 | Estética de maqueta hasta definir el arte final; el arte final es estilizado y procedural, con audio libre (era P-004) | Delegada por el autor; "llevarlo hasta elegir arte" |
| D-016 | 2026-11-13 | La IA corre dentro de la simulación y emite comandos (era P-005) | Delegada por el autor |
| D-017 | 2026-11-13 | Rendimiento decreciente de construcción en la capa común; una civilización puede invertirlo con su módulo (potirõ guaraní) (era P-006, cierra A-008) | Delegada; resuelve la contradicción con `investigacion/guaranies.md` |
| D-018 | 2026-11-13 | Las potencias coloniales y otros rivales históricos son facciones solo de IA y de campaña, bajo la clave `invasores` (cierra A-003) | Delegada; alcance y tono |
| D-019 | 2026-11-13 | Los guaraníes tienen la bifurcación misión o monte, acotada a las dos opciones del avance a la edad III (cierra A-004) | Recomendación de `investigacion/guaranies.md` |
| D-020 | 2026-11-13 | Sin combate naval; las canoas son transporte fluvial rápido (cierra A-006) | Alcance de una persona |
| D-021 | 2026-11-13 | Impacto inmediato de proyectiles (cierra A-007). Desde D-031, salvo el asedio de área contra tropa | Determinismo y rendimiento |
| D-022 | 2026-11-13 | Los andenes son la fuente de alimento inca, no su ranura económica (cierra A-010) | Coincide la ficha con la investigación |
| D-023 | 2026-11-13 | Los lof mapuches cuentan como centros y el rewe como hito; quien se queda sin hitos ve revelados sus centros al rival (cierra A-011) | Propuesta de `investigacion/mapuches.md` |
| D-024 | 2026-11-13 | Reparar es gratis (cierra A-012). **Reemplazada por D-032** | Favorece la defensa económica pedida por el autor |
| D-025 | 2026-11-13 | Se corrigen `03` y las fichas según las fuentes en las 15 contradicciones de `investigacion/README.md`, salvo donde la jugabilidad lo impida (queda anotado en la ficha) | Delegada; pilar 3 |
| D-026 | 2026-11-13 | Se suman dos civilizaciones: Quilombo dos Palmares (Brasil) y Reino de Ayutthaya (Siam) | Pedido del autor: una de Brasil o Amazonía y otra, probablemente de Asia |
| D-027 | 2026-11-13 | El mapa tiene relieve (alturas) y agua (ríos), porque varias mecánicas dependen de ellos (andenes, altura etíope, ríos guaraníes y siameses) | Necesario para la asimetría |
| D-029 | 2026-11-13 | El juego se llama **Raíces** (cierra A-005) | Respuesta del autor a C-01 |
| D-030 | 2026-11-13 | Se usa Meshy para arte generado, gastando lo necesario de forma eficiente (los créditos se renuevan cada mes) | Respuesta del autor a C-05 |
| D-028 | 2026-11-13 | Cada civilización tiene una campaña de 4 misiones, narrada desde adentro | Pedido del autor |
| D-031 | 2026-11-19 | El asedio de área (`area_borde_pct`) tira contra la tropa al **punto** donde está el blanco y pega ahí al llegar, `reglas.asedio_area.vuelo_ticks` (8) ticks después: entero, determinista y esquivable. Contra edificios y para todo lo demás sigue D-021. Se suma la orden de **atacar el suelo** (`suelo`, tecla R), que usa también la IA (`ia_asedio.suelo`) | Aprobado por el autor (2026-11-19, ronda 8 · 04, propuesta 6); `proceso/34-hacia-esport/01a-cambios-competitivos.md` |
| D-032 | 2026-11-26 | Reparar un edificio cuesta el 50 % de su costo, en proporción a la vida reparada (`reglas.reparacion_costo_pct`); el asedio reparado en el campo sigue gratis. Reemplaza a D-024 | Respuesta del autor a C-100 (como AoE4); `proceso/53-respuestas-mecanicas` |
| D-033 | 2026-11-28 | Tamaños de los edificios como AoE4: centro 4×4; casa, granja, almacenes y torre 2×2; cuartel, campo de tiro, establo y taller 3×3; lo grande (hitos, fortaleza, mercado, monasterio, iglesia) 4×4. La gente mide 0,625 casillas (era 0,75) y los altos mínimos salen de los del AoE4 en aldeanos. Cámara con lente abierta y cerca. Excepciones a propósito: el lof mapuche (centro chico) y el mocambo de Palmares en 3×3 y la maravilla en 6×6 (C-109 a, C-110 a). La casa del arco guaraní pasó a 3×3 y el mercado neutral a 4×4 (C-111 b, C-112 b, `proceso/69`) | Pedido del autor (2026-11-28), medido en capturas del AoE4; `proceso/59-tamanos-y-referencia-aoe4` |
| D-034 | 2026-11-29 | Como en AoE4, **solo las unidades religiosas toman los sitios sagrados** (`reglas.sitios.captura_solo_religiosos`); cualquier unidad de otro equipo junto al sitio frena la toma. Cada pueblo tiene una unidad que no pelea ni cura (`unidades.guia`, desde la II); sus nombres esperan la consulta a cada comunidad (Q-29, C-124) | Respuesta del autor a C-119; `proceso/69-diseno-competitivo` |
| D-035 | 2026-11-29 | Regla del ×2, más estricta: lo que compra la IV no da más de ×1,45 del poder de la III (`tools/modelo_progreso.py`, tabla 2) y ninguna línea pasa de ×2 sus comunes en la IV. La IV cuesta y tarda más (`edades.json`) y los élite y la herrería III suman la mitad | Respuesta del autor a C-117; `proceso/69-diseno-competitivo` |
| D-036 | 2026-12-08 | Mapuches por el **camino mongol**: la ruka (su casa) recibe todos los recursos, como el ger del AoE4, y sigue dando población; cuesta más que la casa común. El lof deja de ser el almacén para expandirse: es un centro chico (gente, población, territorio), más caro y con alimento en el costo; sigue subiendo `costo_sube_pct` por lof. La IA levanta rukas junto a los recursos lejanos. Reemplaza a C-26 a | Cambio del autor a C-26 (2026-12-08); `proceso/85-mapuches-ruka-deposito` |
| D-037 | 2026-12-08 | Defensa del centro como AoE4: el edificio mide el alcance de sus flechas **desde su borde** (como lo dibuja la interfaz); el centro tira 2 flechas propias de 8 y **una de 6 por alojado, hasta 10** (`ataque_alojados`, `flechas_alojados_max`). Centros por pueblo con base histórica: wang con 3 flechas, kätäma 7 por alojado hasta 12, oga guasu refugia a 20, cerca real con 2800 de vida, lof más flojo (2 de 7, hasta 8 de 6) y la ruka refugia a 5. La IA toca la campana con reacción por dificultad (la campana por los depósitos se probó y quedó apagada: el hostigador mataba más). La ruka pasa a 50 de madera y 25 de alimento | Pedido del autor (2026-12-08); `proceso/86-defensa-del-centro` |
| D-038 | 2026-12-09 | **Hitos únicos, como el AoE4**: cada uno de los 36 hitos es un edificio útil (entrena, a veces más rápido o barato; trae gente sola con `genera`; aloja y dispara; tiene aura propia, renta o taller) y hace algo del motor de su pueblo; los dos de cada edad abren planes distintos (`estrategia`: economía, guerra, defensa o mapa). Etiopía: la remonta pasa a la II y el monasterio a la III (el monasterio no da combate, C-69). La IA elige por estilo, situación y un azar de la semilla (`reglas.ia_hitos`). Nombres y arte quedan | Pedido del autor (2026-12-09); `docs/diseno/31-hitos-unicos.md`, `proceso/87-hitos-unicos` |
| D-039 | 2026-12-10 | Balance del hito de diversidad, **solo datos y con causa medida** (`proceso/99`): el **Kraal real trae un elefante de guerra domado cada 100 s** (`genera`, como la remonta), porque la IA sin alimento no entrenaba ninguno en la II y el descuento no servía; Fortaleza de la isla con más armadura junto al agua (+3, radio 4) y +15 % de vida; Palmares, acogida a 28 de fama y el centro da 30 por minuto (la gente era el cuello: 20 aldeanos al 15 contra 38); Tawantinsuyu, honda a 5750 y mit'a de la II a 3 por runa; la IA cuida los campamentos con 150 % de los que llegan (hasta 10, antes 3–5 contra incursiones de 7) y pone vigía desde 9 casillas; con el reloj de sitios corriendo, el rival disputa con 120 % de la vida de la guardia (antes pedía 200 % y se quedaba mirando). **La II más barata (400/200, como el AoE4) no se aplica**: acerca el ritmo (6:16 → 4:50) pero hunde a los guaraníes (0–13 %); queda en C-143 | Pedido del hito (`docs/diseno/32`, hitos 1 y 2); `proceso/99-hito-diversidad` |
| D-040 | 2026-12-10 | **La prudencia es del que va atrás** (`proceso/103`). Diagnóstico con 315 registros: la ventaja del defensor ya decide (el que ataca una base gana 1–30 %), la edad no gana peleas (47–56 %) y la bola de nieve era la IA que largaba oleadas por cantidad y peleaba hasta el último, más el puntaje acumulado del reloj. La IA (normal, difícil y experta) **que va atrás en el puntaje** no larga la oleada contra una defensa más fuerte (militares, 120 de vida por flecha y el resto del ejército rival), hostiga la economía lejos de los centros y se retira cuando pierde; **la que va adelante ataca y pelea como siempre**, porque sus derrotas en casa ajena son las remontadas (con la prudencia para los dos, bajaron de 30 a 20 %). Acoso temprano con 2–3 militares entre 3:00 y 8:00 (apagado en boom, castillo y tortuga). Todo en `reglas.json → ia_oleada, ia_acoso_temprano`. No es ayuda al que pierde: ninguna regla del juego cambia, decide la IA |

## Propuestas (esperan aprobación)

| ID | Fecha | Propuesta | Motivo | Estado |
|---|---|---|---|---|
| P-007 | 2026-12-10 | **Lo común y lo propio, por el camino del AoE4.** Decisión del autor: «una base común grande, igual para todos, y cada pueblo con algunas cosas propias, no todos con el mismo tipo de cosa propia (como el explorador de los escoceses). Que los centros, cuarteles y arquerías se lean igual. Eso da la simplicidad y el lado de esports que necesitamos, sin ser una copia exacta de AoE4.» Se traduce en: un núcleo común (edificios y líneas de unidades con el mismo papel, huella, números, tecla e ícono; la forma y el nombre son de cada pueblo), una gramática de siluetas por papel con una señal igual en todos, y 3 a 5 firmas por pueblo de tipos distintos; los 36 hitos (D-038) quedan. Afina D-003 (la asimetría se concentra) sin reabrirla; los cambios a D-017, D-019, D-023, D-036 y D-037 que el plan sugiere van en consultas | Decisión del autor (2026-12-10); plan y matriz en `docs/diseno/33-comun-y-propio.md`, `proceso/112-comun-y-propio` | Decidida en lo general por el autor; el plan espera su aprobación (C-148) y las firmas por pueblo (C-149 a C-159) |

## Abiertas

| ID | Pregunta | Opciones | Nota |
|---|---|---|---|
| A-009 | ¿`AStarGrid2D` es determinista entre plataformas? | Confiar y medir en H5; caminos propios en enteros | Riesgo para el lockstep (`06`) |

## Historial de propuestas

P-001 a P-006 se cerraron el 2026-11-13 como D-012 a D-017.

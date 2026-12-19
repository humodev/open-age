# 33 · Lo común y lo propio

> **La decisión del autor (2026-12-10), que manda en este documento:** «Ir por el camino de AoE4: una base común grande, igual para todos, y cada pueblo con algunas cosas propias, no todos con el mismo tipo de cosa propia (como el explorador de los escoceses). Que los centros, cuarteles y arquerías se lean igual. Eso da la simplicidad y el lado de esports que necesitamos, sin ser una copia exacta de AoE4.»
>
> Queda como propuesta **P-007** en `04-decisiones.md` hasta que el autor apruebe este plan (C-148). Afina D-003 (asimetría radical): la asimetría se mantiene, pero se concentra en pocas cosas propias por pueblo, de tipos distintos, sobre una base común grande. Las decisiones cerradas que este plan toca (D-017, D-019, D-022, D-023, D-033, D-036, D-037, D-038) **no se reabren acá**: donde el plan propone cambiarlas, lo dice y lo deja en consulta.
>
> **Quiénes.** Un panel con voces simuladas, como en `diseno/30` y `32`: **D**, director del juego; **S**, diseñador de sistemas; **V**, veterano de AoE4 y analista de esports; **AD**, director de arte; **TA**, artista técnico (costo de rehacer); y los **historiadores** de América Latina (**H-AL**), África (**H-Af**) y Asia (**H-As**).
>
> **Reglas.** Solo análisis y plan: no se tocó código ni datos. Los números de esta página son conteos o mediciones (`proceso/99`), no balance (D-008). Valen las reglas de los historiadores de `proceso/58` (qué sí y qué no por pueblo; lo sagrado sin color del equipo ni uso de guerra) y las de `diseno/30` (nada sagrado como mecánica, D-034).
>
> **Proceso de esta etapa:** `proceso/112-comun-y-propio` (resumen, hojas de contacto y el script de la matriz). **Consultas:** C-148 a C-159.

## Resumen

- **Hoy:** en 55 elementos × 6 pueblos, **61** casillas son comunes, **113** pieles, **75** variantes, **33** únicas y **48** huecos (el pueblo no tiene ese papel). Cada pueblo tiene entre **15 y 22** cosas distintas de la base (V + U). Y lo peor para el pedido del autor: **todos tienen el mismo tipo de cosa propia**: un centro con números propios, un motor de riqueza propio, 3 a 5 unidades propias, 8 a 10 saberes propios, una maravilla con efecto propio y seis hitos. Es lo contrario de «no todos con el mismo tipo».
- **Ruido medido:** 41 diferencias no pagan nada (±1 de ataque, 115 contra 140 de vida, la guarnición de 20 contra 15, la granja +10–15 % repetida en seis árboles). **Firma:** unas 26 cosas que sí deciden partidas o cuentan la historia del pueblo (el elefante del corral real, la fama de Palmares, la ruka-depósito, la corte que se muda, el camino inca).
- **Modelo objetivo:** un **núcleo común** de 15 papeles de edificio y 13 líneas de unidades con el mismo papel, huella, números, tecla e ícono en los seis; una **gramática de siluetas** (planta, banda de altura, perfil del techo y una **señal de papel** igual en todos: dianas para el tiro, armero para el cuartel, cerco para el establo, grúa para el taller, mástil para el centro); y **3 a 5 firmas por pueblo, de tipos distintos** (camino y explorador inca, depósito móvil siamés, recurso propio de Palmares, granja propia guaraní, capital que se muda etíope, asentamiento disperso mapuche).
- **Cuánto cambia:** de 108 casillas distintas, **56 convergen** a lo común, **9 se juntan**, **10 se sacan**, **26 quedan como firma** y el resto queda como piel. Se suman **10 edificios del núcleo** a pueblos que no los tienen (3 campos de tiro, 1 taller, 2 empalizadas, hasta 3 establos según C-155, granero y leñera donde corresponda).
- **Arte:** de **105 modelos de edificio** de los seis pueblos, **11 se rehacen** (silueta), **38 llevan la señal de papel** (un kit de Blender, sin rehacer el modelo), **7 son nuevos** y el resto (los 36 hitos, las maravillas y lo demás) **no se toca**. Unas **5 a 6 etapas de arte** con el pipeline local y el kit de Blender, **0 créditos de Meshy** obligatorios.
- **Plan en 5 etapas**, siempre jugable: (1) sacar el ruido solo con datos, (2) el núcleo de producción común, (3) la gramática de siluetas en el arte, (4) las firmas, (5) que se lean (selección, observador, tutorial); **hechas la 1, la 2 y la 3** (`proceso/117`, `127` y `118`). Cada etapa cierra con el torneo de la IA normal y el de estilos contra la línea de base de `proceso/99`.

---

# 1. La matriz de lo común y lo propio

Códigos: **C** común (igual para todos) · **P** piel (mismo papel, huella y números; otra forma y otro nombre) · **V** variante (mismo papel con otros números o reglas) · **U** único (solo ese pueblo) · **—** el pueblo no tiene ese papel. Leído en los datos en `35f80d3d`: `data/edificios.json`, `data/unidades.json`, `data/tecnologias.json` y `data/civs/<pueblo>.json` (`edificios`, `unidades`, `produce`, `sin_edificios`, `edificios_nuevos`, `unidades_nuevas`, `tecnologias_nuevas`, `modulos`). La tabla la cuenta `proceso/112-comun-y-propio/matriz.py`.

| Grupo | Elemento | Tawantinsuyu | Mapuches | Guaraníes | Etiopía | Palmares | Ayutthaya | Nota |
|---|---|---|---|---|---|---|---|---|
| Edificios | Centro | P | V | V | V | V | V | lof 3×3 que encarece y entrena guerreros; oga guasu aloja 20; kätäma que se muda; cerca real sin aldeanos; wang con 3 flechas |
| Edificios | Casa | P | V | P | P | V | P | ruka = casa y depósito (D-036); la casa de Palmares da fama y hace crecer el mocambo |
| Edificios | Granja | P | P | V | P | V | V | kokue se quema y deja yerbal; roça con 500 de vida; arrozal +25 % junto al agua |
| Edificios | Granero | V | — | V | P | P | — | qollqa (alimento + tope de mit'a + leva); tapyi mixto; Ayutthaya usa el elefante del rey |
| Edificios | Leñera | P | — | V | P | — | — | mapuches: la ruka; Palmares: el mocambo; Ayutthaya: el elefante |
| Edificios | Barrero (mina) | P | — | P | P | P | V | Ayutthaya: solo riqueza (khlang din) |
| Edificios | Cuartel | P | V | P | V | V | P | mapuches: también arqueros e incendiarios; Etiopía: también jabalineros; Palmares: todo menos el hondero |
| Edificios | Campo de tiro | V | — | P | — | — | P | inca: también el asedio, boleador y galgueros; los demás tiran desde el cuartel o el mocambo |
| Edificios | Establo | — | U | — | V | — | U | corral mapuche (ganado + montados, motor); färäs bet desde la I; kraal de elefantes |
| Edificios | Taller de asedio | — | — | P | P | — | P | inca: el asedio sale del campo de tiro; mapuches: incendiarios del cuartel; Palmares: sin asedio |
| Edificios | Torre | V | — | — | P | — | P | pukara inca desde la I, con mit'a y 1500 de vida |
| Edificios | Puesto de vigía | C | C | C | C | C | C |  |
| Edificios | Fortaleza | P | V | V | P | V | P | tres de madera con otro costo; la de Palmares con espinas |
| Edificios | Muralla de piedra | V | — | — | P | — | V | pirca 2100 de vida; kamphaeng 1700 y otro costo |
| Edificios | Empalizada | — | V | C | C | V | — | con foso (más barata); cerca con estrepes (espinas, 380 de vida) |
| Edificios | Mercado | P | P | P | P | P | P |  |
| Edificios | Maravilla | V | V | V | V | V | V | cada una con su efecto; los guaraníes tienen dos (misión o monte) |
| Unidades | Aldeano | P | P | V | P | V | P | ava con tasas propias; en Palmares no se entrena: llega por la fama |
| Unidades | Explorador | V | P | P | P | P | P | chaski más rápido y con más vista |
| Unidades | Guerrero (choque) | P | V | P | V | V | V | weichafe rápido; en Etiopía es un jinete noble; Palmares más vida; Ayutthaya más ataque |
| Unidades | Hondero (distancia) | V | P | V | V | V | P | honda 5750; arquero guaraní más débil; jabalinero de 4000; flecheiro +1 |
| Unidades | Lancero (línea) | P | V | V | V | P | P | costos y vidas distintos |
| Unidades | Jinete | — | V | — | V | — | — | inca solo con el hito de la IV; guaraní solo con la misión; Ayutthaya, elefantes |
| Unidades | Ariete | V | — | V | C | — | C | inca y guaraní lo reemplazan por una pieza que tira de lejos |
| Unidades | Catapulta | V | — | V | V | — | V | cuatro piezas con números propios |
| Unidades | Arcabucero | — | — | P | V | V | V | misión (III); mosquetero (IV); espingardeiro (II); compañía portuguesa (II, solo riqueza) |
| Unidades | Guardias de la IV | P | P | P | P | P | P |  |
| Unidades | Guía de los sitios | P | P | P | P | P | P | D-034 |
| Unidades | Comerciante | P | P | P | P | P | P |  |
| Unidades | Rebaño | P | P | P | P | P | P | llama, chilihueque, buey, cerdo, búfalo |
| Economía | Cuatro recursos | C | C | C | C | C | C | D-006 |
| Economía | Cómo se hace la riqueza | U | U | U | U | U | U | cumbi, kulliñ, ka'a, amole, oficios, suai: seis motores del mismo tipo |
| Economía | Recurso propio extra | U | — | — | — | U | — | mit'a, fama |
| Economía | Aldeanos del centro | C | V | C | C | V | C | lof; fama |
| Economía | Construcción decreciente | C | C | V | C | C | C | potirõ (D-017) |
| Economía | Sitios, comercio, ingenios | C | C | C | C | C | C |  |
| Economía | Sigilo y emboscada | — | V | V | — | V | — | el mismo módulo en tres pueblos |
| Economía | Tiro desde la cerca | — | V | V | — | V | — | el mismo módulo en tres pueblos |
| Economía | Trampa (hoyo) | — | V | — | — | V | — | el mismo edificio en dos pueblos |
| Árbol | Mejoras económicas comunes | C | C | C | C | C | C |  |
| Árbol | Herrería | C | C | C | C | C | C |  |
| Árbol | Veterano y élite | C | C | C | C | C | C | D-035 |
| Árbol | Escuela | P | P | P | P | P | P | otro nombre, los mismos caminos |
| Árbol | Pico de la III | V | V | V | V | V | V | C-116: cada uno con su número |
| Árbol | Saberes propios (8 a 10) | U | U | U | U | U | U | seis pueblos con el mismo tipo de árbol propio |
| Hitos | La regla (2 por edad, plan) | C | C | C | C | C | C | D-038 |
| Hitos | Los seis edificios | U | U | U | U | U | U | 36 hitos |
| Propios | Edificios propios | U | U | — | U | U | U | T: taller de tejido, qollqa, camino, andén, tambo · M: lof, corral, hoyo · G: — (maravilla del monte) · E: corte nueva, gult · Pa: mocambo, hoyo · A: kraal, tres barrios |
| Propios | Unidades propias | U | U | U | U | U | U | T 4 · M 3 · G 3 · E 4 · Pa 3 · A 5 |
| Arte | Arquitectura | P | P | P | P | P | P | seis estilos con reglas históricas (proceso/58) |
| Arte | Granjas (aspecto) | P | P | P | P | P | P | el andén inca, además, es un edificio propio |
| Arte | Murallas (aspecto) | P | P | P | P | P | P | kit de proceso/100 |
| Arte | Utilería y animales | P | P | P | P | P | P |  |
| Arte | Color del equipo | C | C | C | C | C | C | máscara roja + estandarte |
| Arte | Íconos pintados | P | P | P | P | P | P | arte_pueblos.json |

| Pueblo | C común | P piel | V variante | U único | — no lo tiene | Distinto (V+U) |
|---|---|---|---|---|---|---|
| Tawantinsuyu | 10 | 21 | 10 | 6 | 8 | 16 |
| Mapuches | 9 | 15 | 14 | 6 | 11 | 20 |
| Guaraníes | 10 | 19 | 15 | 4 | 7 | 19 |
| Etiopía | 12 | 22 | 11 | 5 | 5 | 16 |
| Palmares | 9 | 15 | 16 | 6 | 9 | 22 |
| Ayutthaya | 11 | 21 | 9 | 6 | 8 | 15 |
| **Total (55 filas × 6)** | 61 | 113 | 75 | 33 | 48 | 108 |

**Lectura.**

- **S:** «Los huecos (—) son 48: el campo de tiro falta en tres pueblos, el establo en tres, el taller en tres, la torre en tres y algún almacén en tres. Para el que aprende, cada hueco es una pregunta: ¿dónde se hacen acá los arqueros? En Palmares, en el mocambo; en Etiopía y los mapuches, en el cuartel; en el Tawantinsuyu, el asedio sale del campo de tiro.»
- **V:** «Y las variantes (75) son casi todas chicas. El guerrero de Palmares tiene 130 de vida y el común 120; el lancero guaraní 115 y el común 140; el wang tira 3 flechas y el centro común 2. Nadie las nota jugando, pero el que balancea las tiene que mirar todas.»
- **D:** «Lo que pidió el autor es lo de la fila de abajo: todos tienen **el mismo tipo** de cosa propia. Seis motores de riqueza, seis árboles de 8 a 10 saberes, seis centros con números propios. En AoE4 los escoceses tienen un explorador propio y nadie más lo tiene; acá todos tienen de todo un poco.»

**Los rivales solo de IA** (D-018: Adal, Birmania, cañaris, caranquis, chankas, tupíes, los invasores y las cinco potencias que heredan de ellos): ya son **casi todo base**. Usan los hitos genéricos (`hito_economia`, `hito_guerra`), un solo cuartel que entrena todo (sin campo de tiro, establo ni taller) y la diferencia es de piel (`estilo.modelos`). Para este plan: **(a)** no ganan firmas; **(b)** pasan al mismo núcleo de producción que los seis (cuartel, campo de tiro, establo y taller separados) **solo si** salen en escaramuza con la gramática nueva; en campaña pueden seguir con el cuartel único, que es una simplificación de escenario; **(c)** sus modelos siguen la gramática de siluetas (§3.2) porque el jugador los lee de enemigo. Costo: la señal de papel en sus 6 cuarteles y torres (kit) y 0 modelos nuevos si se quedan con el cuartel único.

---

# 2. Ruido y firma

**Ruido:** una diferencia que no paga en juego ni en identidad y cuesta lectura, aprendizaje o superficie de balance. **Firma:** una diferencia que sostiene una mecánica real o una identidad histórica (con fuente en la ficha).

## 2.1 Lo que decide partidas (de `proceso/99` y `proceso/87`)

| Elemento propio | Qué midió `proceso/99` | Veredicto |
|---|---|---|
| Kraal real que trae elefantes (Ayutthaya) | gana 58 % (normal) y **77 %** (expertos) cuando sale; antes 20 % y 41 % | **firma**: el elefante decide |
| Fama y acogida (Palmares) | la acogida de 34 a 28 llevó a Palmares de 30 a 46 % (normal) y de 23 a 35 aldeanos al 15 | **firma**: la gente que llega es el pueblo |
| Honda larga (Tawantinsuyu) | 85 % en el Cerro con la honda en 6000; bajarla a 5750 lo trajo a 70 % | **firma** (la warak'a), con el número cuidado |
| Ruka-depósito y lof (mapuches) | mapuches 74 % → 66 % entre expertos; un solo estilo ≥ 40 % (control) | **firma**, que hoy da un solo plan |
| Corte que se muda y gult (Etiopía) | 43–62 % según el torneo; cuatro estilos ≥ 40 % | **firma** |
| Misión o monte (guaraníes) | `estandar/III/distancia` gana 18 de 38: el plan del monte con arcos | **firma** |
| Wat Mahathat | gana 11 % cuando sale (expertos) | hito que no paga (se mira en la etapa 4, sin sacarlo: D-038) |
| Aqllawasi · Parlamento · Pacto de Cucaú | 0 de 17 · 11–21 % · 21 % | ídem |
| Maravillas con efecto propio | la maravilla cierra **3 de 90** partidas (`proceso/69`) | **ruido**: seis efectos que casi no se ven |
| Tiro desde la cerca, sigilo en tres pueblos | ningún plan ganador los nombra; el hostigador gana igual con cualquiera | **ruido** por repetido (se queda uno) |

**V:** «La señal más clara es la de `proceso/99`: lo que movió la banda fueron **tres cosas propias grandes** (el elefante, la fama, la honda) y la IA. Los ±1 nunca aparecen en un informe.»

## 2.2 El ruido, contado

| Tipo de ruido | Casos | Ejemplos (datos) |
|---|---|---|
| Números chicos de unidades comunes | 17 | guerrero: 130 de vida (Palmares), 12 de ataque (Ayutthaya), 1750 de velocidad (mapuches); hondero: 7 de ataque y 70 de vida (guaraníes), 8 de ataque (Palmares); lancero: 115, 155 de vida; costos del lancero y el jinete mapuches |
| Números chicos de edificios comunes | 9 | centro: 2800 de vida (Palmares), 3 flechas (Ayutthaya), aloja 20 (guaraníes); torre inca en la I con mit'a; pirca 2100 y kamphaeng 1700; empalizada de 4 (mapuches); roça con 500 de vida |
| Tasas de recolección propias | 1 | el ava guaraní con siete tasas propias |
| Saberes propios repetidos | 14 | **la granja +10–15 % en los seis** (ch'uñu, trigo y manzana, kokue, maresha, roças, arroz de crecida) cuando ya existe `riego` común; **remedios o cura en cinco** (trepanación, lawen, pohã ñana, fäws, recetario de Narai); **venta y comercio en cinco** (makuñ, caravanas de amole, trato con los moradores, cerámica, astilleros) |
| Módulos repetidos | 3 | sigilo (3 pueblos), tiro desde la cerca (3), hoyo con estacas (2) |
| Edificios que parten un papel común | 6 | tapyi (alimento + madera), barrero solo de riqueza, el campo de tiro que hace asedio, el cuartel que hace arqueros (3) |
| Efectos de maravilla | 6 | inundación, sitios protegidos, obra colectiva, renta de gult, fama sin tope, crecida |
| **Total** | **56** (41 sin contar las maravillas ni los módulos de identidad) | |

**H-AL:** «Ojo con llamar ruido a todo número: la honda inca más larga o el weichafe más rápido tienen fuente. La regla que proponemos: **una diferencia histórica se queda si es la firma del pueblo; si no, va al nombre, al arte y a la ficha, no al número**.»
**H-Af:** «De acuerdo. La nobleza etíope a caballo desde la I es firma (Pankhurst, 1961). El jabalinero de 4000 de alcance no: es el mismo papel con otro número.»
**H-As:** «El arrozal junto al agua es la llanura que inunda el río; eso es Ayutthaya. Los tres barrios separados no: es un barrio extranjero con tres comunidades.»

## 2.3 La firma, contada

Lo que sostiene una mecánica que cambia **el cómo** (pilar P4 de `diseno/32`) o una identidad con fuente:

| Pueblo | Firmas de hoy (candidatas) |
|---|---|
| Tawantinsuyu | qhapaq ñan (camino), mit'a (recurso con tope), chaski (explorador), warak'a (honda larga y boleador), andén, cumbi (taller de tejido) |
| Mapuches | lof (centros chicos), ruka-depósito (D-036), corral con ganado que cría (kulliñ), malón y arreo, relevo, montados desde la II |
| Guaraníes | kokue (roza que se quema y deja yerbal), potirõ (obra colectiva, D-017), misión o monte (D-019), monte y emboscada, ygá (canoa) |
| Etiopía | kätäma que se muda, gult (tributo sin aldeanos), altura (amba), nobles a caballo desde la I |
| Palmares | fama y acogida (no entrena aldeanos), mocambos que crecen con las casas, oficios, cercas con estrepes, saqueo que da fama |
| Ayutthaya | elefante del rey (depósito que camina y cobra suai), barrios extranjeros (compañías), elefante de guerra, arrozal junto al agua (khlong) |

Son 32 candidatas. El modelo objetivo (§3.3) se queda con **26** y las reparte para que **cada pueblo tenga tipos de firma distintos**.

---

# 3. El modelo objetivo

## 3.1 El núcleo común

Todos los pueblos lo tienen, con **el mismo papel, la misma huella, los mismos números (de `data/edificios.json` y `data/unidades.json`), la misma tecla de la grilla (`interfaz.json → grilla.por_edad`) y el mismo marco de ícono**; la forma, el nombre y el dibujo del ícono son de cada pueblo (piel).

| Papel | Edificio | Huella (D-033) | Edad | Entrena | Notas |
|---|---|---|---|---|---|
| Centro | centro | 4×4 | I (II para el segundo) | aldeano, explorador | recibe todo; 2 flechas + alojados (D-037). Firmas que lo cambian: lof (mapuches), kätäma (Etiopía), acogida (Palmares) |
| Casa | casa | 2×2 | I | — | 10 de población. Firma: la ruka mapuche también es depósito |
| Granja | granja | 2×2 | I | — | Firma: kokue guaraní; el arrozal siamés suma el agua |
| Depósitos | granero, leñera, barrero | 2×2 | I | — | firmas que los reemplazan: ruka, elefante del rey, mocambo |
| Cuartel | cuartel | 3×3 | I | guerrero, lancero (+ la infantería propia) | |
| Campo de tiro | campo de tiro | 3×3 | I | hondero (+ arcabucero desde la III) | **nuevo** para mapuches, Etiopía y Palmares |
| Establo | establo | 3×3 | II | jinete (+ el montado propio) | según **C-155**: para todos o solo para los que tienen caballo |
| Taller | taller de asedio | 3×3 | II | ariete, catapulta | **nuevo** para el Tawantinsuyu; mapuches y Palmares según **C-155** |
| Torre | torre | 2×2 | II | — | los pueblos sin piedra siguen sin ella (debilidad con fuente) |
| Puesto de vigía | puesto | 1×1 | I | — | ya común |
| Empalizada y puerta | empalizada | 1×1 | I | — | **nueva** para el Tawantinsuyu y Ayutthaya |
| Muralla, puerta y torre de piedra | muralla | 1×1 | II | — | números comunes; los que no tienen piedra, sin ella |
| Fortaleza | fortaleza | 4×4 | III | — | números comunes; el material (madera o piedra) es piel |
| Mercado | mercado | 4×4 | II | comerciante | ya común |
| Maravilla | maravilla | 6×6 | IV | — | **común** (cuenta y vida); el nombre y el arte, de cada pueblo (C-158) |

**Unidades comunes** (13 líneas): aldeano, explorador, guerrero (choque), hondero (distancia), lancero (línea), jinete, ariete, catapulta, arcabucero, guardias de la IV, guía de los sitios, comerciante y rebaño. Mismos números; el pueblo pone el modelo, el nombre y el ícono.

**Árbol común**: lo que ya es común (economía, herrería, veterano y élite, escuela) **más tres saberes comunes con piel** que absorben los repetidos: *mejor cultivo* (la granja, hoy repetida en seis árboles; ya existe `riego`), *remedios* (curarse fuera de combate) y *trato* (venta y comercio). Cada pueblo los nombra y dibuja a su modo (el ch'uñu, el lawen, el makuñ…).

**Lo que queda igual, a propósito:** los cuatro recursos (D-006), el triángulo (D-007), los sitios y la guía (D-034), los dos hitos por edad con plan (D-038, **los 36 hitos no se tocan**: son el patrón del AoE4), el pico de la III (C-116) y los rivales solo de IA (D-018).

**V:** «Así funciona el AoE4: el inglés y el francés tienen el mismo cuartel, el mismo arquero con números parecidos y el mismo ícono. Lo que los separa son cuatro o cinco cosas fuertes y los hitos. Un caster nombra la firma en una frase; acá hoy no puede.»
**D:** «Y no copiamos: nuestras firmas salen de la historia de cada pueblo, no de la lista del AoE4. La capital que se muda, la gente que llega por la fama y el camino no existen allá.»

## 3.2 La gramática de siluetas

Rige `docs/07` regla 3 («cada edificio se distingue por su planta y su altura antes que por el detalle»), que hoy no se cumple entre pueblos (ver la hoja de contacto de `proceso/112`). La gramática fija **cuatro claves por papel**, iguales en los seis estilos, y deja libre todo lo demás (material, techo, ornamento, colores naturales):

1. **Planta** (la huella de D-033 y cómo se ocupa: lleno, patio, abierto, anillo).
2. **Banda de altura** en alturas de persona (`docs/07` regla 5), medida en el cuerpo, sin estandartes.
3. **Perfil** (una masa, una nave larga, un galpón abierto, una torre, un anillo).
4. **Señal de papel:** un objeto que dice qué hace el edificio, **con la misma forma en todos los pueblos** y el material de cada uno. Va siempre en el mismo lado (el frente, hacia la cámara de juego) y se ve a la distancia de juego.

| Papel | Planta | Altura | Perfil | Señal de papel (igual en todos) | No puede |
|---|---|---|---|---|---|
| **Centro** | 4×4, masa central con **plaza delantera** | 3–4 (el más alto fuera de hitos y torres) | una masa principal con anexos bajos simétricos | **mástil alto con el estandarte del equipo** atrás al centro + fogón con humo en la plaza | ser más bajo que el cuartel; ser un anillo sin masa (se lee fortaleza) |
| **Casa** | 2×2 llena | 1,5–2 | un volumen, un techo | ninguna (lo chico es la señal) | llevar estandarte; ser más alta que el cuartel |
| **Granja** | 2×2 plana | 0–0,5 | surcos | espantapájaros o poste de esquina | volúmenes |
| **Depósitos** | 2×2, galpón abierto a un lado | 1,5 | techo a un agua sobre postes | **la pila del recurso** a la vista (troncos, piedras, canastos) | paredes cerradas |
| **Cuartel** | 3×3, **nave larga** (2:1) con patio delantero | 2,5–3 | nave con techo a dos aguas o equivalente | **armero con lanzas cruzadas y escudos** junto a la puerta + banderín en la esquina | leerse como casa grande |
| **Campo de tiro** | 3×3, **cobertizo bajo** en un lado y patio abierto | 2 | galpón abierto | **dos dianas** en el patio | cerrarse |
| **Establo** | 3×3, **cerco** con un cobertizo | 2 | cerco + techo bajo | **bebedero y pesebre**, animales del pueblo a la vista | volumen alto |
| **Taller** | 3×3, playón | 2–3 | armazón abierto | **grúa en A** (cabria) y troncos labrados | techo lleno |
| **Torre** | 2×2 | 6 | **la única vertical** de la base | plataforma con parapeto | ser ancha |
| **Fortaleza** | 4×4 en **anillo** con esquinas | 3–4 | anillo con torres en las esquinas | puerta al frente | masa central alta (se confunde con el centro) |
| **Muralla** | 1×1 por tramo | empalizada 2 · piedra 3 | kit de `proceso/100` | — | — |
| **Mercado** | 4×4 **plaza** con puestos | 1,5–2 | toldos en grilla | **toldos con mercadería** | masa central |
| **Hito** | 4×4 sobre **zócalo** | 5–6 (el más alto) | libre | zócalo de piedra igual en todos + su remate | ser más bajo que el centro |
| **Maravilla** | 6×6 | 6+ | libre | ídem | — |

**AD:** «La señal de papel es la clave barata: es un objeto chico, de forma fija, que se pega a cada modelo. Las dianas son dianas en los seis pueblos; la que es de paja trenzada o de cuero la pone el material. Así un jugador que conoce el AoE4 lee el campo de tiro guaraní en un segundo.»
**H-AL:** «Las señales tienen que tener base: armeros de lanzas sí en los seis; dianas de práctica [verificar por pueblo en la ficha]; el mástil del centro lleva **el estandarte del juego**, no un emblema histórico de nadie.»
**H-Af / H-As:** «Nada sagrado como señal: ni cruces, ni bai sema en un cuartel, ni rewe, ni imágenes del Buda. Lo sagrado sigue sin color del equipo (`proceso/58`).»

## 3.3 Las firmas por pueblo (propuesta del panel)

Cada pueblo tiene **3 a 5 firmas**, y los **tipos** no se repiten como conjunto: hay un camino, un explorador, un depósito que camina, un recurso propio, una granja propia, una capital que se muda, un asentamiento disperso, una construcción colectiva, mercenarios, una defensa pasiva. Los hitos (D-038) quedan aparte: son de todos, como en el AoE4.

| Pueblo | Firma | Tipo | Qué hace (intención; los números, en `data/`) | Base |
|---|---|---|---|---|
| **Tawantinsuyu** | Qhapaq ñan | **camino** | se construye; acelera y conecta; cortarlo frena | ficha, Hyslop 1984 |
| | Mit'a | **recurso propio** | la da cada runa sin dejar su tarea; se gasta en levas (awqa), caminos y obras; la qollqa sube el tope | Murra 1975 |
| | Chaski | **explorador propio** | más rápido y con más vista; el relevo da vista sobre el camino | Cieza, c. 1550 |
| | Warak'a | unidad | la honda más larga del juego y el boleador que frena | Guaman Poma; `proceso/99` |
| **Mapuches** | Lof | **asentamiento disperso** | centros chicos que encarecen; sin capital que tomar (D-023) | ficha |
| | Ruka | **casa-depósito** | la casa recibe todo (D-036) | D-036 |
| | Corral y malón | **riqueza que camina** | el ganado cría y es la riqueza; el malón la roba | León Solís 1991 |
| | Relevo | **combate** | el weichafe herido se retira y se cura | Góngora Marmolejo 1575 |
| **Guaraníes** | Kokue | **granja propia** | la roza rinde, se agota, se quema y deja yerbal (la ka'a) | Melià 1986 |
| | Potirõ | **construcción** | más gente en la obra, más rápido (D-017) | D-017 |
| | Misión o monte | **rama** | la bifurcación de la III (D-019) | D-019 |
| | Monte | **sigilo** | el único dueño del sigilo y la emboscada (C-157) | Susnik |
| | Ygá | transporte | la canoa por el río (D-020) | cartas anuas |
| **Etiopía** | Kätäma | **capital que se muda** | el centro se empaca, camina y extrae amole donde se planta | Pankhurst 1982 |
| | Gult | **territorio** | tributo sin aldeanos | Crummey 2000 |
| | Altura | **terreno** | defensa en altura; la amba | Bruce 1790 |
| | Nobles a caballo | **tempo** | el establo y el guerrero montado desde la I | Pankhurst 1961 |
| **Palmares** | Fama y acogida | **población propia** | no entrena aldeanos: la gente llega | Blaer 1645; `proceso/99` |
| | Mocambos | **asentamiento que crece** | depósito y acogida que crecen con las casas | Gomes 2005 |
| | Cercas con estrepes | **defensa pasiva** | las cercas hieren a quien las golpea; los fojos | relación de 1694 [verificar] |
| | Entradas | **saqueo** | quemar ingenios y edificios da fama | Lara 2021 |
| **Ayutthaya** | Elefante del rey | **depósito móvil** | recibe y cobra el suai donde se para | La Loubère 1691 |
| | Barrio extranjero | **mercenarios** | un barrio, tres comunidades: alquila compañías | Cushman 2000 |
| | Chang suek | unidad | el elefante de guerra y el kraal | La Loubère 1691 |
| | Khlong | **agua** | el arrozal rinde junto al agua | Baker y Pasuk 2017 |

**Tipos de firma, uno por casilla:** camino (T), recurso propio (T: mit'a; Pa: fama, **dos con tipo parecido**, ver C-149 y C-153), explorador (T), asentamiento disperso (M), casa-depósito (M), depósito móvil (A), granja propia (G), construcción (G), rama (G), sigilo (G), capital móvil (E), territorio (E), terreno (E: altura; A: agua), población (Pa), defensa pasiva (Pa), saqueo (Pa), mercenarios (A).

**Lo que deja de ser firma:** el cumbi y el taller de tejido (la riqueza inca sale de la mina común; la mit'a sigue), el andén como edificio aparte (pasa a ser la granja inca, que se puede poner en ladera), los oficios de Palmares (C-156), el sigilo mapuche y de Palmares (C-157), el tiro desde la cerca de mapuches y guaraníes (se queda en Palmares, con sus cercas), el hoyo mapuche (queda el fojo de Palmares), los tres barrios separados (uno con tres comunidades), las tasas propias del ava.

**Desacuerdos del panel** (van a consulta):
- **Establo para todos (C-155).** **V** lo quiere para los seis («el AoE4 no tiene huecos en el núcleo»). **H-AL** se opone para el Tawantinsuyu antes de 1536 y Palmares («el caballo inca llega por captura; el de Palmares, casi no») y propone la **adopción** del glosario: el establo existe para todos, pero en esos pueblos se habilita con un hito o una captura. **S** prefiere el hueco («la ausencia se aprende rápido; un establo que no entrena nada confunde»).
- **El motor de riqueza (C-156).** **S** deja tres motores (mapuches, Etiopía, Ayutthaya) y pasa los otros tres a la mina común. **H-Af** y **H-AL** defienden los oficios de Palmares («la forja es Palmares») y el cumbi («la tela era la riqueza del Estado»). **V:** «seis motores es la definición de "todos con el mismo tipo de cosa"».
- **El sigilo (C-157).** **V** y **S**: uno solo (guaraníes). **H-AL**: la emboscada de Lautaro y la de los mocambos están documentadas; propone **dos** (guaraníes y mapuches) y que Palmares se quede con las cercas.
- **Los centros propios (C-150 y C-153).** El lof y la cerca real: **S** quiere el centro común 4×4 en Palmares (la cerca real como piel) y el lof como firma; **H-Af** y **H-AL** no se oponen; **AD** pide que el lof, aunque 3×3, siga la gramática del centro (mástil y plaza).

---

# 4. Cuánto cambia

## 4.1 La lista, elemento por elemento

Acción: **convergir** (pasa a C), **piel** (queda P), **firma** (queda V/U), **sacar**, **juntar**. Riesgo de balance: **B** bajo, **M** medio, **A** alto. «IA» es si hay que tocar `SimAI` o los `ia_*` del pueblo; «Tut./camp.» si el tutorial (`data/lecciones.json`), el Arte de la guerra o las campañas (`data/campanas/`) nombran el elemento; «Guardado» si cambia algo que el guardado o la repetición dan por hecho (todo cambio de datos de la simulación cambia el hash y deja inservibles las repeticiones viejas: se sube la versión del guardado, como `proceso/102`).

| # | Elemento | Pueblos | Acción | Balance | IA | Tut./camp. | Guardado/rep. | Arte |
|---|---|---|---|---|---|---|---|---|
| 1 | Centro: vida, flechas, alojados | G, Pa, A | convergir | M (Palmares sube en la defensa del centro) | no | no | sí | nada |
| 2 | Centro: lof | M | firma | — | no | no | no | rehacer silueta (gramática) |
| 3 | Centro: kätäma | E | firma | — | no | no | no | rehacer silueta |
| 4 | Centro: cerca real como piel | Pa | convergir (C-153) | M | no | 1 campaña | sí | rehacer silueta (hoy un anillo: se lee fortaleza) |
| 4b | Centro: wang en anillo | A | piel (números comunes, fila 1) | — | no | no | no | rehacer silueta (anillo encalado: se lee fortaleza) |
| 5 | Casa de Palmares (fama por casa) | Pa | firma (parte del mocambo) | — | no | no | no | señal: nada |
| 6 | Ruka | M | firma | — | no | no | no | nada |
| 7 | Granja: roça 500 de vida | Pa | convergir | B | no | no | sí | nada |
| 8 | Granja: kokue | G | firma | — | no | no | no | nada |
| 9 | Granja: arrozal y khlong | A | firma | — | no | no | no | nada |
| 10 | Andén → granja inca en ladera | T | juntar | M | sí (dónde planta) | no | sí | nada (el andén ya es la granja en ladera) |
| 11 | Qollqa: granero + tope de mit'a + leva | T | juntar con el granero (piel) | B | no | 1 campaña | sí | señal |
| 12 | Taller de tejido (cumbi) | T | sacar (C-156) | **A** (el inca pierde su riqueza propia) | sí | no | sí | 1 modelo sin uso |
| 13 | Tambo | T | juntar con el camino | B | no | 1 campaña | sí | nada |
| 14 | Tapyi (alimento + madera) | G | convergir (leñera + granero) | M | sí (orden de obra) | no | sí | 1 modelo nuevo (granero) |
| 15 | Barrero solo de riqueza | A | convergir | B | no | no | sí | señal |
| 16 | Cuartel que entrena arqueros | M, E, Pa | convergir (los arqueros al campo de tiro) | M | sí (`produce`, órdenes de obra) | no | sí | señal |
| 17 | Campo de tiro nuevo | M, E, Pa | convergir (nuevo) | M | sí | no | sí | **3 modelos nuevos** |
| 18 | Campo de tiro con asedio | T | convergir (el asedio al taller) | M | sí | no | sí | señal |
| 19 | Taller nuevo | T | convergir (nuevo) | M | sí | no | sí | **1 modelo nuevo** |
| 20 | Establo | T, G, Pa | según C-155 | A | sí | no | sí | 0 a **3 modelos nuevos** |
| 21 | Corral mapuche como establo (+ ganado) | M | firma sobre el núcleo | B | no | 2 campañas | no | señal (cerco) |
| 22 | Kraal como establo de elefantes | A | firma sobre el núcleo | B | no | no | no | señal |
| 23 | Färäs bet desde la I | E | firma | — | no | no | no | señal |
| 24 | Torre inca en la I con mit'a | T | convergir | M | sí (abre en la II) | no | sí | nada |
| 25 | Pirca y kamphaeng | T, A | convergir (números) | B | no | no | sí | nada |
| 26 | Empalizada nueva | T, A | convergir (nueva) | B | sí | no | sí | nada (el kit tiene troncos) |
| 27 | Empalizada con foso | M | convergir | B | no | no | sí | nada |
| 28 | Cerca con estrepes | Pa | firma | — | no | no | no | nada |
| 29 | Fortalezas de madera | M, G, Pa | convergir (números; el material es piel) | M (`bono_material` de los incendiarios) | no | no | sí | nada |
| 30 | Maravillas: efectos | todos | convergir (C-158) | B (3 de 90) | sí (`ia_maravilla`) | no | sí | nada |
| 31 | Guerrero, hondero, lancero, jinete: números | M, G, E, Pa, A | convergir (17 casos) | M | no | no | sí | nada |
| 32 | Guerrero = jinete noble | E | firma | — | no | no | no | nada |
| 33 | Honda larga y boleador | T | firma | — | no | no | no | nada |
| 34 | Explorador chaski | T | firma | — | no | no | no | nada |
| 35 | Ariete y catapulta propios | T, G, E, A | convergir (piel con números comunes) | M | no | no | sí | nada |
| 36 | Arcabucero: edades y costos | E, Pa, A | convergir (números); el acceso es firma | M | no | no | sí | nada |
| 37 | Galgueros | T | sacar | B | sí | no | sí | nada (comparte modelo) |
| 38 | Defensores de Suan Phlu | A | juntar con la élite del ngao | B | sí | no | sí | nada |
| 39 | Ava con tasas propias | G | convergir | M (guaraníes al borde en `proceso/99`) | no | no | sí | nada |
| 40 | Motores de riqueza | T, G, Pa | sacar o quedarse (C-156) | **A** | sí | 2 campañas | sí | nada |
| 41 | Mit'a | T | firma | — | no | no | no | nada |
| 42 | Fama | Pa | firma | — | no | no | no | nada |
| 43 | Sigilo y emboscada | M, Pa | sacar (C-157) | M | sí | no | sí | nada |
| 44 | Tiro desde la cerca | M, G | sacar | B | no | no | sí | nada |
| 45 | Hoyo con estacas | M | sacar | B | no | no | sí | nada |
| 46 | Saberes de granja (6) | todos | juntar en «mejor cultivo» con piel | B | sí (`ia_propias`) | no | sí | íconos: 6 se reusan |
| 47 | Saberes de cura (5) | T, M, G, E, A | juntar en «remedios» con piel | M | sí | no | sí | íconos |
| 48 | Saberes de comercio (5) | M, E, Pa, A | juntar en «trato» con piel | B | sí | no | sí | íconos |
| 49 | Los otros saberes propios (~35) | todos | quedan los que sirven a una firma (~20); se sacan ~15 | M | sí | no | sí | íconos sin uso |
| 50 | Tres barrios → un barrio con tres comunidades | A | juntar | B | sí | no | sí | nada (los tres modelos quedan como variantes) |
| 51 | Hitos (36) | todos | quedan (D-038) | — | no | no | no | zócalo común (señal) |

**Cuentas** (aproximadas, en casillas de la matriz: hoy hay 108 distintas): **56 convergen** · **9 se juntan** (andén, qollqa, tambo, tapyi, defensores, barrios, y los tres grupos de saberes cuentan como uno por pueblo) · **10 se sacan** (taller de tejido, galgueros, sigilo ×2, tiro desde la cerca ×2, hoyo mapuche, efectos de las maravillas, saberes sueltos, y el motor de riqueza según C-156) · **26 quedan como firma** (§3.3) · el resto queda como piel. En cosas por pueblo, de **15–22 distintas** hoy a **6–9** (firmas más los hitos y las unidades propias que les sirven).

## 4.2 El costo de arte

Lo que hay de los seis pueblos (`docs/catalogo-3d.md`, `data/catalogo_3d.json`): **80 edificios del pipeline local** (Hunyuan) y **25 recintos** (kit y maqueta procedural), más **12 aldeanos** y **23 soldados** de Meshy. Las unidades **no se tocan**: la convergencia de números no cambia modelos y los soldados ya siguen la regla de silueta por función (`docs/07` regla 1).

| Clase | Qué | Piezas | Camino | Esfuerzo por pieza | Total |
|---|---|---|---|---|---|
| **Re-silueta** (modelo nuevo) | de la hoja de contacto de `proceso/112`: los centros en **anillo** que se leen fortaleza (Etiopía, Palmares, Ayutthaya) y el lof (dos rukas chicas); los cuarteles que en grises son casas (Tawantinsuyu, mapuches, Etiopía, Palmares); los campos de tiro que son chozas sin patio (Tawantinsuyu, guaraníes, Ayutthaya) (las casas sí se leen: chicas y sin estandarte) | **11** | pipeline local con la gramática en el prompt (dos candidatas, `proceso/58`), y Blender a mano para los que Hunyuan aplasta (anillos, playones) | ≈ 1 h de agente y 15 min de GPU por pieza en el pipeline; 2–3 h en Blender (`proceso/100`: 9 modelos por tanda) | ≈ 2 etapas |
| **Nuevos** | 3 campos de tiro (M, E, Pa), 1 taller (T), granero guaraní, 0–3 establos (C-155) | **5–8** | pipeline local | ídem | ≈ 1 etapa |
| **Señal de papel** (sin rehacer el modelo) | mástil y fogón del centro, armero del cuartel, dianas, cerco y bebedero, grúa en A, pila del recurso, toldos del mercado, zócalo de hito: **9 señales × 6 materiales** en un kit de Blender (como `kit_murallas.py`), que el juego pone por papel junto al modelo (`estilo.senales`, un renglón por pueblo) | kit **1**; se aplica a **38** modelos de los seis y a los 12 de los rivales de IA | Blender (bmesh, determinista), `proceso/100` | un script | ≈ 1 etapa |
| **Nada** | los 36 hitos (solo el zócalo), las maravillas, murallas, empalizadas, granjas, recintos, unidades | ≈ 50 | — | — | 0 |
| **Meshy** | ninguno obligatorio. Si una re-silueta sale mal dos veces en local (recintos que Hunyuan vuelve barril), Meshy a ≈ 36 créditos por pieza (6 del concepto y 30 del 3D, `proceso/19`) | 0 (hasta 3 de reserva: ≈ 110 créditos, un mes) | — | — | — |

**TA:** «La señal de papel es el 80 % de la lectura por un 10 % del costo: un kit, sin regenerar nada, y se apaga con un renglón. Lo caro son los 11 que hay que volver a hacer, y ocho son centros y cuarteles, que es justo lo que pidió el autor que se lea igual.»
**AD:** «Antes de rehacer nada: la etapa 3 primero mide con la hoja de contacto si la señal sola alcanza. Lo que siga sin leerse, se rehace.»

**Totales de arte:** 11 re-siluetas + 5–8 nuevos + 1 kit de señales (38 + 12 usos) · ≈ **5 a 6 etapas** de agente con el pipeline local y Blender · **0 créditos de Meshy** (reserva opcional de ≈ 110).

---

# 5. Plan por etapas

Cada etapa deja el juego jugable y balanceado. Torneos **por hito** (memoria del autor): mediciones dirigidas (`--civ=`, `--con=`) entre medio y, al cerrar cada etapa, el torneo de la IA normal (`tests/torneo.gd -- --minutes=30 --seeds=4 --terreno=pampa,cerro,vados --registro=…`) y el de estilos (`tools/torneo_estilos.gd -- --nivel=experto --minutes=45 --por=3`), comparados con la línea de base de `proceso/99`. Metas en todas: pueblos entre 35 y 65 % en los dos torneos, ningún estilo arriba del 65 %, ninguna opción de hito bajo el 20 %.

### Etapa 1 · Sacar el ruido (solo datos) · S

- **Qué:** filas 1, 7, 15, 24, 25, 27, 29, 31, 35, 36, 39, 44, 45 y los efectos de las maravillas (30) si C-158 dice que sí. Todo en `data/`; sin edificios nuevos ni arte.
- **Riesgo:** los guaraníes (fila 39) y Palmares (fila 1) estaban al borde. Se mide pueblo por pueblo con `--civ=` antes del torneo.
- **Pruebas:** `test_determinism` (el hash cambia: se anota el nuevo), `bench`, `civ_smoke`, `campaign_smoke`, `guardado` (versión nueva), los dos torneos.
- **Autor:** C-148 (el plan) y C-158 (maravillas).
- **Hecha (`proceso/117-ruido-y-ritmo`, D-042, hash 2450488439).** Filas 1, 7, 15, 24, 25, 27, 29, 31, 35 (Etiopía y Ayutthaya), 36, 39 y 44, y la maravilla sin efecto propio (C-158 a); quedan para después la fila 45 (el hoyo mapuche, C-159 c) y el asedio de la fila 35 para el Tawantinsuyu y los guaraníes (va con el taller común de la etapa 2). Con la etapa entró la II a 400/200 con el mínimo de aldeanos y tropa de la IA (C-143 b) y un pase de balance por datos con causa medida. **Medido:** IA normal (180) pueblos 22–68 → **45–60 %**, la II 5:47 → 5:14, primera escaramuza 6:22 → 5:34; expertos (90, `--por=2`) estilos 27–77 → **30–63 %** (rush 77 → 43, castillo rápido 27 → 60), pueblos 40–56 → 44–72 % (guaraníes 72 % en 18 partidas, un solo cruce dado vuelta), Kraal real 75 → 61 %, Wat 0 → 14 %.

### Etapa 2 · El núcleo de producción común · M

- **Qué:** cuartel, campo de tiro, establo y taller con los mismos papeles (filas 14, 16–20, 26, 37, 38); edades mínimas comunes para que la grilla por edad (`interfaz.json → grilla.por_edad`) quede igual en los seis. Los edificios nuevos entran con la **maqueta procedural** y la señal de papel provisoria.
- **IA:** `produce`, `ia_edificios` y órdenes de obra de cada pueblo; `SimAI` ya construye por papel. `tests/salud_ia.gd` por pueblo.
- **Tutorial:** el Arte de la guerra y las lecciones que nombran dónde se entrena cada cosa (`tests/lecciones.gd`, `tests/tutorial_letra.gd`).
- **Pruebas:** las de la etapa 1, `autotest` con ventana (`--civ=guaranies --terreno=llano` y uno por pueblo tocado), `iconos`, `seleccion_pueblo`, los dos torneos.
- **Autor:** C-155 (establo y taller para todos).
- **Hecha (`proceso/127-produccion-comun`, D-045, hash de `test_determinism` igual, guardado versión 5).** Cuartel,
  campo de tiro, establo y taller con los números, la huella, la tecla y el ícono comunes en los seis (filas 14, 16–20
  y la empalizada de Ayutthaya de la 26). Cinco edificios nuevos con los modelos de la etapa 3 (no con la maqueta):
  campos de tiro de mapuches, Etiopía y Palmares y talleres del Tawantinsuyu, los mapuches y Palmares (C-155 a: el
  ariete común). Establo solo donde hubo caballo: corral, färäs bet (en la I, firma) y kraal en la casilla del establo.
  El tapyi se separa en leñera y granero; el mocambo deja de entrenar el flecheiro. No entraron: la empalizada inca (la
  pirca es su cerco, C-166) y las filas 37 y 38 (galgueros, defensores de Suan Phlu), que pasan a la etapa 4 porque la
  etapa conserva todas las unidades. La grilla por edad es igual en los seis, con una página «Más» para el panel que
  no alcanza (Etiopía en la I). **Medido** (torneos sin reloj, `proceso/122`): IA normal (180) pueblos 38–57 → **42–55
  %**; expertos (90) estilos 27–60 → **33–60 %**. Dos pases de balance con causa medida: el gult etíope (R8, Etiopía
  37 → 52 %) y el Aty guasu guaraní (R1, guaraníes expertos 67 → 56 %).

### Etapa 3 · La gramática de siluetas (arte) · M–L

- **Qué:** el kit de señales (Blender), su renglón por pueblo, la hoja de contacto de antes y después (los seis centros, cuarteles, campos de tiro y casas a distancia de juego), las re-siluetas que la señal sola no arregle y los 5–8 modelos nuevos.
- **Prueba de lectura:** el jugador nuevo (N) nombra el papel de 24 edificios recortados de la hoja (4 papeles × 6 pueblos), sin color del equipo. Meta: ≥ 90 % (hoy, a medir con la misma hoja).
- **Pruebas:** solo imagen, **el hash no cambia**; `civ_smoke`, `iconos`, `grilla`, `test_paleta`, autotest con ventana, FPS de `--demo=base_completa --perf`.
- **Autor:** aprobar la hoja de antes y después (es su ojo).
- **Hecha (`proceso/118-siluetas`, hash igual).** El kit de señales (`tools/murallas/senales.py` → `assets/generados/senales/senales.glb`: mástil, fogón, armero, dianas, cerco, grúa y cuatro pilas) entra por papel con la piel de cada pueblo (`data/arte_siluetas.json`, `src/game/senales.gd`) en los edificios de los seis y de los rivales. **Medido primero:** la prueba a ciegas pasó de 41 % a 87 % con la señal sola; lo que no se leía eran los campos de tiro que no existen (mapuches, Etiopía, Palmares). Re-siluetas hechas a mano en Blender (`tools/murallas/arquitectura_4.py`): 4 centros (la sala etíope de la IV, Palmares y Ayutthaya sin anillo, el lof con masa central), 4 cuarteles (nave larga), 3 campos de tiro (cobertizo abierto con patio), por reemplazo (`reemplazos`). Nuevos, listos para la etapa 2 (`nuevos`): 3 campos de tiro (M, E, Pa), 3 talleres (T, M, Pa: C-155 a pide taller para todos) y el establo guaraní (solo si la rama de la misión lo pide); los establos con caballo ya existían. Resultados y consultas en el proceso. El mercado (toldos) y el zócalo de los hitos quedan para otra tanda.

### Etapa 4 · Las firmas · M

- **Qué:** filas 10–13, 40, 43, 46–50 según C-149 a C-154, C-156 y C-157: juntar (andén, qollqa, tambo, barrios, saberes), sacar (taller de tejido, galgueros, sigilo, hoyo) y afinar cada firma para que **dé al menos tres planes** que ganen ≥ 40 % entre expertos (meta N13 de `diseno/32`).
- **Riesgo alto:** el Tawantinsuyu sin cumbi y Palmares sin oficios (si C-156 los saca) necesitan su riqueza de la mina común; se mide con `--civ=` antes del torneo.
- **Campañas:** las 4 referencias (qollqa, tambo, corral, mocambo) con `tests/campaign_smoke.gd`.
- **Pruebas:** todas las de la etapa 2 y los dos torneos; `tests/micro.gd` si se toca el sigilo.

### Etapa 5 · Que se lea (interfaz y relato) · S–M

- **Qué:** la pantalla de pueblos con «**Lo propio**»: las 3–5 firmas en una línea cada una (`seleccion` de cada pueblo); el contador de la firma en el observador (N12 de `diseno/32`); la ficha que marca qué es común y qué es propio; los consejos del tutorial.
- **Pruebas:** `seleccion_pueblo`, `menu_contraste`, autotest con ventana y captura.

**D:** «El orden es el de siempre: primero lo que se mide sin arte, después el arte, al final la lectura. En ningún momento hay un pueblo sin su edificio de producción.»

---

# 6. Consultas

En `proceso/CONSULTAS.md`, sección «Lo común y lo propio»:

- **C-148** · ¿Se aprueba el plan (P-007) y en qué orden?
- **C-149 a C-154** · Las firmas de cada pueblo (una consulta por pueblo).
- **C-155** · ¿Establo y taller para todos?
- **C-156** · ¿Cuántos motores de riqueza propios quedan?
- **C-157** · ¿Quién se queda con el sigilo?
- **C-158** · ¿Las maravillas pierden su efecto propio?
- **C-159** · ¿Los saberes repetidos pasan a tres saberes comunes con piel?
- C-150 incluye el lof; C-153, la cerca real como centro común y la fama frente a la mit'a como «recurso propio».

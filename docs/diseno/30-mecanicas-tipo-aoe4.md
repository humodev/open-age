# 30 · Mecánicas para aprender del AoE4

> **Pedido del autor (2026-12-06):** más mecánicas divertidas aprendidas del AoE4 («si tenemos murallas, podemos subir unidades a las murallas como en Age of Empires») y la sensación del combate: carga de caballería, formaciones que mantienen el paso y se sueltan al contacto, aceleración y frenado, el cuerpo a cuerpo que rodea al blanco en vez de hacer cola, y una falla vista en el juego: «cuando los enemigos chocan entre sí, se ve que se llevan por delante y empiezan a moverse de izquierda a derecha, completamente al azar y falso».
>
> **Quiénes:** el panel de siempre (`proceso/35`, `proceso/69`): **V**, veterano competitivo de AoE4, y **A**, analista de esports; y los **historiadores** de América Latina, África y Asia. Voces simuladas. Solo diseño: no se cambió código ni se corrió el juego. Proceso: `proceso/83-propuesta-mecanicas`. Consultas: C-128 a C-131.

## Cómo leer este documento

- Cada candidata tiene: **qué hace en el AoE4**, **cómo entra en Raíces** (y en qué pueblo), **chequeo histórico**, **valor** (diversión y competencia), **costo** (S, M o L, y qué toca: simulación, IA, interfaz, arte) y **recomendación**.
- Las reglas que ya estaban cerradas valen acá: la simulación en enteros y sin azar (`docs/06`), los números en `data/` (las cifras de este documento son puntos de partida para medir, no balance), **nada sagrado como mecánica** (ni machi, rewe ni foye; ni opy ni karai; nada religioso de Palmares; sin imagen del Buda; la unidad religiosa no pelea ni cura, D-034), sin combate naval (D-020) y la asimetría (D-003): una mecánica de un pueblo no se regala a todos.
- Al final, tres grupos: **hacer ya** (oleada 2, junto con la sensación de batalla), **después** y **no**.

## Lo que ya tenemos (no se repite)

Para no proponer dos veces lo mismo, lo que el AoE4 tiene y Raíces ya hizo:

| Del AoE4 | En Raíces |
|---|---|
| Campana del pueblo | `reglas.radio_campana`; la campana mira también los puestos de vigía (`proceso/69`) |
| Flechas por guarnición | `Sim` suma una flecha por cada alojado (centro, torre, fortaleza, puesto, hito de guerra) |
| Puesto avanzado (outpost) | Puesto de vigía junto a los almacenes (C-115) |
| Monjes que toman sitios sagrados | La unidad de los sitios, que no pelea ni cura (D-034, C-124) |
| Auras de los hitos (influencia) | `reglas.aura_hito`: economía (+recolección) y militar (cura y combate desde la III) |
| Ovejas y venados, carnear en cadena | Rebaño propio por pueblo (llama, chilihueque, buey, cerdo, búfalo), manadas de venados, carne en cadena |
| Empacar (mongoles) | La corte en marcha de Etiopía (`_cmd_pack`) y el modo nómade (`docs/diseno/28`) |
| Casa de la Sabiduría (alas a elección) | Bifurcación misión o monte guaraní (D-019), barrios extranjeros de Ayutthaya, corte etíope |
| Bosques de sigilo | Sigilo y emboscada de mapuches, guaraníes y Palmares (`modulos.sigilo`) |
| Comercio | Mercados neutrales y comerciante (`proceso/33`) |
| Atacar el suelo, asedio esquivable | D-031 |
| Veteranos y élite | Mejoras por línea en la III y la IV (D-035) |
| Formación con marcha común | `SimGroups`: velocidad del más lento, orden por función, el ancla se planta en combate |

---

# Parte A · La sensación de batalla

## A1. Los enemigos que «se llevan por delante» y bailan de izquierda a derecha (falla)

**Qué hace el AoE4.** Dos frentes que chocan se frenan en contacto: el cuerpo a cuerpo se para al alcance de su blanco y mira al blanco; nadie se corre de costado por esquivar a un enemigo.

**Diagnóstico** (leído en `src/sim/sim.gd → _separate`, `proceso/60` y `src/game/world_view.gd`). Son cinco causas que se suman:

1. **El esquive «de frente, cada uno por su derecha» vale también entre enemigos.** En `_separate`, si las dos unidades se movieron en el último tick y sus pasos van en contra (`mv_x·mv_x' + mv_y·mv_y' < 0`), cada una se corre `lado_pct` (60 %) de su empujón hacia su derecha. Se pensó para dos aliados que se cruzan en un camino (`proceso/60`). Pero dos enemigos que se persiguen para pegarse **siempre** caminan de frente: cada uno se corre a su derecha, y los dos quedan girando uno alrededor del otro como un molinete.
2. **El signo cambia en cada pasada.** El perseguidor recalcula el paso hacia el blanco, que ya se corrió de costado; su paso nuevo apunta a otro lado y «su derecha» cambia. Con muchos pares en el montón, cada unidad suma desvíos de signo distinto según con quién choque ese tick: el resultado es un vaivén de izquierda a derecha que parece al azar (es determinista, pero no tiene intención).
3. **Sacudones a 5 por segundo.** `separacion_cada_ticks` es 2 y el empujón se multiplica por 2 en la pasada: la corrección llega de a saltos, que la interpolación de la vista convierte en tirones.
4. **El que ya pelea es empujado sin descanso.** El anclado (al alcance de su blanco) pesa 15/85 contra el que llega: los que llegan atrás se deslizan por el frente, pero el frente igual recibe el 15 % de cada choque, de todos lados.
5. **La vista gira hacia el empujón.** En `world_view.gd` (cerca de la línea 2713) la figura mira hacia donde se movió **antes** de mirar al blanco: cualquier desplazamiento de más de unos milímetros, aunque sea un empujón de costado, la da vuelta y le suma pasos de caminar. Un soldado parado peleando, empujado a la izquierda y después a la derecha, gira y «camina» de un lado al otro: eso es lo que se ve «falso».

**Arreglo propuesto** (todo en `reglas.movimiento.separacion`, entero y en orden de id):

- **Esquive lateral solo entre aliados** del mismo equipo. Entre enemigos, solo el empuje radial (de centro a centro), y nunca de costado si alguno de los dos tiene al otro de blanco o está en orden de ataque.
- **Contacto entre enemigos:** una tolerancia propia más ancha (`tolerancia_enemigo`) para que dos que se pegan no se empujen; el que llega se para al alcance, no adentro del otro.
- **Mano fija por par:** cuando sí hay esquive (aliados), el lado lo decide el par (el de id menor va a la derecha de su marcha y el otro a la izquierda) y se guarda unos ticks (`esquive_mantiene_ticks`). Así el signo no cambia de una pasada a otra.
- **El que pelea no se corre:** el anclado con blanco vivo pesa como un edificio chico (casi todo el empujón va al otro), salvo que lo empuje un aliado que pasa.
- **Separación de a un tick** con la mitad del empujón, o mantener el cada 2 y que la vista suavice (medir cuál cuesta menos en el `bench`).
- **Vista:** en combate (orden de ataque o anclado con blanco), la figura **mira siempre al blanco**; un desplazamiento que no viene de un paso propio (`mv_tick` distinto del tick) no gira la figura ni suma pasos de caminar (se desliza, como en el AoE4).
- **Medir:** caso nuevo `choque_frontal_40` en `tests/movimiento_qol.gd` (20 contra 20 de cuerpo a cuerpo que se cruzan): cuántas veces por segundo cambia de signo el desplazamiento de costado de cada unidad respecto de su blanco, y cuánto se mueve el que ya pelea. Meta: el vaivén lateral cerca de cero sin subir el tiempo hasta el primer golpe.

**Valor.** Diversión: alto (es lo primero que se ve en una pelea). Competencia: medio (menos persecuciones que recalculan, peleas más legibles).
**Costo.** M. Simulación (`_separate`, el hash cambia) y vista (giro); sin IA ni arte.
**Recomendación:** **hacer ya**, primero de todo. No necesita consulta: es una falla.

> **Aplicada (2026-12-07, `proceso/84-batalla-sensacion`).** Como se propuso, con dos cambios: la mano fija del par no se guarda en ticks (`esquive_mantiene_ticks`), sale de la geometría (cada uno a un lado de la recta que los une, el de id menor siempre al mismo), así que no cambia de una pasada a otra; y la separación corre en cada tick con la mitad del empujón (+0,9 ms en el `bench`). En `choque_frontal_40` el vaivén de costado bajó de 72,6 a 9,2 cambios por unidad y minuto, y lo que se mueve el que ya pelea de 10,9 a 2,5 milésimas por tick, con el primer golpe a los 9,0 s como antes.

## A2. El cuerpo a cuerpo rodea al blanco en vez de hacer cola

**Qué hace el AoE4.** Cada unidad de cuerpo a cuerpo busca un lugar libre alrededor de su blanco; si el blanco está rodeado, busca otro blanco cercano. Por eso un grupo chico de infantería es envuelto y una línea de lanceros no se puede atravesar de a uno.

**Hoy en Raíces.** `_do_attack` va recto al blanco (`_approach` con el alcance). Los que no llegan quedan atrás, se empujan y recalculan (la causa 4 de A1).

**Cómo entra.** Común a todos (es una regla del combate, no de un pueblo). Cada blanco tiene un anillo de **puestos** según su radio y el de los atacantes (8 a 12 puestos, ángulos en una tabla entera, sin trigonometría). Al acercarse, el atacante toma el puesto libre más cercano a él (reserva por blanco, en orden de id); si no queda ninguno, en un radio corto toma otro blanco del mismo tipo (`blancos` ya tiene la prioridad); si no hay, espera en el segundo anillo. Los montados ocupan dos puestos. Los edificios usan los puestos de su borde (ya existe el acercamiento al borde de `proceso/60`).

**Chequeo histórico.** Nada que revisar.
**Valor.** Diversión: alto (las peleas se ven como batallas). Competencia: alto (rodear y no dejarse rodear, el valor del choque en el flanco).
**Costo.** M. Simulación (ataque y separación; atención al `bench`: una reserva por blanco y sin A* nuevo); IA sin cambios; vista nada.
**Recomendación:** **hacer ya**, con A1.

> **Aplicada (2026-12-07, `proceso/84`).** Anillo de 6, 8 o 12 puestos según el radio del blanco (`reglas.movimiento.rodear`), reserva del más cercano en orden de turno, dos puestos para montados y elefantes, segundo anillo de espera y cambio de blanco a uno con lugar si el blanco lo eligió la unidad. En `rodear_12` (12 guerreros contra 3 lanceros quietos) pegan los 12 (antes 5) y hasta 4 a un mismo blanco (antes 2).

## A3. Formaciones que mantienen el paso y se sueltan al contacto

**Qué hace el AoE4.** El grupo marcha a la velocidad del más lento y en orden (choque adelante, distancia atrás). Con orden de ataque en movimiento, al ver al enemigo **se suelta**: los rápidos salen a su velocidad, la distancia se para a su alcance; después del combate, vuelve a formar.

**Hoy en Raíces.** La marcha común y el orden por función ya están (`SimGroups`), y el ancla se planta mientras alguien pelea. Lo que falta: el que entra en combate pelea solo, mientras el resto del grupo sigue tratando de ocupar su lugar y espera al ancla; con orden de mover, el grupo atraviesa la pelea sin soltarse.

**Cómo entra.** Común. Con ataque en movimiento, cuando el primero ve a un enemigo militar (o el grupo recibe un golpe), **se suelta todo el grupo a la vez**: el choque y la línea van a su velocidad (y con A4, cargan), la distancia avanza hasta su alcance contra el enemigo más cercano y se queda detrás de los propios, el asedio se queda atrás. Con la calma (`combate_calma_ticks`), los vivos vuelven a formar alrededor del ancla y siguen. Con orden de mover (no de atacar) no se sueltan: retirada limpia.

**Valor.** Diversión: alto. Competencia: alto (la orden de mover sirve para retirarse y la de atacar para entrar; el que choca de flanco gana).
**Costo.** S–M. Simulación (`SimGroups`); IA nada (ya usa ataque en movimiento).
**Recomendación:** **hacer ya**.

> **Aplicada (2026-12-07, `proceso/84`).** `SimGroups.soltar_contacto` (`reglas.grupo.suelta`): con ataque en movimiento, el primero que ve a un enemigo (o el que recibe un golpe) suelta a todo el grupo y cada uno toma su blanco y va a su velocidad; con orden de mover no se suelta. Después de la pelea cada uno sigue suelto hacia el destino; vuelve a formar con una orden nueva. En `formacion_suelta` todos pelean en el mismo tick del contacto (antes, nunca) y el primer golpe del guerrero llega a los 14,8 s (antes 36,7). Para la carga (A4) y la aceleración (A5) quedan los ganchos `Sim._al_contacto` y `Sim.paso_vel`.

## A4. Carga de caballería

**Qué hace el AoE4.** La caballería pesada (caballeros, lanceros) hace un **ataque de carga**: si llega corriendo desde más allá de una distancia mínima, el primer golpe pega de más (y en algunos casos da un bono de ataque por unos segundos); después pelea normal. Se recarga en unos 10 s fuera de combate: el buen jugador retira y vuelve a cargar. Los lanceros la frenan.

**Cómo entra.** En los montados de choque de los pueblos que los tienen: **mapuches** (kona montado, weichafe montado), **Etiopía** (jinete noble, jinete oromo aliado), **guaraníes** (caballería de las misiones, desde la III), **Tawantinsuyu** (jinete de Manco, tardío) y **Ayutthaya** (elefante de guerra *chang suek*: en lugar del golpe de más, un **pisotón** que reparte el daño entre los que están en un radio chico). **Palmares no tiene montados** y no carga: su respuesta son los estrepes y el *sanguar*. Regla: si la unidad recorrió al menos una distancia en línea casi recta hacia su blanco y la carga está lista, el primer golpe suma un porcentaje; la carga se recarga en N ticks sin pelear. **Contrajuego:** el lancero que recibe la carga de frente la anula y le devuelve un golpe (pasivo, sin botón). Visual: lanza baja, galope y polvo al pegar.

**Chequeo histórico.** Plausible en los cinco. La caballería mapuche del siglo XVII y la etíope están bien documentadas; la de Manco Inca tras 1536 y la de las misiones son de la época [verificar en las fichas]. El elefante de guerra siamés, documentado en las guerras con Birmania [verificar]. Nada sagrado. **Cuidado:** el elefante del rey (*chang luang*) es de ceremonia y de rango, no se le da el pisotón.
**Valor.** Diversión: muy alto (el momento más vistoso de una pelea). Competencia: alto (micro de retirar y recargar; el lancero gana un rol claro).
**Costo.** M. Simulación (entero: distancia recorrida y un contador por unidad), datos por unidad (`carga` en `unidades.json` y en las civs), vista (pose de carga) y un poco de IA (que la experta retire y vuelva a cargar).
**Recomendación:** **hacer ya**. Consulta **C-128** (quiénes cargan y si el elefante pisotea).

> **Aplicada (2026-12-10, `proceso/97`, C-128 a).** Carga por distancia en línea casi recta (3 casillas) y 10 s sin pelear, +10 a +12 al primer golpe; el lancero plantado la anula y devuelve un golpe; el elefante de guerra pisotea (60 % de su golpe en una casilla alrededor). Lanza baja en la carrera, polvo y golpe fuerte al chocar.

## A5. Aceleración, frenado y giro

**Qué hace el AoE4.** Casi todas las unidades arrancan y frenan rápido; la caballería y sobre todo los elefantes tardan más en acelerar y en girar. A pie, el arquero puede pegar y moverse sin castigo (el *micro* de la distancia).

**Cómo entra.** Velocidad actual entera por unidad, que sube hacia la máxima una fracción por tick y baja al frenar o al girar fuerte. Si vale para todas, el micro de la distancia (pegar, correr, pegar) se vuelve torpe; si vale solo para montados y elefantes, la carga (A4) pide espacio para tomar velocidad y el elefante se siente pesado sin tocar el resto.

**Valor.** Diversión: medio-alto (peso de las unidades grandes). Competencia: medio; mal hecha, empeora el control.
**Costo.** M. Simulación (todo el movimiento: el hash cambia, y `movimiento_qol` hay que volver a pasarla), vista (la animación ya sigue a la distancia recorrida).
**Recomendación:** **hacer ya**, solo montados y elefantes (por defecto). Consulta **C-129**.

> **Aplicada (2026-12-10, `proceso/97`, C-129 b, la elegida por el autor: todos).** A pie casi inmediata (60 % por tick), montados (20 %) y elefantes (14 %) más pesados, con giro y frenado. `movimiento_qol --estricto` OK.

---

# Parte B · Murallas, defensa y asedio

## B1. Gente sobre la muralla

**Qué hace el AoE4.** Sobre los muros de piedra se puede subir gente (por las torres y las puertas). Arriba, la distancia tiene +1 de alcance, recibe 25 % menos daño de la distancia y 50 % menos del asedio, y no la alcanza el cuerpo a cuerpo de abajo. Las empalizadas no se suben. Las torres de asedio sirven para tomar el muro sin romperlo.

**Cómo entra.** Los pueblos con muro de piedra: **Tawantinsuyu** (*pirca*), **Etiopía** (muro de la amba) y **Ayutthaya** (*kamphaeng*). Tres formas, de menos a más costo:

- **a) Adarve como guarnición visible** *(por defecto)*. Cada tramo de muro tiene lugar para unos pocos. Se sube con la orden de alojarse (clic derecho en el tramo); arriba la gente **se ve** (de pie en el muro), tira con los bonos del AoE4 y solo la alcanzan la distancia y el asedio. Para pasar de un tramo a otro, se camina por el muro: la simulación lo resuelve como un viaje por la cadena de tramos unidos, a velocidad de marcha, sin un segundo mapa de caminos. Si el tramo cae, bajan con daño.
- b) Un segundo plano pisable arriba de los muros, con su propio A*: lo más fiel y lo más caro.
- c) Solo un bono de cobertura a la distancia pegada al muro, del lado de adentro.

**Los de empalizada** (mapuches, guaraníes y Palmares) no suben: sus cercas, como en el AoE4, no tienen adarve. Pero sí pueden tener **tiro desde la cerca**: la distancia propia pegada a la empalizada, del lado de adentro, recibe menos daño de la distancia. Va bien con la *cerca con estrepes* de Palmares y la *trinchera de tacuara* guaraní.

**Chequeo histórico.** Plausible: honderos sobre pircas en las fortalezas andinas, la defensa del muro de una amba, artillería y tiradores sobre las murallas de Ayutthaya; el sitio de la Cerca do Macaco (1694) se defendió con tiradores tras la cerca [verificar todos en las fichas]. Nada sagrado.
**Valor.** Diversión: alto (es lo que pidió el autor; se ve). Competencia: alto: la muralla deja de ser solo un tapón y pide asedio o ingenieros (B2); cuidado con la tortuga (56 % entre expertos): el bono va en datos y se mide.
**Costo.** M con la forma a): simulación (guarnición en tramos y viaje por la cadena), IA (la tortuga sube distancia al muro cuando la atacan), interfaz (botón y figura arriba), arte (posición de la gente sobre las piezas modulares de `proceso/64`). La b) es L.
**Recomendación:** **hacer ya**, forma a). Consulta **C-130**.

> **Aplicada (2026-12-10, `proceso/97-murallas-asedio-carga`, C-130 a).** Adarve visible en muralla, puerta y torre de piedra (2, 2 y 3 lugares): se sube con clic derecho, se camina por la cadena de tramos (búsqueda en anchura sobre los tramos propios, sin otro mapa de caminos), la distancia tira +1 casilla y recibe 75 % de la distancia y 50 % del asedio, el cuerpo a cuerpo de abajo no la alcanza y el de arriba defiende la puerta. Los de empalizada tienen tiro desde la cerca. La IA sube su distancia cuando la atacan. En el muro de Ayutthaya, 8 arqueros arriba le ganan a 8 de abajo (2 vivos y los 8 rivales muertos; abajo, 0 vivos y 4 muertos).

## B2. Ingenieros de asedio: armar el asedio en el campo

**Qué hace el AoE4.** Una mejora de la II («Ingeniería de asedio») deja que la infantería arme arietes y torres de asedio en el campo, con madera, sin taller. Es la base de los ataques de la II contra torres y murallas, y de la respuesta a una base amurallada.

**Cómo entra.** Hoy el ariete y la catapulta salen del taller. Propuesta: mejora común de la II que deja que la **infantería** (no la distancia ni los montados) arme **el ariete de su pueblo** en el campo: es una obra como un edificio chico, con madera, que suman a la vez varios soldados. Lo del asedio de cada pueblo se respeta: los incas no tienen ariete (su «ariete» es el hondero de piedra caliente) y el cañón de tacuara guaraní no es una obra de campo, así que en esos dos la mejora arma otra cosa: por defecto, un **mantelete** (escudo grande de madera o tacuara que cubre de las flechas a los que van detrás; en los Andes, los escudos grandes de los asaltos a las pukaras [verificar]), o no está (a decidir en la consulta). Palmares, sin asedio propio, puede armar el ariete común o seguir con el saqueo.

**Chequeo histórico.** El ariete improvisado en el campo es plausible en Etiopía y Ayutthaya; en el mundo andino no hay arietes documentados [verificar]: no se inventa uno.
**Valor.** Diversión: alto. Competencia: muy alto: es el contrajuego a la tortuga y a las torres más fuertes de C-118, y abre el ataque temprano a la base.
**Costo.** M. Simulación (obra puesta por soldados, no por aldeanos), IA (rush y castillo rápido la usan contra torres y muros), interfaz (botón en la grilla del soldado), arte (la obra del ariete en etapas, ya existe el andamio de `proceso/71`).
**Recomendación:** **hacer ya**. Consulta **C-131**.

> **Aplicada (2026-12-10, `proceso/97`, C-131 a).** Mejora *Ingeniería de asedio* (II, cuartel). La infantería de a pie arma el ariete de campo (150 de madera, 15 s con cuatro) o, incas y guaraníes, el mantelete, que cubre de las flechas a los que van detrás (con la puerta cayendo a los mismos 49 s, llegan 5 de 6 guerreros en lugar de 1, con 350 de daño en lugar de 794). Entró junto con B1. La IA la usa contra bases amuralladas.

## B3. Emplazamientos en torres y muros

**Qué hace el AoE4.** Cada torre se mejora con una pieza: aspilleras (más flechas), espringalda (contra el asedio), cañón, aceite hirviendo (contra el que pega al pie).
**Cómo entra.** Hoy hay `aspilleras` (flechas por andanada). Una pieza a elegir por torre, distinta por pueblo: Ayutthaya, cañón portugués; Tawantinsuyu, galgas (piedras que se echan rodando desde lo alto, de las crónicas [verificar]); Etiopía, pieza ligera de la alianza.
**Valor.** Medio; suma a la tortuga, que ya está en su techo.
**Costo.** M (simulación chica, arte por pieza, interfaz).
**Recomendación:** **después**, cuando B1 y B2 estén medidos.

## B4. Torres de asedio

**Qué hace el AoE4.** Una torre rodante que se arrima al muro y descarga gente arriba.
**Cómo entra.** Solo tiene sentido con B1, y pide B1 b) (gente que camina arriba) o una regla especial.
**Costo.** L. **Recomendación:** **después** (o nunca, si B1 queda en la forma a).

## B5. Antorchas contra edificios

**Qué hace el AoE4.** Toda unidad tiene un ataque de antorcha contra edificios, de daño fijo, con el que se queman casas y almacenes; la distancia se acerca y usa la antorcha en lugar de tirar.
**Cómo entra.** Hoy cada unidad pega a los edificios con su ataque y sus contadores; los incendiarios mapuches tienen el fuego como especialidad. Una antorcha común le daría a todos un daño parejo a edificios, legible, y la distancia dejaría de bajar edificios de lejos. Riesgo: le resta lo propio a los incendiarios; habría que dejarles el bono de material.
**Valor.** Medio (claridad del saqueo; ayuda al hostigador, que ya está alto).
**Costo.** S–M (simulación y vista; la antorcha ya existe como arma en `arte_animaciones.json`).
**Recomendación:** **después**; primero revisar en datos cuánto pega hoy la distancia a los edificios.

> **Propuesta aplicada por defecto (2026-12-10, `proceso/97`, C-135, para que el autor la confirme).** Antorcha para todo el cuerpo a cuerpo, montados incluidos, pareja por edad y según el material (la madera arde entera, la piedra al 55 %, los muros de piedra no arden); el aldeano quema el asedio. Los incendiarios conservan su bono. Ver la nota en C-135.

## B6. Red de fortalezas (el bono defensivo de la alarma)

**Qué hace el AoE4.** Los ingleses: con enemigos cerca, sus unidades junto al centro, las torres y los castillos atacan más rápido.
**Cómo entra.** Es la respuesta que le falta al acoso (el hostigador sigue en 63 % y mata 31,5 aldeanos, `proceso/69`). Para un pueblo, no para todos: **Tawantinsuyu**, la red de *pukaras* y el aviso de los *chaskis* (el sistema de postas y mensajeros está documentado [verificar]): con la campana o el aviso de un puesto, la tropa y los aldeanos junto a sus pukaras y torres pegan más rápido por unos segundos.
**Valor.** Competencia: alto (contrajuego al acoso). Diversión: medio.
**Costo.** S (simulación y un ícono de estado).
**Recomendación:** **después**, prioridad alta: entra con la próxima ronda de balance, no con la sensación de batalla.

---

# Parte C · Gente, curación y sitios

## C1. Reliquias en el monasterio

**Qué hace el AoE4.** Los monjes recogen reliquias y las guardan en el monasterio, que da oro por minuto; ganar por reliquias es una de las condiciones.
**Chequeo histórico.** Hace de un objeto sagrado una moneda. Las reglas cerradas lo prohíben, y en los seis pueblos el equivalente (objetos del culto andino, tabot etíope, imágenes del wat, lo sagrado mapuche, guaraní o de Palmares) es más delicado que una reliquia europea.
**Recomendación:** **no**. Lo que queda del AoE4 ya está: los sitios y la unidad que los toma (D-034).

## C2. Curación

**Qué hace el AoE4.** El monje cura a la tropa; algunas mejoras aceleran la cura.
**Cómo entra.** Nuestra unidad religiosa **no cura** (D-034) y el saber de los remedios ya es mejora (*lawen*, *pohã ñana*). Alternativa sin lo sagrado: **descanso en el campamento**, que la tropa fuera de combate se cure despacio junto a un edificio militar propio. La cura del aura militar de los hitos ya hace algo parecido.
**Valor.** Medio (premia retirar a los heridos).
**Costo.** S.
**Recomendación:** **después**.

## C3. Eruditos que aceleran las mejoras (Delhi)

**Qué hace el AoE4.** Los eruditos alojados en la mezquita aceleran las investigaciones de Delhi.
**Cómo entra.** No con religiosos (la mezquita, el wat o el monasterio como fábrica de ciencia mezcla lo sagrado). Sí con oficios: los *khipukamayuq* incas, que llevaban las cuentas en los *khipu*, alojados en la *qollqa* o en la escuela, aceleran las mejoras de economía [verificar]; es un buen motor para la escuela de la IV (`docs/diseno/27`, §1.3).
**Valor.** Medio (asimetría); bajo en competencia.
**Costo.** S–M.
**Recomendación:** **después**, como saber inca.

## C4. Veteranía por bajas

**Qué hace el AoE4.** En general no la hay: la veteranía se compra. Solo los héroes (Juana de Arco) suben de nivel con las bajas.
**Cómo entra.** Para todas, no (bola de nieve y menos legibilidad). Para los **capitanes con nombre** sí puede ser: el *capitão de mocambo* de Palmares y el jinete de Manco suben uno o dos niveles con lo que hacen en el campo.
**Valor.** Diversión: medio-alto (un héroe que se cuida). Competencia: medio.
**Costo.** M (simulación, interfaz con el nivel, IA que lo cuide).
**Recomendación:** **después**, solo para capitanes.

## C5. Tambores de guerra (mehter otomano)

**Qué hace el AoE4.** Una unidad de apoyo con tambores da velocidad o armadura a la tropa cercana.
**Cómo entra.** Etiopía: el *negarit*, tambor real de guerra que marcaba la marcha del ejército del rey [verificar]. Ojo: el tambor en Palmares o en lo guaraní puede ser de uso ritual; ahí no.
**Valor.** Medio.
**Costo.** M (unidad nueva, arte, aura).
**Recomendación:** **después**, solo Etiopía y con la consulta de su comunidad.

---

# Parte D · Economía y mapa

## D1. Arreo de animales con el explorador

**Qué hace el AoE4.** El explorador encuentra ovejas y las trae caminando a la base; también carga el venado cazado.
**Cómo entra.** Hoy los animales se reclaman por cercanía. Con el arreo, el explorador que pasa junto a un animal suelto lo suma a una fila que lo sigue (como en el AoE4), y al dejarlo junto a un centro queda reclamado. El *chaski*, el *werken*, el *baqueano* lo hacen igual. Encaja con el arreo de ganado mapuche, que ya existe como saqueo (`modulos.arreo`).
**Valor.** Diversión: alto en el arranque (el explorador tiene trabajo). Competencia: medio (robar animales del rival).
**Costo.** S (simulación chica y un estado del animal; la IA ya mueve al explorador).
**Recomendación:** **después**, la primera de la lista si sobra tiempo en la oleada.

## D2. Recompensa por caza (Rus)

**Qué hace el AoE4.** Los rus ganan oro al cazar animales salvajes.
**Cómo entra.** **Guaraníes**: el monte da riqueza a quien caza en él (la caza del monte, ligada al *ka'aguygua*). Pero ojo: el pueblo ya tiene motor (obra colectiva, yerba). Puede ser un saber.
**Valor.** Medio (asimetría, mapa con más motivo).
**Costo.** S.
**Recomendación:** **después**, como saber guaraní a pensar con su ficha.

## D3. Pesca de orilla

**Qué hace el AoE4.** Peces en la orilla que juntan los aldeanos; los botes pescan en el agua profunda.
**Cómo entra.** Sin barcos (D-020), solo de orilla: bancos de peces en los ríos que juntan los aldeanos, con más rendimiento para Ayutthaya (los *khlong*) y los guaraníes (carga junto al río, ya existe). La animación de pescar ya está (`proceso/71`).
**Valor.** Medio (mapas de río con decisión).
**Costo.** M (recurso nuevo, generador de mapas, arte del banco de peces, IA).
**Recomendación:** **después**.

## D4. Ovoo mongol (piedra que duplica la producción)

**Qué hace el AoE4.** Un sitio de piedra que, con piedra, deja producir dos unidades por una.
**Chequeo histórico.** El ovoo es un altar. Los equivalentes (la *apacheta* andina, el *rewe*) son sagrados.
**Recomendación:** **no**.

## D5. Cola automática de producción

**Qué hace el AoE4.** Un edificio puede repetir la unidad en cola sin parar mientras alcancen los recursos.
**Cómo entra.** Común, de comodidad: clic con una tecla en el botón de la unidad lo deja repitiendo (marca en el botón). La IA no lo necesita.
**Valor.** Comodidad alta para el jugador del día a día; bajo en competencia (los buenos lo usan igual).
**Costo.** S (una orden nueva en la simulación, interfaz).
**Recomendación:** **después**, barata: puede entrar en cualquier oleada de interfaz.

## D6. Monte cerrado para todos (bosques de sigilo)

**Qué hace el AoE4.** Algunos bosques esconden a cualquiera que esté adentro.
**Cómo entra.** Rompe la asimetría: el sigilo es lo propio de mapuches, guaraníes y Palmares.
**Recomendación:** **no**.

---

# Parte E · Habilidades de campo

## E1. Estacas en el campo (los arqueros ingleses)

**Qué hace el AoE4.** Los arqueros largos clavan una empalizada de estacas que frena a la caballería.
**Cómo entra.** **Palmares**: los *lanceiros* (o la *guarnição da cerca*) siembran **estrepes** donde están; frenan y lastiman a lo que pasa. Es el contrajuego natural a la carga (A4) del pueblo sin caballería. El fojo con estrepes ya existe como edificio.
**Chequeo histórico.** Los estrepes y fojos en la defensa de los mocambos están en las fuentes [verificar en la ficha]. Nada sagrado.
**Valor.** Alto en asimetría y contrajuego.
**Costo.** M (habilidad con recarga, pieza en el suelo, IA).
**Recomendación:** **después**, inmediatamente tras la carga.

## E2. Ariete con gente adentro

**Qué hace el AoE4.** La infantería se mete en el ariete para cubrirse de las flechas y sale al romperlo.
**Cómo entra.** Va con B2.
**Costo.** S (la guarnición en unidades ya existe por la canoa).
**Recomendación:** **después**, con B2.

---

# Los grupos

## Hacer ya (oleada 2, junto con la sensación de batalla)

| Orden | Mecánica | Costo | Consulta |
|---|---|---|---|
| 1 | **A1** · ✔ aplicada (`proceso/84`) · Arreglar el baile entre enemigos (esquive solo entre aliados, mano fija, el que pelea no se corre, la vista mira al blanco) | M | — (es una falla) |
| 2 | **A2** · ✔ aplicada (`proceso/84`) · El cuerpo a cuerpo rodea al blanco (puestos alrededor) | M | — |
| 3 | **A3** · ✔ aplicada (`proceso/84`) · Formación que se suelta al contacto y vuelve a formar | S–M | — |
| 4 | **A4** · ✔ aplicada (`proceso/97`) · Carga de caballería, con el lancero que la frena y el pisotón del elefante | M | **C-128** |
| 5 | **A5** · ✔ aplicada (`proceso/97`) · Aceleración, frenado y giro (por defecto, solo montados y elefantes) | M | **C-129** |
| 6 | **B1** · ✔ aplicada (`proceso/97`) · Gente sobre la muralla (adarve visible) y tiro desde la cerca | M | **C-130** |
| 7 | **B2** · ✔ aplicada (`proceso/97`) · Ingenieros de asedio: la infantería arma el ariete en el campo | M | **C-131** |

Orden de trabajo: A1, A2 y A3 juntas (tocan lo mismo: `_separate`, `_do_attack`, `SimGroups`) y se miden con `movimiento_qol` (caso nuevo de choque frontal) y el `bench`; después A4 y A5; después B1 y B2 con un torneo de expertos dirigido (`--con=tortuga,rush,fast_castle`). Torneo grande, uno al final de la oleada (por hito, no por cambio).

**V:** «La carga y el rodeo son lo que hace que una pelea del AoE4 se lea en una repetición. Sin A1, todo lo demás se ve mal.»
**A:** «B2 es la que más mueve la competencia: hoy la tortuga no tiene un rompe-muros temprano. B1 sin B2 la haría más fuerte; tienen que entrar juntas.»

## Después

- **B6** Red de pukaras (Tawantinsuyu), contra el acoso: prioridad alta, con la próxima ronda de balance.
- **D1** Arreo con el explorador: la primera si sobra tiempo.
- **E1** Estrepes de Palmares (contrajuego a la carga).
- **D5** Cola automática.
- **E2** Ariete con gente adentro.
- **B3** Emplazamientos en torres.
- **B5** Antorcha común.
- **C2** Descanso en el campamento.
- **C4** Veteranía de los capitanes.
- **C3** Khipukamayuq.
- **D2** Caza del monte guaraní.
- **D3** Pesca de orilla.
- **C5** *Negarit* etíope (con consulta a su comunidad).
- **B4** Torres de asedio (solo si B1 pasa a la forma b).

## No

- **C1** Reliquias: un objeto sagrado como moneda.
- **D4** Ovoo: un altar como edificio de producción.
- **D6** Monte cerrado para todos: le quita lo propio a tres pueblos.
- Veteranía por bajas para todas las unidades (C4 general).

## Fuentes del AoE4

- Muros de piedra: bonos de la gente arriba (+1 de alcance, −25 % de la distancia, −50 % del asedio) y emplazamientos: [aoe4world, muro de piedra](https://aoe4world.com/explorer/buildings/stone-wall), [Wiki: Emplacement](https://ageofempires.fandom.com/wiki/Emplacement), [Wiki: Update 12.0.1974](https://ageofempires.fandom.com/wiki/Update_12.0.1974).
- Carga de caballería: [Wiki: Attack (AoE4)](https://ageofempires.fandom.com/wiki/Attack_(Age_of_Empires_IV)), [aoe4world, caballero](https://aoe4world.com/explorer/civs/french/units/knight), [aoe4world, caballero real](https://aoe4world.com/explorer/units/royal-knight).
- Ingeniería de asedio: [aoe4world, Siege Engineering](https://aoe4world.com/explorer/technologies/siege-engineering), [Wiki: Battering Ram (AoE4)](https://ageofempires.fandom.com/wiki/Battering_Ram_(Age_of_Empires_IV)).
- Los demás (rus, mongoles, Delhi, abasíes, ingleses, campana, ovejas): `docs/diseno/investigacion-aoe4/01-catalogo-mecanicas-civs.md` y `docs/diseno/jugabilidad/01-referencia-aoe4.md`.

# Consultas

Preguntas concretas para el autor. Contestá debajo de cada una, en la línea **Respuesta:**, con una letra o una palabra. Se revisan en cada push.

Mientras no haya respuesta, sigo con la opción marcada como *(por defecto)*.

Para contestar con opciones y texto libre: [página de consultas](https://claude.ai/artifact/9XkC658pZ5XkWG6v8VWfVW) (privada; la arma `tools/consultas_html.py` → `proceso/consultas.html`). Lo que elijas ahí se guarda y se pasa a este archivo.

---

### C-01 · Nombre del juego (A-005)
a) Proyecto Sur *(por defecto)* · b) Tierra Adentro · c) Raíces · d) Otro: escribilo

**Respuesta:** c) **Raíces** (2026-11-13). Aplicado: el juego se llama Raíces en el menú, el proyecto, el README y los documentos (D-029).

### C-02 · Civilizaciones nuevas
Elegí Quilombo dos Palmares (Brasil) y Ayutthaya (Siam). ¿Te van?
a) Sí *(por defecto)* · b) Cambiar Palmares por tupinambá · c) Cambiar Ayutthaya por maratas (India)

**Respuesta:** a) Están bien (2026-11-13).

### C-03 · Imágenes generadas por IA
Para retratos y láminas de campaña puedo usar generación de imágenes, o quedarme con arte procedural y libre (CC0).
a) Solo procedural y CC0 *(por defecto)* · b) Generadas por IA, marcadas como tales

**Respuesta:** b, con Meshy (respondido en el chat el 2026-11-13). Se usa con un tope de unos 400 créditos; ver C-05.

### C-04 · Música
Si no aparece música libre que suene a estas regiones:
a) Solo ambiente y efectos, sin música *(por defecto)* · b) Música procedural simple generada por el juego

**Respuesta:** "Consigamos lo que podamos". Se busca más música libre que suene a cada región; el autor va a opinar cuando escuche lo que hay.

### C-05 · Presupuesto de Meshy
El saldo (1.442 créditos) se comparte con apex-open. Usé hasta unos 400: láminas de civilización y de campaña, más los modelos 3D clave. ¿Gasto más para modelar todas las unidades y edificios?
a) No, con eso alcanza *(por defecto)* · b) Sí, hasta ___ créditos más

**Respuesta:** "Gastá lo necesario, de la forma más eficiente posible; los créditos se renuevan una vez al mes" (2026-11-13).

### C-06 · ¿Terreno ahora o cerrar pendientes?
a) Arrancar ya con el plan de terreno y mapas (`docs/10`) · b) Cerrar antes balance e IA

**Respuesta:** a) "Continuá acorde al plan con todo el trabajo" (2026-11-13). Etapa 10 en `proceso/`.

### C-07 · ¿Aceptamos música con licencia CC BY-SA?
Hay buenas grabaciones de siku y sikuri para Tawantinsuyu en Wikimedia, pero son CC BY-SA. Esa licencia obliga a dar crédito y a compartir con la misma licencia cualquier cambio que se haga a la pista, no al juego. Hoy solo se usa CC0 y dominio público.
a) Sí, con crédito *(por defecto)* · b) No, solo CC0

**Respuesta:** a) Sí, con crédito (2026-11-21, página de consultas). **Aplicado:** dos sikuris de Azángaro (CC BY-SA 4.0, Abel Christian Apaza Amanqui) en la música de paz del Tawantinsuyu, con crédito en `assets/CREDITOS.md` y en la pantalla «Créditos» del menú (proceso/51).

### C-08 · La pifilka mapuche tiene uso ceremonial (ngillatun)
Las grabaciones las publicó el propio intérprete en dominio público, pero suenan en el combate.
a) Dejarla solo en el menú o en la paz, no en el combate *(por defecto)* · b) Dejarla como está · c) Sacarla

**Respuesta:** a) Dejarla solo en el menú o en la paz, no en el combate (2026-11-21, página de consultas). **Aplicado:** la pifilka pasó del combate a la paz (`data/audio.json → civs.mapuches.musica.paz`; proceso/51).

### C-09 · ¿Quedaron bien la escala y la velocidad?
Ahora una casa mide unas tres veces un aldeano y todos andan un 10 % más lento. Para probarlo, jugá a velocidad ×1, no con el autotest, que corre a ×4.
a) Están bien · b) Aldeanos todavía grandes · c) Todavía rápidos · d) Ahora demasiado lentos

**Respuesta:** a) Están bien (2026-11-21, página de consultas).

### C-10 · Modelo de la riqueza (resumen en `docs/diseno/revision-economia/00-sintesis.md`)
a) "Una riqueza, seis motores": un solo recurso, con nombre e ícono por civ, y que cada civ produce con su propio motor pacífico desde la edad I *(recomendado)* · b) Solo cambiar la imagen y los nombres, sin tocar las reglas · c) Un cuarto recurso distinto para cada civ

**Respuesta:**

### C-11 · ¿Qué hay junto a cada base?
a) Una salina chica que se agota, más el paisaje propio de la civ; nada dorado *(recomendado)* · b) Dejar los dos yacimientos, pero con otro aspecto · c) Nada común: solo el motor propio

**Respuesta:**

### C-12 · Kulliñ mapuche
a) El kulliñ pasa a ser la riqueza mapuche: el ganado crece en el corral y el botín que supera el tope se vuelve riqueza *(recomendado)* · b) Mantenerlos separados, como hoy

**Respuesta:**

### C-13 · ¿Arranco ya con los arreglos "sin arrepentimiento"?
Son la IA mapuche, la campana, la vida de los edificios mapuches, el costo del gult, los colores y el tooltip de riqueza. Valen para cualquier modelo.
a) Sí, mientras decidís el resto *(recomendado)* · b) No, esperá

**Respuesta:** a) Sí, mientras decidís el resto (2026-11-21, página de consultas). **Aplicado:** ya estaba (proceso/14; los números siguieron cambiando con los torneos).
> **C-10 a C-12 quedan reemplazadas** por las preguntas del diseño final de la ronda 3 (C-14 a C-20). Resumen en palabras llanas al principio de [`docs/diseno/revision-economia/v3/04-diseno-final.md`](../docs/diseno/revision-economia/v3/04-diseno-final.md).

### C-14 · ¿Cómo medimos que el esfuerzo sea parejo?
a) Umbrales absolutos: como máximo 0,6 órdenes por minuto y 2 pendientes cada 10 minutos por civ, y ninguna por encima de 1,5 veces la mediana *(recomendado)* · b) ×1,5 entre la que más y la que menos pide (falla porque guaraníes y Palmares piden muy poco)

**Respuesta:** a) Umbrales absolutos: como máximo 0,6 órdenes por minuto y 2 pendientes cada 10 minutos por civ, y ninguna por encima de 1,5 veces la mediana (2026-11-21, página de consultas). **Aplicado:** criterio adoptado. `tests/economia.gd` imprime las órdenes por minuto pero todavía no separa las del motor, así que la verificación con estos umbrales queda para el torneo del hito (proceso/51).

### C-15 · Costo del avance a la edad II
a) 500 de alimento + 300 de riqueza, y se mide con la IA real; si pasa de los 9:00, vuelve a 400 + 250 *(recomendado)* · b) Dejarlo en 400 + 200 (algunas civs llegan antes de los 6:30)

**Respuesta:** a) 500 de alimento + 300 de riqueza, y se mide con la IA real; si pasa de los 9:00, vuelve a 400 + 250 (2026-11-21, página de consultas). **Aplicado:** ya estaba (`data/edades.json`: 500 + 300; la II llega antes de las 9:00).

### C-16 · Cuando se acaba la arcilla de casa (minutos 13 a 24), el ingreso de riqueza cae a la mitad
a) Aceptarlo: el final se pelea en el centro, con tope *(recomendado)* · b) Agregar una veta lenta en el flanco

**Respuesta:** a) Aceptarlo: el final se pelea en el centro, con tope (2026-11-21, página de consultas). **Aplicado:** ya estaba (sin veta en el flanco).

### C-17 · Etiopía en escaramuza: ¿la corte "se funda" en otro lugar en vez de viajar como carpa?
a) Sí: sin carpa vulnerable ni derrota por empacar; la carpa queda para la campaña *(recomendado)* · b) Volver a la carpa que viaja

**Respuesta:** a) Sí: sin carpa vulnerable ni derrota por empacar; la carpa queda para la campaña (2026-11-21, página de consultas). **Aplicado:** ya estaba (proceso/14, paso 22: la corte se funda; la carpa queda para la campaña).

### C-18 · ¿Ayutthaya sin depósitos comunes, con el elefante del rey como depósito?
a) Sí *(recomendado)* · b) Que pueda construir depósitos comunes

**Respuesta:** a) Sí (2026-11-21, página de consultas). **Aplicado:** ya estaba (sin depósitos comunes; con el khlang din de C-25).

### C-19 · Mapuches: si pierden la arcilla de casa en el minuto 10, conservan el 29 % del ingreso de riqueza (no atrasan la edad)
a) Aceptarlo como el precio de "no hay capital" y mirarlo en el torneo *(recomendado)* · b) Abaratar el lof de flanco de 110 a 80 de madera

**Respuesta:** a) Aceptarlo como el precio de "no hay capital" y mirarlo en el torneo (2026-11-21, página de consultas). **Aplicado:** ya estaba (el lof sigue en 110 de madera).

### C-20 · Cambiar las frases de Palmares ("se esconde") y Ayutthaya ("comercia con el mundo"), que contradicen el diseño
a) Sí, con las propuestas de la sección 11 del diseño final *(recomendado)* · b) Dejarlas

**Respuesta:** a) Sí, con las propuestas de la sección 11 del diseño final (2026-11-21, página de consultas). **Aplicado:** la frase de Ayutthaya pasó a «La ciudad isla del rey, sus elefantes y sus huéspedes»; la de Palmares ya no decía «se esconde» desde la revisión histórica (proceso/51).

### C-21 · ¿La IA "Pacífica" puede ganar por sitios sagrados?
Hoy controla el mapa y toma sitios, así que puede ganar por ellos sin atacarte.
a) Sí, es parte de su juego: los sitios hay que disputarlos *(recomendado)* · b) No: toma sitios pero no cuenta para su victoria · c) No toma sitios

**Respuesta:** a) Sí, es parte de su juego: los sitios hay que disputarlos (2026-11-21, página de consultas). **Aplicado:** ya estaba.

### C-22 · (interfaz, parte B) Misión mapuche 2: se arranca con población 33/8
El malón trae 10 aldeanos y 22 guerreros con un lof que da 8 de tope. Hoy se explica con un aviso al empezar ("hay más gente que lugar: construí casas"). El motor de escenarios no puede dar casas al jugador.
a) Dejarlo explicado: es un malón, no hace falta entrenar *(recomendado)* · b) Que el motor de escenarios pueda dar rukas al jugador desde los datos de la misión · c) Bajar las tropas iniciales hasta entrar en el tope

**Respuesta:** a) Dejarlo explicado: es un malón, no hace falta entrenar (2026-11-21, página de consultas). **Aplicado:** Lautaro lo dice al empezar la misión 2 («esto es un malón… no hace falta entrenar a nadie»); antes solo lo explicaba el consejo de aprendizaje (proceso/51).

### C-23 · (interfaz, parte A) Paleta apta para daltonismo: ¿rojo de equipo puro y alimento frambuesa?
Para que equipos y recursos se distingan también con daltonismo (`proceso/17-interfaz-segunda-tanda/01-escala-paleta-opciones.md`, paso 2), el jugador 2 pasó de rojo terracota a rojo puro, el alimento de rojo a frambuesa y la riqueza de dorado a amarillo dorado. Los equipos 3 y 4 son violeta y ciruela (antes verde y ocre).
a) Dejarlo así *(recomendado)* · b) Volver al terracota para el jugador 2 aunque se confunda con el alimento (ΔE 11) · c) Otra combinación (decir cuál)

**Respuesta:** a) Dejarlo así (2026-11-21, página de consultas). **Aplicado:** ya estaba.

### C-24 · (arte) Música para Etiopía: no hay grabaciones CC0 ni de dominio público (etapa 19)
Se revisaron Wikimedia Commons, Internet Archive (también la colección de discos de 78 rpm) y OpenGameArt; Freesound no permite descargar sin cuenta. Lo único etíope que apareció es CC-BY-SA (escala de begena, entrevistas de qene), está mal licenciado (discos comerciales subidos como CC0) o es un registro etnográfico o litúrgico (zema de estudiantes de Debre Libanos; Courlander, 1951; Leslau). Detalle en `proceso/19-arte-y-sonido/01-modelos-y-musica.md`.
a) Seguir con las pistas genéricas hasta conseguir algo propio *(recomendado)* · b) Encargar o grabar krar y masenqo con licencia propia · c) Aceptar CC-BY-SA para la música (obliga a compartir esas pistas con la misma licencia)

**Respuesta:** c) Aceptar CC-BY-SA para la música (obliga a compartir esas pistas con la misma licencia) (2026-11-21, página de consultas). **Aplicado:** un azmari con masenqo grabado en Etiopía (CC BY 3.0, Miez Production) suma a la música de paz, con crédito. De krar no hay grabaciones con licencia libre (búsqueda en proceso/51).

### C-25 · (jugabilidad) Ayutthaya y el almacén de arcilla
La economía v3 dice que Ayutthaya no construye depósito: todo lo cobra el elefante. Tu ejemplo del almacén de arcilla junto a la arcilla le cabe justo. Propuesta: darle el *khlang din* (almacén solo de arcilla), sin tocar el cobro del elefante (`docs/diseno/jugabilidad/03-propuesta.md` §2.2).
a) Darle el khlang din *(por defecto)* · b) Dejarla sin almacenes

**Respuesta:** a) Darle el khlang din (2026-11-21, página de consultas). **Aplicado:** ya estaba (khlang din, solo arcilla).

### C-26 · (jugabilidad) Mapuches: el lof como único almacén
Los mapuches no levantarían almacenes baratos por recurso: llevan todo al lof (la comunidad familiar). Es parte de su identidad móvil, y además les baja el 68 % del torneo.
a) El lof como único almacén *(por defecto)* · b) Darles almacenes como al resto

**Respuesta:** a) El lof como único almacén (2026-11-21, página de consultas). **Aplicado:** ya estaba.

**Cambiada por el autor (2026-12-08): camino mongol, la ruka recibe los recursos.** «Prefiero el camino mongol, donde la casa recibe los recursos. Y ajustar los precios: el lof es probablemente demasiado barato (solo madera y poca), hace que expandirse sea muy fácil.» **Aplicado** (D-036, `proceso/85-mapuches-ruka-deposito`): la ruka recibe alimento, madera, piedra y riqueza y sigue dando población; cuesta 50 de madera y 50 de alimento (era 50 de madera) y tarda 22 s (era 18). El lof cuesta 150 de madera y 100 de alimento (era 110 de madera) y sigue subiendo 45 % por lof (`costo_sube_pct`). La IA levanta rukas junto a los recursos lejanos. Torneo dirigido: mapuches 60 % antes y después (sin cambio de tasa de recolección); torneo del hito: mapuches de 70 a 50 %, Palmares sube a 70 %.

### C-27 · (jugabilidad) Orden de la formación
AoE4 pone la caballería adelante. La propuesta pone adelante la línea (lanceros), después el choque, la distancia y el asedio, y a los montados en las alas, siguiendo nuestro triángulo de contadores (D-007).
a) Nuestro orden *(por defecto)* · b) Como AoE4

**Respuesta:** a) Nuestro orden (2026-11-21, página de consultas). **Aplicado:** ya estaba (`reglas.json → orden_funciones`: línea, choque, distancia, asedio; montados en las alas).

### C-28 · (jugabilidad) ¿Desde qué distancia los aldeanos van en bloque?
Hasta 16 casillas cada aldeano va por su cuenta, corriendo al trabajo. Más lejos van en bloque y se esperan, y se sueltan a 6 casillas del destino. El 16 sale de que los recursos de casa están entre 7 y 15 casillas del centro. Se cambia en el dato.
a) 16 casillas *(por defecto)* · b) Menos, para ver el bloque también en viajes medianos (decir cuánto)

**Respuesta:** a) 16 casillas (2026-11-21, página de consultas). **Aplicado:** ya estaba (`grupo.aldeanos_bloque_dist` = 16 000).

### C-29 · (jugabilidad) El ariete frena al ejército
Con velocidad común, un ejército con ariete marcha a la velocidad del ariete (un 47 % más lento que los lanceros), como en AoE4.
a) Aceptarlo y medir *(por defecto)* · b) Que el asedio marche aparte

**Respuesta:** a) Aceptarlo y medir (2026-11-21, página de consultas). **Aplicado:** ya estaba (el grupo marcha a la velocidad del más lento).

### C-30 · (jugabilidad) Nombres en lenguas originarias sin fuente
La propuesta nombra almacenes y edificios militares de cada pueblo, y algunos nombres están marcados `[verificar]` porque no se encontró fuente.
a) Ponerlos y corregir cuando aparezca la fuente *(por defecto)* · b) Usar nombres en castellano hasta tener fuente

**Respuesta:** a) Ponerlos y corregir cuando aparezca la fuente — «Deberían estar los nombres en castellano y los originales» (2026-11-21, página de consultas). **Aplicado:** nombre en castellano (`nombre_comun`) para 30 edificios y unidades propios con nombre en su lengua; la grilla, la ficha, el tooltip del mundo y los hitos muestran los dos (proceso/51).

### C-31 · (jugadores de prueba) Contadores más blandos para que la micro pague
Hoy un contador multiplica el daño por 2 o por 2,25. El jugador veterano midió que 10 guerreros le ganan a 10 honderos perdiendo una sola unidad, y que kitear o concentrar el fuego no cambia nada (`proceso/22-testers/01-veterano-aoe4.md`). En AoE4 los bonos son más chicos y la micro decide más.
a) Bajar a ×1,5–×1,75 y rebalancear con torneo *(por defecto, recién después de cerrar el balance actual)* · b) Dejar los contadores fuertes: la composición decide, no la micro

**Respuesta:** a) Sí, como AoE4: bonos planos por clase y armadura separada contra cuerpo a cuerpo y contra distancia (2026-11-15: "Me gustó todo lo sugerido para hacerlo más como AoE4, vayamos por ahí, siempre manteniendo identidad del sur global y las peculiaridades de cada civ"). Etapa 23.

### C-32 · (jugadores de prueba) Comida temprana con decisiones
La edad I tiene 8 arbustos y nada más: no hay caza ni ganado, las granjas llegan a los 4 minutos (en AoE4, entre los 7 y los 10) y el explorador no tiene trabajo. Propuesta: animales que el explorador arrea (llamas, guanacos, cabras, búfalos según el pueblo y el terreno) y caza mayor que se defiende.
a) Sí, con animales propios de cada región *(por defecto)* · b) No: la edad I corta es una decisión del juego

**Respuesta:** a) Sí: animales por región para arrear y caza que pelea, como las ovejas, ciervos y jabalíes de AoE4 (2026-11-15). Etapa 23.

### C-33 · (jugadores de prueba) Tiempo de obra de los hitos
Un hito se levanta en 41–53 s con tres constructores; en AoE4 son unos 190 s. Así no hay ventana de riesgo y no importa dónde se pone.
a) Subir a 120–150 s y medir las edades de nuevo *(por defecto)* · b) Dejarlo rápido

**Respuesta:** a) Sí: obra de los hitos como AoE4 (190/220/250 s) y auras que dependen del lugar (2026-11-15). Etapa 23.

### C-34 · (jugadores de prueba) ¿Qué va primero?
La síntesis (`proceso/22-testers/00-sintesis.md`) ordena: 1) errores que arruinan partidas (sitios faltantes, fortines sin peleas, aliado que no defiende, IA fácil, tutorial trabado); 2) sensación de juego (contadores, comida temprana, hitos); 3) aprender a jugar; 4) identidad (rivales propios, voces, aspecto por edad); 5) partidas de varios.
a) Ese orden *(por defecto)* · b) Otro (decir cuál)

**Respuesta:** a) Ese orden, en dirección AoE4 sin perder la identidad de cada pueblo (2026-11-15). Plan en `proceso/23-como-aoe4`.

### C-35 · (órdenes) Teclas de los marcadores de cámara
AoE4 guarda la cámara con Ctrl + F1…F8. Acá F1–F6 abren los paneles y F10 es la pausa, así que los marcadores quedaron en Ctrl + F7…F9 (tres). Detalle en `proceso/23-como-aoe4/02-ordenes-y-comodidades.md`.
a) Dejar F7–F9 *(por defecto)* · b) Pasar los paneles a otras teclas y usar F1–F4 para la cámara, como AoE4

**Respuesta:** b) Pasar los paneles a otras teclas y usar F1–F4 para la cámara, como AoE4 (2026-11-21, página de consultas). Aplicado: `Ctrl + F1…F4` guarda y `F1…F4` vuelve (AoE4 guarda con Ctrl + F1…F8 y vuelve con Mayús + F; acá Mayús + F también vale); paneles en F5 economía, F6 edad, F7 sucesos, F8 puntaje, F9 ayuda, velocidad en K; los `opciones.cfg` viejos se migran (`proceso/52`).

### C-36 · (órdenes) ¿Cuánto da la IA aliada cuando le piden?
Hoy da 200 si después le quedan 300 (`reglas.json → equipos.pedido`), y a una bengala manda la mitad de su ejército libre, con un mínimo de 3 (`equipos.bengala`). Un aliado muy generoso se queda sin ejército; uno muy tacaño parece que no escucha.
a) Así *(por defecto)* · b) Más generosa (todo lo que le sobre, el ejército entero) · c) Más prudente (solo si no la están atacando)

**Respuesta:** a) Así (2026-11-21, página de consultas). **Aplicado:** ya estaba (con los ajustes de 4l).

### C-37 · (aprender a jugar) ¿Con qué pueblo se aprende?
El tutorial usa a los guaraníes, que no tienen torre, granero ni depósito, y cuyos edificios tienen nombre propio (Oga, Aty, Kokue). El jugador nuevo pidió aprender con un pueblo "más normal" (`proceso/22-testers/02-nuevo-en-rts.md`).
a) Dejar a los guaraníes: los nombres propios con el común debajo ya se entienden *(por defecto)* · b) Pasar el tutorial a Tawantinsuyu, que tiene todos los edificios comunes

**Respuesta:** b) Pasar el tutorial a Tawantinsuyu, que tiene todos los edificios comunes (2026-11-21, página de consultas). Aplicado: el tutorial se juega con el Tawantinsuyu, con un paso nuevo (almacén de madera) y nombres propios con el común al lado; `tests/tutorial_letra.gd` gana al pie de la letra y pierde con motivo sin defenderse (`proceso/52`).

### C-38 · (aprender a jugar) "Arte de la guerra"
AoE4 tiene misiones cortas de una sola idea (economía temprana, defensa, contadores, sitios, asedio) con medalla de bronce, plata y oro. El motor de escenarios ya alcanza para hacerlas (objetivos `juntar`, `sitio`, cuentas y ataques con aviso).
a) Sí, cinco misiones cortas con medallas por tiempo, después de la etapa 23 *(por defecto)* · b) No por ahora

**Respuesta:** a) Sí, cinco misiones cortas con medallas por tiempo, después de la etapa 23 (2026-11-21, página de consultas). Aplicado: «Arte de la guerra» en el menú, con economía temprana, defensa, contadores, sitios sagrados y asedio; medallas por tiempo guardadas en `user://arte_guerra.json`; prueba `tests/arte_guerra.gd` (`proceso/52`).

### C-39 · (historia) Nombre de la edad IV del Tawantinsuyu: "Inkarri"
El mito de Inkarrí se documenta sobre todo en el siglo XX (Arguedas lo recogió en Puquio en 1956), aunque se lo vincula con el Taki Onqoy y con la muerte de Túpac Amaru I (1572). La edad IV cubre Vilcabamba (1537–1572) y Tinta (1780). Ya la investigación lo había dejado como "a consultar" (`docs/investigacion/tawantinsuyu.md`, punto 9). Sus dos hitos son Qorikancha y Vilcabamba.
a) Dejar Inkarri y explicarlo en el panel del pueblo como un guiño al arco de la campaña, no como un nombre de época *(por defecto)* · b) *Vilcabamba* (choca con el nombre del hito militar) · c) *Neo Inka* · d) Otro (escribilo)

**Respuesta:** «Contestaré en la C-70» (2026-11-21, página de consultas). **Aplicado:** con la C-70 a: *Willkapampa* para la edad y *Espíritu Pampa* para el hito (proceso/54).

### C-40 · (historia) El Qorikancha como hito de la edad IV inca
El Qorikancha lo reconstruyó Pachakutiq hacia 1438: como obra de la última edad es anacrónico. Moverlo a la edad II o III cambia los hitos y, por lo tanto, el balance del Tawantinsuyu, que está en revisión (parte A).
a) Cambiarle el nombre a la opción económica de la edad IV (por ejemplo, *Wak'a rehenes* o *Huacas del Cusco*), sin tocar sus números *(por defecto)* · b) Pasarlo a la edad III y llevar el aqllawasi o la kallanka real a la IV (rebalancea) · c) Dejarlo así

**Respuesta:** b) Pasarlo a la edad III y llevar el aqllawasi o la kallanka real a la IV (rebalancea) — «Veo más en la C-70» (2026-11-21, página de consultas). **Aplicado:** Qorikancha en la III (+10 % de recolección, 120 de mit'a) y aqllawasi en la IV (+1 taller de tejido y +20 % de riqueza, 200 de mit'a). Torneo dirigido antes y después: mismos resultados (proceso/51).

### C-41 · (historia) Orden de las edades guaraníes y "Amundá"
Los datos dicen *Tekoha → Amundá → Mbororé → Tava*. La investigación propone *Tekoha → cuñadazgo y conquista → Tava o monte → Mbororé y Guerra Guaranítica* (`docs/investigacion/guaranies.md`, "Periodización"). En los datos, la bifurcación misión o monte está en el avance a la III y los hitos de la IV (*Tava fortificada* y *Ñande retã*) son de la Guerra Guaranítica, así que el orden de los datos tiene lógica, pero termina en "Tava" y se lee como si la meta fuera reducirse. Además, **"Amundá" no tiene fuente ni explicación** en ningún documento.
a) *Tekoha → Tovaja (cuñadazgo) → Mbororé → Ñande retã* (la III es la de Mbororé, 1641, y la IV, la de 1754–1756) *(por defecto)* · b) Seguir la investigación: III *Tava ha ka'aguy* (pueblo y monte), IV *Mbororé* · c) Dejarlo así y explicarlo en el panel. En cualquier caso, ¿de dónde sale "Amundá"? [verificar *tovaja* con un hablante]

**Respuesta:** a) *Tekoha → Tovaja (cuñadazgo) → Mbororé → Ñande retã* (la III es la de Mbororé, 1641, y la IV, la de 1754–1756) — «Veo más en la C-70» (2026-11-21, página de consultas). **Aplicado:** *Tekoha → Tovaja → Mbororé → Ñande retã*; *tovaja* queda [verificar] con un hablante (`docs/civs/guaranies.md`; proceso/51).

### C-42 · (historia) "Cucaú o Quilombo" como nombre de la edad IV de Palmares
Se lee como una opción de menú, no como un nombre. La edad IV es la bifurcación entre el *Pacto de Cucaú* (Gana Zumba, 1678) y la *Guerra de Zumbi*, y esas ya son sus dos opciones de hito.
a) Un solo nombre: *Macaco* (la cerca real de la Serra da Barriga, donde siguió Zumbi) *(por defecto)* · b) *1678* · c) *Angola Janga* para la IV y otro nombre para la III · d) Dejarlo y explicar la bifurcación en el panel

**Respuesta:** b) *1678* — «Veo más en la C-70» (2026-11-21, página de consultas). **Aplicado:** la edad IV de Palmares se llama *1678* (proceso/51).

### C-43 · (textos) Palabras en portugués en los textos en castellano
Cambié "roças" por "rozas", "milho" por "maíz" y "farinha" por "fariña" (castellano del litoral) en las campañas de Palmares y guaraníes, porque tienen palabra propia en castellano. Dejé las que nombran instituciones o lugares sin equivalente (*mocambo*, *quilombo*, *terço*, *morador*, *bandeira*). Queda "la mata" en Palmares (en castellano rioplatense, "mata" es un arbusto; sería "el monte").
a) Ese criterio, y "la mata" pasa a "el monte" *(por defecto)* · b) Volver al portugués de época, siempre en cursiva y con un glosario en el juego · c) Ese criterio, pero "la mata" se queda (es la *mata atlántica*)

**Respuesta:** a) Ese criterio, y "la mata" pasa a "el monte" (2026-11-21, página de consultas). **Aplicado:** «la mata» pasó a «el monte» en la campaña de Palmares (8 lugares) y en `docs/campanas` (proceso/51).

### C-44 · (historia) Rivales con civilización propia: ¿alcanza o separamos más?
La parte D sumó seis civs solo de IA: Adal, Birmania (Toungoo y Konbaung juntos), chankas, caranquis y cayambes, cañaris y tupíes (`proceso/23-como-aoe4/04-rivales-propios.md`). Quedan con la civ del jugador las milicias de Pumakawa (incas), los señores de Lasta (etíopes) y los señores de Phitsanulok, Phimai y Fang (siameses), que sí son del mismo pueblo. Los holandeses, franceses, paulistas y la tropa de Jorge Velho siguen como `invasores`.
a) Así *(por defecto)* · b) Separar también a los europeos por potencia (Castilla, Portugal, Países Bajos, Francia), con nombres de edad propios en vez de *Virreinato* para todos

**Respuesta:** a) Así (2026-11-21, página de consultas). **Aplicado:** ya estaba.

### C-45 · (opciones de partida) Recursos medios y altos
Hoy son 500/500/300/300 y 1000/1000/700/700 (alimento, madera, piedra, riqueza), parecidos a los de AoE2 (`proceso/24-tras-la-segunda-ronda/4b-opciones-de-partida.md`).
a) Esos *(por defecto)* · b) Otros (decí cuáles)

**Respuesta:** a) Esos (2026-11-21, página de consultas). **Aplicado:** ya estaba.

### C-46 · (opciones de partida) Ubicación de los equipos por defecto
Ahora el 2v2 y el 3v3 del menú arrancan con los aliados juntos, como el lobby de AoE4. Antes quedaban mezclados por el orden de los lugares.
a) Juntos *(por defecto)* · b) Mezclados

**Respuesta:** a) Juntos (2026-11-21, página de consultas). **Aplicado:** ya estaba.

### C-47 · (opciones de partida) Empate al tiempo límite
Si al cumplirse el tiempo los puntos empatan, hoy no gana nadie y la pantalla dice "Empate".
a) Empate *(por defecto)* · b) Desempate por edificios en pie o por sitios

**Respuesta:** b) Desempate por edificios en pie o por sitios (2026-11-26, página de consultas). (Antes preguntó por qué hay tiempo límite: es opcional y viene apagado; el menú pone 60 min solo en todos contra todos de 3 o más.) **Aplicado:** desempate por datos (`reglas.opciones_partida.desempate`): a igual puntaje gana quien tenga más sitios sagrados en su poder y, si siguen iguales, más edificios terminados en pie (sin muros, puertas, caminos ni trampas); si todo empata, empate (proceso/53).

### C-48 · (opciones de partida) Conquista sin hitos: ¿cuentan las unidades?
Con "Hitos: no", pierde quien se queda sin edificios terminados. No cuentan muros, puertas ni caminos; sí granjas, casas y almacenes.
a) Solo edificios *(por defecto)* · b) También las unidades, como algunos modos de AoE4 (se alarga la caza del último aldeano)

**Respuesta:** a) Solo edificios — «Que esto no nos perjudique a la hora de hacer un modo nómade donde los jugadores eligen el lugar de la base» (2026-11-21, página de consultas). **Aplicado:** la conquista no depende de bases fijas: con `opts.sin_base_inicial` nadie pierde hasta fundar su primer edificio; nota de diseño en `docs/diseno/28-modo-nomade.md` (proceso/51).

### C-49 · (opciones de partida) Hitos apagados sin tiempo límite
En 4 partidas de IA contra IA de hasta 45 minutos, sin hitos ni sitios, la IA nunca termina la conquista (al mapuche le quedaban 41 edificios).
a) El menú sugiere un tiempo límite al apagar "Hitos", y la IA aprende a cazar los últimos edificios en el paso de la IA experta *(por defecto)* · b) Solo mejorar la IA

**Respuesta:** b) Solo mejorar la IA (2026-11-21, página de consultas). **Aplicado:** el menú no sugería tiempo límite (ya estaba). IA medida sin hitos ni sitios, 45 minutos y 2 semillas: Etiopía conquista a Palmares a los 39 minutos en las dos semillas; los mapuches dejan al inca con 2 y 12 edificios a los 45 (un almacén de mina en el borde y un tambo lejano). Poner la cacería antes que los sitios y las oleadas empeoró (60 edificios en pie) y se revirtió: falta un paso de IA (proceso/51). **Proceso 53:** la causa era la defensa: un hondero suelto junto a un almacén traía de vuelta a todo el ejército que cazaba al otro lado del mapa. Sin victoria por hitos, la IA defiende ahora con lo que hace falta (`ia_caza.defensa_proporcional`, como la experta). Etiopía conquista a Palmares a los 18 y 23 minutos (eran 39); incas contra mapuches queda pareja y sigue abierta a los 45.

### C-50 · (opciones de partida) Opciones del lobby de AoE4 que faltan
Faltan maravilla (no existe todavía), edad inicial, población máxima y "revelar mapa".
a) Población máxima y revelar mapa ahora; edad inicial y maravilla después *(por defecto)* · b) Ninguna por ahora · c) Todas

**Respuesta:** a) Población máxima y revelar mapa ahora; edad inicial y maravilla después (2026-11-21, página de consultas). **Aplicado:** «Población» (100 a 300) y «Mapa explorado» en las opciones de partida del menú (`--pob`, `--explorado`; proceso/51).

### C-51 · (IA experta) ¿Tiene que ganarle a la difícil?
La experta llega a 100 aldeanos a los 25 minutos en tres civs y levanta un segundo o tercer centro, pero contra la difícil pierde 2 de 6 partidas, gana 1 y 3 quedan abiertas a los 25 minutos. Su economía grande llega tarde: a los 10–15 minutos tiene igual o menos ejército (`proceso/24-tras-la-segunda-ronda/4a-ia-experta.md`).
a) Otro paso de ajuste con torneo de la experta contra la difícil *(por defecto)* · b) Dejarla así por ahora

**Respuesta:** a) Otro paso de ajuste con torneo de la experta contra la difícil (2026-11-21, página de consultas). **Aplicado:** anotado: va al torneo del hito (etapa 35, torneo de expertos), no a este paso. **Proceso 53:** medido (12 partidas, 30 min): la experta le gana a la difícil 9 de 12 (antes, 1 de 6): 2 de 2 en incas, mapuches, guaraníes y Etiopía, 1 de 2 en Ayutthaya y 0 de 2 en Palmares. No hizo falta otro ajuste.

### C-52 · (IA experta) ¿Cuenta para el balance?
El torneo de balance se juega con la normal. Palmares no crece con centros sino con la fama, así que con la experta queda abajo por diseño.
a) El balance se mide con la normal, y la experta solo se revisa para que ninguna civ quede inútil *(por defecto)* · b) Sumar un torneo con la experta y balancear también ahí

**Respuesta:** a) El balance se mide con la normal, y la experta solo se revisa para que ninguna civ quede inútil — «Ahora hicimos torneos entre agentes expertos y esto mejoró» (2026-11-21, página de consultas). **Aplicado:** anotado: va al torneo del hito (etapa 35). **Proceso 53:** con la experta, Palmares pierde las dos contra la difícil (por puntos, 5497–5663 y 3508–5887): queda abajo por diseño (crece por la fama), sin quedar inútil.

### C-53 · (sonido) El kultrun en el juego
El sonido mapuche (fanfarria, alarma y órdenes) usa kultrun y trutruka sintetizados (`proceso/24-tras-la-segunda-ronda/4g-sonido.md`). El kultrun es un instrumento ceremonial de la machi. Ya estaba pendiente consultar la pifilka.
a) Dejarlo, y consultarlo con una organización mapuche junto con la pifilka antes de publicar *(por defecto)* · b) Usar solo la trutruka hasta tener esa consulta

*Mientras tanto se aplicó la opción b), la prudente (paso 4h, a pedido del jugador de historia en la ronda 3). Si contestás a), se vuelve: los modelos están en `456a59b`.*

**Respuesta:** a) Dejarlo, y consultarlo con una organización mapuche junto con la pifilka antes de publicar (2026-11-21, página de consultas). **Aplicado:** vuelve el kultrun en fanfarria, alarma, entrenado y orden (partituras de 4g, `456a59b`; los Ogg salen bit a bit iguales). Consultarlo con una organización mapuche antes de publicar (proceso/51).

### C-54 · (sonido) La begena en la música de paz etíope
La música nueva de Etiopía (C-24) abre y cierra con begena, el arpa de la oración ortodoxa. Solo suena en la paz, nunca en combate ni en alarmas, y no hay voces ni nada que imite el zema.
a) Así, y consultarlo con alguien de la tradición ortodoxa etíope antes de publicar *(por defecto)* · b) Reemplazar la begena por krar, que es profano

*Mientras tanto se aplicó la opción b), la prudente (paso 4h, a pedido del jugador de historia en la ronda 3). Si contestás a), se vuelve: los modelos están en `456a59b`.*

**Respuesta:** b) Reemplazar la begena por krar, que es profano (2026-11-21, página de consultas). **Aplicado:** ya estaba (4h: krar en lugar de begena).

### C-55 · (sonido) El berimbau en Palmares
El sonido de Palmares usa berimbau y atabaque. El berimbau de arco con calabaza está documentado en Brasil sobre todo desde el siglo XIX [verificar]; en el Palmares del siglo XVII podría ser un anacronismo.
a) Dejarlo: es el instrumento afrobrasileño que más se reconoce *(por defecto)* · b) Solo atabaque y agogô

*Mientras tanto se aplicó la opción b), la prudente (paso 4h, a pedido del jugador de historia en la ronda 3). Si contestás a), se vuelve: los modelos están en `456a59b`.*

**Respuesta:** b) Solo atabaque y agogô (2026-11-21, página de consultas). **Aplicado:** ya estaba (4h).

### C-56 · (sonido) Mbaraka y takuapu guaraníes
Son instrumentos rituales del opy mbyá. Desde el paso 4h no suenan en la tropa: en su lugar, mimby (flauta de caña) y angu'apu (tambor de tronco), según Montoya, 1639 [verificar].
a) Así, hasta consultar con una organización mbyá *(por defecto)* · b) Volver a la mbaraka

**Respuesta:** a) Así, hasta consultar con una organización mbyá (2026-11-21, página de consultas). **Aplicado:** ya estaba (4h).

### C-57 · (sonido) La música de paz de Palmares
Tiene dos grabaciones de berimbau con toques de capoeira y una de ijexá (un ritmo del candomblé). El sonido de tropa ya es de raíz angoleña (paso 4h).
a) Dejarlas hasta tener una música propia sintetizada de ngoma y marimba *(por defecto)* · b) Sacarlas ya

*Aplicada la b) por la revisión histórica (etapa 25): la música de paz de Palmares quedó sin pistas propias. Si contestás a), se revierten dos líneas de `audio.gd`.*

**Respuesta:** b) Sacarlas ya (2026-11-21, página de consultas). **Aplicado:** ya estaba (revisión histórica, etapa 25).

### C-58 · (sonido) El kebero etíope en la fanfarria, la alarma y el entrenado
El kebero también es tambor litúrgico [verificar]. La orden ya pasó al krar.
a) Dejarlo y preguntarlo junto con C-54 *(por defecto)* · b) Sacarlo también de esos tres

**Respuesta:** a) Dejarlo y preguntarlo junto con C-54 (2026-11-21, página de consultas). **Aplicado:** ya estaba.

### C-59 · (sonido) *Phleng Maha Nimit* en la música de Ayutthaya
Podría ser del repertorio ceremonial naphat [verificar].
a) Dejarla hasta confirmar *(por defecto)* · b) Sacarla

**Respuesta:** a) Dejarla hasta confirmar (2026-11-21, página de consultas). **Aplicado:** ya estaba.

### C-60 · (arte) La mbaraka del karai en el hito guaraní
El hito "Casa del karai" muestra bastones con plumas y una mbaraka (`data/arte_hitos.json`).
a) Dejarlo: es la casa del karai, donde corresponde *(por defecto)* · b) Sacar la mbaraka del modelo

**Respuesta:** a) Dejarlo: es la casa del karai, donde corresponde (2026-11-21, página de consultas). **Aplicado:** ya estaba: la mbaraka sigue en el hito (`data/arte_hitos.json`). La C-74 a (2026-11-26) la dio vuelta: la mbaraka salió del modelo hasta la consulta mbyá (proceso/54).

### C-61 · (IA fácil) Un solo ataque
La fácil tiene tope de 15 soldados, pero la segunda oleada pide 18 (12 + 6). Si la primera se traba, no vuelve a atacar y a veces la partida no termina (`proceso/24-tras-la-segunda-ronda/4j-jugador-nuevo-ronda-3.md`).
a) Bajar el paso de la oleada de la fácil para que ataque varias veces, con oleadas chicas: el principiante tiene un segundo ataque que rechazar *(por defecto)* · b) Subir su tope de ejército

**Respuesta:** a) Bajar el paso de la oleada de la fácil para que ataque varias veces, con oleadas chicas: el principiante tiene un segundo ataque que rechazar (2026-11-21, página de consultas). **Aplicado:** la fácil ataca con oleadas de 10, 12 y 14 y después siempre con su tope de 15 (`reglas.json → dificultades.facil`, y la oleada nunca pide más que `ejercito_max`; proceso/51).

### C-62 · (sitios) Captura que se vacía sola
Hoy un sitio guarda lo que lleva de captura aunque el que lo toma se vaya, y varias pasadas cortas suman los 10 s. En AoE4, la captura se vacía de a poco sin nadie. Cambiaría la regla para todos y el balance.
a) Que se vacíe de a poco, como AoE4, medido con torneo *(por defecto)* · b) Dejarlo como está

**Respuesta:** a) Que se vacíe de a poco, como AoE4, medido con torneo (2026-11-26, página de consultas). **Aplicado:** sin nadie junto al sitio, la captura a medias baja 500 ms por segundo (la mitad de lo que sube; `reglas.sitios.vaciado_ms`); disputado, queda como está (proceso/53).

### C-63 · (menú) Sitios apagados para la IA contra IA
La primera partida en Fácil arranca con los sitios apagados. En IA contra IA, desde el menú, la opción depende de la dificultad elegida para el jugador.
a) Que IA contra IA siempre arranque con los sitios prendidos *(por defecto)* · b) Igual que la partida normal

**Respuesta:** a) Que IA contra IA siempre arranque con los sitios prendidos (2026-11-26, página de consultas). **Aplicado:** «Mirar IA contra IA» arranca siempre con los sitios prendidos, salvo que los hayas apagado a mano en las opciones de partida (proceso/53).

### C-64 · (combate) La micro: que la mezcla de línea y distancia pague
El veterano lo pide por tercera ronda. El estudio (`proceso/24-tras-la-segunda-ronda/5a-micro-estudio.md`) encontró dos causas. El guerrero común corre más que el hondero (1600 contra 1250), así que funciona como un jinete a pie y no se lo puede kitear. Y el hondero casi no le hace daño. Lo que ya paga: la línea mantiene y la distancia escalona detrás.
- Con a), 5 lanceros + 5 honderos sin micro pasan de ganar 1 de 5 a ganar 5 de 5 contra 10 guerreros, y los honderos que escalonan quedan con 5,2 vivos.
- El weichafe, el jinete noble y el jinete conservan su velocidad.

a) Guerrero común a 1350 y la línea +6 contra el choque (antes +5), como el hombre de armas de AoE4, medido con torneo *(por defecto)* · b) Solo la línea +10 contra el choque · c) Un hostigador montado por pueblo (pide modelo, edificio e IA) · d) Dejarlo así y enseñar en el juego la micro que ya paga

**Respuesta:** a) Guerrero común a 1350 y la línea +6 contra el choque (antes +5), como el hombre de armas de AoE4, medido con torneo (2026-11-26, página de consultas). **Aplicado:** ya estaba: el guerrero común anda a 1350 y la línea tiene +6 contra el choque (esport 1a, proceso/34).

### C-65 · (escala) Velocidad de las unidades
Del análisis de escala del veterano (`proceso/22-testers/ronda-4/03-escala-veterano.md`): el aldeano anda a 1,86 m/s, un trote, cerca de 35 % más rápido que en AoE4 en relación con su cuerpo. Con la persona más chica (paso 1, solo vista) va a parecer más rápido todavía. Bajar `velocidad_pct` de 90 a 72 cambia toda la simulación: viajes, economía, llegada de ataques y micro.
a) Bajarla a 72 con un torneo de 10 semillas solo para eso, y mirarlo vos a ×1 *(por defecto)* · b) Probar 80 · c) Dejarla

**Respuesta:** c) Dejarla. El autor (2026-11-16): "¿Era solo un tema visual? Ignoremos entonces, porque necesitamos eventualmente hacer animaciones para los modelos que logremos generar, así que hasta que podamos no vale la pena." Se retoma con las animaciones de los modelos.

### C-66 · (escala) Huellas del centro y los hitos
En AoE4 el centro y los hitos dominan la ciudad. Acá ocupan 4×4 casillas (el lof mapuche, 3×3). Pasarlos a 5×5 (el lof a 4×4) toca la colocación, la IA, el generador de mapas (quizás un mapa de 136 en vez de 128), los caminos, las 25 misiones y el balance. Las casas, granjas y almacenes no cambian.
a) Esperar a ver el paso 1 (solo vista) y decidir después *(por defecto)* · b) Hacerlo ya, con su torneo · c) No

**Respuesta:** a) Esperar a ver el paso 1 (solo vista) y decidir después (2026-11-26, página de consultas). **Aplicado:** anotado: se decide después de ver el paso 1 (solo vista); no se tocó nada.
> **C-67 a C-74 vienen de la revisión histórica** (`proceso/25-revision-historica/`): tres historiadores, de América Latina, África y Asia. Lo que no cambiaba mecánicas ya se corrigió (`04-correcciones-aplicadas.md`). Esto son las decisiones que cambian el juego o los nombres. La opción por defecto es la que recomiendan ellos.

### C-67 · (historia, guaraníes) La yerba
Hoy la roza agotada deja un yerbal. Pero la yerba (*ka'a*) era un árbol silvestre del monte. En la colonia se cosechó con trabajo forzado de encomienda, y solo las reducciones del siglo XVIII la plantaron (Garavaglia, 1983).
a) La yerba como recurso silvestre del monte; el yerbal plantado recién en la vía misión; la roza agotada deja capuera; ganado vacuno en la vía misión. Medido con torneo *(por defecto)* · b) Dejarlo y aclararlo en la descripción

**Respuesta:** a) La yerba como recurso silvestre del monte; el yerbal plantado recién en la vía misión; la roza agotada deja capuera; ganado vacuno en la vía misión. Medido con torneo (2026-11-26, página de consultas). **Aplicado:** la yerba es silvestre: 3 ka'a del monte junto a la base guaraní y más en cada edad (`yerbal_silvestre`); la roza que se deja crecer queda en capuera, y solo con la vía misión deja el yerbal plantado; la misión cría ganado vacuno (mismo motor que los corrales, sin kawiñ). La IA quema las rozas hasta la misión (proceso/53).

### C-68 · (historia, Palmares) Pacto de Cucaú y liberación
El Pacto de Cucaú promete "cerrar la puerta a quienes llegan", pero en los datos es un +25 % sin costo. La liberación "libera" gente de cualquier casa enemiga, también guaraní o etíope.
a) El pacto apaga o reduce a la mitad la acogida y la liberación; la liberación vale solo contra los ingenios y los invasores (contra los demás pueblos, nada). Medido con torneo *(por defecto)* · b) Dejarlo

**Respuesta:** a) El pacto apaga o reduce a la mitad la acogida y la liberación; la liberación vale solo contra los ingenios y los invasores (contra los demás pueblos, nada). Medido con torneo (2026-11-26, página de consultas). **Aplicado:** el Pacto de Cucaú pone la acogida a la mitad (cada persona cuesta el doble de fama) y los ingenios liberan la mitad; la liberación de casas vale solo contra los invasores (las potencias con `invasor`), contra los demás pueblos, nada (proceso/53).

### C-69 · (historia, Etiopía) Lalibela y la iglesia
Lalibela es un sitio zagwe del siglo XIII con culto vivo: en el juego se construye y da +25 % de vida a los edificios. La iglesia da +5 % de vida a las tropas.
a) Lalibela pasa a sitio sagrado neutral del mapa (no se construye) y el hito se ve como Debre Damo; la iglesia cambia su bono de combate por uno económico o de población *(por defecto)* · b) Dejarlo

**Respuesta:** a) Lalibela pasa a sitio sagrado neutral del mapa (no se construye) y el hito se ve como Debre Damo; la iglesia cambia su bono de combate por uno económico o de población (2026-11-26, página de consultas). **Aplicado:** Lalibela es un sitio sagrado neutral del mapa (el del centro cuando juega Etiopía; no se construye); el monasterio se ve como Debre Damo (amba con la cuerda de cuero y la iglesia aksumita); la iglesia cambió el +5 % de vida de la tropa por población: aloja 10 en lugar de 5 (proceso/53).

### C-70 · (historia) Nombres de edad
Las propuestas de los historiadores:
- incas: *Inkarri* → *Willkapampa*, y el hito militar → *Espíritu Pampa* (C-39);
- guaraníes: *Tekoha → Guára → Mbororé → Ñande retã* (C-41; desaconsejan *tovaja*; *guára*, a confirmar con un hablante);
- birmanos: *Hanthawaddy* → *Toungoo*;
- Ayutthaya: *Mueang Tha* → *Krung Thonburi*, y explicar *Ekkarat* en el panel;
- Palmares: no la a) de C-42, sino la b) "1678" o la d);
- Qorikancha: a la edad II o III (C-40 b).

a) Todo eso *(por defecto)* · b) Elegir de a uno (decí cuáles)

**Respuesta:** a) Todo eso (2026-11-26, página de consultas). **Aplicado:** incas con *Willkapampa* en la IV y el hito militar *Espíritu Pampa* (cierra C-39); la III birmana, *Toungoo*; la IV de Ayutthaya, *Krung Thonburi*, y *Ekkarat* explicado en el panel del pueblo (`edades_nota`). Ya estaban: *Tovaja* (C-41 a), *1678* (C-42 b) y el Qorikancha en la III (C-40 b) (proceso/54).

### C-71 · (historia, Asia) Birmania y los extranjeros de Ayutthaya
- *Bayingyi* (tiradores) y *kathe* (caballería) son de 1613 en adelante y de la época Konbaung; en la edad II y en Nong Sarai (1593) son anacrónicos.
- Falta el barrio chino, la comunidad extranjera más grande de Ayutthaya (defendió la muralla en 1767 y sostuvo a Taksin).

a) Bayingyi y kathe solo en la edad IV (antes, "tiradores portugueses a sueldo" y "jinete shan"); barrio chino como tercer barrio de Ayutthaya; Birmania con monasterio de teca, pyatthat y zedi propios *(por defecto)* · b) Solo los nombres

**Respuesta:** a) Bayingyi y kathe solo en la edad IV (antes, "tiradores portugueses a sueldo" y "jinete shan"); barrio chino como tercer barrio de Ayutthaya; Birmania con monasterio de teca, pyatthat y zedi propios (2026-11-26, página de consultas). **Aplicado:** «Tiradores portugueses a sueldo» y «Jinete shan» hasta la III, *bayingyi* y *kathe* en la IV (nombres por edad, solo en la interfaz); barrio chino como tercer barrio (`barrio_chinos`, con los números del portugués, lo habilita «Barrio chino y puertos», entrena a los defensores de Suan Phlu; la IA todavía no lo construye); Birmania con kyaung de teca, zedi y pyatthat de maqueta, en la lista del pipeline de arte (proceso/54).

### C-72 · (historia) Otros nombres
- **Hitos mapuches:** Malón del toqui, Nguillatuwe del rewe, Corral de la remonta (o *Kawellu*) y Pewenal. Hoy inventan cargos como "toqui de caballería".
- **Edificios:** "Ruka de guerra" → "Junta de guerra"; "Kamayuq wasi" → *Qhuya wasi*; "Tukul" → *Gojjo bet*.
- **Ayutthaya:** la riqueza pasa a llamarse "Suai (pago al rey)".
- **Rebaños:** cerdo o gallinas en Palmares; buey cebú en Etiopía.
- **Rivales:** europeos por potencia, y Velho como facción "paulista" (C-44 b).

a) Todo eso *(por defecto)* · b) De a uno

**Respuesta:** a) Todo eso (2026-11-26, página de consultas). **Aplicado:** hitos mapuches *Malón del toqui*, *Nguillatuwe del rewe*, *Kawellu* (Corral de la remonta) y *Pewenal*; Junta de guerra, *Qhuya wasi*, *Gojjo bet*; «Suai (pago al rey)»; buey cebú en Etiopía (Palmares ya tenía cerdo); potencias europeas separadas (Castilla, Portugal, Países Bajos, Francia) y los paulistas como facción propia, que heredan de `invasores` (proceso/54).

### C-73 · (historia, sonido) Lo que quedaba abierto
- C-58: nagarit (el timbal real de guerra) en la fanfarria y la alarma etíopes, en lugar del kebero litúrgico.
- C-59: sacar *Tra Nimit* (muy probablemente del repertorio ceremonial *naphat*; la grabación es de una banda naval de 1934). Hoy es la única pista propia de Ayutthaya.
- Alarma de Ayutthaya con klong chana, pi chawa y sang.

a) Todo eso, con música propia de paz para Palmares (ngoma y marimba) y para Ayutthaya, sintetizadas *(por defecto)* · b) De a uno

**Respuesta:** a) Todo eso, con música propia de paz para Palmares (ngoma y marimba) y para Ayutthaya, sintetizadas (2026-11-26, página de consultas). **Aplicado:** nagarit en la fanfarria y la alarma etíopes; *Tra Nimit* fuera; alarma de Ayutthaya con sang, klong chana y pi chawa; música de paz sintetizada para Palmares (ngongi, ngoma y marimba) y Ayutthaya (khong wong, ranat y ching) (proceso/54).

### C-74 · (historia) Representación y consultas
- **Wat:** que no muestre una imagen del Buda reconocible hasta consultar, y revisar si conviene que se pueda destruir.
- **Hito guaraní:** la mbaraka sale del modelo hasta la consulta mbyá (C-60 b).
- **A futuro:** los oromo como facción de IA, con el gada; misiones de Adal; rivales Lan Na, Lan Xang y Camboya.
- **Consultas antes de publicar:**
  - la Iglesia ortodoxa Tewahedo;
  - las comunidades hararí, oromo y beta israel;
  - las organizaciones mapuches, mbyá, quechuas y quilombolas (CONAQ);
  - mestres de capoeira angola;
  - lingüistas de kimbundu.

a) Así *(por defecto)* · b) Otra cosa

**Respuesta:** a) Así (2026-11-26, página de consultas). **Aplicado:** el wat ya no mostraba imagen del Buda (ya estaba); sigue destructible como todo hito, con la pregunta en la consulta Q-14; la mbaraka sale del hito guaraní (**da vuelta la C-60 a**: confirmalo); oromo, Adal, Lan Na, Lan Xang y Camboya en `docs/diseno/26` §1.9; lista completa de consultas en `docs/diseno/29-consultas-a-comunidades.md` (proceso/54).
> **C-75 a C-83 vienen del diseño del juego tardío y los saberes** (`docs/diseno/27-juego-tardio-y-saberes.md`, etapa 26). Las consultas a comunidades de ese diseño se suman a C-74.

### C-75 · (juego tardío) Regla del ×2
¿"Una unidad de la edad IV no vale más de dos comunes" (ley cuadrada, como mide el modelo) o "ni el ataque ni la vida pasan de ×2" (más permisiva)?
a) Valor en comunes *(por defecto)* · b) Por estadística

**Respuesta:** a) Valor en comunes (2026-11-26, página de consultas). **Aplicado:** ya estaba: la regla del ×2 se mide en valor en comunes (ley cuadrada, `tools/modelo_progreso.py`).

### C-76 · (juego tardío) Hitos militares con aura
En la III y la IV, el bono del hito militar vale solo cerca del hito, en lugar de ser global. Es lo que más desinfla la edad IV.
a) Sí, en el paso 4 *(por defecto)* · b) Solo el de la IV · c) No

**Respuesta:** a) Sí, en el paso 4 (2026-11-26, página de consultas). **Aplicado:** ya estaba: los hitos militares de la III y la IV dan su bono de combate solo cerca (`reglas.aura_hito.militar.combate_desde_edad`, paso 4 de la etapa 26).

### C-77 · (juego tardío) Paso 1
Sacar el bono automático de ataque por edad y reemplazarlo por cosas que se compran: el +10 % de la II va a la herrería I, y los niveles veterano y élite se compran. El modelo da el mismo poder (0 a −2 %).
a) Sí, arrancar por ahí *(por defecto)* · b) Primero la herrería separada

**Respuesta:** a) Sí, arrancar por ahí (2026-11-26, página de consultas). **Aplicado:** ya estaba: sin bono automático por edad; herrería y niveles veterano y élite comprados (paso 1 de la etapa 26).

### C-78 · (juego tardío) Maravilla
Costo de 1500 de madera, piedra y riqueza; 600 s de obra; una cuenta de 15 minutos para ganar; opción del menú.
a) Así *(por defecto)* · b) Otros números

**Respuesta:** a) Así (2026-11-26, página de consultas). **Aplicado:** ya estaba: 1500 de madera, piedra y riqueza, cuenta de 15 minutos y opción del menú; la obra quedó en 360 s con 10 constructores (ronda 8).

### C-79 · (juego tardío) Maravilla de Ayutthaya
Krung, la ciudad isla con el fuerte Phom Phet (no es sagrada), o el Wat Phra Si Sanphet (con consulta).
a) Krung *(por defecto)* · b) El wat, si la consulta lo acepta

*Revisión histórica (etapa 26): el historiador de Asia recomienda cerrarla en a). Hacer del Wat Phra Si Sanphet una maravilla repite el saqueo de 1767.*

**Respuesta:** a) Krung (2026-11-26, página de consultas). **Aplicado:** ya estaba: la maravilla es «Krung Si Ayutthaya y Pom Phet», sin el wat del palacio (proceso/54).

### C-80 · (juego tardío) Unidades nuevas sin modelo
¿Esperan al arte o entran con una maqueta de silueta propia?
a) Esperan *(por defecto)* · b) Maqueta con silueta propia

**Respuesta:**

### C-81 · (saberes) Trepanación
El saber destacado inca: el 20 % de los caídos cerca del sanador o de la kallanka vuelve con media vida, en lugar de un sanador más fuerte. Evidencia arqueológica fuerte (Verano, 2016).
a) Así *(por defecto)* · b) Solo un sanador más fuerte

*Revisión histórica (etapa 26): la cifra queda corregida (en la época inca sobrevivía el 75–83 %; en la Guerra Civil de Estados Unidos moría el 46–56 %), como un saber de dos mil años que el Inka heredó. La mecánica pasa a "el 20 % de los que caen por golpe no muere y vuelve herido", para que no se lea como resurrección.*

**Respuesta:** a) Así (2026-11-26, página de consultas). **Aplicado:** ya estaba: el 20 % de los que caen por golpe cerca de la kallanka no muere y vuelve con media vida («Cirugía de cráneo»).

### C-82 · (saberes) Etiopía y el *Bahrä Hasab*
Un saber eclesiástico (el cómputo del calendario) usado en una mecánica económica.
a) Consultar a la Iglesia Tewahedo y, si no, "Cartógrafos de la corte" *(por defecto)* · b) Sacarlo ya

*Revisión histórica (etapa 26): el Bahrä Hasab es el cómputo de la Pascua, y ninguna fuente dice que ordenara las mudanzas de la corte. La opción nueva por defecto es el orden del kätäma (el campamento real armado siempre con el mismo plano), que está documentado.*

**Respuesta:** a) Consultar a la Iglesia Tewahedo y, si no, "Cartógrafos de la corte" (2026-11-26, página de consultas). **Aplicado:** ya estaba: el saber es el «Orden del kätäma» y el *Bahrä Hasab* no figura en los datos; la confirmación con la Tewahedo queda en la consulta Q-01 (proceso/54).

### C-83 · (saberes) Saberes con evidencia "debatida"
El kilombo, el shotel, los armeros de Gondar y el yachaywasi tienen evidencia debatida.
a) Entran con la marca "debatido" en la ficha *(por defecto)* · b) Solo saberes documentados y arqueológicos

**Respuesta:** a) Entran con la marca "debatido" en la ficha (2026-11-26, página de consultas). **Aplicado:** ya estaba: la ficha muestra el nivel «Debatido» (kilombo, hierro de Angola Janga y otros).
> **C-84 a C-97 vienen de la revisión histórica del diseño de saberes** (`proceso/26-juego-tardio/02` a `04`; el diseño revisado está en `docs/diseno/27-juego-tardio-y-saberes.md`, §0).

### C-84 · (saberes, guaraníes) Élite de la vía monte
Sepé y la Guerra Guaranítica eran de los pueblos de misión. La élite de la vía monte pasa a los *ka'aguygua* ("monteses") [verificar grafía].
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: la élite de la vía monte son los *ka'aguygua*.

### C-85 · (saberes, guaraníes) Maravilla
*Tekoha guasu* es una categoría del siglo XX, hoy usada en litigios por tierras. Pasa a llamarse "Aldea grande del monte" hasta la consulta.
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: «Aldea grande del monte».

### C-86 · (saberes, mapuches) Ampive y poncho
*Lawentuchefe* es un término de fines del siglo XX y la platería, de fines del XVIII. Pasan a *ampive* [verificar] y al poncho (*makuñ*).
a) Los dos *(por defecto)* · b) Solo uno

**Respuesta:** a) Los dos (2026-11-26, página de consultas). **Aplicado:** ya estaba: *ampive* y el poncho (*makuñ*).

### C-87 · (saberes, incas) Pieza pesada de la IV
Las armas capturadas en Vilcabamba, en lugar de repetir las galgas.
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** queda en el diseño: la pieza pesada de la IV es una unidad compartida del paso 5, que espera la C-80 (unidades sin modelo).

### C-88 · (saberes, incas) Huayrachina
El horno de viento que fundió la plata de Potosí: documentado y arqueológico. Entra en la IV, y los *mitmaqkuna* quedan para retomar.
a) Sí *(por defecto)* · b) No

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: *wayrachina* en la IV (+20 % de riqueza).

### C-89 · (saberes, Palmares) Escuela de la IV
*Oficinas do Macaco*: herreros, alfareros y tejedores de palma.
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: la escuela de Palmares son las *Oficinas do Macaco*.

### C-90 · (saberes, Etiopía) Guerrero de gaša
El "shotel que pasa por encima del escudo" es folclore moderno. Pasa a ser el guerrero de *gaša* (escudo) con jabalinas, sin ese bono.
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: guerrero de *gaša* con jabalinas, sin el bono del shotel.

### C-91 · (saberes, Etiopía) Jinetes oromo aliados
El *gadaa* es un sistema de grados de edad, no un cuerpo montado. La élite de la IV pasa a ser jinetes oromo aliados por un tratado que se puede romper.
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** los jinetes oromo aliados ya no se entrenan: llegan de a 5 por el «Tratado con los oromo» (establo, IV, 250 de riqueza) y piden 2 de riqueza por minuto cada uno; si no alcanza, el tratado se rompe y se van; si caen todos, se puede firmar otro. La IA lo firma con 12 de tropa (proceso/53).

### C-92 · (saberes, Palmares) Hierro de Angola Janga
El hierro iba a armas y herramientas: la mejora da +1 de ataque en lugar de armadura.
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: el hierro de Angola Janga da +1 de ataque.

### C-93 · (saberes, Palmares) Erveira y sanguar
El sanador es la *erveira* (Sweet, 2003, nivel "debatido"; nunca *nganga*). La mejora de curadores pasa al *sanguar*, la técnica de esquivar proyectiles, aclarando que no es capoeira.
a) Las dos *(por defecto)* · b) Solo una

**Respuesta:** a) Las dos (2026-11-26, página de consultas). **Aplicado:** el *sanguar* ya estaba; la *erveira* es el sanador, una unidad compartida del paso 5 que espera la C-80.

### C-94 · (saberes) Saberes nuevos de Etiopía y Palmares
*Ṭef* y *gotära*, *kosso*, los mercaderes *jabarti*, los *ṣäḥafe tə'əzaz*; tejido de palma y cerámica de los mocambos.
a) Como quedan en el diseño *(por defecto)* · b) Elegir

**Respuesta:** a) Como quedan en el diseño (2026-11-26, página de consultas). **Aplicado:** ya estaba: *ṭef* con maresha, *fäws* y *kosso*, los *jabarti* (caravanas de amole), los *ṣäḥafe tə'əzaz* y el tejido de palma y la cerámica de los mocambos.

### C-95 · (saberes, Ayutthaya) Sin astrología de corte
La astrología de corte (los *hon*) se usaba como bono. Pasa a astilleros de juncos y al Phra Khlang con sus intérpretes.
a) Sí *(por defecto)* · b) Otra

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: astilleros de juncos y la escuela del Phra Khlang.

### C-96 · (saberes, Ayutthaya) Saberes nuevos
La cerámica de Si Satchanalai, los *khlong lat* y el *nuat*.
a) Sí *(por defecto)* · b) Elegir

**Respuesta:** a) Sí (2026-11-26, página de consultas). **Aplicado:** ya estaba: cerámica de Si Satchanalai, *khlong lat* y el recetario de Narai con el *nuat*.

### C-97 · (saberes, Palmares) La maravilla
La Cerca do Outeiro da Barriga queda "sitiada" hasta consultar si se puede mostrar su caída.
a) Así *(por defecto)* · b) Otra

**Respuesta:** a) Así (2026-11-26, página de consultas). **Aplicado:** ya estaba: la Cerca do Outeiro da Barriga no cae, queda sitiada.
## Respuestas del 2026-11-16

- **Animaciones con KayKit:** "Lets start with kaykit yes." Las animaciones de los aldeanos arrancan con KayKit Character Animations (CC0). Etapa 27.
- **Íconos, color por edad y estados de la grilla** (observación al jugar): íconos propios para construir, entrenar e investigar; un color por edad; estados de color en lugar del candado; y el rojo de la ayuda flotante solo cuando de verdad bloquea. Cuando haya créditos de Meshy se harán imágenes para algunas cosas. Etapa 28.
- **C-98 · (animaciones) Aspecto de los aldeanos animados.** De lejos, el aldeano animado se ve más claro y menos integrado que el modelo de Meshy (ver `27-animaciones/capturas/04` y `05`): ganamos el movimiento y perdimos textura. Opciones:
  - a) dejarlos animados y riggear los modelos de Meshy cuando se pueda (Mixamo o a mano), para tener las dos cosas;
  - b) volver a Meshy quieto hasta riggear;
  - c) animados, pero con colores más oscuros y terrosos ya.

  Por defecto: a + c. Preguntas del agente: ¿un tono de piel por pueblo? ¿Riggear los aldeanos de Meshy antes que los soldados?
  - **Para comparar (2026-11-26):** [`55-comparar-aldeanos/index.html`](55-comparar-aldeanos/index.html): KayKit, Meshy quieto, pipeline local y Meshy riggeado (inca) lado a lado, por pueblo.

  **Respuesta:** a) dejarlos animados y riggear los modelos de Meshy (2026-12-10, página de consultas). **Aplicado:** ya estaba hecho (proceso/56, 57 y 62).

- **C-99 · (animaciones) Tono y armas.**
  - ¿Alcanza el tono nuevo del aldeano (`27-animaciones/capturas/11`), o lo oscurecemos más? ¿Querés un tono de piel por pueblo?
  - ¿Están bien las armas de cada pueblo (`27-animaciones/02-soldados.md`)? Por ejemplo: macana a dos manos para guaraníes y mapuches, dos espadas para Ayutthaya, jabalina etíope y estólica caranqui.
  - Por defecto: así como está, hasta que lo veas.
  - **Para comparar (2026-11-26):** [`55-comparar-aldeanos/index.html`](55-comparar-aldeanos/index.html#soldados): soldados de cada pueblo con sus armas; hoy los seis comparten un tono de piel.

## Decisión del 2026-11-17

- **Arte de las unidades compartidas, por civ:** "Las unidades compartidas, a nivel de arte, también deben ser independientes, para poder hacer el aspecto específico de cada civ." Cada unidad (guerrero, lancero, hondero o arquero, asedio, las del paso 5) tiene su aspecto propio por pueblo: colores, tocado, arma y, cuando haya modelos de Meshy, uno por pueblo. Va en el paso 5 y en las animaciones (`tropas.por_civ` en `data/arte_animaciones.json`).
- **C-100 · (fluidez) ¿Reparar cuesta?** En AoE4 cuesta una parte del edificio; acá hoy es gratis. Por defecto: el 50 % del costo, proporcional a lo reparado. **Respuesta:** a) el 50 % del costo, proporcional a lo reparado (2026-11-26, página de consultas). **Aplicado:** cuesta el 50 % del costo del edificio, en proporción a la vida reparada (`reglas.reparacion_costo_pct`; los hitos, el costo de su edad; el asedio en el campo sigue gratis). Si no alcanza, se frena. Nueva decisión D-032, que reemplaza a D-024 (proceso/53).
- **C-101 · (fluidez) Muralla de piedra y planos.** ¿Una muralla de piedra en la II con torres encima, y la empalizada que se refuerza? ¿Planos para dibujar la base sin pagar? Por defecto: la muralla sí; los planos, después.
- **C-101 respondida (2026-11-18):** muralla de piedra sí, en la edad II.

## Decisiones del 2026-11-19

- **Comercio (etapa 33):** «sí». Se aprueba el diseño de los expertos con lo que propone por defecto:
  - desde la edad III, al 70 %;
  - entre mercados propios, al 50 %;
  - arte con maqueta procedural (destraba C-80);
  - los nombres (*qhatu*, «tropa de yerba», «mascate») pasan a los historiadores.
- **Cambios competitivos (ronda 8, 04):** «sí». Entran:
  - un triángulo de contadores más marcado;
  - el lancero en la edad I;
  - sitios que paguen;
  - asedio de área esquivable, con ataque al suelo.

  Los hitos más cortos y la empalizada se deciden en las iteraciones, con medidas.
- **Pedido:** «Iterá al menos dos veces, hasta que estemos cerca de un esport en cuanto a diseño». Ciclo: implementar, que los expertos revisen la competitividad, ajustar, y otra vez.

## Versiones para amigos (2026-11-20, `proceso/44`)

### C-102 · ¿Dónde va el relevo?
Para jugar por internet, los dos se conectan a un relevo (`server/relevo.py`). Opciones, con los pasos en `44-version-para-amigos/guia-relevo-y-versiones.md`:
a) En tu PC, con el puerto 47900/TCP abierto en el router: gratis, pero solo anda con la PC prendida, y si tenés CGNAT no se puede · b) Oracle Cloud Always Free: gratis y siempre prendido, pero con más vueltas para crearlo · c) Un VPS de 4–6 USD por mes (Hetzner, DigitalOcean): lo más simple y estable *(por defecto, si querés que esté siempre)*

Cuando lo tengas, poné `RELEVO=host:47900` en `~/.config/raices/publicar.env`. Así los amigos solo escriben el código de la sala.

**Respuesta:** c) Un VPS de 4–6 USD por mes (Hetzner, DigitalOcean): lo más simple y estable (2026-11-26, página de consultas). **Aplicado:** lista corta para crear el VPS (Hetzner CX22), instalar el relevo con la unidad de systemd y abrir el 47900 en `proceso/44-version-para-amigos/guia-relevo-y-versiones.md` (proceso/54). Falta que lo crees vos.

### C-103 · Página de itch.io
Para que la app de itch les actualice el juego solo, hace falta una página. Va con estos pasos: crearla en modo **Restricted** o **Draft**, correr `butler login`, poner `ITCH_TARGET=usuario/raices` en `~/.config/raices/publicar.env` y correr `tools/publicar.sh --subir`. ¿Cómo entran los amigos?
a) Con una clave de descarga por amigo *(por defecto)* · b) Con una contraseña de página para todos · c) Nada de itch por ahora: les mando los zip a mano

**Respuesta:** a) Con una clave de descarga por amigo (2026-11-26, página de consultas). **Aplicado:** pasos de las claves de descarga en la misma guía (proceso/54). Falta que crees la página.

### C-104 · Nombre de la versión
Hoy la versión es `AAAA.MM.DD-commit` (por ejemplo `2026.11.20-1a2b3c4`). ¿Te sirve, o preferís un número (0.1, 0.2…) que subas vos?
a) Fecha y commit *(por defecto)* · b) Número a mano, más el commit

**Respuesta:** a) Fecha y commit (2026-11-26, página de consultas). **Aplicado:** ya estaba (proceso/54).

### C-105 · 3D local: ¿seguimos? (proceso/43)
Hunyuan3D-2mini turbo da formas buenas en la PC (ver `proceso/43-3d-local/index.html`). Para seguir hacen falta cosas que no hago solo: (1) instalar el toolkit de CUDA 12.8 con un gcc 13 o 14 (para la textura propia de Hunyuan); (2) aceptar la licencia de Stable Fast 3D con tu cuenta de Hugging Face, si querés compararlo; (3) Mixamo, con tu cuenta, si el autorrig de Blender no alcanza. ¿Qué hacemos?
a) Pasar los aldeanos y edificios de los incas a esta cadena y probar el rig en Godot *(por defecto)* · b) Primero la textura de Hunyuan (instalás el toolkit) · c) Dejarlo acá y seguir con Meshy

**Respuesta:**

### C-106 · Modelos del pipeline 3D en el juego (proceso/47)
Los cuatro modelos nuevos (aldeano, kancha, kallanka y caballo, con textura de Hunyuan3D-Paint) están en `assets/generados/modelos/local/` y no se usan todavía. Ver el antes y después en `proceso/47-pipeline-3d/README.md`.
a) Usar ya la kancha y la kallanka (estáticas) en los incas y dejar el aldeano para cuando `AldeanoAnimado` acepte modelos riggeados *(por defecto)* · b) Usar los cuatro ya, con el aldeano quieto como el GLB de hoy · c) Esperar a pasar todas las civilizaciones por el pipeline

**Respuesta:** a) Usar ya la kancha y la kallanka (estáticas) en los incas y dejar el aldeano para cuando `AldeanoAnimado` acepte modelos riggeados (2026-11-26, página de consultas). **Aplicado:** modelos del pipeline en el juego, un renglón de `estilo.modelos` por modelo: kancha y kallanka incas, y casa y capital de guaraníes, Etiopía, Palmares y Ayutthaya; la ruka mapuche también. El lof mapuche **volvió** al de Meshy porque se ve más chico que una casa. Los aldeanos siguen como estaban (proceso/54).
### C-107 · Los otros 11 aldeanos de Meshy (proceso/56, «Aldeano de prueba»)
El aldeano inca de prueba salió bien: pose A, manos vacías, túnica roja, rig propio con KayKit, herramientas y color del equipo (ver `proceso/56-rig-y-color/index.html#prueba`). Los 11 que faltan cuestan 330 créditos (30 cada uno). La hoja del inca no tenía tocado y el modelo salió sin vincha.
a) Generar los 11 con la receta, agregando a cada hoja el tocado de su pueblo (sin rojo) *(por defecto)* · b) Generar los 11 tal cual, sin tocado · c) Primero conectar el inca al juego y verlo en partida

**Respuesta:** a) agregar el tocado de cada pueblo a las hojas (2026-11-29, página de consultas). Nota: los 12 aldeanos ya se hicieron sin tocado (proceso/57); rehacerlos con tocado cuesta 30 créditos cada uno y quedan 48, así que va con los créditos del mes próximo.

### C-108 · Aldeanos de Meshy que no entraron (proceso/57, «En el juego»)
En el juego ya están los hombres de cinco pueblos y las mujeres inca, guaraní, de Palmares y siamesa. Quedaron afuera tres: el hombre mapuche (la malla de 98 MB se rompe al diezmarla), la mujer etíope (la cara parece de una nena) y la mapuche (la cara sale blanca y de muñeca). Las dos mujeres ya están riggeadas.
a) Regenerar los tres con Meshy, el mapuche con `--remesh --poli=15000` (90 créditos) *(por defecto)* · b) Regenerar solo el mapuche y aceptar las dos mujeres como están · c) Dejar los tres con la figura de KayKit por ahora

**Respuesta:** a) regenerar los tres (2026-11-27).

**Aplicado** (2026-11-27): los tres regenerados con el remesh de Meshy (la sesión principal) y pasados por la receta: `mapuches_m`, `mapuches_f` y `etiopia_f` en `data/arte_animaciones.json → modelos.por_civ`. Mallas enteras, caras adultas del pueblo, manos vacías; 0 vértices sin peso. Capturas en `proceso/57-aldeanos-meshy`, «Los tres que faltaban».

## Tamaños como AoE4 (2026-11-28, `proceso/59`)

### C-109 · El lof mapuche: ¿3×3 o 4×4?
El centro pasa a 4×4 en todos lados, pero el lof es «un centro chico» a propósito: los mapuches levantan varios. Lo dejé en 3×3 (también el mocambo de Palmares, que es una aldea secundaria).
a) Dejar el lof y el mocambo en 3×3, como centros chicos *(por defecto)* · b) Lof en 4×4 como cualquier centro · c) Los dos en 4×4

**Respuesta:** a) Dejar el lof y el mocambo en 3×3, como centros chicos (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): ya estaban en 3×3; no cambió nada. Además, el lof cuesta más por cada lof (C-120).

### C-110 · La maravilla: ¿6×6 o 4×4?
La regla dice «lo grande, 4×4», pero en las capturas no hay maravilla, y en AoE4 es claramente más grande que un hito. La dejé en 6×6.
a) 6×6, más grande que los hitos *(por defecto)* · b) 5×5 · c) 4×4 como los hitos

**Respuesta:** a) 6×6, más grande que los hitos (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): ya era de 6×6; no cambió nada.

### C-111 · La casa del arco guaraní (2×2)
El campo de tiro pasa a 3×3, pero el guaraní tiene su *guyrapa róga* en 2×2 a propósito («más chica, para levantarla entre los árboles»). La dejé así.
a) Dejarla en 2×2 *(por defecto)* · b) 3×3 como los demás

**Respuesta:** b) 3×3 como los demás (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): la *guyrapa róga* pasa a 3×3 (`guaranies.json → edificios.campo_tiro.tam`). La IA la sigue ubicando (civ_smoke, mapas_smoke) y las misiones guaraníes entran en su mapa (`tests/escenarios_caben.gd`).

### C-112 · El mercado neutral del mapa (3×3)
El mercado propio pasa a 4×4; el neutral (feria, puerto de río) es parte del generador de mapas y lo dejé en 3×3, como los puestos de comercio de AoE4, que son más chicos que un mercado.
a) Dejarlo en 3×3 *(por defecto)* · b) 4×4 como el mercado propio (hay que tocar el generador)

**Respuesta:** b) 4×4 como el mercado propio (hay que tocar el generador) (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): el mercado neutral es de 4×4 y el generador (`sim_comercio.gd`) lee el tamaño de los datos en lugar de suponer 3×3 (lugar libre, tala, nivelado, espejo en el 1 contra 1, centro de la huella en los mapas para N). Es lo único que cambia el hash de `test_determinism` (3617052205 → 3519689149): con 3×3 da el de antes. `tests/mapas_smoke.gd` arma los 13 terrenos.

## Caminos, muros y árboles (2026-11-28, `proceso/64`)

### C-113 · Caminos para los otros pueblos
Solo el Tawantinsuyu construye caminos (el Qhapaq Ñan, empedrado). Dejé lista la huella de tierra para cualquier otro pueblo que tenga caminos (una misión o un cambio futuro), pero ninguno los construye hoy. En el AoE4 los senderos entre edificios salen solos del suelo pisado.
a) Dejarlo así: caminos solo incas; los otros tienen el suelo pisado de los aldeanos *(por defecto)* · b) Senderos de tierra automáticos entre los edificios de cada base (solo imagen) · c) Que todos puedan construir caminos de tierra (cambia mecánicas)

**Respuesta:** a) Dejarlo así: caminos solo incas; los otros tienen el suelo pisado de los aldeanos (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): nada que cambiar: caminos solo incas, suelo pisado para los demás.

### C-114 · Alto de los árboles
Los árboles bajaron de 4,5–5,8 aldeanos a 3,8–4,8 (el AoE4 los tiene en 3,5–5), y los arbustos de 1,2 a 0,9 aldeanos (`data/reglas.json → escala_visual`). La araucaria y la palmera quedan las más altas.
a) Así *(por defecto)* · b) Más bajos todavía (3–4 aldeanos) · c) Volver a los de antes

**Respuesta:** a) Así (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): los árboles quedan como están; no cambió nada.

## Diseño competitivo tras el torneo de expertos (2026-11-28, `proceso/35`)

> Problemas que encontraron el torneo de estilos (180 partidas de IA experta) y el panel (5,75 de 10). Cada consulta trae opciones; la recomendada lleva *(por defecto)*. Se pueden elegir varias, separadas por comas, en el texto libre.

### C-115 · (competitivo) El hostigamiento domina (70 %)
Golpear aldeanos y campamentos rinde demasiado y defenderlos casi no rinde. En AoE4 la respuesta son las torres de avanzada baratas, los aldeanos que se refugian y la armadura de los aldeanos.
a) Puesto de vigía barato con flechas junto a los campamentos, más una mejora de armadura de aldeanos en la II *(por defecto)* · b) Los campamentos pueden refugiar aldeanos y disparan · c) La caballería ligera hace menos daño a aldeanos y edificios · d) Las incursiones de la IA más caras: menos y más grandes

**Respuesta:** a) Puesto de vigía barato con flechas junto a los campamentos, más una mejora de armadura de aldeanos en la II (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): **puesto de vigía** (`edificios.json → puesto_vigia`): 1×1, 60 de madera, flechas, bono contra lo liviano y refugio para 3 aldeanos; solo a 6 casillas o menos de un almacén propio. **Ropa acolchada** en la II (`tecnologias.json → armadura_aldeanos`): +2 de armadura contra la distancia, +1 contra el cuerpo a cuerpo y +20 % de vida a los aldeanos. La IA (`reglas.ia_vigias`, `sim_ai._watch_posts`) compra la mejora y levanta un puesto junto a cada almacén lejos de sus centros (normal y difícil 2, experta 4, fácil ninguno), y la campana mira también los puestos.

### C-116 · (competitivo) El castillo rápido no paga (31 %)
Subir rápido a la III no da un salto de poder. En AoE4 la edad de castillos trae caballeros, ballestas y la herrería II.
a) Cada pueblo recibe en la III una unidad o mejora militar fuerte propia, más la herrería II *(por defecto)* · b) El hito de la III da un bono militar claro (por ejemplo +15 % de ataque cerca del hito) · c) La III más barata o más rápida de levantar · d) Una mejora económica grande en la III

**Respuesta:** a) Cada pueblo recibe en la III una unidad o mejora militar fuerte propia, más la herrería II (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): la herrería II ya estaba en la III. Lo propio, con lo que ya había (movido o reforzado, nada nuevo): Tawantinsuyu, *champi* +1 → +2 al choque; mapuches, *kawellu* pasa de la IV a la III, con la rebaja de los montados en 5 % (era 10 %), y el *lawen* a la IV; guaraníes, *u'y hatã* (+1 a la distancia) pasa de la IV a la III, y el *pohã ñana* a la IV; Etiopía, cota de malla +1 → +2 de armadura; Palmares, *sanguar* 15 → 25 %; Ayutthaya, el *ngao* con 150 de vida y 11 de ataque (130 y 9). Siguen 2 · 3 · 3 saberes por edad (`tests/saberes.gd`).

### C-117 · (competitivo) La edad IV decide casi todo
En 174 de 180 partidas alguien llega a la IV, y la edad más alta gana 74 de 76 veces. Llegar antes a la IV pesa más que el ejército o el mapa.
a) La IV más cara y lenta, y su ventaja militar más chica: la élite de la III compite (regla del ×2 más estricta) *(por defecto)* · b) Mecánicas de remontada: defensa más barata y fuerte para el que va atrás de edad · c) Las mejoras de la IV como elecciones excluyentes (economía o guerra), no todas · d) Dejarlo: en AoE4 también pasa bastante

**Respuesta:** a) La IV más cara y lenta, y su ventaja militar más chica: la élite de la III compite (regla del ×2 más estricta) (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): el hito de la IV cuesta 2200/1500/500 (1800/1200/400) y tarda 270 s (210); los élite suman +5 % de ataque (+10 %) y la herrería III de ataque +1 (+2); los veteranos de la III, +10 % de ataque y de vida (+5/+5). En `tools/modelo_progreso.py`, lo que compra la IV pasa de ×1,27–1,49 a ×1,23–1,43 del poder de la III (D-035).

### C-118 · (competitivo) Defender no paga
Las tortugas quedan parejas (51 %), pero defender un ataque no deja ventaja.
a) Torres y fortalezas más baratas y fuertes contra unidades ligeras, y reparar más rápido en edificios propios *(por defecto)* · b) Bono de combate cerca de un hito o centro propio (aura de defensa) · c) La empalizada en la I más barata · d) Las bajas del atacante dan botín al defensor

**Respuesta:** a) Torres y fortalezas más baratas y fuertes contra unidades ligeras, y reparar más rápido en edificios propios (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): torre 150 → 100 de piedra y 1000 → 1200 de vida; fortaleza 450 → 350 de piedra y 3500 → 4000 de vida (las propias de cada pueblo bajan la piedra igual); las dos con +3 contra la distancia, el explorador y los montados livianos (`ligero`: el jinete y los que heredan de él). Reparar lo propio, 50 % más rápido (`reglas.reparacion_propia_pct`).

### C-119 · (competitivo) Los sitios sagrados terminan la mitad de las partidas
Las partidas terminan por sitios 90 veces de 140 que terminan en el mapa. Pueden quedar como la forma principal de ganar, o como una más.
a) Tomar los sitios recién desde la II y alargar la cuenta para ganar *(por defecto)* · b) Pedir todos los sitios, no la mayoría · c) Dejarlo: es parte de la identidad del juego · d) Que den más riqueza y menos victoria

**Respuesta:** «¿Quién puede tomar los sitios? Solo deberían ser unidades religiosas; eso debería limitar las capturas» (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): como en AoE4, **solo la unidad religiosa toma los sitios** (`reglas.sitios.captura_solo_religiosos`, D-034); cualquier otra del rival junto al sitio la frena. Ningún pueblo tenía una: se sumó una unidad común que no pelea ni cura (`unidades.guia`, desde la II, junto al explorador), con nombre y figura de maqueta por pueblo. La IA entrena hasta dos y las lleva con escolta (`reglas.ia_guias`). El tutorial y el Arte de la guerra la dan al empezar. Los nombres van a consulta: ver C-124.

### C-120 · (competitivo) Palmares entre expertos (20 %) y el lof mapuche barato (68 %)
Palmares no entrena aldeanos en un centro, sino que los suma con la fama, así que expandirse no le sirve. El lof mapuche es un centro barato y los mapuches se expanden demasiado fácil.
a) Palmares: cada mocambo suma fama o gente según su tamaño, y un mocambo grande funciona como un centro chico. Mapuches: el lof cuesta más por cada lof que ya tengan *(por defecto)* · b) Solo Palmares · c) Solo mapuches · d) Dejarlo para la próxima ronda de balance

**Respuesta:** a) Palmares: cada mocambo suma fama o gente según su tamaño, y un mocambo grande funciona como un centro chico. Mapuches: el lof cuesta más por cada lof que ya tengan (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): Palmares (`modulos.mocambo_crece`): cada casa propia a 6 casillas de un mocambo le suma 3 de fama por minuto (hasta 6 casas); con 4 o más es un mocambo grande y recibe una persona cada 45 s sin gastar fama. La IA pone las casas junto al mocambo más chico y la experta se expande con mocambos (`ia_expansion`). Mapuches: el lof cuesta 45 % más por cada lof propio (110, 159, 209… de madera; `costo_sube_pct`; medido en el torneo normal: con 30 % los mapuches quedaban en 80 %, con 60 % en 35 %), y la IA paga lo que cobra la simulación (`Sim.build_cost`).

### C-121 · (balance) Etiopía al borde (35 %)
Cuando la corte se muda, las granjas quedan lejos del depósito y la comida cae (los viajes pasan de 2 a 7 segundos).
a) La IA etíope muda también las granjas, o deja un granero junto a ellas *(por defecto)* · b) Al mudarse, la corte deja un depósito donde estaba · c) Las dos cosas

**Respuesta:** b) Al mudarse, la corte deja un depósito donde estaba (2026-11-29, página de consultas). **Aplicado** (2026-11-29, `proceso/69-diseno-competitivo`): al mudarse, la corte vieja deja un *gotära* (granero, 2×2) en medio de su huella (`etiopia.json → corte_nueva.funda_corte.deja`).

### C-122 · (rendimiento) El 4 contra 4 tardío va a 7 cuadros por segundo
Con 786 unidades en el minuto 40, el cuadro es todo CPU: la simulación se lleva unos 60 ms por cuadro, la vista 28 y la interfaz el resto; la placa de video sobra (`proceso/70-rendimiento-y-red`). El menú de gráficos no lo cambia.
a) Llevar la simulación a otro hilo (es pura, sin nodos) con un doble búfer de lo que lee la vista, y que la vista y la interfaz solo recorran lo que se mueve o está en pantalla *(por defecto)* · b) Primero lo barato: los recorridos completos por tick de la simulación (como `detected_by` al elegir blancos) y de la interfaz, y medir otra vez · c) Dejarlo: el 4 contra 4 tardío es raro

**Respuesta:** a) Llevar la simulación a otro hilo con doble búfer, y que la vista y la interfaz solo recorran lo que se mueve o está en pantalla (2026-11-29, página de consultas).

**Aplicado** (2026-12-06, `proceso/79-simulacion-en-hilo`): los ticks corren en un hilo mientras la vista dibuja con una foto del tick anterior; la vista, el minimapa, el control y las barras recorren solo lo que se ve o cambia. El 4 contra 4 tardío pasa de 7,7 a 13,3 fps; hash igual. `--sim-hilo=0` vuelve a un solo hilo. Lo que falta para pasar de ahí está en la etapa: que la interfaz lea una foto y el hilo siga de un cuadro al otro.

### C-123 · (red) El relevo por TCP con pérdida de paquetes
Directo por ENet, la ráfaga sin reenvío dejó el juego parejo hasta 300 ms y 5 % de pérdida. Por el relevo (TCP) un paquete perdido frena todo lo de atrás: con 300 ms y 5 % hay tirones de hasta 2,7 s.
a) Pasar el relevo a UDP (ENet en el servidor) con la misma ráfaga *(por defecto)* · b) Dejar TCP: con pérdidas normales (menos de 1 %) no se nota

**Respuesta:** pregunta del autor (2026-11-29): «Explicá más sobre esto». Explicación en el chat. **Aplicada: a) (por defecto, tras la explicación)** (2026-12-06, `proceso/82-relevo-udp`): la ráfaga y los ping van por UDP en el mismo puerto y lo confiable sigue por TCP; si el UDP no pasa, todo va por TCP solo. A 300 ms y 5 % por el relevo, de 6,4 s frenado en 70 tirones a 0,1 s. Si preferías la b), se vuelve con `relevo.udp: false` en `data/red.json`.

## Unidades religiosas (2026-11-29, `proceso/69`)

**Respuesta:** a) Relevo por UDP, como ya estaba aplicado. Cerrada (2026-12-18, página de consultas).

### C-124 · ¿Quién toma los sitios en cada pueblo?
Para C-119 hacía falta una unidad religiosa y ningún pueblo tenía una. Sumé una que no pelea ni cura y que solo toma los sitios. Donde la tradición es una institución con nombre claro, es su religioso; donde los historiadores pidieron dejar afuera de las mecánicas al especialista de lo sagrado (la machi, el karai, el calundu), es una persona mayor que guarda la palabra. Todos los nombres llevan [verificar] y entran en las consultas a comunidades (`docs/diseno/29`, Q-29).
- Etiopía: **Monje (*mänäkos*)** · Ayutthaya: **Monje (*phra*)** · Tawantinsuyu: **Umu (sacerdote)**
- Guaraníes: **Tujá (anciano)** · Mapuches: **Kimche (sabio)** · Palmares: **Mais-velho (ancião)**

a) Así, y se confirma con cada comunidad *(por defecto)* · b) Religiosos en los seis (karai, ngenpin o machi, y un religioso de Palmares), después de consultar · c) Una sola figura común para todos («peregrino»), sin nombre propio

*Nota (2026-12-06, `proceso/81-arte-y-detalle`):* ya tienen retrato, ícono y figura 3D (sobre el aldeano de su pueblo, con bastón, sin nada sagrado en la mano). Se suman a la consulta: la faja del color del equipo sobre el hábito del *phra* y del *mänäkos*, el bastón del tujá (que no se lea como *yvyra'i*) y el retrato del umu con barba (a rehacer).

**Respuesta:** a) Así, y se confirma con cada comunidad (2026-12-10, página de consultas).

## Selección de pueblo (2026-12-02, `proceso/74`)

### C-125 · Estandartes, dificultad y el puesto de vigía en la casilla de Volver
La pantalla de elección de pueblo tiene un estandarte por pueblo hecho con su faja y una carga sacada de nuestro arte: llama (Tawantinsuyu), jinete (mapuches), remos de canoa (guaraníes), mula de las caravanas de sal (Etiopía), palmera (Palmares) y elefante de guerra (Ayutthaya); fuentes y motivos en `proceso/74-seleccion-de-pueblo`. Dificultad: guaraníes fácil; Etiopía, mapuches y Ayutthaya media; Tawantinsuyu y Palmares difícil. Aparte, `tests/grilla.gd` falla desde `proceso/69`: el puesto de vigía está en la casilla 11 de la grilla militar, la de Volver.
a) Estandartes y dificultad así; el puesto pasa a otra casilla libre de la grilla militar *(por defecto)* · b) Cambiar alguna carga o dificultad (decir cuál) · c) Dejar el puesto donde está y cambiar la prueba

**Respuesta:** a) Estandartes y dificultad así; el puesto pasa a otra casilla libre de la grilla militar (2026-12-10, página de consultas). **Aplicado:** el puesto ya está en la casilla C de economía (la militar no tenía libres).

## Combate y niebla (2026-11-28, `proceso/72`; fusionada el 2026-12-02)

### C-126 · (sonido) ¿Palabras breves en la lengua de cada pueblo al elegir y al ordenar?
El AoE4 responde con una palabra en la lengua de cada pueblo. Hoy Raíces responde con golpes y notas de sus instrumentos, sin voz (`proceso/72-combate-y-niebla`). Una palabra necesita hablantes, permiso y cuidado para no usar fórmulas rituales.
a) Seguir sin voz: golpes y notas, como ahora *(por defecto)* · b) Grabar palabras breves y cotidianas («vamos», «sí», «a trabajar») con hablantes de cada lengua, con consentimiento y crédito, después de las consultas a comunidades (C-74) · c) Solo en los pueblos con hablantes que ya colaboran, y los demás sin voz

**Respuesta:** b) Grabar palabras breves y cotidianas («vamos», «sí», «a trabajar») con hablantes de cada lengua, con consentimiento y crédito, después de las consultas a comunidades (C-74) — «¿Podemos intentar crearlas con IA?» (2026-12-10, página de consultas).

### C-127 · (arte) ¿Cómo seguir con el realismo de árboles y suelo? (`proceso/78-realismo-2`)
Los árboles ya son de tarjetas con hojas pintadas por FLUX, por especie y región, con viento; el suelo, texturas PBR de Poly Haven. Lo que más falta contra el AoE4 es grano fino en el suelo (piedritas, matas secas y helechos sueltos en todo el mapa, no solo junto al monte) y bajar la saturación del verde.
a) Seguir con lo mismo: más detalle suelto en el suelo y verde más apagado *(por defecto)* · b) Rehacer los árboles con modelos de alta (Meshy o el pipeline local) y hornear tarjetas desde ellos · c) Está bien así; pasar a otra cosa

**Respuesta:** a) por defecto (sin respuesta del autor). **Aplicado** (2026-12-06, `proceso/81-arte-y-detalle`): grano suelto en todo el mapa (piedritas, matas secas, pastitos, helechos chicos, florcitas y hojarasca por bioma, con MultiMesh y densidad por preset; `data/arte_vegetacion.json → grano`), verde apagado (hojas 72 %, pasto 74 %, suelo 64 %: el llano pasó de 0,35 a 0,29 de saturación, dentro del AoE4; la selva, de 0,52 a 0,45), sin la mancha negra bajo los edificios (sombra de contacto y suelo pisado en degradé) y +7–15 % de detalle fino. Falta el contraste (caminos y campos) y el verde de la selva.

## Mecánicas tipo AoE4 (2026-12-06, `proceso/83`, `docs/diseno/30`)

### C-128 · ¿Quiénes cargan y cómo?
Carga de caballería como el AoE4: si el montado llega corriendo desde lejos y en línea casi recta, el primer golpe pega de más; se recarga a los pocos segundos sin pelear. El lancero que la recibe de frente la anula y devuelve un golpe. Palmares no tiene montados: su respuesta serían los estrepes (después).
a) Cargan los montados de choque de mapuches, Etiopía, guaraníes (caballería de las misiones) y Tawantinsuyu (jinete de Manco); el elefante de guerra de Ayutthaya, en lugar de golpe de más, **pisotea** (reparte el daño en un radio chico); el elefante del rey, no *(por defecto)* · b) Igual, pero el elefante carga como un montado más, sin pisotón · c) Solo la caballería pesada, sin elefantes ni pisotón

**Respuesta:** a) Cargan los montados de choque de mapuches, Etiopía, guaraníes (caballería de las misiones) y Tawantinsuyu (jinete de Manco); el elefante de guerra de Ayutthaya, en lugar de golpe de más, **pisotea** (reparte el daño en un radio chico); el elefante del rey, no (2026-12-10, página de consultas).

**Aplicado** (`proceso/97-murallas-asedio-carga`): cargan el kona montado, el jinete noble, el jinete, el färäsäñña y el jinete oromo de Etiopía, la caballería de las misiones y el jinete de Manco (`carga_monta`: +10 a +12 al primer golpe y medio segundo de frenada). La carga vale si el montado recorrió 3 casillas o más en línea casi recta hacia su blanco (a menos de 2 casillas puede abrirse a su puesto) y lleva 10 s sin pelear. El **lancero a pie plantado la anula y devuelve un golpe**. El elefante de guerra **pisotea**: 60 % de su golpe a los enemigos a 1 casilla de él y un segundo de frenada; el elefante del rey no. En 10 contra 10: los jinetes cargan 9 veces contra guerreros y 0 contra lanceros (8 frenadas; quedan los 10 lanceros en pie en lugar de 7). Números en `reglas.carga`.

### C-129 · ¿Aceleración y frenado para quiénes?
Que las unidades tarden en tomar velocidad y en girar. A pie, eso vuelve torpe el pegar-correr-pegar de la distancia; en los grandes da peso y le da espacio a la carga.
a) Solo montados y elefantes (los elefantes más lentos para girar); a pie, como ahora *(por defecto)* · b) Todos, con la gente a pie casi inmediata · c) Ninguno: solo el giro en la vista

**Respuesta:** b) Todos, con la gente a pie casi inmediata (2026-12-10, página de consultas).

**Aplicado** (`proceso/97`): todos aceleran y frenan (`reglas.aceleracion`, en cada paso propio). A pie gana el 60 % de su velocidad por tick y se para de una; el montado, el 20 % y pierde el 35 % por tick quieto; el elefante, el 14 % y el 25 %. Un giro fuerte baja la velocidad (a pie, solo más de 90°, al 85 %; montado al 60 %; elefante al 45 %) y el montado y el elefante frenan al llegar a su lugar. `movimiento_qol --estricto` sigue OK y el `bench` queda en 4,46 ms.

### C-130 · Gente sobre la muralla: ¿de qué forma?
Para los tres pueblos con muro de piedra (Tawantinsuyu, Etiopía, Ayutthaya). Arriba, la distancia tira más lejos, recibe menos daño y no la alcanza el cuerpo a cuerpo de abajo, como en el AoE4. Los de empalizada (mapuches, guaraníes, Palmares) no suben: tienen «tiro desde la cerca» (menos daño de la distancia pegados por dentro).
a) **Adarve visible**: clic derecho en un tramo para subir, la gente se ve de pie en el muro, se camina de tramo en tramo por la cadena del muro, sin un segundo mapa de caminos *(por defecto)* · b) Un segundo plano pisable arriba de los muros, con sus caminos (más fiel, bastante más caro, abre las torres de asedio) · c) Solo un bono de cobertura a la distancia pegada al muro por dentro

**Respuesta:** a) **Adarve visible**: clic derecho en un tramo para subir, la gente se ve de pie en el muro, se camina de tramo en tramo por la cadena del muro, sin un segundo mapa de caminos (2026-12-10, página de consultas).

**Aplicado** (`proceso/97-murallas-asedio-carga`): clic derecho en un tramo de piedra (muralla, puerta o torre: 2, 2 y 3 lugares) y la tropa de a pie sube y se ve de pie en el paso de ronda; camina de tramo en tramo por la cadena (búsqueda en anchura sobre los tramos propios, sin otro mapa de caminos); la distancia tira +1 casilla y recibe 75 % de la distancia y 50 % del asedio; el cuerpo a cuerpo de abajo no la elige (le pega al muro) y el de arriba defiende la puerta (pega al pie con 60 %); si el tramo cae, bajan con 20 % de daño. Solo los pueblos con muro de piedra. Los de empalizada (mapuches, guaraníes, Palmares): **tiro desde la cerca** (su distancia detrás de la empalizada recibe 75 % de la distancia). La IA sube la distancia al muro cuando la atacan. Números en `reglas.adarve`, `reglas.tiro_cerca` e `ia_adarve`.

### C-131 · Ingenieros de asedio: ¿qué arma la infantería en el campo?
Mejora de la II que deja a la infantería armar el asedio en el campo con madera, sin taller (en el AoE4, la base de los ataques contra torres y murallas). Es el contrajuego a la tortuga y a las torres más fuertes de C-118. Los incas no tienen ariete documentado y el cañón de tacuara guaraní no es una obra de campo.
a) La infantería de todos arma **el ariete común**; incas y guaraníes, en lugar del ariete, arman un **mantelete** (escudo grande de madera y tacuara que cubre de las flechas a los que van detrás) *(por defecto)* · b) Solo los pueblos con ariete propio o común (Etiopía, Ayutthaya, mapuches, Palmares); incas y guaraníes sin la mejora · c) Todos arman el ariete común, sin excepción

**Respuesta:** a) La infantería de todos arma **el ariete común**; incas y guaraníes, en lugar del ariete, arman un **mantelete** (escudo grande de madera y tacuara que cubre de las flechas a los que van detrás) (2026-12-10, página de consultas).

**Aplicado** (`proceso/97`): mejora **Ingeniería de asedio** (II, en el cuartel: 75 de alimento y 75 de madera). Con ella, la infantería de a pie de cuerpo a cuerpo arma en el campo el **ariete de campo** (150 de madera, 25 s; 340 de vida) o, incas y guaraníes, el **mantelete** (80 de madera, 15 s): una obra que levantan los soldados y que al terminarse se vuelve la máquina. El mantelete no pega; la gente propia a 1,6 casillas, con el mantelete del lado del tirador, recibe 40 % de la distancia (con 6 arqueros en el muro, llegan a la puerta 5 de 6 guerreros en lugar de 1, con 350 de daño en lugar de 794). La IA, contra una base amurallada, compra la mejora y arma el asedio junto a su punto de reunión antes de salir. Entró junto con C-130, como pedían los expertos.

## Menú colorido y construcción (2026-12-06, `proceso/80`)

### C-132 · (teclas) ¿Paneles de construcción por edad con Q/W/E/R, como el AoE4?
El AoE4 agrupa lo que el aldeano construye por edad (I, II, III, IV) y elige el grupo con Q/W/E/R. Nuestra grilla (`proceso/52`) los agrupa por función: Q economía, W militar y defensa, y cada edificio tiene su casilla fija (Q W E R / A S D F / Z X C V), con lo que todavía no se puede en gris. Por edad se aprende rápido qué sale en cada una; por función, la tecla de un edificio no cambia en toda la partida.
a) Dejarla por función, como ahora *(por defecto)* · b) Por edad como el AoE4 (Q = edad I, W = II, E = III, R = IV), con una opción en Teclas para volver a la de ahora · c) Las dos: una pestaña arriba de la grilla elige por función o por edad

**Respuesta:** b) Por edad como el AoE4 (Q = edad I, W = II, E = III, R = IV), con una opción en Teclas para volver a la de ahora (2026-12-10, página de consultas). **Aplicado** (proceso/91): Q W E R abren las edades I a IV (las que no llegaron, en gris y se abren para mirar), comunes en casilla fija; Opciones → Teclas → «Construir por edad» vuelve a la grilla por función. Textos, hoja de atajos, F9 y autotest al día.

### C-133 · (interfaz) ¿HUD claro en la partida?
El menú y sus pantallas pasaron al tema claro (algodón y tinta, `proceso/80`). Hay una variante clara del HUD detrás de `data/interfaz.json → hud_estilo.tema_hud` (o `--tema_hud=claro`), apagada; la captura está en el README. Si se elige, falta pulir las letras de las teclas en las casillas, la ayuda «¿Cómo se usa?», el minimapa y algunos fondos fijos.
a) HUD oscuro como ahora; claro solo el menú *(por defecto)* · b) HUD claro por defecto, después de pulirlo · c) Las dos, elegibles en Opciones

**Respuesta:** b) HUD claro por defecto, después de pulirlo (2026-12-10, página de consultas). **Aplicado** (proceso/91): claro de fábrica (teclas, «¿Cómo se usa?», minimapa en sepia, avisos, ayudas, cola, pastillas y selección pulidos; `test_paleta` en los cinco modos); el oscuro, en Opciones → Interfaz → «HUD de la partida».

### C-134 · (arte) Fondo del menú de Palmares
En el fondo pintado de Palmares las casas salieron de madera con techo a dos aguas; las de los mocambos eran de *pau-a-pique* con techo de palma. Se eligió la versión con las casas chicas y lejos.
a) Rehacerlo con FLUX pidiendo casas de barro y palma, en la próxima tanda *(por defecto)* · b) Sacarlo de la rotación hasta tenerlo · c) Está bien así

**Respuesta:** a) Rehacerlo con FLUX pidiendo casas de barro y palma, en la próxima tanda (2026-12-10, página de consultas). **Aplicado** (proceso/91): una tanda de cuatro; elegida la que muestra casas chicas de *pau-a-pique* con techo de palma y la roza.

## Defensa del centro (2026-12-08, `proceso/86`)

### C-135 · (balance) ¿El jinete le pega menos a los edificios?
Sin aldeanos adentro, 6 jinetes le sacan a un centro 1500 de vida en 90 s (el choque pega 45 % a los edificios). En el AoE4 el jinete casi no le hace nada a un centro y lo que quema edificios es la infantería y el asedio.
a) Bajar el choque montado contra edificios (por ejemplo, al 20 %), medido en un torneo *(por defecto)* · b) Dejarlo: la campana y las flechas nuevas ya lo castigan · c) Otra

**Respuesta:** a) Confirmada la propuesta de antorchas, tal como está aplicada (`proceso/97`) (2026-12-18, página de consultas).

**Propuesta del equipo de batalla** (`proceso/97`, **para que el autor la confirme**). *Cómo es en el AoE4:* toda la tropa de cuerpo a cuerpo (y el aldeano) quema los edificios con una **antorcha**, un daño parejo que sube con la edad (10, 13, 16–17 y 20–21) y que no mira la armadura del edificio; el aldeano, 10 fijo, que además quema el asedio; la distancia casi no le hace nada a un edificio. El caballero **no** tiene más antorcha que el lancero: «quema en masa» porque llega primero, llega muchos y no le importan las flechas de una casa ([aoe4labs, mecánicas](https://aoe4labs.pages.dev/mechanics.html); [Wiki: Attack (AoE4)](https://ageofempires.fandom.com/wiki/Attack_(Age_of_Empires_IV))). Las mejoras que la tocan son las de la edad; *Flechas incendiarias* da a la distancia un poco de daño a edificios en la IV.
*Lo que proponemos para Raíces* (aplicado por defecto, en `reglas.antorcha`): **antorcha para todo el cuerpo a cuerpo, montados incluidos, igual por edad (8, 9, 11, 13)**, sin la armadura del edificio y **según el material**: lo de madera arde entero, lo de piedra al 55 %; los tramos, puertas y torres de piedra no arden. El aldeano, 4 contra edificios y 10 contra el asedio (sale a quemar el ariete). La distancia y el asedio siguen como estaban; los incendiarios mapuches conservan lo suyo (su bono de material). *Los historiadores:* el fuego es el arma del malón contra las estancias y los fuertes de madera de la frontera, y de las incursiones contra los techos de paja; la piedra de una llaqta, una amba o un kamphaeng no se quema con una antorcha [verificar en las fichas]. Por eso el material decide, no la clase de la unidad.
*Medido* (`tools/defensa_centro.gd`, el caso de `proceso/86`): 6 jinetes contra la llaqta vacía siguen sacando **1524 de vida en 90 s** (igual que antes: en la piedra, la antorcha de la II pega lo mismo que el choque al 45 %); contra una **casa de madera, la tiran en 15 s (antes 29)**; 6 guerreros contra el centro, 688 (antes 519); 6 honderos, 73 (antes 69). O sea: los montados queman rápido lo de madera (casas, almacenes, puestos), como los caballeros del AoE4, y contra el centro la respuesta sigue siendo alojar gente y la campana (con 10 adentro mueren los 6 en 77 s). Si el autor prefiere que el centro aguante más, se baja `material_pct.piedra` (por ejemplo, a 35).
a) Así *(por defecto, aplicado)* · b) Antorcha más fuerte para los montados (por ejemplo, ×1,3) · c) Volver a como estaba (sin antorcha)

### C-136 · (mapuches) ¿El lof se desarma y se muda?
El pedido decía «el lof, un centro más flojo pero móvil». Hoy es móvil porque hay varios, son baratos de reponer y la ruka refugia; desarmarlo como la kätäma etíope pide una unidad nueva que lo lleve.
a) Dejarlo así *(por defecto)* · b) Que se desarme y se arme en otro lado, como la kätäma (otra etapa)

**Respuesta:** a) Dejarlo así (2026-12-10, página de consultas).

### C-137 · (tutorial) ¿El que no se defiende tiene que perder?
Desde `proceso/84` el principiante que no se defiende en el tutorial gana igual con 3 aldeanos (la prueba acepta las dos salidas). La incursión le mata casi a todos.
a) Dejarlo: gana muy justo y aprende igual *(por defecto)* · b) Incursión más grande para que pierda

**Respuesta:** a) Dejarlo: gana muy justo y aprende igual (2026-12-10, página de consultas).

### C-138 · (Etiopía, hitos) La remonta en la II y el monasterio en la III
Para que cada edad tenga un hito de guerra sin que el monasterio dé combate (C-69), la Remonta bajó de la III a la II y el Monasterio subió de la II a la III, como hito de economía (tierras y escribas: renta de riqueza y mejoras de la III más baratas). Nombres y arte quedan (`proceso/87`, D-038).
a) Así *(por defecto)* · b) Volver al orden de antes y darle al monasterio de la II un efecto económico (la II quedaría con dos hitos económicos y sin tecla X)

**Respuesta:** a) Así (2026-12-10, página de consultas).

## Mecánicas núcleo y diversidad (2026-12-09, `proceso/90`, `docs/diseno/32`)

> Después de la corrección del autor («los 400 eran del modo; lo que importa es la diversidad»): consejo de expertos, historiadores y un jugador nuevo. Solo diseño. Las C-128 a C-131 siguen abiertas; el consejo recomienda las opciones por defecto, con B1 y B2 juntas.

### C-139 · (modo) ¿Un modo «Mando», la versión respetuosa del regicidio?
Un modo de partida (como la maravilla, se elige en el menú) en el que cada jugador pierde cuando cae todo su **mando**. Los historiadores no aceptan un «matá al rey» igual para todos: un «matá al Inca» repite el relato de Cajamarca, los mapuches elegían otro *toqui* cuando caía uno, y la muerte de Zumbi es una memoria viva. Por eso el mando es distinto por pueblo y **sin nombres de personas reales**: Etiopía, la corte (*kätäma*) que se muda; Ayutthaya, el jefe sobre un elefante de guerra; Tawantinsuyu, cuatro *apu* (uno por *suyu*); mapuches, un *lonko* por lof; guaraníes, el *mburuvicha* de cada aldea; Palmares, un *capitão* por mocambo. Los centralizados tienen un mando fuerte y único; los descentralizados, varios y más frágiles. Todo [verificar] y con la consulta a comunidades (`docs/diseno/29`).
a) Sí, como modo de partida, con el mando por pueblo como arriba, después de la consulta a comunidades *(por defecto)* · b) Más simple: el mando es siempre un edificio (la capital o la corte), sin unidades · c) No hacer el modo

**Respuesta:** c) No hacer el modo (2026-12-10, página de consultas).

### C-140 · (pueblos) La convocatoria: ¿para qué pueblo?
Un ejército que llega de una vez, con cargas limitadas (el «tema» de los pueblos nuevos del AoE4: le da al castillo rápido algo que cobrar y al relator un momento). Para **un** pueblo (D-003).
a) **Ayutthaya**: la leva de los *phrai* por su *krom*, desde la III, pagada en alimento; es el pueblo más bajo entre expertos (26 %) *(por defecto)* · b) Etiopía: el *kitet*, el llamado de la corte a las armas · c) Mapuches: la junta del malón · d) Ninguno por ahora

**Respuesta:** d) Ninguno por ahora — «¿Tiene sentido histórico?» (2026-12-10, página de consultas).

**Respuesta:** a) Ayutthaya: la leva de los *phrai* por su *krom* — «Y pensemos algo similar para los mapuches con el malón» (va a la etapa 4 de lo común y lo propio, como firma distinta: la junta de los lof, por acuerdo y no por leva) (2026-12-18, página de consultas).

### C-141 · (mapas) ¿Mapas por la pregunta que hacen?
Hoy los 13 terrenos son biomas, y nunca medimos si un mapa cambia qué plan gana. Propuesta: cinco mapas por función, con el bioma como piel: **Pampa abierta** (¿atacás temprano?), **Cerro del medio** (un solo sitio en la cima, como el rey de la colina), **Río con vados** (¿por dónde se cruza?), **Monte cerrado** (¿dónde te esconden?) y **Riqueza al medio** (casa pobre en riqueza y piedra; vetas ricas y caza lejos y expuestas). En todos, la caza grande y una veta rica lejos rinden más que las de casa.
a) Los cinco, con el bioma elegible aparte *(por defecto)* · b) Los cinco, pero sin la Riqueza al medio (la casa sigue igual en todos) · c) Solo el Cerro del medio, y el resto queda como está

**Respuesta:** a) Los cinco, con el bioma elegible aparte (2026-12-10, página de consultas).

**Aplicado** (`proceso/92-mapas-con-pregunta`): Pampa abierta, Cerro del medio, Río con vados, Monte cerrado y Riqueza al medio, cada uno esculpido en el marco de cada base (`src/sim/sim_formas.gd`, `reglas.json → terrenos.<t>.forma`), con 2 a 8 jugadores; el bioma va aparte (Andes, Wallmapu, Mata atlántica, Tierras altas etíopes, Llanura siamesa; al azar, el de alguno de los pueblos). «Al azar» elige entre los cinco; los trece de antes siguen como clásicos. Validador `tests/mapas_validos.gd` y torneo de estilos por mapa.

### C-142 · (tempo) ¿Se anuncia a todos el cimiento del hito de la IV?
Gana el de más edad 48 de 50 (`proceso/69`). En el AoE4 la regla es «no pelees mientras subís», y el hito en obra es el blanco que todos buscan. Avisar a todos cuando alguien pone el cimiento de la IV (aviso y un punto en el minimapa, sin revelar lo de alrededor) le da una ventana al que va atrás sin regalarle nada: tiene que ganar la pelea.
a) Sí, aviso y punto en el minimapa para el hito de la IV *(por defecto)* · b) Para los hitos de la III y de la IV · c) No: solo se sabe si se ve

**Respuesta:** c) No: solo se sabe si se ve (2026-12-10, página de consultas).

---

> `proceso/99-hito-diversidad` (el hito después de las oleadas 1 y 2): línea de base con las herramientas nuevas, balance por datos y la ronda de testers.

### C-143 · (ritmo) ¿Abaratamos la II como en el AoE4?
La II llega a las 6:20 de mediana (AoE4: 4:18–4:40) y la primera escaramuza a las 6:22 (AoE4: 1:20–4:50). Probado con las mismas 45 partidas: la II a 400 de alimento y 200 de riqueza (hoy 500/300, el precio del AoE4) la trae a las 5:06; con 120 s de obra además, a las 4:50. Pero la IA sube apenas le alcanza y se queda sin aldeanos ni tropa: **los guaraníes caen a 0–13 %** y Ayutthaya sube a 80–86 %. Solo el tiempo de obra (120 s) mueve apenas 15 s. Hoy no se aplica nada.
a) Dejarlo como está; el ritmo temprano se busca por otro lado (la IA que acosa antes, mapas con comida expuesta) *(por defecto)* · b) La II a 400/200 y, en la misma etapa, enseñarle a la IA a no subir sin su mínimo de aldeanos y tropa (con un torneo para volver a balancear) · c) Solo el tiempo de obra de la II a 120 s

**Respuesta:** b) La II a 400/200 y enseñarle a la IA a no subir sin su mínimo de aldeanos y tropa, con un torneo para rebalancear (2026-12-11, página de consultas).

---

## Lo común y lo propio (2026-12-10, `proceso/112`, `docs/diseno/33`)

> La decisión del autor: «una base común grande, igual para todos, y cada pueblo con algunas cosas propias, no todos con el mismo tipo de cosa propia». Panel: director, sistemas, veterano del AoE4, arte, artista técnico e historiadores. Solo análisis y plan; nada cambió en el juego. Si otra etapa usó estos números al juntar con `main`, se renumeran.

### C-148 · (diseño) ¿Se aprueba el plan «lo común y lo propio» (P-007)?
Hoy cada pueblo tiene 15 a 22 cosas distintas de la base y **todos tienen el mismo tipo de cosa propia** (centro con números propios, motor de riqueza, 8–10 saberes, maravilla con efecto). El plan: un núcleo común de 15 papeles de edificio y 13 líneas de unidades con los mismos números, tecla e ícono; una gramática de siluetas con una señal de papel igual en todos (dianas, armero, cerco, grúa, mástil); y 3 a 5 firmas por pueblo, de tipos distintos. En 5 etapas: (1) sacar el ruido solo con datos, (2) el núcleo de producción común, (3) las siluetas en el arte, (4) las firmas, (5) que se lean. Los 36 hitos no se tocan.
a) Sí, en ese orden *(por defecto)* · b) Sí, pero el arte (etapa 3) primero, porque es lo que más se ve · c) Solo las etapas 1 y 3 (sin cambiar qué edificio entrena qué) · d) No

**Respuesta:** a) Sí, en ese orden (2026-12-11, página de consultas).

### C-149 · (pueblos) Tawantinsuyu: ¿cuáles son sus firmas?
Propuesta: **qhapaq ñan** (camino), **mit'a** (recurso propio, la qollqa como granero que sube el tope), **chaski** (explorador propio, como el de los escoceses) y **warak'a** (la honda más larga y el boleador). Dejan de ser firma: el taller de tejido y el cumbi (la riqueza sale de la mina, C-156), el andén como edificio aparte (la granja inca se puede poner en ladera), el tambo (se junta con el camino), los galgueros, y el asedio del campo de tiro (pasa a un taller común).
a) Así *(por defecto)* · b) Así, pero el cumbi se queda (la tela era la riqueza del Estado) y el chaski deja de ser firma · c) Así, pero el andén sigue como edificio propio

**Respuesta:** a) Así (2026-12-11, página de consultas).

### C-150 · (pueblos) Mapuches: ¿cuáles son sus firmas?
Propuesta: **lof** (asentamiento disperso, D-023), **ruka** (casa-depósito, D-036), **corral y malón** (la riqueza que camina y se roba) y **relevo**. El corral pasa a ser su establo (entrena los montados) con el ganado encima. Dejan de ser firma: el sigilo (C-157), el tiro desde la cerca y el hoyo con estacas (queda el fojo de Palmares). Los arqueros pasan del cuartel a un campo de tiro. El lof sigue en 3×3 pero con la silueta del centro (mástil y plaza).
a) Así *(por defecto)* · b) Así, y el sigilo se queda también (la emboscada de Lautaro está documentada) · c) El lof pasa a 4×4 como el centro común

**Respuesta:** a) Así (2026-12-11, página de consultas).

### C-151 · (pueblos) Guaraníes: ¿cuáles son sus firmas?
Propuesta: **kokue** (la granja propia: se agota, se quema y deja yerbal), **potirõ** (construir juntos, D-017), **misión o monte** (D-019), **monte** (único dueño del sigilo y la emboscada) e **ygá** (la canoa). Convergen: el tapyi (granero y leñera comunes), las tasas propias del ava, el arquero y el lancero más débiles, la guarnición de 20 del centro y el tiro desde la cerca.
a) Así *(por defecto)* · b) Así, pero sin el sigilo (lo tiene otro pueblo, C-157) · c) Así, pero la canoa no cuenta como firma

**Respuesta:** a) Así (2026-12-11, página de consultas).

### C-152 · (pueblos) Etiopía: ¿cuáles son sus firmas?
Propuesta: **kätäma** (la capital que se muda y extrae amole), **gult** (tributo sin aldeanos), **altura** (la amba) y **nobles a caballo desde la I** (establo y guerrero montado en la I). Convergen: el jabalinero de 4000 de alcance, el chewa de 155 de vida, el mosquetero de la IV y la pieza ligera (números comunes). Los jabalineros pasan del cuartel a un campo de tiro (nuevo).
a) Así *(por defecto)* · b) Así, pero el jabalinero se queda con su alcance corto (es otra arma) · c) Sin los nobles desde la I (el establo en la II como todos)

**Respuesta:** a) Así (2026-12-11, página de consultas).

### C-153 · (pueblos) Palmares: ¿cuáles son sus firmas?
Propuesta: **fama y acogida** (no entrena aldeanos), **mocambos** (depósito y acogida que crecen con las casas), **cercas con estrepes** (con los fojos y el tiro desde la cerca) y **entradas** (el saqueo da fama). La cerca real pasa a ser la piel del centro común (hoy un anillo de 2800 de vida que se lee fortaleza). Los oficios, según C-156. Pierde el sigilo (C-157). Flecheiros, zagaieiros y espingardeiros salen de un campo de tiro (nuevo). La mit'a inca y la fama son «recurso propio» los dos: el panel lo acepta porque uno es trabajo y el otro gente.
a) Así *(por defecto)* · b) Así, y la cerca real se queda como centro propio · c) Así, y los oficios se quedan (aunque C-156 diga otra cosa)

**Respuesta:** a) Así (2026-12-11, página de consultas).

### C-154 · (pueblos) Ayutthaya: ¿cuáles son sus firmas?
Propuesta: **elefante del rey** (depósito que camina y cobra el suai), **barrio extranjero** (uno solo, que se pone eligiendo la comunidad: japonesa, portuguesa o china), **chang suek** (elefante de guerra, con el kraal como su establo) y **khlong** (el arrozal junto al agua). Convergen: las 3 flechas del wang, el barrero solo de riqueza, el guerrero de 12 de ataque, el cañón de muralla. Los defensores de Suan Phlu se juntan con la élite del ngao. Suma empalizada.
a) Así *(por defecto)* · b) Así, pero los tres barrios siguen separados · c) Sin el khlong como firma (el arrozal pasa a ser la granja común)

**Respuesta:** a) Así (2026-12-11, página de consultas).

### C-155 · (núcleo) ¿Establo y taller para todos?
El núcleo del AoE4 no tiene huecos: todos tienen establo y taller. Hoy faltan el establo en el Tawantinsuyu, los guaraníes y Palmares y el taller en el Tawantinsuyu, los mapuches y Palmares. **El panel no se pone de acuerdo:** el veterano los quiere para todos; los historiadores no quieren caballo inca antes de 1536 ni en Palmares; sistemas prefiere el hueco («un establo que no entrena nada confunde»). El taller inca sí lo apoyan todos (el asedio hoy sale del campo de tiro).
a) Taller para todos (el ariete común; la catapulta, donde hay base); establo **solo** donde hay caballo, y el hueco es la debilidad del pueblo *(por defecto)* · b) Los dos para todos; en el Tawantinsuyu y Palmares el establo se habilita por **adopción** (un hito o la captura de caballos), como dice el glosario · c) Los dos para todos desde el comienzo, como el AoE4

**Respuesta:** a) Taller para todos; establo solo donde hay caballo (2026-12-11, página de consultas).

### C-156 · (economía) ¿Cuántos motores de riqueza propios quedan?
Hoy los seis tienen uno (cumbi, kulliñ, ka'a, amole, oficios, suai): es el «mismo tipo de cosa propia». **El panel no se pone de acuerdo:** sistemas y el veterano dejan tres, cada uno con un mecanismo distinto (el ganado mapuche, el tributo etíope, el suai del elefante siamés) y los otros sacan la riqueza de la mina común; los historiadores defienden los oficios de Palmares y el cumbi inca. La ka'a guaraní sigue como parte de la roza (es la granja, no un motor aparte).
a) Tres motores: mapuches, Etiopía y Ayutthaya *(por defecto)* · b) Cuatro: también los oficios de Palmares · c) Cinco: también el cumbi · d) Los seis, como hoy

**Respuesta:** a) Tres motores: mapuches, Etiopía y Ayutthaya (2026-12-11, página de consultas).

### C-157 · (mecánica) ¿Quién se queda con el sigilo y la emboscada?
Hoy el mismo módulo está en mapuches, guaraníes y Palmares; ningún plan ganador lo nombra. **El panel no se pone de acuerdo:** el veterano y sistemas, uno solo; los historiadores, dos (la emboscada de Lautaro está documentada).
a) Solo los guaraníes (el monte) *(por defecto)* · b) Guaraníes y mapuches · c) Los tres, como hoy

**Respuesta:** a) Solo los guaraníes (2026-12-11, página de consultas).

### C-158 · (núcleo) ¿Las maravillas pierden su efecto propio?
Cada maravilla tiene un efecto (inundación, sitios protegidos, crecida, fama sin tope…) y la maravilla cierra 3 de 90 partidas. Seis efectos que casi no se ven son superficie de balance. El nombre, el arte y la victoria por cuenta quedan.
a) Sí: maravilla común con piel, sin efecto *(por defecto)* · b) No: los efectos se quedan

**Respuesta:** a) Sí: maravilla común con piel, sin efecto (2026-12-11, página de consultas).

### C-159 · (árbol) ¿Los saberes repetidos pasan a tres saberes comunes con piel?
La granja +10–15 % está en los seis árboles (y ya existe `riego` común); la cura en cinco; la venta y el comercio en cinco. Propuesta: tres saberes comunes (mejor cultivo, remedios, trato), cada uno con nombre e ícono del pueblo (ch'uñu, lawen, makuñ…), y de los ~35 propios restantes quedan los ~20 que sirven a una firma.
a) Sí *(por defecto)* · b) Solo juntar los de la granja · c) No: cada pueblo con su árbol como hoy

**Respuesta:** c) No: cada pueblo con su árbol como hoy (2026-12-11, página de consultas).
> `proceso/111-revision-mecanicas` (revisión de todas las mecánicas, medidas en el juego; el Qhapaq Ñan rehecho).

### C-144 · (incas) ¿El Qhapaq Ñan acelera también al enemigo?
Hoy acelera a cualquiera que lo pise (35 %), como dice su texto («acelera a quien lo transite»): es histórico (Pizarro bajó por el camino inca) y le da al rival un motivo para cortarlo. Las mejoras propias (Kallanka real +20, Q'eswa chaka +5) ya son solo del dueño. En el AoE4, lo parecido (los ovoo y el *yam* mongol) es solo propio.
a) Dejarlo así: acelera a todos y el enemigo tiene motivo para romperlo *(por defecto)* · b) Solo al dueño y sus aliados · c) Al enemigo, la mitad

**Respuesta:** b) Solo al dueño y sus aliados (2026-12-10, por el coordinador). **Aplicado** (`proceso/111`): el enemigo no se acelera ni lo busca; el aliado sí. Además, pedido del autor: el camino es destruible y dañable como los acueductos bizantinos del AoE4 (vida por tramo, daño visible, lo reparan los aldeanos y un tramo dañado a la mitad o destruido corta el paso rápido a su alrededor), banda ancha y un camino que crece con cada edad (tierra, cordón de piedra, empedrado con desagüe y el Qhapaq Ñan entero, que cura).

### C-145 · (guaraníes) ¿Cuánto rinde el potirõ?
La obra colectiva estaba al revés: con 4 constructores la obra guaraní iba a ×1,24 y la de los demás pueblos a ×2 (la fórmula dividía por los constructores sin la regla común). Se arregló como dice la ficha («cada aldeano de más suma 8 %; en los demás pueblos, cada uno suma menos»): sobre la regla común, 4 juntos van a ×2,48. La investigación (`docs/investigacion/guaranies.md`) pedía más: que juntos rindan **más que la suma** (4 juntos a ×4,96). Cualquiera de las dos pide un torneo.
a) Como quedó: la regla común más 8 % por constructor *(por defecto)* · b) Más que la suma, como la investigación · c) Volver a lo de antes (el guaraní construye peor que todos en grupo)

**Respuesta:** Sin respuesta propia: el coordinador transmitió C-144 a C-147 sin cambios para esta; queda a) como quedó (la regla común más 8 % por constructor). Falta el torneo.

### C-146 · (hitos) ¿Los datos se ponen al día con lo que prometen cuatro hitos?
`tests/mecanicas.gd` encontró cuatro promesas del diseño (`docs/diseno/31-hitos-unicos.md`) o de la descripción que los datos no cumplen: la **Iglesia** etíope «aloja 10» y no tiene guarnición; el **Mocambo de guerra** da «+1 de ataque» y no lo da; la **Remonta** hace «jinetes más rápidos» y solo los entrena más rápido; la **Qollqa** «leva escuadrones al instante» y entrena la awqa con su tiempo (5 s).
a) Que los datos cumplan lo escrito (con un torneo después) *(por defecto)* · b) Que los textos digan lo que hacen hoy · c) Caso por caso (decir cuál)

**Respuesta:** a) Que los datos cumplan lo escrito (2026-12-10, por el coordinador). **Aplicado** (`proceso/111`): la Iglesia aloja 10, el Mocambo de guerra da +1 de ataque, la Remonta da +10 % de velocidad a los jinetes nobles y a la caballería, la Qollqa leva la awqa diez veces más rápido (medio segundo); cada uno con su prueba en `tests/mecanicas.gd` y su descripción al día. Falta el torneo.

### C-147 · (controles) Clic derecho sobre un camino enemigo
Hoy el clic derecho del ejército sobre un tramo de camino enemigo es «atacar» (como un muro), y para romperlo hace falta esa orden: no es blanco automático. Pero el camino es plano y se camina: quien quiere marchar por el Qhapaq Ñan del rival y hace clic sobre él, termina rompiéndolo.
a) Dejarlo: clic derecho ataca el tramo; el cursor ya dice «atacar» *(por defecto)* · b) Clic derecho camina; con Ctrl + clic derecho (o la orden de atacar) se rompe · c) Clic derecho camina con el ejército y ataca con el asedio y los incendiarios

**Respuesta:** a) Clic derecho ataca el tramo, a propósito (2026-12-10, por el coordinador). **Aplicado** (`proceso/111`): el cursor dice «atacar» sobre el camino enemigo y la orden avisa «Rompiendo el camino enemigo…».

### C-160 · (interfaz, proceso/116) ¿La Guía se puede abrir en el observador?
En IA contra IA, en el observador y en las repeticiones la Guía (G) apareció abierta tapando la partida (`proceso/110`, `ia30_*`). La causa más probable es una tecla suelta (la G) que llegó a la ventana de prueba; no hay nada en el juego que la abra solo. Ahora en esos modos no se abre con nada y su botón no aparece.
a) Así: sin Guía en el observador *(por defecto)* · b) Que G la abra igual, pero nunca sola

**Respuesta:** a) Así: sin Guía en el observador (2026-12-18, página de consultas).
> `proceso/103-remontadas` (por qué gana siempre el que va adelante).


### C-162 · (victoria) ¿Qué mide el puntaje del tiempo límite?
Con tiempo límite gana el de más puntos, y el puntaje es **lo juntado en toda la partida** (recursos / 10, más bajas, edificios, edad e investigaciones). El 76–82 % de los torneos de la IA normal termina así, y una ventaja económica del minuto 10 ya no se da vuelta: matarle 30 aldeanos al rival no le resta lo que juntó. Por eso «gana el de más edad» (91–94 %) y «el de más ejército» (78–81 %) no bajan aunque las peleas cambien. En el AoE4 no hay final por puntaje.
a) Dejarlo: el reloj es una comodidad del modo y los torneos se leen sabiéndolo *(por defecto)* · b) Que el puntaje del reloj mida lo que hay **en pie** al final (valor del ejército, aldeanos, edificios y sitios), así lo perdido cuenta · c) Los torneos de medición sin tiempo límite (más largos) y el reloj queda como está

**Respuesta:** c) Los torneos de medición sin tiempo límite (más largos) y el reloj queda como está (2026-12-18, página de consultas).

## Niebla y suelo (2026-12-11, `proceso/115`)

### C-161 · (arte) ¿Qué niebla de guerra queda de fábrica?
La niebla parda de `proceso/72` se leía como barro. Ahora hay dos, elegibles en Opciones → Gráficos → «Niebla» (comparación lado a lado en tres biomas en `proceso/115-niebla-y-suelo/README.md`): **a) gouache** refinada (casi negro, con el papel pintado a la vista y un borde de humo gris tibio, más angosto; lo explorado desaturado con un tinte cálido) y **b) pizarra**, como el AoE4 (lo no explorado negro azulado y parejo, sin relieve, con un borde blando y ancho de humo frío que se mueve apenas; lo explorado desaturado y apagado, con un tinte frío). Las dos sacan la «línea clara» que cruzaba lo no explorado (eran los peñascos, que no tenían niebla) y el minimapa toma el color de cada una.
a) Gouache · b) Pizarra *(por defecto)* · c) Otra mezcla (decir qué)

**Respuesta:** b) Pizarra (2026-12-11, página de consultas).

## La gramática de siluetas (2026-12-11, `proceso/118`)

### C-163 · (arte) ¿Se aprueba la hoja de antes y después de las siluetas?
La etapa 3 del plan (`docs/diseno/33` §5) pide el ojo del autor. En `proceso/118-siluetas/README.md`: la hoja de los seis centros, cuarteles, campos de tiro y casas antes, con la señal sola y después, en color y en grises. Prueba a ciegas de un jugador nuevo: **41 % → 87 % (señal sola) → 100 %** (con las re-siluetas y los campos de tiro nuevos de la etapa 2). Las señales (mástil con el estandarte del equipo atrás del centro, armero de lanzas cruzadas, dianas, cerco y bebedero, grúa en A, pilas del recurso) tienen la misma forma en los seis y el material de cada uno; los cuarteles se leen, pero con menos seguridad que las dianas y el mástil.
a) Sí, así *(por defecto)* · b) Sí, pero el armero más fuerte (más grande o con otra forma) · c) Cambiar algo de los modelos (decir cuál)

**Respuesta:** c) Cambiar algo — «La bandera del centro es malísima comparada con lo que tiene AoE como parte del modelo. Además tiene objetos que aparecen en el centro que son customizables por jugador; el resto lo veo bien» (2026-12-18, página de consultas).

### C-164 · (arte) ¿Se aprueban los estandartes de tela y los emblemas?
Respuesta a C-163 en `proceso/121-estandartes-y-emblema/README.md`: el centro sin el mástil suelto, con paños colgados del frente (o del cerco), bandera en el techo y pendones en la plaza, con la tela de cada pueblo (tocapu, ñimin, algodón pintado, tibeb, rafia, ikat), viento y color del equipo; bandera de tela en los demás edificios. 18 emblemas del jugador (Opciones, partida personalizada y sala de red), revisados por los historiadores. Prueba a ciegas: 24 de 24.
a) Sí, así *(por defecto)* · b) Sí, pero los paños más grandes o más (decir en qué centro) · c) Cambiar emblemas (decir cuáles sacar o sumar)


## Megaazar (2026-12-18, `proceso/123`)

### C-165 · (mapas) ¿Cómo se llaman los mapas sorpresa?
Pediste «un megarandom y un megarandom de tierra consistentes, como tiene el AoE4». Quedaron dos terrenos que sortean una receta con la semilla (centro, agua, relieve, monte, peñas, lagunas, recursos y bioma) y se prueban antes de jugarse; la receta se lee al arrancar y en el resumen («Megaazar de tierra: cerro con río vadeable y crestas de peña, bioma siamés»). Hoja de 24 tiradas en `proceso/123-megaazar/README.md`. Falta el nombre.
a) «Megaazar» y «Megaazar de tierra», pregunta «¿Qué te tocó?» *(por defecto)* · b) «Mapa sorpresa» y «Mapa sorpresa de tierra» · c) Otro (decir cuál)

## El núcleo de producción común (2026-12-19, `proceso/127`)

### C-166 · (incas) ¿El Tawantinsuyu suma la empalizada?
La etapa 2 del plan (fila 26) suma la empalizada común al Tawantinsuyu y a Ayutthaya. Ayutthaya la sumó. En el Tawantinsuyu los datos dicen «los incas no levantan empalizada: la pirca es su cerco» (la descripción de la pirca, con las reglas de los historiadores de `proceso/58`), así que no se sumó: el inca sigue sin cerco en la I (la pirca llega en la II), como los pueblos sin piedra siguen sin muralla de piedra.
a) Así: sin empalizada; la falta de cerco en la I es la debilidad, con fuente *(por defecto)* · b) Sumarla igual, con el nombre de un cerco de palos andino a revisar con los historiadores · c) Adelantar la pirca a la I

# Análisis: once videos de AoE4 (1v1 relatados, escalera y dos pueblos nuevos) contra Raíces

> **Qué es.** Lectura de los videos de AoE4 que bajó el autor: siete partidas 1v1 relatadas por Aussie_Drongo, dos videos de Beastyqt (una partida de escalera relatada por él y un stream de sus primeras partidas con los pueblos nuevos) y dos presentaciones de pueblos (Vikingos, de Drongo; Escoceses, de Beastyqt). Lo miran los **expertos de AoE** (**V**, veterano competitivo; **A**, analista de esports), el **equipo de arte**, los **historiadores** (América Latina, África, Asia) para lo de diseño de pueblos, y un **jugador nuevo** (**N**). Voces simuladas, como en `docs/diseno/30`. Complementa el análisis del FFA ([`aoe4-video-ffa.md`](aoe4-video-ffa.md)): lo que ese ya cubre (escala, 400 de población, macro de 27 cuarteles, mudanza de base, mapas con agua, interfaz de FFA, lectura en masa) no se repite.
>
> **Reglas.** Los videos son contenido ajeno: se usaron solo para este análisis interno; **no hay ningún cuadro en el repositorio** y todo está descrito con palabras. Los cuadros (cada 20–45 s a 1280 px) y las transcripciones quedaron fuera de git, en `/home/humodev/_01_Projects/aoe-1v1-analisis/`. No es una decisión: lo de abajo son candidatas para `04-decisiones.md` y para las consultas al autor. `docs/diseno/31` (hitos) no existe todavía; donde hace falta se cita `30` y los datos de `data/civs/`.
>
> **Método.** Hojas de contacto de 4×3 con la hora de cada cuadro y, como los relatores cuentan casi todo en voz alta, una **transcripción local del audio** (Whisper `small.en` en la GPU, sin subir nada) para leer qué dicen y cuándo. `v12:30` es el minuto del video; en las partidas relatadas el reloj del juego va casi a la par (el relato empieza con la partida).

## 1. Los videos

| Corto | Video | Dur. | Qué es | Resultado |
|---|---|---|---|---|
| **demu** | DeMu Faces A Fortress From HELL (Drongo) | 35:20 | Franceses (DeMu, #13) contra chinos (Deniskya), rey de la colina | Gana el francés en el sitio sagrado, v35 |
| **simcity** | When A Game Of Sim City Turns Into THE BASE RACE (Drongo) | 36:47 | Otomanos (Maly Libi) contra Horda de Oro (Beastyqt), Arabia seca | Carrera de bases; el video corta con Beasty 3 de 4 hitos rivales caídos |
| **algoritmo** | The Algorithm Found Another RIDICULOUS Game (Drongo) | 44:43 | Abasíes (Innocent) contra malienses (Izzy), dos top 20 (2145 contra 2149) | Gana el abasí; Izzy se rinde, v44 |
| **trash** | We Can Now See Pros TRASH TALKING In Real Time (Drongo) | 61:55 | Tughlaq (Beastyqt) contra malienses (Kiljadi), con el chat de los dos a la vista | Gana el maliense; Beasty se rinde, v61 |
| **comercio** | You Forced Him to Trade (Drongo) | 10:47 | Sacro Imperio (Yuki) contra malienses | **Archivo roto**: video hasta v3:57 y audio hasta v3:20; solo la apertura |
| **fc-escoces** | We Need To Talk About The Scottish Fast Castle (Drongo) | 37:13 | Escoceses contra Casa de Lancaster, Arabia seca | Gana Lancaster; el escocés se rinde, v36:49 |
| **historia** | History Never Let These Two Fight (Drongo) | 29:08 | Torneo EGC, partida decisiva: vikingos (Kiljadi) contra japoneses (LouisMT) | Gana el vikingo |
| **arabia** | Beastyqt Attempts The Impossible On Dry Arabia (Drongo) | 26:53 | Delhi (Beasty con otra cuenta) contra macedonios (Wam01, #3) | Gana el macedonio; Beasty se rinde, v26:20 |
| **resp-vikingos** | Beasty's Answer To Vikings Is Absolutely FILTHY (Drongo) | 38:44 | Macedonios (Beasty, #12) contra vikingos | Gana Beasty, v38 |
| **vikingos** | Civilization Overview – The Vikings (Drongo) | 31:17 | Presentación del pueblo, contra la IA y con trucos | — |
| **escoceses** | Everything You Need to Know About Scots (Beastyqt) | 39:42 | Presentación del pueblo, aprendiendo en vivo | — |
| **ladder-dlc** | My First Ladder Games With Vikings & Scots (Beastyqt) | 81:38 | Stream: vista del jugador, cámara web, chat, ~400 APM, casi sin relato | Varias partidas |

El FFA de Beastyqt (`Relocating My Base…`) está en el otro análisis.

## 2. Una sección por video

### 2.1 demu: el reloj del sitio sagrado fuerza la pelea final

- **v1:38–4:34 · Aperturas.** El francés abre con *survival techniques* y carretilla temprano para cazar adelantado; ambos suben a la II a las **4:34**. **V:** «El poder del francés es *flexear* el primer caballero: si sale rápido, te niega el tiempo de la piedra del segundo centro (4:50)».
- **v5:24–6:28 · Causa y efecto.** El chino levanta el segundo centro a las 5:30 a salvo, porque el francés tardó; el centro nuevo mata caballeros. Drongo: «hay causa y hay efecto; hoy el efecto es que no te llevás nada».
- **v7:01 · La trampa china.** «Nunca alcanza la economía: segundo centro, Song, oficiales, mejoras… y te morís». Deniskya juega seguro: muro contra el oro, sin mejoras de economía.
- **v8:40 · Leer la interfaz.** «Valor destruido 65: mató un explorador y nada más; juega a ciegas». **v9:15:** granjas al minuto 9, «nunca vi granjas tan temprano».
- **v10:50–14:33 · La apuesta del francés.** Sin segundo centro: *guild hall* (hito), doble monasterio, **5–0 en reliquias** y solo caballeros. **v12:55:** caballeros contra lanceros sin mejoras: buen cambio para el chino. **v17:24:** la cuenta en voz alta: tres lanceros (80) valen un caballero (240).
- **v16:17–22:34 · Hitos de fortaleza.** El chino planta la Barbacana (hito-fortaleza que se repara con madera, con emplazamientos) en el medio. El francés intenta el Palacio Rojo (hito de la IV que es una fortaleza) adelantado, lo cancela, lo levanta más adelante (v19:44, «you cheeky devil»); cinco trebuchets chinos lo tiran, pero el francés mata casi todos (v22:34).
- **v24:09 · La tortuga china.** Murallas de piedra en todos los lados; borra casas y la herrería para hacer granjas. «No hay jugador chino que no ame este momento».
- **v26:51–35:00 · El reloj.** El chino toma el sitio: «victoria sagrada en 8 minutos». El francés **tiene** que atacar: cañones, arbalestas, mangoneles; cae el hito-portón (v31:45, con un error del juego que lo deja tirando); a 1:17 del final lleva aldeanos al sitio y lo pisa. Gana el que estaba abajo, por el reloj.

### 2.2 simcity: tira y afloja hasta la carrera de bases

- **v0:32 · La estadística en el relato.** «El 89 % de los otomanos abre con lancero de la I desde la escuela militar». **V:** «El otomano juega con ventaja natural contra la caballería: ya hace la unidad que la contrarresta».
- **v4:19–6:29 · II a las 4:30 los dos.** Batu Khan (héroe de la Horda) caza aldeanos; el centro cubre. Puntos de visir (elecciones del árbol otomano) leídos como decisiones.
- **v9:13 · Beasty se cierra.** Murallas compactas y **cada aldeano reunido a su propio arbusto de bayas**: «nunca lo hice en mi vida».
- **v12:21–24:25 · Sin pelea grande hasta el 24.** Reliquias 3–2, comercio de postas (*yam*), los dos a la IV a los ~20. Visir: aldeanos 75 % más rápido por 4 minutos. La Horda compra refuerzos (pagás dos, recibís tres). **A:** «Que se acumule sin pelear es la señal de una partida pareja».
- **v25:31 · La primera pelea grande, al 25.** Beasty rodea a los mangoneles; el otomano se escapa con la masa de ballesteros. **v29:19:** el otomano toma el sitio: 10 minutos.
- **v31:00–34:24 · Economía contra producción gratis.** Beasty perdió 31 aldeanos pero re-maxea 200/200 en un minuto; barra 7,8k contra 2,8k. «Con 15 000 flotando, perder 20 aldeanos es más regalo que castigo». El otomano tiene cinco escuelas militares que dan tropa gratis.
- **v34:54–36:35 · Carrera de bases.** El otomano lleva todos los aldeanos y las bombardas al frente; Beasty va a los dos hitos. El observador muestra **«Sacred Victory Approaching 02:47»** y **«Landmark Victory Approaching (3/4)»** con contador.

### 2.3 algoritmo: agresivo contra defensivo, y la vuelta

- **v1:40 · Lo que el relator quiere mostrar.** Estadísticas de mapa: qué pueblos y estrategias salen más en Arabia («el abasí hace segundo centro antes del 7 en el 70 %»), por cruce («los bizantinos hacen ariete antes del 12 en el 16 %»), y el historial cara a cara.
- **v5:00–6:36 · Tres centros contra todo militar.** El abasí: ala económica, segundo centro en la piedra y **tercero en el oro antes del 7**. El maliense: todo casas (minas de casas, *pit mines*), explorador guerrero, dos establos y campo de tiro.
- **v10:18 · La historia.** «Lo mejor: uno que abre muy agresivo contra uno muy defensivo. ¿Cómo aguanta?». Disparadores de «partida buena»: herrería temprana, arietes en los primeros 10 minutos.
- **v12:01–15:52 · Arietes y la lección de defensa.** Ingeniería de asedio al 12; cae el tercer centro (v15:18). Drongo enseña: contra arietes, **tres trabajos de los aldeanos: reparar el centro, entrar para sumar flechas, salir a quemar el ariete**; perder aldeanos es mejor que perder el centro.
- **v16:29–17:35 · La ventaja maliense.** 7 000 recursos recolectados de diferencia; hito de las vacas, cinco reliquias, sitios.
- **v19:15 · Pedidos de interfaz.** Edificios de producción por jugador (con F1: 10 contra 8), «aldeanos muertos en los últimos 60 s», gráficos en vivo de ejército y bajas, cantidad de granjas.
- **v22:00–30:13 · Tira y afloja.** El que se pasa adelante pierde la masa; fortaleza abasí cancelada al 90 % (v28:33); vuelta: 74 contra 18 militares con 18 000 recolectados de diferencia en contra (v30:13). «La diferencia de unidades abasíes es así de grande».
- **v37:18–44:14.** Amenaza de *snipe* de hitos; los malienses salen del sigilo con mosqueteros; sitio sagrado (10 min); el maliense se rinde con dos de cuatro hitos caídos.

### 2.4 trash: el chat como espectáculo

- **v0:31–1:40 · Chat superpuesto.** Drongo armó un overlay propio que sincroniza los mensajes de la repetición: «[4:58] [All] 2 – nombre: texto», a la derecha. «Por esto queríamos el chat». Un trofeo, *Yapper*, puntúa las partidas con charla para elegirlas.
- **v10:45–11:19 · La tubería del relator.** Resúmenes de aoe4world y repeticiones del servidor; una auditoría de cada archivo (qué pasó, el chat). Límite (v39:15): las repeticiones no dicen **cuándo** se capturó un sitio, solo cuántos.
- **v3:12–10:13 · Hitos en combo.** Tughlaq: Torre de la Victoria en la colina, fortaleza de Tughlaqabad (comida); el «Exodia» de ZZB: tortuga y boom a la vez. Cae la Torre (v10:13): primer hito.
- **v19:10 · Un centro que rinde como dos.** El maliense con 5 reliquias y 3 sitios, 32 aldeanos menos y la misma economía (4k contra 4k).
- **v36:03 · La métrica que falta.** Beasty recolectó 17 000 más, pero el rival mató 13 000 más en valor: «habría que restar las dos diferencias».
- **v40:48–41:22 · La emboscada.** El maliense sale del sigilo cuesta abajo; los mangoneles de Beasty tiran «desde la tercera cuerda» (desde arriba).
- **v50:42–61:48.** «Saquen los relojes»: los tres sitios cambian de mano una y otra vez. Beasty deja de producir (señal de rendición) y se rinde a la hora.

### 2.5 comercio (solo la apertura)

- **v1:05–3:17.** El Sacro Imperio abre con cuartel inmediato y lanceros a la veta de oro expuesta del maliense (cinco lanceros a las 3:17). El maliense cambia el plan: la **Red Comercial del Sahara** (su mecánica de comercio) en lugar de su apertura de siempre. «Todos tienen un plan hasta que les pegan». En la interfaz del observador (la «UI2», compacta), un rastreador de esa mecánica con su número («Saharan Trade Network 6»). El archivo se corta ahí.

### 2.6 fc-escoces: el castillo rápido escocés

- **v1:06–2:48.** Lancaster hace cuartel temprano para acosar las bayas; el escocés deja de hacer ganado (el ganado de las Highlands cuesta 100, rinde ~30/min y se paga en ~4 minutos, pero tiene tope: no hacerlo solo pierde lo que no se ganó, no compone como un aldeano). La Abadía de las Islas (hito de la II) sobre las bayas cura a las vacas.
- **v5:34.** Lancaster sube a las 5:50 y pone segundo centro a las 6:50 detrás de su base.
- **v6:07.** El escocés sube con la Torre de Skye: casa torre con flecheras y emplazamiento, crea un monte de sigilo y la infantería pega +15 % adentro.
- **v8:18–15:37 · El castillo rápido.** Al llegar a la III, el salón de reunión **convoca 12 *border reavers*** (jinetes con pistola) de una vez: «envíos de la metrópoli, es el AoE3 otra vez». Toman el mapa y las reliquias (4–1). La contra: infantería a distancia (pólvora ligera).
- **v19:56–24:53.** Hombres de armas con hachas Lochaber y *catarans* rápidos: «solo los ballesteros los paran». Drongo: pocos, ganan los de armas; algunos, los ballesteros; muchos, otra vez los de armas.
- **v27:00.** Hito Three Lochs: **guardar cargas** de reunión y +75 % de guerreros: «llamar un ejército entero de la nada al llegar a la IV».
- **v36:16.** Aldeanos muertos 84 contra 15 a favor del escocés, y aun así pierde con las culebrinas y los cañoneros de Lancaster.
- **Interfaz.** La compacta alterna vistas (producción, recursos, religión), cuenta ovejas, y es floja en las peleas: faltan los contadores de lo propio de cada pueblo.

### 2.7 historia: un torneo

- **v0:00–2:18.** Torneo EGC, mapa propio con bayas en grupos de dos («hecho para los vikingos»). Bondi contra samurái al 1:30: «la I más molesta del juego».
- **v4:28–8:39.** Doble casa larga + fuerte Baugr; el japonés quiere castillo rápido (reliquias y samuráis montados: «su modo desde siempre»). Incursión de berserkers: el japonés entrega el oro de a uno; sube con un minuto de demora.
- **v9:12–11:49.** El *völur* toma las reliquias con arboledas (4–0): «nadie respeta al völur».
- **v17:33.** El observador muestra **muertes por tanda de unidades**: «todavía no le encontramos uso».
- **v20:45–26:53.** Colmenas (oro pasivo) en lugar de reliquias; el japonés se pasa al centro y lo pagan; 84 contra 51 militares. «No te importan los aldeanos: son gratis». Gana el vikingo.

### 2.8 arabia: tempo sin sitios

- **v2:35–6:43.** El macedonio: *survival techniques*, ciervo adelantado, Hipódromo Imperial (hito de la II) y dos fortalezas varegas que hacen de segunda base; a las 6 ya tiene arqueros, lanceros y jinetes.
- **v6:12 · Un jinete parado.** Uno solo en la veta de oro del sur le cierra los sitios sagrados a Delhi: «si Delhi no tiene sitios, no juega». No hubo el «aplastatopos» de sitios que Delhi necesita.
- **v7:49.** Pedido con humor: un aviso «el aldeano de tu rival murió a un lobo».
- **v13:09–21:35.** Casa del saber, carrera de eruditos por las reliquias (3–2).
- **v22:06 · Qué es el tempo.** No tener los sitios **antes** → subida tarde → lanceros tarde → menos incursiones → la economía rival mejor de lo que debería.
- **v24:45 · Regla uno.** «No pelees mientras subís de edad». Beasty llega a la IV, pelea con los eruditos curando, pierde y se rinde a los 26:20.

### 2.9 resp-vikingos: cómo se le gana al pueblo nuevo

- **v1:36–3:42.** El vikingo abre con dos bondi a la I y le ataca el campamento minero: cumple la saga de incursión con un edificio. **A:** «Los vikingos andan cerca del 60 % de victorias en la escalera».
- **v4:16–7:28 · Negar sin matar.** Dos jinetes van al ciervo donde iba el segundo centro: el vikingo trae todos los aldeanos a construirlo y lo demora un minuto, «que es como matarle tres aldeanos: la curva queda corrida». Beasty lee *textiles* sin aldeanos en cola y espera los bondi: no pierde nadie.
- **v8:30.** III a las 8:40; la Torre del Cuerno de Oro (hito) cubre caza y bayas.
- **v11:36.** El jabalí lo saca fuera del alcance del centro rival: «comida expuesta, no segura».
- **v12:08–17:54 · Imperial rápido al 13.** Escuela palatina y catafractos de élite sin mejoras; pierden contra 39 bondi y 25 berserkers, que casi le tiran el centro.
- **v19:30–28:06 · La contra.** Springalds con fuego (área en el suelo) contra la masa de infantería: «derriten». El observador muestra el panel de sagas del vikingo (2 de 7, luego 3). El vikingo llega a 210 de población.
- **v31:19.** Idea del relator: «cajas de muro» con springalds adentro que se van corriendo hacia el rival.
- **v35:31–38:08.** El ejército vikingo «reaparece»; Beasty pelea en su embudo con fortaleza y gana.
- **Arte (el equipo):** el relator se detiene en la hierba que se aplasta, el humo y el fuego (lo nota como sprite plano) y el sonido de los pasos de la marcha.

### 2.10 vikingos: la presentación (diseño)

- **v0:36 · Sagas.** Siete misiones en un panel abajo a la izquierda, cada una con barra de progreso y un sonido al cumplirse: recuperar 1000 de vida en infantería (+10 % de vida y +2 casillas de carga), seis casas largas con anexo (aldeano −2 s, anexos −20 %), **destruir 2 edificios de economía o tecnología enemigos** (tecnologías −15 %), 1000 de oro por comercio (asedio y barcos −8 %), **2500 de alimento de caza** (+10 % de recolección y +5 de carga), 25 infantes (+5 de antorcha), construir el templo Gullin (arboledas 15 % más rápidas).
- **v3:53 · Aldeanos automáticos y gratis.** El centro los hace solo (~22 s) hasta un tope que suben las casas largas. «No tenés que acordarte de hacer aldeanos», como los otomanos del AoE3; aviso de Drongo: «es una trampa cuando volvés a otro pueblo». Dificultad 1 de 3.
- **v6:09–10:30 · La casa larga.** Da 25 de población (150 de madera; la casa común, 30), entrena bondi (lancero propio con +1 de armadura y muro de escudos) desde la I y se le pone **un anexo a elección**: colmenas (oro por minuto), granja (depósito de alimento con dos granjas propias más rápidas), pasto y telar (investiga solo las armaduras), forja (los ataques).
- **v10:30.** El völur no pelea: acelera una casa larga o se sacrifica para poner una arboleda sobre una reliquia (+1 de armaduras adentro; cada 1:34 da un berserker).
- **v14:45 · Vivir de la tierra.** La infantería se cura comiendo de bayas, ciervos u ovejas (el recurso se gasta): micro de sacar heridos.
- **v16:19.** Sin muralla de piedra; la empalizada pasa a Danevirke (menos daño de fuego) solo con un hito.
- **v20:53 · Hitos de a pares.** II: fuerte Baugr (**es un cuartel**, todos los cuarteles +25 %) o salón Konungr (festín cada 60 s que da alimento por casa larga y un **llamado único** de escuderas, 1 + 1 por casa larga: «los envíos son el tema de la expansión»). III: templo (arboledas en sitios sagrados) o castillo Valdemar (**es una fortaleza**, Danevirke). IV: catedral (monasterio, +10 de población, diezmo de oro que se expande) o castillo (fortaleza con andanadas, +10 de población, mejoras −50 %, 10 ballesteros).
- **v17:29 · Unidades.** Más población (+10) con unidades más débiles por población (ballestero de Skåne); el caballero devuelve oro al morir.
- **v26:54 · Predicción.** «Agresión en la I todas las partidas: un bondi en tu base a las 2:20»; I larga por la saga de caza; subir a las 5:30–6:00; después castillo rápido por las reliquias o tres o cuatro centros, porque cada centro sale gratis de aldeanos.

### 2.11 escoceses: la presentación (diseño)

- **v0:02 · Bonos.** Explorador (*gillie*) que se oculta a campo abierto; infantería con visión y velocidad en monte de sigilo; **casas torre** que reemplazan al puesto, dan +15 de población, guardan aldeanos y ganado y hacen ganado; ganado con tope que suben los hitos de las Highlands; **reunión** (*muster*) desde la II; estanques de peces que da oro; fortalezas que se pueden reparar después de caer y dejan «tierra arrasada».
- **v2:44 · Ganado.** Se elige como un aldeano ocioso; come bayas sin gastarlas: 30 de alimento por minuto (0,75 aldeano) sin depósito; un boom de la I con vacas.
- **v6:22–8:34 · Hitos de la II.** Piedra del Destino (lowland: 30 % de lo construido alrededor vuelve como oro), Abadía de las Islas (highland: reliquia que cura y se muda a un edificio militar con +35 % de producción) y Torre de Skye (monte de sigilo propio). Cada hito de las Highlands suma 4 de ganado. Wallace's rally reemplaza a la academia: infantería +50 % de producción y +25 % de velocidad 25 s al salir.
- **v14:32–19:31 · El salón de reunión.** Una «casa de la sabiduría» de la II con dos árboles (lowland, en oro; highland, en alimento) que **se abaratan según los hitos elegidos**; reuniones de un solo uso pagadas en alimento (8 piqueros por 600), con niveles por **cuántos edificios militares tenés** (3, 6 y 9: carga nueva, −20 %, +20 % de vida).
- **v19:31–33:01 · III y IV.** Un hito que produce infantería gratis («190 recursos por minuto», y Beasty agradece que el juego diga cuánto rinde). *Border reavers*, *gallowglass* (área, frena cargas), hachas Lochaber. IV: siete cañones, +30 % de vida de los edificios con reparación sola, o Three Lochs (cargas guardadas y +75 %).
- **v38:51.** Dificultad 2 de 3: «más complicado que los vikingos».

### 2.12 ladder-dlc: un profesional aprendiendo

- **v0:00–5:13.** Piensa aperturas en voz alta (muelle, bondi, barco arquero con el bondi adentro). El chat del stream ya dice que los pueblos nuevos están rotos.
- **v15:06.** «¿Quién gana, berserker o hersir? No sé». **v47:45:** «creí que eran todos lanceros».
- **v38:12–39:50.** «Vikingos rotos, escoceses rotos»; «los vikingos están llenos de errores».
- **v66:05–67:53 · Elegir el hito de la IV con los escoceses.** «No sé qué hace este hito, es mucho para leer»; «¿tres cargas de reunión? Lo que sea»; «no tengo idea de lo que hago». Un top 20 con 400 APM.
- **N:** «Si a él le pasa, a mí me pasa en el primer minuto. Lo de los vikingos sí lo entendí: la casa hace aldeanos sola».

## 3. Síntesis

### 3.1 El 1v1 competitivo (V y A)

**Aperturas y tiempos.** La II llega entre **4:18 y 4:40** en casi todas las partidas (abasí 4:18, francés y chino 4:34, otomano y Horda ~4:30); tarde es **5:50** (Lancaster, por su segundo centro) o 8:40 si te pegan (el japonés). La III, de **8:40** (macedonio de Beasty) y ~9 (castillo rápido escocés) a **11–17** (francés ~11, maliense ~17). La IV, de **13** (imperial rápido) a ~16–20 (chino, francés, otomano, Horda) y **24–33** en las largas. Las aperturas típicas: lancero de la I (otomano, vikingo, Sacro Imperio), caza adelantada con *survival techniques*, segundo centro entre 5:30 y 7 (y tercero antes del 7), castillo rápido por reliquias, imperial rápido.

**La primera pelea** es temprana: bondi a **1:20–2:20**, lanceros del Sacro Imperio a **2:30**, el primer caballero francés a **4:50**, incursiones de la II entre 5 y 8. Su objetivo casi nunca es matar: es **negar un tiempo** (la piedra del segundo centro, el ciervo, el oro). «Un minuto de demora son tres aldeanos».

**Acoso y defensa.** Se defiende con el centro y sus flechas, aldeanos adentro (*textiles* les da vida), puestos con flecheras, muros cortos para encerrar el oro, lanceros a mano y **leyendo la cola del rival** (textiles sin aldeanos en cola = vienen bondi). Contra arietes, los tres trabajos de los aldeanos. Lo que se castiga es la codicia sin tropa («causa y efecto»; «la trampa china»).

**Hitos.** Se eligen por lo que **hacen como edificio**: un hito que es cuartel (Baugr), fortaleza (Barbacana, Palacio Rojo, Valdemar), torre que cubre la comida (Cuerno de Oro), que da comida (Tughlaqabad) o vacas (Fulani). Se ponen **adelante** como fortificación (el Palacio Rojo en el frente, la Barbacana en el medio), y los combos de hitos tienen nombre («Exodia»). Un hito en obra es el blanco que todos buscan.

**Composiciones y cambios.** Se cuenta en recursos («tres lanceros valen un caballero»). Las contras se leen en voz alta: springalds con fuego contra la masa de infantería vikinga, ballesteros contra hombres de armas, lanceros contra caballeros, mosqueteros ocultos contra todo lo que avance. **A:** «El cambio de composición es la segunda historia de cada partida, después del tempo».

**Control del mapa.** Los **sitios sagrados deciden o fuerzan el final en cinco de las ocho partidas** (demu, simcity, algoritmo, trash, arabia): un reloj de 8–10 minutos visible para todos obliga al que va abajo a atacar. Las **reliquias** dan oro y alguna mecánica (arboledas, ovoo, tithe barns): 5–0, 4–1, 3–2 se dicen como marcador. El comercio aparece poco en 1v1 (*yam*, la red del Sahara). Un jinete parado en el lugar justo cierra media zona.

**Murallas y fortalezas.** Muros de piedra para la tortuga tardía (el chino), muros cortos y «wall-a-lol» para ganar segundos, fortalezas que se cancelan al 90 % cuando las pescan, hitos-fortaleza adelantados. En 1v1 los muros compran tiempo; no ganan solos.

**Cómo se gana.** Casi siempre **por rendición** (al menos cinco de las ocho), cuando la pelea decisiva sale mal o el reloj de los sitios no se puede parar; dejar de producir ya es la señal. Las otras: el sitio sagrado (demu) y la carrera de bases hacia los hitos (simcity).

### 3.2 Relatar y mirar (requisitos para nuestro modo observador)

Lo que **muestra** la interfaz del observador del AoE4 (dos variantes, la completa y la compacta) y lo que **pide** el relator:

| Qué | Dónde y cómo | Para qué lo usa el relator |
|---|---|---|
| Recursos de cada jugador, **ingreso por minuto** y **aldeanos por recurso**; población, pueblo y edad | Barra de arriba, uno a cada lado | «4,2k contra 3,7k», «9 aldeanos en piedra: viene segundo centro» |
| **Aldeanos contra aldeanos** y **militares contra militares**, el reloj y una **barra de tira y afloja** | Arriba al medio | La pregunta de cada minuto: quién va arriba |
| Mejoras ya investigadas y **colas de producción** de cada uno | Fila de íconos | Leer el plan: «textiles sin aldeanos en cola» |
| Estadísticas: **eficiencia de trabajo**, **tiempo ocioso**, **recolectado**, **valor destruido**, **aldeanos muertos**, **valor del ejército** | Abajo a la izquierda, con vistas que se alternan | «Valor destruido 65: juega a ciegas»; «18 000 recolectados de diferencia y pierde» |
| **Relojes de victoria** (sitios, hitos 3/4, maravilla) | Avisos grandes con cuenta | Arman el final de cinco partidas |
| **Contador de la mecánica propia** de cada pueblo (sagas 2/7, red del Sahara 6, reliquias, ovejas) | Esquina, por jugador | Contar lo asimétrico |
| **Tarjeta de los jugadores** (rango, % de victorias, historial mutuo, pueblos que más juega) | Al principio | Presentar la partida |
| **Chat** de todos con la hora del juego | A la derecha | «Por esto queríamos el chat» |
| Mapa revelado, **zoom extra**, puntaje | Minimapa | Encuadrar las peleas grandes |
| **Pedidos que no tiene:** gráficos en vivo de ejército y bajas; aldeanos muertos en los últimos 60 s; edificios de producción por tipo; granjas; el neto «recolectado menos destruido»; estadísticas de mapa y de cruce; muertes por unidad con algún uso | — | Contar incursiones y peleas sin saltar de pantalla |

Además, el relator **busca** las partidas con un programa propio que lee las repeticiones y las puntúa (*snipes* de hitos, arietes tempranos, charla) **sin decirle el ganador** y esconde la duración para no arruinar el final.

**Qué hace emocionante un momento**, en lo que el relator levanta la voz: la **asimetría** (agresivo contra defensivo), el **reloj** corriendo, la **vuelta** (74 contra 18 con 18 000 en contra), la **carrera de bases**, la fortaleza cancelada al 90 %, el hito que cae, la emboscada que sale del sigilo cuesta abajo, el **ejército convocado** de la nada, el fuego que «derrite» una masa, y el castigo de una codicia («causa y efecto»). En las pausas, el relator llena con humor (comida, bebida, anécdotas): **el ritmo deja silencios**, y eso también es parte del formato.

### 3.3 Cómo se hace distinto un pueblo nuevo (V, A, arte e historiadores)

Patrones de los dos pueblos de la expansión:

1. **Un giro de la economía que cambia el hábito, no solo el número.** Aldeanos automáticos y gratis con tope por casa (vikingos); ganado con tope que se alimenta solo y no compone (escoceses). Los dos sacan una tarea de la cabeza del jugador, y por eso uno es el pueblo «de una estrella».
2. **Un edificio propio que reemplaza a uno común y se personaliza.** La casa larga (casa + cuartel de bondi + un anexo a elección); la casa torre (casa + puesto + corral + población).
3. **Misiones visibles que premian el estilo del pueblo** (sagas): incursión, caza, infantería. Dan un objetivo en la I y un panel que el observador muestra.
4. **Hitos que son edificios de producción o fortalezas**, de a pares, y que **cambian el árbol**: cada hito escocés abarata un árbol (lowland u highland) y sube el tope de ganado.
5. **Convocatorias** (*musters*, llamados): un ejército que llega en segundos, pagado con un recurso y con cargas limitadas. Es «el tema de la expansión»: da momentos, y le da al castillo rápido algo que cobrar.
6. **Sistemas de micro propios:** curarse comiendo, sigilo a campo abierto, la fortaleza que se repara después de caer.
7. **El costo de la complejidad.** Vikingos 1 de 3, escoceses 2 de 3; un top 20 elige el hito escocés «sin saber qué hace». Y los dos salieron desbalanceados (~60 % el vikingo; «rotos» en el chat).

**El debate del castillo rápido.** En el AoE4 el castillo rápido vale cuando **al llegar cobra algo enseguida**: reliquias que nadie disputa (japonés, francés), o la convocatoria escocesa que pone 12 jinetes en el mapa (y aun así pierde contra dos centros si no remata). Drongo predice para los vikingos «I larga y después castillo rápido o muchos centros». Lo que lo castiga: el primer caballero o el bondi que llega antes de que la codicia rinda. **A:** «En nuestro torneo de estilos el castillo rápido gana el 31 % (`proceso/35`). No le falta velocidad: le falta un premio al llegar».

**Los historiadores:** las sagas, las arboledas sobre reliquias y la abadía escocesa son mecánica sagrada, y para nosotros quedan fuera (`diseno/30`, «nada sagrado como mecánica»; D-034). Lo que sí tiene base en nuestros pueblos es la **convocatoria**: la leva y el servicio por turnos existen en casi todos [verificar en cada ficha], y hay que elegir **un** pueblo (D-003), no regalarla a todos.

### 3.4 El ritmo

- **Duración:** de 26:53 a 61:55; mediana **~37 minutos** en las ocho partidas completas.
- **Fases:** I de 4:20–5:50 (o 8 si te acosan); II de 4–6 minutos (III a las 8:40–17); III de 5–15 minutos; la IV aparece entre el 13 y el 33.
- **Peleas:** escaramuzas cada 1–3 minutos desde el minuto 2; **la primera pelea grande entre el 12 y el 25**; la que decide, entre el 25 y el 35. En simcity no hubo pelea grande hasta el 24 y el relator lo vende como «una partida pareja que se carga».
- **Lo que marca el compás:** el reloj de los sitios (8–10 min) y la subida de edad («no pelees mientras subís»).

## 4. Brechas de Raíces

Gravedad: **crítico**, **alto**, **medio**, **bajo**. Esfuerzo: S (días), M (una o dos etapas), L (varias etapas). Lo que ya está en el análisis del FFA se cita, no se repite.

| Área | Brecha | Gravedad | Esfuerzo |
|---|---|---|---|
| Modo observador | Tenemos IA contra IA desde el menú, `--aivai`, repeticiones con línea de tiempo y ×8, `--cine`, el panel de puntaje y el del final. Falta la **capa del observador**: barra comparada de los dos (recursos, ingreso, aldeanos por recurso, aldeanos y militares contra, barra de tira y afloja), colas y mejoras del rival, estadísticas (ocioso, destruido, aldeanos muertos, valor del ejército), contador de la mecánica de cada pueblo, tarjeta de jugadores, chat con hora. El FFA lo puso medio; para 1v1 y para mostrar el juego es **alto** | alto | M |
| Ritmo 1v1 medido | No tenemos la tabla de nuestros tiempos en 1v1 (subidas, primera pelea, primera pelea grande, duración, cómo termina) para poner al lado de la del §3.4. `tools/experta_edades.gd` ya mide las edades de la IA | alto | S |
| Relojes que fuerzan la pelea | Hay sitios con cuenta y avisos a 120 y 60 s, maravilla con cuenta y victoria por hitos (opción de partida). Falta que **se vean como reloj grande** para los dos (y para el observador), con el contador de hitos caídos («3/4»), y saber si en nuestras partidas los sitios deciden tanto | medio | S |
| Castillo rápido sin premio | El estilo gana el 31 % (`proceso/35`). En el AoE4 vive de lo que cobra al llegar (reliquias, convocatoria). Nosotros sacamos las reliquias por sagradas (`diseno/30`, C1) | alto | M |
| Primera pelea y acoso | Tenemos campana, flechas por alojado con tope (D-037), puestos y el hostigador al 50 % (`proceso/86`). Falta enseñar la **defensa contra arietes** (los tres trabajos) y que la IA lea la cola del rival | medio | S–M |
| Pueblo para el jugador nuevo | Nuestros seis piden todo a mano; no hay uno de «una estrella» ni la dificultad marcada en la selección (C-125 está abierta) | medio | S–M |
| Hitos que son edificios | Los hitos traen aura (C-33) y algunos tiran flechas; en el AoE4 la elección de hito es **qué edificio te ahorrás** (cuartel, fortaleza, torre sobre la comida). Revisar los 18 pares (36 hitos) con ese ojo | medio | M |
| Unidades que se distinguen | Un top 20 confunde unidades del mismo pueblo nuevo; nosotros tenemos el problema de lejos (FFA, lectura en masa) y también de cerca entre unidades de la misma función | medio | S–M |
| Chat y rendición | Rendirse existe; no hay chat en la partida ni en la repetición | bajo | S–M |
| Complejidad por pueblo | Varios de los nuestros ya tienen muchas capas (bifurcación guaraní, barrios de Ayutthaya, corte etíope); no hay un número de dificultad ni un texto que diga «cuánto rinde» cada cosa | medio | S |

## 5. Oportunidades que encajan con Raíces (en orden)

1. **Capa de observador para 1v1 sobre lo que ya hay** (repeticiones, IA contra IA, `--cine`): la barra comparada, las colas, las estadísticas que se alternan, la tarjeta de los dos pueblos con su **faja tejida** (pallay, *witral*, *tibeb*: el arte ya existe, `proceso/68`) y un contador por pueblo de su mecánica propia (andenes del inca, rukas mapuches, la corte etíope en marcha, la acogida de Palmares, los barrios de Ayutthaya, la bifurcación guaraní). **V:** «Es lo que convierte nuestra asimetría en relato». **Arte:** los contadores con el ícono gouache del pueblo, no con números sueltos.
2. **Medir nuestro ritmo 1v1** con `tools/experta_edades.gd` y la telemetría: subidas, primera escaramuza, primera pelea grande, duración y forma de terminar, en una tabla igual a la del §3.4. Sin esto, todo lo demás es opinión.
3. **Relojes visibles.** Cuenta grande de sitios y de maravilla en el centro de arriba para los dos jugadores, contador de hitos caídos («3/4») y aviso en la repetición. Ya está casi todo en la simulación; es interfaz.
4. **Una convocatoria para un pueblo** (no para todos, D-003), como premio del castillo rápido o de un hito: tropa que llega en segundos, con cargas limitadas y pagada con el recurso propio. Candidatos a consultar con los historiadores [verificar]: la leva por turnos del Tawantinsuyu (sin pisar la mit'a de trabajo que ya existe), el llamado al malón mapuche, los regimientos que convoca la corte etíope, el servicio del *phrai* en Ayutthaya. **A:** «Le da al castillo rápido un premio que no es sagrado».
5. **Hitos que son edificios.** Revisar los pares de hitos para que en cada edad al menos uno **funcione como un edificio** (cuartel, fortaleza, torre que cubre la comida) y valga la pena ponerlo adelante; que la elección cambie la partida y no solo un aura.
6. **Gestas visibles para un pueblo** (el patrón de las sagas, sin lo sagrado): tres a cinco misiones con barra que premian su estilo. Encaja con un pueblo de incursión (el malón mapuche: destruir almacenes; cazar) [verificar con los historiadores]. Le da al jugador nuevo un objetivo en la I y al observador un contador.
7. **Un pueblo de «una estrella».** Que la dificultad se vea en la selección (cierra con C-125) y que un pueblo tenga una economía que se maneja sola (la cola automática, D5 de `diseno/30`, como rasgo de **ese** pueblo).
8. **Enseñar la defensa del 1v1** en el Arte de la guerra: los tres trabajos contra los arietes, leer la cola del rival, «no pelees mientras subís». Y que la IA experta los haga.
9. **Chat en la partida y en la repetición**, con la hora del juego, para red y para el observador.
10. **Leer las repeticiones para elegir las buenas**: un informe por partida (vueltas, hitos caídos, fortalezas canceladas, sitios) con lo que ya registra la telemetría, para el tráiler y para relatar sin conocer el final.

**No:** reliquias, arboledas y abadías (sagrado); aldeanos gratis para todos (le quita lo propio a la economía de cada pueblo); curarse comiendo como regla común.

## 6. Diez próximos pasos

1. **Tabla del ritmo 1v1** con `tools/experta_edades.gd` y la telemetría (seis pueblos, IA experta): edades, primera pelea, duración, cómo termina. Comparar con el §3.4. **Alto, S.**
2. **Barra comparada del observador** en las repeticiones y en IA contra IA: recursos, ingreso, aldeanos por recurso, aldeanos y militares contra, barra de tira y afloja. **Alto, M.**
3. **Relojes grandes** (sitios, maravilla, hitos «n/m») para los jugadores y el observador. **Medio, S.**
4. **Estadísticas del observador** que se alternan: ocioso, recolectado, destruido, aldeanos muertos, valor del ejército, y el neto «recolectado menos destruido». **Alto, S–M.**
5. **Contador de la mecánica de cada pueblo** y tarjeta de los dos pueblos al empezar, con su faja y su arte. **Medio, S–M.**
6. **Consulta al autor:** ¿una convocatoria como premio del castillo rápido, para qué pueblo? Con los historiadores, una ficha por candidato [verificar]. **Alto, M.**
7. **Revisión de los pares de hitos** con el criterio «qué edificio te ahorra»; torneo de estilos dirigido (`--con=fast_castle`) después. **Medio, M.**
8. **Arte de la guerra:** lección de defensa contra arietes y de leer la cola del rival; la IA experta con los tres trabajos. **Medio, S.**
9. **Dificultad visible por pueblo** en la selección (cierra C-125) y un pueblo de «una estrella» con su economía automática (D5 como rasgo propio). **Medio, S–M.**
10. **Chat con hora** en red y en las repeticiones. **Bajo, S–M.**

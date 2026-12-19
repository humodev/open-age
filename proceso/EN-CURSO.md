# En curso

Lo que se está haciendo ahora, con su estado. Se actualiza en cada push; cuando una etapa termina pasa al [índice](README.md) con su carpeta.

**Última actualización:** 2026-12-19 (129 terminada: segunda revisión AAA y competitiva)
**Última actualización:** 2026-12-19 (127 terminada: el núcleo de producción común)
**Última actualización:** 2026-12-18 (122 terminada: rendirse y torneos sin reloj)
**Última actualización:** 2026-12-18 (123 terminada: Megaazar)
**Última actualización:** 2026-12-18 (124 terminada)
**Última actualización:** 2026-12-18 (120 terminada)
**Última actualización:** 2026-12-18 (proceso 121, estandartes y emblema)
**Última actualización:** 2026-12-18 (117 terminada)

**Lista de edificios, hitos y unidades por pueblo** (para buscar imágenes históricas): [`docs/lista-pueblos.md`](../docs/lista-pueblos.md).

**Pendientes de todas las etapas, con el orden recomendado:** [`PENDIENTES.md`](PENDIENTES.md).

## Equipos trabajando

| Etapa | Equipo | Estado |
|---|---|---|
| 127 · Producción común | Sistemas, balance, arte | **Terminada** (ver abajo); rama `worktree-agent-a3d7b1f1fdf8ad51a`, lista para fusionar |
| 129 · Segunda revisión | Panel AAA y panel competitivo | **Terminada** (ver abajo); rama `worktree-agent-a5884db65623b7b70`, lista para fusionar |

## Terminadas hoy

- **129 · Segunda revisión AAA y competitiva** ([carpeta](129-revision/README.md), [análisis](../docs/analisis/brecha-aaa-2.md)): solo revisión, hash igual. 98 tomas de `main` con el juego de `110` más Megaazar, granjas, estandartes y rendición. **AAA 4,6 → 5,9** (niebla 3 → 7, efectos 3 → 6; vegetación, luz, interfaz y aprender a jugar sin cambio; tropas 4 → 5). **Competitivo 6,6 → 6,9**, pilares 2,8 → 3,1. Hoja de ruta de 12 etapas, nueva sección en [`PENDIENTES.md`](PENDIENTES.md): 1) lo que delata, 2) tropas con el kit, 3) «¿voy ganando?», 4) prueba cerrada con gente **(autor: VPS y testers)**, 5) firmas con el torneo sin sesgo. Esperan al autor también: voces (C-126) y mallas de tropa (48 créditos de Meshy).

- **127 · El núcleo de producción común** ([carpeta](127-produccion-comun/README.md), D-045, rama `worktree-agent-a3d7b1f1fdf8ad51a`): etapa 2 de lo común y lo propio. Cuartel, campo de tiro, establo (solo donde hubo caballo) y taller con los mismos números, huella, tecla e ícono en los seis; cinco edificios nuevos con los modelos de `118` (campos de tiro M/E/Pa, talleres T/M/Pa); cada unidad en su edificio sin perder ninguna (el asedio inca al taller, el flecheiro al campo de tiro, el tapyi en leñera y granero); grilla igual con página «Más». Balance con causa medida: gult etíope (R8, 37 → 52 %) y Aty guasu guaraní (R1, expertos 67 → 56 %). Normal (180) pueblos 42–55 %, expertos (90) estilos 33–60 %. Hash de `test_determinism` igual (2450488439), guardado versión 5. **C-166** (empalizada inca).

- **122 · Rendirse** ([carpeta](122-rendirse/README.md), D-044, rama `worktree-agent-a7092a985c32b5081`): toda IA se rinde cuando no ve manera de volver, comparando **poder** (ejército por costo y calidad contra la mezcla rival, economía, edad) y no tamaño, sostenido 3 minutos; aguante por estilo (rush 140 %, boom 75 %), en equipo solo con el equipo perdido, «GG» contra el jugador. Torneos de medición sin reloj (C-162 c), tope de 90 aparte. Normal: rendición 95 %, mediana 36:50, remontadas 25 → 33 %, pueblos 38–57 % (Etiopía 38, R8). Expertos: rendición 82 %, mediana 32:00, estilos 27–60 %, guaraníes 67 % (18 partidas), remontadas 36 → 40 %. Hash igual (2450488439). Lista para fusionar.

- **125 · Base por edad y vida ambiente** ([carpeta](125-base-por-edad-y-vida/README.md)), rama `worktree-agent-ac1aff958a1f6b731`: materiales, plazas, utilería y estandartes que crecen por edad en los seis pueblos (reglas de los historiadores en §2), y la vida ambiente (bandadas, humo, corral, polvo, aleteo). Hash igual. Falta: `tests/fps_tardio.sh` con la GPU libre (hoy la ocupaba el AoE4).
- **123 · Megaazar** ([carpeta](123-megaazar/README.md), D-043, C-165): Megaazar y Megaazar de tierra, recetas sorteadas con la semilla (centro, agua, relieve, monte, peñas, lagunas, recursos, bioma) que se prueban antes de ponerse y se vuelven a sortear si no son justas; la receta se lee al arrancar y en el resumen. 600 tiradas validadas (2 a 8 jugadores), hoja de 24. Hash igual (2450488439). Rama `worktree-agent-aa5ea314731507f1e`. Falta fusionar.

- **126 · Cámara con peso, agua y orillas** ([carpeta](126-camara-y-agua/README.md)), 2026-12-18, rama `worktree-agent-acb49dfb8fb926cae`: A8 y A10 de la brecha AAA. Cámara con aceleración, zoom al cursor, inclinación al alejar, vista panorámica, doble Espacio y seguir (I), con «Suavizado de cámara» para apagarla; agua con bajío por bioma, espuma que respira, anillos en los vados, nenúfares, juncos densos, orilla mojada y reflejos por preset. Hash igual (2450488439); opciones, paleta, `control_cruza` y `fps_tardio` en OK. Falta: que el autor pruebe la cámara a mano, y fusionar.
- **124 · Efectos de batalla** ([carpeta](124-efectos-de-batalla/README.md)), rama `worktree-agent-a22915ad8194f637b`: humo blanco de la pólvora que se queda y se va con el viento (arcabuces y cañones), polvo de la carga, del choque, del galope y de los elefantes, esquirlas y astillas cuando pega el asedio, polvo al caer, salpicaduras en los vados, columna de humo del incendio que se ve de lejos y en el minimapa, flechas con estela que se lee alejado. Batalla de 200: cuesta 1 fps en alto y medio en bajo. Hash igual. Falta fusionar.

- **120 · Retoques** ([carpeta](120-retoques/README.md)), 2026-12-18, rama `worktree-agent-a3f3234442fe58162`: sendas al minuto 2, granja (lindero, agua del arrozal, matas de cerca), herramienta por pueblo al cosechar, ariete nuevo con la faja del equipo, andamio de la casa de Castilla, `control_cruza` sin argumentos, velo del sigilo (solo dueño y aliados) y escalinatas del Qhapaq Ñan en las laderas (no se veían: arreglado). Hash igual; todas las pruebas y `fps_tardio` en OK. Falta fusionar.
- **121 · Estandartes y emblema** ([carpeta](121-estandartes-y-emblema/README.md), C-163 → C-164): el centro de cada pueblo con paños, bandera y pendones de tela como parte del modelo (la tela de cada tradición, viento, color del equipo), bandera de tela en los demás edificios, 18 emblemas del jugador (Opciones, partida personalizada, sala de red; puntaje y observador). Prueba a ciegas 24 de 24. Hash igual. Rama `worktree-agent-af0dea0b8f85745f3`.
| 120 · Retoques | `worktree-agent-ac0ac007ca44243a5` | En curso (solo imagen e interfaz): los ocho retoques; faltan las capturas de después y las pruebas |

## Terminadas hoy

- **117 · Ruido y ritmo** ([carpeta](117-ruido-y-ritmo/README.md), D-042): etapa 1 de lo común y lo propio (solo datos), maravillas sin efecto, la II a 400/200 con el mínimo de la IA para subir, y un pase de balance por datos. IA normal: pueblos 22–68 → **45–60 %**, la II 5:47 → 5:14. Expertos (90): estilos **30–63 %** (rush 77 → 43, castillo rápido 27 → 60), pueblos 44–72 % (guaraníes 72 en 18 partidas, a mirar en la etapa 2), Kraal real 75 → 61 %, Wat 0 → 14 %. Hash nuevo **2450488439**, guardado versión 4. Lista para fusionar (2026-12-18).
- **119 · Presupuesto tardío** ([carpeta](119-presupuesto-tardio/README.md)): minuto 40, preset alto: 4v4 8,7 → 27,8 fps y FFA de 8 6,1 → 35,6 (bajo: 11,9 → 40,1 y 5,8 → 55,4). Las causas: el minimapa esperaba a la simulación cada dos cuadros, las figuras fuera de cuadro proyectaban sombra en 4 cascadas (15,4 M de triángulos de sombra) y el búfer por instancia se llenaba en el FFA. De cerca se ve igual. Prueba nueva `tests/fps_tardio.sh` (falla debajo de 20 fps).
- **118 · Siluetas** ([carpeta](118-siluetas/README.md)): etapa 3 del plan. Kit de señales por papel en 33 modelos de los seis pueblos y 18 de los rivales (mástil con bandera, fogón, armero, blancos, cerco con bebedero, grúa, pilas de recurso); 11 re-siluetas (4 centros sin anillo, con el centro etíope IV como sala ancha; 4 cuarteles de nave larga; 3 campos de tiro con galpón y patio); modelos para la etapa 2 (campos de tiro de mapuches, Etiopía y Palmares; talleres). **Prueba a ciegas del jugador nuevo: 41 % → 100 %** de los papeles reconocidos. **C-163:** aprobar la hoja de antes y después.
- **103 · Remontadas** ([carpeta](103-remontadas/README.md), D-041): punto de reunión en todas las dificultades (la tropa llega junta), los pueblos con sigilo se juntan al borde del monte, ninguna IA apunta a un aldeano oculto que no detecta; acoso temprano y retirada solo en difícil y experta (primera escaramuza experta 6:28 → 4:39). Guaraníes 1 → 7 de 30 (23 %): la presión venía de la IA rival; queda para el torneo del hito. Sin cumplir: el de más edad y el de más ejército siguen ganando casi siempre (**C-162**: puntaje del tiempo límite).
- **113 · Respuesta y jugo** ([carpeta](113-respuesta-y-jugo/README.md)): cada orden suena según lo que hace (tela, arma, herramienta, martillo, puerta) bajo el instrumento del pueblo, una vez por clic; polvo y sonido al salir una tropa; muertes sin quejidos; sangre optativa y apagada; temblor leve solo con asedio y derrumbes cerca; la edad, la alarma y los ataques bajan la música; volumen de interfaz y llaves de destellos, temblor, sangre y números en Opciones. 23 sonidos CC0.
- **115 · Niebla y suelo** ([carpeta](115-niebla-y-suelo/README.md)): niebla en dos estilos (gouache refinada o pizarra, la de fábrica; **C-161** para elegir), borde suave que se mueve, lo no explorado casi negro; suelo en mosaico (tierra húmeda, arena, musgo, ocre) con grava junto a piedra y oro y pasto gastado junto a edificios, contraste 0,125 → 0,143; senderos por el tránsito, marcados al minuto 15, al minuto 2 todavía se confunden (falta un ajuste).
- **109 · Granjas** ([carpeta](109-granjas/README.md)): una granja común para todos (borde de tierra con estacas, suelo labrado con surcos en relieve, cultivo que se mueve con el viento, etapas por la comida que queda: siembra, joven, madura, cosechada en rastrojo); por pueblo cambia solo el cultivo y el tono del suelo por bioma. Dos especiales porque son mecánica: el arrozal de Ayutthaya con agua y el andén inca. Los granjeros trabajan dentro del campo, a lo largo de los surcos.
- **114 · Obra y derrumbe** ([carpeta](114-obra-y-derrumbe/README.md)): sistema genérico para todos los edificios. Obra que sube con andamio del material de cada pueblo (madera, palos atados, bambú, caña) y polvo; daño en tres niveles (grietas, hollín, brasas, humo y fuego); derrumbe que tiembla, se hunde y deja escombros por material que se desvanecen. Arreglado: los modelos locales aparecían enteros desde el 0 % en preset medio y alto. 30 edificios ardiendo en bajo: 54 → 45 fps.
- **116 · Sin maquetas** ([carpeta](116-sin-maquetas/README.md)): cercos de los centros IV con el kit de murallas, centro etíope IV hecho a mano (sala con cúpula y mástil, sin anillo), las formas blancas guaraníes eran el yerbal silvestre sin modelo, llamas y rebaños con pelaje por especie, ariete, catapulta y cañón en Blender compartidos con piel por pueblo y piezas que se mueven. La Guía no se abre en IA contra IA, observador ni repeticiones (C-160: ¿G sigue andando ahí?).
- **105 · Sitios separados** ([carpeta](105-sitios-separados/README.md), D-040): ningún edificio defensivo cubre dos sitios en los 5 mapas (2–8 jugadores) ni en los 13 clásicos (antes, en Islas uno solo cubría de 4 a 8). Entre expertos, las partidas que terminan por sitios bajan de 68 a 33 % en Pampa y de 51 a 33 % en Vados.
- **111 · Revisión de mecánicas** ([carpeta](111-revision-mecanicas/README.md)): `tests/mecanicas.gd` (55 controles). Arreglados el Qhapaq Ñan (banda de 1–3 casillas, solo dueño y aliados, ruta preferida, destructible por tramos, mejoras por edad +25/30/35/45 % con aspecto propio), el potirõ, el riego y la tasa «*»; Iglesia, Mocambo de guerra, Remonta y Qollqa cumplen lo que prometen. **Falta:** torneo de balance de estos cambios; la IA inca casi no usa el camino ni lo repara, y los rivales no lo cortan (para 103).


- **110 · Brecha AAA** ([carpeta](110-brecha-aaa/README.md), [análisis](../docs/analisis/brecha-aaa.md)): promedio 4,6/10 contra el AoE4 (menú 7; luz, vegetación, cámara e interfaz 6; suelo, agua, edificios, tropas, vida, respuesta, audio, aprendizaje y rendimiento 4–5; efectos de combate y niebla 3). Hoja de ruta de 15 etapas; en marcha las 1–5 (115, 116, 114, 113).
- **112 · Lo común y lo propio** ([carpeta](112-comun-y-propio/README.md), [diseño](../docs/diseno/33-comun-y-propio.md)): 55 elementos × 6 pueblos; 56 diferencias que son ruido, 26 firmas que quedan; base común de 15 edificios y 13 líneas de tropa; 11 modelos a re-siluetear y 5–8 nuevos, sin créditos de Meshy; plan en 5 etapas. **Esperan tu decisión: C-148 (aprobar el plan) a C-159** en la página de consultas.

## Últimas decisiones del autor

- **2026-12-18:** C-123 a (relevo UDP, cerrada), C-135 a (antorchas confirmadas), C-140 a (leva de Ayutthaya, y pensar algo propio para el malón mapuche), C-160 a (sin Guía en el observador), C-162 c (torneos sin reloj), C-163 c (estandartes integrados y emblema del jugador: hecho en 121); rendirse como los jugadores reales comparando poder y no tamaño; megarandom y megarandom de tierra; más paralelo.

- **2026-12-11 (página):** C-143 b (la II a 400/200 y la IA que no sube sin su mínimo), C-148 a (plan aprobado), C-149 a C-154 a (firmas de cada pueblo como las propuso el panel), C-155 a (taller para todos, establo solo donde hay caballo), C-156 a (tres motores de riqueza: mapuches, Etiopía y Ayutthaya), C-157 a (el sigilo solo para los guaraníes), C-158 a (maravilla común sin efecto), C-159 c (cada pueblo con su árbol), C-161 b (niebla pizarra). (2026-12-10)

- Granjas y todo lo demás: base común y pocas firmas por pueblo (112); la granja va primero.
- La IA en Fácil también agrupa y hace micro; Fácil se facilita por otras vías.
- Qhapaq Ñan: solo para el dueño, destructible, banda ancha, mejoras por edad con su estilo.
- Edificios que prometen más de lo que dan: que lo cumplan.
- Segunda pasada de luz (107): pendiente de que el autor la vea en el juego.

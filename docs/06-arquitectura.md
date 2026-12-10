# 06 — Arquitectura

Cómo está construido el juego en Godot (D-010). Las decisiones de esta página que todavía no están aprobadas figuran como propuestas en `04-decisiones.md` (P-001 a P-005).

## Principios

1. **La simulación no sabe que existe la pantalla.** `src/sim/` no usa nodos, escenas, física ni `Time`. Es código puro que recibe comandos y avanza ticks.
2. **La presentación no decide nada.** `src/game/` lee el estado de la simulación, lo dibuja y traduce la entrada del jugador en comandos.
3. **Todo número de balance está en `data/`** (D-008). El código lee claves; no tiene constantes de juego.
4. **Cada mecánica única es un módulo con parámetros** (test del módulo, `01`). Una civilización es un archivo de datos que activa módulos, no código propio.

## Estructura del repositorio

```
project.godot
docs/            Diseño (este directorio)
data/            Números de balance, JSON
  reglas.json    Tick, población, contadores, mapa
  unidades.json
  edificios.json
  recursos.json  Recursos del mapa (árboles, rocas…)
  edades.json    Nombres genéricos, costos de hito, bonificaciones
src/sim/         Simulación determinista (sin nodos)
  sim.gd         Estado, comandos, sistemas por tick
  sim_entity.gd  Entidad (unidad, edificio o recurso)
  sim_map.gd     Grilla, generación del mapa, búsqueda de caminos
  sim_data.gd    Carga de datos a enteros
  sim_rng.gd     Generador pseudoaleatorio propio
  sim_fog.gd     Visión y niebla por jugador
  sim_mods.gd    Módulos de civilización (recurso propio, caminos, saqueo, liberación, acogida, sigilo, relevo, obra colectiva, defensa en altura)
  sim_ai.gd      IA de escaramuza (emite comandos como un jugador)
  sim_muro.gd    Adarve, tiro desde la cerca, asedio de campo, mantelete y antorcha (proceso/97)
  sim_carga.gd   Carga de caballería, pisotón y aceleración de cada paso (proceso/97)
  sim_ai_muro.gd La IA con muros, asedio de campo, campamentos y contra el ariete (proceso/97)
  sim_buzon.gd   Comandos del hilo principal mientras la simulación corre en su hilo (proceso/79)
src/game/        Presentación
  main.gd        Arranque, bucle de ticks, argumentos de línea de comandos
  sim_hilo.gd    La simulación en un hilo del WorkerThreadPool (proceso/79)
  vista_foto.gd  Lo que el dibujo lee de la simulación mientras el hilo corre
  instantanea.gd Lo que la interfaz lee de la simulación, una copia inmutable por cuadro (proceso/98)
  world_view.gd  Mallas de entidades, interpolación, efectos
  meshes.gd      Construcción procedural de las piezas de maqueta
  rts_camera.gd  Cámara
  controller.gd  Selección, órdenes, colocación, atajos
  hud.gd         Interfaz
  minimap.gd     Minimapa
  overlay.gd     Barras de vida y rectángulo de selección
tests/           Pruebas sin ventana (determinismo, rendimiento)
```

## Determinismo

Requisito desde H1 (`02`, riesgos) para que el multijugador de H5 sea por **lockstep**: cada cliente corre la misma simulación con los mismos comandos y solo se transmiten comandos.

Reglas de código para `src/sim/`:
- **Solo enteros** en el estado. Posiciones en milésimas de casilla (`1000 = 1 casilla`). Tiempos en milisegundos. Porcentajes en enteros.
- Los datos JSON se convierten a enteros al cargarse (`sim_data.gd`); un valor con decimales en `data/` es un error.
- Raíz cuadrada entera (`Sim.isqrt`) con corrección; nunca `sin`, `cos`, `atan2` ni `Vector2` en el estado.
- Aleatoriedad solo con `SimRng` sembrado por la partida.
- Iteración en orden de `id` (las entidades se guardan en un arreglo ordenado por creación).
- La búsqueda de caminos usa `AStarGrid2D` del motor: es código nativo y determinista con las mismas entradas en la misma versión de Godot. Riesgo abierto entre plataformas: ver A-009.
- `Sim.state_hash()` resume el estado. `tests/test_determinism.gd` corre dos partidas IA contra IA con la misma semilla y compara los hashes en cada tick.

## Bucle

```
main._process(delta):
    acumulador += delta
    mientras acumulador >= tick:
        sim.step()            # aplica comandos del tick y corre sistemas
        world_view.on_tick()  # guarda posiciones previas para interpolar
        acumulador -= tick
    world_view.render(acumulador / tick)
```

### Simulación en su propio hilo (proceso/79, C-122 a)

Por defecto los ticks corren en un hilo del `WorkerThreadPool` (`src/game/sim_hilo.gd`); `--sim-hilo=0` o `data/rendimiento.json → simulacion_en_hilo` los devuelven al hilo principal (el mismo bucle de arriba), para depurar y comparar. El cuadro en hilo:

```
entrada, interfaz, control, main._process     # leen la simulación quieta; main cuenta los ticks que tocan
Lanzador (process_priority 1000, el último):
    world_view.preparar()                     # lo del cuadro que lee la simulación (bandera, aros, niebla)
    SimHilo.lanzar(n)                         # n pasos en el hilo, con el lockstep antes y después de cada uno
    world_view.dibujar(alfa)                  # mientras tanto: interpolar, girar y animar con la foto, sin leer `sim`
    SimHilo.esperar()                         # el hilo termina; se abre el buzón de comandos
    world_view.on_tick(eventos, …)            # publicar: la foto nueva y los eventos de cada tick (hud, audio, cine)
llamadas diferidas, temporizadores, _draw, dibujo del motor   # la simulación ya está quieta
```

- **Doble búfer de la vista:** `on_tick` copia lo que dibuja cada cuadro (posiciones previa y actual, y una sombra `SimEntity` por unidad con orden, blanco, carga, enfriamiento; `VistaFoto` para los blancos y el `tick_ms`); `dibujar` solo lee eso. Se dibuja con la foto del cuadro anterior: un cuadro de demora, la misma interpolación.
- **Comandos:** lo que manda el hilo principal mientras el hilo corre queda en `Sim.buzon` (`SimBuzon`, con cerrojo) y entra al terminar, con el tick que tendría en un solo hilo; lo que ordena la IA o el lockstep desde adentro del paso va directo. Lo que el lockstep manda por la red sale al terminar (`SesionRed.diferir_envio`). El buzón no es estado (no va al hash ni a las fotos).
- **Por qué se esperaba dentro del cuadro:** la interfaz lee la simulación viva desde unos treinta lugares (procesos, `_draw`, temporizadores, llamadas diferidas, la entrada). Con la simulación entre cuadros (abajo, `proceso/98`) eso se resolvió con una instantánea, una ventana quieta y barreras.
- **Solo lo que se mueve o se ve:** por cuadro, `dibujar` recorre las unidades (las de fuera de la pantalla se ubican una vez por tick, sin girar ni animar), los edificios que se están asentando y los anillos de lo elegido. Los edificios y los recursos se redibujan en el tick solo si cambió algo (vida, obra, dueño del sitio, niebla, edad). El minimapa dibuja en tandas y toma la niebla de la vista con un sombreador.

Orden de sistemas dentro de `step()`: comandos → IA → producción → edificios que atacan → unidades (máquina de estados) → separación → limpieza de muertos → victoria. El orden es parte del contrato de determinismo; cambiarlo cambia los hashes.

- **Solapar con el dibujo del motor (proceso/89):** `--sim-solapa=dibujo` (o `data/rendimiento.json → simulacion_mientras_dibuja`) lanza los ticks en `RenderingServer.frame_pre_draw` y los espera en `frame_post_draw`, cuando ya corrieron los procesos, las llamadas diferidas, los `_draw` y los temporizadores; si el motor no dibuja (ventana minimizada), el lote corre al cuadro siguiente como antes. Está apagado: en el hilo principal el dibujo del motor cuesta ~5 ms y mover la vista ~11, así que no gana. El paso que falta sigue siendo que la interfaz lea una foto.

### La simulación entre cuadros (proceso/98)

De fábrica (`data/rendimiento.json → simulacion_entre_cuadros`, `--sim-cruza=0|1`; nunca en red) el lote de ticks se larga al final de un cuadro y sigue durante el siguiente. Si todavía no terminó, el cuadro se dibuja con la foto que hay y la interfaz que lee la simulación viva se saltea. El cuadro:

```
entrada                           # clic, tecla o rueda: SimHilo.quieta (barrera, window_input); mover el mouse no
interfaz con la instantánea (prioridad 0)   # hud, barra, reloj, minimapa, alertas, cola, ficha, puntaje, observador: no leen `sim`
lo que lee la simulación viva (prioridad 999: main, control, audio, consejos, capas…)
    if SimHilo.lista(self, delta) < 0: return    # el hilo sigue: este cuadro se saltea y el tiempo se junta
Lanzador (1000):
    hilo corriendo → view.dibujar(alfa) y nada más
    si no → publicar (on_tick, hud, audio, observador) · main._instantanea(): Instantanea.armar + al_publicar de cada parte
            · view.preparar · _lanzar_cruza.call_deferred()
llamadas diferidas: los _draw que se pidieron en el cuadro (simulación quieta), después SimHilo.lanzar(n) y view.dibujar
temporizadores, dibujo del motor, cuadro siguiente       # a la par del hilo
```

- **Instantánea** (`src/game/instantanea.gd`): una por cuadro, armada con la simulación quieta; por jugador recursos, población, edad, equipo y derrota; del local, aldeanos por recurso, ociosos, recurso propio y lo elegido. Arreglos y diccionarios con `make_read_only()`: inmutable una vez publicada. Las partes que leen más (el reloj, el minimapa, las alertas, la cola, la ficha, el puntaje, el observador) arman lo suyo en `al_publicar(inst)` con la simulación quieta y dibujan eso.
- **Barrera** (`SimHilo.quieta(quien)`): espera al hilo si corre; lo cuenta por quien (`tools/fps_partida.gd` lo imprime). Va en la entrada, en los `_draw` que leen la simulación (por si se piden fuera de la ventana quieta), en las ayudas al pasar el mouse que la leen, al guardar, salir, reiniciar y armar otra partida.
- **Comandos:** igual que en `proceso/79`: lo que llega mientras corre va al buzón y entra al terminar, con el tick de después del lote. Un clic o una tecla esperan antes al hilo, así que su orden entra directo.
- **Pruebas y herramientas:** con `--autotest` o bajo un guion que extiende `SceneTree` (salvo `tools/fps_partida.gd`, que pide `SimHilo.medir_real`) el lote se larga en `frame_pre_draw` y se espera en `process_frame`: sus corrutinas leen la simulación al volver de los temporizadores y de `process_frame`.
- **Qué sigue leyendo la simulación viva:** `SimHilo.LECTORES_VIVOS` (control, audio, cine, consejos, guía, capas del mundo y de órdenes, cuenta grande, grupos, paneles de economía, edad y fin, panel de la base, repetición, ondas, overlay) y `main`: corren solo con la simulación quieta. Los `_draw` de la selección, la grilla y los objetivos se piden en `Hud.al_publicar`. Detalle en `proceso/98-interfaz-con-instantanea/README.md`.

### Costo por tick (proceso/89)

- **Tablas de vecinos:** `_ehash`/`_emask` (celdas de 4 casillas) tienen solo unidades y se rehacen en cada tick; los edificios van en `_bhash`/`_bmask`, que se rehacen solo cuando aparece o muere uno (`_b_ver`). Quien busca unidades recorre `_ehash`; `find_enemy` recorre las dos.
- **Muertos:** `_died` anota lo que muere; `_cleanup` lo saca de cada lista con `erase` (con más de 48 en un tick, rearma las listas).
- **Versión de edificios por dueño** (`Sim.bver_of`): sube cuando un jugador gana, termina o pierde un edificio; la IA guarda lo que calcula con sus edificios mientras no cambie.
- **La IA** junta una vez por tick la lista de militares enemigos (`SimAI._enemy_military`) y pregunta `Sim.can_research` (sin armar el texto de `research_block`).
- **Pensada liviana** (`reglas.ia_turnos`): desde 6 IA, una de cada `completa_cada` pensadas es completa y las otras solo reparten aldeanos, entrenan aldeanos, levantan casas y miran la campana (`SimAI._think_light`). Cambia el resultado de las partidas de 6 o más IA; las de menos no cambian.
- **Caché de caminos:** guarda una copia del camino; el que devuelve pasa a ser `e.path` y se vacía con `clear()` (antes vaciaba también el guardado, y una partida cargada de una foto seguía distinto que la continua).
- **Medir:** `tools/perfil_sim.gd -- --partida=ffa8` (8 IA expertas en mapa grande, todos contra todos) da la mediana, el p95 y el peor tick por minuto y el costo de cada sistema en los minutos 10, 20, 30 y 40.

## Entidades

Una sola clase (`SimEntity`) con categoría `UNIDAD`, `EDIFICIO` o `RECURSO`. Las capacidades salen de los datos: un edificio es depósito porque tiene `deposito`, produce porque tiene `produce`, dispara porque tiene `ataque`. No hay subclases por tipo.

Máquina de estados de unidades: `INACTIVA`, `MOVER`, `ATACAR_MOVIENDO`, `ATACAR`, `RECOLECTAR`, `ENTREGAR`, `CONSTRUIR`.

## Movimiento

- **Caminos**: A* sobre la grilla de casillas, con diagonales solo si no cortan esquinas. Las casillas de edificios y recursos son sólidas, salvo las de edificios transitables (granjas) y las partes pisables de la huella. Hay una grilla por jugador: sus puertas son pasables para él y sólidas para los demás.
- **Grupo**: una orden de movimiento reparte destinos en formación alrededor del punto, en orden de `id`.
- **Separación**: tabla espacial de celdas; las unidades superpuestas se empujan sin entrar en casillas sólidas. Choques suaves (proceso/60, `reglas.movimiento.separacion`): una superposición chica se tolera, se corrige una parte por pasada, la inactiva le abre paso de costado a la que camina y dos que se cruzan de frente se esquivan por su derecha.
- **Salida**: lo que sale de un edificio aparece en la casilla libre del borde más cerca del punto de reunión que llega a él (`Sim._spawn_tile`, `reglas.movimiento.salida`).
- **Sin avance**: quien camina y no se acerca en `movimiento.llegada.sin_avance_ticks` llega (si está cerca del destino de una orden de mover) o recalcula el camino; en grupo, el que tiene algo sólido entre él y su lugar va por las casillas del camino del grupo (`movimiento.rodeo`).
- **Huella pisable**: esquinas, anillo o toda la huella de un edificio se caminan según `reglas.huella_pisable` (siguen ocupadas para construir).
- **Persecución**: contra unidades se recalcula el camino cuando el objetivo cambia de casilla, como máximo cada pocos ticks; a corta distancia se avanza en línea recta.
- **Medición H1**: `tests/bench.gd` corre 200 unidades peleando y reporta milisegundos por tick. El criterio de H1 es que el tick promedio entre en el presupuesto (`reglas.json` → `tick_ms`) con margen para la imagen.

## Datos

JSON en `data/`, legible por agentes y por diffs de git. Convenciones:
- Claves en español sin tildes ni eñes (`pob`, `edad_min`, `vision`).
- Distancias en milésimas de casilla; velocidades en milésimas de casilla por segundo; tasas en milésimas de unidad de recurso por segundo; tiempos en milisegundos.
- Las civilizaciones son archivos `data/civs/<clave>.json`. `SimData._merge` arma una tabla completa por civilización (unidades, edificios, investigaciones, edades, hitos, módulos) con la misma interfaz que la capa común, y la simulación consulta `dp(pid)`.
- Propiedades de datos que no necesitan módulo: `renta` (produce sin aldeanos), `empaca_en` y `despliega_en` (base móvil), `cantidad` y `deja` (roza que se agota y deja otra fuente), `permite_ladera` y `bono_ladera_pct` (andenes), `bono_agua_pct` (arrozales), `area` (daño en área), `frena_ms` (boleadoras), `municion` (se rompe), `espinas` (cerca que hiere), `oculto`, `acoge` y `cuenta_victoria`.

## Presentación

- Una malla procedural por tipo, construida con primitivas (`meshes.gd`) en estética de maqueta (`07-arte-y-ui.md`).
- Interpolación lineal entre el tick previo y el actual.
- Selección por proyección a pantalla, sin física.
- La interfaz se construye por código con un tema común (`hud.gd`).

## Multijugador (H5)

Lockstep con retardo de entrada: los comandos locales se programan para `tick_actual + retardo`. La simulación ya recibe los comandos con número de tick, así que agregar red no cambia `src/sim/`. Detección de desincronización comparando `state_hash()` periódicamente.

Prototipo en `src/net/` (proceso/37): `SimRed` (subclase de `Sim` que solo pisa `push_command`), `Lockstep` (turnos, inyección en orden de jugador, hashes, pausas), `RedTransporte` (ENet) y `SesionRed` (sala, reconexión con re-simulación). Parámetros en `data/red.json`. Prueba: `tests/red.gd`.

## Pruebas

Se corren sin ventana:

```
godot --headless --path . -s tests/test_determinism.gd
godot --headless --path . -s tests/bench.gd
```

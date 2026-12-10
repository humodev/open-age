class_name SimHilo
extends RefCounted
## --- simulación en hilo (proceso/79, C-122 a) --- Corre los ticks de un cuadro en un hilo del
## WorkerThreadPool mientras el hilo principal dibuja el cuadro con la foto del tick anterior.
##
## El cuadro (main.gd y SimLanzador): la interfaz y la entrada leen la simulación quieta; main
## cuenta los ticks que tocan; el lanzador (el último nodo en procesarse) prepara la vista,
## lanza los ticks, dibuja con la foto (WorldView.render no toca `sim`), espera al hilo y publica
## lo nuevo (posiciones, eventos) para el cuadro siguiente. Fuera de ese tramo la simulación
## está siempre quieta: los temporizadores, las llamadas diferidas, los `_draw` y la entrada del
## cuadro siguiente la pueden leer como siempre.
##
## Los comandos que manda el hilo principal mientras tanto esperan en `Sim.buzon` y entran al
## terminar, con el tick que tendrían en un solo hilo. El lockstep corre dentro del hilo (los
## turnos se cierran e inyectan antes de cada paso, como siempre) y lo que hay que mandar por la
## red sale al terminar. Nada de esto cambia el estado: el hash es el mismo con y sin hilo.

static var _cfg := {}

# --- proceso/98: la simulación entre cuadros ---
## El hilo de la partida en curso (lo pone main al armarla): la barrera `quieta` lo espera.
static var activo: SimHilo = null
## ¿Los ticks siguen de un cuadro al siguiente? (main lo pone al armar la partida; ver `entre_cuadros`)
static var cruza := false
## Quién hizo esperar al hilo fuera del lanzador, y cuántas veces (para medir: tools/fps_partida.gd).
static var barreras := {}
## Una herramienta que extiende SceneTree (tools/fps_partida.gd) pide el modo de verdad; las demás
## pruebas van con la largada al dibujar y la barrera en cada `process_frame` (main._armar_hilo).
static var medir_real := false
static var barreras_us := 0
## µs del hilo principal haciendo otra cosa mientras corría la simulación (de la largada a la
## espera) y con la simulación quieta (de la espera a la largada siguiente). Para medir.
static var us_a_la_par := 0
static var us_quieta := 0
var _t_largada := 0
var _t_fin_espera := 0

var sim: Sim
var red: SesionRed = null
var velocidad := 1.0
var pedidos := 0 # ticks pedidos en este lote
var hechos := 0 # ticks hechos
var frenado := false # el lockstep no dejó avanzar (falta el turno del otro, pausa)
var eventos: Array = [] # los eventos de cada tick hecho, en orden
var pre := {} # id -> Vector2i: posiciones antes del último paso (con dos o más ticks por lote)
var us := 0 # µs de simulación de este lote (en el hilo)
var us_espera := 0 # µs que el hilo principal esperó al hilo de la simulación en este lote
var _tarea := -1
var por_publicar := false # --- proceso/98 --- hay un lote hecho que main todavía no publicó


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var f := FileAccess.open("res://data/rendimiento.json", FileAccess.READ)
		_cfg = JSON.parse_string(f.get_as_text()) if f != null else {}
		if _cfg == null:
			_cfg = {}
	return _cfg


## ¿Va en hilo? `--sim-hilo=0|1` manda; si no, data/rendimiento.json → simulacion_en_hilo.
static func activo_por_defecto(args: Dictionary) -> bool:
	if args.has("sim-hilo"):
		return str(args["sim-hilo"]) != "0"
	return bool(cfg().get("simulacion_en_hilo", true))


## --- proceso/89 --- ¿Los ticks corren mientras el motor dibuja (y no solo mientras se mueve la
## vista)? `--sim-solapa=dibujo|vista` manda; si no, data/rendimiento.json → simulacion_mientras_dibuja.
static func solapa_dibujo(args: Dictionary) -> bool:
	if args.has("sim-solapa"):
		return str(args["sim-solapa"]) != "vista"
	return bool(cfg().get("simulacion_mientras_dibuja", true))


## --- proceso/98 --- ¿La simulación sigue de un cuadro al siguiente (se lanza al final de un
## cuadro y se espera en el siguiente, cuando algo la necesita quieta)? `--sim-cruza=0|1` manda;
## si no, data/rendimiento.json → simulacion_entre_cuadros.
static func entre_cuadros(args: Dictionary) -> bool:
	if args.has("sim-cruza"):
		return str(args["sim-cruza"]) != "0"
	return bool(cfg().get("simulacion_entre_cuadros", false))


## --- proceso/98 --- La barrera. Lo que lee la simulación viva fuera de la ventana quieta (la que
## va de la espera a la largada, en el lanzador) la llama antes: si el hilo está corriendo, lo
## espera; si no, no cuesta nada. Con la simulación entre cuadros apagada el hilo nunca está
## corriendo cuando la interfaz llama, así que no cambia nada.
static func quieta(quien: String = "") -> void:
	var h := activo
	if h == null or h._tarea < 0 or OS.get_thread_caller_id() != OS.get_main_thread_id():
		return
	var t0 := Time.get_ticks_usec()
	h.esperar()
	barreras_us += Time.get_ticks_usec() - t0
	barreras[quien] = int(barreras.get(quien, 0)) + 1


## --- proceso/98 --- ¿El hilo de la simulación está corriendo ahora (largado y sin terminar)?
static func corriendo() -> bool:
	if simular_corriendo:
		return true
	var h := activo
	return h != null and h._tarea >= 0 and not WorkerThreadPool.is_task_completed(h._tarea)


## --- proceso/98 (segunda parte) --- Para las pruebas (tests/control_cruza.gd): hace de cuenta
## que el hilo corre, sin hilo, para comparar lo que la interfaz guardó con lo que lee viva.
static var simular_corriendo := false


## --- proceso/98 (segunda parte) --- Para lo que corre en cada cuadro y lee la simulación viva
## solo cuando puede (el control, el audio, el cine): true si el hilo no corre. Si terminó, lo
## recoge sin esperar (entran los comandos que esperaban en el buzón).
static func libre() -> bool:
	if not cruza:
		return true
	if corriendo():
		return false
	quieta("recoger")
	return true


static var _salteado := {} # id del nodo -> delta juntado mientras se salteaba su _process


## --- proceso/98 --- Para el `_process` de lo que lee la simulación viva: si el hilo sigue
## corriendo, devuelve -1 (ese cuadro se saltea y el tiempo se junta); si no, lo recoge (si ya
## terminó) y devuelve el delta, con lo juntado en los cuadros salteados. Así sus relojes no
## se atrasan. Fuera de la simulación entre cuadros, devuelve `delta` sin más.
static func lista(n: Object, delta: float) -> float:
	if not cruza:
		return delta
	var id := n.get_instance_id()
	if corriendo():
		_salteado[id] = float(_salteado.get(id, 0.0)) + delta
		salteos += 1
		return -1.0
	quieta("recoger") # (ya terminó: no espera)
	if _salteado.has(id):
		delta += float(_salteado[id])
		_salteado.erase(id)
	return delta


static var salteos := 0 # _process salteados (para medir)


## --- proceso/98 --- Lo que lee la simulación viva en su `_process` y todavía no lee la
## instantánea: con la simulación entre cuadros va al final del cuadro (justo antes del lanzador,
## después de la interfaz que ya lee la instantánea), y su `_process` empieza con `quieta`.
static func lector_vivo(n: Node) -> void:
	if cruza:
		n.process_priority = 999


## --- proceso/98 --- Los guiones cuyo `_process` todavía lee la simulación viva (main los pasa
## a prioridad 999 al entrar al árbol). Lo que pasa a leer la instantánea sale de esta lista.
const LECTORES_VIVOS := ["panel_base.gd", "ondas_agua.gd", "consejos.gd", "panel_fin.gd", "mundo_capa.gd"]


static func marcar_lector(n: Node) -> void:
	if not cruza:
		return
	var sc: Script = n.get_script()
	if sc != null and LECTORES_VIVOS.has(sc.resource_path.get_file()):
		n.process_priority = 999


func _init(s: Sim) -> void:
	sim = s
	sim.buzon = SimBuzon.new()


func ocupado() -> bool:
	return _tarea >= 0


## Lanza `n` ticks en el hilo. Desde el hilo principal, con la simulación quieta.
func lanzar(n: int, r: SesionRed) -> void:
	esperar()
	pedidos = n
	hechos = 0
	frenado = false
	eventos = []
	pre = {}
	us = 0
	us_espera = 0
	red = r
	if n <= 0:
		return
	sim.buzon.cerrar()
	if red != null:
		red.diferir_envio = true
	por_publicar = true
	_t_largada = Time.get_ticks_usec()
	if _t_fin_espera > 0:
		us_quieta += _t_largada - _t_fin_espera
	_tarea = WorkerThreadPool.add_task(_trabajar, true, "simulación")


## Espera a que el hilo termine y abre la entrada (desde el hilo principal).
func esperar() -> void:
	if _tarea < 0:
		return
	var t0 := Time.get_ticks_usec()
	us_a_la_par += t0 - _t_largada
	WorkerThreadPool.wait_for_task_completion(_tarea)
	_t_fin_espera = Time.get_ticks_usec()
	us_espera += _t_fin_espera - t0
	_tarea = -1
	if red != null:
		red.diferir_envio = false
		red.enviar_salida()
	sim.buzon.abrir(sim)


## En el hilo: los pasos, con el lockstep antes y después de cada uno, como main.gd en un hilo.
func _trabajar() -> void:
	var tope_us := int(sim.tick_ms * 1000 / maxf(1.0, velocidad))
	for i in pedidos:
		if red != null and not red.antes_del_paso():
			frenado = true
			break
		if i == pedidos - 1 and i > 0:
			for u: SimEntity in sim.all_units():
				pre[u.id] = Vector2i(u.x, u.y)
		var t0 := Time.get_ticks_usec()
		sim.step()
		if red != null:
			red.despues_del_paso()
		var dt := Time.get_ticks_usec() - t0
		us += dt
		if dt > tope_us:
			sim.tele.add(sim.tick, "tick_lento", -1, -1, -1, {"ms": dt / 1000, "x": velocidad}, "tl", 50)
		eventos.append(sim.events.duplicate())
		hechos += 1

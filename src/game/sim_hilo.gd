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
	_tarea = WorkerThreadPool.add_task(_trabajar, true, "simulación")


## Espera a que el hilo termine y abre la entrada (desde el hilo principal).
func esperar() -> void:
	if _tarea < 0:
		return
	var t0 := Time.get_ticks_usec()
	WorkerThreadPool.wait_for_task_completion(_tarea)
	us_espera += Time.get_ticks_usec() - t0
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

extends SceneTree
## --- rendimiento 70 --- Prueba de resistencia (proceso/70-rendimiento-y-red): una partida de IA
## contra IA con ventana, durante horas, midiendo cada minuto la memoria (del proceso, de los
## objetos, nodos, recursos y huérfanos, y de video), los cuadros por segundo y el peor cuadro.
## A los --guardar_min minutos (reales) guarda la partida, la vuelve a cargar con el juego (como
## «Cargar» del menú) y comprueba el hash. Si una partida termina, empieza otra con otra semilla
## (así también se mide lo que deja cada partida al terminar). La cámara salta cada --cam_s
## segundos a la gente de algún jugador, como un espectador.
##
##   godot --path . -s tools/soak.gd -- --aivai --jugadores=ia:mapuches:1:dificil,ia:etiopia:2:dificil,… \
##       --terreno=llano --mute --minutos=120 --guardar_min=60 --csv=proceso/70-rendimiento-y-red/pruebas/soak.csv
##
## Los argumentos que no son de esta herramienta pasan a main.gd tal cual.

var args := {}
var main: Node
var _csv: FileAccess
var _t0 := 0
var _prox := 0
var _frames0 := 0
var _peor_us := 0
var _cuadro_us := 0
var _lentos := 0 # cuadros de más de 50 ms
var _partidas := 1
var _guardado := false
var _cam_t := 0.0
var _rng := RandomNumberGenerator.new()
var _vieja: Sim = null # la partida que se está cerrando


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_rng.seed = int(args.get("seed", "7"))
	Opciones.solo_lectura = true # no se tocan las opciones del jugador
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	var ruta := str(args.get("csv", "user://soak.csv"))
	DirAccess.make_dir_recursive_absolute(ruta.get_base_dir())
	_csv = FileAccess.open(ruta, FileAccess.WRITE)
	_csv.store_line("min_real,min_juego,partida,fps,peor_ms,lentos,rss_mb,estatica_mb,objetos,nodos,recursos,huerfanos,video_mb,texturas_mb,buffers_mb,entidades,activas,visuales,esqueletos_propios,evento")
	_csv.flush()
	_t0 = Time.get_ticks_msec()
	_prox = _t0 + 5000
	_frames0 = Engine.get_frames_drawn()
	_cuadro_us = Time.get_ticks_usec()
	process_frame.connect(_cuadro)


func _rss_mb() -> float:
	var f := FileAccess.open("/proc/self/status", FileAccess.READ)
	if f == null:
		return -1.0
	while not f.eof_reached():
		var l := f.get_line()
		if l.begins_with("VmRSS:"):
			return float(l.split(":")[1].strip_edges().split(" ")[0]) / 1024.0
	return -1.0


func _cuadro() -> void:
	var ahora_us := Time.get_ticks_usec()
	var dt := ahora_us - _cuadro_us
	_cuadro_us = ahora_us
	_peor_us = maxi(_peor_us, dt)
	if dt > 50000:
		_lentos += 1
	var sim: Sim = main.get("sim")
	if sim == null or main.get("_cargando") or sim == _vieja:
		return # (reiniciar tarda un cuadro: hasta que no hay partida nueva, se espera)
	var ahora := Time.get_ticks_msec()
	var min_real := (ahora - _t0) / 60000.0
	_camara(dt / 1000000.0, sim)
	var evento := ""
	if sim.game_over:
		evento = "fin de la partida %d (gana el equipo %d en el minuto %.1f)" % [_partidas, sim.winner_team, sim.tick * sim.tick_ms / 60000.0]
		_partidas += 1
		var a: Dictionary = (main.get("_args") as Dictionary).duplicate(true)
		a.erase("cargar")
		a["seed"] = str(_rng.randi() % 100000)
		_linea(sim, min_real, evento)
		_vieja = sim
		main.call("_start", a)
		return
	if not _guardado and min_real >= float(args.get("guardar_min", "60")):
		_guardado = true
		var ruta: String = main.call("guardar_partida", "partida")
		var hash_antes := sim.state_hash()
		var tick_antes := sim.tick
		_linea(sim, min_real, "guardado en el tick %d: %s" % [tick_antes, ruta])
		var a: Dictionary = (main.get("_args") as Dictionary).duplicate(true)
		a["cargar"] = ruta
		_vieja = sim
		main.call("_start", a)
		await process_frame
		while main.get("_cargando") or main.get("sim") == null or main.get("sim") == _vieja:
			await process_frame
		var s2: Sim = main.get("sim")
		_linea(s2, (Time.get_ticks_msec() - _t0) / 60000.0, "cargado: tick %d/%d hash %s" % [s2.tick, tick_antes, "igual" if s2.state_hash() == hash_antes else "DISTINTO"])
		print("SOAK: guardar y cargar en el minuto %.1f · hash %s" % [min_real, "igual" if s2.state_hash() == hash_antes else "DISTINTO"])
		return
	if ahora >= _prox:
		_prox = ahora + int(float(args.get("muestra_s", "60")) * 1000.0)
		_linea(sim, min_real, evento)
	if min_real >= float(args.get("minutos", "120")):
		print("SOAK: fin a los %.1f minutos · %d partidas" % [min_real, _partidas])
		_csv.close()
		quit(0)


func _linea(sim: Sim, min_real: float, evento: String) -> void:
	var fr := Engine.get_frames_drawn() - _frames0
	_frames0 = Engine.get_frames_drawn()
	var seg := float(args.get("muestra_s", "60"))
	var view: Node = main.get("view")
	var vis: int = (view.get("visuals") as Dictionary).size() if view != null else 0
	var cols := [
		"%.2f" % min_real, "%.2f" % (sim.tick * sim.tick_ms / 60000.0), _partidas, "%.1f" % (fr / seg), "%.0f" % (_peor_us / 1000.0), _lentos,
		"%.0f" % _rss_mb(), "%.0f" % (OS.get_static_memory_usage() / 1048576.0),
		int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"%.0f" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
		"%.0f" % (Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0),
		"%.0f" % (Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0),
		sim.entities.size(), sim.actives.size(), vis, AldeanoAnimado.n_propios, '"%s"' % evento,
	]
	_csv.store_line(",".join(cols.map(func(c: Variant) -> String: return str(c))))
	_csv.flush()
	print("SOAK %s" % ", ".join(cols.map(func(c: Variant) -> String: return str(c))))
	_peor_us = 0
	_lentos = 0


## Cada cam_s segundos, la cámara mira a la gente de un jugador al azar (donde hay más).
func _camara(dt: float, sim: Sim) -> void:
	_cam_t -= dt
	if _cam_t > 0.0:
		return
	_cam_t = float(args.get("cam_s", "20"))
	var units: Array = sim.actives.filter(func(e: SimEntity) -> bool: return e.is_unit() and e.inside < 0)
	if units.is_empty():
		return
	var e: SimEntity = units[_rng.randi() % units.size()]
	var cam: Node = main.get("cam")
	if cam != null:
		cam.call("look_at_point", Vector3(e.x / 1000.0, 0, e.y / 1000.0))

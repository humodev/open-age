extends SceneTree
## --- rendimiento 70 --- Cuadros por segundo en una partida guardada (proceso/70-rendimiento-y-red):
## carga la partida (la de tools/partida_tardia.gd, un 4 contra 4 en el minuto 40), pone la cámara
## donde hay más gente (zoom inicial) y mide `--rondas` tramos de 4 s de juego, sin sincronización
## vertical ni tope. Los argumentos que no son de esta herramienta pasan a main.gd (por ejemplo
## --graficos=bajo o --lod_personas=0).
##
##   godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/tardia_4v4.json --mute [--rondas=5] [--zoom=24] [--captura=ruta.png]

var args := {}
var main: Node


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Graficos.sin_tope = true
	Opciones.solo_lectura = true # no se tocan las opciones del jugador
	Controller.saltear_con_hilo = args.get("control_saltea", "0") == "1" # --- proceso/98 (segunda parte) --- el control de antes
	SimHilo.medir_real = true # --- proceso/98 --- la simulación entre cuadros sin la red de las pruebas
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_medir.call_deferred()


func _medir() -> void:
	while main.get("sim") == null or main.get("_cargando") or main.get("view") == null:
		await process_frame
	for i in 30:
		await process_frame
	var sim: Sim = main.sim
	main.cam.edge_pan = false
	if args.has("sin_script"): # para medir: --sin_script=minimap apaga los nodos con ese script
		for n in main.hud.find_children("*", "", true, false):
			var sc: Script = n.get_script()
			if sc != null and sc.resource_path.contains(str(args["sin_script"])) and n is CanvasItem:
				n.process_mode = Node.PROCESS_MODE_DISABLED
				(n as CanvasItem).visible = false
				print("apagado: ", n.name)
	if args.has("sin"): # para medir: --sin=hud apaga la interfaz (proceso y dibujo)
		var n: Node = main.get(str(args["sin"]))
		if n != null:
			var p := n.get_parent() if n.get_parent() is CanvasLayer else n
			p.process_mode = Node.PROCESS_MODE_DISABLED
			if p is CanvasLayer:
				(p as CanvasLayer).visible = false
			elif p is CanvasItem:
				(p as CanvasItem).visible = false
	# --- simulación en hilo (proceso/79) --- --por_script: el _process y el _draw de cada nodo de
	# la interfaz, medidos aparte (se los llama desde acá con reloj; el orden del cuadro cambia).
	var por_script := {} # ruta del script -> µs
	var medidos: Array[Node] = []
	if args.has("por_script"):
		for n in main.find_children("*", "", true, false):
			var sc: Script = n.get_script()
			if sc == null or sc.resource_path == "" or n == main.view or not n.has_method("_process") or not n.is_processing(): # (no el lanzador de la simulación: proceso/79)
				continue
			n.set_process(false)
			medidos.append(n)
	SimHilo.quieta("herramienta") # --- proceso/98 --- (con la simulación entre cuadros, el hilo puede estar corriendo)
	# Donde hay más gente: la celda de 24 casillas con más unidades fuera de los edificios.
	var celdas := {}
	for e: SimEntity in sim.actives:
		if e.is_unit() and e.inside < 0:
			var k := Vector2i(e.x / 24000, e.y / 24000)
			celdas[k] = celdas.get(k, 0) + 1
	var mejor := Vector2i.ZERO
	for k: Vector2i in celdas:
		if celdas[k] > celdas.get(mejor, 0):
			mejor = k
	var foco := Vector3(mejor.x * 24 + 12, 0, mejor.y * 24 + 12)
	var zoom := float(args.get("zoom", "28"))
	var fps: Array[float] = []
	var lineas: Array[String] = []
	for ronda in int(args.get("rondas", "5")) + 1:
		main.cam.look_at_point(foco)
		main.cam.zoom = zoom
		main.cam.set("_zoom_target", zoom)
		var f0 := Engine.get_frames_drawn()
		var t0 := Time.get_ticks_usec()
		main.view.render_us = 0
		main.view.us_unidades = 0
		main.view.us_edificios = 0
		main.view.us_anim = 0
		AldeanoAnimado.us_actualizar = 0
		AldeanoAnimado.us_coros = 0
		main.sim_us = 0
		main.set("espera_us", 0) # (set/get: la herramienta mide también el código de antes)
		main.set("publicar_us", 0)
		main.set("inst_us", 0) # --- proceso/98 ---
		SimHilo.barreras.clear()
		SimHilo.barreras_us = 0
		SimHilo.us_a_la_par = 0
		SimHilo.us_quieta = 0
		SimHilo.salteos = 0
		main.set("_cuadros_corriendo", 0)
		main.view.set("us_pub", [0, 0, 0, 0])
		por_script.clear()
		var cpu_r := 0.0
		var dc := 0.0
		var proc := 0.0
		var prim := 0.0
		var peor := 0
		var tc := Time.get_ticks_usec()
		var cpu0 := _cpu_s("/proc/self/stat")
		var cpu0_main := _cpu_s("/proc/self/task/%d/stat" % OS.get_process_id())
		var until: int = sim.tick + int(4000.0 / sim.tick_ms)
		while sim.tick < until:
			await process_frame
			for n in medidos:
				if is_instance_valid(n) and n.is_inside_tree() and n.can_process():
					var tn := Time.get_ticks_usec()
					n._process(root.get_process_delta_time())
					var k: String = n.get_script().resource_path.get_file()
					por_script[k] = int(por_script.get(k, 0)) + Time.get_ticks_usec() - tn
			var ahora := Time.get_ticks_usec()
			peor = maxi(peor, ahora - tc)
			tc = ahora
			cpu_r += RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) + RenderingServer.get_frame_setup_time_cpu()
			dc += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			proc += Performance.get_monitor(Performance.TIME_PROCESS) # --- proceso 79 --- todo el _process del cuadro
			prim += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		var fr := Engine.get_frames_drawn() - f0
		var secs := (Time.get_ticks_usec() - t0) / 1000000.0
		if ronda == 0:
			continue # la primera calienta (sombras, mallas que se arman)
		fps.append(fr / secs)
		var gpu := RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
		lineas.append("ronda %d: %.1f fps · cuadro %.2f ms (peor %.0f) · vista %.2f · simulación %.2f · render CPU %.2f · GPU %.2f ms · %d llamadas · %.0f mil triángulos" % [
			ronda, fr / secs, secs * 1000.0 / fr, peor / 1000.0, main.view.render_us / 1000.0 / fr, main.sim_us / 1000.0 / fr, cpu_r / fr, gpu, roundi(dc / fr), prim / fr / 1000.0])
		print(lineas[-1])
		var cpu1 := _cpu_s("/proc/self/stat")
		if cpu1 >= 0.0: # --- proceso 79 --- núcleos usados (Linux): todo el proceso y el hilo principal
			print("    CPU: %.2f núcleos en total · hilo principal %.2f" % [(cpu1 - cpu0) / secs, (_cpu_s("/proc/self/task/%d/stat" % OS.get_process_id()) - cpu0_main) / secs])
		print("    velocidad lograda: ×%.2f (4 s de juego en %.2f s de reloj; pedida ×%s)" % [4.0 / secs, secs, str(main.get("speed"))]) # --- proceso 79 ---
		if not por_script.is_empty():
			var filas: Array = []
			for k: String in por_script:
				filas.append([por_script[k], k])
			filas.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
			var txt: Array[String] = []
			for f in filas.slice(0, 12):
				txt.append("%s %.2f" % [f[1], f[0] / 1000.0 / fr])
			print("    interfaz (_process, ms por cuadro): ", " · ".join(txt))
			por_script.clear()
		print("    hilo: espera %.2f ms · publicar %.2f ms · proceso del árbol %.2f ms por cuadro (proceso/79)" % [int(main.get("espera_us") if main.get("espera_us") != null else 0) / 1000.0 / fr, int(main.get("publicar_us") if main.get("publicar_us") != null else 0) / 1000.0 / fr, proc * 1000.0 / fr])
		# --- proceso/98 --- la instantánea y quién hizo esperar al hilo fuera del lanzador
		var bs: Array[String] = []
		for k: String in SimHilo.barreras:
			bs.append("%s %.2f" % [k, int(SimHilo.barreras[k]) / float(fr)])
		print("    instantánea %.2f ms por cuadro · barreras %.2f ms por cuadro (veces por cuadro: %s)" % [int(main.get("inst_us") if main.get("inst_us") != null else 0) / 1000.0 / fr, SimHilo.barreras_us / 1000.0 / fr, " · ".join(bs) if not bs.is_empty() else "ninguna"])
		print("    hilo principal mientras corre la simulación %.2f ms · con la simulación quieta %.2f ms por cuadro · cuadros con el hilo corriendo %d %% · _process salteados %.1f por cuadro" % [SimHilo.us_a_la_par / 1000.0 / fr, SimHilo.us_quieta / 1000.0 / fr, int(main.get("_cuadros_corriendo") if main.get("_cuadros_corriendo") != null else 0) * 100 / fr, SimHilo.salteos / float(fr)])
		var up: Array = main.view.get("us_pub") if main.view.get("us_pub") != null else [0, 0, 0, 0]
		print("    publicar: unidades %.2f · edificios %.2f · recursos %.2f · nuevas %.2f ms por cuadro" % [up[0] / 1000.0 / fr, up[1] / 1000.0 / fr, up[2] / 1000.0 / fr, up[3] / 1000.0 / fr])
		print("    vista: unidades %.2f ms (animación %.2f, actualizar %.2f, coros %.2f) · edificios %.2f ms por cuadro" % [main.view.us_unidades / 1000.0 / fr, main.view.us_anim / 1000.0 / fr, AldeanoAnimado.us_actualizar / 1000.0 / fr, AldeanoAnimado.us_coros / 1000.0 / fr, main.view.us_edificios / 1000.0 / fr])
	SimHilo.quieta("herramienta") # --- proceso/98 ---
	if args.has("latencia"): # --- proceso/98 (segunda parte) ---
		await _latencia(int(args["latencia"]), foco)
	SimHilo.quieta("herramienta")
	var vis := 0
	var cam := root.get_viewport().get_camera_3d()
	for v in main.view.visuals.values():
		if v["kind"] == "unit" and (v["node"] as Node3D).visible and cam.is_position_in_frustum((v["node"] as Node3D).position):
			vis += 1
	if args.has("captura"):
		await process_frame
		root.get_texture().get_image().save_png(str(args["captura"]))
	fps.sort()
	print("niebla: %s · local %d" % [main.view.fog_on, main.view.local])
	print("FPS_PARTIDA minuto %.1f · %d unidades activas · %d en pantalla · graficos %s · lod %s · mediana %.1f · min %.1f · max %.1f" % [
		sim.tick * sim.tick_ms / 60000.0, sim.actives.filter(func(e: SimEntity) -> bool: return e.is_unit()).size(), vis,
		Graficos.preset_actual(), str(AldeanoAnimado.lod_cfg().get("activo", false)), fps[fps.size() / 2], fps[0], fps[-1]])
	quit(0)


## --- proceso 79 --- Segundos de CPU (usuario + sistema) de /proc/.../stat; -1 si no hay /proc.
func _cpu_s(ruta: String) -> float:
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return -1.0
	var t := f.get_line()
	var campos := t.substr(t.rfind(")") + 2).split(" ")
	if campos.size() < 13:
		return -1.0
	return (float(campos[11]) + float(campos[12])) / 100.0 # utime y stime, en tics de 1/100 s


## --- proceso/98 (segunda parte) --- La latencia de la entrada en la partida tardía:
## 1. el fantasma de la obra siguiendo al mouse, que se mueve media casilla por cuadro: en qué parte
##    de los cuadros queda sobre la casilla que está bajo el mouse en ese cuadro (al día);
## 2. lo mismo con lo que hay bajo el mouse (`view.hovered`) sobre una figura propia;
## 3. del clic derecho (una orden de mover, por la entrada de verdad) a la marca en el suelo, en ms.
func _latencia(n: int, foco: Vector3) -> void:
	var ctrl: Controller = main.ctrl
	var sim: Sim = main.sim
	var cam: RtsCamera = main.cam
	SimHilo.quieta("herramienta")
	ctrl.enabled = true # (la partida tardía es de IA contra IA: el control viene apagado)
	cam.look_at_point(foco)
	await process_frame
	# 1. El fantasma.
	ctrl.mode = "place"
	ctrl.place_type = "casa" if sim.dp(main.local).edificios.has("casa") else sim.dp(main.local).edificios.keys()[0]
	ctrl._ghost.visible = true
	var tam: Array = sim.dp(main.local).edificios[ctrl.place_type]["tam"]
	var al_dia := 0
	var cuadros := 0
	for k in n:
		var w := foco + Vector3(-12.0 + fmod(k * 0.5, 24.0), 0, 2.0)
		var p := cam.cam.unproject_position(Vector3(w.x, WorldView.height_at(w.x, w.z), w.z))
		ctrl.mouse_override = p
		await process_frame
		var g := cam.ground_at(p)
		var esperado := Vector2i(int(floor(g.x - tam[0] / 2.0 + 0.5)), int(floor(g.z - tam[1] / 2.0 + 0.5)))
		cuadros += 1
		if ctrl._ghost.get_meta("tile", Vector2i(-1, -1)) == esperado:
			al_dia += 1
	SimHilo.quieta("herramienta")
	ctrl.cancel_mode()
	print("LATENCIA fantasma: al día en %d de %d cuadros (%.0f %%)" % [al_dia, cuadros, 100.0 * al_dia / maxi(1, cuadros)])
	# 2. Lo que hay bajo el mouse: una figura que se ve.
	var id := -1
	for v: Dictionary in main.view._unidades:
		if v.has("e") and not v.has("afuera") and (v["node"] as Node3D).visible and cam.cam.is_position_in_frustum((v["node"] as Node3D).position):
			id = (v["e"] as SimEntity).id
			break
	if id >= 0:
		al_dia = 0
		cuadros = 0
		for k in n:
			var v: Dictionary = main.view.visuals.get(id, {})
			if v.is_empty():
				break
			var sobre := k % 2 == 0
			var wp: Vector3 = (v["node"] as Node3D).position + Vector3(0, 0.45, 0)
			var p := cam.cam.unproject_position(wp) if sobre else cam.cam.unproject_position(wp + Vector3(6, 0, 6))
			ctrl.mouse_override = p
			await process_frame
			cuadros += 1
			if (main.view.hovered == id) == sobre:
				al_dia += 1
		ctrl.mouse_override = Vector2(-1, -1)
		print("LATENCIA bajo el mouse: al día en %d de %d cuadros (%.0f %%)" % [al_dia, cuadros, 100.0 * al_dia / maxi(1, cuadros)])
	# 3. Clic derecho: orden de mover a las tropas propias cercanas, por la entrada.
	SimHilo.quieta("herramienta")
	var mios: Array[int] = []
	for e: SimEntity in sim.actives:
		if e.owner == main.local and e.is_unit() and e.is_military() and e.inside < 0:
			mios.append(e.id)
			if mios.size() >= 20:
				break
	ctrl.mouse_override = Vector2(-1, -1)
	ctrl.select_ids(mios)
	var ms: Array[float] = []
	var cuadros_clic: Array[int] = []
	for k in mini(n, 40):
		var w := foco + Vector3(-4.0 + (k % 8), 0, -3.0 + (k % 5))
		var p := cam.cam.unproject_position(Vector3(w.x, WorldView.height_at(w.x, w.z), w.z))
		var fx: Array = main.view.get("_fx")
		var antes := fx.filter(func(f: Dictionary) -> bool: return f["kind"] == "marker").size()
		for apretado in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_RIGHT
			ev.pressed = apretado
			ev.position = p
			ev.global_position = p
			Input.parse_input_event(ev)
		var t0 := Time.get_ticks_usec()
		var f0 := Engine.get_frames_drawn()
		while Engine.get_frames_drawn() - f0 < 30:
			await process_frame
			fx = main.view.get("_fx")
			if fx.filter(func(f: Dictionary) -> bool: return f["kind"] == "marker").size() > antes:
				break
		ms.append((Time.get_ticks_usec() - t0) / 1000.0)
		cuadros_clic.append(Engine.get_frames_drawn() - f0)
		for j in (k % 3) + 2:
			await process_frame
	ms.sort()
	var suma := 0.0
	for x in ms:
		suma += x
	print("LATENCIA clic derecho a la marca: mediana %.1f ms · media %.1f · peor %.1f ms · %.1f cuadros de media (%d clics)" % [ms[ms.size() / 2], suma / ms.size(), ms[-1], cuadros_clic.reduce(func(a: int, b: int) -> int: return a + b, 0) / float(cuadros_clic.size()), ms.size()])

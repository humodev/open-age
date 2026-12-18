extends SceneTree
## --- rendimiento 70 --- Cuadros por segundo en una partida guardada (proceso/70-rendimiento-y-red):
## carga la partida (la de tools/partida_tardia.gd, un 4 contra 4 en el minuto 40), pone la cámara
## donde hay más gente (zoom inicial) y mide `--rondas` tramos de 4 s de juego, sin sincronización
## vertical ni tope. Los argumentos que no son de esta herramienta pasan a main.gd (por ejemplo
## --graficos=bajo o --lod_personas=0).
##
##   godot --path . -s tools/fps_partida.gd -- --cargar=user://pruebas/tardia_4v4.json --mute [--rondas=5] [--zoom=24] [--captura=ruta.png]
##
## --- proceso/119 --- --desglose: cuánto cuesta cada parte (sombras, unidades, edificios, árboles,
## pasto, suelo, partículas, luces, posproceso…), apagándola de a una; --partes=a,b limita la lista.
## --minimo=N o --control=4v4|ffa8 (umbral de data/rendimiento.json → control_fps): sale con 1 si la
## mediana queda por debajo (tests/fps_tardio.sh). --sombras_fijas: las sombras de antes (sin zoom).

var args := {}
var main: Node


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	# --- proceso/119 --- sin la partida guardada no hay nada que medir (tests/fps_tardio.sh la arma)
	if args.has("cargar") and not FileAccess.file_exists(str(args["cargar"])):
		print("FPS_PARTIDA: falta la partida %s (tools/partida_tardia.gd la arma)" % args["cargar"])
		quit(2)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Graficos.sin_tope = true
	Opciones.solo_lectura = true # no se tocan las opciones del jugador
	Controller.saltear_con_hilo = args.get("control_saltea", "0") == "1" # --- proceso/98 (segunda parte) --- el control de antes
	Graficos.por_zoom_on = not args.has("sombras_fijas") # --- proceso/119 ---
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
	_inventario() # --- proceso/119 --- qué hay en el cuadro (pasadas, piel, multimesh, partículas, luces)
	if args.has("desglose"): # --- proceso/119 --- cuánto cuesta cada parte (apagándola de a una)
		await _desglose(foco, zoom)
	fps.sort()
	print("niebla: %s · local %d" % [main.view.fog_on, main.view.local])
	print("FPS_PARTIDA minuto %.1f · %d unidades activas · %d en pantalla · graficos %s · lod %s · mediana %.1f · min %.1f · max %.1f" % [
		sim.tick * sim.tick_ms / 60000.0, sim.actives.filter(func(e: SimEntity) -> bool: return e.is_unit()).size(), vis,
		Graficos.preset_actual(), str(AldeanoAnimado.lod_cfg().get("activo", false)), fps[fps.size() / 2], fps[0], fps[-1]])
	# --- proceso/119 --- modo de control: --minimo=N falla (código 1) si la mediana queda bajo N fps;
	# --control=4v4|ffa8 toma N de data/rendimiento.json → control_fps.<partida>.<preset>.
	if args.has("control") and not args.has("minimo"):
		var cf: Dictionary = SimHilo.cfg().get("control_fps", {}).get(str(args["control"]), {})
		if cf.has(Graficos.preset_actual()):
			args["minimo"] = str(cf[Graficos.preset_actual()])
	if args.has("minimo"):
		var minimo := float(args["minimo"])
		var ok := fps[fps.size() / 2] >= minimo
		print("FPS_CONTROL %s · mediana %.1f · mínimo %.1f" % ["OK" if ok else "FALLA", fps[fps.size() / 2], minimo])
		quit(0 if ok else 1)
		return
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


# --- proceso/119 --- Presupuesto de la vista tardía -------------------------------------------

## Mide `seg` segundos de reloj: fps, cuadro, GPU y CPU del motor (promedios por cuadro).
func _tramo(seg: float) -> Dictionary:
	var vp := root.get_viewport_rid()
	var f0 := Engine.get_frames_drawn()
	var t0 := Time.get_ticks_usec()
	var gpu := 0.0
	var cpu := 0.0
	var vista := 0.0
	var n := 0
	var r0: int = main.view.render_us
	_fases = [0, 0, 0]
	_t_fase = [0, 0, 0]
	main.view.us_partes = [0, 0, 0, 0, 0, 0]
	var u0: int = main.view.us_unidades
	RenderingServer.frame_pre_draw.connect(_pre)
	RenderingServer.frame_post_draw.connect(_post)
	process_frame.connect(_pf)
	while Time.get_ticks_usec() - t0 < int(seg * 1000000.0):
		await process_frame
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
		cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
		n += 1
	RenderingServer.frame_pre_draw.disconnect(_pre)
	RenderingServer.frame_post_draw.disconnect(_post)
	process_frame.disconnect(_pf)
	var fr := maxi(1, Engine.get_frames_drawn() - f0)
	var secs := (Time.get_ticks_usec() - t0) / 1000000.0
	var up: Array = main.view.us_partes
	print("    vista: unidades %.2f ms por cuadro" % [(main.view.us_unidades - u0) / 1000.0 / fr])
	print("    vista (ms por cuadro): antes de las unidades %.2f (coros %.2f) · fx %.2f · pulido y focos %.2f · efectos %.2f · preparar %.2f" % [up[0] / 1000.0 / fr, up[1] / 1000.0 / fr, up[2] / 1000.0 / fr, up[3] / 1000.0 / fr, up[4] / 1000.0 / fr, up[5] / 1000.0 / fr])
	print("    fases del hilo principal (ms por cuadro): procesos y diferidas %.2f · dibujo del motor %.2f · entrada, física y espera %.2f" % [_fases[0] / 1000.0 / fr, _fases[1] / 1000.0 / fr, _fases[2] / 1000.0 / fr])
	var tri_v := RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
	var tri_s := RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
	return {"tri_v": tri_v, "tri_s": tri_s, "fps": fr / secs, "ms": secs * 1000.0 / fr, "gpu": gpu / maxi(1, n), "cpu": cpu / maxi(1, n), "vista": (main.view.render_us - r0) / 1000.0 / fr,
		"llamadas": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "tri": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)}


## Lo que hay en el cuadro: por pasada (vista y sombras), las figuras con piel, las MultiMesh, las
## partículas, las luces y lo transparente, contando solo lo visible dentro de la cámara.
func _inventario() -> void:
	var vp := root.get_viewport_rid()
	print("    ventana %s · 3D al %d %% · sombras %s" % [str(root.get_viewport().get_visible_rect().size), roundi(root.get_viewport().scaling_3d_scale * 100.0), str(Graficos.nivel("sombras").get("nombre", ""))])
	for tipo: Array in [[RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, "vista"], [RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, "sombras"]]:
		print("    pasada %s: %d objetos · %d llamadas · %.0f mil triángulos" % [tipo[1],
			RenderingServer.viewport_get_render_info(vp, tipo[0], RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME),
			RenderingServer.viewport_get_render_info(vp, tipo[0], RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),
			RenderingServer.viewport_get_render_info(vp, tipo[0], RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000.0])
	var cam := root.get_viewport().get_camera_3d()
	var c := {"piel": 0, "piel_sombra": 0, "mallas": 0, "mallas_sombra": 0, "overlay": 0, "mm": 0, "mm_inst": 0, "part": 0, "part_emiten": 0, "luces": 0, "transp": 0}
	for n: Node in main.view.find_children("*", "", true, false):
		if not (n is Node3D) or not (n as Node3D).is_visible_in_tree():
			continue
		if n is Light3D:
			c["luces"] += 1
			continue
		if not (n is GeometryInstance3D):
			continue
		var g := n as GeometryInstance3D
		var aabb := g.get_aabb()
		var dentro := cam == null or cam.is_position_in_frustum(g.global_transform * aabb.get_center()) or aabb.size.length() > 30.0
		if not dentro:
			continue
		if g is GPUParticles3D:
			c["part"] += 1
			if (g as GPUParticles3D).emitting:
				c["part_emiten"] += 1
		elif g is MultiMeshInstance3D:
			var mm := (g as MultiMeshInstance3D).multimesh
			if mm != null:
				c["mm"] += 1
				c["mm_inst"] += mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		elif g is MeshInstance3D:
			var mi := g as MeshInstance3D
			var piel := mi.skin != null or (mi.skeleton != NodePath() and mi.get_node_or_null(mi.skeleton) is Skeleton3D)
			c["piel" if piel else "mallas"] += 1
			if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				c["piel_sombra" if piel else "mallas_sombra"] += 1
		if g.material_overlay != null:
			c["overlay"] += 1
		if g.transparency > 0.0 or (g.material_override is BaseMaterial3D and (g.material_override as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED):
			c["transp"] += 1
	print("    en cámara: %d mallas con piel (%d con sombra) · %d mallas sin piel (%d con sombra) · %d con capa encima · %d MultiMesh (%d instancias) · %d partículas (%d emiten) · %d luces · %d transparentes" % [
		c["piel"], c["piel_sombra"], c["mallas"], c["mallas_sombra"], c["overlay"], c["mm"], c["mm_inst"], c["part"], c["part_emiten"], c["luces"], c["transp"]])


## Las geometrías de una parte del mundo (para apagarla en el desglose).
func _parte(nombre: String) -> Array:
	var out: Array = []
	var v: WorldView = main.view
	match nombre:
		"unidades", "edificios", "recursos":
			var k := {"unidades": "unit", "edificios": "building", "recursos": "rock"}[nombre] as String
			for vv: Dictionary in v.visuals.values():
				if vv.get("kind", "") == k and is_instance_valid(vv["node"]):
					out.append(vv["node"])
		"multimesh_suelo": # árboles, matorrales, pasto, grano y peñascos (MultiMesh sueltas en la vista)
			for n in v.get_children():
				if n is MultiMeshInstance3D:
					out.append(n)
		_:
			if nombre.begins_with("mm:"): # una clase de MultiMesh suelta (por su material)
				for n in v.get_children():
					if n is MultiMeshInstance3D and _clase_mm(n) == nombre.substr(3):
						out.append(n)
		"terreno":
			for n in v.get_children():
				if n is MeshInstance3D and (n as MeshInstance3D).material_override == v.ground_mat:
					out.append(n)
		"particulas":
			for n in v.find_children("*", "GPUParticles3D", true, false):
				out.append(n)
		"luces":
			for n in v.find_children("*", "OmniLight3D", true, false):
				out.append(n)
	return out


func _desglose(foco: Vector3, zoom: float) -> void:
	main.cam.look_at_point(foco)
	main.cam.zoom = zoom
	main.cam.set("_zoom_target", zoom)
	var seg := float(args.get("seg", "4"))
	await _tramo(1.0)
	var base: Dictionary = await _tramo(seg)
	print("DESGLOSE base: %.1f fps · %.2f ms · GPU %.2f · CPU motor %.2f · vista %.2f ms · %d llamadas · triángulos vista %d mil, sombras %d mil" % [base["fps"], base["ms"], base["gpu"], base["cpu"], base["vista"], base["llamadas"], base["tri_v"] / 1000, base["tri_s"] / 1000])
	var sun: DirectionalLight3D = main.get("_sun")
	var env: Environment = main.get("_env")
	var partes: Array = ["sombras", "unidades", "edificios", "recursos", "multimesh_suelo", "terreno", "particulas", "luces", "posproceso", "ssao", "glow", "sombra_personas", "sombra_edificios"]
	if args.has("partes"): # --partes=sombras,ssao: solo esas
		partes.assign(str(args["partes"]).split(","))
	var clases := {}
	for n in main.view.get_children():
		if n is MultiMeshInstance3D:
			var k := _clase_mm(n)
			clases[k] = int(clases.get(k, 0)) + (n as MultiMeshInstance3D).multimesh.instance_count
	print("    MultiMesh sueltas por clase: ", clases)
	if not args.has("partes"):
		for k: String in clases:
			partes.append("mm:" + k)
	for parte: String in partes:
		var deshacer: Callable
		match parte:
			"sombras":
				sun.shadow_enabled = false
				deshacer = func() -> void: sun.shadow_enabled = true
			"posproceso":
				var a := [env.ssao_enabled, env.glow_enabled, env.ssil_enabled]
				env.ssao_enabled = false
				env.glow_enabled = false
				env.ssil_enabled = false
				deshacer = func() -> void:
					env.ssao_enabled = a[0]
					env.glow_enabled = a[1]
					env.ssil_enabled = a[2]
			"ssao", "glow":
				var prop := "ssao_enabled" if parte == "ssao" else "glow_enabled"
				var a0: bool = env.get(prop)
				env.set(prop, false)
				deshacer = func() -> void: env.set(prop, a0)
			"sombra_personas", "sombra_edificios": # sin sombra (siguen a la vista)
				var gs: Array = []
				for n: Node in _parte("unidades" if parte == "sombra_personas" else "edificios"):
					for g in (n as Node).find_children("*", "GeometryInstance3D", true, false):
						if (g as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
							gs.append([g, (g as GeometryInstance3D).cast_shadow])
							(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				deshacer = func() -> void:
					for x: Array in gs:
						if is_instance_valid(x[0]):
							(x[0] as GeometryInstance3D).cast_shadow = x[1]
			"luces":
				var ls: Array = []
				for n: Node in _parte("luces"):
					ls.append([n, (n as Light3D).light_cull_mask])
					(n as Light3D).light_cull_mask = 0
				deshacer = func() -> void:
					for x: Array in ls:
						if is_instance_valid(x[0]):
							(x[0] as Light3D).light_cull_mask = x[1]
			_:
				# Por capas y no por `visible` (la vista prende y apaga las figuras en cada tick): todo
				# lo de la parte pasa a la capa 20, que no ve la cámara ni hace sombra.
				const CAPA := 1 << 19
				var antes: Array = []
				for n: Node in _parte(parte):
					var gs: Array = n.find_children("*", "VisualInstance3D", true, false)
					if n is VisualInstance3D:
						gs.append(n)
					for g: VisualInstance3D in gs:
						antes.append([g, g.layers])
						g.layers = CAPA
				var cm: int = main.cam.cam.cull_mask
				var sm: int = sun.shadow_caster_mask
				main.cam.cam.cull_mask = cm & ~CAPA
				sun.shadow_caster_mask = sm & ~CAPA
				deshacer = func() -> void:
					main.cam.cam.cull_mask = cm
					sun.shadow_caster_mask = sm
					for x: Array in antes:
						if is_instance_valid(x[0]):
							(x[0] as VisualInstance3D).layers = x[1]
		await _tramo(0.6)
		var r: Dictionary = await _tramo(seg)
		deshacer.call()
		print("DESGLOSE sin %s: %.1f fps · %.2f ms (%+.2f) · GPU %.2f (%+.2f) · CPU motor %.2f (%+.2f) · %d llamadas (%+d) · triángulos vista %+d mil, sombras %+d mil" % [parte, r["fps"], r["ms"], r["ms"] - base["ms"], r["gpu"], r["gpu"] - base["gpu"], r["cpu"], r["cpu"] - base["cpu"], r["llamadas"], int(r["llamadas"]) - int(base["llamadas"]), (int(r["tri_v"]) - int(base["tri_v"])) / 1000, (int(r["tri_s"]) - int(base["tri_s"])) / 1000])


## La clase de una MultiMesh suelta de la vista: el sombreador de su material (o el de su malla).
func _clase_mm(n: MultiMeshInstance3D) -> String:
	var m: Material = n.material_override
	if m == null and n.multimesh != null and n.multimesh.mesh != null and n.multimesh.mesh.get_surface_count() > 0:
		m = n.multimesh.mesh.surface_get_material(0)
	if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
		return (m as ShaderMaterial).shader.resource_path.get_file().get_basename()
	return m.get_class() if m != null else "sin_material"


# Fases del cuadro en el hilo principal: de process_frame (empiezan los procesos) a frame_pre_draw
# (empieza el dibujo del motor), de ahí a frame_post_draw, y de ahí al process_frame siguiente.
var _fases := [0, 0, 0]
var _t_fase := [0, 0, 0]


func _pf() -> void:
	var t := Time.get_ticks_usec()
	if _t_fase[2] > 0:
		_fases[2] += t - _t_fase[2]
	_t_fase[0] = t


func _pre() -> void:
	var t := Time.get_ticks_usec()
	if _t_fase[0] > 0:
		_fases[0] += t - _t_fase[0]
	_t_fase[1] = t


func _post() -> void:
	var t := Time.get_ticks_usec()
	if _t_fase[1] > 0:
		_fases[1] += t - _t_fase[1]
	_t_fase[2] = t

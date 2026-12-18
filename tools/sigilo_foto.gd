extends SceneTree
## --- proceso/120 (M3) --- Toma del sigilo: los aldeanos guaraníes del jugador mandados a talar el
## árbol más cercano (junto al monte quedan ocultos) y una toma de cerca. --velo=0 deja la figura
## como antes de la etapa (solo translúcida al 45 %), para comparar. Solo mira: la partida no se guarda.
##   godot --path . -s tools/sigilo_foto.gd -- --civ=guaranies --terreno=llano --nofog --mute \
##       [--velo=0] [--zoom=6] [--dir=DIR] [--nombre=sigilo]

var main: Node
var args := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Opciones.solo_lectura = true
	if args.get("velo", "1") == "0":
		var sg: Dictionary = Overlay.mundo().get("sigilo", {})
		sg["alfa_pct"] = 0
		sg["transparencia_pct"] = 45
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	while main.get("sim") == null or main.sim.tick < 10:
		await process_frame
	main.cam.edge_pan = false
	var sim: Sim = main.sim
	sim.ais = []
	var al: Array[SimEntity] = []
	for e in sim.entities:
		if e.alive and e.owner == 0 and e.is_unit() and e.def.has("tasa"):
			al.append(e)
	var base: Vector2 = Vector2(al[0].x, al[0].y) if not al.is_empty() else Vector2.ZERO
	var arbol: SimEntity = null
	var mejor := INF
	for e in sim.entities:
		if e.alive and e.is_resource() and e.res_kind == "madera":
			var d := Vector2(e.x, e.y).distance_squared_to(base)
			if d < mejor:
				mejor = d
				arbol = e
	if arbol == null:
		print("SIGILO: no hay árboles")
		quit(1)
		return
	var ids := []
	for i in mini(6, al.size()):
		ids.append(al[i].id)
	sim.push_command({"t": "target", "player": 0, "ids": ids, "target": arbol.id})
	var until: int = sim.tick + int(float(args.get("esperar", "25")) * 1000.0 / sim.tick_ms)
	while sim.tick < until:
		await process_frame
	# Espera (hasta --tope s más) a que la mayoría esté junto al árbol, oculta, y mira a los ocultos.
	var ocultos := 0
	var c := Vector2.ZERO
	var tope: int = sim.tick + int(float(args.get("tope", "40")) * 1000.0 / sim.tick_ms)
	while true:
		ocultos = 0
		c = Vector2.ZERO
		for i in ids.size():
			var u: SimEntity = sim.by_id.get(ids[i])
			if u != null and sim.mods.is_hidden_now(u):
				ocultos += 1
				c += Vector2(u.x, u.y) / 1000.0
		if ocultos * 2 > ids.size() or sim.tick >= tope:
			break
		await process_frame
	if ocultos == 0:
		c = Vector2(arbol.x, arbol.y) / 1000.0
	else:
		c /= float(ocultos)
	main.cam.look_at_point(Vector3(c.x, 0, c.y))
	var z := float(args.get("zoom", "6"))
	main.cam.zoom = z
	main.cam.set("_zoom_target", z)
	await _frames(30)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := int(args.get("ancho", "1600"))
	if img.get_width() > w:
		img.resize(w, img.get_height() * w / img.get_width(), Image.INTERPOLATE_LANCZOS)
	var ruta := "%s/%s.jpg" % [args.get("dir", "screenshots"), args.get("nombre", "sigilo")]
	img.save_jpg(ruta, 0.85)
	print("SIGILO: %d de %d ocultos · captura: %s" % [ocultos, ids.size(), ruta])
	quit()

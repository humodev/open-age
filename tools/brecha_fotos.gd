extends SceneTree
## --- proceso/110 --- Varias tomas de una misma partida en una sola corrida (revisión de la brecha
## con un AAA). Solo mira: mueve la cámara y guarda JPG; no toca la simulación.
##
##   godot --path . -s tools/brecha_fotos.gd -- <args del juego> --dir=DIR --prefijo=P \
##       --esperar=4 --tomas=lejos@base@28,cerca@base@14@40,monte@monte@20 [--sin-hud=1] [--ancho=1280]
##
## Cada toma es nombre@blanco@zoom[@inclinación]. Blancos: base, base1 (capital del jugador 0 o 1),
## demo (cámara de la demo), monte (borde del bosque cercano), agua (agua más cercana a la base),
## borde (borde del mapa más cercano), pelea (donde hay más unidades de dos dueños juntas),
## granja (campo propio más cercano), frente (de la base hacia el centro, 18 casillas: borde de la niebla),
## centro (centro del mapa) o «x;z» en casillas. Los args del juego (--civ, --demo, --edad, --aivai,
## --adelantar, --nofog…) los lee main.gd igual que siempre.

var main: Node
var args := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	DirAccess.make_dir_recursive_absolute(args.get("dir", "screenshots"))
	Opciones.solo_lectura = true
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _game_secs(s: float) -> void:
	var until: int = main.sim.tick + int(s * 1000.0 / main.sim.tick_ms)
	var guard := 0
	while main.sim.tick < until and guard < 4000 + int(s * 120.0): # --- proceso/115 --- esperas largas (minuto 15)
		guard += 1
		await process_frame


func _pos(e: SimEntity) -> Vector2:
	return Vector2(e.x / 1000.0, e.y / 1000.0)


func _capital(p: int) -> Vector2:
	for e: SimEntity in main.sim.actives:
		if e.alive and e.owner == p and e.is_building() and (e.capital or e.type == "centro"):
			return _pos(e)
	if p < main.sim.bases.size():
		return Vector2(main.sim.bases[p])
	return Vector2(main.sim.map.n, main.sim.map.n) * 0.5


func _blanco(b: String) -> Vector2:
	var sim: Sim = main.sim
	var n: int = sim.map.n
	var base := _capital(0)
	match b:
		"base":
			return base
		"base1":
			return _capital(1)
		"tc": # --- proceso/116 --- el centro del jugador 0 (el que produce aldeanos), no la capital
			for e: SimEntity in main.sim.actives:
				if e.alive and e.owner == 0 and e.is_building() and e.type == "centro":
					return _pos(e)
			return base
		"demo":
			return sim.get_meta("demo_cam") if sim.has_meta("demo_cam") else base
		"centro":
			return Vector2(n, n) * 0.5
		"frente":
			return base + (Vector2(n, n) * 0.5 - base).normalized() * 18.0
		"monte":
			return main._borde_del_monte()
		"agua":
			var best := base
			var bd := INF
			for ty in range(0, n, 2):
				for tx in range(0, n, 2):
					if sim.map.is_water(tx, ty):
						var d := Vector2(tx, ty).distance_squared_to(base)
						if d < bd:
							bd = d
							best = Vector2(tx, ty)
			return best
		"borde":
			var cands := [Vector2(base.x, 2), Vector2(base.x, n - 2), Vector2(2, base.y), Vector2(n - 2, base.y)]
			cands.sort_custom(func(a: Vector2, c: Vector2) -> bool: return a.distance_squared_to(base) < c.distance_squared_to(base))
			return cands[0]
		"granja":
			var best := base
			var bd := INF
			var re := RegEx.create_from_string("granja|arrozal|roza|chacra|anden|capuera|yerbal|campo")
			for e: SimEntity in sim.actives:
				if e.alive and e.owner == 0 and e.is_building() and re.search(e.type) != null:
					var d := _pos(e).distance_squared_to(base)
					if d < bd:
						bd = d
						best = _pos(e)
			return best
		"pelea":
			# Celdas de 8 casillas: la que tiene más unidades con al menos dos dueños.
			var celdas := {}
			for e: SimEntity in sim.actives:
				if e.alive and e.is_unit() and e.owner >= 0:
					var k := Vector2i(int(e.x / 8000), int(e.y / 8000))
					if not celdas.has(k):
						celdas[k] = {"n": 0, "duenos": {}, "s": Vector2.ZERO}
					celdas[k]["n"] += 1
					celdas[k]["duenos"][e.owner] = true
					celdas[k]["s"] += _pos(e)
			var best_k = null
			var bn := 0
			for k in celdas:
				var c: Dictionary = celdas[k]
				if c["duenos"].size() >= 2 and c["n"] > bn:
					bn = c["n"]
					best_k = k
			if best_k == null:
				return base
			print("pelea: %d unidades" % bn)
			return celdas[best_k]["s"] / float(bn)
	var p := b.split(";")
	if p.size() == 2:
		return Vector2(float(p[0]), float(p[1]))
	return base


func _shot(name: String) -> void:
	await _frames(int(args.get("cuadros", "20")))
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := int(args.get("ancho", "1600"))
	if img.get_width() > w:
		img.resize(w, int(img.get_height() * float(w) / img.get_width()), Image.INTERPOLATE_LANCZOS)
	var path := "%s/%s%s.jpg" % [args.get("dir", "screenshots"), args.get("prefijo", ""), name]
	img.save_jpg(path, float(args.get("calidad", "0.82")))
	print("captura: ", path)


func _run() -> void:
	while main.get("sim") == null or main.get("_cargando") or main.get("view") == null or main.get("cam") == null:
		await process_frame
	main.cam.edge_pan = false # --- proceso/115 --- el cursor en el borde de la ventana movía la cámara
	await _game_secs(float(args.get("esperar", "3")))
	if args.get("sin-hud", "0") == "1":
		var ui := main.get_node_or_null("UI")
		if ui != null:
			ui.visible = false
	main.cam.edge_pan = false # --- proceso/116 --- el mouse en el borde corría la cámara entre la toma y la foto
	for t in str(args.get("tomas", "lejos@base@28")).split(","):
		var p := t.split("@")
		var at := _blanco(p[1] if p.size() > 1 else "base")
		main.cam.look_at_point(Vector3(at.x, 0, at.y))
		if p.size() > 2:
			main.cam.zoom = float(p[2])
			main.cam.set("_zoom_target", float(p[2]))
		main.cam.pitch_deg = float(p[3]) if p.size() > 3 else float(args.get("inclinacion", "54"))
		if args.has("centrar"): # --- proceso/116 --- que el blanco quede en el centro de la imagen
			await _frames(4)
			for i in 4:
				var c := root.get_viewport().get_camera_3d()
				var mid := root.get_viewport().get_visible_rect().size * 0.5
				var o := c.project_ray_origin(mid)
				var d := c.project_ray_normal(mid)
				var hit := o + d * ((WorldView.height_at(at.x, at.y) - o.y) / minf(d.y, -0.01))
				main.cam.look_at_point(main.cam.focus + Vector3(at.x - hit.x, 0, at.y - hit.z))
				await _frames(4)
		await _shot(p[0])
		await _game_secs(float(args.get("entre", "0.5")))
	main.get_tree().quit(0)

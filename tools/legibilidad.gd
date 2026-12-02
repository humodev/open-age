extends "res://tools/aldeanos_animados.gd"
## Legibilidad de soldados y aldeanos a la distancia del juego (proceso/77-legibilidad-soldados).
##
##   godot --path . -s tools/legibilidad.gd -- --modo=fila --civ=etiopia --rival=etiopia --terreno=llano --nofog --mute [--zoom=24]
##       Dos filas quietas, azul y rojo (aliados, para que no peleen): aldeano y aldeana, y cada
##       soldado a pie del pueblo. Captura con la cámara del juego y un recorte al doble.
##   godot --path . -s tools/legibilidad.gd -- --modo=mezcla --civ=guaranies --rival=guaranies --terreno=llano --nofog --mute
##       Aldeanos trabajando al lado de un ejército quieto y otro que pasa marchando.
##   godot --path . -s tools/legibilidad.gd -- --modo=batalla_grande --civ=mapuches --rival=etiopia --terreno=llano --nofog --mute [--por_tipo=10]
##       La batalla de aldeanos_animados.gd con más gente, a la distancia del juego.
## Opciones: --pitch, --zoom (24 por defecto, el inicial del juego), --tag (sufijo de la captura),
## --antes (con legibilidad apagada, para comparar).


func _initialize() -> void:
	# --antes: legibilidad apagada (como antes del proceso 77), para comparar.
	if "--antes" in OS.get_cmdline_user_args():
		(AldeanoAnimado.cfg().get("legibilidad", {}) as Dictionary)["activo"] = false
	super._initialize()


func _partida() -> void:
	await _frames(5)
	main.cam.edge_pan = false
	var sim: Sim = main.sim
	sim.ais = []
	(main.get_node("UI") as CanvasLayer).visible = false
	match str(args.get("modo", "fila")):
		"fila":
			await _fila(sim)
		"mezcla":
			await _mezcla(sim)
		"batalla_grande":
			if not args.has("zoom"):
				args["zoom"] = "24"
			if not args.has("por_tipo"):
				args["por_tipo"] = "9"
			_sufijo = str(args.get("tag", ""))
			await _batalla(sim)
	quit(0)


var _sufijo := ""


func _shot(name: String) -> void:
	await super._shot(name + _sufijo)


func _aliados(sim: Sim) -> void:
	for i in sim._teams.size():
		sim._teams[i] = 0


## Un rectángulo sin nada (ni árboles, ni piedras, ni edificios, ni agua) lejos de las bases.
func _campo_limpio(sim: Sim, w: int, h: int) -> Vector2i:
	var n := sim.map.n
	for r in range(0, n / 2 - 2, 3):
		for d in [Vector2i(0, 0), Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r), Vector2i(r, r), Vector2i(-r, -r), Vector2i(r, -r), Vector2i(-r, r)]:
			var x0: int = n / 2 + d.x
			var y0: int = n / 2 + d.y
			var ok := true
			for ty in range(y0 - h, y0 + h + 1):
				for tx in range(x0 - w, x0 + w + 1):
					if tx < 1 or ty < 1 or tx >= n - 1 or ty >= n - 1 or sim.map.is_water(tx, ty) or sim.map.occupied[ty * n + tx] != -1:
						ok = false
						break
				if not ok:
					break
			if ok:
				for b: Vector2i in sim.bases:
					if absi(b.x - x0) < w + 8 and absi(b.y - y0) < h + 8:
						ok = false
			if ok:
				return Vector2i(x0, y0)
	return _campo(sim, w, h)


func _fila(sim: Sim) -> void:
	_aliados(sim)
	var c := _campo_limpio(sim, 7, 3)
	var tipos := _tipos_jugador(sim, 0)
	var fila: Array = ["aldeano", "aldeano"] + tipos
	for pid in 2:
		for j in fila.size():
			# Uno al lado del otro, a 0,9 casillas, a lo ancho de la pantalla (la cámara mira hacia
			# +x+z); los dos colores en dos filas, una detrás de la otra.
			var u := (fila.size() - 1) * 0.5 - float(j)
			var v := float(pid) - 0.5
			sim.spawn_unit(fila[j], pid, c.x * 1000 + 500 + int((u - v * 1.6) * 640.0), c.y * 1000 + 500 + int((-u - v * 1.6) * 640.0))
	print("fila: ", fila)
	await _game_secs(sim, 2.0)
	main.cam.look_at_point(Vector3(c.x + 0.5, 0, c.y + 0.5))
	main.cam.zoom = float(args.get("zoom", "24"))
	main.cam.set("_zoom_target", main.cam.zoom)
	if args.has("pitch"):
		main.cam.pitch_deg = float(args["pitch"])
	await _frames(8)
	var tag := "%s%s" % [args.get("civ", "x"), args.get("tag", "")]
	await _shot("fila_%s" % tag)
	_recorte("fila_%s" % tag, 2)


## Recorta el centro de la última captura y lo agranda sin suavizar (para ver los píxeles).
func _recorte(name: String, k: int) -> void:
	var img := Image.load_from_file("%s/%s.png" % [dir, name])
	var w := img.get_width() / (k * 2)
	var h := img.get_height() / (k * 2)
	var r := img.get_region(Rect2i(img.get_width() / 2 - w, img.get_height() / 2 - h, w * 2, h * 2))
	r.resize(r.get_width() * k, r.get_height() * k, Image.INTERPOLATE_NEAREST)
	r.save_png("%s/%s_x%d.png" % [dir, name, k])


func _mezcla(sim: Sim) -> void:
	_aliados(sim)
	var b: Vector2i = sim.bases[0]
	var tree: SimEntity = sim.find_resource(0, "madera", b.x * 1000, b.y * 1000, 40000)
	var c := Vector2i(tree.x / 1000, tree.y / 1000) if tree != null else b
	var vill := []
	for i in 12:
		var t := sim.map.nearest_free(c.x - 3 + i % 4, c.y + 2 + i / 4, 6, i % 2)
		vill.append(sim.spawn_unit("aldeano", i % 2, t.x * 1000 + 500, t.y * 1000 + 500))
	for v: SimEntity in vill:
		var r: SimEntity = sim.find_resource(v.owner, "madera", v.x, v.y, 20000)
		if r != null:
			sim.push_command({"t": "target", "player": v.owner, "ids": [v.id], "target": r.id})
	var tipos := _tipos_jugador(sim, 0)
	var army := [[], []]
	for pid in 2:
		for k in tipos.size():
			for j in 4:
				var t := sim.map.nearest_free(c.x + 3 + k, c.y - 2 + j + pid * 5, 6, pid)
				army[pid].append(sim.spawn_unit(tipos[k], pid, t.x * 1000 + 500, t.y * 1000 + 500).id)
	await _game_secs(sim, 3.0)
	sim.push_command({"t": "move", "player": 1, "ids": army[1], "x": (c.x - 6) * 1000, "y": (c.y + 6) * 1000})
	await _game_secs(sim, 2.5)
	main.cam.look_at_point(Vector3(c.x + 1.5, 0, c.y + 2.5))
	main.cam.zoom = float(args.get("zoom", "24"))
	main.cam.set("_zoom_target", main.cam.zoom)
	await _frames(8)
	var tag := "%s%s" % [args.get("civ", "x"), args.get("tag", "")]
	await _shot("mezcla_%s" % tag)
	_recorte("mezcla_%s" % tag, 2)

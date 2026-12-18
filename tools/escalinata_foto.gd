extends SceneTree
## --- proceso/120 (M4) --- Toma de las escalinatas del Qhapaq Ñan: busca cerca de la base inca el
## tramo de 14 casillas (en fila o en columna) que cruza más ladera, pone ahí el camino en la edad
## --edad y saca una toma de cerca. Solo mira: la partida no se guarda.
##   godot --path . -s tools/escalinata_foto.gd -- --civ=tawantinsuyu --terreno=cerro --nofog --mute \
##       --edad=4 [--escalinata=0] [--zoom=9] [--despejar=4] [--dir=DIR] [--nombre=escalinata]

var main: Node
var args := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Opciones.solo_lectura = true
	if args.get("escalinata", "1") == "0": # como antes de la etapa, para comparar
		(Piezas.cfg()["caminos"] as Dictionary)["escalinata"] = {"fuerza_pct": 0}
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
	var b: Vector2i = Vector2i(sim.bases[0].x, sim.bases[0].y)
	var n := sim.map.n
	var L := 14
	var mejor := -1
	var desde := Vector2i.ZERO
	var paso := Vector2i(1, 0)
	for oy in range(maxi(8, b.y - 30), mini(n - L - 8, b.y + 30)):
		for ox in range(maxi(8, b.x - 30), mini(n - L - 8, b.x + 30)):
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				var k := 0
				var ok := true
				for i in L:
					var t := Vector2i(ox, oy) + d * i
					if sim.map.is_water(t.x, t.y) or sim.map.is_rock(t.x, t.y) or Rect2i(b.x - 3, b.y - 3, 10, 10).has_point(t):
						ok = false
						break
					if sim.map.is_slope(t.x, t.y):
						k += 1
				# que suba: la diferencia de altura entre las puntas pesa más que las casillas en ladera
				if ok:
					var hmin := 1 << 30
					var hmax := -(1 << 30)
					for i in L:
						var t := Vector2i(ox, oy) + d * i
						hmin = mini(hmin, sim.map.h_at(t.x, t.y))
						hmax = maxi(hmax, sim.map.h_at(t.x, t.y))
					k += 8 * (hmax - hmin)
				if ok and k > mejor:
					mejor = k
					desde = Vector2i(ox, oy)
					paso = d
	var desp := int(args.get("despejar", "4")) # recursos (árboles) a quitar alrededor: las copas tapaban la toma
	for i in L:
		var t := desde + paso * i
		for e in sim.entities:
			if e.alive and e.is_resource() and absi(e.tx - t.x) <= desp and absi(e.ty - t.y) <= desp:
				sim.remove_quietly(e)
				sim.map.clear(e.tx, e.ty, e.w, e.h, true)
	sim._cleanup()
	var edad := clampi(int(args.get("edad", "4")), 1, 4)
	if edad > 1:
		sim.players[0]["age"] = edad
		sim.grant_age_purchases(0, edad)
	var puestos := 0
	for i in L:
		var t := desde + paso * i
		if sim.map.occupant(t.x, t.y) == -1 and sim.spawn_building("camino", 0, t.x, t.y, true) != null:
			puestos += 1
	sim.mods.road_age(0)
	var c := Vector2(desde) + Vector2(paso) * (L * 0.5) + Vector2(0.5, 0.5)
	await _frames(10)
	main.cam.look_at_point(Vector3(c.x, 0, c.y))
	var z := float(args.get("zoom", "9"))
	main.cam.zoom = z
	main.cam.set("_zoom_target", z)
	await _frames(40)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := int(args.get("ancho", "1600"))
	if img.get_width() > w:
		img.resize(w, img.get_height() * w / img.get_width(), Image.INTERPOLATE_LANCZOS)
	var ruta := "%s/%s.jpg" % [args.get("dir", "screenshots"), args.get("nombre", "escalinata")]
	img.save_jpg(ruta, 0.85)
	print("ESCALINATA: %d tramos, puntaje %d (ladera + 8 × desnivel), desde %s · captura: %s" % [puestos, mejor, desde, ruta])
	quit()

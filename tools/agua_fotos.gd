extends SceneTree
## --- proceso/126 --- Toma del agua de un bioma: busca el tramo de orilla con más mezcla de agua y
## tierra (y vados) cerca del centro, despeja los árboles, pone aldeanos cruzando un vado (para las
## ondas) y saca una toma de cerca. Solo mira: la partida no se guarda.
##   godot --path . -s tools/agua_fotos.gd -- --terreno=islas --nofog --mute [--zoom=15] \
##       [--dir=screenshots] [--nombre=agua_islas] [--ancho=1280] [--bioma=siames]

var main: Node
var args := {}


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Opciones.solo_lectura = true
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	while main.get("sim") == null or main.sim.tick < 10:
		await process_frame
	# (zoom 15: por debajo de camara.peso.inclinacion_desde, la inclinación es la de siempre; sin RtsCamera.peso para que corra también con el código de main)
	main.cam.edge_pan = false
	var sim: Sim = main.sim
	sim.ais = []
	var map := sim.map
	var n := map.n
	var W := 16
	var H := 10
	var mejor := -1
	var c := Vector2i(n / 2, n / 2)
	for cy in range(H, n - H, 3):
		for cx in range(W, n - W, 3):
			var agua := 0
			var tierra := 0
			var vado := 0
			for y in range(cy - H / 2, cy + H / 2):
				for x in range(cx - W / 2, cx + W / 2):
					var w := map.water[y * n + x]
					if w == 0:
						tierra += 1
					elif w == 2:
						vado += 1
					else:
						agua += 1
			var k := mini(agua, tierra) * 2 + mini(vado, 12) * 3 - absi(cx - n / 2) / 2 - absi(cy - n / 2) / 2
			if agua > 10 and tierra > 20 and k > mejor:
				mejor = k
				c = Vector2i(cx, cy)
	if mejor < 0:
		print("AGUA_FOTO: %s sin agua" % sim.skin)
		quit()
		return
	# Despejar árboles y recursos (las copas tapan la orilla).
	for e in sim.entities:
		if e.alive and e.is_resource() and absi(e.tx - c.x) <= W / 2 + 2 and absi(e.ty - c.y) <= H / 2 + 3:
			sim.remove_quietly(e)
			sim.map.clear(e.tx, e.ty, e.w, e.h, true)
	sim._cleanup()
	# Aldeanos en el vado más cercano al centro (las ondas al cruzar).
	var vados: Array[Vector2i] = []
	for y in range(c.y - H / 2, c.y + H / 2):
		for x in range(c.x - W / 2, c.x + W / 2):
			if map.water[y * n + x] == 2:
				vados.append(Vector2i(x, y))
	vados.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(c) < b.distance_squared_to(c))
	var puestos := 0
	for t in vados.slice(0, 4):
		if sim.spawn_unit("aldeano", 0, t.x, t.y) != null:
			puestos += 1
	await _frames(10)
	main.cam.look_at_point(Vector3(c.x + 0.5, 0, c.y + 0.5))
	var z := float(args.get("zoom", "15"))
	main.cam.zoom = z
	main.cam.set("_zoom_target", z)
	await _frames(60)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := int(args.get("ancho", "1280"))
	if img.get_width() > w:
		img.resize(w, img.get_height() * w / img.get_width(), Image.INTERPOLATE_LANCZOS)
	var ruta := "%s/%s.jpg" % [args.get("dir", "screenshots"), args.get("nombre", "agua_" + sim.skin)]
	img.save_jpg(ruta if ruta.is_absolute_path() else ProjectSettings.globalize_path("res://" + ruta), 0.82)
	print("AGUA_FOTO: %s en %s, %d vados con gente · %s" % [sim.skin, c, puestos, ruta])
	quit()

extends SceneTree
## Tiras de cuadros del estado de los edificios (proceso/114-obra-y-derrumbe). Solo imagen.
##
##   godot --path . -s tools/estado_edificio_tiras.gd -- --civ=guaranies --tipo=casa --terreno=llano --nofog --mute
##         [--muro=muralla] [--largo=5] [--zoom=9] [--tam=200] [--dir=proceso/114-obra-y-derrumbe/img]
##       Partida: un edificio (o un tramo de muro de --largo casillas con --muro=<tipo>) en obra
##       del 0 al 100 %, dañado del 100 al 5 % de vida y derrumbado; una tira por fila (obra,
##       daño, derrumbe) recortada alrededor del edificio, en un JPG (<nombre>.jpg).
##   godot --path . -s tools/estado_edificio_tiras.gd -- --modo=incendio --civ=castilla --terreno=llano --nofog --mute
##         [--n=30] [--efectos=bajos]
##       Partida: n edificios ardiendo (20 % de vida) a la vista; cuadros por segundo con y sin
##       el daño, y cuántos tienen fuego, humo y luz según los topes del preset.

var args := {}
var dir := "proceso/114-obra-y-derrumbe/img"
var main: Node
var tam := 200


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	dir = args.get("dir", dir)
	tam = int(args.get("tam", "200"))
	DirAccess.make_dir_recursive_absolute(dir)
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_partida.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _game_secs(sim: Sim, s: float) -> void:
	var until: int = sim.tick + int(s * 1000.0 / sim.tick_ms)
	while sim.tick < until:
		await process_frame


func _mirar(p: Vector3, zoom: float) -> void:
	main.cam.look_at_point(p)
	main.cam.zoom = zoom
	main.cam.set("_zoom_target", zoom)


func _partida() -> void:
	await _frames(5)
	main.cam.edge_pan = false
	var sim: Sim = main.sim
	sim.ais = []
	for p in sim.players.size():
		for k in sim.players[p]["res"]:
			sim.players[p]["res"][k] = 5000
	if main.has_node("UI"):
		(main.get_node("UI") as CanvasLayer).visible = false
	if args.has("efectos"):
		Graficos.efectos = str(args["efectos"])
	if args.get("modo", "") == "incendio":
		await _incendio(sim)
	else:
		await _tiras(sim)
	quit(0)


## Lugar abierto en el medio del mapa (como tools/animacion_pulida.gd).
func _campo(sim: Sim, w: int, h: int) -> Vector2i:
	var c := sim.map.n / 2
	for r in range(int(args.get("radio_campo", "12")), sim.map.n / 2 - 14, 2):
		for d in [Vector2i(0, 0), Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r), Vector2i(r, r), Vector2i(-r, -r)]:
			var x0: int = c + d.x
			var y0: int = c + d.y
			var ok := true
			for ty in range(y0 - h, y0 + h + 1):
				for tx in range(x0 - w, x0 + w + 1):
					if tx < 0 or ty < 0 or tx >= sim.map.n or ty >= sim.map.n or sim.map.is_water(tx, ty) or sim.map.occupied[ty * sim.map.n + tx] != -1:
						ok = false
						break
				if not ok:
					break
			if ok:
				return Vector2i(x0, y0)
	return Vector2i(c, c)


## Un cuadro recortado alrededor de `centro` (un cuadrado de `lado_m` metros de mundo a la vista).
func _cuadro(centro: Vector3, lado_m: float) -> Image:
	await _frames(2)
	var img := root.get_texture().get_image()
	var cam := root.get_camera_3d()
	var c2 := cam.unproject_position(centro)
	var c3 := cam.unproject_position(centro + cam.global_transform.basis.x * lado_m * 0.5)
	var px := maxi(32, int(c2.distance_to(c3) * 2.0))
	var r := Rect2i(int(c2.x) - px / 2, int(c2.y) - px / 2, px, px).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var out := img.get_region(r)
	out.resize(tam, tam, Image.INTERPOLATE_LANCZOS)
	return out


func _guardar(filas: Array, nombre: String) -> void:
	var cols := 0
	for f: Array in filas:
		cols = maxi(cols, f.size())
	var hoja := Image.create(cols * tam + (cols - 1) * 3, filas.size() * tam + (filas.size() - 1) * 3, false, Image.FORMAT_RGB8)
	hoja.fill(Color("1c1a18"))
	for j in filas.size():
		var fila: Array = filas[j]
		for i in fila.size():
			var im: Image = fila[i]
			im.convert(Image.FORMAT_RGB8)
			hoja.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(i * (tam + 3), j * (tam + 3)))
	var ruta := "%s/%s.jpg" % [dir, nombre]
	hoja.save_jpg(ruta, float(args.get("calidad", "0.8")))
	print("TIRA %s (%d KB)" % [ruta, FileAccess.get_file_as_bytes(ruta).size() / 1024])


func _tiras(sim: Sim) -> void:
	var civ := str(args.get("civ", "guaranies"))
	var ents: Array[SimEntity] = []
	var lado_m := 0.0
	var centro := Vector3.ZERO
	if args.has("muro"):
		var largo := int(args.get("largo", "5"))
		var c := _campo(sim, largo + 2, 3)
		for i in largo:
			var tipo := str(args["muro"])
			if i == largo / 2 and args.has("medio"):
				tipo = str(args["medio"])
			ents.append(sim.spawn_building(tipo, 0, c.x - largo / 2 + i, c.y, false))
		centro = Vector3(c.x + 0.5, 0.0, c.y + 0.5)
		lado_m = float(largo) + 1.5
	else:
		var tipo := str(args.get("tipo", "casa"))
		var c := _campo(sim, 6, 6)
		var e := sim.spawn_building(tipo, 0, c.x, c.y, false)
		ents.append(e)
		centro = Vector3(e.x / 1000.0, 0.0, e.y / 1000.0)
		lado_m = maxf(float(e.w), float(e.h)) * 1.9 + 1.0
	var zoom := float(args.get("zoom", "9"))
	_mirar(centro, zoom)
	await _frames(20)
	var alto := 1.0
	var v0: Dictionary = main.view.visuals.get(ents[0].id, {})
	var mira := centro + Vector3(0, minf(1.2, lado_m * 0.12), 0)
	var esperar := int(args.get("esperar", "12"))
	var obra: Array = []
	for p in [0, 12, 30, 45, 60, 75, 90, 100]:
		for e in ents:
			if p >= 100:
				e.progress = e.build_time
				e.built = true
				e.hp = e.hp_max
			else:
				e.progress = e.build_time * p / 100
				e.hp = maxi(1, e.hp_max * p / 100)
		if p >= 100:
			main.view.on_tick(ents.map(func(x: SimEntity) -> Dictionary: return {"t": "built", "id": x.id}))
			await _frames(30)
		await _frames(esperar)
		_mirar(centro, zoom)
		obra.append(await _cuadro(mira, lado_m))
	var danio: Array = []
	for p in [100, 70, 45, 20, 5]:
		for e in ents:
			e.hp = maxi(1, e.hp_max * p / 100)
		await _frames(int(args.get("esperar_humo", "90")))
		danio.append(await _cuadro(mira, lado_m))
		if p == 20:
			var vv: Dictionary = main.view.visuals.get(ents[0].id, {})
			print("DANIO ", vv.get("danio", {}), " capa ", vv.get("danio_capa", -1), " activos ", EstadoEdificio.activos())
	var caida: Array = []
	for e in ents:
		sim._kill(e)
		main.view._on_died(e.id)
	var t0 := 0.0
	for m: float in [0.2, 0.6, 1.1, 1.6, 2.3, 3.5, 8.0]:
		await _game_secs(sim, m - t0)
		t0 = m
		caida.append(await _cuadro(mira, lado_m))
	await _guardar([obra, danio, caida], str(args.get("nombre", "tira_" + civ)))
	print("ESCOMBROS ", main.view.pulido.vivos("escombros"), " TROZOS ", main.view.pulido.vivos("trozo"), " HUMEA ", main.view.pulido.vivos("humea"))


## Muchos edificios ardiendo a la vista: cuadros por segundo con el daño y sin él.
func _incendio(sim: Sim) -> void:
	var n := int(args.get("n", "30"))
	var tipo := str(args.get("tipo", "casa"))
	var c := _campo(sim, 12, 12)
	var ents: Array[SimEntity] = []
	var lado := int(ceil(sqrt(float(n))))
	for i in n:
		var t := sim.map.nearest_free(c.x - lado * 2 + (i % lado) * 4, c.y - lado * 2 + (i / lado) * 4, 3, 0)
		var e := sim.spawn_building(tipo, i % 2, t.x, t.y, true)
		ents.append(e)
	_mirar(Vector3(c.x, 0, c.y), float(args.get("zoom", "26")))
	await _frames(60)
	var sin_danio := await _fps(3.0)
	for e in ents:
		e.hp = e.hp_max * 20 / 100
	await _frames(120)
	var con_danio := await _fps(3.0)
	print("INCENDIO n=%d efectos=%s fps_sin=%.1f fps_con=%.1f activos=%s" % [n, Graficos.efectos, sin_danio, con_danio, EstadoEdificio.activos()])
	# Y todos se derrumban a la vez.
	for e in ents:
		sim._kill(e)
		main.view._on_died(e.id)
	var derr := await _fps(2.5)
	print("DERRUMBE n=%d fps=%.1f escombros=%d trozos=%d" % [n, derr, main.view.pulido.vivos("escombros"), main.view.pulido.vivos("trozo")])


func _fps(s: float) -> float:
	var t0 := Time.get_ticks_usec()
	var f := 0
	while Time.get_ticks_usec() - t0 < int(s * 1e6):
		await process_frame
		f += 1
	return float(f) / s

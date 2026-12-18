extends SceneTree
## --- proceso/125-base-por-edad-y-vida --- La vida ambiente en una partida de verdad, con ventana:
## mira las casas (humo y corral), espera que se pose una bandada, manda la tropa a pasar por al lado
## y saca la toma del vuelo; cuenta lo que hubo (aves, emisores, animales, polvo, vuelos, aleteos).
## Sale con 1 si algo no apareció. Solo mira y da órdenes de movimiento de la demo.
##
##   godot --path . -s tools/vida_fotos.gd -- --civ=tawantinsuyu --terreno=altiplano --demo=base \
##       --dir=DIR --prefijo=P [--ancho=1280] [--vida=3]

var main: Node
var args := {}
var fallas := 0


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


func _secs(s: float) -> void:
	var t := Time.get_ticks_msec() + int(s * 1000.0)
	while Time.get_ticks_msec() < t:
		await process_frame


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := int(args.get("ancho", "1280"))
	if img.get_width() > w:
		img.resize(w, int(img.get_height() * float(w) / img.get_width()), Image.INTERPOLATE_LANCZOS)
	var path := "%s/%s%s.jpg" % [args.get("dir", "screenshots"), args.get("prefijo", ""), name]
	img.save_jpg(path, float(args.get("calidad", "0.8")))
	print("captura: ", path)


func _check(que: String, ok: bool) -> void:
	print("%s %s" % ["OK   " if ok else "FALLA", que])
	if not ok:
		fallas += 1


func _run() -> void:
	while main.get("sim") == null or main.get("_cargando") or main.get("view") == null or main.get("cam") == null:
		await process_frame
	main.cam.edge_pan = false
	if args.has("vida"):
		VidaAmbiente.calidad(int(args["vida"]))
	var ui := main.get_node_or_null("UI")
	if ui != null:
		ui.visible = false
	var sim: Sim = main.sim
	var view: WorldView = main.view
	var vida := view.vida
	var b: Vector2i = sim.bases[0]
	# 1. Las casas: humo y corral.
	var casas := Vector2.ZERO
	var nc := 0
	for e in sim.all_buildings():
		if e.owner == 0 and e.type == "casa":
			casas += Vector2(e.x, e.y) / 1000.0
			nc += 1
	casas = casas / maxf(1.0, nc) if nc > 0 else Vector2(b)
	main.cam.look_at_point(Vector3(casas.x, 0, casas.y))
	main.cam.zoom = 15.0
	main.cam.set("_zoom_target", 15.0)
	main.cam.pitch_deg = 44.0
	await _secs(6.0)
	var c1: Dictionary = vida.cuenta()
	print("vida en las casas: ", c1)
	await _shot("casas")
	_check("humo de los fogones (%d emisores)" % int(c1["humo"]), int(c1["humo"]) > 0)
	_check("animales del corral (%d)" % int(c1["corral"]), int(c1["corral"]) > 0)
	# 2. Una bandada posada y la tropa que pasa al lado.
	main.cam.zoom = 24.0
	main.cam.set("_zoom_target", 24.0)
	main.cam.pitch_deg = 50.0
	var posada: Dictionary = {}
	for i in 40:
		await _secs(0.5)
		for bd: Dictionary in vida._bandadas:
			if bd["estado"] == "posada":
				posada = bd
				break
		if not posada.is_empty():
			break
	_check("una bandada posada", not posada.is_empty())
	var c2: Dictionary = vida.cuenta()
	print("vida con la bandada: ", c2)
	if not posada.is_empty():
		var p: Vector3 = posada["pos"]
		main.cam.look_at_point(p)
		main.cam.zoom = 15.0
		main.cam.set("_zoom_target", 15.0)
		await _secs(1.0)
		await _shot("posada")
		var ids := []
		for e in sim.all_units():
			if e.owner == 0 and e.alive and e.cat == SimEntity.Cat.UNIT:
				ids.append(e.id)
		var vuelos0 := vida.vuelos
		var aleteos0 := 0 # en toda la corrida: si las dos voces del aleteo siguen sonando, o la bandada quedó fuera del alcance del oído, el de ahora no suena (es lo buscado)
		sim.push_command({"t": "move", "player": 0, "ids": ids, "x": int(p.x * 1000), "y": int(p.z * 1000)})
		for i in 60:
			await _secs(0.25)
			if vida.vuelos > vuelos0:
				break
		await _secs(0.3)
		await _shot("vuelo")
		_check("la bandada levanta vuelo al pasar la tropa (%d vuelos)" % (vida.vuelos - vuelos0), vida.vuelos > vuelos0)
		if main.get("audio") != null and not args.has("mute"):
			_check("suena el aleteo en la corrida (%d)" % main.audio.aleteos, main.audio.aleteos > aleteos0)
	# 3. Polvo en los biomas secos.
	if float((VidaAmbiente.cfg().get("polvo", {}) as Dictionary).get("por_terreno", {}).get(sim.terrain, 0.0)) > 0.0:
		_check("polvo de viento en %s" % sim.terrain, bool(vida.cuenta()["polvo"]))
	# 4. Lejos (zoom abierto): nada.
	main.cam.zoom = 80.0
	main.cam.set("_zoom_target", 80.0)
	await _secs(1.5)
	var c3: Dictionary = vida.cuenta()
	_check("con la cámara lejos no se dibuja (%s)" % c3, int(c3["aves"]) == 0 and int(c3["corral"]) == 0 and int(c3["humo"]) == 0)
	print("RESULTADO: ", "OK" if fallas == 0 else "%d FALLAS" % fallas)
	main.get_tree().quit(1 if fallas > 0 else 0)

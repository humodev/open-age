extends SceneTree
## --- proceso/116 --- Vitrina del asedio: pone el ariete y la catapulta (o el cañón) del pueblo
## junto a la base de la demo, en fila, y saca una toma de cerca quietos y otra andando (las
## ruedas giran). Solo para mirar: la escena es de la demo y la simulación no se guarda.
##   godot --path . -s tools/sin_maquetas_asedio.gd -- --civ=etiopia --demo=base --edad=4 \
##       --dir=DIR --prefijo=P [--zoom=11] [--corrimiento=5.5;-4.5]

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


func _shot(name: String) -> void:
	await _frames(20)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := int(args.get("ancho", "1400"))
	if img.get_width() > w:
		img.resize(w, int(img.get_height() * float(w) / img.get_width()), Image.INTERPOLATE_LANCZOS)
	var path := "%s/%s%s.jpg" % [args.get("dir", "screenshots"), args.get("prefijo", ""), name]
	img.save_jpg(path, 0.85)
	print("captura: ", path)


func _run() -> void:
	while main.get("sim") == null or main.get("_cargando") or main.get("view") == null or main.get("cam") == null:
		await process_frame
	await _frames(30)
	var ui := main.get_node_or_null("UI")
	if ui != null:
		ui.visible = false
	var sim: Sim = main.sim
	var b: Vector2i = sim.bases[0]
	var tipos: Array = []
	for t in ["ariete", "catapulta"]:
		if sim.dp(0).unidades.has(t):
			tipos.append(t)
	var ids := []
	var at := Vector2(b.x + 9, b.y - 6)
	for i in tipos.size() * 2:
		var t := sim.map.nearest_free(int(at.x) + (i % 2) * 2, int(at.y) + (i / 2) * 3, 6, 0)
		var u := sim.spawn_unit(tipos[i / 2], 0, t.x * 1000 + 500, t.y * 1000 + 500)
		ids.append(u.id)
		print("asedio: %s en %d,%d" % [tipos[i / 2], t.x, t.y])
	var corr := str(args.get("corrimiento", "0;0")).split(";")
	var foco := at + Vector2(1.0, 1.5) + Vector2(float(corr[0]), float(corr[1]))
	main.cam.edge_pan = false # --- proceso/116 --- el mouse en el borde corría la cámara entre la toma y la foto
	main.cam.zoom = float(args.get("zoom", "11"))
	main.cam.set("_zoom_target", main.cam.zoom)
	main.cam.pitch_deg = 50.0
	main.cam.look_at_point(Vector3(foco.x, 0, foco.y))
	await _frames(10)
	var cen := Vector2.ZERO
	for id in ids:
		var u: SimEntity = sim.by_id[id]
		cen += Vector2(u.x, u.y) / 1000.0 / ids.size()
	print("asedio: centro de la fila %s" % cen)
	await _centrar(Vector3(cen.x, WorldView.height_at(cen.x, cen.y), cen.y))
	await _frames(30)
	await _shot("quietos")
	sim.push_command({"t": "move", "player": 0, "ids": ids, "x": (int(at.x) + 1) * 1000, "y": (int(at.y) + 9) * 1000})
	await _frames(70)
	await _shot("andando")
	main.get_tree().quit(0)


## Corre el foco hasta que el punto `p` quede en el centro de la imagen (el rayo del centro de la
## pantalla contra el plano a la altura de `p`).
func _centrar(p: Vector3) -> void:
	for i in 4:
		var c := root.get_viewport().get_camera_3d()
		if c == null:
			return
		var mid := root.get_viewport().get_visible_rect().size * 0.5
		var o := c.project_ray_origin(mid)
		var d := c.project_ray_normal(mid)
		if absf(d.y) < 0.01:
			return
		var t := (p.y - o.y) / d.y
		var hit := o + d * t
		main.cam.look_at_point(main.cam.focus + Vector3(p.x - hit.x, 0, p.z - hit.z))
		await _frames(4)

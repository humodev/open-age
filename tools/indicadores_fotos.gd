extends SceneTree
## --- proceso/101 --- Capturas de los indicadores en el mundo (aros, líneas de órdenes, planos de
## obra, cuadrícula, muralla, batalla y asedio de área), para comparar antes y después:
##
##   godot --path . -s tools/indicadores_fotos.gd -- --civ=guaranies --terreno=llano --seed=7 --nofog --mute \
##       --dir=proceso/101-indicadores-sutiles/capturas --sufijo=despues [--escenas=seleccion,ataque,...]
##
## Escenas: seleccion (30 tropas que caminan, con el clic), ataque (ataque en movimiento, reunión del
## cuartel y el enemigo bajo el mouse), construccion (plano, cuadrícula y obras en cola), muralla
## (arrastre de la empalizada), batalla (25 contra 25 con los blancos) y asedio (la marca del tiro de
## área). Guarda JPG de 1280 de ancho: `<terreno>_<escena>_<sufijo>.jpg`.

var main: Node
var args := {}
var dir := "screenshots"
var sufijo := "x"
const ESCENAS := ["seleccion", "ataque", "construccion", "muralla", "batalla", "asedio"]


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	dir = args.get("dir", dir)
	sufijo = args.get("sufijo", sufijo)
	DirAccess.make_dir_recursive_absolute(dir)
	Opciones.solo_lectura = true
	if args.has("marcados"): # --- la opción «Indicadores marcados» (proceso/101)
		(load("res://src/game/ui/opciones.gd") as GDScript).set("indicadores_marcados", true)
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _game_secs(s: float) -> void:
	var until: int = main.sim.tick + int(s * 1000.0 / main.sim.tick_ms)
	var guard := 0
	while main.sim.tick < until and guard < 2000:
		guard += 1
		await process_frame


func _shot(name: String) -> void:
	await _frames(3)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var w := int(args.get("ancho", "1280"))
	if img.get_width() > w:
		img.resize(w, int(img.get_height() * float(w) / img.get_width()), Image.INTERPOLATE_LANCZOS)
	var path := "%s/%s_%s_%s.jpg" % [dir, args.get("terreno", "llano"), name, sufijo]
	img.save_jpg(path, float(args.get("calidad", "0.8")))
	print("captura: ", path)


func _look(x: float, z: float, zoom: float = 30.0) -> void:
	main.cam.look_at_point(Vector3(x, 0, z))
	main.cam.zoom = zoom
	main.cam.set("_zoom_target", zoom)


func _screen(x: float, z: float) -> Vector2:
	return main.cam.cam.unproject_position(Vector3(x, WorldView.height_at(x, z), z))


## Un clic (o el botón apretado / soltado) en unidades de la interfaz, con eventos de verdad.
func _click(p: Vector2, button: int) -> void:
	main._mouse(p, 0, false)
	await _frames(1)
	main._mouse(p, button, true)
	await _frames(1)
	main._mouse(p, button, false)
	await _frames(2)


func _rich() -> void:
	for k in main.sim.players[0]["res"]:
		main.sim.players[0]["res"][k] = 9000


## Casilla de partida de las escenas: desde la base hacia el centro del mapa.
func _hacia_centro(d: float) -> Vector2:
	var b: Vector2 = Vector2(main.sim.bases[0])
	var c := Vector2(main.sim.map.n, main.sim.map.n) * 0.5
	return b + (c - b).normalized() * d


## Lugar abierto (sin árboles, rocas ni edificios en w×h casillas) cerca de `cerca`; cada escena en el
## suyo, para que los restos de la anterior no entren en la toma.
var _usados: Array[Rect2i] = []


func _abierto(cerca: Vector2, w: int, h: int) -> Vector2:
	var n: int = main.sim.map.n
	for r in range(0, 40):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var t := Vector2i(int(cerca.x) + dx * 2 - w / 2, int(cerca.y) + dy * 2 - h / 2)
				var rr := Rect2i(t, Vector2i(w, h))
				if t.x < 2 or t.y < 2 or t.x + w > n - 2 or t.y + h > n - 2:
					continue
				if _usados.any(func(u: Rect2i) -> bool: return u.grow(4).intersects(rr)):
					continue
				if main.sim.map.is_free_rect(t.x, t.y, w, h):
					_usados.append(rr)
					return Vector2(t.x + w / 2.0, t.y + h / 2.0)
	return cerca


func _spawn(types: Array, owner: int, n: int, at: Vector2, cols: int = 6) -> Array[int]:
	var ids: Array[int] = []
	for i in n:
		var x := at.x + float(i % cols) * 0.9 - cols * 0.45
		var y := at.y + float(i / cols) * 0.9
		var u: SimEntity = main.sim.spawn_unit(types[i % types.size()], owner, int(x * 1000), int(y * 1000))
		if u != null:
			ids.append(u.id)
	return ids


func _limpiar(ids: Array) -> void:
	for id in ids:
		var e: SimEntity = main.sim.by_id.get(id)
		if e != null and e.alive:
			main.sim.push_command({"t": "delete", "player": e.owner, "ids": [id]})
	main.ctrl.cancel_mode()
	main.ctrl.select_ids([] as Array[int])
	main.ctrl.mouse_override = Vector2(-1, -1)
	await _game_secs(1.0)


func _run() -> void:
	while main.get("sim") == null or main.get("_cargando") or main.get("view") == null:
		await process_frame
	await _frames(40)
	main.cam.edge_pan = false
	main.ctrl.enabled = true
	_rich()
	var lista: Array = (args.get("escenas", ",".join(ESCENAS)) as String).split(",")
	for k: String in lista:
		await call("_" + k)
	quit(0)


## Casilla del suelo bajo un punto de la pantalla (en unidades de la interfaz, 1920×1080): las escenas
## se arman en pantalla, así nada queda bajo los paneles.
func _g(sx: float, sy: float) -> Vector2:
	var g: Vector3 = main.cam.ground_at(Vector2(sx, sy))
	return Vector2(g.x, g.z)


func _seleccion() -> void:
	var c := _abierto(_hacia_centro(14.0), 20, 20)
	_look(c.x, c.y, 30.0)
	await _frames(4)
	var ids := _spawn(["guerrero", "hondero", "lancero"], 0, 30, _g(760, 600))
	await _frames(3)
	main.ctrl.select_ids(ids)
	await _frames(2)
	# La orden como la da el clic derecho (marca incluida), sin formación: cada uno a su lugar.
	var d := _g(1180, 330)
	main.sim.push_command({"t": "move", "player": 0, "ids": ids, "x": int(d.x * 1000), "y": int(d.y * 1000), "suelto": true})
	main.view.add_marker(Vector3(d.x, WorldView.height_at(d.x, d.y), d.y), Palette.UI_GOOD)
	main.ctrl.mouse_override = Vector2(300, 450)
	await _game_secs(float(args.get("espera", "0.4")))
	var u0: SimEntity = main.sim.by_id.get(ids[0])
	print("seleccion: orden=%d meta=%d,%d elegidas=%d" % [u0.order if u0 != null else -1, u0.goal_x, u0.goal_y, main.ctrl.selection.size()])
	await _shot("seleccion")
	await _limpiar(ids)


func _ataque() -> void:
	var c := _abierto(_hacia_centro(22.0), 22, 22)
	_look(c.x, c.y, 32.0)
	await _frames(4)
	var ids := _spawn(["guerrero", "hondero"], 0, 12, _g(820, 640), 4)
	var foes := _spawn(["lancero"], 1, 6, _g(1260, 300), 3)
	var ct := _g(520, 430)
	var cu := main.sim.spawn_building("cuartel", 0, int(ct.x) - 1, int(ct.y) - 1, true) as SimEntity
	await _frames(3)
	if cu != null:
		var rp := _g(700, 760)
		main.sim.push_command({"t": "rally", "player": 0, "building": cu.id, "x": int(rp.x * 1000), "y": int(rp.y * 1000), "target": -1})
	main.ctrl.select_ids(ids)
	await _frames(2)
	var fe: SimEntity = main.sim.by_id.get(foes[0]) if not foes.is_empty() else null
	main.ctrl.mode = "amove"
	await _click(Vector2(1120, 400), MOUSE_BUTTON_LEFT)
	await _game_secs(0.3)
	var sel: Array[int] = ids.duplicate()
	if cu != null:
		sel.append(cu.id)
	main.ctrl.select_ids(sel)
	if fe != null:
		main.ctrl.mouse_override = _screen(fe.x / 1000.0, fe.y / 1000.0 + 0.1)
	await _frames(6)
	await _shot("ataque")
	main.ctrl.mouse_override = Vector2(-1, -1)
	await _limpiar(ids + foes)
	if cu != null:
		main.sim.push_command({"t": "delete", "player": 0, "ids": [cu.id]})


func _villagers() -> Array[int]:
	var out: Array[int] = []
	for e in main.sim.actives:
		if e.owner == 0 and e.fn == "civil" and e.inside < 0:
			out.append(e.id)
	return out


func _construccion() -> void:
	var b: Vector2 = Vector2(main.sim.bases[0])
	_look(b.x + 2, b.y + 2, 30.0)
	await _frames(4)
	var ctrl: Controller = main.ctrl
	ctrl.select_ids(_villagers())
	var tipo := "casa" if main.sim.dp(0).edificios.has("casa") else "cuartel"
	ctrl.run_command({"kind": "build", "id": tipo, "cost": main.sim.build_cost(0, tipo), "locked": ""})
	var g: Vector3 = main.cam.ground_at(Vector2(960, 470))
	ctrl.planear_para_captura(tipo, 3, int(g.x), int(g.z))
	await _game_secs(1.0)
	ctrl.run_command({"kind": "build", "id": "cuartel", "cost": main.sim.build_cost(0, "cuartel"), "locked": ""})
	ctrl.mouse_override = Vector2(1250, 640)
	await _frames(8)
	await _shot("construccion")
	ctrl.cancel_mode()
	ctrl.mouse_override = Vector2(-1, -1)


func _muralla() -> void:
	var dd: SimData = main.sim.dp(0)
	var wall := ""
	for k: String in dd.unidades["aldeano"].get("construye", []):
		if dd.edificios.get(k, {}).get("linea", false) and not dd.edificios[k].get("transitable", false):
			wall = k
			break
	if wall == "":
		return
	var p := _abierto(_hacia_centro(12.0), 16, 8) - Vector2(4, 2)
	_look(p.x + 4, p.y + 2, 30.0)
	await _frames(4)
	var ctrl: Controller = main.ctrl
	ctrl.select_ids(_villagers())
	ctrl.run_command({"kind": "build", "id": wall, "cost": main.sim.build_cost(0, wall)})
	await _frames(2)
	var a := _screen(p.x + 0.5, p.y + 0.5)
	var z := _screen(p.x + 8.5, p.y + 3.5)
	print("muralla: de %s a %s, sobre la interfaz: %s" % [a, z, ctrl._over_hud(a)])
	main._mouse(a, 0, false)
	await _frames(2)
	main._mouse(a, MOUSE_BUTTON_LEFT, true)
	await _frames(2)
	main._mouse(z, 0, false)
	await _frames(10)
	print("muralla: arrastre=%s, tramos=%s" % [str(ctrl._line_drag), str(ctrl.linea_info.slice(0, 1))])
	await _shot("muralla")
	main._key_tap(KEY_ESCAPE)
	await _frames(2)
	main._mouse(z, MOUSE_BUTTON_LEFT, false)
	ctrl.cancel_mode()
	await _frames(2)


func _batalla() -> void:
	var c := _abierto(_hacia_centro(28.0), 22, 22)
	_look(c.x, c.y, 30.0)
	await _frames(4)
	var a := _g(800, 640)
	var b := _g(1120, 400)
	var mine := _spawn(["guerrero", "hondero", "lancero", "jinete"], 0, 25, a, 5)
	var foes := _spawn(["guerrero", "hondero", "lancero"], 1, 25, b, 5)
	await _frames(3)
	main.ctrl.select_ids(mine)
	main.sim.push_command({"t": "move", "player": 0, "ids": mine, "x": int(b.x * 1000), "y": int(b.y * 1000), "amove": true})
	main.sim.push_command({"t": "move", "player": 1, "ids": foes, "x": int(a.x * 1000), "y": int(a.y * 1000), "amove": true})
	await _game_secs(4.5)
	if not foes.is_empty():
		var t: SimEntity = main.sim.by_id.get(foes[foes.size() / 2])
		if t != null and t.alive:
			main.ctrl.mouse_override = _screen(t.x / 1000.0, t.y / 1000.0)
	await _frames(4)
	await _shot("batalla")
	main.ctrl.mouse_override = Vector2(-1, -1)
	await _limpiar(mine + foes)


func _asedio() -> void:
	var c := _abierto(_hacia_centro(18.0), 20, 20)
	_look(c.x, c.y, 26.0)
	await _frames(4)
	var cats := _spawn(["catapulta"], 0, 2, _g(800, 640), 2)
	var esc := _spawn(["lancero", "hondero"], 0, 6, _g(700, 700), 3)
	await _frames(3)
	main.ctrl.select_ids(cats + esc)
	main.ctrl.mode = "ground"
	await _click(Vector2(1120, 400), MOUSE_BUTTON_LEFT)
	main.ctrl.mouse_override = Vector2(300, 450)
	# Esperar a que salga el primer tiro (la marca de área aparece con el suceso).
	var guard := 0
	while not main.view._fx.any(func(f: Dictionary) -> bool: return f.has("llena")) and guard < 900:
		guard += 1
		await process_frame
	await _game_secs(0.4)
	await _shot("asedio")
	await _limpiar(cats + esc)

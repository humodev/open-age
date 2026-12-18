extends SceneTree
## proceso/98 (segunda parte): el control con el hilo de la simulación corriendo. Con la simulación
## entre cuadros, el fantasma de la obra, el cursor y lo que hay bajo el mouse se calculan en cada
## cuadro con lo que `Controller.al_publicar` dejó guardado. Esta prueba compara, punto por punto
## alrededor del mouse, lo guardado (haciendo de cuenta que el hilo corre: SimHilo.simular_corriendo)
## con lo que da la simulación viva (lo que la simulación acepta al recibir la orden). Ninguna
## diferencia; lo que no está guardado se cuenta («no se sabe»: queda como estaba un lote).
##   godot --headless --path . -s tests/control_cruza.gd -- --civ=guaranies --terreno=llano --nofog --mute
## Sin argumentos usa los de arriba (proceso/120): el terreno y la niebla de fábrica dejan todo «no se sabe».
const POR_DEFECTO := {"civ": "guaranies", "terreno": "llano", "nofog": "1", "mute": "1"}

var main: Node
var ctrl: Controller
var sim: Sim
var fallas := 0
var total := {"iguales": 0, "no_se": 0, "distintos": 0}
const R := 6 # casillas alrededor del centro que se prueban (lo guardado cubre CF_SUELO y CF_LUGAR)


func _initialize() -> void:
	main = load("res://src/game/main.tscn").instantiate()
	# Los del encabezado de base; los de la línea de órdenes los pisan (main._ready los suma encima).
	main.set("_args", POR_DEFECTO.duplicate())
	root.add_child(main)
	_run.call_deferred()
	create_timer(400.0).timeout.connect(func() -> void:
		print("CONTROL_CRUZA: FALLA (se pasó de tiempo)")
		quit(2))


func _check(ok: bool, msg: String) -> void:
	print(("ok    " if ok else "FALLA ") + msg)
	if not ok:
		fallas += 1


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	while (main.get("sim") == null or main.get("ctrl") == null or main.sim.tick < 10) and Time.get_ticks_msec() - t0 < 60000:
		await process_frame
	sim = main.sim
	ctrl = main.ctrl
	if sim == null:
		print("FALLA no arrancó la partida")
		quit(1)
		return
	for k in sim.players[0]["res"]:
		sim.players[0]["res"][k] = 5000
	var b: Vector2i = sim.bases[0]
	# Tropas propias, enemigas al lado y un tramo de muralla propio (subir al adarve, proceso/97).
	var dd := sim.dp(0)
	var soldado := ""
	for t in ["lancero", "guerrero"]:
		if soldado == "" and dd.unidades.has(t):
			soldado = t
	if soldado == "":
		for t: String in dd.unidades:
			if String(dd.unidades[t].get("funcion", "")) in ["linea", "choque"] and not dd.unidades[t].get("montado", false):
				soldado = t
				break
	var mios: Array[int] = []
	for i in 6:
		mios.append(sim.spawn_unit(soldado, 0, (b.x + 7 + i % 3) * 1000 + 500, (b.y - 6 + i / 3) * 1000 + 500).id)
	for i in 4:
		sim.spawn_unit(soldado if sim.dp(1).unidades.has(soldado) else sim.dp(1).unidades.keys()[0], 1, (b.x + 10 + i) * 1000 + 500, (b.y - 3) * 1000 + 500)
	var muro_tipo := "muralla" if dd.edificios.has("muralla") else "empalizada"
	for i in 4:
		sim.spawn_building(muro_tipo, 0, b.x - 6 + i, b.y + 7, true)
	main.cam.zoom = 30.0
	main.cam.set("_zoom_target", 30.0)
	main.cam.look_at_point(Vector3(b.x + 0.5, 0, b.y + 0.5))
	await _frames(20) # unos ticks: la vista arma las figuras nuevas
	main.set_paused(true)
	await _frames(3)
	SimHilo.quieta("prueba")
	print("soldado: %s · muro: %s · base %s" % [soldado, muro_tipo, b])

	var aldeanos: Array[int] = []
	for e in sim.actives:
		if e.owner == 0 and e.fn == "civil" and e.inside < 0:
			aldeanos.append(e.id)
	# 1. Lo que hay bajo el mouse y el cursor, con aldeanos y con tropas.
	ctrl.select_ids(aldeanos)
	_comparar_cursor("aldeanos, junto al centro", Vector2i(b.x + 3, b.y + 3))
	_comparar_cursor("aldeanos, junto a la muralla", Vector2i(b.x - 4, b.y + 6))
	ctrl.select_ids(mios)
	_comparar_cursor("tropas, junto a las enemigas", Vector2i(b.x + 9, b.y - 4))
	_comparar_cursor("tropas, junto a la muralla (adarve)", Vector2i(b.x - 4, b.y + 6))
	# 2. El fantasma de la obra.
	ctrl.select_ids(aldeanos)
	for tipo in ["casa", "granja", "cuartel"]:
		if dd.edificios.has(tipo):
			_comparar_obra(tipo, Vector2i(b.x + 4, b.y + 4))
	# 3. La obra de campo (proceso/97): la de este pueblo.
	var obra := String(dd.civ.get("obra_campo", (sim.data.reglas.get("ingenieros", {}) as Dictionary).get("obra", "")))
	if dd.edificios.has(obra):
		ctrl.select_ids(mios)
		_comparar_obra(obra, Vector2i(b.x + 9, b.y - 4))
	# 4. El trazo del muro.
	ctrl.select_ids(aldeanos)
	_comparar_trazo("empalizada" if dd.edificios.has("empalizada") else muro_tipo, Vector2i(b.x - 8, b.y + 9), Vector2i(b.x - 1, b.y + 7))
	if dd.edificios.has("muralla"):
		_comparar_trazo("muralla", Vector2i(b.x - 8, b.y + 7), Vector2i(b.x + 2, b.y + 7))
	ctrl.cancel_mode()

	print("CONTROL_CRUZA: %d iguales, %d no se sabe, %d distintos · al_publicar %d µs en total" % [total["iguales"], total["no_se"], total["distintos"], ctrl.cf_us])
	_check(total["distintos"] == 0, "lo guardado coincide con la simulación viva")
	_check(total["iguales"] > 0 and total["no_se"] * 5 < total["iguales"], "casi todo lo que rodea al mouse quedó guardado")
	SimHilo.simular_corriendo = false
	print("CONTROL_CRUZA: %s" % ("OK" if fallas == 0 else "FALLAS %d" % fallas))
	quit(0 if fallas == 0 else 1)


func _pantalla(t: Vector2i) -> Vector2:
	var w := Vector3(t.x + 0.5, WorldView.height_at(t.x + 0.5, t.y + 0.5), t.y + 0.5)
	return main.cam.cam.unproject_position(w)


func _cuenta(nombre: String, iguales: int, no_se: int, distintos: Array) -> void:
	total["iguales"] += iguales
	total["no_se"] += no_se
	total["distintos"] += distintos.size()
	print("%-44s %3d iguales · %3d no se sabe · %d distintos %s" % [nombre, iguales, no_se, distintos.size(), str(distintos.slice(0, 4)) if not distintos.is_empty() else ""])


## Mueve la cámara para que el centro quede en pantalla.
func _mirar(c: Vector2i) -> void:
	main.cam.look_at_point(Vector3(c.x + 0.5, 0, c.y + 0.5))
	main.view.render(1.0, 0.0)


func _puntos(c: Vector2i) -> Array:
	var out := []
	for dy in range(-R, R + 1):
		for dx in range(-R, R + 1):
			var p := _pantalla(c + Vector2i(dx, dy))
			if Rect2(Vector2.ZERO, main.get_viewport().get_visible_rect().size).has_point(p) and not ctrl._over_hud(p):
				out.append(p)
	return out


func _comparar_cursor(nombre: String, c: Vector2i) -> void:
	_mirar(c)
	var ps := _puntos(c)
	# Vivo (sin guardar nada).
	SimHilo.cruza = false
	var vivo := []
	for p: Vector2 in ps:
		vivo.append([ctrl.pick(p), ctrl.pick(p, true), ctrl.cursor_action(p)])
	# Guardado alrededor del mouse, y leído con el «hilo corriendo».
	SimHilo.cruza = true
	ctrl.mouse_override = _pantalla(c)
	ctrl.al_publicar(main.inst)
	SimHilo.simular_corriendo = true
	var iguales := 0
	var no_se := 0
	var distintos := []
	for i in ps.size():
		var p: Vector2 = ps[i]
		ctrl._cursor_ultimo = "¿?"
		var g := [ctrl.pick(p), ctrl.pick(p, true), ctrl.cursor_action(p)]
		if g[0] == Controller.PICK_DUDA or g[1] == Controller.PICK_DUDA or g[2] == "¿?":
			no_se += 1
		elif g == vivo[i]:
			iguales += 1
		else:
			distintos.append([vivo[i], g])
	SimHilo.simular_corriendo = false
	ctrl.mouse_override = Vector2(-1, -1)
	_cuenta("cursor: " + nombre, iguales, no_se, distintos)


func _comparar_obra(tipo: String, c: Vector2i) -> void:
	_mirar(c)
	ctrl.mode = "place"
	ctrl.place_type = tipo
	var ps := _puntos(c)
	SimHilo.cruza = false
	var vivo := []
	for p: Vector2 in ps:
		ctrl._fantasma(p)
		vivo.append([ctrl._ghost.get_meta("tile"), ctrl.fantasma_estado, ctrl.cursor_action(p)])
	SimHilo.cruza = true
	ctrl.mouse_override = _pantalla(c)
	ctrl.al_publicar(main.inst)
	SimHilo.simular_corriendo = true
	var iguales := 0
	var no_se := 0
	var distintos := []
	for i in ps.size():
		var p: Vector2 = ps[i]
		ctrl._ghost.set_meta("tile", Vector2i(-1, -1))
		ctrl.fantasma_estado = "¿?"
		ctrl._fantasma(p)
		var g := [ctrl._ghost.get_meta("tile"), ctrl.fantasma_estado, ctrl.cursor_action(p)]
		if g[1] == "¿?":
			no_se += 1
		elif g == vivo[i]:
			iguales += 1
		else:
			distintos.append([vivo[i], g])
	SimHilo.simular_corriendo = false
	ctrl.mouse_override = Vector2(-1, -1)
	ctrl.mode = ""
	ctrl.place_type = ""
	_cuenta("obra: " + tipo, iguales, no_se, distintos)


func _comparar_trazo(tipo: String, desde: Vector2i, hasta: Vector2i) -> void:
	_mirar(hasta)
	ctrl.mode = "place"
	ctrl.place_type = tipo
	ctrl._line_drag = true
	ctrl.set("_line_start", desde)
	var fines := []
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			fines.append(hasta + Vector2i(dx, dy))
	SimHilo.cruza = false
	var vivo := []
	for f: Vector2i in fines:
		vivo.append(ctrl.plan_linea(ctrl.trazo(f)))
	SimHilo.cruza = true
	ctrl.mouse_override = _pantalla(hasta)
	ctrl.al_publicar(main.inst)
	SimHilo.simular_corriendo = true
	var iguales := 0
	var no_se := 0
	var distintos := []
	for i in fines.size():
		var g: Dictionary = ctrl.plan_linea(ctrl.trazo(fines[i]))
		if g.is_empty():
			no_se += 1
		elif g == vivo[i]:
			iguales += 1
		else:
			distintos.append([fines[i], vivo[i].get("estados"), g.get("estados")])
	# Y el fantasma de todo el trazo, como en el cuadro.
	ctrl.fantasma_estado = "¿?"
	ctrl._fantasma(ctrl.mouse_override)
	SimHilo.simular_corriendo = false
	ctrl.mouse_override = Vector2(-1, -1)
	ctrl._line_drag = false
	ctrl.mode = ""
	ctrl.place_type = ""
	_cuenta("trazo: %s (%d casillas)" % [tipo, ctrl.trazo(hasta).size()], iguales, no_se, distintos)

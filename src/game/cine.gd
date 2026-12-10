class_name Cine
extends Node
## --- trailer (proceso/75) --- Cinemática: una toma del tráiler leída de data/trailer.json.
##
## `godot --path . --write-movie x.png --fixed-fps 30 -- --cine=<toma>` arma la partida o la
## demo de la toma (sus «args» son los mismos de la línea de comandos), adelanta la simulación
## «previo_s» segundos sin dibujar, y después mueve la cámara por sus «claves» (foco, zoom, giro
## e inclinación) con un suavizado. Graba «entrada» + «dur» segundos y sale; los de entrada
## se cortan al editar (tools/trailer.sh). Sin interfaz salvo «hud»: true.
##
## Solo dibuja: lo que toca de la simulación (daño, derrumbe, tropas que marchan) es lo mismo
## que hacen las demos de main.gd, y nunca corre fuera de --cine. src/sim no cambia.

const DATOS := "res://data/trailer.json"

var main: Node
var toma: Dictionary = {}
var _t := 0.0
var _hechas: Array[bool] = []
var _base := Vector2.ZERO
var _fin := false
var _vistas := 0
var _seguido := Vector2.ZERO # el punto que sigue la cámara (toma.seguir), ya suavizado
var _golpes: Array = [] # [tiempo, Vector2] de los golpes recientes (seguir la pelea)


## La toma `id` de los datos (vacía si no está).
static func toma_de(id: String) -> Dictionary:
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATOS))
	if not raw is Dictionary:
		return {}
	for t: Dictionary in (raw as Dictionary).get("tomas", []):
		if str(t.get("id", "")) == id:
			return t
	return {}


## Los argumentos de la toma sobre los de la línea de comandos (gana la toma).
static func args_de(id: String, args: Dictionary) -> Dictionary:
	var t := toma_de(id)
	if t.is_empty():
		push_error("--cine: no hay toma «%s» en %s" % [id, DATOS])
		return args
	var out := args.duplicate()
	for k: String in (t.get("args", {}) as Dictionary):
		out[k] = str(t["args"][k])
	return out


## Adelanta la simulación antes de armar la vista (sin dibujar nada).
static func adelantar(sim: Sim, id: String) -> void:
	var s := float(toma_de(id).get("previo_s", 0))
	var n := int(s * 1000.0 / sim.tick_ms)
	for i in n:
		sim.step()
	if n > 0:
		print("cine: simulados %d ticks (%.0f s)" % [n, s])


## --explorar=SEG [--registro=ruta.jsonl]: juega la partida SEG segundos sin dibujar y anota los
## momentos que sirven para el tráiler: peleas (el lugar con más golpes en cada ventana de 5 s,
## con los tipos que pelean), obras empezadas, edades, sitios sagrados tomados, maravillas y
## edificios que caen. Con eso se eligen el previo_s y el foco de cada toma (proceso/75).
static func explorar(sim: Sim, args: Dictionary) -> void:
	var n := int(float(args["explorar"]) * 1000.0 / sim.tick_ms)
	var ventana := 5000 / sim.tick_ms
	var celdas := {} # celda de 12 casillas → [golpes, x, y, tipos]
	var lineas: PackedStringArray = []
	var t0 := Time.get_ticks_msec()
	var anotar := func(d: Dictionary) -> void:
		d["s"] = snappedf(sim.tick * sim.tick_ms / 1000.0, 0.1)
		lineas.append(JSON.stringify(d))
	for i in n:
		sim.step()
		for ev: Dictionary in sim.events:
			match str(ev.get("t", "")):
				"hit":
					var a: SimEntity = sim.by_id.get(ev["a"])
					var b: SimEntity = sim.by_id.get(ev["b"])
					if a == null or b == null:
						continue
					var k := Vector2i(b.x / 12000, b.y / 12000)
					var c: Array = celdas.get(k, [0, 0, 0, {}])
					c[0] += 1
					c[1] += b.x
					c[2] += b.y
					(c[3] as Dictionary)[a.type] = true
					if b.is_building():
						(c[3] as Dictionary)["→" + b.type] = true
					celdas[k] = c
				"placed", "maravilla_obra":
					var e: SimEntity = sim.by_id.get(ev["id"])
					if e != null:
						anotar.call({"que": "obra" if ev["t"] == "placed" else "maravilla", "tipo": e.type, "jugador": e.owner, "x": e.tx + e.w / 2, "y": e.ty + e.h / 2})
				"age":
					anotar.call({"que": "edad", "jugador": ev["player"], "edad": ev["age"], "hito": ev.get("hito", "")})
				"sitio":
					var e: SimEntity = sim.by_id.get(ev["id"])
					if e != null:
						anotar.call({"que": "sitio", "jugador": ev["player"], "x": e.tx, "y": e.ty})
				"died":
					if int(ev.get("cat", -1)) == SimEntity.Cat.BUILDING:
						anotar.call({"que": "cae", "tipo": ev["type"], "jugador": ev["owner"], "x": int(ev["x"]) / 1000, "y": int(ev["y"]) / 1000})
		if (i + 1) % ventana == 0 and not celdas.is_empty():
			var mejor: Array = []
			for k in celdas:
				if mejor.is_empty() or int(celdas[k][0]) > int(mejor[0]):
					mejor = celdas[k]
			if int(mejor[0]) >= 12:
				anotar.call({"que": "pelea", "golpes": mejor[0], "x": int(mejor[1]) / int(mejor[0]) / 1000, "y": int(mejor[2]) / int(mejor[0]) / 1000, "tipos": (mejor[3] as Dictionary).keys()})
			celdas.clear()
	var ruta := str(args.get("registro", "user://explorar.jsonl"))
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string("\n".join(lineas) + "\n")
	f.close()
	print("explorar: %d ticks en %d ms, %d momentos en %s" % [n, Time.get_ticks_msec() - t0, lineas.size(), ruta])


func setup(p_main: Node, id: String) -> void:
	main = p_main
	toma = toma_de(id)
	_hechas.resize((toma.get("acciones", []) as Array).size())
	_hechas.fill(false)
	_base = _origen(str(toma.get("desde", "base")))
	if toma.has("punto"): # coordenadas del mapa halladas con --explorar
		_base = Vector2(float(toma["punto"][0]), float(toma["punto"][1]))
	_seguido = _base
	if bool(toma.get("sin_ia_local", false)): # el jugador 0 deja de ser la IA: lo mandan las acciones
		main.sim.ais = main.sim.ais.filter(func(ai) -> bool: return int(ai.player) != int(main.local))
	main.cam.edge_pan = false
	main.ctrl.enabled = false
	main.get_viewport().gui_disable_input = true
	if not bool(toma.get("hud", false)):
		for c in main.get_children():
			if c is CanvasLayer:
				(c as CanvasLayer).visible = false
	_camara(0.0)


## Punto de referencia de las claves: la cámara de la demo, la base, la capital, el sitio
## sagrado o la maravilla más cercanos a la base, o el mapa (coordenadas absolutas).
func _origen(desde: String) -> Vector2:
	var sim: Sim = main.sim
	var b: Vector2i = sim.bases[main.local]
	var bv := Vector2(b.x, b.y)
	match desde:
		"mapa":
			return Vector2.ZERO
		"centro":
			return Vector2(sim.map.n / 2.0, sim.map.n / 2.0)
		"demo":
			if sim.has_meta("demo_cam"):
				return sim.get_meta("demo_cam")
			return bv
		"base1":
			return Vector2(sim.bases[1].x, sim.bases[1].y)
		"sitio", "maravilla", "capital", "capital1":
			var mejor := Vector2(-1, -1)
			for e in sim.actives:
				if not e.is_building():
					continue
				var ok := false
				if desde == "sitio":
					ok = e.def.get("sagrado", false)
				elif desde == "maravilla":
					ok = e.def.get("maravilla", false)
				else:
					ok = e.owner == (1 if desde == "capital1" else main.local) and (e.capital or e.type == "centro")
				var c := Vector2(e.tx + e.w / 2.0, e.ty + e.h / 2.0)
				if ok and (mejor.x < 0 or c.distance_to(bv) < mejor.distance_to(bv)):
					mejor = c
			return mejor if mejor.x >= 0 else bv
	return bv


func _process(delta: float) -> void:
	# --- proceso/98 (segunda parte) --- la cámara va en cada cuadro, también con el hilo corriendo;
	# las acciones de la toma (que cambian la simulación) y lo que sigue a las unidades esperan al
	# primer cuadro con la simulación quieta.
	if _fin or main.sim == null:
		return
	var libre := SimHilo.libre()
	_t += delta
	if main.audio != null and main.audio.get("_music") != null:
		main.audio._music.volume_db = -80.0 # la música del tráiler va al editar; quedan los efectos
	var entrada := float(toma.get("entrada", 1.0))
	var tc := _t - entrada
	var acciones: Array = toma.get("acciones", [])
	for i in acciones.size():
		if libre and not _hechas[i] and tc >= float(acciones[i].get("t", 0.0)):
			_hechas[i] = true
			_accion(acciones[i])
	_seguir(delta, tc < 0.0, libre)
	_camara(maxf(0.0, tc))
	_vista(tc)
	if tc >= float(toma.get("dur", 5.0)) + 0.1:
		# Como main.salir() pero sin guardar nada: se calla el audio, unos cuadros y afuera
		# (los cuadros de más se cortan al editar).
		_fin = true
		main.paused = true
		if main.audio != null:
			main.audio.callar()
		for i in 3:
			await get_tree().process_frame
		get_tree().quit(0)


## Golpes de la simulación (main los pasa en cada paso): dónde está la pelea.
func on_events(evs: Array) -> void:
	if not toma.has("seguir"):
		return
	for ev: Dictionary in evs:
		if ev.get("t", "") == "hit":
			var b: SimEntity = main.sim.by_id.get(ev["b"])
			if b != null:
				_golpes.append([_t, Vector2(b.x / 1000.0, b.y / 1000.0)])


## toma.seguir = {que: pelea | tipo | ejercito, tipos: […], jugador, radio, suave}: el punto que
## mira la cámara va detrás de la pelea más cercana, de las unidades de esos tipos o del ejército
## de un jugador, con un retardo suave (suave = segundos de la constante de tiempo). En la entrada
## (lo que después se corta) sigue más rápido, así la toma ya empieza encima de la acción.
func _seguir(dt: float, rapido: bool, libre := true) -> void:
	var sg: Dictionary = toma.get("seguir", {})
	if sg.is_empty():
		return
	var sim: Sim = main.sim
	var radio := float(sg.get("radio", 18.0))
	var obj := _seguido
	var que := str(sg.get("que", "pelea"))
	if que != "pelea" and not libre: # --- proceso/98 (segunda parte) --- el último objetivo visto
		obj = _obj_seguido if _obj_seguido.x != INF else _seguido
		que = ""
	match que:
		"pelea":
			while not _golpes.is_empty() and _t - float(_golpes[0][0]) > 2.5:
				_golpes.pop_front()
			var suma := Vector2.ZERO
			var n := 0
			for g in _golpes:
				if (g[1] as Vector2).distance_to(_seguido) < radio:
					suma += g[1]
					n += 1
			if n >= 3:
				obj = suma / n
		"tipo", "ejercito":
			var tipos: Array = sg.get("tipos", [])
			var pid := int(sg.get("jugador", -1))
			var es := func(e: SimEntity) -> bool:
				if not e.is_unit() or not e.alive or e.inside >= 0 or (e.fn == "civil" and not tipos.has(e.type)):
					return false
				if pid >= 0 and e.owner != pid:
					return false
				return tipos.is_empty() or tipos.has(e.type)
			var cerca: SimEntity = null
			var dc := INF
			for e in sim.actives:
				if es.call(e):
					var d := Vector2(e.x / 1000.0, e.y / 1000.0).distance_to(_seguido)
					if d < dc:
						dc = d
						cerca = e
			if cerca != null:
				var c0 := Vector2(cerca.x / 1000.0, cerca.y / 1000.0)
				var suma := Vector2.ZERO
				var n := 0
				for e in sim.actives:
					if es.call(e) and Vector2(e.x / 1000.0, e.y / 1000.0).distance_to(c0) < float(sg.get("grupo", 8.0)):
						suma += Vector2(e.x / 1000.0, e.y / 1000.0)
						n += 1
				obj = suma / n
	if que != "":
		_obj_seguido = obj
	var tau := 0.3 if rapido else float(sg.get("suave", 1.2))
	_seguido = suave(_seguido, obj, dt, tau)


var _obj_seguido := Vector2(INF, INF) # --- proceso/98 (segunda parte) --- (con el hilo corriendo)


## El suavizado de la cámara: va hacia `obj` con constante de tiempo `tau` (segundos). Lo usa
## también la cámara del relator del modo observador (proceso/94).
static func suave(desde: Vector2, obj: Vector2, dt: float, tau: float) -> Vector2:
	return desde + (obj - desde) * (1.0 - exp(-dt / maxf(0.01, tau)))


## --vista=ruta.png (sin --write-movie): tres capturas, al principio, al medio y al final de la
## toma, en ruta_0.png, ruta_1.png y ruta_2.png, para armar la toma sin grabarla entera.
func _vista(tc: float) -> void:
	var args: Dictionary = main._args
	if not args.has("vista") or _vistas > 2:
		return
	if tc < float(toma.get("dur", 5.0)) * _vistas / 2.0:
		return
	var ruta := str(args["vista"]).get_basename() + "_%d.png" % _vistas
	_vistas += 1
	main.get_viewport().get_texture().get_image().save_png(ruta)
	print("cine: vista ", ruta)


## Cámara en el tiempo tc: el tiempo se suaviza entero (arranca y frena despacio) y las
## claves se interpolan en línea entre sí.
func _camara(tc: float) -> void:
	var claves: Array = toma.get("claves", [])
	if claves.is_empty():
		return
	var dur := maxf(0.01, float(toma.get("dur", 5.0)))
	var u := clampf(tc / dur, 0.0, 1.0)
	match str(toma.get("curva", "suave")):
		"suave":
			u = u * u * (3.0 - 2.0 * u)
		"muy_suave":
			u = u * u * u * (u * (u * 6.0 - 15.0) + 10.0)
	var ts := u * dur
	var a: Dictionary = claves[0]
	var b: Dictionary = claves[0]
	for k in claves.size():
		if float(claves[k].get("t", 0.0)) <= ts:
			a = claves[k]
			b = claves[mini(k + 1, claves.size() - 1)]
	var ta := float(a.get("t", 0.0))
	var tb := float(b.get("t", 0.0))
	var f := 0.0 if tb <= ta else clampf((ts - ta) / (tb - ta), 0.0, 1.0)
	var cam: RtsCamera = main.cam
	var fa: Array = a.get("foco", [0, 0])
	var fb: Array = b.get("foco", fa)
	var foco := _seguido + Vector2(lerpf(float(fa[0]), float(fb[0]), f), lerpf(float(fa[1]), float(fb[1]), f))
	cam.zoom = lerpf(float(a.get("zoom", 28.0)), float(b.get("zoom", a.get("zoom", 28.0))), f)
	cam.set("_zoom_target", cam.zoom)
	cam.pitch_deg = lerpf(float(a.get("pitch", 52.0)), float(b.get("pitch", a.get("pitch", 52.0))), f)
	cam.yaw_cine = lerpf(float(a.get("yaw", 45.0)), float(b.get("yaw", a.get("yaw", 45.0))), f)
	cam.look_at_point(Vector3(foco.x, 0, foco.y))


## Lo que pasa durante la toma (en el tiempo de la cámara).
func _accion(a: Dictionary) -> void:
	var sim: Sim = main.sim
	match str(a.get("hacer", "")):
		"pueblo": # la tarjeta i de la elección de pueblo
			var sel := _buscar(main, "SeleccionPueblo")
			if sel != null:
				sel.call("_elegir", int(a.get("i", 0)))
		"seleccionar": # los n del tipo (o de la función: «militar») más cerca del foco, como un clic
			main.ctrl.select_ids(_cercanos(str(a.get("tipo", "")), int(a.get("n", 1))))
		"orden": # clic derecho del jugador en un punto (relativo al foco): mover o atacar
			if a.has("tipo"):
				main.ctrl.select_ids(_cercanos(str(a["tipo"]), int(a.get("n", 1))))
			main.ctrl._right_click(_pantalla(a.get("en", [0, 0])))
		"construir": # aldeanos elegidos, la grilla en «construir» y el fantasma en el punto
			var tipo := str(a.get("tipo", "casa"))
			var costo: Dictionary = sim.dp(main.local).cost_of(tipo, int(sim.players[main.local]["age"]))
			for k in costo:
				sim.players[main.local]["res"][k] = maxi(int(sim.players[main.local]["res"].get(k, 0)), int(costo[k]))
			main.ctrl.select_ids(_cercanos("aldeano", int(a.get("n", 3))))
			main.ctrl.run_command({"kind": "build", "id": tipo, "cost": costo, "locked": ""})
			# El lugar libre más cercano al pedido (así el fantasma sale verde), con el cursor en su centro.
			var en: Array = a.get("en", [0, 0])
			var tam: Array = sim.dp(main.local).edificios[tipo]["tam"]
			var p0 := _seguido + Vector2(float(en[0]), float(en[1]))
			var t0 := Vector2i(int(p0.x - tam[0] / 2.0), int(p0.y - tam[1] / 2.0))
			var libre := t0
			for r in 10:
				var hallado := false
				for dy in range(-r, r + 1):
					for dx in range(-r, r + 1):
						if not hallado and maxi(absi(dx), absi(dy)) == r and sim.can_place(tipo, t0.x + dx, t0.y + dy, main.local):
							libre = Vector2i(t0.x + dx, t0.y + dy)
							hallado = true
				if hallado:
					break
			var c := Vector2(libre.x + tam[0] / 2.0, libre.y + tam[1] / 2.0)
			main.ctrl.mouse_override = main.cam.cam.unproject_position(Vector3(c.x, WorldView.height_at(c.x, c.y), c.y))
			main.ctrl.enabled = true # solo para que el fantasma siga al cursor fijo (la entrada real sigue apagada)
		"colocar": # el clic que pone los cimientos donde está el fantasma
			main.ctrl._place()
			main.ctrl.enabled = false
		"danar", "derribar": # el edificio del tipo más cercano al foco: humo y fuego, o el derrumbe
			var foco := Vector2(main.cam.focus.x, main.cam.focus.z)
			var obj: SimEntity = null
			for e in sim.actives:
				if e.is_building() and e.alive and e.type == str(a.get("tipo", "")) and (obj == null or Vector2(e.x / 1000.0, e.y / 1000.0).distance_to(foco) < Vector2(obj.x / 1000.0, obj.y / 1000.0).distance_to(foco)):
					obj = e
			if obj == null:
				return
			if str(a["hacer"]) == "danar":
				obj.hp = maxi(1, obj.hp_max * int(a.get("pct", 30)) / 100)
			else:
				var n0 := sim.events.size()
				sim._kill(obj)
				var ev: Array = sim.events.slice(n0)
				main.view.on_tick(ev)
				main.audio.on_events(ev)
		"marcha": # tropas en bloque que van a un punto (relativo al origen de la toma)
			var pid := int(a.get("jugador", 0))
			var tipos: Array = a.get("tipos", [])
			var desde: Array = a.get("desde", [0, 0])
			var hacia: Array = a.get("hacia", [0, 0])
			var cols := int(a.get("columnas", 4))
			var ids := []
			for i in int(a.get("n", tipos.size())):
				var tipo := str(tipos[i % tipos.size()])
				if not sim.dp(pid).unidades.has(tipo):
					continue
				var t := sim.map.nearest_free(int(_base.x + float(desde[0])) + (i % cols) * 2, int(_base.y + float(desde[1])) + (i / cols) * 2, 6, pid)
				if t.x >= 0:
					ids.append(sim.spawn_unit(tipo, pid, t.x * 1000 + 500, t.y * 1000 + 500).id)
			sim.push_command({"t": "move", "player": pid, "ids": ids, "x": int((_base.x + float(hacia[0])) * 1000), "y": int((_base.y + float(hacia[1])) * 1000), "amove": bool(a.get("atacar", false))})


## Los n propios del tipo (o «militar»: toda la tropa) más cercanos al foco de la cámara.
func _cercanos(tipo: String, n: int) -> Array[int]:
	var foco := Vector2(main.cam.focus.x, main.cam.focus.z)
	var cands: Array = []
	for e in main.sim.actives:
		if e.owner != main.local or not e.is_unit() or not e.alive:
			continue
		if (tipo == "militar" and e.fn != "civil") or e.type == tipo:
			cands.append([Vector2(e.x / 1000.0, e.y / 1000.0).distance_to(foco), e.id])
	cands.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	var ids: Array[int] = []
	for c in cands.slice(0, n):
		ids.append(int(c[1]))
	return ids


## Posición en la pantalla de un punto del suelo dado relativo al foco de la toma.
func _pantalla(rel: Array) -> Vector2:
	var p := _seguido + Vector2(float(rel[0]), float(rel[1]))
	return main.cam.cam.unproject_position(Vector3(p.x, WorldView.height_at(p.x, p.y), p.y))


func _buscar(n: Node, clase: String) -> Node:
	if n.get_script() != null and (n.get_script() as Script).get_global_name() == clase:
		return n
	for c in n.get_children():
		var r := _buscar(c, clase)
		if r != null:
			return r
	return null

extends SceneTree
## Tiras de cuadros y cuadros por segundo de los efectos de batalla (proceso/124-efectos-de-batalla).
## Solo imagen: los sucesos que se disparan son los de la vista (WorldView.on_tick sin publicar), con
## la cámara del juego; la simulación sigue igual.
##
##   godot --path . -s tools/efectos_batalla_tiras.gd -- --civ=etiopia --terreno=vados --nofog --mute
##         [--escenas=andanada,polvora,carga,asedio,columna,vado] [--efectos_batalla=0] [--sufijo=_antes]
##         [--zoom=28] [--tam=240] [--dir=proceso/124-efectos-de-batalla/capturas/crudo]
##       Una tira por escena (<escena><sufijo>.jpg). Con --efectos_batalla=0, las de «antes».
##   godot --path . -s tools/efectos_batalla_tiras.gd -- --modo=fps --demo=batalla --por_lado=100 --nofog --mute
##         [--graficos=bajo] [--efectos_batalla=0] [--segundos=12]
##       La batalla de 200: cuadros por segundo (mediana y peor décimo) mientras pelean.

var args := {}
var dir := "proceso/124-efectos-de-batalla/capturas/crudo"
var main: Node
var tam := 240
var sim: Sim
var view: WorldView
var _hechos: Array[SimEntity] = []


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	dir = args.get("dir", dir)
	tam = int(args.get("tam", "240"))
	DirAccess.make_dir_recursive_absolute(dir)
	if args.get("modo", "") == "fps":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Graficos.sin_tope = true
	Opciones.solo_lectura = true
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_partida.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _segs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < int(s * 1000.0):
		await process_frame


func _mirar(p: Vector3, zoom: float) -> void:
	main.cam.look_at_point(p)
	main.cam.zoom = zoom
	main.cam.set("_zoom_target", zoom)


func _partida() -> void:
	while main.get("sim") == null or main.get("_cargando") or main.get("view") == null:
		await process_frame
	await _frames(10)
	main.cam.edge_pan = false
	sim = main.sim
	view = main.view
	if args.get("modo", "") == "fps":
		await _fps()
		quit(0)
		return
	sim.ais = []
	if main.has_node("UI"):
		(main.get_node("UI") as CanvasLayer).visible = false
	for esc in str(args.get("escenas", "andanada,polvora,carga,asedio,columna,vado")).split(","):
		if has_method("_e_" + esc):
			print("ESCENA ", esc)
			await call("_e_" + esc)
			_limpiar()
			await _segs(1.0)
	quit(0)


# ---------------------------------------------------------------- ayudas


## Lugar abierto y seco (como tools/estado_edificio_tiras.gd).
func _campo(w: int, h: int, desde := 10) -> Vector2i:
	var c := sim.map.n / 2
	for r in range(desde, sim.map.n / 2 - 14, 2):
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


func _tipo(pid: int, cond: Callable, defecto: String) -> String:
	var dp := sim.dp(pid)
	for k: String in dp.unidades:
		if cond.call(k, dp.unidades[k]):
			return k
	return defecto


func _unidad(tipo: String, pid: int, tx: float, ty: float) -> SimEntity:
	var u := sim.spawn_unit(tipo, pid, int(tx * 1000.0), int(ty * 1000.0))
	_hechos.append(u)
	return u


func _limpiar() -> void:
	for e in _hechos:
		if e.alive:
			sim._kill(e)
			view._on_died(e.id)
	_hechos.clear()


## Un cuadro recortado alrededor de `centro` (un cuadrado de `lado_m` metros de mundo a la vista).
func _cuadro(centro: Vector3, lado_m: float) -> Image:
	await _frames(1)
	var img := root.get_texture().get_image()
	var cam := root.get_camera_3d()
	var c2 := cam.unproject_position(centro)
	var c3 := cam.unproject_position(centro + cam.global_transform.basis.x * lado_m * 0.5)
	var px := maxi(32, int(c2.distance_to(c3) * 2.0))
	var r := Rect2i(int(c2.x) - px / 2, int(c2.y) - px * 3 / 8, px, px * 3 / 4).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	var out := img.get_region(r)
	out.resize(tam, tam * 3 / 4, Image.INTERPOLATE_LANCZOS)
	return out


func _guardar(fila: Array, nombre: String) -> void:
	var hoja := Image.create(fila.size() * tam + (fila.size() - 1) * 3, tam * 3 / 4, false, Image.FORMAT_RGB8)
	hoja.fill(Color("1c1a18"))
	for i in fila.size():
		var im: Image = fila[i]
		im.convert(Image.FORMAT_RGB8)
		hoja.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(i * (tam + 3), 0))
	var ruta := "%s/%s%s.png" % [dir, nombre, str(args.get("sufijo", ""))]
	hoja.save_png(ruta)
	print("TIRA %s" % ruta)


## Cuadros a los `tiempos` (segundos desde ahora); `sucesos`: [segundo, Callable] que se disparan en orden.
func _serie(centro: Vector3, lado_m: float, tiempos: Array, sucesos: Array) -> Array:
	var fila: Array = []
	var t0 := Time.get_ticks_msec()
	var i := 0
	var j := 0
	while i < tiempos.size():
		var t := float(Time.get_ticks_msec() - t0) / 1000.0
		while j < sucesos.size() and t >= float(sucesos[j][0]):
			(sucesos[j][1] as Callable).call()
			j += 1
		if t >= float(tiempos[i]):
			fila.append(await _cuadro(centro, lado_m))
			i += 1
		else:
			await process_frame
	return fila


func _w(x: float, y: float, h := 0.0) -> Vector3:
	return WorldView.to_world(int(x * 1000.0), int(y * 1000.0), h)


# ---------------------------------------------------------------- escenas


## Lluvia de flechas, piedras de honda y boleadoras, de lejos (zoom del juego).
func _e_andanada() -> void:
	var c := _campo(10, 6)
	var tiradores: Array[SimEntity] = []
	for i in 14:
		tiradores.append(_unidad("hondero", 0, c.x - 7.5 + float(i % 3) * 0.8, c.y - 3.0 + float(i / 3) * 1.2))
	var blancos: Array[SimEntity] = []
	for i in 10:
		blancos.append(_unidad("guerrero", 0, c.x + 5.5 + float(i % 2) * 0.9, c.y - 2.5 + float(i / 2) * 1.1))
	var zoom := float(args.get("zoom", "28"))
	_mirar(_w(c.x, c.y), zoom)
	await _segs(1.5)
	var tira := func() -> void:
		for i in tiradores.size():
			var a := tiradores[i]
			var b := blancos[(i * 3) % blancos.size()]
			var clase := "flecha" if i % 3 != 2 else ("piedra" if i % 2 == 0 else "bola")
			var from := _w(a.x / 1000.0, a.y / 1000.0, 0.85)
			var to := _w(b.x / 1000.0, b.y / 1000.0, 0.45)
			view.efectos.tiro(clase, from, to + Vector3(randf_range(-0.4, 0.4), 0, randf_range(-0.4, 0.4)))
	var fila := await _serie(_w(c.x - 1.0, c.y, 0.8), 22.0, [0.12, 0.3, 0.5, 0.75], [[0.0, tira], [0.25, tira]])
	_guardar(fila, "andanada")


## Humo blanco de los arcabuces y del cañón: se queda y se va con el viento.
func _e_polvora() -> void:
	var c := _campo(10, 6)
	var arcab := _tipo(0, func(k: String, _d: Dictionary) -> bool: return k.contains("arcab") or k.contains("espingard") or k.contains("tufang"), "arcabucero")
	var tiradores: Array[SimEntity] = []
	for i in 6:
		tiradores.append(_unidad(arcab, 0, c.x - 5.0, c.y - 2.5 + float(i)))
	var blancos: Array[SimEntity] = []
	for i in 4:
		blancos.append(_unidad("guerrero", 0, c.x + 5.0, c.y - 2.0 + float(i) * 1.3))
	var canon: SimEntity = null
	if sim.dp(0).unidades.has("catapulta"):
		canon = _unidad("catapulta", 0, c.x - 7.5, c.y + 3.5)
	_mirar(_w(c.x, c.y), float(args.get("zoom", "28")))
	await _segs(1.5)
	var salva := func() -> void:
		var evs: Array = []
		for i in tiradores.size():
			evs.append({"t": "hit", "a": tiradores[i].id, "b": blancos[i % blancos.size()].id, "ranged": true})
		view.on_tick(evs, false)
	var bala := func() -> void:
		if canon != null:
			view.on_tick([{"t": "tiro", "a": canon.id, "x": c.x * 1000 + 6000, "y": c.y * 1000 + 3500, "ticks": 6}], false)
	var fila := await _serie(_w(c.x, c.y, 0.8), 20.0, [0.25, 1.2, 2.5, 4.5, 7.0], [[0.0, salva], [0.15, bala], [1.0, salva]])
	_guardar(fila, "polvora")


## Caballería que llega al galope y choca: polvo del galope, de la carga y de los que caen.
func _e_carga() -> void:
	var c := _campo(12, 6)
	var jin := _tipo(0, func(_k: String, d: Dictionary) -> bool: return d.get("montado", false) and d.get("funcion", "") != "civil", "jinete")
	var jinetes: Array[SimEntity] = []
	for i in 6:
		jinetes.append(_unidad(jin, 0, c.x - 11.0 + float(i % 2), c.y - 2.5 + float(i)))
	var fila_pie: Array[SimEntity] = []
	for i in 6:
		fila_pie.append(_unidad("lancero", 1, c.x + 2.0, c.y - 2.5 + float(i)))
	_mirar(_w(c.x - 3.0, c.y), float(args.get("zoom", "28")))
	await _segs(1.0)
	var ids: Array = jinetes.map(func(e: SimEntity) -> int: return e.id)
	var ir := func() -> void:
		sim.push_command({"t": "move", "player": 0, "ids": ids, "x": (c.x + 1) * 1000, "y": c.y * 1000})
	var choca := func() -> void:
		var evs: Array = []
		for i in jinetes.size():
			var j := jinetes[i]
			evs.append({"t": "carga", "a": j.id, "b": fila_pie[i].id, "x": j.x, "y": j.y, "r": 600})
		view.on_tick(evs, false)
	var caen := func() -> void:
		for i in [1, 4]:
			var e := fila_pie[i]
			if e.alive:
				sim._kill(e)
				view._on_died(e.id)
	var fila := await _serie(_w(c.x - 3.5, c.y, 0.5), 22.0, [0.9, 1.8, 2.5, 3.1, 4.0], [[0.0, ir], [2.2, choca], [2.5, caen]])
	_guardar(fila, "carga")


## El asedio que pega en piedra (esquirlas) y el ariete en madera (astillas).
func _e_asedio() -> void:
	var c := _campo(10, 7, 30) # lejos de las escenas de antes (el humo que queda)
	var torre_t := "torre" if sim.dp(1).edificios.has("torre") else "casa"
	var t := sim.spawn_building(torre_t, 1, c.x + 2, c.y - 2, true)
	var casa := sim.spawn_building(sim.dp(1).civ.get("casa", "casa"), 1, c.x + 2, c.y + 2, true)
	print("ASEDIO ", torre_t, " ", t.type, " (", t.tx, ",", t.ty, ") casa ", casa.type, " (", casa.tx, ",", casa.ty, ") material ", EfectosCombate.material_golpe(null, "", t), "/", EfectosCombate.material_golpe(null, "", casa))
	_hechos.append(t)
	_hechos.append(casa)
	var piezas: Array[SimEntity] = []
	for i in 2:
		piezas.append(_unidad("catapulta" if sim.dp(0).unidades.has("catapulta") else "hondero", 0, c.x - 4.0, c.y - 2.5 + float(i)))
	var ariete: SimEntity = null
	if sim.dp(0).unidades.has("ariete"):
		ariete = _unidad("ariete", 0, c.x + 0.8, c.y + 2.8)
	_mirar(_w(c.x, c.y), float(args.get("zoom", "28")))
	await _segs(2.0)
	var tiro := func() -> void:
		var evs: Array = []
		for p in piezas:
			evs.append({"t": "hit", "a": p.id, "b": t.id, "ranged": true})
		view.on_tick(evs, false)
	var golpe := func() -> void:
		if ariete != null:
			view.on_tick([{"t": "hit", "a": ariete.id, "b": casa.id, "ranged": false}], false)
	var fila := await _serie(_w(c.x + 1.5, c.y + 0.5, 0.8), 13.0, [0.3, 0.5, 0.7, 0.95, 1.3], [[0.0, tiro], [0.2, golpe], [0.4, tiro], [0.45, golpe], [0.7, golpe]])
	_guardar(fila, "asedio")


## La columna de humo del edificio que arde, del zoom del juego hacia afuera.
func _e_columna() -> void:
	var c := _campo(8, 8)
	var e := sim.spawn_building(sim.dp(1).civ.get("casa", "casa"), 1, c.x, c.y, true)
	e.hp = maxi(1, e.hp_max * 18 / 100)
	_hechos.append(e)
	var centro := Vector3(e.x / 1000.0, 0.0, e.y / 1000.0)
	_mirar(centro, 28.0)
	await _segs(9.0)
	var fila: Array = []
	for z: float in [28.0, 40.0, 55.0, 70.0]:
		_mirar(centro, z)
		await _segs(0.6)
		fila.append(await _cuadro(centro + Vector3(0, 2.0, 0), z * 0.75))
	print("COLUMNA ", EstadoEdificio.activos())
	_guardar(fila, "columna")


## Un grupo que cruza el vado: salpicaduras.
func _e_vado() -> void:
	var n := sim.map.n
	var mejor := Vector2i(-1, -1)
	var eje := Vector2i(1, 0)
	var c0 := Vector2i(n / 2, n / 2)
	var dmin := 1 << 30
	for ty in range(4, n - 4):
		for tx in range(4, n - 4):
			var i := ty * n + tx
			if not sim.map.is_water(tx, ty) or sim.map.water[i] == 1:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
				var a := Vector2i(tx, ty) - d * 4
				var b := Vector2i(tx, ty) + d * 4
				if sim.map.is_water(a.x, a.y) or sim.map.is_water(b.x, b.y):
					continue
				var dd := (Vector2i(tx, ty) - c0).length_squared()
				if dd < dmin:
					dmin = dd
					mejor = Vector2i(tx, ty)
					eje = d
	if mejor.x < 0:
		print("VADO: el mapa no tiene vado")
		return
	var desde := mejor - eje * 4
	var hasta := mejor + eje * 5
	var grupo: Array = []
	var jin := _tipo(0, func(_k: String, d: Dictionary) -> bool: return d.get("montado", false) and d.get("funcion", "") != "civil", "jinete")
	for i in 8:
		var lado := Vector2(eje.y, eje.x) * (float(i % 4) - 1.5) * 0.7
		var u := _unidad(jin if i < 3 else "lancero", 0, desde.x + 0.5 + lado.x - eje.x * float(i / 4), desde.y + 0.5 + lado.y - eje.y * float(i / 4))
		grupo.append(u.id)
	var centro := _w(mejor.x + 0.5, mejor.y + 0.5, 0.2)
	_mirar(centro, float(args.get("zoom", "28")))
	await _segs(1.0)
	var ir := func() -> void:
		sim.push_command({"t": "move", "player": 0, "ids": grupo, "x": hasta.x * 1000 + 500, "y": hasta.y * 1000 + 500})
	var fila := await _serie(centro, 16.0, [1.5, 2.6, 3.6, 4.6, 5.6], [[0.0, ir]])
	_guardar(fila, "vado")


## Elefantes que pisan (Ayutthaya y Birmanos): polvo al andar y el pisotón.
func _e_elefante() -> void:
	var c := _campo(12, 6)
	var ele := _tipo(0, func(_k: String, d: Dictionary) -> bool: return d.get("elefante", false), "")
	if ele == "":
		print("ELEFANTE: el pueblo no tiene")
		return
	var ids: Array = []
	var eles: Array[SimEntity] = []
	for i in 3:
		var u := _unidad(ele, 0, c.x - 9.0, c.y - 2.0 + float(i) * 2.0)
		ids.append(u.id)
		eles.append(u)
	_mirar(_w(c.x - 3.0, c.y), float(args.get("zoom", "28")))
	await _segs(1.0)
	var ir := func() -> void:
		sim.push_command({"t": "move", "player": 0, "ids": ids, "x": (c.x + 2) * 1000, "y": c.y * 1000})
	var pisa := func() -> void:
		var evs: Array = []
		for e in eles:
			evs.append({"t": "pisoton", "a": e.id, "x": e.x, "y": e.y, "r": 1200})
		view.on_tick(evs, false)
	var fila := await _serie(_w(c.x - 3.5, c.y, 0.5), 22.0, [1.0, 2.0, 3.0, 3.6, 4.4], [[0.0, ir], [3.2, pisa]])
	_guardar(fila, "elefante")


# ---------------------------------------------------------------- cuadros por segundo


func _fps() -> void:
	var dc: Variant = sim.get_meta("demo_cam") if sim.has_meta("demo_cam") else null
	if dc != null:
		_mirar(Vector3((dc as Vector2).x, 0, (dc as Vector2).y), float(args.get("zoom", "28")))
	await _segs(float(args.get("espera", "6")))
	var dts: Array[float] = []
	var t0 := Time.get_ticks_usec()
	var seg := float(args.get("segundos", "12"))
	var antes := t0
	while Time.get_ticks_usec() - t0 < int(seg * 1e6):
		await process_frame
		var ahora := Time.get_ticks_usec()
		dts.append(float(ahora - antes) / 1000.0)
		antes = ahora
	dts.sort()
	var med := dts[dts.size() / 2]
	var p90 := dts[int(dts.size() * 0.9)]
	var vivos := 0
	for e in sim.all_units():
		if e.alive:
			vivos += 1
	print("FPS_BATALLA mediana %.1f fps (%.1f ms) · peor décimo %.1f fps · %d cuadros · %d unidades vivas · efectos_batalla=%s · graficos=%s · partículas combate %d · emisores batalla %d · polvo %s" % [
		1000.0 / med, med, 1000.0 / p90, dts.size(), vivos, "no" if EfectosBatalla.forzar_apagado else "si", str(args.get("graficos", "-")),
		view.efectos.particulas_vivas(), view.efectos.batalla.emisores(), str(view.efectos.batalla.cuenta)])

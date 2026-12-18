extends SceneTree
## Combate y niebla que se ven (proceso/72-combate-y-niebla). Solo la vista: no toca la simulación.
## 1. Niebla con memoria: un edificio enemigo levantado donde no mirabas no aparece; visto una vez, queda
##    como recuerdo; si cae sin que lo veas, sigue como fantasma hasta que volvés a ver el lugar.
## 2. Efectos con reserva: una ráfaga de golpes y tiros no pasa el tope de partículas ni de tiros de la
##    calidad elegida, y los nodos de los tiros se reusan (no crece la escena).
## 3. Clase del tiro y material del golpe salen de data/vista_combate.json.
## Uso: godot --headless --path . -s tests/combate_vista.gd

var fails := 0


func _check(ok: bool, msg: String) -> void:
	print(("ok    " if ok else "FALLA ") + msg)
	if not ok:
		fails += 1


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var s := Sim.new(11, 2, null, {"civs": ["guaranies", "etiopia"]})
	var view := WorldView.new()
	root.add_child(view)
	view.setup(s, 0)
	view.fog_on = true
	# Una casa enemiga en lo explorado que no se ve.
	var b := s.bases[1]
	var casa := s.spawn_building("casa", 1, b.x + 6, b.y + 6, true)
	_fijar(s, casa, 1)
	view.on_tick([])
	_check(view.fog_state(casa) == 0, "edificio enemigo nunca visto: no sale en la niebla (estado %d)" % view.fog_state(casa))
	_fijar(s, casa, 2)
	_check(view.fog_state(casa) == 2, "a la vista: se ve")
	_fijar(s, casa, 1)
	_check(view.fog_state(casa) == 1, "ya visto y fuera de la vista: queda como recuerdo")
	# Desde proceso/79 los edificios se actualizan en el tick (`on_tick` → `_tick_edificio`), no en
	# cada cuadro: la niebla solo cambia con un tick, así que la prueba lo pasa como el juego.
	view.on_tick([])
	view.render(1.0, 0.016)
	var v: Dictionary = view.visuals.get(casa.id, {})
	_check(not v.is_empty() and (v["node"] as Node3D).visible, "el recuerdo se dibuja")
	# Cae sin que se vea: queda el fantasma.
	view.on_tick([{"t": "died", "id": casa.id, "owner": 1, "type": "casa", "cat": SimEntity.Cat.BUILDING, "by": -1, "x": casa.x, "y": casa.y}])
	_check(view.fantasmas().size() == 1, "cayó en la niebla: queda como fantasma (%d)" % view.fantasmas().size())
	_fijar(s, casa, 2)
	view.set("_fog_t", 0.0)
	view.set("_fog_tick", -1)
	view.render(1.0, 0.016)
	_check(view.fantasmas().is_empty(), "al volver a ver el lugar, el fantasma se va")
	# Lo propio y lo neutral no se esconden.
	var mia := s.spawn_building("casa", 0, s.bases[0].x + 6, s.bases[0].y + 6, true)
	_fijar(s, mia, 1)
	_check(view.fog_state(mia) == 2, "lo propio se ve siempre")

	# 2. Reservas.
	var ef := view.efectos
	Opciones.efectos_calidad = "baja"
	for i in 400:
		ef.golpe(Vector3(10, 1, 10), ["metal", "madera", "cuerpo", "piedra"][i % 4], Vector3.FORWARD)
	ef.paso(0.016, null)
	var tope_baja := int(EfectosCombate.calidad().get("max_particulas", 160))
	_check(ef.particulas_vivas() <= tope_baja, "calidad baja: %d partículas vivas (tope %d)" % [ef.particulas_vivas(), tope_baja])
	Opciones.efectos_calidad = "alta"
	for i in 400:
		ef.tiro(["flecha", "jabalina", "piedra", "bala", "asedio"][i % 5], Vector3(5, 1, 5), Vector3(12, 0.5, 9))
	var tope_tiros := int(EfectosCombate.cfg()["proyectiles"]["max_vivos"]["alta"])
	_check(ef.tiros_vivos() <= tope_tiros, "ráfaga de 400 tiros: %d en el aire (tope %d)" % [ef.tiros_vivos(), tope_tiros])
	for i in 120:
		ef.paso(0.05, null)
	_check(ef.tiros_vivos() == 0, "los tiros llegan y vuelven a la reserva")
	var hijos := 0
	for vuelta in 2: # la primera ráfaga llena la reserva de flechas; la segunda la reusa
		hijos = ef.get_child_count()
		for i in 100:
			ef.tiro("flecha", Vector3(5, 1, 5), Vector3(12, 0.5, 9))
		for i in 60:
			ef.paso(0.05, null)
	_check(ef.get_child_count() == hijos, "otra ráfaga igual reusa los nodos (%d → %d)" % [hijos, ef.get_child_count()])
	_check(int(ef.cuenta.get("humo", 0)) > 0, "la bala echa humo")

	# 3. Datos.
	var arquero := s.spawn_unit("hondero", 0, 5000, 5000)
	_check(EfectosCombate.clase_tiro(arquero, "honda") == "piedra", "honda → piedra")
	_check(EfectosCombate.clase_tiro(arquero, "arcabuz") == "bala", "arcabuz → bala")
	_check(EfectosCombate.clase_tiro(mia, "") == "flecha", "edificio → flecha")
	_check(EfectosCombate.material_golpe(arquero, "espada", arquero) == "metal", "espada → metal")
	_check(EfectosCombate.material_golpe(arquero, "", mia) in ["madera", "piedra"], "contra un edificio → su material")

	# 4. --- proceso/124 --- Efectos de batalla: reservas fijas de GPUParticles3D, pólvora, esquirlas,
	#    polvo de la caída, calidad baja y la columna de humo.
	var bt := ef.batalla
	_check(bt != null and bt.emisores() > 0, "efectos de batalla: reservas armadas (%d emisores)" % (bt.emisores() if bt != null else 0))
	var antes := bt.emisores()
	var clases: Array = (EfectosBatalla.cfg().get("clases", {}) as Dictionary).keys()
	for i in 300:
		bt.emitir(str(clases[i % clases.size()]), Vector3(10, 0.2, 10), Vector3.FORWARD)
	_check(bt.emisores() == antes, "300 tandas no crean emisores (%d → %d)" % [antes, bt.emisores()])
	var res_alta: Dictionary = EfectosBatalla.cfg()["calidad"]["alta"]["reservas"]
	_check(bt.vivos("polvora") <= int(res_alta["polvora"]), "pólvora: a lo sumo %d emisores ocupados (%d)" % [int(res_alta["polvora"]), bt.vivos("polvora")])
	var p0 := int(bt.cuenta.get("polvora", 0))
	ef.tiro("bala", Vector3(5, 1, 5), Vector3(12, 0.5, 9))
	_check(int(bt.cuenta.get("polvora", 0)) == p0 + 1, "el arcabuz echa el humo blanco que se queda")
	var e0 := int(bt.cuenta.get("esquirlas_piedra", 0))
	ef.tiro("asedio", Vector3(5, 1, 5), Vector3(12, 0.5, 9), -1.0, -1.0, false, -1, null, "piedra")
	for i in 60:
		ef.paso(0.05, null)
	_check(int(bt.cuenta.get("esquirlas_piedra", 0)) == e0 + 1, "el asedio que pega en piedra salta en esquirlas")
	_check(int(ef.cuenta.get("tiro_canon", 0)) == 0, "la piedra del asedio no es la bala del cañón")
	var c0 := int(bt.cuenta.get("polvora", 0))
	ef.tiro("canon", Vector3(5, 1, 5), Vector3(14, 0.5, 9))
	_check(int(bt.cuenta.get("polvora", 0)) == c0 + 1, "el cañón echa humo de pólvora")
	var k0 := int(bt.cuenta.get("polvo_caida", 0))
	ef.baja(Vector3(8, 0, 8), false, false)
	_check(int(bt.cuenta.get("polvo_caida", 0)) == k0, "el polvo de la caída espera a que el cuerpo toque el suelo")
	for i in 20:
		ef.paso(0.05, null)
	_check(int(bt.cuenta.get("polvo_caida", 0)) == k0 + 1, "y después sale")
	Opciones.efectos_calidad = "baja"
	var res_baja: Dictionary = EfectosBatalla.cfg()["calidad"]["baja"]["reservas"]
	var usados := {}
	for p: Node in bt.get_children(): # sin ventana las tandas no terminan solas
		(p as GPUParticles3D).emitting = false
	for i in 50:
		bt.emitir("polvo_choque", Vector3(10, 0.2, 10))
	for p: Node in bt.get_children():
		if p.name.begins_with("polvo_choque") and (p as GPUParticles3D).emitting:
			usados[p.name] = true
	_check(usados.size() <= int(res_baja["polvo_choque"]), "calidad baja: el choque usa %d emisores (tope %d)" % [usados.size(), int(res_baja["polvo_choque"])])
	Opciones.efectos_calidad = "alta"
	var col := EfectosBatalla.columna(Vector3(3, 2, 3), 2.0)
	_check(col is GPUParticles3D and not col.one_shot and col.visibility_aabb.size.y >= 10.0, "la columna de humo del incendio es alta y continua")
	col.free()
	EfectosBatalla.forzar_apagado = true
	_check(not bt.emitir("polvora", Vector3.ZERO), "--efectos_batalla=0: no sale nada")
	EfectosBatalla.forzar_apagado = false

	view.queue_free()
	print("RESULTADO: ", "OK" if fails == 0 else "%d FALLAS" % fails)
	quit(1 if fails > 0 else 0)


## Pone todas las casillas del edificio en `st` (0, 1 o 2) para el jugador 0.
func _fijar(s: Sim, e: SimEntity, st: int) -> void:
	var g: PackedByteArray = s.fog.grids[0]
	for yy in range(e.ty - 1, e.ty + e.h + 1):
		for xx in range(e.tx - 1, e.tx + e.w + 1):
			if xx >= 0 and yy >= 0 and xx < s.map.n and yy < s.map.n:
				g[yy * s.map.n + xx] = st
	s.fog.grids[0] = g


func _finalize() -> void:
	Sim.soltar_todas()

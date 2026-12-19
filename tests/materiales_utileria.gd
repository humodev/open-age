extends SceneTree
## --- materiales (proceso/93-materiales-y-sonido) --- Los edificios locales de los seis pueblos llevan
## el material con capas (edificio_material.gdshader) y la utilería de su papel; las reglas de los
## historiadores se cumplen en las listas (sin carreta fuera de Ayutthaya y Birmania, sin batata fuera
## de América, batán y no mortero en los Andes, Etiopía y los mapuches); con el nivel 0 no hay nada.
## Solo imagen: no toca la simulación.
## Uso: godot --headless --path . -s tests/materiales_utileria.gd

const CIVS := ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
var fails := 0


func _check(ok: bool, msg: String) -> void:
	print(("OK    " if ok else "FALLA ") + msg)
	if not ok:
		fails += 1


func _init() -> void:
	_run.call_deferred()


func _shader_de(n: Node) -> int:
	var k := 0
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i)
			if m is ShaderMaterial and (m as ShaderMaterial).shader != null and (m as ShaderMaterial).shader.resource_path.ends_with("edificio_material.gdshader"):
				k += 1
	for c in n.get_children():
		k += _shader_de(c)
	return k


func _run() -> void:
	# 1. Reglas en las listas.
	for civ: String in ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "adal", "chankas", "tupies"]:
		for tipo: String in Utileria.cfg()["por_papel"]:
			var l := Utileria.lista(tipo, civ)
			if l.has("carreta"):
				_check(false, "%s/%s: carreta fuera de Ayutthaya y Birmania" % [civ, tipo])
			if civ in ["etiopia", "palmares", "adal"]:
				if l.has("batatas"):
					_check(false, "%s/%s: batata fuera de América" % [civ, tipo])
			if civ in ["tawantinsuyu", "chankas", "etiopia", "adal", "mapuches"] and l.has("mortero"):
				_check(false, "%s/%s: mortero donde va batán" % [civ, tipo])
	_check(Utileria.lista("almacen_alimento", "ayutthaya").has("carreta"), "Ayutthaya: carreta de bueyes en el almacén")
	_check(Utileria.lista("casa", "tawantinsuyu").has("batan"), "Tawantinsuyu: batán en la casa")
	_check(Utileria.lista("casa", "guaranies").has("mortero"), "guaraníes: mortero (angu'a) en la casa")
	# Teja solo donde la hubo.
	for p: String in MaterialEdificio.cfg()["por_prefijo"]:
		var cl: Dictionary = MaterialEdificio.cfg()["por_prefijo"][p]
		if cl.get("techo", "") == "teja" or cl.get("muro", "") == "teja":
			_check(p.contains("ayutthaya") or p.contains("colonial") or p.contains("mision") or p.contains("tava"), "teja solo en Ayutthaya, misiones y lo colonial: %s" % p)
	# 2. Edificios armados en la vista: material y utilería.
	for civ: String in CIVS:
		var s := Sim.new(7, 2, null, {"civs": [civ, "mapuches"]})
		var view := WorldView.new()
		root.add_child(view)
		view.setup(s, 0)
		var b := s.bases[0]
		var casa := s.spawn_building("casa", 0, b.x + 6, b.y + 6, true)
		view.on_tick([])
		view.render(1.0, 0.016)
		var vc: Dictionary = view.visuals.get(casa.id, {})
		var nodo: Node3D = vc.get("node")
		_check(nodo != null, "%s: la casa tiene nodo" % civ)
		if nodo == null:
			continue
		var modelo := view._modelo_de(0, "casa")
		var con_mat := modelo.begins_with("local/") and not MaterialEdificio.clases_de(modelo).is_empty()
		if con_mat:
			_check(_shader_de(nodo) > 0, "%s: %s con el material de capas (%s)" % [civ, modelo, MaterialEdificio.clases_de(modelo)])
		var ut := nodo.find_child("Utileria", true, false) as MeshInstance3D
		_check(ut != null and ut.mesh != null and ut.mesh.get_surface_count() == 1, "%s: la casa tiene su utilería (una malla)" % civ)
		if ut != null:
			_check(ut.visibility_range_end > 0.0, "%s: la utilería se deja de dibujar lejos (%.0f)" % [civ, ut.visibility_range_end])
		view.queue_free()
		await process_frame
		s.soltar() # --- proceso/104 --- una partida por pueblo: sin esto quedan todas vivas
	# 3. Nivel 0: nada.
	Utileria.calidad(0)
	MaterialEdificio.calidad(0)
	var s0 := Sim.new(7, 2, null, {"civs": ["etiopia", "mapuches"]})
	var v0 := WorldView.new()
	root.add_child(v0)
	v0.setup(s0, 0)
	var c0 := s0.spawn_building("casa", 0, s0.bases[0].x + 6, s0.bases[0].y + 6, true)
	v0.on_tick([])
	var n0: Node3D = v0.visuals.get(c0.id, {}).get("node")
	_check(n0 != null and n0.find_child("Utileria", true, false) == null and _shader_de(n0) == 0, "nivel 0: sin utilería ni capas")
	Utileria.calidad(3)
	MaterialEdificio.calidad(2)
	await _por_edad()
	print("RESULTADO: ", "OK" if fails == 0 else "%d FALLAS" % fails)
	quit(1 if fails > 0 else 0)


## --- proceso/125-base-por-edad-y-vida --- La base que crece por edad: las reglas en las listas de
## cada edad, los materiales de la III y la IV, y en la vista la utilería que se suma, la plaza del
## centro, los estandartes de los hitos y la vida ambiente (con su nivel).
func _por_edad() -> void:
	for civ: String in ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "adal", "chankas", "tupies", "ayutthaya", "birmanos"]:
		for ed in [2, 3, 4]:
			for tipo: String in Utileria.cfg()["por_papel"]:
				var l := Utileria.lista_edad(tipo, civ, ed)
				if l.has("carreta") and not civ in ["ayutthaya", "birmanos"]:
					_check(false, "%s/%s edad %d: carreta fuera de Ayutthaya y Birmania" % [civ, tipo, ed])
				if l.has("tendedero") and civ in ["tawantinsuyu", "chankas", "mapuches", "guaranies", "tupies"]:
					_check(false, "%s/%s edad %d: ropa tendida en cuerda donde no va" % [civ, tipo, ed])
				if l.has("cerco_palos") and civ in ["tawantinsuyu", "chankas", "etiopia"]:
					_check(false, "%s/%s edad %d: cerco de palos donde va pirka" % [civ, tipo, ed])
	_check(Utileria.lista_edad("casa", "tawantinsuyu", 4).has("manta"), "Andes: la tela al sol sobre piedras (manta)")
	_check(Utileria.lista_edad("casa", "guaranies", 3).has("hamaca"), "guaraníes: la hamaca entre horcones")
	_check(Utileria.lista_edad("casa", "mapuches", 3).has("telar"), "mapuches: el witral")
	_check(Utileria.lista_edad("mercado", "ayutthaya", 3).has("carreta"), "Ayutthaya: la carreta en el mercado de la III")
	_check(Utileria.lista_edad("casa", "etiopia", 1).is_empty() and Utileria.lista_edad("casa", "etiopia", 4).size() >= 6, "la utilería de la edad se acumula (I: nada; IV: %d)" % Utileria.lista_edad("casa", "etiopia", 4).size())
	# Materiales: la cantería fina solo en lo estatal; la teja nueva solo en Ayutthaya.
	_check(MaterialEdificio.clases_de("local/tawantinsuyu_casa", 4).get("muro") == "piedra_tosca", "Andes: la casa común sigue en pirka en la IV")
	_check(MaterialEdificio.clases_de("local/tawantinsuyu_cuartel", 3).get("muro") == "piedra_ajustada", "Andes: el cuartel en cantería fina desde la III")
	_check(MaterialEdificio.clases_de("local/tawantinsuyu_casa", 4).get("techo") == "paja_nueva", "Andes: la paja renovada en la IV")
	_check(MaterialEdificio.clases_de("local/etiopia_casa", 4).get("muro") == "piedra_cal", "Etiopía: piedra con cal en la IV")
	_check(MaterialEdificio.clases_de("local/etiopia_casa", 1).get("muro") == "barro", "Etiopía: barro en la I")
	_check(MaterialEdificio.clases_de("local/guaranies_mision", 4).get("techo") == "teja", "la misión no cambia con la edad")
	for p: String in MaterialEdificio.cfg()["por_edad"]:
		if p.begins_with("_"):
			continue
		for ed: String in MaterialEdificio.cfg()["por_edad"][p]:
			var cl: Dictionary = MaterialEdificio.cfg()["por_edad"][p][ed]
			if cl.values().has("teja"):
				_check(p.contains("ayutthaya"), "teja nueva solo en Ayutthaya: %s" % p)
			if cl.get("muro", "") == "piedra_ajustada":
				_check(not p.contains("casa"), "cantería fina nunca en la casa común: %s" % p)
	# En la vista: la misma casa en la I y en la IV; el centro con su plaza; el hito con sus estandartes.
	var s := Sim.new(7, 2, null, {"civs": ["tawantinsuyu", "mapuches"]})
	var view := WorldView.new()
	root.add_child(view)
	view.setup(s, 0)
	var b := s.bases[0]
	var casa := s.spawn_building("casa", 0, b.x + 6, b.y + 6, true)
	var hito := s.spawn_building("pukara_mayor", 0, b.x - 8, b.y + 6, true)
	view.on_tick([])
	var tris1 := _tris_utileria(view, casa.id)
	var est1 := _cuenta_nombre(view.visuals[hito.id]["node"], "estandartes_edad")
	var centro_id := -1
	for e in s.all_buildings():
		if e.owner == 0 and e.type == "centro":
			centro_id = e.id
	_check(centro_id >= 0 and _cuenta_nombre(view.visuals[centro_id]["node"], "plaza") == 0, "Andes I: el centro sin losas")
	s.players[0]["age"] = 4
	view.on_tick([])
	var tris4 := _tris_utileria(view, casa.id)
	_check(tris4 > tris1, "la casa suma utilería al llegar a la IV (%d → %d triángulos)" % [tris1, tris4])
	_check(centro_id >= 0 and _cuenta_nombre(view.visuals[centro_id]["node"], "plaza") == 1, "Andes IV: losas alrededor del centro")
	var est4 := _cuenta_nombre(view.visuals[hito.id]["node"], "estandartes_edad")
	_check(est1 == 0 and est4 == 1, "el hito suma estandartes en la IV (%d → %d grupos)" % [est1, est4])
	# --- proceso/130 --- sin bosque de astas: la edad suma a lo más el tope de su papel
	var grupo := _buscar_nombre(view.visuals[hito.id]["node"], "estandartes_edad")
	var tope_h := int((Estandartes.cfg().get("tope_edad", {}) as Dictionary).get("hito", 99))
	_check(grupo != null and grupo.get_child_count() <= tope_h, "el hito de la IV suma %d estandartes (tope %d)" % [grupo.get_child_count() if grupo != null else -1, tope_h])
	# Vida ambiente: está, con su azar propio, y con nivel 0 no pone nada.
	_check(view.vida != null and view.vida.rng.seed == int(VidaAmbiente.cfg().get("semilla", 125)), "vida ambiente con semilla propia")
	VidaAmbiente.calidad(0)
	for i in 3:
		view.render(1.0, 0.05)
		await process_frame
	var c0: Dictionary = view.vida.cuenta()
	_check(int(c0["aves"]) == 0 and int(c0["humo"]) == 0 and int(c0["corral"]) == 0, "vida en nivel 0: nada (%s)" % c0)
	VidaAmbiente.calidad(3)
	# --- proceso/130 --- humo en algunas casas y a ratos, no en todas
	var prendidos := 0
	for id in 300:
		prendidos += 1 if view.vida._fogon_prendido(id) else 0
	_check(prendidos > 0 and prendidos < 100, "fogones prendidos: %d de 300 casas (una de cada tres, a ratos)" % prendidos)
	view.queue_free()
	await process_frame
	s.soltar()


func _tris_utileria(view: WorldView, id: int) -> int:
	var n: Node3D = view.visuals.get(id, {}).get("struct") # el cuerpo de ahora (el viejo se está yendo)
	if n == null:
		return 0
	var ut := n.find_child("Utileria", true, false) as MeshInstance3D
	if ut == null or ut.mesh == null:
		return 0
	return (ut.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3


func _cuenta_nombre(n: Node, nombre: String) -> int:
	var k := 1 if String(n.name).begins_with(nombre) and not n.is_queued_for_deletion() else 0
	for c in n.get_children():
		k += _cuenta_nombre(c, nombre)
	return k


## --- proceso/130 --- El primer nodo de `n` hacia adentro que se llama `nombre`, o null.
func _buscar_nombre(n: Node, nombre: String) -> Node:
	if n.is_queued_for_deletion():
		return null
	if String(n.name).begins_with(nombre):
		return n
	for c in n.get_children():
		var r := _buscar_nombre(c, nombre)
		if r != null:
			return r
	return null

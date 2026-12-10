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
	print("RESULTADO: ", "OK" if fails == 0 else "%d FALLAS" % fails)
	quit(1 if fails > 0 else 0)

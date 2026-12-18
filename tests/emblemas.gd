extends SceneTree
## --- proceso/121-estandartes-y-emblema --- Los estandartes de tela y el emblema del jugador: la lista de
## emblemas (12 a 20, cada uno con su SVG y su celda en la hoja), el reparto por la semilla sin repetir,
## lo elegido gana, las telas de los seis pueblos, las piezas de Blender con su tela, el emblema en los
## argumentos de la partida y en la sala de red (validación). Solo imagen: no toca la simulación.
## Uso: godot --headless --path . -s tests/emblemas.gd

const CIVS := ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
var fails := 0


func _check(ok: bool, msg: String) -> void:
	print(("OK    " if ok else "FALLA ") + msg)
	if not ok:
		fails += 1


func _init() -> void:
	# 1. La lista y la hoja.
	var n := Emblemas.cantidad()
	_check(n >= 12 and n <= 20, "entre 12 y 20 emblemas (%d)" % n)
	var g := Emblemas.grilla()
	_check(n <= int(g.x * g.y), "la hoja tiene lugar para todos (%dx%d)" % [int(g.x), int(g.y)])
	_check(Emblemas.hoja() != null, "la hoja de emblemas carga")
	if Emblemas.hoja() != null:
		_check(Emblemas.hoja().get_width() == int(g.x) * 128 and Emblemas.hoja().get_height() == int(g.y) * 128, "celdas de 128")
	var ids := {}
	for e: Dictionary in Emblemas.lista():
		var id := str(e.get("id", ""))
		_check(id != "" and not ids.has(id), "emblema %s con id único" % id)
		ids[id] = true
		_check(FileAccess.file_exists("res://assets/generados/estandartes/emblemas/%s.svg" % id), "%s: su SVG" % id)
		_check(str(e.get("nombre", "")) != "" and str(e.get("nota", "")) != "", "%s: nombre y nota de los historiadores" % id)
		for prohibida in ["chakana", "inti", "kultrun", "wünelfe", "dikenga", "loto", "cruz"]:
			_check(id != prohibida, "%s: nada sagrado como emblema" % id)
	for i in n:
		_check(Emblemas.icono(i) != null, "%s: su ícono" % Emblemas.nombre(i))
	# 2. El reparto: de la semilla y sin repetir; lo elegido gana; los neutrales sin emblema.
	Emblemas.elegidos = []
	for semilla in [1, 112, 9999]:
		Emblemas.semilla = semilla
		var vistos := {}
		for pid in 8:
			var e := Emblemas.de(pid)
			_check(e >= 0 and e < n and not vistos.has(e), "semilla %d, jugador %d: emblema %d sin repetir" % [semilla, pid, e])
			vistos[e] = true
	Emblemas.semilla = 112
	var a := Emblemas.de(1)
	Emblemas.elegidos = [a, -1]
	_check(Emblemas.de(0) == a, "lo elegido gana")
	_check(Emblemas.de(1) != a, "el de la semilla no repite el elegido")
	_check(Emblemas.de(-1) == -1, "los neutrales sin emblema")
	_check(Emblemas.desde_args("3,-1") == [3, -1] and Emblemas.desde_args([2.0, 5]) == [2, 5], "desde los argumentos")
	Emblemas.elegidos = []
	# 3. Las telas y las piezas.
	for civ: String in CIVS:
		_check(Estandartes.tela(civ) == civ, "%s: tiene su tela" % civ)
		var m := Estandartes.material_tela(civ, false)
		_check(m.get_shader_parameter("tela") != null and m.get_shader_parameter("mascara") != null, "%s: tela y máscara cargan" % civ)
	_check(Estandartes.tela("castilla") == "_comun", "los rivales de la IA, la tela común")
	for pz in ["colgante", "pendon", "bandera"]:
		var mesh := Estandartes._malla(pz)
		_check(mesh != null, "pieza %s en estandartes.glb" % pz)
		if mesh != null:
			var hay_tela := false
			for i in mesh.get_surface_count():
				var mt := mesh.surface_get_material(i)
				if mt != null and mt.resource_name == "tela":
					hay_tela = true
					var arr := mesh.surface_get_arrays(i)
					_check(arr[Mesh.ARRAY_TEX_UV] != null and (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() > 0, "%s: la tela con UV" % pz)
			_check(hay_tela, "%s: tiene tela" % pz)
		var mi := Estandartes.pieza(pz, "etiopia", "etiopia", Color.RED, 3, 0.0)
		_check(mi != null and int(mi.get_instance_shader_parameter("emblema")) == 3, "%s: lleva el emblema por instancia" % pz)
		if mi != null:
			mi.free()
	_check(not Senales.cfg()["papeles"]["centro"]["senales"].any(func(s: Dictionary) -> bool: return s["senal"] == "mastil"), "el centro ya no lleva el mástil suelto (C-163)")
	# 4. En la partida: los argumentos y la red.
	var pc := PartidaConfig.defecto()
	pc["jugadores"][0]["emblema"] = 5
	pc["jugadores"][1]["emblema"] = -1
	var args := PartidaConfig.a_args(pc)
	_check(args.has("emblemas") and int(args["emblemas"][0]) == 5 and int(args["emblemas"][1]) == -1, "la partida a medida manda los emblemas (%s)" % str(args.get("emblemas")))
	var cfg_red := {"max_texto": 64}
	_check(RedValidar.motivo({"tipo": "elijo", "civ": "mapuches", "color": 1, "listo": true, "emblema": 4}, 0, cfg_red) == "", "la sala acepta el emblema")
	_check(RedValidar.motivo({"tipo": "elijo", "civ": "mapuches", "color": 1, "listo": true}, 0, cfg_red) == "", "y un cliente viejo sin emblema")
	_check(RedValidar.motivo({"tipo": "elijo", "civ": "mapuches", "color": 1, "listo": true, "emblema": "x"}, 0, cfg_red) != "", "un emblema que no es número se descarta")
	print("RESULTADO: ", "OK" if fails == 0 else "%d FALLAS" % fails)
	quit(1 if fails > 0 else 0)

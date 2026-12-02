extends SceneTree
## Pantalla de elección de pueblo (proceso/74): la ficha de cada pueblo sale entera de los datos.
## Todos los {ruta} se llenan, las claves que nombra existen, hay arte y emblema, y la dificultad
## escrita se compara con la cuenta de mecánicas propias (se imprime para revisarla).
##   godot --headless --path . -s tests/seleccion_pueblo.gd


func _init() -> void:
	var fallas: Array[String] = []
	var check := func(nombre: String, cond: bool) -> void:
		print(("OK    " if cond else "FALLO ") + nombre)
		if not cond:
			fallas.append(nombre)

	var data := Textos.datos(SimData.load_default())
	var claves: Array = data.civs.keys().filter(func(k: String) -> bool: return not data.civs[k].civ.get("solo_ia", false))
	claves.sort()
	check.call("seis pueblos para elegir (%d)" % claves.size(), claves.size() == 6)
	check.call("emblema de «al azar»", FichaPueblo.emblema("azar") != null)
	for k: String in claves:
		var f := FichaPueblo.de(data, k)
		var todo := JSON.stringify(f)
		check.call("%s: todos los {datos} se llenan" % k, todo.find("{?") < 0)
		check.call("%s: nombre original y en castellano" % k, f["original"] != "" and f["castellano"] != "")
		var oraciones: int = str(f["descripcion"]).count(". ") + 1
		check.call("%s: descripción de 2 a 3 oraciones (%d)" % [k, oraciones], oraciones >= 2 and oraciones <= 3)
		check.call("%s: dificultad válida (%s)" % [k, f["dificultad"]], f["dificultad"] in ["facil", "media", "dificil"])
		check.call("%s: de 2 a 4 bonos" % k, (f["bonos"] as Array).size() >= 2 and (f["bonos"] as Array).size() <= 4)
		check.call("%s: cómo jugarla en 3 pasos" % k, (f["como_jugar"] as Array).size() == 3)
		check.call("%s: motor propio" % k, str(f["motor_texto"]) != "")
		check.call("%s: unidades propias (%d)" % [k, (f["unidades"] as Array).size()], not (f["unidades"] as Array).is_empty())
		check.call("%s: hitos de la II, III y IV con dos opciones" % k, (f["hitos"] as Array).size() == 3 and (f["hitos"] as Array).all(func(h: Dictionary) -> bool: return (h["opciones"] as Array).size() == 2))
		check.call("%s: pico de la III de la III (%s)" % [k, f.get("pico", {}).get("nombre", "?")], f.has("pico") and int(f["pico"]["edad"]) == 3)
		check.call("%s: unidad de los sitios (%s)" % [k, f["guia"]["nombre"]], str(f["guia"]["nombre"]) != "guia")
		check.call("%s: emblema" % k, FichaPueblo.emblema(k) != null)
		check.call("%s: arte del fondo (%s)" % [k, f["fondo"]], not ArtePueblo.arte(k, f["fondo"]).is_empty())
		check.call("%s: retratos del aldeano y la aldeana" % k, not ArtePueblo.arte(k, "aldeano", "m").is_empty() and not ArtePueblo.arte(k, "aldeano", "f").is_empty())
		var sin_arte: Array = []
		for grupo in ["unidades", "edificios"]:
			for it: Dictionary in f[grupo]:
				if ArtePueblo.arte(k, it["clave"], "", true).is_empty():
					sin_arte.append(it["clave"])
		for h: Dictionary in f["hitos"]:
			for it: Dictionary in h["opciones"]:
				if ArtePueblo.arte(k, it["clave"], "", true).is_empty():
					sin_arte.append(it["clave"])
		print("      %s: sin ícono pintado (va el glifo): %s" % [k, ", ".join(sin_arte) if not sin_arte.is_empty() else "ninguno"])
		var por_cuenta := FichaPueblo.dificultad_por_cuenta(int(f["cuenta"]))
		print("      %s: dificultad «%s», cuenta de mecánicas %d (por la cuenta: «%s»)%s" % [k, f["dificultad"], f["cuenta"], por_cuenta, "" if por_cuenta == f["dificultad"] else " · revisada a mano: " + str(f["dificultad_motivo"])])
	print("SELECCION: ", "OK" if fallas.is_empty() else "FALLO (%d)" % fallas.size())
	quit(0 if fallas.is_empty() else 1)

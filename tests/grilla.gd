extends SceneTree
## Grilla estable (src/game/ui/grilla.gd): en las seis civilizaciones, cada edificio del aldeano
## tiene su casilla en la tabla de data/interfaz.json, ninguna se pisa, la misma función cae en la
## misma tecla, y los dos hitos de cada edad van en Z (economía) y X (militar) con íconos distintos.
##   godot --headless --path . -s tests/grilla.gd

const CIVS := ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]


func _init() -> void:
	var fallas: Array[String] = []
	var base := SimData.load_default()
	var donde := {} # tipo común -> "menu:casilla" visto en la primera civ
	var labels := ["Q", "W", "E", "R", "A", "S", "D", "F", "Z", "X", "C", "V"]
	var back := Grilla.fija("volver", 11)
	for civ in CIVS:
		var dd := base.for_civ(civ)
		var linea := "%-13s" % civ
		for menu in [Grilla.ECONOMIA, Grilla.MILITAR]:
			var table: Dictionary = Grilla.cfg().get(menu, {})
			var slots := Grilla.edificios(dd, menu)
			var parts: Array[String] = []
			for s in range(12):
				if slots.has(s):
					var t: String = slots[s]
					parts.append("%s=%s" % [labels[s], t])
					if t == Grilla.MAS_TIPO: # --- proceso/127 --- «Más» en V cuando el panel no alcanza
						if s != back:
							fallas.append("%s: «Más» fuera de V en %s" % [civ, menu])
						var pm := Grilla.edificios(dd, menu, 1)
						parts.append("+[%s]" % " ".join(pm.values()))
						continue
					if not table.has(t):
						fallas.append("%s: '%s' no está en la tabla de %s" % [civ, t, menu])
					if s == back:
						fallas.append("%s: '%s' ocupa la casilla de Volver" % [civ, t])
					var k := "%s:%d" % [menu, s]
					# --- proceso/127 --- el núcleo de producción común: el mismo papel, la misma tecla
					var papel: String = {"corral": "establo", "kraal": "establo"}.get(t, t)
					if papel in ["casa", "granja", "deposito", "centro", "mercado", "cuartel", "torre", "empalizada", "puerta", "campo_tiro", "establo", "taller"]:
						if donde.has(papel) and donde[papel] != k:
							fallas.append("%s: '%s' cambia de lugar (%s, antes %s)" % [civ, t, k, donde[papel]])
						donde[papel] = k
			linea += "  %s[%s]" % [menu.substr(0, 3), " ".join(parts)]
		# Todo lo que construye el aldeano aparece en algún submenú (salvo los hitos y la maravilla,
		# que van en la raíz: --- paso 7 ---).
		var vistos := {}
		for menu in [Grilla.ECONOMIA, Grilla.MILITAR]:
			for pg in 2: # --- proceso/127 --- también la página «Más»
				for t in Grilla.edificios(dd, menu, pg).values():
					vistos[t] = true
		for t: String in dd.unidades["aldeano"].get("construye", []):
			if dd.edificios.has(t) and not dd.is_hito(t) and not dd.edificios[t].get("maravilla", false) and not vistos.has(t):
				fallas.append("%s: '%s' no aparece en la grilla" % [civ, t])
		# Hitos: Z economía, X militar, íconos distintos.
		for age in range(1, dd.hitos.size() + 1):
			var h := Grilla.hitos(dd, age)
			var z: String = h.get(Grilla.fija("hito_economia", 8), "")
			var x: String = h.get(Grilla.fija("hito_militar", 9), "")
			if z == "" or x == "":
				fallas.append("%s edad %d: faltan hitos en Z o X (%s)" % [civ, age, h])
				continue
			var iz := Glyphs.resolve(dd.edificios[z], z)
			var ix := Glyphs.resolve(dd.edificios[x], x)
			if iz == ix:
				fallas.append("%s edad %d: los dos hitos tienen el mismo ícono (%s)" % [civ, age, iz])
			linea += "  e%d[Z=%s X=%s]" % [age, z, x]
		print(linea)
		# --- proceso 91 --- (C-132 b) paneles por edad: cada edificio en el de su edad, una sola
		# vez, sin pisarse; los comunes en la misma casilla en todos los pueblos.
		var linea_e := "%-13s" % ""
		var en_edad := {}
		for age in range(1, 5):
			var pe := Grilla.edificios_edad(dd, age)
			var pe2 := Grilla.edificios_edad(dd, age, 1) # --- proceso/127 --- la página «Más»
			var partes: Array[String] = []
			for s in range(24):
				var pg_e: Dictionary = pe if s < 12 else pe2
				if pg_e.has(s % 12):
					var t: String = pg_e[s % 12]
					if t == Grilla.MAS_TIPO:
						partes.append("V=Más")
						continue
					partes.append("%s%s=%s" % ["+" if s >= 12 else "", labels[s % 12], t])
					if en_edad.has(t):
						fallas.append("%s: '%s' en dos paneles de edad" % [civ, t])
					en_edad[t] = true
					if Grilla.edad_edificio(dd, t) != age:
						fallas.append("%s: '%s' en el panel de la edad %d y es de la %d" % [civ, t, age, Grilla.edad_edificio(dd, t)])
					var fija_e: Variant = (Grilla.cfg().get("por_edad", {}) as Dictionary).get(t)
					if s < 12 and t in ["casa", "granja", "cuartel", "campo_tiro", "establo", "corral", "kraal", "taller", "empalizada", "puerta", "centro", "mercado", "fortaleza"] and fija_e != null and int(fija_e) != s:
						fallas.append("%s: '%s' no está en su casilla de la edad (%s, pide %s)" % [civ, t, labels[s], labels[int(fija_e)]])
			linea_e += "  e%d[%s]" % [age, " ".join(partes)]
		for t: String in dd.unidades["aldeano"].get("construye", []):
			if dd.edificios.has(t) and not dd.is_hito(t) and not dd.edificios[t].get("maravilla", false) and not en_edad.has(t):
				fallas.append("%s: '%s' no aparece en ningún panel de edad" % [civ, t])
			if dd.edificios.has(t) and not dd.is_hito(t) and not dd.edificios[t].get("maravilla", false):
				var ru := Grilla.ruta(dd, t)
				if Teclas.construir_por_edad and (int(ru[2]) < 0 or int(ru[0]) != Grilla.edad_edificio(dd, t) - 1):
					fallas.append("%s: la ruta de '%s' no lleva a su panel (%s)" % [civ, t, ru])
		print(linea_e)
	for f in fallas:
		print("FALLO ", f)
	print("GRILLA: ", "OK" if fallas.is_empty() else "FALLO (%d)" % fallas.size())
	quit(0 if fallas.is_empty() else 1)


## Al salir se sueltan las partidas creadas (ciclos de referencias; proceso/24, paso 6e).
func _finalize() -> void:
	Sim.soltar_todas()

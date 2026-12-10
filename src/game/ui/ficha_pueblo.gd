class_name FichaPueblo
extends RefCounted
## Lo que dice la pantalla de elección de pueblo (proceso/74), armado desde los datos. Los textos a
## mano (descripción, bonos, cómo jugarla, emblema) están en data/civs/<pueblo>.json → seleccion;
## sus {a.b.c} se llenan con los datos fusionados del pueblo, así un cambio de balance cambia el
## texto solo. Motor, unidades, edificios, hitos, pico de la III y unidad de los sitios salen de los
## datos sin texto a mano. Solo interfaz: no toca la simulación.

const RUTA_UI := "res://data/interfaz.json"

static var _ui := {}
static var _re: RegEx


static func cfg() -> Dictionary:
	if _ui.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(RUTA_UI))
		_ui = (raw as Dictionary).get("seleccion_pueblo", {}) if raw is Dictionary else {}
	return _ui


static func emblema(clave: String) -> Texture2D:
	return Retratos.textura("%s/%s.png" % [str(cfg().get("emblemas", "res://assets/ui/emblemas")), clave])


## Un valor de los datos del pueblo por ruta: «modulos.caminos.velocidad_pct», «edificios.gult.renta.riqueza»,
## «unidades.jinete_manco.maximo_por_edad.3». Lo demás se busca en el JSON del pueblo. null si no está.
static func valor(dd: SimData, ruta: String) -> Variant:
	var partes := ruta.split(".")
	var v: Variant
	match partes[0]:
		"modulos": v = dd.modulos
		"edificios": v = dd.edificios
		"unidades": v = dd.unidades
		"tecnologias": v = dd.tecnologias
		_: v = dd.civ.get(partes[0], null)
	for i in range(1, partes.size()):
		var p: String = partes[i]
		if v is Dictionary:
			v = (v as Dictionary).get(p, null)
		elif v is Array and p.is_valid_int() and int(p) < (v as Array).size():
			v = (v as Array)[int(p)]
		else:
			return null
	return v


## Llena los {ruta} y {ruta|/N} de un texto. Lo que no se encuentra queda como «{?ruta}» (la prueba
## tests/seleccion_pueblo.gd lo busca).
static func llenar(dd: SimData, s: String) -> String:
	if _re == null:
		_re = RegEx.new()
		_re.compile("\\{([a-z0-9_.]+)(\\|/([0-9]+))?\\}")
	var out := s
	for m in _re.search_all(s):
		var v: Variant = valor(dd, m.get_string(1))
		var txt := "{?%s}" % m.get_string(1)
		if v is int or v is float:
			var n := float(v)
			if m.get_string(3) != "":
				n /= float(m.get_string(3))
			txt = str(int(n)) if is_equal_approx(n, roundf(n)) else ("%.1f" % n).replace(".", ",")
		elif v is String:
			txt = v
		out = out.replace(m.get_string(0), txt)
	return out


## Cuenta de mecánicas propias para revisar la dificultad: módulos + edificios propios que no son
## hitos ni maravilla + unidades propias que no son élite.
static func cuenta_mecanicas(dd: SimData) -> int:
	var n := dd.modulos.size()
	for k in dd.civ.get("edificios_nuevos", {}):
		var d: Dictionary = dd.civ["edificios_nuevos"][k]
		if not d.get("hito", false) and not str(d.get("hereda", "")).begins_with("maravilla") and not str(k).begins_with("maravilla"):
			n += 1
	for k in dd.civ.get("unidades_nuevas", {}):
		if not dd.civ["unidades_nuevas"][k].get("elite", false):
			n += 1
	return n


## Dificultad que da la cuenta (para comparar con la escrita a mano).
static func dificultad_por_cuenta(n: int) -> String:
	var d: Dictionary = cfg().get("dificultad", {})
	if n >= int(d.get("dificil", 10)):
		return "dificil"
	if n >= int(d.get("media", 6)):
		return "media"
	return "facil"


static func _item(dd: SimData, clave: String, def: Dictionary) -> Dictionary:
	var nom := str(def.get("nombre", clave))
	var comun := str(def.get("nombre_comun", ""))
	return {"clave": clave, "nombre": nom, "comun": comun if comun != nom else "", "edad": int(def.get("edad_min", 1)), "desc": str(def.get("desc", "")), "elite": bool(def.get("elite", false))}


## Toda la ficha del pueblo `clave` (con «azar», la de la suerte).
static func de(data: SimData, clave: String) -> Dictionary:
	if clave == "azar" or not data.civs.has(clave):
		var az: Dictionary = cfg().get("azar", {})
		return {"clave": "azar", "nombre": "Al azar", "original": "", "castellano": "", "region": "", "frase": "",
			"descripcion": str(az.get("descripcion", "")), "dificultad": "", "como_jugar": [], "bonos": []}
	var dd: SimData = data.civs[clave]
	var c: Dictionary = dd.civ
	var s: Dictionary = c.get("seleccion", {})
	var dif := str(s.get("dificultad", "media"))
	var dcfg: Dictionary = cfg().get("dificultad", {})
	var f := {
		"clave": clave,
		"nombre": str(c.get("nombre", clave)),
		"original": llenar(dd, str(s.get("nombre_original", ""))),
		"castellano": llenar(dd, str(s.get("nombre_castellano", ""))),
		"region": str(c.get("region", "")),
		"frase": str(c.get("frase", "")),
		"descripcion": llenar(dd, str(s.get("descripcion", c.get("descripcion", "")))),
		"dificultad": dif,
		"dificultad_nombre": str((dcfg.get("nombres", {}) as Dictionary).get(dif, dif)),
		"pips": int((dcfg.get("pips", {}) as Dictionary).get(dif, 2)),
		"dificultad_motivo": llenar(dd, str(s.get("dificultad_motivo", ""))),
		"cuenta": cuenta_mecanicas(dd),
		"bonos": (s.get("bonos", []) as Array).map(func(b: Variant) -> String: return llenar(dd, str(b))),
		"como_jugar": (s.get("como_jugar", []) as Array).map(func(b: Variant) -> String: return llenar(dd, str(b))),
		"debilidad": str(c.get("debilidad", "")),
		"fondo": str(s.get("fondo", "")),
		"aldeano": str(dd.unidades.get("aldeano", {}).get("nombre", "Aldeano")),
	}
	# Motor: la riqueza propia, y el recurso propio si lo tiene.
	var motor := "[b]%s[/b]: %s" % [c.get("riqueza_nombre", "Riqueza"), c.get("riqueza_desc", "")]
	f["motor"] = motor
	f["motor_titulo"] = str(c.get("riqueza_nombre", "Riqueza"))
	f["motor_texto"] = str(c.get("riqueza_desc", ""))
	if dd.modulos.has("recurso_propio"):
		f["recurso_propio"] = str(dd.modulos["recurso_propio"].get("nombre", ""))
	# Unidades y edificios propios (los edificios que no son hitos ni maravilla).
	var unidades: Array = []
	for k in c.get("unidades_nuevas", {}):
		unidades.append(_item(dd, k, dd.unidades.get(k, c["unidades_nuevas"][k])))
	unidades.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["edad"] < b["edad"] or (a["edad"] == b["edad"] and a["nombre"] < b["nombre"]))
	f["unidades"] = unidades
	var edificios: Array = []
	for k in c.get("edificios_nuevos", {}):
		var d: Dictionary = dd.edificios.get(k, c["edificios_nuevos"][k])
		if d.get("avanza_edad", false) or d.get("hito", false) or str(k).begins_with("maravilla"):
			continue
		edificios.append(_item(dd, k, d))
	edificios.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["edad"] < b["edad"])
	f["edificios"] = edificios
	# Hitos: por edad de destino (II, III, IV), las dos opciones.
	var hitos: Array = []
	for i in dd.hitos.size():
		var par: Array = []
		for k in dd.hitos[i]:
			var it := _item(dd, k, dd.edificios.get(k, {}))
			it["edad"] = i + 2 # --- proceso/87 --- el hito lleva a esa edad (sus datos dicen edad_min 1)
			it["estrategia"] = str(dd.edificios.get(k, {}).get("estrategia", ""))
			par.append(it)
		hitos.append({"edad": i + 2, "nombre_edad": str(dd.edades[i + 1]["nombre"]) if i + 1 < dd.edades.size() else "", "opciones": par})
	f["hitos"] = hitos
	# Pico de la III (proceso/69, C-116): una mejora o una unidad.
	var pico: Dictionary = s.get("pico_iii", {})
	if pico.has("tecnologia"):
		var k := str(pico["tecnologia"])
		f["pico"] = _item(dd, k, dd.tecnologias.get(k, c.get("tecnologias_nuevas", {}).get(k, {})))
	elif pico.has("unidad"):
		var k := str(pico["unidad"])
		f["pico"] = _item(dd, k, dd.unidades.get(k, {}))
	# Unidad de los sitios (proceso/69, C-119 y C-124).
	f["guia"] = _item(dd, "guia", dd.unidades.get("guia", {}))
	f["emblema"] = s.get("emblema", {})
	return f

class_name Ambiente
## Ambiente visual por tipo de mapa: luz, cielo, niebla, agua, suelo y detalle
## (data/ambiente.json). Solo imagen; la simulación no lo lee.

static var _raw: Dictionary
static var _cache := {}
## --- realismo (proceso/76) --- false (--realismo=0): la luz y el suelo de antes, para comparar.
static var realismo_on := true
## --- luz por bioma (proceso/107) --- true: la luz viva (lo de "viva" de cada mapa, encima de lo
## demás); false: «Luz suave» (Opciones → Gráficos), la luz de proceso/76–93. Lo pone Graficos.
static var luz_viva := true
## --- luz por bioma (proceso/107) --- --ambiente-datos=ruta: otro ambiente.json (pruebas de luz).
static var ruta := "res://data/ambiente.json"


## --- luz por bioma (proceso/107) --- Cambia entre la luz viva y la suave (vacía la caché).
static func poner_luz_viva(on: bool) -> void:
	if on != luz_viva:
		luz_viva = on
		_cache.clear()


## Datos del mapa ya mezclados con "base".
static func of(terrain: String) -> Dictionary:
	if _cache.has(terrain):
		return _cache[terrain]
	if _raw.is_empty():
		_raw = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	# --- mapas con pregunta --- (proceso/92) un bioma puede partir de otro mapa ("como": "selva").
	var own: Dictionary = _raw.get(terrain, {})
	var base: Dictionary = _raw["base"]
	if own.has("como"):
		base = _merge(base, _raw.get(String(own["como"]), {}))
	var d := _merge(base, own)
	# --- luz por bioma (proceso/107) --- "viva": lo que pisa la luz viva (de base, del mapa de
	# "como" y del propio, ya mezclados); con «Luz suave» se ignora y queda la luz de antes.
	if luz_viva and realismo_on and d.has("viva"):
		d = _merge(d, d["viva"])
	d.erase("viva")
	if realismo_on and d.has("realismo"):
		_realismo(d, d["realismo"])
	elif not realismo_on:
		d["borde"] = {"ancho": 0}
	_cache[terrain] = d
	return d


## --- mapas con pregunta --- (proceso/92) El mapa del que parte la piel `k` (su "como" en
## ambiente.json), o `k` mismo: la fauna y el grano del suelo de los biomas salen de ahí.
static func como(k: String) -> String:
	if _raw.is_empty():
		_raw = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return String((_raw.get(k, {}) as Dictionary).get("como", k))


## --- realismo (proceso/76) --- Ajuste común a todos los mapas, encima de lo de cada uno (así cada
## bioma conserva su diferencia): sol más bajo y cálido (sombras largas), menos relleno y menos
## ambiente (sombras con cuerpo), menos saturación y algo más de contraste, suelo más oscuro.
static func _realismo(d: Dictionary, r: Dictionary) -> void:
	var so: Dictionary = d["sol"]
	so["altura"] = float(so["altura"]) + float(r.get("sol_altura_delta", 0))
	so["energia"] = float(so["energia"]) * pct(r.get("sol_energia_pct", 100))
	var c := col(so["color"])
	var cal := pct(r.get("sol_calido", 0))
	so["color"] = Color(c.r, c.g * (1.0 - cal * 0.35), c.b * (1.0 - cal)).to_html(false)
	d["relleno"]["energia"] = float(d["relleno"]["energia"]) * pct(r.get("relleno_pct", 100))
	d["ambiente"] = float(d["ambiente"]) * pct(r.get("ambiente_pct", 100))
	d["saturacion"] = float(d["saturacion"]) * pct(r.get("saturacion_pct", 100))
	d["contraste"] = float(d["contraste"]) + float(r.get("contraste_delta", 0))
	d["exposicion"] = float(d["exposicion"]) + float(r.get("exposicion_delta", 0))
	var su: Dictionary = d["suelo"]
	su["valor"] = float(su.get("valor", 100)) * pct(r.get("suelo_valor_pct", 100))
	su["saturacion"] = float(su.get("saturacion", 100)) * pct(r.get("suelo_sat_pct", 100))
	# --- luz por bioma (proceso/107) --- suelo_tibio: % que se entibian los tintes del suelo
	# (menos azul y algo menos verde, como sol_calido): la tierra deja de ser gris.
	var tib := pct(r.get("suelo_tibio", 0))
	for k in ["seco", "tierra", "roca"]:
		var t := col(su[k])
		su[k] = Color(t.r, t.g * (1.0 - tib * 0.35), t.b * (1.0 - tib)).to_html(false)
	su["calvas"] = su.get("calvas", r.get("suelo_calvas", 0))
	su["lecho"] = su.get("lecho", r.get("lecho", 100))
	var ni: Dictionary = d["niebla"]
	ni["desde"] = float(ni["desde"]) * pct(r.get("niebla_desde_pct", 100))
	ni["maxima"] = float(ni["maxima"]) * pct(r.get("niebla_pct", 100))
	var ag: Dictionary = d["agua"]
	ag["reflejo"] = float(ag["reflejo"]) * pct(r.get("agua_reflejo_pct", 100))
	ag["turbidez"] = float(ag["turbidez"]) * pct(r.get("agua_turbidez_pct", 100))
	for k in ["hondo", "bajo"]:
		ag[k] = col(ag[k]).darkened(pct(r.get("agua_oscura", 0))).to_html(false)


static func _merge(a: Dictionary, b: Dictionary) -> Dictionary:
	var out := a.duplicate(true)
	for k in b:
		if out.get(k) is Dictionary and b[k] is Dictionary:
			out[k] = _merge(out[k], b[k])
		else:
			out[k] = b[k]
	return out


static func col(v: Variant) -> Color:
	return Color.html(String(v))


static func cols(list: Array) -> Array[Color]:
	var out: Array[Color] = []
	for v in list:
		out.append(Color.html(String(v)))
	return out


## Entero en porcentaje a fracción.
static func pct(v: Variant) -> float:
	return float(v) / 100.0

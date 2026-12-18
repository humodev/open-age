class_name MaterialEdificio
extends RefCounted
## --- materiales (proceso/93-materiales-y-sonido) --- Capas de materiales reales (piedra ajustada,
## pirka, adobe, barro, revoque, paja, palma, madera, troncos, caña, bambú, teja y tela; CC0 de
## Poly Haven y ambientCG) sobre la textura pintada de cada edificio local, con
## edificio_material.gdshader. Qué material lleva cada modelo, y cuánto, está en
## data/materiales_edificio.json; el nivel, en graficos.json → efectos.*.materiales. Solo imagen.

const SHADER := "res://src/game/shaders/edificio_material.gdshader"
const TEXTURAS := "res://assets/generados/materiales/%s.jpg"

## 0 = sin capas (el material de siempre), 1 = detalle del color, 2 = color y relieve. Lo pone
## Graficos.aplicar; cambiarlo actualiza los materiales ya hechos (de 0 a más, solo los nuevos).
static var nivel := 2
## --- proceso/125 --- La edad del dueño del edificio que se está armando (WorldView._build_struct la
## pone antes de pedir el modelo y la vuelve a 1 después): `por_edad` cambia el material de muros y
## techos en las edades III y IV (la cantería fina, la paja renovada, la piedra con cal).
static var edad := 1
static var _cfg := {}
static var _equipo := {}
static var _mats := {} # clave -> ShaderMaterial
static var _tex := {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/materiales_edificio.json"))
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


static func calidad(n: int) -> void:
	nivel = clampi(n, 0, 2)
	for k: String in _mats:
		var m: ShaderMaterial = _mats[k]
		if is_instance_valid(m):
			m.set_shader_parameter("nivel", float(nivel))


## Las dos clases (muro y techo) de un modelo: por_modelo exacto o el prefijo más largo.
static func clases_de(nombre: String, de_edad := -1) -> Dictionary:
	var c := cfg()
	var pm: Dictionary = c.get("por_modelo", {})
	var base: Dictionary = {}
	if pm.has(nombre):
		base = pm[nombre]
	else:
		base = c["por_prefijo"][_prefijo(nombre, c.get("por_prefijo", {}))] if not _prefijo(nombre, c.get("por_prefijo", {})).is_empty() else {}
	# --- proceso/125 --- lo que cambia con la edad: el prefijo más largo de por_edad, sus edades hasta la actual
	var ed := edad if de_edad < 0 else de_edad
	var pe: Dictionary = c.get("por_edad", {})
	var pr := _prefijo(nombre, pe)
	if base.is_empty() or ed <= 1 or pr.is_empty():
		return base
	var out := base.duplicate()
	for e in range(2, ed + 1):
		var cambio: Variant = (pe[pr] as Dictionary).get(str(e))
		if cambio is Dictionary:
			out.merge(cambio, true)
	return out


static func _prefijo(nombre: String, tabla: Dictionary) -> String:
	var mejor := ""
	for p: String in tabla:
		if not p.begins_with("_") and nombre.begins_with(p) and p.length() > mejor.length():
			mejor = p
	return mejor


static func _textura(clase: String) -> Texture2D:
	if not _tex.has(clase):
		# --- proceso/125 --- una clase puede usar la textura de otra (la paja renovada, la piedra con cal)
		var p := TEXTURAS % str((cfg().get("clases", {}).get(clase, {}) as Dictionary).get("textura", clase))
		_tex[clase] = load(p) if ResourceLoader.exists(p) else null
	return _tex[clase]


## Pone el material en todas las superficies de `inst` (ya pasadas por WorldView._matte). Con
## `team` != null, lo pintado con la máscara toma el color del equipo. Devuelve false si el modelo
## no tiene materiales en los datos (o el nivel es 0): entonces queda el camino de siempre.
static func aplicar(inst: Node3D, nombre: String, path: String, team: Variant) -> bool:
	var c := cfg()
	if nivel <= 0 or not bool(c.get("activo", true)) or not Ambiente.realismo_on:
		return false
	var cl := clases_de(nombre)
	if cl.is_empty():
		return false
	var mask: Texture2D = null
	var luz_ref := 0.08
	if team != null:
		if _equipo.is_empty():
			var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/modelos_equipo.json"))
			_equipo = raw if raw is Dictionary else {"_vacio": true}
		var ec: Dictionary = (_equipo.get("mascaras", {}) as Dictionary).get(nombre, {})
		if not ec.is_empty():
			var mp := path.get_basename() + "_mascara.png"
			if ResourceLoader.exists(mp):
				mask = load(mp)
				luz_ref = float(ec.get("luz_ref", 0.08))
	var hecho := [false]
	WorldView._each_geo(inst, func(g: GeometryInstance3D) -> void:
		if not g is MeshInstance3D or (g as MeshInstance3D).mesh == null:
			return
		var mi := g as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var base := mi.get_surface_override_material(i)
			if base == null:
				base = mi.mesh.surface_get_material(i)
			if not base is StandardMaterial3D or (base as StandardMaterial3D).albedo_texture == null:
				continue
			mi.set_surface_override_material(i, _material(base as StandardMaterial3D, cl, mask, luz_ref, team))
			hecho[0] = true)
	return hecho[0]


static func _material(base: StandardMaterial3D, cl: Dictionary, mask: Texture2D, luz_ref: float, team: Variant) -> ShaderMaterial:
	var key := "%d_%s_%s_%s" % [base.get_instance_id(), cl.get("muro", ""), cl.get("techo", ""), (team as Color).to_html() if mask != null else "-"]
	if _mats.has(key) and is_instance_valid(_mats[key]):
		return _mats[key]
	var c := cfg()
	var clases: Dictionary = c.get("clases", {})
	var mu: Dictionary = clases.get(str(cl.get("muro", "")), {})
	var te: Dictionary = clases.get(str(cl.get("techo", "")), {})
	var tl: Dictionary = clases.get("tela", {})
	var m := ShaderMaterial.new()
	m.shader = load(SHADER)
	m.set_shader_parameter("textura", base.albedo_texture)
	if base.normal_enabled and base.normal_texture != null:
		m.set_shader_parameter("usar_normal", true)
		m.set_shader_parameter("mapa_normal", base.normal_texture)
		m.set_shader_parameter("normal_k", base.normal_scale)
	m.set_shader_parameter("tinte", base.albedo_color)
	if mask != null:
		m.set_shader_parameter("usar_mascara", true)
		m.set_shader_parameter("mascara", mask)
		m.set_shader_parameter("equipo", team)
		m.set_shader_parameter("luz_ref", luz_ref)
	m.set_shader_parameter("det_muro", _textura(str(cl.get("muro", ""))))
	m.set_shader_parameter("det_techo", _textura(str(cl.get("techo", ""))))
	m.set_shader_parameter("det_tela", _textura("tela"))
	m.set_shader_parameter("escala", Vector3(1.0 / float(mu.get("escala_m", 1.5)), 1.0 / float(te.get("escala_m", 1.5)), 1.0 / float(tl.get("escala_m", 0.5))))
	m.set_shader_parameter("fuerza", Vector3(float(mu.get("fuerza", 0.5)), float(te.get("fuerza", 0.5)), float(tl.get("fuerza", 0.3))))
	m.set_shader_parameter("fuerza_normal", Vector3(float(mu.get("fuerza_normal", 0.6)), float(te.get("fuerza_normal", 0.6)), float(tl.get("fuerza_normal", 0.3))))
	m.set_shader_parameter("tono_muro", _tono(mu))
	m.set_shader_parameter("tono_techo", _tono(te))
	m.set_shader_parameter("tinte_k", Vector2(float(mu.get("tinte_pct", 0)) / 100.0, float(te.get("tinte_pct", 0)) / 100.0))
	m.set_shader_parameter("valor", Vector2(float(mu.get("valor_pct", 100)) / 100.0, float(te.get("valor_pct", 100)) / 100.0)) # --- proceso/125 ---
	m.set_shader_parameter("umbral_techo", float(c.get("umbral_techo", 0.5)))
	m.set_shader_parameter("suave_techo", float(c.get("suave_techo", 0.18)))
	m.set_shader_parameter("lejos", float(c.get("lejos_m", 60)))
	m.set_shader_parameter("nivel", float(nivel))
	_mats[key] = m
	return m


## El tono del material sin su valor (el color medio dividido por su luminancia), para el tinte.
static func _tono(cl: Dictionary) -> Color:
	var col := Color(String(cl.get("medio", "808080")))
	var l := maxf(col.r * 0.2126 + col.g * 0.7152 + col.b * 0.0722, 0.05)
	return Color(col.r / l, col.g / l, col.b / l)

class_name AsedioModelo
extends RefCounted
## Máquinas de asedio hechas a mano en Blender (proceso/116-sin-maquetas): el ariete, la catapulta y
## el cañón (tools/murallas/asedio.py → assets/generados/asedio/<modelo>.glb), en lugar de las
## maquetas de cajas. Comunes a todos los pueblos; la piel del pueblo va por superficie
## (data/arte_asedio.json → pieles). Solo imagen: lee la simulación y no decide nada (docs/06).
##
## Cada GLB trae el cuerpo y sus partes móviles con su pivote: rueda_<i> (giran con lo andado),
## tronco (el ariete: péndulo desde la cumbrera al pegar), brazo (la catapulta: tendido atrás
## cargado, arriba al tirar) y cano (el cañón: retrocede al tirar). Los ganchos son los mismos que
## usaba la maqueta (lo andado, la carga del tiro y el golpe de world_view).

const SHADER := preload("res://src/game/shaders/asedio.gdshader")
const TEXTURAS := "res://assets/generados/materiales/%s.jpg"

static var _cfg := {}
static var _escenas := {} # ruta -> PackedScene (o null)
static var _mats := {} # "forma|superficie" -> ShaderMaterial
static var _tex := {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_asedio.json")) if FileAccess.file_exists("res://data/arte_asedio.json") else null
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


## El modelo de la unidad `tipo` del pueblo `civ`, o "" (sigue la maqueta).
static func modelo_de(civ: String, tipo: String, def: Dictionary) -> String:
	if not bool(cfg().get("activo", false)) or def.get("funcion", "") != "asedio":
		return ""
	var pp: Dictionary = (cfg().get("por_pueblo", {}) as Dictionary).get(civ, {})
	if pp.has(tipo):
		return String(pp[tipo])
	var mods: Dictionary = cfg().get("modelos", {})
	if mods.has(tipo):
		return String(mods[tipo])
	if def.has("modelo"):
		var m := String(def["modelo"])
		if pp.has(m):
			return String(pp[m])
		return String(mods.get(m, ""))
	return ""


static func _escena(nombre: String) -> PackedScene:
	var ruta := String(cfg().get("ruta", "res://assets/generados/asedio/%s.glb")) % nombre
	if not _escenas.has(ruta):
		_escenas[ruta] = load(ruta) if ResourceLoader.exists(ruta) else null
	return _escenas[ruta]


static func _textura(clase: String) -> Texture2D:
	if clase.is_empty():
		return null
	if not _tex.has(clase):
		var p := TEXTURAS % clase
		_tex[clase] = load(p) if ResourceLoader.exists(p) else null
	return _tex[clase]


## El material de una superficie con la piel del pueblo (forma de data/civs → estilo.forma).
static func material(sup: String, forma: String) -> ShaderMaterial:
	var k := forma + "|" + sup
	if _mats.has(k):
		return _mats[k]
	var sups: Dictionary = cfg().get("superficies", {})
	var s: Dictionary = (sups.get(sup, sups.get("madera", {})) as Dictionary).duplicate()
	var pieles: Dictionary = cfg().get("pieles", {})
	var piel: Dictionary = pieles.get(forma, pieles.get("_defecto", {}))
	s.merge(piel.get(sup, {}), true)
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var col := String(s.get("color", "#808080"))
	m.set_shader_parameter("es_equipo", col == "equipo")
	m.set_shader_parameter("color", Color(1, 1, 1) if col == "equipo" else Color(col))
	var tx := _textura(String(s.get("detalle", "")))
	m.set_shader_parameter("con_detalle", tx != null)
	if tx != null:
		m.set_shader_parameter("det", tx)
	m.set_shader_parameter("escala", float(s.get("escala", 1.0)))
	m.set_shader_parameter("fuerza", float(s.get("fuerza", 0.5)))
	m.set_shader_parameter("fuerza_normal", float(s.get("fuerza_normal", 0.5)))
	m.set_shader_parameter("rugosidad", float(s.get("rugosidad", 0.9)))
	m.set_shader_parameter("metal", float(s.get("metal", 0.0)))
	m.set_shader_parameter("nivel", float(MaterialEdificio.nivel))
	m.set_shader_parameter("mugre", 0.0 if sup in ["equipo", "oscuro"] else 0.25)
	_mats[k] = m
	return m


## La máquina armada a la escala de la maqueta (la persona mide 0,92), con la piel y el equipo.
## Null si falta el GLB.
static func armar(nombre: String, forma: String, team: Color) -> Node3D:
	var ps := _escena(nombre)
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate()
	var holder := Node3D.new()
	holder.name = "asedio_" + nombre
	holder.add_child(inst)
	var ruedas: Array = []
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var mt := mi.mesh.surface_get_material(i)
			mi.set_surface_override_material(i, material(mt.resource_name if mt != null else "madera", forma))
		mi.set_instance_shader_parameter("equipo", team)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Las partes móviles: el nodo que lleva el pivote (el padre de la malla en el GLB, o la malla).
	var partes := {}
	for n: Node in inst.find_children("*", "Node3D", true, false):
		var nm := String(n.name)
		var parte := ""
		if nm.begins_with("rueda_"):
			parte = "rueda"
		elif nm in ["tronco", "brazo", "cano"]:
			parte = nm
		if parte == "" or (n is MeshInstance3D and n.get_parent() != inst and String(n.get_parent().name) == nm):
			continue
		var n3 := n as Node3D
		n3.set_meta("reposo", n3.transform)
		if parte == "rueda":
			var r := 0.2
			var mis := n3.find_children("*", "MeshInstance3D", true, false)
			var mm: MeshInstance3D = n3 as MeshInstance3D if n3 is MeshInstance3D else (mis[0] as MeshInstance3D if not mis.is_empty() else null)
			if mm != null and mm.mesh != null:
				var ab := mm.mesh.get_aabb()
				r = maxf(0.05, maxf(ab.size.y, ab.size.z) * 0.5)
			n3.set_meta("radio", r)
			ruedas.append(n3)
		else:
			partes[parte] = n3
	partes["ruedas"] = ruedas
	holder.set_meta("partes", partes)
	return holder


## Mueve las partes: `andado` en casillas de la maqueta (las ruedas giran), `carga` de 0 (recién
## tiró) a 1 (cargada: el brazo tendido atrás) y `golpe` de 1 (recién pegó o tiró) a 0.
static func animar(holder: Node3D, andado: float, carga: float, golpe: float) -> void:
	if holder == null or not holder.has_meta("partes"):
		return
	var p: Dictionary = holder.get_meta("partes")
	for r: Node3D in p.get("ruedas", []):
		var t0: Transform3D = r.get_meta("reposo")
		r.transform = t0 * Transform3D(Basis(Vector3.RIGHT, andado / float(r.get_meta("radio"))), Vector3.ZERO)
	var tr: Node3D = p.get("tronco")
	if tr != null:
		var t0: Transform3D = tr.get_meta("reposo")
		# El golpe: el tronco sale hacia adelante (+z) y vuelve; antes de pegar se echa atrás.
		var a := -0.42 * golpe + 0.12 * (1.0 - carga) * (1.0 - golpe)
		tr.transform = t0 * Transform3D(Basis(Vector3.RIGHT, a), Vector3.ZERO)
	var br: Node3D = p.get("brazo")
	if br != null:
		var t0: Transform3D = br.get_meta("reposo")
		var arriba := deg_to_rad(76.0) * clampf(maxf(golpe, 1.0 - carga), 0.0, 1.0)
		br.transform = t0 * Transform3D(Basis(Vector3.RIGHT, arriba), Vector3.ZERO)
	var ca: Node3D = p.get("cano")
	if ca != null:
		var t0: Transform3D = ca.get_meta("reposo")
		ca.transform = Transform3D(t0.basis, t0.origin + Vector3(0, 0, -0.09 * golpe))

class_name Senales
extends RefCounted
## La gramática de siluetas (docs/diseno/33 §3.2; proceso/118-siluetas). Solo imagen.
##
## 1. **Señal de papel:** un objeto chico, de forma fija e igual en los seis pueblos, que dice qué
##    hace el edificio (el mástil con el estandarte del centro, el armero del cuartel, las dianas del
##    campo de tiro, el cerco y el bebedero del establo, la grúa en A del taller, la pila del recurso
##    del depósito). Sale de Blender (tools/murallas/senales.py → assets/generados/senales/senales.glb,
##    un objeto por señal) y el juego le pone la **piel** del pueblo: un color por superficie
##    (data/arte_siluetas.json → pieles), con la capa de material real del kit (kit_muro.gdshader).
##    Va al frente del edificio, hacia la cámara (el mástil, atrás al centro); el modelo se achica y
##    se corre atrás para dejarle el patio (papeles.<papel>.cuerpo_pct y atras_pct; por_modelo pisa).
## 2. **Reemplazos:** el modelo rehecho con la gramática (Blender a mano) en lugar del de antes,
##    con un renglón (reemplazos: "local/x" → "recinto/x_kit"); borrarlo vuelve al de antes.
## 3. **Nuevos:** los modelos listos para los edificios que suma la etapa 2 (nuevos.<pueblo>.<tipo>):
##    si el pueblo todavía no declara un modelo para ese tipo en estilo.modelos, se usa este.
##
## Nada de esto toca la simulación: el hash no cambia. `activo: false` apaga todo.

const SHADER := preload("res://src/game/shaders/kit_muro.gdshader")
const TEXTURAS := "res://assets/generados/materiales/%s.jpg"

## Lo pone Graficos.aplicar (graficos.json → efectos.<preset>.senales; prendido en todos).
static var en_preset := true
static var _cfg := {}
static var _base := {} # señal -> Mesh del GLB (sin materiales de piel)
static var _mallas := {} # "<señal>|<piel>" -> [materiales por superficie]
static var _mats := {} # "<piel>|<superficie>" -> ShaderMaterial
static var _tex := {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_siluetas.json"))
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


static func activo() -> bool:
	return bool(cfg().get("activo", false))


## El papel visual de un tipo de edificio en un pueblo ("centro", "cuartel", "tiro"…), o "".
static func papel(civ: String, tipo: String) -> String:
	var pp: Dictionary = (cfg().get("por_pueblo", {}) as Dictionary).get(civ, {})
	if pp.has(tipo):
		return str(pp[tipo])
	return str((cfg().get("tipos", {}) as Dictionary).get(tipo, ""))


## Cómo se ajusta el modelo para dejarle lugar a la señal: {cuerpo (0..1), atras (fracción del
## fondo de la huella), sin_bandera, senales: [{senal, x, z, giro, escala}]}. {} sin señal.
static func ajuste(civ: String, tipo: String, modelo: String) -> Dictionary:
	if not activo() or not en_preset:
		return {}
	var p := papel(civ, tipo)
	if p == "":
		return {}
	var pc: Dictionary = (cfg().get("papeles", {}) as Dictionary).get(p, {})
	if pc.is_empty():
		return {}
	var out := {"cuerpo": float(pc.get("cuerpo_pct", 100)) / 100.0, "atras": float(pc.get("atras_pct", 0)) / 100.0,
		"sin_bandera": bool(pc.get("sin_bandera", false)), "senales": pc.get("senales", [])}
	var pm: Dictionary = (cfg().get("por_modelo", {}) as Dictionary).get(modelo, {})
	if pm.has("cuerpo_pct"):
		out["cuerpo"] = float(pm["cuerpo_pct"]) / 100.0
	if pm.has("atras_pct"):
		out["atras"] = float(pm["atras_pct"]) / 100.0
	if pm.has("senales"):
		out["senales"] = pm["senales"]
	if pm.has("sin_bandera"):
		out["sin_bandera"] = bool(pm["sin_bandera"])
	return out


## La piel (clave de pieles) de un pueblo: la suya, la de su forma o la común.
static func piel(civ: String, forma: String) -> String:
	var pi: Dictionary = cfg().get("pieles", {})
	if pi.has(civ):
		return civ
	var pf: Dictionary = cfg().get("piel_por_forma", {})
	if pf.has(forma):
		return str(pf[forma])
	return "_comun"


## --- reemplazos --- El modelo rehecho con la gramática en lugar de `nombre`, o el mismo.
static func reemplazo(nombre: String) -> String:
	if not activo() or nombre == "" or not bool(cfg().get("reemplazos_activo", true)):
		return nombre
	return str((cfg().get("reemplazos", {}) as Dictionary).get(nombre, nombre))


## --- nuevos --- El modelo listo para un tipo que el pueblo todavía no tiene (etapa 2), o "".
static func nuevo(civ: String, tipo: String) -> String:
	if not activo():
		return ""
	return str(((cfg().get("nuevos", {}) as Dictionary).get(civ, {}) as Dictionary).get(tipo, ""))


static func _textura(clase: String) -> Texture2D:
	if clase.is_empty():
		return null
	if not _tex.has(clase):
		var p := TEXTURAS % clase
		_tex[clase] = load(p) if ResourceLoader.exists(p) else null
	return _tex[clase]


static func _material(pk: String, sup: String) -> ShaderMaterial:
	var key := pk + "|" + sup
	if _mats.has(key):
		return _mats[key]
	var sups: Dictionary = cfg().get("superficies", {})
	var s: Dictionary = sups.get(sup, sups.get("madera", {}))
	var colores: Dictionary = (cfg().get("pieles", {}) as Dictionary).get(pk, {})
	var comun: Dictionary = (cfg().get("pieles", {}) as Dictionary).get("_comun", {})
	var col := str(colores.get(sup, comun.get(sup, s.get("color", "#808080"))))
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("color", Color(col) if col != "equipo" else Color(1, 1, 1))
	m.set_shader_parameter("es_equipo", col == "equipo")
	var tx := _textura(str(s.get("detalle", "")))
	m.set_shader_parameter("con_detalle", tx != null)
	if tx != null:
		m.set_shader_parameter("det", tx)
	m.set_shader_parameter("escala", 1.0 / maxf(float(s.get("escala_m", 1.0)), 0.05))
	m.set_shader_parameter("fuerza", float(s.get("fuerza", 0.5)))
	m.set_shader_parameter("fuerza_normal", float(s.get("fuerza_normal", 0.5)))
	m.set_shader_parameter("rugosidad", float(s.get("rugosidad", 0.9)))
	m.set_shader_parameter("metal", float(s.get("metal", 0.0)))
	m.set_shader_parameter("nivel", float(MaterialEdificio.nivel))
	m.set_shader_parameter("mugre", float(s.get("mugre", 0.25)))
	_mats[key] = m
	return m


static func _bases() -> Dictionary:
	if not _base.is_empty():
		return _base
	var ruta := str(cfg().get("ruta", "res://assets/generados/senales/senales.glb"))
	_base["_cargado"] = true
	if not ResourceLoader.exists(ruta):
		return _base
	var ps: Variant = load(ruta)
	if not ps is PackedScene:
		return _base
	var raiz: Node = (ps as PackedScene).instantiate()
	for mi: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).mesh != null:
			_base[String(mi.name)] = (mi as MeshInstance3D).mesh
	raiz.free()
	return _base


## Los materiales de una señal con la piel `pk`, por superficie (en caché). La malla es la del GLB,
## compartida (con los LOD del importador); la piel va como material de superficie por instancia.
static func materiales(senal: String, pk: String) -> Array:
	var key := senal + "|" + pk
	if _mallas.has(key):
		return _mallas[key]
	var out: Array = []
	var src: Mesh = _bases().get(senal)
	if src != null:
		for i in src.get_surface_count():
			var mt := src.surface_get_material(i)
			out.append(_material(pk, mt.resource_name if mt != null else "madera"))
	_mallas[key] = out
	return out


## Las señales de un edificio terminado, en el marco del modelo (el frente en +z, como los GLB:
## quien llama le da la media vuelta hacia la cámara). `w`, `h`: la huella en casillas. Null si no
## lleva señal.
static func armar(aj: Dictionary, civ: String, forma: String, w: float, h: float, team: Color) -> Node3D:
	if aj.is_empty() or (aj.get("senales", []) as Array).is_empty():
		return null
	var pk := piel(civ, forma)
	var raiz := Node3D.new()
	raiz.name = "senales"
	# Escala por tamaño de la huella: las señales están hechas para 3×3 (data: escala_por_lado).
	var k_lado := float((cfg().get("escala_por_lado", {}) as Dictionary).get(str(int(minf(w, h))), 1.0))
	for s: Dictionary in aj["senales"]:
		var nombre := str(s.get("senal", ""))
		var mesh: Mesh = _bases().get(nombre)
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		var mats := materiales(nombre, pk)
		for i in mats.size():
			mi.set_surface_override_material(i, mats[i])
		mi.position = Vector3(float(s.get("x", 0.0)) * w / 2.0, 0.0, float(s.get("z", 0.0)) * h / 2.0)
		mi.rotation.y = deg_to_rad(float(s.get("giro", 0.0)))
		mi.scale = Vector3.ONE * float(s.get("escala", 1.0)) * k_lado
		mi.set_instance_shader_parameter("equipo", team)
		mi.extra_cull_margin = 2.0
		raiz.add_child(mi)
	return raiz if raiz.get_child_count() > 0 else null

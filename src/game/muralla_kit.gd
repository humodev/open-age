class_name MurallaKit
extends RefCounted
## Kit modular de murallas y empalizadas (proceso/100-modelos-mejores). Las piezas (medio tramo,
## medio tramo en diagonal, nudo, puerta y torre) salen de Blender piedra por piedra
## (tools/murallas/kit_murallas.py → assets/generados/murallas/<estilo>.glb) y acá se ponen con
## la misma lógica de uniones de Piezas (tramo, esquina, T, punta, diagonal, puerta, torre). Cada
## pieza es una malla compartida: el apoyo en el suelo y la obra van en el sombreador
## (kit_muro.gdshader, uniformes por instancia), así no se arma ningún vértice en GDScript.
## Los LOD los genera el importador de Godot. Solo imagen. Datos: data/arte_kit_murallas.json;
## por preset: graficos.json → efectos.<preset>.murallas_kit (los bajos siguen con Piezas).

const SHADER := preload("res://src/game/shaders/kit_muro.gdshader")
const TEXTURAS := "res://assets/generados/materiales/%s.jpg"

## Lo pone Graficos.aplicar (false en el preset bajo).
static var en_preset := true
static var _cfg := {}
static var _kits := {} # estilo -> {pieza: Mesh} (o {} si no hay GLB)
static var _tex := {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_kit_murallas.json"))
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


## ¿Se arma con el kit el muro de estilo `st` (de Piezas.estilo_muro)?
static func usar(st: Dictionary) -> bool:
	if not en_preset or not bool(cfg().get("activo", false)):
		return false
	return not mallas(String(st.get("estilo", ""))).is_empty()


static func _textura(clase: String) -> Texture2D:
	if clase.is_empty():
		return null
	if not _tex.has(clase):
		var p := TEXTURAS % clase
		_tex[clase] = load(p) if ResourceLoader.exists(p) else null
	return _tex[clase]


## Color base de una superficie según el estilo.
static func _color(sup: Dictionary, nombre_sup: String, estilo: String, st: Dictionary) -> Color:
	var c := String(sup.get("color", "#808080"))
	var colores: Dictionary = (cfg().get("estilos", {}).get(estilo, {}) as Dictionary).get("colores", {})
	if estilo.begins_with("arq/"):
		colores = (cfg().get("modelos", {}).get(estilo.trim_prefix("arq/"), {}) as Dictionary).get("colores", {})
	if colores.has(nombre_sup):
		return Color(String(colores[nombre_sup]))
	if colores.has(c): # p. ej. el ladrillo toma el color de la «piedra» del estilo
		return Color(String(colores[c]))
	match c:
		"piedra":
			return Color(String(st.get("piedra", "#a39c8f")))
		"junta":
			return Color(String(st.get("junta", "#7d776c")))
		"empalizada":
			return Color(String(st.get("color", "#7a5a3a")))
		"revoque":
			var rv: Dictionary = cfg().get("revoque", {})
			return Color(String(rv.get(estilo, rv.get("_defecto", "#e6dfd0"))))
		"equipo":
			return Color(1, 1, 1)
	return Color(c)


static func material(nombre_sup: String, estilo: String, st: Dictionary) -> ShaderMaterial:
	var sups: Dictionary = cfg().get("superficies", {})
	var sup: Dictionary = sups.get(nombre_sup, sups.get("piedra", {}))
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("color", _color(sup, nombre_sup, estilo, st))
	m.set_shader_parameter("es_equipo", String(sup.get("color", "")) == "equipo")
	var tx := _textura(String(sup.get("detalle", "")))
	m.set_shader_parameter("con_detalle", tx != null)
	if tx != null:
		m.set_shader_parameter("det", tx)
	m.set_shader_parameter("escala", 1.0 / maxf(float(sup.get("escala_m", 1.0)), 0.05))
	m.set_shader_parameter("fuerza", float(sup.get("fuerza", 0.6)))
	m.set_shader_parameter("fuerza_normal", float(sup.get("fuerza_normal", 0.7)))
	m.set_shader_parameter("rugosidad", float(sup.get("rugosidad", 0.9)))
	m.set_shader_parameter("metal", float(sup.get("metal", 0.0)))
	m.set_shader_parameter("nivel", float(MaterialEdificio.nivel))
	m.set_shader_parameter("mugre", 0.0 if nombre_sup in ["equipo", "oscuro", "hierro"] else 0.32)
	m.set_shader_parameter("usa_tinte", nombre_sup in ["piedra", "ladrillo", "revoque"])
	return m


## Los colores de un estilo (piedra y junta de arte_edades, o el de la empalizada).
static func st_de(estilo: String) -> Dictionary:
	var muros: Dictionary = CivMeshes.arte().get("muros", {})
	if muros.has(estilo):
		return muros[estilo]
	var em: Dictionary = Piezas.cfg().get("empalizadas", {})
	if em.has(estilo):
		return em[estilo]
	return {}


## Estilo del kit para un material de recinto (data/arte_recintos.json → materiales), o "".
static func estilo_recinto(mat: String) -> String:
	if not en_preset or not bool(cfg().get("activo", false)):
		return ""
	var e := String((cfg().get("recintos", {}).get("por_material", {}) as Dictionary).get(mat, ""))
	if e.is_empty() or mallas(e).is_empty():
		return ""
	return e


## El modelo hecho a mano que reemplaza a un prop de recinto (casa_colonial, capilla, iglesia_cruz…),
## o "" (data/arte_kit_murallas.json → modelos.<nombre>.prop; borrar el renglón vuelve al de cajas).
static func modelo_de_prop(tipo: String) -> String:
	if not en_preset or not bool(cfg().get("activo", false)):
		return ""
	for n: String in cfg().get("modelos", {}):
		if n.begins_with("_"):
			continue
		if String((cfg()["modelos"][n] as Dictionary).get("prop", "")) == tipo and not mallas("arq/" + n).is_empty():
			return n
	return ""


## --- proceso 100 (segunda tanda) --- El modelo hecho a mano que reemplaza a una pieza GLB de
## los recintos (local/tawantinsuyu_kallanka, local/adal_casa…), o "" (data/arte_kit_murallas.json →
## modelos.<nombre>.reemplaza; borrar el renglón vuelve al GLB del pipeline). En el preset bajo
## quedan los GLB de antes, más livianos.
static func modelo_de_pieza(pieza: String) -> String:
	if not en_preset or not bool(cfg().get("activo", false)) or not pieza.begins_with("local/"):
		return ""
	if not _reemplazos.has(pieza):
		var r := ""
		for n: String in cfg().get("modelos", {}):
			if not n.begins_with("_") and String((cfg()["modelos"][n] as Dictionary).get("reemplaza", "")) == pieza and not mallas("arq/" + n).is_empty():
				r = n
		_reemplazos[pieza] = r
	return _reemplazos[pieza]


static var _reemplazos := {}


## Una malla del kit; "<pieza>_sin_equipo": la misma sin los paños (lo sagrado no lleva color).
static func malla(estilo: String, pieza: String) -> Mesh:
	var k := mallas(estilo)
	if k.has(pieza):
		return k[pieza]
	if pieza.ends_with("_sin_equipo") and k.has(pieza.trim_suffix("_sin_equipo")):
		var src: Mesh = k[pieza.trim_suffix("_sin_equipo")]
		var out := ArrayMesh.new()
		for i in src.get_surface_count():
			var mt := src.surface_get_material(i)
			var sm := mt as ShaderMaterial
			if sm != null and bool(sm.get_shader_parameter("es_equipo")):
				continue
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, src.surface_get_arrays(i))
			out.surface_set_material(out.get_surface_count() - 1, mt)
		k[pieza] = out
		return out
	return null


## Tinte del kit para que la piedra (o el revoque, si el material del recinto es claro y el estilo
## va revocado) tome el color del material del recinto; acotado para no quemar las otras capas.
static func tinte_recinto(estilo: String, col: Color) -> Color:
	var sups: Dictionary = cfg().get("superficies", {})
	var st := st_de(estilo)
	var ref := _color(sups.get("piedra", {}), "piedra", estilo, st)
	var rec: Dictionary = cfg().get("estilos", {}).get(estilo, {})
	if float(rec.get("revoque_pct", 0)) >= 50.0 and col.get_luminance() > 0.55:
		ref = _color(sups.get("revoque", {}), "revoque", estilo, st)
	var f := func(a: float, b: float) -> float: return clampf(a / maxf(b, 0.05), 0.75, 1.3)
	return Color(f.call(col.r, ref.r), f.call(col.g, ref.g), f.call(col.b, ref.b))


## Medidas del estilo para escalar las piezas a un recinto: alto, medio grosor, vano, torre.
static func medidas(estilo: String) -> Dictionary:
	var m: Dictionary = (Piezas.cfg()["muros"] as Dictionary).get(estilo, Piezas.cfg()["muros"]["pirca" if estilo == "fina" else "sillar"])
	var am: Dictionary = CivMeshes.arte().get("muros", {})
	var e: Dictionary = am.get(estilo, am.get("pirca" if estilo == "fina" else "sillar", {"alto_cm": 135}))
	var hb := float(m["grosor_cm"][0]) / 200.0
	var A := float(e.get("alto_cm", 135)) / 100.0
	return {"A": A, "hb": hb, "vano": float(m["puerta"]["vano_cm"]) / 200.0, "r_torre": maxf(hb + 0.08, 0.4), "H_torre": A + float(m.get("torre_extra_cm", 120)) / 100.0, "H_puerta": A + 0.28}


## Las mallas del kit de un estilo, con los materiales puestos ({} si no hay GLB).
static func mallas(estilo: String) -> Dictionary:
	if _kits.has(estilo):
		return _kits[estilo]
	var st := st_de(estilo)
	var out := {}
	var ruta := String(cfg().get("ruta", "res://assets/generados/murallas/%s.glb")) % estilo
	if estilo.begins_with("arq/"): # --- edificios hechos a mano (tools/murallas/arquitectura.py)
		ruta = String(cfg().get("ruta_modelos", "res://assets/generados/arquitectura/%s.glb")) % estilo.trim_prefix("arq/")
	if ResourceLoader.exists(ruta):
		var ps: Variant = load(ruta)
		if ps is PackedScene:
			var raiz: Node = (ps as PackedScene).instantiate()
			var mats := {}
			for mi: Node in raiz.find_children("*", "MeshInstance3D", true, false):
				var mesh: Mesh = (mi as MeshInstance3D).mesh
				if mesh == null:
					continue
				for i in mesh.get_surface_count():
					var mt := mesh.surface_get_material(i)
					var nombre := mt.resource_name if mt != null else "piedra"
					if not mats.has(nombre):
						mats[nombre] = material(nombre, estilo, st)
					mesh.surface_set_material(i, mats[nombre])
				out[String(mi.name)] = mesh
			raiz.free()
	_kits[estilo] = out
	return out


static func _var(c: Vector2, d: Vector2, n: int) -> int:
	return int(Piezas._hp(c + d * 0.25, 5) * n) % maxi(n, 1)


## Una pieza puesta: malla, origen (mundo xz y alto), dirección a lo largo, y el suelo en x0, el
## medio y x1 (alto del mundo).
static func _poner(raiz: Node3D, mesh: Mesh, o: Vector3, c: Vector2, y: float, u: Vector2, x0: float, x1: float, hs: Vector3, obra: float, team: Color, escala_x := 1.0) -> void:
	if mesh == null:
		return
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var b := Basis(Vector3.UP, atan2(-u.y, u.x))
	if escala_x != 1.0:
		b = b * Basis.from_scale(Vector3(escala_x, 1, 1))
	mi.transform = Transform3D(b, Vector3(c.x - o.x, y - o.y, c.y - o.z))
	mi.extra_cull_margin = 1.5
	mi.set_instance_shader_parameter("suelo", Vector4(hs.x - y, hs.y - y, hs.z - y, obra))
	mi.set_instance_shader_parameter("tramo", Vector4(x0, x1, 0, 0))
	mi.set_instance_shader_parameter("equipo", team)
	raiz.add_child(mi)


## Muro, empalizada, puerta o torre de una casilla con el kit (mismas uniones que Piezas.muro).
static func armar(e: SimEntity, con: Array, st: Dictionary, pieza: String, team: Color, o: Vector3, obra := 1.0) -> Node3D:
	var estilo := String(st.get("estilo", ""))
	var k := mallas(estilo)
	var raiz := Node3D.new()
	raiz.name = "kit_muro"
	var c := Vector2(e.tx + 0.5, e.ty + 0.5)
	var V := int(cfg().get("variantes", 3))
	var H := func(q: Vector2) -> float: return Piezas.H(q.x, q.y)
	var g0: float = H.call(c)
	if pieza == "puerta":
		var u := Piezas._eje(con)
		var diag := absf(u.x) > 0.01 and absf(u.y) > 0.01
		var Lh := 0.7072 if diag else 0.5
		var hs := Vector3(H.call(c - u * Lh), g0, H.call(c + u * Lh))
		_poner(raiz, k.get("puerta"), o, c, g0, u, -0.5, 0.5, hs, obra, team, 1.4142 if diag else 1.0)
		return raiz
	var segs: Array = []
	if con.is_empty():
		segs = [Vector2i(1, 0), Vector2i(-1, 0)]
	else:
		segs = con
	for d: Vector2i in segs:
		var dv := Vector2(d)
		var diag := d.x != 0 and d.y != 0
		var L := 0.7071 if diag else 0.5
		var u := dv.normalized()
		var hs := Vector3(g0, H.call(c + u * L * 0.5), H.call(c + u * L))
		var nombre := ("diag_%d" if diag else "tramo_%d") % _var(c, dv, V)
		_poner(raiz, k.get(nombre), o, c, g0, u, 0.0, L, hs, obra, team)
	if con.is_empty() or not Piezas._recto(con) or pieza == "torre":
		if pieza != "torre" or not k.has("torre"):
			_poner(raiz, k.get("nudo"), o, c, g0, Vector2(1, 0), 0.0, 1.0, Vector3(g0, g0, g0), obra, team)
	if pieza == "torre" and k.has("torre"):
		var gmin := Piezas._min_suelo(c, 0.4)
		_poner(raiz, k.get("torre"), o, c, (g0 + gmin) * 0.5, Vector2(1, 0), 0.0, 1.0, Vector3.ONE * (g0 + gmin) * 0.5, obra, team)
	return raiz

class_name Estandartes
extends RefCounted
## Estandartes de tela como parte del modelo (proceso/121-estandartes-y-emblema; C-163). Reemplazan el
## mástil suelto del centro (proceso/118) y la bandera de caja de los demás edificios de producción.
##
## Las piezas (colgante, pendón, bandera de asta) salen de Blender (tools/murallas/estandartes.py); la
## tela es la de cada pueblo (tools/murallas/telas.py), con el color del equipo donde dice la máscara,
## el emblema del jugador (Emblemas) y el viento (shaders/estandarte.gdshader). La vara y el asta toman
## la piel del pueblo de las señales (Senales: asta, cuerda, hierro).
##
## Dónde van (data/arte_estandartes.json): `en: frente` cuelga la vara del muro del frente (un rayo
## desde adelante encuentra el muro a esa altura), `en: techo` planta el asta en el techo (un rayo
## desde arriba), `en: suelo` la planta en la huella. Los rayos se tiran una vez por modelo y tamaño
## (caché). Solo imagen: el hash no cambia.

const SHADER := preload("res://src/game/shaders/estandarte.gdshader")

static var _cfg := {}
static var _base := {} # pieza -> Mesh
static var _mats := {} # "<tela>|<girada>" -> ShaderMaterial
static var _lugares := {} # "<modelo>|<tamaño>" -> [[pieza, Transform3D]] en el marco del modelo


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_estandartes.json"))
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


static func activo() -> bool:
	return bool(cfg().get("activo", false)) and not _bases().is_empty()


## La tela (clave de telas) de un pueblo: la suya o la común (los rivales de la IA).
static func tela(civ: String) -> String:
	var t: Dictionary = cfg().get("telas", {})
	return civ if t.has(civ) else "_comun"


static func _bases() -> Dictionary:
	if _base.has("_cargado"):
		return _base
	_base["_cargado"] = true
	var ruta := str(cfg().get("ruta", ""))
	if ruta == "" or not ResourceLoader.exists(ruta):
		_base.clear()
		_base["_cargado"] = true
		return {}
	var ps: Variant = load(ruta)
	if ps is PackedScene:
		var raiz: Node = (ps as PackedScene).instantiate()
		for mi: Node in raiz.find_children("*", "MeshInstance3D", true, false):
			if (mi as MeshInstance3D).mesh != null:
				_base[String(mi.name)] = (mi as MeshInstance3D).mesh
		raiz.free()
	var out := _base.duplicate()
	out.erase("_cargado")
	return out


static func _malla(pieza: String) -> Mesh:
	_bases()
	return _base.get(pieza)


static func material_tela(tk: String, girada: bool) -> ShaderMaterial:
	var key := "%s|%s" % [tk, girada]
	if _mats.has(key):
		return _mats[key]
	var tc: Dictionary = (cfg().get("telas", {}) as Dictionary).get(tk, {})
	var fmt := str(cfg().get("texturas", "res://assets/generados/estandartes/%s_%s.png"))
	var m := ShaderMaterial.new()
	m.shader = SHADER
	for par in [["tela", "tela"], ["mascara", "mascara"]]:
		var p := fmt % [par[1], tk]
		if ResourceLoader.exists(p):
			m.set_shader_parameter(par[0], load(p))
	if Emblemas.hoja() != null:
		m.set_shader_parameter("emblemas", Emblemas.hoja())
	m.set_shader_parameter("hoja", Emblemas.grilla())
	var ec: Array = tc.get("emblema", [0.5, 0.46, 0.6])
	m.set_shader_parameter("emblema_caja", Vector3(float(ec[0]), float(ec[1]), float(ec[2])))
	m.set_shader_parameter("girada", girada)
	var vi: Dictionary = cfg().get("viento", {})
	m.set_shader_parameter("viento_amp", float(vi.get("amp", 0.07)))
	m.set_shader_parameter("viento_frec", float(vi.get("frec", 1.7)))
	m.set_shader_parameter("viento_ondas", float(vi.get("ondas", 1.6)))
	_mats[key] = m
	return m


## Una pieza armada: la tela con su material y el asta con la piel del pueblo. El frente en +z.
static func pieza(nombre: String, civ: String, forma: String, team: Color, emblema: int, fase: float) -> MeshInstance3D:
	var mesh := _malla(nombre)
	if mesh == null:
		return null
	var mi := MeshInstance3D.new()
	mi.name = nombre
	mi.mesh = mesh
	var tk := tela(civ)
	var pk := Senales.piel(civ, forma)
	for i in mesh.get_surface_count():
		var mt := mesh.surface_get_material(i)
		var sup := mt.resource_name if mt != null else "asta"
		if sup == "tela":
			mi.set_surface_override_material(i, material_tela(tk, nombre == "bandera"))
		else:
			mi.set_surface_override_material(i, Senales._material(pk, sup))
	mi.set_instance_shader_parameter("equipo", team)
	mi.set_instance_shader_parameter("emblema", float(emblema))
	mi.set_instance_shader_parameter("fase", fase)
	mi.extra_cull_margin = 1.0
	return mi


## Las piezas de un centro (u otro papel con lugares propios) sobre `model`, ya puesto en `outer`
## (media vuelta). Devuelve el nodo (en el marco del modelo, con la media vuelta) o null.
static func armar_en_modelo(outer: Node3D, model: Node3D, yaw: float, modelo: String, lista: Array, body: float,
		civ: String, forma: String, team: Color, emblema: int, semilla: int, cerco: Node3D = null) -> Node3D:
	if not activo() or lista.is_empty():
		return null
	var raiz := Node3D.new()
	raiz.name = "estandartes"
	raiz.rotation.y = yaw
	outer.add_child(raiz)
	var key := "%s|%.2f|%.3f|%.3f|%s" % [modelo, body, model.scale.y, model.position.z, "c" if cerco != null else ""]
	if not _lugares.has(key):
		_lugares[key] = _buscar_lugares(raiz, model, lista, body, cerco)
	var k := 0
	for l: Array in _lugares[key]:
		var mi := pieza(str(l[0]), civ, forma, team, emblema, float((semilla * 37 + k * 11) % 628) / 100.0)
		k += 1
		if mi == null:
			continue
		mi.transform = l[1]
		raiz.add_child(mi)
	if raiz.get_child_count() == 0:
		raiz.queue_free()
		return null
	return raiz


## La bandera de asta de los edificios de producción, plantada en la huella (w, h en casillas).
static func armar_en_huella(parent: Node3D, lista: Array, w: float, h: float, civ: String, forma: String, team: Color,
		emblema: int, semilla: int) -> int:
	if not activo():
		return 0
	var n := 0
	var lado := minf(w, h)
	for s: Dictionary in lista:
		var mi := pieza(str(s.get("pieza", "bandera")), civ, forma, team, emblema, float((semilla * 37 + n * 11) % 628) / 100.0)
		if mi == null:
			continue
		var esc := float(s.get("escala", 1.0)) * clampf(lado / float(cfg().get("escala_ref", 3.4)), 0.6, 1.4)
		mi.position = Vector3(float(s.get("x", 0.0)) * w / 2.0, 0.0, float(s.get("z", 0.0)) * h / 2.0)
		mi.rotation.y = deg_to_rad(float(s.get("giro", 0.0)))
		mi.scale = Vector3.ONE * esc
		parent.add_child(mi)
		n += 1
	return n


## Las piezas de un modelo: las suyas (modelos.<nombre>) o las del papel.
static func lista_de(modelo: String, papel: String) -> Array:
	var pm: Dictionary = cfg().get("modelos", {})
	if pm.has(modelo) and pm[modelo] is Array:
		return pm[modelo]
	var p: Variant = cfg().get(papel, [])
	return p if p is Array else []


# ---------------------------------------------------------------- dónde va cada pieza

## Los triángulos del modelo en el marco de `raiz` (el del modelo: frente en +z).
static func _triangulos(raiz: Node3D, model: Node3D) -> PackedVector3Array:
	var out := PackedVector3Array()
	if model == null:
		return out
	var inv := raiz.transform.affine_inverse()
	_juntar(model, inv * model.transform, out)
	return out


static func _juntar(n: Node, xf: Transform3D, out: PackedVector3Array) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (n as MeshInstance3D).visible:
		var f := (n as MeshInstance3D).mesh.get_faces()
		for i in f.size():
			out.append(xf * f[i])
	for c in n.get_children():
		if c is Node3D:
			_juntar(c, xf * (c as Node3D).transform, out)


## El primer triángulo que corta el rayo (o INF).
static func _rayo(tri: PackedVector3Array, desde: Vector3, dir: Vector3) -> float:
	var mejor := INF
	var i := 0
	var n := tri.size()
	while i + 2 < n:
		var a := tri[i]
		var b := tri[i + 1]
		var c := tri[i + 2]
		i += 3
		# descarte rápido por caja (los rayos van por un eje)
		if dir.z != 0.0:
			if desde.x < minf(a.x, minf(b.x, c.x)) or desde.x > maxf(a.x, maxf(b.x, c.x)) \
					or desde.y < minf(a.y, minf(b.y, c.y)) or desde.y > maxf(a.y, maxf(b.y, c.y)):
				continue
		else:
			if desde.x < minf(a.x, minf(b.x, c.x)) or desde.x > maxf(a.x, maxf(b.x, c.x)) \
					or desde.z < minf(a.z, minf(b.z, c.z)) or desde.z > maxf(a.z, maxf(b.z, c.z)):
				continue
		var p: Variant = Geometry3D.ray_intersects_triangle(desde, dir, a, b, c)
		if p != null:
			mejor = minf(mejor, ((p as Vector3) - desde).length())
	return mejor


static func _buscar_lugares(raiz: Node3D, model: Node3D, lista: Array, body: float, cerco: Node3D = null) -> Array:
	var tri := _triangulos(raiz, model)
	if tri.is_empty():
		return []
	# La caja es la del modelo (las fracciones x, y, z); los rayos ven también el cerco (en el cerco de
	# empalizada los paños cuelgan de la estacada, a los lados de la puerta).
	var caja := AABB(tri[0], Vector3.ZERO)
	for p in tri:
		caja = caja.expand(p)
	tri.append_array(_triangulos(raiz, cerco))
	var cx := caja.get_center().x
	var cz := caja.get_center().z
	var hx := caja.size.x / 2.0
	var hz := caja.size.z / 2.0
	var alto := caja.end.y
	var k_cuerpo := clampf(body / float(cfg().get("escala_ref", 3.4)), 0.5, 1.6)
	var out: Array = []
	for s: Dictionary in lista:
		var nombre := str(s.get("pieza", "colgante"))
		var esc := float(s.get("escala", 1.0)) * k_cuerpo
		var en := str(s.get("en", "frente"))
		var x := cx + float(s.get("x", 0.0)) * hx
		var pos := Vector3.ZERO
		var giro := deg_to_rad(float(s.get("giro", 0.0)))
		match en:
			"frente":
				var y := float(s.get("y", 0.6)) * alto
				var z0 := caja.end.z + 3.0
				var d := _rayo(tri, Vector3(x, y, z0), Vector3(0, 0, -1))
				if d == INF:
					continue
				var z := z0 - d + float(s.get("separar", 0.04))
				pos = Vector3(x, y - 0.35 * esc, z) # el clavo de la pieza queda a la altura pedida
			"techo":
				var z := cz + float(s.get("z", 0.0)) * hz
				var d := _rayo(tri, Vector3(x, alto + 1.0, z), Vector3(0, -1, 0))
				if d == INF:
					continue
				pos = Vector3(x, alto + 1.0 - d - float(s.get("hundir", 0.05)), z)
			_:
				pos = Vector3(x, 0.0, cz + float(s.get("z", 0.0)) * hz)
		var b := Basis(Vector3.UP, giro).scaled(Vector3.ONE * esc)
		out.append([nombre, Transform3D(b, pos)])
	return out

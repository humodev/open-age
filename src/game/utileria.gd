class_name Utileria
extends RefCounted
## --- materiales (proceso/93-materiales-y-sonido) --- Utilería alrededor de los edificios: cestos,
## vasijas, troncos, leña, fogones, morteros o batanes, sacos, cercos y frutos, según el papel del
## edificio y el pueblo (data/utileria.json, con las reglas de los historiadores). Escaneos CC0 de
## Poly Haven y piezas hechas en Blender, en UN atlas (assets/generados/utileria/).
##
## Va como hija del nodo del edificio (WorldView._settle_building): así sigue la niebla y la memoria
## de la vista (un edificio enemigo que no se ve no muestra su patio) y se va con él. Todas las
## piezas de un edificio son UNA malla (una llamada de dibujo), compartida por los edificios del
## mismo pueblo, tipo, tamaño, variante y nivel; se deja de dibujar lejos de la cámara (rango de
## visibilidad: el LOD) y su cantidad depende del preset (graficos.json → efectos.*.utileria).
## Solo imagen: la simulación no la ve.

const DATOS := "res://assets/generados/utileria/utileria.json"
const VARIANTES := 3

static var nivel := 3
static var _cfg := {}
static var _piezas := {} # nombre -> [PackedVector3Array pos, nor, PackedVector2Array uv]
static var _mallas := {} # clave -> ArrayMesh
static var _material: StandardMaterial3D


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/utileria.json"))
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


## Cambia el nivel: los edificios nuevos llevan hasta por_nivel[n-1] piezas; con 0 se esconde todo.
static func calidad(n: int) -> void:
	nivel = clampi(n, 0, 3)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		for nd in tree.get_nodes_in_group("utileria"):
			(nd as Node3D).visible = nivel > 0


static func _cargar() -> bool:
	if not _piezas.is_empty():
		return true
	if not FileAccess.file_exists(DATOS):
		return false
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATOS))
	if not raw is Dictionary:
		return false
	for k: String in (raw as Dictionary).get("piezas", {}):
		var p: Dictionary = raw["piezas"][k]
		var pos := Marshalls.base64_to_raw(p["pos"]).to_float32_array()
		var nor := Marshalls.base64_to_raw(p["nor"]).to_float32_array()
		var uv := Marshalls.base64_to_raw(p["uv"]).to_float32_array()
		var vp := PackedVector3Array()
		var vn := PackedVector3Array()
		var vu := PackedVector2Array()
		for i in pos.size() / 3:
			vp.append(Vector3(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2]))
			vn.append(Vector3(nor[i * 3], nor[i * 3 + 1], nor[i * 3 + 2]))
			vu.append(Vector2(uv[i * 2], uv[i * 2 + 1]))
		_piezas[k] = [vp, vn, vu]
	_material = StandardMaterial3D.new()
	_material.albedo_texture = load(str(raw.get("atlas", "")))
	_material.vertex_color_use_as_albedo = true
	_material.roughness = 0.9
	_material.metallic_specular = 0.25
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return true


## Qué piezas lleva un tipo de edificio de un pueblo, en orden (las primeras salen en el nivel 1).
static func lista(tipo: String, civ: String) -> Array:
	var c := cfg()
	var base: Array = (c.get("por_papel", {}) as Dictionary).get(tipo, []).duplicate(true)
	var pp: Dictionary = (c.get("por_pueblo", {}) as Dictionary).get(civ, {})
	var cambiar: Dictionary = pp.get("cambiar", {})
	var quitar: Array = pp.get("quitar", [])
	for it: Array in pp.get("poner", []):
		if str(it[0]) == tipo:
			base.insert(1, [it[1], it[2]])
	var out := []
	for it: Array in base:
		var nombre := str(cambiar.get(str(it[0]), str(it[0])))
		if nombre in quitar:
			continue
		for i in int(it[1]):
			out.append(nombre)
	return out


## --- proceso/125 --- Lo que se suma con la edad (de la II a `edad`, en orden): por_edad del papel y
## del pueblo, con sus reglas de cambiar y quitar.
static func lista_edad(tipo: String, civ: String, edad: int) -> Array:
	var c := cfg()
	var pe: Dictionary = c.get("por_edad", {})
	var pp: Dictionary = (c.get("por_pueblo", {}) as Dictionary).get(civ, {})
	var cambiar: Dictionary = pp.get("cambiar", {})
	var quitar: Array = pp.get("quitar", [])
	var out := []
	for ed in range(2, edad + 1):
		var items: Array = ((pe.get(str(ed), {}) as Dictionary).get(tipo, []) as Array).duplicate()
		for it: Array in (pp.get("por_edad", {}) as Dictionary).get(str(ed), []):
			if str(it[0]) == tipo:
				items.append([it[1], it[2]])
		for it: Array in items:
			var nombre := str(cambiar.get(str(it[0]), str(it[0])))
			if nombre in quitar:
				continue
			for i in int(it[1]):
				out.append(nombre)
	return out


## Viste el edificio `e` (ya puesto en `root`): agrega la malla de su utilería.
## --- proceso/125 --- `edad`: la del dueño; lo de su edad se suma en un segundo anillo (por_edad) y
## el edificio se rehace al subir (WorldView._build_struct).
static func vestir(root: Node3D, e: SimEntity, civ: String, edad := 1) -> void:
	var c := cfg()
	if nivel <= 0 or not bool(c.get("activo", true)) or not Ambiente.realismo_on:
		return
	if e.def.get("sagrado", false) or e.def.get("transitable", false):
		return
	var nombres := lista(e.type, civ)
	var extra := lista_edad(e.type, civ, edad)
	if (nombres.is_empty() and extra.is_empty()) or not _cargar():
		return
	var tope: Array = c.get("por_nivel", [3, 6, 10])
	var n := mini(nombres.size(), int(tope[clampi(nivel - 1, 0, tope.size() - 1)]))
	var pne: Array = c.get("por_nivel_edad", [])
	var n_ed := 0
	if not pne.is_empty():
		var fila: Array = pne[clampi(nivel - 1, 0, pne.size() - 1)]
		n_ed = clampi(int(fila[clampi(edad - 1, 0, fila.size() - 1)]) - n, 0, extra.size())
	var variante := posmod(e.id * 7919, VARIANTES)
	var clave := "%s|%s|%d|%d|%d|%d|%d" % [civ, e.type, e.w, e.h, variante, n, n_ed]
	if not _mallas.has(clave):
		_mallas[clave] = _armar(nombres.slice(0, n), e.w, e.h, hash(clave), extra.slice(0, n_ed))
	var malla: ArrayMesh = _mallas[clave]
	if malla == null:
		return
	var mi := MeshInstance3D.new()
	mi.name = "Utileria"
	mi.mesh = malla
	mi.material_override = _material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if nivel >= 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = float(c.get("hasta", 58))
	mi.visibility_range_end_margin = float(c.get("margen_hasta", 8))
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	mi.add_to_group("utileria")
	root.add_child(mi)


## Una malla con todas las piezas alrededor de una huella de w × h casillas (centro en 0).
static func _armar(nombres: Array, w: int, h: int, semilla: int, de_edad: Array = []) -> ArrayMesh:
	var c := cfg()
	var defs: Dictionary = c.get("piezas", {})
	var fuera_base: Array = c.get("fuera_cm", [-20, 45])
	var fuera := fuera_base
	var n_base := nombres.size()
	nombres = nombres + de_edad
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var hw := w / 2.0 - CivMeshes.margin()
	var hh := h / 2.0 - CivMeshes.margin()
	var puestos: Array = [] # [Vector2, radio]
	var vp := PackedVector3Array()
	var vn := PackedVector3Array()
	var vu := PackedVector2Array()
	var vc := PackedColorArray()
	for idx in nombres.size():
		var nombre: String = nombres[idx]
		fuera = fuera_base if idx < n_base else (c.get("fuera_edad_cm", fuera_base) as Array) # --- proceso/125 ---
		if not _piezas.has(nombre) or not defs.has(nombre):
			continue
		var d: Dictionary = defs[nombre]
		var tam := float(d.get("tam", 0.4))
		var r := tam * 0.5
		var lugar := Vector2.INF
		var lado_ok := 0
		for intento in 16:
			# Un lado de la huella al azar (más largo, más probable) y un punto a lo largo.
			var lado := rng.randi_range(0, 3)
			var largo := (hw if lado < 2 else hh) * 2.0
			var t := rng.randf_range(-0.5, 0.5) * maxf(largo - tam, 0.1)
			var sale := rng.randf_range(float(fuera[0]), float(fuera[1])) / 100.0 + r
			var p := Vector2.ZERO
			match lado:
				0: p = Vector2(t, -hh - sale)
				1: p = Vector2(t, hh + sale)
				2: p = Vector2(-hw - sale, t)
				_: p = Vector2(hw + sale, t)
			var libre := true
			for q: Array in puestos:
				if p.distance_to(q[0]) < (r + float(q[1])) * 0.8:
					libre = false
					break
			if libre:
				lugar = p
				lado_ok = lado
				break
		if lugar == Vector2.INF:
			continue
		puestos.append([lugar, r])
		var giro := rng.randf() * TAU if bool(c.get("giro_azar", true)) else 0.0
		if bool(d.get("alinear", false)): # --- proceso/125 --- cercos, puestos y cuerdas, paralelos al lado
			giro = (0.0 if lado_ok < 2 else PI * 0.5) + rng.randf_range(-0.15, 0.15)
		var col := Color(String(d.get("color", "ffffff")))
		var b := rng.randf_range(0.88, 1.05)
		col = Color(col.r * b, col.g * b, col.b * b)
		var monton := int(d.get("monton", 1))
		for k in monton:
			var off := Vector3.ZERO
			if monton > 1:
				off = Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * tam * 0.9
				off.y = tam * 0.3 * float(k / 3)
			var xf := Transform3D(Basis(Vector3.UP, giro + k * 1.3).scaled(Vector3.ONE * tam * rng.randf_range(0.9, 1.1)), Vector3(lugar.x, -0.02, lugar.y) + off)
			var pz: Array = _piezas[nombre]
			var pp: PackedVector3Array = pz[0]
			var pn: PackedVector3Array = pz[1]
			var pu: PackedVector2Array = pz[2]
			for i in pp.size():
				vp.append(xf * pp[i])
				vn.append((xf.basis * pn[i]).normalized())
				vu.append(pu[i])
				vc.append(col)
	if vp.is_empty():
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vp
	arr[Mesh.ARRAY_NORMAL] = vn
	arr[Mesh.ARRAY_TEX_UV] = vu
	arr[Mesh.ARRAY_COLOR] = vc
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

class_name Meshes
extends RefCounted
## Piezas de maqueta construidas con primitivas y fusionadas en una malla por tipo (docs/07).
## Convención: el frente de una unidad mira hacia +Z.

static var _mats := {}
static var _cache := {}


static func mat(c: Color, rough: float = 0.88, emission: float = 0.0) -> StandardMaterial3D:
	var key := "%s_%.2f_%.2f" % [c.to_html(), rough, emission]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.vertex_color_use_as_albedo = true # permite oscurecer instancias en la niebla
	m.metallic_specular = 0.25
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	_mats[key] = m
	return m


## Fusiona partes [malla, transform, color] en una ArrayMesh con una superficie por color.
static func merge(parts: Array) -> ArrayMesh:
	var by_color := {}
	var order: Array = []
	for part in parts:
		var c: Color = part[2]
		var key := c.to_html()
		if not by_color.has(key):
			by_color[key] = []
			order.append(key)
		by_color[key].append(part)
	var out := ArrayMesh.new()
	for key in order:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part in by_color[key]:
			st.append_from(part[0], 0, part[1])
		st.generate_normals()
		var arrays := st.commit_to_arrays()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var c: Color = by_color[key][0][2]
		var emission: float = by_color[key][0][3] if by_color[key][0].size() > 3 else 0.0
		out.surface_set_material(out.get_surface_count() - 1, mat(c, 0.88, emission))
	return out


## De frente a la cámara: media vuelta alrededor del eje vertical para las partes desde `first`.
## Los edificios se arman con la puerta en +z y la cámara mira hacia +x+z (RtsCamera.YAW_DEG),
## así que el frente queda en -z, del lado que se ve. La media vuelta conserva la huella (w×d),
## el margen y el centro (proceso/24, 4e).
static func face_camera(p: Array, first := 0) -> void:
	var turn := Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
	for i in range(first, p.size()):
		p[i][1] = turn * (p[i][1] as Transform3D)


static func xf(pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> Transform3D:
	var b := Basis.from_euler(rot_deg * (PI / 180.0)).scaled(scl)
	return Transform3D(b, pos)


static func box(sx: float, sy: float, sz: float) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = Vector3(sx, sy, sz)
	return m


static func cyl(r_top: float, r_bot: float, hgt: float, seg: int = 12) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = r_top
	m.bottom_radius = r_bot
	m.height = hgt
	m.radial_segments = seg
	m.rings = 1
	return m


static func sphere(r: float, seg: int = 12) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = seg
	m.rings = seg / 2
	return m


static func capsule(r: float, hgt: float) -> CapsuleMesh:
	var m := CapsuleMesh.new()
	m.radius = r
	m.height = hgt
	m.radial_segments = 12
	m.rings = 4
	return m


static func prism(sx: float, sy: float, sz: float) -> PrismMesh:
	var m := PrismMesh.new()
	m.size = Vector3(sx, sy, sz)
	return m


# ---------------------------------------------------------------- Unidades

static func unit_mesh(type: String, team: Color) -> ArrayMesh:
	var key := "u_%s_%s" % [type, team.to_html()]
	if _cache.has(key):
		return _cache[key]
	var p: Array = []
	var clay := Palette.CLAY
	var shade := Palette.CLAY_SHADE
	match type:
		"aldeano":
			p.append([capsule(0.17, 0.6), xf(Vector3(0, 0.32, 0)), clay])
			p.append([sphere(0.12), xf(Vector3(0, 0.74, 0)), clay])
			p.append([cyl(0.178, 0.178, 0.07), xf(Vector3(0, 0.42, 0)), team])
			p.append([cyl(0.16, 0.2, 0.06, 10), xf(Vector3(0, 0.83, 0)), shade]) # sombrero
		"guerrero":
			p.append([capsule(0.22, 0.72), xf(Vector3(0, 0.38, 0)), clay])
			p.append([sphere(0.135), xf(Vector3(0, 0.86, 0)), clay])
			p.append([cyl(0.226, 0.226, 0.1), xf(Vector3(0, 0.52, 0)), team])
			p.append([box(0.3, 0.06, 0.12), xf(Vector3(0, 0.96, 0)), team]) # tocado
			p.append([cyl(0.025, 0.03, 0.5, 6), xf(Vector3(0.27, 0.55, 0.12), Vector3(35, 0, 0)), Palette.WOOD_BEAM])
			p.append([sphere(0.09, 8), xf(Vector3(0.27, 0.74, 0.27)), Palette.CLAY_DARK]) # maza
		"hondero":
			p.append([capsule(0.15, 0.66), xf(Vector3(0, 0.34, 0)), clay])
			p.append([sphere(0.115), xf(Vector3(0, 0.78, 0)), clay])
			p.append([cyl(0.155, 0.155, 0.07), xf(Vector3(0, 0.46, 0)), team])
			p.append([cyl(0.018, 0.018, 0.42, 6), xf(Vector3(0.12, 0.66, 0.2), Vector3(70, 0, 0)), Palette.WOOD_BEAM]) # brazo extendido
			p.append([sphere(0.05, 6), xf(Vector3(0.12, 0.74, 0.4)), Palette.STONE_DARK])
			p.append([box(0.22, 0.12, 0.08), xf(Vector3(-0.1, 0.42, -0.14)), shade]) # bolsa
		"explorador":
			# Corredor: cuerpo delgado inclinado hacia adelante, vincha de equipo, bastón y morral.
			p.append([capsule(0.14, 0.62), xf(Vector3(0, 0.34, 0.03), Vector3(12, 0, 0)), clay])
			p.append([sphere(0.11), xf(Vector3(0, 0.74, 0.1)), clay])
			p.append([cyl(0.115, 0.115, 0.05), xf(Vector3(0, 0.78, 0.1)), team])
			p.append([box(0.05, 0.05, 0.22), xf(Vector3(0, 0.78, -0.08)), team]) # cintas
			p.append([cyl(0.015, 0.015, 1.05, 6), xf(Vector3(0.16, 0.5, 0.12), Vector3(18, 0, 0)), Palette.WOOD_BEAM])
			p.append([box(0.18, 0.2, 0.1), xf(Vector3(-0.02, 0.48, -0.15)), shade])
		"ariete":
			# Armazón con techo a dos aguas, ruedas y tronco con punta.
			for z in [-0.45, 0.45]:
				for x in [-0.42, 0.42]:
					p.append([cyl(0.18, 0.18, 0.08, 12), xf(Vector3(x, 0.18, z), Vector3(0, 0, 90)), Palette.TRUNK])
			p.append([box(0.8, 0.08, 1.3), xf(Vector3(0, 0.3, 0)), Palette.WOOD_BEAM])
			for z in [-0.5, 0.5]:
				for x in [-0.36, 0.36]:
					p.append([box(0.07, 0.6, 0.07), xf(Vector3(x, 0.62, z)), Palette.WOOD_BEAM])
			p.append([prism(0.95, 0.4, 1.4), xf(Vector3(0, 1.1, 0)), Palette.ROOF])
			p.append([box(0.97, 0.06, 1.42), xf(Vector3(0, 0.92, 0)), team])
			p.append([cyl(0.1, 0.11, 1.5, 8), xf(Vector3(0, 0.62, 0.15), Vector3(90, 0, 0)), Palette.TRUNK])
			p.append([cyl(0.0, 0.12, 0.25, 8), xf(Vector3(0, 0.62, 1.02), Vector3(90, 0, 0)), Palette.STONE_DARK])
		"catapulta": # --- paso 4 --- asedio de área: armazón con brazo y cuchara
			for z in [-0.4, 0.4]:
				for x in [-0.38, 0.38]:
					p.append([cyl(0.16, 0.16, 0.08, 12), xf(Vector3(x, 0.16, z), Vector3(0, 0, 90)), Palette.TRUNK])
			p.append([box(0.75, 0.12, 1.2), xf(Vector3(0, 0.3, 0)), Palette.WOOD_BEAM])
			for x in [-0.3, 0.3]:
				p.append([box(0.08, 0.7, 0.08), xf(Vector3(x, 0.7, -0.1)), Palette.WOOD_BEAM])
			p.append([box(0.7, 0.08, 0.08), xf(Vector3(0, 1.0, -0.1)), team])
			p.append([cyl(0.04, 0.04, 1.2, 6), xf(Vector3(0, 0.75, 0.15), Vector3(-55, 0, 0)), Palette.WOOD_BEAM])
			p.append([cyl(0.14, 0.1, 0.1, 8), xf(Vector3(0, 1.22, 0.5)), Palette.STONE_DARK])
		"lancero":
			p.append([capsule(0.2, 0.7), xf(Vector3(0, 0.37, 0)), clay])
			p.append([sphere(0.125), xf(Vector3(0, 0.84, 0)), clay])
			p.append([cyl(0.13, 0.15, 0.08, 10), xf(Vector3(0, 0.95, 0)), Palette.CLAY_DARK]) # casco
			p.append([cyl(0.26, 0.26, 0.05, 16), xf(Vector3(0.02, 0.48, 0.24), Vector3(90, 0, 0)), team]) # escudo
			p.append([cyl(0.12, 0.12, 0.06, 12), xf(Vector3(0.02, 0.48, 0.27), Vector3(90, 0, 0)), Palette.CLAY_SHADE])
			p.append([cyl(0.018, 0.018, 1.6, 6), xf(Vector3(-0.24, 0.8, 0.05)), Palette.WOOD_BEAM]) # lanza
			p.append([cyl(0.0, 0.045, 0.16, 6), xf(Vector3(-0.24, 1.66, 0.05)), Palette.CLAY_DARK])
	var mesh := merge(p)
	_cache[key] = mesh
	return mesh


## Cuadrúpedo de maqueta: llama, chilihueque, cabra, búfalo, cerdo o venado (proceso/23).
## `deer`: patas más largas y cuernos chicos.
static func animal_mesh(col: Color, deer: bool = false) -> ArrayMesh:
	var key := "animal_%s_%s" % [col.to_html(), deer]
	if _cache.has(key):
		return _cache[key]
	var p: Array = []
	var leg := 0.34 if deer else 0.26
	p.append([sphere(0.22, 10), xf(Vector3(0, leg + 0.12, 0), Vector3.ZERO, Vector3(1.0, 0.75, 1.55)), col])
	p.append([cyl(0.07, 0.09, 0.32, 8), xf(Vector3(0, leg + 0.3, 0.3), Vector3(-35, 0, 0)), col])
	p.append([sphere(0.1, 8), xf(Vector3(0, leg + 0.43, 0.42), Vector3.ZERO, Vector3(0.8, 0.8, 1.2)), col.darkened(0.1)])
	for c in [Vector2(-0.11, 0.2), Vector2(0.11, 0.2), Vector2(-0.11, -0.2), Vector2(0.11, -0.2)]:
		p.append([cyl(0.035, 0.03, leg, 6), xf(Vector3(c.x, leg / 2.0, c.y)), col.darkened(0.25)])
	if deer:
		for sx in [-0.05, 0.05]:
			p.append([cyl(0.01, 0.015, 0.16, 5), xf(Vector3(sx, leg + 0.55, 0.4), Vector3(-20, 0, sx * 300)), Color("d9c9a8")])
	var m := merge(p)
	_cache[key] = m
	return m


static func team_disc(team: Color, r: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = cyl(r, r, 0.02, 20)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(team, 0.55)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = 0.012
	return mi


# ---------------------------------------------------------------- Edificios

static func building_mesh(type: String, team: Color) -> ArrayMesh:
	# --- fluidez 7 --- la maqueta común decide su estandarte por el tipo (si no viene de CivMeshes)
	if bandera_fijada:
		return _building_mesh(type, team)
	bandera_fijada = true
	bandera_on = CivMeshes.bandera_maqueta(type)
	bandera_k = CivMeshes.bandera_escala()
	var m := _building_mesh(type, team)
	bandera_on = true
	bandera_k = 1.0
	bandera_fijada = false
	return m


static func _building_mesh(type: String, team: Color) -> ArrayMesh:
	var key := "b_%s_%s_%s" % [type, team.to_html(), bandera_firma()]
	if _cache.has(key):
		return _cache[key]
	var p: Array = []
	var clay := Palette.CLAY
	var shade := Palette.CLAY_SHADE
	var dark := Palette.CLAY_DARK
	var roof := Palette.ROOF
	match type:
		"ingenio":
			# Ingenio de azúcar: casa de molienda con techo de teja, rueda, chimenea y fardos de caña.
			var tile := Color("9c4a32")
			var wood := Palette.WOOD_BEAM
			p.append([box(2.4, 1.4, 1.8), xf(Vector3(-0.2, 0.7, 0)), Color("d8cdb6")])
			p.append([box(2.7, 0.25, 2.1), xf(Vector3(-0.2, 1.5, 0)), tile])
			p.append([box(2.2, 0.3, 1.6), xf(Vector3(-0.2, 1.75, 0)), tile.darkened(0.1)])
			p.append([cyl(0.18, 0.24, 2.4, 8), xf(Vector3(0.8, 1.6, -0.6)), Color("8a7a66")])
			p.append([cyl(0.9, 0.9, 0.18, 14), xf(Vector3(1.25, 0.95, 0.35), Vector3(0, 0, 90)), wood])
			p.append([cyl(0.12, 0.12, 0.5, 8), xf(Vector3(1.25, 0.95, 0.35), Vector3(0, 0, 90)), wood.darkened(0.3)])
			for i in 4:
				p.append([cyl(0.08, 0.08, 1.1, 6), xf(Vector3(-1.2 + i * 0.22, 0.2, 1.15), Vector3(0, 0, 90)), Color("8fae4f")])
			p.append([box(0.12, 1.1, 0.12), xf(Vector3(-1.4, 0.55, -0.9)), wood])
			p.append([box(0.12, 1.1, 0.12), xf(Vector3(1.0, 0.55, -0.9)), wood])
		"centro":
			p.append([box(3.8, 0.3, 3.8), xf(Vector3(0, 0.15, 0)), dark])
			p.append([box(3.4, 0.2, 3.4), xf(Vector3(0, 0.4, 0)), shade])
			p.append([box(2.4, 1.3, 2.0), xf(Vector3(0, 1.15, -0.2)), clay])
			p.append([prism(2.7, 0.9, 2.3), xf(Vector3(0, 2.25, -0.2)), roof])
			p.append([box(2.72, 0.08, 0.12), xf(Vector3(0, 1.82, 0.95)), team])
			p.append([box(0.9, 0.85, 1.0), xf(Vector3(-1.2, 0.92, 0.9)), clay])
			p.append([prism(1.05, 0.55, 1.15), xf(Vector3(-1.2, 1.62, 0.9)), roof])
			p.append([box(0.9, 0.85, 1.0), xf(Vector3(1.2, 0.92, 0.9)), clay])
			p.append([prism(1.05, 0.55, 1.15), xf(Vector3(1.2, 1.62, 0.9)), roof])
			p.append([box(0.6, 0.8, 0.06), xf(Vector3(0, 0.9, 0.82)), Palette.WOOD_BEAM]) # puerta
			_banner(p, Vector3(1.55, 0.5, -1.4), 2.6, team)
			_banner(p, Vector3(-1.55, 0.5, -1.4), 2.6, team)
		"casa":
			p.append([box(1.7, 0.15, 1.5), xf(Vector3(0, 0.075, 0)), dark])
			p.append([box(1.4, 0.75, 1.15), xf(Vector3(0, 0.52, 0)), clay])
			p.append([prism(1.6, 0.6, 1.3), xf(Vector3(0, 1.2, 0), Vector3(0, 90, 0)), roof])
			p.append([box(0.32, 0.5, 0.05), xf(Vector3(0.2, 0.4, 0.58)), Palette.WOOD_BEAM])
			p.append([box(0.3, 0.08, 0.06), xf(Vector3(0.2, 0.7, 0.6)), team])
		"deposito":
			p.append([box(1.8, 0.12, 1.8), xf(Vector3(0, 0.06, 0)), dark])
			for c in [Vector2(-0.75, -0.75), Vector2(0.75, -0.75), Vector2(-0.75, 0.75), Vector2(0.75, 0.75)]:
				p.append([box(0.12, 1.0, 0.12), xf(Vector3(c.x, 0.6, c.y)), Palette.WOOD_BEAM])
			p.append([prism(1.9, 0.45, 1.9), xf(Vector3(0, 1.32, 0)), roof])
			p.append([box(0.5, 0.4, 0.5), xf(Vector3(-0.35, 0.32, -0.2), Vector3(0, 15, 0)), shade])
			p.append([box(0.4, 0.32, 0.4), xf(Vector3(0.35, 0.28, 0.1), Vector3(0, -10, 0)), shade])
			p.append([cyl(0.18, 0.2, 0.42), xf(Vector3(0.1, 0.33, -0.45)), dark])
			_banner(p, Vector3(0.82, 0.12, 0.82), 1.6, team)
		"campo_tiro":
			# Campo de tiro: galpón bajo atrás, dos blancos de paja y una cerca.
			p.append([box(2.9, 0.1, 2.9), xf(Vector3(0, 0.05, 0)), dark])
			p.append([box(2.4, 0.8, 0.9), xf(Vector3(0, 0.5, -0.9)), clay])
			p.append([prism(1.1, 0.4, 2.6), xf(Vector3(0, 1.1, -0.9), Vector3(0, 90, 0)), roof])
			for x in [-0.7, 0.7]:
				p.append([cyl(0.38, 0.38, 0.14, 12), xf(Vector3(x, 0.55, 1.0), Vector3(90, 0, 0)), Color("d9c27a")])
				p.append([cyl(0.18, 0.18, 0.16, 10), xf(Vector3(x, 0.55, 1.0), Vector3(90, 0, 0)), Color("b04a3a")])
				p.append([box(0.08, 0.5, 0.08), xf(Vector3(x, 0.25, 1.05)), Palette.WOOD_BEAM])
			p.append([box(2.8, 0.08, 0.06), xf(Vector3(0, 0.3, 1.4)), Palette.WOOD_BEAM])
			p.append([box(2.52, 0.1, 0.1), xf(Vector3(0, 0.92, -0.42)), team])
		"establo":
			# Corral de guerra: cobertizo largo con pesebres y cerca de palos.
			p.append([box(2.9, 0.1, 2.9), xf(Vector3(0, 0.05, 0)), dark])
			p.append([box(2.6, 0.9, 1.0), xf(Vector3(0, 0.55, -0.85)), clay])
			p.append([prism(1.3, 0.5, 2.8), xf(Vector3(0, 1.25, -0.85), Vector3(0, 90, 0)), roof])
			for i in 4:
				p.append([box(0.08, 0.55, 0.08), xf(Vector3(-1.3 + i * 0.86, 0.3, 1.35)), Palette.WOOD_BEAM])
			p.append([box(2.7, 0.07, 0.06), xf(Vector3(0, 0.42, 1.35)), Palette.WOOD_BEAM])
			p.append([box(2.7, 0.07, 0.06), xf(Vector3(0, 0.24, 1.35)), Palette.WOOD_BEAM])
			p.append([box(0.6, 0.2, 0.3), xf(Vector3(0.6, 0.18, 0.2)), Color("c9b06a")])
			p.append([box(2.62, 0.1, 0.1), xf(Vector3(0, 1.02, -0.33)), team])
		"taller":
			# Taller de asedio: techo a un agua sobre postes, vigas y un ariete a medio hacer.
			p.append([box(2.9, 0.1, 2.9), xf(Vector3(0, 0.05, 0)), dark])
			for c in [Vector2(-1.2, -1.1), Vector2(1.2, -1.1), Vector2(-1.2, 0.5), Vector2(1.2, 0.5)]:
				p.append([box(0.14, 1.3, 0.14), xf(Vector3(c.x, 0.7, c.y)), Palette.WOOD_BEAM])
			p.append([box(2.8, 0.14, 2.0), xf(Vector3(0, 1.38, -0.3), Vector3(10, 0, 0)), roof])
			p.append([cyl(0.18, 0.18, 1.8, 8), xf(Vector3(0, 0.45, 0.0), Vector3(0, 0, 90)), Palette.WOOD_BEAM.darkened(0.2)])
			for x in [-0.6, 0.6]:
				p.append([cyl(0.22, 0.22, 0.1, 10), xf(Vector3(x, 0.22, 0.3), Vector3(90, 0, 0)), Palette.WOOD_BEAM])
			for i in 3:
				p.append([box(1.6, 0.1, 0.12), xf(Vector3(-0.2, 0.12 + i * 0.12, 1.1)), Palette.WOOD_BEAM.lightened(0.1)])
			p.append([box(2.8, 0.1, 0.1), xf(Vector3(0, 1.2, 0.62)), team])
		"almacen_madera":
			# Leñera: cobertizo abierto con troncos apilados (se reconoce de lejos por la pila).
			p.append([box(1.8, 0.1, 1.8), xf(Vector3(0, 0.05, 0)), dark])
			for c in [Vector2(-0.75, -0.7), Vector2(0.75, -0.7), Vector2(-0.75, 0.3), Vector2(0.75, 0.3)]:
				p.append([box(0.1, 1.0, 0.1), xf(Vector3(c.x, 0.55, c.y)), Palette.WOOD_BEAM])
			p.append([box(1.9, 0.12, 1.4), xf(Vector3(0, 1.1, -0.2), Vector3(12, 0, 0)), roof])
			for i in 3:
				for j in 4 - i:
					p.append([cyl(0.11, 0.11, 1.3, 7), xf(Vector3(-0.36 + j * 0.24 + i * 0.12, 0.17 + i * 0.2, -0.25), Vector3(0, 0, 90)), Palette.WOOD_BEAM.lightened(0.1 * (j % 2))])
			_banner(p, Vector3(0.85, 0.1, 0.85), 1.4, team)
		"almacen_alimento":
			# Granero: troja redonda sobre zócalo, techo cónico (qollqa, gotära, paiol).
			p.append([cyl(0.9, 0.95, 0.25, 12), xf(Vector3(0, 0.12, 0)), dark])
			p.append([cyl(0.72, 0.72, 0.9, 12), xf(Vector3(0, 0.7, 0)), clay])
			p.append([cyl(0.0, 0.95, 0.75, 12), xf(Vector3(0, 1.52, 0)), roof])
			p.append([box(0.3, 0.42, 0.05), xf(Vector3(0, 0.5, 0.72)), Palette.WOOD_BEAM])
			for c in [Vector2(-0.75, 0.75), Vector2(0.8, 0.6)]:
				p.append([cyl(0.18, 0.15, 0.35, 8), xf(Vector3(c.x, 0.18, c.y)), shade])
			_banner(p, Vector3(-0.85, 0.1, -0.85), 1.6, team)
		"almacen_mina":
			# Barrero: tejado bajo sobre bloques de piedra y vasijas de arcilla.
			p.append([box(1.8, 0.1, 1.8), xf(Vector3(0, 0.05, 0)), dark])
			for c in [Vector2(-0.8, -0.8), Vector2(0.8, -0.8), Vector2(-0.8, 0.2), Vector2(0.8, 0.2)]:
				p.append([box(0.12, 0.75, 0.12), xf(Vector3(c.x, 0.42, c.y)), Palette.WOOD_BEAM])
			p.append([prism(1.9, 0.35, 1.4), xf(Vector3(0, 0.95, -0.3)), roof])
			for i in 3:
				p.append([box(0.38, 0.28, 0.3), xf(Vector3(-0.45 + i * 0.42, 0.24, -0.35), Vector3(0, i * 9, 0)), Color("9a948a")])
			for c in [Vector2(-0.35, 0.65), Vector2(0.15, 0.75), Vector2(0.6, 0.55)]:
				p.append([cyl(0.15, 0.11, 0.34, 8), xf(Vector3(c.x, 0.27, c.y)), Color("b5633f")])
			_banner(p, Vector3(0.85, 0.1, 0.85), 1.4, team)
		"granja":
			p.append([box(2.9, 0.06, 2.9), xf(Vector3(0, 0.03, 0)), Palette.FIELD_B])
			for i in 6:
				p.append([box(2.6, 0.09, 0.22), xf(Vector3(0, 0.07, -1.15 + i * 0.46)), Palette.FIELD_A])
			for c in [Vector2(-1.4, -1.4), Vector2(1.4, -1.4), Vector2(-1.4, 1.4), Vector2(1.4, 1.4)]:
				p.append([box(0.08, 0.35, 0.08), xf(Vector3(c.x, 0.18, c.y)), Palette.WOOD_BEAM])
			p.append([box(0.08, 0.12, 0.2), xf(Vector3(1.4, 0.32, -1.4)), team])
		"cuartel":
			p.append([box(2.9, 0.15, 2.9), xf(Vector3(0, 0.075, 0)), dark])
			p.append([box(2.5, 1.0, 1.4), xf(Vector3(0, 0.65, -0.6)), clay])
			p.append([prism(1.6, 0.5, 2.7), xf(Vector3(0, 1.4, -0.6), Vector3(0, 90, 0)), roof])
			p.append([box(2.52, 0.1, 0.1), xf(Vector3(0, 1.1, 0.12)), team])
			for i in 5:
				p.append([box(0.08, 0.4, 0.08), xf(Vector3(-1.3 + i * 0.65, 0.35, 1.35)), Palette.WOOD_BEAM])
			p.append([box(2.7, 0.06, 0.06), xf(Vector3(0, 0.5, 1.35)), Palette.WOOD_BEAM])
			p.append([cyl(0.04, 0.04, 0.9, 6), xf(Vector3(0.6, 0.6, 0.6), Vector3(0, 0, 15)), Palette.WOOD_BEAM]) # poste de práctica
			_banner(p, Vector3(-1.3, 0.15, 0.6), 2.0, team)
			_banner(p, Vector3(1.3, 0.15, 0.6), 2.0, team)
		"fortaleza": # --- paso 4 --- muros con almenas, torres en las esquinas y torreón
			p.append([box(2.8, 0.2, 2.8), xf(Vector3(0, 0.1, 0)), dark])
			for side in [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]:
				var sz := Vector3(2.4, 1.1, 0.22) if side.x == 0 else Vector3(0.22, 1.1, 2.4)
				p.append([box(sz.x, sz.y, sz.z), xf(Vector3(side.x * 1.1, 0.75, side.y * 1.1)), clay])
			for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
				p.append([box(0.6, 1.7, 0.6), xf(Vector3(c.x * 1.1, 1.05, c.y * 1.1)), shade])
			p.append([box(1.0, 2.2, 1.0), xf(Vector3(0, 1.3, 0)), clay])
			_banner(p, Vector3(0, 2.4, 0), 1.2, team)
		"torre":
			p.append([box(1.8, 0.2, 1.8), xf(Vector3(0, 0.1, 0)), dark])
			p.append([cyl(0.62, 0.78, 2.6, 10), xf(Vector3(0, 1.5, 0)), clay])
			p.append([cyl(0.82, 0.72, 0.3, 10), xf(Vector3(0, 2.95, 0)), shade])
			for i in 8:
				var a := TAU * i / 8.0
				p.append([box(0.2, 0.25, 0.2), xf(Vector3(cos(a) * 0.7, 3.22, sin(a) * 0.7), Vector3(0, -rad_to_deg(a), 0)), shade])
			p.append([box(0.1, 0.35, 0.05), xf(Vector3(0, 1.4, 0.75)), Palette.WOOD_BEAM])
			_banner(p, Vector3(0, 3.0, 0), 1.2, team)
		"empalizada":
			# Troncos aguzados en tres por dos: se leen como un cerco continuo.
			for ix in 3:
				for iz in 2:
					var o := Vector3(-0.32 + ix * 0.32, 0, -0.14 + iz * 0.28)
					var hgt := 1.05 + float((ix + iz) % 2) * 0.12
					p.append([cyl(0.12, 0.13, hgt, 7), xf(o + Vector3(0, hgt / 2.0, 0)), Palette.WOOD_BEAM])
					p.append([cyl(0.0, 0.12, 0.2, 7), xf(o + Vector3(0, hgt + 0.1, 0)), Palette.TRUNK])
		"muralla", "puerta_piedra", "torre_muralla": # --- muralla --- sin estilo del pueblo: sillares
			CivMeshes.muro(p, {"muralla": "tramo", "puerta_piedra": "puerta", "torre_muralla": "torre"}[type], "sillar", team)
		"puerta":
			for x in [-0.42, 0.42]:
				p.append([cyl(0.13, 0.14, 1.5, 8), xf(Vector3(x, 0.75, 0)), Palette.WOOD_BEAM])
				p.append([cyl(0.0, 0.13, 0.22, 8), xf(Vector3(x, 1.61, 0)), Palette.TRUNK])
			p.append([box(1.0, 0.12, 0.16), xf(Vector3(0, 1.3, 0)), Palette.WOOD_BEAM])
			p.append([box(0.7, 0.9, 0.08), xf(Vector3(0, 0.5, 0)), Palette.TRUNK])
			p.append([box(0.3, 0.25, 0.04), xf(Vector3(0, 1.1, 0.1)), team])
		# --- comercio --- mercado neutral por terreno (proceso/33-comercio, §1 y §8), maqueta
		# procedural: banderín ocre (sin color de jugador). `team` llega ocre.
		"mercado_neutral_feria":
			# Feria: ramada con toldos, bultos y cántaros.
			p.append([box(2.8, 0.08, 2.8), xf(Vector3(0, 0.04, 0)), Palette.DIRT.darkened(0.08)])
			for x in [-1.1, 1.1]:
				for z in [-1.1, 1.1]:
					p.append([cyl(0.06, 0.07, 1.4, 6), xf(Vector3(x, 0.7, z)), Palette.WOOD_BEAM])
			p.append([box(2.5, 0.05, 1.2), xf(Vector3(0, 1.42, -0.55), Vector3(10, 0, 0)), Color("c8a46a")])
			p.append([box(2.5, 0.05, 1.2), xf(Vector3(0, 1.42, 0.55), Vector3(-10, 0, 0)), Color("b5562f")])
			for i in 3:
				p.append([box(0.4, 0.3, 0.3), xf(Vector3(-0.7 + i * 0.7, 0.15, 0.2)), Color("8a6a44").lightened(i * 0.08)])
				p.append([cyl(0.12, 0.16, 0.36, 8), xf(Vector3(-0.8 + i * 0.75, 0.18, -0.6)), Color("b0603a")])
			_banner(p, Vector3(1.3, 0.0, 1.3), 2.4, team)
		"mercado_neutral_puerto":
			# Puerto de río: muelle con pilotes y canoas amarradas.
			p.append([box(2.8, 0.12, 1.6), xf(Vector3(0, 0.45, -0.5)), Palette.WOOD_BEAM])
			for x in [-1.2, -0.4, 0.4, 1.2]:
				for z in [-1.2, 0.2]:
					p.append([cyl(0.07, 0.07, 0.6, 6), xf(Vector3(x, 0.2, z)), Palette.TRUNK])
			for i in 2:
				p.append([box(0.35, 0.18, 2.0), xf(Vector3(-0.6 + i * 1.2, 0.1, 0.9), Vector3(0, 8 - i * 16, 0)), Color("6e4a2c")])
			for i in 3:
				p.append([box(0.35, 0.28, 0.3), xf(Vector3(-0.8 + i * 0.8, 0.65, -0.7)), Color("8a6a44").lightened(i * 0.07)])
			_banner(p, Vector3(1.3, 0.4, -1.2), 2.2, team)
		"mercado_neutral_altura":
			# Feria de altura: corral de pirca, mantas y llamas echadas.
			for i in 14:
				var a := TAU * i / 14.0
				p.append([box(0.42, 0.42, 0.22), xf(Vector3(cos(a) * 1.25, 0.21, sin(a) * 1.25), Vector3(0, -rad_to_deg(a), 0)), Palette.STONE.darkened(0.05 * (i % 3))])
			for i in 3:
				p.append([box(0.6, 0.04, 0.45), xf(Vector3(-0.55 + i * 0.55, 0.03, -0.3)), [Color("b5562f"), Color("2f6b5a"), Color("d8b24a")][i]])
			for i in 2:
				p.append([box(0.25, 0.25, 0.55), xf(Vector3(-0.4 + i * 0.8, 0.13, 0.5)), Color("e8dcc4")])
				p.append([box(0.1, 0.35, 0.1), xf(Vector3(-0.4 + i * 0.8, 0.35, 0.75)), Color("e8dcc4")])
			_banner(p, Vector3(1.0, 0.0, 1.0), 2.2, team)
		# --- fin comercio ---
		"sitio_sagrado", "sitio_lalibela": # C-69: Lalibela, con la forma de sitio hasta su modelo
			p.append([cyl(1.0, 1.05, 0.08, 20), xf(Vector3(0, 0.04, 0)), Palette.DIRT.darkened(0.1)])
			for i in 9:
				var a := TAU * i / 9.0
				p.append([box(0.22, 0.55 + (i % 3) * 0.12, 0.16), xf(Vector3(cos(a) * 0.85, 0.3, sin(a) * 0.85), Vector3(0, -rad_to_deg(a), (i % 2) * 6.0)), Palette.STONE])
			p.append([box(0.3, 1.5, 0.3), xf(Vector3(0, 0.75, 0)), Palette.STONE.lightened(0.1)])
			if type == "sitio_lalibela": # C-69 a: Lalibela, sitio del mapa: piedra rojiza y cruz en el pilar
				p.append([box(1.3, 0.05, 0.3), xf(Vector3(0, 0.1, 0)), Color("a26a4c")])
				p.append([box(0.3, 0.05, 1.3), xf(Vector3(0, 0.1, 0)), Color("a26a4c")])
				p.append([box(0.5, 0.1, 0.1), xf(Vector3(0, 1.35, 0)), Color("d8b24a")])
		"hito_economia":
			# Plataforma escalonada con depósitos circulares: hito de la abundancia.
			p.append([box(3.9, 0.5, 3.9), xf(Vector3(0, 0.25, 0)), dark])
			p.append([box(3.1, 0.5, 3.1), xf(Vector3(0, 0.75, 0)), shade])
			p.append([box(2.3, 0.5, 2.3), xf(Vector3(0, 1.25, 0)), clay])
			p.append([box(1.5, 0.5, 1.5), xf(Vector3(0, 1.75, 0)), shade])
			p.append([box(0.9, 0.7, 0.9), xf(Vector3(0, 2.35, 0)), clay])
			p.append([box(1.0, 0.08, 1.0), xf(Vector3(0, 2.74, 0)), team])
			p.append([box(0.7, 2.0, 0.08), xf(Vector3(0, 1.0, 1.75), Vector3(-45, 0, 0)), Palette.CLAY_DARK]) # escalinata
			for c in [Vector2(-1.75, -1.75), Vector2(1.75, -1.75), Vector2(-1.75, 1.75), Vector2(1.75, 1.75)]:
				_banner(p, Vector3(c.x, 0.5, c.y), 1.4, team)
			for c in [Vector2(-1.2, -1.3), Vector2(1.2, -1.3)]:
				p.append([cyl(0.32, 0.36, 0.6, 12), xf(Vector3(c.x, 0.8, c.y)), shade])
				p.append([cyl(0.0, 0.4, 0.35, 12), xf(Vector3(c.x, 1.28, c.y)), roof])
			p.append([box(0.5, 0.12, 0.5), xf(Vector3(0, 2.78, 0)), Palette.WEALTH, 0.4])
		"hito_guerra":
			# Recinto amurallado con torre central: hito de la guerra.
			p.append([box(3.9, 0.25, 3.9), xf(Vector3(0, 0.125, 0)), dark])
			for side in [Vector3(0, 0, -1.7), Vector3(0, 0, 1.7)]:
				p.append([box(3.6, 0.9, 0.35), xf(side + Vector3(0, 0.7, 0)), shade])
			for side in [Vector3(-1.7, 0, 0), Vector3(1.7, 0, 0)]:
				p.append([box(0.35, 0.9, 3.6), xf(side + Vector3(0, 0.7, 0)), shade])
			for i in 7:
				var o := -1.62 + i * 0.54
				for e2 in [Vector3(o, 1.25, -1.7), Vector3(o, 1.25, 1.7), Vector3(-1.7, 1.25, o), Vector3(1.7, 1.25, o)]:
					p.append([box(0.24, 0.22, 0.24), xf(e2), shade])
			p.append([box(1.0, 0.75, 0.12), xf(Vector3(0, 0.6, 1.88)), Palette.WOOD_BEAM]) # portón
			p.append([box(1.5, 2.2, 1.5), xf(Vector3(0, 1.35, -0.2)), clay])
			p.append([box(1.7, 0.3, 1.7), xf(Vector3(0, 2.55, -0.2)), shade])
			for i in 4:
				var a := TAU * i / 4.0 + PI / 4.0
				p.append([box(0.3, 0.3, 0.3), xf(Vector3(cos(a) * 0.7, 2.85, -0.2 + sin(a) * 0.7)), shade])
			p.append([box(1.52, 0.12, 0.12), xf(Vector3(0, 2.0, 0.56)), team])
			_banner(p, Vector3(0, 2.7, -0.2), 1.6, team)
			for c in [Vector2(-1.7, 1.7), Vector2(1.7, 1.7)]:
				_banner(p, Vector3(c.x, 1.15, c.y), 1.2, team)
	face_camera(p)
	var mesh := merge(p)
	_cache[key] = mesh
	return mesh


# --- fluidez 7 --- Estandartes con menos ruido: CivMeshes.building y building_mesh deciden si el
# edificio lleva estandarte (bandera_on) y a qué escala (bandera_k; data/arte_base.json → banderas).
# Fuera de un edificio (unidades) valen los de fábrica.
static var bandera_on := true
static var bandera_k := 1.0
static var bandera_fijada := false


## Firma del estandarte para las claves del caché.
static func bandera_firma() -> String:
	return "%d_%d" % [int(bandera_on), roundi(bandera_k * 100.0)]
# --- fin fluidez 7 ---


static func _banner(p: Array, base: Vector3, hgt: float, team: Color) -> void:
	if not bandera_on: # --- fluidez 7 ---
		return
	var k := bandera_k
	hgt *= k
	p.append([cyl(0.03 * k, 0.035 * k, hgt, 6), xf(base + Vector3(0, hgt / 2.0, 0)), Palette.WOOD_BEAM, 0.0, FIJO])
	p.append([box(0.04, 0.45 * k, 0.4 * k), xf(base + Vector3(0, hgt - 0.3 * k, 0.22 * k)), team, 0.0, FIJO])


## Marca (quinto elemento de una parte) de lo que no se estira al levantar un edificio:
## estandartes, gente y animales. Solo suben con lo que tienen debajo.
const FIJO := "fijo"


## Alto del cuerpo de un edificio armado en partes: lo más alto, sin las partes fijas.
static func alto_partes(p: Array) -> float:
	var top := 0.0
	for part: Array in p:
		if part.size() > 4 and part[4] == FIJO:
			continue
		top = maxf(top, ((part[1] as Transform3D) * (part[0] as Mesh).get_aabb()).end.y)
	return top


## Cómo levantar un cuerpo de alto `h` hasta `want` (proceso/24-tras-la-segunda-ronda/4p-escala.md):
## hasta `z0` (puertas, cercos, pilas, la gente) queda igual; de `z0` a la mitad del cuerpo
## (los muros) se estira por `kw`, y de ahí arriba (los techos) por `kr`, que se lleva solo
## `techo` (0 a 1) del estiramiento extra, para que los techos no queden de aguja. `kw` no pasa
## de `kmax`. Vacío si no hace falta.
static func levante(h: float, want: float, z0: float, techo: float, kmax: float) -> Dictionary:
	if h <= z0 + 0.05 or want <= h:
		return {}
	var a := (h - z0) / 2.0
	var kw := clampf((want - z0 - a * (1.0 - techo)) / (a * (1.0 + techo)), 1.0, kmax)
	return {"z0": z0, "mid": z0 + a, "kw": kw, "kr": 1.0 + (kw - 1.0) * techo}


## Aplica un `levante` a las partes: cada parte se estira entera según su tramo (sin quiebres)
## y las fijas solo se trasladan a donde quedó su base.
static func levantar(p: Array, lev: Dictionary) -> void:
	if lev.is_empty():
		return
	var z0: float = lev["z0"]
	var mid: float = lev["mid"]
	var kw: float = lev["kw"]
	var kr: float = lev["kr"]
	var f := func(y: float) -> float:
		if y <= z0:
			return y
		if y <= mid:
			return z0 + (y - z0) * kw
		return z0 + (mid - z0) * kw + (y - mid) * kr
	for part: Array in p:
		var b: AABB = (part[1] as Transform3D) * (part[0] as Mesh).get_aabb()
		var y0 := b.position.y
		var y1 := b.end.y
		var n0: float = f.call(y0)
		if (part.size() > 4 and part[4] == FIJO) or y1 - y0 < 0.0001:
			part[1] = Transform3D(Basis.IDENTITY, Vector3(0, n0 - y0, 0)) * (part[1] as Transform3D)
		else:
			var s: float = (f.call(y1) - n0) / (y1 - y0)
			part[1] = Transform3D(Basis.IDENTITY.scaled(Vector3(1, s, 1)), Vector3(0, n0 - s * y0, 0)) * (part[1] as Transform3D)


static func foundation_mesh(w: int, h: int) -> ArrayMesh:
	var key := "f_%d_%d" % [w, h]
	if _cache.has(key):
		return _cache[key]
	var p: Array = []
	var fw := w - 0.15
	var fh := h - 0.15
	p.append([box(fw, 0.06, fh), xf(Vector3(0, 0.03, 0)), Palette.DIRT])
	var t := 0.1
	p.append([box(fw, 0.12, t), xf(Vector3(0, 0.06, -fh / 2)), Palette.WOOD_BEAM])
	p.append([box(fw, 0.12, t), xf(Vector3(0, 0.06, fh / 2)), Palette.WOOD_BEAM])
	p.append([box(t, 0.12, fh), xf(Vector3(-fw / 2, 0.06, 0)), Palette.WOOD_BEAM])
	p.append([box(t, 0.12, fh), xf(Vector3(fw / 2, 0.06, 0)), Palette.WOOD_BEAM])
	# Las estacas y el andamio van con la etapa de la obra (CivMeshes.obra).
	var mesh := merge(p)
	_cache[key] = mesh
	return mesh


static var _clip_cache := {}
static var _obra_mats := {}


## Obra a medio levantar: la malla cortada a `cut` metros de alto. Los triángulos que cruzan
## el corte se recortan (no se tiran), así los muros quedan abiertos arriba como una pared que
## sube. Doble cara, para que se vea el interior de lo cortado. Se guarda por malla y altura.
static func clip_below(mesh: Mesh, cut: float) -> ArrayMesh:
	var key := "%d_%d" % [mesh.get_instance_id(), int(cut * 100.0)]
	if _clip_cache.has(key):
		return _clip_cache[key]
	var out := ArrayMesh.new()
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		if ns.size() != vs.size():
			ns.resize(vs.size())
			ns.fill(Vector3.UP)
		var order := PackedInt32Array()
		if arr[Mesh.ARRAY_INDEX] != null and (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0:
			order = arr[Mesh.ARRAY_INDEX]
		else:
			order.resize(vs.size())
			for i in vs.size():
				order[i] = i
		var ov := PackedVector3Array()
		var on := PackedVector3Array()
		for t in range(0, order.size() - 2, 3):
			var pv: Array[Vector3] = [vs[order[t]], vs[order[t + 1]], vs[order[t + 2]]]
			var pn: Array[Vector3] = [ns[order[t]], ns[order[t + 1]], ns[order[t + 2]]]
			if pv[0].y <= cut and pv[1].y <= cut and pv[2].y <= cut:
				ov.append_array(PackedVector3Array(pv))
				on.append_array(PackedVector3Array(pn))
				continue
			# Sutherland–Hodgman contra y <= cut, en el mismo orden (no cambia el giro).
			var cv: Array[Vector3] = []
			var cn: Array[Vector3] = []
			for i in 3:
				var a := pv[i]
				var b := pv[(i + 1) % 3]
				var a_in := a.y <= cut
				var b_in := b.y <= cut
				if a_in:
					cv.append(a)
					cn.append(pn[i])
				if a_in != b_in:
					var k := (cut - a.y) / (b.y - a.y)
					cv.append(a.lerp(b, k))
					cn.append(pn[i].lerp(pn[(i + 1) % 3], k).normalized())
			for i in range(1, cv.size() - 1):
				ov.append_array(PackedVector3Array([cv[0], cv[i], cv[i + 1]]))
				on.append_array(PackedVector3Array([cn[0], cn[i], cn[i + 1]]))
		if ov.is_empty():
			continue
		var a2 := []
		a2.resize(Mesh.ARRAY_MAX)
		a2[Mesh.ARRAY_VERTEX] = ov
		a2[Mesh.ARRAY_NORMAL] = on
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2)
		out.surface_set_material(out.get_surface_count() - 1, _obra_mat(mesh.surface_get_material(s)))
	_clip_cache[key] = out
	return out


static func _obra_mat(src: Material) -> Material:
	if not src is BaseMaterial3D:
		return src
	if not _obra_mats.has(src):
		var m := (src as BaseMaterial3D).duplicate() as BaseMaterial3D
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_obra_mats[src] = m
	return _obra_mats[src]


# ---------------------------------------------------------------- Recursos

## Modelos del paisaje generados con Meshy (tools/generar_naturaleza.py, proceso/16-paisaje).
## nombre: [alto máximo, ancho máximo, hundido en metros, estirado vertical]; se escala para
## entrar en los dos. La arcilla se estira para que las vasijas se lean desde la cámara del juego.
const NATURE := {
	"pino": [2.1, 1.3, 0.06], "latifoliada": [1.9, 1.7, 0.06], "araucaria": [2.4, 1.7, 0.06],
	"palmera": [2.3, 1.7, 0.06], "copa_plana": [1.6, 1.9, 0.06], "arbusto": [0.7, 1.05, 0.04],
	"roca": [1.2, 2.0, 0.1], "arcilla": [1.4, 2.1, 0.06, 1.6], "penasco": [1.3, 1.25, 0.05], "yerbal": [1.9, 2.9, 0.08],
}
## Ajuste de color por modelo sobre la textura (la latifoliada sale muy clara, la arcilla muy saturada).
const NATURE_TINT := {"latifoliada": Color(0.9, 0.95, 0.9), "arbusto": Color(1.15, 1.15, 1.1), "arcilla": Color(0.88, 0.84, 0.84)}
const TREE_MODELS := ["pino", "latifoliada", "araucaria", "palmera", "copa_plana"] # índice = especie de reglas.json
## --- proceso/116 --- La ka'a del monte (yerbal_silvestre, guaraníes) no tenía modelo y caía en las
## cajas grises de respaldo (los «bultos blancos» de proceso/110): usa el del yerbal.
const RESOURCE_MODELS := {"roca": "roca", "riqueza": "arcilla", "penasco": "penasco", "yerbal": "yerbal", "yerbal_silvestre": "yerbal"}


## Malla de un modelo del paisaje, ya escalada, centrada y apoyada en y = 0, con material
## mate y niveles de detalle. null si el GLB no está (quedan los procedurales).
static func nature_mesh(name: String) -> ArrayMesh:
	var key := "nat_" + name
	if _cache.has(key):
		return _cache[key]
	_cache[key] = null
	var path := "res://assets/generados/naturaleza/%s.glb" % name
	if not NATURE.has(name) or not ResourceLoader.exists(path):
		return null
	var root: Node = (load(path) as PackedScene).instantiate()
	var parts: Array = [] # [malla, transform]
	_collect_meshes(root, Transform3D.IDENTITY, parts)
	root.free()
	if parts.is_empty():
		return null
	var box := AABB()
	for i in parts.size():
		var b: AABB = parts[i][1] * (parts[i][0] as Mesh).get_aabb()
		box = b if i == 0 else box.merge(b)
	var fit: Array = NATURE[name]
	var k := minf(float(fit[0]) / maxf(box.size.y, 0.001), float(fit[1]) / maxf(maxf(box.size.x, box.size.z), 0.001))
	var center := box.get_center()
	var ky := k * (float(fit[3]) if fit.size() > 3 else 1.0)
	var norm := Transform3D(Basis().scaled(Vector3(k, ky, k)), Vector3(-center.x * k, -box.position.y * ky - float(fit[2]), -center.z * k))
	var im := ImporterMesh.new()
	for part in parts:
		var m: Mesh = part[0]
		for s in m.get_surface_count():
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.append_from(m, s, norm * (part[1] as Transform3D))
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, _nature_mat(m.surface_get_material(s), NATURE_TINT.get(name, Color(1.04, 1.03, 1.0))))
	if name == "arbusto":
		# Bayas bien visibles: es alimento y desde la cámara del juego el modelo se lee como mata lisa.
		var berries: Array = []
		var top := box.size.y * k
		var rad := maxf(box.size.x, box.size.z) * k * 0.5
		for i in 11:
			var a := TAU * i / 11.0 + float(i % 3) * 0.4
			var ring := 0.55 + float(i % 3) * 0.15
			var y := top * (0.78 - ring * 0.35) - float(fit[2])
			berries.append([sphere(0.045, 5), xf(Vector3(cos(a) * rad * ring, y, sin(a) * rad * ring)), Palette.BERRY if i % 4 != 0 else Color("6b3a7a")])
		var bm := merge(berries)
		for s in bm.get_surface_count():
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, bm.surface_get_arrays(s), [], {}, bm.surface_get_material(s))
	im.generate_lods(25.0, 60.0, [])
	var mesh := im.get_mesh()
	_cache[key] = mesh
	return mesh


static func _collect_meshes(n: Node, xf: Transform3D, out: Array) -> void:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		out.append([(n as MeshInstance3D).mesh, t])
	for c in n.get_children():
		_collect_meshes(c, t, out)


## Mate como los edificios generados, de doble cara (las hojas de Meshy son de una sola) y
## con el color de instancia como multiplicador, para atenuar en la niebla.
static func _nature_mat(src: Material, tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if src is BaseMaterial3D:
		m.albedo_texture = (src as BaseMaterial3D).albedo_texture
	m.albedo_color = tint
	m.metallic = 0.0
	m.roughness = 0.95
	m.metallic_specular = 0.15
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	return m


static func tree_mesh(variant: int) -> ArrayMesh:
	var key := "tree_%d" % variant
	if _cache.has(key):
		return _cache[key]
	if variant >= 0 and variant < TREE_MODELS.size():
		var model := nature_mesh(TREE_MODELS[variant])
		if model != null:
			_cache[key] = model
			return model
	var p: Array = []
	if variant == 0:
		p.append([cyl(0.07, 0.1, 0.5, 6), xf(Vector3(0, 0.25, 0)), Palette.TRUNK])
		p.append([cyl(0.0, 0.48, 0.95, 8), xf(Vector3(0, 0.85, 0)), Palette.FOLIAGE])
		p.append([cyl(0.0, 0.36, 0.75, 8), xf(Vector3(0, 1.3, 0)), Palette.FOLIAGE])
	elif variant == 2:
		# Araucaria: tronco alto y ramas en pisos que terminan en copa de paraguas.
		p.append([cyl(0.06, 0.11, 1.6, 6), xf(Vector3(0, 0.8, 0)), Palette.TRUNK])
		for i in 5:
			var a := TAU * i / 5.0
			p.append([cyl(0.03, 0.04, 0.6, 4), xf(Vector3(cos(a) * 0.26, 1.45, sin(a) * 0.26), Vector3(0, -rad_to_deg(a), -70)), Palette.TRUNK])
		p.append([cyl(0.62, 0.3, 0.22, 9), xf(Vector3(0, 1.62, 0)), Palette.FOLIAGE.darkened(0.15)])
		p.append([cyl(0.4, 0.55, 0.18, 9), xf(Vector3(0, 1.48, 0)), Palette.FOLIAGE.darkened(0.25)])
	elif variant == 3:
		# Palmera: tronco curvo y hojas caídas.
		for i in 4:
			p.append([cyl(0.06, 0.075, 0.42, 6), xf(Vector3(i * 0.035, 0.2 + i * 0.4, 0), Vector3(0, 0, -4 - i * 3)), Palette.TRUNK])
		var crown := Vector3(0.14, 1.72, 0)
		for i in 7:
			var a := TAU * i / 7.0
			p.append([box(0.9, 0.03, 0.2), xf(crown + Vector3(cos(a) * 0.38, -0.12, sin(a) * 0.38), Vector3(0, -rad_to_deg(a), -24)), Palette.FOLIAGE_2])
		p.append([sphere(0.12, 6), xf(crown), Palette.FOLIAGE.darkened(0.2)])
	elif variant == 4:
		# Árbol de altura (queñua, acacia): tronco torcido y copa ancha y plana.
		p.append([cyl(0.06, 0.1, 0.7, 6), xf(Vector3(0, 0.35, 0), Vector3(0, 0, 8)), Palette.TRUNK])
		p.append([cyl(0.04, 0.05, 0.4, 5), xf(Vector3(0.12, 0.8, 0.05), Vector3(10, 0, -30)), Palette.TRUNK])
		p.append([sphere(0.6, 10), xf(Vector3(0.05, 1.0, 0), Vector3.ZERO, Vector3(1, 0.32, 0.9)), Palette.FOLIAGE.lerp(Color("8a8a4a"), 0.35)])
		p.append([sphere(0.35, 8), xf(Vector3(-0.3, 0.92, 0.2), Vector3.ZERO, Vector3(1, 0.4, 1)), Palette.FOLIAGE.lerp(Color("8a8a4a"), 0.25)])
	else:
		p.append([cyl(0.07, 0.1, 0.55, 6), xf(Vector3(0, 0.27, 0)), Palette.TRUNK])
		p.append([sphere(0.45, 10), xf(Vector3(0, 0.95, 0), Vector3.ZERO, Vector3(1, 0.9, 1)), Palette.FOLIAGE_2])
		p.append([sphere(0.3, 8), xf(Vector3(0.18, 1.3, 0.05)), Palette.FOLIAGE_2])
	var mesh := merge(p)
	_cache[key] = mesh
	return mesh


## Detalle del suelo (docs/10): mata de pasto, mata seca, piedritas y flores.
static func clutter_mesh(kind: int) -> ArrayMesh:
	var key := "clutter_%d" % kind
	if _cache.has(key):
		return _cache[key]
	var p: Array = []
	match kind:
		0, 1:
			var col := Color("5d7d3a") if kind == 0 else Color("a39556")
			for i in 7:
				var a := TAU * i / 7.0
				var r := 0.04 + (i % 3) * 0.025
				p.append([cyl(0.0, 0.022, 0.18 + (i % 4) * 0.05, 3), xf(Vector3(cos(a) * r, 0.09, sin(a) * r), Vector3(cos(a) * 18, 0, sin(a) * 18)), col])
		2:
			p.append([sphere(0.07, 5), xf(Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(1.3, 0.6, 1)), Palette.STONE])
			p.append([sphere(0.045, 5), xf(Vector3(0.11, 0.015, 0.05), Vector3.ZERO, Vector3(1, 0.6, 1.2)), Palette.STONE_DARK])
			p.append([sphere(0.035, 4), xf(Vector3(-0.08, 0.01, 0.09)), Palette.STONE])
		3:
			for i in 5:
				var a := TAU * i / 5.0
				p.append([cyl(0.0, 0.012, 0.16, 3), xf(Vector3(cos(a) * 0.06, 0.08, sin(a) * 0.06)), Color("5d7d3a")])
				p.append([sphere(0.025, 4), xf(Vector3(cos(a) * 0.06, 0.17, sin(a) * 0.06)), Color("e8d25a") if i % 2 == 0 else Color("e6e0d8")])
	var mesh := merge(p)
	_cache[key] = mesh
	return mesh


static func bush_mesh() -> ArrayMesh:
	if _cache.has("bush"):
		return _cache["bush"]
	var model := nature_mesh("arbusto")
	if model != null:
		_cache["bush"] = model
		return model
	var p: Array = []
	p.append([sphere(0.36, 10), xf(Vector3(0, 0.22, 0), Vector3.ZERO, Vector3(1, 0.7, 1)), Palette.BUSH])
	p.append([sphere(0.22, 8), xf(Vector3(0.22, 0.2, 0.12), Vector3.ZERO, Vector3(1, 0.8, 1)), Palette.BUSH])
	for i in 7:
		var a := TAU * i / 7.0
		p.append([sphere(0.055, 6), xf(Vector3(cos(a) * 0.3, 0.3 + (i % 2) * 0.08, sin(a) * 0.3)), Palette.BERRY])
	var mesh := merge(p)
	_cache["bush"] = mesh
	return mesh


static func rock_mesh(kind: String) -> ArrayMesh:
	if _cache.has(kind):
		return _cache[kind]
	var real := _roca_realista(kind) # --- realismo 2 (proceso/78) ---
	if real != null:
		_cache[kind] = real
		return real
	if RESOURCE_MODELS.has(kind):
		var model := nature_mesh(RESOURCE_MODELS[kind])
		if model != null:
			_cache[kind] = model
			return model
	var p: Array = []
	if kind == "riqueza":
		# Barreal de respaldo: montículo de arcilla rojiza y vasijas apiladas, nada de piedra.
		var clay := Color("b0623a")
		var pot := Color("c97b4a")
		p.append([sphere(0.95, 10), xf(Vector3(-0.15, 0.0, 0.0), Vector3.ZERO, Vector3(1, 0.22, 0.85)), clay])
		p.append([cyl(0.5, 0.45, 0.06, 10), xf(Vector3(-0.3, 0.2, -0.05)), clay.darkened(0.3)])
		var pots := [Vector3(0.55, 0, 0.35), Vector3(0.75, 0, -0.1), Vector3(0.45, 0, -0.45), Vector3(0.62, 0.36, 0.1)]
		for i in pots.size():
			var at: Vector3 = pots[i]
			var r := 0.17 - (i % 2) * 0.03
			p.append([sphere(r, 8), xf(at + Vector3(0, r, 0), Vector3.ZERO, Vector3(1, 1.1, 1)), pot.darkened((i % 3) * 0.08)])
			p.append([cyl(r * 0.5, r * 0.6, r * 0.5, 8), xf(at + Vector3(0, r * 2.15, 0)), pot.darkened(0.12)])
		p.append([sphere(0.15, 8), xf(Vector3(0.2, 0.12, 0.6), Vector3(0, 0, 80)), pot])
		var clay_mesh := merge(p)
		_cache[kind] = clay_mesh
		return clay_mesh
	if kind in ["venado", "rebano_salvaje"]:
		# Animal suelto (caza o rebaño sin dueño): el mismo cuadrúpedo de los rebaños, en marrón.
		var am := animal_mesh(Color("8a6a46") if kind == "venado" else Color("c2ad86"), kind == "venado")
		_cache[kind] = am
		return am
	if kind == "carne":
		# Animal carneado: bulto en el suelo y una mancha oscura.
		p.append([cyl(0.38, 0.42, 0.03, 10), xf(Vector3(0, 0.015, 0)), Color("5a2a22")])
		p.append([sphere(0.26, 8), xf(Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(1.4, 0.55, 0.85)), Color("a36a52")])
		var meat := merge(p)
		_cache[kind] = meat
		return meat
	var base := Palette.STONE
	var dark := Palette.STONE_DARK
	if kind == "penasco":
		base = Color("8a8378")
		dark = Color("6b655c")
	p.append([box(1.0, 0.7, 0.9), xf(Vector3(-0.25, 0.3, -0.1), Vector3(8, 25, 6)), base])
	p.append([box(0.8, 0.55, 0.7), xf(Vector3(0.4, 0.25, 0.3), Vector3(-6, -20, 10)), dark])
	p.append([box(0.6, 0.45, 0.6), xf(Vector3(0.3, 0.22, -0.5), Vector3(12, 40, -8)), base])
	p.append([box(0.5, 0.35, 0.5), xf(Vector3(-0.5, 0.17, 0.55), Vector3(0, 10, 12)), dark])
	var mesh := merge(p)
	_cache[kind] = mesh
	return mesh


## --- realismo 2 (proceso/78) --- Rocas escaneadas de Poly Haven (CC0), diezmadas con
## tools/rocas_blender.py, con su color y su normal de 1K. data/arte_vegetacion.json → rocas:
## por recurso, las piezas [modelo, alto, ancho, x, z, giro en grados, aplastado] y el tinte
## (la piedra gris y clara, la arcilla rojiza: se leen por el color, como en el AoE4).
const REALISTA := "res://assets/generados/naturaleza/realista/%s.glb"


static func _roca_realista(kind: String) -> ArrayMesh:
	var rc: Dictionary = Vegetacion.cfg().get("rocas", {}).get(kind, {})
	if rc.is_empty() or not Ambiente.realismo_on:
		return null
	var im := ImporterMesh.new()
	var tinte := Color(str(rc.get("tinte", "ffffff")))
	for pz: Array in rc.get("piezas", []):
		var path := REALISTA % str(pz[0])
		if not ResourceLoader.exists(path):
			return null
		var root: Node = (load(path) as PackedScene).instantiate()
		var parts: Array = []
		_collect_meshes(root, Transform3D.IDENTITY, parts)
		root.free()
		var box := AABB()
		for i in parts.size():
			var b: AABB = parts[i][1] * (parts[i][0] as Mesh).get_aabb()
			box = b if i == 0 else box.merge(b)
		var k := minf(float(pz[1]) / maxf(box.size.y, 0.001), float(pz[2]) / maxf(maxf(box.size.x, box.size.z), 0.001))
		var ky := k * (float(pz[6]) if pz.size() > 6 else 1.0)
		var c := box.get_center()
		var norm := Transform3D(Basis().scaled(Vector3(k, ky, k)), Vector3(-c.x * k, -box.position.y * ky - 0.06, -c.z * k))
		var lugar := Transform3D(Basis(Vector3.UP, deg_to_rad(float(pz[5]))), Vector3(float(pz[3]), 0, float(pz[4])))
		for part in parts:
			var m: Mesh = part[0]
			for si in m.get_surface_count():
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				st.append_from(m, si, lugar * norm * (part[1] as Transform3D))
				st.generate_tangents()
				im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, _roca_mat(m.surface_get_material(si), tinte))
	if kind == "riqueza":
		_vasijas(im, rc)
	im.generate_lods(25.0, 60.0, [])
	return im.get_mesh()


static func _roca_mat(src: Material, tinte: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	if src is BaseMaterial3D:
		var b := src as BaseMaterial3D
		m.albedo_texture = b.albedo_texture
		if b.normal_texture != null:
			m.normal_enabled = true
			m.normal_texture = b.normal_texture
			m.normal_scale = 1.2
	m.albedo_color = tinte
	m.metallic = 0.0
	m.roughness = 0.9
	m.metallic_specular = 0.25
	m.vertex_color_use_as_albedo = true
	return m


## Vasijas de barro sobre el barreal de arcilla (se lee como arcilla y no como piedra).
static func _vasijas(im: ImporterMesh, rc: Dictionary) -> void:
	var p: Array = []
	var pot := Color(str(rc.get("vasija", "b8714a")))
	var pots: Array = rc.get("vasijas", [])
	for i in pots.size():
		var v: Array = pots[i]
		var at := Vector3(float(v[0]), float(v[2]), float(v[1]))
		var r := float(v[3])
		p.append([sphere(r, 9), xf(at + Vector3(0, r * 0.9, 0), Vector3(0, 0, float(v[4]) if v.size() > 4 else 0.0), Vector3(1, 1.1, 1)), pot.darkened((i % 3) * 0.08)])
		p.append([cyl(r * 0.45, r * 0.55, r * 0.45, 9), xf(at + Vector3(0, r * 2.0, 0)), pot.darkened(0.15)])
	var bm := merge(p)
	for si in bm.get_surface_count():
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, bm.surface_get_arrays(si), [], {}, bm.surface_get_material(si))


# ---------------------------------------------------------------- Efectos

static func ring_material(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://src/game/shaders/ring.gdshader")
	m.set_shader_parameter("color", color)
	Indicadores.pincel(m) # --- proceso/101 --- de pincel, con halo tenue y sesgo hacia la cámara
	return m


static var _fog_overlay: Material


## Capa para lo explorado que no se ve ahora: el recuerdo desaturado y apagado, como el suelo en la
## niebla (--- proceso 72 --- shaders/recuerdo.gdshader; data/vista_combate.json → niebla.recuerdo).
static func fog_overlay() -> Material:
	if _fog_overlay == null:
		var m := ShaderMaterial.new()
		m.shader = preload("res://src/game/shaders/recuerdo.gdshader")
		_fog_overlay = m
		fog_overlay_params()
	return _fog_overlay


## --- proceso 115 --- El recuerdo con el estilo de niebla elegido (WorldView.niebla_cfg).
static func fog_overlay_params() -> void:
	if _fog_overlay == null:
		return
	var r: Dictionary = WorldView.niebla_cfg().get("recuerdo", {})
	var m := _fog_overlay as ShaderMaterial
	m.set_shader_parameter("sat", float(r.get("saturacion", 0.2)))
	m.set_shader_parameter("valor", float(r.get("valor", 0.55)))
	m.set_shader_parameter("tinte", Color.html(str(r.get("tinte", "#d8dce6"))))


## Estandarte de equipo suelto para modelos importados (los GLB no traen el color del jugador).
static func team_banner(parent: Node3D, at: Vector3, team: Color) -> void:
	var p: Array = []
	_banner(p, at, 2.4, team)
	var mi := MeshInstance3D.new()
	mi.mesh = merge(p)
	parent.add_child(mi)

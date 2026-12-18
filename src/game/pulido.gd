class_name Pulido
extends RefCounted
## Animación pulida (proceso/71-animacion-pulida), lo que no es de la gente: el giro suave de las
## unidades, los cuerpos que quedan y se desvanecen, la obra de los edificios locales en tres
## etapas, el humo y el fuego del daño, y el derrumbe con polvo y escombros. Solo imagen: lee la
## simulación y no decide nada (docs/06). Todo lo que se puede ajustar, en data/arte_pulido.json.
## WorldView tiene uno (`pulido`) y le pasa los efectos; los efectos se avanzan en `render`.

static var _cfg := {}
var _fx: Array[Dictionary] = []
var view: WorldView # para el polvo de siempre


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_pulido.json"))
		_cfg = raw if raw is Dictionary else {"_vacio": true}
	return _cfg


# ---------------------------------------------------------------- Giro

## Giro hacia `want`: rápido de lejos y frenando al llegar (suave), con un tope de grados por
## segundo (giro.grados_s; los montados y los elefantes, más lentos).
static func girar(yaw: float, want: float, delta: float, clase := "") -> float:
	var g: Dictionary = cfg().get("giro", {})
	var tope := deg_to_rad(float(g.get(clase + "_grados_s", g.get("grados_s", 540))))
	var suave := float(g.get("suave", 12))
	var d := wrapf(want - yaw, -PI, PI)
	var paso := minf(absf(d) * suave, tope) * delta
	return yaw + signf(d) * minf(absf(d), paso)


# ---------------------------------------------------------------- Muertes

## Cuerpo que cae (con su animación `aps`, o la figura entera de costado si no tiene) y queda
## en el suelo muertes.queda_s antes de desvanecerse y hundirse.
func muerte(node: Node3D, aps: Array, yaw: float, montado := false) -> void:
	var m: Dictionary = cfg().get("muertes", {})
	var queda := float(m.get("montado_queda_s" if montado else "queda_s", 7.0))
	var fade := float(m.get("desvanece_s", 1.6))
	_fx.append({"kind": "cuerpo", "node": node, "t": 0.0, "queda": queda, "dur": queda + fade, "aps": aps, "yaw": yaw,
		"cae": float(m.get("maqueta_cae_s", 0.45)), "hundir": float(m.get("hundir_m", 0.18)), "fade": -1.0})


# ---------------------------------------------------------------- Obra de los edificios locales

static var _mats := {} # id del material del modelo -> ShaderMaterial de obra_revelar
static var _shader: Shader


## Si la obra de un edificio con modelo local se dibuja con el modelo (y no con la maqueta).
static func obra_local() -> bool:
	return bool(cfg().get("obra", {}).get("activo", false))


## Arma la obra alrededor del modelo (proceso/71; genérica desde proceso/114): la tierra removida
## y las pilas de material siempre; en la etapa 0, el cimiento marcado (zanja, estacas y cuerda);
## desde la etapa 1, el andamio del pueblo generado desde la caja del modelo
## (EstadoEdificio.andamio), que sube un poco por delante de lo construido. El modelo se muestra
## hasta la altura de lo construido: con obra_revelar los materiales comunes y los de
## edificio_material, y con su propio alto los muros del kit (kit_muro: suelo.w). Los recintos
## (proceso/65) suben por partes: primero el cerco y después cada pieza del patio, una tras otra,
## cada una con su andamio chico. Devuelve lo que `revelar` necesita cada cuadro.
static func obra(outer: Node3D, model: Node3D, stage: int, w: float, d: float, cfg_edad: Dictionary, civ := "", id := 0) -> Dictionary:
	var oc: Dictionary = cfg().get("obra", {})
	var eo := EstadoEdificio.sec("obra")
	var grupos: Array = []
	if model.has_meta("recinto"):
		grupos = _grupos_recinto(outer, model, oc, eo, stage, civ)
	else:
		var box := WorldView._aabb(model, Transform3D.IDENTITY)
		var g := _grupo([model], oc, 0.0, 100.0, box, true)
		if stage >= 1:
			_poner_andamio(outer, g, box, civ, oc)
		grupos.append(g)
	var mg := CivMeshes.margin()
	var hx := w / 2.0 - mg + 0.1
	var hz := d / 2.0 - mg + 0.1
	outer.add_child(EstadoEdificio.tierra(hx * 2.0, hz * 2.0, id))
	if stage == 0:
		# Cimiento: zanja oscura por el borde, estacas en las esquinas y al medio, cuerda entre ellas.
		var p: Array = []
		var estaca := Color(str(oc.get("estaca", "#7a5a3a")))
		var cuerda := Color(str(oc.get("cuerda", "#d8c8a0")))
		var zanja := Color(str(oc.get("zanja", "#5a4632")))
		var esq: Array = [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(hx, hz), Vector2(-hx, hz)]
		for i in 4:
			var a: Vector2 = esq[i]
			var b: Vector2 = esq[(i + 1) % 4]
			var mid := (a + b) * 0.5
			var largo := a.distance_to(b)
			var horiz := absf(a.y - b.y) < 0.001
			p.append([Meshes.box(largo + 0.12 if horiz else 0.14, 0.025, 0.14 if horiz else largo + 0.12), Meshes.xf(Vector3(mid.x, 0.01, mid.y)), zanja])
			p.append([Meshes.box(largo if horiz else 0.012, 0.012, 0.012 if horiz else largo), Meshes.xf(Vector3(mid.x, 0.22, mid.y)), cuerda])
			for s: Vector2 in [a, mid]:
				p.append([Meshes.cyl(0.018, 0.024, 0.34, 5), Meshes.xf(Vector3(s.x, 0.15, s.y)), estaca])
		var mi := MeshInstance3D.new()
		mi.mesh = Meshes.merge(p)
		outer.add_child(mi)
	# Pilas de material de la maqueta (las de CivMeshes.obra, sin su andamio).
	var pilas := MeshInstance3D.new()
	pilas.mesh = CivMeshes.obra(0, w, d, 0.0, cfg_edad)
	outer.add_child(pilas)
	return {"grupos": grupos, "outer": outer, "polvo": -100.0, "id": id, "w": hx * 2.0, "d": hz * 2.0, "civ": civ}


## Obra de una pieza por casillas (muro, torre, puerta del kit de proceso/100): sube con su
## propio alto, y las torres y puertas llevan andamio.
static func obra_pieza(outer: Node3D, stage: int, civ: String, id: int, con_andamio: bool) -> Dictionary:
	var oc: Dictionary = cfg().get("obra", {})
	var box := WorldView._aabb(outer, Transform3D.IDENTITY)
	var g := _grupo([outer], oc, 0.0, 100.0, box, false)
	if stage >= 1 and con_andamio:
		_poner_andamio(outer, g, box, civ, oc)
	return {"grupos": [g], "outer": outer, "polvo": -100.0, "id": id, "w": box.size.x, "d": box.size.z, "pieza": true, "civ": civ}


## Un grupo de la obra: lo que sube junto entre `desde` y `hasta` % de obra, de `caja` (en el
## espacio de outer). Cada geometría va por su camino: kit_muro (squash), obra_revelar (corte)
## o, si no se puede, aparece entera a media obra del grupo (ocultos).
static func _grupo(raices: Array, oc: Dictionary, desde: float, hasta: float, caja: AABB, cimiento: bool) -> Dictionary:
	var geos: Array = []
	var squash: Array = []
	var ocultos: Array = []
	for r: Node in raices:
		WorldView._each_geo(r, func(g: GeometryInstance3D) -> void:
			if _es_kit(g):
				var s: Variant = g.get_instance_shader_parameter("suelo")
				squash.append([g, s if s is Vector4 else Vector4(0, 0, 0, 1)])
			elif _a_revelar(g, oc):
				geos.append(g)
			else:
				ocultos.append(g))
	return {"geos": geos, "squash": squash, "ocultos": ocultos, "andamio": [], "abajo": caja.position.y, "arriba": caja.end.y,
		"desde": desde, "hasta": hasta, "cimiento": cimiento, "quitar_andamio": false}


## Andamio del pueblo alrededor de `caja` (en outer), con el corte un poco por delante de la obra.
static func _poner_andamio(outer: Node3D, g: Dictionary, caja: AABB, civ: String, oc: Dictionary) -> void:
	var alto := maxf(0.6, caja.end.y)
	var mi := MeshInstance3D.new()
	mi.mesh = EstadoEdificio.andamio(caja.size.x, caja.size.z, alto, civ)
	mi.position = Vector3(caja.position.x + caja.size.x * 0.5, 0.0, caja.position.z + caja.size.z * 0.5)
	mi.name = "Andamio"
	outer.add_child(mi)
	if _a_revelar(mi, oc, 0.0):
		g["andamio"].append(mi)


## Los grupos de un recinto: el cerco (muros, faja, kit) primero y después cada pieza del patio
## (en el orden de los datos), solapadas; el suelo se ve desde el principio.
static func _grupos_recinto(outer: Node3D, model: Node3D, oc: Dictionary, eo: Dictionary, stage: int, civ: String) -> Array:
	var rc: Dictionary = eo.get("recintos", {})
	var cerco_hasta := float(rc.get("cerco_hasta_pct", 50))
	var sol := float(rc.get("solape_pct", 30)) / 100.0
	var cerco: Array = []
	var piezas: Array = []
	for c in model.get_children():
		match str(c.get_meta("recinto_parte", "cerco")):
			"suelo":
				pass
			"pieza":
				piezas.append(c)
			_:
				cerco.append(c)
	var out: Array = []
	if not cerco.is_empty():
		var cb := AABB()
		for i in cerco.size():
			var b := WorldView._aabb(cerco[i], model.transform)
			cb = b if i == 0 else cb.merge(b)
		out.append(_grupo(cerco, oc, 0.0, cerco_hasta if not piezas.is_empty() else 100.0, cb, true))
		# --- proceso 120 (T6) --- Sin piezas en el patio (la casa colonial de Castilla y Portugal, que
		# va entera en la utilería del recinto), la obra no llevaba andamio: lo lleva el cerco.
		if piezas.is_empty() and stage >= 1 and bool(rc.get("andamio_sin_piezas", true)):
			_poner_andamio(outer, out[0], cb, civ, oc)
	if piezas.is_empty():
		return out
	var s0 := cerco_hasta * (1.0 - sol) if not cerco.is_empty() else 0.0
	var paso := (100.0 - s0) / float(piezas.size())
	for i in piezas.size():
		var b := WorldView._aabb(piezas[i], model.transform)
		var hasta := s0 + float(i + 1) * paso
		var g := _grupo([piezas[i]], oc, maxf(s0, hasta - paso * (1.0 + sol)), hasta, b, false)
		g["quitar_andamio"] = true
		if stage >= 1 and bool(rc.get("andamio_piezas", true)):
			_poner_andamio(outer, g, b, civ, oc)
		out.append(g)
	return out


static func _es_kit(g: GeometryInstance3D) -> bool:
	var m: Material = g.material_override
	if m == null:
		var mesh: Mesh = null
		if g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
			if mesh != null and mesh.get_surface_count() > 0:
				m = (g as MeshInstance3D).get_surface_override_material(0)
		elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null:
			mesh = (g as MultiMeshInstance3D).multimesh.mesh
		if m == null and mesh != null and mesh.get_surface_count() > 0:
			m = mesh.surface_get_material(0)
	return m is ShaderMaterial and (m as ShaderMaterial).shader != null and (m as ShaderMaterial).shader.resource_path.ends_with("kit_muro.gdshader")


## Cambia los materiales del modelo por el de la obra; false si no se puede (otro shader): esa
## pieza aparece entera a media obra. `borde_k`: la franja de material nuevo (0 en el andamio).
static func _a_revelar(g: GeometryInstance3D, oc: Dictionary, borde_k := 1.0) -> bool:
	if not g is MeshInstance3D or (g as MeshInstance3D).mesh == null:
		return false
	var mi := g as MeshInstance3D
	var nuevos: Array = []
	for i in mi.mesh.get_surface_count():
		var base := mi.get_surface_override_material(i)
		if base == null:
			base = mi.material_override
		if base == null:
			base = mi.mesh.surface_get_material(i)
		var m := _material_obra(base, oc, borde_k)
		if m == null:
			return false
		nuevos.append(m)
	mi.material_override = null
	for i in nuevos.size():
		mi.set_surface_override_material(i, nuevos[i])
	return true


static func _material_obra(base: Material, oc: Dictionary, borde_k := 1.0) -> ShaderMaterial:
	if base == null:
		return null
	var key := "%d_%d" % [base.get_instance_id(), roundi(borde_k * 10.0)]
	if _mats.has(key):
		return _mats[key]
	if _shader == null:
		_shader = load("res://src/game/shaders/obra_revelar.gdshader")
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("borde_color", Color(str(oc.get("borde", "#e8d8b0"))))
	m.set_shader_parameter("borde", float(oc.get("borde_m", 0.08)) * borde_k)
	var sh := (base as ShaderMaterial).shader.resource_path if base is ShaderMaterial and (base as ShaderMaterial).shader != null else ""
	if base is StandardMaterial3D:
		var sm := base as StandardMaterial3D
		m.set_shader_parameter("textura", sm.albedo_texture)
		m.set_shader_parameter("con_textura", sm.albedo_texture != null)
		m.set_shader_parameter("usar_color", sm.vertex_color_use_as_albedo)
		m.set_shader_parameter("color", sm.albedo_color)
	elif sh.ends_with("equipo_3d.gdshader"):
		var em := base as ShaderMaterial
		for k in ["textura", "mascara", "equipo", "luz_ref", "tinte", "brillo_max"]:
			m.set_shader_parameter(k, em.get_shader_parameter(k))
		m.set_shader_parameter("fuerza", em.get_shader_parameter("fuerza") if em.get_shader_parameter("fuerza") != null else 1.0)
	elif sh.ends_with("edificio_material.gdshader"): # --- proceso/114 --- los modelos con materiales reales (proceso/93)
		var em := base as ShaderMaterial
		var tx: Variant = em.get_shader_parameter("textura")
		m.set_shader_parameter("textura", tx)
		m.set_shader_parameter("con_textura", tx != null)
		for k in ["mascara", "equipo", "luz_ref", "brillo_max", "tinte"]:
			if em.get_shader_parameter(k) != null:
				m.set_shader_parameter(k, em.get_shader_parameter(k))
		m.set_shader_parameter("fuerza", 1.0 if bool(em.get_shader_parameter("usar_mascara")) else 0.0)
	else:
		_mats[key] = null
		return null
	_mats[key] = m
	return m


## Fracción del alto que se ve con `pct` de obra: en la etapa 0, el cimiento (cimiento_pct del
## alto); después, el resto de a poco hasta el 100 %.
static func fraccion(pct: float) -> float:
	var oc: Dictionary = cfg().get("obra", {})
	var cim := float(oc.get("cimiento_pct", 8)) / 100.0
	var et: Array = CivMeshes.arte().get("obra", {}).get("etapas_pct", [33, 66])
	var s1 := float(et[0]) if not et.is_empty() else 33.0
	if pct < s1:
		return cim * pct / maxf(1.0, s1)
	return cim + (1.0 - cim) * clampf((pct - s1) / maxf(1.0, 100.0 - s1), 0.0, 1.0)


## Cada cuadro: el corte de cada grupo a la altura de lo construido, el andamio un poco por
## delante, y una nube de polvo cada tanto de obra (obra.polvo_cada_pct).
static func revelar(info: Dictionary, pct: float) -> void:
	var outer: Node3D = info["outer"]
	if not is_instance_valid(outer) or not outer.is_inside_tree():
		return
	var eo := EstadoEdificio.sec("obra")
	var y0 := outer.global_position.y
	var adelante := float(EstadoEdificio.tipo_andamio(str(info.get("civ", ""))).get("adelante_m", 0.45))
	for g: Dictionary in info["grupos"]:
		var gp := clampf((pct - float(g["desde"])) / maxf(1.0, float(g["hasta"]) - float(g["desde"])) * 100.0, 0.0, 100.0)
		var f := fraccion(gp) if bool(g["cimiento"]) else gp / 100.0
		if bool(info.get("pieza", false)):
			f = maxf(0.06, gp / 100.0)
		var empezo := gp > 0.0 or float(g["desde"]) <= 0.0
		var corte := y0 + lerpf(float(g["abajo"]), float(g["arriba"]), f) if empezo else y0 - 100.0
		for geo: GeometryInstance3D in g["geos"]:
			geo.set_instance_shader_parameter("corte_y", corte)
		for s: Array in g["squash"]:
			var b: Vector4 = s[1]
			var sg := s[0] as GeometryInstance3D
			sg.set_instance_shader_parameter("suelo", Vector4(b.x, b.y, b.z, b.w * maxf(0.02, f)))
			sg.visible = empezo
		for o: GeometryInstance3D in g["ocultos"]:
			o.visible = gp >= 50.0
		for a: GeometryInstance3D in g["andamio"]:
			a.visible = empezo and not (bool(g["quitar_andamio"]) and gp >= 100.0)
			a.set_instance_shader_parameter("corte_y", corte + adelante)
	# Polvo de la obra.
	var cada := float(eo.get("polvo_cada_pct", 7))
	if pct - float(info["polvo"]) >= cada and bool(EstadoEdificio.calidad().get("polvo_obra", true)) and EstadoEdificio.vista != null:
		var primera := float(info["polvo"]) < 0.0
		info["polvo"] = pct
		if not primera:
			var id := int(info.get("id", 0))
			var a := EstadoEdificio._u(id, int(pct)) * TAU
			var hx := float(info.get("w", 1.0)) * 0.5
			var hz := float(info.get("d", 1.0)) * 0.5
			var k := 1.0 / maxf(absf(cos(a)) / maxf(hx, 0.1), absf(sin(a)) / maxf(hz, 0.1))
			EstadoEdificio.vista._dust(outer.global_position + Vector3(cos(a) * k, 0.12, sin(a) * k), float(eo.get("polvo_tam", 0.32)))


# ---------------------------------------------------------------- Daño: humo y fuego

static var _quad: QuadMesh
static var _mat_humo: StandardMaterial3D
static var _mat_fuego: StandardMaterial3D
static var _tex_suave: Texture2D


## --- proceso/114 --- El daño en tres niveles (capa de grietas y hollín, humo, fuego, chispas, luz
## y restos), genérico para cualquier edificio: EstadoEdificio.danio. `pieza`: muros, torres y
## puertas por casillas.
static func danio(v: Dictionary, e: SimEntity, struct: Node3D, pieza := false) -> void:
	EstadoEdificio.danio(v, e, struct, pieza)


static func _emisor(clase: String, at: Vector3, dc: Dictionary, lado: float) -> GPUParticles3D:
	var c: Dictionary = dc.get(clase, {})
	var p := GPUParticles3D.new()
	p.position = at
	p.amount = int(c.get("cantidad", 16))
	p.lifetime = float(c.get("vida_s", 3.0))
	p.preprocess = p.lifetime
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = float(c.get("abre_grados", 12))
	pm.initial_velocity_min = float(c.get("sube_min", 0.5))
	pm.initial_velocity_max = float(c.get("sube_max", 0.9))
	pm.gravity = Vector3(float(c.get("viento_x", 0.12)), float(c.get("empuje", 0.1)), float(c.get("viento_z", 0.08)))
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = float(c.get("radio", 0.15)) * clampf(lado / 2.0, 1.0, 2.0)
	pm.scale_min = float(c.get("tam_min", 0.5))
	pm.scale_max = float(c.get("tam_max", 1.0))
	var crece := Curve.new()
	crece.add_point(Vector2(0, float(c.get("tam_inicio", 0.4))))
	crece.add_point(Vector2(1, float(c.get("tam_fin", 1.6))))
	var ct := CurveTexture.new()
	ct.curve = crece
	pm.scale_curve = ct
	var g := Gradient.new()
	var cols: Array = c.get("colores", ["#5a5652c0", "#8a868000"])
	g.set_color(0, Color(str(cols[0])))
	g.set_color(1, Color(str(cols[cols.size() - 1])))
	if cols.size() > 2:
		g.add_point(0.4, Color(str(cols[1])))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	p.process_material = pm
	if _quad == null:
		_quad = QuadMesh.new()
		_quad.size = Vector2(1.0, 1.0)
		_tex_suave = _suave()
		_mat_humo = _mat_particula(false)
		_mat_fuego = _mat_particula(true)
	var qm := _quad.duplicate() as QuadMesh
	qm.material = _mat_fuego if clase == "fuego" else _mat_humo
	p.draw_pass_1 = qm
	return p


static func _mat_particula(aditivo: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	if aditivo: # el fuego brilla un poco y no se lava sobre los techos claros
		m.emission_enabled = true
		m.emission = Color(1.0, 0.55, 0.15)
		m.emission_energy_multiplier = 0.6
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _tex_suave
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m


## Mancha redonda y suave (la textura de cada partícula).
static func _suave() -> Texture2D:
	var n := 32
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var d := Vector2(x - n / 2.0 + 0.5, y - n / 2.0 + 0.5).length() / (n / 2.0)
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- Derrumbe

## --- proceso/114 --- El derrumbe genérico: el edificio tiembla (temblor_s), se hunde y se ladea
## acelerando, con una nube de polvo al empezar y otra más grande al tocar el suelo; queda un
## montón de escombros del material del edificio (EstadoEdificio.familias_de, guardadas en
## v["ruina"]) que crece mientras cae, dura calidad.escombros_s y se desvanece. Si ardía, los
## escombros humean un rato (humea_s). En los presets con trozos, saltan pedazos que rebotan y
## quedan con los escombros. Sirve igual para casas, recintos, murallas, puertas y torres.
func derrumbe(node: Node3D, id: int, v := {}) -> void:
	var dc := EstadoEdificio.sec("derrumbe")
	var q := EstadoEdificio.calidad()
	var box := WorldView._aabb(node, Transform3D.IDENTITY) # en el espacio del padre
	var lado := maxf(0.8, maxf(box.size.x, box.size.z))
	var alto := maxf(0.5, box.size.y)
	var ardia := int((v.get("danio", {}) as Dictionary).get("nivel", 0)) >= 3
	var fams: Array = v.get("ruina", dc.get("defecto", ["piedra", "madera"]))
	var ang := float(id % 8) / 8.0 * TAU
	var temblor := float(dc.get("temblor_s", 0.35))
	var dur := float(dc.get("dur_s", 2.2))
	var parent := node.get_parent()
	var base := Vector3(node.position.x, node.position.y, node.position.z)
	_fx.append({"kind": "derrumbe", "node": node, "t": 0.0, "dur": temblor + dur, "temblor": temblor, "temblor_m": float(dc.get("temblor_m", 0.035)),
		"alto": alto, "hundir": float(dc.get("hundir_pct", 92)) / 100.0, "aplasta": float(dc.get("aplasta_pct", 28)) / 100.0,
		"eje": Vector3(cos(ang), 0, sin(ang)), "ladeo": deg_to_rad(float(dc.get("ladeo_grados", 11))), "base": base,
		"golpe": float(dc.get("golpe_pct", 70)) / 100.0, "golpeo": false, "lado": lado, "parent": parent})
	_polvo(parent, base, lado, dc.get("polvo", {}))
	# Escombros del material del edificio.
	var mi := MeshInstance3D.new()
	mi.mesh = EstadoEdificio.escombros(lado, id, fams, 1.0, true, ardia)
	mi.position = base
	mi.scale = Vector3(1, 0.01, 1)
	mi.name = "Escombros"
	parent.add_child(mi)
	var queda := float(q.get("escombros_s", 30))
	# Tope de escombros: con más de max_escombros, los más viejos empiezan a irse ya.
	var esc: Array = []
	for f in _fx:
		if f["kind"] == "escombros":
			esc.append(f)
	var sobran := esc.size() + 1 - int(q.get("max_escombros", 24))
	for i in maxi(0, sobran):
		esc[i]["queda"] = minf(float(esc[i]["queda"]), float(esc[i]["t"]))
	_fx.append({"kind": "escombros", "node": mi, "t": 0.0, "dur": queda + float(dc.get("escombros_desvanece_s", 3)), "queda": queda,
		"crece_desde": temblor, "crece": dur * 0.85, "fade": -1.0})
	if ardia:
		var hc: Dictionary = dc.get("humea", {})
		var h := EstadoEdificio.emisor(hc, Vector3(0, 0.25, 0), lado)
		mi.add_child(h)
		var hs := float(dc.get("humea_s", 14))
		_fx.append({"kind": "humea", "node": h, "t": 0.0, "dur": hs + float(hc.get("vida_s", 3.0)), "queda": hs})
	# Trozos que saltan (solo en los presets que los piden).
	var nt := int(q.get("trozos", 0))
	if lado < 1.6: # una casilla (muro, torre, puerta): pocos, que un tramo largo no llene el cielo
		nt = mini(nt, int(dc.get("trozos", {}).get("por_casilla", 2)))
	if nt > 0:
		var tc: Dictionary = dc.get("trozos", {})
		var familias: Dictionary = dc.get("familias", {})
		for i in mini(nt, int(tc.get("cantidad", 10))):
			var fam: Dictionary = familias.get(str(fams[i % fams.size()]), {})
			var cols: Array = fam.get("colores", ["#7e766a"])
			var s := lerpf(float(tc.get("tam_min", 0.12)), float(tc.get("tam_max", 0.28)), EstadoEdificio._u(id, i * 11))
			var tr := MeshInstance3D.new()
			tr.mesh = _caja_unidad()
			tr.material_override = EstadoEdificio.mat_color(Color(str(cols[i % cols.size()])))
			tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var a := EstadoEdificio._u(id, i * 11 + 1) * TAU
			var r := lado * 0.3 * EstadoEdificio._u(id, i * 11 + 2)
			tr.position = base + Vector3(cos(a) * r, alto * lerpf(0.4, 0.85, EstadoEdificio._u(id, i * 11 + 3)), sin(a) * r)
			tr.scale = Vector3(s, s * 0.7, s * 0.85)
			parent.add_child(tr)
			var vel := float(tc.get("velocidad", 2.6)) * lerpf(0.5, 1.0, EstadoEdificio._u(id, i * 11 + 4))
			_fx.append({"kind": "trozo", "node": tr, "t": 0.0, "dur": queda + float(dc.get("escombros_desvanece_s", 3)), "queda": queda,
				"v": Vector3(cos(a) * vel, float(tc.get("sube", 3.2)) * lerpf(0.4, 1.0, EstadoEdificio._u(id, i * 11 + 5)), sin(a) * vel),
				"giro": Vector3(EstadoEdificio._u(id, i) * 8.0 - 4.0, EstadoEdificio._u(id, i + 3) * 8.0 - 4.0, EstadoEdificio._u(id, i + 5) * 8.0 - 4.0),
				"suelo": base.y + s * 0.3, "g": float(tc.get("gravedad", 9.8)), "rebote": float(tc.get("rebote", 0.3)), "s": s, "fade": -1.0})


static var _caja: BoxMesh


static func _caja_unidad() -> BoxMesh:
	if _caja == null:
		_caja = BoxMesh.new()
		_caja.size = Vector3.ONE
	return _caja


## Una nube de polvo de una sola tanda (GPUParticles, anillo alrededor del pie); se libera sola.
func _polvo(parent: Node, en: Vector3, lado: float, c: Dictionary) -> void:
	if parent == null or c.is_empty():
		return
	var p := EstadoEdificio.emisor(c, Vector3.ZERO, lado, true)
	p.position = en + Vector3(0, 0.15, 0)
	p.emitting = true
	parent.add_child(p)
	_fx.append({"kind": "efimero", "node": p, "t": 0.0, "dur": p.lifetime + 0.6})


# ---------------------------------------------------------------- Avance de los efectos

func render(delta: float, velocidad: float) -> void:
	EstadoEdificio.lod(delta) # --- proceso/114 --- topes y LOD del humo y el fuego
	var keep: Array[Dictionary] = []
	for f in _fx:
		var node: Node3D = f["node"] if is_instance_valid(f["node"]) else null
		if node == null:
			continue
		var dt := delta * velocidad
		f["t"] += dt
		var t: float = f["t"]
		var k: float = clampf(t / float(f["dur"]), 0.0, 1.0)
		match f["kind"]:
			"cuerpo":
				# --- proceso/119 --- fuera de la pantalla el cuerpo no se anima ni se funde: junta el
				# tiempo y lo aplica al volver (en el juego tardío hay decenas por el mapa).
				if view != null and not view._en_pantalla(node.global_position):
					f["acc"] = float(f.get("acc", 0.0)) + dt
				else:
					var adt := dt + float(f.get("acc", 0.0))
					f["acc"] = 0.0
					var aps: Array = f["aps"]
					if aps.is_empty():
						var fall := clampf(t / float(f["cae"]), 0.0, 1.0)
						fall = 1.0 - (1.0 - fall) * (1.0 - fall)
						node.rotation = Vector3(fall * PI * 0.5 * 0.95, f["yaw"], 0)
					else:
						for ap: AnimationPlayer in aps:
							if is_instance_valid(ap):
								ap.advance(adt)
					_cuerpo_se_va(f, node, t)
			"derrumbe":
				var base: Vector3 = f["base"]
				var tb: float = f["temblor"]
				if t < tb:
					var tm := float(f["temblor_m"]) * (t / maxf(tb, 0.01))
					node.position = base + Vector3(sin(t * 63.0) * tm, 0.0, cos(t * 57.0) * tm)
				else:
					var kc := clampf((t - tb) / maxf(0.01, float(f["dur"]) - tb), 0.0, 1.0)
					var e := kc * kc
					node.basis = Basis(Vector3.UP.cross(f["eje"]).normalized(), e * float(f["ladeo"])) \
							* Basis.from_scale(Vector3(1.0 + e * 0.08, 1.0 - e * float(f["aplasta"]), 1.0 + e * 0.08))
					node.position = base + Vector3(sin(t * 40.0) * 0.012 * (1.0 - kc), -e * float(f["alto"]) * float(f["hundir"]), 0.0)
					if not bool(f["golpeo"]) and kc >= float(f["golpe"]):
						f["golpeo"] = true
						_polvo(f["parent"], base, float(f["lado"]), EstadoEdificio.sec("derrumbe").get("polvo_golpe", {}))
			"escombros":
				var c0: float = f["crece_desde"]
				var crece: float = f["crece"]
				var sy := clampf((t - c0) / maxf(0.01, crece), 0.01, 1.0)
				if node.scale.y != sy:
					node.scale = Vector3(1, sy, 1)
				var queda: float = f["queda"]
				if t > queda:
					var fk := clampf((t - queda) / maxf(0.01, float(f["dur"]) - queda), 0.0, 1.0)
					(node as GeometryInstance3D).transparency = fk
					node.position.y -= dt * 0.05
			"trozo":
				var vel: Vector3 = f["v"]
				if vel != Vector3.ZERO:
					vel.y -= float(f["g"]) * dt
					node.position += vel * dt
					var gv: Vector3 = f["giro"]
					node.rotation += gv * dt
					if node.position.y <= float(f["suelo"]) and vel.y < 0.0:
						node.position.y = float(f["suelo"])
						vel = Vector3(vel.x * 0.5, -vel.y * float(f["rebote"]), vel.z * 0.5)
						f["giro"] = gv * 0.4
						if absf(vel.y) < 0.6:
							vel = Vector3.ZERO
					f["v"] = vel
				var queda: float = f["queda"]
				if t > queda:
					var fk := clampf((t - queda) / maxf(0.01, float(f["dur"]) - queda), 0.0, 1.0)
					(node as GeometryInstance3D).transparency = fk
					node.position.y -= dt * 0.05
			"humea":
				if t > float(f["queda"]) and (node as GPUParticles3D).emitting:
					(node as GPUParticles3D).emitting = false
		if k >= 1.0:
			node.queue_free()
		else:
			keep.append(f)
	_fx = keep


func vivos(kind: String) -> int:
	var n := 0
	for f in _fx:
		if f["kind"] == kind:
			n += 1
	return n


## --- proceso/119 --- El cuerpo que queda se hunde y se funde al final (antes, dentro de render).
static func _cuerpo_se_va(f: Dictionary, node: Node3D, t: float) -> void:
	var queda: float = f["queda"]
	if t > queda:
		var fk := clampf((t - queda) / maxf(0.01, float(f["dur"]) - queda), 0.0, 1.0)
		node.position.y = -fk * float(f["hundir"])
		if absf(fk - float(f["fade"])) > 0.04:
			f["fade"] = fk
			WorldView._each_geo(node, func(g: GeometryInstance3D) -> void: g.transparency = fk)

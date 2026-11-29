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


## Arma la obra alrededor del modelo: cimiento marcado (etapa 0), andamio con telas (etapas 1 y
## 2) y el modelo con el material que lo muestra hasta la altura de lo construido. Devuelve lo
## que `revelar` necesita cada cuadro.
static func obra(outer: Node3D, model: Node3D, stage: int, w: float, d: float, cfg_edad: Dictionary) -> Dictionary:
	var oc: Dictionary = cfg().get("obra", {})
	var box := WorldView._aabb(model, Transform3D.IDENTITY)
	var top := box.end.y
	var geos: Array = []
	var ocultos: Array = []
	WorldView._each_geo(model, func(g: GeometryInstance3D) -> void:
		if _a_revelar(g, oc):
			geos.append(g)
		else:
			ocultos.append([g, WorldView._aabb(g, Transform3D.IDENTITY).position.y]))
	var mg := CivMeshes.margin()
	var hx := w / 2.0 - mg + 0.1
	var hz := d / 2.0 - mg + 0.1
	var p: Array = []
	var estaca := Color(str(oc.get("estaca", "#7a5a3a")))
	var cuerda := Color(str(oc.get("cuerda", "#d8c8a0")))
	var zanja := Color(str(oc.get("zanja", "#5a4632")))
	if stage == 0:
		# Cimiento: zanja oscura por el borde, estacas en las esquinas y al medio, cuerda entre ellas.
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
	else:
		# Andamio: postes, travesaños, diagonales y telas en los dos lados de atrás (la cámara mira
		# hacia +x+z: las telas no tapan lo que se levanta).
		var alto := maxf(0.8, top * 1.04)
		var palo := Color(str(oc.get("palo", "#8a6a44")))
		var postes: Array = [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(-hx, hz), Vector2(hx, hz)]
		if w >= 3:
			postes.append_array([Vector2(0, -hz), Vector2(0, hz)])
		if d >= 3:
			postes.append_array([Vector2(-hx, 0), Vector2(hx, 0)])
		for c: Vector2 in postes:
			p.append([Meshes.cyl(0.028, 0.034, alto, 5), Meshes.xf(Vector3(c.x, alto / 2.0, c.y)), palo])
		var niveles := maxi(1, int(alto / 0.65))
		for i in niveles:
			var y := (i + 1) * alto / (niveles + 0.25)
			p.append([Meshes.box(hx * 2.0, 0.032, 0.032), Meshes.xf(Vector3(0, y, hz)), palo.darkened(0.1)])
			p.append([Meshes.box(hx * 2.0, 0.032, 0.032), Meshes.xf(Vector3(0, y, -hz)), palo.darkened(0.1)])
			p.append([Meshes.box(0.032, 0.032, hz * 2.0), Meshes.xf(Vector3(hx, y, 0)), palo.darkened(0.1)])
			p.append([Meshes.box(0.032, 0.032, hz * 2.0), Meshes.xf(Vector3(-hx, y, 0)), palo.darkened(0.1)])
			# Tablón de andar, del lado de adelante.
			p.append([Meshes.box(hx * 1.7, 0.025, 0.16), Meshes.xf(Vector3(0, y - 0.03, -hz - 0.08)), palo.lightened(0.15)])
		# Diagonales en los lados de adelante.
		var diag := sqrt(alto * alto + 4.0 * hx * hx)
		p.append([Meshes.box(0.026, diag, 0.026), Meshes.xf(Vector3(0, alto / 2.0, -hz - 0.02), Vector3(0, 0, rad_to_deg(atan2(2.0 * hx, alto)))), palo])
		var diag2 := sqrt(alto * alto + 4.0 * hz * hz)
		p.append([Meshes.box(0.026, diag2, 0.026), Meshes.xf(Vector3(-hx - 0.02, alto / 2.0, 0), Vector3(rad_to_deg(atan2(2.0 * hz, alto)), 0, 0)), palo])
		# Telas colgadas de arriba, en dos paños por lado.
		var telas: Array = oc.get("tela", ["#d8cbb0", "#c4ae86"])
		var t_alto := alto * float(oc.get("tela_alto_pct", 55)) / 100.0
		var ty := alto - t_alto / 2.0 - 0.04
		for k in 2:
			var col := Color(str(telas[k % telas.size()]))
			var sx := hx * (0.5 if k == 0 else -0.45)
			p.append([Meshes.box(hx * 0.95, t_alto * (1.0 if k == 0 else 0.8), 0.012), Meshes.xf(Vector3(sx, ty + (0.0 if k == 0 else t_alto * 0.1), hz + 0.03)), col])
			var sz := hz * (0.45 if k == 0 else -0.5)
			p.append([Meshes.box(0.012, t_alto * (0.85 if k == 0 else 1.0), hz * 0.95), Meshes.xf(Vector3(hx + 0.03, ty, sz)), col.darkened(0.06)])
	var mi := MeshInstance3D.new()
	mi.mesh = Meshes.merge(p)
	outer.add_child(mi)
	# Pilas de material de la maqueta (las de CivMeshes.obra, sin su andamio).
	var pilas := MeshInstance3D.new()
	pilas.mesh = CivMeshes.obra(0, w, d, 0.0, cfg_edad)
	outer.add_child(pilas)
	return {"geos": geos, "ocultos": ocultos, "abajo": box.position.y, "arriba": top, "outer": outer}


## Cambia los materiales del modelo por el de la obra; false si no se puede (otro shader): esa
## pieza aparece entera cuando la obra llega a su base.
static func _a_revelar(g: GeometryInstance3D, oc: Dictionary) -> bool:
	if not g is MeshInstance3D or (g as MeshInstance3D).mesh == null:
		return false
	var mi := g as MeshInstance3D
	var nuevos: Array = []
	for i in mi.mesh.get_surface_count():
		var base := mi.get_surface_override_material(i)
		if base == null:
			base = mi.mesh.surface_get_material(i)
		var m := _material_obra(base, oc)
		if m == null:
			return false
		nuevos.append(m)
	for i in nuevos.size():
		mi.set_surface_override_material(i, nuevos[i])
	return true


static func _material_obra(base: Material, oc: Dictionary) -> ShaderMaterial:
	if base == null:
		return null
	var key := base.get_instance_id()
	if _mats.has(key):
		return _mats[key]
	if _shader == null:
		_shader = load("res://src/game/shaders/obra_revelar.gdshader")
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("borde_color", Color(str(oc.get("borde", "#e8d8b0"))))
	m.set_shader_parameter("borde", float(oc.get("borde_m", 0.08)))
	if base is StandardMaterial3D:
		var sm := base as StandardMaterial3D
		m.set_shader_parameter("textura", sm.albedo_texture)
		m.set_shader_parameter("con_textura", sm.albedo_texture != null)
		m.set_shader_parameter("usar_color", sm.vertex_color_use_as_albedo)
		m.set_shader_parameter("color", sm.albedo_color)
	elif base is ShaderMaterial and (base as ShaderMaterial).shader != null and (base as ShaderMaterial).shader.resource_path.ends_with("equipo_3d.gdshader"):
		var em := base as ShaderMaterial
		for k in ["textura", "mascara", "equipo", "luz_ref", "tinte", "brillo_max"]:
			m.set_shader_parameter(k, em.get_shader_parameter(k))
		m.set_shader_parameter("fuerza", em.get_shader_parameter("fuerza") if em.get_shader_parameter("fuerza") != null else 1.0)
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


## Cada cuadro: el corte a la altura de lo construido.
static func revelar(info: Dictionary, pct: float) -> void:
	var outer: Node3D = info["outer"]
	if not is_instance_valid(outer) or not outer.is_inside_tree():
		return
	var y0 := outer.global_position.y
	var corte := y0 + lerpf(float(info["abajo"]), float(info["arriba"]), fraccion(pct))
	for g: GeometryInstance3D in info["geos"]:
		g.set_instance_shader_parameter("corte_y", corte)
	for o: Array in info["ocultos"]:
		(o[0] as GeometryInstance3D).visible = y0 + float(o[1]) < corte


# ---------------------------------------------------------------- Daño: humo y fuego

static var _quad: QuadMesh
static var _mat_humo: StandardMaterial3D
static var _mat_fuego: StandardMaterial3D
static var _tex_suave: Texture2D


## Humo con menos de danio.humo_pct de vida y fuego con menos de danio.fuego_pct, en uno a tres
## puntos del techo según el tamaño. Se arma o se quita solo al cambiar de nivel.
static func danio(v: Dictionary, e: SimEntity, struct: Node3D) -> void:
	var dc: Dictionary = cfg().get("danio", {})
	if not bool(dc.get("activo", true)) or e.hp_max <= 0:
		return
	var pct := 100 * e.hp / e.hp_max
	var nivel := 0
	if e.built and e.hp > 0:
		if pct < int(dc.get("fuego_pct", 33)):
			nivel = 2
		elif pct < int(dc.get("humo_pct", 66)):
			nivel = 1
	var cur: Dictionary = v.get("danio", {})
	if int(cur.get("nivel", 0)) == nivel and (nivel == 0 or is_instance_valid(cur.get("nodo"))):
		return
	if cur.has("nodo") and is_instance_valid(cur["nodo"]):
		(cur["nodo"] as Node).queue_free()
	if nivel == 0:
		v.erase("danio")
		return
	var box := WorldView._aabb(struct, Transform3D.IDENTITY)
	var raiz := Node3D.new()
	raiz.name = "Danio"
	var lado := maxf(e.w, e.h)
	var n := 1 if lado < 3 else (2 if lado < 4 else 3)
	for i in n:
		var ang := float(((e.id * 7 + i * 3) % 12)) / 12.0 * TAU
		var r := 0.0 if i == 0 else lado * 0.22
		var at := Vector3(cos(ang) * r, box.end.y * (0.85 if i == 0 else 0.6), sin(ang) * r)
		raiz.add_child(_emisor("humo_fuego" if nivel == 2 else "humo", at, dc, lado))
		if nivel == 2:
			raiz.add_child(_emisor("fuego", at - Vector3(0, box.end.y * 0.12, 0), dc, lado))
	(v["node"] as Node3D).add_child(raiz)
	v["danio"] = {"nivel": nivel, "nodo": raiz}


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

## El edificio se hunde y se ladea levantando polvo; queda un montón de escombros que dura
## derrumbe.escombros_s y se desvanece.
func derrumbe(node: Node3D, id: int, v := {}) -> void:
	var dc: Dictionary = cfg().get("derrumbe", {})
	var box := WorldView._aabb(node, Transform3D.IDENTITY)
	var lado := maxf(1.0, maxf(box.size.x, box.size.z))
	var alto := maxf(0.5, box.size.y)
	var dn: Variant = v.get("danio", {}).get("nodo")
	if dn is Node and is_instance_valid(dn):
		(dn as Node).free()
	var ang := float(id % 8) / 8.0 * TAU
	_fx.append({"kind": "derrumbe", "node": node, "t": 0.0, "dur": float(dc.get("dur_s", 2.4)), "alto": alto,
		"eje": Vector3(cos(ang), 0, sin(ang)), "ladeo": deg_to_rad(float(dc.get("ladeo_grados", 9))), "y0": node.position.y,
		"polvo": int(dc.get("polvo", 14)), "polvo_tam": float(dc.get("polvo_tam", 0.45)), "lado": lado, "soltado": 0})
	# Escombros.
	var p: Array = []
	var cols: Array = dc.get("colores", ["#7e766a", "#6a5038", "#9a8a6a", "#5a4a3a"])
	var n := int(dc.get("piezas_por_casilla", 7)) * int(ceil(lado * lado / 1.0))
	n = mini(n, int(dc.get("piezas_max", 60)))
	for i in n:
		var h := (id * 9301 + i * 49297) % 233280
		var u := float(h % 1000) / 1000.0
		var w := float((h / 1000) % 1000) / 1000.0
		var r := sqrt(u) * lado * 0.48
		var a := w * TAU
		var s := 0.08 + float((h / 7) % 100) / 100.0 * 0.16 * clampf(lado / 2.0, 1.0, 1.8)
		var pos := Vector3(cos(a) * r, s * 0.35 * (1.0 - r / (lado * 0.5)) * 2.0, sin(a) * r)
		var col := Color(str(cols[i % cols.size()]))
		if i % 3 == 1: # tabla o viga
			p.append([Meshes.box(s * 3.0, s * 0.35, s * 0.5), Meshes.xf(pos, Vector3(float(h % 30) - 15.0, float(h % 360), float((h / 3) % 20) - 10.0)), col])
		else:
			p.append([Meshes.box(s, s * 0.7, s * 0.9), Meshes.xf(pos, Vector3(float(h % 40), float(h % 360), float((h / 5) % 40))), col])
	p.append([Meshes.cyl(lado * 0.34, lado * 0.4, 0.03, 10), Meshes.xf(Vector3(0, -0.005, 0)), Color(str(dc.get("suelo", "#5e5040")))])
	var mi := MeshInstance3D.new()
	mi.mesh = Meshes.merge(p)
	mi.position = node.position
	mi.scale = Vector3(1, 0.01, 1)
	node.get_parent().add_child(mi)
	var queda := float(dc.get("escombros_s", 30))
	_fx.append({"kind": "escombros", "node": mi, "t": 0.0, "dur": queda + float(dc.get("escombros_desvanece_s", 3)), "queda": queda,
		"crece": float(dc.get("dur_s", 2.4)) * 0.6})


# ---------------------------------------------------------------- Avance de los efectos

func render(delta: float, velocidad: float) -> void:
	var keep: Array[Dictionary] = []
	for f in _fx:
		var node: Node3D = f["node"]
		if not is_instance_valid(node):
			continue
		var dt := delta * velocidad
		f["t"] += dt
		var t: float = f["t"]
		var k: float = clampf(t / float(f["dur"]), 0.0, 1.0)
		match f["kind"]:
			"cuerpo":
				var aps: Array = f["aps"]
				if aps.is_empty():
					var fall := clampf(t / float(f["cae"]), 0.0, 1.0)
					fall = 1.0 - (1.0 - fall) * (1.0 - fall)
					node.rotation = Vector3(fall * PI * 0.5 * 0.95, f["yaw"], 0)
				else:
					for ap: AnimationPlayer in aps:
						if is_instance_valid(ap):
							ap.advance(dt)
				var queda: float = f["queda"]
				if t > queda:
					var fk := clampf((t - queda) / maxf(0.01, float(f["dur"]) - queda), 0.0, 1.0)
					node.position.y = -fk * float(f["hundir"])
					if absf(fk - float(f["fade"])) > 0.04:
						f["fade"] = fk
						WorldView._each_geo(node, func(g: GeometryInstance3D) -> void: g.transparency = fk)
			"derrumbe":
				var e := k * k
				node.position.y = float(f["y0"]) - e * float(f["alto"]) * 0.95
				node.basis = Basis(Vector3.UP.cross(f["eje"]).normalized(), e * float(f["ladeo"])) * Basis.from_scale(Vector3(1.0 + e * 0.08, 1.0 - e * 0.25, 1.0 + e * 0.08))
				node.position.x += sin(t * 40.0) * 0.01 * (1.0 - k)
				# Polvo en dos tandas: al empezar y a la mitad de la caída.
				var s := int(f["soltado"])
				if s < 2 and k >= (0.0 if s == 0 else 0.45) and view != null:
					f["soltado"] = s + 1
					var lado: float = f["lado"]
					for i in int(f["polvo"]):
						var a := float(i) / float(f["polvo"]) * TAU + float(s)
						var r := lado * (0.35 + 0.25 * float(i % 3) / 2.0)
						view._dust(Vector3(node.position.x, float(f["y0"]), node.position.z) + Vector3(cos(a) * r, 0.1 + float(i % 4) * 0.25, sin(a) * r), float(f["polvo_tam"]) * (1.0 + float(i % 3) * 0.25))
			"escombros":
				var crece: float = f["crece"]
				node.scale = Vector3(1, clampf(t / maxf(0.01, crece), 0.01, 1.0), 1)
				var queda: float = f["queda"]
				if t > queda:
					var fk := clampf((t - queda) / maxf(0.01, float(f["dur"]) - queda), 0.0, 1.0)
					(node as GeometryInstance3D).transparency = fk
					node.position.y -= dt * 0.05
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

class_name VidaAmbiente
extends Node3D
## --- proceso/125-base-por-edad-y-vida --- Vida ambiente (data/vida_ambiente.json): bandadas que
## levantan vuelo cuando pasa gente, humo de los fogones de las casas, aves de corral, perros y cuyes
## que deambulan cerca de las casas, y polvo de viento en los biomas secos.
##
## Solo imagen y sonido: la simulación no lo ve y el hash no cambia. El azar es propio (semilla de los
## datos), nada de esto es una entidad (no va al minimapa ni se elige) y solo existe cerca de la
## cámara: con la cámara lejos (zoom_max) se apaga. Topes por preset (graficos.json → efectos.*.vida).
##
## `al_tick` corre con la simulación quieta (WorldView.on_tick): lee las casas visibles, la gente que se
## mueve y los lugares libres para posarse. `paso` corre en el cuadro (WorldView.dibujar) y no lee la
## simulación: mueve lo que ya se copió.

static var nivel := 3
static var _cfg := {}

var view: WorldView
var rng := RandomNumberGenerator.new()
var _ticks := 0
var _reloj := 0.0
var _terreno := ""
var _caja := Rect2()
var _foco := Vector3.ZERO
var _zoom := 28.0
var _lejos := 0.0 # 0 = cerca, 1 = ya no se ve (por el zoom)

# Lo que se copia en al_tick
var _movidos := PackedVector2Array() # gente que se mueve (visible), en x, z
var _lugares: Array[Vector2] = [] # suelo libre dentro de la pantalla, para posarse
var _casas: Array = [] # [Vector3 pos, String civ, int id, int w, int h]

# Bandadas
var _aves: MultiMeshInstance3D
var _bandadas: Array = [] # Dictionary por bandada
# Humo
var _humos: Array[GPUParticles3D] = []
var _humo_de: Array[int] = [] # id de la casa de cada emisor
var _humo_t := 0.0
# Corral
var _bichos_mm := {} # especie -> MultiMeshInstance3D
var _bichos: Array = [] # Dictionary por animal
var _corral_t := 0.0
# Polvo
var _polvo: GPUParticles3D
var _polvo_k := 0.0

## Cuántas veces levantó vuelo una bandada (las pruebas lo leen).
var vuelos := 0


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vida_ambiente.json"))
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


## Nivel del preset (0 a 3): lo leen las vistas en el próximo cuadro.
static func calidad(n: int) -> void:
	nivel = clampi(n, 0, 3)


static func _tope(a: Variant) -> int:
	if nivel <= 0 or not a is Array or (a as Array).is_empty():
		return 0
	return int((a as Array)[clampi(nivel - 1, 0, (a as Array).size() - 1)])


func setup(v: WorldView) -> void:
	view = v
	name = "VidaAmbiente"
	rng.seed = int(cfg().get("semilla", 125))
	_terreno = str(v.sim.terrain) if v.sim != null else ""
	_armar_aves()
	_armar_humo()
	_armar_corral()
	_armar_polvo()


# ---------------------------------------------------------------- con la simulación quieta

func al_tick() -> void:
	if not bool(cfg().get("activo", true)) or nivel <= 0 or view == null or view.sim == null:
		return
	_ticks += 1
	var sim := view.sim
	if _ticks % 3 == 0:
		_movidos.clear()
		var mirar := _caja.grow(4.0)
		if mirar.size.x > 0.0:
			for e in sim.all_units():
				if not e.alive or e.inside >= 0 or e.mv_tick < sim.tick - 2:
					continue
				var p := Vector2(e.x / 1000.0, e.y / 1000.0)
				if not mirar.has_point(p):
					continue
				if view.fog_on and e.owner != view.local and not sim.fog.is_visible(view.local, e):
					continue
				_movidos.append(p)
	if _ticks % 20 == 1 and _caja.size.x > 0.0:
		_buscar_lugares(sim)
	if _ticks % 25 == 2:
		_buscar_casas(sim)


func _buscar_lugares(sim: Sim) -> void:
	_lugares.clear()
	var n := sim.map.n
	var adentro := _caja.grow(-4.0)
	if adentro.size.x <= 2.0 or adentro.size.y <= 2.0:
		adentro = _caja
	for i in 24:
		var p := Vector2(rng.randf_range(adentro.position.x, adentro.end.x), rng.randf_range(adentro.position.y, adentro.end.y))
		var tx := int(p.x)
		var ty := int(p.y)
		if tx < 1 or ty < 1 or tx >= n - 1 or ty >= n - 1:
			continue
		if sim.map.is_water(tx, ty) or sim.map.occupant(tx, ty) != -1:
			continue
		if view.fog_on and sim.fog.state(view.local, tx, ty) != 2:
			continue
		_lugares.append(p)


func _buscar_casas(sim: Sim) -> void:
	_casas.clear()
	var en: Array = (cfg().get("humo", {}) as Dictionary).get("en", ["casa"])
	var mirar := _caja.grow(6.0)
	if mirar.size.x <= 0.0:
		return
	for e in sim.all_buildings():
		if not e.alive or not e.built or e.owner < 0 or not en.has(e.type):
			continue
		var c := Vector2(e.x / 1000.0, e.y / 1000.0)
		if not mirar.has_point(c):
			continue
		if view.fog_on and e.owner != view.local and not sim.fog.is_visible(view.local, e):
			continue
		_casas.append([Vector3(c.x, WorldView.height_at(c.x, c.y), c.y), view._civ_de(e.owner), e.id, e.w, e.h])


# ---------------------------------------------------------------- en el cuadro

func paso(delta: float, cam: Camera3D) -> void:
	var activo := bool(cfg().get("activo", true)) and nivel > 0 and cam != null
	if activo:
		_caja = view._caja_pantalla(cam, 0.0)
		var rc := cam.get_parent() as RtsCamera
		if rc != null:
			_foco = rc.focus
			_zoom = rc.zoom
		var zmax := float(cfg().get("zoom_max", 62))
		_lejos = clampf((_zoom - (zmax - 10.0)) / 10.0, 0.0, 1.0)
		if _caja.size.x <= 0.0 or _lejos >= 1.0:
			activo = false
	_reloj += delta
	_paso_aves(delta if activo else 0.0, activo)
	_paso_humo(delta, activo)
	_paso_corral(delta if activo else 0.0, activo)
	_paso_polvo(activo)


# ---------------------------------------------------------------- bandadas

func _malla_pajaro() -> ArrayMesh:
	# Cuerpo en rombo, dos alas (que el sombreador bate) y la cola. El frente mira a -z.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := [
		[Vector3(0, 0.05, -0.5), Vector3(-0.09, 0.0, -0.05), Vector3(0.09, 0.0, -0.05)],
		[Vector3(-0.09, 0.0, -0.05), Vector3(0, 0.02, 0.35), Vector3(0.09, 0.0, -0.05)],
		[Vector3(0, 0.05, -0.5), Vector3(0.09, 0.0, -0.05), Vector3(0, 0.1, -0.05)],
		[Vector3(0, 0.05, -0.5), Vector3(0, 0.1, -0.05), Vector3(-0.09, 0.0, -0.05)],
		[Vector3(-0.06, 0.02, -0.18), Vector3(-0.5, 0.0, 0.0), Vector3(-0.06, 0.02, 0.08)],
		[Vector3(0.06, 0.02, -0.18), Vector3(0.06, 0.02, 0.08), Vector3(0.5, 0.0, 0.0)],
		[Vector3(0, 0.02, 0.25), Vector3(-0.1, 0.02, 0.5), Vector3(0.1, 0.02, 0.5)],
	]
	for t: Array in tris:
		st.set_normal(Vector3.UP)
		for p: Vector3 in t:
			st.add_vertex(p)
	return st.commit()


const _AVES_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 color : source_color = vec3(0.23, 0.2, 0.17);
uniform float hz = 9.0;
void vertex() {
	// INSTANCE_CUSTOM: x = cuánto bate (0 posado, 1 en vuelo), y = fase
	float ala = smoothstep(0.07, 0.5, abs(VERTEX.x));
	float bate = INSTANCE_CUSTOM.x;
	VERTEX.x *= mix(0.3, 1.0, bate);
	VERTEX.y += sin(TIME * hz * 6.2831 + INSTANCE_CUSTOM.y * 6.2831) * ala * 0.45 * bate;
}
void fragment() {
	ALBEDO = color;
	ROUGHNESS = 0.9;
}
"""


func _armar_aves() -> void:
	var ac: Dictionary = cfg().get("aves", {})
	var maxb := int((ac.get("bandadas", [1, 3, 5]) as Array).back())
	var maxp := int((ac.get("pajaros", [6, 10]) as Array).back())
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _malla_pajaro()
	mm.instance_count = maxb * maxp
	mm.visible_instance_count = 0
	_aves = MultiMeshInstance3D.new()
	_aves.name = "Aves"
	_aves.multimesh = mm
	_aves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = _AVES_SHADER
	m.shader = sh
	var col := Color(str((ac.get("por_terreno", {}) as Dictionary).get(_terreno, ac.get("color", "3b332c"))))
	m.set_shader_parameter("color", col)
	m.set_shader_parameter("hz", float(ac.get("aleteo_hz", 9.0)))
	_aves.material_override = m
	_aves.extra_cull_margin = 16384.0 # se mueven por todo el mapa: que no las recorte una caja vieja
	add_child(_aves)


func _nueva_bandada() -> Dictionary:
	var ac: Dictionary = cfg().get("aves", {})
	var pr: Array = ac.get("pajaros", [6, 10])
	var n := rng.randi_range(int(pr[0]), int(pr[1]))
	var pj: Array = []
	for i in n:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 1.1
		pj.append({"off": Vector2(cos(a), sin(a)) * r, "fase": rng.randf(), "yaw": rng.randf() * TAU, "salto": 0.0,
				"alt": rng.randf_range(-0.6, 0.6), "lado": rng.randf_range(-1.0, 1.0)})
	return {"estado": "fuera", "pos": Vector3.ZERO, "vel": Vector3.ZERO, "dest": Vector2.ZERO, "t": 0.0, "pj": pj, "giro": 1.0}


func _paso_aves(dt: float, activo: bool) -> void:
	var ac: Dictionary = cfg().get("aves", {})
	var quiero := _tope(ac.get("bandadas", [1, 3, 5])) if activo else 0
	while _bandadas.size() < quiero:
		_bandadas.append(_nueva_bandada())
	if _bandadas.size() > quiero:
		_bandadas.resize(quiero)
	var mm := _aves.multimesh
	var k := 0
	if quiero == 0:
		mm.visible_instance_count = 0
		return
	var tam := float(ac.get("tam", 0.34))
	var susto := float(ac.get("susto", 3.6))
	var vel := float(ac.get("vel", 5.5))
	for b: Dictionary in _bandadas:
		_mover_bandada(b, dt, ac, susto, vel)
		if b["estado"] == "fuera":
			continue
		var c: Vector3 = b["pos"]
		var volando: bool = b["estado"] != "posada"
		for p: Dictionary in b["pj"]:
			if k >= mm.instance_count:
				break
			var off: Vector2 = p["off"]
			var pos: Vector3
			var yaw: float = p["yaw"]
			if volando:
				var v: Vector3 = b["vel"]
				var lado := Vector3(-v.z, 0, v.x).normalized() if Vector2(v.x, v.z).length() > 0.01 else Vector3.RIGHT
				pos = c + Vector3(off.x, 0, off.y) * 1.6 + Vector3.UP * float(p["alt"]) + lado * float(p["lado"]) * 0.8
				pos.y += sin(_reloj * 2.0 + float(p["fase"]) * 6.0) * 0.15
				yaw = atan2(v.x, v.z) + PI
			else:
				# posados: picotean y dan saltitos
				p["salto"] = maxf(0.0, float(p["salto"]) - dt * 3.0)
				if rng.randf() < dt * 0.4:
					p["salto"] = 1.0
					p["yaw"] = float(p["yaw"]) + rng.randf_range(-1.2, 1.2)
					p["off"] = off + Vector2(rng.randf_range(-0.15, 0.15), rng.randf_range(-0.15, 0.15))
				var gx := c.x + off.x
				var gz := c.z + off.y
				pos = Vector3(gx, WorldView.height_at(gx, gz) + 0.04 + sin(float(p["salto"]) * PI) * 0.12, gz)
			var esc := tam * (1.0 - _lejos * 0.3)
			mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * esc), pos))
			mm.set_instance_custom_data(k, Color(1.0 if volando else (0.25 if float(p["salto"]) > 0.5 else 0.0), float(p["fase"]), 0, 0))
			k += 1
	mm.visible_instance_count = k


func _mover_bandada(b: Dictionary, dt: float, ac: Dictionary, susto: float, vel: float) -> void:
	b["t"] = float(b["t"]) + dt
	match str(b["estado"]):
		"fuera":
			# Entra volando desde el borde de la pantalla hacia un lugar libre.
			if _lugares.is_empty() or _caja.size.x <= 0.0:
				return
			var dest: Vector2 = _lugares[rng.randi() % _lugares.size()]
			var desde := dest + Vector2.from_angle(rng.randf() * TAU) * (maxf(_caja.size.x, _caja.size.y) * 0.6 + 6.0)
			var alt := rng.randf_range(float(ac.get("alto_vuelo", [4.5, 8])[0]), float(ac.get("alto_vuelo", [4.5, 8])[1]))
			b["pos"] = Vector3(desde.x, WorldView.height_at(desde.x, desde.y) + alt, desde.y)
			b["dest"] = dest
			b["estado"] = "baja"
			b["t"] = 0.0
			b["vel"] = Vector3(dest.x - desde.x, 0, dest.y - desde.y).normalized() * vel
		"posada":
			var c: Vector3 = b["pos"]
			var c2 := Vector2(c.x, c.z)
			# Lejos de la pantalla: se va y vuelve a entrar por el borde.
			if not _caja.grow(8.0).has_point(c2):
				b["estado"] = "fuera"
				return
			var amenaza := Vector2.INF
			for m in _movidos:
				if m.distance_squared_to(c2) < susto * susto:
					amenaza = m
					break
			if amenaza == Vector2.INF and rng.randf() < dt * float(ac.get("prob_s", 0.012)):
				amenaza = c2 + Vector2.from_angle(rng.randf() * TAU)
			if amenaza != Vector2.INF:
				_levantar(b, c2 - amenaza, ac, vel)
		"vuela":
			var c: Vector3 = b["pos"]
			var v: Vector3 = b["vel"]
			var meta_y := WorldView.height_at(c.x, c.z) + float(b.get("alt", 6.0))
			v.y = lerpf(v.y, (meta_y - c.y) * 1.2, minf(1.0, dt * 1.5))
			var h := Vector2(v.x, v.z).rotated(float(b["giro"]) * dt * 0.35) # una vuelta amplia
			v = Vector3(h.x, v.y, h.y)
			b["vel"] = v
			b["pos"] = c + v * dt
			if float(b["t"]) > float(b.get("dura", 5.0)):
				var dest := _destino(Vector2(c.x, c.z))
				if dest == Vector2.INF:
					b["estado"] = "fuera"
					return
				b["dest"] = dest
				b["estado"] = "baja"
				b["t"] = 0.0
		"baja":
			var c: Vector3 = b["pos"]
			var dest: Vector2 = b["dest"]
			var falta := Vector2(dest.x - c.x, dest.y - c.z)
			var d := falta.length()
			var suelo := WorldView.height_at(dest.x, dest.y)
			var dir := falta / maxf(d, 0.001)
			var rap := minf(vel, d * 1.5 + 0.6)
			var v := Vector3(dir.x * rap, 0, dir.y * rap)
			var y := lerpf(suelo, c.y, clampf(d / 6.0, 0.0, 1.0)) if d < 6.0 else c.y
			b["vel"] = v
			b["pos"] = Vector3(c.x + v.x * dt, lerpf(c.y, y, minf(1.0, dt * 3.0)), c.z + v.z * dt)
			if d < 0.25 or float(b["t"]) > 20.0:
				b["pos"] = Vector3(dest.x, suelo, dest.y)
				b["estado"] = "posada"
				b["t"] = 0.0


func _levantar(b: Dictionary, lejos_de: Vector2, ac: Dictionary, vel: float) -> void:
	var dir := lejos_de.normalized() if lejos_de.length() > 0.01 else Vector2.from_angle(rng.randf() * TAU)
	var alto: Array = ac.get("alto_vuelo", [4.5, 8.0])
	var dura: Array = ac.get("vuelo_s", [4.0, 7.0])
	b["estado"] = "vuela"
	b["t"] = 0.0
	b["alt"] = rng.randf_range(float(alto[0]), float(alto[1]))
	b["dura"] = rng.randf_range(float(dura[0]), float(dura[1]))
	b["giro"] = 1.0 if rng.randf() < 0.5 else -1.0
	b["vel"] = Vector3(dir.x * vel, vel * 0.9, dir.y * vel)
	vuelos += 1
	var c: Vector3 = b["pos"]
	view.sonido_combate.emit("aleteo", str((b["pj"] as Array).size()), c)


## Un lugar libre para posarse, a 8–20 casillas, dentro de la pantalla y lejos de la gente.
func _destino(desde: Vector2) -> Vector2:
	var susto := float((cfg().get("aves", {}) as Dictionary).get("susto", 3.6)) * 1.5
	var mejor := Vector2.INF
	for i in mini(8, _lugares.size()):
		var p: Vector2 = _lugares[rng.randi() % _lugares.size()]
		var d := p.distance_to(desde)
		if d < 6.0 or d > 24.0:
			continue
		var libre := true
		for m in _movidos:
			if m.distance_squared_to(p) < susto * susto:
				libre = false
				break
		if libre:
			return p
		mejor = p
	return mejor


# ---------------------------------------------------------------- humo de los fogones

static var _humo_tex: Texture2D


static func _textura_humo() -> Texture2D:
	if _humo_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(0.5, 0.0)
		t.width = 64
		t.height = 64
		_humo_tex = t
	return _humo_tex


func _particulas(cantidad: int, vida: float, col: Color, tam: Array, vel: Vector3, rango: float, caja: Vector3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = maxi(1, cantidad)
	p.lifetime = vida
	p.preprocess = vida
	p.local_coords = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-30, -4, -30), Vector3(60, 20, 60))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = caja
	pm.direction = vel.normalized() if vel.length() > 0.001 else Vector3.UP
	pm.spread = rango
	pm.initial_velocity_min = vel.length() * 0.7
	pm.initial_velocity_max = vel.length() * 1.2
	pm.gravity = Vector3.ZERO
	pm.scale_min = 1.0
	pm.scale_max = 1.3
	var sc := Curve.new()
	sc.add_point(Vector2(0, float(tam[0]) / float(tam[1])))
	sc.add_point(Vector2(1, 1))
	var sct := CurveTexture.new()
	sct.curve = sc
	pm.scale_curve = sct
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	gr.colors = PackedColorArray([Color(col, 0.0), Color(col, col.a), Color(col, 0.0)])
	var grt := GradientTexture1D.new()
	grt.gradient = gr
	pm.color_ramp = grt
	p.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2.ONE * float(tam[1])
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _textura_humo()
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	q.material = m
	p.draw_pass_1 = q
	return p


func _armar_humo() -> void:
	var hc: Dictionary = cfg().get("humo", {})
	var maxn := int((hc.get("emisores", [2, 5, 9]) as Array).back())
	var col := Color(str(hc.get("color", "c9c4bb")))
	col.a = float(hc.get("alfa", 0.32))
	var w: Array = hc.get("viento", [0.12, 0.05])
	var sube := float(hc.get("subida", 0.45))
	for i in maxn:
		var p := _particulas(7, float(hc.get("vida_s", 5.0)), col, hc.get("tam", [0.5, 1.6]), Vector3(float(w[0]), sube, float(w[1])), 12.0, Vector3(0.35, 0.05, 0.35))
		p.name = "Humo%d" % i
		p.emitting = false
		p.visible = false
		add_child(p)
		_humos.append(p)
		_humo_de.append(-1)


func _paso_humo(dt: float, activo: bool) -> void:
	var quiero := _tope((cfg().get("humo", {}) as Dictionary).get("emisores", [2, 5, 9])) if activo else 0
	_humo_t -= dt
	if _humo_t > 0.0 and quiero > 0:
		return
	_humo_t = float((cfg().get("humo", {}) as Dictionary).get("cada_s", 1.5))
	# Las casas más cercanas al centro de la pantalla.
	var orden: Array = []
	if quiero > 0:
		for c: Array in _casas:
			var p: Vector3 = c[0]
			if _caja.has_point(Vector2(p.x, p.z)):
				orden.append([Vector2(p.x, p.z).distance_squared_to(Vector2(_foco.x, _foco.z)), c])
		orden.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var elegidas := {}
	for i in mini(quiero, orden.size()):
		elegidas[int(orden[i][1][2])] = orden[i][1]
	# Se quedan los emisores que siguen en una casa elegida; los demás pasan a las nuevas.
	var libres: Array[int] = []
	for i in _humos.size():
		if _humo_de[i] >= 0 and elegidas.has(_humo_de[i]):
			elegidas.erase(_humo_de[i])
		else:
			libres.append(i)
			if _humo_de[i] >= 0 or _humos[i].emitting:
				_humos[i].emitting = false
				_humo_de[i] = -1
	for id: int in elegidas:
		if libres.is_empty():
			break
		var i: int = libres.pop_front()
		var c: Array = elegidas[id]
		var techo := _alto_de(id)
		var p := _humos[i]
		p.global_position = (c[0] as Vector3) + Vector3(0, techo * 0.85, 0)
		p.visible = true
		p.restart()
		p.emitting = true
		_humo_de[i] = id
	for i in libres:
		if _humo_de[i] < 0 and not _humos[i].emitting:
			_humos[i].visible = false


## Alto del cuerpo de un edificio (la caja de su modelo), para el humo.
func _alto_de(id: int) -> float:
	var v: Dictionary = view.visuals.get(id, {})
	if v.has("alto_vida"):
		return float(v["alto_vida"])
	var s: Variant = v.get("struct")
	var h := 1.6
	if s is Node3D and is_instance_valid(s):
		h = clampf(WorldView._aabb(s as Node3D, Transform3D.IDENTITY).end.y, 0.8, 4.0)
		v["alto_vida"] = h
	return h


# ---------------------------------------------------------------- el corral

func _malla_bicho(especie: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	match especie:
		"gallina":
			_caja_st(st, Vector3(0, 0.45, 0.05), Vector3(0.36, 0.34, 0.55), Color("b8875a"))
			_caja_st(st, Vector3(0, 0.75, -0.25), Vector3(0.2, 0.24, 0.22), Color("c4935f"))
			_caja_st(st, Vector3(0, 0.92, -0.25), Vector3(0.05, 0.1, 0.16), Color("b3362a"))
			_caja_st(st, Vector3(0, 0.74, -0.39), Vector3(0.06, 0.05, 0.08), Color("d9a640"))
			_caja_st(st, Vector3(0, 0.62, 0.32), Vector3(0.16, 0.3, 0.16), Color("5a3b26"))
			_caja_st(st, Vector3(-0.08, 0.14, 0.02), Vector3(0.04, 0.28, 0.04), Color("d9a640"))
			_caja_st(st, Vector3(0.08, 0.14, 0.02), Vector3(0.04, 0.28, 0.04), Color("d9a640"))
		"pato":
			_caja_st(st, Vector3(0, 0.36, 0.05), Vector3(0.4, 0.3, 0.7), Color("2f2b2a"))
			_caja_st(st, Vector3(0, 0.62, -0.3), Vector3(0.2, 0.24, 0.22), Color("e8e4dc"))
			_caja_st(st, Vector3(0, 0.6, -0.45), Vector3(0.1, 0.06, 0.14), Color("b3483a"))
			_caja_st(st, Vector3(0.0, 0.42, 0.08), Vector3(0.42, 0.12, 0.4), Color("f0ece4"))
			_caja_st(st, Vector3(-0.08, 0.1, 0.05), Vector3(0.05, 0.2, 0.05), Color("c98a40"))
			_caja_st(st, Vector3(0.08, 0.1, 0.05), Vector3(0.05, 0.2, 0.05), Color("c98a40"))
		"perro":
			var c := Color("8a6a48")
			_caja_st(st, Vector3(0, 0.55, 0.0), Vector3(0.28, 0.26, 0.75), c)
			_caja_st(st, Vector3(0, 0.74, -0.45), Vector3(0.24, 0.24, 0.26), c)
			_caja_st(st, Vector3(0, 0.7, -0.63), Vector3(0.12, 0.1, 0.14), Color("5a4430"))
			_caja_st(st, Vector3(-0.08, 0.92, -0.42), Vector3(0.05, 0.1, 0.05), c)
			_caja_st(st, Vector3(0.08, 0.92, -0.42), Vector3(0.05, 0.1, 0.05), c)
			_caja_st(st, Vector3(0, 0.72, 0.45), Vector3(0.05, 0.05, 0.28), c)
			for x: float in [-0.09, 0.09]:
				for z: float in [-0.28, 0.28]:
					_caja_st(st, Vector3(x, 0.22, z), Vector3(0.07, 0.44, 0.07), Color("6e5238"))
		_: # cuy: un bollo con manchas
			_caja_st(st, Vector3(0, 0.3, 0.05), Vector3(0.5, 0.5, 0.8), Color("e3d2b8"))
			_caja_st(st, Vector3(0.05, 0.42, 0.2), Vector3(0.44, 0.32, 0.4), Color("a8683a"))
			_caja_st(st, Vector3(0, 0.36, -0.38), Vector3(0.36, 0.34, 0.26), Color("8a5630"))
	st.generate_normals()
	return st.commit()


func _caja_st(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void:
	var h := s * 0.5
	var v := [Vector3(-h.x, -h.y, -h.z), Vector3(h.x, -h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(-h.x, h.y, -h.z),
			Vector3(-h.x, -h.y, h.z), Vector3(h.x, -h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z)]
	var caras := [[0, 1, 2, 3], [5, 4, 7, 6], [4, 0, 3, 7], [1, 5, 6, 2], [3, 2, 6, 7], [4, 5, 1, 0]]
	st.set_color(col)
	for f: Array in caras:
		for i: int in [0, 2, 1, 0, 3, 2]:
			st.set_color(col)
			st.add_vertex(c + (v[f[i]] as Vector3))


func _armar_corral() -> void:
	var cc: Dictionary = cfg().get("corral", {})
	var maxn := int((cc.get("animales", [4, 10, 18]) as Array).back())
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	for sp: String in (cc.get("especies", {}) as Dictionary):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _malla_bicho(sp)
		mm.instance_count = maxn
		mm.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.name = "Corral_" + sp
		mi.multimesh = mm
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.extra_cull_margin = 16384.0
		add_child(mi)
		_bichos_mm[sp] = mi


func _paso_corral(dt: float, activo: bool) -> void:
	var cc: Dictionary = cfg().get("corral", {})
	var quiero := _tope(cc.get("animales", [4, 10, 18])) if activo else 0
	_corral_t -= dt
	if (_corral_t <= 0.0 and activo) or quiero == 0:
		_corral_t = 2.0
		_repartir_corral(quiero, cc)
	var esp: Dictionary = cc.get("especies", {})
	var cuenta := {}
	for sp: String in _bichos_mm:
		cuenta[sp] = 0
	for b: Dictionary in _bichos:
		var sp := str(b["sp"])
		var d: Dictionary = esp.get(sp, {})
		_mover_bicho(b, d, dt)
		var mm: MultiMesh = (_bichos_mm[sp] as MultiMeshInstance3D).multimesh
		var k: int = cuenta[sp]
		if k >= mm.instance_count:
			continue
		var p: Vector2 = b["pos"]
		var alto := float(d.get("alto", 0.3))
		var y := WorldView.height_at(p.x, p.y)
		var bas := Basis(Vector3.UP, float(b["yaw"]))
		if float(b["espera"]) > 0.0 and bool(d.get("picotea", false)) and fmod(_reloj + float(b["fase"]), 1.6) < 0.5:
			bas = bas * Basis(Vector3.RIGHT, -0.45) # picotea
		elif float(b["espera"]) <= 0.0:
			y += absf(sin((_reloj + float(b["fase"])) * 14.0)) * alto * 0.08
		mm.set_instance_transform(k, Transform3D(bas.scaled(Vector3.ONE * alto), Vector3(p.x, y, p.y)))
		cuenta[sp] = k + 1
	for sp: String in _bichos_mm:
		(_bichos_mm[sp] as MultiMeshInstance3D).multimesh.visible_instance_count = int(cuenta[sp])


func _repartir_corral(quiero: int, cc: Dictionary) -> void:
	var orden: Array = []
	if quiero > 0:
		for c: Array in _casas:
			var p: Vector3 = c[0]
			if _caja.has_point(Vector2(p.x, p.z)):
				orden.append([Vector2(p.x, p.z).distance_squared_to(Vector2(_foco.x, _foco.z)), c])
		orden.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var por_casa := maxi(1, int(cc.get("por_casa", 2)))
	var casas_q := {}
	for i in mini(orden.size(), ceili(float(quiero) / por_casa)):
		casas_q[int(orden[i][1][2])] = orden[i][1]
	# Se quedan los de las casas que siguen; se sacan los demás.
	var quedan: Array = []
	var ya := {}
	for b: Dictionary in _bichos:
		if casas_q.has(int(b["casa"])) and quedan.size() < quiero:
			quedan.append(b)
			ya[int(b["casa"])] = int(ya.get(int(b["casa"]), 0)) + 1
	_bichos = quedan
	var pp: Dictionary = cc.get("por_pueblo", {})
	for id: int in casas_q:
		var c: Array = casas_q[id]
		var lista: Array = pp.get(str(c[1]), pp.get("_defecto", ["gallina"]))
		for j in range(int(ya.get(id, 0)), por_casa):
			if _bichos.size() >= quiero:
				break
			var sp := str(lista[(id * 7 + j * 3) % lista.size()])
			if not _bichos_mm.has(sp):
				continue
			var centro: Vector3 = c[0]
			var r := _radio_casa(c, cc)
			var a := rng.randf() * TAU
			_bichos.append({"sp": sp, "casa": id, "c": Vector2(centro.x, centro.z), "r": r, "ang": a,
					"pos": Vector2(centro.x, centro.z) + Vector2.from_angle(a) * rng.randf_range(r.x, r.y),
					"dest": Vector2.INF, "espera": rng.randf_range(0.0, 2.0), "yaw": rng.randf() * TAU, "fase": rng.randf() * 3.0})


func _radio_casa(c: Array, cc: Dictionary) -> Vector2:
	var ra: Array = cc.get("radio", [0.5, 1.8])
	var media := maxf(float(c[3]), float(c[4])) * 0.5
	return Vector2(media + float(ra[0]), media + float(ra[1]))


func _mover_bicho(b: Dictionary, d: Dictionary, dt: float) -> void:
	if dt <= 0.0:
		return
	if float(b["espera"]) > 0.0:
		b["espera"] = float(b["espera"]) - dt
		return
	var dest: Vector2 = b["dest"]
	var pos: Vector2 = b["pos"]
	if dest == Vector2.INF:
		# Un punto de la ronda alrededor de la casa, del mismo lado (no la cruza).
		var r: Vector2 = b["r"]
		var a := float(b["ang"]) + rng.randf_range(-0.9, 0.9)
		b["ang"] = a
		dest = (b["c"] as Vector2) + Vector2.from_angle(a) * rng.randf_range(r.x, r.y)
		b["dest"] = dest
	var falta := dest - pos
	var dist := falta.length()
	var paso := float(d.get("vel", 0.5)) * dt
	if dist <= paso:
		b["pos"] = dest
		b["dest"] = Vector2.INF
		var es: Array = d.get("espera_s", [1.0, 4.0])
		b["espera"] = rng.randf_range(float(es[0]), float(es[1]))
		return
	var dir := falta / dist
	b["pos"] = pos + dir * paso
	b["yaw"] = atan2(dir.x, dir.y) + PI # el frente mira a -z


# ---------------------------------------------------------------- polvo de viento

func _armar_polvo() -> void:
	var pc: Dictionary = cfg().get("polvo", {})
	_polvo_k = float((pc.get("por_terreno", {}) as Dictionary).get(_terreno, 0.0))
	if _polvo_k <= 0.0:
		return
	var col := Color(str(pc.get("color", "c8b48e")))
	col.a = float(pc.get("alfa", 0.13)) * clampf(_polvo_k, 0.3, 1.0)
	var w: Array = pc.get("viento", [1.6, 0.5])
	var maxn := int((pc.get("nubes", [0, 14, 24]) as Array).back())
	_polvo = _particulas(maxn, float(pc.get("vida_s", 6.0)), col, pc.get("tam", [2.5, 5.0]), Vector3(float(w[0]), 0.08, float(w[1])), 6.0, Vector3(22, 0.3, 16))
	_polvo.name = "Polvo"
	_polvo.emitting = false
	_polvo.visible = false
	_polvo.visibility_aabb = AABB(Vector3(-40, -4, -40), Vector3(80, 16, 80))
	add_child(_polvo)


func _paso_polvo(activo: bool) -> void:
	if _polvo == null:
		return
	var quiero := roundi(_tope((cfg().get("polvo", {}) as Dictionary).get("nubes", [0, 14, 24])) * _polvo_k) if activo else 0
	if quiero <= 0 or _lejos > 0.5:
		if _polvo.emitting:
			_polvo.emitting = false
		return
	if _polvo.amount != quiero:
		_polvo.amount = quiero
	_polvo.visible = true
	_polvo.emitting = true
	_polvo.global_position = Vector3(_foco.x, WorldView.height_at(_foco.x, _foco.z) + 0.4, _foco.z)


## Cuántas cosas vivas hay ahora (las pruebas lo leen): aves, emisores de humo, animales, polvo.
func cuenta() -> Dictionary:
	var h := 0
	for p in _humos:
		if p.emitting:
			h += 1
	return {"aves": _aves.multimesh.visible_instance_count if _aves != null else 0, "bandadas": _bandadas.size(),
			"humo": h, "corral": _bichos.size(), "polvo": _polvo != null and _polvo.emitting}

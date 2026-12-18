class_name EfectosCombate
extends Node3D
## Efectos del combate que se ven (proceso/72-combate-y-niebla): chispas y polvo de los golpes por
## material, tiros que se leen (flecha, jabalina, piedra de honda, bola, bala con su humo y piedra de
## asedio con su sombra), el destello del que recibe, el aviso de baja y el aro del blanco de lo que
## tenés elegido. Solo la vista: lee la simulación y no la toca.
##
## Rendimiento: las partículas viven en dos MultiMesh (mezcla y suma de luz) con tope por calidad
## (data/vista_combate.json → calidad; Opciones → «Efectos de combate»); los tiros y los aros se
## sacan de reservas y vuelven a ellas, sin crear nodos en la pelea.

static var _cfg := {}

var view: WorldView
var _mix: Lote
var _add: Lote
var _tiros: Array[Dictionary] = []
var _libres := {} # clase -> Array[Node3D]
var _sombras: Array[MeshInstance3D] = []
var _flash := {} # id de la visual -> {geos, t}
var _aros: Array[Dictionary] = [] # avisos de baja
var _focos: Array[MeshInstance3D] = []
var _t := 0.0
## --- proceso/124 --- pólvora, polvo, esquirlas, salpicaduras (reservas de GPUParticles3D).
var batalla: EfectosBatalla
var _cam_pos := Vector3.INF
## Cuántos de cada cosa salieron (las pruebas lo leen).
var cuenta := {}


## data/vista_combate.json, leído una vez.
static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/vista_combate.json"))
		_cfg = raw if raw is Dictionary else {}
	return _cfg


static func calidad() -> Dictionary:
	var c: Dictionary = cfg().get("calidad", {})
	return c.get(Opciones.efectos_calidad, c.get("alta", {}))


static func col(s: Variant, a := 1.0) -> Color:
	var c := Color.html(str(s)) if str(s) != "" else Color.WHITE
	c.a = a
	return c


## Partículas de un modo de mezcla: arreglos empaquetados y un MultiMesh. Las muertas se cambian por
## la última viva, así las vivas quedan juntas al principio y se dibujan con visible_instance_count.
class Lote:
	var mm: MultiMesh
	var n := 0
	var cap := 0
	var pos := PackedVector3Array()
	var vel := PackedVector3Array()
	var t := PackedFloat32Array()
	var dur := PackedFloat32Array()
	var s0 := PackedFloat32Array()
	var s1 := PackedFloat32Array()
	var grav := PackedFloat32Array()
	var col := PackedColorArray()
	var sem := PackedFloat32Array()

	func _init(c: int, mesh: Mesh) -> void:
		cap = c
		mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = c
		mm.visible_instance_count = 0
		# Los arreglos empaquetados se copian al pasarlos: uno por uno.
		pos.resize(c)
		vel.resize(c)
		t.resize(c)
		dur.resize(c)
		s0.resize(c)
		s1.resize(c)
		grav.resize(c)
		col.resize(c)
		sem.resize(c)

	func add(p: Vector3, v: Vector3, d: float, a: float, b: float, g: float, c: Color, tope: int) -> bool:
		if n >= mini(cap, tope):
			return false
		pos[n] = p
		vel[n] = v
		t[n] = 0.0
		dur[n] = maxf(0.02, d)
		s0[n] = a
		s1[n] = b
		grav[n] = g
		col[n] = c
		sem[n] = randf()
		n += 1
		return true

	func _mover(de: int, a: int) -> void:
		pos[a] = pos[de]
		vel[a] = vel[de]
		t[a] = t[de]
		dur[a] = dur[de]
		s0[a] = s0[de]
		s1[a] = s1[de]
		grav[a] = grav[de]
		col[a] = col[de]
		sem[a] = sem[de]

	func paso(dt: float, b: Basis, aparece: bool) -> void:
		var i := 0
		var drag := maxf(0.0, 1.0 - dt * 2.2)
		while i < n:
			t[i] += dt
			if t[i] >= dur[i]:
				n -= 1
				if i < n:
					_mover(n, i)
				continue
			var v := vel[i] * drag
			v.y -= grav[i] * dt
			vel[i] = v
			var p := pos[i] + v * dt
			pos[i] = p
			var k := t[i] / dur[i]
			var s := lerpf(s0[i], s1[i], k)
			var c := col[i]
			# El polvo entra rápido y se va despacio; la chispa se apaga.
			c.a *= (minf(1.0, k * 8.0) if aparece else 1.0) * (1.0 - k)
			mm.set_instance_transform(i, Transform3D(Basis(b.x * s, b.y * s, b.z * s), p))
			mm.set_instance_color(i, c)
			mm.set_instance_custom_data(i, Color(sem[i], 0, 0, 0))
			i += 1
		mm.visible_instance_count = n


func setup(v: WorldView) -> void:
	view = v
	var cap := int((cfg().get("calidad", {}).get("alta", {}) as Dictionary).get("max_particulas", 600))
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var ruido := NoiseTexture2D.new()
	ruido.width = 128
	ruido.height = 128
	ruido.seamless = true
	ruido.generate_mipmaps = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.05
	ruido.noise = fn
	var m_mix := ShaderMaterial.new()
	m_mix.shader = preload("res://src/game/shaders/particula.gdshader")
	m_mix.set_shader_parameter("ruido", ruido)
	var m_add := ShaderMaterial.new()
	m_add.shader = preload("res://src/game/shaders/chispa.gdshader")
	_mix = Lote.new(int(cap * 0.6), quad)
	_add = Lote.new(int(cap * 0.4), quad)
	for pair: Array in [[_mix, m_mix], [_add, m_add]]:
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = (pair[0] as Lote).mm
		mmi.material_override = pair[1]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.custom_aabb = AABB(Vector3(-50, -20, -50), Vector3(1100, 200, 1100))
		add_child(mmi)
	batalla = EfectosBatalla.new() # --- proceso/124 ---
	batalla.name = "Batalla"
	add_child(batalla)
	batalla.setup(v)


func _contar(k: String) -> void:
	cuenta[k] = int(cuenta.get(k, 0)) + 1


func _tope(lote: Lote) -> int:
	var total := int(calidad().get("max_particulas", 600))
	return int(total * (0.6 if lote == _mix else 0.4))


# ---------------------------------------------------------------- partículas


## Chispas y polvo de un golpe en `pos` con el material dado (golpe.materiales); `dir`: de dónde vino.
func golpe(pos: Vector3, material: String, dir := Vector3.ZERO, fuerza := 1.0) -> void:
	var m: Dictionary = (cfg().get("golpe", {}).get("materiales", {}) as Dictionary).get(material, {})
	if m.is_empty():
		return
	var q := calidad()
	var vel := float(m.get("vel", 2.0))
	var vida := float(m.get("vida", 0.25))
	var tam := float(m.get("tam", 0.08))
	var cc := col(m.get("chispa", "#ffffff"))
	for i in int(q.get("chispas", 3)) + (1 if fuerza > 1.0 else 0):
		var v := Vector3(randf_range(-1, 1), randf_range(0.4, 1.3), randf_range(-1, 1)).normalized() * vel * randf_range(0.6, 1.2)
		v -= dir * vel * 0.4
		_add.add(pos, v, vida * randf_range(0.7, 1.2), tam * 1.2, tam * 0.4, 7.0, cc, _tope(_add))
	var pc := col(m.get("polvo", "#a08a6a"), 0.75)
	for i in int(q.get("polvo", 1)):
		var p := pos + Vector3(randf_range(-0.1, 0.1), -0.15, randf_range(-0.1, 0.1))
		_mix.add(p, Vector3(randf_range(-0.3, 0.3), 0.35, randf_range(-0.3, 0.3)), 0.55 * fuerza, 0.12, 0.45 * fuerza, -0.2, pc, _tope(_mix))
	_contar("golpe")


## --- proceso/113 --- Sangre, opcional y apagada de fábrica (Opciones → «Sangre»; data/vista_combate.json →
## jugo.sangre): dos gotas oscuras y chicas que caen enseguida. Nada de charcos ni salpicaduras.
func sangre(pos: Vector3, dir := Vector3.ZERO) -> void:
	if not Opciones.sangre:
		return
	var d: Dictionary = cfg().get("jugo", {}).get("sangre", {})
	var c := col(d.get("color", "#5e1c17"), float(d.get("alfa", 0.85)))
	var vel := float(d.get("vel", 1.3))
	var tam := float(d.get("tam", 0.06))
	for i in int(d.get("gotas", 2)):
		var v := Vector3(randf_range(-0.6, 0.6), randf_range(0.3, 0.9), randf_range(-0.6, 0.6)).normalized() * vel * randf_range(0.6, 1.1) + dir * vel * 0.5
		_mix.add(pos, v, float(d.get("vida", 0.45)) * randf_range(0.8, 1.2), tam, tam * 0.7, float(d.get("gravedad", 9.0)), c, _tope(_mix))
	_contar("sangre")


## Nubes de polvo (edificios golpeados, el asedio que cae, una baja).
func polvo(pos: Vector3, color: Color, nubes: int, tam: float, radio := 0.0) -> void:
	for i in nubes:
		var a := randf() * TAU
		var r := radio * sqrt(randf())
		var p := pos + Vector3(cos(a) * r, 0.0, sin(a) * r)
		_mix.add(p, Vector3(cos(a) * 0.4, 0.4 + randf() * 0.3, sin(a) * 0.4), 0.9 + randf() * 0.5, tam * 0.4, tam * (1.2 + randf() * 0.5), -0.15, color, _tope(_mix))


## La nube del arma de fuego y el fogonazo en la boca. `canon`: la pieza de asedio (nube más grande).
func humo(pos: Vector3, dir: Vector3, canon := false) -> void:
	var pr: Dictionary = cfg().get("proyectiles", {})
	if batalla != null: # --- proceso/124 --- el humo blanco que se queda y se va con el viento (también en la calidad baja)
		batalla.polvora(pos, dir, canon)
	if not calidad().get("humo", true):
		return
	var h: Dictionary = pr.get("humo", {})
	var hc := col(h.get("color", "#d8d2c4"), 0.8)
	for i in int(h.get("nubes", 4)):
		var v := dir * randf_range(0.6, 1.6) + Vector3(randf_range(-0.2, 0.2), float(h.get("sube", 0.5)), randf_range(-0.2, 0.2))
		_mix.add(pos + dir * 0.15 * i, v, float(h.get("vida", 1.1)) * randf_range(0.8, 1.3), float(h.get("tam", 0.35)) * 0.5, float(h.get("tam", 0.35)) * 2.2, -0.25, hc, _tope(_mix))
	var f: Dictionary = pr.get("fogonazo", {})
	if not Opciones.destellos: # --- proceso/113 --- sin el fogonazo (fotosensibilidad); el humo queda
		_contar("humo")
		return
	_add.add(pos + dir * 0.1, dir * 0.5, float(f.get("vida", 0.08)), float(f.get("tam", 0.22)), float(f.get("tam", 0.22)) * 1.5, 0.0, col(f.get("color", "#ffcf7a")), _tope(_add))
	_contar("humo")


# ---------------------------------------------------------------- tiros


## Clase de tiro de un atacante: por su arma (gente animada), su nombre, si es edificio o de asedio.
static func clase_tiro(a: SimEntity, arma: String) -> String:
	var pr: Dictionary = cfg().get("proyectiles", {})
	if a == null:
		return str(pr.get("defecto", "piedra"))
	if a.is_building():
		return str(pr.get("edificio", "flecha"))
	if a.fn == "asedio":
		return str(pr.get("asedio", "asedio"))
	var por_arma: Dictionary = pr.get("arma_proyectil", {})
	if por_arma.has(arma):
		return str(por_arma[arma])
	var por_tipo: Dictionary = pr.get("tipo_proyectil", {})
	for k: String in por_tipo:
		if a.type.contains(k):
			return str(por_tipo[k])
	return str(pr.get("defecto", "piedra"))


## Material de un golpe cuerpo a cuerpo: el del edificio que recibe, o el del arma del que pega.
static func material_golpe(a: SimEntity, arma: String, b: SimEntity) -> String:
	var g: Dictionary = cfg().get("golpe", {})
	if b != null and b.is_building():
		var em: Dictionary = g.get("edificio_material", {})
		var cost: Variant = b.def.get("costo", {})
		var piedra := cost is Dictionary and int((cost as Dictionary).get("piedra", 0)) > 0
		return str(em.get("con_piedra" if piedra else "sin_piedra", "madera"))
	var am: Dictionary = g.get("arma_material", {})
	return str(am.get(arma, g.get("material_defecto", "cuerpo")))


func _malla_tiro(clase: String, d: Dictionary) -> Node3D:
	var root := Node3D.new()
	var largo := float(d.get("largo", 0.4))
	var grueso := float(d.get("grosor", 0.04))
	var forma := str(d.get("forma", "esfera"))
	var body := MeshInstance3D.new()
	if forma == "esfera":
		body.mesh = Meshes.sphere(grueso * 0.5, 6)
	elif forma == "bolas": # --- proceso/124 --- las boleadoras: tres bolas que giran alrededor del centro
		var giro := Node3D.new()
		giro.name = "Giro"
		var abre := float(d.get("abre", 0.2))
		for k in 3:
			var bo := MeshInstance3D.new()
			bo.mesh = Meshes.sphere(grueso * 0.5, 6)
			bo.material_override = Meshes.mat(col(d.get("color", "#5d4a36")))
			bo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var a := TAU * float(k) / 3.0
			bo.position = Vector3(cos(a) * abre, 0.0, sin(a) * abre)
			giro.add_child(bo)
		root.add_child(giro)
		root.set_meta("giro", giro)
		root.set_meta("giro_vps", float(d.get("giro", 3.0)))
		body.mesh = Meshes.sphere(grueso * 0.25, 4) # el nudo del medio
	else:
		body.mesh = Meshes.box(grueso, grueso, largo)
		var punta := MeshInstance3D.new()
		punta.mesh = Meshes.box(grueso * 1.6, grueso * 1.6, largo * 0.14)
		punta.material_override = Meshes.mat(col(d.get("punta", "#3c3a36")))
		punta.position = Vector3(0, 0, -largo * 0.5)
		punta.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(punta)
		if forma == "flecha": # las plumas: una cruz chica y clara atrás
			var pluma := MeshInstance3D.new()
			pluma.mesh = Meshes.box(grueso * 2.2, grueso * 0.4, largo * 0.16)
			pluma.material_override = Meshes.mat(Color("e6dccb"))
			pluma.position = Vector3(0, 0, largo * 0.4)
			pluma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(pluma)
	body.material_override = Meshes.mat(col(d.get("color", "#6f6a60")))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(body)
	var est := float(d.get("estela", 0.0))
	if est > 0.0:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(Palette.UI_TEXT if forma != "esfera" else Palette.DIRT.lerp(Color.WHITE, 0.3), float(d.get("estela_alfa", 0.3)))
		if EfectosBatalla.activo() and forma in ["flecha", "jabalina"]: # --- proceso/124 --- la estela clara
			m.albedo_color = col(EfectosBatalla.cfg().get("estelas", {}).get("color", "#f4eee0"), float(d.get("estela_alfa", 0.3)))
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var t := MeshInstance3D.new()
		var tg := maxf(0.018, grueso * 0.5)
		t.mesh = Meshes.box(tg, tg, est)
		t.material_override = m
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.position = Vector3(0, 0, est * 0.5 + largo * 0.5)
		root.add_child(t)
		root.set_meta("estela", t) # --- proceso/124 --- engorda con la distancia a la cámara
	root.set_meta("clase", clase)
	return root


func _sacar(clase: String, d: Dictionary) -> Node3D:
	var libres: Array = _libres.get_or_add(clase, [])
	if not libres.is_empty():
		var n: Node3D = libres.pop_back()
		n.visible = true
		return n
	var nuevo := _malla_tiro(clase, d)
	add_child(nuevo)
	return nuevo


func _sombra() -> MeshInstance3D:
	if not _sombras.is_empty():
		var s: MeshInstance3D = _sombras.pop_back()
		s.visible = true
		return s
	var sd: Dictionary = cfg().get("proyectiles", {}).get("sombra", {})
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2.ONE
	mi.mesh = pm
	var m := Meshes.ring_material(col(sd.get("color", "#1c1a16"), float(sd.get("alfa", 0.4))))
	m.set_shader_parameter("shape", 0)
	m.set_shader_parameter("size", Vector2.ONE)
	m.set_shader_parameter("thickness", 0.5)
	m.set_shader_parameter("fill", 1.0)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## Tiro de `clase` de `from` a `to`. `dur` y `arco` negativos: los de la clase (por la distancia).
## `sonar`: al llegar, la vista avisa al sonido (el asedio de área suena con su suceso "area").
## `id` y `cuerpo`: el blanco, que se aclara cuando el tiro llega (no cuando sale).
## --- proceso/124 --- `esquirlas`: el material del edificio que recibe ("piedra" o "madera"): al llegar,
## esquirlas o astillas (el asedio contra un edificio).
func tiro(clase: String, from: Vector3, to: Vector3, dur := -1.0, arco := -1.0, sonar := true, id := -1, cuerpo: Node3D = null, esquirlas := "") -> void:
	var pr: Dictionary = cfg().get("proyectiles", {})
	var d: Dictionary = (pr.get("clases", {}) as Dictionary).get(clase, {})
	if d.is_empty():
		return
	var tope := int((pr.get("max_vivos", {}) as Dictionary).get(Opciones.efectos_calidad, 120))
	if _tiros.size() >= tope:
		return
	var dist := from.distance_to(to)
	if dur <= 0.0:
		dur = clampf(dist / maxf(1.0, float(d.get("vel", 15.0))), 0.08, 1.6)
	if arco < 0.0:
		arco = dist * float(d.get("arco", 0.15))
	var node := _sacar(clase, d)
	node.position = from
	var f := {"node": node, "clase": clase, "from": from, "to": to, "t": 0.0, "dur": dur, "arc": arco, "sonar": sonar, "imp": str(d.get("impacto", "piedra")), "id": id, "cuerpo": cuerpo, "pesado": bool(d.get("pesado", clase == "asedio")), "esq": esquirlas}
	if d.get("humo", false):
		var dir := (to - from)
		dir.y = 0.0
		humo(from, dir.normalized() if dir.length_squared() > 0.0001 else Vector3.FORWARD, bool(d.get("pesado", false)))
	if d.get("sombra", false) and calidad().get("sombras", true):
		var s := _sombra()
		var st := float((pr.get("sombra", {}) as Dictionary).get("tam", 0.5))
		s.scale = Vector3.ONE * st
		s.position = Vector3(from.x, WorldView.height_at(from.x, from.z) + 0.05, from.z)
		f["sombra"] = s
	_tiros.append(f)
	_contar("tiro_" + clase)


func _paso_tiros(dt: float) -> void:
	var keep: Array[Dictionary] = []
	# --- proceso/124 --- las estelas engordan con la distancia a la cámara (batalla.estelas)
	var est: Dictionary = EfectosBatalla.cfg().get("estelas", {})
	var lejos := EfectosBatalla.activo() and _cam_pos != Vector3.INF
	var ref := maxf(1.0, float(est.get("lejos_ref_m", 26.0)))
	var tope := maxf(1.0, float(est.get("lejos_max", 2.5)))
	for f in _tiros:
		f["t"] = float(f["t"]) + dt
		var k := clampf(float(f["t"]) / float(f["dur"]), 0.0, 1.0)
		var node: Node3D = f["node"]
		var from: Vector3 = f["from"]
		var to: Vector3 = f["to"]
		var p := from.lerp(to, k)
		p.y += sin(k * PI) * float(f["arc"])
		var dir := p - node.position
		if dir.length_squared() > 0.000001 and absf(dir.normalized().y) < 0.995:
			node.look_at_from_position(node.position, p, Vector3.UP)
		node.position = p
		if lejos and node.has_meta("estela"):
			var g := clampf(p.distance_to(_cam_pos) / ref, 1.0, tope)
			(node.get_meta("estela") as Node3D).scale = Vector3(g, g, 1.0)
		if node.has_meta("giro"):
			(node.get_meta("giro") as Node3D).rotation.y = float(f["t"]) * TAU * float(node.get_meta("giro_vps", 3.0))
		if f.has("sombra"):
			var s: MeshInstance3D = f["sombra"]
			s.position = Vector3(p.x, WorldView.height_at(p.x, p.z) + 0.05, p.z)
			# Más chica y más oscura cuanto más cerca del suelo.
			var alto := clampf((p.y - s.position.y) / maxf(0.5, float(f["arc"])), 0.0, 1.0)
			s.scale = Vector3.ONE * lerpf(0.35, 0.9, alto)
		if k < 1.0:
			keep.append(f)
			continue
		_llego(f)
	_tiros = keep


func _llego(f: Dictionary) -> void:
	var node: Node3D = f["node"]
	node.visible = false
	(_libres.get_or_add(str(f["clase"]), []) as Array).append(node)
	if f.has("sombra"):
		(f["sombra"] as MeshInstance3D).visible = false
		_sombras.append(f["sombra"])
	var to: Vector3 = f["to"]
	if str(f["esq"]) != "" and batalla != null: # --- proceso/124 --- esquirlas o astillas del edificio
		batalla.esquirlas(to, str(f["esq"]), (to - (f["from"] as Vector3)).normalized())
	if bool(f["pesado"]):
		if f["sonar"] and view != null: # --- proceso/113 --- el asedio que pega cerca hace temblar la cámara
			view.sacudida.emit(to, "asedio")
		var aa: Dictionary = cfg().get("asedio_area", {})
		polvo(to, col(cfg().get("golpe", {}).get("materiales", {}).get("piedra", {}).get("polvo", "#8f8678"), 0.8), int(aa.get("polvo_nubes", 7)) * (1 if calidad().get("sombras", true) else 0) + 2, float(aa.get("polvo_tam", 0.55)), 0.6)
	else:
		golpe(to, str(f["imp"]), Vector3.ZERO, 0.6)
	if f["sonar"] and view != null:
		view.sonido_combate.emit("impacto", str(f["clase"]), to)
	if int(f["id"]) >= 0 and f["cuerpo"] != null and is_instance_valid(f["cuerpo"]):
		destellar(int(f["id"]), f["cuerpo"])
		if not bool(f["pesado"]):
			sangre(to) # --- proceso/113 --- (opcional, apagada de fábrica)


## Cuántos tiros hay en el aire (las pruebas lo leen).
func tiros_vivos() -> int:
	return _tiros.size()


func particulas_vivas() -> int:
	return _mix.n + _add.n


# ---------------------------------------------------------------- destello, baja y foco


## El que recibe el golpe se aclara un instante (silueta.gdshader: «instance uniform golpe»).
func destellar(id: int, body: Node3D) -> void:
	var q := calidad()
	if not q.get("destello", true) or not Opciones.destellos or body == null or not is_instance_valid(body): # --- proceso/113 ---
		return
	if not _flash.has(id) and _flash.size() >= int(q.get("max_destellos", 40)):
		return
	var geos: Array = []
	WorldView._each_geo(body, func(g: GeometryInstance3D) -> void: geos.append(g))
	_flash[id] = {"geos": geos, "t": 0.0}
	_contar("destello")


func _paso_destellos(dt: float) -> void:
	if _flash.is_empty():
		return
	var d: Dictionary = cfg().get("golpe", {}).get("destello", {})
	var dur := float(d.get("dur_s", 0.16))
	var fuerza := float(d.get("fuerza", 0.55))
	for id: int in _flash.keys():
		var f: Dictionary = _flash[id]
		f["t"] = float(f["t"]) + dt
		var k := clampf(1.0 - float(f["t"]) / dur, 0.0, 1.0)
		for g: GeometryInstance3D in f["geos"]:
			if is_instance_valid(g):
				g.set_instance_shader_parameter("golpe", fuerza * k * k)
		if k <= 0.0:
			_flash.erase(id)


## Aviso de baja: polvo en los pies y, si la tiró o la perdió el jugador, un aro que se abre.
## --- proceso/124 --- `grande`: montado o elefante (más polvo y más tarde, cuando toca el suelo).
func baja(pos: Vector3, propia: bool, del_jugador: bool, grande := false) -> void:
	var m: Dictionary = cfg().get("muerte", {})
	polvo(pos + Vector3(0, 0.1, 0), col(m.get("polvo", "#8f7b61"), 0.7), int(calidad().get("muerte_polvo", 2)), 0.5, 0.25)
	if batalla != null:
		batalla.caida(pos + Vector3(0, 0.08, 0), grande)
	if not del_jugador or view == null:
		return
	var tam := float(m.get("aro_tam", 1.1))
	var mi := view._ring(0, Vector2(tam, tam))
	mi.visible = true
	# --- proceso/101 --- el aspecto en data/interfaz.json → indicadores.baja
	var ib: Dictionary = Indicadores.sec("baja")
	var c := col(ib.get("propia" if propia else "enemiga", m.get("propia" if propia else "enemiga", "#e8c063")), Indicadores.alfa(float(ib.get("alfa", 0.9))))
	var mat: ShaderMaterial = mi.material_override
	mat.set_shader_parameter("color", c)
	mat.set_shader_parameter("thickness", Indicadores.ancho(float(ib.get("grosor", 0.08))))
	mi.position = Vector3(pos.x, WorldView.height_at(pos.x, pos.z) + 0.06, pos.z)
	add_child(mi)
	_aros.append({"node": mi, "mat": mat, "c": c, "t": 0.0, "dur": float(m.get("aro_dur_s", 0.55)), "crece": float(m.get("aro_crece", 1.2))})
	_contar("baja")


func _paso_aros(dt: float) -> void:
	var keep: Array[Dictionary] = []
	for a in _aros:
		a["t"] = float(a["t"]) + dt
		var k := clampf(float(a["t"]) / float(a["dur"]), 0.0, 1.0)
		(a["node"] as Node3D).scale = Vector3.ONE * (1.0 + k * float(a["crece"]))
		var c: Color = a["c"]
		(a["mat"] as ShaderMaterial).set_shader_parameter("color", Color(c, c.a * (1.0 - k)))
		if k >= 1.0:
			(a["node"] as Node3D).queue_free()
		else:
			keep.append(a)
	_aros = keep


## El blanco de lo que tenés elegido: un aro rojo que late sobre cada blanco (a lo sumo foco.max).
func focos(blancos: Array) -> void:
	var fd: Dictionary = cfg().get("legibilidad", {}).get("foco", {})
	var n := mini(blancos.size(), int(fd.get("max", 6)))
	# --- proceso/101 --- fino, de pincel y con un pulso corto (data/interfaz.json → indicadores.foco)
	var fi: Dictionary = Indicadores.sec("foco")
	while _focos.size() < n:
		var mi := view._ring(0, Vector2.ONE)
		add_child(mi)
		_focos.append(mi)
	var c := col(fi.get("color", fd.get("color", "#ff5a3c")))
	var s := 0.5 + 0.5 * sin(_t * TAU / maxf(0.1, float(fd.get("pulso_s", 0.8))))
	var a0 := float(fi.get("alfa", 0.55))
	var pa := float(fi.get("pulso_alfa", 0.4))
	var pt := float(fi.get("pulso_tam", 0.06))
	var grosor := Indicadores.ancho(float(fi.get("grosor", 0.07)))
	for i in _focos.size():
		var mi := _focos[i]
		mi.visible = i < n
		if i >= n:
			continue
		var b: Array = blancos[i] # [posición, radio]
		var p: Vector3 = b[0]
		var r: float = b[1]
		mi.position = Vector3(p.x, p.y + 0.05, p.z)
		mi.scale = Vector3.ONE * r * (1.0 + pt * s)
		var fm := mi.material_override as ShaderMaterial
		fm.set_shader_parameter("size", Vector2(r, r))
		fm.set_shader_parameter("thickness", grosor)
		fm.set_shader_parameter("color", Color(c, Indicadores.alfa(a0 + pa * (s - 0.5))))


func paso(delta: float, cam: Camera3D) -> void:
	_t += delta
	var b := cam.global_transform.basis if cam != null else Basis.IDENTITY
	_cam_pos = cam.global_position if cam != null else Vector3.INF
	if batalla != null:
		batalla.paso(delta, cam) # --- proceso/124 ---
	_mix.paso(delta, b, true)
	_add.paso(delta, b, false)
	_paso_tiros(delta)
	_paso_destellos(delta)
	_paso_aros(delta)

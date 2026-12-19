class_name EfectosBatalla
extends Node3D
## --- proceso/124 --- Efectos de batalla que se leen desde la cámara del juego (docs/analisis/brecha-aaa.md, 6):
## humo blanco de la pólvora que se queda y se va con el viento, polvo de la carga, del choque, del galope
## y del elefante, esquirlas de piedra y astillas de madera cuando pega el asedio, polvo cuando cae un
## cuerpo y salpicaduras en los vados. La columna de humo del edificio que arde la arma `columna` (la
## usa EstadoEdificio.danio, proceso/114).
##
## Solo la vista: lee la simulación y no la toca; el hash no cambia.
##
## Rendimiento: una reserva FIJA de GPUParticles3D de una sola tanda por clase (como las reservas de
## proceso/72), armada al empezar; cada efecto toma el emisor siguiente de su clase (el más viejo, si
## están todos ocupados) y lo vuelve a disparar. Nada se crea ni se borra en la pelea. Los tamaños de
## las reservas, cuántas partículas sale de cada tanda y cuántos rastros por paso, por calidad
## (data/vista_combate.json → batalla.calidad). Atlas propio: tools/vfx/atlas_batalla.py.

## Lo pisa `--efectos_batalla=0` (las tiras de «antes»).
static var forzar_apagado := false

var view: WorldView
var _reservas := {} # clase -> {"ps": Array[GPUParticles3D], "i": int, "pm": Array[ParticleProcessMaterial]}
var _pendientes: Array[Dictionary] = [] # efectos con retraso (el polvo del cuerpo que cae)
var _rastro_t := 0.0
var _rastro_pos := {} # id -> Vector2i de la última muestra
var _rastro_ini := 0
## Cuántos de cada clase salieron (las pruebas lo leen).
var cuenta := {}

static var _mats := {} # "mezcla" / "suave" -> StandardMaterial3D


static func cfg() -> Dictionary:
	return EfectosCombate.cfg().get("batalla", {})


static func activo() -> bool:
	return not forzar_apagado and bool(cfg().get("activo", true))


## La calidad de estos efectos: «baja» si lo es la de los efectos de combate (Opciones → Pantalla) o
## el preset de efectos gráficos (Opciones → Gráficos → «Bajos»); si no, «alta».
static func nivel() -> String:
	if Opciones.efectos_calidad == "baja" or Graficos.efectos == "bajos":
		return "baja"
	return "alta"


static func calidad() -> Dictionary:
	var c: Dictionary = cfg().get("calidad", {})
	return c.get(nivel(), c.get("alta", {}))


static func viento() -> Vector3:
	var v: Dictionary = cfg().get("viento", {})
	return Vector3(float(v.get("x", 0.3)), 0.0, float(v.get("z", 0.15)))


## Material de las partículas del atlas (4 × 4 cuadros, gris con alfa: el color lo pone la partícula).
static func material(suave: bool) -> StandardMaterial3D:
	var k := "suave" if suave else "mezcla"
	if _mats.has(k):
		return _mats[k]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.particles_anim_h_frames = 4
	m.particles_anim_v_frames = 4
	m.particles_anim_loop = false
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var ruta := str(cfg().get("atlas", "res://assets/vfx/atlas_batalla.png"))
	if ResourceLoader.exists(ruta):
		m.albedo_texture = load(ruta)
	if suave: # el humo y el polvo no cortan el suelo con un borde duro
		m.proximity_fade_enabled = true
		m.proximity_fade_distance = float(cfg().get("suave_m", 0.6))
	_mats[k] = m
	return m


## El material de proceso de una clase (los datos de batalla.clases), sin el lugar.
static func proceso(c: Dictionary) -> ParticleProcessMaterial:
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	pm.spread = float(c.get("abre_grados", 30))
	pm.initial_velocity_min = float(c.get("vel_min", 0.5))
	pm.initial_velocity_max = float(c.get("vel_max", 1.0))
	var w := viento() * float(c.get("viento", 0.0))
	pm.gravity = Vector3(w.x, -float(c.get("gravedad", 0.0)) + float(c.get("sube", 0.0)), w.z)
	pm.damping_min = float(c.get("freno", 0.0)) * 0.8
	pm.damping_max = float(c.get("freno", 0.0)) * 1.2
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = maxf(0.01, float(c.get("radio", 0.15)))
	pm.scale_min = float(c.get("tam_min", 0.5))
	pm.scale_max = float(c.get("tam_max", 1.0))
	var crece := Curve.new()
	crece.add_point(Vector2(0, float(c.get("tam_inicio", 0.5))))
	crece.add_point(Vector2(1, float(c.get("tam_fin", 1.5))))
	var ct := CurveTexture.new()
	ct.curve = crece
	pm.scale_curve = ct
	var g := Gradient.new()
	var cols: Array = c.get("colores", ["#ffffffc0", "#ffffff00"])
	g.set_color(0, Color(str(cols[0])))
	g.set_color(1, Color(str(cols[cols.size() - 1])))
	for i in range(1, cols.size() - 1):
		g.add_point(float(i) / float(cols.size() - 1), Color(str(cols[i])))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	var giro := float(c.get("giro", 0.0))
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -giro
	pm.angular_velocity_max = giro
	# El cuadro del atlas: anim_offset elige uno de los cuadros [a, b] (de 0 a 15) y se queda.
	var cu: Array = c.get("cuadros", [0, 3])
	pm.anim_speed_min = 0.0
	pm.anim_speed_max = 0.0
	pm.anim_offset_min = (float(cu[0]) + 0.02) / 16.0
	pm.anim_offset_max = (float(cu[cu.size() - 1]) + 0.98) / 16.0
	return pm


## Un emisor de una clase: una tanda (one_shot) que se vuelve a disparar desde la reserva.
static func emisor(c: Dictionary, una_vez := true) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = maxi(1, int(c.get("cantidad", 8)))
	p.lifetime = float(c.get("vida_s", 1.0))
	p.one_shot = una_vez
	p.explosiveness = float(c.get("explosividad", 0.9)) if una_vez else 0.0
	p.randomness = 0.4
	p.local_coords = false
	p.emitting = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.process_material = proceso(c)
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = material(bool(c.get("suave", false)) and bool(calidad().get("suave", true)))
	p.draw_pass_1 = q
	var alto := float(c.get("alto_caja", 4.0))
	var ancho := float(c.get("ancho_caja", 3.0))
	p.visibility_aabb = AABB(Vector3(-ancho, -1.0, -ancho), Vector3(ancho * 2.0, alto + 1.0, ancho * 2.0))
	return p


func setup(v: WorldView) -> void:
	view = v
	# Las reservas con el tamaño de la calidad alta: la baja usa las primeras.
	var res: Dictionary = (cfg().get("calidad", {}).get("alta", {}) as Dictionary).get("reservas", {})
	var clases: Dictionary = cfg().get("clases", {})
	for k: String in res:
		if not clases.has(k):
			continue
		var ps: Array[GPUParticles3D] = []
		for i in int(res[k]):
			var p := emisor(clases[k])
			p.name = "%s_%d" % [k, i]
			add_child(p)
			ps.append(p)
		_reservas[k] = {"ps": ps, "i": 0}


func _contar(k: String) -> void:
	cuenta[k] = int(cuenta.get(k, 0)) + 1


## Dispara una tanda de `clase` en `pos`. `dir`: hacia dónde sale (la pólvora sale con el tiro; vacío,
## hacia arriba). `escala`: multiplica el tamaño (el cañón, el elefante). Devuelve si salió.
func emitir(clase: String, pos: Vector3, dir := Vector3.ZERO, escala := 1.0) -> bool:
	if not activo():
		return false
	var r: Dictionary = _reservas.get(clase, {})
	if r.is_empty():
		return false
	var q := calidad()
	var n := mini((r["ps"] as Array).size(), int((q.get("reservas", {}) as Dictionary).get(clase, 0)))
	if n <= 0:
		return false
	var i := int(r["i"]) % n
	r["i"] = i + 1
	var p: GPUParticles3D = r["ps"][i]
	var c: Dictionary = cfg().get("clases", {}).get(clase, {})
	var pm := p.process_material as ParticleProcessMaterial
	if dir.length_squared() > 0.0001:
		pm.direction = (dir.normalized() + Vector3.UP * float(c.get("dir_sube", 0.2))).normalized()
	else:
		pm.direction = Vector3.UP
	pm.scale_min = float(c.get("tam_min", 0.5)) * escala
	pm.scale_max = float(c.get("tam_max", 1.0)) * escala
	p.amount_ratio = clampf(float(q.get("cantidad", 1.0)), 0.05, 1.0)
	p.position = pos
	p.restart()
	p.emitting = true
	_contar(clase)
	return true


## Emisores de una clase ocupados ahora (las pruebas lo leen).
func vivos(clase: String) -> int:
	var r: Dictionary = _reservas.get(clase, {})
	var k := 0
	for p: GPUParticles3D in r.get("ps", []):
		if p.emitting:
			k += 1
	return k


## Cuántos emisores hay en todas las reservas (no crece: las pruebas lo leen).
func emisores() -> int:
	return get_child_count()


# ---------------------------------------------------------------- sucesos


## El humo blanco de la pólvora en la boca del arma: se queda y se va con el viento.
func polvora(pos: Vector3, dir: Vector3, canon := false) -> void:
	emitir("polvora", pos + dir * 0.2, dir, float(cfg().get("canon_escala", 1.8)) if canon else 1.0)


## Polvo de la carga que llega (o del lancero que la frena) y del pisotón del elefante.
func carga(pos: Vector3, tipo: String) -> void:
	emitir("pisoton" if tipo == "pisoton" else "polvo_carga", pos)


## Polvo a los pies en el choque cuerpo a cuerpo (no en cada golpe: choque_prob).
func choque(pos: Vector3) -> void:
	if randf() < float(calidad().get("choque_prob", 0.3)):
		emitir("polvo_choque", pos)


## Esquirlas de piedra o astillas de madera donde pega el asedio (o el ariete).
func esquirlas(pos: Vector3, material_edificio: String, dir := Vector3.ZERO) -> void:
	if emitir("esquirlas_piedra" if material_edificio == "piedra" else "astillas_madera", pos, -dir):
		var k := float(cfg().get("esquirlas_polvo", 0.0)) # y la nube del golpe, que se lee de lejos
		if k > 0.0:
			emitir("polvo_carga", pos, Vector3.ZERO, k)


## Polvo cuando el cuerpo toca el suelo (un momento después de la baja: caida_retraso_s).
func caida(pos: Vector3, grande := false) -> void:
	if not activo():
		return
	_pendientes.append({"t": float(cfg().get("caida_retraso_s", 0.35)) * (1.6 if grande else 1.0), "clase": "polvo_caida", "pos": pos, "escala": float(cfg().get("caida_grande", 1.8)) if grande else 1.0})


# ---------------------------------------------------------------- rastros (galope, elefante, vado)


## Cada rastros.cada_s, los montados y elefantes que se mueven a la vista levantan polvo y quien cruza
## agua baja salpica. A lo sumo calidad.rastros_max por muestra, rotando el comienzo para no
## favorecer siempre a los mismos. Lee la simulación como audio.gd → _animales (en el hilo principal).
func _rastros(delta: float, cam: Camera3D) -> void:
	_rastro_t -= delta
	if _rastro_t > 0.0 or view == null or view.sim == null or cam == null:
		return
	var rc: Dictionary = cfg().get("rastros", {})
	_rastro_t = float(rc.get("cada_s", 0.2))
	var tope := int(calidad().get("rastros_max", 8))
	if tope <= 0:
		return
	var sim := view.sim
	var umbral := float(rc.get("umbral_mov", 40))
	var lejos := float(rc.get("lejos_m", 70))
	var cam_p := cam.global_position
	var act := sim.actives
	var n := act.size()
	if n == 0:
		return
	var vistos := {}
	var hechos := 0
	_rastro_ini = (_rastro_ini + 7) % n
	for j in n:
		var ia := (_rastro_ini + j) % n
		if ia >= act.size(): # --- proceso/130 --- con la simulación en hilo la lista puede achicarse en el medio
			continue
		var e: SimEntity = act[ia]
		if e.cat != SimEntity.Cat.UNIT or not e.alive or e.inside >= 0:
			continue
		var ahora := Vector2i(e.x, e.y)
		var antes: Variant = _rastro_pos.get(e.id)
		vistos[e.id] = ahora
		if antes == null or hechos >= tope:
			continue
		if (antes as Vector2i).distance_to(ahora) <= umbral:
			continue
		var tx := e.x / 1000
		var ty := e.y / 1000
		var agua := sim.map.is_water(tx, ty)
		var elef: bool = e.def.get("elefante", false)
		var mont: bool = e.def.get("montado", false)
		if not (agua or elef or mont):
			continue
		if view.fog_on and e.owner != view.local and sim.fog.state(view.local, tx, ty) != 2:
			continue
		var p := WorldView.to_world(e.x, e.y)
		if p.distance_to(cam_p) > lejos or not cam.is_position_in_frustum(p):
			continue
		var dir := Vector3(float(e.x - (antes as Vector2i).x), 0.0, float(e.y - (antes as Vector2i).y)).normalized()
		var grande := 1.6 if elef else (1.25 if mont else 1.0)
		if agua:
			if randf() < float(rc.get("agua_prob", 0.7)):
				emitir("salpicadura", Vector3(p.x, WorldView.height_at(p.x, p.z) + 0.05, p.z), -dir * 0.3, grande)
				hechos += 1
		elif elef:
			if randf() < float(rc.get("elefante_prob", 0.9)):
				emitir("polvo_elefante", p - dir * 0.6 + Vector3(0, 0.05, 0), -dir)
				hechos += 1
		elif randf() < float(rc.get("galope_prob", 0.6)):
			emitir("polvo_galope", p - dir * 0.45 + Vector3(0, 0.05, 0), -dir)
			hechos += 1
	_rastro_pos = vistos


func paso(delta: float, cam: Camera3D) -> void:
	if not activo():
		return
	if not _pendientes.is_empty():
		var quedan: Array[Dictionary] = []
		for f in _pendientes:
			f["t"] = float(f["t"]) - delta
			if float(f["t"]) <= 0.0:
				emitir(str(f["clase"]), f["pos"], Vector3.ZERO, float(f["escala"]))
			else:
				quedan.append(f)
		_pendientes = quedan
	_rastros(delta, cam)


# ---------------------------------------------------------------- columna de humo


## La columna de humo del edificio que arde: alta, gris y que se tuerce con el viento, para que se vea
## desde lejos (batalla.columna). La usa EstadoEdificio.danio en el nivel con fuego; el tope y la
## distancia los decide EstadoEdificio.lod con columna_max y columna_lejos_m de la calidad.
static func columna(en: Vector3, lado: float) -> GPUParticles3D:
	var c: Dictionary = cfg().get("columna", {})
	var p := emisor(c, false)
	p.position = en
	p.preprocess = p.lifetime
	var pm := p.process_material as ParticleProcessMaterial
	pm.emission_sphere_radius = float(c.get("radio", 0.3)) * clampf(lado / 2.0, 1.0, 2.0)
	var k := clampf(lado / 3.0, 0.8, 1.5)
	pm.scale_min *= k
	pm.scale_max *= k
	p.emitting = false # la prende EstadoEdificio.lod
	p.name = "Columna"
	return p

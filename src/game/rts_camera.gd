class_name RtsCamera
extends Node3D
## Cámara del juego (docs/07, "Cámara"). Los valores están en data/interfaz.json → camara.
##
## Perspectiva como AoE4 (proceso/59): lente abierta y cerca, así lo lejano se ve más chico.
## `zoom` no es la distancia real sino la escala en el centro de la pantalla, medida como la
## distancia que daría la lente de referencia (la de 30° de antes): con el mismo `zoom`, el
## aldeano del centro mide lo mismo, y lo que escala con 40/zoom (barras, carteles, sonido,
## capturas con --cam) no cambia. La distancia real es `zoom * k_dist`.

const YAW_DEG := 45.0 # la cámara mira hacia +x+z (el rival queda "arriba"); data → camara.yaw_deg

static var _cfg := {}

var cam: Camera3D
var focus := Vector3(24, 0, 24)
var zoom := 28.0 # con la gente al 60 % (proceso/24, 4p) el aldeano mide unos 33 px a 1080p
var pitch_deg := 52.0 # las capturas de documentación pueden bajarlo (--cam=x,z,zoom,inclinación)
var _zoom_target := 28.0
var map_size := 128.0
var edge_pan := true
var _drag := false
var yaw_cine := NAN # --- trailer (proceso/75) --- giro de la cinemática (--cine); NAN: el de los datos
# --- proceso/126 --- cámara con peso (data/interfaz.json → camara.peso). `peso` lo prende main solo
# en las partidas de verdad: las capturas, las mediciones y el autotest (que apunta con el mouse
# cuadro a cuadro) siguen con la cámara seca de antes, salvo --camara-peso=1.
static var peso := false
var _vel := Vector3.ZERO # velocidad del paneo (casillas por segundo), con aceleración y frenado
var _ancla := Vector2(-1, -1) # zoom hacia el cursor: punto de la pantalla que se queda quieto…
var _ancla_suelo := Vector3.ZERO # …y el suelo que había debajo
var _vuelo := Vector3(NAN, 0, NAN) # salto suave (avisos): adonde va el foco
## Seguir algo (Controller → «Cámara: seguir lo elegido»): devuelve un Vector3, o null si ya no hay qué.
var seguir_a: Callable


## data/interfaz.json → camara (se lee una vez).
static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
		_cfg = (raw as Dictionary).get("camara", {}) if raw is Dictionary else {}
		if _cfg.is_empty():
			_cfg = {"_vacio": true}
	return _cfg


static func _f(key: String, def: float) -> float:
	return float(cfg().get(key, def))


## Distancia real por unidad de zoom: con la lente abierta, la cámara se acerca para que el
## centro de la pantalla conserve la escala de la lente de referencia.
static func k_dist() -> float:
	return tan(deg_to_rad(_f("fov_ref_deg", 30.0)) / 2.0) / tan(deg_to_rad(_f("fov_deg", 30.0)) / 2.0)


func _ready() -> void:
	cam = Camera3D.new()
	cam.fov = _f("fov_deg", 30.0)
	cam.near = _f("cerca", 1.0)
	cam.far = _f("lejos", 400.0)
	add_child(cam)
	pitch_deg = _f("pitch_deg", 54.0)
	zoom = _f("zoom_inicial", 28.0)
	_zoom_target = zoom
	_apply()


func forward_xz() -> Vector3:
	var yaw := deg_to_rad(_f("yaw_deg", YAW_DEG) if is_nan(yaw_cine) else yaw_cine)
	return Vector3(sin(yaw), 0, cos(yaw))


func right_xz() -> Vector3:
	var f := forward_xz()
	return Vector3(-f.z, 0, f.x)


func look_at_point(p: Vector3) -> void:
	focus = Vector3(p.x, 0, p.z)
	_vuelo = Vector3(NAN, 0, NAN)
	_vel = Vector3.ZERO
	_apply()


# --- proceso/126 --- cámara con peso
## Los números del peso (data/interfaz.json → camara.peso).
static func _p(key: String, def: float) -> float:
	return float((cfg().get("peso", {}) as Dictionary).get(key, def))


## Si se suaviza (Opciones → Cámara → «Suavizado»): con el suavizado apagado la cámara arranca,
## frena y salta en seco, como antes (mareo).
func suave() -> bool:
	return peso and Opciones.suavizado_camara


## Ir a un punto: con suavizado, un vuelo corto (data → peso.vuelo_s); sin él, en seco.
func ir_a(p: Vector3) -> void:
	if suave():
		_vuelo = Vector3(p.x, 0, p.z)
		_vel = Vector3.ZERO
	else:
		look_at_point(p)


## Zoom máximo: con la vista panorámica (Opciones), un poco más lejos.
func zoom_max() -> float:
	if peso and Opciones.vista_panoramica:
		return _p("panoramica_zoom_max", _f("zoom_max", 70.0))
	return _f("zoom_max", 70.0)


## Inclinación real: la de los datos (o la de --cam) más lo que se abre al alejar. Se para un poco
## (mira más desde arriba) entre peso.inclinacion_desde y el zoom máximo, así lo lejano no se aplasta.
func pitch_real() -> float:
	if not peso:
		return pitch_deg
	var desde := _p("inclinacion_desde", 30.0)
	var extra := _p("inclinacion_lejos_deg", 6.0)
	var hasta := _f("zoom_max", 70.0)
	if Opciones.vista_panoramica:
		extra = _p("panoramica_inclinacion_deg", extra)
		hasta = zoom_max()
	return pitch_deg + extra * smoothstep(desde, maxf(hasta, desde + 1.0), zoom)
# --- fin proceso/126 ---


func _apply() -> void:
	# El centro de la vista no sale más de margen_borde casillas del mapa: el paisaje de afuera
	# (BordeMapa, proceso/76) se ve en los costados, pero no se puede pasear por él.
	var mb := _f("margen_borde", 4.0)
	focus.x = clampf(focus.x, -mb, map_size + mb)
	focus.z = clampf(focus.z, -mb, map_size + mb)
	var pitch := deg_to_rad(pitch_real()) # --- proceso/126 --- se abre al alejar
	var dist := zoom * k_dist()
	var back := -forward_xz() * cos(pitch) * dist
	var fh := WorldView.height_at(focus.x, focus.z)
	cam.position = focus + Vector3(0, fh, 0) + back + Vector3(0, sin(pitch) * dist, 0)
	cam.look_at(focus + Vector3(0, fh, 0), Vector3.UP)


func _process(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_RIGHT):
		dir.x += 1
	if Input.is_physical_key_pressed(KEY_UP):
		dir.y += 1
	if Input.is_physical_key_pressed(KEY_DOWN):
		dir.y -= 1
	if edge_pan and DisplayServer.window_is_focused() and not _drag:
		var vp := get_viewport()
		var m := vp.get_mouse_position()
		var size := vp.get_visible_rect().size
		var edge := _f("borde_px", 6)
		if m.x >= 0 and m.y >= 0 and m.x <= size.x and m.y <= size.y:
			if m.x < edge:
				dir.x -= 1
			elif m.x > size.x - edge:
				dir.x += 1
			if m.y < edge:
				dir.y += 1
			elif m.y > size.y - edge:
				dir.y -= 1
	var quiere := Vector3.ZERO
	if dir != Vector2.ZERO:
		dir = dir.normalized()
		quiere = (right_xz() * dir.x + forward_xz() * dir.y) * zoom * _f("pan", 1.1) * Opciones.velocidad_camara / 100.0 # --- opciones --- velocidad elegida
	# --- proceso/126 --- aceleración y frenado cortos (data → peso.acel_s, peso.freno_s); tocar
	# la cámara corta el vuelo y el seguimiento.
	if dir != Vector2.ZERO or _drag:
		_vuelo = Vector3(NAN, 0, NAN)
		seguir_a = Callable()
	if suave():
		var tau := _p("acel_s", 0.12) if quiere.length() > _vel.length() * 0.98 else _p("freno_s", 0.1)
		_vel = _vel.lerp(quiere, 1.0 - exp(-delta / maxf(tau, 0.001)))
		if quiere == Vector3.ZERO and _vel.length() < 0.05:
			_vel = Vector3.ZERO
	else:
		_vel = quiere
	focus += _vel * delta
	_seguir(delta)
	if not peso: # la de antes (capturas, mediciones, autotest)
		zoom = lerpf(zoom, _zoom_target, clampf(delta * 12.0, 0.0, 1.0))
	elif suave():
		zoom = lerpf(zoom, _zoom_target, clampf(delta * _p("zoom_rapidez", 12.0), 0.0, 1.0))
	else:
		zoom = _zoom_target
	_apply()
	# Zoom hacia el cursor: el suelo que estaba bajo el mouse al girar la rueda se queda ahí.
	if _ancla.x >= 0.0:
		var ahora := ground_at(_ancla)
		focus += Vector3(_ancla_suelo.x - ahora.x, 0, _ancla_suelo.z - ahora.z)
		_apply()
		if absf(zoom - _zoom_target) < 0.01:
			_ancla = Vector2(-1, -1)
	_temblar(delta) # --- proceso/113 ---


# --- proceso/126 --- el vuelo a un aviso y el seguimiento (suave o en seco).
func _seguir(delta: float) -> void:
	if not is_nan(_vuelo.x):
		if suave():
			var k := 1.0 - exp(-delta / maxf(_p("vuelo_s", 0.16), 0.001))
			focus = focus.lerp(_vuelo, k)
			if Vector2(focus.x - _vuelo.x, focus.z - _vuelo.z).length() < 0.05:
				focus = _vuelo
				_vuelo = Vector3(NAN, 0, NAN)
		else:
			focus = _vuelo
			_vuelo = Vector3(NAN, 0, NAN)
	if seguir_a.is_valid():
		var p: Variant = seguir_a.call()
		if not p is Vector3:
			seguir_a = Callable()
			return
		var to := Vector3((p as Vector3).x, 0, (p as Vector3).z)
		focus = focus.lerp(to, 1.0 - exp(-delta / maxf(_p("seguir_s", 0.3), 0.001))) if suave() else to


# --- proceso/113 --- Sacudida apenas visible con los impactos grandes cerca del centro (el asedio que
# cae, el edificio que se derrumba). Mueve el plano de la imagen (h_offset, v_offset), no el foco: lo
# que se elige con el mouse no salta. Se apaga en Opciones → «Sacudida de cámara»
# (data/vista_combate.json → jugo.sacudida).
var _sac := 0.0
var _sac_t := 0.0
## Cuántas sacudidas se pidieron y cuántas salieron (las pruebas lo leen).
var sacudidas := {"pedidas": 0, "salieron": 0}


func sacudir(pos: Vector3, clase: String) -> void:
	sacudidas["pedidas"] += 1
	if not Opciones.sacudida or cam == null:
		return
	var sc: Dictionary = EfectosCombate.cfg().get("jugo", {}).get("sacudida", {})
	var fuerza := float(sc.get(clase, 0.0))
	var reach := zoom * float(sc.get("alcance_zoom", 0.7))
	var d := Vector2(pos.x, pos.z).distance_to(Vector2(focus.x, focus.z))
	if fuerza <= 0.0 or d > reach:
		return
	var k := fuerza * (1.0 - d / reach) * zoom / 28.0
	_sac = minf(float(sc.get("max", 0.22)) * zoom / 28.0, maxf(_sac, k))
	sacudidas["salieron"] += 1


func _temblar(delta: float) -> void:
	if _sac < 0.002:
		if _sac != 0.0:
			_sac = 0.0
			cam.h_offset = 0.0
			cam.v_offset = 0.0
		return
	var sc: Dictionary = EfectosCombate.cfg().get("jugo", {}).get("sacudida", {})
	_sac_t += delta
	var w := TAU * float(sc.get("frec", 19.0))
	cam.h_offset = _sac * sin(_sac_t * w)
	cam.v_offset = _sac * 0.7 * sin(_sac_t * w * 1.37 + 1.1)
	_sac *= exp(-delta * float(sc.get("decae", 9.0)))
# --- fin proceso/113 ---


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var zmin := _f("zoom_min", 16.0)
		var zmax := zoom_max() # --- proceso/126 --- más lejos con la vista panorámica
		var step := _f("rueda", 0.88)
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and mb.pressed and peso and bool((cfg().get("peso", {}) as Dictionary).get("zoom_al_cursor", true)):
			_ancla = mb.position # --- proceso/126 --- zoom hacia el cursor
			_ancla_suelo = ground_at(mb.position)
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_target = clampf(_zoom_target * step, zmin, zmax)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_target = clampf(_zoom_target / step, zmin, zmax)
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_drag = mb.pressed
	elif event is InputEventMouseMotion and _drag:
		var mm := event as InputEventMouseMotion
		var k := zoom * _f("arrastre", 0.0022)
		focus -= (right_xz() * mm.relative.x - forward_xz() * mm.relative.y) * k


## Punto del suelo bajo una posición de pantalla.
func ground_at(screen: Vector2) -> Vector3:
	# --- proceso/113 --- con la cámara quieta: la sacudida no corre el punto del clic
	var hv := Vector2(cam.h_offset, cam.v_offset)
	cam.h_offset = 0.0
	cam.v_offset = 0.0
	var o := cam.project_ray_origin(screen)
	var d := cam.project_ray_normal(screen)
	cam.h_offset = hv.x
	cam.v_offset = hv.y
	if absf(d.y) < 0.0001:
		return focus
	# Intersección con el terreno: punto fijo sobre la altura suavizada.
	var t := -o.y / d.y
	for i in 6:
		var p := o + d * t
		t = (WorldView.height_at(p.x, p.z) - o.y) / d.y
	return o + d * t

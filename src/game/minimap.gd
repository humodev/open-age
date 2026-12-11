class_name Minimap
extends Control
## Minimapa orientado como la cámara (docs/07).

var sim: Sim
var cam: RtsCamera
var ctrl: Controller
var local: int
var _img: Image
var _tex: ImageTexture
var _refresh := 0.0
var _pings: Array[Dictionary] = []
var _drag := false
var _fog_img: Image
var _fog_mini: ImageTexture
var _fog_t := 0.0
# --- mundo ---
const MundoMinimapa := preload("res://src/game/ui/mundo_minimapa.gd")
var _extra: RefCounted
# --- fin mundo ---
var ordenes: Control # --- órdenes --- capa con las bengalas (src/game/ui/ordenes_capa.gd)
# --- fluidez 4 --- filtros (recursos, militares, edificios) y tamaño (data/interfaz.json → minimapa)
const FILTROS := [["recursos", "R", "Recursos"], ["militares", "M", "Tropa"], ["edificios", "E", "Edificios"], ["rutas", "$", "Rutas de comercio"]] # --- comercio --- (el último)
static var filtros := {}
static var tam_i := -1
var _chips: Array = [] # [Rect2, clave] en píxeles del control
# --- fin fluidez 4 ---


func setup(s: Sim, c: RtsCamera, controller: Controller, local_player: int) -> void:
	sim = s
	cam = c
	ctrl = controller
	local = local_player
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = " " # --- fluidez 4 --- (sin texto Godot no pide `_get_tooltip`)
	var n := sim.map.n
	_img = Image.create(n, n, false, Image.FORMAT_RGBA8)
	_tex = ImageTexture.create_from_image(_img)
	_fog_img = Image.create(n, n, false, Image.FORMAT_LA8)
	_fog_mini = ImageTexture.create_from_image(_fog_img)
	_extra = MundoMinimapa.new(sim, local) # --- mundo ---
	# --- fluidez 4 ---
	var mc := cfg_minimapa()
	if filtros.is_empty():
		filtros = (mc.get("filtros", {"recursos": true, "militares": true, "edificios": true}) as Dictionary).duplicate()
	if tam_i < 0:
		tam_i = int(mc.get("inicial", 1))
	_extra.set("filtros", filtros)
	# --- fin fluidez 4 ---
	# --- rendimiento 70 --- Lo que se mueve en cada cuadro (lo que ve la cámara, los avisos y las
	# bengalas) va en una capa encima; las entidades se redibujan cada redibujo_s (data/interfaz.json
	# → minimapa): en un 4 contra 4 tardío recorrer y dibujar 5.000 entidades en cada cuadro se
	# llevaba unos 35 ms.
	_redibujo_s = float(mc.get("redibujo_s", 0.1))
	# --- proceso 79 --- el marco y el suelo, y la niebla, en capas de atrás que no se redibujan:
	# la textura del suelo y la de la niebla (la de la vista, con un sombreador) se actualizan solas.
	if _fondo == null:
		_fondo = Control.new()
		_fondo.name = "Fondo"
		_fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fondo.show_behind_parent = true
		_fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_fondo.draw.connect(_draw_fondo)
		add_child(_fondo)
		_niebla = Control.new()
		_niebla.name = "Niebla"
		_niebla.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_niebla.show_behind_parent = true
		_niebla.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var sm := ShaderMaterial.new()
		sm.shader = _SHADER_NIEBLA
		_niebla.material = sm
		_niebla_estilo() # --- proceso 115 ---
		_niebla.draw.connect(_draw_niebla)
		add_child(_niebla)
	_suelo = PackedByteArray()
	if _vivo == null:
		_vivo = Control.new()
		_vivo.name = "Vivo"
		_vivo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_vivo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_vivo.draw.connect(_draw_vivo)
		add_child(_vivo)
	_rebuild()


# --- proceso 79 --- (C-122 a) capas de atrás del minimapa
const _SHADER_NIEBLA := preload("res://src/game/shaders/minimapa_niebla.gdshader")
var _fondo: Control
var _niebla: Control
var _xf_capas := Transform2D()
var _suelo := PackedByteArray() # el suelo sin recursos (RGBA8), armado una vez
var _suelo_ver := -1


func _draw_fondo() -> void: # --- proceso/98 --- sin esperar al hilo: solo `sim.map.n`, que no cambia
	# --- interfaz como AoE4 --- (proceso/67) el marco de la banda de abajo; pegado a la esquina
	var m := Hud.MARCO.num("minimapa_margen", 12, "banda")
	if Hud.compacto: # --- proceso/106 --- sin marco ni fondo: el rombo del mapa sobre la escena, con una sombra suave
		var xf := _xf()
		var nn := float(sim.map.n)
		var c := xf * Vector2(nn * 0.5, nn * 0.5)
		var sp := Hud.MARCO.num("sombra_px", 6, "minimapa")
		var sa := Hud.MARCO.num("sombra_alfa", 0.16, "minimapa")
		for i in 3: # tres capas cada vez más grandes y más tenues: un halo, no un borde
			var g := sp * float(i + 1) / 3.0
			var pts := PackedVector2Array()
			for q in [Vector2(0, 0), Vector2(nn, 0), Vector2(nn, nn), Vector2(0, nn)]:
				var v: Vector2 = xf * q
				pts.append(v + (v - c).normalized() * g)
			_fondo.draw_colored_polygon(pts, Color(0, 0, 0, sa / float(i + 1)))
	else:
		Hud.MARCO.panel(_fondo, Rect2(Vector2.ZERO, size), ["abajo", "izq"] if m <= 0.0 else [])
	_fondo.draw_set_transform_matrix(_xf())
	var n := float(sim.map.n)
	_fondo.draw_texture_rect(_tex, Rect2(0, 0, n, n), false)


## La niebla del jugador: la textura de la vista (R8: 0 sin explorar, 1 explorado, 2 a la vista),
## pasada a transparencia en el sombreador (235, 120 y 0 de 255, como antes).
func _draw_niebla() -> void: # --- proceso/98 --- sin esperar al hilo: la textura de la vista y `sim.map.n`
	var view: WorldView = ctrl.view if ctrl != null else null
	if view == null or not view.fog_on or view._fog_tex == null:
		return
	_niebla.draw_set_transform_matrix(_xf())
	var n := float(sim.map.n)
	_niebla.draw_texture_rect(view._fog_tex, Rect2(0, 0, n, n), false)


## --- proceso 115 --- El color de la niebla del minimapa sale del estilo de la niebla de la vista
## (WorldView.niebla_cfg → minimapa); sin estilo, el de antes (sepia con el HUD claro, proceso 91).
var _niebla_ver := -1


func _niebla_estilo() -> void:
	_niebla_ver = WorldView.niebla_ver
	var sm := _niebla.material as ShaderMaterial
	var mn: Dictionary = WorldView.niebla_cfg().get("minimapa", {})
	if not mn.is_empty():
		sm.set_shader_parameter("color_niebla", Color.html(str(mn.get("color", "#000000"))))
		sm.set_shader_parameter("a_sin_explorar", float(mn.get("sin_explorar", 235)))
		sm.set_shader_parameter("a_explorado", float(mn.get("explorado", 120)))
	elif Palette.claro():
		sm.set_shader_parameter("color_niebla", Color(str(Hud.MARCO.cfg().get("claro", {}).get("minimapa_niebla", "000000"))))


func _rebuild_fog() -> void:
	pass # --- proceso 79 --- (la niebla es la textura de la vista: _draw_niebla)


func _rebuild() -> void:
	var n := sim.map.n
	# --- proceso 79 --- el suelo se arma una vez (y otra si cambia el agua); cada 2 s solo se le
	# pintan encima los recursos que quedan, en bytes.
	if _suelo.is_empty() or _suelo_ver != sim.map.water_ver:
		_suelo_ver = sim.map.water_ver
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n:
				var k := float((x * 7 + y * 13) % 5) / 40.0
				var c := Palette.GROUND_A.lerp(Palette.GROUND_B, 0.35 + k).lightened(sim.map.h_at(x, y) * 0.09)
				var w := sim.map.water[y * sim.map.n + x]
				if sim.map.rock[y * n + x] != 0:
					c = Color("5d5853")
				elif w == 1:
					c = Color("2b4d5e")
				elif w == 2:
					c = Color("4f7478")
				img.set_pixel(x, y, c)
		_suelo = img.get_data()
	var buf := _suelo.duplicate()
	var cols := {}
	for e in sim.entities:
		if not e.alive or not e.is_resource() or not filtros.get("recursos", true): # --- fluidez 4 ---
			continue
		var rgba: PackedByteArray = cols.get(e.res_kind, PackedByteArray())
		if rgba.is_empty():
			var col: Color
			match e.res_kind:
				"madera":
					col = Palette.FOLIAGE.darkened(0.25)
				"alimento":
					col = Palette.BERRY
				"piedra":
					col = Palette.STONE.lightened(0.2)
				_:
					col = Palette.WEALTH
			rgba = PackedByteArray([col.r8, col.g8, col.b8, col.a8])
			cols[e.res_kind] = rgba
		for yy in range(maxi(0, e.ty), mini(n, e.ty + e.h)):
			for xx in range(maxi(0, e.tx), mini(n, e.tx + e.w)):
				var i := (yy * n + xx) * 4
				buf[i] = rgba[0]
				buf[i + 1] = rgba[1]
				buf[i + 2] = rgba[2]
				buf[i + 3] = rgba[3]
	_img.set_data(n, n, false, Image.FORMAT_RGBA8, buf)
	_tex.update(_img)


## Lugar señalado por un aviso (la base rival): mira que late unos segundos.
var senalado := {}


func senalar(x: int, y: int, secs: float) -> void:
	senalado = {"p": Vector2(x / 1000.0, y / 1000.0), "t": secs}


func ping(x: int, y: int) -> void:
	_pings.append({"p": Vector2(x / 1000.0, y / 1000.0), "t": 0.0})


# --- mundo ---
## Destello chico donde golpean algo propio (más frecuente que el aviso "¡Nos atacan!").
func flash(x: int, y: int) -> void:
	_extra.flash(x, y)


## --- proceso 72 --- pelea a la vista que no es tuya (aliados, rivales entre sí): pulso naranja.
func pelea(x: int, y: int) -> void:
	_extra.pelea(x, y)
# --- fin mundo ---


func _xf() -> Transform2D:
	var n := float(sim.map.n)
	var r := cam.right_xz()
	var f := cam.forward_xz()
	var s := (minf(size.x, size.y) - 18.0) / (n * (absf(r.x) + absf(r.z)))
	var xa := Vector2(r.x, -f.x) * s
	var ya := Vector2(r.z, -f.z) * s
	var origin := size / 2.0 - (xa + ya) * (n / 2.0)
	return Transform2D(xa, ya, origin)


## --- proceso/98 --- Lo que lee la simulación (el suelo con los recursos cada 2 s, las marcas del
## mundo), con la simulación quieta: Hud.al_publicar lo llama una vez por cuadro. `_process` no
## toca `sim` (solo `sim.map.n`, que no cambia en la partida).
func al_publicar(_i: Instantanea) -> void:
	if _refresh <= 0.0:
		_refresh = 2.0
		_rebuild()
	_extra.process(_extra_dt) # --- mundo ---
	_extra_dt = 0.0
	var mv: Array[SimEntity] = []
	var rivales := {}
	for p in sim.players:
		var w := sim.wonder_of(int(p["id"]))
		if w != null:
			mv.append(w)
			if sim.enemies(local, w.owner):
				rivales[w.id] = true
	_maravillas = mv
	_maravillas_rivales = rivales
	# las capas que leen la simulación se redibujan con ella quieta (su _draw corre al final de
	# este cuadro, antes de la largada del hilo)
	if _redibujo_t <= 0.0:
		_redibujo_t = _redibujo_s
		# --- proceso/119 --- lo que lee la simulación se graba acá (quieta) y `_draw` lo repite sin
		# esperar al hilo: el `_draw` pedido acá corría a veces con el lote ya largado y la barrera
		# esperaba al hilo en uno de cada dos cuadros (29–38 ms por cuadro en el 4 contra 4 tardío).
		_grab.cmds.clear()
		_grabar(_grab)
		queue_redraw()


var _maravillas: Array[SimEntity] = [] # las maravillas, para la capa de cada cuadro (sin leer `sim`)
var _maravillas_rivales := {}


var _extra_dt := 0.0


func _process(delta: float) -> void:
	_refresh -= delta
	# --- proceso 79 --- la niebla es la textura de la vista (se sube cada 0,1 s): solo se
	# redibujan las capas de atrás si el minimapa giró o cambió de tamaño.
	var xf := _xf()
	if _niebla_ver != WorldView.niebla_ver: # --- proceso 115 --- cambió el estilo de la niebla
		_niebla_estilo()
	if xf != _xf_capas:
		_xf_capas = xf
		_fondo.queue_redraw()
		_niebla.queue_redraw()
	for p in _pings:
		p["t"] += delta
	_pings = _pings.filter(func(p: Dictionary) -> bool: return p["t"] < 3.0)
	if not senalado.is_empty():
		senalado["t"] = float(senalado["t"]) - delta
		if float(senalado["t"]) <= 0.0:
			senalado = {}
	_extra_dt += delta # --- proceso/98 --- (MundoMinimapa.process va en al_publicar)
	_redibujo_t -= delta # --- rendimiento 70 --- (proceso/98: el redibujo, en al_publicar)
	if _vivo != null:
		_vivo.queue_redraw()


var _vivo: Control # --- rendimiento 70 --- capa de lo que cambia en cada cuadro
var _redibujo_s := 0.1
var _redibujo_t := 0.0


## --- proceso/119 --- Grabador de trazos: tiene los `draw_*` de un CanvasItem y los guarda para
## repetirlos en `_draw` (Minimap._grabar corre con la simulación quieta).
class Grabador:
	var cmds: Array = []
	func draw_arc(...a: Array) -> void: cmds.append([&"draw_arc", a])
	func draw_circle(...a: Array) -> void: cmds.append([&"draw_circle", a])
	func draw_line(...a: Array) -> void: cmds.append([&"draw_line", a])
	func draw_rect(...a: Array) -> void: cmds.append([&"draw_rect", a])
	func draw_colored_polygon(...a: Array) -> void: cmds.append([&"draw_colored_polygon", a])
	func draw_multiline_colors(...a: Array) -> void: cmds.append([&"draw_multiline_colors", a])
	func draw_multiline(...a: Array) -> void: cmds.append([&"draw_multiline", a])

var _grab := Grabador.new()


func _draw() -> void:
	# --- proceso/119 --- sin barrera: lo que lee la simulación ya está grabado (al_publicar)
	# (el marco, el suelo y la niebla van en las capas de atrás: _draw_fondo y _draw_niebla)
	var xf := _xf()
	var n := float(sim.map.n)
	draw_set_transform_matrix(xf)
	for c: Array in _grab.cmds:
		callv(c[0], c[1])
	draw_set_transform_matrix(Transform2D.IDENTITY)
	# Borde del mapa.
	var corners := PackedVector2Array([xf * Vector2(0, 0), xf * Vector2(n, 0), xf * Vector2(n, n), xf * Vector2(0, n), xf * Vector2(0, 0)])
	if Hud.compacto: # --- proceso/106 --- un filete fino de tinta: el borde del mapa sin marco
		draw_polyline(corners, Color(Palette.UI_TEXT if Palette.claro() else Color(0, 0, 0), Hud.MARCO.num("borde_alfa", 0.5, "minimapa")), 1.2, true)
	else:
		draw_polyline(corners, Palette.filete(0.12), 1.0, true)
	_draw_chips() # --- fluidez 4 ---


## --- proceso/119 --- Edificios, unidades, capas del mundo y rutas, en casillas (antes en `_draw`):
## con la simulación quieta, sobre el grabador.
func _grabar(g: Grabador) -> void:
	var xf := _xf()
	# --- proceso 79 --- (C-122 a) en tandas: cada edificio es un trazo grueso (uno por alto, con
	# el color de cada uno) y cada unidad un trazo corto; un dibujo por tanda en lugar de uno por
	# entidad, y la niebla se mira una vez por entidad.
	var view := ctrl.view
	# --- proceso/119 --- colores y alianzas por dueño una vez (antes, por entidad); los bordes de
	# los aliados en un solo trazo (antes, un rectángulo por edificio: cientos de llamadas de dibujo)
	var np := sim.players.size()
	var col_de: Array[Color] = []
	var col_u: Array[Color] = []
	var aliado: Array[bool] = []
	for pid in np:
		col_de.append(Palette.team(pid))
		col_u.append(Palette.team(pid).lightened(0.15))
		aliado.append(pid != local and not sim.enemies(local, pid))
	var gris := Palette.team(-1)
	if filtros.get("edificios", true): # --- fluidez 4 ---
		var tandas := {} # alto -> [puntos, colores]
		var bordes := PackedVector2Array()
		for e in sim.all_buildings():
			if not e.alive or e.inside >= 0 or view.fog_state(e) == 0:
				continue
			var col := col_de[e.owner] if e.owner >= 0 and e.owner < np else gris
			var t: Array = tandas.get(e.h, [])
			if t.is_empty():
				t = [[], []] # (arreglos comunes: los empaquetados se copian al sacarlos de otro arreglo)
				tandas[e.h] = t
			var yc := e.ty + e.h * 0.5
			(t[0] as Array).append(Vector2(e.tx, yc))
			(t[0] as Array).append(Vector2(e.tx + e.w, yc))
			(t[1] as Array).append(col if e.built else Color(col, 0.55))
			# Aliados (docs/11): sus edificios llevan borde claro, así se separan de los rivales.
			if e.owner >= 0 and e.owner < np and aliado[e.owner]:
				var a := Vector2(e.tx - 0.6, e.ty - 0.6)
				var b := Vector2(e.tx + e.w + 0.6, e.ty + e.h + 0.6)
				bordes.append_array([a, Vector2(b.x, a.y), Vector2(b.x, a.y), b, b, Vector2(a.x, b.y), Vector2(a.x, b.y), a])
		if not bordes.is_empty():
			g.draw_multiline(bordes, Color(1, 1, 1, 0.8), 0.8)
		for h: int in tandas:
			g.draw_multiline_colors(PackedVector2Array(tandas[h][0]), PackedColorArray(tandas[h][1]), float(maxi(1, h)))
	# --- proceso 72 --- edificios que cayeron en la niebla y todavía se recuerdan
	if filtros.get("edificios", true):
		for fg: Array in view.fantasmas():
			var gr: Rect2i = fg[0]
			g.draw_rect(Rect2(gr.position, gr.size), Color(Palette.team(int(fg[1])), 0.45))
	var pts := PackedVector2Array()
	var cs := PackedColorArray()
	var mil: bool = filtros.get("militares", true)
	for e in sim.all_units():
		if e.alive and e.inside < 0 and (mil or not e.is_military()) and view.fog_state(e) == 2: # --- fluidez 4 ---
			var y := e.y / 1000.0
			pts.append(Vector2(e.x / 1000.0 - 0.9, y))
			pts.append(Vector2(e.x / 1000.0 + 0.9, y))
			cs.append(col_u[e.owner] if e.owner >= 0 and e.owner < np else gris)
	if not pts.is_empty():
		g.draw_multiline_colors(pts, cs, 1.8)
	_extra.draw(g, ctrl.view, 1.0 / xf.x.length()) # --- mundo ---
	_draw_rutas(1.0 / xf.x.length(), g) # --- comercio ---


## --- rendimiento 70 --- La capa de arriba, en cada cuadro: lo que ve la cámara, las maravillas,
## los avisos de ataque, lo señalado y las bengalas.
func _draw_vivo() -> void: # --- proceso/98 --- cada cuadro, sin leer `sim` (las maravillas, de al_publicar)
	var c := _vivo
	if sim == null or c == null:
		return
	var xf := _xf()
	# Lo que ve la cámara.
	var vs := get_viewport().get_visible_rect().size
	var quad := PackedVector2Array()
	for sp in [Vector2(0, 0), Vector2(vs.x, 0), Vector2(vs.x, vs.y), Vector2(0, vs.y), Vector2(0, 0)]:
		var g := cam.ground_at(sp)
		quad.append(xf * Vector2(g.x, g.z))
	c.draw_polyline(quad, Color(0, 0, 0, 0.5), 3.5, true) # --- mundo --- contorno para que se lea sobre el pasto claro
	c.draw_polyline(quad, Color(1, 1, 1, 0.85), 1.5, true)
	_draw_wonders(xf, c) # --- ronda 8, 05 ---
	for p in _pings:
		var k: float = fmod(p["t"], 1.0)
		c.draw_arc(xf * (p["p"] as Vector2), 4.0 + k * 16.0, 0, TAU, 24, Color(Palette.UI_BAD, 1.0 - k), 2.0, true)
	if not senalado.is_empty():
		var sp: Vector2 = xf * (senalado["p"] as Vector2)
		var sk := fmod(float(senalado["t"]), 1.0)
		c.draw_arc(sp, 6.0 + sk * 10.0, 0, TAU, 24, Color(Palette.UI_ACCENT, 0.4 + 0.6 * sk), 2.5, true)
		for dv in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			c.draw_line(sp + dv * 4.0, sp + dv * 10.0, Color(0, 0, 0, 0.7), 3.5)
			c.draw_line(sp + dv * 4.0, sp + dv * 10.0, Palette.UI_ACCENT, 1.8)
	# --- órdenes --- (bengalas del equipo)
	if ordenes != null:
		for f in ordenes.flares:
			var fk: float = fmod(f["t"] * 1.5, 1.0)
			var fp: Vector2 = xf * Vector2(f["x"], f["y"])
			c.draw_arc(fp, 5.0 + fk * 18.0, 0, TAU, 24, Color(Palette.team(f["player"]), 1.0 - fk), 2.5, true)
			c.draw_circle(fp, 3.5, Color.WHITE)
	# --- fin órdenes ---


# --- fluidez 4 ---
## --- ronda 8, 05 --- Marca fija de cada maravilla, en obra o terminada, aun con la niebla (la
## ven todos, como en AoE4): un rombo con el color del dueño y, si es rival, un anillo que late.
func _draw_wonders(xf: Transform2D, ci: CanvasItem = null) -> void:
	if ci == null:
		ci = self
	var beat := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 220.0)
	for w: SimEntity in _maravillas: # --- proceso/98 --- (las arma al_publicar)
		var c: Vector2 = xf * Vector2(w.tx + w.w / 2.0, w.ty + w.h / 2.0)
		var col := Palette.team(w.owner)
		var r := 6.0
		var dia := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		ci.draw_colored_polygon(dia, Color(0, 0, 0, 0.75))
		var r2 := r - 1.8
		ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r2), c + Vector2(r2, 0), c + Vector2(0, r2), c + Vector2(-r2, 0)]), col if w.built else Color(col, 0.6))
		if _maravillas_rivales.has(w.id):
			ci.draw_arc(c, 9.0 + beat * 3.0, 0, TAU, 24, Color(Palette.UI_BAD, 0.5 + 0.5 * beat), 2.0, true)


static func cfg_minimapa() -> Dictionary:
	var path := "res://data/interfaz.json"
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	return all.get("minimapa", {})


## Lado en píxeles del tamaño elegido.
func lado() -> float:
	var t: Array = _tamanos()
	return float(t[clampi(tam_i, 0, t.size() - 1)])


## Prende o apaga un filtro ("recursos", "militares", "edificios").
func filtrar(clave: String, on: bool) -> void:
	filtros[clave] = on
	_rebuild()
	_redibujo_t = 0.0 # --- proceso/119 --- se vuelve a grabar en la próxima instantánea
	queue_redraw()


## Pasa al tamaño siguiente (vuelve al más chico después del más grande).
## --- proceso/106 --- los de la compacta (hud_estilo.compacta.minimapa_tamanos) o los de minimapa.
func _tamanos() -> Array:
	var tc: Variant = Hud.MARCO.cfg().get("minimapa_tamanos", null) if Hud.compacto else null
	return tc if tc is Array and not (tc as Array).is_empty() else cfg_minimapa().get("tamanos", [250])


func cambiar_tamano() -> void:
	var t: Array = _tamanos()
	tam_i = (tam_i + 1) % t.size()
	aplicar_tamano()


func aplicar_tamano() -> void:
	var s := lado()
	var m := Hud.MARCO.num("minimapa_margen", 12, "banda") # --- interfaz como AoE4 --- (pegado a la esquina)
	if Hud.compacto and not abajo_izquierda: # --- proceso/106 --- abajo a la derecha, pegado a la esquina
		anchor_left = 1.0
		anchor_right = 1.0
		anchor_top = 1.0
		anchor_bottom = 1.0
		offset_left = -m - s
		offset_right = -m
		offset_top = -m - s
		offset_bottom = -m
		return
	anchor_left = 0.0
	anchor_right = 0.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = m
	offset_right = m + s
	offset_top = -m - s
	offset_bottom = -m


## --- proceso/106 --- El observador lo deja abajo a la izquierda (su línea de tiempo va al lado).
var abajo_izquierda := false


## Lo que tapa el minimapa (Hud.blocks y la medida del HUD): en la compacta, el rombo y los botones;
## fuera del rombo se ve y se toca el mundo.
func tapa(p: Vector2) -> bool:
	if not Rect2(Vector2.ZERO, size).has_point(p):
		return false
	if not Hud.compacto or sim == null:
		return true
	for c in _chips:
		if (c[0] as Rect2).grow(2.0).has_point(p):
			return true
	var t := _to_tile(p)
	var n := float(sim.map.n)
	return t.x >= -1.0 and t.y >= -1.0 and t.x <= n + 1.0 and t.y <= n + 1.0


func _has_point(p: Vector2) -> bool:
	return tapa(p)


func _draw_chips() -> void:
	_chips.clear()
	if Hud.compacto: # --- proceso/106 --- chicos y discretos, en las esquinas vacías del cuadro
		var b := Hud.MARCO.num("boton", 16, "minimapa")
		var cx := 2.0
		for f in FILTROS:
			var r := Rect2(cx, 2, b + 2, b)
			var on: bool = filtros.get(f[0], true)
			var sb := StyleBoxFlat.new()
			sb.set_corner_radius_all(3)
			sb.bg_color = Palette.pastilla(0.55 if on else 0.3)
			sb.border_color = Color(Palette.UI_ACCENT, 0.7) if on else Palette.filete(0.15)
			sb.set_border_width_all(1)
			draw_style_box(sb, r)
			draw_string(Hud.font_b, r.position + Vector2(0, b - 4), f[1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, Hud.ts(10), Palette.UI_TEXT if on else Palette.UI_DIM)
			_chips.append([r, f[0]])
			cx += b + 4
		var rt := Rect2(size.x - b - 4, 2, b + 2, b)
		var sbt := StyleBoxFlat.new()
		sbt.set_corner_radius_all(3)
		sbt.bg_color = Palette.pastilla(0.4)
		sbt.border_color = Palette.filete(0.15)
		sbt.set_border_width_all(1)
		draw_style_box(sbt, rt)
		draw_string(Hud.font_b, rt.position + Vector2(0, b - 4), "±", HORIZONTAL_ALIGNMENT_CENTER, rt.size.x, Hud.ts(11), Palette.UI_TEXT)
		_chips.append([rt, "tamano"])
		return
	# --- interfaz como AoE4 --- (proceso/67) los botones son pastillas del mismo marco, corridas
	# de las esquinas para no tapar los rombos
	var x := 16.0
	for f in FILTROS:
		var r := Rect2(x, 6, 22, 20)
		var on: bool = filtros.get(f[0], true)
		Hud.MARCO.pastilla(self, r, Palette.UI_ACCENT, on)
		draw_string(Hud.font_b, r.position + Vector2(0, 15), f[1], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, Hud.ts(12), Palette.UI_TEXT if on else Palette.UI_DIM)
		_chips.append([r, f[0]])
		x += 25.0
	var rt := Rect2(size.x - 38, 6, 22, 20)
	Hud.MARCO.pastilla(self, rt, Palette.UI_TEXT, false)
	draw_string(Hud.font_b, rt.position + Vector2(0, 15), "±", HORIZONTAL_ALIGNMENT_CENTER, rt.size.x, Hud.ts(13), Palette.UI_TEXT)
	_chips.append([rt, "tamano"])


func _get_tooltip(at: Vector2) -> String:
	for c in _chips:
		if (c[0] as Rect2).has_point(at):
			if c[1] == "tamano":
				return "Tamaño del minimapa"
			for f in FILTROS:
				if f[0] == c[1]:
					return "%s en el minimapa: %s" % [f[2], "se ven" if filtros.get(f[0], true) else "ocultos"]
	return ""
# --- fin fluidez 4 ---


# --- comercio --- (proceso/33-comercio, §3) rutas en el minimapa: las de lo seleccionado
# siempre; con el botón «Rutas», todas las propias y aliadas, y las enemigas donde hay visión.
func _draw_rutas(px: float, ci: Variant = null) -> void:
	if ci == null:
		ci = self
	var todas: bool = filtros.get("rutas", false)
	var sel := {}
	for e in ctrl.selected_entities():
		sel[e.id] = true
	var rutas := {}
	for e in sim.all_units(): # --- proceso/119 --- (antes, todas las entidades activas)
		if not e.alive or e.order != SimEntity.Order.TRADE or e.owner < 0:
			continue
		var mine := sel.has(e.id) or sel.has(e.trade_home)
		if not mine:
			if not todas:
				continue
			if sim.enemies(local, e.owner) and ctrl.view.fog_state(e) < 2:
				continue
		rutas[[e.owner, e.trade_home, e.trade_dest, e.trade_wx, e.trade_wy]] = true
	for k: Array in rutas:
		var home: SimEntity = sim.by_id.get(k[1])
		var dest: SimEntity = sim.by_id.get(k[2])
		if home == null or dest == null:
			continue
		var pts := PackedVector2Array([Vector2(home.x, home.y) / 1000.0])
		if int(k[3]) >= 0:
			pts.append(Vector2(k[3], k[4]) / 1000.0)
		pts.append(Vector2(dest.x, dest.y) / 1000.0)
		var col := Palette.team(int(k[0]))
		for i in range(1, pts.size()):
			var a := pts[i - 1]
			var b := pts[i]
			var n := int(a.distance_to(b) / 3.0)
			for j in n:
				if j % 2 == 0:
					ci.draw_line(a.lerp(b, float(j) / n), a.lerp(b, float(j + 1) / n), col, px * 1.6)
	for m in sim.comercio.neutrals:
		ci.draw_rect(Rect2(m.tx - 0.5, m.ty - 0.5, 4, 4), Palette.WEALTH, false, px * 1.5)
# --- fin comercio ---


func _to_tile(local_pos: Vector2) -> Vector2:
	return _xf().affine_inverse() * local_pos


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		# --- fluidez 4 --- (botones de filtro y tamaño)
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			for c in _chips:
				if (c[0] as Rect2).has_point(mb.position):
					if c[1] == "tamano":
						cambiar_tamano()
					else:
						filtrar(c[1], not filtros.get(c[1], true))
					accept_event()
					return
		# --- fin fluidez 4 ---
		if mb.button_index == MOUSE_BUTTON_LEFT:
			# --- órdenes --- (Alt + clic en el minimapa: bengala)
			if mb.pressed and Input.is_key_pressed(KEY_ALT):
				var ft := _to_tile(mb.position)
				ctrl.flare(Vector3(clampf(ft.x, 0.5, sim.map.n - 0.5), 0, clampf(ft.y, 0.5, sim.map.n - 0.5)))
				accept_event()
				return
			# --- fin órdenes ---
			_drag = mb.pressed
			if mb.pressed:
				var t := _to_tile(mb.position)
				cam.look_at_point(Vector3(t.x, 0, t.y))
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			var t := _to_tile(mb.position)
			# --- mundo --- órdenes desde el minimapa: mover (o ataque en movimiento con A),
			# encolar con mayúsculas y punto de reunión para edificios.
			var g := Vector3(clampf(t.x, 0.5, sim.map.n - 0.5), 0, clampf(t.y, 0.5, sim.map.n - 0.5))
			g.y = WorldView.height_at(g.x, g.z)
			var ids := []
			var shift := Input.is_key_pressed(KEY_SHIFT)
			for e in ctrl.selected_entities():
				if e.owner == local and e.is_unit():
					ids.append(e.id)
			if not ids.is_empty():
				var amove := ctrl.mode == "amove"
				if shift and ctrl.cola != null:
					if amove:
						ctrl.cola.orden_amove(ids, g)
					else:
						ctrl.cola.orden_derecha(ids, null, g, true)
				else:
					if ctrl.cola != null:
						ctrl.cola.limpiar(ids)
					sim.push_command({"t": "move", "player": local, "ids": ids, "x": int(g.x * 1000), "y": int(g.z * 1000), "amove": amove, "form": ctrl.formacion}) # --- órdenes ---
				ctrl.view.add_marker(g, Palette.UI_BAD if amove else Palette.UI_GOOD)
				if amove and not shift:
					ctrl.cancel_mode()
			else:
				var rally := false
				for e in ctrl.selected_entities():
					if e.owner == local and e.is_building() and e.def.has("produce"):
						sim.push_command({"t": "rally", "player": local, "building": e.id, "x": int(g.x * 1000), "y": int(g.z * 1000), "target": -1})
						rally = true
				if rally:
					ctrl.view.add_marker(g, Palette.UI_ACCENT)
			# --- fin mundo ---
		accept_event()
	elif event is InputEventMouseMotion and _drag:
		var t := _to_tile((event as InputEventMouseMotion).position)
		cam.look_at_point(Vector3(t.x, 0, t.y))
		accept_event()

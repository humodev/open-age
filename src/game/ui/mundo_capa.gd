extends Control
## Información sobre el mundo 3D: alcances, órdenes, íconos de trabajo, textos
## flotantes, sitios sagrados y vista previa al colocar edificios (docs/07, "Información en el mundo").
## Dibuja en 2D proyectando puntos del suelo: no agrega nodos a la escena y solo lee la simulación.

const Colocacion := preload("res://src/game/ui/mundo_colocacion.gd")
const Cola := preload("res://src/game/ui/mundo_cola.gd")
const P := 1000.0
const O := SimEntity.Order

## Topes de textos flotantes a la vez (para no saturar la pantalla).
const MAX_ENTREGAS := 10
const MAX_DANIOS := 8
## Un golpe es "fuerte" si saca al menos esta fracción de la vida máxima.
const DANIO_FUERTE := 0.12
## Más unidades seleccionadas que esto: solo se dibuja la línea al destino (sin el camino).
const MAX_CAMINOS := 12
const MAX_ALCANCES := 24
const TECLA_INFO := KEY_ALT

var sim: Sim
var ctrl: Controller
var cam: RtsCamera
var view: WorldView
var mini: Control
var local: int
var cola: RefCounted

var _floats: Array[Dictionary] = []
var _time := 0.0
var _site_r := 0.0
var _sites: Array[SimEntity] = []
var _sites_tick := -1
var _font: Font
var _tip: Control
var _tip_lines: Array = []
var funciones_dibujadas := 0 # --- ronda 6 --- íconos de función dibujados con Alt en el último cuadro
## --- proceso/101 --- lo que va en el suelo (alcances, órdenes, cuadrícula, huellas) se pinta en 3D,
## pegado al relieve y tapado por las figuras; acá en 2D quedan los textos y las barras.
var tinta: TintaSuelo
var _orden_t := {} # id -> [clave de la orden, momento en que cambió] (las líneas se apagan solas)
var _sel_clave := 0


func setup(s: Sim, c: Controller, camera: RtsCamera, minimap: Control) -> void:
	sim = s
	ctrl = c
	cam = camera
	view = c.view
	local = c.local
	mini = minimap
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = Hud.font_b
	_site_r = float(sim.data.reglas.get("sitios", {}).get("radio", 0)) / P
	cola = Cola.new(sim, local)
	ctrl.cola = cola
	_tip = Control.new()
	_tip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.z_index = 50
	_tip.draw.connect(_draw_tip)
	add_child(_tip)
	tinta = TintaSuelo.new()
	tinta.name = "TintaMundo"
	view.add_child(tinta)


func _exit_tree() -> void:
	if is_instance_valid(tinta):
		tinta.queue_free()


func _process(delta: float) -> void:
	delta = SimHilo.lista(self, delta) # --- proceso/98 --- (-1: el hilo sigue corriendo, este cuadro se saltea)
	if delta < 0.0:
		return
	_time += delta
	if tinta != null and not is_visible_in_tree(): # --- proceso/101 --- sin la capa (modo foto, menú), sin tinta
		tinta.visible = false
	# --- proceso 72 --- cuánto hace que el mouse está sobre lo mismo (tooltip rápido)
	var hv := view.hovered if view != null else -1
	if hv != _rapido_id:
		_rapido_id = hv
		_rapido_t = 0.0
	else:
		_rapido_t += delta
	cola.tick()
	var keep: Array[Dictionary] = []
	for f in _floats:
		f["t"] += delta
		if f["t"] < f["dur"]:
			keep.append(f)
	_floats = keep
	queue_redraw()
	_tip.queue_redraw()


# ---------------------------------------------------------------- Eventos

func on_events(events: Array) -> void:
	for ev in events:
		match ev["t"]:
			"deposit":
				var e: SimEntity = sim.by_id.get(ev["id"])
				if e != null and e.owner == local and int(ev["n"]) > 0:
					_float_deposit(e, ev["res"], int(ev["n"]))
			"hit":
				var b: SimEntity = sim.by_id.get(ev["b"])
				if b == null or b.owner < 0:
					continue
				if b.owner == local and mini != null:
					mini.flash(b.x, b.y)
				elif mini != null and mini.has_method("pelea") and view.fog_state(b) == 2: # --- proceso 72 --- peleas a la vista
					mini.pelea(b.x, b.y)
				var dmg := int(ev.get("dmg", 0))
				var fuerte := float(_numeros().get("fuerte_pct", DANIO_FUERTE * 100.0)) / 100.0 # --- proceso 72 ---
				if dmg > 0 and Teclas.numeros_danio and float(dmg) >= float(b.hp_max) * fuerte and view.fog_state(b) == 2:
					_float_damage(b, dmg)
			"died": # --- fluidez 2 --- huella fantasma de lo que cayó
				cola.on_died(ev)
			"age":
				if int(ev["player"]) == local:
					_float_age(int(ev["age"]), String(ev.get("hito", "")))


func _count(kind: String) -> int:
	var n := 0
	for f in _floats:
		if f["kind"] == kind:
			n += 1
	return n


func _float_deposit(e: SimEntity, res: String, n: int) -> void:
	var pos := WorldView.to_world(e.x, e.y, 1.5)
	# Entregas seguidas en el mismo depósito se suman en un solo número.
	for f in _floats:
		if f["kind"] == "dep" and f["res"] == res and (f["pos"] as Vector3).distance_to(pos) < 3.0 and f["t"] < 0.9:
			f["n"] += n
			f["text"] = "+%d" % f["n"]
			f["t"] = minf(f["t"], 0.2)
			return
	# --- proceso/113 --- opcional (Opciones → «Números de recursos») y con sus valores en datos
	var nr: Dictionary = EfectosCombate.cfg().get("jugo", {}).get("numeros_recurso", {})
	if not Opciones.numeros_recurso or _count("dep") >= int(nr.get("max", MAX_ENTREGAS)) or not _on_screen(pos):
		return
	var cr: Color = Palette.RES.get(res, Palette.UI_TEXT)
	cr.a = float(nr.get("alfa", 1.0))
	_floats.append({"kind": "dep", "res": res, "n": n, "pos": pos, "text": "+%d" % n, "col": cr, "t": 0.0, "dur": float(nr.get("dur_s", 1.6)), "size": int(nr.get("tam_px", 16)), "icon": res})


## --- proceso 72 --- números sutiles (data/vista_combate.json → numeros)
static func _numeros() -> Dictionary:
	return EfectosCombate.cfg().get("numeros", {})


func _float_damage(b: SimEntity, dmg: int) -> void:
	var nd := _numeros()
	var pos := WorldView.to_world(b.x, b.y, 1.4 if b.is_unit() else 2.4)
	if _count("dmg") >= int(nd.get("max", MAX_DANIOS)) or not _on_screen(pos):
		return
	pos += Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	var col := Palette.UI_BAD if b.owner == local else Color("ffb15c")
	col.a = float(nd.get("alfa", 1.0))
	_floats.append({"kind": "dmg", "pos": pos, "text": "-%d" % dmg, "col": col, "t": 0.0, "dur": float(nd.get("dur_s", 1.1)), "size": int(nd.get("tam_px", 17)), "fino": true})


func _float_age(age: int, hito: String) -> void:
	var hito_e: SimEntity = null
	var capital: SimEntity = null
	for e in sim.actives:
		if e.owner != local or not e.is_building():
			continue
		if e.type == hito and (hito_e == null or e.id > hito_e.id):
			hito_e = e
		if e.capital:
			capital = e
	var at := hito_e if hito_e != null else capital
	if at == null:
		return
	_floats.append({"kind": "age", "pos": WorldView.to_world(at.x, at.y, 4.0), "text": "¡Edad %s!" % Sim._roman(age), "col": Palette.UI_ACCENT, "t": 0.0, "dur": 3.2, "size": 34})


# ---------------------------------------------------------------- Proyección

func _on_screen(wp: Vector3) -> bool:
	if cam.cam.is_position_behind(wp):
		return false
	return get_viewport_rect().grow(40).has_point(cam.cam.unproject_position(wp))


## Punto del suelo (en casillas) proyectado a la pantalla.
func _gp(x: float, z: float, lift: float = 0.06) -> Vector2:
	return cam.cam.unproject_position(Vector3(x, WorldView.height_at(x, z) + lift, z))


## Contorno de un rectángulo del suelo agrandado `r` casillas (esquinas redondeadas), en casillas:
## es la forma exacta del alcance medido al borde de un edificio.
func _shape(x0: float, z0: float, x1: float, z1: float, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var seg := 8 if r > 0.0 else 1
	var corners := [[x1, z1, 0.0], [x0, z1, PI * 0.5], [x0, z0, PI], [x1, z0, PI * 1.5]]
	for c in corners:
		for i in seg + 1:
			var a: float = c[2] + PI * 0.5 * float(i) / float(seg)
			pts.append(Vector2(c[0] + cos(a) * r, c[1] + sin(a) * r))
	return pts


## --- proceso/101 --- Alcance o zona en el suelo: borde fino de pincel y una banda que se apaga hacia
## adentro (data/interfaz.json → indicadores.alcance). `a`: alfa del borde.
func _draw_area(pts: PackedVector2Array, col: Color, a: float, ancho_k := 1.0) -> void:
	if pts.size() < 3:
		return
	var al: Dictionary = Indicadores.sec("alcance")
	tinta.area(pts, float(al.get("ancho", 0.045)) * ancho_k, Color(col, Indicadores.alfa(a)), float(al.get("banda", 0.9)), float(al.get("banda_alfa", 0.3)))


## Alcance medido desde el borde de un edificio o desde el centro de una unidad.
func _draw_reach(e: SimEntity, reach: float, col: Color, a: float) -> void:
	var wp := WorldView.to_world(e.x, e.y)
	if cam.cam.is_position_behind(wp):
		return
	if e.is_building():
		_draw_area(_shape(e.tx, e.ty, e.tx + e.w, e.ty + e.h, reach), col, a)
	else:
		_draw_area(_shape(wp.x, wp.z, wp.x, wp.z, reach + e.radius / P), col, a, 0.8)


## Colores de los indicadores (proceso/101): llevados al tono de la escena; el enemigo, menos.
func _c_propio() -> Color:
	return Indicadores.tono(Indicadores.col("alcance", "propio", Color("ece3c8")))


func _c_enemigo() -> Color:
	return Indicadores.col("alcance", "enemigo", Indicadores.tono(Palette.UI_BAD, true))


## --- aura del hito --- verde la de recolección, celeste la de cura; más tenue si es la de
## un hito todavía en obra.
static func _aura_color(aura: Dictionary, built: bool = true) -> Color:
	var col := Palette.UI_GOOD if aura.has("recoleccion_pct") else Color(0.55, 0.85, 1.0)
	return Color(Indicadores.tono(col), 0.75 if built else 0.45)


static func _reach_of(sim_: Sim, e: SimEntity) -> float:
	var r := float(e.def.get("alcance", 0))
	if e.is_building():
		r += sim_.mod(e.owner, "b_alcance")
	return r / P


# ---------------------------------------------------------------- Dibujo

func _draw() -> void:
	SimHilo.quieta("mundo_capa") # --- proceso/98 ---
	if sim == null or not is_visible_in_tree():
		return
	var info := Input.is_key_pressed(TECLA_INFO) and ctrl.enabled
	_tip_lines = []
	tinta.empezar(cam.cam) # --- proceso/101 ---
	_draw_sites()
	_draw_ranges(info)
	_draw_planeadas() # --- construcción como AoE4 --- (proceso/80)
	if ctrl.mode == "place" and ctrl.place_type != "":
		_draw_placement()
	_draw_obras() # --- fluidez 2 ---
	_draw_orders()
	_draw_rutas() # --- comercio ---
	_draw_caminos() # --- proceso/111 ---
	tinta.cerrar() # --- proceso/101 ---
	funciones_dibujadas = 0
	if info: # --- ronda 6 --- con Alt, la función de cada tropa reemplaza al «Zz» y al recurso
		funciones_dibujadas = _draw_unit_icons()
	else:
		_draw_icons()
	if info:
		_draw_building_icons()
	_draw_floats()
	_draw_tip_rapido() # --- proceso 72 ---


## --- proceso/111 --- Qhapaq Ñan: la tropa propia que va más rápido por el camino (o por su banda)
## deja detrás una estela corta de pincel, tenue y del color del polvo del camino
## (data/interfaz.json → indicadores.camino). Solo mientras camina.
func _draw_caminos() -> void:
	if sim.map.road_n == 0:
		return
	var c: Dictionary = Indicadores.sec("camino")
	if c.is_empty():
		return
	var col := Color(Indicadores.tono(Indicadores.col("camino", "color", Palette.UI_ACCENT)), Indicadores.alfa(float(c.get("alfa", 0.35))))
	var largo := float(c.get("largo", 0.7))
	var w := float(c.get("ancho", 0.03))
	var tope := int(c.get("max", 60))
	var hechas := 0
	for e: SimEntity in sim.owned(local):
		if hechas >= tope:
			break
		if not e.alive or not e.is_unit() or e.inside >= 0 or sim.tick - e.mv_tick > 1 or (e.mv_x == 0 and e.mv_y == 0):
			continue
		if not sim.mods.on_road_band(e):
			continue
		var wp := WorldView.to_world(e.x, e.y)
		if not _on_screen(wp):
			continue
		var d := Vector2(e.mv_x, e.mv_y).normalized()
		var r := float(e.radius) / P
		var a := Vector2(wp.x, wp.z) - d * r
		var lado := Vector2(-d.y, d.x) * r * 0.55
		for k in [-1.0, 1.0]:
			var p0: Vector2 = a + lado * k
			tinta.linea(PackedVector2Array([p0 - d * largo, p0]), w, col, 0.0, 0.0, false, 0.0) # nace transparente atrás
		hechas += 1


## Sitios sagrados: zona de captura con el color de quien lo tiene y anillo de progreso.
func _draw_sites() -> void:
	if sim.tick != _sites_tick:
		_sites_tick = sim.tick
		_sites.clear()
		for e in sim.actives:
			if e.is_building() and e.def.get("sagrado", false):
				_sites.append(e)
	for e in _sites:
		if not e.alive or view.fog_state(e) == 0:
			continue
		var wp := WorldView.to_world(e.x, e.y)
		if not _on_screen(wp):
			continue
		var c := _gp(wp.x, wp.z)
		var si: Dictionary = Indicadores.sec("sitio")
		var hold := Indicadores.tono(Palette.team(e.holder)) if e.holder >= 0 else Indicadores.col("sitio", "libre", Color("ece3c8"))
		var zone := _shape(wp.x - _site_r, wp.z - _site_r, wp.x + _site_r, wp.z + _site_r, 0.0)
		tinta.area(zone, float(si.get("ancho", 0.05)), Color(hold, Indicadores.alfa(float(si.get("alfa", 0.45)))), float(si.get("banda", 1.2)), float(si.get("banda_alfa", 0.35)) * (1.0 if e.holder >= 0 else 0.5))
		var seen := view.fog_state(e) == 2
		if not seen or e.capture <= 0 or e.aux < 0:
			continue
		var cfg: Dictionary = sim.data.reglas["sitios"]
		var k := clampf(float(e.capture) / float(cfg["captura_ms"]), 0.0, 1.0)
		var ring := PackedVector2Array()
		var rr := 1.9
		for i in 33:
			var a := -PI * 0.5 + TAU * float(i) / 32.0
			if float(i) / 32.0 <= k:
				ring.append(Vector2(wp.x + cos(a) * rr, wp.z + sin(a) * rr))
		var pa := Indicadores.alfa(float(si.get("progreso_alfa", 0.85)))
		tinta.aro(wp.x, wp.z, rr, float(si.get("progreso_ancho", 0.12)) * 0.5, Color(Indicadores.tono(Palette.team(e.aux)), pa * 0.3))
		if ring.size() >= 2:
			tinta.linea(ring, float(si.get("progreso_ancho", 0.12)), Color(Indicadores.tono(Palette.team(e.aux), true), pa))
		var bottom := _gp(wp.x, wp.z + rr).y
		var who := "Capturás" if e.aux == local else "Te lo toman"
		_text(Vector2(c.x, bottom + 20), "%s · %d%%" % [who, int(k * 100.0)], 14, Palette.team(e.aux).lightened(0.55), true)


## Alcance de torres y centros seleccionados; con la tecla de información, el de toda
## la selección y el de las defensas enemigas a la vista.
func _draw_ranges(info: bool) -> void:
	var drawn := 0
	var seen := []
	for e in ctrl.selected_entities():
		if drawn >= MAX_ALCANCES:
			break
		# --- aura del hito --- (seleccionado, terminado o en obra: dónde rinde)
		var aura := Colocacion.aura_def(sim, e.def) if e.is_building() else {}
		if not aura.is_empty() and view.fog_state(e) > 0:
			var ac := _aura_color(aura, e.built)
			_draw_area(_shape(e.tx, e.ty, e.tx + e.w, e.ty + e.h, float(aura.get("radio", 0)) / P), ac, ac.a * Indicadores.num("alcance", "alfa", 0.5))
		# --- fin aura del hito ---
		if e.is_building() and e.def.has("ataque") and e.built:
			var col := _c_propio() if e.owner == local else _c_enemigo()
			_draw_reach(e, _reach_of(sim, e), col, Indicadores.num("alcance", "alfa", 0.5))
			drawn += 1
		elif info and e.is_unit() and e.def.has("ataque"):
			# Una formación de iguales comparte casi el mismo círculo: se dibuja uno
			# por cada grupo de unidades con el mismo alcance a menos de 2 casillas.
			var reach := maxf(_reach_of(sim, e), 0.4)
			var here := Vector2(e.x / P, e.y / P)
			var dup := false
			for d in seen:
				if d[1] == reach and (d[0] as Vector2).distance_squared_to(here) < 4.0:
					dup = true
					break
			if dup:
				continue
			seen.append([here, reach])
			var col := Indicadores.tono(Indicadores.col("alcance", "unidad", Palette.UI_ACCENT)) if e.owner == local else _c_enemigo()
			_draw_reach(e, reach, col, Indicadores.num("alcance", "alfa", 0.5))
			drawn += 1
	if not info:
		return
	for e in sim.actives:
		if e.is_building() and e.owner >= 0 and e.owner != local and e.def.has("ataque") and e.built and view.fog_state(e) > 0:
			if _on_screen(WorldView.to_world(e.x, e.y)):
				_draw_reach(e, _reach_of(sim, e), _c_enemigo(), Indicadores.num("alcance", "alfa", 0.5) * 0.8)


## Vista previa del edificio que se está por colocar.
func _draw_placement() -> void:
	var type: String = ctrl.place_type
	var def: Dictionary = sim.dp(local).edificios.get(type, {})
	if def.is_empty():
		return
	var tile: Vector2i = ctrl._ghost.get_meta("tile", Vector2i(-1, -1))
	if tile.x < -50:
		return
	var tam: Array = def["tam"]
	var cx: float = tile.x + tam[0] / 2.0
	var cz: float = tile.y + tam[1] / 2.0
	var al: Dictionary = Indicadores.sec("alcance")
	# Defensas propias ya hechas: para ubicar la nueva sin superponer de más.
	if def.has("ataque"):
		for e in sim.actives:
			if e.owner == local and e.is_building() and e.def.has("ataque") and _on_screen(WorldView.to_world(e.x, e.y)):
				_draw_reach(e, _reach_of(sim, e), _c_propio(), float(al.get("otras_alfa", 0.3)))
		var reach := (float(def["alcance"]) + sim.mod(local, "b_alcance")) / P
		_draw_area(_shape(tile.x, tile.y, tile.x + tam[0], tile.y + tam[1], reach), Indicadores.tono(Palette.UI_ACCENT), float(al.get("colocar_alfa", 0.7)))
	if int(def.get("guarnicion", 0)) > 0:
		var rc := float(sim.data.reglas.get("radio_campana", 0)) / P
		_draw_area(_shape(tile.x, tile.y, tile.x + tam[0], tile.y + tam[1], rc), Indicadores.col("alcance", "campana", Color("b8c8d6")), float(al.get("alfa", 0.5)), 0.8)
	# --- aura del hito --- (proceso/24, 4k) el radio en el suelo, como el alcance de las torres
	var aura := Colocacion.aura_def(sim, def)
	if not aura.is_empty():
		var ar := float(aura.get("radio", 0)) / P
		_draw_area(_shape(tile.x, tile.y, tile.x + tam[0], tile.y + tam[1], ar), _aura_color(aura), float(al.get("colocar_alfa", 0.7)))
	# --- fin aura del hito ---
	# Separación mínima: dónde no puede ir otra pieza del mismo tipo.
	var sep := int(def.get("separacion", 0))
	if sep > 0:
		for e in sim.actives:
			if e.owner == local and e.type == type and _on_screen(WorldView.to_world(e.x, e.y)):
				_draw_area(_shape(e.tx - sep + 1, e.ty - sep + 1, e.tx + sep - 1 + e.w, e.ty + sep - 1 + e.h, 0.0), _c_enemigo(), float(al.get("separacion_alfa", 0.45)), 0.8)
	# --- construcción como AoE4 --- (proceso/80) la cuadrícula alrededor del cursor mientras se coloca
	_draw_cuadricula(Vector2(cx, cz), Vector2(tam[0], tam[1]))
	if ctrl._line_drag:
		_tip_lines = ctrl.linea_info # --- fluidez 2 --- tramos, costo, cuántos alcanzan y huecos
		return
	# Casillas de la huella: azafrán (libre), turquesa (ladera que rinde) o bermellón (bloquean).
	var hu: Dictionary = Indicadores.sec("huella")
	var ca: Array = hu.get("casilla_alfa", [0.12, 0.3, 0.32])
	var cols: Array = [Construccion.color("valido", "f2c14e"), Construccion.color("ladera", "6fd6c4"), Construccion.color("invalido", "e8432e")] # --- proceso 80 --- los colores del plano
	for c in Colocacion.casillas(sim, type, tile.x, tile.y, local):
		var col: Color = cols[c[2]]
		tinta.relleno(c[0] + 0.06, c[1] + 0.06, c[0] + 0.94, c[1] + 0.94, Color(col, Indicadores.alfa(float(ca[c[2]]))))
	# --- construcción como AoE4 --- trazo de lápiz de la huella, del color del plano
	var ok := Colocacion.motivo(sim, local, type, tile.x, tile.y) == ""
	_boceto(float(tile.x), float(tile.y), float(tam[0]), float(tam[1]), Construccion.color("valido" if ok else "invalido", "f2c14e" if ok else "e8432e"), 1.0)
	# Renglones junto al cursor: van en una capa encima de los paneles.
	_tip_lines = Colocacion.detalles(sim, local, type, tile.x, tile.y)


# --- construcción como AoE4 --- (proceso/80-menu-y-construccion; data/interfaz.json → construccion)
## Cuadrícula de casillas alrededor de `centro` (en casillas) mientras se coloca: pinceladas finas en el
## suelo que se apagan hacia el borde del radio (proceso/101: más chica y más tenue).
func _draw_cuadricula(centro: Vector2, tam: Vector2) -> void:
	var rad := int(Construccion.num("cuadricula_radio", 7))
	var a0 := Indicadores.alfa(Construccion.num("cuadricula_alfa", 0.5))
	var w := Construccion.num("cuadricula_ancho", 0.02)
	var cc := Construccion.color("cuadricula_color", "fff2c4")
	var x0 := int(floor(centro.x - tam.x * 0.5)) - rad
	var z0 := int(floor(centro.y - tam.y * 0.5)) - rad
	var x1 := int(ceil(centro.x + tam.x * 0.5)) + rad
	var z1 := int(ceil(centro.y + tam.y * 0.5)) + rad
	var n := int(sim.map.n)
	var lejos := float(rad) + maxf(tam.x, tam.y) * 0.5
	for x in range(maxi(0, x0), mini(n, x1) + 1):
		for z in range(maxi(0, z0), mini(n - 1, z1)):
			var d := Vector2(x, z + 0.5).distance_to(centro) / lejos
			if d < 1.0:
				tinta.linea(PackedVector2Array([Vector2(x, z), Vector2(x, z + 1)]), w, Color(cc, a0 * (1.0 - d * d)))
	for z in range(maxi(0, z0), mini(n, z1) + 1):
		for x in range(maxi(0, x0), mini(n - 1, x1)):
			var d := Vector2(x + 0.5, z).distance_to(centro) / lejos
			if d < 1.0:
				tinta.linea(PackedVector2Array([Vector2(x, z), Vector2(x + 1, z)]), w, Color(cc, a0 * (1.0 - d * d)))


## Contorno de la huella como un boceto de lápiz en el suelo: el trazo y las líneas de construcción
## que se pasan de las esquinas (como en un plano dibujado a mano).
func _boceto(x: float, z: float, w: float, h: float, col: Color, alfa: float) -> void:
	var hu: Dictionary = Indicadores.sec("huella")
	var tw := float(hu.get("ancho", 0.05))
	var a := Indicadores.alfa(float(hu.get("alfa", 0.85)) * alfa)
	var esq := [Vector2(x, z), Vector2(x + w, z), Vector2(x + w, z + h), Vector2(x, z + h)]
	tinta.linea(PackedVector2Array(esq), tw, Color(col, a), 0.0, 0.0, true)
	# Líneas de construcción: cada lado se pasa un poco de la esquina.
	var e := float(hu.get("esquina", 0.4))
	for i in 4:
		var p: Vector2 = esq[i]
		var q: Vector2 = esq[(i + 1) % 4]
		var u := (q - p).normalized() * e
		tinta.linea(PackedVector2Array([p - u, p]), tw * 0.5, Color(col, a * 0.6))
		tinta.linea(PackedVector2Array([q, q + u]), tw * 0.5, Color(col, a * 0.6))


## Obras propias sin terminar: las que todavía no empezó nadie (planeadas con Mayús) como planos
## (rayado y contorno de lápiz que late) y todas con su barra de avance encima, como el AoE4.
func _draw_planeadas() -> void:
	var col := Construccion.color("planeada_color", "f2c14e")
	var alfa := Construccion.num("planeada_alfa", 0.85)
	var bw := Construccion.num("avance_ancho_px", 54)
	var bh := Construccion.num("avance_alto_px", 6)
	var bc := Construccion.color("avance_color", "f2c14e")
	for e in sim.actives:
		if not e.alive or e.owner != local or not e.is_building() or e.built:
			continue
		if e.def.get("linea", false) or e.def.get("camino", false):
			continue
		var wp := WorldView.to_world(e.x, e.y)
		if not _on_screen(wp):
			continue
		var k := float(e.progress) / maxf(1.0, float(e.build_time))
		if e.progress <= 0:
			# --- proceso/101 --- plano en el suelo: relleno tenue, rayado diagonal y contorno que late
			var pl: Dictionary = Indicadores.sec("planeada")
			var pulso := 0.8 + 0.2 * sin(_time * 3.0 + e.id)
			tinta.relleno(e.tx, e.ty, e.tx + e.w, e.ty + e.h, Color(col, Indicadores.alfa(float(pl.get("relleno_alfa", 0.07)) * alfa)), float(pl.get("rayado", 0.45)))
			_boceto(e.tx, e.ty, e.w, e.h, col, float(pl.get("borde_alfa", 0.6)) * alfa * pulso)
		# Barra de avance sobre la obra: fina y sin marco grueso.
		var top := cam.cam.unproject_position(wp + Vector3(0, 1.2 + e.h * 0.25, 0))
		var r := Rect2(top - Vector2(bw * 0.5, bh * 0.5), Vector2(bw, bh))
		draw_rect(r.grow(1.0), Color(0, 0, 0, Indicadores.num("barras", "fondo_alfa", 0.38)))
		draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0.0, 1.0), r.size.y)), Color(bc, Indicadores.alfa(0.85)))
# --- fin construcción como AoE4 ---


# --- comercio --- (proceso/33-comercio, §3 y §4)
var _tip_ruta := false


## Rutas de los comerciantes o mercados seleccionados: línea punteada del color del jugador del
## mercado propio al punto de paso y al destino, con flechas hacia el mercado propio (el sentido
## de la carga). El neutral seleccionado muestra el radio de bloqueo (rojo si está tomado). Con
## comerciantes seleccionados y el cursor sobre un mercado, la ganancia esperada junto al cursor.
func _draw_rutas() -> void:
	_tip_ruta = false
	var sel := ctrl.selected_entities()
	if sel.is_empty():
		return
	var rutas := {}
	var traders: Array[SimEntity] = []
	for e in sel:
		if e.is_unit() and e.def.get("comerciante", false) and e.owner == local:
			traders.append(e)
			if e.order == O.TRADE:
				rutas[[e.trade_home, e.trade_dest, e.trade_wx, e.trade_wy]] = true
		elif e.is_building() and e.owner == local and e.def.get("mercado", false):
			for u in sim.owned(local):
				if u.alive and u.is_unit() and u.order == O.TRADE and u.trade_home == e.id:
					rutas[[u.trade_home, u.trade_dest, u.trade_wx, u.trade_wy]] = true
		elif e.is_building() and e.def.get("mercado_neutral", false):
			var r := float(int(sim.comercio.cfg.get("bloqueo", {}).get("radio", 6000))) / P + 1.5
			var tomado := sim.comercio.blocked(local, e)
			_draw_area(_shape(e.tx + 1.5, e.ty + 1.5, e.tx + 1.5, e.ty + 1.5, r), _c_enemigo() if tomado else Indicadores.tono(Palette.WEALTH), Indicadores.num("alcance", "alfa", 0.5), 0.8)
	# --- proceso/101 --- la ruta como pincelada punteada en el suelo que corre hacia el mercado propio
	var od: Dictionary = Indicadores.sec("ordenes")
	var w := float(od.get("ancho", 0.045))
	var col := Color(Indicadores.tono(Palette.team(local)), Indicadores.alfa(float(od.get("alfa", 0.6))))
	for k: Array in rutas:
		var home: SimEntity = sim.by_id.get(k[0])
		var dest: SimEntity = sim.by_id.get(k[1])
		if home == null or dest == null:
			continue
		var pts := PackedVector2Array([Vector2(dest.x / P, dest.y / P)])
		if int(k[2]) >= 0:
			pts.append(Vector2(float(k[2]) / P, float(k[3]) / P))
		pts.append(Vector2(home.x / P, home.y / P))
		tinta.linea(pts, w, col, float(od.get("punteado", 0.7)), float(od.get("corre", 0.5)))
		for i in range(1, pts.size()):
			if pts[i - 1].distance_to(pts[i]) > 3.0:
				var m: Vector2 = (pts[i - 1] + pts[i]) * 0.5
				tinta.flecha(pts[i - 1], m, float(od.get("cruz", 0.42)), w, col)
		tinta.aro(pts[0].x, pts[0].y, float(od.get("destino_r", 0.26)), w, Color(Indicadores.tono(Palette.WEALTH), col.a))
	# Ganancia esperada: comerciantes seleccionados y el cursor sobre un mercado.
	if traders.is_empty():
		return
	var hid := ctrl.pick(ctrl.mouse_pos(), true)
	var t: SimEntity = sim.by_id.get(hid)
	if t == null or sim.comercio.dest_kind(local, t) == "":
		return
	var u := traders[0]
	var home: SimEntity = sim.by_id.get(u.trade_home)
	if home == null or not home.alive or home == t:
		home = sim.comercio.nearest_own_market(local, u.x, u.y, t.id)
	if home == null:
		_tip_lines = [["Sin mercado propio: no hay ruta", Palette.UI_BAD]]
		_tip_ruta = true
		return
	var g := sim.comercio.gain(local, home, t)
	var n := sim.comercio.traders_on(local, t.id) + traders.size()
	var gs := g * sim.comercio.saturation(n) / 100
	var ms := maxi(1, sim.comercio.trip_ms(local, home, t))
	var kind := sim.comercio.dest_kind(local, t)
	var tipo: String = {"neutral": "mercado neutral", "aliado": "mercado aliado (+%d %% para el aliado)" % int(sim.comercio.cfg.get("aliado_extra_pct", 20)), "propio": "mercado propio (al %d %%)" % int(sim.comercio.cfg.get("tipo_pct", {}).get("propio", 50))}[kind]
	_tip_lines = [
		["Ruta a %s · %d casillas" % [tipo, SimComercio.octil(home, t)], Palette.UI_TEXT],
		["~%d de riqueza por viaje, ~%d por minuto cada uno" % [gs, gs * 60000 / ms], Palette.WEALTH],
	]
	if gs < g:
		_tip_lines.append(["Ruta cargada: %d comerciantes rinden %d %%" % [n, sim.comercio.saturation(n)], Palette.UI_DIM])
	if int(sim.players[local]["age"]) < 4:
		_tip_lines.append(["En la edad III rinde %d %%" % int((sim.comercio.cfg.get("edad_pct", [0, 0, 70, 100]) as Array)[2]), Palette.UI_DIM])
	_tip_ruta = true


# --- fin comercio ---


# --- fluidez 2 --- (proceso/30-fluidez/02-constructor.md)
## Huellas fantasma de lo que cayó (clic derecho de un aldeano: reconstruir) y huecos del último
## muro, marcados en rojo unos segundos.
func _draw_obras() -> void:
	var hu: Dictionary = Indicadores.sec("huella")
	var fc := Indicadores.col("huella", "fantasma", Color(0.75, 0.85, 1.0))
	for h: Dictionary in cola.huellas:
		if sim.tick > int(h["hasta"]):
			continue
		var tam: Array = sim.dp(local).edificios[h["type"]]["tam"]
		var x0 := float(h["tx"])
		var z0 := float(h["ty"])
		if not _on_screen(Vector3(x0 + tam[0] / 2.0, 0, z0 + tam[1] / 2.0)):
			continue
		var a := Indicadores.alfa(float(hu.get("fantasma_alfa", 0.45)) * (0.8 + 0.2 * sin(_time * 3.0)))
		tinta.relleno(x0, z0, x0 + tam[0], z0 + tam[1], Color(fc, a * 0.2))
		tinta.linea(PackedVector2Array([Vector2(x0, z0), Vector2(x0 + tam[0], z0), Vector2(x0 + tam[0], z0 + tam[1]), Vector2(x0, z0 + tam[1])]), float(hu.get("ancho", 0.05)), Color(fc, a), 0.0, 0.0, true)
	if Time.get_ticks_msec() < ctrl.huecos_hasta:
		var rc := Color(Construccion.color("invalido", "e8432e"), Indicadores.alfa(float(hu.get("hueco_alfa", 0.4))))
		for c: Array in ctrl.huecos:
			tinta.relleno(c[0] + 0.1, c[1] + 0.1, c[0] + 0.9, c[1] + 0.9, rc)
# --- fin fluidez 2 ---


## Recuadro de la vista previa junto al cursor (encima de la interfaz).
func _draw_tip() -> void:
	SimHilo.quieta("mundo_capa") # --- proceso/98 ---
	var lines := _tip_lines
	if lines.is_empty() or (ctrl.mode != "place" and not _tip_ruta): # --- comercio --- (la ganancia esperada)
		return
	var m := ctrl.mouse_pos() + Vector2(22, 18)
	var fs := Hud.ts(14)
	var wmax := 0.0
	for l in lines:
		wmax = maxf(wmax, _font.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var box := Rect2(m, Vector2(wmax + 16, lines.size() * (fs + 5) + 8))
	var vs := get_viewport_rect().size
	if box.end.x > vs.x - 8:
		box.position.x = m.x - 44 - box.size.x
	if box.end.y > vs.y - 8:
		box.position.y = m.y - 36 - box.size.y
	_tip.draw_rect(box, Color(0.06, 0.065, 0.075, 0.9))
	_tip.draw_rect(box, Color(1, 1, 1, 0.12), false, 1.0)
	for i in lines.size():
		_tip.draw_string(_font, box.position + Vector2(8, fs + 4 + i * (fs + 5)), lines[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, lines[i][1])


## Punto de reunión de los edificios seleccionados y orden en curso (más la cola) de las unidades
## seleccionadas. --- proceso/101 --- Pinceladas punteadas en el suelo que corren hacia el destino:
## nacen transparentes junto a la tropa, se ven enteras un momento después de la orden (o de elegir)
## y bajan a un reposo tenue; con Mayús, enteras (se está armando la cola). Tapadas por las figuras.
func _draw_orders() -> void:
	var sel := ctrl.selected_entities()
	if sel.is_empty() or sel[0].owner != local:
		_orden_t.clear()
		_sel_clave = 0
		return
	var od: Dictionary = Indicadores.sec("ordenes")
	var few := sel.size() <= MAX_CAMINOS
	# Elegir otra cosa cuenta como orden nueva: las líneas se ven enteras un momento.
	var sk := sel.size()
	for e in sel:
		sk = hash([sk, e.id])
	if sk != _sel_clave:
		_sel_clave = sk
		_orden_t.clear()
	var w := float(od.get("ancho", 0.045))
	var a_base := float(od.get("alfa", 0.6)) * (1.0 if few else float(od.get("muchas_alfa", 0.75)))
	var punt := float(od.get("punteado", 0.7))
	var corre := float(od.get("corre", 0.5))
	var ini := float(od.get("inicio", 0.15))
	var vida := float(od.get("vida_s", 1.5))
	var desv := maxf(0.01, float(od.get("desvanecer_s", 1.0)))
	var reposo := float(od.get("reposo", 0.35))
	var dr := float(od.get("destino_r", 0.26)) * (1.0 if few else float(od.get("muchas_destino_k", 0.5)))
	var mayus := Input.is_key_pressed(KEY_SHIFT)
	var c_mover := Indicadores.tono(Indicadores.col("ordenes", "mover", Palette.UI_GOOD))
	var c_am := Indicadores.tono(Indicadores.col("ordenes", "ataque_mover", Color("ff8a5c")), true)
	var c_at := Indicadores.col("ordenes", "atacar", Indicadores.tono(Palette.UI_BAD, true))
	var c_obra := Indicadores.tono(Indicadores.col("ordenes", "obra", Construccion.color("linea_obra_color", "f2c14e")))
	var c_gu := Indicadores.tono(Indicadores.col("ordenes", "guarnicion", Color(0.75, 0.85, 1.0)))
	var dots := {} # casilla del destino -> [punto (casillas), color, radio, número, cruz]
	var vivos := {}
	tinta.paso_k = 1.0 if few else 3.0 # con muchas elegidas, el relieve se muestrea menos
	for e in sel:
		if e.is_building():
			if e.rally_set and e.def.has("produce"):
				var to := Vector2(e.rally_x, e.rally_y)
				var rt: SimEntity = sim.by_id.get(e.rally_target)
				if rt != null and rt.alive and e.rally_target >= 0:
					to = Vector2(rt.x, rt.y)
				var rc := Color(Indicadores.tono(Indicadores.col("ordenes", "reunion", Palette.UI_ACCENT)), Indicadores.alfa(float(od.get("reunion_alfa", 0.6))))
				tinta.linea(PackedVector2Array([Vector2(e.x / P, e.y / P), to / P]), w, rc, punt, corre, false, ini)
				dots[Vector2i(to / P)] = [to / P, rc, dr, "", false]
			continue
		if not e.is_unit() or e.inside >= 0 or e.order == O.TRADE: # --- comercio --- la ruta la dibuja _draw_rutas
			continue
		var v: Dictionary = view.visuals.get(e.id, {})
		var np: Vector3 = (v["node"] as Node3D).position if not v.is_empty() else WorldView.to_world(e.x, e.y)
		var from := Vector2(np.x, np.z)
		var end := Vector2(-1, -1)
		var col := c_mover
		var t: SimEntity = sim.by_id.get(e.target) if e.target >= 0 else null
		match e.order:
			O.MOVE:
				end = Vector2(e.goal_x, e.goal_y)
			O.ATTACK_MOVE:
				end = Vector2(e.amove_x, e.amove_y)
				col = c_am
			O.ATTACK:
				col = c_at
			O.GATHER, O.RETURN:
				col = Indicadores.tono(Palette.RES.get(e.carry_res if e.carry_res != "" else e.gather_kind, Palette.UI_ACCENT))
				if e.order == O.RETURN:
					t = sim.by_id.get(e.aux)
			O.BUILD:
				col = c_obra # --- proceso 80 --- el color del plano
			O.GARRISON:
				col = c_gu
		# Con muchas unidades seleccionadas solo se marcan los destinos de movimiento:
		# las líneas a cada blanco o recurso serían una maraña.
		if end.x < 0 and t != null and t.alive and few:
			end = Vector2(t.x, t.y)
		var queued: Array = cola.puntos(e.id)
		var clave := hash([e.order, e.goal_x, e.goal_y, e.amove_x, e.amove_y, e.target, queued.size()])
		var rec: Array = _orden_t.get(e.id, [])
		if rec.is_empty() or rec[0] != clave:
			rec = [clave, _time]
			_orden_t[e.id] = rec
		vivos[e.id] = true
		var edad := _time - float(rec[1])
		var f := 1.0 if mayus else lerpf(1.0, reposo, clampf((edad - vida) / desv, 0.0, 1.0))
		var a := Indicadores.alfa(a_base * f)
		var last := from
		if end.x >= 0:
			var pts := PackedVector2Array([from])
			if few and e.order in [O.MOVE, O.ATTACK_MOVE, O.BUILD] and e.path_i < e.path.size(): # --- proceso 80 --- también a la obra
				for i in range(e.path_i, e.path.size()):
					pts.append(Vector2(e.path[i].x + 0.5, e.path[i].y + 0.5))
			var pe := end / P
			pts.append(pe)
			tinta.linea(pts, w, Color(col, a), punt, corre, false, ini)
			var am := e.order == O.ATTACK_MOVE # --- proceso 72 --- el destino del ataque en movimiento lleva cruz
			dots[Vector2i(pe)] = [pe, Color(col, a), dr, "", am]
			last = pe
		# Órdenes en cola (mayúsculas): siguen desde el destino actual, numeradas.
		for i in queued.size():
			var q: Array = queued[i]
			var qc := c_am if q[2] else c_mover
			if q.size() > 3 and q[3]: # --- proceso 80 --- obra en cola: el color del plano
				qc = c_obra
			var pq := Vector2(q[0] / P, q[1] / P)
			tinta.linea(PackedVector2Array([last, pq]), w * 0.8, Color(qc, a), punt, corre)
			var key := Vector2i(pq)
			if not dots.has(key) or dots[key][3] == "":
				dots[key] = [pq, Color(qc, a), float(od.get("cola_r", 0.18)), str(i + 1), false]
			last = pq
	tinta.paso_k = 1.0
	if _orden_t.size() > vivos.size():
		for id: int in _orden_t.keys():
			if not vivos.has(id):
				_orden_t.erase(id)
	var nk := Color(Palette.UI_TEXT, Indicadores.alfa(float(od.get("numero_alfa", 0.8))))
	for k in dots:
		var d: Array = dots[k]
		var p: Vector2 = d[0]
		if d[4]:
			tinta.cruz(p.x, p.y, float(od.get("cruz", 0.42)), w * 1.2, d[1])
		else:
			tinta.aro(p.x, p.y, d[2], w, d[1])
		if d[3] != "":
			_text(_gp(p.x, p.y) + Vector2(0, -7), d[3], int(od.get("numero_px", 11)), nk, true)


# --- proceso 72 --- tooltip rápido al pasar por un enemigo (data/vista_combate.json → tooltip_rapido)
var _rapido_id := -1
var _rapido_t := 0.0


## Nombre, dueño y vida del enemigo bajo el mouse, enseguida; y si tu selección le gana o le pierde.
## Se apaga cuando aparece la ficha completa (Ficha, con su retraso).
func _draw_tip_rapido() -> void:
	var td: Dictionary = EfectosCombate.cfg().get("tooltip_rapido", {})
	if not td.get("activo", true) or view == null or ctrl.mode != "" or ctrl.dragging:
		return
	if _rapido_t < float(td.get("retraso_s", 0.05)):
		return
	var e: SimEntity = sim.by_id.get(_rapido_id)
	if e == null or not e.alive or e.owner < 0 or e.owner == local or view.fog_state(e) < 1:
		return
	var hud: Variant = ctrl.hud
	if hud != null and hud.get("ficha") != null and (hud.ficha as Control).visible:
		return
	var vis := view.fog_state(e) == 2
	var fs := Hud.ts(int(td.get("tam_px", 13)))
	var team := Palette.team(e.owner)
	var nombre := str(e.def.get("nombre", e.type))
	var who := preload("res://src/game/ui/panel_comun.gd").people_name(sim, e.owner)
	var enemigo := sim.enemies(local, e.owner)
	var l2 := ("%d / %d" % [e.hp, e.hp_max]) if vis else "recuerdo"
	var l3 := ""
	var l3c := Palette.UI_DIM
	if enemigo and vis:
		var m := _ventaja(e)
		if m > 0:
			l3 = "Tu selección le gana"
			l3c = Palette.UI_GOOD
		elif m < 0:
			l3 = "Tu selección le pierde"
			l3c = Palette.UI_BAD
		elif m == 0:
			l3 = "Pelea pareja"
	var lines := [[nombre, Palette.UI_TEXT], [(who + " · " if who != "" else "") + l2, Palette.UI_DIM]]
	if l3 != "":
		lines.append([l3, l3c])
	var wmax := 0.0
	for l in lines:
		wmax = maxf(wmax, _font.get_string_size(l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	var m0 := ctrl.mouse_pos() + Vector2(18, 20)
	var box := Rect2(m0, Vector2(wmax + 22, lines.size() * (fs + 4) + 8))
	var vs := get_viewport_rect().size
	if box.end.x > vs.x - 8:
		box.position.x = m0.x - 36 - box.size.x
	if box.end.y > vs.y - 8:
		box.position.y = m0.y - 40 - box.size.y
	draw_rect(box, Color(0.06, 0.055, 0.05, 0.86))
	draw_rect(Rect2(box.position, Vector2(4, box.size.y)), team)
	draw_rect(box, Color(1, 1, 1, 0.1), false, 1.0)
	if vis and e.hp_max > 0: # la vida, también en barra
		var k := clampf(float(e.hp) / float(e.hp_max), 0.0, 1.0)
		var br := Rect2(box.position + Vector2(10, fs + 8), Vector2(box.size.x - 18, 2))
		draw_rect(br, Color(0, 0, 0, 0.5))
		draw_rect(Rect2(br.position, Vector2(br.size.x * k, 2)), team)
	for i in lines.size():
		draw_string(_font, box.position + Vector2(10, fs + 2 + i * (fs + 4) + (3 if i > 0 else 0)), lines[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, lines[i][1])


## Ventaja de lo que tenés elegido contra `t`, con los contadores y los bonos de reglas.json (los mismos
## que la ficha): 1 le gana, -1 le pierde, 0 pareja; 2 sin tropa propia elegida.
func _ventaja(t: SimEntity) -> int:
	var tab: Dictionary = sim.data.reglas.get("contadores", {})
	var bonos: Dictionary = sim.data.reglas.get("bonos", {})
	var fns := {}
	for e in ctrl.selected_entities():
		if e.owner == local and e.is_unit() and e.fn != "civil":
			fns[e.fn] = int(fns.get(e.fn, 0)) + 1
	if fns.is_empty():
		return 2
	var mia := ""
	for f: String in fns:
		if mia == "" or fns[f] > fns[mia]:
			mia = f
	var suya := "edificio" if t.is_building() else t.fn
	var pega := int((tab.get(mia, {}) as Dictionary).get(suya, 100)) + 10 * int((bonos.get(mia, {}) as Dictionary).get(suya, 0) if bonos.get(mia) is Dictionary else 0)
	var recibe := int((tab.get(suya, {}) as Dictionary).get(mia, 100)) + 10 * int((bonos.get(suya, {}) as Dictionary).get(mia, 0) if bonos.get(suya) is Dictionary else 0)
	if t.is_building():
		recibe = 100
	if pega > recibe + 10:
		return 1
	if recibe > pega + 10:
		return -1
	return 0
# --- fin proceso 72 ---


## Íconos sobre los aldeanos propios: ocioso (Zz) o lo que recolecta.
## --- proceso/130 --- (lo que delata: «íconos rosas sobre las granjas») el de lo que recolecta solo
## sobre lo elegido o bajo el mouse (o lo que trabaja en el edificio elegido), más chico y llevado al
## tono de la escena (data/interfaz.json → mundo.trabajo). El «Zz» sigue siempre.
func _draw_icons() -> void:
	var zoom_k := clampf(40.0 / cam.zoom, 0.6, 1.4)
	var show_work := cam.zoom < 55.0
	var oc: Dictionary = Overlay.mundo().get("ocioso", {}) # --- veterano ronda 5 ---
	var tr: Dictionary = Overlay.mundo().get("trabajo", {})
	var solo_elegidos := str(tr.get("modo", "todos")) == "elegidos"
	var t_px := float(tr.get("px", 15))
	var t_mezcla := float(tr.get("mezcla", 0.0))
	var t_fondo := float(tr.get("fondo_alfa", 0.5))
	var neutro := Color(str(Indicadores.cfg().get("neutro", "d6c9a8")))
	var vr := get_viewport_rect().grow(20)
	for e in sim.actives:
		if e.owner != local or e.fn != "civil" or e.inside >= 0:
			continue
		var idle := e.order == O.IDLE
		var kind := ""
		if not idle:
			if not show_work:
				continue
			if solo_elegidos and not (view.selected.has(e.id) or view.hovered == e.id or (e.target >= 0 and (view.selected.has(e.target) or view.hovered == e.target))):
				continue
			if e.order == O.GATHER or e.order == O.RETURN:
				kind = e.carry_res if e.carry_res != "" else e.gather_kind
			elif e.order == O.BUILD:
				kind = "construir"
			if kind == "":
				continue
		var v: Dictionary = view.visuals.get(e.id, {})
		if v.is_empty():
			continue
		# --- veterano ronda 5 --- el «Zz» va justo sobre la cabeza (la gente mide 0,75 casillas)
		var alto := 1.75
		if idle:
			alto = WorldView.FIGURE_H * view._unit_k + float(oc.get("sobre_cabeza", 0.14))
		var wp: Vector3 = (v["node"] as Node3D).position + Vector3(0, alto, 0)
		if cam.cam.is_position_behind(wp):
			continue
		var sp := cam.cam.unproject_position(wp)
		if not vr.has_point(sp):
			continue
		if idle:
			# --- veterano ronda 5 --- del tamaño de la cabeza y sin disco: antes, un disco de 25 px
			# sobre una persona de 33 px tapaba al aldeano (data/interfaz.json → mundo.ocioso).
			var bob := sin(_time * 4.0 + e.id) * 1.0
			var fs := maxi(6, int(round(float(oc.get("letra_px", 7)) * zoom_k)))
			var c := sp + Vector2(0, bob)
			var tw := _font.get_string_size("Zz", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			draw_string_outline(_font, c - Vector2(tw * 0.5, 0), "Zz", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(oc.get("contorno_px", 3)), Color(0.08, 0.06, 0.02, 0.85))
			draw_string(_font, c - Vector2(tw * 0.5, 0), "Zz", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Palette.UI_ACCENT)
		else:
			var s := t_px * zoom_k
			var c := sp + Vector2(0, -s * 0.5)
			draw_circle(c, s * 0.55, Color(0, 0, 0, t_fondo))
			if kind == "construir":
				_hammer(c, s, Palette.UI_ACCENT)
			else:
				Glyphs.draw(self, kind, Rect2(c - Vector2(s, s) * 0.5, Vector2(s, s)), Color(Palette.RES.get(kind, Palette.UI_TEXT)).lerp(neutro, t_mezcla))


## --- 4q --- Con Alt (la tecla de información), el ícono de la grilla de cada edificio a la
## vista flota sobre el techo: el tapyi, el campo de tiro y el cuartel tienen techos parecidos
## a la escala nueva (jugador nuevo, ronda 5). Los propios en dorado, los ajenos en su color.
func _draw_building_icons() -> void:
	var zoom_k := clampf(40.0 / cam.zoom, 0.6, 1.4)
	var vr := get_viewport_rect().grow(20)
	for e in sim.actives:
		if not e.alive or not e.is_building() or e.owner < 0 or e.def.get("camino", false) or e.def.get("linea", false) or e.def.has("fuente"):
			continue
		var v: Dictionary = view.visuals.get(e.id, {})
		if v.is_empty() or not (v["node"] as Node3D).is_visible_in_tree():
			continue
		var wp: Vector3 = (v["node"] as Node3D).position + Vector3(0, 2.4, 0)
		if cam.cam.is_position_behind(wp):
			continue
		var sp := cam.cam.unproject_position(wp)
		if not vr.has_point(sp):
			continue
		var s := 22.0 * zoom_k
		var col: Color = Palette.UI_ACCENT if e.owner == local else Palette.team(e.owner)
		draw_circle(sp, s * 0.68, Color(0, 0, 0, 0.72))
		draw_arc(sp, s * 0.68, 0.0, TAU, 24, col, 1.5)
		Glyphs.draw(self, Glyphs.resolve(e.def, e.type), Rect2(sp - Vector2(s, s) * 0.42, Vector2(s, s) * 0.84), col)


# --- ronda 6 ---
## Glifo de la función de una unidad: choque, distancia, línea, asedio, explorador o aldeano.
const ICONO_FUNCION := {"civil": "aldeano", "choque": "guerrero", "distancia": "hondero", "linea": "lancero", "explorador": "explorador", "asedio": "ariete"}


static func icono_funcion(e: SimEntity) -> String:
	return str(ICONO_FUNCION.get(e.fn, "aldeano"))


## Con Alt, la función de cada unidad a la vista flota sobre su cabeza, como el ícono de los
## edificios sobre el techo (veterano, ronda 6: «en la batalla siguen siendo dos manchas; no se ve
## quién es lancero y quién guerrero»). Las propias en dorado, las ajenas en su color.
## Tamaño y altura en data/interfaz.json → mundo.funcion_alt. Devuelve cuántas dibujó (autotest).
func _draw_unit_icons() -> int:
	var fa: Dictionary = Overlay.mundo().get("funcion_alt", {})
	var zoom_k := clampf(40.0 / cam.zoom, 0.6, float(fa.get("tope_zoom", 1.4)))
	var vr := get_viewport_rect().grow(20)
	var s := float(fa.get("px", 14)) * zoom_k
	var alto := WorldView.FIGURE_H * view._unit_k + float(fa.get("sobre_cabeza", 0.45))
	var n := 0
	for e in sim.actives:
		if not e.alive or not e.is_unit() or e.inside >= 0 or e.owner < 0:
			continue
		if e.owner != local and view.fog_state(e) < 2:
			continue
		var v: Dictionary = view.visuals.get(e.id, {})
		if v.is_empty() or not (v["node"] as Node3D).is_visible_in_tree():
			continue
		var wp: Vector3 = (v["node"] as Node3D).position + Vector3(0, alto, 0)
		if cam.cam.is_position_behind(wp):
			continue
		var sp := cam.cam.unproject_position(wp)
		if not vr.has_point(sp):
			continue
		var col: Color = Palette.UI_ACCENT if e.owner == local else Palette.team(e.owner)
		draw_circle(sp, s * 0.62, Color(0, 0, 0, 0.7))
		draw_arc(sp, s * 0.62, 0.0, TAU, 16, col, 1.2)
		Glyphs.draw(self, icono_funcion(e), Rect2(sp - Vector2(s, s) * 0.42, Vector2(s, s) * 0.84), col)
		n += 1
	return n
# --- fin ronda 6 ---


func _hammer(c: Vector2, s: float, col: Color) -> void:
	draw_line(c + Vector2(-s * 0.25, s * 0.3), c + Vector2(s * 0.15, -s * 0.1), col, maxf(1.5, s * 0.12))
	draw_rect(Rect2(c + Vector2(0.0, -s * 0.35), Vector2(s * 0.32, s * 0.2)), col)


func _draw_floats() -> void:
	for f in _floats:
		var pos: Vector3 = f["pos"]
		if cam.cam.is_position_behind(pos):
			continue
		var k: float = f["t"] / f["dur"]
		var sp := cam.cam.unproject_position(pos)
		var rise := 34.0 if f["kind"] != "age" else 26.0
		sp.y -= k * rise
		var a := 1.0 if k < 0.6 else 1.0 - (k - 0.6) / 0.4
		var size: int = f["size"]
		if f["kind"] == "age":
			size = int(size * (1.0 + 0.25 * maxf(0.0, 1.0 - f["t"] * 3.0)))
		var col: Color = f["col"]
		if f.get("fino", false): # --- proceso 72 --- el número de daño, sin el contorno grueso
			var w := _font.get_string_size(f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			draw_string_outline(_font, sp - Vector2(w * 0.5, 0), f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size, 2, Color(0, 0, 0, col.a * a * 0.55))
			draw_string(_font, sp - Vector2(w * 0.5, 0), f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(col, col.a * a))
			continue
		_text(sp, f["text"], size, Color(col, col.a * a), true)
		if f.has("icon"):
			var tw := _font.get_string_size(f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			Glyphs.draw(self, f["icon"], Rect2(sp + Vector2(tw * 0.5 + 2, -size * 0.85), Vector2(size, size)), Color(col, col.a * a))


## Texto centrado con contorno oscuro.
func _text(at: Vector2, s: String, size: int, col: Color, outline: bool) -> void:
	var w := _font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var p := at - Vector2(w * 0.5, 0)
	if outline:
		draw_string_outline(_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0, 0, 0, col.a * 0.75))
	draw_string(_font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

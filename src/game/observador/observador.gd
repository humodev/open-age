class_name Observador
extends Control
## --- modo observador (proceso/94) --- La capa del que mira y del relator, como la del AoE4:
## barra comparada arriba (de 2 a 8 jugadores, compacta para muchos), colas de producción de cada
## uno, páginas de estadísticas que se alternan, relojes de victoria grandes, contador de la
## mecánica de cada pueblo, visión (todo o la niebla de cada jugador) y ejércitos en el minimapa,
## cámara que sigue la pelea, salta a los sucesos o dirige sola (el suavizado de --cine), línea de
## tiempo con marcas, tarjetas de los jugadores y vista limpia (la tecla del modo foto, O).
##
## Va en «Mirar IA contra IA», en las repeticiones y con --observador (--observador=0 lo apaga).
## Lee la partida por ObsResumen (una pasada cada «resumen_ticks») y ObsRegistro (los sucesos);
## nunca toca la simulación. Todo lo ajustable está en data/observador.json.

const MARCO := preload("res://src/game/ui/marco_hud.gd")
const COMUN := preload("res://src/game/ui/panel_comun.gd")

var main: Node
var hud: Hud
var sim: Sim
var reg: ObsRegistro
var res: ObsResumen
var repe := false
var cfg := {}

var _modo_tira := 0
var _pagina := 0
var _ver_cola := true
var _ver_ejercitos := true
var _tarjetas_t := 0.0
var _tarjetas_fijas := false
var _vision := -1 ## -1: todo; si no, la niebla de ese jugador
var _cam_modo := "" ## "", "pelea" o "director"
var _calor := {} ## Vector2i -> [calor, suma x, suma y] (casillas)
var _foco := Vector2.ZERO
var _foco_puesto := Vector3.INF
var _dir_t := 0.0
var _dir_i := 0
var _dir_marca := -1
var _suceso_i := 0
var _leyenda := ""
var _leyenda_t := 0.0
var _redibujo := 0.0
var _perf_t := 0.0
var _orden: Array = [] ## jugadores en el orden de la barra (por equipo)

var _barra: Lienzo
var _relojes: Lienzo
var _paginas: Lienzo
var _vision_ui: Lienzo
var _linea: Lienzo
var _ejercitos: Lienzo
var _tarjetas: Lienzo
var _barra_repe: Control = null

## Lo que sobrevive a un salto de la repetición (que arma la escena de nuevo).
static var _estado := {}
static var saltando := false ## main.saltar_repeticion: la próxima escena es la misma repetición
static var dibujo_us := 0 ## µs de dibujo acumulados (para medir)


## Un lienzo dibujado a mano, con zonas que se pueden cliquear.
class Lienzo:
	extends Control
	var pintar: Callable
	var hits: Array = [] ## [Rect2, Callable, ayuda]

	func _draw() -> void:
		SimHilo.quieta("observador") # --- proceso/98 ---
		var t0 := Time.get_ticks_usec()
		hits.clear()
		pintar.call(self)
		Observador.dibujo_us += Time.get_ticks_usec() - t0

	func _gui_input(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			for h in hits:
				if (h[0] as Rect2).has_point(ev.position):
					(h[1] as Callable).call()
					accept_event()
					return

	func _get_tooltip(at: Vector2) -> String:
		for h in hits:
			if (h[0] as Rect2).has_point(at) and h.size() > 2:
				return str(h[2])
		return ""

	func _has_point(p: Vector2) -> bool:
		if mouse_filter == Control.MOUSE_FILTER_IGNORE:
			return false
		for h in hits:
			if (h[0] as Rect2).has_point(p):
				return true
		return false


## ¿Esta partida va con el observador? IA contra IA (también desde el menú), repetición o --observador.
static func activo(args: Dictionary) -> bool:
	if str(args.get("observador", "")) == "0":
		return false
	return args.has("observador") or args.has("aivai") or args.has("replay")


static func ocfg() -> Dictionary:
	return ObsRegistro.cfg()


func setup(m: Node, h: Hud, r: ObsRegistro, es_repe: bool) -> void:
	main = m
	hud = h
	sim = h.sim
	reg = r
	repe = es_repe
	cfg = ocfg()
	name = "Observador"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var datos = hud.paneles.get("datos") if hud.paneles != null else null
	res = ObsResumen.new(sim, reg, datos)
	_orden = range(sim.players.size())
	_orden.sort_custom(func(a: int, b: int) -> bool: return sim.team_of(a) < sim.team_of(b) or (sim.team_of(a) == sim.team_of(b) and a < b))
	_barra = _lienzo("Barra", _pintar_barra, true)
	_relojes = _lienzo("Relojes", _pintar_relojes, false)
	_paginas = _lienzo("Paginas", _pintar_paginas, true)
	_vision_ui = _lienzo("Vision", _pintar_vision, true)
	_linea = _lienzo("Linea", _pintar_linea, true)
	_tarjetas = _lienzo("Tarjetas", _pintar_tarjetas, false)
	if hud._mini != null:
		_ejercitos = Lienzo.new()
		_ejercitos.name = "EjercitosObservador"
		_ejercitos.pintar = _pintar_ejercitos
		_ejercitos.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_ejercitos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hud._mini.add_child(_ejercitos)
	# Lo del jugador local no va: el observador no juega (y el controlador queda apagado).
	if main.get("ctrl") != null:
		main.ctrl.enabled = false
	_ocultar_hud()
	# Lo elegido antes de saltar en la repetición; si no, las tarjetas al empezar.
	if not saltando:
		_estado.clear()
	saltando = false
	_modo_tira = int(_estado.get("tira", 0))
	_pagina = int(_estado.get("pagina", 0))
	_ver_cola = bool(_estado.get("cola", true))
	_ver_ejercitos = bool(_estado.get("ejercitos", true))
	var foco: Variant = _estado.get("ir_a", null)
	_estado.erase("ir_a")
	if foco is Vector2:
		_saltar_camara(foco)
	if sim.tick * sim.tick_ms < 10000 and not _estado.has("visto"):
		_tarjetas_t = float(cfg.get("tarjetas_s", 7))
	_estado["visto"] = true
	var v := int(_estado.get("vision", -1))
	if v >= 0:
		ver(v)
	_opciones_captura(str((main._args as Dictionary).get("obs", "")))
	res.actualizar()


## --obs=tarjetas,pagina=1,tira=2,vision=3,pelea,director,sin_tarjetas (capturas de proceso/94).
func _opciones_captura(spec: String) -> void:
	if spec == "":
		return
	for parte in spec.split(","):
		var kv := parte.split("=")
		match kv[0]:
			"tarjetas":
				_tarjetas_fijas = true
			"sin_tarjetas":
				_tarjetas_t = 0.0
			"pagina":
				_pagina = int(kv[1])
			"tira":
				_modo_tira = int(kv[1])
			"vision":
				ver.call_deferred(int(kv[1]))
			"pelea", "director":
				modo_camara.call_deferred(kv[0])


func _lienzo(nombre: String, f: Callable, clic: bool) -> Lienzo:
	var l := Lienzo.new()
	l.name = nombre
	l.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED # la faja del estandarte
	l.pintar = f
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.mouse_filter = Control.MOUSE_FILTER_STOP if clic else Control.MOUSE_FILTER_IGNORE
	l.tooltip_text = " " if clic else ""
	add_child(l)
	return l


## Las piezas del HUD que son del jugador local (y no del que mira) quedan ocultas.
func _ocultar_hud() -> void:
	for k in ["_top", "_clock", "_sel", "_card", "cola_global", "grupos", "avisos", "alertas", "cuenta", "_guardado_icono", "ordenes_capa", "_poder_barra"]:
		var c: Variant = hud.get(k)
		if c is CanvasItem and (c as CanvasItem).visible:
			(c as CanvasItem).visible = false
	if hud.paneles != null: # la barra de paneles, el puntaje y los sucesos chicos de la derecha
		for k in ["_bar", "puntaje", "sucesos"]:
			var c: Variant = hud.paneles.get(k)
			if c is CanvasItem and (c as CanvasItem).visible:
				(c as CanvasItem).visible = false
	# --- proceso/106 --- con el HUD compacto el minimapa va abajo a la derecha, donde el observador
	# pone sus páginas: para el observador vuelve abajo a la izquierda (la línea de tiempo va al lado)
	if hud._mini != null and Hud.compacto:
		hud._mini.abajo_izquierda = true
		hud._mini.aplicar_tamano()


## La barra de la repetición: las marcas van encima de su línea de tiempo.
func conectar_repeticion(barra: Control) -> void:
	_barra_repe = barra
	for b in barra.find_children("*", "Button", true, false):
		(b as Button).focus_mode = Control.FOCUS_NONE # Espacio y Tab son del observador
	var sl := barra.find_children("*", "HSlider", true, false)
	if not sl.is_empty():
		(sl[0] as Control).focus_mode = Control.FOCUS_NONE


# ---------------------------------------------------------------- Cada cuadro

func on_events(evs: Array) -> void:
	var celda := float((cfg.get("camara", {}) as Dictionary).get("calor_celda", 10))
	for ev: Dictionary in evs:
		if ev.get("t", "") == "hit":
			var b: SimEntity = sim.by_id.get(ev.get("b", -1))
			if b == null or b.owner < 0:
				continue
			var p := Vector2(b.x / 1000.0, b.y / 1000.0)
			var key := Vector2i(int(p.x / celda), int(p.y / celda))
			var c: Array = _calor.get(key, [0.0, 0.0, 0.0])
			c[0] += 1.0
			c[1] += p.x
			c[2] += p.y
			_calor[key] = c


## --- proceso/98 --- El resumen por jugador y la cámara (leen la simulación), con la simulación
## quieta: main._instantanea lo llama una vez por cuadro, con el tiempo que juntó `_process`.
var _dt := 0.0


func al_publicar(_i: Instantanea) -> void:
	if sim == null:
		return
	var delta := _dt
	_dt = 0.0
	var t0 := Time.get_ticks_usec()
	if res.vieja():
		res.actualizar()
		if _ejercitos != null:
			_ejercitos.queue_redraw()
	_camara(delta)
	# los lienzos leen la simulación al dibujarse: se redibujan acá (su _draw corre al final de
	# este cuadro, antes de la largada del hilo)
	if _tarjetas_t > 0.0:
		_tarjetas_t -= delta
		_tarjetas.queue_redraw()
	_redibujo -= delta
	if _redibujo <= 0.0:
		_redibujo = float(cfg.get("redibujo_s", 0.25))
		for l: Lienzo in [_barra, _relojes, _paginas, _vision_ui, _linea, _tarjetas]:
			l.queue_redraw()
	dibujo_us += Time.get_ticks_usec() - t0


func _process(delta: float) -> void:
	if sim == null:
		return
	_dt += delta
	_seguir_camara(delta) # --- proceso/98 (segunda parte) --- en cada cuadro, también con el hilo corriendo
	_ocultar_hud()
	if _leyenda_t > 0.0:
		_leyenda_t -= delta
	if main.get("_args") != null and (main._args as Dictionary).has("perf"):
		_perf_t += delta
		if _perf_t >= 5.0:
			_perf_t = 0.0
			print("observador: resumen %d µs (prom. %d, %d pasadas) · dibujo e interfaz %d µs por cuadro" % [res.us_ultimo, res.us_total / maxi(1, res.pasadas), res.pasadas, dibujo_us / maxi(1, Engine.get_frames_drawn())])


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or not is_visible_in_tree():
		return
	var code := k.physical_keycode
	var hecho := true
	if code >= KEY_1 and code <= KEY_8 and code - KEY_1 < sim.players.size():
		ver(code - KEY_1)
	elif _tecla(code, "vision_todo"):
		ver(-1)
	elif _tecla(code, "pagina"):
		_pagina = (_pagina + (-1 if k.shift_pressed else 1) + _paginas_cfg().size()) % maxi(1, _paginas_cfg().size())
		_estado["pagina"] = _pagina
	elif _tecla(code, "tira"):
		_modo_tira = (_modo_tira + 1) % maxi(1, _tira_modos().size())
		_estado["tira"] = _modo_tira
	elif _tecla(code, "seguir_pelea"):
		modo_camara("" if _cam_modo == "pelea" else "pelea")
	elif _tecla(code, "director"):
		modo_camara("" if _cam_modo == "director" else "director")
	elif _tecla(code, "suceso"):
		siguiente_suceso()
	elif _tecla(code, "tarjetas"):
		_tarjetas_fijas = not (_tarjetas_fijas or _tarjetas_t > 0.0)
		_tarjetas_t = 0.0
	elif _tecla(code, "produccion"):
		_ver_cola = not _ver_cola
		_estado["cola"] = _ver_cola
	elif _tecla(code, "ejercitos_minimapa"):
		_alternar_ejercitos()
	else:
		hecho = false
	if hecho:
		_redibujo = 0.0
		get_viewport().set_input_as_handled()


func _tecla(code: int, accion: String) -> bool:
	var s := str((cfg.get("teclas", {}) as Dictionary).get(accion, ""))
	return s != "" and OS.find_keycode_from_string(s) == code


func _paginas_cfg() -> Array:
	return cfg.get("paginas", [])


func _elegir_pagina(i: int) -> void:
	_pagina = i
	_estado["pagina"] = i
	_redibujo = 0.0


func _alternar_ejercitos() -> void:
	_ver_ejercitos = not _ver_ejercitos
	_estado["ejercitos"] = _ver_ejercitos
	if _ejercitos != null:
		_ejercitos.queue_redraw()
	_redibujo = 0.0


func _cerrar_tarjetas() -> void:
	_tarjetas_fijas = false
	_tarjetas_t = 0.0
	_tarjetas.queue_redraw()


# ---------------------------------------------------------------- Visión

## -1: todo a la vista; 0..7: la niebla de ese jugador (lo que él ve).
func ver(pid: int) -> void:
	var view: WorldView = main.get("view")
	if view == null:
		return
	_vision = pid
	_estado["vision"] = pid
	var con := pid >= 0
	view.local = maxi(0, pid)
	view.fog_on = con
	var mats: Array = [view.ground_mat, view.get("_water_mat")]
	mats.append_array(Vegetacion.materiales())
	for t in [view.get("_trees"), view.get("_bushes")]:
		if t is Array:
			for mmi in t:
				if mmi is GeometryInstance3D and (mmi as GeometryInstance3D).material_overlay is ShaderMaterial:
					mats.append((mmi as GeometryInstance3D).material_overlay)
	for m in mats:
		if m is ShaderMaterial:
			(m as ShaderMaterial).set_shader_parameter("fog_on", con)
	view.set("_fog_tick", -1)
	view.set("_fog_t", 0.0)
	if not con:
		# Los árboles y recursos que la niebla había escondido vuelven (la vista los esconde al
		# pasar por _render_fog, que sin niebla no corre).
		var slots: Variant = view.get("_res_slot")
		if slots is Dictionary and view.has_method("_slot_xf"):
			for id in slots:
				var slot: Array = slots[id]
				if slot.size() > 5 and int(slot[5]) != 2:
					slot[5] = 2
					view._slot_xf(slot, slot[2])
	if hud._mini != null:
		var ni: Variant = hud._mini.get("_niebla")
		if ni is CanvasItem:
			(ni as CanvasItem).queue_redraw()
	_aviso("Visión: todo" if pid < 0 else "Visión de %s" % _nombre(pid))


# ---------------------------------------------------------------- Cámara

func modo_camara(m: String) -> void:
	_cam_modo = m
	_foco = Vector2(main.cam.focus.x, main.cam.focus.z)
	_foco_puesto = Vector3.INF
	_dir_t = 0.0
	_aviso({"": "Cámara libre", "pelea": "Cámara: sigue la pelea más grande", "director": "Cámara del relator"}[m])


func _cc(k: String, d: float) -> float:
	return float((cfg.get("camara", {}) as Dictionary).get(k, d))


## La pelea más grande (calor de los golpes recientes): [lugar en casillas, calor].
func pelea_mayor() -> Array:
	var best := 0.0
	var at := Vector2(-1, -1)
	for k in _calor:
		var c: Array = _calor[k]
		if float(c[0]) > best:
			best = c[0]
			at = Vector2(c[1] / c[0], c[2] / c[0])
	return [at, best]


## --- proceso/98 (segunda parte) --- Dos mitades: `_camara` (en `al_publicar`, con la simulación
## quieta) decide adónde mirar y con qué zoom; `_seguir_camara` (en `_process`, en cada cuadro,
## también con el hilo corriendo) lleva la cámara hacia ahí sin leer la simulación.
var _cam_obj := Vector2(INF, INF) # adónde va la cámara (INF: se queda)
var _cam_zoom := -1.0 # el zoom al que va (-1: el que tenga)


func _camara(delta: float) -> void:
	var f := exp(-delta / maxf(0.05, _cc("calor_tau_s", 3.0)))
	for k in _calor.keys():
		var c: Array = _calor[k]
		c[0] *= f
		c[1] *= f
		c[2] *= f
		if float(c[0]) < 0.05:
			_calor.erase(k)
	_cam_obj = Vector2(INF, INF)
	_cam_zoom = -1.0
	if _cam_modo == "" or _soltada():
		return
	var obj := Vector2(INF, INF)
	var zoom := -1.0
	var pm := pelea_mayor()
	var hay_pelea: bool = float(pm[1]) >= _cc("pelea_minima", 6.0)
	if hay_pelea:
		obj = pm[0]
		zoom = _cc("zoom_pelea", 30.0)
	elif _cam_modo == "director":
		_dir_t -= delta
		var ult := _ultima_marca_con_lugar()
		var vigente := ult >= 0 and (sim.tick - int(reg.marcas[ult]["t"])) * sim.tick_ms < int(_cc("suceso_vigente_s", 20.0) * 1000.0)
		if vigente and ult != _dir_marca:
			_dir_marca = ult
			_dir_t = _cc("giro_s", 14.0)
			var m: Dictionary = reg.marcas[ult]
			obj = Vector2(int(m["x"]) / 1000.0, int(m["y"]) / 1000.0)
			_aviso(_texto_marca(m))
		elif _dir_t <= 0.0:
			_dir_t = _cc("giro_s", 14.0)
			for i in sim.players.size():
				_dir_i = (_dir_i + 1) % sim.players.size()
				if not sim.players[_dir_i]["defeated"]:
					break
			obj = _centro_de(_dir_i)
			zoom = _cc("zoom_base", 36.0)
			_aviso("Cámara: %s" % _nombre(_dir_i))
		else:
			obj = _foco_dir
	_foco_dir = obj if obj.x != INF else _foco
	_cam_obj = obj
	_cam_zoom = zoom


## La mano del que mira movió la cámara: vuelve a la cámara libre.
func _soltada() -> bool:
	if _cam_modo != "" and _foco_puesto != Vector3.INF and main.cam.focus.distance_to(_foco_puesto) > _cc("mano_casillas", 2.5):
		_cam_modo = ""
		_aviso("Cámara libre")
		return true
	return false


func _seguir_camara(delta: float) -> void:
	if _cam_modo == "" or main == null or main.cam == null or _soltada():
		return
	var cam: RtsCamera = main.cam
	if _cam_obj.x != INF:
		_foco = Cine.suave(_foco, _cam_obj, delta, _cc("suave_s", 0.9))
	cam.look_at_point(Vector3(_foco.x, 0, _foco.y))
	_foco_puesto = cam.focus
	if _cam_zoom > 0.0:
		var zt := float(cam.get("_zoom_target"))
		cam.set("_zoom_target", lerpf(zt, _cam_zoom, 1.0 - exp(-delta / 1.5)))


var _foco_dir := Vector2.ZERO


## Donde mirar a un jugador: su ejército si tiene (la celda con más), si no su base.
func _centro_de(pid: int) -> Vector2:
	var best := 0
	var at := Vector2(sim.bases[pid].x, sim.bases[pid].y)
	var celda := float((cfg.get("minimapa", {}) as Dictionary).get("celda", 8))
	for k: Vector2i in res.celdas:
		var v: int = (res.celdas[k] as PackedInt32Array)[pid]
		if v > best:
			best = v
			at = Vector2((k.x + 0.5) * celda, (k.y + 0.5) * celda)
	return at


func _ultima_marca_con_lugar() -> int:
	for i in range(reg.marcas.size() - 1, -1, -1):
		var m: Dictionary = reg.marcas[i]
		if int(m["x"]) >= 0 and int(m["t"]) <= sim.tick:
			return i
	return -1


## Espacio: el suceso anterior, del más nuevo al más viejo, y vuelve a empezar.
func siguiente_suceso() -> void:
	var con: Array = []
	for i in reg.marcas.size():
		var m: Dictionary = reg.marcas[i]
		if int(m["x"]) >= 0 and int(m["t"]) <= sim.tick:
			con.append(i)
	if con.is_empty():
		_aviso("Todavía no pasó nada que mirar")
		return
	_suceso_i = _suceso_i % con.size()
	var m: Dictionary = reg.marcas[con[con.size() - 1 - _suceso_i]]
	_suceso_i += 1
	_cam_modo = ""
	_saltar_camara(Vector2(int(m["x"]) / 1000.0, int(m["y"]) / 1000.0))
	_aviso(_texto_marca(m))


func _saltar_camara(p: Vector2) -> void:
	_foco = p
	main.cam.look_at_point(Vector3(p.x, 0, p.y))


## Clic en una marca de la línea de tiempo: en vivo, la cámara va; en la repetición, salta un poco
## antes de ese momento y la cámara queda ahí.
func ir_a_marca(m: Dictionary) -> void:
	var p := Vector2(int(m["x"]) / 1000.0, int(m["y"]) / 1000.0)
	if repe and main.has_method("saltar_repeticion"):
		var t := maxi(0, int(m["t"]) - int(_cc("salto_atras_s", 10.0) * 1000.0) / sim.tick_ms)
		if int(m["x"]) >= 0:
			_estado["ir_a"] = p
		main.saltar_repeticion(t)
		return
	if int(m["x"]) >= 0:
		_cam_modo = ""
		_saltar_camara(p)
	_aviso(_texto_marca(m))


func _texto_marca(m: Dictionary) -> String:
	var mc: Dictionary = (cfg.get("marcas", {}) as Dictionary).get(str(m["k"]), {})
	var quien := _nombre(int(m["p"])) if int(m["p"]) >= 0 else ""
	var extra := ""
	match str(m["k"]):
		"edad":
			extra = " %s" % Sim._roman(int(m["n"]))
		"hito", "hito_iv":
			extra = " (hacia la %s)" % Sim._roman(int(m["n"]))
		"pelea":
			extra = " · %d muertes" % int(m["n"])
		"incursion":
			extra = " · %d aldeanos" % int(m["n"])
	return "%s%s · %s%s" % [str(mc.get("nombre", m["k"])), extra, _mmss(int(m["t"]) * sim.tick_ms / 1000), (" · " + quien) if quien != "" else ""]


func _aviso(t: String) -> void:
	_leyenda = t
	_leyenda_t = 3.0
	_redibujo = 0.0


# ---------------------------------------------------------------- Ayudas de dibujo

func _nombre(pid: int) -> String:
	return Palette.TEAM_NAMES[Palette.color_idx(pid) % Palette.TEAM_NAMES.size()]


func _civ_nombre(pid: int) -> String:
	return str(sim.dp(pid).civ.get("nombre", sim.players[pid]["civ"]))


func _col(pid: int) -> Color:
	return Palette.team(pid)


func _col_txt(pid: int) -> Color:
	var c := Palette.team(pid)
	return Palette.legible(c) if Palette.claro() else c.lightened(0.25)


static func _mmss(s: int) -> String:
	return "%d:%02d" % [s / 60, s % 60]


## 950 · 4,2 k · 12 k
static func _k(v: int) -> String:
	var a := absi(v)
	if a < 1000:
		return str(v)
	if a < 10000:
		return "%s%d,%d k" % ["-" if v < 0 else "", a / 1000, (a % 1000) / 100]
	return "%s%d k" % ["-" if v < 0 else "", a / 1000]


func _txt(ci: CanvasItem, p: Vector2, t: String, tam: int, col: Color, negrita := false, ancho := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	ci.draw_string(Hud.font_b if negrita else Hud.font, p, t, al, ancho, Hud.ts(tam), col)


## La faja del pueblo como estandarte (la del menú: una vuelta del tejido repetida).
func _estandarte(ci: CanvasItem, r: Rect2, pid: int, alfa := 1.0) -> void:
	ci.draw_rect(r, Color(_col(pid), 0.85 * alfa))
	# --- proceso/121 --- el emblema del jugador a la izquierda del estandarte (el nombre se corre)
	var lado := emblema_lado(r)
	if lado > 0.0:
		Emblemas.dibujar(ci, Rect2(r.position.x + 3.0, r.position.y + (r.size.y - lado) / 2.0 - 2.0, lado, lado), Emblemas.de(pid), Color(0.96, 0.92, 0.84, alfa))
	# Un solo rectángulo repetido (no un cuadro por vuelta del tejido): son 8 estandartes en un FFA.
	var t := MenuColorido.faja_tex(str(sim.players[pid]["civ"]))
	if t == null:
		return
	var k := 6.0 / t.get_size().y
	ci.draw_set_transform(r.position + Vector2(0, r.size.y - 6), 0.0, Vector2(k, k))
	ci.draw_texture_rect(t, Rect2(0, 0, r.size.x / k, t.get_size().y), true, Color(1, 1, 1, alfa))
	ci.draw_set_transform(Vector2.ZERO)


## --- proceso/121 --- El lado del emblema en un estandarte de alto r (0: no entra).
static func emblema_lado(r: Rect2) -> float:
	var lado := minf(r.size.y - 6.0, 24.0)
	return lado if lado >= 10.0 else 0.0


func _barra_avance(ci: CanvasItem, r: Rect2, k: float, col: Color) -> void:
	ci.draw_rect(r, Palette.sombra(0.35))
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0.0, 1.0), r.size.y)), col)


func _j(pid: int) -> Dictionary:
	return res.jug[pid] if pid < res.jug.size() else {}


# ---------------------------------------------------------------- Barra de arriba

## Rectángulos de la barra: [[pid, rect del bloque, rect de la cola], …], centro y tira.
func _disposicion() -> Dictionary:
	var W := size.x
	var n := _orden.size()
	var gap := 8.0
	var out := {"bloques": [], "centro": Rect2(), "tira": Rect2(), "reloj": Rect2(), "compacto": false}
	var cola_h := 0.0
	if n == 2:
		var cw := float(cfg.get("centro_ancho_px", 300))
		var bw := minf(780.0, (W - cw - 4 * gap) / 2.0)
		var h := 116.0
		cola_h = 46.0 if _ver_cola else 0.0
		var x0 := W / 2.0 - cw / 2.0 - gap - bw
		out["bloques"] = [[_orden[0], Rect2(x0, 8, bw, h), Rect2(x0, 8 + h + 4, bw, cola_h)], [_orden[1], Rect2(W / 2.0 + cw / 2.0 + gap, 8, bw, h), Rect2(W / 2.0 + cw / 2.0 + gap, 8 + h + 4, bw, cola_h)]]
		out["centro"] = Rect2(W / 2.0 - cw / 2.0, 8, cw, h)
		out["fondo"] = 8 + h + 4 + cola_h
		return out
	out["compacto"] = true
	var bw := minf(300.0, (W - 24.0 - gap * (n - 1)) / n)
	var h := 112.0
	cola_h = 32.0 if _ver_cola else 0.0
	var total := bw * n + gap * (n - 1)
	var x := (W - total) / 2.0
	var bl: Array = []
	for i in n:
		bl.append([_orden[i], Rect2(x, 8, bw, h), Rect2(x, 8 + h + 3, bw, cola_h)])
		x += bw + gap
	out["bloques"] = bl
	var y := 8 + h + 3 + cola_h + 4
	out["reloj"] = Rect2((W - total) / 2.0, y, 150, 30)
	out["tira"] = Rect2((W - total) / 2.0 + 158, y, total - 158, 30)
	out["fondo"] = y + 30
	return out


func _pintar_barra(ci: Lienzo) -> void:
	if res.jug.is_empty():
		return
	var d := _disposicion()
	for b: Array in d["bloques"]:
		if d["compacto"]:
			_bloque_compacto(ci, int(b[0]), b[1])
		else:
			_bloque(ci, int(b[0]), b[1])
		if _ver_cola:
			_cola(ci, int(b[0]), b[2], d["compacto"])
	if d["compacto"]:
		_reloj_chico(ci, d["reloj"])
		_tira(ci, d["tira"], true)
	else:
		_centro(ci, d["centro"])
	# Leyenda de la cámara y de la visión (debajo, al centro)
	if _leyenda_t > 0.0 and _leyenda != "":
		var w := 520.0
		var r := Rect2((size.x - w) / 2.0, float(d["fondo"]) + 6, w, 28)
		var a := clampf(_leyenda_t, 0.0, 1.0)
		ci.draw_rect(r, Palette.pastilla(0.85 * a))
		_txt(ci, r.position + Vector2(0, 20), _leyenda, 14, Color(Palette.UI_TEXT, a), true, w, HORIZONTAL_ALIGNMENT_CENTER)


func _bloque(ci: Lienzo, pid: int, r: Rect2) -> void:
	var j := _j(pid)
	MARCO.panel(ci, r, [], true, true, true)
	var x := r.position.x + 12
	var y := r.position.y
	var w := r.size.x - 24
	# Estandarte: color del jugador y la faja de su pueblo; nombre, pueblo y edad con el hito en obra.
	var ban := Rect2(r.position.x + 4, y + 4, r.size.x - 8, 30)
	_estandarte(ci, ban, pid)
	var xe := x + emblema_lado(ban) # --- proceso/121 ---
	_txt(ci, Vector2(xe, y + 25), _nombre(pid), 17, Palette.UI_SOBRE, true)
	_txt(ci, Vector2(xe + 86, y + 25), _civ_nombre(pid), 15, Color(Palette.UI_SOBRE, 0.92))
	ci.hits.append([ban, func() -> void: _saltar_camara(_centro_de(pid)), "Clic: la cámara va a %s" % _nombre(pid)])
	var edad := "Edad %s" % Sim._roman(int(j.get("age", 1)))
	var oh: Dictionary = j.get("obra_hito", {})
	if not oh.is_empty():
		var br := Rect2(ban.end.x - 150, y + 12, 120, 10)
		_barra_avance(ci, br, float(oh["pct"]), Palette.UI_SOBRE)
		_txt(ci, Vector2(br.position.x - 120, y + 25), "%s → %s" % [edad, Sim._roman(int(oh["edad"]))], 14, Palette.UI_SOBRE, true, 112, HORIZONTAL_ALIGNMENT_RIGHT)
		_txt(ci, Vector2(br.end.x + 4, y + 25), "%d%%" % int(float(oh["pct"]) * 100), 12, Palette.UI_SOBRE, true)
	else:
		_txt(ci, Vector2(ban.position.x, y + 25), edad, 16, Palette.UI_SOBRE, true, ban.size.x - 10, HORIZONTAL_ALIGNMENT_RIGHT)
	# Recursos con el ingreso por minuto y los aldeanos de cada uno.
	y += 40
	var rr: Dictionary = j.get("res", {})
	var dd := sim.dp(pid)
	var prop_w := 120.0 if dd.has_mod("recurso_propio") else 0.0
	var cw := (w - prop_w) / 4.0
	for i in Sim.RES_KINDS.size():
		var k: String = Sim.RES_KINDS[i]
		var cx := x + i * cw
		Glyphs.draw(ci, k, Rect2(cx, y + 4, 24, 24), Palette.RES[k])
		_txt(ci, Vector2(cx + 28, y + 17), str(int(rr.get(k, 0))), 17, Palette.UI_TEXT, true)
		var rate := int((j.get("rate", {}) as Dictionary).get(k, 0))
		_txt(ci, Vector2(cx + 28, y + 33), "+%d/min" % rate if rate >= 0 else "%d/min" % rate, 12, Palette.UI_GOOD if rate > 0 and not Palette.claro() else Palette.UI_DIM)
		var nv := int((j.get("vill_res", {}) as Dictionary).get(k, 0))
		var pr := Rect2(cx + cw - 50, y + 6, 42, 22)
		MARCO.pastilla(ci, pr, Palette.RES[k], nv > 0)
		Glyphs.draw(ci, "aldeano", Rect2(pr.position.x + 3, pr.position.y + 3, 14, 16), Palette.UI_TEXT if nv > 0 else Palette.UI_DIM)
		_txt(ci, Vector2(pr.position.x, pr.position.y + 17), str(nv), 14, Palette.UI_TEXT if nv > 0 else Palette.UI_DIM, nv > 0, pr.size.x - 5, HORIZONTAL_ALIGNMENT_RIGHT)
	if prop_w > 0.0:
		var rp: Dictionary = dd.mod("recurso_propio")
		var col := Color(rp.get("color", "#cccccc"))
		var cx := x + 4 * cw
		Glyphs.draw(ci, str(rp.get("icono", "riqueza")), Rect2(cx + 4, y + 4, 24, 24), col)
		var cap := int(sim.players[pid].get("tope_" + str(rp["clave"]), 0))
		_txt(ci, Vector2(cx + 32, y + 17), str(int(rr.get(str(rp["clave"]), 0))), 17, Palette.legible(col) if Palette.claro() else col.lightened(0.3), true)
		_txt(ci, Vector2(cx + 32, y + 33), ("/%d " % cap if cap > 0 else "") + str(rp.get("nombre", "")), 12, Palette.UI_DIM)
	# Aldeanos, ociosos, militares, población, valor del ejército y la mecánica del pueblo.
	y += 42
	MARCO.divisor(ci, Vector2(x, y - 3), Vector2(x + w, y - 3))
	var cx2 := x
	Glyphs.draw(ci, "aldeano", Rect2(cx2, y + 2, 20, 22), Palette.UI_TEXT)
	_txt(ci, Vector2(cx2 + 24, y + 19), str(int(j.get("vill", 0))), 17, Palette.UI_TEXT, true)
	var oc := int(j.get("ociosos", 0))
	if oc > 0:
		_txt(ci, Vector2(cx2 + 56, y + 19), "%d ociosos" % oc, 12, Palette.UI_BAD)
	cx2 += 130
	Glyphs.draw(ci, "guerrero", Rect2(cx2, y + 2, 20, 22), Palette.UI_TEXT)
	_txt(ci, Vector2(cx2 + 24, y + 19), str(int(j.get("mil", 0))), 17, Palette.UI_TEXT, true)
	_txt(ci, Vector2(cx2 + 60, y + 19), "ejército %s" % _k(int(j.get("ejercito", 0))), 13, Palette.UI_DIM)
	cx2 += 190
	Glyphs.draw(ci, "pob", Rect2(cx2, y + 2, 20, 22), Palette.UI_DIM)
	_txt(ci, Vector2(cx2 + 24, y + 19), "%d/%d" % [int(j.get("pop", 0)), int(j.get("pop_cap", 0))], 14, Palette.UI_TEXT)
	cx2 += 96
	for m: Array in j.get("mec", []):
		if cx2 > x + w - 60:
			break
		Glyphs.draw(ci, str(m[2]), Rect2(cx2, y + 3, 20, 20), Palette.UI_ACCENT)
		var t := "%s %s" % [m[0], m[1]]
		_txt(ci, Vector2(cx2 + 23, y + 19), t, 13, Palette.UI_TEXT, true, x + w - cx2 - 23)
		cx2 += 30 + Hud.font_b.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13)).x
	if bool(j.get("defeated", false)):
		ci.draw_rect(r, Palette.sombra(0.55))
		_txt(ci, Vector2(r.position.x, r.position.y + r.size.y / 2.0 + 10), "DERROTADO", 22, Palette.UI_BAD, true, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)


func _bloque_compacto(ci: Lienzo, pid: int, r: Rect2) -> void:
	var j := _j(pid)
	MARCO.panel(ci, r, [], false, true, true)
	var x := r.position.x + 7
	var y := r.position.y
	var w := r.size.x - 14
	var ban := Rect2(r.position.x + 3, y + 3, r.size.x - 6, 24)
	_estandarte(ci, ban, pid)
	ci.hits.append([ban, func() -> void: _saltar_camara(_centro_de(pid)), "%s · %s\nClic: la cámara va" % [_nombre(pid), _civ_nombre(pid)]])
	var xe := x + emblema_lado(ban) # --- proceso/121 ---
	_txt(ci, Vector2(xe, y + 20), _nombre(pid), 13, Palette.UI_SOBRE, true)
	_txt(ci, Vector2(xe + 58, y + 20), _civ_nombre(pid), 11, Color(Palette.UI_SOBRE, 0.9), false, w - 90 - (xe - x))
	var oh: Dictionary = j.get("obra_hito", {})
	var edad := Sim._roman(int(j.get("age", 1)))
	_txt(ci, Vector2(x, y + 20), edad + (("→" + Sim._roman(int(oh["edad"]))) if not oh.is_empty() else ""), 13, Palette.UI_SOBRE, true, w, HORIZONTAL_ALIGNMENT_RIGHT)
	if not oh.is_empty():
		_barra_avance(ci, Rect2(ban.position.x, ban.end.y - 3, ban.size.x, 3), float(oh["pct"]), Palette.UI_ACCENT)
	y += 30
	var cw := w / 4.0
	var rr: Dictionary = j.get("res", {})
	for i in Sim.RES_KINDS.size():
		var k: String = Sim.RES_KINDS[i]
		var cx := x + i * cw
		Glyphs.draw(ci, k, Rect2(cx, y + 2, 14, 14), Palette.RES[k])
		var nv := int((j.get("vill_res", {}) as Dictionary).get(k, 0))
		_txt(ci, Vector2(cx + 16, y + 13), str(nv), 10, Palette.UI_DIM)
		_txt(ci, Vector2(cx, y + 28), _k(int(rr.get(k, 0))), 13, Palette.UI_TEXT, true, cw - 2)
		var rate := int((j.get("rate", {}) as Dictionary).get(k, 0))
		_txt(ci, Vector2(cx, y + 40), "+%d" % rate if rate >= 0 else str(rate), 10, Palette.UI_DIM, false, cw - 2)
	y += 44
	MARCO.divisor(ci, Vector2(x, y - 1), Vector2(x + w, y - 1))
	Glyphs.draw(ci, "aldeano", Rect2(x, y + 2, 14, 16), Palette.UI_TEXT)
	var oc := int(j.get("ociosos", 0))
	_txt(ci, Vector2(x + 16, y + 15), str(int(j.get("vill", 0))) + (" (%d)" % oc if oc > 0 else ""), 12, Palette.UI_BAD if oc > 2 else Palette.UI_TEXT, true)
	Glyphs.draw(ci, "guerrero", Rect2(x + w * 0.38, y + 2, 14, 16), Palette.UI_TEXT)
	_txt(ci, Vector2(x + w * 0.38 + 16, y + 15), str(int(j.get("mil", 0))), 12, Palette.UI_TEXT, true)
	_txt(ci, Vector2(x, y + 15), _k(int(j.get("ejercito", 0))), 12, Palette.UI_DIM, false, w, HORIZONTAL_ALIGNMENT_RIGHT)
	y += 19
	var mec: Array = j.get("mec", [])
	if not mec.is_empty():
		var m: Array = mec[0]
		Glyphs.draw(ci, str(m[2]), Rect2(x, y + 1, 13, 13), Palette.UI_ACCENT)
		var t := "%s %s" % [m[0], m[1]]
		if mec.size() > 1:
			t += " · %s %s" % [mec[1][0], mec[1][1]]
		_txt(ci, Vector2(x + 16, y + 12), t, 11, Palette.UI_TEXT, false, w - 16)
	if bool(j.get("defeated", false)):
		ci.draw_rect(r, Palette.sombra(0.55))
		_txt(ci, Vector2(r.position.x, r.position.y + r.size.y / 2.0 + 8), "DERROTADO", 16, Palette.UI_BAD, true, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)


## Colas de producción: lo que entrena, investiga o levanta (hitos primero), con tiempo.
func _cola(ci: Lienzo, pid: int, r: Rect2, compacto: bool) -> void:
	var cola: Array = _j(pid).get("cola", [])
	if r.size.y <= 0.0:
		return
	MARCO.panel(ci, r, [], false, false, true)
	var s := r.size.y - 8
	var paso := s + (34.0 if not compacto else 4.0)
	var x := r.position.x + 6
	var maxn := int(cfg.get("cola_max_compacto" if compacto else "cola_max", 6))
	var n := 0
	for it: Dictionary in cola:
		if n >= maxn or x + s > r.end.x - 4:
			break
		var c := Rect2(x, r.position.y + 4, s, s)
		var obra := bool(it.get("obra", false))
		MARCO.casilla_vacia(ci, c)
		if obra:
			ci.draw_rect(c, Color(Palette.UI_ACCENT, 0.9), false, 2.0)
		Glyphs.draw(ci, str(it["icono"]), c.grow(-4), Palette.UI_ACCENT if bool(it["tec"]) or obra else Palette.UI_TEXT)
		_barra_avance(ci, Rect2(c.position.x + 2, c.end.y - 4, c.size.x - 4, 3), float(it["pct"]), Palette.UI_ACCENT)
		if int(it["n"]) > 1:
			_txt(ci, c.position + Vector2(0, 11), str(it["n"]), 10, Palette.UI_ACCENT, true, c.size.x - 2, HORIZONTAL_ALIGNMENT_RIGHT)
		var resta := int(it["resta_s"])
		if not compacto:
			_txt(ci, Vector2(c.end.x + 3, c.position.y + s * 0.5 + 5), _mmss(resta) if resta >= 0 else "%d%%" % int(float(it["pct"]) * 100), 12, Palette.UI_TEXT if obra else Palette.UI_DIM, obra)
		var nombre := str(it.get("nombre", it["item"]))
		var p := Vector2(int(it["x"]) / 1000.0, int(it["y"]) / 1000.0)
		ci.hits.append([c, func() -> void: _saltar_camara(p), "%s · %d %%%s" % [nombre.trim_prefix("@"), int(float(it["pct"]) * 100), (" · %s" % _mmss(resta)) if resta >= 0 else ""]])
		x += paso
		n += 1
	if cola.size() > n:
		_txt(ci, Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 5), "+%d" % (cola.size() - n), 11, Palette.UI_DIM, true, r.size.x - 6, HORIZONTAL_ALIGNMENT_RIGHT)
	elif cola.is_empty():
		_txt(ci, Vector2(r.position.x + 8, r.position.y + r.size.y * 0.5 + 5), "Sin producción", 11, Palette.UI_DIM)


func _valor_tira(pid: int) -> int:
	var j := _j(pid)
	match _modo_tira_clave():
		"poder": # --- proceso/131 --- de la instantánea (PoderPartida, modo completo)
			return int((_poder().get("jugadores", {}) as Dictionary).get(pid, {}).get("total", 0))
		"ejercito":
			return int(j.get("ejercito", 0))
		"economia":
			return int(j.get("rate_total", 0))
	return int(j.get("puntaje", 0))


func _modo_tira_clave() -> String:
	var modos := _tira_modos()
	return str(modos[_modo_tira % modos.size()])


## --- proceso/131 --- Los modos de la tira; sin la cuenta del poder (apagada en Opciones o todavía
## sin medir), sin «poder».
func _tira_modos() -> Array:
	var modos: Array = (cfg.get("tira_modos", ["puntaje"]) as Array).duplicate()
	if _poder().is_empty():
		modos.erase("poder")
	return modos if not modos.is_empty() else ["puntaje"]


## --- proceso/131 --- La última cuenta del poder (de la instantánea), o vacío.
func _poder() -> Dictionary:
	var i: Instantanea = main.get("inst") if main != null else null
	if i == null or not Opciones.poder_observador:
		return {}
	return i.poder if str(i.poder.get("modo", "")) == "completo" else {}


## --- proceso/131 --- La causa del poder en palabras, con el nombre del que va arriba.
func _causa_poder() -> String:
	var p := _poder()
	if p.is_empty():
		return ""
	var t := str(p.get("causa", ""))
	var lid := int(p.get("lider", -1))
	return t % _nombre(lid) if lid >= 0 and t.contains("%s") else t


func _cambiar_tira() -> void:
	_modo_tira = (_modo_tira + 1) % maxi(1, _tira_modos().size())
	_estado["tira"] = _modo_tira
	_redibujo = 0.0


## Tira y afloja: la parte de cada jugador (o equipo) de lo que se mide.
func _tira(ci: Lienzo, r: Rect2, con_rotulo: bool) -> void:
	var nombre := str((cfg.get("tira_nombres", {}) as Dictionary).get(_modo_tira_clave(), _modo_tira_clave()))
	var br := r
	if con_rotulo:
		MARCO.panel(ci, r, [], false, false, true)
		br = r.grow_individual(-8, -8, -8, -8)
	if con_rotulo:
		_txt(ci, Vector2(br.position.x, br.position.y + 11), nombre, 12, Palette.UI_DIM, true)
		br = br.grow_individual(-130, 0, 0, 0)
	var tot := 0
	for pid in _orden:
		tot += maxi(0, _valor_tira(pid))
	var x := br.position.x
	for pid in _orden:
		var v := maxi(0, _valor_tira(pid))
		var w := br.size.x * (float(v) / tot if tot > 0 else 1.0 / _orden.size())
		ci.draw_rect(Rect2(x, br.position.y, w, br.size.y), _col(pid))
		if w > 40:
			_txt(ci, Vector2(x, br.position.y + br.size.y - 3), _k(v), 11, Palette.UI_SOBRE, true, w, HORIZONTAL_ALIGNMENT_CENTER)
		x += w
	var causa := _causa_poder() if _modo_tira_clave() == "poder" else "" # --- proceso/131 ---
	ci.hits.append([r, _cambiar_tira, "Tira y afloja: %s%s\nClic o %s: cambiar (poder, puntaje, ejército, economía)" % [nombre, ("\n" + causa) if causa != "" else "", str((cfg.get("teclas", {}) as Dictionary).get("tira", "T"))]])


func _reloj_chico(ci: Lienzo, r: Rect2) -> void:
	MARCO.panel(ci, r, [], false, false, true)
	var t := _mmss(sim.tick * sim.tick_ms / 1000)
	var sp: float = main.speed
	if sp != 1.0:
		t = "×%s  %s" % [str(sp), t]
	_txt(ci, Vector2(r.position.x, r.position.y + 22), t, 18, Palette.UI_TEXT, true, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)


## El centro del 1 contra 1: reloj, aldeanos contra aldeanos, militares contra militares y la tira.
func _centro(ci: Lienzo, r: Rect2) -> void:
	MARCO.panel(ci, r, [], true, true, true)
	var a: int = _orden[0]
	var b: int = _orden[1]
	var ja := _j(a)
	var jb := _j(b)
	var t := _mmss(sim.tick * sim.tick_ms / 1000)
	var sp: float = main.speed
	_txt(ci, Vector2(r.position.x, r.position.y + 32), t, 28, Palette.UI_TEXT, true, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	if sp != 1.0:
		_txt(ci, Vector2(r.position.x, r.position.y + 32), "×%s " % str(sp), 13, Palette.UI_DIM, false, r.size.x - 8, HORIZONTAL_ALIGNMENT_RIGHT)
	var filas := [["aldeano", int(ja.get("vill", 0)), int(jb.get("vill", 0))], ["guerrero", int(ja.get("mil", 0)), int(jb.get("mil", 0))]]
	var y := r.position.y + 38
	for f in filas:
		var cx := r.position.x + r.size.x / 2.0
		Glyphs.draw(ci, str(f[0]), Rect2(cx - 9, y + 1, 18, 19), Palette.UI_DIM)
		_txt(ci, Vector2(r.position.x + 12, y + 17), str(f[1]), 18, _col_txt(a), true, r.size.x / 2.0 - 30, HORIZONTAL_ALIGNMENT_RIGHT)
		_txt(ci, Vector2(cx + 18, y + 17), str(f[2]), 18, _col_txt(b), true)
		y += 21
	var rot := str((cfg.get("tira_nombres", {}) as Dictionary).get(_modo_tira_clave(), ""))
	if _modo_tira_clave() == "poder" and _causa_poder() != "": # --- proceso/131 --- la causa en palabras
		rot = _causa_poder()
	_txt(ci, Vector2(r.position.x, r.end.y - 22), rot, 11, Palette.UI_DIM, false, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	_tira(ci, Rect2(r.position.x + 10, r.end.y - 18, r.size.x - 20, 12), false)


# ---------------------------------------------------------------- Relojes de victoria

## [título, segundos (-1 sin cuenta), avance 0..1, color], los más urgentes primero.
func relojes() -> Array:
	var out: Array = []
	var rc: Dictionary = cfg.get("relojes", {})
	var holder := CuentaGrande.sites_holder(sim)
	if holder >= 0 and not sim._opts.get("sitios_sin_victoria", false):
		var vs := int(sim.data.reglas["sitios"]["victoria_ms"]) / 1000
		var left := CuentaGrande.sites_left_s(sim, holder)
		out.append(["SITIOS SAGRADOS · %s LOS TIENE TODOS" % _nombre(holder).to_upper(), left, 1.0 - float(left) / maxi(1, vs), _col(holder)])
	for p in sim.players:
		var pid := int(p["id"])
		var wl := sim.wonder_left_s(pid)
		if wl >= 0:
			out.append(["MARAVILLA EN PIE · %s" % _nombre(pid).to_upper(), wl, -1.0, _col(pid)])
	var wb := CuentaGrande.wonder_in_works(sim)
	if wb != null:
		out.append(["MARAVILLA EN OBRA · %s" % _nombre(wb.owner).to_upper(), CuentaGrande.works_left_s(sim, wb), float(wb.progress) / maxi(1, wb.build_time), _col(wb.owner)])
	# C-142 c: a los jugadores no se les anuncia el hito de la IV; el observador sí lo ve.
	if bool(rc.get("hito_iv", true)):
		for j: Dictionary in res.jug:
			var oh: Dictionary = j.get("obra_hito", {})
			if not oh.is_empty() and int(oh["edad"]) >= 4:
				out.append(["HITO DE LA IV · %s · %s" % [_nombre(int(j["id"])).to_upper(), str(oh["nombre"]).to_upper()], int(oh["resta_s"]), float(oh["pct"]), _col(int(j["id"]))])
	if not sim._opts.get("hitos_sin_victoria", false):
		for pid in sim.players.size():
			if sim.players[pid]["defeated"]:
				continue
			var caidos := int(reg.st[pid]["hitos_caidos"])
			if caidos < int(rc.get("hitos_caidos_desde", 1)):
				continue
			var vivos := 0
			for id in reg._hitos:
				if int(reg._hitos[id]) == pid:
					vivos += 1
			out.append(["HITOS DE %s: CAYERON %d DE %d" % [_nombre(pid).to_upper(), caidos, caidos + vivos], -1, float(caidos) / maxi(1, caidos + vivos), _col(pid)])
	var tl := CuentaGrande.time_left_s(sim)
	if tl >= 0 and (bool(rc.get("tiempo_siempre", true)) or tl <= CuentaGrande.AVISO_TIEMPO_S):
		var lid := CuentaGrande.leader(sim)
		out.append(["TIEMPO LÍMITE · %s" % ("GANA %s" % _nombre(lid).to_upper() if lid >= 0 else "EMPATE ARRIBA"), tl, -1.0, _col(lid) if lid >= 0 else Palette.UI_DIM])
	return out


func _pintar_relojes(ci: Lienzo) -> void:
	if res.jug.is_empty():
		return
	var rel := relojes()
	if rel.is_empty():
		return
	var d := _disposicion()
	var w := 560.0
	var y := float(d["fondo"]) + 40.0
	for i in mini(3, rel.size()):
		var c: Array = rel[i]
		var r := Rect2((size.x - w) / 2.0, y, w, 54)
		MARCO.panel(ci, r, [], i == 0, true, true)
		ci.draw_rect(Rect2(r.position + Vector2(4, 4), Vector2(8, r.size.y - 8)), c[3])
		_txt(ci, r.position + Vector2(22, 22), str(c[0]), 15, Palette.UI_TEXT, true, w - 150)
		if int(c[1]) >= 0:
			_txt(ci, Vector2(r.position.x, r.position.y + 38), _mmss(int(c[1])), 30, Palette.legible(c[3]) if Palette.claro() else (c[3] as Color).lightened(0.3), true, w - 16, HORIZONTAL_ALIGNMENT_RIGHT)
		if float(c[2]) >= 0.0:
			_barra_avance(ci, Rect2(r.position.x + 22, r.position.y + 34, w - 160, 8), float(c[2]), c[3])
		y += 60


# ---------------------------------------------------------------- Páginas de estadísticas

func _valor_col(pid: int, col: String) -> Array:
	var j := _j(pid)
	var st: Dictionary = reg.st[pid]
	var datos = res.datos
	match col:
		"recolectado":
			return [int(j.get("recolectado", 0)), _k(int(j.get("recolectado", 0)))]
		"ingreso":
			return [int(j.get("rate_total", 0)), _k(int(j.get("rate_total", 0)))]
		"ocioso_s":
			var s := int(st["ocioso_ms"]) / 1000
			return [-s, _mmss(s)]
		"aldeanos_muertos":
			return [-int(st["aldeanos_muertos"]), str(st["aldeanos_muertos"])]
		"comercio":
			return [int(j.get("comercio", 0)), _k(int(j.get("comercio", 0)))]
		"bajas":
			return [int(j.get("bajas", 0)), str(j.get("bajas", 0))]
		"muertes":
			return [-int(j.get("muertes", 0)), str(j.get("muertes", 0))]
		"valor_destruido":
			return [int(st["valor_destruido"]), _k(int(st["valor_destruido"]))]
		"valor_perdido":
			return [-int(st["valor_perdido"]), _k(int(st["valor_perdido"]))]
		"ejercito":
			return [int(j.get("ejercito", 0)), _k(int(j.get("ejercito", 0)))]
		"edad_ii", "edad_iii", "edad_iv":
			var e := {"edad_ii": 2, "edad_iii": 3, "edad_iv": 4}[col] as int
			var t := -1
			for m: Dictionary in reg.marcas: # las marcas vienen también en la repetición
				if str(m["k"]) == "edad" and int(m["p"]) == pid and int(m["n"]) == e:
					t = int(m["t"]) * sim.tick_ms / 1000
					break
			if t < 0 and datos != null:
				t = datos.age_time(pid, e)
			if t < 0 and int(j.get("age", 1)) >= e:
				return [-999998, "✓"] # llegó antes de que el observador mirara
			return [-t if t >= 0 else -999999, _mmss(t) if t >= 0 else "—"]
		"mejoras":
			return [int(j.get("techs", 0)), str(j.get("techs", 0))]
		"sitios":
			return [int(j.get("sitios", 0)), "%d/%d · %d" % [int(j.get("sitios", 0)), int(j.get("sitios_total", 0)), int(st["sitios_tomados"])]]
		"puntaje":
			return [int(j.get("puntaje", 0)), _k(int(j.get("puntaje", 0)))]
	return [0, ""]


func _pintar_paginas(ci: Lienzo) -> void:
	if res.jug.is_empty():
		return
	var pags := _paginas_cfg()
	if pags.is_empty():
		return
	var pg: Dictionary = pags[_pagina % pags.size()]
	var cols: Array = pg.get("columnas", [])
	var n := _orden.size()
	var fila := 24.0 if n > 4 else 28.0
	var cwd := 92.0
	var w := _ancho_paginas() - 16.0
	var h := 34.0 + fila * (n + 1) + 36.0
	w += 16.0
	var r := Rect2(size.x - w - 24, size.y - h - (84.0 if repe else 14.0), w, h) # en la repetición, encima de su barra
	MARCO.panel(ci, r, [], true, true)
	# Pestañas
	var x := r.position.x + 10
	for i in pags.size():
		var nombre := str(pags[i].get("nombre", pags[i].get("id", "")))
		var tw := Hud.font_b.get_string_size(nombre, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13)).x + 20
		var tr := Rect2(x, r.position.y + 6, tw, 24)
		MARCO.pastilla(ci, tr, Palette.UI_ACCENT, i == _pagina % pags.size())
		_txt(ci, Vector2(tr.position.x, tr.position.y + 17), nombre, 13, Palette.UI_TEXT if i == _pagina % pags.size() else Palette.UI_DIM, true, tw, HORIZONTAL_ALIGNMENT_CENTER)
		var elegir := func() -> void: _elegir_pagina(i)
		ci.hits.append([tr, elegir, "Página %s (%s: la siguiente)" % [nombre, str((cfg.get("teclas", {}) as Dictionary).get("pagina", "Tab"))]])
		x += tw + 6
	# Cabecera
	var y := r.position.y + 34 + fila - 8
	var nombres: Dictionary = cfg.get("columnas", {})
	for c in cols.size():
		_txt(ci, Vector2(r.position.x + 150 + c * cwd, y), str(nombres.get(cols[c], cols[c])), 11, Palette.UI_DIM, true, cwd - 4, HORIZONTAL_ALIGNMENT_RIGHT)
	# El mejor de cada columna, resaltado (lo que el relator lee en voz alta).
	var mejor: Array = []
	for c in cols:
		var b := -(1 << 40)
		for pid in _orden:
			b = maxi(b, int(_valor_col(pid, c)[0]))
		mejor.append(b)
	for pid in _orden:
		y += fila
		ci.draw_rect(Rect2(r.position.x + 10, y - fila + 8, 6, fila - 6), _col(pid))
		_txt(ci, Vector2(r.position.x + 22, y), _nombre(pid), 13, _col_txt(pid), true, 56)
		_txt(ci, Vector2(r.position.x + 78, y), _civ_nombre(pid), 11, Palette.UI_DIM, false, 70)
		for c in cols.size():
			var v := _valor_col(pid, cols[c])
			var top := int(v[0]) == int(mejor[c]) and n > 1
			_txt(ci, Vector2(r.position.x + 150 + c * cwd, y), str(v[1]), 13, Palette.UI_ACCENT if top and not Palette.claro() else (Palette.legible(Palette.UI_ACCENT) if top else Palette.UI_TEXT), top, cwd - 4, HORIZONTAL_ALIGNMENT_RIGHT)
	ci.draw_multiline_string(Hud.font, Vector2(r.position.x + 10, r.end.y - 22), _leyenda_teclas(), HORIZONTAL_ALIGNMENT_LEFT, w - 20, Hud.ts(10), 2, Palette.UI_DIM)


## Ancho del panel de estadísticas de la página actual (la línea de tiempo en vivo termina antes).
func _ancho_paginas() -> float:
	var pags := _paginas_cfg()
	if pags.is_empty():
		return 0.0
	return 150.0 + (pags[_pagina % pags.size()].get("columnas", []) as Array).size() * 92.0 + 16.0


func _leyenda_teclas() -> String:
	var t: Dictionary = cfg.get("teclas", {})
	return "%s página · %s tira · 0–%d visión · %s pelea · %s relator · %s sucesos · %s colas · %s tarjetas · %s vista limpia" % [t.get("pagina", "Tab"), t.get("tira", "T"), sim.players.size(), t.get("seguir_pelea", "F"), t.get("director", "C"), t.get("suceso", "Space").replace("Space", "Espacio"), t.get("produccion", "Q"), t.get("tarjetas", "P"), Teclas.texto("modo_foto")]


# ---------------------------------------------------------------- Visión y minimapa

func _pintar_vision(ci: Lienzo) -> void:
	if hud._mini == null or not hud._mini.visible:
		return
	var mr := Rect2(hud._mini.position, hud._mini.size)
	var n := sim.players.size()
	var bw := 30.0
	var x := mr.position.x
	var y := mr.position.y - 34
	var fondo := Rect2(x, y, (n + 1) * (bw + 4) + 4 + 34, 30)
	MARCO.panel(ci, fondo, [], false, false, true)
	x += 4
	var r0 := Rect2(x, y + 3, bw + 8, 24)
	MARCO.pastilla(ci, r0, Palette.UI_ACCENT, _vision < 0)
	_txt(ci, Vector2(r0.position.x, r0.position.y + 17), "Todo", 11, Palette.UI_TEXT, _vision < 0, r0.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	ci.hits.append([r0, func() -> void: ver(-1), "Ver todo (0)"])
	x += bw + 12
	for pid in n:
		var r := Rect2(x, y + 3, bw, 24)
		ci.draw_rect(r, Color(_col(pid), 0.95 if _vision == pid else 0.45))
		if _vision == pid:
			ci.draw_rect(r.grow(1), Palette.UI_ACCENT, false, 2.0)
		_txt(ci, Vector2(r.position.x, r.position.y + 17), str(pid + 1), 13, Palette.UI_SOBRE, true, bw, HORIZONTAL_ALIGNMENT_CENTER)
		var p := pid
		ci.hits.append([r, func() -> void: ver(p), "Lo que ve %s (%d)" % [_nombre(pid), pid + 1]])
		x += bw + 4
	var re := Rect2(x + 2, y + 3, 28, 24)
	MARCO.pastilla(ci, re, Palette.UI_BAD, _ver_ejercitos)
	Glyphs.draw(ci, "guerrero", re.grow(-4), Palette.UI_TEXT if _ver_ejercitos else Palette.UI_DIM)
	ci.hits.append([re, _alternar_ejercitos, "Fuerza de los ejércitos en el minimapa (%s)" % str((cfg.get("teclas", {}) as Dictionary).get("ejercitos_minimapa", "M"))])


## Fuerza de los ejércitos en el minimapa: un círculo por celda y jugador, del tamaño del valor.
func _pintar_ejercitos(ci: Lienzo) -> void:
	if not _ver_ejercitos or hud._mini == null:
		return
	var mc: Dictionary = cfg.get("minimapa", {})
	var celda := float(mc.get("celda", 8))
	var rmin := float(mc.get("radio_min_px", 3.0))
	var kr := float(mc.get("radio_por_raiz", 0.22))
	var alfa := float(mc.get("alfa", 0.45))
	var xf: Transform2D = hud._mini._xf()
	for k: Vector2i in res.celdas:
		var arr: PackedInt32Array = res.celdas[k]
		var c := xf * Vector2((k.x + 0.5) * celda, (k.y + 0.5) * celda)
		for pid in arr.size():
			if arr[pid] <= 0:
				continue
			if _vision >= 0 and sim.enemies(_vision, pid) and not _visible_para(_vision, k, celda):
				continue
			var rr := maxf(rmin, sqrt(float(arr[pid])) * kr)
			ci.draw_circle(c, rr, Color(_col(pid), alfa))
			ci.draw_arc(c, rr, 0.0, TAU, 20, Color(_col(pid).darkened(0.3), minf(1.0, alfa + 0.35)), 1.0, true)


func _visible_para(pid: int, k: Vector2i, celda: float) -> bool:
	return sim.fog.state(pid, int((k.x + 0.5) * celda), int((k.y + 0.5) * celda)) == 2


# ---------------------------------------------------------------- Línea de tiempo

## Las marcas sobre una línea de `total` ticks dibujada en `r` (la del observador en vivo o la
## barra de la repetición).
func _marcas_en(ci: Lienzo, r: Rect2, total: int) -> void:
	var mcfg: Dictionary = cfg.get("marcas", {})
	var ultimo_x := -100.0
	for m: Dictionary in reg.marcas:
		var t := int(m["t"])
		if t > total:
			continue
		var x := r.position.x + r.size.x * float(t) / maxi(1, total)
		var c: Dictionary = mcfg.get(str(m["k"]), {})
		var col := Color(str(c.get("color", "e3b23c")))
		var pid := int(m["p"])
		var big := str(m["k"]) in ["pelea", "hito_iv", "hito_cae", "maravilla", "victoria"]
		var s := 16.0 if big else 12.0
		var y := r.position.y + (0.0 if x - ultimo_x > 10.0 else -8.0)
		ultimo_x = x
		var mr := Rect2(x - s / 2.0, y + (r.size.y - s) / 2.0, s, s)
		ci.draw_circle(mr.get_center(), s * 0.55, Color(_col(pid), 0.9) if pid >= 0 else Palette.pastilla(0.9))
		Glyphs.draw(ci, str(c.get("icono", "info")), mr.grow(-2), col.lightened(0.3) if not Palette.claro() else Palette.UI_SOBRE)
		var mm := m
		ci.hits.append([mr.grow(2), func() -> void: ir_a_marca(mm), _texto_marca(m) + ("\nClic: ir (salta un poco antes)" if repe else "\nClic: la cámara va")])


func _pintar_linea(ci: Lienzo) -> void:
	if res.jug.is_empty():
		return
	if repe and _barra_repe != null:
		# Encima de la barra de la repetición, alineada con su línea.
		var sl := _barra_repe.find_children("*", "HSlider", true, false)
		if sl.is_empty():
			return
		var s: Control = sl[0]
		var gr := s.get_global_rect()
		var pos := gr.position - get_global_rect().position
		var r := Rect2(pos.x, _barra_repe.get_global_rect().position.y - get_global_rect().position.y - 30, gr.size.x, 26)
		var total := int(_barra_repe.get("total"))
		ci.draw_rect(Rect2(r.position.x - 6, r.position.y - 2, r.size.x + 12, r.size.y + 4), Palette.pastilla(0.55))
		var xt := r.position.x + r.size.x * float(sim.tick) / maxi(1, total)
		ci.draw_line(Vector2(xt, r.position.y), Vector2(xt, r.end.y), Palette.UI_ACCENT, 2.0)
		_marcas_en(ci, r, total)
		return
	# En vivo: de 0 a ahora (al menos 5 minutos de largo).
	var x0 := (hud._mini.position.x + hud._mini.size.x + 16.0) if hud._mini != null else 16.0
	var x1 := size.x - _ancho_paginas() - 40.0
	var w := minf(900.0, x1 - x0)
	var r := Rect2(x0 + (x1 - x0 - w) / 2.0, size.y - 52, w, 40)
	MARCO.panel(ci, r, [], false, true, true)
	var total := maxi(sim.tick, 300000 / sim.tick_ms)
	var tr := Rect2(r.position.x + 64, r.position.y + 7, r.size.x - 80, 26)
	_txt(ci, Vector2(r.position.x + 8, r.position.y + 25), _mmss(sim.tick * sim.tick_ms / 1000), 14, Palette.UI_TEXT, true)
	ci.draw_line(Vector2(tr.position.x, tr.get_center().y), Vector2(tr.end.x, tr.get_center().y), Palette.filete(0.5), 2.0)
	var xt := tr.position.x + tr.size.x * float(sim.tick) / total
	ci.draw_line(Vector2(tr.position.x, tr.get_center().y), Vector2(xt, tr.get_center().y), Palette.UI_ACCENT, 3.0)
	# Minutos
	var mins := total * sim.tick_ms / 60000
	var paso := 1 if mins <= 10 else (5 if mins <= 50 else 10)
	for mi in range(0, mins + 1, paso):
		var x := tr.position.x + tr.size.x * float(mi * 60000 / sim.tick_ms) / total
		ci.draw_line(Vector2(x, tr.end.y - 4), Vector2(x, tr.end.y), Palette.filete(0.6), 1.0)
	_marcas_en(ci, tr, total)


# ---------------------------------------------------------------- Tarjetas de los jugadores

func _pintar_tarjetas(ci: Lienzo) -> void:
	var vis := _tarjetas_fijas or _tarjetas_t > 0.0
	ci.mouse_filter = Control.MOUSE_FILTER_STOP if vis else Control.MOUSE_FILTER_IGNORE
	if not vis:
		return
	var a := clampf(_tarjetas_t, 0.0, 1.0) if not _tarjetas_fijas else 1.0
	var n := _orden.size()
	var por_fila := mini(n, 4)
	var filas := (n + por_fila - 1) / por_fila
	var cw := 250.0 if n <= 4 else 220.0
	var ch := 300.0 if filas == 1 else 250.0
	var gap := 14.0
	var total_w := por_fila * cw + (por_fila - 1) * gap
	var total_h := filas * ch + (filas - 1) * gap
	var y0 := (size.y - total_h) / 2.0
	ci.draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35 * a))
	var meta: Dictionary = main.get("_replay_meta") if main.get("_replay_meta") is Dictionary else {}
	var ia: Dictionary = meta.get("ia_cfg", {})
	for i in n:
		var pid: int = _orden[i]
		var fi := i / por_fila
		var co := i % por_fila
		var en_fila := mini(por_fila, n - fi * por_fila)
		var x0 := (size.x - (en_fila * cw + (en_fila - 1) * gap)) / 2.0
		var r := Rect2(x0 + co * (cw + gap), y0 + fi * (ch + gap), cw, ch)
		MARCO.panel(ci, r, [], true, true)
		_estandarte(ci, Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8, 34)), pid, a)
		_txt(ci, r.position + Vector2(14 + emblema_lado(Rect2(0, 0, 1, 34)), 28), _nombre(pid), 18, Color(Palette.UI_SOBRE, a), true) # --- proceso/121 --- después del emblema
		if sim.players.size() > 2:
			_txt(ci, r.position + Vector2(0, 28), "Equipo %d" % (sim.team_of(pid) + 1), 12, Color(Palette.UI_SOBRE, a), false, r.size.x - 12, HORIZONTAL_ALIGNMENT_RIGHT)
		var civ := str(sim.players[pid]["civ"])
		var em := FichaPueblo.emblema(civ)
		var es := 84.0 if ch > 260 else 64.0
		if em != null:
			ci.draw_texture_rect(em, Rect2(r.position.x + (cw - es) / 2.0, r.position.y + 46, es, es), false, Color(1, 1, 1, a))
		var y := r.position.y + 54 + es
		_txt(ci, Vector2(r.position.x, y + 14), _civ_nombre(pid), 20, Color(Palette.UI_TEXT, a), true, cw, HORIZONTAL_ALIGNMENT_CENTER)
		var frase := str(sim.dp(pid).civ.get("frase", ""))
		if frase != "":
			ci.draw_multiline_string(Hud.font, Vector2(r.position.x + 14, y + 36), frase, HORIZONTAL_ALIGNMENT_CENTER, cw - 28, Hud.ts(12), 3, Color(Palette.UI_DIM, a))
		var c: Dictionary = ia.get(str(pid), {})
		var linea := "Persona"
		if not c.is_empty():
			linea = "IA · %s · %s" % [_estilo_nombre(str(c.get("estilo", ""))), str((cfg.get("dificultades", {}) as Dictionary).get(str(c.get("dificultad", "normal")), c.get("dificultad", "")))]
		_txt(ci, Vector2(r.position.x, r.end.y - 16), linea, 13, Color(Palette.UI_TEXT, a), true, cw, HORIZONTAL_ALIGNMENT_CENTER)
	ci.hits.append([Rect2(Vector2.ZERO, size), _cerrar_tarjetas, "Clic: cerrar las tarjetas (%s)" % str((cfg.get("teclas", {}) as Dictionary).get("tarjetas", "P"))])


func _estilo_nombre(k: String) -> String:
	var est: Dictionary = sim.data.reglas.get("estilos_ia", {})
	if est.has(k):
		return str(est[k].get("nombre", k))
	if k == "":
		return "Normal"
	return k.capitalize()

class_name Hud
extends Control
## Interfaz de partida (docs/07-arte-y-ui.md). Se construye por código.

const O := SimEntity.Order
const SLOT := 62.0
const GAP := 6.0
const Colocacion := preload("res://src/game/ui/mundo_colocacion.gd") # --- obra --- (aura del hito)
const MARCO := preload("res://src/game/ui/marco_hud.gd") # --- interfaz como AoE4 --- (proceso/67)

static var font: Font
static var font_b: Font
## --- proceso/106 --- Disposición compacta (de fábrica, como el AoE4): una sola banda abajo con
## los recursos a la izquierda y la selección al lado, la grilla chica junto al minimapa sin marco
## abajo a la derecha y arriba solo una tira fina. false: el «HUD clásico» (Opciones). Lo fija setup.
static var compacto := true


## --- proceso/106 --- Lado de cada casilla de la grilla y hueco entre ellas (62 y 6 en el clásico).
static func slot() -> float:
	return MARCO.num("casilla", SLOT, "grilla_hud")


static func gap() -> float:
	return MARCO.num("hueco", GAP, "grilla_hud")

var main: Node
var sim: Sim
var ctrl: Controller
var cam: RtsCamera
var local: int

var _top: Control
var _clock: Control
var _poder_barra: BarraPoder # --- proceso/131 --- «¿voy ganando?»
var _guardado_icono: Control # --- ronda 9 ---
var _guardado_t := 0.0
var _sel: Control
var _card: Control
var _mini: Minimap
var _tip: Control
var _menu: PanelContainer
var _end: PanelContainer
var _end_title: Label
var _end_body: Label
var _blockers: Array[Control] = []
var _objectives: Control
var _dialog: PanelContainer
var _dialog_who: Label
var _dialog_text: Label
var _dialog_queue: Array[Dictionary] = []
var _dialog_t := 0.0
# --- ficha ---
var ficha: Ficha
# --- fin ficha ---
# --- paneles --- (src/game/ui/panel_partida.gd)
const PANELES := preload("res://src/game/ui/panel_partida.gd")
var paneles: Control
# --- fin paneles ---
var panel_base: Control # --- fluidez 6 ---
# --- mundo ---
const MundoCapa := preload("res://src/game/ui/mundo_capa.gd")
var _mundo: Control # información sobre el mundo 3D (src/game/ui/mundo_capa.gd)
# --- fin mundo ---
# --- avisos --- (src/game/ui/avisos.gd y grupos.gd)
const AVISOS := preload("res://src/game/ui/avisos.gd")
const GRUPOS := preload("res://src/game/ui/grupos.gd")
var avisos: Control
var grupos: Control
var _pob_estado := "" # "", "llena" o "excedida": para avisar una sola vez por cambio
# --- aprender --- (proceso/23-como-aoe4/03-aprender-a-jugar.md)
const CONSEJOS := preload("res://src/game/ui/consejos.gd")
const REGISTRO_GUIA := preload("res://src/game/ui/registro_guia.gd")
const HOJA_ATAJOS := preload("res://src/game/ui/hoja_atajos.gd") # --- atajos --- (4q)
var consejos: Node # avisos que enseñan
var atajos_hoja: Control # --- atajos --- (4q) hoja de atajos de una pantalla
var cuenta: Control # cuenta regresiva grande (sitios sagrados y misiones)
var guia: Control # la Guía (G): lecciones en toda partida y registro en campañas
var _guia_cfg := {}
## --- proceso/116 --- IA contra IA, observador o repetición: nadie juega desde este lado, así que
## la Guía no se abre (ni sola ni con una tecla suelta) y su botón no aparece (en proceso/110
## apareció abierta tapando la partida del minuto 30). Lo pone main al armar la escena.
var espectador := false
# --- fin aprender ---
# --- fin avisos ---
var alertas: Control # --- fluidez 4 --- ataques por zona y tipo, recursos y granjas (ui/alertas.gd)
# --- cursores ---
const CURSORES := preload("res://src/game/ui/cursores.gd")
var cursores: Node
# --- fin cursores ---
# --- órdenes --- (proceso/23, parte B: cola global, bengalas y frases de la IA aliada)
const COLA_GLOBAL := preload("res://src/game/ui/cola_global.gd")
const ORDENES_CAPA := preload("res://src/game/ui/ordenes_capa.gd")
var cola_global: Control
var ordenes_capa: Control
# --- fin órdenes ---


static func load_fonts() -> void:
	if font != null:
		return
	font = load("res://assets/fonts/FiraSans-Regular.ttf")
	font_b = load("res://assets/fonts/FiraSans-SemiBold.ttf")


# --- texto grande --- (proceso/46; data/interfaz.json → texto_grande)
static var _tg_factor := -1.0
static var _tg_tope := 0

## Tamaño de letra de la interfaz: `n` tal cual, o agrandado si está la opción «Texto grande»
## (Opciones.texto_grande). Crece por factor_pct sin pasar de tope_px; lo que ya es tan grande
## como el tope no cambia.
static func ts(n: int) -> int:
	if not Opciones.texto_grande:
		return n
	if _tg_factor < 0.0:
		var all: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
		var tg: Dictionary = (all as Dictionary).get("texto_grande", {}) if all is Dictionary else {}
		_tg_factor = float(tg.get("factor_pct", 100)) / 100.0
		_tg_tope = int(tg.get("tope_px", 0))
	if n >= _tg_tope:
		return n
	return mini(_tg_tope, roundi(n * _tg_factor))
# --- fin texto grande ---


func setup(m: Node, s: Sim, c: Controller, camera: RtsCamera, local_player: int) -> void:
	load_fonts()
	main = m
	sim = s
	ctrl = c
	cam = camera
	local = local_player
	Hud.REGISTRO_GUIA.pueblo = s.dp(local_player) # --- proceso 91 --- {construir:tipo} en los textos
	# --- menú colorido --- (proceso/80) la partida va con el tema de hud_estilo.tema_hud («claro»
	# por defecto desde proceso/91; --tema_hud=oscuro para probar el de antes). El menú pone el claro después.
	var th := Opciones.tema_hud_efectivo() # --- proceso 91 --- (C-133 b) claro por defecto; Opciones → Interfaz
	compacto = Opciones.disposicion_hud_efectiva() != "clasica" # --- proceso/106 ---
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tema_hud="):
			th = a.split("=")[1]
		if a.begins_with("--hud="): # --- proceso/106 --- --hud=clasico|compacto (capturas y pruebas)
			compacto = not a.split("=")[1].begins_with("clasic")
		if a.begins_with("--colores_grilla="): # --- proceso/106 --- --colores_grilla=edad|categoria
			EstadoCasilla.por_categoria = a.split("=")[1] != "edad"
	Palette.tema(th)
	# --- interfaz pintada --- (proceso/68) la faja del HUD es la del pueblo del jugador
	MARCO.set_pueblo(str(sim.players[local]["civ"]) if local >= 0 and local < sim.players.size() else "")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = _make_theme()

	var overlay := Overlay.new()
	overlay.setup(sim, ctrl, cam)
	add_child(overlay)

	_top = TopBar.new()
	_top.hud = self
	_top.position = Vector2(12, 10)
	_top.size = Vector2(760, 54) # --- órdenes --- (ancho según el contenido: _process)
	add_child(_top)
	_blockers.append(_top)

	_clock = ClockBar.new()
	_clock.hud = self
	_anchor(_clock, Vector2(1, 0), Rect2(-342, 10, 330, 76))
	if compacto: # --- proceso/106 --- la tira fina de arriba a la izquierda (el ancho, según el texto)
		_anchor(_clock, Vector2(0, 0), Rect2(0, 0, 360, MARCO.num("alto", 30, "reloj")))
	add_child(_clock)
	_blockers.append(_clock)
	# --- ronda 9 --- El autoguardado es un ícono discreto en la esquina del reloj, no un mensaje.
	_guardado_icono = Control.new()
	_anchor(_guardado_icono, Vector2(1, 0), Rect2(-38, 60, 18, 18))
	if compacto: # --- proceso/106 --- debajo de la tira
		_anchor(_guardado_icono, Vector2(0, 0), Rect2(8, MARCO.num("alto", 30, "reloj") + 6, 18, 18))
	_guardado_icono.tooltip_text = "Autoguardado"
	_guardado_icono.mouse_filter = Control.MOUSE_FILTER_PASS
	_guardado_icono.visible = false
	_guardado_icono.draw.connect(_dibujar_guardado)
	add_child(_guardado_icono)
	# --- proceso/131 --- «¿Voy ganando?»: la barra fina del poder comparado, bajo el reloj
	_poder_barra = BarraPoder.new()
	_poder_barra.name = "BarraPoder"
	_poder_barra.hud = self
	var pb: Dictionary = PoderPartida.cfg().get("barra", {})
	var pw := float(pb.get("ancho_px", 168)) + 26.0
	_anchor(_poder_barra, Vector2(1, 0), Rect2(-342 + 330 - pw, 90, pw, 16))
	if compacto: # a la derecha del ícono del autoguardado, debajo de la tira
		_anchor(_poder_barra, Vector2(0, 0), Rect2(30, MARCO.num("alto", 30, "reloj") + 7, pw, 16))
	_poder_barra.visible = false
	add_child(_poder_barra)

	_mini = Minimap.new()
	_mini.setup(sim, cam, ctrl, local)
	_anchor(_mini, Vector2(0, 1), Rect2(12, -262, 250, 250))
	_mini.aplicar_tamano() # --- fluidez 4 --- (tamaño elegido: data/interfaz.json → minimapa)
	add_child(_mini)
	_blockers.append(_mini)
	# --- mundo ---
	_mundo = MundoCapa.new()
	add_child(_mundo)
	move_child(_mundo, overlay.get_index() + 1)
	_mundo.setup(sim, ctrl, cam, _mini)
	# --- fin mundo ---

	# --- interfaz como AoE4 --- (proceso/67) La selección y la grilla forman una banda pegada al
	# borde de abajo, del mismo alto y centrada sin pisar el minimapa (_place_band).
	_sel = SelectionPanel.new()
	_sel.hud = self
	add_child(_sel)
	_blockers.append(_sel)

	_card = CommandCard.new() # después: queda encima de la sombra de la selección
	_card.hud = self
	add_child(_card)
	_blockers.append(_card)
	_place_band()
	# --- fin interfaz como AoE4 ---

	if sim.scenario != null:
		_objectives = ObjectivesPanel.new()
		_objectives.hud = self
		_objectives.position = Vector2(8, MARCO.num("alto", 30, "reloj") + 44) if compacto else Vector2(12, 66) # --- proceso/106 ---
		_objectives.size = Vector2(440, 40)
		add_child(_objectives)
		_build_dialog()

	_tip = Tooltip.new()
	_tip.hud = self
	_tip.visible = false
	add_child(_tip)
	# --- ficha ---
	ficha = Ficha.new()
	ficha.setup(self)
	add_child(ficha)
	# --- fin ficha ---

	# --- avisos --- (pila de avisos con fondo y tipo, en lugar del renglón suelto)
	avisos = AVISOS.new()
	_anchor(avisos, Vector2(0.5, 0), Rect2(-300, 74, 600, 260))
	avisos.hacia_arriba = compacto # --- proceso/106 --- abajo a la derecha, hacia arriba
	add_child(avisos)
	grupos = GRUPOS.new()
	grupos.hud = self
	add_child(grupos)
	_place_groups()
	# --- fin avisos ---
	# --- fluidez 4 ---
	alertas = preload("res://src/game/ui/alertas.gd").new()
	add_child(alertas)
	alertas.setup(self)
	# --- fin fluidez 4 ---
	# --- órdenes ---
	ordenes_capa = ORDENES_CAPA.new()
	ordenes_capa.hud = self
	add_child(ordenes_capa)
	move_child(ordenes_capa, _mundo.get_index() + 1)
	_mini.set("ordenes", ordenes_capa)
	cola_global = COLA_GLOBAL.new()
	cola_global.hud = self
	add_child(cola_global)
	_place_top()
	# --- fin órdenes ---
	# --- aprender ---
	cuenta = CuentaGrande.new()
	cuenta.sim = sim
	cuenta.local = local
	_anchor(cuenta, Vector2(0.5, 0), Rect2(-190, 8, 380, 66))
	add_child(cuenta)
	consejos = CONSEJOS.new()
	consejos.setup(self)
	add_child(consejos)
	Opciones.aplicar_aprendizaje(_aprendizaje_auto()) # --- ronda 8 ---
	atajos_hoja = HOJA_ATAJOS.new() # --- atajos --- (4q)
	add_child(atajos_hoja)
	atajos_hoja.setup(self)
	_blockers.append_array(atajos_hoja.blockers())
	# --- aprendizaje 36 --- la Guía (G) está en toda partida: lecciones siempre, registro en campañas
	guia = REGISTRO_GUIA.new()
	add_child(guia)
	guia.setup(self)
	_blockers.append_array(guia.blockers())
	if sim.scenario != null:
		_guia_cfg = (JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json")) as Dictionary).get("guia", {})
	# --- fin aprender ---
	# --- cursores ---
	cursores = CURSORES.new()
	add_child(cursores)
	ctrl.cursores = cursores
	# --- fin cursores ---

	# --- fluidez 6 --- «Guardar partida» y «Cargar partida» en la pausa (src/game/guardado.gd)
	var pausa: Array = [["Reanudar", func() -> void: toggle_menu()], ["Cómo se juega (%s)" % Teclas.texto("ayuda"), func() -> void: _toggle_help()], ["Atajos de teclado (%s)" % Teclas.texto("atajos"), func() -> void: _abrir_atajos()], ["Opciones", func() -> void: _options.visible = true], ["Nueva partida", func() -> void: main.restart()], ["Menú principal", func() -> void: main.to_menu()], ["Salir", func() -> void: main.salir()]]
	if main.puede_guardar():
		pausa.insert(1, ["Guardar partida", func() -> void: _guardar()])
		pausa.insert(2, ["Cargar partida", func() -> void: Guardado.dialogo(self, "Cargar partida", Guardado.DIR_PARTIDAS, func(p: String) -> void: main._start({"cargar": p}))])
	_menu = _make_dialog("Pausa", "", pausa)
	# --- fin fluidez 6 ---
	_build_options()
	_build_help()
	_end = _make_dialog("", "", [["Seguir mirando", func() -> void: _end.visible = false], ["Nueva partida", func() -> void: main.restart()], ["Menú principal", func() -> void: main.to_menu()], ["Salir", func() -> void: main.salir()]])
	_end_title = _end.get_meta("title")
	_end_body = _end.get_meta("body")
	# --- paneles ---
	paneles = PANELES.new()
	paneles.setup(self)
	# Los diálogos (pausa, opciones, ayuda, fin) van por encima de los paneles (F5–F9).
	for d in [_menu, _options, _help, _end]:
		if d != null and d.get_parent() == self:
			move_child(d, -1)
	# --- fin paneles ---
	# --- fluidez 6 --- panel «Mi base» (src/game/panel_base.gd)
	panel_base = PanelBase.new()
	panel_base.setup(self)
	move_child(panel_base, paneles.get_index() + 1)
	# --- fin fluidez 6 ---


# --- fluidez 6 ---
func _guardar() -> void:
	var path: String = main.guardar_partida("partida")
	toggle_menu()
	notify("Partida guardada" if path != "" else "No se pudo guardar la partida", 3.0)
# --- fin fluidez 6 ---


## Ancla un control a un punto relativo de la pantalla con márgenes fijos.
static func _anchor(c: Control, at: Vector2, r: Rect2) -> void:
	c.anchor_left = at.x
	c.anchor_right = at.x
	c.anchor_top = at.y
	c.anchor_bottom = at.y
	c.offset_left = r.position.x
	c.offset_top = r.position.y
	c.offset_right = r.position.x + r.size.x
	c.offset_bottom = r.position.y + r.size.y


func _build_dialog() -> void:
	_dialog = PanelContainer.new()
	var sb := panel_box(10)
	sb.bg_color = Palette.fondo_hud(0.94) # --- proceso 91 ---
	sb.border_color = Color(Palette.UI_ACCENT, 0.35)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 16
	_dialog.add_theme_stylebox_override("panel", sb)
	_anchor(_dialog, Vector2(0.5, 0), Rect2(-420, 140, 840, 10))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	_dialog.add_child(vb)
	_dialog_who = Label.new()
	_dialog_who.add_theme_font_override("font", font_b)
	_dialog_who.add_theme_font_size_override("font_size", Hud.ts(17))
	_dialog_who.add_theme_color_override("font_color", Palette.UI_ACCENT)
	vb.add_child(_dialog_who)
	_dialog_text = Label.new()
	_dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialog_text.custom_minimum_size = Vector2(796, 0)
	_dialog_text.add_theme_font_size_override("font_size", Hud.ts(18))
	vb.add_child(_dialog_text)
	_dialog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialog.visible = false
	add_child(_dialog)


## --- ronda 9 --- El cuadro de la Guía va arriba (debajo de los avisos) salvo que tape a tus
## unidades: entonces baja, encima del panel de la selección. Cambia solo si del otro lado tapa
## menos (así no salta de un lado al otro con cada paso de un aldeano).
var _dialog_abajo := false

func _place_dialog() -> void:
	var h := _dialog.size.y
	var arriba := maxf(140.0, 74.0 + avisos.alto_usado() + 10.0)
	var piso := size.y - 24.0
	if _sel != null and _sel.visible:
		piso = _sel.get_global_rect().position.y - 40.0
	var abajo := maxf(arriba, piso - h)
	var x := size.x * 0.5 - 420.0
	var n_arriba := _propias_en(Rect2(x, arriba, 840.0, h).grow(24.0))
	var n_abajo := _propias_en(Rect2(x, abajo, 840.0, h).grow(24.0))
	if _dialog_abajo and n_arriba < n_abajo:
		_dialog_abajo = false
	elif not _dialog_abajo and n_abajo < n_arriba:
		_dialog_abajo = true
	_dialog.offset_top = abajo if _dialog_abajo else arriba
	_dialog.offset_bottom = _dialog.offset_top + 10.0


## Unidades propias que se ven dentro de `r` (en pantalla).
func _propias_en(r: Rect2) -> int:
	if ctrl == null or ctrl.cam == null:
		return 0
	var c: Camera3D = ctrl.cam.cam
	var n := 0
	for e in sim.actives:
		if e.alive and e.owner == local and e.is_unit() and e.inside < 0:
			var wp := WorldView.to_world(e.x, e.y, 0.4)
			if not c.is_position_behind(wp) and r.has_point(c.unproject_position(wp)):
				n += 1
	return n


func _next_dialog() -> void:
	if _dialog_queue.is_empty():
		_dialog.visible = false
		return
	var d: Dictionary = _dialog_queue.pop_front()
	_dialog_who.text = d.get("quien", "")
	_dialog_text.text = d.get("texto", "")
	_dialog.visible = true
	_dialog.reset_size()
	# --- aprender --- (más tiempo para leer; data/interfaz.json → guia, y G los relee)
	_dialog_t = clampf(String(d.get("texto", "")).length() / float(_guia_cfg.get("letras_por_s", 11)), float(_guia_cfg.get("min_s", 7.0)), float(_guia_cfg.get("max_s", 22.0)))
	# --- fin aprender ---


## --- ronda 9 --- La Guía está hablando (o tiene mensajes en espera) o, en el tutorial, tiene un
## paso abierto: un objetivo principal activo que no es de cuidar algo. Los consejos genéricos
## esperan (data/interfaz.json → guia.calla_consejos_misiones).
func guia_ocupada() -> bool:
	if _dialog != null and (_dialog.visible or not _dialog_queue.is_empty()):
		return true
	var sc = sim.scenario if sim != null else null
	if sc == null:
		return false
	var mid := String(sc.mission.get("id", ""))
	var calla := false
	for pre in _guia_cfg.get("calla_consejos_misiones", []):
		calla = calla or mid.begins_with(String(pre))
	if not calla:
		return false
	for o: Dictionary in sc.objectives:
		if o.get("estado", "") == "activo" and not bool(o.get("secundario", false)) and String(o.get("tipo", "")) != "proteger":
			return true
	return false


func blocks(m: Vector2) -> bool:
	if _menu.visible or _end.visible or (_options != null and _options.visible) or (_help != null and _help.visible):
		return true
	for c in _blockers:
		if c.is_visible_in_tree() and c.get_global_rect().has_point(m): # --- avisos --- (lo oculto no tapa)
			if c == _mini and not _mini.tapa(m - _mini.global_position): # --- proceso/106 --- fuera del rombo, el mundo
				continue
			return true
	# --- avisos ---
	for c in [avisos, grupos, cola_global]: # --- órdenes --- (la cola global)
		if c != null and c.is_visible_in_tree() and c._has_point(m - c.global_position):
			return true
	# --- fin avisos ---
	return false


# --- avisos ---
## Aviso del momento. `tipo`: "ataque", "decision", "hito" o "info"; `lugar` (Vector3) lo vuelve
## saltable con Espacio. `secs` < 0 usa la duración del tipo (data/interfaz.json → avisos).
func notify(msg: String, secs: float = -1.0, tipo: String = "info", lugar: Variant = null) -> void:
	if contar_avisos: # --- ronda 8 --- medición (main.gd, --contar-avisos)
		var clave := msg.get_slice("\n", 0)
		var re := RegEx.create_from_string("[0-9]+")
		clave = re.sub(clave, "N", true)
		conteo_avisos[clave] = int(conteo_avisos.get(clave, 0)) + 1
	if avisos != null:
		avisos.push(msg, tipo, secs, lugar)


## Marca un lugar en el minimapa unos segundos (el aviso «atacá» señala la base rival).
func senalar_minimapa(x: int, y: int, secs: float = 12.0) -> void:
	if _mini != null:
		_mini.senalar(x, y, secs)


func _lugar_de(x: int, y: int) -> Vector3:
	return WorldView.to_world(x, y)


# --- órdenes ---
## La barra de recursos crece con los botones de ociosos; la cola global va a su derecha.
func _place_top() -> void:
	if compacto: # --- proceso/106 --- tira de arriba: reloj, botonera F5–F9 y la cola global
		var cw: float = _clock.call("ancho")
		if _clock.size.x != cw:
			_clock.size.x = cw
		var x := cw + 6.0
		var bar: Control = paneles.get("_bar") if paneles != null else null
		if bar != null:
			if not is_equal_approx(bar.position.x, x):
				bar.position.x = x
			x = bar.position.x + bar.size.x + 8.0
		cola_global.position = Vector2(x, 0)
		cola_global.size = Vector2(maxf(60.0, size.x - x - MARCO.num("derecha_ancho", 300, "paneles") - 24.0), MARCO.num("icono", 38, "cola_global") + 8.0)
		return
	var w: float = _top_ancho if _top_ancho > 0.0 else _top.ancho_base() # --- proceso/98 ---
	if _top.size.x != w:
		_top.size.x = w
	cola_global.position = Vector2(_top.position.x + w + 8, _top.position.y)
	cola_global.size = Vector2(maxf(60.0, size.x - 342.0 - 20.0 - cola_global.position.x), 54)


## --- paso 7 --- Aviso de la maravilla para el jugador local: la propia, la de un aliado o la de
## un rival, con su nombre y su lugar (clic en el aviso: salta). La cuenta grande la muestra
## CuentaGrande; esto avisa los cambios.
func _wonder_notice(ev: Dictionary) -> void:
	var pid := int(ev["player"])
	var w: SimEntity = sim.by_id.get(ev.get("id", -1))
	var name: String = w.def.get("nombre", "la maravilla") if w != null else sim.dp(pid).edificios.get(str(ev.get("tipo", "")), {}).get("nombre", "la maravilla")
	var at: Variant = _lugar_de(w.x, w.y) if w != null else (_lugar_de(int(ev["x"]), int(ev["y"])) if ev.has("x") else null)
	var mine := pid == local
	var foe := sim.enemies(local, pid)
	var who := "Tu pueblo" if mine else Palette.team_name(pid)
	var mins := int(sim.data.reglas.get("maravilla", {}).get("victoria_ms", 0)) / 60000
	var no_win: bool = sim._opts.get("maravilla_sin_victoria", false)
	var txt := ""
	var tipo := "hito"
	match String(ev["t"]):
		"maravilla_obra":
			txt = "%s empezó %s" % [who, name] if mine else ("%s empezó su maravilla: %s. Frenala antes de que termine" % [who, name] if foe else "%s empezó su maravilla: %s" % [who, name])
			tipo = "decision" if foe else "hito"
		"maravilla":
			if no_win:
				txt = "%s terminó %s" % [who, name]
			elif mine:
				txt = "¡%s está en pie! Defendela %d minutos y ganás" % [name, mins]
			elif foe:
				txt = "%s terminó %s: si sigue en pie %d minutos, gana" % [who, name, mins]
				tipo = "ataque"
			else:
				txt = "Tu aliado terminó %s: defiéndanla %d minutos" % [name, mins]
		"maravilla_cae":
			if not bool(ev.get("terminada", false)):
				txt = "Cayó la obra de %s" % name
			else:
				txt = "Cayó %s: la cuenta se pierde" % name
		"maravilla_sitiada":
			txt = "%s está sitiada: su cuenta vuelve a empezar" % name
			tipo = "ataque" if mine else "hito"
		"inundacion":
			txt = "%s inunda el llano: el enemigo se empantana" % name if not foe else "%s inunda el llano: tu tropa se empantana" % name
			tipo = "ataque" if foe else "hito"
	if txt != "":
		notify(txt, 6.0, tipo, at)
		if w != null and _mini != null and (foe or mine):
			_mini.ping(w.x, w.y)


## Frase de la IA aliada (suceso "ia_dice"), armada con data/interfaz.json → frases_ia.
func _ia_dice(ev: Dictionary) -> void:
	var pid := int(ev["player"])
	if pid == local or sim.enemies(local, pid) or _local_is_ai():
		return
	var key: String = ev["clave"]
	var a := int(ev.get("a", -1))
	# Lo que es para un aliado en particular (te mando, no me sobra, voy a tu bengala) solo lo ve él.
	if key in ["mando", "no_sobra", "sin_tropa", "voy_atacar", "voy_defender", "mando_otro", "junto", "voy_oleada"] and a != local: # --- equipos ronda 3 ---
		return
	var plantilla: String = (ctrl.atajos.cfg().get("frases_ia", {}) as Dictionary).get(key, key)
	# Lo que llega de un tributo, después de la comisión (reglas.equipos.tributo_comision_pct).
	var n := int(ev.get("n", 0))
	var llegan := n * (100 - int(sim.data.reglas["equipos"].get("tributo_comision_pct", 0))) / 100
	var txt := plantilla.replace("{a}", Palette.team_name(a) if a >= 0 else "").replace("{n}", str(ev.get("n", ""))).replace("{llegan}", str(llegan)).replace("{recurso}", Palette.RES_NAMES.get(str(ev.get("recurso", "")), str(ev.get("recurso", ""))).to_lower()).replace("{pedido}", Palette.RES_NAMES.get(str(ev.get("pedido", "")), str(ev.get("pedido", ""))).to_lower())
	var line := "%s: «%s»" % [Palette.team_name(pid), txt]
	notify(line, -1.0, "ataque" if key == "atacan" else "info")
	# También en el registro (F5): la frase se va con el aviso y conviene poder releerla.
	if paneles != null and paneles.datos != null:
		paneles.datos.add_log(line, Palette.team(pid), -1, -1, "ia")
# --- fin órdenes ---


## Sin selección, el panel y la grilla se ocultan: no tapan el mapa (P5). Los grupos bajan.
func _place_groups() -> void:
	var vacio := ctrl.selection.is_empty()
	_sel.visible = not vacio
	_card.visible = not vacio
	# --- interfaz como AoE4 --- encima de la banda, centrados sobre el panel de la selección
	var bh := band_height() + MARCO.num("margen_abajo", 0, "banda") + MARCO.num("grupos_sobre", 10, "banda")
	var cx := _sel.offset_left + _sel.size.x * 0.5 - size.x * 0.5 if size.x > 0.0 else 0.0
	_anchor(grupos, Vector2(0.5, 1), Rect2(cx - 300, (-58.0 if vacio else -bh - 46.0), 600, 46))


## --- interfaz como AoE4 --- (proceso/67) Lados sin borde de la selección (`izq` true) o de la
## grilla: el de abajo si la banda está pegada, y el del medio si van juntas (separacion 0).
static func pegado_banda(es_seleccion: bool) -> Array:
	var out: Array = []
	if MARCO.num("margen_abajo", 0, "banda") <= 0.0:
		out.append("abajo")
	if MARCO.num("separacion", 0, "banda") <= 0.0:
		out.append("der" if es_seleccion else "izq")
	return out


## --- interfaz como AoE4 --- (proceso/67) Alto de la banda de abajo: el de la grilla.
static func band_height() -> float:
	return slot() * 3 + gap() * 4


## Banda de abajo: [selección | grilla], pegada abajo, centrada y corrida a la derecha del
## minimapa si no entra (escala de la interfaz grande o pantallas angostas).
func _place_band() -> void:
	var h := band_height()
	var card_w := slot() * 4 + gap() * 5
	if compacto:
		_place_band_compacta(h, card_w)
		return
	var sel_w := MARCO.num("ancho", 600, "seleccion")
	var sep := MARCO.num("separacion", 2, "banda")
	var lado := MARCO.num("margen_lado", 12, "banda")
	var abajo := MARCO.num("margen_abajo", 0, "banda")
	var w := sel_w + sep + card_w
	var vw := size.x if size.x > 0.0 else get_viewport_rect().size.x
	var mini_der := _mini.offset_right if _mini != null else 0.0
	var x := maxf(mini_der + lado, minf((vw - w) * 0.5, vw - w - lado))
	if is_equal_approx(_sel.offset_left, x) and is_equal_approx(_sel.offset_top, -h - abajo) and is_equal_approx(_sel.offset_right - _sel.offset_left, sel_w):
		return
	_anchor(_sel, Vector2(0, 1), Rect2(x, -h - abajo, sel_w, h))
	_anchor(_card, Vector2(0, 1), Rect2(x + sel_w + sep, -h - abajo, card_w, h))
	if grupos != null:
		_place_groups()


## --- proceso/106 --- Banda compacta: [recursos | selección] pegados abajo a la izquierda y la
## grilla abajo a la derecha, junto al minimapa (sin marco, pegado a la esquina). En pantallas
## angostas la selección se achica para no pisar la grilla.
func _place_band_compacta(h: float, card_w: float) -> void:
	var vw := size.x if size.x > 0.0 else get_viewport_rect().size.x
	var res_w := MARCO.num("ancho", 200, "recursos")
	var lado := MARCO.num("margen_lado", 8, "banda")
	var mini_w := _mini.size.x if _mini != null and _mini.visible else 0.0
	# La grilla va al lado de la selección (hacia el centro), con un hueco; lejos del minimapa. En
	# pantallas angostas la selección se achica para que la grilla no llegue al minimapa.
	var sep := MARCO.num("grilla_separacion", 12, "banda")
	var tope := vw - mini_w - MARCO.num("grilla_hueco_minimapa", 24, "banda") - card_w # lo más a la derecha que puede ir
	var sel_w := minf(MARCO.num("ancho", 540, "seleccion"), tope - sep - res_w)
	var card_x := res_w + sel_w + sep
	var top_r := Rect2(0, -h, res_w, h)
	if not (is_equal_approx(_top.offset_left, top_r.position.x) and is_equal_approx(_top.offset_top, top_r.position.y) and is_equal_approx(_top.anchor_top, 1.0) and is_equal_approx(_top.offset_right, res_w)):
		_anchor(_top, Vector2(0, 1), top_r)
	if is_equal_approx(_sel.offset_left, res_w) and is_equal_approx(_sel.offset_top, -h) and is_equal_approx(_sel.offset_right - _sel.offset_left, sel_w) and is_equal_approx(_card.offset_left, card_x):
		return
	_anchor(_sel, Vector2(0, 1), Rect2(res_w, -h, sel_w, h))
	_anchor(_card, Vector2(0, 1), Rect2(card_x, -h, card_w, h))
	if grupos != null:
		_place_groups()


## --- proceso/106 --- Los avisos del momento, abajo a la derecha: encima de los sucesos, que van
## encima del minimapa; se apilan hacia arriba.
func _place_avisos_compacta() -> void:
	var suc: Control = paneles.get("sucesos") if paneles != null else null
	var piso := -(_mini.size.y if _mini != null and _mini.visible else 0.0) - 6.0
	if suc != null and suc.is_visible_in_tree():
		piso = suc.offset_top - 6.0
	var w := AVISOS.ancho()
	var r := Rect2(-w - 8.0, piso - 360.0, w, 360.0)
	if not (is_equal_approx(avisos.offset_bottom, r.end.y) and is_equal_approx(avisos.offset_left, r.position.x)):
		_anchor(avisos, Vector2(1, 1), r)


## Población: (solo con los consejos de aprendizaje, ronda 8) aviso único cuando se llena y explicación cuando se arranca por encima del tope (P9).
func _check_pop() -> void:
	var p: Dictionary = sim.players[local]
	var pop := int(p["pop"])
	var cap := int(p["pop_cap"])
	var estado := "excedida" if pop > cap else ("llena" if pop >= cap and pop > 0 else "")
	if estado == _pob_estado:
		return
	var antes := _pob_estado
	_pob_estado = estado
	var casa: String = String(sim.dp(local).edificios.get("casa", {}).get("nombre", "Casa"))
	var tope_juego := cap >= sim.pob_max()
	if not Opciones.consejos: # --- ronda 8 --- fuera del aprendizaje lo dicen la cola roja y el contador
		return
	if estado == "excedida" and antes != "excedida":
		var porque := "\nNo se entrena nada hasta que la gente quepa: construí casas (%s) para subir el tope." % casa if not tope_juego else "\nEs el máximo del juego: no se entrena nada hasta bajar."
		notify("Población %d/%d: hay más gente que lugar" % [pop, cap] + porque, 9.0, "decision")
	elif estado == "llena" and antes == "":
		notify("Población llena (%d/%d)" % [pop, cap] + ("\nConstruí casas (%s) para seguir entrenando." % casa if not tope_juego else "\nEs el máximo del juego."), -1.0, "decision")
# --- fin avisos ---


# --- frente 1 --- aviso anticipado de población (C4): con lo que hay en las colas y lo que se
# repite, cuánto falta para quedarse sin lugar. Se mide cada medio segundo de juego.
var pob_eta := -1 # segundos de juego hasta quedarse sin lugar (-1: no se llena)
var _pob_pronto := false
var _pob_tick := -1

func _check_pop_pronto() -> void:
	if sim.tick == _pob_tick or sim.tick % 5 != 0:
		return
	_pob_tick = sim.tick
	pob_eta = segundos_sin_lugar()
	var aviso := int(COLA_GLOBAL.cfg().get("aviso_pob_s", 40))
	if pob_eta > 0 and pob_eta <= aviso and not _pob_pronto:
		_pob_pronto = true
		if not Opciones.consejos: # --- ronda 8 ---
			return
		var p: Dictionary = sim.players[local]
		var casa: String = String(sim.dp(local).edificios.get("casa", {}).get("nombre", "Casa"))
		if int(p["pop_cap"]) < sim.pob_max():
			notify("Población %d/%d: sin lugar en ~%d s\nConstruí casas (%s) para no frenar la producción." % [int(p["pop"]), int(p["pop_cap"]), pob_eta, casa], 8.0, "info")
	elif pob_eta < 0 or pob_eta > aviso + 10:
		_pob_pronto = false


## Segundos de juego hasta llenar la población con las colas propias y las repeticiones
## (-1 si no se llena; 0 si ya está llena). A ritmo normal: no cuenta bonificaciones.
func segundos_sin_lugar() -> int:
	var p: Dictionary = sim.players[local]
	var libre := int(p["pop_cap"]) - int(p["pop"])
	if libre <= 0:
		return 0
	var limite := (int(COLA_GLOBAL.cfg().get("aviso_pob_s", 40)) + 30) * 1000
	var dd := sim.dp(local)
	var fin: Array = [] # [ms, población]
	for e in sim.actives:
		if not (e.alive and e.owner == local and e.is_building() and e.built):
			continue
		var t := 0
		for i in e.queue.size():
			var q: String = e.queue[i]
			t += dd.queue_time(q) - (e.queue_progress if i == 0 else 0)
			if not q.begins_with("@"):
				fin.append([t, int(dd.unidades.get(q, {}).get("pob", 1))])
		if e.repeat != "" and dd.unidades.has(e.repeat) and (not e.queue.is_empty() or sim.repeat_block(e) != "tope"):
			var qt := maxi(1000, dd.queue_time(e.repeat))
			while t < limite:
				t += qt
				fin.append([t, int(dd.unidades[e.repeat].get("pob", 1))])
	fin.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
	var usado := 0
	for f in fin:
		usado += int(f[1])
		if usado > libre:
			return maxi(1, int(f[0]) / 1000)
	return -1
# --- fin frente 1 ---


## Ícono de repetición (un bucle con su flecha): en la casilla, el panel y la cola global. --- frente 1 ---
static func draw_bucle(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(c, r + 2.5, Color(0, 0, 0, 0.55))
	ci.draw_arc(c, r, -PI * 0.35, PI * 1.45, 18, col, 2.0, true)
	var tip := c + Vector2(cos(-PI * 0.35), sin(-PI * 0.35)) * r
	ci.draw_colored_polygon(PackedVector2Array([tip + Vector2(-4, -3), tip + Vector2(3, -4), tip + Vector2(1, 3)]), col)


func queue_icon(item: String) -> String:
	if item.begins_with("@"):
		return Iconos.de_tecnologia(item.substr(1), sim.dp(local).tecnologias[item.substr(1)]) # --- iconos ---
	return Glyphs.resolve(sim.dp(local).unidades.get(item, {}), item)


func on_events(events: Array) -> void:
	# --- paneles ---
	if paneles != null:
		paneles.on_events(events)
	# --- fin paneles ---
	_mundo.on_events(events) # --- mundo ---
	if consejos != null: # --- pelea --- (4q) qué mató a la tropa propia
		consejos.on_events(events)
	ordenes_capa.on_events(events) # --- órdenes ---
	alertas.on_events(events) # --- fluidez 4 ---
	for ev0 in events:
		var ev: Dictionary = ev0
		if ev.has("texto") and String(ev["texto"]).contains("{"): # --- proceso 91 --- {construir:…} y {panel:…}
			ev = ev.duplicate()
			ev["texto"] = Hud.REGISTRO_GUIA.texto(String(ev["texto"]), sim.data.reglas)
		var pid: int = ev.get("player", -2)
		match ev["t"]:
			# --- avisos --- (cada suceso con su tipo; los que tienen lugar se pueden saltar con Espacio)
			"notify":
				# En IA contra IA el jugador local también es una IA: sus rechazos no son para vos.
				# --- ronda 8 --- «Población llena» de la simulación (cada edificio trabado, cada 10 s) no
				# sale: la casilla de la cola global queda roja y el contador de población, también.
				if ev["msg"] == "Población llena":
					pass
				elif pid == local and not _local_is_ai():
					notify(ev["msg"], -1.0, "decision" if String(ev["msg"]).begins_with("No ") or String(ev["msg"]).contains("insuficientes") or String(ev["msg"]).begins_with("Requiere") else "info")
			"notice":
				# --- veterano ronda 4 --- en IA contra IA el local es una IA: «Rozas en espera…» no es para vos
				if pid == local and not _local_is_ai():
					notify(ev["text"], -1.0, "info")
			"age":
				var name: String = sim.dp(pid).edades[ev["age"] - 1]["nombre"]
				if pid == local:
					var hdef: Dictionary = sim.dp(pid).edificios.get(ev.get("hito", ""), {})
					var efx := ctrl.hito_effects_text(hdef, int(ev["age"])) # --- paso 4 --- aura
					notify("Edad %s alcanzada · %s" % [Sim._roman(ev["age"]), name] + ("\n" + efx if efx != "" else ""), -1.0, "hito")
				else:
					notify("%s llegó a la edad %s" % [preload("res://src/game/ui/panel_comun.gd").player_name(sim, pid, local), Sim._roman(ev["age"])], -1.0, "info")
			"tech":
				if pid == local:
					notify("Investigación terminada: %s" % sim.dp(pid).tecnologias[ev["tech"]]["nombre"], -1.0, "hito")
			"alarm":
				if pid == local and not _local_is_ai(): # --- veterano ronda 4 ---
					notify(_campana_texto(), -1.0, "decision")
			"alert":
				if alertas.cubre_alert(ev): # --- fluidez 4 --- ya avisó la alerta por zona y tipo
					pass
				elif pid == local:
					notify("¡Nos atacan!", -1.0, "ataque", _lugar_de(ev["x"], ev["y"]))
					_mini.ping(ev["x"], ev["y"])
				elif pid >= 0 and not sim.enemies(local, pid):
					notify("Atacan a tu aliado (%s)" % Palette.team_name(pid), -1.0, "ataque", _lugar_de(ev["x"], ev["y"]))
					_mini.ping(ev["x"], ev["y"])
			# --- órdenes ---
			"ia_dice":
				_ia_dice(ev)
			"pedido":
				if int(ev["a"]) == local:
					notify("%s te pide %d de %s (botones de tributo en el puntaje, %s)" % [Palette.team_name(int(ev["de"])), int(ev["n"]), Palette.RES_NAMES.get(ev["recurso"], ev["recurso"]).to_lower(), Teclas.texto("puntaje")], -1.0, "decision")
				elif int(ev["de"]) == local:
					notify("Le pediste %d de %s a %s" % [int(ev["n"]), Palette.RES_NAMES.get(ev["recurso"], ev["recurso"]).to_lower(), Palette.team_name(int(ev["a"]))], -1.0, "info")
			# --- fin órdenes ---
			"tributo":
				if int(ev["a"]) == local:
					notify("Tributo de %s: %d de %s" % [Palette.team_name(int(ev["de"])), int(ev["n"]), ev["recurso"]], -1.0, "info")
			"rendicion": # --- 4q --- la IA abandona; --- proceso/122 --- con el «GG» del jugador que se va
				if pid != local:
					notify("%s: «GG». Se rinde: no ve manera de volver" % Palette.team_name(pid) if str(ev.get("causa", "")) == "poder" else "%s: «GG». Se rinde" % Palette.team_name(pid), -1.0, "hito")
			# --- paso 7 --- La maravilla: todos se enteran, con el lugar (docs/diseno/27, §4.1).
			"maravilla_obra", "maravilla", "maravilla_cae", "maravilla_sitiada", "inundacion":
				_wonder_notice(ev)
			"victory":
				if sim.scenario == null:
					# Con equipos gana todo el equipo: si ganó un aliado, ganaste vos.
					var w: int = ev["player"]
					_show_end(local if w >= 0 and not sim.enemies(local, w) else w)
			"dialogo":
				if guia != null: # --- aprender ---
					guia.add(ev)
				_dialog_queue.append(ev)
				if not _dialog.visible:
					_next_dialog()
			"sitio":
				var site: SimEntity = sim.by_id.get(ev.get("id", -1))
				var at: Variant = _lugar_de(site.x, site.y) if site != null else null
				if pid == local:
					notify("Sitio sagrado tomado por tu pueblo", -1.0, "hito", at)
				elif pid >= 0 and not sim.enemies(local, pid):
					notify("Tu aliado tomó un sitio sagrado", -1.0, "hito", at)
				else:
					notify("El rival tomó un sitio sagrado", -1.0, "ataque", at)
			"objetivo":
				match ev["estado"]:
					"hecho":
						notify("✓ " + String(ev["texto"]).substr(0, 90), -1.0, "hito")
					"nuevo":
						notify("Nuevo objetivo: " + String(ev["texto"]).substr(0, 80), 5.0, "decision")
					"fallado":
						notify("✗ " + String(ev["texto"]).substr(0, 90), 5.0, "ataque")
			# --- fin avisos ---
			"mision":
				main.mission_over(ev["resultado"])


## --- ronda 8 --- Medición de avisos (main.gd, --contar-avisos): en IA contra IA cuenta lo que
## vería un humano en el lugar del jugador 0.
var contar_avisos := false
var conteo_avisos := {} # primer renglón (números como N) -> veces


## --- ronda 8 --- ¿Partida de aprender? El tutorial, o todos los rivales con la IA fácil.
func _aprendizaje_auto() -> bool:
	if str(main._args.get("campana", "")) == "tutorial":
		return true
	if sim.scenario != null:
		return false
	var rivales := 0
	for ai in sim.ais:
		if ai.player == local or not sim.enemies(local, ai.player):
			continue
		rivales += 1
		if ai.level != sim.data.reglas["dificultades"].get("facil", {}):
			return false
	return rivales > 0


## --- proceso/86 --- El aviso de la campana dice cuántos van a refugiarse, que cada uno suma una
## flecha y cómo se llama a calma (la misma tecla).
func _campana_texto() -> String:
	var going := 0
	for e in sim.owned(local):
		if e.alive and e.is_unit() and e.fn == "civil" and (e.order == SimEntity.Order.GARRISON or e.inside >= 0):
			going += 1
	return "¡Campana! %d aldeanos se refugian: cada uno suma una flecha al centro\n%s otra vez: toque de calma" % [going, Teclas.texto("campana")]


func _local_is_ai() -> bool:
	if contar_avisos:
		return false
	for ai in sim.ais:
		if ai.player == local:
			return true
	return false


func _show_end(winner: int) -> void:
	main.save_replay()
	_end.visible = true
	var p: Dictionary = sim.players[local]
	var st: Dictionary = p["stats"]
	_end_title.text = "Victoria" if winner == local else ("Empate" if winner < 0 and sim.end_reason == "tiempo" else "Derrota")
	_end_title.add_theme_color_override("font_color", Palette.UI_ACCENT if winner == local else (Palette.UI_NEUTRAL if winner < 0 else Palette.UI_BAD))
	_end_body.text = "Tiempo %s · Edad %s\nRecursos recolectados %d · Unidades entrenadas %d\nBajas causadas %d · Pérdidas %d" % [_fmt_time(sim.tick * sim.tick_ms / 1000), Sim._roman(p["age"]), st["recolectado"], st["entrenadas"], st["bajas"], st["muertes"]]
	# --- paneles ---
	if paneles != null:
		paneles.show_end(winner)
	# --- fin paneles ---


var _options: PanelContainer
var _help: PanelContainer


func _build_options() -> void:
	# --- opciones --- el mismo diálogo que el menú principal, guardado en user://opciones.cfg
	# (src/game/ui/opciones.gd): escala, colores, barras de vida, sonido, cámara y pantalla.
	_options = Opciones.dialogo(self, main)
	# --- fin opciones ---


func _set_volume(which: int, v: float) -> void:
	var db := linear_to_db(maxf(v / 100.0, 0.0001))
	if which == 0:
		AudioServer.set_bus_volume_db(0, db)
	elif main.get("audio") != null:
		main.audio.set_volume(which == -1, db)


func _build_help() -> void:
	var dd := sim.dp(local)
	var c: Dictionary = dd.civ
	var civ_txt := ""
	if not c.is_empty():
		civ_txt = "%s — «%s»\n%s" % [c.get("nombre", ""), c.get("frase", ""), c.get("descripcion", "")]
		if dd.has_mod("recurso_propio"):
			civ_txt += "\nRecurso propio: %s." % dd.mod("recurso_propio")["nombre"]
		civ_txt += "\nEdades: %s.\nDebilidad: %s" % [", ".join(c.get("edades", [])), c.get("debilidad", "")]
	var controls := "Clic izquierdo: seleccionar (arrastrar para un grupo; doble clic: todos los del tipo)\nClic derecho: mover, atacar, recolectar, construir, reparar o alojar\nGrilla Q W E R / A S D F / Z X C V: construir, entrenar, investigar\n%s\nLos grupos marchan en formación; Alt + clic derecho: suelto, para retirarse\nA y clic: atacar en movimiento · S: detener · F: refugiarse · Supr: eliminar\nCtrl + 0…9: asignar grupo · Mayús + 0…9: sumar al grupo · H: recorre los centros (dos veces: centra) · . : aldeano inactivo · Z en el centro o %s: campana (otra vez: calma)\nEspacio: ir al último ataque o suceso · Inicio: recorrer los avisos anteriores\n. y , : aldeano y militar ocioso (Mayús: todos) · M: militares · T: todos del tipo · Tab: producción · D: mantener · E: patrullar · Alt + clic: bengala\n%s…%s: ir a la cámara guardada (Ctrl + %s…%s la guarda, como AoE4; también Alt + 1…8)\nFlechas, bordes o botón del medio: cámara · %s: velocidad · Esc: pausa\nLas teclas se cambian en Opciones → Teclas" % [Grilla.ayuda_construir(), Teclas.texto("campana"), Teclas.texto("marcador_1"), Teclas.texto("marcador_4"), Teclas.texto("marcador_1"), Teclas.texto("marcador_4"), Teclas.texto("velocidad")]
	_help = _make_dialog("Cómo se juega", civ_txt + "\n\n" + controls, [["Cerrar", func() -> void: _help.visible = false]])
	(_help.get_meta("body") as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	(_help.get_meta("body") as Label).custom_minimum_size = Vector2(760, 0)
	(_help.get_meta("body") as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## --- atajos --- (4q) desde la pausa: cierra la pausa y abre la hoja.
func _abrir_atajos() -> void:
	toggle_menu()
	atajos_hoja.toggle()


func _toggle_help() -> void:
	_help.visible = not _help.visible


func toggle_menu() -> void:
	_menu.visible = not _menu.visible
	main.set_paused(_menu.visible)


## --- obra --- "Faltan 1:23 con 4 constructores": lo que le queda a una obra al ritmo de la
## simulación (rendimiento decreciente: con n constructores, tiempo × 3/(n+2); o la obra
## colectiva de la civ). Sin nadie trabajando, cuánto tardaría uno solo.
static func obra_restante(s: Sim, b: SimEntity) -> String:
	var left := maxi(0, b.build_time - b.progress)
	var nb := maxi(b.workers_now, b.workers_prev)
	var per_tick := s.mods.build_step(b, maxi(1, nb)) * maxi(1, nb) # progreso por tick, todos juntos
	var ms := left * s.tick_ms / maxi(1, per_tick)
	var t := "%d:%02d" % [ms / 60000, (ms / 1000) % 60]
	if nb == 0:
		return "Parada: sin constructores (con uno, %s)" % t
	return "Faltan %s con %d %s" % [t, nb, "constructor" if nb == 1 else "constructores"]


## Rect de la grilla para anclar la ficha y la ayuda: con un submenú abierto incluye la pestaña
## del título, así la ficha queda arriba de «ECONOMÍA · Esc vuelve» y no la tapa (jugador nuevo).
func grid_anchor(anchor: Rect2) -> Rect2:
	if ctrl != null and ctrl.submenu != Grilla.RAIZ:
		return Rect2(anchor.position - Vector2(0, 26), anchor.size + Vector2(0, 26))
	return anchor


func show_tip(cmd: Dictionary, anchor: Rect2) -> void:
	anchor = grid_anchor(anchor)
	# --- ficha ---
	if ficha != null and Ficha.handles(cmd):
		_tip.visible = false
		ficha.show_command(cmd, anchor)
		return
	if ficha != null:
		ficha.hide_command()
	# --- fin ficha ---
	_tip.set("cmd", cmd)
	_tip.visible = true
	var sz: Vector2 = _tip.call("measure")
	_tip.size = sz
	_tip.position = Vector2(clampf(anchor.position.x + anchor.size.x - sz.x, 8, size.x - sz.x - 8), anchor.position.y - sz.y - 10)
	_tip.queue_redraw()


func hide_tip() -> void:
	_tip.visible = false
	# --- ficha ---
	if ficha != null:
		ficha.hide_command()
	# --- fin ficha ---


## --- ronda 9 --- Muestra el ícono del autoguardado `secs` segundos (se apaga en el último).
func marca_guardado(secs: float = 3.0) -> void:
	_guardado_t = secs
	_guardado_icono.visible = true
	_guardado_icono.queue_redraw()


## Un disquete chico: cuerpo, la chapa de arriba y la etiqueta.
func _dibujar_guardado() -> void:
	var c := _guardado_icono
	var col := Color(Palette.UI_DIM, 0.9)
	c.draw_rect(Rect2(1, 1, 16, 16), col, false, 1.5)
	c.draw_rect(Rect2(5, 2, 7, 5), col)
	c.draw_rect(Rect2(4, 10, 10, 6), Color(col, 0.45))


## --- proceso/98 --- La instantánea del cuadro (main._instantanea, con la simulación quieta): lo
## que el hud y sus paneles leen de la simulación se mira acá, y `_process` ya no toca `sim`.
var inst: Instantanea = null


func al_publicar(i: Instantanea) -> void:
	inst = i
	if sim == null:
		return
	_check_pop()
	_check_pop_pronto() # --- frente 1 ---
	_check_sitios_avisos() # --- ronda 9 ---
	if _dialog != null and _dialog.visible:
		_place_dialog()
	_top_ancho = _top.needed_width()
	_clock.al_publicar()
	_poder_barra.al_publicar(i) # --- proceso/131 ---
	_sel.queue_redraw()
	_card.queue_redraw()
	if _objectives != null:
		_objectives.queue_redraw()
	if _tip != null:
		_tip.al_publicar() # --- proceso/98 (segunda parte) ---
	for n: Node in [_mini, alertas, cola_global, ficha, paneles]:
		if n != null and n.has_method("al_publicar"):
			n.al_publicar(i)


var _top_ancho := 0.0 # --- proceso/98 --- el ancho de la barra de recursos, del último al_publicar


func _process(delta: float) -> void:
	if _guardado_t > 0.0:
		_guardado_t -= delta
		_guardado_icono.modulate.a = clampf(_guardado_t, 0.0, 1.0)
		_guardado_icono.visible = _guardado_t > 0.0
	if _dialog != null and _dialog.visible:
		_dialog_t -= delta
		if _dialog_t <= 0.0:
			_next_dialog()
	if _objectives != null:
		if guia != null: # --- aprender ---
			guia.place_button(_objectives.position.y + float(_objectives.get("alto")))
	# --- avisos ---
	if _sel.visible == ctrl.selection.is_empty():
		_place_groups()
	# --- fin avisos --- (proceso/98: el lugar del diálogo, en al_publicar: cuenta las unidades propias)
	_place_top() # --- órdenes ---
	_place_band() # --- interfaz como AoE4 --- (sigue al tamaño del minimapa y de la ventana)
	if compacto: # --- proceso/106 ---
		_place_avisos_compacta()
	_top.queue_redraw()
	_clock.queue_redraw()
	# --- proceso/98 --- la selección, la grilla y los objetivos leen la simulación al dibujarse:
	# se redibujan en al_publicar, con ella quieta


# --- ronda 9 --- (proceso/34-hacia-esport/08) Avisos de la cuenta de sitios: a los que siguen en
## pie, cuando a quien tiene todos los sitios le faltan reglas.sitios.avisos_s (2 y 1 minuto).
var _sitios_holder := -1
var _sitios_avisados := {} # umbral en s -> true, para el holder de ahora
var sitios_avisos_dados: Array[String] = [] # para el autotest y tests/sitios.gd


func _check_sitios_avisos() -> void:
	if sim == null or sim.game_over or sim._opts.get("sitios_sin_victoria", false):
		return
	var holder := CuentaGrande.sites_holder(sim)
	if holder != _sitios_holder:
		_sitios_holder = holder
		_sitios_avisados.clear()
	if holder < 0 or sim.players[local]["defeated"]:
		return
	var left := CuentaGrande.sites_left_s(sim, holder)
	for u in (sim.data.reglas["sitios"].get("avisos_s", []) as Array):
		var lim := int(u)
		if left > lim or _sitios_avisados.has(lim):
			continue
		_sitios_avisados[lim] = true
		if left < lim - 10: # la cuenta ya venía más abajo (carga de partida): no avisar tarde
			continue
		var txt := texto_aviso_sitios(holder, lim)
		sitios_avisos_dados.append(txt)
		var at: Variant = null
		if sim.enemies(local, holder):
			for e in sim.actives:
				if e.alive and e.def.get("sagrado", false):
					at = _lugar_de(e.x, e.y)
					break
		notify(txt, 10.0, "ataque" if sim.enemies(local, holder) else "hito", at)
		if main != null and main.get("audio") != null:
			main.audio.respuesta_ui("aviso_sitios", "ui/ui_aviso_sitios.ogg")


func texto_aviso_sitios(holder: int, lim: int) -> String:
	var cuando := "%d minuto%s" % [lim / 60, "" if lim / 60 == 1 else "s"] if lim % 60 == 0 else "%d s" % lim
	if holder == local:
		return "Ganás por sitios sagrados en %s\nDefendelos: si el rival pisa uno, la cuenta se corta." % cuando
	if not sim.enemies(local, holder):
		return "Tu equipo gana por sitios sagrados en %s\nDefendé los sitios." % cuando
	return "¡%s gana por sitios sagrados en %s!\nLlevá tropas a un sitio: con pisar uno se corta la cuenta." % [Palette.team_name(holder), cuando]
# --- fin ronda 9 ---


## --- proceso/106 --- Qué parte de la pantalla tapa el HUD fijo (sin avisos ni ayudas, que van y
## vienen): se muestrea cada `paso` px y cada punto cuenta si cae en algo visible del HUD (con su
## forma: el minimapa sin marco es su rombo). Devuelve {total, por pieza} en fracción de pantalla.
func cobertura(paso: float = 4.0) -> Dictionary:
	var piezas := {"recursos": _top, "reloj": _clock, "seleccion": _sel, "grilla": _card, "minimapa": _mini, "cola_global": cola_global, "grupos": grupos}
	if paneles != null:
		piezas["paneles"] = paneles.get("_bar")
		piezas["puntaje"] = paneles.get("puntaje")
		piezas["sucesos"] = paneles.get("sucesos")
	var vis := {}
	for k in piezas:
		var c: Control = piezas[k]
		if c != null and c.is_visible_in_tree():
			vis[k] = c
	var cuenta := {}
	var total := 0
	var n := 0
	var vs := size
	var y := paso * 0.5
	while y < vs.y:
		var x := paso * 0.5
		while x < vs.x:
			n += 1
			var p := Vector2(x, y)
			var tapa := false
			for k in vis:
				var c: Control = vis[k]
				var lp := p + global_position - c.global_position
				var dentro := Rect2(Vector2.ZERO, c.size).has_point(lp) if not k in ["cola_global", "grupos"] else c._has_point(lp)
				if dentro and k == "minimapa" and c.has_method("tapa"):
					dentro = c.tapa(lp)
				if dentro:
					cuenta[k] = int(cuenta.get(k, 0)) + 1
					tapa = true
			if tapa:
				total += 1
			x += paso
		y += paso
	var out := {"total": float(total) / maxf(1.0, float(n))}
	for k in cuenta:
		out[k] = float(cuenta[k]) / float(n)
	return out


func texto_cobertura() -> String:
	var c := cobertura()
	var partes: Array[String] = []
	for k in c:
		if k != "total":
			partes.append("%s %.1f" % [k, float(c[k]) * 100.0])
	return "%.1f %% de %dx%d (%s)" % [float(c["total"]) * 100.0, int(size.x), int(size.y), ", ".join(partes)]


static func _fmt_time(seconds: int) -> String:
	return "%02d:%02d" % [seconds / 60, seconds % 60]


# ---------------------------------------------------------------- Tema y diálogos

func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font
	t.default_font_size = Hud.ts(16)
	var btn := StyleBoxFlat.new()
	btn.bg_color = Palette.velo(0.06)
	btn.set_corner_radius_all(6)
	btn.content_margin_left = 18
	btn.content_margin_right = 18
	btn.content_margin_top = 10
	btn.content_margin_bottom = 10
	var hov := btn.duplicate() as StyleBoxFlat
	hov.bg_color = Palette.velo(0.12)
	var prs := btn.duplicate() as StyleBoxFlat
	prs.bg_color = Color(Palette.UI_ACCENT, 0.3)
	t.set_stylebox("normal", "Button", btn)
	t.set_stylebox("hover", "Button", hov)
	t.set_stylebox("pressed", "Button", prs)
	# --- interfaz pintada --- (proceso/68) botones de papel con filete; sin texturas, los de antes
	for par in [["normal", btn], ["hover", hov], ["pressed", prs], ["disabled", btn]]:
		var pin := MARCO.boton(par[0], par[1])
		if pin != null:
			t.set_stylebox(par[0], "Button", pin)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Palette.UI_TEXT)
	t.set_color("font_hover_color", "Button", Palette.hover_texto())
	t.set_font("font", "Button", font_b)
	t.set_color("font_color", "Label", Palette.UI_TEXT)
	return t


static func panel_box(radius: int = 8) -> EstiloPintado:
	var sb := EstiloPintado.new() # --- interfaz pintada --- (proceso/68) papel y faja; sin texturas, como el StyleBoxFlat de antes
	sb.bg_color = MARCO.fondo_plano() # --- interfaz como AoE4 --- (el tono de los paneles del HUD)
	sb.set_corner_radius_all(radius)
	sb.border_color = MARCO.borde_plano()
	sb.set_border_width_all(1)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 3)
	return sb


## --- arte de interfaz --- (proceso/39-arte-interfaz) Marco de 9 cortes encima del fondo de los
## paneles del HUD: data/interfaz.json → marco {textura, margen}. Sin textura, no dibuja nada.
static var _marco: StyleBox = null
static var _marco_listo := false


static func marco_box() -> StyleBox:
	if _marco_listo:
		return _marco
	_marco_listo = true
	var path := "res://data/interfaz.json"
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	var cfg: Dictionary = all.get("marco", {})
	var ruta := String(cfg.get("textura", ""))
	if ruta == "" or not ResourceLoader.exists(ruta):
		return null
	var sb := StyleBoxTexture.new()
	sb.texture = load(ruta) as Texture2D
	sb.set_texture_margin_all(float(cfg.get("margen", 10)))
	sb.draw_center = false
	_marco = sb
	return _marco


static func dibujar_marco(ci: CanvasItem, r: Rect2) -> void:
	var sb := marco_box()
	if sb != null:
		ci.draw_style_box(sb, r)
# --- fin arte de interfaz ---


func _make_dialog(title: String, body: String, buttons: Array) -> PanelContainer:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var pc := PanelContainer.new()
	var sb := panel_box(10)
	sb.content_margin_left = 36
	sb.content_margin_right = 36
	sb.content_margin_top = 28
	sb.content_margin_bottom = 28
	pc.add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	pc.add_child(vb)
	var tl := Label.new()
	tl.text = title
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_override("font", font_b)
	tl.add_theme_font_size_override("font_size", Hud.ts(34))
	vb.add_child(tl)
	var bl := Label.new()
	bl.text = body
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.add_theme_color_override("font_color", Palette.UI_DIM)
	vb.add_child(bl)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 6)
	vb.add_child(sp)
	for b in buttons:
		var button := Button.new()
		button.text = b[0]
		button.custom_minimum_size = Vector2(260, 0)
		button.pressed.connect(b[1])
		vb.add_child(button)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(pc)
	dim.add_child(center)
	add_child(dim)
	dim.visible = false
	pc.set_meta("title", tl)
	pc.set_meta("body", bl)
	# Mostrar u ocultar el panel muestra u oculta el fondo oscuro.
	pc.visibility_changed.connect(func() -> void: dim.visible = pc.visible)
	pc.visible = false
	dim.visible = false
	return pc


# ---------------------------------------------------------------- Objetivos de campaña

class ObjectivesPanel:
	extends Control
	var hud: Hud
	var alto := 0.0 # --- aprender --- alto dibujado (el botón de la Guía va debajo)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		SimHilo.quieta("hud") # --- proceso/98 ---
		var sc := hud.sim.scenario
		if sc == null:
			return
		var list := sc.active_objectives()
		# --- aprender --- (los cumplidos, en un renglón y solo los últimos tres: el tutorial tiene once)
		var done := list.filter(func(o: Dictionary) -> bool: return o["estado"] == "hecho")
		if done.size() > 3:
			list = list.filter(func(o: Dictionary) -> bool: return o["estado"] != "hecho" or done.find(o) >= done.size() - 3)
		# --- fin aprender ---
		var y := 34.0
		var lines: Array = []
		for o0 in list:
			var o: Dictionary = o0.duplicate() # --- proceso 91 --- textos con {construir:…}
			o["texto"] = Hud.REGISTRO_GUIA.texto(String(o["texto"]), hud.sim.data.reglas)
			var txt: String = o["texto"]
			var h := Hud.font.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, size.x - 50, Hud.ts(14)).y
			if o["estado"] == "hecho": # --- aprender ---
				h = 18.0
			lines.append([o, h])
			y += h + 8
		draw_style_box(Hud.panel_box(8), Rect2(Vector2.ZERO, Vector2(size.x, y + 6)))
		alto = y + 6 # --- aprender ---
		draw_string(Hud.font_b, Vector2(14, 24), "Objetivos", HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(15), Palette.UI_ACCENT)
		y = 34.0
		for l in lines:
			var o: Dictionary = l[0]
			var st: String = o["estado"]
			var col := Palette.UI_TEXT
			var mark := "○"
			if st == "hecho":
				col = Palette.UI_GOOD
				mark = "✓"
			elif st == "fallado":
				col = Palette.UI_BAD
				mark = "✗"
			if o.get("secundario", false) and st == "activo":
				col = Palette.UI_DIM
			draw_string(Hud.font_b, Vector2(14, y + 14), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(15), col)
			if st == "hecho": # --- aprender ---
				var one: String = o["texto"]
				var cut := one.find(":")
				one = one.substr(0, cut) if cut > 0 else one
				draw_string(Hud.font, Vector2(36, y + 14), one.substr(0, 52) + ("…" if one.length() > 52 else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13), Color(col, 0.8))
			else:
				draw_multiline_string(Hud.font, Vector2(36, y + 14), o["texto"], HORIZONTAL_ALIGNMENT_LEFT, size.x - 50, Hud.ts(14), -1, col)
			y += float(l[1]) + 8


# ---------------------------------------------------------------- Barra superior

class TopBar:
	extends Control
	var hud: Hud
	var _tip_k := ""
	var _hits: Array = [] # --- órdenes --- [Rect2, acción, ayuda]
	var _celdas: Array = [] # --- proceso/106 --- [Rect2, recurso]: dónde está cada recurso (ayuda)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_exited.connect(func() -> void:
			_tip_k = ""
			hud.hide_tip())

	# Ayuda de cada recurso: qué es y, para la riqueza, cómo la consigue tu pueblo (§5).
	func _gui_input(ev: InputEvent) -> void:
		# --- órdenes --- (botones de ociosos y aldeanos por recurso: clic selecciona)
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			for h in _hits:
				if (h[0] as Rect2).has_point(ev.position):
					(h[1] as Callable).call(Input.is_key_pressed(KEY_SHIFT))
					accept_event()
					return
			return
		# --- fin órdenes ---
		if not ev is InputEventMouseMotion:
			return
		for h in _hits:
			if (h[0] as Rect2).has_point(ev.position):
				if _tip_k != h[2]:
					_tip_k = h[2]
					hud.show_tip({"name": h[2], "desc": h[3], "cost": {}, "locked": ""}, Rect2(global_position + (h[0] as Rect2).position, (h[0] as Rect2).size))
				return
		var k := "" # --- proceso/106 --- el recurso bajo el mouse, de lo dibujado (fila o columna)
		var kr := Rect2()
		for cr in _celdas:
			if (cr[0] as Rect2).has_point(ev.position):
				k = cr[1]
				kr = cr[0]
		if k == _tip_k:
			return
		_tip_k = k
		if k == "":
			hud.hide_tip()
			return
		SimHilo.quieta("pista") # --- proceso/98 --- la ayuda lee la simulación viva
		var civ: Dictionary = hud.sim.dp(hud.local).civ
		var name: String = Palette.RES_NAMES[k]
		var desc := {"alimento": "Arbustos, caza de la tierra y granjas. Alimenta aldeanos y tropas.", "madera": "Árboles. Edificios, rozas y talleres.", "piedra": "Afloramientos de piedra. Torres, murallas e hitos.", "riqueza": "La arcilla (barreal) junto a tu base, el centro del mapa y el motor propio de tu pueblo."}[k] as String
		if k == "riqueza" and civ.has("riqueza_nombre"):
			name = "%s · %s" % [civ["riqueza_nombre"], name]
			desc = str(civ.get("riqueza_desc", desc))
		desc += "\nDebajo: aldeanos que lo recolectan (clic: seleccionarlos)." # --- órdenes ---
		# --- frente 1 --- (V16) ingreso por minuto, como AoE4: el del panel de economía (F2)
		if hud.paneles != null and hud.paneles.get("datos") != null:
			var dat = hud.paneles.datos
			var rate: int = dat.rate(hud.local, k)
			var nv: int = int((dat.villagers(hud.local) as Dictionary).get(k, 0))
			desc = "Ingreso: %s por minuto (últimos %d s)%s\n%s" % [("+%d" % rate) if rate >= 0 else str(rate), int(dat.window_s), (" · %d aldeano%s" % [nv, "" if nv == 1 else "s"]) if nv > 0 else "", desc]
		# --- fin frente 1 ---
		hud.show_tip({"name": name, "desc": desc, "cost": {}, "locked": ""}, Rect2(global_position + kr.position, kr.size))

	## Ancho que necesita la barra (con recurso propio y botones de ociosos). --- órdenes ---
	func needed_width() -> float:
		if Hud.compacto: # --- proceso/106 --- el bloque de abajo tiene ancho fijo
			return size.x
		var w := ancho_base()
		if hud.sim.dp(hud.local).has_mod("recurso_propio"):
			w += 130.0
		return w

	## --- proceso/98 --- sin el recurso propio (no lee la simulación)
	func ancho_base() -> float:
		return 14.0 + Sim.RES_KINDS.size() * celda() + 110.0 + 2 * 74.0 + 8.0

	## --- interfaz como AoE4 --- ancho de cada recurso (data/interfaz.json → hud_estilo.barra)
	func celda() -> float:
		return Hud.MARCO.num("celda", 150, "barra")

	func _draw() -> void:
		_hits.clear()
		_celdas.clear()
		if Hud.compacto: # --- proceso/106 ---
			_draw_compacto()
			return
		Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), [], true, true, true) # --- interfaz como AoE4 ---
		# --- proceso/98 --- de la instantánea, no de la simulación
		var ins: Instantanea = hud.inst
		if ins == null or ins.propio().is_empty():
			return
		var p: Dictionary = ins.propio()
		var workers: Dictionary = ins.trabajando
		var x := 14.0
		# --- órdenes --- (aldeanos por recurso, como AoE4)
		# --- interfaz como AoE4 --- (proceso/67) la cantidad va en una pastilla al lado del número,
		# con el color del recurso si hay alguien trabajando y apagada si no; separadores finos.
		var c := celda()
		var pw := Hud.MARCO.num("pastilla_ancho", 44, "barra")
		var ph := Hud.MARCO.num("pastilla_alto", 22, "barra")
		for k in Sim.RES_KINDS:
			Glyphs.draw(self, k, Rect2(x, (size.y - 28) * 0.5, 28, 28), Palette.RES[k])
			draw_string(Hud.font_b, Vector2(x + 34, size.y * 0.5 + 7), str(p["res"][k]), HORIZONTAL_ALIGNMENT_LEFT, c - pw - 46, Hud.ts(19), Palette.UI_TEXT)
			var wr := Rect2(x + c - pw - 12, (size.y - ph) * 0.5, pw, ph)
			var hay: bool = workers[k] > 0
			Hud.MARCO.pastilla(self, wr, Palette.RES[k], hay)
			Glyphs.draw(self, "aldeano", Rect2(wr.position.x + 4, wr.position.y + 3, 14, 16), Palette.UI_TEXT if hay else Palette.UI_DIM)
			draw_string(Hud.font_b if hay else Hud.font, Vector2(wr.position.x, wr.position.y + ph * 0.5 + 6), str(workers[k]), HORIZONTAL_ALIGNMENT_RIGHT, pw - 5, Hud.ts(14), Palette.UI_TEXT if hay else Palette.UI_DIM)
			var kind: String = k
			_hits.append([wr, func(_all: bool) -> void: hud.ctrl.atajos.trabajando(kind), "Aldeanos en %s: %d" % [Palette.RES_NAMES[k].to_lower(), workers[k]], "Clic: seleccionarlos."])
			_celdas.append([Rect2(x, 0, c - 10, size.y), k])
			if k != Sim.RES_KINDS[Sim.RES_KINDS.size() - 1]:
				draw_line(Vector2(x + c - 5, 14), Vector2(x + c - 5, size.y - 14), Color(Palette.UI_TEXT, 0.08), 1.0)
			x += c
		# --- fin interfaz como AoE4 ---
		# --- fin órdenes ---
		if not ins.recurso_propio.is_empty():
			var rp: Dictionary = ins.recurso_propio
			var col := Color(rp.get("color", "#cccccc"))
			Glyphs.draw(self, rp.get("icono", "riqueza"), Rect2(x, 13, 28, 28), col)
			var cap: int = ins.tope_propio
			draw_string(Hud.font_b, Vector2(x + 34, 34), str(ins.cantidad_propio), HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(19), Palette.legible(col) if Palette.claro() else col.lightened(0.3)) # --- proceso 91 ---
			draw_string(Hud.font, Vector2(x + 34 + 44, 34), "/%d" % cap if cap > 0 else "", HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13), Palette.UI_DIM)
			x += 130
		Hud.MARCO.divisor(self, Vector2(x - 6, 10), Vector2(x - 6, size.y - 10)) # --- interfaz como AoE4 ---
		var full: bool = p["pop"] >= p["pop_cap"]
		# --- frente 1 --- ámbar antes de llenarse (aviso anticipado), rojo lleno
		var pronto: bool = not full and hud.pob_eta > 0 and hud.pob_eta <= int(COLA_GLOBAL.cfg().get("aviso_pob_s", 40))
		var pcol: Color = Palette.UI_BAD if full else (Palette.UI_ACCENT if pronto else Palette.UI_TEXT)
		Glyphs.draw(self, "pob", Rect2(x + 6, 13, 26, 28), pcol)
		draw_string(Hud.font_b, Vector2(x + 38, 34), "%d/%d" % [p["pop"], p["pop_cap"]], HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(19), pcol)
		var ptxt := "Llena: no sale nada nuevo hasta que haya lugar." if full else ("Sin lugar en ~%d s, con lo que hay en cola y lo que se repite." % hud.pob_eta if hud.pob_eta > 0 else "Con lo que hay en cola, alcanza el lugar.")
		_hits.append([Rect2(x, 7, 100, size.y - 14), func(_all: bool) -> void: pass, "Población %d/%d" % [p["pop"], p["pop_cap"]], ptxt + "\nLas casas suben el tope."])
		# --- fin frente 1 ---
		x += 110
		# --- órdenes --- (botones de ociosos con número: clic el siguiente, Mayús + clic todos)
		var at: RefCounted = hud.ctrl.atajos
		var idle_v: int = ins.ociosos_aldeanos # --- proceso/98 ---
		var idle_m: int = ins.ociosos_militares
		for b in [["ocioso", idle_v, false, "Aldeanos ociosos: %d" % idle_v, "Clic o «.»: el siguiente, y la cámara va hacia él. Mayús + clic o Mayús + «.»: todos."], ["guerrero", idle_m, true, "Militares ociosos: %d" % idle_m, "Clic o «,»: el siguiente. Mayús + clic o Mayús + «,»: todos. M: todos los militares."]]:
			var r := Rect2(x, 7, 68, size.y - 14)
			var hot: bool = int(b[1]) > 0 and not bool(b[2])
			# --- interfaz como AoE4 --- (proceso/67) pastilla del marco; con aldeanos ociosos, el
			# borde late (reloj de la interfaz, no de la simulación) para que se vea de reojo
			Hud.MARCO.pastilla(self, r, Palette.UI_BAD, hot)
			if hot:
				var per := Hud.MARCO.num("ocioso_pulso_s", 1.2)
				var k_p := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) / 1000.0 * TAU / per)
				draw_rect(r.grow(1.0), Color(Palette.UI_BAD, 0.25 + 0.55 * k_p), false, 2.0)
			Glyphs.draw(self, b[0], Rect2(r.position + Vector2(4, 5), Vector2(28, 28)), Palette.UI_TEXT if int(b[1]) > 0 else Palette.UI_DIM)
			draw_string(Hud.font_b, r.position + Vector2(0, 27), str(b[1]), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 8, Hud.ts(18), Palette.UI_TEXT if int(b[1]) > 0 else Palette.UI_DIM)
			var mil: bool = b[2]
			_hits.append([r, func(all: bool) -> void: at.ocioso(mil, all), b[3], b[4]])
			x += 74
		# --- fin órdenes ---


	## --- proceso/106 --- Bloque de recursos de la banda compacta (abajo a la izquierda, como el
	## AoE4): arriba la población y los ociosos; debajo, un renglón por recurso con la cantidad y los
	## aldeanos que lo juntan. Los mismos botones y ayudas que la barra clásica.
	func _draw_compacto() -> void:
		var pegado: Array = ["abajo", "izq"]
		if hud._sel.visible:
			pegado.append("der")
		Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), pegado, false, true, true)
		var ins: Instantanea = hud.inst
		if ins == null or ins.propio().is_empty():
			return
		var p: Dictionary = ins.propio()
		var workers: Dictionary = ins.trabajando
		var bi := Hud.MARCO.borde_interior(true) + 4.0
		var fila := Hud.MARCO.num("fila", 24, "recursos")
		var arriba := Hud.MARCO.num("arriba", 34, "recursos")
		var letra := int(Hud.MARCO.num("letra", 17, "recursos"))
		var pw := Hud.MARCO.num("pastilla_ancho", 42, "recursos")
		var ph := Hud.MARCO.num("pastilla_alto", 19, "recursos")
		var x0 := bi
		var x1 := size.x - bi - 2.0
		# Arriba: población (ámbar antes de llenarse, rojo llena) y los dos botones de ociosos.
		var full: bool = p["pop"] >= p["pop_cap"]
		var pronto: bool = not full and hud.pob_eta > 0 and hud.pob_eta <= int(COLA_GLOBAL.cfg().get("aviso_pob_s", 40))
		var pcol: Color = Palette.UI_BAD if full else (Palette.UI_ACCENT if pronto else Palette.UI_TEXT)
		var ty := bi + 2.0
		var th := arriba - 6.0
		Glyphs.draw(self, "pob", Rect2(x0, ty + (th - 22) * 0.5, 20, 22), pcol)
		draw_string(Hud.font_b, Vector2(x0 + 24, ty + th * 0.5 + 6), "%d/%d" % [p["pop"], p["pop_cap"]], HORIZONTAL_ALIGNMENT_LEFT, 70, Hud.ts(letra - 1), pcol)
		var ptxt := "Llena: no sale nada nuevo hasta que haya lugar." if full else ("Sin lugar en ~%d s, con lo que hay en cola y lo que se repite." % hud.pob_eta if hud.pob_eta > 0 else "Con lo que hay en cola, alcanza el lugar.")
		_hits.append([Rect2(x0, ty, 86, th), func(_all: bool) -> void: pass, "Población %d/%d" % [p["pop"], p["pop_cap"]], ptxt + "\nLas casas suben el tope."])
		var at: RefCounted = hud.ctrl.atajos
		var idle_v: int = ins.ociosos_aldeanos
		var idle_m: int = ins.ociosos_militares
		var bw := 46.0
		var bx := x1 - bw * 2 - 4
		for b in [["ocioso", idle_v, false, "Aldeanos ociosos: %d" % idle_v, "Clic o «.»: el siguiente, y la cámara va hacia él. Mayús + clic o Mayús + «.»: todos."], ["guerrero", idle_m, true, "Militares ociosos: %d" % idle_m, "Clic o «,»: el siguiente. Mayús + clic o Mayús + «,»: todos. M: todos los militares."]]:
			var r := Rect2(bx, ty, bw, th)
			var hot: bool = int(b[1]) > 0 and not bool(b[2])
			Hud.MARCO.pastilla(self, r, Palette.UI_BAD, hot)
			if hot:
				var per := Hud.MARCO.num("ocioso_pulso_s", 1.2)
				var k_p := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) / 1000.0 * TAU / per)
				draw_rect(r.grow(1.0), Color(Palette.UI_BAD, 0.25 + 0.55 * k_p), false, 2.0)
			var on := int(b[1]) > 0
			Glyphs.draw(self, b[0], Rect2(r.position + Vector2(3, (th - 20) * 0.5), Vector2(20, 20)), Palette.UI_TEXT if on else Palette.UI_DIM)
			draw_string(Hud.font_b, Vector2(r.position.x, r.position.y + th * 0.5 + 6), str(b[1]), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 5, Hud.ts(15), Palette.UI_TEXT if on else Palette.UI_DIM)
			var mil: bool = b[2]
			_hits.append([r, func(all: bool) -> void: at.ocioso(mil, all), b[3], b[4]])
			bx += bw + 4
		Hud.MARCO.divisor(self, Vector2(x0, bi + arriba), Vector2(x1, bi + arriba))
		# Un renglón por recurso: glifo, cantidad y la pastilla de aldeanos (clic: seleccionarlos).
		var y := bi + arriba + 3.0
		var nfilas := Sim.RES_KINDS.size() + (0 if ins.recurso_propio.is_empty() else 1)
		fila = minf(fila, (size.y - y - 3.0) / nfilas) # con el recurso propio, renglones un poco más bajos
		for k in Sim.RES_KINDS:
			var rr := Rect2(x0, y, x1 - x0, fila)
			Glyphs.draw(self, k, Rect2(x0, y + (fila - 20) * 0.5, 20, 20), Palette.RES[k])
			draw_string(Hud.font_b, Vector2(x0 + 26, y + fila * 0.5 + 6), str(p["res"][k]), HORIZONTAL_ALIGNMENT_LEFT, x1 - x0 - pw - 30, Hud.ts(letra), Palette.UI_TEXT)
			var wr := Rect2(x1 - pw, y + (fila - ph) * 0.5, pw, ph)
			var hay: bool = workers[k] > 0
			Hud.MARCO.pastilla(self, wr, Palette.RES[k], hay)
			Glyphs.draw(self, "aldeano", Rect2(wr.position.x + 3, wr.position.y + 2, 13, ph - 4), Palette.UI_TEXT if hay else Palette.UI_DIM)
			draw_string(Hud.font_b if hay else Hud.font, Vector2(wr.position.x, wr.position.y + ph * 0.5 + 5), str(workers[k]), HORIZONTAL_ALIGNMENT_RIGHT, pw - 5, Hud.ts(13), Palette.UI_TEXT if hay else Palette.UI_DIM)
			var kind: String = k
			_hits.append([wr, func(_all: bool) -> void: hud.ctrl.atajos.trabajando(kind), "Aldeanos en %s: %d" % [Palette.RES_NAMES[k].to_lower(), workers[k]], "Clic: seleccionarlos."])
			_celdas.append([rr, k])
			y += fila
		if not ins.recurso_propio.is_empty(): # el recurso propio del pueblo (mit'a, fama…), en su renglón
			var rp: Dictionary = ins.recurso_propio
			var col := Color(rp.get("color", "#cccccc"))
			Glyphs.draw(self, rp.get("icono", "riqueza"), Rect2(x0, y + (fila - 20) * 0.5, 20, 20), col)
			var cap: int = ins.tope_propio
			var txt := str(ins.cantidad_propio)
			draw_string(Hud.font_b, Vector2(x0 + 26, y + fila * 0.5 + 6), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(letra), Palette.legible(col) if Palette.claro() else col.lightened(0.3))
			if cap > 0:
				var tw := Hud.font_b.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(letra)).x
				draw_string(Hud.font, Vector2(x0 + 30 + tw, y + fila * 0.5 + 6), "/%d" % cap, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13), Palette.UI_DIM)


class ClockBar:
	extends Control
	var hud: Hud

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	## --- proceso/98 --- Los textos del reloj se arman con la simulación quieta (Hud.al_publicar);
	## `_draw` solo los pinta.
	var _txt := {}

	func al_publicar() -> void:
		var sim := hud.sim
		var d := {}
		var age: int = sim.players[hud.local]["age"]
		d["edad"] = "Edad %s" % Sim._roman(age)
		d["edad_nombre"] = str(sim.dp(hud.local).edades[age - 1]["nombre"])
		var total := 0
		var mine := 0
		var theirs := 0 # --- ronda 9 --- Cuántos tiene el rival (que se vea venir la cuenta).
		for e in sim.actives:
			if e.def.get("sagrado", false):
				total += 1
				if e.holder == hud.local:
					mine += 1
				elif e.holder >= 0 and sim.enemies(hud.local, e.holder):
					theirs += 1
		if total > 0:
			var left: int = (int(sim.data.reglas["sitios"]["victoria_ms"]) - int(sim.players[hud.local].get("sitios_ms", 0))) / 1000
			var txt := "Sitios %d/%d" % [mine, total]
			if theirs > 0:
				txt += " · rival %d" % theirs
			# Sin victoria por sitios (opción de partida o tutorial) solo dan riqueza: que no parezca una cuenta para ganar (jugador nuevo, ronda 3).
			var no_win: bool = sim._opts.get("sitios_sin_victoria", false)
			if no_win:
				txt += " (no ganan, dan riqueza)"
			if mine == total and int(sim.players[hud.local].get("sitios_ms", 0)) > 0: # --- aprender --- (el tutorial no gana por sitios)
				txt += " · victoria en %s" % Hud._fmt_time(left)
			for p in sim.players:
				if p["id"] != hud.local and int(p.get("sitios_ms", 0)) > 0:
					txt = "¡El rival controla todos los sitios! %s" % Hud._fmt_time((int(sim.data.reglas["sitios"]["victoria_ms"]) - int(p["sitios_ms"])) / 1000)
			d["sitios"] = txt
			d["sitios_resalta"] = mine == total and not no_win
		# --- paso 7 --- La cuenta de la maravilla (la propia o la del rival), debajo de los sitios.
		for p in sim.players:
			var wl := sim.wonder_left_s(int(p["id"]))
			if wl >= 0:
				var mine_w: bool = not sim.enemies(hud.local, int(p["id"]))
				d["maravilla"] = ("Maravilla: gana en %s" if mine_w else "¡Maravilla rival! %s") % Hud._fmt_time(wl)
				d["maravilla_propia"] = mine_w
				break
		d["segundos"] = sim.tick * sim.tick_ms / 1000
		_txt = d

	## --- proceso/106 --- La tira compacta de arriba: [Edad I Nombre · 00:04 · Sitios 0/3 · maravilla],
	## en un renglón. Devuelve los trozos [texto, fuente, tamaño, color] y el ancho que piden.
	func _trozos() -> Array:
		var d := _txt
		if d.is_empty():
			return []
		var f := int(Hud.MARCO.num("letra", 15, "reloj"))
		var t := Hud._fmt_time(int(d["segundos"]))
		var speed: float = hud.main.speed if hud.main != null else 1.0
		if speed != 1.0:
			t = "×%s  %s" % [str(speed), t]
		var out := [[d["edad"], Hud.font_b, Hud.ts(f), Palette.UI_ACCENT], [d["edad_nombre"], Hud.font, Hud.ts(f - 1), Palette.UI_TEXT], ["·", Hud.font, Hud.ts(f), Palette.UI_DIM], [t, Hud.font_b, Hud.ts(f), Palette.UI_TEXT]]
		if d.has("sitios"):
			out.append(["·", Hud.font, Hud.ts(f), Palette.UI_DIM])
			out.append([d["sitios"], Hud.font, Hud.ts(f - 2), Palette.UI_ACCENT if d["sitios_resalta"] else Palette.UI_DIM])
		if d.has("maravilla"):
			out.append(["·", Hud.font, Hud.ts(f), Palette.UI_DIM])
			out.append([d["maravilla"], Hud.font_b, Hud.ts(f - 2), Palette.UI_GOOD if d["maravilla_propia"] else Palette.UI_BAD])
		return out

	func ancho() -> float:
		var w := 14.0
		for tr in _trozos():
			w += (tr[1] as Font).get_string_size(tr[0], HORIZONTAL_ALIGNMENT_LEFT, -1, tr[2]).x + 10.0
		return maxf(200.0, w + 4.0)

	func _draw() -> void:
		if Hud.compacto: # --- proceso/106 ---
			Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), ["arriba", "izq"], false, true, true)
			var x := 14.0
			for tr in _trozos():
				draw_string(tr[1], Vector2(x, size.y * 0.5 + 6), tr[0], HORIZONTAL_ALIGNMENT_LEFT, -1, tr[2], tr[3])
				x += (tr[1] as Font).get_string_size(tr[0], HORIZONTAL_ALIGNMENT_LEFT, -1, tr[2]).x + 10.0
			return
		Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), [], true, true, true) # --- interfaz como AoE4 ---
		var d := _txt
		if d.is_empty():
			return
		draw_string(Hud.font_b, Vector2(16, 30), d["edad"], HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(18), Palette.UI_ACCENT)
		draw_string(Hud.font, Vector2(16 + 84, 30), d["edad_nombre"], HORIZONTAL_ALIGNMENT_LEFT, 150, Hud.ts(16), Palette.UI_TEXT)
		if d.has("sitios"):
			draw_string(Hud.font, Vector2(16, 64), d["sitios"], HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(14), Palette.UI_ACCENT if d["sitios_resalta"] else Palette.UI_DIM)
		if d.has("maravilla"):
			draw_string(Hud.font, Vector2(0, 64), d["maravilla"], HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, Hud.ts(14), Palette.UI_GOOD if d["maravilla_propia"] else Palette.UI_BAD)
		var t := Hud._fmt_time(int(d["segundos"]))
		var speed: float = hud.main.speed
		if speed != 1.0:
			t = "×%s  %s" % [str(speed), t]
		draw_string(Hud.font_b, Vector2(0, 30), t, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, Hud.ts(18), Palette.UI_TEXT)


class CommandCard:
	extends Control
	var hud: Hud
	var _hover := -1
	var dibujadas := {} # casilla -> comando dibujado en el último cuadro (el autotest lo revisa)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_exited.connect(func() -> void:
			_hover = -1
			hud.hide_tip())

	func _slot_rect(i: int) -> Rect2:
		var cx := i % 4
		var cy := i / 4
		var sl := Hud.slot() # --- proceso/106 --- más chicas en la compacta
		var gp := Hud.gap()
		return Rect2(gp + cx * (sl + gp), gp + cy * (sl + gp), sl, sl)

	func _cmd_at(i: int) -> Dictionary:
		return Controller.cmd_at(hud.ctrl.commands(), i)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var h := -1
			for i in 12:
				if _slot_rect(i).has_point(event.position):
					h = i
			if h != _hover:
				_hover = h
				SimHilo.quieta("pista") # --- proceso/98 --- la grilla lee la simulación viva
				var c := _cmd_at(h) if h >= 0 else {}
				if c.is_empty():
					hud.hide_tip()
				else:
					hud.show_tip(c, Rect2(global_position, size))
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			for i in 12:
				if _slot_rect(i).has_point(event.position):
					var c := _cmd_at(i)
					if not c.is_empty():
						hud.ctrl.run_command(c)
			accept_event()
		# --- grilla --- (clic derecho sobre la grilla: vuelve a la raíz del aldeano)
		elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			# --- frente 1 --- sobre una unidad que se entrena: saca una de la cola (Mayús: 5)
			for i in 12:
				if _slot_rect(i).has_point(event.position):
					var c := _cmd_at(i)
					if c.get("kind", "") == "train":
						hud.ctrl.sacar_de_cola(c, 5 if event.shift_pressed else 1)
						accept_event()
						return
			# --- fin frente 1 ---
			hud.ctrl.open_submenu(Grilla.RAIZ)
			accept_event()
		# --- fin grilla ---

	## --- proceso 91 --- (C-132 b) Pestañas «I Q · II W · III E · IV R» junto al título del panel de
	## edad: la abierta resaltada, las que no llegaron en gris. Las teclas, las de la grilla.
	func _pestanas_edad(x0: float) -> void:
		var age := int(hud.sim.players[hud.local]["age"])
		var abierta := Grilla.edad_de(hud.ctrl.submenu)
		var x := x0
		for a in range(1, 5):
			var txt := "%s %s" % [Grilla.ROMANOS[a], Controller.etiqueta(a - 1)]
			var w := Hud.font_b.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12)).x + 14
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(Iconos.color_edad(a), 0.9) if a == abierta else Hud.MARCO.fondo_plano()
			sb.border_color = Color(Palette.UI_ACCENT, 0.6) if a == abierta else Color(Palette.UI_DIM, 0.35)
			sb.set_border_width_all(1)
			sb.border_width_bottom = 0
			sb.corner_radius_top_left = 5
			sb.corner_radius_top_right = 5
			draw_style_box(sb, Rect2(x, -21, w, 21))
			var tc := Iconos.texto_sobre(Iconos.color_edad(a)) if a == abierta else (Palette.UI_TEXT if a <= age else Palette.UI_DIM)
			draw_string(Hud.font_b, Vector2(x, -6), txt, HORIZONTAL_ALIGNMENT_CENTER, w, Hud.ts(12), tc)
			x += w + 3

	func _draw() -> void:
		SimHilo.quieta("hud") # --- proceso/98 ---
		# --- interfaz como AoE4 --- (proceso/67) parte de la banda de abajo: pegada al borde
		if Hud.compacto: # --- proceso/106 --- sola, junto al minimapa: faja fina y sin rombos
			Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), ["abajo"], false, true, true)
		else:
			Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), Hud.pegado_banda(false), true, not Hud.pegado_banda(false).has("izq"))
		if Hud.MARCO.num("separacion", 0, "banda") <= 0.0 and not Hud.compacto: # un solo panel: divisor con rombo
			Hud.MARCO.divisor(self, Vector2(0.5, 10), Vector2(0.5, size.y), false)
			Hud.MARCO.rombo(self, Vector2(0.5, 4 + Hud.MARCO.num("ornamento_px", 4)), Hud.MARCO.num("ornamento_px", 4))
		var cmds := hud.ctrl.commands()
		# --- grilla --- (pestaña con el submenú abierto, encima de la grilla)
		if hud.ctrl.submenu != Grilla.RAIZ and (hud.ctrl.grilla_aldeano() or hud.ctrl.submenu == Controller.INVESTIGAR or hud.ctrl.submenu == Controller.ESCUELA or hud.ctrl.submenu == Controller.HERRERIA): # --- ronda 6 --- (herrería: ronda 7)
			var title: String = ("EDAD " + Grilla.ROMANOS[Grilla.edad_de(hud.ctrl.submenu)]) if Grilla.es_edad(hud.ctrl.submenu) else "ECONOMÍA" if hud.ctrl.submenu == Grilla.ECONOMIA else "INVESTIGACIONES" if hud.ctrl.submenu == Controller.INVESTIGAR else "HERRERÍA" if hud.ctrl.submenu == Controller.HERRERIA else String(hud.ctrl.escuela_info()["nombre"]).to_upper() if hud.ctrl.submenu == Controller.ESCUELA else "MILITAR Y DEFENSA"
			var tw := maxf(Hud.font_b.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12)).x + 92, Hud.font_b.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12)).x + Hud.font.get_string_size("Esc vuelve", HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12)).x + 34) # --- proceso 91 --- con texto grande no se pisan
			var tab := StyleBoxFlat.new()
			tab.bg_color = Hud.MARCO.fondo_plano() # --- interfaz como AoE4 ---
			tab.border_color = Color(Palette.UI_ACCENT, 0.6)
			tab.set_border_width_all(1)
			tab.border_width_bottom = 0
			tab.corner_radius_top_left = 6
			tab.corner_radius_top_right = 6
			# (proceso/106: en la compacta la grilla va al lado de la selección, con lugar a la derecha:
			# las pestañas salen hacia la derecha como en la clásica)
			var tx0 := 0.0
			draw_style_box(tab, Rect2(tx0, -24, tw, 24))
			draw_string(Hud.font_b, Vector2(tx0 + 10, -7), title, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12), Palette.UI_ACCENT)
			draw_string(Hud.font, Vector2(tx0, -7), "Esc vuelve", HORIZONTAL_ALIGNMENT_RIGHT, tw - 10, Hud.ts(12), Palette.UI_DIM)
			if Grilla.es_edad(hud.ctrl.submenu): # --- proceso 91 --- las cuatro edades al lado, como el AoE4
				_pestanas_edad(tx0 + tw + 6)
		# --- fin grilla ---
		# --- ronda 6 --- con aldeanos y tropas elegidos, de quién es la grilla y que Tab cambia
		elif hud.ctrl.seleccion_mixta():
			var de_ald: bool = hud.ctrl.grilla_aldeano()
			var title := "ALDEANOS" if de_ald else "TROPAS"
			var otra := "%s: %s" % [Teclas.texto("produccion"), "tropas" if de_ald else "aldeanos"]
			var tw := Hud.font_b.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12)).x + Hud.font.get_string_size(otra, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12)).x + 36
			var tab := StyleBoxFlat.new()
			tab.bg_color = Hud.MARCO.fondo_plano() # --- interfaz como AoE4 ---
			tab.border_color = Color(Palette.UI_ACCENT, 0.6)
			tab.set_border_width_all(1)
			tab.border_width_bottom = 0
			tab.corner_radius_top_left = 6
			tab.corner_radius_top_right = 6
			var mx0 := 0.0
			draw_style_box(tab, Rect2(mx0, -24, tw, 24))
			draw_string(Hud.font_b, Vector2(mx0 + 10, -7), title, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(12), Palette.UI_ACCENT)
			draw_string(Hud.font, Vector2(mx0, -7), otra, HORIZONTAL_ALIGNMENT_RIGHT, tw - 10, Hud.ts(12), Palette.UI_DIM)
		# --- fin ronda 6 ---
		# Lo que se dibuja en cada casilla es lo que ejecutan la tecla y el clic (Controller.cmd_at).
		var by_slot := {}
		for i in 12:
			by_slot[i] = Controller.cmd_at(cmds, i)
		dibujadas = by_slot
		var res: Dictionary = hud.sim.players[hud.local]["res"]
		# --- proceso/106 --- en la compacta, solo el glifo y la tecla (el nombre está en la ayuda)
		var nombres_antes := EstadoCasilla.nombres
		if Hud.compacto and not bool(Hud.MARCO.cfg().get("grilla_hud", {}).get("nombres", true)):
			EstadoCasilla.nombres = false
		for i in 12:
			var r := _slot_rect(i)
			var c: Dictionary = by_slot.get(i, {})
			var sb := StyleBoxFlat.new()
			sb.set_corner_radius_all(6)
			if c.is_empty():
				Hud.MARCO.casilla_vacia(self, r) # --- interfaz como AoE4 --- (hundida, como AoE4)
				continue
			var active: bool = hud.ctrl.mode == "place" and hud.ctrl.place_type == c["id"] or hud.ctrl.mode == "amove" and c["kind"] == "amove"
			active = active or (hud.ctrl.mode == "patrol" and c["kind"] == "patrol") or (hud.ctrl.mode == "ground" and c["kind"] == "ground") or (c["kind"] == "form" and c["form"] == hud.ctrl.formacion) # --- órdenes ---
			# --- contraste --- disponible, no alcanza (qué falta) y bloqueado (candado y edad),
			# legibles a 4,5:1 y sin depender del color (src/game/ui/estado_casilla.gd)
			EstadoCasilla.dibujar(self, r, c, res, i == _hover, active, Controller.etiqueta(i), hud.sim.dp(hud.local).mod("recurso_propio"))
			# --- fin contraste ---
			if c.get("repite", false): # --- frente 1 --- se repite sola: borde y bucle
				Hud.draw_bucle(self, r.position + Vector2(r.size.x - 10, 29), 5.0, Palette.UI_ACCENT)
				draw_rect(r.grow(-1), Color(Palette.UI_ACCENT, 0.8), false, 2.0)
		EstadoCasilla.nombres = nombres_antes
		# Progreso de la cola en la ranura del producto actual.
		var sel := hud.ctrl.selected_entities()
		if sel.size() >= 1 and sel[0].is_building() and not sel[0].queue.is_empty():
			var b := sel[0]
			var head: String = b.queue[0].trim_prefix("@")
			for c in cmds:
				if c["id"] == head:
					var r := _slot_rect(c["slot"])
					var k := float(b.queue_progress) / float(hud.sim.dp(b.owner).queue_time(b.queue[0]))
					draw_rect(Rect2(r.position + Vector2(4, r.size.y - 6), Vector2((r.size.x - 8) * k, 3)), Palette.UI_ACCENT)
					# --- iconos --- cuántas en la cola: la pastilla «×n» de EstadoCasilla (en_cola)


class Tooltip:
	extends Control
	var hud: Hud
	var cmd: Dictionary

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func measure() -> Vector2:
		var w := 330.0
		var h := 44.0
		h += EstadoCasilla.dibujar_lineas(self, Vector2.ZERO, _lineas(), 14, w - 28, false) # --- iconos ---
		if not (cmd.get("cost", {}) as Dictionary).is_empty():
			h += 28
		if cmd.get("desc", "") != "":
			var lines := Hud.font.get_multiline_string_size(cmd["desc"], HORIZONTAL_ALIGNMENT_LEFT, w - 28, Hud.ts(15))
			h += lines.y + 6
		return Vector2(w, h + 8)

	## --- costo real --- "Faltan 200 de alimento y 40 de mit'a" ("" si alcanza o no hay costo).
	func _falta_texto() -> String:
		var cost: Dictionary = cmd.get("cost", {})
		if cost.is_empty() or hud == null or hud.sim == null or hud.ctrl == null:
			return ""
		if EstadoCasilla.faltante(cost, hud.sim.players[hud.local]["res"]).is_empty():
			return ""
		return hud.ctrl.missing_text(cost)

	## --- iconos --- (proceso/28) Primera línea, debajo del título: rojo solo si bloquea
	## («No se puede: no hay unidades alojadas»), ámbar si falta juntar y «Podés hacerlo» si
	## cuesta algo y alcanza. Las órdenes sin costo ni bloqueo (Detener) no llevan línea.
	func _lineas() -> Array:
		if hud == null or hud.sim == null or int(cmd.get("slot", -1)) < 0:
			return []
		if str(cmd.get("locked", "")) == "" and (cmd.get("cost", {}) as Dictionary).is_empty():
			return []
		return EstadoCasilla.lineas_ayuda(cmd, hud.sim.players[hud.local]["res"], _falta_texto())

	## --- iconos --- El comando se vuelve a leer de la grilla en cada lote: la ayuda ya no se
	## queda con «No hay unidades alojadas» cuando entra alguien, ni con lo que faltaba.
	## --- proceso/98 (segunda parte) --- con la simulación quieta (Hud.al_publicar), no en _process.
	func al_publicar() -> void:
		if not visible or cmd.is_empty() or hud == null or hud.ctrl == null or int(cmd.get("slot", -1)) < 0:
			return
		var c := Controller.cmd_at(hud.ctrl.commands(), int(cmd["slot"]))
		if not c.is_empty() and c.get("id", "") == cmd.get("id", ""):
			cmd = c
		var sz := measure()
		if sz != size:
			position.y += size.y - sz.y
			size = sz
		queue_redraw()

	func _draw() -> void:
		SimHilo.quieta("hud") # --- proceso/98 ---
		if cmd.is_empty():
			return
		# --- interfaz como AoE4 --- (proceso/67) el marco de los paneles, el título sobre una franja
		# apenas más clara con un divisor, y la tecla en una pastilla como la de la grilla
		Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), [], true, true, true)
		var y := 28.0
		draw_rect(Rect2(1, 1, size.x - 2, y + 10), Color(Palette.UI_TEXT, 0.035))
		Hud.MARCO.divisor(self, Vector2(10, y + 10), Vector2(size.x - 10, y + 10))
		draw_string(Hud.font_b, Vector2(14, y), "%s  " % cmd["name"], HORIZONTAL_ALIGNMENT_LEFT, size.x - 60, Hud.ts(17), Palette.UI_TEXT)
		# La barra de recursos también usa esta ayuda, sin casilla de grilla.
		if int(cmd.get("slot", -1)) >= 0:
			var et := Controller.etiqueta(cmd["slot"])
			var ew := Hud.font_b.get_string_size(et, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13)).x + 12
			var er := Rect2(size.x - 14 - ew, y - 16, ew, 21)
			Hud.MARCO.pastilla(self, er, Palette.UI_ACCENT, true)
			draw_string(Hud.font_b, er.position + Vector2(0, 15), et, HORIZONTAL_ALIGNMENT_CENTER, ew, Hud.ts(13), Palette.UI_TEXT)
		y += 12
		# --- iconos --- primera línea (antes el bloqueo iba al final, en rojo, y lo que faltaba
		# también en rojo debajo del costo)
		var lineas := _lineas()
		if not lineas.is_empty():
			y += EstadoCasilla.dibujar_lineas(self, Vector2(14, y + 14), lineas, 14, size.x - 28, true)
		# --- fin iconos ---
		var cost: Dictionary = cmd.get("cost", {})
		if not cost.is_empty():
			var res: Dictionary = hud.sim.players[hud.local]["res"]
			var x := 14.0
			var keys: Array = Sim.RES_KINDS.duplicate()
			for k in cost:
				if not keys.has(k):
					keys.append(k)
			for k in keys:
				if not cost.has(k):
					continue
				var rp: Dictionary = hud.sim.dp(hud.local).mod("recurso_propio")
				var col: Color = Palette.RES.get(k, Color(rp.get("color", "#cccccc")))
				Glyphs.draw(self, k if Palette.RES.has(k) else rp.get("icono", "riqueza"), Rect2(x, y + 2, 20, 20), col)
				var ok: bool = res.get(k, 0) >= cost[k]
				draw_string(Hud.font_b, Vector2(x + 24, y + 18), str(cost[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(15), Palette.UI_TEXT if ok else Iconos.color_estado("falta", Palette.UI_ACCENT)) # --- iconos ---
				x += 78
			y += 28
		if cmd.get("desc", "") != "":
			draw_multiline_string(Hud.font, Vector2(14, y + 14), cmd["desc"], HORIZONTAL_ALIGNMENT_LEFT, size.x - 28, Hud.ts(15), -1, Palette.UI_DIM)
			y += Hud.font.get_multiline_string_size(cmd["desc"], HORIZONTAL_ALIGNMENT_LEFT, size.x - 28, Hud.ts(15)).y + 6


# ---------------------------------------------------------------- Panel de selección

class SelectionPanel:
	extends Control
	var hud: Hud
	var _hits: Array = [] # [Rect2, acción]
	var _tips: Array = [] # --- interfaz pintada --- [Rect2, nombre del dato] de los íconos
	var _tip_k := ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_exited.connect(func() -> void:
			if _tip_k != "":
				_tip_k = ""
				hud.hide_tip())

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion: # --- interfaz pintada --- qué es cada ícono de los datos
			var k := ""
			for t in _tips:
				if (t[0] as Rect2).has_point(event.position):
					k = t[1]
					if k != _tip_k:
						hud.show_tip({"name": k, "desc": "", "cost": {}, "locked": ""}, Rect2(global_position + (t[0] as Rect2).position, (t[0] as Rect2).size))
			if k == "" and _tip_k != "":
				hud.hide_tip()
			_tip_k = k
			return
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			for h in _hits:
				if (h[0] as Rect2).has_point(event.position):
					# --- veterano ronda 4 --- los retratos de varias unidades leen Mayús y Ctrl
					var cb: Callable = h[1]
					if cb.get_argument_count() == 2:
						cb.call(event.shift_pressed, event.ctrl_pressed)
					else:
						cb.call()
					break
			accept_event()

	func _draw() -> void:
		SimHilo.quieta("hud") # --- proceso/98 ---
		_hits.clear()
		_tips.clear()
		hud.ficha.zones_begin(self) # --- ficha ---
		# --- interfaz como AoE4 --- (proceso/67) parte de la banda de abajo: pegada al borde
		if Hud.compacto: # --- proceso/106 --- pegada a los recursos (izquierda) y al borde de abajo
			Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), ["abajo", "izq"], false, true, true)
		else:
			Hud.MARCO.panel(self, Rect2(Vector2.ZERO, size), Hud.pegado_banda(true))
		Hud.MARCO.marca(self, Rect2(Vector2.ZERO, size)) # --- interfaz pintada --- la marca de agua del pueblo
		var sel := hud.ctrl.selected_entities()
		if sel.is_empty():
			draw_string(Hud.font, Vector2(0, size.y / 2 + 6), "Nada seleccionado", HORIZONTAL_ALIGNMENT_CENTER, size.x, Hud.ts(15), Palette.UI_DIM) # --- contraste --- (antes al 60 %: 3:1)
			return
		if sel.size() == 1:
			_single(sel[0])
		else:
			_multi(sel)

	func _portrait(r: Rect2, e: SimEntity) -> void:
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		var team := Palette.team(e.owner)
		sb.bg_color = Color(team, 0.22) if e.owner >= 0 else Palette.filete(0.05)
		sb.border_color = Color(team, 0.7) if e.owner >= 0 else Palette.UI_LINE
		sb.set_border_width_all(1)
		draw_style_box(sb, r)
		hud.ficha.zone(self, r, {"id": e.id}) # --- ficha ---
		# --- interfaz como AoE4 --- (proceso/67) el retrato monta sobre la cabecera, con un filete
		# dorado afuera y los rombos del marco, como un medallón cuadrado
		var pintado := Hud.MARCO.pintado() # --- interfaz pintada --- (proceso/68) medallón de latón encima
		if not pintado:
			draw_style_box(_filete_retrato(), r.grow(3))
			Hud.MARCO.rombo(self, Vector2(r.get_center().x, r.position.y - 3), Hud.MARCO.num("ornamento_px", 4))
		var rt := Retratos.de(hud.sim, e) # --- aldeanos por retrato --- el pintado, si hay
		if not rt.is_empty():
			Retratos.dibujar(self, rt, r.grow(-2), "busto") # --- arte en la interfaz --- cabeza y torso
		else:
			var icon := Glyphs.resolve(e.def, e.type) if not e.is_resource() else e.res_kind
			var col: Color = Palette.UI_TEXT if not e.is_resource() else Palette.legible(Palette.RES[e.res_kind])
			Glyphs.draw(self, icon, r.grow(-18), col)
		if pintado:
			Hud.MARCO.medallon(self, r)

	func _filete_retrato() -> StyleBoxFlat:
		var sb := StyleBoxFlat.new()
		sb.draw_center = false
		sb.set_corner_radius_all(10)
		sb.border_color = Hud.MARCO.borde_plano()
		sb.set_border_width_all(1)
		return sb

	func _bar(r: Rect2, k: float, col: Color) -> void:
		draw_rect(r, Palette.sombra(0.45))
		draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(k, 0, 1), r.size.y)), col)

	## --- interfaz como AoE4 --- (proceso/67) Cabecera con el nombre sobre el color del dueño y
	## cuerpo `dy` px más abajo que el panel de antes (data/interfaz.json → hud_estilo.seleccion).
	func _cabecera(owner: int) -> float:
		var ch := Hud.MARCO.num("cabecera_alto", 50, "seleccion")
		var bi := Hud.MARCO.borde_interior(Hud.compacto) # --- interfaz pintada --- la franja empieza debajo de la faja (proceso/106: la fina)
		Hud.MARCO.cabecera(self, Rect2(bi, bi, size.x - bi - 1, ch - bi), Palette.team(owner) if owner >= 0 else Palette.UI_DIM)
		if not Hud.MARCO.pintado():
			var o := Hud.MARCO.num("ornamento_px", 4)
			Hud.MARCO.rombo(self, Vector2(o + 2, o + 2), o) # el rombo de la esquina, encima del color
		return Hud.MARCO.num("cuerpo_dy", 8, "seleccion")

	## --- proceso/106 --- Medida del panel (data/interfaz.json → hud_estilo.seleccion; la compacta
	## encima). `def`: la de antes.
	func g(k: String, def: float) -> float:
		return Hud.MARCO.num(k, def, "seleccion")

	func g_lista(k: String, def: Array) -> Array:
		var v: Variant = (Hud.MARCO.cfg().get("seleccion", {}) as Dictionary).get(k, def)
		return v if v is Array and (v as Array).size() == def.size() else def

	func _single(e: SimEntity) -> void:
		var sim := hud.sim
		var dy := _cabecera(e.owner)
		# --- proceso/106 --- medidas de hud_estilo.seleccion (las de la compacta encima); sin
		# ellas, las de antes (proceso/67) con el cuerpo `dy` más arriba
		var rl := g("ret_lado", 112)
		var rx := g("ret_x", 14)
		_portrait(Rect2(rx, g("ret_y", 14 + dy), rl, rl), e)
		var x := g("col_x", 142.0)
		var name: String = Textos.nombre_de(sim, e.owner, e.def, e.type) # C-71 a: nombre por edad
		# --- casillas --- (jugador nuevo, ronda 4) el común delante del propio, como en la ficha y la
		# grilla: «Centro · Oga guasu», «Aldeano · Ava». Más chico si no entra.
		if not e.is_resource() and e.owner >= 0:
			var comun := Grilla.comun(sim.data, sim.dp(e.owner), e.type)
			if comun != "":
				name = "%s · %s" % [comun, name]
		var name_w := size.x - x - 16 - (110 if e.is_unit() else 150)
		var ny := g("nombre_y", 28)
		draw_string(Hud.font_b, Vector2(x, ny), name, HORIZONTAL_ALIGNMENT_LEFT, name_w, EstadoCasilla._fit(Hud.font_b, name, Hud.ts(int(g("nombre_px", 20))), name_w), Palette.UI_TEXT)
		var who := "Naturaleza" if e.owner < 0 else ("Tu pueblo" if e.owner == hud.local else "Rival · %s" % preload("res://src/game/ui/panel_comun.gd").player_name(sim, e.owner, hud.local))
		draw_string(Hud.font, Vector2(x, g("dueno_y", 45)), who, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(14), Palette.UI_TEXT.darkened(0.18)) # --- interfaz como AoE4 --- (sobre el color del dueño)
		if e.is_resource():
			draw_string(Hud.font_b, Vector2(x, g("recurso_y", 96 + dy)), "%d %s restantes" % [e.amount, Palette.RES_NAMES[e.res_kind].to_lower()], HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(17), Palette.legible(Palette.RES[e.res_kind]))
			return
		var hp_col := Palette.UI_GOOD if e.hp * 3 > e.hp_max else Palette.UI_BAD
		_bar(Rect2(rx, g("vida_y", 134 + dy), rl, 7), float(e.hp) / float(e.hp_max), hp_col)
		var vt := "%d / %d" % [e.hp, e.hp_max]
		draw_string(Hud.font, Vector2(rx, g("vida_txt_y", 160 + dy)), vt, HORIZONTAL_ALIGNMENT_CENTER, rl, maxi(11, EstadoCasilla._fit(Hud.font, vt, Hud.ts(13), rl)), Palette.UI_DIM) # --- proceso/106 --- achicada si no entra
		if e.is_unit():
			# Valores de verdad: con mejoras, niveles y velocidad real (casillas por segundo).
			var spd := float(hud.sim.mods.speed(e)) * 1000.0 / float(hud.sim.tick_ms) / 1000.0
			# --- interfaz pintada --- (proceso/67, pendiente 9) íconos en lugar de las etiquetas, como
			# AoE4; el nombre de cada dato queda en la ayuda al pasar el ratón (zona de la ficha).
			var stats := [["atacar", "Ataque", str(hud.sim.effective_attack(e))], ["escudo", "Armadura (cuerpo a cuerpo / distancia)", "%d / %d" % [hud.sim.effective_armor(e), hud.sim.effective_armor(e, true)]], ["arco", "Alcance (casillas)", "%.1f" % (e.def.get("alcance", 0) / 1000.0)], ["velocidad", "Velocidad (casillas por segundo)", "%.2f" % spd]]
			var sx := x
			var ic := float(Hud.ts(22))
			for s in stats:
				var sy := g("datos_y", 112 + dy)
				var ir := Rect2(sx, sy - ic * 0.82, ic, ic)
				Glyphs.draw(self, s[0], ir, Palette.UI_TEXT)
				draw_string(Hud.font_b, Vector2(sx + ic + 5, sy), s[2], HORIZONTAL_ALIGNMENT_LEFT, 92 - ic - 7, Hud.ts(17), Palette.UI_TEXT)
				_tips.append([Rect2(sx, ir.position.y, 88, ic), s[1]])
				sx += 92
			var fn_names := {"civil": "Civil", "choque": "Choque", "distancia": "Distancia", "linea": "Línea", "explorador": "Exploración", "asedio": "Asedio"}
			var fn_label: String = fn_names.get(e.fn, "")
			var lvl := hud.sim.line_level(e.owner, e.def)
			if lvl > 0:
				fn_label += " · " + Controller.LEVEL_NAMES[lvl].capitalize()
			draw_string(Hud.font_b, Vector2(0, ny), fn_label, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, Hud.ts(14), Palette.UI_ACCENT)
			var status := _status(e)
			var ey := g("estado_y", 146 + dy)
			draw_string(Hud.font, Vector2(x, ey), status, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 16, Hud.ts(14), Palette.UI_TEXT)
			if e.carry > 0:
				Glyphs.draw(self, e.carry_res, Rect2(size.x - 70, ey - 18, 22, 22), Palette.RES[e.carry_res])
				draw_string(Hud.font_b, Vector2(size.x - 44, ey), str(e.carry), HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(15), Palette.UI_TEXT)
			return
		# Edificio.
		if not e.built:
			var k := float(e.progress) / float(maxi(1, e.build_time))
			var oy: Array = g_lista("obra_y", [92 + dy, 104 + dy, 132 + dy, 152 + dy])
			draw_string(Hud.font, Vector2(x, oy[0]), "En construcción · %d%%" % int(k * 100), HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(15), Palette.UI_TEXT)
			_bar(Rect2(x, oy[1], size.x - x - 20, 8), k, Palette.UI_ACCENT)
			# --- obra --- (proceso/24, 4k) cuánto falta con los constructores de ahora y, en un
			# hito, el aura que va a tener: lo que pidió el veterano en la tercera ronda.
			if e.owner == hud.local or e.def.get("hito", false):
				draw_string(Hud.font_b, Vector2(x, oy[2]), Hud.obra_restante(sim, e), HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 16, Hud.ts(14), Palette.UI_ACCENT)
			var aura_t := Hud.Colocacion.aura_texto(Hud.Colocacion.aura_def(sim, e.def))
			if aura_t != "":
				draw_string(Hud.font, Vector2(x, oy[3]), "Al terminar, aura: " + aura_t, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 16, Hud.ts(13), Palette.UI_GOOD)
			# --- fin obra ---
			return
		if e.def.has("pob"):
			draw_string(Hud.font, Vector2(0, ny), "+%d población" % e.def["pob"], HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, Hud.ts(13), Palette.UI_DIM)
		var cap := sim.garrison_cap(e)
		if cap > 0:
			var shots: int = sim.volley_shots(e) # --- paso 4 --- aspilleras
			draw_string(Hud.font_b, Vector2(0, g("dueno_y", 45)), "Guarnición %d/%d · %d flechas" % [e.garrison.size(), cap, shots], HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, Hud.ts(13), Palette.UI_ACCENT if not e.garrison.is_empty() else Palette.UI_DIM)
		# --- veterano ronda 4 --- el círculo que se dibuja al elegir un centro o una torre
		# (mundo_capa._draw_ranges) es el alcance de sus flechas: que el panel lo diga.
		if e.def.has("ataque"):
			var alc := (float(e.def.get("alcance", 0)) + float(sim.mod(e.owner, "b_alcance"))) / 1000.0
			# --- interfaz como AoE4 --- con texto grande, la columna se achica para no pisar la cola
			var aw := size.x - 16.0 - (x + 5 * g("cola_paso", 58.0))
			var ay: Array = g_lista("alcance_y", [82 + dy, 98 + dy, 114 + dy])
			var l1 := "Círculo en el mapa:"
			var l2 := "alcance de las flechas"
			draw_string(Hud.font, Vector2(0, ay[0]), l1, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, EstadoCasilla._fit(Hud.font, l1, Hud.ts(12), aw), Palette.UI_DIM)
			draw_string(Hud.font_b, Vector2(0, ay[1]), l2, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, EstadoCasilla._fit(Hud.font_b, l2, Hud.ts(12), aw), Palette.UI_TEXT)
			var alc_t := str(int(alc)) if is_equal_approx(alc, roundf(alc)) else String.num(alc, 1).replace(".", ",")
			var l3 := "%s casillas desde el borde" % alc_t
			draw_string(Hud.font, Vector2(0, ay[2]), l3, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, EstadoCasilla._fit(Hud.font, l3, Hud.ts(12), aw), Palette.UI_DIM)
		# --- fin veterano ronda 4 ---
		if e.def.get("fuente", "") != "":
			var f: SimEntity = sim.by_id.get(e.farmer)
			draw_string(Hud.font, Vector2(x, g("recurso_y", 96 + dy)), "Trabajada por un aldeano" if f != null and f.alive and f.target == e.id else "Sin aldeano asignado", HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(15), Palette.UI_TEXT)
		var dd := sim.dp(e.owner)
		# Renglones de ayuda bajo la cola, apilados para que no se pisen (P8, capital de Palmares).
		var hints: Array = [] # [texto, fuente, tamaño, color]
		if e.owner == hud.local and e.capital and dd.has_mod("acogida"):
			var ac: Dictionary = dd.mod("acogida")
			var have: int = sim.players[e.owner]["res"].get(ac["recurso"], 0)
			hints.append(["La gente llega sola: %d/%d de fama para la próxima persona" % [mini(have, ac["costo"]), ac["costo"]], Hud.font, 13, Palette.UI_ACCENT])
		var hy0 := g("ayuda_y", (148.0 if hints.size() < 2 else 146.0) + dy) # el primer renglón de ayuda (cambia abajo)
		if not e.queue.is_empty() or e.def.has("produce"):
			var qx := x
			var ql := g("cola_lado", 52)
			var qy := g("cola_y", 78 + dy)
			# --- frente 1 --- la cola llega a 10: se ven 5 casillas y la quinta dice «+n»
			var vis := mini(int(sim.data.reglas["cola_max"]), 5)
			for i in vis:
				var r := Rect2(qx, qy, ql, ql)
				# --- interfaz como AoE4 --- (proceso/67) vacías hundidas; ocupadas con borde, y la
				# que se hace ahora con el borde dorado y el tiempo que le falta
				if i < e.queue.size():
					Hud.MARCO.pastilla(self, r, Palette.UI_ACCENT if i == 0 else Palette.UI_TEXT, true)
				else:
					Hud.MARCO.casilla_vacia(self, r)
				var resto := e.queue.size() - (vis - 1)
				if i == vis - 1 and resto > 1:
					# Las que no entran: «+n»; el clic saca la última.
					Glyphs.draw(self, hud.queue_icon(e.queue[e.queue.size() - 1]), r.grow(-12), Color(Palette.UI_TEXT, 0.35))
					draw_string(Hud.font_b, r.position + Vector2(0, ql * 0.5 + 8), "+%d" % resto, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, Hud.ts(18), Palette.UI_ACCENT)
					var bid_l := e.id
					_hits.append([r, func() -> void: sim.push_command({"t": "cancel", "player": hud.local, "building": bid_l, "index": -1})])
				elif i < e.queue.size():
					hud.ficha.zone(self, r, {"type": e.queue[i].trim_prefix("@"), "owner": e.owner}) # --- ficha ---
					Glyphs.draw(self, hud.queue_icon(e.queue[i]), r.grow(-9), Palette.UI_ACCENT if e.queue[i].begins_with("@") else Palette.UI_TEXT)
					if i == 0:
						var qt := float(sim.dp(e.owner).queue_time(e.queue[0]))
						var k := float(e.queue_progress) / qt
						_bar(Rect2(r.position.x + 3, r.end.y - 6, r.size.x - 6, 4), k, Palette.UI_ACCENT)
						# --- interfaz como AoE4 --- segundos que faltan, arriba a la derecha
						var falta := ceili((qt - float(e.queue_progress)) / 1000.0) # --- proceso 91 --- los dos en ms (decía 1650 s)
						if falta > 0:
							var ft := "%d s" % falta
							var fw := Hud.font_b.get_string_size(ft, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(11)).x + 6
							draw_rect(Rect2(r.end.x - fw - 1, r.position.y + 1, fw, 15), Palette.pastilla(0.6))
							draw_string(Hud.font_b, Vector2(r.end.x - fw - 1, r.position.y + 13), ft, HORIZONTAL_ALIGNMENT_CENTER, fw, Hud.ts(11), Palette.UI_TEXT)
					var idx: int = i
					var bid := e.id
					_hits.append([r, func() -> void: sim.push_command({"t": "cancel", "player": hud.local, "building": bid, "index": idx})])
				qx += g("cola_paso", 58)
			if e.repeat != "" and e.owner == hud.local:
				# Repetición: qué se repite, por qué está frenada y, con aldeanos, el tope (− / +).
				var ud: Dictionary = sim.dp(e.owner).unidades.get(e.repeat, {})
				var why := sim.repeat_block(e) if e.queue.is_empty() else ""
				var frena := {"pob": " · frenada: población llena", "recursos": " · frenada: no alcanza (sin tocar lo apartado)", "tope": " · llegó al tope"}.get(why, "") as String
				var civil := str(ud.get("funcion", "")) == "civil"
				var txt := "Repite: %s%s%s" % [str(ud.get("nombre", e.repeat)), " · hasta %d aldeanos" % sim.villager_cap(e.owner) if civil else "", frena]
				Hud.draw_bucle(self, Vector2(x + 6, hy0 - 6.0), 5.5, Palette.UI_ACCENT)
				hints.insert(0, ["     " + txt, Hud.font, 13, Palette.UI_ACCENT if why == "" else Palette.UI_DIM])
				if civil:
					for j in 2:
						var br := Rect2(size.x - 70 + j * 28, hy0 - 15.0, 24, 20)
						var bsb := StyleBoxFlat.new()
						bsb.set_corner_radius_all(4)
						bsb.bg_color = Palette.velo(0.08)
						draw_style_box(bsb, br)
						draw_string(Hud.font_b, br.position + Vector2(0, 15), "−" if j == 0 else "+", HORIZONTAL_ALIGNMENT_CENTER, br.size.x, Hud.ts(15), Palette.UI_TEXT)
						var sg := -1 if j == 0 else 1
						_hits.append([br, func() -> void: hud.ctrl.cambiar_tope_aldeanos(sg)])
			# --- fin frente 1 ---
			var p: Dictionary = sim.players[e.owner]
			if not e.queue.is_empty() and e.queue_progress == 0 and p["pop"] >= p["pop_cap"]:
				hints.append(["Población llena: construí casas", Hud.font_b, 14, Palette.UI_BAD])
			elif e.queue.is_empty() and e.repeat == "":
				hints.append(["Clic derecho en el mapa: punto de reunión", Hud.font, 13, Palette.UI_DIM])
		var hy := g("ayuda_y", (148.0 if hints.size() < 2 else 146.0) + dy)
		for h in hints:
			draw_string(h[1], Vector2(x, hy), h[0], HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 16, maxi(11, EstadoCasilla._fit(h[1], h[0], Hud.ts(h[2]), size.x - x - 16)), h[3]) # --- proceso/106 --- achicada si no entra
			hy += g("ayuda_paso", 16.0)

	func _status(e: SimEntity) -> String:
		match e.order:
			O.IDLE:
				return "Inactivo"
			O.MOVE:
				return "En marcha"
			O.ATTACK_MOVE:
				return "Patrullando" if e.patrol else "Avanzando en combate" # --- órdenes ---
			O.HOLD:
				return "Mantiene la posición" # --- órdenes ---
			O.ATTACK:
				return "Combatiendo"
			O.GATHER:
				return "Recolectando %s" % Palette.RES_NAMES.get(e.gather_kind, "").to_lower()
			O.RETURN:
				return "Llevando %s al depósito" % Palette.RES_NAMES.get(e.carry_res, "").to_lower()
			O.BUILD:
				return "Construyendo"
		return ""

	# --- veterano ronda 4 --- (panel de varias unidades, como AoE4)
	## Hasta MULTI_COLS × 3 unidades: un retrato por unidad con su barra de vida. Más: uno por
	## tipo con la cantidad y la vida sumada. Clic: deja esa unidad (o ese tipo); Mayús + clic:
	## la saca (o saca el tipo); Ctrl + clic: deja ese tipo; Ctrl + Mayús + clic: saca ese tipo.
	const MULTI_COLS := 11
	const MULTI_LADO := 40.0
	const MULTI_PASO := 44.0
	# --- fluidez 5 --- fondo por función en los retratos (veterano, ronda 7, §7.2): se distingue
	# el ejército mixto sin leer el glifo. El borde queda con el color del jugador.
	const FONDO_FUNCION := {"civil": Color("5f8a45"), "a_pie": Color("a8443a"), "montado": Color("c48a2c"), "asedio": Color("566c92")}

	static func clase_funcion(def: Dictionary) -> String:
		var fn := str(def.get("funcion", ""))
		if fn == "civil":
			return "civil"
		if fn == "asedio" or def.get("navega", false):
			return "asedio"
		return "montado" if def.get("montado", false) else "a_pie"

	func _fondo_retrato(sb: StyleBoxFlat, def: Dictionary, owner: int) -> void:
		sb.bg_color = Color(FONDO_FUNCION[clase_funcion(def)], 0.42)
		sb.border_color = Color(Palette.team(owner), 0.55) if owner >= 0 else Palette.filete(0.08)
	# --- fin fluidez 5 ---

	func _multi(sel: Array[SimEntity]) -> void:
		var groups := {}
		var order: Array[String] = []
		for e in sel:
			if not groups.has(e.type):
				groups[e.type] = []
				order.append(e.type)
			groups[e.type].append(e)
		# --- proceso/106 --- columnas, filas y lados de hud_estilo.seleccion (los de antes por defecto)
		var cols := int(g("multi_cols", MULTI_COLS))
		var filas := int(g("multi_filas", 3))
		var por_unidad := sel.size() <= cols * filas
		# Pocas: retratos más grandes (dos filas de 64 en vez de tres de 44).
		var lado := g("multi_lado", MULTI_LADO) if sel.size() > 16 else g("multi_lado_grande", 56.0)
		var paso := g("multi_paso", MULTI_PASO) if sel.size() > 16 else g("multi_paso_grande", 61.0)
		var ancho_ret := 14.0 + cols * g("multi_paso", MULTI_PASO)
		# --- interfaz como AoE4 --- (proceso/67) cabecera: qué hay elegido y cuántas
		var e0: SimEntity = sel[0]
		_cabecera(e0.owner)
		var titulo := "%d tipos" % order.size()
		if order.size() == 1:
			titulo = Textos.nombre_de(hud.sim, e0.owner, e0.def, e0.type)
			var comun := Grilla.comun(hud.sim.data, hud.sim.dp(e0.owner), e0.type) if e0.owner >= 0 else ""
			if comun != "":
				titulo = "%s · %s" % [comun, titulo]
		draw_string(Hud.font_b, Vector2(14, g("nombre_y", 30)), titulo, HORIZONTAL_ALIGNMENT_LEFT, size.x - 180, EstadoCasilla._fit(Hud.font_b, titulo, Hud.ts(20), size.x - 180), Palette.UI_TEXT)
		var cuantas := "%d elegidas" % sel.size()
		draw_string(Hud.font_b, Vector2(0, g("nombre_y", 30)), cuantas, HORIZONTAL_ALIGNMENT_RIGHT, size.x - 16, Hud.ts(18), Palette.UI_TEXT)
		var y0 := Hud.MARCO.num("multi_y", 58, "seleccion")
		var x := 14.0
		var y := y0
		if por_unidad:
			for type in order:
				for e: SimEntity in groups[type]:
					var r := Rect2(x, y, lado, lado)
					var sb := StyleBoxFlat.new()
					sb.set_corner_radius_all(5)
					sb.bg_color = Color(Palette.team(e.owner), 0.18) if e.owner >= 0 else Palette.filete(0.05)
					sb.border_color = Palette.filete(0.08)
					sb.set_border_width_all(1)
					_fondo_retrato(sb, e.def, e.owner) # --- fluidez 5 ---
					draw_style_box(sb, r)
					hud.ficha.zone(self, r, {"id": e.id}) # --- ficha ---
					var rt := Retratos.de(hud.sim, e) # --- aldeanos por retrato ---
					if not rt.is_empty():
						Retratos.dibujar(self, rt, r.grow(-2), "chico")
					else:
						Glyphs.draw(self, Glyphs.resolve(e.def, type), r.grow(-lado * 0.18), Palette.UI_TEXT)
					var k := float(e.hp) / float(maxi(1, e.hp_max))
					_bar(Rect2(r.position.x + 2, r.end.y + 3, r.size.x - 4, 5), k, Palette.UI_GOOD if k * 3.0 > 1.0 else Palette.UI_BAD)
					var id := e.id
					var t: String = type
					_hits.append([r, func(shift: bool, ctrl: bool) -> void: _clic_multi(t, id, shift, ctrl)])
					x += paso
					if x + lado > ancho_ret:
						x = 14.0
						y += lado + 12.0
		else:
			for type in order:
				var list: Array = groups[type]
				var tl := g("tipo_lado", 66)
				var r := Rect2(x, y, tl, tl)
				var sb := StyleBoxFlat.new()
				sb.set_corner_radius_all(7)
				sb.bg_color = Color(Palette.team(hud.local), 0.18)
				sb.border_color = Palette.filete(0.08)
				sb.set_border_width_all(1)
				_fondo_retrato(sb, (list[0] as SimEntity).def, (list[0] as SimEntity).owner) # --- fluidez 5 ---
				draw_style_box(sb, r)
				hud.ficha.zone(self, r, {"id": (list[0] as SimEntity).id, "n": list.size()}) # --- ficha ---
				var rt := Retratos.de(hud.sim, list[0]) # --- aldeanos por retrato ---
				if not rt.is_empty():
					Retratos.dibujar(self, rt, r.grow(-2), "chico")
				else:
					Glyphs.draw(self, Glyphs.resolve((list[0] as SimEntity).def, type), r.grow(-12), Palette.UI_TEXT)
				draw_string(Hud.font_b, r.position + Vector2(0, r.size.y - 6), str(list.size()), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 6, Hud.ts(16), Palette.UI_ACCENT)
				var hp := 0
				var hpm := 0
				for e: SimEntity in list:
					hp += e.hp
					hpm += e.hp_max
				_bar(Rect2(r.position.x + 4, r.end.y + 4, r.size.x - 8, 4), float(hp) / float(maxi(1, hpm)), Palette.UI_GOOD)
				var t: String = type
				_hits.append([r, func(shift: bool, ctrl: bool) -> void: _clic_multi(t, -1, shift, ctrl)])
				x += g("tipo_paso", 74)
				if x + tl > ancho_ret:
					x = 14
					y += g("tipo_fila", 80)
		# Resumen a la derecha: cuántas y qué hacen los modificadores.
		var rx := ancho_ret + 4.0
		var rw := size.x - rx - 12.0
		# --- proceso/106 --- contados desde abajo (con el alto de antes quedaba igual: 150…198 de 210)
		draw_string(Hud.font, Vector2(rx, size.y - 60), "Mayús+clic", HORIZONTAL_ALIGNMENT_RIGHT, rw, Hud.ts(11), Palette.UI_DIM)
		draw_string(Hud.font, Vector2(rx, size.y - 46), "saca", HORIZONTAL_ALIGNMENT_RIGHT, rw, Hud.ts(11), Palette.UI_DIM)
		draw_string(Hud.font, Vector2(rx, size.y - 26), "Ctrl+clic", HORIZONTAL_ALIGNMENT_RIGHT, rw, Hud.ts(11), Palette.UI_DIM)
		draw_string(Hud.font, Vector2(rx, size.y - 12), "ese tipo", HORIZONTAL_ALIGNMENT_RIGHT, rw, Hud.ts(11), Palette.UI_DIM)
		# --- casillas --- (jugador nuevo, ronda 4: con aldeanos elegidos el panel no decía qué
		# hacer, como sí dice el centro «punto de reunión»). Abajo, si los retratos dejan lugar.
		var fondo := y + (lado + 12.0 if por_unidad else g("tipo_fila", 80.0))
		if x <= 14.0:
			fondo = y # la última fila quedó vacía
		var lines := ayuda_multi(sel, hud.local)
		var ly := size.y - 12.0 - 17.0 * (lines.size() - 1)
		if not lines.is_empty() and ly - 12.0 >= fondo:
			for ln in lines:
				draw_string(Hud.font, Vector2(14, ly), ln, HORIZONTAL_ALIGNMENT_LEFT, rx - 22.0, EstadoCasilla._fit(Hud.font, ln, Hud.ts(13), rx - 22.0), Palette.UI_DIM)
				ly += 17.0

	## Renglones de ayuda para una selección de varias unidades propias (teclas según Teclas).
	static func ayuda_multi(sel: Array[SimEntity], local: int) -> Array[String]:
		var civil := false
		var mil := false
		for e in sel:
			if e.owner != local or not e.is_unit():
				return []
			civil = civil or e.fn == "civil"
			mil = mil or e.is_military()
		var k := func(name: String, fb: int) -> String: return Controller.etiqueta(Grilla.fija(name, fb))
		var out: Array[String] = []
		if civil:
			out.append("Clic derecho en un árbol, arbusto, veta o animal: juntan. En una obra: construyen.")
			if Teclas.construir_por_edad: # --- proceso 91 ---
				out.append("%s %s %s %s Edades I–IV · %s Detener · %s Refugio" % [Controller.etiqueta(0), Controller.etiqueta(1), Controller.etiqueta(2), Controller.etiqueta(3), k.call("detener", 5), k.call("refugio", 7)])
			else:
				out.append("%s Economía · %s Militar · %s Detener · %s Refugio" % [k.call("economia", 0), k.call("militar", 1), k.call("detener", 5), k.call("refugio", 7)])
		elif mil:
			out.append("Clic derecho: mover o atacar. %s y clic: avanzan peleando con lo que encuentren." % k.call("atacar", 4))
			out.append("Ctrl + número: grupo · %s Detener · %s Refugio" % [k.call("detener", 5), k.call("refugio", 7)])
		return out

	## Clic en un retrato del panel de varias: `id` -1 es el retrato de un tipo.
	func _clic_multi(type: String, id: int, shift: bool, ctrl: bool) -> void:
		var keep: Array[int] = []
		for e in hud.ctrl.selected_entities():
			var mismo_tipo := e.type == type
			var quedar: bool
			if ctrl and shift:
				quedar = not mismo_tipo
			elif ctrl or id < 0:
				quedar = mismo_tipo != (shift and not ctrl)
			elif shift:
				quedar = e.id != id
			else:
				quedar = e.id == id
			if quedar:
				keep.append(e.id)
		hud.ctrl.select_ids(keep)
	# --- fin veterano ronda 4 ---

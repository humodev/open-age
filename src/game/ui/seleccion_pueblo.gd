class_name SeleccionPueblo
extends Control
## Pantalla de elección de pueblo, como la de AoE4 (proceso/74-seleccion-de-pueblo): a la izquierda
## los estandartes de los seis pueblos y el de «al azar»; a la derecha, la ficha del elegido con su
## hito pintado de fondo, los retratos del aldeano y la aldeana, cómo funciona (motor, bonos,
## unidades, edificios, hitos por edad, pico de la III, unidad de los sitios) y cómo jugarla.
## Todo sale de los datos (FichaPueblo). Flechas o clic para elegir, Intro para confirmar, Esc
## para volver. La abren el menú (tu pueblo y el rival), la partida a medida y la sala de red; los
## menús desplegables de siempre quedan como reserva.

signal elegido(clave: String)
signal jugar(clave: String)
signal volver

var titulo := "Elegí tu pueblo"
var con_jugar := false
var claves: Array = []      # los pueblos y, al final, "azar"
var actual := 0

var _data: SimData
var _fichas := {}
var _grilla: GridContainer
var _tarjetas: Array[Button] = []
var _izq: VBoxContainer
var _det: Control           # panel de la ficha (dibuja el papel, la faja del pueblo y el hito)
var _scroll: ScrollContainer
var _cuerpo: VBoxContainer
var _cols: GridContainer    # las dos columnas de la ficha (una sola si no entra)
var _b_jugar: Button
var _b_elegir: Button
var _b_volver: Button
var _cabe := Vector2.ZERO
var _pista: PanelContainer


## Abre la pantalla encima de `padre`. `al_elegir(clave)` recibe "azar" o la clave del pueblo.
static func abrir(padre: Node, inicial: String, p_titulo: String, p_con_jugar: bool, al_elegir: Callable, al_jugar: Callable = Callable()) -> SeleccionPueblo:
	var s := SeleccionPueblo.new()
	s.titulo = p_titulo
	s.con_jugar = p_con_jugar
	s._inicial = inicial
	padre.add_child(s)
	s.elegido.connect(func(k: String) -> void:
		al_elegir.call(k)
		s.queue_free())
	if al_jugar.is_valid():
		s.jugar.connect(func(k: String) -> void:
			al_jugar.call(k)
			s.queue_free())
	s.volver.connect(func() -> void: s.queue_free())
	return s


var _inicial := ""


func _ready() -> void:
	Hud.load_fonts()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = MenuColorido.tema() # --- proceso/108 --- hover, foco, deshabilitado y ayudas accesibles
	_data = Textos.datos(SimData.load_default())
	claves = _data.civs.keys().filter(func(k: String) -> bool: return not _data.civs[k].civ.get("solo_ia", false))
	claves.sort()
	claves.append("azar")
	for k in claves:
		_fichas[k] = FichaPueblo.de(_data, k)
	actual = maxi(0, claves.find(_inicial if _inicial != "" else "azar"))

	var marco := MarginContainer.new()
	marco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for lado in ["left", "right", "top", "bottom"]:
		marco.add_theme_constant_override("margin_" + lado, 30)
	add_child(marco)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	marco.add_child(vb)
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 16)
	vb.add_child(cab)
	cab.add_child(_lbl(titulo, 34, Palette.UI_TEXT, true))
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(esp)
	var ayuda := _lbl("Flechas o clic: elegir · Intro: %s · Esc: volver" % ("jugar" if con_jugar else "elegir"), 15, Palette.UI_DIM)
	ayuda.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cab.add_child(ayuda)

	var cuerpo := HBoxContainer.new()
	cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 26)
	vb.add_child(cuerpo)
	_izq = VBoxContainer.new()
	_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_izq.size_flags_stretch_ratio = float(FichaPueblo.cfg().get("columna_tarjetas_pct", 36))
	_izq.add_theme_constant_override("separation", 14)
	cuerpo.add_child(_izq)
	_grilla = GridContainer.new()
	_grilla.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_grilla.add_theme_constant_override("h_separation", 12)
	_grilla.add_theme_constant_override("v_separation", 12)
	_izq.add_child(_grilla)
	for i in claves.size():
		_tarjetas.append(_tarjeta(i))
		_grilla.add_child(_tarjetas[i])
	var botones := HFlowContainer.new()
	botones.add_theme_constant_override("h_separation", 10)
	botones.add_theme_constant_override("v_separation", 8)
	_izq.add_child(botones)
	_b_volver = _boton("Volver", func() -> void: volver.emit())
	botones.add_child(_b_volver)
	_b_elegir = _boton("Elegir", func() -> void: elegido.emit(claves[actual]))
	botones.add_child(_b_elegir)
	if con_jugar:
		_b_jugar = _boton("Jugar", func() -> void: jugar.emit(claves[actual]))
		_b_jugar.add_theme_font_size_override("font_size", Hud.ts(22))
		botones.add_child(_b_jugar)

	_det = Control.new()
	_det.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_det.size_flags_stretch_ratio = 100.0 - _izq.size_flags_stretch_ratio
	_det.clip_contents = true
	_det.draw.connect(_dibujar_ficha)
	cuerpo.add_child(_det)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true # --- proceso/108 --- con Tab, lo enfocado queda a la vista
	_det.add_child(_scroll)
	_pista = PanelContainer.new() # --- proceso/108 --- la ayuda de lo enfocado con el teclado
	_pista.name = "Pista"
	_pista.visible = false
	_pista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pista.add_theme_stylebox_override("panel", theme.get_stylebox("panel", "TooltipPanel"))
	var pl := Label.new() # sin cortar sola: el texto ya viene en renglones (MenuColorido.envolver)
	pl.add_theme_color_override("font_color", theme.get_color("font_color", "TooltipLabel"))
	pl.add_theme_font_size_override("font_size", theme.get_font_size("font_size", "TooltipLabel"))
	_pista.add_child(pl)
	_det.add_child(_pista)
	_det.resized.connect(func() -> void:
		var m := 34.0
		_scroll.position = Vector2(m, m)
		_scroll.size = _det.size - Vector2(m, m) * 2.0
		_cuerpo.custom_minimum_size.x = _scroll.size.x - 14.0
		_cols.columns = 2 if _scroll.size.x >= 860.0 * (1.0 if not Opciones.texto_grande else 1.2) else 1)
	_cuerpo = VBoxContainer.new()
	_cuerpo.add_theme_constant_override("separation", 12)
	_scroll.add_child(_cuerpo)
	_cols = GridContainer.new()
	_cols.columns = 2
	resized.connect(_acomodar)
	_mostrar()
	_acomodar.call_deferred()
	_tarjetas[actual].grab_focus.call_deferred()


# ---------------------------------------------------------------- Tarjetas

func _tarjeta(i: int) -> Button:
	var k: String = claves[i]
	var f: Dictionary = _fichas[k]
	var b := Button.new()
	b.name = "Tarjeta_" + k
	b.focus_mode = Control.FOCUS_ALL
	b.tooltip_text = MenuColorido.envolver("%s\n%s" % [f["nombre"], f["descripcion"]]) # --- proceso/108 --- en renglones
	var vacio := StyleBoxEmpty.new()
	for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, vacio)
	var col := VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.add_theme_constant_override("separation", 2)
	b.add_child(col)
	var tr := TextureRect.new()
	tr.name = "Emblema"
	tr.texture = FichaPueblo.emblema(k)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(tr)
	var n := _lbl(f["nombre"], 17, Palette.UI_TEXT, true)
	n.name = "Nombre"
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(n)
	var d := _lbl(_pips(f) if k != "azar" else "", 14, Palette.UI_DIM)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(d)
	b.pressed.connect(func() -> void: _elegir(i))
	b.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.double_click and ev.button_index == MOUSE_BUTTON_LEFT:
			_confirmar())
	b.focus_entered.connect(func() -> void: _elegir(i))
	b.draw.connect(func() -> void: _dibujar_tarjeta(b, i))
	b.mouse_entered.connect(b.queue_redraw)
	b.mouse_exited.connect(b.queue_redraw)
	b.focus_exited.connect(b.queue_redraw)
	return b


## «●●○ Media»: la dificultad con puntos y con palabra (no solo color).
func _pips(f: Dictionary) -> String:
	var n := int(f.get("pips", 2))
	return "●".repeat(n) + "○".repeat(3 - n) + "  " + str(f.get("dificultad_nombre", ""))


## --- proceso/108 --- (data/interfaz.json → estados_menu.<tema>.tarjeta) Cada estado se ve sin el
## color: la elegida, marco grueso y muesca; el hover, filete de tinta y subrayado bajo el nombre; el
## foco del teclado o del mando, un anillo afuera, separado del marco (también sobre la elegida).
func _dibujar_tarjeta(b: Button, i: int) -> void:
	var r := Rect2(Vector2.ZERO, b.size)
	var sel := i == actual
	var e: Dictionary = MenuColorido.estados().get("tarjeta", {})
	var acento: Color = e.get("sel", Palette.UI_ACCENT)
	if sel:
		var spx := float(e.get("sel_px", 3))
		b.draw_rect(r, Color(acento, float(e.get("sel_relleno_alfa", 0.16))))
		b.draw_rect(r.grow(-spx * 0.5), acento, false, spx)
		var c := Vector2(r.size.x * 0.5, spx * 0.5)
		b.draw_colored_polygon(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(10, 0), c + Vector2(0, 10)]), acento)
	if b.is_hovered() and not b.disabled:
		var hc: Color = e.get("hover_borde", Palette.UI_TEXT)
		var hpx := float(e.get("hover_px", 2))
		if not sel:
			b.draw_rect(r, Color(hc, float(e.get("hover_relleno_alfa", 0.06))))
			b.draw_rect(r.grow(-hpx * 0.5), Color(hc, float(e.get("hover_alfa", 0.85))), false, hpx)
		var n := b.find_child("Nombre", true, false) as Label
		if n != null:
			var nr := Rect2(n.get_global_rect().position - b.get_global_rect().position, n.size)
			var w := minf(nr.size.x - 8.0, Hud.font_b.get_string_size(n.text, HORIZONTAL_ALIGNMENT_LEFT, -1, n.get_theme_font_size("font_size")).x)
			var sub := float(e.get("hover_subrayado_px", 3))
			b.draw_rect(Rect2(nr.get_center().x - w * 0.5, nr.end.y - 1.0, w, sub), Color(hc, float(e.get("hover_alfa", 0.85))))
	if b.has_focus():
		var fr := r
		MenuColorido.anillo(b.get_canvas_item(), fr, e.get("foco", Palette.UI_TEXT), float(e.get("foco_px", 3)), float(e.get("foco_aire_px", 2)), 4)


## Tamaño de las tarjetas para que las siete entren en la columna sin barra (1366×768 a 4K).
func _acomodar() -> void:
	if _grilla == null:
		return
	var disp := Vector2(_izq.size.x, _izq.size.y - 70.0)
	if disp.x <= 0 or disp.y <= 0 or disp == _cabe:
		return
	_cabe = disp
	var cfg := FichaPueblo.cfg()
	var mx: Array = cfg.get("tarjeta_px", [150, 200])
	var mn: Array = cfg.get("tarjeta_min_px", [96, 128])
	var extra := float(Hud.ts(17) + Hud.ts(14)) + 26.0
	var gap := 12.0
	var mejor := Vector2(float(mn[0]), float(mn[1]))
	var mejor_c := 4
	for c in range(1, claves.size() + 1):
		var filas := ceili(claves.size() / float(c))
		var w := minf(float(mx[0]), (disp.x - gap * (c - 1)) / c)
		var h_em := w * float(mx[1]) / float(mx[0])
		var h_tot := filas * (h_em + extra) + gap * (filas - 1)
		if h_tot > disp.y:
			h_em = (disp.y - gap * (filas - 1)) / filas - extra
			w = h_em * float(mx[0]) / float(mx[1])
		if w > mejor.x + 0.5 or (absf(w - mejor.x) <= 0.5 and c > mejor_c):
			mejor = Vector2(w, h_em)
			mejor_c = c
	_grilla.columns = mejor_c
	for t in _tarjetas:
		t.custom_minimum_size = Vector2(floorf(mejor.x), floorf(mejor.y + extra))


# ---------------------------------------------------------------- Teclado y ratón

func _input(ev: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	# --- proceso/108 --- con el mando: B vuelve (la cruz ya mueve el foco y A aprieta)
	if ev is InputEventJoypadButton and ev.pressed and ev.is_action("ui_cancel"):
		get_viewport().set_input_as_handled()
		volver.emit()
		return
	if not (ev is InputEventKey) or not ev.pressed:
		return
	var foco := get_viewport().gui_get_focus_owner()
	var en_boton := foco != null and foco in [_b_volver, _b_elegir, _b_jugar]
	var k := ev as InputEventKey
	var paso := 0
	match k.keycode:
		KEY_LEFT: paso = -1
		KEY_RIGHT: paso = 1
		KEY_UP: paso = -maxi(1, _grilla.columns)
		KEY_DOWN: paso = maxi(1, _grilla.columns)
		KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			volver.emit()
			return
		KEY_ENTER, KEY_KP_ENTER:
			if en_boton:
				return
			get_viewport().set_input_as_handled()
			_confirmar()
			return
		_: return
	get_viewport().set_input_as_handled()
	var n := clampi(actual + paso, 0, claves.size() - 1)
	if paso != 0 and n == actual:
		n = posmod(actual + signi(paso), claves.size())
	_elegir(n)
	_tarjetas[n].grab_focus()


func _confirmar() -> void:
	if con_jugar:
		jugar.emit(claves[actual])
	else:
		elegido.emit(claves[actual])


func _elegir(i: int) -> void:
	if i == actual and _cuerpo.get_child_count() > 0:
		return
	actual = i
	for t in _tarjetas:
		t.queue_redraw()
	_mostrar()


func clave_actual() -> String:
	return claves[actual]


# ---------------------------------------------------------------- Ficha

func _dibujar_ficha() -> void:
	var k: String = claves[actual]
	var r := Rect2(Vector2(10, 10), _det.size - Vector2(20, 20))
	var antes: String = Hud.MARCO.pueblo
	Hud.MARCO.set_pueblo(k if k != "azar" else "")
	if Hud.MARCO.pintado():
		Hud.MARCO.panel_pintado(_det.get_canvas_item(), r)
	else:
		Hud.MARCO.panel(_det, r)
	Hud.MARCO.set_pueblo(antes)
	# El hito pintado del pueblo, grande y bajo, abajo a la derecha, oscurecido para que el texto
	# se siga leyendo; con un degradé del papel hacia la izquierda.
	var f: Dictionary = _fichas[k]
	var a := ArtePueblo.arte(k, str(f.get("fondo", ""))) if k != "azar" else {}
	if not a.is_empty():
		var lado := minf(r.size.y * 0.95, r.size.x * 0.62)
		var dst := Rect2(r.end - Vector2(lado, lado) - Vector2(16, 12), Vector2(lado, lado))
		# --- menú colorido --- (proceso/80) con el tema claro, el hito lavado sobre el algodón
		_det.draw_texture_rect(a["tex"], dst, false, mod_fondo())
		var fondo := Color(Hud.MARCO.color("fondo_abajo", "13110e")) if Palette.claro() else Color("13110e")
		var izq := dst.position.x
		_det.draw_polygon(PackedVector2Array([Vector2(izq, dst.position.y), Vector2(izq + lado * 0.45, dst.position.y), Vector2(izq + lado * 0.45, dst.end.y), Vector2(izq, dst.end.y)]),
			PackedColorArray([Color(fondo, 0.85), Color(fondo, 0.0), Color(fondo, 0.0), Color(fondo, 0.85)]))
		_det.draw_rect(Rect2(dst.position.x, dst.position.y, lado, lado * 0.22), Color(fondo, 0.0))
		# --- proceso/108 --- respaldo del texto sobre el cuadro: un velo del papel encima del hito,
		# para que la letra atenuada siga a 4,5:1 sobre lo más oscuro (o claro) de la pintura
		# (estados_menu.<tema>.ficha_velo; lo mide tests/menu_contraste.gd con cada cuadro).
		var ev := MenuColorido.estados()
		_det.draw_rect(dst, Color(ev.get("ficha_velo", Palette.UI_BG), float(ev.get("ficha_velo_alfa", 0.0))))


## Modulado del hito pintado de fondo (lo usa también tests/menu_contraste.gd).
static func mod_fondo() -> Color:
	var alfa := float(FichaPueblo.cfg().get("fondo_alfa", 0.42))
	return Color(1, 1, 1, alfa * 0.6) if Palette.claro() else Color(0.5, 0.47, 0.43, alfa)


func _mostrar() -> void:
	for ch in _cuerpo.get_children():
		_cuerpo.remove_child(ch)
		if ch != _cols:
			ch.queue_free()
	for ch in _cols.get_children():
		_cols.remove_child(ch)
		ch.queue_free()
	var k: String = claves[actual]
	var f: Dictionary = _fichas[k]
	_det.queue_redraw()
	_scroll.scroll_vertical = 0

	# Cabecera: emblema, nombre (original y en castellano), época, dificultad y los retratos.
	var cab := HBoxContainer.new()
	cab.add_theme_constant_override("separation", 18)
	_cuerpo.add_child(cab)
	var em := TextureRect.new()
	var ep: Array = FichaPueblo.cfg().get("emblema_ficha_px", [96, 128])
	em.custom_minimum_size = Vector2(float(ep[0]), float(ep[1]))
	em.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	em.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	em.texture = FichaPueblo.emblema(k)
	cab.add_child(em)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	cab.add_child(info)
	var nom := _lbl(f["nombre"], 40, Palette.UI_TEXT, true)
	nom.name = "NombrePueblo"
	info.add_child(nom)
	if f.get("original", "") != "":
		var orig: String = f["castellano"] if f["original"] == f["nombre"] else "%s · %s" % [f["original"], f["castellano"]]
		info.add_child(_wrap(orig, 16, Palette.UI_DIM))
	if f.get("region", "") != "":
		info.add_child(_lbl(f["region"], 17, Palette.UI_ACCENT, true))
	if k != "azar":
		var dif := _lbl("Dificultad: " + _pips(f), 16, Palette.UI_TEXT)
		dif.tooltip_text = str(f.get("dificultad_motivo", ""))
		dif.mouse_filter = Control.MOUSE_FILTER_STOP
		info.add_child(dif)
		for sx in ["m", "f"]:
			cab.add_child(_retrato(k, sx, f["aldeano"]))
	_cuerpo.add_child(_wrap(f["descripcion"], 18, Palette.UI_TEXT))
	if k == "azar":
		_cuerpo.add_child(_wrap("Cualquiera de los seis: " + ", ".join(claves.slice(0, claves.size() - 1).map(func(c: String) -> String: return _fichas[c]["nombre"])) + ".", 16, Palette.UI_DIM))
		return
	_cuerpo.add_child(_cols)
	_cols.add_theme_constant_override("h_separation", 30)
	_cols.add_theme_constant_override("v_separation", 12)
	var a := VBoxContainer.new()
	var b := VBoxContainer.new()
	for c: VBoxContainer in [a, b]:
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.add_theme_constant_override("separation", 8)
		_cols.add_child(c)

	# Columna 1: cómo funciona (motor y bonos) y cómo jugarla.
	a.add_child(_titulo("Su motor"))
	a.add_child(_rico("[b]%s[/b]. %s" % [f["motor_titulo"], f["motor_texto"]], 16))
	a.add_child(_titulo("Bonos clave"))
	var bon := ""
	for s: String in f["bonos"]:
		bon += "•  " + s + "\n"
	a.add_child(_rico(bon.strip_edges(), 16))
	a.add_child(_titulo("Cómo jugarla"))
	var pasos := ["Apertura", "Medio juego", "Final"]
	var cj := ""
	for i in (f["como_jugar"] as Array).size():
		cj += "[b]%d · %s.[/b] %s\n" % [i + 1, pasos[mini(i, 2)], f["como_jugar"][i]]
	a.add_child(_rico(cj.strip_edges(), 16))
	a.add_child(_rico("[color=#%s]Flojo en:[/color] %s" % [Palette.UI_DIM.to_html(false), f["debilidad"]], 15))

	# Columna 2: unidades, edificios, hitos por edad, pico de la III y unidad de los sitios.
	b.add_child(_titulo("Unidades propias"))
	b.add_child(_fichas_de(k, f["unidades"], true))
	if not (f["edificios"] as Array).is_empty():
		b.add_child(_titulo("Edificios propios"))
		b.add_child(_fichas_de(k, f["edificios"], true))
	b.add_child(_titulo("Hitos: uno de dos por edad"))
	for h: Dictionary in f["hitos"]:
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 8)
		var ed := _lbl("%s" % Sim._roman(int(h["edad"])), 18, Palette.UI_ACCENT, true)
		ed.custom_minimum_size.x = 34
		ed.tooltip_text = "Edad %s · %s" % [Sim._roman(int(h["edad"])), h["nombre_edad"]]
		ed.mouse_filter = Control.MOUSE_FILTER_STOP
		fila.add_child(ed)
		var ops := HFlowContainer.new()
		ops.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ops.add_theme_constant_override("h_separation", 6)
		for j in (h["opciones"] as Array).size():
			if j > 0:
				var o := _lbl("o", 15, Palette.UI_DIM)
				o.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ops.add_child(o)
			ops.add_child(_chip(k, h["opciones"][j], false))
		fila.add_child(ops)
		b.add_child(fila)
	if f.has("pico"):
		b.add_child(_titulo("Su pico de la III"))
		b.add_child(_fila_texto(k, f["pico"]))
	b.add_child(_titulo("Toma los sitios sagrados"))
	b.add_child(_fila_texto(k, f["guia"]))
	_accesibles(_cuerpo)


## --- proceso/108 --- Lo que tiene ayuda en la ficha (dificultad, unidades, edificios, hitos, edad)
## se alcanza con Tab o con el mando, con filete en hover y anillo en foco; con el foco, la ayuda
## sale en la pista de abajo (o de arriba, si taparía lo enfocado), sin depender del ratón.
func _accesibles(n: Node) -> void:
	for ch in n.get_children():
		if ch is Control and (ch as Control).tooltip_text != "" and (ch as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
			var c := ch as Control
			c.tooltip_text = MenuColorido.envolver(c.tooltip_text)
			c.focus_mode = Control.FOCUS_ALL
			c.draw.connect(func() -> void: _dibujar_chip(c))
			c.mouse_entered.connect(func() -> void:
				c.set_meta("hover", true)
				c.queue_redraw())
			c.mouse_exited.connect(func() -> void:
				c.set_meta("hover", false)
				c.queue_redraw())
			c.focus_entered.connect(func() -> void:
				c.queue_redraw()
				_mostrar_pista(c))
			c.focus_exited.connect(func() -> void:
				c.queue_redraw()
				_pista.visible = false)
		_accesibles(ch)


func _dibujar_chip(c: Control) -> void:
	var e: Dictionary = MenuColorido.estados().get("chip", {})
	var r := Rect2(Vector2.ZERO, c.size).grow(3)
	if c.has_focus():
		MenuColorido.anillo(c.get_canvas_item(), r, e.get("foco", Palette.UI_TEXT), float(e.get("foco_px", 2)), 1.0, 4)
	elif c.get_meta("hover", false):
		var px := float(e.get("hover_px", 2))
		c.draw_rect(r.grow(-px * 0.5), e.get("hover_borde", Palette.UI_TEXT), false, px)


func _mostrar_pista(c: Control) -> void:
	var l := _pista.get_child(0) as Label
	l.text = c.tooltip_text
	_pista.reset_size()
	_pista.visible = true
	await get_tree().process_frame
	if not is_instance_valid(c) or not c.has_focus():
		return
	var cr := c.get_global_rect()
	var abajo := Vector2(_det.size.x - _pista.size.x - 40.0, _det.size.y - _pista.size.y - 40.0)
	_pista.position = abajo
	if Rect2(_det.global_position + abajo, _pista.size).intersects(cr.grow(6)):
		_pista.position = Vector2(abajo.x, 40.0)


func _fichas_de(k: String, items: Array, con_edad: bool) -> HFlowContainer:
	var fl := HFlowContainer.new()
	fl.add_theme_constant_override("h_separation", 8)
	fl.add_theme_constant_override("v_separation", 6)
	for it: Dictionary in items:
		fl.add_child(_chip(k, it, con_edad))
	return fl


## Ícono pintado (o el glifo) con el nombre; la ayuda dice la edad y qué hace.
func _chip(k: String, it: Dictionary, con_edad: bool) -> Control:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	hb.mouse_filter = Control.MOUSE_FILTER_STOP
	var nombre: String = it["nombre"] + (" (%s)" % it["comun"] if str(it.get("comun", "")) != "" else "")
	hb.tooltip_text = "%s · %s la edad %s%s\n%s" % [nombre, "lleva a" if it.has("estrategia") else "desde", Sim._roman(int(it["edad"])), " · élite" if it.get("elite", false) else "", it["desc"]]
	if str(it.get("estrategia", "")) != "": # --- proceso/87 --- el plan que abre el hito
		hb.tooltip_text += "\nPlan: " + str(Controller.ESTRATEGIAS.get(it["estrategia"], it["estrategia"]))
	hb.add_child(_icono(k, it["clave"]))
	var txt := str(it["nombre"])
	if con_edad:
		txt += "  " + Sim._roman(int(it["edad"]))
	var l := _lbl(txt, 15, Palette.UI_TEXT)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(l)
	return hb


func _fila_texto(k: String, it: Dictionary) -> Control:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	var ic := _icono(k, it["clave"])
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	hb.add_child(ic)
	var t := _rico("[b]%s[/b]. %s" % [it["nombre"], it["desc"]], 15)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(t)
	return hb


func _icono(k: String, clave: String) -> Control:
	var px := float(FichaPueblo.cfg().get("icono_px", 44)) * (1.15 if Opciones.texto_grande else 1.0)
	var a := ArtePueblo.arte(k, clave, "", true)
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, c.size)
		c.draw_rect(r, Palette.velo(0.1) if Palette.claro() else Color(0, 0, 0, 0.35))
		if not a.is_empty():
			c.draw_texture_rect(a["tex"], r.grow(-2), false)
		else: # sin arte pintado: el ícono de la grilla (data/iconos.json → tipos) o su glifo
			var kind := Iconos.de_tipo(clave)
			kind = kind if kind != "" else clave
			if not Iconos.dibujar(c, kind, r.grow(-6), Palette.UI_TEXT):
				Glyphs.draw(c, kind, r.grow(-6), Palette.UI_TEXT)
		c.draw_rect(r, Color(Palette.UI_ACCENT, 0.55), false, 1.0))
	return c


func _retrato(k: String, sx: String, nombre: String) -> Control:
	var px := float(FichaPueblo.cfg().get("retrato_px", 104))
	var a := ArtePueblo.arte(k, "aldeano", sx)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var c := Control.new()
	c.custom_minimum_size = Vector2(px, px)
	c.draw.connect(func() -> void:
		var r := Rect2(Vector2.ZERO, c.size)
		if not a.is_empty():
			c.draw_texture_rect(a["tex"], r, false)
		if not Hud.MARCO.medallon(c, r):
			c.draw_rect(r, Color(Palette.UI_ACCENT, 0.7), false, 2.0))
	v.add_child(c)
	var l := _lbl("%s · %s" % [nombre, "él" if sx == "m" else "ella"], 13, Palette.UI_DIM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = px
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	return v


# ---------------------------------------------------------------- Piezas

func _lbl(t: String, tam: int, col: Color, negrita := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", Hud.font_b if negrita else Hud.font)
	l.add_theme_font_size_override("font_size", Hud.ts(tam))
	l.add_theme_color_override("font_color", col)
	return l


func _wrap(t: String, tam: int, col: Color) -> Label:
	var l := _lbl(t, tam, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 200
	return l


func _titulo(t: String) -> Label:
	var l := _lbl(t.to_upper(), 15, Palette.UI_ACCENT, true)
	return l


func _rico(t: String, tam: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.custom_minimum_size.x = 200
	r.add_theme_font_override("normal_font", Hud.font)
	r.add_theme_font_override("bold_font", Hud.font_b)
	r.add_theme_font_size_override("normal_font_size", Hud.ts(tam))
	r.add_theme_font_size_override("bold_font_size", Hud.ts(tam))
	r.add_theme_color_override("default_color", Palette.UI_TEXT)
	r.text = t
	return r


func _boton(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(130, 48)
	b.add_theme_font_override("font", Hud.font_b)
	b.add_theme_font_size_override("font_size", Hud.ts(19))
	b.pressed.connect(cb)
	return b


func _draw() -> void:
	# Todo el fondo es el papel común: el menú queda tapado.
	draw_rect(Rect2(Vector2.ZERO, size), Color(Palette.UI_BG, 1.0) if Palette.claro() else Color(0.03, 0.03, 0.03, 0.96))
	if Hud.MARCO.pintado():
		var antes: String = Hud.MARCO.pueblo
		Hud.MARCO.set_pueblo("")
		Hud.MARCO.superficie(get_canvas_item(), Rect2(Vector2.ZERO, size))
		Hud.MARCO.set_pueblo(antes)


func _exit_tree() -> void:
	if _cols != null and not _cols.is_inside_tree():
		_cols.free()


# ---------------------------------------------------------------- Botón junto a los desplegables

## Botón con el estandarte del pueblo elegido en `ob` (0 = «Al azar», i + 1 = keys[i], como en los
## tres menús). Abre la pantalla; al elegir, selecciona en `ob` y emite su item_selected, así todo
## lo que ya escuchaba el desplegable sigue igual. Con `al_jugar`, la pantalla trae «Jugar».
static func boton_para(ob: OptionButton, keys: Array, p_titulo: String, lado := 38.0, al_jugar: Callable = Callable(), texto := "") -> Button:
	var b := Button.new()
	b.name = "BotonPueblos"
	b.custom_minimum_size = Vector2(lado, lado)
	if texto != "":
		b.text = texto
		b.add_theme_font_override("font", Hud.font_b)
		b.add_theme_font_size_override("font_size", Hud.ts(15))
		b.custom_minimum_size.x = 0.0
		b.add_theme_constant_override("icon_max_width", int(lado * 0.72))
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	else:
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = "Ver los pueblos: estandarte, cómo se juega, unidades, edificios e hitos."
	var clave_de := func() -> String: return "azar" if ob.selected <= 0 else str(keys[ob.selected - 1])
	var poner := func() -> void: b.icon = FichaPueblo.emblema(clave_de.call())
	poner.call()
	ob.item_selected.connect(func(_i: int) -> void: poner.call())
	ob.draw.connect(func() -> void: # la sala de red y el menú cambian la selección sin la señal
		if b.icon != FichaPueblo.emblema(clave_de.call()):
			poner.call())
	b.pressed.connect(func() -> void:
		if ob.disabled:
			return
		var host: Node = b
		while host.get_parent() != null and not (host is CanvasLayer) and host.get_parent() != b.get_tree().root:
			host = host.get_parent()
		var marcar := func(k: String) -> void:
			var i := 0 if k == "azar" else keys.find(k) + 1
			ob.select(i)
			ob.item_selected.emit(i)
		var j := Callable()
		if al_jugar.is_valid():
			j = func(k: String) -> void:
				marcar.call(k)
				al_jugar.call(k)
		SeleccionPueblo.abrir(host, clave_de.call(), p_titulo, al_jugar.is_valid(), marcar, j))
	return b

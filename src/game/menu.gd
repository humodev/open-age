class_name MainMenu
extends Control
## Menú de inicio sobre una partida IA contra IA de fondo.

signal play(seed_value: int, civ: String, rival: String)
signal watch(seed_value: int, civ: String, rival: String)
signal campaigns
signal arte_guerra # --- C-38 ---
signal replay
signal play_custom(args: Dictionary) # --- partida a medida ---
signal cargar(args: Dictionary) # --- fluidez 6 --- {"cargar": ruta} o {"replay": ruta}

var _seed_edit: LineEdit
var _civ: OptionButton
var _rival: OptionButton
var _info: Label
var _keys: Array = []
var _diff: OptionButton
var _map: OptionButton
var _style: OptionButton
var _style_keys: Array = []
var _map_keys: Array = []
var _plate: TextureRect
# --- lugares --- (docs/11, paso 5: de 2 a 8 jugadores y equipos)
const MODOS := [
	["1 contra 1", [0, 1]],
	["2 contra 2", [0, 1, 0, 1]],
	["3 contra 3", [0, 1, 0, 1, 0, 1]],
	["4 contra 4", [0, 1, 0, 1, 0, 1, 0, 1]],
	["Todos contra todos (4)", [0, 1, 2, 3]],
	["Todos contra todos (6)", [0, 1, 2, 3, 4, 5]],
	["Todos contra todos (8)", [0, 1, 2, 3, 4, 5, 6, 7]],
]
var _mode: OptionButton
var _slots_box: VBoxContainer
var _slot_rows: Array = [] # [civ, equipo, dificultad, estilo] por lugar (el 0 es el tuyo)
var _data: SimData
var _dif_keys: Array = [] # claves de reglas.json → dificultades, en su orden (fácil … experta)
# --- fin lugares ---
# --- opciones de partida --- (proceso/24, paso 4b; como AoE4)
var _op_sitios: CheckButton
var _op_maravilla: CheckButton # --- paso 7 ---
var _op_hitos: CheckButton
var _op_tiempo: OptionButton
var _op_recursos: OptionButton
var _op_ubic: OptionButton
var _op_pob: OptionButton # C-50 a
var _op_explorado: CheckButton # C-50 a
var _pobs: Array = [] # reglas.opciones_partida.pob_max
var _op_resumen: Label
var _tiempos: Array = [] # minutos que ofrece reglas.opciones_partida.tiempo_limite_min
# --- equipos ronda 3 --- tiempo límite por defecto en todos contra todos (opciones_partida.todos_contra_todos_tiempo_min)
var _ffa_was := false # la partida elegida era todos contra todos en el último refresco
var _ffa_auto := false # el tiempo actual lo puso el menú por ser todos contra todos (no el jugador)
var _ffa_prev := 0 # el tiempo que había antes de ponerlo solo (vuelve al salir del todos contra todos)
const RECURSOS := [["normal", "Normales"], ["medios", "Medios"], ["altos", "Altos"]]
const UBICACION := [["juntos", "Aliados juntos"], ["mezclados", "Aliados mezclados"]]
# --- fin opciones de partida ---


func _ready() -> void:
	Hud.load_fonts()
	MenuColorido.entrar() # --- menú colorido --- (proceso/80) tema claro y la faja común
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = MenuColorido.tema()
	# --- menú colorido --- el cuadro en gouache de fondo y el velo de algodón; dos páginas: el
	# inicio (botones grandes como el AoE4) y «Jugar» (la escaramuza de siempre).
	MenuColorido.fondo(self)
	_inicio = Control.new()
	_inicio.name = "Inicio"
	_inicio.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_inicio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_inicio)
	_pagina_jugar = Control.new()
	_pagina_jugar.name = "Jugar"
	_pagina_jugar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pagina_jugar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pagina_jugar.visible = false
	add_child(_pagina_jugar)
	# --- fin menú colorido ---

	var box := VBoxContainer.new()
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = 110
	box.offset_top = -430
	box.offset_right = 640
	box.offset_bottom = 260
	box.add_theme_constant_override("separation", 14)
	_pagina_jugar.add_child(box)

	var title := Label.new()
	title.text = "Jugar"
	title.add_theme_font_override("font", load("res://assets/fonts/FiraSans-Bold.ttf"))
	title.add_theme_font_size_override("font_size", Hud.ts(52))
	title.add_theme_color_override("font_color", Palette.UI_TEXT)
	box.add_child(title)

	var sub := Label.new()
	sub.text = "Escaramuza contra la IA, a tu medida"
	sub.add_theme_font_override("font", Hud.font)
	sub.add_theme_font_size_override("font_size", Hud.ts(20))
	sub.add_theme_color_override("font_color", Palette.UI_ACCENT)
	box.add_child(sub)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 6)
	box.add_child(gap)

	var data := Textos.datos(SimData.load_default()) # --- ronda 7 --- sin «[verificar]»
	# Las civs solo de IA (invasores y los rivales de campaña) no se eligen en el menú (D-018).
	_keys = data.civs.keys().filter(func(k: String) -> bool: return not data.civs[k].civ.get("solo_ia", false))
	_keys.sort()
	_civ = _civ_picker(data, "Tu pueblo")
	box.add_child(_civ.get_parent())
	_rival = _civ_picker(data, "Rival")
	box.add_child(_rival.get_parent())
	# --- elección de pueblo --- (proceso/74) el estandarte junto a cada desplegable abre la pantalla
	_civ.get_parent().add_child(SeleccionPueblo.boton_para(_civ, _keys, "Elegí tu pueblo", 38.0, func(_k: String) -> void: play.emit(_seed(), _pick(_civ), _pick(_rival)), "Ver pueblos"))
	_rival.get_parent().add_child(SeleccionPueblo.boton_para(_rival, _keys, "Elegí el pueblo del rival", 38.0, Callable(), "Ver"))
	# --- fin elección de pueblo ---
	var drow := HBoxContainer.new()
	drow.add_theme_constant_override("separation", 12)
	var dl := Label.new()
	dl.text = "Dificultad"
	dl.custom_minimum_size = Vector2(110, 0)
	dl.add_theme_font_override("font", Hud.font)
	dl.add_theme_color_override("font_color", Palette.UI_DIM)
	drow.add_child(dl)
	_diff = OptionButton.new()
	_diff.custom_minimum_size = Vector2(270, 38)
	_diff.add_theme_font_override("font", Hud.font_b)
	_dif_keys = data.reglas["dificultades"].keys()
	for k in _dif_keys:
		_diff.add_item(data.reglas["dificultades"][k]["nombre"])
	# --- aprender --- la primera vez (sin user://opciones.cfg), Fácil; después, la última elegida.
	_diff.selected = maxi(0, _dif_keys.find(Opciones.dificultad))
	_diff.item_selected.connect(func(i: int) -> void:
		Opciones.dificultad = _dif_keys[i]
		_dif_defaults() # --- opciones de partida ---
		Opciones.guardar())
	# --- fin aprender ---
	drow.add_child(_diff)
	box.add_child(drow)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 12)
	var sl := Label.new()
	sl.text = "Estilo de la IA"
	sl.custom_minimum_size = Vector2(110, 0)
	sl.add_theme_font_override("font", Hud.font)
	sl.add_theme_color_override("font_color", Palette.UI_DIM)
	srow.add_child(sl)
	_style = OptionButton.new()
	_style.custom_minimum_size = Vector2(270, 38)
	_style.add_theme_font_override("font", Hud.font_b)
	_style_keys = data.reglas["estilos_ia"].keys()
	for k in _style_keys:
		_style.add_item(data.reglas["estilos_ia"][k]["nombre"])
		_style.set_item_tooltip(_style.item_count - 1, data.reglas["estilos_ia"][k].get("descripcion", ""))
	_style.selected = maxi(0, _style_keys.find("normal"))
	srow.add_child(_style)
	box.add_child(srow)
	var mrow := HBoxContainer.new()
	mrow.add_theme_constant_override("separation", 12)
	var ml := Label.new()
	ml.text = "Mapa"
	ml.custom_minimum_size = Vector2(110, 0)
	ml.add_theme_font_override("font", Hud.font)
	ml.add_theme_color_override("font_color", Palette.UI_DIM)
	mrow.add_child(ml)
	_map = OptionButton.new()
	_map.custom_minimum_size = Vector2(270, 38)
	_map.add_theme_font_override("font", Hud.font_b)
	_map.add_item("Al azar")
	_map_keys = data.reglas["terrenos"].keys()
	for k in _map_keys:
		_map.add_item(data.reglas["terrenos"][k]["nombre"])
		var desc: String = data.reglas["terrenos"][k].get("descripcion", "")
		if desc != "":
			_map.set_item_tooltip(_map.item_count - 1, desc)
	mrow.add_child(_map)
	box.add_child(mrow)
	_plate = TextureRect.new()
	_plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_plate.custom_minimum_size = Vector2(520, 150)
	_plate.visible = false
	box.add_child(_plate)
	_info = Label.new()
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(520, 70)
	_info.add_theme_font_override("font", Hud.font)
	_info.add_theme_font_size_override("font_size", Hud.ts(15))
	_info.add_theme_color_override("font_color", Palette.UI_DIM)
	box.add_child(_info)
	_civ.item_selected.connect(func(_i: int) -> void: _describe(data))
	_data = data
	_build_slots() # --- lugares ---
	_describe(data)
	# --- partida a medida --- "Campañas" y "Partida personalizada" comparten renglón (entra a 1366×768)
	var crow := HBoxContainer.new()
	crow.add_theme_constant_override("separation", 10)
	box.add_child(crow)
	# --- menú colorido --- Campañas, Arte de la guerra (C-38) y Red son botones grandes del inicio;
	# acá quedan Volver y A medida.
	var vb := _button("◀  Volver", mostrar_inicio)
	vb.name = "BotonVolver"
	vb.tooltip_text = "Volver al inicio (Esc)."
	crow.add_child(vb)
	var pb := _button("A medida", open_custom)
	pb.custom_minimum_size.x = 185
	pb.tooltip_text = "Partida personalizada: mapa, jugadores, equipos, colores y opciones (1 contra 3, 1 contra 6…)."
	crow.add_child(pb)
	# --- fin partida a medida ---
	for b: Control in crow.get_children():
		b.custom_minimum_size.x = 120
	var esc := _button("Escaramuza contra la IA", func() -> void: play.emit(_seed(), _pick(_civ), _pick(_rival)), "b0204e", "tawantinsuyu")
	esc.name = "BotonEscaramuza"
	box.add_child(esc)
	box.add_child(_button("Mirar IA contra IA", func() -> void: watch.emit(_seed(), _pick(_civ), _pick(_rival))))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var l := Label.new()
	l.text = "Semilla del mapa"
	l.add_theme_font_override("font", Hud.font)
	l.add_theme_color_override("font_color", Palette.UI_DIM)
	row.add_child(l)
	_seed_edit = LineEdit.new()
	_seed_edit.placeholder_text = "al azar"
	_seed_edit.custom_minimum_size = Vector2(140, 0)
	_seed_edit.add_theme_font_override("font", Hud.font)
	row.add_child(_seed_edit)
	box.add_child(row)

	# --- fluidez 6 --- «Cargar» y «Repeticiones» comparten renglón (src/game/guardado.gd)
	var grow := HBoxContainer.new()
	grow.add_theme_constant_override("separation", 10)
	box.add_child(grow)
	var gb := _button("Cargar", func() -> void: Guardado.dialogo(self, "Cargar partida", Guardado.DIR_PARTIDAS, func(p: String) -> void: cargar.emit({"cargar": p})))
	gb.custom_minimum_size.x = 185
	gb.tooltip_text = "Partidas guardadas, autoguardados y la de la última vez que saliste."
	grow.add_child(gb)
	var rb := _button("Repeticiones", func() -> void: Guardado.dialogo(self, "Repeticiones", Guardado.DIR_REPES, func(p: String) -> void: cargar.emit({"replay": p})))
	rb.custom_minimum_size.x = 185
	rb.tooltip_text = "Las partidas terminadas: línea de tiempo, saltar a un minuto y velocidad ×2, ×4 u ×8."
	grow.add_child(rb)
	# --- red --- (C-38: «Red» pasó a este renglón, los tres más angostos)
	var red_btn := _button("Red", open_red)
	red_btn.tooltip_text = "1 contra 1 en red local o por IP (proceso/37)."
	grow.add_child(red_btn)
	for b: Control in grow.get_children():
		b.custom_minimum_size.x = 120
	# --- fin red ---
	# --- fin fluidez 6 ---
	# --- opciones --- (src/game/ui/opciones.gd, el mismo diálogo de la pausa). Opciones, Créditos
	# (proceso 51: la música CC BY-SA pide atribución) y Salir son los botones chicos del inicio.
	_options = Opciones.dialogo(self, get_parent().get_parent() if get_parent() != null else null)
	_credits = Creditos.dialogo(self)
	# --- fin opciones ---
	_armar_inicio() # --- menú colorido ---

	var hint := Label.new()
	hint.text = "Clic izquierdo: seleccionar · Clic derecho: ordenar · Q W E R / A S D F / Z X C V: grilla de comandos\nH: centro · . : aldeano inactivo · Ctrl+1…9: grupos · F1…F4: cámaras (Ctrl guarda) · Esc: pausa"
	# Abajo a la derecha, fuera de la columna: a 1366×768 (escala 120 %) debajo de "Salir" no entraba.
	hint.add_theme_font_override("font", Hud.font)
	hint.add_theme_font_size_override("font_size", Hud.ts(14))
	hint.add_theme_color_override("font_color", Palette.UI_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.anchor_left = 1.0
	hint.anchor_right = 1.0
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.offset_left = -900
	hint.offset_right = -24
	hint.offset_top = -56
	hint.offset_bottom = -12
	var hb := StyleBoxFlat.new()
	hb.bg_color = Color(Palette.UI_BG, 0.9)
	hb.set_corner_radius_all(6)
	hb.content_margin_left = 12
	hb.content_margin_right = 12
	hb.content_margin_top = 6
	hb.content_margin_bottom = 6
	hint.add_theme_stylebox_override("normal", hb)
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint.offset_left = -24
	hint.offset_top = -12
	_pagina_jugar.add_child(hint)
	_abrir_pagina_por_argumento()


# --- menú colorido --- (proceso/80-menu-y-construccion)
var _inicio: Control
var _pagina_jugar: Control
var _primarios: Array[Button] = []


## Inicio como el del AoE4, de día: título, cuatro botones grandes (Jugar, Campañas, Arte de la
## guerra, Multijugador), tres chicos (Opciones, Créditos, Salir) y el panel destacado.
func _armar_inicio() -> void:
	var cfg := MenuColorido.cfg()
	var col := VBoxContainer.new()
	col.name = "Columna"
	col.anchor_top = 0.5
	col.anchor_bottom = 0.5
	col.offset_left = 110
	col.offset_top = -400
	col.offset_right = 110 + MenuColorido.par("primario_px", Vector2(460, 84)).x
	col.offset_bottom = 400
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 14)
	_inicio.add_child(col)
	var title := Label.new()
	title.text = "Raíces"
	title.add_theme_font_override("font", load("res://assets/fonts/FiraSans-Bold.ttf"))
	title.add_theme_font_size_override("font_size", Hud.ts(int(MenuColorido.num("titulo_px", 92))))
	title.add_theme_color_override("font_color", Palette.UI_TEXT)
	col.add_child(title)
	var sub := Label.new()
	sub.text = "Seis pueblos del sur global, 1400–1800"
	sub.add_theme_font_override("font", Hud.font_b)
	sub.add_theme_font_size_override("font_size", Hud.ts(int(MenuColorido.num("subtitulo_px", 22))))
	sub.add_theme_color_override("font_color", Palette.UI_ACCENT)
	col.add_child(sub)
	var cinta := Cinta.new()
	cinta.custom_minimum_size = Vector2(0, 14)
	col.add_child(cinta)
	var acciones := {
		"jugar": mostrar_jugar,
		"campanas": func() -> void: campaigns.emit(),
		"arte_guerra": func() -> void: arte_guerra.emit(),
		"multijugador": open_red,
		"opciones": open_options,
		"creditos": open_credits,
		"salir": _salir,
	}
	for d: Dictionary in cfg.get("primarios", []):
		var b := MenuColorido.boton_primario(d, acciones.get(str(d["id"]), func() -> void: pass))
		col.add_child(b)
		_primarios.append(b)
	var srow := HBoxContainer.new()
	srow.add_theme_constant_override("separation", 8)
	col.add_child(srow)
	for d: Dictionary in cfg.get("secundarios", []):
		var b := MenuColorido.boton_secundario(d, acciones.get(str(d["id"]), func() -> void: pass))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		srow.add_child(b)
		_primarios.append(b)
	(srow.get_child(1) as Button).tooltip_text = "Autores y licencias de la música, los íconos y los mapas."
	# Teclado: arriba y abajo recorren los botones; Intro elige (el foco se ve: filo de azafrán).
	for i in _primarios.size():
		var b := _primarios[i]
		var prev := _primarios[maxi(0, i - 1)]
		var next := _primarios[mini(_primarios.size() - 1, i + 1)]
		b.focus_neighbor_top = b.get_path_to(prev)
		b.focus_neighbor_bottom = b.get_path_to(next)
	_inicio.add_child(_destacado())
	var pie := Label.new()
	pie.text = "%s · gouache" % MenuColorido.pie_fondo() if MenuColorido.pie_fondo() != "" else ""
	pie.add_theme_font_override("font", Hud.font)
	pie.add_theme_font_size_override("font_size", Hud.ts(14))
	pie.add_theme_color_override("font_color", Color(Palette.UI_SOBRE, 0.95))
	pie.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	pie.add_theme_constant_override("shadow_offset_y", 1)
	pie.add_theme_constant_override("shadow_offset_x", 1)
	pie.anchor_left = 1.0
	pie.anchor_right = 1.0
	pie.anchor_top = 1.0
	pie.anchor_bottom = 1.0
	pie.offset_left = -700
	pie.offset_right = -24
	pie.offset_top = -40
	pie.offset_bottom = -14
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_inicio.add_child(pie)
	if not _primarios.is_empty():
		_primarios[0].grab_focus.call_deferred()


## Panel destacado (como las noticias del AoE4): la próxima misión de campaña que te toca, con su
## lámina y un botón para seguir; si no hay campaña empezada ni pendiente, un consejo.
func _destacado() -> Control:
	var dc: Dictionary = MenuColorido.cfg().get("destacado", {})
	var panel := PanelContainer.new()
	panel.name = "Destacado"
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	var w := float(dc.get("ancho_px", 440))
	panel.offset_left = -w - 70
	panel.offset_right = -70
	panel.offset_top = -120
	panel.offset_bottom = -70
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var sb := Hud.panel_box(8)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	var sig := proxima_mision()
	var cab := Label.new()
	cab.add_theme_font_override("font", Hud.font_b)
	cab.add_theme_font_size_override("font_size", Hud.ts(15))
	cab.add_theme_color_override("font_color", Palette.UI_ACCENT)
	cab.uppercase = true
	v.add_child(cab)
	if sig.is_empty():
		var consejos: Array = dc.get("consejos", [])
		cab.text = str(dc.get("sin_campana", "Consejo"))
		var t := Label.new()
		t.text = str(consejos[randi() % consejos.size()]) if not consejos.is_empty() else ""
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(w - 44, 0)
		t.add_theme_font_override("font", Hud.font)
		t.add_theme_font_size_override("font_size", Hud.ts(18))
		t.add_theme_color_override("font_color", Palette.UI_TEXT)
		v.add_child(t)
		return panel
	cab.text = str(dc.get("titulo", "Próxima misión"))
	var tex := CampaignUI.plate(str(sig["civ"]))
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(w - 44, 150)
		v.add_child(tr)
	var t1 := Label.new()
	t1.text = str(sig["titulo"])
	t1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t1.custom_minimum_size = Vector2(w - 44, 0)
	t1.add_theme_font_override("font", load("res://assets/fonts/FiraSans-Bold.ttf"))
	t1.add_theme_font_size_override("font_size", Hud.ts(24))
	t1.add_theme_color_override("font_color", Palette.UI_TEXT)
	v.add_child(t1)
	var t2 := Label.new()
	t2.text = str(sig["detalle"])
	t2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t2.custom_minimum_size = Vector2(w - 44, 0)
	t2.add_theme_font_override("font", Hud.font)
	t2.add_theme_font_size_override("font_size", Hud.ts(16))
	t2.add_theme_color_override("font_color", Palette.UI_DIM)
	v.add_child(t2)
	var b := MenuColorido.boton("Seguir la campaña  ▶", func() -> void: campaigns.emit(), str(dc.get("color", "c47a1c")), str(dc.get("faja", "guaranies")), 260)
	b.name = "BotonSeguir"
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(b)
	return panel


## La misión que sigue: la de la campaña empezada y sin terminar (la primera en el orden de
## campañas); si no hay ninguna empezada, la primera del tutorial o de la primera campaña.
## {} si están todas ganadas. {civ, titulo, detalle}.
static func proxima_mision() -> Dictionary:
	var prog := CampaignUI.progress()
	var cs := CampaignUI.load_campaigns()
	var elegida: Dictionary = {}
	for c in cs:
		var won := int(prog.get(c["_clave"], 0))
		if won > 0 and won < (c["misiones"] as Array).size():
			elegida = c
			break
	if elegida.is_empty():
		for c in cs:
			if int(prog.get(c["_clave"], 0)) == 0:
				elegida = c
				break
	if elegida.is_empty():
		return {}
	var i := int(prog.get(elegida["_clave"], 0))
	var m: Dictionary = elegida["misiones"][i]
	var n := (elegida["misiones"] as Array).size()
	var det := "%s · misión %d de %d" % [str(elegida.get("titulo", "")), i + 1, n]
	if str(m.get("lugar", "")) != "":
		det += " · %s" % str(m["lugar"])
	if str(m.get("anio", "")) != "":
		det += ", %s" % str(m["anio"])
	return {"civ": str(elegida["civ"]), "titulo": str(m.get("titulo", "")), "detalle": det}


func mostrar_jugar() -> void:
	_inicio.visible = false
	_pagina_jugar.visible = true
	var b := _pagina_jugar.find_child("BotonEscaramuza", true, false) as Button
	if b != null:
		b.grab_focus.call_deferred()


func mostrar_inicio() -> void:
	_pagina_jugar.visible = false
	_inicio.visible = true
	if not _primarios.is_empty():
		_primarios[0].grab_focus.call_deferred()


## Esc en la página Jugar vuelve al inicio (si no hay un diálogo o pantalla abierta encima).
func _unhandled_input(ev: InputEvent) -> void:
	if not visible or not (ev is InputEventKey) or not ev.pressed or ev.echo:
		return
	if (ev as InputEventKey).keycode == KEY_ESCAPE and _pagina_jugar.visible and not _encima_abierto():
		mostrar_inicio()
		get_viewport().set_input_as_handled()


func _encima_abierto() -> bool:
	return (_options != null and _options.visible) or (_credits != null and _credits.visible) \
		or (_custom != null and is_instance_valid(_custom)) or (_red != null and is_instance_valid(_red))


## --abrir=jugar abre la página Jugar (para las capturas); --partida=N también (los lugares).
func _abrir_pagina_por_argumento() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "--abrir=jugar" or a.begins_with("--partida="):
			mostrar_jugar()


## Cinta con los colores de la paleta bajo el título (un hilo por color, como una faja).
class Cinta:
	extends Control

	func _draw() -> void:
		var cols := MenuColorido.colores_paleta()
		if cols.is_empty():
			return
		var w := minf(size.x, 360.0) / cols.size()
		for i in cols.size():
			draw_rect(Rect2(i * w, size.y * 0.3, w - 2, size.y * 0.4), cols[i])
# --- fin menú colorido ---


# --- partida a medida ---
var _custom: PartidaAMedida


## Abre la pantalla «Partida personalizada» encima del menú (también --abrir=partida).
func open_custom() -> void:
	if _custom != null and is_instance_valid(_custom):
		return
	_custom = PartidaAMedida.new()
	add_child(_custom)
	_custom.volver.connect(func() -> void: _custom.queue_free())
	_custom.empezar.connect(func(a: Dictionary) -> void: play_custom.emit(a))
# --- fin partida a medida ---


# --- red ---
var _red: SalaRed


## Abre la sala «Red» encima del menú (también --abrir=red). Arranca como la partida a medida.
## Pantalla de pueblos para tu pueblo (también --abrir=pueblos, con --pueblo=clave preelegido).
func open_pueblos(inicial := "") -> void:
	mostrar_jugar() # --- menú colorido --- el estandarte vive en la página Jugar
	if _keys.has(inicial):
		_civ.select(_keys.find(inicial) + 1)
		_civ.item_selected.emit(_civ.selected)
	var b := _civ.get_parent().find_child("BotonPueblos", false, false) as Button
	if b != null:
		b.pressed.emit()


func open_red() -> void:
	if _red != null and is_instance_valid(_red):
		return
	_red = SalaRed.new()
	add_child(_red)
	_red.volver.connect(func() -> void: _red.queue_free())
	_red.empezar.connect(func(a: Dictionary) -> void: play_custom.emit(a))
# --- fin red ---


# --- opciones ---
var _options: PanelContainer


## "Salir": el cierre ordenado de main.gd (paso 6e); fuera del juego, quit() a secas.
func _salir() -> void:
	var m := get_tree().current_scene
	if m != null and m.has_method("salir"):
		m.salir()
	else:
		get_tree().quit()


func open_options() -> void:
	_options.visible = true


var _credits: PanelContainer


## Créditos (también --abrir=creditos).
func open_credits() -> void:
	_credits.visible = true
# --- fin opciones ---


func _seed() -> int:
	var t := _seed_edit.text.strip_edges()
	return int(t) if t.is_valid_int() else randi() % 100000


## --- menú colorido --- Botón de papel claro con la faja común (o de color, con la faja de un pueblo).
func _button(text: String, cb: Callable, color := "", pueblo := "neutro") -> Button:
	var b := MenuColorido.boton(text, cb, color, pueblo)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(380, 54)
	b.add_theme_font_size_override("font_size", Hud.ts(21))
	return b


func _civ_picker(data: SimData, label: String) -> OptionButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(110, 0)
	l.add_theme_font_override("font", Hud.font)
	l.add_theme_color_override("font_color", Palette.UI_DIM)
	row.add_child(l)
	var ob := OptionButton.new()
	ob.custom_minimum_size = Vector2(270, 38)
	ob.add_theme_font_override("font", Hud.font_b)
	ob.add_item("Al azar")
	for k in _keys:
		ob.add_item(data.civs[k].civ.get("nombre", k))
	row.add_child(ob)
	return ob


func _pick(ob: OptionButton) -> String:
	return "azar" if ob.selected <= 0 else _keys[ob.selected - 1]


func _describe(data: SimData) -> void:
	if _civ.selected <= 0:
		_info.text = "Seis pueblos, seis formas de jugar. Elegí uno o dejá que decida la suerte."
		_plate.visible = false
		return
	_plate.texture = CampaignUI.plate(_keys[_civ.selected - 1])
	_plate.visible = _plate.texture != null
	var c: Dictionary = data.civs[_keys[_civ.selected - 1]].civ
	_info.text = "«%s»  %s\n%s" % [c.get("frase", ""), c.get("region", ""), c.get("descripcion", "")]


# --- lugares ---
## Columna de la derecha: tipo de partida y un renglón por lugar.
func _build_slots() -> void:
	var panel := PanelContainer.new()
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = 700
	panel.offset_top = -270
	panel.offset_bottom = -270 # crece hacia abajo con su contenido
	panel.offset_right = 1360
	panel.grow_vertical = Control.GROW_DIRECTION_END
	var sb := Hud.panel_box(8)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", sb)
	_pagina_jugar.add_child(panel) # --- menú colorido ---
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(_label("Partida", 110))
	_mode = OptionButton.new()
	_mode.custom_minimum_size = Vector2(270, 38)
	_mode.add_theme_font_override("font", Hud.font_b)
	for m in MODOS:
		_mode.add_item(m[0])
	row.add_child(_mode)
	col.add_child(row)
	_slots_box = VBoxContainer.new()
	_slots_box.add_theme_constant_override("separation", 6)
	col.add_child(_slots_box)
	_build_match_options(col) # --- opciones de partida ---
	_mode.item_selected.connect(func(_i: int) -> void: _fill_slots())
	_civ.item_selected.connect(_mirror_civ)
	# --partida=N preselecciona el tipo de partida (para las capturas).
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--partida="):
			_mode.selected = clampi(int(a.split("=")[1]), 0, MODOS.size() - 1)
	_fill_slots()


func _label(t: String, w: float) -> Label:
	var l := Label.new()
	l.text = t
	l.custom_minimum_size = Vector2(w, 0)
	l.add_theme_font_override("font", Hud.font)
	l.add_theme_color_override("font_color", Palette.UI_DIM)
	return l


func _small(items: Array, w: float, sel: int) -> OptionButton:
	var ob := OptionButton.new()
	ob.custom_minimum_size = Vector2(w, 32)
	ob.add_theme_font_override("font", Hud.font)
	ob.add_theme_font_size_override("font_size", Hud.ts(14))
	for it in items:
		ob.add_item(it)
	ob.selected = sel
	return ob


func _fill_slots() -> void:
	for c in _slots_box.get_children():
		c.queue_free()
	_slot_rows.clear()
	var teams: Array = MODOS[maxi(0, _mode.selected)][1]
	var solo := teams.size() == 2
	_rival.disabled = not solo
	_rival.tooltip_text = "" if solo else "Con más de dos jugadores, los rivales se eligen en la columna de lugares."
	_refresh_match_options.call_deferred() # --- opciones de partida ---
	if solo:
		return
	var civ_names: Array = ["Al azar"]
	for k in _keys:
		civ_names.append(_data.civs[k].civ.get("nombre", k))
	var team_names: Array = []
	for i in 8:
		team_names.append("Equipo %d" % (i + 1))
	var dif_names: Array = []
	for k in _dif_keys:
		dif_names.append(_data.reglas["dificultades"][k]["nombre"])
	var sty_names: Array = []
	for k in _style_keys:
		sty_names.append(_data.reglas["estilos_ia"][k]["nombre"])
	for i in teams.size():
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 8)
		var dot := ColorRect.new()
		dot.color = Palette.TEAM[i % Palette.TEAM.size()]
		dot.custom_minimum_size = Vector2(6, 28)
		r.add_child(dot)
		r.add_child(_label("Vos" if i == 0 else "IA %d" % i, 44))
		var civ := _small(civ_names, 170, 0)
		var tm := _small(team_names, 110, int(teams[i]))
		tm.item_selected.connect(func(_j: int) -> void: _refresh_match_options()) # --- opciones de partida ---
		var dif := _small(dif_names, 100, maxi(0, _diff.selected))
		var sty := _small(sty_names, 130, maxi(0, _style.selected))
		if i == 0:
			civ.disabled = true
			civ.tooltip_text = "Tu pueblo se elige a la izquierda."
			civ.selected = _civ.selected
			dif.visible = false
			sty.visible = false
		r.add_child(civ)
		if i > 0: # --- elección de pueblo --- (proceso/74)
			r.add_child(SeleccionPueblo.boton_para(civ, _keys, "Elegí el pueblo de la IA %d" % i, 32.0))
		r.add_child(tm)
		r.add_child(dif)
		r.add_child(sty)
		_slots_box.add_child(r)
		_slot_rows.append([civ, tm, dif, sty])


func _mirror_civ(i: int) -> void:
	if not _slot_rows.is_empty():
		(_slot_rows[0][0] as OptionButton).selected = i


## Lugares elegidos para main.gd; vacío en el 1 contra 1 (usa "Tu pueblo" y "Rival").
func slots() -> Array:
	if _slot_rows.is_empty():
		return []
	var out: Array = []
	for i in _slot_rows.size():
		var r: Array = _slot_rows[i]
		out.append({
			"civ": _pick(_civ) if i == 0 else _pick(r[0]),
			"equipo": (r[1] as OptionButton).selected,
			"ia": i != 0,
			"dificultad": str(_dif_keys[maxi(0, (r[2] as OptionButton).selected)]),
			"estilo": str(_style_keys[maxi(0, (r[3] as OptionButton).selected)]),
		})
	return out
# --- fin lugares ---


# --- opciones de partida ---
## Debajo de los lugares: condiciones de victoria, tiempo límite, recursos y ubicación de los
## equipos. Se recuerdan entre sesiones (Opciones.partida); la primera vez, reglas.json →
## opciones_partida.menu. Abajo, una línea dice en palabras cómo se gana.
func _build_match_options(col: VBoxContainer) -> void:
	var op: Dictionary = _data.reglas["opciones_partida"]
	var cur := _menu_defaults()
	cur.merge(Opciones.partida, true)
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 6)
	col.add_child(sep)
	var head := _label("Opciones de partida", 300)
	head.add_theme_font_override("font", Hud.font_b)
	head.add_theme_color_override("font_color", Palette.UI_TEXT)
	col.add_child(head)
	# Victoria: la conquista vale siempre; sitios e hitos se pueden sacar.
	var vrow := HBoxContainer.new()
	vrow.add_theme_constant_override("separation", 12)
	vrow.add_child(_label("Victoria", 110))
	var conq := _label("Conquista ✓", 100)
	conq.tooltip_text = "Siempre: pierde quien se queda sin los edificios que cuentan."
	conq.mouse_filter = Control.MOUSE_FILTER_PASS
	vrow.add_child(conq)
	var site_min := int(_data.reglas["sitios"]["victoria_ms"]) / 60000
	_op_sitios = _check("Sitios sagrados", bool(cur.get("sitios", true)), "Gana quien tiene todos los sitios sagrados durante %d minutos seguidos. Sin esta victoria, los sitios siguen dando riqueza." % site_min)
	vrow.add_child(_op_sitios)
	_op_hitos = _check("Hitos", bool(cur.get("hitos", true)), "Pierde quien se queda sin su capital ni hitos. Sin esta victoria hay que arrasar todos los edificios del rival (salvo muros y puertas).")
	vrow.add_child(_op_hitos)
	# --- paso 7 --- Victoria por maravilla (docs/diseno/27, §4.1; C-78 a).
	var won_min := int(_data.reglas.get("maravilla", {}).get("victoria_ms", 0)) / 60000
	_op_maravilla = _check("Maravilla", bool(cur.get("maravilla", true)), "Gana quien mantiene en pie su maravilla de la edad IV durante %d minutos después de terminarla. Sin esta victoria, la maravilla igual da su efecto." % won_min)
	vrow.add_child(_op_maravilla)
	col.add_child(vrow)
	# Tiempo límite y recursos, en un renglón.
	var trow := HBoxContainer.new()
	trow.add_theme_constant_override("separation", 12)
	trow.add_child(_label("Tiempo límite", 110))
	_tiempos = op["tiempo_limite_min"]
	var tnames: Array = []
	for m in _tiempos:
		tnames.append("Sin límite" if int(m) == 0 else "%d minutos" % int(m))
	_op_tiempo = _small(tnames, 130, maxi(0, _tiempos.find(int(cur.get("tiempo_limite_min", 0)))))
	_op_tiempo.tooltip_text = "Al cumplirse el tiempo gana el equipo con más puntos (F8 durante la partida)."
	trow.add_child(_op_tiempo)
	trow.add_child(_label("Recursos", 70))
	var rnames: Array = []
	for r in RECURSOS:
		rnames.append(r[1])
	_op_recursos = _small(rnames, 120, maxi(0, RECURSOS.map(func(r: Array) -> String: return r[0]).find(str(cur.get("recursos", "normal")))))
	var rtip := ""
	for r in RECURSOS:
		var v: Dictionary = _data.reglas["recursos_iniciales"] if r[0] == "normal" else op["recursos"][r[0]]
		rtip += "%s: %d alimento, %d madera, %d piedra, %d riqueza\n" % [r[1], int(v["alimento"]), int(v["madera"]), int(v["piedra"]), int(v["riqueza"])]
	_op_recursos.tooltip_text = rtip.strip_edges()
	trow.add_child(_op_recursos)
	col.add_child(trow)
	var urow := HBoxContainer.new()
	urow.add_theme_constant_override("separation", 12)
	urow.add_child(_label("Equipos", 110))
	var unames: Array = []
	for u in UBICACION:
		unames.append(u[1])
	_op_ubic = _small(unames, 170, maxi(0, UBICACION.map(func(u: Array) -> String: return u[0]).find(str(cur.get("ubicacion_equipos", "juntos")))))
	urow.add_child(_op_ubic)
	# C-50 a: población máxima y mapa explorado («revelar mapa» de AoE4).
	urow.add_child(_label("Población", 70))
	_pobs = op.get("pob_max", [int(_data.reglas["pob_max"])])
	var pnames: Array = []
	for v in _pobs:
		pnames.append(str(int(v)))
	_op_pob = _small(pnames, 80, maxi(0, _pobs.find(int(cur.get("pob_max", _data.reglas["pob_max"])))))
	_op_pob.tooltip_text = "Población máxima de cada jugador."
	urow.add_child(_op_pob)
	_op_explorado = _check("Mapa explorado", bool(cur.get("explorado", false)), "Todo el mapa arranca explorado: se ve el terreno y lo que había al empezar. Lo que tus unidades no ven sigue en niebla.")
	urow.add_child(_op_explorado)
	col.add_child(urow)
	_op_resumen = Label.new()
	_op_resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_op_resumen.custom_minimum_size = Vector2(600, 0)
	_op_resumen.add_theme_font_override("font", Hud.font)
	_op_resumen.add_theme_font_size_override("font_size", Hud.ts(14))
	_op_resumen.add_theme_color_override("font_color", Palette.UI_DIM)
	col.add_child(_op_resumen)
	_op_tiempo.item_selected.connect(func(_i: int) -> void: _ffa_auto = false) # --- equipos ronda 3 --- lo eligió el jugador
	for ob: OptionButton in [_op_tiempo, _op_recursos, _op_ubic, _op_pob]:
		ob.item_selected.connect(func(_i: int) -> void: _refresh_match_options(true))
	for cb: CheckButton in [_op_sitios, _op_hitos, _op_maravilla, _op_explorado]:
		cb.toggled.connect(func(_b: bool) -> void: _refresh_match_options(true))
	# --sitios=no, --tiempo=30… también preeligen en el menú (para las capturas).
	var ma := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		if kv.size() == 2:
			ma[kv[0]] = kv[1]
	if ma.has("sitios"):
		_op_sitios.button_pressed = ma["sitios"] != "no"
	if ma.has("hitos"):
		_op_hitos.button_pressed = ma["hitos"] != "no"
	if ma.has("maravilla"):
		_op_maravilla.button_pressed = ma["maravilla"] != "no"
	if ma.has("tiempo"):
		_op_tiempo.selected = maxi(0, _tiempos.find(int(ma["tiempo"])))
		_ffa_was = true # --- equipos ronda 3 --- el tiempo pedido por argumento no se toca
	if ma.has("recursos"):
		_op_recursos.selected = maxi(0, RECURSOS.map(func(r: Array) -> String: return r[0]).find(ma["recursos"]))
	if ma.has("pob"):
		_op_pob.selected = maxi(0, _pobs.find(int(ma["pob"])))
	if ma.has("explorado"):
		_op_explorado.button_pressed = ma["explorado"] == "si"
	if ma.has("ubicacion"):
		_op_ubic.selected = maxi(0, UBICACION.map(func(u: Array) -> String: return u[0]).find(ma["ubicacion"]))


## Lo que el menú elige sin opciones guardadas: reglas.json → opciones_partida.menu, con lo de
## `menu_por_dificultad` de la dificultad elegida encima (Fácil: sin victoria por sitios).
func _menu_defaults() -> Dictionary:
	var op: Dictionary = _data.reglas["opciones_partida"]
	var cur: Dictionary = (op["menu"] as Dictionary).duplicate()
	cur.merge(op.get("menu_por_dificultad", {}).get(Opciones.dificultad, {}), true)
	cur.erase("_doc")
	return cur


## Al cambiar la dificultad, mientras nunca se tocaron las opciones de partida, el interruptor
## de sitios sigue a la dificultad (la primera vez, Fácil sin sitios; Normal con sitios).
func _dif_defaults() -> void:
	if _op_sitios == null or not Opciones.partida.is_empty():
		return
	_op_sitios.set_pressed_no_signal(bool(_menu_defaults().get("sitios", true)))
	_refresh_match_options()


## Interruptor como los del diálogo de Opciones (la casilla de CheckBox vacía no se veía).
func _check(text: String, on: bool, tip: String) -> CheckButton:
	var cb := CheckButton.new()
	cb.text = text
	cb.button_pressed = on
	cb.tooltip_text = tip
	cb.add_theme_font_override("font", Hud.font)
	cb.add_theme_font_size_override("font_size", Hud.ts(15))
	Opciones.interruptor_en(cb) # --- equipos ronda 3 --- apagado se veía como un punto suelto
	return cb


## Ubicación solo con equipos de más de uno; el resumen dice cómo se gana. `save`: lo recuerda.
func _refresh_match_options(save := false) -> void:
	if _op_ubic == null:
		return
	var teams := {}
	for r in _slot_rows:
		teams[(r[1] as OptionButton).selected] = true
	var with_allies := _slot_rows.size() > 2 and teams.size() < _slot_rows.size()
	var ffa := _slot_rows.size() > 2 and teams.size() == _slot_rows.size()
	_ffa_default(ffa) # --- equipos ronda 3 ---
	_op_ubic.disabled = not with_allies
	_op_ubic.tooltip_text = "Dónde arranca cada aliado en el círculo de bases: al lado o alternados con los rivales." if with_allies else "Solo en partidas por equipos de tres o más jugadores."
	var ways: Array = ["por conquista"]
	if _op_hitos.button_pressed:
		ways[0] = "por conquista (capital e hitos)"
	else:
		ways[0] = "por conquista (arrasando todos los edificios)"
	if _op_sitios.button_pressed:
		ways.append("por sitios sagrados (%d minutos con todos)" % (int(_data.reglas["sitios"]["victoria_ms"]) / 60000))
	if _op_maravilla.button_pressed: # --- paso 7 ---
		ways.append("por maravilla (%d minutos en pie)" % (int(_data.reglas.get("maravilla", {}).get("victoria_ms", 0)) / 60000))
	var txt := "Se gana " + ", ".join(ways.slice(0, ways.size() - 1)) + (" o " if ways.size() > 1 else "") + str(ways[ways.size() - 1]) + "."
	if not _op_sitios.button_pressed:
		txt += " Los sitios sagrados dan riqueza, pero no ganan."
	var mins := int(_tiempos[maxi(0, _op_tiempo.selected)])
	# --- equipos ronda 3 --- en todos contra todos gana un jugador, no un equipo
	if mins > 0:
		txt += (" A los %d minutos gana quien tenga más puntos" if ffa else " A los %d minutos gana el equipo con más puntos") % mins
		txt += " (tiempo límite por defecto en todos contra todos)." if ffa and _ffa_auto else "."
	elif ffa:
		txt += " Sin tiempo límite, un todos contra todos puede no terminar."
	_op_resumen.text = txt
	if save:
		# Lo que puso el menú por ser todos contra todos no se recuerda para la próxima partida.
		var keep_mins := _ffa_prev if _ffa_auto else mins
		Opciones.partida = {"sitios": _op_sitios.button_pressed, "hitos": _op_hitos.button_pressed, "maravilla": _op_maravilla.button_pressed, "tiempo_limite_min": keep_mins, "recursos": RECURSOS[maxi(0, _op_recursos.selected)][0], "ubicacion_equipos": UBICACION[maxi(0, _op_ubic.selected)][0], "pob_max": int(_pobs[maxi(0, _op_pob.selected)]), "explorado": _op_explorado.button_pressed}
		Opciones.guardar()


## --- equipos ronda 3 --- Al pasar a un todos contra todos con "Sin límite", el menú elige
## `opciones_partida.todos_contra_todos_tiempo_min` (sin él, las partidas de 4 y 6 no terminaban).
## Al salir del todos contra todos vuelve lo de antes, salvo que el jugador lo haya cambiado.
func _ffa_default(ffa: bool) -> void:
	if ffa and not _ffa_was:
		var dflt := int(_data.reglas["opciones_partida"].get("todos_contra_todos_tiempo_min", 0))
		var cur := int(_tiempos[maxi(0, _op_tiempo.selected)])
		if dflt > 0 and cur == 0 and _tiempos.has(dflt):
			_ffa_prev = cur
			_op_tiempo.selected = _tiempos.find(dflt)
			_ffa_auto = true
	elif not ffa and _ffa_was and _ffa_auto:
		_op_tiempo.selected = maxi(0, _tiempos.find(_ffa_prev))
		_ffa_auto = false
	_ffa_was = ffa


## Opciones de partida como argumentos de main.gd (--sitios, --hitos, --tiempo, --recursos, --ubicacion).
func match_args() -> Dictionary:
	var out := {
		"sitios": "si" if _op_sitios.button_pressed else "no",
		"hitos": "si" if _op_hitos.button_pressed else "no",
		"maravilla": "si" if _op_maravilla.button_pressed else "no",
		"tiempo": str(int(_tiempos[maxi(0, _op_tiempo.selected)])),
		"recursos": RECURSOS[maxi(0, _op_recursos.selected)][0],
		"pob": str(int(_pobs[maxi(0, _op_pob.selected)])),
		"explorado": "si" if _op_explorado.button_pressed else "no",
	}
	if not _op_ubic.disabled:
		out["ubicacion"] = UBICACION[maxi(0, _op_ubic.selected)][0]
	return out


## C-63 a: IA contra IA arranca siempre con los sitios prendidos. Lo de Fácil sin sitios
## (`menu_por_dificultad`) es para la primera partida de alguien nuevo, no para mirar; si el
## jugador apagó los sitios a mano (opciones guardadas), se respeta.
func watch_args() -> Dictionary:
	var out := match_args()
	if Opciones.partida.is_empty():
		out["sitios"] = "si" if bool(_data.reglas["opciones_partida"]["menu"].get("sitios", true)) else "no"
	return out
# --- fin opciones de partida ---


func difficulty() -> String:
	return str(_dif_keys[maxi(0, _diff.selected)])


## Tipo de mapa elegido ("" = al azar).
func terrain() -> String:
	return "" if _map.selected <= 0 else str(_map_keys[_map.selected - 1])


## Estilo de juego de la IA, independiente de la dificultad.
func style() -> String:
	return str(_style_keys[maxi(0, _style.selected)])

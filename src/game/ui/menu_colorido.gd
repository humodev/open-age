class_name MenuColorido
extends RefCounted
## --- menú colorido --- (proceso/80-menu-y-construccion) Piezas del menú principal claro y de sus
## pantallas: el tema claro (Palette.tema), el cuadro en gouache del fondo con el velo de algodón,
## los botones grandes de color con la faja tejida de un pueblo (proceso/68) y el tema de los
## controles (desplegables, campos, interruptores) sobre papel claro.
## Todo lo visual sale de data/interfaz.json → menu_colorido y temas.

static var _cfg: Dictionary = {}
## Clave del cuadro de fondo de esta sesión (el mismo en el menú y en sus pantallas).
static var fondo_clave := ""


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var all: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
		_cfg = (all as Dictionary).get("menu_colorido", {}) if all is Dictionary else {}
		if _cfg.is_empty():
			_cfg = {"_vacio": true}
	return _cfg


static func num(k: String, d: float) -> float:
	return float(cfg().get(k, d))


static func par(k: String, d: Vector2) -> Vector2:
	var a: Array = cfg().get(k, [d.x, d.y])
	return Vector2(float(a[0]), float(a[1]))


## El menú y sus pantallas van con el tema claro; la partida vuelve al de hud_estilo.tema_hud.
static func entrar() -> void:
	Palette.tema("claro")
	Hud.MARCO.set_pueblo("")


# ---------------------------------------------------------------- Estados accesibles

## --- proceso/108 --- Colores y grosores de hover, apretado, foco y deshabilitado del tema en uso
## (data/interfaz.json → estados_menu.<tema>). Los colores vienen como Color; los números, tal cual.
## tests/menu_contraste.gd mide con lo mismo.
static var _estados: Dictionary = {}


static func estados(tema := "") -> Dictionary:
	if tema == "":
		tema = Palette.tema_actual
	if _estados.is_empty():
		var all: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
		_estados = (all as Dictionary).get("estados_menu", {}) if all is Dictionary else {}
		if _estados.is_empty():
			_estados = {"_vacio": true}
	return _a_colores(_estados.get(tema, _estados.get("claro", {})))


static func _a_colores(d: Dictionary) -> Dictionary:
	var out := {}
	for k: String in d:
		var v: Variant = d[k]
		if v is Dictionary:
			out[k] = _a_colores(v)
		elif v is String and (v as String).is_valid_hex_number() and (v as String).length() in [6, 8]:
			out[k] = Color(v)
		elif v is Array and not (v as Array).is_empty() and (v as Array)[0] is String:
			out[k] = (v as Array).map(func(x: String) -> Color: return Color(x))
		else:
			out[k] = v
	return out


## Valor de estados()[grupo][clave] con uno por defecto.
static func est(grupo: String, clave: String, def: Variant) -> Variant:
	return (estados().get(grupo, {}) as Dictionary).get(clave, def)


## Corta un texto en renglones de hasta `columnas` letras (estados_menu.<tema>.ayuda.columnas): las
## ayudas de Godot no cortan solas y una larga cruzaba la pantalla tapando la ficha.
static func envolver(texto: String, columnas := 0) -> String:
	if columnas <= 0:
		columnas = int(est("ayuda", "columnas", 56))
	var out: PackedStringArray = []
	for par in texto.split("\n"):
		var linea := ""
		for w in par.split(" ", false):
			if linea != "" and linea.length() + 1 + w.length() > columnas:
				out.append(linea)
				linea = w
			else:
				linea = w if linea == "" else linea + " " + w
		out.append(linea)
	return "\n".join(out)


## Anillo de foco: un filete de `px` separado `aire` del rectángulo (afuera), con esquinas redondas.
static func anillo(rid: RID, r: Rect2, col: Color, px: float, aire: float, radio := 6) -> void:
	var o := StyleBoxFlat.new()
	o.draw_center = false
	o.border_color = col
	o.set_border_width_all(int(px))
	o.set_corner_radius_all(radio + int(aire))
	o.anti_aliasing = true
	o.draw(rid, r.grow(aire + px))


## Botones del tema: el hover suma un filete de tinta (no solo cambia el color), el apretado otro
## más grueso, el foco un anillo afuera separado del borde, y lo deshabilitado se lee.
class EstiloEstado:
	extends StyleBox
	var base: StyleBox
	var borde := Color.TRANSPARENT
	var px := 0.0
	var anillo := false
	var aire := 0.0

	func _get_draw_rect(r: Rect2) -> Rect2:
		return r

	func _draw(rid: RID, r: Rect2) -> void:
		if base != null:
			base.draw(rid, r)
		if px <= 0.0 or borde.a <= 0.0:
			return
		if anillo:
			MenuColorido.anillo(rid, r, borde, px, aire)
		else:
			var o := StyleBoxFlat.new()
			o.draw_center = false
			o.border_color = borde
			o.set_border_width_all(int(px))
			o.set_corner_radius_all(6)
			o.draw(rid, r)


static func _con_estado(base: StyleBox, borde: Color, px: float, anillo_on := false, aire := 0.0) -> EstiloEstado:
	var e := EstiloEstado.new()
	e.base = base
	e.borde = borde
	e.px = px
	e.anillo = anillo_on
	e.aire = aire
	if base != null:
		for lado in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			e.set_content_margin(lado, base.get_content_margin(lado))
	return e


## Hover, apretado, foco y deshabilitado accesibles en los Button y OptionButton de `t`.
static func estados_en_tema(t: Theme) -> void:
	var b: Dictionary = estados().get("boton", {})
	for cls in ["Button", "OptionButton"]:
		var normal := t.get_stylebox("normal", cls)
		var hover := t.get_stylebox("hover", cls)
		var prs := t.get_stylebox("pressed", cls)
		t.set_stylebox("hover", cls, _con_estado(hover, b.get("hover_borde", Palette.UI_TEXT), float(b.get("hover_px", 2))))
		t.set_stylebox("pressed", cls, _con_estado(prs, b.get("apretado_borde", Palette.UI_ACCENT), float(b.get("apretado_px", 3))))
		t.set_stylebox("hover_pressed", cls, t.get_stylebox("pressed", cls))
		t.set_stylebox("disabled", cls, _con_estado(t.get_stylebox("disabled", cls) if t.has_stylebox("disabled", cls) else normal, b.get("apagado_borde", Palette.UI_DIM), 1.0))
		t.set_stylebox("focus", cls, _con_estado(null, b.get("foco", Palette.UI_TEXT), float(b.get("foco_px", 3)), true, float(b.get("foco_aire_px", 3))))
		t.set_color("font_disabled_color", cls, b.get("apagado_texto", Palette.UI_DIM))
		t.set_color("font_focus_color", cls, Palette.UI_TEXT)
		t.set_color("font_hover_color", cls, Palette.hover_texto())
		t.set_color("font_hover_pressed_color", cls, Palette.hover_texto())
	# Las ayudas: papel claro (u oscuro) pleno, filete del acento y letra que se lee.
	var a: Dictionary = estados().get("ayuda", {})
	var sb := StyleBoxFlat.new()
	sb.bg_color = a.get("fondo", Palette.PAPEL_PASTILLA)
	sb.border_color = a.get("borde", Palette.UI_ACCENT)
	sb.set_border_width_all(int(a.get("borde_px", 2)))
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 3)
	for lado in [SIDE_LEFT, SIDE_RIGHT]:
		sb.set_content_margin(lado, 12)
	for lado in [SIDE_TOP, SIDE_BOTTOM]:
		sb.set_content_margin(lado, 8)
	t.set_stylebox("panel", "TooltipPanel", sb)
	t.set_color("font_color", "TooltipLabel", a.get("texto", Palette.UI_TEXT))
	t.set_font("font", "TooltipLabel", Hud.font)
	t.set_font_size("font_size", "TooltipLabel", Hud.ts(int(a.get("texto_px", 16))))


# ---------------------------------------------------------------- Fondo

## Cuadro de fondo: --fondo=clave, o menu_colorido.fondo, o uno al azar (una vez por sesión).
static func elegir_fondo() -> String:
	if fondo_clave != "":
		return fondo_clave
	var fondos: Dictionary = cfg().get("fondos", {})
	var k := str(cfg().get("fondo", "azar"))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fondo="):
			k = a.split("=")[1]
	if not fondos.has(k):
		var ks := fondos.keys()
		k = str(ks[randi() % ks.size()]) if not ks.is_empty() else ""
	fondo_clave = k
	return k


static func textura_fondo() -> Texture2D:
	var k := elegir_fondo()
	var ruta := "res://assets/ui/menu/fondo_%s.webp" % k
	return load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null


static func pie_fondo() -> String:
	return str((cfg().get("fondos", {}) as Dictionary).get(elegir_fondo(), {}).get("pie", ""))


## El cuadro a pantalla completa (cubre, sin deformar) y el velo de algodón de la izquierda.
static func fondo(parent: Control) -> void:
	var t := textura_fondo()
	if t != null:
		var tr := TextureRect.new()
		tr.name = "FondoPintado"
		tr.texture = t
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(tr)
	var v: Dictionary = cfg().get("velo", {})
	var c := Color(str(v.get("color", "f6eedd")))
	var grad := Gradient.new()
	grad.set_color(0, Color(c, float(v.get("alfa", 0.9))))
	grad.set_color(1, Color(c, 0.0))
	grad.add_point(0.62, Color(c, float(v.get("alfa", 0.9)) * 0.8))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(float(v.get("hasta", 0.56)), 0)
	var vr := TextureRect.new()
	vr.texture = gt
	vr.stretch_mode = TextureRect.STRETCH_SCALE
	vr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(vr)


## Fondo de las pantallas de adentro (campañas, a medida, red, créditos): el mismo cuadro, algodón
## encima y una tira con los colores de la paleta arriba. Si `cuadro` es false, solo el algodón.
static func fondo_pantalla(parent: Control, cuadro := true) -> void:
	var t := textura_fondo() if cuadro else null
	if t != null:
		var tr := TextureRect.new()
		tr.texture = t
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(tr)
	var pa: Dictionary = cfg().get("pantalla", {})
	var papel := Papel.new()
	papel.alfa = float(pa.get("papel_alfa", 0.88)) if t != null else 1.0
	papel.tira = float(pa.get("tira_px", 8))
	papel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	papel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(papel)


## Algodón a pantalla completa y la tira de colores de la paleta arriba.
class Papel:
	extends Control
	var alfa := 0.88
	var tira := 8.0

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(Palette.UI_BG, alfa))
		Hud.MARCO.superficie(get_canvas_item(), r, Color(1, 1, 1, alfa * 0.85))
		var cols := MenuColorido.colores_paleta()
		if cols.is_empty() or tira <= 0.0:
			return
		var w := size.x / cols.size()
		for i in cols.size():
			draw_rect(Rect2(i * w, 0, w + 1, tira), cols[i])


## Los colores fuertes de la paleta (sin el algodón ni la tinta), para tiras y muestras.
static func colores_paleta() -> Array[Color]:
	var out: Array[Color] = []
	for c: Dictionary in Palette.temas().get("claro", {}).get("paleta", []):
		var col := Color(str(c["color"]))
		if col.get_luminance() > 0.12 and col.get_luminance() < 0.8:
			out.append(col)
	return out


# ---------------------------------------------------------------- Fajas

## Texturas cargadas una vez y guardadas: dibujadas por RID, si nadie las retiene se liberan antes
## de que se pinte el cuadro (y salen blancas).
static var _texs: Dictionary = {}


static func tex(ruta: String) -> Texture2D:
	if not _texs.has(ruta):
		_texs[ruta] = load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null
	return _texs[ruta]


static func faja_tex(pueblo: String) -> Texture2D:
	var ruta := "res://assets/ui/hud/%s/faja.png" % pueblo
	if not ResourceLoader.exists(ruta):
		ruta = "res://assets/ui/hud/neutro/faja.png"
	return tex(ruta)


## La faja del pueblo en `r`, repetida a lo largo: horizontal (a lo ancho) o vertical (a lo alto).
## La textura es una vuelta del dibujo; su alto pasa a medir el ancho de la franja.
static func faja(rid: RID, r: Rect2, pueblo: String, vertical: bool, mod := Color.WHITE) -> void:
	var t := faja_tex(pueblo)
	if t == null:
		return
	var ts := t.get_size()
	var grosor := r.size.x if vertical else r.size.y
	var largo := r.size.y if vertical else r.size.x
	var k := grosor / ts.y
	var paso := ts.x * k
	if vertical:
		RenderingServer.canvas_item_add_set_transform(rid, Transform2D(PI * 0.5, r.position + Vector2(r.size.x, 0)))
	else:
		RenderingServer.canvas_item_add_set_transform(rid, Transform2D(0.0, r.position))
	var x := 0.0
	while x < largo:
		var w := minf(paso, largo - x)
		RenderingServer.canvas_item_add_texture_rect_region(rid, Rect2(x, 0, w, grosor), t.get_rid(), Rect2(0, 0, w / k, ts.y), mod)
		x += paso
	RenderingServer.canvas_item_add_set_transform(rid, Transform2D.IDENTITY)


# ---------------------------------------------------------------- Botones

## StyleBox del botón de color: sombra, color pleno con el grano del papel, la faja del pueblo a la
## izquierda y, con el ratón o el foco del teclado, un filo de azafrán (se ve sin el color: grosor).
class EstiloTejido:
	extends StyleBox
	var fill := Color("b0204e")
	var pueblo := "neutro"
	var estado := "normal"
	var faja_px := 16.0
	var radio := 6

	func _init() -> void:
		content_margin_left = 30
		content_margin_right = 18
		content_margin_top = 8
		content_margin_bottom = 8

	func _draw(rid: RID, r: Rect2) -> void:
		# --- proceso/108 --- el hover oscurece (sube el contraste del texto blanco, no lo baja) y
		# suma un filete; el foco es un anillo de tinta afuera; lo deshabilitado se sigue leyendo.
		var tj: Dictionary = MenuColorido.estados().get("tejido", {})
		var c := fill
		match estado:
			"hover":
				c = MenuColorido.fill_hover(fill)
			"pressed":
				c = fill.darkened(float(tj.get("apretado_oscurece", 0.2)))
			"disabled":
				c = fill.lerp(tj.get("apagado_gris", Color("77706a")), float(tj.get("apagado_mezcla", 0.55)))
		var sb := StyleBoxFlat.new()
		sb.bg_color = c
		sb.set_corner_radius_all(radio)
		sb.shadow_color = Color(0.25, 0.15, 0.05, 0.28 if estado != "pressed" else 0.12)
		sb.shadow_size = 8 if estado != "pressed" else 3
		sb.shadow_offset = Vector2(0, 3)
		sb.draw(rid, r)
		# Grano del papel pintado (proceso/68), suave: el color queda pleno pero no plano.
		var t := MenuColorido.tex("res://assets/ui/hud/superficie.webp")
		if t != null:
			var ts := t.get_size() * 0.5
			var reg := Rect2(Vector2.ZERO, Vector2(minf(r.size.x, ts.x), minf(r.size.y, ts.y)) * 2.0)
			RenderingServer.canvas_item_add_texture_rect_region(rid, r.grow(-1), t.get_rid(), reg, Color(1, 1, 1, 0.16))
		# Luz arriba y faja a la izquierda.
		RenderingServer.canvas_item_add_rect(rid, Rect2(r.position + Vector2(faja_px, 1), Vector2(r.size.x - faja_px - 2, 2)), Color(1, 1, 1, 0.22))
		MenuColorido.faja(rid, Rect2(r.position, Vector2(faja_px, r.size.y)), pueblo, true)
		if estado in ["hover", "pressed"]:
			var o := StyleBoxFlat.new()
			o.draw_center = false
			o.border_color = MenuColorido.borde_tejido(fill)
			o.set_border_width_all(int(tj.get("hover_px", 3)) + (1 if estado == "pressed" else 0))
			o.set_corner_radius_all(radio)
			o.draw(rid, r)
		elif estado == "focus":
			MenuColorido.anillo(rid, r, tj.get("foco", Palette.UI_TEXT), float(tj.get("foco_px", 3)), float(tj.get("foco_aire_px", 4)), radio)


## El color del botón con el ratón encima: se aleja del color de la letra (los oscuros, con letra
## blanca, se oscurecen; los de papel, con tinta, se aclaran). Así el hover nunca baja el contraste.
static func fill_hover(fill: Color) -> Color:
	var k := float(estados().get("tejido", {}).get("hover_oscurece", 0.1))
	return fill.lightened(k) if fill.get_luminance() > 0.5 else fill.darkened(k)


## El filete del hover de un botón de color: azafrán sobre los oscuros, acento sobre los de papel
## (el azafrán sobre el algodón no llega a 3:1).
static func borde_tejido(fill: Color) -> Color:
	var tj: Dictionary = estados().get("tejido", {})
	return tj.get("hover_borde_sobre_claro", Color("8a4b00")) if fill.get_luminance() > 0.5 else tj.get("hover_borde_sobre_oscuro", Color("f2c14e"))


static func _estilos(b: Button, fill: Color, pueblo: String, fpx: float) -> void:
	for est in ["normal", "hover", "pressed", "focus", "disabled"]:
		var s := EstiloTejido.new()
		s.fill = fill
		s.pueblo = pueblo
		s.estado = est
		s.faja_px = fpx
		b.add_theme_stylebox_override(est, s)
	b.add_theme_stylebox_override("hover_pressed", b.get_theme_stylebox("pressed"))


## Botón grande del menú: título y subtítulo en blanco sobre el color, faja del pueblo.
static func boton_primario(d: Dictionary, cb: Callable) -> Button:
	var b := Button.new()
	b.name = "Boton_" + str(d.get("id", ""))
	b.custom_minimum_size = par("primario_px", Vector2(460, 84))
	b.focus_mode = Control.FOCUS_ALL
	_estilos(b, Color(str(d.get("color", "b0204e"))), str(d.get("faja", "neutro")), num("faja_px", 16))
	var fpx := num("faja_px", 16)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = fpx + 20
	box.offset_right = -12
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	b.add_child(box)
	var t := Label.new()
	t.text = str(d.get("texto", ""))
	t.add_theme_font_override("font", load("res://assets/fonts/FiraSans-Bold.ttf"))
	t.add_theme_font_size_override("font_size", Hud.ts(int(num("primario_texto_px", 30))))
	t.add_theme_color_override("font_color", Palette.UI_SOBRE)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.25))
	t.add_theme_constant_override("shadow_offset_y", 2)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(t)
	if str(d.get("sub", "")) != "":
		var s := Label.new()
		s.text = str(d["sub"])
		s.add_theme_font_override("font", Hud.font)
		s.add_theme_font_size_override("font_size", Hud.ts(int(num("primario_sub_px", 16))))
		s.add_theme_color_override("font_color", Color(Palette.UI_SOBRE, 0.92))
		s.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(s)
	b.pressed.connect(cb)
	b.tooltip_text = str(d.get("sub", ""))
	return b


## Botón chico (secundario): papel claro con la faja del pueblo y la tinta del tema.
static func boton_secundario(d: Dictionary, cb: Callable) -> Button:
	var b := Button.new()
	b.name = "Boton_" + str(d.get("id", ""))
	b.text = str(d.get("texto", ""))
	b.custom_minimum_size = par("secundario_px", Vector2(148, 52))
	b.focus_mode = Control.FOCUS_ALL
	_estilos(b, Color(str(d.get("color", "fbf4e4"))), str(d.get("faja", "neutro")), num("faja_px", 16) * 0.75)
	b.add_theme_font_override("font", Hud.font_b)
	b.add_theme_font_size_override("font_size", Hud.ts(int(num("secundario_texto_px", 19))))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Palette.UI_TEXT)
	b.add_theme_color_override("font_disabled_color", Palette.UI_TEXT) # --- proceso/108 --- sobre el gris se lee
	b.pressed.connect(cb)
	return b


## Botón de color para las pantallas (Volver, Jugar, Comenzar…): como el secundario pero con el
## color dado y el texto blanco; sin color, el secundario de papel.
static func boton(texto: String, cb: Callable, color := "", pueblo := "neutro", ancho := 0.0) -> Button:
	var d := {"texto": texto, "faja": pueblo}
	if color != "":
		d["color"] = color
	var b := boton_secundario(d, cb)
	if ancho > 0.0:
		b.custom_minimum_size.x = ancho
	if color != "":
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
			b.add_theme_color_override(k, Palette.UI_SOBRE)
	return b


# ---------------------------------------------------------------- Tema de los controles

## Desplegables, campos, interruptores y listas sobre papel claro (el de Opciones con el tema actual,
## más el campo de texto y el desplegable con borde de tinta).
static func tema() -> Theme:
	var t := Opciones.tema()
	var campo := StyleBoxFlat.new()
	campo.bg_color = Color("fffaf0")
	campo.border_color = Color(Palette.UI_TEXT, 0.35)
	campo.set_border_width_all(1)
	campo.set_corner_radius_all(5)
	campo.content_margin_left = 10
	campo.content_margin_right = 10
	campo.content_margin_top = 4
	campo.content_margin_bottom = 4
	var foco := campo.duplicate() as StyleBoxFlat
	foco.border_color = Palette.UI_ACCENT
	foco.set_border_width_all(2)
	t.set_stylebox("normal", "LineEdit", campo)
	t.set_stylebox("focus", "LineEdit", foco)
	t.set_color("font_color", "LineEdit", Palette.UI_TEXT)
	t.set_color("font_placeholder_color", "LineEdit", Color(Palette.UI_DIM, 0.8))
	t.set_color("caret_color", "LineEdit", Palette.UI_TEXT)
	for cls in ["CheckButton", "CheckBox"]:
		t.set_color("font_color", cls, Palette.UI_TEXT)
		t.set_color("font_hover_color", cls, Palette.hover_texto())
		t.set_color("font_pressed_color", cls, Palette.UI_TEXT)
		t.set_color("font_disabled_color", cls, Color(Palette.UI_DIM, 0.7))
	for cls in ["Button", "OptionButton"]:
		t.set_color("font_disabled_color", cls, Color(Palette.UI_DIM, 0.75))
		t.set_color("font_focus_color", cls, Palette.UI_TEXT)
		t.set_color("font_hover_pressed_color", cls, Palette.UI_TEXT)
	t.set_color("font_color", "Label", Palette.UI_TEXT)
	t.set_color("font_color", "TooltipLabel", Palette.UI_TEXT)
	t.set_stylebox("panel", "TooltipPanel", Hud.panel_box(6))
	var sep := StyleBoxLine.new()
	sep.color = Color(Palette.UI_TEXT, 0.18)
	sep.thickness = 2
	t.set_stylebox("separator", "HSeparator", sep)
	var bar := StyleBoxFlat.new()
	bar.bg_color = Color(Palette.UI_TEXT, 0.25)
	bar.set_corner_radius_all(4)
	t.set_stylebox("grabber", "VScrollBar", bar)
	t.set_stylebox("grabber_highlight", "VScrollBar", bar)
	t.set_stylebox("scroll", "VScrollBar", StyleBoxEmpty.new())
	estados_en_tema(t) # --- proceso/108 ---
	return t

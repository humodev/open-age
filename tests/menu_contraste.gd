extends SceneTree
## --- proceso/108 --- Contraste WCAG 2.2 de la pantalla de pueblos y de los botones del menú, en
## cada estado (normal, hover, apretado, foco, deshabilitado), en los temas claro y oscuro y en los
## cinco modos de color. Lee los mismos valores que la interfaz (data/interfaz.json → temas y
## estados_menu, MenuColorido.estados()) y mide cada par contra los dos extremos del fondo.
##
## Umbrales: texto 4,5:1 (3:1 si es grande: 24 px, o 18,66 px en negrita); bordes, filetes, anillos
## de foco y marcas de estado 3:1 (WCAG 1.4.11 y 2.4.13). Lo deshabilitado lo exime WCAG; acá se
## pide 3:1 para que se lea. Además: el hover nunca baja el contraste del texto respecto de normal.
## La ficha mide la letra sobre el hito pintado de cada pueblo, píxel por píxel (percentil 0,5).
##   godot --headless --path . -s tests/menu_contraste.gd

const TEXTO := 4.5
const TEXTO_GRANDE := 3.0
const NO_TEXTO := 3.0
const APAGADO := 3.0

var _fallas: Array[String] = []
var _filas: Array[String] = []
var _modo := ""


func _init() -> void:
	for modo in Palette.MODOS_ORDEN:
		Palette.aplicar(modo)
		_modo = modo
		for tema in ["claro", "oscuro"]:
			Palette.tema(tema)
			_medir(tema)
	Palette.aplicar("normal")
	Palette.tema("oscuro")
	print("Pares de la pantalla de pueblos y del menú (modo normal; los otros modos dan lo mismo o fallan abajo):")
	for f in _filas:
		print(f)
	for f in _fallas:
		print("FALLO ", f)
	print("MENU_CONTRASTE: ", "OK" if _fallas.is_empty() else "FALLO (%d)" % _fallas.size())
	quit(0 if _fallas.is_empty() else 1)


static func luminancia(c: Color) -> float:
	return 0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b)


static func _lin(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


static func contraste(a: Color, b: Color) -> float:
	var la := luminancia(a)
	var lb := luminancia(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## `c` con su alfa sobre `fondo` (opaco).
static func sobre(c: Color, fondo: Color) -> Color:
	return Color(fondo.lerp(Color(c, 1.0), c.a), 1.0)


## Contraste peor de `c` (con alfa) contra los extremos del fondo del tema.
func _peor(c: Color, fondos: Array) -> float:
	var k := INF
	for f: Color in fondos:
		k = minf(k, contraste(sobre(c, f), f))
	return k


func _exigir(tema: String, pantalla: String, item: String, estado: String, k: float, minimo: float, que: String) -> void:
	if _modo == "normal":
		_filas.append("  %-6s %-16s %-28s %-10s %6.2f:1  (mín. %.1f, %s)" % [tema, pantalla, item, estado, k, minimo, que])
	if k < minimo - 0.005:
		_fallas.append("[%s/%s] %s · %s · %s: %.2f:1 < %.1f (%s)" % [_modo, tema, pantalla, item, estado, k, minimo, que])


func _medir(tema: String) -> void:
	var e := MenuColorido.estados(tema)
	if e.is_empty():
		_fallas.append("falta estados_menu.%s en data/interfaz.json" % tema)
		return
	var fondos: Array = e.get("fondo", [Palette.UI_BG])
	# Texto de la ficha y de las tarjetas.
	for par in [["texto", Palette.UI_TEXT], ["atenuado (pistas, «Flojo en»)", Palette.UI_DIM], ["acento (títulos, región)", Palette.UI_ACCENT]]:
		_exigir(tema, "ficha", par[0], "normal", _peor(par[1], fondos), TEXTO, "texto")
	# Tarjetas de los pueblos.
	var t: Dictionary = e["tarjeta"]
	var hover_borde := Color(t["hover_borde"], float(t["hover_alfa"]))
	_exigir(tema, "tarjetas", "nombre", "hover", _peor_sobre(Palette.UI_TEXT, Color(t["hover_borde"], float(t["hover_relleno_alfa"])), fondos), TEXTO, "texto")
	_exigir(tema, "tarjetas", "filete y subrayado", "hover", _peor(hover_borde, fondos), NO_TEXTO, "no texto")
	_exigir(tema, "tarjetas", "nombre", "elegida", _peor_sobre(Palette.UI_TEXT, Color(t["sel"], float(t["sel_relleno_alfa"])), fondos), TEXTO, "texto")
	_exigir(tema, "tarjetas", "marco y muesca", "elegida", minf(_peor(t["sel"], fondos), _peor_sobre(t["sel"], Color(t["sel"], float(t["sel_relleno_alfa"])), fondos)), NO_TEXTO, "no texto")
	_exigir(tema, "tarjetas", "anillo de foco", "foco", _peor(t["foco"], fondos), NO_TEXTO, "foco")
	if float(t["hover_px"]) < 2.0 or float(t["foco_px"]) < 2.0:
		_fallas.append("[%s] tarjetas: el hover y el foco necesitan 2 px o más (no solo color)" % tema)
	# Botones de papel (Volver, Elegir, Jugar, Ver pueblos, desplegables).
	var b: Dictionary = e["boton"]
	_exigir(tema, "botones", "texto", "normal", _peor(Palette.UI_TEXT, fondos), TEXTO, "texto")
	_exigir(tema, "botones", "texto", "hover", _peor(Palette.hover_texto(), fondos), TEXTO, "texto")
	if _peor(Palette.hover_texto(), fondos) < _peor(Palette.UI_TEXT, fondos) - 0.01:
		_fallas.append("[%s] botones: el hover baja el contraste del texto" % tema)
	_exigir(tema, "botones", "filete", "hover", _peor(b["hover_borde"], fondos), NO_TEXTO, "no texto")
	_exigir(tema, "botones", "texto", "apretado", _peor_sobre(Palette.hover_texto(), Color(Palette.UI_ACCENT, 0.3), fondos), TEXTO, "texto")
	_exigir(tema, "botones", "filete", "apretado", _peor(b["apretado_borde"], fondos), NO_TEXTO, "no texto")
	_exigir(tema, "botones", "anillo de foco", "foco", _peor(b["foco"], fondos), NO_TEXTO, "foco")
	_exigir(tema, "botones", "texto", "deshabilitado", _peor(b["apagado_texto"], fondos), APAGADO, "se lee")
	# Ayudas (tooltips) y la pista del teclado.
	var a: Dictionary = e["ayuda"]
	_exigir(tema, "ayudas", "texto", "normal", contraste(a["texto"], a["fondo"]), TEXTO, "texto")
	_exigir(tema, "ayudas", "borde", "normal", _peor(a["borde"], fondos), NO_TEXTO, "no texto")
	# Chips con ayuda en la ficha.
	var ch: Dictionary = e["chip"]
	_exigir(tema, "ficha", "unidad/edificio/hito", "hover", _peor(ch["hover_borde"], fondos), NO_TEXTO, "no texto")
	_exigir(tema, "ficha", "unidad/edificio/hito", "foco", _peor(ch["foco"], fondos), NO_TEXTO, "foco")
	# Botones de color con la faja (menú y pantallas): blanco sobre el color en cada estado.
	if tema == "claro":
		_medir_tejido(e, fondos)
	# Letra sobre el hito pintado de cada pueblo.
	_medir_hitos(tema, e, fondos)


## Texto `c` sobre un relleno con alfa encima de cada extremo del fondo.
func _peor_sobre(c: Color, relleno: Color, fondos: Array) -> float:
	var k := INF
	for f: Color in fondos:
		k = minf(k, contraste(c, sobre(relleno, f)))
	return k


func _medir_tejido(e: Dictionary, fondos: Array) -> void:
	var tj: Dictionary = e["tejido"]
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
	var mc: Dictionary = all.get("menu_colorido", {})
	var botones: Array = []
	for d: Dictionary in mc.get("primarios", []):
		botones.append([str(d["texto"]), Color(str(d["color"])), Palette.UI_SOBRE])
	botones.append(["destacado", Color(str(mc.get("destacado", {}).get("color", "c47a1c"))), Palette.UI_SOBRE])
	botones.append(["secundario de papel", Color("fbf4e4"), Palette.UI_TEXT])
	for bt: Array in botones:
		var fill: Color = bt[1]
		var letra: Color = bt[2]
		var normal := contraste(letra, fill)
		var hover := contraste(letra, MenuColorido.fill_hover(fill))
		var prs := contraste(letra, fill.darkened(float(tj["apretado_oscurece"])))
		var apag := contraste(letra, fill.lerp(tj["apagado_gris"], float(tj["apagado_mezcla"])))
		var nom := "«%s»" % bt[0]
		_exigir("claro", "botón de color", nom, "normal", normal, TEXTO, "texto")
		_exigir("claro", "botón de color", nom, "hover", hover, TEXTO, "texto")
		if hover < normal - 0.01:
			_fallas.append("[claro] botón %s: el hover baja el contraste (%.2f < %.2f)" % [nom, hover, normal])
		_exigir("claro", "botón de color", nom, "apretado", prs, TEXTO, "texto")
		_exigir("claro", "botón de color", nom, "deshabilitado", apag, APAGADO, "se lee")
		var fil := MenuColorido.borde_tejido(fill)
		_exigir("claro", "botón de color", nom + " filete", "hover", contraste(fil, MenuColorido.fill_hover(fill)), NO_TEXTO, "no texto")
		_exigir("claro", "botón de color", nom + " anillo", "foco", _peor(tj["foco"], fondos), NO_TEXTO, "foco")


## Cada hito pintado de fondo con su modulado y el velo encima, sobre el papel: el percentil 0,5 más
## oscuro (claro) o más claro (oscuro) contra la letra atenuada, el acento y el texto.
func _medir_hitos(tema: String, e: Dictionary, fondos: Array) -> void:
	var data := SimData.load_default()
	var mod := SeleccionPueblo.mod_fondo()
	var velo := Color(e.get("ficha_velo", Palette.UI_BG), float(e.get("ficha_velo_alfa", 0.0)))
	var peor_k := INF
	var peor_n := ""
	for k: String in data.civs.keys():
		if data.civs[k].civ.get("solo_ia", false):
			continue
		var f := FichaPueblo.de(data, k)
		var a := ArtePueblo.arte(k, str(f.get("fondo", "")))
		if a.is_empty():
			continue
		var img := (a["tex"] as Texture2D).get_image()
		if img == null:
			continue
		if img.is_compressed():
			img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		var claro := Palette.claro()
		for fondo: Color in fondos:
			var ls := PackedFloat32Array()
			for y in range(0, img.get_height(), 3):
				for x in range(0, img.get_width(), 3):
					var p := img.get_pixel(x, y)
					var pm := Color(p.r * mod.r, p.g * mod.g, p.b * mod.b, p.a * mod.a)
					var c := sobre(velo, sobre(pm, fondo))
					ls.append(luminancia(c))
			ls.sort()
			var l := ls[int(ls.size() * 0.005)] if claro else ls[int(ls.size() * 0.995)]
			for par in [["atenuado", Palette.UI_DIM], ["acento", Palette.UI_ACCENT], ["texto", Palette.UI_TEXT]]:
				var lt := luminancia(par[1])
				var kk := (maxf(lt, l) + 0.05) / (minf(lt, l) + 0.05)
				if kk < peor_k:
					peor_k = kk
					peor_n = "%s sobre el hito de %s" % [par[0], k]
	if peor_n != "":
		_exigir(tema, "ficha", "letra sobre el hito", peor_n, peor_k, TEXTO, "texto")

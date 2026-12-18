class_name Emblemas
extends RefCounted
## El emblema del jugador (proceso/121-estandartes-y-emblema; C-163: «tiene objetos que aparecen en el
## centro que son customizables por jugador»). Cada jugador elige uno de data/emblemas.json (Opciones →
## Interfaz, la partida a medida y la sala de red); la IA y quien no elige reciben uno de la semilla,
## sin repetir mientras alcancen. Se ve en los estandartes de los edificios (src/game/estandartes.gd),
## en el puntaje y en las barras del observador.
##
## No es estado de la simulación: lo fija main.gd al armar la partida (como Palette.colores), viaja en
## los argumentos de la partida (`emblemas`), en la meta de las repeticiones y en los guardados.

const RUTA := "res://data/emblemas.json"

## Elegido por jugador (índice de la lista); -1 o nada = de la semilla.
static var elegidos: Array = []
## La semilla de la partida (para los que no eligen).
static var semilla := 0
static var _cfg := {}
static var _hoja: Texture2D = null
static var _iconos := {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(RUTA))
		_cfg = raw if raw is Dictionary else {"lista": []}
	return _cfg


static func lista() -> Array:
	return cfg().get("lista", [])


static func cantidad() -> int:
	return lista().size()


static func nombre(i: int) -> String:
	if i < 0 or i >= cantidad():
		return "Al azar"
	return str((lista()[i] as Dictionary).get("nombre", ""))


static func hoja() -> Texture2D:
	if _hoja == null:
		var ruta := str(cfg().get("hoja", ""))
		_hoja = load(ruta) if ruta != "" and ResourceLoader.exists(ruta) else null
	return _hoja


## Columnas y filas de la hoja.
static func grilla() -> Vector2:
	return Vector2(float(cfg().get("columnas", 6)), float(cfg().get("filas", 3)))


## El emblema del jugador `pid`: el elegido, o uno de la semilla que no use otro (mientras alcancen).
## -1 para los neutrales.
static func de(pid: int) -> int:
	var n := cantidad()
	if pid < 0 or n == 0:
		return -1
	if pid < elegidos.size() and int(elegidos[pid]) >= 0:
		return int(elegidos[pid]) % n
	var usados := {}
	for q in elegidos.size():
		if int(elegidos[q]) >= 0:
			usados[int(elegidos[q]) % n] = true
	for q in pid: # los de la semilla de los jugadores anteriores
		if q >= elegidos.size() or int(elegidos[q]) < 0:
			usados[_de_semilla(q, usados, n)] = true
	return _de_semilla(pid, usados, n)


static func _de_semilla(pid: int, usados: Dictionary, n: int) -> int:
	var h := absi((semilla * 7919 + (pid + 1) * 104729) % 1000003)
	var i := h % n
	for k in n:
		var c := (i + k) % n
		if not usados.has(c):
			return c
	return i


## Lo que llega de los argumentos (`[3, -1]`, `"3,-1"` o nada).
static func desde_args(v: Variant) -> Array:
	if v is String:
		return Array((v as String).split(",", false)).map(func(c: String) -> int: return int(c))
	if v is Array:
		return (v as Array).map(func(c: Variant) -> int: return int(c))
	return []


## Ícono para la interfaz (botones y listas): la celda de la hoja.
static func icono(i: int) -> Texture2D:
	if i < 0 or hoja() == null:
		return null
	if not _iconos.has(i):
		var g := grilla()
		var cel := Vector2(hoja().get_width() / g.x, hoja().get_height() / g.y)
		var at := AtlasTexture.new()
		at.atlas = hoja()
		at.region = Rect2(Vector2(i % int(g.x), i / int(g.x)) * cel, cel)
		_iconos[i] = at
	return _iconos[i]


## Dibuja el emblema `i` en `r` con el color `tinta` (puntaje, observador).
static func dibujar(ci: CanvasItem, r: Rect2, i: int, tinta: Color) -> void:
	var t := icono(i)
	if t != null:
		ci.draw_texture_rect(t, r, false, tinta)


## Una lista desplegable de emblemas (con «Al azar» primero si `con_azar`): el índice del ítem es el
## emblema + 1 (o el emblema, sin azar).
static func opciones(ancho: float, con_azar := true) -> OptionButton:
	var ob := OptionButton.new()
	ob.custom_minimum_size = Vector2(ancho, 30)
	ob.add_theme_font_override("font", Hud.font)
	ob.add_theme_font_size_override("font_size", Hud.ts(14))
	ob.fit_to_longest_item = false
	ob.clip_text = true
	ob.expand_icon = false
	if con_azar:
		ob.add_item("Al azar")
	for i in cantidad():
		ob.add_icon_item(_icono_chico(i), nombre(i))
	ob.tooltip_text = "Tu emblema: va en los estandartes de tus edificios, en el puntaje y en el observador."
	return ob


## El ícono de la lista, chico y sobre un fondo oscuro (el blanco de la hoja no se ve sobre el claro).
static var _chicos := {}
static func _icono_chico(i: int) -> Texture2D:
	if _chicos.has(i):
		return _chicos[i]
	var t := icono(i)
	if t == null:
		return null
	var img := (t as AtlasTexture).atlas.get_image()
	if img == null:
		return t
	if img.is_compressed():
		img.decompress()
	var reg := (t as AtlasTexture).region
	var cel := img.get_region(Rect2i(reg))
	cel.convert(Image.FORMAT_RGBA8)
	cel.resize(22, 22, Image.INTERPOLATE_LANCZOS)
	var out := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.24, 0.2, 0.17))
	out.blend_rect(cel, Rect2i(0, 0, 22, 22), Vector2i(1, 1))
	var it := ImageTexture.create_from_image(out)
	_chicos[i] = it
	return it

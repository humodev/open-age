extends Control
## Avisos del momento con jerarquía (docs/diseno/interfaz/00-auditoria.md, P6 y mejora 7).
##
## Cada aviso tiene tipo (ataque, decision, hito, info), color, ícono y fondo propio. Se apilan
## arriba al centro, el más nuevo arriba, sin pisarse; si llega el mismo texto se suma (×2).
## Los que tienen lugar en el mapa se recuerdan: Espacio lleva al último (primero los ataques)
## e Inicio recorre los anteriores. Un clic en un aviso con lugar también lleva la cámara.
## El registro completo es de otro panel (src/game/ui/panel_sucesos.gd): esto es solo el momento.

const ANCHO := 560.0
const ALTO := 38.0
const SEP := 6.0
const TIPOS := {
	"ataque": {"icono": "atacar"},
	"decision": {"icono": "decision"},
	"hito": {"icono": "hito_logro"},
	"info": {"icono": "info"},
}

## --- ronda 6 --- Un cuerpo en renglones («• Te frenaron…», el resumen de la pelea) va en letra
## más grande y con una viñeta por renglón (jugador nuevo, ronda 6: «seis renglones de letra chica»).
const RENGLON_PX := 16
const RENGLON_SEP := 3.0

var cfg: Dictionary = {}


## --- proceso/106 --- Ancho de los avisos: el de la compacta (hud_estilo.compacta.avisos) o ANCHO.
static func ancho() -> float:
	return Hud.MARCO.num("ancho", ANCHO, "avisos")
var lista: Array[Dictionary] = [] # {texto, tipo, t, dur, n, lugar}
var historial: Array[Dictionary] = [] # {lugar: Vector3, tipo, texto}, el más nuevo al final
var _ciclo := -1
var _hits: Array = [] # [Rect2, Dictionary]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var path := "res://data/interfaz.json"
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	cfg = all.get("avisos", {})


static func color(tipo: String) -> Color:
	match tipo:
		"ataque":
			return Palette.UI_BAD
		"decision":
			return Palette.UI_ACCENT
		"hito":
			return Palette.UI_GOOD
	return Palette.UI_TEXT


## Agrega un aviso. `secs` < 0 usa la duración del tipo; `lugar` (Vector3 del mundo) lo vuelve saltable.
func push(texto: String, tipo: String = "info", secs: float = -1.0, lugar: Variant = null) -> void:
	if not TIPOS.has(tipo):
		tipo = "info"
	var dur := secs if secs > 0.0 else float((cfg.get("duracion_s", {}) as Dictionary).get(tipo, 2.6))
	for a in lista:
		if a["texto"] == texto and a["tipo"] == tipo and _misma_zona(a.get("lugar"), lugar): # --- fluidez 4 ---
			a["n"] = int(a["n"]) + 1
			a["t"] = maxf(float(a["t"]), dur)
			if lugar is Vector3:
				a["lugar"] = lugar
				_recordar(lugar, tipo, texto)
			lista.erase(a)
			lista.push_front(a)
			queue_redraw()
			return
	lista.push_front({"texto": texto, "tipo": tipo, "t": dur, "dur": dur, "n": 1, "lugar": lugar})
	var maxv := int(cfg.get("max_visibles", 4))
	while lista.size() > maxv:
		lista.pop_back()
	if lugar is Vector3:
		_recordar(lugar, tipo, texto)
	queue_redraw()


# --- fluidez 4 --- Lo mismo en otra zona no se suma: es otro aviso, con su propio Espacio.
func _misma_zona(a: Variant, b: Variant) -> bool:
	if not (a is Vector3) or not (b is Vector3):
		return true
	var r := float(cfg.get("fusion_casillas", 12))
	return Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z)) <= r


func _recordar(lugar: Vector3, tipo: String, texto: String) -> void:
	historial.append({"lugar": lugar, "tipo": tipo, "texto": texto})
	while historial.size() > int(cfg.get("historial", 12)):
		historial.pop_front()
	_ciclo = -1


## Lugar al que saltar: el último ataque (o el último suceso si no hubo ataques) con Espacio;
## con `ciclar` (Inicio), el siguiente más viejo cada vez. null si no hay ninguno.
func saltar(ciclar: bool) -> Variant:
	if historial.is_empty():
		return null
	if ciclar:
		_ciclo = (historial.size() - 1) if _ciclo <= 0 else _ciclo - 1
		return historial[_ciclo]["lugar"]
	for i in range(historial.size() - 1, -1, -1):
		if historial[i]["tipo"] == "ataque":
			_ciclo = i
			return historial[i]["lugar"]
	_ciclo = historial.size() - 1
	return historial[-1]["lugar"]


## --- proceso/126 --- El último aviso con lugar, del tipo que sea (doble toque de Espacio).
func saltar_ultimo() -> Variant:
	if historial.is_empty():
		return null
	_ciclo = historial.size() - 1
	return historial[-1]["lugar"]


func _process(delta: float) -> void:
	if lista.is_empty():
		return
	for a in lista.duplicate():
		a["t"] = float(a["t"]) - delta
		if float(a["t"]) <= 0.0:
			lista.erase(a)
	queue_redraw()


## Alto que ocupa la pila dibujada (para correr el diálogo de campaña debajo).
func alto_usado() -> float:
	return 0.0 if _hits.is_empty() else (_hits[-1][0] as Rect2).end.y


## Solo los avisos dibujados bloquean el mouse; el resto del rectángulo deja pasar los clics.
func _has_point(p: Vector2) -> bool:
	for h in _hits:
		if (h[0] as Rect2).has_point(p):
			return true
	return false


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		for h in _hits:
			if (h[0] as Rect2).has_point(ev.position) and (h[1] as Dictionary).get("lugar") is Vector3:
				var hud := get_parent()
				hud.cam.look_at_point(h[1]["lugar"])
				accept_event()
				return
		accept_event()


## --- proceso/106 --- Con el HUD compacto los avisos van abajo a la derecha, encima del minimapa
## y los sucesos, y se apilan hacia arriba: el más nuevo, el más cerca del minimapa.
var hacia_arriba := false


func _draw() -> void:
	_hits.clear()
	var y := 0.0
	var x0 := (size.x - ancho()) / 2.0
	if hacia_arriba:
		x0 = size.x - ancho()
		y = size.y
	var espacio := false # solo el más nuevo con lugar dice "Espacio"; los demás, "clic"
	for a in lista:
		var col := color(a["tipo"])
		var col_t := Palette.legible(col) # --- proceso 91 --- el ícono y «Espacio» sobre el papel claro
		var alpha := clampf(float(a["t"]) / 0.4, 0.0, 1.0)
		var texto: String = a["texto"]
		var cut := texto.find("\n")
		var titulo := texto if cut < 0 else texto.substr(0, cut)
		var resto := "" if cut < 0 else texto.substr(cut + 1)
		var rh := 0.0 if resto == "" else Hud.font.get_multiline_string_size(resto, HORIZONTAL_ALIGNMENT_LEFT, ancho() - 60, Hud.ts(14)).y + 2
		var renglones := renglones_de(resto) # --- ronda 6 ---
		if not renglones.is_empty():
			rh = alto_renglones(renglones)
		var h := ALTO + rh
		if hacia_arriba: # --- proceso/106 ---
			y -= h
		var r := Rect2(x0, y, ancho(), h)
		# --- interfaz pintada --- (proceso/67, pendiente 11) el mismo marco que el HUD, con la franja
		# del tipo a la izquierda; sin texturas, el de antes.
		if not Hud.MARCO.aviso(self, r, col, alpha):
			var sb := StyleBoxFlat.new()
			sb.bg_color = Palette.fondo_hud(0.9 * alpha)
			sb.set_corner_radius_all(7)
			sb.border_color = Color(col, 0.55 * alpha)
			sb.set_border_width_all(1)
			sb.border_width_left = 5
			sb.shadow_color = Color(0, 0, 0, 0.3 * alpha)
			sb.shadow_size = 6
			draw_style_box(sb, r)
		Glyphs.draw(self, TIPOS[a["tipo"]]["icono"], Rect2(r.position + Vector2(14, 8), Vector2(22, 22)), Color(col_t, alpha))
		# Un título largo achica la letra (hasta 14) antes que cortarse ("…atacá o subí de edad", 4j).
		var ts := maxi(14, EstadoCasilla._fit(Hud.font_b, titulo, Hud.ts(17), ancho() - 140))
		draw_string(Hud.font_b, Vector2(r.position.x + 46, r.position.y + 25), titulo, HORIZONTAL_ALIGNMENT_LEFT, ancho() - 140, ts, Color(Palette.UI_TEXT, alpha))
		if not renglones.is_empty(): # --- ronda 6 ---
			var ry := r.position.y + ALTO + 2.0
			for line: String in renglones:
				var lh := Hud.font.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, ancho() - 70, RENGLON_PX).y
				var base := ry + RENGLON_PX * 0.85
				draw_circle(Vector2(r.position.x + 52, base - RENGLON_PX * 0.3), 3.0, Color(col_t, alpha))
				draw_multiline_string(Hud.font, Vector2(r.position.x + 62, base), line, HORIZONTAL_ALIGNMENT_LEFT, ancho() - 70, RENGLON_PX, -1, Color(Palette.UI_TEXT.darkened(0.08), alpha))
				ry += lh + RENGLON_SEP
		elif resto != "":
			draw_multiline_string(Hud.font, Vector2(r.position.x + 46, r.position.y + 45), resto, HORIZONTAL_ALIGNMENT_LEFT, ancho() - 60, Hud.ts(14), -1, Color(Palette.UI_DIM if Palette.claro() else Palette.UI_DIM.lightened(0.15), alpha))
		var right := ""
		if int(a["n"]) > 1:
			right = "×%d" % int(a["n"])
		if a.get("lugar") is Vector3:
			right = ("%s  " % right if right != "" else "") + ("clic" if espacio else "Espacio")
			espacio = true
		if right != "":
			draw_string(Hud.font_b, Vector2(r.position.x, r.position.y + 24), right, HORIZONTAL_ALIGNMENT_RIGHT, ancho() - 14, Hud.ts(13), Color(col_t if a.get("lugar") is Vector3 else Palette.UI_DIM, alpha))
		_hits.append([r, a])
		y += -SEP if hacia_arriba else h + SEP


# --- ronda 6 ---
## Los renglones con viñeta de un cuerpo («• uno\n• dos»), sin la viñeta; vacío si el cuerpo no
## está escrito así.
static func renglones_de(resto: String) -> Array[String]:
	var out: Array[String] = []
	if not resto.begins_with("• "):
		return out
	for line in resto.split("\n", false):
		out.append(line.trim_prefix("• "))
	return out


func alto_renglones(renglones: Array[String]) -> float:
	var h := 6.0
	for line in renglones:
		h += Hud.font.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, ancho() - 70, RENGLON_PX).y + RENGLON_SEP
	return h
# --- fin ronda 6 ---

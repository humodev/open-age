class_name BarraPoder
extends Control
## --- proceso/131 --- «¿Voy ganando?» en el hud del jugador: una barra fina bajo el reloj con tu
## ejército (tu color) contra lo que viste del rival (su color), y una flecha con la tendencia de tu
## poder total. Lee solo la instantánea (`Instantanea.poder`, modo «jugador»): nada de la niebla.
## El texto con la causa va en el globo (pasar el mouse). Opciones → Interfaz la apaga.

var hud: Hud
var _d := {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	tooltip_text = " "


func al_publicar(i: Instantanea) -> void:
	var d: Dictionary = i.poder if i != null else {}
	var ver := not d.is_empty() and str(d.get("modo", "")) == "jugador"
	if visible != ver:
		visible = ver
	if ver and d.get("tick", -1) != _d.get("tick", -2):
		_d = d
		queue_redraw()


func _get_tooltip(_at: Vector2) -> String:
	if _d.is_empty():
		return ""
	return "¿Voy ganando? (solo con lo que viste)\n%s" % str(_d.get("causa", ""))


func _draw() -> void:
	if _d.is_empty() or hud == null:
		return
	var bc: Dictionary = PoderPartida.cfg().get("barra", {})
	var alfa := float(bc.get("alfa", 0.85))
	var h := float(bc.get("alto_px", 8))
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Palette.pastilla(0.55 * alfa))
	# La flecha de la tendencia, a la izquierda.
	var t := int(_d.get("tendencia", 0))
	var cx := 9.0
	var cy := size.y * 0.5
	var col_t := Palette.UI_GOOD if t > 0 else (Palette.UI_BAD if t < 0 else Palette.UI_DIM)
	if t == 0:
		draw_rect(Rect2(cx - 4, cy - 1, 8, 2), Color(col_t, alfa))
	else:
		var s := -1.0 if t > 0 else 1.0
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 5, cy - s * 3), Vector2(cx + 5, cy - s * 3), Vector2(cx, cy + s * 4)]), Color(col_t, alfa))
	# La barra: tu ejército contra el visto.
	var br := Rect2(20, (size.y - h) * 0.5, size.x - 26, h)
	var mio := maxi(0, int(_d.get("ejercito", 0)))
	var visto := maxi(0, int(_d.get("visto", 0)))
	var c_mio := Palette.team(hud.local)
	var rival := int(_d.get("rival", -1))
	var c_riv := Palette.team(rival) if rival >= 0 else Palette.UI_DIM
	if int(_d.get("vistos_n", 0)) == 0:
		# Sin nada visto: la parte del rival es un «?» gris rayado.
		var k := 0.5 if mio > 0 else 0.0
		draw_rect(Rect2(br.position, Vector2(br.size.x * k, br.size.y)), Color(c_mio, alfa))
		var x := br.position.x + br.size.x * k
		while x < br.end.x:
			draw_rect(Rect2(x, br.position.y, minf(3.0, br.end.x - x), br.size.y), Color(Palette.UI_DIM, 0.45 * alfa))
			x += 6.0
	else:
		var k := float(mio) / float(maxi(1, mio + visto))
		draw_rect(Rect2(br.position, Vector2(br.size.x * k, br.size.y)), Color(c_mio, alfa))
		draw_rect(Rect2(br.position.x + br.size.x * k, br.position.y, br.size.x * (1.0 - k), br.size.y), Color(c_riv, alfa * (0.6 if int(_d.get("hace_s", 0)) >= int(PoderPartida.cfg().get("viejo_s", 45)) else 1.0)))
	# La marca del medio: parejo.
	draw_rect(Rect2(br.position.x + br.size.x * 0.5 - 0.5, br.position.y - 2, 1, br.size.y + 4), Color(Palette.UI_TEXT, 0.7 * alfa))

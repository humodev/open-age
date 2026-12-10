extends Control
## Capa de órdenes sobre el mundo (proceso/23, parte B):
##   - bengalas (suceso "bengala" de la simulación): un aro que late y una banderita con el
##     color de quien la tiró, unos segundos, también en el minimapa;
##   - la flecha del rumbo mientras se arrastra el clic derecho;
##   - la ayuda del modo patrullar.
## No toma clics.

const Atajos := preload("res://src/game/ui/atajos.gd")

var hud: Hud
var flares: Array[Dictionary] = [] # {x, y, player, tipo, t} en casillas y segundos (el minimapa también las lee)
# --- fluidez 4 --- bengalas con intención y la rueda de Alt + arrastrar
const FRASES := {"atacar": "¡Atacá acá!", "defender": "¡Defendé acá!", "juntarse": "¡Juntémonos acá!", "mirar": "¡Mirá acá!"}
const RUEDA := ["atacar", "defender", "juntarse", "mirar"] # arriba, derecha, abajo, izquierda
const RUEDA_ICONO := {"atacar": "atacar", "defender": "escudo", "juntarse": "form_bloque", "mirar": "explorador"}
var rueda := {} # {centro: Vector2 (pantalla), g: Vector3 (mundo)}; vacío si está cerrada
## --- proceso/101 --- el rumbo y los aros de las bengalas, como pinceladas en el suelo
var tinta: TintaSuelo


func abrir_rueda(centro: Vector2, g: Vector3) -> void:
	rueda = {"centro": centro, "g": g}


## Intención según hacia dónde se arrastró desde el centro; "" si no se alejó (bengala automática).
func intencion(m: Vector2) -> String:
	if rueda.is_empty():
		return ""
	var d: Vector2 = m - (rueda["centro"] as Vector2)
	if d.length() < float(Atajos.cfg().get("rueda_min_px", 22)):
		return ""
	if absf(d.x) > absf(d.y):
		return "defender" if d.x > 0 else "mirar"
	return "juntarse" if d.y > 0 else "atacar"


## Cierra la rueda y devuelve [lugar, intención], o [] si no estaba abierta.
func cerrar_rueda(m: Vector2) -> Array:
	if rueda.is_empty():
		return []
	var out := [rueda["g"], intencion(m)]
	rueda = {}
	return out


func _draw_rueda() -> void:
	var c: Vector2 = rueda["centro"]
	var r := float(Atajos.cfg().get("rueda_px", 70))
	var sel := intencion(hud.ctrl.mouse_pos())
	draw_circle(c, r + 26, Color(0, 0, 0, 0.45))
	draw_arc(c, r + 26, 0, TAU, 48, Color(1, 1, 1, 0.25), 1.5, true)
	var dirs := [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]
	for i in RUEDA.size():
		var k: String = RUEDA[i]
		var p: Vector2 = c + dirs[i] * r
		var on := k == sel
		draw_circle(p, 24, Color(Palette.UI_BAD if k == "atacar" else Palette.UI_ACCENT, 0.85) if on else Color(0.1, 0.1, 0.12, 0.85))
		Glyphs.draw(self, RUEDA_ICONO[k], Rect2(p - Vector2(13, 17), Vector2(26, 26)), Color.WHITE if on else Palette.UI_TEXT)
		draw_string(Hud.font_b, p + Vector2(-40, 38), k.capitalize(), HORIZONTAL_ALIGNMENT_CENTER, 80, Hud.ts(13), Color.WHITE)
	draw_circle(c, 5, Color.WHITE)
# --- fin fluidez 4 ---


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _exit_tree() -> void:
	if is_instance_valid(tinta):
		tinta.queue_free()


func _tinta() -> TintaSuelo:
	if tinta == null and hud != null and hud.ctrl != null and hud.ctrl.view != null:
		tinta = TintaSuelo.new()
		tinta.name = "TintaOrdenes"
		hud.ctrl.view.add_child(tinta)
	return tinta


func on_events(events: Array) -> void:
	for ev in events:
		if ev["t"] != "bengala":
			continue
		var pid := int(ev["player"])
		# Solo las del propio equipo: la del rival no se ve.
		if pid != hud.local and hud.sim.enemies(hud.local, pid):
			continue
		flares.append({"x": int(ev["x"]) / 1000.0, "y": int(ev["y"]) / 1000.0, "player": pid, "tipo": ev["tipo"], "t": 0.0})
		var quien := "Tu bengala" if pid == hud.local else "Bengala de %s" % Palette.team_name(pid)
		var que := String(FRASES.get(ev["tipo"], "¡Mirá acá!")).trim_prefix("¡").trim_suffix("!").to_lower() # --- fluidez 4 ---
		hud.notify("%s: %s" % [quien, que], -1.0, "ataque" if ev["tipo"] == "atacar" else "decision", WorldView.to_world(int(ev["x"]), int(ev["y"])))
		if hud.main.get("audio") != null:
			hud.main.audio.ui("clic", -6.0)


## --- proceso/98 (segunda parte) --- en cada cuadro, también con el hilo corriendo: las bengalas, la
## rueda y la flecha del rumbo no leen la simulación (la rueda y la flecha siguen al mouse).
func _process(delta: float) -> void:
	var dura := float(Atajos.cfg().get("bengala_s", 8))
	for f in flares:
		f["t"] += delta
	flares = flares.filter(func(f: Dictionary) -> bool: return f["t"] < dura)
	if tinta != null and not is_visible_in_tree():
		tinta.visible = false
	queue_redraw()


func _draw() -> void:
	var cam: RtsCamera = hud.cam
	var ti := _tinta()
	if ti != null:
		ti.empezar(cam.cam)
	var bg: Dictionary = Indicadores.sec("bengala")
	for f in flares:
		var wp := Vector3(f["x"], WorldView.height_at(f["x"], f["y"]), f["y"])
		if cam.cam.is_position_behind(wp):
			continue
		var sp := cam.cam.unproject_position(wp)
		var col := Palette.team(f["player"])
		var k: float = fmod(f["t"], 1.0)
		# --- proceso/101 --- dos aros que se abren en el suelo (antes, arcos gruesos encima de todo)
		if ti != null:
			var r0 := float(bg.get("radio_min", 0.6))
			var r1 := float(bg.get("radio_max", 2.8))
			var ba := Indicadores.alfa(float(bg.get("alfa", 0.85)))
			for kk: float in [k, fmod(k + 0.5, 1.0)]:
				ti.aro(f["x"], f["y"], lerpf(r0, r1, kk), float(bg.get("ancho", 0.07)), Color(Indicadores.tono(col.lightened(0.2), true), ba * (1.0 - kk)))
		draw_circle(sp, 4.0, Color(1, 1, 1, 0.85))
		draw_line(sp, sp + Vector2(0, -70), Color(1, 1, 1, 0.8), 2.0, true)
		Glyphs.draw(self, "bengala", Rect2(sp + Vector2(-8, -100), Vector2(56, 56)), col.lightened(0.25))
		var txt: String = FRASES.get(f["tipo"], "¡Mirá acá!") # --- fluidez 4 ---
		var tw := Hud.font_b.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(16)).x
		draw_rect(Rect2(sp + Vector2(-tw / 2 - 8, -128), Vector2(tw + 16, 24)), Color(0, 0, 0, 0.6))
		draw_string(Hud.font_b, sp + Vector2(-tw / 2, -110), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(16), Color.WHITE)
	var ctrl: Controller = hud.ctrl
	if not rueda.is_empty(): # --- fluidez 4 ---
		_draw_rueda()
	# Flecha del rumbo mientras se arrastra el clic derecho: --- proceso/101 --- en el suelo.
	if ctrl.rpressing:
		var m := ctrl.mouse_pos()
		if m.distance_to(ctrl.rpress_pos) >= float(Atajos.cfg().get("arrastre_rumbo_px", 24)):
			var rb: Dictionary = Indicadores.sec("rumbo")
			var g0 := cam.ground_at(ctrl.rpress_pos)
			var g1 := cam.ground_at(m)
			var a := Vector2(g0.x, g0.z)
			var b := Vector2(g1.x, g1.z)
			var rc := Color(Indicadores.tono(Indicadores.col("ordenes", "mover", Palette.UI_GOOD)), Indicadores.alfa(float(rb.get("alfa", 0.7))))
			if ti != null:
				ti.linea(PackedVector2Array([a, b]), float(rb.get("ancho", 0.07)), rc, 0.0, 0.0, false, 0.3)
				ti.flecha(a, b, float(rb.get("punta", 0.6)), float(rb.get("ancho", 0.07)), rc)
			draw_string(Hud.font_b, ctrl.rpress_pos + Vector2(-80, 26), "Formación: %s" % ctrl.formacion, HORIZONTAL_ALIGNMENT_CENTER, 160, Hud.ts(12), Color(1, 1, 1, float(rb.get("texto_alfa", 0.75))))
	if ctrl.mode == "patrol":
		draw_string(Hud.font_b, ctrl.mouse_pos() + Vector2(18, 30), "Patrullar hasta acá", HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13), Color.WHITE)
	if ctrl.mode == "ground": # --- esport 1a ---
		draw_string(Hud.font_b, ctrl.mouse_pos() + Vector2(18, 30), "Tirar acá", HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.ts(13), Color.WHITE)
	if ti != null:
		ti.cerrar()

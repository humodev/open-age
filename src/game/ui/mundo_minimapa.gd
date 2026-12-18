extends RefCounted
## Capas extra del minimapa: destellos donde te atacan, sitios sagrados con el color
## de quien los tiene, recursos disputados y aldeanos ociosos. Se dibuja dentro de la
## transformación del minimapa (coordenadas en casillas).

const P := 1000.0
const O := SimEntity.Order
## Destellos: uno por zona de 8×8 casillas cada 2,5 s como máximo.
const ZONA := 8
const ESPERA := 2.5
const DURA := 1.6

var sim: Sim
var local: int
var _t := 0.0
var _flashes: Array[Dictionary] = []
var _last_flash := {} # zona -> tiempo
var _disputed: Array[SimEntity] = []
var _scan := 0.0
var filtros := {} # --- fluidez 4 --- los del minimapa (recursos apaga los disputados)


func _init(s: Sim, local_player: int) -> void:
	sim = s
	local = local_player


func flash(x: int, y: int) -> void:
	var zone := Vector2i(x / int(P) / ZONA, y / int(P) / ZONA)
	if _t - float(_last_flash.get(zone, -99.0)) < ESPERA:
		return
	_last_flash[zone] = _t
	_flashes.append({"p": Vector2(x / P, y / P), "t": 0.0})


# --- proceso 72 --- peleas a la vista (data/vista_combate.json → minimapa)
var _peleas: Array[Dictionary] = []
var _last_pelea := {}


func pelea(x: int, y: int) -> void:
	var md: Dictionary = EfectosCombate.cfg().get("minimapa", {})
	var zona := maxi(1, int(md.get("zona_casillas", ZONA)))
	var zone := Vector2i(x / int(P) / zona, y / int(P) / zona)
	if _t - float(_last_pelea.get(zone, -99.0)) < float(md.get("espera_s", 3.0)):
		return
	if _t - float(_last_flash.get(Vector2i(x / int(P) / ZONA, y / int(P) / ZONA), -99.0)) < ESPERA:
		return # ya late el rojo de "te atacan" ahí
	_last_pelea[zone] = _t
	_peleas.append({"p": Vector2(x / P, y / P), "t": 0.0, "dur": float(md.get("dura_s", 1.4)), "c": EfectosCombate.col(md.get("pelea_color", "#ff9a3c"))})


func peleas_vivas() -> int:
	return _peleas.size()
# --- fin proceso 72 ---


func process(delta: float) -> void:
	_t += delta
	for f in _flashes:
		f["t"] += delta
	_flashes = _flashes.filter(func(f: Dictionary) -> bool: return f["t"] < DURA)
	for f in _peleas: # --- proceso 72 ---
		f["t"] += delta
	_peleas = _peleas.filter(func(f: Dictionary) -> bool: return f["t"] < f["dur"])
	_scan -= delta
	if _scan <= 0.0:
		_scan = 2.0
		# Recursos disputados: la riqueza que no es de casa (arcilla del centro).
		_disputed.clear()
		for e in sim.entities:
			if e.alive and e.is_resource() and e.res_kind == "riqueza" and e.res_owner != local:
				_disputed.append(e)


## Capas en coordenadas de casillas (la transformación del minimapa ya está puesta).
func draw(ci: Object, view: WorldView, px: float) -> void: # --- proceso/119 --- (CanvasItem o Minimap.Grabador)
	var pulse := 0.5 + 0.5 * sin(_t * 4.0)
	# Recursos disputados: aro dorado que late.
	for e in _disputed:
		if not filtros.get("recursos", true): # --- fluidez 4 ---
			break
		if not e.alive or (view.fog_on and not sim.fog.is_explored(local, e)):
			continue
		var c := Vector2(e.x / P, e.y / P)
		ci.draw_arc(c, 2.6 + pulse * 0.8, 0, TAU, 16, Color(Palette.WEALTH, 0.55 + 0.35 * pulse), px * 1.5, true)
	# Sitios sagrados: rombo con el color de quien lo tiene; si alguien lo está tomando, su color late.
	var cfg: Dictionary = sim.data.reglas.get("sitios", {})
	# --- proceso/124 --- lo que arde (el nivel con fuego) y se ve: una voluta gris corrida con el viento
	# y la brasa (data/vista_combate.json → batalla.minimapa)
	var bm: Dictionary = EfectosBatalla.cfg().get("minimapa", {}) if EfectosBatalla.activo() else {}
	var humo_c := EfectosCombate.col(bm.get("color", "#d6d0c4"), float(bm.get("alfa", 0.8)))
	var brasa_c := EfectosCombate.col(bm.get("brasa", "#ff7a2a"))
	var vto := EfectosBatalla.viento()
	var vdir := Vector2(vto.x, vto.z).normalized() if vto.length_squared() > 0.0 else Vector2.UP
	var htam := float(bm.get("tam", 2.0))
	for e in sim.all_buildings(): # --- proceso/119 --- (antes, todas las entidades activas)
		if not bm.is_empty() and e.alive and e.built and EstadoEdificio.nivel_de(e.hp, e.hp_max, e.built) >= 3 and view.fog_state(e) == 2:
			var hc := Vector2(e.x / P, e.y / P)
			var ondea := 0.5 + 0.5 * sin(_t * 2.2 + float(e.id % 7))
			ci.draw_circle(hc + vdir * htam * 0.9 + Vector2(0, -htam * 0.6), htam * (0.75 + 0.15 * ondea), Color(humo_c, humo_c.a * 0.55))
			ci.draw_circle(hc + vdir * htam * 0.35 + Vector2(0, -htam * 0.25), htam * 0.6, humo_c)
			ci.draw_circle(hc, htam * 0.32, Color(brasa_c, 0.6 + 0.4 * ondea))
		if not e.alive or not e.def.get("sagrado", false) or view.fog_state(e) == 0:
			continue
		var c := Vector2(e.x / P, e.y / P)
		var r := 3.2
		var dia := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)])
		ci.draw_colored_polygon(dia, Color(0, 0, 0, 0.6))
		var inner := PackedVector2Array([c + Vector2(0, -r * 0.7), c + Vector2(r * 0.7, 0), c + Vector2(0, r * 0.7), c + Vector2(-r * 0.7, 0)])
		ci.draw_colored_polygon(inner, Palette.team(e.holder) if e.holder >= 0 else Color(0.95, 0.92, 0.85))
		if e.capture > 0 and e.aux >= 0 and view.fog_state(e) == 2 and not cfg.is_empty():
			var k := clampf(float(e.capture) / float(cfg["captura_ms"]), 0.0, 1.0)
			ci.draw_arc(c, r + 1.2, -PI * 0.5, -PI * 0.5 + TAU * k, 16, Palette.team(e.aux), px * 2.0, true)
	# Aldeanos ociosos: aro claro que parpadea.
	for e in sim.all_units(): # --- proceso/119 --- (antes, todas las entidades activas)
		if e.alive and e.owner == local and e.fn == "civil" and e.inside < 0 and e.order == O.IDLE:
			ci.draw_arc(Vector2(e.x / P, e.y / P), 2.2, 0, TAU, 12, Color(Palette.UI_ACCENT, 0.4 + 0.6 * pulse), px * 1.5, true)
	# --- proceso 72 --- peleas a la vista: dos espadas cruzadas chicas que laten
	for f in _peleas:
		var k: float = f["t"] / f["dur"]
		var p: Vector2 = f["p"]
		var c: Color = f["c"]
		var r := 1.8 + k * 2.0
		ci.draw_circle(p, r + 1.2, Color(0, 0, 0, 0.35 * (1.0 - k)))
		ci.draw_line(p + Vector2(-r, -r), p + Vector2(r, r), Color(c, 1.0 - k), px * 2.0, true)
		ci.draw_line(p + Vector2(-r, r), p + Vector2(r, -r), Color(c, 1.0 - k), px * 2.0, true)
	# Destellos de ataque.
	for f in _flashes:
		var k: float = f["t"] / DURA
		var p: Vector2 = f["p"]
		ci.draw_circle(p, 2.0 + k * 7.0, Color(Palette.UI_BAD, 0.45 * (1.0 - k)))
		ci.draw_arc(p, 3.0 + k * 9.0, 0, TAU, 20, Color(Palette.UI_BAD, 1.0 - k), px * 2.0, true)

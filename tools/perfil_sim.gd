extends SceneTree
## Perfilador reproducible de la simulación (proceso/32-ronda-8/04-rendimiento.md).
## Partidas IA contra IA armadas como la partida a medida (proceso/31): 1 contra 6 y 4 contra 4,
## 40 minutos, en modo headless. Mide por tick el tiempo propio de cada sistema (sin contar lo
## que llama adentro): IA (cada `think`), caminos (find_path), grupos, movimiento, blancos
## (find_enemy), combate, recolección, find_resource, edificios, separación, tablas, niebla,
## telemetría y el resto. Da promedio, p95 y peor tick, en qué tick y qué sistema hizo cada pico,
## y hasta qué minuto alcanza ×4 (cuatro ticks por cada 100 ms: 25 ms por tick).
##
## El reloj se mide desde afuera: subclases de Sim, SimAI, SimMap, SimGroups y SimTelemetry que
## envuelven los métodos. No cambian el resultado: el hash final es el mismo que con --plano.
##
## Uso:
##   godot --headless --path . -s tools/perfil_sim.gd -- [--partida=1v6|4v4|tct7|ambas|todas] [--minutos=40]
##         [--semilla=42] [--picos=12] [--plano] [--ia-detalle] [--detalle] [--sin-cache] [--sin-reenvio]
## --ia-detalle: la IA por parte de think; --detalle: ayudantes (approach, try_move, …) por parte.
## --plano: sin envoltorios, solo el tiempo total de cada tick (para comparar con lo medido).

const CIVS := ["guaranies", "mapuches", "etiopia", "palmares", "ayutthaya", "tawantinsuyu"]
## [dificultad, equipo] por lugar. El 0 es la IA que ocupa el lugar de «vos» (experta).
const PARTIDAS := {
	"1v6": [["experta", 0], ["experta", 1], ["experta", 1], ["dificil", 1], ["dificil", 1], ["normal", 1], ["normal", 1]],
	# 7 contra todos: en IA contra IA el 1 contra 6 termina por conquista a los 12–14 minutos; este
	# mide 7 jugadores hasta el final.
	"tct7": [["experta", 0], ["experta", 1], ["experta", 2], ["dificil", 3], ["dificil", 4], ["normal", 5], ["normal", 6]],
	"4v4": [["experta", 0], ["dificil", 0], ["dificil", 0], ["normal", 0], ["experta", 1], ["dificil", 1], ["dificil", 1], ["normal", 1]],
	# --- proceso/89 --- El FFA de 8 de proceso/88 (docs/analisis/aoe4-video-ffa.md, sección 6):
	# `--aivai --civs=tawantinsuyu,mapuches,guaranies,etiopia,palmares,ayutthaya,azar,azar
	# --tamano=grande --pob=400 --dificultad=experta --terreno=llano --seed=11`. Los «azar» se
	# resuelven como en main.gd (RandomNumberGenerator con la semilla, después de civ y rival).
	"ffa8": [["experta", 0], ["experta", 1], ["experta", 2], ["experta", 3], ["experta", 4], ["experta", 5], ["experta", 6], ["experta", 7]],
}
const FFA8_CIVS := ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya", "azar", "azar"]
const SECCIONES := ["ia", "caminos", "grupos", "movimiento", "blancos", "combate", "recoleccion", "find_resource", "edificios", "separacion", "tablas", "jugadores", "niebla", "telemetria", "ordenes", "segundo", "animales", "victoria", "resto"]


## Reloj con pila: cada sección se lleva su tiempo propio (lo de adentro va a la sección de adentro).
class Prof:
	static var on := false
	static var cur := {} # sección -> µs propios en este tick
	static var _t0 := PackedInt64Array()
	static var _child := PackedInt64Array()
	static var _name: Array[String] = []
	static var ai_us := PackedInt64Array() # µs de think por jugador en este tick

	static func pila() -> String:
		return "/".join(_name)

	static func enter(n: String) -> void:
		_t0.append(Time.get_ticks_usec())
		_child.append(0)
		_name.append(n)

	static func leave() -> void:
		var i := _t0.size() - 1
		var el := Time.get_ticks_usec() - _t0[i]
		var n: String = _name[i]
		if n.begins_with("+"): # ayudante: se anota como detalle de quien lo llamó
			var j := i - 1
			while j >= 0 and _name[j].begins_with("+"):
				j -= 1
			n = (_name[j].get_slice(".", 0) if j >= 0 else "resto") + "." + n.substr(1)
		cur[n] = int(cur.get(n, 0)) + el - _child[i]
		_t0.resize(i)
		_child.resize(i)
		_name.resize(i)
		if i > 0:
			_child[i - 1] += el


class PSim extends Sim:
	func _update_unit(e: SimEntity) -> void:
		Prof.enter("movimiento"); super(e); Prof.leave()
	func _update_building(b: SimEntity) -> void:
		Prof.enter("edificios"); super(b); Prof.leave()
	func _path_for(e: SimEntity, from: Vector2i, to: Vector2i) -> Array[Vector2i]:
		var t := Time.get_ticks_usec()
		Prof.enter("caminos"); var r = super(e, from, to); Prof.leave()
		var us := Time.get_ticks_usec() - t
		if PMap.lentos_us > 0 and us > PMap.lentos_us:
			print("  camino lento (_path_for): tick %d · %.1f ms · %s j%d %s -> %s (%d casillas) · %s" % [tick, us / 1000.0, e.type, e.owner, from, to, r.size(), Prof.pila()])
		return r
	func find_enemy(e: SimEntity, radius: int, units_only: bool) -> SimEntity:
		Prof.enter("blancos"); var r = super(e, radius, units_only); Prof.leave(); return r
	func _do_attack(e: SimEntity) -> void:
		Prof.enter("combate"); super(e); Prof.leave()
	func _do_hold(e: SimEntity) -> void:
		Prof.enter("combate"); super(e); Prof.leave()
	func _aura_combat() -> void:
		Prof.enter("combate"); super(); Prof.leave()
	func _do_gather(e: SimEntity) -> void:
		Prof.enter("recoleccion"); super(e); Prof.leave()
	func _do_return(e: SimEntity) -> void:
		Prof.enter("recoleccion"); super(e); Prof.leave()
	func _do_build(e: SimEntity) -> void:
		Prof.enter("recoleccion"); super(e); Prof.leave()
	func find_resource(owner: int, kind: String, x: int, y: int, max_d: int, exclude: int = -1, worker: int = -1, only_type: String = "") -> SimEntity:
		Prof.enter("find_resource"); var r = super(owner, kind, x, y, max_d, exclude, worker, only_type); Prof.leave(); return r
	func nearest_dropoff(owner: int, kind: String, x: int, y: int) -> SimEntity:
		Prof.enter("find_resource"); var r = super(owner, kind, x, y); Prof.leave(); return r
	func _separate() -> void:
		Prof.enter("separacion"); super(); Prof.leave()
	func _rebuild_hashes() -> void:
		Prof.enter("tablas"); super(); Prof.leave()
	func _update_players() -> void:
		Prof.enter("jugadores"); super(); Prof.leave()
	func _update_fog(pid: int) -> void:
		Prof.enter("niebla"); super(pid); Prof.leave()
	func _apply(c: Dictionary) -> void:
		var n0 := PMap.n_total
		var t := Time.get_ticks_usec()
		Prof.enter("ordenes"); super(c); Prof.leave()
		var k := PMap.n_total - n0
		if k > 0: # caminos por orden: qué orden los pide (resumen al final)
			var key := "%s%s%s" % [c.get("t", ""), " suelto" if c.get("suelto", false) else "", " amove" if c.get("amove", false) else ""]
			var acc: Array = PMap.por_orden.get(key, [0, 0, 0])
			PMap.por_orden[key] = [acc[0] + 1, acc[1] + k, acc[2] + Time.get_ticks_usec() - t]
	func _aura_heal() -> void:
		Prof.enter("segundo"); super(); Prof.leave()
	func _wonders() -> void:
		Prof.enter("segundo"); super(); Prof.leave()
	func _claim_animals() -> void:
		Prof.enter("animales"); super(); Prof.leave()
	func _check_victory() -> void:
		Prof.enter("victoria"); super(); Prof.leave()


## --detalle: ayudantes de la simulación, anotados dentro de la parte que los llamó.
class PSimDet extends PSim:
	func _approach(e: SimEntity, t: SimEntity, reach: int) -> bool:
		Prof.enter("+approach"); var r = super(e, t, reach); Prof.leave(); return r
	func _follow(e: SimEntity) -> bool:
		Prof.enter("+follow"); var r = super(e); Prof.leave(); return r
	func _try_move(e: SimEntity, nx: int, ny: int) -> int:
		Prof.enter("+try_move"); var r = super(e, nx, ny); Prof.leave(); return r
	func _set_goal(e: SimEntity, gx: int, gy: int, target_id: int = -1) -> void:
		Prof.enter("+set_goal"); super(e, gx, gy, target_id); Prof.leave()
	func _site_bonus(t: SimEntity) -> int:
		Prof.enter("+site_bonus"); var r = super(t); Prof.leave(); return r
	func _aura_gather(owner: int, t: SimEntity, kind: String) -> int:
		Prof.enter("+aura_gather"); var r = super(owner, t, kind); Prof.leave(); return r
	func _valid_source(e: SimEntity, t: SimEntity) -> bool:
		Prof.enter("+valid_source"); var r = super(e, t); Prof.leave(); return r
	func _side_tile(e: SimEntity, t: SimEntity) -> Vector2i:
		Prof.enter("+side_tile"); var r = super(e, t); Prof.leave(); return r
	func _do_idle(e: SimEntity) -> void:
		Prof.enter("+do_idle"); super(e); Prof.leave()
	func _hit(a: SimEntity, t: SimEntity, alojada: bool = false) -> void:
		Prof.enter("+hit"); super(a, t, alojada); Prof.leave()
	func _kill(e: SimEntity, killer: SimEntity = null) -> void:
		Prof.enter("+kill"); super(e, killer); Prof.leave()
	func _exhaust(t: SimEntity) -> void:
		Prof.enter("+exhaust"); super(t); Prof.leave()
	func _rebusca_lejos(owner: int, x: int, y: int, kind: String, only_type: String, worker: int) -> SimEntity:
		Prof.enter("+rebusca_lejos"); var r = super(owner, x, y, kind, only_type, worker); Prof.leave(); return r
	func _spawn_from(b: SimEntity, type: String) -> void:
		Prof.enter("+spawn_from"); super(b, type); Prof.leave()
	func can_place(type: String, tx: int, ty: int, pid: int = -1) -> bool:
		Prof.enter("+can_place"); var r = super(type, tx, ty, pid); Prof.leave(); return r


class PMapDet extends PMap:
	func nearest_free(tx: int, ty: int, max_r: int = 12, pid: int = -1) -> Vector2i:
		Prof.enter("+nearest_free"); var r = super(tx, ty, max_r, pid); Prof.leave(); return r
	func has_free_neighbor(tx: int, ty: int, w: int, h: int, pid: int = -1) -> bool:
		Prof.enter("+free_neighbor"); var r = super(tx, ty, w, h, pid); Prof.leave(); return r


class PModsDet extends PMods:
	func _own_resource(pid: int, p: Dictionary) -> void:
		Prof.enter("+own_resource"); super(pid, p); Prof.leave()
	func _rents(pid: int, p: Dictionary) -> void:
		Prof.enter("+rents"); super(pid, p); Prof.leave()
	func _conversions(pid: int, p: Dictionary) -> void:
		Prof.enter("+conversions"); super(pid, p); Prof.leave()
	func _crafts_yield(pid: int) -> void:
		Prof.enter("+crafts"); super(pid); Prof.leave()
	func _herds(pid: int) -> void:
		Prof.enter("+herds"); super(pid); Prof.leave()
	func _regen() -> void:
		Prof.enter("+regen"); super(); Prof.leave()
	func _command_aura() -> void:
		Prof.enter("+command_aura"); super(); Prof.leave()
	func _wonder_tick() -> void:
		Prof.enter("+wonder_tick"); super(); Prof.leave()
	func _sacred() -> void:
		Prof.enter("+sacred"); super(); Prof.leave()


class PAI extends SimAI:
	func think() -> void:
		var t := Time.get_ticks_usec()
		Prof.enter("ia"); super(); Prof.leave()
		if Prof.ai_us.size() > player:
			Prof.ai_us[player] += Time.get_ticks_usec() - t


## --ia-detalle: el tiempo de la IA repartido por parte de `think` (secciones ia.*).
class PAIDet extends PAI:
	func _levels(p: Dictionary, army: Array[SimEntity], by_type: Dictionary, saving: bool, threatened: bool) -> Dictionary:
		Prof.enter("ia._levels"); var r = super(p, army, by_type, saving, threatened); Prof.leave(); return r
	func _smith(p: Dictionary, army: Array[SimEntity], by_type: Dictionary, saving: bool) -> Dictionary:
		Prof.enter("ia._smith"); var r = super(p, army, by_type, saving); Prof.leave(); return r
	func _research(p: Dictionary, by_type: Dictionary, saving: bool) -> void:
		Prof.enter("ia._research"); super(p, by_type, saving); Prof.leave()
	func _late_buys(p: Dictionary, army: Array[SimEntity], by_type: Dictionary, saving: bool, threatened: bool) -> Dictionary:
		Prof.enter("ia._late_buys"); var r = super(p, army, by_type, saving, threatened); Prof.leave(); return r
	func _own_buys(p: Dictionary, army: Array[SimEntity], by_type: Dictionary, saving: bool, centro: SimEntity) -> Dictionary:
		Prof.enter("ia._own_buys"); var r = super(p, army, by_type, saving, centro); Prof.leave(); return r
	func _dig_traps(p: Dictionary, vill: Array[SimEntity], centro: SimEntity, by_type: Dictionary, saving: bool) -> void:
		Prof.enter("ia._dig_traps"); super(p, vill, centro, by_type, saving); Prof.leave()
	func _alarm(p: Dictionary, vill: Array[SimEntity], army: Array[SimEntity], centro: SimEntity) -> void:
		Prof.enter("ia._alarm"); super(p, vill, army, centro); Prof.leave()
	func _surrenders(by_type: Dictionary, centro: SimEntity) -> bool:
		Prof.enter("ia._surrenders"); var r = super(by_type, centro); Prof.leave(); return r
	func _economy(p: Dictionary, vill: Array[SimEntity], centro: SimEntity, saving: bool) -> void:
		Prof.enter("ia._economy"); super(p, vill, centro, saving); Prof.leave()
	func _engine(p: Dictionary, vill: Array[SimEntity], centro: SimEntity, by_type: Dictionary, saving: bool) -> void:
		Prof.enter("ia._engine"); super(p, vill, centro, by_type, saving); Prof.leave()
	func _buildings(p: Dictionary, vill: Array[SimEntity], centro: SimEntity, by_type: Dictionary, saving: bool) -> void:
		Prof.enter("ia._buildings"); super(p, vill, centro, by_type, saving); Prof.leave()
	func _watch_rival_army() -> void:
		Prof.enter("ia._watch_rival_army"); super(); Prof.leave()
	func _production(p: Dictionary, vill: Array[SimEntity], army: Array[SimEntity], centro: SimEntity, by_type: Dictionary, saving: bool) -> void:
		Prof.enter("ia._production"); super(p, vill, army, centro, by_type, saving); Prof.leave()
	func _threat(centro: SimEntity) -> SimEntity:
		Prof.enter("ia._threat"); var r = super(centro); Prof.leave(); return r
	func _military(army: Array[SimEntity], centro: SimEntity) -> void:
		Prof.enter("ia._military"); super(army, centro); Prof.leave()
	func _attack(army: Array[SimEntity]) -> void:
		Prof.enter("ia._attack"); super(army); Prof.leave()
	func _animals(centro: SimEntity) -> void:
		Prof.enter("ia._animals"); super(centro); Prof.leave()
	func _tribute(p: Dictionary, saving: bool) -> void:
		Prof.enter("ia._tribute"); super(p, saving); Prof.leave()
	func _requests(p: Dictionary) -> void:
		Prof.enter("ia._requests"); super(p); Prof.leave()
	func _flares(army: Array[SimEntity], centro: SimEntity) -> void:
		Prof.enter("ia._flares"); super(army, centro); Prof.leave()
	func _trade(p: Dictionary, by_type: Dictionary) -> void:
		Prof.enter("ia._trade"); super(p, by_type); Prof.leave()
	func _avoid_sites(army: Array[SimEntity]) -> void:
		Prof.enter("ia._avoid_sites"); super(army); Prof.leave()
	# Proceso 45: los lugares para construir (picos de _economy y _buildings).
	func _farm_site(centro: SimEntity) -> Vector2i:
		Prof.enter("ia._farm_site"); var r = super(centro); Prof.leave(); return r
	func _site_near(type: String, c: Vector2i, margin: int, min_r: int = 1) -> Vector2i:
		Prof.enter("ia._site_near"); var r = super(type, c, margin, min_r); Prof.leave(); return r
	func _expand(p: Dictionary, vill: Array[SimEntity], centro: SimEntity, by_type: Dictionary, saving: bool, unbuilt: Dictionary) -> void:
		Prof.enter("ia._expand"); super(p, vill, centro, by_type, saving, unbuilt); Prof.leave()
	func _center_towers(p: Dictionary, vill: Array[SimEntity], by_type: Dictionary, unbuilt: Dictionary) -> void:
		Prof.enter("ia._center_towers"); super(p, vill, by_type, unbuilt); Prof.leave()
	func _road_tiles(from_b: SimEntity, to_b: SimEntity) -> Array:
		Prof.enter("ia._road_tiles"); var r = super(from_b, to_b); Prof.leave(); return r
	func _far_gatherers(vill: Array[SimEntity], kind: String) -> Array:
		Prof.enter("ia._far_gatherers"); var r = super(vill, kind); Prof.leave(); return r

	# --- proceso/89 --- las partes de _military y lo que se llama desde varias partes
	func _garrison_step(army: Array[SimEntity]) -> Array[SimEntity]:
		Prof.enter("ia._garrison_step"); var r = super(army); Prof.leave(); return r
	func _contest_sites(army: Array[SimEntity], left: int) -> Array[SimEntity]:
		Prof.enter("ia._contest_sites"); var r = super(army, left); Prof.leave(); return r
	func _hit_wonder(army: Array[SimEntity]) -> bool:
		Prof.enter("ia._hit_wonder"); var r = super(army); Prof.leave(); return r
	func _hit_hito(army: Array[SimEntity]) -> bool:
		Prof.enter("ia._hit_hito"); var r = super(army); Prof.leave(); return r
	func _defend_some(army: Array[SimEntity], threat: SimEntity, cfg: Dictionary) -> Array[SimEntity]:
		Prof.enter("ia._defend_some"); var r = super(army, threat, cfg); Prof.leave(); return r
	func _squad_step(cfg: Dictionary, desperate: bool) -> void:
		Prof.enter("ia._squad_step"); super(cfg, desperate); Prof.leave()
	func _aim_ground(army: Array[SimEntity]) -> void:
		Prof.enter("ia._aim_ground"); super(army); Prof.leave()
	func _map_spot(radius: int) -> Vector2i:
		Prof.enter("ia._map_spot"); var r = super(radius); Prof.leave(); return r
	func _counter_order(p: Dictionary) -> Array[String]:
		Prof.enter("ia._counter_order"); var r = super(p); Prof.leave(); return r
	func _regroup(army: Array[SimEntity]) -> void:
		Prof.enter("ia._regroup"); super(army); Prof.leave()
	func _wants_hito(p: Dictionary, n_vill: int, by_type: Dictionary, extra: Dictionary = {}, strict: bool = false) -> bool:
		Prof.enter("ia._wants_hito"); var r = super(p, n_vill, by_type, extra, strict); Prof.leave(); return r
	func _wants_wonder(p: Dictionary, n_vill: int, threatened: bool) -> bool:
		Prof.enter("ia._wants_wonder"); var r = super(p, n_vill, threatened); Prof.leave(); return r
	func _hito_type(p: Dictionary) -> String:
		Prof.enter("ia._hito_type"); var r = super(p); Prof.leave(); return r
	func _expansion_need(p: Dictionary, n_vill: int, saving: bool) -> Dictionary:
		Prof.enter("ia._expansion_need"); var r = super(p, n_vill, saving); Prof.leave(); return r
	func _reserve(p: Dictionary, sign: int, held: Dictionary = {}) -> Dictionary:
		Prof.enter("ia._reserve"); var r = super(p, sign, held); Prof.leave(); return r
	func _ally_threat(centro: SimEntity) -> SimEntity:
		Prof.enter("ia._ally_threat"); var r = super(centro); Prof.leave(); return r
	func _enemy_military() -> Array[SimEntity]:
		Prof.enter("ia._enemy_military"); var r = super(); Prof.leave(); return r


class PMap extends SimMap:
	static var lentos_us := 0 # --lentos=MS: anota cada find_path más lento, con quién lo pidió
	static var tick := 0
	static var n_total := 0
	static var por_clase := {} # llega/parcial/a_solido/vacio -> [llamadas, µs]
	static var por_orden := {} # tipo de orden -> [órdenes, caminos, µs]
	static var llamadas: Array = [] # [µs, jugador, desde, hasta, largo, pila] de este tick (--lentos)
	func find_path(from: Vector2i, to: Vector2i, pid: int = -1) -> Array[Vector2i]:
		var t := Time.get_ticks_usec()
		var pila := Prof.pila()
		Prof.enter("caminos"); var r = super(from, to, pid); Prof.leave()
		var us := Time.get_ticks_usec() - t
		n_total += 1
		var clase := "llega" if not r.is_empty() and r[r.size() - 1] == to else ("vacio" if r.is_empty() else ("a_solido" if is_solid(to.x, to.y, pid) else "parcial"))
		var ac: Array = por_clase.get(clase, [0, 0])
		por_clase[clase] = [ac[0] + 1, ac[1] + us]
		if lentos_us > 0:
			llamadas.append([us, pid, from, to, r.size(), pila])
		if lentos_us > 0 and us > lentos_us:
			print("  camino lento: tick %d · %.1f ms · j%d %s -> %s (%d casillas, llega: %s) · %s" % [tick, us / 1000.0, pid, from, to, r.size(), str(not r.is_empty() and r[r.size() - 1] == to), pila])
		return r
	func find_boat_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
		var t := Time.get_ticks_usec()
		Prof.enter("caminos"); var r = super(from, to); Prof.leave()
		var us := Time.get_ticks_usec() - t
		if lentos_us > 0 and us > lentos_us:
			print("  camino lento (canoa): tick %d · %.1f ms · %s -> %s (%d casillas) · %s" % [tick, us / 1000.0, from, to, r.size(), Prof.pila()])
		return r


class PGroups extends SimGroups:
	func tick() -> void:
		Prof.enter("grupos"); super(); Prof.leave()


class PMods extends SimMods:
	func tick_second() -> void:
		Prof.enter("segundo"); super(); Prof.leave()


class PTele extends SimTelemetry:
	func check_idle(sim: Sim) -> void:
		Prof.enter("telemetria"); super(sim); Prof.leave()


## Copia las variables de script de `from` en `to` (mismo estado, otra clase).
static func _copy(from: Object, to: Object) -> void:
	for p in from.get_property_list():
		if int(p["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			to.set(p["name"], from.get(p["name"]))


func _make(nombre: String, semilla: int, plano: bool, ia_det: bool, det: bool) -> Sim:
	var lug: Array = PARTIDAS[nombre]
	var opts := {"terreno": "llano", "civs": [], "equipos": [], "tiempo_limite_min": 60, "ubicacion_equipos": "juntos"}
	if nombre == "ffa8":
		# El autor (proceso/89): la meta es el tope normal (200); los 400 del video eran un modo de AoE4
		# que suma tope por rey muerto. --pob=400 repite la partida de proceso/88.
		opts = {"terreno": "llano", "civs": [], "equipos": [], "tamano": "grande"}
		var pob := int(_args().get("pob", "0"))
		if pob > 0:
			opts["pob_max"] = pob
		var civ_keys: Array = SimData.load_default().civs.keys().filter(func(k: String) -> bool: return not SimData.load_default().civs[k].civ.get("solo_ia", false))
		civ_keys.sort()
		var rng := RandomNumberGenerator.new()
		rng.seed = semilla
		rng.randi() # civ propia («azar» sin --civ)
		rng.randi() # rival
		for c: String in FFA8_CIVS:
			opts["civs"].append(civ_keys[rng.randi() % civ_keys.size()] if c == "azar" else c)
		for i in lug.size():
			opts["equipos"].append(lug[i][1])
		print("ffa8: ", opts["civs"])
	else:
		for i in lug.size():
			opts["civs"].append(CIVS[(i + semilla) % CIVS.size()])
			opts["equipos"].append(lug[i][1])
	var s: Sim = Sim.new(semilla, lug.size(), null, opts) if plano else (PSimDet.new(semilla, lug.size(), null, opts) if det else PSim.new(semilla, lug.size(), null, opts))
	if not plano:
		var m: SimMap = PMapDet.new(8, 1) if det else PMap.new(8, 1)
		_copy(s.map, m)
		s.map = m
		s.fog.map = m
		var g := PGroups.new(s)
		_copy(s.groups, g)
		s.groups = g
		var md: SimMods = PModsDet.new(s) if det else PMods.new(s)
		_copy(s.mods, md)
		s.mods = md
		var t := PTele.new()
		_copy(s.tele, t)
		s.tele = t
	if OS.get_cmdline_user_args().has("--sin-cache"): # comparar: sin la caché de caminos (proceso/32-ronda-8/07)
		s.map.path_cfg = {}
	if OS.get_cmdline_user_args().has("--sin-reenvio"): # comparar: la IA vuelve a mandar a todos
		s.data.reglas["ia_reenvio"]["tolerancia"] = -1
	s.ais = []
	for pid in lug.size():
		var ai: SimAI = SimAI.new(s, pid, lug[pid][0]) if plano else (PAIDet.new(s, pid, lug[pid][0]) if ia_det else PAI.new(s, pid, lug[pid][0]))
		if nombre == "ffa8":
			ai.set_style("normal") # como main.gd
		s.ais.append(ai)
	return s


static func _args() -> Dictionary:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return args


func _init() -> void:
	var args := _args()
	PMap.lentos_us = int(args.get("lentos", "0")) * 1000
	var cual := str(args.get("partida", "ambas"))
	var lista: Array = ["1v6", "4v4"] if cual == "ambas" else (["1v6", "tct7", "4v4"] if cual == "todas" else [cual])
	for nombre in lista:
		_run(nombre, int(args.get("semilla", "11" if nombre == "ffa8" else "42")), int(args.get("minutos", "40")), int(args.get("picos", "12")), args.has("plano"), args.has("ia-detalle"), args.has("detalle"))
	quit()


func _run(nombre: String, semilla: int, minutos: int, n_picos: int, plano: bool, ia_det: bool, det: bool) -> void:
	var s := _make(nombre, semilla, plano, ia_det, det)
	var ia_sub := {} # ia.* -> [µs total, peor µs en un tick]
	var n_ticks := minutos * 60000 / s.tick_ms
	var tpm := 60000 / s.tick_ms
	var np := s.players.size()
	var total := PackedInt32Array()
	total.resize(n_ticks)
	var NS := SECCIONES.size()
	var plano_s := PackedInt32Array() # tick * NS + sección (los arreglos empacados se copian: uno solo)
	plano_s.resize(n_ticks * NS)
	var ia_pid := PackedInt32Array() # el jugador que más pensó en el tick
	ia_pid.resize(n_ticks)
	var hecho := 0
	var args_cuentas := nombre == "ffa8"
	var cuentas: Array = []
	var t_reloj := Time.get_ticks_msec()
	for i in n_ticks:
		if s.game_over:
			break
		Prof.cur = {}
		Prof.ai_us = PackedInt64Array()
		Prof.ai_us.resize(np)
		Prof.ai_us.fill(0)
		PMap.tick = s.tick
		PMap.llamadas = []
		var t0 := Time.get_ticks_usec()
		s.step()
		var dt := Time.get_ticks_usec() - t0
		total[i] = dt
		if PMap.lentos_us > 0 and int(Prof.cur.get("caminos", 0)) > PMap.lentos_us:
			_caminos_del_tick(i)
		var suma := 0
		for k: String in Prof.cur:
			var v := int(Prof.cur[k])
			var si := SECCIONES.find(k.get_slice(".", 0))
			if si < 0:
				si = NS - 1
			if k.contains("."): # parte.detalle: va a su parte en la tabla y se detalla aparte
				var acc: Array = ia_sub.get(k, [0, 0])
				ia_sub[k] = [acc[0] + v, maxi(acc[1], v)]
			plano_s[i * NS + si] += v
			suma += v
		plano_s[i * NS + NS - 1] = maxi(0, dt - suma)
		var best := 0
		for pid in np:
			if Prof.ai_us[pid] > Prof.ai_us[best]:
				best = pid
		ia_pid[i] = best
		hecho = i + 1
		if (i + 1) % (tpm * 5) == 0:
			cuentas.append(_cuentas(s, (i + 1) / tpm))
	var reloj_s := (Time.get_ticks_msec() - t_reloj) / 1000.0
	var unidades := 0
	for e in s.entities:
		if e.alive and e.is_unit():
			unidades += 1
	print("")
	print("pob_max %d" % s.pob_max())
	print("=== %s · semilla %d · %d ticks (%.1f min de juego) en %.0f s de reloj%s ===" % [nombre, semilla, hecho, hecho / float(tpm), reloj_s, " · PLANO" if plano else ""])
	print("hash final %d · unidades vivas %d · fin: %s (ganador equipo %d)" % [s.state_hash(), unidades, s.end_reason if s.game_over else "sigue", s.winner_team])
	total.resize(hecho)
	print("TICK      promedio %6.2f ms · p95 %6.2f · peor %7.2f (tick %d, min %.1f) · >25 ms: %d · >40: %d · >100: %d" % [_avg(total), _pct(total, 95), _max(total) / 1000.0, _argmax(total), _argmax(total) / float(tpm), _over(total, 25000), _over(total, 40000), _over(total, 100000)])
	if not plano:
		var por := {}
		for k in NS:
			var a := PackedInt32Array()
			a.resize(hecho)
			for i in hecho:
				a[i] = plano_s[i * NS + k]
			por[SECCIONES[k]] = a
		print("%-14s %8s %8s %8s %8s" % ["sistema", "prom ms", "p95 ms", "peor ms", "% total"])
		var tot_sum := 0
		for v in total:
			tot_sum += v
		var orden := SECCIONES.duplicate()
		orden.sort_custom(func(a: String, b: String) -> bool: return _sum(por[a], hecho) > _sum(por[b], hecho))
		for k in orden:
			var a: PackedInt32Array = por[k]
			print("%-14s %8.2f %8.2f %8.2f %7.1f%%" % [k, _avg(a), _pct(a, 95), _max(a) / 1000.0, 100.0 * _sum(a, hecho) / maxf(1.0, tot_sum)])
		# Picos: los n peores ticks, con el sistema que más pesó.
		var idx := range(hecho)
		idx.sort_custom(func(a: int, b: int) -> bool: return total[a] > total[b])
		if not ia_sub.is_empty():
			var ks := ia_sub.keys()
			ks.sort_custom(func(a: String, b: String) -> bool: return ia_sub[a][0] > ia_sub[b][0])
			var l := "Detalle (prom ms/tick · peor ms):"
			for k: String in ks.slice(0, 30):
				l += " %s %.2f·%.1f" % [k, ia_sub[k][0] / 1000.0 / hecho, ia_sub[k][1] / 1000.0]
			print(l)
			# Proceso 45: los que hacen picos aunque pesen poco de promedio.
			ks.sort_custom(func(a: String, b: String) -> bool: return ia_sub[a][1] > ia_sub[b][1])
			l = "Detalle por peor tick (peor ms · prom ms/tick):"
			for k: String in ks.slice(0, 20):
				l += " %s %.1f·%.2f" % [k, ia_sub[k][1] / 1000.0, ia_sub[k][0] / 1000.0 / hecho]
			print(l)
		print("Picos (tick · min · total ms · sistema que más pesó · segundo):")
		for j in mini(n_picos, idx.size()):
			var i: int = idx[j]
			var parts: Array = []
			for k in SECCIONES:
				parts.append([k, plano_s[i * NS + SECCIONES.find(k)]])
			parts.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
			var n0: String = parts[0][0]
			if n0 == "ia":
				n0 = "ia (j%d)" % ia_pid[i]
			print("  %6d  %5.1f  %7.2f  %-16s %6.2f · %s %.2f" % [i, i / float(tpm), total[i] / 1000.0, n0, parts[0][1] / 1000.0, parts[1][0], parts[1][1] / 1000.0])
	# Por minuto: promedio y peor; ×4 alcanza mientras el promedio del minuto quede bajo 25 ms.
	var hasta := -1
	var linea := "por minuto (prom/peor ms):"
	for m in ceili(hecho / float(tpm)):
		var sl := total.slice(m * tpm, mini(hecho, (m + 1) * tpm))
		if hasta == m - 1 and _avg(sl) < 25.0:
			hasta = m
		if m % 5 == 4 or m == ceili(hecho / float(tpm)) - 1:
			linea += " m%d %.1f/%.0f" % [m + 1, _avg(sl), _max(sl) / 1000.0]
	print(linea)
	print("×4 alcanza (promedio del minuto < 25 ms) hasta el minuto %d de %d" % [hasta + 1, ceili(hecho / float(tpm))])
	# --- proceso/89 --- mediana, p95 y peor por minuto; sistemas en el minuto 10, 20, 30 y 40.
	var lm := "por minuto (mediana/p95/peor ms):"
	for m in ceili(hecho / float(tpm)):
		var sl := total.slice(m * tpm, mini(hecho, (m + 1) * tpm))
		lm += " m%d %.0f/%.0f/%.0f" % [m + 1, _pct(sl, 50), _pct(sl, 95), _max(sl) / 1000.0]
	print(lm)
	for c: String in cuentas:
		print(c)
	if not plano:
		for mm: int in [10, 20, 30, 40]:
			if mm * tpm > hecho:
				break
			var a0: int = (mm - 1) * tpm
			var sl := total.slice(a0, mm * tpm)
			var lw := "min %d (mediana %.1f · p95 %.1f): " % [mm, _pct(sl, 50), _pct(sl, 95)]
			var filas: Array = []
			for k in NS:
				var su := 0
				for i in range(a0, mm * tpm):
					su += plano_s[i * NS + k]
				filas.append([SECCIONES[k], su / 1000.0 / tpm])
			filas.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
			for f: Array in filas:
				if f[1] >= 0.05:
					lw += "%s %.2f · " % [f[0], f[1]]
			print(lw)
	if not plano:
		var lc := "caminos por resultado (llamadas · ms):"
		for k in PMap.por_clase:
			lc += " %s %d · %.0f;" % [k, PMap.por_clase[k][0], PMap.por_clase[k][1] / 1000.0]
		print(lc)
		var lo := "caminos por orden (órdenes · caminos · ms):"
		for k in PMap.por_orden:
			lo += " [%s] %d · %d · %.0f;" % [k, PMap.por_orden[k][0], PMap.por_orden[k][1], PMap.por_orden[k][2] / 1000.0]
		print(lo)
		print("caché de caminos: %s aciertos, %s búsquedas · destinos encerrados resueltos sin recorrer: %s" % [s.map.get("cache_hits"), s.map.get("cache_miss"), s.map.get("enclosed_hits")])
		PMap.por_clase = {}
		PMap.por_orden = {}
	s.soltar()


## --- proceso/89 --- cuántas entidades hay (unidades, edificios, recursos, población por jugador).
static func _cuentas(s: Sim, minuto: int) -> String:
	var u := 0
	var mil := 0
	var b := 0
	var r := 0
	for e in s.entities:
		if not e.alive:
			continue
		if e.is_unit():
			u += 1
			if e.is_military():
				mil += 1
		elif e.is_building():
			b += 1
		else:
			r += 1
	var pobs: Array = []
	for p in s.players:
		pobs.append("%d/%d%s" % [p["pop"], p["pop_cap"], "x" if p["defeated"] else ""])
	return "cuentas min %d: unidades %d (militares %d) · edificios %d · recursos %d · proyectiles %d · pob %s" % [minuto, u, mil, b, r, s.shells.size(), " ".join(pobs)]


## --lentos: un tick con muchos caminos; cuántos, a cuántos destinos y quién los pidió.
static func _caminos_del_tick(i: int) -> void:
	var dest := {}
	var par := {}
	var pilas := {}
	var us := 0
	for c: Array in PMap.llamadas:
		us += int(c[0])
		dest[[c[1], c[3]]] = true
		par[[c[1], c[2], c[3]]] = true
		pilas[c[5]] = int(pilas.get(c[5], 0)) + 1
	print("  tick %d con muchos caminos: %d llamadas, %.1f ms, %d destinos distintos, %d pares distintos, pilas %s, ejemplo %s" % [i, PMap.llamadas.size(), us / 1000.0, dest.size(), par.size(), pilas, PMap.llamadas[0].slice(1, 5) if not PMap.llamadas.is_empty() else []])


static func _avg(a: PackedInt32Array) -> float:
	return _sum(a, a.size()) / 1000.0 / maxi(1, a.size())


static func _sum(a: PackedInt32Array, n: int) -> int:
	var t := 0
	for i in mini(n, a.size()):
		t += a[i]
	return t


static func _pct(a: PackedInt32Array, p: int) -> float:
	if a.is_empty():
		return 0.0
	var b := a.duplicate()
	b.sort()
	return b[mini(b.size() - 1, b.size() * p / 100)] / 1000.0


static func _max(a: PackedInt32Array) -> int:
	var m := 0
	for v in a:
		m = maxi(m, v)
	return m


static func _argmax(a: PackedInt32Array) -> int:
	var m := 0
	for i in a.size():
		if a[i] > a[m]:
			m = i
	return m


static func _over(a: PackedInt32Array, us: int) -> int:
	var c := 0
	for v in a:
		if v > us:
			c += 1
	return c


func _finalize() -> void:
	Sim.soltar_todas()

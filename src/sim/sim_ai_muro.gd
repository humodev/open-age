class_name SimAIMuro
extends RefCounted
## La IA con murallas, asedio de campo y campamentos (proceso/97). Una por IA; emite comandos
## como un jugador. Números en `data/reglas.json` (ia_adarve, ia_asedio_campo, ia_campamentos,
## ia_contra_ariete).
## - Sube la distancia al adarve de los tramos cerca de la amenaza (B1).
## - Con la base rival amurallada, compra Ingeniería de asedio y arma arietes (o manteletes) junto
##   al punto de reunión antes de salir (B2).
## - Defiende sus campamentos con puesto de vigía: refugia a los aldeanos del campamento en el puesto
##   y manda unos pocos soldados; con la calma, los suelta y los soldados vuelven (docs/diseno/32, N3).
## - Contra un ariete sin tropa propia cerca, los aldeanos cercanos salen a quemarlo (N3).

const P := 1000
const O := SimEntity.Order

var ai: SimAI
var sim: Sim
var player: int
var _amenaza_tick := -100000 # última vez que vio una amenaza (el adarve baja con la calma)
var _camp := {} # id del puesto -> [ids de la tropa mandada, último tick con enemigos cerca]
var _obra_tick := -100000 # cuándo mandó a armar la última obra
var _espera_desde := -1 # desde cuándo espera el asedio de campo para salir


func _init(a: SimAI) -> void:
	ai = a
	sim = a.sim
	player = a.player


func _cfg(k: String) -> Dictionary:
	return sim.data.reglas.get(k, {})


func _activa(c: Dictionary) -> bool:
	return not c.is_empty() and bool(c.get("activa", true)) and bool(ai.level.get(String(c.get("dificultad_clave", "")), true))


# ---------------------------------------------------------------- Adarve

## Saca del ejército a quien está en el muro (o subiendo) mientras dura la amenaza, y sube a la
## distancia cercana a los tramos junto a la amenaza.
func adarve(army: Array[SimEntity], threat: SimEntity) -> Array[SimEntity]:
	var c := _cfg("ia_adarve")
	if not _activa(c):
		return army
	if threat != null:
		_amenaza_tick = sim.tick
	var calma := sim.tick - _amenaza_tick > int(c.get("baja_calma_ticks", 600))
	var room := []
	if threat != null:
		var r := int(c.get("radio", 12000))
		var incoming := {}
		for u in army:
			if u.order == O.GARRISON and u.target >= 0:
				incoming[u.target] = int(incoming.get(u.target, 0)) + 1
		for b in sim.buildings_of(player):
			if sim.muros.es_tramo(b, player):
				var d := Sim.dist(b.x, b.y, threat.x, threat.y)
				var free := sim.muros.cupo(b) - b.adarve.size() - int(incoming.get(b.id, 0))
				if d <= r and free > 0:
					room.append([d, b.id, b, free])
		room.sort_custom(func(a, b): return a[0] < b[0] or a[0] == b[0] and a[1] < b[1])
	var rest: Array[SimEntity] = []
	var ir := int(c.get("ir_radio", 16000))
	var maxn := int(c.get("max", 12))
	var sent := 0
	for u in army:
		if u.muro >= 0 or (u.order == O.GARRISON and sim.by_id.has(u.target) and (sim.by_id[u.target] as SimEntity).def.has("adarve")):
			if not calma:
				continue
			rest.append(u)
			continue
		if not room.is_empty() and sent < maxn and u.order != O.ATTACK and sim.is_ranged(u) and sim.muros.puede_subir(u):
			var best := -1
			var best_d := 1 << 60
			for i in room.size():
				var b: SimEntity = room[i][2]
				var d := Sim.dist(u.x, u.y, b.x, b.y)
				if d < best_d:
					best_d = d
					best = i
			if best >= 0 and best_d <= ir:
				var b: SimEntity = room[best][2]
				sim.push_command({"t": "target", "player": player, "ids": [u.id], "target": b.id, "suelto": true})
				room[best][3] = int(room[best][3]) - 1
				if int(room[best][3]) <= 0:
					room.remove_at(best)
				sent += 1
				continue
		rest.append(u)
	return rest


# ---------------------------------------------------------------- Asedio de campo

## ¿Algún rival tiene la base cerrada (tramos, puertas o empalizada)?
func _rival_amurallado() -> bool:
	var n := int(_cfg("ia_asedio_campo").get("muros_min", 8))
	var k := 0
	for b in sim.all_buildings():
		if b.alive and b.built and b.owner >= 0 and sim.enemies(player, b.owner) and (b.def.get("linea", false) or b.def.get("puerta", false)):
			k += 1
			if k >= n:
				return true
	return false


## Antes de salir contra una base amurallada: compra la mejora y arma el asedio en el campo.
## Devuelve true si la oleada espera (la obra está en marcha).
func asedio_campo(army: Array[SimEntity]) -> bool:
	var c := _cfg("ia_asedio_campo")
	if not _activa(c) or int(sim.players[player]["age"]) < 2 or not _rival_amurallado():
		_espera_desde = -1
		return false
	var siege := 0
	for u in army:
		siege += 1 if u.fn == "asedio" else 0
	var obras := 0
	for b in sim.buildings_of(player):
		if b.alive and b.def.get("obra_campo", false):
			obras += 1
	var want := int(c.get("asedio", 2))
	if siege >= want:
		_espera_desde = -1
		return false
	var techs: Dictionary = sim.players[player]["techs"]
	var tec := "ingenieria_asedio"
	if not techs.has(tec):
		if not (sim.players[player]["pending"] as Array).has(tec) and sim.can_afford(player, sim.tech_cost(player, tec)):
			for b in sim.buildings_of(player):
				if b.alive and b.built and b.queue.size() < 2 and sim.tech_here(sim.dp(player).tecnologias.get(tec, {}), b) and sim.research_block(player, tec) == "":
					sim.push_command({"t": "research", "player": player, "building": b.id, "tech": tec})
					break
		return false
	var obra := sim.muros.obra_de(player)
	if obra == "":
		return false
	if obras == 0 and sim.tick - _obra_tick > int(c.get("cada_ticks", 300)) and sim.can_afford(player, sim.build_cost(player, obra)):
		var eng := []
		for u in army:
			if sim.muros.ingeniero(u) and u.order != O.ATTACK:
				eng.append([Sim.dist(u.x, u.y, ai.rally.x, ai.rally.y), u.id])
		eng.sort_custom(func(a, b): return a[0] < b[0] or a[0] == b[0] and a[1] < b[1])
		var ids := []
		for e in eng:
			if ids.size() >= int(c.get("ingenieros", 4)):
				break
			ids.append(e[1])
		var t := sim.map.nearest_free(ai.rally.x / P + 2, ai.rally.y / P, 6, player)
		if not ids.is_empty() and t.x >= 0 and sim.can_place(obra, t.x, t.y, player):
			sim.push_command({"t": "armar", "player": player, "ids": ids, "tx": t.x, "ty": t.y})
			_obra_tick = sim.tick
			obras += 1
	if obras == 0:
		_espera_desde = -1
		return false
	if _espera_desde < 0:
		_espera_desde = sim.tick
	return sim.tick - _espera_desde < int(c.get("espera_ticks", 450))


# ---------------------------------------------------------------- Campamentos

## Campamentos con puesto de vigía: si hay enemigos a `radio` del puesto, los aldeanos de ese
## campamento se refugian en el puesto y va un grupito; con la calma, salen y vuelven. Devuelve el
## ejército sin la tropa que está cuidando un campamento.
func campamentos(army: Array[SimEntity], vill: Array[SimEntity]) -> Array[SimEntity]:
	var c := _cfg("ia_campamentos")
	if not _activa(c):
		return army
	var r := int(c.get("radio", 9000))
	var rr := int(c.get("refugio_radio", 6000))
	var calma := int(c.get("calma_ticks", 150))
	var busy := {}
	for b in sim.buildings_of(player):
		if not b.alive or not b.built or not b.def.get("vigia", false):
			continue
		var foes := 0
		for pid in sim.players.size():
			if not sim.enemies(player, pid):
				continue
			for e in sim.fighters_of(pid):
				if e.alive and e.inside < 0 and absi(e.x - b.x) <= r and absi(e.y - b.y) <= r:
					foes += 1
		var st: Array = _camp.get(b.id, [[], -100000])
		if foes > 0:
			if (st[0] as Array).is_empty():
				# Refugio: los aldeanos del campamento, al puesto (hasta su lugar).
				var cap := sim.garrison_cap(b) - b.garrison.size()
				var near := []
				for v in vill:
					if v.alive and v.inside < 0 and v.order != O.GARRISON and Sim.dist(v.x, v.y, b.x, b.y) <= rr:
						near.append([Sim.dist(v.x, v.y, b.x, b.y), v.id])
				near.sort_custom(func(a, bb): return a[0] < bb[0] or a[0] == bb[0] and a[1] < bb[1])
				var vids := []
				for n in near:
					if vids.size() >= cap:
						break
					vids.append(n[1])
				if not vids.is_empty():
					sim.push_command({"t": "garrison", "player": player, "ids": vids, "building": b.id})
				# Tropa: `por_enemigo_pct` de los que llegan, entre `tropa_min` y `tropa_max`.
				var need := clampi(foes * int(c.get("por_enemigo_pct", 100)) / 100, int(c.get("tropa_min", 3)), int(c.get("tropa_max", 5)))
				var cand := []
				for u in army:
					if u.order != O.ATTACK and u.muro < 0 and u.fn != "asedio" and not busy.has(u.id):
						cand.append([Sim.dist(u.x, u.y, b.x, b.y), u.id])
				cand.sort_custom(func(a, bb): return a[0] < bb[0] or a[0] == bb[0] and a[1] < bb[1])
				var ids := []
				for k in mini(need, cand.size()):
					ids.append(cand[k][1])
				if not ids.is_empty():
					sim.push_command({"t": "move", "player": player, "ids": ids, "x": b.x, "y": b.y, "amove": true})
				st = [ids, sim.tick]
			else:
				st[1] = sim.tick
			_camp[b.id] = st
		elif _camp.has(b.id) and sim.tick - int(st[1]) > calma:
			# Calma: los aldeanos salen a trabajar y la tropa vuelve al punto de reunión.
			if not b.garrison.is_empty():
				sim.push_command({"t": "ungarrison", "player": player, "building": b.id})
			var back := []
			for id in st[0]:
				var u: SimEntity = sim.by_id.get(id)
				if u != null and u.alive and u.owner == player:
					back.append(id)
			if not back.is_empty():
				sim.push_command({"t": "move", "player": player, "ids": back, "x": ai.rally.x, "y": ai.rally.y})
			_camp.erase(b.id)
			continue
		for id in st[0]:
			busy[id] = true
	for k in _camp.keys():
		var pb: SimEntity = sim.by_id.get(k)
		if pb == null or not pb.alive:
			_camp.erase(k)
	if busy.is_empty():
		return army
	var rest: Array[SimEntity] = []
	for u in army:
		if not busy.has(u.id):
			rest.append(u)
	return rest


# ---------------------------------------------------------------- Contra el ariete

## Un asedio de cuerpo a cuerpo enemigo pegándole a un edificio propio y sin tropa propia cerca:
## los aldeanos a `radio` salen a quemarlo (hasta `max`).
func contra_ariete(vill: Array[SimEntity]) -> void:
	var c := _cfg("ia_contra_ariete")
	if not _activa(c):
		return
	var r := int(c.get("radio", 10000))
	var guard := int(c.get("sin_tropa_radio", 6000))
	for pid in sim.players.size():
		if not sim.enemies(player, pid):
			continue
		for e in sim.fighters_of(pid):
			if not e.alive or e.fn != "asedio" or sim.is_ranged(e) or e.def.get("mantelete", false):
				continue
			var t: SimEntity = sim.by_id.get(e.target)
			if t == null or t.owner != player or not t.is_building():
				continue
			var mine := false
			for u in sim.fighters_of(player):
				if u.alive and u.inside < 0 and u.fn != "asedio" and absi(u.x - e.x) <= guard and absi(u.y - e.y) <= guard:
					mine = true
					break
			if mine:
				continue
			var already := 0
			var cand := []
			for v in vill:
				if not v.alive or v.inside >= 0:
					continue
				if v.order == O.ATTACK and v.target == e.id:
					already += 1
				elif Sim.dist(v.x, v.y, e.x, e.y) <= r:
					cand.append([Sim.dist(v.x, v.y, e.x, e.y), v.id])
			var need := int(c.get("max", 8)) - already
			if need <= 0:
				continue
			cand.sort_custom(func(a, b): return a[0] < b[0] or a[0] == b[0] and a[1] < b[1])
			var ids := []
			for k in mini(need, cand.size()):
				ids.append(cand[k][1])
			if not ids.is_empty():
				sim.push_command({"t": "target", "player": player, "ids": ids, "target": e.id, "suelto": true})

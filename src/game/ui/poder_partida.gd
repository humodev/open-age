class_name PoderPartida
extends RefCounted
## --- proceso/131 --- «¿Voy ganando?»: el poder comparado, con la misma cuenta con la que la IA
## decide rendirse (SimAIRendicion.poder, proceso/122): el ejército por su costo y su calidad (vida
## con mejoras, golpe con bonos y contadores contra la mezcla rival, lo que esa mezcla le pega), la
## economía (lo juntado por minuto) y la edad.
##
## Lo arma main._instantanea cada `cada_s`, con la simulación quieta, y lo deja en la instantánea
## (`Instantanea.poder`, de solo lectura): la barra del hud y la tira del observador leen eso, nunca
## la simulación viva. Solo lee la simulación: no cambia nada (el hash no se mueve).
##
## **Dos modos** (data/interfaz.json → poder):
## - «completo» (el observador, sin niebla): el poder de cada jugador contra el de sus rivales, con
##   ejército, economía y edad, y la causa en palabras.
## - «jugador» (el que juega): **no filtra nada que la niebla tape.** Del lado rival cuenta solo la
##   tropa que el jugador **vio** (memoria de lo visto, que se olvida a los `olvido_s` y se borra si
##   el jugador ve el lugar donde estaba y ya no está); la economía rival no se estima (no se ve), así
##   que la barra compara ejército contra ejército visto, y el poder total propio se muestra como
##   tendencia (sube, baja o se mantiene en `tendencia_s`). La edad rival es pública (el aviso de
##   edad), igual que en el AoE4.

var sim: Sim
var local := 0
## [tick, ingreso acumulado de cada jugador…] cada vez que se mira (para el ingreso por minuto).
var _muestras: Array = []
## [tick, poder total propio] (la tendencia del jugador).
var _propio: Array = []
## Lo visto del rival: id -> [entidad, vida al verla, tick]. Solo en el modo «jugador».
var _visto := {}
var _ultimo := -1000000
var us := 0 ## µs de la última cuenta (para medir)


func _init(s: Sim, pid: int) -> void:
	sim = s
	local = pid


static func cfg() -> Dictionary:
	return _cfg_file()


static var _cfg_cache := {}


static func _cfg_file() -> Dictionary:
	if _cfg_cache.is_empty():
		var f := FileAccess.open("res://data/interfaz.json", FileAccess.READ)
		if f != null:
			var d: Variant = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_cfg_cache = (d as Dictionary).get("poder", {})
		if _cfg_cache.is_empty():
			_cfg_cache = {"_": true}
	return _cfg_cache


## ¿Toca mirar? (cada `cada_s` de juego)
func toca() -> bool:
	var every := maxi(1, int(float(cfg().get("cada_s", 3)) * 1000.0) / maxi(1, sim.tick_ms))
	return sim.tick - _ultimo >= every or sim.tick < _ultimo


## La cuenta. `completo`: el observador (todo a la vista); si no, lo del jugador `local` con la
## niebla (`niebla`: si la partida tiene niebla). Devuelve un diccionario de solo lectura.
func medir(completo: bool, niebla: bool) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	_ultimo = sim.tick
	var c: Dictionary = (sim.data.reglas.get("ia_rendicion", {}) as Dictionary)
	var pc := cfg()
	# Ingreso acumulado de cada jugador y el de hace `ventana_s` (o el primero que haya).
	var tot: Array = []
	for q in sim.players:
		tot.append(SimAIRendicion.ingreso_total(sim, int(q["id"])))
	var win := maxi(1, int(pc.get("ventana_s", c.get("ventana_s", 60))) * 1000 / sim.tick_ms)
	var old: Array = []
	for m: Array in _muestras:
		if sim.tick - int(m[0]) >= win:
			old = m
	if old.is_empty() and not _muestras.is_empty():
		old = _muestras[0]
	var row: Array = [sim.tick]
	row.append_array(tot)
	_muestras.append(row)
	while _muestras.size() > 2 and sim.tick - int(_muestras[1][0]) >= win:
		_muestras.pop_front()
	var span := maxi(1, sim.tick - (int(old[0]) if not old.is_empty() else 0))
	var rate := func(pid: int) -> int:
		var before := int(old[1 + pid]) if not old.is_empty() else 0
		return (int(tot[pid]) - before) * (60000 / sim.tick_ms) / span
	var out: Dictionary
	if completo:
		out = _completo(c, rate)
	else:
		out = _jugador(c, rate, niebla)
	out["tick"] = sim.tick
	us = Time.get_ticks_usec() - t0
	out["us"] = us
	out.make_read_only()
	return out


func _vivos() -> Array:
	var out: Array = []
	for q in sim.players:
		if not q["defeated"]:
			out.append(int(q["id"]))
	return out


## El observador: cada jugador contra la tropa de todos sus rivales, y los equipos sumados.
func _completo(c: Dictionary, rate: Callable) -> Dictionary:
	var vivos := _vivos()
	var por: Dictionary = {}
	var grupos_de: Dictionary = {}
	for pid: int in vivos:
		grupos_de[pid] = SimAIRendicion.grupos(sim, [pid])
	for pid: int in vivos:
		var rivales: Array = []
		for q: int in vivos:
			if sim.enemies(pid, q):
				rivales.append_array(grupos_de[q])
		var p := SimAIRendicion.poder(sim, pid, grupos_de[pid], rivales, rate.call(pid), c)
		p["edad"] = int(sim.players[pid]["age"])
		p["ranged_pct"] = _distancia_pct(grupos_de[pid])
		p.make_read_only()
		por[pid] = p
	var equipos: Dictionary = {}
	for pid: int in vivos:
		var t := sim.team_of(pid)
		var e: Dictionary = equipos.get(t, {"ejercito": 0, "eco": 0, "total": 0, "edad": 0, "jugadores": []})
		for k in ["ejercito", "eco", "total"]:
			e[k] = int(e[k]) + int(por[pid][k])
		e["edad"] = maxi(int(e["edad"]), int(por[pid]["edad"]))
		(e["jugadores"] as Array).append(pid)
		equipos[t] = e
	var causa := _causa_completo(equipos, por)
	return {"modo": "completo", "jugadores": por, "equipos": equipos, "causa": causa[1], "lider": causa[0]}


## Del valor del ejército, cuánto es tropa a distancia (en %).
func _distancia_pct(grupos: Array) -> int:
	var tot := 0
	var dist := 0
	for g: Array in grupos:
		var v := int(g[1]) * int(g[3])
		tot += v
		if sim.is_ranged(g[0]):
			dist += v
	return dist * 100 / tot if tot > 0 else 0


## El jugador: su tropa (y la de sus aliados) contra la tropa rival que vio.
func _jugador(c: Dictionary, rate: Callable, niebla: bool) -> Dictionary:
	var pc := cfg()
	var mine: Array = []
	var foes: Array = []
	for pid: int in _vivos():
		if pid == local or not sim.enemies(local, pid):
			mine.append(pid)
		else:
			foes.append(pid)
	# La memoria de lo visto: se refresca con lo que está a la vista ahora.
	var olvido := int(float(pc.get("olvido_s", 90)) * 1000.0) / sim.tick_ms
	for pid: int in foes:
		for e: SimEntity in sim.owned(pid):
			if not e.alive or e.owner != pid or not e.is_military() or e.inside >= 0:
				continue
			if not niebla or sim.fog.is_visible(local, e):
				_visto[e.id] = [e, e.hp, sim.tick]
	var borrar: Array = []
	for id: int in _visto:
		var m: Array = _visto[id]
		var e: SimEntity = m[0]
		if sim.tick - int(m[2]) > olvido:
			borrar.append(id)
		elif not e.alive and (not niebla or sim.fog.state(local, e.x / 1000, e.y / 1000) == 2):
			borrar.append(id) # vio el lugar y ya no está: cayó o se fue (lo sabe porque lo ve)
		elif not foes.has(e.owner):
			borrar.append(id)
	for id: int in borrar:
		_visto.erase(id)
	# Los grupos de lo visto, como SimAIRendicion.grupos: [representante, cantidad, vida, costo].
	var idx := {}
	var vistos: Array = []
	var mas_reciente := -1
	for id: int in _visto:
		var m: Array = _visto[id]
		var e: SimEntity = m[0]
		mas_reciente = maxi(mas_reciente, int(m[2]))
		var k := "%d:%s" % [e.owner, e.type]
		if not idx.has(k):
			var cost := 0
			var cd: Dictionary = e.def.get("costo", {})
			for r in cd:
				cost += int(cd[r])
			idx[k] = vistos.size()
			vistos.append([e, 0, 0, cost])
		var g: Array = vistos[idx[k]]
		g[1] += 1
		g[2] += maxi(1, int(m[1]))
	var propios := SimAIRendicion.grupos(sim, mine)
	var p_mio := {"ejercito": 0, "eco": 0, "total": 0}
	for pid: int in mine:
		var p := SimAIRendicion.poder(sim, pid, propios, vistos, rate.call(pid), c)
		for k in p_mio:
			p_mio[k] = int(p_mio[k]) + int(p[k])
	# El ejército visto contra el propio (la eco y la edad del rival no se ven: no se cuentan).
	var p_visto := 0
	var owners := {}
	for g: Array in vistos:
		owners[(g[0] as SimEntity).owner] = true
	var rival := -1
	var rival_v := -1
	for pid: int in owners:
		var v := int(SimAIRendicion.poder(sim, pid, vistos, propios, 0, c)["ejercito"])
		p_visto += v
		if v > rival_v:
			rival_v = v
			rival = pid
	if rival < 0 and not foes.is_empty():
		rival = foes[0]
	# La tendencia del poder total propio.
	var tend_t := maxi(1, int(float(pc.get("tendencia_s", 120)) * 1000.0) / sim.tick_ms)
	var antes := -1
	for m: Array in _propio:
		if sim.tick - int(m[0]) >= tend_t:
			antes = int(m[1])
	_propio.append([sim.tick, int(p_mio["total"])])
	while _propio.size() > 2 and sim.tick - int(_propio[1][0]) >= tend_t:
		_propio.pop_front()
	var tend := 0
	if antes > 0:
		var d := (int(p_mio["total"]) - antes) * 100 / antes
		var corte := int(pc.get("tendencia_pct", 10))
		tend = 1 if d >= corte else (-1 if d <= -corte else 0)
	var hace_s := (sim.tick - mas_reciente) * sim.tick_ms / 1000 if mas_reciente >= 0 else -1
	var out := {"modo": "jugador", "ejercito": int(p_mio["ejercito"]), "eco": int(p_mio["eco"]), "total": int(p_mio["total"]),
		"visto": p_visto, "rival": rival, "vistos_n": _visto.size(), "hace_s": hace_s, "tendencia": tend,
		"distancia_visto_pct": _distancia_pct(vistos), "distancia_pct": _distancia_pct(propios)}
	out["causa"] = _causa_jugador(out)
	return out


## La causa en palabras, para el jugador (solo con lo que vio).
func _causa_jugador(d: Dictionary) -> String:
	var pc := cfg()
	var tx: Dictionary = pc.get("textos", {})
	var mio := int(d["ejercito"])
	var visto := int(d["visto"])
	var partes: Array = []
	if int(d["vistos_n"]) == 0:
		partes.append(str(tx.get("sin_ver", "No viste tropa rival hace rato: explorá.")))
	else:
		var r := mio * 100 / maxi(1, visto)
		if r >= int(pc.get("doble_pct", 200)):
			partes.append(str(tx.get("doble", "Tu ejército dobla al que viste.")))
		elif r * 100 <= int(pc.get("debajo_pct", 66)) * 100:
			if int(d["distancia_visto_pct"]) >= int(pc.get("distancia_pct", 60)):
				partes.append(str(tx.get("debajo_distancia", "Lo que viste de su ejército te gana a distancia.")))
			else:
				partes.append(str(tx.get("debajo", "Lo que viste de su ejército es más fuerte que el tuyo.")))
		elif r >= int(pc.get("arriba_pct", 133)):
			partes.append(str(tx.get("arriba", "Tu ejército es más fuerte que lo que viste.")))
		else:
			partes.append(str(tx.get("parejo", "Tu ejército y lo que viste del suyo están parejos.")))
		if int(d["hace_s"]) >= int(pc.get("viejo_s", 45)):
			partes.append(str(tx.get("viejo", "Lo viste hace %d s.")) % int(d["hace_s"]))
	match int(d["tendencia"]):
		1:
			partes.append(str(tx.get("sube", "Tu poder sube.")))
		-1:
			partes.append(str(tx.get("baja", "Tu poder baja.")))
	return " ".join(partes)


## La causa en palabras, para el observador: el que va arriba y por qué (ejército, economía, edad).
## [jugador que encabeza el equipo de arriba (-1: parejo), texto con «%s» para su nombre].
func _causa_completo(equipos: Dictionary, por: Dictionary) -> Array:
	var pc := cfg()
	var tx: Dictionary = pc.get("textos", {})
	if equipos.size() < 2:
		return [-1, ""]
	var ts: Array = equipos.keys()
	ts.sort_custom(func(a: int, b: int) -> bool: return int(equipos[a]["total"]) > int(equipos[b]["total"]))
	var a: Dictionary = equipos[ts[0]]
	var b: Dictionary = equipos[ts[1]]
	var r := int(a["total"]) * 100 / maxi(1, int(b["total"]))
	if r < int(pc.get("arriba_pct", 133)):
		return [-1, str(tx.get("obs_parejo", "Parejo."))]
	var motivos: Array = []
	if int(a["eco"]) >= int(b["eco"]) * int(pc.get("doble_pct", 200)) / 100 and int(a["eco"]) > 0:
		motivos.append(str(tx.get("obs_eco_doble", "su economía es el doble")))
	elif int(a["eco"]) * 100 >= int(b["eco"]) * int(pc.get("arriba_pct", 133)):
		motivos.append(str(tx.get("obs_eco", "junta más")))
	if int(a["ejercito"]) * 100 >= int(b["ejercito"]) * int(pc.get("arriba_pct", 133)) and int(a["ejercito"]) > 0:
		var dist := 0
		for pid: int in a["jugadores"]:
			dist = maxi(dist, int(por[pid]["ranged_pct"]))
		motivos.append(str(tx.get("obs_ejercito_distancia" if dist >= int(pc.get("distancia_pct", 60)) else "obs_ejercito", "su ejército pesa más")))
	if int(a["edad"]) > int(b["edad"]):
		motivos.append(str(tx.get("obs_edad", "va una edad adelante")))
	if motivos.is_empty():
		motivos.append(str(tx.get("obs_suma", "suma más")))
	return [int((a["jugadores"] as Array)[0]), str(tx.get("obs_arriba", "%s arriba: {m}.")).replace("{m}", ", ".join(motivos))]

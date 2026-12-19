extends SceneTree
## Torneo de estilos (proceso/35-torneo-de-expertos): estilos de jugador de data/estilos_ia.json
## jugando entre sí, en dos niveles que no se cruzan.
##   experto: los estilos del grupo «experto» entre sí (sin espejos), pueblos rotando.
##   dia:     regular contra regular y contra principiante, y cada uno contra la IA fácil y la normal.
## --- proceso/122 (C-162 c) --- Sin reloj por defecto: termina por conquista, sitios, maravilla o rendición;
## si no, al tope de seguridad (--tope, 90 minutos) gana el de más Sim.score y el final se cuenta aparte
## («tope»). --minutes=N vuelve al reloj de antes. --sin_rendicion=1: la IA no se rinde por poder.
## Al reloj (o al tope) gana el de más Sim.score (no la edad). Una línea JSON por partida («PARTIDA {...}»):
## ganador y cómo, minuto, edades y tiempos, el plan de cada estilo (lo que dice `verifica`),
## puntaje al minuto 15 (remontadas), qué decidió la partida y, en el día a día, las trabas.
##   godot --headless --path . -s tools/torneo_estilos.gd -- --nivel=experto [--minutes=45] [--tope=90] --por=24 \
##       [--parte=i/n] [--hilos=K] [--solo=rush,boom] [--max=N] [--terreno=pampa[,rio]] [--bioma=andino] [--registro=f.jsonl] [--civ=pueblo]
## --- mapas con pregunta --- (proceso/92; docs/diseno/32, N1) --terreno= juega todo en ese mapa (sin él,
## el de la semilla) y --bioma= fija la piel; la línea de cada partida dice el mapa y el bioma.
## --- proceso/96 --- con varios terrenos separados por coma, cada cruce se juega en cada uno (mismas
## semillas). --registro: el registro de cada partida (tools/diversidad.gd), una línea JSON por partida
## (tools/diversidad.py).
## En paralelo y con el resumen: tools/torneo_estilos.sh. Cada proceso juega `hilos` partidas a la
## vez (cada partida es una Sim propia; solo se protege la creación y la salida).

const CIVS := ["ayutthaya", "etiopia", "guaranies", "mapuches", "palmares", "tawantinsuyu"]
const SAMPLE := 50 # ticks entre mediciones (5 s)
const Diversidad := preload("res://tools/diversidad.gd")

var _mutex := Mutex.new()
var _next := 0
var _games: Array = []
var _minutes := 0 # --- proceso/122 --- 0: sin reloj
var _tope := 90
var _sin_rend := false
var _data: SimData
var _bioma := ""
var _reg_file: FileAccess


func _init() -> void:
	var a := {"nivel": "experto", "minutes": "0", "tope": "90", "sin_rendicion": "0", "por": "24", "parte": "0/1", "hilos": "1", "solo": "", "max": "0"}
	for x in OS.get_cmdline_user_args():
		var kv := x.trim_prefix("--").split("=")
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_minutes = int(a["minutes"])
	_tope = int(a["tope"])
	_sin_rend = str(a["sin_rendicion"]) != "0"
	_bioma = str(a.get("bioma", ""))
	_data = SimData.load_default()
	var all := _schedule(str(a["nivel"]), int(a["por"]), str(a["solo"]))
	# --- proceso/96 --- uno o varios tipos de mapa
	var terrs: Array = Array(str(a.get("terreno", "")).split(",", false))
	if not terrs.is_empty():
		var by_t := []
		for g in all:
			for tr in terrs:
				var g2: Dictionary = g.duplicate()
				g2["terreno"] = tr
				by_t.append(g2)
		all = by_t
	if str(a.get("registro", "")) != "":
		_reg_file = FileAccess.open(str(a["registro"]), FileAccess.WRITE)
	var part := int(str(a["parte"]).split("/")[0])
	var parts := int(str(a["parte"]).split("/")[1])
	# --- proceso/69 --- --con=estilo[,estilo]: solo los cruces donde juega alguno de esos estilos (medición dirigida,
	# con las mismas semillas y pueblos que en el torneo completo).
	var con := str(a.get("con", ""))
	if con != "":
		var cons: Array = con.split(",")
		all = all.filter(func(g: Dictionary) -> bool: return (g["p"] as Array).any(func(pp: Dictionary) -> bool: return cons.has(str(pp.get("estilo", "")))))
	# --- proceso/127 --- --civ=pueblo: solo las partidas donde juega ese pueblo (medición dirigida; con --por=2
	# el primer pueblo es siempre Ayutthaya o Etiopía, así que para ver a uno contra todos hace falta --por=6).
	var solo_civ := str(a.get("civ", ""))
	if solo_civ != "":
		all = all.filter(func(g: Dictionary) -> bool: return (g["civs"] as Array).has(solo_civ))
	for i in all.size():
		if i % parts == part:
			_games.append(all[i])
	# --inverso=1: del último al primero (un segundo proceso que se encuentra con el primero en el
	# medio; las repetidas se descartan al juntar por cruce y semilla).
	if a.get("inverso", "0") == "1":
		_games.reverse()
	if int(a["max"]) > 0:
		_games = _games.slice(0, int(a["max"]))
	print("TORNEO nivel=%s partidas=%d (de %d) hilos=%s" % [a["nivel"], _games.size(), all.size(), a["hilos"]])
	var t0 := Time.get_ticks_msec()
	var threads: Array[Thread] = []
	for k in maxi(1, int(a["hilos"])):
		var th := Thread.new()
		th.start(_worker)
		threads.append(th)
	for th in threads:
		th.wait_to_finish()
	print("FIN %d partidas en %d s" % [_games.size(), (Time.get_ticks_msec() - t0) / 1000])
	if _reg_file != null:
		_reg_file.close()
	quit()


## Los cruces de cada nivel. Un jugador es {"estilo": clave de data/estilos_ia.json} o
## {"ia": dificultad} (la IA de siempre, estilo equilibrado).
func _schedule(nivel: String, per: int, solo: String) -> Array:
	var out := []
	var crosses := []
	if nivel == "experto":
		var keys: Array = []
		for k in _data.estilos:
			if not k.begins_with("_") and _data.estilos[k].get("grupo", "") == "experto":
				keys.append(k)
		if solo != "":
			keys = keys.filter(func(k: String) -> bool: return solo.split(",").has(k))
		for i in keys.size():
			for j in range(i + 1, keys.size()):
				crosses.append([{"estilo": keys[i]}, {"estilo": keys[j]}])
	else:
		var r := {"estilo": "regular"}
		var pr := {"estilo": "principiante"}
		crosses = [[r, r], [r, pr], [r, {"ia": "facil"}], [r, {"ia": "normal"}], [pr, {"ia": "facil"}], [pr, {"ia": "normal"}]]
	for ci in crosses.size():
		for g in per:
			# Pueblos rotando: el primero recorre los 6 y el segundo se corre uno más cada vuelta.
			var ca: String = CIVS[g % CIVS.size()]
			var cb: String = CIVS[(g + 1 + g / CIVS.size() + ci) % CIVS.size()]
			var pa: Dictionary = crosses[ci][0]
			var pb: Dictionary = crosses[ci][1]
			if g % 2 == 1: # alterna los lados
				out.append({"cruce": ci, "p": [pb, pa], "civs": [cb, ca], "semilla": 5000 + ci * 101 + g, "nivel": nivel})
			else:
				out.append({"cruce": ci, "p": [pa, pb], "civs": [ca, cb], "semilla": 5000 + ci * 101 + g, "nivel": nivel})
	return out


func _worker() -> void:
	while true:
		_mutex.lock()
		var i := _next
		_next += 1
		_mutex.unlock()
		if i >= _games.size():
			return
		var res := _play(_games[i])
		var reg: Dictionary = res["_registro"]
		res.erase("_registro")
		var line := JSON.stringify(res)
		_mutex.lock()
		print("PARTIDA ", line)
		if _reg_file != null:
			_reg_file.store_line(JSON.stringify(reg))
			_reg_file.flush()
		_mutex.unlock()


func _name(p: Dictionary) -> String:
	return str(p["estilo"]) if p.has("estilo") else "ia_" + str(p["ia"])


func _play(g: Dictionary) -> Dictionary:
	_mutex.lock()
	var opts := {"civs": g["civs"]}
	if g.has("terreno"):
		opts["terreno"] = g["terreno"]
	if _sin_rend:
		opts["sin_rendicion"] = true
	if _bioma != "":
		opts["bioma"] = _bioma
	var s := Sim.new(int(g["semilla"]), 2, null, opts)
	_mutex.unlock()
	var ais := []
	for pid in 2:
		var p: Dictionary = g["p"][pid]
		var ai := SimAI.new(s, pid, str(p.get("ia", "normal")))
		if p.has("estilo"):
			ai.set_style(str(p["estilo"]))
		ais.append(ai)
	s.ais = ais
	var names := [_name(g["p"][0]), _name(g["p"][1])]
	var reg := Diversidad.new(s, {"fuente": "torneo_estilos", "nivel": g["nivel"], "semilla": g["semilla"], "civs": g["civs"],
		"estilos": names, "minutos": _minutes if _minutes > 0 else _tope, "reloj": _minutes > 0, "bioma": _bioma if _bioma != "" else s.terrain})
	var ver := []
	for pid in 2:
		ver.append((_data.estilos.get(names[pid], {}) as Dictionary).get("verifica", {}))
	# Medidas por jugador
	var m := []
	for pid in 2:
		m.append({"edad_min": [-1, -1, -1], "llega_min": -1, "llega_tropa_max": 0, "centros_max": 1, "centros_min_al": -1,
			"muralla_max": 0, "torres_max": 0, "aldeanos_que_mato": 0, "comerciantes_que_mato": 0, "sitios_min": 0,
			"aldeanos_15": 0, "ejercito_max": 0,
			"traba": {"sin_recursos": [0, 0], "pob_llena": [0, 0], "ociosos": [0, 0]}, "_st": {}})
	var score15 := [0, 0]
	var limit := _minutes if _minutes > 0 else _tope
	while s.tick < limit * 600 and not s.game_over:
		s.step()
		reg.paso()
		for ev in s.events:
			if ev.get("t", "") == "died" and int(ev.get("by", -1)) >= 0 and int(ev["by"]) != int(ev["owner"]) and int(ev["owner"]) >= 0:
				var ud: Dictionary = s.dp(int(ev["owner"])).unidades.get(str(ev["type"]), {})
				var by := int(ev["by"])
				if by < 2:
					if ud.get("funcion", "") == "civil":
						m[by]["aldeanos_que_mato"] += 1
					elif ud.get("funcion", "") == "comercio":
						m[by]["comerciantes_que_mato"] += 1
		if s.tick == 9000:
			score15 = [s.score(0), s.score(1)]
		if s.tick % SAMPLE == 0:
			_sample(s, m, ver)
	var winner: int = s.winner
	var how: String = s.end_reason
	if not s.game_over:
		var sc := [s.score(0), s.score(1)]
		winner = 0 if sc[0] > sc[1] else (1 if sc[1] > sc[0] else -1)
		how = "puntaje" if _minutes > 0 else "tope"
	if s.tick < 9000:
		score15 = [s.score(0), s.score(1)]
	var final_sc := [s.score(0), s.score(1)]
	var comeback: bool = winner >= 0 and score15[winner] < score15[1 - winner]
	var out := {"nivel": g["nivel"], "cruce": g["cruce"], "estilos": names, "civs": g["civs"], "semilla": g["semilla"], "terreno": s.terrain, "bioma": s.biome,
		"ganador": winner, "estilo_ganador": names[winner] if winner >= 0 else "", "civ_ganadora": g["civs"][winner] if winner >= 0 else "",
		"como": how, "min": s.tick / 600, "edades": [s.players[0]["age"], s.players[1]["age"]],
		"puntaje": final_sc, "puntaje_15": score15, "remontada": comeback, "decidio": _decided(s, winner, how),
		"hitos": [s.players[0].get("hitos_hechos", []).duplicate(), s.players[1].get("hitos_hechos", []).duplicate()]} # --- proceso/87 ---
	for pid in 2:
		var mm: Dictionary = m[pid]
		mm.erase("_st")
		mm["plan_cumplido"] = _plan_ok(ver[pid], mm)
		out["j%d" % pid] = mm
	out["_registro"] = reg.cerrar(winner, how)
	s.soltar()
	return out


## Cada SAMPLE ticks: edades, tropa en la base rival, centros, muralla, torres, sitios y trabas.
func _sample(s: Sim, m: Array, ver: Array) -> void:
	var minute := s.tick / 600
	var cap := [null, null]
	var counts := []
	for pid in 2:
		counts.append({"centros": 0, "muralla": 0, "torres": 0, "ociosos": 0, "ejercito": 0, "aldeanos": 0})
	for e in s.actives:
		if not e.alive or e.owner < 0 or e.owner > 1:
			continue
		var c: Dictionary = counts[e.owner]
		if e.is_building():
			if e.capital:
				cap[e.owner] = e
			if not e.built:
				continue
			if (e.def.get("produce", []) as Array).has("aldeano"):
				c["centros"] += 1
			if e.def.get("linea", false) and not e.def.get("transitable", false) and not e.def.get("camino", false):
				c["muralla"] += 1
			elif e.type.begins_with("torre"):
				c["torres"] += 1
		elif e.is_unit() and e.inside < 0:
			if e.fn == "civil":
				c["aldeanos"] += 1
				if e.order == SimEntity.Order.IDLE:
					c["ociosos"] += 1
			elif e.is_military():
				c["ejercito"] += 1
	for pid in 2:
		var mm: Dictionary = m[pid]
		var c: Dictionary = counts[pid]
		var p: Dictionary = s.players[pid]
		for k in 3:
			if int(p["age"]) >= k + 2 and int(mm["edad_min"][k]) < 0:
				mm["edad_min"][k] = minute
		mm["centros_max"] = maxi(int(mm["centros_max"]), int(c["centros"]))
		if int(mm["centros_min_al"]) < 0 and int(c["centros"]) >= int(ver[pid].get("centros_min", 3)):
			mm["centros_min_al"] = minute
		# Lo que ya trae el mapa (los recintos de Palmares y los fortines) no cuenta.
		if not mm["_st"].has("muralla0"):
			mm["_st"]["muralla0"] = c["muralla"]
		mm["muralla_max"] = maxi(int(mm["muralla_max"]), int(c["muralla"]) - int(mm["_st"]["muralla0"]))
		mm["torres_max"] = maxi(int(mm["torres_max"]), int(c["torres"]))
		mm["ejercito_max"] = maxi(int(mm["ejercito_max"]), int(c["ejercito"]))
		if s.tick == 9000:
			mm["aldeanos_15"] = c["aldeanos"]
		# Tropa propia en la base rival (radio de `verifica`, 25 casillas si no dice).
		var rc: SimEntity = cap[1 - pid]
		if rc != null:
			var r := int(ver[pid].get("radio", 25000))
			var n := 0
			for e in s.military():
				if e.alive and e.owner == pid and e.is_unit() and e.is_military() and Sim.dist(e.x, e.y, rc.x, rc.y) < r:
					n += 1
			mm["llega_tropa_max"] = maxi(int(mm["llega_tropa_max"]), n)
			if int(mm["llega_min"]) < 0 and n >= int(ver[pid].get("llega_tropa", 5)):
				mm["llega_min"] = minute
		var holds := 0
		for st in s.sacred_sites():
			if st.alive and st.holder == pid:
				holds += 1
		if holds > 0:
			mm["_st"]["sitios_ticks"] = int(mm["_st"].get("sitios_ticks", 0)) + SAMPLE
			mm["sitios_min"] = int(mm["_st"]["sitios_ticks"]) / 600
		# Trabas (el jugador del día a día): [veces que entra, minutos en total].
		var res: Dictionary = p["res"]
		var now := {"sin_recursos": int(res["alimento"]) < 50 and int(res["madera"]) < 50,
			"pob_llena": int(p["pop"]) >= int(p["pop_cap"]) and int(p["pop_cap"]) < 200,
			"ociosos": int(c["ociosos"]) >= 3}
		for k in now:
			var tr: Array = mm["traba"][k]
			if now[k]:
				if not mm["_st"].get(k, false):
					tr[0] += 1
				tr[1] += SAMPLE
			mm["_st"][k] = now[k]


## Lo que pide `verifica` del estilo; {} si el estilo no pide nada.
func _plan_ok(v: Dictionary, mm: Dictionary) -> Dictionary:
	var out := {}
	if v.has("llega_min_max"):
		out["rush_llega"] = int(mm["llega_min"]) >= 0 and int(mm["llega_min"]) <= int(v["llega_min_max"])
	if v.has("centros_hasta_min"):
		out["centros"] = int(mm["centros_min_al"]) >= 0 and int(mm["centros_min_al"]) <= int(v["centros_hasta_min"])
	if v.has("primer_ataque_min"):
		out["ataca_tarde"] = int(mm["llega_min"]) < 0 or int(mm["llega_min"]) >= int(v["primer_ataque_min"])
	if v.has("edad_iii_min_max"):
		out["iii_rapida"] = int(mm["edad_min"][1]) >= 0 and int(mm["edad_min"][1]) <= int(v["edad_iii_min_max"])
	if v.has("muralla_min"):
		out["amuralla"] = int(mm["muralla_max"]) >= int(v["muralla_min"])
	if v.has("torres_min"):
		out["torres"] = int(mm["torres_max"]) >= int(v["torres_min"])
	if v.has("aldeanos_muertos_min"):
		out["hostiga"] = int(mm["aldeanos_que_mato"]) >= int(v["aldeanos_muertos_min"])
	if v.has("sitios_min"):
		out["sitios"] = int(mm["sitios_min"]) >= int(v["sitios_min"])
	return out


## Qué decidió la partida: el final (conquista, sitios, maravilla, rendición) o, al reloj, la parte
## del puntaje que más separó al ganador (recursos, bajas, edificios, edad, investigaciones, maravilla).
func _decided(s: Sim, w: int, how: String) -> String:
	if how != "puntaje" and how != "tope":
		return how
	if w < 0:
		return "empate"
	var a := _parts(s, w)
	var b := _parts(s, 1 - w)
	var best := ""
	var best_d := -(1 << 30)
	for k in a:
		if int(a[k]) - int(b[k]) > best_d:
			best_d = int(a[k]) - int(b[k])
			best = k
	return how + ":" + best


func _parts(s: Sim, pid: int) -> Dictionary:
	var pc: Dictionary = s.data.reglas["puntaje"]
	var p: Dictionary = s.players[pid]
	var tot := 0
	var book: Dictionary = p["stats"].get("origen", {})
	for o in book:
		for k in book[o]:
			tot += int(book[o][k])
	var w := s.wonder_of(pid)
	return {"recursos": tot / maxi(1, int(pc["recursos_por_punto"])), "bajas": int(p["stats"]["bajas"]) * int(pc["por_baja"]),
		"edificios": int(p["stats"].get("edificios_destruidos", 0)) * int(pc["por_edificio_destruido"]),
		"edad": (int(p["age"]) - 1) * int(pc["por_edad"]), "investigaciones": (p["techs"] as Dictionary).size() * int(pc["por_investigacion"]),
		"maravilla": int(pc.get("por_maravilla", 0)) if w != null and w.built else 0}


func _finalize() -> void:
	Sim.soltar_todas()

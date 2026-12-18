extends RefCounted
## Registro por partida para medir la diversidad estratégica (proceso/96, docs/diseno/32 §3.1 N1).
## Lo usan los torneos (tools/torneo_estilos.gd, tests/torneo.gd) y cualquier herramienta que juegue
## una Sim de dos jugadores: solo LEE la simulación (no cambia el hash), con enteros.
##   const Diversidad := preload("res://tools/diversidad.gd")
##   var reg := Diversidad.new(s, {"fuente": "torneo", "civs": [...], "estilos": [...], ...})
##   while ...: s.step(); reg.paso()
##   var rec := reg.cerrar(ganador, como)   # un Dictionary, una línea JSON por partida
## Qué guarda: pueblo, estilo, terreno y bioma; tiempos de subida; hitos; ejército por clase y aldeanos
## minuto a minuto; peleas (cuándo, dónde, tamaño, quién ganó); incursiones y aldeanos muertos;
## expansiones; minutos de sitios; maravilla; cómo y cuándo terminó; cambios de líder en el puntaje
## (remontadas) y el plan de cada jugador (apertura/edad/mezcla). Umbrales en data/diversidad.json.
## Las métricas entre partidas (índice de diversidad, planes ganadores, ritmo contra el AoE4) las
## calcula tools/diversidad.py.

const MUESTRA := 50 # ticks entre muestras (5 s)

var s: Sim
var cfg: Dictionary
var rec: Dictionary
var _pel: Dictionary
var _plan: Dictionary
var _abiertas: Array = [] # racimos de muertes abiertos
var _peleas: Array = []
var _cap: Array = [null, null] # centro inicial de cada uno (para zonas y para «llega»)
var _centros_vistos: Array = [{}, {}]
var _st: Array = []
var _ing_prev: Array = [0, 0] # --- proceso/122 --- ingreso acumulado al minuto anterior


func _init(sim: Sim, meta: Dictionary) -> void:
	s = sim
	var f := FileAccess.open("res://data/diversidad.json", FileAccess.READ)
	cfg = JSON.parse_string(f.get_as_text()) if f != null else {}
	_pel = cfg.get("peleas", {})
	_plan = cfg.get("plan", {})
	rec = {"v": 1, "fuente": str(meta.get("fuente", "")), "nivel": str(meta.get("nivel", "")),
		"semilla": int(meta.get("semilla", 0)), "terreno": s.terrain, "bioma": str(s.biome) if str(s.biome) != "" else str(meta.get("bioma", s.terrain)),
		"civs": meta.get("civs", []), "estilos": meta.get("estilos", ["", ""]), "minutos_max": int(meta.get("minutos", 0)),
		"reloj": bool(meta.get("reloj", true))} # --- proceso/122 --- sin reloj, minutos_max es el tope de seguridad
	var j := []
	for pid in 2:
		j.append({"civ": str(rec["civs"][pid]) if pid < (rec["civs"] as Array).size() else "",
			"estilo": str(rec["estilos"][pid]), "edades_s": [-1, -1, -1], "hitos": [],
			"ejercito": [], "aldeanos": [], "puntaje": [], "ejercito_max": 0, "aldeanos_max": 0,
			"expansiones": [], "sitios_s": 0, "sitios_primero_s": -1,
			"maravilla": {"inicio_s": -1, "terminada_s": -1, "cae_s": -1},
			"llega_s": -1, "muralla_max": 0, "torres_max": 0, "aldeanos_que_mato": 0, "soldados_que_mato": 0,
			"incursiones": 0, "aldeanos_en_incursiones": 0, "poder": [], "poder_ejercito": [], "ingreso_min": []})
		_st.append({"muralla0": -1, "mezcla": {}, "muralla_al": -1, "torres_al": -1})
	rec["j"] = j


## Después de cada s.step().
func paso() -> void:
	var t := s.tick
	for pid in 2:
		var age := int(s.players[pid]["age"])
		var ed: Array = rec["j"][pid]["edades_s"]
		for k in 3:
			if age >= k + 2 and int(ed[k]) < 0:
				ed[k] = _seg(t)
	for ev in s.events:
		var k := str(ev.get("t", ""))
		if k == "died":
			_muerte(ev)
		elif k == "rendicion" and int(ev.get("player", -1)) in [0, 1]: # --- proceso/122 ---
			rec["rendicion"] = {"player": int(ev["player"]), "causa": str(ev.get("causa", "")), "s": _seg(t)}
		elif k == "maravilla_cae" and int(ev.get("player", -1)) in [0, 1]:
			var mv: Dictionary = rec["j"][int(ev["player"])]["maravilla"]
			if int(mv["cae_s"]) < 0:
				mv["cae_s"] = _seg(t)
	if t % MUESTRA == 0:
		_muestra(t)
		_cerrar_viejas(t, false)


func _cls(e: SimEntity) -> String:
	if e.def.get("montado", false):
		return "montado"
	if e.def.get("polvora", false):
		return "polvora"
	return e.fn


func _muerte(ev: Dictionary) -> void:
	var owner := int(ev.get("owner", -1))
	var by := int(ev.get("by", -1))
	if owner < 0 or owner > 1 or by < 0 or by > 1 or by == owner:
		return
	var x := int(ev["x"])
	var y := int(ev["y"])
	var t := s.tick
	var kind := "edif"
	var valor := 0
	if int(ev.get("cat", -1)) == SimEntity.Cat.UNIT:
		var ud: Dictionary = s.dp(owner).unidades.get(str(ev["type"]), {})
		var fn := str(ud.get("funcion", ""))
		if fn == "civil":
			kind = "civ"
			rec["j"][by]["aldeanos_que_mato"] += 1
		elif SimEntity.MILITARY_FNS.has(fn) or fn == "carga":
			kind = "mil"
			rec["j"][by]["soldados_que_mato"] += 1
		else:
			kind = "otro"
		for r in (ud.get("costo", {}) as Dictionary):
			valor += int(ud["costo"][r])
	else:
		var bd: Dictionary = s.dp(owner).edificios.get(str(ev["type"]), {})
		for r in (bd.get("costo", {}) as Dictionary):
			valor += int(bd["costo"][r])
	var rad := int(_pel.get("radio_casillas", 14)) * Sim.P
	var pausa := int(_pel.get("pausa_s", 25)) * 1000 / s.tick_ms
	var c: Dictionary = {}
	var best := -1
	for o in _abiertas:
		if t - int(o["ultimo"]) > pausa:
			continue
		var d := Sim.dist(x, y, int(o["cx"]), int(o["cy"]))
		if d < rad and (best < 0 or d < best):
			best = d
			c = o
	if c.is_empty():
		c = {"t0": t, "ultimo": t, "cx": x, "cy": y, "n": 0, "sx": 0, "sy": 0,
			"tropa": _tropa_cerca(x, y), "bajas": [{"mil": 0, "civ": 0, "edif": 0, "otro": 0, "valor": 0}, {"mil": 0, "civ": 0, "edif": 0, "otro": 0, "valor": 0}]}
		_abiertas.append(c)
	c["ultimo"] = t
	c["n"] += 1
	c["sx"] += x / 100
	c["sy"] += y / 100
	c["cx"] = int(c["sx"]) / int(c["n"]) * 100
	c["cy"] = int(c["sy"]) / int(c["n"]) * 100
	c["bajas"][owner][kind] += 1
	c["bajas"][owner]["valor"] += valor


func _tropa_cerca(x: int, y: int) -> Array:
	var r := int(_pel.get("tropa_radio_casillas", 12)) * Sim.P
	var n := [0, 0]
	for e in s.military():
		if e.alive and e.owner >= 0 and e.owner < 2 and e.is_unit() and e.inside < 0 and Sim.dist(e.x, e.y, x, y) < r:
			n[e.owner] += 1
	return n


func _cerrar_viejas(t: int, todas: bool) -> void:
	var pausa := int(_pel.get("pausa_s", 25)) * 1000 / s.tick_ms
	var quedan := []
	for o in _abiertas:
		if todas or t - int(o["ultimo"]) > pausa:
			_peleas.append(_pelea(o))
		else:
			quedan.append(o)
	_abiertas = quedan


func _pelea(o: Dictionary) -> Dictionary:
	var b: Array = o["bajas"]
	var mil := int(b[0]["mil"]) + int(b[1]["mil"])
	var civ := int(b[0]["civ"]) + int(b[1]["civ"])
	var tropa: Array = o["tropa"]
	var tipo := "escaramuza"
	if civ >= int(_pel.get("incursion_aldeanos", 3)) and civ > mil:
		tipo = "incursion"
	elif int(tropa[0]) + int(tropa[1]) >= int(_pel.get("grande_tropa", 40)) or mil >= int(_pel.get("grande_bajas", 20)):
		tipo = "pelea_grande"
	elif mil >= int(_pel.get("pelea_bajas", 6)):
		tipo = "pelea"
	var v0 := int(b[0]["valor"])
	var v1 := int(b[1]["valor"])
	var pct := int(_pel.get("ventaja_pct", 130))
	var gana := -1
	if v1 * 100 >= maxi(1, v0) * pct:
		gana = 0
	elif v0 * 100 >= maxi(1, v1) * pct:
		gana = 1
	var zona := "medio"
	var br := int(_pel.get("base_radio_casillas", 25)) * Sim.P
	for pid in 2:
		var cp: Variant = _cap[pid]
		if cp != null and Sim.dist(int(o["cx"]), int(o["cy"]), int(cp[0]), int(cp[1])) < br:
			zona = "base_j%d" % pid
	if tipo == "incursion":
		# El atacante es el que mató aldeanos (el que perdió menos aldeanos).
		var at := 0 if int(b[1]["civ"]) > int(b[0]["civ"]) else 1
		rec["j"][at]["incursiones"] += 1
		rec["j"][at]["aldeanos_en_incursiones"] += int(b[1 - at]["civ"])
	return {"t0": _seg(int(o["t0"])), "t1": _seg(int(o["ultimo"])), "x": int(o["cx"]) / Sim.P, "y": int(o["cy"]) / Sim.P,
		"zona": zona, "tipo": tipo, "tropa": tropa, "bajas": b, "gana": gana}


func _muestra(t: int) -> void:
	var cnt := []
	for pid in 2:
		cnt.append({"centros": [], "muralla": 0, "torres": 0, "aldeanos": 0, "ejercito": {}, "n_ej": 0})
	for e in s.actives:
		if not e.alive or e.owner < 0 or e.owner > 1:
			continue
		var c: Dictionary = cnt[e.owner]
		if e.is_building():
			if e.capital and _cap[e.owner] == null:
				_cap[e.owner] = [e.x, e.y]
			if not e.built:
				continue
			if (e.def.get("produce", []) as Array).has("aldeano"):
				c["centros"].append(e)
			if e.def.get("linea", false) and not e.def.get("transitable", false) and not e.def.get("camino", false):
				c["muralla"] += 1
			elif e.type.begins_with("torre"):
				c["torres"] += 1
		elif e.is_unit() and e.inside < 0:
			if e.fn == "civil":
				c["aldeanos"] += 1
			elif e.is_military():
				var k := _cls(e)
				c["ejercito"][k] = int(c["ejercito"].get(k, 0)) + 1
				c["n_ej"] += 1
	var minuto := t % (60000 / s.tick_ms) == 0
	for pid in 2:
		var j: Dictionary = rec["j"][pid]
		var c: Dictionary = cnt[pid]
		var st: Dictionary = _st[pid]
		j["ejercito_max"] = maxi(int(j["ejercito_max"]), int(c["n_ej"]))
		j["aldeanos_max"] = maxi(int(j["aldeanos_max"]), int(c["aldeanos"]))
		# Expansiones: cada centro terminado que no es el inicial ni el que trae el mapa al empezar.
		for e in c["centros"]:
			if not _centros_vistos[pid].has(e.id):
				_centros_vistos[pid][e.id] = true
				if t > MUESTRA:
					j["expansiones"].append({"s": _seg(t), "x": e.x / Sim.P, "y": e.y / Sim.P})
		if int(st["muralla0"]) < 0:
			st["muralla0"] = c["muralla"]
		j["muralla_max"] = maxi(int(j["muralla_max"]), int(c["muralla"]) - int(st["muralla0"]))
		j["torres_max"] = maxi(int(j["torres_max"]), int(c["torres"]))
		if int(st["muralla_al"]) < 0 and int(j["muralla_max"]) >= int(_plan.get("muralla_min", 6)):
			st["muralla_al"] = _seg(t)
		if int(st["torres_al"]) < 0 and int(c["torres"]) >= int(_plan.get("torres_min", 2)):
			st["torres_al"] = _seg(t)
		for k in c["ejercito"]:
			st["mezcla"][k] = int(st["mezcla"].get(k, 0)) + int(c["ejercito"][k])
		# Llega: tropa propia en la base rival.
		var rc: Variant = _cap[1 - pid]
		if rc != null and int(j["llega_s"]) < 0:
			var r := int(_pel.get("base_radio_casillas", 25)) * Sim.P
			var n := 0
			for e in s.military():
				if e.alive and e.owner == pid and e.is_unit() and Sim.dist(e.x, e.y, int(rc[0]), int(rc[1])) < r:
					n += 1
			if n >= int(_plan.get("llega_tropa", 5)):
				j["llega_s"] = _seg(t)
		var holds := 0
		for stt in s.sacred_sites():
			if stt.alive and stt.holder == pid:
				holds += 1
		if holds > 0:
			j["sitios_s"] += _seg(MUESTRA)
			if int(j["sitios_primero_s"]) < 0:
				j["sitios_primero_s"] = _seg(t)
		var w := s.wonder_of(pid)
		if w != null:
			if int(j["maravilla"]["inicio_s"]) < 0:
				j["maravilla"]["inicio_s"] = _seg(t)
			if w.built and int(j["maravilla"]["terminada_s"]) < 0:
				j["maravilla"]["terminada_s"] = _seg(t)
		if minuto:
			j["ejercito"].append(c["ejercito"].duplicate())
			j["aldeanos"].append(c["aldeanos"])
			j["puntaje"].append(s.score(pid))
	if minuto: # --- proceso/122 --- el poder de cada uno (SimAIRendicion.poder, el que mira la IA)
		var pw := _poderes()
		for pid in 2:
			var j: Dictionary = rec["j"][pid]
			j["poder"].append(int(pw[pid]["total"]))
			j["poder_ejercito"].append(int(pw[pid]["ejercito"]))
			j["ingreso_min"].append(int(pw[pid]["ingreso"]))


## --- proceso/122 --- Poder de los dos jugadores (ejército contra la tropa del otro, ingreso del último
## minuto y edad), con la misma cuenta con que la IA decide rendirse.
func _poderes() -> Array:
	var c: Dictionary = s.data.reglas.get("ia_rendicion", {})
	var g := [SimAIRendicion.grupos(s, [0]), SimAIRendicion.grupos(s, [1])]
	var out := []
	for pid in 2:
		var tot := SimAIRendicion.ingreso_total(s, pid)
		var ing := tot - int(_ing_prev[pid])
		_ing_prev[pid] = tot
		var pw := SimAIRendicion.poder(s, pid, g[pid], g[1 - pid], ing, c)
		pw["ingreso"] = ing
		out.append(pw)
	return out


## Al terminar. ganador: -1 empate; como: end_reason de la Sim o «reloj» (gana el de más puntaje).
func cerrar(ganador: int = -2, como: String = "") -> Dictionary:
	_cerrar_viejas(s.tick, true)
	if ganador == -2:
		ganador = s.winner
		var al_corte := como # --- proceso/122 --- "tope" sin reloj (si no, «reloj»)
		como = s.end_reason
		if not s.game_over:
			var a := s.score(0)
			var b := s.score(1)
			ganador = 0 if a > b else (1 if b > a else -1)
			como = al_corte if al_corte != "" else "reloj"
	rec["fin"] = {"ganador": ganador, "como": como, "s": _seg(s.tick), "edades": [int(s.players[0]["age"]), int(s.players[1]["age"])],
		"puntaje": [s.score(0), s.score(1)]}
	var pw := _poderes() # --- proceso/122 --- el poder al final («más poder gana»)
	rec["fin"]["poder"] = [int(pw[0]["total"]), int(pw[1]["total"])]
	rec["peleas"] = _peleas
	for pid in 2:
		var j: Dictionary = rec["j"][pid]
		j["hitos"] = (s.players[pid].get("hitos_hechos", []) as Array).duplicate()
		j["plan"] = _plan_de(pid)
		# --- proceso/103 --- oleadas que no salieron por la defensa rival y las que se retiraron
		if pid < s.ais.size() and s.ais[pid] != null:
			j["oleadas_frenadas"] = int(s.ais[pid].frenadas)
			j["retiradas"] = int(s.ais[pid].retiradas)
	rec["lider"] = _lider(ganador)
	return rec


func _plan_de(pid: int) -> Dictionary:
	var j: Dictionary = rec["j"][pid]
	var st: Dictionary = _st[pid]
	var ap := "estandar"
	var exp: Array = j["expansiones"]
	var ed: Array = j["edades_s"]
	if int(j["llega_s"]) >= 0 and int(j["llega_s"]) <= int(_plan.get("rush_hasta_s", 480)):
		ap = "rush"
	elif not exp.is_empty() and int(exp[0]["s"]) <= int(_plan.get("boom_hasta_s", 540)):
		ap = "boom"
	elif int(ed[1]) >= 0 and int(ed[1]) <= int(_plan.get("castillo_hasta_s", 780)):
		ap = "castillo"
	else:
		var th := int(_plan.get("tortuga_hasta_s", 900))
		if (int(st["muralla_al"]) >= 0 and int(st["muralla_al"]) <= th) or (int(st["torres_al"]) >= 0 and int(st["torres_al"]) <= th):
			ap = "tortuga"
	var corte := int(_plan.get("edad_corte_min", 20)) * 60
	var edad := 1
	for k in 3:
		if int(ed[k]) >= 0 and int(ed[k]) <= corte:
			edad = k + 2
	var mz: Dictionary = st["mezcla"]
	var tot := 0
	var ks: Array = mz.keys()
	for k in ks:
		tot += int(mz[k])
	ks.sort_custom(func(a, b): return int(mz[a]) > int(mz[b]) or (int(mz[a]) == int(mz[b]) and str(a) < str(b)))
	var mezcla := "sin_ejercito"
	if tot > 0:
		if int(mz[ks[0]]) * 100 >= tot * int(_plan.get("mezcla_dominante_pct", 55)) or ks.size() == 1:
			mezcla = str(ks[0])
		else:
			mezcla = "%s+%s" % [ks[0], ks[1]] if str(ks[0]) < str(ks[1]) else "%s+%s" % [ks[1], ks[0]]
	var roman: String = ["I", "II", "III", "IV"][edad - 1]
	var pct := {}
	for k in ks:
		pct[k] = int(mz[k]) * 100 / maxi(1, tot)
	return {"apertura": ap, "edad": roman, "mezcla": mezcla, "mezcla_pct": pct, "clave": "%s/%s/%s" % [ap, roman, mezcla]}


## Cambios de líder en el puntaje minuto a minuto y remontada (el que iba atrás al minuto 15 ganó).
func _lider(ganador: int) -> Dictionary:
	var a: Array = rec["j"][0]["puntaje"]
	var b: Array = rec["j"][1]["puntaje"]
	var cambios := 0
	var prev := -1
	var l15 := -1
	for i in mini(a.size(), b.size()):
		var l := -1
		if int(a[i]) > int(b[i]):
			l = 0
		elif int(b[i]) > int(a[i]):
			l = 1
		if l >= 0:
			if prev >= 0 and l != prev:
				cambios += 1
			prev = l
		if i == 14: # la muestra del minuto 15
			l15 = l
	return {"cambios": cambios, "lider_15": l15, "remontada": ganador >= 0 and l15 >= 0 and l15 != ganador}


func _seg(ticks: int) -> int:
	return ticks * s.tick_ms / 1000

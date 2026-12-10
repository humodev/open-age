class_name ObsResumen
extends RefCounted
## --- modo observador (proceso/94) --- Foto de la partida para el observador, armada cada
## «resumen_ticks» ticks con UNA pasada por las entidades (no en cada cuadro): por jugador,
## recursos e ingreso, aldeanos por recurso y ociosos, militares y valor del ejército, el hito en
## obra, las colas de producción, el contador de su mecánica propia; y el ejército por celda para
## el minimapa. Solo lee la simulación (y el ingreso de PanelDatos, que ya muestrea la interfaz).

const O := SimEntity.Order

var sim: Sim
var reg: ObsRegistro
var datos # PanelDatos de la interfaz (ingreso por minuto), o null
var tick := -1
var jug: Array = [] ## por jugador (ver _vacio)
var celdas := {} ## Vector2i -> PackedInt32Array (valor del ejército por jugador)
var us_ultimo := 0 ## µs de la última pasada (para medir)
var us_total := 0
var pasadas := 0
var _mec_cfg := {}


func _init(s: Sim, r: ObsRegistro, d) -> void:
	sim = s
	reg = r
	datos = d
	_mec_cfg = ObsRegistro.cfg().get("mecanicas", {})


func _vacio(pid: int) -> Dictionary:
	return {"id": pid, "vill": 0, "vill_res": {"alimento": 0, "madera": 0, "piedra": 0, "riqueza": 0}, "ociosos": 0,
		"mil": 0, "ejercito": 0, "obra_hito": {}, "cola": [], "mec": [], "_cont": {}, "centros_quietos": 0}


## ¿Toca rehacer la foto? (cada resumen_ticks)
func vieja() -> bool:
	return tick < 0 or sim.tick - tick >= int(ObsRegistro.cfg().get("resumen_ticks", 5)) or sim.tick < tick


func actualizar() -> void:
	var t0 := Time.get_ticks_usec()
	var dt_ms := 0 if tick < 0 or sim.tick < tick else (sim.tick - tick) * sim.tick_ms
	tick = sim.tick
	var n := sim.players.size()
	var out: Array = []
	for pid in n:
		out.append(_vacio(pid))
	celdas.clear()
	var celda := int((ObsRegistro.cfg().get("minimapa", {}) as Dictionary).get("celda", 8))
	var obras: Array = [] # edificios propios en obra que importan (hitos, maravilla, corte)
	for e in sim.actives:
		if not e.alive or e.owner < 0 or e.owner >= n:
			continue
		var j: Dictionary = out[e.owner]
		var cont: Dictionary = j["_cont"]
		cont[e.type] = int(cont.get(e.type, 0)) + 1
		if e.is_unit():
			if e.fn == "civil":
				j["vill"] += 1
				if e.inside < 0:
					if e.order == O.GATHER or e.order == O.RETURN:
						var k: String = e.gather_kind if e.gather_kind != "" else e.carry_res
						if (j["vill_res"] as Dictionary).has(k):
							j["vill_res"][k] += 1
					elif e.order == O.IDLE:
						j["ociosos"] += 1
			elif e.is_military():
				j["mil"] += 1
				var v := reg.valor(sim, e.owner, e.type)
				j["ejercito"] += v
				var key := Vector2i(e.x / 1000 / celda, e.y / 1000 / celda)
				var arr: PackedInt32Array = celdas.get(key, PackedInt32Array())
				if arr.is_empty():
					arr.resize(n)
				arr[e.owner] += v
				celdas[key] = arr
		elif e.is_building():
			if not e.built:
				if e.def.get("hito", false) or e.def.get("maravilla", false) or e.def.has("funda_corte"):
					obras.append(e)
				continue
			if e.heads > 0:
				cont["_cabezas_" + e.type] = int(cont.get("_cabezas_" + e.type, 0)) + e.heads
			if not e.queue.is_empty():
				var item: String = e.queue[0]
				var qt := maxi(1, sim.dp(e.owner).queue_time(item))
				(j["cola"] as Array).append({"item": item, "icono": _icono(item, e.owner), "pct": clampf(float(e.queue_progress) / qt, 0.0, 1.0),
					"resta_s": maxi(0, qt - e.queue_progress) / 1000, "n": e.queue.size(), "tec": item.begins_with("@"), "x": e.x, "y": e.y, "orden": 1 if item.begins_with("@") else 2})
			elif e.type == "centro" or e.capital:
				j["centros_quietos"] += 1
	for b: SimEntity in obras:
		var j: Dictionary = out[b.owner]
		var pct := clampf(float(b.progress) / maxi(1, b.build_time), 0.0, 1.0)
		var left := CuentaGrande.works_left_s(sim, b)
		var o := {"item": b.type, "icono": Glyphs.resolve(b.def, b.type), "pct": pct, "resta_s": left, "n": 1, "tec": false, "obra": true, "x": b.x, "y": b.y, "orden": 0,
			"edad": int(sim.players[b.owner]["age"]) + 1 if b.def.get("hito", false) else 0, "nombre": str(b.def.get("nombre", b.type))}
		(j["cola"] as Array).append(o)
		if b.def.get("hito", false) and (j["obra_hito"].is_empty() or pct > float(j["obra_hito"]["pct"])):
			j["obra_hito"] = o
	for pid in n:
		var j: Dictionary = out[pid]
		var p: Dictionary = sim.players[pid]
		(j["cola"] as Array).sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["orden"]) < int(b["orden"]) or (int(a["orden"]) == int(b["orden"]) and float(a["pct"]) > float(b["pct"])))
		j["civ"] = str(p["civ"])
		j["age"] = int(p["age"])
		j["pop"] = int(p["pop"])
		j["pop_cap"] = int(p["pop_cap"])
		j["defeated"] = bool(p["defeated"])
		j["res"] = (p["res"] as Dictionary).duplicate()
		j["techs"] = (p["techs"] as Dictionary).size()
		j["bajas"] = int(p["stats"].get("bajas", 0))
		j["muertes"] = int(p["stats"].get("muertes", 0))
		j["puntaje"] = sim.score(pid)
		j["sitios_ms"] = int(p.get("sitios_ms", 0))
		var rate := {}
		var tot := 0
		var junt := 0
		for k in Sim.RES_KINDS:
			var r: int = datos.rate(pid, k) if datos != null else 0
			rate[k] = r
			tot += maxi(0, r)
		j["rate"] = rate
		j["rate_total"] = tot
		var book: Dictionary = p["stats"].get("origen", {})
		for o in book:
			for k in book[o]:
				junt += int(book[o][k])
		j["recolectado"] = junt
		var com := 0
		for k in (book.get("comercio", {}) as Dictionary):
			com += int(book["comercio"][k])
		j["comercio"] = com
		j["mec"] = _mecanicas(pid, j)
		if dt_ms > 0:
			reg.sumar_ocio(pid, int(j["ociosos"]) * dt_ms)
		j.erase("_cont")
	var sitios := 0
	for e in sim.actives:
		if e.alive and e.def.get("sagrado", false):
			sitios += 1
			if e.holder >= 0 and e.holder < n:
				out[e.holder]["sitios"] = int(out[e.holder].get("sitios", 0)) + 1
	for j: Dictionary in out:
		j["sitios_total"] = sitios
	jug = out
	us_ultimo = Time.get_ticks_usec() - t0
	us_total += us_ultimo
	pasadas += 1


func _icono(item: String, owner: int) -> String:
	if item.begins_with("@"):
		var t: Dictionary = sim.dp(owner).tecnologias.get(item.substr(1), {})
		return Iconos.de_tecnologia(item.substr(1), t) if not t.is_empty() else "escuela"
	var d: Dictionary = sim.dp(owner).unidades.get(item, {})
	return Glyphs.resolve(d, item)


## El contador de la mecánica propia: [[nombre, texto, icono, avance 0..1 o -1], …].
func _mecanicas(pid: int, j: Dictionary) -> Array:
	var out: Array = []
	var p: Dictionary = sim.players[pid]
	var cont: Dictionary = j["_cont"]
	for m: Dictionary in _mec_cfg.get(str(p["civ"]), []):
		var txt := ""
		var k := -1.0
		match str(m.get("tipo", "")):
			"recurso":
				var c := str(m.get("clave", ""))
				var v := int(p["res"].get(c, 0))
				var cap := int(p.get("tope_" + c, 0))
				txt = "%d/%d" % [v, cap] if cap > 0 else str(v)
				k = float(v) / cap if cap > 0 else -1.0
			"unidades", "edificios":
				var s := 0
				for t in m.get("tipos", []):
					s += int(cont.get(str(t), 0))
				txt = str(s)
			"cabezas":
				var s := 0
				for t in m.get("tipos", []):
					s += int(cont.get("_cabezas_" + str(t), 0))
				txt = str(s)
			"obra":
				txt = "—"
				for o: Dictionary in j["cola"]:
					if o.get("obra", false) and (m.get("tipos", []) as Array).has(o["item"]):
						txt = "%d %%" % int(float(o["pct"]) * 100.0)
						k = float(o["pct"])
			"registro":
				txt = str(int(reg.st[pid].get(str(m.get("clave", "")), 0)))
			"via":
				txt = "—"
				var vias: Dictionary = m.get("vias", {})
				for t in vias:
					if int(cont.get(str(t), 0)) > 0:
						txt = str(vias[t])
		out.append([str(m.get("nombre", "")), txt, str(m.get("icono", "info")), k])
	return out

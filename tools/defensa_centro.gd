extends SceneTree
## Defensa del centro (proceso/86): una incursión de tropa ligera contra el centro (o su equivalente:
## el lof, la cerca real, la kätäma) de cada pueblo, sin IA.
##   godot --headless --path . -s tools/defensa_centro.gd -- [--n=8] [--tipo=hondero] [--rival=palmares] [--seg=90] [--civ=x]
## A · Torre: los incursores llegan al pie del centro, con 0, 5, 10 y 15 aldeanos adentro (hasta lo
##     que entre). Cuenta incursores muertos, segundos hasta el último y la vida que le sacan.
## B · Campana: 20 aldeanos trabajan del lado por donde llega la incursión, a 4–9 casillas; cuando
##     el primer incursor entra a `reglas.ia_campana.radio`, suena la campana (como el jugador que
##     aprieta B). Cuenta aldeanos perdidos e incursores muertos; y lo mismo sin campana.
## El incursor insiste como un jugador: cada 5 s va al aldeano de afuera más cercano y, si no queda
## ninguno, al pie del centro.

const CIVS := ["ayutthaya", "etiopia", "guaranies", "mapuches", "palmares", "tawantinsuyu"]


func _home(s: Sim, pid: int) -> SimEntity:
	for e in s.actives:
		if e.alive and e.owner == pid and e.capital:
			return e
	return null


func _arg(name: String, def: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name):
			return a.split("=")[1]
		if a == "--" + name:
			return "1"
	return def


var _datos: SimData = null


## Partida limpia: el centro de 0 y nada más de gente de 0 ni de 1. Con --sin_antorcha, las reglas
## de antes de la antorcha (proceso/97, C-135) para comparar.
func _setup(civ: String, rival: String) -> Sim:
	if _datos == null:
		_datos = SimData.load_default()
		if _arg("sin_antorcha", "") != "":
			_datos.reglas.erase("antorcha")
	var s := Sim.new(4242, 2, _datos, {"civs": [civ, rival if rival != civ else "tawantinsuyu"], "terreno": "llano"})
	for e in s.entities.duplicate():
		if e.alive and e.owner >= 0 and e.is_unit():
			s._kill(e)
	s.step()
	return s


func _at(home: SimEntity, d: Vector2i, tiles: int) -> Vector2i:
	return Vector2i(home.x / Sim.P + d.x * tiles / 1000, home.y / Sim.P + d.y * tiles / 1000)


## Punto al pie del centro del lado `d`.
func _gate(home: SimEntity, d: Vector2i) -> Vector2i:
	var t := _at(home, d, home.w / 2 + 2)
	return Vector2i(t.x * Sim.P + Sim.P / 2, t.y * Sim.P + Sim.P / 2)


## Un lado por donde se llega caminando desde 13 casillas (el bosque rodea las bases).
func _side(s: Sim, home: SimEntity) -> Vector2i:
	for d in SimGroups.DIRS:
		var t := _at(home, d, 13)
		if t.x < 1 or t.y < 1 or t.x >= s.map.n - 1 or t.y >= s.map.n - 1 or s.map.is_solid(t.x, t.y, 1):
			continue
		var probe := s.spawn_unit("explorador", 1, t.x * Sim.P + Sim.P / 2, t.y * Sim.P + Sim.P / 2)
		var g := _gate(home, d)
		s._set_goal(probe, g.x, g.y)
		var last: Vector2i = probe.path[probe.path.size() - 1] if probe.path.size() > 1 else Vector2i(-99, -99)
		var ok := absi(last.x - g.x / Sim.P) <= 1 and absi(last.y - g.y / Sim.P) <= 1
		s._kill(probe)
		if ok:
			return d
	return SimGroups.DIRS[0]


func _ids(list: Array[SimEntity]) -> Array:
	var ids := []
	for u in list:
		if u.alive:
			ids.append(u.id)
	return ids


func _raid(s: Sim, home: SimEntity, d: Vector2i, tipo: String, n: int) -> Array[SimEntity]:
	var c := _at(home, d, 13)
	var out: Array[SimEntity] = []
	for i in n:
		var t := s.map.nearest_free(c.x + i % 3 - 1, c.y + i / 3 - 1, 6)
		out.append(s.spawn_unit(tipo, 1, t.x * Sim.P + Sim.P / 2, t.y * Sim.P + Sim.P / 2))
	var g := _gate(home, d)
	s.push_command({"t": "move", "player": 1, "ids": _ids(out), "x": g.x, "y": g.y, "amove": true, "suelto": true})
	return out


func _press(s: Sim, raid: Array[SimEntity], home: SimEntity, d: Vector2i) -> void:
	if s.tick % 50 != 0 or s.tick < 150:
		return
	var ids := _ids(raid)
	if ids.is_empty():
		return
	var lead: SimEntity = s.by_id[ids[0]]
	var prey: SimEntity = null
	var best := 1 << 60
	for e in s.owned(0):
		if e.alive and e.is_unit() and e.inside < 0 and e.fn == "civil":
			var dd := Sim.dist(e.x, e.y, lead.x, lead.y)
			if dd < best:
				best = dd
				prey = e
	if prey != null:
		s.push_command({"t": "target", "player": 1, "ids": ids, "target": prey.id, "suelto": true})
	else:
		var g := _gate(home, d)
		s.push_command({"t": "move", "player": 1, "ids": ids, "x": g.x, "y": g.y, "amove": true, "suelto": true})


func _alive(list: Array[SimEntity]) -> int:
	var k := 0
	for u in list:
		if u.alive:
			k += 1
	return k


func _torre(civ: String, rival: String, tipo: String, n: int, adentro: int, seg: int) -> String:
	var s := _setup(civ, rival)
	var home := _home(s, 0)
	var d := _side(s, home)
	var k := mini(adentro, s.garrison_cap(home))
	for i in k:
		var v := s.spawn_unit("aldeano", 0, home.x, home.y)
		v.inside = home.id
		home.garrison.append(v.id)
	var raid := _raid(s, home, d, tipo, n)
	var hp0 := home.hp
	var last := -1
	while s.tick < seg * 10:
		s.step()
		_press(s, raid, home, d)
		if last < 0 and _alive(raid) == 0:
			last = s.tick / 10
	return "%2d adentro: %d de %d muertos%s, centro -%d pv, andanada %d" % [k, n - _alive(raid), n, (" en %d s" % last) if last >= 0 else "", hp0 - home.hp, s.volley_shots(home)]


func _campana(civ: String, rival: String, tipo: String, n: int, campana: bool, seg: int) -> String:
	var s := _setup(civ, rival)
	var home := _home(s, 0)
	var d := _side(s, home)
	var perp := Vector2i(-d.y, d.x)
	var vill: Array[SimEntity] = []
	var kinds := ["madera", "alimento", "riqueza", "piedra"]
	for i in 20:
		var c := _at(home, d, 4 + (i / 5) * 3 / 2)
		var off := (i % 5) * 3 / 2 - 3
		var t := s.map.nearest_free(c.x + perp.x * off / 1000, c.y + perp.y * off / 1000, 8)
		var v := s.spawn_unit("aldeano", 0, t.x * Sim.P + Sim.P / 2, t.y * Sim.P + Sim.P / 2)
		vill.append(v)
		for kk in 4:
			var res := s.find_resource(0, kinds[(i + kk) % 4], v.x, v.y, 12000, -1, v.id)
			if res != null:
				s._order_gather(v, res)
				break
	var raid := _raid(s, home, d, tipo, n)
	var r := int(s.data.reglas["ia_campana"]["radio"])
	var rung := false
	var max_in := 0
	while s.tick < seg * 10:
		s.step()
		_press(s, raid, home, d)
		if campana and not rung:
			for u in raid:
				if u.alive and Sim.dist(u.x, u.y, home.x, home.y) < r:
					s.push_command({"t": "alarm", "player": 0, "on": true})
					rung = true
					break
		var inside := 0
		for b in s.buildings_of(0):
			if b.alive:
				inside += b.garrison.size()
		max_in = maxi(max_in, inside)
	return "%s: aldeanos perdidos %2d de 20, incursores muertos %d de %d, adentro hasta %d" % ["con campana" if campana else "sin campana", 20 - _alive(vill), n - _alive(raid), n, max_in]


func _init() -> void:
	var n := int(_arg("n", "8"))
	var tipo := _arg("tipo", "hondero")
	var rival := _arg("rival", "palmares")
	var seg := int(_arg("seg", "90"))
	var only := _arg("civ", "")
	print("Incursión: %d × %s (%s), %d s" % [n, tipo, rival, seg])
	for civ in CIVS:
		if only != "" and civ != only:
			continue
		var s := _setup(civ, rival)
		var h := _home(s, 0)
		var ex := " + %d por alojado (hasta %s)" % [int(h.def.get("ataque_alojados", h.def.get("ataque", 0))), str(h.def.get("flechas_alojados_max", "sin tope"))]
		print("== %s · %s: pv %d, %d×%d%s, alcance %d, cada %d ms, guarnición %d" % [civ, h.def.get("nombre", h.type), h.hp_max, int(h.def.get("flechas", 1)), int(h.def.get("ataque", 0)), ex, int(h.def.get("alcance", 0)), int(h.def.get("cadencia_ms", 0)), s.garrison_cap(h)])
		for k in [0, 5, 10, 15]:
			print("  A · " + _torre(civ, rival, tipo, n, k, seg))
		for c in [false, true]:
			print("  B · " + _campana(civ, rival, tipo, n, c, seg))
	quit()

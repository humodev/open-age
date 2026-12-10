extends SceneTree
## Casos dirigidos de la etapa 97 (murallas, asedio de campo, antorcha y carga), sin IA.
##   godot --headless --path . -s tools/murallas_asedio.gd -- [--caso=muro|ariete|antorcha|armar|carga|todos] [--antes]
## --antes: con las reglas de antes (sin antorcha; sin carga ni aceleración) para comparar.
##
## muro     Defensa de una muralla etíope (9 tramos y una puerta) contra 10 arqueros y 6 guerreros
##          mapuches: 8 jabalineros abajo, detrás del muro, o arriba, en el adarve. Y 4 lanceros
##          contra un ariete en la puerta: abajo detrás de la puerta o arriba de ella.
## ariete   2 arietes de campo y 6 guerreros contra la puerta, con 6 arqueros en el muro tirando,
##          con y sin un mantelete adelante.
## antorcha 6 jinetes contra el centro vacío (proceso/86: 1500 de vida en 90 s) y contra una casa;
##          6 guerreros contra el centro.
## armar    4 guerreros con la mejora arman el ariete (y los incas el mantelete): cuánto tardan.
## carga    10 jinetes contra 10 lanceros y contra 10 guerreros (proceso/97, A4).

const P := 1000
var antes := false
var datos: SimData = null


func _arg(name: String, def: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name):
			return a.split("=")[1]
		if a == "--" + name:
			return "1"
	return def


func _sim(civs: Array, age: int = 2) -> Sim:
	var s := Sim.new(77, 2, datos, {"civs": civs, "terreno": "llano", "sin_base_inicial": true})
	for e in s.entities.duplicate():
		if e.alive and e.owner >= 0:
			s._kill(e)
	s.step()
	var c := s.map.n / 2
	for e in s.entities.duplicate(): # despejar 40×40 en el medio
		if e.alive and e.is_resource() and absi(e.x / P - c) <= 20 and absi(e.y / P - c) <= 20:
			s._kill(e)
	s.step()
	for pid in 2:
		s.players[pid]["age"] = age
		for k in s.players[pid]["res"]:
			s.players[pid]["res"][k] = 5000
	return s


func _ids(list: Array) -> Array:
	var out := []
	for u: SimEntity in list:
		if u.alive:
			out.append(u.id)
	return out


func _alive(list: Array) -> int:
	return _ids(list).size()


func _block(s: Sim, type: String, pid: int, x0: int, y0: int, n: int, cols: int = 3) -> Array:
	var out := []
	for i in n:
		out.append(s.spawn_unit(type, pid, (x0 + i % cols) * P + P / 2, (y0 + i / cols) * P + P / 2))
	return out


## Muro vertical en x = cx, de cy-4 a cy+4, con la puerta en cy. Devuelve [tramos, puerta].
func _wall(s: Sim, cx: int, cy: int) -> Array:
	var pieces := []
	var gate: SimEntity = null
	for dy in range(-4, 5):
		var b := s.spawn_building("puerta_piedra" if dy == 0 else "muralla", 0, cx, cy + dy, true)
		pieces.append(b)
		if dy == 0:
			gate = b
	return [pieces, gate]


func _subir(s: Sim, units: Array, pieces: Array) -> int:
	for i in units.size():
		s.push_command({"t": "target", "player": 0, "ids": [units[i].id], "target": pieces[(i * 2 + 1) % pieces.size()].id, "suelto": true})
	for k in 150:
		s.step()
	var up := 0
	for u: SimEntity in units:
		up += 1 if u.muro >= 0 else 0
	return up


func caso_muro() -> void:
	for ni in [0, 6]:
		var nf := 8
		print("== muro: 8 arqueros de Ayutthaya contra 8 arqueros y %d de infantería de Ayutthaya, 60 s" % ni)
		for arriba in [false, true]:
			var s := _sim(["ayutthaya", "ayutthaya"])
			var c := s.map.n / 2
			var w := _wall(s, c, c)
			var defs := _block(s, "hondero", 0, c - 3, c - 4, 8, 2)
			var up := _subir(s, defs, w[0]) if arriba else 0
			var foes := _block(s, "hondero", 1, c + 10, c - 4, nf, 2) + _block(s, "guerrero", 1, c + 12, c - 1, ni, 2)
			s.push_command({"t": "move", "player": 1, "ids": _ids(foes), "x": (c - 6) * P, "y": c * P, "amove": true, "suelto": true})
			var gate: SimEntity = w[1]
			var tiros := [0, 0]
			for k in 600:
				s.step()
				for ev in s.events:
					if ev["t"] == "hit" and s.by_id.has(int(ev["a"])):
						var who: SimEntity = s.by_id[int(ev["a"])]
						if who.owner >= 0 and who.is_unit():
							tiros[who.owner] += 1
			print("  %s (%d arriba): defensores vivos %d de 8, atacantes muertos %d de %d, puerta %d/%d, golpes %d contra %d" % ["arriba" if arriba else "abajo ", up, _alive(defs), nf + ni - _alive(foes), nf + ni, gate.hp, gate.hp_max, tiros[0], tiros[1]])
	print("== puerta: 4 lanceros etíopes contra 1 ariete y 4 guerreros mapuches, 60 s")
	for arriba in [false, true]:
		var s := _sim(["etiopia", "mapuches"])
		var c := s.map.n / 2
		var w := _wall(s, c, c)
		var defs := _block(s, "lancero", 0, c - 2, c - 1, 4, 2)
		var up := 0
		if arriba:
			for u: SimEntity in defs:
				s.push_command({"t": "target", "player": 0, "ids": [u.id], "target": (w[1] as SimEntity).id, "suelto": true})
			for k in 150:
				s.step()
			for u: SimEntity in defs:
				up += 1 if u.muro >= 0 else 0
		var ram := s.spawn_unit("ariete_campo", 1, (c + 8) * P, c * P + P / 2)
		var foes := _block(s, "guerrero", 1, c + 9, c - 1, 4, 2)
		s.push_command({"t": "target", "player": 1, "ids": [ram.id], "target": (w[1] as SimEntity).id})
		s.push_command({"t": "move", "player": 1, "ids": _ids(foes), "x": (c + 1) * P + P / 2, "y": c * P + P / 2, "amove": true, "suelto": true})
		var broke := -1
		for k in 600:
			s.step()
			if broke < 0 and not (w[1] as SimEntity).alive:
				broke = s.tick / 10
		print("  %s (%d arriba): ariete %s, puerta %s, lanceros vivos %d de 4, guerreros muertos %d de 4" % ["arriba" if arriba else "abajo ", up, "vivo %d/%d" % [ram.hp, ram.hp_max] if ram.alive else "roto", ("rota a los %d s" % broke) if broke >= 0 else "en pie %d" % (w[1] as SimEntity).hp, _alive(defs), 4 - _alive(foes)])


func caso_ariete() -> void:
	print("== ariete: 2 arietes de campo y 6 guerreros guaraníes contra la puerta, 6 arqueros etíopes en el muro, 90 s")
	for mant in [false, true]:
		var s := _sim(["etiopia", "guaranies"])
		var c := s.map.n / 2
		var w := _wall(s, c, c)
		var defs := _block(s, "hondero", 0, c - 3, c - 3, 6, 2)
		var up := _subir(s, defs, w[0])
		var rams := [s.spawn_unit("ariete_campo", 1, (c + 12) * P, c * P), s.spawn_unit("ariete_campo", 1, (c + 12) * P, (c + 1) * P + P / 2)]
		var foes := _block(s, "guerrero", 1, c + 13, c - 1, 6, 2)
		var m: SimEntity = null
		if mant:
			m = s.spawn_unit("mantelete", 1, (c + 10) * P, c * P + P / 2)
			s.push_command({"t": "move", "player": 1, "ids": [m.id], "x": (c + 3) * P, "y": (c + 3) * P}) # al costado del paso de los arietes
		var gate: SimEntity = w[1]
		for r in rams:
			s.push_command({"t": "target", "player": 1, "ids": [r.id], "target": gate.id})
		s.push_command({"t": "move", "player": 1, "ids": _ids(foes), "x": (c + 2) * P, "y": (c + 3) * P, "suelto": true})
		var broke := -1
		var dmg_foes := 0
		for k in 900:
			s.step()
			for ev in s.events:
				if ev["t"] == "hit" and s.by_id.has(int(ev["b"])) and (s.by_id[int(ev["b"])] as SimEntity).owner == 1:
					dmg_foes += int(ev["dmg"])
			if broke < 0 and not gate.alive:
				broke = s.tick / 10
		print("  %s (%d arriba): puerta %s, arietes vivos %d de 2, guerreros vivos %d de 6, daño recibido %d" % ["con mantelete" if mant else "sin mantelete", up, ("rota a los %d s" % broke) if broke >= 0 else "en pie %d/%d" % [gate.hp, gate.hp_max], _alive(rams), _alive(foes), dmg_foes])


func caso_antorcha() -> void:
	var tag := "antes" if antes else "ahora"
	for spec in [["jinete", "centro", 6], ["jinete", "casa", 6], ["guerrero", "centro", 6], ["hondero", "centro", 6]]:
		var s := _sim(["tawantinsuyu", "palmares"])
		var c := s.map.n / 2
		var b := s.spawn_building(String(spec[1]), 0, c - 2, c - 2, true)
		var raid := _block(s, String(spec[0]), 1, c + 8, c - 1, int(spec[2]), 3)
		s.push_command({"t": "target", "player": 1, "ids": _ids(raid), "target": b.id, "suelto": true})
		var hp0 := b.hp
		var fell := -1
		for k in 900:
			s.step()
			if fell < 0 and not b.alive:
				fell = s.tick / 10
		print("  %s · %d × %s contra %s (%d pv): %s" % [tag, spec[2], spec[0], spec[1], hp0, ("cae a los %d s" % fell) if fell >= 0 else "le sacan %d en 90 s" % (hp0 - b.hp)])


func caso_armar() -> void:
	for civ in ["etiopia", "tawantinsuyu"]:
		var s := _sim([civ, "mapuches"])
		var c := s.map.n / 2
		var inf := _block(s, "lancero", 0, c, c, 4, 2)
		s.push_command({"t": "armar", "player": 0, "ids": _ids(inf), "tx": c + 4, "ty": c})
		for k in 5:
			s.step()
		var sin := 0
		for b in s.buildings_of(0):
			sin += 1 if b.alive and b.def.get("obra_campo", false) else 0
		s.players[0]["techs"]["ingenieria_asedio"] = true
		s.push_command({"t": "armar", "player": 0, "ids": _ids(inf), "tx": c + 4, "ty": c})
		var done := -1
		var what := ""
		for k in 600:
			s.step()
			for ev in s.events:
				if ev["t"] == "armado" and done < 0:
					done = s.tick
					what = (s.by_id[int(ev["id"])] as SimEntity).def.get("nombre", "")
			if done >= 0:
				break
		print("  %s: sin la mejora, %d obras; con la mejora, 4 lanceros arman «%s» en %d s" % [civ, sin, what, done / 10])


## IA (módulo SimAIMuro, sin el resto de la IA): campamento con puesto atacado por 4 jinetes;
## ariete contra un almacén sin tropa cerca; adarve con amenaza.
func caso_ia() -> void:
	for con in [false, true]:
		_caso_ia(con)


func _caso_ia(con: bool) -> void:
	var s := _sim(["etiopia", "mapuches"])
	var c := s.map.n / 2
	var ai := SimAI.new(s, 0, "normal")
	ai.rally = Vector2i((c - 10) * P, c * P)
	# A · campamento: almacén, puesto y 8 aldeanos; 6 soldados en el punto de reunión
	var store := s.spawn_building("almacen_madera", 0, c, c - 6, true)
	var post := s.spawn_building("puesto_vigia", 0, c + 2, c - 6, true)
	var vill := _block(s, "aldeano", 0, c - 1, c - 3, 8, 4)
	var army := _block(s, "lancero", 0, c - 11, c - 1, 6, 2)
	var raid := _block(s, "jinete", 1, c + 14, c - 6, 4, 2)
	s.push_command({"t": "move", "player": 1, "ids": _ids(raid), "x": store.x, "y": store.y, "amove": true, "suelto": true})
	var lost := 0
	var max_in := 0
	var sent := 0
	for k in 600:
		s.step()
		if con and k % 10 == 0:
			var vv: Array[SimEntity] = []
			for v in vill:
				if v.alive and v.inside < 0:
					vv.append(v)
			var aa: Array[SimEntity] = []
			for u in army:
				if u.alive:
					aa.append(u)
			var rest := ai.muro_ia.campamentos(aa, vv)
			sent = maxi(sent, aa.size() - rest.size())
		max_in = maxi(max_in, post.garrison.size())
	print("  %s · campamento con puesto: aldeanos vivos %d de 8, refugiados en el puesto hasta %d, tropa mandada %d, jinetes muertos %d de 4, puesto %s" % ["con IA" if con else "sin IA", _alive(vill), max_in, sent, 4 - _alive(raid), "en pie" if post.alive else "caído"])
	# B · ariete contra el almacén, sin tropa
	var s2 := _sim(["etiopia", "mapuches"])
	var ai2 := SimAI.new(s2, 0, "normal")
	var st2 := s2.spawn_building("almacen_madera", 0, c, c, true)
	var v2 := _block(s2, "aldeano", 0, c - 6, c - 2, 8, 4)
	var ram := s2.spawn_unit("ariete_campo", 1, (c + 8) * P, c * P)
	s2.push_command({"t": "target", "player": 1, "ids": [ram.id], "target": st2.id})
	var dead := -1
	for k in 600:
		s2.step()
		if con and k % 10 == 0:
			var vv: Array[SimEntity] = []
			for v in v2:
				if v.alive and v.inside < 0:
					vv.append(v)
			ai2.muro_ia.contra_ariete(vv)
		if dead < 0 and not ram.alive:
			dead = s2.tick / 10
	print("  %s · ariete contra el almacén, 8 aldeanos: ariete %s, almacén %d/%d" % ["con IA" if con else "sin IA", ("quemado a los %d s" % dead) if dead >= 0 else "vivo %d/%d" % [ram.hp, ram.hp_max], st2.hp, st2.hp_max])
	# C · adarve: 6 arqueros etíopes (jabalineros) cerca del muro y una amenaza del otro lado
	var s3 := _sim(["etiopia", "mapuches"])
	var ai3 := SimAI.new(s3, 0, "normal")
	_wall(s3, c, c)
	var arch := _block(s3, "hondero", 0, c - 6, c - 2, 6, 2)
	var foe := s3.spawn_unit("guerrero", 1, (c + 6) * P, c * P)
	var aa3: Array[SimEntity] = []
	for u in arch:
		aa3.append(u)
	if con:
		ai3.muro_ia.adarve(aa3, foe)
	for k in 120:
		s3.step()
	var up := 0
	for u: SimEntity in arch:
		up += 1 if u.muro >= 0 else 0
	print("  %s · adarve con amenaza: %d de 6 jabalineros subieron" % ["con IA" if con else "sin IA", up])


func caso_carga() -> void:
	var tag := "antes" if antes else "ahora"
	for spec in [["mapuches", "jinete", "lancero"], ["mapuches", "jinete", "guerrero"], ["etiopia", "guerrero", "lancero"], ["etiopia", "guerrero", "guerrero"], ["ayutthaya", "chang_suek", "guerrero"]]:
		var s := _sim([String(spec[0]), "palmares"], 3)
		var c := s.map.n / 2
		var n := 4 if spec[1] == "chang_suek" else 10
		var cav := _block(s, String(spec[1]), 0, c - 14, c - 2, n, 2)
		var foot := _block(s, String(spec[2]), 1, c, c - 2, 10, 2)
		s.push_command({"t": "move", "player": 0, "ids": _ids(cav), "x": (c + 1) * P, "y": c * P, "amove": true})
		var first := -1
		var dmg_first := 0
		var cargas := 0
		var frenadas := 0
		for k in 600:
			s.step()
			for ev in s.events:
				if ev["t"] == "carga" or ev["t"] == "pisoton":
					cargas += 1
				if ev["t"] == "carga_frenada":
					frenadas += 1
				if ev["t"] == "hit" and s.by_id.has(int(ev["a"])) and (s.by_id[int(ev["a"])] as SimEntity).owner == 0 and first < 0:
					first = s.tick
					dmg_first = int(ev["dmg"])
			if _alive(cav) == 0 or _alive(foot) == 0:
				break
		print("  %s · %d %s %s contra 10 %s: cargas %d, frenadas por lanceros %d, 1.er golpe %d a los %.1f s, vivos %d contra %d (%.0f s)" % [tag, n, spec[0], spec[1], spec[2], cargas, frenadas, dmg_first, first / 10.0, _alive(cav), _alive(foot), s.tick / 10.0])


func _init() -> void:
	antes = _arg("antes", "") != ""
	datos = SimData.load_default()
	if antes:
		for k in ["antorcha", "carga", "aceleracion"]:
			datos.reglas.erase(k)
	var caso := _arg("caso", "todos")
	if caso in ["muro", "todos"]:
		caso_muro()
	if caso in ["ariete", "todos"]:
		caso_ariete()
	if caso in ["antorcha", "todos"]:
		print("== antorcha (90 s)")
		caso_antorcha()
	if caso in ["armar", "todos"]:
		print("== armar en el campo")
		caso_armar()
	if caso in ["ia", "todos"]:
		print("== IA")
		caso_ia()
	if caso in ["carga", "todos"]:
		print("== carga (60 s)")
		caso_carga()
	quit()

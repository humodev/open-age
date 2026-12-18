extends SceneTree
## Guardar y cargar (proceso/30-fluidez/07): una partida guardada en el tick T, pasada por
## JSON, armada de nuevo y re-simulada hasta T tiene el mismo hash que la original; y si las
## dos siguen con los mismos comandos, siguen iguales. Con escaramuza (2 y 4 jugadores) y con
## una misión de campaña. Mide además cuánto tarda la carga. Desde proceso/102, también armada
## como main.gd en varios mapas y pueblos (terreno y bioma sorteados) y fotos en medio de
## murallas, asedio de campo, carga y antorcha.

var _fallas := 0


func _init() -> void:
	# 1. Escaramuza 1 contra 1: el jugador da órdenes, la IA juega.
	var opts := {"civs": ["guaranies", "etiopia"], "terreno": "llano", "equipos": [0, 1]}
	var meta := {"semilla": 4321, "opciones": opts, "ias": [1], "ia_cfg": {"1": {"dificultad": "normal", "estilo": "normal"}}}
	var a := Guardado.armar(meta.merged({"comandos": []}))
	_ordenes(a, 1800)
	_comparar("1v1 en el minuto 3", a, 1800, meta, 3600)

	# 2. Cuatro jugadores, tres IA y opciones de partida.
	var opts4 := {"civs": ["mapuches", "etiopia", "palmares", "ayutthaya"], "terreno": "llano", "equipos": [0, 1, 0, 1], "recursos": "altos"}
	var ia4 := {}
	for p in [1, 2, 3]:
		ia4[str(p)] = {"dificultad": "dificil", "estilo": "normal"}
	var meta4 := {"semilla": 77, "opciones": opts4, "ias": [1, 2, 3], "ia_cfg": ia4}
	var b := Guardado.armar(meta4.merged({"comandos": []}))
	_ordenes(b, 3000)
	_comparar("2v2 en el minuto 5", b, 3000, meta4, 4800)

	# 3. Una misión de campaña (el motor de escenarios también es determinista).
	var metac := {"campana": "etiopia", "mision": 0}
	var c := Guardado.armar(metac.merged({"comandos": []}))
	_ordenes(c, 1200)
	_comparar("campaña etiopía 1 en el minuto 2", c, 1200, metac, 2400)

	# 4. Instantáneas (proceso/37-red/02): el mismo hash en T+600 con y sin pasar por la foto en T.
	_foto("foto 1v1 en el minuto 3", meta, 1800)
	_foto("foto 2v2 en el minuto 5", meta4, 3000)
	var opts8 := {"civs": ["mapuches", "etiopia", "palmares", "ayutthaya", "guaranies", "tawantinsuyu", "adal", "tupies"], "terreno": "llano", "equipos": [0, 1, 0, 1, 0, 1, 0, 1]}
	var ia8 := {}
	for p in range(1, 8):
		ia8[str(p)] = {"dificultad": "dificil", "estilo": "normal"}
	_foto("foto 4v4 en el minuto 4", {"semilla": 9, "opciones": opts8, "ias": [1, 2, 3, 4, 5, 6, 7], "ia_cfg": ia8}, 2400)
	_foto("foto campaña etiopía 1 en el minuto 2", metac, 1200)
	# 5. Por archivo (.json + .foto): cargar en el tick del guardado sin re-simular, y saltar
	# en la repetición desde la foto periódica más cercana.
	_archivo("archivo 1v1 de 7 min, salto al 6", meta, 4200, 3600)

	# 6. --- proceso/102 --- Armada como main.gd (Sim.new con lo pedido + IA + meta_escaramuza):
	# en pampa y los mapas con forma el bioma se sortea; sin terreno, el terreno. El autotest
	# guaraní en pampa no llegaba al mismo hash porque la meta llevaba lo sorteado.
	for caso in [
		["guaranies", "mapuches", "pampa", ""], ["etiopia", "ayutthaya", "llano", ""],
		["tawantinsuyu", "palmares", "", ""], ["adal", "guaranies", "cerro", ""],
		["palmares", "tupies", "pampa", "mapuche"], ["mapuches", "etiopia", "vados", ""],
		["etiopia", "palmares", "megaazar", ""], ["guaranies", "mapuches", "megaazar_tierra", ""], # --- megaazar (proceso/123) ---
	]:
		var om := {"civs": [caso[0], caso[1]], "terreno": caso[2], "equipos": [0, 1]}
		if caso[3] != "":
			om["bioma"] = caso[3]
		var am := Sim.new(5150, 2, null, om)
		var aim := SimAI.new(am, 1, "normal")
		am.ais = [aim]
		var mm := Guardado.meta_escaramuza(5150, om, [1], {"1": {"dificultad": "normal", "estilo": aim.style_key if aim.style_key != "" else aim.personality}})
		_ordenes(am, 600)
		_comparar("%s en %s%s" % [caso[0], am.terrain, (" (" + am.biome + ")") if am.biome != "" else ""], am, 600, mm, 1200)

	# 6b. --- megaazar (proceso/123) --- La receta sale entera de la semilla: armada dos veces, la
	# misma receta (y con 6 jugadores también).
	for t in ["megaazar", "megaazar_tierra"]:
		for np in [2, 6]:
			var oo := {"civs": ["etiopia", "palmares", "mapuches", "guaranies", "adal", "tupies"].slice(0, np), "terreno": t}
			var a1 := Sim.new(8123, np, null, oo)
			var a2 := Sim.new(8123, np, null, oo)
			var same: bool = a1.mega.get("texto", "") == a2.mega.get("texto", "") and a1.state_hash() == a2.state_hash() and a1.mega.get("texto", "") != ""
			print("  %s receta %s %dj: %s" % ["OK" if same else "FALLA", t, np, a1.mega.get("texto", "")])
			if not same:
				_fallas += 1
			a1.soltar()
			a2.soltar()

	# 7. --- proceso/102 --- Fotos en medio de lo de proceso/97: gente en el adarve con un ariete
	# en la puerta, obras de asedio de campo a medio armar, una carga en carrera y una antorcha.
	_foto_escena("foto con gente en el adarve", "muro")
	_foto_escena("foto con ariete y mantelete en obra", "asedio")
	_foto_escena("foto en medio de la carga", "carga")
	_foto_escena("foto con la antorcha contra una casa", "antorcha")

	print("GUARDADO: %s" % ("OK" if _fallas == 0 else "FALLO (%d)" % _fallas))
	quit(0 if _fallas == 0 else 1)


## Algunas órdenes del jugador 0 hasta el tick `hasta` (recolectar, construir, entrenar).
func _ordenes(s: Sim, hasta: int) -> void:
	var vill := []
	for e in s.actives:
		if e.owner == 0 and e.fn == "civil":
			vill.append(e.id)
	var b0 := s.bases[0]
	while s.tick < hasta:
		var i := s.tick
		if i == 5 and vill.size() >= 4:
			var bush := s.find_resource(0, "alimento", b0.x * 1000, b0.y * 1000, 30000)
			if bush != null:
				s.push_command({"t": "target", "player": 0, "ids": vill.slice(0, 4), "target": bush.id})
		if i == 30 and vill.size() >= 6:
			s.push_command({"t": "build", "player": 0, "ids": vill.slice(4, 6), "type": s.dp(0).civ.get("casa", "casa"), "tx": b0.x - 3, "ty": b0.y + 6})
		if i % 400 == 200:
			for e in s.actives:
				if e.owner == 0 and e.capital:
					s.push_command({"t": "train", "player": 0, "building": e.id, "type": "aldeano"})
					break
		s.step()


func _comparar(nombre: String, a: Sim, t: int, meta: Dictionary, t2: int) -> void:
	var d := Guardado.datos(meta, a)
	var back: Dictionary = JSON.parse_string(JSON.stringify(d))
	var t0 := Time.get_ticks_msec()
	var b := Guardado.armar(back)
	Guardado.avanzar(b, int(back["tick"]))
	var ms := Time.get_ticks_msec() - t0
	var hb := b.state_hash()
	var ok := a.state_hash() == hb and hb == int(back["hash"]) and b.tick == t
	# Las dos siguen con la misma orden: tienen que seguir iguales (y la cargada sigue grabando).
	for s in [a, b]:
		for e in s.actives:
			if e.owner == 0 and e.capital:
				s.push_command({"t": "train", "player": 0, "building": e.id, "type": "aldeano"})
				break
		Guardado.avanzar(s, t2)
	var ok2 := a.state_hash() == b.state_hash() and a.recording.size() == b.recording.size()
	print("%-34s comandos=%d · hash en T %d / cargada %d · carga %d ms · en T2 %d / %d → %s" % [nombre, (back["comandos"] as Array).size(), int(back["hash"]), hb, ms, a.state_hash(), b.state_hash(), "OK" if ok and ok2 else "FALLO"])
	if not (ok and ok2):
		_fallas += 1
	_soltar([a, b])


## Juega hasta T, saca la foto, la vuelca en la partida armada de nuevo y sigue las dos
## con las mismas órdenes hasta T+600: mismo hash y la misma foto byte a byte.
func _foto(nombre: String, meta: Dictionary, t: int) -> void:
	var a := Guardado.armar(meta.merged({"comandos": []}))
	_ordenes(a, t)
	var t0 := Time.get_ticks_msec()
	var bytes := SimEstado.tomar(a)
	var ms_tomar := Time.get_ticks_msec() - t0
	t0 = Time.get_ticks_msec()
	var b := Guardado.armar(meta.merged({"comandos": []}))
	var ms_armar := Time.get_ticks_msec() - t0
	var ok := SimEstado.cargar(b, bytes)
	var ms_cargar := Time.get_ticks_msec() - t0
	ok = ok and b.tick == t and b.state_hash() == a.state_hash()
	for s in [a, b]:
		_ordenes_desde(s, t + 600)
	var ha := a.state_hash()
	var hb := b.state_hash()
	var igual := SimEstado.tomar(a) == SimEstado.tomar(b)
	var bien := ok and ha == hb and igual
	print("%-38s %d entidades · foto %d KB en %d ms · carga %d ms (armar %d) · T+600 %d / %d · foto igual %s → %s" % [nombre, a.entities.size(), bytes.size() / 1024, ms_tomar, ms_cargar, ms_armar, ha, hb, igual, "OK" if bien else "FALLO"])
	if not bien:
		_fallas += 1
	_soltar([a, b])


func _archivo(nombre: String, meta: Dictionary, t: int, salto: int) -> void:
	var a := Guardado.armar(meta.merged({"comandos": []}))
	var h_salto := -1
	while a.tick < t:
		if a.tick % 300 == 150:
			for e in a.actives:
				if e.owner == 0 and e.capital:
					a.push_command({"t": "train", "player": 0, "building": e.id, "type": "aldeano"})
					break
		a.step()
		Guardado.foto_periodica(a)
		if a.tick == salto:
			h_salto = a.state_hash()
	var path := "user://pruebas/guardado-foto.json"
	Guardado.escribir(path, Guardado.datos(meta, a))
	var d := Guardado.leer(path)
	var t0 := Time.get_ticks_msec()
	var b := Guardado.armar(d, int(d["tick"]))
	var ms := Time.get_ticks_msec() - t0
	var ok := b.tick == t and b.state_hash() == a.state_hash()
	t0 = Time.get_ticks_msec()
	var c := Guardado.armar(d, salto)
	var desde := c.tick
	Guardado.avanzar(c, salto)
	var ms2 := Time.get_ticks_msec() - t0
	var ok2 := desde > 0 and desde < salto and c.state_hash() == h_salto
	Guardado.avanzar(c, t)
	var ok3 := c.state_hash() == a.state_hash()
	print("%-38s fotos %s · carga %d ms · salto desde %d en %d ms · %s" % [nombre, d.get("fotos_ticks", []), ms, desde, ms2, "OK" if ok and ok2 and ok3 else "FALLO (%s %s %s)" % [ok, ok2, ok3]])
	Guardado.borrar(path)
	if not (ok and ok2 and ok3):
		_fallas += 1
	_soltar([a, b, c])


## Las mismas órdenes en las dos: entrenar aldeanos en la capital.
func _ordenes_desde(s: Sim, hasta: int) -> void:
	while s.tick < hasta:
		if s.tick % 200 == 100:
			for e in s.actives:
				if e.owner == 0 and e.capital:
					s.push_command({"t": "train", "player": 0, "building": e.id, "type": "aldeano"})
					break
		s.step()


func _finalize() -> void:
	Sim.soltar_todas()


# --- proceso/102 ---
const P := 1000
const _OPTS_ESCENA := {"civs": ["etiopia", "mapuches"], "terreno": "llano", "sin_base_inicial": true}


## Una escena de tools/murallas_asedio.gd (sin bases, el medio despejado) llevada hasta el
## momento pedido; la foto se vuelca en la misma partida armada en el tick 0 y las dos siguen
## 300 ticks: mismo hash y la misma foto. `que`: muro, asedio, carga, antorcha.
func _foto_escena(nombre: String, que: String) -> void:
	var opts := _OPTS_ESCENA.duplicate(true)
	opts["civs"] = {"muro": ["etiopia", "mapuches"], "asedio": ["etiopia", "guaranies"], "carga": ["mapuches", "palmares"], "antorcha": ["tawantinsuyu", "palmares"]}[que]
	var s := Sim.new(77, 2, null, opts)
	for e in s.entities.duplicate():
		if e.alive and e.owner >= 0:
			s._kill(e)
	s.step()
	var c := s.map.n / 2
	for e in s.entities.duplicate():
		if e.alive and e.is_resource() and absi(e.x / P - c) <= 20 and absi(e.y / P - c) <= 20:
			s._kill(e)
	s.step()
	for pid in 2:
		s.players[pid]["age"] = 3
		for k in s.players[pid]["res"]:
			s.players[pid]["res"][k] = 5000
	var listo := ""
	match que:
		"muro":
			var gate: SimEntity = null
			var tramos := []
			for dy in range(-4, 5):
				var b := s.spawn_building("puerta_piedra" if dy == 0 else "muralla", 0, c, c + dy, true)
				tramos.append(b)
				if dy == 0:
					gate = b
			var defs := _bloque(s, "lancero", 0, c - 3, c - 2, 6, 2)
			for i in defs.size():
				s.push_command({"t": "target", "player": 0, "ids": [defs[i].id], "target": (tramos[(i * 2 + 1) % tramos.size()] as SimEntity).id, "suelto": true})
			var ram := s.spawn_unit("ariete_campo", 1, (c + 8) * P, c * P + P / 2)
			var foes := _bloque(s, "guerrero", 1, c + 9, c - 1, 4, 2)
			s.push_command({"t": "target", "player": 1, "ids": [ram.id], "target": gate.id})
			s.push_command({"t": "move", "player": 1, "ids": _vivos(foes), "x": (c + 1) * P + P / 2, "y": c * P + P / 2, "amove": true, "suelto": true})
			for k in 600:
				s.step()
				var arriba := 0
				for u: SimEntity in defs:
					arriba += 1 if u.alive and u.muro >= 0 else 0
				if arriba >= 3 and s.tick >= 160:
					listo = "%d arriba" % arriba
					break
		"asedio":
			for pid in 2:
				s.players[pid]["techs"]["ingenieria_asedio"] = true
			var inf := _bloque(s, "lancero", 0, c - 6, c, 4, 2)
			var inf2 := _bloque(s, "guerrero", 1, c + 6, c, 4, 2)
			s.push_command({"t": "armar", "player": 0, "ids": _vivos(inf), "tx": c - 2, "ty": c})
			s.push_command({"t": "armar", "player": 1, "ids": _vivos(inf2), "tx": c + 3, "ty": c})
			for k in 600:
				s.step()
				var obras := 0
				for e in s.actives:
					if e.alive and e.is_building() and e.def.get("obra_campo", false) and not e.built and e.progress > 0:
						obras += 1
				if obras >= 2 or (obras >= 1 and s.tick >= 200):
					listo = "%d obras a medio armar" % obras
					break
		"carga":
			var cav := _bloque(s, "jinete", 0, c - 14, c - 2, 8, 2)
			_bloque(s, "guerrero", 1, c, c - 2, 8, 2)
			s.push_command({"t": "move", "player": 0, "ids": _vivos(cav), "x": (c + 1) * P, "y": c * P, "amove": true})
			for k in 600:
				s.step()
				var corriendo := 0
				for u: SimEntity in cav:
					corriendo += 1 if u.alive and u.carga_d > 0 and u.vel > 0 else 0
				if corriendo >= 4 and s.tick >= 40:
					listo = "%d en carrera" % corriendo
					break
		"antorcha":
			var casa := s.spawn_building("casa", 0, c - 2, c - 2, true)
			var raid := _bloque(s, "jinete", 1, c + 8, c - 1, 6, 3)
			s.push_command({"t": "target", "player": 1, "ids": _vivos(raid), "target": casa.id, "suelto": true})
			for k in 900:
				s.step()
				if casa.hp < casa.hp_max * 3 / 4:
					listo = "casa en %d/%d" % [casa.hp, casa.hp_max]
					break
	var bytes := SimEstado.tomar(s)
	var b := Sim.new(77, 2, null, opts)
	var ok := listo != "" and SimEstado.cargar(b, bytes) and b.tick == s.tick and b.state_hash() == s.state_hash()
	for x in [s, b]:
		for k in 300:
			x.step()
	var bien := ok and s.state_hash() == b.state_hash() and SimEstado.tomar(s) == SimEstado.tomar(b)
	print("%-38s tick %d (%s) · T+300 %d / %d → %s" % [nombre, s.tick - 300, listo if listo != "" else "no llegó", s.state_hash(), b.state_hash(), "OK" if bien else "FALLO"])
	if not bien:
		_fallas += 1
	_soltar([s, b])


## --- proceso/104 --- Suelta las partidas ya medidas: sin esto quedan todas vivas a la vez
## (ciclos de referencias) y la prueba llega a casi 2 GB.
func _soltar(lista: Array) -> void:
	for x: Sim in lista:
		x.soltar()


func _bloque(s: Sim, tipo: String, pid: int, x0: int, y0: int, n: int, cols: int) -> Array:
	var out := []
	for i in n:
		out.append(s.spawn_unit(tipo, pid, (x0 + i % cols) * P + P / 2, (y0 + i / cols) * P + P / 2))
	return out


func _vivos(list: Array) -> Array:
	var out := []
	for u: SimEntity in list:
		if u.alive:
			out.append(u.id)
	return out

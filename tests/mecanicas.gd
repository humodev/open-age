extends SceneTree
## --- proceso/111 --- Revisión de mecánicas: cada mecánica diseñada, medida en una partida armada a
## mano (sin IA) con su efecto real, contra lo que dicen el diseño y los datos. Lo que ya prueban
## otras pruebas (asedio, saberes, hitos_unicos, comercio, maravilla, respuestas_mecanicas) no se
## repite: acá va lo que nadie medía caminando, peleando o juntando de verdad.
##   godot --headless --path . -s tests/mecanicas.gd
## Salida: OK / FALLA por mecánica con lo medido, y AVISO para lo que el diseño promete y los datos
## todavía no hacen (no falla). Tabla completa en proceso/111.

const P := 1000
const LARGO := 30 # casillas del tramo de camino de prueba

var fails := 0
var avisos := 0


func check(what: String, ok: bool, medido: String = "") -> void:
	print("%s %s %s" % ["OK   " if ok else "FALLA", what, medido])
	if not ok:
		fails += 1


func aviso(what: String, medido: String = "") -> void:
	print("AVISO %s %s" % [what, medido])
	avisos += 1


## Partida de dos sin nadie en el mapa (ni animales ni sitios): cada prueba pone lo suyo.
func _sim(civs: Array, seed_v: int = 5, sitios := false) -> Sim:
	var s := Sim.new(seed_v, 2, null, {"civs": civs, "terreno": "llano", "sin_animales": true, "sin_sitios": not sitios})
	for e in s.actives.duplicate():
		if e.owner >= 0:
			s.remove_quietly(e)
	for pid in 2: # una casa lejos: sin edificios que cuenten, el jugador pierde
		var t := s.map.nearest_free(6 + pid * (s.map.n - 14), 6, 20, pid)
		s.spawn_building("casa", pid, t.x, t.y, true).capital = true
	return s


## Franja libre y llana de w × h casillas lejos de los bordes.
func _franja(s: Sim, w: int, h: int) -> Vector2i:
	var n := s.map.n
	for y0 in range(12, n - h - 12, 3):
		for x0 in range(12, n - w - 12, 3):
			var ok := true
			for y in range(y0, y0 + h):
				for x in range(x0, x0 + w):
					if s.map.occupant(x, y) != -1 or s.map.is_solid(x, y) or s.map.water[y * n + x] != 0 or s.map.h_at(x, y) != s.map.h_at(x0, y0):
						ok = false
						break
				if not ok:
					break
			if ok:
				return Vector2i(x0, y0)
	return Vector2i(-1, -1)


## Ticks hasta que todos llegan (uno: a 1,5 casillas; un grupo: a 4 y el centro a 2). -1 si no.
func _correr(s: Sim, ids: Array, x: int, y: int, suelto: bool, max_t: int = 1500) -> int:
	s.push_command({"t": "move", "player": (s.by_id[ids[0]] as SimEntity).owner, "ids": ids, "x": x, "y": y, "suelto": suelto})
	for t in max_t:
		s.step()
		var todos := true
		var mx := 0
		var my := 0
		for id in ids:
			var e: SimEntity = s.by_id[id]
			mx += e.x
			my += e.y
			if Sim.dist(e.x, e.y, x, y) > (1500 if ids.size() == 1 else 4000):
				todos = false
		if todos and Sim.dist(mx / ids.size(), my / ids.size(), x, y) < 2000:
			return t
	return -1


func _init() -> void:
	_camino()
	_mita()
	_fama()
	_mapuches()
	_guaranies()
	_etiopia()
	_comunes()
	_recoleccion()
	_hitos_diseno()
	print("\nMECANICAS: %s (%d avisos de diseño)" % ["OK" if fails == 0 else "%d FALLAS" % fails, avisos])
	quit(1 if fails > 0 else 0)


# ---------------------------------------------------------------- Qhapaq Ñan

## Arma una franja con un tramo recto de camino inca de LARGO casillas en la fila `y0`.
func _con_camino(tramo := true) -> Array:
	var s := _sim(["tawantinsuyu", "mapuches"], 77)
	var o := _franja(s, LARGO + 10, 13)
	var y0 := o.y + 6
	if tramo:
		for i in LARGO:
			s.spawn_building("camino", 0, o.x + 5 + i, y0, true)
	return [s, o, y0]


func _camino() -> void:
	print("--- Qhapaq Ñan ---")
	var r := _con_camino()
	var s: Sim = r[0]
	var o: Vector2i = r[1]
	var y0: int = r[2]
	var pe: Array = s.dp(0).mod("caminos")["por_edad"]
	# Por edad: bono sobre el tramo, banda y vida de cada tramo (crecen solos al subir de edad).
	var tramo0: SimEntity = s.by_id[s.map.occupant(o.x + 20, y0)]
	var pv0 := tramo0.hp_max
	for age in [1, 2, 3, 4]:
		s.players[0]["age"] = age
		s.mods.road_age(0)
		var era: Dictionary = pe[age - 1]
		var pct := int(era["velocidad_pct"])
		var band := int(era["banda"])
		var vel := []
		for off in band + 2:
			var e := s.spawn_unit("guerrero", 0, (o.x + 10) * P + P / 2, (y0 + off) * P + P / 2)
			vel.append([s.mods.speed(e), e.speed])
			s.remove_quietly(e)
		var on_ok: bool = vel[0][0] == vel[0][1] * (100 + pct) / 100
		var band_ok: bool = vel[band][0] == vel[0][0] and vel[band + 1][0] == vel[band + 1][1]
		check("camino, edad %s: +%d %% sobre el tramo y en %d casilla(s) a cada lado" % [Sim._roman(age), pct, band], on_ok and band_ok, "(tramo %d → %d; a %d: %d; a %d: %d)" % [vel[0][1], vel[0][0], band, vel[band][0], band + 1, vel[band + 1][0]])
		check("camino, edad %s: cada tramo con %d %% de vida" % [Sim._roman(age), int(era["pv_pct"])], tramo0.hp_max == pv0 * int(era["pv_pct"]) / 100, "(%d)" % tramo0.hp_max)
	# II en adelante: el aldeano cargado va más rápido por el camino.
	s.players[0]["age"] = 2
	s.mods.road_age(0)
	var al := s.spawn_unit("aldeano", 0, (o.x + 12) * P + P / 2, y0 * P + P / 2)
	var v_vacio := s.mods.speed(al)
	al.carry = 10
	al.carry_res = "alimento"
	var cg := int(pe[1].get("carga_pct", 0))
	check("camino, edad II: el aldeano cargado +%d %% más" % cg, s.mods.speed(al) == al.speed * (100 + int(pe[1]["velocidad_pct"]) + cg) / 100, "(vacío %d, cargado %d)" % [v_vacio, s.mods.speed(al)])
	s.remove_quietly(al)
	# IV: la gente propia fuera de combate sana en el camino.
	s.players[0]["age"] = 4
	s.mods.road_age(0)
	var her := s.spawn_unit("guerrero", 0, (o.x + 14) * P + P / 2, y0 * P + P / 2)
	her.hp = her.hp_max / 2
	her.last_combat = -1000
	var lejos := s.spawn_unit("guerrero", 0, (o.x + 14) * P + P / 2, (y0 + 6) * P + P / 2)
	lejos.hp = lejos.hp_max / 2
	lejos.last_combat = -1000
	for t in 100:
		s.step()
	var sana: Dictionary = pe[3]["sana"]
	check("camino, edad IV: sana %d por segundo a los suyos en el camino" % int(sana["n"]), her.hp - her.hp_max / 2 >= int(sana["n"]) * 8 and lejos.hp == lejos.hp_max / 2, "(10 s: +%d en el camino, +%d lejos)" % [her.hp - her.hp_max / 2, lejos.hp - lejos.hp_max / 2])
	s.players[0]["age"] = 1
	s.mods.road_age(0)
	var pct1 := int(pe[0]["velocidad_pct"])
	# Solo el dueño y sus aliados (C-144 b).
	var en := s.spawn_unit("guerrero", 1, (o.x + 12) * P + P / 2, y0 * P + P / 2)
	check("camino: el enemigo no se acelera", s.mods.speed(en) == en.speed, "(%d → %d)" % [en.speed, s.mods.speed(en)])
	# Mejoras propias: kallanka real (+20) y q'eswa chaka (+5), solo para el dueño.
	s._apply_effects(0, [{"tipo": "camino_pct", "pct": 20}])
	var e0 := s.spawn_unit("guerrero", 0, (o.x + 14) * P + P / 2, y0 * P + P / 2)
	check("camino: la kallanka real suma +20 sobre el camino", s.mods.speed(e0) == e0.speed * (100 + pct1 + 20) / 100, "(%d)" % s.mods.speed(e0))
	# El buscador lo prefiere: sale a 3 casillas del camino y llega a 3 del otro extremo.
	var path := s.map.find_path(Vector2i(o.x + 5, y0 + 3), Vector2i(o.x + 5 + LARGO - 1, y0 + 3), 0)
	var on := 0
	for c in path:
		if s.map.road[c.y * s.map.n + c.x] != 0:
			on += 1
	check("camino: el buscador sube al camino desde 3 casillas", on * 3 >= path.size() * 2, "(%d de %d pasos sobre el camino)" % [on, path.size()])
	var path_en := s.map.find_path(Vector2i(o.x + 5, y0 + 3), Vector2i(o.x + 5 + LARGO - 1, y0 + 3), 1)
	var on_en := 0
	for c in path_en:
		on_en += 1 if s.map.road[c.y * s.map.n + c.x] != 0 else 0
	check("camino: el enemigo no lo busca (no le sirve)", on_en <= 2, "(%d pasos sobre el camino)" % on_en)
	var corto := s.map.find_path(Vector2i(o.x + 5, y0 + 3), Vector2i(o.x + 9, y0 + 3), 0)
	var on_c := 0
	for c in corto:
		on_c += 1 if s.map.road[c.y * s.map.n + c.x] != 0 else 0
	check("camino: en un tramo corto no da la vuelta", on_c == 0, "(%d sobre el camino)" % on_c)
	s.soltar()
	# Aliado: le sirve; enemigo del equipo de enfrente: no.
	var s3 := Sim.new(77, 3, null, {"civs": ["tawantinsuyu", "mapuches", "guaranies"], "equipos": [0, 0, 1], "terreno": "llano", "sin_animales": true, "sin_sitios": true})
	var o3 := _franja(s3, 20, 8)
	for i in 10:
		s3.spawn_building("camino", 0, o3.x + 5 + i, o3.y + 4, true)
	var ali := s3.spawn_unit("guerrero", 1, (o3.x + 8) * P + P / 2, (o3.y + 4) * P + P / 2)
	var riv := s3.spawn_unit("guerrero", 2, (o3.x + 9) * P + P / 2, (o3.y + 4) * P + P / 2)
	check("camino: el aliado se acelera, el rival no", s3.mods.speed(ali) > ali.speed and s3.mods.speed(riv) == riv.speed, "(aliado %d → %d, rival %d → %d)" % [ali.speed, s3.mods.speed(ali), riv.speed, s3.mods.speed(riv)])
	s3.soltar()
	# Viaje real: a 4 casillas del camino, con y sin camino.
	var t_viaje := []
	for con in [false, true]:
		r = _con_camino(con)
		s = r[0]
		o = r[1]
		y0 = r[2]
		s.players[0]["age"] = 3 # en la III (+35 %, banda 2): en la I, 4 casillas de rodeo no llegan a pagar
		s.mods.road_age(0)
		var e := s.spawn_unit("guerrero", 0, (o.x + 5) * P + P / 2, (y0 + 4) * P + P / 2)
		t_viaje.append(_correr(s, [e.id], (o.x + 5 + LARGO - 1) * P + P / 2, (y0 + 4) * P + P / 2, true))
		s.soltar()
	check("camino: un guerrero a 4 casillas llega antes tomándolo (edad III)", t_viaje[1] > 0 and t_viaje[1] * 100 <= t_viaje[0] * 95, "(%d → %d ticks)" % [t_viaje[0], t_viaje[1]])
	# Formación de 12 por el camino (la formación es más ancha que la banda).
	var t_grupo := []
	for con in [false, true]:
		r = _con_camino(con)
		s = r[0]
		o = r[1]
		y0 = r[2]
		var ids := []
		for k in 12:
			ids.append(s.spawn_unit("guerrero", 0, (o.x + 3 + k % 3) * P + P / 2, (y0 - 1 + k / 3) * P + P / 2).id)
		t_grupo.append(_correr(s, ids, (o.x + 5 + LARGO - 1) * P + P / 2, y0 * P + P / 2, false))
		s.soltar()
	check("camino: una formación de 12 marcha más rápido por el camino", t_grupo[0] > 0 and t_grupo[1] > 0 and t_grupo[1] * 100 <= t_grupo[0] * 88, "(%d → %d ticks)" % [t_grupo[0], t_grupo[1]])
	# Romperlo: no es blanco automático; con orden directa, sí. Dañado a la mitad, corta el paso.
	r = _con_camino()
	s = r[0]
	o = r[1]
	y0 = r[2]
	var corte := int(s.dp(0).mod("caminos")["corte_pct"])
	var tramo: SimEntity = s.by_id[s.map.occupant(o.x + 15, y0)]
	var mal := s.spawn_unit("guerrero", 1, (o.x + 15) * P + P / 2, (y0 + 1) * P + P / 2)
	for t in 200:
		s.step()
	check("camino: el enemigo no lo rompe solo (sin_blanco_automatico)", tramo.hp == tramo.hp_max, "(%d/%d tras 20 s)" % [tramo.hp, tramo.hp_max])
	var vecino := y0 * s.map.n + o.x + 16 # la casilla de al lado, sobre el camino
	var b_sano := s.map.road_bonus_at(vecino, 0)
	s.push_command({"t": "target", "player": 1, "ids": [mal.id], "target": tramo.id})
	var t_corte := -1
	var tk := -1
	for t in 1500:
		s.step()
		if t_corte < 0 and s.map.road_bonus_at(vecino, 0) == 0:
			t_corte = t
		if not tramo.alive:
			tk = t
			break
	check("camino: dañado bajo el %d %% de vida, corta el paso rápido alrededor" % corte, t_corte > 0 and b_sano > 0 and (tk < 0 or t_corte < tk), "(a los %d s; bono %d %% → 0)" % [t_corte / 10, b_sano])
	check("camino: con orden directa se rompe un tramo", tk > 0, "(%d s con un guerrero)" % (tk / 10))
	var idx := y0 * s.map.n + o.x + 15
	check("camino: el destruido deja escombro, que sigue cortando", s.map.road[idx] == 0 and s.map.road_broken[idx] != 0 and s.map.road_bonus_at(vecino, 0) == 0)
	# Rehacer el tramo limpia el escombro y vuelve el paso rápido.
	s.remove_quietly(mal)
	s.spawn_building("camino", 0, o.x + 15, y0, true)
	for t in 12:
		s.step()
	check("camino: rehecho, vuelve a acelerar", s.map.road_broken[idx] == 0 and s.map.road_bonus_at(vecino, 0) == b_sano, "(%d %%)" % s.map.road_bonus_at(vecino, 0))
	# Reparar: un tramo dañado, el aldeano lo repara y el paso vuelve.
	var t2: SimEntity = s.by_id[s.map.occupant(o.x + 20, y0)]
	t2.hp = t2.hp_max / 4
	for t in 12:
		s.step()
	var testigo2 := s.spawn_unit("guerrero", 0, (o.x + 21) * P + P / 2, y0 * P + P / 2)
	var v_roto := s.mods.speed(testigo2)
	s.players[0]["res"]["mita"] = 200
	s.players[0]["res"]["madera"] = 500
	var rep := s.spawn_unit("aldeano", 0, (o.x + 20) * P + P / 2, (y0 + 1) * P + P / 2)
	s.push_command({"t": "target", "player": 0, "ids": [rep.id], "target": t2.id})
	for t in 400:
		s.step()
	check("camino: un runa repara el tramo roto y vuelve el paso rápido", t2.hp == t2.hp_max and v_roto == testigo2.speed and s.mods.speed(testigo2) > testigo2.speed, "(vida %d/%d; %d → %d)" % [t2.hp, t2.hp_max, v_roto, s.mods.speed(testigo2)])
	s.soltar()
	# Conexión a la capital: lo unido por camino produce más rápido.
	s = _sim(["tawantinsuyu", "mapuches"], 77)
	o = _franja(s, 30, 10)
	for e in s.owned(0):
		e.capital = false
	var cap := s.spawn_building("centro", 0, o.x, o.y, true)
	cap.capital = true
	var cw: int = cap.w
	for i in 8:
		s.spawn_building("camino", 0, o.x + cw + i, o.y + 1, true)
	var unido := s.spawn_building("cuartel", 0, o.x + cw + 8, o.y, true)
	var suelto_b := s.spawn_building("cuartel", 0, o.x + cw + 16, o.y, true)
	for t in 60:
		s.step()
	var bono := int(s.dp(0).mod("caminos")["bono_conectado_pct"])
	check("camino: el cuartel unido a la capital produce +%d %%" % bono, s.mods.production_pct(unido) == 100 + bono and s.mods.production_pct(suelto_b) == 100, "(unido %d, suelto %d)" % [s.mods.production_pct(unido), s.mods.production_pct(suelto_b)])
	s.soltar()


# ---------------------------------------------------------------- Mit'a

func _mita() -> void:
	print("--- Mit'a y tejido (Tawantinsuyu) ---")
	var s := _sim(["tawantinsuyu", "mapuches"])
	var o := _franja(s, 20, 10)
	var rp: Dictionary = s.dp(0).mod("recurso_propio")
	for k in 10:
		s.spawn_unit("aldeano", 0, (o.x + k) * P + P / 2, (o.y + 8) * P + P / 2)
	s.players[0]["res"]["mita"] = 0
	for t in 600:
		s.step()
	var got := int(s.players[0]["res"]["mita"])
	var esperado := 10 * int((rp["por_aldeano_por_edad"] as Array)[0])
	check("mit'a: %d por aldeano por minuto en la I" % int((rp["por_aldeano_por_edad"] as Array)[0]), absi(got - esperado) <= 2, "(10 aldeanos, 1 min: %d)" % got)
	s.players[0]["res"]["mita"] = 5000
	s.step()
	for t in 10:
		s.step()
	check("mit'a: tiene tope (%d + %d por centro y %d por qollqa)" % [int(rp["tope"]), int(rp["tope_por_edificio"]["centro"]), int(rp["tope_por_edificio"]["qollqa"])], int(s.players[0]["res"]["mita"]) <= int(rp["tope"]) + 200, "(%d)" % int(s.players[0]["res"]["mita"]))
	# Taller de tejido: 30 de mit'a por minuto → 22 de riqueza.
	var taller := s.spawn_building("taller_tejido", 0, o.x + 2, o.y + 2, true)
	var conv: Dictionary = taller.def["conversion"]
	s.players[0]["res"]["mita"] = 100
	var riq0 := int(s.players[0]["res"]["riqueza"])
	for t in 600:
		s.step()
	var riq := int(s.players[0]["res"]["riqueza"]) - riq0
	check("taller de tejido: %d de mit'a por minuto dan %d de riqueza" % [int(conv["consume_min"]), int(conv["da"]["riqueza"])], absi(riq - int(conv["da"]["riqueza"])) <= 3, "(%d de riqueza en 1 min)" % riq)
	s.soltar()


# ---------------------------------------------------------------- Fama

func _fama() -> void:
	print("--- Fama (Palmares) ---")
	var s := _sim(["palmares", "mapuches"])
	var o := _franja(s, 20, 10)
	var cfg: Dictionary = s.dp(0).mod("recurso_propio")
	var c := s.spawn_building("centro", 0, o.x, o.y, true)
	c.capital = true
	s.players[0]["res"]["fama"] = 0
	for t in 600:
		s.step()
	var por_min := int(cfg.get("por_edificio", {}).get("centro", 0)) + 2 # la casa lejana suma la suya
	var got := int(s.players[0]["res"]["fama"])
	check("fama: el centro da %d por minuto" % int(cfg["por_edificio"]["centro"]), absi(got - por_min) <= 3, "(1 min: %d)" % got)
	s.soltar()


# ---------------------------------------------------------------- Mapuches

func _mapuches() -> void:
	print("--- Mapuches ---")
	var s := _sim(["mapuches", "guaranies"])
	var o := _franja(s, 24, 12)
	var ruka := s.spawn_building("casa", 0, o.x + 2, o.y + 2, true)
	var deps: Array = ruka.def.get("deposito", [])
	for k in ["alimento", "madera", "piedra", "riqueza"]:
		var d := s.nearest_dropoff(0, k, (o.x + 3) * P, (o.y + 6) * P)
		check("ruka: recibe %s" % k, d == ruka, "(depósito: %s)" % ("ruka" if d == ruka else (d.type if d != null else "ninguno")))
	check("ruka: refugia (guarnición %d)" % int(ruka.def.get("guarnicion", 0)), int(ruka.def.get("guarnicion", 0)) > 0 and deps.size() == 4)
	# Relevo: fuera de combate 6 s, sana 5 % por segundo.
	var rel: Dictionary = s.dp(0).mod("relevo")
	var g := s.spawn_unit("guerrero", 0, (o.x + 12) * P, (o.y + 8) * P)
	g.hp = g.hp_max / 2
	g.last_combat = s.tick
	for t in 100:
		s.step()
	var ganado := g.hp - g.hp_max / 2
	var esperado := g.hp_max * int(rel["pct_por_seg"]) / 100 * (10 - int(rel["espera_ms"]) / 1000)
	check("relevo: tras %d s fuera de combate sana %d %% por segundo" % [int(rel["espera_ms"]) / 1000, int(rel["pct_por_seg"])], ganado >= esperado * 7 / 10 and ganado <= esperado * 14 / 10, "(10 s: +%d de vida, esperado ~%d)" % [ganado, esperado])
	# Lof: cada lof encarece el siguiente.
	var c0 := int(s.build_cost(0, "lof").get("madera", 0))
	s.spawn_building("lof", 0, o.x + 16, o.y + 2, true)
	var c1 := int(s.build_cost(0, "lof").get("madera", 0))
	check("lof: cada uno encarece el siguiente (+%d %%)" % int(s.dp(0).mod("lof").get("costo_sube_pct", 45)) if s.dp(0).has_mod("lof") else "lof: cada uno encarece el siguiente", c1 > c0, "(%d → %d de madera)" % [c0, c1])
	# Arreo: el golpe a la casa enemiga trae cabezas de ganado.
	s.players[0]["age"] = 2
	s.players[1]["age"] = 2
	var casa := s.spawn_building("casa", 1, o.x + 8, o.y + 8, true)
	var j := s.spawn_unit("guerrero", 0, (o.x + 7) * P, (o.y + 8) * P + P / 2)
	s.push_command({"t": "target", "player": 0, "ids": [j.id], "target": casa.id})
	var cabezas := 0
	for t in 600:
		s.step()
	for e in s.owned(0):
		if e.alive and e.type == "cabeza":
			cabezas += 1
	check("arreo: atacar una casa enemiga trae ganado", cabezas >= 1, "(%d cabezas en 60 s)" % cabezas)
	s.soltar()


# ---------------------------------------------------------------- Guaraníes

func _guaranies() -> void:
	print("--- Guaraníes ---")
	var s := _sim(["guaranies", "etiopia"])
	var o := _franja(s, 24, 12)
	var sig: Dictionary = s.dp(0).mod("sigilo")
	s.spawn_resource("arbol", o.x + 5, o.y + 5)
	var g := s.spawn_unit("guerrero", 0, (o.x + 6) * P + P / 2, (o.y + 5) * P + P / 2)
	var lejos := s.spawn_unit("guerrero", 1, (o.x + 6) * P + P / 2 + int(sig["radio_deteccion"]) + 1500, (o.y + 5) * P + P / 2)
	s._rebuild_hashes()
	check("sigilo: junto a un árbol, oculto", s.mods.is_hidden_now(g))
	var visto := s.find_enemy(lejos, 8000, false)
	check("sigilo: el enemigo fuera de %d no lo elige" % int(sig["radio_deteccion"]), visto != g, "(elige: %s)" % ("al oculto" if visto == g else "otro o nadie"))
	g.last_combat = -1000
	var d := s.mods.damage(g, lejos, 100)
	check("emboscada: el primer golpe desde el monte pega +%d %%" % int(sig["emboscada_pct"]), d == 100 + int(sig["emboscada_pct"]), "(100 → %d)" % d)
	# Obra colectiva: cada constructor de más suma.
	var oc := int(s.dp(0).mod("obra_colectiva")["pct_por_constructor"])
	var b := s.spawn_building("casa", 0, o.x + 14, o.y + 2, false)
	var paso1 := s.mods.build_step(b, 1)
	var paso4 := s.mods.build_step(b, 4) * 4
	var b2 := s.spawn_building("casa", 1, o.x + 18, o.y + 2, false)
	var com4 := s.mods.build_step(b2, 4) * 4
	check("obra colectiva: 4 constructores rinden %d %% más que en los demás pueblos" % (oc * 3), absi(paso4 - com4 * (100 + oc * 3) / 100) <= 4 and paso4 > com4, "(4 juntos: ×%d %% guaraní, ×%d %% común)" % [paso4 * 100 / paso1, com4 * 100 / paso1])
	s.soltar()


# ---------------------------------------------------------------- Etiopía

func _etiopia() -> void:
	print("--- Etiopía ---")
	var s := _sim(["etiopia", "mapuches"])
	var o := _franja(s, 20, 10)
	var pct := int(s.dp(0).mod("defensa_altura")["pct"])
	var arriba := s.spawn_unit("guerrero", 0, (o.x + 5) * P + P / 2, (o.y + 5) * P + P / 2)
	var abajo := s.spawn_unit("guerrero", 1, (o.x + 6) * P + P / 2, (o.y + 5) * P + P / 2)
	var llano := s.mods.damage(abajo, arriba, 100)
	s.map.height[(o.y + 5) * s.map.n + o.x + 5] = s.map.h_at(o.x + 6, o.y + 5) + 1
	var cuesta := s.mods.damage(abajo, arriba, 100)
	check("defensa de altura: desde abajo pegan %d %% menos" % pct, llano == 100 and cuesta == 100 - pct, "(llano %d, cuesta arriba %d)" % [llano, cuesta])
	s.soltar()


# ---------------------------------------------------------------- Comunes

func _comunes() -> void:
	print("--- Comunes ---")
	var s := _sim(["etiopia", "mapuches"])
	var o := _franja(s, 20, 12)
	check("hay una franja libre para las pruebas", o.x >= 0)
	s.players[0]["age"] = 2
	s.players[1]["age"] = 2
	# Defensa del centro: dos flechas propias y una por alojado, con tope.
	var c := s.spawn_building("centro", 0, o.x + 2, o.y + 2, true)
	var v0 := s.volley_shots(c)
	var ids := []
	for k in 6:
		ids.append(s.spawn_unit("aldeano", 0, (o.x + 1) * P, (o.y + 8 + k % 2) * P).id)
	s.push_command({"t": "garrison", "player": 0, "ids": ids, "building": c.id})
	for t in 80:
		s.step()
	var v1 := s.volley_shots(c)
	check("defensa del centro: una flecha más por alojado", c.garrison.size() == 6 and v1 == v0 + 6, "(%d flechas → %d con %d adentro)" % [v0, v1, c.garrison.size()])
	# Boleadoras: frenan al blanco.
	var s2 := _sim(["tawantinsuyu", "mapuches"])
	var o2 := _franja(s2, 20, 10)
	s2.players[0]["age"] = 3
	var bol := s2.spawn_unit("boleador", 0, (o2.x + 2) * P, (o2.y + 5) * P)
	var foe := s2.spawn_unit("guerrero", 1, (o2.x + 5) * P, (o2.y + 5) * P)
	var sp0 := s2.mods.speed(foe)
	s2._hit(bol, foe)
	s2.tick += s2.shell_ticks(bol) + 1
	s2._land_shells()
	var fr := int(s2.data.reglas["movimiento"]["frenado_pct"])
	check("boleadoras: el blanco anda al %d %%" % fr, s2.mods.speed(foe) == sp0 * fr / 100, "(%d → %d)" % [sp0, s2.mods.speed(foe)])
	# Galgas: en el llano, la mitad.
	var gal := s2.spawn_unit("galgueros", 0, (o2.x + 2) * P, (o2.y + 7) * P)
	var llano := s2.mods.damage(gal, foe, 100)
	check("galgas: en el llano pegan %d %%" % int(gal.def["galga"]["llano_pct"]), llano == int(gal.def["galga"]["llano_pct"]), "(%d)" % llano)
	# Carga del jinete de Manco: lista tras correr; el lancero plantado la anula.
	var jm := s2.spawn_unit("jinete_manco", 0, (o2.x + 9) * P, (o2.y + 2) * P)
	jm.carga_d = 99999
	jm.last_combat = -100000
	var extra := s2.carga.golpe(jm, foe)
	check("carga: el golpe de la carga suma +%d" % int(jm.def["carga_monta"]["extra"]), extra == int(jm.def["carga_monta"]["extra"]) and foe.slow_until > s2.tick, "(+%d y frena)" % extra)
	var lan := s2.spawn_unit("lancero", 1, (o2.x + 10) * P, (o2.y + 2) * P)
	jm.carga_d = 99999
	jm.last_combat = -100000
	var hp_j := jm.hp
	check("carga: el lancero plantado la anula y devuelve el golpe", s2.carga.golpe(jm, lan) == 0 and jm.hp < hp_j, "(jinete %d → %d)" % [hp_j, jm.hp])
	s2.soltar()
	# Sitio sagrado: el guía lo toma en la II.
	var s3 := Sim.new(5, 2, null, {"civs": ["guaranies", "mapuches"], "terreno": "llano", "sin_animales": true})
	var sitios := s3.sacred_sites()
	if sitios.is_empty():
		check("sitio sagrado: hay sitios en el mapa", false)
	else:
		var st: SimEntity = sitios[0]
		s3.players[0]["age"] = 2
		var guia_t := "guia" if s3.dp(0).unidades.has("guia") else "aldeano"
		var gu := s3.spawn_unit(guia_t, 0, st.x + 500, st.y + 500)
		for t in 200:
			s3.step()
		check("sitio sagrado: el guía lo toma en la II", st.holder == 0 and gu.alive, "(dueño %d tras 20 s)" % st.holder)
	s3.soltar()
	s.soltar()


# ---------------------------------------------------------------- Recolección

func _recoleccion() -> void:
	print("--- Recolección ---")
	# Riego en la roza guaraní (antes no hacía nada: la roza tiene tasa propia).
	var rinde := []
	for con in [false, true]:
		var s := _sim(["guaranies", "mapuches"])
		var o := _franja(s, 14, 10)
		var cap := s.spawn_building("centro", 0, o.x, o.y, true)
		cap.capital = true
		var gr := s.spawn_building("granja", 0, o.x + cap.w + 1, o.y, true)
		if con:
			s._finish_tech(0, "riego")
		var a := s.spawn_unit("aldeano", 0, (o.x + cap.w + 1) * P, (o.y + 3) * P)
		s.push_command({"t": "target", "player": 0, "ids": [a.id], "target": gr.id})
		var al0 := int(s.players[0]["res"]["alimento"])
		for t in 1200:
			s.step()
		rinde.append(int(s.players[0]["res"]["alimento"]) - al0 + a.carry)
		s.soltar()
	check("riego: también rinde en la roza guaraní", rinde[1] * 100 >= rinde[0] * 112, "(2 min: %d → %d de alimento)" % [rinde[0], rinde[1]])
	# «Toda la recolección» (tasa *): también la caza.
	var s2 := _sim(["palmares", "mapuches"])
	s2._apply_effects(0, [{"tipo": "tasa", "recurso": "*", "pct": 25}])
	check("tasa «*»: llega a la carne y a la yerba", s2.mod(0, "tasa:carne") == 25 and s2.mod(0, "tasa:yerba") == 25, "(carne %d, yerba %d)" % [s2.mod(0, "tasa:carne"), s2.mod(0, "tasa:yerba")])
	s2.soltar()


# ---------------------------------------------------------------- Hitos: diseño contra datos

func _hitos_diseno() -> void:
	print("--- Hitos: lo que el diseño promete (C-146 a) ---")
	# Iglesia (Etiopía, II): aloja 10.
	var s := _sim(["etiopia", "palmares"])
	var o := _franja(s, 20, 10)
	s.players[0]["age"] = 1
	var ig := s.spawn_building("iglesia", 0, o.x, o.y, false)
	s._complete(ig)
	check("Iglesia: aloja 10 (refugio)", s.garrison_cap(ig) == 10 and not ig.def.has("ataque"), "(guarnición %d)" % s.garrison_cap(ig))
	# Remonta (Etiopía, II): jinetes más rápidos.
	var jn := s.spawn_unit("guerrero", 0, (o.x + 8) * P, (o.y + 8) * P)
	var gs := s.spawn_unit("guerrero_gasa", 0, (o.x + 9) * P, (o.y + 8) * P) if s.dp(0).unidades.has("guerrero_gasa") else null
	var v0 := jn.speed
	var vg0 := gs.speed if gs != null else 0
	var rm := s.spawn_building("remonta", 0, o.x + 6, o.y, false)
	s.players[0]["age"] = 1
	s._complete(rm)
	check("Remonta: el jinete noble +10 % de velocidad (la infantería no)", jn.speed == v0 * 110 / 100 and (gs == null or gs.speed == vg0), "(%d → %d)" % [v0, jn.speed])
	# Mocambo de guerra (Palmares, II): +1 de ataque a la tropa.
	var g := s.spawn_unit("guerrero", 1, (o.x + 10) * P, (o.y + 8) * P)
	var a0 := s.effective_attack(g)
	var mg := s.spawn_building("mocambo_guerra", 1, o.x + 12, o.y, false)
	s.players[1]["age"] = 1
	s._complete(mg)
	check("Mocambo de guerra: +1 de ataque", s.effective_attack(g) == a0 + 1, "(%d → %d)" % [a0, s.effective_attack(g)])
	s.soltar()
	# Qollqa: la leva casi al instante.
	var s2 := _sim(["tawantinsuyu", "mapuches"])
	var o2 := _franja(s2, 20, 10)
	s2.players[0]["pob_extra"] = 50
	s2.players[0]["res"]["mita"] = 200
	s2.players[0]["res"]["alimento"] = 500
	var c2 := s2.spawn_building("centro", 0, o2.x + 10, o2.y, true)
	c2.capital = true
	var q := s2.spawn_building("qollqa", 0, o2.x, o2.y, true)
	s2.step()
	s2._cmd_train(0, q.id, "awqa", true)
	var t_leva := -1
	for t in 80:
		s2.step()
		var n_awqa := 0
		for e in s2.owned(0):
			if e.alive and e.type == "awqa":
				n_awqa += 1
		if n_awqa > 0:
			t_leva = t + 1
			break
	check("Qollqa: la awqa sale casi al instante (≤ 1 s)", t_leva > 0 and t_leva <= 10, "(%d ticks; en el cuartel serían %d)" % [t_leva, int(s2.dp(0).unidades["awqa"]["tiempo_ms"]) / s2.tick_ms])
	s2.soltar()


func _finalize() -> void:
	Sim.soltar_todas()

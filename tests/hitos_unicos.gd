extends SceneTree
## --- proceso/87 --- Los 36 hitos únicos (docs/diseno/31-hitos-unicos.md): cada uno hace lo que dice.
## Por pueblo y hito: terminarlo, que sus efectos entren, que entrene lo que dice (y más rápido con
## `entrena_pct`), que traiga gente sola (`genera`), que el aura de producción acelere, que los dos
## de cada edad tengan estrategias distintas y que la IA elija los dos según el azar y el estilo.
##   godot --headless --path . -s tests/hitos_unicos.gd

const CIVS := ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
var fallas: Array[String] = []


func _check(name: String, ok: bool, detail: String = "") -> void:
	print("%s %s %s" % ["OK   " if ok else "FALLO", name, detail])
	if not ok:
		fallas.append(name)


func _spot(s: Sim, type: String, at: Vector2i) -> Vector2i:
	for r in range(5, 30):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if s.can_place(type, at.x + dx, at.y + dy, 0):
					return Vector2i(at.x + dx, at.y + dy)
	return Vector2i(-1, -1)


func _init() -> void:
	for civ in CIVS:
		_civ(civ)
	_ia()
	_texto()
	print("\nFALLAS: %d" % fallas.size())
	for f in fallas:
		print("  " + f)
	quit(1 if not fallas.is_empty() else 0)


func _civ(civ: String) -> void:
	var probe := Sim.new(31, 2, null, {"civs": [civ, "mapuches" if civ != "mapuches" else "guaranies"], "terreno": "llano"})
	var pares: Array = probe.dp(0).hitos
	probe.soltar()
	_check("%s: tres pares de hitos" % civ, pares.size() == 3)
	var plans := {}
	for i in pares.size():
		var par: Array = pares[i]
		var e0 := String(probe.dp(0).edificios[par[0]].get("estrategia", ""))
		var e1 := String(probe.dp(0).edificios[par[1]].get("estrategia", ""))
		_check("%s %s: estrategias distintas (%s / %s)" % [civ, Sim._roman(i + 2), e0, e1], e0 != "" and e1 != "" and e0 != e1)
		var ejes := [String(probe.dp(0).edificios[par[0]]["eje"]), String(probe.dp(0).edificios[par[1]]["eje"])]
		_check("%s %s: uno de economía y uno militar (teclas Z y X)" % [civ, Sim._roman(i + 2)], ejes.has("economia") and ejes.has("militar"))
		for k: String in par:
			plans[k] = i
			_hito(civ, k, i + 2)


## Un hito terminado en una partida sin IA, con recursos de sobra y en la edad de antes.
func _hito(civ: String, key: String, dest_age: int) -> void:
	var s := Sim.new(32, 2, null, {"civs": [civ, "mapuches" if civ != "mapuches" else "guaranies"], "terreno": "llano"})
	var p: Dictionary = s.players[0]
	p["age"] = dest_age - 1
	p["pob_extra"] = 150
	for k in p["res"]:
		p["res"][k] = 50000
	var def: Dictionary = s.dp(0).edificios[key]
	var at := _spot(s, key, s.bases[0])
	if at.x < 0:
		_check("%s/%s: hay lugar" % [civ, key], false)
		s.soltar()
		return
	var b := s.spawn_building(key, 0, at.x, at.y, false)
	var mods_before: Dictionary = (p["mods"] as Dictionary).duplicate()
	s._complete(b)
	_check("%s/%s: lleva a la edad %s" % [civ, key, Sim._roman(dest_age)], int(p["age"]) == dest_age)
	var efs: Array = def.get("efectos", [])
	var changed: bool = p["mods"] != mods_before or efs.is_empty() or p.has("aura_combate") or p.has("renta_tipos")
	_check("%s/%s: sus efectos entran" % [civ, key], changed)
	_check("%s/%s: tiene texto" % [civ, key], String(def.get("desc", "")).length() > 40)
	var role := def.has("produce") or def.has("genera") or def.has("aura") or def.has("guarnicion") or def.has("renta") or def.has("conversion") or def.has("capital_fija") or def.has("cria_ms") or not efs.is_empty()
	_check("%s/%s: hace algo propio como edificio o efecto" % [civ, key], role)
	# Entrena lo que dice.
	for u in def.get("produce", []):
		if not s.dp(0).unidades.has(u):
			_check("%s/%s: la unidad %s existe" % [civ, key, u], false)
			continue
		if int(s.dp(0).unidades[u].get("edad_min", 1)) > dest_age:
			continue
		p["pop_cap"] = 200
		var ok := s._cmd_train(0, b.id, u, true)
		_check("%s/%s: entrena %s" % [civ, key, u], ok, s.train_block(0, b, u) if s.has_method("train_block") and not ok else "")
		b.queue.clear()
		b.queue_paid.clear()
		b.queue_progress = 0
	# Más rápido con entrena_pct: un tick avanza más que tick_ms.
	if int(def.get("entrena_pct", 0)) > 0 and not (def.get("produce", []) as Array).is_empty():
		var u0: String = def["produce"][0]
		if s._cmd_train(0, b.id, u0, true):
			s.step()
			_check("%s/%s: entrena %d %% más rápido" % [civ, key, int(def["entrena_pct"])], b.queue_progress > s.tick_ms, "%d en un tick de %d" % [b.queue_progress, s.tick_ms])
			b.queue.clear()
			b.queue_paid.clear()
			b.queue_progress = 0
	# Trae gente sola.
	if def.has("genera"):
		var g: Dictionary = def["genera"]
		var before := 0
		for e in s.owned(0):
			if e.alive and e.type == String(g["unidad"]):
				before += 1
		for t in int(g["cada_ms"]) / s.tick_ms + 3:
			s.step()
		var after := 0
		for e in s.owned(0):
			if e.alive and e.type == String(g["unidad"]):
				after += 1
		_check("%s/%s: cada %d s llega %s" % [civ, key, int(g["cada_ms"]) / 1000, g["unidad"]], after > before, "%d → %d" % [before, after])
	s.soltar()


## La IA elige los dos de cada par: sin estilo, en partidas con distinta semilla; con estilo, el suyo.
func _ia() -> void:
	var seen := {}
	for seed in 24:
		var s := Sim.new(100 + seed, 2, null, {"civs": ["etiopia", "ayutthaya"], "terreno": "llano"})
		s.ais = [SimAI.new(s, 0), SimAI.new(s, 1)]
		for pid in 2:
			s.ais[pid]._n_vill = 50 # con economía hecha: solo el azar
			for age in [1, 2, 3]:
				s.players[pid]["age"] = age
				var k: String = s.ais[pid]._hito_type(s.players[pid])
				seen[k] = int(seen.get(k, 0)) + 1
		s.soltar()
	var low := 0
	for civ in ["etiopia", "ayutthaya"]:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/civs/%s.json" % civ))
		for par: Array in d["hitos"]:
			for k: String in par:
				if int(seen.get(k, 0)) * 100 / 24 < 25:
					low += 1
	_check("IA sin estilo: cada hito se elige al menos el 25 %", low == 0, str(seen))
	# Con estilo: el boom va a la economía y el rush a la guerra.
	var boom := 0
	var rush := 0
	for seed in 12:
		var s := Sim.new(200 + seed, 2, null, {"civs": ["guaranies", "palmares"], "terreno": "llano"})
		var a0 := SimAI.new(s, 0)
		a0.set_style("boom")
		var a1 := SimAI.new(s, 1)
		a1.set_style("rush")
		s.ais = [a0, a1]
		a0._n_vill = 50
		a1._n_vill = 50
		for age in [1, 2, 3]:
			s.players[0]["age"] = age
			s.players[1]["age"] = age
			if String(s.dp(0).edificios[a0._hito_type(s.players[0])].get("eje", "")) == "economia":
				boom += 1
			if String(s.dp(1).edificios[a1._hito_type(s.players[1])].get("eje", "")) == "militar":
				rush += 1
		s.soltar()
	_check("IA boom: casi siempre el hito del eje económico", boom * 100 / 36 >= 70, "%d de 36" % boom)
	_check("IA rush: casi siempre el hito del eje militar", rush * 100 / 36 >= 70, "%d de 36" % rush)


## El texto de la tarjeta dice el papel del hito (sin pantalla: solo los datos que lee).
func _texto() -> void:
	var n := 0
	for civ in CIVS:
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/civs/%s.json" % civ))
		for par: Array in d["hitos"]:
			for k: String in par:
				if d["edificios_nuevos"][k].has("estrategia"):
					n += 1
	_check("Los 36 hitos declaran su estrategia", n == 36, "%d" % n)


func _finalize() -> void:
	Sim.soltar_todas()

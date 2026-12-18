extends SceneTree
## Cada tipo de mapa con IA contra IA: que nadie se trabe por falta de llano o de paso (docs/10).
## Uso: godot --headless --path . -s tests/mapas_smoke.gd -- --minutes=20 [--jugadores=6] [--telemetria=carpeta]

func _init() -> void:
	var minutes := 20
	var np := 2
	var tele_dir := ""
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		if kv[0] == "minutes":
			minutes = int(kv[1])
		elif kv[0] == "jugadores":
			np = int(kv[1])
		elif kv[0] == "telemetria":
			tele_dir = kv[1]
	var data := SimData.load_default()
	var civs: Array = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
	var k := 0
	var fails := 0
	# --- megaazar (proceso/123) --- los dos Megaazar al final: así los demás mapas siguen con la
	# misma semilla y los mismos pueblos que antes.
	var ts: Array = (data.reglas["terrenos"] as Dictionary).keys().filter(func(k: String) -> bool: return not data.reglas["terrenos"][k].has("megaazar"))
	ts.append_array((data.reglas["terrenos"] as Dictionary).keys().filter(func(k: String) -> bool: return data.reglas["terrenos"][k].has("megaazar")))
	for t in ts:
		var pair: Array = [civs[k % civs.size()], civs[(k + 3) % civs.size()]]
		for i in range(2, np):
			pair.append(civs[(k + i * 2 + 1) % civs.size()])
		k += 1
		var s := Sim.new(500 + k * 13, np, null, {"civs": pair, "terreno": t})
		for pid in np:
			s.ais.append(SimAI.new(s, pid))
		while s.tick < minutes * 600 and not s.game_over:
			var t0 := Time.get_ticks_usec()
			s.step()
			var us := Time.get_ticks_usec() - t0
			if us > 25000:
				s.tele.add(s.tick, "tick_lento", -1, -1, -1, {"ms": us / 1000}, "tl", 50)
		if tele_dir != "":
			s.tele.save("%s/%s-%dj-%d.jsonl" % [tele_dir, t, np, 500 + k * 13], s.tele.header(s, 500 + k * 13, {"civs": pair}))
		var line := "%-16s %-12s vs %-12s %5s" % [t, pair[0], pair[1], "%d:%02d" % [s.tick / 600, (s.tick / 10) % 60]]
		for pid in np:
			var p: Dictionary = s.players[pid]
			var blds := 0
			for e in s.actives:
				if e.owner == pid and e.is_building():
					blds += 1
			line += "  | edad %d pob %d edif %d" % [p["age"], p["pop"], blds]
			# Una IA trabada no pasa de la edad I ni levanta una aldea en todo ese tiempo.
			if not s.game_over and not p.get("defeated", false) and (int(p["age"]) < 2 or blds < 6):
				fails += 1
				line += " ⚠"
		if s.game_over:
			line += "  ganó " + str(pair[s.winner])
		print(line)
		s.soltar() # --- proceso/104 --- una partida jugada por terreno: sin esto quedan todas vivas (1 GB)
	print("MAPAS: ", "OK" if fails == 0 else "%d jugadores trabados" % fails)
	quit()


## Al salir se sueltan las partidas creadas (ciclos de referencias; proceso/24, paso 6e).
func _finalize() -> void:
	Sim.soltar_todas()

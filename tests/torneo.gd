extends SceneTree
## Torneo de balance: todas contra todas, IA contra IA, con varias semillas (docs/08, "Pruebas").
## Uso: godot --headless --path . -s tests/torneo.gd -- --minutes=30 --seeds=2 [--telemetria=carpeta] [--parte=i/n] [--civ=clave]
## --civ: solo los cruces de esa civilización (medición dirigida; proceso/51)
## --- proceso/96 --- [--terreno=llano,rio] [--bioma=x] [--registro=f.jsonl]: tipo de mapa (con varios, cada
## partida se juega en cada uno), bioma (opts.bioma) y el registro de cada partida (tools/diversidad.gd).
## --- proceso/97 --- [--sin=antorcha,carga,...]: juega sin esas claves de reglas.json (el «antes» de una etapa).

const Diversidad := preload("res://tools/diversidad.gd")

func _init() -> void:
	var minutes := 30
	var seeds := 2
	var tele_dir := ""
	var part := 0
	var parts := 1
	var only := ""
	var terrs: Array = [""]
	var bioma := ""
	var reg_path := ""
	var sin_reglas: Array = [] # --- proceso/97 ---
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		if kv[0] == "minutes":
			minutes = int(kv[1])
		elif kv[0] == "seeds":
			seeds = int(kv[1])
		elif kv[0] == "telemetria":
			tele_dir = kv[1]
		elif kv[0] == "civ":
			only = kv[1]
		elif kv[0] == "terreno":
			terrs = Array(kv[1].split(",", false))
		elif kv[0] == "bioma":
			bioma = kv[1]
		elif kv[0] == "registro":
			reg_path = kv[1]
		elif kv[0] == "sin": # --- proceso/97 --- jugar sin esas reglas (para medir antes y después)
			sin_reglas = kv[1].split(",")
		elif kv[0] == "parte":
			part = int(kv[1].split("/")[0])
			parts = int(kv[1].split("/")[1])
	var reg_file: FileAccess = FileAccess.open(reg_path, FileAccess.WRITE) if reg_path != "" else null
	var civs: Array = []
	var data := SimData.load_default()
	for k in sin_reglas:
		data.reglas.erase(k)
	for k in data.civs:
		if not data.civs[k].civ.get("solo_ia", false):
			civs.append(k)
	civs.sort()
	var wins := {}
	var played := {}
	for c in civs:
		wins[c] = 0
		played[c] = 0
	for i in civs.size():
		for j in range(i + 1, civs.size()):
			if only != "" and civs[i] != only and civs[j] != only:
				continue
			for k in seeds * terrs.size():
				var ti := k / seeds
				var terr: String = terrs[ti]
				var sd := k % seeds # sin --terreno, las mismas partidas y semillas de siempre
				# En paralelo (tools/torneo_paralelo.sh): cada proceso juega una parte de los cruces.
				var game_i := ((i * civs.size() + j) * seeds + sd) * terrs.size() + ti
				if game_i % parts != part:
					continue
				# Alterna posiciones para no favorecer un lado.
				var pair: Array = [civs[i], civs[j]] if sd % 2 == 0 else [civs[j], civs[i]]
				var sv := 1000 + i * 37 + j * 11 + sd
				var opts := {"civs": pair}
				if terr != "":
					opts["terreno"] = terr
				if bioma != "":
					opts["bioma"] = bioma
				var s := Sim.new(sv, 2, data if not sin_reglas.is_empty() else null, opts)
				s.ais = [SimAI.new(s, 0), SimAI.new(s, 1)]
				var reg = Diversidad.new(s, {"fuente": "torneo", "nivel": "normal", "semilla": sv, "civs": pair,
					"estilos": ["ia_normal", "ia_normal"], "minutos": minutes, "bioma": bioma if bioma != "" else s.terrain}) if reg_file != null else null
				while s.tick < minutes * 600 and not s.game_over:
					var t0 := Time.get_ticks_usec()
					s.step()
					if reg != null:
						reg.paso()
					var us := Time.get_ticks_usec() - t0
					if us > 25000:
						s.tele.add(s.tick, "tick_lento", -1, -1, -1, {"ms": us / 1000}, "tl", 50)
				if tele_dir != "":
					s.tele.save("%s/%s-%s-%d.jsonl" % [tele_dir, pair[0], pair[1], sv], s.tele.header(s, sv, {"civs": pair}))
				var w := "empate"
				if s.winner >= 0:
					w = pair[s.winner]
					wins[w] += 1
				else:
					# Sin ganador: gana por puntos quien tiene más población militar y edad.
					var score := []
					for pid in 2:
						var p: Dictionary = s.players[pid]
						score.append(int(p["age"]) * 1000 + int(p["pop"]) * 10 + int(p["stats"]["bajas"]))
					w = "(%s por puntos)" % pair[0 if score[0] > score[1] else 1]
				if reg != null:
					reg_file.store_line(JSON.stringify(reg.cerrar()))
					reg_file.flush()
				played[pair[0]] += 1
				played[pair[1]] += 1
				# --- proceso/87 --- los hitos que eligió cada uno (tools/hitos_resumen.py)
				var hh: Array[String] = []
				for pid in 2:
					hh.append(",".join(PackedStringArray(s.players[pid].get("hitos_hechos", []))))
				print("%-12s vs %-12s terreno=%-7s %5s  ganador: %s  edades %d-%d  hitos %s | %s" % [pair[0], pair[1], s.terrain, "%d:%02d" % [s.tick / 600, (s.tick / 10) % 60], w, s.players[0]["age"], s.players[1]["age"], hh[0], hh[1]])
	print("\nVictorias por destrucción de hitos:")
	for c in civs:
		print("  %-12s %d / %d" % [c, wins[c], played[c]])
	if reg_file != null:
		reg_file.close()
	quit()


## Al salir se sueltan las partidas creadas (ciclos de referencias; proceso/24, paso 6e).
func _finalize() -> void:
	Sim.soltar_todas()

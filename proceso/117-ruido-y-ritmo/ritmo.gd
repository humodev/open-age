extends SceneTree
## Proceso 117 (C-143 b): el ritmo de la subida a la II, partida por partida y sin torneo. Juega los 15
## cruces de la IA normal (una semilla por cruce, como tests/torneo.gd) por `--minutes` (9) y anota, por
## pueblo: cuándo pone el hito de la II, con cuántos aldeanos y cuánta tropa, cuándo llega y qué tiene al
## minuto 8. Una partida por vez (sin hilos).
##   godot --headless --path . -s proceso/117-ruido-y-ritmo/ritmo.gd -- [--minutes=9] [--terreno=pampa] [--semillas=1] [--nivel=normal]


func _init() -> void:
	var minutes := 9
	var terr := "pampa"
	var seeds := 1
	var nivel := "normal"
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		if kv[0] == "minutes":
			minutes = int(kv[1])
		elif kv[0] == "terreno":
			terr = kv[1]
		elif kv[0] == "semillas":
			seeds = int(kv[1])
		elif kv[0] == "nivel":
			nivel = kv[1]
	var data := SimData.load_default()
	var civs: Array = []
	for k in data.civs:
		if not data.civs[k].civ.get("solo_ia", false):
			civs.append(k)
	civs.sort()
	var acc := {}
	for c in civs:
		acc[c] = []
	for i in civs.size():
		for j in range(i + 1, civs.size()):
			for sd in seeds:
				var pair: Array = [civs[i], civs[j]] if sd % 2 == 0 else [civs[j], civs[i]]
				var s := Sim.new(1000 + i * 37 + j * 11 + sd, 2, null, {"civs": pair, "terreno": terr})
				s.ais = [SimAI.new(s, 0, nivel), SimAI.new(s, 1, nivel)]
				var rec := [{"click": -1, "v_click": 0, "a_click": 0, "ii": -1, "v8": 0, "a8": 0, "a5": 0, "r4": [], "g4": {}}, {"click": -1, "v_click": 0, "a_click": 0, "ii": -1, "v8": 0, "a8": 0, "a5": 0, "r4": [], "g4": {}}]
				while s.tick < minutes * 600 and not s.game_over:
					s.step()
					if s.tick % 10 != 0:
						continue
					for pid in 2:
						var r: Dictionary = rec[pid]
						var va := _count(s, pid)
						if r["click"] < 0 and s.hito_in_progress(pid) and int(s.players[pid]["age"]) == 1:
							r["click"] = s.tick / 10
							r["v_click"] = va[0]
							r["a_click"] = va[1]
						if r["ii"] < 0 and int(s.players[pid]["age"]) >= 2:
							r["ii"] = s.tick / 10
						if s.tick == 2400: # recursos y quién junta qué a las 4:00
							var res: Dictionary = s.players[pid]["res"]
							r["r4"] = [int(res["alimento"]), int(res["madera"]), int(res["riqueza"])]
							var g4 := {}
							for e in s.owned(pid):
								if e.alive and e.owner == pid and e.is_unit() and e.fn == "civil":
									g4[e.gather_kind] = int(g4.get(e.gather_kind, 0)) + 1
								elif e.alive and e.owner == pid and e.is_building():
									g4["b:" + e.type + ("" if e.built else "(obra)")] = int(g4.get("b:" + e.type + ("" if e.built else "(obra)"), 0)) + 1
							r["g4"] = g4
						if s.tick == 3000:
							r["a5"] = va[1]
						if s.tick == 4800:
							r["v8"] = va[0]
							r["a8"] = va[1]
				for pid in 2:
					acc[pair[pid]].append(rec[pid])
				s.soltar()
	print("pueblo         pone el hito  ald·tropa al poner  llega a la II  ald·tropa al 8  tropa al 5")
	var all := []
	for c in civs:
		_line(c, acc[c])
		all.append_array(acc[c])
	_line("todos", all)
	quit()


func _line(c: String, rs: Array) -> void:
	var cl: Array = []
	var vc: Array = []
	var ac: Array = []
	var ii: Array = []
	var v8: Array = []
	var a8: Array = []
	var a5: Array = []
	for r in rs:
		if r["click"] >= 0:
			cl.append(r["click"])
			vc.append(r["v_click"])
			ac.append(r["a_click"])
		if r["ii"] >= 0:
			ii.append(r["ii"])
		v8.append(r["v8"])
		a8.append(r["a8"])
		a5.append(r["a5"])
	var ra: Array = []
	var rm: Array = []
	var rr: Array = []
	var gk := {}
	for r in rs:
		if (r["r4"] as Array).size() == 3:
			ra.append(r["r4"][0])
			rm.append(r["r4"][1])
			rr.append(r["r4"][2])
		for k in r["g4"]:
			gk[k] = int(gk.get(k, 0)) + int(r["g4"][k])
	for k in gk:
		gk[k] = int(gk[k]) * 10 / maxi(1, rs.size())
	print("%-13s  %s        %s · %s             %s (%d/%d)   %s · %s         %s     a las 4:00 A/M/R %d/%d/%d  junta(x10) %s" % [c, _mm(_med(cl)), _med(vc), _med(ac), _mm(_med(ii)), ii.size(), rs.size(), _med(v8), _med(a8), _med(a5), _med(ra), _med(rm), _med(rr), str(gk)])


func _count(s: Sim, pid: int) -> Array:
	var v := 0
	var a := 0
	for e in s.owned(pid):
		if not e.alive or e.owner != pid or not e.is_unit():
			continue
		if e.fn == "civil":
			v += 1
		elif e.is_military():
			a += 1
	return [v, a]


func _med(xs: Array) -> int:
	if xs.is_empty():
		return -1
	var y := xs.duplicate()
	y.sort()
	return int(y[y.size() / 2])


func _mm(t: int) -> String:
	return "—" if t < 0 else "%d:%02d" % [t / 60, t % 60]


func _finalize() -> void:
	Sim.soltar_todas()

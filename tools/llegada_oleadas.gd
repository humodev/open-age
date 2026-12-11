extends SceneTree
## --- proceso/103 --- La llegada de las oleadas, con y sin punto de reunión (reglas.ia_escala):
## cuántos segundos pasan entre el primero y el p90 de la oleada que entra en pelea, y las bajas
## en el minuto siguiente a la primera pelea (muertos rivales / muertos de la oleada).
## Uso: godot --headless --path . -s tools/llegada_oleadas.gd -- --dificultad=normal|facil|dificil|experta
const O := SimEntity.Order

func _init() -> void:
	var dif := "normal"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dificultad="):
			dif = a.split("=")[1]
	var pairs := [["guaranies", "mapuches"], ["etiopia", "palmares"], ["ayutthaya", "tawantinsuyu"]]
	var solo := "" # --civ=clave: los cruces de ese pueblo contra los otros cinco, y se mide solo a él
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--civ="):
			solo = a.split("=")[1]
	if solo != "":
		pairs = []
		for c in ["ayutthaya", "etiopia", "guaranies", "mapuches", "palmares", "tawantinsuyu"]:
			if c != solo:
				pairs.append([solo, c])
	for on in [false, true]:
		var spreads := []
		var mine := 0
		var theirs := 0
		var waves := 0
		for sd in [1011, 1022]:
			for pr in pairs:
				var data := SimData.load_default()
				data.reglas["ia_escala"] = {"activo": on, "distancia": 14000, "radio": 5000, "llegados_pct": 80, "espera_max_ticks": 400}
				var s := Sim.new(sd, 2, data, {"civs": pr, "terreno": ["pampa", "cerro", "vados"][sd % 3]})
				s.ais = [SimAI.new(s, 0, dif), SimAI.new(s, 1, dif)]
				var track := [{}, {}] # por jugador: la oleada en curso {ids, eng: {id: tick}, t0, pt, done}
				var last := [[], []]
				while s.tick < 12000:
					s.step()
					for pid in 2:
						if solo != "" and pr[pid] != solo:
							continue
						var ai: SimAI = s.ais[pid]
						if ai._ola_ids != last[pid] and not ai._ola_ids.is_empty() and ai._ola_ids.size() >= last[pid].size() and (track[pid].is_empty() or s.tick - int(track[pid]["t0"]) > 300):
							_close(track[pid], spreads)
							track[pid] = {"ids": ai._ola_ids.duplicate(), "eng": {}, "t0": s.tick, "first": -1, "dead_own": 0, "dead_foe": 0}
							waves += 1
						last[pid] = ai._ola_ids.duplicate()
						var tr: Dictionary = track[pid]
						if tr.is_empty():
							continue
						for id in tr["ids"]:
							var u: SimEntity = s.by_id.get(id, null)
							if u != null and u.alive and not tr["eng"].has(id) and u.order == O.ATTACK and u.target >= 0:
								var t: SimEntity = s.by_id.get(u.target, null)
								if t != null and t.owner >= 0 and t.owner != pid:
									tr["eng"][id] = s.tick
									if int(tr["first"]) < 0:
										tr["first"] = s.tick
						if int(tr["first"]) >= 0 and s.tick - int(tr["first"]) <= 600:
							for ev in s.events:
								if ev.get("t", "") == "died":
									if tr["ids"].has(int(ev.get("id", -1))):
										tr["dead_own"] += 1
									elif int(ev.get("owner", -1)) == 1 - pid and int(ev.get("by", -1)) == pid:
										tr["dead_foe"] += 1
				for pid in 2:
					_close(track[pid], spreads)
				if solo != "":
					var me: int = pr.find(solo)
					_gana += 1 if s.score(me) > s.score(1 - me) else 0
					_jug += 1
				mine += _own
				theirs += _foe
				_own = 0
				_foe = 0
				s.soltar()
		spreads.sort()
		var med: int = spreads[spreads.size() / 2] if not spreads.is_empty() else -1
		var p75: int = spreads[spreads.size() * 3 / 4] if not spreads.is_empty() else -1
		print("%s reunión=%s  oleadas %d con pelea %d  dispersión de llegada (s): mediana %d · p75 %d   en el minuto siguiente: muertos rivales %d / de la oleada %d   %s" % [dif, str(on), waves, spreads.size(), med, p75, theirs, mine, ("%s adelante en puntaje al final: %d de %d" % [solo, _gana, _jug]) if solo != "" else ""])
		_gana = 0
		_jug = 0
	quit()

var _own := 0
var _gana := 0
var _jug := 0
var _foe := 0

func _close(tr: Dictionary, spreads: Array) -> void:
	if tr.is_empty() or int(tr["first"]) < 0 or (tr["eng"] as Dictionary).size() < 3:
		return
	var ts: Array = (tr["eng"] as Dictionary).values()
	ts.sort()
	var p90: int = ts[mini(ts.size() - 1, ts.size() * 9 / 10)]
	spreads.append((p90 - int(ts[0])) / 10)
	_own += int(tr["dead_own"])
	_foe += int(tr["dead_foe"])
	tr["first"] = -1

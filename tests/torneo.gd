extends SceneTree
## Torneo de balance: todas contra todas, IA contra IA, con varias semillas (docs/08, "Pruebas").
## Uso: godot --headless --path . -s tests/torneo.gd -- --seeds=2 [--minutes=30] [--tope=90] [--telemetria=carpeta] [--parte=i/n] [--civ=clave]
## --- proceso/122 (C-162 c) --- Sin --minutes (o --minutes=0) no hay reloj: la partida termina por
## conquista, sitios, maravilla o rendición, y si no, al tope de seguridad (--tope, 90 minutos), que
## se cuenta aparte («tope»). --minutes=N: el reloj de antes (al minuto N gana el de más puntos).
## [--sin_rendicion=1]: la IA no se rinde por poder (el «antes» de proceso/122).
## --civ: solo los cruces de esa civilización (medición dirigida; proceso/51)
## --- proceso/96 --- [--terreno=llano,rio] [--bioma=x] [--registro=f.jsonl]: tipo de mapa (con varios, cada
## partida se juega en cada uno), bioma (opts.bioma) y el registro de cada partida (tools/diversidad.gd).
## --- proceso/97 --- [--sin=antorcha,carga,...]: juega sin esas claves de reglas.json (el «antes» de una etapa).
## --- proceso/103 --- [--hilos=K]: K partidas a la vez en un solo proceso (las mismas partidas y semillas).

const Diversidad := preload("res://tools/diversidad.gd")

var _mutex := Mutex.new() # --- proceso/103 --- --hilos=K: K partidas a la vez en un solo proceso
var _games: Array = []
var _next := 0
var _cfg := {}
var _wins := {}
var _played := {}
var _reg_file: FileAccess = null


func _init() -> void:
	var minutes := 0 # --- proceso/122 --- sin reloj
	var tope := 90
	var sin_rend := false
	var seeds := 2
	var tele_dir := ""
	var part := 0
	var parts := 1
	var hilos := 1
	var only := ""
	var terrs: Array = [""]
	var bioma := ""
	var reg_path := ""
	var sin_reglas: Array = [] # --- proceso/97 ---
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		if kv[0] == "minutes":
			minutes = int(kv[1])
		elif kv[0] == "tope":
			tope = int(kv[1])
		elif kv[0] == "sin_rendicion":
			sin_rend = kv[1] != "0"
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
		elif kv[0] == "hilos":
			hilos = maxi(1, int(kv[1]))
		elif kv[0] == "parte":
			part = int(kv[1].split("/")[0])
			parts = int(kv[1].split("/")[1])
	_reg_file = FileAccess.open(reg_path, FileAccess.WRITE) if reg_path != "" else null
	var civs: Array = []
	var data := SimData.load_default()
	for k in sin_reglas:
		data.reglas.erase(k)
	for k in data.civs:
		if not data.civs[k].civ.get("solo_ia", false):
			civs.append(k)
	civs.sort()
	for c in civs:
		_wins[c] = 0
		_played[c] = 0
	_cfg = {"minutes": minutes, "tope": tope, "sin_rendicion": sin_rend, "tele_dir": tele_dir, "bioma": bioma, "data": data if not sin_reglas.is_empty() else null}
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
				_games.append({"pair": pair, "sv": 1000 + i * 37 + j * 11 + sd, "terr": terr})
	var threads: Array[Thread] = []
	for k in hilos:
		var th := Thread.new()
		th.start(_worker)
		threads.append(th)
	for th in threads:
		th.wait_to_finish()
	print("\nVictorias por destrucción de hitos:")
	for c in civs:
		print("  %-12s %d / %d" % [c, _wins[c], _played[c]])
	if _reg_file != null:
		_reg_file.close()
	quit()


func _worker() -> void:
	while true:
		_mutex.lock()
		var gi := _next
		_next += 1
		_mutex.unlock()
		if gi >= _games.size():
			return
		_play(_games[gi])


func _play(g: Dictionary) -> void:
	var pair: Array = g["pair"]
	var sv: int = g["sv"]
	var terr: String = g["terr"]
	var minutes: int = _cfg["minutes"]
	var limit: int = minutes if minutes > 0 else int(_cfg["tope"]) # --- proceso/122 ---
	var bioma: String = _cfg["bioma"]
	var tele_dir: String = _cfg["tele_dir"]
	var opts := {"civs": pair}
	if _cfg["sin_rendicion"]:
		opts["sin_rendicion"] = true
	if terr != "":
		opts["terreno"] = terr
	if bioma != "":
		opts["bioma"] = bioma
	_mutex.lock() # la carga de datos y el mapa, de a uno (como tools/torneo_estilos.gd)
	var s := Sim.new(sv, 2, _cfg["data"], opts)
	_mutex.unlock()
	s.ais = [SimAI.new(s, 0), SimAI.new(s, 1)]
	var reg = Diversidad.new(s, {"fuente": "torneo", "nivel": "normal", "semilla": sv, "civs": pair,
		"estilos": ["ia_normal", "ia_normal"], "minutos": limit, "reloj": minutes > 0, "bioma": bioma if bioma != "" else s.terrain}) if _reg_file != null else null
	while s.tick < limit * 600 and not s.game_over:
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
	_mutex.lock()
	if s.winner >= 0:
		w = pair[s.winner]
		_wins[w] += 1
	else:
		# Sin ganador: gana por puntos quien tiene más población militar y edad.
		var score := []
		for pid in 2:
			var p: Dictionary = s.players[pid]
			score.append(int(p["age"]) * 1000 + int(p["pop"]) * 10 + int(p["stats"]["bajas"]))
		w = "(%s por puntos%s)" % [pair[0 if score[0] > score[1] else 1], "" if minutes > 0 else ", tope"]
	if reg != null:
		_reg_file.store_line(JSON.stringify(reg.cerrar(-2, "" if minutes > 0 else "tope")))
		_reg_file.flush()
	_played[pair[0]] += 1
	_played[pair[1]] += 1
	# --- proceso/87 --- los hitos que eligió cada uno (tools/hitos_resumen.py)
	var hh: Array[String] = []
	for pid in 2:
		hh.append(",".join(PackedStringArray(s.players[pid].get("hitos_hechos", []))))
	# --- proceso/103 --- oleadas frenadas por la defensa y retiradas (SimAI; solo medición)
	var ol := "%d/%d %d/%d" % [s.ais[0].frenadas, s.ais[0].retiradas, s.ais[1].frenadas, s.ais[1].retiradas]
	var fin := s.end_reason if s.game_over else ("reloj" if minutes > 0 else "tope")
	print("%-12s vs %-12s terreno=%-7s %5s  ganador: %s (%s)  edades %d-%d  hitos %s | %s  oleadas %s" % [pair[0], pair[1], s.terrain, "%d:%02d" % [s.tick / 600, (s.tick / 10) % 60], w, fin, s.players[0]["age"], s.players[1]["age"], hh[0], hh[1], ol])
	_mutex.unlock()
	s.soltar() # --- proceso/104 --- cada partida se suelta al terminar (con hilos, cuatro vivas a la vez)


## Al salir se sueltan las partidas creadas (ciclos de referencias; proceso/24, paso 6e).
func _finalize() -> void:
	Sim.soltar_todas()

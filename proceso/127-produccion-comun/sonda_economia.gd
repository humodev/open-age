extends SceneTree
## Proceso 127: de dónde sale el ingreso de un pueblo, minuto a minuto (para la causa de R8, Etiopía).
##   godot --headless --path . -s proceso/127-produccion-comun/sonda_economia.gd -- --civ=etiopia [--rivales=a,b]
##       [--semillas=2] [--terreno=cerro,pampa] [--minutos=35]
## IA normal contra IA normal, sin reloj (como tests/torneo.gd). Por cada minuto: lo juntado por origen
## (stats.origen: recolección, motor, gult, sitios, comercio…), los aldeanos, los edificios propios que
## rinden y la tropa. Imprime la mediana por minuto de todas las partidas. Solo mide.

var _por_min := {} # minuto -> {clave: [valores]}


func _init() -> void:
	var a := {"civ": "etiopia", "rivales": "ayutthaya,palmares,mapuches,guaranies,tawantinsuyu", "semillas": "2", "terreno": "cerro,pampa", "minutos": "35"}
	for x in OS.get_cmdline_user_args():
		var kv := x.trim_prefix("--").split("=")
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var civ := str(a["civ"])
	var mins := int(a["minutos"])
	var n := 0
	for riv in str(a["rivales"]).split(","):
		for terr in str(a["terreno"]).split(","):
			for sd in int(a["semillas"]):
				var lado := sd % 2
				var pair := [civ, riv] if lado == 0 else [riv, civ]
				var s := Sim.new(1000 + sd * 31 + n, 2, null, {"civs": pair, "terreno": terr})
				s.ais = [SimAI.new(s, 0), SimAI.new(s, 1)]
				var prev := {}
				for m in mins:
					for t in 600:
						s.step()
						if s.game_over:
							break
					if s.game_over:
						break
					var book: Dictionary = s.players[lado]["stats"].get("origen", {})
					var fila := {}
					for o: String in book:
						var tot := 0
						for k in book[o]:
							tot += int(book[o][k])
						fila[o] = tot - int(prev.get(o, 0))
						prev[o] = tot
					var tipos := {}
					for e in s.actives:
						if e.owner == lado:
							tipos[e.type] = int(tipos.get(e.type, 0)) + 1
					fila["_aldeanos"] = int(tipos.get("aldeano", 0))
					fila["_gult"] = int(tipos.get("gult", 0))
					fila["_mil"] = 0
					for e in s.actives:
						if e.owner == lado and e.is_military():
							fila["_mil"] += 1
					var dm: Dictionary = _por_min.get_or_add(m + 1, {})
					for k: String in fila:
						(dm.get_or_add(k, []) as Array).append(int(fila[k]))
				print("%s vs %s en %s (semilla %d): ganador %d a los %d min" % [pair[0], pair[1], terr, sd, s.winner, s.tick / 600])
				n += 1
				s.soltar()
	var claves := {}
	for m in _por_min:
		for k in _por_min[m]:
			claves[k] = true
	var ks: Array = claves.keys()
	ks.sort()
	print("\nMediana por minuto (%s, %d partidas): %s" % [civ, n, ", ".join(ks)])
	for m in range(5, mins + 1, 5):
		if not _por_min.has(m):
			continue
		var partes: Array[String] = []
		for k: String in ks:
			var v: Array = _por_min[m].get(k, [])
			if v.is_empty():
				continue
			v.sort()
			partes.append("%s %d" % [k, int(v[v.size() / 2])])
		print("min %2d (%d): %s" % [m, (_por_min[m].get("_aldeanos", []) as Array).size(), " · ".join(partes)])
	quit()


func _finalize() -> void:
	Sim.soltar_todas()

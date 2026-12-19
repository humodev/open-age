extends SceneTree
## Proceso 127: de dónde sale el ingreso de un pueblo, minuto a minuto (para la causa de R8, Etiopía).
##   godot --headless --path . -s proceso/127-produccion-comun/sonda_economia.gd -- --civ=etiopia [--rivales=a,b]
##       [--semillas=2] [--terreno=cerro,pampa] [--minutos=35]
## IA normal contra IA normal, sin reloj (como tests/torneo.gd). Por cada minuto: lo juntado por origen
## (stats.origen: recolección, motor, gult, sitios, comercio…), los aldeanos, los edificios propios que
## rinden y la tropa. Imprime la mediana por minuto de todas las partidas. Solo mide.

var _por_min := {} # minuto -> {clave: [valores]}
var _por_juego: Array = [] # [partida, minuto, fila]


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
					fila["_granjas"] = int(tipos.get("granja", 0)) + int(tipos.get("anden", 0))
					# Aldeanos por tarea: lo que juntan (gather_kind) o sin tarea; y los que van a entregar (RETURN).
					for e in s.actives:
						if e.owner == lado and e.type == "aldeano":
							if e.order == SimEntity.Order.IDLE:
								fila["a_ociosos"] = int(fila.get("a_ociosos", 0)) + 1
							var k := "a_" + (e.gather_kind if e.gather_kind != "" else "otra")
							fila[k] = int(fila.get(k, 0)) + 1
							if e.order == SimEntity.Order.RETURN:
								fila["a_llevando"] = int(fila.get("a_llevando", 0)) + 1
					# Mudanzas de la capital (la corte etíope): veces que cambió el lugar del centro capital.
					for e in s.actives:
						if e.owner == lado and e.capital:
							var pos := Vector2i(e.tx, e.ty)
							if prev.has("_cap") and prev["_cap"] != pos:
								prev["_mud"] = int(prev.get("_mud", 0)) + 1
							prev["_cap"] = pos
					fila["_mudanzas"] = int(prev.get("_mud", 0))
					_por_juego.append([n, m + 1, fila.duplicate()])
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
	# Ociosos según las mudanzas: los minutos con 0, 1 y 2+ mudanzas hechas (desde el minuto 12).
	var por_mud := {}
	for row in _por_juego:
		if int(row[1]) < 12:
			continue
		var f: Dictionary = row[2]
		var k := mini(int(f.get("_mudanzas", 0)), 2)
		var acc: Array = por_mud.get_or_add(k, [0, 0, 0])
		acc[0] += int(f.get("a_ociosos", 0))
		acc[1] += int(f.get("granja", 0))
		acc[2] += 1
	for k in [0, 1, 2]:
		if por_mud.has(k):
			var acc: Array = por_mud[k]
			print("mudanzas %d: %d minutos · ociosos por minuto %.1f · granjas %.0f por minuto" % [k, acc[2], float(acc[0]) / acc[2], float(acc[1]) / acc[2]])
	quit()


func _finalize() -> void:
	Sim.soltar_todas()

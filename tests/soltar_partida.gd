extends SceneTree
## --- proceso/104 --- Una partida soltada (`Sim.soltar()`) se libera de verdad: nada de lo que
## guarda la partida (IA, IA de muro, mods, grupos, comercio, muros, carga, formas del mapa) la
## deja viva por un ciclo de referencias. Sin esto cada reinicio dejaba la partida anterior en
## memoria y las pruebas que arman cientos de mapas pasaban los 8 GB.
## Uso: godot --headless --path . -s tests/soltar_partida.gd

const CIVS := ["guaranies", "mapuches", "etiopia", "palmares", "ayutthaya", "tawantinsuyu"]


func _init() -> void:
	var fails := 0
	var data := SimData.load_default()
	var terrenos: Array = ["llano", "islas", "fortines"]
	for m in data.reglas.get("mapas_azar", []):
		terrenos.append(str(m))
	for t in terrenos:
		for con_ia in [false, true]:
			var w := _una(str(t), con_ia)
			var ok := w.get_ref() == null
			if not ok:
				fails += 1
			print("%s %-10s %s" % ["OK   " if ok else "FALLA", t, "con IA" if con_ia else "sin IA"])
	print("SOLTAR PARTIDA: ", "OK" if fails == 0 else "%d partidas quedan vivas" % fails)
	quit(0 if fails == 0 else 1)


## Arma una partida, la hace andar un poco, la suelta y devuelve una referencia débil.
func _una(t: String, con_ia: bool) -> WeakRef:
	var s: Sim = Sim.new(77, 2, null, {"civs": [CIVS[t.length() % CIVS.size()], "mapuches"], "terreno": t})
	if con_ia:
		s.ais = [SimAI.new(s, 0), SimAI.new(s, 1)]
	for k in 60:
		s.step()
	var w: WeakRef = weakref(s)
	s.soltar()
	return w

extends SceneTree
## --- proceso/131 --- «¿Voy ganando?» (src/game/ui/poder_partida.gd).
##   godot --headless --path . -s tests/poder_partida.gd
## 1. Medir no cambia la partida: dos partidas IA contra IA con la misma semilla, una medida cada
##    3 s en los dos modos, dan el mismo hash en cada tick.
## 2. El modo «jugador» no filtra la niebla: lo visto del rival nunca supera la tropa que el jugador
##    llegó a ver, y si nunca vio nada, el ejército visto es 0.
## 3. El modo «completo» da el poder de cada jugador vivo y la causa en palabras.
## 4. Lo que tarda (µs por medida).

const TICKS := 9000 # 15 minutos


func _init() -> void:
	var fallas: Array[String] = []
	var check := func(nombre: String, cond: bool) -> void:
		print(("OK    " if cond else "FALLO ") + nombre)
		if not cond:
			fallas.append(nombre)
	var a := _make(4321)
	var b := _make(4321)
	var pj := PoderPartida.new(a, 0)
	var po := PoderPartida.new(a, 0)
	var igual := true
	var visto_max_ok := true
	var nunca_visto_ok := true
	var visto_alguna := false
	var vistos_ids := {}
	var us_tot := 0
	var medidas := 0
	var ult_j := {}
	var ult_o := {}
	for i in TICKS:
		a.step()
		b.step()
		# Lo que el jugador 0 ve ahora (para controlar al modo jugador).
		if i % 10 == 0:
			for e: SimEntity in a.owned(1):
				if e.alive and e.is_military() and a.fog.is_visible(0, e):
					vistos_ids[e.id] = true
		if pj.toca():
			ult_j = pj.medir(false, true)
			ult_o = po.medir(true, true)
			us_tot += pj.us + po.us
			medidas += 1
			if int(ult_j["vistos_n"]) > 0:
				visto_alguna = true
			if int(ult_j["vistos_n"]) > vistos_ids.size():
				visto_max_ok = false
			if vistos_ids.is_empty() and int(ult_j["visto"]) != 0:
				nunca_visto_ok = false
		if a.state_hash() != b.state_hash():
			igual = false
			print("distinto en el tick ", i)
			break
	check.call("medir no cambia la partida (hash %d en el tick %d)" % [a.state_hash(), a.tick], igual)
	check.call("el modo jugador nunca cuenta más tropa rival de la que vio", visto_max_ok)
	check.call("sin nada visto, el ejército visto es 0", nunca_visto_ok)
	print("      vio tropa rival: %s; última medida: ejército %d contra visto %d (%d unidades, hace %d s), tendencia %d" % [visto_alguna, int(ult_j.get("ejercito", 0)), int(ult_j.get("visto", 0)), int(ult_j.get("vistos_n", 0)), int(ult_j.get("hace_s", -1)), int(ult_j.get("tendencia", 0))])
	print("      causa (jugador): ", ult_j.get("causa", ""))
	var por: Dictionary = ult_o.get("jugadores", {})
	check.call("el modo completo mide a los dos jugadores", por.has(0) and por.has(1))
	if por.has(0) and por.has(1):
		print("      completo: J0 %s · J1 %s" % [str(por[0]), str(por[1])])
	print("      causa (observador): ", ult_o.get("causa", ""), " (líder ", ult_o.get("lider", -1), ")")
	check.call("la causa del observador está en palabras", str(ult_o.get("causa", "")) != "")
	check.call("la medida es de solo lectura", ult_j.is_read_only() and ult_o.is_read_only())
	var us_med := us_tot / maxi(1, medidas * 2)
	print("      %d medidas, %d µs de media por medida" % [medidas * 2, us_med])
	print("PODER: %s" % ("OK" if fallas.is_empty() else "FALLO (%s)" % ", ".join(fallas)))
	quit(0 if fallas.is_empty() else 1)


func _make(seed_value: int) -> Sim:
	var s := Sim.new(seed_value)
	s.ais = [SimAI.new(s, 0), SimAI.new(s, 1)]
	return s


func _finalize() -> void:
	Sim.soltar_todas()

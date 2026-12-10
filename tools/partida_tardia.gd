extends SceneTree
## --- rendimiento 70 --- Arma sin ventana una partida de 4 contra 4 de IA difícil hasta el
## minuto M y la guarda como partida de espectador (--aivai), para medir los cuadros del juego
## tardío con tools/fps_partida.gd siempre sobre el mismo estado (proceso/70-rendimiento-y-red).
##
##   godot --headless --path . -s tools/partida_tardia.gd -- --minutos=40 [--salida=user://pruebas/tardia_4v4.json] [--semilla=2026] [--partida=ffa8]


func _init() -> void:
	var a := {}
	for x in OS.get_cmdline_user_args():
		var kv := x.trim_prefix("--").split("=", true, 1)
		a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	var minutos := int(a.get("minutos", "40"))
	var salida := str(a.get("salida", "user://pruebas/tardia_4v4.json"))
	var civs := ["mapuches", "etiopia", "palmares", "ayutthaya", "guaranies", "tawantinsuyu", "mapuches", "etiopia"]
	var opts := {"civs": civs, "terreno": "llano", "equipos": [0, 1, 0, 1, 0, 1, 0, 1]}
	var ia := {}
	var dif := "dificil"
	var semilla := int(a.get("semilla", "2026"))
	# --- proceso/98 --- --partida=ffa8: el FFA de 8 IA expertas en mapa grande de proceso/88 y 89
	# (los dos «azar» de tools/perfil_sim.gd salen ayutthaya y guaraníes con la semilla 11)
	if str(a.get("partida", "")) == "ffa8":
		opts = {"civs": ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya", "ayutthaya", "guaranies"], "terreno": "llano", "equipos": [0, 1, 2, 3, 4, 5, 6, 7], "tamano": "grande"}
		dif = "experta"
		semilla = int(a.get("semilla", "11"))
	for p in 8:
		ia[str(p)] = {"dificultad": dif, "estilo": "normal"}
	var meta := {"semilla": semilla, "opciones": opts, "ias": [0, 1, 2, 3, 4, 5, 6, 7], "ia_cfg": ia,
		"args": {"aivai": "1", "terreno": "llano", "seed": str(semilla)}}
	var s := Guardado.armar(meta.merged({"comandos": []}))
	var t0 := Time.get_ticks_msec()
	while s.tick < minutos * 60000 / s.tick_ms and not s.game_over:
		s.step()
		Guardado.foto_periodica(s)
	var unidades := s.actives.filter(func(e: SimEntity) -> bool: return e.is_unit()).size()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(salida.get_base_dir()))
	Guardado.escribir(salida, Guardado.datos(meta, s))
	print("TARDIA: minuto %.1f · %d unidades · %d entidades · %d s · %s%s" % [s.tick * s.tick_ms / 60000.0, unidades, s.entities.size(), (Time.get_ticks_msec() - t0) / 1000, ProjectSettings.globalize_path(salida), " · TERMINÓ" if s.game_over else ""])
	s.soltar()
	quit(0)

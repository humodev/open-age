extends SceneTree
## --- proceso/122 --- La IA se rinde cuando no ve manera de volver (SimAIRendicion, reglas.ia_rendicion).
## Cuatro casos, sin ventana:
##   A. 1v1: al minuto 7 la IA pierde la tropa y casi todos los aldeanos; tiene que rendirse por poder
##      antes del 20 y la partida termina por «rendicion». Contra una persona es la misma cuenta (mira la
##      tropa, el ingreso y la edad del rival, tenga IA o no); una persona que deja de jugar no sirve de
##      rival acá: sin IA su economía se para y la IA golpeada la pasa;
##   B. 2 contra 2: a un jugador le pasa lo mismo, pero su aliado está entero: no se rinde (su equipo
##      no está perdido);
##   C. 2 contra 2 con los dos de un equipo sin nada: el equipo se rinde y la partida termina;
##   D. el caso A con el opt sin_rendicion: no se rinde.
## Uso: godot --headless --path . -s tests/rendicion.gd

## --- proceso/127 --- 20 minutos (eran 15): con el gult que rinde más (R8), la Etiopía golpeada del caso C ve
## subir su poder con el tributo unos minutos más (sigue «perdida», pero «subiendo»): el equipo se rinde a las 16:40.
const HASTA := 20 * 600
const GOLPE := 7 * 600


func _init() -> void:
	var fails := 0
	fails += _caso("A · 1v1", 2, [], [0, 1], [1], {}, true, true)
	fails += _caso("B · 2v2, el aliado entero", 4, [0, 0, 1, 1], [0, 1, 2, 3], [0], {}, false, false)
	fails += _caso("C · 2v2, el equipo entero perdido", 4, [0, 0, 1, 1], [0, 1, 2, 3], [0, 1], {}, true, true)
	fails += _caso("D · sin_rendicion", 2, [], [0, 1], [1], {"sin_rendicion": true}, false, false)
	print("RENDICION: %s" % ("OK" if fails == 0 else "FALLA (%d)" % fails))
	Sim.soltar_todas()
	quit(1 if fails > 0 else 0)


## n jugadores, equipos, quiénes tienen IA, a quiénes se les saca todo al minuto 7; si se espera que
## alguno de esos se rinda y si se espera que la partida termine por rendición.
func _caso(nombre: String, n: int, equipos: Array, con_ia: Array, golpeados: Array, extra: Dictionary, rinde: bool, termina: bool) -> int:
	var civs := ["mapuches", "etiopia", "guaranies", "palmares"].slice(0, n)
	var opts := {"civs": civs, "terreno": "llano"}
	if not equipos.is_empty():
		opts["equipos"] = equipos
	for k in extra:
		if not str(k).begins_with("_"):
			opts[k] = extra[k]
	var s := Sim.new(1220, n, null, opts)
	var ais: Array = []
	for pid in con_ia:
		ais.append(SimAI.new(s, pid))
	s.ais = ais
	var rendidos: Array = []
	var causa := ""
	var t_rinde := -1
	while s.tick < HASTA and not s.game_over:
		if s.tick == GOLPE:
			for pid in golpeados:
				var vivos := 0
				for e in s.owned(pid).duplicate():
					if e.alive and e.is_unit():
						if e.fn == "civil" and vivos < 3:
							vivos += 1
							continue
						s._kill(e)
		s.step()
		for ev in s.events:
			if ev.get("t", "") == "rendicion":
				rendidos.append(int(ev["player"]))
				causa = str(ev.get("causa", ""))
				if t_rinde < 0:
					t_rinde = s.tick
	var ok_r: bool = rendidos.any(func(p: int) -> bool: return golpeados.has(p)) == rinde
	var ok_t: bool = (s.end_reason == "rendicion") == termina
	var ok_c: bool = not rinde or causa == "poder"
	var ok: bool = ok_r and ok_t and ok_c
	if not ok:
		for a in s.ais:
			if a.rendirse != null:
				print("   IA %d: %s" % [a.player, str(a.rendirse.ultima)])
	print("%-36s %s  rendidos=%s causa=%s a las %s  fin=%s" % [nombre, "OK" if ok else "FALLA", str(rendidos), causa,
		"%d:%02d" % [t_rinde / 600, (t_rinde / 10) % 60] if t_rinde >= 0 else "-", s.end_reason if s.game_over else "(sigue)"])
	s.soltar()
	return 0 if ok else 1

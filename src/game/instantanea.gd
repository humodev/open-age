class_name Instantanea
extends RefCounted
## --- proceso/98 --- La instantánea de la interfaz: lo que el hud, la barra de recursos, el
## minimapa, las alertas, los paneles y el observador leen de la simulación, copiado una vez por
## cuadro con la simulación quieta (main._instantanea, en el lanzador, después de publicar el lote
## de ticks). Con la simulación entre cuadros (`--sim-cruza=1`, SimHilo.cruza) el hilo sigue
## corriendo durante el cuadro siguiente; lo que lee esto en lugar de `sim` no lo tiene que esperar.
##
## **Inmutable una vez publicada:** cada cuadro se arma una nueva (las partes que no cambiaron se
## comparten con la anterior); los arreglos y diccionarios quedan de solo lectura
## (`make_read_only`), así que un intento de cambiarlos falla en el acto en lugar de pisar la copia
## que otro está leyendo.
##
## Las partes de cada sistema (el resumen del observador, los puntajes) las arma su dueño en su
## `al_publicar(inst)` —también con la simulación quieta— y las guarda como propias.

const O := SimEntity.Order

var tick := 0
var tick_ms := 100
var local := 0
var game_over := false
## Por jugador, en el orden de `sim.players`: {id, civ, res (copia), pop, pop_cap, age, defeated, team}.
var jugadores: Array = []
## Del jugador local: aldeanos juntando o llevando cada recurso (los de la barra de recursos).
var trabajando := {}
var ociosos_aldeanos := 0
var ociosos_militares := 0
## El recurso propio del pueblo local (el mod «recurso_propio»: clave, icono, color), o vacío.
var recurso_propio := {}
var tope_propio := 0 # el tope del recurso propio (0: sin tope)
var cantidad_propio := 0
## Lo elegido (ids, en el orden del control).
var seleccion: Array = []
## µs que costó armarla (para medir).
var us := 0
## --- proceso/131 --- «¿Voy ganando?»: la última cuenta de PoderPartida (de solo lectura; vacía si
## la barra está apagada). La arma main._instantanea cada `poder.cada_s`, con la simulación quieta.
var poder := {}


static func armar(sim: Sim, local: int, ctrl: Controller, _previa: Instantanea) -> Instantanea:
	var t0 := Time.get_ticks_usec()
	var i := Instantanea.new()
	i.tick = sim.tick
	i.tick_ms = sim.tick_ms
	i.local = local
	i.game_over = sim.game_over
	for p: Dictionary in sim.players:
		var res: Dictionary = (p["res"] as Dictionary).duplicate()
		res.make_read_only()
		var j := {"id": int(p["id"]), "civ": str(p["civ"]), "res": res, "pop": int(p["pop"]), "pop_cap": int(p["pop_cap"]),
			"age": int(p["age"]), "defeated": bool(p["defeated"]), "team": sim.team_of(int(p["id"]))}
		j.make_read_only()
		i.jugadores.append(j)
	i.jugadores.make_read_only()
	var w := {"alimento": 0, "madera": 0, "piedra": 0, "riqueza": 0}
	if local >= 0 and local < sim.players.size():
		for e: SimEntity in sim.owned(local):
			if not e.alive or e.inside >= 0:
				continue
			if e.fn == "civil":
				if e.order == O.IDLE:
					i.ociosos_aldeanos += 1
				elif (e.order == O.GATHER or e.order == O.RETURN) and w.has(e.gather_kind):
					w[e.gather_kind] += 1
			elif e.order == O.IDLE and e.is_military():
				i.ociosos_militares += 1
		var dd := sim.dp(local)
		if dd.has_mod("recurso_propio"):
			i.recurso_propio = (dd.mod("recurso_propio") as Dictionary).duplicate(true)
			var p: Dictionary = sim.players[local]
			i.tope_propio = int(p.get("tope_" + str(i.recurso_propio["clave"]), 0))
			i.cantidad_propio = int((p["res"] as Dictionary).get(i.recurso_propio["clave"], 0))
	i.trabajando = w
	i.trabajando.make_read_only()
	i.recurso_propio.make_read_only()
	if ctrl != null:
		i.seleccion = ctrl.selection.duplicate()
	i.seleccion.make_read_only()
	i.us = Time.get_ticks_usec() - t0
	return i


## El jugador `pid` (o vacío).
func jugador(pid: int) -> Dictionary:
	for j: Dictionary in jugadores:
		if int(j["id"]) == pid:
			return j
	return {}


## El jugador local (o vacío).
func propio() -> Dictionary:
	return jugador(local)

extends SceneTree
## --- rendimiento y red 70 --- Red en condiciones reales (proceso/70-rendimiento-y-red): dos
## instancias sin ventana que juegan en lockstep A VELOCIDAD REAL (10 ticks por segundo, como
## main.gd: a lo sumo MAX_PASOS por cuadro y el alcance de SesionRed.pasos_por_cuadro), para medir
## cómo se siente: cuánto se frena el juego esperando el turno del otro, cómo se adapta el retardo
## de entrada y si los hashes coinciden al final. La demora, el vaivén y la pérdida los pone la
## red de verdad: correr adentro de tools/red_netem.sh (tc netem en un espacio de red propio,
## sin sudo). Sin netem es la referencia en 127.0.0.1.
##
##   tools/red_netem.sh 75 10 2 -- godot --headless --path . -s tests/red_condiciones.gd -- --ticks=900 [--caida=400] [--relevo=1] [--perfil=nombre]
##
## --caida=T: el cliente se cae en el tick T (pierde todo), vuelve a los 1,5 s y sigue desde la
## foto del anfitrión. --relevo=1: por server/relevo.py en 127.0.0.1 en lugar de ENet directo
## (con el canal UDP de proceso/82); --relevo=tcp: por el relevo, solo TCP (como antes de la 82);
## --relevo=bloqueado: los clientes prueban UDP pero el relevo no lo abre (--sin-udp): siguen por TCP.
## --antes=1: con los valores de antes de la etapa 70 (sin tope al frenar, sin ráfaga, ping confiable).
## Imprime una línea «CONDICIONES …» con el resultado y sale con 0 si los hashes coinciden.

const PUERTO := 47930
const PUERTO_RELEVO := 47995
const MAX_PASOS := 8 # como main.gd → MAX_STEPS_PER_FRAME
const ESPERA_MS := 600000

var _a := {}
var s: SesionRed = null
var sim: SimRed = null
var _acc := 0.0
var _t_ult := 0
var _espera_ms := 0.0 # tiempo con ticks pendientes que el lockstep no dejó dar
var _esperas := 0 # cuántas veces se frenó (tramos)
var _peor_espera := 0.0
var _tramo := 0.0
var _ds: Array[int] = []
var _ds_t := 0


func _init() -> void:
	for x in OS.get_cmdline_user_args():
		var kv := x.trim_prefix("--").split("=", true, 1)
		_a[kv[0]] = kv[1] if kv.size() > 1 else "1"
	_correr.call_deferred()


func _correr() -> void:
	var fin := int(_a.get("ticks", "900"))
	if _a.get("rol", "") == "cliente":
		quit(0 if await _cliente(fin) else 1)
		return
	var relevo := -1
	if _a.get("relevo", "0") != "0":
		var pargs := [ProjectSettings.globalize_path("res://server/relevo.py"), "--ip", "127.0.0.1", "--puerto", str(PUERTO_RELEVO)]
		if _a.get("relevo", "0") == "bloqueado":
			pargs.append("--sin-udp")
		relevo = OS.create_process(str(_a.get("python", "python3")), pargs)
		await _esperar(1500)
	var ok := await _anfitrion(fin)
	if relevo > 0:
		OS.kill(relevo)
	quit(0 if ok else 1)


func _esperar(ms: int) -> void:
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < ms:
		await process_frame


func _arrancar(args: Dictionary) -> void:
	var opts := SesionRed.opts_de(args)
	sim = SimRed.new(int(args["seed"]), (args["lugares"] as Array).size(), null, opts)
	sim.ais = [SimAI.new(sim, 0), SimAI.new(sim, 1)]
	_acc = 0.0
	_t_ult = Time.get_ticks_usec()


## Un cuadro de juego como main._process: el tiempo real se junta y se gastan los ticks que deja
## el lockstep. Lo que queda pendiente porque falta el turno del otro es espera (el juego se frena).
func _cuadro(tope: int) -> void:
	var ahora := Time.get_ticks_usec()
	var dt := (ahora - _t_ult) / 1000000.0
	_t_ult = ahora
	if sim == null or s == null or s.lock == null:
		return
	var tick_s := sim.tick_ms / 1000.0
	_acc += dt
	var max_pasos := s.pasos_por_cuadro(MAX_PASOS)
	if max_pasos > MAX_PASOS:
		_acc = tick_s * max_pasos
	var n := 0
	var frenado := false
	while _acc >= tick_s and n < max_pasos and sim.tick < tope:
		if not s.antes_del_paso():
			frenado = n == 0 # frenado de verdad: en este cuadro no se pudo dar ningún tick
			_acc = s.acumulado_al_frenar(_acc, tick_s, MAX_PASOS)
			break
		sim.step()
		s.despues_del_paso()
		_acc -= tick_s
		n += 1
	if n >= max_pasos:
		_acc = 0.0
	if frenado and sim.tick < tope:
		_espera_ms += dt * 1000.0
		_tramo += dt * 1000.0
	elif _tramo > 0.0:
		_esperas += 1
		_peor_espera = maxf(_peor_espera, _tramo)
		_tramo = 0.0
	if Time.get_ticks_msec() - _ds_t > 1000:
		_ds_t = Time.get_ticks_msec()
		_ds.append(s.lock.D)


func _sesion(rol: String) -> void:
	s = SesionRed.nueva(self)
	if _a.get("relevo", "0") != "0":
		var r := s.usar_relevo("127.0.0.1", PUERTO_RELEVO, str(_a.get("codigo", "")))
		r.usar_udp = _a.get("relevo", "0") != "tcp" # --- relevo udp ---
	if _a.get("antes", "0") == "1": # como antes de la etapa 70: sin tope al frenar, sin ráfaga, ping confiable
		s.cfg["atraso_al_frenar_ticks"] = MAX_PASOS
		s.cfg["rafaga_turnos"] = 0
		s.cfg["ping_sin_reenvio"] = false
	if rol == "cliente":
		s.sala["jugadores"][1] = {"civ": "mapuches", "color": 1, "listo": true, "conectado": true}
	s.empezar.connect(_arrancar)


func _anfitrion(fin: int) -> bool:
	_sesion("anfitrion")
	if s.crear(PUERTO) != OK:
		push_error("no se pudo abrir el puerto")
		return false
	s.elegir("guaranies", 0, true)
	s.opciones({"terreno": "llano", "semilla": 4321})
	var t0 := Time.get_ticks_msec()
	var codigo := ""
	if _a.get("relevo", "0") != "0":
		while s.codigo_relevo() == "":
			await process_frame
			if Time.get_ticks_msec() - t0 > 15000:
				push_error("el relevo no dio código")
				return false
		codigo = s.codigo_relevo()
	var cargs := ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/red_condiciones.gd", "--",
		"--rol=cliente", "--ticks=%d" % fin, "--caida=%s" % _a.get("caida", "0"), "--relevo=%s" % _a.get("relevo", "0"), "--antes=%s" % _a.get("antes", "0"), "--codigo=%s" % codigo]
	var pid := OS.create_process(OS.get_executable_path(), cargs)
	while s.puede_empezar() != "":
		await process_frame
		if Time.get_ticks_msec() - t0 > 60000:
			push_error("el cliente no llegó a la sala")
			OS.kill(pid)
			return false
	s.empezar_partida()
	var t_juego := -1
	var ok := false
	var linea := ""
	while Time.get_ticks_msec() - t0 < ESPERA_MS:
		await process_frame
		if t_juego < 0 and sim != null:
			t_juego = Time.get_ticks_msec()
		_cuadro(fin)
		if sim == null or s.lock == null:
			continue
		if s.lock.desync_tick >= 0:
			linea = "DESINCRONIZACIÓN en el tick %d" % s.lock.desync_tick
			break
		var hs: Dictionary = s.lock.hashes
		if hs[0].has(fin) and hs[1].has(fin):
			ok = hs[0][fin] == hs[1][fin]
			var seg := (Time.get_ticks_msec() - t_juego) / 1000.0
			var ideal := fin * sim.tick_ms / 1000.0
			var dmin := 99
			var dmax := 0
			for d in _ds:
				dmin = mini(dmin, d)
				dmax = maxi(dmax, d)
			var canal := ""
			if s.transporte is RedRelevo: # --- relevo udp ---
				var rr := s.transporte as RedRelevo
				canal = " · relevo %s (UDP %s, %d recibidos, %d mandados)" % ["UDP" if rr.usar_udp else "TCP", rr.udp_estado, rr.udp_recibidos, rr.udp_mandados]
			linea = "hash %s · %d ticks en %.1f s (ideal %.1f, velocidad %.0f %%) · frenado %.1f s en %d tramos (peor %.0f ms) · retardo de entrada %d..%d turnos, al final %d (%d ms) · ping %d ms" % [
				"igual" if ok else "DISTINTO", fin, seg, ideal, ideal / seg * 100.0, _espera_ms / 1000.0, _esperas, _peor_espera,
				dmin, dmax, s.lock.D, s.lock.D * sim.tick_ms * int(s.cfg.get("ticks_por_turno", 1)), s.ping_ms] + canal
			break
	var t1 := Time.get_ticks_msec()
	while OS.is_process_running(pid) and Time.get_ticks_msec() - t1 < 30000:
		await process_frame
	if OS.is_process_running(pid):
		OS.kill(pid)
		ok = false
		linea += " · el cliente no terminó"
	elif OS.get_process_exit_code(pid) != 0:
		ok = false
		linea += " · el cliente salió con %d" % OS.get_process_exit_code(pid)
	print("CONDICIONES %s: %s · %s" % [_a.get("perfil", "?"), "OK" if ok else "FALLO", linea])
	s.cerrar()
	if sim != null:
		sim.soltar()
	return ok


func _cliente(fin: int) -> bool:
	_sesion("cliente")
	s.unirse("127.0.0.1", PUERTO)
	var caida := int(_a.get("caida", "0"))
	var cayo := false
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ESPERA_MS:
		await process_frame
		_cuadro(caida if caida > 0 and not cayo else fin)
		if sim == null or s.lock == null:
			continue
		if caida > 0 and not cayo and sim.tick >= caida:
			cayo = true
			print("cliente: me caigo en el tick %d" % sim.tick)
			s.cerrar()
			sim.soltar()
			sim = null
			await _esperar(1500)
			_sesion("cliente")
			s.unirse("127.0.0.1", PUERTO)
			continue
		if s.lock.desync_tick >= 0:
			print("cliente: desincronización en el tick %d" % s.lock.desync_tick)
			return false
		var hs: Dictionary = s.lock.hashes
		if hs[0].has(fin) and hs[1].has(fin):
			print("cliente: tick %d hash %d · anfitrión %d · retardo %d · recuperada por foto en el tick %d · frenado %.1f s" % [fin, hs[1][fin], hs[0][fin], s.lock.D, s.recuperada_en, _espera_ms / 1000.0])
			await _esperar(1500)
			return hs[0][fin] == hs[1][fin] and (caida <= 0 or s.recuperada_en >= caida)
	print("cliente: no llegó al tick %d" % fin)
	return false


func _finalize() -> void:
	Sim.soltar_todas()

extends SceneTree
## Respuesta y «jugo» (proceso/113-respuesta-y-jugo). Solo imagen y sonido: no toca la simulación.
## 1. Los sonidos nuevos (órdenes, aparece, entrega, caída y arma) están y cargan; la muerte ya no usa
##    quejidos; cada acción del cursor tiene su capa de foley.
## 2. La capa de la orden suena una vez por clic aunque haya cuarenta elegidas (espera min_s).
## 3. El realce: la alarma baja la mezcla un momento y vuelve.
## 4. La sacudida: solo cerca del centro y nunca con la opción apagada.
## 5. Polvo al salir una unidad y al terminar un edificio; sangre solo con la opción; sin destellos con
##    «Destellos» apagado.
## 6. Las opciones nuevas se guardan y se recuperan.
## Uso: godot --headless --path . -s tests/jugo.gd

var fails := 0


func _check(ok: bool, msg: String) -> void:
	print(("ok    " if ok else "FALLA ") + msg)
	if not ok:
		fails += 1


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	Opciones.solo_lectura = true
	var vc := EfectosCombate.cfg()
	var rs: Dictionary = Respuesta.cfg()["sonido"]["accion"]
	# 1. Archivos.
	var rutas: Array = []
	for k: String in rs["archivos"]:
		rutas.append_array(rs["archivos"][k])
	for k: String in ["aparece", "entrega"]:
		rutas.append_array(vc["jugo"][k]["sonido"]["archivos"])
	var mu: Dictionary = vc["sonido"]["muerte"]
	rutas.append_array(mu["archivos"])
	for m: String in mu["arma"]:
		rutas.append_array(mu["arma"][m]["archivos"])
	var cargan := 0
	for r: String in rutas:
		var st: AudioStream = load("res://assets/audio/" + r) if ResourceLoader.exists("res://assets/audio/" + r) else null
		if st != null and st.get_length() > 0.05 and st.get_length() < 2.0:
			cargan += 1
		else:
			print("  no carga o no es corto: ", r)
	_check(cargan == rutas.size(), "los %d sonidos nuevos cargan y son cortos (%d)" % [rutas.size(), cargan])
	var quejido := false
	for r: String in mu["archivos"]:
		quejido = quejido or r.contains("muerte")
	_check(not quejido, "la muerte suena sin quejidos (cuerpo que cae y arma)")
	var au := GameAudio.new()
	root.add_child(au)
	for acc: String in ["mover", "atacar", "recolectar_madera", "recolectar_alimento", "recolectar_riqueza", "construir", "reparar", "refugio", "depositar", "reunion"]:
		var mapa: Dictionary = rs["mapa"]
		var clave := str(mapa.get(acc, mapa.get(acc.get_slice("_", 0) + "_", "")))
		_check((rs["archivos"] as Dictionary).has(clave), "la acción «%s» tiene capa (%s)" % [acc, clave])

	# 2. Una orden por clic.
	for i in 40:
		au.orden("a_pie", "atacar")
	_check(int(au.accion_cuenta.get("atacar", 0)) == 1, "cuarenta órdenes en el mismo cuadro: una capa (%d)" % int(au.accion_cuenta.get("atacar", 0)))
	au._clock += 1.0
	au.orden("civil", "recolectar_madera")
	_check(int(au.accion_cuenta.get("juntar", 0)) == 1, "después de la espera, la siguiente suena (juntar)")

	# 3. Realce.
	au.resaltar("alarma")
	for i in 10:
		au._mezclar(0.02)
	_check(au.realce() > 0.8, "la alarma realza: la mezcla baja (%.2f)" % au.realce())
	var im := AudioServer.get_bus_index("Musica")
	_check(im < 0 or AudioServer.get_bus_volume_db(im) < -5.0, "la música baja con el realce (%.1f dB)" % (AudioServer.get_bus_volume_db(im) if im >= 0 else 0.0))
	for i in 400:
		au._clock += 0.02
		au._mezclar(0.02)
	_check(au.realce() < 0.05, "y vuelve (%.2f)" % au.realce())
	au.resaltar("orden")
	_check(au.realce_cuenta == 1, "una orden no realza")

	# 4. Sacudida.
	var cam := RtsCamera.new()
	root.add_child(cam)
	cam.look_at_point(Vector3(40, 0, 40))
	Opciones.sacudida = true
	cam.sacudir(Vector3(41, 0, 40), "derrumbe")
	_check(int(cam.sacudidas["salieron"]) == 1, "un derrumbe cerca sacude")
	cam._temblar(0.016)
	_check(absf(cam.cam.h_offset) + absf(cam.cam.v_offset) > 0.0, "la imagen se mueve")
	for i in 60:
		cam._temblar(0.016)
	_check(cam.cam.h_offset == 0.0 and cam.cam.v_offset == 0.0, "y se calma sola")
	cam.sacudir(Vector3(110, 0, 110), "derrumbe")
	_check(int(cam.sacudidas["salieron"]) == 1, "lejos del centro, no")
	cam.sacudir(Vector3(40, 0, 40), "golpe")
	_check(int(cam.sacudidas["salieron"]) == 1, "un golpe común, no")
	Opciones.sacudida = false
	cam.sacudir(Vector3(40, 0, 40), "asedio")
	_check(int(cam.sacudidas["salieron"]) == 1, "con «Sacudida de cámara» apagada, nunca")
	Opciones.sacudida = true
	root.remove_child(cam) # sin cámara: la vista no recorta por el cuadro de la cámara de la prueba
	cam.free()

	# 5. Vista.
	var s := Sim.new(11, 2, null, {"civs": ["palmares", "etiopia"]})
	var view := WorldView.new()
	root.add_child(view)
	view.setup(s, 0)
	var b := s.bases[0]
	var u := s.spawn_unit("aldeano", 0, b.x * 1000 + 3000, b.y * 1000 + 3000)
	view.on_tick([{"t": "trained", "id": u.id, "player": 0, "type": "aldeano"}])
	_check(int(view.jugo_cuenta.get("aparece", 0)) == 1, "la unidad que sale levanta polvo")
	var casa := s.spawn_building("casa", 0, b.x + 6, b.y + 6, true)
	var p0 := view.efectos.particulas_vivas()
	view.on_tick([{"t": "built", "id": casa.id, "player": 0}])
	_check(int(view.jugo_cuenta.get("obra_lista", 0)) == 1 and view.efectos.particulas_vivas() > p0, "el edificio terminado echa polvo (%d → %d)" % [p0, view.efectos.particulas_vivas()])
	var ef := view.efectos
	Opciones.sangre = false
	ef.sangre(Vector3(10, 1, 10))
	_check(int(ef.cuenta.get("sangre", 0)) == 0, "sin la opción, no hay sangre")
	Opciones.sangre = true
	ef.sangre(Vector3(10, 1, 10))
	_check(int(ef.cuenta.get("sangre", 0)) == 1, "con «Sangre», dos gotas")
	Opciones.sangre = false
	var cuerpo := Node3D.new()
	root.add_child(cuerpo)
	Opciones.destellos = false
	ef.destellar(999, cuerpo)
	_check(int(ef.cuenta.get("destello", 0)) == 0, "con «Destellos» apagado, el blanco no se aclara")
	Opciones.destellos = true
	ef.destellar(999, cuerpo)
	_check(int(ef.cuenta.get("destello", 0)) == 1, "prendido, sí")

	# 6. Opciones.
	var ruta := "user://prueba_jugo.cfg"
	Opciones.solo_lectura = false
	Opciones.interfaz = 40.0
	Opciones.destellos = false
	Opciones.sacudida = false
	Opciones.sangre = true
	Opciones.numeros_recurso = false
	Opciones.guardar(ruta)
	Opciones.restablecer()
	_check(Opciones.interfaz == 100.0 and Opciones.destellos and Opciones.sacudida and not Opciones.sangre and Opciones.numeros_recurso, "restablecer: de fábrica (sangre apagada)")
	Opciones.cargar(ruta)
	_check(Opciones.interfaz == 40.0 and not Opciones.destellos and not Opciones.sacudida and Opciones.sangre and not Opciones.numeros_recurso, "se guardan y se recuperan")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta))
	Opciones.restablecer()
	Opciones.solo_lectura = true

	view.queue_free()
	au.callar()
	print("RESULTADO: ", "OK" if fails == 0 else "%d FALLAS" % fails)
	quit(1 if fails > 0 else 0)


func _finalize() -> void:
	Sim.soltar_todas()

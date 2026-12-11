class_name CapturasPueblos
extends Node
## --- proceso/108 --- Capturas de la pantalla de pueblos en todos sus estados, para la auditoría de
## accesibilidad (proceso/108-menu-pueblos-accesible). Solo interfaz: la simulación no se toca.
##
## Una sola captura con un estado (hover, apretado, foco o tooltip):
##   godot --path . -- --menu --abrir=pueblos --pueblo=etiopia --hover=tarjeta:mapuches --captura=x.png
##   --hover=ITEM    deja el ratón encima (y espera el tooltip)
##   --apretar=ITEM  el botón del ratón abajo, sin soltar
##   --foco=ITEM     foco del teclado (con Tab o las flechas, no con el ratón)
##   --mando=1       mueve el foco con la cruz del mando
##   --apagar=ITEM   lo deshabilita
## ITEM: tarjeta:<clave>, boton:volver|elegir|jugar, ayuda:<n> (el n-ésimo con tooltip en la ficha).
##
## La serie entera (fichas de los pueblos y cada estado, en los dos temas y con texto grande, y la
## ficha en cada modo de color) en una carpeta:
##   godot --path . -- --menu --ventana=1366x768 --capturas=screenshots/108/antes

var main: Node
var layer: CanvasLayer
var args: Dictionary = {}
var _s: SeleccionPueblo
var _dir := ""
var _pre := ""
var _hechas := 0


func _ready() -> void:
	_correr.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _espera(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _correr() -> void:
	get_viewport().gui_disable_input = false
	await _frames(30)
	if args.has("capturas"):
		await _serie(str(args["capturas"]))
	else:
		await _una()
	print("CAPTURAS: %d" % _hechas)
	if main != null and main.has_method("salir"):
		main.salir()
	else:
		get_tree().quit()


# ---------------------------------------------------------------- Abrir y mover

func _abrir(clave: String) -> void:
	if _s != null and is_instance_valid(_s):
		_s.free()
	_s = SeleccionPueblo.abrir(layer, clave, "Elegí tu pueblo", true, func(_k: String) -> void: pass, func(_k: String) -> void: pass)
	_mover(Vector2(4, 4))
	await _frames(10)


## El control del ITEM (tarjeta:clave, boton:x, ayuda:n), o null.
func _item(it: String) -> Control:
	var p := it.split(":")
	if p.size() < 2 or _s == null:
		return null
	match p[0]:
		"tarjeta":
			var i := _s.claves.find(p[1])
			return _s._tarjetas[i] if i >= 0 else null
		"boton":
			return {"volver": _s._b_volver, "elegir": _s._b_elegir, "jugar": _s._b_jugar}.get(p[1])
		"ayuda":
			var con: Array[Control] = []
			_juntar(_s._cuerpo, con)
			var n := int(p[1])
			return con[n] if n < con.size() else null
	return null


func _juntar(n: Node, out: Array[Control]) -> void:
	for ch in n.get_children():
		if ch is Control and (ch as Control).tooltip_text != "" and (ch as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
			out.append(ch)
		_juntar(ch, out)


func _mover(pos: Vector2) -> void:
	var wp := get_viewport().get_final_transform() * pos
	var mv := InputEventMouseMotion.new()
	mv.position = wp
	mv.global_position = wp
	Input.parse_input_event(mv)


func _boton_raton(pos: Vector2, abajo: bool) -> void:
	var wp := get_viewport().get_final_transform() * pos
	var mb := InputEventMouseButton.new()
	mb.position = wp
	mb.global_position = wp
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = abajo
	Input.parse_input_event(mb)


func _tecla(code: int, shift := false) -> void:
	for pressed in [true, false]:
		var k := InputEventKey.new()
		k.physical_keycode = code
		k.keycode = code
		k.shift_pressed = shift
		k.pressed = pressed
		Input.parse_input_event(k)


func _cruz(boton: int) -> void:
	for pressed in [true, false]:
		var j := InputEventJoypadButton.new()
		j.button_index = boton
		j.pressed = pressed
		Input.parse_input_event(j)


func _centro(c: Control) -> Vector2:
	return c.get_global_rect().get_center()


func _guardar(nombre: String) -> void:
	await _frames(4)
	var ruta := "%s/%s%s.png" % [_dir, _pre, nombre]
	get_viewport().get_texture().get_image().save_png(ruta)
	_hechas += 1
	print("captura: ", ruta)


# ---------------------------------------------------------------- Una sola

func _una() -> void:
	var ruta := str(args.get("captura", "screenshots/pueblos_estado.png"))
	_dir = ruta.get_base_dir()
	DirAccess.make_dir_recursive_absolute(_dir)
	await _abrir(str(args.get("pueblo", "etiopia")))
	await _estado(str(args.get("hover", "")), str(args.get("apretar", "")), str(args.get("foco", "")), str(args.get("apagar", "")), args.has("mando"))
	await _guardar(ruta.get_file().get_basename())


## Pone un estado: foco (con teclas o con el mando), deshabilitado, ratón encima o apretado.
func _estado(hover: String, apretar: String, foco: String, apagar: String, mando := false) -> void:
	if apagar != "":
		var c := _item(apagar)
		if c is BaseButton:
			(c as BaseButton).disabled = true
	if foco != "":
		var c := _item(foco)
		if c != null:
			await _foco_teclado(c, mando)
	if hover != "":
		var c := _item(hover)
		if c != null:
			if _s._cuerpo.is_ancestor_of(c): # que se vea antes de pasarle el ratón
				_s._scroll.ensure_control_visible(c)
				await _frames(3)
			_mover(_centro(c))
			await _frames(3)
			_mover(_centro(c) + Vector2(1, 1))
			await _espera(1.4) # el tooltip sale a los 0,5 s de quieto
	if apretar != "":
		var c := _item(apretar)
		if c != null:
			_mover(_centro(c))
			await _frames(3)
			_boton_raton(_centro(c), true)
			await _frames(3)


## Foco que llega por el teclado (o el mando): el anterior con grab_focus y un paso con Tab o con
## la flecha, así Godot lo marca como foco de teclado (el anillo se ve).
func _foco_teclado(c: Control, mando: bool) -> void:
	if c is Button and c in _s._tarjetas:
		var i := _s._tarjetas.find(c)
		var j := posmod(i - 1, _s._tarjetas.size())
		_s._tarjetas[j].grab_focus()
		await _frames(2)
		if mando:
			_cruz(JOY_BUTTON_DPAD_RIGHT)
		else:
			_tecla(KEY_RIGHT)
		await _frames(4)
		if not c.has_focus():
			c.grab_focus()
		return
	var orden: Array = [_s._b_volver, _s._b_elegir, _s._b_jugar]
	var k := orden.find(c)
	if k > 0:
		(orden[k - 1] as Control).grab_focus()
		await _frames(2)
		if mando:
			_cruz(JOY_BUTTON_DPAD_RIGHT)
		else:
			_tecla(KEY_TAB)
		await _frames(4)
	if not c.has_focus():
		c.grab_focus()
	await _frames(2)


func _limpiar() -> void:
	_mover(Vector2(4, 4))
	_boton_raton(Vector2(4, 4), false)
	await _frames(4)


# ---------------------------------------------------------------- La serie

func _serie(dir: String) -> void:
	_dir = dir
	DirAccess.make_dir_recursive_absolute(_dir)
	var win := get_window().size
	var res := "%dp" % win.y
	var pueblos: Array = []
	for tema in ["claro", "oscuro"]:
		for grande in [false, true]:
			Palette.tema(tema)
			Opciones.texto_grande = grande
			_pre = "%s_%s_%s_" % [res, tema, "grande" if grande else "normal"]
			await _abrir("etiopia")
			if pueblos.is_empty():
				pueblos = _s.claves.duplicate()
			# Las fichas: los siete en el claro normal; dos en las demás.
			var cuales: Array = pueblos if (tema == "claro" and not grande) else ["etiopia", "palmares"]
			for k: String in cuales:
				await _abrir(k)
				await _guardar("ficha_%s" % k)
				_s._scroll.scroll_vertical = 100000
				await _frames(3)
				await _guardar("ficha_%s_abajo" % k)
			await _abrir("etiopia")
			var estados := [
				["tarjeta_hover", "tarjeta:mapuches", "", "", ""],
				["tarjeta_sel_hover", "tarjeta:etiopia", "", "", ""],
				["tarjeta_apretada", "", "tarjeta:mapuches", "", ""],
				["tarjeta_foco", "", "", "tarjeta:guaranies", ""],
				["boton_hover", "boton:volver", "", "", ""],
				["boton_apretado", "", "boton:elegir", "", ""],
				["boton_foco", "", "", "boton:elegir", ""],
				["boton_apagado", "", "", "", "boton:elegir"],
				["ayuda_dificultad", "ayuda:0", "", "", ""],
				["ayuda_unidad", "ayuda:2", "", "", ""],
				["ayuda_hito", "ayuda:6", "", "", ""],
				["ayuda_foco_teclado", "", "", "ayuda:2", ""],
			]
			for e: Array in estados:
				await _abrir("etiopia")
				await _estado(e[1], e[2], e[3], e[4])
				await _guardar(e[0])
				await _limpiar()
			await _abrir("etiopia")
			await _foco_teclado(_s._tarjetas[_s.claves.find("palmares")], true)
			await _guardar("tarjeta_foco_mando")
	# Los modos de color: la ficha y una tarjeta con foco (los colores de equipo no aparecen acá).
	Palette.tema("claro")
	Opciones.texto_grande = false
	for modo in Palette.MODOS_ORDEN:
		Palette.aplicar(modo)
		_pre = "%s_claro_normal_paleta_%s_" % [res, modo]
		await _abrir("mapuches")
		await _guardar("ficha")
	Palette.aplicar("normal")
	if _s != null and is_instance_valid(_s):
		_s.free()

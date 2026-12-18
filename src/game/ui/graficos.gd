class_name Graficos
extends RefCounted
## Opciones gráficas (proceso/70-rendimiento-y-red): preset y opciones sueltas (sombras, escala
## de la resolución, distancia del detalle, calidad de la animación, efectos, sincronización
## vertical y tope de cuadros). Los valores de cada nivel están en data/graficos.json; lo elegido
## se guarda en user://opciones.cfg, sección [graficos] (Opciones.guardar). Solo imagen.

const OPCIONES := ["sombras", "escala_pct", "lod", "animacion", "efectos", "vsync", "tope_fps"]

static var _cfg := {}
static var preset := ""
static var sombras := ""
static var escala_pct := 100
static var lod := ""
static var animacion := ""
static var efectos := ""
static var vsync := true
static var tope_fps := 0
## --- luz por bioma (proceso/107) --- «Luz suave»: la luz de antes (proceso/76–93), sin la viva de
## cada bioma. Aparte de los presets (es un gusto, no cuesta cuadros).
static var luz_suave := false
## --- proceso 115 --- Estilo de la niebla de guerra (data/vista_combate.json → niebla.estilos):
## «pizarra» (como el AoE4) o «gouache». Aparte de los presets: no cuesta cuadros.
static var niebla_estilo := ""
## Pisa la sincronización vertical y el tope (mediciones de cuadros: tools/aldeanos_animados.gd).
static var sin_tope := false
## Sube cada vez que algo cambia: las figuras animadas rehacen su nivel de detalle y su sombra.
static var version := 0


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/graficos.json"))
		_cfg = raw if raw is Dictionary else {}
		if preset == "":
			restablecer()
	return _cfg


## Los valores de fábrica: el preset inicial de data/graficos.json.
static func restablecer() -> void:
	usar_preset(str(cfg().get("preset_inicial", "alto")))
	luz_suave = bool(cfg().get("luz_suave_inicial", false)) # --- luz por bioma (proceso/107) ---
	niebla_estilo = niebla_inicial() # --- proceso 115 ---


## --- proceso 115 --- El estilo de niebla de fábrica y la lista de estilos (clave → nombre).
static func niebla_inicial() -> String:
	return str(EfectosCombate.cfg().get("niebla", {}).get("estilo_inicial", "pizarra"))


static func niebla_estilos() -> Dictionary:
	var out := {}
	var est: Dictionary = EfectosCombate.cfg().get("niebla", {}).get("estilos", {})
	for k: String in est:
		out[k] = str((est[k] as Dictionary).get("nombre", k))
	return out


static func usar_preset(nombre: String) -> void:
	var p: Dictionary = (cfg().get("presets", {}) as Dictionary).get(nombre, {})
	if p.is_empty():
		return
	preset = nombre
	sombras = str(p["sombras"])
	escala_pct = int(p["escala_pct"])
	lod = str(p["lod"])
	animacion = str(p["animacion"])
	efectos = str(p["efectos"])
	vsync = bool(p["vsync"])
	tope_fps = int(p["tope_fps"])


## El preset que coincide con lo elegido, o «personalizado».
static func preset_actual() -> String:
	var presets: Dictionary = cfg().get("presets", {})
	for n: String in presets:
		var p: Dictionary = presets[n]
		if p["sombras"] == sombras and int(p["escala_pct"]) == escala_pct and p["lod"] == lod and p["animacion"] == animacion \
				and p["efectos"] == efectos and bool(p["vsync"]) == vsync and int(p["tope_fps"]) == tope_fps:
			return n
	return "personalizado"


static func nivel(opcion: String, nombre := "") -> Dictionary:
	var tabla: Dictionary = cfg().get(opcion, {})
	if nombre == "":
		nombre = str({"sombras": sombras, "lod": lod, "animacion": animacion, "efectos": efectos}.get(opcion, ""))
	if tabla.has(nombre):
		return tabla[nombre]
	return tabla.values()[0] if not tabla.is_empty() else {}


static func cargar(cf: ConfigFile) -> void:
	cfg()
	var p := str(cf.get_value("graficos", "preset", preset))
	if p != "personalizado":
		usar_preset(p)
	sombras = _valido("sombras", str(cf.get_value("graficos", "sombras", sombras)), sombras)
	escala_pct = clampi(int(cf.get_value("graficos", "escala_pct", escala_pct)), 25, 100)
	lod = _valido("lod", str(cf.get_value("graficos", "lod", lod)), lod)
	animacion = _valido("animacion", str(cf.get_value("graficos", "animacion", animacion)), animacion)
	efectos = _valido("efectos", str(cf.get_value("graficos", "efectos", efectos)), efectos)
	vsync = bool(cf.get_value("graficos", "vsync", vsync))
	tope_fps = maxi(0, int(cf.get_value("graficos", "tope_fps", tope_fps)))
	luz_suave = bool(cf.get_value("graficos", "luz_suave", luz_suave))
	var ne := str(cf.get_value("graficos", "niebla_estilo", niebla_estilo)) # --- proceso 115 ---
	niebla_estilo = ne if niebla_estilos().has(ne) else niebla_inicial()
	preset = preset_actual()


static func _valido(opcion: String, v: String, si_no: String) -> String:
	return v if (cfg().get(opcion, {}) as Dictionary).has(v) else si_no


static func guardar(cf: ConfigFile) -> void:
	cfg()
	cf.set_value("graficos", "preset", preset_actual())
	cf.set_value("graficos", "sombras", sombras)
	cf.set_value("graficos", "escala_pct", escala_pct)
	cf.set_value("graficos", "lod", lod)
	cf.set_value("graficos", "animacion", animacion)
	cf.set_value("graficos", "efectos", efectos)
	cf.set_value("graficos", "vsync", vsync)
	cf.set_value("graficos", "tope_fps", tope_fps)
	cf.set_value("graficos", "luz_suave", luz_suave)
	cf.set_value("graficos", "niebla_estilo", niebla_estilo) # --- proceso 115 ---


# ---------------------------------------------------------------- Aplicar

## Aplica todo a la partida de `main` (el sol, el ambiente y la ventana) y a las figuras.
static func aplicar(main: Node) -> void:
	cfg()
	version += 1
	var vp := main.get_viewport()
	# --- luz por bioma (proceso/107) --- luz viva o suave: si cambió en la partida, se rehace el
	# ambiente (luz, cielo, niebla, posproceso) y el suelo; el pasto toma la nueva en la próxima.
	if luz_suave == Ambiente.luz_viva:
		Ambiente.poner_luz_viva(not luz_suave)
		var s0: Variant = main.get("sim")
		if s0 != null and main.has_method("_apply_ambiente"):
			main.call("_apply_ambiente", str(s0.get("skin")))
			var v0: Variant = main.get("view")
			if v0 is WorldView:
				(v0 as WorldView).aplicar_suelo_ambiente()
	# --- proceso 115 --- estilo de la niebla: si cambió en la partida, se rehacen sus materiales.
	var vn: Variant = main.get("view")
	if vn is WorldView and (vn as WorldView).get_meta("niebla_estilo", "") != niebla_estilo:
		(vn as WorldView).set_meta("niebla_estilo", niebla_estilo)
		(vn as WorldView).aplicar_niebla()
	# Sombras del sol.
	var so := nivel("sombras")
	var sun: Variant = main.get("_sun")
	if sun is DirectionalLight3D:
		var s := sun as DirectionalLight3D
		s.shadow_enabled = bool(so.get("activo", true))
		s.directional_shadow_max_distance = float(so.get("distancia", 110))
		var div := int(so.get("divisiones", 4))
		s.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if div >= 4 else (DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if div == 2 else DirectionalLight3D.SHADOW_ORTHOGONAL)
		# --- realismo 2 (proceso/78) --- sombra blanda lejos del pie (PCSS) y cascadas para la cámara del RTS
		s.light_angular_distance = float(so.get("angulo", 0.0))
		s.directional_shadow_blend_splits = bool(so.get("mezcla", false))
		var cortes: Array = so.get("cortes", [])
		if cortes.size() >= 3:
			s.directional_shadow_split_1 = float(cortes[0])
			s.directional_shadow_split_2 = float(cortes[1])
			s.directional_shadow_split_3 = float(cortes[2])
	_sombra_d = -1.0 # --- proceso/119 --- la distancia por el zoom se vuelve a calcular en el cuadro
	RenderingServer.directional_shadow_atlas_set_size(int(so.get("tamano", 8192)), true)
	RenderingServer.directional_soft_shadow_filter_set_quality(clampi(int(so.get("filtro", 3)), 0, 5) as RenderingServer.ShadowQuality)
	AldeanoAnimado.sombra_personas = bool(so.get("personas", true)) and bool(so.get("activo", true))
	AldeanoAnimado.sombra_lejos = bool(so.get("personas_lejos", false)) and AldeanoAnimado.sombra_personas
	# Resolución del 3D.
	vp.scaling_3d_scale = clampf(escala_pct / 100.0, 0.25, 1.0)
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if escala_pct < 100 else Viewport.SCALING_3D_MODE_BILINEAR
	# Detalle.
	var lo := nivel("lod")
	vp.mesh_lod_threshold = float(lo.get("umbral", 1.0))
	AldeanoAnimado.lod_k = float(lo.get("k", 1.0))
	# Animación.
	AldeanoAnimado.calidad(float(nivel("animacion").get("k", 1.0)))
	# Efectos.
	var ef := nivel("efectos")
	var env: Variant = main.get("_env")
	if env is Environment:
		(env as Environment).ssao_enabled = bool(ef.get("ssao", true))
		(env as Environment).glow_enabled = bool(ef.get("glow", true))
		(env as Environment).ssil_enabled = bool(ef.get("ssil", false)) # --- realismo (proceso/76) ---
	WorldView.calidad_suelo = int(ef.get("suelo", 2)) # --- realismo 2 (proceso/78) ---
	WorldView.ssr_agua = bool(ef.get("ssr_agua", false))
	GranoSuelo.calidad(int(ef.get("grano", 3))) # --- arte y detalle (proceso/81) ---
	MaterialEdificio.calidad(int(ef.get("materiales", 2))) # --- materiales (proceso/93) ---
	Utileria.calidad(int(ef.get("utileria", 3)))
	VidaAmbiente.calidad(int(ef.get("vida", 3))) # --- proceso/125 --- bandadas, humo, corral y polvo
	MurallaKit.en_preset = bool(ef.get("murallas_kit", true)) # --- proceso 100 --- kit modular de murallas
	Senales.en_preset = bool(ef.get("senales", true)) # --- proceso/118 --- señales de papel (prendidas en todos: es lectura)
	Granjas.calidad(int(ef.get("granjas", 2))) # --- proceso 109 --- granjas (los campos nuevos)
	var wv: Variant = main.get("view")
	if wv is WorldView and (wv as WorldView).ground_mat != null:
		(wv as WorldView).ground_mat.set_shader_parameter("calidad", WorldView.calidad_suelo)
	var ms := int(ef.get("msaa", 2))
	vp.msaa_3d = Viewport.MSAA_4X if ms >= 4 else (Viewport.MSAA_2X if ms >= 2 else Viewport.MSAA_DISABLED)
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if bool(ef.get("fxaa", true)) else Viewport.SCREEN_SPACE_AA_DISABLED
	# --- realismo 2 (proceso/78) --- antialias: SMAA (más nítido que FXAA) o el temporal de FSR 2 a
	# resolución completa, con nitidez; el temporal calma el titilar de las hojas recortadas.
	match str(ef.get("aa", "")):
		"smaa":
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
		"fsr2":
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
			vp.msaa_3d = Viewport.MSAA_DISABLED
			if escala_pct >= 100:
				vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2
				vp.scaling_3d_scale = 1.0
			vp.fsr_sharpness = float(ef.get("nitidez", 0.2))
	if str(ef.get("aa", "")) != "fsr2" and vp.scaling_3d_mode == Viewport.SCALING_3D_MODE_FSR2:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if escala_pct < 100 else Viewport.SCALING_3D_MODE_BILINEAR
	var agua: Variant = (wv as WorldView).get("_water_mat") if wv is WorldView else null
	if agua is ShaderMaterial:
		AguaVista.preset(agua as ShaderMaterial, ef) # --- proceso/126 --- reflejos por preset (ssr_on y lo demás)
	# Cuadros.
	if sin_tope:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = 0
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
		Engine.max_fps = tope_fps


## --- proceso/119 --- Las sombras del sol cubren lo que se ve con el zoom de la cámara y no más:
## `distancia` del nivel queda como tope y `por_zoom` (data/graficos.json) la ajusta a
## `k × distancia de la cámara + mas` (en profundidad de la vista: con el zoom inicial, la orilla de
## arriba de la pantalla está a 1,7 × la distancia). Las cascadas se reparten con `cortes` sobre esa
## distancia. Antes la cuarta cascada (de 49 a 110 casillas) no se veía con el zoom de juego y
## dibujaba todo lo que había ahí. Se cambia de a pasos de `paso` casillas (al hacer zoom).
static var _sombra_d := -1.0
static var _sombra_sol := 0
static var por_zoom_on := true # (tools/fps_partida.gd --sombras_fijas: la distancia fija de antes, para comparar)


static func sombras_por_zoom(sun: DirectionalLight3D, dist_cam: float) -> void:
	if sun == null or not sun.shadow_enabled or not por_zoom_on:
		return
	var so := nivel("sombras")
	var pz: Dictionary = so.get("por_zoom", {})
	if pz.is_empty():
		return
	var paso := maxf(1.0, float(pz.get("paso", 4)))
	var d := minf(float(so.get("distancia", 110)), ceilf((dist_cam * float(pz.get("k", 2.2)) + float(pz.get("mas", 6))) / paso) * paso)
	# Con la cámara lejos (zoom abierto), dos cascadas en lugar de cuatro: lo de cerca ya está lejos.
	var dos := pz.has("dos_desde") and int(so.get("divisiones", 4)) >= 4 and dist_cam > float(pz["dos_desde"])
	if dos:
		d += 0.5 # (para distinguir el cambio de modo con la misma distancia)
	if d == _sombra_d and sun.get_instance_id() == _sombra_sol:
		return
	_sombra_d = d
	_sombra_sol = sun.get_instance_id() # (otra partida, otro sol)
	sun.directional_shadow_max_distance = d
	if int(so.get("divisiones", 4)) >= 4:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if dos else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	var cortes: Array = pz.get("cortes_dos" if dos else "cortes", [])
	if cortes.size() >= 1:
		sun.directional_shadow_split_1 = float(cortes[0])
	if cortes.size() >= 3:
		sun.directional_shadow_split_2 = float(cortes[1])
		sun.directional_shadow_split_3 = float(cortes[2])


# ---------------------------------------------------------------- Panel

## El panel «Gráficos» del diálogo de opciones (Opciones.dialogo lo muestra con su botón).
static func panel(main: Node) -> VBoxContainer:
	cfg()
	var box := VBoxContainer.new()
	box.name = "Graficos"
	box.add_theme_constant_override("separation", 8)
	box.custom_minimum_size = Vector2(620, 0)
	var ctls := {}
	var ref := [] # el refresco se arma al final; las lambdas capturan la lista, no la variable
	var cambio := func() -> void:
		preset = preset_actual()
		aplicar(main)
		if not ref.is_empty():
			(ref[0] as Callable).call()

	Opciones._seccion(box, "Calidad")
	var pr := OptionButton.new()
	pr.name = "Preset"
	var nombres: Dictionary = cfg().get("nombres_preset", {})
	var lista: Array = (cfg().get("presets", {}) as Dictionary).keys() + ["personalizado"]
	for n: String in lista:
		pr.add_item(str(nombres.get(n, n)))
	pr.item_selected.connect(func(i: int) -> void:
		if lista[i] == "personalizado":
			return
		usar_preset(lista[i])
		cambio.call())
	Opciones._fila(box, "Preset", pr)
	ctls["preset"] = pr

	Opciones._seccion(box, "Opciones")
	for op: String in ["sombras", "lod", "animacion", "efectos"]:
		var ob := OptionButton.new()
		ob.name = op.capitalize()
		var claves: Array = (cfg().get(op, {}) as Dictionary).keys()
		for k: String in claves:
			ob.add_item(str((cfg()[op][k] as Dictionary).get("nombre", k)))
		var o := op
		ob.item_selected.connect(func(i: int) -> void:
			_poner(o, claves[i])
			cambio.call())
		Opciones._fila(box, {"sombras": "Sombras", "lod": "Distancia del detalle", "animacion": "Calidad de la animación", "efectos": "Efectos"}[op], ob)
		ctls[op] = ob
	var esc := OptionButton.new()
	var escalas: Array = cfg().get("escalas_pct", [100])
	for e in escalas:
		esc.add_item("%d %%" % int(e))
	esc.item_selected.connect(func(i: int) -> void:
		escala_pct = int(escalas[i])
		cambio.call())
	Opciones._fila(box, "Escala de la resolución 3D", esc)
	ctls["escala_pct"] = esc
	var vs := Opciones._interruptor()
	vs.toggled.connect(func(on: bool) -> void:
		if on != vsync:
			vsync = on
			cambio.call())
	Opciones._fila(box, "Sincronización vertical", vs)
	ctls["vsync"] = vs
	var tp := OptionButton.new()
	var topes: Array = cfg().get("topes_fps", [0])
	for t in topes:
		tp.add_item("Sin tope" if int(t) == 0 else "%d" % int(t))
	tp.item_selected.connect(func(i: int) -> void:
		tope_fps = int(topes[i])
		cambio.call())
	Opciones._fila(box, "Tope de cuadros por segundo", tp)
	ctls["tope_fps"] = tp
	var lz := Opciones._interruptor() # --- luz por bioma (proceso/107) ---
	lz.name = "LuzSuave"
	lz.toggled.connect(func(on: bool) -> void:
		if on != luz_suave:
			luz_suave = on
			cambio.call())
	Opciones._fila(box, "Luz suave (la de antes)", lz)
	ctls["luz_suave"] = lz
	var nbo := OptionButton.new() # --- proceso 115 --- estilo de la niebla
	nbo.name = "NieblaEstilo"
	var estilos := niebla_estilos()
	for k: String in estilos:
		nbo.add_item(str(estilos[k]))
	nbo.item_selected.connect(func(i: int) -> void:
		var k: String = estilos.keys()[i]
		if k != niebla_estilo:
			niebla_estilo = k
			cambio.call())
	Opciones._fila(box, "Niebla", nbo)
	ctls["niebla_estilo"] = nbo

	var fps := Label.new()
	fps.name = "Cuadros"
	fps.add_theme_font_size_override("font_size", Hud.ts(15))
	fps.add_theme_color_override("font_color", Palette.UI_DIM)
	box.add_child(fps)
	var t := Timer.new()
	t.wait_time = 0.5
	t.autostart = true
	t.timeout.connect(func() -> void:
		if box.is_visible_in_tree():
			fps.text = "Ahora: %d cuadros por segundo · %s" % [Engine.get_frames_per_second(), RenderingServer.get_video_adapter_name()])
	box.add_child(t)

	var refrescar := func() -> void:
		(ctls["preset"] as OptionButton).selected = maxi(0, lista.find(preset_actual()))
		for op: String in ["sombras", "lod", "animacion", "efectos"]:
			(ctls[op] as OptionButton).selected = maxi(0, (cfg().get(op, {}) as Dictionary).keys().find(_valor(op)))
		(ctls["escala_pct"] as OptionButton).selected = _cercano(escalas, escala_pct)
		(ctls["vsync"] as Button).set_pressed_no_signal(vsync)
		(ctls["vsync"] as Button).text = "Sí" if vsync else "No"
		(ctls["tope_fps"] as OptionButton).selected = _cercano(topes, tope_fps)
		(ctls["luz_suave"] as Button).set_pressed_no_signal(luz_suave)
		(ctls["luz_suave"] as Button).text = "Sí" if luz_suave else "No"
		(ctls["niebla_estilo"] as OptionButton).selected = maxi(0, niebla_estilos().keys().find(niebla_estilo))
	ref.append(refrescar)
	refrescar.call()
	box.visibility_changed.connect(func() -> void:
		if box.visible:
			refrescar.call())
	return box


static func _poner(op: String, v: String) -> void:
	match op:
		"sombras":
			sombras = v
		"lod":
			lod = v
		"animacion":
			animacion = v
		"efectos":
			efectos = v


static func _valor(op: String) -> String:
	return str({"sombras": sombras, "lod": lod, "animacion": animacion, "efectos": efectos}.get(op, ""))


static func _cercano(lista: Array, v: int) -> int:
	var mejor := 0
	for i in lista.size():
		if absi(int(lista[i]) - v) < absi(int(lista[mejor]) - v):
			mejor = i
	return mejor

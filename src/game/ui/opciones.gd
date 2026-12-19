class_name Opciones
extends RefCounted
## Opciones del jugador (docs/diseno/interfaz/00-auditoria.md, P1, P2 y P15).
##
## Se guardan en user://opciones.cfg (ConfigFile) y se aplican al arrancar. El mismo
## diálogo se abre desde el menú principal y desde la pausa. Las capturas y las pruebas
## (--shot, --autotest) no leen ni escriben el archivo, para que salgan siempre iguales;
## --escala=, --paleta= y --barras=1 las fijan a mano.

const RUTA := "user://opciones.cfg"
## Resolución de diseño del HUD: a 1920×1080 una unidad de la interfaz es un píxel.
const BASE := Vector2(1920, 1080)
## Escalas de la opción; 0 es "automática".
const ESCALAS: Array[float] = [0.0, 0.8, 1.0, 1.25, 1.5]
## La automática nunca achica la interfaz por debajo de este factor (a 1366×768 sería 0,71
## y las letras de 12 px quedarían en 8,5 px reales)…
const AUTO_MIN := 0.85
## …ni la agranda tanto que no entre en una pantalla lógica de 1280×720.
const MIN_LOGICO := Vector2(1280, 720)

static var escala := 0.0
## --- texto grande --- (proceso/46) Agranda la letra de la interfaz (Hud.ts; data/interfaz.json).
static var texto_grande := false
static var paleta := "normal"
static var fondo_retrato := "" # --- aldeanos por retrato --- equipo, pueblo u original; vacío: el de data/retratos.json
static var general := 100.0
static var musica := 100.0
static var efectos := 100.0
static var ambiente := 100.0
## --- proceso/113 --- Volumen de la interfaz (órdenes, elegir, avisos), aparte de los efectos del mundo.
static var interfaz := 100.0
## --- proceso/113 --- Respuesta y accesibilidad: destellos (el blanco que se aclara al recibir, el
## fogonazo del arma de fuego y el parpadeo del aro del blanco), sacudida de la cámara con los impactos
## grandes, sangre (sutil, apagada de fábrica) y el +N al entregar recursos.
static var destellos := true
static var sacudida := true
static var sangre := false
static var numeros_recurso := true
static var bordes := true
static var velocidad_camara := 100.0
## --- proceso/126 --- cámara con peso: el suavizado (aceleración, frenado, vuelo a los avisos y
## seguimiento) se puede apagar si marea; la vista panorámica deja alejar más y para la inclinación.
static var suavizado_camara := true
static var vista_panoramica := false
static var pantalla_completa := false
## --- proceso 72 --- Efectos de combate: "alta" o "baja" (data/vista_combate.json → calidad).
static var efectos_calidad := "alta"
const EFECTOS_CALIDAD := ["alta", "baja"]
static var barras_siempre := false
## --- veterano ronda 5 --- barras de las unidades sanas que pelean (antes, siempre; ahora se elige).
static var barras_pelea := false
## --- proceso/101 --- Indicadores en el mundo (aros, líneas de órdenes, alcances, cuadrícula): de
## fábrica sutiles; «marcados» los pinta más fuertes (data/interfaz.json → indicadores.marcados).
static var indicadores_marcados := false
## --- fluidez 7 --- Estandartes: "" (el de data/arte_base.json), importantes, todas o ninguna.
static var banderas := ""
## --- proceso/121 --- el emblema del jugador (índice de data/emblemas.json); -1: uno de la semilla.
static var emblema := -1
const BANDERAS := ["importantes", "todas", "ninguna"]
# --- aprender --- (proceso/23-como-aoe4/03-aprender-a-jugar.md)
## --- ronda 8 --- Consejos de aprendizaje (src/game/ui/consejos.gd y los de gestión: población,
## parados, recursos que se agotan, granjas vacías). Como en AoE4, la partida común no reta al
## jugador por cómo gasta: "auto" los prende solo en el tutorial y contra la IA fácil; "si" y
## "no" los fuerzan. `consejos` es lo que vale en la partida en curso (aplicar_aprendizaje).
static var aprendizaje := "auto"
static var consejos := false
static var _aprendizaje_auto := false
const APRENDIZAJE := ["auto", "si", "no"]
## Consejo de edificios de producción parados (cola_global.gd; clic derecho en un ícono gris lo apaga).
static var aviso_parados := true
## Nombre debajo del glifo en la grilla de órdenes. Prendido la primera vez: es lo que necesita
## alguien nuevo y estaba escondido en Opciones → Ayuda (jugador nuevo, ronda 4).
static var nombres_grilla := true
## --- proceso 91 --- (C-133 b) Colores del HUD en la partida: "claro" (algodón y tinta, como el menú)
## u "oscuro" (el de antes). Vacío: el de data/interfaz.json → hud_estilo.tema_hud.
static var tema_hud := ""
## --- proceso/106 --- Disposición del HUD: "compacta" (una banda abajo, como el AoE4) o "clasica"
## (la de antes, «HUD clásico»). Vacío: la de data/interfaz.json → hud_estilo.disposicion.
static var disposicion_hud := ""
## --- proceso/106 --- «Colores por edad (clásico)»: la casilla de la grilla de papel con la franja de
## la edad, en lugar del color por categoría con el glifo dorado (EstadoCasilla.por_categoria).
static var colores_por_edad := false
## --- proceso/131 --- «¿Voy ganando?»: la barra del poder comparado (PoderPartida), jugando y en el
## observador. De fábrica, las dos prendidas (data/interfaz.json → poder.*_de_fabrica; por qué, en
## proceso/131-tropas-y-poder). Jugando solo usa lo que el jugador vio del rival.
static var poder_jugador := true
static var poder_observador := true
## Última dificultad elegida en el menú; la primera vez, Fácil.
static var dificultad := "facil"
## Últimas opciones de partida del menú (sitios, hitos, tiempo_limite_min, recursos,
## ubicacion_equipos); vacío = las de reglas.json → opciones_partida.menu.
static var partida := {}
# --- fin aprender ---
# --- ronda 6 ---
## Partidas ganadas contra la IA por dificultad ({"facil": 2}): la pantalla de fin festeja la
## primera y ofrece la dificultad siguiente (jugador nuevo, ronda 6). «Restablecer» no lo borra.
static var victorias := {}
# --- fin ronda 6 ---
## Si es verdadero, guardar() no escribe (capturas y pruebas).
static var solo_lectura := false


# ---------------------------------------------------------------- Archivo


## --- proceso 91 --- Tema del HUD: el que eligió el jugador o el de los datos.
static func tema_hud_efectivo() -> String:
	if tema_hud == "claro" or tema_hud == "oscuro":
		return tema_hud
	var path := "res://data/interfaz.json"
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	return str((all as Dictionary).get("hud_estilo", {}).get("tema_hud", "claro")) if all is Dictionary else "claro"


## --- proceso/106 --- Disposición del HUD: la que eligió el jugador o la de los datos.
static func disposicion_hud_efectiva() -> String:
	if disposicion_hud == "compacta" or disposicion_hud == "clasica":
		return disposicion_hud
	var path := "res://data/interfaz.json"
	var all: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	return str((all as Dictionary).get("hud_estilo", {}).get("disposicion", "compacta")) if all is Dictionary else "compacta"


## --- ronda 8 --- Recalcula `consejos` para la partida. `auto_on` (tutorial o IA fácil) lo fija
## el HUD al empezar; sin él, se usa el último.
static func aplicar_aprendizaje(auto_on: Variant = null) -> void:
	if auto_on != null:
		_aprendizaje_auto = bool(auto_on)
	consejos = aprendizaje == "si" or (aprendizaje == "auto" and _aprendizaje_auto)

static func cargar(ruta: String = RUTA) -> void:
	var cf := ConfigFile.new()
	if cf.load(ruta) != OK:
		return
	escala = float(cf.get_value("interfaz", "escala", escala))
	texto_grande = bool(cf.get_value("interfaz", "texto_grande", texto_grande)) # --- texto grande ---
	paleta = str(cf.get_value("interfaz", "paleta", paleta))
	fondo_retrato = str(cf.get_value("interfaz", "fondo_retrato", fondo_retrato))
	barras_siempre = bool(cf.get_value("interfaz", "barras_siempre", barras_siempre))
	barras_pelea = bool(cf.get_value("interfaz", "barras_pelea", barras_pelea)) # --- veterano ronda 5 ---
	indicadores_marcados = bool(cf.get_value("interfaz", "indicadores_marcados", indicadores_marcados)) # --- proceso/101 ---
	banderas = str(cf.get_value("interfaz", "banderas", banderas)) # --- fluidez 7 ---
	emblema = int(cf.get_value("interfaz", "emblema", emblema)) # --- proceso/121 ---
	tema_hud = str(cf.get_value("interfaz", "tema_hud", tema_hud)) # --- proceso 91 ---
	disposicion_hud = str(cf.get_value("interfaz", "disposicion_hud", disposicion_hud)) # --- proceso/106 ---
	colores_por_edad = bool(cf.get_value("interfaz", "colores_por_edad", colores_por_edad)) # --- proceso/106 ---
	poder_jugador = bool(cf.get_value("interfaz", "poder_jugador", poder_jugador)) # --- proceso/131 ---
	poder_observador = bool(cf.get_value("interfaz", "poder_observador", poder_observador))
	general = float(cf.get_value("sonido", "general", general))
	musica = float(cf.get_value("sonido", "musica", musica))
	efectos = float(cf.get_value("sonido", "efectos", efectos))
	ambiente = float(cf.get_value("sonido", "ambiente", ambiente))
	interfaz = float(cf.get_value("sonido", "interfaz", interfaz)) # --- proceso/113 ---
	destellos = bool(cf.get_value("pantalla", "destellos", destellos))
	sacudida = bool(cf.get_value("pantalla", "sacudida", sacudida))
	sangre = bool(cf.get_value("pantalla", "sangre", sangre))
	numeros_recurso = bool(cf.get_value("pantalla", "numeros_recurso", numeros_recurso))
	bordes = bool(cf.get_value("camara", "bordes", bordes))
	velocidad_camara = float(cf.get_value("camara", "velocidad", velocidad_camara))
	suavizado_camara = bool(cf.get_value("camara", "suavizado", suavizado_camara)) # --- proceso/126 ---
	vista_panoramica = bool(cf.get_value("camara", "panoramica", vista_panoramica))
	pantalla_completa = bool(cf.get_value("pantalla", "completa", pantalla_completa))
	efectos_calidad = str(cf.get_value("pantalla", "efectos", efectos_calidad)) # --- proceso 72 ---
	if not EFECTOS_CALIDAD.has(efectos_calidad):
		efectos_calidad = "alta"
	aprendizaje = str(cf.get_value("ayuda", "aprendizaje", aprendizaje)) # --- ronda 8 ---
	if not APRENDIZAJE.has(aprendizaje):
		aprendizaje = "auto"
	aplicar_aprendizaje()
	aviso_parados = bool(cf.get_value("ayuda", "aviso_parados", aviso_parados)) # --- frente 1 ---
	nombres_grilla = bool(cf.get_value("ayuda", "nombres_grilla", nombres_grilla))
	dificultad = str(cf.get_value("partida", "dificultad", dificultad))
	var po: Variant = cf.get_value("partida", "opciones", partida)
	if po is Dictionary:
		partida = po
	var vi: Variant = cf.get_value("logros", "victorias", victorias) # --- ronda 6 ---
	if vi is Dictionary:
		victorias = vi
	EstadoCasilla.nombres = nombres_grilla
	EstadoCasilla.por_categoria = not colores_por_edad # --- proceso/106 ---
	Teclas.cargar(cf) # --- veterano ronda 4 ---
	Graficos.cargar(cf) # --- rendimiento 70 ---


static func guardar(ruta: String = RUTA) -> void:
	if solo_lectura:
		return
	var cf := ConfigFile.new()
	cf.set_value("interfaz", "escala", escala)
	cf.set_value("interfaz", "texto_grande", texto_grande) # --- texto grande ---
	cf.set_value("interfaz", "paleta", paleta)
	cf.set_value("interfaz", "fondo_retrato", fondo_retrato)
	cf.set_value("interfaz", "barras_siempre", barras_siempre)
	cf.set_value("interfaz", "barras_pelea", barras_pelea) # --- veterano ronda 5 ---
	cf.set_value("interfaz", "indicadores_marcados", indicadores_marcados) # --- proceso/101 ---
	cf.set_value("interfaz", "banderas", banderas) # --- fluidez 7 ---
	cf.set_value("interfaz", "emblema", emblema) # --- proceso/121 ---
	cf.set_value("interfaz", "tema_hud", tema_hud) # --- proceso 91 ---
	cf.set_value("interfaz", "disposicion_hud", disposicion_hud) # --- proceso/106 ---
	cf.set_value("interfaz", "colores_por_edad", colores_por_edad) # --- proceso/106 ---
	cf.set_value("interfaz", "poder_jugador", poder_jugador) # --- proceso/131 ---
	cf.set_value("interfaz", "poder_observador", poder_observador)
	cf.set_value("sonido", "general", general)
	cf.set_value("sonido", "musica", musica)
	cf.set_value("sonido", "efectos", efectos)
	cf.set_value("sonido", "ambiente", ambiente)
	cf.set_value("sonido", "interfaz", interfaz) # --- proceso/113 ---
	cf.set_value("pantalla", "destellos", destellos)
	cf.set_value("pantalla", "sacudida", sacudida)
	cf.set_value("pantalla", "sangre", sangre)
	cf.set_value("pantalla", "numeros_recurso", numeros_recurso)
	cf.set_value("camara", "bordes", bordes)
	cf.set_value("camara", "velocidad", velocidad_camara)
	cf.set_value("camara", "suavizado", suavizado_camara) # --- proceso/126 ---
	cf.set_value("camara", "panoramica", vista_panoramica)
	cf.set_value("pantalla", "completa", pantalla_completa)
	cf.set_value("pantalla", "efectos", efectos_calidad) # --- proceso 72 ---
	cf.set_value("ayuda", "aprendizaje", aprendizaje) # --- ronda 8 ---
	cf.set_value("ayuda", "aviso_parados", aviso_parados) # --- frente 1 ---
	cf.set_value("ayuda", "nombres_grilla", nombres_grilla)
	cf.set_value("partida", "dificultad", dificultad)
	cf.set_value("partida", "opciones", partida)
	cf.set_value("logros", "victorias", victorias) # --- ronda 6 ---
	Teclas.guardar(cf) # --- veterano ronda 4 ---
	Graficos.guardar(cf) # --- rendimiento 70 ---
	cf.save(ruta)


static func restablecer() -> void:
	escala = 0.0
	texto_grande = false # --- texto grande ---
	paleta = "normal"
	fondo_retrato = ""
	general = 100.0
	musica = 100.0
	efectos = 100.0
	ambiente = 100.0
	interfaz = 100.0 # --- proceso/113 ---
	destellos = true
	sacudida = true
	sangre = false
	numeros_recurso = true
	bordes = true
	velocidad_camara = 100.0
	suavizado_camara = true # --- proceso/126 ---
	vista_panoramica = false
	pantalla_completa = false
	efectos_calidad = "alta" # --- proceso 72 ---
	barras_siempre = false
	barras_pelea = false # --- veterano ronda 5 ---
	indicadores_marcados = false # --- proceso/101 ---
	banderas = "" # --- fluidez 7 ---
	disposicion_hud = "" # --- proceso/106 --- (la de fábrica: la compacta)
	colores_por_edad = false # --- proceso/106 ---
	poder_jugador = bool(PoderPartida.cfg().get("jugador_de_fabrica", true)) # --- proceso/131 ---
	poder_observador = bool(PoderPartida.cfg().get("observador_de_fabrica", true))
	EstadoCasilla.por_categoria = true
	aviso_parados = true # --- frente 1 ---
	aprendizaje = "auto" # --- ronda 8 --- (la dificultad elegida no se restablece: no es una opción de este diálogo)
	aplicar_aprendizaje()
	nombres_grilla = true
	EstadoCasilla.nombres = true


# ---------------------------------------------------------------- Aplicar

## Factor de escala total (píxeles reales por unidad de interfaz) para una ventana.
static func factor(win_size: Vector2, e: float = -1.0) -> float:
	if e < 0.0:
		e = escala
	var motor := minf(win_size.x / BASE.x, win_size.y / BASE.y)
	if e > 0.0:
		return motor * e
	var tope := minf(win_size.x / MIN_LOGICO.x, win_size.y / MIN_LOGICO.y)
	return minf(maxf(motor, AUTO_MIN), maxf(tope, motor))


## Porcentaje que da la escala automática en esta ventana (100 % a 1080p).
static func auto_pct(win_size: Vector2) -> int:
	var motor := minf(win_size.x / BASE.x, win_size.y / BASE.y)
	return int(round(factor(win_size, 0.0) / motor * 100.0))


## Estira la interfaz (canvas_items) desde 1920×1080 y le aplica la escala elegida.
## El 3D no se toca: se dibuja siempre a la resolución real.
static func aplicar_escala(win: Window) -> void:
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	win.content_scale_size = Vector2i(BASE)
	var s := Vector2(win.size)
	if s.x < 1.0 or s.y < 1.0:
		return
	var motor := minf(s.x / BASE.x, s.y / BASE.y)
	win.content_scale_factor = factor(s) / motor


## --- texto grande --- Rehace el tema del HUD (Label y botones) con el tamaño nuevo; lo que se
## dibuja a mano (barra de arriba, panel de selección, grilla, fichas) toma Hud.ts en el cuadro siguiente.
static func aplicar_texto(main: Node) -> void:
	var hud: Variant = main.get("hud") if main != null else null
	if hud is Hud and is_instance_valid(hud):
		(hud as Hud).theme = (hud as Hud)._make_theme()
		(hud as Hud).propagate_call("queue_redraw")


static func aplicar_sonido(main: Node) -> void:
	AudioServer.set_bus_volume_db(0, _db(general))
	var au: Variant = main.get("audio") if main != null else null
	if au != null:
		au.set_volume(true, _db(musica))
		au.set_volume(false, _db(efectos))
		au.set_ambient_volume(_db(ambiente))
		au.set_interfaz_volume(_db(interfaz)) # --- proceso/113 ---


static func aplicar_camara(main: Node) -> void:
	var c: Variant = main.get("cam") if main != null else null
	if c != null and is_instance_valid(c) and not bool(main.get("_menu_mode")) and not (main.get("_args") as Dictionary).has("shot"):
		c.edge_pan = bordes


static func aplicar_pantalla() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if pantalla_completa else DisplayServer.WINDOW_MODE_MAXIMIZED)


static func _volumen(k: String) -> float:
	return {"general": general, "musica": musica, "efectos": efectos, "ambiente": ambiente, "interfaz": interfaz}[k]


static func _fijar_volumen(k: String, v: float) -> void:
	match k:
		"general":
			general = v
		"musica":
			musica = v
		"efectos":
			efectos = v
		"ambiente":
			ambiente = v
		"interfaz": # --- proceso/113 ---
			interfaz = v


## --- proceso/113 --- Los interruptores de respuesta y accesibilidad, por nombre.
static func _jugo_get(k: String) -> bool:
	return {"destellos": destellos, "sacudida": sacudida, "sangre": sangre, "numeros_recurso": numeros_recurso}.get(k, false)


static func _jugo_set(k: String, on: bool) -> void:
	match k:
		"destellos":
			destellos = on
		"sacudida":
			sacudida = on
		"sangre":
			sangre = on
		"numeros_recurso":
			numeros_recurso = on


static func _db(pct: float) -> float:
	return linear_to_db(maxf(pct / 100.0, 0.0001))


# ---------------------------------------------------------------- Diálogo

## Arma el diálogo de opciones dentro de `host` y devuelve el panel: mostrarlo u ocultarlo
## muestra u oculta el fondo oscuro, igual que los diálogos de Hud.
static func dialogo(host: Control, main: Node) -> PanelContainer:
	Hud.load_fonts()
	var dim := ColorRect.new()
	dim.color = Color(0.3, 0.18, 0.06, 0.35) if Palette.claro() else Color(0, 0, 0, 0.5) # --- menú colorido ---
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.theme = tema()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.add_child(center)
	var pc := PanelContainer.new()
	var sb := Hud.panel_box(10)
	sb.bg_color = Color(0.075, 0.08, 0.09, 0.97)
	sb.content_margin_left = 34
	sb.content_margin_right = 34
	sb.content_margin_top = 24
	sb.content_margin_bottom = 24
	pc.add_theme_stylebox_override("panel", sb)
	center.add_child(pc)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	pc.add_child(vb)
	var tl := Label.new()
	tl.text = "Opciones"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_override("font", Hud.font_b)
	tl.add_theme_font_size_override("font_size", Hud.ts(30))
	vb.add_child(tl)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 40)
	vb.add_child(cols)
	var izq := VBoxContainer.new()
	izq.add_theme_constant_override("separation", 8)
	cols.add_child(izq)
	var der := VBoxContainer.new()
	der.add_theme_constant_override("separation", 8)
	cols.add_child(der)

	# Interfaz
	_seccion(izq, "Interfaz")
	var esc := OptionButton.new()
	var win := host.get_window()
	esc.add_item("Automática (%d %%)" % auto_pct(Vector2(win.size)))
	for e in ESCALAS.slice(1):
		esc.add_item("%d %%" % int(e * 100.0))
	esc.selected = maxi(0, ESCALAS.find(escala))
	esc.item_selected.connect(func(i: int) -> void:
		escala = ESCALAS[i]
		aplicar_escala(host.get_window()))
	_fila(izq, "Escala de la interfaz", esc)
	# --- texto grande --- (proceso/46) la letra crece al momento en lo que se dibuja; los
	# paneles armados con controles (este diálogo, el menú) la toman al volver a abrirse.
	var tg := _interruptor()
	tg.name = "TextoGrande"
	tg.button_pressed = texto_grande
	tg.toggled.connect(func(on: bool) -> void:
		texto_grande = on
		aplicar_texto(main))
	_fila(izq, "Texto grande", tg)
	var pal := OptionButton.new()
	for m in Palette.MODOS_ORDEN:
		pal.add_item(Palette.MODOS[m]["nombre"])
	pal.selected = maxi(0, Palette.MODOS_ORDEN.find(paleta))
	_fila(izq, "Colores", pal)
	# --- proceso 91 --- (C-133 b) el HUD claro por defecto; el oscuro de antes queda como opción.
	# Se aplica en la próxima partida (el HUD se arma al empezar).
	var th := OptionButton.new()
	th.name = "TemaHud"
	th.add_item("Claro (algodón y tinta)")
	th.add_item("Oscuro (el de antes)")
	th.selected = 1 if tema_hud_efectivo() == "oscuro" else 0
	th.tooltip_text = "Los colores del HUD de la partida. Cambia en la próxima partida."
	th.item_selected.connect(func(i: int) -> void: tema_hud = "oscuro" if i == 1 else "claro")
	_fila(izq, "HUD de la partida", th)
	# --- proceso/106 --- la banda compacta de fábrica; el «HUD clásico» de antes queda como opción.
	var dh := OptionButton.new()
	dh.name = "DisposicionHud"
	dh.add_item("Compacta (una banda abajo)")
	dh.add_item("HUD clásico")
	dh.selected = 1 if disposicion_hud_efectiva() == "clasica" else 0
	dh.tooltip_text = "Compacta: recursos, selección, grilla y minimapa en una banda abajo, como el AoE4. Clásico: la barra de recursos arriba y el minimapa a la izquierda. Cambia en la próxima partida."
	dh.item_selected.connect(func(i: int) -> void: disposicion_hud = "clasica" if i == 1 else "compacta")
	_fila(izq, "Disposición del HUD", dh)
	var muestra := Muestra.new()
	muestra.custom_minimum_size = Vector2(530, 92)
	izq.add_child(muestra)
	pal.item_selected.connect(func(i: int) -> void:
		paleta = Palette.MODOS_ORDEN[i]
		Palette.aplicar(paleta)
		muestra.queue_redraw())
	# --- aldeanos por retrato --- el fondo de los retratos pintados (data/retratos.json → fondo)
	var fondo_ret := OptionButton.new()
	var modos: Array = Retratos.cfg().get("fondo", {}).get("modos", ["equipo", "pueblo", "original"])
	for m: String in modos:
		fondo_ret.add_item(str({"equipo": "Color del jugador", "pueblo": "Tierra del pueblo", "original": "El de la imagen"}.get(m, m)))
	fondo_ret.selected = maxi(0, modos.find(Retratos.modo()))
	fondo_ret.item_selected.connect(func(i: int) -> void: fondo_retrato = modos[i])
	_fila(izq, "Fondo de los retratos", fondo_ret)
	var barras := _interruptor()
	barras.button_pressed = barras_siempre
	barras.toggled.connect(func(on: bool) -> void: barras_siempre = on)
	_fila(izq, "Barras de vida siempre visibles", barras)
	# --- veterano ronda 5 --- por defecto, como AoE4: lo dañado, lo elegido y lo que está bajo el mouse
	var pelea := _interruptor()
	pelea.name = "BarrasPelea"
	pelea.button_pressed = barras_pelea
	pelea.toggled.connect(func(on: bool) -> void: barras_pelea = on)
	_fila(izq, "Barras de las tropas sanas al pelear", pelea)
	# --- proceso/101 --- de fábrica, sutiles y mezclados con la escena; marcados, más fuertes
	var marc := _interruptor()
	marc.name = "IndicadoresMarcados"
	marc.button_pressed = indicadores_marcados
	marc.toggled.connect(func(on: bool) -> void: indicadores_marcados = on)
	_fila(izq, "Indicadores marcados (aros y líneas más fuertes)", marc)
	# --- fluidez 7 --- estandartes con menos ruido (la vista rehace los edificios al cambiar)
	var ban := OptionButton.new()
	ban.name = "Estandartes"
	for t in ["Centros, hitos y cuarteles", "En todos los edificios", "Ocultos"]:
		ban.add_item(t)
	ban.selected = maxi(0, BANDERAS.find(CivMeshes.banderas_modo()))
	ban.item_selected.connect(func(i: int) -> void: banderas = BANDERAS[i])
	_fila(izq, "Estandartes de los edificios", ban)
	# --- proceso/121 --- el emblema propio (en los estandartes, el puntaje y el observador)
	var emb := Emblemas.opciones(200)
	emb.name = "Emblema"
	emb.selected = clampi(emblema + 1, 0, Emblemas.cantidad())
	emb.item_selected.connect(func(i: int) -> void: emblema = i - 1)
	_fila(izq, "Tu emblema", emb)

	# --- aprender --- Ayuda para aprender a jugar
	_seccion(izq, "Ayuda")
	var cons := OptionButton.new() # --- ronda 8 ---
	cons.name = "Aprendizaje"
	for t in ["Tutorial y fácil", "Siempre", "Nunca"]:
		cons.add_item(t)
	cons.selected = maxi(0, APRENDIZAJE.find(aprendizaje))
	cons.tooltip_text = "Avisos que enseñan: población que se llena, edificios parados, recursos que se agotan, granjas vacías, ataques perdidos.\nDe fábrica salen solo en el tutorial y contra la IA fácil."
	cons.item_selected.connect(func(i: int) -> void:
		aprendizaje = APRENDIZAJE[i]
		aplicar_aprendizaje())
	_fila(izq, "Consejos de aprendizaje", cons)
	var nom := _interruptor()
	nom.button_pressed = nombres_grilla
	nom.toggled.connect(func(on: bool) -> void:
		nombres_grilla = on
		EstadoCasilla.nombres = on)
	_fila(izq, "Mostrar nombres en la grilla", nom)
	# --- proceso/106 --- la grilla por categoría (como el AoE4) o la de antes, por edad
	var cpe := _interruptor()
	cpe.name = "ColoresPorEdad"
	cpe.button_pressed = colores_por_edad
	cpe.tooltip_text = "Apagado: cada casilla con el color de su clase (investigar verde, construir verde azulado, entrenar rojizo, habilidades violeta, el resto gris) y el glifo dorado. Prendido: la casilla de papel con la franja de la edad."
	cpe.toggled.connect(func(on: bool) -> void:
		colores_por_edad = on
		EstadoCasilla.por_categoria = not on)
	_fila(izq, "Colores por edad (clásico)", cpe)
	# --- proceso/131 --- «¿Voy ganando?»
	var pj := _interruptor()
	pj.name = "PoderJugador"
	pj.button_pressed = poder_jugador
	pj.tooltip_text = "Una barra fina bajo el reloj: tu ejército (con mejoras y contadores) contra lo que VISTE del rival, y si tu poder sube o baja.\nNo muestra nada que tape la niebla: si no exploraste, no sabe. Apagala si preferís leer la partida solo."
	pj.toggled.connect(func(on: bool) -> void: poder_jugador = on)
	_fila(izq, "Barra «¿voy ganando?»", pj)
	var po := _interruptor()
	po.name = "PoderObservador"
	po.button_pressed = poder_observador
	po.tooltip_text = "En el observador y las repeticiones: la tira empieza por el poder comparado de cada jugador (ejército, economía y edad), con la causa en palabras."
	po.toggled.connect(func(on: bool) -> void: poder_observador = on)
	_fila(izq, "Poder en el observador", po)
	# --- fin aprender ---

	# Sonido
	_seccion(der, "Sonido")
	var sliders := {}
	for s in [["General", "general"], ["Música", "musica"], ["Efectos", "efectos"], ["Interfaz", "interfaz"], ["Ambiente", "ambiente"]]:
		var key: String = s[1]
		sliders[key] = _deslizador(der, s[0], 0, 100, 5, _volumen(key), "%d %%", func(v: float) -> void:
			_fijar_volumen(key, v)
			aplicar_sonido(main))

	# Cámara
	_seccion(der, "Cámara")
	var borde := _interruptor()
	borde.button_pressed = bordes
	borde.toggled.connect(func(on: bool) -> void:
		bordes = on
		aplicar_camara(main))
	_fila(der, "Mover con los bordes de la pantalla", borde)
	var vel := _deslizador(der, "Velocidad", 50, 200, 10, velocidad_camara, "%d %%", func(v: float) -> void: velocidad_camara = v)
	# --- proceso/126 --- cámara con peso
	var suav := _interruptor()
	suav.name = "SuavizadoCamara"
	suav.button_pressed = suavizado_camara
	suav.tooltip_text = "La cámara arranca y frena en un instante, vuela corto a los avisos y sigue con suavidad lo que se le pide.\nApagalo si el movimiento te marea: la cámara se mueve en seco."
	suav.toggled.connect(func(on: bool) -> void: suavizado_camara = on)
	_fila(der, "Suavizado de cámara", suav)
	var pano := _interruptor()
	pano.name = "VistaPanoramica"
	pano.button_pressed = vista_panoramica
	pano.tooltip_text = "Deja alejar la cámara un poco más; al alejarla, mira más desde arriba."
	pano.toggled.connect(func(on: bool) -> void: vista_panoramica = on)
	_fila(der, "Vista panorámica", pano)

	# Pantalla
	_seccion(der, "Pantalla")
	var fs := _interruptor()
	fs.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fs.toggled.connect(func(on: bool) -> void:
		pantalla_completa = on
		aplicar_pantalla())
	_fila(der, "Pantalla completa", fs)
	# --- proceso 72 --- partículas, destello del golpe, humo y sombras del asedio (data/vista_combate.json)
	var efx := OptionButton.new()
	efx.name = "EfectosCombate"
	for t in ["Altos", "Bajos"]:
		efx.add_item(t)
	efx.selected = maxi(0, EFECTOS_CALIDAD.find(efectos_calidad))
	efx.tooltip_text = "Chispas, polvo, humo de las armas de fuego, destello del golpe y sombra de las piedras del asedio.\nEn «Bajos», menos partículas y sin destello, humo ni sombras: para equipos lentos o batallas muy grandes."
	efx.item_selected.connect(func(i: int) -> void: efectos_calidad = EFECTOS_CALIDAD[i])
	_fila(der, "Efectos de combate", efx)
	# --- proceso/113 --- respuesta y accesibilidad (fotosensibilidad: destellos y sacudida)
	var jugo := {}
	for par: Array in [["Destellos", "destellos", "Destellos", "El blanco que se aclara al recibir un golpe, el fogonazo del arma de fuego y el parpadeo del aro del blanco.\nApagalos si los destellos te molestan (fotosensibilidad)."],
			["Sacudida", "sacudida", "Sacudida de cámara", "La cámara tiembla apenas con los impactos grandes cerca del centro: el asedio que cae y el edificio que se derrumba."],
			["Sangre", "sangre", "Sangre (sutil)", "Dos gotas oscuras al recibir un golpe o un tiro. Apagada de fábrica."],
			["NumerosRecurso", "numeros_recurso", "Números de recursos al entregar", "El +N que sube del depósito cuando un aldeano descarga."]]:
		var it := _interruptor()
		it.name = par[0]
		var clave: String = par[1]
		it.button_pressed = bool(_jugo_get(clave))
		it.tooltip_text = par[3]
		it.toggled.connect(func(on: bool) -> void: _jugo_set(clave, on))
		_fila(der, par[2], it)
		jugo[clave] = it

	var nota := Label.new()
	nota.text = "Los colores de las unidades y los edificios cambian desde la próxima partida."
	nota.add_theme_font_size_override("font_size", Hud.ts(15))
	nota.add_theme_color_override("font_color", Palette.UI_DIM)
	vb.add_child(nota)

	var botones := HBoxContainer.new()
	botones.alignment = BoxContainer.ALIGNMENT_CENTER
	botones.add_theme_constant_override("separation", 14)
	vb.add_child(botones)
	var rb := Button.new()
	rb.text = "Restablecer"
	rb.custom_minimum_size = Vector2(200, 0)
	botones.add_child(rb)
	# --- rendimiento 70 --- Gráficos: la misma ventana cambia al panel de gráficos
	var gb := Button.new()
	gb.name = "BotonGraficos"
	gb.text = "Gráficos"
	gb.custom_minimum_size = Vector2(200, 0)
	botones.add_child(gb)
	var graf := Graficos.panel(main)
	graf.visible = false
	vb.add_child(graf)
	vb.move_child(graf, cols.get_index() + 1)
	# --- veterano ronda 4 --- Teclas: la misma ventana cambia a la lista de atajos
	var tb := Button.new()
	tb.name = "BotonTeclas"
	tb.text = "Teclas"
	tb.custom_minimum_size = Vector2(200, 0)
	botones.add_child(tb)
	var teclas := _panel_teclas()
	teclas.visible = false
	vb.add_child(teclas)
	vb.move_child(teclas, cols.get_index() + 1)
	tb.pressed.connect(func() -> void:
		teclas.visible = not teclas.visible
		cols.visible = not teclas.visible
		nota.visible = not teclas.visible
		rb.visible = not teclas.visible
		gb.visible = not teclas.visible # --- rendimiento 70 ---
		tl.text = "Opciones · Teclas" if teclas.visible else "Opciones"
		tb.text = "Volver" if teclas.visible else "Teclas")
	gb.pressed.connect(func() -> void: # --- rendimiento 70 ---
		graf.visible = not graf.visible
		cols.visible = not graf.visible
		nota.visible = not graf.visible
		rb.visible = not graf.visible
		tb.visible = not graf.visible
		tl.text = "Opciones · Gráficos" if graf.visible else "Opciones"
		gb.text = "Volver" if graf.visible else "Gráficos")
	# --- fin veterano ronda 4 ---
	var cb := Button.new()
	cb.text = "Cerrar"
	cb.custom_minimum_size = Vector2(200, 0)
	botones.add_child(cb)
	cb.pressed.connect(func() -> void: pc.visible = false)
	rb.pressed.connect(func() -> void:
		restablecer()
		esc.selected = 0
		tg.button_pressed = false # --- texto grande ---
		pal.selected = 0
		fondo_ret.selected = maxi(0, modos.find(Retratos.modo()))
		barras.button_pressed = false
		pelea.button_pressed = false # --- veterano ronda 5 ---
		cons.button_pressed = true # --- aprender ---
		nom.button_pressed = false
		borde.button_pressed = true
		fs.button_pressed = false
		for k in sliders:
			(sliders[k] as HSlider).value = 100.0
		for k: String in jugo: # --- proceso/113 ---
			(jugo[k] as BaseButton).button_pressed = bool(_jugo_get(k))
		vel.value = 100.0
		suav.button_pressed = true # --- proceso/126 ---
		pano.button_pressed = false
		Palette.aplicar(paleta)
		aplicar_escala(host.get_window())
		aplicar_sonido(main)
		muestra.queue_redraw())

	host.add_child(dim)
	pc.visibility_changed.connect(func() -> void:
		dim.visible = pc.visible
		if not pc.visible:
			guardar()
			if teclas.visible: # --- veterano ronda 4 --- se vuelve a abrir en la vista general
				tb.pressed.emit()
			if graf.visible: # --- rendimiento 70 ---
				gb.pressed.emit()
		else:
			# Encima de todo lo que se haya agregado después (paneles F5–F9, fichas).
			dim.move_to_front()
			esc.set_item_text(0, "Automática (%d %%)" % auto_pct(Vector2(host.get_window().size)))
			cb.grab_focus())
	pc.visible = false
	dim.visible = false
	return pc


# --- veterano ronda 4 ---
## Lista de teclas reasignables (src/game/ui/teclas.gd): clic en una tecla y apretar la nueva.
## Si la nueva ya era de otra acción, se intercambian y se avisa; Esc cancela. Arriba: perfil
## (de fábrica o AoE4), grupos exclusivos y volver a las de fábrica.
static func _panel_teclas() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.name = "Teclas"
	box.add_theme_constant_override("separation", 8)
	var arriba := HBoxContainer.new()
	arriba.add_theme_constant_override("separation", 14)
	box.add_child(arriba)
	var pl := Label.new()
	pl.text = "Perfil"
	arriba.add_child(pl)
	var perf := OptionButton.new()
	perf.name = "Perfil"
	var claves: Array = Teclas.perfiles().keys()
	for k in claves:
		perf.add_item(Teclas.perfiles()[k])
	perf.custom_minimum_size = Vector2(200, 0)
	arriba.add_child(perf)
	var gl := Label.new()
	gl.text = "Grupos exclusivos"
	gl.tooltip_text = "Asignar una unidad a un grupo la saca de los otros, como en AoE4."
	gl.mouse_filter = Control.MOUSE_FILTER_PASS
	arriba.add_child(gl)
	var gx := _interruptor()
	gx.name = "Exclusivos"
	gx.button_pressed = Teclas.grupos_exclusivos
	gx.toggled.connect(func(on: bool) -> void: Teclas.grupos_exclusivos = on)
	arriba.add_child(gx)
	# --- fluidez 5 --- números de daño (el perfil «aoe4» los apaga, como en AoE4)
	var dl := Label.new()
	dl.text = "Números de daño"
	dl.tooltip_text = "El número que sale sobre un golpe fuerte. AoE4 no los muestra: el perfil AoE4 los apaga."
	dl.mouse_filter = Control.MOUSE_FILTER_PASS
	arriba.add_child(dl)
	var dx := _interruptor()
	dx.name = "NumerosDanio"
	dx.button_pressed = Teclas.numeros_danio
	dx.toggled.connect(func(on: bool) -> void: Teclas.numeros_danio = on)
	arriba.add_child(dx)
	# --- fin fluidez 5 ---
	# --- proceso 91 --- (C-132 b) construir por edad (Q W E R = edades I a IV, como el AoE4) o por
	# función (Q economía, W militar, como antes)
	var el := Label.new()
	el.text = "Construir por edad"
	el.tooltip_text = "Sí: con aldeanos, Q W E R abren los edificios de la edad I, II, III y IV, como el AoE4.\nNo: Q abre Economía y W Militar y Defensa, como antes (cada edificio con su tecla fija toda la partida)."
	el.mouse_filter = Control.MOUSE_FILTER_PASS
	arriba.add_child(el)
	var ex := _interruptor()
	ex.name = "PorEdad"
	ex.button_pressed = Teclas.construir_por_edad
	ex.toggled.connect(func(on: bool) -> void: Teclas.construir_por_edad = on)
	arriba.add_child(ex)
	# --- fin proceso 91 ---
	var fab := Button.new()
	fab.name = "Fabrica"
	fab.text = "Volver a las de fábrica"
	arriba.add_child(fab)
	var msg := Label.new()
	msg.name = "Mensaje"
	msg.text = "Clic en una tecla y apretá la nueva (Esc cancela). Mayús, Ctrl y Alt no cambian: Ctrl + grupo asigna, Alt + grupo es el marcador."
	msg.add_theme_font_size_override("font_size", Hud.ts(15))
	msg.add_theme_color_override("font_color", Palette.UI_DIM)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(1080, 0)
	box.add_child(msg)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 34)
	box.add_child(cols)
	# Secciones repartidas en tres columnas, en el orden de data/interfaz.json.
	# --- veterano ronda 5 --- los atajos globales bajo la grilla; los ocho marcadores con los grupos.
	var reparto := {"Grilla de órdenes": 0, "Atajos globales": 0, "Selección": 1, "Paneles": 1, "Grupos de control": 2, "Marcadores de cámara": 2}
	var colv: Array[VBoxContainer] = []
	for i in 3:
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 3)
		cols.add_child(v)
		colv.append(v)
	var botones := {}
	var esperando := [""] # acción que espera su tecla (arreglo: lo cambian las lambdas)
	var refrescar := func() -> void:
		var ch := Teclas.choques()
		for k in botones:
			var b: Button = botones[k]
			var c := Teclas.tecla(k)
			b.text = Teclas.nombre(c) if esperando[0] != k else "Apretá una tecla…"
			var mal := ch.has(c)
			b.add_theme_color_override("font_color", Palette.UI_BAD if mal else (Palette.UI_DIM if c == 0 else Palette.UI_TEXT))
		gx.set_pressed_no_signal(Teclas.grupos_exclusivos)
		gx.text = "Sí" if Teclas.grupos_exclusivos else "No"
		dx.set_pressed_no_signal(Teclas.numeros_danio) # --- fluidez 5 ---
		dx.text = "Sí" if Teclas.numeros_danio else "No"
		ex.set_pressed_no_signal(Teclas.construir_por_edad) # --- proceso 91 ---
		ex.text = "Sí" if Teclas.construir_por_edad else "No"
	var seccion := ""
	for a: Array in Teclas.acciones():
		var v: VBoxContainer = colv[int(reparto.get(a[2], 2))]
		if a[2] != seccion:
			seccion = a[2]
			_seccion(v, seccion)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var l := Label.new()
		l.text = a[1]
		l.add_theme_font_size_override("font_size", Hud.ts(15))
		l.custom_minimum_size = Vector2(250, 0)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := Button.new()
		b.name = a[0]
		b.custom_minimum_size = Vector2(96, 0)
		b.add_theme_font_size_override("font_size", Hud.ts(15))
		var compacto := StyleBoxFlat.new()
		compacto.bg_color = Palette.velo(0.08)
		compacto.set_corner_radius_all(5)
		compacto.content_margin_top = 2
		compacto.content_margin_bottom = 2
		compacto.content_margin_left = 8
		compacto.content_margin_right = 8
		b.add_theme_stylebox_override("normal", compacto)
		var acc: String = a[0]
		b.pressed.connect(func() -> void:
			esperando[0] = acc
			msg.text = "«%s»: apretá la tecla nueva (Esc cancela)." % Teclas.titulo(acc)
			refrescar.call())
		b.gui_input.connect(func(ev: InputEvent) -> void:
			if esperando[0] != acc or not (ev is InputEventKey) or not ev.pressed or ev.echo:
				return
			b.accept_event()
			var code := (ev as InputEventKey).physical_keycode
			if code == 0:
				code = (ev as InputEventKey).keycode
			esperando[0] = ""
			if code == KEY_ESCAPE:
				msg.text = "Sin cambios."
			elif Teclas.reservada(code):
				msg.text = "%s no se puede asignar (Esc, Mayús, Ctrl, Alt y las flechas quedan fijas)." % OS.get_keycode_string(code)
			else:
				var otra := Teclas.asignar(acc, code)
				msg.text = "«%s»: %s." % [Teclas.titulo(acc), Teclas.nombre(code)]
				if otra != "":
					msg.text += " Chocaba con «%s», que pasa a %s." % [Teclas.titulo(otra), Teclas.nombre(Teclas.tecla(otra))]
			refrescar.call())
		b.focus_exited.connect(func() -> void:
			if esperando[0] == acc:
				esperando[0] = ""
				refrescar.call())
		row.add_child(b)
		v.add_child(row)
		botones[acc] = b
	perf.item_selected.connect(func(i: int) -> void:
		Teclas.perfil(claves[i])
		msg.text = "Perfil %s." % Teclas.perfiles()[claves[i]] + (" Grupos exclusivos y sin números de daño, como AoE4." if claves[i] == "aoe4" else "")
		refrescar.call())
	fab.pressed.connect(func() -> void:
		Teclas.de_fabrica()
		perf.selected = maxi(0, claves.find("fabrica"))
		msg.text = "Teclas de fábrica."
		refrescar.call())
	box.visibility_changed.connect(func() -> void:
		if box.visible:
			refrescar.call())
	refrescar.call()
	return box
# --- fin veterano ronda 4 ---


## Interruptor que se lee sin depender del color: dice "Sí" o "No" y cambia de fondo.
static func _interruptor() -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.custom_minimum_size = Vector2(84, 0)
	b.text = "No"
	b.toggled.connect(func(on: bool) -> void: b.text = "Sí" if on else "No")
	var on := StyleBoxFlat.new()
	on.bg_color = Color(Palette.UI_ACCENT, 0.85)
	on.set_corner_radius_all(6)
	on.content_margin_top = 8
	on.content_margin_bottom = 8
	b.add_theme_stylebox_override("pressed", on)
	b.add_theme_stylebox_override("hover_pressed", on)
	b.add_theme_color_override("font_pressed_color", Color("1a1b1d"))
	b.add_theme_color_override("font_hover_pressed_color", Color("1a1b1d"))
	return b


static func _seccion(vb: VBoxContainer, titulo: String) -> void:
	var l := Label.new()
	l.text = titulo
	l.add_theme_font_override("font", Hud.font_b)
	l.add_theme_font_size_override("font_size", Hud.ts(18))
	l.add_theme_color_override("font_color", Palette.UI_ACCENT)
	if vb.get_child_count() > 0:
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, 6)
		vb.add_child(gap)
	vb.add_child(l)


static func _fila(vb: VBoxContainer, texto: String, ctl: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var l := Label.new()
	l.text = texto
	l.custom_minimum_size = Vector2(250, 0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	ctl.custom_minimum_size.x = maxf(ctl.custom_minimum_size.x, 220 if ctl is OptionButton else 0)
	row.add_child(ctl)
	vb.add_child(row)
	return row


static func _deslizador(vb: VBoxContainer, texto: String, lo: float, hi: float, paso: float, val: float, fmt: String, cb: Callable) -> HSlider:
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = paso
	sl.value = val
	sl.custom_minimum_size = Vector2(170, 28)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var v := Label.new()
	v.text = fmt % int(val)
	v.custom_minimum_size = Vector2(56, 0)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	sl.value_changed.connect(func(x: float) -> void:
		v.text = fmt % int(x)
		cb.call(x))
	var row := _fila(vb, texto, sl)
	row.add_child(v)
	return sl


# --- equipos ronda 3 --- interruptores que se leen igual prendidos y apagados
static var _toggle_cache := {}


## Ícono de interruptor: una píldora con la perilla. Prendido, la píldora es del color de
## acento y la perilla va a la derecha; apagado, la píldora es gris claro (antes no se veía
## sobre el fondo oscuro y quedaba solo un punto suelto: "Sitios sagrados ●", ronda 3).
static func interruptor(on: bool, disabled := false) -> Texture2D:
	var key := "%s%s%s" % [on, disabled, Palette.tema_actual] # --- menú colorido --- uno por tema
	if _toggle_cache.has(key):
		return _toggle_cache[key]
	var w := 40
	var h := 22
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var track := Palette.UI_ACCENT if on else Palette.velo(0.28)
	var knob := Color(0.08, 0.08, 0.09) if on else Color(0.92, 0.92, 0.92)
	if Palette.claro(): # --- menú colorido --- (proceso/80) apagado: pista de tinta suave y botón de algodón
		track = Palette.UI_GOOD if on else Color(Palette.UI_DIM, 0.55)
		knob = Color("fffaf0")
	if disabled:
		track.a *= 0.4
		knob.a *= 0.5
	var r := h / 2.0
	var kx := w - r if on else r
	for y in h:
		for x in w:
			var px := x + 0.5
			var py := y + 0.5
			# Píldora: distancia al segmento central; borde suavizado de un píxel.
			var cx := clampf(px, r, w - r)
			var dt := Vector2(px - cx, py - r).length()
			var a_t := clampf(r - dt, 0.0, 1.0)
			var dk := Vector2(px - kx, py - r).length()
			var a_k := clampf(r - 3.0 - dk, 0.0, 1.0)
			var c := Color(track, track.a * a_t)
			if a_k > 0.0:
				c = c.lerp(Color(knob, maxf(c.a, knob.a)), a_k)
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	_toggle_cache[key] = tex
	return tex


## Aplica los íconos de interruptor a un CheckButton suelto (el menú no usa `tema()`).
static func interruptor_en(cb: CheckButton) -> void:
	cb.add_theme_icon_override("checked", interruptor(true))
	cb.add_theme_icon_override("unchecked", interruptor(false))
	cb.add_theme_icon_override("checked_disabled", interruptor(true, true))
	cb.add_theme_icon_override("unchecked_disabled", interruptor(false, true))
	cb.add_theme_icon_override("checked_mirrored", interruptor(true))
	cb.add_theme_icon_override("unchecked_mirrored", interruptor(false))
# --- fin equipos ronda 3 ---


## Tema propio: el diálogo vive tanto en el HUD como en el menú principal.
static func tema() -> Theme:
	var t := Theme.new()
	t.default_font = Hud.font
	# --- equipos ronda 3 --- los mismos interruptores que el menú
	t.set_icon("checked", "CheckButton", interruptor(true))
	t.set_icon("unchecked", "CheckButton", interruptor(false))
	t.set_icon("checked_disabled", "CheckButton", interruptor(true, true))
	t.set_icon("unchecked_disabled", "CheckButton", interruptor(false, true))
	t.default_font_size = Hud.ts(17)
	var btn := StyleBoxFlat.new()
	btn.bg_color = Palette.velo(0.08)
	btn.set_corner_radius_all(6)
	btn.content_margin_left = 16
	btn.content_margin_right = 16
	btn.content_margin_top = 8
	btn.content_margin_bottom = 8
	btn.border_color = Palette.velo(0.12)
	btn.set_border_width_all(1)
	var hov := btn.duplicate() as StyleBoxFlat
	hov.bg_color = Palette.velo(0.14)
	var prs := btn.duplicate() as StyleBoxFlat
	prs.bg_color = Color(Palette.UI_ACCENT, 0.3)
	var foc := btn.duplicate() as StyleBoxFlat
	foc.bg_color = Color(0, 0, 0, 0)
	foc.border_color = Palette.UI_ACCENT
	foc.set_border_width_all(2)
	for cls in ["Button", "OptionButton", "CheckButton"]:
		t.set_stylebox("normal", cls, btn if cls != "CheckButton" else StyleBoxEmpty.new())
		t.set_stylebox("hover", cls, hov if cls != "CheckButton" else StyleBoxEmpty.new())
		t.set_stylebox("pressed", cls, prs if cls != "CheckButton" else StyleBoxEmpty.new())
		if cls != "CheckButton": # --- interfaz pintada --- (proceso/68) botones de papel con filete
			for par in [["normal", btn], ["hover", hov], ["pressed", prs], ["disabled", btn]]:
				var pin := Hud.MARCO.boton(par[0], par[1])
				if pin != null:
					t.set_stylebox(par[0], cls, pin)
		t.set_stylebox("focus", cls, foc)
		t.set_color("font_color", cls, Palette.UI_TEXT)
		t.set_color("font_hover_color", cls, Palette.hover_texto())
		t.set_color("font_pressed_color", cls, Palette.hover_texto())
		t.set_font("font", cls, Hud.font_b)
	t.set_color("font_color", "Label", Palette.UI_TEXT)
	var track := StyleBoxFlat.new()
	track.bg_color = Palette.velo(0.16)
	track.set_corner_radius_all(3)
	track.content_margin_top = 3
	track.content_margin_bottom = 3
	var fill := track.duplicate() as StyleBoxFlat
	fill.bg_color = Palette.UI_ACCENT
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_stylebox("panel", "PopupMenu", Hud.panel_box(6))
	t.set_font("font", "PopupMenu", Hud.font)
	t.set_font_size("font_size", "PopupMenu", Hud.ts(17))
	t.set_color("font_color", "PopupMenu", Palette.UI_TEXT)
	t.set_color("font_hover_color", "PopupMenu", Palette.hover_texto())
	return t


## Muestra de la paleta elegida: equipos con nombre, recursos con su glifo y vida buena y mala.
class Muestra:
	extends Control

	func _draw() -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0.25)
		sb.set_corner_radius_all(6)
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var x := 12.0
		for i in 4:
			var col: Color = Palette.team(i) if Palette.modo != "relativa" else [Palette.RELATIVA["yo"], Palette.RELATIVA["aliado"], Palette.RELATIVA["rival"], Palette.RELATIVA["rival"]][i]
			var nombre: String = Palette.TEAM_NAMES[i] if Palette.modo != "relativa" else ["Vos", "Aliado", "Rival", "Rival"][i]
			draw_rect(Rect2(x, 12, 26, 26), col)
			draw_string(Hud.font, Vector2(x + 32, 31), nombre, HORIZONTAL_ALIGNMENT_LEFT, 74, EstadoCasilla._fit(Hud.font, nombre, Hud.ts(15), 74), Palette.UI_TEXT)
			x += 106
		x = 12.0
		for k in Sim.RES_KINDS:
			Glyphs.draw(self, k, Rect2(x, 50, 28, 28), Palette.RES[k])
			draw_string(Hud.font, Vector2(x + 32, 70), Palette.RES_NAMES[k], HORIZONTAL_ALIGNMENT_LEFT, 74, EstadoCasilla._fit(Hud.font, Palette.RES_NAMES[k], Hud.ts(15), 74), Palette.UI_TEXT)
			x += 106
		var bw := 70.0
		var bx := size.x - bw - 14
		draw_rect(Rect2(bx, 16, bw, 8), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(bx, 16, bw * 0.9, 8), Palette.UI_GOOD)
		draw_rect(Rect2(bx, 34, bw, 8), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(bx, 34, bw * 0.2, 8), Palette.UI_BAD)
		draw_string(Hud.font, Vector2(bx, 66), "Vida", HORIZONTAL_ALIGNMENT_LEFT, bw, Hud.ts(15), Palette.UI_DIM)


# --- ronda 6 ---
## Anota una victoria contra la IA en `dif`. Devuelve [primera contra la IA, primera en `dif`].
static func registrar_victoria(dif: String, ruta: String = RUTA) -> Array:
	var primera := true
	for k in victorias:
		primera = primera and int(victorias[k]) <= 0
	var aqui := int(victorias.get(dif, 0)) <= 0
	victorias[dif] = int(victorias.get(dif, 0)) + 1
	guardar(ruta)
	return [primera, aqui]
# --- fin ronda 6 ---

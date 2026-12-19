extends Node3D
## Arranque y bucle de ticks (docs/06-arquitectura.md, "Bucle").
##
## Argumentos (después de `--`):
##   --aivai            IA contra IA, la cámara sigue al jugador 0
##   --seed=N           semilla del mapa
##   --speed=N          multiplicador de velocidad inicial
##   --shot=ruta.png    guarda una captura y sale
##   --shot-at=S        segundos de juego antes de la captura
##   --estilo=pacifica|normal|acosadora|agresiva  estilo de juego de la IA
##   --cam=x,z,zoom[,inclinación]  posición de cámara para la captura (bX,bZ: relativa a la base propia)
##   --select=tipo      selecciona entidades de ese tipo del jugador local antes de la captura
##   --tipos=a,b,…      con --demo=base_completa, solo esos edificios
##   --neutrales=a,b,…  con --demo=base_completa, además esos neutrales del mapa (dueño -1)
##   --demo=base|base_completa|obras|hitos|animales|batalla|multitud|formacion|camino|bloque|bosque|reunion|llegada|piezas  escena armada para revisar modelos, hitos, animales, combate, el costo de 200 unidades, un grupo en marcha, la gente entre los árboles o los muros, caminos y campos en una ladera (piezas, con --lado=N)
##   --menu             fuerza el menú de inicio (sin argumentos se abre solo)
##   --terreno=<clave de reglas.json "terrenos"> tipo de mapa (pampa, cerro, vados, monte, riqueza; llano, valle, delta…)
##   --bioma=<clave de reglas.json "biomas"> piel de los mapas con forma (andino, mapuche, atlantico, etiope, siames)
##   --civ=clave        civilización propia (tawantinsuyu, mapuches, guaranies, etiopia, palmares, ayutthaya, azar)
##   --rival=clave      civilización de la IA rival
##   --civs=a,b,c,…     partida de 2 a 8 jugadores (el primero es el tuyo; "azar" vale)
##   --equipos=0,1,0,…  equipo de cada lugar (sin esto, todos contra todos)
##   --partida=N        en el menú, tipo de partida preelegido (0 = 1 contra 1, 2 = 3 contra 3…)
##   Opciones de partida (proceso/24, paso 4b; en el menú, "Opciones de partida"). La conquista vale siempre:
##   --sitios=si|no     victoria por sitios sagrados (con "no" los sitios siguen dando riqueza)
##   --hitos=si|no      victoria por hitos: perder la capital y los hitos (con "no", hay que arrasar todo)
##   --tiempo=0|30|45|60  tiempo límite en minutos (0 = sin límite); al cumplirse gana el equipo con más puntos
##   --recursos=normal|medios|altos  recursos iniciales (reglas.json → opciones_partida.recursos)
##   --ubicacion=juntos|mezclados  en partidas de 3 o más, aliados vecinos o alternados en el círculo
##   --pob=100|150|200|250|300  población máxima (C-50 a; reglas.json → opciones_partida.pob_max)
##   --explorado=si|no  mapa explorado desde el principio, como «revelar mapa» de AoE4 (C-50 a)
##   --campana=clave --mision=N  juega una misión de campaña (N desde 0)
##   --dificultad=facil|normal|dificil|experta  (en el menú, la preelige)
##   --nofog            sin niebla de guerra (automático en --aivai)
##   --aprendizaje=auto|si|no  consejos de aprendizaje (Opciones; auto: tutorial y IA fácil)
##   --contar-avisos=MIN  (con --aivai) cuenta los avisos que vería un humano en el lugar del 0 y sale
##   --autotest         prueba de punta a punta con eventos reales de mouse y teclado
##   --animaciones=0|1  gente animada (KayKit) o la figura de antes; pisa data/arte_animaciones.json
##   --montados=0|1     caballos, elefantes, jinetes y animales animados (proceso/63) o lo de antes
##   --compartir=0|1    esqueletos compartidos entre la gente animada que hace lo mismo
##   --grilla=menu      abre el submenú del aldeano (economia, militar) antes de la captura
##   --banco=rec:n,…    fija recursos del jugador antes de la captura (alimento:0,mita:0)
##   --ayuda=N          muestra la ayuda de la casilla N de la grilla (8 = Z) en la captura
##   --colocar=tipo     entra a colocar ese edificio ("hito": el hito económico de la edad II) en el centro de la pantalla
##   --ventana=ANCHOxALTO  ventana de ese tamaño (capturas a otras resoluciones)
##   --escala=auto|0.8|1|1.25|1.5  escala de la interfaz (si no, la de user://opciones.cfg)
##   --paleta=normal|deuteranopia|protanopia|tritanopia|relativa  modo de colores
##   --texto=grande|normal  letra de la interfaz (si no, la de user://opciones.cfg)
##   --barras=1         barras de vida siempre visibles
##   --luz=viva|suave   luz viva por bioma (proceso/107) o la suave de antes (Opciones → Gráficos)
##   --niebla=pizarra|gouache  estilo de la niebla de guerra (proceso/115; Opciones → Gráficos → Niebla)
##   --efectos=alta|baja  efectos de combate (Opciones → Pantalla; data/vista_combate.json → calidad)
##   --nombres=1        nombres en la grilla de órdenes
##   --abrir=opciones   abre el diálogo de opciones (también campanas, arte_guerra, intro, partida, red, creditos y pueblos en el menú; --pueblo=clave preelige)
##   --capturas=dir     la pantalla de pueblos en todos sus estados, temas y texto grande (proceso/108; CapturasPueblos)
##   --hover=, --apretar=, --foco=, --apagar=ITEM con --abrir=pueblos --captura=x.png: una captura de ese estado
##   --bengala=1        tira una bengala propia cerca de la base antes de la captura (con aliados)
##   --formacion=linea  elige la formación de la grilla y la aplica a lo seleccionado antes de la captura
##   --piezas=0        muros, caminos y campos con la maqueta de antes (proceso/64, para comparar)
##   --serie=t1,t2,… [--cams=a;b;…]  capturas a esos segundos (con --shot: ruta_1.png…), cada una con su cámara
##   --granjas-arte=0|1 granjas de proceso/64 o las de proceso/109 (pisa data/arte_granjas.json → activo)
##   --demo=granjas --granjas=N [--ladera=1]  N granjas (20) con su aldeano alrededor del centro, o en las lomas (proceso/109)
##   --observador[=0]   capa del observador y del relator (proceso/94); sale sola con --aivai y en las repeticiones (=0 la apaga)
##   --guardar-repe=ruta  al salir, guarda la repetición ahí (también IA contra IA; con «obs»)
##   --adelantar=S      juega S segundos sin dibujar antes de armar la vista (capturas del observador)
##   --ia_propia=1      la IA juega también por vos, con tu niebla y tu hud (capturas de «¿voy ganando?», proceso/131)
##   --obs=a,b          con --shot: tarjetas, pagina=N, tira=N, vision=N, pelea, director (capturas del observador)
##   --panel=a,b        abre paneles de información antes de la captura (economia, edad, pueblo, sucesos, puntaje, fin, fin-derrota, fin-tiempo, atajos)

const MAX_STEPS_PER_FRAME := 8

var sim: Sim
var view: WorldView
var cam: RtsCamera
var ctrl: Controller
var hud: Hud
var local := 0
var speed := 1.0
var paused := false
var _acc := 0.0
var _args := {}
var _seed := 0
var _shot_done := false
var _menu_mode := false
var _menu: MainMenu
var _errores := RegistroErrores.new() # SCRIPT ERROR → telemetría (proceso/20)
var _drift := 0.0
var audio: GameAudio
var _replay_meta := {}
var _perf_t := 0.0
const REPLAY := "user://ultima_partida.json"
# --- fluidez 6 --- guardar, cargar y repeticiones (src/game/guardado.gd, proceso/30-fluidez/07)
var _cargando := false # re-simulando una carga: no se dibuja ni se atienden teclas
var _prox_autoguardado := 0 # tick del próximo autoguardado
var _nombre_repe := "" # archivo de la repetición de esta partida en user://repeticiones/
var _cine: Cine # --- trailer (proceso/75) --- la toma que se graba (--cine)
# --- modo observador (proceso/94) --- los sucesos que cuenta el observador (en toda partida: van en la
# repetición) y la capa del que mira (IA contra IA, repeticiones y --observador)
var _obs_reg: ObsRegistro = null
var _obs_sim: Sim = null
var _obs: Observador = null
var _guardado_hash := -1 # hash esperado al terminar una carga (-1: no se comprueba)


func _ready() -> void:
	OS.add_logger(_errores)
	# Cerrar la ventana pasa por salir(): primero se calla el audio y después se sale (paso 6e).
	get_tree().auto_accept_quit = false
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	if _args.has("cine"): # --- trailer (proceso/75) --- la toma trae sus propios argumentos
		_args = Cine.args_de(str(_args["cine"]), _args)
	if _args.has("imprimir-version"): # --- versiones --- (proceso/44: tools/publicar.sh)
		print("VERSION: %s" % RedRelevo.version())
		get_tree().quit()
		return
	_seed = int(_args.get("seed", str(randi() % 100000)))
	speed = float(_args.get("speed", "1"))
	_menu_mode = _args.is_empty() or _args.has("menu")
	if _args.has("animaciones"): # --animaciones=0|1: aldeanos animados o la figura de antes (proceso/27)
		AldeanoAnimado.forzar = int(_args["animaciones"])
	if _args.has("montados"): # --montados=0|1: caballos, elefantes y animales animados (proceso/63)
		CuadrupedoAnimado.forzar = int(_args["montados"])
	if _args.has("compartir"): # --compartir=0|1: esqueletos compartidos (proceso/27, paso 2)
		AldeanoAnimado.forzar_compartir = int(_args["compartir"])
		AldeanoAnimado.cfg()
		AldeanoAnimado.compartir = AldeanoAnimado.forzar_compartir == 1
	if _args.has("ambiente-datos"): # --- luz por bioma (proceso/107) --- otro ambiente.json, para probar luces
		Ambiente.ruta = str(_args["ambiente-datos"])
	if _args.get("realismo", "1") == "0": # --- realismo (proceso/76) --- --realismo=0: la luz de antes, para comparar
		Ambiente.realismo_on = false
	# --- escala --- (--ventana=ANCHOxALTO: ventana de ese tamaño, para capturas a otras resoluciones)
	if _args.has("ventana"):
		_ventana(str(_args["ventana"]))
	# --- fin escala ---
	_build_environment()
	audio = GameAudio.new()
	audio.name = "Audio"
	add_child(audio)
	_opciones_al_arrancar() # --- opciones ---
	if _args.has("aprendizaje"): # --- ronda 8 --- consejos de aprendizaje (auto|si|no); no se guarda
		Opciones.aprendizaje = str(_args["aprendizaje"])
	# En el menú, --dificultad preelige la dificultad (capturas); no se guarda en las opciones.
	if _menu_mode and _args.has("dificultad"):
		Opciones.dificultad = str(_args["dificultad"])
	if _args.has("shot") or _args.has("autotest") or _args.has("mute") or _args.has("capturas") or _args.has("captura"):
		AudioServer.set_bus_mute(0, true)
	_new_game()


# --- opciones ---
## Lee user://opciones.cfg y lo aplica: escala, colores, sonido y pantalla completa.
## Las capturas y la prueba de punta a punta no leen ni escriben el archivo; para ellas
## están --escala=auto|0.8|1|1.25|1.5, --paleta=<modo> y --barras=1.
func _opciones_al_arrancar() -> void:
	var prueba := _args.has("shot") or _args.has("autotest") or _args.has("graficos") or _args.has("cine") \
		or _args.has("capturas") or _args.has("captura") # --- rendimiento 70 --- --graficos (mediciones) no se guarda; proceso/108: las capturas tampoco
	Opciones.solo_lectura = prueba or Opciones.solo_lectura # --- rendimiento 70 --- las herramientas de medición lo prenden antes
	if not prueba:
		Opciones.cargar()
	if _args.has("escala"):
		Opciones.escala = 0.0 if _args["escala"] == "auto" else float(_args["escala"])
	if _args.has("paleta"):
		Opciones.paleta = str(_args["paleta"])
	if _args.has("texto"): # --- texto grande --- (proceso/46)
		Opciones.texto_grande = _args["texto"] == "grande"
	if _args.has("barras"):
		Opciones.barras_siempre = _args["barras"] == "1"
	if _args.has("sangre"): # --- proceso/113 --- para las capturas (--sangre=1, --sacudida=0, --destellos=0)
		Opciones.sangre = _args["sangre"] == "1"
	if _args.has("sacudida"):
		Opciones.sacudida = _args["sacudida"] == "1"
	elif _args.has("autotest"): # el autotest mide la puntería del mouse cuadro a cuadro: con la cámara quieta
		Opciones.sacudida = false
	# --- proceso/126 --- cámara con peso: solo en las partidas de verdad (--camara-peso=1 la prende en
	# las capturas; --suavizado=0 apaga el suavizado sin tocar las opciones guardadas)
	RtsCamera.peso = not prueba or _args.get("camara-peso", "") == "1"
	if _args.has("suavizado"):
		Opciones.suavizado_camara = _args["suavizado"] == "1"
	if _args.has("panoramica"):
		Opciones.vista_panoramica = _args["panoramica"] == "1"
	if _args.has("destellos"):
		Opciones.destellos = _args["destellos"] == "1"
	if _args.has("efectos"): # --- proceso 72 --- --efectos=alta|baja
		Opciones.efectos_calidad = str(_args["efectos"])
	if _args.has("efectos_batalla"): # --- proceso/124 --- --efectos_batalla=0: sin los efectos de batalla (las tiras de «antes»)
		EfectosBatalla.forzar_apagado = str(_args["efectos_batalla"]) == "0"
	if _args.has("nombres"): # --- aprender ---
		Opciones.nombres_grilla = _args["nombres"] == "1"
		EstadoCasilla.nombres = Opciones.nombres_grilla
	Palette.aplicar(Opciones.paleta)
	Opciones.aplicar_escala(get_window())
	get_window().size_changed.connect(func() -> void: Opciones.aplicar_escala(get_window()))
	Opciones.aplicar_sonido(self)
	if Opciones.pantalla_completa and not prueba and not _args.has("ventana"):
		Opciones.aplicar_pantalla()
	# --- rendimiento 70 --- gráficos: --graficos=bajo|medio|alto|ultra pisa lo guardado
	if _args.has("graficos"):
		Graficos.usar_preset(str(_args["graficos"]))
	if _args.has("sin-tope"): # --- realismo 2 (proceso/78) --- medir fps sin sincronización ni tope
		Graficos.sin_tope = true
	if _args.has("lod_personas"):
		AldeanoAnimado.lod_cfg()["activo"] = _args["lod_personas"] == "1"
	if _args.has("luz"): # --- luz por bioma (proceso/107) --- --luz=suave|viva pisa lo guardado
		Graficos.cfg()
		Graficos.luz_suave = _args["luz"] == "suave"
	if _args.has("niebla"): # --- proceso 115 --- --niebla=pizarra|gouache pisa lo guardado
		Graficos.cfg()
		if Graficos.niebla_estilos().has(str(_args["niebla"])):
			Graficos.niebla_estilo = str(_args["niebla"])
	Graficos.aplicar(self)


## --abrir=opciones: abre el diálogo de opciones (para las capturas).
func _abrir_opciones() -> void:
	if _menu != null and is_instance_valid(_menu) and _menu.visible:
		_menu.open_options()
		if _args.get("abrir", "") == "teclas": # --- veterano ronda 4 ---
			(_menu._options.find_child("BotonTeclas", true, false) as Button).pressed.emit()
		if _args.get("abrir", "") == "graficos": # --- rendimiento 70 ---
			(_menu._options.find_child("BotonGraficos", true, false) as Button).pressed.emit()
	elif hud != null:
		hud._options.visible = true
		if _args.get("abrir", "") == "teclas": # --- veterano ronda 4 ---
			(hud._options.find_child("BotonTeclas", true, false) as Button).pressed.emit()
		if _args.get("abrir", "") == "graficos": # --- rendimiento 70 ---
			(hud._options.find_child("BotonGraficos", true, false) as Button).pressed.emit()
# --- fin opciones ---


# --- escala ---
## Pone la ventana en modo ventana con el tamaño pedido ("1366x768").
func _ventana(spec: String) -> void:
	var p := spec.to_lower().split("x")
	if p.size() != 2 or not p[0].is_valid_int() or not p[1].is_valid_int():
		push_warning("--ventana espera ANCHOxALTO, por ejemplo 1366x768")
		return
	var sz := Vector2i(int(p[0]), int(p[1]))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	# Sin tope: una ventana de 3840×2160 en una pantalla de 1080 se sale de la pantalla,
	# pero se dibuja entera y la captura sale a esa resolución.
	DisplayServer.window_set_max_size(Vector2i.ZERO)
	DisplayServer.window_set_size(sz)
	get_window().size = sz
# --- fin escala ---


func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, 150, 0)
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.directional_shadow_max_distance = 110.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-35, -40, 0)
	fill.light_color = Color(0.7, 0.8, 1.0)
	fill.light_energy = 0.25
	add_child(fill)

	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.36, 0.5, 0.68)
	sky_mat.sky_horizon_color = Color(0.74, 0.78, 0.8)
	sky_mat.ground_horizon_color = Color(0.5, 0.52, 0.48)
	sky_mat.ground_bottom_color = Color(0.25, 0.27, 0.24)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.05
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.2
	env.ssao_power = 1.4
	env.glow_enabled = true
	env.glow_intensity = 0.25
	env.glow_bloom = 0.04
	env.fog_enabled = true
	env.fog_light_color = Color(0.68, 0.74, 0.8)
	env.fog_density = 0.0012
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	_sun = sun
	_fill = fill
	_env = env
	_sky_mat = sky_mat


# --- ambiente por bioma (etapa 16, paisaje) ---
# Luz, cielo, niebla y posproceso según el tipo de mapa (data/ambiente.json).
var _sun: DirectionalLight3D
var _fill: DirectionalLight3D
var _env: Environment
var _sky_mat: ProceduralSkyMaterial
var _niebla_base := [] # --- proceso/130 --- desde, hasta y densidad de los datos
var _niebla_zoom := {}
var _niebla_dist := -1.0


func _apply_ambiente(terrain: String) -> void:
	var a := Ambiente.of(terrain)
	var so: Dictionary = a["sol"]
	_sun.rotation_degrees = Vector3(-float(so["altura"]), float(so["rumbo"]), 0)
	_sun.light_color = Ambiente.col(so["color"])
	_sun.light_energy = Ambiente.pct(so["energia"])
	# Sombras suaves: el desenfoque es casi gratis; el tamaño del sol (sombras que se
	# abren con la distancia, PCSS) cuesta un 25 % de cuadros, así que va en 0.
	_sun.light_angular_distance = Ambiente.pct(so["tamano"])
	_sun.shadow_blur = Ambiente.pct(so["desenfoque"])
	_fill.light_color = Ambiente.col(a["relleno"]["color"])
	_fill.light_energy = Ambiente.pct(a["relleno"]["energia"])
	var ci: Dictionary = a["cielo"]
	_sky_mat.sky_top_color = Ambiente.col(ci["cenit"])
	_sky_mat.sky_horizon_color = Ambiente.col(ci["horizonte"])
	_sky_mat.ground_horizon_color = Ambiente.col(ci["suelo"])
	_sky_mat.ground_bottom_color = Ambiente.col(ci["suelo"]).darkened(0.5)
	_sky_mat.sun_angle_max = 20.0
	_env.ambient_light_energy = Ambiente.pct(a["ambiente"])
	# --- luz por bioma (proceso/107) --- la luz de ambiente puede mezclar el cielo con un color
	# propio (ambiente_cielo: % del cielo; sin la clave, todo del cielo como antes).
	# (Con la fuente «cielo» Godot ignora la mezcla: hace falta la del fondo, que también es el cielo.)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_BG if a.has("ambiente_cielo") else Environment.AMBIENT_SOURCE_SKY
	_env.ambient_light_sky_contribution = Ambiente.pct(a.get("ambiente_cielo", 100))
	_env.ambient_light_color = Ambiente.col(a.get("ambiente_color", "ffffff"))
	_env.tonemap_exposure = Ambiente.pct(a["exposicion"])
	_env.adjustment_saturation = Ambiente.pct(a["saturacion"])
	_env.adjustment_contrast = Ambiente.pct(a["contraste"])
	# Niebla de distancia: empieza lejos de la cámara y crece suave hasta el horizonte.
	var ni: Dictionary = a["niebla"]
	_env.fog_mode = Environment.FOG_MODE_DEPTH
	_env.fog_light_color = Ambiente.col(ni["color"])
	_env.fog_density = Ambiente.pct(ni["maxima"])
	_env.fog_depth_begin = float(ni["desde"])
	_env.fog_depth_end = float(ni["hasta"])
	_env.fog_depth_curve = Ambiente.pct(ni.get("curva", 160)) # --- luz por bioma (proceso/107) --- bruma cercana con curva baja
	# --- proceso/130 --- la bruma sigue a la cámara: con el zoom abierto no lava la toma (ambiente.json → niebla.zoom)
	_niebla_base = [float(ni["desde"]), float(ni["hasta"]), Ambiente.pct(ni["maxima"])]
	_niebla_zoom = ni.get("zoom", {})
	_niebla_dist = -1.0
	_env.fog_aerial_perspective = 0.3
	_env.fog_sky_affect = 0.0
	# Oclusión ambiental y brillo moderados.
	_env.ssao_radius = 1.2
	_env.ssao_intensity = 1.8
	_env.ssao_power = 1.5
	_env.ssao_detail = 0.6
	_env.glow_intensity = 0.3
	_env.glow_bloom = 0.05
	_env.glow_hdr_threshold = 1.1
	# --- realismo (proceso/76) --- posproceso de data/ambiente.json → realismo.post
	if Ambiente.realismo_on and a.has("realismo"):
		var po: Dictionary = (a["realismo"] as Dictionary).get("post", {})
		_env.tonemap_mode = {"agx": Environment.TONE_MAPPER_AGX, "aces": Environment.TONE_MAPPER_ACES, "filmic": Environment.TONE_MAPPER_FILMIC}.get(String(po.get("tonemap", "agx")), Environment.TONE_MAPPER_AGX)
		# --- luz por bioma (proceso/107) --- contraste y blanco del AgX (125 y 1629: los de Godot)
		_env.tonemap_agx_contrast = Ambiente.pct(po.get("agx_contraste", 125))
		_env.tonemap_agx_white = Ambiente.pct(po.get("agx_blanco", 1629))
		_env.ssao_radius = Ambiente.pct(po.get("ssao_radio_cm", 120))
		_env.ssao_intensity = Ambiente.pct(po.get("ssao_intensidad", 180))
		_env.ssao_power = Ambiente.pct(po.get("ssao_potencia", 150))
		_env.ssao_detail = Ambiente.pct(po.get("ssao_detalle", 60))
		_env.ssao_light_affect = Ambiente.pct(po.get("ssao_luz", 0))
		_env.ssil_radius = Ambiente.pct(po.get("ssil_radio_cm", 300))
		_env.ssil_intensity = Ambiente.pct(po.get("ssil_intensidad", 100))
		_env.glow_intensity = Ambiente.pct(po.get("brillo", 30))
		_env.glow_bloom = Ambiente.pct(po.get("brillo_bloom", 5))
		_env.glow_hdr_threshold = Ambiente.pct(po.get("brillo_umbral", 110))
		_env.fog_aerial_perspective = Ambiente.pct(po.get("perspectiva_aerea", 30))
		_env.fog_sun_scatter = Ambiente.pct(po.get("dispersion_sol", 0))
		_sun.shadow_opacity = Ambiente.pct(po.get("sombra_opacidad", 100))
# --- fin ambiente por bioma ---


## --- proceso/121 --- El emblema de cada jugador: el que viene en la partida (`emblemas`); al local
## que no eligió, el de Opciones; a los demás, uno de la semilla (Emblemas.de). Solo imagen.
func _poner_emblemas(pedidos: Array, aivai: bool) -> void:
	Emblemas.semilla = _seed
	var el: Array = pedidos.duplicate()
	if not aivai and not _menu_mode and Opciones.emblema >= 0 and not _args.has("red"):
		while el.size() <= local:
			el.append(-1)
		if int(el[local]) < 0:
			el[local] = Opciones.emblema
	Emblemas.elegidos = el


func _new_game() -> void:
	Palette.colores = [] # --- partida a medida ---
	local = int(_args.get("red_jugador", "0")) # --- red --- en red el invitado es el jugador 1
	# --- fluidez 6 ---
	_replay_meta = {}
	_nombre_repe = ""
	if _args.has("cargar") or _args.has("replay"):
		_cargar()
		return
	# --- fin fluidez 6 ---
	if _args.has("campana"):
		_new_mission()
		return
	var civ_keys: Array = SimData.load_default().civs.keys().filter(func(k: String) -> bool: return not SimData.load_default().civs[k].civ.get("solo_ia", false))
	civ_keys.sort()
	var mine: String = _args.get("civ", "")
	var rival: String = _args.get("rival", "")
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	if mine == "" or mine == "azar":
		mine = civ_keys[rng.randi() % civ_keys.size()]
	if rival == "" or rival == "azar":
		rival = civ_keys[rng.randi() % civ_keys.size()]
	_partida_a_medida() # --- partida a medida --- --jugadores, --partida=archivo.json, --preset
	# Lugares (docs/11, paso 5): del menú, de --civs/--equipos o los dos de siempre.
	var slots: Array = _args.get("lugares", [])
	if slots.is_empty():
		var civs: Array = [mine, rival]
		if _args.has("civs"):
			civs = Array((_args["civs"] as String).split(","))
		var teams: Array = range(civs.size())
		if _args.has("equipos"):
			teams = Array((_args["equipos"] as String).split(",")).map(func(t: String) -> int: return int(t))
		for i in civs.size():
			slots.append({"civ": civs[i], "equipo": teams[i] if i < teams.size() else i, "ia": i != 0, "dificultad": _args.get("dificultad", "normal"), "estilo": _args.get("estilo", "normal")})
	for sl in slots:
		if sl["civ"] == "" or sl["civ"] == "azar":
			sl["civ"] = civ_keys[rng.randi() % civ_keys.size()]
	# --- veterano ronda 4 --- la demo de batalla sin --terreno caía a veces en un lago: llano.
	var terreno: String = _args.get("terreno", "")
	if terreno == "" and _args.has("demo"):
		var di: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json")) as Dictionary).get("demos", {})
		terreno = str((di.get("terreno", {}) as Dictionary).get(str(_args["demo"]), ""))
	# --- fin veterano ronda 4 ---
	var opts := {"terreno": terreno, "civs": slots.map(func(sl: Dictionary) -> String: return sl["civ"]), "equipos": slots.map(func(sl: Dictionary) -> int: return int(sl["equipo"]))}
	opts.merge(match_opts(_args))
	if str(_args.get("bioma", "")) not in ["", "azar"]: # --- mapas con pregunta --- (proceso/92)
		opts["bioma"] = str(_args["bioma"])
	sim = SimRed.new(_seed, slots.size(), null, opts) if _args.has("red") else Sim.new(_seed, slots.size(), null, opts) # --- red ---
	var aivai := _args.has("aivai") or _menu_mode
	sim.ais = []
	var ai_ids := []
	var ai_cfg := {}
	for pid in sim.players.size():
		if (pid != local or aivai or _args.has("ia_propia")) and not (_args.has("red") and not slots[pid].get("ia", true)): # --- red --- el rival humano no es IA
			var sl: Dictionary = slots[pid]
			var ai := SimAI.new(sim, pid, sl.get("dificultad", "normal"))
			ai.set_style(str(sl.get("estilo", "normal")))
			sim.ais.append(ai)
			ai_ids.append(pid)
			ai_cfg[str(pid)] = {"dificultad": sl.get("dificultad", "normal"), "estilo": ai.style_key if ai.style_key != "" else ai.personality}
	# --- proceso/102 --- La meta lleva las opciones como se pidieron, no lo que Sim.new sorteó
	# (terreno y bioma): con lo sorteado escrito, al cargar no se sorteaba y el rng quedaba corrido.
	var colores_arg: Variant = _args.get("colores", []) # --- partida a medida --- (y --colores=1,0 en la línea de comandos)
	if colores_arg is String:
		colores_arg = Array((colores_arg as String).split(",")).map(func(c: String) -> int: return int(c))
	Palette.colores = Array(colores_arg)
	_poner_emblemas(Emblemas.desde_args(_args.get("emblemas", [])), aivai) # --- proceso/121 ---
	Palette.equipo_neutro = _args.has("equipo_neutro") # --- proceso/118 --- hojas de lectura sin color del equipo
	WorldView.como = {}
	for par: String in str(_args.get("como", "")).split(",", false): # --- proceso/118 --- --como=cuartel:campo_tiro
		if par.contains(":"):
			WorldView.como[par.get_slice(":", 0)] = par.get_slice(":", 1)
	_replay_meta =Guardado.meta_escaramuza(_seed, opts, ai_ids, ai_cfg)
	_replay_meta.merge({"dificultad": _args.get("dificultad", "normal"), "estilo": _args.get("estilo", "normal"), "colores": Palette.colores, "emblemas": Emblemas.elegidos})
	_replay_meta["args"] = Guardado.args_limpios(_args) # --- fluidez 6 --- (para «Nueva partida» después de cargar)
	if SesionRed.activa != null: # --- instantaneas --- el invitado que vuelve de cero sigue desde la foto
		SesionRed.activa.volcar_foto()
	_build_scene(aivai)
	_aviso_megaazar()


## --- megaazar (proceso/123) --- La receta sorteada, al arrancar (y en la consola, para las pruebas).
func _aviso_megaazar() -> void:
	if sim == null or sim.mega.is_empty():
		return
	print("MEGAAZAR: ", sim.mega["texto"])
	if not _menu_mode and hud != null:
		# El nombre arriba y la receta abajo (en una sola línea se cortaba).
		var t := str(sim.mega["texto"])
		hud.notify(t.get_slice(": ", 0) + "\n" + t.substr(t.find(": ") + 2).capitalize().substr(0, 1) + t.substr(t.find(": ") + 3), 12.0, "info")


## Opciones de partida (--sitios, --hitos, --tiempo, --recursos, --ubicacion; el menú pasa
## las mismas claves) traducidas a los opts de Sim.new. Lo que no se pide queda como siempre.
static func match_opts(args: Dictionary) -> Dictionary:
	var out := {}
	if str(args.get("sitios", "si")) == "no":
		out["sitios_sin_victoria"] = true
	if str(args.get("hitos", "si")) == "no":
		out["hitos_sin_victoria"] = true
	if str(args.get("maravilla", "si")) == "no": # --- paso 7 ---
		out["maravilla_sin_victoria"] = true
	if int(args.get("tiempo", "0")) > 0:
		out["tiempo_limite_min"] = int(args["tiempo"])
	if str(args.get("recursos", "normal")) != "normal":
		out["recursos"] = str(args["recursos"])
	if args.has("ubicacion"):
		out["ubicacion_equipos"] = str(args["ubicacion"])
	if int(args.get("pob", "0")) > 0: # C-50 a
		out["pob_max"] = int(args["pob"])
	if str(args.get("explorado", "no")) == "si":
		out["mapa_explorado"] = true
	if str(args.get("tamano", "normal")) != "normal": # --- partida a medida ---
		out["tamano"] = str(args["tamano"])
	return out


# --- partida a medida ---
## La partida a medida desde la línea de comandos (proceso/31):
## --jugadores="vos:guaranies:1:azul,ia:mapuches:dificil:2:rojo,…", --partida=archivo.json o
## --preset=1v3 (con --jugadores o el archivo encima). Se traduce a lugares, colores y opciones;
## lo que se pase aparte (--seed, --terreno, --tiempo…) gana sobre el archivo.
func _partida_a_medida() -> void:
	var file := str(_args.get("partida", ""))
	if file.is_valid_int(): # --partida=N: tipo de partida del menú viejo (capturas)
		file = ""
	if not (_args.has("jugadores") or file != "" or _args.has("preset")) or _args.has("lugares"):
		Palette.colores = []
		return
	var data := SimData.load_default()
	var cfg := PartidaConfig.defecto()
	if file != "":
		var txt := FileAccess.get_file_as_string(file)
		if txt == "":
			push_error("--partida: no se pudo leer %s" % file)
		else:
			var c := PartidaConfig.desde_json(txt, data)
			if not c.is_empty():
				cfg = c
	elif _args.has("preset"):
		PartidaConfig.aplicar_preset(cfg, str(_args["preset"]))
		for i in PartidaConfig.MAX: # los demás, con la dificultad pedida
			cfg["jugadores"][i]["dificultad"] = str(_args.get("dificultad", "normal"))
			cfg["jugadores"][i]["estilo"] = str(_args.get("estilo", "normal"))
		if _args.has("civ"):
			cfg["jugadores"][0]["civ"] = str(_args["civ"])
	if _args.has("jugadores"):
		var keep := cfg.duplicate(true)
		cfg = PartidaConfig.con_jugadores(PartidaConfig.parse_jugadores(str(_args["jugadores"]), data))
		for k in keep:
			if k != "jugadores":
				cfg[k] = keep[k]
	var err := PartidaConfig.problema(cfg)
	if err != "":
		push_error("partida a medida: " + err)
	var a := PartidaConfig.a_args(cfg)
	if a.has("seed") and not _args.has("seed"):
		_seed = int(a["seed"])
	if a["terreno"] == "":
		a.erase("terreno")
	if str(a.get("bioma", "")) == "": # --- mapas con pregunta ---
		a.erase("bioma")
	_args.merge(a, false)
	var desc: Array = []
	for i in (a["lugares"] as Array).size():
		var sl: Dictionary = a["lugares"][i]
		desc.append("%s:%s:%s:eq%d:%s" % ["ia" if sl["ia"] else "vos", sl["civ"], sl["dificultad"], int(sl["equipo"]), Palette.TEAM_NAMES[int(a["colores"][i]) % Palette.TEAM_NAMES.size()]])
	print("PARTIDA A MEDIDA: semilla %d · %s" % [_seed, ", ".join(desc)])


## --salir-a=MIN: a los MIN minutos de partida imprime un resumen y sale (guiones de prueba,
## también con --headless).
func _salir_a() -> void:
	if not _args.has("salir-a") or sim == null or _saliendo:
		return
	if sim.tick * sim.tick_ms < int(float(_args["salir-a"]) * 60000.0):
		return
	var vivos: Array = []
	for p in sim.players:
		vivos.append("%d:%s%s pob %d edad %d" % [int(p["id"]), p["civ"], " (derrotado)" if p["defeated"] else "", int(p["pop"]), int(p["age"])])
	print("PARTIDA A MEDIDA: %d:%02d de juego · %s · mapa %s de %d" % [sim.tick * sim.tick_ms / 60000, (sim.tick * sim.tick_ms / 1000) % 60, " · ".join(vivos), sim.terrain, sim.map.n])
	salir(0)
# --- fin partida a medida ---


func _build_scene(aivai: bool) -> void:
	Textos.datos(sim.data) # --- ronda 7 --- sin las notas «[verificar]» y con los niveles por tropa
	if _args.has("demo"):
		_demo(_args["demo"])
	if _args.has("explorar"): # --- trailer (proceso/75) --- buscar momentos sin dibujar, y salir
		Cine.explorar(sim, _args)
		get_tree().quit.call_deferred(0)
		return
	if _args.has("cine"): # --- trailer (proceso/75) --- adelantar la partida antes de dibujarla
		Cine.adelantar(sim, str(_args["cine"]))
	# --- modo observador (proceso/94) ---
	if _obs_reg == null or _obs_sim != sim:
		_obs_reg = ObsRegistro.new(sim)
		_obs_sim = sim
	_obs = null
	if _args.has("adelantar"):
		var na := int(float(_args["adelantar"]) * 1000.0 / sim.tick_ms)
		var ta := Time.get_ticks_msec()
		for i in na:
			sim.step()
			_obs_reg.on_events(sim, sim.events)
		print("observador: adelantados %d ticks en %d ms" % [na, Time.get_ticks_msec() - ta])
	# --- fin modo observador ---

	WorldView.piezas_on = str(_args.get("piezas", "1")) != "0" # --- proceso 64 --- --piezas=0 para medir
	if _args.has("granjas-arte"): # --- proceso 109 --- --granjas-arte=0|1: los campos de proceso/64 o los nuevos (comparar)
		Granjas.cfg()["activo"] = str(_args["granjas-arte"]) != "0"
	view = WorldView.new()
	view.name = "World"
	view.fog_on = not (aivai or _args.has("nofog") or _args.get("demo", "") == "batalla")
	add_child(view)
	view.setup(sim, local)
	_armar_hilo() # --- proceso 79 ---
	_apply_ambiente(sim.skin) # --- ambiente por bioma ---
	if _args.get("demo", "") == "animales":
		_vitrina_animales()

	cam = RtsCamera.new()
	cam.name = "Camera"
	cam.map_size = sim.map.n
	add_child(cam)
	cam.edge_pan = Opciones.bordes # --- opciones ---
	Palette.local = local # --- opciones --- (modo de colores "yo, aliados y rivales")
	Palette.es_aliado = _es_aliado # método con nombre, no lambda: ver palette.gd (paso 6e)
	var base := sim.bases[local]
	cam.look_at_point(Vector3(base.x + 6, 0, base.y + 6))
	# --- hud --- (cámara inicial sobre la capital, un poco por encima del centro: el panel no la tapa)
	for e in sim.actives:
		if e.owner == local and e.is_building() and (e.capital or e.type == "centro"):
			var cc := WorldView.to_world(e.x, e.y)
			cam.look_at_point(Vector3(cc.x, 0, cc.z) - cam.forward_xz() * 1.0)
			break
	# --- fin hud ---
	if sim.has_meta("demo_cam") and not _args.has("cam"):
		var dc: Vector2 = sim.get_meta("demo_cam")
		cam.look_at_point(Vector3(dc.x, 0, dc.y))
	if _args.has("cam") and not _args.has("shot"):
		var cc: PackedStringArray = (_args["cam"] as String).split(",")
		cam.look_at_point(Vector3(float(cc[0]), 0, float(cc[1])))
		if cc.size() > 2:
			cam.zoom = float(cc[2])
			cam.set("_zoom_target", float(cc[2]))
	if _args.has("shot"):
		cam.edge_pan = false

	ctrl = Controller.new()
	ctrl.name = "Controller"
	add_child(ctrl)
	ctrl.setup(sim, view, cam, local)

	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)
	hud = Hud.new()
	layer.add_child(hud)
	hud.espectador = aivai or _args.has("replay") or (not _menu_mode and Observador.activo(_args)) # --- proceso/116 --- sin Guía
	hud.setup(self, sim, ctrl, cam, local)
	ctrl.hud = hud
	if not _menu_mode and Observador.activo(_args): # --- modo observador (proceso/94) ---
		_obs = Observador.new()
		hud.add_child(_obs)
		_obs.setup(self, hud, _obs_reg, _args.has("replay"))
	audio.sim = sim
	audio.cam = cam
	audio.local = local
	audio.conectar_vista(view) # --- proceso 72 --- el combate a la vista suena por material y clase
	if not _menu_mode: # --- proceso/113 --- los impactos grandes cerca de la cámara (no en el fondo del menú)
		view.sacudida.connect(cam.sacudir)
	audio.ambient(true)
	audio.music("menu" if _menu_mode else "paz")
	if _menu_mode:
		hud.visible = false
		ctrl.enabled = false
		cam.edge_pan = false
		speed = 1.0
		_menu = MainMenu.new()
		layer.add_child(_menu)
		_tope_cuadros() # el menú quieto no necesita la frecuencia del monitor
		_menu.play.connect(func(sd: int, civ: String, rival: String) -> void: _start(_menu.match_args().merged({"seed": str(sd), "civ": civ, "rival": rival, "dificultad": _menu.difficulty(), "estilo": _menu.style(), "terreno": _menu.terrain(), "lugares": _menu.slots()})))
		_menu.watch.connect(func(sd: int, civ: String, rival: String) -> void: _start(_menu.watch_args().merged({"aivai": "1", "seed": str(sd), "civ": civ, "rival": rival, "estilo": _menu.style(), "dificultad": _menu.difficulty(), "terreno": _menu.terrain(), "lugares": _menu.slots()})))
		_menu.campaigns.connect(_open_campaigns.bind(layer))
		_menu.arte_guerra.connect(_open_arte_guerra.bind(layer)) # --- C-38 ---
		_menu.replay.connect(func() -> void: _start({"replay": "1"}))
		_menu.cargar.connect(func(a: Dictionary) -> void: _start(a)) # --- fluidez 6 ---
		_menu.play_custom.connect(func(a: Dictionary) -> void: _start(a)) # --- partida a medida ---
		if _args.get("abrir", "") == "partida":
			_menu.open_custom.call_deferred()
		if _args.get("abrir", "") == "red": # --- red ---
			_menu.open_red.call_deferred()
		if _args.get("abrir", "") == "pueblos": # --- elección de pueblo --- (proceso/74; --pueblo=clave)
			_menu.open_pueblos.call_deferred(str(_args.get("pueblo", "")))
		if _args.get("abrir", "") == "creditos": # proceso 51
			_menu.open_credits.call_deferred()
		if _args.get("abrir", "") == "campanas":
			_open_campaigns.call_deferred(layer)
		elif _args.get("abrir", "") == "arte_guerra": # --- C-38 --- (capturas: -- --abrir=arte_guerra)
			_open_arte_guerra.call_deferred(layer)
		elif _args.get("abrir", "") == "intro":
			layer.add_child(CampaignUI.story(_mission_data("palmares", 0), false, [["Comenzar", func() -> void: pass], ["Volver", func() -> void: pass]], "palmares"))
		# --- proceso/108 --- capturas de la pantalla de pueblos con hover, foco y tooltips
		if _args.has("capturas") or (_args.get("abrir", "") == "pueblos" and _args.has("captura")):
			var cp := CapturasPueblos.new()
			cp.main = self
			cp.layer = layer
			cp.args = _args
			add_child(cp)
	if _args.get("abrir", "") in ["opciones", "teclas", "graficos"]: # --- opciones --- (teclas: veterano ronda 4; gráficos: rendimiento 70)
		_abrir_opciones.call_deferred()
	if _args.has("autotest"):
		cam.edge_pan = false
		_autotest.call_deferred()
	if _args.has("shot"):
		# Captura reproducible: ninguna entrada real afecta la partida.
		ctrl.enabled = false
		get_viewport().gui_disable_input = true
	if _args.has("cine"): # --- trailer (proceso/75) ---
		_cine = Cine.new()
		_cine.name = "Cine"
		add_child(_cine)
		_cine.setup(self, str(_args["cine"]))


func _demo(kind: String) -> void:
	var b := sim.bases[0]
	if _args.has("edad"): # --edad=N: la base de muestra en esa edad (aspecto por edad, proceso/24)
		sim.players[0]["age"] = clampi(int(_args["edad"]), 1, 4)
	if kind == "obras":
		# Obras en marcha en sus tres etapas (cimientos, estructura, casi terminado): una fila
		# por edificio, columnas al 15, 50 y 85 % (proceso/24, 4c). Cámara: --cam=b6,b6,16.
		var types: Array = [sim.dp(0).civ.get("casa", "casa"), "cuartel", "torre", "almacen_mina", sim.dp(0).civ.get("inicio_edificio", "centro")]
		for row in types.size():
			var type: String = types[row]
			if not sim.dp(0).edificios.has(type):
				continue
			for col in 3:
				var tx0: int = b.x - 6 + col * 6
				var ty0: int = b.y + 5 + row * 5
				for r in 4:
					var found := false
					for dy in range(-r, r + 1):
						for dx in range(-r, r + 1):
							if not found and sim.can_place(type, tx0 + dx, ty0 + dy, 0):
								var e := sim.spawn_building(type, 0, tx0 + dx, ty0 + dy, false)
								e.build_time = sim.dp(0).build_time_of(type, 1)
								e.progress = e.build_time * [15, 50, 85][col] / 100
								e.hp = maxi(1, e.hp_max * [15, 50, 85][col] / 100)
								found = true
					if found:
						break
		sim.set_meta("demo_cam", Vector2(b.x + 1, b.y + 13))
	elif kind == "saberes":
		# --- paso 6 --- Las unidades propias del pueblo en fila (edad IV), la canoa en el agua más
		# cercana y, para los mapuches, un corral y un hoyo con estacas. Los edificios de las mejoras
		# (corral, tapyi, misión, monte, taller) para la captura de la grilla (--select=tipo
		# --grilla=investigar). Cámara: la pone sola.
		sim.players[0]["age"] = 4
		var dd := sim.dp(0)
		var row: Array = []
		for t: String in dd.unidades:
			var ud: Dictionary = dd.unidades[t]
			if (ud.get("propia", false) and not ud.get("navega", false)) or (ud.get("funcion", "") == "asedio" and (ud.has("bono_material") or ud.has("reemplaza"))):
				row.append(t)
		for i in row.size():
			for k in 2:
				var tt := sim.map.nearest_free(b.x + 4 + i * 3, b.y + 8 + k * 2, 6, 0)
				if tt.x >= 0:
					sim.spawn_unit(row[i], 0, tt.x * 1000 + 500, tt.y * 1000 + 500)
		for t: String in dd.unidades:
			if dd.unidades[t].get("navega", false):
				var wt := sim.map.nearest_water(b.x + 8, b.y + 8, 80)
				if wt.x >= 0:
					sim.spawn_unit(t, 0, wt.x * 1000 + 500, wt.y * 1000 + 500)
					if _args.get("foco", "") == "canoa": # --foco=canoa: la cámara en la canoa, con gente esperando en la orilla
						var shore := sim.map.nearest_free(wt.x, wt.y, 4, 0)
						for k in 3:
							var st := sim.map.nearest_free(shore.x + k, shore.y, 4, 0)
							if st.x >= 0:
								sim.spawn_unit("guerrero", 0, st.x * 1000 + 500, st.y * 1000 + 500)
						sim.set_meta("demo_cam_fijo", Vector2(wt.x, wt.y))
		for k: String in dd.tecnologias:
			if dd.tecnologias[k].get("propia", false) and dd.edificios.has("hoyo") and k == String(dd.edificios["hoyo"].get("requiere_tec", "")):
				sim._finish_tech(0, k)
		var extra: Array = []
		for k in ["corral", "hoyo", "almacen_madera", "taller", "mision", "monte"]:
			if dd.edificios.has(k):
				extra.append(k)
		for i in extra.size():
			var type: String = extra[i]
			var done := false
			for r in 8:
				for dy in range(-r, r + 1):
					for dx in range(-r, r + 1):
						if not done and sim.can_place(type, b.x + 4 + i * 5 + dx, b.y + 14 + dy, 0):
							sim.spawn_building(type, 0, b.x + 4 + i * 5 + dx, b.y + 14 + dy, true)
							done = true
		sim.set_meta("demo_cam", sim.get_meta("demo_cam_fijo") if sim.has_meta("demo_cam_fijo") else Vector2(b.x + 4 + row.size() * 1.5, b.y + 11))
	elif kind == "maravilla":
		# --- paso 7 --- La maravilla del pueblo terminada, con la cuenta corriendo, y un aldeano
		# seleccionable al lado (los guaraníes, las dos: la de la misión y la del monte). Edad IV.
		# Cámara: la pone sola.
		sim.players[0]["age"] = 4
		var types: Array = []
		for t: String in sim.dp(0).unidades["aldeano"].get("construye", []):
			if sim.dp(0).edificios.get(t, {}).get("maravilla", false):
				types.append(t)
		for i in types.size():
			var type: String = types[i]
			var tx0: int = b.x + 5 + i * 8
			var ty0: int = b.y + 6
			var done := false
			for r in 8:
				for dy in range(-r, r + 1):
					for dx in range(-r, r + 1):
						if not done and sim.can_place(type, tx0 + dx, ty0 + dy, 0):
							var w := sim.spawn_building(type, 0, tx0 + dx, ty0 + dy, true)
							sim.events.append({"t": "maravilla", "id": w.id, "player": 0})
							done = true
		sim.set_meta("demo_cam", Vector2(b.x + 8 + (types.size() - 1) * 4, b.y + 9))
	elif kind == "hitos":
		# Los seis hitos del pueblo terminados, en dos filas (una por eje, económico y militar)
		# y una columna por edad de destino (proceso/24, 4d). Cámara: --cam=b9,b6,24.
		for row in sim.dp(0).hitos.size():
			for col in (sim.dp(0).hitos[row] as Array).size():
				var type: String = sim.dp(0).hitos[row][col]
				var tx0: int = b.x + 2 + row * 6
				var ty0: int = b.y + 5 + col * 6
				var done := false
				for r in 6:
					for dy in range(-r, r + 1):
						for dx in range(-r, r + 1):
							if not done and sim.can_place(type, tx0 + dx, ty0 + dy, 0):
								sim.spawn_building(type, 0, tx0 + dx, ty0 + dy, true)
								done = true
		sim.set_meta("demo_cam", Vector2(b.x + 9, b.y + 9))
	elif kind == "animales":
		# El rebaño propio, animales sueltos y caza junto a la base; la vitrina con todas las
		# especies la arma _vitrina_animales (proceso/24, 4d). Cámara: --cam=b6,b10,12 (vitrina: --cam=b9.6,b16.8,15,46).
		for i in 3:
			var t := sim.map.nearest_free(b.x + 4 + i, b.y + 7, 6, 0)
			sim.spawn_unit("rebano", 0, t.x * 1000 + 500, t.y * 1000 + 500)
		for i in 3:
			var t := sim.map.nearest_free(b.x + 4 + i, b.y + 9, 6, 0)
			if t.x >= 0:
				sim.spawn_resource("rebano_salvaje", t.x, t.y)
		for i in 4:
			var t := sim.map.nearest_free(b.x + 4 + i, b.y + 11, 6, 0)
			if t.x >= 0:
				sim.spawn_resource("venado", t.x, t.y)
		sim.set_meta("demo_cam", Vector2(b.x + 6, b.y + 10))
	elif kind == "piezas":
		_demo_piezas()
	elif kind == "granjas":
		_demo_granjas()
	elif kind == "base_completa":
		# Todos los edificios del pueblo terminados (proceso/58-edificios-locales): lo que construye
		# el aldeano (sin muros, caminos ni campos), los seis hitos y la maravilla, en la edad IV salvo
		# --edad. Cámara: la pone sola; --colores=i,j cambia el color del jugador 0.
		if not _args.has("edad"):
			sim.players[0]["age"] = 4
		var dd0 := sim.dp(0)
		var tipos: Array = []
		for t: String in dd0.unidades["aldeano"].get("construye", []):
			var td: Dictionary = dd0.edificios.get(t, {})
			if td.is_empty() or td.get("linea", false) or td.get("puerta", false) or td.get("transitable", false) or t == "torre_muralla":
				continue
			if not tipos.has(t) and t != dd0.civ.get("inicio_edificio", "centro"):
				tipos.append(t)
		for row in dd0.hitos:
			for t: String in row:
				if not tipos.has(t):
					tipos.append(t)
		if _args.has("tipos"): # --tipos=a,b: solo esos (proceso/65-recintos-locales)
			tipos = Array(str(_args["tipos"]).split(",")).filter(func(t: String) -> bool: return dd0.edificios.has(t))
		var cx := b.x - 10
		var cy := b.y + 6
		# --neutrales=a,b (proceso/66): esos edificios neutrales del mapa (dueño -1), a la par.
		var neutros: Array = Array(str(_args.get("neutrales", "")).split(",", false))
		var puestos: Array[Vector2] = []
		for i in tipos.size() + neutros.size():
			var t: String = tipos[i] if i < tipos.size() else str(neutros[i - tipos.size()])
			var dueno := 0 if i < tipos.size() else -1
			var tx0: int = cx + (i % 6) * 5
			var ty0: int = cy + (i / 6) * 5
			var done := false
			for r in 10:
				for dy in range(-r, r + 1):
					for dx in range(-r, r + 1):
						if not done and sim.can_place(t, tx0 + dx, ty0 + dy, 0):
							var bb := sim.spawn_building(t, dueno, tx0 + dx, ty0 + dy, true)
							# Un aldeano al lado de cada edificio: la escala relativa a la vista (proceso/59).
							if dueno == 0:
								sim.spawn_near(bb, "aldeano", 0)
							puestos.append(Vector2(bb.tx + bb.w / 2.0, bb.ty + bb.h / 2.0))
							done = true
		# Con --tipos, la cámara va al medio de lo puesto (proceso/66: con pocos edificios quedaban fuera).
		var medio := Vector2(b.x + 3, b.y + 11)
		if _args.has("tipos") and not puestos.is_empty():
			medio = Vector2.ZERO
			for q: Vector2 in puestos:
				medio += q / puestos.size()
		sim.set_meta("demo_cam", medio)
	elif kind == "base":
		var place := func(type: String, tx0: int, ty0: int, built: bool) -> void:
			if not sim.dp(0).edificios.has(type):
				return
			var spot := Vector2i(-1, -1)
			for r in 8:
				for dy in range(-r, r + 1):
					for dx in range(-r, r + 1):
						if spot.x < 0 and sim.can_place(type, tx0 + dx, ty0 + dy, 0):
							spot = Vector2i(tx0 + dx, ty0 + dy)
			if spot.x >= 0:
				var e := sim.spawn_building(type, 0, spot.x, spot.y, built)
				if not built:
					e.build_time = sim.dp(0).build_time_of(type, 1)
					e.progress = e.build_time / 2
					e.hp = e.hp_max / 2
		place.call("casa", b.x - 3, b.y + 6, true)
		place.call("casa", b.x - 3, b.y + 9, true)
		place.call("cuartel", b.x + 6, b.y + 7, true)
		place.call("granja", b.x + 5, b.y - 1, true)
		place.call("granja", b.x + 5, b.y + 3, true)
		place.call("torre", b.x + 1, b.y + 8, true)
		place.call("deposito", b.x - 4, b.y - 2, true)
		place.call("mercado", b.x + 1, b.y + 13, true) # --- veterano ronda 5 --- (escala del mercado)
		var extra_i := 0
		for k in sim.dp(0).civ.get("edificios_nuevos", {}):
			var kd: Dictionary = sim.dp(0).edificios[k]
			if kd.get("avanza_edad", false) or kd.get("linea", false):
				continue
			place.call(k, b.x - 8 + extra_i * 5, b.y + 14, true)
			extra_i += 1
		place.call(sim.dp(0).hitos[0][0], b.x + 10, b.y + 1, false)
		place.call(sim.dp(0).hitos[0][1], b.x - 6, b.y + 12, true)
		for i in 9:
			var wt := Vector2i(b.x - 8 + i, b.y - 5)
			if sim.dp(0).edificios.has("empalizada") and sim.can_place("empalizada", wt.x, wt.y, 0):
				sim.spawn_building("puerta" if i == 4 else "empalizada", 0, wt.x, wt.y, true)
		var showcase: Array = ["guerrero", "hondero", "lancero"]
		for k in sim.dp(0).civ.get("unidades_nuevas", {}):
			showcase.append(k)
		if sim.dp(0).unidades.has("jinete"):
			showcase.append("jinete")
		for i in showcase.size():
			sim.spawn_unit(showcase[i], 0, (b.x + 10 + i % 4) * 1000 + 500, (b.y + 7 + i / 4) * 1000 + 500)
		for i in 0:
			sim.spawn_unit(["guerrero", "hondero", "lancero"][i % 3], 0, (b.x + 10 + i % 3) * 1000 + 500, (b.y + 7 + i / 3) * 1000 + 500)
	# --- paso 4 --- La fortaleza del pueblo, su asedio de la III (el de área o los incendiarios) y
	# un bloque rival que se acerca para ver el golpe de área (proceso/26-juego-tardio/08).
	# Cámara: la pone sola (demo_cam); --edad=3 o más para el aspecto de la edad.
	elif kind == "asedio":
		sim.players[0]["age"] = maxi(3, int(sim.players[0]["age"]))
		var fort_at := Vector2i(-1, -1)
		for r in 8:
			for dy in range(-r, r + 1):
				for dx in range(-r, r + 1):
					if fort_at.x < 0 and sim.can_place("fortaleza", b.x + 6 + dx, b.y + 6 + dy, 0):
						fort_at = Vector2i(b.x + 6 + dx, b.y + 6 + dy)
		if fort_at.x >= 0 and sim.dp(0).edificios.has("fortaleza"):
			sim.spawn_building("fortaleza", 0, fort_at.x, fort_at.y, true)
		var siege := ""
		for u in sim.dp(0).unidades:
			var ud: Dictionary = sim.dp(0).unidades[u]
			if ud.get("funcion", "") == "asedio" and int(ud.get("edad_min", 1)) == 3:
				siege = u
		var ids := []
		for i in 3:
			if siege != "":
				var t := sim.map.nearest_free(b.x + 4 + i * 2, b.y + 12, 6, 0)
				ids.append(sim.spawn_unit(siege, 0, t.x * 1000 + 500, t.y * 1000 + 500).id)
		var foes := []
		for i in 12:
			var t := sim.map.nearest_free(b.x + 4 + i % 4, b.y + 19 + i / 4, 6, 1)
			foes.append(sim.spawn_unit(["lancero", "hondero"][i % 2], 1, t.x * 1000 + 500, t.y * 1000 + 500).id)
		sim.push_command({"t": "move", "player": 1, "ids": foes, "x": (b.x + 6) * 1000, "y": (b.y + 14) * 1000, "amove": true})
		sim.set_meta("demo_cam", Vector2(b.x + 7, b.y + 13))
	# --- fin paso 4 ---
	elif kind == "reunion" or kind == "llegada":
		# --- movimiento 60 --- (proceso/60) En el medio del mapa, despejado. La cámara mira hacia
		# +x+y: la izquierda de la pantalla es +x −y.
		# reunion: un cuartel con el punto de reunión a la izquierda de la pantalla entrena
		# guerreros seguidos (tiempo de entrenamiento acortado solo en esta escena): se ve de qué
		# lado salen. llegada: 30 de tropa mandados a un punto: cuánto tardan en quedarse quietos.
		var c := sim.map.n / 2
		for e in sim.entities.duplicate():
			if e.alive and (e.is_resource() or (e.is_building() and e.owner < 0)) and absi(e.tx - c) < 16 and absi(e.ty - c) < 16:
				sim.remove_quietly(e)
				sim.map.clear(e.tx, e.ty, e.w, e.h, true)
		if kind == "reunion":
			var q := sim.spawn_building("cuartel", local, c - 1, c - 1, true)
			sim.push_command({"t": "rally", "player": local, "building": q.id, "x": (c + 6) * 1000 + 500, "y": (c - 6) * 1000 + 500, "target": -1})
			sim.dp(local).unidades["guerrero"]["tiempo_ms"] = 1500
			for i in 8:
				q.queue.append("guerrero")
				q.queue_paid.append({})
			sim.set_meta("demo_cam", Vector2(c + 2, c - 2))
		else:
			var types: Array = ["lancero", "guerrero", "hondero", "jinete", "guerrero", "hondero"]
			var ids := []
			for i in 30:
				var t := sim.map.nearest_free(c - 10 + i % 6, c - 10 + i / 6, 6, local)
				ids.append(sim.spawn_unit(types[i % types.size()], local, t.x * 1000 + 500, t.y * 1000 + 500).id)
			sim.push_command({"t": "move", "player": local, "ids": ids, "x": (c + 3) * 1000 + 500, "y": (c + 3) * 1000 + 500, "suelto": true})
			sim.set_meta("demo_cam", Vector2(c + 2, c + 2))
	elif kind == "multitud":
		# 200 aldeanos que se cruzan en el centro: mide el costo de los modelos generados
		# (proceso/19-arte-y-sonido). Con --perf imprime los cuadros por segundo.
		var c := sim.map.n / 2
		for pid in 2:
			var ids := []
			for i in 100:
				var x := (c - 12 + pid * 24 + (i % 10) * (1 if pid == 0 else -1)) * 1000 + 500
				var y := (c - 5 + i / 10) * 1000 + 500
				ids.append(sim.spawn_unit("aldeano", pid, x, y).id)
			sim.push_command({"t": "move", "player": pid, "ids": ids, "x": (c + 14 - pid * 28) * 1000, "y": c * 1000})
	elif kind == "formacion":
		# Ejército mixto desparramado junto a la base, mandado lejos: muestra el grupo en
		# marcha (proceso/21). Cámara: --cam=b14,b10,14 sigue la salida.
		var fb := sim.bases[local]
		var types: Array = ["lancero", "guerrero", "hondero", "jinete", "lancero", "hondero"]
		var ids := []
		for i in 24:
			var t := sim.map.nearest_free(fb.x + 8 + (i * 7) % 9, fb.y + 6 + (i * 5) % 8, 6, local)
			ids.append(sim.spawn_unit(types[i % types.size()], local, t.x * 1000 + 500, t.y * 1000 + 500).id)
		var c := sim.map.n / 2
		sim.push_command({"t": "move", "player": local, "ids": ids, "x": c * 1000, "y": c * 1000})
	elif kind == "camino":
		# --- proceso/111 --- Qhapaq Ñan: un tramo recto de 26 casillas desde la base, con una tropa
		# que sale a 2 casillas del camino y lo toma sola, y otra igual que va lejos de él (para
		# comparar). Cámara: --cam=demo,0,0,16.
		var cb := sim.bases[local]
		var o := Vector2i(cb.x + 8, cb.y + 10)
		for e in sim.entities:
			if e.alive and e.is_resource() and e.tx >= o.x - 2 and e.tx <= o.x + 28 and e.ty >= o.y - 3 and e.ty <= o.y + 9:
				sim.remove_quietly(e)
				sim.map.clear(e.tx, e.ty, e.w, e.h, true)
		sim._cleanup()
		# --edad=N: el camino de esa edad (su aspecto y su bono); --roto=1: un tramo dañado y uno destruido.
		var edad := clampi(int(_args.get("edad", "1")), 1, 4)
		if edad > 1:
			sim.players[local]["age"] = edad
			sim.grant_age_purchases(local, edad)
		var tramos: Array[SimEntity] = []
		if sim.dp(local).edificios.has("camino"):
			for i in 26:
				if sim.map.occupant(o.x + i, o.y) == -1:
					tramos.append(sim.spawn_building("camino", local, o.x + i, o.y, true))
		sim.mods.road_age(local)
		if _args.get("roto", "") == "1" and tramos.size() > 20:
			tramos[9].hp = tramos[9].hp_max / 4
			tramos[16].hp = 0
			sim._kill(tramos[16])
		var types: Array = ["guerrero", "lancero", "hondero"]
		for fila in 2:
			var gids := []
			for i in 9:
				var t := sim.map.nearest_free(o.x - 1 + i % 3, o.y + 2 + fila * 5 + i / 3, 4, local)
				gids.append(sim.spawn_unit(types[i % 3], local, t.x * 1000 + 500, t.y * 1000 + 500).id)
			sim.push_command({"t": "move", "player": local, "ids": gids, "x": (o.x + 26) * 1000, "y": (o.y + 2 + fila * 5) * 1000 + 500})
		sim.set_meta("demo_cam", Vector2(o.x + 12, o.y + 3))
	elif kind == "bloque":
		# Diez aldeanos mandados a recolectar lejos: marchan en bloque y se sueltan cerca (proceso/21).
		var bb := sim.bases[local]
		var vids := []
		for i in 10:
			var t := sim.map.nearest_free(bb.x + 8 + i % 4, bb.y + 8 + i / 4, 6, local)
			vids.append(sim.spawn_unit("aldeano", local, t.x * 1000 + 500, t.y * 1000 + 500).id)
		var c := sim.map.n / 2
		var far: SimEntity = null
		for e in sim.entities:
			if e.alive and e.is_resource() and e.type == "riqueza" and (far == null or Sim.dist(e.x, e.y, c * 1000, c * 1000) < Sim.dist(far.x, far.y, c * 1000, c * 1000)):
				far = e
		if far != null:
			sim.push_command({"t": "target", "player": local, "ids": vids, "target": far.id})
			# Cámara a un tercio del camino, donde va el bloque a los 8-10 s.
			sim.set_meta("demo_cam", Vector2(bb.x + 10 + (far.x / 1000 - bb.x - 10) / 3, bb.y + 10 + (far.y / 1000 - bb.y - 10) / 3))
	elif kind == "bosque":
		# Lectura de la gente entre los árboles (proceso/24, 4p): aldeanos talando del lado lejano
		# de un bosque (la cámara mira hacia +x+z) y una tropa que pasa por detrás.
		var fb := sim.bases[local]
		var tree: SimEntity = null
		for e in sim.entities:
			if e.alive and e.is_resource() and e.type == "arbol" and Sim.dist(e.x, e.y, fb.x * 1000, fb.y * 1000) > 9000 and (tree == null or Sim.dist(e.x, e.y, fb.x * 1000, fb.y * 1000) < Sim.dist(tree.x, tree.y, fb.x * 1000, fb.y * 1000)):
				tree = e
		if tree != null:
			# El árbol del borde lejano del mismo bosque.
			var far := tree
			for e in sim.entities:
				if e.alive and e.is_resource() and e.type == "arbol" and absi(e.tx - tree.tx) + absi(e.ty - tree.ty) < 10 and e.tx + e.ty > far.tx + far.ty and sim.map.occupant(e.tx + 1, e.ty + 1) == -1:
					far = e
			var vids := []
			for i in 8:
				var t := sim.map.nearest_free(far.tx + 1 + i % 3, far.ty + 1 + i / 3, 6, local)
				vids.append(sim.spawn_unit("aldeano", local, t.x * 1000 + 500, t.y * 1000 + 500).id)
			sim.push_command({"t": "target", "player": local, "ids": vids, "target": far.id})
			var tids := []
			var types: Array = ["lancero", "guerrero", "hondero"]
			for i in 9:
				var t := sim.map.nearest_free(far.tx - 4 + i % 3, far.ty + 3 + i / 3, 6, local)
				tids.append(sim.spawn_unit(types[i % 3], local, t.x * 1000 + 500, t.y * 1000 + 500).id)
			sim.push_command({"t": "move", "player": local, "ids": tids, "x": (far.tx + 4) * 1000, "y": (far.ty - 3) * 1000})
			sim.set_meta("demo_cam", Vector2(far.tx, far.ty))
	elif kind == "batalla":
		var c := sim.map.n / 2
		var cy := c # --- veterano ronda 4 --- campo seco y abierto más cercano al centro del mapa
		var seco := func(x0: int, y0: int) -> bool:
			var tapadas := 0
			for ty in range(y0 - 6, y0 + 7):
				for tx in range(x0 - 10, x0 + 11):
					if tx < 0 or ty < 0 or tx >= sim.map.n or ty >= sim.map.n or sim.map.is_water(tx, ty):
						return false
					if sim.map.occupied[ty * sim.map.n + tx] != -1:
						tapadas += 1
			return tapadas <= 6
		var hallado := false
		for r in range(0, sim.map.n / 2 - 12, 2):
			for d in [Vector2i(0, 0), Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r), Vector2i(r, r), Vector2i(-r, -r), Vector2i(r, -r), Vector2i(-r, r)]:
				if not hallado and seco.call(c + d.x, c + d.y):
					hallado = true
					cy = c + d.y
					c += d.x
			if hallado:
				break
		# --- fin veterano ronda 4 ---
		var ids := [[], []]
		for pid in 2:
			var types: Array = ["guerrero", "hondero", "lancero"]
			for k in sim.dp(pid).civ.get("unidades_nuevas", {}):
				var ud: Dictionary = sim.dp(pid).unidades[k]
				if ud.get("funcion", "") in ["choque", "distancia", "linea"]:
					types.append(k)
			# --- proceso/124 --- --por_lado=N (de fábrica 30): la batalla de 200 es --por_lado=100
			var por_lado := int(_args.get("por_lado", "30"))
			var filas := 5 if por_lado <= 30 else 10
			for i in por_lado:
				var off := 7 + (filas - 5)
				var x := (c - off + pid * off * 2 + (i % filas) * (1 if pid == 0 else -1)) * 1000 + 500
				var y := (cy - 4 + i / filas) * 1000 + 500
				var u := sim.spawn_unit(types[i % 3], pid, x, y)
				ids[pid].append(u.id)
			# --- esport 1a --- dos de asedio de área atrás, si el pueblo lo tiene: se ve el tiro y dónde cae
			if sim.dp(pid).unidades.has("catapulta") and sim.dp(pid).unidades["catapulta"].has("area_borde_pct"):
				for k in 2:
					var sx := (c - 12 + pid * 24) * 1000 + 500
					ids[pid].append(sim.spawn_unit("catapulta", pid, sx, (cy - 1 + k * 3) * 1000 + 500).id)
		sim.push_command({"t": "move", "player": 0, "ids": ids[0], "x": (c + 6) * 1000, "y": cy * 1000, "amove": true})
		sim.push_command({"t": "move", "player": 1, "ids": ids[1], "x": (c - 6) * 1000, "y": cy * 1000, "amove": true})
		sim.set_meta("demo_cam", Vector2(c, cy)) # --- veterano ronda 4 ---
	elif kind == "jugo": # --- proceso/113 --- escena para las tiras de cuadros de la respuesta: dos casas
		# enemigas dañadas (humo bajo el 50 %, fuego bajo el 25 %), dos piezas de asedio propias que les tiran
		# y dos grupos de a pie que chocan en el medio (golpes, tiros, bajas). Con --nofog.
		var jb := sim.bases[local]
		var jfoe := 1 if local == 0 else 0
		var jc := Vector2i(jb.x + 12, jb.y + 2)
		var casas: Array = []
		for k in 2:
			var casa := sim.spawn_building("casa", jfoe, jc.x + 6, jc.y - 4 + k * 5, true)
			casa.hp = casa.hp_max * (45 if k == 0 else 22) / 100
			casas.append(casa.id)
		if sim.dp(local).unidades.has("catapulta"): # (Palmares no tiene asedio)
			var mios := []
			for k in 2:
				mios.append(sim.spawn_unit("catapulta", local, (jc.x - 6) * 1000 + 500, (jc.y - 2 + k * 3) * 1000 + 500).id)
			sim.push_command({"t": "target", "player": local, "ids": mios, "target": casas[0]})
		var grupos := [[], []]
		for pid in 2:
			var quien: int = local if pid == 0 else jfoe
			for i in 8:
				var x := (jc.x - 3 + pid * 6 + (i % 2) * (1 if pid == 0 else -1)) * 1000 + 500
				var y := (jc.y - 2 + i / 2) * 1000 + 500
				grupos[pid].append(sim.spawn_unit(["guerrero", "hondero"][i % 2], quien, x, y).id)
		sim.push_command({"t": "move", "player": local, "ids": grupos[0], "x": (jc.x + 3) * 1000, "y": jc.y * 1000, "amove": true})
		sim.push_command({"t": "move", "player": jfoe, "ids": grupos[1], "x": (jc.x - 3) * 1000, "y": jc.y * 1000, "amove": true})
		# Una obra propia casi terminada con tres aldeanos (polvo al terminarse) y un cuartel que entrena
		# (la unidad que sale).
		var obra := sim.spawn_building("casa", local, jc.x - 3, jc.y + 5, false)
		obra.progress = obra.build_time * 80 / 100
		obra.hp = maxi(1, obra.hp_max * 80 / 100)
		var ald := []
		for i in 3:
			ald.append(sim.spawn_unit("aldeano", local, (jc.x - 4 + i) * 1000 + 500, (jc.y + 4) * 1000 + 500).id)
		sim.push_command({"t": "target", "player": local, "ids": ald, "target": obra.id})
		var cuartel := sim.spawn_building("cuartel", local, jc.x - 8, jc.y + 3, true)
		for i in 3:
			sim.push_command({"t": "train", "player": local, "building": cuartel.id, "type": "guerrero"})
		sim.set_meta("demo_cam", Vector2(jc.x - 1, jc.y + 2))
	# --- demos --- (proceso/24, 4k) la escena de muestra no arranca por encima del tope
	# ("33/10"): el exceso queda como población extra, como en las misiones (sim_scenario),
	# más un margen para seguir entrenando (data/interfaz.json → demos.pob_margen).
	var margen := int((JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json")) as Dictionary).get("demos", {}).get("pob_margen", 0))
	sim._update_players()
	for p in sim.players:
		if int(p["pop"]) + margen > int(p["pop_cap"]):
			p["pob_extra"] = int(p.get("pob_extra", 0)) + int(p["pop"]) + margen - int(p["pop_cap"])
	sim._update_players()
	# --- fin demos ---


## --demo=piezas (proceso/64): lo que se arma por casillas, en la ladera más quebrada cerca de la
## base propia: un recinto de muro (o empalizada) con puertas y torres en las esquinas, un tramo
## en diagonal, caminos con cruce, granjas y andenes, y aldeanos al lado para la escala. Con un
## terreno de lomas (--terreno=valle, sierra, montana) se ve cómo siguen el suelo. Si el pueblo no
## hace caminos, se le presta el del Tawantinsuyu solo para mostrar la huella de tierra.
func _demo_piezas() -> void:
	var dd := sim.dp(0)
	var b := sim.bases[0]
	var n := sim.map.n
	var S := int(_args.get("lado", 18)) # lado del recinto (--lado=N)
	# La ventana con más casillas en ladera, sin agua, a menos de 30 casillas de la base.
	var best := Vector2i(b.x + 6, b.y + 6)
	var best_k := -999999
	for oy in range(maxi(2, b.y - 30), mini(n - S - 10, b.y + 30), 2):
		for ox in range(maxi(2, b.x - 30), mini(n - S - 10, b.x + 30), 2):
			if Rect2i(ox - 2, oy - 2, S + 12, S + 12).intersects(Rect2i(b.x - 2, b.y - 2, 9, 9)):
				continue
			var k := 0
			for yy in range(oy, oy + S + 8, 2):
				for xx in range(ox, ox + S + 8, 2):
					if sim.map.is_water(xx, yy) or sim.map.is_rock(xx, yy):
						k -= 6
					elif sim.map.is_slope(xx, yy):
						k += 3
					var oc := sim.map.occupant(xx, yy)
					if oc >= 0 and not (sim.by_id.get(oc) as SimEntity).is_resource():
						k -= 20
			if k > best_k:
				best_k = k
				best = Vector2i(ox, oy)
	var o := best
	# Se despeja la ventana (árboles, piedras, animales) y se deja el bosque de alrededor.
	for e in sim.entities:
		if e.alive and e.is_resource() and e.tx >= o.x and e.ty >= o.y and e.tx < o.x + S + 1 and e.ty < o.y + S + 8:
			sim.remove_quietly(e)
			sim.map.clear(e.tx, e.ty, e.w, e.h, true)
	sim._cleanup()
	var muro := "muralla" if dd.edificios.has("muralla") else "empalizada"
	var puerta := "puerta_piedra" if muro == "muralla" else "puerta"
	var torre := "torre_muralla" if dd.edificios.has("torre_muralla") else ""
	if not dd.edificios.has("camino"):
		dd.edificios["camino"] = {"nombre": "Camino", "tam": [1, 1], "linea": true, "camino": true, "transitable": true, "pv": 100}
	var put := func(type: String, x: int, y: int) -> SimEntity:
		if type == "" or not dd.edificios.has(type):
			return null
		var tam: Array = dd.edificios[type]["tam"]
		if not sim.map.is_free_rect(x, y, tam[0], tam[1]):
			return null
		for yy in range(y, y + int(tam[1])):
			for xx in range(x, x + int(tam[0])):
				if sim.map.is_water(xx, yy) or sim.map.is_rock(xx, yy):
					return null
		return sim.spawn_building(type, 0, x, y, true)
	# Recinto: torres en las esquinas, una puerta en el medio de cada lado.
	for i in S:
		for side in 4:
			var t: Vector2i = [Vector2i(o.x + i, o.y), Vector2i(o.x + S, o.y + i), Vector2i(o.x + S - i, o.y + S), Vector2i(o.x, o.y + S - i)][side]
			var type := muro
			if i == 0 and torre != "":
				type = torre if dd.edificios.has(torre) else muro
			elif i == S / 2:
				type = puerta
			if put.call(type, t.x, t.y) == null and type != muro:
				put.call(muro, t.x, t.y)
	# Tramo en diagonal desde la esquina de abajo, con una torre en la punta.
	for i in range(1, 6):
		put.call(torre if i == 5 and torre != "" else muro, o.x + S + i, o.y + S + i)
	# Caminos: de la puerta de abajo hacia afuera, con una curva en diagonal, y un cruce adentro.
	for i in range(1, 8):
		put.call("camino", o.x + S / 2, o.y + S + i)
	for i in range(1, 6):
		put.call("camino", o.x + S / 2 - i, o.y + S + 7 + i)
	for i in range(1, S):
		put.call("camino", o.x + S / 2, o.y + i)
	for i in range(1, S):
		if i != S / 2:
			put.call("camino", o.x + i, o.y + S / 2)
	# Granjas y andenes en los cuatro cuartos del recinto.
	var granjas := 0
	var andenes := 0
	for q in 4:
		var qx := o.x + 2 + (q % 2) * (S / 2)
		var qy := o.y + 2 + (q / 2) * (S / 2)
		for yy in range(qy, qy + S / 2 - 3, 2):
			for xx in range(qx, qx + S / 2 - 3, 2):
				var tipo := "anden" if dd.edificios.has("anden") and q % 2 == 1 else "granja"
				if tipo == "granja" and not sim.map.is_flat(xx, yy, 2, 2):
					continue
				var campo: SimEntity = put.call(tipo, xx, yy)
				if campo != null:
					# Un aldeano por campo, así el cultivo crece (BaseLinda: sin trabajar queda en barbecho).
					var al := sim.spawn_near(campo, "aldeano", 0)
					if al != null:
						sim.push_command({"t": "target", "player": 0, "ids": [al.id], "target": campo.id})
					if tipo == "anden":
						andenes += 1
					else:
						granjas += 1
	# Casas en la orilla y al pie de las lomas: el cimiento y el suelo pisado siguen el terreno.
	var casa: String = dd.civ.get("casa", "casa")
	var casas := 0
	for pasada in 2: # primero la orilla, después la ladera
		for yy in range(maxi(1, o.y - 24), mini(n - 3, o.y + S + 24)):
			for xx in range(maxi(1, o.x - 24), mini(n - 3, o.x + S + 24)):
				if casas >= 3 * (pasada + 1) or not sim.can_place(casa, xx, yy, 0):
					continue
				var borde := false
				var lejos := true
				for dy in range(-1, 3):
					for dx in range(-1, 3):
						if (pasada == 0 and sim.map.is_water(xx + dx, yy + dy)) or (pasada == 1 and sim.map.h_at(xx + dx, yy + dy) != sim.map.h_at(xx, yy)):
							borde = true
				for dy in range(-1, 3):
					for dx in range(-1, 3):
						var oc := sim.map.occupant(xx + dx, yy + dy)
						if oc >= 0 and (sim.by_id.get(oc) as SimEntity).is_building():
							lejos = false
				if not borde or not lejos:
					continue
				var cb := sim.spawn_building(casa, 0, xx, yy, true)
				sim.spawn_near(cb, "aldeano", 0)
				casas += 1
				print("PIEZAS: casa en %d,%d%s" % [xx, yy, " (orilla)" if sim.map.is_water(xx - 1, yy) or sim.map.is_water(xx + 2, yy) or sim.map.is_water(xx, yy - 1) or sim.map.is_water(xx, yy + 2) else ""])
	# Aldeanos al lado de las puertas y en los campos, para la escala.
	for i in 6:
		var t := sim.map.nearest_free(o.x + S / 2 + 1 + i % 3, o.y + S + 2 + i / 3, 6, 0)
		sim.spawn_unit("aldeano", 0, t.x * 1000 + 500, t.y * 1000 + 500)
	print("PIEZAS: recinto en %s (ladera %d), %d granjas, %d andenes, %d casas en orilla o ladera" % [o, best_k, granjas, andenes, casas])
	sim.set_meta("demo_cam", Vector2(o.x + S / 2 + 2, o.y + S / 2 + 4))
	sim.set_meta("demo_esquina", Vector2(o.x + S, o.y + S)) # --- proceso 100 --- --cam=esquina,dx,dz,zoom[,inclinación]


## --- proceso 109 --- Base con granjas (--demo=granjas, --granjas=N, 20 por defecto): campos de
## 2×2 en bloques alrededor del centro, cada uno con su aldeano; con --ladera=1 se buscan las
## lomas (los andenes incas suben con ellas). Cámara: --cam=demo,dx,dz,zoom[,inclinación].
func _demo_granjas() -> void:
	var dd := sim.dp(0)
	var b := sim.bases[0]
	var n := sim.map.n
	var quiere := int(_args.get("granjas", 20))
	var ladera := str(_args.get("ladera", "0")) == "1"
	var tipos: Array = ["granja"]
	if dd.edificios.has("anden"):
		tipos = ["anden", "granja"] if ladera else ["granja", "anden"]
	# Centro de la ronda: la base, o la ventana con más ladera a menos de 26 casillas.
	var c := Vector2i(b.x + 1, b.y + 1)
	if ladera:
		var best_k := -999999
		for oy in range(maxi(8, b.y - 26), mini(n - 18, b.y + 26), 2):
			for ox in range(maxi(8, b.x - 26), mini(n - 18, b.x + 26), 2):
				if Rect2i(ox - 6, oy - 6, 12, 12).intersects(Rect2i(b.x - 2, b.y - 2, 9, 9)):
					continue
				var k := 0
				for yy in range(oy - 6, oy + 6, 2):
					for xx in range(ox - 6, ox + 6, 2):
						if sim.map.is_water(xx, yy) or sim.map.is_rock(xx, yy):
							k -= 6
						elif sim.map.is_slope(xx, yy):
							k += 3
				if k > best_k:
					best_k = k
					c = Vector2i(ox, oy)
		for e in sim.entities:
			if e.alive and e.is_resource() and absi(e.tx - c.x) < 12 and absi(e.ty - c.y) < 12:
				sim.remove_quietly(e)
				sim.map.clear(e.tx, e.ty, e.w, e.h, true)
		sim._cleanup()
	var puestas := 0
	var hechas := {}
	for r in range(1, 14):
		for yy in range(c.y - r * 2, c.y + r * 2 + 1, 2):
			for xx in range(c.x - r * 2, c.x + r * 2 + 1, 2):
				if puestas >= quiere or hechas.has(Vector2i(xx, yy)):
					continue
				hechas[Vector2i(xx, yy)] = true
				for tipo in tipos:
					if not dd.edificios.has(tipo) or not sim.can_place(tipo, xx, yy, 0):
						continue
					if tipo == "granja" and not sim.map.is_flat(xx, yy, 2, 2) and dd.edificios.has("anden"):
						continue
					var campo := sim.spawn_building(tipo, 0, xx, yy, true)
					if campo == null:
						continue
					var al := sim.spawn_near(campo, "aldeano", 0)
					if al != null:
						sim.push_command({"t": "target", "player": 0, "ids": [al.id], "target": campo.id})
					puestas += 1
					break
	print("GRANJAS: %d campos alrededor de %s" % [puestas, c])
	sim.set_meta("demo_cam", Vector2(c.x + 1, c.y + 1))


## Vitrina de --demo=animales: todas las especies de data/arte_animales.json en fila, con su
## nombre, al lado de la base (solo imagen; no son entidades de la partida).
func _vitrina_animales() -> void:
	var b := sim.bases[local]
	var esp: Dictionary = Animales.data().get("especies", {})
	# Filas a lo ancho de la pantalla: la cámara mira hacia +x+z (RtsCamera.YAW_DEG).
	var right := Vector3(1, 0, -1).normalized()
	var fwd := Vector3(1, 0, 1).normalized()
	var o := Vector3(b.x + 10.4, 0, b.y + 17.6)
	var i := 0
	for sp: String in esp:
		var mi := MeshInstance3D.new()
		mi.mesh = Animales.mesh(sp)
		var at := o + right * ((i % 8) - 3.5) * 1.7 - fwd * (i / 8) * 2.4
		mi.position = at + Vector3(0, WorldView.height_at(at.x, at.z), 0)
		mi.rotation.y = deg_to_rad(150.0) # de perfil, mirando a la derecha de la pantalla
		view.add_child(mi)
		var lb := Label3D.new()
		lb.text = str(esp[sp].get("nombre", sp))
		lb.font_size = 56
		lb.pixel_size = 0.0045
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = true
		lb.outline_size = 8
		lb.position = mi.position - fwd * 0.75 + Vector3(0, 0.1, 0) # en el suelo, del lado de la cámara
		view.add_child(lb)
		i += 1


func _start(args: Dictionary) -> void:
	SimHilo.quieta("_start") # --- proceso/98 ---
	_args = args
	_menu_mode = false
	speed = 1.0
	restart(int(args.get("seed", str(randi() % 100000))))
	_tope_cuadros() # fuera del menú vuelve el tope del preset


# --- fluidez 6 ---
## Carga una partida guardada (--cargar=ruta) o abre una repetición (--replay=ruta, o =1 para
## la última; --desde=tick para empezar más adelante). Arma la simulación igual que la original
## y la re-simula sin dibujo, unos milisegundos por cuadro, con una barra de avance.
func _cargar() -> void:
	SimHilo.quieta("_cargar") # --- proceso/98 ---
	var repe := _args.has("replay")
	var path := str(_args.get("replay", "")) if repe else str(_args["cargar"])
	if path == "1" or path == "":
		path = REPLAY
	var d := Guardado.leer(path)
	if d.is_empty():
		push_error("No se pudo leer %s" % path)
		_args = {}
		_menu_mode = true
		_new_game()
		return
	_seed = int(d.get("semilla", 0))
	_replay_meta = Guardado.meta_de(d)
	# Los argumentos de la partida original: «Nueva partida», revancha y fin de misión.
	var keep := {}
	for k in ["replay", "desde", "velocidad", "autotest", "shot", "shot-at", "mute", "salir-a", "sim-hilo", "sim-solapa", "sim-cruza", "observador", "obs", "perf"]: # (sim-hilo: proceso 79; sim-cruza: proceso 98; observador: proceso 94)
		if _args.has(k):
			keep[k] = _args[k]
	_args = (d.get("args", {}) as Dictionary).duplicate(true)
	_args.erase("guardar-repe") # --- modo observador (proceso/94) --- la repetición no se vuelve a escribir
	_args.erase("adelantar")
	_args.merge(keep, true)
	local = int(_args.get("red_jugador", "0")) # --- red --- el guardado del invitado lo trae en sus args (proceso/30-fluidez/09)
	if repe:
		_args["replay"] = path
	elif d.has("campana"):
		_args["campana"] = str(d["campana"])
		_args["mision"] = str(int(d.get("mision", 0)))
	Palette.colores = Array(d.get("colores", [])).map(func(c: Variant) -> int: return int(c))
	Emblemas.semilla = int(d.get("semilla", _seed)) # --- proceso/121 --- el emblema de cada uno, como se jugó
	Emblemas.elegidos = Emblemas.desde_args(d.get("emblemas", []))
	var hasta: int = clampi(int(_args.get("desde", "0")), 0, int(d["tick"])) if repe else int(d["tick"])
	var t_foto := Time.get_ticks_msec() # --- instantaneas ---
	sim = Guardado.armar(d, hasta) # --- instantaneas --- vuelca la foto más cercana a `hasta`
	_obs_reg = ObsRegistro.new(sim) # --- modo observador (proceso/94) ---
	_obs_sim = sim
	if repe:
		if d.has("obs"):
			_obs_reg.cargar(d["obs"], sim.tick)
		else:
			_obs_reg.compartir_marcas(path)
	if sim.tick > 0:
		print("CARGA: foto del tick %d en %d ms" % [sim.tick, Time.get_ticks_msec() - t_foto])
	_guardado_hash = -1 if repe else int(d.get("hash", -1))
	if hasta > sim.tick: # --- instantaneas --- (antes: hasta > 0)
		_cargando = true
		var capa := CanvasLayer.new()
		add_child(capa)
		var fondo := ColorRect.new()
		fondo.color = Palette.UI_BG
		fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		capa.add_child(fondo)
		var lbl := Label.new()
		lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		lbl.grow_horizontal = Control.GROW_DIRECTION_BOTH
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", Hud.ts(26))
		capa.add_child(lbl)
		var ms_cuadro := int(Guardado.cfg().get("carga_ms_por_cuadro", 40))
		var t0 := Time.get_ticks_msec()
		while not Guardado.avanzar(sim, hasta, ms_cuadro, _obs_avanzar):
			lbl.text = "%s… %d %%" % ["Preparando la repetición" if repe else "Cargando la partida", sim.tick * 100 / hasta]
			if not sim.mega.is_empty(): # --- megaazar (proceso/123) --- la receta que tocó
				lbl.text += "\n" + str(sim.mega["texto"])
			await get_tree().process_frame
		print("CARGA: %d ticks en %d ms (%s)" % [hasta, Time.get_ticks_msec() - t0, path.get_file()])
		capa.queue_free()
		_cargando = false
	_build_scene(repe or _args.has("aivai")) # --- rendimiento 70 ---
	_aviso_megaazar() # --- megaazar --- una partida de espectador guardada vuelve sin niebla, como era
	var tms := sim.tick * sim.tick_ms
	if repe:
		ctrl.enabled = false
		speed = float(_args.get("velocidad", "1"))
		var barra := BarraRepeticion.new()
		hud.get_parent().add_child(barra)
		barra.setup(self, int(d["tick"]))
		if _obs != null: # --- modo observador (proceso/94) --- las marcas sobre su línea de tiempo
			_obs.conectar_repeticion(barra)
		hud.notify("Repetición · %d:%02d" % [tms / 60000, (tms / 1000) % 60], 3.0)
	else:
		_prox_autoguardado = sim.tick + _autoguardado_ticks()
		var igual := _guardado_hash < 0 or sim.state_hash() == _guardado_hash
		print("CARGA: hash %d · esperado %d · %s" % [sim.state_hash(), _guardado_hash, "igual" if igual else "DISTINTO"])
		hud.notify("Partida cargada · %d:%02d" % [tms / 60000, (tms / 1000) % 60] if igual else "La partida cargada no llegó al mismo estado (¿otra versión del juego?)", 4.0)


## Se puede guardar: una partida en juego (escaramuza, a medida o campaña), no el menú, una
## repetición, una demo ni una captura.
func puede_guardar() -> bool:
	return sim != null and not _menu_mode and not _cargando and not _replay_meta.is_empty() \
		and not (_args.has("replay") or _args.has("demo") or _args.has("shot") or _args.has("cine"))


## Guarda la partida en user://partidas/. `tipo`: "partida" (a mano, un archivo por vez),
## "auto" (autoguardado, se conservan los últimos) o "salida" (al salir, uno solo).
func guardar_partida(tipo := "partida") -> String:
	SimHilo.quieta("guardar_partida") # --- proceso/98 ---
	if not puede_guardar() or sim.tick == 0 or (tipo != "partida" and _args.has("autotest")):
		return ""
	var nombre := "salida.json"
	if tipo == "auto":
		nombre = "auto-%s.json" % Time.get_datetime_string_from_system().replace(":", "-")
	elif tipo == "partida":
		nombre = "partida-%s.json" % Time.get_datetime_string_from_system().replace(":", "-")
	var path := Guardado.DIR_PARTIDAS + nombre
	if not Guardado.escribir(path, Guardado.datos(_replay_meta, sim)):
		return ""
	if tipo == "auto":
		Guardado.podar(Guardado.DIR_PARTIDAS, "auto-", int(Guardado.cfg().get("autoguardados", 3)))
	return path


func _autoguardado_ticks() -> int:
	return int(Guardado.cfg().get("autoguardado_min", 5)) * 60000 / maxi(1, sim.tick_ms)


func _autoguardar() -> void:
	if _autoguardado_ticks() <= 0 or _args.has("autotest") or not puede_guardar():
		return
	if _prox_autoguardado <= 0:
		_prox_autoguardado = _autoguardado_ticks()
	if sim.tick >= _prox_autoguardado:
		_prox_autoguardado = sim.tick + _autoguardado_ticks()
		if guardar_partida("auto") != "":
			hud.marca_guardado() # --- ronda 9 --- un ícono, no un mensaje


## Saltar a otro momento de la repetición: se arma de nuevo y se re-simula hasta `tick`.
func saltar_repeticion(tick: int) -> void:
	var a := _args.duplicate(true)
	a["desde"] = str(tick)
	a["velocidad"] = str(speed)
	Observador.saltando = true # --- modo observador (proceso/94) --- conserva visión, página y cámara
	_start(a)
# --- fin fluidez 6 ---


# ---------------------------------------------------------------- Campañas

func _open_campaigns(layer: CanvasLayer) -> void:
	var ui := CampaignUI.new()
	layer.add_child(ui)
	_menu.visible = false
	ui.back.connect(func() -> void:
		ui.queue_free()
		_menu.visible = true)
	ui.start_mission.connect(func(civ: String, idx: int) -> void:
		var m: Dictionary = _mission_data(civ, idx)
		var intro := CampaignUI.story(m, false, [["Comenzar", func() -> void: _start({"campana": civ, "mision": str(idx)})], ["Volver", func() -> void: layer.get_child(layer.get_child_count() - 1).queue_free()]], civ)
		layer.add_child(intro))


## --- C-38 --- Arte de la guerra: cinco misiones cortas con medallas (src/game/ui/arte_guerra.gd).
func _open_arte_guerra(layer: CanvasLayer) -> void:
	var ui := ArteGuerraUI.new()
	layer.add_child(ui)
	_menu.visible = false
	ui.back.connect(func() -> void:
		ui.queue_free()
		_menu.visible = true)
	ui.start_mission.connect(func(idx: int) -> void:
		var m: Dictionary = _mission_data(ArteGuerraUI.CLAVE, idx)
		m = m.duplicate()
		m["intro"] = (m.get("intro", []) as Array) + ["Medallas: " + ArteGuerraUI.umbrales(m) + "."]
		var intro := CampaignUI.story(m, false, [["Comenzar", func() -> void: _start({"campana": ArteGuerraUI.CLAVE, "mision": str(idx)})], ["Volver", func() -> void: layer.get_child(layer.get_child_count() - 1).queue_free()]], "tawantinsuyu")
		layer.add_child(intro))


static func _mission_data(civ: String, idx: int) -> Dictionary:
	var camp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/campanas/%s.json" % civ))
	Textos.limpiar_todo(camp) # --- ronda 7 ---
	return camp["misiones"][idx]


func _campaign_size(civ: String) -> int:
	var camp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/campanas/%s.json" % civ))
	return (camp["misiones"] as Array).size()


## Arma una misión de campaña: la simulación la crea el motor de escenarios.
func _new_mission() -> void:
	var key: String = _args["campana"]
	var idx := int(_args.get("mision", "0"))
	var camp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/campanas/%s.json" % key))
	sim = SimScenario.create(camp["misiones"][idx], camp["civ"])
	_replay_meta = {"campana": key, "mision": idx, "args": Guardado.args_limpios(_args)} # --- fluidez 6 ---
	_build_scene(false)


## Fin de misión: epílogo si se gana, y opciones para seguir.
func mission_over(result: String) -> void:
	var civ: String = _args["campana"]
	var idx := int(_args.get("mision", "0"))
	var m := _mission_data(civ, idx)
	var buttons: Array = []
	if result == "victoria" and civ == ArteGuerraUI.CLAVE: # --- C-38 --- medalla por tiempo
		var seg: int = sim.tick * sim.tick_ms / 1000
		var reg := ArteGuerraUI.registrar(m, seg)
		m = m.duplicate()
		m["epilogo"] = [ArteGuerraUI.texto_fin(m, seg, reg)] + (m.get("epilogo", []) as Array)
		buttons.append(["Otra vez", func() -> void: _start({"campana": civ, "mision": str(idx)})])
	if result == "victoria":
		CampaignUI.mark_won(civ, idx)
		if idx + 1 < _campaign_size(civ):
			buttons.append(["Siguiente misión", func() -> void: _start({"campana": civ, "mision": str(idx + 1)})])
	else:
		buttons.append(["Reintentar", func() -> void: _start({"campana": civ, "mision": str(idx)})])
		m = m.duplicate()
		# --- aprender --- (por qué se perdió la misión, si el motor de escenarios lo sabe)
		var why: String = sim.scenario.motivo if sim != null and sim.scenario != null else ""
		m["epilogo"] = ([why] if why != "" else []) + ["La historia no terminó así. Volvé a intentarlo."]
		# --- fin aprender ---
	buttons.append(["Menú principal", func() -> void: to_menu()])
	paused = true
	hud.get_parent().add_child(CampaignUI.story(m, true, buttons, civ))


## Guarda la partida como repetición (solo escaramuzas con jugador humano).
## Telemetría de la partida en user://telemetria/ (proceso/20). Se guarda junto con la repetición.
func save_telemetry() -> void:
	if sim == null or _menu_mode or sim.tick < 600 or sim.get_meta("tele_tick", -1) == sim.tick:
		return
	sim.set_meta("tele_tick", sim.tick) # fin de partida y después "Nueva partida": una sola vez
	var path := "user://telemetria/%s-%d.jsonl" % [Time.get_datetime_string_from_system().replace(":", "-"), _seed]
	var opts: Dictionary = _replay_meta.get("opciones", {})
	if sim.tele.save(path, sim.tele.header(sim, _seed, opts)):
		print("Telemetría: ", ProjectSettings.globalize_path(path))


## --- modo observador (proceso/94) --- Mientras se re-simula una repetición (Guardado.avanzar).
func _obs_avanzar(evs: Array) -> void:
	if _obs_reg != null:
		_obs_reg.on_events(sim, evs)


## --- modo observador (proceso/94) --- Los sucesos de un tick al registro y a la capa del que mira.
func _obs_eventos(evs: Array) -> void:
	if _obs_reg != null and _obs_sim == sim:
		_obs_reg.on_events(sim, evs)
	if _obs != null:
		_obs.on_events(evs)


func save_replay() -> void:
	SimHilo.quieta("save_replay") # --- proceso/98 ---
	save_telemetry()
	if _args.has("guardar-repe") and sim != null and not _replay_meta.is_empty(): # --- modo observador (proceso/94) --- también IA contra IA
		var rr := Guardado.datos(_replay_meta, sim)
		if _obs_reg != null and _obs_sim == sim:
			rr["obs"] = _obs_reg.a_json()
		Guardado.escribir(str(_args["guardar-repe"]), rr)
		print("observador: repetición en %s" % str(_args["guardar-repe"]))
		return
	if _replay_meta.is_empty() or _menu_mode or _args.has("aivai") or _args.has("replay") or sim == null or sim.tick == 0: # --- fluidez 6 --- (también sin órdenes)
		return
	# --- fluidez 6 --- la última (como antes) y una por partida en user://repeticiones/
	var r := Guardado.datos(_replay_meta, sim)
	if _obs_reg != null and _obs_sim == sim: # --- modo observador (proceso/94) --- marcas y muestras
		r["obs"] = _obs_reg.a_json()
	Guardado.escribir(REPLAY, r)
	if _args.has("autotest") or _args.has("shot"):
		return # las pruebas no llenan la lista de repeticiones
	if _nombre_repe == "":
		_nombre_repe = "%s-%d.json" % [Time.get_datetime_string_from_system().replace(":", "-"), _seed]
	Guardado.escribir(Guardado.DIR_REPES + _nombre_repe, r)
	Guardado.podar(Guardado.DIR_REPES, "", int(Guardado.cfg().get("repeticiones_max", 20)))


## Para Palette.es_aliado (modo de colores relativo y nombres "Aliado"/"Rival").
func _es_aliado(a: int, b: int) -> bool:
	return a != b and sim != null and not sim.enemies(a, b)


func _exit_tree() -> void:
	SimHilo.quieta("salida") # --- proceso/98 --- el lote pudo quedar corriendo al cerrar
	# El registro de errores sale de OS antes de que se libere el script.
	OS.remove_logger(_errores)
	# Lo estático que apunta a esta partida se suelta acá: una Callable estática que
	# sobrevive al cierre tiraba "double free or corruption" (código 134, paso 6e).
	if Palette.es_aliado.is_valid() and Palette.es_aliado.get_object() == self:
		Palette.es_aliado = Callable()
	if sim != null:
		sim.soltar()
	AldeanoAnimado.soltar()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		salir()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_tope_cuadros()


## Tope de cuadros fuera de la partida (data/graficos.json → tope_fps_menu y tope_fps_sin_foco):
## en el menú o con la ventana sin foco no hace falta dibujar a la frecuencia del monitor, y la placa
## queda libre para lo demás. Con foco y en partida vuelve el tope del preset. Solo imagen.
func _tope_cuadros() -> void:
	if _args.has("autotest"):
		return
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/graficos.json"))
	var tope := Graficos.tope_fps
	if _menu_mode:
		tope = _tope_menor(tope, int(g.get("tope_fps_menu", 0)))
	if not get_window().has_focus():
		tope = _tope_menor(tope, int(g.get("tope_fps_sin_foco", 0)))
	Engine.max_fps = tope


static func _tope_menor(a: int, b: int) -> int:
	if a <= 0:
		return b
	if b <= 0:
		return a
	return mini(a, b)


var _saliendo := false

## Cierre ordenado (paso 6e): se calla el audio, se deja pasar un par de cuadros para que el
## servidor de audio suelte las pistas y recién ahí se sale. La ventana, los botones "Salir",
## las capturas y el autotest pasan por acá.
func salir(codigo := 0) -> void:
	SimHilo.quieta("salir") # --- proceso/98 ---
	if _saliendo:
		return
	_saliendo = true
	guardar_partida("salida") # --- fluidez 6 --- (la ventana, «Salir» y --salir-a pasan por acá)
	save_replay()
	paused = true
	if audio != null:
		audio.callar()
	# El hilo de audio suelta las pistas paradas en su próxima mezcla: unos cuadros no
	# alcanzan sin ventana (los cuadros pasan en microsegundos), así que se espera tiempo real.
	for i in 3:
		await get_tree().process_frame
	await get_tree().create_timer(0.15, true, false, true).timeout
	get_tree().quit(codigo)


func to_menu() -> void:
	SimHilo.quieta("to_menu") # --- proceso/98 ---
	guardar_partida("salida") # --- fluidez 6 ---
	if SesionRed.activa != null: # --- red --- salir de la partida corta la sesión
		SesionRed.activa.cerrar()
	_args = {}
	_menu_mode = true
	restart()


func restart(seed_value: int = -1) -> void:
	SimHilo.quieta("restart") # --- proceso/98 ---
	guardar_partida("salida") # --- fluidez 6 ---
	save_replay()
	for n in [view, cam, ctrl, hud.get_parent()]:
		n.queue_free()
	_seed = seed_value if seed_value >= 0 else randi() % 100000
	paused = false
	_acc = 0.0
	var vieja := sim
	await get_tree().process_frame
	SimHilo.quieta("restart") # --- proceso/98 --- el lanzador pudo largar otro lote antes de soltarla
	if vieja != null:
		vieja.soltar() # paso 6e: sin esto cada reinicio dejaba la partida anterior en memoria
	_new_game()


# --- ronda 6 ---
## Dificultad de la IA del jugador `pid` en esta partida ("" si no la maneja una IA).
func dificultad_ia(pid: int) -> String:
	return str((_replay_meta.get("ia_cfg", {}) as Dictionary).get(str(pid), {}).get("dificultad", ""))


## Una escaramuza de verdad contra la IA: ni campaña, ni demo, ni repetición, ni IA contra IA.
func partida_normal() -> bool:
	return not _menu_mode and sim.scenario == null and not (_args.has("demo") or _args.has("replay") or _args.has("aivai") or _args.has("campana"))


## Argumentos para jugar otra vez la misma partida (civilizaciones, semilla, terreno y opciones)
## con las IA rivales en `dif`: el botón «Jugar contra Normal» de la pantalla de fin.
func args_revancha(dif: String) -> Dictionary:
	var a: Dictionary = _args.duplicate(true)
	for k in ["autotest", "shot", "shot-at", "panel", "select", "cam", "abrir", "ayuda", "grilla", "edad"]:
		a.erase(k)
	a["seed"] = str(_seed)
	# --- proceso/102 --- el terreno y el bioma quedan como se pidieron: con la misma semilla se
	# sortean igual; pedir lo sorteado saltea el sorteo, corre el rng y arma otro mapa.
	a["dificultad"] = dif
	var civs: Array = []
	for p in sim.players:
		civs.append(str(p["civ"]))
	a["civ"] = civs[local]
	if a.has("lugares"):
		var sl: Array = a["lugares"]
		for i in sl.size():
			sl[i]["civ"] = civs[i]
			if sl[i].get("ia", false) and sim.enemies(local, i):
				sl[i]["dificultad"] = dif
	else:
		a["civs"] = ",".join(civs)
	return a


func jugar_revancha(dif: String) -> void:
	_start(args_revancha(dif))
# --- fin ronda 6 ---


func set_paused(p: bool) -> void:
	if SesionRed.activa != null and SesionRed.activa.lock != null: # --- red --- pausas limitadas y compartidas
		SesionRed.activa.pausa_local(p)
		return
	paused = p


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if not k.pressed or k.echo or _menu_mode or _cargando: # --- fluidez 6 ---
		return
	# --- veterano ronda 4 --- teclas de Opciones → Teclas (Pausa del teclado, siempre)
	if Teclas.es(k.physical_keycode, "ayuda"):
		hud._toggle_help()
	elif Teclas.es(k.physical_keycode, "velocidad") and SesionRed.activa == null: # --- red --- sin velocidad en red
		speed = 2.0 if speed == 1.0 else (4.0 if speed == 2.0 else 1.0)
	elif k.physical_keycode == KEY_PAUSE or Teclas.es(k.physical_keycode, "pausa"):
		hud.toggle_menu()


var sim_us := 0 # --- rendimiento 70 --- µs de simulación acumulados (para medir)
var espera_us := 0 # --- proceso 79 --- µs que el hilo principal esperó al de la simulación (para medir)
var publicar_us := 0 # --- proceso 79 --- µs de publicar los ticks del hilo (on_tick y eventos; para medir)


# --- simulación en hilo (proceso/79, C-122 a) ---
var _hilo: SimHilo = null # null: un solo hilo (--sim-hilo=0 o data/rendimiento.json)
var _pasos_hilo := 0 # ticks que tocan en este cuadro (los lanza el Lanzador)
var _alfa_hilo := 0.0 # interpolación del cuadro: la foto es la del cuadro anterior
var _lanzador: Lanzador = null


## El último nodo en procesarse del cuadro: lo que lee la simulación (la interfaz, el control,
## main) ya corrió; acá se lanzan los ticks y se dibuja mientras tanto (SimHilo).
class Lanzador extends Node:
	var main: Node
	func _process(delta: float) -> void:
		main._cuadro_en_hilo(delta)


## ¿La simulación de esta partida va en hilo? (al armar la escena)
func _armar_hilo() -> void:
	SimHilo.quieta("armar") # --- proceso/98 --- el hilo de la partida anterior pudo quedar corriendo
	_hilo = SimHilo.new(sim) if SimHilo.activo_por_defecto(_args) else null
	SimHilo.activo = _hilo # --- proceso/98 ---
	if _hilo != null and _lanzador == null:
		_lanzador = Lanzador.new()
		_lanzador.name = "LanzadorSimulacion"
		_lanzador.main = self
		_lanzador.process_priority = 1000 # después de todos los demás nodos
		add_child(_lanzador)
	# --- proceso/89 --- La simulación corre mientras el motor dibuja (ver `_cuadro_en_hilo`).
	_lanzar_al_dibujar = 0
	_solapa_dibujo = _hilo != null and SimHilo.solapa_dibujo(_args)
	if _solapa_dibujo and not RenderingServer.frame_pre_draw.is_connected(_hilo_al_dibujar):
		RenderingServer.frame_pre_draw.connect(_hilo_al_dibujar)
		RenderingServer.frame_post_draw.connect(_hilo_tras_dibujar)
	if _hilo == null and sim != null:
		sim.buzon = null
	# --- proceso/98 --- la simulación entre cuadros (ver `_cuadro_cruza`); no en red (el lockstep
	# cierra e inyecta turnos dentro del cuadro) ni con la solapa del dibujo
	_cruza = _hilo != null and not _solapa_dibujo and SimHilo.entre_cuadros(_args) and SesionRed.activa == null and not _args.has("red")
	SimHilo.cruza = _cruza
	process_priority = 999 if _cruza else 0 # (main lee la simulación viva en su _process)
	if _cruza and not get_tree().node_added.is_connected(SimHilo.marcar_lector):
		get_tree().node_added.connect(SimHilo.marcar_lector)
	if _cruza:
		for n in get_tree().root.find_children("*", "", true, false):
			SimHilo.marcar_lector(n)
	if _cruza and not get_window().window_input.is_connected(_barrera_entrada):
		get_window().window_input.connect(_barrera_entrada)
	# (también bajo una herramienta o una prueba que extiende SceneTree: sus corrutinas leen la
	# simulación al volver de `process_frame`; tools/fps_partida.gd mide el modo de verdad)
	_cruza_al_dibujo = _cruza and (_args.has("autotest") or (get_tree().get_script() != null and not SimHilo.medir_real))
	if _cruza_al_dibujo and not get_tree().process_frame.is_connected(_barrera_cuadro):
		get_tree().process_frame.connect(_barrera_cuadro) # las corrutinas del autotest leen la simulación al volver
		RenderingServer.frame_pre_draw.connect(_lanzar_cruza_al_dibujo)
	SimHilo.barreras.clear()
	SimHilo.barreras_us = 0
	# --- fin proceso/98 ---
	print("SIMULACION: %s" % (("en hilo, mientras el motor dibuja" if _solapa_dibujo else ("en hilo, entre cuadros" if _cruza else "en hilo, mientras se mueve la vista")) if _hilo != null else "en el hilo principal"))


## Lanza los ticks del cuadro, dibuja con la foto del anterior mientras tanto, espera y publica.
## --- proceso/89 --- Con `_solapa_dibujo` (data/rendimiento.json → simulacion_mientras_dibuja,
## --sim-solapa=dibujo|vista) la vista se mueve acá con la simulación quieta y los ticks se lanzan
## al empezar el dibujo del motor (`RenderingServer.frame_pre_draw`, ya pasaron los procesos, las
## llamadas diferidas, los `_draw` y los temporizadores: nada de la interfaz corre hasta el cuadro
## siguiente) y se esperan al terminarlo (`frame_post_draw`, antes de la entrada del cuadro
## siguiente). El hilo se superpone con todo el dibujo del motor en lugar de solo con `dibujar`.
func _cuadro_en_hilo(delta: float) -> void:
	if _hilo == null or _cargando or view == null or sim == null or _hilo.sim != sim:
		return
	if _cruza: # --- proceso/98 ---
		_cuadro_cruza(delta)
		return
	if _hilo.ocupado(): # (no debería: `frame_post_draw` ya esperó)
		_hilo_tras_dibujar()
	var red: SesionRed = SesionRed.activa if SesionRed.activa != null and SesionRed.activa.lock != null else null
	if _lanzar_al_dibujar > 0: # el motor no dibujó (ventana minimizada, sin ventana): como antes
		var n := _lanzar_al_dibujar
		_lanzar_al_dibujar = 0
		_hilo.lanzar(n, red)
		_hilo.esperar()
		_publicar_hilo(red)
	if paused:
		_instantanea() # --- proceso/98 ---
		view.render(1.0, 0.0)
		return
	view.preparar(delta)
	_hilo.velocidad = speed
	if _solapa_dibujo:
		_instantanea() # --- proceso/98 ---
		view.dibujar(_alfa_hilo, delta)
		_lanzar_al_dibujar = _pasos_hilo
		return
	_hilo.lanzar(_pasos_hilo, red)
	view.dibujar(_alfa_hilo, delta)
	_hilo.esperar()
	_publicar_hilo(red)
	_instantanea() # --- proceso/98 ---


# --- proceso/98: la simulación entre cuadros (C-122 a, la otra mitad) ---
var _cruza := false
var _lanzar_cruza_n := -1 # ticks que se lanzan en la llamada diferida del final del cuadro (-1: ninguno)
var _lanzar_cruza_dt := 0.0
var _pend_cruza := 0 # ticks contados y todavía no lanzados (el hilo seguía con el lote anterior)
var _cuadros_corriendo := 0 # cuadros dibujados con el hilo todavía corriendo (para medir)


## Con `_cruza` (--sim-cruza=1, data/rendimiento.json → simulacion_entre_cuadros) el lote de ticks
## se lanza al final de un cuadro y corre durante el siguiente: la entrada, la interfaz que ya lee
## la instantánea (Instantanea, prioridad 0) y el dibujo del motor van a la par. Se espera en la
## primera barrera (`SimHilo.quieta`: lo que todavía lee la simulación viva, que con prioridad 999
## va al final del cuadro, o un clic o una tecla) o acá. El cuadro:
##
##     entrada (clic o tecla: barrera) · interfaz con la instantánea      a la par del hilo
##     main, control y lo que lee la simulación viva (999): barrera        simulación quieta
##     lanzador: esperar, publicar (vista, hud, audio), instantánea nueva, preparar
##     llamadas diferidas: los _draw del cuadro, después la largada (`_lanzar_cruza`) y dibujar
##     temporizadores, dibujo del motor, cuadro siguiente                 a la par del hilo
func _cuadro_cruza(delta: float) -> void:
	if SimHilo.corriendo(): # el lote sigue: se dibuja con la foto que hay y se cuentan los ticks
		_cuadros_corriendo += 1
		if not paused:
			view.dibujar(_alfa_hilo, delta)
		return
	_hilo.esperar() # (terminó: no espera)
	if _lanzar_cruza_n > 0: # el motor no dibujó (ventana minimizada, sin ventana): el lote, acá
		var n := _lanzar_cruza_n
		_lanzar_cruza_n = -1
		if _hilo.por_publicar:
			_publicar_hilo(null)
		_hilo.lanzar(n, null)
		_hilo.esperar()
	if _hilo.por_publicar:
		_publicar_hilo(null)
	_instantanea()
	if paused:
		view.render(1.0, 0.0)
		return
	view.preparar(delta)
	_hilo.velocidad = speed
	_lanzar_cruza_n = _pend_cruza
	_pend_cruza = 0
	_lanzar_cruza_dt = delta
	if _cruza_al_dibujo: # autotest: se larga al empezar el dibujo del motor (después de los temporizadores)
		view.dibujar(_alfa_hilo, delta)
		return
	_lanzar_cruza.call_deferred() # después de los _draw que pidió la interfaz en este cuadro


## --- proceso/98 --- Con el autotest, el lote se larga al empezar el dibujo del motor: sus
## corrutinas vuelven de los temporizadores (después de las llamadas diferidas) y de
## `process_frame` (antes de la interfaz) y leen la simulación; así la ven quieta.
var _cruza_al_dibujo := false


func _lanzar_cruza_al_dibujo() -> void:
	var n := _lanzar_cruza_n
	_lanzar_cruza_n = -1
	if n <= 0 or not _cruza or _hilo == null or _cargando or not is_instance_valid(view) or sim == null or _hilo.sim != sim or paused:
		return
	_hilo.lanzar(n, null)


func _lanzar_cruza() -> void:
	var n := _lanzar_cruza_n
	_lanzar_cruza_n = -1
	if n < 0 or not _cruza or _hilo == null or _cargando or not is_instance_valid(view) or sim == null or _hilo.sim != sim or paused:
		return
	_hilo.lanzar(n, null)
	view.dibujar(_alfa_hilo, _lanzar_cruza_dt)


## La barrera de la entrada: un clic, una tecla o la rueda pueden leer la simulación (el control,
## los botones de la interfaz); mover el mouse, no (lo que sí la lee al pasar llama a `quieta`).
func _barrera_entrada(ev: InputEvent) -> void:
	if not ev is InputEventMouseMotion:
		SimHilo.quieta("entrada")


func _barrera_cuadro() -> void:
	SimHilo.quieta("autotest")


## La instantánea de la interfaz (Instantanea): se arma con la simulación quieta, una vez por
## cuadro, y no se toca más; la interfaz que ya la lee no mira `sim` en su _process.
var inst: Instantanea = null
var inst_us := 0 # µs de armar instantáneas (para medir)


func _instantanea() -> void:
	if sim == null or hud == null or ctrl == null:
		return
	var t0 := Time.get_ticks_usec()
	inst = Instantanea.armar(sim, local, ctrl, inst)
	inst.poder = _poder_medir() # --- proceso/131 ---
	hud.al_publicar(inst)
	ctrl.al_publicar(inst) # --- proceso/98 (segunda parte) --- lo que el control lee con el hilo corriendo
	get_tree().call_group("instantanea", "al_publicar", inst) # --- proceso/98 (segunda parte) --- la capa de barras, paneles, grupos, la guía
	if _obs != null:
		_obs.al_publicar(inst)
	inst_us += Time.get_ticks_usec() - t0
# --- fin proceso/98 ---


## --- proceso/131 --- «¿Voy ganando?»: la cuenta del poder comparado (PoderPartida), cada
## `poder.cada_s`, con la simulación quieta; la última va en cada instantánea.
var _poder: PoderPartida = null
var _poder_ult := {}


func _poder_medir() -> Dictionary:
	var obs := _obs != null
	if not (Opciones.poder_observador if obs else Opciones.poder_jugador) or sim.scenario != null and not obs:
		return {}
	if _poder == null or _poder.sim != sim:
		_poder = PoderPartida.new(sim, local)
		_poder_ult = {}
	_poder.local = local
	if _poder.toca() or _poder_ult.is_empty() or str(_poder_ult.get("modo", "")) != ("completo" if obs else "jugador"):
		_poder_ult = _poder.medir(obs, view != null and view.fog_on)
	return _poder_ult


var _solapa_dibujo := false # --- proceso/89 ---
var _lanzar_al_dibujar := 0 # ticks que se lanzan en `frame_pre_draw`


## --- proceso/89 --- Al empezar el dibujo del motor: los ticks del cuadro, en el hilo.
func _hilo_al_dibujar() -> void:
	var n := _lanzar_al_dibujar
	_lanzar_al_dibujar = 0
	if n <= 0 or _hilo == null or _cargando or view == null or sim == null or _hilo.sim != sim or _hilo.ocupado():
		return
	var red: SesionRed = SesionRed.activa if SesionRed.activa != null and SesionRed.activa.lock != null else null
	_hilo.lanzar(n, red)


## --- proceso/89 --- Al terminar el dibujo del motor: se espera al hilo y se publica lo nuevo.
func _hilo_tras_dibujar() -> void:
	if _hilo == null or not _hilo.ocupado():
		return
	_hilo.esperar()
	if _cargando or view == null or sim == null or _hilo.sim != sim:
		return
	var red: SesionRed = SesionRed.activa if SesionRed.activa != null and SesionRed.activa.lock != null else null
	_publicar_hilo(red)


## Lo que deja el lote de ticks: la cuenta de tiempos, el lockstep frenado y los eventos de cada
## tick para la vista, el hud, el audio y la cámara de cine.
func _publicar_hilo(red: SesionRed) -> void:
	_hilo.por_publicar = false # --- proceso/98 ---
	sim_us += _hilo.us
	espera_us += _hilo.us_espera
	var tick_s := sim.tick_ms / 1000.0
	if _hilo.frenado and red != null:
		_acc += (_hilo.pedidos - _hilo.hechos) * tick_s
		_acc = red.acumulado_al_frenar(_acc, tick_s, MAX_STEPS_PER_FRAME) # --- red 70 ---
	var evs := _hilo.eventos
	var tp := Time.get_ticks_usec()
	for i in evs.size():
		var ultimo := i == evs.size() - 1
		view.on_tick(evs[i], ultimo, _hilo.pre if ultimo else {})
		if _cine != null: # --- trailer (proceso/75) --- la cámara que sigue la pelea
			_cine.on_events(evs[i])
		_obs_eventos(evs[i]) # --- modo observador (proceso/94) ---
		hud.on_events(evs[i])
		audio.on_events(evs[i])
	publicar_us += Time.get_ticks_usec() - tp


## Cuántos ticks tocan en este cuadro (como el bucle de un solo hilo, sin darlos).
func _planear_hilo(delta: float) -> void:
	_pasos_hilo = 0
	var tick_s := sim.tick_ms / 1000.0
	_alfa_hilo = clampf(_acc / tick_s, 0.0, 1.0)
	_acc += delta * speed
	var tope := MAX_STEPS_PER_FRAME
	var red: SesionRed = SesionRed.activa if SesionRed.activa != null and SesionRed.activa.lock != null else null # --- red ---
	if red != null:
		red.volcar_foto() # --- instantaneas --- (antes_del_paso la vuelca; acá, en el hilo principal)
		tope = red.pasos_por_cuadro(MAX_STEPS_PER_FRAME)
		if tope > MAX_STEPS_PER_FRAME:
			_acc = tick_s * tope
	while _acc >= tick_s and _pasos_hilo < tope:
		_acc -= tick_s
		_pasos_hilo += 1
	if _pasos_hilo >= tope:
		_acc = 0.0
# --- fin proceso 79 ---


func _process(delta: float) -> void:
	if _cargando or view == null: # --- fluidez 6 --- (y --explorar, que sale sin armar la vista)
		return
	_niebla_camara()
	# --- proceso/98 --- con la simulación entre cuadros, los ticks se cuentan siempre; lo demás
	# (lee la simulación viva) espera a un cuadro con la simulación quieta
	var en_hilo := _hilo != null and _hilo.sim == sim
	if en_hilo: # --- proceso 79 --- los ticks y el dibujo, en el Lanzador
		_pasos_hilo = 0
		if not paused:
			_planear_hilo(delta)
			if _cruza:
				_pend_cruza = mini(_pend_cruza + _pasos_hilo, MAX_STEPS_PER_FRAME)
			view.velocidad = speed
			if _menu_mode:
				_drift += delta * 0.035
				var c0 := sim.map.n / 2.0
				cam.look_at_point(Vector3(c0 + cos(_drift) * 30.0, 0, c0 + sin(_drift * 1.3) * 30.0))
	if _cruza and SimHilo.lista(self, delta) < 0.0:
		return
	_errores.flush(sim)
	if en_hilo:
		pass
	elif not paused:
		_acc += delta * speed
		var tick_s := sim.tick_ms / 1000.0
		var steps := 0
		var tope := MAX_STEPS_PER_FRAME
		var red: SesionRed = SesionRed.activa if SesionRed.activa != null and SesionRed.activa.lock != null else null # --- red ---
		if red != null:
			tope = red.pasos_por_cuadro(MAX_STEPS_PER_FRAME)
			if tope > MAX_STEPS_PER_FRAME:
				_acc = tick_s * tope
		while _acc >= tick_s and steps < tope:
			if red != null and not red.antes_del_paso(): # --- red --- falta el turno del rival, pausa o desincronización
				_acc = red.acumulado_al_frenar(_acc, tick_s, MAX_STEPS_PER_FRAME) # --- red 70 ---
				break
			var t0 := Time.get_ticks_usec()
			sim.step()
			if red != null:
				red.despues_del_paso() # --- red ---
			# Telemetría: un tick que no entra en su parte del cuadro a la velocidad actual.
			var us := Time.get_ticks_usec() - t0
			sim_us += us # --- rendimiento 70 --- medición (tools/aldeanos_animados.gd --modo=fps)
			if us > int(sim.tick_ms * 1000 / maxf(1.0, speed)):
				sim.tele.add(sim.tick, "tick_lento", -1, -1, -1, {"ms": us / 1000, "x": speed}, "tl", 50)
			view.on_tick(sim.events)
			if _cine != null: # --- trailer (proceso/75) --- la cámara que sigue la pelea
				_cine.on_events(sim.events)
			_obs_eventos(sim.events) # --- modo observador (proceso/94) ---
			hud.on_events(sim.events)
			audio.on_events(sim.events)
			_acc -= tick_s
			steps += 1
		if steps >= tope: # --- red --- (tope: MAX_STEPS_PER_FRAME fuera de la red)
			_acc = 0.0
		view.velocidad = speed
		view.render(_acc / tick_s, delta)
		if _menu_mode:
			# Cámara de fondo que recorre el mapa despacio.
			_drift += delta * 0.035
			var c := sim.map.n / 2.0
			cam.look_at_point(Vector3(c + cos(_drift) * 30.0, 0, c + sin(_drift * 1.3) * 30.0))
	else:
		view.render(1.0, 0.0)
	if _hilo == null or _hilo.sim != sim:
		_instantanea() # --- proceso/98 --- (en un solo hilo)
	_maybe_shot()
	if sim != null and not _menu_mode and not _cargando and not _args.has("replay"): # --- instantaneas --- (antes del autoguardado: la usa)
		Guardado.foto_periodica(sim)
	_autoguardar() # --- fluidez 6 ---
	_contar_avisos() # --- ronda 8 ---
	_salir_a() # --- partida a medida ---
	if _args.has("perf"):
		_perf_t += delta
		if _perf_t >= 5.0:
			_perf_t = 0.0
			print("perf: %d fps · tick %d · %d entidades activas · %d objetos dibujados · %d mil triángulos · texturas %d MB · video %d MB" % [Engine.get_frames_per_second(), sim.tick, sim.actives.size(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
				RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576])


## --- ronda 8 --- --contar-avisos=MIN (con --aivai): cuenta los avisos que vería el jugador 0
## como si fuera humano y, a los MIN minutos de juego, los imprime y sale.
func _contar_avisos() -> void:
	if not _args.has("contar-avisos") or hud == null:
		return
	if not hud.contar_avisos:
		hud.contar_avisos = true
		Opciones.aplicar_aprendizaje() # los de la línea de comandos (--aprendizaje), no los del usuario
	if sim.tick * sim.tick_ms < int(_args["contar-avisos"]) * 60000:
		return
	var total := 0
	var filas: Array = []
	for k in hud.conteo_avisos:
		total += int(hud.conteo_avisos[k])
		filas.append([int(hud.conteo_avisos[k]), k])
	filas.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	print("AVISOS total %d en %s min (pob %d/%d)" % [total, _args["contar-avisos"], int(sim.players[local]["pop"]), int(sim.players[local]["pop_cap"])])
	for f in filas:
		print("AVISOS %4d  %s" % f)
	get_tree().quit(0)


## --- movimiento 60 --- --serie=S1,S2,…: capturas intermedias (sin pausar) a esos segundos de
## juego, en <shot>_1.png, <shot>_2.png…; la de --shot-at cierra la serie.
var _serie_i := 0
var _serie_espera := -1 # --- proceso 109 ---
func _maybe_serie() -> void:
	if not _args.has("serie") or not _args.has("shot"):
		return
	var ts: PackedStringArray = (_args["serie"] as String).split(",")
	if _serie_i >= ts.size() or sim.tick * sim.tick_ms / 1000.0 < float(ts[_serie_i]):
		return
	# --- proceso 109 --- --cams=a;b;c: la cámara de cada captura de la serie (espera 4 cuadros)
	if _args.has("cams"):
		var cs: PackedStringArray = (_args["cams"] as String).split(";")
		if _serie_espera < 0:
			_poner_cam(cs[mini(_serie_i, cs.size() - 1)])
			_serie_espera = 4
			return
		_serie_espera -= 1
		if _serie_espera > 0:
			return
		_serie_espera = -1
	_serie_i += 1
	var img := get_viewport().get_texture().get_image()
	var path: String = (_args["shot"] as String).get_basename() + "_%d.png" % _serie_i
	img.save_png(path)
	print("captura: ", path)


## --- realismo 2 (proceso/78) --- Punto para las capturas de vegetación: el árbol más cercano a
## la base propia que tenga al menos 10 árboles a 4 casillas, corrido 3 casillas hacia la base.
func _borde_del_monte() -> Vector2:
	var b := Vector2(sim.bases[local].x, sim.bases[local].y)
	var arboles: Array[Vector2] = []
	for e in sim.entities:
		if e.type == "arbol":
			arboles.append(Vector2(e.tx, e.ty))
	var best := b
	var best_d := INF
	for t in arboles:
		var d := t.distance_squared_to(b)
		if d >= best_d:
			continue
		var cerca := 0
		for u in arboles:
			if t.distance_squared_to(u) <= 16.0:
				cerca += 1
		if cerca >= 10:
			best = t
			best_d = d
	return best + (b - best).normalized() * 3.0 if best != b else b


## Cámara de las capturas: x,z,zoom[,inclinación] (o monte, esquina, demo y bX relativos).
func _poner_cam(spec: String) -> void:
	var c: PackedStringArray = spec.split(",")
	var at_base := Vector3.ZERO
	if c[0] == "monte": # --- realismo 2 (proceso/78) --- --cam=monte,zoom: borde del monte más cercano a la base propia
		var mp := _borde_del_monte()
		c = PackedStringArray([str(mp.x), str(mp.y)] + Array(c.slice(1)))
	if c[0] == "esquina" and sim.has_meta("demo_esquina"): # --- proceso 100 --- esquina del recinto de --demo=piezas
		var ep: Vector2 = sim.get_meta("demo_esquina")
		c = PackedStringArray([str(ep.x + float(c[1])), str(ep.y + float(c[2]))] + Array(c.slice(3)))
	if c[0] == "demo" and sim.has_meta("demo_cam"): # --- proceso 100 (segunda tanda) --- --cam=demo,dx,dz,zoom[,inclinación]: relativa a la cámara de la demo
		var dm: Vector2 = sim.get_meta("demo_cam")
		c = PackedStringArray([str(dm.x + float(c[1])), str(dm.y + float(c[2]))] + Array(c.slice(3)))
	if c[0].begins_with("b"): # --cam=b3,b-2,…: relativo a la base propia (cambia con la semilla)
		at_base = Vector3(sim.bases[local].x, 0, sim.bases[local].y)
	cam.look_at_point(at_base + Vector3(float(c[0].trim_prefix("b")), 0, float(c[1].trim_prefix("b"))))
	if c.size() > 2:
		cam.zoom = float(c[2])
		cam.set("_zoom_target", float(c[2]))
	if c.size() > 3:
		cam.pitch_deg = float(c[3])


func _maybe_shot() -> void:
	_maybe_serie()
	if not _args.has("shot") or _shot_done:
		return
	var at := float(_args.get("shot-at", "2"))
	if sim.tick * sim.tick_ms / 1000.0 < at:
		return
	_shot_done = true
	if _args.has("cam"):
		_poner_cam(str(_args["cam"]))
	if _args.has("edad") and not _args.has("demo"): # --- aldeanos por retrato --- captura en esa edad
		sim.players[local]["age"] = clampi(int(_args["edad"]), 1, 4)
	if _args.has("select"):
		# --select=tipo (todos) o tipo:N (los primeros N; con 1, el panel de una sola unidad)
		var sp := (_args["select"] as String).split(":")
		var ids: Array[int] = []
		for e in sim.actives:
			if e.owner == local and e.type == sp[0] and (sp.size() < 2 or ids.size() < int(sp[1])):
				ids.append(e.id)
		ctrl.select_ids(ids)
		if _args.has("cola") and not ids.is_empty(): # --- proceso 91 --- --cola=N: N en la cola de lo elegido (capturas)
			var pb: SimEntity = sim.by_id[ids[0]]
			for k in int(_args["cola"]):
				for r in ["alimento", "madera", "piedra", "riqueza"]:
					sim.players[local]["res"][r] = int(sim.players[local]["res"].get(r, 0)) + 200
				sim.push_command({"t": "train", "player": local, "building": pb.id, "type": (pb.def.get("produce", ["aldeano"]) as Array)[0]})
			await get_tree().create_timer(1.5).timeout # que la simulación los tome
	if _args.has("avisos"): # --- proceso 91 --- avisos de muestra para las capturas del HUD
		hud.notify("Tu aldeano está inactivo", -1.0, "info")
		hud.notify("Te atacan cerca del centro\nLos aldeanos pueden refugiarse con la campana.", -1.0, "ataque", Vector3(sim.bases[local].x + 6, 0, sim.bases[local].y + 4))
		hud.notify("Sitio sagrado tomado por tu pueblo", -1.0, "hito")
	# --- órdenes ---
	if _args.has("formacion"):
		ctrl.formacion = _args["formacion"]
		sim.push_command({"t": "formar", "player": local, "ids": ctrl.selection.duplicate(), "form": ctrl.formacion})
	if _args.has("bengala"):
		var bb := sim.bases[local]
		ctrl.flare(Vector3(bb.x + 6, 0, bb.y + 6))
		for i in 2:
			sim.step()
			hud.on_events(sim.events)
	# --- fin órdenes ---
	# --- veterano --- (--banco=recurso:n,…; --colocar=tipo|hito: modo de colocación en el
	# centro de la pantalla; --ayuda=N: ayuda de la casilla N de la grilla)
	if _args.has("banco"):
		for kv in (_args["banco"] as String).split(","):
			var par := kv.split(":")
			if par.size() == 2:
				sim.players[local]["res"][par[0]] = int(par[1])
	if _args.has("colocar"):
		var ptype: String = _args["colocar"]
		if ptype == "hito":
			ptype = sim.dp(local).hitos[0][0]
		var pcost := sim.dp(local).cost_of(ptype, int(sim.players[local]["age"]))
		for k in pcost:
			sim.players[local]["res"][k] = maxi(int(sim.players[local]["res"].get(k, 0)), int(pcost[k]))
		var vids: Array[int] = []
		for e in sim.actives:
			if e.owner == local and e.fn == "civil" and e.inside < 0:
				vids.append(e.id)
		ctrl.select_ids(vids)
		ctrl.run_command({"kind": "build", "id": ptype, "cost": pcost, "locked": ""})
		ctrl.mouse_override = Vector2(960, 430)
		ctrl.enabled = true # solo para que siga al cursor fijo; la entrada real sigue apagada
		if _args.has("planeadas"): # --- proceso 80 --- obras encoladas con Mayús, como planos (capturas)
			var g := cam.ground_at(Vector2(960, 430))
			ctrl.planear_para_captura(str(_args.get("planear", "casa" if sim.dp(local).edificios.has("casa") else ptype)), int(_args["planeadas"]), int(g.x), int(g.z))
			await get_tree().create_timer(3.0).timeout # que la simulación ponga los cimientos y los aldeanos arranquen
			ctrl.mouse_override = Vector2(1300, 620) # el plano del cuartel, fuera de las obras
	if _args.has("grilla"): # --- paso 6 --- antes que la ayuda: así la ayuda puede ser la de un submenú (--grilla=investigar)
		ctrl.open_submenu(_args["grilla"])
	if _args.has("ayuda"):
		await get_tree().process_frame
		var slot := int(_args["ayuda"])
		var c := Controller.cmd_at(ctrl.commands(), slot)
		if not c.is_empty():
			var card: Control = hud._card
			hud.show_tip(c, card.get_global_rect()) # --- iconos --- anclada a la grilla, como con el mouse (no tapa la fila de arriba)
	# --- fin veterano ---
	# --- paneles --- (--panel=economia,edad,pueblo,sucesos,puntaje,fin para las capturas)
	if _args.has("panel") and hud.paneles != null:
		for w in (_args["panel"] as String).split(","):
			if w == "fin":
				hud.paneles.show_end(local)
			elif w == "fin-derrota": # --- aprender --- (la partida termina ahí, ganada por el primer rival)
				var foe := 1 if local == 0 else 0
				sim.win(foe, "conquista")
				hud.paneles.show_end(foe)
			elif w == "fin-victoria": # --- ronda 6 --- ganada por rendición: el festejo y «Jugar contra …»
				sim.win(local, "rendicion")
				hud.paneles.show_end(local)
			elif w == "fin-tiempo": # --- opciones de partida --- (termina ya por tiempo límite y puntos)
				if int(sim._opts.get("tiempo_limite_min", 0)) == 0:
					sim._opts["tiempo_limite_min"] = 30
				sim.end_by_time()
				var tw := sim.winner
				hud.paneles.show_end(local if tw >= 0 and not sim.enemies(local, tw) else tw)
			elif w == "atajos": # --- C-35 b --- la hoja de atajos, para la captura
				hud.atajos_hoja.toggle()
			else:
				hud.paneles.toggle(w)
	# --- fin paneles ---
	paused = true
	for i in 12:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var path: String = _args["shot"]
	img.save_png(path)
	print("captura: ", path)
	print("HUD_COBERTURA: ", hud.texto_cobertura()) # --- proceso/106 ---
	save_telemetry() # las partidas que terminan con --shot también dejan su telemetría
	salir()


# ---------------------------------------------------------------- Prueba de punta a punta

func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _mouse(pos: Vector2, button: int, pressed: bool) -> void:
	ctrl.mouse_override = pos
	# --- escala --- los eventos inyectados llegan en píxeles de la ventana; `pos` está en
	# unidades de la interfaz (estirada desde 1920×1080), así que se convierte.
	var wp := get_viewport().get_final_transform() * pos
	# --- fin escala ---
	var mv := InputEventMouseMotion.new()
	mv.position = wp
	mv.global_position = wp
	Input.parse_input_event(mv)
	if button == 0:
		return
	var mb := InputEventMouseButton.new()
	mb.position = wp
	mb.global_position = wp
	mb.button_index = button
	mb.pressed = pressed
	Input.parse_input_event(mb)


func _key_tap(code: int) -> void:
	for pressed in [true, false]:
		var k := InputEventKey.new()
		k.physical_keycode = code
		k.keycode = code
		k.pressed = pressed
		Input.parse_input_event(k)


## Punto de pantalla de suelo libre cerca de la casilla (cx, cy): sin edificio ni recurso en la
## casilla y sin nada que el cursor tome (en algunos mapas, el lugar fijo caía en un árbol).
func _suelo_libre(cx: float, cy: float) -> Vector2:
	for r in range(0, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var tx := int(cx) + dx
				var ty := int(cy) + dy
				var sp := _screen(tx + 0.5, ty + 0.5)
				# --- fluidez 9 --- ni bajo la interfaz ni fuera de la ventana: el clic no llegaría al mundo
				if sim.map.is_free_rect(tx - 1, ty - 1, 3, 3) and ctrl.pick(sp) < 0 and not ctrl._over_hud(sp) \
						and Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(-40).has_point(sp):
					return sp
	return _screen(cx, cy)


## Punto de pantalla de una casilla, sobre el relieve: el cursor busca el suelo a su altura
## (RtsCamera.ground_at), y con la altura en 0 un trazo de muro caía una fila corrido.
func _screen(x_tiles: float, z_tiles: float) -> Vector2:
	return cam.cam.unproject_position(Vector3(x_tiles, WorldView.height_at(x_tiles, z_tiles), z_tiles))


# --- órdenes ---
func _key_mod(code: int, ctrl_on: bool, shift_on: bool = false, alt_on: bool = false) -> void:
	for pressed in [true, false]:
		var k := InputEventKey.new()
		k.physical_keycode = code
		k.keycode = code
		k.ctrl_pressed = ctrl_on
		k.shift_pressed = shift_on
		k.alt_pressed = alt_on
		k.pressed = pressed
		Input.parse_input_event(k)


func _click(pos: Vector2, button: int = MOUSE_BUTTON_LEFT) -> void:
	_mouse(pos, 0, false)
	await _frames(2)
	_mouse(pos, button, true)
	_mouse(pos, button, false)
	await _frames(3)


## Órdenes y comodidades como AoE4 (proceso/23, parte B): ociosos, atajos, marcadores,
## cola global, mantener posición, patrullar, formaciones y rumbo con arrastre.
func _autotest_ordenes(check: Callable) -> void:
	speed = 1.0
	var base := sim.bases[local]
	var at = ctrl.atajos
	cam.look_at_point(Vector3(base.x + 2, 0, base.y + 2))
	await _frames(3)
	# Barra de recursos: aldeanos por recurso y botón de ociosos.
	var vill: Array[int] = []
	for e in sim.actives:
		if e.owner == local and e.fn == "civil" and e.inside < 0:
			vill.append(e.id)
	sim.push_command({"t": "stop", "player": local, "ids": vill.slice(0, 2)})
	await get_tree().create_timer(0.3).timeout
	var idle_n: int = at.ociosos_aldeanos().size()
	check.call("hay aldeanos ociosos para el botón (%d)" % idle_n, idle_n >= 2)
	var boton := Rect2()
	for h in hud._top._hits:
		if String(h[2]).begins_with("Aldeanos ociosos"):
			boton = h[0]
	check.call("la barra de recursos tiene el botón de aldeanos ociosos", boton.size.x > 0)
	await _click(hud._top.global_position + boton.get_center())
	var s1 := ctrl.selected_entities()
	check.call("clic en el botón: selecciona un aldeano ocioso (%d)" % s1.size(), s1.size() == 1 and s1[0].fn == "civil" and s1[0].order == SimEntity.Order.IDLE)
	_key_mod(KEY_PERIOD, false, true)
	await _frames(3)
	check.call("Mayús + «.»: todos los aldeanos ociosos (%d de %d)" % [ctrl.selection.size(), idle_n], ctrl.selection.size() == idle_n)
	var con_trabajo := 0
	for h in hud._top._hits:
		if String(h[2]).begins_with("Aldeanos en"):
			con_trabajo += 1
	check.call("aldeanos por recurso debajo de cada recurso (%d)" % con_trabajo, con_trabajo == 4)
	# Militares: M todos, «,» el siguiente ocioso.
	var mil: Array[int] = []
	for i in 6:
		mil.append(sim.spawn_unit("guerrero" if i % 2 == 0 else "hondero", local, (base.x + 6) * 1000 + (i % 3) * 800, (base.y + 9) * 1000 + (i / 3) * 800).id)
	await _frames(4)
	_key_tap(KEY_M)
	await _frames(3)
	check.call("M selecciona todos los militares (%d)" % ctrl.selection.size(), ctrl.selection.size() == 6)
	_key_tap(KEY_COMMA)
	await _frames(3)
	check.call("«,» selecciona el siguiente militar ocioso", ctrl.selection.size() == 1 and mil.has(ctrl.selection[0]))
	_key_mod(KEY_COMMA, true)
	await _frames(3)
	check.call("Ctrl + «,»: todos los militares ociosos (%d)" % ctrl.selection.size(), ctrl.selection.size() == 6)
	# Grilla militar: formación en línea (X), mantener posición (D) y patrullar (E + clic).
	var slots := {}
	for c in ctrl.commands():
		slots[c["id"]] = c["slot"]
	check.call("la grilla militar tiene mantener, patrullar y las cuatro formaciones", slots.has("mantener") and slots.has("patrullar") and slots.has("form_linea") and slots.has("form_columna"))
	_key_tap(Controller.SLOT_KEYS[slots.get("form_linea", 9)])
	await get_tree().create_timer(0.3).timeout
	check.call("X elige la formación en línea y la arma en el lugar", ctrl.formacion == "linea" and not sim.groups.groups.is_empty())
	await get_tree().create_timer(1.5).timeout
	_key_tap(Controller.SLOT_KEYS[slots.get("mantener", 6)])
	await get_tree().create_timer(0.3).timeout
	var hold := 0
	for id in mil:
		if sim.by_id[id].order == SimEntity.Order.HOLD:
			hold += 1
	check.call("D: mantener posición (%d de 6)" % hold, hold == 6)
	_key_tap(Controller.SLOT_KEYS[slots.get("patrullar", 2)])
	await _frames(2)
	check.call("E entra en modo patrullar", ctrl.mode == "patrol")
	await _click(_screen(base.x + 14.0, base.y + 9.0))
	await get_tree().create_timer(0.3).timeout
	var pat := 0
	for id in mil:
		if sim.by_id[id].patrol:
			pat += 1
	check.call("clic: patrullan (%d de 6)" % pat, pat == 6 and ctrl.mode == "")
	# Rumbo arrastrando el clic derecho: la orden lleva el rumbo de la tabla de enteros.
	# Un lugar libre (sin recurso ni unidad debajo): si no, el clic derecho sería recolectar o atacar.
	# La cámara se centra en el trazo: con la lente abierta (proceso/59) el zoom inicial muestra
	# menos casillas hacia abajo y el punto de llegada quedaba fuera de la pantalla.
	cam.look_at_point(Vector3(base.x + 8.0, 0, base.y + 14.0))
	await _frames(2)
	var a := _screen(base.x + 8.0, base.y + 12.0)
	var b := _screen(base.x + 8.0, base.y + 16.0)
	for dx in range(-10, 11, 2):
		var ca := _screen(base.x + 8.0 + dx, base.y + 12.0)
		if ctrl.pick(ca) < 0:
			a = ca
			b = _screen(base.x + 8.0 + dx, base.y + 16.0)
			break
	_mouse(a, 0, false)
	await _frames(2)
	_mouse(a, MOUSE_BUTTON_RIGHT, true)
	await _frames(2)
	_mouse(b, 0, false)
	await _frames(3)
	check.call("se dibuja la flecha del rumbo mientras se arrastra", ctrl.rpressing)
	_mouse(b, MOUSE_BUTTON_RIGHT, false)
	await _frames(3)
	var last: Dictionary = sim.recording[-1] if not sim.recording.is_empty() else {}
	var want := SimGroups.heading(0, 4000)
	check.call("arrastrar el clic derecho manda mover en línea con rumbo %d (%s)" % [want, str(last.get("rumbo", "?"))], last.get("t", "") == "move" and last.get("form", "") == "linea" and absi(int(last.get("rumbo", -9)) - want) <= 1)
	await get_tree().create_timer(0.3).timeout
	var patrol_left := 0
	for id in mil:
		if sim.by_id[id].patrol:
			patrol_left += 1
	check.call("la orden nueva corta la patrulla", patrol_left == 0)
	# Marcadores de cámara como AoE4 (C-35 b): Ctrl + F1 guarda, F1 vuelve; Ctrl + F4 y F4 el cuarto.
	check.call("de fábrica, los marcadores 1 y 4 están en F1 y F4 (%s, %s)" % [Teclas.texto("marcador_1"), Teclas.texto("marcador_4")], Teclas.tecla("marcador_1") == KEY_F1 and Teclas.tecla("marcador_4") == KEY_F4)
	cam.look_at_point(Vector3(base.x + 3, 0, base.y + 3))
	await _frames(2)
	_key_mod(Teclas.tecla("marcador_1"), true)
	await _frames(2)
	cam.look_at_point(Vector3(base.x + 12, 0, base.y + 4))
	await _frames(2)
	_key_mod(Teclas.tecla("marcador_4"), true)
	await _frames(2)
	cam.look_at_point(Vector3(base.x + 30, 0, base.y + 30))
	await _frames(2)
	_key_tap(Teclas.tecla("marcador_1"))
	await _frames(2)
	check.call("Ctrl + %s guarda la cámara y %s vuelve (%.0f, %.0f)" % [Teclas.texto("marcador_1"), Teclas.texto("marcador_1"), cam.focus.x, cam.focus.z], Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(base.x + 3, base.y + 3)) < 1.5)
	_key_tap(Teclas.tecla("marcador_4"))
	await _frames(2)
	check.call("Ctrl + %s y %s: el cuarto marcador (%.0f, %.0f)" % [Teclas.texto("marcador_4"), Teclas.texto("marcador_4"), cam.focus.x, cam.focus.z], Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(base.x + 12, base.y + 4)) < 1.5)
	# Tab recorre los edificios de producción; T todos los del tipo.
	_key_tap(KEY_TAB)
	await _frames(3)
	var sb := ctrl.selected_entities()
	check.call("Tab selecciona un edificio de producción", sb.size() == 1 and sb[0].is_building() and not (sb[0].def.get("produce", []) as Array).is_empty())
	ctrl.select_ids([mil[0]] as Array[int])
	_key_tap(KEY_T)
	await _frames(3)
	check.call("T: todos los del tipo de lo seleccionado (%d)" % ctrl.selection.size(), ctrl.selection.size() == 3)
	# Cola global: un ícono por edificio que produce; clic lleva al edificio.
	var centro: SimEntity = null
	for e in sim.actives:
		if e.owner == local and e.is_building() and e.capital:
			centro = e
	sim.players[local]["res"]["alimento"] = int(sim.players[local]["res"]["alimento"]) + 500
	sim.players[local]["pob_extra"] = 10 # que no la frene el tope (el tope se recalcula cada tick)
	# Lo que entrena el centro: el aldeano, o el batedor en Palmares (no entrena aldeanos).
	var prod_centro: Array = centro.def.get("produce", [])
	var u_cola: String = "aldeano" if prod_centro.has("aldeano") or prod_centro.is_empty() else str(prod_centro[0])
	sim.push_command({"t": "train", "player": local, "building": centro.id, "type": u_cola})
	# La orden entra en el próximo tick: esperar hasta un segundo (con carga, los cuadros no son ticks).
	for i in 60:
		await _frames(1)
		if not centro.queue.is_empty():
			break
	var items: Array = hud.cola_global.items()
	check.call("la cola global muestra lo que se produce (%d)" % items.size(), items.size() >= 1)
	ctrl.select_ids([] as Array[int])
	cam.look_at_point(Vector3(base.x + 30, 0, base.y + 30))
	await _frames(3)
	if not hud.cola_global._hits.is_empty():
		await _click(hud.cola_global.global_position + (hud.cola_global._hits[0][0] as Rect2).get_center())
	check.call("clic en la cola global selecciona el edificio", ctrl.selection.size() == 1 and sim.by_id[ctrl.selection[0]].is_building())
	# Bengala sin aliados: no se manda nada.
	var n_cmd := sim.recording.size()
	var fl := _screen(base.x + 6.0, base.y + 6.0)
	Input.parse_input_event(_alt(true))
	await _click(fl)
	Input.parse_input_event(_alt(false))
	await _frames(2)
	check.call("Alt + clic sin aliados no tira bengala", sim.recording.size() == n_cmd)
	ctrl.select_ids(vill)
	await _frames(2)


# --- veterano ---
## Pedidos de interfaz del veterano en la tercera ronda (proceso/24, 4k): costo real del hito,
## aura al colocarlo, ficha del hito en obra, ocho marcadores y barras al pelear.
## --- depósitos de comida --- (proceso/24, 4m) tres aldeanos cazan lejos del centro: el aviso
## nombra el almacén del pueblo («levantá un Tapyi junto a la caza»); con uno en obra junto a la
## caza, se calla.
## --- pelea --- (4q) Un ataque perdido lejos de casa: 6 guerreros caen ante honderos mientras le
## pegan a un edificio y 5 ante el centro rival con guarnición. Los sucesos se le pasan al aviso
## como los da la simulación; después de la calma, el resumen dice cuántos, qué los mató y qué llevar.
func _autotest_pelea(check: Callable, cs, said: Callable) -> void:
	var rival := 1 if local == 0 else 0
	var rb: Vector2i = sim.bases[rival]
	var shooter := sim.spawn_unit("hondero", rival, rb.x * 1000 - 9000, rb.y * 1000)
	var rcen: SimEntity = null
	for e in sim.actives:
		if e.alive and e.owner == rival and e.capital:
			rcen = e
	var rbuild: SimEntity = null
	for e in sim.actives:
		if e.alive and e.owner == rival and e.is_building() and not e.capital:
			rbuild = e
	hud.avisos.lista.clear()
	cs._said.erase("pelea")
	cs._deaths.clear()
	var evs: Array = []
	for i in 11:
		var g := sim.spawn_unit("guerrero", local, rb.x * 1000 - 8000 + i * 300, rb.y * 1000 + 2000)
		var by: SimEntity = shooter if i < 6 else rcen
		if i >= 6 and rcen != null and rcen.garrison.is_empty():
			rcen.garrison.append(-1) # solo para la prueba: cuenta como «con guarnición»
		if i < 6 and rbuild != null:
			g.order = SimEntity.Order.ATTACK
			g.target = rbuild.id
		evs.append({"t": "hit", "a": by.id, "b": g.id, "ranged": true, "dmg": 10})
		cs.on_events(evs)
		evs.clear()
		cs.on_events([{"t": "died", "id": g.id, "owner": local, "type": "guerrero", "cat": SimEntity.Cat.UNIT, "by": rival, "x": g.x, "y": g.y}])
		sim._kill(g)
	if rcen != null:
		rcen.garrison.erase(-1)
	var calma := int(cs.cfg.get("pelea", {}).get("calma_s", 12))
	for d in cs._deaths:
		d[0] = int(d[0]) - calma - 1
	cs._fight()
	var txt := ""
	for a in hud.avisos.lista:
		if String(a["texto"]).begins_with("Perdiste"):
			txt = a["texto"]
	print("aviso de la pelea: ", txt.replace("\n", " | "))
	check.call("aviso de la pelea perdida: «Perdiste 11 soldados…»", said.call("Perdiste 11 soldados"))
	check.call("el aviso de la pelea nombra a los honderos y al centro con guarnición", txt.contains("(6)") and txt.contains("con guarnición (5)"))
	# --- ronda 6 --- título y tres renglones cortos; A y clic va primero a los soldados (5d)
	var rr: Array[String] = hud.avisos.renglones_de(txt.substr(txt.find("\n") + 1))
	check.call("el resumen de la pelea va en un título y tres renglones (%d)" % rr.size(), rr.size() == 3 and rr[0].begins_with("Te frenaron") and rr[1].begins_with("Llevá:"))
	var asedio_n: String = hud.consejos._siege_name()
	if asedio_n != "":
		check.call("el aviso de la pelea dice qué llevar: asedio y la tropa que les gana", rr.size() == 3 and rr[1].contains(asedio_n) and rr[1].contains(" y "))
	else: # Palmares: sin asedio, no se lo pide; sí la tropa que les gana
		check.call("sin asedio en el pueblo, el aviso de la pelea pide solo la tropa que les gana (%s)" % (rr[1] if rr.size() > 1 else ""), rr.size() == 3 and not rr[1].contains("asedio") and rr[1].length() > "Llevá: ".length())
	var am := "%s y clic" % Teclas.texto("grilla_4")
	check.call("el aviso enseña que %s va primero a los soldados (no «lo primero que ven»)" % am, txt.contains(am + " van primero a los soldados") and not txt.contains("primero que ve"))
	var largo := 0
	for line in rr:
		largo = maxi(largo, line.length())
	check.call("renglones cortos (el más largo, %d letras)" % largo, largo <= 90)
	await _frames(2)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_pelea.png")
	sim._kill(shooter)
	hud.avisos.lista.clear()
	# --- atajos --- (4q) la hoja de atajos de una pantalla, con la tecla de Opciones → Teclas.
	_key_tap(Teclas.tecla("atajos"))
	await _frames(3)
	check.call("%s abre la hoja de atajos" % Teclas.texto("atajos"), hud.atajos_hoja.is_open())
	# --- ronda 6 --- la hoja enseña la elección de blancos y Alt
	var hoja := str(hud.atajos_hoja.secciones())
	check.call("la hoja dice que el ataque en movimiento va primero a los soldados y que Alt muestra qué es cada cosa", hoja.contains("primero a los soldados") and not hoja.contains("primero que ven") and hoja.contains("Mantener Alt") and hoja.contains("cada tropa"))
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_atajos.png")
	_key_tap(KEY_ESCAPE)
	await _frames(2)
	check.call("Esc cierra la hoja de atajos", not hud.atajos_hoja.is_open() and not hud._menu.visible)


func _autotest_lejos(check: Callable, cs, said: Callable, capital: SimEntity, vill_ids: Array[int]) -> void:
	var c: Dictionary = cs.cfg.get("lejos", {})
	var dist := int(c.get("casillas", 12)) + 10
	var dir := 1 if capital.tx < sim.map.n / 2 else -1
	var spot := sim.map.nearest_free(capital.tx + dir * dist, capital.ty, 8)
	var meat: Array[SimEntity] = []
	var hunters: Array[SimEntity] = []
	for id in vill_ids:
		var v: SimEntity = sim.by_id.get(id)
		if v != null and v.alive and hunters.size() < int(c.get("aldeanos_min", 3)):
			var m := sim.spawn_resource("carne", spot.x + hunters.size(), spot.y)
			meat.append(m)
			sim._order_gather(v, m)
			hunters.append(v)
	hud.avisos.lista.clear()
	cs._said.erase("lejos_alimento")
	cs._since.erase("lejos_alimento")
	cs.check(0)
	cs.check(int(c.get("durante_s", 30)) + 1)
	var dd := sim.dp(local)
	var store: String = hud.CONSEJOS.best_store(dd, "alimento", int(sim.players[local]["age"]))
	var name: String = dd.edificios[store]["nombre"] if store != "" else "elefante del rey"
	check.call("aviso de viaje largo con la caza a %d casillas: nombra «%s»" % [dist, name], said.call("junto a la caza") and said.call(name))
	await _frames(2)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_lejos.png")
	# Con el almacén en obra junto a la caza, no vuelve a avisar.
	var obra: SimEntity = null
	if store != "":
		var at := sim.map.nearest_free(spot.x, spot.y - 3, 6)
		obra = sim.spawn_building(store, local, at.x, at.y, false)
		hud.avisos.lista.clear()
		cs._said.erase("lejos_alimento")
		cs._since.erase("lejos_alimento")
		cs.check(0)
		cs.check(int(c.get("durante_s", 30)) + 1)
		check.call("con %s en obra junto a la caza, el aviso se calla" % name, not said.call("junto a la caza"))
	for m in meat:
		sim._kill(m)
	if obra != null:
		sim._kill(obra)
	var ids: Array[int] = []
	for v in hunters:
		ids.append(v.id)
	sim.push_command({"t": "stop", "player": local, "ids": ids})
	hud.avisos.lista.clear()
	await _frames(3)
# --- fin depósitos de comida ---


func _autotest_veterano(check: Callable) -> void:
	speed = 1.0
	var base := sim.bases[local]
	var dd := sim.dp(local)
	var hito: String = dd.hitos[0][0]
	var age := int(sim.players[local]["age"])
	# 1. Costo del hito: sin recursos, la casilla nombra cada recurso que falta, sin "+".
	var saved: Dictionary = (sim.players[local]["res"] as Dictionary).duplicate()
	for k in sim.players[local]["res"]:
		sim.players[local]["res"][k] = 0
	var cost := dd.cost_of(hito, age)
	var items := EstadoCasilla.faltan_textos(EstadoCasilla.faltante(cost, sim.players[local]["res"]))
	var sin_mas := items.all(func(it: Array) -> bool: return not String(it[1]).contains("+"))
	check.call("la casilla del hito muestra cada recurso que falta (%d de %d, %s)" % [items.size(), cost.size(), str(items)], items.size() == cost.size() and sin_mas)
	var one := EstadoCasilla.faltan_textos({"madera": 40})
	check.call("si falta uno solo, «−40»", one.size() == 1 and one[0][1] == "−40")
	var tip = hud._tip
	tip.set("cmd", {"name": "hito", "cost": cost, "desc": "", "locked": ""})
	var ft: String = tip.call("_falta_texto")
	var todos := true
	for k in cost:
		todos = todos and ft.contains(str(cost[k]))
	check.call("la ayuda dice cuánto falta de cada uno (%s)" % ft, todos)
	ctrl.select_ids(_vill_ids())
	await _frames(3)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_costo_hito.png")
	for k in saved:
		sim.players[local]["res"][k] = saved[k]
	# 2. Al colocar el hito: aura en el suelo y qué queda adentro.
	for k in cost:
		sim.players[local]["res"][k] = int(sim.players[local]["res"].get(k, 0)) + int(cost[k])
	ctrl.open_submenu(Grilla.RAIZ)
	ctrl.run_command({"kind": "build", "id": hito, "cost": cost, "locked": ""})
	cam.look_at_point(Vector3(base.x + 8, 0, base.y + 8))
	await _frames(2)
	_mouse(_screen(base.x + 10, base.y + 10), 0, false)
	await _frames(4)
	var tile: Vector2i = ctrl._ghost.get_meta("tile", Vector2i(-1, -1))
	var lines := preload("res://src/game/ui/mundo_colocacion.gd").detalles(sim, local, hito, tile.x, tile.y)
	var aura_line := ""
	for l in lines:
		if String(l[0]).begins_with("Aura") or String(l[0]).begins_with("En el aura"):
			aura_line += String(l[0]) + " / "
	check.call("al colocar el hito se ve el aura (%s)" % aura_line, ctrl.mode == "place" and aura_line.contains("casillas"))
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_aura_hito.png")
	ctrl.cancel_mode()
	for k in saved:
		sim.players[local]["res"][k] = saved[k]
	# 3. Ficha del hito en obra: lo que falta con los constructores y el rendimiento decreciente.
	var spot := Vector2i(-1, -1)
	for r in 8:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if spot.x < 0 and sim.can_place(hito, base.x + 12 + dx, base.y + 2 + dy, local):
					spot = Vector2i(base.x + 12 + dx, base.y + 2 + dy)
	var h := sim.spawn_building(hito, local, spot.x, spot.y, false)
	h.build_time = dd.build_time_of(hito, age)
	h.progress = h.build_time / 4
	h.workers_prev = 4
	h.workers_now = 4
	# Con 4: tiempo × 3/(4+2) (P-006); la obra colectiva guaraní suma además +pct por constructor
	# extra sobre esa regla común (proceso/111; la prueba seguía con la cuenta de antes: proceso/117).
	var per_tick := sim.tick_ms * 6 / 3
	if dd.has_mod("obra_colectiva"):
		per_tick = per_tick * (100 + int(dd.mod("obra_colectiva")["pct_por_constructor"]) * 3) / 100
	var want_ms := (h.build_time - h.progress) * sim.tick_ms / per_tick
	var txt := Hud.obra_restante(sim, h)
	var want_txt := "%d:%02d" % [want_ms / 60000, (want_ms / 1000) % 60]
	check.call("la ficha del hito en obra dice cuánto falta con 4 (%s; esperado %s)" % [txt, want_txt], txt.begins_with("Faltan") and txt.contains(want_txt))
	h.workers_prev = 0
	h.workers_now = 0
	check.call("sin constructores, «Parada» (%s)" % Hud.obra_restante(sim, h), Hud.obra_restante(sim, h).begins_with("Parada"))
	h.workers_prev = 4
	h.workers_now = 4
	ctrl.select_ids([h.id] as Array[int])
	cam.look_at_point(Vector3(spot.x + 1, 0, spot.y + 4))
	await _frames(4)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_hito_obra.png")
	sim.remove_quietly(h)
	await _frames(2)
	# 5. Ocho marcadores: Ctrl + Alt + n guarda, Alt + n vuelve; Ctrl + n sigue siendo el grupo.
	var groups_before: Dictionary = ctrl.groups.duplicate()
	for n in [1, 8]:
		cam.look_at_point(Vector3(base.x + n, 0, base.y + 2))
		await _frames(2)
		_key_mod(KEY_0 + n, true, false, true)
		await _frames(2)
	cam.look_at_point(Vector3(base.x + 30, 0, base.y + 30))
	await _frames(2)
	_key_mod(KEY_8, false, false, true)
	await _frames(2)
	check.call("Ctrl + Alt + 8 guarda y Alt + 8 vuelve (%.0f, %.0f)" % [cam.focus.x, cam.focus.z], Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(base.x + 8, base.y + 2)) < 1.5)
	check.call("Ctrl + Alt + número no pisa los grupos de control", ctrl.groups.keys() == groups_before.keys())
	_key_tap(Teclas.tecla("marcador_1"))
	await _frames(2)
	check.call("%s es atajo del marcador 1 (%.0f, %.0f)" % [Teclas.texto("marcador_1"), cam.focus.x, cam.focus.z], Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(base.x + 1, base.y + 2)) < 1.5)
	# 6. Barras al pelear sin la opción: una unidad que acaba de recibir un golpe.
	var u: SimEntity = null
	for e in sim.actives:
		if e.owner == local and e.is_unit() and e.hp == e.hp_max:
			u = e
			break
	if u != null:
		var was := u.last_combat
		check.call("sin pelear, no hay barra por combate", not Overlay.en_combate(sim, u) or was > sim.tick - Overlay.combat_ticks(sim))
		u.last_combat = sim.tick
		# --- veterano ronda 5 --- sana y peleando: sin barra por defecto (tapaban a las figuras);
		# con la opción «Barras de las tropas sanas al pelear», sí.
		var antes := Opciones.barras_pelea
		Opciones.barras_pelea = false
		check.call("al pelear sana y sin opciones, sin barra (como AoE4)", Overlay.en_combate(sim, u) and not Overlay.barra_visible(sim, u, false, false, false))
		Opciones.barras_pelea = true
		check.call("con «barras de las tropas sanas al pelear», se ve", Overlay.barra_visible(sim, u, false, false, false))
		Opciones.barras_pelea = antes
		u.hp -= 1
		check.call("dañada se ve sin opciones", Overlay.barra_visible(sim, u, false, false, false))
		u.hp += 1
		# --- fin veterano ronda 5 ---
		u.last_combat = was


# --- veterano ronda 4 ---
func _key_shift(code: int) -> void:
	# Mayús de verdad (Input.is_key_pressed), no solo la marca del evento: así lo lee la grilla.
	var sh := InputEventKey.new()
	sh.physical_keycode = KEY_SHIFT
	sh.keycode = KEY_SHIFT
	sh.pressed = true
	Input.parse_input_event(sh)
	_key_mod(code, false, true)
	sh = sh.duplicate()
	sh.pressed = false
	Input.parse_input_event(sh)


func _click_mod(pos: Vector2, shift_on: bool, ctrl_on: bool) -> void:
	_mouse(pos, 0, false)
	await _frames(2)
	var wp := get_viewport().get_final_transform() * pos
	for pressed in [true, false]:
		var mb := InputEventMouseButton.new()
		mb.position = wp
		mb.global_position = wp
		mb.button_index = MOUSE_BUTTON_LEFT
		mb.pressed = pressed
		mb.shift_pressed = shift_on
		mb.ctrl_pressed = ctrl_on
		Input.parse_input_event(mb)
	await _frames(3)


func _lugar_libre(type: String, cerca: Vector2i) -> Vector2i:
	for r in 12:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if sim.can_place(type, cerca.x + dx, cerca.y + dy, local):
					return Vector2i(cerca.x + dx, cerca.y + dy)
	return Vector2i(-1, -1)


## Cuarta ronda del veterano: producir con varios edificios, H por los centros, M y «,» que
## centran, grupos exclusivos y grupo 0, una tecla reasignada y el panel de varias unidades.
func _autotest_veterano4(check: Callable) -> void:
	speed = 1.0
	var base := sim.bases[local]
	var dd := sim.dp(local)
	var saved: Dictionary = (sim.players[local]["res"] as Dictionary).duplicate()
	for k in sim.players[local]["res"]:
		sim.players[local]["res"][k] = 5000
	sim.players[local]["pob_extra"] = 40
	# 1. Producción con dos cuarteles: Q encola UNA unidad; Mayús + Q, cinco en total, repartidas.
	var tipo := "cuartel" if dd.edificios.has("cuartel") else ""
	var nuevos: Array[SimEntity] = []
	if tipo != "":
		for i in 2:
			var at := _lugar_libre(tipo, Vector2i(base.x - 10 + i * 5, base.y + 10))
			if at.x >= 0:
				nuevos.append(sim.spawn_building(tipo, local, at.x, at.y, true))
	await _frames(2)
	if nuevos.size() == 2:
		var ids: Array[int] = [nuevos[0].id, nuevos[1].id]
		ctrl.select_ids(ids)
		await _frames(2)
		var slot := -1
		for c in ctrl.commands():
			if c["kind"] == "train" and c["locked"] == "":
				slot = c["slot"]
				break
		var cola := func() -> Array:
			return [nuevos[0].queue.size(), nuevos[1].queue.size()]
		_key_tap(Teclas.tecla("grilla_%d" % slot))
		for i in 60:
			await _frames(1)
			if nuevos[0].queue.size() + nuevos[1].queue.size() > 0:
				break
		await _frames(2)
		var c1: Array = cola.call()
		check.call("dos cuarteles elegidos: una pulsación entrena UNA unidad (%s)" % str(c1), c1[0] + c1[1] == 1)
		_key_shift(Teclas.tecla("grilla_%d" % slot))
		for i in 60:
			await _frames(1)
			if nuevos[0].queue.size() + nuevos[1].queue.size() > 1:
				break
		await _frames(3)
		var c2: Array = cola.call()
		check.call("Mayús: cinco en total, en el de cola más corta (%s)" % str(c2), c2[0] + c2[1] == 6 and absi(c2[0] - c2[1]) <= 1)
		# 4. Panel de varias unidades: un retrato por unidad; Mayús + clic saca, Ctrl + clic deja el tipo.
	else:
		check.call("hay lugar para dos cuarteles de prueba", false)
	var mil: Array[int] = []
	for e in sim.actives:
		if e.owner == local and e.is_military() and e.inside < 0:
			mil.append(e.id)
	cam.look_at_point(Vector3(base.x + 2, 0, base.y + 2))
	ctrl.select_ids(mil)
	await _frames(3)
	var hits: Array = hud._sel._hits
	check.call("panel de varias: un retrato con su vida por unidad (%d de %d)" % [hits.size(), mil.size()], mil.size() >= 2 and hits.size() == mil.size())
	if not mil.is_empty():
		var u0: SimEntity = sim.by_id[mil[0]]
		u0.hp = maxi(1, u0.hp_max / 4)
		ctrl.center_on_selection()
		_mouse(Vector2(960, 300), 0, false)
		await _frames(4)
		get_viewport().get_texture().get_image().save_png("screenshots/autotest_varias.png")
		u0.hp = u0.hp_max
	if hits.size() >= 2:
		var antes := ctrl.selection.size()
		await _click_mod(hud._sel.global_position + (hits[0][0] as Rect2).get_center(), true, false)
		check.call("Mayús + clic en un retrato saca esa unidad (%d → %d)" % [antes, ctrl.selection.size()], ctrl.selection.size() == antes - 1)
		var r1: Rect2 = hud._sel._hits[0][0]
		var t1: String = sim.by_id[ctrl.selection[0]].type
		await _click_mod(hud._sel.global_position + r1.get_center(), false, true)
		var solo := ctrl.selected_entities().all(func(e: SimEntity) -> bool: return e.type == t1)
		check.call("Ctrl + clic deja solo ese tipo (%s, %d)" % [t1, ctrl.selection.size()], solo and ctrl.selection.size() >= 1)
	# 5. M y «,» llevan la cámara a lo elegido.
	cam.look_at_point(Vector3(base.x + 40, 0, base.y + 40))
	await _frames(2)
	_key_tap(Teclas.tecla("ejercito"))
	await _frames(3)
	var cerca := func() -> bool:
		for e in ctrl.selected_entities():
			if Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(e.x / 1000.0, e.y / 1000.0)) < 2.0:
				return true
		return false
	check.call("M elige el ejército y centra la cámara en él", ctrl.selection.size() == mil.size() and cerca.call())
	cam.look_at_point(Vector3(base.x + 40, 0, base.y + 40))
	await _frames(2)
	sim.push_command({"t": "stop", "player": local, "ids": mil})
	await get_tree().create_timer(0.3).timeout
	_key_tap(Teclas.tecla("ocioso_militar"))
	await _frames(3)
	check.call("«,» elige un militar ocioso y centra la cámara", ctrl.selection.size() == 1 and cerca.call())
	# 6. Grupos exclusivos y grupo 0.
	if mil.size() >= 3:
		Teclas.grupos_exclusivos = true
		ctrl.select_ids(mil.slice(0, 3))
		_key_mod(Teclas.tecla("grupo_2"), true)
		await _frames(2)
		ctrl.select_ids([mil[0]] as Array[int])
		_key_mod(Teclas.tecla("grupo_3"), true)
		await _frames(2)
		check.call("grupos exclusivos: asignar al 3 saca del 2 (%d en el 2)" % (ctrl.groups[2] as Array).size(), not (ctrl.groups[2] as Array).has(mil[0]) and (ctrl.groups[2] as Array).size() == 2)
		Teclas.grupos_exclusivos = false
		ctrl.select_ids([mil[1]] as Array[int])
		_key_mod(Teclas.tecla("grupo_3"), false, true)
		await _frames(2)
		check.call("sin la opción, una unidad queda en dos grupos", (ctrl.groups[2] as Array).has(mil[1]) and (ctrl.groups[3] as Array).has(mil[1]))
		ctrl.select_ids(mil.slice(0, 2))
		_key_mod(KEY_0, true)
		await _frames(2)
		ctrl.select_ids([] as Array[int])
		_key_tap(KEY_0)
		await _frames(2)
		check.call("grupo 0: Ctrl + 0 asigna y 0 lo elige (%d)" % ctrl.selection.size(), ctrl.groups.has(0) and ctrl.selection.size() == 2)
		check.call("la fila de grupos muestra el 0", hud.grupos.grupos().any(func(g: Array) -> bool: return g[0] == 0) if hud.get("grupos") != null else true)
	# 3. H recorre los centros; dos toques o Mayús + H centran la cámara.
	# El centro de cada pueblo: el lof mapuche, el centro común en los demás.
	var tipo_centro: String = dd.civ.get("inicio_edificio", "centro")
	var c2_at := _lugar_libre(tipo_centro, Vector2i(base.x + 22, base.y - 14)) if dd.edificios.has(tipo_centro) else Vector2i(-1, -1)
	var otro: SimEntity = sim.spawn_building(tipo_centro, local, c2_at.x, c2_at.y, true) if c2_at.x >= 0 else null
	await _frames(2)
	ctrl.select_ids([] as Array[int])
	cam.look_at_point(Vector3(base.x + 40, 0, base.y + 40))
	await _frames(2)
	var foco := cam.focus
	_key_tap(Teclas.tecla("centro"))
	await _frames(3)
	var s1 := ctrl.selected_entities()
	check.call("H elige la capital sin mover la cámara", s1.size() == 1 and s1[0].capital and cam.focus.distance_to(foco) < 0.5)
	await get_tree().create_timer(0.5).timeout
	_key_tap(Teclas.tecla("centro"))
	await _frames(3)
	var s2 := ctrl.selected_entities()
	check.call("otra H lleva al centro siguiente", otro != null and s2.size() == 1 and s2[0].id == otro.id)
	_key_tap(Teclas.tecla("centro"))
	await _frames(3)
	var s3 := ctrl.selected_entities()
	check.call("H dos veces seguidas centra la cámara en ese centro", otro != null and s3.size() == 1 and s3[0].id == otro.id and Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(otro.x / 1000.0, otro.y / 1000.0)) < 2.5)
	await get_tree().create_timer(0.5).timeout
	cam.look_at_point(Vector3(base.x + 40, 0, base.y + 40))
	await _frames(2)
	_key_shift(Teclas.tecla("centro"))
	await _frames(3)
	var s4 := ctrl.selected_entities()
	check.call("Mayús + H: vuelve a la capital y centra", s4.size() == 1 and s4[0].capital and Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(s4[0].x / 1000.0, s4[0].y / 1000.0)) < 2.5)
	# 8. El panel explica el círculo del centro.
	_mouse(Vector2(960, 300), 0, false)
	await _frames(3)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_circulo_centro.png")
	if otro != null:
		sim.remove_quietly(otro)
	# 1b. Reasignar una tecla: J pasa a recorrer los centros y H queda libre.
	await get_tree().create_timer(0.5).timeout
	# Por el diálogo de verdad: Opciones → Teclas, clic en la tecla del centro y J.
	hud._options.visible = true
	await _frames(2)
	(hud._options.find_child("BotonTeclas", true, false) as Button).pressed.emit()
	await _frames(2)
	var bc := hud._options.find_child("centro", true, false) as Button
	bc.grab_focus()
	bc.pressed.emit()
	await _frames(2)
	var espera := bc.text
	_key_tap(KEY_J)
	await _frames(3)
	check.call("Opciones → Teclas: clic en H, apretar J (%s → %s)" % [espera, bc.text], espera.begins_with("Apretá") and bc.text == "J" and Teclas.tecla("centro") == KEY_J)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_teclas.png")
	hud._options.visible = false
	await _frames(2)
	ctrl.select_ids([] as Array[int])
	_key_tap(KEY_H)
	await _frames(3)
	var libre := ctrl.selection.is_empty()
	_key_tap(KEY_J)
	await _frames(3)
	var sj := ctrl.selected_entities()
	check.call("tecla reasignada: J elige el centro y H ya no", libre and sj.size() == 1 and sj[0].capital)
	check.call("la ayuda de la grilla muestra la tecla asignada", Controller.etiqueta(0) == "Q")
	Teclas.de_fabrica()
	for b in nuevos:
		sim.remove_quietly(b)
	for k in saved:
		sim.players[local]["res"][k] = saved[k]
	ctrl.select_ids(_vill_ids())
	await _frames(2)
# --- fin veterano ronda 4 ---


# --- veterano ronda 5 ---
## Atajos globales (campana, todos los aldeanos, toda la producción militar) y los ocho
## marcadores en Opciones → Teclas, con teclas de verdad (proceso/24, 4r).
func _autotest_veterano5(check: Callable) -> void:
	speed = 1.0
	var base := sim.bases[local]
	var dd := sim.dp(local)
	Teclas.de_fabrica()
	# 1. Todos los aldeanos, con algo elegido antes (un edificio).
	var capital: SimEntity = null
	for e in sim.actives:
		if e.owner == local and e.capital:
			capital = e
	if capital != null:
		ctrl.select_ids([capital.id] as Array[int])
	await _frames(2)
	_key_tap(Teclas.tecla("todos_aldeanos"))
	await _frames(3)
	var vs := _vill_ids()
	var sel := ctrl.selected_entities()
	check.call("%s elige todos los aldeanos (%d de %d)" % [Teclas.texto("todos_aldeanos"), sel.size(), vs.size()], not vs.is_empty() and sel.size() == vs.size() and sel.all(func(e: SimEntity) -> bool: return e.fn == "civil"))
	# 2. Todos los edificios de producción militar: dos cuarteles nuevos y los que hubiera.
	var nuevos: Array[SimEntity] = []
	for t in ["cuartel", "campo_tiro"]:
		if dd.edificios.has(t):
			var at := _lugar_libre(t, Vector2i(base.x - 12 + nuevos.size() * 5, base.y - 12))
			if at.x >= 0:
				nuevos.append(sim.spawn_building(t, local, at.x, at.y, true))
	await _frames(2)
	ctrl.select_ids(vs)
	_key_tap(Teclas.tecla("produccion_todos"))
	await _frames(3)
	var sp := ctrl.selected_entities()
	var esperados: int = ctrl.atajos.produccion_militar().size()
	check.call("%s elige toda la producción militar y no el centro (%d)" % [Teclas.texto("produccion_todos"), sp.size()], nuevos.size() >= 1 and sp.size() == esperados and sp.size() >= nuevos.size() and sp.all(func(e: SimEntity) -> bool: return e.is_building() and not e.capital and not (e.def.get("produce", []) as Array).has("aldeano")))
	# 3. La campana sin elegir el centro: suena y, otra vez, toque de calma.
	ctrl.select_ids([] as Array[int])
	await _frames(2)
	_key_tap(Teclas.tecla("campana"))
	await get_tree().create_timer(0.5).timeout
	var sono: bool = bool(sim.players[local].get("alarm", false))
	_key_tap(Teclas.tecla("campana"))
	await get_tree().create_timer(0.5).timeout
	check.call("%s toca la campana sin elegir el centro, y otra vez la calma" % Teclas.texto("campana"), sono and not bool(sim.players[local].get("alarm", false)))
	# 4. Opciones → Teclas: los ocho marcadores y los atajos globales, en el diálogo de verdad.
	hud._options.visible = true
	await _frames(2)
	(hud._options.find_child("BotonTeclas", true, false) as Button).pressed.emit()
	await _frames(3)
	var hay := 0
	for n in range(1, 9):
		if hud._options.find_child("marcador_%d" % n, true, false) != null:
			hay += 1
	var bcam := hud._options.find_child("campana", true, false) as Button
	check.call("Opciones → Teclas muestra los 8 marcadores (%d) y la campana en %s" % [hay, bcam.text if bcam != null else "?"], hay == 8 and bcam != null and bcam.text == "B")
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_teclas_ronda5.png")
	(hud._options.find_child("BotonTeclas", true, false) as Button).pressed.emit()
	hud._options.visible = false
	await _frames(2)
	for b in nuevos:
		sim.remove_quietly(b)
	ctrl.select_ids(_vill_ids())
	await _frames(2)
# --- fin veterano ronda 5 ---


func _vill_ids() -> Array[int]:
	var ids: Array[int] = []
	for e in sim.actives:
		if e.owner == local and e.fn == "civil" and e.inside < 0:
			ids.append(e.id)
	return ids
# --- fin veterano ---


# --- ronda 6 ---
## Espera a que `cond` se cumpla, hasta `max_frames` cuadros: con la máquina cargada, contar
## cuadros fijos no alcanza (el chequeo de la cuenta de sitios fallaba de a ratos).
func _esperar(cond: Callable, max_frames: int = 120) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await get_tree().process_frame
	return cond.call()


## Interfaz de la sexta ronda (proceso/24-tras-la-segunda-ronda/6a-interfaz-ronda-6.md):
##   - Z X C V con aldeanos y tropas elegidos: manda la grilla del tipo más numeroso (empate: la
##     militar) y Tab cambia; lo dibujado es lo que hacen la tecla y el clic (Controller.cmd_at);
##   - Alt muestra la función de cada unidad sobre su cabeza;
##   - la casilla del hito dice «Hito» y «Edad II».
func _autotest_ronda6(check: Callable) -> void:
	speed = 1.0
	Teclas.de_fabrica()
	var base := sim.bases[local]
	cam.look_at_point(Vector3(base.x + 2, 0, base.y + 2))
	var vs := _vill_ids()
	var tropa: Array[SimEntity] = []
	var tipos := ["guerrero", "hondero", "lancero"]
	for i in vs.size() + 2:
		tropa.append(sim.spawn_unit(tipos[i % tipos.size()], local, (base.x + 4) * 1000 + (i % 6) * 700, (base.y + 6) * 1000 + (i / 6) * 700))
	await _frames(3)
	var t_ids: Array[int] = []
	for e in tropa:
		t_ids.append(e.id)
	var mixta: Array[int] = vs.duplicate()
	mixta.append_array(t_ids)
	ctrl.select_ids(mixta)
	await _frames(4)
	var z := Controller.cmd_at(ctrl.commands(), 8)
	check.call("con %d aldeanos y %d tropas, manda la grilla militar: Z es una formación (%s)" % [vs.size(), tropa.size(), z.get("id", "?")], not ctrl.grilla_aldeano() and z.get("kind", "") == "form")
	check.call("la grilla dibuja en Z lo mismo que ejecuta la tecla", (hud._card.dibujadas.get(8, {}) as Dictionary).get("id", "") == z.get("id", "-"))
	ctrl.formacion = "columna" if z.get("form", "") != "columna" else "linea"
	_key_tap(Teclas.tecla("grilla_8"))
	await _frames(3)
	check.call("Z con selección mixta pone la formación dibujada (%s)" % ctrl.formacion, ctrl.formacion == z.get("form", "?") and ctrl.mode == "")
	_key_tap(Teclas.tecla("produccion"))
	await _frames(4)
	var z2 := Controller.cmd_at(ctrl.commands(), 8)
	check.call("%s cambia a la grilla del aldeano: Z es el hito (%s)" % [Teclas.texto("produccion"), z2.get("id", "?")], ctrl.grilla_aldeano() and z2.get("kind", "") == "build" and sim.dp(local).is_hito(str(z2.get("id", ""))))
	check.call("…y la grilla dibuja ese hito en Z", (hud._card.dibujadas.get(8, {}) as Dictionary).get("id", "") == z2.get("id", "-"))
	check.call("la casilla del hito lleva «Hito» y la edad en dos renglones", z2.get("common_dos", []) == ["Hito", "Edad %s" % Sim._roman(int(sim.players[local]["age"]) + 1)])
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_mixta_tab.png")
	var form_antes := ctrl.formacion
	var res_antes: Dictionary = (sim.players[local]["res"] as Dictionary).duplicate()
	for k in z2.get("cost", {}):
		sim.players[local]["res"][k] = int(sim.players[local]["res"].get(k, 0)) + int(z2["cost"][k])
	_key_tap(Teclas.tecla("grilla_8"))
	await _frames(3)
	check.call("Z en la grilla del aldeano coloca el hito y no toca la formación", ctrl.formacion == form_antes and (ctrl.mode == "place" and ctrl.place_type == z2.get("id", "") or z2.get("locked", "") != ""))
	ctrl.cancel_mode()
	sim.players[local]["res"] = res_antes
	_key_tap(Teclas.tecla("produccion"))
	await _frames(3)
	check.call("%s otra vez vuelve a la grilla militar" % Teclas.texto("produccion"), not ctrl.grilla_aldeano())
	# Mayoría de aldeanos: manda la del aldeano; una selección nueva vuelve al principal.
	var pocos: Array[int] = vs.duplicate()
	pocos.append(t_ids[0])
	ctrl.select_ids(pocos)
	await _frames(3)
	check.call("con más aldeanos que tropas, manda la grilla del aldeano", vs.size() < 2 or ctrl.grilla_aldeano())
	# Alt: la función de cada unidad sobre su cabeza (y el ícono de los edificios).
	ctrl.select_ids(t_ids)
	cam.look_at_point(Vector3(base.x + 5, 0, base.y + 6))
	await _frames(3)
	Input.parse_input_event(_alt(true))
	var alt_ok: bool = await _esperar(func() -> bool: return hud._mundo.funciones_dibujadas >= tropa.size(), 30)
	check.call("Alt muestra la función sobre cada unidad (%d íconos, %d tropas)" % [hud._mundo.funciones_dibujadas, tropa.size()], alt_ok)
	await _frames(2)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_alt_unidades.png")
	Input.parse_input_event(_alt(false))
	await _frames(3)
	check.call("sin Alt, no hay íconos de función", hud._mundo.funciones_dibujadas == 0)
	for e in tropa:
		sim.remove_quietly(e)
	ctrl.select_ids(_vill_ids())
	cam.look_at_point(Vector3(base.x + 2, 0, base.y + 2))
	await _frames(3)


## La primera victoria contra la IA (jugador nuevo, ronda 6): festejo, «Jugar contra Normal» con
## la misma civ y el mismo mapa, y la victoria anotada en las opciones (en memoria: el autotest no
## escribe user://opciones.cfg). Termina la partida: va al final.
func _autotest_primera_victoria(check: Callable, fin) -> void:
	var meta_antes: Dictionary = _replay_meta.duplicate(true)
	for k in _replay_meta.get("ia_cfg", {}):
		_replay_meta["ia_cfg"][k]["dificultad"] = "facil"
	var vic_antes: Dictionary = Opciones.victorias.duplicate()
	Opciones.victorias = {}
	sim.win(local, "rendicion")
	hud.paneles.show_end(local)
	await _frames(4)
	check.call("la primera victoria contra la IA se festeja (%s)" % fin.festejo, fin.visible and fin.festejo.begins_with("¡Ganaste tu primera partida"))
	check.call("la victoria contra la Fácil queda anotada (%s)" % str(Opciones.victorias), int(Opciones.victorias.get("facil", 0)) == 1)
	var btn := fin.find_child("Revancha", true, false) as Button
	check.call("botón «Jugar contra Normal» (%s)" % (btn.text if btn != null else "no está"), btn != null and btn.text == "Jugar contra Normal")
	var ra: Dictionary = args_revancha(fin.siguiente)
	check.call("«Jugar contra Normal» arma la misma partida: civ, semilla y terreno", ra.get("dificultad", "") == "normal" and ra.get("civ", "") == sim.players[local]["civ"] and ra.get("seed", "") == str(_seed) and ra.get("terreno", "") == _args.get("terreno", "") and ra.get("bioma", "") == _args.get("bioma", "") and not ra.has("autotest"))
	await _frames(6)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_primera_victoria.png")
	fin._anotada = false
	fin.open(local)
	await _frames(2)
	check.call("la segunda victoria contra la Fácil no repite el festejo y sigue invitando", fin.festejo == "" and fin.siguiente == "normal" and int(Opciones.victorias.get("facil", 0)) == 2)
	fin.visible = false
	Opciones.victorias = vic_antes
	_replay_meta = meta_antes
# --- fin ronda 6 ---


func _alt(pressed: bool) -> InputEventKey:
	var k := InputEventKey.new()
	k.physical_keycode = KEY_ALT
	k.keycode = KEY_ALT
	k.pressed = pressed
	return k
# --- fin órdenes ---


## Hay hoja de cursores (no la hay sin ventana). --- cursores ---
func cursores_sheet() -> bool:
	return hud.cursores != null and hud.cursores.hoja() != null


## La pantalla de elección de pueblo (proceso/74) con eventos reales: flechas, clic, Intro y Esc.
func _autotest_pueblos(check: Callable) -> void:
	var layer := hud.get_parent()
	var elegido := [""]
	var s := SeleccionPueblo.abrir(layer, "guaranies", "Elegí tu pueblo", false, func(k: String) -> void: elegido[0] = k)
	await _frames(8)
	check.call("pueblos: siete estandartes (%d)" % s._tarjetas.size(), s._tarjetas.size() == 7 and s._tarjetas.all(func(b: Button) -> bool: return (b.find_child("Emblema", true, false) as TextureRect).texture != null))
	var nombre := s.find_child("NombrePueblo", true, false) as Label
	check.call("pueblos: abre con el pueblo de la partida (%s)" % (nombre.text if nombre else "?"), s.clave_actual() == "guaranies" and nombre != null and nombre.text == "Guaraníes")
	var antes := s.clave_actual()
	_key_tap(KEY_RIGHT)
	await _frames(4)
	check.call("pueblos: la flecha pasa al siguiente (%s → %s)" % [antes, s.clave_actual()], s.clave_actual() == s.claves[s.claves.find(antes) + 1])
	var t := s._tarjetas[s.claves.find("etiopia")]
	await _click(t.get_global_rect().get_center())
	await _frames(4)
	nombre = s.find_child("NombrePueblo", true, false) as Label
	check.call("pueblos: clic en Etiopía muestra su ficha (%s)" % (nombre.text if nombre else "?"), s.clave_actual() == "etiopia" and nombre != null and nombre.text == "Etiopía")
	check.call("pueblos: la ficha cabe en la ventana", s._det.get_global_rect().end.y <= get_viewport().get_visible_rect().size.y + 1.0)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_pueblos.png")
	_key_tap(KEY_ENTER)
	await _frames(4)
	check.call("pueblos: Intro elige (%s)" % elegido[0], elegido[0] == "etiopia" and not is_instance_valid(s))
	var s2 := SeleccionPueblo.abrir(layer, "azar", "Elegí tu pueblo", false, func(k: String) -> void: elegido[0] = k)
	elegido[0] = ""
	await _frames(6)
	check.call("pueblos: «al azar» al final", s2.clave_actual() == "azar")
	_key_tap(KEY_ESCAPE)
	await _frames(4)
	check.call("pueblos: Esc vuelve sin elegir", elegido[0] == "" and not is_instance_valid(s2))


func _autotest() -> void:
	var results: Array[String] = []
	var ok := true
	var check := func(name: String, cond: bool) -> void:
		results.append(("OK    " if cond else "FALLO ") + name)
	await _frames(20)
	var base := sim.bases[local]
	cam.look_at_point(Vector3(base.x + 2, 0, base.y + 2))
	await _frames(5)

	# 0. Ayuda de la barra de recursos (tiraba el juego: la ayuda pedía una casilla de grilla).
	for i in 4: # --- proceso/106 --- sobre cada recurso, donde esté (barra de arriba o banda de abajo)
		var celdas: Array = hud._top.get("_celdas")
		_mouse(hud._top.global_position + (celdas[i][0] as Rect2).position + Vector2(20, 10) if i < celdas.size() else Vector2(60 + i * 115, 30), 0, false)
		await _frames(3)
	check.call("ayuda de la barra de recursos visible", hud._tip.visible if hud.get("_tip") != null else true)
	_mouse(Vector2(960, 540), 0, false)
	await _frames(2)

	# 1. Selección por arrastre.
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for e in sim.actives:
		if e.owner == local and e.fn == "civil":
			var sp := cam.cam.unproject_position(WorldView.to_world(e.x, e.y, 0.3))
			lo = lo.min(sp)
			hi = hi.max(sp)
	_mouse(lo - Vector2(30, 30), MOUSE_BUTTON_LEFT, true)
	await _frames(2)
	_mouse((lo + hi) / 2, 0, false)
	await _frames(2)
	_mouse(hi + Vector2(30, 30), 0, false)
	await _frames(2)
	_mouse(hi + Vector2(30, 30), MOUSE_BUTTON_LEFT, false)
	await _frames(3)
	var n_vill := 0
	for e in sim.actives:
		if e.owner == local and e.fn == "civil" and e.inside < 0:
			n_vill += 1
	var sel_vill := 0
	for e in ctrl.selected_entities():
		if e.fn == "civil":
			sel_vill += 1
	check.call("selección por arrastre de los %d aldeanos (%d)" % [n_vill, sel_vill], sel_vill == n_vill)

	# 2. Clic derecho en arbustos: recolectar.
	# Un arbusto de verdad: "el alimento más cercano" ahora puede ser un venado o un animal suelto.
	var bush: SimEntity = null
	for e in sim.entities:
		if e.alive and e.type == "arbusto" and (bush == null or Sim.dist(e.x, e.y, base.x * 1000, base.y * 1000) < Sim.dist(bush.x, bush.y, base.x * 1000, base.y * 1000)):
			bush = e
	var bush_sp := cam.cam.unproject_position(WorldView.to_world(bush.x, bush.y, 0.2))
	# --- cursores --- (el cursor anticipa la orden: recolectar sobre el arbusto, mover sobre el suelo)
	_mouse(bush_sp, 0, false)
	await _frames(3)
	check.call("cursor de recolectar alimento sobre el arbusto (%s)" % ctrl.cursor_action(bush_sp), ctrl.cursor_action(bush_sp) == "recolectar_alimento")
	var empty_sp := _suelo_libre(base.x - 6.0, base.y + 10.0)
	_mouse(empty_sp, 0, false)
	await _frames(3)
	check.call("cursor de mover sobre el suelo (%s)" % ctrl.cursor_action(empty_sp), ctrl.cursor_action(empty_sp) in ["mover", ""])
	if cursores_sheet():
		check.call("se dibujaron los cursores (%d)" % hud.cursores.texturas.size(), hud.cursores.texturas.size() >= 12)
	# --- fin cursores ---
	_mouse(bush_sp, MOUSE_BUTTON_RIGHT, true)
	_mouse(bush_sp, MOUSE_BUTTON_RIGHT, false)
	await _frames(40)
	var gathering := 0
	for e in sim.actives:
		if e.owner == local and e.fn == "civil" and e.order == SimEntity.Order.GATHER:
			gathering += 1
	check.call("clic derecho en arbustos pone a recolectar (%d)" % gathering, gathering >= ctrl.selection.size() - 1 and gathering > 0)
	# --- animal propio --- (el autor: "mis aldeanos no matan las llamas porque son aliados")
	# Lejos de los demás (los aldeanos van y vienen de los arbustos: si uno pasaba por delante de la
	# llama, ganaba él y el cursor decía «mover»), con el juego en pausa para que la llama no
	# pasture y con la figura ya quieta: el punto en pantalla es el mismo que mira `pick`.
	var beast_at := Vector2i(base.x - 4, base.y + 6)
	var vis := get_viewport().get_visible_rect().size
	var hallado := false
	for r in range(0, 6):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if hallado or maxi(absi(dx), absi(dy)) != r:
					continue
				var tx := base.x - 4 + dx
				var ty := base.y + 6 + dy
				if not sim.map.in_bounds(tx, ty) or sim.map.is_solid(tx, ty) or sim.map.occupant(tx, ty) >= 0:
					continue
				var sp := _screen(tx + 0.5, ty + 0.5)
				if sp.x < 100 or sp.y < 100 or sp.x > vis.x - 100 or sp.y > vis.y - 320:
					continue
				var libre := true
				for e in sim.actives:
					if e.alive and e.is_unit() and absi(e.x - (tx * 1000 + 500)) < 3500 and absi(e.y - (ty * 1000 + 500)) < 3500:
						libre = false
						break
				if libre:
					beast_at = Vector2i(tx, ty)
					hallado = true
	# --- fluidez 6 --- guardado antes de que el autotest toque la partida a mano (autotest_fluidez6)
	set_meta("guardado_autotest", guardar_partida("partida"))
	var beast := sim.spawn_unit("rebano", local, beast_at.x * 1000 + 500, beast_at.y * 1000 + 500)
	var butcher: SimEntity = null
	for e in sim.actives:
		if e.owner == local and e.fn == "civil" and e.is_unit():
			butcher = e
			break
	ctrl.select_ids([butcher.id] as Array[int])
	for _i in 120: # la figura nace con un tick: recién ahí se pausa
		if view.visuals.has(beast.id):
			break
		await _frames(1)
	paused = true
	await _frames(20)
	var beast_sp := _screen(beast.x / 1000.0, beast.y / 1000.0)
	var bv: Dictionary = view.visuals.get(beast.id, {})
	if not bv.is_empty():
		beast_sp = cam.cam.unproject_position((bv["node"] as Node3D).position + Vector3(0, 0.45, 0))
	_mouse(beast_sp, 0, false)
	await _frames(3)
	var bajo: int = ctrl.pick(beast_sp, true)
	check.call("cursor de juntar alimento sobre un animal propio (%s; bajo el cursor: %s)" % [ctrl.cursor_action(beast_sp), sim.by_id[bajo].type if bajo >= 0 else "nada"], ctrl.cursor_action(beast_sp) == "recolectar_alimento")
	paused = false
	# Con el aldeano elegido pegado al animal (el tester lo vio fallar según por dónde caminaba).
	# El cursor entre los dos, más cerca del aldeano: antes ganaba el aldeano y decía «mover».
	sim.push_command({"t": "stop", "player": local, "ids": [butcher.id]})
	await _frames(3)
	butcher.x = beast.x + 500
	butcher.y = beast.y
	butcher.goal_x = butcher.x
	butcher.goal_y = butcher.y
	await _frames(30) # que el modelo llegue a donde quedó
	var b_sp := cam.cam.unproject_position((view.visuals[butcher.id]["node"] as Node3D).position + Vector3(0, 0.45, 0))
	var a_sp := cam.cam.unproject_position((view.visuals[beast.id]["node"] as Node3D).position + Vector3(0, 0.45, 0))
	beast_sp = b_sp.lerp(a_sp, 0.4)
	_mouse(beast_sp, 0, false)
	await _frames(3)
	check.call("con el aldeano pegado al animal (a %.0f px), el cursor sigue en juntar (%s; bajo el cursor: %s)" % [b_sp.distance_to(a_sp), ctrl.cursor_action(beast_sp), sim.by_id[ctrl.pick(beast_sp, true)].type if ctrl.pick(beast_sp, true) >= 0 else "nada"], ctrl.cursor_action(beast_sp) == "recolectar_alimento")
	_mouse(beast_sp, MOUSE_BUTTON_RIGHT, true)
	_mouse(beast_sp, MOUSE_BUTTON_RIGHT, false)
	await _frames(90)
	check.call("clic derecho en un animal propio: el aldeano lo carnea (vivo %s, orden %d, junta %s)" % [beast.alive, butcher.order, butcher.gather_kind], not beast.alive and butcher.gather_kind == "alimento")
	# --- fin animal propio ---

	# 3. Q (Economía), Q (casa) y clic. --- grilla ---
	var spot := Vector2i(-1, -1)
	for r in range(5, 12):
		for d in range(-r, r + 1):
			if spot.x < 0 and sim.can_place("casa", base.x + d, base.y + r):
				spot = Vector2i(base.x + d, base.y + r)
	# --- proceso 91 --- (C-132 b) por edad, como el AoE4: Q edad I, W II (gris, se abre para mirar)
	Teclas.construir_por_edad = true
	_key_tap(KEY_Q)
	await _frames(2)
	check.call("Q abre el panel de la edad I", ctrl.submenu == "edad_1")
	check.call("en la edad I, Q es la casa y no hay nada de la edad II", Controller.cmd_at(ctrl.commands(), 0).get("id", "") == "casa" and not ctrl.commands().any(func(c: Dictionary) -> bool: return c.get("kind", "") == "build" and int(sim.dp(local).edificios[c["id"]].get("edad_min", 1)) != 1))
	_key_tap(KEY_ESCAPE)
	await _frames(2)
	var raiz_e2 := Controller.cmd_at(ctrl.commands(), 1)
	check.call("en la raíz, W es la edad II en gris con la edad que pide (%s)" % raiz_e2.get("gris", ""), raiz_e2.get("menu", "") == "edad_2" and EstadoCasilla.estado(raiz_e2, sim.players[local]["res"]) == "bloqueado" and String(raiz_e2.get("locked", "")) == "")
	_key_tap(KEY_W)
	await _frames(3)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_panel_edad2.png")
	var e2_build := ctrl.commands().filter(func(c: Dictionary) -> bool: return c.get("kind", "") == "build")
	check.call("W abre la edad II para mirar: sus %d edificios, todos con «Requiere edad II»" % e2_build.size(), ctrl.submenu == "edad_2" and not e2_build.is_empty() and e2_build.all(func(c: Dictionary) -> bool: return String(c.get("locked", "")).contains("II")))
	_key_tap(KEY_ESCAPE)
	await _frames(2)
	# Y la grilla por función de antes (Opciones → Teclas → «Construir por edad»: No).
	Teclas.construir_por_edad = false
	_key_tap(KEY_Q)
	await _frames(2)
	check.call("por función: Q abre el submenú de economía", ctrl.submenu == "economia")
	_key_tap(KEY_ESCAPE)
	await _frames(2)
	check.call("Esc vuelve a la raíz sin deseleccionar", ctrl.submenu == "" and not ctrl.selection.is_empty())
	Teclas.construir_por_edad = true
	# --- fin proceso 91 ---
	_key_tap(KEY_Q)
	await _frames(2)
	_key_tap(KEY_Q)
	await _frames(2)
	check.call("Q, Q entra en modo de construcción de casa", ctrl.mode == "place" and ctrl.place_type == "casa")
	var house_sp := _screen(spot.x + 1.0, spot.y + 1.0)
	_mouse(house_sp, 0, false)
	await _frames(3)
	_mouse(house_sp, MOUSE_BUTTON_LEFT, true)
	_mouse(house_sp, MOUSE_BUTTON_LEFT, false)
	await get_tree().create_timer(0.4).timeout
	var houses := 0
	for e in sim.actives:
		if e.owner == local and e.type == "casa":
			houses += 1
	check.call("clic coloca el cimiento de la casa", houses == 1)
	check.call("se descontó la madera (%d)" % sim.players[local]["res"]["madera"], sim.players[local]["res"]["madera"] == 150)

	# 4. Tecla H selecciona el centro; Q entrena un aldeano.
	_key_tap(KEY_H)
	await _frames(3)
	var centro: SimEntity = sim.by_id.get(ctrl.selection[0]) if ctrl.selection.size() == 1 else null
	check.call("H selecciona la capital", centro != null and (centro.capital or centro.type == "centro"))
	# --- casillas --- (jugador nuevo, ronda 4: en Q se dibujaba «Herramientas de tala» y entrenaba un aldeano)
	await _frames(2)
	var dib: Dictionary = hud._card.dibujadas
	var en_q: Dictionary = dib.get(0, {})
	var en_w: Dictionary = dib.get(1, {})
	var quiere_q := centro != null and (centro.def.get("produce", []) as Array).has("aldeano")
	check.call("la grilla del centro dibuja «%s» en Q y «%s» en W" % [en_q.get("name", "—"), en_w.get("name", "—")], (not quiere_q or en_q.get("id", "") == "aldeano") and ((centro == null or not (centro.def.get("produce", []) as Array).has("explorador")) or en_w.get("id", "") == "explorador"))
	var repetidas := 0
	var vistas := {}
	for c in ctrl.commands():
		repetidas += 1 if vistas.has(int(c["slot"])) else 0
		vistas[int(c["slot"])] = true
	check.call("ninguna casilla del centro tiene dos comandos (%d repetidas)" % repetidas, repetidas == 0)
	# --- fin casillas ---
	# El aldeano va en Q; en Palmares, que no entrena aldeanos, se prueba lo primero que entrena
	# el centro (el batedor, en W) con su tecla.
	var primero: Dictionary = {}
	for c in ctrl.commands():
		if c["kind"] == "train" and (primero.is_empty() or int(c["slot"]) < int(primero["slot"])):
			primero = c
	if quiere_q or primero.is_empty():
		_key_tap(KEY_Q)
	else:
		_key_tap(Teclas.tecla("grilla_%d" % int(primero["slot"])))
	await get_tree().create_timer(0.3).timeout
	check.call("%s en el centro encola %s" % ["Q" if quiere_q or primero.is_empty() else Controller.etiqueta(int(primero["slot"])), "un aldeano" if quiere_q else str(primero.get("name", "?"))], centro != null and centro.queue.size() == 1)

	# 5. Grupo de control.
	var k := InputEventKey.new()
	k.physical_keycode = KEY_1
	k.keycode = KEY_1
	k.ctrl_pressed = true
	k.pressed = true
	Input.parse_input_event(k)
	k = k.duplicate()
	k.pressed = false
	Input.parse_input_event(k)
	await _frames(2)
	check.call("Ctrl+1 asigna el grupo", ctrl.groups.has(1))
	await _frames(2)
	check.call("la fila de grupos muestra el grupo 1", hud.grupos.grupos().size() == 1 and hud.grupos.visible) # --- avisos ---

	speed = 4.0
	# Espera hasta que entre el primer alimento (máximo 40 s reales: con la máquina cargada,
	# 20 no alcanzaban y la prueba fallaba de a ratos).
	for i in 80:
		if sim.players[local]["stats"]["recolectado"] > 0:
			break
		await get_tree().create_timer(0.5).timeout
	var house_progress := 0
	for e in sim.actives:
		if e.owner == local and e.type == "casa":
			house_progress = e.progress
	check.call("los aldeanos construyen la casa (%d ms)" % house_progress, house_progress > 0)
	check.call("entra alimento al banco (%d)" % sim.players[local]["res"]["alimento"], sim.players[local]["stats"]["recolectado"] > 0)
	# 6. Empalizada por arrastre (C): un cimiento por casilla.
	var vill_ids: Array[int] = []
	for e in sim.actives:
		if e.owner == local and e.fn == "civil" and e.inside < 0:
			vill_ids.append(e.id)
	ctrl.select_ids(vill_ids)
	await _frames(2)
	# --- grilla --- (el panel de la empalizada y su casilla: --- proceso 91 --- edad I o militar)
	var wall_ruta := Grilla.ruta(sim.dp(local), "empalizada")
	if int(wall_ruta[2]) >= 0:
		_key_tap(Controller.SLOT_KEYS[int(wall_ruta[0])])
		await _frames(2)
		_key_tap(Controller.SLOT_KEYS[int(wall_ruta[2])])
	# --- fin grilla ---
	await _frames(2)
	# Una fila libre delante de la base (lejos del panel inferior).
	var row := base.y + 8
	for r in range(8, 14):
		var free := 0
		for dx in 6:
			if sim.can_place("empalizada", base.x + 4 + dx, base.y + r, local):
				free += 1
		if free == 6:
			row = base.y + r
			break
	var w0 := _screen(base.x + 4.5, row + 0.5)
	var w1 := _screen(base.x + 9.5, row + 0.5)
	_mouse(w0, 0, false)
	await _frames(3)
	_mouse(w0, MOUSE_BUTTON_LEFT, true)
	await _frames(2)
	_mouse(w1, 0, false)
	await _frames(3)
	_mouse(w1, MOUSE_BUTTON_LEFT, false)
	await get_tree().create_timer(0.4).timeout
	var walls := 0
	for e in sim.actives:
		if e.owner == local and e.type == "empalizada":
			walls += 1
	if int(wall_ruta[2]) >= 0:
		check.call("arrastrar coloca una línea de empalizada (%d)" % walls, walls >= 5)

	# 7. Campana desde el centro (Z): los aldeanos se refugian y el centro dispara más.
	_key_tap(KEY_H)
	await _frames(3)
	_key_tap(KEY_Z)
	await get_tree().create_timer(3.0).timeout
	var inside := 0
	for e in sim.actives:
		if e.owner == local and e.inside >= 0:
			inside += 1
	check.call("la campana refugia aldeanos (%d)" % inside, inside >= 5)
	_key_tap(KEY_Z)
	await get_tree().create_timer(1.0).timeout
	inside = 0
	for e in sim.actives:
		if e.owner == local and e.inside >= 0:
			inside += 1
	check.call("el toque de calma los saca (%d)" % inside, inside == 0)
	# --- paneles --- (teclas, botón de cierre y clic en el registro)
	var pn = hud.paneles
	_key_tap(Teclas.tecla("economia"))
	await _frames(3)
	check.call("%s abre el panel de economía" % Teclas.texto("economia"), pn.economia.visible)
	var close_at: Vector2 = pn.economia.global_position + Vector2(pn.economia.size.x - 30, 20)
	_mouse(close_at, MOUSE_BUTTON_LEFT, true)
	_mouse(close_at, MOUSE_BUTTON_LEFT, false)
	await _frames(3)
	check.call("el ✕ cierra el panel de economía", not pn.economia.visible)
	_key_tap(Teclas.tecla("edad"))
	await _frames(3)
	check.call("%s abre el avance de edad" % Teclas.texto("edad"), pn.edad.visible)
	_key_tap(Teclas.tecla("edad"))
	_key_tap(Teclas.tecla("ayuda"))
	await _frames(3)
	check.call("%s abre la ficha del pueblo" % Teclas.texto("ayuda"), pn.pueblo.visible)
	_key_tap(Teclas.tecla("ayuda"))
	await _frames(3)
	check.call("%s la cierra" % Teclas.texto("ayuda"), not pn.pueblo.visible)
	check.call("los paneles dejaron F1–F4 a la cámara (economía %s, edad %s, ayuda %s)" % [Teclas.texto("economia"), Teclas.texto("edad"), Teclas.texto("ayuda")], not [Teclas.tecla("economia"), Teclas.tecla("edad"), Teclas.tecla("ayuda"), Teclas.tecla("sucesos"), Teclas.tecla("puntaje"), Teclas.tecla("velocidad")].any(func(k: int) -> bool: return k in [KEY_F1, KEY_F2, KEY_F3, KEY_F4]))
	pn.datos.add_log("prueba", Palette.UI_TEXT, base.x * 1000 + 20000, base.y * 1000 + 20000)
	_key_tap(Teclas.tecla("sucesos"))
	await _frames(3)
	var row_at: Vector2 = pn.sucesos.global_position + Vector2(100, 40)
	_mouse(row_at, MOUSE_BUTTON_LEFT, true)
	_mouse(row_at, MOUSE_BUTTON_LEFT, false)
	await _frames(3)
	var want := Vector2(base.x + 20, base.y + 20)
	check.call("%s despliega el registro y el clic lleva la cámara (%.0f, %.0f)" % [Teclas.texto("sucesos"), cam.focus.x, cam.focus.z], pn.sucesos.expanded and Vector2(cam.focus.x, cam.focus.z).distance_to(want) < 2.0)
	_key_tap(Teclas.tecla("sucesos"))
	await _frames(2)
	# --- fin paneles ---
	# --- avisos --- (Espacio va al último ataque; sin selección el panel y la grilla no tapan)
	var far := Vector3(base.x + 18, 0, base.y + 14)
	hud.notify("¡Nos atacan! (prueba)", -1.0, "ataque", far)
	hud.notify("Aviso de información (prueba)", -1.0, "info")
	await _frames(2)
	_key_tap(KEY_SPACE)
	await _frames(3)
	check.call("Espacio lleva la cámara al último ataque (%.0f, %.0f)" % [cam.focus.x, cam.focus.z], Vector2(cam.focus.x, cam.focus.z).distance_to(Vector2(far.x, far.z)) < 1.5)
	check.call("los avisos se apilan sin pisarse (%d)" % hud.avisos.lista.size(), hud.avisos.lista.size() >= 2)
	ctrl.select_ids([] as Array[int])
	await _frames(3)
	check.call("sin selección se ocultan el panel y la grilla", not hud._sel.visible and not hud._card.visible)
	ctrl.select_ids(vill_ids)
	await _frames(3)
	check.call("con selección vuelven", hud._sel.visible and hud._card.visible)
	if cursores_sheet():
		hud.cursores.hoja().save_png("screenshots/cursores.png")
	# --- fin avisos ---
	await _autotest_ordenes(check) # --- órdenes ---
	await _autotest_veterano(check) # --- veterano ---
	await _autotest_veterano4(check) # --- veterano ronda 4 ---
	await _autotest_veterano5(check) # --- veterano ronda 5 ---
	await _autotest_ronda6(check) # --- ronda 6 ---
	await preload("res://src/game/autotest_fluidez3.gd").correr(self, check) # --- fluidez 3 ---
	await preload("res://src/game/autotest_iconos.gd").correr(self, check) # --- iconos --- (proceso/28)
	await preload("res://src/game/autotest_produccion.gd").correr(self, check) # --- frente 1 --- (proceso/30)
	await preload("res://src/game/autotest_comercio.gd").correr(self, check) # --- comercio --- (proceso/33)
	await preload("res://src/game/autotest_fluidez2.gd").correr(self, check) # --- fluidez 2 ---
	await preload("res://src/game/autotest_muralla.gd").correr(self, check) # --- muralla --- (proceso/32-ronda-8/06)
	await preload("res://src/game/autotest_avisos.gd").correr(self, check) # --- fluidez 4 --- (proceso/30)
	await preload("res://src/game/autotest_fluidez6.gd").correr(self, check) # --- fluidez 6 --- (proceso/30)
	await preload("res://src/game/autotest_fluidez5.gd").correr(self, check) # --- fluidez 5 --- (proceso/30)
	# --- aprender --- (avisos que enseñan, cuenta de sitios, nombres en la grilla, registro de la Guía y fin)
	var cs = hud.consejos
	Opciones.consejos = true
	hud.avisos.lista.clear()
	var civiles := _vill_ids() # todos los de ahora, no solo los del principio
	sim.push_command({"t": "stop", "player": local, "ids": civiles})
	# Que la orden llegue: 6 cuadros a veces no alcanzan para un paso de la simulación.
	var t_stop: int = sim.tick
	for i in 60:
		if sim.tick >= t_stop + 2:
			break
		await _frames(1)
	cs._said.clear() # el aviso real pudo haber salido antes (los aldeanos estuvieron quietos)
	cs._since.clear()
	cs.check(0)
	cs.check(int(cs.cfg.get("ociosos_s", 20)) + 1)
	var said := func(part: String) -> bool:
		for a in hud.avisos.lista:
			if String(a["texto"]).contains(part):
				return true
		return false
	var ociosos: int = civiles.filter(func(id: int) -> bool: return sim.by_id.has(id) and sim.by_id[id].alive and sim.by_id[id].order == SimEntity.Order.IDLE and sim.by_id[id].inside < 0).size()
	var textos: Array = hud.avisos.lista.map(func(a: Dictionary) -> String: return String(a["texto"]).get_slice("\n", 0))
	check.call("aviso de aldeanos sin trabajo (%d de %d quietos; %s)" % [ociosos, civiles.size(), " / ".join(textos)], said.call("sin trabajo"))
	hud.avisos.lista.clear()
	Opciones.consejos = false
	cs._said.clear()
	cs._last_check = -1
	await _frames(3)
	check.call("con los avisos apagados en Opciones no avisa", not said.call("sin trabajo"))
	Opciones.consejos = true
	var rival := 1 if local == 0 else 0
	# --- ronda 6 --- la simulación recalcula sitios_ms cada segundo: con la máquina cargada, en
	# los dos cuadros de antes podían entrar varios pasos y borrarlo (veterano, ronda 6). En pausa
	# el estado de la prueba queda quieto, y se espera a la cuenta en vez de contar cuadros.
	paused = true
	sim.players[rival]["sitios_ms"] = 60000 # solo para la prueba
	cs.check(1)
	var cuenta_ok: bool = await _esperar(func() -> bool: return CuentaGrande.sites_holder(sim) == rival and hud.cuenta.visible)
	check.call("cuenta grande de sitios del rival (jugador %d)" % CuentaGrande.sites_holder(sim), cuenta_ok)
	check.call("aviso «perdés en M:SS»", said.call("perdés en"))
	# --- ronda 9 --- avisos de la cuenta de sitios a los 2 y al 1 minuto, con sonido
	var vic_ms := int(sim.data.reglas["sitios"]["victoria_ms"])
	var dados0 := hud.sitios_avisos_dados.size()
	sim.players[rival]["sitios_ms"] = vic_ms - 120000
	await _frames(3)
	sim.players[rival]["sitios_ms"] = vic_ms - 60000
	await _frames(3)
	var dados: Array = hud.sitios_avisos_dados.slice(dados0)
	check.call("avisos de sitios a los 2 y al 1 minuto (%s)" % " / ".join(dados.map(func(t: String) -> String: return t.get_slice("\n", 0))), dados.size() == 2 and String(dados[0]).contains("2 minutos") and String(dados[1]).contains("1 minuto"))
	sim.players[rival]["sitios_ms"] = 60000
	await _frames(2)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_sitios.png")
	sim.players[rival]["sitios_ms"] = 0
	paused = false
	# --- fin ronda 6 ---
	# Empujón (4j): ejército grande en casa y recursos de sobra → «atacá o subí de edad».
	var emp: Dictionary = cs.cfg.get("empujon", {})
	var capital: SimEntity = null
	for e in sim.actives:
		if e.alive and e.owner == local and e.capital:
			capital = e
	var extra: Array[SimEntity] = []
	for ki in int(emp.get("ejercito_min", 15)):
		extra.append(sim.spawn_unit("guerrero", local, capital.x + 3000 + (ki % 5) * 800, capital.y + 3000 + (ki / 5) * 800))
	var bank_before: Dictionary = (sim.players[local]["res"] as Dictionary).duplicate()
	sim.players[local]["res"]["madera"] = int(sim.players[local]["res"]["madera"]) + int(emp.get("recursos_min", 2000))
	hud.avisos.lista.clear()
	cs._said.erase("empujon")
	cs._since.erase("empujon")
	cs.check(0)
	cs.check(int(emp.get("durante_s", 90)) + 1)
	check.call("aviso «atacá o subí de edad» con ejército en casa y recursos de sobra", said.call("atacá o subí de edad"))
	check.call("el aviso dice hacia dónde está la base rival y la marca en el minimapa", said.call("hacia el ") and not hud._mini.senalado.is_empty())
	# Palmares no tiene asedio («Sin caballo ni asedio»): el aviso no lo nombra.
	var con_asedio: bool = hud.consejos._siege_name() != ""
	check.call("el aviso dice que los edificios caen con asedio" if con_asedio else "sin asedio en el pueblo, el aviso no lo pide", said.call("hace falta asedio") == con_asedio)
	await _frames(2)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_empujon.png")
	for e in extra:
		sim._kill(e)
	sim.players[local]["res"] = bank_before
	await _autotest_lejos(check, cs, said, capital, vill_ids) # --- depósitos de comida --- (4m)
	await _autotest_pelea(check, cs, said) # --- pelea --- (4q)
	EstadoCasilla.nombres = true
	ctrl.select_ids(vill_ids)
	await _frames(3)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_nombres.png")
	check.call("nombres en la grilla sin errores", hud._card.visible)
	# --- depósitos de comida --- (4m) el panel de la edad I con nombres: el almacén dice qué recibe.
	ctrl.open_submenu(Grilla.panel_de(sim.dp(local), "casa")) # --- proceso 91 ---
	await _frames(3)
	get_viewport().get_texture().get_image().save_png("screenshots/autotest_grilla_economia.png")
	var food_store: String = hud.CONSEJOS.best_store(sim.dp(local), "alimento", int(sim.players[local]["age"]))
	if food_store != "":
		ctrl.open_submenu(Grilla.panel_de(sim.dp(local), food_store)) # --- proceso 91 --- su panel (edad o función)
		await _frames(2)
		var cmd_food: Dictionary = {}
		for cmd in ctrl.commands():
			if cmd["id"] == food_store:
				cmd_food = cmd
		# El almacén de comida lo dice con su ícono; un centro que también es depósito (el lof
		# mapuche, que no tiene almacenes) lo dice en su ayuda: «Recibe alimento, madera…».
		var ayuda_food: String = str(hud.ficha._cmd_content(cmd_food).get("desc", "")) if not cmd_food.is_empty() else ""
		var recibe := ""
		for ln in ayuda_food.split("\n"):
			if ln.begins_with("Recibe "):
				recibe = ln
		check.call("en la grilla, %s dice que recibe alimento (común «%s», ícono %s, «%s»)" % [food_store, cmd_food.get("common", ""), cmd_food.get("icon", ""), recibe], (String(cmd_food.get("icon", "")).contains("alimento") or recibe.contains("alimento")) and cmd_food.get("common", "") != "Leñera")
		if not cmd_food.is_empty():
			var vs := get_viewport().get_visible_rect().size
			hud.show_tip(cmd_food, Rect2(vs - Vector2(200, 200), Vector2(60, 60)))
			await _frames(3)
			get_viewport().get_texture().get_image().save_png("screenshots/autotest_grilla_ayuda.png")
			hud.hide_tip()
	ctrl.open_submenu(Grilla.RAIZ)
	# --- fin depósitos de comida ---
	EstadoCasilla.nombres = Opciones.nombres_grilla
	var rg = hud.REGISTRO_GUIA.new()
	hud.add_child(rg)
	rg.setup(hud)
	rg.add({"quien": "Guía", "texto": "Mensaje de prueba"})
	# G (de Guía): F7 a F9 son los marcadores de cámara de la parte B.
	_key_tap(KEY_G)
	await _frames(3)
	check.call("G abre el registro de la Guía", rg.is_open())
	_key_tap(KEY_G)
	await _frames(2)
	check.call("G lo cierra", not rg.is_open())
	# --- proceso/116 --- IA contra IA y observador: la Guía no se abre sola ni con una tecla suelta.
	hud.espectador = true
	rg.add({"quien": "Guía", "texto": "Mensaje de prueba en IA contra IA"})
	_key_tap(KEY_G)
	await _frames(3)
	rg.abrir("lecciones")
	rg.abrir_leccion("repeticion")
	await _frames(2)
	check.call("IA contra IA: ni G, ni un mensaje, ni una lección abren la Guía, y su botón no aparece", not rg.is_open() and not rg.boton.visible)
	hud.espectador = false
	rg.queue_free()
	hud.paneles.show_end(rival)
	await _frames(3)
	var fin = hud.paneles.fin
	check.call("la pantalla de fin explica por qué terminó (%s)" % fin._why, fin.visible and fin._why != "")
	check.call("la pantalla de fin tiene el gráfico de edad", fin.CHARTS.any(func(c: Array) -> bool: return c[0] == "age"))
	fin.visible = false
	await _autotest_primera_victoria(check, fin) # --- ronda 6 ---
	await _autotest_pueblos(check) # --- elección de pueblo --- (proceso/74)
	# --- fin aprender ---
	var img := get_viewport().get_texture().get_image()
	img.save_png("screenshots/autotest.png")
	for r in results:
		print(r)
		if r.begins_with("FALLO"):
			ok = false
	print("AUTOTEST: ", "OK" if ok else "FALLO")
	salir(0 if ok else 1)


## --- proceso/130 --- La bruma de distancia sigue a la cámara (data/ambiente.json → niebla.zoom):
## pasado el zoom ref_zoom, el comienzo y el fin de la bruma se corren lo que se alejó la cámara
## (corre_pct de eso) y la densidad baja hasta lejos_pct en zoom_lejos. Así la bruma dorada
## siamesa da aire de cerca y no lava la toma con el zoom abierto. Solo imagen.
func _niebla_camara() -> void:
	if _env == null or cam == null or _niebla_base.size() < 3 or _niebla_zoom.is_empty():
		return
	var d := cam.zoom * RtsCamera.k_dist()
	if absf(d - _niebla_dist) < 0.25:
		return
	_niebla_dist = d
	var ref := float(_niebla_zoom.get("ref_zoom", 34.0)) * RtsCamera.k_dist()
	var sobra := maxf(0.0, d - ref)
	var corre := sobra * Ambiente.pct(_niebla_zoom.get("corre_pct", 100))
	_env.fog_depth_begin = float(_niebla_base[0]) + corre
	_env.fog_depth_end = float(_niebla_base[1]) + corre
	var lejos := maxf(ref + 1.0, float(_niebla_zoom.get("zoom_lejos", 60.0)) * RtsCamera.k_dist())
	var k := lerpf(1.0, Ambiente.pct(_niebla_zoom.get("lejos_pct", 100)), clampf(sobra / (lejos - ref), 0.0, 1.0))
	_env.fog_density = float(_niebla_base[2]) * k

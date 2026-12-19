extends SceneTree
## Opciones guardadas (src/game/ui/opciones.gd): ida y vuelta por ConfigFile y escala automática.
## Usa un archivo de prueba propio: no toca user://opciones.cfg.
##   godot --headless --path . -s tests/test_opciones.gd

const PRUEBA := "user://opciones_prueba.cfg"


func _init() -> void:
	var fallas: Array[String] = []
	var check := func(nombre: String, cond: bool) -> void:
		print(("OK    " if cond else "FALLO ") + nombre)
		if not cond:
			fallas.append(nombre)

	Opciones.restablecer()
	Opciones.escala = 1.25
	Opciones.paleta = "tritanopia"
	Opciones.musica = 35.0
	Opciones.ambiente = 10.0
	Opciones.bordes = false
	Opciones.velocidad_camara = 150.0
	Opciones.suavizado_camara = false # --- proceso/126 ---
	Opciones.vista_panoramica = true
	Opciones.barras_siempre = true
	Opciones.texto_grande = true # --- texto grande ---
	Opciones.poder_jugador = false # --- proceso/131 ---
	Opciones.guardar(PRUEBA)
	Opciones.restablecer()
	check.call("restablecer vuelve a los valores de fábrica", Opciones.escala == 0.0 and Opciones.paleta == "normal" and Opciones.bordes and not Opciones.texto_grande and Opciones.suavizado_camara and not Opciones.vista_panoramica and Opciones.poder_jugador and Opciones.poder_observador)
	Opciones.cargar(PRUEBA)
	check.call("se recupera la escala (%s)" % Opciones.escala, Opciones.escala == 1.25)
	check.call("se recupera la paleta (%s)" % Opciones.paleta, Opciones.paleta == "tritanopia")
	check.call("se recuperan los volúmenes", Opciones.musica == 35.0 and Opciones.ambiente == 10.0 and Opciones.efectos == 100.0)
	check.call("se recupera la cámara", not Opciones.bordes and Opciones.velocidad_camara == 150.0)
	check.call("se recuperan el suavizado y la vista panorámica (proceso/126)", not Opciones.suavizado_camara and Opciones.vista_panoramica)
	check.call("se recuperan las barras siempre visibles", Opciones.barras_siempre)
	check.call("se recupera la barra «¿voy ganando?» (proceso/131)", not Opciones.poder_jugador and Opciones.poder_observador)
	# --- texto grande --- (proceso/46; data/interfaz.json → texto_grande)
	check.call("se recupera el texto grande", Opciones.texto_grande)
	var tg: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json")) as Dictionary)["texto_grande"]
	var tope := int(tg["tope_px"])
	check.call("texto grande: la letra chica crece (11 → %d)" % Hud.ts(11), Hud.ts(11) == mini(tope, roundi(11 * float(tg["factor_pct"]) / 100.0)) and Hud.ts(11) > 11)
	check.call("texto grande: nada pasa del tope (%d → %d)" % [tope - 1, Hud.ts(tope - 1)], Hud.ts(tope - 1) <= tope)
	check.call("texto grande: los títulos quedan igual (34 → %d)" % Hud.ts(34), Hud.ts(34) == 34)
	check.call("texto grande: nunca achica", range(6, 40).all(func(n: int) -> bool: return Hud.ts(n) >= n))
	Opciones.texto_grande = false
	check.call("sin texto grande, cada tamaño queda igual", range(6, 40).all(func(n: int) -> bool: return Hud.ts(n) == n))
	Opciones.texto_grande = true
	Opciones.solo_lectura = true
	Opciones.escala = 0.8
	Opciones.guardar(PRUEBA)
	Opciones.cargar(PRUEBA)
	check.call("en solo lectura no se escribe", Opciones.escala == 1.25)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRUEBA))

	# --- veterano ronda 4 --- teclas reasignables (src/game/ui/teclas.gd)
	Opciones.solo_lectura = false
	Teclas.de_fabrica()
	check.call("de fábrica: H recorre los centros", Teclas.accion(KEY_H) == "centro" and Teclas.tecla("grilla_0") == KEY_Q)
	check.call("de fábrica: sin choques", Teclas.choques().is_empty())
	check.call("de fábrica (C-35 b): F1 es el marcador 1, F4 el 4 y 0 el grupo 0", Teclas.accion(KEY_F1) == "marcador_1" and Teclas.accion(KEY_F4) == "marcador_4" and Teclas.accion(KEY_0) == "grupo_0")
	check.call("de fábrica (C-35 b): paneles en F5–F9 (economía %s, edad %s, sucesos %s, puntaje %s, ayuda %s)" % [Teclas.texto("economia"), Teclas.texto("edad"), Teclas.texto("sucesos"), Teclas.texto("puntaje"), Teclas.texto("ayuda")], Teclas.tecla("economia") == KEY_F5 and Teclas.tecla("edad") == KEY_F6 and Teclas.tecla("sucesos") == KEY_F7 and Teclas.tecla("puntaje") == KEY_F8 and Teclas.tecla("ayuda") == KEY_F9 and Teclas.tecla("pausa") == KEY_F10)
	var otra := Teclas.asignar("centro", KEY_J)
	check.call("asignar J al centro: J lo hace y H queda libre", otra == "" and Teclas.accion(KEY_J) == "centro" and Teclas.accion(KEY_H) == "")
	otra = Teclas.asignar("centro", KEY_M)
	check.call("asignar una tecla usada intercambia (M era el ejército, pasa a J: %s)" % Teclas.texto("ejercito"), otra == "ejercito" and Teclas.tecla("ejercito") == KEY_J and Teclas.choques().is_empty())
	Teclas.grupos_exclusivos = true
	Opciones.guardar(PRUEBA)
	Teclas.de_fabrica()
	check.call("volver a las de fábrica deshace los cambios", Teclas.accion(KEY_H) == "centro" and Teclas.accion(KEY_M) == "ejercito" and not Teclas.grupos_exclusivos)
	Opciones.cargar(PRUEBA)
	check.call("se recuperan las teclas guardadas (centro %s, ejército %s)" % [Teclas.texto("centro"), Teclas.texto("ejercito")], Teclas.tecla("centro") == KEY_M and Teclas.tecla("ejercito") == KEY_J)
	check.call("se recuperan los grupos exclusivos", Teclas.grupos_exclusivos)
	var cf := ConfigFile.new()
	cf.load(PRUEBA)
	check.call("el archivo guarda las teclas por nombre (centro = %s)" % cf.get_value("teclas", "centro", "?"), cf.get_value("teclas", "centro", "") == "M" and cf.get_value("teclas", "marcador_5", "?") == "")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRUEBA))
	Teclas.perfil("aoe4")
	check.call("perfil AoE4: marcadores en F1–F4", Teclas.accion(KEY_F1) == "marcador_1" and Teclas.accion(KEY_F4) == "marcador_4")
	check.call("perfil AoE4: los paneles siguen teniendo tecla y no hay choques (%s)" % str(Teclas.choques()), Teclas.choques().is_empty() and Teclas.tecla("ayuda") != 0 and Teclas.tecla("economia") != 0 and Teclas.tecla("puntaje") != 0)
	check.call("perfil AoE4: grupos exclusivos", Teclas.grupos_exclusivos)
	check.call("Esc, Mayús y las flechas no se asignan", Teclas.reservada(KEY_ESCAPE) and Teclas.reservada(KEY_SHIFT) and Teclas.reservada(KEY_LEFT) and not Teclas.reservada(KEY_J))
	Teclas.de_fabrica()
	# --- fin veterano ronda 4 ---

	# --- rendimiento 70 --- gráficos (src/game/ui/graficos.gd, data/graficos.json)
	Graficos.restablecer()
	var gcfg := Graficos.cfg()
	check.call("gráficos de fábrica: el preset inicial (%s)" % Graficos.preset_actual(), Graficos.preset_actual() == str(gcfg["preset_inicial"]))
	var todos_ok := true
	for n: String in gcfg["presets"]:
		Graficos.usar_preset(n)
		todos_ok = todos_ok and Graficos.preset_actual() == n and not Graficos.nivel("sombras").is_empty() and not Graficos.nivel("efectos").is_empty()
	check.call("cada preset se reconoce y sus niveles existen", todos_ok)
	Graficos.usar_preset("bajo")
	Graficos.escala_pct = 67
	Graficos.tope_fps = 144
	Graficos.vsync = false
	Opciones.guardar(PRUEBA)
	Graficos.restablecer()
	Opciones.cargar(PRUEBA)
	check.call("se recuperan los gráficos (sombras %s, escala %d, tope %d)" % [Graficos.sombras, Graficos.escala_pct, Graficos.tope_fps], Graficos.sombras == str(gcfg["presets"]["bajo"]["sombras"]) and Graficos.escala_pct == 67 and Graficos.tope_fps == 144 and not Graficos.vsync)
	check.call("cambiado a mano, el preset es «personalizado»", Graficos.preset_actual() == "personalizado")
	# --- luz por bioma (proceso/107) --- «Luz suave» se guarda aparte del preset
	Graficos.restablecer()
	check.call("de fábrica, la luz viva (luz_suave %s)" % Graficos.luz_suave, Graficos.luz_suave == bool(gcfg.get("luz_suave_inicial", false)) and not Graficos.luz_suave)
	Graficos.luz_suave = true
	Opciones.guardar(PRUEBA)
	Graficos.restablecer()
	Opciones.cargar(PRUEBA)
	check.call("se recupera la luz suave y no cambia el preset (%s)" % Graficos.preset_actual(), Graficos.luz_suave and Graficos.preset_actual() == str(gcfg["preset_inicial"]))
	# --- proceso 115 --- el estilo de la niebla se guarda aparte del preset
	Graficos.restablecer()
	check.call("de fábrica, la niebla %s" % Graficos.niebla_estilo, Graficos.niebla_estilo == Graficos.niebla_inicial() and Graficos.niebla_estilos().size() >= 2)
	Graficos.niebla_estilo = "gouache"
	Opciones.guardar(PRUEBA)
	Graficos.restablecer()
	Opciones.cargar(PRUEBA)
	check.call("se recupera la niebla gouache y no cambia el preset (%s)" % Graficos.preset_actual(), Graficos.niebla_estilo == "gouache" and Graficos.preset_actual() == str(gcfg["preset_inicial"]))
	Graficos.restablecer()
	Ambiente.poner_luz_viva(false)
	var suave :=Ambiente.of("selva").duplicate(true)
	Ambiente.poner_luz_viva(true)
	var viva := Ambiente.of("selva")
	check.call("la luz suave es la de antes y la viva cambia el sol (%s → %s)" % [suave["sol"]["color"], viva["sol"]["color"]], not suave.has("viva") and not viva.has("viva") and suave["sol"]["color"] != viva["sol"]["color"])
	Graficos.usar_preset("bajo")
	Graficos.escala_pct = 67
	Graficos.tope_fps = 144
	Graficos.vsync = false
	Opciones.guardar(PRUEBA)
	var cf2 := ConfigFile.new()
	cf2.load(PRUEBA)
	cf2.set_value("graficos", "sombras", "inexistente")
	cf2.save(PRUEBA)
	Opciones.cargar(PRUEBA)
	check.call("un nivel que no existe no rompe (sombras %s)" % Graficos.sombras, (gcfg["sombras"] as Dictionary).has(Graficos.sombras))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRUEBA))
	Graficos.restablecer()
	Opciones.restablecer()
	# --- fin rendimiento 70 ---

	# --- veterano ronda 5 --- atajos globales, los ocho marcadores y las barras al pelear
	Teclas.de_fabrica()
	check.call("de fábrica: B campana, N todos los aldeanos y P la producción militar", Teclas.accion(KEY_B) == "campana" and Teclas.accion(KEY_N) == "todos_aldeanos" and Teclas.accion(KEY_P) == "produccion_todos")
	check.call("de fábrica: los atajos nuevos no chocan (%s)" % str(Teclas.choques()), Teclas.choques().is_empty())
	var marcadores := 0
	for a: Array in Teclas.acciones():
		if str(a[0]).begins_with("marcador_"):
			marcadores += 1
	check.call("la lista de teclas tiene los 8 marcadores (%d)" % marcadores, marcadores == 8)
	Teclas.perfil("aoe4")
	check.call("perfil AoE4: los atajos nuevos siguen y no hay choques (%s)" % str(Teclas.choques()), Teclas.choques().is_empty() and Teclas.tecla("campana") == KEY_B and Teclas.tecla("marcador_8") == 0)
	# Un archivo de antes, sin los atajos nuevos, donde el jugador puso la B en los centros: la
	# campana queda sin tecla en vez de chocar.
	var vieja := ConfigFile.new()
	vieja.set_value("teclas", "centro", "B")
	vieja.set_value("teclas", "ejercito", "M")
	vieja.save(PRUEBA)
	Opciones.cargar(PRUEBA)
	check.call("archivo viejo con B en los centros: B sigue en los centros, la campana sin tecla y sin choques", Teclas.tecla("centro") == KEY_B and Teclas.tecla("campana") == 0 and Teclas.tecla("todos_aldeanos") == KEY_N and Teclas.choques().is_empty())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRUEBA))
	# --- C-35 b --- Un opciones.cfg de antes (rev 1) guardaba todas las teclas: las de fábrica
	# viejas pasan a las nuevas; la que el jugador cambió se queda.
	var rev1 := ConfigFile.new()
	for a: Array in Teclas.acciones():
		rev1.set_value("teclas", a[0], a[3])
	var viejas: Dictionary = Teclas.cfg().get("migracion", {})
	for k in viejas:
		rev1.set_value("teclas", k, viejas[k])
	rev1.set_value("teclas", "edad", "L") # el jugador había movido el panel de edad
	rev1.save(PRUEBA)
	Opciones.cargar(PRUEBA)
	check.call("archivo de antes: los marcadores pasan a F1–F4 y los paneles a F5–F9 (marcador 1 %s, economía %s, ayuda %s)" % [Teclas.texto("marcador_1"), Teclas.texto("economia"), Teclas.texto("ayuda")], Teclas.tecla("marcador_1") == KEY_F1 and Teclas.tecla("marcador_4") == KEY_F4 and Teclas.tecla("economia") == KEY_F5 and Teclas.tecla("ayuda") == KEY_F9)
	check.call("archivo de antes: la tecla que eligió el jugador se queda (edad %s) y no hay choques (%s)" % [Teclas.texto("edad"), str(Teclas.choques())], Teclas.tecla("edad") == KEY_L and Teclas.choques().is_empty())
	Opciones.guardar(PRUEBA)
	var rev2 := ConfigFile.new()
	rev2.load(PRUEBA)
	check.call("al guardar queda la revisión nueva de las teclas (%s)" % str(rev2.get_value("controles", "teclas_rev", 1)), int(rev2.get_value("controles", "teclas_rev", 1)) == int(Teclas.cfg().get("rev", 1)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRUEBA))
	Teclas.de_fabrica()
	Opciones.restablecer()
	check.call("de fábrica: las tropas sanas que pelean no muestran barra", not Opciones.barras_pelea)
	Opciones.barras_pelea = true
	Opciones.guardar(PRUEBA)
	Opciones.restablecer()
	Opciones.cargar(PRUEBA)
	check.call("se recupera «barras de las tropas sanas al pelear»", Opciones.barras_pelea)
	# --- proceso/101 --- indicadores sutiles de fábrica; «marcados» se guarda y los hace más fuertes
	Opciones.restablecer()
	check.call("de fábrica: indicadores sutiles (sin «marcados»)", not Opciones.indicadores_marcados)
	var a_sutil := Indicadores.alfa(0.5)
	var w_sutil := Indicadores.ancho(0.05)
	Opciones.indicadores_marcados = true
	check.call("«Indicadores marcados» sube el alfa y el ancho (%.2f → %.2f, %.3f → %.3f)" % [a_sutil, Indicadores.alfa(0.5), w_sutil, Indicadores.ancho(0.05)], Indicadores.alfa(0.5) > a_sutil and Indicadores.ancho(0.05) > w_sutil)
	Opciones.guardar(PRUEBA)
	Opciones.restablecer()
	Opciones.cargar(PRUEBA)
	check.call("se recupera «Indicadores marcados»", Opciones.indicadores_marcados)
	Opciones.restablecer()
	Teclas.de_fabrica()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRUEBA))
	# --- fin veterano ronda 5 ---

	# --- ronda 6 --- la primera victoria contra la IA queda guardada (y «Restablecer» no la borra)
	Opciones.victorias = {}
	var r1: Array = Opciones.registrar_victoria("facil", PRUEBA)
	check.call("la primera victoria contra la IA es la primera (y la primera en Fácil)", r1 == [true, true])
	Opciones.victorias = {}
	Opciones.restablecer()
	Opciones.cargar(PRUEBA)
	check.call("se recupera la victoria contra la Fácil (%s)" % str(Opciones.victorias), int(Opciones.victorias.get("facil", 0)) == 1)
	var r2: Array = Opciones.registrar_victoria("facil", PRUEBA)
	check.call("la segunda en Fácil ya no es la primera", r2 == [false, false] and int(Opciones.victorias.get("facil", 0)) == 2)
	var r3: Array = Opciones.registrar_victoria("normal", PRUEBA)
	check.call("la primera en Normal es primera en esa dificultad, no contra la IA", r3 == [false, true])
	Opciones.restablecer()
	check.call("restablecer no borra las victorias", int(Opciones.victorias.get("normal", 0)) == 1)
	Opciones.victorias = {}
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PRUEBA))
	# --- fin ronda 6 ---

	# Escala automática: 1,0 a 1080p, ×2 a 4K, 0,85 como piso a 1366×768.
	Opciones.escala = 0.0
	check.call("automática a 1920×1080 = 1,0", is_equal_approx(Opciones.factor(Vector2(1920, 1080)), 1.0))
	check.call("automática a 3840×2160 = 2,0", is_equal_approx(Opciones.factor(Vector2(3840, 2160)), 2.0))
	check.call("automática a 1366×768 = 0,85 (%d %%)" % Opciones.auto_pct(Vector2(1366, 768)), is_equal_approx(Opciones.factor(Vector2(1366, 768)), 0.85))
	check.call("150 % a 1366×768 deja al menos 1280×720 lógicos", Vector2(1366, 768).x / Opciones.factor(Vector2(1366, 768), 1.5) >= 1280.0 - 0.5)
	var chica := Vector2(1024, 600)
	var logico := chica / Opciones.factor(chica)
	check.call("la automática deja al menos 1280×720 lógicos en 1024×600 (%d×%d)" % [logico.x, logico.y], logico.x >= 1279.5 and logico.y >= 719.5)
	print("OPCIONES: ", "OK" if fallas.is_empty() else "FALLO (%d)" % fallas.size())
	quit(0 if fallas.is_empty() else 1)


## Al salir se sueltan las partidas creadas (ciclos de referencias; proceso/24, paso 6e).
func _finalize() -> void:
	Sim.soltar_todas()

class_name Construccion
extends RefCounted
## --- construcción como AoE4 --- (proceso/80-menu-y-construccion) El modo de construir: material
## del plano (edificio fantasma), colores de válido y no válido y la configuración de la cuadrícula,
## la huella, las obras planeadas y la barra de avance. Solo imagen; los valores salen de
## data/interfaz.json → construccion.

static var _cfg: Dictionary = {}
static var _shader: Shader = null


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var all: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
		_cfg = (all as Dictionary).get("construccion", {}) if all is Dictionary else {}
		if _cfg.is_empty():
			_cfg = {"_vacio": true}
	return _cfg


static func num(k: String, d: float) -> float:
	return float(cfg().get(k, d))


static func color(k: String, d: String, a := 1.0) -> Color:
	return Color(Color(str(cfg().get(k, d))), a)


## Material del plano: un ShaderMaterial nuevo (cada fantasma del trazo del muro tiene el suyo).
static func material() -> ShaderMaterial:
	if _shader == null:
		_shader = load("res://src/game/shaders/plano.gdshader") as Shader
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("filo", color("filo", "fff2c4"))
	m.set_shader_parameter("rayas", num("rayas_por_casilla", 2.5))
	m.set_shader_parameter("vel", num("rayas_vel", 0.35))
	pintar(m, "ok")
	return m


## Estado del plano: "ok" (azafrán), "no" (bermellón) o "puerta" (el acento de la interfaz).
static func pintar(m: Material, estado: String) -> void:
	if not (m is ShaderMaterial):
		return
	var c := color("valido", "f2c14e")
	if estado == "no":
		c = color("invalido", "e8432e")
	elif estado == "puerta":
		c = Color("e3b23c").lightened(0.25)
	var sm := m as ShaderMaterial
	sm.set_shader_parameter("color", c)
	# --- proceso/101 --- holograma claro; con «Indicadores marcados», más cuerpo
	sm.set_shader_parameter("alfa_relleno", Indicadores.alfa(num("alfa_relleno", 0.22)))
	sm.set_shader_parameter("alfa_filo", Indicadores.alfa(num("alfa_filo", 0.95)))
	sm.set_shader_parameter("alfa_lineas", Indicadores.alfa(num("lineas_alfa", 0.3)))
	sm.set_shader_parameter("alfa_trama", Indicadores.alfa(num("trama_alfa", 0.22)))

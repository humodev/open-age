class_name Indicadores
extends RefCounted
## --- proceso/101 --- Los indicadores en el mundo (aros, líneas de órdenes, alcances, cuadrícula,
## huellas, marcas de clic y de asedio): claros pero sin invadir la escena. Lee data/interfaz.json →
## indicadores y aplica la opción «Indicadores marcados» (Opciones.indicadores_marcados): más alfa, más
## ancho, más halo y colores menos mezclados con el suelo. Solo imagen.

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var all: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
		_cfg = (all as Dictionary).get("indicadores", {}) if all is Dictionary else {}
		if _cfg.is_empty():
			_cfg = {"_vacio": true}
	return _cfg


## Una sección (aro, foco, ordenes, alcance…).
static func sec(k: String) -> Dictionary:
	return cfg().get(k, {})


static func marcados() -> bool:
	return Opciones.indicadores_marcados


static func _k(clave: String) -> float:
	if not marcados():
		return 1.0
	return float((cfg().get("marcados", {}) as Dictionary).get(clave, 1.0))


## Alfa de un indicador (más fuerte con «Indicadores marcados»).
static func alfa(a: float) -> float:
	return clampf(a * _k("alfa_k"), 0.0, 1.0)


## Ancho de un trazo en casillas.
static func ancho(w: float) -> float:
	return w * _k("ancho_k")


## Alfa del halo oscuro de los trazos.
static func halo_alfa(a: float) -> float:
	return clampf(a * _k("halo_k"), 0.0, 1.0)


## Valor de una sección: `sec(s)[k]` como número.
static func num(s: String, k: String, d: float) -> float:
	return float(sec(s).get(k, d))


## Color de una sección (hex sin #, o "" para el de respaldo).
static func col(s: String, k: String, d: Color) -> Color:
	var v := str(sec(s).get(k, ""))
	return Color(v) if v != "" else d


## El color llevado hacia el tono de la escena (`neutro`): sin primarios saturados en el suelo. Lo
## importante (el enemigo, el blanco, lo que no se puede) se mezcla menos (`alerta`).
static func tono(c: Color, alerta := false) -> Color:
	var m := float(cfg().get("mezcla_alerta" if alerta else "mezcla", 0.0)) * _k("mezcla_k")
	var n := Color(str(cfg().get("neutro", "d9ccb0")))
	var out := c.lerp(n, clampf(m, 0.0, 1.0))
	out.a = c.a
	return out


## Parámetros del pincel para un ShaderMaterial de tinta_suelo.gdshader o ring.gdshader.
static func pincel(m: ShaderMaterial) -> void:
	var t: Dictionary = sec("tinta")
	m.set_shader_parameter("halo", Color(str(t.get("halo", "2a2218"))))
	m.set_shader_parameter("halo_alfa", halo_alfa(float(t.get("halo_alfa", 0.22))))
	m.set_shader_parameter("pincel", float(t.get("pincel", 0.35)))
	m.set_shader_parameter("pincel_frec", float(t.get("pincel_frec", 1.7)))
	m.set_shader_parameter("rugosidad", float(t.get("rugosidad", 0.35)))
	m.set_shader_parameter("sesgo", float(t.get("sesgo", 0.18)))

class_name Palette
extends RefCounted
## Paleta de maqueta (docs/07-arte-y-ui.md).

const GROUND_A := Color("56653c")
const GROUND_B := Color("75834c")
const DIRT := Color("9c8f6c")
const CLAY := Color("eee7da")
const CLAY_SHADE := Color("d6ccb9")
const CLAY_DARK := Color("b8ab93")
const ROOF := Color("a9927a")
const WOOD_BEAM := Color("8c7258")
const FOLIAGE := Color("3f6a3c")
const FOLIAGE_2 := Color("4f7b45")
const TRUNK := Color("7a5c43")
const STONE := Color("a39e94")
const STONE_DARK := Color("86817a")
const WEALTH := Color("e8b530")
const WEALTH_ROCK := Color("b7a689")
const BUSH := Color("47703c")
const BERRY := Color("c43d45")
const FIELD_A := Color("a9a066")
const FIELD_B := Color("7f8a4a")

# --- paleta --- (segunda tanda de interfaz: colores aptos para daltonismo)
# Los colores de equipo, de recursos y de vida dependen del modo de color elegido en
# Opciones. Son variables estáticas: se leen igual que antes (Palette.TEAM[i],
# Palette.RES["madera"]) y cambian con Palette.aplicar(modo). Las distancias entre
# colores se miden en tests/test_paleta.gd.
static var TEAM: Array[Color] = [Color("336ccb"), Color("ff0000"), Color("7f00ff"), Color("7c3f8c"), Color("ff66ff"), Color("446600"), Color("3189c4"), Color("b64e9b")]
static var TEAM_NAMES: Array[String] = ["Azul", "Rojo", "Violeta", "Ciruela", "Rosa", "Oliva", "Celeste", "Magenta"]
# --- fin paleta ---

# --- menú colorido --- (proceso/80) Los colores de la interfaz son variables: el tema «oscuro»
# (el de siempre, papel de tierra y letra clara) o el «claro» (algodón y tinta, el del menú; y el
# HUD si hud_estilo.tema_hud lo pide). Los valores salen de data/interfaz.json → temas.
static var UI_BG := Color(0.075, 0.08, 0.09, 0.9)
static var UI_BG_2 := Color(0.11, 0.115, 0.125, 0.95)
static var UI_LINE := Color(1, 1, 1, 0.07)
static var UI_TEXT := Color("ece8e1")
static var UI_DIM := Color("9a958c")
static var UI_ACCENT := Color("e3b23c")
## Ni ganar ni perder: "Empate" y "Fin de la partida" (jugador nuevo, ronda 3: el empate en el
## naranja de la derrota parecía una derrota). Frío, lejos del dorado y del naranja (tests/test_paleta.gd).
static var UI_NEUTRAL := Color("9fc3e6")
# --- paleta ---
static var UI_BAD := Color("ff5a26")
static var UI_GOOD := Color("85f2c4")
## Tema de la interfaz en uso: "oscuro" o "claro" (proceso/80).
static var tema_actual := "oscuro"
## Texto sobre un color fuerte (botón primario, cinta): blanco en los dos temas.
static var UI_SOBRE := Color("fffaf0")

static var RES: Dictionary = {
	"alimento": Color("bf4a6c"),
	"madera": Color("46bf5a"),
	"piedra": Color("bacad1"),
	"riqueza": Color("e8d317"),
}
# --- fin paleta ---
const RES_NAMES: Dictionary = {
	"alimento": "Alimento",
	"madera": "Madera",
	"piedra": "Piedra",
	"riqueza": "Riqueza",
}


static func team(pid: int) -> Color:
	if pid < 0 or equipo_neutro:
		return Color("c8c2b4")
	# --- paleta --- modo "yo, aliados y rivales": el color dice el bando, no el jugador
	if modo == "relativa":
		if pid == local:
			return RELATIVA["yo"]
		if es_aliado.is_valid() and es_aliado.call(local, pid):
			return RELATIVA["aliado"]
		return RELATIVA["rival"]
	# --- fin paleta ---
	return TEAM[color_idx(pid) % TEAM.size()]


# --- partida a medida --- color elegido por jugador (índice de TEAM); vacío = el de siempre.
## Lo fija main.gd al armar la partida; no es estado de la simulación.
static var colores: Array = []
## --- proceso/118 --- `--equipo_neutro`: todos los equipos con el color de los neutrales (las hojas
## de lectura de la gramática de siluetas, que no pueden apoyarse en el color). Solo imagen.
static var equipo_neutro := false


## Índice de color de un jugador: el elegido en la partida a medida o su número.
static func color_idx(pid: int) -> int:
	if pid >= 0 and pid < colores.size() and int(colores[pid]) >= 0:
		return int(colores[pid])
	return pid
# --- fin partida a medida ---


# --- paleta ---
## Modos de color. Los equipos 1 a 4 se distinguen entre sí y de los cuatro recursos
## en las cuatro visiones (normal, deuteranopía, protanopía y tritanopía); los modos
## para cada tipo de daltonismo eligen los equipos 5 a 8 para esa visión. Los recursos
## y la vida son los mismos en todos los modos: ya se distinguen en las cuatro.
const MODOS: Dictionary = {
	"normal": {
		"nombre": "Segura (por defecto)",
		"equipos": ["336ccb", "ff0000", "7f00ff", "7c3f8c", "ff66ff", "446600", "3189c4", "b64e9b"],
		"nombres": ["Azul", "Rojo", "Violeta", "Ciruela", "Rosa", "Oliva", "Celeste", "Magenta"],
	},
	"deuteranopia": {
		"nombre": "Deuteranopía (verde)",
		"equipos": ["336ccb", "ff0000", "7f00ff", "7c3f8c", "00ccff", "446600", "ee00aa", "6666ff"],
		"nombres": ["Azul", "Rojo", "Violeta", "Ciruela", "Celeste", "Oliva", "Magenta", "Lavanda"],
	},
	"protanopia": {
		"nombre": "Protanopía (rojo)",
		"equipos": ["336ccb", "ff0000", "7f00ff", "7c3f8c", "ccaaff", "ee4444", "4466ff", "ffaa88"],
		"nombres": ["Azul", "Rojo", "Violeta", "Ciruela", "Lila", "Coral", "Añil", "Salmón"],
	},
	"tritanopia": {
		"nombre": "Tritanopía (azul)",
		"equipos": ["336ccb", "ff0000", "7f00ff", "7c3f8c", "cc44ff", "888800", "446600", "ee4444"],
		"nombres": ["Azul", "Rojo", "Violeta", "Ciruela", "Orquídea", "Mostaza", "Oliva", "Coral"],
	},
	"relativa": {
		"nombre": "Yo, aliados y rivales",
		"equipos": ["336ccb", "ff0000", "7f00ff", "7c3f8c", "ff66ff", "446600", "3189c4", "b64e9b"],
		"nombres": ["Azul", "Rojo", "Violeta", "Ciruela", "Rosa", "Oliva", "Celeste", "Magenta"],
	},
}
## Colores del modo relativo: vos en azul, tus aliados en violeta, los rivales en rojo.
const RELATIVA: Dictionary = {"yo": Color("336ccb"), "aliado": Color("7f00ff"), "rival": Color("ff0000")}
const MODOS_ORDEN: Array[String] = ["normal", "deuteranopia", "protanopia", "tritanopia", "relativa"]

static var modo := "normal"
## Jugador local, para el modo relativo (lo fija main.gd al armar la partida).
static var local := 0
## (a, b) -> bool: si b es aliado de a. Lo puede fijar el modo por equipos; sin él, todos son rivales.
## Nunca una lambda: Godot 4.7.2 libera la lambda antes que las variables estáticas y al
## salir la vuelve a liberar ("double free", código 134). main.gd pasa un método con nombre
## y lo suelta en _exit_tree (proceso/24, paso 6e).
static var es_aliado := Callable()


static func aplicar(m: String) -> void:
	if not MODOS.has(m):
		m = "normal"
	modo = m
	var d: Dictionary = MODOS[m]
	var t: Array[Color] = []
	for h in d["equipos"]:
		t.append(Color(h))
	TEAM = t
	var n: Array[String] = []
	for x in d["nombres"]:
		n.append(x)
	TEAM_NAMES = n


## Nombre del color de un jugador ("Rojo"), según el modo.
static func team_name(pid: int) -> String:
	if pid < 0:
		return "Naturaleza"
	if modo == "relativa":
		return "Vos" if pid == local else ("Aliado" if es_aliado.is_valid() and es_aliado.call(local, pid) else "Rival")
	return TEAM_NAMES[color_idx(pid) % TEAM_NAMES.size()] # --- partida a medida ---
# --- fin paleta ---


# --- menú colorido --- (proceso/80)
static var _temas: Dictionary = {}


## Los temas de data/interfaz.json → temas ({"oscuro": {...}, "claro": {...}}).
static func temas() -> Dictionary:
	if _temas.is_empty():
		var all: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
		_temas = (all as Dictionary).get("temas", {}) if all is Dictionary else {}
		if _temas.is_empty():
			_temas = {"_vacio": true}
	return _temas


## Colores de la interfaz del tema `nombre` (los de la paleta: texto, atenuado, acento, bueno,
## malo, neutro, fondos y línea). Un nombre que no existe deja el oscuro.
static func tema(nombre: String) -> void:
	var t: Dictionary = temas().get(nombre, temas().get("oscuro", {}))
	if t.is_empty():
		return
	tema_actual = nombre if temas().has(nombre) else "oscuro"
	var ui: Dictionary = t.get("ui", {})
	UI_BG = Color(str(ui.get("bg", "131417e6")))
	UI_BG_2 = Color(str(ui.get("bg_2", "1c1d20f2")))
	UI_LINE = Color(str(ui.get("linea", "ffffff12")))
	UI_TEXT = Color(str(ui.get("texto", "ece8e1")))
	UI_DIM = Color(str(ui.get("atenuado", "9a958c")))
	UI_ACCENT = Color(str(ui.get("acento", "e3b23c")))
	UI_NEUTRAL = Color(str(ui.get("neutro", "9fc3e6")))
	UI_BAD = Color(str(ui.get("malo", "ff5a26")))
	UI_GOOD = Color(str(ui.get("bueno", "85f2c4")))
	UI_SOBRE = Color(str(ui.get("sobre_color", "fffaf0")))


static func claro() -> bool:
	return tema_actual == "claro"


## Velo de luz sobre un fondo: blanco con alfa en el tema oscuro, tinta con alfa en el claro
## (los botones y pistas que antes eran Color(1, 1, 1, a)).
static func velo(a: float) -> Color:
	return Color(UI_TEXT, a * 1.3) if claro() else Color(1, 1, 1, a)


## --- proceso 91 --- (C-133 b) Fondos del HUD que eran fijos y oscuros. Con el tema claro pasan al
## papel: `fondo_hud` (paneles chicos, ayudas, la Guía), `pastilla` (la letra de la tecla, cuántos
## en la cola, lo que falta: un papel más claro con tinta encima), `sombra` (oscurecer: bloqueado,
## contorno de un ícono sobre el mapa) y `tinta_sobre` para escribir sobre `pastilla`.
const PAPEL_PASTILLA := Color("fffaf0")
const FONDO_OSCURO := Color(0.06, 0.065, 0.075)


static func fondo_hud(a: float) -> Color:
	return Color(Color("f8f0df"), minf(1.0, a + 0.02)) if claro() else Color(FONDO_OSCURO, a)


static func pastilla(a: float) -> Color:
	return Color(PAPEL_PASTILLA, minf(1.0, a + 0.32)) if claro() else Color(0, 0, 0, a)


static func sombra(a: float) -> Color:
	return Color(Color("3a2a1a"), a * 0.42) if claro() else Color(0, 0, 0, a)


## Un color (de recurso, de estado) para escribir sobre el papel: en el claro, oscurecido hasta
## 4,5:1 sobre el algodón; en el oscuro, tal cual.
static func legible(c: Color) -> Color:
	if not claro():
		return c
	var t := Color(c, 1.0)
	for i in 10:
		var l := 0.2126 * _lin(t.r) + 0.7152 * _lin(t.g) + 0.0722 * _lin(t.b)
		if l <= 0.1:
			break
		t = t.darkened(0.15)
	return Color(t, c.a)


static func _lin(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)


## Borde fino de un recuadro (antes, blanco con alfa): tinta con alfa en el claro.
static func filete(a: float) -> Color:
	return Color(Color("3a2a1a"), minf(1.0, a * 2.6)) if claro() else Color(1, 1, 1, a)


## Texto de un botón bajo el ratón: blanco en el oscuro, la tinta en el claro.
static func hover_texto() -> Color:
	return Color("140f1c") if claro() else Color.WHITE
# --- fin menú colorido ---

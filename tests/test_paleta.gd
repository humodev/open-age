extends SceneTree
## Paleta apta para daltonismo (docs/diseno/interfaz/00-auditoria.md, P2 y sección 5).
##
## Mide la distancia de color ΔE (CIELAB, CIE76, la misma de la auditoría) entre
## equipos, recursos y vida, en visión normal y con deuteranopía, protanopía y
## tritanopía simuladas (matrices de Machado, Oliveira y Fernandes 2009, severidad
## total). También mide el contraste WCAG de los textos y estados de la interfaz.
##
## Umbrales (auditoría, sección 5): 20 entre equipos y 25 entre equipo y recurso.
##   godot --headless --path . -s tests/test_paleta.gd

const VISIONES := {
	"normal": [],
	"deuteranopia": [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]],
	"protanopia": [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
	"tritanopia": [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]],
}
const EQUIPO_EQUIPO := 20.0
const EQUIPO_RECURSO := 25.0
const RECURSO_RECURSO := 25.0
## Equipos 5 a 8: solo se miden en visión normal y en la del modo (con la segura, deuteranopía,
## la más común), con un margen algo menor: con ocho colores no alcanza el espacio para más.
const EXTRA_EQUIPO := 18.0
const EXTRA_RECURSO := 22.0
const VIDA := 40.0
const CONTRASTE_TEXTO := 4.5
## --- legibilidad (proceso/77) --- La tela natural y la armadura de la gente (data/arte_animaciones.json
## → legibilidad) no se confunden con el color de ningún equipo, y la faja apagada del aldeano
## sigue distinguiendo a los equipos 1 a 4 entre sí.
const TELA_EQUIPO := 18.0
const TELA_EQUIPO_EXTRA := 14.0
const FAJA_FAJA := 15.0
## --- proceso/101 --- Indicadores en el mundo (data/interfaz.json → indicadores): lo que tiene que
## distinguirse entre sí (mover / atacar / ataque en movimiento; válido / no se puede; propio / enemigo)
## y la tinta puesta con su alfa sobre suelos claros y oscuros de los biomas (muestras de las capturas
## de proceso/101: pasto del llano, tierra clara, altiplano seco, selva, sombra).
const IND_ENTRE := 20.0
const IND_SUELO := 10.0
const SUELOS := ["655e4b", "766555", "9e8c6a", "4f4732", "555237", "3a3a24"]
## Fondo de una casilla de la grilla (panel UI_BG + 7,5 % de blanco, sobre el mapa oscuro).
const FONDO := Color("26282b")

var _fallas: Array[String] = []
var _peor := {}


func _init() -> void:
	for modo in Palette.MODOS_ORDEN:
		Palette.aplicar(modo)
		_medir_modo(modo)
	Palette.aplicar("normal")
	_medir_relativa()
	_medir_vida_y_contraste()
	_medir_texturas()
	_medir_legibilidad()
	_medir_tema_claro() # --- menú colorido --- (proceso/80)
	_medir_hud_claro() # --- proceso 91 --- (C-133 b) el HUD claro, de fábrica
	_medir_indicadores() # --- proceso/101 --- los indicadores en el mundo, sutiles y marcados
	_medir_categorias() # --- proceso/106 --- la grilla por categoría, como el AoE4
	print("Peor caso de cada regla (ΔE, o contraste para los textos):")
	var claves := _peor.keys()
	claves.sort()
	for k in claves:
		print("  %-52s %5.1f  (%s)" % [k, _peor[k][0], _peor[k][1]])
	for f in _fallas:
		print("FALLO ", f)
	print("PALETA: ", "OK" if _fallas.is_empty() else "FALLO (%d)" % _fallas.size())
	quit(0 if _fallas.is_empty() else 1)


func _medir_modo(modo: String) -> void:
	if modo == "relativa":
		return
	var propia := "deuteranopia" if modo == "normal" else modo
	var res: Array = Palette.RES.values()
	var t := Palette.TEAM
	for i in t.size():
		for j in range(i + 1, t.size()):
			if j < 4:
				_exigir("%s: equipos 1-4 entre sí" % modo, t[i], t[j], VISIONES.keys(), EQUIPO_EQUIPO)
			else:
				_exigir("%s: equipos 5-8 entre sí" % modo, t[i], t[j], ["normal", propia], EXTRA_EQUIPO)
		for r in res:
			if i < 4:
				_exigir("%s: equipos 1-4 contra recursos" % modo, t[i], r, VISIONES.keys(), EQUIPO_RECURSO)
			else:
				_exigir("%s: equipos 5-8 contra recursos" % modo, t[i], r, ["normal", propia], EXTRA_RECURSO)
	for i in res.size():
		for j in range(i + 1, res.size()):
			_exigir("recursos entre sí", res[i], res[j], VISIONES.keys(), RECURSO_RECURSO)


## --- legibilidad (proceso/77) --- Telas, armaduras y piezas de color fijo contra los equipos, en
## los cinco modos; y la faja del aldeano (el color del equipo con su saturación) entre equipos.
func _medir_legibilidad() -> void:
	var lg: Dictionary = AldeanoAnimado.cfg().get("legibilidad", {})
	if not lg.get("activo", false):
		return
	var telas: Array[Color] = []
	var juntar := func(d: Dictionary, f: Callable) -> void:
		if d.has("tela"):
			telas.append(Color(str(d["tela"])))
		if d.get("armadura", {}).has("color"):
			telas.append(Color(str(d["armadura"]["color"])))
		for pz: Dictionary in d.get("piezas", []):
			if str(pz.get("color", "equipo")) != "equipo":
				telas.append(Color(str(pz["color"])))
		for k in d:
			if d[k] is Dictionary and k != "armadura" and k != "equipo" and k != "equipo2":
				f.call(d[k], f)
	juntar.call(lg.get("aldeanos", {}), juntar)
	juntar.call(lg.get("soldados", {}), juntar)
	var sat := float(lg.get("aldeanos", {}).get("_", {}).get("equipo", {}).get("sat", 1.0))
	for modo in Palette.MODOS_ORDEN:
		if modo == "relativa":
			continue
		Palette.aplicar(modo)
		var propia := "deuteranopia" if modo == "normal" else modo
		var t := Palette.TEAM
		# Como los equipos 5 a 8: en visión normal y en la del modo (la segura, con deuteranopía);
		# en los modos para daltonismo, la tela va más gris (AldeanoAnimado.tela_modo).
		for i in t.size():
			for c0 in telas:
				var c := AldeanoAnimado.tela_modo(c0, modo)
				if i < 4:
					_exigir("%s: tela o armadura contra equipos 1-4" % modo, t[i], c, ["normal", propia], TELA_EQUIPO)
				else:
					_exigir("%s: tela o armadura contra equipos 5-8" % modo, t[i], c, ["normal", propia], TELA_EQUIPO_EXTRA)
		for i in 4:
			for j in range(i + 1, 4):
				_exigir("%s: faja del aldeano entre equipos 1-4" % modo, _apagar(t[i], sat), _apagar(t[j], sat), VISIONES.keys(), FAJA_FAJA)
	Palette.aplicar("normal")


## El color del equipo con la saturación de la faja (como equipo_3d.gdshader, eq_sat).
static func _apagar(c: Color, sat: float) -> Color:
	var g := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
	return Color(lerpf(g, c.r, sat), lerpf(g, c.g, sat), lerpf(g, c.b, sat))


func _medir_relativa() -> void:
	var c: Array = Palette.RELATIVA.values()
	for i in c.size():
		for j in range(i + 1, c.size()):
			_exigir("relativa: yo, aliados y rivales", c[i], c[j], VISIONES.keys(), EQUIPO_EQUIPO)
		for r in Palette.RES.values():
			_exigir("relativa: contra recursos", c[i], r, VISIONES.keys(), EQUIPO_RECURSO)


func _medir_vida_y_contraste() -> void:
	_exigir("vida buena contra vida mala", Palette.UI_GOOD, Palette.UI_BAD, VISIONES.keys(), VIDA)
	# Empate (neutro) contra derrota y victoria en el título de la pantalla de fin.
	_exigir("empate contra derrota", Palette.UI_NEUTRAL, Palette.UI_BAD, VISIONES.keys(), VIDA)
	_exigir("empate contra victoria", Palette.UI_NEUTRAL, Palette.UI_ACCENT, VISIONES.keys(), VIDA)
	for par in [["texto", Palette.UI_TEXT], ["texto atenuado", Palette.UI_DIM], ["no alcanza / malo", Palette.UI_BAD], ["bueno", Palette.UI_GOOD], ["acento", Palette.UI_ACCENT], ["neutro (empate)", Palette.UI_NEUTRAL]]:
		var k := contraste(par[1], FONDO)
		var nombre := "contraste WCAG de %s sobre la casilla" % par[0]
		_peor[nombre] = [k, "%.2f:1" % k]
		if k < CONTRASTE_TEXTO:
			_fallas.append("%s: %.2f:1 (mínimo %.1f)" % [nombre, k, CONTRASTE_TEXTO])


## --- interfaz pintada --- (proceso/68) El papel de los paneles y los botones van debajo del texto:
## ninguno puede ser más claro que el FONDO (salvo el 0,5 % más claro: motas sueltas, que no tapan
## un trazo). Con eso, todos los contrastes de arriba valen también sobre las texturas. La marca de
## agua se mide puesta sobre el papel con su alfa.
func _medir_texturas() -> void:
	var path := "res://data/interfaz.json"
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var pc: Dictionary = (all.get("hud_estilo", {}) as Dictionary).get("pintado", {})
	if not bool(pc.get("activo", false)):
		return
	var tope := luminancia(FONDO)
	var rutas: Array = [str(pc["superficie"])]
	for e in ["normal", "hover", "pressed", "disabled"]:
		rutas.append(str((pc["boton"] as Dictionary)[e]))
	var papel := _lum_media(str(pc["superficie"]))
	for r: String in rutas:
		var p := _percentil(r, 0.995, 0 if r == str(pc["superficie"]) else int((pc["boton"] as Dictionary).get("margen", 12)))
		var nombre := "luminancia de la textura %s (p99,5) contra el FONDO" % r.get_file()
		_peor[nombre] = [p, "%.4f (tope %.4f)" % [p, tope]]
		if p > tope:
			_fallas.append("%s: %.4f > %.4f" % [nombre, p, tope])
	var carpeta := str(pc.get("carpeta", "res://assets/ui/hud"))
	var alfa := float(pc.get("marca_alfa", 0.85))
	for civ: String in (pc.get("pueblos", {}) as Dictionary):
		var r := "%s/%s/marca.webp" % [carpeta, civ]
		if not FileAccess.file_exists(r):
			continue
		var img := Image.load_from_file(ProjectSettings.globalize_path(r))
		img.convert(Image.FORMAT_RGBA8)
		var peor := 0.0
		for y in range(0, img.get_height(), 2):
			for x in range(0, img.get_width(), 2):
				var c := img.get_pixel(x, y)
				var a := c.a * alfa
				var l := luminancia(Color(c.r, c.g, c.b)) * a + papel * (1.0 - a)
				peor = maxf(peor, l)
		var nombre := "marca de agua de %s sobre el papel" % civ
		_peor[nombre] = [peor, "%.4f (tope %.4f)" % [peor, tope]]
		if peor > tope:
			_fallas.append("%s: %.4f > %.4f" % [nombre, peor, tope])


## --- menú colorido --- (proceso/80) El tema claro: la tinta (texto, atenuado, acento, bueno, malo y
## neutro) sobre el papel más oscuro que puede quedar (menu_colorido.papel.papel_min) y sobre el fondo
## del tema; bueno contra malo y neutro contra malo y acento como en el oscuro; el blanco de los
## botones de color sobre cada color (primarios, destacado); y ninguna textura clara (papel y botones)
## más oscura que papel_min, salvo el 0,5 % más oscuro (motas y el filete del botón, sin texto encima).
func _medir_tema_claro() -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
	var mc: Dictionary = all.get("menu_colorido", {})
	if mc.is_empty() or not (all.get("temas", {}) as Dictionary).has("claro"):
		return
	Palette.tema("claro")
	var papel_min := Color(str(mc["papel"]["papel_min"]))
	var fondos := [["papel más oscuro", papel_min], ["fondo del tema", Color(Palette.UI_BG, 1.0)]]
	for f: Array in fondos:
		for par in [["texto", Palette.UI_TEXT], ["texto atenuado", Palette.UI_DIM], ["no alcanza / malo", Palette.UI_BAD], ["bueno", Palette.UI_GOOD], ["acento", Palette.UI_ACCENT], ["neutro (empate)", Palette.UI_NEUTRAL]]:
			var k := contraste(par[1], f[1])
			var nombre := "claro: contraste WCAG de %s sobre el %s" % [par[0], f[0]]
			_peor[nombre] = [k, "%.2f:1" % k]
			if k < CONTRASTE_TEXTO:
				_fallas.append("%s: %.2f:1 (mínimo %.1f)" % [nombre, k, CONTRASTE_TEXTO])
	_exigir("claro: vida buena contra vida mala", Palette.UI_GOOD, Palette.UI_BAD, VISIONES.keys(), VIDA)
	_exigir("claro: empate contra derrota", Palette.UI_NEUTRAL, Palette.UI_BAD, VISIONES.keys(), VIDA)
	_exigir("claro: empate contra victoria", Palette.UI_NEUTRAL, Palette.UI_ACCENT, VISIONES.keys(), VIDA)
	var colores: Array = []
	for d: Dictionary in mc.get("primarios", []):
		colores.append([str(d["texto"]), Color(str(d["color"]))])
	colores.append(["destacado", Color(str(mc.get("destacado", {}).get("color", "c47a1c")))])
	for c: Array in colores:
		# El botón con el ratón encima se aclara un 10 % (MenuColorido.EstiloTejido): se mide ese.
		var k := minf(contraste(Palette.UI_SOBRE, c[1]), contraste(Palette.UI_SOBRE, (c[1] as Color).lightened(0.1)))
		var nombre := "claro: contraste del blanco sobre el botón «%s»" % c[0]
		_peor[nombre] = [k, "%.2f:1" % k]
		if k < CONTRASTE_TEXTO:
			_fallas.append("%s: %.2f:1 (mínimo %.1f)" % [nombre, k, CONTRASTE_TEXTO])
	var piso := luminancia(papel_min)
	var rutas: Array = ["res://assets/ui/menu/superficie_clara.webp"]
	for e in ["normal", "hover", "pressed", "disabled"]:
		rutas.append("res://assets/ui/menu/boton_claro_%s.png" % e)
	for r: String in rutas:
		if not FileAccess.file_exists(r):
			_fallas.append("falta %s" % r)
			continue
		var p := _percentil(r, 0.005, 0 if r.ends_with(".webp") else 12)
		var nombre := "claro: luminancia de %s (p0,5) contra papel_min" % r.get_file()
		_peor[nombre] = [p, "%.4f (piso %.4f)" % [p, piso]]
		if p < piso * 0.97:
			_fallas.append("%s: %.4f < %.4f" % [nombre, p, piso])
	Palette.tema("oscuro")


## --- proceso 91 --- (C-133 b) El HUD claro, ahora el de fábrica, en los cinco modos de color: los
## estados de las casillas (data/iconos.json → estados_claro), el texto de las edades (texto_claro),
## los recursos escritos (Palette.legible) y la tinta sobre las pastillas, todos a 4,5:1 sobre el
## papel más oscuro; la letra de la tecla y lo bloqueado (glifo y nombre sobre el gris de tinta);
## los estados que conviven en la grilla separados en las cuatro visiones; las edades vecinas
## separadas entre sí; y los equipos 1 a 4 contra el papel.
func _medir_hud_claro() -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/interfaz.json"))
	var papel_min := Color(str(all.get("menu_colorido", {}).get("papel", {}).get("papel_min", "e2d3b6")))
	var ic: Dictionary = Iconos.cfg()
	for modo in Palette.MODOS_ORDEN:
		Palette.aplicar(modo)
		Palette.tema("claro")
		var pre := "HUD claro (%s): " % modo
		var textos: Array = []
		for k: String in (ic.get("estados_claro", {}) as Dictionary):
			if not k.begins_with("_"):
				textos.append(["estado «%s»" % k, Iconos.color_estado(k, Color.BLACK)])
		for a in range(1, 5):
			textos.append(["texto de la edad %d" % a, Iconos.texto_edad(a)])
		for k: String in Palette.RES:
			textos.append(["recurso escrito «%s»" % k, Palette.legible(Palette.RES[k])])
		var chip := papel_min.blend(Palette.pastilla(0.62))
		var bloqueo := papel_min.blend(EstadoCasilla.fondo_bloqueo())
		var pares: Array = []
		for t: Array in textos:
			pares.append([t[0] + " sobre el papel más oscuro", t[1], papel_min, CONTRASTE_TEXTO])
		pares.append(["tinta sobre la pastilla (letra de la tecla, cola, lo que falta)", Palette.UI_TEXT, chip, CONTRASTE_TEXTO])
		pares.append(["número del recurso que falta sobre la pastilla", EstadoCasilla._texto_recurso(Palette.RES["madera"]), chip, CONTRASTE_TEXTO])
		pares.append(["nombre atenuado de lo bloqueado", EstadoCasilla._dim(), bloqueo, CONTRASTE_TEXTO])
		pares.append(["glifo de lo bloqueado (no es texto: 3:1)", EstadoCasilla.glifo_bloqueo(), bloqueo, 3.0])
		for p: Array in pares:
			var k := contraste(p[1], p[2])
			var nombre: String = "HUD claro: " + p[0]
			if not _peor.has(nombre) or k < _peor[nombre][0]:
				_peor[nombre] = [k, "%.2f:1 en %s" % [k, modo]]
			if k < float(p[3]):
				_fallas.append("%s%s: %.2f:1 (mínimo %.1f)" % [pre, p[0], k, p[3]])
		var hecho := Iconos.color_estado("hecho", Palette.UI_GOOD)
		var bloquea := Iconos.color_estado("bloquea", Palette.UI_BAD)
		var falta := Iconos.color_estado("falta", Palette.UI_ACCENT)
		var tope := Iconos.color_estado("tope", Palette.UI_NEUTRAL)
		_exigir("HUD claro: hecho contra bloquea", hecho, bloquea, VISIONES.keys(), VIDA)
		_exigir("HUD claro: tope contra bloquea", tope, bloquea, VISIONES.keys(), 25.0)
		_exigir("HUD claro: falta contra hecho", falta, hecho, VISIONES.keys(), 25.0)
		for a in range(1, 4):
			_exigir("HUD claro: texto de edades vecinas", Iconos.texto_edad(a), Iconos.texto_edad(a + 1), VISIONES.keys(), 12.0)
		if modo != "relativa":
			for i in 4:
				_exigir("HUD claro: equipos 1-4 contra el papel", Palette.TEAM[i], papel_min, VISIONES.keys(), 25.0)
	Palette.tema("oscuro")
	Palette.aplicar("normal")


## --- proceso/106 --- Casillas por categoría (data/iconos.json → categorias): los cinco fondos
## separados entre sí en las cuatro visiones (ΔE ≥ CATEGORIA) y también por luminosidad (cada uno a
## CATEGORIA_LUM o más de L* del siguiente, o ΔE ≥ 30 si están más juntos); el glifo dorado a 3:1 y el
## texto a 4,5:1 sobre cada fondo; lo bloqueado (fondo oscurecido) con su glifo a 3:1 y su texto a
## 4,5:1; y los bordes de los estados (falta, en curso, tope: los del HUD oscuro) a ΔE ≥ 25 del fondo.
## Los fondos son los mismos en los dos temas y en todos los modos de color.
const CATEGORIA := 20.0
const CATEGORIA_LUM := 4.0


func _medir_categorias() -> void:
	var cc: Dictionary = Iconos.cfg().get("categorias", {})
	var fondos: Dictionary = cc.get("fondos", {})
	if fondos.is_empty():
		_fallas.append("categorías: faltan data/iconos.json → categorias.fondos")
		return
	var glifo := Color(str(cc.get("glifo", "#f2c14e")))
	var texto := Color(str(cc.get("texto", "#fbf3e0")))
	var tenue := Color(str(cc.get("texto_tenue", "#d9ccb0")))
	var gbloq := Color(str(cc.get("glifo_bloqueado", "#b8a882")))
	var osc := float(cc.get("bloqueado_oscuro", 0.5))
	var est: Dictionary = Iconos.cfg().get("estados", {})
	var claves: Array = fondos.keys()
	for i in claves.size():
		var a := Color(str(fondos[claves[i]]))
		for j in range(i + 1, claves.size()):
			var b := Color(str(fondos[claves[j]]))
			_exigir("categorías: fondos entre sí", a, b, VISIONES.keys(), CATEGORIA)
			var dl := absf(lab(simular(a, "normal")).x - lab(simular(b, "normal")).x)
			if dl < CATEGORIA_LUM and delta_e(a, b, "normal") < 30.0:
				_fallas.append("categorías: %s y %s casi con la misma luminosidad (ΔL* %.1f)" % [claves[i], claves[j], dl])
		var bloq := a.blend(Color(0, 0, 0, osc))
		var pares := [["glifo dorado sobre «%s»" % claves[i], glifo, a, 3.0], ["texto sobre «%s»" % claves[i], texto, a, CONTRASTE_TEXTO], ["texto de lo bloqueado sobre «%s»" % claves[i], tenue, bloq, CONTRASTE_TEXTO], ["glifo de lo bloqueado sobre «%s»" % claves[i], gbloq, bloq, 3.0]]
		for p: Array in pares:
			var k := contraste(p[1], p[2])
			var nombre: String = "categorías: " + p[0]
			if not _peor.has(nombre) or k < _peor[nombre][0]:
				_peor[nombre] = [k, "%.2f:1" % k]
			if k < float(p[3]):
				_fallas.append("%s: %.2f:1 (mínimo %.1f)" % [nombre, k, p[3]])
		for e: String in ["falta", "hecho", "tope"]:
			_exigir("categorías: borde «%s» sobre el fondo" % e, Color(str(est.get(e, "#ffffff"))), a, VISIONES.keys(), 25.0)


## Luminancias de los píxeles opacos, sin los `borde` px de cada lado (el filete del botón: ahí no va texto).
func _lums(ruta: String, borde: int = 0) -> PackedFloat32Array:
	var img := Image.load_from_file(ProjectSettings.globalize_path(ruta))
	img.convert(Image.FORMAT_RGBA8)
	var out := PackedFloat32Array()
	for y in range(borde, img.get_height() - borde, 2):
		for x in range(borde, img.get_width() - borde, 2):
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				out.append(luminancia(Color(c.r, c.g, c.b)))
	return out


func _percentil(ruta: String, q: float, borde: int = 0) -> float:
	var l := _lums(ruta, borde)
	l.sort()
	return l[int(q * (l.size() - 1))]


func _lum_media(ruta: String) -> float:
	var l := _lums(ruta)
	var s := 0.0
	for v in l:
		s += v
	return s / maxf(1.0, l.size())


func _exigir(regla: String, a: Color, b: Color, visiones: Array, minimo: float) -> void:
	for v in visiones:
		var d := delta_e(a, b, v)
		if not _peor.has(regla) or d < _peor[regla][0]:
			_peor[regla] = [d, "%s / %s en %s" % [a.to_html(false), b.to_html(false), v]]
		if d < minimo:
			_fallas.append("%s: %s y %s a ΔE %.1f en %s (mínimo %.0f)" % [regla, a.to_html(false), b.to_html(false), d, v, minimo])


func _medir_indicadores() -> void:
	for marcados: bool in [false, true]:
		Opciones.indicadores_marcados = marcados
		var modo := "marcados" if marcados else "sutiles"
		var mover := Indicadores.tono(Indicadores.col("ordenes", "mover", Palette.UI_GOOD))
		var amover := Indicadores.tono(Indicadores.col("ordenes", "ataque_mover", Color("ff8a5c")), true)
		var atacar := Indicadores.col("ordenes", "atacar", Indicadores.tono(Palette.UI_BAD, true))
		var reunion := Indicadores.tono(Indicadores.col("ordenes", "reunion", Palette.UI_ACCENT))
		var valido := Construccion.color("valido", "f2c14e")
		var invalido := Construccion.color("invalido", "e8432e")
		var propio := Color(str(Overlay.mundo().get("anillo", {}).get("propio", "efe6cf")))
		var enemigo := Indicadores.tono(Palette.UI_BAD, true)
		var foco := Indicadores.col("foco", "color", Palette.UI_BAD)
		_exigir("%s: mover contra atacar" % modo, mover, atacar, VISIONES.keys(), IND_ENTRE)
		_exigir("%s: mover contra ataque en movimiento" % modo, mover, amover, VISIONES.keys(), IND_ENTRE)
		_exigir("%s: lugar válido contra no se puede" % modo, valido, invalido, VISIONES.keys(), IND_ENTRE)
		_exigir("%s: aro propio contra aro enemigo" % modo, propio, enemigo, VISIONES.keys(), IND_ENTRE)
		var a_lin := Indicadores.alfa(Indicadores.num("ordenes", "alfa", 0.85))
		var a_aro := Indicadores.alfa(float(Overlay.mundo().get("anillo", {}).get("alfa_elegido", 52)) / 100.0)
		for h: String in SUELOS:
			var g := Color(h)
			for par: Array in [["mover", mover, a_lin], ["ataque en movimiento", amover, a_lin], ["atacar", atacar, a_lin], ["reunión", reunion, a_lin], ["aro propio", propio, a_aro], ["aro enemigo", enemigo, a_aro], ["blanco", foco, Indicadores.alfa(Indicadores.num("foco", "alfa", 0.6))]]:
				_exigir("%s: %s sobre el suelo" % [modo, par[0]], g, g.lerp(par[1], par[2]), VISIONES.keys(), IND_SUELO)
	Opciones.indicadores_marcados = false


# ---------------------------------------------------------------- Color

static func _lineal(c: float) -> float:
	return c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)


static func simular(c: Color, vision: String) -> Vector3:
	var v := Vector3(_lineal(c.r), _lineal(c.g), _lineal(c.b))
	var m: Array = VISIONES[vision]
	if m.is_empty():
		return v
	var o := Vector3.ZERO
	for i in 3:
		var row: Array = m[i]
		o[i] = clampf(row[0] * v.x + row[1] * v.y + row[2] * v.z, 0.0, 1.0)
	return o


static func lab(rgb: Vector3) -> Vector3:
	var x := (0.4124 * rgb.x + 0.3576 * rgb.y + 0.1805 * rgb.z) / 0.95047
	var y := 0.2126 * rgb.x + 0.7152 * rgb.y + 0.0722 * rgb.z
	var z := (0.0193 * rgb.x + 0.1192 * rgb.y + 0.9505 * rgb.z) / 1.08883
	var f := func(t: float) -> float: return pow(t, 1.0 / 3.0) if t > 0.008856 else 7.787 * t + 16.0 / 116.0
	var fx: float = f.call(x)
	var fy: float = f.call(y)
	var fz: float = f.call(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))


static func delta_e(a: Color, b: Color, vision: String) -> float:
	return lab(simular(a, vision)).distance_to(lab(simular(b, vision)))


static func luminancia(c: Color) -> float:
	return 0.2126 * _lineal(c.r) + 0.7152 * _lineal(c.g) + 0.0722 * _lineal(c.b)


static func contraste(a: Color, b: Color) -> float:
	var la := luminancia(a)
	var lb := luminancia(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## Al salir se sueltan las partidas creadas (ciclos de referencias; proceso/24, paso 6e).
func _finalize() -> void:
	Sim.soltar_todas()

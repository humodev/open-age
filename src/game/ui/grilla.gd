class_name Grilla
extends RefCounted
## Grilla de comandos estable (docs/diseno/interfaz/00-auditoria.md, P4 y mejora 5).
##
## El aldeano no muestra sus edificios en una sola grilla: muestra dos submenús, Economía (Q) y
## Militar (W), y los hitos en Z (economía) y X (militar). Dentro de cada submenú, cada edificio
## tiene una casilla fija por función, la misma en las seis civilizaciones. La tabla vive en
## data/interfaz.json → "grilla"; acá no hay reparto automático salvo para un edificio que la
## tabla no nombre, que va a la primera casilla libre y deja un aviso en la consola.

const RAIZ := ""
const ECONOMIA := "economia"
const MILITAR := "militar"
const EDAD := "edad_" # --- proceso 91 --- paneles por edad: "edad_1" … "edad_4"
## --- proceso/127 --- Si un panel de edad no alcanza (12 casillas), V abre «Más» ("edad_1_mas")
## con lo que no entró: el núcleo común (campo de tiro y establo en la I) llenó el de Etiopía.
const MAS := "_mas"
const MAS_TIPO := "@mas"
const ROMANOS := ["", "I", "II", "III", "IV"]

static var _cfg: Dictionary = {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var path := "res://data/interfaz.json"
		var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
		_cfg = all.get("grilla", {})
	return _cfg


## Casilla de un comando fijo del aldeano o de una unidad (economia, militar, detener, refugio, …).
static func fija(name: String, fallback: int) -> int:
	return int((cfg().get("fijas", {}) as Dictionary).get(name, fallback))


## Submenú al que pertenece un edificio: "economia" o "militar".
static func menu_de(dd: SimData, type: String) -> String:
	for m in [ECONOMIA, MILITAR]:
		if (cfg().get(m, {}) as Dictionary).has(type):
			return m
	var def: Dictionary = dd.edificios.get(type, {})
	for k in ["pob", "deposito", "fuente", "renta", "motor", "mercado"]:
		if def.has(k):
			return ECONOMIA
	if def.has("produce") or def.has("flechas") or def.get("linea", false):
		return MILITAR
	return ECONOMIA


## Edificios de un submenú para la civilización: {casilla: tipo}. Los hitos no van acá.
static func edificios(dd: SimData, menu: String, pagina := 0) -> Dictionary:
	var table: Dictionary = cfg().get(menu, {})
	var out := {}
	var pending: Array[String] = []
	# Primero los de casilla fija y después los de lista, para que una lista no ocupe una casilla fija.
	var mine: Array[String] = []
	for type: String in dd.unidades["aldeano"].get("construye", []):
		if dd.edificios.has(type) and not dd.is_hito(type) and not dd.edificios[type].get("maravilla", false) and menu_de(dd, type) == menu: # --- paso 7 --- la maravilla va en la raíz
			mine.append(type)
	mine.sort_custom(func(a: String, b: String) -> bool: return not (table.get(a, -1) is Array) and table.get(b, -1) is Array)
	var fuera := _a_mas(mine, 11, 11) # --- proceso/127 --- más de 11: la página «Más» (V)
	for type: String in mine:
		# Una casilla fija, o una lista de casillas en orden de preferencia (la primera libre).
		var want: Variant = table.get(type, -1)
		var slots: Array = want if want is Array else [want]
		var placed := false
		for sl: Variant in slots:
			var slot := int(sl)
			if slot >= 0 and not out.has(slot):
				out[slot] = type
				placed = true
				break
		if not placed:
			pending.append(type)
	var back := fija("volver", 11)
	for type in pending:
		for slot in 12:
			if not out.has(slot) and slot != back:
				out[slot] = type
				break
		if not out.values().has(type):
			push_warning("Grilla: '%s' no tiene casilla en data/interfaz.json → grilla.%s" % [type, menu])
	return _pagina(out, fuera, pagina)


## --- proceso/127 --- Si `mine` no entra en `limite` casillas, saca primero los de grilla.a_mas (la
## puerta, la puerta de piedra, el puesto de vigía: también se ponen desde el trazo del muro) y
## después los últimos, para la página «Más». Devuelve lo que sacó, en orden.
static func _a_mas(mine: Array[String], sin_mas: int, con_mas: int) -> Array[String]:
	var fuera: Array[String] = []
	if mine.size() <= sin_mas:
		return fuera
	for t: String in cfg().get("a_mas", []):
		if mine.size() <= con_mas:
			break
		if mine.has(t):
			mine.erase(t)
			fuera.append(t)
	while mine.size() > con_mas:
		fuera.append(mine.pop_back())
	return fuera


## --- proceso/127 --- La página pedida: la 0 con «Más» en V si sobró algo; la 1, lo que sobró.
static func _pagina(out: Dictionary, fuera: Array[String], pagina: int) -> Dictionary:
	if fuera.is_empty():
		return out if pagina == 0 else {}
	if pagina == 0:
		out[fija("volver", 11)] = MAS_TIPO
		return out
	var mas := {}
	for i in mini(fuera.size(), 11):
		mas[i] = fuera[i]
	if fuera.size() > 11:
		push_warning("Grilla: la página «Más» no alcanza (%d)" % fuera.size())
	return mas


# --- proceso 91 --- (C-132 b) Paneles por edad, como el AoE4.
## True si `menu` es un panel de edad ("edad_2").
static func es_edad(menu: String) -> bool:
	return menu.begins_with(EDAD)


## Edad de un panel ("edad_3" → 3); 0 si no es de edad.
static func edad_de(menu: String) -> int:
	return int(menu.trim_prefix(EDAD).trim_suffix(MAS)) if es_edad(menu) else 0


## --- proceso/127 --- True si `menu` es la página «Más» de un panel (de edad o por función).
static func es_mas(menu: String) -> bool:
	return menu.ends_with(MAS)


## Edad en la que se puede levantar un edificio (la maravilla, en la IV).
static func edad_edificio(dd: SimData, type: String) -> int:
	return clampi(int(dd.edificios.get(type, {}).get("edad_min", 4 if dd.edificios.get(type, {}).get("maravilla", false) else 1)), 1, 4)


## Edificios del panel de una edad: {casilla: tipo}. Los comunes en su casilla fija
## (grilla.por_edad); el resto, en orden (economía primero, por su casilla de la grilla por
## función). Volver queda en V si sobra lugar. Los hitos siguen en la raíz (Z y X); la maravilla
## también (C), y el controlador la suma al panel de la IV (la de la vía elegida: Controller).
static func edificios_edad(dd: SimData, age: int, pagina := 0) -> Dictionary:
	var table: Dictionary = cfg().get("por_edad", {})
	var mine: Array[String] = []
	for type: String in dd.unidades["aldeano"].get("construye", []):
		if dd.edificios.has(type) and not dd.is_hito(type) and not dd.edificios[type].get("maravilla", false) and edad_edificio(dd, type) == age and not mine.has(type):
			mine.append(type)
	var orden := func(t: String) -> int:
		var m := menu_de(dd, t)
		var fn: Variant = (cfg().get(m, {}) as Dictionary).get(t, 11)
		return (0 if m == ECONOMIA else 100) + int((fn as Array)[0] if fn is Array else fn)
	mine.sort_custom(func(a: String, b: String) -> bool: return orden.call(a) < orden.call(b))
	var back := fija("volver", 11)
	# --- proceso/127 --- Más de 12 (las 11 casillas y V): «Más» en V y el resto en su página.
	var fuera := _a_mas(mine, 12, 11)
	var out := {}
	var rest: Array[String] = []
	for type in mine:
		var want := int(table.get(type, -1))
		if want >= 0 and not out.has(want) and not (want == back and not fuera.is_empty()):
			out[want] = type
		else:
			rest.append(type)
	for type in rest:
		for slot in 12:
			if not out.has(slot) and slot != back:
				out[slot] = type
				break
		if not out.values().has(type) and not out.has(back): # once llenas: la duodécima es V
			out[back] = type
	return _pagina(out, fuera, pagina)


## --- proceso/127 --- Todos los edificios de una edad (las dos páginas), sin el botón «Más».
static func tipos_edad(dd: SimData, age: int) -> Array:
	var out: Array = []
	for pg in 2:
		for t: String in edificios_edad(dd, age, pg).values():
			if t != MAS_TIPO:
				out.append(t)
	return out


## Panel donde está un edificio en el modo actual: "edad_2", "economia" o "militar".
static func panel_de(dd: SimData, type: String) -> String:
	if Teclas.construir_por_edad:
		var a := edad_edificio(dd, type)
		if edificios_edad(dd, a, 1).values().has(type): # --- proceso/127 --- en la página «Más»
			return EDAD + str(a) + MAS
		return EDAD + str(a)
	var mf := menu_de(dd, type)
	if edificios(dd, mf, 1).values().has(type): # --- proceso/127 --- en la página «Más»
		return mf + MAS
	return mf


## Edificios de un panel cualquiera (de edad o por función).
static func edificios_panel(dd: SimData, menu: String) -> Dictionary:
	var pg := 1 if es_mas(menu) else 0
	return edificios_edad(dd, edad_de(menu), pg) if es_edad(menu) else edificios(dd, menu.trim_suffix(MAS), pg)


## Casilla de la raíz que abre un panel: Q W E R para las edades; Q y W para economía y militar.
static func casilla_panel(menu: String) -> int:
	if es_edad(menu):
		return edad_de(menu) - 1
	var m := menu.trim_suffix(MAS)
	return fija(m, 0 if m == ECONOMIA else 1)


## Nombre corto de un panel: «Edad II», «Economía», «Militar».
static func nombre_panel(menu: String) -> String:
	if es_edad(menu):
		return "Edad " + ROMANOS[edad_de(menu)] + (" (más)" if es_mas(menu) else "")
	return ("Economía" if menu.trim_suffix(MAS) == ECONOMIA else "Militar") + (" (más)" if es_mas(menu) else "")


## [casilla del panel en la raíz, panel, casilla adentro] de un edificio (casilla -1 si no está).
static func ruta(dd: SimData, type: String) -> Array:
	var menu := panel_de(dd, type)
	var slots := edificios_panel(dd, menu)
	for s in slots:
		if slots[s] == type:
			return [casilla_panel(menu), menu, int(s)]
	return [casilla_panel(menu), menu, -1]


## «Q Edad I → E» (o «Q Economía → E» con la grilla por función).
static func ruta_texto(dd: SimData, type: String) -> String:
	var r := ruta(dd, type)
	var m := "%s %s" % [Controller.etiqueta(int(r[0])), nombre_panel(r[1])]
	if es_mas(r[1]): # --- proceso/127 --- «Q Edad I → V Más → A»
		m = "%s %s → %s Más" % [Controller.etiqueta(int(r[0])), nombre_panel(String(r[1]).trim_suffix(MAS)), Controller.etiqueta(fija("volver", 11))]
	return m if int(r[2]) < 0 else "%s → %s" % [m, Controller.etiqueta(int(r[2]))]


## Renglón de ayuda del aldeano para la ayuda del HUD, Mi pueblo (F9) y la hoja de atajos.
static func ayuda_construir() -> String:
	var e := func(i: int) -> String: return Controller.etiqueta(i)
	var hitos := "%s hito de economía · %s hito militar" % [e.call(fija("hito_economia", 8)), e.call(fija("hito_militar", 9))]
	if Teclas.construir_por_edad:
		return "Aldeanos: %s %s %s %s abren los edificios de la edad I, II, III y IV, como el AoE4 (las que no llegaron, en gris; Esc vuelve) · %s" % [e.call(0), e.call(1), e.call(2), e.call(3), hitos]
	return "Aldeanos: %s economía y %s militar (submenús; Esc o %s vuelve) · %s" % [e.call(fija("economia", 0)), e.call(fija("militar", 1)), e.call(fija("volver", 11)), hitos]
# --- fin proceso 91 ---


## Casilla de cada hito de la edad siguiente: Z para el de economía, X para el militar.
## Si las dos opciones son del mismo eje (no pasa en los datos actuales), se respeta el orden.
static func hitos(dd: SimData, age: int) -> Dictionary:
	var out := {}
	if dd.hitos.is_empty():
		return out
	var opts: Array = dd.hitos[mini(age, dd.hitos.size()) - 1] if age <= dd.hitos.size() else dd.hitos[-1]
	var z := fija("hito_economia", 8)
	var x := fija("hito_militar", 9)
	for i in mini(2, opts.size()):
		var key: String = opts[i]
		var slot := x if eje(dd.edificios.get(key, {}), key) == "militar" else z
		if out.has(slot):
			slot = z if slot == x else x
		out[slot] = key
	return out


## Eje de un hito: el campo `eje` de los datos; los comunes se deducen por su clave.
static func eje(def: Dictionary, key: String) -> String:
	if def.has("eje"):
		return def["eje"]
	return "militar" if key.contains("guerra") or def.has("produce") or def.has("flechas") else "economia"


## Ícono propio de un edificio o unidad según la tabla de la interfaz (o "" si no tiene).
static func icono(type: String) -> String:
	var propio := Iconos.de_tipo(type) # --- iconos --- (proceso/28: data/iconos.json → tipos)
	if propio != "":
		return propio
	return String((cfg().get("iconos", {}) as Dictionary).get(type, ""))


## --- depósitos de comida --- Nombre común de un tipo para un pueblo (la capa sin civilización:
## "Casa", "Granero"), o vacío si el propio ya es ese o no hay común. Un almacén se nombra por lo
## que recibe en ese pueblo: el tapyi guaraní (alimento y madera) es "Granero y leñera", no la
## "Leñera" común (proceso/24, 4m). Tabla en data/interfaz.json → grilla.comunes_deposito.
static func comun(base: SimData, dd: SimData, type: String) -> String:
	var own: Dictionary = dd.def_of(type)
	# C-30 a: «los nombres en castellano y los originales». Lo propio de un pueblo con nombre en su
	# lengua lleva su nombre en castellano en los datos (`nombre_comun`), y ese manda.
	if own.has("nombre_comun"):
		return String(own["nombre_comun"]) if own["nombre_comun"] != own.get("nombre", "") else ""
	var common: Dictionary = base.def_of(type)
	var out: String = common.get("nombre", "")
	var fixed: Dictionary = cfg().get("comunes", {})
	if fixed.has(type):
		out = fixed[type]
	elif own.has("deposito") and not own.has("funcion") and not (own.get("produce", []) as Array).has("aldeano"):
		# Siempre por lo que recibe, aunque coincida con el común: el «Barrero» no decía qué guarda
		# (jugador nuevo, ronda 4); ahora es «Depósito de piedra y riqueza».
		out = String((cfg().get("comunes_deposito", {}) as Dictionary).get(recibe_clave(own["deposito"]), out))
	return out if out != String(own.get("nombre", "")) else ""


## "alimento+madera": lo que recibe un depósito, en el orden del banco.
static func recibe_clave(dep: Array) -> String:
	var parts: Array[String] = []
	for k in Sim.RES_KINDS:
		if dep.has(k):
			parts.append(k)
	return "+".join(parts)
# --- fin depósitos de comida ---

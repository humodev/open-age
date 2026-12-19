class_name BasePorEdad
extends RefCounted
## --- proceso/125-base-por-edad-y-vida --- Lo que la base suma con la edad, además de la utilería
## (Utileria.vestir con la edad) y los materiales (MaterialEdificio.edad): la plaza alrededor del
## centro (data/arte_edades.json → plazas, texturas de tools/plazas.py) y los estandartes que se
## multiplican en los hitos y el centro (data/arte_estandartes.json → por_edad). Va dentro del cuerpo
## del edificio (WorldView._build_struct), que se rehace al subir de edad. Solo imagen.

const TEX := "res://assets/generados/plazas/%s.png"

static var _tex := {}


static func _textura(n: String) -> Texture2D:
	if not _tex.has(n):
		var p := TEX % n
		_tex[n] = load(p) if ResourceLoader.exists(p) else null
	return _tex[n]


## La entrada de plaza de un pueblo en una edad (la edad más alta que no pase `edad`), o {}.
static func plaza_de(civ: String, edad: int) -> Dictionary:
	var pc: Dictionary = (CivMeshes.arte().get("plazas", {}) as Dictionary).get("civs", {}).get(civ, {})
	for ed in range(edad, 0, -1):
		if pc.has(str(ed)):
			return pc[str(ed)]
	return {}


## La plaza bajo el centro: una calcomanía que solo pinta el suelo (`capa_suelo`).
static func plaza(outer: Node3D, civ: String, edad: int, w: int, h: int, capa_suelo: int) -> Decal:
	var p := plaza_de(civ, edad)
	if p.is_empty():
		return null
	var t := str(p.get("tipo", ""))
	var tex := _textura(t)
	if tex == null:
		return null
	var sale := float(p.get("sale_cm", 150)) / 100.0
	var dec := Decal.new()
	dec.name = "plaza"
	dec.texture_albedo = tex
	var tn := _textura(t + "_n")
	if tn != null:
		dec.texture_normal = tn
	dec.size = Vector3(w + 2.0 * sale, 3.0, h + 2.0 * sale)
	dec.modulate = Color(str(p.get("color", "#b0a898")))
	dec.cull_mask = capa_suelo
	dec.sorting_offset = 0.5 # encima de la tierra pisada (-1) y la sombra de contacto
	dec.position.y = 0.2
	dec.normal_fade = 0.3
	outer.add_child(dec)
	return dec


## Los estandartes que suma la edad: `papel` hito o centro; se plantan en la huella (en el marco del
## frente del modelo, `yaw`). Nada en lo sagrado (reglas de los historiadores, proceso/121).
static func estandartes(outer: Node3D, papel: String, edad: int, w: int, h: int, civ: String, forma: String,
		team: Color, emblema: int, semilla: int, yaw: float) -> int:
	var pe: Dictionary = (Estandartes.cfg().get("por_edad", {}) as Dictionary).get(papel, {})
	if pe.is_empty() or not Estandartes.activo():
		return 0
	var lista := []
	for ed in range(2, edad + 1):
		lista.append_array(pe.get(str(ed), []))
	# --- proceso/130 --- tope por papel (arte_estandartes.json → tope_edad): sin bosque de astas
	var tope := int((Estandartes.cfg().get("tope_edad", {}) as Dictionary).get(papel, lista.size()))
	if lista.size() > tope:
		lista = lista.slice(0, maxi(0, tope))
	if lista.is_empty():
		return 0
	var raiz := Node3D.new()
	raiz.name = "estandartes_edad"
	raiz.rotation.y = yaw
	outer.add_child(raiz)
	return Estandartes.armar_en_huella(raiz, lista, w, h, civ, forma, team, emblema, semilla + 101)

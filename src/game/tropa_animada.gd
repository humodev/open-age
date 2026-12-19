class_name TropaAnimada
extends RefCounted
## Equipo de los soldados a pie animados (proceso/27-animaciones/02-soldados.md): el arma en la
## mano derecha (hueso handslot.r), el escudo o el arco en la izquierda (handslot.l), el casco,
## el pectoral y la tela de la edad (data/arte_edades.json → tropa), sobre el mismo cuerpo que
## el aldeano (AldeanoAnimado.cuerpo). Qué arma lleva cada uno: data/arte_animaciones.json →
## tropas. Solo imagen.


static var _meshes := {}


## El equipo de un tipo de soldado: el de su tipo (o el de su función), con lo propio de la
## forma del pueblo y de cada pueblo encima.
static func equipo(civ: String, forma: String, type: String, fn: String) -> Dictionary:
	var tr: Dictionary = AldeanoAnimado.cfg().get("tropas", {})
	var tipos: Dictionary = tr.get("tipos", {})
	var eq: Dictionary = (tipos.get(type, tipos.get("_" + fn, {})) as Dictionary).duplicate()
	eq.merge(tr.get("por_forma", {}).get(forma, {}).get(type, {}), true)
	eq.merge(tr.get("por_civ", {}).get(civ, {}).get(type, {}), true)
	# --- proceso/131 --- las armas y escudos del papel (legibilidad.kit.tropas: tipos, por_forma y
	# por_civ, como tropas), encima: el choque con escudo grande, el lancero con pica…
	var kl: Dictionary = AldeanoAnimado.leg().get("kit", {})
	if bool(kl.get("activo", false)):
		var kt: Dictionary = kl.get("tropas", {})
		var kti: Dictionary = kt.get("tipos", {})
		if kti.has(type):
			eq.merge(kti[type], true)
		elif not tipos.has(type):
			eq.merge(kti.get("_" + fn, {}), true)
		eq.merge(kt.get("por_forma", {}).get(forma, {}).get(type, {}), true)
		eq.merge(kt.get("por_civ", {}).get(civ, {}).get(type, {}), true)
	eq["_civ"] = civ # --- proceso 81 --- para la ropa de las figuras de KayKit (legibilidad.kaykit)
	eq["_tipo"] = type
	eq["_fn"] = fn # --- proceso/131 --- el papel (legibilidad.kit.por_funcion)
	return eq


## Malla con piel de un soldado: cuerpo del pueblo con la tela de la edad, casco, pectoral,
## arma y escudo. Se arma una vez por combinación.
static func malla(style: Dictionary, team: Color, eq: Dictionary, tropa: Dictionary) -> ArrayMesh:
	var forma: String = style.get("forma", "")
	var key := "%s_%s_%s_%s_%s" % [forma, style.get("arcilla", ""), team.to_html(), str(eq).hash(), str(tropa).hash()]
	if _meshes.has(key):
		return _meshes[key]
	var sk: Skeleton3D = AldeanoAnimado._template()["sk"]
	var c := AldeanoAnimado.colores(style)
	var vest: Dictionary = c["vest"]
	var oscurecer := float(AldeanoAnimado.cfg().get("aspecto", {}).get("tela_tropa_pct", 18)) / 100.0
	var tela: Color = Color(tropa["tela"]).darkened(oscurecer) if tropa.has("tela") else c["tela"]
	if eq.has("tela"): # --- paso 6, par 3 --- el color propio de la unidad en su pueblo
		tela = Color(eq["tela"])
	var prenda := str(vest.get("prenda", "ninguna"))
	var prenda_col := Color(vest.get("prenda_color", tela.to_html()))
	if prenda == "poncho" and tropa.has("tela"):
		prenda_col = tela # el poncho mapuche toma el color de la edad, como en la maqueta
	var parts: Array = []
	var casco := tropa.has("casco")
	AldeanoAnimado.cuerpo(parts, sk, c, team, tela, prenda, prenda_col, not casco)
	var head := AldeanoAnimado._P(sk, "head")
	var hb := sk.find_bone("head")
	if casco:
		parts.append([AldeanoAnimado._sphere(0.077, 10), Transform3D(Basis.from_scale(Vector3(1.0, 0.68, 1.04)), head + Vector3(0, 0.112, -0.006)), Color(tropa["casco"]), hb, AldeanoAnimado.Pieza.METAL])
		parts.append([AldeanoAnimado._cyl(0.08, 0.08, 0.016, 12), Transform3D(Basis.IDENTITY, head + Vector3(0, 0.098, -0.004)), Color(tropa["casco"]).darkened(0.25), hb, AldeanoAnimado.Pieza.METAL])
	if tropa.get("oro", false):
		var ch := AldeanoAnimado._P(sk, "chest")
		parts.append([AldeanoAnimado._cyl(0.04, 0.04, 0.012, 10), Transform3D(Basis(Vector3.RIGHT, PI / 2), ch + Vector3(0, 0.08, 0.072)), Palette.WEALTH, sk.find_bone("chest"), AldeanoAnimado.Pieza.METAL])
	if eq.has("tocado") and not casco: # --- paso 6, par 3 --- el tocado propio de la unidad en su pueblo
		_tocado(parts, str(eq["tocado"]), Color(eq.get("tocado_color", "#a63a2a")), head, hb)
	_armas(parts, eq, sk, c, team, Color(tropa.get("escudo_borde", (c["cuero"] as Color).to_html())))
	_ropa_kaykit(parts, sk, team, str(eq.get("_civ", "")), str(eq.get("_tipo", "")))
	var mdp := _md_plantilla(sk) # --- proceso/131 --- las piezas del papel (cresta, penacho)
	mdp["leg"] = {"piezas": piezas_papel(eq)}
	parts.append_array(_piezas_modelo(mdp, team))
	var mesh := AldeanoAnimado._skinned(parts)
	_meshes[key] = mesh
	return mesh


## --- arte y detalle (proceso/81) --- Las figuras de KayKit que quedan (las tropas extranjeras:
## la compañía portuguesa, la japonesa, los defensores chinos de Suan Phlu) con lo mismo que los
## soldados de Meshy del proceso 77: armadura de pecho del color de su material, tabardo del
## color del equipo adelante y atrás (no todo el cuerpo) y piezas que cambian la silueta.
## data/arte_animaciones.json → legibilidad.kaykit («_» y por_civ[pueblo][tipo]).
static func _ropa_kaykit(parts: Array, sk: Skeleton3D, team: Color, civ: String, tipo: String) -> void:
	var kk: Dictionary = AldeanoAnimado.leg().get("kaykit", {})
	if kk.is_empty() or civ == "" or tipo == "":
		return
	var pc: Dictionary = kk.get("por_civ", {}).get(civ, {}).get(tipo, {})
	if pc.is_empty():
		return
	var lg := AldeanoAnimado.mezclar(kk.get("_", {}), pc)
	var A := AldeanoAnimado
	var ch: Vector3 = A._P(sk, "chest")
	var sp: Vector3 = A._P(sk, "spine")
	var cb := sk.find_bone("chest")
	var sb := sk.find_bone("spine")
	if lg.has("armadura"):
		var ar := Color(str(lg["armadura"]))
		parts.append([A._cyl(0.119, 0.101, 0.15, 12), Transform3D(Basis.from_scale(Vector3(1, 1, 0.68)), ch + Vector3(0, 0.07, 0)), ar, cb, A.Pieza.METAL if bool(lg.get("armadura_metal", false)) else A.Pieza.MADERA])
		parts.append([A._cyl(0.101, 0.094, 0.1, 12), Transform3D(Basis.from_scale(Vector3(1, 1, 0.7)), sp + Vector3(0, 0.05, 0)), ar.darkened(0.12), sb, A.Pieza.METAL if bool(lg.get("armadura_metal", false)) else A.Pieza.MADERA])
	if bool(lg.get("tabardo", false)):
		var tc := team.darkened(0.08)
		for lado in [1.0, -1.0]:
			parts.append([A._box(Vector3(0.1, 0.17, 0.01)), Transform3D(Basis.IDENTITY, ch + Vector3(0, 0.06, 0.085 * lado)), tc, cb])
			parts.append([A._box(Vector3(0.09, 0.14, 0.01)), Transform3D(Basis.IDENTITY, sp + Vector3(0, -0.02, 0.075 * lado)), tc, sb])
	var piezas: Array = lg.get("piezas", [])
	if piezas.is_empty():
		return
	var md := _md_plantilla(sk)
	md["leg"] = {"piezas": piezas}
	parts.append_array(_piezas_modelo(md, team))


## Las medidas de la plantilla, como las de un modelo (tools/regiones_equipo.py): la cabeza de la
## figura (AldeanoAnimado.cuerpo) está 7,8 cm sobre el hueso y mide 6,8 cm de radio.
static func _md_plantilla(sk: Skeleton3D) -> Dictionary:
	var head: Vector3 = AldeanoAnimado._P(sk, "head") + Vector3(0, 0.078, 0.005)
	var H := head.y + 0.072
	return {"leg": {}, "sk": sk, "aabb": AABB(Vector3.ZERO, Vector3(0.3, H, 0.3)),
		"medidas": {"cabeza": [head.x / H, head.y / H, head.z / H], "cabeza_r": 0.068 / H, "coronilla": 1.0, "cintura": [0.095 / H, 0.07 / H, 0.0]}}


## --- proceso/131 --- Las piezas que dicen el papel (la cresta del choque, el penacho del montado):
## legibilidad.kit.por_funcion[función] (y «montado» si va a caballo), con lo del pueblo encima
## (kit.por_civ[pueblo][función | tipo | «montado»]). Una lista de piezas como las de legibilidad.
static func piezas_papel(eq: Dictionary) -> Array:
	if not KitTropa.activo():
		return []
	var k: Dictionary = AldeanoAnimado.leg().get("kit", {})
	var fn := str(eq.get("_fn", ""))
	var civ := str(eq.get("_civ", ""))
	var tipo := str(eq.get("_tipo", ""))
	var clave := "montado" if eq.get("_montado", false) else fn
	var pc: Dictionary = (k.get("por_civ", {}) as Dictionary).get(civ, {})
	var out: Variant = (k.get("por_funcion", {}) as Dictionary).get(clave, {}).get("piezas", [])
	for c: String in [clave, tipo + ("@montado" if clave == "montado" else "")]:
		if pc.has(c) and (pc[c] as Dictionary).has("piezas"):
			out = pc[c]["piezas"]
	return out as Array


## --- soldados de Meshy (proceso/62) --- Solo el arma, el escudo (centro del color del equipo) y
## el carcaj, armados en la plantilla y llevados al esqueleto del modelo (AldeanoAnimado.llevar).
## La ropa, el tocado y el casco ya vienen en el modelo.
static func malla_modelo(md: Dictionary, style: Dictionary, team: Color, eq: Dictionary) -> ArrayMesh:
	var key := "tropa_%s_%s_%s" % [team.to_html(), str(eq).hash(), style.get("forma", "")]
	var cache: Dictionary = md["mallas"]
	if cache.has(key):
		return cache[key]
	var sk: Skeleton3D = AldeanoAnimado._template()["sk"]
	var c := AldeanoAnimado.colores(style)
	var parts: Array = []
	_armas(parts, eq, sk, c, team, c["cuero"])
	var en_modelo := _piezas_modelo(md, team)
	var pp := piezas_papel(eq) # --- proceso/131 --- cresta, penacho (del kit de Blender)
	if not pp.is_empty():
		var md2 := md.duplicate()
		md2["leg"] = {"piezas": pp}
		en_modelo.append_array(_piezas_modelo(md2, team))
	var mesh := AldeanoAnimado.llevar(md, parts, en_modelo)
	cache[key] = mesh
	return mesh


# --- legibilidad (proceso/77-legibilidad-soldados) ---
## Arma, escudo y carcaj, más grandes que de verdad y de materiales que contrastan (madera
## oscura, metal o piedra clara), como exagera el AoE4: data/arte_animaciones.json →
## legibilidad.armas (escala por arma, escala del escudo y del carcaj, colores, largo de la lanza).
static func _armas(parts: Array, eq: Dictionary, sk: Skeleton3D, c: Dictionary, team: Color, borde: Color) -> void:
	var la: Dictionary = AldeanoAnimado.leg().get("armas", {})
	var cw := c.duplicate()
	for k: String in la.get("colores", {}):
		cw[k] = Color(str(la["colores"][k]))
	var arma := str(eq.get("arma", "maza"))
	var largo := float(eq.get("largo_pct", 100)) / 100.0
	if arma in ["lanza", "guja"]:
		largo *= float(la.get("lanza_largo_pct", 100)) / 100.0
	var esc_k: Dictionary = la.get("escala", {})
	var n := parts.size()
	cw["_equipo"] = team # --- proceso/131 --- la borla de la pica
	_arma(parts, arma, sk, cw, largo)
	_escalar(parts, n, sk, float(esc_k.get(arma, esc_k.get("_", 1.0))))
	var esc := str(eq.get("escudo", "ninguno"))
	if esc != "ninguno":
		n = parts.size()
		_escudo(parts, esc, sk, team, Color(str(la["borde_escudo"])) if la.has("borde_escudo") else borde, cw)
		var ke: Dictionary = (AldeanoAnimado.leg().get("kit", {}) as Dictionary).get("escudos", {}).get(esc, {}) # --- proceso/131 ---
		_escalar(parts, n, sk, float(ke.get("escala", la.get("escudo_escala", 1.0))))
	if eq.get("carcaj", false):
		n = parts.size()
		_carcaj(parts, sk, cw)
		var k := float(la.get("carcaj_escala", 1.0))
		for i in range(n, parts.size()):
			var tf: Transform3D = parts[i][1]
			parts[i][1] = Transform3D(tf.basis.scaled(Vector3.ONE * k), tf.origin)


## Agranda las piezas desde `desde` alrededor del punto de su hueso (el puño, el antebrazo).
static func _escalar(parts: Array, desde: int, sk: Skeleton3D, k: float) -> void:
	if is_equal_approx(k, 1.0):
		return
	for i in range(desde, parts.size()):
		var g := sk.get_bone_global_rest(int(parts[i][3]))
		parts[i][1] = g * Transform3D(Basis.from_scale(Vector3.ONE * k), Vector3.ZERO) * g.affine_inverse() * (parts[i][1] as Transform3D)


## Piezas que cambian la silueta (cascos, vincha, plumas, hombreras, bolsa de piedras), armadas
## directo en el esqueleto del modelo con sus medidas (tools/regiones_equipo.py → lista.medidas):
## legibilidad.soldados…piezas, una lista de {tipo, color} («equipo»: el color del jugador).
static func _piezas_modelo(md: Dictionary, team: Color) -> Array:
	var out: Array = []
	var lg: Dictionary = md.get("leg", {})
	var med: Dictionary = md.get("medidas", {})
	var sk: Skeleton3D = md["sk"]
	if lg.is_empty() or med.is_empty() or not med.has("cabeza"):
		return out
	var bb: AABB = md.get("aabb", AABB(Vector3.ZERO, Vector3.ONE))
	var H := bb.size.y
	var y0 := bb.position.y
	var cab: Array = med["cabeza"]
	var head := Vector3(float(cab[0]) * H, y0 + float(cab[1]) * H, float(cab[2]) * H)
	var r := float(med.get("cabeza_r", 0.065)) * H
	var top := y0 + float(med.get("coronilla", 1.0)) * H
	var hb := sk.find_bone("head")
	var A := AldeanoAnimado
	for pz: Dictionary in lg.get("piezas", []):
		var col_s := str(pz.get("color", "#8a6c4c"))
		var col := team if col_s == "equipo" else Color(col_s)
		var k := float(pz.get("escala", 1.0))
		var R := r * 1.12 * k
		var yb := top - R * 0.92 + 0.008 * H # base del casco: a la altura de la frente
		var base := Vector3(head.x, yb, head.z)
		match str(pz.get("tipo", "")):
			"casco", "casco_cana", "casco_cuero":
				var dome := SphereMesh.new()
				dome.radius = R
				dome.height = R
				dome.is_hemisphere = true
				dome.radial_segments = 12
				dome.rings = 5
				out.append([dome, Transform3D(Basis.from_scale(Vector3(1.0, float(pz.get("alto", 0.95)), 1.05)), base), col, hb, A.Pieza.MADERA])
				var ala := float(pz.get("ala", 1.08))
				out.append([A._cyl(R * ala, R * ala, 0.014 * H, 14), Transform3D(Basis.IDENTITY, base + Vector3(0, 0.004 * H, 0)), col.darkened(0.3), hb, A.Pieza.MADERA])
			"casco_punta":
				var dome := SphereMesh.new()
				dome.radius = R
				dome.height = R
				dome.is_hemisphere = true
				dome.radial_segments = 12
				dome.rings = 4
				out.append([dome, Transform3D(Basis.from_scale(Vector3(1.0, 0.7, 1.05)), base), col, hb, A.Pieza.METAL])
				var hp := R * float(pz.get("punta", 1.9))
				out.append([A._cyl(0.0, R * 0.62, hp, 10), Transform3D(Basis.IDENTITY, base + Vector3(0, R * 0.55 + hp * 0.5, 0)), col, hb, A.Pieza.METAL])
				out.append([A._cyl(R * 1.1, R * 1.1, 0.016 * H, 14), Transform3D(Basis.IDENTITY, base), Color(str(pz.get("borde", "#c9a24a"))), hb, A.Pieza.METAL])
			"vincha":
				out.append([A._cyl(r * 1.06 * k, r * 1.06 * k, 0.03 * H, 14), Transform3D(Basis.IDENTITY, Vector3(head.x, top - r * 0.75, head.z)), col, hb, A.Pieza.TELA])
			"plumas", "penacho":
				var n := int(pz.get("n", 3))
				var alto := float(pz.get("alto", 0.13)) * H * k
				var sobre := float(pz.get("sobre", 0.0)) * H
				for i in n:
					var a := (float(i) - (n - 1) * 0.5) * 0.28
					var b := Basis(Vector3.FORWARD, a) * Basis(Vector3.RIGHT, -0.25)
					var p := Vector3(head.x, top - r * 0.4 + sobre, head.z - r * 0.55) + b * Vector3(0, alto * 0.5, 0)
					out.append([A._box(Vector3(0.022 * H, alto, 0.008 * H)), Transform3D(b, p), col, hb, A.Pieza.TELA])
			"hombreras":
				for lado in ["l", "r"]:
					var ub := sk.find_bone("upperarm." + lado)
					if ub < 0:
						continue
					var p := sk.get_bone_global_rest(ub).origin
					var sp := A._sphere(0.04 * H * k, 8)
					out.append([sp, Transform3D(Basis.from_scale(Vector3(1.2, 0.7, 1.1)), p + Vector3(0, 0.01 * H, 0)), col, ub, A.Pieza.TELA])
			"cresta", "penacho_alto": # --- proceso/131 --- del kit de Blender (KitTropa), a escala del modelo
				var nombres: Array = [["cresta_plumas", col], ["cresta_base", Color(str(pz.get("base", "#3b2918")))]] if str(pz["tipo"]) == "cresta" else [["penacho_plumas", col], ["penacho_nudo", Color(str(pz.get("base", "#3b2918")))]]
				var esc := H * k * float(pz.get("tam", 1.0))
				var p := Vector3(head.x, top - r * float(pz.get("hundir", 0.25)) + float(pz.get("sobre", 0.0)) * H, head.z + float(pz.get("atras", 0.0)) * H)
				var gir := Basis(Vector3.UP, deg_to_rad(float(pz.get("giro", 0.0))))
				for nm: Array in nombres:
					var mm := KitTropa.malla(str(nm[0]))
					if mm != null:
						out.append([mm, Transform3D(gir.scaled(Vector3.ONE * esc), p), nm[1], hb, A.Pieza.TELA])
			"bolsa":
				var hip := sk.find_bone("hips")
				var cin: Array = med.get("cintura", [0.07, 0.07, 0.0])
				var p := Vector3(-float(cin[0]) * H * 1.05, y0 + 0.5 * H, float(cin[2]) * H + 0.02 * H)
				out.append([A._sphere(0.04 * H * k, 8), Transform3D(Basis.from_scale(Vector3(0.8, 1.0, 0.7)), p), col, hip, A.Pieza.MADERA])
				out.append([A._sphere(0.022 * H * k, 6), Transform3D(Basis.IDENTITY, p + Vector3(0, 0.035 * H * k, 0)), Color(str(pz.get("piedra", "#bdb6a8"))), hip, A.Pieza.METAL])
	return out


## Arma en la mano derecha. Como las de KayKit Adventurers: el mango por el +y del hueso
## handslot.r, desde el puño, y el filo hacia +x. El arco va en la izquierda.
## --- paso 6, par 3 --- Tocado propio (data/arte_animaciones.json → tropas.por_civ): «llawtu» (la
## banda andina), «lomphok» (el gorro alto siamés) o «pano» (paño atado a la cabeza).
static func _tocado(parts: Array, kind: String, col: Color, head: Vector3, hb: int) -> void:
	var T := AldeanoAnimado.Pieza.TELA
	match kind:
		"llawtu":
			parts.append([AldeanoAnimado._cyl(0.082, 0.082, 0.028, 12), Transform3D(Basis.IDENTITY, head + Vector3(0, 0.07, -0.004)), col, hb, T])
		"lomphok":
			parts.append([AldeanoAnimado._cyl(0.0, 0.07, 0.17, 10), Transform3D(Basis.IDENTITY, head + Vector3(0, 0.19, -0.004)), col, hb, T])
		"pano":
			parts.append([AldeanoAnimado._sphere(0.08, 10), Transform3D(Basis.from_scale(Vector3(1.05, 0.6, 1.08)), head + Vector3(0, 0.1, -0.008)), col, hb, T])


static func _arma(parts: Array, arma: String, sk: Skeleton3D, c: Dictionary, largo: float) -> void:
	var slot := sk.find_bone("handslot.r")
	var g := sk.get_bone_global_rest(slot)
	var X := func(pos: Vector3, b := Basis.IDENTITY) -> Transform3D: return g * Transform3D(b, pos)
	var wood: Color = c["madera"]
	var dark: Color = (c["madera"] as Color).darkened(0.35)
	var stone: Color = c["piedra"]
	var metal: Color = c["metal"]
	var cuerda: Color = c["cuerda"]
	var M := AldeanoAnimado.Pieza.MADERA
	match arma:
		"maza": # porra de mango de madera y cabeza de piedra
			parts.append([AldeanoAnimado._cyl(0.012, 0.014, 0.42), X.call(Vector3(0, 0.12, 0)), wood, slot, M])
			parts.append([AldeanoAnimado._sphere(0.042), X.call(Vector3(0, 0.33, 0)), stone, slot, AldeanoAnimado.Pieza.METAL])
		"macana": # garrote plano de madera dura, a dos manos
			parts.append([AldeanoAnimado._cyl(0.013, 0.015, 0.34), X.call(Vector3(0, 0.08, 0)), dark, slot, M])
			parts.append([AldeanoAnimado._box(Vector3(0.075, 0.36, 0.022)), X.call(Vector3(0.01, 0.42, 0)), dark, slot, M])
		"hacha":
			parts.append([AldeanoAnimado._cyl(0.012, 0.013, 0.46), X.call(Vector3(0, 0.13, 0)), wood, slot, M])
			parts.append([AldeanoAnimado._box(Vector3(0.11, 0.1, 0.018)), X.call(Vector3(0.05, 0.32, 0)), stone, slot, AldeanoAnimado.Pieza.METAL])
		"lanza": # asta que sale atrás del puño y punta de piedra o metal
			var L := 1.05 * largo
			parts.append([AldeanoAnimado._cyl(0.01, 0.011, L), X.call(Vector3(0, L * 0.5 - 0.3, 0)), wood, slot, M])
			parts.append([AldeanoAnimado._cyl(0.0, 0.022, 0.1, 6), X.call(Vector3(0, L - 0.25, 0)), metal, slot, AldeanoAnimado.Pieza.METAL])
		"espada", "katana":
			var hoja := 0.42 if arma == "katana" else 0.34
			parts.append([AldeanoAnimado._cyl(0.012, 0.012, 0.1), X.call(Vector3(0, 0.0, 0)), c["cuero"], slot, M])
			if arma == "espada":
				parts.append([AldeanoAnimado._box(Vector3(0.1, 0.014, 0.02)), X.call(Vector3(0, 0.055, 0)), metal, slot, AldeanoAnimado.Pieza.METAL])
			parts.append([AldeanoAnimado._box(Vector3(0.032, hoja, 0.007)), X.call(Vector3(0, 0.06 + hoja * 0.5, 0)), metal, slot, AldeanoAnimado.Pieza.METAL])
		"dap": # una espada recta en cada mano
			_arma(parts, "espada", sk, c, largo)
			var sl := sk.find_bone("handslot.l")
			var gl := sk.get_bone_global_rest(sl)
			parts.append([AldeanoAnimado._cyl(0.012, 0.012, 0.1), gl * Transform3D(Basis.IDENTITY, Vector3(0, 0.0, 0)), c["cuero"], sl, M])
			parts.append([AldeanoAnimado._box(Vector3(0.032, 0.3, 0.007)), gl * Transform3D(Basis.IDENTITY, Vector3(0, 0.21, 0)), metal, sl, AldeanoAnimado.Pieza.METAL])
		"guja": # --- paso 6, par 3 --- ngao: asta con hoja curva de un filo
			var L := 1.05 * largo
			parts.append([AldeanoAnimado._cyl(0.01, 0.011, L), X.call(Vector3(0, L * 0.5 - 0.3, 0)), dark, slot, M])
			parts.append([AldeanoAnimado._box(Vector3(0.05, 0.2, 0.01)), X.call(Vector3(0.02, L - 0.2, 0), Basis(Vector3.FORWARD, -0.25)), metal, slot, AldeanoAnimado.Pieza.METAL])
		"galga": # --- paso 6, par 3 --- galgueros: la piedra que se suelta ladera abajo
			parts.append([AldeanoAnimado._sphere(0.07, 8), X.call(Vector3(0, 0.02, 0.04)), stone, slot, AldeanoAnimado.Pieza.METAL])
		"honda": # cuerda que cuelga del puño con la piedra en la bolsa
			parts.append([AldeanoAnimado._cyl(0.004, 0.004, 0.26, 4), X.call(Vector3(0, -0.13, 0)), cuerda, slot])
			parts.append([AldeanoAnimado._sphere(0.026, 6), X.call(Vector3(0, -0.27, 0)), stone, slot, AldeanoAnimado.Pieza.METAL])
		"jabalina":
			parts.append([AldeanoAnimado._cyl(0.008, 0.009, 0.8), X.call(Vector3(0, 0.15, 0)), wood, slot, M])
			parts.append([AldeanoAnimado._cyl(0.0, 0.016, 0.07, 6), X.call(Vector3(0, 0.58, 0)), metal, slot, AldeanoAnimado.Pieza.METAL])
		"estolica": # propulsor de madera con el dardo encima
			parts.append([AldeanoAnimado._box(Vector3(0.02, 0.32, 0.012)), X.call(Vector3(0, 0.12, 0)), dark, slot, M])
			parts.append([AldeanoAnimado._cyl(0.006, 0.006, 0.7), X.call(Vector3(0.018, 0.2, 0)), wood, slot, M])
		"boleadoras": # tres piedras atadas
			for i in 3:
				var a := float(i) * TAU / 3.0
				var p := Vector3(cos(a) * 0.05, -0.2, sin(a) * 0.05)
				parts.append([AldeanoAnimado._cyl(0.003, 0.003, 0.2, 4), X.call(p * 0.5 + Vector3(0, -0.0, 0)), cuerda, slot])
				parts.append([AldeanoAnimado._sphere(0.022, 6), X.call(p), stone, slot, AldeanoAnimado.Pieza.METAL])
		"arco":
			_arco(parts, sk, c)
		"ballesta", "arcabuz":
			_tiro(parts, arma, sk, c)
		"antorcha":
			parts.append([AldeanoAnimado._cyl(0.012, 0.014, 0.36), X.call(Vector3(0, 0.1, 0)), wood, slot, M])
			parts.append([AldeanoAnimado._sphere(0.045, 6), X.call(Vector3(0, 0.3, 0), Basis.from_scale(Vector3(1, 1.5, 1))), Color("d8641e"), slot, AldeanoAnimado.Pieza.PIEL])
			parts.append([AldeanoAnimado._sphere(0.025, 6), X.call(Vector3(0, 0.34, 0)), Color("f2c14a"), slot, AldeanoAnimado.Pieza.PIEL])
		"vara":
			parts.append([AldeanoAnimado._cyl(0.01, 0.011, 0.95), X.call(Vector3(0, 0.15, 0)), wood, slot, M])
		"pica": # --- proceso/131 --- lanza larga del kit de Blender: asta, hoja y la borla del equipo
			if KitTropa.malla("pica_asta") == null:
				_arma(parts, "lanza", sk, c, largo)
				return
			var b := Basis.from_scale(Vector3(1.0, largo, 1.0))
			parts.append([KitTropa.malla("pica_asta"), X.call(Vector3.ZERO, b), dark, slot, M])
			parts.append([KitTropa.malla("pica_punta"), X.call(Vector3(0, 1.58 * (largo - 1.0), 0)), metal, slot, AldeanoAnimado.Pieza.METAL])
			parts.append([KitTropa.malla("pica_borla"), X.call(Vector3(0, 1.58 * (largo - 1.0), 0)), c.get("_equipo", Color("a63a2a")), slot])
		"macana_grande": # --- proceso/131 --- garrote ancho del kit de Blender
			if KitTropa.malla("macana_grande") == null:
				_arma(parts, "macana", sk, c, largo)
				return
			parts.append([KitTropa.malla("macana_grande"), X.call(Vector3.ZERO), dark, slot, M])
		"facao": # --- arte y detalle (proceso/81) --- facão de Palmares: hoja ancha de un filo,
			# que se ensancha hacia la punta, con mango de madera oscura (proceso/49-arte-palmares)
			parts.append([AldeanoAnimado._cyl(0.013, 0.015, 0.12), X.call(Vector3(0, 0.0, 0)), dark, slot, M])
			parts.append([AldeanoAnimado._box(Vector3(0.05, 0.016, 0.022)), X.call(Vector3(0.0, 0.062, 0)), dark, slot, M])
			parts.append([AldeanoAnimado._box(Vector3(0.04, 0.2, 0.006)), X.call(Vector3(0.006, 0.17, 0)), metal, slot, AldeanoAnimado.Pieza.METAL])
			parts.append([AldeanoAnimado._box(Vector3(0.056, 0.16, 0.006)), X.call(Vector3(0.016, 0.33, 0), Basis(Vector3.FORWARD, -0.1)), metal, slot, AldeanoAnimado.Pieza.METAL])
			parts.append([AldeanoAnimado._box(Vector3(0.012, 0.36, 0.008)), X.call(Vector3(-0.014, 0.25, 0)), metal.darkened(0.35), slot, AldeanoAnimado.Pieza.METAL]) # el lomo


## Arco en la mano izquierda (handslot.l). Con el arco tenso, el +z del hueso apunta arriba y
## el +x, hacia el arquero: las palas van por ±z y se curvan hacia +x, donde va la cuerda.
static func _arco(parts: Array, sk: Skeleton3D, c: Dictionary) -> void:
	var slot := sk.find_bone("handslot.l")
	var g := sk.get_bone_global_rest(slot)
	var wood: Color = (c["madera"] as Color).darkened(0.2)
	# --- proceso/131 --- el arco largo del kit de Blender (más alto que la persona, se lee de lejos)
	if KitTropa.activo() and bool((AldeanoAnimado.leg().get("kit", {}) as Dictionary).get("arco", false)):
		var ka := float((AldeanoAnimado.leg().get("kit", {}) as Dictionary).get("arco_escala", 1.0))
		wood = Color(str((AldeanoAnimado.leg().get("kit", {}) as Dictionary).get("arco_color", wood.to_html())))
		var giro := Basis(Vector3.BACK, deg_to_rad(float((AldeanoAnimado.leg().get("kit", {}) as Dictionary).get("arco_giro", 0.0)))) # alrededor de las palas
		parts.append([KitTropa.malla("arco_largo_palas"), g * Transform3D(giro.scaled(Vector3.ONE * ka), Vector3.ZERO), wood, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([KitTropa.malla("arco_largo_cuerda"), g * Transform3D(giro.scaled(Vector3.ONE * ka), Vector3.ZERO), c["cuerda"], slot])
		return
	var curva := float(AldeanoAnimado.cfg().get("tropas", {}).get("arco_curva", 0.07))
	var L := 0.42
	for s in [1.0, -1.0]:
		for i in 3:
			var z0 := float(i) / 3.0
			var z1 := float(i + 1) / 3.0
			var a := Vector3(curva * z0 * z0, 0, s * z0 * L)
			var b := Vector3(curva * z1 * z1, 0, s * z1 * L)
			var seg := AldeanoAnimado._seg(a, b, 0.012 - i * 0.002, 0.01 - i * 0.002, wood, slot, AldeanoAnimado.Pieza.MADERA)
			seg[1] = g * (seg[1] as Transform3D)
			parts.append(seg)
	var cu := AldeanoAnimado._seg(Vector3(curva, 0, L), Vector3(curva, 0, -L), 0.0025, 0.0025, c["cuerda"], slot)
	cu[1] = g * (cu[1] as Transform3D)
	parts.append(cu)


## Ballesta o arcabuz, a dos manos, en la mano derecha (handslot.r): el caño va de la mano
## derecha hacia la izquierda tal como quedan al apuntar (Ranged_2H_Aiming), medido en la
## animación, así las dos manos quedan sobre el arma.
static func _tiro(parts: Array, arma: String, sk: Skeleton3D, c: Dictionary) -> void:
	var slot := sk.find_bone("handslot.r")
	var g := sk.get_bone_global_rest(slot)
	var d := _apunte(sk)
	var y := d.normalized()
	var x := y.cross(Vector3.BACK if absf(y.dot(Vector3.BACK)) < 0.9 else Vector3.RIGHT).normalized()
	var b := Basis(x, y, x.cross(y))
	var X := func(pos: float, size: Vector3) -> Transform3D: return g * Transform3D(b, y * pos)
	var wood: Color = c["madera"]
	if arma == "arcabuz":
		parts.append([AldeanoAnimado._box(Vector3(0.022, 0.26, 0.032)), X.call(0.02, Vector3.ZERO), wood, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([AldeanoAnimado._cyl(0.009, 0.009, 0.5, 6), X.call(0.36, Vector3.ZERO), Color("3e3a36"), slot, AldeanoAnimado.Pieza.METAL])
	else:
		parts.append([AldeanoAnimado._box(Vector3(0.024, 0.36, 0.034)), X.call(0.1, Vector3.ZERO), wood, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([AldeanoAnimado._box(Vector3(0.4, 0.022, 0.022)), g * Transform3D(Basis(x.cross(y), y, -x), y * 0.3), (c["madera"] as Color).darkened(0.3), slot, AldeanoAnimado.Pieza.MADERA])


static var _apunte_dir := Vector3.ZERO


## Dirección de la mano derecha a la izquierda al apuntar, en el espacio de handslot.r.
static func _apunte(sk: Skeleton3D) -> Vector3:
	if _apunte_dir != Vector3.ZERO:
		return _apunte_dir
	_apunte_dir = Vector3.UP
	var lib: AnimationLibrary = AldeanoAnimado._template()["lib"]
	var an := str(AldeanoAnimado.cfg().get("acciones", {}).get("quieto_fuego", {}).get("anim", "Ranged_2H_Aiming"))
	if lib.has_animation(an):
		var a := lib.get_animation(an)
		var t := a.length * 0.5
		var gr := AldeanoAnimado._pose_en(sk, a, AldeanoAnimado._cadena(sk, "handslot.r"), t)
		var gl := AldeanoAnimado._pose_en(sk, a, AldeanoAnimado._cadena(sk, "handslot.l"), t)
		_apunte_dir = (gr.basis.orthonormalized().inverse() * (gl.origin - gr.origin)).normalized()
	return _apunte_dir


## Escudo en el antebrazo izquierdo (handslot.l): la cara mira por el +z del hueso, como el
## escudo redondo del Bárbaro de KayKit Adventurers. Centro del color del equipo, borde de la
## edad (o de cuero).
static func _escudo(parts: Array, kind: String, sk: Skeleton3D, team: Color, borde: Color, c: Dictionary) -> void:
	var slot := sk.find_bone("handslot.l")
	var g := sk.get_bone_global_rest(slot)
	var cara := Basis(Vector3.RIGHT, PI / 2) # el eje del cilindro, hacia +z
	var z := float(AldeanoAnimado.cfg().get("tropas", {}).get("escudo_z", 0.06))
	# --- proceso/131 --- el escudo grande y el alto del choque, del kit de Blender (KitTropa)
	if kind in ["grande", "alto"] and KitTropa.malla("escudo_%s_cara" % kind) != null:
		var ke: Dictionary = (AldeanoAnimado.leg().get("kit", {}) as Dictionary).get("escudos", {}).get(kind, {})
		var pos := g * Transform3D(Basis.IDENTITY, Vector3(0, float(ke.get("y", 0.02)), z + float(ke.get("z", 0.0))))
		var cara_col := team.darkened(float(ke.get("cara_oscuro", 0.1)))
		var lomo: Color = Color(str(ke["lomo"])) if ke.has("lomo") else (c["madera"] as Color).darkened(0.3)
		for par: Array in [["escudo_%s_borde" % kind, borde, AldeanoAnimado.Pieza.MADERA], ["escudo_%s_cara" % kind, cara_col, AldeanoAnimado.Pieza.TELA],
				["escudo_grande_umbo", c["metal"], AldeanoAnimado.Pieza.METAL], ["escudo_alto_lomo", lomo, AldeanoAnimado.Pieza.MADERA]]:
			if (str(par[0]).ends_with("umbo") and kind != "grande") or (str(par[0]).ends_with("lomo") and kind != "alto"):
				continue
			parts.append([KitTropa.malla(str(par[0])), pos, par[1], slot, par[2]])
		return
	if kind == "palma": # --- arte y detalle (proceso/81) --- escudo largo de palma tejida (Palmares,
		# proceso/49): tablillas horizontales en óvalo, de dos tonos de paja, con el borde oscuro
		# y una franja del color del equipo de arriba abajo en las dos caras.
		var pv: Variant = c.get("palma", "#b39a5e")
		var paja: Color = pv if pv is Color else Color(str(pv))
		var alto := 0.36
		var ancho := 0.21
		var n := 9
		for i in n:
			var t := (float(i) + 0.5) / n * 2.0 - 1.0
			var w := ancho * sqrt(maxf(0.0, 1.0 - t * t)) + 0.03
			var col := paja.darkened(0.12) if i % 2 == 0 else paja.lightened(0.06)
			parts.append([AldeanoAnimado._box(Vector3(w, alto / n * 1.05, 0.016)), g * Transform3D(Basis.IDENTITY, Vector3(0, 0.02 + t * alto * 0.5, z)), col, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([AldeanoAnimado._box(Vector3(0.022, alto * 0.98, 0.024)), g * Transform3D(Basis.IDENTITY, Vector3(-ancho * 0.5 - 0.008, 0.02, z)), borde, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([AldeanoAnimado._box(Vector3(0.022, alto * 0.98, 0.024)), g * Transform3D(Basis.IDENTITY, Vector3(ancho * 0.5 + 0.008, 0.02, z)), borde, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([AldeanoAnimado._box(Vector3(0.07, alto * 0.92, 0.01)), g * Transform3D(Basis.IDENTITY, Vector3(0, 0.02, z + 0.011)), team.darkened(0.12), slot])
		parts.append([AldeanoAnimado._box(Vector3(0.07, alto * 0.92, 0.01)), g * Transform3D(Basis.IDENTITY, Vector3(0, 0.02, z - 0.011)), team.darkened(0.12), slot])
	elif kind == "cuadrado":
		parts.append([AldeanoAnimado._box(Vector3(0.25, 0.25, 0.014)), g * Transform3D(Basis.IDENTITY, Vector3(0, 0.02, z)), borde, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([AldeanoAnimado._box(Vector3(0.2, 0.2, 0.01)), g * Transform3D(Basis.IDENTITY, Vector3(0, 0.02, z + 0.008)), team.darkened(0.15), slot])
		parts.append([AldeanoAnimado._box(Vector3(0.2, 0.2, 0.01)), g * Transform3D(Basis.IDENTITY, Vector3(0, 0.02, z - 0.008)), team.darkened(0.15), slot]) # --- legibilidad --- las dos caras
	else:
		parts.append([AldeanoAnimado._cyl(0.14, 0.14, 0.016, 14), g * Transform3D(cara, Vector3(0, 0.02, z)), borde, slot, AldeanoAnimado.Pieza.MADERA])
		parts.append([AldeanoAnimado._cyl(0.115, 0.115, 0.012, 14), g * Transform3D(cara, Vector3(0, 0.02, z + 0.008)), team.darkened(0.15), slot])
		parts.append([AldeanoAnimado._cyl(0.115, 0.115, 0.012, 14), g * Transform3D(cara, Vector3(0, 0.02, z - 0.008)), team.darkened(0.15), slot]) # --- legibilidad --- las dos caras
		parts.append([AldeanoAnimado._sphere(0.025, 6), g * Transform3D(Basis.from_scale(Vector3(1, 1, 0.6)), Vector3(0, 0.02, z + 0.016)), c["metal"], slot, AldeanoAnimado.Pieza.METAL])


## Carcaj a la espalda, con las plumas de las flechas.
static func _carcaj(parts: Array, sk: Skeleton3D, c: Dictionary) -> void:
	var b := sk.find_bone("chest")
	var ch := AldeanoAnimado._P(sk, "chest")
	var inc := Basis(Vector3.BACK, deg_to_rad(-20))
	parts.append([AldeanoAnimado._cyl(0.032, 0.028, 0.28, 8), Transform3D(inc, ch + Vector3(0.04, 0.06, -0.085)), c["cuero"], b, AldeanoAnimado.Pieza.MADERA])
	parts.append([AldeanoAnimado._cyl(0.03, 0.0, 0.05, 6), Transform3D(inc, ch + Vector3(-0.01, 0.22, -0.085)), Color("c9bfa8"), b, AldeanoAnimado.Pieza.PIEL])

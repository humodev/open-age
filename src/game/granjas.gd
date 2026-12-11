class_name Granjas
extends RefCounted
## --- proceso 109 --- Granjas como el AoE4: UN campo común para todos los pueblos (parcela con
## lindero bajo y estacas, tierra arada con surcos y matas instanciadas con alto, viento y etapas
## atadas al alimento) y dos especiales que respaldan una mecánica: el arrozal (bono_agua_pct) y
## el andén inca (permite_ladera). Por pueblo solo cambian parámetros: el cultivo y su color, y el
## tinte de la tierra del bioma. Datos en data/arte_granjas.json; calidad por preset en
## graficos.json → efectos.*.granjas. Solo imagen: la huella y la simulación no cambian.
##
## El suelo lo arma Piezas.campo (sigue el terreno y las terrazas del andén) con el material de
## acá; el lindero, los bordos del arrozal y las estacas van en otra superficie de la misma malla.
## Las matas son una MultiMesh por campo (una malla por cultivo, compartida); BaseLinda les pasa la
## etapa con uniformes por instancia (`crece`, `madura`, `cosecha`, `seco`) a las matas y al suelo.

const SH_SUELO := preload("res://src/game/shaders/granja_suelo.gdshader")
const SH_CULTIVO := preload("res://src/game/shaders/granja_cultivo.gdshader")
const TEX_TIERRA := "res://assets/generados/materiales/campo_tierra.jpg"
const INS := 0.04 # margen del campo en la casilla (el de Piezas.campo)

static var nivel := 2 # graficos.json → efectos.*.granjas (0: los campos de proceso/64)
static var _cfg := {}
static var _mats := {}
static var _mallas := {}
static var _ter := {} # id del andén -> [tx, ty, terrazas] (el frente de la cosecha las pide seguido)


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_granjas.json"))
		_cfg = raw if raw is Dictionary else {"activo": false}
	return _cfg


static func usar() -> bool:
	return nivel > 0 and bool(cfg().get("activo", false))


static func calidad(n: int) -> void:
	nivel = clampi(n, 0, 3)


static func _preset() -> Dictionary:
	return (cfg().get("presets", {}) as Dictionary).get(str(nivel), {"densidad_pct": 100, "detalle": 1, "sombras": true, "hasta": 110})


static func _cm(v: Variant) -> float:
	return float(v) / 100.0


static func _col(hexa: Variant) -> Color:
	return Color(String(hexa))


## Cuál de los dos especiales es el campo (o "" el común).
static func especial(def: Dictionary) -> String:
	if def.get("permite_ladera", false):
		return "anden"
	if int(def.get("bono_agua_pct", 0)) > 0:
		return "arrozal"
	return ""


## Datos del cultivo de un campo: el del especial, o el del pueblo.
static func cultivo_de(def: Dictionary, civ: String) -> Dictionary:
	var c := cfg()
	var esp := especial(def)
	var clave := ""
	if esp != "":
		clave = String((c["especiales"][esp] as Dictionary).get("cultivo", ""))
	if clave == "":
		clave = String(Piezas.por_pueblo(c["por_pueblo"], civ))
	var cu: Dictionary = (c["cultivos"] as Dictionary).get(clave, c["cultivos"]["maiz"])
	return cu


## Geometría común de las hileras de un campo: eje de los surcos (0 a lo largo de x), largo a lo
## largo (la) y de través (lt) del suelo útil, margen del lindero, paso entre hileras, cantidad de
## hileras y dónde empieza la primera (las mismas cuentas que hace el sombreador del suelo).
static func hileras(e: SimEntity, cu: Dictionary, ter: Dictionary) -> Dictionary:
	var anden := not ter.is_empty()
	var eje := Piezas.eje_campo(e)
	if anden:
		eje = 0 if not ter["eje_x"] else 1
	var tam := Vector2(e.w - 2.0 * INS, e.h - 2.0 * INS)
	if eje == 1:
		tam = Vector2(tam.y, tam.x)
	var m := 0.0 if anden else _cm(cfg()["suelo"]["lindero_cm"])
	var s := _cm(cu["surco_cm"])
	var n := maxi(1, int(floor((tam.y - 2.0 * m) / s)))
	var y0 := (tam.y - n * s) * 0.5
	return {"eje": eje, "la": tam.x, "lt": tam.y, "m": m, "s": s, "n": n, "y0": y0}


# ---------------------------------------------------------------- Materiales

## Material del suelo de un campo (por cultivo, bioma y especial; compartido).
static func mat_suelo(cu: Dictionary, skin: String, esp: String) -> ShaderMaterial:
	var key := "s_%s_%s_%s" % [str(cu.get("forma", "")), skin, esp]
	if _mats.has(key):
		return _mats[key]
	var c := cfg()
	var su: Dictionary = c["suelo"]
	var tinte := Color(1, 1, 1)
	var amb: Dictionary = Ambiente.of(skin).get("suelo", {})
	if amb.has("tierra"):
		tinte = Ambiente.col(amb["tierra"])
	var pb: Dictionary = c.get("por_bioma", {})
	var pk := skin if pb.has(skin) else Ambiente.como(skin)
	if pb.has(pk):
		tinte *= _col(pb[pk])
	var m := ShaderMaterial.new()
	m.shader = SH_SUELO
	m.set_shader_parameter("t_tierra", load(TEX_TIERRA) if ResourceLoader.exists(TEX_TIERRA) else null)
	m.set_shader_parameter("claro", _col(su["claro"]) * tinte)
	m.set_shader_parameter("oscuro", _col(su["oscuro"]) * tinte)
	m.set_shader_parameter("escala", 1.0 / maxf(0.1, float(su.get("escala_m", 1.3))))
	m.set_shader_parameter("relieve", float(su.get("relieve", 0.9)))
	m.set_shader_parameter("surcos", _cm(cu["surco_cm"]) if esp != "arrozal" else 0.0)
	m.set_shader_parameter("margen", 0.0 if esp == "anden" else _cm(su["lindero_cm"]))
	m.set_shader_parameter("lindero_color", _col(su["lindero_color"]) * tinte)
	m.set_shader_parameter("hoja", _col(cu["hoja"]))
	m.set_shader_parameter("maduro", _col(cu["maduro"]))
	m.set_shader_parameter("rastrojo", _col(cu["rastrojo"]))
	m.set_shader_parameter("canopia", float(su.get("canopia_pct", 55)) / 100.0)
	m.set_shader_parameter("lejos", float(_preset().get("hasta", 110)))
	m.set_shader_parameter("al_voleo", bool(cu.get("al_voleo", false)))
	if esp == "arrozal":
		var ar: Dictionary = c["especiales"]["arrozal"]
		m.set_shader_parameter("agua", true)
		m.set_shader_parameter("agua_color", _col(ar["agua"]))
		m.set_shader_parameter("bordo", _cm(ar["bordo_cm"]))
		m.set_shader_parameter("panos", int(ar.get("panos", 2)))
		m.set_shader_parameter("agua_canopia", float(ar.get("canopia_pct", 100)) / 100.0)
	_mats[key] = m
	return m


## Material de las matas de un cultivo (compartido).
static func mat_cultivo(cu: Dictionary) -> ShaderMaterial:
	var key := "c_%s" % str(cu.get("forma", ""))
	if _mats.has(key):
		return _mats[key]
	var et: Dictionary = cfg()["etapas"]
	var m := ShaderMaterial.new()
	m.shader = SH_CULTIVO
	m.set_shader_parameter("hoja", _col(cu["hoja"]))
	m.set_shader_parameter("maduro", _col(cu["maduro"]))
	m.set_shader_parameter("espiga", _col(cu["espiga"]))
	m.set_shader_parameter("rastrojo", _col(cu["rastrojo"]))
	m.set_shader_parameter("viento", float(cu.get("viento", 1.0)))
	m.set_shader_parameter("rastrojo_alto", float(et.get("alto_rastrojo_pct", 14)) / 100.0)
	_mats[key] = m
	return m


# ---------------------------------------------------------------- Suelo y lindero

## Suelo del campo con su material, el lindero (o los bordos del arrozal) y las estacas.
static func campo(e: SimEntity, civ: String, skin: String, o: Vector3) -> ArrayMesh:
	var cu := cultivo_de(e.def, civ)
	var esp := especial(e.def)
	var mesh := Piezas.campo(e, civ, o, mat_suelo(cu, skin, esp))
	if esp == "anden":
		return mesh # el borde son las terrazas de pirca
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var su: Dictionary = cfg()["suelo"]
	var ancho := _cm(su["lindero_cm"])
	var alto := _cm(su["lindero_alto_cm"])
	var c_lin := _col(su["lindero_color"])
	var c_pas := _col(su["pasto_color"])
	if esp == "arrozal":
		var ar: Dictionary = cfg()["especiales"]["arrozal"]
		ancho = _cm(ar["bordo_cm"])
		alto = _cm(ar["bordo_alto_cm"])
	# Lindero: un lomo de tierra con pasto por el borde del campo.
	var x0 := e.tx + INS + ancho * 0.5
	var z0 := e.ty + INS + ancho * 0.5
	var x1 := e.tx + e.w - INS - ancho * 0.5
	var z1 := e.ty + e.h - INS - ancho * 0.5
	var lados: Array = [[Vector2(x0, z0), Vector2(x1, z0)], [Vector2(x1, z0), Vector2(x1, z1)], [Vector2(x1, z1), Vector2(x0, z1)], [Vector2(x0, z1), Vector2(x0, z0)]]
	if esp == "arrozal":
		# Bordos en cruz: paños de agua (panos × panos).
		var p := maxi(1, int(cfg()["especiales"]["arrozal"].get("panos", 2)))
		for i in range(1, p):
			var fx := lerpf(x0, x1, float(i) / p)
			var fz := lerpf(z0, z1, float(i) / p)
			lados.append([Vector2(fx, z0), Vector2(fx, z1)])
			lados.append([Vector2(x0, fz), Vector2(x1, fz)])
	for l: Array in lados:
		_lomo(st, l[0], l[1], ancho, alto, c_lin, c_pas, o)
	# Estacas en las esquinas (mojones del campo).
	var hs := _cm(su.get("estacas_cm", 0))
	if hs > 0.0 and esp != "arrozal":
		var ce := _col(su.get("estaca_color", "6e5236"))
		for q: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]:
			_estaca(st, q, hs, ce, o)
	st.generate_tangents()
	st.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat_suelo(cu, skin, esp))
	return mesh


## Lomo de tierra de `a` a `b` (sigue el suelo): pie afuera, cresta con pasto, pie adentro.
static func _lomo(st: SurfaceTool, a: Vector2, b: Vector2, ancho: float, alto: float, c_lin: Color, c_pas: Color, o: Vector3) -> void:
	var d := b - a
	var largo := d.length()
	if largo < 0.01:
		return
	var u := d / largo
	var nrm := Vector2(-u.y, u.x)
	var pasos := maxi(2, int(ceil(largo / 0.2)))
	# --- proceso 120 (T2) --- perfil redondeado y bajo (de cerca era un murito de caras planas)
	var perfil := [[-0.5, 0.0], [-0.3, 0.45], [-0.1, 0.92], [0.1, 1.0], [0.3, 0.5], [0.5, 0.0]] # (través, alto)
	var filas: Array = []
	for i in pasos + 1:
		# Un poco más allá de las puntas, para que las esquinas se tapen.
		var t := lerpf(-ancho * 0.4, largo + ancho * 0.4, float(i) / pasos)
		var fila := []
		for pf: Array in perfil:
			var q := a + u * t + nrm * float(pf[0]) * ancho
			var ruido := Piezas._hp(q, 31) * 0.35 + 0.8
			var y := Piezas.H(q.x, q.y) + 0.03 + float(pf[1]) * alto * ruido
			fila.append(Vector3(q.x, y, q.y))
		filas.append(fila)
	for i in pasos:
		for j in perfil.size() - 1:
			var p00: Vector3 = filas[i][j]
			var p10: Vector3 = filas[i + 1][j]
			var p01: Vector3 = filas[i][j + 1]
			var p11: Vector3 = filas[i + 1][j + 1]
			var nn := (p01 - p00).cross(p10 - p00).normalized()
			if nn.y < 0.0:
				nn = -nn
			nn = nn.lerp(Vector3.UP, float(cfg()["suelo"].get("lindero_suave_pct", 35)) / 100.0).normalized()
			var cresta := j >= 1 and j <= perfil.size() - 3
			var k := 0.85 + 0.3 * Piezas._hp(Vector2(p00.x, p00.z), 7)
			var col := c_pas.lerp(c_lin, 0.35 * Piezas._hp(Vector2(p00.x, p00.z), 9)) * k if cresta else c_lin * k
			col.a = 1.0
			for q: Vector3 in [p00, p10, p11, p00, p11, p01]:
				st.set_normal(nn)
				st.set_color(col)
				st.set_uv(Vector2(q.x, q.z))
				st.set_uv2(Vector2(-1.0, 0.0))
				st.add_vertex(q - o)


## Estaca de esquina: un palo de cuatro caras, apenas torcido.
static func _estaca(st: SurfaceTool, q: Vector2, h: float, col: Color, o: Vector3) -> void:
	var g := Piezas.H(q.x, q.y) + 0.02
	var r := 0.022
	var lean := Vector3((Piezas._hp(q, 3) - 0.5) * 0.05, 0, (Piezas._hp(q, 4) - 0.5) * 0.05)
	var base := Vector3(q.x, g, q.y)
	var top := base + Vector3(0, h, 0) + lean
	var dirs := [Vector3(r, 0, r), Vector3(-r, 0, r), Vector3(-r, 0, -r), Vector3(r, 0, -r)]
	for i in 4:
		var a: Vector3 = dirs[i]
		var b: Vector3 = dirs[(i + 1) % 4]
		var nn := ((a + b) * 0.5).normalized()
		var cb := col * 0.7
		cb.a = 1.0
		for v: Array in [[base + a, cb], [base + b, cb], [top + b * 0.8, col], [base + a, cb], [top + b * 0.8, col], [top + a * 0.8, col]]:
			st.set_normal(nn)
			st.set_color(v[1])
			st.set_uv(Vector2((v[0] as Vector3).x, (v[0] as Vector3).y))
			st.set_uv2(Vector2(-1.0, 0.0))
			st.add_vertex((v[0] as Vector3) - o)


# ---------------------------------------------------------------- Matas

## Matas de un campo: una MultiMeshInstance3D con una instancia por mata, apoyada en su suelo.
## INSTANCE_CUSTOM: r = orden de cosecha (0..1, hilera por hilera en zigzag), g = azar.
static func cultivo(e: SimEntity, civ: String, o: Vector3) -> MultiMeshInstance3D:
	var cu := cultivo_de(e.def, civ)
	var esp := especial(e.def)
	var ter := Piezas.terrazas(e) if esp == "anden" else {}
	var hl := hileras(e, cu, ter)
	var pr := _preset()
	var dens := clampf(float(pr.get("densidad_pct", 100)) / 100.0, 0.1, 1.0)
	var paso := _cm(cu["paso_cm"]) / sqrt(dens) if dens < 1.0 else _cm(cu["paso_cm"])
	var alto := _cm(cu["alto_cm"])
	var eje: int = hl["eje"]
	var la: float = hl["la"]
	var lt: float = hl["lt"]
	var m: float = hl["m"]
	var s: float = hl["s"]
	var n: int = hl["n"]
	var y0: float = hl["y0"]
	var voleo: bool = cu.get("al_voleo", false)
	var bordo := 0.0
	var panos := 1
	if esp == "arrozal":
		bordo = _cm(cfg()["especiales"]["arrozal"]["bordo_cm"])
		panos = maxi(1, int(cfg()["especiales"]["arrozal"].get("panos", 2)))
		m = bordo
	var pts: Array = [] # [Vector3 mundo, orden, azar]
	# Hileras sobre los lomos del suelo (Granjas.hileras); con menos densidad, una de cada dos.
	var salto := 1
	if dens < 1.0 and not voleo and esp != "arrozal":
		salto = 2 if dens <= 0.55 else 1
		paso = _cm(cu["paso_cm"])
	var lomos: Array[int] = []
	for j in range(0, n, salto):
		lomos.append(j)
	var filas := lomos.size()
	var stride := s
	var por_fila := maxi(1, int(floor((la - 2.0 * m) / paso)))
	var fx0 := (la - por_fila * paso) * 0.5
	for k in filas:
		var bt := y0 + (lomos[k] + 0.5) * s
		if not ter.is_empty():
			var kk := (ter["alturas"] as Array).size()
			var fr := fmod(bt / lt * kk, 1.0)
			if fr < 0.2 or fr > 0.88:
				continue
		for i in por_fila:
			var ba := fx0 + (i + 0.5) * paso
			var q0 := Vector2(ba, bt)
			var jx := (Piezas._hp(q0 + Vector2(e.tx, e.ty), 1) - 0.5) * paso * (0.5 if voleo else 0.25)
			var jy := (Piezas._hp(q0 + Vector2(e.tx, e.ty), 2) - 0.5) * (stride * 0.9 if voleo else 0.03)
			var a := ba + jx
			var t := bt + jy
			if esp == "arrozal":
				# Fuera de los bordos (el del borde y los de adentro).
				var cerca := false
				for j in range(0, panos + 1):
					if absf(a - (m * 0.5 + (la - m) * float(j) / panos)) < bordo * 0.75 or absf(t - (m * 0.5 + (lt - m) * float(j) / panos)) < bordo * 0.75:
						cerca = true
				if cerca:
					continue
			var x := e.tx + INS + (a if eje == 0 else t)
			var z := e.ty + INS + (t if eje == 0 else a)
			var g := Piezas.suelo_campo(e, ter, x, z) - 0.012
			var along := a / la
			var orden := (float(k) + (along if k % 2 == 0 else 1.0 - along)) / float(filas)
			pts.append([Vector3(x, g, z), orden, Piezas._hp(Vector2(x, z), 5)])
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = malla_mata(String(cu["forma"]), int(pr.get("detalle", 1)))
	mm.instance_count = pts.size()
	for i in pts.size():
		var p: Array = pts[i]
		var az: float = p[2]
		var k := alto * (0.88 + 0.24 * az)
		var b := Basis(Vector3.UP, az * TAU * 3.0).scaled(Vector3(k, k, k))
		mm.set_instance_transform(i, Transform3D(b, (p[0] as Vector3) - o))
		mm.set_instance_custom_data(i, Color(float(p[1]), az, 0.0, 0.0))
	var mi := MultiMeshInstance3D.new()
	mi.name = "Cultivo"
	mi.multimesh = mm
	mi.material_override = mat_cultivo(cu)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(pr.get("sombras", true)) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var hasta := float(pr.get("hasta", 110))
	mi.visibility_range_end = hasta
	mi.visibility_range_end_margin = hasta * 0.15
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	# --- proceso 120 (T2) --- De cerca, otra malla de la mata (hojas con nervio y más tarjetas
	# cruzadas): un hijo con las mismas instancias, que se ve hasta `cerca` (presets → cerca).
	var cerca := float(pr.get("cerca", 0))
	var dc := int(pr.get("detalle_cerca", 2))
	if cerca > 0.0 and dc > int(pr.get("detalle", 1)) and pts.size() > 0:
		var mc := MultiMesh.new()
		mc.transform_format = MultiMesh.TRANSFORM_3D
		mc.use_custom_data = true
		mc.mesh = malla_mata(String(cu["forma"]), dc)
		mc.instance_count = mm.instance_count
		mc.buffer = mm.buffer
		var mic := MultiMeshInstance3D.new()
		mic.name = "CultivoCerca"
		mic.multimesh = mc
		mic.material_override = mi.material_override
		mic.cast_shadow = mi.cast_shadow
		mic.visibility_range_end = cerca
		mic.visibility_range_end_margin = cerca * 0.15
		mic.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		mi.visibility_range_begin = cerca
		mi.visibility_range_begin_margin = cerca * 0.15
		mi.add_child(mic)
	return mi


## Dónde trabaja el que cosecha: el frente de la cosecha (orden 0..1) en el mundo, y la dirección
## de la hilera. Lo usa la vista para poner al aldeano entre los surcos.
static func frente(e: SimEntity, civ: String, orden: float) -> Array:
	var cu := cultivo_de(e.def, civ)
	var ter := {}
	if especial(e.def) == "anden":
		var tc: Array = _ter.get(e.id, [])
		if tc.is_empty() or int(tc[0]) != e.tx or int(tc[1]) != e.ty:
			tc = [e.tx, e.ty, Piezas.terrazas(e)]
			_ter[e.id] = tc
		ter = tc[2]
	var hl := hileras(e, cu, ter)
	var n: int = hl["n"]
	var k := clampi(int(floor(orden * n)), 0, n - 1)
	var f := clampf(orden * n - k, 0.0, 1.0)
	if k % 2 == 1:
		f = 1.0 - f
	var la: float = hl["la"]
	var m := maxf(float(hl["m"]), 0.15)
	var a := lerpf(m, la - m, f)
	# Entre dos hileras (en el surco), del lado de la que sigue.
	var t := float(hl["y0"]) + (k + 1.0) * float(hl["s"])
	t = clampf(t, m, float(hl["lt"]) - m)
	var x := e.tx + INS + (a if hl["eje"] == 0 else t)
	var z := e.ty + INS + (t if hl["eje"] == 0 else a)
	var dir := Vector3(1, 0, 0) if hl["eje"] == 0 else Vector3(0, 0, 1)
	if k % 2 == 1:
		dir = -dir
	return [Vector3(x, 0, z), dir]


## Estado del cultivo para una fracción `u` del ciclo (0 recién sembrado, 1 todo cosechado):
## [crece, madura, cosecha, etapa] (etapa 0 semilla, 1 joven, 2 madura, 3 cosecha).
static func estado(u: float) -> Array:
	var et: Dictionary = cfg()["etapas"]
	var b := float(et.get("brota", 0.12))
	var j := float(et.get("joven", 0.38))
	var md := float(et.get("madura", 0.55))
	var a0 := float(et.get("alto_semilla_pct", 12)) / 100.0
	var a1 := float(et.get("alto_joven_pct", 55)) / 100.0
	u = clampf(u, 0.0, 1.0)
	if u < b:
		return [a0 * (0.4 + 0.6 * u / b), 0.0, 0.0, 0]
	if u < j:
		return [lerpf(a0, a1, (u - b) / (j - b)), 0.0, 0.0, 1]
	if u < md:
		var f := (u - j) / (md - j)
		return [lerpf(a1, 1.0, f), smoothstep(0.3, 1.0, f), 0.0, 2]
	return [1.0, 1.0, (u - md) / (1.0 - md), 3]


# ---------------------------------------------------------------- Mallas de las matas

## Malla de una mata (alto 1, en el espacio de la mata), compartida por todas las del cultivo.
## UV2.x: alto relativo del vértice (el viento y el crecimiento); COLOR.rgb: sombra y variación;
## COLOR.a: 0 hoja o tallo, 1 espiga, panoja, flor o mazorca.
static func malla_mata(forma: String, detalle: int) -> ArrayMesh:
	var key := "%s_%d" % [forma, detalle]
	if _mallas.has(key):
		return _mallas[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var full := detalle >= 1
	# --- proceso 120 (T2) --- detalle 2 (la malla de cerca): nervio en las hojas y tres tarjetas cruzadas
	var mc: Dictionary = cfg().get("mata_cerca", {})
	_pliegue = float(mc.get("pliegue_pct", 35)) / 100.0 if detalle >= 2 else 0.0
	_cruces = int(mc.get("cruces", 3)) if detalle >= 2 else 2
	var mas := float(mc.get("hojas_pct", 150)) / 100.0 if detalle >= 2 else 1.0
	match forma:
		"maiz", "sorgo":
			_tallo(st, Vector3.ZERO, Vector3(0, 0.9, 0), 0.035, 0.022, 0.0)
			var hojas := 6 if full else 4
			for i in hojas:
				var y := 0.18 + 0.62 * float(i) / hojas
				var ang := i * 2.4 + rng.randf() * 0.4
				_hoja(st, Vector3(0, y, 0), ang, 0.38 - 0.12 * float(i) / hojas, 0.16, 0.06, 0.012, 3 if full else 2, 0.0)
			if forma == "maiz":
				for i in 3:
					var ang := i * 2.1
					_hoja(st, Vector3(0, 0.9, 0), ang, 0.1, 0.12, 0.018, 0.006, 2, 1.0) # panoja (flor macho)
				_tallo(st, Vector3(0.03, 0.5, 0.0), Vector3(0.07, 0.68, 0.02), 0.05, 0.03, 1.0) # mazorca
			else:
				_tallo(st, Vector3(0, 0.88, 0), Vector3(0.01, 1.05, 0), 0.09, 0.06, 1.0) # panoja de sorgo
				_tallo(st, Vector3(0, 0.9, 0), Vector3(0.0, 1.03, 0.01), 0.07, 0.05, 1.0, PI * 0.5)
		"trigo":
			var tallos := 7 if full else 4
			for i in tallos:
				var ang := TAU * i / tallos + rng.randf() * 0.5
				var r := 0.04 + rng.randf() * 0.05
				var top := Vector3(cos(ang) * r * 2.2, 0.78 + rng.randf() * 0.18, sin(ang) * r * 2.2)
				_tallo(st, Vector3(cos(ang) * r * 0.3, 0, sin(ang) * r * 0.3), top, 0.016, 0.012, 0.0)
				_tallo(st, top, top + Vector3(cos(ang) * 0.03, 0.2, sin(ang) * 0.03), 0.045, 0.03, 1.0, ang) # espiga
			for i in (4 if full else 2):
				_hoja(st, Vector3(0, 0.05, 0), i * 1.7, 0.24, 0.22, 0.04, 0.008, 2, 0.0)
		"tef":
			var hojas := int((9 if full else 5) * mas)
			for i in hojas:
				_hoja(st, Vector3(0, 0.02, 0), TAU * i / hojas + rng.randf() * 0.4, 0.22 + rng.randf() * 0.1, 0.5 + rng.randf() * 0.15, 0.03, 0.006, 2, 0.0)
			var panojas := int((4 if full else 2) * mas)
			for i in panojas:
				var ang := TAU * i / float(panojas) + 0.4
				var b0 := Vector3(cos(ang) * 0.05, 0.55, sin(ang) * 0.05)
				_tallo(st, b0, b0 + Vector3(cos(ang) * 0.12, 0.42, sin(ang) * 0.12), 0.11, 0.04, 1.0, ang) # panoja suelta
		"arroz":
			# --- proceso 120 (T2) --- mata trasplantada: un manojo más parado (se ve el agua entre matas)
			var hojas := int((8 if full else 5) * mas)
			for i in hojas:
				_hoja(st, Vector3(0, 0.02, 0), TAU * i / hojas + rng.randf() * 0.3, 0.17 + rng.randf() * 0.06, 0.78 + rng.randf() * 0.15, 0.035, 0.006, 3 if full else 2, 0.0)
			for i in (3 if full else 2):
				_hoja(st, Vector3(0, 0.8, 0), i * 2.1 + 0.5, 0.2, 0.08, 0.04, 0.02, 3, 1.0, -0.25) # panoja que cae
		"mandioca":
			_tallo(st, Vector3.ZERO, Vector3(0.02, 0.78, 0), 0.03, 0.02, 0.0)
			var pisos := 3 if full else 2
			for t in pisos:
				var y := 0.55 + 0.4 * float(t) / pisos
				var giro := t * 0.6
				for f in 5:
					var ang := giro + TAU * f / 5.0
					_hoja(st, Vector3(0.02, y, 0), ang, 0.12, 0.02, 0.012, 0.01, 1, 1.0) # pecíolo rojizo
					var p0 := Vector3(0.02 + cos(ang) * 0.12, y + 0.02, sin(ang) * 0.12)
					for g in (3 if full else 2):
						_hoja(st, p0, ang + (g - 1) * 0.45, 0.26, 0.02, 0.07, 0.015, 2, 0.0, -0.12)
		"papa":
			var hojas := 10 if full else 6
			for i in hojas:
				var ang := i * 2.39996
				var y := 0.08 + 0.5 * rng.randf()
				_hoja(st, Vector3(0, y, 0), ang, 0.34 + rng.randf() * 0.12, 0.25, 0.16, 0.06, 2, 0.0)
			for i in (3 if full else 1):
				var ang := i * 2.1 + 0.3
				var p := Vector3(cos(ang) * 0.12, 0.88, sin(ang) * 0.12)
				_tallo(st, p, p + Vector3(0, 0.12, 0), 0.08, 0.08, 1.0, ang) # flor
		_:
			_tallo(st, Vector3.ZERO, Vector3(0, 1, 0), 0.06, 0.02, 0.0)
	_pliegue = 0.0
	_cruces = 2
	var mesh := st.commit()
	_mallas[key] = mesh
	return mesh


static var _pliegue := 0.0 # --- proceso 120 --- alto del nervio de la hoja (fracción del ancho)
static var _cruces := 2 # tarjetas cruzadas de cada tallo o espiga


## Vértice de la mata: COLOR con la sombra al pie (oclusión) y el tipo de parte en alfa.
static func _v(st: SurfaceTool, p: Vector3, n: Vector3, cabeza: float) -> void:
	var ao := clampf(0.55 + p.y * 0.6, 0.55, 1.05)
	st.set_normal(n)
	st.set_color(Color(ao, ao, ao, cabeza))
	st.set_uv2(Vector2(clampf(p.y, 0.0, 1.2), 0.0))
	st.add_vertex(p)


## Tallo o espiga: dos cuadriláteros cruzados de `a` a `b` (ancho wa abajo, wb arriba).
static func _tallo(st: SurfaceTool, a: Vector3, b: Vector3, wa: float, wb: float, cabeza: float, giro := 0.0) -> void:
	for k in _cruces:
		var ang := giro + k * PI / _cruces
		var side := Vector3(cos(ang), 0, sin(ang))
		var nn := side.cross(b - a).normalized().lerp(Vector3.UP, 0.3).normalized()
		var q := [a - side * wa * 0.5, a + side * wa * 0.5, b + side * wb * 0.5, b - side * wb * 0.5]
		for idx in [0, 1, 2, 0, 2, 3]:
			_v(st, q[idx], nn, cabeza)


## Hoja curva: sale de `base` hacia el ángulo `ang`, se aleja `largo`, sube `sube` y cae al final
## (`cae` < 0 la dobla hacia abajo); ancho de wa a wb en `segs` tramos.
static func _hoja(st: SurfaceTool, base: Vector3, ang: float, largo: float, sube: float, wa: float, wb: float, segs: int, cabeza: float, cae := -0.06) -> void:
	var dir := Vector3(cos(ang), 0, sin(ang))
	var side := Vector3(-dir.z, 0, dir.x)
	var pts: Array[Vector3] = []
	for i in segs + 1:
		var t := float(i) / segs
		pts.append(base + dir * largo * t + Vector3(0, sube * sin(t * PI * 0.5) + cae * t * t * 2.0, 0))
	for i in segs:
		var t0 := float(i) / segs
		var t1 := float(i + 1) / segs
		var w0 := lerpf(wa, wb, t0) * 0.5
		var w1 := lerpf(wa, wb, t1) * 0.5
		var a := pts[i]
		var b := pts[i + 1]
		var nn := side.cross(b - a).normalized()
		if nn.y < 0.0:
			nn = -nn
		nn = nn.lerp(Vector3.UP, 0.35).normalized()
		if _pliegue > 0.0:
			# --- proceso 120 --- hoja con nervio: dos mitades que se levantan hacia el medio
			var ua := Vector3.UP * w0 * 2.0 * _pliegue
			var ub := Vector3.UP * w1 * 2.0 * _pliegue
			var ma := a + ua
			var mb := b + ub
			var n1 := (nn + side * 0.45).normalized()
			var n2 := (nn - side * 0.45).normalized()
			for qq: Array in [[a - side * w0, ma, mb, b - side * w1, n2], [ma, a + side * w0, b + side * w1, mb, n1]]:
				for idx in [0, 1, 2, 0, 2, 3]:
					_v(st, qq[idx], qq[4], cabeza)
			continue
		var q := [a - side * w0, a + side * w0, b + side * w1, b - side * w1]
		for idx in [0, 1, 2, 0, 2, 3]:
			_v(st, q[idx], nn, cabeza)

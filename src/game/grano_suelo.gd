class_name GranoSuelo
extends RefCounted
## --- arte y detalle (proceso/81, C-127 a) --- Grano suelto en todo el mapa, como el del AoE4:
## piedritas, matas secas, pastitos, helechos chicos, florcitas y hojarasca con ramitas, pocos y
## repartidos, más chicos que el detalle del suelo de la etapa 16 (DetalleSuelo, una cosa por
## casilla). Lo que da el «grano» a la distancia de la cámara no es la textura del suelo (los
## mipmaps la promedian) sino estos objetos sueltos.
##
## Todo en datos (data/arte_vegetacion.json → grano): qué cosas y cuántas por casilla, según lo
## seco del terreno (reglas.json → terrenos.*.seco) y lo propio de cada bioma; los colores, del
## bioma (ambiente.json → detalle) y apagados. La densidad depende del preset (graficos.json →
## efectos.*.grano): cada objeto tiene un nivel y cada MultiMesh dibuja solo hasta el nivel del
## preset (visible_instance_count), así cambiar el preset no rehace nada. Mismo material que el
## detalle del suelo (viento, niebla y recuerdo). Solo imagen: la simulación no lo lee.

enum { PIEDRITAS, SECA, PASTITO, HELECHO, FLORCITAS, HOJARASCA }
const NOMBRES := ["piedritas", "seca", "pastito", "helecho", "florcitas", "hojarasca"]
const BLOQUE := 16

## Nivel del preset (0 = apagado; 1, 2, 3 cada vez más denso). Lo pone Graficos.aplicar.
static var nivel := 3
static var _vivos: Array = [] # [MultiMesh, [cuántas hasta el nivel 1, 2, 3]] de la partida actual

var _en := {} # casilla -> [[multimesh, índice, transform]]


static func cfg() -> Dictionary:
	return Vegetacion.cfg().get("grano", {})


## Cambia la densidad de todo lo armado (sin rehacer: solo cuántas se dibujan).
static func calidad(n: int) -> void:
	nivel = clampi(n, 0, 3)
	var vivos: Array = []
	for v: Array in _vivos:
		var mm: MultiMesh = v[0]
		if not is_instance_valid(mm):
			continue
		vivos.append(v)
		var hasta: Array = v[1]
		mm.visible_instance_count = 0 if nivel == 0 else int(hasta[nivel - 1])
	_vivos = vivos


## Arma el grano del mapa en `padre` (la vista). `libre(tx, ty)` dice si la casilla se puede usar.
func armar(padre: Node3D, sim: Sim, material: Material) -> void:
	var g := cfg()
	if g.is_empty() or not bool(g.get("activo", true)) or not Ambiente.realismo_on:
		return
	_vivos = []
	var map := sim.map
	var n := map.n
	var det: Dictionary = Ambiente.of(sim.skin)["detalle"]
	var seco := clampf(float(sim.terrain_def().get("seco", 10)) / 100.0, 0.0, 1.0)
	# Pesos de cada cosa: los del terreno húmedo y los del seco, mezclados por lo seco del
	# terreno; el bioma pisa lo que quiera (grano.terrenos).
	var ph: Dictionary = g.get("pesos_humedo", {})
	var ps: Dictionary = g.get("pesos_seco", {})
	var pt: Dictionary = g.get("terrenos", {}).get(sim.skin, g.get("terrenos", {}).get(Ambiente.como(sim.skin), {}))
	var pesos: Array[float] = []
	var total := 0.0
	for k: String in NOMBRES:
		var w := float(pt.get(k, lerpf(float(ph.get(k, 0)), float(ps.get(k, 0)), seco)))
		pesos.append(maxf(w, 0.0))
		total += maxf(w, 0.0)
	if total <= 0.0:
		return
	var por_casilla: Array = g.get("por_casilla", [0.6, 1.3, 2.2]) # cuántas por casilla hasta cada nivel
	var maximo := float(por_casilla[por_casilla.size() - 1])
	var lad_k := float(g.get("ladera_piedritas_pct", 250)) / 100.0
	var esc: Array = g.get("escala", [0.8, 1.3])
	var mallas := _mallas(det, g, sim.skin)
	var nb := ceili(n / float(BLOQUE))
	var listas := [] # bloque * tipos + tipo -> [[nivel, transform, tx, ty, brillo]]
	listas.resize(nb * nb * NOMBRES.size())
	for i in listas.size():
		listas[i] = []
	var rng := RandomNumberGenerator.new()
	for ty in n:
		for tx in n:
			if map.occupant(tx, ty) != -1 or map.water[ty * n + tx] != 0:
				continue
			rng.seed = hash(Vector2i(tx, ty)) ^ 0x5bd1e995
			var cuantas := int(floor(maximo + rng.randf()))
			var ladera := map.is_slope(tx, ty) or map.rock[ty * n + tx] != 0
			for j in cuantas:
				# El nivel en que aparece: el primero cuyo tope por casilla la incluye.
				var u := rng.randf() * maximo
				var nv := 1
				while nv < por_casilla.size() and u >= float(por_casilla[nv - 1]):
					nv += 1
				var kind := _elegir(pesos, total, rng.randf())
				if ladera and rng.randf() < 1.0 - 1.0 / lad_k:
					kind = PIEDRITAS
				var x := tx + rng.randf()
				var z := ty + rng.randf()
				var s := rng.randf_range(float(esc[0]), float(esc[1]))
				var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, WorldView.height_at(x, z) - 0.008, z))
				var b := rng.randf_range(0.8, 1.08)
				var blk := (ty / BLOQUE) * nb + tx / BLOQUE
				listas[blk * NOMBRES.size() + kind].append([nv, t, tx, ty, b])
	var hasta_fin := float(g.get("hasta", 70))
	for li in listas.size():
		var lista: Array = listas[li]
		if lista.is_empty():
			continue
		lista.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mallas[li % NOMBRES.size()]
		mm.instance_count = lista.size()
		var hasta := [0, 0, 0]
		for i in lista.size():
			var it: Array = lista[i]
			mm.set_instance_transform(i, it[1])
			mm.set_instance_color(i, Color(it[4], it[4], it[4]))
			for nv in range(int(it[0]), 4):
				hasta[nv - 1] = i + 1
			var key := Vector2i(it[2], it[3])
			if not _en.has(key):
				_en[key] = []
			_en[key].append([mm, i, it[1]])
		mm.visible_instance_count = 0 if nivel == 0 else int(hasta[nivel - 1])
		_vivos.append([mm, hasta])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Grano"
		mmi.multimesh = mm
		mmi.material_override = material
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = hasta_fin
		mmi.visibility_range_end_margin = 8.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		padre.add_child(mmi)


## Edificio nuevo: lo de su huella se esconde.
func ocultar(x0: int, y0: int, w: int, h: int) -> void:
	for j in range(y0, y0 + h):
		for i in range(x0, x0 + w):
			for it: Array in _en.get(Vector2i(i, j), []):
				(it[0] as MultiMesh).set_instance_transform(it[1], Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
			_en.erase(Vector2i(i, j))


## El suelo cambió de alto (se aplanó un cimiento): lo de alrededor lo sigue.
func reasentar(x0: int, y0: int, x1: int, y1: int) -> void:
	for j in range(y0, y1):
		for i in range(x0, x1):
			for it: Array in _en.get(Vector2i(i, j), []):
				var t: Transform3D = it[2]
				t.origin.y = WorldView.height_at(t.origin.x, t.origin.z) - 0.008
				it[2] = t
				(it[0] as MultiMesh).set_instance_transform(it[1], t)


static func _elegir(pesos: Array[float], total: float, r: float) -> int:
	var acc := 0.0
	for i in pesos.size():
		acc += pesos[i] / total
		if r < acc:
			return i
	return pesos.size() - 1


# ---------------------------------------------------------------- Mallas

## Una malla por cosa, con los colores del bioma apagados (grano.saturacion_pct).
static func _mallas(det: Dictionary, g: Dictionary, terreno: String) -> Array:
	var sat := float(g.get("saturacion_pct", 70)) / 100.0
	var ap := func(c: Color) -> Color:
		var l := c.get_luminance()
		return Color(lerpf(l, c.r, sat), lerpf(l, c.g, sat), lerpf(l, c.b, sat), c.a)
	var pasto: Array = Ambiente.cols(det.get("pasto", ["5a7d36"]))
	var seca: Array = Ambiente.cols(det.get("seco", ["a39556"]))
	var flores: Array = Ambiente.cols(g.get("flores", {}).get(terreno, det.get("flores", ["e8d25a"])))
	var piedra := Ambiente.col(g.get("piedra", det.get("piedras", "8f8a80")))
	var hel: Dictionary = g.get("helecho", {})
	var helecho := Ambiente.col(hel.get(terreno, hel.get("_", "4e6a34")))
	var hojas: Array = Ambiente.cols(g.get("hojarasca", ["7a5c3a", "8f7046", "5e4a32"]))
	var out := []
	for kind in NOMBRES.size():
		var rng := RandomNumberGenerator.new()
		rng.seed = 104729 * (kind + 3)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		match kind:
			PIEDRITAS:
				for i in 5:
					var a := rng.randf() * TAU
					var r := sqrt(rng.randf()) * 0.13
					var rad := rng.randf_range(0.012, 0.03)
					var tono := piedra.darkened(rng.randf_range(-0.12, 0.3))
					_piedrita(st, Vector3(cos(a) * r, 0.0, sin(a) * r), rad, rng, ap.call(tono))
			SECA:
				for i in 7:
					DetalleSuelo._blade(st, rng, 0.035, 0.06, 0.13, 0.022, ap.call(seca[i % seca.size()]), 0.5)
			PASTITO:
				for i in 8:
					var c: Color = pasto[i % pasto.size()]
					DetalleSuelo._blade(st, rng, 0.04, 0.05, 0.11, 0.02, ap.call(c.lerp(seca[0], rng.randf() * 0.35)), 0.45)
			HELECHO:
				for i in 6:
					_fronda(st, rng, ap.call(helecho.lightened(rng.randf_range(-0.08, 0.12))))
			FLORCITAS:
				for i in 5:
					var at := DetalleSuelo._blade(st, rng, 0.05, 0.06, 0.1, 0.016, ap.call(pasto[i % pasto.size()]), 0.2)
					DetalleSuelo._head(st, at, 0.018, flores[(i + rng.randi() % 3) % flores.size()])
			HOJARASCA:
				for i in 8:
					var a := rng.randf() * TAU
					var r := sqrt(rng.randf()) * 0.16
					var c: Color = hojas[i % hojas.size()]
					_hoja_suelo(st, Vector3(cos(a) * r, 0.004, sin(a) * r), rng.randf_range(0.02, 0.035), rng.randf() * TAU, ap.call(c.lightened(rng.randf_range(-0.1, 0.12))))
				for i in 2:
					_ramita(st, rng, Ambiente.col("4a3a2a").lightened(rng.randf() * 0.15))
		st.index()
		out.append(st.commit())
	return out


## Piedrita de ocho caras (un octaedro aplastado y torcido): pocas caras, se lee de lejos.
static func _piedrita(st: SurfaceTool, at: Vector3, r: float, rng: RandomNumberGenerator, c: Color) -> void:
	var cl := c.srgb_to_linear()
	cl.a = 0.0 # piedra: no se mece
	var top := at + Vector3(rng.randf_range(-0.3, 0.3) * r, r * rng.randf_range(0.6, 0.95), rng.randf_range(-0.3, 0.3) * r)
	var bot := at + Vector3(0, -r * 0.4, 0)
	var ring: Array[Vector3] = []
	var a0 := rng.randf() * TAU
	for i in 4:
		var a := a0 + i * TAU / 4.0 + rng.randf_range(-0.3, 0.3)
		var k := rng.randf_range(0.8, 1.35)
		ring.append(at + Vector3(cos(a) * r * k, r * 0.15, sin(a) * r * k))
	for i in 4:
		var p := ring[i]
		var q := ring[(i + 1) % 4]
		for tri in [[top, q, p], [bot, p, q]]:
			_cara(st, tri[0], tri[1], tri[2], at, cl)


## Una cara con la normal hacia afuera de `centro` y el orden de los vértices que Godot toma
## como frente (horario visto desde afuera): con cull_disabled, la de atrás se ve oscura.
static func _cara(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, centro: Vector3, cl: Color) -> void:
	var nrm := (b - a).cross(c - a).normalized()
	if nrm.dot((a + b + c) / 3.0 - centro) < 0.0:
		nrm = -nrm
	else:
		var t := b
		b = c
		c = t
	for v: Vector3 in [a, b, c]:
		st.set_color(cl)
		st.set_normal(nrm)
		st.add_vertex(v)


## Triángulo que mira hacia arriba (frente visto desde la cámara), con color por vértice.
static func _tri_arriba(st: SurfaceTool, a: Vector3, ca: Color, b: Vector3, cb: Color, c: Vector3, cc: Color) -> void:
	if (b - a).cross(c - a).y > 0.0:
		DetalleSuelo._tri(st, a, ca, c, cc, b, cb)
	else:
		DetalleSuelo._tri(st, a, ca, b, cb, c, cc)


## Fronda de helecho chico: un raquis que se arquea hacia afuera con folíolos de cada lado.
static func _fronda(st: SurfaceTool, rng: RandomNumberGenerator, c: Color) -> void:
	var a := rng.randf() * TAU
	var dir := Vector3(cos(a), 0.0, sin(a))
	var lado := Vector3(-dir.z, 0.0, dir.x)
	var largo := rng.randf_range(0.11, 0.17)
	var alto := rng.randf_range(0.05, 0.09)
	var prev := Vector3(dir.x * 0.01, 0.0, dir.z * 0.01)
	const SEG := 4
	for i in SEG:
		var t := float(i + 1) / SEG
		var p := dir * largo * t + Vector3(0, alto * sin(t * PI * 0.8), 0)
		var w := 0.03 * (1.0 - t * 0.7)
		var cc := c.darkened(0.3 * (1.0 - t))
		# Dos folíolos (uno a cada lado) por tramo, un poco caídos.
		_tri_arriba(st, prev, cc, p, cc, (prev + p) * 0.5 + lado * w - Vector3(0, 0.008, 0), cc.lightened(0.08))
		_tri_arriba(st, p, cc, prev, cc, (prev + p) * 0.5 - lado * w - Vector3(0, 0.008, 0), cc.lightened(0.08))
		prev = p


## Hoja caída: un triángulo chato apoyado en el suelo.
static func _hoja_suelo(st: SurfaceTool, at: Vector3, s: float, giro: float, c: Color) -> void:
	var cl := c.srgb_to_linear()
	cl.a = 0.0
	var d := Vector3(cos(giro), 0, sin(giro))
	var l := Vector3(-d.z, 0, d.x)
	for v: Vector3 in [at - d * s, at + d * s, at + l * s * 0.45, at - d * s, at - l * s * 0.45, at + d * s]:
		st.set_color(cl)
		st.set_normal(Vector3.UP)
		st.add_vertex(v)


## Ramita caída: una tira fina y oscura.
static func _ramita(st: SurfaceTool, rng: RandomNumberGenerator, c: Color) -> void:
	var cl := c.srgb_to_linear()
	cl.a = 0.0
	var a := rng.randf() * TAU
	var d := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.06, 0.11)
	var l := Vector3(-d.z, 0, d.x).normalized() * 0.006
	var o := Vector3(rng.randf_range(-0.08, 0.08), 0.006, rng.randf_range(-0.08, 0.08))
	for v: Vector3 in [o - d - l, o + d - l, o + d + l, o - d - l, o + d + l, o - d + l]:
		st.set_color(cl)
		st.set_normal(Vector3.UP)
		st.add_vertex(v)

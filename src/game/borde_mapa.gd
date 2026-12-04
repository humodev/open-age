class_name BordeMapa
extends Node3D
## El paisaje sigue más allá del mapa jugable, como AoE4 (proceso/76-realismo): un anillo de
## terreno de baja resolución, sin detalle de pasto, con árboles y piedras sueltas, que se
## oscurece hasta el negro. La línea pintada del límite y el oscurecido los dibuja el
## shader del suelo (ground.gdshader, uniforms borde_*). Solo imagen: la simulación, el
## minimapa y la cámara no lo ven. Los valores están en data/ambiente.json → borde.

var view: WorldView
var cfg: Dictionary
var ancho := 0 # casillas de paisaje fuera del mapa
var _n := 0
var _vh := PackedFloat32Array() # alturas del anillo, (n + 2·ancho + 1)²
var _vn := 0
var _arboles: Array = [] # [multimesh, índice, transform, casilla del borde, color, estado]
var _fog_t := 0.0


## Arma el anillo con las alturas del terreno ya hechas (WorldView._vh).
func armar(v: WorldView, c: Dictionary) -> void:
	view = v
	cfg = c
	_n = v.sim.map.n
	ancho = int(cfg.get("ancho", 40))
	if ancho <= 0:
		return
	_alturas()
	_mallas()
	_arboles_y_piedras()


## Altura del paisaje en el vértice (i, j) de casillas, con i y j que pueden caer fuera del mapa.
func altura(i: int, j: int) -> float:
	return _vh[(j + ancho) * _vn + i + ancho]


## Distancia fuera del mapa (casillas) de un punto; 0 adentro.
func _fuera(x: float, z: float) -> float:
	var ox := maxf(maxf(-x, x - _n), 0.0)
	var oz := maxf(maxf(-z, z - _n), 0.0)
	return sqrt(ox * ox + oz * oz)


## Oscuridad del paisaje a una distancia del borde (0 claro, 1 negro), como en el shader.
func oscuridad(d: float) -> float:
	var a := float(cfg.get("oscuro_desde_cm", 0)) / 100.0
	var b := float(cfg.get("oscuro_hasta_cm", 2200)) / 100.0
	var t := clampf((d - a) / maxf(b - a, 0.01), 0.0, 1.0)
	var s := t * t * (3.0 - 2.0 * t)
	var u := clampf(d / 1.2, 0.0, 1.0)
	var salto := float(cfg.get("salto", 35)) / 100.0 * u * u * (3.0 - 2.0 * u)
	return 1.0 - (1.0 - s) * (1.0 - s) * (1.0 - salto)


func _alturas() -> void:
	var vh := WorldView._vh
	var mvn := _n + 1
	_vn = _n + 2 * ancho + 1
	_vh.resize(_vn * _vn)
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.seed = hash(view.sim.terrain) ^ 0x5eed
	noise.frequency = float(cfg.get("frecuencia_milesimas", 35)) / 1000.0
	noise.fractal_octaves = 3
	var relieve := float(cfg.get("relieve_cm", 260)) / 100.0
	# Nivel medio de la orilla del mapa (sin agua): hacia ahí van las lomas de afuera.
	var acc := 0.0
	var cnt := 0
	for k in mvn:
		for h in [vh[k], vh[_n * mvn + k], vh[k * mvn], vh[k * mvn + _n]]:
			if h > -0.3:
				acc += h
				cnt += 1
	var medio := acc / maxf(cnt, 1)
	for j in range(-ancho, _n + ancho + 1):
		for i in range(-ancho, _n + ancho + 1):
			var cx := clampi(i, 0, _n)
			var cz := clampi(j, 0, _n)
			var he: float = vh[cz * mvn + cx]
			var d := _fuera(i, j)
			var h := he
			if d > 0.0:
				# El cauce que sale del mapa sigue un trecho antes de subir.
				var t := smoothstep(2.0, ancho * 0.6, d) if he > -0.3 else smoothstep(ancho * 0.25, ancho * 0.7, d)
				h = lerpf(he, medio, t * 0.6) + (noise.get_noise_2d(i, j) * 0.7 + 0.35) * relieve * t
			_vh[(j + ancho) * _vn + i + ancho] = h


## Trozos de malla de `trozo` casillas, solo con las casillas de fuera del mapa.
func _mallas() -> void:
	var trozo := int(cfg.get("trozo", 32))
	var lo := -ancho
	var hi := _n + ancho
	var z0 := lo
	while z0 < hi:
		var x0 := lo
		while x0 < hi:
			_trozo(x0, z0, mini(x0 + trozo, hi), mini(z0 + trozo, hi))
			x0 += trozo
		z0 += trozo


func _trozo(x0: int, z0: int, x1: int, z1: int) -> void:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var idx := PackedInt32Array()
	var w := x1 - x0 + 1
	for j in range(z0, z1 + 1):
		for i in range(x0, x1 + 1):
			verts.append(Vector3(i, altura(i, j), j))
			var hl := altura(maxi(i - 1, -ancho), j)
			var hr := altura(mini(i + 1, _n + ancho), j)
			var hu := altura(i, maxi(j - 1, -ancho))
			var hd := altura(i, mini(j + 1, _n + ancho))
			norms.append(Vector3(hl - hr, 2.0, hu - hd).normalized())
	for j in range(z0, z1):
		for i in range(x0, x1):
			if i >= 0 and i < _n and j >= 0 and j < _n:
				continue # adentro del mapa dibuja el terreno de siempre
			var a := (j - z0) * w + (i - x0)
			# Mismo orden que WorldView._rebuild_chunk.
			idx.append_array([a, a + 1, a + w + 1, a, a + w + 1, a + w])
	if idx.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = view.ground_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


## Árboles y piedras sueltas: más donde el mapa tiene monte cerca del borde, en manchas, y nada
## donde ya es negro. Sin sombra; el color de instancia lleva el oscurecido.
func _arboles_y_piedras() -> void:
	var sim := view.sim
	var n := _n
	var monte := PackedByteArray()
	monte.resize(n * n)
	var kinds: Array = sim.terrain_def().get("arboles", [0, 1])
	for e in sim.entities:
		if e.is_resource() and e.type == "arbol" and sim.map.in_bounds(e.tx, e.ty):
			monte[e.ty * n + e.tx] = 1
	var manchas := FastNoiseLite.new()
	manchas.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	manchas.seed = hash(sim.terrain) ^ 0xb05
	manchas.frequency = 0.06
	var suelto := float(cfg.get("arboles_pct", 8)) / 100.0
	var bosque := float(cfg.get("arboles_bosque_pct", 50)) / 100.0
	var rocas := float(cfg.get("rocas_pct", 1)) / 100.0
	var hasta := float(cfg.get("arboles_hasta_cm", 2000)) / 100.0
	var ev: Dictionary = sim.data.reglas.get("escala_visual", {})
	var tk := Vector2(float(ev.get("arbol_ancho_pct", 100)), float(ev.get("arbol_alto_pct", 100))) / 100.0
	# Por especie (la última, las piedras) y por trozo de `trozo_arboles` casillas: así lo que queda
	# fuera de cámara se descarta (un MultiMesh de todo el anillo nunca se descartaba).
	var listas := {} # Vector3i(especie, trozo x, trozo z) -> [[transform, casilla, color]]
	var ta := int(cfg.get("trozo_arboles", 16))
	for j in range(-ancho, n + ancho):
		for i in range(-ancho, n + ancho):
			var d := _fuera(i + 0.5, j + 0.5)
			if d <= 0.6 or d > hasta:
				continue
			var hsh := WorldView._hash((i + 4096) * 7919 + (j + 4096) * 104729 + 31)
			var r := float(hsh % 1000) / 1000.0
			# Monte del mapa a menos de 4 casillas de la orilla más cercana.
			var cx := clampi(i, 0, n - 1)
			var cz := clampi(j, 0, n - 1)
			var cerca := 0
			for dz in range(-3, 4):
				for dx in range(-3, 4):
					var qx := clampi(cx + dx, 0, n - 1)
					var qz := clampi(cz + dz, 0, n - 1)
					cerca += monte[qz * n + qx]
			var p_monte := clampf(cerca / 20.0, 0.0, 1.0) * (1.0 - smoothstep(4.0, 14.0, d))
			var p_mancha := bosque if manchas.get_noise_2d(i, j) > 0.25 else suelto
			var p := maxf(p_monte * float(cfg.get("arboles_monte_pct", 50)) / 100.0, p_mancha)
			var h0 := altura(i, j)
			if h0 < -0.25:
				continue # cauce
			var x := i + 0.05 + float((hsh / 1000) % 90) / 100.0 # sin filas: casi toda la casilla
			var z := j + 0.05 + float((hsh / 90000) % 90) / 100.0
			var y := lerpf(lerpf(altura(i, j), altura(i + 1, j), x - i), lerpf(altura(i, j + 1), altura(i + 1, j + 1), x - i), z - j)
			var kind := -1
			if r < p:
				kind = (hsh / 7) % kinds.size()
			elif r > 1.0 - rocas:
				kind = kinds.size()
			if kind < 0:
				continue
			var s := 0.82 + float(hsh % 45) / 100.0
			var b: Basis
			if kind < kinds.size():
				b = Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(s * tk.x, s * tk.y * (0.9 + float(hsh % 23) / 100.0), s * tk.x))
			else:
				b = Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(s * 1.3, s * (0.8 + float(hsh % 50) / 100.0), s * 1.3))
				y -= 0.3
			var luz := 1.0 - oscuridad(d)
			var tono := 0.86 + float((hsh / 3) % 22) / 100.0
			var key := Vector3i(kind, floori(float(i) / ta), floori(float(j) / ta))
			if not listas.has(key):
				listas[key] = []
			listas[key].append([Transform3D(b, Vector3(x, y, z)), Vector2i(cx, cz), Color(tono * luz, tono * luz * (0.97 + float((hsh / 5) % 6) / 100.0), tono * luz * 0.96)])
	for key: Vector3i in listas:
		var lista: Array = listas[key]
		var k := key.x
		var mesh: Mesh = Meshes.tree_mesh(int(kinds[k])) if k < kinds.size() else Meshes.rock_mesh("penasco")
		if k < kinds.size() and Vegetacion.lista(): # --- realismo 2 (proceso/78) --- la especie de la región, de lejos
			var nm := view.sim.map.n
			var rg := view.region_en(clampi(int((key.y + 0.5) * ta), 0, nm - 1), clampi(int((key.z + 0.5) * ta), 0, nm - 1))
			var vm := Vegetacion.arbol(Vegetacion.especie(rg, int(kinds[k])), (key.y + key.z) & 1, true)
			if vm != null:
				mesh = vm
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = lista.size()
		for q in lista.size():
			var it: Array = lista[q]
			mm.set_instance_transform(q, it[0])
			mm.set_instance_color(q, it[2])
			_arboles.append([mm, q, it[0], it[1], it[2], -1])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.lod_bias = 0.1 # de lejos y a oscuras: el detalle más bajo
		add_child(mmi)


## Con niebla, lo de afuera sigue a la casilla del borde más cercana: sin explorar no se ve,
## explorado y fuera de la vista se atenúa (como los árboles del mapa).
func niebla(local: int, delta: float) -> void:
	_fog_t -= delta
	if _fog_t > 0.0:
		return
	_fog_t = 0.4
	var fog := view.sim.fog
	for a in _arboles:
		var t: Vector2i = a[3]
		var st := fog.state(local, t.x, t.y)
		if st == a[5]:
			continue
		a[5] = st
		var mm: MultiMesh = a[0]
		if st == 0:
			mm.set_instance_transform(a[1], Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
		else:
			mm.set_instance_transform(a[1], a[2])
			var c: Color = a[4]
			mm.set_instance_color(a[1], c if st == 2 else Color(c.r * 0.42, c.g * 0.44, c.b * 0.48))

class_name Vegetacion
## Vegetación realista por región (proceso/78-realismo-2; data/arte_vegetacion.json). Arma cada
## especie con un tronco y ramas de corteza (Poly Haven, CC0) y racimos de tarjetas con la
## textura de hojas de la especie (FLUX local, tools/vegetacion_texturas.py), con dos niveles
## de detalle (cerca y lejos). Las mallas salen siempre iguales (semilla por especie y variante)
## y quedan en caché. Solo imagen: la simulación no sabe de especies.
##
## Las mallas tienen dos superficies: 0 corteza (corteza.gdshader) y 1 hojas (follaje.gdshader).
## UV2: x cuánto aletea con el viento, y la oclusión (oscuro adentro y abajo de la copa).

const RUTA := "res://assets/generados/vegetacion/"
const VARIANTES := 2

static var _cfg := {}
static var _mallas := {}
static var _mat_hojas := {} # textura -> ShaderMaterial
static var _mat_corteza := {} # "capa_tinte" -> ShaderMaterial
static var _corteza_tex: TextureLayered
static var _corteza_n: TextureLayered


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_vegetacion.json"))
		_cfg = raw if raw is Dictionary else {"especies": {}}
	return _cfg


## Si están las texturas de hojas (si no, quedan los modelos de antes).
static func lista() -> bool:
	return ResourceLoader.exists(RUTA + "corteza.jpg") and ResourceLoader.exists(RUTA + "mata_atlantica.webp")


## Región del paisaje: la del terreno si tiene una propia; si no, la del pueblo.
static func region(civ: String, terreno: String) -> String:
	var pt: Dictionary = cfg().get("por_terreno", {})
	if pt.has(terreno):
		return str(pt[terreno])
	return str((cfg().get("regiones", {}) as Dictionary).get(civ, "comun"))


## Especie de un arquetipo (índice de reglas.json → terrenos.*.arboles) en una región.
static func especie(reg: String, arquetipo: int) -> String:
	var ar: Dictionary = cfg().get("arquetipos", {})
	var l: Array = ar.get(reg, ar.get("comun", []))
	if l.is_empty():
		return ""
	return str(l[clampi(arquetipo, 0, l.size() - 1)])


## Todos los materiales (para pasarles la niebla y el viento).
static func materiales() -> Array:
	return _mat_hojas.values() + _mat_corteza.values()


## Malla de una especie (variante 0 o 1; lejos: el nivel de detalle bajo).
static func arbol(esp: String, variante: int, lejos: bool) -> ArrayMesh:
	var key := "%s_%d_%s" % [esp, variante, lejos]
	if _mallas.has(key):
		return _mallas[key]
	var d: Dictionary = cfg().get("especies", {}).get(esp, {})
	if d.is_empty():
		return null
	var m := _armar(d, hash(esp) * 31 + variante * 7919, lejos)
	m.set_meta("tarjetas", true)
	_mallas[key] = m
	return m


## Arbusto de bayas.
static func arbusto(lejos: bool) -> ArrayMesh:
	var key := "arbusto_%s" % lejos
	if _mallas.has(key):
		return _mallas[key]
	var m := _armar(cfg().get("arbusto", {}), 4242, lejos)
	m.set_meta("tarjetas", true)
	_mallas[key] = m
	return m


## Planta baja junto al monte (ichu, helecho) de una región.
static func sotobosque(reg: String) -> ArrayMesh:
	var sb: Dictionary = cfg().get("sotobosque", {})
	var d: Dictionary = sb.get(reg, sb.get("comun", {}))
	var key := "soto_" + str(d.get("textura", ""))
	if _mallas.has(key):
		return _mallas[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var hojas := _St.new()
	var alto := float(d.get("alto", 0.3))
	var ancho := float(d.get("ancho", 0.5))
	for i in 4:
		var yaw := TAU * float(i) / 4.0 + rng.randf_range(-0.3, 0.3)
		var dir := Vector3(cos(yaw), 0, sin(yaw))
		var tilt := rng.randf_range(0.0, 0.35)
		var up := (Vector3.UP * cos(tilt) + dir.cross(Vector3.UP).normalized() * sin(tilt)).normalized()
		var c := Vector3(0, alto * 0.5, 0) + dir.cross(Vector3.UP) * rng.randf_range(-0.05, 0.05)
		hojas.tarjeta(c, dir * ancho * 0.5, up * alto * 0.5, rng.randi() % 4, Vector3(0, -0.1, 0), 1.0, 0.75)
	var m := ArrayMesh.new()
	hojas.a(m, _hojas_mat(str(d.get("textura", "helecho")), Ambiente.col(d.get("tinte", "ffffff"))))
	m.set_meta("tarjetas", true)
	_mallas[key] = m
	return m


# ---------------------------------------------------------------- Armado

## Constructor de una superficie (posición, normal, UV, UV2) sin SurfaceTool por vértice.
class _St:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()

	func vert(p: Vector3, nn: Vector3, t: Vector2, t2: Vector2) -> int:
		v.append(p)
		n.append(nn)
		uv.append(t)
		uv2.append(t2)
		col.append(Color.WHITE)
		return v.size() - 1

	## Tarjeta: centro, medio ancho (vector), medio alto (vector), celda del atlas 2 × 2; las
	## normales salen del centro de la copa (`centro`), un poco hacia arriba.
	func tarjeta(c: Vector3, ex: Vector3, ey: Vector3, celda: int, centro: Vector3, aleteo: float, ao: float) -> void:
		var o := Vector2(float(celda % 2) * 0.5, float(celda / 2) * 0.5)
		var base := v.size()
		var esq := [c - ex - ey, c + ex - ey, c + ex + ey, c - ex + ey]
		var tuv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for k in 4:
			var p: Vector3 = esq[k]
			var nn := (p - centro).normalized() * 0.75 + Vector3.UP * 0.45
			# Las esquinas de abajo, más oscuras (la copa se sombrea a sí misma).
			var aok := ao * (0.82 if k < 2 else 1.0)
			vert(p, nn.normalized(), o + (tuv[k] as Vector2) * 0.5, Vector2(aleteo, clampf(aok, 0.0, 1.0)))
		idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])

	## Rama o tronco: cilindro con punta más fina, de `a` a `b`.
	func rama(a: Vector3, b: Vector3, r0: float, r1: float, lados: int, ao0: float, ao1: float) -> void:
		var eje := (b - a)
		var largo := eje.length()
		if largo < 0.0001:
			return
		eje /= largo
		var x := eje.cross(Vector3.UP)
		if x.length() < 0.01:
			x = eje.cross(Vector3.RIGHT)
		x = x.normalized()
		var z := eje.cross(x).normalized()
		var base := v.size()
		var circ := TAU * maxf(r0, 0.01)
		for i in lados + 1:
			var ang := TAU * float(i) / float(lados)
			var dir := x * cos(ang) + z * sin(ang)
			var u := float(i) / float(lados) * maxf(1.0, circ * 4.0)
			vert(a + dir * r0, dir, Vector2(u, 0.0), Vector2(0.0, ao0))
			vert(b + dir * r1, dir, Vector2(u, largo * 4.0 / maxf(1.0, circ * 4.0) * 1.0), Vector2(0.0, ao1))
		for i in lados:
			var k := base + i * 2
			idx.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])

	func a(m: ArrayMesh, mat: Material) -> void:
		if v.is_empty():
			return
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_COLOR] = col
		arr[Mesh.ARRAY_INDEX] = idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(m.get_surface_count() - 1, mat)


static func _armar(d: Dictionary, semilla: int, lejos: bool) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var H := float(d.get("alto", 2.0))
	var W := float(d.get("ancho", 1.6))
	var tr: Array = d.get("tronco", [0.07, 0, "ffffff"])
	var r0 := float(tr[0])
	var lados := 4 if lejos else 7
	var n_rac := int(d.get("lejos", 12)) if lejos else int(d.get("racimos", 30))
	var tam := float(d.get("racimo", 0.45)) * (1.45 if lejos else 1.0)
	var co := _St.new()
	var ho := _St.new()
	var forma := str(d.get("forma", "copa"))
	# Racimos: [posición, tamaño, centro de la copa para la normal, ao]
	var rac: Array = []
	match forma:
		"copa":
			var alto_t := H * (0.5 if d.get("copa_alta", false) else 0.42)
			var top := _tronco_curvo(co, rng, Vector3.ZERO, alto_t, r0, r0 * 0.6, lados, 3, 0.04)
			var cc := Vector3(top.x, H * (0.74 if d.get("copa_alta", false) else 0.66), top.z)
			var rad := Vector3(W * 0.42, H - cc.y, W * 0.42)
			var ramas := 4 if lejos else 6
			var puntas: Array = []
			for i in ramas:
				var ang := TAU * float(i) / float(ramas) + rng.randf_range(-0.4, 0.4)
				var fin := cc + Vector3(cos(ang) * rad.x * 0.6, rng.randf_range(-0.1, 0.35) * rad.y, sin(ang) * rad.z * 0.6)
				var ini := top + Vector3(0, -rng.randf_range(0.0, alto_t * 0.15), 0)
				co.rama(ini, fin, r0 * 0.55, r0 * 0.18, maxi(3, lados - 3), 0.55, 0.8)
				puntas.append(fin)
			if not lejos:
				co.rama(top, cc + Vector3(0, rad.y * 0.5, 0), r0 * 0.45, r0 * 0.12, 4, 0.6, 0.85)
			var pisos := int(d.get("pisos_copa", 0))
			for i in n_rac:
				var p := _en_elipsoide(rng, rad, 0.55)
				if pisos > 0: # coigüe: la copa en capas horizontales
					var capa := floorf((p.y / rad.y * 0.5 + 0.5) * pisos)
					p.y = ((capa + 0.5) / pisos * 2.0 - 1.0) * rad.y * 0.85 + rng.randf_range(-0.06, 0.06)
				rac.append([cc + p, tam * rng.randf_range(0.8, 1.2), cc, _ao_copa(p, rad)])
		"pisos":
			var top := _tronco_curvo(co, rng, Vector3.ZERO, H * 0.93, r0, r0 * 0.35, lados, 3, 0.015)
			var verticilos := 3 if lejos else 5
			var cand := bool(d.get("candelabro", false))
			for w in verticilos:
				var f := float(w) / float(verticilos - 1) # 0 abajo, 1 arriba
				var y := lerpf(H * (0.6 if cand else 0.55), H * 0.92, f)
				var largo := W * 0.5 * lerpf(1.0, 0.35, f) * (1.1 if cand else 1.0)
				var nr := 5
				for b in nr:
					var ang := TAU * float(b) / float(nr) + float(w) * 0.6 + rng.randf_range(-0.2, 0.2)
					var dir := Vector3(cos(ang), 0, sin(ang))
					var ini := Vector3(top.x * y / H, y, top.z * y / H)
					var codo := ini + dir * largo * 0.65 + Vector3(0, -largo * 0.05, 0)
					var punta := ini + dir * largo + Vector3(0, largo * (0.55 if cand else 0.28), 0)
					co.rama(ini, codo, r0 * 0.35, r0 * 0.22, 3, 0.6, 0.75)
					co.rama(codo, punta, r0 * 0.22, r0 * 0.1, 3, 0.75, 0.9)
					# Follaje en soga sobre la mitad de afuera de la rama.
					var cada := 2 if lejos else 3
					for q in cada:
						var t := lerpf(0.5, 1.0, float(q + 1) / float(cada))
						var pt := ini.lerp(codo, minf(t / 0.65, 1.0)) if t < 0.65 else codo.lerp(punta, (t - 0.65) / 0.35)
						rac.append([pt + Vector3(0, 0.03, 0), tam * rng.randf_range(0.75, 1.05), Vector3(0, y - 0.25, 0), lerpf(0.65, 1.0, f)])
			# Copa de arriba.
			rac.append([top + Vector3(0, 0.06, 0), tam * 0.9, top - Vector3(0, 0.3, 0), 1.0])
		"paraguas":
			var alto_t := H * 0.42
			var top := _tronco_curvo(co, rng, Vector3.ZERO, alto_t, r0, r0 * 0.7, lados, 2, 0.05)
			var cy := H * 0.84
			var rad := W * 0.5
			var limbs := 3 if lejos else 4
			for i in limbs:
				var ang := TAU * float(i) / float(limbs) + rng.randf_range(-0.3, 0.3)
				var fin := Vector3(cos(ang) * rad * 0.55, cy - 0.04, sin(ang) * rad * 0.55)
				co.rama(top, fin, r0 * 0.6, r0 * 0.22, maxi(3, lados - 3), 0.55, 0.8)
				if not lejos:
					var fin2 := fin + Vector3(cos(ang + 0.8) * rad * 0.3, 0.02, sin(ang + 0.8) * rad * 0.3)
					co.rama(fin, fin2, r0 * 0.22, r0 * 0.1, 3, 0.8, 0.9)
			for i in n_rac:
				var a := rng.randf() * TAU
				var r := sqrt(rng.randf()) * rad
				var p := Vector3(cos(a) * r, cy + rng.randf_range(-0.05, 0.09) - r / rad * 0.06, sin(a) * r)
				rac.append([p, tam * rng.randf_range(0.85, 1.2), Vector3(0, cy - 0.4, 0), lerpf(0.7, 1.0, r / rad), true])
		"conica":
			var top := _tronco_curvo(co, rng, Vector3.ZERO, H * 0.96, r0, r0 * 0.3, lados, 3, 0.02)
			var y0 := H * 0.18
			for i in n_rac:
				var y := lerpf(y0, H * 0.97, pow(rng.randf(), 0.8))
				var k := 1.0 - (y - y0) / (H - y0)
				var r := (pow(k, 0.85) * W * 0.5 + 0.06) * rng.randf_range(0.55, 1.0)
				var a := rng.randf() * TAU
				var eje := Vector3(top.x * y / H, y, top.z * y / H)
				var p := eje + Vector3(cos(a) * r, 0, sin(a) * r)
				rac.append([p, tam * rng.randf_range(0.75, 1.1) * lerpf(0.75, 1.15, k), eje, lerpf(0.5, 1.0, 1.0 - k * 0.6)])
		"llorona":
			var alto_t := H * 0.38
			var top := _tronco_curvo(co, rng, Vector3.ZERO, alto_t, r0, r0 * 0.7, lados, 3, 0.06)
			var cc := Vector3(top.x, H * 0.66, top.z)
			var ramas := 4 if lejos else 6
			for i in ramas:
				var ang := TAU * float(i) / float(ramas) + rng.randf_range(-0.3, 0.3)
				var dir := Vector3(cos(ang), 0, sin(ang))
				var alto_r := cc + dir * W * 0.18 + Vector3(0, H * 0.22, 0)
				var caida := cc + dir * W * 0.45 + Vector3(0, -H * 0.05, 0)
				co.rama(top, alto_r, r0 * 0.55, r0 * 0.25, 3, 0.55, 0.85)
				if not lejos:
					co.rama(alto_r, caida, r0 * 0.25, r0 * 0.08, 3, 0.85, 0.9)
			var rad := Vector3(W * 0.46, H * 0.32, W * 0.46)
			for i in n_rac:
				var p := _en_elipsoide(rng, rad, 0.5)
				# Colgantes: los de afuera caen.
				var hz := Vector2(p.x, p.z).length() / rad.x
				p.y -= hz * hz * rad.y * 0.55
				rac.append([cc + p, tam * rng.randf_range(0.85, 1.25), cc + Vector3(0, rad.y, 0), _ao_copa(p, rad), false, true])
		"torcida":
			var troncos := 2 if lejos else 3
			var puntas: Array = []
			for i in troncos:
				var ang := TAU * float(i) / float(troncos) + rng.randf_range(-0.5, 0.5)
				var fin := Vector3(cos(ang) * W * 0.22, H * rng.randf_range(0.5, 0.62), sin(ang) * W * 0.22)
				puntas.append(_tronco_torcido(co, rng, Vector3(cos(ang) * 0.03, 0, sin(ang) * 0.03), fin, r0 * rng.randf_range(0.75, 1.0), r0 * 0.35, lados, 4 if not lejos else 2))
			var cc := Vector3(0, H * 0.72, 0)
			var rad := Vector3(W * 0.46, H * 0.26, W * 0.46)
			for i in n_rac:
				var base: Vector3 = puntas[i % puntas.size()]
				var p := base.lerp(cc, 0.3) + _en_elipsoide(rng, rad * 0.75, 0.3)
				p.y = maxf(p.y, H * 0.5)
				rac.append([p, tam * rng.randf_range(0.75, 1.15), cc - Vector3(0, 0.15, 0), _ao_copa(p - cc, rad)])
		"palma":
			var top := _tronco_curvo(co, rng, Vector3.ZERO, H * 0.84, r0, r0 * 0.8, lados, 4, 0.06)
			var nf := int(d.get("lejos", 8)) if lejos else int(d.get("frondas", 12))
			var largo := float(d.get("fronda", 0.9))
			var erguida := bool(d.get("erguida", false))
			for i in nf:
				var ang := TAU * float(i) / float(nf) + rng.randf_range(-0.15, 0.15)
				var sube := rng.randf_range(0.35, 0.9) if erguida else rng.randf_range(0.05, 0.6)
				_fronda(ho, rng, top, ang, largo * rng.randf_range(0.85, 1.1), sube, largo * 0.34, 3 if lejos else 6)
			# Corona: tarjetas cortas hacia arriba (las hojas nuevas).
			rac.append([top + Vector3(0, 0.08, 0), largo * 0.35, top - Vector3(0, 0.3, 0), 1.0])
		"abanico":
			var top := _tronco_curvo(co, rng, Vector3.ZERO, H * 0.86, r0, r0 * 0.9, lados, 2, 0.02)
			var nf := int(d.get("lejos", 8)) if lejos else int(d.get("frondas", 14))
			var tf := float(d.get("fronda", 0.55))
			for i in nf:
				var ang := TAU * float(i) / float(nf) + rng.randf_range(-0.2, 0.2)
				var el := rng.randf_range(-0.4, 1.2)
				var dir := Vector3(cos(ang) * cos(el), sin(el), sin(ang) * cos(el)).normalized()
				var pie := top + dir * tf * 0.5
				if not lejos:
					co.rama(top, pie, 0.012, 0.008, 3, 0.8, 0.9)
				var c := pie + dir * tf * 0.5
				var ex := dir.cross(Vector3.UP).normalized()
				if ex.length() < 0.1:
					ex = Vector3.RIGHT
				var ey := dir.cross(ex).normalized()
				ho.tarjeta(c, ex * tf * 0.5, ey * tf * 0.5, rng.randi() % 4, top - Vector3(0, 0.25, 0), 0.8, 0.85)
		"bambu":
			var nc := int(d.get("canas", 9)) / (2 if lejos else 1)
			for i in nc:
				var ang := rng.randf() * TAU
				var pie := Vector3(cos(ang), 0, sin(ang)) * W * rng.randf_range(0.02, 0.16)
				var alto := H * rng.randf_range(0.72, 1.0)
				var incl := rng.randf_range(0.1, 0.32)
				var punta := pie + Vector3(cos(ang) * alto * incl, alto, sin(ang) * alto * incl)
				var medio := pie.lerp(punta, 0.55) - Vector3(cos(ang), 0, sin(ang)) * alto * 0.03
				co.rama(pie, medio, r0, r0 * 0.85, 4 if not lejos else 3, 0.5, 0.7)
				co.rama(medio, punta, r0 * 0.85, r0 * 0.4, 4 if not lejos else 3, 0.7, 0.9)
				var por := maxi(1, n_rac / nc)
				for q in por:
					var t := rng.randf_range(0.45, 1.0)
					var pt := pie.lerp(medio, t / 0.55) if t < 0.55 else medio.lerp(punta, (t - 0.55) / 0.45)
					rac.append([pt + Vector3(cos(ang), 0, sin(ang)) * 0.1, tam * rng.randf_range(0.8, 1.15), pie + Vector3(0, H * 0.4, 0), lerpf(0.6, 1.0, t), false, true])
		"mata":
			var rad := Vector3(W * 0.5, H, W * 0.5)
			for i in n_rac:
				var a := rng.randf() * TAU
				var r := sqrt(rng.randf()) * rad.x * 0.8
				var p := Vector3(cos(a) * r, H * rng.randf_range(0.25, 0.7) * (1.0 - r / rad.x * 0.4), sin(a) * r)
				rac.append([p, tam * rng.randf_range(0.85, 1.15), Vector3(0, -0.1, 0), lerpf(0.55, 1.0, p.y / H)])
	# Racimos: tres tarjetas cruzadas (dos de pie y una tendida), giradas al azar. Las de la copa
	# plana van casi tendidas; las colgantes, de pie y estiradas hacia abajo.
	for r in rac:
		var c: Vector3 = r[0]
		var s: float = r[1]
		var centro: Vector3 = r[2]
		var ao: float = r[3]
		var tendida: bool = r.size() > 4 and r[4]
		var colgante: bool = r.size() > 5 and r[5]
		var yaw := rng.randf() * TAU
		for q in (2 if lejos else 3):
			var ang := yaw + float(q) * PI / 3.0
			var ex := Vector3(cos(ang), 0, sin(ang))
			var inc := rng.randf_range(0.1, 0.5) if q < 2 else rng.randf_range(1.1, 1.45)
			if tendida:
				inc = rng.randf_range(1.15, 1.5)
			var ey := (Vector3.UP * cos(inc) + ex.cross(Vector3.UP) * sin(inc)).normalized()
			var ky := 1.35 if colgante else 1.0
			ho.tarjeta(c - (ey * s * 0.25 if colgante else Vector3.ZERO), ex * s * 0.5, ey * s * 0.5 * ky, rng.randi() % 4, centro, 1.0, ao)
	var m := ArrayMesh.new()
	if forma != "mata":
		co.a(m, _corteza_mat(int(tr[1]), Ambiente.col(tr[2])))
	var hj: Array = d.get("hojas", ["mata_atlantica", "ffffff"])
	ho.a(m, _hojas_mat(str(hj[0]), Ambiente.col(hj[1])))
	if int(d.get("bayas", 0)) > 0:
		_bayas(m, d, rng, H, W, lejos)
	return m


## Bayas del arbusto: esferas chicas rojas y algo moradas arriba de la mata, que se leen como
## comida desde la cámara del juego.
static func _bayas(m: ArrayMesh, d: Dictionary, rng: RandomNumberGenerator, H: float, W: float, lejos: bool) -> void:
	var p: Array = []
	var nb := int(d.get("bayas", 11)) / (2 if lejos else 1)
	var rb := float(d.get("baya_cm", 5)) / 100.0
	for i in nb:
		var a := TAU * float(i) / float(nb) + rng.randf_range(-0.3, 0.3)
		var r := W * 0.5 * rng.randf_range(0.25, 0.7)
		var y := H * rng.randf_range(0.55, 0.85) * (1.0 - r / W * 0.5)
		p.append([Meshes.sphere(rb * rng.randf_range(0.8, 1.2), 5), Meshes.xf(Vector3(cos(a) * r, y, sin(a) * r)), Palette.BERRY if i % 4 != 0 else Color("6b3a7a")])
	var bm := Meshes.merge(p)
	for s in bm.get_surface_count():
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, bm.surface_get_arrays(s))
		m.surface_set_material(m.get_surface_count() - 1, bm.surface_get_material(s))


## Punto en un elipsoide, más cerca de la superficie (`cascara`: radio mínimo relativo).
static func _en_elipsoide(rng: RandomNumberGenerator, rad: Vector3, cascara: float) -> Vector3:
	var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
	if d.length() < 0.01:
		d = Vector3.UP
	d = d.normalized() * lerpf(cascara, 1.0, sqrt(rng.randf()))
	return d * rad


static func _ao_copa(p: Vector3, rad: Vector3) -> float:
	var q := Vector3(p.x / rad.x, p.y / rad.y, p.z / rad.z)
	return clampf(0.35 + q.length() * 0.45 + q.y * 0.25, 0.25, 1.0)


## Tronco en tramos con una curva suave; devuelve la punta.
static func _tronco_curvo(co: _St, rng: RandomNumberGenerator, pie: Vector3, alto: float, r0: float, r1: float, lados: int, tramos: int, curva: float) -> Vector3:
	var dir := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized() * curva
	var a := pie
	for i in tramos:
		var t1 := float(i + 1) / float(tramos)
		var b := pie + Vector3(0, alto * t1, 0) + dir * alto * t1 * t1 + Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * curva * 0.15
		co.rama(a, b, lerpf(r0, r1, float(i) / float(tramos)), lerpf(r0, r1, t1), lados, lerpf(0.45, 0.8, float(i) / float(tramos)), lerpf(0.45, 0.8, t1))
		a = b
	return a


## Tronco torcido (queñua): tramos que se desvían al azar hacia la punta pedida.
static func _tronco_torcido(co: _St, rng: RandomNumberGenerator, pie: Vector3, fin: Vector3, r0: float, r1: float, lados: int, tramos: int) -> Vector3:
	var a := pie
	for i in tramos:
		var t1 := float(i + 1) / float(tramos)
		var b := pie.lerp(fin, t1)
		if i < tramos - 1:
			b += Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.3), rng.randf_range(-1, 1)) * 0.07
		co.rama(a, b, lerpf(r0, r1, float(i) / float(tramos)), lerpf(r0, r1, t1), lados, 0.45, 0.75)
		a = b
	return a


## Fronda de palmera: una tira de tarjetas a lo largo de una curva que sube y cae, con la textura
## de la fronda entera a lo largo (u del atlas a lo largo de la hoja).
static func _fronda(ho: _St, rng: RandomNumberGenerator, top: Vector3, ang: float, largo: float, sube: float, ancho: float, tramos: int) -> void:
	var dir := Vector3(cos(ang), 0, sin(ang))
	var lado := dir.cross(Vector3.UP).normalized()
	var celda := rng.randi() % 4
	var o := Vector2(float(celda % 2) * 0.5, float(celda / 2) * 0.5)
	var pts: Array = []
	for i in tramos + 1:
		var t := float(i) / float(tramos)
		# Arco: sale subiendo y cae con el peso hacia la punta.
		var y := sube * largo * t - largo * 0.75 * t * t
		pts.append(top + dir * largo * t * (1.0 - 0.15 * t) + Vector3(0, y * 0.6, 0))
	var base := ho.v.size()
	for i in pts.size():
		var t := float(i) / float(tramos)
		var p: Vector3 = pts[i]
		var w := ancho * 0.5 * sin(PI * clampf(t * 0.9 + 0.08, 0.0, 1.0))
		var tilt := lado.rotated(dir, rng.randf_range(-0.25, 0.25) + 0.35) # las hojuelas en V
		var nn := (Vector3.UP * 0.8 + dir * 0.3).normalized()
		var ao := lerpf(0.7, 1.0, t)
		ho.vert(p - tilt * w, nn, o + Vector2(t, 1.0) * 0.5, Vector2(t, ao))
		ho.vert(p + tilt * w, nn, o + Vector2(t, 0.0) * 0.5, Vector2(t, ao))
	for i in tramos:
		var k := base + i * 2
		ho.idx.append_array([k, k + 1, k + 3, k, k + 3, k + 2])


# ---------------------------------------------------------------- Materiales

static func _hojas_mat(tex: String, tinte: Color) -> ShaderMaterial:
	var key := "%s_%s" % [tex, tinte.to_html(false)]
	if _mat_hojas.has(key):
		return _mat_hojas[key]
	var m := ShaderMaterial.new()
	m.shader = preload("res://src/game/shaders/follaje.gdshader")
	var p := RUTA + tex + ".webp"
	if ResourceLoader.exists(p):
		m.set_shader_parameter("hojas", load(p))
	m.set_shader_parameter("tinte", tinte)
	m.set_shader_parameter("saturacion", float(cfg().get("hojas_saturacion_pct", 100)) / 100.0) # --- proceso 81 ---
	_viento(m)
	_mat_hojas[key] = m
	return m


static func _corteza_mat(capa: int, tinte: Color) -> ShaderMaterial:
	var key := "%d_%s" % [capa, tinte.to_html(false)]
	if _mat_corteza.has(key):
		return _mat_corteza[key]
	if _corteza_tex == null and ResourceLoader.exists(RUTA + "corteza.jpg"):
		_corteza_tex = load(RUTA + "corteza.jpg")
		_corteza_n = load(RUTA + "corteza_n.jpg")
	var m := ShaderMaterial.new()
	m.shader = preload("res://src/game/shaders/corteza.gdshader")
	m.set_shader_parameter("corteza", _corteza_tex)
	m.set_shader_parameter("corteza_n", _corteza_n)
	m.set_shader_parameter("capa", float(capa))
	m.set_shader_parameter("tinte", tinte)
	_viento(m)
	_mat_corteza[key] = m
	return m


static func _viento(m: ShaderMaterial) -> void:
	var vi: Dictionary = cfg().get("viento", {})
	m.set_shader_parameter("viento_tronco", float(vi.get("tronco", 0.035)))
	m.set_shader_parameter("viento_hojas", float(vi.get("hojas", 0.05)))
	m.set_shader_parameter("viento_vel", float(vi.get("velocidad", 1.0)))

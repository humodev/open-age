class_name SimFormas
extends RefCounted
## --- mapas con pregunta --- (proceso/92; docs/diseno/32, N6; C-141 a) Esculpe los cinco mapas
## que hacen una pregunta: Pampa abierta, Cerro del medio, Río con vados, Monte cerrado y Riqueza
## al medio. Los números van en data/reglas.json → terrenos.<t>.forma; el bioma (biomas.<b>) retoca
## el monte y las lomas.
##
## Todo se mide en el marco de cada base, así cada una recibe lo mismo con 2 a 8 jugadores:
## - adelante (`fw`): hacia el centro del mapa desde el centro de la base;
## - costado (`sd`): distancia al eje base-centro, sin signo (la forma es simétrica de los dos lados
##   y por eso empalma en la costura con la de la base vecina);
## - `dc`: distancia al centro del mapa; `ds`: distancia a la costura más cercana (la mediatriz
##   entre dos bases vecinas, del centro hacia afuera); `db`: distancia a la propia base.
## Coordenadas dobles (casilla t → 2t+1; el centro del mapa es n) y distancias en décimas de
## casilla. Solo enteros y el ruido entero de Sim (_vnoise, _lattice): determinista.
## Vive mientras se arma el mapa (Sim._formas) y se suelta al terminar.

var sim: Sim
var map: SimMap
var n := 0
var fd: Dictionary = {} # terrenos.<t>.forma
var bio: Dictionary = {} # biomas.<b>
var tipo := ""
var two := true # 1 contra 1: simetría puntual exacta (espejo), no giro
var R := 1 # distancia base-centro, en décimas
var cen := 0 # centro del mapa en coordenadas dobles (n, n)
var bc: Array[Vector2i] = [] # centro de cada base (dobles), en el orden del círculo
var bf: Array[Vector2i] = [] # rumbo de cada base hacia el centro (milésimas)
var seams: Array[Vector2i] = [] # rumbo de cada costura, del centro hacia afuera (milésimas)
var sd1 := 0 # semillas del ruido
var sd2 := 0
var sd3 := 0
# Por casilla
var g_fw := PackedInt32Array()
var g_sd := PackedInt32Array()
var g_dc := PackedInt32Array()
var g_ds := PackedInt32Array()
var g_db := PackedInt32Array()
var hgt := PackedByteArray()
var wat := PackedByteArray()
var rck := PackedByteArray()
var wood := PackedByteArray() # densidad del monte, 0..100
var keep := PackedByteArray() # 1: claro (sin árboles ni peñas: picadas, sitios, cruces)
var crossings: Array[Vector2i] = [] # cruces de los ríos (dobles), para alejar barrancas y monte
var site_pct := 0 # --- proceso/105 --- % base-centro de los sitios de las costuras (0: no hay)
var site_shift := 0 # cuánto se corrieron respecto de sitios_pct (lo que va «con_sitio» los sigue)


func _init(s: Sim, def: Dictionary, biome: Dictionary) -> void:
	sim = s
	map = s.map
	n = map.n
	fd = def
	bio = biome
	tipo = str(fd.get("tipo", ""))
	two = not s.n_layout()
	cen = n
	sd1 = s.rng.range_i(1, 1 << 20)
	sd2 = s.rng.range_i(1, 1 << 20)
	sd3 = s.rng.range_i(1, 1 << 20)
	var nb := 2 if two else s.players.size()
	for i in nb:
		bc.append((s.bases[i] + Vector2i(2, 2)) * 2)
	for i in nb:
		bf.append(_unit(Vector2i(cen, cen) - bc[i]))
	if two:
		seams = [Vector2i(bf[0].y, -bf[0].x), Vector2i(-bf[0].y, bf[0].x)]
	else:
		for i in nb:
			seams.append(_unit(-(bf[i] + bf[(i + 1) % nb])))
	R = _len10(Vector2i(cen, cen) - bc[0])
	site_pct = _site_pct()
	site_shift = maxi(0, site_pct - int(fd.get("sitios_pct", 0))) if site_pct > 0 else 0


## --- proceso/105 --- Sitios separados (observación del autor: «con un castillo en el medio de dos
## defendés 2»). Los sitios de las costuras van a sitios_pct, o más afuera si hace falta para que
## entre dos sitios vecinos, y entre cada uno y el del centro, haya Sim.site_gap(): ningún edificio
## que tira cubre dos. Con 2 o 3 jugadores el mapa es chico y se corren más; con 6 a 8 ya alcanza.
func _site_pct() -> int:
	var sp: Variant = fd.get("sitios_pct", 0)
	if not (sp is int or sp is float) or int(sp) <= 0:
		return 0
	var gap := sim.site_gap() / 100 # décimas
	var nseams := seams.size()
	var pct := int(sp)
	while pct < 150:
		var ok := _len10(seam_point(0, pct) - Vector2i(cen, cen)) >= gap
		for j in nseams:
			if not ok or nseams < 2:
				break
			ok = _len10(seam_point(j, pct) - seam_point((j + 1) % nseams, pct)) >= gap
		if ok:
			return pct
		pct += 1
	return pct


## Un % de la forma que va con los sitios (`con_sitio`: la isla del sitio, la veta de su claro).
func _with_site(d: Dictionary, key: String = "pct") -> int:
	return int(d[key]) + (site_shift if bool(d.get("con_sitio", false)) else 0)


## Vector en milésimas con el largo de `v`.
static func _unit(v: Vector2i) -> Vector2i:
	var l := Sim.isqrt(v.x * v.x + v.y * v.y)
	return Vector2i(v.x * 1000 / maxi(1, l), v.y * 1000 / maxi(1, l))


## Largo de un vector en coordenadas dobles, en décimas de casilla.
static func _len10(v: Vector2i) -> int:
	return Sim.isqrt((v.x * v.x + v.y * v.y) * 25)


## Punto sobre la costura `j` a `pct` % de la distancia base-centro (dobles). `side`: casillas de
## costado (positivo a la izquierda mirando hacia afuera).
func seam_point(j: int, pct: int, side: int = 0) -> Vector2i:
	var s := seams[j]
	var k := R * pct / 100 * 2 / 10 # dobles
	var q := Vector2i(-s.y, s.x)
	return Vector2i(cen, cen) + Vector2i(s.x * k / 1000, s.y * k / 1000) + Vector2i(q.x * side * 2 / 1000, q.y * side * 2 / 1000)


## Punto sobre el eje de la base `i`, a `pct` % de la distancia base-centro desde el centro.
func axis_point(i: int, pct: int, side: int = 0) -> Vector2i:
	var f := bf[i]
	var k := R * pct / 100 * 2 / 10
	var q := Vector2i(-f.y, f.x)
	return Vector2i(cen, cen) - Vector2i(f.x * k / 1000, f.y * k / 1000) + Vector2i(q.x * side * 2 / 1000, q.y * side * 2 / 1000)


## Casilla de arriba a la izquierda de algo de `w` × `w` centrado en el punto doble `p`.
static func tile_of(p: Vector2i, w: int) -> Vector2i:
	return Vector2i(p.x / 2 - w / 2, p.y / 2 - w / 2)


# ---------------------------------------------------------------- Geometría

func _geometry() -> void:
	var nn := n * n
	g_fw.resize(nn)
	g_sd.resize(nn)
	g_dc.resize(nn)
	g_ds.resize(nn)
	g_db.resize(nn)
	hgt.resize(nn)
	wat.resize(nn)
	rck.resize(nn)
	wood.resize(nn)
	keep.resize(nn)
	var nb := bc.size()
	for ty in n:
		for tx in n:
			var idx := ty * n + tx
			var t := Vector2i(tx * 2 + 1, ty * 2 + 1)
			if two:
				# Espejo exacto: la casilla del lado de la base 1 se mide como su espejo.
				var m := Vector2i(2 * n - t.x, 2 * n - t.y)
				var d0 := (t - bc[0]).length_squared()
				var d1 := (m - bc[0]).length_squared()
				if d1 < d0 or (d1 == d0 and (n - 1 - ty) * n + (n - 1 - tx) < idx):
					t = m
			var best := 0
			var bd := 1 << 40
			for i in (1 if two else nb):
				var dd := (t - bc[i]).length_squared()
				if dd < bd:
					bd = dd
					best = i
			var w := t - bc[best]
			var f := bf[best]
			g_fw[idx] = (w.x * f.x + w.y * f.y) / 200
			g_sd[idx] = absi(-w.x * f.y + w.y * f.x) / 200
			g_db[idx] = Sim.isqrt(bd * 25)
			var wc := t - Vector2i(cen, cen)
			g_dc[idx] = _len10(wc)
			var ds := 1 << 30
			for s in seams:
				var along := wc.x * s.x + wc.y * s.y
				var dj := g_dc[idx] if along <= 0 else absi(-wc.x * s.y + wc.y * s.x) / 200
				ds = mini(ds, dj)
			g_ds[idx] = ds


## Distancia (décimas) del punto doble `t` al segmento a-b (dobles).
static func _seg_dist(t: Vector2i, a: Vector2i, b: Vector2i) -> int:
	var ab := b - a
	var l2 := ab.length_squared()
	var k := clampi(((t - a).x * ab.x + (t - a).y * ab.y) * 1000 / maxi(1, l2), 0, 1000)
	var q := a + Vector2i(ab.x * k / 1000, ab.y * k / 1000)
	return _len10(t - q)


## Ruido 0..1000 en el marco de la base (igual en todas, simétrico de los dos lados del eje).
func _nz(idx: int, sc: int, sd: int) -> int:
	return sim._vnoise(g_fw[idx] / 10 + 400, g_sd[idx] / 10 + 400, sc, sd)


## Distancia (décimas) de la casilla `idx` al punto doble `p`.
func _dist(idx: int, p: Vector2i) -> int:
	var t := Vector2i((idx % n) * 2 + 1, (idx / n) * 2 + 1)
	return _len10(t - p)


## Lo mismo, pero midiendo desde el representante de la casilla (en 1 contra 1, el espejo del
## lado de la base 0) contra todos los puntos de la lista: el más cercano.
func _dist_any(idx: int, pts: Array) -> int:
	var t := Vector2i((idx % n) * 2 + 1, (idx / n) * 2 + 1)
	var best := 1 << 30
	for p: Vector2i in pts:
		best = mini(best, _len10(t - p))
	return best


func _lomas(idx: int) -> int:
	var lm: Dictionary = fd.get("lomas", {})
	if lm.is_empty():
		return 0
	var v := _nz(idx, int(lm.get("escala", 14)), sd1)
	var lvl := 0
	for c in lm.get("umbrales", [600, 800]):
		if v >= int(c) + int(bio.get("lomas_delta", 0)):
			lvl += 1
	return lvl


func _wood(d: int) -> int:
	return clampi(d * int(bio.get("bosques_pct", 100)) / 100, 0, 95)


## Todas las costuras a `pct` (o una lista de pct).
func _seam_pts(pct: int, side: int = 0) -> Array:
	var out: Array = []
	for j in seams.size():
		out.append(seam_point(j, pct, side))
	return out


# ---------------------------------------------------------------- Esculpir

## Relieve, agua y peñas de la forma; deja el monte para `plant` (después de los recursos).
func carve() -> void:
	sculpt()
	apply()


## Lo mismo, sin tocar la grilla: queda en hgt, wat, rck, wood y keep (--- megaazar --- así la
## receta se prueba con `consistent` antes de ponerla, y si no pasa se sortea otra).
func sculpt() -> void:
	_geometry()
	var nn := n * n
	var claro := int(fd.get("claro_base", 220))
	var at: Dictionary = fd.get("atras", {})
	var at_pct := int(at.get("desde_pct", 0))
	# Sitios: claro de 5 casillas alrededor de cada uno (el del centro siempre).
	var site_pts: Array = [Vector2i(cen, cen)]
	if site_pct > 0:
		site_pts.append_array(_seam_pts(site_pct))
	match tipo:
		"pampa":
			_pampa(at, at_pct)
		"cerro":
			_cerro(at, at_pct)
		"vados":
			_vados(at, at_pct)
		"monte":
			_monte()
		"riqueza":
			_riqueza(at, at_pct)
		"mega":
			_mega(at, at_pct) # --- megaazar (proceso/123) ---
	# Claros: sitios, bases y la subida de cada base al centro (adelante, a menos de `eje` del eje):
	# sin ella, un manchón de monte o una peña que por el redondeo cerraba la cuña de una base y no
	# la de otra mandaba a esa base a dar toda la vuelta (Cerro con 8: de 95 a 336 casillas).
	var axis := int(fd.get("eje", 26))
	for idx in nn:
		if g_sd[idx] < axis and g_fw[idx] > 0 and g_dc[idx] > 40:
			keep[idx] = 1
			rck[idx] = 0
			wood[idx] = 0
	# Lo mismo hacia los sitios de las dos costuras vecinas (Riqueza con 4: un manchón de monte
	# cerraba el paso de una base a su sitio y no el de las otras; 422 contra 508).
	if site_pts.size() > 1:
		var segs: Array = []
		for i in bc.size():
			for p in site_pts.slice(1):
				if _len10(p - bc[i]) * 100 < R * 140:
					segs.append([bc[i], p])
		for idx in nn:
			if keep[idx] != 0 or g_db[idx] < claro:
				continue
			var t := Vector2i((idx % n) * 2 + 1, (idx / n) * 2 + 1)
			for sg in segs:
				if _seg_dist(t, sg[0], sg[1]) < axis:
					keep[idx] = 1
					rck[idx] = 0
					wood[idx] = 0
					break
	for idx in nn:
		if _dist_any(idx, site_pts) < int(fd.get("claro_sitio", 55)):
			keep[idx] = 1
			rck[idx] = 0
			wood[idx] = 0
			wat[idx] = 0
			hgt[idx] = hgt[idx] if tipo == "cerro" else mini(hgt[idx], 1)
		var db := g_db[idx]
		if db < claro:
			hgt[idx] = 0
			wat[idx] = 0
			rck[idx] = 0
			wood[idx] = 0
		elif db < claro + 60:
			hgt[idx] = mini(hgt[idx], 1)
			wat[idx] = mini(wat[idx], 2)
			rck[idx] = 0
			wood[idx] = mini(wood[idx], 30)


## A la grilla: alturas, agua y peñas.
func apply() -> void:
	var nn := n * n
	for idx in nn:
		map.height[idx] = hgt[idx]
	for idx in nn:
		if wat[idx] != 0:
			map.set_water(idx % n, idx / n, wat[idx])
		elif rck[idx] != 0:
			map.set_rock(idx % n, idx / n)


## Lo que va detrás de cada base (más allá de at_pct del centro): lomas y monte.
func _back(idx: int, at: Dictionary, at_pct: int) -> void:
	if at_pct <= 0 or g_dc[idx] * 100 < R * at_pct:
		return
	hgt[idx] = maxi(hgt[idx], mini(2, _lomas(idx) + 1))
	if _nz(idx, 7, sd3) > 430:
		wood[idx] = maxi(wood[idx], _wood(int(at.get("monte", 65))))


func _pampa(at: Dictionary, at_pct: int) -> void:
	var ar: Dictionary = fd.get("arroyo", {})
	var aw := int(ar.get("ancho", 24)) / 2
	var lakes: Array = []
	var lake_r: Array = []
	for lk: Dictionary in fd.get("lagunas", []):
		for p in _seam_pts(_with_site(lk)):
			lakes.append(p)
			lake_r.append(int(lk["radio"]))
	var groves: Array = fd.get("isletas", [])
	var crag := int(fd.get("penascos", 950))
	for idx in n * n:
		var dc := g_dc[idx]
		hgt[idx] = _lomas(idx)
		# Arroyos por las costuras: agua baja que se vadea (no frena, pero no se edifica).
		var u := dc * 100 / R
		if g_ds[idx] < aw and u >= int(ar.get("desde_pct", 30)) and u <= int(ar.get("hasta_pct", 150)):
			wat[idx] = 2
			hgt[idx] = 0
		elif g_ds[idx] < aw + 25:
			hgt[idx] = 0
		for k in lakes.size():
			var rr: int = lake_r[k] + (_nz(idx, 4, sd2) - 500) * 14 / 1000
			if _dist(idx, lakes[k]) < rr:
				wat[idx] = 1
		# Isletas de monte en el marco de la base.
		for gv: Dictionary in groves:
			var gx := R * int(gv["adelante_pct"]) / 100
			var gy := R * int(gv["costado_pct"]) / 100
			var dx := g_fw[idx] - gx
			var dy := g_sd[idx] - gy
			var rr := int(gv["radio"]) + (_nz(idx, 3, sd3) - 500) * 12 / 1000
			if dx * dx + dy * dy < rr * rr:
				wood[idx] = _wood(88)
		if _nz(idx, 4, sd2 + 7) > crag and g_ds[idx] > 60 and u > 30 and u < 125:
			rck[idx] = 1
		_back(idx, at, at_pct)


func _cerro(at: Dictionary, at_pct: int) -> void:
	var top := R * int(fd.get("cima_pct", 16)) / 100
	var mid := top + int(fd.get("anillo", 55))
	var foot := mid + int(fd.get("falda", 70))
	var th := int(fd.get("grosor", 16))
	var ramp := int(fd.get("rampa", 44)) / 2
	var seam_ramps := two and bool(fd.get("rampas_costura_2j", false))
	var es: Dictionary = fd.get("estribo", {})
	var mt: Dictionary = fd.get("monte", {})
	for idx in n * n:
		var dc := g_dc[idx]
		var dcw := dc + (_nz(idx, 5, sd2) - 500) * 26 / 1000
		var in_ramp := g_sd[idx] < ramp or (seam_ramps and g_ds[idx] < ramp)
		var h := _lomas(idx) if dcw >= foot else (3 if dcw < top else (2 if dcw < mid else 1))
		# Estribos: lomas a lo largo de las costuras, con cresta de peñas cortada.
		if g_ds[idx] < int(es.get("ancho", 36)) and dc >= mid and dc * 100 < R * int(es.get("hasta_pct", 115)):
			h = maxi(h, 2 if dc < foot + 60 else 1)
			if g_ds[idx] < int(es.get("cresta", 12)) and _nz(idx, 4, sd3) > 360 and dc > foot:
				rck[idx] = 1
		hgt[idx] = h
		if not in_ramp:
			if dcw >= top and dcw < top + th:
				rck[idx] = 1
			elif dcw >= mid and dcw < mid + th - 4 and _nz(idx, 4, sd3 + 3) > 420:
				rck[idx] = 1
		else:
			keep[idx] = 1 if dc < foot + 30 else keep[idx]
		if dcw >= foot + 40 and _nz(idx, 8, sd3) > int(mt.get("umbral", 640)):
			wood[idx] = _wood(int(mt.get("densidad", 75)))
		_back(idx, at, at_pct)
	# El centro, llano para el sitio.
	for idx in n * n:
		if g_dc[idx] < 40:
			rck[idx] = 0
			hgt[idx] = 3


func _vados(at: Dictionary, at_pct: int) -> void:
	var w := int(fd.get("ancho", 50)) / 2
	# Con muchas bases los ríos se juntan cerca del centro: la isla tiene que alojar el sitio y una
	# veta por costura, y el vado tiene que pasar de donde se juntan (cuerda entre dos costuras).
	var chord := _len10(seams[0] - seams[1 % seams.size()]) / 5 # milésimas
	var merge := (w + 10) * 2000 / maxi(1, chord)
	var isl_c := maxi(int(fd.get("isla_centro", 60)), (center_r() + 3) * 10)
	var ford_c := maxi(int(fd.get("vado_centro", 100)), maxi(merge + 30, isl_c + 26))
	var isl_pts: Array = []
	var isl_r: Array = []
	var ford_r: Array = []
	crossings = [Vector2i(cen, cen)]
	for it: Dictionary in fd.get("islas", []):
		for p in _seam_pts(_with_site(it)):
			isl_pts.append(p)
			isl_r.append(int(it["radio"]))
			ford_r.append(int(it["vado"]))
			crossings.append(p)
	var gal: Dictionary = fd.get("galeria", {})
	var ba: Dictionary = fd.get("barranca", {})
	# Ni monte ni barrancas donde la tierra entre dos ríos es angosta (cerca del centro con muchas
	# bases): ahí un árbol de más o de menos por el redondeo cerraba la cuña de una base y no la de
	# otra (8 jugadores: de 92 a 218 casillas al sitio del centro).
	var neck := (w + int(gal.get("ancho", 46)) + 20) * 2000 / maxi(1, chord)
	for idx in n * n:
		var ds := g_ds[idx]
		var dc := g_dc[idx]
		var h := _lomas(idx)
		var wt := 0
		var dw := ds + (_nz(idx, 4, sd2) - 500) * 10 / 1000
		if dw < w:
			wt = 1
		if dw < w + 34:
			h = 0
		# Cruces: isla (tierra) rodeada de vado sobre el río.
		var dcross := 1 << 30
		if dc < isl_c:
			wt = 0
			h = 1
		elif dc < ford_c and wt == 1:
			wt = 2
		dcross = dc
		for k in isl_pts.size():
			var d := _dist_any(idx, [isl_pts[k]])
			dcross = mini(dcross, d)
			if d < isl_r[k]:
				wt = 0
				h = 0
			elif d < ford_r[k] and wt == 1:
				wt = 2
		wat[idx] = wt
		hgt[idx] = h
		if wt == 0 and dc >= maxi(isl_c, neck):
			# Monte de galería a lo largo de la orilla, lejos de los cruces.
			if ds >= w + 6 and ds < w + int(gal.get("ancho", 46)) and dcross > int(gal.get("lejos_cruce", 115)) and _nz(idx, 5, sd3) > 360:
				wood[idx] = _wood(int(gal.get("densidad", 60)))
			# Barrancas: la orilla alta, cortada.
			if ds >= w + 26 and ds < w + 38 and dcross > int(ba.get("lejos_cruce", 140)) and _nz(idx, 6, sd3 + 5) > int(ba.get("umbral", 520)):
				rck[idx] = 1
			if ds >= w + 38:
				hgt[idx] = maxi(h, 1 if _nz(idx, 9, sd2 + 9) > 380 else 0)
		_back(idx, at, at_pct)
	# Trazo de cada río para la imagen (la corriente va del borde al centro); no es estado.
	for s in seams:
		var path: Array[Vector2i] = []
		var k := R * 2 * 2 / 10
		while k > 0:
			var p := Vector2i(cen, cen) + Vector2i(s.x * k / 1000, s.y * k / 1000)
			var t := Vector2i(p.x / 2, p.y / 2)
			if map.in_bounds(t.x, t.y) and (path.is_empty() or path[-1] != t):
				path.append(t)
			k -= 2
		if path.size() > 1:
			sim.rivers.append(path)


func _monte() -> void:
	var dens := _wood(int(fd.get("densidad", 82)))
	var pw := int(fd.get("picada", 34)) / 2
	var ring := R * (int(fd.get("anillo_pct", 58)) + site_shift) / 100 # el anillo pasa por los sitios
	var cc := int(fd.get("claro_centro", 100))
	var lakes: Array = []
	var lake_r: Array = []
	for lk: Dictionary in fd.get("lagunas", []):
		for p in _seam_pts(_with_site(lk)):
			lakes.append(p)
			lake_r.append(int(lk["radio"]))
	for idx in n * n:
		hgt[idx] = _lomas(idx)
		var dc := g_dc[idx]
		var wob := (_nz(idx, 4, sd2) - 500) * 12 / 1000
		var path := (g_sd[idx] + wob < pw and g_fw[idx] > 0) or absi(dc - ring + wob) < pw or dc < cc
		if path:
			keep[idx] = 1
			hgt[idx] = mini(hgt[idx], 1)
		else:
			# Claros sueltos y monte más ralo en manchones, para que no sea una alfombra.
			var v := _nz(idx, 6, sd3)
			wood[idx] = 0 if v < 230 else (dens * 70 / 100 if v < 330 else dens)
		for k in lakes.size():
			var rr: int = lake_r[k] + (_nz(idx, 4, sd2 + 1) - 500) * 12 / 1000
			if _dist(idx, lakes[k]) < rr:
				wat[idx] = 1
				wood[idx] = 0


func _riqueza(at: Dictionary, at_pct: int) -> void:
	var hoya := R * int(fd.get("hoya_pct", 36)) / 100
	var mes := hoya + int(fd.get("meseta", 70))
	var th := int(fd.get("grosor", 15))
	var pw := int(fd.get("paso", 44)) / 2
	var mt: Dictionary = fd.get("monte", {})
	for idx in n * n:
		var dc := g_dc[idx]
		var dcw := dc + (_nz(idx, 5, sd2) - 500) * 24 / 1000
		var pass_ := g_sd[idx] < pw or g_ds[idx] < pw
		var h := 0
		if dcw < hoya:
			h = 0
		elif dcw < mes:
			h = 2 if dcw < mes - 30 else 1
			if dcw < hoya + th and not pass_:
				rck[idx] = 1
		else:
			h = _lomas(idx)
		if pass_ and dcw < mes + 20:
			keep[idx] = 1
			h = mini(h, 1)
		hgt[idx] = h
		if dcw >= mes + 30 and _nz(idx, 8, sd3) > int(mt.get("umbral", 690)):
			wood[idx] = _wood(int(mt.get("densidad", 72)))
		_back(idx, at, at_pct)


# ---------------------------------------------------------------- Megaazar

## --- megaazar (proceso/123) --- Radio (décimas) de lo que ocupa el centro: la falda del cerro o
## el borde de la hoya; 0 si el centro es llano. El agua y el monte cerrado empiezan más afuera.
func center_feature_r() -> int:
	var cer: Dictionary = fd.get("cerro", {})
	if not cer.is_empty():
		return R * int(cer.get("cima_pct", 16)) / 100 + int(cer.get("anillo", 50)) + int(cer.get("falda", 70))
	var ho: Dictionary = fd.get("hoya_centro", {})
	if not ho.is_empty():
		return R * int(ho.get("hoya_pct", 34)) / 100 + int(ho.get("meseta", 66))
	return 0


## La receta sorteada (Sim._mega_roll) armada con las piezas de los cinco mapas, todas en el marco
## de cada base: centro (cerro, hoya o llano), agua (arroyos, río con vados, islas), relieve, monte
## (isletas, murallas con picadas, galería), peñas (peñascos, crestas) y lagunas. Cada pieza está
## si su clave está en la forma.
func _mega(at: Dictionary, at_pct: int) -> void:
	var cer: Dictionary = fd.get("cerro", {})
	var hoc: Dictionary = fd.get("hoya_centro", {})
	var ar: Dictionary = fd.get("arroyo", {})
	var rio: Dictionary = fd.get("rio", {})
	var isl: Dictionary = fd.get("islas", {})
	var mur: Dictionary = fd.get("murallas", {})
	var gal: Dictionary = fd.get("galeria", {})
	var cre: Dictionary = fd.get("crestas", {})
	var mt: Dictionary = fd.get("monte", {})
	var feat := center_feature_r()
	# Cerro
	var top := R * int(cer.get("cima_pct", 16)) / 100
	var mid := top + int(cer.get("anillo", 50))
	var foot := mid + int(cer.get("falda", 70))
	var cth := int(cer.get("grosor", 15))
	var ramp := int(cer.get("rampa", 46)) / 2
	var seam_ramps := two and bool(cer.get("rampas_costura_2j", false))
	# Hoya
	var hoya := R * int(hoc.get("hoya_pct", 34)) / 100
	var mes := hoya + int(hoc.get("meseta", 66))
	var hth := int(hoc.get("grosor", 15))
	var hpw := int(hoc.get("paso", 44)) / 2
	# Agua por las costuras: río (o los brazos entre islas) desde `start`, con vados.
	var wd: Dictionary = rio if not rio.is_empty() else isl
	var w := int(wd.get("ancho", 0)) / 2
	var aw := int(ar.get("ancho", 0)) / 2
	var start := 0
	var ring := 0
	var ring_w := 0
	var ring_ford := int(isl.get("vado_eje", 34))
	if not rio.is_empty():
		start = R * int(rio.get("desde_pct", 0)) / 100
		if feat > 0:
			start = maxi(start, feat + 30)
	if not isl.is_empty():
		ring = maxi(R * int(isl.get("foso_pct", 40)) / 100, feat + 50)
		ring_w = int(isl.get("foso", 44)) / 2
		start = ring
	var isl_c := 0
	var ford_c := 0
	if w > 0 and start == 0:
		# Río hasta el centro: isla al medio y vado alrededor, como Río con vados (con muchas bases
		# los ríos se juntan cerca del centro y el vado tiene que pasar de donde se juntan).
		var chord := _len10(seams[0] - seams[1 % seams.size()]) / 5
		var merge := (w + 10) * 2000 / maxi(1, chord)
		isl_c = maxi(int(rio.get("isla_centro", 58)), (center_r() + 3) * 10)
		ford_c = maxi(int(rio.get("vado_centro", 84)), maxi(merge + 30, isl_c + 26))
	var fords: Array = []
	var ford_r: Array = []
	crossings = [Vector2i(cen, cen)]
	for vd: Dictionary in wd.get("vados", []):
		for p in _seam_pts(_with_site(vd)):
			fords.append(p)
			ford_r.append(int(vd["radio"]))
			crossings.append(p)
	var lakes: Array = []
	var lake_r: Array = []
	for lk: Dictionary in fd.get("lagunas", []):
		for p in _seam_pts(_with_site(lk)):
			lakes.append(p)
			lake_r.append(int(lk["radio"]))
	var groves: Array = fd.get("isletas", [])
	var crag := int(fd.get("penascos", 0))
	var wline := w if w > 0 else aw # la orilla para la galería
	var mpw := int(mur.get("picada", 34)) / 2
	var mring := R * site_pct / 100
	var mcc := maxi(int(mur.get("claro_centro", 100)), feat + 20)
	var mdens := _wood(int(mur.get("densidad", 80)))
	for idx in n * n:
		var dc := g_dc[idx]
		var ds := g_ds[idx]
		var u := dc * 100 / R
		var h := _lomas(idx)
		var wt := 0
		# Centro: cerro de tres niveles con una subida por base, u hoya con barrancas y pasos.
		if not cer.is_empty() and dc < foot + 60:
			var dcw := dc + (_nz(idx, 5, sd2) - 500) * 26 / 1000
			var in_ramp := g_sd[idx] < ramp or (seam_ramps and ds < ramp)
			if dcw < foot:
				h = 3 if dcw < top else (2 if dcw < mid else 1)
			if not in_ramp:
				if dcw >= top and dcw < top + cth:
					rck[idx] = 1
				elif dcw >= mid and dcw < mid + cth - 4 and _nz(idx, 4, sd3 + 3) > 420:
					rck[idx] = 1
			elif dc < foot + 30:
				keep[idx] = 1
		if not hoc.is_empty() and dc < mes + 40:
			var dcw := dc + (_nz(idx, 5, sd2) - 500) * 24 / 1000
			var pass_ := g_sd[idx] < hpw or ds < hpw
			if dcw < hoya:
				h = 0
			elif dcw < mes:
				h = 2 if dcw < mes - 30 else 1
				if dcw < hoya + hth and not pass_:
					rck[idx] = 1
			if pass_ and dcw < mes + 20:
				keep[idx] = 1
				h = mini(h, 1)
		# Arroyos: agua baja por las costuras (se vadea, no se edifica).
		if aw > 0:
			if ds < aw and u >= int(ar.get("desde_pct", 30)) and u <= int(ar.get("hasta_pct", 160)):
				wt = 2
				h = 0
			elif ds < aw + 25:
				h = 0
		# Río o brazos entre islas por las costuras, desde `start`.
		var dcross := dc
		if w > 0:
			var dw := ds + (_nz(idx, 4, sd2) - 500) * 10 / 1000
			if dw < w and dc >= start:
				wt = 1
			if dw < w + 34 and dc >= start - 34:
				h = 0
			if start == 0:
				if dc < isl_c:
					wt = 0
					h = 1
				elif dc < ford_c and wt == 1:
					wt = 2
			for k in fords.size():
				var d := _dist_any(idx, [fords[k]])
				dcross = mini(dcross, d)
				if d < ford_r[k] and wt == 1:
					wt = 2
				# Las orillas del vado, sin monte ni peñas: con monte cerrado y el mercado neutral
				# junto al vado de afuera, unas bases cruzaban y otras daban la vuelta (8 jugadores:
				# 822 contra 1012 al vecino).
				if d < ford_r[k] + int(wd.get("orilla_vado", 40)):
					keep[idx] = 1
		# Islas: foso alrededor del centro con un vado (bajío) en el eje de cada base.
		if ring > 0:
			var dr := absi(dc + (_nz(idx, 4, sd2 + 2) - 500) * 10 / 1000 - ring)
			if dr < ring_w:
				wt = 2 if g_sd[idx] < ring_ford and g_fw[idx] > 0 else 1
				h = 0
			elif dr < ring_w + 30:
				h = mini(h, 1)
		# Lagunas sobre las costuras.
		for k in lakes.size():
			var rr: int = lake_r[k] + (_nz(idx, 4, sd2) - 500) * 14 / 1000
			if _dist(idx, lakes[k]) < rr:
				wt = 1
		# Monte: isletas en el marco de la base, manchones sueltos, murallas con picadas, galería.
		for gv: Dictionary in groves:
			var gx := R * int(gv["adelante_pct"]) / 100
			var gy := R * int(gv["costado_pct"]) / 100
			var dx := g_fw[idx] - gx
			var dy := g_sd[idx] - gy
			var rg := int(gv["radio"]) + (_nz(idx, 3, sd3) - 500) * 12 / 1000
			if dx * dx + dy * dy < rg * rg:
				wood[idx] = _wood(88)
		if not mt.is_empty() and dc >= feat + 40 and _nz(idx, 8, sd3) > int(mt.get("umbral", 660)):
			wood[idx] = maxi(wood[idx], _wood(int(mt.get("densidad", 72))))
		if not mur.is_empty() and dc >= feat:
			var wob := (_nz(idx, 4, sd2) - 500) * 12 / 1000
			if (g_sd[idx] + wob < mpw and g_fw[idx] > 0) or absi(dc - mring + wob) < mpw or dc < mcc:
				keep[idx] = 1
				h = mini(h, 1)
			else:
				var v := _nz(idx, 6, sd3)
				wood[idx] = 0 if v < 230 else (mdens * 70 / 100 if v < 330 else mdens)
		if not gal.is_empty() and wt == 0 and wline > 0 and dc >= maxi(start, feat + 20):
			if ds >= wline + 6 and ds < wline + int(gal.get("ancho", 46)) and dcross > int(gal.get("lejos_cruce", 115)) and _nz(idx, 5, sd3) > 360:
				wood[idx] = maxi(wood[idx], _wood(int(gal.get("densidad", 62))))
		# Peñas: peñascos sueltos o crestas a los dos lados de cada costura, cortadas.
		if crag > 0 and wt == 0 and _nz(idx, 4, sd2 + 7) > crag and ds > 60 and u > 30 and u < 125 and dc >= feat:
			rck[idx] = 1
		if not cre.is_empty() and wt == 0 and dc >= feat + 30:
			var ld := int(cre.get("lado", 70))
			var gr := int(cre.get("grosor", 12)) / 2
			if absi(ds - ld) < gr and u >= int(cre.get("desde_pct", 50)) and u <= int(cre.get("hasta_pct", 118)) and dcross > int(cre.get("lejos_cruce", 120)) and _nz(idx, 4, sd3) > int(cre.get("umbral", 400)):
				rck[idx] = 1
		if wt == 1 or keep[idx] != 0: # agua honda y claros (subidas, pasos, picadas, orillas de los vados)
			rck[idx] = 0
			wood[idx] = 0
		if wt == 1:
			h = 0
		wat[idx] = wt
		hgt[idx] = h
		_back(idx, at, at_pct)
	if not cer.is_empty():
		for idx in n * n:
			if g_dc[idx] < 40:
				rck[idx] = 0
				hgt[idx] = 3


## Trazo de cada río para la imagen (la corriente va del borde hacia adentro), como en Río con
## vados; no es estado. Se pone con la receta ya elegida.
func trace_rivers() -> void:
	var rio: Dictionary = fd.get("rio", {})
	if rio.is_empty() and fd.get("islas", {}).is_empty():
		return
	var start := R * int(rio.get("desde_pct", 0)) / 100 if not rio.is_empty() else 0
	for s in seams:
		var path: Array[Vector2i] = []
		var k := R * 2 * 2 / 10
		while k > start * 2 / 10:
			var p := Vector2i(cen, cen) + Vector2i(s.x * k / 1000, s.y * k / 1000)
			var t := Vector2i(p.x / 2, p.y / 2)
			if map.in_bounds(t.x, t.y) and (path.is_empty() or path[-1] != t):
				path.append(t)
			k -= 2
		if path.size() > 1:
			sim.rivers.append(path)


## --- megaazar --- ¿La receta esculpida es justa? Antes de poner nada en la grilla: desde cada
## base (por lo que no es agua honda ni peña) se llega a las demás bases, al centro y a cada sitio
## de las costuras; y el camino al centro, al sitio más cercano y el medio a las demás bases no
## difieren entre la mejor y la peor base más que `tol_path` / `tol_site` %. Caminos octiles, como el
## validador (el monte todavía no está y deja picadas).
func consistent(tol_path: int, tol_site: int) -> bool:
	var nn := n * n
	var ok := PackedByteArray()
	ok.resize(nn)
	for idx in nn:
		ok[idx] = 1 if wat[idx] != 1 and rck[idx] == 0 else 0
		# El monte planeado, como lo va a plantar `plant` (sin el aire alrededor de lo que todavía
		# no está ni las picadas que abre): con 8 bases, río y monte cerrado, tres bases tenían al
		# vecino a 1012 y las demás a 822 por árboles que el redondeo dejaba de un lado del vado.
		var d := int(wood[idx])
		if d > 0 and keep[idx] == 0 and wat[idx] == 0 and Sim._lattice(g_fw[idx] / 10 + 400, g_sd[idx] / 10 + 400, sd1 + 11) % 100 < d:
			ok[idx] = 0
	var bt: Array[Vector2i] = []
	for b in bc:
		bt.append(Vector2i(b.x / 2, b.y / 2))
	var st: Array[Vector2i] = []
	if site_pct > 0:
		for j in seams.size():
			var p := seam_point(j, site_pct)
			st.append(Vector2i(p.x / 2, p.y / 2))
	var cen_t := Vector2i(cen / 2, cen / 2)
	var to_c: Array = []
	var to_s: Array = []
	var to_b: Array = []
	var to_r: Array = [] # la base vecina más cerca
	# Cada camino se divide por la distancia octil en línea recta (milésimas): lo que se mide es
	# cuánto rodeo pone el terreno, no el redondeo de dónde cae cada base en el círculo (con 5
	# bases, en llano, el centro ya queda a 672 de una y a 740 de otra).
	for i in bt.size():
		var dist := _bfs(ok, bt[i])
		var dcn := _near(dist, cen_t)
		if dcn < 0:
			return false
		to_c.append(dcn * 1000 / maxi(1, _oct(bt[i], cen_t)))
		var best := 1 << 30
		var best_o := 1
		for t in st:
			var d := _near(dist, t)
			if d < 0:
				return false
			if d < best:
				best = d
				best_o = maxi(1, _oct(bt[i], t))
		if not st.is_empty():
			to_s.append(best * 1000 / best_o)
		var tot := 0
		var near := 1 << 30
		for j in bt.size():
			if j != i:
				var d := _near(dist, bt[j])
				if d < 0:
					return false
				tot += d * 1000 / maxi(1, _oct(bt[i], bt[j]))
				near = mini(near, d)
		to_b.append(tot / maxi(1, bt.size() - 1))
		to_r.append(near)
	return _even(to_c, tol_path) and _even(to_b, tol_path) and _even(to_r, tol_path) and _even(to_s, tol_site)


## Distancia octil en línea recta entre dos casillas (10 de lado, 14 en diagonal).
static func _oct(a: Vector2i, b: Vector2i) -> int:
	var dx := absi(a.x - b.x)
	var dy := absi(a.y - b.y)
	return 10 * maxi(dx, dy) + 4 * mini(dx, dy)


static func _even(vals: Array, tol: int) -> bool:
	if vals.is_empty():
		return true
	var lo := int(vals.min())
	return (int(vals.max()) - lo) * 100 <= tol * maxi(1, lo)


## Dijkstra octil (10 de lado, 14 en diagonal, sin cortar esquinas), como tests/mapas_validos.gd:
## con 4 vecinos una base en diagonal quedaba un 40 % más lejos que una de frente.
func _bfs(ok: PackedByteArray, from: Vector2i) -> PackedInt32Array:
	var dist := PackedInt32Array()
	dist.resize(n * n)
	dist.fill(-1)
	var s0 := from.y * n + from.x
	dist[s0] = 0
	var buckets := {0: PackedInt32Array([s0])}
	var left := 1
	var cur := 0
	while left > 0:
		if not buckets.has(cur):
			cur += 1
			continue
		var bk: PackedInt32Array = buckets[cur]
		buckets.erase(cur)
		left -= bk.size()
		for c in bk:
			if dist[c] != cur:
				continue
			var cx := c % n
			var cy := c / n
			for dy in range(-1, 2):
				var y := cy + dy
				if y < 0 or y >= n:
					continue
				for dx in range(-1, 2):
					var x := cx + dx
					if (dx == 0 and dy == 0) or x < 0 or x >= n:
						continue
					var j := y * n + x
					if ok[j] == 0:
						continue
					var diag := dx != 0 and dy != 0
					if diag and (ok[cy * n + x] == 0 or ok[y * n + cx] == 0):
						continue
					var nd := cur + (14 if diag else 10)
					if dist[j] < 0 or nd < dist[j]:
						dist[j] = nd
						if not buckets.has(nd):
							buckets[nd] = PackedInt32Array()
						var pa: PackedInt32Array = buckets[nd]
						pa.append(j)
						buckets[nd] = pa
						left += 1
		cur += 1
	return dist


## Lo más cerca que se llega a la casilla `t` (en un cuadro de 5 × 5 a su alrededor), o -1.
func _near(dist: PackedInt32Array, t: Vector2i) -> int:
	var best := -1
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			var x := t.x + dx
			var y := t.y + dy
			if x >= 0 and y >= 0 and x < n and y < n:
				var d := dist[y * n + x]
				if d >= 0 and (best < 0 or d < best):
					best = d
	return best


# ---------------------------------------------------------------- Monte

## Planta el monte de la forma después de los recursos y edificios: no tapa nada (dos casillas
## de aire alrededor de vetas, sitios y edificios) y abre picadas si algo quedó encerrado.
func plant() -> void:
	var nn := n * n
	var plan := PackedByteArray()
	plan.resize(nn)
	var air := PackedByteArray()
	air.resize(nn)
	for e in sim.entities:
		if not e.alive or e.type == "arbol":
			continue
		var r := 3 if e.is_building() else 2
		for yy in range(e.ty - r, e.ty + e.h + r):
			for xx in range(e.tx - r, e.tx + e.w + r):
				if map.in_bounds(xx, yy):
					air[yy * n + xx] = 1
	for idx in nn:
		var d := int(wood[idx])
		if d <= 0 or keep[idx] != 0 or air[idx] != 0:
			continue
		var tx := idx % n
		var ty := idx / n
		if map.occupant(tx, ty) != -1 or map.water[idx] != 0 or sim.comercio.near_neutral(Vector2i(tx, ty), 6):
			continue
		if Sim._lattice(g_fw[idx] / 10 + 400, g_sd[idx] / 10 + 400, sd1 + 11) % 100 < d:
			plan[idx] = 1
	_open_paths(plan)
	for idx in nn:
		if plan[idx] != 0:
			sim.spawn_resource("arbol", idx % n, idx / n)


## Lo que no se alcanza desde la base 0 con el monte planeado: vetas, sitios, otras bases. Para
## cada cosa encerrada se abre el camino más corto a lo alcanzado, sacando árboles del plan.
func _open_paths(plan: PackedByteArray) -> void:
	var nn := n * n
	var reach := PackedByteArray()
	reach.resize(nn)
	var start := map.nearest_free(sim.bases[0].x + 6, sim.bases[0].y + 6, 8)
	if start.x < 0:
		return
	_flood(reach, plan, [start])
	var targets: Array[Vector2i] = []
	for i in mini(sim.players.size(), sim.bases.size()):
		var b := sim.bases[i] + Vector2i(2, 2)
		var s := map.nearest_free(b.x + 4, b.y + 4, 8)
		if s.x >= 0:
			targets.append(s)
	for e in sim.entities:
		if e.alive and e.type != "arbol" and (e.is_resource() or e.owner < 0):
			var sp := _free_side(e, plan)
			if sp.x >= 0:
				targets.append(sp)
	for t in targets:
		if reach[t.y * n + t.x] != 0:
			continue
		# Camino más corto (BFS) por lo libre o con árbol planeado, hasta lo alcanzado.
		var prev := PackedInt32Array()
		prev.resize(nn)
		prev.fill(-2)
		var q: Array[int] = [t.y * n + t.x]
		prev[q[0]] = -1
		var hit := -1
		var qi := 0
		while qi < q.size():
			var c: int = q[qi]
			qi += 1
			if reach[c] != 0:
				hit = c
				break
			var cx := c % n
			var cy := c / n
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var x := cx + d.x
				var y := cy + d.y
				if x < 0 or y < 0 or x >= n or y >= n:
					continue
				var j := y * n + x
				if prev[j] != -2 or (map.solid[j] != 0 and plan[j] == 0):
					continue
				prev[j] = c
				q.append(j)
		if hit < 0:
			continue
		var seeds: Array[Vector2i] = []
		var c := hit
		while c >= 0:
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var x := c % n + dx
					var y := c / n + dy
					if x >= 0 and y >= 0 and x < n and y < n and (dx == 0 or dy == 0):
						plan[y * n + x] = 0
			seeds.append(Vector2i(c % n, c / n))
			c = prev[c]
		_flood(reach, plan, seeds)


func _flood(reach: PackedByteArray, plan: PackedByteArray, seeds: Array[Vector2i]) -> void:
	var stack: Array[int] = []
	for s in seeds:
		var i := s.y * n + s.x
		if map.solid[i] == 0 and plan[i] == 0 and reach[i] == 0:
			reach[i] = 1
			stack.append(i)
	while not stack.is_empty():
		var c: int = stack.pop_back()
		var cx := c % n
		var cy := c / n
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var x := cx + d.x
			var y := cy + d.y
			if x < 0 or y < 0 or x >= n or y >= n:
				continue
			var j := y * n + x
			if reach[j] == 0 and map.solid[j] == 0 and plan[j] == 0:
				reach[j] = 1
				stack.append(j)


## Una casilla pisable junto a la entidad (sin árbol planeado), o (-1, -1).
func _free_side(e: SimEntity, plan: PackedByteArray) -> Vector2i:
	for yy in range(e.ty - 1, e.ty + e.h + 1):
		for xx in range(e.tx - 1, e.tx + e.w + 1):
			if map.in_bounds(xx, yy) and map.solid[yy * n + xx] == 0 and plan[yy * n + xx] == 0:
				return Vector2i(xx, yy)
	# Todo tapado: la casilla de al lado aunque tenga árbol planeado (se abre).
	for yy in range(e.ty - 1, e.ty + e.h + 1):
		for xx in range(e.tx - 1, e.tx + e.w + 1):
			if map.in_bounds(xx, yy) and (map.solid[yy * n + xx] == 0 or plan[yy * n + xx] != 0):
				plan[yy * n + xx] = 0
				return Vector2i(xx, yy)
	return Vector2i(-1, -1)


# ---------------------------------------------------------------- Sitios y vetas del medio

## Casillas del centro a las vetas del medio: las de la forma, pero con lugar para que entre una
## por costura con paso entre ellas hacia el sitio (con 8 bases y 4 casillas lo encerraban).
func center_r() -> int:
	return maxi(int(fd.get("centro_vetas", 9)), seams.size() * 3 / 4 + 1)

## Punto a `tiles` casillas del centro por el rumbo `dir` (milésimas), corrido `side` de costado.
func _from_center(dir: Vector2i, tiles: int, side: int = 0) -> Vector2i:
	var q := Vector2i(-dir.y, dir.x)
	return Vector2i(cen, cen) + Vector2i(dir.x * tiles * 2 / 1000, dir.y * tiles * 2 / 1000) + Vector2i(q.x * side * 2 / 1000, q.y * side * 2 / 1000)


## Sitios: el del centro y uno por costura a `site_pct` (el Cerro del medio, solo el de la cima,
## y neutral: docs/diseno/32, N6, ningún lugar sagrado vivo de un pueblo como único sitio).
func place_sites() -> void:
	var ctype := "sitio_sagrado" if bool(fd.get("sitio_neutral", false)) else sim._site_type()
	_site(Vector2i(cen, cen), ctype, true)
	if site_pct <= 0:
		return
	for j in (1 if two else seams.size()):
		_site(seam_point(j, site_pct), "sitio_sagrado", false)


func _site(p: Vector2i, type: String, fixed: bool) -> void:
	var t := _spot(tile_of(p, 2), 2, 0 if fixed else 4)
	if t.x < 0:
		return
	sim.spawn_building(type, -1, t.x, t.y, true)
	if two and not fixed:
		var m := sim._mirror(t, 2, 2)
		sim.spawn_building(type, -1, m.x, m.y, true)


## Primer lugar libre y seco de `w` × `w` (con una casilla de aire) en espiral hasta `r`; en
## 1 contra 1 también tiene que servir el espejo.
func _spot(t: Vector2i, w: int, r: int) -> Vector2i:
	for rr in r + 1:
		for dy in range(-rr, rr + 1):
			for dx in range(-rr, rr + 1):
				if maxi(absi(dx), absi(dy)) != rr:
					continue
				var c := t + Vector2i(dx, dy)
				if _fits(c, w) and (not two or c == sim._mirror(c, w, w) or _fits(sim._mirror(c, w, w), w)):
					return c
	return Vector2i(-1, -1)


func _fits(c: Vector2i, w: int) -> bool:
	if c.x < 1 or c.y < 1 or c.x + w > n - 1 or c.y + w > n - 1:
		return false
	if not map.is_free_rect(c.x - 1, c.y - 1, w + 2, w + 2):
		return false
	for yy in range(c.y, c.y + w):
		for xx in range(c.x, c.x + w):
			if map.is_water(xx, yy):
				return false
	return true


## Vetas del medio (una de arcilla por costura, a centro_vetas casillas), lejanas (sobre las
## costuras) y, en la Riqueza al medio, las ricas y la caza de la hoya (una tanda por base).
func place_contested() -> void:
	var cl: Dictionary = sim.data.reglas.get("arcilla", {})
	var cv := center_r()
	var camt := sim._min_amt("riqueza", int(cl.get("centro_por_jugador", 1000)))
	var nseams := 1 if two else seams.size()
	for j in nseams:
		_vein("riqueza", _from_center(seams[j], cv), camt)
	for lj: Dictionary in fd.get("lejos", []):
		var amt := sim._far_amt(str(lj["tipo"]), str(lj["clave"])) * int(lj.get("mult_pct", 100)) / 100
		for j in nseams:
			_vein(str(lj["tipo"]), seam_point(j, _with_site(lj), int(lj.get("costado", 0))), amt)
	var ho: Dictionary = fd.get("hoya", {})
	if not ho.is_empty():
		for i in (1 if two else bf.size()):
			var pct := int(ho.get("pct", 20))
			# Vetas ricas de la hoya: la cantidad de la forma, sin el «casa pobre» de minerales_pct.
			_vein("roca", axis_point(i, pct, 3), int(ho.get("roca", 1500)))
			_vein("riqueza", axis_point(i, pct, -3), int(ho.get("riqueza", 1500)))
			var vt := tile_of(axis_point(i, int(ho.get("venado_pct", 30)), int(ho.get("venado_costado", 7))), 1)
			if two:
				sim._cluster_sym("venado", vt, int(ho.get("venados", 6)))
			else:
				sim._cluster_at("venado", vt, int(ho.get("venados", 6)))


func _vein(type: String, p: Vector2i, amount: int) -> void:
	var t := _spot(tile_of(p, 2), 2, 6)
	if t.x < 0:
		return
	var e := sim.spawn_resource(type, t.x, t.y)
	e.amount = amount
	if two:
		var m := sim._mirror(t, 2, 2)
		var f := sim.spawn_resource(type, m.x, m.y)
		f.amount = amount

extends SceneTree
## --- mapas con pregunta --- (proceso/92) Validador de los cinco mapas con forma: cada mapa × cada
## bioma × 2, 4 y 8 jugadores × varias semillas. Mide, por base, con el buscador de caminos:
## - que haya camino entre todas las bases (sin empalizadas: se mide el terreno);
## - la diferencia entre la mejor y la peor base en el camino medio a las demás y al rival más cerca;
## - lo que tiene cerca (a 25 casillas, en círculo): comida, piedra, arcilla, madera;
## - el camino a cada sitio sagrado (al del centro y al más cercano);
## - lo disputado del medio (vetas a menos del 45 % de la distancia base-centro);
## - nada inalcanzable: toda veta, sitio y base tiene al lado una casilla a la que se llega.
## Los umbrales son de la prueba, no de balance.
## Uso: godot --headless --path . -s tests/mapas_validos.gd -- [--semillas=3] [--mapas=pampa,cerro]
##   [--biomas=andino] [--jugadores=2,4,8]

## Un solo pueblo para todos: se mide el mapa, no lo propio de cada pueblo (los guaraníes traen más
## caza y ningún rebaño; Ayutthaya, su khlong).
const CIV := "tawantinsuyu"
const TOL_CAMINO := 12 # % entre la mejor y la peor base
const TOL_SITIO := 12
const TOL_RECURSO := 15
const TOL_CAZA := 34 # manadas: se cuentan animales sueltos (uno de más o de menos en 3–6)
const RADIO := 30 # la veta media de piedra queda a 25 (recursos_mapa.roca_media_dist): con 25 el redondeo del giro la dejaba afuera

var fails := 0


func _init() -> void:
	var seeds := 3
	var data := SimData.load_default()
	var maps: Array = data.reglas.get("mapas_azar", [])
	var bios: Array = (data.reglas.get("biomas", {}) as Dictionary).keys().filter(func(k: String) -> bool: return not k.begins_with("_"))
	var nps: Array = [2, 4, 8]
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		match kv[0]:
			"semillas":
				seeds = int(kv[1])
			"mapas":
				maps = Array(kv[1].split(","))
			"biomas":
				bios = Array(kv[1].split(","))
			"jugadores":
				nps = Array(kv[1].split(",")).map(func(x: String) -> int: return int(x))
	print("mapa        jug  partidas  caminos(peor %)  rival(peor %)  sitios n  centro(peor %)  sitio cerca(peor %)  recursos a 30 (peor %)  medio (vetas, piedra+arcilla por jugador)  inalcanzables  ms")
	for m in maps:
		for np in nps:
			var agg := {"n": 0, "camino": 0, "rival": 0, "centro": 0, "cerca": 0, "sitios": [], "res": {}, "medio_n": 1 << 30, "medio_amt": 1 << 30, "inal": 0, "ms": 0}
			for b in bios:
				for sd in seeds:
					_one(str(m), str(b), int(np), 3000 + sd * 17 + int(np), agg)
					Sim.soltar_todas()
			var rs := []
			for k in ["comida", "roca", "riqueza", "arbol"]:
				rs.append("%s %d" % [k, int(agg["res"].get(k, 0))])
			print("%-11s %3d  %8d  %15d  %13d  %8s  %14d  %19d  %s  %d vetas, %d  %13d  %d" % [m, np, agg["n"], agg["camino"], agg["rival"], "/".join(PackedStringArray((agg["sitios"] as Array).map(func(x: int) -> String: return str(x)))), agg["centro"], agg["cerca"], ", ".join(PackedStringArray(rs)), agg["medio_n"], agg["medio_amt"], agg["inal"], agg["ms"] / maxi(1, agg["n"])])
	print("MAPAS VALIDOS: ", "OK" if fails == 0 else "%d problemas" % fails)
	quit(0 if fails == 0 else 1)


func _bad(msg: String) -> void:
	fails += 1
	if fails <= 60:
		print("   ✗ ", msg)


func _one(m: String, b: String, np: int, seed_v: int, agg: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	var s := Sim.new(seed_v, np, null, {"civs": range(np).map(func(_i: int) -> String: return CIV), "terreno": m, "bioma": b})
	agg["ms"] = int(agg["ms"]) + Time.get_ticks_msec() - t0
	agg["n"] = int(agg["n"]) + 1
	var tag := "%s/%s %dj semilla %d" % [m, b, np, seed_v]
	if s.terrain != m or s.biome != b:
		_bad("%s: salió %s/%s" % [tag, s.terrain, s.biome])
	var map := s.map
	var n := map.n
	for e in s.entities.duplicate():
		if e.alive and e.type in ["empalizada", "puerta"]:
			s.remove_quietly(e)
			map.clear(e.tx, e.ty, e.w, e.h)
	var c := Vector2i(n / 2, n / 2)
	# Campo de distancias (Dijkstra octil, décimas) desde el borde de cada capital: simétrico, sin
	# depender de qué casilla de salida o de llegada elija cada uno.
	var caps: Array = []
	for pid in np:
		var cap: SimEntity = null
		for e in s.buildings_of(pid):
			if e.capital:
				cap = e
		caps.append(cap)
	var fields: Array = []
	for pid in np:
		fields.append(_field(map, _ring(map, caps[pid])))
	# 1. Caminos entre todas las bases.
	var mean: Array = []
	var near: Array = []
	for pid in np:
		var tot := 0
		var lo := 1 << 30
		for q in np:
			if q == pid:
				continue
			var L := _at(fields[pid], _ring(map, caps[q]), n)
			if L < 0:
				_bad("%s: no hay camino de la base %d a la %d" % [tag, pid, q])
				continue
			tot += L
			if s.enemies(pid, q):
				lo = mini(lo, L)
		mean.append(tot / maxi(1, np - 1))
		near.append(lo)
	agg["camino"] = maxi(int(agg["camino"]), _spread(mean, tag + " camino medio", TOL_CAMINO))
	agg["rival"] = maxi(int(agg["rival"]), _spread(near, tag + " rival más cerca", TOL_CAMINO))
	# 2. Sitios: cuántos, y el camino al del centro y al más cercano.
	var sites := s.sacred_sites()
	var want := 1 if bool(s.terrain_def()["forma"].get("sitio_neutral", false)) else np + 1
	if sites.size() != want:
		_bad("%s: %d sitios (se esperaban %d)" % [tag, sites.size(), want])
	if not (agg["sitios"] as Array).has(sites.size()):
		(agg["sitios"] as Array).append(sites.size())
	var to_center: Array = []
	var to_near: Array = []
	for pid in np:
		var best := 1 << 30
		var cen := -1
		for st in sites:
			var L := _at(fields[pid], _ring(map, st), n)
			if L < 0:
				_bad("%s: la base %d no llega al sitio de %d,%d" % [tag, pid, st.tx, st.ty])
				continue
			best = mini(best, L)
			if absi(st.tx + 1 - n / 2) <= 1 and absi(st.ty + 1 - n / 2) <= 1:
				cen = L
		if cen < 0:
			_bad("%s: sin sitio en el centro" % tag)
		to_center.append(maxi(0, cen))
		to_near.append(best)
	agg["centro"] = maxi(int(agg["centro"]), _spread(to_center, tag + " camino al sitio del centro", TOL_SITIO))
	if want > 1:
		agg["cerca"] = maxi(int(agg["cerca"]), _spread(to_near, tag + " camino al sitio más cerca", TOL_SITIO))
	# 3. Recursos cerca de cada base.
	var per := {}
	for pid in np:
		var bc: Vector2i = s.bases[pid] + Vector2i(2, 2)
		for r in s.resources_near(bc.x, bc.y, RADIO):
			# Del centro de la base al centro del recurso (en medias casillas: así el espejo da igual).
			if (Vector2i(r.tx * 2 + r.w, r.ty * 2 + r.h) - bc * 2).length_squared() > RADIO * RADIO * 4:
				continue
			var k := "comida" if r.res_kind == "alimento" else r.type
			if not k in ["comida", "roca", "riqueza", "arbol"]:
				continue
			var key := "%s:%d" % [k, pid]
			per[key] = int(per.get(key, 0)) + (r.amount if k != "arbol" else 1)
		# El rebaño propio (unidades) también es comida de casa.
	for k in ["comida", "roca", "riqueza", "arbol"]:
		var vals: Array = []
		for pid in np:
			vals.append(int(per.get("%s:%d" % [k, pid], 0)))
		if int(vals.min()) <= 0:
			_bad("%s: alguna base sin %s a %d casillas: %s" % [tag, k, RADIO, str(vals)])
		# Los árboles se miden pero no fallan (como tests/equidad.gd): con 8 bases en un mapa cuadrado,
		# las de los lados tienen el monte del borde a 24 casillas y las de las diagonales no.
		var tol := TOL_CAZA if k == "comida" else (1000000 if k == "arbol" else TOL_RECURSO)
		var sp := _spread(vals, "%s %s a %d" % [tag, k, RADIO], tol)
		agg["res"][k] = maxi(int(agg["res"].get(k, 0)), sp)
	# 4. Lo del medio.
	var R := Sim.isqrt((s.bases[0] + Vector2i(2, 2) - c).length_squared())
	var mid_n := 0
	var mid_amt := 0
	for e in s.entities:
		if e.alive and e.is_resource() and e.type in ["roca", "riqueza"]:
			if (Vector2i(e.tx, e.ty) - c).length_squared() * 100 < R * R * 45 * 45 / 100:
				mid_n += 1
				mid_amt += e.amount
	if mid_n == 0:
		_bad("%s: nada disputado en el medio" % tag)
	agg["medio_n"] = mini(int(agg["medio_n"]), mid_n)
	agg["medio_amt"] = mini(int(agg["medio_amt"]), mid_amt / np)
	# 5. Inalcanzables: desde la base 0, por lo que no es sólido.
	var r0: Array[Vector2i] = _ring(map, caps[0])
	var reach := _flood(map, r0[0] if not r0.is_empty() else Vector2i(-1, -1))
	var inal := 0
	for e in s.entities:
		if not e.alive or e.type == "arbol" or e.type in ["empalizada", "puerta"]:
			continue
		if not (e.is_resource() or e.is_building()):
			continue
		var ok := false
		for yy in range(e.ty - 1, e.ty + e.h + 1):
			for xx in range(e.tx - 1, e.tx + e.w + 1):
				if map.in_bounds(xx, yy) and reach[yy * n + xx] != 0:
					ok = true
		if not ok:
			inal += 1
			_bad("%s: %s en %d,%d inalcanzable" % [tag, e.type, e.tx, e.ty])
	# 6. Nada de agua honda ni peñas pegado a una base.
	for pid in np:
		var bc: Vector2i = s.bases[pid] + Vector2i(2, 2)
		for dy in range(-16, 17):
			for dx in range(-16, 17):
				var x := bc.x + dx
				var y := bc.y + dy
				if map.in_bounds(x, y) and (map.rock[y * n + x] != 0 or map.water[y * n + x] == 1):
					_bad("%s: agua o peña a %d casillas de la base %d" % [tag, maxi(absi(dx), absi(dy)), pid])
					break
	agg["inal"] = int(agg["inal"]) + inal


## Casillas pisables alrededor de una entidad.
func _ring(map: SimMap, e: SimEntity) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if e == null:
		return out
	for yy in range(e.ty - 1, e.ty + e.h + 1):
		for xx in range(e.tx - 1, e.tx + e.w + 1):
			if map.in_bounds(xx, yy) and not map.is_solid(xx, yy) and (xx < e.tx or yy < e.ty or xx >= e.tx + e.w or yy >= e.ty + e.h):
				out.append(Vector2i(xx, yy))
	return out


## Distancia mínima del campo a alguna de las casillas, o -1.
func _at(f: PackedInt32Array, tiles: Array[Vector2i], n: int) -> int:
	var best := -1
	for t in tiles:
		var d := f[t.y * n + t.x]
		if d >= 0 and (best < 0 or d < best):
			best = d
	return best


## Dijkstra octil (10 de lado, 14 en diagonal, sin cortar esquinas como el A* del juego) desde
## varias casillas. -1 donde no se llega.
func _field(map: SimMap, src: Array[Vector2i]) -> PackedInt32Array:
	var n := map.n
	var dist := PackedInt32Array()
	dist.resize(n * n)
	dist.fill(-1)
	var buckets := {}
	for t in src:
		dist[t.y * n + t.x] = 0
		if not buckets.has(0):
			buckets[0] = []
		buckets[0].append(t.y * n + t.x)
	var cur := 0
	var left := src.size()
	var dirs := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]
	while left > 0:
		var bk: Array = buckets.get(cur, [])
		buckets.erase(cur)
		for i: int in bk:
			left -= 1
			if dist[i] != cur:
				continue
			var x := i % n
			var y := i / n
			for d: Vector2i in dirs:
				var qx := x + d.x
				var qy := y + d.y
				if not map.in_bounds(qx, qy) or map.is_solid(qx, qy):
					continue
				var diag := d.x != 0 and d.y != 0
				if diag and (map.is_solid(x + d.x, y) or map.is_solid(x, y + d.y)):
					continue
				var nd := cur + (14 if diag else 10)
				var j := qy * n + qx
				if dist[j] < 0 or nd < dist[j]:
					dist[j] = nd
					if not buckets.has(nd):
						buckets[nd] = []
					buckets[nd].append(j)
					left += 1
		cur += 1
	return dist


func _flood(map: SimMap, a: Vector2i) -> PackedByteArray:
	var n := map.n
	var seen := PackedByteArray()
	seen.resize(n * n)
	if a.x < 0:
		return seen
	var st: Array[Vector2i] = [a]
	seen[a.y * n + a.x] = 1
	while not st.is_empty():
		var p: Vector2i = st.pop_back()
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if map.in_bounds(q.x, q.y) and seen[q.y * n + q.x] == 0 and not map.is_solid(q.x, q.y):
				seen[q.y * n + q.x] = 1
				st.append(q)
	return seen


## Diferencia entre el mayor y el menor (en % del menor); avisa si pasa `tol`.
func _spread(vals: Array, what: String, tol: int) -> int:
	if vals.is_empty():
		return 0
	var lo := int(vals.min())
	var hi := int(vals.max())
	var sp := (hi - lo) * 100 / maxi(1, lo)
	if sp > tol:
		_bad("%s: %s (%d %%)" % [what, str(vals), sp])
	return sp


func _finalize() -> void:
	Sim.soltar_todas()

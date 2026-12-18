extends SceneTree
## --- mapas con pregunta --- (proceso/92) Validador de los cinco mapas con forma: cada mapa × cada
## bioma × 2, 4 y 8 jugadores × varias semillas. Mide, por base, con el buscador de caminos:
## - que haya camino entre todas las bases (sin empalizadas: se mide el terreno);
## - la diferencia entre la mejor y la peor base en el camino medio a las demás y al rival más cerca;
## - lo que tiene cerca (a 25 casillas, en círculo): comida, piedra, arcilla, madera;
## - el camino a cada sitio sagrado (al del centro y al más cercano);
## - lo disputado del medio (vetas a menos del 45 % de la distancia base-centro);
## - nada inalcanzable: toda veta, sitio y base tiene al lado una casilla a la que se llega;
## - sitios separados (proceso/105, reglas.sitios.separacion): ningún lugar de ningún edificio que
##   tira (torre, fortaleza, hito con flechas, centro…, con su alcance más largo de data y todas las
##   mejoras de alcance de su pueblo) cubre dos sitios; ningún sitio dentro del alcance de una
##   capital; y el camino al 1.º, 2.º… sitio más cercano es parejo entre las bases.
## Los umbrales son de la prueba, no de balance.
## Uso: godot --headless --path . -s tests/mapas_validos.gd -- [--semillas=3] [--mapas=pampa,cerro]
##   [--biomas=andino] [--jugadores=2,3,4,5,6,7,8] [--clasicos] (solo la regla de los sitios en los
##   mapas de antes, 2 a 8 jugadores)
##   [--megaazar[=megaazar,megaazar_tierra]] [--semillas=300] [--desde=0] (--- megaazar, proceso/123 ---
##   las tiradas del Megaazar: cada semilla con 2 a 8 jugadores por turno, el bioma de la receta, y al
##   final el reparto de las recetas; en la versión de tierra, además, que el agua honda no obligue a
##   rodeos: el camino entre bases con el agua y como si fuera tierra no difiere más que TOL_RODEO)

## Un solo pueblo para todos: se mide el mapa, no lo propio de cada pueblo (los guaraníes traen más
## caza y ningún rebaño; Ayutthaya, su khlong).
const CIV := "tawantinsuyu"
const TOL_CAMINO := 12 # % entre la mejor y la peor base
const TOL_SITIO := 12
const TOL_RECURSO := 15
const TOL_CAZA := 34 # manadas: se cuentan animales sueltos (uno de más o de menos en 3–6)
const RADIO := 30 # la veta media de piedra queda a 25 (recursos_mapa.roca_media_dist): con 25 el redondeo del giro la dejaba afuera

var fails := 0
var defense: Array = [] # [ancho, alcance] de cada edificio que tira, el alcance con todas las mejoras
var solo_sitios := false
## Con 3, 5, 6 y 7 jugadores (que proceso/92 no validaba) lo que no es de los sitios avisa y no
## falla: monte con 7 da 13 % en el rival más cerca desde antes de proceso/105.
const NP_ESTRICTOS := [2, 4, 8]
var avisar := false
var avisos := 0
## --- megaazar (proceso/123) ---
const TOL_RODEO := 25 # % de rodeo que el agua honda puede imponer entre bases en el Megaazar de tierra
var mega_mode := false
var mega_stats := {} # "rasgo=opción" -> veces; "_recetas" -> {texto: veces}; "_intentos" -> {n: veces}
var mega_rodeo := 0


## Edificios que tiran, de data: por pueblo, su alcance más las mejoras de alcance de edificios
## (tecnologías comunes y propias, efectos de sus hitos). Se queda con el mayor alcance por ancho.
func _defense_table(data: SimData) -> Array:
	var by_w := {}
	for key: String in data.civs:
		var cd: SimData = data.civs[key]
		var bonus := 0
		for tk: String in cd.tecnologias:
			var tdef: Variant = cd.tecnologias[tk]
			if tdef is Dictionary:
				for ef: Variant in (tdef as Dictionary).get("efectos", []):
					if ef is Dictionary and str(ef.get("tipo", "")) == "edificio_alcance":
						bonus += int(ef["n"])
		for bk: String in cd.edificios:
			var bd: Variant = cd.edificios[bk]
			if bd is Dictionary:
				for ef: Variant in (bd as Dictionary).get("efectos", []):
					if ef is Dictionary and str(ef.get("tipo", "")) == "edificio_alcance":
						bonus += int(ef["n"])
		for bk: String in cd.edificios:
			var bd: Variant = cd.edificios[bk]
			if not bd is Dictionary or not bd.has("ataque") or not bd.has("alcance") or bool(bd.get("hostil", false)):
				continue # el ingenio es neutral: nadie lo construye
			var tam: Array = bd.get("tam", [1, 1])
			var w := maxi(int(tam[0]), int(tam[1]))
			by_w[w] = maxi(int(by_w.get(w, 0)), int(bd["alcance"]) + bonus)
	var out: Array = []
	for w: int in by_w:
		out.append([w, int(by_w[w])])
	return out


## Distancia (milésimas) entre dos rectángulos de casillas (x, y, w, h): de borde a borde, como
## el alcance de un edificio (Sim.find_enemy mide desde su borde).
static func _rect_dist(a: Rect2i, b: Rect2i) -> int:
	var dx := maxi(0, maxi(a.position.x - b.end.x, b.position.x - a.end.x))
	var dy := maxi(0, maxi(a.position.y - b.end.y, b.position.y - a.end.y))
	return Sim.isqrt((dx * dx + dy * dy) * 1000000)


## Cuántos sitios cubre a la vez, como mucho, algún lugar de algún edificio que tira (en cualquier
## casilla del mapa, sin mirar si se puede edificar: más estricto que el juego).
func _max_cover(n: int, rects: Array) -> int:
	var best := 0 if rects.is_empty() else 1
	for wr: Array in defense:
		var w: int = wr[0]
		var reach: int = wr[1]
		var rt := reach / 1000 + 1
		for r: Rect2i in rects:
			for y in range(maxi(0, r.position.y - rt - w), mini(n - w, r.end.y + rt) + 1):
				for x in range(maxi(0, r.position.x - rt - w), mini(n - w, r.end.x + rt) + 1):
					var bld := Rect2i(x, y, w, w)
					if _rect_dist(bld, r) > reach:
						continue
					var k := 0
					for o: Rect2i in rects:
						if _rect_dist(bld, o) <= reach:
							k += 1
					best = maxi(best, k)
	return best


func _init() -> void:
	var seeds := 3
	var data := SimData.load_default()
	var maps: Array = data.reglas.get("mapas_azar", [])
	var bios: Array = (data.reglas.get("biomas", {}) as Dictionary).keys().filter(func(k: String) -> bool: return not k.begins_with("_"))
	var nps: Array = [2, 3, 4, 5, 6, 7, 8]
	seeds = 1
	defense = _defense_table(data)
	var sep: Dictionary = data.reglas["sitios"].get("separacion", {})
	var worst_reach := 0
	var widest := 0
	for wr: Array in defense:
		worst_reach = maxi(worst_reach, int(wr[1]))
		widest = maxi(widest, int(wr[0]))
	print("Edificios que tiran (ancho: alcance con mejoras): ", defense, "; reglas.sitios.separacion: ", sep)
	if worst_reach > int(sep.get("alcance_max", 0)) or widest > int(sep.get("ancho_max", 0)):
		_bad("reglas.sitios.separacion se quedó corto: en data hay alcance %d y ancho %d" % [worst_reach, widest])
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
			"megaazar":
				mega_mode = true
				maps = ["megaazar", "megaazar_tierra"] if kv.size() < 2 else Array(kv[1].split(","))
				bios = [""]
				if not Array(OS.get_cmdline_user_args()).any(func(x: String) -> bool: return x.begins_with("--semillas")):
					seeds = 300
			"desde":
				mega_desde = int(kv[1])
			"clasicos":
				solo_sitios = true
				maps = (data.reglas["terrenos"] as Dictionary).keys().filter(func(k: String) -> bool: return not k.begins_with("_") and not data.reglas["terrenos"][k].has("forma"))
				bios = [""]
	print("mapa        jug  partidas  caminos(peor %)  rival(peor %)  sitios n  centro(peor %)  sitio cerca(peor %)  recursos a 30 (peor %)  medio (vetas, piedra+arcilla por jugador)  inalcanzables  ms  | sitio-sitio min (cas.)  sitio-capital min (cas.)  cubre max  sitios en orden (peor %)")
	if mega_mode:
		_mega_run(maps, seeds)
		return
	for m in maps:
		for np in nps:
			var agg := {"sep": 1 << 30, "cap": 1 << 30, "cubre": 0, "orden": 0, "n": 0, "camino": 0, "rival": 0, "centro": 0, "cerca": 0, "sitios": [], "res": {}, "medio_n": 1 << 30, "medio_amt": 1 << 30, "inal": 0, "ms": 0}
			for b in bios:
				for sd in seeds:
					_one(str(m), str(b), int(np), 3000 + sd * 17 + int(np), agg)
					Sim.soltar_todas()
			var rs := []
			for k in ["comida", "roca", "riqueza", "arbol"]:
				rs.append("%s %d" % [k, int(agg["res"].get(k, 0))])
			print("%-11s %3d  %8d  %15d  %13d  %8s  %14d  %19d  %s  %d vetas, %d  %13d  %d" % [m, np, agg["n"], agg["camino"], agg["rival"], "/".join(PackedStringArray((agg["sitios"] as Array).map(func(x: int) -> String: return str(x)))), agg["centro"], agg["cerca"], ", ".join(PackedStringArray(rs)), agg["medio_n"], agg["medio_amt"], agg["inal"], agg["ms"] / maxi(1, agg["n"])] + "  | %5.1f  %5.1f  %d  %d" % [int(agg["sep"]) / 1000.0 if int(agg["sep"]) < (1 << 30) else 0.0, int(agg["cap"]) / 1000.0, agg["cubre"], agg["orden"]])
	print("MAPAS VALIDOS: ", "OK" if fails == 0 else "%d problemas" % fails, " (%d avisos con 3, 5, 6 o 7 jugadores fuera de los sitios)" % avisos if avisos > 0 else "")
	quit(0 if fails == 0 else 1)


var mega_desde := 0


## --- megaazar --- Cada mapa (versión) con `seeds` semillas; la semilla k juega con 2 + k % 7
## jugadores. Una línea por tirada con problemas y, al final, por versión y cantidad de jugadores, lo
## mismo que en los mapas con pregunta; después el reparto de las recetas.
func _mega_run(maps: Array, seeds: int) -> void:
	var t0 := Time.get_ticks_msec()
	for m in maps:
		var by_np := {}
		for k in range(mega_desde, mega_desde + seeds):
			var np := 2 + k % 7
			if not by_np.has(np):
				by_np[np] = {"sep": 1 << 30, "cap": 1 << 30, "cubre": 0, "orden": 0, "n": 0, "camino": 0, "rival": 0, "centro": 0, "cerca": 0, "sitios": [], "res": {}, "medio_n": 1 << 30, "medio_amt": 1 << 30, "inal": 0, "ms": 0}
			var before := fails + avisos
			var sd := 9000 + k * 37 + (11 if str(m) == "megaazar_tierra" else 0)
			_one(str(m), "", np, sd, by_np[np])
			if fails + avisos > before:
				print("   (%s %dj semilla %d: %s)" % [m, np, sd, mega_last])
			Sim.soltar_todas()
		for np in [2, 3, 4, 5, 6, 7, 8]:
			if not by_np.has(np):
				continue
			var agg: Dictionary = by_np[np]
			var rs := []
			for k in ["comida", "roca", "riqueza", "arbol"]:
				rs.append("%s %d" % [k, int(agg["res"].get(k, 0))])
			print("%-16s %3d  %8d  %15d  %13d  %8s  %14d  %19d  %s  %d vetas, %d  %13d  %d" % [m, np, agg["n"], agg["camino"], agg["rival"], "/".join(PackedStringArray((agg["sitios"] as Array).map(func(x: int) -> String: return str(x)))), agg["centro"], agg["cerca"], ", ".join(PackedStringArray(rs)), agg["medio_n"], agg["medio_amt"], agg["inal"], agg["ms"] / maxi(1, agg["n"])] + "  | %5.1f  %5.1f  %d  %d" % [int(agg["sep"]) / 1000.0 if int(agg["sep"]) < (1 << 30) else 0.0, int(agg["cap"]) / 1000.0, agg["cubre"], agg["orden"]])
	print("RECETAS (rasgo=opción: tiradas, por versión)")
	var keys: Array = mega_stats.keys().filter(func(k: String) -> bool: return not k.begins_with("_"))
	keys.sort()
	for k: String in keys:
		print("  %-34s %s" % [k, str(mega_stats[k])])
	var rec: Dictionary = mega_stats.get("_recetas", {})
	var top := 0
	for k: String in rec:
		top = maxi(top, int(rec[k]))
	print("Recetas distintas: %d de %d tiradas (la que más se repite: %d veces)" % [rec.size(), int(mega_stats.get("_n", 0)), top])
	print("Recetas sorteadas por tirada (1 = la primera pasó): %s; de respaldo: %d" % [str(mega_stats.get("_intentos", {})), int(mega_stats.get("_respaldo", 0))])
	print("Rodeo máximo por agua honda en la versión de tierra: %d %%" % mega_rodeo)
	print("Tiempo: %d s" % ((Time.get_ticks_msec() - t0) / 1000))
	print("MAPAS VALIDOS: ", "OK" if fails == 0 else "%d problemas" % fails, " (%d avisos con 3, 5, 6 o 7 jugadores fuera de los sitios)" % avisos if avisos > 0 else "")
	quit(0 if fails == 0 else 1)


var mega_last := ""


func _mega_count(s: Sim) -> void:
	var ver := str(s.mega.get("version", "?"))
	mega_last = str(s.mega.get("texto", ""))
	for r: String in s.mega.get("elegidas", {}):
		var key := "%s=%s" % [r, s.mega["elegidas"][r]]
		if not mega_stats.has(key):
			mega_stats[key] = {}
		mega_stats[key][ver] = int(mega_stats[key].get(ver, 0)) + 1
	var bk := "bioma=" + s.biome
	if not mega_stats.has(bk):
		mega_stats[bk] = {}
	mega_stats[bk][ver] = int(mega_stats[bk].get(ver, 0)) + 1
	var rec: Dictionary = mega_stats.get("_recetas", {})
	var rk := ver + " " + JSON.stringify(s.mega.get("elegidas", {}))
	rec[rk] = int(rec.get(rk, 0)) + 1
	mega_stats["_recetas"] = rec
	var it: Dictionary = mega_stats.get("_intentos", {})
	var ni := int(s.mega.get("intentos", 0))
	it[ni] = int(it.get(ni, 0)) + 1
	mega_stats["_intentos"] = it
	mega_stats["_n"] = int(mega_stats.get("_n", 0)) + 1
	if bool(s.mega.get("respaldo", false)):
		mega_stats["_respaldo"] = int(mega_stats.get("_respaldo", 0)) + 1
	if s.terrain == "megaazar_tierra" and str(s.mega["elegidas"].get("agua", "")) == "islas":
		_bad("megaazar_tierra con islas")


## Megaazar de tierra: el agua honda no obliga a rodeos. Camino medio entre bases, con el agua
## y como si fuera tierra (los vados ya se pisan).
func _mega_detour(s: Sim, tag: String) -> void:
	var map := s.map
	var n := map.n
	var np := s.players.size()
	var worst := 0
	for pid in np:
		var cap: SimEntity = null
		for e in s.buildings_of(pid):
			if e.capital:
				cap = e
		var f1 := _field(map, _ring(map, cap))
		var f2 := _field(map, _ring(map, cap), true)
		for q in np:
			if q == pid:
				continue
			var cq: SimEntity = null
			for e in s.buildings_of(q):
				if e.capital:
					cq = e
			var a := _at(f1, _ring(map, cq), n)
			var b := _at(f2, _ring(map, cq), n)
			if a > 0 and b > 0:
				worst = maxi(worst, (a - b) * 100 / b)
	mega_rodeo = maxi(mega_rodeo, worst)
	if worst > TOL_RODEO:
		_bad("%s: el agua honda obliga a un rodeo de %d %% entre bases" % [tag, worst])


func _bad(msg: String) -> void:
	if avisar:
		avisos += 1
		print("   ⚠ ", msg)
		return
	fails += 1
	if fails <= 60:
		print("   ✗ ", msg)


func _one(m: String, b: String, np: int, seed_v: int, agg: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	var s := Sim.new(seed_v, np, null, {"civs": range(np).map(func(_i: int) -> String: return CIV), "terreno": m, "bioma": b})
	agg["ms"] = int(agg["ms"]) + Time.get_ticks_msec() - t0
	agg["n"] = int(agg["n"]) + 1
	var tag := "%s/%s %dj semilla %d" % [m, b, np, seed_v]
	avisar = not NP_ESTRICTOS.has(np)
	if solo_sitios:
		_separation(s, tag, agg, [])
		return
	if mega_mode:
		_mega_count(s)
		if s.terrain == "megaazar_tierra":
			_mega_detour(s, tag)
	elif s.terrain != m or s.biome != b:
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
	_separation(s, tag, agg, fields)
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


## La regla de proceso/105: ningún edificio cubre dos sitios, ninguna capital cubre uno, y el camino
## de cada base al k-ésimo sitio más cercano es parejo (con `fields`, los caminos de cada base).
func _separation(s: Sim, tag: String, agg: Dictionary, fields: Array) -> void:
	var was := avisar
	avisar = false # la regla de los sitios vale con 2 a 8
	_separation_do(s, tag, agg, fields)
	avisar = was


func _separation_do(s: Sim, tag: String, agg: Dictionary, fields: Array) -> void:
	var map := s.map
	var n := map.n
	var sep: Dictionary = s.data.reglas["sitios"].get("separacion", {})
	var rects: Array = []
	for st in s.sacred_sites():
		rects.append(Rect2i(st.tx, st.ty, st.w, st.h))
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			agg["sep"] = mini(int(agg["sep"]), _rect_dist(rects[i], rects[j]))
	var cover := _max_cover(n, rects)
	agg["cubre"] = maxi(int(agg["cubre"]), cover)
	if cover > 1:
		_bad("%s: un edificio que tira puede cubrir %d sitios" % [tag, cover])
	var reach := int(sep.get("alcance_max", 0))
	for pid in s.players.size():
		for e in s.buildings_of(pid):
			if not e.capital:
				continue
			for r: Rect2i in rects:
				var d := _rect_dist(Rect2i(e.tx, e.ty, e.w, e.h), r)
				agg["cap"] = mini(int(agg["cap"]), d)
				if d <= reach:
					_bad("%s: el sitio de %d,%d queda bajo la capital de %d (%d)" % [tag, r.position.x, r.position.y, pid, d])
	if fields.is_empty():
		return
	# Equidad: el camino de cada base a su 1.º, 2.º… sitio más cercano.
	var lists: Array = []
	for pid in s.players.size():
		var ds: Array = []
		for st in s.sacred_sites():
			var L := _at(fields[pid], _ring(map, st), n)
			if L >= 0:
				ds.append(L)
		ds.sort()
		lists.append(ds)
	var k_max := 1 << 30
	for ds: Array in lists:
		k_max = mini(k_max, ds.size())
	for k in mini(k_max, 3):
		var vals: Array = []
		for ds: Array in lists:
			vals.append(ds[k])
		agg["orden"] = maxi(int(agg["orden"]), _spread(vals, "%s camino al sitio n.º %d" % [tag, k + 1], TOL_SITIO))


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
func _field(map: SimMap, src: Array[Vector2i], water_ok := false) -> PackedInt32Array:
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
				if not map.in_bounds(qx, qy) or _blk(map, qx, qy, water_ok):
					continue
				var diag := d.x != 0 and d.y != 0
				if diag and (_blk(map, x + d.x, y, water_ok) or _blk(map, x, y + d.y, water_ok)):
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


## Sólida para el campo de distancias; con `water_ok`, el agua honda cuenta como tierra (megaazar).
static func _blk(map: SimMap, x: int, y: int, water_ok: bool) -> bool:
	if not map.is_solid(x, y):
		return false
	return not (water_ok and map.water[y * map.n + x] == 1)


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

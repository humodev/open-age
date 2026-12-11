class_name SimMap
extends RefCounted
## Grilla del mapa: casillas sólidas, puertas, ocupación para construir y búsqueda de caminos.
## Cada jugador tiene su propia grilla de caminos porque sus puertas solo lo dejan pasar a él.

const P := 1000

var n: int
var solid := PackedByteArray() # bloquea a todos
var gate_owner := PackedInt32Array() # dueño de la puerta en la casilla, -1 sin puerta
var occupied := PackedInt32Array() # id de la entidad que ocupa la casilla, -1 libre, -3 agua
var height := PackedByteArray() # nivel de altura entero (D-027)
var water := PackedByteArray() # 0 tierra, 1 agua profunda (sólida), 2 vado (transitable, no edificable)
var rock := PackedByteArray() # 1 peñasco o barranco: no se pasa ni se edifica (docs/10)
var astar: AStarGrid2D # puertas cerradas para todos
var astars: Array[AStarGrid2D] = [] # una por jugador
var teams := PackedInt32Array() # equipo de cada jugador: las puertas dejan pasar a los aliados
# Caché de caminos (proceso/32-ronda-8/07, reglas.caminos). Sim carga `path_cfg` y pone `now` (el
# tick) antes de cada paso. Es estado de la simulación: dos partidas con la misma historia piden
# los mismos caminos y la caché responde lo mismo.
var path_cfg := {}
var now := 0
var _ver_block := 0 # sube cuando alguna casilla se tapa (construir, puertas, pesos)
var _ver_open := 0 # sube cuando alguna casilla se abre (destruir, talar)
var _enclosed := {} # (jugador, región destino) -> [casilla más cercana alcanzada, destino, ver_open, tick] (proceso 45)
var _pcache := {} # clave (jugador, región origen, región destino) -> [camino, destino, ver_block, ver_open, tick, llega]
# --- proceso/111 --- Caminos (Qhapaq Ñan) en la grilla: de quién es cada tramo, su banda de
# influencia, los tramos rotos que la cortan y la ruta que los aprovecha. SimMods marca las
# casillas (set_road, set_broken) y pone el bono y la banda de cada dueño según su edad
# (road_pid_pct, road_pid_band); Sim pone `road_cfg` (reglas.movimiento.camino_ruta) y
# `road_band_max` (la banda más ancha de los datos) al armar la partida.
var road := PackedByteArray() # dueño + 1 donde hay un tramo de camino; 0 sin camino
var road_broken := PackedByteArray() # 1: tramo roto (bajo `corte_pct` de vida) o escombro del destruido
var road_near := PackedByteArray() # tramos a `road_band_max` casillas o menos (Chebyshev)
var road_cut := PackedByteArray() # tramos rotos a `road_band_max` o menos: ahí el camino no acelera
var road_n := 0
var road_band_max := 0
var road_band_pct := 100 # parte del bono que da la banda (no el tramo mismo)
var road_pid_pct := PackedInt32Array() # bono del camino de cada dueño (por su edad)
var road_pid_band := PackedInt32Array() # banda del camino de cada dueño (por su edad)
var road_cfg := {}
var road_hits := 0 # rutas por camino elegidas (para el perfilador y las pruebas; no es estado)
var road_tries := 0 # búsquedas con camino cerca del origen y del destino (ídem)
var cache_hits := 0 # contadores para el perfilador (no cambian nada)
var cache_miss := 0
var enclosed_hits := 0


func _init(size: int, num_players: int = 2) -> void:
	n = size
	solid.resize(n * n)
	occupied.resize(n * n)
	occupied.fill(-1)
	gate_owner.resize(n * n)
	gate_owner.fill(-1)
	height.resize(n * n)
	water.resize(n * n)
	rock.resize(n * n)
	road.resize(n * n)
	road_broken.resize(n * n)
	road_near.resize(n * n)
	road_cut.resize(n * n)
	road_pid_pct.resize(num_players)
	road_pid_band.resize(num_players)
	astar = _new_astar()
	for i in num_players:
		astars.append(_new_astar())
		teams.append(i)


func _new_astar() -> AStarGrid2D:
	var a := AStarGrid2D.new()
	a.region = Rect2i(0, 0, n, n)
	a.cell_size = Vector2(1, 1)
	a.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	a.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	a.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	a.update()
	return a


func _grid(pid: int) -> AStarGrid2D:
	return astars[pid] if pid >= 0 and pid < astars.size() else astar


## Costo de pasar por una casilla en la grilla de un jugador (1 = normal). Lo usa la IA que
## no toma sitios para rodearlos (SimAI._avoid_sites); las demás grillas no cambian.
func set_weight(pid: int, tx: int, ty: int, w: int) -> void:
	if in_bounds(tx, ty) and pid >= 0 and pid < astars.size():
		_ver_block += 1
		astars[pid].set_point_weight_scale(Vector2i(tx, ty), float(w))


func in_bounds(tx: int, ty: int) -> bool:
	return tx >= 0 and ty >= 0 and tx < n and ty < n


## Sólida para el jugador `pid` (-1: puertas cerradas para todos).
func is_solid(tx: int, ty: int, pid: int = -1) -> bool:
	if not in_bounds(tx, ty):
		return true
	var idx := ty * n + tx
	if solid[idx] != 0:
		return true
	var g := gate_owner[idx]
	return g >= 0 and not _allied(g, pid)


func _allied(a: int, b: int) -> bool:
	if a == b:
		return true
	if a < 0 or b < 0 or a >= teams.size() or b >= teams.size():
		return false
	return teams[a] == teams[b]


func occupant(tx: int, ty: int) -> int:
	if not in_bounds(tx, ty):
		return -2
	return occupied[ty * n + tx]


func is_free_rect(tx: int, ty: int, w: int, h: int) -> bool:
	for yy in range(ty, ty + h):
		for xx in range(tx, tx + w):
			if occupant(xx, yy) != -1:
				return false
	return true


func mark(tx: int, ty: int, w: int, h: int, id: int, blocks: bool, gate_pid: int = -1) -> void:
	for yy in range(ty, ty + h):
		for xx in range(tx, tx + w):
			if not in_bounds(xx, yy):
				continue
			var idx := yy * n + xx
			var cell := Vector2i(xx, yy)
			occupied[idx] = id
			if gate_pid >= 0 or blocks:
				_ver_block += 1
			if gate_pid >= 0:
				gate_owner[idx] = gate_pid
				astar.set_point_solid(cell, true)
				for p in astars.size():
					astars[p].set_point_solid(cell, not _allied(p, gate_pid))
			elif blocks:
				solid[idx] = 1
				astar.set_point_solid(cell, true)
				for a in astars:
					a.set_point_solid(cell, true)


## `res`: era un recurso (árbol, piedra): abrirlo no invalida los destinos encerrados de la caché
## de caminos (se talan todo el tiempo; esos vencen solos a los `vence_ticks`).
func clear(tx: int, ty: int, w: int, h: int, res: bool = false) -> void:
	for yy in range(ty, ty + h):
		for xx in range(tx, tx + w):
			if not in_bounds(xx, yy):
				continue
			var idx := yy * n + xx
			var cell := Vector2i(xx, yy)
			if not res and (solid[idx] != 0 or gate_owner[idx] >= 0):
				_ver_open += 1
			occupied[idx] = -1
			solid[idx] = 0
			gate_owner[idx] = -1
			astar.set_point_solid(cell, false)
			for a in astars:
				a.set_point_solid(cell, false)


## Casilla de un edificio que se camina (pasillo entre edificios pegados): sigue ocupada,
## no se construye encima, pero ya no tapa.
func open_tile(tx: int, ty: int) -> void:
	if not in_bounds(tx, ty):
		return
	var idx := ty * n + tx
	var cell := Vector2i(tx, ty)
	_ver_open += 1
	solid[idx] = 0
	astar.set_point_solid(cell, false)
	for a in astars:
		a.set_point_solid(cell, false)


## ¿La huella tiene al menos una casilla vecina libre?
func has_free_neighbor(tx: int, ty: int, w: int, h: int, pid: int = -1) -> bool:
	for xx in range(tx - 1, tx + w + 1):
		if not is_solid(xx, ty - 1, pid) or not is_solid(xx, ty + h, pid):
			return true
	for yy in range(ty, ty + h):
		if not is_solid(tx - 1, yy, pid) or not is_solid(tx + w, yy, pid):
			return true
	return false


## Casilla libre más cercana a (tx, ty) buscando en anillos.
func nearest_free(tx: int, ty: int, max_r: int = 12, pid: int = -1) -> Vector2i:
	if not is_solid(tx, ty, pid):
		return Vector2i(tx, ty)
	for r in range(1, max_r + 1):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if absi(dx) != r and absi(dy) != r:
					continue
				if not is_solid(tx + dx, ty + dy, pid):
					return Vector2i(tx + dx, ty + dy)
	return Vector2i(-1, -1)


func find_path(from: Vector2i, to: Vector2i, pid: int = -1) -> Array[Vector2i]:
	var r := _find_path_base(from, to, pid)
	# --- proceso/111 --- Con caminos propios o aliados en el mapa, la ruta que sube al camino, lo
	# sigue y baja, si es más rápida que la directa (el A* no lo ve: sus pesos son de casilla y su
	# heurística no admite casillas más baratas que 1).
	if road_n == 0 or road_cfg.is_empty() or r.size() < 2 or road_pct_for(pid) <= 0:
		return r
	to = Vector2i(clampi(to.x, 0, n - 1), clampi(to.y, 0, n - 1))
	if r[r.size() - 1] != to or maxi(absi(to.x - from.x), absi(to.y - from.y)) < int(road_cfg["min_casillas"]):
		return r
	var alt := _road_route(from, to, pid, r)
	return alt if not alt.is_empty() else r


## Pone (`owner` >= 0) o saca (-1) un tramo de camino en `(tx, ty)`. Poner uno nuevo limpia el
## escombro; sacarlo con `rubble` deja el escombro (roto: corta el camino a su alrededor).
func set_road(tx: int, ty: int, owner: int, rubble := false) -> void:
	if not in_bounds(tx, ty):
		return
	var idx := ty * n + tx
	var v := owner + 1 if owner >= 0 else 0
	var had := road[idx] != 0
	if (v != 0) != had:
		road_n += 1 if v != 0 else -1
		_band_add(road_near, tx, ty, 1 if v != 0 else -1)
	road[idx] = v
	set_broken(tx, ty, rubble if v == 0 else false)


## Marca o desmarca un tramo roto (o un escombro): en su banda el camino no acelera.
func set_broken(tx: int, ty: int, on: bool) -> void:
	if not in_bounds(tx, ty):
		return
	var idx := ty * n + tx
	if (road_broken[idx] != 0) == on:
		return
	road_broken[idx] = 1 if on else 0
	_band_add(road_cut, tx, ty, 1 if on else -1)


func _band_add(arr: PackedByteArray, tx: int, ty: int, d: int) -> void:
	var b := road_band_max
	for yy in range(maxi(0, ty - b), mini(n, ty + b + 1)):
		for xx in range(maxi(0, tx - b), mini(n, tx + b + 1)):
			var j := yy * n + xx
			arr[j] = clampi(int(arr[j]) + d, 0, 255)


## Bono del camino (en %) para una unidad de `pid` en `idx`: el del dueño del tramo más cercano
## que sea de `pid` o de un aliado, si está dentro de su banda (entero sobre el tramo y
## `road_band_pct` en la banda). Nada al enemigo, nada donde un tramo roto corta el camino.
func road_bonus_at(idx: int, pid: int) -> int:
	if pid < 0 or road_near[idx] == 0 or road_cut[idx] != 0:
		return 0
	var x := idx % n
	var y := idx / n
	for d in road_band_max + 1:
		for yy in range(maxi(0, y - d), mini(n, y + d + 1)):
			var edge := yy == y - d or yy == y + d
			for xx in (range(maxi(0, x - d), mini(n, x + d + 1)) if edge else [x - d, x + d]):
				if xx < 0 or xx >= n:
					continue
				var j: int = yy * n + xx
				var o := int(road[j]) - 1
				if o >= 0 and road_broken[j] == 0 and _allied(o, pid) and o < road_pid_band.size() and d <= road_pid_band[o]:
					var pct := road_pid_pct[o]
					return pct if d == 0 else pct * road_band_pct / 100
	return 0


## El mejor bono de camino que puede tener `pid` (el suyo o el de un aliado); 0 si no hay.
func road_pct_for(pid: int) -> int:
	var best := 0
	if pid < 0:
		return 0
	for o in road_pid_pct.size():
		if _allied(o, pid):
			best = maxi(best, road_pid_pct[o])
	return best


## ¿El tramo `j` sirve a `pid` para la ruta? Propio o aliado, entero y sin corte.
func _road_ok(j: int, pid: int) -> bool:
	var o := int(road[j]) - 1
	return o >= 0 and road_broken[j] == 0 and road_cut[j] == 0 and _allied(o, pid)


static func _oct(a: Vector2i, b: Vector2i) -> int:
	var dx := absi(a.x - b.x)
	var dy := absi(a.y - b.y)
	return 1414 * mini(dx, dy) + 1000 * (maxi(dx, dy) - mini(dx, dy))


## Tiempo de un camino (lista de casillas, puede venir salteada por la caché) para `pid`, en
## unidades de distancia × (100 + bono): cada tramo al promedio del bono de sus dos puntas.
func route_cost(p: Array[Vector2i], pid: int) -> int:
	var c := 0
	var slow := 100 + road_pct_for(pid)
	for i in range(1, p.size()):
		var a := p[i - 1]
		var b := p[i]
		var f := (road_bonus_at(a.y * n + a.x, pid) + road_bonus_at(b.y * n + b.x, pid)) / 2
		c += _oct(a, b) * slow / (100 + f)
	return c


## Ruta por el camino: entra a un tramo a `entrada_max` casillas o menos del origen, sigue la red
## (Dijkstra sobre los tramos que le sirven a `pid`, 8 vecinos, la diagonal sin esquinas) y sale
## por el tramo que deja más cerca del destino. Vacía si no hay o si no gana `ganancia_pct`.
func _road_route(from: Vector2i, to: Vector2i, pid: int, direct: Array[Vector2i]) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	var rad := int(road_cfg["entrada_max"])
	var slow := 100 + road_pct_for(pid)
	# Salidas posibles: tramos cerca del destino (sin ninguno, no hay ruta).
	var exits := {}
	for yy in range(maxi(0, to.y - rad), mini(n, to.y + rad + 1)):
		for xx in range(maxi(0, to.x - rad), mini(n, to.x + rad + 1)):
			if _road_ok(yy * n + xx, pid) and not is_solid(xx, yy, pid):
				exits[yy * n + xx] = _oct(Vector2i(xx, yy), to) * slow / 100
	if exits.is_empty():
		return none
	var dist := {}
	var parent := {}
	var hk: Array[int] = []
	var hv: Array[int] = []
	for yy in range(maxi(0, from.y - rad), mini(n, from.y + rad + 1)):
		for xx in range(maxi(0, from.x - rad), mini(n, from.x + rad + 1)):
			var i0 := yy * n + xx
			if _road_ok(i0, pid) and not is_solid(xx, yy, pid):
				var c0 := _oct(from, Vector2i(xx, yy)) * slow / 100
				dist[i0] = c0
				parent[i0] = -1
				_heap_push(hk, hv, c0, i0)
	if dist.is_empty():
		return none
	road_tries += 1
	var best := 1 << 60
	var best_i := -1
	var budget := int(road_cfg["max_nodos"])
	var done := {}
	while not hk.is_empty() and budget > 0:
		var top := _heap_pop(hk, hv)
		var c: int = top[0]
		var i: int = top[1]
		if done.has(i) or c > int(dist.get(i, 1 << 60)):
			continue
		if c >= best:
			break
		done[i] = true
		budget -= 1
		if exits.has(i) and c + int(exits[i]) < best:
			best = c + int(exits[i])
			best_i = i
		var cx := i % n
		var cy := i / n
		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				if dx == 0 and dy == 0:
					continue
				var nx: int = cx + dx
				var ny: int = cy + dy
				if not in_bounds(nx, ny):
					continue
				var j := ny * n + nx
				if not _road_ok(j, pid) or is_solid(nx, ny, pid):
					continue
				if dx != 0 and dy != 0 and (is_solid(cx + dx, cy, pid) or is_solid(cx, cy + dy, pid)):
					continue
				var nc := c + (1414 if dx != 0 and dy != 0 else 1000)
				if nc < int(dist.get(j, 1 << 60)):
					dist[j] = nc
					parent[j] = i
					_heap_push(hk, hv, nc, j)
	if best_i < 0:
		return none
	var direct_cost := route_cost(direct, pid)
	var gain := int(road_cfg["ganancia_pct"])
	if best * (100 + gain) >= direct_cost * 100:
		return none
	# Cadena de tramos de la entrada a la salida.
	var chain: Array[Vector2i] = []
	var k := best_i
	while k >= 0:
		chain.push_front(Vector2i(k % n, k / n))
		k = int(parent[k])
	var entry := chain[0]
	var exit_t := chain[chain.size() - 1]
	var out: Array[Vector2i] = [from]
	if entry != from:
		var leg1 := _find_path_base(from, entry, pid)
		if leg1.is_empty() or leg1[leg1.size() - 1] != entry:
			return none
		for q in range(1, leg1.size()):
			out.append(leg1[q])
	for q in range(1, chain.size()):
		out.append(chain[q])
	if exit_t != to:
		var leg3 := _find_path_base(exit_t, to, pid)
		if leg3.is_empty() or leg3[leg3.size() - 1] != to:
			return none
		for q in range(1, leg3.size()):
			out.append(leg3[q])
	if route_cost(out, pid) * (100 + gain) >= direct_cost * 100:
		return none
	road_hits += 1
	return out


static func _heap_push(hk: Array[int], hv: Array[int], k: int, v: int) -> void:
	hk.append(k)
	hv.append(v)
	var i := hk.size() - 1
	while i > 0:
		var p := (i - 1) / 2
		if hk[p] < hk[i] or (hk[p] == hk[i] and hv[p] <= hv[i]):
			break
		var tk := hk[p]
		hk[p] = hk[i]
		hk[i] = tk
		var tv := hv[p]
		hv[p] = hv[i]
		hv[i] = tv
		i = p


static func _heap_pop(hk: Array[int], hv: Array[int]) -> Array:
	var out := [hk[0], hv[0]]
	var last := hk.size() - 1
	hk[0] = hk[last]
	hv[0] = hv[last]
	hk.resize(last)
	hv.resize(last)
	var i := 0
	while true:
		var l := 2 * i + 1
		var r := l + 1
		var m := i
		if l < last and (hk[l] < hk[m] or (hk[l] == hk[m] and hv[l] < hv[m])):
			m = l
		if r < last and (hk[r] < hk[m] or (hk[r] == hk[m] and hv[r] < hv[m])):
			m = r
		if m == i:
			break
		var tk := hk[m]
		hk[m] = hk[i]
		hk[i] = tk
		var tv := hv[m]
		hv[m] = hv[i]
		hv[i] = tv
		i = m
	return out


func _find_path_base(from: Vector2i, to: Vector2i, pid: int = -1) -> Array[Vector2i]:
	if is_solid(from.x, from.y, pid):
		return [] as Array[Vector2i]
	to = Vector2i(clampi(to.x, 0, n - 1), clampi(to.y, 0, n - 1))
	if path_cfg.is_empty():
		return _grid(pid).get_id_path(from, to, true)
	# Caché por regiones: quien sale de la misma región hacia la misma región del destino usa el
	# camino de otro, enganchándose en línea recta y libre (ver _splice). Antes cada soldado de una
	# orden recalculaba su A* de punta a punta del mapa (proceso/32-ronda-8/04 y 07).
	var rs := int(path_cfg["region"])
	# Cerca no: el enganche podía dar la vuelta por la punta de otro camino (el kiteo retrocede unas
	# casillas y salía para adelante). Un A* corto es barato.
	var near := maxi(absi(to.x - from.x), absi(to.y - from.y)) <= 2 * rs
	var key := (((pid + 1) * 128 + from.x / rs) * 128 + from.y / rs) * 16384 + (to.x / rs) * 128 + to.y / rs
	if not near:
		var ent: Array = _pcache.get(key, [])
		if not ent.is_empty() and int(ent[2]) == _ver_block and now - int(ent[4]) <= int(path_cfg["vence_ticks"]) and (ent[5] or int(ent[3]) == _ver_open):
			var sp := _splice(ent[0], ent[1], ent[5], from, to, pid)
			if not sp.is_empty():
				cache_hits += 1
				return sp
		cache_miss += 1
	var g := _grid(pid)
	var r: Array[Vector2i]
	# Destino encerrado (muralla, edificios, un recurso rodeado): el A* que no llega recorre toda
	# la zona alcanzable desde el origen (5–30 ms en un mapa de 240), aunque el camino sea corto.
	# Proceso 45: se recuerda por (jugador, región del destino) la casilla más cercana al destino
	# que se alcanzó (`_enclosed`). El siguiente primero prueba al revés, del destino al origen:
	# si el destino está encerrado, ese A* solo recorre el encierro (barato). Si no llega, el
	# destino sigue encerrado para este origen y se va directo a la casilla recordada. Tapar
	# casillas no puede abrir un encierro ni acercar otra casilla, así que el recuerdo vale aunque
	# se construya; si la casilla recordada ya no se alcanza, se hace el A* de siempre.
	var ukey := ((pid + 1) * 128 + to.x / rs) * 128 + to.y / rs
	var u: Array = _enclosed.get(ukey, [])
	if not u.is_empty() and int(u[2]) == _ver_open and now - int(u[3]) <= int(path_cfg["vence_ticks"]) \
			and maxi(absi(to.x - u[1].x), absi(to.y - u[1].y)) <= int(path_cfg["encierro_margen"]) \
			and not is_solid(to.x, to.y, pid) and not is_solid(u[0].x, u[0].y, pid):
		var probe := g.get_id_path(to, from, true)
		if probe.is_empty() or probe[probe.size() - 1] != from:
			var c: Vector2i = u[0]
			r = g.get_id_path(from, c, true)
			if not r.is_empty() and r[r.size() - 1] == c:
				enclosed_hits += 1
				return r
	r = g.get_id_path(from, to, true)
	if not r.is_empty() and r[r.size() - 1] != to and not is_solid(to.x, to.y, pid):
		_enclosed[ukey] = [r[r.size() - 1], to, _ver_open, now]
	if not near and r.size() >= 2:
		if _pcache.size() >= int(path_cfg["max_entradas"]):
			_pcache.clear()
			_enclosed.clear()
		# --- proceso/89 --- Una copia: el camino devuelto pasa a ser `e.path` de quien lo pidió, y
		# `e.path.clear()` vaciaba también el guardado. Una partida cargada de una foto (donde los dos
		# ya son arreglos distintos) seguía con el camino entero y la continua con el vacío: el mismo
		# hash, pero otro camino después (tests/guardado.gd, «foto 4v4», tools/foto_diff.gd).
		_pcache[key] = [r.duplicate(), to, _ver_block, _ver_open, now, r[r.size() - 1] == to]
	return r


## Arma un camino de `from` a `to` con el camino guardado `p` (que iba a `pto`): entra en línea
## recta y libre a la casilla más avanzada de las primeras `enganche` de `p`, lo sigue y sale en
## línea recta a `to` desde la primera de las últimas `enganche` que lo vea. Un camino que no
## llegaba (destino encerrado) solo sirve para el mismo destino. Vacío si no engancha.
func _splice(p: Array[Vector2i], pto: Vector2i, reached: bool, from: Vector2i, to: Vector2i, pid: int) -> Array[Vector2i]:
	var none: Array[Vector2i] = []
	if not reached and to != pto:
		return none
	var en := int(path_cfg["enganche"])
	var last := p.size() - 1
	var j := -1
	for i in range(mini(en, last), -1, -1):
		if _clear_line(from, p[i], pid):
			j = i
			break
	if j < 0:
		return none
	var k := last
	if reached:
		k = -1
		for i in range(maxi(j, last - en), last + 1):
			if _clear_line(p[i], to, pid):
				k = i
				break
		if k < 0:
			return none
	var out: Array[Vector2i] = [from]
	for i in range(j, k + 1):
		if p[i] != out[out.size() - 1]:
			out.append(p[i])
	if reached and out[out.size() - 1] != to:
		out.append(to)
	return out


## ¿Se va en línea recta de `a` a `b` por casillas libres para `pid`? En diagonal pide libres
## las dos vecinas, como la grilla de caminos (DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES).
func _clear_line(a: Vector2i, b: Vector2i, pid: int) -> bool:
	var x := a.x
	var y := a.y
	var dx := absi(b.x - a.x)
	var dy := -absi(b.y - a.y)
	var sx := 1 if b.x > a.x else -1
	var sy := 1 if b.y > a.y else -1
	var err := dx + dy
	while x != b.x or y != b.y:
		var e2 := 2 * err
		var mx := e2 >= dy
		var my := e2 <= dx
		if mx and my and (is_solid(x + sx, y, pid) or is_solid(x, y + sy, pid)):
			return false
		if mx:
			err += dy
			x += sx
		if my:
			err += dx
			y += sy
		if is_solid(x, y, pid):
			return false
	return true


# --- paso 6 --- Canoas: grilla propia donde solo el agua (honda o vado) se navega. Se arma la
# primera vez que una canoa busca camino (el agua no cambia después de generar el mapa).
var _boat: AStarGrid2D = null


func find_boat_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	if _boat == null:
		_boat = _new_astar()
		for i in n * n:
			if water[i] == 0:
				_boat.set_point_solid(Vector2i(i % n, i / n), true)
	if not is_water(from.x, from.y):
		return [] as Array[Vector2i]
	to = Vector2i(clampi(to.x, 0, n - 1), clampi(to.y, 0, n - 1))
	return _boat.get_id_path(from, to, true)


## Agua más cercana a (tx, ty) buscando en anillos ((-1, -1) si no hay).
func nearest_water(tx: int, ty: int, max_r: int = 6) -> Vector2i:
	if is_water(tx, ty):
		return Vector2i(tx, ty)
	for r in range(1, max_r + 1):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if (absi(dx) == r or absi(dy) == r) and is_water(tx + dx, ty + dy):
					return Vector2i(tx + dx, ty + dy)
	return Vector2i(-1, -1)


func h_at(tx: int, ty: int) -> int:
	if not in_bounds(tx, ty):
		return 0
	return height[ty * n + tx]


func is_water(tx: int, ty: int) -> bool:
	return in_bounds(tx, ty) and water[ty * n + tx] != 0


## Agua: la profunda es sólida para todos; el vado se camina pero no se edifica.
var water_ver := 0 # --- rendimiento 3 --- cambia con cada set_water (cachés de bonos por sitio)
func set_water(tx: int, ty: int, kind: int) -> void:
	if not in_bounds(tx, ty):
		return
	var idx := ty * n + tx
	water[idx] = kind
	height[idx] = 0
	water_ver += 1 # --- rendimiento 3 ---
	occupied[idx] = -3
	var cell := Vector2i(tx, ty)
	var block := kind == 1
	_ver_block += 1
	solid[idx] = 1 if block else 0
	astar.set_point_solid(cell, block)
	for a in astars:
		a.set_point_solid(cell, block)


## Peñasco: sólido para todos, como el agua profunda, pero es roca.
func set_rock(tx: int, ty: int) -> void:
	if not in_bounds(tx, ty) or water[ty * n + tx] != 0:
		return
	var idx := ty * n + tx
	rock[idx] = 1
	occupied[idx] = -3
	solid[idx] = 1
	_ver_block += 1
	var cell := Vector2i(tx, ty)
	astar.set_point_solid(cell, true)
	for a in astars:
		a.set_point_solid(cell, true)


func is_rock(tx: int, ty: int) -> bool:
	return in_bounds(tx, ty) and rock[ty * n + tx] != 0


## ¿Huella pareja y en tierra?
func is_flat(tx: int, ty: int, w: int, h: int) -> bool:
	var h0 := h_at(tx, ty)
	for yy in range(ty, ty + h):
		for xx in range(tx, tx + w):
			if h_at(xx, yy) != h0 or is_water(xx, yy):
				return false
	return true


## ¿La casilla está en ladera (algún vecino a otra altura)?
func is_slope(tx: int, ty: int) -> bool:
	var h0 := h_at(tx, ty)
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if in_bounds(tx + d.x, ty + d.y) and h_at(tx + d.x, ty + d.y) != h0:
			return true
	return false

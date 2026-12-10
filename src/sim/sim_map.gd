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

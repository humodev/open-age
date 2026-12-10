class_name SimMuro
extends RefCounted
## Murallas, asedio de campo y antorcha (proceso/97). Determinista: enteros, orden de id.
##
## - **Adarve** (B1, C-130 a): gente parada sobre los tramos de piedra (`adarve` en el edificio:
##   cuántos entran). Sube con clic derecho en el tramo; camina de tramo en tramo por la cadena
##   del muro (búsqueda en anchura sobre las casillas de los tramos propios, sin un segundo mapa de
##   caminos); tira con más alcance y recibe menos; no la alcanza el cuerpo a cuerpo de abajo.
## - **Tiro desde la cerca** (pueblos con `tiro_cerca`): la distancia detrás de su empalizada.
## - **Ingenieros de asedio** (B2, C-131 a): la infantería arma el ariete (o el mantelete) en el campo.
## - **Mantelete**: cubre de las flechas a los propios que van detrás.
## - **Antorcha** (C-135): el cuerpo a cuerpo quema los edificios con un daño parejo por edad.
## Números en `data/reglas.json` (adarve, tiro_cerca, ingenieros, mantelete, antorcha).

const P := 1000
const O := SimEntity.Order
const N8: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1)]
const LUGARES: Array[Vector2i] = [Vector2i(-180, -180), Vector2i(180, 180), Vector2i(180, -180), Vector2i(-180, 180)]

var sim: Sim
var _mant_tick := -1 # mantelete: tick de la lista (se arma una vez por tick, si hace falta)
var _mant: Array[SimEntity] = []


func _init(s: Sim) -> void:
	sim = s


func _cfg() -> Dictionary:
	return sim.data.reglas.get("adarve", {})


# ---------------------------------------------------------------- Adarve

## ¿Es un tramo con adarve, propio de `pid` (o de cualquiera con -1) y terminado?
func es_tramo(b: SimEntity, pid: int = -1) -> bool:
	return b != null and b.alive and b.is_building() and b.built and b.def.has("adarve") and (pid < 0 or b.owner == pid)


func cupo(b: SimEntity) -> int:
	return int(b.def.get("adarve", 0))


## ¿Puede subir? Tropa de a pie (sin montados, elefantes ni asedio), afuera de todo.
func puede_subir(e: SimEntity) -> bool:
	return e.is_unit() and e.is_military() and e.fn != "asedio" and e.inside < 0 \
		and not e.def.get("montado", false) and not e.def.get("elefante", false) and int(e.def.get("pob", 1)) > 0


func cuerpo(e: SimEntity) -> bool:
	return int(e.def.get("alcance", 0)) <= int(sim.data.reglas.get("alcance_distancia", 1500))


## Alcance arriba del muro: la distancia suma; el cuerpo a cuerpo llega al pie del tramo.
func alcance(e: SimEntity) -> int:
	var c := _cfg()
	if cuerpo(e):
		return int(c.get("cuerpo_alcance", 1400))
	return int(e.def.get("alcance", 0)) + (sim.mod(e.owner, "alcance_u:" + e.type) if e.owner >= 0 else 0) + int(c.get("alcance_extra", 0))


func _tramo_de(tx: int, ty: int, pid: int) -> SimEntity:
	if not sim.map.in_bounds(tx, ty):
		return null
	var o: SimEntity = sim.by_id.get(sim.map.occupant(tx, ty))
	return o if es_tramo(o, pid) else null


## Casillas de la cadena desde el tramo `a` hasta el tramo `b` (sin contar `a`), en anchura y en
## orden fijo de vecinos. Vacío si no están unidos.
func camino(a: SimEntity, b: SimEntity) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if a == b:
		return out
	var start := Vector2i(a.tx, a.ty)
	var goal := Vector2i(b.tx, b.ty)
	var prev := {start: start}
	var q: Array[Vector2i] = [start]
	var i := 0
	var tope := int(_cfg().get("busca_tramo", 400))
	while i < q.size() and i < tope:
		var c: Vector2i = q[i]
		i += 1
		if c == goal:
			break
		for d in N8:
			var n := c + d
			if prev.has(n) or _tramo_de(n.x, n.y, a.owner) == null:
				continue
			prev[n] = c
			q.append(n)
	if not prev.has(goal):
		return out
	var c2 := goal
	while c2 != start:
		out.push_front(c2)
		c2 = prev[c2]
	return out


## El tramo con lugar más cercano por la cadena desde `b` (b mismo si tiene).
func tramo_con_lugar(b: SimEntity, quien: int = -1) -> SimEntity:
	if b.adarve.size() < cupo(b) or b.adarve.has(quien):
		return b
	var start := Vector2i(b.tx, b.ty)
	var seen := {start: true}
	var q: Array[Vector2i] = [start]
	var i := 0
	var tope := int(_cfg().get("busca_tramo", 400))
	while i < q.size() and i < tope:
		var c: Vector2i = q[i]
		i += 1
		for d in N8:
			var n := c + d
			if seen.has(n):
				continue
			seen[n] = true
			var o := _tramo_de(n.x, n.y, b.owner)
			if o == null:
				continue
			if o.adarve.size() < cupo(o):
				return o
			q.append(n)
	return null


func _lugar(e: SimEntity, b: SimEntity) -> void:
	var k := maxi(0, b.adarve.find(e.id))
	var off: Vector2i = LUGARES[k % LUGARES.size()]
	e.x = b.tx * P + P / 2 + off.x
	e.y = b.ty * P + P / 2 + off.y


## Sube al tramo `b` (que ya tiene lugar).
func subir(e: SimEntity, b: SimEntity) -> void:
	if e.muro >= 0:
		_salir_de(e)
	b.adarve.append(e.id)
	e.muro = b.id
	e.group = -1
	e.path.clear()
	e.path_i = 0
	e.order = O.HOLD
	e.target = -1
	e.anchored = true
	_lugar(e, b)
	sim.events.append({"t": "adarve", "id": e.id, "building": b.id})


func _salir_de(e: SimEntity) -> void:
	var b: SimEntity = sim.by_id.get(e.muro)
	if b != null:
		b.adarve.erase(e.id)
		for id in b.adarve:
			var o: SimEntity = sim.by_id.get(id)
			if o != null and o.path.is_empty():
				_lugar(o, b)
	e.muro = -1


## Orden de subir (GARRISON con un tramo de blanco): camina hasta el pie y sube.
func do_subir(e: SimEntity, b: SimEntity) -> void:
	if not es_tramo(b, e.owner) or not puede_subir(e):
		sim._set_idle(e)
		return
	var dest := tramo_con_lugar(b, e.id)
	if dest == null:
		sim._set_idle(e)
		return
	if dest != b:
		e.target = dest.id
		e.path_target = -1
		b = dest
	if not sim._approach(e, b, e.radius + int(_cfg().get("subir_alcance", 600))):
		if e.stuck > 25:
			sim._set_idle(e)
		return
	subir(e, b)


## Baja al suelo: a la casilla libre junto al tramo más cerca de (hx, hy).
func bajar(e: SimEntity, hx: int, hy: int) -> void:
	var b: SimEntity = sim.by_id.get(e.muro)
	var tx := e.x / P
	var ty := e.y / P
	if b != null:
		tx = b.tx
		ty = b.ty
	_salir_de(e)
	var best := Vector2i(-1, -1)
	var best_d := 1 << 60
	for d in N8:
		var n := Vector2i(tx, ty) + d
		if not sim.map.in_bounds(n.x, n.y) or sim.map.is_solid(n.x, n.y, e.owner):
			continue
		var dd := Sim.dist(n.x * P + P / 2, n.y * P + P / 2, hx, hy)
		if dd < best_d:
			best_d = dd
			best = n
	if best.x < 0:
		best = sim.map.nearest_free(tx, ty, 6, e.owner)
	if best.x >= 0:
		e.x = best.x * P + P / 2
		e.y = best.y * P + P / 2
	e.path.clear()
	e.path_i = 0
	e.anchored = false
	sim._set_idle(e)
	sim.events.append({"t": "adarve_baja", "id": e.id})


## El tramo cayó (o se reemplazó): la gente baja con daño.
func caer(b: SimEntity) -> void:
	if b.adarve.is_empty():
		return
	var pct := int(_cfg().get("cae_pct", 0))
	for id in b.adarve.duplicate():
		var e: SimEntity = sim.by_id.get(id)
		if e == null or not e.alive:
			continue
		e.muro = b.id
		bajar(e, b.x, b.y)
		e.hp -= e.hp_max * pct / 100
		if e.hp <= 0:
			sim._kill(e)
	b.adarve.clear()


func murio(e: SimEntity) -> void:
	if e.muro >= 0:
		_salir_de(e)


## Por tick, en lugar de la máquina de estados: camina por la cadena o pelea desde arriba.
func paso(e: SimEntity) -> void:
	var b: SimEntity = sim.by_id.get(e.muro)
	if b == null or not b.alive:
		e.muro = -1
		sim._set_idle(e)
		return
	if not e.path.is_empty():
		var nxt: Vector2i = e.path[0]
		var px := nxt.x * P + P / 2
		var py := nxt.y * P + P / 2
		var spd := maxi(1, sim.paso_vel(e))
		var d := Sim.dist(e.x, e.y, px, py)
		if d <= spd:
			e.x = px
			e.y = py
			e.path.remove_at(0)
			var o := _tramo_de(nxt.x, nxt.y, e.owner)
			if o == null: # la cadena se cortó: baja ahí
				bajar(e, e.x, e.y)
				return
			if o != b:
				b.adarve.erase(e.id)
				o.adarve.append(e.id)
				e.muro = o.id
				b = o
			if e.path.is_empty():
				var fin := tramo_con_lugar(b, e.id)
				if fin != null and fin != b:
					e.path = camino(b, fin)
				else:
					_lugar(e, b)
					e.order = O.HOLD
		else:
			e.x += (px - e.x) * spd / d
			e.y += (py - e.y) * spd / d
		e.mv_x = px - e.x
		e.mv_y = py - e.y
		e.mv_tick = sim.tick
		return
	e.anchored = true
	var reach := alcance(e)
	var t: SimEntity = sim.by_id.get(e.target)
	if t != null and (not t.alive or not sim.hostile(e.owner, t) or _dist(e, b, t) > reach or (cuerpo(e) and not t.is_unit())):
		t = null
		e.target = -1
	if t == null and (sim.tick + e.id) % 4 == 0:
		t = sim.find_enemy(e, reach, cuerpo(e))
		if t != null and _dist(e, b, t) <= reach:
			e.target = t.id
		else:
			t = null
	if e.order != O.HOLD and e.order != O.ATTACK:
		e.order = O.HOLD
	if t != null and e.cooldown <= 0:
		sim._hit(e, t)
		e.cooldown = int(e.def["cadencia_ms"])
		e.last_combat = sim.tick


## Distancia desde arriba: el cuerpo a cuerpo mide desde el centro del tramo.
func _dist(e: SimEntity, b: SimEntity, t: SimEntity) -> int:
	if cuerpo(e):
		return Sim.dist(b.x, b.y, t.x, t.y) - t.radius
	return sim.dist_to(e, t)


## Órdenes del jugador a quien está arriba. Devuelve los ids que siguen con la orden de siempre
## (bajaron al suelo). Mover o «blanco» a un tramo unido: camina por el muro; blanco enemigo: lo
## toma desde arriba; otra cosa: baja del lado del destino.
func preparar(pid: int, c: Dictionary) -> Array:
	var ids: Array = c.get("ids", [])
	var kind := String(c["t"])
	var rest := []
	var dest_b: SimEntity = null
	var hx := 0
	var hy := 0
	var tgt: SimEntity = null
	if kind == "move" or kind == "patrullar" or kind == "suelo":
		hx = int(c.get("x", 0))
		hy = int(c.get("y", 0))
		dest_b = _tramo_de(hx / P, hy / P, pid)
	elif kind == "target" or kind == "garrison" or kind == "escoltar":
		tgt = sim.by_id.get(int(c.get("target", c.get("building", -1))))
		if tgt != null:
			hx = tgt.x
			hy = tgt.y
			if es_tramo(tgt, pid):
				dest_b = tgt
	for id in ids:
		var e: SimEntity = sim.by_id.get(id)
		if e == null or not e.alive or e.owner != pid or e.muro < 0:
			rest.append(id)
			continue
		var b: SimEntity = sim.by_id.get(e.muro)
		if dest_b != null and b != null:
			var fin := tramo_con_lugar(dest_b, e.id)
			if fin == b:
				e.path.clear()
				_lugar(e, b)
				continue
			if fin != null:
				var cam := camino(b, fin)
				if not cam.is_empty():
					e.path = cam
					e.order = O.MOVE
					e.target = -1
					continue
		if kind == "target" and tgt != null and sim.hostile(pid, tgt):
			e.path.clear()
			e.order = O.ATTACK
			e.target = tgt.id
			continue
		bajar(e, hx, hy)
		rest.append(id)
	return rest


## Daño que recibe quien está arriba (o detrás de la cerca o del mantelete), en %.
func recibe_pct(a: SimEntity, t: SimEntity) -> int:
	if not t.is_unit() or not a.is_unit() and not a.is_building():
		return 100
	var ranged := sim.is_ranged(a)
	if t.muro >= 0:
		if a.fn == "asedio":
			return int(_cfg().get("recibe_asedio_pct", 100))
		if ranged:
			return int(_cfg().get("recibe_distancia_pct", 100))
		return 100
	if not ranged or a.fn == "asedio":
		return 100
	var pct := 100
	if t.owner >= 0 and sim.dp(t.owner).civ.get("tiro_cerca", false) and sim.is_ranged(t) and _tras_cerca(a, t):
		pct = int(sim.data.reglas.get("tiro_cerca", {}).get("recibe_distancia_pct", 100))
	if not t.def.get("mantelete", false) and _tras_mantelete(a, t):
		pct = pct * int(sim.data.reglas.get("mantelete", {}).get("recibe_pct", 100)) / 100
	return pct


## ¿Hay una empalizada o puerta propia junto a `t`, del lado de `a`?
func _tras_cerca(a: SimEntity, t: SimEntity) -> bool:
	var r := int(sim.data.reglas.get("tiro_cerca", {}).get("radio", 1))
	var tx := t.x / P
	var ty := t.y / P
	for yy in range(ty - r, ty + r + 1):
		for xx in range(tx - r, tx + r + 1):
			if not sim.map.in_bounds(xx, yy):
				continue
			var o: SimEntity = sim.by_id.get(sim.map.occupant(xx, yy))
			if o == null or o.owner != t.owner or not o.is_building() or not o.built:
				continue
			if not (o.def.get("linea", false) or o.def.get("puerta", false)) or o.def.has("adarve"):
				continue
			var fx := xx * P + P / 2 - t.x
			var fy := yy * P + P / 2 - t.y
			if fx * (a.x - t.x) + fy * (a.y - t.y) > 0:
				return true
	return false


## ¿Hay un mantelete propio cerca de `t`, del lado de `a`?
func _tras_mantelete(a: SimEntity, t: SimEntity) -> bool:
	if _mant_tick != sim.tick:
		_mant_tick = sim.tick
		_mant.clear()
		for u in sim.military():
			if u.alive and u.def.get("mantelete", false):
				_mant.append(u)
	if _mant.is_empty():
		return false
	var r := int(sim.data.reglas.get("mantelete", {}).get("radio", 0))
	for m in _mant:
		if not m.alive or m.owner != t.owner or absi(m.x - t.x) > r or absi(m.y - t.y) > r:
			continue
		if Sim.dist(m.x, m.y, t.x, t.y) > r:
			continue
		if (m.x - t.x) * (a.x - t.x) + (m.y - t.y) * (a.y - t.y) > 0:
			return true
	return false


# ---------------------------------------------------------------- Ingenieros de asedio

## La obra de campo del pueblo de `pid`, tenga o no la mejora ("" si no tiene ninguna).
func obra_de_civ(pid: int) -> String:
	var ing: Dictionary = sim.data.reglas.get("ingenieros", {})
	var t := String(sim.dp(pid).civ.get("obra_campo", ing.get("obra", "")))
	return t if t != "" and sim.dp(pid).edificios.has(t) else ""


## La obra de campo de `pid` ("" si no tiene la mejora).
func obra_de(pid: int) -> String:
	var t := obra_de_civ(pid)
	if t == "":
		return ""
	var tec := String(sim.dp(pid).edificios[t].get("requiere_tec", ""))
	if tec != "" and not (sim.players[pid]["techs"] as Dictionary).has(tec):
		return ""
	return t


## ¿Arma en el campo? Infantería de a pie de cuerpo a cuerpo.
func ingeniero(e: SimEntity) -> bool:
	var ing: Dictionary = sim.data.reglas.get("ingenieros", {})
	return e.is_unit() and (ing.get("funciones", []) as Array).has(e.fn) and cuerpo(e) \
		and not e.def.get("montado", false) and not e.def.get("elefante", false) and e.muro < 0


## Orden «armar»: pone la obra y la levantan los ingenieros elegidos.
func armar(pid: int, units: Array[SimEntity], tx: int, ty: int) -> void:
	var type := obra_de(pid)
	var eng: Array[SimEntity] = []
	for e in units:
		if ingeniero(e):
			eng.append(e)
	if type == "" or eng.is_empty():
		return
	var cost := sim.build_cost(pid, type)
	if not sim.can_afford(pid, cost):
		sim._notify(pid, "Recursos insuficientes")
		return
	if not sim.can_place(type, tx, ty, pid):
		sim._notify(pid, "No se puede armar ahí")
		return
	sim._pay(pid, cost)
	var b := sim.spawn_building(type, pid, tx, ty, false)
	b.build_time = sim.dp(pid).build_time_of(type, sim.players[pid]["age"])
	sim.events.append({"t": "placed", "id": b.id, "player": pid})
	for e in eng:
		e.group = -1
		sim._order_build(e, b)


## La obra terminada se vuelve la unidad.
func completa(b: SimEntity) -> void:
	sim.map.clear(b.tx, b.ty, b.w, b.h)
	sim.remove_quietly(b)
	var u := sim.spawn_unit(String(b.def["se_arma"]), b.owner, b.x, b.y)
	sim.events.append({"t": "armado", "id": u.id, "player": b.owner, "obra": b.id})


# ---------------------------------------------------------------- Antorcha

## Daño de la antorcha de `a` contra el edificio `t` (o del aldeano contra el asedio), o -1 si
## pega como siempre.
func antorcha(a: SimEntity, t: SimEntity) -> int:
	var cfg: Dictionary = sim.data.reglas.get("antorcha", {})
	if cfg.is_empty() or not a.is_unit() or a.owner < 0 or a.def.has("bono_material"):
		return -1
	if t.is_unit(): # el aldeano quema el asedio (el ariete, el mantelete), como en el AoE4
		return int(cfg.get("aldeano_asedio", -1)) if a.fn == "civil" and t.fn == "asedio" else -1
	if not t.is_building():
		return -1
	if (cfg.get("no_arde", []) as Array).has(t.type) or t.def.get("indestructible", false):
		return -1
	var base := 0
	if a.fn == "civil":
		base = int(cfg.get("aldeano", 0))
	elif (cfg.get("funciones", []) as Array).has(a.fn) and cuerpo(a):
		var edades: Array = cfg.get("por_edad", [])
		base = int(edades[clampi(int(sim.players[a.owner]["age"]) - 1, 0, edades.size() - 1)])
	else:
		return -1
	var mat := Sim.material_of(t.def)
	return maxi(1, base * int((cfg.get("material_pct", {}) as Dictionary).get(mat, 100)) / 100)

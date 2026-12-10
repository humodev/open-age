class_name SimCarga
extends RefCounted
## Carga de caballería (A4, C-128 a) y aceleración (A5, C-129 b), proceso/97. Enteros, sin azar.
##
## - **Aceleración**: cada unidad lleva su velocidad actual (`SimEntity.vel`, milésimas por tick).
##   En cada paso propio sube hacia la velocidad pedida `acel_pct` % de ella por tick; si el paso
##   gira más que `giro_coseno` (coseno × 1000) respecto del anterior, la velocidad cae a `giro_pct` %;
##   si no caminó en el tick anterior, arranca de cero (los de a pie arrancan casi de una). Al
##   acercarse al final del paso (la distancia que queda), frena con `frena_pct` (A5: el frenado).
##   Clases en `reglas.aceleracion`: pie, montado, elefante.
## - **Carga**: quien tiene `carga_monta` en sus datos suma la distancia que recorre en línea casi recta
##   hacia su blanco (`reglas.carga.recta_coseno`); si llega con `min_dist` o más y lleva
##   `recarga_ms` sin pelear, el primer golpe suma `extra` (y frena al blanco `frena_ms`). El
##   lancero (función `linea`, a pie) plantado la anula y devuelve un golpe. El elefante de guerra
##   (`pisoton`) no suma al golpe: reparte `pct` % de su golpe a los enemigos a `radio` de él.

const O := SimEntity.Order

var sim: Sim
var acel_on := false # reglas.aceleracion presente (se lee una vez: corre en cada paso)
var carga_on := false
var _acc := {} # clase -> [acel_pct, giro_coseno, giro_pct, frena_dist, frena_pct, pierde_pct]
var _recta := 900
var _libre := 2000


func _init(s: Sim) -> void:
	sim = s
	var acc: Dictionary = s.data.reglas.get("aceleracion", {})
	acel_on = not acc.is_empty()
	for k in ["pie", "montado", "elefante"]:
		var c: Dictionary = acc.get(k, {})
		_acc[k] = [int(c.get("acel_pct", 100)), int(c.get("giro_coseno", -1000)), int(c.get("giro_pct", 100)), int(c.get("frena_dist", 0)), int(c.get("frena_pct", 100)), int(c.get("pierde_pct", 100))]
	carga_on = s.data.reglas.has("carga")
	_recta = int(s.data.reglas.get("carga", {}).get("recta_coseno", 900))
	_libre = int(s.data.reglas.get("carga", {}).get("libre_dist", 2000))


func _clase(e: SimEntity) -> String:
	if e.def.get("elefante", false):
		return "elefante"
	if e.def.get("montado", false) or e.def.get("a_caballo", false):
		return "montado"
	return "pie"


## Velocidad del paso propio de `e` hacia (dx, dy), a `d` de su punto, con `spd` pedida.
func vel(e: SimEntity, spd: int, dx: int, dy: int, d: int) -> int:
	if spd <= 0 or d <= 0:
		e.vel = spd
		return spd
	var c: Array = _acc[_clase(e)]
	var v := e.vel
	var quieta := sim.tick - 1 - e.mv_tick # ticks sin paso propio: frena `pierde_pct` por tick
	if quieta > 0:
		v = v * maxi(0, 100 - quieta * int(c[5])) / 100
		if v == 0:
			e.carga_d = 0 # parada: la carrera de la carga vuelve a empezar
	# Giro: el paso nuevo contra el anterior.
	if v > 0 and int(c[1]) > -1000 and (e.mv_x != 0 or e.mv_y != 0):
		var lm := Sim.isqrt(e.mv_x * e.mv_x + e.mv_y * e.mv_y)
		if lm > 0 and (e.mv_x * dx + e.mv_y * dy) * 1000 / (lm * d) < int(c[1]):
			v = v * int(c[2]) / 100
	v = mini(spd, v + maxi(1, spd * int(c[0]) / 100))
	# Frenado: el que llega al final de su camino con orden de mover no se pasa.
	if int(c[3]) > 0 and d <= int(c[3]) and e.order == O.MOVE and e.path_i >= e.path.size() - 1:
		v = mini(v, maxi(1, spd * int(c[4]) / 100))
	e.vel = v
	if carga_on:
		_carga_paso(e, dx, dy, d, v)
	return v


## Suma la carrera de la carga: pasos casi derechos hacia el blanco.
func _carga_paso(e: SimEntity, dx: int, dy: int, d: int, v: int) -> void:
	if not e.def.has("carga_monta") and not e.def.has("pisoton"):
		return
	if e.order != O.ATTACK and e.order != O.ATTACK_MOVE:
		e.carga_d = 0
		return
	var t: SimEntity = sim.by_id.get(e.target) if e.order == O.ATTACK else null
	if t == null:
		e.carga_d += v # con ataque en movimiento, la carrera cuenta igual (A3: se suelta al ver)
		return
	var tx := t.x - e.x
	var ty := t.y - e.y
	var lt := Sim.isqrt(tx * tx + ty * ty)
	if lt <= 0:
		return
	var cs := (tx * dx + ty * dy) * 1000 / (lt * d)
	if cs >= _recta:
		e.carga_d += v
	elif lt > _libre: # cerca del blanco puede abrirse a su puesto sin perder la carrera
		e.carga_d = 0


## ¿Está lista la carga? Recorrió la distancia y viene de un rato sin pelear.
func lista(a: SimEntity) -> bool:
	var c: Dictionary = a.def.get("carga_monta", a.def.get("pisoton", {}))
	if c.is_empty() or not sim.data.reglas.has("carga"):
		return false
	var rg: Dictionary = sim.data.reglas["carga"]
	return a.carga_d >= int(c.get("min_dist", rg.get("min_dist", 3000))) \
		and sim.tick - a.last_combat >= int(c.get("recarga_ms", rg.get("recarga_ms", 10000))) / sim.tick_ms


## El golpe de la carga: lo que suma al ataque (0 si no hay carga, o si la anula el lancero).
func golpe(a: SimEntity, t: SimEntity) -> int:
	if not t.is_unit() or not lista(a):
		return 0
	a.carga_d = 0
	var rg: Dictionary = sim.data.reglas["carga"]
	# El lancero plantado (a pie, no caminando) la recibe de frente: la anula y devuelve un golpe.
	if t.fn == "linea" and not t.def.get("montado", false) and t.order != O.MOVE and t.inside < 0 \
			and t.muro < 0 and bool(rg.get("lancero_anula", true)):
		sim.events.append({"t": "carga_frenada", "a": a.id, "b": t.id})
		if t.alive and t.hp > 0 and Sim.dist(a.x, a.y, t.x, t.y) <= sim.reach_of(t) + a.radius + t.radius:
			var back := int(rg.get("lancero_devuelve_pct", 100))
			var dmg := maxi(1, (sim.effective_attack(t) + sim.attack_bonus(t, a)) * back / 100 - sim.effective_armor(a))
			a.hp -= dmg
			sim.events.append({"t": "hit", "a": t.id, "b": a.id, "ranged": false, "dmg": dmg})
			if a.hp <= 0:
				if a.owner >= 0:
					sim.players[a.owner]["stats"]["muertes"] += 1
				if t.owner >= 0:
					sim.players[t.owner]["stats"]["bajas"] += 1
				sim.mods.on_kill(a, t)
				sim._kill(a, t)
		return 0
	if a.def.has("pisoton"):
		_pisoton(a, t)
		return 0
	var c: Dictionary = a.def["carga_monta"]
	t.slow_until = maxi(t.slow_until, sim.tick + int(c.get("frena_ms", 0)) / sim.tick_ms)
	sim.events.append({"t": "carga", "a": a.id, "b": t.id})
	return int(c.get("extra", 0))


## Pisotón: `pct` % del golpe del elefante a cada enemigo a `radio` de él (no al blanco: ese ya
## recibe el golpe), con su armadura.
func _pisoton(a: SimEntity, t: SimEntity) -> void:
	var c: Dictionary = a.def["pisoton"]
	var r := int(c.get("radio", 900))
	var base := sim.effective_attack(a)
	sim.events.append({"t": "pisoton", "a": a.id, "x": a.x, "y": a.y, "r": r})
	for o in sim.all_units():
		if o == t or not o.alive or o.inside >= 0 or o.muro >= 0 or o.owner < 0 or not sim.enemies(a.owner, o.owner):
			continue
		if absi(o.x - a.x) > r + o.radius or absi(o.y - a.y) > r + o.radius:
			continue
		if Sim.dist(a.x, a.y, o.x, o.y) > r + o.radius:
			continue
		var dmg := maxi(1, (base + sim.attack_bonus(a, o)) * int(c.get("pct", 50)) / 100 - sim.effective_armor(o))
		o.hp -= dmg
		o.slow_until = maxi(o.slow_until, sim.tick + int(c.get("frena_ms", 0)) / sim.tick_ms)
		sim.events.append({"t": "hit", "a": a.id, "b": o.id, "ranged": false, "dmg": dmg})
		if o.hp <= 0:
			sim.players[o.owner]["stats"]["muertes"] += 1
			sim.players[a.owner]["stats"]["bajas"] += 1
			sim.mods.on_kill(o, a)
			sim._kill(o, a)

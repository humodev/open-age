class_name SimAIRendicion
extends RefCounted
## --- proceso/122 --- Rendirse como un jugador (D-044; reglas.ia_rendicion).
## En la escalera y entre profesionales casi nadie juega hasta el último edificio: cuando ve que
## no tiene manera de volver, escribe «gg» y abandona. Esta pieza mira cada `cada_s` si la partida
## está perdida y, si lo sigue estando `sostenido_s` (por el aguante del estilo) sin que su poder
## suba, la IA se rinde. No es una mala pelea: es estar abajo varios minutos seguidos.
##
## Se compara PODER, no tamaño (matiz del autor: un ejército chico con mejoras fuertes gana):
## - ejército: lo que costó cada tropa por su calidad contra lo que tiene el rival (vida con las
##   mejoras, golpe con mejoras, bonos y contadores contra la mezcla rival, y lo que le pegan a ella);
## - economía: lo que junta por minuto (de todos los orígenes) por `eco_min` minutos;
## - edad: `edad_pct` % por edad.
## Además suma puntos por lo que un jugador lee como perdido: menos edad, centros y hitos perdidos,
## sin producción, pocos aldeanos, la cuenta rival de sitios o de maravilla por terminar.
## En equipo compara el poder del equipo contra el del equipo rival (solo se rinde si el equipo
## entero está perdido). Determinista: enteros, sin azar. Las misiones no la usan.

const P := 1000

var ai: SimAI
var sim: Sim
var visto := -100000 # tick de la última mirada
var desde := -1 # tick desde el que ve la partida perdida (-1: no la ve)
var muestras: Array = [] # [tick, poder del equipo, ingreso acumulado de cada jugador...] cada cada_s
var pico_centros := 0
var pico_hitos := 0
var ultima: Dictionary = {} # la última mirada (para las pruebas y los registros; no decide nada)


func _init(owner_ai: SimAI) -> void:
	ai = owner_ai
	sim = owner_ai.sim


## La configuración: reglas.ia_rendicion con lo de la dificultad (`rendirse`) encima.
func cfg() -> Dictionary:
	var c: Dictionary = (sim.data.reglas.get("ia_rendicion", {}) as Dictionary).duplicate()
	var over: Dictionary = ai.level.get("rendirse", {})
	for k in over:
		c[k] = over[k]
	return c


## Aguante del estilo (100 = el de siempre): más alto, aguanta más (los agresivos); más bajo, se rinde
## antes (los de economía). Del estilo de jugador (data/estilos_ia.json → estilo) o de la personalidad.
func aguante() -> int:
	return maxi(10, int(ai._style_cfg().get("rendicion_aguante_pct", 100)))


## Llamar en cada pensada de la IA (antes de mirar si tiene centro). true si se rindió.
func mira() -> bool:
	var c := cfg()
	if not c.get("activa", false) or sim.scenario != null or sim._opts.get("sin_rendicion", false) or sim.game_over:
		return false
	var every := maxi(1, int(c["cada_s"]) * 1000 / sim.tick_ms)
	if sim.tick - visto < every:
		return false
	visto = sim.tick
	var me: int = ai.player
	var mine: Array = []
	var foes: Array = []
	for q in sim.players:
		if q["defeated"]:
			continue
		if q["id"] == me or not sim.enemies(me, q["id"]):
			mine.append(int(q["id"]))
		else:
			foes.append(int(q["id"]))
	if foes.is_empty():
		return false
	# Ingreso acumulado de cada jugador (para la tasa); la muestra se guarda al final.
	var tot: Array = []
	for q in sim.players:
		tot.append(ingreso_total(sim, int(q["id"])))
	var win := maxi(1, int(c["ventana_s"]) * 1000 / sim.tick_ms)
	var old: Array = []
	for m in muestras:
		if sim.tick - int(m[0]) >= win:
			old = m
	var base_t := int(old[0]) if not old.is_empty() else 0
	var span := maxi(1, sim.tick - base_t)
	var rate := func(pid: int) -> int:
		var before := int(old[2 + pid]) if not old.is_empty() else 0
		return (int(tot[pid]) - before) * (60000 / sim.tick_ms) / span
	var g_mine := grupos(sim, mine)
	var g_foes := grupos(sim, foes)
	var p_mine := {"ejercito": 0, "eco": 0, "total": 0}
	var p_foes := {"ejercito": 0, "eco": 0, "total": 0}
	var age_me := int(sim.players[me]["age"])
	var age_foe := 0
	for pid in mine:
		_suma(p_mine, poder(sim, pid, g_mine, g_foes, rate.call(pid), c))
	for pid in foes:
		_suma(p_foes, poder(sim, pid, g_foes, g_mine, rate.call(pid), c))
		age_foe = maxi(age_foe, int(sim.players[pid]["age"]))
	# Lo propio: centros, hitos, producción, aldeanos.
	var centros := 0
	var hitos := 0
	var produce := false
	var aldeanos := 0
	for e in sim.owned(me):
		if not e.alive or e.owner != me:
			continue
		if e.is_unit():
			if e.fn == "civil":
				aldeanos += 1
			continue
		if not e.is_building() or not e.built:
			continue
		var prod: Array = e.def.get("produce", [])
		if prod.has("aldeano"):
			centros += 1
		if e.capital or e.def.get("avanza_edad", false):
			hitos += 1
		if not produce:
			for u in prod:
				if SimEntity.MILITARY_FNS.has(str(sim.dp(me).unidades.get(u, {}).get("funcion", ""))):
					produce = true
					break
	pico_centros = maxi(pico_centros, centros)
	pico_hitos = maxi(pico_hitos, hitos)
	var pts: Dictionary = c["puntos"]
	var ratio := _pct(int(p_mine["total"]), int(p_foes["total"]))
	var r_ej := _pct(int(p_mine["ejercito"]), int(p_foes["ejercito"]))
	var r_eco := _pct(int(p_mine["eco"]), int(p_foes["eco"]))
	var ag := aguante()
	var causas: Array = []
	var n := 0
	# El aguante baja el corte: el agresivo necesita estar más abajo para verla perdida.
	if ratio * ag < int(c["poder_grave_pct"]) * 100:
		n += int(pts["poder_grave"])
		causas.append("poder_grave")
	elif ratio * ag < int(c["poder_pct"]) * 100:
		n += int(pts["poder"])
		causas.append("poder")
	if r_ej * ag < int(c["ejercito_pct"]) * 100 and int(p_foes["ejercito"]) >= int(c["ejercito_valor_min"]):
		n += int(pts["ejercito"])
		causas.append("ejercito")
	if r_eco * ag < int(c["eco_pct"]) * 100:
		n += int(pts["eco"])
		causas.append("eco")
	if age_foe > age_me:
		n += int(pts["edad"]) * (age_foe - age_me)
		causas.append("edad")
	if centros == 0:
		n += int(pts["sin_centro"])
		causas.append("sin_centro")
	elif centros < pico_centros:
		n += int(pts["centro_perdido"])
		causas.append("centro_perdido")
	if hitos < pico_hitos:
		n += int(pts["hito_perdido"])
		causas.append("hito_perdido")
	if not produce:
		n += int(pts["sin_produccion"])
		causas.append("sin_produccion")
	if aldeanos < int(c["aldeanos_min"]):
		n += int(pts["aldeanos"])
		causas.append("aldeanos")
	# Lo que está por terminar la partida y no puede frenar (sin tropa para disputarlo).
	var inminente := false
	if r_ej < int(c["ejercito_inminente_pct"]):
		var s_left := ai._site_clock()
		if s_left >= 0 and s_left <= int(c["sitios_s"]) * 1000:
			inminente = true
			causas.append("sitios")
		for pid in foes:
			var w_left := sim.wonder_left_s(pid)
			if w_left >= 0 and w_left <= int(c["maravilla_s"]):
				inminente = true
				causas.append("maravilla")
				break
	var umbral := int(c["umbral"])
	var lost: bool = inminente or (ratio * ag < int(c["poder_pct"]) * 100 and n >= umbral)
	# Que su poder no esté subiendo: el de hace `subida_s` contra el de ahora.
	var up_t := maxi(1, int(c["subida_s"]) * 1000 / sim.tick_ms)
	var past := -1
	for m in muestras:
		if sim.tick - int(m[0]) >= up_t:
			past = int(m[1])
	var subiendo: bool = past >= 0 and int(p_mine["total"]) * 100 > past * (100 + int(c["subida_pct"]))
	var row: Array = [sim.tick, int(p_mine["total"])]
	row.append_array(tot)
	muestras.append(row)
	var keep := maxi(win, up_t) + every
	while muestras.size() > 1 and sim.tick - int(muestras[1][0]) >= keep:
		muestras.pop_front()
	if not lost:
		desde = -1
	elif desde < 0:
		desde = sim.tick
	var need := int(c["sostenido_inminente_s"] if inminente else c["sostenido_s"]) * ag / 100 * 1000 / sim.tick_ms
	ultima = {"tick": sim.tick, "poder": [p_mine["total"], p_foes["total"]], "ejercito": [p_mine["ejercito"], p_foes["ejercito"]],
		"eco": [p_mine["eco"], p_foes["eco"]], "ratio": ratio, "puntos": n, "causas": causas, "perdida": lost, "subiendo": subiendo, "desde": desde}
	if not lost or subiendo or sim.tick < int(c["desde_s"]) * 1000 / sim.tick_ms or sim.tick - desde < need:
		return false
	sim.push_command({"t": "resign", "player": me, "motivo": "rendicion", "causa": "poder"})
	return true


## a contra b en %; sin nada del otro lado, parejo (los dos en cero) o muy arriba.
static func _pct(a: int, b: int) -> int:
	if b <= 0:
		return 100 if a <= 0 else 1000
	return a * 100 / b


static func _suma(a: Dictionary, b: Dictionary) -> void:
	for k in a:
		a[k] = int(a[k]) + int(b[k])


## Todo lo que juntó `pid` en la partida (el libro de ingresos por origen).
static func ingreso_total(s: Sim, pid: int) -> int:
	var tot := 0
	var book: Dictionary = s.players[pid]["stats"].get("origen", {})
	for o in book:
		for k in book[o]:
			tot += int(book[o][k])
	return tot


## La tropa de `pids` por (jugador, tipo): [representante, cantidad, vida que le queda, costo de una].
static func grupos(s: Sim, pids: Array) -> Array:
	var idx := {}
	var out: Array = []
	for pid in pids:
		for e in s.owned(pid):
			if not e.alive or e.owner != pid or not e.is_military():
				continue
			var k := "%d:%s" % [pid, e.type]
			if not idx.has(k):
				var cost := 0
				var cd: Dictionary = e.def.get("costo", {})
				for r in cd:
					cost += int(cd[r])
				idx[k] = out.size()
				out.append([e, 0, 0, cost])
			var g: Array = out[idx[k]]
			g[1] += 1
			g[2] += e.hp
	return out


## Daño por golpe de `a` contra `t` (como Sim._hit, sin altura ni efectos de lugar raros).
static func golpe(s: Sim, a: SimEntity, t: SimEntity) -> int:
	var atk := s.effective_attack(a) + s.attack_bonus(a, t)
	return maxi(int(s.data.reglas["danio_minimo"]), atk * s.counter_mult(a, t) / 100 - s.effective_armor(t, s.is_ranged(a)))


## Poder de `pid` contra la tropa `rivales` (de `grupos`): {ejercito, eco, total}. `ingreso_min`:
## lo que junta por minuto. El valor de cada tipo es su costo por su calidad en milésimas:
## raíz de (vida con mejoras × golpe contra la mezcla rival ÷ lo que le pega la mezcla rival),
## todo contra la misma tropa sin mejoras, sin bonos ni armaduras (1000).
static func poder(s: Sim, pid: int, propios: Array, rivales: Array, ingreso_min: int, c: Dictionary) -> Dictionary:
	var n_r := 0
	for g in rivales:
		n_r += int(g[1])
	var ej := 0
	for g in propios:
		var e: SimEntity = g[0]
		if e.owner != pid:
			continue
		var n := int(g[1])
		var base_hp := maxi(1, int(e.def.get("pv", 1)))
		var base_atk := maxi(1, int(e.def.get("ataque", 0)))
		var hp_pm := int(g[2]) * 1000 / (n * base_hp)
		var off_pm := 1000
		var inc_pm := 1000
		if n_r > 0:
			var off := 0
			var inc := 0
			for r in rivales:
				var t: SimEntity = r[0]
				off += int(r[1]) * golpe(s, e, t) * 1000 / base_atk
				inc += int(r[1]) * golpe(s, t, e) * 1000 / maxi(1, int(t.def.get("ataque", 0)))
			off_pm = off / n_r
			inc_pm = maxi(1, inc / n_r)
		elif int(e.def.get("ataque", 0)) > 0:
			off_pm = s.effective_attack(e) * 1000 / base_atk
		var q := isqrt(hp_pm * off_pm / inc_pm * 1000)
		ej += n * int(g[3]) * q / 1000
	var eco := maxi(0, ingreso_min) * int(c.get("eco_min", 4))
	var age := int(s.players[pid]["age"])
	var tot := (ej + eco) * (100 + (age - 1) * int(c.get("edad_pct", 0))) / 100
	return {"ejercito": ej, "eco": eco, "total": tot}


## Raíz cuadrada entera (sin flotantes).
static func isqrt(v: int) -> int:
	if v <= 0:
		return 0
	var x := v
	var y := (x + 1) / 2
	while y < x:
		x = y
		y = (x + v / x) / 2
	return x

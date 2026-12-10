class_name ObsRegistro
extends RefCounted
## --- modo observador (proceso/94) --- Lo que el observador cuenta a partir de los sucesos de la
## simulación (sim.events), sin tocar nunca su estado: las marcas de la línea de tiempo (peleas,
## incursiones, edades, hitos en obra y caídos, sitios, maravillas, derrotas) y las estadísticas
## que la simulación no lleva (aldeanos muertos, valor destruido y perdido, hitos caídos, kawiñ,
## mudanzas de la corte, tiempo ocioso).
##
## Main lo alimenta en todas las partidas (es una pasada por los sucesos de cada tick), también
## mientras re-simula una repetición o adelanta una partida, y lo guarda en la repetición
## («obs»): así la repetición abre con la línea de tiempo entera y, al saltar, las estadísticas
## vuelven desde la muestra más cercana (data/observador.json → registro).

const CFG := "res://data/observador.json"
## Orden de las estadísticas por jugador (así van en las muestras de la repetición).
const CLAVES: Array[String] = ["aldeanos_muertos", "valor_perdido", "valor_destruido", "hitos_hechos", "hitos_caidos", "kawin", "mudanzas", "sitios_tomados", "ocioso_ms"]

static var _cfg := {}

var n := 0 ## jugadores
var st: Array = [] ## por jugador: {clave: entero}
var marcas: Array = [] ## {"k", "t" (tick), "p", "x", "y" (milésimas), "n"}
var muestras: Array = [] ## [tick, [valores de CLAVES por jugador…]]
var _hitos := {} ## id -> dueño de los hitos (y capitales) en pie
var _peleas := {} ## celda -> {"t0", "last", "n", "nv", "x", "y", "marca", "inc", "ps": {dueño: true}}
var _marcas_hasta := -1 ## las marcas con tick <= este ya vinieron de la repetición
var _prox_muestra := 0
var _valor := {} ## "pueblo|tipo" -> suma del costo
var _tick_ms := 100


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG)) if FileAccess.file_exists(CFG) else {}
		_cfg = raw if raw is Dictionary else {"_vacio": true}
	return _cfg


static func rc(clave: String, def: float) -> float:
	return float((cfg().get("registro", {}) as Dictionary).get(clave, def))


func _init(sim: Sim) -> void:
	n = sim.players.size()
	_tick_ms = sim.tick_ms
	for i in n:
		var d := {}
		for k in CLAVES:
			d[k] = 0
		st.append(d)
	_prox_muestra = sim.tick
	# Los hitos y las capitales que ya están (partida nueva o foto de una repetición).
	for e in sim.actives:
		if e.alive and e.is_building() and e.owner >= 0 and e.built and (e.capital or e.def.get("hito", false)):
			_hitos[e.id] = e.owner


## Valor de una unidad o edificio: la suma de su costo (lo que vale el ejército, lo destruido).
func valor(sim: Sim, owner: int, type: String) -> int:
	if owner < 0:
		return 0
	var key := "%s|%s" % [sim.players[owner]["civ"], type]
	if _valor.has(key):
		return _valor[key]
	var v := 0
	var c: Dictionary = sim.dp(owner).def_of(type).get("costo", {})
	for k in c:
		v += int(c[k])
	_valor[key] = v
	return v


func on_events(sim: Sim, evs: Array) -> void:
	for ev: Dictionary in evs:
		match str(ev.get("t", "")):
			"died":
				_died(sim, ev)
			"age":
				var pid := int(ev.get("player", -1))
				var b := _de_tipo(sim, pid, str(ev.get("hito", "")))
				_marca(sim, "edad", pid, b.x if b != null else -1, b.y if b != null else -1, int(ev.get("age", 0)))
			"placed":
				var b: SimEntity = sim.by_id.get(int(ev.get("id", -1)))
				if b != null and b.def.get("hito", false):
					var pid := int(ev.get("player", -1))
					var edad := int(sim.players[pid]["age"]) + 1
					_marca(sim, "hito_iv" if edad >= 4 else "hito", pid, b.x, b.y, edad)
			"maravilla_obra", "maravilla":
				var b: SimEntity = sim.by_id.get(int(ev.get("id", -1)))
				_marca(sim, "maravilla", int(ev.get("player", -1)), b.x if b != null else -1, b.y if b != null else -1, 1 if ev["t"] == "maravilla" else 0)
			"built":
				var b: SimEntity = sim.by_id.get(int(ev.get("id", -1)))
				if b == null:
					continue
				if b.def.get("hito", false) and b.owner >= 0:
					_hitos[b.id] = b.owner
					st[b.owner]["hitos_hechos"] += 1
				if b.def.has("funda_corte") and b.owner >= 0:
					st[b.owner]["mudanzas"] += 1
			"kawin":
				var pid := int(ev.get("player", -1))
				if pid >= 0 and pid < n:
					st[pid]["kawin"] += 1
			"sitio":
				var pid := int(ev.get("player", -1))
				var s: SimEntity = sim.by_id.get(int(ev.get("id", -1)))
				if pid >= 0 and pid < n:
					st[pid]["sitios_tomados"] += 1
				_marca(sim, "sitio", pid, s.x if s != null else -1, s.y if s != null else -1, 0)
			"defeat":
				_marca(sim, "derrota", int(ev.get("player", -1)), -1, -1, 0)
			"victory":
				_marca(sim, "victoria", int(ev.get("player", -1)), -1, -1, 0)
	_podar_peleas(sim.tick)
	if sim.tick >= _prox_muestra:
		_prox_muestra = sim.tick + maxi(1, int(rc("muestra_s", 10.0) * 1000.0) / _tick_ms)
		_muestra(sim.tick)


func _de_tipo(sim: Sim, pid: int, type: String) -> SimEntity:
	if pid < 0 or type == "":
		return null
	for id in _hitos:
		var e: SimEntity = sim.by_id.get(id)
		if e != null and e.owner == pid and e.type == type:
			return e
	return null


func _died(sim: Sim, ev: Dictionary) -> void:
	var owner := int(ev.get("owner", -1))
	var by := int(ev.get("by", -1))
	if owner < 0 or owner >= n:
		return
	var type := str(ev.get("type", ""))
	var v := valor(sim, owner, type)
	st[owner]["valor_perdido"] += v
	if by >= 0 and by < n and by != owner:
		st[by]["valor_destruido"] += v
	var id := int(ev.get("id", -1))
	if _hitos.has(id):
		_hitos.erase(id)
		st[owner]["hitos_caidos"] += 1
		_marca(sim, "hito_cae", owner, int(ev.get("x", -1)), int(ev.get("y", -1)), 0)
	if int(ev.get("cat", -1)) != SimEntity.Cat.UNIT:
		return
	var civil := str(sim.dp(owner).def_of(type).get("funcion", "")) == "civil"
	if civil:
		st[owner]["aldeanos_muertos"] += 1
	# Peleas: muertes juntas en una celda, sin pausas largas.
	var celda := int(rc("pelea_celda", 14.0))
	var x := int(ev.get("x", 0))
	var y := int(ev.get("y", 0))
	var key := Vector2i(x / 1000 / celda, y / 1000 / celda)
	var f: Dictionary = _peleas.get(key, {})
	if f.is_empty():
		f = {"t0": sim.tick, "last": sim.tick, "n": 0, "nv": 0, "x": 0, "y": 0, "marca": -1, "inc": false, "ps": {}}
		_peleas[key] = f
	f["n"] += 1
	f["last"] = sim.tick
	f["x"] = x
	f["y"] = y
	(f["ps"] as Dictionary)[owner] = true
	if by >= 0:
		(f["ps"] as Dictionary)[by] = true
	if civil:
		f["nv"] += 1
	if int(f["n"]) >= int(rc("pelea_muertes", 6.0)):
		if int(f["marca"]) < 0 or int(f["marca"]) >= marcas.size():
			f["marca"] = _marca(sim, "pelea", by, x, y, int(f["n"]))
		elif int(f["marca"]) >= 0:
			var m: Dictionary = marcas[int(f["marca"])]
			m["n"] = int(f["n"])
	if civil and not bool(f["inc"]) and int(f["nv"]) >= int(rc("incursion_aldeanos", 4.0)):
		f["inc"] = true
		_marca(sim, "incursion", by, x, y, int(f["nv"]))


func _podar_peleas(tick: int) -> void:
	if _peleas.is_empty() or tick % 10 != 0:
		return
	var ventana := int(rc("pelea_ventana_s", 12.0) * 1000.0) / _tick_ms
	for k in _peleas.keys():
		if tick - int(_peleas[k]["last"]) > ventana:
			_peleas.erase(k)


## Agrega una marca (salvo las que ya trajo la repetición) y devuelve su índice (-1 si no).
func _marca(sim: Sim, k: String, pid: int, x: int, y: int, num: int) -> int:
	if sim.tick <= _marcas_hasta:
		return -1
	marcas.append({"k": k, "t": sim.tick, "p": pid, "x": x, "y": y, "n": num})
	return marcas.size() - 1


## Tiempo ocioso: el resumen suma aldeanos ociosos × ms en cada pasada.
func sumar_ocio(pid: int, ms: int) -> void:
	if pid >= 0 and pid < n:
		st[pid]["ocioso_ms"] += ms


func _muestra(tick: int) -> void:
	var fila: Array = [tick]
	for d: Dictionary in st:
		var v: Array = []
		for k in CLAVES:
			v.append(int(d[k]))
		fila.append(v)
	muestras.append(fila)


# ---------------------------------------------------------------- Repetición

## Lo que se guarda en la repetición.
func a_json() -> Dictionary:
	return {"claves": CLAVES, "marcas": marcas, "muestras": muestras}


## Al abrir una repetición (o saltar en ella): las marcas enteras y las estadísticas de la muestra
## más cercana antes de `tick` (el de la foto desde la que se re-simula).
func cargar(d: Dictionary, tick: int) -> void:
	if d.is_empty():
		return
	marcas = (d.get("marcas", []) as Array).duplicate(true)
	for m: Dictionary in marcas:
		for k in ["t", "p", "x", "y", "n"]:
			m[k] = int(m.get(k, 0))
		_marcas_hasta = maxi(_marcas_hasta, int(m["t"]))
	var claves: Array = d.get("claves", CLAVES)
	var mejor: Array = []
	muestras.clear()
	for fila: Array in d.get("muestras", []):
		if int(fila[0]) <= tick:
			mejor = fila
			muestras.append(fila)
	if mejor.is_empty():
		return
	for pid in mini(n, mejor.size() - 1):
		var v: Array = mejor[pid + 1]
		for i in mini(v.size(), claves.size()):
			if st[pid].has(str(claves[i])):
				st[pid][str(claves[i])] = int(v[i])
	_prox_muestra = int(mejor[0]) + maxi(1, int(rc("muestra_s", 10.0) * 1000.0) / _tick_ms)


## Repeticiones viejas (sin «obs»): las marcas sobreviven a los saltos en esta sesión.
static var _por_repe := {}


func compartir_marcas(ruta: String) -> void:
	if ruta == "":
		return
	if _por_repe.has(ruta):
		marcas = _por_repe[ruta]
		for m: Dictionary in marcas:
			_marcas_hasta = maxi(_marcas_hasta, int(m["t"]))
	else:
		_por_repe[ruta] = marcas

class_name GameAudio
extends Node
## Sonido del juego con audio CC0 (assets/CREDITOS.md). Escucha los eventos de la simulación;
## el volumen del mundo baja con la distancia a la cámara. Cada pueblo tiene además su fanfarria de edad,
## su alarma, su sonido de entrenado y de orden, sintetizados (data/audio.json, tools/audio/).
## --- proceso 72 --- El combate a la vista suena por material y por clase de tiro (la vista lo avisa con
## WorldView.sonido_combate), con voces 3D que se reparten por prioridad, buses (Musica, Efectos, Interfaz,
## Ambiente), la música que baja en la pelea y bucles de trabajo donde trabajan tus aldeanos
## (data/vista_combate.json → sonido y mezcla).

const BASE := "res://assets/audio/"
const UI := {
	"clic": ["ui/ui_clic.ogg"],
	"error": ["ui/ui_error.ogg"],
	"edad": ["ui/ui_aviso_edad.ogg"],
	"tech": ["ui/ui_investigacion_terminada.ogg"],
	"objetivo": ["ui/ui_investigacion_terminada_2.ogg"],
	"alerta": ["ui/ui_alerta_ataque.ogg"],
	"campana": ["ui/ui_campana.ogg"],
}
const WORLD := {
	"golpe": ["mundo/mundo_golpe_cuerpo_1.ogg", "mundo/mundo_golpe_cuerpo_2.ogg", "mundo/mundo_golpe_escudo.ogg"],
	"arco": ["mundo/mundo_arco_disparo_1.ogg", "mundo/mundo_arco_disparo_2.ogg"],
	"honda": ["mundo/mundo_honda_disparo.ogg"],
	"impacto": ["mundo/mundo_impacto_1.ogg", "mundo/mundo_impacto_2.ogg", "mundo/mundo_impacto_3.ogg"],
	"muerte": ["mundo/mundo_muerte_1.ogg", "mundo/mundo_muerte_2.ogg", "mundo/mundo_muerte_3.ogg"],
	"derrumbe": ["mundo/mundo_edificio_destruido.ogg"],
	"dano_edificio": ["mundo/mundo_edificio_dano.ogg"],
	"terminado": ["mundo/mundo_edificio_terminado.ogg"],
	"ariete": ["mundo/mundo_ariete_1.ogg", "mundo/mundo_ariete_2.ogg"],
	"hacha": ["mundo/mundo_hacha_1.ogg", "mundo/mundo_hacha_2.ogg", "mundo/mundo_hacha_3.ogg"],
	"pico": ["mundo/mundo_pico_1.ogg", "mundo/mundo_pico_2.ogg", "mundo/mundo_pico_3.ogg", "mundo/mundo_pico_4.ogg"],
	"arbusto": ["mundo/mundo_arbusto_1.ogg", "mundo/mundo_arbusto_2.ogg"],
	"martillo": ["mundo/mundo_martillo_1.ogg", "mundo/mundo_martillo_2.ogg", "mundo/mundo_martillo_3.ogg"],
}
const MUSIC := {
	"menu": "musica/musica_flauta_de_pan.ogg",
	"paz": ["musica/musica_tribal.ogg", "musica/musica_krakatoa_loop.ogg"],
	"combate": "musica/musica_marcha_batalla.ogg",
}
## Música propia de cada pueblo; se alterna con la general (assets/audio/musica/README.md).
const CIV_MUSIC := {
	"tawantinsuyu": {"paz": ["musica/tawantinsuyu/musica_andes_flauta_de_pan_1.ogg", "musica/tawantinsuyu/musica_andes_charango_1.ogg", "musica/musica_flauta_de_pan.ogg"]},
	# Mapuches: la pifilka pasó a la paz (C-08 a), en data/audio.json; en el combate, la general.
	"guaranies": {"paz": ["musica/guarani/musica_guarani_selva_generica_1.ogg"]},
	# Palmares y Ayutthaya: sus loops de paz sintetizados están en data/audio.json (C-73 a). De Palmares
	# salieron los toques de capoeira (iúna, angola), el ijexá y el "Tropical loop" (25, 01 R3 y 02 n.º 10);
	# de Ayutthaya, la pista titulada como Lan Xang, "Bamboo Blitz" (25, 03 n.º 2) y Tra Nimit (C-73 a).
}

var sim: Sim
var cam: RtsCamera
var local := 0
var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _ambient: AudioStreamPlayer
var _mood := ""
var _last_track := ""
var _combat_until := 0.0
var _clock := 0.0
var _work_t := 0.0
var _rng := RandomNumberGenerator.new()
# --- sonido por pueblo ---
static var _cfg: Dictionary = {}
var _civ_next := {}   # tipo -> reloj desde el que puede volver a sonar
var _civ_recent: Array[float] = []  # momentos de los últimos sonidos del pueblo (límite por segundo)


## data/audio.json, leído una vez.
static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/audio.json"))
		_cfg = raw if raw is Dictionary else {"momentos": {}, "civs": {}}
	return _cfg


func _local_civ() -> String:
	if sim == null or local < 0 or local >= sim.players.size():
		return ""
	return String(sim.players[local].get("civ", ""))


## Sonido propio del pueblo local para `kind` (fanfarria, alarma, entrenado, orden).
## Devuelve false si el pueblo no lo tiene, para que suene el genérico. Si lo tiene pero está en espera
## (mínimo entre dos del mismo tipo, o el tope por segundo), no suena nada y devuelve true.
func civ_sfx(kind: String) -> bool:
	var path: String = String((cfg().get("civs", {}) as Dictionary).get(_local_civ(), {}).get(kind, ""))
	if path == "" or _stream(path) == null:
		return false
	var m: Dictionary = (cfg().get("momentos", {}) as Dictionary).get(kind, {})
	if _clock < float(_civ_next.get(kind, -1.0)):
		return true
	_civ_recent = _civ_recent.filter(func(t: float) -> bool: return _clock - t < 1.0)
	if _civ_recent.size() >= int(cfg().get("limite_por_segundo", 4)):
		return true
	_civ_recent.append(_clock)
	_civ_next[kind] = _clock + float(m.get("min_s", 1.0))
	_play(path, float(m.get("db", -8.0)))
	resaltar(kind) # --- proceso/113 --- la fanfarria y la alarma cortan la mezcla
	return true


## Música propia del pueblo en los datos (Etiopía), sumada a la de CIV_MUSIC.
func _civ_music(civ: String, mood: String) -> Array:
	var own: Array = CIV_MUSIC.get(civ, {}).get(mood, []).duplicate()
	own.append_array((cfg().get("civs", {}) as Dictionary).get(civ, {}).get("musica", {}).get(mood, []))
	return own
# --- fin sonido por pueblo ---

# --- fluidez 4 --- Con las alertas por zona (src/game/ui/alertas.gd) cada ataque suena con su
## tipo; la alarma genérica del suceso "alert" solo suena por ahí cuando ninguna alerta la tapó.
## La alarma propia del pueblo suena igual (regresión corregida en proceso/51).
func _alertas_por_zona() -> bool:
	var path := "res://data/interfaz.json"
	if not _alertas_cfg.has("activo") and FileAccess.file_exists(path):
		var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		_alertas_cfg = all.get("alertas", {"activo": false})
	return bool(_alertas_cfg.get("activo", false))


var _alertas_cfg := {}
# --- fin fluidez 4 ---


# --- fluidez 3 --- respuesta inmediata (data/respuesta.json; src/game/respuesta.gd)
var _resp_next := {} # tipo -> reloj desde el que puede volver a sonar


## Archivo del pueblo local para `nombre` (civ/<civ>/<civ>_<nombre>.ogg), o "" si no lo tiene.
func _civ_path(nombre: String) -> String:
	var civ := _local_civ()
	if civ == "":
		return ""
	var path := "civ/%s/%s_%s.ogg" % [civ, civ, nombre]
	return path if _stream(path) != null else ""


## Suena `path` con el volumen y el mínimo entre dos de la entrada `tipo` de respuesta.json → sonido.
## Devuelve true si sonó.
func _respuesta(tipo: String, path: String) -> bool:
	var d: Dictionary = Respuesta.de("sonido", tipo)
	if d.is_empty() or path == "" or _stream(path) == null:
		return false
	if _clock < float(_resp_next.get(tipo, -1.0)):
		return false
	_resp_next[tipo] = _clock + float(d.get("min_s", 0.12))
	_play(path, float(d.get("db", -12.0)))
	return true


## Sonido corto de la interfaz (error, cimiento) con su entrada de respuesta.json.
func respuesta_ui(tipo: String, path: String) -> bool:
	var ok := _respuesta(tipo, path)
	if ok and (tipo.begins_with("alerta") or tipo == "aviso_sitios"): # --- proceso/113 ---
		resaltar("alerta")
	return ok


## Al elegir: aldeano, tropa o edificio, del pueblo local si lo tiene; lo ajeno, el clic bajo.
## --- proceso 72 --- `sub`: la tropa por tipo (distancia, montado o asedio); sin archivo, la de tropa.
func elegir(cat: String, sub := "") -> bool:
	if cat == "ajeno":
		return _respuesta("elegir_ajeno", "ui/ui_clic.ogg")
	if cat == "tropa" and sub != "":
		var sp := _civ_path("elegir_" + sub)
		if sp == "" and _stream("ui/ui_elegir_%s.ogg" % sub) != null:
			sp = "ui/ui_elegir_%s.ogg" % sub
		if sp != "":
			return _respuesta("elegir", sp)
	var path := _civ_path("elegir_" + cat)
	return _respuesta("elegir", path if path != "" else "ui/ui_elegir_%s.ogg" % cat)


## La orden por función (civil, a_pie, montado, asedio). A pie es la orden de 4g; las otras salen de
## generar_respuesta.py. Comparten el límite de momentos.orden de audio.json.
func orden(fn: String, accion := "") -> bool:
	var capa := _accion(accion) # --- proceso/113 --- el foley de la acción, debajo del instrumento
	return _orden_instrumento(fn) or capa


func _orden_instrumento(fn: String) -> bool:
	if Respuesta.de("sonido", "orden").is_empty():
		return false
	var path := _civ_path("orden_" + fn) if fn != "a_pie" else ""
	if path == "":
		return civ_sfx("orden")
	var m: Dictionary = (cfg().get("momentos", {}) as Dictionary).get("orden", {})
	if _clock < float(_civ_next.get("orden", -1.0)):
		return false
	_civ_next["orden"] = _clock + float(m.get("min_s", 0.35))
	_play(path, float(m.get("db", -14.0)))
	return true


## --- proceso/113 --- La capa de foley de la orden (data/respuesta.json → sonido.accion): tela al mover,
## el aire del arma al atacar, la herramienta al juntar, la tabla al construir, la puerta al refugiarse.
## Una por clic, con su espera (min_s): cuarenta unidades elegidas no la apilan. Devuelve true si sonó.
func _accion(accion: String) -> bool:
	if accion == "":
		return false
	var d: Dictionary = Respuesta.de("sonido", "accion")
	if d.is_empty():
		return false
	var mapa: Dictionary = d.get("mapa", {})
	var clave := str(mapa.get(accion, mapa.get(accion.get_slice("_", 0) + "_", "")))
	var lista: Array = (d.get("archivos", {}) as Dictionary).get(clave, [])
	if lista.is_empty() or _clock < float(_resp_next.get("accion", -1.0)):
		return false
	_resp_next["accion"] = _clock + float(d.get("min_s", 0.12))
	var path := str(lista[_rng.randi() % lista.size()])
	if _stream(path) == null:
		return false
	var va := float(d.get("variacion", 0.05))
	_play(path, float(d.get("db", -10.0)) + float((d.get("db_por", {}) as Dictionary).get(clave, 0.0)), _rng.randf_range(1.0 - va, 1.0 + va))
	accion_cuenta[clave] = int(accion_cuenta.get(clave, 0)) + 1
	return true


## Cuántas veces sonó cada capa de acción (las pruebas lo leen).
var accion_cuenta := {}
# --- fin fluidez 3 ---


func _ready() -> void:
	_buses() # --- proceso 72 ---
	var mz := _mezcla()
	for i in int(mz.get("voces_ui", 10)):
		var p := AudioStreamPlayer.new()
		p.bus = _bus("Interfaz")
		add_child(p)
		_pool.append(p)
	# --- proceso 72 --- voces del mundo, con paneo desde el centro de la cámara
	for i in int(mz.get("voces", 28)):
		var v := AudioStreamPlayer3D.new()
		v.bus = _bus("Efectos")
		v.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		v.panning_strength = float((mz.get("distancia", {}) as Dictionary).get("paneo", 0.55))
		v.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		add_child(v)
		_voces.append(v)
		_voz_prio.append(0)
		_voz_clase.append("")
		_voz_t.append(0.0)
	_oyente = AudioListener3D.new()
	add_child(_oyente)
	_oyente.make_current()
	for k: String in ["hacha", "pico", "azada", "martillo"]:
		var w := AudioStreamPlayer3D.new()
		w.bus = _bus("Efectos")
		w.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		w.panning_strength = float((mz.get("distancia", {}) as Dictionary).get("paneo", 0.55)) * 0.6
		w.volume_db = -80.0
		add_child(w)
		_bucles[k] = {"p": w, "db": -80.0, "meta": -80.0, "pos": Vector3.ZERO}
	for k: String in ["pelea", "galope"]: # --- grabado (proceso/93) ---
		var x := AudioStreamPlayer3D.new()
		x.bus = _bus("Efectos")
		x.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		x.panning_strength = float((mz.get("distancia", {}) as Dictionary).get("paneo", 0.55)) * 0.5
		x.volume_db = -80.0
		add_child(x)
		_extra[k] = {"p": x, "db": -80.0, "meta": -80.0, "pos": Vector3.ZERO}
	# --- fin proceso 72 ---
	_music = AudioStreamPlayer.new()
	_music.volume_db = -12.0
	_music.bus = _bus("Musica") # --- proceso 72 ---
	add_child(_music)
	_music.finished.connect(func() -> void: _play_music(_mood, true))
	_ambient = AudioStreamPlayer.new()
	_ambient.volume_db = -20.0
	_ambient.bus = _bus("Ambiente") # --- proceso 72 ---
	add_child(_ambient)
	_ambient.finished.connect(_ambiente_otra_vez)
	# --- proceso/125 --- el aleteo de las bandadas (VidaAmbiente), con el ambiente: bus Ambiente y su volumen
	for i in int((cfg().get("aleteo", {}) as Dictionary).get("voces", 2)):
		var a := AudioStreamPlayer3D.new()
		a.bus = _bus("Ambiente")
		a.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		a.panning_strength = float((mz.get("distancia", {}) as Dictionary).get("paneo", 0.55))
		a.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		add_child(a)
		_aves.append(a)


var _aves: Array[AudioStreamPlayer3D] = []
var _amb_db := 0.0 # el volumen del ambiente de Opciones (también para el aleteo)
var aleteos := 0 # cuántos sonaron (las pruebas lo leen)


## --- proceso/125 --- Una bandada que levanta vuelo en `pos` (data/audio.json → aleteo): por la
## distancia a la cámara, como las voces del mundo, pero en el bus del ambiente.
func aleteo(pos: Vector3, pajaros: int) -> void:
	var al: Dictionary = cfg().get("aleteo", {})
	var fs: Array = al.get("archivos", [])
	if _mudo or _aves.is_empty() or fs.is_empty():
		return
	var at: Variant = _atenuar(pos)
	if at == null:
		return
	var s := _stream(str(fs[_rng.randi() % fs.size()]))
	if s == null:
		return
	var v: AudioStreamPlayer3D = null
	for a in _aves:
		if not a.playing:
			v = a
			break
	if v == null:
		return
	v.stream = s
	v.volume_db = float(al.get("db", -16.0)) + float(at) + _amb_db + linear_to_db(clampf(float(pajaros) / float(al.get("lleno_con", 8)), 0.4, 1.0))
	v.pitch_scale = _rng.randf_range(0.9, 1.12)
	v.position = pos
	v.play()
	aleteos += 1


func _ambiente_otra_vez() -> void:
	if not _mudo:
		_ambient.play()


var _mudo := false

## Al cerrar: se cortan los sonidos y se sueltan las pistas antes de que se vaya el servidor
## de audio; si no, a veces la música y el ambiente quedan "still in use at exit" (paso 6e).
## main.salir() lo llama unos cuadros antes de quit(), y vuelve a correr en _exit_tree.
func callar() -> void:
	_mudo = true
	set_process(false)
	var todos: Array = [] # --- proceso 72 --- sin tipo: van reproductores 2D y 3D
	todos.append_array(_pool)
	todos.append_array([_music, _ambient])
	todos.append_array(_voces)
	todos.append_array(_aves) # --- proceso/125 ---
	for b: Dictionary in _bucles.values():
		todos.append(b["p"])
	for b: Dictionary in _extra.values(): # --- grabado (proceso/93) ---
		todos.append(b["p"])
	for p: Node in todos:
		if p != null and is_instance_valid(p):
			p.call("stop")
			p.set("stream", null)
	_streams.clear()


func _exit_tree() -> void:
	callar()


func _stream(path: String) -> AudioStream:
	if _mudo:
		return null # cerrando el juego: nada vuelve a sonar
	if not _streams.has(path):
		_streams[path] = load(BASE + path) if ResourceLoader.exists(BASE + path) else null
	return _streams[path]


func _play(path: String, db: float, pitch: float = 1.0) -> void:
	var s := _stream(path)
	if s == null:
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = s
	p.volume_db = db # --- proceso 72 --- el volumen de Opciones va en los buses Efectos e Interfaz
	p.pitch_scale = pitch
	p.play()


var _music_db := -12.0
var _fx_offset := 0.0


func set_volume(music_bus: bool, db: float) -> void:
	if music_bus:
		_music.volume_db = -12.0 + db
	else:
		_fx_offset = db
		# --- proceso 72 --- los efectos del mundo por su bus (--- proceso/113 --- la interfaz tiene el suyo)
		_fijar_bus("Efectos", db)


## --- proceso/113 --- Volumen de la interfaz (Opciones → Sonido → Interfaz): órdenes, elegir, avisos.
func set_interfaz_volume(db: float) -> void:
	_ui_offset = db
	_fijar_bus("Interfaz", db)


var _ui_offset := 0.0


static func _fijar_bus(b: String, db: float) -> void:
	var i := AudioServer.get_bus_index(b)
	if i >= 0:
		AudioServer.set_bus_volume_db(i, float((_mezcla().get("buses", {}) as Dictionary).get(b, 0.0)) + db)


# --- opciones --- volumen del ambiente (Opciones → Sonido)
func set_ambient_volume(db: float) -> void:
	_ambient.volume_db = -20.0 + db
	_amb_db = db # --- proceso/125 ---
# --- fin opciones ---


func ui(kind: String, db: float = -6.0) -> void:
	var list: Array = UI.get(kind, [])
	if not list.is_empty():
		_play(list[_rng.randi() % list.size()], db)
		if db > -10.0: # --- proceso/113 --- (solo los propios y fuertes de mezcla.realce.por: edad, alerta, campana)
			resaltar(kind)


## Sonido del mundo en (x, y) de la simulación; se apaga lejos de la cámara.
func world(kind: String, x: int, y: int, db: float = -8.0) -> void:
	var list: Array = WORLD.get(kind, [])
	if list.is_empty():
		return
	_mundo(list[_rng.randi() % list.size()], WorldView.to_world(x, y), db, kind, 3) # --- proceso 72 ---


# --- proceso 72 --- mezcla, voces 3D, combate por material y bucles de trabajo
var _voces: Array[AudioStreamPlayer3D] = []
var _voz_prio: Array[int] = []
var _voz_clase: Array[String] = []
var _voz_t: Array[float] = []
var _oyente: AudioListener3D
var _bucles := {} # hacha, pico, azada, martillo -> {p, db, meta, pos}
var _bucle_t := 0.0
var _vista: WorldView
var _pelea := 0.0 # golpes recientes a la vista (decae en un segundo)
var _duck := 0.0 # dB que la música está bajada ahora
## Cuántos sonidos del mundo sonaron, se cortaron por falta de voces o por el tope de su clase (las pruebas lo leen).
var voces_cuenta := {"sonaron": 0, "robadas": 0, "sin_voz": 0, "tope_clase": 0}
# --- grabado (proceso/93) --- bucles de la pelea (gentío sin palabras) y del galope, y el pulso de
# la pelea cerca de la cámara (data/vista_combate.json → sonido.pelea, galope, relincho, barrito).
var _extra := {} # pelea, galope -> {p, db, meta, pos}
var _pelea_cerca := 0.0
var _pelea_k := 0.0
var _carga_t := -999.0
var _anim_t := 0.0
var _anim_pos := {} # id -> Vector2i (para saber quién se mueve)


static func _vc() -> Dictionary:
	return EfectosCombate.cfg()


static func _mezcla() -> Dictionary:
	return _vc().get("mezcla", {})


## Crea los buses de la mezcla si el proyecto no los trae (todos al Master).
static func _buses() -> void:
	for b: String in (_mezcla().get("buses", {}) as Dictionary):
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, "Master")
			AudioServer.set_bus_volume_db(i, float(_mezcla()["buses"][b]))


static func _bus(b: String) -> StringName:
	return StringName(b) if AudioServer.get_bus_index(b) >= 0 else &"Master"


## La vista avisa lo que se oye del combate (solo lo que se ve, ya filtrado por la niebla).
func conectar_vista(v: WorldView) -> void:
	if _vista != null and is_instance_valid(_vista) and _vista.sonido_combate.is_connected(combate):
		_vista.sonido_combate.disconnect(combate)
	_vista = v
	if v != null:
		v.sonido_combate.connect(combate)


## Un sonido del combate: `tipo` y `clase` como en data/vista_combate.json → sonido.
func combate(tipo: String, clase: String, pos: Vector3) -> void:
	if tipo == "aleteo": # --- proceso/125 --- no es combate: la vista lo pasa por la misma señal
		aleteo(pos, int(clase))
		return
	var sd: Dictionary = _vc().get("sonido", {})
	var entry: Dictionary = {}
	var prio_k := tipo
	match tipo:
		"golpe":
			if clase == "ariete":
				var la: Array = WORLD["ariete"]
				_mundo(la[_rng.randi() % la.size()], pos, -6.0, "golpe", _prio("golpe") + 1)
				_pelea += 1.0
				return
			entry = (sd.get("golpe", {}) as Dictionary).get(clase, (sd.get("golpe", {}) as Dictionary).get("cuerpo", {}))
			_pelea += 1.0
			_cerca(pos, 1.0, sd) # --- grabado (proceso/93) ---
		"tiro":
			entry = (sd.get("tiro", {}) as Dictionary).get(clase, {})
			if clase in ["bala", "asedio"]:
				prio_k = clase
			_pelea += 0.6
			_cerca(pos, 0.5, null)
		"impacto":
			entry = (sd.get("impacto", {}) as Dictionary).get(clase, {})
			if clase == "asedio":
				prio_k = "asedio"
		"edificio":
			entry = (sd.get("edificio", {}) as Dictionary).get("golpe_" + clase, {})
			if _rng.randf() > float(entry.get("prob", 0.3)):
				return
		"muerte":
			entry = sd.get("muerte", {})
			# --- proceso/113 --- sin gritos: el cuerpo que cae y, si tenía, el arma que se suelta
			var am: Dictionary = (entry.get("arma", {}) as Dictionary).get(clase, {})
			var af: Array = am.get("archivos", [])
			if not af.is_empty() and _rng.randf() < float(entry.get("arma_prob", 0.7)):
				_mundo(af[_rng.randi() % af.size()], pos, float(am.get("db", -15.0)), "muerte", _prio("muerte") - 1)
		"derrumbe":
			entry = (sd.get("edificio", {}) as Dictionary).get("derrumbe", {})
	var files: Array = entry.get("archivos", [])
	if files.is_empty():
		return
	_mundo(files[_rng.randi() % files.size()], pos, float(entry.get("db", -12.0)), prio_k, _prio(prio_k))


static func _prio(k: String) -> int:
	return int((_vc().get("sonido", {}).get("prioridad", {}) as Dictionary).get(k, 3))


## Volumen por la distancia al centro de la cámara (casillas); null si queda fuera del alcance.
func _atenuar(pos: Vector3) -> Variant:
	if cam == null:
		return null
	var dc: Dictionary = _mezcla().get("distancia", {})
	var d := Vector2(pos.x, pos.z).distance_to(Vector2(cam.focus.x, cam.focus.z))
	var reach := cam.zoom * float(dc.get("alcance_zoom", 0.9))
	if d > reach:
		return null
	return d / reach * float(dc.get("borde_db", -16.0))


## Suena `path` en `pos` (mundo) en una voz 3D. Si se llenaron, se corta la de menos prioridad y más
## vieja, si no es más importante que esta; y cada clase tiene su tope (sonido.max_por_clase).
func _mundo(path: String, pos: Vector3, db: float, clase: String, prio: int) -> void:
	if _mudo or _voces.is_empty():
		return
	var at: Variant = _atenuar(pos)
	if at == null:
		return
	var s := _stream(path)
	if s == null:
		return
	var tope := int((_vc().get("sonido", {}).get("max_por_clase", {}) as Dictionary).get(clase, 8))
	var misma := 0
	var libre := -1
	var peor := -1
	for i in _voces.size():
		if not _voces[i].playing:
			if libre < 0:
				libre = i
			continue
		if _voz_clase[i] == clase:
			misma += 1
		if peor < 0 or _voz_prio[i] < _voz_prio[peor] or (_voz_prio[i] == _voz_prio[peor] and _voz_t[i] < _voz_t[peor]):
			peor = i
	if misma >= tope:
		voces_cuenta["tope_clase"] += 1
		return
	var i := libre
	if i < 0:
		if peor < 0 or _voz_prio[peor] > prio:
			voces_cuenta["sin_voz"] += 1
			return
		i = peor
		voces_cuenta["robadas"] += 1
	var v := _voces[i]
	v.stop()
	v.stream = s
	v.volume_db = db + float(at)
	v.pitch_scale = _rng.randf_range(0.93, 1.07)
	v.position = pos
	v.play()
	_voz_prio[i] = prio
	_voz_clase[i] = clase
	_voz_t[i] = _clock
	voces_cuenta["sonaron"] += 1


## Voces del mundo sonando ahora (las pruebas lo leen).
func voces_activas() -> int:
	var n := 0
	for v in _voces:
		if v.playing:
			n += 1
	return n


## El oyente en el centro de la cámara, mirando hacia donde mira ella (paneo izquierda y derecha).
func _mover_oyente() -> void:
	if cam == null or _oyente == null or cam.cam == null:
		return
	var alto := float((_mezcla().get("distancia", {}) as Dictionary).get("alto_oyente", 6.0))
	var fwd := -cam.cam.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.0001:
		fwd = Vector3.FORWARD
	var p := Vector3(cam.focus.x, WorldView.height_at(cam.focus.x, cam.focus.z) + alto, cam.focus.z)
	_oyente.global_transform = Transform3D(Basis.looking_at(fwd.normalized(), Vector3.UP), p)


## La música (y un poco el ambiente) bajan mientras hay pelea a la vista.
func _mezclar(delta: float) -> void:
	var dk: Dictionary = _mezcla().get("duck", {})
	_pelea *= exp(-delta)
	var k := clampf(_pelea / maxf(1.0, float(dk.get("lleno_golpes", 6.0))), 0.0, 1.0)
	var meta := float(dk.get("duck_db", -7.0)) * k
	var tau := float(dk.get("ataque_s", 0.4)) if meta < _duck else float(dk.get("vuelta_s", 2.5))
	_duck = lerpf(_duck, meta, clampf(delta / maxf(0.05, tau), 0.0, 1.0))
	var buses: Dictionary = _mezcla().get("buses", {})
	# --- proceso/113 --- el realce: lo importante (alarma, edad, alertas) baja un momento lo demás
	var rc: Dictionary = _mezcla().get("realce", {})
	var r_meta := _realce_k if _clock < _realce_hasta else 0.0
	var r_tau := float(rc.get("ataque_s", 0.06)) if r_meta > _realce else float(rc.get("vuelta_s", 1.2))
	_realce = lerpf(_realce, r_meta, clampf(delta / maxf(0.02, r_tau), 0.0, 1.0))
	var im := AudioServer.get_bus_index("Musica")
	if im >= 0:
		AudioServer.set_bus_volume_db(im, float(buses.get("Musica", 0.0)) + _duck + _realce * float(rc.get("musica_db", -9.0)))
	var ia := AudioServer.get_bus_index("Ambiente")
	if ia >= 0:
		var amb := float(dk.get("ambiente_db", -4.0)) * (_duck / minf(-0.01, float(dk.get("duck_db", -7.0))))
		AudioServer.set_bus_volume_db(ia, float(buses.get("Ambiente", 0.0)) + amb + _realce * float(rc.get("ambiente_db", -8.0)))
	var ie := AudioServer.get_bus_index("Efectos")
	if ie >= 0:
		AudioServer.set_bus_volume_db(ie, float(buses.get("Efectos", 0.0)) + _fx_offset + _realce * float(rc.get("efectos_db", -6.0)))


## --- proceso/113 --- Realce de un aviso importante (`tipo` en mezcla.realce.por: fanfarria, alarma,
## alerta, edad, campana): música, ambiente y mundo bajan un momento para que se oiga.
var _realce := 0.0
var _realce_k := 0.0
var _realce_hasta := -1.0
## Cuántas veces se pidió el realce (las pruebas lo leen).
var realce_cuenta := 0


func resaltar(tipo: String) -> void:
	var rc: Dictionary = _mezcla().get("realce", {})
	var k := float((rc.get("por", {}) as Dictionary).get(tipo, 0.0))
	if k <= 0.0 or not bool(rc.get("activo", true)):
		return
	_realce_k = maxf(k, _realce_k if _clock < _realce_hasta else 0.0)
	_realce_hasta = _clock + float(rc.get("dura_s", 1.4))
	realce_cuenta += 1


## Cuánto está realzado ahora (0 a 1; las pruebas lo leen).
func realce() -> float:
	return _realce


## Cuánto está bajada la música por la pelea, en dB (las pruebas lo leen).
func duck_db() -> float:
	return _duck


## Bucles de trabajo: donde trabajan tus aldeanos cerca de la cámara, el ruido de ese trabajo, más
## fuerte cuantos más son. Devuelve false si no hay bucles (vuelven los golpes sueltos de antes).
func _trabajo(delta: float, libre := true) -> bool:
	var td: Dictionary = _vc().get("sonido", {}).get("trabajo", {})
	if td.is_empty() or _bucles.is_empty():
		return false
	_bucle_t -= delta
	if _bucle_t <= 0.0 and libre:
		_bucle_t = float(td.get("cada_s", 0.25))
		var n := {}
		var suma := {}
		var por_rec: Dictionary = td.get("recurso", {})
		for e in sim.actives:
			if e.owner != local or not e.anchored or e.fn != "civil":
				continue
			var k := ""
			if e.order == SimEntity.Order.BUILD:
				k = "martillo"
			elif e.order == SimEntity.Order.GATHER:
				k = str(por_rec.get(e.gather_kind, ""))
			if k == "" or not _bucles.has(k):
				continue
			var p := WorldView.to_world(e.x, e.y)
			if _atenuar(p) == null:
				continue
			n[k] = int(n.get(k, 0)) + 1
			suma[k] = (suma.get(k, Vector3.ZERO) as Vector3) + p
		var lleno := maxf(1.0, float(td.get("lleno_con", 6)))
		for k: String in _bucles:
			var b: Dictionary = _bucles[k]
			var c := int(n.get(k, 0))
			if c == 0:
				b["meta"] = -80.0
				continue
			var centro: Vector3 = (suma[k] as Vector3) / float(c)
			b["pos"] = centro
			var at: Variant = _atenuar(centro)
			b["meta"] = float((td.get(k, {}) as Dictionary).get("db", -16.0)) + linear_to_db(clampf(float(c) / lleno, 0.2, 1.0)) + (float(at) if at != null else -40.0)
	var fund := maxf(0.05, float(td.get("fundido_s", 0.6)))
	var alguno := false
	for k: String in _bucles:
		var b: Dictionary = _bucles[k]
		var w: AudioStreamPlayer3D = b["p"]
		if w.stream == null:
			var path := str((td.get(k, {}) as Dictionary).get("archivo", ""))
			var st := _stream(path) if path != "" else null
			if st == null:
				continue
			if st is AudioStreamOggVorbis:
				(st as AudioStreamOggVorbis).loop = true
			w.stream = st
		alguno = true
		b["db"] = lerpf(float(b["db"]), float(b["meta"]), clampf(delta / fund, 0.0, 1.0))
		w.volume_db = float(b["db"])
		w.position = w.position.lerp(b["pos"], clampf(delta * 2.0, 0.0, 1.0))
		if float(b["db"]) > -60.0 and not w.playing and not _mudo:
			w.play(_rng.randf_range(0.0, 5.0))
		elif float(b["db"]) <= -60.0 and float(b["meta"]) <= -60.0 and w.playing:
			w.stop()
	return alguno


## Volumen de un bucle de trabajo ahora, en dB (las pruebas lo leen).
func bucle_db(k: String) -> float:
	return float(_bucles.get(k, {}).get("db", -80.0))
# --- fin proceso 72 ---


## --- grabado (proceso/93-materiales-y-sonido) --- Sonidos grabados (CC0 y CC BY, assets/CREDITOS.md):
## el esfuerzo de los que pelean (resoplidos y quejidos, sin palabras), el gentío de la pelea en bucle
## y un grito de carga sin palabras cuando empieza, el galope de la caballería que se mueve, relinchos
## y el barrito del elefante. Ningún grito de guerra de un pueblo: la identidad de cada pueblo está en
## sus instrumentos (proceso/24, 4g y 4h) y, más adelante, en hablantes de verdad (C-126).
## Un golpe o un tiro a la vista y cerca de la cámara: suma al pulso de la pelea y, a veces, esfuerzo.
func _cerca(pos: Vector3, peso: float, sd: Variant) -> void:
	if _atenuar(pos) == null:
		return
	_pelea_cerca += peso
	if sd == null:
		return
	var es: Dictionary = (sd as Dictionary).get("esfuerzo", {})
	var fs: Array = es.get("archivos", [])
	if not fs.is_empty() and _rng.randf() < float(es.get("prob", 0.12)):
		_mundo(fs[_rng.randi() % fs.size()], pos, float(es.get("db", -16.0)), "esfuerzo", _prio("esfuerzo"))


func _grabado(delta: float, libre := true) -> void:
	var sd: Dictionary = _vc().get("sonido", {})
	var pc: Dictionary = sd.get("pelea", {})
	if cam == null or pc.is_empty():
		return
	var foco := Vector3(cam.focus.x, 0.0, cam.focus.z)
	_pelea_cerca *= exp(-delta * float(pc.get("decae", 0.7)))
	var k := clampf(_pelea_cerca / maxf(1.0, float(pc.get("lleno", 8.0))), 0.0, 1.0)
	var pe: Dictionary = _extra.get("pelea", {})
	if not pe.is_empty():
		pe["pos"] = foco
		pe["meta"] = float(pc.get("db", -14.0)) + linear_to_db(k) if k > 0.04 else -80.0
	# El grito de carga: cuando la pelea a la vista arranca (sube de casi nada a fuerte).
	var ca: Dictionary = sd.get("carga", {})
	var cf: Array = ca.get("archivos", [])
	if not cf.is_empty() and _pelea_k < 0.2 and k >= float(ca.get("umbral", 0.45)) and _clock - _carga_t > float(ca.get("cada_s", 25.0)):
		_carga_t = _clock
		_mundo(cf[_rng.randi() % cf.size()], foco, float(ca.get("db", -12.0)), "carga", _prio("carga"))
	_pelea_k = lerpf(_pelea_k, k, clampf(delta * 0.5, 0.0, 1.0))
	_animales(delta, sd, libre)
	# Los dos bucles: fundido hacia su meta, como los de trabajo.
	for nombre: String in _extra:
		var b: Dictionary = _extra[nombre]
		var w: AudioStreamPlayer3D = b["p"]
		var cfg_b: Dictionary = pc if nombre == "pelea" else sd.get("galope", {})
		if w.stream == null:
			var path := str(cfg_b.get("archivo", ""))
			var st := _stream(path) if path != "" else null
			if st == null:
				continue
			if st is AudioStreamOggVorbis:
				(st as AudioStreamOggVorbis).loop = true
			w.stream = st
		var fund := maxf(0.05, float(cfg_b.get("fundido_s", 0.8)))
		b["db"] = lerpf(float(b["db"]), float(b["meta"]), clampf(delta / fund, 0.0, 1.0))
		w.volume_db = float(b["db"])
		w.position = w.position.lerp(b["pos"], clampf(delta * 2.0, 0.0, 1.0))
		if float(b["db"]) > -60.0 and not w.playing and not _mudo:
			w.play(_rng.randf_range(0.0, 4.0))
		elif float(b["db"]) <= -60.0 and float(b["meta"]) <= -60.0 and w.playing:
			w.stop()


## Caballería y elefantes que se mueven a la vista cerca de la cámara (los propios, o los ajenos que
## se ven: nada detrás de la niebla): galope en bucle, relinchos y barritos sueltos.
func _animales(delta: float, sd: Dictionary, libre := true) -> void:
	var ga: Dictionary = sd.get("galope", {})
	if ga.is_empty() or sim == null:
		return
	_anim_t -= delta
	if _anim_t > 0.0 or not libre:
		return
	var cada := float(ga.get("cada_s", 0.3))
	_anim_t = cada
	var n := 0
	var suma := Vector3.ZERO
	var elefantes: Array[Vector3] = []
	var caballos: Array[Vector3] = []
	var vistos := {}
	for e in sim.actives:
		if e.cat != SimEntity.Cat.UNIT or not (e.def.get("montado", false) or e.def.get("elefante", false)):
			continue
		if e.owner != local and not sim.fog.is_visible(local, e):
			continue
		var p := WorldView.to_world(e.x, e.y)
		if _atenuar(p) == null:
			continue
		var ahora := Vector2i(e.x, e.y)
		var antes: Variant = _anim_pos.get(e.id)
		vistos[e.id] = ahora
		var se_mueve := antes != null and (antes as Vector2i).distance_to(ahora) > float(ga.get("umbral_mov", 60))
		if e.def.get("elefante", false):
			if se_mueve or e.order == SimEntity.Order.ATTACK:
				elefantes.append(p)
			continue
		if se_mueve:
			n += 1
			suma += p
			caballos.append(p)
	_anim_pos = vistos
	var g: Dictionary = _extra.get("galope", {})
	if not g.is_empty():
		if n == 0:
			g["meta"] = -80.0
		else:
			var centro := suma / float(n)
			g["pos"] = centro
			var at: Variant = _atenuar(centro)
			g["meta"] = float(ga.get("db", -14.0)) + linear_to_db(clampf(float(n) / maxf(1.0, float(ga.get("lleno_con", 6))), 0.25, 1.0)) + (float(at) if at != null else -40.0)
	for par: Array in [["relincho", caballos], ["barrito", elefantes]]:
		var rc: Dictionary = sd.get(par[0], {})
		var fs: Array = rc.get("archivos", [])
		var donde: Array = par[1]
		if fs.is_empty() or donde.is_empty():
			continue
		if _rng.randf() < float(rc.get("prob_s", 0.05)) * cada * minf(float(donde.size()), 4.0):
			_mundo(fs[_rng.randi() % fs.size()], donde[_rng.randi() % donde.size()], float(rc.get("db", -14.0)), par[0], _prio(par[0]))


## Volumen de un bucle grabado ahora (pelea, galope), en dB (las pruebas lo leen).
func extra_db(k: String) -> float:
	return float(_extra.get(k, {}).get("db", -80.0))
# --- fin grabado ---


func music(mood: String) -> void:
	if mood != _mood:
		_mood = mood
		_play_music(mood, false)


func _play_music(mood: String, _again: bool) -> void:
	var entry: Variant = MUSIC.get(mood, "")
	var pool: Array = [entry] if entry is String else (entry as Array).duplicate()
	if sim != null and mood != "menu" and local < sim.players.size():
		var own: Array = _civ_music(sim.players[local]["civ"], mood)
		if not own.is_empty():
			# La del pueblo suena el doble que la general.
			pool = own + own + pool
	if pool.size() > 1:
		pool.erase(_last_track)
	var path: String = pool[_rng.randi() % pool.size()]
	_last_track = path
	var s := _stream(path)
	if s == null:
		return
	_music.stream = s
	_music.play()


func ambient(on: bool) -> void:
	if on and not _ambient.playing and not _mudo:
		# --- grabado (proceso/93) --- el ambiente del bioma (data/audio.json → ambiente): viento en los
		# Andes, pájaros del monte, la sabana, las ranas del arrozal; si falta, los pájaros de siempre.
		var am: Dictionary = cfg().get("ambiente", {})
		var par: Array = (am.get("por_terreno", {}) as Dictionary).get(sim.terrain if sim != null else "", am.get("defecto", ["ambiente/ambiente_pajaros_loop.ogg", -20.0]))
		var st := _stream(str(par[0]))
		var db := float(par[1])
		if st == null:
			st = _stream("ambiente/ambiente_pajaros_loop.ogg")
			db = -20.0
		if st is AudioStreamOggVorbis:
			(st as AudioStreamOggVorbis).loop = true
		_ambient.stream = st
		_ambient.volume_db = db
		_ambient.play()
	elif not on:
		_ambient.stop()


func on_events(events: Array) -> void:
	if sim == null:
		return
	for ev in events:
		var pid: int = ev.get("player", -2)
		match ev["t"]:
			"hit":
				var a: SimEntity = sim.by_id.get(ev["a"])
				var b: SimEntity = sim.by_id.get(ev["b"])
				if a == null or b == null:
					continue
				if _vista != null: # --- proceso 72 --- lo que se oye lo avisa la vista (por material y clase)
					if a.owner == local or b.owner == local:
						_combat_until = _clock + 12.0
					continue
				if ev.get("area", false): # --- esport 1a --- golpe del tiro que llegó
					world("impacto", b.x, b.y, -12.0)
				elif ev["ranged"]:
					world("arco" if a.is_building() or a.def.get("funcion", "") == "distancia" and not a.type.contains("hond") else "honda", a.x, a.y, -14.0)
					world("impacto", b.x, b.y, -16.0)
				elif a.def.get("solo_edificios", false):
					world("ariete", b.x, b.y, -6.0)
				else:
					world("golpe", b.x, b.y, -12.0)
				if b.is_building() and _rng.randf() < 0.15:
					world("dano_edificio", b.x, b.y, -14.0)
				if a.owner == local or b.owner == local:
					_combat_until = _clock + 12.0
			"tiro": # --- esport 1a --- sale el tiro del asedio de área
				var sa: SimEntity = sim.by_id.get(ev["a"])
				if sa != null and _vista == null: # --- proceso 72 --- con vista, suena desde ella
					world("honda", sa.x, sa.y, -10.0)
			"died":
				if _vista != null: # --- proceso 72 --- la muerte y el derrumbe, desde la vista (si se ven)
					continue
				if ev.get("cat", -1) == SimEntity.Cat.BUILDING:
					world("derrumbe", ev["x"], ev["y"], -2.0)
				elif ev.get("cat", -1) == SimEntity.Cat.UNIT:
					world("muerte", ev["x"], ev["y"], -12.0)
			"built":
				var e: SimEntity = sim.by_id.get(ev["id"])
				if e != null and e.owner == local:
					world("terminado", e.x, e.y, -6.0)
			"age":
				if pid != local:
					ui("edad", -14.0)
				elif not civ_sfx("fanfarria"):
					ui("edad", -4.0)
			"tech":
				if pid == local:
					ui("tech")
			"alert":
				if pid == local:
					# --- regresión alarma (proceso/51) --- la alarma propia del pueblo suena siempre al
					# empezar un ataque (el freno de 15 s de "alert" y su min_s la espacian); las alertas
					# por zona solo reemplazan la genérica, no la del pueblo.
					if not civ_sfx("alarma") and not _alertas_por_zona(): # --- fluidez 4 ---
						ui("alerta", -8.0)
					_combat_until = _clock + 20.0
			"trained":
				if pid == local:
					civ_sfx("entrenado")
					_jugo_mundo("aparece", ev.get("id", -1)) # --- proceso/113 --- sale: tela y un paso
			"deposit": # --- proceso/113 --- la entrega, muy baja y espaciada
				_jugo_mundo("entrega", ev.get("id", -1))
			"alarm":
				if pid == local:
					ui("campana", -4.0)
			"notify":
				if pid == local and String(ev.get("msg", "")).begins_with("Recursos"):
					ui("error", -10.0)
			"objetivo":
				ui("objetivo", -6.0)
			"mision":
				ui("edad", -2.0)
			# --- paso 7 --- La maravilla: la propia suena con la fanfarria del pueblo (sintetizada y
			# revisada, sin instrumentos sagrados: proceso/24, 4h); la del rival, con la alerta.
			"maravilla":
				if pid == local:
					if not civ_sfx("fanfarria"):
						ui("edad", -4.0)
				else:
					ui("alerta", -4.0)
			"maravilla_obra":
				if pid != local:
					ui("alerta", -8.0)
			"maravilla_cae":
				ui("edad", -6.0)


## --- proceso/113 --- Un sonido corto del jugo (data/vista_combate.json → jugo.<tipo>.sonido) donde
## está la entidad `id` del jugador local, con su espera (min_s) y su clase de voz (tope y prioridad).
var _jugo_next := {}


func _jugo_mundo(tipo: String, id: Variant) -> void:
	if _vista == null or sim == null:
		return
	var e: SimEntity = sim.by_id.get(int(id))
	if e == null or e.owner != local:
		return
	var js: Dictionary = (_vc().get("jugo", {}).get(tipo, {}) as Dictionary).get("sonido", {})
	var fs: Array = js.get("archivos", [])
	if fs.is_empty() or _clock < float(_jugo_next.get(tipo, -1.0)):
		return
	_jugo_next[tipo] = _clock + float(js.get("min_s", 0.2))
	_mundo(fs[_rng.randi() % fs.size()], WorldView.to_world(e.x, e.y), float(js.get("db", -14.0)), tipo, _prio(tipo))


## Ruido de trabajo: aldeanos cerca de la cámara talando, picando, recolectando o construyendo.
func _process(delta: float) -> void:
	# --- proceso/98 (segunda parte) --- cada cuadro, también con el hilo corriendo: el oyente, la
	# mezcla y el fundido de los bucles no leen la simulación; las pasadas por las entidades (los
	# bucles de trabajo, los animales, los golpes sueltos) esperan al primer cuadro con la
	# simulación quieta, con sus relojes al día.
	_clock += delta
	if sim == null:
		return
	var libre := SimHilo.libre()
	if _mood != "menu" and libre: # (la música del pueblo lee la simulación al cambiar)
		music("combate" if _clock < _combat_until else "paz")
	# --- proceso 72 ---
	_mover_oyente()
	_mezclar(delta)
	_grabado(delta, libre) # --- grabado (proceso/93) ---
	if _trabajo(delta, libre):
		return
	# --- fin proceso 72 ---
	_work_t -= delta
	if _work_t > 0.0 or not libre:
		return
	_work_t = 0.35
	var tries := 0
	for e in sim.actives:
		if tries >= 2:
			break
		if e.owner != local or not e.anchored or e.fn != "civil" or _rng.randf() > 0.08:
			continue
		var kind := ""
		if e.order == SimEntity.Order.BUILD:
			kind = "martillo"
		elif e.order == SimEntity.Order.GATHER:
			kind = {"madera": "hacha", "piedra": "pico", "riqueza": "pico", "alimento": "arbusto"}.get(e.gather_kind, "")
		if kind != "":
			world(kind, e.x, e.y, -16.0)
			tries += 1

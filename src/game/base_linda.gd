class_name BaseLinda
extends RefCounted
## La base linda (frente 7 de fluidez, proceso/30-fluidez/08-base-linda.md). Solo vista: lee la
## simulación y nunca la toca. Números en data/arte_base.json.
##   · sendas de tierra por donde más se camina, que se borran sin uso (mapa de tránsito en el
##     suelo; proceso/115, data/ambiente.json → sendas);
##   · pilas de recurso junto a lo que recibe depósitos, según lo guardado ahí;
##   · granjas que cambian con el cultivo (brote, verde, espiga, maduro; barbecho sin trabajar);
##   · tocones de los árboles talados;
##   · estandartes: si cambia la opción, se rehacen los edificios;
##   · modo foto: una tecla (Opciones → Teclas, «modo_foto») oculta la interfaz.

var view: WorldView
var sim: Sim
var cfg: Dictionary
var us := 0 # tiempo acumulado (µs) en render, para medir

# Tierra pisada
var _transito := PackedInt32Array()
var _pintado := PackedByteArray() # escalón de senda ya pintado (de 0 a 32)
var _activos := {} # --- proceso 115 --- píxel -> true: los que tienen tránsito (para que decaiga)
var _t_decae := 0
var _sendas := {}
var _res := 0
var _ultimo := {} # id -> índice del píxel del último muestreo
var _t_pisada := 0
var _t_subir := 0.0
var _sucio := false

# Pilas
var _guardado := {} # id del depósito -> {recurso: cantidad}
var _pilas := {} # id del depósito -> {recurso: MeshInstance3D}
var _niveles := {} # id del depósito -> {recurso: nivel}
var _t_pilas := 0

# Granjas
var _cultivo := {} # id -> [MeshInstance3D, ms trabajados, etapa dibujada]
var _t_granjas := 0
var _granjas: Array[int] = []
var _frente := {} # --- proceso 109 --- id de la granja -> orden de cosecha (o -1)
var _t_lista := 0
var _mats := {} # color -> material

# Tocones
var _tocones: MultiMesh
var _n_tocones := 0

# Estandartes y modo foto
var _modo_banderas := ""
var _t_banderas := 0.0
var _foto := false


func setup(v: WorldView) -> void:
	view = v
	sim = v.sim
	cfg = CivMeshes.base_cfg()
	_res = sim.map.n * WorldView.SPLAT_RES
	_transito.resize(_res * _res)
	_pintado.resize(_res * _res)
	_sendas = Ambiente.of(sim.skin).get("sendas", {})
	_modo_banderas = CivMeshes.banderas_modo()
	var tc: Dictionary = cfg.get("tocones", {})
	_tocones = MultiMesh.new()
	_tocones.transform_format = MultiMesh.TRANSFORM_3D
	_tocones.mesh = CivMeshes.tocon()
	_tocones.instance_count = int(tc.get("cuantos_max", 3000))
	_tocones.visible_instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = _tocones
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	view.add_child(mmi)


func _ms() -> int:
	return sim.tick * sim.tick_ms


# ---------------------------------------------------------------- Eventos

## Depósito de un aldeano: se suma a lo guardado en el depósito al que volvió (e.aux).
func deposito(ev: Dictionary) -> void:
	var u: SimEntity = sim.by_id.get(ev["id"])
	if u == null:
		return
	var d: SimEntity = sim.by_id.get(u.aux)
	if d == null or not d.is_building():
		return
	var res := str(ev["res"])
	var g: Dictionary = _guardado.get(d.id, {})
	g[res] = float(g.get(res, 0.0)) + float(ev["n"])
	_guardado[d.id] = g


## Árbol talado: queda el tocón donde estaba (los más viejos se reusan al llegar al tope).
func tocon(t: Transform3D) -> void:
	var i := _n_tocones % _tocones.instance_count
	var y := t.basis.get_rotation_quaternion().get_euler().y
	_tocones.set_instance_transform(i, Transform3D(Basis(Vector3.UP, y), t.origin))
	_n_tocones += 1
	_tocones.visible_instance_count = mini(_n_tocones, _tocones.instance_count)


## Edificio que se fue: se olvidan sus pilas y su cultivo.
func olvidar(id: int) -> void:
	_guardado.erase(id)
	_pilas.erase(id)
	_niveles.erase(id)
	_cultivo.erase(id)
	_frente.erase(id)
	_ultimo.erase(id)


## El suelo de un campo cambió (proceso/64): el cultivo se vuelve a armar sobre el suelo nuevo.
func rehacer_cultivo(id: int) -> void:
	var c: Array = _cultivo.get(id, [])
	if not c.is_empty() and is_instance_valid(c[0]):
		(c[0] as Node).queue_free()
	_cultivo.erase(id)


# ---------------------------------------------------------------- Cada cuadro

func render(delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	var ms := _ms()
	var pc := _sendas # --- proceso 115 --- (antes arte_base.json → pisada)
	var paso := int(pc.get("muestreo_ms", 300))
	if ms - _t_pisada >= paso:
		_pisar(mini(4 * paso, ms - _t_pisada) * 1.0 / paso, pc)
		_t_pisada = ms
	var dpaso := int(pc.get("decae_ms", 4000))
	if ms - _t_decae >= dpaso:
		_decaer(mini(8 * dpaso, ms - _t_decae) * 1.0 / dpaso, pc)
		_t_decae = ms
	_t_subir += delta
	if _sucio and _t_subir * 1000.0 >= float(pc.get("subir_ms", 2000)):
		_t_subir = 0.0
		_sucio = false
		view._splat_tex.update(view._splat_img)
	var pl: Dictionary = cfg.get("pilas", {})
	if ms - _t_pilas >= int(pl.get("revisar_ms", 1000)):
		_revisar_pilas(ms - _t_pilas, pl)
		_t_pilas = ms
	var gr: Dictionary = cfg.get("granjas", {})
	if ms - _t_granjas >= int(gr.get("revisar_ms", 500)):
		_revisar_granjas(ms - _t_granjas, gr)
		_t_granjas = ms
	_t_banderas += delta
	if _t_banderas >= 0.5:
		_t_banderas = 0.0
		var m := CivMeshes.banderas_modo()
		if m != _modo_banderas:
			_modo_banderas = m
			for v: Dictionary in view.visuals.values():
				if v["kind"] == "building":
					v["look"] = "" # _render_building lo rehace con el estandarte nuevo
	us += Time.get_ticks_usec() - t0


# ---------------------------------------------------------------- Tierra pisada

## Suma tránsito en el píxel de cada unidad visible que se movió desde el muestreo anterior (los
## aldeanos al 100 %, el resto a militar_pct), y una parte en los ocho vecinos: el ancho mínimo de
## la senda. `k`: cuántos muestreos representa (con el juego rápido pasan varios entre cuadro y
## cuadro). Barato: todo en arreglos empaquetados; la imagen (canal A del splat) se toca solo cuando
## un píxel cambia de escalón (1/32) y se sube a la placa cada subir_ms. Solo vista (proceso/115).
func _pisar(k: float, pc: Dictionary) -> void:
	var img: Image = view._splat_img
	if img == null:
		return
	var suma_a := int(float(pc.get("por_paso", 10)) * k)
	var suma_m := suma_a * int(pc.get("militar_pct", 30)) / 100
	var vpct := int(pc.get("vecino_pct", 45))
	var tope := int(float(pc.get("lleno", 520)) * float(pc.get("tope_pct", 160)) / 100.0)
	var res := _res
	var sr := WorldView.SPLAT_RES
	for e in sim.actives:
		if not e.is_unit():
			continue
		var suma := suma_a if e.def.has("tasa") else suma_m
		if suma <= 0:
			continue
		var px := e.x * sr / 1000
		var py := e.y * sr / 1000
		var i := py * res + px
		var prev: int = _ultimo.get(e.id, -1)
		if prev == i:
			continue
		_ultimo[e.id] = i
		if prev < 0 or px <= 0 or py <= 0 or px >= res - 1 or py >= res - 1:
			continue
		if (e.owner != view.local and view.fog_state(e) != 2) or sim.map.is_water(e.x / 1000, e.y / 1000):
			continue
		var vec := suma * vpct / 100
		for j in 9:
			var d: Vector2i = _VEC[j]
			var q: int = i + d.y * res + d.x
			var t := mini(tope, _transito[q] + (suma if j == 0 else (vec if j < 5 else vec / 2)))
			_transito[q] = t
			_activos[q] = true
			_pintar(img, q, t, pc)


const _VEC := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]


## El escalón de senda del píxel `q` con tránsito `t` (sube y baja).
func _pintar(img: Image, q: int, t: int, pc: Dictionary) -> void:
	var umbral := int(pc.get("umbral", 50))
	var lleno := maxi(umbral + 1, int(pc.get("lleno", 520)))
	var lv := 0 if t <= umbral else mini(32, 32 * (t - umbral) / (lleno - umbral))
	if lv == _pintado[q]:
		return
	_pintado[q] = lv
	var c := img.get_pixel(q % _res, q / _res)
	c.a = float(lv) / 32.0
	img.set_pixel(q % _res, q / _res, c)
	_sucio = true


## Lo que no se pisa se borra de a poco: cada decae_ms el tránsito pierde decae_pct (`k` pasos).
func _decaer(k: float, pc: Dictionary) -> void:
	var img: Image = view._splat_img
	if img == null or _activos.is_empty():
		return
	var f := pow(1.0 - float(pc.get("decae_pct", 4)) / 100.0, k)
	for q: int in _activos.keys():
		var t := int(float(_transito[q]) * f)
		if t < 2:
			t = 0
			_activos.erase(q)
		_transito[q] = t
		_pintar(img, q, t, pc)


# ---------------------------------------------------------------- Pilas

func _revisar_pilas(dt: int, pl: Dictionary) -> void:
	var gasto := pow(1.0 - float(pl.get("consumo_pct_min", 20)) / 100.0, float(dt) / 60000.0)
	var niveles: Array = pl.get("niveles", [40, 150, 400, 900])
	var escalas: Array = pl.get("escala_pct", [55, 75, 92, 110])
	for id: int in _guardado.keys():
		var d: SimEntity = sim.by_id.get(id)
		var v: Dictionary = view.visuals.get(id, {})
		if d == null or not d.alive or v.is_empty():
			olvidar(id)
			continue
		var g: Dictionary = _guardado[id]
		var nv: Dictionary = _niveles.get(id, {})
		for res: String in g:
			g[res] = float(g[res]) * gasto
			var lv := 0
			for j in niveles.size():
				if float(g[res]) >= float(niveles[j]):
					lv = j + 1
			if lv == int(nv.get(res, 0)):
				continue
			nv[res] = lv
			_dibujar_pila(d, v, res, lv, escalas, pl)
		_niveles[id] = nv


## Lugar de cada recurso: a lo largo del frente (-x, -z: el lado que da a la cámara).
const ORDEN_PILAS := ["madera", "piedra", "riqueza", "alimento"]


func _dibujar_pila(d: SimEntity, v: Dictionary, res: String, lv: int, escalas: Array, pl: Dictionary) -> void:
	var ps: Dictionary = _pilas.get(d.id, {})
	var mi: MeshInstance3D = ps.get(res)
	if mi == null or not is_instance_valid(mi):
		var mesh := CivMeshes.pila(res)
		if mesh == null:
			return
		mi = MeshInstance3D.new()
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var slot := maxi(0, ORDEN_PILAS.find(res))
		var hw := d.w / 2.0
		var hh := d.h / 2.0
		# Dos por lado: las dos primeras sobre el borde -z, las otras sobre el -x.
		var along := -0.45 + (slot % 2) * 0.9
		mi.position = Vector3(along * hw, 0.0, -hh + 0.05) if slot < 2 else Vector3(-hw + 0.05, 0.0, along * hh)
		mi.rotation.y = float((d.id * 37 + slot * 53) % 360) * PI / 180.0
		(v["node"] as Node3D).add_child(mi)
		ps[res] = mi
		_pilas[d.id] = ps
	mi.visible = lv > 0
	if lv > 0:
		var k := float(escalas[clampi(lv - 1, 0, escalas.size() - 1)]) / 100.0
		if CivMeshes._is_center(d.type, d.def):
			k *= float(pl.get("centro_pct", 80)) / 100.0
		mi.scale = Vector3.ONE * k


# ---------------------------------------------------------------- Granjas

func _revisar_granjas(dt: int, gr: Dictionary) -> void:
	if Granjas.usar(): # --- proceso 109 --- el campo común con etapas atadas al alimento
		_revisar_granjas_109(dt)
		return
	var ciclo := maxi(1, int(gr.get("ciclo_s", 90)) * 1000)
	var altos: Array = gr.get("alto_pct", [25, 60, 90, 100])
	var colores: Array = gr.get("color", ["8fbf5a", "5f9a3a", "a7a845", "d1a948"])
	# La lista de granjas se rehace cada tanto (recorrer todo lo dibujado es lo caro).
	_t_lista -= dt
	if _t_lista <= 0:
		_t_lista = 5000
		_granjas.clear()
		for e in sim.actives:
			if e.is_building() and e.def.has("fuente"): # --- proceso 64 --- también los andenes
				_granjas.append(e.id)
	for id: int in _granjas:
		var v: Dictionary = view.visuals.get(id, {})
		var e: SimEntity = sim.by_id.get(id)
		if v.is_empty() or e == null or not e.alive:
			continue
		var c: Array = _cultivo.get(id, [])
		if c.is_empty():
			if not e.built:
				continue
			var mi := MeshInstance3D.new()
			# --- proceso 64 --- matas del cultivo del pueblo, cada una sobre su suelo (Piezas.cultivo)
			mi.mesh = view.cultivo_de(e)
			mi.material_override = Piezas.mat_cultivo()
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			(v["node"] as Node3D).add_child(mi)
			c = [mi, 0, -2]
			_cultivo[id] = c
		var f: SimEntity = sim.by_id.get(e.farmer) if e.farmer >= 0 else null
		var trabajada: bool = f != null and f.alive and f.target == e.id
		var etapa := -1
		var alto := float(gr.get("barbecho_alto_pct", 18)) / 100.0
		if trabajada:
			c[1] = int(c[1]) + dt
			var fase := float(int(c[1]) % ciclo) / float(ciclo) * altos.size()
			etapa = mini(int(fase), altos.size() - 1)
			# Crece parejo dentro de la etapa, hasta el alto de la siguiente.
			var a0 := float(altos[etapa]) / 100.0
			var a1 := float(altos[mini(etapa + 1, altos.size() - 1)]) / 100.0
			alto = 0.22 * lerpf(a0, a1, fase - etapa)
		else:
			alto *= 0.22
		var mi2: MeshInstance3D = c[0]
		# El alto va al shader (cultivo.gdshader): la base de cada mata queda en su suelo.
		mi2.set_instance_shader_parameter("alto", maxf(0.01, alto / 0.22))
		if etapa != int(c[2]):
			c[2] = etapa
			mi2.set_instance_shader_parameter("tinte", Color(str(colores[etapa]) if etapa >= 0 else str(gr.get("barbecho_color", "9a8a5a"))))
			mi2.set_instance_shader_parameter("flor", 1.0 if etapa >= 2 else 0.0)


## --- proceso 109 --- Etapas de las granjas (data/arte_granjas.json → etapas): en los campos que
## se agotan (cantidad) por lo que queda; en los infinitos por el ciclo trabajado (lo cosechado).
## La etapa va por instancia a las matas (Granjas.cultivo) y al suelo (la canopia de lejos).
## Guarda el frente de la cosecha para la vista (el aldeano trabaja entre los surcos).
func _revisar_granjas_109(dt: int) -> void:
	var et: Dictionary = Granjas.cfg().get("etapas", {})
	var ciclo := maxi(1, int(et.get("ciclo_s", 90)) * 1000)
	var seco_ms := maxf(1.0, float(et.get("seco_s", 25)) * 1000.0)
	var seco_max := float(et.get("seco_pct", 55)) / 100.0
	_t_lista -= dt
	if _t_lista <= 0:
		_t_lista = 5000
		_granjas.clear()
		for e in sim.actives:
			if e.is_building() and e.def.has("fuente"):
				_granjas.append(e.id)
	for id: int in _granjas:
		var v: Dictionary = view.visuals.get(id, {})
		var e: SimEntity = sim.by_id.get(id)
		if v.is_empty() or e == null or not e.alive:
			continue
		# c: [matas, ms trabajados, ms sin trabajar, firma dibujada]
		var c: Array = _cultivo.get(id, [])
		if c.is_empty():
			if not e.built:
				continue
			var mi := view.granja_cultivo(e)
			(v["node"] as Node3D).add_child(mi)
			c = [mi, 0, 0, ""]
			_cultivo[id] = c
		var f: SimEntity = sim.by_id.get(e.farmer) if e.farmer >= 0 else null
		var trabajada: bool = f != null and f.alive and f.target == e.id
		if trabajada:
			c[1] = int(c[1]) + dt
			c[2] = 0
		else:
			c[2] = int(c[2]) + dt
		var u := 0.0
		var cant := int(e.def.get("cantidad", 0))
		if cant > 0:
			u = 1.0 - float(e.amount) / float(cant)
		else:
			u = float(int(c[1]) % ciclo) / float(ciclo)
		var st := Granjas.estado(u)
		var seco := seco_max * clampf(float(c[2]) / seco_ms, 0.0, 1.0) if int(c[1]) > 0 or cant > 0 else 0.0
		# Por dónde anda el que la trabaja: recorre las hileras mientras crece (carpe) y otra vez
		# al cosechar, detrás del frente de la cosecha.
		var md := float(et.get("madura", 0.55))
		_frente[id] = (u / md if u < md else (u - md) / maxf(0.01, 1.0 - md)) if trabajada else -1.0
		var firma := "%.3f|%.3f|%.3f|%.2f" % [st[0], st[1], st[2], seco]
		if firma == String(c[3]):
			continue
		c[3] = firma
		var geos: Array = [c[0], v.get("campo")]
		if is_instance_valid(c[0]) and c[0] is Node:
			geos.append_array((c[0] as Node).get_children()) # --- proceso 120 --- la malla de cerca
		for g: Variant in geos:
			if g is GeometryInstance3D and is_instance_valid(g):
				var gi := g as GeometryInstance3D
				gi.set_instance_shader_parameter("crece", float(st[0]))
				gi.set_instance_shader_parameter("madura", float(st[1]))
				gi.set_instance_shader_parameter("cosecha", float(st[2]))
				gi.set_instance_shader_parameter("seco", seco)


## --- proceso 109 --- Orden de cosecha (0..1) de la granja `id` si alguien la está cosechando;
## -1 si no (la vista deja al aldeano donde lo puso la simulación).
func frente_cosecha(id: int) -> float:
	return float(_frente.get(id, -1.0))


func _mat(hex: String) -> StandardMaterial3D:
	if not _mats.has(hex):
		_mats[hex] = Meshes.mat(Color(hex), 0.95)
	return _mats[hex]


# ---------------------------------------------------------------- Modo foto

## Oculta o muestra la interfaz (no en el menú de inicio). Devuelve si quedó en modo foto.
func alternar_foto() -> bool:
	var main := view.get_parent()
	if main == null or bool(main.get("_menu_mode")):
		return false
	var hud: Control = main.get("hud")
	if hud == null:
		return false
	_foto = not _foto
	hud.visible = not _foto
	return _foto


func foto() -> bool:
	return _foto

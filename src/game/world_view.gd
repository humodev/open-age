class_name WorldView
extends Node3D
## Dibuja el estado de la simulación. No decide nada (docs/06-arquitectura.md).

const P := 1000.0
const LEVEL_H := 1.7 # metros por nivel de altura
static var _vh := PackedFloat32Array() # alturas de vértices (n+1)²
const SPLAT_RES := 2 # píxeles de mezcla por casilla
const CHUNK := 16 # casillas por trozo de malla del terreno
const RELIEF_AMP := 0.22 # ondulación visual sobre los niveles de la simulación
var _splat_img: Image
var _chunks := {} # Vector2i -> MeshInstance3D
var _unit_k := 1.0 # escala de las unidades (reglas.json, escala_visual)
var _clutter_at := {} # casilla -> [multimesh, índice] del detalle del suelo
var grano: GranoSuelo # --- arte y detalle (proceso/81) ---
var _splat_tex: ImageTexture
static var _vn := 0
const O := SimEntity.Order

var sim: Sim
var local: int
var visuals := {} # id -> Dictionary
var selected := {} # id -> true
var hovered := -1
var ground_mat: ShaderMaterial
## --- realismo 2 (proceso/78) --- calidad del suelo (data/graficos.json → efectos.*.suelo): 0 una
## muestra por capa, 1 mezcla por altura y roca triplanar, 2 más la normal de detalle de cerca.
static var calidad_suelo := 2
static var ssr_agua := false # reflejos de pantalla en el agua (efectos altos)

var _trees: Array[MultiMeshInstance3D] = []
var _bushes: Array = [] # MultiMeshInstance3D por trozo
var _res_slot := {} # id -> [multimesh, índice, transform]
var _fx: Array[Dictionary] = [] # proyectiles, marcadores, muertes, polvo
# --- proceso 72 --- combate y niebla (src/game/efectos_combate.gd; data/vista_combate.json)
## Lo que se oye del combate a la vista: tipo (golpe, tiro, impacto, edificio, muerte, derrumbe),
## clase (material del golpe o del edificio, clase del tiro) y dónde. audio.gd lo escucha.
signal sonido_combate(tipo: String, clase: String, pos: Vector3)
## --- proceso/113 --- Un impacto grande a la vista (asedio que cae, edificio que se derrumba): la cámara
## lo recibe y tiembla apenas si está cerca (RtsCamera.sacudir; data/vista_combate.json → jugo.sacudida).
signal sacudida(pos: Vector3, clase: String)
var efectos: EfectosCombate
var _visto := {} # id -> true: edificios ajenos que el jugador ya vio (los otros no salen en la niebla)
var _fantasmas := {} # id -> {node, rect, owner}: edificios que cayeron sin que se viera, como recuerdo
# --- fin proceso 72 ---
var _rally_flag: Node3D
var _time := 0.0
var fog_on := true
var _fog_img: Image
var _fog_tex: ImageTexture
var _fog_t := 0.0
var _fog_tick := -1
var _water_mat: ShaderMaterial
var vida: VidaAmbiente # --- proceso/125 --- vida ambiente (solo imagen)
var velocidad := 1.0 # velocidad del juego (main.gd): las animaciones de trabajo la siguen
var _anim_frame := 0
var _anim_div := 1
var _anim_vis := 0 # figuras con esqueleto propio en pantalla (el presupuesto por cuadro)
var _anim_total := 0 # todas las figuras animadas en pantalla
var _anim_total_prev := 0
var _anim_div_comp := 1
var _anim_cam: Camera3D
var _anim_k := 1.0 # distancia real por unidad de zoom de la cámara (RtsCamera.k_dist)
var render_us := 0 # tiempo acumulado en render (tools/aldeanos_animados.gd lo lee para medir)
# --- fluidez 7 --- la base linda: tierra pisada, pilas, granjas, tocones, estandartes y modo foto
var base_linda := BaseLinda.new()
var pulido := Pulido.new() # --- animación pulida (proceso/71) --- giro, cuerpos, obra, daño y derrumbe
var _arboles := {} # id -> true (los que dejan tocón)
# --- proceso 64 --- piezas por casillas, suelo pisado y caminos pintados
const CAPA_SUELO := 2 # capa visual del terreno (bit 2): solo ahí pintan las calcomanías
const CAPA_CIMIENTO := 4 # --- realismo 2 (proceso/78) --- capa del cimiento (bit 3): sin la mugre de las paredes
var _pieza_en := {} # casilla -> id de la pieza de muro o camino que la ocupa
var _pieza_de := {} # id -> [casilla, clase]
var _bloqueado := PackedByteArray() # vértices del terreno ya aplanados por un edificio
var _road_img: Image
var _road_tex: ImageTexture
var _road_res := 6
var _road_sucio := false
var _road_t := 0.0
static var _pisada_tex: Texture2D
var borde: BordeMapa # --- realismo (proceso/76) --- paisaje fuera del mapa
static var piezas_on := true # --piezas=0: muros, caminos y campos con la maqueta de antes, sin cimiento ni suelo pisado (para comparar)
# --- fin fluidez 7 ---


# --- simulación en hilo (proceso/79, C-122 a) --- lo que `dibujar` lee en lugar de `sim`
var foto := VistaFoto.new()
var _unidades: Array[Dictionary] = [] # visuales de las unidades vivas (se rehace en cada tick)
var _animando := {} # id -> visual: edificios que se asientan (escala) cuadro a cuadro
var _rocas := {} # id -> visual: recursos con malla propia (rocas, vetas, caza)
var _fauna_viva := {} # id -> visual: caza con esqueleto (pasta cuadro a cuadro)
var _anillos := {} # id -> true: anillos prendidos en el cuadro anterior
var _focos: Array = [] # [nodo del blanco, radio]
var _rally_en: Variant = null # Vector3 de la bandera de reunión, o null
var _planos: Array[Plane] = [] # la cámara del cuadro
var _margen_pantalla := 2.5 # data/rendimiento.json → vista.margen_pantalla
var _tick_nuevo := false # hubo tick desde el último cuadro (lo de fuera de la pantalla se mueve)
var _revisar_tick := 0 # tick del próximo recorrido completo de `actives` (seguro de `_nuevas`)
var _planos_pub: Array[Plane] = [] # la cámara al publicar el tick
var _edades := PackedInt32Array() # edad de cada jugador en el tick publicado
var us_pub := [0, 0, 0, 0] # µs de publicar: unidades, edificios, recursos, nuevas (tools/fps_partida.gd)


func setup(s: Sim, local_player: int) -> void:
	sim = s
	_margen_pantalla = float(SimHilo.cfg().get("vista", {}).get("margen_pantalla", 2.5))
	_vista_cfg = SimHilo.cfg().get("vista", {}) # --- proceso/119 ---
	local = local_player
	_unit_k = float(sim.data.reglas.get("escala_visual", {}).get("unidad_pct", 100)) / 100.0
	_build_ground()
	_build_resources()
	_build_clutter()
	grano = GranoSuelo.new() # --- arte y detalle (proceso/81) --- grano suelto en todo el mapa
	grano.armar(self, sim, DetalleSuelo.material())
	_build_crags()
	_precalentar_recintos()
	var n := sim.map.n
	_fog_img = Image.create_from_data(n, n, false, Image.FORMAT_R8, sim.fog.grids[local])
	_fog_tex = ImageTexture.create_from_image(_fog_img)
	ground_mat.set_shader_parameter("fog_tex", _fog_tex)
	ground_mat.set_shader_parameter("fog_on", fog_on)
	if _water_mat != null:
		_water_mat.set_shader_parameter("fog_tex", _fog_tex)
		_water_mat.set_shader_parameter("fog_on", fog_on)
	_rally_flag = _make_flag()
	_rally_flag.visible = false
	add_child(_rally_flag)
	# --- proceso 72 ---
	efectos = EfectosCombate.new()
	efectos.name = "EfectosCombate"
	add_child(efectos)
	efectos.setup(self)
	vida = VidaAmbiente.new() # --- proceso/125 --- bandadas, humo de los fogones, corral y polvo
	add_child(vida)
	vida.setup(self)
	_niebla_params(ground_mat)
	if _water_mat != null:
		_niebla_params(_water_mat)
	for m: ShaderMaterial in Vegetacion.materiales(): # --- realismo 2 (proceso/78) ---
		m.set_shader_parameter("fog_tex", _fog_tex)
		m.set_shader_parameter("fog_on", fog_on)
		m.set_shader_parameter("map_size", float(n))
		_niebla_params(m)
	# --- fin proceso 72 ---
	base_linda.setup(self) # --- fluidez 7 ---
	on_tick([])
	for v in visuals.values():
		v["prev"] = v["cur"]


static func to_world(x: int, y: int, h: float = 0.0) -> Vector3:
	var wx := x / P
	var wz := y / P
	return Vector3(wx, h + height_at(wx, wz), wz)


## Altura exacta de la malla del terreno: los dos triángulos de cada casilla, como los arma
## _rebuild_chunk. Lo que se apoya en el suelo (caminos, campos, muros) la usa para no flotar
## ni hundirse entre los vértices (proceso/64).
static func height_tri(wx: float, wz: float) -> float:
	if _vn == 0:
		return 0.0
	var fx := clampf(wx, 0.0, _vn - 1.001)
	var fz := clampf(wz, 0.0, _vn - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var tx := fx - ix
	var tz := fz - iz
	var a := _vh[iz * _vn + ix]
	var b := _vh[iz * _vn + ix + 1]
	var c := _vh[(iz + 1) * _vn + ix]
	var d := _vh[(iz + 1) * _vn + ix + 1]
	if tx >= tz:
		return a + (b - a) * tx + (d - b) * tz
	return a + (c - a) * tz + (d - c) * tx


## Altura del terreno suavizado en un punto del mundo (interpolación bilineal).
static func height_at(wx: float, wz: float) -> float:
	if _vn == 0:
		return 0.0
	var fx := clampf(wx, 0.0, _vn - 1.001)
	var fz := clampf(wz, 0.0, _vn - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var tx := fx - ix
	var tz := fz - iz
	var a := _vh[iz * _vn + ix]
	var b := _vh[iz * _vn + ix + 1]
	var c := _vh[(iz + 1) * _vn + ix]
	var d := _vh[(iz + 1) * _vn + ix + 1]
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


# ---------------------------------------------------------------- Construcción de la escena

func _build_ground() -> void:
	var n := float(sim.map.n)
	var plane := PlaneMesh.new()
	# --- realismo (proceso/76) --- debajo y más allá del paisaje de afuera (BordeMapa): negro
	var bc: Dictionary = Ambiente.of(sim.skin).get("borde", {})
	plane.size = Vector2(n + 2.0 * float(bc.get("ancho", 40)) + 400.0, n + 2.0 * float(bc.get("ancho", 40)) + 400.0)
	plane.subdivide_width = 4
	plane.subdivide_depth = 4
	var mi := MeshInstance3D.new()
	mi.mesh = plane
	mi.position = Vector3(n / 2.0, 0, n / 2.0)
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = preload("res://src/game/shaders/ground.gdshader")
	ground_mat.set_shader_parameter("color_a", Palette.GROUND_A)
	ground_mat.set_shader_parameter("color_b", Palette.GROUND_B)
	ground_mat.set_shader_parameter("dirt", Palette.DIRT)
	ground_mat.set_shader_parameter("map_size", n)
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.008
	noise.fractal_octaves = 4
	var tex := NoiseTexture2D.new()
	tex.width = 512
	tex.height = 512
	tex.seamless = true
	tex.normalize = true
	tex.generate_mipmaps = true
	tex.noise = noise
	ground_mat.set_shader_parameter("noise_tex", tex)
	# --- realismo 2 (proceso/78) --- PBR del suelo en dos Texture2DArray (tools/suelo_pbr.py)
	ground_mat.set_shader_parameter("suelo_c", load("res://assets/texturas/suelo2/suelo_color.webp"))
	ground_mat.set_shader_parameter("suelo_n", load("res://assets/texturas/suelo2/suelo_normal.webp"))
	var pb: Dictionary = Ambiente.of(sim.skin).get("suelo_pbr", {})
	ground_mat.set_shader_parameter("tex_pbr", float(pb.get("repeticion_pct", 45)) / 100.0)
	ground_mat.set_shader_parameter("detalle_k", float(pb.get("detalle_escala_pct", 370)) / 100.0)
	ground_mat.set_shader_parameter("detalle_hasta", float(pb.get("detalle_hasta_cm", 2600)) / 100.0)
	ground_mat.set_shader_parameter("altura_k", float(pb.get("altura_pct", 140)) / 100.0)
	ground_mat.set_shader_parameter("macro_k", float(pb.get("macro_pct", 16)) / 100.0)
	ground_mat.set_shader_parameter("calidad", calidad_suelo)
	var tn: Array = sim.terrain_def().get("tinte", [100, 100, 100]) # porcentajes
	ground_mat.set_shader_parameter("tint", Color(tn[0] / 100.0, tn[1] / 100.0, tn[2] / 100.0))
	aplicar_suelo_ambiente()
	# --- realismo (proceso/76) --- borde del mapa: línea pintada y oscurecido hasta el negro
	ground_mat.set_shader_parameter("borde_desde", float(bc.get("oscuro_desde_cm", 0)) / 100.0)
	ground_mat.set_shader_parameter("borde_hasta", float(bc.get("oscuro_hasta_cm", 2200)) / 100.0)
	var lc := Ambiente.col(bc.get("linea", "efe3c4"))
	lc.a = Ambiente.pct(bc.get("linea_alfa", 60))
	ground_mat.set_shader_parameter("borde_linea", lc)
	ground_mat.set_shader_parameter("borde_linea_ancho", float(bc.get("linea_ancho_cm", 30)) / 100.0)
	ground_mat.set_shader_parameter("borde_desaturar", Ambiente.pct(bc.get("desaturar", 45)))
	ground_mat.set_shader_parameter("borde_salto", Ambiente.pct(bc.get("salto", 35)))
	_build_splat()
	var b0 := sim.bases[0] + Vector2i(2, 2)
	var b1 := sim.bases[1] + Vector2i(2, 2)
	ground_mat.set_shader_parameter("bases", Vector4(b0.x, b0.y, b1.x, b1.y))
	mi.material_override = ground_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = -1.4 # el borde exterior queda debajo de cauces y orillas
	add_child(mi)
	_build_terrain()


## Malla de terreno con alturas suavizadas y plano de agua (D-027).
func _build_terrain() -> void:
	var map := sim.map
	var n := map.n
	var vn := n + 1
	var raw := PackedFloat32Array()
	raw.resize(vn * vn)
	for j in vn:
		for i in vn:
			var sum := 0.0
			var cnt := 0
			for dz in [-1, 0]:
				for dx in [-1, 0]:
					var tx: int = clampi(i + dx, 0, n - 1)
					var tz: int = clampi(j + dz, 0, n - 1)
					var w := map.water[tz * n + tx]
					if map.rock[tz * n + tx] != 0:
						sum += (float(map.h_at(tx, tz)) + 1.5 + float((tx * 7 + tz * 13) % 5) * 0.12) * LEVEL_H # peñasco
					else:
						sum += -0.9 if w == 1 else (-0.55 if w == 2 else float(map.h_at(tx, tz)) * LEVEL_H)
					cnt += 1
			raw[j * vn + i] = sum / cnt
	# Suavizado para lomas redondeadas; las mesetas guardan sus paredes.
	for pass_i in int(sim.terrain_def().get("suavizado", 2)):
		var out := raw.duplicate()
		for j in range(1, vn - 1):
			for i in range(1, vn - 1):
				var acc := 0.0
				for dz in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						acc += raw[(j + dz) * vn + i + dx]
				out[j * vn + i] = acc / 9.0
		raw = out
	# Orillas sin escalones: el borde del agua sigue la forma de cada casilla, así
	# que se suaviza más cerca de la orilla, donde se ve la línea (etapa 16).
	var shore := PackedInt32Array()
	for j in range(2, vn - 2):
		for i in range(2, vn - 2):
			var wet := 0
			for dz in range(-3, 3):
				for dx in range(-3, 3):
					if map.is_water(i + dx, j + dz):
						wet += 1
			if wet > 0 and wet < 36 and map.rock[clampi(j, 0, n - 1) * n + clampi(i, 0, n - 1)] == 0:
				shore.append(j * vn + i)
	# Donde el vértice toca dos o más casillas de agua, el suavizado puede hundir
	# pero no levantar: los arroyos de una casilla no quedan en seco.
	var keep := PackedFloat32Array()
	keep.resize(shore.size())
	for k in shore.size():
		var i := shore[k] % vn
		var j := shore[k] / vn
		var touch := 0
		for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
			if map.is_water(i + d.x, j + d.y):
				touch += 1
		keep[k] = minf(raw[shore[k]], -0.3) if touch >= 2 else INF
	for pass_i in 4:
		var out := raw.duplicate()
		for k in shore.size():
			var idx := shore[k]
			var acc := 0.0
			for dz in [-vn, 0, vn]:
				for dx in [-1, 0, 1]:
					acc += raw[idx + dz + dx]
			out[idx] = minf(acc / 9.0, keep[k])
		raw = out
	# Ondulación suave para que el llano no sea una mesa (solo imagen; docs/10).
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.seed = hash(sim.skin) ^ sim.entities.size()
	noise.frequency = 0.045
	noise.fractal_octaves = 3
	# Cerca del agua la ondulación se apaga de a poco (si se corta de golpe, la
	# orilla queda con dientes).
	var wd := PackedInt32Array()
	wd.resize(n * n)
	wd.fill(99)
	var front: Array[Vector2i] = []
	for tz in n:
		for tx in n:
			if map.water[tz * n + tx] != 0:
				wd[tz * n + tx] = 0
				front.append(Vector2i(tx, tz))
	for step in 4:
		var nxt: Array[Vector2i] = []
		for t in front:
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = t + d
				if q.x >= 0 and q.y >= 0 and q.x < n and q.y < n and wd[q.y * n + q.x] > step + 1:
					wd[q.y * n + q.x] = step + 1
					nxt.append(q)
		front = nxt
	for j in vn:
		for i in vn:
			var dmin := 99
			for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
				var tx := clampi(i + d.x, 0, n - 1)
				var tz := clampi(j + d.y, 0, n - 1)
				dmin = mini(dmin, wd[tz * n + tx])
			var k := clampf((dmin - 1) / 3.0, 0.0, 1.0)
			if k > 0.0:
				raw[j * vn + i] += noise.get_noise_2d(i, j) * RELIEF_AMP * k
	_vh = raw
	_vn = vn
	for cz in ceili(n / float(CHUNK)):
		for cx in ceili(n / float(CHUNK)):
			_rebuild_chunk(cx, cz)
	# --- realismo (proceso/76) --- el paisaje sigue afuera del mapa
	borde = BordeMapa.new()
	borde.name = "BordeMapa"
	add_child(borde)
	borde.armar(self, Ambiente.of(sim.skin).get("borde", {}))
	var has_water := false
	for w in map.water:
		if w != 0:
			has_water = true
			break
	if has_water:
		var plane := PlaneMesh.new()
		plane.size = Vector2(n + 2 * borde.ancho, n + 2 * borde.ancho) # --- realismo --- el río sigue afuera
		var wmi := MeshInstance3D.new()
		wmi.mesh = plane
		wmi.position = Vector3(n / 2.0, -0.18, n / 2.0)
		_water_mat = ShaderMaterial.new()
		_water_mat.shader = preload("res://src/game/shaders/water.gdshader")
		_water_mat.set_shader_parameter("map_size", float(n))
		_water_mat.set_shader_parameter("ssr_on", ssr_agua) # --- realismo 2 (proceso/78) ---
		_water_mat.set_shader_parameter("borde_desde", float(borde.cfg.get("oscuro_desde_cm", 0)) / 100.0)
		_water_mat.set_shader_parameter("borde_hasta", float(borde.cfg.get("oscuro_hasta_cm", 2200)) / 100.0)
		_water_mat.set_shader_parameter("borde_salto", Ambiente.pct(borde.cfg.get("salto", 35)))
		_water_mat.set_shader_parameter("water_tex", _water_texture())
		# Agua y reflejo por bioma (data/ambiente.json → agua, cielo, sol).
		var amb := Ambiente.of(sim.skin)
		var ag: Dictionary = amb["agua"]
		for pair in [["deep", "hondo"], ["shallow", "bajo"], ["silt", "turbio"], ["foam_col", "espuma"]]:
			_water_mat.set_shader_parameter(pair[0], Ambiente.col(ag[pair[1]]))
		_water_mat.set_shader_parameter("turbidity", Ambiente.pct(ag["turbidez"]))
		_water_mat.set_shader_parameter("reflect_k", Ambiente.pct(ag["reflejo"]))
		AguaVista.configurar(_water_mat, ag) # --- proceso/126 --- bajío, espuma que respira, ondas
		AguaVista.preset(_water_mat, Graficos.nivel("efectos")) # --- proceso/126 --- reflejos por preset
		_water_mat.set_shader_parameter("sky_top", Ambiente.col(amb["cielo"]["cenit"]))
		_water_mat.set_shader_parameter("sky_hor", Ambiente.col(amb["cielo"]["horizonte"]))
		var sun := Basis.from_euler(Vector3(deg_to_rad(-float(amb["sol"]["altura"])), deg_to_rad(float(amb["sol"]["rumbo"])), 0.0))
		_water_mat.set_shader_parameter("sun_dir", sun.z)
		var ondas := OndasAgua.new()
		ondas.name = "OndasAgua"
		ondas.view = self
		ondas.mat = _water_mat
		add_child(ondas)
		var rip := FastNoiseLite.new()
		rip.noise_type = FastNoiseLite.TYPE_SIMPLEX
		rip.frequency = 0.035
		rip.fractal_octaves = 3
		var rtex := NoiseTexture2D.new()
		rtex.width = 256
		rtex.height = 256
		rtex.seamless = true
		rtex.as_normal_map = true
		rtex.bump_strength = 6.0
		rtex.generate_mipmaps = true
		rtex.noise = rip
		_water_mat.set_shader_parameter("ripple", rtex)
		var fz := FastNoiseLite.new()
		fz.noise_type = FastNoiseLite.TYPE_CELLULAR
		fz.frequency = 0.06
		var ftex := NoiseTexture2D.new()
		ftex.width = 256
		ftex.height = 256
		ftex.seamless = true
		ftex.generate_mipmaps = true
		ftex.noise = fz
		_water_mat.set_shader_parameter("foam_noise", ftex)
		wmi.material_override = _water_mat
		wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(wmi)


## Reconstruye un trozo de la malla del terreno desde `_vh`. Las normales salen
## del campo de alturas, así no hay costuras entre trozos.
func _rebuild_chunk(cx: int, cz: int) -> void:
	var n := sim.map.n
	var vn := _vn
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(cz * CHUNK, mini(n, (cz + 1) * CHUNK)):
		for i in range(cx * CHUNK, mini(n, (cx + 1) * CHUNK)):
			for c in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]:
				var hl := _vh[c.y * vn + maxi(c.x - 1, 0)]
				var hr := _vh[c.y * vn + mini(c.x + 1, vn - 1)]
				var hu := _vh[maxi(c.y - 1, 0) * vn + c.x]
				var hd := _vh[mini(c.y + 1, vn - 1) * vn + c.x]
				st.set_normal(Vector3(hl - hr, 2.0, hu - hd).normalized())
				st.add_vertex(Vector3(c.x, _vh[c.y * vn + c.x], c.y))
	var key := Vector2i(cx, cz)
	var mi: MeshInstance3D = _chunks.get(key)
	if mi == null:
		mi = MeshInstance3D.new()
		mi.material_override = ground_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.layers = 1 | CAPA_SUELO # las calcomanías del suelo pisado solo pintan el terreno
		add_child(mi)
		_chunks[key] = mi
	mi.mesh = st.commit()


## Aplana el suelo bajo un edificio y lo funde con el entorno (docs/10, "Huella aplanada").
func _flatten_footprint(e: SimEntity) -> void:
	if _vn == 0:
		return
	var vn := _vn
	if _bloqueado.size() != vn * vn:
		_bloqueado.resize(vn * vn)
	# Si la huella toca la de un edificio ya asentado, toma su altura (proceso/64): así el nuevo no
	# le mueve el suelo al viejo, que quedaba flotando o hundido de un lado.
	var target := 0.0
	var cnt := 0
	var t_lock := 0.0
	var n_lock := 0
	for j in range(e.ty, e.ty + e.h + 1):
		for i in range(e.tx, e.tx + e.w + 1):
			var idx := clampi(j, 0, vn - 1) * vn + clampi(i, 0, vn - 1)
			target += _vh[idx]
			cnt += 1
			if _bloqueado[idx] != 0:
				t_lock += _vh[idx]
				n_lock += 1
	target = t_lock / n_lock if n_lock > 0 else target / maxf(1.0, cnt)
	var m := 2 # casillas de transición
	for j in range(e.ty - m, e.ty + e.h + m + 1):
		for i in range(e.tx - m, e.tx + e.w + m + 1):
			if i < 0 or j < 0 or i >= vn or j >= vn:
				continue
			if sim.map.is_water(i, j) or sim.map.is_water(i - 1, j) or sim.map.is_water(i, j - 1) or sim.map.is_water(i - 1, j - 1):
				continue # las orillas no se levantan
			var dx := maxi(maxi(e.tx - i, i - (e.tx + e.w)), 0)
			var dz := maxi(maxi(e.ty - j, j - (e.ty + e.h)), 0)
			var d := maxi(dx, dz)
			if _bloqueado[j * vn + i] != 0:
				continue # el suelo de otro edificio no se toca
			var k := 1.0 if d == 0 else (1.0 - float(d) / (m + 1)) * 0.85
			_vh[j * vn + i] = lerpf(_vh[j * vn + i], target, k)
			if d == 0:
				_bloqueado[j * vn + i] = 1
	# El detalle del suelo de alrededor sigue a la nueva altura.
	for j in range(e.ty - m - 1, e.ty + e.h + m + 1):
		for i in range(e.tx - m - 1, e.tx + e.w + m + 1):
			var cl: Array = _clutter_at.get(Vector2i(i, j), [])
			if cl.is_empty():
				continue
			var t: Transform3D = cl[2]
			t.origin.y = height_at(t.origin.x, t.origin.z) - 0.02
			cl[2] = t
			(cl[0] as MultiMesh).set_instance_transform(cl[1], t)
	if grano != null: # --- arte y detalle (proceso/81) ---
		grano.reasentar(e.tx - m - 1, e.ty - m - 1, e.tx + e.w + m + 1, e.ty + e.h + m + 1)
	var c0 := Vector2i(maxi(0, e.tx - m - 1) / CHUNK, maxi(0, e.ty - m - 1) / CHUNK)
	var c1 := Vector2i(mini(vn - 2, e.tx + e.w + m + 1) / CHUNK, mini(vn - 2, e.ty + e.h + m + 1) / CHUNK)
	for cz in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			_rebuild_chunk(cx, cz)
	_suelo_cambio(Rect2i(e.tx - m - 1, e.ty - m - 1, e.w + 2 * m + 2, e.h + 2 * m + 2), e.id)


## El suelo cambió en `r` (casillas): árboles, arbustos, piedras, piezas y campos vuelven a
## apoyarse en la altura nueva (proceso/64; antes quedaban flotando o enterrados al lado de un
## edificio nuevo).
func _suelo_cambio(r: Rect2i, salvo: int) -> void:
	for id in _res_slot:
		var slot: Array = _res_slot[id]
		if not r.has_point(Vector2i(slot[3], slot[4])):
			continue
		var t: Transform3D = slot[2]
		t.origin.y = height_at(t.origin.x, t.origin.z)
		slot[2] = t
		if int(slot[5]) != 0:
			_slot_xf(slot, t)
	var vistos := {}
	for j in range(r.position.y, r.end.y):
		for i in range(r.position.x, r.end.x):
			var id := sim.map.occupant(i, j)
			if id < 0 or id == salvo or vistos.has(id):
				continue
			vistos[id] = true
			var o: SimEntity = sim.by_id.get(id)
			var v: Dictionary = visuals.get(id, {})
			if o == null or v.is_empty():
				continue
			var node: Node3D = v["node"]
			if v["kind"] == "rock":
				node.position.y = to_world(o.x, o.y).y
			elif v["kind"] == "building" and Piezas.clase(o.def) != Piezas.Clase.NADA:
				node.position = to_world(o.x, o.y)
				v["cur"] = node.position
				v["prev"] = node.position
				_build_struct(o, v, v["look"])
				base_linda.rehacer_cultivo(id)


## Datos del agua por vértice: R profundidad (0 orilla, 1 hondo), G río (0 lago)
## y BA dirección de la corriente, tomada del trazo de cada río (docs/10).
func _water_texture() -> ImageTexture:
	var map := sim.map
	var vn := _vn
	var flow := {} # casilla -> Vector2
	for path: Array in sim.rivers:
		for i in path.size():
			var a: Vector2i = path[maxi(0, i - 2)]
			var b: Vector2i = path[mini(path.size() - 1, i + 2)]
			var dir := Vector2(b - a).normalized()
			var p: Vector2i = path[i]
			for dy in range(-4, 5):
				for dx in range(-4, 5):
					var t := p + Vector2i(dx, dy)
					if not flow.has(t):
						flow[t] = dir
	var img := Image.create(vn, vn, false, Image.FORMAT_RGBA8)
	var ford := Image.create(vn, vn, false, Image.FORMAT_L8)
	for j in vn:
		for i in vn:
			var wet := false
			var deep := false
			var shallow := 0
			for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
				if map.is_water(i + d.x, j + d.y):
					wet = true
					if map.water[clampi(j + d.y, 0, map.n - 1) * map.n + clampi(i + d.x, 0, map.n - 1)] == 1:
						deep = true
					else:
						shallow += 1
			var depth := clampf((-0.18 - _vh[j * vn + i]) / 0.7, 0.0, 1.0) if wet else 0.0
			if wet and not deep:
				depth = minf(depth, 0.1) # vado: agua baja que se ve cruzable
			var f: Vector2 = flow.get(Vector2i(i, j), Vector2.ZERO)
			img.set_pixel(i, j, Color(depth, 1.0 if flow.has(Vector2i(i, j)) else 0.0, f.x * 0.5 + 0.5, f.y * 0.5 + 0.5))
			ford.set_pixel(i, j, Color(shallow / 4.0, 0, 0))
	# Cuatro veces más fina y con interpolación cúbica: los bordes de la mezcla no
	# muestran el escalón de cada casilla (etapa 16).
	img.resize(vn * 4, vn * 4, Image.INTERPOLATE_CUBIC)
	ford.resize(vn * 4, vn * 4, Image.INTERPOLATE_CUBIC)
	if _water_mat != null:
		_water_mat.set_shader_parameter("ford_tex", ImageTexture.create_from_image(ford))
	return ImageTexture.create_from_image(img)


## Mezcla del suelo: R tierra pisada, G barro, B pasto seco (docs/10).
func _build_splat() -> void:
	var map := sim.map
	var n := map.n
	var res := n * SPLAT_RES
	_splat_img = Image.create(res, res, false, Image.FORMAT_RGBA8)
	var dry: float = sim.terrain_def().get("seco", 10) / 100.0
	for y in res:
		for x in res:
			var tx := x / SPLAT_RES
			var ty := y / SPLAT_RES
			var wet := 0.0
			for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
				if map.is_water(tx + d.x, ty + d.y):
					wet = maxf(wet, 1.0 - (absf(d.x) + absf(d.y)) * 0.3)
			# --- proceso 115 --- A: las sendas que forma el tránsito (BaseLinda), de cero.
			_splat_img.set_pixel(x, y, Color(0.0, wet, clampf(dry + map.h_at(tx, ty) * 0.12, 0.0, 1.0), 0.0))
	# Tierra pisada alrededor de cada base inicial (y el pasto gastado alrededor: proceso 115).
	for b in sim.bases.slice(0, sim.players.size()):
		_paint_wear(Vector2(b.x + 2, b.y + 2), 6.5)
		_paint_dirt(Vector2(b.x + 2, b.y + 2), 6.5, 0.85)
	_splat_tex = ImageTexture.create_from_image(_splat_img)
	ground_mat.set_shader_parameter("splat", _splat_tex)
	# Segunda mezcla: R manchas de pasto alto (las mismas que usa el detalle), G pedregal
	# al pie de los peñascos.
	var img2 := Image.create(res, res, false, Image.FORMAT_RGBA8)
	var cerca := _cerca_de_recursos(res) # --- proceso 115 --- B cascajo, A suelo desnudo
	var lush := DetalleSuelo.lush_noise(sim.skin)
	var lush_k := Ambiente.pct(Ambiente.of(sim.skin)["detalle"]["pasto_alto"])
	var rocks: Array[Vector2i] = []
	for ty in n:
		for tx in n:
			if map.rock[ty * n + tx] != 0:
				rocks.append(Vector2i(tx, ty))
	var scree := PackedFloat32Array()
	scree.resize(n * n)
	for r in rocks:
		for dy in range(-3, 4):
			for dx in range(-3, 4):
				var t := r + Vector2i(dx, dy)
				if t.x < 0 or t.y < 0 or t.x >= n or t.y >= n:
					continue
				var k := clampf(1.0 - (Vector2(dx, dy).length() - 0.8) / 2.6, 0.0, 1.0)
				scree[t.y * n + t.x] = maxf(scree[t.y * n + t.x], k)
	for y in res:
		for x in res:
			var fx := (x + 0.5) / SPLAT_RES
			var fy := (y + 0.5) / SPLAT_RES
			var l := DetalleSuelo.lush_at(lush, fx, fy, lush_k)
			if map.is_water(int(fx), int(fy)):
				l = 0.0
			var i2 := y * res + x
			img2.set_pixel(x, y, Color(l, scree[int(fy) * n + int(fx)], cerca[0][i2], cerca[1][i2]))
	ground_mat.set_shader_parameter("splat2", ImageTexture.create_from_image(img2))


## --- proceso 115 --- Cascajo (alrededor de la piedra y la riqueza) y suelo desnudo (junto a árboles
## y bayas), en píxeles de mezcla: [PackedFloat32Array cascajo, PackedFloat32Array desnudo].
## Solo la vista: se arma una vez con los recursos del principio (data/ambiente.json → mosaico).
func _cerca_de_recursos(res: int) -> Array:
	var mo: Dictionary = Ambiente.of(sim.skin).get("mosaico", {})
	var out := []
	for k: String in ["cascajo", "desnudo"]:
		var a := PackedFloat32Array()
		a.resize(res * res)
		var c: Dictionary = mo.get(k, {})
		var tipos: Array = c.get("tipos", [])
		var r := float(c.get("radio_casillas", 2.0))
		if not tipos.is_empty() and float(c.get("fuerza", 0)) > 0.0:
			var sr := float(SPLAT_RES)
			var rp := int(ceil(r * sr))
			for e in sim.entities:
				if not e.is_resource() or not tipos.has(e.type):
					continue
				var cx := e.x / 1000.0 * sr
				var cy := e.y / 1000.0 * sr
				var rr := r * (0.75 + 0.5 * float(_hash(e.id) % 100) / 100.0) * sr
				for y in range(maxi(0, int(cy) - rp - 1), mini(res, int(cy) + rp + 2)):
					for x in range(maxi(0, int(cx) - rp - 1), mini(res, int(cx) + rp + 2)):
						var d := Vector2(x + 0.5 - cx, y + 0.5 - cy).length() / rr
						if d < 1.0:
							var q := y * res + x
							a[q] = maxf(a[q], 1.0 - d * d)
		out.append(a)
	return out


## --- proceso 115 --- Pasto gastado (más seco) en un anillo más ancho que la tierra pisada: sube el
## canal B (pasto seco) del splat (ambiente.json → mosaico.desgaste).
func _paint_wear(c: Vector2, r_dirt: float) -> void:
	var dg: Dictionary = Ambiente.of(sim.skin).get("mosaico", {}).get("desgaste", {})
	var k := Ambiente.pct(dg.get("fuerza_pct", 0))
	if k <= 0.0:
		return
	var r := r_dirt * Ambiente.pct(dg.get("radio_pct", 175))
	var res := _splat_img.get_width()
	var sr := float(SPLAT_RES)
	for y in range(maxi(0, int((c.y - r) * sr)), mini(res, int((c.y + r) * sr) + 1)):
		for x in range(maxi(0, int((c.x - r) * sr)), mini(res, int((c.x + r) * sr) + 1)):
			var d := Vector2(x / sr, y / sr).distance_to(c) / r
			if d > 1.0:
				continue
			var px := _splat_img.get_pixel(x, y)
			px.b = maxf(px.b, minf(1.0, px.b + k * (1.0 - d * d)))
			_splat_img.set_pixel(x, y, px)


## Pinta tierra pisada en un círculo (centro y radio en casillas).
func _paint_dirt(c: Vector2, r: float, strength: float) -> void:
	var res := _splat_img.get_width()
	var k := float(SPLAT_RES)
	for y in range(int((c.y - r) * k), int((c.y + r) * k) + 1):
		for x in range(int((c.x - r) * k), int((c.x + r) * k) + 1):
			if x < 0 or y < 0 or x >= res or y >= res:
				continue
			var d := Vector2(x / k, y / k).distance_to(c) / r
			if d > 1.0:
				continue
			var px := _splat_img.get_pixel(x, y)
			px.r = maxf(px.r, strength * (1.0 - d * d))
			_splat_img.set_pixel(x, y, px)


## Edificio nuevo: tierra pisada alrededor y sombra de contacto.
func _settle_building(e: SimEntity, root: Node3D) -> void:
	if e.def.get("sagrado", false):
		return
	for j in range(e.ty, e.ty + e.h):
		for i in range(e.tx, e.tx + e.w):
			var cl: Array = _clutter_at.get(Vector2i(i, j), [])
			if not cl.is_empty():
				(cl[0] as MultiMesh).set_instance_transform(cl[1], Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
	if grano != null: # --- arte y detalle (proceso/81) ---
		grano.ocultar(e.tx, e.ty, e.w, e.h)
	# Muros, puertas, caminos y campos siguen el suelo: no lo aplanan (proceso/64).
	if not e.def.get("transitable", false) and Piezas.clase(e.def) == Piezas.Clase.NADA:
		_flatten_footprint(e)
		_paint_wear(Vector2(e.tx + e.w / 2.0, e.ty + e.h / 2.0), maxf(e.w, e.h) * 0.85 + 0.8) # --- proceso 115 ---
		_paint_dirt(Vector2(e.tx + e.w / 2.0, e.ty + e.h / 2.0), maxf(e.w, e.h) * 0.85 + 0.8, 0.9 if e.capital else 0.75)
		if _splat_tex != null:
			_splat_tex.update(_splat_img)
		var dec := Decal.new()
		dec.texture_albedo = _contact_tex()
		# --- arte y detalle (proceso/81) --- la sombra de contacto era negra al 55 % y salía un
		# cuarto de la huella: bajo los modelos más chicos que su huella (el lof) se veía como
		# una mancha negra. Ahora es tierra oscura, suave y pegada al pie (ambiente.json →
		# modelos.contacto).
		var ct: Dictionary = Ambiente.of(sim.skin).get("modelos", {}).get("contacto", {})
		var ck := float(ct.get("escala_pct", 125)) / 100.0
		dec.size = Vector3(e.w * ck, 2.0, e.h * ck)
		var cc := Ambiente.col(ct.get("color", "000000"))
		cc.a = Ambiente.pct(ct.get("alfa", 55))
		dec.modulate = cc
		dec.position.y = 0.2
		dec.cull_mask = CAPA_SUELO
		root.add_child(dec)
		# --- proceso 64 --- Suelo pisado del pueblo, que sigue el terreno, y cimiento hundido: en
		# la ladera o la orilla el edificio no queda en el aire.
		if not piezas_on:
			return
		var civ := _civ_de(e.owner)
		var pz: Dictionary = Piezas.cfg()["pisada"]
		var sale := float(pz["sale_cm"]) / 100.0
		var pis := Decal.new()
		pis.texture_albedo = _pisada()
		pis.size = Vector3(e.w + 2.0 * sale, 3.0, e.h + 2.0 * sale)
		var pc := Color(String(Piezas.por_pueblo(pz["por_pueblo"], civ)))
		pc.a = float(pz["opacidad_pct"]) / 100.0
		pis.modulate = pc
		pis.cull_mask = CAPA_SUELO
		pis.sorting_offset = -1.0
		root.add_child(pis)
		var cim := MeshInstance3D.new()
		cim.mesh = Piezas.cimiento(e, civ)
		cim.layers = CAPA_CIMIENTO # --- realismo 2 --- la mugre de las paredes no pinta el cimiento
		root.add_child(cim)
		_mugre(e, root) # --- realismo 2 (proceso/78) ---
		# --- proceso/125 --- la utilería va ahora en el cuerpo (_build_struct), que se rehace con la edad


## --- realismo 2 (proceso/78) --- Mugre al pie del edificio: una calcomanía que pinta las paredes
## (no el suelo) con tierra y salpicaduras, fuerte abajo y que se apaga hacia arriba
## (data/ambiente.json → modelos.mugre). Funciona con cualquier material del modelo.
func _mugre(e: SimEntity, root: Node3D) -> void:
	var mg: Dictionary = Ambiente.of(sim.skin).get("modelos", {}).get("mugre", {})
	if mg.is_empty() or not Ambiente.realismo_on:
		return
	var alto := float(mg.get("alto_cm", 35)) / 100.0
	var dec := Decal.new()
	dec.texture_albedo = _mugre_tex()
	dec.size = Vector3(e.w * 1.04, alto * 2.0, e.h * 1.04)
	var c := Ambiente.col(mg.get("color", "3a2c20"))
	c.a = Ambiente.pct(mg.get("alfa", 45))
	dec.modulate = c
	dec.upper_fade = 1.0
	dec.lower_fade = 0.3
	dec.normal_fade = 0.0
	dec.cull_mask = 0xFFFFF & ~CAPA_SUELO & ~CAPA_CIMIENTO
	dec.position.y = float(mg.get("bajo_cm", 4)) / 100.0
	root.add_child(dec)


static var _mugre_t: Texture2D


static func _mugre_tex() -> Texture2D:
	if _mugre_t == null:
		var nz := FastNoiseLite.new()
		nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		nz.frequency = 0.06
		nz.fractal_octaves = 4
		var t := NoiseTexture2D.new()
		t.width = 256
		t.height = 256
		t.seamless = true
		t.noise = nz
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.35))
		g.set_color(1, Color(1, 1, 1, 1.0))
		t.color_ramp = g
		_mugre_t = t
	return _mugre_t


static var _contact: Texture2D


func _civ_de(owner: int) -> String:
	return str(sim.players[owner].get("civ", "")) if owner >= 0 and owner < sim.players.size() else ""


## Calcomanía del suelo pisado: blanca (el color lo pone cada pueblo), con el borde irregular y
## manchas, como pintada a mano (proceso/59, nota de arte 1).
static func _pisada() -> Texture2D:
	if _pisada_tex == null:
		var nz := FastNoiseLite.new()
		nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		nz.frequency = 0.045
		nz.fractal_octaves = 3
		var sz := 128
		var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		for y in sz:
			for x in sz:
				var u := (x + 0.5) / sz * 2.0 - 1.0
				var v := (y + 0.5) / sz * 2.0 - 1.0
				# Rectángulo de esquinas redondas que se desvanece al borde, roto por el ruido.
				var q := Vector2(maxf(absf(u) - 0.55, 0.0), maxf(absf(v) - 0.55, 0.0)).length() / 0.45
				var n := nz.get_noise_2d(x, y)
				# --- arte y detalle (proceso/81) --- tierra pisada que se va abriendo hacia afuera
				# (no un parche parejo): fuerte al pie, en gradiente y rota por el ruido, con grano
				# fino de huellas y terrones.
				var a := clampf(1.0 - smoothstep(0.2, 1.0, q + n * 0.4), 0.0, 1.0)
				a *= 0.8 + 0.2 * clampf(1.0 - q, 0.0, 1.0)
				var l := 0.86 + 0.22 * nz.get_noise_2d(x * 3.1 + 40.0, y * 3.1) + 0.1 * nz.get_noise_2d(x * 9.0 - 70.0, y * 9.0)
				img.set_pixel(x, y, Color(l, l, l, a))
		img.generate_mipmaps()
		_pisada_tex = ImageTexture.create_from_image(img)
	return _pisada_tex


static func _contact_tex() -> Texture2D:
	if _contact == null:
		var g := Gradient.new()
		g.set_color(0, Color(0, 0, 0, 0.75))
		g.set_color(1, Color(0, 0, 0, 0.0))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 128
		t.height = 128
		_contact = t
	return _contact


## Detalle del suelo según el bioma; solo imagen (docs/10, etapa 16): matas, pasto
## alto en manchas, flores, piedritas en laderas y juncos o totora en las orillas.
## Las hojas se mueven con el viento (shaders/grass.gdshader). Se agrupa en
## bloques de 32 casillas para que la cámara descarte lo que no ve.
func _build_clutter() -> void:
	var map := sim.map
	var n := map.n
	var dry: float = sim.terrain_def().get("seco", 10) / 100.0
	var det: Dictionary = Ambiente.of(sim.skin)["detalle"]
	var dens := int(det["densidad"])
	var flower_pct := int(det["flores_pct"])
	var reed_pct := int(det["juncos_pct"])
	# --- proceso/126 --- nenúfares en el agua quieta cerca de la orilla y una segunda fila de juncos
	var lily_pct := int(det.get("nenufares_pct", 0))
	var reed2_pct := int(det.get("juncos_densos_pct", 0))
	var corriente := {} # casillas cerca del trazo de un río (ahí no hay nenúfares)
	if lily_pct > 0:
		for path: Array in sim.rivers:
			for t: Vector2i in path:
				for dy in range(-3, 4):
					for dx in range(-3, 4):
						corriente[t + Vector2i(dx, dy)] = true
	var lush := DetalleSuelo.lush_noise(sim.skin)
	var lush_k := Ambiente.pct(det["pasto_alto"])
	var grass_k := float(sim.data.reglas.get("escala_visual", {}).get("pasto_pct", 100)) / 100.0 # matas por debajo de la rodilla (proceso/24, 4p)
	const BLOCK := 32
	var nb := ceili(n / float(BLOCK))
	var kinds := 7 # --- proceso/126 --- + nenúfares
	var lists := [] # bloque * kinds + tipo -> [[transform, tx, ty, brillo]]
	lists.resize(nb * nb * kinds)
	for i in lists.size():
		lists[i] = []
	var sides := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for ty in n:
		for tx in n:
			if map.occupant(tx, ty) != -1:
				continue
			var hsh := _hash(tx * 7919 + ty * 104729 + 17)
			var roll := (hsh / 100) % 100
			var ox := float((hsh / 10000) % 80) / 100.0 + 0.1
			var oz := float((hsh / 800000) % 80) / 100.0 + 0.1
			var kind := -1
			# Orilla: hacia qué lado está el agua honda (los vados quedan despejados).
			var to_water := Vector2.ZERO
			var near_ford := false
			var w := map.water[ty * n + tx]
			for d: Vector2i in sides:
				if not map.in_bounds(tx + d.x, ty + d.y):
					continue
				var wd := map.water[(ty + d.y) * n + tx + d.x]
				if w == 0 and wd == 1:
					to_water += Vector2(d)
				elif w == 1 and wd == 0:
					to_water -= Vector2(d) # desde el agua, hacia la tierra
				if wd == 2 or w == 2:
					near_ford = true
			if w == 2 or near_ford:
				continue
			if to_water != Vector2.ZERO:
				var reed_roll := (hsh / 37) % 100
				if reed_roll < (reed_pct if w == 0 else reed_pct * 2 / 3):
					kind = DetalleSuelo.JUNCOS
					var tw := to_water.normalized()
					# En tierra, contra el agua; en el agua, pegado a la orilla.
					ox = 0.5 + tw.x * (0.38 if w == 0 else 0.3) + float(hsh % 21 - 10) / 100.0
					oz = 0.5 + tw.y * (0.38 if w == 0 else 0.3) + float((hsh / 21) % 21 - 10) / 100.0
			# --- proceso/126 --- nenúfares: agua honda quieta a una o dos casillas de la orilla.
			if kind == -1 and w == 1 and lily_pct > 0 and not corriente.has(Vector2i(tx, ty)) and (hsh / 53) % 100 < lily_pct:
				var cerca := to_water != Vector2.ZERO
				if not cerca:
					for d2: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
						if map.in_bounds(tx + d2.x, ty + d2.y) and map.water[(ty + d2.y) * n + tx + d2.x] == 0:
							cerca = true
							break
				if cerca:
					var lp := Vector3(tx + ox, -0.17, ty + oz) # sobre el agua (WorldView: el plano está a -0,18)
					var lsc := 0.9 + float((hsh / 7) % 50) / 100.0
					var lb := (ty / BLOCK) * nb + tx / BLOCK
					lists[lb * kinds + DetalleSuelo.NENUFARES].append([Transform3D(Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(lsc, lsc, lsc)), lp), tx, ty, 0.9 + float((hsh / 13) % 20) / 100.0])
					continue
			# --- proceso/126 --- juncos densos: una segunda fila en tierra, a dos casillas del agua honda.
			if kind == -1 and w == 0 and reed2_pct > 0 and (hsh / 41) % 100 < reed2_pct:
				var tw2 := Vector2.ZERO
				for d2: Vector2i in [Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
					if map.in_bounds(tx + d2.x, ty + d2.y) and map.water[(ty + d2.y) * n + tx + d2.x] == 1:
						tw2 += Vector2(d2)
				if tw2 != Vector2.ZERO:
					kind = DetalleSuelo.JUNCOS
					var t2 := tw2.normalized()
					ox = 0.5 + t2.x * 0.3 + float(hsh % 21 - 10) / 100.0
					oz = 0.5 + t2.y * 0.3 + float((hsh / 21) % 21 - 10) / 100.0
			if kind == -1 and w != 0:
				continue
			if kind == -1:
				var l := DetalleSuelo.lush_at(lush, tx + 0.5, ty + 0.5, lush_k)
				if map.is_slope(tx, ty) or map.rock[ty * n + tx] != 0:
					if hsh % 100 < dens:
						kind = DetalleSuelo.PIEDRAS
				elif l > 0.35 and hsh % 100 < 80:
					kind = DetalleSuelo.FLORES if roll < flower_pct * 2 else DetalleSuelo.PASTO_ALTO
				elif hsh % 100 < dens:
					if roll < 10:
						kind = DetalleSuelo.PIEDRAS
					elif roll < 10 + flower_pct and dry < 0.6:
						kind = DetalleSuelo.FLORES
					elif roll < 14 + int(dry * 70.0):
						kind = DetalleSuelo.MATA_SECA
					else:
						kind = DetalleSuelo.MATA
			if kind == -1:
				continue
			var p := Vector3(tx + ox, 0, ty + oz)
			p.y = height_at(p.x, p.z) - 0.02
			var sc := (1.15 + float((hsh / 7) % 50) / 100.0) * grass_k
			var b := 0.85 + float((hsh / 13) % 25) / 100.0
			var blk := (ty / BLOCK) * nb + tx / BLOCK
			lists[blk * kinds + kind].append([Transform3D(Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(sc, sc, sc)), p), tx, ty, b])
	var meshes := []
	for kind in kinds:
		meshes.append(DetalleSuelo.mesh(kind, det))
	var gm := DetalleSuelo.material()
	gm.set_shader_parameter("map_size", float(n))
	gm.set_shader_parameter("wind", Ambiente.pct(det["viento"]))
	gm.set_shader_parameter("fog_on", false)
	for li in lists.size():
		var list: Array = lists[li]
		if list.is_empty():
			continue
		var kind := li % kinds
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = meshes[kind]
		mm.instance_count = list.size()
		for i in list.size():
			var it: Array = list[i]
			mm.set_instance_transform(i, it[0])
			mm.set_instance_color(i, Color(it[3], it[3], it[3]))
			_clutter_at[Vector2i(it[1], it[2])] = [mm, i, it[0]]
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = gm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 95.0 # de lejos no se ven y no se pagan
		add_child(mmi)
	# La niebla se crea después del detalle (setup); se le pasa al terminar.
	(func() -> void:
		if _fog_tex != null:
			gm.set_shader_parameter("fog_tex", _fog_tex)
			gm.set_shader_parameter("fog_on", fog_on)
			_niebla_params(gm)).call_deferred() # --- proceso 72 ---


## Peñascos: bloques de roca sobre las casillas que no se pasan, para que se lean
## como barrera y no como loma (docs/10).
func _build_crags() -> void:
	var map := sim.map
	var n := map.n
	var list: Array[Transform3D] = []
	for ty in n:
		for tx in n:
			if map.rock[ty * n + tx] == 0:
				continue
			var hsh := _hash(tx * 7919 + ty * 104729 + 5)
			var p := Vector3(tx + 0.5 + float(hsh % 40 - 20) / 100.0, 0, ty + 0.5 + float((hsh / 40) % 40 - 20) / 100.0)
			p.y = height_at(p.x, p.z) - 0.3
			var sc := 1.1 + float((hsh / 7) % 60) / 100.0
			var b := Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(sc, sc * (0.8 + float(hsh % 50) / 100.0), sc))
			list.append(Transform3D(b, p))
	if list.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Meshes.rock_mesh("penasco")
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.lod_bias = 0.3 # el peñasco generado tiene más polígonos que la caja procedural
	add_child(mmi)
	_penascos = mmi # --- proceso 115 --- la niebla también los tapa (era la «línea clara» de proceso/110)


func _build_resources() -> void:
	var kinds: Array = sim.terrain_def().get("arboles", [0, 1])
	var trees: Array[Array] = []
	for k in kinds:
		trees.append([])
	var bushes: Array = []
	for e in sim.entities:
		if not e.is_resource():
			continue
		match e.type:
			"arbol":
				trees[_hash(e.id) % trees.size()].append(e)
				_arboles[e.id] = true # --- fluidez 7 ---
			"arbusto":
				bushes.append(e)
			_:
				var mi := MeshInstance3D.new()
				mi.mesh = _resource_mesh(e)
				mi.position = to_world(e.x, e.y)
				mi.rotation.y = float(_hash(e.id) % 360) * PI / 180.0
				mi.scale = Vector3.ONE * _res_k(e)
				add_child(mi)
				visuals[e.id] = {"node": mi, "kind": "rock", "max": e.amount, "cur": mi.position, "prev": mi.position, "k0": _res_k(e)}
				_fauna(e, mi, visuals[e.id]) # --- montados (proceso/63) ---
				_rocas[e.id] = visuals[e.id] # --- proceso 79 ---
	# Árboles más altos que la gente, como en AoE4 (proceso/24, 4p; reglas.escala_visual).
	var ev: Dictionary = sim.data.reglas.get("escala_visual", {})
	var tk := Vector2(float(ev.get("arbol_ancho_pct", 100)), float(ev.get("arbol_alto_pct", 100))) / 100.0
	var bk := Vector2(float(ev.get("arbusto_ancho_pct", 100)), float(ev.get("arbusto_alto_pct", 100))) / 100.0
	if Vegetacion.lista():
		# --- realismo 2 (proceso/78) --- especie de la región de cada árbol, dos variantes, cerca y lejos
		var por_esp := {}
		for k in kinds.size():
			for e: SimEntity in trees[k]:
				var esp := Vegetacion.especie(region_en(e.tx, e.ty), int(kinds[k]))
				var key := "%s|%d" % [esp, _hash(e.id * 3 + 1) % Vegetacion.VARIANTES]
				if not por_esp.has(key):
					por_esp[key] = []
				por_esp[key].append(e)
		for key: String in por_esp:
			var pk := key.split("|")
			_trees.append_array(_make_mm(Vegetacion.arbol(pk[0], int(pk[1]), false), por_esp[key], tk, Vegetacion.arbol(pk[0], int(pk[1]), true)))
		_bushes = _make_mm(Vegetacion.arbusto(false), bushes, bk, Vegetacion.arbusto(true))
		_sotobosque(trees)
		return
	for k in kinds.size():
		_trees.append_array(_make_mm(Meshes.tree_mesh(int(kinds[k])), trees[k], tk))
	_bushes = _make_mm(Meshes.bush_mesh(), bushes, bk) # --- proceso 64 ---


## --- realismo 2 (proceso/78) --- Región del paisaje en una casilla: la del terreno, si tiene una
## propia, o la del pueblo de la base más cercana (como la fauna; data/arte_vegetacion.json).
func region_en(tx: int, ty: int) -> String:
	var civ := ""
	var best := -1
	for i in mini(sim.players.size(), sim.bases.size()):
		var b: Vector2i = sim.bases[i]
		var dx := tx - b.x
		var dy := ty - b.y
		if best < 0 or dx * dx + dy * dy < best:
			best = dx * dx + dy * dy
			civ = str(sim.players[i].get("civ", ""))
	return Vegetacion.region(civ, str(sim.skin))


## Plantas bajas en el borde del monte (ichu, helechos): una o ninguna por árbol que tenga
## casillas libres alrededor, en MultiMesh por trozo y región, sin sombra; de lejos no se dibujan.
func _sotobosque(trees: Array) -> void:
	var sb: Dictionary = Vegetacion.cfg().get("sotobosque", {})
	var listas := {}
	for grupo: Array in trees:
		for e: SimEntity in grupo:
			var reg := region_en(e.tx, e.ty)
			var d: Dictionary = sb.get(reg, sb.get("comun", {}))
			var hsh := _hash(e.id * 7 + 3)
			if hsh % 100 >= int(d.get("pct", 50)):
				continue
			var ang := float(hsh % 628) / 100.0
			var r := 0.45 + float((hsh / 628) % 40) / 100.0
			var p := to_world(e.x, e.y) + Vector3(cos(ang) * r, 0, sin(ang) * r)
			var tx := int(floor(p.x))
			var tz := int(floor(p.z))
			if not sim.map.in_bounds(tx, tz) or sim.map.is_water(tx, tz):
				continue
			p.y = height_at(p.x, p.z)
			var s := 0.75 + float((hsh / 7) % 50) / 100.0
			var key := "%s|%d|%d" % [reg, tx / CHUNK, tz / CHUNK]
			if not listas.has(key):
				listas[key] = []
			listas[key].append(Transform3D(Basis(Vector3.UP, ang * 3.0).scaled(Vector3(s, s * (0.85 + float(hsh % 30) / 100.0), s)), p))
	for key: String in listas:
		var lista: Array = listas[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = Vegetacion.sotobosque(key.split("|")[0])
		mm.instance_count = lista.size()
		for i in lista.size():
			mm.set_instance_transform(i, lista[i])
			mm.set_instance_color(i, Color.WHITE)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 70.0
		add_child(mmi)


## Árboles y arbustos en MultiMesh partidos en trozos de CHUNK casillas: con los modelos
## generados (más polígonos que los procedurales) así se descarta lo que queda fuera de
## cámara y cada trozo elige su nivel de detalle.
## `tk`: escala del ancho (x) y del alto (y).
func _make_mm(mesh: Mesh, list: Array, tk := Vector2.ONE, lejos: Mesh = null) -> Array:
	var groups := {}
	for e in list:
		var key := Vector2i(e.tx / CHUNK, e.ty / CHUNK)
		if not groups.has(key):
			groups[key] = []
		groups[key].append(e)
	var out: Array = []
	# --- realismo 2 (proceso/78) --- con malla de lejos: dos MultiMesh por trozo que se turnan por
	# la distancia a la cámara (data/arte_vegetacion.json → lod, por la distancia del detalle).
	var lod: Dictionary = Vegetacion.cfg().get("lod", {})
	var desde := float(lod.get("lejos_desde", 34)) * AldeanoAnimado.lod_k
	var margen := float(lod.get("margen", 4))
	for key in groups:
		var part: Array = groups[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = part.size()
		var mm2: MultiMesh = null
		if lejos != null:
			mm2 = MultiMesh.new()
			mm2.transform_format = MultiMesh.TRANSFORM_3D
			mm2.use_colors = true
			mm2.mesh = lejos
			mm2.instance_count = part.size()
		for i in part.size():
			var e: SimEntity = part[i]
			var hsh := _hash(e.id)
			var s := 0.82 + float(hsh % 45) / 100.0
			var jitter := Vector3(float(hsh % 7 - 3) * 0.04, 0, float((hsh / 7) % 7 - 3) * 0.04)
			var p := to_world(e.x, e.y) + jitter
			p.y = height_at(p.x, p.z)
			# Giro libre, alto un poco distinto del ancho y una leve inclinación.
			var la := float((hsh / 11) % 628) / 100.0
			var lean := Basis(Vector3(cos(la), 0, sin(la)), float((hsh / 13) % 5) * 0.015)
			var b := lean * Basis(Vector3.UP, float(hsh % 628) / 100.0).scaled(Vector3(s * tk.x, s * tk.y * (0.9 + float(hsh % 23) / 100.0), s * tk.x))
			var t := Transform3D(b, p)
			mm.set_instance_transform(i, t)
			var tono := _tono_arbol(hsh)
			mm.set_instance_color(i, tono)
			_res_slot[e.id] = [mm, i, t, e.tx, e.ty, -1, tono, mm2]
			if mm2 != null:
				mm2.set_instance_transform(i, t)
				mm2.set_instance_color(i, tono)
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.lod_bias = 0.2
		add_child(mmi)
		out.append(mmi)
		if mm2 != null:
			mmi.visibility_range_end = desde
			mmi.visibility_range_end_margin = margen
			var mmi2 := MultiMeshInstance3D.new()
			mmi2.multimesh = mm2
			mmi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mmi2.visibility_range_begin = desde
			mmi2.visibility_range_begin_margin = margen
			add_child(mmi2)
			out.append(mmi2)
	return out


## --- realismo 2 (proceso/78) --- Transformación de un árbol o arbusto en sus dos MultiMesh.
static func _slot_xf(slot: Array, t: Transform3D) -> void:
	(slot[0] as MultiMesh).set_instance_transform(slot[1], t)
	if slot.size() > 7 and slot[7] != null:
		(slot[7] as MultiMesh).set_instance_transform(slot[1], t)


## --- realismo (proceso/76) --- Valor y tibieza un poco distintos de un árbol a otro, para que
## el monte no sea un solo verde (data/ambiente.json → realismo.arboles; blanco sin realismo).
func _tono_arbol(hsh: int) -> Color:
	var ar: Dictionary = Ambiente.of(sim.skin).get("realismo", {}).get("arboles", {})
	if ar.is_empty() or not Ambiente.realismo_on:
		return Color.WHITE
	var lo := Ambiente.pct(ar.get("valor_min", 100))
	var hi := Ambiente.pct(ar.get("valor_max", 100))
	var v := lo + (hi - lo) * float((hsh / 17) % 100) / 99.0
	var tib := Ambiente.pct(ar.get("tibio_max", 0)) * float((hsh / 1700) % 100) / 99.0
	return Color(v * (1.0 + tib), v, v * (1.0 - tib))


static func _hash(v: int) -> int:
	var x := (v * 2654435761) & 0xffffffff
	x ^= x >> 15
	return x & 0x7fffffff


func _make_visual(e: SimEntity) -> Dictionary:
	var root := Node3D.new()
	var team := Palette.team(e.owner)
	var v := {"node": root, "type": e.type, "owner": e.owner}
	if e.is_unit():
		var msize := 2.6 if e.def.get("elefante", false) else (1.7 if e.def.get("montado", false) else 0.9)
		var body: Node3D = null
		var bk := _unit_k
		var cuad := _cuadrupedo(e, team) # --- montados (proceso/63) ---
		if cuad != null:
			v["cuad"] = cuad
			body = cuad.node
			bk = 1.0
		# Gente animada (KayKit; proceso/27-animaciones): aldeanos y soldados a pie, persona de
		# alto 1, a la escala de la gente.
		elif AldeanoAnimado.usa(e.def, e.type):
			var civ := str(sim.players[e.owner].get("civ", "")) if e.owner >= 0 and e.owner < sim.players.size() else ""
			var tropa: Dictionary = _age_cfg(e.owner, _age_of(e.owner)).get("tropa", {})
			var av := AldeanoAnimado.crear(sim.dp(e.owner).civ.get("estilo", {}), team, FIGURE_H * _unit_k, civ, e.type, e.def, tropa, e.id)
			v["anim"] = av
			var sx := AldeanoAnimado.sexo(e.id, e.def) # --- aldeanos por retrato ---
			if sx != "" and not av.tropa:
				AldeanoAnimado.vestir(av, civ, sx, _age_of(e.owner))
				v["sexo"] = sx
				v["civ"] = civ
				v["anim_age"] = _age_of(e.owner) # la ropa cambia con la edad
			if av.tropa:
				v["anim_age"] = _age_of(e.owner) # el equipo cambia con la edad
			body = av.node
			bk = FIGURE_H * _unit_k
		else:
			body = _model_for(e.owner, e.type, msize, true, team)
			if body == null and e.def.has("modelo"): # --- proceso/97 --- el ariete de campo usa el del taller
				body = _model_for(e.owner, String(e.def["modelo"]), msize, true, team)
		if body == null and e.owner >= 0 and e.owner < sim.players.size(): # --- proceso/116 --- ariete, catapulta y cañón de Blender
			var am := AsedioModelo.modelo_de(str(sim.players[e.owner].get("civ", "")), e.type, e.def)
			if am != "":
				body = AsedioModelo.armar(am, str(sim.dp(e.owner).civ.get("estilo", {}).get("forma", "")), team)
				if body != null:
					v["asedio"] = body
					bk *= FIGURE_H / MAQUETA_H # a la escala de la maqueta, como antes
		if body == null:
			body = MeshInstance3D.new()
			(body as MeshInstance3D).mesh = unit_mesh_for(e)
			v["age"] = _age_of(e.owner) # la maqueta cambia de equipo con la edad
			# La gente de maqueta, al alto de la persona generada (proceso/24, 4p): el cuerpo mide
			# lo mismo que el aldeano y la lanza sobresale. El elefante, la corte móvil y los
			# animales ya tienen su tamaño.
			if not (e.def.get("animal", false) or e.def.get("elefante", false) or e.def.has("despliega_en")):
				bk *= FIGURE_H / MAQUETA_H
		v["k"] = bk
		body.scale = Vector3.ONE * bk
		root.add_child(body)
		# --- realismo (proceso/76) --- sin el disco del color del equipo: el color va en la ropa
		# y en los estandartes, como AoE4 (Meshes.team_disc queda para quien lo pida).
		var carry := MeshInstance3D.new()
		carry.mesh = Meshes.box(0.2, 0.18, 0.16)
		carry.position = Vector3(0, 0.5, -0.2)
		carry.visible = false
		body.add_child(carry)
		# Silueta del color del equipo cuando la tapa un árbol o un edificio (proceso/24, 4p).
		# --- montados --- un animal grande se tapa a sí mismo más que la mano o el escudo
		var sil := _silueta(team, maxf(0.35, cuad.s * float(cuad.md["h0"]) * 0.9) if cuad != null else 0.35)
		if not v.has("asedio"): # --- proceso/116 --- la máquina se tapa a sí misma (techo, tronco): la silueta la pintaba por dentro
			_each_geo(body, func(g: GeometryInstance3D) -> void: g.material_overlay = sil)
		var rr := maxf(0.85, e.radius / 500.0 + 0.3) * float(Overlay.mundo().get("anillo", {}).get("radio_pct", 100)) / 100.0
		var ring := _ring_sel(0, Vector2(rr, rr))
		root.add_child(ring)
		v.merge({"kind": "unit", "body": body, "carry": carry, "ring": ring, "yaw": 0.0, "lunge": 0.0, "spawn": 0.0, "phase": randf() * TAU})
	else:
		var found := MeshInstance3D.new()
		var cls := Piezas.clase(e.def)
		if cls == Piezas.Clase.NADA:
			found.mesh = Meshes.foundation_mesh(e.w, e.h)
		elif cls != Piezas.Clase.CAMPO and e.w == 1 and e.h == 1:
			_pieza_en[Vector2i(e.tx, e.ty)] = e.id
			_pieza_de[e.id] = [Vector2i(e.tx, e.ty), cls]
		root.add_child(found)
		var ring := _ring_sel(1, Vector2(e.w + 0.3, e.h + 0.3))
		root.add_child(ring)
		v.merge({"kind": "building", "found": found, "ring": ring, "pop": 0.0})
		_build_struct(e, v, _look(e))
		_settle_building(e, root)
		if cls == Piezas.Clase.MURO:
			_refrescar_vecinos(Vector2i(e.tx, e.ty))
		if e.def.get("sagrado", false):
			var flag := MeshInstance3D.new()
			flag.mesh = Meshes.box(0.05, 0.5, 0.6)
			flag.position = Vector3(0.18, 1.75, 0.3)
			var pole := MeshInstance3D.new()
			pole.mesh = Meshes.cyl(0.03, 0.03, 0.6, 6)
			pole.position = Vector3(0, 1.75, 0)
			pole.material_override = Meshes.mat(Palette.WOOD_BEAM)
			root.add_child(pole)
			root.add_child(flag)
			v["flag"] = flag
	root.position = to_world(e.x, e.y)
	add_child(root)
	v["cur"] = root.position
	v["prev"] = root.position
	return v


# --- montados (proceso/63-montados-y-animales) ---
## Caballo, elefante o animal animado de una unidad (CuadrupedoAnimado), con sus jinetes; null si
## se dibuja como antes (sin línea en data/arte_animaciones.json → montados, o --montados=0).
func _cuadrupedo(e: SimEntity, team: Color) -> CuadrupedoAnimado.Estado:
	var civ := str(sim.players[e.owner].get("civ", "")) if e.owner >= 0 and e.owner < sim.players.size() else ""
	var k := FIGURE_H * _unit_k # alto de una persona en el mundo
	if e.def.get("animal", false):
		var sp := Animales.rebano(civ)
		var md := CuadrupedoAnimado.especie(sp)
		if md.is_empty():
			return null
		return CuadrupedoAnimado.crear(md, _alto_especie(sp, md), team, CuadrupedoAnimado.pelaje_especie(sp, e.id)) # --- proceso/116 ---
	var m := CuadrupedoAnimado.montado_de(civ, e.type, e.def)
	if m.is_empty():
		return null
	var md := CuadrupedoAnimado._modelo(str(m["montura"]))
	var st := CuadrupedoAnimado.crear(md, float(md["alto_persona"]) * k, team, CuadrupedoAnimado.pelaje(str(m["montura"]), e.id)) # --- proceso 81 --- pelajes
	var style: Dictionary = sim.dp(e.owner).civ.get("estilo", {})
	if AldeanoAnimado.usa({"funcion": "civil"}):
		var tropa: Dictionary = _age_cfg(e.owner, _age_of(e.owner)).get("tropa", {})
		if m.has("jinete"):
			var fn := str(e.def.get("funcion", "choque"))
			var j := AldeanoAnimado.crear_jinete(style, team, k, civ, str(m["jinete"]), {"funcion": fn}, tropa, e.id)
			CuadrupedoAnimado.montar(st, j, "silla", k)
		if m.get("mahout", false):
			var mh := AldeanoAnimado.crear_jinete(style, team, k, civ, "aldeano", {"funcion": "civil"}, {}, e.id + 7919)
			AldeanoAnimado.vestir(mh, civ, "m", _age_of(e.owner))
			CuadrupedoAnimado.montar(st, mh, "cuello_asiento", k)
	return st


## Alto en el mundo de un animal: el de su silueta de siempre (o el del modelo propio).
func _alto_especie(sp: String, md: Dictionary) -> float:
	var e: Dictionary = CuadrupedoAnimado.cfg().get("especies", {}).get(sp, {})
	if e.has("modelo"):
		return float(md["alto_persona"]) * FIGURE_H * _unit_k * float(e.get("escala_pct", 100)) / 100.0
	return Animales.mesh(sp).get_aabb().size.y * _unit_k


## Caza y animales sueltos del mapa con esqueleto: el animal cuelga del nodo del recurso (que
## lleva la escala de la gente) y se queda quieto o pasta; al empezar a carnearlo, cae.
func _fauna(e: SimEntity, mi: MeshInstance3D, v: Dictionary) -> void:
	if e.type != "venado" and e.type != "rebano_salvaje":
		return
	var sp := _fauna_sp(e)
	var md := CuadrupedoAnimado.especie(sp)
	if md.is_empty():
		return
	var st := CuadrupedoAnimado.crear(md, _alto_especie(sp, md) / _unit_k, CuadrupedoAnimado.pelaje_especie(sp, e.id)) # --- proceso/116 ---
	if e.amount < int(v["max"]) or e.amount <= 0:
		CuadrupedoAnimado.morir(st)
	mi.mesh = null
	mi.add_child(st.node)
	v["cuad"] = st


static var _siluetas := {} # color del equipo -> ShaderMaterial


## Material de la silueta de una unidad tapada (shaders/silueta.gdshader), uno por equipo.
static func _silueta(team: Color, margen := 0.35) -> ShaderMaterial:
	var key := "%s_%.2f" % [team.to_html(), margen]
	if not _siluetas.has(key):
		var m := ShaderMaterial.new()
		m.shader = preload("res://src/game/shaders/silueta.gdshader")
		m.set_shader_parameter("color", Color(team.r, team.g, team.b, 0.6))
		m.set_shader_parameter("margen", margen)
		m.set_shader_parameter("golpe_color", EfectosCombate.col(EfectosCombate.cfg().get("golpe", {}).get("destello", {}).get("color", "#fff4dc"))) # --- proceso 72 ---
		_siluetas[key] = m
	return _siluetas[key]


## --- proceso 120 (M3) --- La silueta `sil` (o nada) con el velo del oculto en el pase siguiente.
static var _velos := {}
static func _velo(sil: Material) -> Material:
	var key := sil.get_instance_id() if sil != null else 0
	if not _velos.has(key):
		var sg: Dictionary = Overlay.mundo().get("sigilo", {})
		var m := ShaderMaterial.new()
		m.shader = preload("res://src/game/shaders/sigilo_velo.gdshader")
		var c := Color.from_string(str(sg.get("color", "c8f08a")), Color(0.78, 0.94, 0.54))
		m.set_shader_parameter("color", Vector3(c.r, c.g, c.b))
		m.set_shader_parameter("alfa", float(sg.get("alfa_pct", 55)) / 100.0)
		m.set_shader_parameter("borde", float(sg.get("borde", 2.0)))
		m.set_shader_parameter("manchas", float(sg.get("manchas_cm", 22)) / 100.0)
		m.set_shader_parameter("velocidad", float(sg.get("velocidad", 0.6)))
		if sil != null:
			var d := sil.duplicate() as Material
			d.next_pass = m
			m = d
		_velos[key] = m
	return _velos[key]


static var _models := {} # ruta -> PackedScene (o null si no existe)
const FIGURE_H := 1.25 # alto de una persona generada, antes de escala_visual.unidad_pct
const MAQUETA_H := 0.92 # alto de la persona de maqueta (CivMeshes._person: cabeza arriba a 0,92)
## Giro de los edificios generados (GLB): vienen con la puerta en +z, el lado que la cámara no
## ve (mira hacia +x+z, RtsCamera.YAW_DEG). Media vuelta, como las mallas procedurales
## (Meshes.face_camera); conserva la huella (proceso/24, 4e).
const GLB_FRENTE_YAW := PI


## Modelo GLB generado (assets/generados/modelos) declarado por la civilización en estilo.modelos.
## Se escala para que su mayor lado horizontal mida `size` y se apoya en el suelo.
func _model_for(owner: int, type: String, size: float, unit: bool, team := Color.WHITE) -> Node3D:
	var name: String = _modelo_de(owner, type)
	if name == "":
		return null
	if Recintos.es_recinto(name): # recinto armado por partes (proceso/65-recintos-locales)
		return Recintos.armar(name, size, team)
	if not unit:
		return glb_edificio(name, size, team)
	var path := "res://assets/generados/modelos/%s.glb" % name
	if not _models.has(path):
		_models[path] = load(path) if ResourceLoader.exists(path) else null
	var ps: PackedScene = _models[path]
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate()
	var box := _aabb(inst, Transform3D.IDENTITY)
	var horiz := maxf(box.size.x, box.size.z)
	if horiz <= 0.0001:
		return null
	var k := size / horiz
	var center := Vector2(box.position.x + box.size.x / 2.0, box.position.z + box.size.z / 2.0)
	var waist: Dictionary = {}
	if unit and box.size.y > horiz * 1.3:
		# Figura de pie (aldeanos, arqueros): se escala por la altura, no por la herramienta o
		# el arco que sobresale, y se centra en la cintura; así mide lo mismo que la maqueta
		# y la herramienta no la corre del disco (proceso/19-arte-y-sonido).
		k = FIGURE_H / box.size.y
		waist = _waist(path, inst, box)
		center = waist["c"]
	var holder := Node3D.new()
	if not unit:
		holder.position.y = -0.08 # asentado: apenas hundido en el suelo
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(-center.x * k, -box.position.y * k, -center.y * k)
	if unit:
		inst.rotation.y = 0.0
	holder.add_child(inst)
	if not waist.is_empty():
		# Faja del color del equipo, como el cinturón de la maqueta: se lee aunque el disco
		# quede tapado por un campo o por otras unidades.
		var band := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.86
		tm.outer_radius = 1.0
		tm.rings = 16
		tm.ring_segments = 6
		band.mesh = tm
		var r: Vector2 = waist["r"]
		band.scale = Vector3(r.x * k * 1.18, box.size.y * k * 1.0, r.y * k * 1.18)
		band.position = Vector3(0, float(waist["y"]) * k, 0) + Vector3(0, holder.position.y, 0)
		band.material_override = Meshes.mat(team, 0.7)
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(band)
		holder.set_meta("band", band)
	_each_geo(inst, func(g: GeometryInstance3D) -> void:
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_matte(g))
	return holder


## Nombre del modelo de un tipo: el de estilo.modelos del pueblo del dueño; para los neutrales del
## mapa (dueño -1), el de data/arte_base.json → modelos_neutrales (la feria, por el estilo del
## terreno: "mercado_neutral_feria|puerto|altura"; proceso/66-todo-en-3d-local).
func _modelo_de(owner: int, type: String) -> String:
	if owner < 0:
		var k := type
		if type == "mercado_neutral":
			k += "_" + str((sim.terrain_def().get("neutral", {}) as Dictionary).get("estilo", "feria"))
		return str(CivMeshes.base_cfg().get("modelos_neutrales", {}).get(k, ""))
	# --- proceso/118 --- la gramática de siluetas: el modelo rehecho (reemplazos) y los modelos listos
	# para los edificios que suma la etapa 2 (nuevos), si el pueblo todavía no declara uno.
	type = tipo_arte(owner, type)
	var n := str(sim.dp(owner).civ.get("estilo", {}).get("modelos", {}).get(type, ""))
	if n == "":
		n = Senales.nuevo(_civ_de(owner), type)
	return Senales.reemplazo(n)


## --- proceso/118 --- `--como=cuartel:campo_tiro` (solo las hojas de lectura): el jugador 0 dibuja
## un tipo como si fuera otro (modelo y señal), para ver los modelos que suma la etapa 2.
static var como := {}


func tipo_arte(owner: int, type: String) -> String:
	return str(como.get(type, type)) if owner == 0 and not como.is_empty() else type


## Arma una vez los recintos de los pueblos en juego (proceso/65-recintos-locales): las mallas y
## las piezas quedan en caché y el primer recinto terminado no traba un cuadro.
func _precalentar_recintos() -> void:
	var mg := CivMeshes.margin()
	for i in sim.players.size():
		var dd := sim.dp(i)
		var modelos: Dictionary = dd.civ.get("estilo", {}).get("modelos", {})
		for t: String in modelos:
			var nombre := Senales.reemplazo(str(modelos[t])) # --- proceso/118 ---
			if not Recintos.es_recinto(nombre) or not dd.edificios.has(t):
				continue
			var tam: Array = dd.edificios[t].get("tam", [2, 2])
			var n := Recintos.armar(nombre, maxf(0.8, minf(float(tam[0]), float(tam[1])) - 2.0 * mg), Palette.team(i))
			if n != null:
				n.free()


## Edificio GLB generado, escalado a `size` en su lado horizontal mayor y apoyado en el suelo,
## con el color del equipo de su máscara (`equipo` false: sin teñir). También lo usan las piezas
## de los recintos (Recintos.armar).
static func glb_edificio(name: String, size: float, team: Color, equipo := true) -> Node3D:
	var path := "res://assets/generados/modelos/%s.glb" % name
	if not _models.has(path):
		_models[path] = load(path) if ResourceLoader.exists(path) else null
	var ps: PackedScene = _models[path]
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate()
	var box := _aabb(inst, Transform3D.IDENTITY)
	var horiz := maxf(box.size.x, box.size.z)
	if horiz <= 0.0001:
		return null
	var k := size / horiz
	var center := Vector2(box.position.x + box.size.x / 2.0, box.position.z + box.size.z / 2.0)
	var holder := Node3D.new()
	holder.position.y = -0.08 # asentado: apenas hundido en el suelo
	inst.scale = Vector3.ONE * k
	inst.position = Vector3(-center.x * k, -box.position.y * k, -center.y * k)
	holder.add_child(inst)
	_each_geo(inst, func(g: GeometryInstance3D) -> void:
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_matte(g))
	if MaterialEdificio.aplicar(inst, name, path, team if equipo else null): # --- materiales (proceso/93) ---
		return holder
	if equipo:
		_equipo_edificio(inst, name, path, team)
	return holder


static var _equipo_cfg := {}
static var _equipo_mats := {} # "<id del material>_<color>" -> ShaderMaterial
static var _equipo_masks := {} # ruta -> Texture2D


## Color del equipo en un edificio generado (proceso/58-edificios-locales): las telas, toldos y
## fajas que la referencia pintó en rojo plano toman el color del jugador con la máscara
## <modelo>_mascara.png (tools/mascara_equipo_3d.py --edificio) y equipo_3d.gdshader, como los
## aldeanos de Meshy. Sin entrada en data/modelos_equipo.json, el modelo queda como está.
static func _equipo_edificio(inst: Node3D, name: String, path: String, team: Color) -> void:
	if _equipo_cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/modelos_equipo.json"))
		_equipo_cfg = raw if raw is Dictionary else {"_vacio": true}
	var cfg: Dictionary = (_equipo_cfg.get("mascaras", {}) as Dictionary).get(name, {})
	if cfg.is_empty():
		return
	var mpath := path.get_basename() + "_mascara.png"
	if not _equipo_masks.has(mpath):
		_equipo_masks[mpath] = load(mpath) if ResourceLoader.exists(mpath) else null
	var mask: Texture2D = _equipo_masks[mpath]
	if mask == null:
		return
	_each_geo(inst, func(g: GeometryInstance3D) -> void:
		if not g is MeshInstance3D or (g as MeshInstance3D).mesh == null:
			return
		var mi := g as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var base := mi.get_surface_override_material(i)
			if base == null:
				base = mi.mesh.surface_get_material(i)
			if not base is StandardMaterial3D or (base as StandardMaterial3D).albedo_texture == null:
				continue
			var key := "%d_%s" % [base.get_instance_id(), team.to_html()]
			if not _equipo_mats.has(key):
				var m := ShaderMaterial.new()
				m.shader = load("res://src/game/shaders/equipo_3d.gdshader")
				m.set_shader_parameter("textura", (base as StandardMaterial3D).albedo_texture)
				m.set_shader_parameter("mascara", mask)
				m.set_shader_parameter("equipo", team)
				m.set_shader_parameter("luz_ref", float(cfg.get("luz_ref", 0.08)))
				_equipo_mats[key] = m
			mi.set_surface_override_material(i, _equipo_mats[key]))


static var _waists := {} # ruta -> {c: centro xz, r: radios xz, y: alto de la cintura}, en coordenadas del modelo


## Cintura de una figura generada: los vértices a media altura de la cadera, sin la herramienta
## (se toma el percentil 70 de la distancia al centro, no el máximo).
static func _waist(path: String, inst: Node3D, box: AABB) -> Dictionary:
	if _waists.has(path):
		return _waists[path]
	var pts := PackedVector3Array()
	_collect_verts(inst, Transform3D.IDENTITY, pts)
	var y := box.position.y + box.size.y * 0.5
	var band := box.size.y * 0.05
	var xs: Array[float] = []
	var zs: Array[float] = []
	for p in pts:
		if absf(p.y - y) < band:
			xs.append(p.x)
			zs.append(p.z)
	var out := {"c": Vector2(box.position.x + box.size.x / 2.0, box.position.z + box.size.z / 2.0), "r": Vector2(0.1, 0.1) * box.size.y, "y": y - box.position.y}
	if xs.size() >= 8:
		xs.sort()
		zs.sort()
		var c := Vector2(xs[xs.size() / 2], zs[zs.size() / 2])
		var dx: Array[float] = []
		var dz: Array[float] = []
		for i in xs.size():
			dx.append(absf(xs[i] - c.x))
			dz.append(absf(zs[i] - c.y))
		dx.sort()
		dz.sort()
		var cap := box.size.y * 0.16
		out["c"] = c
		out["r"] = Vector2(minf(dx[int(dx.size() * 0.7)], cap), minf(dz[int(dz.size() * 0.7)], cap))
	_waists[path] = out
	return out


static func _collect_verts(n: Node, xf: Transform3D, out: PackedVector3Array) -> void:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var m := (n as MeshInstance3D).mesh
		for i in m.get_surface_count():
			for v: Vector3 in m.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
				out.append(t * v)
	for c in n.get_children():
		_collect_verts(c, t, out)


static var _matte_cache := {}


## Materiales mates como la maqueta: sin metal, rugosos y un poco más claros.
static func _matte(g: GeometryInstance3D) -> void:
	if not g is MeshInstance3D or (g as MeshInstance3D).mesh == null:
		return
	var mi := g as MeshInstance3D
	for i in mi.mesh.get_surface_count():
		var m := mi.mesh.surface_get_material(i)
		if not m is StandardMaterial3D:
			continue
		if not _matte_cache.has(m):
			var c := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
			c.metallic = 0.0
			c.roughness = 0.92
			c.metallic_specular = 0.2
			c.albedo_color = Color(1.18, 1.15, 1.1)
			c.cull_mode = BaseMaterial3D.CULL_DISABLED # las mallas generadas son de una sola cara
			_normal_derivada(c) # --- realismo 2 (proceso/78) ---
			_matte_cache[m] = c
		mi.set_surface_override_material(i, _matte_cache[m])


## --- realismo 2 (proceso/78) --- Normal derivada del color (tools/normales_modelos.py): si la
## textura de un edificio tiene su <textura>_n.jpg al lado, relieve de juntas, tejas y vetas.
static var normal_modelos := true
static var _normal_k := -1.0


static func _normal_derivada(c: StandardMaterial3D) -> void:
	if not normal_modelos or c.albedo_texture == null or c.albedo_texture.resource_path.is_empty():
		return
	var np := c.albedo_texture.resource_path.get_basename() + "_n.jpg"
	if not ResourceLoader.exists(np):
		return
	if _normal_k < 0.0:
		var md: Dictionary = Ambiente.of("").get("modelos", {})
		_normal_k = float(md.get("normal_pct", 60)) / 100.0
	c.normal_enabled = true
	c.normal_texture = load(np)
	c.normal_scale = _normal_k


static func _aabb(n: Node, xf: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var b := t * (n as MeshInstance3D).mesh.get_aabb()
		out = b
		first = false
	for c in n.get_children():
		var cb := _aabb(c, t)
		if cb.size == Vector3.ZERO:
			continue
		out = cb if first else out.merge(cb)
		first = false
	return out


static func _each_geo(n: Node, f: Callable) -> void:
	if n is GeometryInstance3D:
		f.call(n)
	for c in n.get_children():
		_each_geo(c, f)


## Escala coherente (docs/10, paso 5; proceso/24-tras-la-segunda-ronda/4p-escala.md): cada
## edificio llega al menos al alto de su categoría (reglas.escala_visual.altura_min_cm), medido en
## el cuerpo, sin estandartes. 0 si el tipo no tiene categoría.
func _want_h(e: SimEntity) -> float:
	return _want_h_of(e.owner, e.type, e.def, e.capital)


func _want_h_of(owner: int, type: String, def: Dictionary, capital: bool) -> float:
	var ev: Dictionary = sim.data.reglas.get("escala_visual", {})
	var mins: Dictionary = ev.get("altura_min_cm", {})
	var cat := ""
	var dd := sim.dp(owner)
	if def.get("maravilla", false): # --- paso 7 ---
		cat = "maravilla"
	elif capital or type == dd.civ.get("inicio_edificio", "centro") or type == "centro":
		cat = "capital"
	elif type == "casa" or type == dd.civ.get("casa", ""):
		cat = "casa"
	elif type.begins_with("torre") or def.get("torre", false) or def.get("fortaleza", false): # --- paso 4 ---
		cat = "torre"
	elif def.get("mercado", false): # --- veterano ronda 5 --- (el mercado no se levantaba)
		cat = "mercado"
	else:
		for row in dd.hitos:
			if (row as Array).has(type):
				cat = "hito"
		if cat == "" and def.has("produce"):
			cat = "produccion"
	if cat == "" or not mins.has(cat) or def.get("transitable", false):
		return 0.0
	return float(mins[cat]) / 100.0


## Modelo generado: se estira parejo hasta el alto de la categoría. `h`: alto del modelo en la
## edad I, así lo que crece con la edad no se pierde al estirar.
func _stretch_k(e: SimEntity, h: float) -> float:
	var want := _want_h(e)
	if want <= 0.0 or h < 0.3:
		return 1.0
	var ev: Dictionary = sim.data.reglas.get("escala_visual", {})
	# --- veterano ronda 5 --- tope propio de un modelo (la ruka: domo bajo)
	var modelo: String = _modelo_de(e.owner, e.type)
	# C-106: el tope vale también para el modelo del pipeline del mismo nombre («local/mapuches_casa»).
	var topes: Dictionary = ev.get("estirar_modelo_max_por_modelo", {})
	var tope := float(topes.get(modelo, topes.get(modelo.get_file(), ev.get("estirar_modelo_max_pct", 150))))
	return clampf(want / h, 1.0, tope / 100.0)


## Maqueta: cómo subir muros y techos hasta el alto de la categoría (Meshes.levante), calculado
## con el cuerpo de la edad I. Los hitos pueden poner su propio tope (data/arte_hitos.json →
## levantar_max_pct: los chatos, como el ushnu, no se vuelven pirámides).
## `age`: la edad que se dibuja (el baluarte bajo de algunos pueblos no se levanta a torre).
func _lev_for(owner: int, type: String, def: Dictionary, capital: bool, age: int) -> Dictionary:
	var want := _want_h_of(owner, type, def, capital)
	if want <= 0.0:
		return {}
	if type == "torre" and str(_age_cfg(owner, age).get("torre", "")) in CivMeshes.arte().get("torres_bajas", []):
		return {}
	var ev: Dictionary = sim.data.reglas.get("escala_visual", {})
	var kmax := float(ev.get("estirar_max_pct", 150)) / 100.0
	var art: String = def.get("arte", type) if def.get("maravilla", false) else type # --- paso 7 ---
	if HitosMeshes.has(art):
		kmax = minf(kmax, float(HitosMeshes.data()[art].get("levantar_max_pct", kmax * 100.0)) / 100.0)
	var h1 := CivMeshes.alto_cuerpo(building_mesh_for(owner, type, def, 1, {}))
	return Meshes.levante(h1, want, float(ev.get("zocalo_cm", 40)) / 100.0, float(ev.get("techo_pct", 50)) / 100.0, kmax)


# ---------------------------------------------------------------- Aspecto por edad y obra

## Edad del dueño (1 a 4); los neutrales, la I.
func _age_of(owner: int) -> int:
	if owner < 0 or owner >= sim.players.size():
		return 1
	return int(sim.players[owner].get("age", 1))


## Aspecto del pueblo del dueño en una edad (data/arte_edades.json).
func _age_cfg(owner: int, age: int) -> Dictionary:
	if owner < 0 or owner >= sim.players.size():
		return {}
	var style: Dictionary = sim.dp(owner).civ.get("estilo", {})
	return CivMeshes.age_cfg(str(sim.players[owner].get("civ", "")), str(style.get("forma", "")), age)


## Qué se dibuja: "f<edad>" terminado, "o<etapa>_<edad>" en obra (etapas de data/arte_edades.json).
func _look(e: SimEntity) -> String:
	var age := _age_of(e.owner)
	if e.built:
		return "f%d" % age
	var pct := 100 * e.progress / maxi(1, e.build_time)
	var stage := 0
	for t in CivMeshes.arte().get("obra", {}).get("etapas_pct", [33, 66]):
		if pct >= int(t):
			stage += 1
	return "o%d_%d" % [stage, age]


## Arma el cuerpo del edificio para `look`. Terminado: el modelo generado (con los adornos de
## la edad) o la maqueta de la edad. En obra: siempre la maqueta, cortada a la altura de la
## etapa, con andamio y material. Se rehace solo cuando cambia la etapa o la edad.
func _build_struct(e: SimEntity, v: Dictionary, look: String) -> void:
	var old: Node3D = v.get("struct")
	if old != null and is_instance_valid(old):
		old.queue_free()
	v["look"] = look
	v["fog_drawn"] = -1
	var cls := Piezas.clase(e.def)
	if cls != Piezas.Clase.NADA and piezas_on:
		_build_pieza(e, v, look, cls)
		return
	var age := _age_of(e.owner)
	var cfg := _age_cfg(e.owner, age)
	var mg := CivMeshes.margin()
	var outer := Node3D.new()
	var team := Palette.team(e.owner)
	var model: Node3D = null
	v.erase("obra")
	v["ruina"] = EstadoEdificio.familias_de(_modelo_de(e.owner, e.type), _civ_de(e.owner)) # --- proceso/114 ---
	# --- animación pulida (proceso/71) --- en obra, el modelo local con cimiento, andamio y telas
	var obra_local: bool = not e.built and Pulido.obra_local() and not (e.def.get("linea", false) or e.def.get("puerta", false) or e.def.get("transitable", false)) \
			and _modelo_de(e.owner, e.type) != "" and not (cfg.get("sin_modelo", []) as Array).has(e.type)
	# --- proceso/118 --- la señal de papel: el modelo se achica y se corre atrás para dejarle el patio
	var mod_aj := Senales.reemplazo(str((cfg.get("modelos", {}) as Dictionary).get(e.type, ""))) # el de la edad, si tiene (el centro etíope de la IV)
	if mod_aj == "":
		mod_aj = _modelo_de(e.owner, e.type)
	var aj: Dictionary = Senales.ajuste(_civ_de(e.owner), tipo_arte(e.owner, e.type), mod_aj) if e.owner >= 0 else {}
	var est_centro: Array = [] # --- proceso/121 --- [modelo, cuerpo, pueblo, forma] si el centro lleva estandartes
	if e.built or obra_local:
		var esc := minf(1.0, float(cfg.get("escala_pct", 100)) / 100.0)
		var esc1 := minf(1.0, float(_age_cfg(e.owner, 1).get("escala_pct", 100)) / 100.0)
		var cerco := 0.2 if cfg.has("cerco") and (CivMeshes._is_center(e.type, e.def) or e.capital) else 0.0
		var body := maxf(0.8, minf(e.w, e.h) - 2.0 * mg - cerco) * float(aj.get("cuerpo", 1.0))
		# sin_modelo: en esa edad el tipo deja el modelo generado y usa la maqueta (el centro
		# etíope en Gondar pasa de la tienda real al castillo; proceso/24, 4i).
		# --- proceso/116 --- modelos.<tipo>: el modelo propio de esa edad (el centro etíope de Gondar).
		var mod_edad := Senales.reemplazo(str((cfg.get("modelos", {}) as Dictionary).get(e.type, "")))
		MaterialEdificio.edad = age if e.owner >= 0 else 1 # --- proceso/125 --- muros y techos de la edad
		if mod_edad != "" and Recintos.es_recinto(mod_edad) and Recintos.existe(mod_edad):
			model = Recintos.armar(mod_edad, body * esc, team)
		elif not (cfg.get("sin_modelo", []) as Array).has(e.type):
			model = _model_for(e.owner, e.type, body * esc, false, team)
		MaterialEdificio.edad = 1
		if model != null:
			if cfg.has("modelo_tinte"):
				_tint(model, Color(cfg["modelo_tinte"]))
			var top := _aabb(model, Transform3D.IDENTITY).end.y # el techo, sin el estandarte
			model.rotation.y = GLB_FRENTE_YAW
			var h := _aabb(model, Transform3D.IDENTITY).size.y
			var k := 1.0 if model.has_meta("recinto") else _stretch_k(e, h * esc1 / maxf(esc, 0.01))
			var alto := float(cfg.get("alto_pct", 100)) / 100.0
			model.scale.y *= k * alto
			model.position.z += float(aj.get("atras", 0.0)) * e.h # el frente del modelo mira a -z (media vuelta)
			outer.add_child(model)
			if obra_local: # --- animación pulida ---
				v["obra"] = Pulido.obra(outer, model, int(look.substr(1, 1)), e.w, e.h, cfg, _civ_de(e.owner), e.id)
				(v["node"] as Node3D).add_child(outer)
				v["struct"] = outer
				return
			# El estandarte va aparte: no se estira con el modelo (media vuelta, como el modelo).
			var flag_at := Node3D.new()
			flag_at.rotation.y = GLB_FRENTE_YAW
			# --- proceso/121 --- los estandartes de tela como parte del modelo: en el centro, colgados del
			# frente y en el techo (data/arte_estandartes.json); en los demás, la bandera de asta.
			var civ_e := _civ_de(e.owner)
			var forma_e := str(sim.dp(e.owner).civ.get("estilo", {}).get("forma", "")) if e.owner >= 0 else ""
			var es_centro := e.owner >= 0 and (Senales.papel(civ_e, tipo_arte(e.owner, e.type)) == "centro" or CivMeshes._is_center(e.type, e.def))
			if es_centro and Estandartes.activo():
				est_centro = [model, body * esc, civ_e, forma_e] # se arman al final, con el cerco (los rayos lo ven)
			elif CivMeshes.bandera_para(e.type, e.def) and not bool(aj.get("sin_bandera", false)): # --- fluidez 7 --- solo donde importa y más chico (proceso/118: el mástil del centro ya lo lleva)
				if e.owner >= 0 and Estandartes.activo():
					Estandartes.armar_en_huella(flag_at, Estandartes.lista_de(mod_aj, "produccion"), e.w, e.h, civ_e, forma_e, team, Emblemas.de(e.owner), e.id)
				else:
					Meshes.bandera_k = CivMeshes.bandera_escala()
					Meshes.team_banner(flag_at, Vector3(e.w * 0.42, 0, -e.h * 0.42), team)
					Meshes.bandera_k = 1.0
			outer.add_child(flag_at)
			var dm: ArrayMesh = null if model.has_meta("recinto") else CivMeshes.decor(e.type, e.def, team, cfg, e.w, e.h, top * k * alto, body * esc)
			if dm != null:
				var di := MeshInstance3D.new()
				di.mesh = dm
				outer.add_child(di)
	if model == null:
		# Se suben muros y techos, no se estira todo: puertas, cercos y estandartes quedan a la
		# escala de la gente (Meshes.levantar).
		var fin := building_mesh_for(e.owner, e.type, e.def, age, _lev_for(e.owner, e.type, e.def, e.capital, age))
		var k := 1.0
		var mi := MeshInstance3D.new()
		outer.add_child(mi)
		if e.built:
			mi.mesh = fin
		else:
			var stage := int(look.substr(1, 1))
			var cuts: Array = CivMeshes.arte().get("obra", {}).get("corte_pct", [14, 50, 82])
			var top := fin.get_aabb().end.y
			var cut := top * float(cuts[clampi(stage, 0, cuts.size() - 1)]) / 100.0
			var linea: bool = e.def.get("linea", false) or e.def.get("puerta", false) or e.def.get("transitable", false)
			# --- proceso/114 --- la maqueta también sube de a poco, con andamio y tierra (como los modelos)
			if Pulido.obra_local() and not linea:
				mi.mesh = fin
				v["obra"] = Pulido.obra(outer, mi, stage, e.w, e.h, cfg, _civ_de(e.owner), e.id)
				(v["node"] as Node3D).add_child(outer)
				v["struct"] = outer
				return
			mi.mesh = Meshes.clip_below(fin, cut)
			if not linea:
				var ex := MeshInstance3D.new()
				ex.mesh = CivMeshes.obra(stage, e.w, e.h, cut * k, cfg)
				outer.add_child(ex)
	# --- proceso/118 --- las señales de papel (data/arte_siluetas.json), al frente, hacia la cámara
	if e.built and not aj.is_empty():
		var sn := Senales.armar(aj, _civ_de(e.owner), str(sim.dp(e.owner).civ.get("estilo", {}).get("forma", "")), e.w, e.h, team)
		if sn != null:
			sn.rotation.y = GLB_FRENTE_YAW
			outer.add_child(sn)
	# --- proceso/116 --- el cerco del centro con el kit de murallas (no en los recintos, que traen el suyo)
	if e.built and e.owner >= 0 and (CivMeshes._is_center(e.type, e.def) or e.capital) and not (model != null and model.has_meta("recinto")):
		var ck := CivMeshes.cerco_kit(cfg, _civ_de(e.owner), str(sim.dp(e.owner).civ.get("estilo", {}).get("forma", "")), e.w, e.h, team)
		if ck != null:
			outer.add_child(ck)
	# --- proceso/121 --- los estandartes del centro: colgados del frente (del muro o del cerco) y en el techo
	if not est_centro.is_empty():
		var cerco_n: Node3D = null
		for c in outer.get_children():
			if c != est_centro[0] and c is Node3D and String(c.name).begins_with("cerco"):
				cerco_n = c
		Estandartes.armar_en_modelo(outer, est_centro[0], GLB_FRENTE_YAW, mod_aj, Estandartes.lista_de(mod_aj, "centro"), est_centro[1],
				est_centro[2], est_centro[3], team, Emblemas.de(e.owner), e.id, cerco_n)
	# --- proceso/125 --- la base que crece por edad: la utilería de la edad, la plaza del centro y los
	# estandartes que se suman en los hitos y el centro (todo dentro del cuerpo: se rehace al subir)
	if e.built and piezas_on and not e.def.get("sagrado", false) and not e.def.get("transitable", false):
		var civ_b := _civ_de(e.owner)
		Utileria.vestir(outer, e, civ_b, age)
		if e.owner >= 0:
			var forma_b := str(sim.dp(e.owner).civ.get("estilo", {}).get("forma", ""))
			var centro_b := CivMeshes._is_center(e.type, e.def) or e.capital
			if centro_b:
				BasePorEdad.plaza(outer, civ_b, age, e.w, e.h, CAPA_SUELO)
			if centro_b or e.def.get("hito", false):
				BasePorEdad.estandartes(outer, "centro" if centro_b else "hito", age, e.w, e.h, civ_b, forma_b, team, Emblemas.de(e.owner), e.id, GLB_FRENTE_YAW)
	(v["node"] as Node3D).add_child(outer)
	v["struct"] = outer


# --- proceso 64 --- Piezas por casillas: muros, puertas, torres, caminos, campos y andenes.

## Cuerpo de una pieza por casillas (Piezas): sigue el suelo y se une con sus vecinos.
func _build_pieza(e: SimEntity, v: Dictionary, look: String, cls: int) -> void:
	var outer := Node3D.new()
	var o := to_world(e.x, e.y)
	var civ := _civ_de(e.owner)
	var obra := 1.0
	v.erase("obra")
	if not e.built:
		var cuts: Array = CivMeshes.arte().get("obra", {}).get("corte_pct", [14, 50, 82])
		obra = float(cuts[clampi(int(look.substr(1, 1)), 0, cuts.size() - 1)]) / 100.0
	match cls:
		Piezas.Clase.MURO:
			var con := _conexiones(Vector2i(e.tx, e.ty), cls, e.owner)
			var st := Piezas.estilo_muro(e.def, civ)
			v["ruina"] = EstadoEdificio.familias_de("", civ, str(st.get("estilo", ""))) # --- proceso/114 ---
			if MurallaKit.usar(st): # --- proceso 100 --- kit modular (piedra por piedra, de Blender)
				var pz := CivMeshes.pieza_muro(e.def)
				# --- proceso/114 --- en obra, entero y levantado de a poco (Pulido.revelar); torres y puertas con andamio
				outer.add_child(MurallaKit.armar(e, con, st, pz, Palette.team(e.owner), o, 1.0 if not e.built and Pulido.obra_local() else obra))
				if not e.built and Pulido.obra_local():
					var con_andamio := (EstadoEdificio.sec("obra").get("piezas_con_andamio", []) as Array).has(pz)
					v["obra"] = Pulido.obra_pieza(outer, int(look.substr(1, 1)), civ, e.id, con_andamio)
			else:
				var mi := MeshInstance3D.new()
				mi.mesh = Piezas.muro(e, con, civ, Palette.team(e.owner), o, obra)
				outer.add_child(mi)
		Piezas.Clase.CAMPO:
			var mi := MeshInstance3D.new()
			if Granjas.usar(): # --- proceso 109 --- el campo común (y el arrozal y el andén)
				mi.mesh = Granjas.campo(e, civ, sim.skin, o)
				v["campo"] = mi
			else:
				mi.mesh = Piezas.campo(e, civ, o)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if not e.def.get("permite_ladera", false) else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			outer.add_child(mi)
		Piezas.Clase.CAMINO:
			_pintar_caminos(Rect2i(e.tx - 2, e.ty - 2, 5, 5))
	(v["node"] as Node3D).add_child(outer)
	v["struct"] = outer


## ¿Hay en `t` una pieza que se une con una de clase `cls` del dueño `owner`? Los muros se unen
## con los del mismo dueño; los caminos, con cualquier camino y con las puertas.
func _une(t: Vector2i, cls: int, owner: int) -> bool:
	var id: int = _pieza_en.get(t, -1)
	if id < 0:
		return false
	var o: SimEntity = sim.by_id.get(id)
	if o == null or not o.alive:
		return false
	var oc := Piezas.clase(o.def)
	if cls == Piezas.Clase.CAMINO:
		return oc == Piezas.Clase.CAMINO or (oc == Piezas.Clase.MURO and o.def.get("puerta", false))
	return oc == Piezas.Clase.MURO and o.owner == owner


## Direcciones hacia los vecinos unidos: los cuatro lados y las diagonales sin esquina (un trazo
## en diagonal se une punta con punta; una esquina en L no suma la diagonal).
func _conexiones(t: Vector2i, cls: int, owner: int) -> Array:
	var out: Array = []
	for d in Piezas.ORTO:
		if _une(t + d, cls, owner):
			out.append(d)
	for d in Piezas.DIAG:
		if _une(t + d, cls, owner) and not _une(t + Vector2i(d.x, 0), cls, owner) and not _une(t + Vector2i(0, d.y), cls, owner):
			out.append(d)
	return out


## Los muros vecinos se rehacen para unirse (o soltarse) con la pieza de `t`.
func _refrescar_vecinos(t: Vector2i) -> void:
	for d in Piezas.ORTO + Piezas.DIAG:
		var id: int = _pieza_en.get(t + d, -1)
		var o: SimEntity = sim.by_id.get(id)
		var v: Dictionary = visuals.get(id, {})
		if o == null or v.is_empty() or Piezas.clase(o.def) != Piezas.Clase.MURO:
			continue
		_build_struct(o, v, v["look"])
		v["sig"] = -1 # --- proceso/114 --- el próximo tick le vuelve a poner la capa del daño


## Se fue una pieza de muro o camino: los vecinos se sueltan.
func _quitar_pieza(id: int) -> void:
	if not _pieza_de.has(id):
		return
	var pd: Array = _pieza_de[id]
	_pieza_de.erase(id)
	var t: Vector2i = pd[0]
	if int(_pieza_en.get(t, -1)) != id:
		return
	_pieza_en.erase(t)
	_refrescar_vecinos(t)
	if int(pd[1]) == Piezas.Clase.CAMINO:
		_pintar_caminos(Rect2i(t.x - 2, t.y - 2, 5, 5))


## Caminos pintados en el suelo (ground.gdshader → road_tex): R, losas del empedrado; G, huella de
## tierra (y los caminos en obra, rotos o en escombro); B, el corte de la losa y el desagüe del
## estilo. Cada píxel guarda la distancia al borde del camino más cercano, así los tramos se unen
## solos, también en diagonal, y siguen el terreno. --- proceso/111 --- El estilo sale del pueblo
## y de la edad del dueño (arte_piezas.json → caminos.<estilo>.por_edad); un tramo roto (bajo el
## corte de vida) pierde las losas y el escombro de uno destruido queda como tierra revuelta.
func _pintar_caminos(r: Rect2i) -> void:
	var n := sim.map.n
	var cc: Dictionary = Piezas.cfg()["caminos"]
	if _road_img == null:
		_road_res = int(cc.get("res", 6))
		_road_img = Image.create(n * _road_res, n * _road_res, false, Image.FORMAT_RGB8)
		_road_tex = ImageTexture.create_from_image(_road_img)
		ground_mat.set_shader_parameter("road_tex", _road_tex)
		ground_mat.set_shader_parameter("road_on", true)
		ground_mat.set_shader_parameter("road_stone", Color(String(cc["piedra"])))
		ground_mat.set_shader_parameter("road_joint", Color(String(cc["junta"])))
		ground_mat.set_shader_parameter("road_earth", Color(String(cc["tierra_color"])))
		ground_mat.set_shader_parameter("road_kerb", float(cc["empedrado"]["borde_cm"]) / 100.0 * 1.6)
		var ec: Dictionary = cc.get("escalinata", {}) # --- proceso 120 (M4) --- gradas en las laderas
		ground_mat.set_shader_parameter("road_escalon", float(ec.get("alto_cm", 9)) / 100.0)
		ground_mat.set_shader_parameter("road_escalon_desde", float(ec.get("pendiente_desde_pct", 10)) / 100.0)
		ground_mat.set_shader_parameter("road_escalon_k", float(ec.get("fuerza_pct", 0)) / 100.0)
	r = r.intersection(Rect2i(0, 0, n, n))
	var esc: Dictionary = cc.get("escombro", {})
	# Esqueleto de cada camino del área (y su borde): segmentos del centro a cada vecino unido.
	var esq := {}
	for j in range(r.position.y - 1, r.end.y + 1):
		for i in range(r.position.x - 1, r.end.x + 1):
			var t := Vector2i(i, j)
			var c := Vector2(i + 0.5, j + 0.5)
			var id: int = _pieza_en.get(t, -1)
			var o: SimEntity = sim.by_id.get(id)
			if o == null or not o.alive or Piezas.clase(o.def) != Piezas.Clase.CAMINO:
				# Escombro de un tramo destruido: tierra revuelta sin unir.
				if not esc.is_empty() and sim.map.in_bounds(i, j) and sim.map.road_broken[j * n + i] != 0 and sim.map.road[j * n + i] == 0:
					esq[t] = [c, [], float(esc.get("ancho_cm", 60)) / 200.0, false, 0.0, 0.0, false, 0.0, 0.0]
				continue
			var st := _estilo_camino(cc, o.owner)
			var segs: Array = []
			for d in _conexiones(t, Piezas.Clase.CAMINO, o.owner):
				segs.append(c + Vector2(d) * 0.5)
			var roto: bool = sim.map.in_bounds(i, j) and sim.map.road_broken[j * n + i] != 0
			var pav: bool = o.built and not roto and float(st.get("borde_cm", 0)) > 0.0
			esq[t] = [c, segs, float(st["ancho_cm"]) / 200.0, pav, float(st.get("orilla_cm", 0)) / 200.0 if o.built and not roto else 0.0,
				float(st.get("orilla_alfa", 0.0)), bool(st.get("solo_borde", false)), float(st.get("borde_cm", 0)) / 100.0, float(st.get("losa", 0.0))]
	var k := float(_road_res)
	for py in range(r.position.y * _road_res, r.end.y * _road_res):
		for px in range(r.position.x * _road_res, r.end.x * _road_res):
			var p := Vector2((px + 0.5) / k, (py + 0.5) / k)
			var tp := Vector2i(int(p.x), int(p.y))
			var best_e := 1e9
			var best: Array = []
			var g := 0.0
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var s: Array = esq.get(tp + Vector2i(di, dj), [])
					if s.is_empty():
						continue
					var c: Vector2 = s[0]
					var dmin := p.distance_to(c)
					for q: Vector2 in s[1]:
						dmin = minf(dmin, _dist_seg(p, c, q))
					if s[3]:
						if dmin - float(s[2]) < best_e:
							best_e = dmin - float(s[2])
							best = s
						if s[6]: # cordón de piedra con tierra adentro
							g = maxf(g, clampf(0.5 + (float(s[2]) - dmin) * 1.6, 0.0, 0.62))
					else:
						g = maxf(g, clampf(0.5 + (float(s[2]) - dmin) * 1.6, 0.0, 1.0))
					if float(s[4]) > 0.0: # orilla: tierra tenue (G entre 0,5 y 0,5 + alfa·0,07: manchas sueltas, sin rodadas)
						var vo := clampf((float(s[4]) - dmin) * 1.6, 0.0, 1.0)
						if vo > 0.0:
							g = maxf(g, 0.5 + vo * float(s[5]) * 0.07)
			var a := 0.0
			var bl := 0.0
			if not best.is_empty():
				a = clampf(0.5 - best_e * 1.6, 0.0, 1.0)
				if best[6] and -best_e > float(best[7]):
					a = 0.0
				bl = float(best[8])
			_road_img.set_pixel(px, py, Color(a, g, bl))
	_road_sucio = true


## --- proceso/111 --- Estilo del camino de `owner`: el de su pueblo y, si tiene `por_edad`, el de
## su edad.
func _estilo_camino(cc: Dictionary, owner: int) -> Dictionary:
	var key := String(Piezas.por_pueblo(cc["por_pueblo"], _civ_de(owner)))
	var st: Dictionary = cc[key]
	if st.has("por_edad"):
		var pe: Array = st["por_edad"]
		st = cc[String(pe[clampi(_age_of(owner) - 1, 0, pe.size() - 1)])]
	return st


## --- proceso/111 --- Repintar los caminos de `owner` (subió de edad): por tandas, en `preparar`.
var _road_pend: Array[Vector2i] = []


func _repintar_caminos_de(owner: int) -> void:
	for t: Vector2i in _pieza_en:
		var o: SimEntity = sim.by_id.get(_pieza_en[t])
		if o != null and o.alive and o.owner == owner and Piezas.clase(o.def) == Piezas.Clase.CAMINO:
			_road_pend.append(t)


static func _dist_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


## Matas del cultivo de un campo, cada una sobre su suelo (BaseLinda las hace crecer).
func cultivo_de(e: SimEntity) -> Mesh:
	return Piezas.cultivo(e, _civ_de(e.owner), (visuals[e.id]["node"] as Node3D).position)


## --- proceso 109 --- Matas de una granja (Granjas.cultivo): una MultiMesh sobre su suelo.
func granja_cultivo(e: SimEntity) -> MultiMeshInstance3D:
	return Granjas.cultivo(e, _civ_de(e.owner), (visuals[e.id]["node"] as Node3D).position)


## --- proceso 109 --- Frente de la cosecha de una granja: [punto, dirección de la hilera].
func granja_frente(e: SimEntity, orden: float) -> Array:
	return Granjas.frente(e, _civ_de(e.owner), orden)


static var _tint_cache := {}


## Tono de la edad sobre un modelo generado (data/arte_edades.json → modelo_tinte): más
## apagado en la edad I, más claro y limpio desde la III. Materiales compartidos por tono.
static func _tint(n: Node, tint: Color) -> void:
	_each_geo(n, func(g: GeometryInstance3D) -> void:
		if not g is MeshInstance3D or (g as MeshInstance3D).mesh == null:
			return
		var mi := g as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i)
			if m is ShaderMaterial: # color del equipo (proceso/58): el tono de la edad va en `tinte`
				var ks := "%d_%s" % [m.get_instance_id(), tint.to_html()]
				if not _tint_cache.has(ks):
					var sm := (m as ShaderMaterial).duplicate() as ShaderMaterial
					var t0: Color = sm.get_shader_parameter("tinte") if sm.get_shader_parameter("tinte") != null else Color(1.18, 1.15, 1.1)
					sm.set_shader_parameter("tinte", t0 * tint)
					_tint_cache[ks] = sm
				mi.set_surface_override_material(i, _tint_cache[ks])
				continue
			if not m is StandardMaterial3D:
				continue
			var key := "%d_%s" % [m.get_instance_id(), tint.to_html()]
			if not _tint_cache.has(key):
				var c := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				c.albedo_color = (m as StandardMaterial3D).albedo_color * tint
				_tint_cache[key] = c
			mi.set_surface_override_material(i, _tint_cache[key]))


## Escala de un recurso del mapa: la caza y los animales sueltos van a la escala de la gente
## (escala_visual.unidad_pct), como el rebaño; rocas y minas, no.
func _res_k(e: SimEntity) -> float:
	return _unit_k if e.type == "venado" or e.type == "rebano_salvaje" else 1.0


## Malla de un recurso del mapa. La caza y los animales sueltos toman la especie de la región:
## la del terreno, si tiene fauna propia, o la del pueblo de la base más cercana
## (data/arte_animales.json). Solo imagen: la simulación no sabe de especies.
func _resource_mesh(e: SimEntity) -> Mesh:
	if e.type != "venado" and e.type != "rebano_salvaje":
		return Meshes.rock_mesh(e.type)
	return Animales.mesh(_fauna_sp(e))


## Especie de la caza o del animal suelto (ver _resource_mesh).
func _fauna_sp(e: SimEntity) -> String:
	var civ := ""
	var best := -1
	for i in mini(sim.players.size(), sim.bases.size()):
		var b: Vector2i = sim.bases[i]
		var dx := e.tx - b.x
		var dy := e.ty - b.y
		if best < 0 or dx * dx + dy * dy < best:
			best = dx * dx + dy * dy
			civ = str(sim.players[i].get("civ", ""))
	return Animales.salvaje(e.type, civ, Ambiente.como(str(sim.skin)), _hash(e.id))


## Malla de unidad según la civilización del dueño (CivMeshes) o la de la capa común; las
## tropas cambian de equipo con la edad.
func unit_mesh_for(e: SimEntity) -> Mesh:
	if e.def.get("animal", false):
		# Rebaño con la silueta de la especie del pueblo (data/arte_animales.json).
		var civ := str(sim.players[e.owner].get("civ", "")) if e.owner >= 0 and e.owner < sim.players.size() else ""
		return Animales.mesh(Animales.rebano(civ))
	var style: Dictionary = sim.dp(e.owner).civ.get("estilo", {})
	if style.is_empty():
		return Meshes.unit_mesh(e.type, Palette.team(e.owner))
	var civ_u := str(sim.players[e.owner].get("civ", "")) if e.owner >= 0 and e.owner < sim.players.size() else "" # --- paso 6, par 3 ---
	return CivMeshes.unit(e.type, e.def, Palette.team(e.owner), style, _age_cfg(e.owner, _age_of(e.owner)), civ_u)


## Malla de edificio según la civilización y la edad (por defecto, la del dueño); los hitos
## eligen forma por opción y edad de destino. `lev`: cómo levantarla (Meshes.levante); sin
## darlo, el de su categoría, así la vista previa al colocar mide lo mismo que el edificio.
func building_mesh_for(owner: int, type: String, def: Dictionary, age: int = -1, lev: Variant = null) -> Mesh:
	if def.get("mercado_neutral", false): # --- comercio --- el neutral se ve según el terreno, con banderín ocre
		return Meshes.building_mesh("mercado_neutral_" + str((sim.terrain_def().get("neutral", {}) as Dictionary).get("estilo", "feria")), Palette.WEALTH.darkened(0.15))
	var dd := sim.dp(owner)
	var style: Dictionary = dd.civ.get("estilo", {})
	if def.has("se_arma"): # --- proceso/97 (B2) --- la obra de campo es la máquina misma, que se levanta en la obra
		var ut := String(def["se_arma"])
		var ud: Dictionary = dd.unidades.get(ut, {})
		if style.is_empty():
			return Meshes.unit_mesh(String(ud.get("modelo", ut)), Palette.team(owner))
		return CivMeshes.unit(ut, ud, Palette.team(owner), style, {}, str(sim.players[owner].get("civ", "")))
	if style.is_empty():
		return Meshes.building_mesh(type, Palette.team(owner))
	var variant := 0
	var tier := 0
	for row in dd.hitos.size():
		var idx: int = (dd.hitos[row] as Array).find(type)
		if idx >= 0:
			variant = idx
			tier = row
	if age < 0:
		age = _age_of(owner)
	if lev == null:
		lev = _lev_for(owner, type, def, false, age)
	return CivMeshes.building(type, def, Palette.team(owner), style, variant, tier, _age_cfg(owner, age), lev)


func _ring(shape: int, size: Vector2) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	mi.mesh = plane
	var m := Meshes.ring_material(Color.WHITE)
	m.set_shader_parameter("shape", shape)
	m.set_shader_parameter("size", size)
	m.set_shader_parameter("thickness", 0.07 if shape == 0 else 0.1)
	mi.material_override = m
	mi.position.y = 0.03
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	return mi


## --- realismo (proceso/76) --- Aro de selección fino y difuso, como AoE4
## (data/interfaz.json → mundo.anillo).
func _ring_sel(shape: int, size: Vector2) -> MeshInstance3D:
	var an: Dictionary = Overlay.mundo().get("anillo", {})
	var mi := _ring(shape, size)
	var m := mi.material_override as ShaderMaterial
	m.set_shader_parameter("thickness", float(an.get("grosor_unidad" if shape == 0 else "grosor_edificio", 0.07 if shape == 0 else 0.1)))
	m.set_shader_parameter("soft", float(an.get("suave", 0.0)))
	return mi


func _make_flag() -> Node3D:
	var root := Node3D.new()
	var pole := MeshInstance3D.new()
	pole.mesh = Meshes.cyl(0.03, 0.03, 1.4, 6)
	pole.position.y = 0.7
	pole.material_override = Meshes.mat(Palette.WOOD_BEAM)
	root.add_child(pole)
	var cloth := MeshInstance3D.new()
	cloth.mesh = Meshes.box(0.04, 0.4, 0.55)
	cloth.position = Vector3(0, 1.2, 0.28)
	cloth.material_override = Meshes.mat(Palette.team(local))
	root.add_child(cloth)
	return root


# ---------------------------------------------------------------- Ticks

## Con la simulación quieta, después de cada tick (o de cada lote de ticks del hilo de la
## simulación, proceso/79): visuales nuevas, la foto de lo que dibuja `dibujar` y los eventos.
## `posiciones`: falso en los ticks del medio de un lote (solo sus eventos); `pre`: id -> posición
## antes del último paso del lote (para interpolar ese último paso, como en un solo hilo).
func on_tick(events: Array, posiciones := true, pre: Dictionary = {}) -> void:
	if posiciones:
		var tn := Time.get_ticks_usec()
		_nuevas()
		us_pub[3] += Time.get_ticks_usec() - tn
		_publicar(pre)
		if vida != null: # --- proceso/125 --- con la simulación quieta
			vida.al_tick()
	for ev in events:
		match ev["t"]:
			"camino": # --- proceso/111 --- un tramo se rompió, se reparó o quedó el escombro
				_pintar_caminos(Rect2i(int(ev["x"]) - 2, int(ev["y"]) - 2, 5, 5))
			"camino_edad": # --- proceso/111 --- el dueño subió de edad: su camino cambia de aspecto
				_repintar_caminos_de(int(ev["p"]))
			"recurso_nuevo":
				# Recurso que aparece en la partida (la carne de un animal): la vista solo crea los del principio.
				var re: SimEntity = sim.by_id.get(ev["id"])
				if re != null and re.alive and not visuals.has(re.id):
					var mi := MeshInstance3D.new()
					mi.mesh = _resource_mesh(re)
					mi.position = to_world(re.x, re.y)
					mi.rotation.y = float(_hash(re.id) % 360) * PI / 180.0
					mi.scale = Vector3.ONE * _res_k(re)
					add_child(mi)
					visuals[re.id] = {"node": mi, "kind": "rock", "max": re.amount, "cur": mi.position, "prev": mi.position, "k0": _res_k(re)}
					_fauna(re, mi, visuals[re.id]) # --- montados (proceso/63) ---
					_rocas[re.id] = visuals[re.id] # --- proceso 79 ---
					_tick_roca(re, visuals[re.id])
			"died":
				_on_died(ev["id"], ev) # --- proceso 72 --- (con quién lo tiró)
			"absorbed":
				# Cabeza de ganado que entró al corral: se va sin animación de muerte.
				var av: Dictionary = visuals.get(ev["id"], {})
				_quitar_pieza(ev["id"]) # --- proceso 64 ---
				_rocas.erase(ev["id"]) # --- proceso 95 --- también la caza que se saca sin morir (remove_quietly)
				_fauna_viva.erase(ev["id"])
				if not av.is_empty():
					av["fuera"] = true # --- proceso 79 ---
					(av["node"] as Node3D).queue_free()
					visuals.erase(ev["id"])
					selected.erase(ev["id"])
			"hit":
				_on_hit(ev)
			"tiro": # --- esport 1a --- asedio de área: el tiro vuela al punto y marca dónde cae
				_on_shell(ev)
			# --- paso 4 --- asedio de área: polvo en el círculo del golpe
			"area":
				var c := to_world(int(ev["x"]), int(ev["y"]), 0.2)
				var rr := float(ev["r"]) / 1000.0
				# --- proceso 72 --- polvo de la reserva (antes, seis nodos por tiro) y el golpe que se oye
				if not fog_on or sim.fog.state(local, int(ev["x"]) / 1000, int(ev["y"]) / 1000) == 2:
					var aa: Dictionary = EfectosCombate.cfg().get("asedio_area", {})
					efectos.polvo(c, Color(Palette.DIRT, 0.8), int(aa.get("polvo_nubes", 7)), float(aa.get("polvo_tam", 0.55)), rr * 0.7)
					sonido_combate.emit("impacto", "asedio", c)
					sacudida.emit(c, "asedio") # --- proceso/113 ---
			# --- proceso/97 (A4) --- carga: polvo al pegar y el golpe fuerte; el lancero que la frena;
			# el pisotón del elefante: polvo en el círculo
			"carga", "carga_frenada", "pisoton":
				_on_carga(ev)
			"built":
				var v: Dictionary = visuals.get(ev["id"], {})
				if not v.is_empty():
					v["pop"] = 1.0
					v["sig"] = -1 # --- proceso 79 --- se redibuja en el próximo tick
			"trained": # --- proceso/113 --- la unidad que sale: polvo a los pies
				_aparece(sim.by_id.get(ev["id"]))
			"deposit":
				base_linda.deposito(ev) # --- fluidez 7 ---


# --- simulación en hilo (proceso/79, C-122 a) ---
## Visuales de lo que nació: `Sim._new_entity` agrega al final de `actives` y la limpieza
## conserva el orden, así que basta mirar desde el final hasta la primera que ya tiene visual.
## Cada 50 ticks, el recorrido completo de antes, por las dudas.
func _nuevas() -> void:
	var act := sim.actives
	var nuevas: Array[SimEntity] = []
	if sim.tick >= _revisar_tick:
		_revisar_tick = sim.tick + 50
		for e in act:
			if e.alive and not visuals.has(e.id):
				nuevas.append(e)
	else:
		var i := act.size() - 1
		while i >= 0 and not visuals.has(act[i].id):
			if act[i].alive:
				nuevas.push_front(act[i])
			i -= 1
	for e in nuevas:
		var v := _make_visual(e)
		visuals[e.id] = v
		v["owner"] = e.owner # --- proceso 72 --- (el recuerdo de lo que cae en la niebla)
		if e.is_building():
			v["rect"] = Rect2i(e.tx, e.ty, maxi(1, e.w), maxi(1, e.h))
		if e.is_unit():
			v["spawn"] = 1.0


## La foto del tick: posiciones y estado de las unidades (lo que lee `dibujar`), y los edificios
## y recursos que cambiaron. Una vez por tick, no por cuadro.
var _jinetes: Array[SimEntity] = [] # --- batalla (proceso/84) --- montados que avanzan en este tick


## --- batalla (proceso/84) --- ¿Un montado enemigo avanza a `firme_radio` o menos de `e`?
func _jinete_cerca(e: SimEntity) -> bool:
	var r := int(AldeanoAnimado.combate_cfg().get("firme_radio", 5000))
	for j in _jinetes:
		if sim.enemies(e.owner, j.owner) and absi(j.x - e.x) <= r and absi(j.y - e.y) <= r and Sim.dist(e.x, e.y, j.x, j.y) <= r:
			return true
	return false


func _publicar(pre: Dictionary) -> void:
	_tick_nuevo = true
	foto.tick_ms = sim.tick_ms
	_unidades.clear()
	var t0 := Time.get_ticks_usec()
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	_planos_pub.clear()
	if cam != null:
		_planos_pub.assign(cam.get_frustum())
	_edades.resize(sim.players.size())
	for i in sim.players.size():
		_edades[i] = int(sim.players[i].get("age", 1))
	# --- batalla (proceso/84) --- montados que avanzan: el lancero cercano se planta (Lanza_firme)
	_jinetes.clear()
	for e in sim.all_units():
		if e.alive and e.inside < 0 and e.mv_tick >= sim.tick - 1 and (e.def.get("montado", false) or e.def.get("elefante", false)):
			_jinetes.append(e)
	# --- proceso/119 --- lo que está lejos de la pantalla se pone al día uno de cada `tick_fuera_cada`
	# ticks (data/rendimiento.json → vista): no se ve, y al acercarse a la caja vuelve a cada tick.
	var caja := _caja_pantalla(cam, float(_vista_cfg.get("caja_margen_tick", 20.0))) if cam != null else Rect2()
	var cada := maxi(1, int(_vista_cfg.get("tick_fuera_cada", 1)))
	var saltear := caja.size.x > 0.0 and cada > 1
	for e in sim.all_units():
		if not e.alive:
			continue
		var v: Dictionary = visuals.get(e.id, {})
		if v.is_empty() or v["kind"] != "unit":
			continue
		if saltear and (sim.tick + e.id) % cada != 0 and v.has("afuera"):
			var c: Vector3 = v["cur"]
			if not caja.has_point(Vector2(c.x, c.z)):
				v["prev"] = c
				_unidades.append(v)
				continue
		if pre.has(e.id):
			var p: Vector2i = pre[e.id]
			v["prev"] = to_world(p.x, p.y)
		else:
			v["prev"] = v["cur"]
		if e.x != int(v.get("sx", -1)) or e.y != int(v.get("sy", -1)) or (e.muro >= 0) != v.get("arriba", false): # quieta: la misma posición, sin volver a medir el suelo
			v["sx"] = e.x
			v["sy"] = e.y
			v["arriba"] = e.muro >= 0
			v["cur"] = to_world(e.x, e.y, _alto_adarve(e)) # --- proceso/97 --- de pie sobre el muro
		_foto_unidad(e, v)
		if e.carry_src == "granja" or v.has("off_granja"): # --- proceso 109 ---
			_entre_surcos(e, v)
		_unidades.append(v)
	var t1 := Time.get_ticks_usec()
	us_pub[0] += t1 - t0
	for e in sim.all_buildings():
		if not e.alive:
			continue
		var v: Dictionary = visuals.get(e.id, {})
		if v.is_empty() or v["kind"] != "building":
			continue
		if e.x != int(v.get("sx", e.x)) or e.y != int(v.get("sy", e.y)):
			v["cur"] = to_world(e.x, e.y)
			v["prev"] = v["cur"]
			(v["node"] as Node3D).position = v["cur"]
		v["sx"] = e.x
		v["sy"] = e.y
		if saltear and (sim.tick + e.id) % cada != 0 and v.has("look") and v["look"] != "": # --- proceso/119 ---
			var cb: Vector3 = v["cur"]
			if not caja.has_point(Vector2(cb.x, cb.z)):
				continue
		_tick_edificio(e, v)
	var t2 := Time.get_ticks_usec()
	us_pub[1] += t2 - t1
	for id: int in _rocas.keys():
		var e: SimEntity = sim.by_id.get(id)
		var v: Dictionary = _rocas[id]
		if e == null or not visuals.has(id):
			_rocas.erase(id)
			_fauna_viva.erase(id)
			continue
		_tick_roca(e, v)
	us_pub[2] += Time.get_ticks_usec() - t2


# --- proceso/97 (B1) ---
static var _muros_alto := {}
## Alto del paso de ronda del tramo donde está parada (0 en el suelo): el alto del muro de su
## estilo (data/arte_edades.json → muros) menos `adarve_baja_cm` (data/vista_combate.json).
func _alto_adarve(e: SimEntity) -> float:
	if e.muro < 0:
		return 0.0
	var b: SimEntity = sim.by_id.get(e.muro)
	if b == null:
		return 0.0
	if _muros_alto.is_empty():
		var f := FileAccess.open("res://data/arte_edades.json", FileAccess.READ)
		var muros: Dictionary = (JSON.parse_string(f.get_as_text()) as Dictionary).get("muros", {}) if f != null else {}
		var f2 := FileAccess.open("res://data/vista_combate.json", FileAccess.READ)
		var vc: Dictionary = JSON.parse_string(f2.get_as_text()) if f2 != null else {}
		var baja := float(vc.get("adarve", {}).get("baja_cm", 25))
		var torre := float(vc.get("adarve", {}).get("torre_extra_cm", 40))
		for k in muros:
			_muros_alto[k] = (float(muros[k].get("alto_cm", 150)) - baja) / 100.0
		_muros_alto["_torre"] = torre / 100.0
		_muros_alto["_def"] = (150.0 - baja) / 100.0
	var h: float = _muros_alto.get(String(b.def.get("arte", "sillar")), _muros_alto["_def"])
	if not b.def.has("linea") and not b.def.has("puerta"):
		h += float(_muros_alto["_torre"])
	return h


## La foto de una unidad: la sombra `v["e"]` (una SimEntity aparte con lo que leen las figuras),
## lo que se ve y hacia dónde mira. Lo que cambia el cuerpo (edad, sigilo) se aplica acá.
func _foto_unidad(e: SimEntity, v: Dictionary) -> void:
	var node: Node3D = v["node"]
	var vis := e.inside < 0 and fog_state(e) == 2
	if node.visible != vis:
		node.visible = vis
	if not vis:
		v["prev"] = v["cur"]
		return
	# --- lejos de la pantalla: solo la posición y la niebla (lo demás, al acercarse) ---
	if v.has("e") and not _cerca_de_pantalla(v["cur"]):
		return
	var body: Node3D = v["body"]
	var edad: int = _edades[e.owner] if e.owner >= 0 and e.owner < _edades.size() else 1
	if v.has("anim_age") and int(v["anim_age"]) != edad:
		v["anim_age"] = edad
		if v.has("sexo"): # --- aldeanos por retrato ---
			AldeanoAnimado.vestir(v["anim"], v["civ"], v["sexo"], edad)
		else:
			AldeanoAnimado.equipar(v["anim"], _age_cfg(e.owner, edad).get("tropa", {}))
	if v.has("age") and int(v["age"]) != edad:
		v["age"] = edad
		(body as MeshInstance3D).mesh = unit_mesh_for(e)
	# Sigilo: las unidades propias escondidas en el monte se ven translúcidas.
	# --- proceso 120 (M3) --- y con un velo de hojas que tiembla, para el dueño y sus aliados
	# (nunca el rival: no es del equipo; data/interfaz.json → mundo.sigilo).
	if (sim.tick + e.id) % 5 == 0 and local >= 0 and e.owner >= 0 and not sim.enemies(local, e.owner):
		v["hidden"] = sim.mods.is_hidden_now(e)
	if v.get("hidden", false) != v.get("hidden_drawn", false):
		v["hidden_drawn"] = v.get("hidden", false)
		var sg: Dictionary = Overlay.mundo().get("sigilo", {})
		var tr := float(sg.get("transparencia_pct", 45)) / 100.0 if v["hidden_drawn"] else 0.0
		var ov: Material = null
		if not v.has("asedio"):
			ov = _silueta(Palette.team(e.owner), maxf(0.35, v["cuad"].s * float(v["cuad"].md["h0"]) * 0.9) if v.get("cuad") != null else 0.35)
		if v["hidden_drawn"]:
			ov = _velo(ov)
		_each_geo(body, func(g: GeometryInstance3D) -> void:
			g.transparency = tr
			g.material_overlay = ov)
	var s: SimEntity = v.get("e")
	if s == null:
		s = SimEntity.new()
		s.id = e.id
		s.owner = e.owner
		s.cat = e.cat
		s.type = e.type
		s.radius = e.radius
		v["e"] = s
	s.def = e.def
	s.x = e.x
	s.y = e.y
	s.inside = e.inside
	s.order = e.order
	s.target = e.target
	s.anchored = e.anchored
	s.cooldown = e.cooldown
	s.carga_d = e.carga_d # --- proceso/97 --- la lanza baja en la carrera de la carga
	s.carry = e.carry
	s.carry_res = e.carry_res
	s.gather_kind = e.gather_kind
	s.trade_gain = e.trade_gain
	s.hp = e.hp
	s.hp_max = e.hp_max
	# La velocidad de su grupo ya puesta (AldeanoAnimado._paso_esperado la buscaba en sim.groups).
	s.speed = e.speed
	s.group = -1
	if e.group >= 0 and sim.groups.groups.has(e.group):
		s.speed = int(sim.groups.groups[e.group].get("spd", e.speed))
	# --- batalla (proceso/84, A1) --- ¿se movió con un paso propio en este tick? Un empujón (de la
	# separación) desliza la figura sin girarla ni darle pasos de caminar.
	v["propio"] = e.mv_tick >= sim.tick - 1
	v["pelea"] = e.order == O.ATTACK and e.anchored
	if v.has("anim"):
		var av: AldeanoAnimado.Estado = v["anim"]
		if av.lanza and (sim.tick + e.id) % 3 == 0:
			av.firme = e.order != O.MOVE and _jinete_cerca(e)
	v.erase("mira")
	if e.target >= 0:
		var t: SimEntity = sim.by_id.get(e.target)
		if t != null:
			if not foto.by_id.has(t.id):
				var st := SimEntity.new()
				st.id = t.id
				st.cat = t.cat
				st.type = t.type
				st.owner = t.owner
				foto.by_id[t.id] = st
			if e.order == O.ATTACK or e.anchored:
				v["mira"] = to_world(t.x, t.y)


## --- proceso 109 --- El que trabaja una granja anda entre los surcos: la figura va al frente de
## lo que carpe o cosecha (BaseLinda.frente_cosecha, Granjas.frente) a paso corto, en saltos de un
## cuarto de hilera, y mira a lo largo de la hilera. Solo imagen: la simulación lo deja donde está;
## al irse, la figura vuelve a su lugar al mismo paso.
func _entre_surcos(e: SimEntity, v: Dictionary) -> void:
	var off: Vector3 = v.get("off_granja", Vector3.ZERO)
	var quiere := Vector3.ZERO
	var dir := Vector3.ZERO
	if e.anchored and e.order == O.GATHER and e.target >= 0 and Granjas.usar():
		var t: SimEntity = sim.by_id.get(e.target)
		if t != null and t.is_building() and t.def.has("fuente"):
			var orden := base_linda.frente_cosecha(t.id)
			if orden >= 0.0:
				var pasos := 4.0 * 8.0 # saltos por hilera × hileras (aprox.)
				var fr := granja_frente(t, floorf(orden * pasos) / pasos)
				var p: Vector3 = fr[0]
				quiere = Vector3(p.x - e.x / P, 0.0, p.z - e.y / P)
				dir = fr[1]
	if off == quiere and quiere == Vector3.ZERO:
		v.erase("off_granja")
		return
	var vel := float(Granjas.cfg().get("aldeano", {}).get("paso_casillas_s", 1.2))
	off = off.move_toward(quiere, vel * sim.tick_ms / 1000.0)
	if off.length_squared() < 0.000001 and quiere == Vector3.ZERO:
		v.erase("off_granja")
		v["cur"] = to_world(e.x, e.y)
		return
	v["off_granja"] = off
	v["cur"] = to_world(e.x + int(off.x * P), e.y + int(off.z * P))
	v["sx"] = -1 # que la posición se vuelva a medir en el próximo tick
	if dir != Vector3.ZERO:
		v["mira"] = v["cur"] + dir


## ¿Cerca de lo que ve la cámara? (con margen de sobra: la cámara se mueve entre tick y tick)
func _cerca_de_pantalla(p: Vector3) -> bool:
	for pl: Plane in _planos_pub:
		if pl.distance_to(p) > _margen_pantalla + 6.0:
			return false
	return true


## Recurso con malla propia: tamaño según lo que queda y niebla, solo si cambió.
func _tick_roca(e: SimEntity, v: Dictionary) -> void:
	var fs := fog_state(e)
	var sig := e.amount * 4 + fs
	if v.get("sig", -1) == sig:
		return
	v["sig"] = sig
	var k := 0.45 + 0.55 * float(e.amount) / float(v["max"])
	var rock: MeshInstance3D = v["node"]
	var k0: float = v.get("k0", 1.0)
	var rs := Vector3(k0, k * k0, k0)
	if rock.scale != rs: # --- rendimiento 70 --- solo si cambió
		rock.scale = rs
	rock.visible = fs > 0
	if fs != int(v.get("fog_drawn", -1)):
		v["fog_drawn"] = fs
		rock.material_overlay = Meshes.fog_overlay() if fs == 1 else null
	if v.has("cuad"): # --- montados --- la caza pasta hasta que la carnean
		_fauna_viva[e.id] = v
		var st: CuadrupedoAnimado.Estado = v["cuad"]
		if e.amount < int(v["max"]) and not st.muerto:
			CuadrupedoAnimado.morir(st)
# --- fin proceso 79 ---


func _on_died(id: int, ev: Dictionary = {}) -> void:
	if _res_slot.has(id):
		var slot: Array = _res_slot[id]
		_slot_xf(slot, Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
		_res_slot.erase(id)
		if _arboles.has(id): # --- fluidez 7 --- el árbol talado deja el tocón
			_arboles.erase(id)
			base_linda.tocon(slot[2])
		return
	base_linda.olvidar(id) # --- fluidez 7 ---
	_quitar_pieza(id) # --- proceso 64 ---
	foto.by_id.erase(id) # --- proceso 79 ---
	_rocas.erase(id) # --- proceso 95 --- la caza muerta no espera al próximo tick: `dibujar` la pastaba ya liberada
	_fauna_viva.erase(id)
	var v: Dictionary = visuals.get(id, {})
	if v.is_empty():
		return
	v["fuera"] = true # --- proceso 79 --- `dibujar` ya no la toca (la lista se rehace en el tick)
	visuals.erase(id)
	selected.erase(id)
	var node: Node3D = v["node"]
	if v.get("ring") != null:
		v["ring"].visible = false
	# --- proceso 72 --- un edificio ajeno que cae sin que se vea queda como recuerdo hasta que se vuelve a ver
	if v["kind"] == "building" and fog_on and int(v.get("owner", -1)) != local and node.visible and v.has("rect"):
		var r: Rect2i = v["rect"]
		if not _rect_visible(r):
			_fantasmas[id] = {"node": node, "rect": r, "owner": int(v.get("owner", -1))}
			return
	if v["kind"] == "unit" and node.visible:
		var por := int(ev.get("by", -1))
		efectos.baja(node.position, int(v.get("owner", -1)) == local, int(v.get("owner", -1)) == local or por == local, v.has("cuad")) # --- proceso/124 --- (cuad: montado o elefante)
		# --- proceso/113 --- con el material del arma que suelta (sin gritos: cae el cuerpo y el arma)
		var am: Dictionary = EfectosCombate.cfg().get("golpe", {}).get("arma_material", {})
		sonido_combate.emit("muerte", str(am.get(_arma(v), "")), node.position)
	elif v["kind"] == "building" and (not fog_on or node.visible):
		sonido_combate.emit("derrumbe", "", node.position)
		sacudida.emit(node.position, "derrumbe") # --- proceso/113 ---
	# --- fin proceso 72 ---
	# --- animación pulida (proceso/71) --- el cuerpo queda y se desvanece; el edificio se derrumba
	pulido.view = self
	if v["kind"] == "unit": # el disco del equipo, la carga y el anillo no quedan con el cuerpo
		for c in node.get_children():
			if c != v.get("body") and c is Node3D:
				(c as Node3D).visible = false
	if v["kind"] == "unit" and v.has("cuad"): # --- montados --- cae con sus jinetes
		pulido.muerte(node, CuadrupedoAnimado.morir(v["cuad"]), node.rotation.y, true)
	elif v["kind"] == "unit" and v.has("anim"):
		pulido.muerte(node, [AldeanoAnimado.morir(v["anim"])], node.rotation.y)
	elif v["kind"] == "unit":
		pulido.muerte(node, [], node.rotation.y)
	else:
		pulido.derrumbe(node, id, v)


# --- proceso/97 (A4) ---
## Carga, carga frenada y pisotón: polvo y golpe en el lugar (data/vista_combate.json → carga).
func _on_carga(ev: Dictionary) -> void:
	var a: SimEntity = sim.by_id.get(int(ev["a"]))
	if a == null:
		return
	var px := int(ev.get("x", a.x))
	var py := int(ev.get("y", a.y))
	if fog_on and sim.fog.state(local, px / 1000, py / 1000) != 2:
		return
	var cc: Dictionary = EfectosCombate.cfg().get("carga", {})
	var c := to_world(px, py, 0.15)
	var k := String(ev["t"])
	var rr := float(ev.get("r", 600)) / 1000.0
	efectos.polvo(c, Color(Palette.DIRT, 0.85), int(cc.get("polvo_nubes_" + k, 6)), float(cc.get("polvo_tam", 0.5)), rr * 0.6)
	efectos.batalla.carga(Vector3(c.x, height_at(c.x, c.z) + 0.05, c.z), k) # --- proceso/124 ---
	var b: SimEntity = sim.by_id.get(int(ev.get("b", -1)))
	if b != null:
		var pb := to_world(b.x, b.y, 0.6)
		efectos.golpe(pb, "madera" if k == "carga_frenada" else "cuerpo", (pb - c).normalized(), float(cc.get("fuerza", 1.8)))
	sonido_combate.emit("impacto", "asedio", c)
	var v: Dictionary = visuals.get(a.id, {})
	if not v.is_empty():
		v["carga_t"] = float(cc.get("pose_s", 0.6)) # la lanza baja y el cuerpo adelante, un momento


func _on_hit(ev: Dictionary) -> void:
	var a: SimEntity = sim.by_id.get(ev["a"])
	var b: SimEntity = sim.by_id.get(ev["b"])
	var va: Dictionary = visuals.get(ev["a"], {})
	if a != null and b != null and fog_state(a) < 2 and fog_state(b) < 2:
		return
	var vr: Dictionary = visuals.get(ev["b"], {})
	var b_visto := b != null and fog_state(b) == 2
	if ev.get("area", false): # --- esport 1a --- el golpe de un tiro que llegó: solo la reacción
		if not vr.is_empty() and (vr.has("anim") or vr.has("cuad")):
			vr["recibe"] = true
		if b_visto and not vr.is_empty() and vr["kind"] == "unit":
			efectos.destellar(b.id, vr["body"]) # --- proceso 72 ---
		elif b_visto and b.is_building(): # --- proceso/124 --- el asedio de área que pega en un edificio
			efectos.batalla.esquirlas(to_world(b.x, b.y, 0.9), EfectosCombate.material_golpe(null, "", b))
		return
	# --- proceso 72 --- tiros por clase y golpes por material (data/vista_combate.json)
	var arma := _arma(va)
	if ev["ranged"] and a != null:
		var from := to_world(a.x, a.y, 0.85 if a.is_unit() else 3.0)
		var to := to_world(b.x, b.y, 0.45) if b != null else from
		if b != null and not b.is_unit():
			to.y = 0.8
		var clase := _clase_tiro(a, arma) # --- proceso/124 --- (el cañón de pólvora)
		var cuerpo: Node3D = vr.get("body") if b_visto and not vr.is_empty() and vr["kind"] == "unit" else null
		var esq := EfectosCombate.material_golpe(null, "", b) if b != null and b_visto and b.is_building() and a.fn == "asedio" else ""
		efectos.tiro(clase, from, to, -1.0, -1.0, true, b.id if cuerpo != null else -1, cuerpo, esq)
		sonido_combate.emit("tiro", clase, from)
		if not va.is_empty() and va["kind"] == "unit":
			va["golpe"] = true # el tiro sale con el gesto (gente animada)
	elif not va.is_empty() and va["kind"] == "unit":
		va["lunge"] = 1.0
		va["golpe"] = true
		if b != null and a != null:
			var mat := "ariete" if a.def.get("solo_edificios", false) else EfectosCombate.material_golpe(a, arma, b)
			var pa := to_world(a.x, a.y)
			var pb := to_world(b.x, b.y, 0.75 if b.is_unit() else 0.9)
			var dir := Vector3(pb.x - pa.x, 0.0, pb.z - pa.z)
			dir = dir.normalized() if dir.length_squared() > 0.0001 else Vector3.FORWARD
			if b.is_building(): # en la cara del edificio que mira al que pega
				var lado := maxf(0.4, minf(float(b.w), float(b.h)) * 0.45)
				pb = pb - dir * lado
			elif not vr.is_empty():
				pb = (vr["node"] as Node3D).position - dir * 0.18 + Vector3(0, 0.75 * _unit_k, 0)
			if b_visto:
				efectos.golpe(pb, "madera" if mat == "ariete" else mat, dir, 1.6 if mat == "ariete" else 1.0)
				# --- proceso/124 --- polvo a los pies del choque; esquirlas donde pega el ariete
				if b.is_unit():
					efectos.batalla.choque(Vector3(pb.x, height_at(pb.x, pb.z) + 0.05, pb.z))
				elif mat == "ariete" or a.fn == "asedio":
					efectos.batalla.esquirlas(pb, EfectosCombate.material_golpe(null, "", b), dir)
				if b.is_unit() and not b.def.get("solo_edificios", false) and b.fn != "asedio": # --- proceso/113 --- (opcional)
					efectos.sangre(pb, dir)
			sonido_combate.emit("golpe", mat, pb)
	# Reacción del que recibe el golpe (gente animada).
	if not vr.is_empty() and (vr.has("anim") or vr.has("cuad")):
		vr["recibe"] = true
	if b_visto and not ev["ranged"] and not vr.is_empty() and vr["kind"] == "unit":
		efectos.destellar(b.id, vr["body"])
	if b != null and b.is_building() and b_visto:
		var pm := EfectosCombate.material_golpe(null, "", b)
		sonido_combate.emit("edificio", pm, to_world(b.x, b.y, 0.8))
		if randf() < 0.35:
			var pc: Variant = EfectosCombate.cfg().get("golpe", {}).get("materiales", {}).get(pm, {}).get("polvo", "#a08a6a")
			efectos.polvo(to_world(b.x, b.y, 0.3) + Vector3(randf_range(-0.8, 0.8), 0.2, randf_range(-0.8, 0.8)), EfectosCombate.col(pc, 0.7), 1, 0.35)


## --- proceso/124 --- Clase del tiro con el cañón: la pieza de asedio que se dibuja como cañón
## (data/arte_asedio.json → por_pueblo) tira "canon" (con humo de pólvora), si los datos la tienen.
func _clase_tiro(a: SimEntity, arma: String) -> String:
	var clase := EfectosCombate.clase_tiro(a, arma)
	if a != null and clase == "asedio" and EfectosBatalla.activo() and a.owner >= 0 and a.owner < sim.players.size():
		if AsedioModelo.modelo_de(str(sim.players[a.owner].get("civ", "")), a.type, a.def) == "canon":
			if (EfectosCombate.cfg().get("proyectiles", {}).get("clases", {}) as Dictionary).has("canon"):
				return "canon"
	return clase


## Arma de una figura animada (data/arte_animaciones.json → tropas), o "" si no es gente animada.
func _arma(v: Dictionary) -> String:
	if v.has("anim"):
		return str((v["anim"] as AldeanoAnimado.Estado).eq.get("arma", ""))
	return ""


## ¿Se ve ahora alguna casilla de `r`? (el recuerdo de un edificio caído se borra al volver a verlo)
func _rect_visible(r: Rect2i) -> bool:
	for ty in range(r.position.y, r.end.y):
		for tx in range(r.position.x, r.end.x):
			if sim.fog.state(local, tx, ty) == 2:
				return true
	return false


## Los edificios que cayeron en la niebla y todavía se recuerdan: [rect, dueño] (el minimapa los dibuja).
func fantasmas() -> Array:
	var out := []
	for id in _fantasmas:
		out.append([_fantasmas[id]["rect"], _fantasmas[id]["owner"]])
	return out


## Parámetros de la niebla (data/vista_combate.json → niebla) en un material con niebla.gdshaderinc.
func _niebla_params(m: ShaderMaterial) -> void:
	if m == null:
		return
	var nb := niebla_cfg()
	if nb.is_empty():
		return
	if not _mats_niebla.has(m): # --- proceso 115 --- para rehacerlos si cambia el estilo
		_mats_niebla.append(m)
	m.set_shader_parameter("niebla_borde2", float(nb.get("borde_ancho", 0.0)))
	m.set_shader_parameter("niebla_anim", float(nb.get("animacion", 0.0)))
	m.set_shader_parameter("niebla_linea", float(nb.get("linea_mapa", 0.3)))
	m.set_shader_parameter("niebla_ruido", ground_mat.get_shader_parameter("noise_tex"))
	m.set_shader_parameter("niebla_sat", float(nb.get("saturacion", 0.22)))
	m.set_shader_parameter("niebla_valor", float(nb.get("valor", 0.56)))
	m.set_shader_parameter("niebla_tinte", Color.html(str(nb.get("tinte", "#d8dce6"))))
	m.set_shader_parameter("niebla_borde", float(nb.get("borde_casillas", 0.85)))
	m.set_shader_parameter("niebla_quiebre", float(nb.get("ruido_casillas", 0.9)))
	m.set_shader_parameter("niebla_escala", float(nb.get("ruido_escala", 0.07)))
	m.set_shader_parameter("niebla_negro", Color.html(str(nb.get("negro", "#151210"))))
	m.set_shader_parameter("niebla_papel", float(nb.get("papel", 0.35)))
	m.set_shader_parameter("niebla_velo", Color.html(str(nb.get("veladura", "#4a3c2e"))))
	m.set_shader_parameter("niebla_velo_k", float(nb.get("veladura_k", 0.55)))
	m.set_shader_parameter("niebla_velo_r", float(nb.get("veladura_casillas", 3.0)))
# --- fin proceso 72 ---


# --- proceso 115 --- (niebla como el AoE4) estilos de la niebla
var _mats_niebla: Array[ShaderMaterial] = []
## Sube al cambiar el estilo de la niebla (el minimapa lo mira para cambiar su color).
static var niebla_ver := 0


## La niebla de data/vista_combate.json con el estilo elegido encima (Graficos.niebla_estilo).
static func niebla_cfg() -> Dictionary:
	var nb: Dictionary = EfectosCombate.cfg().get("niebla", {})
	var k := Graficos.niebla_estilo if Graficos.niebla_estilo != "" else str(nb.get("estilo_inicial", ""))
	var est: Dictionary = (nb.get("estilos", {}) as Dictionary).get(k, {})
	return Ambiente._merge(nb, est) if not est.is_empty() else nb


## Cambió el estilo de la niebla: se rehacen los materiales, el recuerdo y el minimapa.
func aplicar_niebla() -> void:
	for m in _mats_niebla:
		_niebla_params(m)
	Meshes.fog_overlay_params()
	niebla_ver += 1
# --- fin proceso 115 ---


# --- esport 1a ---
## Tiro del asedio de área: la piedra vuela al punto en el tiempo de la simulación y un anillo
## en el suelo muestra dónde va a caer (se ve si se ve al que tira o el punto).
func _on_shell(ev: Dictionary) -> void:
	var a: SimEntity = sim.by_id.get(ev["a"])
	var x := int(ev["x"])
	var y := int(ev["y"])
	var seen := not fog_on or (a != null and fog_state(a) == 2) or sim.fog.state(local, x / 1000, y / 1000) == 2
	if not seen:
		return
	var to := to_world(x, y, 0.2)
	var dur := float(int(ev["ticks"]) * sim.tick_ms) / 1000.0
	if a != null:
		# --- proceso 72 --- la piedra de la reserva, con su sombra; suena al caer con el suceso "area"
		var from := to_world(a.x, a.y, 1.0)
		# --- proceso/124 --- la pieza de pólvora tira la bala más chata, con humo y fogonazo
		var ct := _clase_tiro(a, "")
		var ca := float((EfectosCombate.cfg().get("proyectiles", {}).get("clases", {}).get(ct, {}) as Dictionary).get("arco", 0.35))
		efectos.tiro(ct, from, to, dur, maxf(1.5 if ct == "asedio" else 0.4, from.distance_to(to) * ca), false)
		sonido_combate.emit("tiro", ct, from)
	var r := 1.0
	if a != null:
		r = float(a.def.get("area", 1000)) / 1000.0
	# --- proceso/101 --- el aspecto en data/interfaz.json → indicadores.asedio_area
	var aa: Dictionary = Indicadores.sec("asedio_area")
	var cc := Indicadores.col("asedio_area", "color", Color("d9583b"))
	cc.a = Indicadores.alfa(float(aa.get("alfa", 0.85)))
	var mi := _ring(0, Vector2(r * 2.0, r * 2.0))
	mi.visible = true
	var m: ShaderMaterial = mi.material_override
	m.set_shader_parameter("color", cc)
	m.set_shader_parameter("thickness", Indicadores.ancho(float(aa.get("grosor", 0.07))))
	m.set_shader_parameter("fill", float(aa.get("relleno", 0.16)))
	m.set_shader_parameter("soft", float(aa.get("suave", 0.0)))
	mi.position = Vector3(to.x, height_at(to.x, to.z) + 0.04, to.z)
	add_child(mi)
	# Se llena a medida que el tiro se acerca: se lee cuánto falta para esquivarlo.
	_fx.append({"kind": "marker", "node": mi, "t": 0.0, "dur": dur, "mat": m, "color": cc,
		"llena": [float(aa.get("relleno", 0.16)), float(aa.get("relleno_final", 0.34))]})
# --- fin esport 1a ---


func _projectile(from: Vector3, to: Vector3, arrow: bool) -> void:
	var mi := MeshInstance3D.new()
	if arrow:
		mi.mesh = Meshes.box(0.04, 0.04, 0.45)
		mi.material_override = Meshes.mat(Palette.WOOD_BEAM)
	else:
		mi.mesh = Meshes.sphere(0.06, 6)
		mi.material_override = Meshes.mat(Palette.STONE_DARK)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_estela(mi, arrow) # --- fluidez 3 ---
	mi.position = from
	var dur := clampf(from.distance_to(to) / 16.0, 0.12, 0.6)
	_fx.append({"kind": "proj", "node": mi, "t": 0.0, "dur": dur, "from": from, "to": to, "arc": from.distance_to(to) * 0.18})


func _dust(pos: Vector3, size: float) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = Meshes.sphere(0.5, 8)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(Palette.DIRT, 0.7)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = pos
	mi.scale = Vector3.ONE * 0.1
	add_child(mi)
	_fx.append({"kind": "dust", "node": mi, "t": 0.0, "dur": 1.1, "size": size, "mat": m})


## Marcador de orden en el suelo.
## --- proceso/101 --- chico, fino y de pincel; se cierra y se apaga (data/interfaz.json → indicadores.clic).
func add_marker(pos: Vector3, color: Color) -> void:
	var cl: Dictionary = Indicadores.sec("clic")
	var tam := float(cl.get("tam", 1.2))
	var mi := _ring(0, Vector2(tam, tam))
	mi.visible = true
	var m: ShaderMaterial = mi.material_override
	var c := Indicadores.tono(color, color.is_equal_approx(Palette.UI_BAD))
	c.a = Indicadores.alfa(color.a * float(cl.get("alfa", 1.0)))
	m.set_shader_parameter("color", c)
	m.set_shader_parameter("thickness", Indicadores.ancho(float(cl.get("grosor", 0.1))))
	m.set_shader_parameter("soft", float(cl.get("suave", 0.0)))
	mi.position = Vector3(pos.x, height_at(pos.x, pos.z) + 0.04, pos.z)
	add_child(mi)
	_fx.append({"kind": "marker", "node": mi, "t": 0.0, "dur": float(cl.get("dur_s", 0.55)), "mat": m, "color": c, "achica": float(cl.get("achica", 0.5))})


# --- fluidez 3 --- respuesta inmediata (data/respuesta.json → efectos; src/game/respuesta.gd)
static var _estela_mat := {}


## Estela corta detrás de la flecha o de la piedra: dice de dónde viene el tiro. Va pegada al
## proyectil, que mira hacia adelante con -Z: la estela queda en +Z.
func _estela(proj: MeshInstance3D, flecha: bool) -> void:
	var d: Dictionary = Respuesta.de("efectos", "estela")
	if d.is_empty():
		return
	var largo := float(d.get("largo_flecha" if flecha else "largo_piedra", 0.8))
	if not _estela_mat.has(flecha):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(Palette.UI_TEXT if flecha else Palette.DIRT, float(d.get("alfa", 0.45)))
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_estela_mat[flecha] = m
	var t := MeshInstance3D.new()
	t.mesh = Meshes.box(0.025 if flecha else 0.05, 0.025 if flecha else 0.05, largo)
	t.material_override = _estela_mat[flecha]
	t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.position = Vector3(0, 0, largo * 0.5 + (0.2 if flecha else 0.05))
	proj.add_child(t)


## El blanco de la orden parpadea un instante: rojo si es un enemigo, acento si es un recurso o un
## edificio propio. Sigue a la unidad si se mueve.
func destello(e: SimEntity, color: Color) -> bool:
	var d: Dictionary = Respuesta.de("efectos", "destello")
	if d.is_empty() or e == null:
		return false
	var margen := float(d.get("margen", 1.25))
	var mi: MeshInstance3D
	if e.is_unit():
		var rr := maxf(0.85, e.radius / 500.0 + 0.3) * margen
		mi = _ring(0, Vector2(rr, rr))
	else:
		mi = _ring(1, Vector2(maxf(1.0, e.w) * margen, maxf(1.0, e.h) * margen))
	mi.visible = true
	var m: ShaderMaterial = mi.material_override
	# --- proceso/101 --- fino y de pincel (data/interfaz.json → indicadores.destello)
	var ds: Dictionary = Indicadores.sec("destello")
	color = Indicadores.tono(color, color.is_equal_approx(Palette.UI_BAD))
	color.a = Indicadores.alfa(float(ds.get("alfa", 1.0)))
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("thickness", Indicadores.ancho(float(ds.get("grosor", d.get("grosor", 0.16)))))
	mi.position = to_world(e.x, e.y, 0.06)
	add_child(mi)
	_fx.append({"kind": "destello", "node": mi, "t": 0.0, "dur": float(d.get("dur_s", 0.45)), "mat": m,
		"color": color, "id": e.id, "n": int(d.get("parpadeos", 2)) if Opciones.destellos else 0}) # --- proceso/113 --- sin parpadeo
	return true


## Aro que se abre donde cae la cámara al saltar (Espacio, grupo, aldeano inactivo).
func pulso(pos: Vector3) -> bool:
	var d: Dictionary = Respuesta.de("efectos", "pulso")
	if d.is_empty():
		return false
	var tam := float(d.get("tam", 2.2))
	var mi := _ring(0, Vector2(tam, tam))
	mi.visible = true
	var m: ShaderMaterial = mi.material_override
	m.set_shader_parameter("thickness", 0.08)
	mi.position = Vector3(pos.x, height_at(pos.x, pos.z) + 0.08, pos.z)
	add_child(mi)
	_fx.append({"kind": "pulso", "node": mi, "t": 0.0, "dur": float(d.get("dur_s", 0.45)), "mat": m,
		"color": Palette.UI_ACCENT, "crece": float(d.get("crece", 3.0))})
	return true


## Nubecitas de polvo alrededor del cimiento recién apoyado (`lado`: casillas del edificio).
func polvo_cimiento(pos: Vector3, lado: float) -> bool:
	var d: Dictionary = Respuesta.de("efectos", "polvo_cimiento")
	if d.is_empty():
		return false
	var n := int(d.get("nubes", 5))
	var r := lado * float(d.get("radio_pct", 45)) / 100.0
	for i in n:
		var a := TAU * float(i) / float(n) + randf() * 0.5
		var p := pos + Vector3(cos(a) * r, 0.15, sin(a) * r)
		_dust(p, float(d.get("tam", 0.55)))
		_polvo_claro()
	_dust(pos + Vector3(0, 0.1, 0), float(d.get("tam", 0.55)) * 1.3)
	_polvo_claro()
	return true


## El polvo del cimiento sale ya abierto y más claro que el de los golpes: se lee sobre la tierra.
func _polvo_claro() -> void:
	var f: Dictionary = _fx[_fx.size() - 1]
	f["t"] = 0.15
	(f["mat"] as StandardMaterial3D).albedo_color = Color(Palette.DIRT.lerp(Color.WHITE, 0.45), 0.7)


## --- proceso/113 --- La unidad que sale de su edificio: unas nubecitas a los pies, si se ve.
func _aparece(e: SimEntity) -> void:
	var d: Dictionary = EfectosCombate.cfg().get("jugo", {}).get("aparece", {})
	if e == null or not e.is_unit() or not bool(d.get("activo", true)) or fog_state(e) != 2:
		return
	var p := to_world(e.x, e.y, 0.1)
	if not _cerca_de_pantalla(p):
		return
	efectos.polvo(p, EfectosCombate.col(d.get("polvo", "#a8916c"), 0.7), int(d.get("polvo_nubes", 4)), float(d.get("polvo_tam", 0.38)), float(d.get("polvo_radio", 0.35)))
	jugo_cuenta["aparece"] = int(jugo_cuenta.get("aparece", 0)) + 1


## Cuántas veces salió cada efecto del jugo (las pruebas lo leen).
var jugo_cuenta := {}


## Cuántos efectos de un tipo hay vivos (el autotest lo lee).
func fx_vivos(kind: String) -> int:
	var n := 0
	for f in _fx:
		if f["kind"] == kind:
			n += 1
	return n
# --- fin fluidez 3 ---


# ---------------------------------------------------------------- Imagen

var _vista_cfg := {} # --- proceso/119 --- data/rendimiento.json → vista
var _sol: DirectionalLight3D # --- proceso/119 --- el sol de main (sombras por el zoom)
var us_unidades := 0 # --- rendimiento 70 --- medición (tools/fps_partida.gd)
var us_partes := [0, 0, 0, 0, 0, 0] # --- proceso/119 --- µs de dibujar: antes de las unidades, coros, fx, pulido, efectos; y preparar
var us_edificios := 0
var us_anim := 0


## Cada cuadro, en un hilo o en dos: `preparar` (con la simulación quieta) y `dibujar`.
func render(alpha: float, delta: float) -> void:
	preparar(delta)
	dibujar(alpha, delta)


## --- simulación en hilo (proceso/79) --- Lo del cuadro que lee la simulación: corre con la
## simulación quieta, antes de lanzar los ticks del cuadro. Lo que solo cambia con los ticks
## (posiciones, edificios, recursos) se copia en `on_tick`; esto es lo que depende del cuadro.
func preparar(delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	_preparar_rally()
	_preparar_focos() # --- proceso 72 ---
	_render_fog(delta)
	base_linda.render(delta) # --- fluidez 7 ---
	if not _road_pend.is_empty(): # --- proceso/111 --- de a pocos tramos por cuadro (sin tirón)
		for q in mini(_road_pend.size(), 6):
			var t: Vector2i = _road_pend.pop_back()
			_pintar_caminos(Rect2i(t.x - 1, t.y - 1, 3, 3))
	if _road_sucio: # --- proceso 64 --- caminos nuevos: se sube la textura (a lo sumo 4 veces por segundo)
		_road_t -= delta
		if _road_t <= 0.0:
			_road_t = 0.25
			_road_sucio = false
			_road_tex.update(_road_img)
	var t1 := Time.get_ticks_usec()
	us_partes[5] += t1 - t0
	render_us += t1 - t0


## --- simulación en hilo (proceso/79) --- El dibujo del cuadro. No lee `sim`: el hilo de la
## simulación puede estar avanzando. Lee la foto de cada unidad (`v["e"]`, `v["prev"]`,
## `v["cur"]`, `v["mira"]`) y `foto`, copiadas en `on_tick`. Solo recorre las unidades que se
## ven (las de fuera de la pantalla se ponen en su lugar una vez por tick, sin animar), los
## edificios que se están asentando y los anillos de lo elegido.
func dibujar(alpha: float, delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	_time += delta
	AldeanoAnimado.alfa = alpha # --- animación pulida --- el golpe se espera dentro del tick
	# Presupuesto de los aldeanos animados (data/arte_animaciones.json → rendimiento): con muchos
	# en pantalla, cada uno se actualiza cada `_anim_div` cuadros.
	_anim_frame += 1
	# Las de esqueleto propio y las compartidas llevan cada una su turno: las compartidas se
	# mueven solas cada cuadro y solo hay que mirar si cambiaron de estado.
	_anim_div = maxi(1, ceili(float(_anim_vis) / float(AldeanoAnimado.max_por_cuadro)))
	_anim_div_comp = maxi(1, ceili(float(_anim_total - _anim_vis) / float(AldeanoAnimado.max_por_cuadro)))
	_anim_vis = 0
	_anim_total_prev = _anim_total
	_anim_total = 0
	_anim_cam = get_viewport().get_camera_3d()
	_anim_k = RtsCamera.k_dist() if _anim_cam != null and _anim_cam.get_parent() is RtsCamera else 1.0
	_planos.clear()
	if _anim_cam != null:
		_planos.assign(_anim_cam.get_frustum())
		if _anim_cam.get_parent() is RtsCamera: # --- proceso/119 --- las sombras siguen al zoom
			if _sol == null:
				var sv: Variant = get_parent().get("_sun") if get_parent() != null else null
				_sol = sv if sv is DirectionalLight3D else null
			Graficos.sombras_por_zoom(_sol, (_anim_cam.get_parent() as RtsCamera).zoom * _anim_k)
	# Esqueletos compartidos entre las figuras que hacen lo mismo (rendimiento.compartir).
	_cuad_div = maxi(1, ceili(float(_cuad_vis) / float(CuadrupedoAnimado.max_por_cuadro))) # --- montados ---
	_cuad_vis = 0
	var tc := Time.get_ticks_usec()
	AldeanoAnimado.preparar_coros(self)
	AldeanoAnimado.avanzar_coros(delta * velocidad)
	var tu := Time.get_ticks_usec() # --- rendimiento 70 --- medición
	us_partes[0] += tu - t0
	us_partes[1] += tu - tc
	# --- proceso/119 --- las que ya estaban fuera y siguen lejos de la caja de la pantalla no se
	# miran (sin tick nuevo no se mueven): en el 4 contra 4 tardío son ~750 de 800.
	var caja := _caja_pantalla()
	var con_caja := caja.size.x > 0.0 and not _tick_nuevo
	for v: Dictionary in _unidades:
		if con_caja and v.has("afuera"):
			var c: Vector3 = v["cur"]
			if not caja.has_point(Vector2(c.x, c.z)):
				continue
		if (v["node"] as Node3D).visible and v.has("e") and not v.has("fuera"):
			_render_unit(v["e"], v, alpha, delta)
	_tick_nuevo = false
	us_unidades += Time.get_ticks_usec() - tu
	var tb := Time.get_ticks_usec()
	for id: int in _animando.keys():
		_asentar(id, _animando[id], delta)
	for v: Dictionary in _fauna_viva.values():
		var rock: MeshInstance3D = v["node"]
		if rock.visible:
			_render_fauna(v, rock, delta)
	_render_anillos()
	us_edificios += Time.get_ticks_usec() - tb
	_render_rally()
	var tf := Time.get_ticks_usec()
	_render_fx(delta)
	pulido.view = self
	EstadoEdificio.vista = self # --- proceso/114 ---
	var tp := Time.get_ticks_usec()
	pulido.render(delta, velocidad) # --- animación pulida ---
	_render_focos() # --- proceso 72 ---
	var te := Time.get_ticks_usec()
	efectos.paso(delta, _anim_cam) # --- proceso 72 ---
	if vida != null: # --- proceso/125 --- no lee la simulación
		vida.paso(delta * velocidad, _anim_cam)
	var t1 := Time.get_ticks_usec()
	us_partes[2] += tp - tf
	us_partes[3] += te - tp
	us_partes[4] += t1 - te
	render_us += t1 - t0


## --- proceso/119 --- Caja (en x, z) que contiene todo lo que puede verse en este cuadro: las
## esquinas de la pantalla sobre el suelo y a `caja_alto` de altura, más `caja_margen` casillas
## (data/rendimiento.json → vista). Vacía si una esquina mira al cielo (entonces se mira todo).
func _caja_pantalla(cam: Camera3D = null, margen := -1.0) -> Rect2:
	if cam == null:
		cam = _anim_cam
	if cam == null:
		return Rect2()
	var vr := get_viewport().get_visible_rect()
	var y1 := float(_vista_cfg.get("caja_alto", 8.0))
	var r := Rect2()
	var primero := true
	for q: Vector2 in [vr.position, Vector2(vr.end.x, vr.position.y), vr.end, Vector2(vr.position.x, vr.end.y)]:
		var o := cam.project_ray_origin(q)
		var d := cam.project_ray_normal(q)
		if d.y > -0.02:
			return Rect2()
		for y: float in [0.0, y1]:
			var p := o + d * ((y - o.y) / d.y)
			if primero:
				r = Rect2(p.x, p.z, 0, 0)
				primero = false
			else:
				r = r.expand(Vector2(p.x, p.z))
	return r.grow(margen if margen >= 0.0 else float(_vista_cfg.get("caja_margen", 10.0)))


## --- simulación en hilo (proceso/79) --- ¿Se ve el punto, con un margen? (los planos de la
## cámara del cuadro; sin cámara, sí).
func _en_pantalla(p: Vector3) -> bool:
	for pl: Plane in _planos:
		if pl.distance_to(p) > _margen_pantalla:
			return false
	return true


# --- fluidez 7 --- Modo foto: la tecla de Opciones → Teclas («modo_foto», O de fábrica).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or sim == null:
		return
	if Teclas.es(k.physical_keycode, "modo_foto"):
		base_linda.alternar_foto()
		get_viewport().set_input_as_handled()
# --- fin fluidez 7 ---


func tick_counter() -> int:
	return sim.tick


var _stealth_tick := -1
var _stealth := {}


## Enemigo escondido que el jugador local no detecta (se recalcula una vez por tick).
func _stealthed(e: SimEntity) -> bool:
	if _stealth_tick != sim.tick:
		_stealth_tick = sim.tick
		_stealth.clear()
	if not _stealth.has(e.id):
		_stealth[e.id] = sim.mods.is_hidden_now(e) and not _detectado(e)
	return _stealth[e.id]


## --- rendimiento 70 --- Lo mismo que SimMods.detected_by(e, local), con lo del jugador local
## repartido en cubos una vez por tick: detected_by recorre todas las entidades activas por cada
## escondido, y en un 4 contra 4 tardío (con mapuches en el monte) se llevaba 30 ms por cuadro.
const _CUBO := 8000
var _vigias := {}
var _vigias_tick := -1


func _detectado(e: SimEntity) -> bool:
	if _vigias_tick != sim.tick:
		_vigias_tick = sim.tick
		_vigias.clear()
		for o in sim.actives:
			if o.alive and o.owner == local and (o.is_unit() or o.is_building()) and o.inside < 0:
				var k := Vector2i(floori(o.x / float(_CUBO)), floori(o.y / float(_CUBO)))
				if not _vigias.has(k):
					_vigias[k] = []
				(_vigias[k] as Array).append(o)
	var r: int = sim.mods.m(e.owner, "sigilo").get("radio_deteccion", 3000)
	if e.def.has("deteccion"):
		r = int(e.def["deteccion"])
	var ws := sim.mods.wonder_fx(e.owner, "sigilo_monte")
	if not ws.is_empty():
		r = r * int(ws["deteccion_pct"]) / 100
	var alc := r + 2000
	for cy in range(floori((e.y - alc) / float(_CUBO)), floori((e.y + alc) / float(_CUBO)) + 1):
		for cx in range(floori((e.x - alc) / float(_CUBO)), floori((e.x + alc) / float(_CUBO)) + 1):
			for o: SimEntity in _vigias.get(Vector2i(cx, cy), []):
				if absi(o.x - e.x) <= alc and absi(o.y - e.y) <= alc and sim.dist_to(o, e) <= r:
					return true
	return false


## Estado de niebla del jugador local (2 = visible) para una entidad.
func fog_state(e: SimEntity) -> int:
	if not fog_on or e.owner == local:
		return 2
	if e.is_building() and e.def.get("maravilla", false): # --- paso 7 --- la maravilla la ven todos
		return 2
	if sim.fog.is_visible(local, e):
		if e.is_building():
			_visto[e.id] = true # --- proceso 72 ---
		return 0 if _stealthed(e) else 2
	if not sim.fog.is_explored(local, e):
		return 0
	# --- proceso 72 --- en la niebla solo se recuerda lo que ya se vio: un edificio enemigo levantado
	# donde no mirabas no aparece hasta que lo ves (como AoE4).
	if e.is_building() and e.owner >= 0 and not _visto.has(e.id) and sim.enemies(local, e.owner):
		return 0
	return 1


func _render_fog(delta: float) -> void:
	if not fog_on:
		return
	if borde != null:
		borde.niebla(local, delta) # --- realismo (proceso/76) ---
	_fog_t -= delta
	if _fog_t > 0.0 or _fog_tick == sim.tick:
		return
	_fog_t = 0.1
	_fog_tick = sim.tick
	if not _paisaje_niebla: # --- proceso 72 --- árboles y arbustos desaturados en lo explorado
		_paisaje_niebla = true
		var om := ShaderMaterial.new()
		om.shader = preload("res://src/game/shaders/niebla_objeto.gdshader")
		om.set_shader_parameter("fog_tex", _fog_tex)
		om.set_shader_parameter("fog_on", true)
		om.set_shader_parameter("map_size", float(sim.map.n))
		_niebla_params(om)
		var todos: Array = []
		todos.append_array(_trees)
		todos.append_array(_bushes)
		if _penascos != null:
			todos.append(_penascos)
		for mmi: MultiMeshInstance3D in todos:
			# --- realismo 2 (proceso/78) --- la vegetación de tarjetas hace su niebla en su sombreador
			if mmi.multimesh.mesh.has_meta("tarjetas"):
				continue
			mmi.material_overlay = om
	_fog_img.set_data(sim.map.n, sim.map.n, false, Image.FORMAT_R8, sim.fog.grids[local])
	_fog_tex.update(_fog_img)
	# --- proceso 72 --- el recuerdo de lo que cayó en la niebla se borra al volver a ver el lugar
	for id: int in _fantasmas.keys():
		var g: Dictionary = _fantasmas[id]
		if _rect_visible(g["rect"]):
			var gn: Node3D = g["node"]
			efectos.polvo(gn.position + Vector3(0, 0.2, 0), Color(Palette.DIRT, 0.7), 3, 0.6, 0.8)
			gn.queue_free()
			_fantasmas.erase(id)
	# Árboles y arbustos: ocultos sin explorar, atenuados fuera de la vista.
	for id in _res_slot:
		var slot: Array = _res_slot[id]
		var st := sim.fog.state(local, slot[3], slot[4])
		if st == slot[5]:
			continue
		slot[5] = st
		var mm: MultiMesh = slot[0]
		if st == 0:
			_slot_xf(slot, Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO))
		else:
			_slot_xf(slot, slot[2])
			mm.set_instance_color(slot[1], slot[6]) # --- realismo --- la variación de cada árbol; la niebla la pone niebla_objeto.gdshader (proceso 72)


# --- proceso 72 ---
var _paisaje_niebla := false
var _penascos: MultiMeshInstance3D # --- proceso 115 ---


## Aro rojo sobre el blanco de lo que tenés elegido (la orden de atacar en curso), como AoE4.
func _preparar_focos() -> void:
	_focos.clear()
	var ya := {}
	if not base_linda.foto():
		for id in selected:
			var e: SimEntity = sim.by_id.get(id)
			if e == null or e.owner != local or not e.is_unit() or e.order != O.ATTACK or e.target < 0 or ya.has(e.target):
				continue
			var t: SimEntity = sim.by_id.get(e.target)
			if t == null or not t.alive or fog_state(t) < 2:
				continue
			ya[e.target] = true
			var vt: Dictionary = visuals.get(t.id, {})
			if vt.is_empty():
				continue
			var r := maxf(0.95, t.radius / 500.0 + 0.45) if t.is_unit() else maxf(1.2, float(maxi(t.w, t.h)) + 0.4)
			_focos.append([vt["node"], r])


## --- simulación en hilo (proceso/79) --- Los aros de `_preparar_focos`, en la posición del cuadro.
func _render_focos() -> void:
	var blancos := []
	for f: Array in _focos:
		if is_instance_valid(f[0]):
			blancos.append([(f[0] as Node3D).position, f[1]])
	efectos.focos(blancos)
# --- fin proceso 72 ---


## --- proceso/119 --- La figura fuera de la pantalla (más el margen) no hace sombra: la sombra de
## la gente no llega al borde desde más lejos que el margen, y las que estaban fuera de la cámara
## pero dentro de la distancia de las sombras se dibujaban enteras (sin LOD, que se elige solo en
## pantalla) en las cuatro cascadas: 13 millones de triángulos en el 4 contra 4 tardío. Al volver
## se devuelve lo que tenía y la figura animada vuelve a elegir su detalle y su sombra.
func _sombra_afuera(v: Dictionary, afuera: bool) -> void:
	if afuera:
		var gs: Array = []
		_each_geo(v["body"], func(g: GeometryInstance3D) -> void:
			if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				gs.append([g, g.cast_shadow])
				g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		v["sombra_fuera"] = gs
		return
	for x: Array in v.get("sombra_fuera", []):
		if is_instance_valid(x[0]):
			(x[0] as GeometryInstance3D).cast_shadow = x[1]
	v.erase("sombra_fuera")
	if v.has("anim"):
		(v["anim"] as AldeanoAnimado.Estado).lod_ver = -1
	elif v.has("cuad"):
		for j: AldeanoAnimado.Estado in (v["cuad"] as CuadrupedoAnimado.Estado).jinetes:
			j.lod_ver = -1


## `e`: la foto de la unidad (proceso/79), no la entidad de la simulación.
func _render_unit(e: SimEntity, v: Dictionary, alpha: float, delta: float) -> void:
	var node: Node3D = v["node"]
	var body: Node3D = v["body"]
	var prev: Vector3 = v["prev"]
	var cur: Vector3 = v["cur"]
	var before := node.position
	var np := prev.lerp(cur, alpha)
	# --- simulación en hilo (proceso/79) --- fuera de la pantalla: a su lugar una vez por tick,
	# sin girar ni animar; al volver, sigue desde ahí sin contar el salto como paso.
	if not _en_pantalla(np):
		if _tick_nuevo and np != before:
			node.position = np
		if float(v["spawn"]) > 0.0: # la que nace fuera de la pantalla ya está crecida al verla
			_escala_cuerpo(v, body, 1.0 if v.has("cuad") else float(v.get("k", _unit_k)), 10.0)
		if not v.has("afuera"):
			_sombra_afuera(v, true) # --- proceso/119 ---
		v["afuera"] = true
		return
	if v.has("afuera"):
		v.erase("afuera")
		_sombra_afuera(v, false) # --- proceso/119 ---
		before = np
	if np != node.position: # --- rendimiento 70 --- escribir la posición avisa a todos los hijos: solo si cambió
		node.position = np
	# El paso sigue a la distancia recorrida: no patina a ninguna velocidad de juego.
	# --- batalla (proceso/84, A1) --- Solo con un paso propio: el empujón desliza sin pasos ni giro.
	var propio: bool = v.get("propio", true)
	var walked := Vector2(node.position.x - before.x, node.position.z - before.z).length() if propio else 0.0
	v["walk"] = float(v.get("walk", 0.0)) + walked
	var move := cur - prev
	var moving := propio and move.length_squared() > 0.00004
	var want: float = v["yaw"]
	# En combate (al alcance de su blanco) mira siempre al blanco, aunque lo corran.
	if v.has("mira") and (not moving or v.get("pelea", false)): # --- simulación en hilo (proceso/79) --- el blanco, de la foto
		var d: Vector3 = v["mira"] - node.position
		if d.length_squared() > 0.0001:
			want = atan2(d.x, d.z)
	elif moving:
		want = atan2(move.x, move.z)
	var yaw := Pulido.girar(float(v["yaw"]), want, delta, "elefante" if e.def.get("elefante", false) else ("montado" if e.def.get("montado", false) else "")) # --- animación pulida ---
	if yaw != float(v["yaw"]) or v.get("yaw_drawn", 99.0) != yaw: # --- rendimiento 70 --- solo si cambió
		v["yaw"] = yaw
		v["yaw_drawn"] = yaw
		node.rotation.y = yaw
	if v.has("cuad"): # --- montados (proceso/63) ---
		_render_cuad(e, v, moving, walked, delta)
		_escala_cuerpo(v, body, 1.0, delta)
		return
	if v.has("anim"):
		var ta := Time.get_ticks_usec() # --- rendimiento 70 --- medición
		_render_anim(e, v, moving, walked, delta)
		us_anim += Time.get_ticks_usec() - ta
		_escala_cuerpo(v, body, float(v.get("k", _unit_k)), delta)
		return
	# Animaciones de maqueta: paso, trabajo y golpe.
	var phase: float = v["phase"]
	var bob := 0.0
	var tilt := 0.0
	var heavy: bool = e.def.get("elefante", false)
	var mounted: bool = e.def.get("montado", false)
	if moving:
		var stride := 3.2 if heavy else (6.5 if mounted else 9.0) # radianes por casilla
		var amp := 0.05 if heavy else (0.09 if mounted else 0.06)
		var w := float(v["walk"]) * stride + phase
		bob = absf(sin(w)) * amp * _unit_k
		tilt = sin(w) * (0.025 if heavy else 0.06)
		if heavy:
			body.rotation.z = sin(w * 0.5) * 0.04
	elif e.order == O.ATTACK and e.anchored and int(e.def.get("alcance", 0)) > 1500:
		# Tensar antes del disparo: se inclina hacia atrás a medida que se recarga.
		var k := 1.0 - clampf(float(e.cooldown) / float(maxi(1, int(e.def.get("cadencia_ms", 1000)))), 0.0, 1.0)
		tilt = -k * 0.18
	elif e.anchored and (e.order == O.GATHER or e.order == O.BUILD):
		tilt = maxf(0.0, sin(_time * 6.0 + phase)) * 0.35
	v["lunge"] = maxf(0.0, float(v["lunge"]) - delta * 5.0)
	var lunge: float = v["lunge"]
	if v.has("asedio"): # --- proceso/116 --- la máquina no se hamaca: se mueven sus partes
		var carga := 1.0
		if e.order == O.ATTACK and e.anchored:
			carga = clampf(1.0 - float(e.cooldown) / float(maxi(1, int(e.def.get("cadencia_ms", 1000)))), 0.0, 1.0)
		AsedioModelo.animar(v["asedio"], float(v["walk"]) / maxf(0.01, body.scale.x), carga, lunge)
		body.position = Vector3(0, bob * 0.3, 0)
		body.rotation.x = tilt * 0.15
	else:
		body.position = Vector3(0, bob, lunge * 0.22)
		body.rotation.x = tilt + lunge * 0.3
	v["spawn"] = maxf(0.0, float(v["spawn"]) - delta * 3.0)
	body.scale = Vector3.ONE * float(v.get("k", _unit_k)) * (1.0 - float(v["spawn"]) * 0.7)
	var carry: MeshInstance3D = v["carry"]
	carry.visible = e.carry > 0
	if carry.visible:
		carry.material_override = Meshes.mat(Palette.RES.get(e.carry_res, Color.WHITE))


## Figura animada (AldeanoAnimado): fuera de la pantalla no se anima; lejos de la cámara, a la
## mitad de cuadros; con muchas en pantalla, por turnos (render): entre turno y turno se junta
## la distancia y el tiempo, y se aplican juntos. Lejos (o con mucha gente en pantalla), las
## que hacen lo mismo comparten esqueleto.
func _render_anim(e: SimEntity, v: Dictionary, moving: bool, walked: float, delta: float) -> void:
	var node: Node3D = v["node"]
	var av: AldeanoAnimado.Estado = v["anim"]
	var div := _anim_div if av.coro == null else _anim_div_comp
	var dist := 0.0
	if _anim_cam != null:
		if not _anim_cam.is_position_in_frustum(node.position + Vector3(0, 0.4, 0)):
			return
		# En la escala de la lente de referencia (proceso/59): la cámara está más cerca con la
		# lente abierta, pero lo que importa es cuánto mide la figura en pantalla.
		dist = _anim_cam.global_position.distance_to(node.position) / _anim_k
		if dist > AldeanoAnimado.lejos_m:
			div *= 2
		AldeanoAnimado.poner_lod(av, dist) # --- rendimiento 70 --- malla según la distancia
	var lejos := dist > AldeanoAnimado.compartir_desde_m or (_anim_total_prev > AldeanoAnimado.compartir_con_mas_de and dist > AldeanoAnimado.cerca_m)
	_anim_total += 1
	if av.coro == null:
		_anim_vis += 1
	av.walk_acc += walked
	av.dt_acc += delta * velocidad
	if v.get("golpe", false):
		v["golpe"] = false
		av.golpe = true
	if v.get("recibe", false):
		v["recibe"] = false
		av.recibe = true
	if (e.id + _anim_frame) % div != 0 and not av.sin_pose():
		return
	var t0 := Time.get_ticks_usec()
	av.sin_espera = v.has("off_granja") # --- proceso 120 (T3) --- los saltos entre hileras, con pasos
	AldeanoAnimado.actualizar(av, e, foto, moving, av.walk_acc, av.dt_acc, av.golpe, av.recibe, lejos)
	av.walk_acc = 0.0
	av.dt_acc = 0.0
	av.golpe = false
	av.recibe = false
	AldeanoAnimado.us_actualizar += Time.get_ticks_usec() - t0


# --- montados (proceso/63) ---
var _cuad_vis := 0
var _cuad_div := 1


## Montado o rebaño animado: fuera de la pantalla no se anima; lejos de la cámara, a la mitad de
## cuadros (se junta la distancia y el tiempo y se aplican juntos, como la gente).
func _render_cuad(e: SimEntity, v: Dictionary, moving: bool, walked: float, delta: float) -> void:
	var st: CuadrupedoAnimado.Estado = v["cuad"]
	st.walk_acc += walked
	st.dt_acc += delta * velocidad
	if v.get("golpe", false):
		v["golpe"] = false
		st.golpe = true
	if v.get("recibe", false):
		v["recibe"] = false
		st.recibe = true
	var node: Node3D = v["node"]
	var dist := 0.0
	if _anim_cam != null:
		if not _anim_cam.is_position_in_frustum(node.position + Vector3(0, 0.5, 0)):
			return
		dist = _anim_cam.global_position.distance_to(node.position) / _anim_k
		for j: AldeanoAnimado.Estado in st.jinetes: # --- rendimiento 70 --- jinetes con su detalle
			AldeanoAnimado.poner_lod(j, dist)
	# Presupuesto: con más de montados.rendimiento.max_por_cuadro en pantalla, cada uno se
	# actualiza cada _cuad_div cuadros (lejos, el doble); entre turnos se junta lo recorrido.
	_cuad_vis += 1
	var div := _cuad_div * (2 if dist > CuadrupedoAnimado.lejos_m else 1)
	if (e.id + _anim_frame) % div != 0:
		return
	var lejos := dist > AldeanoAnimado.compartir_desde_m or (_anim_total_prev > AldeanoAnimado.compartir_con_mas_de and dist > AldeanoAnimado.cerca_m)
	CuadrupedoAnimado.actualizar(st, e, foto, moving, st.walk_acc, st.dt_acc, st.golpe, st.recibe, lejos)
	st.walk_acc = 0.0
	st.dt_acc = 0.0
	st.golpe = false
	st.recibe = false


func _render_fauna(v: Dictionary, rock: MeshInstance3D, delta: float) -> void:
	var st: CuadrupedoAnimado.Estado = v["cuad"] # (lo mata _tick_roca cuando la carnean)
	st.dt_acc += delta * velocidad
	if _anim_cam != null and not _anim_cam.is_position_in_frustum(rock.position + Vector3(0, 0.3, 0)):
		return
	CuadrupedoAnimado.pasear(st, st.dt_acc)
	st.dt_acc = 0.0


## --- simulación en hilo (proceso/79) --- Con la simulación quieta, en el tick: solo cuando cambia
## algo de lo que se dibuja (vida, obra, dueño del sitio, niebla, edad o el estandarte); el
## asentarse al terminar (la escala) va en `dibujar`, solo mientras dura.
func _tick_edificio(e: SimEntity, v: Dictionary) -> void:
	var fs := fog_state(e)
	var edad: int = _edades[e.owner] if e.owner >= 0 and e.owner < _edades.size() else 1
	var sig := (((((e.hp * 4194304 + e.progress) * 2 + int(e.built)) * 64 + e.holder + 1) * 4 + fs) * 8) + edad
	if v.get("sig", -1) == sig and v["look"] != "":
		return
	v["sig"] = sig
	_render_building(e, v, fs)


func _render_building(e: SimEntity, v: Dictionary, fs: int) -> void:
	var found: MeshInstance3D = v["found"]
	if v.has("flag") and v.get("flag_de", -2) != e.holder: # --- rendimiento 70 --- solo si cambió de dueño
		v["flag_de"] = e.holder
		(v["flag"] as MeshInstance3D).material_override = Meshes.mat(Palette.team(e.holder) if e.holder >= 0 else Color("e8e2d4"), 0.6, 0.25)
	(v["node"] as Node3D).visible = fs > 0
	# Etapa de obra o edad nueva: se rehace el cuerpo (lo ajeno, solo si se ve).
	var look := _look(e)
	if look != v["look"] and fs == 2:
		var aged := e.built and str(v["look"]).begins_with("f")
		var termino := e.built and str(v["look"]).begins_with("o") and Piezas.clase(e.def) == Piezas.Clase.NADA
		_build_struct(e, v, look)
		if termino: # --- proceso/114 --- se va el andamio con una ronda de polvo
			EstadoEdificio.polvo_fin(v["node"], e.w, e.h)
		if aged:
			v["pop"] = 0.7
	var struct: Node3D = v["struct"]
	if fs != int(v.get("fog_drawn", -1)):
		v["fog_drawn"] = fs
		var ov := Meshes.fog_overlay() if fs == 1 else null
		_each_geo(struct, func(g: GeometryInstance3D) -> void: g.material_overlay = ov)
		v.erase("danio_capa") # --- proceso/114 --- la capa del daño se vuelve a poner encima
	if v.has("obra") and not e.built: # --- animación pulida --- el modelo sube con la obra
		Pulido.revelar(v["obra"], 100.0 * float(e.progress) / float(maxi(1, e.build_time)))
	var cls_d := Piezas.clase(e.def)
	if fs == 2 and cls_d == Piezas.Clase.NADA:
		Pulido.danio(v, e, struct) # --- animación pulida (proceso/114: grietas, hollín, humo, fuego y restos) ---
	elif fs == 2 and cls_d == Piezas.Clase.MURO:
		Pulido.danio(v, e, struct, true)
	# --- rendimiento 70 --- la escala se escribe solo si cambia: cada escritura avisa a todas las
	# piezas del edificio (un recinto tiene decenas) y con cientos de edificios era lo más caro.
	found.visible = not e.built
	v["built"] = e.built
	if e.built and float(v["pop"]) > 0.0:
		_animando[e.id] = v
	elif struct.scale != Vector3.ONE:
		struct.scale = Vector3.ONE


## El edificio que se termina o cambia de edad se asienta (crece un poco y vuelve) cuadro a cuadro.
func _asentar(id: int, v: Dictionary, delta: float) -> void:
	var struct: Node3D = v.get("struct")
	if not bool(v.get("built", false)) or v.has("fuera") or struct == null or not is_instance_valid(struct):
		_animando.erase(id)
		return
	var pop := maxf(0.0, float(v["pop"]) - delta * 2.5)
	v["pop"] = pop
	var sc := Vector3(1.0 + pop * 0.06, 1.0 + pop * 0.1, 1.0 + pop * 0.06)
	if struct.scale != sc:
		struct.scale = sc
	if pop <= 0.0:
		_animando.erase(id)


## --- rendimiento 70 --- El cuerpo crece al aparecer; después la escala queda quieta y no se
## vuelve a escribir (cada escritura avisa a la malla, la piel y el anillo).
func _escala_cuerpo(v: Dictionary, body: Node3D, k: float, delta: float) -> void:
	var sp: float = v["spawn"]
	if sp <= 0.0 and v.get("k_drawn", -1.0) == k:
		return
	sp = maxf(0.0, sp - delta * 3.0)
	v["spawn"] = sp
	body.scale = Vector3.ONE * k * (1.0 - sp * 0.7)
	v["k_drawn"] = k if sp <= 0.0 else -1.0


## --- simulación en hilo (proceso/79) --- Los anillos, solo de lo elegido y lo que está bajo el
## mouse (y los que había que apagar), no de todas las unidades en cada cuadro.
func _render_anillos() -> void:
	var ahora := {}
	if not base_linda.foto(): # --- fluidez 7 --- (modo foto: sin anillos)
		for id: int in selected:
			ahora[id] = true
		if hovered >= 0:
			ahora[hovered] = true
	for id: int in _anillos:
		if not ahora.has(id):
			var vo: Dictionary = visuals.get(id, {})
			if vo.has("ring") and vo["ring"] != null:
				(vo["ring"] as MeshInstance3D).visible = false
	for id: int in ahora:
		var v: Dictionary = visuals.get(id, {})
		if v.has("ring") and v["ring"] != null and not v.has("fuera"):
			_update_ring(id, v)
	_anillos = ahora


func _update_ring(id: int, v: Dictionary) -> void:
	var ring: MeshInstance3D = v["ring"]
	var sel := selected.has(id)
	var hov := hovered == id
	ring.visible = (sel or hov) and not base_linda.foto() # --- fluidez 7 --- (modo foto: sin anillos)
	if ring.visible and (v["node"] as Node3D).visible:
		# --- realismo (proceso/76) --- aro fino y sutil (data/interfaz.json → mundo.anillo)
		var an: Dictionary = Overlay.mundo().get("anillo", {})
		var c := Color(String(an.get("propio", "ffffff")))
		if int(v.get("owner", -1)) != local:
			c = Color(String(an["rival"])) if String(an.get("rival", "")) != "" else Indicadores.tono(Palette.UI_BAD, true)
		c.a = float(an.get("alfa_elegido", 95)) / 100.0
		if hov and not sel:
			c.a = float(an.get("alfa_mouse", 45)) / 100.0
		# --- proceso/101 --- más fuerte con «Indicadores marcados» (Opciones)
		c.a = Indicadores.alfa(c.a)
		var rm := ring.material_override as ShaderMaterial
		rm.set_shader_parameter("color", c)
		rm.set_shader_parameter("thickness", Indicadores.ancho(float(an.get("grosor_unidad" if v.get("kind", "") == "unit" else "grosor_edificio", 0.05))))


func _preparar_rally() -> void:
	_rally_en = null
	if selected.size() != 1:
		return
	var b: SimEntity = sim.by_id.get(selected.keys()[0])
	if b == null or not b.is_building() or b.owner != local or not b.rally_set:
		return
	_rally_en = to_world(b.rally_x, b.rally_y)


func _render_rally() -> void:
	_rally_flag.visible = _rally_en != null
	if _rally_en == null:
		return
	if _rally_flag.position != _rally_en:
		_rally_flag.position = _rally_en
	_rally_flag.rotation.y = sin(_time * 2.0) * 0.15


func _render_fx(delta: float) -> void:
	var keep: Array[Dictionary] = []
	for f in _fx:
		f["t"] += delta
		var k: float = clampf(f["t"] / f["dur"], 0.0, 1.0)
		var node: Node3D = f["node"]
		match f["kind"]:
			"proj":
				var from: Vector3 = f["from"]
				var to: Vector3 = f["to"]
				var p := from.lerp(to, k)
				p.y += sin(k * PI) * float(f["arc"])
				var dir := p - node.position
				if dir.length_squared() > 0.00001 and absf(dir.normalized().y) < 0.99:
					node.look_at_from_position(node.position, p, Vector3.UP)
				node.position = p
			"marker":
				var c: Color = f["color"]
				if f.has("llena"): # --- proceso 72 --- marca del asedio de área: no se achica, se llena
					var ll: Array = f["llena"]
					(f["mat"] as ShaderMaterial).set_shader_parameter("fill", lerpf(ll[0], ll[1], k))
					(f["mat"] as ShaderMaterial).set_shader_parameter("color", Color(c, c.a * (0.75 + 0.25 * sin(k * PI * 6.0) * (1.0 - k))))
				else:
					node.scale = Vector3.ONE * (1.0 - k * float(f.get("achica", 0.5)))
					(f["mat"] as ShaderMaterial).set_shader_parameter("color", Color(c, c.a * (1.0 - k * k)))
			"die_unit":
				var fall := clampf(f["t"] / 0.35, 0.0, 1.0)
				node.rotation = Vector3(fall * PI * 0.5 * 0.95, f["yaw"], 0)
				node.position.y = -maxf(0.0, f["t"] - 1.2) * 0.4
			"die_anim":
				for ap: AnimationPlayer in f.get("aps", [f["ap"]]):
					ap.advance(delta * velocidad)
				node.position.y = -maxf(0.0, f["t"] - 1.6) * 0.4
			"die_building":
				node.position.y = -k * k * 3.2
				node.rotation.z = sin(f["t"] * 30.0) * 0.015 * (1.0 - k)
			# --- fluidez 3 ---
			"destello": # (sin la simulación: proceso/79; si no hay visual, queda donde nació)
				var vd: Dictionary = visuals.get(f["id"], {})
				if not vd.is_empty() and is_instance_valid(vd["node"]):
					node.position = (vd["node"] as Node3D).position + Vector3(0, 0.06, 0)
				var on := fmod(k * float(f["n"]) * 2.0, 2.0) < 1.2
				var cd: Color = f["color"]
				(f["mat"] as ShaderMaterial).set_shader_parameter("color", Color(cd, cd.a * ((1.0 - k * 0.5) if on else 0.15)))
				node.scale = Vector3.ONE * (1.0 + 0.12 * sin(k * PI))
			"pulso":
				node.scale = Vector3.ONE * (1.0 + k * float(f["crece"]))
				var cp: Color = f["color"]
				(f["mat"] as ShaderMaterial).set_shader_parameter("color", Color(cp, (1.0 - k) * 0.9))
			# --- fin fluidez 3 ---
			"dust":
				var s: float = f["size"]
				node.scale = Vector3.ONE * (0.2 + k * s * 1.6)
				node.position.y += delta * 0.4
				(f["mat"] as StandardMaterial3D).albedo_color.a = 0.6 * (1.0 - k)
		if k >= 1.0:
			node.queue_free()
		else:
			keep.append(f)
	_fx = keep


func set_grid(on: bool) -> void:
	ground_mat.set_shader_parameter("grid_alpha", Construccion.num("cuadricula_global_alfa", 0.09) if on else 0.0) # --- proceso 80 --- tenue: la fuerte va alrededor del cursor


## Tintes del suelo por bioma (data/ambiente.json → suelo). --- luz por bioma (proceso/107) ---
## aparte para que «Luz suave» (Opciones → Gráficos) cambie el suelo en la partida.
func aplicar_suelo_ambiente() -> void:
	if ground_mat == null:
		return
	var su: Dictionary = Ambiente.of(sim.skin)["suelo"]
	ground_mat.set_shader_parameter("dry_tint", Ambiente.col(su["seco"]))
	ground_mat.set_shader_parameter("dirt_tint", Ambiente.col(su["tierra"]))
	ground_mat.set_shader_parameter("rock_tint", Ambiente.col(su["roca"]))
	ground_mat.set_shader_parameter("lush_col", Ambiente.col(su["alto"]))
	ground_mat.set_shader_parameter("wet_k", Ambiente.pct(su["humedo"]))
	ground_mat.set_shader_parameter("suelo_valor", Ambiente.pct(su.get("valor", 100))) # --- proceso 64 ---
	ground_mat.set_shader_parameter("suelo_sat", Ambiente.pct(su.get("saturacion", 100)))
	ground_mat.set_shader_parameter("suelo_calvas", Ambiente.pct(su.get("calvas", 0)))
	ground_mat.set_shader_parameter("lecho_valor", Ambiente.pct(su.get("lecho", 100)))
	AguaVista.suelo(ground_mat, Ambiente.of(sim.skin)["agua"]) # --- proceso/126 --- arena mojada o barro en la orilla
	# --- proceso 115 --- suelo en mosaico, cascajo, suelo desnudo y sendas (ambiente.json → mosaico, sendas)
	var mo: Dictionary = Ambiente.of(sim.skin).get("mosaico", {})
	var k4 := Vector4.ZERO
	var v4 := Vector4.ONE
	var bk4 := Vector4.ONE # --- proceso/130 --- borde y tapado por material
	var a4 := Vector4.ONE
	var nombres := ["humeda", "arena", "musgo", "ocre"]
	for i in 4:
		var mi: Dictionary = mo.get(nombres[i], {})
		k4[i] = Ambiente.pct(mi.get("pct", 0))
		v4[i] = Ambiente.pct(mi.get("valor", 100))
		bk4[i] = Ambiente.pct(mi.get("borde_x", 100))
		a4[i] = Ambiente.pct(mi.get("tapa", 100))
		ground_mat.set_shader_parameter("mos_" + nombres[i], Ambiente.col(mi.get("color", "ffffff")))
	ground_mat.set_shader_parameter("mos_k", k4)
	ground_mat.set_shader_parameter("mos_v", v4)
	ground_mat.set_shader_parameter("mos_bk", bk4)
	ground_mat.set_shader_parameter("mos_a", a4)
	ground_mat.set_shader_parameter("mos_escala", 1.0 / maxf(4.0, float(mo.get("tam_casillas", 34))))
	ground_mat.set_shader_parameter("mos_borde", Ambiente.pct(mo.get("borde_pct", 14)))
	for k: String in ["cascajo", "desnudo"]:
		var c: Dictionary = mo.get(k, {})
		var pre := "casc" if k == "cascajo" else "desn"
		ground_mat.set_shader_parameter(pre + "_col", Ambiente.col(c.get("color", "ffffff")))
		ground_mat.set_shader_parameter(pre + "_k", Ambiente.pct(c.get("fuerza", 0)))
	var se: Dictionary = Ambiente.of(sim.skin).get("sendas", {})
	ground_mat.set_shader_parameter("senda_col", Ambiente.col(se.get("color", "ffffff")))
	ground_mat.set_shader_parameter("senda_k", Ambiente.pct(se.get("fuerza", 0)))
	ground_mat.set_shader_parameter("senda_umbral", Ambiente.pct(se.get("umbral_suelo", 16)))
	ground_mat.set_shader_parameter("senda_borde", Ambiente.pct(se.get("borde_pct", 22))) # --- proceso 120 (T1) ---
	ground_mat.set_shader_parameter("senda_eje", Ambiente.pct(se.get("oscuro_pct", 0)))

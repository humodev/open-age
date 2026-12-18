class_name EstadoEdificio
extends RefCounted
## Estado de los edificios en la imagen (proceso/114-obra-y-derrumbe): obra, daño y derrumbe
## GENÉRICOS, para cualquier edificio de cualquier pueblo sin trabajo por modelo. Todo sale de la
## caja del cuerpo (AABB), del material del modelo (data/materiales_edificio.json) y del pueblo;
## los números, de data/arte_estado_edificio.json. Solo imagen: lee la simulación y no decide
## nada (docs/06); el hash no cambia.
##
## Lo que otros pueden reusar (p. ej. los efectos de fuego de otra etapa):
##   - `zocalos(caja, w, h, id)`: puntos del techo, de los lados y del pie para humo y fuego.
##   - `emisor(clase_cfg, en, lado, una_vez)`: humo, fuego, chispas o polvo desde los datos.
##   - `capa(nivel)`: la capa del daño (overlay) de un nivel 1 a 3.
##   - `escombros(lado, id, familias, k)`: montón de escombros por material.
##   - `familias_de(modelo, civ, estilo_muro)`: de qué material son los escombros.
## Pulido (src/game/pulido.gd) arma la obra y el derrumbe con esto; WorldView le pasa el daño.

static var _cfg := {}
static var vista: WorldView # para el polvo de siempre (WorldView._dust) y la cámara
static var _andamios := {}
static var _tierras := {}
static var _capas := {}
static var _mats_color := {}
static var _activos: Array[Dictionary] = [] # daño con efectos: {raiz, fuegos, humos, chispas, luz, pos}
static var _lod_t := 0.0
static var _reloj := 0.0


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte_estado_edificio.json"))
		_cfg = raw if raw is Dictionary else {"_vacio": true}
	return _cfg


static func sec(nombre: String) -> Dictionary:
	return cfg().get(nombre, {})


## Los topes y cantidades del preset de efectos (graficos.json → efectos; en las pruebas sin
## opciones, «medios»).
static func calidad() -> Dictionary:
	var c: Dictionary = sec("calidad")
	var n := Graficos.efectos if Graficos.efectos != "" else "medios"
	return c.get(n, c.get("medios", {}))


static func _h(a: int, b: int) -> int:
	return absi((a * 73856093) ^ (b * 19349663) ^ ((a + b) * 83492791)) % 1000003


static func _u(a: int, b: int) -> float:
	return float(_h(a, b) % 10007) / 10007.0


# ---------------------------------------------------------------- Zócalos (para el humo y el fuego)

## Puntos de efectos de un edificio, en el espacio de su nodo, desde su caja: `techo` (de 1 a 4
## según el lado mayor; el primero, al centro y más alto), `lados` (a media altura en las cuatro
## caras) y `pie` (en el suelo, junto a las cuatro caras). Siempre los mismos para el mismo id.
static func zocalos(caja: AABB, w: float, h: float, id: int) -> Dictionary:
	var zc: Dictionary = sec("zocalos")
	var lado := maxf(w, h)
	var tabla: Array = zc.get("techo_por_lado", [1, 2, 3, 4])
	var n := int(tabla[clampi(int(lado) - 2, 0, tabla.size() - 1)]) if lado >= 2.0 else int(tabla[0])
	var cx := caja.position.x + caja.size.x * 0.5
	var cz := caja.position.z + caja.size.z * 0.5
	var top := caja.end.y
	var r := lado * float(zc.get("radio_pct", 24)) / 100.0
	var techo: Array = []
	for i in n:
		var ang := float(((id * 7 + i * 3) % 12)) / 12.0 * TAU
		var rr := 0.0 if i == 0 else r
		var y := top * float(zc.get("alto_centro_pct" if i == 0 else "alto_borde_pct", 88 if i == 0 else 66)) / 100.0
		techo.append(Vector3(cx + cos(ang) * rr, y, cz + sin(ang) * rr))
	var lados: Array = []
	var pie: Array = []
	var hx := caja.size.x * 0.5
	var hz := caja.size.z * 0.5
	for d: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var j := (_u(id, int(d.x * 3 + d.y * 7) + 11) - 0.5) * 0.6
		var off := Vector2(d.x * hx + d.y * j * hx, d.y * hz + d.x * j * hz)
		lados.append(Vector3(cx + off.x, top * 0.5, cz + off.y))
		pie.append(Vector3(cx + off.x * 1.08, 0.0, cz + off.y * 1.08))
	return {"techo": techo, "lados": lados, "pie": pie}


# ---------------------------------------------------------------- Emisores

## Un emisor de partículas desde una clase de los datos (humo, fuego, chispas, polvo). `una_vez`:
## una sola tanda (el polvo del derrumbe). Las cantidades se multiplican por calidad.particulas.
static func emisor(c: Dictionary, en: Vector3, lado: float, una_vez := false) -> GPUParticles3D:
	var p := Pulido._emisor("x", en, {"x": c}, lado)
	var k := float(calidad().get("particulas", 1.0))
	p.amount = maxi(2, int(round(float(c.get("cantidad", 16)) * k)))
	if una_vez:
		p.one_shot = true
		p.explosiveness = 0.85
		p.preprocess = 0.0
		var pm := p.process_material as ParticleProcessMaterial
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
		pm.emission_ring_axis = Vector3.UP
		pm.emission_ring_height = 0.1
		pm.emission_ring_radius = float(c.get("radio", 0.5)) * maxf(1.0, lado * 0.5)
		pm.emission_ring_inner_radius = pm.emission_ring_radius * 0.4
		pm.damping_min = 0.6
		pm.damping_max = 1.2
	p.visibility_aabb = AABB(Vector3(-3, -1, -3) * maxf(1.0, lado * 0.5), Vector3(6, 8, 6) * maxf(1.0, lado * 0.5))
	return p


## Fuego: las partículas brillan (el material de Pulido para el fuego, aditivo).
static func emisor_fuego(c: Dictionary, en: Vector3, lado: float) -> GPUParticles3D:
	var p := emisor(c, en, lado)
	var qm := p.draw_pass_1 as QuadMesh
	qm.material = Pulido._mat_fuego
	return p


# ---------------------------------------------------------------- Obra

## El tipo de andamio del pueblo (madera, rollizo, bambú, caña).
static func tipo_andamio(civ: String) -> Dictionary:
	var a: Dictionary = sec("obra").get("andamio", {})
	var t := str((a.get("por_pueblo", {}) as Dictionary).get(civ, a.get("defecto", "madera")))
	var tipos: Dictionary = a.get("tipos", {})
	var d: Dictionary = (tipos.get(t, tipos.get("madera", {})) as Dictionary).duplicate()
	d["_clave"] = t
	return d


## Andamio generado alrededor de una caja de `w` × `d` y `alto` metros (centrado en el origen),
## del material del pueblo. Postes cada paso_m en el perímetro, travesaños cada nivel_m,
## tablones y diagonales en los dos lados que dan a la cámara (−x y −z), telas en los de atrás,
## ataduras en las juntas y nudos en el bambú y la caña. En caché por tipo y medida.
static func andamio(w: float, d: float, alto: float, civ: String) -> ArrayMesh:
	var tp := tipo_andamio(civ)
	var key := "%s_%d_%d_%d" % [tp["_clave"], roundi(w * 20.0), roundi(d * 20.0), roundi(alto * 10.0)]
	if _andamios.has(key):
		return _andamios[key]
	var p: Array = []
	var r := float(tp.get("radio", 0.03))
	var cuad := bool(tp.get("cuadrado", false))
	var palos: Array = tp.get("palo", ["#8a6a44"])
	var sep := float(tp.get("separa_m", 0.14))
	var hx := w * 0.5 + sep
	var hz := d * 0.5 + sep
	var top := alto + float(tp.get("sobresale_m", 0.2))
	var paso := maxf(0.3, float(tp.get("paso_m", 1.0)))
	# Postes en el perímetro.
	var postes: Array = []
	var nx := maxi(1, int(ceil(2.0 * hx / paso)))
	var nz := maxi(1, int(ceil(2.0 * hz / paso)))
	for i in nx + 1:
		var x := -hx + 2.0 * hx * float(i) / float(nx)
		postes.append(Vector2(x, -hz))
		postes.append(Vector2(x, hz))
	for j in range(1, nz):
		var z := -hz + 2.0 * hz * float(j) / float(nz)
		postes.append(Vector2(-hx, z))
		postes.append(Vector2(hx, z))
	var nudos := bool(tp.get("nudos", false))
	var nudo_m := maxf(0.15, float(tp.get("nudo_m", 0.3)))
	var col_nudo := Color(str(tp.get("nudo", "#7c6c3a")))
	for k in postes.size():
		var c: Vector2 = postes[k]
		var col := Color(str(palos[k % palos.size()]))
		var hh := top - float(k % 3) * 0.06
		var poste: Mesh = Meshes.box(r * 2.0, hh, r * 2.0) if cuad else Meshes.cyl(r * 0.9, r, hh, 5)
		p.append([poste, Meshes.xf(Vector3(c.x, hh * 0.5, c.y), Vector3(float(k % 5) - 2.0, 0, float(k % 3) - 1.0)), col])
		if nudos:
			var y := nudo_m * (0.5 + 0.5 * float(k % 2))
			while y < hh - 0.05:
				p.append([Meshes.cyl(r * 1.25, r * 1.25, 0.018, 5), Meshes.xf(Vector3(c.x, y, c.y)), col_nudo])
				y += nudo_m
	# Travesaños, tablones, diagonales y ataduras por nivel.
	var nivel_m := maxf(0.3, float(tp.get("nivel_m", 0.6)))
	var niveles := maxi(1, int(alto / nivel_m))
	var col_trav := Color(str(palos[0])).darkened(0.08)
	var tablon := Color(str(tp.get("tablon", "#a68a5e")))
	var ata := Color(str(tp.get("atadura", "#c8b488")))
	var rt := r * 0.8
	for i in niveles:
		var y := float(i + 1) * alto / (float(niveles) + 0.25)
		for s in [-1.0, 1.0]:
			p.append([Meshes.box(hx * 2.0 + 0.1, rt * 2.0, rt * 2.0), Meshes.xf(Vector3(0, y, s * hz)), col_trav])
			p.append([Meshes.box(rt * 2.0, rt * 2.0, hz * 2.0 + 0.1), Meshes.xf(Vector3(s * hx, y, 0)), col_trav])
		if bool(tp.get("tablones", true)):
			p.append([Meshes.box(hx * 1.8, 0.025, 0.16), Meshes.xf(Vector3(0, y - 0.03, -hz - 0.09)), tablon])
			p.append([Meshes.box(0.16, 0.025, hz * 1.8), Meshes.xf(Vector3(-hx - 0.09, y - 0.03, 0)), tablon.darkened(0.05)])
		if bool(tp.get("ataduras", false)):
			for c: Vector2 in [Vector2(-hx, -hz), Vector2(hx, -hz), Vector2(-hx, hz), Vector2(hx, hz)]:
				p.append([Meshes.box(r * 3.0, 0.05, r * 3.0), Meshes.xf(Vector3(c.x, y, c.y)), ata])
		if bool(tp.get("diagonales", true)):
			var y0 := float(i) * alto / (float(niveles) + 0.25)
			var dy := y - y0
			var lx := sqrt(dy * dy + 4.0 * hx * hx)
			var lz := sqrt(dy * dy + 4.0 * hz * hz)
			var sg := 1.0 if i % 2 == 0 else -1.0
			p.append([Meshes.box(rt * 1.8, lx, rt * 1.8), Meshes.xf(Vector3(0, (y0 + y) * 0.5, -hz - 0.03), Vector3(0, 0, sg * rad_to_deg(atan2(2.0 * hx, dy)))), col_trav])
			p.append([Meshes.box(rt * 1.8, lz, rt * 1.8), Meshes.xf(Vector3(-hx - 0.03, (y0 + y) * 0.5, 0), Vector3(sg * rad_to_deg(atan2(2.0 * hz, dy)), 0, 0)), col_trav])
	# Telas colgadas en los dos lados de atrás (no tapan lo que sube).
	var telas: Array = tp.get("telas", [])
	if not telas.is_empty():
		var t_alto := alto * float(tp.get("tela_alto_pct", 50)) / 100.0
		var ty := alto - t_alto * 0.5
		for k in 2:
			var col := Color(str(telas[k % telas.size()]))
			p.append([Meshes.box(hx * 0.95, t_alto * (1.0 if k == 0 else 0.8), 0.012), Meshes.xf(Vector3(hx * (0.5 if k == 0 else -0.45), ty, hz + 0.03)), col])
			p.append([Meshes.box(0.012, t_alto * (0.85 if k == 0 else 1.0), hz * 0.95), Meshes.xf(Vector3(hx + 0.03, ty, hz * (0.45 if k == 0 else -0.5))), col.darkened(0.06)])
	var m := Meshes.merge(p)
	_andamios[key] = m
	return m


## La tierra removida bajo la obra: una mancha irregular, un poco más grande que la huella, de
## borde suave (alfa por vértice). Siempre la misma para el mismo id.
static func tierra(w: float, d: float, id: int) -> MeshInstance3D:
	var tc: Dictionary = sec("obra").get("tierra", {})
	var n := int(tc.get("puntos", 22))
	var mg := float(tc.get("margen_m", 0.45))
	var irr := float(tc.get("irregular_pct", 22)) / 100.0
	var col := Color(str(tc.get("color", "#5b4a36")))
	col.a = float(tc.get("alfa", 0.85))
	var borde := Color(str(tc.get("color_borde", "#6e5c44")))
	borde.a = 0.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx := w * 0.5 + mg
	var hz := d * 0.5 + mg
	var dentro: Array = []
	var fuera: Array = []
	for i in n:
		var a := float(i) / float(n) * TAU
		# Rectángulo redondeado: de la huella hacia afuera, con el borde movido por el id.
		var cs := cos(a)
		var sn := sin(a)
		var k := 1.0 / maxf(absf(cs) / hx, absf(sn) / hz)
		var j := 1.0 - irr * _u(id, i)
		var pt := Vector2(cs, sn) * k * j
		fuera.append(pt)
		dentro.append(pt * 0.78)
	for i in n:
		var i2 := (i + 1) % n
		var a0: Vector2 = dentro[i]
		var a1: Vector2 = dentro[i2]
		var b0: Vector2 = fuera[i]
		var b1: Vector2 = fuera[i2]
		for v: Array in [[Vector2.ZERO, col], [a1, col], [a0, col], [a0, col], [a1, col], [b1, borde], [a0, col], [b1, borde], [b0, borde]]:
			var q: Vector2 = v[0]
			st.set_color(v[1])
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(q.x, 0.02, q.y))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	if not _tierras.has("mat"):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 1.0
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_tierras["mat"] = m
	mi.material_override = _tierras["mat"]
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.name = "Tierra"
	return mi


## Al terminar la obra se va el andamio con una ronda de polvo alrededor de la huella.
static func polvo_fin(nodo: Node3D, w: float, d: float) -> void:
	if vista == null or nodo == null or not nodo.is_inside_tree() or not bool(calidad().get("polvo_obra", true)):
		return
	var eo := sec("obra")
	var n := int(eo.get("terminar_polvo", 10))
	for i in n:
		var a := float(i) / float(maxi(1, n)) * TAU
		var k := 1.0 / maxf(absf(cos(a)) / maxf(w * 0.5, 0.1), absf(sin(a)) / maxf(d * 0.5, 0.1))
		vista._dust(nodo.global_position + Vector3(cos(a) * k, 0.1 + float(i % 3) * 0.2, sin(a) * k), float(eo.get("terminar_polvo_tam", 0.5)))


# ---------------------------------------------------------------- Daño

## La capa del daño de un nivel (1 a 3), compartida por todos los edificios.
static func capa(nivel: int) -> ShaderMaterial:
	if _capas.has(nivel):
		return _capas[nivel]
	var dc: Dictionary = sec("danio")
	var niv: Array = dc.get("niveles", [])
	var c: Dictionary = niv[clampi(nivel - 1, 0, niv.size() - 1)] if not niv.is_empty() else {}
	var cc: Dictionary = dc.get("capa", {})
	var m := ShaderMaterial.new()
	m.shader = load("res://src/game/shaders/danio_edificio.gdshader")
	for k in ["grieta", "hollin", "quemado", "brasas"]:
		m.set_shader_parameter(k, float(c.get(k, 0.0)))
	m.set_shader_parameter("color_grieta", Color(str(cc.get("color_grieta", "#16120e"))))
	m.set_shader_parameter("color_hollin", Color(str(cc.get("color_hollin", "#100d0b"))))
	m.set_shader_parameter("color_brasa", Color(str(cc.get("color_brasa", "#ff6a1a"))))
	m.set_shader_parameter("escala_grieta", float(cc.get("escala_grieta", 1.3)))
	m.set_shader_parameter("ancho_grieta", float(cc.get("ancho_grieta", 0.05)))
	m.set_shader_parameter("escala_hollin", float(cc.get("escala_hollin", 0.85)))
	m.set_shader_parameter("lejos", float(cc.get("lejos_m", 90)))
	_capas[nivel] = m
	return m


## Nivel de daño (0 a 3) de un edificio terminado con `hp` de `hp_max`.
static func nivel_de(hp: int, hp_max: int, built: bool) -> int:
	if not built or hp <= 0 or hp_max <= 0:
		return 0
	var pct := 100 * hp / hp_max
	var n := 0
	for u in sec("danio").get("umbrales_pct", [75, 50, 25]):
		if pct < int(u):
			n += 1
	return n


## Pone o saca el daño de un edificio: la capa sobre todas sus geometrías, el humo y el fuego en
## los zócalos del techo, chispas, la luz del fuego y restos al pie. Se rehace solo al cambiar
## de nivel (o de niebla: la capa de la niebla usa el mismo lugar). `pieza`: muros, torres y
## puertas por casillas (capa y restos; el humo, si los datos lo piden).
static func danio(v: Dictionary, e: SimEntity, struct: Node3D, pieza := false) -> void:
	var dc: Dictionary = sec("danio")
	if not bool(dc.get("activo", true)) or e.hp_max <= 0 or struct == null:
		return
	var nivel := nivel_de(e.hp, e.hp_max, e.built)
	var cur: Dictionary = v.get("danio", {})
	var capa_ok := int(v.get("danio_capa", -1)) == nivel and int(v.get("danio_struct", 0)) == struct.get_instance_id()
	if int(cur.get("nivel", 0)) == nivel and capa_ok and (nivel == 0 or is_instance_valid(cur.get("nodo"))):
		return
	# La capa (overlay): sobre todo lo que dibuja el cuerpo.
	if not capa_ok:
		var ov: Material = capa(nivel) if nivel > 0 and int(calidad().get("capa", 1)) > 0 else null
		WorldView._each_geo(struct, func(g: GeometryInstance3D) -> void: g.material_overlay = ov)
		v["danio_capa"] = nivel
		v["danio_struct"] = struct.get_instance_id()
	if int(cur.get("nivel", 0)) == nivel and (nivel == 0 or is_instance_valid(cur.get("nodo"))):
		return
	if cur.has("nodo") and is_instance_valid(cur["nodo"]):
		(cur["nodo"] as Node).queue_free()
	if nivel == 0:
		v.erase("danio")
		return
	var niv: Array = dc.get("niveles", [])
	var nc: Dictionary = niv[clampi(nivel - 1, 0, niv.size() - 1)]
	var caja := WorldView._aabb(struct, Transform3D.IDENTITY)
	var lado := maxf(float(e.w), float(e.h))
	var z := zocalos(caja, e.w, e.h, e.id)
	var raiz := Node3D.new()
	raiz.name = "Danio"
	var ent := {"raiz": raiz, "fuegos": [], "humos": [], "chispas": [], "luz": null}
	var pc: Dictionary = dc.get("piezas", {})
	var con_humo := not pieza or bool(pc.get("humo", false))
	var techo: Array = z["techo"]
	if con_humo:
		var nh := mini(int(nc.get("humo", 1)), techo.size())
		var clase := str(nc.get("humo_clase", "humo"))
		for i in nh:
			var h := emisor(dc.get(clase, {}), techo[i], lado)
			raiz.add_child(h)
			ent["humos"].append(h)
		var nf := mini(int(nc.get("fuego", 0)), techo.size())
		for i in nf:
			var at: Vector3 = techo[i] - Vector3(0, caja.end.y * 0.12, 0)
			var f := emisor_fuego(dc.get("fuego", {}), at, lado)
			raiz.add_child(f)
			ent["fuegos"].append(f)
		# --- proceso/124 --- con fuego, la columna de humo alta que se ve de lejos (vista_combate.json → batalla.columna)
		if nf > 0 and EfectosBatalla.activo() and not techo.is_empty():
			var co := EfectosBatalla.columna(techo[0] + Vector3(0, caja.end.y * 0.1, 0), lado)
			raiz.add_child(co)
			ent["columna"] = co
		if bool(nc.get("chispas", false)) and bool(calidad().get("chispas", true)) and not techo.is_empty():
			var ch := emisor_fuego(dc.get("chispas", {}), techo[0], lado)
			raiz.add_child(ch)
			ent["chispas"].append(ch)
		if bool(nc.get("luz", false)) and not techo.is_empty():
			var lc: Dictionary = dc.get("luz", {})
			var luz := OmniLight3D.new()
			luz.light_color = Color(str(lc.get("color", "#ff8a3c")))
			luz.light_energy = float(lc.get("energia", 1.6))
			luz.omni_range = float(lc.get("rango_m", 4.5)) * clampf(lado / 3.0, 0.8, 1.6)
			luz.shadow_enabled = false
			luz.position = techo[0] + Vector3(0, 0.3, 0)
			luz.visible = false # la prende `lod` si entra en el tope
			luz.set_meta("e0", luz.light_energy)
			raiz.add_child(luz)
			ent["luz"] = luz
	# Restos al pie: montoncitos de escombro del material del edificio.
	var nr := mini(int(nc.get("restos", 0)), 1 if pieza else 99)
	if nr > 0 and (not pieza or bool(pc.get("restos", true))):
		var fams: Array = v.get("ruina", sec("derrumbe").get("defecto", ["piedra", "madera"]))
		var pie: Array = z["pie"]
		var pr: Array = []
		for i in mini(nr, pie.size()):
			var at: Vector3 = pie[(i + e.id) % pie.size()]
			for parte: Array in partes_escombros(clampf(lado * 0.3, 0.5, 1.1), e.id * 5 + i, fams, 0.45, false, nivel >= 3):
				pr.append([parte[0], Transform3D(Basis(), at) * (parte[1] as Transform3D), parte[2]])
		if not pr.is_empty():
			var mi := MeshInstance3D.new()
			mi.mesh = Meshes.merge(pr)
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			raiz.add_child(mi)
	(v["node"] as Node3D).add_child(raiz)
	v["danio"] = {"nivel": nivel, "nodo": raiz}
	if not (ent["fuegos"] as Array).is_empty() or not (ent["humos"] as Array).is_empty():
		_activos.append(ent)
		_lod_t = 0.0 # el próximo cuadro decide quién arde


## LOD y topes (cada lod_cada_s): los efectos de daño más cerca de la cámara se ven (hasta
## max_fuegos con fuego, max_humos con humo, max_luces con luz); desde medio_m, la mitad de
## partículas; más lejos que lejos_m, nada. Así una pelea grande con muchos edificios ardiendo
## no traba el preset bajo.
static func lod(delta: float) -> void:
	_reloj += delta
	if _activos.is_empty():
		return
	var cam: Camera3D = vista.get_viewport().get_camera_3d() if vista != null and vista.is_inside_tree() else null
	# La luz parpadea cada cuadro (son pocas).
	var lc: Dictionary = sec("danio").get("luz", {})
	var parp := float(lc.get("parpadeo", 0.35))
	for a in _activos:
		var luz: Variant = a.get("luz")
		if luz != null and is_instance_valid(luz) and (luz as OmniLight3D).visible:
			var e0 := float(luz.get_meta("e0", 1.6))
			(luz as OmniLight3D).light_energy = e0 * (1.0 - parp * 0.5 + parp * 0.5 * sin(_reloj * 9.0 + float(luz.get_instance_id() % 97)) * sin(_reloj * 3.7))
	_lod_t -= delta
	if _lod_t > 0.0 or cam == null:
		return
	_lod_t = 0.25
	var q := calidad()
	var lejos := float(q.get("lejos_m", 60))
	var medio := float(q.get("medio_m", 30))
	var vivos: Array[Dictionary] = []
	for a in _activos:
		if not is_instance_valid(a["raiz"]) or not (a["raiz"] as Node3D).is_inside_tree():
			continue
		var r: Node3D = a["raiz"]
		a["d"] = r.global_position.distance_to(cam.global_position)
		vivos.append(a)
	_activos = vivos
	_activos.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["d"]) < float(y["d"]))
	var nf := 0
	var nh := 0
	var nl := 0
	# --- proceso/124 --- las columnas de humo: hasta columna_max, y más lejos que el humo bajo
	var bq := EfectosBatalla.calidad()
	var ncol := 0
	var col_max := int(bq.get("columna_max", 6))
	var col_lejos := float(bq.get("columna_lejos_m", 120))
	for a in _activos:
		var co: Variant = a.get("columna")
		if co != null and is_instance_valid(co):
			var on := float(a["d"]) <= col_lejos and ncol < col_max
			if on:
				ncol += 1
			_encender(co, on, 1.0)
	for a in _activos:
		var d := float(a["d"])
		var dentro := d <= lejos
		var ratio := 1.0 if d < medio else 0.5
		var fuego := dentro and not (a["fuegos"] as Array).is_empty() and nf < int(q.get("max_fuegos", 6))
		if fuego:
			nf += 1
		var humo := dentro and nh < int(q.get("max_humos", 10))
		if humo:
			nh += 1
		for p: Variant in a["fuegos"]:
			_encender(p, fuego, ratio)
		for p: Variant in a["chispas"]:
			_encender(p, fuego and d < medio, 1.0)
		for p: Variant in a["humos"]:
			_encender(p, humo, ratio)
		var luz: Variant = a.get("luz")
		if luz != null and is_instance_valid(luz):
			var on := fuego and nl < int(q.get("max_luces", 0))
			(luz as OmniLight3D).visible = on
			if on:
				nl += 1


static func _encender(pv: Variant, on: bool, ratio: float) -> void:
	if not is_instance_valid(pv):
		return
	var p := pv as GPUParticles3D
	if p.emitting != on:
		p.emitting = on
	if on and p.amount_ratio != ratio:
		p.amount_ratio = ratio


## Cuántos edificios tienen ahora efectos de daño a la vista (para las pruebas).
static func activos() -> Dictionary:
	var f := 0
	var h := 0
	var l := 0
	for a in _activos:
		for p: Variant in a["fuegos"]:
			if is_instance_valid(p) and (p as GPUParticles3D).emitting:
				f += 1
				break
		for p: Variant in a["humos"]:
			if is_instance_valid(p) and (p as GPUParticles3D).emitting:
				h += 1
				break
		var luz: Variant = a.get("luz")
		if luz != null and is_instance_valid(luz) and (luz as OmniLight3D).visible:
			l += 1
	var c := 0 # --- proceso/124 ---
	for a in _activos:
		var co: Variant = a.get("columna")
		if co != null and is_instance_valid(co) and (co as GPUParticles3D).emitting:
			c += 1
	return {"edificios": _activos.size(), "fuego": f, "humo": h, "luz": l, "columna": c}


# ---------------------------------------------------------------- Escombros por material

## De qué materiales son los escombros: [muro, techo]. Primero lo que dice el modelo
## (materiales_edificio.json, por clase), después el estilo de la muralla, después el pueblo.
static func familias_de(modelo: String, civ: String, estilo_muro := "") -> Array:
	var dr: Dictionary = sec("derrumbe")
	var pc: Dictionary = dr.get("por_clase", {})
	if estilo_muro != "":
		var f := str((dr.get("por_estilo_muro", {}) as Dictionary).get(estilo_muro, ""))
		if f != "":
			return [f, f]
	if modelo != "" and not Recintos.es_recinto(modelo):
		var cl := MaterialEdificio.clases_de(modelo)
		if not cl.is_empty():
			var mu := str(pc.get(str(cl.get("muro", "")), ""))
			var te := str(pc.get(str(cl.get("techo", "")), ""))
			if mu != "" or te != "":
				return [mu if mu != "" else te, te if te != "" else mu]
	var pp: Dictionary = dr.get("por_pueblo", {})
	if pp.has(civ):
		return pp[civ]
	return dr.get("defecto", ["piedra", "madera"])


## Montón de escombros de `lado` metros con las familias [muro, techo] (mezcla_techo_pct del
## techo); `k` achica las piezas (los restos al pie). `quemado`: parte de las piezas, carbonizadas.
static func escombros(lado: float, id: int, fams: Array, k := 1.0, montura := true, quemado := false) -> ArrayMesh:
	return Meshes.merge(partes_escombros(lado, id, fams, k, montura, quemado))


## Las piezas del montón (para sumarlas a otra malla): [malla, transform, color].
static func partes_escombros(lado: float, id: int, fams: Array, k := 1.0, montura := true, quemado := false) -> Array:
	var dr: Dictionary = sec("derrumbe")
	var familias: Dictionary = dr.get("familias", {})
	var p: Array = []
	var n := int(float(dr.get("piezas_por_m2", 8)) * lado * lado * k)
	n = clampi(n, 4, int(dr.get("piezas_max", 70)))
	var mezcla := float(dr.get("mezcla_techo_pct", 35)) / 100.0
	var qpct := float(dr.get("quemado_pct", 35)) / 100.0
	var qcol := Color(str(dr.get("quemado", "#2a221c")))
	var radio := lado * 0.48
	for i in n:
		var fam: Dictionary = familias.get(str(fams[1 if _u(id, i * 3) < mezcla and fams.size() > 1 else 0]), familias.get("piedra", {}))
		var cols: Array = fam.get("colores", ["#7e766a"])
		var tam: Array = fam.get("tam", [0.1, 0.22])
		var u := _u(id, i * 5 + 1)
		var w := _u(id, i * 5 + 2)
		var r := sqrt(u) * radio
		var a := w * TAU
		var s := lerpf(float(tam[0]), float(tam[1]), _u(id, i * 5 + 3)) * clampf(lado / 2.0, 0.7, 1.2) * lerpf(0.7, 1.0, k)
		var alto := (1.0 - r / maxf(radio, 0.01)) * s * 1.4 * k
		var pos := Vector3(cos(a) * r, s * 0.3 + alto, sin(a) * r)
		var col := Color(str(cols[i % cols.size()]))
		if quemado and _u(id, i * 5 + 4) < qpct:
			col = col.lerp(qcol, 0.75)
		var rot := Vector3(_u(id, i) * 50.0 - 25.0, _u(id, i + 7) * 360.0, _u(id, i + 13) * 50.0 - 25.0)
		match _forma(fam.get("formas", {"bloque": 1}), _u(id, i * 5 + 4)):
			"tabla":
				p.append([Meshes.box(s * 3.2, s * 0.3, s * 0.6), Meshes.xf(pos, rot), col])
			"viga":
				p.append([Meshes.box(s * 4.5, s * 0.55, s * 0.55), Meshes.xf(pos + Vector3(0, s * 0.2, 0), Vector3(rot.x * 1.4, rot.y, rot.z)), col])
			"laja":
				p.append([Meshes.box(s * 1.6, s * 0.35, s * 1.2), Meshes.xf(pos, rot), col])
			"terron":
				p.append([Meshes.sphere(s * 0.6, 5), Meshes.xf(pos, rot, Vector3(1.2, 0.6, 1.0)), col])
			"manojo":
				p.append([Meshes.box(s * 2.4, s * 0.18, s * 1.4), Meshes.xf(pos, Vector3(rot.x * 0.4, rot.y, rot.z * 0.4)), col])
			"teja":
				p.append([Meshes.box(s * 1.2, s * 0.12, s * 0.8), Meshes.xf(pos, rot), col])
			_:
				p.append([Meshes.box(s, s * 0.75, s * 0.9), Meshes.xf(pos, rot), col])
	if montura:
		var fam0: Dictionary = familias.get(str(fams[0]), {})
		var base := Color(str(dr.get("suelo", "#6a5a44"))).lerp(Color(str((fam0.get("colores", ["#6a5a44"]) as Array)[0])), 0.35)
		p.append([Meshes.cyl(lado * 0.3, lado * 0.46, 0.12 * clampf(lado / 2.0, 0.6, 1.4), 9), Meshes.xf(Vector3(0, 0.02, 0)), base])
	return p


static func _forma(formas: Dictionary, u: float) -> String:
	var tot := 0.0
	for k: String in formas:
		tot += float(formas[k])
	var acc := 0.0
	for k: String in formas:
		acc += float(formas[k]) / maxf(tot, 0.001)
		if u <= acc:
			return k
	return "bloque"


## Material liso de un color (los trozos que saltan), compartido.
static func mat_color(c: Color) -> StandardMaterial3D:
	var k := c.to_html()
	if not _mats_color.has(k):
		_mats_color[k] = Meshes.mat(c, 0.92)
	return _mats_color[k]

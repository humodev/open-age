class_name TintaSuelo
extends MeshInstance3D
## --- proceso/101 --- Pinceladas en el suelo: líneas, aros, bandas y rellenos en casillas que siguen
## el relieve. Quien dibuja llama a `empezar`, agrega trazos y cierra con `cerrar`: una sola malla por
## cuadro (shaders/tinta_suelo.gdshader), tapada por las figuras y los edificios como todo lo que está
## en el suelo. Reemplaza a las líneas planas en 2D que flotaban encima de todo (proceso/72 y 80).

const SHADER := preload("res://src/game/shaders/tinta_suelo.gdshader")

var _v := PackedVector3Array()
var _c := PackedColorArray()
var _uv := PackedVector2Array()
var _uv2 := PackedVector2Array()
var _malla := ArrayMesh.new()
var _mat := ShaderMaterial.new()
var _marcados := -1
## Casillas por píxel en el centro de la pantalla (para el ancho mínimo de un trazo).
var cpp := 0.03
## Multiplica el paso del muestreo del relieve (con muchas líneas a la vez, más largo).
var paso_k := 1.0
var _alto := 0.05
var _paso := 0.5
var _px_min := 1.4
var _nucleo := 0.5


func _init() -> void:
	mesh = _malla
	_mat.shader = SHADER
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED


func _config() -> void:
	var t: Dictionary = Indicadores.sec("tinta")
	_alto = float(t.get("alto", 0.05))
	_paso = float(t.get("paso", 0.5))
	_px_min = float(t.get("px_min", 1.4))
	_nucleo = float(t.get("nucleo", 0.5))
	Indicadores.pincel(_mat)
	_mat.set_shader_parameter("nucleo", _nucleo)
	_mat.set_shader_parameter("trazo", float(t.get("trazo", 0.55)))
	_mat.set_shader_parameter("rayado_alfa", Indicadores.alfa(float(t.get("rayado_alfa", 0.5))))


## Vacía la malla del cuadro anterior y mide la escala de la pantalla.
func empezar(cam: Camera3D) -> void:
	var m := 1 if Indicadores.marcados() else 0
	if m != _marcados:
		_marcados = m
		_config()
	_v.clear()
	_c.clear()
	_uv.clear()
	_uv2.clear()
	if cam != null:
		var vp := cam.get_viewport()
		var h := float(vp.get_visible_rect().size.y) if vp != null else 1080.0
		var o := cam.global_position
		var dir := -cam.global_transform.basis.z
		var d := absf(o.y / minf(-0.05, dir.y)) # distancia al suelo en el centro de la pantalla
		cpp = 2.0 * d * tan(deg_to_rad(cam.fov) * 0.5) / maxf(1.0, h)


## Arma la malla con lo agregado desde `empezar`.
func cerrar() -> void:
	_malla.clear_surfaces()
	visible = not _v.is_empty()
	if _v.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_COLOR] = _c
	arr[Mesh.ARRAY_TEX_UV] = _uv
	arr[Mesh.ARRAY_TEX_UV2] = _uv2
	_malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)


func vacia() -> bool:
	return _v.is_empty()


func _p(x: float, z: float) -> Vector3:
	return Vector3(x, WorldView.height_at(x, z) + _alto, z)


func _vert(p: Vector3, c: Color, uv: Vector2, uv2: Vector2) -> void:
	_v.append(p)
	_c.append(c)
	_uv.append(uv)
	_uv2.append(uv2)


## Ancho de la tinta de un trazo en casillas: el de los datos (con «marcados») y nunca menos que
## `px_min` píxeles en pantalla.
func ancho(w: float) -> float:
	return maxf(Indicadores.ancho(w), _px_min * cpp)


## Puntos cada `paso` casillas a lo largo de `pts` (para que el trazo siga el relieve) y su distancia.
func _densa(pts: PackedVector2Array, cerrada: bool, q: PackedVector2Array, us: PackedFloat32Array) -> void:
	var src := pts
	if cerrada and pts.size() > 2:
		src = pts.duplicate()
		src.append(pts[0])
	q.append(src[0])
	us.append(0.0)
	for i in range(1, src.size()):
		var a: Vector2 = src[i - 1]
		var b: Vector2 = src[i]
		var l := a.distance_to(b)
		if l < 0.0001:
			continue
		var n := maxi(1, int(ceil(l / (_paso * paso_k))))
		var u0: float = us[us.size() - 1]
		for k in range(1, n + 1):
			q.append(a.lerp(b, float(k) / n))
			us.append(u0 + l * float(k) / n)


## Línea (abierta o cerrada) en casillas. `w`: ancho de la tinta en casillas; `punteado`: largo del
## período en casillas (0, llena); `corre`: casillas por segundo que avanza el punteado hacia el final;
## `a0`: alfa relativa al empezar (se aclara hacia el final; -1, pareja).
func linea(pts: PackedVector2Array, w: float, c: Color, punteado := 0.0, corre := 0.0, cerrada := false, a0 := -1.0) -> void:
	if pts.size() < 2 or c.a <= 0.003:
		return
	var q := PackedVector2Array()
	var us := PackedFloat32Array()
	_densa(pts, cerrada, q, us)
	var n := q.size()
	if n < 2:
		return
	var hw := ancho(w) / _nucleo * 0.5
	var total: float = maxf(0.001, us[n - 1])
	var uv2 := Vector2(punteado, corre)
	var pl := Vector3.ZERO
	var pr := Vector3.ZERO
	var ca := c
	for i in n:
		var t: Vector2
		if i == 0:
			t = (q[1] - q[0]) if not cerrada else (q[1] - q[n - 2])
		elif i == n - 1:
			t = (q[n - 1] - q[n - 2]) if not cerrada else (q[1] - q[n - 2])
		else:
			t = q[i + 1] - q[i - 1]
		t = t.normalized()
		var nr := Vector2(-t.y, t.x) * hw
		var l := _p(q[i].x + nr.x, q[i].y + nr.y)
		var r := _p(q[i].x - nr.x, q[i].y - nr.y)
		var cb := c
		if a0 >= 0.0:
			cb.a = c.a * lerpf(a0, 1.0, us[i] / total)
		if i > 0:
			var u0: float = us[i - 1]
			var u1: float = us[i]
			_vert(pl, ca, Vector2(u0, 1.0), uv2)
			_vert(pr, ca, Vector2(u0, 0.0), uv2)
			_vert(l, cb, Vector2(u1, 1.0), uv2)
			_vert(pr, ca, Vector2(u0, 0.0), uv2)
			_vert(r, cb, Vector2(u1, 0.0), uv2)
			_vert(l, cb, Vector2(u1, 1.0), uv2)
		pl = l
		pr = r
		ca = cb


## Aro de radio `r` casillas alrededor de (cx, cz).
func aro(cx: float, cz: float, r: float, w: float, c: Color, punteado := 0.0, corre := 0.0) -> void:
	linea(circulo(cx, cz, r), w, c, punteado, corre, true)


static func circulo(cx: float, cz: float, r: float) -> PackedVector2Array:
	var n := clampi(int(r * 10.0), 14, 72)
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / n
		pts.append(Vector2(cx + cos(a) * r, cz + sin(a) * r))
	return pts


## Cruz (el destino del ataque en movimiento), de `tam` casillas de lado.
func cruz(cx: float, cz: float, tam: float, w: float, c: Color) -> void:
	var h := tam * 0.5
	linea(PackedVector2Array([Vector2(cx - h, cz - h), Vector2(cx + h, cz + h)]), w, c)
	linea(PackedVector2Array([Vector2(cx - h, cz + h), Vector2(cx + h, cz - h)]), w, c)


## Punta de flecha en `b` que viene desde `a` (dos trazos cortos), de `tam` casillas.
func flecha(a: Vector2, b: Vector2, tam: float, w: float, c: Color) -> void:
	var d := b - a
	if d.length() < 0.001:
		return
	var u := d.normalized() * tam
	var s := Vector2(-u.y, u.x) * 0.7
	linea(PackedVector2Array([b - u + s, b, b - u - s]), w, c)


## Rectángulo relleno en casillas, partido en casillas para seguir el relieve; `rayado`: período del
## rayado diagonal en casillas (0, sin rayado).
func relleno(x0: float, z0: float, x1: float, z1: float, c: Color, rayado := 0.0) -> void:
	if c.a <= 0.003 or x1 <= x0 or z1 <= z0:
		return
	var nx := maxi(1, int(ceil(x1 - x0)))
	var nz := maxi(1, int(ceil(z1 - z0)))
	var uv2 := Vector2(-1.0, rayado)
	var uv := Vector2(0.0, 0.5)
	for i in nx:
		var xa := lerpf(x0, x1, float(i) / nx)
		var xb := lerpf(x0, x1, float(i + 1) / nx)
		for j in nz:
			var za := lerpf(z0, z1, float(j) / nz)
			var zb := lerpf(z0, z1, float(j + 1) / nz)
			var p00 := _p(xa, za)
			var p10 := _p(xb, za)
			var p01 := _p(xa, zb)
			var p11 := _p(xb, zb)
			_vert(p00, c, uv, uv2)
			_vert(p10, c, uv, uv2)
			_vert(p11, c, uv, uv2)
			_vert(p00, c, uv, uv2)
			_vert(p11, c, uv, uv2)
			_vert(p01, c, uv, uv2)


## Banda que entra `w` casillas desde el borde de `poly` (convexo, cerrado) y se apaga hacia adentro:
## el borde de un alcance como una aguada.
func banda(poly: PackedVector2Array, w: float, c: Color) -> void:
	if poly.size() < 3 or c.a <= 0.003 or w <= 0.0:
		return
	var cen := Vector2.ZERO
	for p in poly:
		cen += p
	cen /= poly.size()
	var q := PackedVector2Array()
	var us := PackedFloat32Array()
	_densa(poly, true, q, us)
	var uv2 := Vector2(-2.0, 0.0)
	for i in range(1, q.size()):
		var a: Vector2 = q[i - 1]
		var b: Vector2 = q[i]
		var ai := a + (cen - a).limit_length(w)
		var bi := b + (cen - b).limit_length(w)
		var pa := _p(a.x, a.y)
		var pb := _p(b.x, b.y)
		var pai := _p(ai.x, ai.y)
		var pbi := _p(bi.x, bi.y)
		_vert(pa, c, Vector2(us[i - 1], 0.0), uv2)
		_vert(pb, c, Vector2(us[i], 0.0), uv2)
		_vert(pbi, c, Vector2(us[i], 1.0), uv2)
		_vert(pa, c, Vector2(us[i - 1], 0.0), uv2)
		_vert(pbi, c, Vector2(us[i], 1.0), uv2)
		_vert(pai, c, Vector2(us[i - 1], 1.0), uv2)


## Alcance o zona: el borde fino y una banda suave hacia adentro (`banda_w` casillas, `banda_a` alfa).
func area(poly: PackedVector2Array, w: float, c: Color, banda_w: float, banda_a: float) -> void:
	banda(poly, banda_w, Color(c, c.a * banda_a))
	linea(poly, w, c, 0.0, 0.0, true)

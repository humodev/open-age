class_name OndasAgua
extends Node
## Pasa al sombreador del agua las unidades que están en el agua (vados), para
## dibujar ondas a su alrededor (etapa 16). Revisa la lista cinco veces por
## segundo y mueve las ondas cada cuadro con la posición dibujada.

const MAX := 24

var view: WorldView
var mat: ShaderMaterial
var _ids: Array[int] = []
var _t := 0.0
var _buf := PackedVector4Array()
var _antes := {} # --- proceso/126 --- id -> posición del cuadro anterior (las ondas crecen al caminar)
var _mov := {} # id -> cuánto se mueve (0 quieto, 1 caminando), suavizado


func _ready() -> void:
	_buf.resize(MAX)


func _process(delta: float) -> void:
	delta = SimHilo.lista(self, delta) # --- proceso/98 --- (-1: el hilo sigue corriendo, este cuadro se saltea)
	if delta < 0.0:
		return
	if view == null or view.sim == null:
		return
	_t -= delta
	if _t <= 0.0:
		_t = 0.2
		_ids.clear()
		var map := view.sim.map
		for v: Dictionary in view._unidades: # --- proceso 79 --- solo las unidades (antes, todas las visuales)
			var node: Node3D = v["node"]
			if not node.visible or v.has("fuera") or not v.has("e"):
				continue
			var p := node.position
			if map.is_water(int(p.x), int(p.z)):
				_ids.append((v["e"] as SimEntity).id)
				if _ids.size() >= MAX:
					break
	var n := 0
	for id in _ids:
		var v: Dictionary = view.visuals.get(id, {})
		if v.is_empty():
			continue
		var node: Node3D = v["node"]
		if not node.visible:
			continue
		# --- proceso/126 --- w: cuánto camina (más anillos y más espuma al cruzar que quieto)
		var prev: Vector3 = _antes.get(id, node.position)
		var vel := Vector2(node.position.x - prev.x, node.position.z - prev.z).length() / maxf(delta, 0.001)
		var m := lerpf(float(_mov.get(id, 0.0)), clampf(vel / 1.2, 0.0, 1.0), clampf(delta * 6.0, 0.0, 1.0))
		_mov[id] = m
		_antes[id] = node.position
		_buf[n] = Vector4(node.position.x, node.position.z, float(id % 7), m)
		n += 1
	if _antes.size() > MAX * 4: # los que salieron del agua
		for id: int in _antes.keys():
			if not _ids.has(id):
				_antes.erase(id)
				_mov.erase(id)
	mat.set_shader_parameter("units", _buf)
	mat.set_shader_parameter("unit_count", n)

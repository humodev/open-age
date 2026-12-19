class_name KitTropa
extends RefCounted
## --- proceso/131 --- Las piezas de papel de las tropas, hechas en Blender
## (tools/tropas/piezas_tropa.py → assets/generados/tropas/piezas_tropa.glb): escudo grande y escudo
## alto para el choque, pica para el lancero, arco largo para la distancia, macana grande, cresta y
## penacho. Cada objeto del GLB es una pieza de un color; TropaAnimada las cuelga de los huesos como
## las piezas de siempre (AldeanoAnimado._skinned acepta mallas del GLB). Solo imagen.

const RUTA := "res://assets/generados/tropas/piezas_tropa.glb"

static var _mallas := {}
static var _cargado := false


## La malla de una pieza por su nombre en el GLB (o null si no está).
static func malla(nombre: String) -> Mesh:
	if not _cargado:
		_cargado = true
		var ps: PackedScene = load(RUTA) if ResourceLoader.exists(RUTA) else null
		if ps != null:
			var n := ps.instantiate()
			_juntar(n)
			n.free()
	return _mallas.get(nombre)


static func _juntar(n: Node) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		_mallas[str(n.name)] = (n as MeshInstance3D).mesh
	for c in n.get_children():
		_juntar(c)


## ¿Está el kit (y prendido en data/arte_animaciones.json → legibilidad.kit)?
static func activo() -> bool:
	var k: Dictionary = AldeanoAnimado.leg().get("kit", {})
	return bool(k.get("activo", false)) and malla("escudo_grande_cara") != null

extends SceneTree
## --- proceso/116 --- Lista lo que hay alrededor de la base de la demo (tipo, casilla, modelo):
## sirve para identificar los bultos de las capturas. Solo mira.
##   godot --headless --path . -s tools/sin_maquetas_diag.gd -- --civ=guaranies --demo=base

var main: Node


func _initialize() -> void:
	Opciones.solo_lectura = true
	main = load("res://src/game/main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _run() -> void:
	for i in 20:
		await process_frame
	var sim: Sim = main.sim
	var b: Vector2i = sim.bases[0]
	print("base ", b)
	for e: SimEntity in sim.entities:
		if not e.alive or e.is_unit():
			continue
		if absi(e.tx - b.x) > 22 or absi(e.ty - b.y) > 22:
			continue
		var mod := ""
		if e.owner >= 0:
			mod = str(sim.dp(e.owner).civ.get("estilo", {}).get("modelos", {}).get(e.type, ""))
		print("%s dueño=%d casilla=(%d,%d) d=(%d,%d) %dx%d modelo=%s" % [e.type, e.owner, e.tx, e.ty, e.tx - b.x, e.ty - b.y, e.w, e.h, mod])
	quit()

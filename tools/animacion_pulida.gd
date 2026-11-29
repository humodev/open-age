extends SceneTree
## Tiras de cuadros y medidas de la animación pulida (proceso/71-animacion-pulida). Solo imagen.
##
##   godot --path . -s tools/animacion_pulida.gd -- --modo=clips [--civ=tawantinsuyu] [--sexo=m]
##         [--acciones=talar,picar,...] [--n=6] [--dir=screenshots/pulida]
##       Vitrina sin partida: por cada acción, n figuras en fila, cada una en otro momento del
##       ciclo, con su herramienta y, si la acción es «*_carga», la carga del recurso. Una
##       captura por acción (clip_<acción>.png).
##   godot --path . -s tools/animacion_pulida.gd -- --modo=ataque --civ=guaranies --terreno=llano --nofog --mute
##       Partida: arqueros y honderos tiran a un blanco; mide en cada tiro cuánto le falta a la
##       animación para el momento de soltar cuando la simulación pega (error de sincronía) y
##       captura cuadros alrededor de un tiro.
##   godot --path . -s tools/animacion_pulida.gd -- --modo=edificio --civ=tawantinsuyu --terreno=llano --nofog --mute [--tipo=casa]
##       Partida: un edificio en obra al 5, 40, 75 y 100 %, con daño (humo, fuego) y derrumbe.
##   godot --path . -s tools/animacion_pulida.gd -- --modo=muerte --civ=etiopia --terreno=llano --nofog --mute
##       Partida: aldeanos, soldados y un jinete que mueren; cuadros a lo largo de la caída y
##       del desvanecido.

var args := {}
var dir := "screenshots/pulida"
var main: Node


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	dir = args.get("dir", dir)
	DirAccess.make_dir_recursive_absolute(dir)
	match args.get("modo", "clips"):
		"clips":
			_clips.call_deferred()
		_:
			main = load("res://src/game/main.tscn").instantiate()
			root.add_child(main)
			_partida.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _shot(name: String) -> void:
	await _frames(2)
	var img := root.get_texture().get_image()
	img.save_png("%s/%s.png" % [dir, name])
	print("captura: %s/%s.png" % [dir, name])


func _escena() -> Node3D:
	var w := Node3D.new()
	root.add_child(w)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 150, 0)
	sun.shadow_enabled = true
	w.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.62, 0.7, 0.76)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.72, 0.75)
	env.environment.ambient_light_energy = 0.8
	w.add_child(env)
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	floor.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.45, 0.52, 0.32)
	floor.material_override = fm
	w.add_child(floor)
	var cam := Camera3D.new()
	w.add_child(cam)
	cam.fov = 22
	w.set_meta("cam", cam)
	return w


# ---------------------------------------------------------------- Vitrina de clips

func _clips() -> void:
	var w := _escena()
	var cam: Camera3D = w.get_meta("cam")
	var civ_k := str(args.get("civ", "tawantinsuyu"))
	var civ: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/civs/%s.json" % civ_k))
	var st: Dictionary = civ.get("estilo", {})
	var sx := str(args.get("sexo", "m"))
	var n := int(args.get("n", "6"))
	var acts: Array = str(args.get("acciones", "talar,picar,construir,cosechar,juntar,carnear,pescar,caminar_madera,caminar_piedra,caminar_alimento,caminar_riqueza,quieto,quieto_2,quieto_3")).split(",")
	var team := Color("2f6fd6")
	var cfg_acts: Dictionary = AldeanoAnimado.cfg().get("acciones", {})
	var crudas: Array = str(args.get("anims", "")).split(",", false)
	if not crudas.is_empty():
		acts = crudas
	for act: String in acts:
		var figs: Array = []
		for i in n:
			var av := AldeanoAnimado.crear(st, team, 1.0)
			AldeanoAnimado.vestir(av, civ_k, sx, 1)
			var a := act
			var res := ""
			if act.begins_with("caminar_"):
				res = act.trim_prefix("caminar_")
				a = "caminar"
			var tool: String = str(cfg_acts.get(a, {}).get("herramienta", "")) if crudas.is_empty() else str(args.get("herramienta", ""))
			var forma := ("res:" + res) if res != "" else ""
			var col: Color = Palette.RES.get(res, Color.WHITE) if res != "" else Color(0, 0, 0, 0)
			if av.modelo.is_empty():
				av.mi.mesh = AldeanoAnimado.malla(st, team, tool, col, forma, av.per)
			else:
				av.extra.mesh = AldeanoAnimado.malla_modelo(av.modelo, st, tool, col, av.per, forma)
			AldeanoAnimado._propio(av)
			var name := AldeanoAnimado.anim_de(a, res) if crudas.is_empty() else act
			if a.begins_with("quieto_") and crudas.is_empty():
				name = AldeanoAnimado.anim_de("quieto", "", int(a.trim_prefix("quieto_")) - 1)
			av.ap.play(name)
			var len := av.ap.current_animation_length
			av.ap.advance(len * float(i) / float(n) + 0.001)
			av.node.position = Vector3((i - (n - 1) / 2.0) * 0.62, 0, 0)
			av.node.rotation.y = float(args.get("giro", "-1.0"))
			w.add_child(av.node)
			figs.append(av)
		cam.position = Vector3(0, 1.05, 6.2)
		cam.look_at(Vector3(0, 0.48, 0))
		await _shot("clip_%s" % act)
		for av: AldeanoAnimado.Estado in figs:
			av.node.queue_free()
		await _frames(1)
	quit(0)


# ---------------------------------------------------------------- En partida

func _partida() -> void:
	await _frames(5)
	main.cam.edge_pan = false
	var sim: Sim = main.sim
	sim.ais = []
	for p in sim.players.size():
		for k in sim.players[p]["res"]:
			sim.players[p]["res"][k] = 5000
	if main.has_node("UI"):
		(main.get_node("UI") as CanvasLayer).visible = false
	match args.get("modo"):
		"ataque":
			await _ataque(sim)
		"edificio":
			await _edificio(sim)
		"muerte":
			await _muerte(sim)
	quit(0)


func _game_secs(sim: Sim, s: float) -> void:
	var until: int = sim.tick + int(s * 1000.0 / sim.tick_ms)
	while sim.tick < until:
		await process_frame


func _mirar(p: Vector3, zoom: float) -> void:
	main.cam.look_at_point(p)
	main.cam.zoom = zoom
	main.cam.set("_zoom_target", zoom)


## Un lugar abierto: cerca de la base del jugador (--junto_base=dx,dy) o un campo del mapa.
func _campo(sim: Sim, w: int, h: int) -> Vector2i:
	if args.has("junto_base"):
		var d: PackedStringArray = str(args["junto_base"]).split(",")
		var b: Vector2i = sim.bases[0]
		return sim.map.nearest_free(b.x + int(d[0]), b.y + int(d[1]), 6, 0)
	return _campo_mapa(sim, w, h)


func _campo_mapa(sim: Sim, w: int, h: int) -> Vector2i:
	var c := sim.map.n / 2
	for r in range(int(args.get("radio_campo", "12")), sim.map.n / 2 - 14, 2):
		for d in [Vector2i(0, 0), Vector2i(r, 0), Vector2i(-r, 0), Vector2i(0, r), Vector2i(0, -r), Vector2i(r, r), Vector2i(-r, -r)]:
			var x0: int = c + d.x
			var y0: int = c + d.y
			var ok := true
			var malas := 0
			for ty in range(y0 - h, y0 + h + 1):
				for tx in range(x0 - w, x0 + w + 1):
					if tx < 0 or ty < 0 or tx >= sim.map.n or ty >= sim.map.n or sim.map.is_water(tx, ty):
						ok = false
						break
					if sim.map.occupied[ty * sim.map.n + tx] != -1:
						malas += 1
				if not ok:
					break
			if ok and malas <= 4:
				return Vector2i(x0, y0)
	return Vector2i(c, c)


## Tiradores contra un blanco de vida infinita: error de sincronía en cada tiro (lo que le
## falta o le sobra a la animación para llegar al momento de soltar cuando la simulación pega).
func _ataque(sim: Sim) -> void:
	var c := _campo(sim, 8, 5)
	var tipos: Array = str(args.get("tipos", "hondero,guerrero,lancero")).split(",")
	var ids: Array[int] = []
	for i in tipos.size():
		for j in 2:
			var t := sim.map.nearest_free(c.x - 3, c.y - 2 + i * 2 + j, 4, 0)
			var u := sim.spawn_unit(tipos[i], 0, t.x * 1000 + 500, t.y * 1000 + 500)
			ids.append(u.id)
	var blancos: Array[int] = []
	for i in 3:
		var t := sim.map.nearest_free(c.x + 2, c.y - 2 + i * 2, 4, 1)
		var b := sim.spawn_unit("guerrero", 1, t.x * 1000 + 500, t.y * 1000 + 500)
		b.hp_max = 1000000
		b.hp = 1000000
		b.speed = 0
		blancos.append(b.id)
	for k in ids.size():
		sim.push_command({"t": "target", "player": 0, "ids": [ids[k]], "target": blancos[k % blancos.size()]})
	AldeanoAnimado.medir_sincronia = true
	await _frames(3)
	if args.get("sincronia", "1") == "0": # como antes: el golpe lleva la animación al impacto
		AldeanoAnimado._sincro["activo"] = false
	_mirar(Vector3(c.x - 0.5, 0, c.y + 0.5), float(args.get("zoom", "7")))
	await _game_secs(sim, 6.0)
	AldeanoAnimado.sincronia_err.clear()
	await _game_secs(sim, float(args.get("medir_s", "20")))
	var por: Dictionary = {}
	for r: Array in AldeanoAnimado.sincronia_err:
		var k: String = r[0]
		if not por.has(k):
			por[k] = []
		por[k].append(absf(float(r[1])) * 1000.0)
	for k: String in por:
		var l: Array = por[k]
		l.sort()
		print("SINCRONIA %s: tiros=%d mediana=%.0f ms p90=%.0f ms max=%.0f ms" % [k, l.size(), l[l.size() / 2], l[int(l.size() * 0.9)], l[-1]])
	# Cuadros alrededor de un tiro del primer tirador: a 400, 300, 200 y 100 ms del golpe, en el
	# cuadro del golpe (sale el tiro) y 100 y 200 ms después.
	var h: SimEntity = sim.by_id[ids[0]]
	var tg: SimEntity = sim.by_id.get(h.target)
	var p0 := (main.view.visuals[h.id]["node"] as Node3D).position
	var p1 := p0 if tg == null else (main.view.visuals[tg.id]["node"] as Node3D).position
	_mirar(p0.lerp(p1, 0.35), float(args.get("zoom_tiro", "6")))
	await _frames(10)
	var cad := int(h.def.get("cadencia_ms", 1000))
	while h.cooldown < 500:
		await process_frame
	for falta in [400, 300, 200, 100]:
		while h.cooldown > falta:
			await process_frame
		await _shot("tiro_a_%03d" % falta)
	while h.cooldown <= 100:
		await process_frame
	await _shot("tiro_golpe")
	for pasado in [100, 200]:
		while h.cooldown > cad - pasado:
			await process_frame
		await _shot("tiro_d_%03d" % pasado)
	print("cadencia %d ms" % cad)


## Un edificio en las tres etapas de la obra, terminado, con humo, con fuego y derrumbado.
func _edificio(sim: Sim) -> void:
	var c := _campo(sim, 8, 8)
	var tipo := str(args.get("tipo", "casa"))
	var e := sim.spawn_building(tipo, 0, c.x + int(args.get("dx", "3")), c.y + int(args.get("dy", "3")), false)
	var centro := Vector3(e.x / 1000.0, 0, e.y / 1000.0)
	_mirar(centro, float(args.get("zoom", "9")))
	for p in [5, 25, 40, 55, 75, 92]:
		e.progress = e.build_time * p / 100
		await _frames(int(args.get("esperar", "20")))
		_mirar(centro, float(args.get("zoom", "9")))
		await _shot("obra_%03d" % p)
	e.progress = e.build_time
	e.built = true
	e.hp = e.hp_max
	main.view.on_tick([{"t": "built", "id": e.id}])
	await _frames(40)
	await _shot("obra_100")
	e.hp = e.hp_max * 60 / 100
	await _frames(int(args.get("esperar_humo", "120")))
	await _shot("dano_060")
	var vv: Dictionary = main.view.visuals.get(e.id, {})
	print("DANIO ", vv.get("danio", {}), " hijos ", (vv["node"] as Node).get_children().map(func(x: Node) -> String: return x.name), " vel ", main.view.velocidad)
	e.hp = e.hp_max * 25 / 100
	await _frames(int(args.get("esperar_humo", "120")))
	await _shot("dano_025")
	sim._kill(e)
	main.view._on_died(e.id) # el evento de la simulación se borra en el tick siguiente
	for i in 8:
		await _frames(int(args.get("cada_derrumbe", "12")))
		await _shot("derrumbe_%02d" % i)
	await _game_secs(sim, 8.0)
	await _shot("escombros_8s")


## Muertes: aldeanos, soldados y un jinete (si el pueblo tiene) que caen a la vez.
func _muerte(sim: Sim) -> void:
	var c := _campo(sim, 6, 4)
	var ids: Array[int] = []
	var tipos: Array = str(args.get("tipos", "aldeano,guerrero,lancero")).split(",")
	for i in tipos.size():
		var t := sim.map.nearest_free(c.x - 3 + i * 2, c.y, 4, 0)
		ids.append(sim.spawn_unit(tipos[i], 0, t.x * 1000 + 500, t.y * 1000 + 500).id)
	await _game_secs(sim, 2.0)
	var centro := Vector3.ZERO
	for id in ids:
		centro += (main.view.visuals[id]["node"] as Node3D).position / float(ids.size())
	_mirar(centro, float(args.get("zoom", "7")))
	await _frames(5)
	for id in ids:
		sim._kill(sim.by_id[id])
		main.view._on_died(id)
	var marcas := [0.15, 0.4, 0.8, 1.5, 3.0, 5.0, 7.0, 8.5]
	var t0 := 0.0
	for m: float in marcas:
		await _game_secs(sim, m - t0)
		t0 = m
		await _shot("muerte_%04.1f" % m)

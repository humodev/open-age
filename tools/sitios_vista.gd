extends SceneTree
## --- proceso/105 --- Los cinco mapas vistos de arriba con la zona de cada sitio sagrado: donde
## puede ir el centro del edificio que tira más lejos (reglas.sitios.separacion: alcance_max y
## ancho_max) para cubrirlo. Amarillo: cubre un sitio; rojo: cubre dos o más (lo que la regla
## prohíbe). Una hoja por cantidad de jugadores, los cinco mapas en fila.
## Uso: godot --headless --path . -s tools/sitios_vista.gd -- --salida=dir [--jugadores=2,8]
##   [--bioma=andino] [--semilla=101] [--sufijo=antes]

func _init() -> void:
	var salida := "user://sitios"
	var nps: Array = [2, 8]
	var bioma := "andino"
	var semilla := 101
	var sufijo := ""
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		match kv[0]:
			"salida":
				salida = kv[1]
			"jugadores":
				nps = Array(kv[1].split(",")).map(func(x: String) -> int: return int(x))
			"bioma":
				bioma = kv[1]
			"semilla":
				semilla = int(kv[1])
			"sufijo":
				sufijo = "-" + kv[1]
	DirAccess.make_dir_recursive_absolute(salida)
	var data := SimData.load_default()
	var maps: Array = data.reglas.get("mapas_azar", [])
	var tam := 360
	for np: int in nps:
		var hoja := Image.create(maps.size() * (tam + 6), tam, false, Image.FORMAT_RGB8)
		hoja.fill(Color(0.1, 0.1, 0.1))
		for i in maps.size():
			var civs := ["tawantinsuyu", "mapuches", "etiopia", "palmares", "ayutthaya", "guaranies", "tawantinsuyu", "mapuches"].slice(0, np)
			var s := Sim.new(semilla, np, null, {"terreno": maps[i], "civs": civs, "bioma": bioma})
			var img := _vista(s)
			img.resize(tam, tam, Image.INTERPOLATE_NEAREST)
			hoja.blit_rect(img, Rect2i(0, 0, tam, tam), Vector2i(i * (tam + 6), 0))
			print("%s %dj: %d sitios" % [maps[i], np, s.sacred_sites().size()])
			s.soltar()
		hoja.save_png("%s/sitios-%dj%s.png" % [salida, np, sufijo])
	quit()


func _vista(s: Sim) -> Image:
	var n := s.map.n
	var sep: Dictionary = s.data.reglas["sitios"].get("separacion", {})
	# Centro del edificio a esta distancia (milésimas) del borde del sitio, o menos: lo cubre.
	var zone := int(sep.get("alcance_max", 11000)) + int(sep.get("ancho_max", 4)) * 500
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	for y in n:
		for x in n:
			var h := s.map.h_at(x, y)
			var c := Color(0.42, 0.55, 0.3).lerp(Color(0.75, 0.68, 0.5), h / 3.0)
			var w := s.map.water[y * n + x]
			if s.map.rock[y * n + x] != 0:
				c = Color(0.35, 0.33, 0.32)
			elif w == 1:
				c = Color(0.16, 0.33, 0.55)
			elif w == 2:
				c = Color(0.45, 0.62, 0.75)
			var k := 0
			for st in s.sacred_sites():
				var dx := maxi(0, maxi(st.tx - x, x - (st.tx + st.w - 1))) * 1000
				var dy := maxi(0, maxi(st.ty - y, y - (st.ty + st.h - 1))) * 1000
				if dx * dx + dy * dy <= zone * zone:
					k += 1
			if k == 1:
				c = c.lerp(Color(1, 0.9, 0.2), 0.35)
			elif k >= 2:
				c = c.lerp(Color(1, 0.1, 0.1), 0.6)
			img.set_pixel(x, y, c)
	for e in s.entities:
		if e.is_resource() and e.type == "arbol":
			img.set_pixel(e.tx, e.ty, Color(0.12, 0.3, 0.12))
	for e in s.entities:
		if e.is_resource() and e.type != "arbol":
			img.set_pixel(e.tx, e.ty, Color(0.95, 0.8, 0.2) if e.type == "riqueza" else (Color(0.6, 0.6, 0.6) if e.type == "roca" else Color(0.8, 0.2, 0.3)))
		elif e.is_building() and e.owner >= 0:
			for yy in e.h:
				for xx in e.w:
					img.set_pixel(e.tx + xx, e.ty + yy, Color(1, 1, 1))
	for st in s.sacred_sites():
		for yy in range(-1, st.h + 1):
			for xx in range(-1, st.w + 1):
				if s.map.in_bounds(st.tx + xx, st.ty + yy):
					img.set_pixel(st.tx + xx, st.ty + yy, Color(0.85, 0.2, 0.95))
	return img

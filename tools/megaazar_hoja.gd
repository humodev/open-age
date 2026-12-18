extends SceneTree
## --- megaazar (proceso/123) --- Hoja de contactos: N tiradas del Megaazar (las dos versiones, de
## 2 a 8 jugadores) vistas de arriba, una imagen por tirada y una línea por receta (para rotular).
## Uso: godot --headless --path . -s tools/megaazar_hoja.gd -- [--tiradas=24] [--salida=dir]
##   [--semilla0=7001] [--px=360] [--solo=megaazar,8,9740] (una tirada: terreno, jugadores, semilla)
## Colores: verde a ocre, la altura; azul, agua honda; celeste, vado; gris, peñas; verde oscuro,
## árboles; blanco, capitales; magenta, sitios; amarillo, arcilla; gris claro, piedra; rojo, comida.

func _init() -> void:
	var tiradas := 24
	var salida := "user://megaazar"
	var s0 := 7001
	var px := 360
	var solo: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=")
		match kv[0]:
			"tiradas":
				tiradas = int(kv[1])
			"salida":
				salida = kv[1]
			"semilla0":
				s0 = int(kv[1])
			"px":
				px = int(kv[1])
			"solo":
				solo = kv[1].split(",")
				tiradas = 1
	DirAccess.make_dir_recursive_absolute(salida)
	var civs := ["guaranies", "mapuches", "etiopia", "palmares", "ayutthaya", "tawantinsuyu", "adal", "tupies"]
	var lines: PackedStringArray = []
	for i in tiradas:
		var t := "megaazar" if i % 2 == 0 else "megaazar_tierra"
		var np := 2 + (i / 2) % 7
		var sd := s0 + i * 31
		if not solo.is_empty():
			t = solo[0]
			np = int(solo[1])
			sd = int(solo[2])
		var t0 := Time.get_ticks_msec()
		var s := Sim.new(sd, np, null, {"terreno": t, "civs": civs.slice(0, np)})
		var ms := Time.get_ticks_msec() - t0
		var img := _vista(s)
		img.resize(px, px, Image.INTERPOLATE_NEAREST)
		var f := "%s/%02d-%s-%dj-%d.png" % [salida, i, t, np, sd]
		img.save_png(f)
		var ln := "%02d\t%s\t%d\t%d\t%s\t%d\t%d\t%s" % [i, t, np, sd, s.mega.get("texto", ""), int(s.mega.get("intentos", 0)), ms, JSON.stringify(s.mega.get("elegidas", {}))]
		lines.append(ln)
		print(ln)
		s.soltar()
	var fa := FileAccess.open(salida + "/recetas.tsv", FileAccess.WRITE)
	fa.store_string("\n".join(lines) + "\n")
	fa.close()
	quit()


func _vista(s: Sim) -> Image:
	var n := s.map.n
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	for y in n:
		for x in n:
			var h := s.map.h_at(x, y)
			var c := Color(0.42, 0.55, 0.3).lerp(Color(0.78, 0.68, 0.48), h / 3.0)
			var w := s.map.water[y * n + x]
			if s.map.rock[y * n + x] != 0:
				c = Color(0.33, 0.31, 0.3)
			elif w == 1:
				c = Color(0.14, 0.3, 0.55)
			elif w == 2:
				c = Color(0.48, 0.66, 0.8)
			img.set_pixel(x, y, c)
	for e in s.entities:
		if not e.alive:
			continue
		var c := Color(0, 0, 0, 0)
		if e.type == "arbol":
			c = Color(0.1, 0.27, 0.1)
		elif e.is_resource():
			c = Color(0.95, 0.8, 0.2) if e.type == "riqueza" else (Color(0.75, 0.75, 0.75) if e.type == "roca" else Color(0.85, 0.2, 0.25))
		elif e.is_building() and e.capital:
			c = Color(1, 1, 1)
		elif e.is_building() and e.owner < 0:
			c = Color(0.95, 0.2, 0.9) if e.type.begins_with("sitio") else Color(0.6, 0.3, 0.1)
		else:
			continue
		for yy in range(e.ty, e.ty + e.h):
			for xx in range(e.tx, e.tx + e.w):
				if s.map.in_bounds(xx, yy):
					img.set_pixel(xx, yy, c)
	return img

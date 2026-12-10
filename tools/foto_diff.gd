extends SceneTree
## --- proceso/89 --- Qué variable hace que dos fotos del mismo estado no den los mismos bytes
## (la prueba «foto igual» de tests/guardado.gd): arma la partida de 4 contra 4 de esa prueba,
## la sigue con y sin pasar por una foto y compara las dos fotos objeto por objeto.
##   godot --headless --path . -s tools/foto_diff.gd


func _init() -> void:
	var opts8 := {"civs": ["mapuches", "etiopia", "palmares", "ayutthaya", "guaranies", "tawantinsuyu", "adal", "tupies"], "terreno": "llano", "equipos": [0, 1, 0, 1, 0, 1, 0, 1]}
	var ia8 := {}
	for p in range(1, 8):
		ia8[str(p)] = {"dificultad": "dificil", "estilo": "normal"}
	var meta := {"semilla": 9, "opciones": opts8, "ias": [1, 2, 3, 4, 5, 6, 7], "ia_cfg": ia8, "comandos": []}
	var a := Guardado.armar(meta)
	_ordenes(a, 2400)
	var bytes := SimEstado.tomar(a)
	var b := Guardado.armar(meta)
	SimEstado.cargar(b, bytes)
	for s in [a, b]:
		_ordenes_desde(s, 3000)
	var fa := SimEstado.foto(a)
	var fb := SimEstado.foto(b)
	print("hash ", a.state_hash(), " ", b.state_hash())
	var ga: Array = fa["guiones"]
	var oa: Array = fa["objs"]
	var ob: Array = fb["objs"]
	print("objetos ", oa.size(), " ", ob.size())
	for k in fa:
		print("clave %s igual %s" % [k, var_to_bytes(fa[k]) == var_to_bytes(fb[k])])
	print("tomar igual ", SimEstado.tomar(a) == SimEstado.tomar(b))
	var n := 0
	for i in mini(oa.size(), ob.size()):
		if var_to_bytes(oa[i]) != var_to_bytes(ob[i]):
			var g: Array = ga[int(oa[i][0])]
			var va: Array = oa[i][1]
			var vb: Array = ob[i][1]
			for j in mini(va.size(), vb.size()):
				if var_to_bytes(va[j]) != var_to_bytes(vb[j]):
					print("objeto %d (%s) · %s: %s | %s" % [i, g[0], g[1][j], str(va[j]).left(200), str(vb[j]).left(200)])
					if va[j] is Dictionary:
						var da: Dictionary = va[j]
						var db: Dictionary = vb[j]
						print("  claves %d / %d · mismas claves en orden %s" % [da.size(), db.size(), da.keys() == db.keys()])
						for k in da:
							if not db.has(k):
								print("  solo en a: ", k)
							elif var_to_bytes(da[k]) != var_to_bytes(db[k]):
								print("  distinto ", k, ": ", str(da[k]).left(150), " | ", str(db[k]).left(150))
						for k in db:
							if not da.has(k):
								print("  solo en b: ", k)
					n += 1
			if n > 12:
				break
	quit()


## Las mismas órdenes del jugador 0 que tests/guardado.gd.
func _ordenes(s: Sim, hasta: int) -> void:
	var vill := []
	for e in s.actives:
		if e.owner == 0 and e.fn == "civil":
			vill.append(e.id)
	var b0 := s.bases[0]
	while s.tick < hasta:
		var i := s.tick
		if i == 5 and vill.size() >= 4:
			var bush := s.find_resource(0, "alimento", b0.x * 1000, b0.y * 1000, 30000)
			if bush != null:
				s.push_command({"t": "target", "player": 0, "ids": vill.slice(0, 4), "target": bush.id})
		if i == 30 and vill.size() >= 6:
			s.push_command({"t": "build", "player": 0, "ids": vill.slice(4, 6), "type": s.dp(0).civ.get("casa", "casa"), "tx": b0.x - 3, "ty": b0.y + 6})
		if i % 400 == 200:
			for e in s.actives:
				if e.owner == 0 and e.capital:
					s.push_command({"t": "train", "player": 0, "building": e.id, "type": "aldeano"})
					break
		s.step()


func _ordenes_desde(s: Sim, hasta: int) -> void:
	while s.tick < hasta:
		if s.tick % 200 == 100:
			for e in s.actives:
				if e.owner == 0 and e.capital:
					s.push_command({"t": "train", "player": 0, "building": e.id, "type": "aldeano"})
					break
		s.step()

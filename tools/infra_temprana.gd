extends SceneTree
## Economía temprana por pueblo (proceso/86, verificación de D-036): las partidas del torneo
## (mismas semillas, lados y terreno) hasta el minuto 15, y en los minutos 5, 10 y 15 de cada lado:
## aldeanos, lo juntado, alimento y madera gastados en casas, depósitos y centros (el lof, el mocambo
## y la ruka incluidos), población militar y el minuto del primer centro nuevo (la expansión).
##   godot --headless --path . -s tools/infra_temprana.gd -- [--seeds=2] [--parte=i/n]
## Una línea «FILA {...}» por lado y minuto; tools/infra_temprana_resumen.py arma las tablas.

const MARCAS := [5, 10, 15]


func _arg(name: String, def: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name):
			return a.split("=")[1]
	return def


## casa, deposito, centro u otro. La ruka mapuche es casa y depósito: va a «casa» (se cuenta una vez).
func _cat(def: Dictionary, type: String) -> String:
	if type == "casa" or (def.has("pob") and not def.has("produce") and not def.has("deposito") and int(def.get("pob", 0)) > 0 and not def.get("hito", false) and not def.get("avanza_edad", false)):
		return "casa"
	if (def.get("produce", []) as Array).has("aldeano") or type == "centro" or type == "mocambo":
		return "centro"
	if def.has("deposito") and not def.get("hito", false) and not def.get("avanza_edad", false):
		return "deposito"
	return "otro"


func _init() -> void:
	var seeds := int(_arg("seeds", "2"))
	var parte := _arg("parte", "0/1").split("/")
	var part := int(parte[0])
	var parts := int(parte[1])
	var data := SimData.load_default()
	var civs: Array = []
	for k in data.civs:
		if not data.civs[k].civ.get("solo_ia", false):
			civs.append(k)
	civs.sort()
	for i in civs.size():
		for j in range(i + 1, civs.size()):
			for sd in seeds:
				var game_i := (i * civs.size() + j) * seeds + sd
				if game_i % parts != part:
					continue
				var pair: Array = [civs[i], civs[j]] if sd % 2 == 0 else [civs[j], civs[i]]
				var sv := 1000 + i * 37 + j * 11 + sd
				_play(pair, sv)
	quit()


func _play(pair: Array, sv: int) -> void:
	var s := Sim.new(sv, 2, null, {"civs": pair})
	s.ais = [SimAI.new(s, 0), SimAI.new(s, 1)]
	var spent := [{}, {}]
	var expand := [-1, -1]
	var mi := 0
	while s.tick < 15 * 600 and not s.game_over:
		s.step()
		for ev in s.events:
			if ev["t"] != "placed":
				continue
			var b: SimEntity = s.by_id.get(ev["id"])
			if b == null:
				continue
			var pid: int = ev["player"]
			var cost := s.dp(pid).cost_of(b.type, s.players[pid]["age"])
			var up := int(b.def.get("costo_sube_pct", 0)) * (s.count_own(pid, b.type) - 1)
			var cat := _cat(b.def, b.type)
			for k in ["alimento", "madera"]:
				var v := int(cost.get(k, 0)) * (100 + up) / 100
				spent[pid][cat + ":" + k] = int(spent[pid].get(cat + ":" + k, 0)) + v
			if cat == "centro" and expand[pid] < 0:
				expand[pid] = s.tick / 10
		if mi < MARCAS.size() and s.tick == int(MARCAS[mi]) * 600:
			for pid in 2:
				var vill := 0
				var mil := 0
				for e in s.owned(pid):
					if e.alive and e.is_unit():
						if e.fn == "civil":
							vill += 1
						elif e.is_military():
							mil += int(e.def.get("pob", 1))
				var row := {"civ": pair[pid], "rival": pair[1 - pid], "semilla": sv, "min": MARCAS[mi], "aldeanos": vill, "militar": mil,
					"juntado": int(s.players[pid]["stats"]["recolectado"]), "edad": int(s.players[pid]["age"]), "expansion_s": expand[pid], "gasto": spent[pid].duplicate()}
				print("FILA " + JSON.stringify(row))
			mi += 1

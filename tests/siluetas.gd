extends SceneTree
## --- proceso/118-siluetas --- La gramática de siluetas (docs/diseno/33 §3.2): el kit de señales de
## papel está entero (una malla por señal, con LOD del importador), cada papel tiene su señal, cada
## pueblo su piel, los modelos rehechos y los nuevos de la etapa 2 existen (recinto + GLB de Blender),
## lo sagrado no lleva señal ni color, y en la vista cada edificio de producción terminado lleva su
## señal (también en el preset bajo). Solo imagen: no toca la simulación.
## Uso: godot --headless --path . -s tests/siluetas.gd

const CIVS := ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
const SAGRADOS := ["qorikancha", "rewe_lonko", "karai_palabra", "iglesia", "monasterio", "wat", "sitio_sagrado", "sitio_lalibela", "mision"]
var fails := 0
var _vuelta := -1


func _check(ok: bool, msg: String) -> void:
	print(("OK    " if ok else "FALLA ") + msg)
	if not ok:
		fails += 1


func _init() -> void:
	_run.call_deferred()


func _senal_de(n: Node) -> Node3D:
	return n.find_child("senales", true, false) as Node3D


func _run() -> void:
	var cfg := Senales.cfg()
	_check(Senales.activo(), "arte_siluetas activo")
	# 1. El kit: cada señal que nombra un papel existe en el GLB y tiene LOD.
	var bases := Senales._bases()
	for papel: String in cfg["papeles"]:
		for s: Dictionary in cfg["papeles"][papel].get("senales", []):
			var m: Mesh = bases.get(str(s["senal"]))
			_check(m != null, "papel %s: la señal %s está en senales.glb" % [papel, s["senal"]])
			if m is ArrayMesh:
				_check((m as ArrayMesh).surface_get_format(0) & Mesh.ARRAY_FORMAT_VERTEX != 0, "señal %s con vértices" % s["senal"])
	# 2. Pieles: las superficies del kit tienen color (o es el equipo) en los seis pueblos; solo el mástil lleva equipo.
	for civ: String in CIVS:
		var pk := Senales.piel(civ, "")
		_check(pk == civ, "%s: tiene su piel" % civ)
		for nombre: String in bases:
			if nombre.begins_with("_"):
				continue
			var mats := Senales.materiales(nombre, pk)
			var eq := 0
			for mt: ShaderMaterial in mats:
				if bool(mt.get_shader_parameter("es_equipo")):
					eq += 1
			_check(eq == 0 or nombre == "mastil", "%s/%s: color del equipo solo en el estandarte del mástil" % [civ, nombre])
	# 3. Lo sagrado no tiene papel (ni señal).
	for t: String in SAGRADOS:
		_check(Senales.papel("tawantinsuyu", t) == "", "lo sagrado sin señal: %s" % t)
	# 4. Reemplazos y nuevos: el recinto existe y su pieza de Blender carga.
	var modelos: Array = (cfg.get("reemplazos", {}) as Dictionary).values()
	for civ: String in cfg.get("nuevos", {}):
		modelos += (cfg["nuevos"][civ] as Dictionary).values()
	for m: String in modelos:
		_check(Recintos.existe(m), "recinto %s en arte_recintos" % m)
		var rc: Dictionary = Recintos.datos()["recintos"].get(m.trim_prefix("recinto/"), {})
		for pz: Dictionary in rc.get("piezas", []):
			if not str(pz["modelo"]).begins_with("kit/"): # --- proceso/130 --- el lof con las rukas de la casa (GLB)
				var ruta := "res://assets/generados/modelos/%s.glb" % str(pz["modelo"])
				_check(ResourceLoader.exists(ruta), "%s: la pieza %s carga (%s)" % [m, pz["modelo"], ruta])
				continue
			var kit := str(pz["modelo"]).trim_prefix("kit/")
			_check(MurallaKit.malla("arq/" + kit, "modelo") != null, "%s: la pieza %s carga (assets/generados/arquitectura)" % [m, kit])
		_check(cfg.get("por_modelo", {}).has(m), "%s: ajuste propio (ya trae su patio)" % m)
	# 4b. --- proceso/127 --- El núcleo de producción común: cada edificio de producción y cada almacén
	# que el pueblo levanta tiene su modelo propio en estilo.modelos (ninguno queda en la maqueta).
	var base_d := SimData.load_default()
	for civ: String in CIVS:
		var dd0: SimData = base_d.for_civ(civ)
		var mods: Dictionary = dd0.civ.get("estilo", {}).get("modelos", {})
		for tipo: String in ["cuartel", "campo_tiro", "establo", "taller", "almacen_madera", "almacen_mina", "almacen_alimento"]:
			if (dd0.unidades["aldeano"].get("construye", []) as Array).has(tipo):
				_check(str(mods.get(tipo, "")) != "", "%s: %s con su modelo (no la maqueta)" % [civ, tipo])
	# 5. En la vista: los edificios de producción y el centro llevan su señal, en el preset alto y en el bajo.
	for bajo: bool in [false, true, false]:
		_vuelta += 1
		Senales.en_preset = true
		MurallaKit.en_preset = not bajo
		for civ: String in CIVS:
			var s := Sim.new(7, 2, null, {"civs": [civ, "mapuches"]})
			var view := WorldView.new()
			root.add_child(view)
			if not bajo and s.players.size() > 0 and _vuelta == 2:
				s.players[0]["age"] = 4 # la última vuelta, en la edad IV (la base de la demo)
			view.setup(s, 0)
			var b := s.bases[0]
			var dd := s.dp(0)
			var x := 0
			for tipo: String in ["cuartel", "campo_tiro", "establo", "corral", "kraal", "taller", "almacen_madera", "almacen_mina", "almacen_alimento", "qollqa", "mocambo"]:
				if not dd.edificios.has(tipo):
					continue
				var e := s.spawn_building(tipo, 0, b.x + 8 + x, b.y + 8, true)
				x += 5
				if e == null:
					print("(no se pudo poner %s/%s)" % [civ, tipo])
					continue
				view.on_tick([])
				view.render(1.0, 0.016)
				var nodo: Node3D = view.visuals.get(e.id, {}).get("node")
				_check(nodo != null and _senal_de(nodo) != null, "%s%s: %s lleva su señal (%s)" % [civ, " (bajo)" if bajo else "", tipo, Senales.papel(civ, tipo)])
				if nodo != null and CivMeshes.bandera_para(tipo, e.def): # --- proceso/121 --- la bandera de tela, no la de caja
					_check(nodo.find_child("bandera", true, false) != null, "%s%s: %s lleva la bandera de tela" % [civ, " (bajo)" if bajo else "", tipo])
			# El centro de arranque (o el lof) también.
			for e: SimEntity in s.entities:
				if e.owner == 0 and e.def.has("produce") and (e.type == "centro" or e.type == "lof"):
					view.on_tick([])
					var nodo: Node3D = view.visuals.get(e.id, {}).get("node")
					_check(nodo != null and _senal_de(nodo) != null, "%s%s: el %s lleva su señal (el fogón)" % [civ, " (bajo)" if bajo else "", e.type])
					# --- proceso/121 --- y los estandartes de tela en el modelo (C-163), con el emblema del jugador
					var est: Node3D = nodo.find_child("estandartes", true, false) as Node3D if nodo != null else null
					_check(est != null and est.get_child_count() >= 2, "%s%s: el %s lleva sus estandartes de tela (%d)" % [civ, " (bajo)" if bajo else "", e.type, est.get_child_count() if est != null else 0])
					if est != null and est.get_child_count() > 0:
						var mi := est.get_child(0) as MeshInstance3D
						_check(int(mi.get_instance_shader_parameter("emblema")) == Emblemas.de(0), "%s: el estandarte lleva el emblema del jugador" % civ)
			view.queue_free()
			await process_frame
			s.soltar()
	MurallaKit.en_preset = true
	# 6. Apagado: sin señal.
	cfg["activo"] = false
	_check(Senales.ajuste("tawantinsuyu", "cuartel", "") .is_empty(), "activo: false apaga las señales")
	_check(Senales.reemplazo("local/tawantinsuyu_cuartel") == "local/tawantinsuyu_cuartel", "activo: false apaga los reemplazos")
	cfg["activo"] = true
	print("RESULTADO: ", "OK" if fails == 0 else "%d FALLAS" % fails)
	quit(1 if fails > 0 else 0)

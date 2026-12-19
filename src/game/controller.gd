class_name Controller
extends Node
## Traduce la entrada del jugador en comandos de la simulación (docs/07, "Controles").

signal selection_changed

const P := 1000
const O := SimEntity.Order
const SLOT_KEYS: Array[int] = [KEY_Q, KEY_W, KEY_E, KEY_R, KEY_A, KEY_S, KEY_D, KEY_F, KEY_Z, KEY_X, KEY_C, KEY_V]
const SLOT_LABELS: Array[String] = ["Q", "W", "E", "R", "A", "S", "D", "F", "Z", "X", "C", "V"] # de fábrica: las de verdad, etiqueta()
const RES_LABEL := {"alimento": "alimento", "granja": "granjas", "madera": "madera", "piedra": "piedra", "riqueza": "riqueza", "*": "todos los recursos"}

const MundoColocacion := preload("res://src/game/ui/mundo_colocacion.gd") # --- mundo ---
const Atajos := preload("res://src/game/ui/atajos.gd") # --- órdenes ---
const FORMAS := {"form_bloque": ["bloque", "Bloque"], "form_linea": ["linea", "Línea"], "form_abierta": ["abierta", "Abierta"], "form_columna": ["columna", "Columna"]}

const DESCS := {
	"casa": "Aumenta la población máxima.",
	"granja": "Alimento infinito y lento. Un aldeano por granja.",
	"deposito": "Depósito de los cuatro recursos. Ubicalo cerca de lo que recolectás.",
	"torre": "Defensa a distancia.",
	"centro": "Nuevo centro: aldeanos, depósito, población y defensa. Cuenta como hito.",
	"refugio": "Las unidades entran al edificio propio más cercano con lugar. Cada una suma una flecha.",
	"campana": "Los aldeanos cercanos se refugian en centros, torres y lo que dé refugio; cada alojado suma una flecha a la andanada.",
	"calma": "Los aldeanos salen y vuelven a su trabajo.",
	"expulsar": "Saca a todas las unidades alojadas.",
	"empalizada": "Cerco barato de troncos. Arrastrá para trazar una línea.",
	"puerta": "Deja pasar solo a tus unidades. Se puede poner sobre una empalizada propia.",
	"muralla": "Muro de piedra: mucha vida y armadura; solo el asedio lo rompe. Caro y de obra lenta. Arrastrá para trazar; encima de la empalizada, la refuerza.",
	"puerta_piedra": "Puerta de piedra: deja pasar solo a tus unidades. Va sobre un tramo propio o sobre la puerta de madera.",
	"torre_muralla": "Torre de piedra que dispara. Se levanta solo encima de un tramo propio de muralla.",
	"ariete": "Asedio: derriba edificios. No ataca unidades; vulnerable al choque.",
	"aldeano": "Recolecta, construye y repara la economía.",
	"explorador": "Rápido y de visión amplia. Descubre el mapa; pelea mal.",
	"guerrero": "Choque: rápido, vence a la distancia; pierde contra la línea.",
	"hondero": "Distancia: frágil, vence a la línea; pierde contra el choque.",
	"lancero": "Línea: lento y resistente, vence al choque; pierde contra la distancia.",
	"detener": "Detiene la orden actual.",
	"atacar": "Avanza y pelea con todo lo que encuentre (clic izquierdo en el destino).",
	# --- órdenes --- (proceso/23, parte B)
	"mantener": "No se mueven: atacan solo lo que tengan a su alcance. Cualquier otra orden lo corta.",
	"patrullar": "Van y vuelven entre donde están y el punto que marques (clic izquierdo), atacando lo que vean.",
	"suelo": "El asedio de área tira al punto que marques (clic izquierdo) hasta otra orden: para cerrar un paso o pegarle a la tropa que va a pasar por ahí. Su tiro tarda en llegar: la tropa que se mueve a tiempo lo esquiva.", # --- esport 1a ---
	"form_bloque": "Rectángulo de dos de ancho por uno de fondo: la línea adelante, la distancia atrás y los montados en las alas.",
	"form_linea": "Dos filas, muy ancha: la distancia reparte el daño y nadie queda atrás sin disparar.",
	"form_abierta": "Como el bloque, con el doble de espacio: sufre menos el daño en área (elefantes, andanadas).",
	"form_columna": "Dos de ancho: para caminos (Qhapaq Ñan), vados y pasos angostos.",
	# --- fin órdenes ---
	# --- grilla ---
	"menu_economia": "Casas, granjas, depósitos, centro, mercado y los edificios económicos propios de tu pueblo.",
	"menu_militar": "Cuarteles y edificios militares propios; torres, cercos, puertas y caminos.",
	"volver": "Vuelve a la grilla del aldeano (también Esc o clic derecho sobre la grilla).",
	# --- fin grilla ---
}

var sim: Sim
var view: WorldView
var cam: RtsCamera
var local: int
var hud: Control # HUD (zona que bloquea clics en el mapa)
var selection: Array[int] = []
var mode := "" # "", "place", "amove"
var _pat_n := 0 # --- fluidez 5 --- puntos ya mandados en este modo de patrulla (con Mayús se suman)
var place_type := ""
var groups := {}
var enabled := true
var mouse_override := Vector2(-1, -1) # posición virtual para pruebas automáticas
var _aviso_ms := -100000 # --- proceso/126 --- última vez que se apretó «Ir al último aviso» (doble toque)

var _ghost: MeshInstance3D
var _line_drag := false
var _line_start := Vector2i.ZERO
var _line_ghosts: Array[MeshInstance3D] = []
var _ghost_mat: ShaderMaterial # --- construcción como AoE4 --- (proceso/80) el plano en gouache
# --- fluidez 2 --- muro: encadenar desde el extremo, puerta en el trazo, cifras y huecos
var _line_chain := Vector2i(-1, -1) # extremo del último trazo puesto con Mayús
var _line_skip := false # el trazo arranca en el extremo anterior: esa casilla ya tiene muro
var _line_gate := Vector2i(-1, -1) # casilla del trazo marcada como puerta (G mientras se arrastra)
var linea_info: Array = [] # renglones [texto, color] junto al cursor mientras se arrastra
var huecos: Array = [] # casillas [x, y] de los huecos del último muro (se marcan unos segundos)
var huecos_hasta := 0 # Time.get_ticks_msec() hasta el que se marcan
# --- fin fluidez 2 ---
var press_pos := Vector2.ZERO
var _pressing := false
var dragging := false
var _last_click_ms := 0
var _last_click_id := -1
var _idle_cycle := 0
var _last_group_key := -1
var _last_group_ms := 0
# --- mundo ---
var cola: RefCounted # órdenes en cola con mayúsculas (src/game/ui/mundo_cola.gd)
# --- fin mundo ---
# --- grilla ---
var submenu := "" # submenú abierto del aldeano: "", "economia" o "militar" (src/game/ui/grilla.gd)
# --- fin grilla ---
# --- cursores ---
var cursores: Node # cursores contextuales (src/game/ui/cursores.gd)
# --- fin cursores ---
# --- órdenes --- (proceso/23, parte B)
var atajos: RefCounted # src/game/ui/atajos.gd
var formacion := "bloque" # formación elegida en la grilla: va en cada orden de mover
var rpressing := false # clic derecho apretado: al soltar se ordena; arrastrar elige el rumbo
var rpress_pos := Vector2.ZERO
# --- fin órdenes ---


func setup(s: Sim, v: WorldView, c: RtsCamera, local_player: int) -> void:
	sim = s
	view = v
	cam = c
	local = local_player
	_ghost = MeshInstance3D.new()
	_ghost_mat = Construccion.material()
	_ghost.material_override = _ghost_mat
	_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ghost.visible = false
	view.add_child(_ghost)
	atajos = Atajos.new(self) # --- órdenes ---


# ---------------------------------------------------------------- Consultas

func selected_entities() -> Array[SimEntity]:
	var out: Array[SimEntity] = []
	for id in selection:
		var e: SimEntity = sim.by_id.get(id)
		if e != null and e.alive:
			out.append(e)
	return out


func _prune() -> void:
	var keep: Array[int] = []
	for id in selection:
		var e: SimEntity = sim.by_id.get(id)
		if e != null and e.alive and e.inside < 0 and (not e.is_unit() or view.fog_state(e) == 2):
			keep.append(id)
	if keep.size() != selection.size():
		_set_selection(keep, true)


func _set_selection(ids: Array[int], keep_menu: bool = false) -> void:
	# --- grilla --- (una selección nueva vuelve a la raíz de la grilla)
	if not keep_menu or ids.is_empty():
		submenu = Grilla.RAIZ
		grilla_mixta = "" # --- ronda 6 ---
	# --- fin grilla ---
	selection = ids
	view.selected.clear()
	for id in ids:
		view.selected[id] = true
	if mode == "place" and not _has_villager():
		cancel_mode()
	selection_changed.emit()
	if not keep_menu: Respuesta.al_elegir(self, ids)  # --- fluidez 3 ---


# --- ronda 6 ---
## Z X C V son hitos en la grilla del aldeano y formaciones en la militar (veterano, ronda 6: «con
## los dos elegidos, ¿cuál gana?»). Como AoE4: con aldeanos y tropas elegidos a la vez, la grilla
## es la del tipo principal de la selección —el más numeroso; si empatan, la militar— y Tab
## cambia a la otra. `commands()` decide con esto, así que la grilla, la tecla, el clic y la ficha
## leen lo mismo (Controller.cmd_at). Una selección nueva vuelve al principal.
var grilla_mixta := "" # "": el principal; "aldeanos" o "tropas": lo eligió Tab


## Hay aldeanos propios y otras unidades propias elegidos a la vez.
func seleccion_mixta() -> bool:
	var v := false
	var o := false
	for e in selected_entities():
		if e.owner == local and e.is_unit():
			if e.fn == "civil":
				v = true
			else:
				o = true
	return v and o


## La grilla que manda con la selección actual: la del aldeano o no.
func grilla_aldeano() -> bool:
	if not _has_villager():
		return false
	if not seleccion_mixta():
		return true
	if grilla_mixta != "":
		return grilla_mixta == "aldeanos"
	var nv := 0
	var no := 0
	for e in selected_entities():
		if e.owner == local and e.is_unit():
			if e.fn == "civil":
				nv += 1
			else:
				no += 1
	return nv > no


## Tab con selección mixta: pasa a la otra grilla (vuelve a la raíz del aldeano).
func cambiar_grilla_mixta() -> void:
	grilla_mixta = "tropas" if grilla_aldeano() else "aldeanos"
	submenu = Grilla.RAIZ
	if mode == "place":
		cancel_mode()
	if hud != null and hud.has_method("hide_tip"):
		hud.hide_tip()
	selection_changed.emit()
# --- fin ronda 6 ---


func _has_villager() -> bool:
	for e in selected_entities():
		if e.owner == local and e.fn == "civil":
			return true
	return false


func _own_unit_ids() -> Array:
	var ids := []
	for e in selected_entities():
		if e.owner == local and e.is_unit():
			ids.append(e.id)
	return ids


## Entidad bajo el punto de la pantalla. `para_orden` (cursor y clic derecho): una unidad de la
## propia selección cuenta como si estuviera media distancia de captura más lejos, porque nadie se
## da una orden a sí mismo; así el animal propio que el aldeano está por carnear gana aunque el
## aldeano esté pegado o le pase por delante (jugador nuevo, ronda 4: el cursor decía «mover»
## según dónde caminaba el aldeano).
func pick(screen: Vector2, para_orden: bool = false) -> int:
	var best := -1
	var best_d := 26.0 * 40.0 / cam.zoom
	# --- proceso 79 --- solo las unidades que la vista dibuja en pantalla (las mismas, en el mismo
	# orden: visibles, fuera de los edificios y a la vista del jugador), no todas las entidades.
	for v: Dictionary in view._unidades:
		var node: Node3D = v["node"]
		if not node.visible or v.has("afuera") or v.has("fuera") or not v.has("e"):
			continue
		var id: int = (v["e"] as SimEntity).id
		var wp: Vector3 = node.position + Vector3(0, 0.45, 0)
		if cam.cam.is_position_behind(wp):
			continue
		var d := cam.cam.unproject_position(wp).distance_to(screen)
		if para_orden and view.selected.has(id):
			d += 13.0 * 40.0 / cam.zoom
		if d < best_d:
			best = id
			best_d = d
	if best >= 0:
		return best
	var g := cam.ground_at(screen)
	var tt := Vector2i(int(floor(g.x)), int(floor(g.z)))
	if not _libre(): # --- proceso/98 (segunda parte) --- con el hilo corriendo, lo guardado
		return int(_cf_suelo.get(tt, PICK_DUDA))
	var r := _suelo_vivo(tt)
	if SimHilo.cruza:
		_cf_suelo[tt] = r
	return r


## Lo que hay en la casilla `tt` para `pick` (lo que se ve), o -1. Con la simulación quieta.
func _suelo_vivo(tt: Vector2i) -> int:
	var occ := sim.map.occupant(tt.x, tt.y)
	if occ >= 0 and sim.by_id.has(occ) and view.fog_state(sim.by_id[occ]) > 0:
		return occ
	return -1


# ---------------------------------------------------------------- Comandos de la grilla

## Lista de comandos de la selección actual (docs/07, grilla 4×3).
func commands() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var sel := selected_entities()
	if sel.is_empty() or sel[0].owner != local:
		return out
	var p: Dictionary = sim.players[local]
	var age: int = p["age"]
	var first := sel[0]
	# --- ronda 6 --- con selección mixta y la grilla militar, manda la primera tropa
	var de_aldeano := grilla_aldeano()
	if not de_aldeano and first.is_unit() and first.fn == "civil":
		for e in sel:
			if e.owner == local and e.is_unit() and e.fn != "civil":
				first = e
				break
	if de_aldeano:
		# --- grilla --- (raíz: submenús, detener, refugio e hitos; dentro: edificios en casillas fijas)
		var slots := villager_slots()
		if submenu == Grilla.RAIZ:
			if Teclas.construir_por_edad: # --- proceso 91 --- (C-132 b) Q W E R: edades I a IV
				for a in range(1, 5):
					out.append(_cmd_panel_edad(a, age))
			else:
				out.append({"slot": Grilla.fija("economia", 0), "id": "economia", "icon": "menu_economia", "kind": "submenu", "menu": Grilla.ECONOMIA, "name": "Construir: economía", "cost": {}, "desc": DESCS["menu_economia"], "locked": ""})
				out.append({"slot": Grilla.fija("militar", 1), "id": "militar", "icon": "menu_militar", "kind": "submenu", "menu": Grilla.MILITAR, "name": "Construir: militar y defensa", "cost": {}, "desc": DESCS["menu_militar"], "locked": ""})
			out.append({"slot": Grilla.fija("detener", 5), "id": "detener", "icon": "detener", "kind": "stop", "name": "Detener", "cost": {}, "desc": DESCS["detener"], "locked": ""})
			out.append({"slot": Grilla.fija("refugio", 7), "id": "refugio", "icon": "refugio", "kind": "garrison", "name": "Refugiarse", "cost": {}, "desc": DESCS["refugio"], "locked": ""})
			# --- fluidez 2 --- reparar lo dañado de la zona, repartidos y en cadena
			var rz := int(MundoColocacion.cfg().get("reparar_zona_radio", 12))
			out.append({"slot": Grilla.fija("reparar_zona", 6), "id": "reparar_zona", "icon": "vida", "kind": "reparar_zona", "name": "Reparar (zona)", "cost": {}, "desc": "Los aldeanos elegidos se reparten entre los edificios propios dañados a %d casillas, del más cercano al más lejano, y siguen en cadena hasta que no quede nada." % rz, "locked": "" if _danados_zona() > 0 else "No hay edificios dañados a %d casillas" % rz})
			# --- fin fluidez 2 ---
		elif not slots.has(Grilla.fija("volver", 11)): # --- proceso 91 --- un panel de edad lleno usa V (Esc vuelve)
			out.append({"slot": Grilla.fija("volver", 11), "id": "volver", "icon": "volver", "kind": "back", "name": "Volver", "cost": {}, "desc": DESCS["volver"], "locked": ""})
		# --- fin grilla ---
		for slot in slots:
			var type: String = slots[slot]
			if type == Grilla.MAS_TIPO: # --- proceso/127 --- el panel de la edad no alcanza: V abre «Más»
				var mm := submenu + Grilla.MAS
				var resto: Array = Grilla.edificios_panel(sim.dp(local), mm).values()
				var nn: Array = resto.map(func(t: String) -> String: return String(sim.dp(local).edificios[t].get("nombre", t)).get_slice(" (", 0))
				out.append({"slot": slot, "id": "mas", "icon": "menu_" + submenu, "kind": "submenu", "menu": mm, "name": "Más: " + Grilla.nombre_panel(submenu), "cost": {}, "desc": "%s.\nAdentro, V vuelve y Esc va al aldeano." % ", ".join(nn), "locked": ""})
				continue
			var def: Dictionary = sim.dp(local).edificios[type]
			var cmd := {"slot": slot, "id": type, "icon": Glyphs.resolve(def, type), "kind": "build", "name": def["nombre"], "common": common_name(type), "cost": sim.build_cost(local, type), "desc": DESCS.get(type, def.get("desc", "")), "locked": ""}
			_arte(cmd) # --- arte en la interfaz ---
			if age < def.get("edad_min", 1):
				cmd["locked"] = "Requiere edad %s" % Sim._roman(def["edad_min"])
			# --- paso 7 --- la maravilla (una, la de la vía, sin el Pacto de Cucaú) y la corte fija
			if cmd["locked"] == "" and sim.build_block(local, type) != "":
				cmd["locked"] = sim.build_block(local, type)
			if def.get("maravilla", false):
				cmd["common"] = "Maravilla · edad IV"
				cmd["desc"] = "%s\n%s" % [def.get("desc", ""), wonder_text(def)]
				var pide := wonder_hito_text(def) # --- ronda 8 --- qué hito pide (o impide), arriba de todo
				if pide != "":
					cmd["desc"] = pide + "\n" + cmd["desc"]
			if sim.dp(local).is_hito(type):
				if age >= sim.dp(local).edades.size():
					cmd["locked"] = "Edad máxima alcanzada"
				else:
					cmd["name"] = "%s · avanzar a edad %s" % [def["nombre"], Sim._roman(age + 1)]
					cmd["common"] = "Hito · edad %s" % Sim._roman(age + 1)
					cmd["common_corto"] = "Edad %s" % Sim._roman(age + 1) # si no entra (ronda 5: «Hito · edad I…»)
					cmd["common_dos"] = ["Hito", "Edad %s" % Sim._roman(age + 1)] # --- ronda 6 --- sin perder «hito»
					cmd["desc"] = "%s\n%s\n%s" % [def.get("desc", ""), hito_effects_text(def, age + 1), unlocks_text(age + 1)] # --- paso 4 --- aura
					if sim.hito_in_progress(local):
						cmd["locked"] = "Ya hay un hito en obra"
			out.append(cmd)
	elif first.is_unit() and first.def.has("despliega_en"):
		out.append({"slot": 0, "id": "armar", "icon": "centro", "kind": "unpack", "name": "Armar la corte aquí", "cost": {}, "desc": "La corte se asienta donde está: vuelve a ser la capital.", "locked": "", "unit": first.id})
	elif first.is_unit() and int(first.def.get("guarnicion", 0)) > 0:
		# --- paso 6 --- La canoa: bajar a la gente en la orilla más cercana.
		out.append({"slot": Grilla.fija("detener", 5), "id": "detener", "icon": "detener", "kind": "stop", "name": "Detener", "cost": {}, "desc": DESCS["detener"], "locked": ""})
		out.append({"slot": 11, "id": "expulsar", "icon": "expulsar", "kind": "ungarrison", "name": "Desembarcar (%d/%d)" % [first.garrison.size(), sim.garrison_cap(first)], "cost": {}, "desc": "Baja a la gente en la orilla más cercana (a 2 casillas o menos). Para subir, elegí la tropa o los aldeanos y hacé clic derecho sobre la canoa.", "locked": "" if not first.garrison.is_empty() else "No va nadie en la canoa"})
	elif first.is_unit():
		out.append({"slot": Grilla.fija("atacar", 4), "id": "atacar", "icon": "atacar", "kind": "amove", "name": "Atacar en movimiento", "cost": {}, "desc": DESCS["atacar"], "locked": ""}) # --- grilla ---
		out.append({"slot": Grilla.fija("detener", 5), "id": "detener", "icon": "detener", "kind": "stop", "name": "Detener", "cost": {}, "desc": DESCS["detener"], "locked": ""}) # --- grilla ---
		out.append({"slot": Grilla.fija("refugio", 7), "id": "refugio", "icon": "refugio", "kind": "garrison", "name": "Refugiarse", "cost": {}, "desc": DESCS["refugio"], "locked": ""}) # --- grilla ---
		# --- órdenes --- (mantener, patrullar y formaciones: solo si hay militares)
		var mil := false
		for e in sel:
			mil = mil or (e.owner == local and e.is_military())
		if mil:
			out.append({"slot": Grilla.fija("mantener", 6), "id": "mantener", "icon": "mantener", "kind": "hold", "name": "Mantener posición", "cost": {}, "desc": DESCS["mantener"], "locked": ""})
			out.append({"slot": Grilla.fija("patrullar", 2), "id": "patrullar", "icon": "patrullar", "kind": "patrol", "name": "Patrullar", "cost": {}, "desc": DESCS["patrullar"], "locked": ""})
			# --- esport 1a --- atacar el suelo: si hay asedio de área en la selección
			for e in sel:
				if e.owner == local and Sim.can_ground(e):
					out.append({"slot": Grilla.fija("suelo", 3), "id": "suelo", "icon": "suelo", "kind": "ground", "name": "Atacar el suelo", "cost": {}, "desc": DESCS["suelo"], "locked": ""})
					break
			# --- proceso/97 (B2, C-131 a) --- la infantería arma el ariete (o el mantelete) en el campo
			var obra := _obra_campo()
			if obra != "":
				var odef: Dictionary = sim.dp(local).edificios[obra]
				var oc := {"slot": Grilla.fija("armar_asedio", 11), "id": obra, "icon": Glyphs.resolve(odef, obra), "kind": "build", "name": "Armar: %s" % sim.dp(local).unidades[String(odef["se_arma"])].get("nombre", obra), "cost": sim.build_cost(local, obra), "desc": odef.get("desc", ""), "locked": ""}
				if sim.muros.obra_de(local) == "":
					oc["locked"] = "Requiere %s" % sim.dp(local).tecnologias.get(String(odef.get("requiere_tec", "")), {}).get("nombre", "Ingeniería de asedio")
				out.append(oc)
			for k in FORMAS:
				out.append({"slot": Grilla.fija(k, 8), "id": k, "icon": k, "kind": "form", "form": FORMAS[k][0], "name": "Formación: %s%s" % [FORMAS[k][1], " (elegida)" if formacion == FORMAS[k][0] else ""], "cost": {}, "desc": DESCS[k] + " Arrastrá el clic derecho para elegir hacia dónde mira.", "locked": ""})
		# --- fin órdenes ---
	elif first.is_building() and first.built:
		# --- casillas --- aldeano en Q y explorador en W (interfaz.json → grilla.unidades_fijas);
		# las demás unidades, en orden, a las libres de la primera fila.
		var fijas: Dictionary = Grilla.cfg().get("unidades_fijas", {})
		var produce: Array = first.def.get("produce", [])
		var reservadas := {}
		for type: String in produce:
			if fijas.has(type):
				reservadas[int(fijas[type])] = true
		var i := 0
		for type: String in produce:
			var udef: Dictionary = sim.dp(local).unidades[type]
			if sim.dp(local).replaced_by(type, age) != "":
				continue # --- paso 4 --- el ariete inca y el guaraní pasan al asedio de área en la III
			var slot := int(fijas.get(type, -1))
			if slot < 0:
				while reservadas.has(i):
					i += 1
				slot = i
				i += 1
			var cmd := {"slot": slot, "id": type, "icon": Glyphs.resolve(udef, type), "kind": "train", "name": udef["nombre"], "common": common_name(type), "cost": sim.train_cost(local, first, type), "desc": DESCS.get(type, str(udef.get("desc", ""))), "locked": "", "building": first.id}
			_arte(cmd) # --- arte en la interfaz ---
			if udef.get("propia", false): # --- paso 6 --- el saber y su evidencia
				cmd["desc"] = "%s\nEvidencia: %s" % [udef.get("desc", ""), udef.get("evidencia", "")]
			if age < sim.comercio.unit_age_min(local, type): # --- esport 2b --- el comerciante del 1v1
				cmd["locked"] = "Requiere edad %s" % Sim._roman(sim.comercio.unit_age_min(local, type))
			elif sim.train_block(local, first, type) != "":
				cmd["locked"] = sim.train_block(local, first, type)
			out.append(cmd)
		# Investigaciones: de cada cadena (hachas → hachas_2), la primera que falta. Su casilla se
		# reparte al final (_ubicar_investigaciones): no pisan lo que entrena el edificio.
		var research: Array[Dictionary] = []
		var school: Array[Dictionary] = [] # --- paso 3 ---
		var used := {}
		var techs: Dictionary = sim.dp(local).tecnologias
		for tech: String in techs:
			var t: Dictionary = techs[tech]
			var root := tech
			while techs.get(root, {}).has("requiere") and techs.has(techs[root]["requiere"]):
				root = techs[root]["requiere"]
			if not sim.tech_here(t, first) or used.has(root) or sim.players[local]["techs"].has(tech):
				continue
			if t.has("requiere_hito") and not sim.has_done_hito(local, t["requiere_hito"]):
				continue # --- paso 6 --- la mejora de la otra vía (guaraníes) no se muestra
			# --- ronda 8, 05 --- caminos de la escuela: antes de elegir, solo los caminos; después,
			# solo lo del camino elegido.
			var path := sim.school_path(local)
			if (t.has("camino_de") and path != "") or (t.has("camino") and String(t["camino"]) != path):
				continue
			used[root] = true
			var why := sim.research_block(local, tech)
			var pref := int(t["ranura"]) if produce.is_empty() else int((Grilla.cfg().get("investigaciones_con_tropa", {}) as Dictionary).get(tech if not t.has("requiere") else root, t["ranura"]))
			var rc := {"slot": pref, "id": tech, "icon": Iconos.de_tecnologia(tech, t), "kind": "research", "name": tech_name(tech), "corto": str(t.get("nombre_corto", "")), "cost": sim.tech_cost(local, tech), "desc": effects_text(t["efectos"]), "locked": why, "tech": true, "building": first.id}
			_arte(rc) # --- arte en la interfaz ---
			if t.get("propia", false): # --- paso 6 --- el saber y su evidencia
				rc["desc"] = "%s\n%s\nEvidencia: %s" % [rc["desc"], t.get("desc", ""), t.get("evidencia", "")]
			elif t.has("camino_de"): # --- ronda 8, 05 ---
				rc["desc"] = str(t.get("desc", ""))
			elif t.has("repite"):
				var rp: Dictionary = t["repite"]
				var hechas := ("%d de %d" % [sim.times_done(local, tech), int(rp["max"])]) if rp.has("max") else ("%d veces, sin tope" % sim.times_done(local, tech))
				rc["desc"] = "%s\nSe repite: %s. Cada vez cuesta %d %% más %s." % [rc["desc"], hechas, int(rp.get("crece_pct", 0)), "que la anterior" if rp.get("compuesto", false) else "del costo base"]
			# --- paso 3 --- La escuela de la IV va en su propio submenú, con el nombre del pueblo.
			if t.get("escuela", false):
				school.append(rc)
			else:
				research.append(rc)
		_marcar_recomendado(research + school, first) # --- ronda 7 ---
		if submenu == ESCUELA:
			var inner: Array[Dictionary] = [{"slot": Grilla.fija("volver", 11), "id": "volver", "icon": "volver", "kind": "back", "name": "Volver", "cost": {}, "desc": "Vuelve a la grilla del edificio (también Esc o clic derecho sobre la grilla).", "locked": ""}]
			_repartir(school, {Grilla.fija("volver", 11): "volver"})
			for c in school:
				if int(c["slot"]) >= 0:
					inner.append(c)
			return inner
		var esc := escuela_info()
		if not school.is_empty() and int(sim.players[local]["age"]) >= int(sim.dp(local).tecnologias[school[0]["id"]].get("edad_min", 1)):
			out.append({"slot": Grilla.fija("escuela", 7), "id": ESCUELA, "icon": "escuela", "kind": "submenu", "menu": ESCUELA, "name": "%s (%d)" % [esc["nombre"], school.size()], "cost": {}, "desc": "%s\nMejoras: %s." % [esc["desc"], ", ".join(school.map(func(c: Dictionary) -> String: return c["name"]))], "locked": "", "recomendado": school.any(func(c: Dictionary) -> bool: return c.get("recomendado", false))})
		# --- fin paso 3 ---
		if first.capital or first.type == "centro":
			var on: bool = sim.players[local]["alarm"]
			out.append({"slot": 8, "id": "calma" if on else "campana", "icon": "calma" if on else "campana", "kind": "alarm", "name": "Toque de calma" if on else "Campana", "cost": {}, "desc": DESCS["calma" if on else "campana"], "locked": "", "on": not on})
		if first.def.get("mercado", false):
			var lot: int = sim.data.reglas["mercado"]["lote"]
			var fee: int = sim.data.reglas["mercado"]["comision_pct"]
			var kinds := ["alimento", "madera", "piedra"]
			for ki in kinds.size():
				var k: String = kinds[ki]
				var price := sim.trade_price(local, k)
				out.append({"slot": ki, "id": "vender_" + k, "icon": k, "kind": "trade", "op": "vender", "recurso": k, "building": first.id, "name": "Vender %d de %s → %d de riqueza" % [lot, Palette.RES_NAMES[k].to_lower(), price * (100 - fee) / 100], "cost": {k: lot}, "desc": "El precio baja con cada venta.", "locked": ""})
				out.append({"slot": 4 + ki, "id": "comprar_" + k, "icon": k, "kind": "trade", "op": "comprar", "recurso": k, "building": first.id, "name": "Comprar %d de %s" % [lot, Palette.RES_NAMES[k].to_lower()], "cost": {"riqueza": price}, "desc": "El precio sube con cada compra.", "locked": ""})
		if first.def.has("empaca_en"):
			out.append({"slot": 9, "id": "desarmar", "icon": "carga", "kind": "pack", "name": "Desarmar la corte", "cost": {}, "desc": "La corte se levanta y camina con su gente: viaja lenta y se vuelve a armar donde haga falta.", "locked": "" if first.queue.is_empty() else "Esperá que termine la cola", "building": first.id})
		if first.capital and sim.dp(local).has_mod("regalo_cumbi"):
			var rc: Dictionary = sim.dp(local).mod("regalo_cumbi")
			var why_c := ""
			if int(sim.players[local]["age"]) < int(rc.get("edad", 3)):
				why_c = "Desde la edad III"
			elif sim.mods.cumbi_target(local) == null:
				why_c = "No hay ingenio en tu mitad del mapa"
			elif int(sim.players[local]["res"].get(rc["recurso"], 0)) < int(rc["costo"]):
				why_c = "Hace falta %d de mit'a" % int(rc["costo"])
			out.append({"slot": 9, "id": "cumbi", "icon": "riqueza", "kind": "cumbi", "name": "Regalo de cumbi", "cost": {}, "desc": "Tela fina como regalo político: %d de mit'a por el ingenio de tu mitad del mapa. Cobrás su botín sin pelear y queda un tambo inca. Si lo destruyen, el ingenio vuelve a los 6 minutos." % int(rc["costo"]), "locked": why_c})
		if first.def.has("regimiento") and first.built:
			var rg: Dictionary = first.def["regimiento"]
			var why_r := ""
			if first.mode == "regimiento":
				why_r = "Ya está asignado a un regimiento"
			elif int(sim.players[local]["age"]) < int(rg.get("edad", 2)):
				why_r = "Desde la edad II"
			out.append({"slot": 10, "id": "regimiento", "icon": "jinete", "kind": "regimiento", "name": "Dar el gult a un regimiento" if first.mode == "" else "Gult de regimiento", "cost": {}, "desc": "El gult deja de pagar tributo y, a cambio, los jinetes que se entrenan a %d casillas o menos cuestan %d %% menos (hasta %d %% con varios gult). No tiene vuelta atrás." % [int(rg["radio"]) / 1000, int(rg["descuento_pct"]), int(rg["tope_pct"])], "locked": why_r, "building": first.id})
		if first.def.has("ganado") and first.built and first.def["ganado"].has("fiesta_alimento"): # C-67: la misión cría sin kawiñ
			var g: Dictionary = first.def["ganado"]
			var cap := sim.mods.corral_cap(first)
			var why := ""
			if first.feast_age == int(sim.players[local]["age"]):
				why = "Ya hubo kawiñ en este corral en esta edad"
			elif first.heads <= 1:
				why = "Hace falta más de una cabeza"
			elif sim.tick - first.last_combat < 100:
				why = "No se puede en combate"
			out.append({"slot": 10, "id": "kawin", "icon": "alimento", "kind": "kawin", "name": "Kawiñ: la fiesta (%d/%d cabezas)" % [first.heads, cap], "cost": {}, "desc": "Se come el rebaño salvo una cabeza: %d de alimento por cabeza. Después, %d s sin cría. Una vez por corral y por edad. Cada cabeza da %d de riqueza por minuto mientras viva." % [int(g["fiesta_alimento"]), int(g["fiesta_pausa_ms"]) / 1000, int(g["riqueza_por_cabeza"])], "locked": why, "building": first.id})
		var oficios: Dictionary = sim.dp(local).mod("oficios") if sim.dp(local).has_mod("oficios") else {}
		if int(oficios.get("puestos", {}).get(first.type, 0)) > 0:
			var stop := " (parados: bajo asedio)" if not first.crafts.is_empty() and sim.mods.craft_stopped(first) else ""
			out.append({"slot": 10, "id": "desalojar", "icon": "expulsar", "kind": "desalojar", "name": "Vaciar oficios (%d/%d)%s" % [first.crafts.size(), int(oficios["puestos"][first.type]), stop], "cost": {}, "desc": "La gente que trabaja en los oficios de este edificio (herrero, alfarero, cestero, tejedor de palma) sale a recolectar. Cada puesto da %d de riqueza por minuto mientras no haya asedio; los puestos se vuelven a llenar con la gente que llega." % int(oficios["por_min"]), "locked": "" if not first.crafts.is_empty() else "No hay nadie en los oficios", "building": first.id})
		if first.def.get("guarnicion", 0) > 0:
			out.append({"slot": 11, "id": "expulsar", "icon": "expulsar", "kind": "ungarrison", "name": "Expulsar guarnición", "cost": {}, "desc": DESCS["expulsar"], "locked": "" if not first.garrison.is_empty() else "No hay unidades alojadas"})
		# Las mejoras militares primero: quedan en A S D F como en el cuartel (también en el mocambo).
		var mil_first: Array[Dictionary] = research.filter(func(c: Dictionary) -> bool: return techs.get(c["id"], {}).get("en", {}).get("militar", false))
		mil_first.append_array(research.filter(func(c: Dictionary) -> bool: return not techs.get(c["id"], {}).get("en", {}).get("militar", false)))
		out = _ubicar_investigaciones(out, mil_first)
	_marcar_estados(out) # --- iconos ---
	return out


## --- casillas --- (jugador nuevo, ronda 4) Reparte las investigaciones de un edificio sin pisar lo
## que ya tiene casilla: lo que entrena (Q W E R, el aldeano siempre en Q y el explorador en W),
## la campana, el mercado, la guarnición… Cada una va a su `ranura` de los datos si está libre (las
## del depósito quedan en Q W E del almacén); si no, a la primera libre desde A, y después de Q.
## Si no entran todas, van juntas a un submenú «Investigaciones» (casilla libre; V vuelve).
## tests/casillas.gd recorre todos los edificios de las seis civilizaciones.
func _ubicar_investigaciones(out: Array[Dictionary], research: Array[Dictionary]) -> Array[Dictionary]:
	var taken := {}
	for c in out:
		var sl := int(c["slot"])
		if taken.has(sl):
			# Dos comandos fijos en la misma casilla (no pasa con los datos de hoy): al primero libre.
			for alt in _ORDEN_LIBRE:
				if not taken.has(alt):
					push_warning("Grilla: '%s' choca con '%s' en %s; va a %s" % [c["id"], taken[sl], etiqueta(sl), etiqueta(alt)])
					c["slot"] = alt
					sl = alt
					break
		taken[sl] = c["id"]
	if research.is_empty():
		return out
	var free := 0
	for sl in 12:
		free += 0 if taken.has(sl) else 1
	# --- ronda 7 --- (veterano: el cuartel lleno en la III, 12 de 12) Si no quedan libres_min
	# casillas libres, la herrería va a su submenú y deja lugar para lo de la IV.
	var herr: Array[Dictionary] = research.filter(func(c: Dictionary) -> bool: return sim.dp(local).tecnologias.get(c["id"], {}).has("herreria"))
	if research.size() > free - int(Grilla.cfg().get("libres_min", 0)) and herr.size() > 1 and research.size() - herr.size() + 1 <= free - int(Grilla.cfg().get("libres_min", 0)):
		if submenu == HERRERIA:
			var inner_h: Array[Dictionary] = [{"slot": Grilla.fija("volver", 11), "id": "volver", "icon": "volver", "kind": "back", "name": "Volver", "cost": {}, "desc": "Vuelve a la grilla del edificio (también Esc o clic derecho sobre la grilla).", "locked": ""}]
			_repartir(herr, {Grilla.fija("volver", 11): "volver"})
			for c in herr:
				if int(c["slot"]) >= 0:
					inner_h.append(c)
			return inner_h
		var rest: Array[Dictionary] = [{"slot": int(herr[0]["slot"]), "id": HERRERIA, "icon": "yunque", "kind": "submenu", "menu": HERRERIA, "name": "Herrería (%d)" % herr.size(), "cost": {}, "desc": "Ataque y armadura de la tropa: " + ", ".join(herr.map(func(c: Dictionary) -> String: return c["name"])) + ".", "locked": "", "recomendado": herr.any(func(c: Dictionary) -> bool: return c.get("recomendado", false))}]
		rest.append_array(research.filter(func(c: Dictionary) -> bool: return not herr.has(c)))
		_repartir(rest, taken)
		out.append_array(rest)
		return out
	# --- fin ronda 7 ---
	if research.size() <= free:
		_repartir(research, taken)
		out.append_array(research)
		return out
	# No entran: un submenú con todas (la casilla libre más a la derecha de abajo).
	# --- proceso 95 --- El submenú tiene 11 casillas (V es Volver). Si hay más (el lof y el mocambo
	# llegan a 12 desde que son almacén de más recursos), las primeras (las militares) quedan en
	# la grilla de afuera, en sus casillas libres, y el submenú lleva el resto: no se pierde ninguna.
	var cabe := 11
	var fuera: Array[Dictionary] = []
	if research.size() > cabe and free - 1 >= research.size() - cabe:
		fuera = research.slice(0, research.size() - cabe)
		research = research.slice(research.size() - cabe)
	if submenu == INVESTIGAR:
		var inner: Array[Dictionary] = [{"slot": Grilla.fija("volver", 11), "id": "volver", "icon": "volver", "kind": "back", "name": "Volver", "cost": {}, "desc": "Vuelve a la grilla del edificio (también Esc o clic derecho sobre la grilla).", "locked": ""}]
		_repartir(research, {Grilla.fija("volver", 11): "volver"})
		for c in research:
			if int(c["slot"]) >= 0:
				inner.append(c)
		return inner
	for alt in [11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0]:
		if not taken.has(alt):
			out.append({"slot": alt, "id": INVESTIGAR, "icon": "investigar", "kind": "submenu", "menu": INVESTIGAR, "name": "Investigaciones (%d)" % research.filter(func(c: Dictionary) -> bool: return c["kind"] == "research").size(), "cost": {}, "desc": "Mejoras que se investigan en este edificio: " + ", ".join(research.map(func(c: Dictionary) -> String: return c["name"])) + ".", "locked": "", "recomendado": research.any(func(c: Dictionary) -> bool: return c.get("recomendado", false))})
			taken[alt] = INVESTIGAR # --- proceso 95 ---
			break
	if not fuera.is_empty(): # --- proceso 95 ---
		_repartir(fuera, taken)
		out.append_array(fuera)
	return out


const INVESTIGAR := "investigar"
const ESCUELA := "escuela" # --- paso 3 --- submenú de la escuela de la IV
const HERRERIA := "herreria" # --- ronda 7 --- submenú de la herrería cuando la grilla se llena


## --- ronda 7 --- (jugador nuevo: «¿qué compro primero?») Marca con `recomendado` la mejora que
## conviene comprar primero en este edificio, entre las que ya se pueden pedir, en el orden de
## compra de la IA (data/interfaz.json → grilla._doc_recomendado). Solo lee la simulación.
func _marcar_recomendado(cands: Array, b: SimEntity) -> void:
	var dd := sim.dp(local)
	var best: Dictionary = {}
	var best_rank := 1 << 30
	for c: Dictionary in cands:
		if str(c.get("locked", "")) != "":
			continue
		var r := _rango_recomendado(String(c["id"]), dd.tecnologias.get(c["id"], {}), b)
		if r < best_rank:
			best_rank = r
			best = c
	if not best.is_empty():
		best["recomendado"] = true
		best["desc"] = "★ Recomendada: la que conviene comprar primero acá.\n" + str(best.get("desc", ""))


## Menor es mejor; 1 << 30 si la IA no la tiene en ningún orden.
func _rango_recomendado(tech: String, t: Dictionary, b: SimEntity) -> int:
	if t.get("ia_prioridad", false):
		return 0
	var lin: String = t.get("linea", "")
	if lin != "" and t.has("nivel"):
		var n := int(_tropa_por_linea().get(lin, 0))
		if n >= int(sim.data.reglas.get("ia_niveles", {}).get("tropa_minima", 1)):
			return 1000 - mini(n, 999)
	var tardias: Array = sim.data.reglas.get("ia_compras_tardias", {}).get("orden", [])
	if tardias.has(tech):
		return 2000 + tardias.find(tech)
	var propias: Array = sim.dp(local).civ.get("ia_propias", {}).get("orden", [])
	for i in propias.size():
		if str((propias[i] as Dictionary).get("tec", "")) == tech:
			return 3000 + i
	if lin != "" and t.has("nivel") and sim.dp(local).lines_made_by(b.def).has(lin):
		return 4000
	return 1 << 30


var _tropa_tick := -1
var _tropa: Dictionary = {}


## Tropa propia por línea (una vez por tick).
func _tropa_por_linea() -> Dictionary:
	if _tropa_tick == sim.tick:
		return _tropa
	_tropa_tick = sim.tick
	_tropa = {}
	for e in sim.actives:
		if e.alive and e.owner == local and e.is_unit():
			var l := SimData.line_of(e.def)
			if l != "":
				_tropa[l] = int(_tropa.get(l, 0)) + 1
	return _tropa
const _ORDEN_LIBRE: Array[int] = [4, 5, 6, 7, 8, 9, 10, 0, 1, 2, 3, 11]


## --- paso 3 --- La escuela de la IV del jugador local (docs/diseno/27, §1.3): nombre y ficha de
## data/civs/<pueblo>.json → escuela. Con una variante por hito (los guaraníes de la vía monte
## tienen el óga guasu), vale la del hito que tiene en pie. Sin pueblo, «Escuela».
func escuela_info() -> Dictionary:
	var esc: Dictionary = sim.dp(local).civ.get("escuela", {})
	var out := {"nombre": esc.get("nombre", "Escuela"), "desc": esc.get("desc", "Las mejoras de la edad IV."), "tecnologias": {}}
	var variants: Dictionary = esc.get("variantes", {})
	if variants.is_empty():
		return out
	for e in sim.actives:
		if e.alive and e.owner == local and e.is_building() and e.built and variants.has(e.type):
			var v: Dictionary = variants[e.type]
			out["nombre"] = v.get("nombre", out["nombre"])
			out["desc"] = v.get("desc", out["desc"])
			out["tecnologias"] = v.get("tecnologias", {})
			break
	return out


## --- paso 3 --- Nombre de una investigación para el jugador local (con la variante de su escuela).
func tech_name(tech: String) -> String:
	var t: Dictionary = sim.dp(local).tecnologias.get(tech, {})
	if t.get("escuela", false):
		var v: Dictionary = escuela_info()["tecnologias"].get(tech, {})
		if v.has("nombre"):
			return v["nombre"]
	if t.has("repite"): # --- ronda 8, 05 --- la que se repite dice qué vez es
		if not t["repite"].has("max"): # --- esport 2a --- sin tope
			return "%s %d" % [t.get("nombre", tech), sim.times_done(local, tech) + 1]
		return "%s %d/%d" % [t.get("nombre", tech), sim.times_done(local, tech) + 1, int(t["repite"]["max"])]
	return t.get("nombre", tech)


## Primero, cada una a su ranura si está libre; después, las que quedan a la primera libre.
func _repartir(research: Array[Dictionary], taken: Dictionary) -> void:
	var rest: Array[Dictionary] = []
	for c in research:
		var sl := int(c["slot"])
		if sl >= 0 and sl < 12 and not taken.has(sl):
			taken[sl] = c["id"]
		else:
			rest.append(c)
	for c in rest:
		c["slot"] = -1
		for alt in _ORDEN_LIBRE:
			if not taken.has(alt):
				taken[alt] = c["id"]
				c["slot"] = alt
				break
# --- fin casillas ---


# --- iconos --- (proceso/28) Lo que la casilla necesita para mostrar su estado de un vistazo:
## `edad` (la edad a la que pertenece: color de la franja y de la pastilla), `tope` (bloqueado por
## el máximo por edad, con su propia pastilla), `aviso` (no bloquea: población llena, el pedido
## espera lugar), `en_curso` (investigación ya pedida) y `en_cola` (cuántas de esa tropa hay en
## la cola de lo elegido). Solo lee la simulación.
func _marcar_estados(out: Array[Dictionary]) -> void:
	var dd := sim.dp(local)
	var p: Dictionary = sim.players[local]
	var age: int = p["age"]
	var sel := selected_entities()
	for c in out:
		match String(c.get("kind", "")):
			"build":
				var def: Dictionary = dd.edificios.get(c["id"], {})
				if dd.is_hito(c["id"]):
					c["edad"] = age + 1 if age < dd.edades.size() else 0
				else:
					c["edad"] = int(def.get("edad_min", 1))
				if c["locked"] == "" and not sim.engine_room(c["id"], local):
					c["locked"] = "Máximo en esta edad: %d" % _maximo_edad(def, c["id"])
					c["tope"] = true
			"train":
				var udef: Dictionary = dd.unidades.get(c["id"], {})
				c["edad"] = sim.comercio.unit_age_min(local, c["id"])
				var n := 0
				var rep := false # --- frente 1 --- algún edificio elegido lo repite
				for e in sel:
					if e.is_building() and e.owner == local:
						n += e.queue.count(c["id"])
						rep = rep or e.repeat == c["id"]
				c["en_cola"] = n
				c["repite"] = rep
				if c["locked"] == "":
					c["desc"] = (str(c.get("desc", "")) + "\n" if str(c.get("desc", "")) != "" else "") + "Ctrl + clic: %s. Clic derecho: saca una de la cola (Mayús: 5)." % ("deja de repetir" if rep else "se repite sola (como AoE4)")
				if c["locked"] != "":
					continue
				if udef.has("maximo_por_edad"):
					var have := 0
					for e in sim.actives:
						if e.alive and e.owner == local:
							have += 1 if e.type == c["id"] else 0
							if e.is_building():
								have += e.queue.count(c["id"])
					var cap := _maximo_edad(udef, c["id"])
					if have >= cap:
						c["locked"] = "Máximo en esta edad: %d" % cap
						c["tope"] = true
						continue
				if int(p["pop"]) + int(udef.get("pob", 1)) > int(p["pop_cap"]):
					c["aviso"] = "Población llena (%d/%d): entra a la cola y sale cuando haya lugar" % [int(p["pop"]), int(p["pop_cap"])]
			"research":
				c["edad"] = int(dd.tecnologias.get(c["id"], {}).get("edad_min", 1))
				if c["locked"] == "En investigación":
					c["en_curso"] = true


func _maximo_edad(def: Dictionary, type: String) -> int:
	var maxes: Array = def.get("maximo_por_edad", [])
	if maxes.is_empty():
		return 0
	return int(maxes[clampi(int(sim.players[local]["age"]) - 1, 0, maxes.size() - 1)]) + int(sim.mods.engine_max_bonus(local, type))
# --- fin iconos ---


## Comando de una casilla: el único lugar donde se resuelve qué hay en cada casilla. Lo usan el
## dibujo de la grilla (hud.gd), la tecla, el clic y la ficha, para que lo que se ve sea lo que se
## ejecuta (jugador nuevo, ronda 4). tests/casillas.gd verifica que no haya dos en una casilla.
static func cmd_at(cmds: Array, slot: int) -> Dictionary:
	for c: Dictionary in cmds:
		if int(c.get("slot", -1)) == slot:
			return c
	return {}


# --- grilla ---
## Edificios que muestra la grilla del aldeano: {casilla: tipo}. En la raíz, solo los hitos de la
## edad siguiente (Z economía, X militar); en un submenú, sus edificios en casillas fijas (Grilla).
## Con `menu` se pide un submenú sin abrirlo (pruebas).
func villager_slots(menu: String = "?") -> Dictionary:
	var which := submenu if menu == "?" else menu
	if which == Grilla.RAIZ:
		var root := Grilla.hitos(sim.dp(local), int(sim.players[local]["age"]))
		var wt := wonder_build_type() # --- paso 7 --- la maravilla, junto a los hitos (C)
		if wt != "" and int(sim.players[local]["age"]) >= int(sim.dp(local).edificios[wt].get("edad_min", 1)):
			root[Grilla.fija("maravilla", 10)] = wt
		return root
	var panel := Grilla.edificios_panel(sim.dp(local), which) # --- proceso 91 --- también los paneles de edad
	if which == Grilla.EDAD + "4": # la maravilla que se puede levantar, también en el panel de la IV, como el AoE4
		var wt4 := wonder_build_type()
		var ms := int((Grilla.cfg().get("por_edad", {}) as Dictionary).get("maravilla", 0))
		if wt4 != "":
			for sl in [ms] + range(12):
				if not panel.has(sl) and sl != Grilla.fija("volver", 11):
					panel[sl] = wt4
					break
	return panel


## --- paso 7 --- La maravilla que muestra la grilla: la que se puede levantar (los guaraníes
## tienen una por vía); si ninguna, la primera, con el motivo en el candado.
func wonder_build_type() -> String:
	var dd := sim.dp(local)
	var first := ""
	for t: String in dd.unidades["aldeano"].get("construye", []):
		if dd.edificios.get(t, {}).get("maravilla", false):
			if sim.build_block(local, t) == "":
				return t
			if first == "":
				first = t
	return first


## --- proceso 91 --- (C-132 b) Botón de la raíz que abre el panel de una edad, como el AoE4. Una
## edad que no llegó se ve en gris con la edad que pide, pero se abre igual para mirar qué trae.
func _cmd_panel_edad(a: int, age: int) -> Dictionary:
	var m := Grilla.EDAD + str(a)
	var dd := sim.dp(local)
	var rom: String = Grilla.ROMANOS[a]
	var tipos: Array = Grilla.tipos_edad(dd, a) # --- proceso/127 --- las dos páginas
	var nombres: Array = tipos.map(func(t: String) -> String: return String(dd.edificios[t].get("nombre", t)).get_slice(" (", 0))
	var desc := ("Edificios de la edad %s: %s." % [rom, ", ".join(nombres)]) if not nombres.is_empty() else "En la edad %s no hay edificios nuevos: los hitos van en Z y X." % rom
	var cmd := {"slot": a - 1, "id": m, "icon": "menu_" + m, "kind": "submenu", "menu": m, "name": "Construir: edad %s" % rom, "cost": {}, "desc": desc, "locked": "", "edad": a}
	if a > age:
		cmd["gris"] = "Requiere edad %s" % rom
		cmd["desc"] += "\nTodavía no llegaste: se abre para mirar, en gris."
	return cmd


## Abre un submenú del aldeano ("economia", "militar") o vuelve a la raíz ("").
func open_submenu(menu: String) -> void:
	submenu = menu
	if hud != null and hud.has_method("hide_tip"):
		hud.hide_tip()
# --- fin grilla ---


func run_command(cmd: Dictionary) -> void:
	if hud != null and hud.main.get("audio") != null:
		hud.main.audio.ui("clic" if cmd.get("locked", "") == "" else "error", -12.0)
	if cmd.get("locked", "") != "":
		hud_notify(cmd["locked"])
		return
	match cmd["kind"]:
		"build":
			if not sim.can_afford(local, cmd["cost"]):
				hud_notify(missing_text(cmd["cost"])) # --- grilla ---
				return
			mode = "place"
			place_type = cmd["id"]
			_ghost.mesh = view.building_mesh_for(local, place_type, sim.dp(local).edificios[place_type])
			_ghost.visible = true
			view.set_grid(true)
		"train":
			# --- veterano ronda 4 --- como AoE4: cada pulsación entrena UNA unidad en el edificio
			# de cola más corta (Mayús: 5 en total, no 5 por edificio).
			# --- frente 1 --- Ctrl + clic (o Ctrl + tecla): prende o apaga la repetición.
			if Input.is_key_pressed(KEY_CTRL):
				alternar_repeticion(cmd)
				return
			var shift := Input.is_key_pressed(KEY_SHIFT)
			for k in (5 if shift else 1):
				var e := cola_mas_corta(cmd)
				if e == null:
					break
				_pendientes[e.id] = int(_pendientes.get(e.id, 0)) + 1
				sim.push_command({"t": "train", "player": local, "building": e.id, "type": cmd["id"]})
			# --- fin veterano ronda 4 ---
		"stop":
			# --- mundo ---
			if cola != null:
				cola.limpiar(_own_unit_ids())
			# --- fin mundo ---
			sim.push_command({"t": "stop", "player": local, "ids": _own_unit_ids()})
		# --- fluidez 2 ---
		"reparar_zona":
			if cola != null and cola.reparar_zona(_own_unit_ids()) == 0:
				hud_notify("No hay edificios dañados cerca")
		# --- fin fluidez 2 ---
		"research":
			sim.push_command({"t": "research", "player": local, "building": cmd["building"], "tech": cmd["id"]})
		"garrison":
			sim.push_command({"t": "garrison", "player": local, "ids": _own_unit_ids(), "building": -1})
			_orden_ack("refugio") # --- proceso/113 ---
		"alarm":
			sim.push_command({"t": "alarm", "player": local, "on": cmd["on"]})
		"trade":
			sim.push_command({"t": "trade", "player": local, "building": cmd["building"], "recurso": cmd["recurso"], "op": cmd["op"]})
		"pack":
			sim.push_command({"t": "pack", "player": local, "building": cmd["building"]})
		"unpack":
			sim.push_command({"t": "unpack", "player": local, "unit": cmd["unit"]})
		"desalojar":
			sim.push_command({"t": "desalojar", "player": local, "building": cmd["building"]})
		"kawin":
			sim.push_command({"t": "kawin", "player": local, "building": cmd["building"]})
		"regimiento":
			sim.push_command({"t": "regimiento", "player": local, "building": cmd["building"]})
		"cumbi":
			sim.push_command({"t": "cumbi", "player": local})
		"ungarrison":
			for e in selected_entities():
				if (e.is_building() or int(e.def.get("guarnicion", 0)) > 0) and e.owner == local: # --- paso 6 --- también la canoa
					sim.push_command({"t": "ungarrison", "player": local, "building": e.id})
		"amove":
			mode = "amove"
		# --- órdenes ---
		"patrol":
			mode = "patrol"
			_pat_n = 0 # --- fluidez 5 ---
		"ground": # --- esport 1a ---
			mode = "ground"
		"hold":
			# --- fluidez 5 --- Mayús + mantener: entra en la cola de órdenes (después del movimiento)
			if cola != null and Input.is_key_pressed(KEY_SHIFT):
				cola.encolar(_own_unit_ids(), {"t": "mantener"})
			else:
				if cola != null:
					cola.limpiar(_own_unit_ids())
				sim.push_command({"t": "mantener", "player": local, "ids": _own_unit_ids()})
			# --- fin fluidez 5 ---
		"form":
			formacion = cmd["form"]
			sim.push_command({"t": "formar", "player": local, "ids": _own_unit_ids(), "form": formacion})
		# --- fin órdenes ---
		# --- grilla ---
		"submenu":
			open_submenu(cmd["menu"])
		"back":
			# --- proceso/127 --- de la página «Más», al panel de su edad
			open_submenu(submenu.trim_suffix(Grilla.MAS) if Grilla.es_mas(submenu) else Grilla.RAIZ)
		# --- fin grilla ---


# --- veterano ronda 4 ---
## Pedidos de entrenar que todavía no entraron a la simulación (entran en el próximo tick):
## {id del edificio: cantidad}. Se vacía en _process cuando avanzó el tick.
var _pendientes := {}
var _pendientes_tick := -1


## Entre los edificios elegidos del tipo del comando, el de cola más corta (contando lo pedido
## en este cuadro); a igual cola, el que está más cerca de terminar lo que entrena, y después
## el de menor id. null si todos tienen la cola llena.
func cola_mas_corta(cmd: Dictionary) -> SimEntity:
	if sim.tick != _pendientes_tick:
		_pendientes.clear()
		_pendientes_tick = sim.tick
	var tipo: String = sim.by_id[cmd["building"]].type if sim.by_id.has(cmd["building"]) else ""
	var tope := int(sim.data.reglas.get("cola_max", 5))
	var mejor: SimEntity = null
	var mejor_n := 0
	for e in selected_entities():
		if not (e.is_building() and e.built and e.type == tipo and e.owner == local):
			continue
		var n: int = e.queue.size() + int(_pendientes.get(e.id, 0))
		if n >= tope:
			continue
		if mejor == null or n < mejor_n or (n == mejor_n and n > 0 and e.queue_progress > mejor.queue_progress):
			mejor = e
			mejor_n = n
	return mejor
# --- fin veterano ronda 4 ---


# --- frente 1 --- (proceso/30) producción que se maneja sola
## Edificios elegidos, propios y terminados, del tipo del edificio del comando.
func _edificios_del_cmd(cmd: Dictionary) -> Array[SimEntity]:
	var out: Array[SimEntity] = []
	var tipo: String = sim.by_id[cmd["building"]].type if sim.by_id.has(cmd["building"]) else ""
	for e in selected_entities():
		if e.is_building() and e.built and e.type == tipo and e.owner == local:
			out.append(e)
	return out


## Prende la repetición de la unidad del comando en los edificios elegidos de ese tipo; si
## todos ya la repetían, la apaga. Va como comando de la simulación (repeticiones y red).
## Devuelve si quedó prendida.
func alternar_repeticion(cmd: Dictionary) -> bool:
	var bs := _edificios_del_cmd(cmd)
	var todos := not bs.is_empty()
	for e in bs:
		todos = todos and e.repeat == cmd["id"]
	for e in bs:
		sim.push_command({"t": "repetir", "player": local, "building": e.id, "type": cmd["id"], "on": not todos})
	if not bs.is_empty():
		var nombre := str(cmd.get("name", cmd["id"]))
		hud_notify("%s: %s" % [nombre, "ya no se repite" if todos else "se repite sola (Ctrl + clic para cortarla)"], "info")
	return not todos


## Saca `n` unidades del tipo del comando de la cola, de la última hacia atrás y del edificio
## elegido que tenga más de ese tipo (el reverso de cola_mas_corta). Devuelve cuántas sacó.
func sacar_de_cola(cmd: Dictionary, n: int) -> int:
	var colas := {} # id -> copia de la cola (los índices se corren al sacar en el mismo tick)
	var bs := _edificios_del_cmd(cmd)
	for e in bs:
		colas[e.id] = e.queue.duplicate()
	var hechas := 0
	for k in n:
		var mejor: SimEntity = null
		var mejor_n := 0
		for e in bs:
			var c: int = (colas[e.id] as Array).count(cmd["id"])
			if c > mejor_n:
				mejor = e
				mejor_n = c
		if mejor == null:
			break
		var q: Array = colas[mejor.id]
		var idx := q.rfind(cmd["id"])
		q.remove_at(idx)
		sim.push_command({"t": "cancel", "player": local, "building": mejor.id, "index": idx})
		hechas += 1
	return hechas


## Tope de aldeanos de la repetición: sube o baja un paso (data/reglas.json → repeticion).
func cambiar_tope_aldeanos(signo: int) -> void:
	var rep: Dictionary = sim.data.reglas.get("repeticion", {})
	sim.push_command({"t": "tope_aldeanos", "player": local, "n": sim.villager_cap(local) + signo * int(rep.get("paso", 5))})
# --- fin frente 1 ---


func cancel_mode() -> void:
	mode = ""
	place_type = ""
	_ghost.visible = false
	_line_drag = false
	_show_line([])
	_line_chain = Vector2i(-1, -1) # --- fluidez 2 ---
	view.set_grid(false)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func hud_notify(msg: String, tipo: String = "decision") -> void:
	if hud != null:
		hud.notify(msg, -1.0, tipo) # --- avisos --- (tipo del aviso: decision o info)


# --- grilla ---
## "Faltan 40 de madera y 10 de piedra": qué falta para pagar un costo (P3).
func missing_text(cost: Dictionary) -> String:
	var res: Dictionary = sim.players[local]["res"]
	var parts: Array[String] = []
	for k in cost:
		var falta := int(cost[k]) - int(res.get(k, 0))
		if falta > 0:
			var rp: Dictionary = sim.dp(local).mod("recurso_propio") if sim.dp(local).has_mod("recurso_propio") else {}
			var nombre: String = Palette.RES_NAMES.get(k, rp.get("nombre", k) if rp.get("clave", "") == k else k)
			parts.append("%d de %s" % [falta, nombre.to_lower()])
	if parts.is_empty():
		return "Recursos insuficientes"
	return "Faltan " + (", ".join(parts.slice(0, -1)) + " y " + parts[-1] if parts.size() > 1 else parts[0])
# --- fin grilla ---


# ---------------------------------------------------------------- Entrada

func _process(_delta: float) -> void:
	# --- proceso/98 (segunda parte) --- cada cuadro, también con el hilo corriendo: lo que hay bajo
	# el mouse, el fantasma de la obra y el cursor salen de lo guardado (ver «El control con el hilo
	# corriendo», más abajo); lo que no está guardado queda como estaba hasta el lote siguiente.
	if not enabled:
		return
	if saltear_con_hilo and not _libre(): # (para medir: el control de antes, que se salteaba)
		return
	if _libre():
		_prune()
	var m := mouse_pos()
	var hv := -1 if _over_hud(m) or dragging else pick(m)
	if hv != PICK_DUDA:
		view.hovered = hv
	if mode == "place":
		_fantasma(m)
	# --- cursores ---
	if cursores != null:
		_cursor_ultimo = cursor_action(m)
		cursores.call("usar", _cursor_ultimo)
	# --- fin cursores ---


## --- proceso/98 (segunda parte) --- El fantasma de la obra (y el trazo del muro) bajo el mouse.
## Con el hilo corriendo, con lo guardado; si falta algo, queda donde estaba.
func _fantasma(m: Vector2) -> void:
	var tp := _tipo(place_type)
	if tp.is_empty():
		return
	var tam: Array = tp["tam"]
	var g := cam.ground_at(m)
	var tx := int(floor(g.x - tam[0] / 2.0 + 0.5))
	var ty := int(floor(g.z - tam[1] / 2.0 + 0.5))
	# --- fluidez 2 --- la granja se pega al depósito de alimento o a la granja vecina
	var pegada := _pegada(place_type, tx, ty, tp)
	if pegada == NO_SE:
		return
	var lugar := _lugar(place_type, pegada.x, pegada.y)
	if lugar < 0:
		return
	if _line_drag and not _show_line(trazo(pegada)): # --- fluidez 2 ---
		return
	_ghost.position = Vector3(pegada.x + tam[0] / 2.0, 0.02, pegada.y + tam[1] / 2.0)
	fantasma_estado = "ok" if lugar == 1 and bool(tp["paga"]) else "no"
	Construccion.pintar(_ghost_mat, fantasma_estado)
	_ghost.set_meta("tile", pegada)
	_ghost.visible = not _line_drag


# --- cursores ---
## Qué haría un clic en este punto, como nombre de cursor (src/game/ui/cursores.gd):
## "" (flecha), "mover", "atacar", "recolectar_<recurso>", "construir", "reparar", "refugio",
## "depositar", "reunion" o "no". Repite las reglas de Sim._cmd_target sin tocar la simulación.
## --- proceso/98 (segunda parte) --- Con el hilo corriendo sale de lo guardado; si falta, el de antes.
func cursor_action(m: Vector2) -> String:
	if _over_hud(m) or dragging:
		return ""
	if mode == "amove" or mode == "patrol" or mode == "ground": # --- esport 1a --- ground
		return "atacar"
	if mode == "place":
		var tile: Vector2i = _ghost.get_meta("tile", Vector2i(-1, -1))
		var ok := _lugar(place_type, tile.x, tile.y)
		if ok < 0:
			return _cursor_ultimo
		return "construir" if ok == 1 else "no"
	var s := _resumen()
	if s.is_empty():
		return _cursor_ultimo
	if s["base"] != "unidades":
		return s["base"]
	# El mismo blanco que tomaría el clic derecho (_right_click), calculado en este punto: no el
	# `hovered` del cuadro anterior, que podía ser otro (el autotest lo veía de a ratos).
	var tid := pick(m, true)
	if tid == PICK_DUDA:
		return _cursor_ultimo
	var a := _accion(tid, s)
	if a == "?":
		return _cursor_ultimo
	if a == "":
		# --- fluidez 2 --- sobre una huella fantasma, el aldeano reconstruye
		var h := _huella(m, s)
		if h < 0:
			return _cursor_ultimo
		return "construir" if h == 1 else "mover"
	return a


## Lo elegido, para el cursor: {base: "" | "reunion" | "unidades", unidades, civil}.
func _resumen_vivo() -> Dictionary:
	var sel := selected_entities()
	if sel.is_empty() or sel[0].owner != local:
		return {"base": ""}
	var units: Array[SimEntity] = []
	for e in sel:
		if e.owner == local and e.is_unit():
			units.append(e)
	if units.is_empty():
		for e in sel:
			if e.is_building() and e.def.has("produce"):
				return {"base": "reunion"}
		return {"base": ""}
	return {"base": "unidades", "unidades": units, "civil": units.any(func(e: SimEntity) -> bool: return e.fn == "civil")}


## El cursor sobre el blanco vivo `t` con las unidades propias elegidas (`s`, de `_resumen`).
func _accion_blanco(t: SimEntity, s: Dictionary) -> String:
	var units: Array[SimEntity] = s["unidades"]
	if units.has(t):
		return "mover"
	var civil := false
	var hits := false
	for e in units:
		civil = civil or e.fn == "civil"
		hits = hits or not (t.is_unit() and e.def.get("solo_edificios", false))
	if sim.hostile(local, t):
		return "atacar" if hits else "no"
	if t.is_resource():
		return "recolectar_" + t.res_kind if civil else "mover"
	# --- paso 6 --- Canoa propia: subir.
	if t.is_unit() and t.owner == local and sim.garrison_cap(t) > 0 and not units.any(func(e: SimEntity) -> bool: return e.def.get("navega", false)):
		return "refugio" if t.garrison.size() < sim.garrison_cap(t) else "no"
	# Animal propio: el aldeano lo carnea (cursor de juntar alimento).
	if t.is_unit() and t.owner == local and t.def.get("animal", false):
		return "recolectar_alimento" if civil else "mover"
	if t.is_building() and t.owner == local:
		if civil and not t.built:
			return "construir"
		if civil and t.hp < t.hp_max:
			return "reparar"
		if civil and t.def.get("fuente", "") != "":
			return "recolectar_" + String(t.def["fuente"])
		for e in units:
			if e.fn == "civil" and e.carry > 0 and t.built and (t.def.get("deposito", []) as Array).has(e.carry_res):
				return "depositar"
		if sim.garrison_cap(t) > 0:
			return "refugio" if t.garrison.size() < sim.garrison_cap(t) else "no"
		if sim.muros.es_tramo(t, local) and units.any(func(e: SimEntity) -> bool: return sim.muros.puede_subir(e) or e.muro >= 0): # --- proceso/97 --- subir al adarve
			return "refugio"
	return "mover"
# --- fin cursores ---


# --- proceso/98 (segunda parte): el control con el hilo corriendo ---
## Con la simulación entre cuadros, el `_process` del control corre en cada cuadro. Con la
## simulación quieta calcula como siempre y guarda lo que calculó; con el hilo corriendo lee solo lo
## guardado. `al_publicar` (con la simulación quieta, justo antes de largar el lote) borra lo de
## antes y deja calculado lo que rodea al mouse: lo que hay en cada casilla, el cursor sobre cada
## blanco, dónde entra la obra que se coloca (con la misma `Sim.can_place` con la que la simulación
## acepta la orden) y el trazo del muro. Lo guardado es de la simulación que recibe el lote; el clic
## espera al hilo y vuelve a calcular el lugar con la simulación quieta (`_mouse_button`).
const PICK_DUDA := -3 # `pick` con el hilo corriendo y la casilla sin guardar: no se sabe
const NO_SE := Vector2i(-99999, -99999)
const CF_SUELO := 8 # casillas alrededor del mouse que quedan calculadas (lo que hay, el cursor)
const CF_LUGAR := 5 # casillas alrededor de la obra que se coloca
const CF_TRAZO := 2 # extremos alrededor del muro que se arrastra
var _cf_lugar := {} # Vector3i(x, y, hash del tipo) -> bool (can_place)
var _cf_pieza := {} # Vector3i(x, y, hash del tipo) -> bool (pieza propia debajo: reforzar)
var _cf_causa := {} # Vector2i -> causa del hueco
var _cf_tipo := {} # tipo -> {tam, costo, paga, granja, puerta}
var _cf_vecinos: Array = [] # vecinos de la granja (MundoColocacion.vecinos_granja)
var _cf_vecinos_ok := false
var _cf_suelo := {} # Vector2i -> lo que da `pick` en esa casilla (o -1)
var _cf_accion := {} # id -> cursor sobre ese blanco ("" si no está vivo)
var _cf_sel := {} # `_resumen` de lo elegido
var _cf_sel_clave := 0
var _cf_huellas: Array = [] # [x0, y0, x1, y1] (milésimas) de las huellas fantasma vigentes
var _cf_huellas_ok := false
var _cf_res: Variant = null # recursos del jugador (copia)
var _cursor_ultimo := ""
## Para medir (tools/fps_partida.gd --control_saltea=1): el `_process` se saltea con el hilo corriendo, como antes.
static var saltear_con_hilo := false
var fantasma_estado := "" # el color del fantasma: "ok" o "no" (las pruebas lo leen)
var cf_us := 0 # µs de `al_publicar` (para medir)


func _libre() -> bool:
	return SimHilo.libre()


## Con la simulación quieta (main._instantanea, después de publicar el lote): lo de antes se borra y
## queda calculado lo que rodea al mouse.
func al_publicar(_i: Instantanea) -> void:
	_cf_lugar.clear()
	_cf_pieza.clear()
	_cf_causa.clear()
	_cf_tipo.clear()
	_cf_suelo.clear()
	_cf_accion.clear()
	_cf_sel = {}
	_cf_sel_clave = 0
	_cf_res = null
	_cf_vecinos = []
	_cf_vecinos_ok = false
	_cf_huellas = []
	_cf_huellas_ok = false
	if not SimHilo.cruza or not enabled or sim == null or view == null or cam == null or not _libre():
		return
	var t0 := Time.get_ticks_usec()
	var m := mouse_pos()
	var g := cam.ground_at(m)
	var c := Vector2i(int(floor(g.x)), int(floor(g.z)))
	var s := _resumen()
	for dy in range(-CF_SUELO, CF_SUELO + 1):
		for dx in range(-CF_SUELO, CF_SUELO + 1):
			var tt := c + Vector2i(dx, dy)
			_cf_suelo[tt] = _suelo_vivo(tt)
	if s.get("base", "") == "unidades":
		for id: int in _cf_suelo.values():
			if id >= 0 and not _cf_accion.has(id):
				_accion(id, s)
		var r := Rect2(g.x - CF_SUELO - 1, g.z - CF_SUELO - 1, 2 * CF_SUELO + 2, 2 * CF_SUELO + 2)
		for v: Dictionary in view._unidades:
			var node: Node3D = v["node"]
			if not node.visible or v.has("afuera") or v.has("fuera") or not v.has("e"):
				continue
			var e: SimEntity = v["e"]
			if r.has_point(Vector2(node.position.x, node.position.z)) and not _cf_accion.has(e.id):
				_accion(e.id, s)
		if s["civil"] and cola != null:
			cola.huella_en(-1, -1) # (de paso olvida las vencidas o ya ocupadas)
			for h: Dictionary in cola.huellas:
				var tam: Array = sim.dp(local).edificios[h["type"]]["tam"]
				_cf_huellas.append([int(h["tx"]) * P, int(h["ty"]) * P, (int(h["tx"]) + int(tam[0])) * P, (int(h["ty"]) + int(tam[1])) * P])
			_cf_huellas_ok = true
	if mode == "place" and place_type != "":
		_al_publicar_obra(g)
	cf_us += Time.get_ticks_usec() - t0


func _al_publicar_obra(g: Vector3) -> void:
	var tp := _tipo(place_type)
	if tp.is_empty():
		return
	if String(tp["puerta"]) != "":
		_tipo(String(tp["puerta"]))
	_recursos()
	var tam: Array = tp["tam"]
	var tx := int(floor(g.x - tam[0] / 2.0 + 0.5))
	var ty := int(floor(g.z - tam[1] / 2.0 + 0.5))
	if tp["granja"]:
		_cf_vecinos = MundoColocacion.vecinos_granja(sim, local)
		_cf_vecinos_ok = true
	for dy in range(-CF_LUGAR, CF_LUGAR + 1):
		for dx in range(-CF_LUGAR, CF_LUGAR + 1):
			var p := Vector2i(tx + dx, ty + dy)
			if tp["granja"]: # de paso, los lugares junto a los vecinos que mira la granja
				p = MundoColocacion.pegar_granja_en(_cf_vecinos, int(tam[0]), int(tam[1]), p.x, p.y, func(x: int, y: int) -> int: return _lugar(place_type, x, y))
			_lugar(place_type, p.x, p.y)
	if _line_drag:
		for dy in range(-CF_TRAZO, CF_TRAZO + 1):
			for dx in range(-CF_TRAZO, CF_TRAZO + 1):
				plan_linea(trazo(Vector2i(tx + dx, ty + dy)))


func _resumen() -> Dictionary:
	var clave := hash([selection, local])
	if _libre():
		var s := _resumen_vivo()
		if SimHilo.cruza:
			if clave != _cf_sel_clave:
				_cf_accion.clear()
			_cf_sel = s
			_cf_sel_clave = clave
		return s
	return _cf_sel if clave == _cf_sel_clave else {}


## El cursor sobre el blanco `tid`: "" si no hay blanco vivo (el suelo), "?" si no se sabe.
func _accion(tid: int, s: Dictionary) -> String:
	if tid < 0:
		return ""
	if _libre():
		var t: SimEntity = sim.by_id.get(tid)
		var a := "" if t == null or not t.alive else _accion_blanco(t, s)
		if SimHilo.cruza:
			_cf_accion[tid] = a
		return a
	return String(_cf_accion.get(tid, "?"))


## ¿Hay una huella fantasma bajo `m`? (1 sí, 0 no, -1 no se sabe). Solo con aldeanos elegidos.
func _huella(m: Vector2, s: Dictionary) -> int:
	if not s.get("civil", false) or cola == null:
		return 0
	var gp := cam.ground_at(m)
	var x := int(gp.x * P)
	var y := int(gp.z * P)
	if _libre():
		return 0 if cola.huella_en(x, y).is_empty() else 1
	if not _cf_huellas_ok:
		return -1
	for r: Array in _cf_huellas:
		if x >= int(r[0]) and x < int(r[2]) and y >= int(r[1]) and y < int(r[3]):
			return 1
	return 0


## ¿Entra `tipo` en (x, y)? 1 sí, 0 no, -1 no se sabe (hilo corriendo, sin guardar). La misma
## `Sim.can_place` con la que la simulación acepta la orden.
func _lugar(tipo: String, x: int, y: int) -> int:
	var k := Vector3i(x, y, tipo.hash())
	if _libre():
		var ok := sim.can_place(tipo, x, y, local)
		if SimHilo.cruza:
			_cf_lugar[k] = ok
		return 1 if ok else 0
	if not _cf_lugar.has(k):
		return -1
	return 1 if _cf_lugar[k] else 0


## ¿Hay una pieza propia de muro debajo (el trazo la refuerza)? 1, 0 o -1 (no se sabe).
func _pieza(tipo: String, x: int, y: int) -> int:
	var k := Vector3i(x, y, tipo.hash())
	if _libre():
		var ok := sim._own_piece_under(tipo, x, y, local) != null
		if SimHilo.cruza:
			_cf_pieza[k] = ok
		return 1 if ok else 0
	if not _cf_pieza.has(k):
		return -1
	return 1 if _cf_pieza[k] else 0


## Por qué una casilla del trazo queda como hueco ("" si no se sabe).
func _causa(x: int, y: int) -> String:
	var k := Vector2i(x, y)
	if _libre():
		var c := MundoColocacion.causa_hueco(sim, x, y)
		if SimHilo.cruza:
			_cf_causa[k] = c
		return c
	return String(_cf_causa.get(k, ""))


## Lo que el fantasma y el trazo leen de un tipo de edificio, o {} si no se sabe.
func _tipo(tipo: String) -> Dictionary:
	if tipo == "":
		return {}
	if _libre():
		var dd := sim.dp(local)
		if not dd.edificios.has(tipo):
			return {}
		var def: Dictionary = dd.edificios[tipo]
		var costo := dd.cost_of(tipo, sim.players[local]["age"])
		var t := {"tam": def["tam"], "costo": costo, "paga": sim.can_afford(local, costo), "granja": MundoColocacion.es_granja(def),
			"puerta": MundoColocacion.tipo_puerta(sim, local, tipo)}
		if SimHilo.cruza:
			_cf_tipo[tipo] = t
		return t
	return _cf_tipo.get(tipo, {})


## Los recursos del jugador (copia), o null si no se sabe.
func _recursos() -> Variant:
	if _libre():
		var r: Dictionary = (sim.players[local]["res"] as Dictionary).duplicate()
		if SimHilo.cruza:
			_cf_res = r
		return r
	return _cf_res


## Dónde queda la obra con la granja pegada (NO_SE si no se sabe).
func _pegada(tipo: String, tx: int, ty: int, tp: Dictionary) -> Vector2i:
	if not tp["granja"]:
		return Vector2i(tx, ty)
	if _libre():
		return MundoColocacion.pegar_granja(sim, local, tipo, tx, ty)
	if not _cf_vecinos_ok:
		return NO_SE
	var tam: Array = tp["tam"]
	return MundoColocacion.pegar_granja_en(_cf_vecinos, int(tam[0]), int(tam[1]), tx, ty, func(x: int, y: int) -> int: return _lugar(tipo, x, y))
# --- fin proceso/98 (segunda parte) ---


func mouse_pos() -> Vector2:
	return mouse_override if mouse_override.x >= 0 else get_viewport().get_mouse_position()


func _over_hud(m: Vector2) -> bool:
	return hud != null and hud.blocks(m)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventMouseButton:
		_mouse_button(event as InputEventMouseButton)
	elif event is InputEventMouseMotion and _pressing:
		if (event as InputEventMouseMotion).position.distance_to(press_pos) > 6:
			dragging = true
	elif event is InputEventKey and event.pressed and not event.echo:
		_key(event as InputEventKey)


func _input(event: InputEvent) -> void:
	# --- fluidez 4 --- (suelta del Alt + clic: bengala con la intención de la rueda)
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT \
			and hud != null and hud.get("ordenes_capa") != null and not hud.ordenes_capa.rueda.is_empty():
		var r: Array = hud.ordenes_capa.cerrar_rueda(event.position)
		flare(r[0], r[1])
		get_viewport().set_input_as_handled()
		return
	# --- fin fluidez 4 ---
	# --- órdenes --- (suelta del clic derecho: orden, con rumbo si se arrastró)
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and rpressing:
		rpressing = false
		_right_click(rpress_pos, drag_rumbo(event.position))
		get_viewport().set_input_as_handled()
		return
	# --- fin órdenes ---
	# --- fluidez 2 --- La tecla de la puerta (Teclas «puerta_muro»; ronda 9: antes G, que abre la
	# Guía) mientras se arrastra el muro: la casilla bajo el cursor va de puerta.
	if _line_drag and event is InputEventKey and event.pressed and not event.echo and Teclas.es((event as InputEventKey).physical_keycode, "puerta_muro"):
		marcar_puerta()
		get_viewport().set_input_as_handled()
		return
	# --- fin fluidez 2 ---
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _line_drag:
		_finish_line()
		get_viewport().set_input_as_handled()
		return
	# La suelta del arrastre puede ocurrir sobre la interfaz.
	if event is InputEventMouseButton and not event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _pressing:
		_left_release(event.position)
		_pressing = false
		dragging = false
		get_viewport().set_input_as_handled()


func _mouse_button(mb: InputEventMouseButton) -> void:
	if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
		if mode == "place": # --- proceso/98 (segunda parte) --- el lugar, con la simulación quieta (el clic esperó al hilo)
			_fantasma(mouse_pos())
		if mode == "place" and sim.dp(local).edificios[place_type].get("linea", false):
			_line_drag = true
			_line_start = _ghost.get_meta("tile", Vector2i.ZERO)
			# --- fluidez 2 --- con Mayús, el trazo sigue desde el extremo del anterior
			_line_gate = Vector2i(-1, -1)
			_line_skip = Input.is_key_pressed(KEY_SHIFT) and _line_chain.x >= 0
			if _line_skip:
				_line_start = _line_chain
			# --- fin fluidez 2 ---
			return
		if mode == "place":
			_place()
			return
		if mode == "amove":
			var g := cam.ground_at(mb.position)
			# --- mundo ---
			if cola != null and Input.is_key_pressed(KEY_SHIFT):
				cola.orden_amove(_own_unit_ids(), g)
				view.add_marker(g, Palette.UI_BAD)
				return
			if cola != null:
				cola.limpiar(_own_unit_ids())
			# --- fin mundo ---
			sim.push_command({"t": "move", "player": local, "ids": _own_unit_ids(), "x": int(g.x * P), "y": int(g.z * P), "amove": true})
			view.add_marker(g, Palette.UI_BAD)
			_orden_ack("atacar") # --- proceso/113 ---
			if not Input.is_key_pressed(KEY_SHIFT):
				cancel_mode()
			return
		# --- órdenes ---
		if mode == "ground": # --- esport 1a --- atacar el suelo
			var gg := cam.ground_at(mb.position)
			var gids: Array = []
			for e in selected_entities():
				if e.owner == local and Sim.can_ground(e):
					gids.append(e.id)
			sim.push_command({"t": "suelo", "player": local, "ids": gids, "x": int(gg.x * P), "y": int(gg.z * P)})
			view.add_marker(gg, Palette.UI_BAD)
			_orden_ack("atacar") # --- proceso/113 ---
			if not Input.is_key_pressed(KEY_SHIFT):
				cancel_mode()
			return
		if mode == "patrol":
			# --- fluidez 5 --- con Mayús sigue en el modo y cada clic suma un punto a la ronda
			var gp := cam.ground_at(mb.position)
			var pc := {"t": "patrullar", "player": local, "ids": _own_unit_ids(), "x": int(gp.x * P), "y": int(gp.z * P)}
			if _pat_n > 0:
				pc["sumar"] = true
			sim.push_command(pc)
			_pat_n += 1
			view.add_marker(gp, Palette.UI_BAD)
			_orden_ack("atacar") # --- proceso/113 ---
			if not Input.is_key_pressed(KEY_SHIFT):
				cancel_mode()
			# --- fin fluidez 5 ---
			return
		if Input.is_key_pressed(KEY_ALT):
			# --- fluidez 4 --- Alt + clic: bengala automática; Alt + arrastrar: rueda de intención
			if hud != null and hud.get("ordenes_capa") != null:
				hud.ordenes_capa.abrir_rueda(mb.position, cam.ground_at(mb.position))
			else:
				flare(cam.ground_at(mb.position))
			# --- fin fluidez 4 ---
			return
		# --- fin órdenes ---
		_pressing = true
		dragging = false
		press_pos = mb.position
	elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
		if mode != "":
			cancel_mode()
			return
		# --- órdenes --- (con unidades, la orden sale al soltar: arrastrar elige el rumbo)
		if not _own_unit_ids().is_empty():
			rpressing = true
			rpress_pos = mb.position
			return
		# --- fin órdenes ---
		_right_click(mb.position)


func _left_release(pos: Vector2) -> void:
	var shift := Input.is_key_pressed(KEY_SHIFT)
	if dragging:
		_box_select(Rect2(press_pos, pos - press_pos).abs(), shift)
		return
	var id := pick(pos)
	# --- fluidez 5 --- Ctrl + clic: todos los de ese tipo en pantalla (con Mayús, se suman)
	if id >= 0 and Input.is_key_pressed(KEY_CTRL):
		var prev := selection.duplicate()
		_select_same_type_on_screen(id)
		var ce: SimEntity = sim.by_id.get(id)
		if shift and ce != null and ce.owner == local:
			for p in prev:
				if not selection.has(p):
					selection.append(p)
			_set_selection(selection.duplicate())
		_last_click_ms = 0
		return
	# --- fin fluidez 5 ---
	var now := Time.get_ticks_msec()
	if id >= 0 and id == _last_click_id and now - _last_click_ms < 350:
		# --- órdenes --- (doble clic en un edificio propio: todos los de su tipo en el mapa)
		var de: SimEntity = sim.by_id.get(id)
		if de != null and de.is_building() and de.owner == local:
			atajos.todos_del_tipo(de.type)
			_last_click_ms = 0
			return
		# --- fin órdenes ---
		_select_same_type_on_screen(id)
		_last_click_ms = 0
		return
	_last_click_id = id
	_last_click_ms = now
	if id < 0:
		if not shift:
			_set_selection([] as Array[int])
		return
	var e: SimEntity = sim.by_id[id]
	if shift and e.owner == local and not selection.is_empty():
		var ids := selection.duplicate()
		if ids.has(id):
			ids.erase(id)
		else:
			ids.append(id)
		_set_selection(ids)
	else:
		_set_selection([id] as Array[int])


func _box_select(r: Rect2, add: bool) -> void:
	var units: Array[int] = []
	var buildings: Array[int] = []
	for e in sim.actives:
		if e.owner != local or e.inside >= 0:
			continue
		var v: Dictionary = view.visuals.get(e.id, {})
		if v.is_empty():
			continue
		var wp: Vector3 = (v["node"] as Node3D).position + Vector3(0, 0.3, 0)
		if cam.cam.is_position_behind(wp):
			continue
		if r.grow(6).has_point(cam.cam.unproject_position(wp)):
			(units if e.is_unit() else buildings).append(e.id)
	var ids: Array[int] = units if not units.is_empty() else buildings
	if add:
		var merged := selection.duplicate()
		for id in ids:
			if not merged.has(id):
				merged.append(id)
		ids = merged
	_set_selection(ids)


func _select_same_type_on_screen(id: int) -> void:
	var src: SimEntity = sim.by_id.get(id)
	if src == null:
		return
	var size := get_viewport().get_visible_rect().size
	var ids: Array[int] = []
	for e in sim.actives:
		if e.owner != src.owner or e.type != src.type:
			continue
		var wp := WorldView.to_world(e.x, e.y)
		if cam.cam.is_position_behind(wp):
			continue
		var sp := cam.cam.unproject_position(wp)
		if Rect2(Vector2.ZERO, size).has_point(sp):
			ids.append(e.id)
	if src.owner != local:
		ids = [id] as Array[int]
	_set_selection(ids)


# --- órdenes ---
## Rumbo (0..15) del arrastre del clic derecho, o -1 si fue un clic corto. Se calcula con la
## misma tabla de enteros que la simulación (SimGroups.heading), así la orden llega cerrada.
func drag_rumbo(pos: Vector2) -> int:
	if pos.distance_to(rpress_pos) < float(Atajos.cfg().get("arrastre_rumbo_px", 24)):
		return -1
	var a := cam.ground_at(rpress_pos)
	var b := cam.ground_at(pos)
	var dx := int((b.x - a.x) * P)
	var dy := int((b.z - a.z) * P)
	if dx == 0 and dy == 0:
		return -1
	return SimGroups.heading(dx, dy)


## Bengala (Alt + clic en el mapa o el minimapa): atacá o defendé acá. Solo con aliados.
func flare(g: Vector3, tipo: String = "") -> void: # --- fluidez 4 --- (tipo: intención de la rueda)
	var ally := false
	for p in sim.players:
		ally = ally or (p["id"] != local and not sim.enemies(local, p["id"]) and not p["defeated"])
	if not ally:
		hud_notify("Las bengalas son para avisarle a un aliado", "info")
		return
	var cmd := {"t": "bengala", "player": local, "x": int(g.x * P), "y": int(g.z * P)}
	if tipo != "": # --- fluidez 4 ---
		cmd["tipo"] = tipo
	sim.push_command(cmd)
# --- fin órdenes ---


func _right_click(pos: Vector2, rumbo: int = -1) -> void:
	var sel := selected_entities()
	if sel.is_empty() or sel[0].owner != local:
		Respuesta.error(self)  # --- fluidez 3 ---
		return
	var g := cam.ground_at(pos)
	var target := pick(pos, true)
	var ids := _own_unit_ids()
	if not ids.is_empty():
		var t: SimEntity = sim.by_id.get(target)
		# --- proceso/113 --- la orden suena según lo que hace (la misma regla que el cursor); la que no
		# puede hacer nada (ariete contra gente, refugio lleno) suena como error
		var accion := "mover" if t == null else _accion_blanco(t, _resumen_vivo())
		if accion == "no":
			Respuesta.error(self)
		else:
			_orden_ack(accion)
		# --- fluidez 2 --- clic derecho de los aldeanos en una huella fantasma: reconstruir
		if t == null and cola != null and _has_villager():
			var h: Dictionary = cola.huella_en(int(g.x * P), int(g.z * P))
			if not h.is_empty():
				var civiles := ids.filter(func(id: int) -> bool: return (sim.by_id[id] as SimEntity).fn == "civil")
				var why: String = cola.reconstruir(civiles, h, Input.is_key_pressed(KEY_SHIFT))
				if why != "":
					hud_notify(why)
				else:
					view.add_marker(g, Palette.UI_ACCENT)
				return
		# --- fin fluidez 2 ---
		if _comercio_orden(ids, t, g): # --- comercio ---
			return
		# --- mundo ---
		if cola != null and cola.orden_derecha(ids, t, g, Input.is_key_pressed(KEY_SHIFT)):
			view.add_marker(g, Color(Palette.UI_GOOD, 0.6))
			return
		# --- fin mundo ---
		# Alt + clic derecho: suelto, sin formación (cada uno a su velocidad: para retirarse).
		var loose := Input.is_key_pressed(KEY_ALT)
		# Un animal propio (llama, cabra…) no es un aliado más: el aldeano lo carnea (la simulación ya lo hace).
		var own_animal: bool = t != null and t.is_unit() and t.owner == local and t.def.get("animal", false)
		# --- fluidez 5 --- clic derecho en una unidad propia que no está elegida: escoltarla
		if t != null and t.id not in ids and t.is_unit() and t.owner == local and not own_animal:
			# la canoa con lugar (subir) y la reparación de los aldeanos siguen siendo «target»
			if sim.garrison_cap(t) > 0 or (_has_villager() and sim.can_repair_unit(local, t)):
				sim.push_command({"t": "target", "player": local, "ids": ids, "target": t.id, "suelto": loose})
				view.add_marker(WorldView.to_world(t.x, t.y), Palette.UI_ACCENT)
				return
			if cola != null:
				cola.limpiar(ids)
			sim.push_command({"t": "escoltar", "player": local, "ids": ids, "target": t.id})
			view.add_marker(WorldView.to_world(t.x, t.y), Palette.UI_GOOD)
			Respuesta.blanco(self, t, Palette.UI_GOOD)
			return
		# --- fin fluidez 5 ---
		if t != null and t.id not in ids and (not (t.is_unit() and t.owner == local) or own_animal):
			sim.push_command({"t": "target", "player": local, "ids": ids, "target": t.id, "suelto": loose})
			var col := Palette.UI_BAD if t.owner >= 0 and t.owner != local else Palette.UI_ACCENT
			view.add_marker(WorldView.to_world(t.x, t.y), col)
			Respuesta.blanco(self, t, col)  # --- fluidez 3 ---
			# --- proceso/111 (C-147 a) --- el camino enemigo es plano y se camina: avisar que se lo rompe
			if t.is_building() and t.def.get("camino", false) and sim.hostile(local, t):
				hud_notify("Rompiendo el camino enemigo: un tramo dañado a la mitad ya le corta el paso rápido")
		else:
			sim.push_command({"t": "move", "player": local, "ids": ids, "x": int(g.x * P), "y": int(g.z * P), "suelto": loose, "form": formacion, "rumbo": rumbo}) # --- órdenes ---
			view.add_marker(g, Palette.UI_BAD if loose else Palette.UI_GOOD)
		return
	# --- comercio --- mercado propio + Mayús + clic derecho: punto de paso de sus comerciantes
	if Input.is_key_pressed(KEY_SHIFT) and sel[0].is_building() and sel[0].def.get("mercado", false):
		var de := []
		for u in sim.owned(local):
			if u.alive and u.is_unit() and u.order == SimEntity.Order.TRADE and u.trade_home == sel[0].id:
				de.append(u.id)
		if not de.is_empty():
			sim.push_command({"t": "ruta_paso", "player": local, "ids": de, "x": int(g.x * P), "y": int(g.z * P)})
			view.add_marker(g, Palette.WEALTH)
			return
	# Edificios: punto de reunión.
	for e in sel:
		if e.is_building() and e.def.has("produce"):
			sim.push_command({"t": "rally", "player": local, "building": e.id, "x": int(g.x * P), "y": int(g.z * P), "target": target})
	view.add_marker(g, Palette.UI_ACCENT)


# --- comercio --- (proceso/33-comercio, §3) órdenes de ruta de los comerciantes
var ruta_paso := Vector2i(-1, -1) # punto de paso marcado con Mayús antes de elegir el mercado


## Solo comerciantes seleccionados: clic derecho en un mercado (neutral, aliado o propio) abre
## la ruta (con el punto de paso marcado antes, si hay); Mayús + clic derecho en el suelo pone el
## punto de paso (a los que ya tienen ruta, y queda para la próxima orden).
func _comercio_orden(ids: Array, t: SimEntity, g: Vector3) -> bool:
	for id in ids:
		if not (sim.by_id[id] as SimEntity).def.get("comerciante", false):
			return false
	if t != null and sim.comercio.dest_kind(local, t) != "":
		var c := {"t": "ruta", "player": local, "ids": ids, "mercado": t.id}
		if ruta_paso.x >= 0:
			c["x"] = ruta_paso.x
			c["y"] = ruta_paso.y
		sim.push_command(c)
		ruta_paso = Vector2i(-1, -1)
		view.add_marker(WorldView.to_world(t.x, t.y), Palette.WEALTH)
		Respuesta.blanco(self, t, Palette.WEALTH)
		return true
	if Input.is_key_pressed(KEY_SHIFT) and t == null:
		ruta_paso = Vector2i(int(g.x * P), int(g.z * P))
		sim.push_command({"t": "ruta_paso", "player": local, "ids": ids, "x": ruta_paso.x, "y": ruta_paso.y})
		view.add_marker(g, Palette.WEALTH)
		return true
	return false
# --- fin comercio ---


## Sonido corto del pueblo al dar una orden a las tropas (data/audio.json; con su propio límite).
## --- proceso/113 --- `accion`: la capa de foley de la orden (mover, atacar, recolectar_…, construir,
## reparar, refugio, depositar; data/respuesta.json → sonido.accion), debajo del instrumento.
func _orden_ack(accion := "") -> void:
	if hud != null and hud.main.get("audio") != null:
		Respuesta.orden(self, accion)  # --- fluidez 3 ---


## --- proceso/97 --- La obra de campo de este pueblo si hay infantería de a pie elegida ("" si no).
func _obra_campo() -> String:
	var ing: Dictionary = sim.data.reglas.get("ingenieros", {})
	var obra := String(sim.dp(local).civ.get("obra_campo", ing.get("obra", "")))
	if obra == "" or not sim.dp(local).edificios.has(obra) or int(sim.players[local]["age"]) < int(sim.dp(local).edificios[obra].get("edad_min", 1)):
		return ""
	for e in selected_entities():
		if e.owner == local and sim.muros.ingeniero(e):
			return obra
	return ""


func _place() -> void:
	var tile: Vector2i = _ghost.get_meta("tile", Vector2i(-1, -1))
	var cost := sim.dp(local).cost_of(place_type, sim.players[local]["age"])
	if not sim.can_place(place_type, tile.x, tile.y, local):
		Respuesta.error(self)  # --- fluidez 3 ---
		hud_notify(MundoColocacion.motivo(sim, local, place_type, tile.x, tile.y)) # --- mundo ---
		return
	if not sim.can_afford(local, cost):
		hud_notify(missing_text(cost)) # --- grilla ---
		cancel_mode()
		return
	var ids := []
	# --- proceso/97 (B2) --- la obra de campo la arman los soldados de a pie elegidos
	if sim.dp(local).edificios[place_type].get("obra_campo", false):
		for e in selected_entities():
			if e.owner == local and sim.muros.ingeniero(e):
				ids.append(e.id)
		sim.push_command({"t": "armar", "player": local, "ids": ids, "tx": tile.x, "ty": tile.y})
		view.add_marker(_ghost.position, Palette.UI_ACCENT)
		cancel_mode()
		return
	for e in selected_entities():
		if e.owner == local and e.fn == "civil":
			ids.append(e.id)
	# --- fluidez 2 --- con Mayús, los cimientos se levantan en el orden en que se pusieron
	if cola != null:
		cola.colocar(ids, place_type, tile.x, tile.y, Input.is_key_pressed(KEY_SHIFT))
	else:
		sim.push_command({"t": "build", "player": local, "ids": ids, "type": place_type, "tx": tile.x, "ty": tile.y})
	# --- fin fluidez 2 ---
	view.add_marker(_ghost.position, Palette.UI_ACCENT)
	Respuesta.cimiento(self, _ghost.position, place_type)  # --- fluidez 3 ---
	if not Input.is_key_pressed(KEY_SHIFT) or sim.dp(local).is_hito(place_type):
		cancel_mode()
		submenu = Grilla.RAIZ # --- grilla --- (colocado el edificio, la grilla vuelve a la raíz)


## --- construcción como AoE4 --- (proceso/80) Para las capturas (--planeadas=N): pone N obras de
## `tipo` con Mayús en lugares libres alrededor de (cx, cy), como si el jugador las encolara, con los
## aldeanos seleccionados. Paga lo que falte. Devuelve cuántas puso.
func planear_para_captura(tipo: String, n: int, cx: int, cy: int) -> int:
	var dd := sim.dp(local)
	if not dd.edificios.has(tipo) or cola == null:
		return 0
	var ids := []
	for e in selected_entities():
		if e.owner == local and e.fn == "civil":
			ids.append(e.id)
	var tam: Array = dd.edificios[tipo]["tam"]
	var puestas := 0
	var usadas: Array[Rect2i] = []
	for r in range(3, 14):
		for k in 16:
			if puestas >= n:
				return puestas
			var v := Vector2(r, 0).rotated(TAU * k / 16.0)
			var t := Vector2i(cx + int(v.x), cy + int(v.y))
			var rr := Rect2i(t, Vector2i(int(tam[0]) + 1, int(tam[1]) + 1))
			if usadas.any(func(u: Rect2i) -> bool: return u.intersects(rr)) or not sim.can_place(tipo, t.x, t.y, local):
				continue
			var cost := dd.cost_of(tipo, sim.players[local]["age"])
			for c in cost:
				sim.players[local]["res"][c] = int(sim.players[local]["res"].get(c, 0)) + int(cost[c])
			cola.colocar(ids, tipo, t.x, t.y, puestas > 0)
			usadas.append(rr)
			puestas += 1
	return puestas


func _key(k: InputEventKey) -> void:
	var code := k.physical_keycode
	if code == KEY_ESCAPE:
		if mode != "":
			cancel_mode()
		elif submenu != Grilla.RAIZ and (grilla_aldeano() or submenu == INVESTIGAR or submenu == ESCUELA or submenu == HERRERIA): # --- grilla --- (--- ronda 6 ---, ronda 7)
			open_submenu(Grilla.RAIZ)
		elif not selection.is_empty():
			_set_selection([] as Array[int])
		elif hud != null:
			hud.toggle_menu()
		get_viewport().set_input_as_handled()
		return
	# --- veterano ronda 4 --- las teclas salen de Teclas (Opciones → Teclas): grupos 0…9,
	# marcadores, ociosos, ejército, centros y la grilla se pueden reasignar.
	var acc := Teclas.accion(code)
	if acc.begins_with("grupo_"):
		var n := int(acc.trim_prefix("grupo_"))
		# Alt + número vuelve a un marcador y Ctrl + Alt + número lo guarda (proceso/24, 4k):
		# Ctrl + número sigue siendo de los grupos de control.
		if k.alt_pressed:
			if n >= 1 and n <= int(Atajos.cfg().get("marcadores", 8)):
				atajos.marca(n, k.ctrl_pressed)
				get_viewport().set_input_as_handled()
			return
		_grupo(n, k.ctrl_pressed, k.shift_pressed)
		return
	if acc.begins_with("marcador_"):
		atajos.marca(int(acc.trim_prefix("marcador_")), k.ctrl_pressed)
		get_viewport().set_input_as_handled()
		return
	match acc:
		"ocioso_aldeano":
			atajos.ocioso(false, k.shift_pressed or k.ctrl_pressed)
			return
		"ocioso_militar":
			atajos.ocioso(true, k.shift_pressed or k.ctrl_pressed)
			return
		"ejercito":
			atajos.todos_militares()
			return
		"del_tipo":
			atajos.todos_del_tipo()
			return
		"produccion":
			if seleccion_mixta(): # --- ronda 6 --- Tab con aldeanos y tropas: la otra grilla
				cambiar_grilla_mixta()
			else:
				atajos.recorrer_produccion()
			get_viewport().set_input_as_handled()
			return
		"ir_aviso", "avisos_atras":
			# --- avisos --- (Espacio: último ataque o suceso con lugar; Inicio: recorre los anteriores)
			# --- proceso/126 --- Espacio dos veces seguidas (teclas.doble_toque_ms): el último aviso,
			# sea del tipo que sea; con suavizado, la cámara vuela corto en vez de saltar.
			if hud != null and hud.get("avisos") != null:
				var ahora := Time.get_ticks_msec()
				var doble := acc == "ir_aviso" and ahora - _aviso_ms < int(Teclas.cfg().get("doble_toque_ms", 350))
				_aviso_ms = -100000 if doble else (ahora if acc == "ir_aviso" else -100000)
				var at: Variant = hud.avisos.saltar_ultimo() if doble else hud.avisos.saltar(acc == "avisos_atras")
				if at is Vector3:
					cam.ir_a(at)
					Respuesta.pulso(self, at)  # --- fluidez 3 ---
				else:
					hud_notify("No hay avisos con lugar para ir", "info")
			return
		"centro":
			atajos.recorrer_centros(k.shift_pressed)
			return
		"seguir_camara": # --- proceso/126 --- la cámara sigue lo elegido (otra vez, o mover la cámara: suelta)
			alternar_seguir()
			get_viewport().set_input_as_handled()
			return
		# --- veterano ronda 5 --- atajos globales: campana, todos los aldeanos y la producción
		"campana":
			atajos.campana()
			get_viewport().set_input_as_handled()
			return
		"todos_aldeanos":
			atajos.todos_aldeanos()
			return
		"produccion_todos":
			atajos.todos_produccion()
			get_viewport().set_input_as_handled()
			return
		# --- fin veterano ronda 5 ---
		"borrar":
			var ids := []
			for e in selected_entities():
				if e.owner == local:
					ids.append(e.id)
			sim.push_command({"t": "delete", "player": local, "ids": ids})
			return
	if acc.begins_with("grilla_"):
		var slot := int(acc.trim_prefix("grilla_"))
		var cmd := cmd_at(commands(), slot) # lo mismo que dibuja la grilla (hud.gd)
		if not cmd.is_empty():
			run_command(cmd)
		return
	# --- fin veterano ronda 4 ---


# --- veterano ronda 4 ---
## Grupo de control `n` (0…9): Ctrl asigna, Mayús suma, solo elige (dos toques: centra).
## Con grupos exclusivos (Opciones → Teclas, como AoE4) asignar o sumar saca a esas unidades
## de los otros grupos.
func _grupo(n: int, asignar: bool, sumar: bool) -> void:
	if asignar or (sumar and not selection.is_empty()):
		var merged: Array = [] if asignar else groups.get(n, []).duplicate()
		for id in selection:
			if not merged.has(id):
				merged.append(id)
		groups[n] = merged
		var sacadas := 0
		if Teclas.grupos_exclusivos:
			for g in groups.keys():
				if g == n:
					continue
				var resto: Array = (groups[g] as Array).filter(func(id: int) -> bool: return not merged.has(id))
				sacadas += (groups[g] as Array).size() - resto.size()
				groups[g] = resto
		var extra := " (salen de otro grupo)" if sacadas > 0 else ""
		hud_notify(("Grupo %d asignado" % n if asignar else "Grupo %d: %d unidades" % [n, merged.size()]) + extra, "info")
		return
	if groups.has(n):
		var ids: Array[int] = []
		for id in groups[n]:
			if sim.by_id.has(id):
				ids.append(id)
		_set_selection(ids)
		var now := Time.get_ticks_msec()
		if _last_group_key == n and now - _last_group_ms < 350:
			center_on_selection()
		_last_group_key = n
		_last_group_ms = now
# --- fin veterano ronda 4 ---


# --- veterano ronda 4 ---
## Tecla de la casilla `slot` de la grilla tal como está asignada (Opciones → Teclas).
static func etiqueta(slot: int) -> String:
	return Teclas.texto("grilla_%d" % slot)
# --- fin veterano ronda 4 ---


func _select_idle_villager() -> void:
	var idle: Array[SimEntity] = []
	for e in sim.actives:
		if e.owner == local and e.fn == "civil" and e.order == O.IDLE:
			idle.append(e)
	if idle.is_empty():
		hud_notify("No hay aldeanos inactivos", "info")
		return
	_idle_cycle = (_idle_cycle + 1) % idle.size()
	_set_selection([idle[_idle_cycle].id] as Array[int])
	center_on_selection()


# --- proceso/126 --- La cámara sigue lo elegido mientras haya algo vivo y visible de eso.
func alternar_seguir() -> void:
	if cam.seguir_a.is_valid():
		cam.seguir_a = Callable()
		hud_notify("La cámara deja de seguir", "info")
		return
	var ids := selection.duplicate()
	if ids.is_empty():
		hud_notify("Elegí algo para que la cámara lo siga", "info")
		return
	cam.seguir_a = func() -> Variant:
		var c := Vector3.ZERO
		var n := 0
		for id: int in ids:
			var v: Dictionary = view.visuals.get(id, {})
			if v.is_empty() or not (v["node"] as Node3D).visible:
				continue
			c += (v["node"] as Node3D).position
			n += 1
		return c / n if n > 0 else null
	hud_notify("La cámara sigue lo elegido (%s otra vez para soltarla)" % Teclas.texto("seguir_camara"), "info")


func center_on_selection() -> void:
	var sel := selected_entities()
	if sel.is_empty():
		return
	var c := Vector3.ZERO
	for e in sel:
		c += WorldView.to_world(e.x, e.y)
	cam.look_at_point(c / sel.size())
	Respuesta.pulso(self, c / sel.size())  # --- fluidez 3 ---


func select_ids(ids: Array[int]) -> void:
	_set_selection(ids)


## Texto de efectos generado desde los datos: los números no se escriben a mano (D-008).
## --- aprender --- Nombre común de un edificio o una unidad (la capa sin civilización: "Casa",
## "Leñera", "Aldeano"), para la grilla con nombres; vacío si el propio ya es ese o no hay común
## (los edificios propios de una civ). Jugador nuevo, ronda 3. Los almacenes, por lo que reciben
## (proceso/24, 4m: el tapyi guaraní es "Granero y leñera", no "Leñera"): Grilla.comun.
func common_name(type: String) -> String:
	return Grilla.comun(sim.data, sim.dp(local), type)


func effects_text(efectos: Array) -> String:
	var parts: Array[String] = []
	for ef: Dictionary in efectos:
		match ef["tipo"]:
			"tasa":
				parts.append("+%d%% de recolección de %s" % [ef["pct"], RES_LABEL.get(ef["recurso"], ef["recurso"])])
			"carga":
				parts.append("+%d de carga por viaje" % ef["n"])
			"ataque":
				parts.append("+%d de ataque %s" % [ef["n"], functions_text(ef.get("funciones", []))])
			"armadura":
				var contra: String = {"cuerpo": " contra cuerpo a cuerpo", "distancia": " contra distancia"}.get(ef.get("contra", ""), "")
				var who := functions_text(ef.get("funciones", []))
				if contra != "" and who == "militar":
					who = "de toda la tropa"
				parts.append("+%d de armadura %s%s" % [ef["n"], who, contra])
			"vida_pct":
				if ef.has("lineas"):
					parts.append("+%d%% de vida de %s" % [ef["pct"], lines_text(ef["lineas"])])
				elif ef.get("funciones", []) == ["civil"]:
					parts.append("+%d%% de vida de los aldeanos" % ef["pct"]) # --- paso 3 ---
				else:
					parts.append("+%d%% de vida militar" % ef["pct"])
			"ataque_pct":
				parts.append("+%d%% de ataque de %s" % [ef["pct"], lines_text(ef["lineas"])])
			"velocidad_pct":
				if ef.has("tipos"): # --- proceso/111 --- por tipo (la Remonta)
					var nombres: Array = []
					for ty in ef["tipos"]:
						nombres.append(String(sim.dp(local).unidades.get(ty, {}).get("nombre", ty)).to_lower())
					parts.append("+%d%% de velocidad de %s" % [ef["pct"], " y ".join(nombres)])
				elif ef.get("funciones", []) == ["civil"]:
					parts.append("+%d%% de velocidad de los aldeanos" % ef["pct"]) # --- paso 3 ---
				else:
					parts.append("+%d%% de velocidad militar" % ef["pct"])
			# --- paso 3 --- escuela de la IV
			"asedio_pct":
				parts.append("+%d%% de ataque del asedio contra edificios" % ef["pct"])
			"asedio_reparable":
				parts.append("Los aldeanos reparan el asedio en el campo")
			"costo_tec_pct":
				parts.append("−%d%% de costo de las mejoras de la edad %s" % [ef["pct"], Sim._roman(ef["edad_min"])])
			"edificio_vida_pct":
				parts.append("+%d%% de vida de los edificios" % ef["pct"])
			"edificio_ataque":
				parts.append("+%d de ataque de centros, torres e hitos" % ef["n"])
			"edificio_alcance":
				parts.append("+%.1f casillas de alcance de los edificios" % (ef["n"] / 1000.0))
			# --- paso 4 ---
			"edificio_flechas":
				parts.append("+%d %s por andanada de %s" % [ef["n"], "flecha" if int(ef["n"]) == 1 else "flechas", "las fortalezas" if ef.has("tipos") else "centros, torres, fortalezas e hitos"])
			"reparacion_pct":
				parts.append("+%d%% de velocidad de reparación" % ef["pct"])
			# --- fin paso 4 ---
			# --- paso 6 --- saberes propios
			"habilita":
				# --- proceso/97 --- solo lo que tiene este pueblo (Ingeniería de asedio: el ariete o el mantelete)
				var hab: Array = (ef.get("edificios", []) as Array).filter(func(t: String) -> bool: return sim.dp(local).edificios.has(t) and (not sim.dp(local).edificios[t].has("se_arma") or sim.muros.obra_de_civ(local) == t))
				parts.append("Permite construir: %s" % ", ".join(hab.map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t)))))
			"relevo_pct":
				parts.append("El relevo cura %d%% más" % ef["pct"])
			"arreo_extra":
				parts.append("+%d %s arreada por minuto" % [ef["n"], "cabeza" if int(ef["n"]) == 1 else "cabezas"])
			"corral_pct":
				parts.append("+%d%% de cabezas por corral" % ef["pct"])
			"renta":
				parts.append("+%d de %s por minuto por cada %s" % [ef["por_min"], RES_LABEL.get(ef["recurso"], ef["recurso"]), ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t))))])
			"mercado_venta_pct":
				parts.append("+%d%% de riqueza por lo que se vende en el mercado" % ef["pct"])
			"costo_unidad_pct":
				parts.append("%d%% de costo de %s" % [ef["pct"], ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).unidades.get(t, {}).get("nombre", t))))])
			"cantidad_pct":
				parts.append("+%d%% de duración de las rozas" % ef["pct"])
			"velocidad_vado_pct":
				parts.append("+%d%% de velocidad en los vados" % ef["pct"])
			"carga_rio":
				parts.append("+%d de carga a %d casillas del agua" % [ef["n"], ef.get("radio", 2)])
			"regen_monte":
				parts.append("La tropa junto al monte sana %d de vida por segundo fuera de combate" % ef["n"])
			"obra_pct":
				parts.append("%d%% de tiempo de obra de %s" % [ef["pct"], ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t))))])
			"costo_edificio_pct":
				parts.append("%d%% de %s de %s" % [ef["pct"], RES_LABEL.get(ef.get("recurso", ""), "costo"), ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t))))])
			# --- proceso/87 --- hitos únicos
			"motor_pct":
				parts.append("+%d%% de lo que rinde el motor propio" % ef["pct"])
			"comercio_pct":
				parts.append("+%d%% de lo que rinde el comercio" % ef["pct"])
			"entrena_tipo_pct":
				parts.append("%s entrenan %d%% más rápido" % [", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t)))), ef["pct"]])
			"acogida_pct":
				parts.append("La acogida cuesta %d%% %s" % [absi(int(ef["pct"])), "menos" if int(ef["pct"]) < 0 else "más"])
			"saqueo_pct":
				parts.append("+%d%% de lo que rinde el saqueo de edificios" % ef["pct"])
			"potiro_extra":
				parts.append("+%d%% de obra por constructor (potirõ)" % ef["n"])
			"alcance":
				parts.append("+%.0f %s de alcance de %s" % [ef["n"] / 1000.0, "casilla" if int(ef["n"]) == 1000 else "casillas", ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).unidades.get(t, {}).get("nombre", t))))])
			"armadura_rio":
				parts.append("+%d de armadura %s a %d casillas del agua" % [ef["n"], functions_text(ef.get("funciones", [])), ef.get("radio", 2)])
			"emboscada_pct":
				parts.append("+%d%% de daño de la emboscada" % ef["pct"])
			# --- paso 6, par 2 --- Etiopía y Palmares
			"renta_pct":
				parts.append("+%d%% de renta de %s" % [ef["pct"], ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t))))])
			"altura_pct":
				parts.append("+%d%% de defensa en altura" % ef["pct"])
			"ataque_ruta_pct":
				parts.append("+%d%% de ataque a la pólvora mientras haya un mercado propio en pie" % ef["pct"])
			"oficios_pct":
				parts.append("+%d%% de riqueza de los oficios" % ef["pct"])
			"espinas_pct":
				parts.append("+%d%% de daño de las espinas de las cercas" % ef["pct"])
			"esquiva_pct":
				parts.append("-%d%% de daño de la distancia mientras se mueven (%s)" % [ef["pct"], ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).unidades.get(t, {}).get("nombre", t))))])
			"kilombo":
				parts.append("De cada %d que llegan por la fama, 1 entra como %s" % [ef["cada"], String(sim.dp(local).unidades.get(ef["unidad"], {}).get("nombre", ef["unidad"]))])
			"vision_edificio":
				parts.append("+%d casillas de visión de %s" % [int(ef["n"]) / 1000, ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t))))])
			# --- paso 6, par 3 --- Tawantinsuyu y Ayutthaya
			"camino_pct":
				parts.append("+%d%% de velocidad en los caminos" % ef["pct"])
			"suai_pct":
				parts.append("+%d%% de riqueza del suai" % ef["pct"])
			"regen_tropa":
				parts.append("La tropa sana %d de vida por segundo tras %d s sin pelear" % [ef["n"], int(ef.get("espera_ms", 0)) / 1000])
			"trepanacion":
				parts.append("%d%% de %s que caen a golpes a %d casillas de %s no mueren: vuelven con el %d%% de la vida" % [ef["pct"], ", ".join((ef["tipos"] as Array).map(func(t: String) -> String: return String(sim.dp(local).unidades.get(t, {}).get("nombre", t)))), ef["radio"], ", ".join((ef["edificios"] as Array).map(func(t: String) -> String: return String(sim.dp(local).edificios.get(t, {}).get("nombre", t)))), ef["vida_pct"]])
			# --- fin paso 6 ---
	return " · ".join(parts)


## --- ronda 8 --- Qué hito pide la maravilla (la vía guaraní) o cuál la impide (el Pacto de
## Cucaú), y si ya está hecho: el veterano llegó a la IV sin saberlo (proceso/22-testers/ronda-8).
func wonder_hito_text(def: Dictionary) -> String:
	var dd := sim.dp(local)
	if def.has("requiere_hito"):
		var h: String = def["requiere_hito"]
		var n: String = dd.edificios.get(h, {}).get("nombre", h)
		return "Pide el hito %s: hay que haberlo elegido al subir de edad. %s" % [n, "Ya lo tenés." if sim.has_done_hito(local, h) else "Todavía no lo levantaste."]
	if def.has("impide_hito"):
		var h: String = def["impide_hito"]
		var n: String = dd.edificios.get(h, {}).get("nombre", h)
		return "Con el hito %s no se puede levantar. %s" % [n, "Lo levantaste: esta maravilla quedó cerrada." if sim.has_done_hito(local, h) else "No lo levantaste: sigue abierta."]
	return ""


## --- paso 7 --- Qué da la maravilla mientras está en pie y cómo gana (docs/diseno/27, §4.1), con
## los números de los datos (data/civs → edificios.maravilla.efectos_maravilla; reglas.maravilla).
func wonder_text(def: Dictionary) -> String:
	var parts: Array[String] = []
	for ef: Dictionary in def.get("efectos_maravilla", []):
		match String(ef["tipo"]):
			"inundacion":
				parts.append("Cuando entran %d o más soldados enemigos al llano junto al agua (a %d casillas), se inunda: andan %d%% más lento durante %d s, una vez cada %d minutos" % [ef["enemigos_min"], ef["radio"], ef["frenado_pct"], int(ef["dura_ms"]) / 1000, int(ef["cada_ms"]) / 60000])
			"sitios_protegidos":
				parts.append("Sin enemigos a %d casillas, los rivales no pueden tomar los sitios sagrados a %d casillas" % [ef["libre_radio"], ef["radio"]])
			"obra_colectiva":
				parts.append("El potirõ suma +%d%% más por cada constructor" % ef["pct_por_constructor"])
			"sigilo_monte":
				parts.append("La tropa escondida en el monte se ve desde el %d%% de la distancia" % ef["deteccion_pct"])
			"renta_pct":
				parts.append("+%d%% de renta de los gult de todo el mapa" % ef["pct"])
			"corte_fija":
				parts.append("La corte deja de mudarse")
			"fama_sin_tope":
				parts.append("La fama no se pierde por el tope")
			"acogida_pct":
				parts.append("La acogida cuesta el %d%%" % ef["pct"])
			"crecida":
				parts.append("El agua baja a %d casillas de la capital frena %d%% a la tropa enemiga, salvo a %d casillas de una torre o un fuerte suyo" % [ef["radio"], ef["frenado_pct"], ef["torre_radio"]])
	var mins := int(sim.data.reglas.get("maravilla", {}).get("victoria_ms", 0)) / 60000
	var win := "Victoria: si sigue en pie %d minutos después de terminada, gana su pueblo; si cae, la cuenta se pierde." % mins
	if def.has("sitiada"):
		win = "Victoria: si sigue en pie %d minutos, gana. No cae: con tropa enemiga a %d casillas, la cuenta vuelve a empezar." % [mins, int(def["sitiada"].get("radio", 3))]
	if sim._opts.get("maravilla_sin_victoria", false):
		win = "En esta partida la maravilla no gana (opciones de partida)."
	return ("Mientras está en pie: " + "; ".join(parts) + ".\n" if not parts.is_empty() else "") + win


## --- paso 4 --- Efectos de un hito que lleva a `dest_age`: los de combate de los hitos
## militares de la III y la IV valen en su aura (C-76 a; reglas.aura_hito.militar).
func hito_effects_text(def: Dictionary, dest_age: int) -> String:
	var efs: Array = def.get("efectos", [])
	if not sim.hito_combat_in_aura(def, dest_age):
		return effects_text(efs)
	var glob: Array = []
	var aura: Array = []
	for ef: Dictionary in efs:
		(aura if String(ef["tipo"]) in Sim.AURA_TYPES else glob).append(ef)
	var parts: Array[String] = []
	if not glob.is_empty():
		parts.append(effects_text(glob))
	if not aura.is_empty():
		var r := int(sim.data.reglas.get("aura_hito", {}).get("militar", {}).get("radio", 0))
		parts.append("A %d casillas del hito o menos: %s" % [r / 1000, effects_text(aura)])
	return " · ".join(parts)


## --- proceso/87 --- Qué plan abre cada hito (su `estrategia` en los datos).
const ESTRATEGIAS := {"economia": "crecer (economía)", "militar": "atacar (guerra)", "defensa": "aguantar (defensa)", "mapa": "moverse por el mapa"}


## --- proceso/87 --- El papel del hito como edificio (docs/diseno/31): qué entrena y cuánto más
## rápido, qué trae solo, su aura, su guarnición, lo que rinde y lo que permite. Una línea por cosa.
func hito_role_text(def: Dictionary) -> Array[String]:
	var dd := sim.dp(local)
	var out: Array[String] = []
	var prod: Array[String] = []
	for u in def.get("produce", []):
		prod.append(String(dd.unidades.get(u, {}).get("nombre", u)))
	if not prod.is_empty():
		out.append("Entrena: %s%s" % [", ".join(prod), " (%d%% más rápido)" % int(def["entrena_pct"]) if int(def.get("entrena_pct", 0)) > 0 else ""])
	if def.has("genera"):
		var g: Dictionary = def["genera"]
		out.append("Cada %d s llega %s sin costo" % [int(g["cada_ms"]) / 1000, String(dd.unidades.get(g["unidad"], {}).get("nombre", g["unidad"]))])
	var a: Dictionary = def.get("aura", {})
	if not a.is_empty():
		var al: Array[String] = []
		if a.has("recoleccion_pct"):
			var rs: Array = a.get("recursos", [])
			al.append("+%d%% de recolección%s" % [int(a["recoleccion_pct"]), "" if rs.is_empty() else " de " + ", ".join(rs.map(func(r: String) -> String: return RES_LABEL.get(r, r)))])
		if a.has("produccion_pct"):
			al.append("los edificios entrenan %d%% más rápido" % int(a["produccion_pct"]))
		if a.has("cura_por_s"):
			al.append("la tropa sana %d por segundo" % int(a["cura_por_s"]))
		out.append("A %d casillas: %s" % [int(a.get("radio", 0)) / 1000, ", ".join(al)])
	if def.has("guarnicion") and def.has("ataque"):
		out.append("Aloja %d y tira %d flechas" % [int(def["guarnicion"]), int(def.get("flechas", 1))])
	if def.has("conversion"):
		var cv: Dictionary = def["conversion"]
		var da: Array[String] = []
		for k in cv["da"]:
			da.append("%d de %s" % [int(cv["da"][k]), RES_LABEL.get(k, k)])
		out.append("Taller: consume %d de %s por minuto y da %s" % [int(cv["consume_min"]), String(sim.mods.m(local, "recurso_propio").get("nombre", cv["de"])).to_lower() if cv["de"] == String(sim.mods.m(local, "recurso_propio").get("clave", "")) else cv["de"], ", ".join(da)])
	if def.has("capital_fija"):
		out.append("Capital fija: la corte deja de mudarse y extrae %d de riqueza por minuto" % int(def.get("extrae_min", 0)))
	if int(def.get("tributo_tope_extra", 0)) > 0:
		out.append("+%d de tope de suai por elefante del rey" % int(def["tributo_tope_extra"]))
	if def.has("cria_ms"):
		out.append("El ganado se cría cada %d s" % (int(def["cria_ms"]) / 1000))
	return out


## Nombre de las líneas de un efecto: «toda la tropa» si son todas (docs/diseno/27, §1.1).
const LEVEL_NAMES := ["común", "veterano", "élite"]
const LINE_NAMES := {"choque": "choque a pie", "distancia": "la distancia", "linea": "la línea", "montados": "los montados", "polvora": "la pólvora"}


## Quién recibe una mejora por función (la herrería separa cuerpo a cuerpo y distancia, paso 2).
static func functions_text(funciones: Array) -> String:
	var has_d := funciones.has("distancia")
	var has_c := funciones.has("choque") or funciones.has("linea")
	if has_d and not has_c:
		return "de la tropa a distancia"
	if has_c and not has_d:
		return "de la tropa cuerpo a cuerpo"
	return "militar"


static func lines_text(lineas: Array) -> String:
	if lineas.size() >= LINE_NAMES.size():
		return "toda la tropa"
	var names: Array[String] = []
	for l in lineas:
		names.append(LINE_NAMES.get(l, "el asedio" if l == "asedio" else l)) # --- paso 4 ---
	if names.size() == 1 and lineas[0] == "choque":
		return "la tropa de choque a pie"
	return ", ".join(names)


## Qué se habilita al llegar a una edad, leído de los datos.
func unlocks_text(age: int) -> String:
	var names: Array[String] = []
	for k in sim.dp(local).unidades:
		if sim.dp(local).unidades[k].get("edad_min", 1) == age:
			names.append(sim.dp(local).unidades[k]["nombre"])
	for k in sim.dp(local).edificios:
		if sim.dp(local).edificios[k].get("edad_min", 1) == age:
			names.append(sim.dp(local).edificios[k]["nombre"])
	var techs := 0
	for k in sim.dp(local).tecnologias:
		if sim.dp(local).tecnologias[k].get("edad_min", 1) == age:
			techs += 1
	var bonus: int = sim.dp(local).edades[age - 1].get("bono_ataque_edificio", 0)
	var txt := "Edad %s habilita: %s" % [Sim._roman(age), ", ".join(names)] if not names.is_empty() else "Edad %s habilita:" % Sim._roman(age)
	if techs > 0:
		txt += "%s%d investigaciones" % [", " if not names.is_empty() else " ", techs]
	# La tropa ya no sube sola con la edad (paso 1 del juego tardío): lo dicen los niveles.
	var level := 0
	for k in sim.dp(local).tecnologias:
		var t: Dictionary = sim.dp(local).tecnologias[k]
		if t.has("nivel") and int(t.get("edad_min", 1)) == age:
			level = int(t["nivel"])
	if level > 0:
		txt += ". Nivel %s para cada línea, en el edificio que la entrena" % LEVEL_NAMES[level]
	# --- paso 3 --- la escuela de la IV, con su nombre
	var school := 0
	for k in sim.dp(local).tecnologias:
		var t: Dictionary = sim.dp(local).tecnologias[k]
		if t.get("escuela", false) and int(t.get("edad_min", 1)) == age:
			school += 1
	if school > 0:
		txt += ". Escuela: %s (%d mejoras, en la capital)" % [escuela_info()["nombre"], school]
	if bonus > 0:
		txt += ". Ataque de edificios +%d%%." % bonus # --- paso 4 --- el asedio sube con sus niveles
	return txt


## Casillas de una línea 4-conexa (sin huecos en diagonal por donde colarse).
static func line_tiles(a: Vector2i, b: Vector2i, tope: int = 80) -> Array:
	var out := [[a.x, a.y]]
	var x := a.x
	var y := a.y
	var dx := absi(b.x - a.x)
	var dy := -absi(b.y - a.y)
	var sx := 1 if a.x < b.x else -1
	var sy := 1 if a.y < b.y else -1
	var err := dx + dy
	while (x != b.x or y != b.y) and out.size() < tope:
		var e2 := 2 * err
		if e2 - dy > dx - e2:
			err += dy
			x += sx
		else:
			err += dx
			y += sy
		out.append([x, y])
	return out


## --- proceso/98 (segunda parte) --- false si con el hilo corriendo falta algo (queda como estaba).
func _show_line(tiles: Array) -> bool:
	if _line_ghosts.size() < tiles.size() and not _libre():
		return false
	var plan := plan_linea(tiles)
	if plan.is_empty():
		return false
	while _line_ghosts.size() < tiles.size():
		var g := MeshInstance3D.new()
		g.mesh = view.building_mesh_for(local, place_type, sim.dp(local).edificios[place_type])
		g.material_override = Construccion.material()
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		view.add_child(g)
		_line_ghosts.append(g)
	# --- fluidez 2 --- presupuesto con todos los recursos, cifras junto al cursor y huecos
	var estados: Array = plan["estados"]
	for i in _line_ghosts.size():
		var g := _line_ghosts[i]
		g.visible = i < tiles.size()
		if not g.visible:
			continue
		var t: Array = tiles[i]
		g.position = Vector3(t[0] + 0.5, 0.02, t[1] + 0.5)
		Construccion.pintar(g.material_override, "ok" if estados[i] == "ok" else ("puerta" if estados[i] == "puerta" else "no"))
	linea_info = plan["info"]
	# --- fin fluidez 2 ---
	return true


# --- fluidez 2 --- (proceso/30-fluidez/02-constructor.md)
## Casillas del trazo hasta `end`: con el tope de data/constructor.json y sin la casilla del
## extremo anterior cuando se encadena con Mayús.
func trazo(end: Vector2i) -> Array:
	var tiles := line_tiles(_line_start, end, int(MundoColocacion.cfg().get("muro_tope", 80)) + (1 if _line_skip else 0))
	if _line_skip and not tiles.is_empty():
		tiles.pop_front()
	return tiles


## Qué pasa con cada casilla del trazo: "ok", "puerta", "hueco" o "falta" (no alcanza), con los
## renglones «n tramos · costo · alcanzan k» y los huecos por causa. Cuenta todos los recursos.
## --- proceso/98 (segunda parte) --- Con el hilo corriendo, con lo guardado: {} si falta algo.
func plan_linea(tiles: Array) -> Dictionary:
	if tiles.is_empty():
		return {"estados": [], "info": [], "huecos": [], "causas": {}, "tramos": 0, "alcanzan": 0, "total": {}, "refuerza": 0}
	var tp := _tipo(place_type)
	var r0: Variant = _recursos()
	if tp.is_empty() or r0 == null:
		return {}
	var cost: Dictionary = tp["costo"]
	var gate: String = tp["puerta"]
	var res: Dictionary = (r0 as Dictionary).duplicate()
	var total := {}
	var estados := []
	var tramos := 0
	var alcanzan := 0
	var causas := {}
	var lista_huecos := []
	var refuerza := 0
	for t: Array in tiles:
		var tipo := place_type
		if gate != "" and Vector2i(t[0], t[1]) == _line_gate:
			tipo = gate
		var lugar := _lugar(tipo, t[0], t[1])
		if lugar < 0:
			return {}
		if lugar == 0:
			estados.append("hueco")
			lista_huecos.append(t)
			var c := _causa(t[0], t[1])
			if c == "":
				return {}
			causas[c] = int(causas.get(c, 0)) + 1
			continue
		tramos += 1
		var pieza := _pieza(tipo, t[0], t[1])
		if pieza < 0:
			return {}
		if pieza == 1: # --- muralla --- reforzar
			refuerza += 1
		var tg := tp if tipo == place_type else _tipo(tipo)
		if tg.is_empty():
			return {}
		var c2: Dictionary = tg["costo"]
		for k in c2:
			total[k] = int(total.get(k, 0)) + int(c2[k])
		var ok := true
		for k in c2:
			ok = ok and int(res.get(k, 0)) >= int(c2[k])
		if ok:
			for k in c2:
				res[k] = int(res.get(k, 0)) - int(c2[k])
			alcanzan += 1
			estados.append("puerta" if tipo != place_type else "ok")
		else:
			estados.append("falta")
	var info := []
	if not tiles.is_empty():
		info.append(["%d %s · %s · alcanzan %d" % [tramos, "tramo" if tramos == 1 else "tramos", MundoColocacion.costo_texto(total), alcanzan], Palette.UI_TEXT if alcanzan == tramos else Palette.UI_BAD])
		if not causas.is_empty():
			var parts := []
			for c in causas:
				parts.append(c if causas.size() == 1 else "%d por %s" % [causas[c], c])
			var nh := lista_huecos.size()
			info.append(["%d %s: %s" % [nh, "hueco" if nh == 1 else "huecos", ", ".join(parts)], Palette.UI_BAD])
		if refuerza > 0:
			info.append(["Refuerza %d %s" % [refuerza, "tramo" if refuerza == 1 else "tramos"], Palette.UI_DIM])
		if gate != "":
			var tg := Teclas.texto("puerta_muro")
			info.append(["%s: puerta en la casilla del cursor" % tg if _line_gate.x < 0 else "Puerta en el trazo (%s la mueve)" % tg, Palette.UI_DIM])
		if tiles.size() >= int(MundoColocacion.cfg().get("muro_tope", 80)):
			info.append(["Tope de %d casillas por trazo" % int(MundoColocacion.cfg().get("muro_tope", 80)), Palette.UI_ACCENT])
		info.append(["Mayús: seguir desde el extremo", Palette.UI_DIM])
	return {"estados": estados, "info": info, "huecos": lista_huecos, "causas": causas, "tramos": tramos, "alcanzan": alcanzan, "total": total, "refuerza": refuerza}


## La tecla «puerta_muro» mientras se arrastra: la casilla del trazo más cercana al cursor va de puerta.
func marcar_puerta() -> void:
	var tile: Vector2i = _ghost.get_meta("tile", _line_start)
	var tiles := trazo(tile)
	if tiles.is_empty() or MundoColocacion.tipo_puerta(sim, local, place_type) == "":
		return
	var g := cam.ground_at(mouse_pos())
	var best: Array = tiles[0]
	for t: Array in tiles:
		if Vector2(t[0] + 0.5, t[1] + 0.5).distance_to(Vector2(g.x, g.z)) < Vector2(best[0] + 0.5, best[1] + 0.5).distance_to(Vector2(g.x, g.z)):
			best = t
	_line_gate = Vector2i(best[0], best[1])
# --- fin fluidez 2 ---


func _finish_line() -> void:
	_line_drag = false
	var tile: Vector2i = _ghost.get_meta("tile", _line_start)
	var tiles := trazo(tile) # --- fluidez 2 ---
	var ids := []
	for e in selected_entities():
		if e.owner == local and e.fn == "civil":
			ids.append(e.id)
	# --- fluidez 2 --- la puerta va aparte; los huecos se avisan y quedan marcados
	var plan := plan_linea(tiles)
	var gate := MundoColocacion.tipo_puerta(sim, local, place_type)
	var muro := []
	for t: Array in tiles:
		if gate == "" or Vector2i(t[0], t[1]) != _line_gate:
			muro.append(t)
	if not muro.is_empty():
		sim.push_command({"t": "build_line", "player": local, "ids": ids, "type": place_type, "tiles": muro})
	if gate != "" and _line_gate.x >= 0 and tiles.any(func(t: Array) -> bool: return Vector2i(t[0], t[1]) == _line_gate):
		sim.push_command({"t": "build", "player": local, "ids": [] if not muro.is_empty() else ids, "type": gate, "tx": _line_gate.x, "ty": _line_gate.y})
	huecos = plan["huecos"]
	if not huecos.is_empty():
		huecos_hasta = Time.get_ticks_msec() + int(MundoColocacion.cfg().get("huecos_marca_s", 6)) * 1000
		var parts := []
		for c in plan["causas"]:
			parts.append(c)
		var nombre := String(sim.dp(local).edificios[place_type].get("nombre", "El muro"))
		if hud != null: # con lugar: Espacio lleva al primer hueco
			hud.notify("%s quedó con %d %s (%s)" % [nombre, huecos.size(), "hueco" if huecos.size() == 1 else "huecos", ", ".join(parts)], -1.0, "info", Vector3(huecos[0][0] + 0.5, 0, huecos[0][1] + 0.5))
	linea_info = []
	_line_gate = Vector2i(-1, -1)
	_line_chain = Vector2i(-1, -1)
	if Input.is_key_pressed(KEY_SHIFT):
		_line_chain = Vector2i(tiles[-1][0], tiles[-1][1]) if not tiles.is_empty() else _line_start
	_line_skip = false
	# --- fin fluidez 2 ---
	_show_line([])
	if not Input.is_key_pressed(KEY_SHIFT):
		cancel_mode()
		submenu = Grilla.RAIZ # --- grilla ---


# --- fluidez 2 ---
## Edificios propios dañados cerca de los aldeanos elegidos (para el candado de «Reparar (zona)»).
func _danados_zona() -> int:
	if cola == null:
		return 0
	var n := 0
	var cx := 0
	var cy := 0
	for e in selected_entities():
		if e.owner == local and e.fn == "civil":
			cx += e.x
			cy += e.y
			n += 1
	if n == 0:
		return 0
	return 1 if cola.danado_cerca(cx / n, cy / n, int(MundoColocacion.cfg().get("reparar_zona_radio", 12)) * P) != null else 0
# --- fin fluidez 2 ---


## --- arte en la interfaz --- (proceso/48) Si el pueblo tiene arte pintado para la casilla
## (data/arte_pueblos.json), lo marca: EstadoCasilla lo dibuja en lugar del glifo, con la ropa en
## el color del jugador. Solo el pueblo y el color (texto): el comando no lleva texturas.
func _arte(cmd: Dictionary) -> void:
	var civ := str(sim.players[local].get("civ", ""))
	if not ArtePueblo.casilla(civ, str(cmd["id"])).is_empty():
		cmd["arte_civ"] = civ
		cmd["arte_equipo"] = Palette.team(local).to_html(false)

class_name AguaVista
## --- proceso/126 --- Agua y orillas: pasa al sombreador del agua y al del suelo lo de cada bioma
## (data/ambiente.json → agua: bajío, espuma que respira, ondas de los que cruzan, orilla húmeda) y lo
## de cada preset (data/graficos.json → efectos.*.agua: reflejos). Solo imagen.


## El agua de un bioma (ya mezclado con base y el realismo) en el material del agua.
static func configurar(mat: ShaderMaterial, ag: Dictionary) -> void:
	mat.set_shader_parameter("bajio", Ambiente.col(ag.get("bajio", "4fa89e")))
	mat.set_shader_parameter("bajio_k", Ambiente.pct(ag.get("bajio_pct", 0)))
	mat.set_shader_parameter("bajio_hondo", float(ag.get("bajio_hondo_cm", 35)) / 100.0)
	var es: Dictionary = ag.get("espuma_orilla", {})
	mat.set_shader_parameter("espuma_ancho", float(es.get("ancho_cm", 7)) / 100.0)
	mat.set_shader_parameter("espuma_periodo", maxf(0.5, float(es.get("periodo_ds", 50)) / 10.0))
	mat.set_shader_parameter("espuma_k", Ambiente.pct(es.get("fuerza", 100)))
	mat.set_shader_parameter("vado_espuma", Ambiente.pct(es.get("vado_apaga", 100))) # --- proceso/130 ---
	var on: Dictionary = ag.get("ondas", {})
	mat.set_shader_parameter("onda_radio", float(on.get("radio_cm", 140)) / 100.0)
	mat.set_shader_parameter("onda_periodo", maxf(0.3, float(on.get("periodo_ds", 16)) / 10.0))


## Reflejos por preset (graficos.json → efectos.<nivel>.agua): pasos y largo del reflejo en pantalla,
## su fuerza y cuánto refleja el cielo.
static func preset(mat: ShaderMaterial, ef: Dictionary) -> void:
	var a: Dictionary = ef.get("agua", {})
	mat.set_shader_parameter("ssr_on", bool(ef.get("ssr_agua", false)))
	mat.set_shader_parameter("ssr_pasos", int(a.get("ssr_pasos", 24)))
	mat.set_shader_parameter("ssr_largo", float(a.get("ssr_largo_cm", 1200)) / 100.0)
	mat.set_shader_parameter("ssr_fuerza", Ambiente.pct(a.get("ssr_fuerza", 85)))
	mat.set_shader_parameter("reflejo_preset", Ambiente.pct(a.get("cielo_pct", 100)))


## La orilla húmeda del suelo (arena mojada o barro): color, fuerza y ancho.
static func suelo(ground_mat: ShaderMaterial, ag: Dictionary) -> void:
	var o: Dictionary = ag.get("orilla", {})
	ground_mat.set_shader_parameter("orilla_col", Ambiente.col(o.get("color", "6b5a43")))
	ground_mat.set_shader_parameter("orilla_k", Ambiente.pct(o.get("fuerza", 0)))
	ground_mat.set_shader_parameter("orilla_alto", float(o.get("alto_cm", 38)) / 100.0)
	ground_mat.set_shader_parameter("orilla_desde", Ambiente.pct(o.get("desde", 50)))

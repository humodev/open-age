shader_type spatial;
// Chispas y fogonazos del combate (src/game/efectos_combate.gd; proceso/72): suma de luz, punto
// redondo y muy corto. Color de la instancia (COLOR); el alfa apaga la chispa.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float a = pow(clamp(1.0 - d, 0.0, 1.0), 1.6);
	ALBEDO = COLOR.rgb * a * COLOR.a;
	ALPHA = 1.0;
}

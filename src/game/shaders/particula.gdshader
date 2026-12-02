shader_type spatial;
// Partículas del combate (src/game/efectos_combate.gd; proceso/72): polvo, humo y astillas, en un
// MultiMesh que se orienta a la cámara desde el código. Mancha de gouache: borde irregular con ruido,
// color de la instancia (COLOR) y la semilla en INSTANCE_CUSTOM.x.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
varying float semilla;

void vertex() {
	semilla = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec2 q = UV - 0.5;
	float n = texture(ruido, UV * 0.45 + vec2(semilla * 7.13, semilla * 3.71)).r;
	float d = length(q) * 2.0 + (n - 0.5) * 0.55;
	float a = smoothstep(1.0, 0.55, d);
	// Pincelada: el centro un punto más claro que el borde.
	ALBEDO = COLOR.rgb * mix(0.86, 1.08, smoothstep(0.9, 0.2, d));
	ALPHA = a * COLOR.a;
}

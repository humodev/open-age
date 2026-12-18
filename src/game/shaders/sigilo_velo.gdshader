shader_type spatial;
// --- proceso 120 (M3) --- Velo del oculto en el monte: un brillo de hojas que tiembla en el contorno
// de la figura, como luz que se cuela entre las ramas. Va en el pase siguiente de la silueta
// (material_overlay), solo para el dueño y sus aliados (world_view._foto_unidad). Valores en
// data/interfaz.json → mundo.sigilo.
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;

uniform vec3 color : source_color = vec3(0.78, 0.94, 0.54);
uniform float alfa = 0.55;
uniform float borde = 2.0;
uniform float manchas = 0.22; // casillas
uniform float velocidad = 0.6;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float ruido(vec3 p) {
	return 0.5 + 0.25 * (sin(p.x * 1.7 + p.y * 2.3) + sin(p.z * 2.1 - p.y * 1.3 + p.x * 0.7));
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), borde);
	float t = TIME * velocidad * 6.2832;
	vec3 q = wpos / max(manchas, 0.01);
	float hoja = ruido(q + vec3(t * 0.31, t * 0.17, -t * 0.23)) * ruido(q * 1.9 - vec3(t * 0.13, 0.0, t * 0.29));
	float m = smoothstep(0.22, 0.42, hoja);
	ALBEDO = color * alfa * (rim * 0.8 + m * 0.35 + rim * m * 0.6);
}

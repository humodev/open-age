shader_type spatial;
// --- construcción como AoE4 --- (proceso/80) El edificio fantasma como un plano en gouache: relleno
// tenue del color (válido: azafrán; no se puede: bermellón), filo de luz en los contornos (fresnel,
// como el holograma dorado del AoE4 pero de pincel), rayas horizontales que suben despacio y un
// rayado diagonal de lápiz. Solo imagen; colores y medidas en data/interfaz.json → construccion.
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

uniform vec4 color : source_color = vec4(0.95, 0.76, 0.31, 1.0);
uniform vec4 filo : source_color = vec4(1.0, 0.95, 0.77, 1.0);
uniform float alfa_relleno = 0.22;
uniform float alfa_filo = 0.95;
uniform float rayas = 2.5;
uniform float vel = 0.35;
// --- proceso/101 --- holograma dorado claro: las rayas que suben y el rayado de lápiz, apenas.
uniform float alfa_lineas = 0.3;
uniform float alfa_trama = 0.22;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float fres = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 2.2);
	float r = fract(wpos.y * rayas - TIME * vel);
	float linea = smoothstep(0.0, 0.06, r) * (1.0 - smoothstep(0.1, 0.18, r));
	// Rayado de lápiz: diagonal, con el ancho que varía un poco (trazo a mano).
	float d = (wpos.x + wpos.z) * rayas * 1.6 + sin(wpos.y * 7.0) * 0.08;
	float trama = smoothstep(0.84, 0.9, fract(d)) * (1.0 - smoothstep(0.94, 1.0, fract(d)));
	float a = alfa_relleno + fres * alfa_filo * 0.85 + linea * alfa_lineas + trama * alfa_trama;
	ALBEDO = mix(color.rgb, filo.rgb, clamp(fres * 1.1 + linea * 0.5, 0.0, 1.0));
	ALPHA = clamp(a, 0.0, 1.0) * color.a;
}

shader_type spatial;
// Árboles y arbustos en la niebla (proceso/72-combate-y-niebla): van como material_overlay de los
// MultiMesh del paisaje. Donde lo que se dibuja no está a la vista (fog_tex en su lugar del mundo),
// toma la figura ya dibujada (la pantalla) y la desatura y apaga como el suelo; a la vista, no pinta.
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

#include "res://src/game/shaders/niebla.gdshaderinc"
uniform sampler2D pantalla : hint_screen_texture, filter_linear;
uniform float map_size = 128.0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; // el pie de la planta: toda la copa con su casilla
}

void fragment() {
	float f = texture(fog_tex, wp.xz / map_size).r * 255.0 / 2.0;
	float vis = smoothstep(0.62, 0.92, f);
	if (vis > 0.98) {
		discard;
	}
	vec3 c = textureLod(pantalla, SCREEN_UV, 0.0).rgb;
	// --- proceso 115 --- sin explorar, el negro de la niebla (los peñascos no se ven en lo que no se exploró;
	// los árboles ya se esconden aparte).
	float expl = smoothstep(0.12, 0.42, f);
	ALBEDO = mix(niebla_negro, mix(vec3(niebla_luma(c)), c, niebla_sat) * niebla_valor * niebla_tinte, expl);
	ALPHA = 1.0 - vis;
}

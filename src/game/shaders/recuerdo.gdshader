shader_type spatial;
// Lo que se ve en la niebla como recuerdo (proceso/72-combate-y-niebla): edificios, piedra y recursos
// explorados pero fuera de la vista, con el mismo tratamiento que el suelo (data/vista_combate.json →
// niebla.recuerdo). Va como material_overlay: toma lo ya dibujado de la figura (la pantalla) y lo
// desatura, lo oscurece y lo enfría, así se ve la forma y el color del techo, pero apagados.
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;

uniform sampler2D pantalla : hint_screen_texture, filter_linear;
uniform float sat = 0.2;
uniform float valor = 0.55;
uniform vec3 tinte : source_color = vec3(0.85, 0.86, 0.9);

void fragment() {
	vec3 c = textureLod(pantalla, SCREEN_UV, 0.0).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	ALBEDO = mix(vec3(l), c, sat) * valor * tinte;
	ALPHA = 1.0;
}

shader_type spatial;
// Silueta de la gente tapada (proceso/24-tras-la-segunda-ronda/4p-escala.md): con los árboles
// y los edificios más altos, una unidad detrás de un bosque o de una casa se dibuja como una
// sombra del color del equipo, como en AoE4. Va como material_overlay del cuerpo: se pinta solo
// donde lo opaco de la escena está más cerca que la unidad, y deja la unidad visible como está.
// --- proceso 72 --- El mismo pase aclara la figura un instante cuando recibe un golpe: «golpe» es
// por instancia (EfectosCombate.destellar), 0 casi siempre.
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, blend_mix, shadows_disabled;

uniform vec4 color : source_color = vec4(0.2, 0.4, 1.0, 0.55);
uniform float margen = 0.35; // casillas: lo que está más cerca que esto no cuenta (la propia mano, el escudo)
uniform vec4 golpe_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
// Índice propio: el cuerpo animado ya usa el 0 («tono», aldeano_animado.gd) y se pisarían.
instance uniform float golpe : instance_index(7) = 0.0;

void fragment() {
	float d = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	float scene = -v.z / v.w;
	if (-VERTEX.z < scene + margen) {
		// A la vista: solo el destello del golpe, sobre lo que se ve de la figura.
		if (golpe < 0.004 || -VERTEX.z > scene + 0.02) {
			discard;
		}
		ALBEDO = golpe_color.rgb;
		ALPHA = golpe;
	} else {
		ALBEDO = color.rgb;
		ALPHA = color.a;
	}
}

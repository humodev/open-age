shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Troncos y ramas de la vegetación de tarjetas (proceso/78-realismo-2; src/game/vegetacion.gd):
// corteza de Poly Haven (CC0) en un Texture2DArray (0 rugosa, 1 escamosa, 2 palma, 3 lisa), con
// su normal, el mismo viento que las hojas y la niebla como ellas. UV2: x aleteo (0), y oclusión.
#include "res://src/game/shaders/niebla.gdshaderinc"
#include "res://src/game/shaders/viento.gdshaderinc"
uniform sampler2DArray corteza : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray corteza_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float capa = 0.0;
uniform float brillo = 1.5;
uniform vec3 tinte : source_color = vec3(1.0);
uniform float map_size = 128.0;
varying float ao_v;
varying float fogl;
varying float fogvis;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	fogl = 1.0;
	fogvis = 1.0;
	bool adentro = o.x >= 0.0 && o.z >= 0.0 && o.x <= map_size && o.z <= map_size;
	if (fog_on && adentro) {
		float f = textureLod(fog_tex, o.xz / map_size, 0.0).r * 255.0 / 2.0;
		fogvis = smoothstep(0.62, 0.92, f);
		fogl = mix(niebla_valor, 1.0, fogvis);
		if (f < 0.25) {
			VERTEX = vec3(0.0);
		}
	}
	ao_v = UV2.y;
	VERTEX = viento(VERTEX, NORMAL, 0.0, MODEL_MATRIX);
}

void fragment() {
	vec3 c = texture(corteza, vec3(UV, capa)).rgb * COLOR.rgb * tinte * brillo * mix(0.7, 1.0, ao_v);
	c = mix(mix(vec3(niebla_luma(c)), c, niebla_sat) * niebla_tinte, c, fogvis);
	ALBEDO = c * fogl;
	// Sin tangentes en las ramas: la normal de la corteza oscurece el borde del tronco como relieve.
	float rel = texture(corteza_n, vec3(UV, capa)).g;
	ALBEDO *= mix(0.8, 1.1, rel);
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}

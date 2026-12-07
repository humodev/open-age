shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Hojas de la vegetación de tarjetas (proceso/78-realismo-2; src/game/vegetacion.gd): racimos de
// tarjetas con el atlas de hojas de la especie (FLUX, tools/vegetacion_texturas.py), recorte por
// alfa (las sombras también), normales esféricas desde el centro de la copa (luz suave, como un
// volumen), translucidez a contraluz y viento compartido con la corteza. UV2: x aleteo, y oclusión.
// El color de instancia (COLOR, del MultiMesh) da la variación de cada planta. La niebla: lo no
// explorado no se dibuja; lo explorado fuera de la vista, desaturado y apagado como el suelo.
#include "res://src/game/shaders/niebla.gdshaderinc"
#include "res://src/game/shaders/viento.gdshaderinc"
uniform sampler2D hojas : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tinte : source_color = vec3(1.0);
uniform float translucidez = 0.45;
uniform float brillo = 1.4; // las hojas de FLUX salen oscuras sobre negro
uniform float saturacion = 1.0; // --- proceso 81 --- el verde apagado como el del AoE4 (arte_vegetacion.json → hojas_saturacion_pct)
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
	VERTEX = viento(VERTEX, NORMAL, UV2.x, MODEL_MATRIX);
}

void fragment() {
	vec4 t = texture(hojas, UV);
	vec3 c = t.rgb * COLOR.rgb * tinte * brillo * mix(0.62, 1.0, ao_v);
	c = mix(vec3(niebla_luma(c)), c, saturacion);
	c = mix(mix(vec3(niebla_luma(c)), c, niebla_sat) * niebla_tinte, c, fogvis);
	ALBEDO = c * fogl;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL; // la normal esférica de la copa, igual de los dos lados
	}
	ROUGHNESS = 0.78;
	SPECULAR = 0.28;
	BACKLIGHT = t.rgb * tinte * translucidez * fogl;
	AO = ao_v;
	AO_LIGHT_AFFECT = 0.3;
}

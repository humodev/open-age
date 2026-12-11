// Niebla con carácter (proceso/72-combate-y-niebla; data/vista_combate.json → niebla). La comparten el
// suelo, el agua y el pasto. fog_tex: bytes crudos de SimFog (0 sin explorar, 1 explorado, 2 visible),
// que leídos dan 0, 0,5 y 1 (r * 255 / 2).
// Lo explorado que no se ve, desaturado, más oscuro y algo frío, como AoE4. El borde se difumina en
// niebla_borde casillas y se quiebra con ruido, como una pincelada. Lo no explorado: un pardo casi
// negro con textura de papel pintado y una veladura cálida donde toca lo explorado.
uniform sampler2D fog_tex : filter_linear;
uniform bool fog_on = false;
uniform sampler2D niebla_ruido : filter_linear_mipmap, repeat_enable;
uniform float niebla_sat = 0.22;
uniform float niebla_valor = 0.56;
uniform vec3 niebla_tinte : source_color = vec3(0.85, 0.86, 0.9);
uniform float niebla_borde = 0.85;
uniform float niebla_quiebre = 0.9;
uniform float niebla_escala = 0.07;
uniform vec3 niebla_negro : source_color = vec3(0.08, 0.07, 0.06);
uniform float niebla_papel = 0.35;
uniform vec3 niebla_velo : source_color = vec3(0.29, 0.24, 0.18);
uniform float niebla_velo_k = 0.55;
uniform float niebla_velo_r = 3.0;
// --- proceso 115 --- (niebla como el AoE4) un segundo anillo de muestras para el borde blando y
// ancho, y el quiebre que se corre despacio (el borde respira). data/vista_combate.json → niebla.estilos.
uniform float niebla_borde2 = 0.0;
uniform float niebla_anim = 0.0;
uniform float niebla_linea = 0.3; // la línea del borde del mapa en lo no explorado (el suelo)

float niebla_luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

// Estado de niebla suavizado en p (casillas): 0 sin explorar, 0,5 explorado, 1 visible.
float niebla_f(vec2 p, float ms) {
	vec2 dr = vec2(TIME * niebla_anim, TIME * niebla_anim * 0.61);
	vec2 j = vec2(texture(niebla_ruido, p * niebla_escala + dr).r, texture(niebla_ruido, p * niebla_escala - dr.yx + 0.43).r);
	j = (j - 0.5) * 2.0 * niebla_quiebre;
	vec2 q = (p + j) / ms;
	float o = niebla_borde / ms;
	float f = texture(fog_tex, q).r * 2.0;
	f += texture(fog_tex, q + vec2(o, 0.0)).r;
	f += texture(fog_tex, q - vec2(o, 0.0)).r;
	f += texture(fog_tex, q + vec2(0.0, o)).r;
	f += texture(fog_tex, q - vec2(0.0, o)).r;
	if (niebla_borde2 > 0.0) {
		// Segundo anillo, en diagonal: el borde se abre a unas casillas más y queda blando.
		float o2 = niebla_borde2 * 0.7071 / ms;
		float g = texture(fog_tex, q + vec2(o2, o2)).r + texture(fog_tex, q - vec2(o2, o2)).r
			+ texture(fog_tex, q + vec2(o2, -o2)).r + texture(fog_tex, q - vec2(o2, -o2)).r;
		return (f + g) / 10.0 * 255.0 / 2.0;
	}
	return f / 6.0 * 255.0 / 2.0;
}

// Cuánto está explorado p (0 nada, 1 explorado o visible); el agua lo usa para no dejar ver los lagos.
float niebla_explorado(vec2 p, float ms) {
	return smoothstep(0.12, 0.42, niebla_f(p, ms));
}

// El color con la niebla aplicada; `luz` sale con cuánto quedó de la luz (para los brillos).
vec3 niebla_aplicar(vec3 col, vec2 p, float ms, out float luz) {
	float f = niebla_f(p, ms);
	float vis = smoothstep(0.62, 0.92, f);
	float expl = smoothstep(0.12, 0.42, f);
	vec3 rec = mix(vec3(niebla_luma(col)), col, niebla_sat) * niebla_valor * niebla_tinte;
	vec3 c = mix(rec, col, vis);
	// Papel pintado: trazos anchos en diagonal (el pincel) sobre el grano fino del papel.
	vec2 bp = mat2(vec2(0.87, 0.5), vec2(-0.5, 0.87)) * p;
	float trazo = texture(niebla_ruido, vec2(bp.x * 0.035, bp.y * 0.28)).r;
	float grano = texture(niebla_ruido, p * 0.9 + 0.37).g;
	float papel = trazo * 0.7 + grano * 0.3;
	vec3 negro = niebla_negro * (1.0 - niebla_papel + 2.0 * niebla_papel * papel);
	// Veladura: cerca de lo explorado (hasta niebla_velo_r casillas) el negro se aclara hacia un pardo
	// cálido, como el borde de una aguada; más lejos, el pardo casi negro.
	float o = niebla_velo_r / ms;
	vec2 q = p / ms;
	float cerca = texture(fog_tex, q + vec2(o, 0.0)).r + texture(fog_tex, q - vec2(o, 0.0)).r
		+ texture(fog_tex, q + vec2(0.0, o)).r + texture(fog_tex, q - vec2(0.0, o)).r;
	cerca = smoothstep(0.0, 0.5, cerca * 255.0 / 8.0);
	float borde = max(clamp(expl * (1.0 - expl) * 4.0, 0.0, 1.0), cerca * 0.65);
	negro = mix(negro, niebla_velo * (0.8 + 0.4 * papel), borde * niebla_velo_k);
	luz = mix(0.04, mix(niebla_valor, 1.0, vis), expl);
	return mix(negro, c, expl);
}

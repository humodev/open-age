// Capa del daño de los edificios (proceso/114-obra-y-derrumbe; EstadoEdificio.capa). Va como
// material_overlay encima de CUALQUIER material (modelos locales, maquetas, recintos, kit de
// murallas), así sirve para todos los edificios de todos los pueblos sin tocar sus shaders.
// Todo en coordenadas del mundo (triplanar por el eje dominante): grietas finas y quebradas
// (ruido en cresta con el dominio torcido) que crecen con `grieta`, manchas de hollín (`hollin`),
// parches quemados (`quemado`) y, en el último nivel, brasas que laten dentro de lo quemado.
// Los valores de cada nivel están en data/arte_estado_edificio.json → danio.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_disabled;

uniform float grieta = 0.0;
uniform float hollin = 0.0;
uniform float quemado = 0.0;
uniform float brasas = 0.0;
uniform vec3 color_grieta : source_color = vec3(0.086, 0.07, 0.055);
uniform vec3 color_hollin : source_color = vec3(0.063, 0.051, 0.043);
uniform vec3 color_brasa : source_color = vec3(1.0, 0.42, 0.1);
uniform float escala_grieta = 1.3; // por metro
uniform float ancho_grieta = 0.05;
uniform float escala_hollin = 0.85;
uniform float lejos = 90.0; // las grietas finas se apagan a esta distancia (el hollín queda)

varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float h3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.71, 0.113, 0.419));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float ruido(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float fbm(vec3 p) {
	return ruido(p) * 0.55 + ruido(p * 2.03 + 3.1) * 0.3 + ruido(p * 4.07 + 7.7) * 0.15;
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 an = abs(n);
	// Plano del eje dominante (las grietas siguen la cara).
	vec2 q = (an.x > an.y && an.x > an.z) ? wp.zy : ((an.z > an.y) ? wp.xy : wp.xz);
	float de_pie = 1.0 - smoothstep(0.55, 0.85, an.y);
	float cerca = 1.0 - smoothstep(lejos * 0.6, lejos, length(VERTEX));

	// Grietas: crestas de ruido con el dominio torcido, solo en las zonas que «se rompieron».
	vec3 qq = vec3(q * escala_grieta, 0.0) + vec3(fbm(wp * 2.6), fbm(wp * 2.6 + 9.2), 0.0) * 0.55;
	float cresta = abs(fbm(qq) - 0.5);
	float cresta2 = abs(ruido(qq * 2.3 + 5.0) - 0.5);
	float linea = 1.0 - smoothstep(ancho_grieta * 0.35, ancho_grieta, cresta);
	linea = max(linea, (1.0 - smoothstep(ancho_grieta * 0.2, ancho_grieta * 0.6, cresta2)) * 0.8);
	float zona = smoothstep(1.0 - grieta, 1.0 - grieta + 0.22, fbm(wp * 0.55 + 1.7) + 0.18);
	float g = linea * zona * mix(0.45, 1.0, de_pie) * cerca * step(0.001, grieta);

	// Hollín: manchas grandes, más arriba (el humo sube) y en lo que mira hacia arriba.
	float s = smoothstep(0.38, 0.78, fbm(wp * escala_hollin + vec3(3.3, 0.0, 1.1))) * hollin;
	// Quemado: parches más oscuros y de borde más duro.
	float qn = fbm(wp * 0.6 + vec3(11.0, 2.0, 5.0));
	float qm = smoothstep(0.56, 0.66, qn) * quemado;

	float a = clamp(max(g * 0.92, max(s * 0.72, qm * 0.9)), 0.0, 1.0);
	ALBEDO = g > max(s, qm) ? color_grieta : color_hollin;
	ALPHA = a;
	ROUGHNESS = 1.0;
	// Brasas: dentro de lo quemado, laten despacio.
	float b = smoothstep(0.72, 0.82, qn) * smoothstep(0.5, 0.8, fbm(wp * 2.2 + 4.0)) * brasas;
	EMISSION = color_brasa * b * (0.55 + 0.45 * sin(TIME * 2.6 + wp.x * 3.1 + wp.z * 2.3)) * 2.4;
}

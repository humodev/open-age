// Color del equipo sobre un modelo 3D texturizado (proceso/56-rig-y-color).
// La máscara (tools/mascara_equipo_3d.py) está en el mismo atlas UV que la textura.
// Lo enmascarado toma el color del jugador con la luz de la tela original:
// equipo × (luminancia / luz_ref), así los pliegues, guardas y sombras pintadas se conservan.
// Lo usan los aldeanos de Meshy (AldeanoAnimado, proceso/57-aldeanos-meshy): un material por color.
//
// --- legibilidad (proceso/77-legibilidad-soldados) --- Con regiones (el color de cada vértice, que
// arma AldeanoAnimado.regiones al cargar el modelo: R = alto en reposo, G = peso del tronco,
// B = lado), el color del equipo queda en una parte del
// cuerpo (la faja del aldeano, el tabardo del soldado) y el resto de la ropa roja toma un color
// de tela natural; la armadura se pinta encima del tronco (acolchado, cuero, láminas). Todos los
// números salen de data/arte_animaciones.json → legibilidad (AldeanoAnimado._material_modelo).
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D textura : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D mascara : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform vec3 equipo : source_color = vec3(0.2, 0.42, 0.8);
uniform float luz_ref = 0.08; // la imprime tools/mascara_equipo_3d.py
uniform float fuerza : hint_range(0.0, 1.0) = 1.0;
uniform float brillo_max = 1.8;
uniform vec3 tinte : source_color = vec3(1.18, 1.15, 1.1); // como WorldView._matte
uniform bool ver_mascara = false;
instance uniform float tono = 1.0; // variación de una figura a otra (como el de AldeanoAnimado)

// --- legibilidad ---
uniform bool regiones = false;
// Parte con el color del equipo: alto (desde, hasta), medio ancho (en altos), peso del tronco
// mínimo, inclinación (faja cruzada: el alto se corre con el lado) y borde suave.
uniform vec2 eq_alto = vec2(0.0, 1.0);
uniform float eq_lado = 1.0;
uniform float eq_tronco = 0.0;
uniform float eq_diag = 0.0;
uniform float eq_suave = 0.01;
uniform float eq_sat = 1.0; // saturación del color del equipo (el aldeano, apagado)
// Segunda parte del equipo (la guarda de la shamma, la falda): mismo formato; alto vacío = sin.
uniform vec2 eq2_alto = vec2(0.0, 0.0);
uniform float eq2_lado = 1.0;
uniform float eq2_tronco = 0.0;
// El resto de la ropa roja: tela natural.
uniform vec3 tela : source_color = vec3(0.55, 0.45, 0.33);
uniform float tela_fuerza = 0.0;
// Armadura pintada sobre el tronco (también sobre la piel, si sobre_piel).
uniform vec3 arm_color : source_color = vec3(0.8, 0.75, 0.6);
uniform vec2 arm_alto = vec2(0.0, 0.0);
uniform float arm_lado = 1.0;
uniform float arm_tronco = 0.5;
uniform float arm_sobre_piel = 0.0;
uniform int arm_patron = 0; // 0 lisa, 1 acolchado (rombos cosidos), 2 cuero (bandas atadas), 3 láminas
uniform float arm_rayas = 30.0;

float banda(float v, vec2 r, float s) {
	return smoothstep(r.x - s, r.x + s, v) * (1.0 - smoothstep(r.y - s, r.y + s, v));
}

float region(vec3 rg, vec2 alto, float lado, float tronco, float diag, float s) {
	float x = rg.b - 0.5;
	float h = rg.r + diag * x;
	float l = 1.0 - smoothstep(lado - s, lado + s, abs(x));
	float t = smoothstep(tronco - 0.15, tronco + 0.05, rg.g);
	return banda(h, alto, s) * l * (tronco > 0.0 ? t : 1.0);
}

void fragment() {
	vec3 c = texture(textura, UV).rgb;
	float mr = texture(mascara, UV).r;
	float m = mr * fuerza;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	float k = clamp(l / max(luz_ref, 0.001), 0.15, brillo_max);
	vec3 eq = mix(vec3(dot(equipo, vec3(0.299, 0.587, 0.114))), equipo, eq_sat);
	vec3 o;
	if (regiones) {
		vec3 rg = COLOR.rgb;
		float r_eq = max(region(rg, eq_alto, eq_lado, eq_tronco, eq_diag, eq_suave),
				region(rg, eq2_alto, eq2_lado, eq2_tronco, 0.0, eq_suave));
		vec3 base = mix(c, tela * k, mr * tela_fuerza);
		// Armadura: sobre la ropa y, si se pide, sobre la piel del tronco.
		float r_arm = region(rg, arm_alto, arm_lado, arm_tronco, 0.0, eq_suave) * max(mr, arm_sobre_piel);
		if (r_arm > 0.001) {
			float ka = clamp(mix(1.0, k, 0.5), 0.6, 1.35);
			vec3 a = arm_color * ka;
			float x = rg.b - 0.5;
			if (arm_patron == 1) { // acolchado: costuras en rombo
				float u = (rg.r + x) * arm_rayas;
				float v = (rg.r - x) * arm_rayas;
				float w = max(fwidth(u), 0.02);
				float cost = max(1.0 - smoothstep(0.0, w * 1.5, abs(fract(u) - 0.5) - 0.38), 1.0 - smoothstep(0.0, w * 1.5, abs(fract(v) - 0.5) - 0.38));
				a *= 1.0 - 0.28 * cost;
			} else if (arm_patron == 2) { // cuero: bandas horizontales atadas
				float u = rg.r * arm_rayas;
				float w = max(fwidth(u), 0.02);
				a *= 1.0 - 0.35 * (1.0 - smoothstep(0.0, w * 1.5, abs(fract(u) - 0.5) - 0.4));
			} else if (arm_patron == 3) { // láminas: filas desplazadas
				float u = rg.r * arm_rayas;
				float v = x * arm_rayas * 1.4 + floor(u) * 0.5;
				float w = max(fwidth(u), 0.02);
				float f = max(1.0 - smoothstep(0.0, w * 1.5, abs(fract(u) - 0.5) - 0.42), 1.0 - smoothstep(0.0, w * 2.0, abs(fract(v) - 0.5) - 0.44));
				a *= 1.0 - 0.3 * f;
			}
			base = mix(base, a, r_arm);
		}
		o = mix(base, eq * k, m * r_eq) * tinte * tono;
	} else {
		o = mix(c, eq * k, m) * tinte * tono;
	}
	if (ver_mascara) {
		o = mix(c * 0.6, vec3(1.0, 0.0, 1.0), m);
	}
	ALBEDO = o;
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
	SPECULAR = 0.2;
}

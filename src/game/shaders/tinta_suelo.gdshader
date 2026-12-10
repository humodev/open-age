shader_type spatial;
// --- proceso/101 --- Tinta en el suelo: los trazos de las órdenes, los alcances, la cuadrícula y las
// huellas como pinceladas finas pegadas al relieve (src/game/ui/tinta_suelo.gd arma la malla en cada
// cuadro). Se dibuja con la prueba de profundidad: las figuras y los edificios la tapan; un sesgo corto
// hacia la cámara evita que la entierre el propio suelo. Valores en data/interfaz.json → indicadores.tinta.
//
// Por vértice: COLOR (color y alfa), UV.x (casillas a lo largo del trazo), UV.y (0..1 a lo ancho; en la
// banda, 0 en el borde de afuera), UV2.x (> 0: largo del período del punteado; 0: trazo lleno; -1:
// relleno; -2: banda que se apaga hacia adentro), UV2.y (punteado: casillas por segundo que corre;
// relleno: período del rayado, 0 sin rayado).
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

uniform float nucleo = 0.5;           // parte del ancho que es tinta (el resto, el halo oscuro)
uniform vec4 halo : source_color = vec4(0.16, 0.13, 0.09, 1.0);
uniform float halo_alfa = 0.22;
uniform float pincel = 0.35;          // cuánto varía la carga de pintura a lo largo del trazo
uniform float pincel_frec = 1.7;      // variaciones por casilla
uniform float rugosidad = 0.35;       // cuánto se quiebra el borde
uniform float trazo = 0.55;           // parte del período del punteado que lleva tinta
uniform float sesgo = 0.18;           // casillas hacia la cámara (para que el suelo no la tape)
uniform float rayado_alfa = 0.5;      // rayado de los rellenos (planos de obra)

varying vec3 wpos;

float hash(float n) { return fract(sin(n) * 43758.5453); }
float ruido(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash(i), hash(i + 1.0), f);
}

// El color de los vértices llega como se escribió (sRGB); el resto del juego trabaja en lineal.
vec3 lineal(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	v.xyz += normalize(-v.xyz) * sesgo;
	POSITION = PROJECTION_MATRIX * v;
}

void fragment() {
	float modo = UV2.x;
	float a = 0.0;
	float tinta = 1.0;
	if (modo > -0.5) {
		// Trazo: núcleo de tinta con el borde quebrado y un halo oscuro muy tenue alrededor.
		float d = abs(UV.y * 2.0 - 1.0);
		float n = nucleo * (1.0 + (ruido(UV.x * pincel_frec * 3.1 + 7.0) - 0.5) * rugosidad);
		float aa = clamp(fwidth(d), 0.05, 0.3);
		tinta = 1.0 - smoothstep(n - aa, n + aa * 0.5, d);
		float h = (1.0 - smoothstep(n, 1.0, d)) * halo_alfa;
		float carga = 1.0 - pincel * (1.0 - ruido(UV.x * pincel_frec));
		a = max(tinta * carga, h);
		if (modo > 0.0) {
			float ph = fract((UV.x - TIME * UV2.y) / modo);
			float sb = 0.08;
			a *= smoothstep(0.0, sb, ph) * (1.0 - smoothstep(trazo - sb, trazo, ph));
		}
	} else if (modo > -1.5) {
		// Relleno, con rayado diagonal opcional (el plano de obra).
		a = 1.0 - pincel * 0.5 * (1.0 - ruido((wpos.x - wpos.z) * pincel_frec));
		if (UV2.y > 0.0) {
			float r = fract((wpos.x + wpos.z) / UV2.y - TIME * 0.15);
			a += rayado_alfa * smoothstep(0.0, 0.12, r) * (1.0 - smoothstep(0.22, 0.34, r)) / max(COLOR.a, 0.05);
		}
	} else {
		// Banda que se apaga hacia adentro (el alcance, como una aguada en el borde).
		float k = 1.0 - clamp(UV.y, 0.0, 1.0);
		a = k * k * (1.0 - pincel * 0.5 * (1.0 - ruido(UV.x * pincel_frec)));
	}
	ALBEDO = mix(halo.rgb, lineal(COLOR.rgb), tinta);
	ALPHA = clamp(a * COLOR.a, 0.0, 1.0);
}

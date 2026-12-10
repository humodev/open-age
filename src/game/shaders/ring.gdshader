shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// Anillo (shape 0) o marco rectangular (shape 1) sobre un plano, en unidades de mundo.
// --- proceso/101 --- de pincel: la carga de pintura varía a lo largo del aro, el borde se quiebra
// apenas y lo rodea un halo oscuro muy tenue (se lee sobre suelos claros sin gritar en los oscuros).
// Un sesgo corto hacia la cámara evita que la ladera entierre medio aro; las figuras lo siguen tapando.
// Valores en data/interfaz.json → indicadores (tinta, aro, foco, clic…).
uniform vec4 color : source_color = vec4(1.0);
uniform int shape = 0;
uniform vec2 size = vec2(1.0);
uniform float thickness = 0.06;
uniform float fill = 0.0;
// Borde difuso en unidades de mundo (el aro fino de selección de proceso/76; 0: el de siempre).
uniform float soft = 0.0;
uniform vec4 halo : source_color = vec4(0.16, 0.13, 0.09, 1.0);
uniform float halo_alfa = 0.0;
uniform float pincel = 0.0;
uniform float pincel_frec = 1.7;
uniform float rugosidad = 0.0;
uniform float sesgo = 0.0;

float hash(float n) { return fract(sin(n) * 43758.5453); }
float ruido(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(hash(i), hash(i + 1.0), f);
}

void vertex() {
	if (sesgo > 0.0) {
		vec4 v = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
		v.xyz += normalize(-v.xyz) * sesgo;
		POSITION = PROJECTION_MATRIX * v;
	}
}

void fragment() {
	vec2 p = (UV - 0.5) * size;
	float a;
	float h = 0.0;
	// Recorrido a lo largo del borde (en unidades de mundo), para el pincel.
	float s = shape == 0 ? (atan(p.y, p.x) + 3.14159) * size.x * 0.5 : (p.x + p.y * 1.7);
	float carga = 1.0 - pincel * (1.0 - ruido(s * pincel_frec));
	float th = thickness * (1.0 + (ruido(s * pincel_frec * 3.1 + 7.0) - 0.5) * rugosidad);
	if (shape == 0) {
		float r = size.x * 0.5;
		float d = length(p);
		float aa = fwidth(d) + soft;
		a = smoothstep(r, r - aa, d) * smoothstep(r - th - aa, r - th, d);
		float c = r - th * 0.5;
		h = 1.0 - smoothstep(th * 0.5, th * 1.6 + aa, abs(d - c));
		a = a * carga;
		a += fill * smoothstep(r - th, r - th - aa, d);
	} else {
		vec2 hs = size * 0.5;
		vec2 q = abs(p);
		float outer = max(q.x - hs.x, q.y - hs.y);
		float inner = max(q.x - (hs.x - th), q.y - (hs.y - th));
		float aa = fwidth(outer) + soft;
		a = smoothstep(aa, -aa, outer) * smoothstep(-aa, aa, inner) * carga;
		h = 1.0 - smoothstep(th * 0.5, th * 1.6 + aa, abs(outer + th * 0.5));
		a += fill * smoothstep(aa, -aa, inner);
	}
	float k = clamp(a, 0.0, 1.0);
	float ha = h * halo_alfa;
	ALBEDO = mix(halo.rgb, color.rgb, k > 0.001 ? clamp(k / max(k + ha * (1.0 - k), 0.001), 0.0, 1.0) : 0.0);
	ALPHA = clamp(k * color.a + ha * color.a * (1.0 - k), 0.0, 1.0);
}

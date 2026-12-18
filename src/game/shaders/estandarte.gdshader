shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

// Estandartes de tela (proceso/121-estandartes-y-emblema; src/game/estandartes.gd). La pieza sale de
// Blender (tools/murallas/estandartes.py) con UV: u a lo ancho de la tela y v desde donde se sujeta.
// La tela de cada pueblo (tools/murallas/telas.py) trae el color de los tintes y la forma del borde
// en el alfa; la máscara dice dónde va el color del equipo, y ahí, adentro de `emblema_caja`, el
// emblema del jugador (la hoja de tools/murallas/emblemas.py). El viento mueve la tela en la z local
// (la normal del paño), más lejos de donde se sujeta. Solo imagen.
uniform sampler2D tela : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D mascara : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform sampler2D emblemas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 hoja = vec2(6.0, 3.0); // columnas y filas de la hoja de emblemas
uniform vec3 emblema_caja = vec3(0.5, 0.48, 0.6); // centro (u, v) y lado (en u)
uniform float aspecto = 1.5; // alto / ancho de la tela (384 / 256)
uniform bool girada = false; // bandera de asta: la tela va girada y el emblema se endereza
uniform vec3 tinta_clara : source_color = vec3(0.94, 0.9, 0.8);
uniform vec3 tinta_oscura : source_color = vec3(0.16, 0.13, 0.11);
uniform float umbral_tinta = 0.45; // luminancia del equipo desde la que el emblema va oscuro
uniform float viento_amp = 0.07;
uniform float viento_frec = 1.7;
uniform float viento_ondas = 1.6;
uniform float sombra_pliegue = 0.22;
uniform float luz_trasera = 0.35;
// Los índices: el asta usa kit_muro (tinte 0, suelo 1, tramo 2, equipo 3) en la misma instancia, y los
// parámetros por instancia van por índice: «equipo» tiene que caer en el mismo lugar.
instance uniform vec3 equipo : source_color, instance_index(3) = vec3(0.2, 0.42, 0.8);
instance uniform float emblema : instance_index(4) = -1.0;
instance uniform float fase : instance_index(5) = 0.0;

varying float pliegue;

void vertex() {
	float v = UV.y;
	float a = TIME * viento_frec + fase - v * viento_ondas * 6.2831 + UV.x * 1.3;
	float k = v * (0.6 + 0.4 * v);
	VERTEX.z += viento_amp * k * sin(a) + viento_amp * 0.35 * k * sin(a * 2.3 + 1.7);
	pliegue = cos(a) * k;
}

void fragment() {
	vec4 t = texture(tela, UV);
	float m = texture(mascara, UV).r;
	float lum = dot(t.rgb, vec3(0.3333));
	vec3 eq = equipo * clamp(lum / 0.6, 0.75, 1.25);
	vec3 col = mix(t.rgb, eq, m);
	if (emblema >= 0.0) {
		float s = max(emblema_caja.z, 0.01);
		float du = (UV.x - emblema_caja.x) / s;
		float dv = (UV.y - emblema_caja.y) * aspecto / s;
		vec2 e = girada ? vec2(dv, du) : vec2(du, dv);
		if (abs(e.x) < 0.5 && abs(e.y) < 0.5) {
			float n = floor(emblema + 0.5);
			vec2 celda = vec2(mod(n, hoja.x), floor(n / hoja.x));
			vec2 uv = (celda + e + 0.5) / hoja;
			float ea = texture(emblemas, uv).a * smoothstep(0.4, 0.9, m);
			float le = dot(equipo, vec3(0.2126, 0.7152, 0.0722));
			col = mix(col, le > umbral_tinta ? tinta_oscura : tinta_clara, ea);
		}
	}
	col *= 1.0 - sombra_pliegue * pliegue * 0.5;
	ALBEDO = col * mix(1.0, COLOR.r, 0.4);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.93;
	SPECULAR = 0.15;
	BACKLIGHT = col * luz_trasera;
}

// --- materiales (proceso/93-materiales-y-sonido) --- Material de un edificio local con capas de
// detalle de materiales reales (CC0, data/materiales_edificio.json) encima de su textura pintada.
//
// El color sigue siendo el del modelo (el gouache manda): el detalle multiplica su VALOR (juntas,
// fibras de la paja, vetas, grietas del barro) y suma relieve a la normal. Dos capas: muro (las
// caras de pie) y techo (las que miran arriba), en triplanar con coordenadas del mundo, así no
// dependen de las islas de UV de las proyecciones planas. Lo pintado con la máscara del equipo
// toma el color del jugador como equipo_3d.gdshader y el detalle de la tela.
// Reemplaza a WorldView._matte (mismos números: mate, rugoso, cara doble, tinte 1,18/1,15/1,1) y
// a equipo_3d en los edificios; con nivel 0 no se usa (el preset bajo queda como antes).
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D textura : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mapa_normal : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool usar_normal = false;
uniform float normal_k = 0.6;
uniform vec3 tinte : source_color = vec3(1.18, 1.15, 1.1);

// Color del equipo (como equipo_3d.gdshader, sin regiones).
uniform bool usar_mascara = false;
uniform sampler2D mascara : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform vec3 equipo : source_color = vec3(0.2, 0.42, 0.8);
uniform float luz_ref = 0.08;
uniform float brillo_max = 1.8;

// Capas de detalle: R = detalle del valor (0,5 = nada), G y B = normal.
uniform sampler2D det_muro : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D det_techo : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D det_tela : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 escala = vec3(0.7, 0.75, 2.0); // repeticiones por metro: muro, techo, tela
uniform vec3 fuerza = vec3(0.5, 0.6, 0.3);
uniform vec3 fuerza_normal = vec3(0.6, 0.7, 0.3);
uniform vec3 tono_muro = vec3(1.0);
uniform vec3 tono_techo = vec3(1.0);
uniform vec2 tinte_k = vec2(0.0, 0.0); // cuánto se corre el tono hacia el del material
uniform vec2 valor = vec2(1.0, 1.0); // --- proceso/125 --- cuánto se aclara muro y techo (la cal, la paja nueva), también de lejos
uniform float umbral_techo = 0.5;
uniform float suave_techo = 0.18;
uniform float nivel = 2.0; // 1 solo el color; 2 color y relieve
uniform float lejos = 60.0; // a esta distancia de la cámara el detalle ya se apagó

varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// Triplanar: devuelve (detalle, perturbación de la normal en el mundo) de una capa.
vec4 tri(sampler2D t, vec3 p, vec3 n, float k) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= max(w.x + w.y + w.z, 1e-4);
	vec3 sx = texture(t, p.zy * k).rgb;
	vec3 sy = texture(t, p.xz * k).rgb;
	vec3 sz = texture(t, p.xy * k).rgb;
	float d = sx.r * w.x + sy.r * w.y + sz.r * w.z;
	vec2 nx = sx.gb * 2.0 - 1.0;
	vec2 ny = sy.gb * 2.0 - 1.0;
	vec2 nz = sz.gb * 2.0 - 1.0;
	vec3 dn = w.x * vec3(0.0, nx.y, nx.x * sign(n.x))
			+ w.y * vec3(ny.x, 0.0, -ny.y * sign(n.y))
			+ w.z * vec3(nz.x * sign(n.z), nz.y, 0.0);
	return vec4(d, dn);
}

void fragment() {
	vec3 c = texture(textura, UV).rgb;
	float m = 0.0;
	vec3 o = c;
	if (usar_mascara) {
		m = texture(mascara, UV).r;
		float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
		float k = clamp(l / max(luz_ref, 0.001), 0.15, brillo_max);
		o = mix(c, equipo * k, m);
	}
	float dist = length(VERTEX);
	float cerca = 1.0 - smoothstep(lejos * 0.6, lejos, dist);
	if (nivel > 0.5 && cerca > 0.001) {
		vec3 n = normalize(w_nrm);
		float techo = smoothstep(umbral_techo - suave_techo, umbral_techo + suave_techo, n.y);
		vec4 a = tri(det_muro, w_pos, n, escala.x);
		vec4 b = tri(det_techo, w_pos, n, escala.y);
		vec4 t = tri(det_tela, w_pos, n, escala.z);
		float fa = fuerza.x * (1.0 - techo) * (1.0 - m);
		float fb = fuerza.y * techo * (1.0 - m);
		float ft = fuerza.z * m;
		// El valor del detalle multiplica el color propio (2·d: 0,5 no cambia nada).
		float mul = 1.0 + ((a.x * 2.0 - 1.0) * fa + (b.x * 2.0 - 1.0) * fb + (t.x * 2.0 - 1.0) * ft) * cerca;
		vec3 tono = mix(vec3(1.0), tono_muro, tinte_k.x * (1.0 - techo) * (1.0 - m))
				* mix(vec3(1.0), tono_techo, tinte_k.y * techo * (1.0 - m));
		o *= clamp(mul, 0.25, 1.8) * tono;
		if (nivel > 1.5) {
			vec3 dn = (a.yzw * fuerza_normal.x * (1.0 - techo) * (1.0 - m)
					+ b.yzw * fuerza_normal.y * techo * (1.0 - m)
					+ t.yzw * fuerza_normal.z * m) * cerca;
			NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(dn, 0.0)).xyz);
		}
	}
	if (nivel > 0.5) {
		float tc = smoothstep(umbral_techo - suave_techo, umbral_techo + suave_techo, normalize(w_nrm).y);
		o *= mix(mix(valor.x, valor.y, tc), 1.0, m); // lo del equipo no se aclara
	}
	ALBEDO = o * tinte;
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
	SPECULAR = 0.2;
	if (usar_normal) {
		NORMAL_MAP = texture(mapa_normal, UV).rgb;
		NORMAL_MAP_DEPTH = normal_k;
	}
}

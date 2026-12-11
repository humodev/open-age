shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

// Máquinas de asedio hechas a mano en Blender (proceso/116-sin-maquetas; src/game/asedio_modelo.gd).
// Como kit_muro.gdshader (el color de la superficie por la piel del pueblo × el tono y la oclusión
// horneados en COLOR, la capa de material real de proceso/93 en triplanar, el color del equipo en
// los paños), pero el triplanar va en el espacio del modelo: la máquina se mueve y la veta de la
// madera no se tiene que deslizar sobre ella. Sin apoyo en el suelo ni obra.
uniform vec3 color : source_color = vec3(0.5, 0.4, 0.3);
uniform bool es_equipo = false;
uniform sampler2D det : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool con_detalle = true;
uniform float escala = 1.0; // repeticiones por unidad del modelo
uniform float fuerza = 0.6;
uniform float fuerza_normal = 0.7;
uniform float rugosidad = 0.9;
uniform float metal = 0.0;
uniform float nivel = 2.0; // 1 solo el color del detalle; 2 color y relieve
uniform float lejos = 60.0;
uniform float mugre = 0.25; // cuánto oscurece el pie (barro de las ruedas)
instance uniform vec3 equipo : source_color = vec3(0.2, 0.42, 0.8);

varying vec3 l_pos;
varying vec3 l_nrm;

void vertex() {
	l_pos = VERTEX;
	l_nrm = NORMAL;
}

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
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec3 base = es_equipo ? equipo : color;
	vec3 o = base * COLOR.rgb;
	float cerca = 1.0 - smoothstep(lejos * 0.6, lejos, length(VERTEX));
	if (con_detalle && nivel > 0.5 && cerca > 0.001) {
		vec3 n = normalize(l_nrm);
		vec4 a = tri(det, l_pos, n, escala);
		o *= clamp(1.0 + (a.x * 2.0 - 1.0) * fuerza * cerca, 0.3, 1.7);
		if (nivel > 1.5) {
			vec3 dn_w = (MODEL_MATRIX * vec4(a.yzw, 0.0)).xyz;
			NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(dn_w * fuerza_normal * cerca, 0.0)).xyz);
		}
	}
	// Barro al pie (las ruedas y los largueros de abajo).
	o *= mix(1.0 - mugre, 1.0, smoothstep(0.0, 0.3, l_pos.y));
	ALBEDO = o;
	ROUGHNESS = rugosidad;
	METALLIC = metal;
	SPECULAR = 0.3;
}

shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

// Kit modular de murallas y empalizadas (proceso/100-modelos-mejores; src/game/muralla_kit.gd).
// Las piezas salen de Blender piedra por piedra, con la oclusión horneada en COLOR (tono de cada
// piedra × oclusión). Acá: el color base del estilo (data/arte_edades.json → muros, o el de la
// empalizada) por COLOR, la capa de material real en triplanar (R detalle, GB normal; las mismas
// texturas de proceso/93), mugre al pie y el apoyo en el suelo: cada vértice sube lo que sube el
// terreno a lo largo del tramo (suelo.xyz en el comienzo, el medio y el fin; tramo.xy, la x de
// comienzo y fin en la pieza) y la obra achica el alto (suelo.w). Así una sola malla por pieza
// sirve para todas las casillas, sin armar vértices en GDScript.
uniform vec3 color : source_color = vec3(0.6, 0.57, 0.52);
uniform bool es_equipo = false;
uniform sampler2D det : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool con_detalle = true;
uniform float escala = 1.0; // repeticiones por metro
uniform float fuerza = 0.6;
uniform float fuerza_normal = 0.7;
uniform float rugosidad = 0.9;
uniform float metal = 0.0;
uniform float nivel = 2.0; // 1 solo el color del detalle; 2 color y relieve
uniform float lejos = 60.0;
uniform float mugre = 0.35; // cuánto oscurece el pie (los primeros 40 cm)
uniform bool usa_tinte = false; // piedra, ladrillo y revoque toman el tinte del recinto
instance uniform vec3 tinte = vec3(1.0);
instance uniform vec4 suelo = vec4(0.0, 0.0, 0.0, 1.0);
instance uniform vec4 tramo = vec4(0.0, 1.0, 0.0, 0.0);
instance uniform vec3 equipo : source_color = vec3(0.2, 0.42, 0.8);

varying vec3 w_pos;
varying vec3 w_nrm;
varying float y_loc;

void vertex() {
	y_loc = VERTEX.y;
	if (VERTEX.y > 0.0) {
		VERTEX.y *= suelo.w;
	}
	float t = clamp((VERTEX.x - tramo.x) / max(tramo.y - tramo.x, 0.001), 0.0, 1.0);
	VERTEX.y += t < 0.5 ? mix(suelo.x, suelo.y, t * 2.0) : mix(suelo.y, suelo.z, t * 2.0 - 1.0);
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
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
	vec3 base = es_equipo ? equipo : (usa_tinte ? color * tinte : color);
	// COLOR viene en lineal del GLB: tono de la piedra × oclusión (≈ 0,9 en una piedra media).
	vec3 o = base * COLOR.rgb;
	float cerca = 1.0 - smoothstep(lejos * 0.6, lejos, length(VERTEX));
	if (con_detalle && nivel > 0.5 && cerca > 0.001) {
		vec3 n = normalize(w_nrm);
		vec4 a = tri(det, w_pos, n, escala);
		o *= clamp(1.0 + (a.x * 2.0 - 1.0) * fuerza * cerca, 0.3, 1.7);
		if (nivel > 1.5) {
			NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(a.yzw * fuerza_normal * cerca, 0.0)).xyz);
		}
	}
	// Mugre y humedad al pie.
	o *= mix(1.0 - mugre, 1.0, smoothstep(-0.02, 0.4, y_loc));
	ALBEDO = o;
	ROUGHNESS = rugosidad;
	METALLIC = metal;
	SPECULAR = 0.3;
}

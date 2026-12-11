shader_type spatial;
render_mode diffuse_burley, cull_disabled, specular_schlick_ggx;

// Matas de las granjas (proceso/109; src/game/granjas.gd): una MultiMesh por campo, una malla por
// cultivo de alto 1 (la instancia la escala al alto del cultivo). UV2.x: alto relativo del vértice;
// COLOR.rgb: sombra al pie; COLOR.a: 1 en espigas, panojas, flores y mazorcas.
// INSTANCE_CUSTOM.r: orden de cosecha (hilera por hilera); .g: azar de la mata.
// Etapa por instancia (BaseLinda): crece (alto), madura (color de maduro y espigas a la vista),
// cosecha (las de orden menor quedan en rastrojo) y seco (sin trabajar).
uniform vec3 hoja : source_color = vec3(0.31, 0.54, 0.2);
uniform vec3 maduro : source_color = vec3(0.65, 0.6, 0.29);
uniform vec3 espiga : source_color = vec3(0.88, 0.76, 0.35);
uniform vec3 rastrojo : source_color = vec3(0.69, 0.6, 0.38);
uniform float viento = 1.0;
uniform float rastrojo_alto = 0.14;
uniform vec2 viento_dir = vec2(0.8, 0.6);
instance uniform float crece = 1.0;
instance uniform float madura = 0.0;
instance uniform float cosecha = 0.0;
instance uniform float seco = 0.0;

varying float v_cort;
varying float v_cab;
varying float v_az;

void vertex() {
	float orden = INSTANCE_CUSTOM.r;
	float az = INSTANCE_CUSTOM.g;
	v_az = az;
	float cort = step(orden, cosecha - 0.0001);
	v_cort = cort;
	v_cab = COLOR.a;
	float h = UV2.x;
	// Alto: la etapa (con un poco de azar entre matas) o el rastrojo; de chicas, más finas.
	float k = mix(clamp(crece * (0.8 + 0.4 * az), 0.02, 1.15), rastrojo_alto * (0.7 + 0.6 * az), cort);
	// Las espigas recién se ven al madurar (antes, apenas un brote verde arriba).
	float kc = mix(1.0, mix(0.25, 1.0, madura), COLOR.a) * (1.0 - cort * COLOR.a);
	VERTEX.y *= k;
	VERTEX.xz *= mix(0.45, 1.0, clamp(k, 0.0, 1.0)) * mix(1.0, kc, COLOR.a);
	// Viento: se dobla con el cuadrado del alto (mundo), con ráfagas que recorren el mapa.
	vec3 o = MODEL_MATRIX[3].xyz;
	float t = TIME;
	float rafaga = sin(dot(o.xz, viento_dir) * 0.35 - t * 1.4) * 0.5 + 0.5;
	float vaiven = sin(t * 2.1 + o.x * 1.7 + o.z * 1.3 + az * 6.0) * 0.45 + rafaga * 0.9;
	float hh = h * k;
	vec3 off = vec3(viento_dir.x, 0.0, viento_dir.y) * vaiven * hh * hh * 0.22 * viento * (1.0 - cort);
	float s2 = dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz);
	VERTEX += (vec4(off, 0.0) * MODEL_MATRIX).xyz / max(s2, 0.0001);
	// Luz pareja con el suelo: la normal se acerca a la de arriba (sin caras negras).
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.45));
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec3 h = mix(hoja, maduro, madura) * (0.9 + 0.2 * v_az);
	vec3 c = mix(h, mix(hoja * 1.1, espiga, madura), v_cab);
	c = mix(c, rastrojo * (0.85 + 0.25 * v_az), v_cort);
	c = mix(c, rastrojo * 0.9, seco * (1.0 - v_cort));
	ALBEDO = c * COLOR.rgb;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	BACKLIGHT = vec3(0.25) * (1.0 - v_cort);
}

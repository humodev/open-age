// Viento de la vegetación de tarjetas (proceso/78-realismo-2; data/arte_vegetacion.json → viento).
// Lo comparten la corteza y las hojas, así el tronco y la copa se doblan juntos: la planta se
// dobla con el cuadrado del alto (casillas, en el espacio del modelo) y tiene ráfagas que
// recorren el mapa; las hojas además aletean (peso en UV2.x).
uniform float viento_tronco = 0.035;
uniform float viento_hojas = 0.05;
uniform float viento_vel = 1.0;
uniform vec2 viento_dir = vec2(0.8, 0.6);

// Desplazamiento del vértice en el espacio del modelo.
vec3 viento(vec3 v, vec3 n, float aleteo, mat4 model) {
	vec3 o = model[3].xyz;
	float t = TIME * viento_vel;
	float rafaga = sin(dot(o.xz, viento_dir) * 0.09 - t * 1.1) * 0.5 + 0.5;
	float vaiven = sin(t * 0.9 + o.x * 0.37 + o.z * 0.21) * 0.55 + rafaga * 0.8;
	float h = max(v.y, 0.0);
	vec3 off = vec3(viento_dir.x, 0.0, viento_dir.y) * vaiven * h * h * viento_tronco;
	// Del mundo al espacio del modelo (giro en Y y escala casi pareja).
	float s2 = dot(model[0].xyz, model[0].xyz);
	vec3 d = (vec4(off, 0.0) * model).xyz / max(s2, 0.0001);
	float al = sin(t * 3.1 + dot(v, vec3(5.1, 3.7, 4.3)) + o.x) * (0.5 + rafaga * 0.7);
	return v + d + n * al * aleteo * viento_hojas;
}

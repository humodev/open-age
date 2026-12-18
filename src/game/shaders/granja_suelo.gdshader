shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

// Suelo de las granjas (proceso/109; src/game/granjas.gd): tierra arada con textura PBR de Poly
// Haven (farm_soil empaquetada: R detalle, GB normal) y surcos con relieve que dibuja el
// sombreador, con el mismo paso que las hileras de matas (las matas van sobre los lomos). La
// malla sigue el terreno (Piezas.campo). UV: posición en el campo (x a lo largo de los surcos,
// y de través); UV2: tamaño del campo. UV2.x < 0: el lindero y las estacas (color del vértice).
// Desde lejos las matas se dejan de dibujar y el suelo toma el color del cultivo (canopia) según
// la etapa, que BaseLinda pasa por instancia: crece, madura, cosecha (hileras cortadas) y seco.
uniform sampler2D t_tierra : filter_linear_mipmap, repeat_enable;
uniform vec3 claro : source_color = vec3(0.54, 0.42, 0.28);
uniform vec3 oscuro : source_color = vec3(0.29, 0.2, 0.14);
uniform float escala = 0.77;
uniform float relieve = 0.9;
uniform float surcos = 0.26;
uniform float margen = 0.13;
uniform vec3 lindero_color : source_color = vec3(0.61, 0.52, 0.38);
uniform vec3 hoja : source_color = vec3(0.31, 0.54, 0.2);
uniform vec3 maduro : source_color = vec3(0.65, 0.6, 0.29);
uniform vec3 rastrojo : source_color = vec3(0.69, 0.6, 0.38);
uniform float canopia = 0.55;
uniform float lejos = 110.0;
uniform bool al_voleo = false;
uniform bool agua = false;
uniform vec3 agua_color : source_color = vec3(0.31, 0.4, 0.31);
uniform float agua_canopia = 1.0; // --- proceso 120 (T2) --- cuánto tapa la canopia el agua de cerca
uniform float bordo = 0.14;
uniform int panos = 2;
instance uniform float crece = 0.1;
instance uniform float madura = 0.0;
instance uniform float cosecha = 0.0;
instance uniform float seco = 0.0;

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Distancia a la línea de bordo más cercana en una coordenada del paño (0..t).
float dist_bordo(float x, float t) {
	float p = float(panos);
	float paso = (t - bordo) / p;
	float k = clamp(floor((x - bordo * 0.5) / paso + 0.5), 0.0, p);
	return abs(x - (bordo * 0.5 + k * paso));
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	vec3 tx = texture(t_tierra, wpos.xz * escala).rgb;
	float det = tx.r * 2.0;
	vec2 nd = (tx.gb - 0.5) * 2.0;
	if (UV2.x < 0.0) {
		// Lindero y estacas: su color, con el grano de la tierra.
		ALBEDO = COLOR.rgb * (0.7 + 0.2 * det);
		NORMAL_MAP = vec3(nd * 0.6 * 0.5 + 0.5, 1.0);
		ROUGHNESS = 0.95;
		SPECULAR = 0.2;
	} else {
		vec2 uv = UV;
		vec2 tam = UV2;
		float rough = 0.96;
		float spec = 0.22;
		// Surcos: el mismo reparto de hileras que Granjas.hileras.
		float n = max(1.0, floor((tam.y - 2.0 * margen) / max(surcos, 0.01)));
		float y0 = (tam.y - n * surcos) * 0.5;
		float lomo = 0.5;
		float pend = 0.0;
		float fila = 0.0;
		bool adentro = uv.y > y0 && uv.y < tam.y - y0 && uv.x > margen && uv.x < tam.x - margen;
		if (surcos > 0.0 && adentro) {
			float r = (uv.y - y0) / surcos;
			float s = fract(r);
			fila = clamp(floor(r) / n, 0.0, 1.0);
			lomo = 0.5 - 0.5 * cos(s * 6.2831853);
			pend = sin(s * 6.2831853); // derivada del perfil: inclina la normal de través
			if (al_voleo) {
				lomo = mix(0.55, lomo, 0.35);
				pend *= 0.35;
			}
		}
		vec3 col = mix(oscuro, claro, lomo) * (0.6 + 0.55 * det);
		// Borde del campo (afuera de las hileras): tierra pisada.
		float e = min(min(uv.x, tam.x - uv.x), min(uv.y, tam.y - uv.y));
		float borde = 1.0 - smoothstep(margen * 0.6, margen * 1.2, e);
		col = mix(col, lindero_color * (0.7 + 0.25 * det), borde * 0.6);
		// Normal: el grano de la textura y la pendiente del surco (de través).
		vec3 nm = vec3(nd * 0.8, 1.0);
		nm.y += pend * relieve * (1.0 - borde);
		// UV.y crece de través: la tangente de la malla es la de UV.x.
		NORMAL_MAP = normalize(vec3(nm.x, nm.y, 1.0)) * 0.5 + 0.5;
		NORMAL_MAP_DEPTH = 1.0;
		// Agua del arrozal entre los bordos.
		if (agua) {
			float b = min(dist_bordo(uv.x, tam.x), dist_bordo(uv.y, tam.y));
			float dentro = smoothstep(bordo * 0.45, bordo * 0.8, b);
			vec3 ag = agua_color * (0.85 + 0.25 * det);
			col = mix(col * 0.8, ag, dentro * 0.9);
			rough = mix(rough, 0.12, dentro);
			spec = mix(spec, 0.6, dentro);
			NORMAL_MAP = mix(NORMAL_MAP, vec3(0.5, 0.5, 1.0), dentro * 0.85);
			fila = clamp((uv.y - bordo) / max(tam.y - 2.0 * bordo, 0.01), 0.0, 1.0);
			adentro = true;
			lomo = dentro;
		}
		// Canopia: el color del cultivo sobre los lomos, más desde lejos (donde no hay matas).
		float dist = length(CAMERA_POSITION_WORLD - wpos);
		float k_lejos = smoothstep(lejos * 0.55, lejos * 0.95, dist);
		float cubre = adentro ? canopia * (0.35 + 0.65 * k_lejos) * smoothstep(0.05, 0.6, crece) : 0.0;
		if (agua) {
			cubre *= mix(agua_canopia, 1.0, k_lejos); // de cerca se ve el agua entre las matas
		}
		vec3 cult = mix(hoja, maduro, madura);
		bool cortada = fila < cosecha;
		if (cortada) {
			cult = rastrojo;
			cubre *= 0.6;
		}
		cult = mix(cult, rastrojo * 0.95, seco);
		col = mix(col, cult * (0.75 + 0.3 * det), cubre * (0.4 + 0.6 * lomo));
		ALBEDO = col * COLOR.rgb;
		ROUGHNESS = rough;
		SPECULAR = spec;
	}
}

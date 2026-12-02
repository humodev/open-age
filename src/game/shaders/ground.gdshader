shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Suelo con mezcla de materiales (docs/10, "Materiales del suelo"; etapa 16):
// pasto, manchas de pasto alto, pasto seco por bioma, tierra pisada, barro y
// orilla húmeda, lecho bajo el agua y roca triplanar en laderas y al pie de los
// peñascos. Los tintes por bioma vienen de data/ambiente.json. Texturas CC0
// (assets/CREDITOS.md).
uniform sampler2D t_grass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_dry : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_mud : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_rock : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D n_grass : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D n_dirt : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D n_rock : hint_normal, filter_linear_mipmap, repeat_enable;
// Mezcla por casilla: R tierra pisada, G barro (cerca del agua), B pasto seco.
uniform sampler2D splat : filter_linear;
// R manchas de pasto alto, G pedregal al pie de los peñascos.
uniform sampler2D splat2 : filter_linear;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
// Niebla: 0 sin explorar, 1 explorado, 2 visible (bytes crudos de SimFog).
uniform sampler2D fog_tex : filter_linear;
uniform bool fog_on = false;
uniform float map_size = 128.0;
uniform float grid_alpha = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 dry_tint : source_color = vec3(1.0);
uniform vec3 dirt_tint : source_color = vec3(1.0);
uniform vec3 rock_tint : source_color = vec3(1.0);
uniform vec3 lush_col : source_color = vec3(0.56, 0.66, 0.38);
uniform float wet_k = 0.55;
uniform float tex_scale = 0.22;
// Caminos pintados (proceso/64; WorldView._pintar_caminos): R losas del empedrado, G huella de
// tierra; cada píxel, 0,5 en el borde y más hacia el eje.
uniform sampler2D road_tex : filter_linear;
uniform bool road_on = false;
uniform vec3 road_stone : source_color = vec3(0.65, 0.6, 0.53);
uniform vec3 road_joint : source_color = vec3(0.37, 0.34, 0.29);
uniform vec3 road_earth : source_color = vec3(0.56, 0.45, 0.32);
uniform float road_kerb = 0.14;
// Valor y saturación del suelo (proceso/59, nota de arte 2: el suelo un punto más oscuro y menos
// saturado que los edificios; data/ambiente.json → suelo).
uniform float suelo_valor = 1.0;
uniform float suelo_sat = 1.0;
uniform float suelo_calvas = 0.0; // proceso/76: fuerza de las calvas de tierra en el pasto
uniform float lecho_valor = 1.0; // proceso/76: valor del lecho bajo el agua (más oscuro, agua más honda)
// Borde del mapa (proceso/76, como AoE4): el paisaje sigue afuera (BordeMapa), una línea
// pintada marca el límite y todo se oscurece hasta el negro entre borde_desde y borde_hasta
// casillas fuera del mapa (data/ambiente.json → borde).
uniform float borde_desde = 0.0;
uniform float borde_hasta = 22.0;
uniform vec4 borde_linea : source_color = vec4(0.94, 0.89, 0.77, 0.6);
uniform float borde_linea_ancho = 0.3;
uniform float borde_desaturar = 0.45;
uniform float borde_salto = 0.35; // cuánto se oscurece de una al cruzar la línea

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// Muestra a dos escalas mezcladas por ruido para disimular la repetición; de
// lejos pasa a una escala más grande, que es donde más se nota el mosaico.
vec3 detiled(sampler2D t, vec2 uv, float n, float far) {
	vec3 b = texture(t, uv * 0.43 + vec2(0.31, 0.77)).rgb;
	vec3 near_c = far < 0.99 ? mix(texture(t, uv).rgb, b, smoothstep(0.3, 0.7, n)) : b;
	vec3 far_c = far > 0.01 ? mix(b, texture(t, uv * 0.17 + vec2(0.61, 0.23)).rgb, 0.5) : b;
	return mix(near_c, far_c, far);
}

float luma(vec3 c) {
	return dot(c, vec3(0.3, 0.55, 0.15));
}

vec2 rh22(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}

// Losas: (distancia al borde de la losa, valor de la losa).
vec2 losas(vec2 p) {
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float f1 = 8.0;
	float f2 = 8.0;
	vec2 cell = vec2(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = rh22(ip + g) * 0.75 + 0.125;
			float d = length(g + o - fp);
			if (d < f1) {
				f2 = f1;
				f1 = d;
				cell = ip + g;
			} else if (d < f2) {
				f2 = d;
			}
		}
	}
	return vec2(f2 - f1, rh22(cell).x);
}

void fragment() {
	vec2 p = wpos.xz;
	vec2 uv = p * tex_scale;
	float far = smoothstep(28.0, 75.0, length(VERTEX));
	float n_big = texture(noise_tex, p * 0.008).r;
	float n_mac = texture(noise_tex, p * 0.023 + vec2(0.13, 0.71)).r;
	float n_mid = texture(noise_tex, p * 0.06 + vec2(0.5)).r;
	float n_fine = texture(noise_tex, p * 0.35).r;
	vec4 sp = texture(splat, p / map_size);
	vec2 sp2 = texture(splat2, p / map_size).rg;
	// Afuera del mapa las mezclas se estiran desde la orilla: se apagan de a poco (la tierra
	// pisada y el barro no siguen en rayas; el pasto seco sí, que es paisaje).
	vec2 o_out = max(max(-p, p - vec2(map_size)), vec2(0.0));
	float d_out = length(o_out);
	float k_out = smoothstep(0.0, 5.0, d_out);
	sp.rg *= 1.0 - k_out;
	sp2 *= 1.0 - k_out;

	vec3 col = detiled(t_grass, uv, n_mid, far);
	vec3 nrm = texture(n_grass, uv).rgb;
	// Manchas de pasto alto: más verde y más oscuro, con borde irregular.
	float lush = smoothstep(0.2, 0.75, sp2.r + (n_fine - 0.5) * 0.35);
	col = mix(col, col * lush_col * 1.75, lush * 0.65);
	// Pasto seco por bioma y altura, con bordes irregulares.
	float dry = clamp(sp.b + (n_big - 0.5) * 0.8 + wpos.y * 0.06 - lush * 0.3, 0.0, 1.0);
	float dw = smoothstep(0.35, 0.8, dry);
	if (dw > 0.001) {
		col = mix(col, detiled(t_dry, uv * 0.9, n_mid, far) * dry_tint, dw);
	}
	// Variación grande de tono, para que el llano no sea un solo verde.
	col *= mix(vec3(0.86, 0.9, 0.86), vec3(1.08, 1.06, 0.98), n_mac);
	// --- realismo (proceso/76) --- calvas de tierra entre el pasto, como el AoE4: manchas grandes
	// de borde roto donde el pasto ralea y asoma la tierra (suelo_calvas, data/ambiente.json).
	if (suelo_calvas > 0.001) {
		float nb2 = texture(noise_tex, p * 0.031 + vec2(0.77, 0.19)).r;
		float calva = smoothstep(0.56, 0.74, nb2 + (n_fine - 0.5) * 0.3 + (n_mid - 0.5) * 0.15) * (1.0 - lush);
		if (calva > 0.001) {
			vec3 tierra = detiled(t_dirt, uv * 0.95, n_mid, far) * dirt_tint * vec3(0.92, 0.9, 0.86);
			col = mix(col, mix(col, tierra, 0.75), calva * suelo_calvas);
		}
	}
	// Barro en las orillas.
	float mud = smoothstep(0.25, 0.7, sp.g + (n_fine - 0.5) * 0.5);
	if (mud > 0.001) {
		col = mix(col, detiled(t_mud, uv * 1.2, n_mid, far), mud);
	}
	// Tierra pisada alrededor de edificios, caminos y bases (rojiza en la selva).
	float dirt = smoothstep(0.3, 0.62, sp.r + (n_fine - 0.5) * 0.45 + (n_mid - 0.5) * 0.2);
	vec3 dirt_c = vec3(0.0);
	float under = smoothstep(-0.2, -0.32, wpos.y);
	// Franja húmeda: la casilla que toca el agua y lo que está a ras de ella.
	float wet = smoothstep(0.5, 0.9, sp.g + (n_fine - 0.5) * 0.3) * smoothstep(0.38, -0.08, wpos.y);
	if (dirt > 0.001 || under > 0.001 || wet > 0.001) {
		dirt_c = detiled(t_dirt, uv * 1.1, n_mid, far) * dirt_tint;
		col = mix(col, dirt_c, dirt);
		nrm = mix(nrm, texture(n_dirt, uv * 1.1).rgb, dirt);
	}
	// Roca triplanar en laderas y barrancos, mezclada por la altura de la piedra
	// para que el borde siga las grietas; pedregal al pie de los peñascos.
	float slope = 1.0 - wnorm.y;
	float rk0 = slope + (n_mid - 0.5) * 0.12;
	float scree = sp2.g * smoothstep(0.35, 0.65, n_fine + sp2.g * 0.3);
	float rk = 0.0;
	if (rk0 > 0.08 || scree > 0.001) {
		vec3 w = pow(abs(wnorm), vec3(4.0));
		w /= (w.x + w.y + w.z);
		vec3 rock = texture(t_rock, wpos.zy * 0.25).rgb * w.x + texture(t_rock, p * 0.25).rgb * w.y + texture(t_rock, wpos.xy * 0.25).rgb * w.z;
		rock *= rock_tint;
		float rl = luma(rock);
		rk = smoothstep(0.12, 0.3, rk0 + (rl - 0.4) * 0.25);
		rk = max(rk, scree * 0.85);
		col = mix(col, rock, rk);
		col *= 1.0 - 0.18 * rk * smoothstep(0.45, 0.2, rl); // grietas más oscuras
		nrm = mix(nrm, texture(n_rock, p * 0.25).rgb, rk);
	}
	// Orilla húmeda: tierra oscura y brillante en la franja que toca el agua.
	wet *= 1.0 - rk * 0.5;
	col = mix(col, dirt_c * vec3(0.8, 0.74, 0.64), wet * 0.7); // barro
	col *= mix(1.0, 1.0 - wet_k, wet);
	// Lecho bajo el agua: arena y canto rodado en lo bajo, oscuro en lo hondo.
	if (under > 0.001) {
		vec3 sand = mix(dirt_c, vec3(luma(dirt_c)), 0.3) * vec3(1.05, 1.0, 0.86);
		vec3 pebbles = texture(t_rock, p * 0.9 + vec2(0.37, 0.11)).rgb * vec3(1.0, 0.97, 0.9);
		sand = mix(sand, pebbles, smoothstep(0.35, 0.65, n_mid) * 0.7 + 0.2);
		col = mix(col, sand * lecho_valor, under * 0.7);
		col *= mix(1.0, 0.5, smoothstep(-0.45, -0.85, wpos.y));
	}
	col *= tint.rgb;
	col = mix(vec3(luma(col)), col, suelo_sat) * suelo_valor;
	// Caminos: huella de tierra con dos rodadas y empedrado de losas con cordón de piedras.
	if (road_on && d_out < 0.5) {
		vec2 rd = texture(road_tex, p / map_size).rg;
		float tr = smoothstep(0.5, 0.64, rd.g + (n_fine - 0.5) * 0.22);
		if (tr > 0.001) {
			vec3 tc = detiled(t_dirt, uv * 1.3, n_mid, far) * road_earth * 1.55;
			float rod = smoothstep(0.62, 0.7, rd.g) * smoothstep(0.86, 0.78, rd.g);
			tc *= 1.0 - 0.18 * rod;
			col = mix(col, tc, tr * 0.92);
			nrm = mix(nrm, texture(n_dirt, uv * 1.3).rgb, tr);
		}
		float pv = smoothstep(0.5, 0.53, rd.r + (n_fine - 0.5) * 0.03);
		if (pv > 0.001) {
			float kerb = 1.0 - smoothstep(0.5 + road_kerb, 0.53 + road_kerb, rd.r);
			vec2 l = losas(p * mix(7.5, 4.5, kerb));
			float junta = 1.0 - smoothstep(0.05, 0.13, l.x);
			vec3 st = road_stone * (0.78 + 0.38 * l.y) * (0.75 + 0.55 * luma(texture(t_rock, p * 0.6).rgb));
			st *= mix(1.0, 0.8, kerb);
			vec3 pc = mix(st, road_joint, junta * 0.85);
			col = mix(col, pc, pv);
			nrm = mix(nrm, mix(vec3(0.5, 0.5, 1.0), texture(n_rock, p * 0.6).rgb, 0.5), pv);
		}
	}
	// Grilla de construcción.
	vec2 g = abs(fract(p) - 0.5);
	float gw = fwidth(p.x) * 1.2;
	float line = smoothstep(0.5 - gw, 0.5, max(g.x, g.y));
	float inside = step(0.0, p.x) * step(0.0, p.y) * step(p.x, map_size) * step(p.y, map_size);
	col = mix(col, vec3(1.0), line * grid_alpha * inside);
	// Fuera del mapa (proceso/76): una pincelada marca el límite (ancho y fuerza que cambian a lo
	// largo, como un trazo) y afuera el paisaje se apaga y se oscurece hasta el negro; el borde
	// del oscurecido también tiembla, para que no sea una regla.
	float sd = d_out > 0.0 ? d_out : -min(min(p.x, p.y), min(map_size - p.x, map_size - p.y));
	float along = (abs(o_out.x) > abs(o_out.y) || (d_out <= 0.0 && min(p.x, map_size - p.x) < min(p.y, map_size - p.y))) ? p.y : p.x;
	float pres = texture(noise_tex, vec2(along * 0.045, 0.37)).r;
	float pres2 = texture(noise_tex, vec2(along * 0.21, 0.71)).r;
	float lw = borde_linea_ancho * (0.55 + 0.9 * pres);
	float lc = sd + (pres2 - 0.5) * 0.18;
	float stroke = (1.0 - smoothstep(lw * 0.35, lw * 0.5 + fwidth(sd), abs(lc))) * smoothstep(0.15, 0.5, pres * 0.6 + pres2 * 0.6);
	float dd = d_out + (n_mid - 0.5) * 2.4 + (n_fine - 0.5) * 0.8;
	float dark = smoothstep(borde_desde, borde_hasta, dd);
	col = mix(col, vec3(luma(col)), borde_desaturar * smoothstep(0.0, 3.0, d_out));
	col *= (1.0 - dark) * (1.0 - dark) * (1.0 - borde_salto * smoothstep(0.0, 1.2, d_out));
	float line_light = 1.0;
	if (fog_on) {
		float f = texture(fog_tex, p / map_size).r * 255.0 / 2.0;
		float light = f < 0.5 ? mix(0.04, 0.42, f * 2.0) : mix(0.42, 1.0, (f - 0.5) * 2.0);
		col *= light;
		line_light = max(light, 0.3); // el límite se adivina también en lo no explorado
	}
	col = mix(col, borde_linea.rgb * mix(0.6, 1.0, pres2) * line_light, stroke * borde_linea.a);
	ALBEDO = col;
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = mix(0.7, 0.35, far);
	ROUGHNESS = mix(0.93, 0.32, wet);
	SPECULAR = mix(0.5, 0.65, wet);
}

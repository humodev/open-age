shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Suelo con mezcla de materiales (docs/10, "Materiales del suelo"; etapa 16):
// pasto, manchas de pasto alto, pasto seco por bioma, tierra pisada, barro y
// orilla húmeda, lecho bajo el agua y roca triplanar en laderas y al pie de los
// peñascos. Los tintes por bioma vienen de data/ambiente.json. Texturas CC0
// (assets/CREDITOS.md).
// --- realismo 2 (proceso/78) --- PBR del suelo en dos Texture2DArray (tools/suelo_pbr.py, Poly
// Haven CC0): capas 0 pasto, 1 pasto seco, 2 tierra (calvas), 3 tierra pisada, 4 roca, 5 arena,
// 6 barro, 7 orilla de canto rodado. suelo_c: RGB color, A altura; suelo_n: RG normal, B
// rugosidad, A oclusión. calidad: 0 bajo (una muestra por capa, roca plana, sin detalle cercano),
// 1 medio (mezcla por altura, roca triplanar en laderas), 2 alto (más la normal de detalle de cerca).
uniform sampler2DArray suelo_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray suelo_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int calidad = 2;
uniform float tex_pbr = 0.45; // repeticiones por casilla (una cada 2,2 casillas)
uniform float detalle_k = 3.7; // escala de la normal de detalle de cerca
uniform float detalle_hasta = 26.0; // metros de cámara hasta donde se ve la normal de detalle
uniform float altura_k = 1.4; // cuánto manda la altura de cada capa en los bordes de la mezcla
uniform float macro_k = 0.16; // variación grande de valor (rompe la repetición de lejos)
// Mezcla por casilla: R tierra pisada, G barro (cerca del agua), B pasto seco.
uniform sampler2D splat : filter_linear;
// R manchas de pasto alto, G pedregal al pie de los peñascos; B cascajo alrededor de la piedra y la
// riqueza, A suelo desnudo alrededor de árboles y bayas (proceso/115).
uniform sampler2D splat2 : filter_linear;
// --- proceso 115 --- (suelo en mosaico, como el AoE4) manchas grandes de cuatro materiales sobre
// el pasto: tierra húmeda oscura, arena, musgo y ocre seco. mos_k: cuánto cubre cada uno (0–1);
// cada color tiñe una capa del arreglo (barro, arena, pasto, pasto seco). data/ambiente.json → mosaico.
uniform vec4 mos_k = vec4(0.0);
uniform vec3 mos_humeda : source_color = vec3(1.0);
uniform vec3 mos_arena : source_color = vec3(1.0);
uniform vec3 mos_musgo : source_color = vec3(1.0);
uniform vec3 mos_ocre : source_color = vec3(1.0);
uniform vec4 mos_v = vec4(1.0); // valor de cada material (más claro o más oscuro que su capa)
uniform float mos_escala = 0.025; // 1 / tamaño de las manchas en casillas
uniform float mos_borde = 0.12;
// --- proceso/130 --- por material: cuánto más ancho es su borde (mos_bk, × mos_borde) y lo más que
// tapa (mos_a, 0–1: la tierra húmeda deja asomar el pasto y no se lee como un agujero).
uniform vec4 mos_bk = vec4(1.0);
uniform vec4 mos_a = vec4(1.0);
uniform vec3 casc_col : source_color = vec3(1.0);
uniform float casc_k = 0.0;
uniform vec3 desn_col : source_color = vec3(1.0);
uniform float desn_k = 0.0;
// Sendas que se forman con el tránsito (splat.a; BaseLinda): tierra apisonada.
uniform vec3 senda_col : source_color = vec3(1.0);
uniform float senda_k = 0.0;
uniform float senda_umbral = 0.18;
uniform float senda_borde = 0.22; // --- proceso 120 (T1) --- ancho del borde de la senda
uniform float senda_eje = 0.0; // cuánto se oscurece el eje (donde más se pisó)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
// Niebla: 0 sin explorar, 1 explorado, 2 visible (bytes crudos de SimFog); proceso/72.
#include "res://src/game/shaders/niebla.gdshaderinc"
uniform float map_size = 128.0;
uniform float grid_alpha = 0.0;
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 dry_tint : source_color = vec3(1.0);
uniform vec3 dirt_tint : source_color = vec3(1.0);
uniform vec3 rock_tint : source_color = vec3(1.0);
uniform vec3 lush_col : source_color = vec3(0.56, 0.66, 0.38);
uniform float wet_k = 0.55;
// --- proceso/126 --- orilla por bioma (data/ambiente.json → agua.orilla): arena mojada o barro
uniform vec3 orilla_col : source_color = vec3(0.42, 0.35, 0.26);
uniform float orilla_k = 0.0;
uniform float orilla_alto = 0.38; // hasta qué altura sobre el agua llega la franja
uniform float orilla_desde = 0.5; // cercanía al agua (mezcla G) desde la que empieza
// Caminos pintados (proceso/64; WorldView._pintar_caminos): R losas del empedrado, G huella de
// tierra; cada píxel, 0,5 en el borde y más hacia el eje.
uniform sampler2D road_tex : filter_linear;
uniform bool road_on = false;
uniform vec3 road_stone : source_color = vec3(0.65, 0.6, 0.53);
uniform vec3 road_joint : source_color = vec3(0.37, 0.34, 0.29);
uniform vec3 road_earth : source_color = vec3(0.56, 0.45, 0.32);
uniform float road_kerb = 0.14;
// --- proceso 120 (M4) --- escalinatas del Qhapaq Ñan en las laderas (edades III y IV, losa >= 0,5):
// gradas a altura constante (las curvas de nivel cruzan el camino), solo donde el suelo se inclina.
uniform float road_escalon = 0.09; // alto de cada grada (mundo)
uniform float road_escalon_desde = 0.1; // pendiente (seno: largo de normal.xz) desde la que aparecen
uniform float road_escalon_k = 0.0; // fuerza (0: sin escalinatas)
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

// --- proceso 115 --- Máscara de una mancha del mosaico: ruido a dos escalas, cubre más o menos k.
float mancha(vec2 p, float k, vec2 off, float nf, float bk) {
	if (k <= 0.001) {
		return 0.0;
	}
	float m = texture(noise_tex, p * mos_escala + off).r * 0.72 + texture(noise_tex, p * mos_escala * 2.9 + off.yx).r * 0.28;
	m = (m - 0.5) * 2.4 + 0.5 + (nf - 0.5) * 0.14; // la mezcla de dos ruidos se junta cerca de 0,5: se abre
	float t = 0.85 - k * 0.9;
	return smoothstep(t, t + mos_borde * bk, m);
}

// Muestra de una capa a dos escalas mezcladas por ruido para disimular la repetición; de lejos
// pasa a una escala más grande, que es donde más se nota el mosaico. En calidad 0, una sola.
vec4 capa(float l, vec2 uv, float n, float far) {
	vec4 b = texture(suelo_c, vec3(uv * 0.43 + vec2(0.31, 0.77), l));
	if (calidad == 0) {
		return b;
	}
	vec4 near_c = far < 0.99 ? mix(texture(suelo_c, vec3(uv, l)), b, smoothstep(0.3, 0.7, n)) : b;
	vec4 far_c = far > 0.01 ? mix(b, texture(suelo_c, vec3(uv * 0.17 + vec2(0.61, 0.23), l)), 0.5) : b;
	return mix(near_c, far_c, far);
}

vec4 capa_n(float l, vec2 uv) {
	return texture(suelo_n, vec3(calidad == 0 ? uv * 0.43 + vec2(0.31, 0.77) : uv, l));
}

// Peso de la capa de encima con la altura de las dos: en el borde de la mezcla asoma lo más alto
// (las piedritas del pedregal por encima del pasto, el pasto en las juntas de la tierra).
float por_altura(float w, float h_abajo, float h_arriba) {
	if (calidad == 0 || w <= 0.0 || w >= 1.0) {
		return w;
	}
	return clamp((w - 0.5 + (h_arriba - h_abajo) * altura_k * w * (1.0 - w)) * 2.2 + 0.5, 0.0, 1.0);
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
	vec2 uv = p * tex_pbr;
	float far = smoothstep(28.0, 75.0, length(VERTEX));
	float n_big = texture(noise_tex, p * 0.008).r;
	float n_mac = texture(noise_tex, p * 0.023 + vec2(0.13, 0.71)).r;
	float n_mid = texture(noise_tex, p * 0.06 + vec2(0.5)).r;
	float n_fine = texture(noise_tex, p * 0.35).r;
	vec4 sp = texture(splat, p / map_size);
	vec4 sp2f = texture(splat2, p / map_size);
	vec2 sp2 = sp2f.rg;
	// Afuera del mapa las mezclas se estiran desde la orilla: se apagan de a poco (la tierra
	// pisada y el barro no siguen en rayas; el pasto seco sí, que es paisaje).
	vec2 o_out = max(max(-p, p - vec2(map_size)), vec2(0.0));
	float d_out = length(o_out);
	float k_out = smoothstep(0.0, 5.0, d_out);
	sp.rg *= 1.0 - k_out;
	sp2 *= 1.0 - k_out;
	sp2f.ba *= 1.0 - k_out;
	sp.a *= 1.0 - k_out;

	vec4 c0 = capa(0.0, uv, n_mid, far);
	vec3 col = c0.rgb;
	float hgt = c0.a; // altura de lo que está arriba, para la mezcla por altura
	vec4 nr = capa_n(0.0, uv);
	// Manchas de pasto alto: más verde y más oscuro, con borde irregular.
	float lush = smoothstep(0.2, 0.75, sp2.r + (n_fine - 0.5) * 0.35);
	col = mix(col, col * lush_col * 1.75, lush * 0.65);
	// Pasto seco por bioma y altura, con bordes irregulares.
	float dry = clamp(sp.b + (n_big - 0.5) * 0.8 + wpos.y * 0.06 - lush * 0.3, 0.0, 1.0);
	float dw = smoothstep(0.35, 0.8, dry);
	if (dw > 0.001) {
		vec4 c1 = capa(1.0, uv * 0.9, n_mid, far);
		dw = por_altura(dw, hgt, c1.a);
		col = mix(col, c1.rgb * dry_tint, dw);
		nr = mix(nr, capa_n(1.0, uv * 0.9), dw);
		hgt = mix(hgt, c1.a, dw);
	}
	// Variación grande de tono, para que el llano no sea un solo verde, y de valor (macro).
	col *= mix(vec3(0.86, 0.9, 0.86), vec3(1.08, 1.06, 0.98), n_mac);
	col *= 1.0 + (n_big - 0.5) * 2.0 * macro_k;
	// --- proceso 115 --- mosaico: tierra húmeda, arena, musgo y ocre en manchas grandes. En calidad
	// 0 (preset bajo) solo tiñe lo que ya hay, sin leer más texturas.
	vec4 mw = vec4(mancha(p, mos_k.x, vec2(0.11, 0.53), n_fine, mos_bk.x), mancha(p, mos_k.y, vec2(0.67, 0.29), n_fine, mos_bk.y),
		mancha(p, mos_k.z, vec2(0.37, 0.83), n_fine, mos_bk.z), mancha(p, mos_k.w, vec2(0.91, 0.07), n_fine, mos_bk.w)) * (1.0 - lush * 0.6) * mos_a;
	if (mw.x + mw.y + mw.z + mw.w > 0.001) {
		if (calidad == 0) {
			vec3 gl = vec3(luma(col)) * 2.2;
			col = mix(col, gl * mos_musgo * mos_v.z, mw.z);
			col = mix(col, gl * mos_ocre * mos_v.w, mw.w);
			col = mix(col, gl * mos_arena * mos_v.y, mw.y);
			col = mix(col, gl * mos_humeda * mos_v.x, mw.x);
		} else {
			if (mw.z > 0.001) {
				col = mix(col, c0.rgb * mos_musgo * mos_v.z, mw.z);
			}
			if (mw.w > 0.001) {
				vec4 cw = capa(1.0, uv * 1.07, n_mid, far);
				float w = por_altura(mw.w, hgt, cw.a);
				col = mix(col, cw.rgb * mos_ocre * mos_v.w, w);
				nr = mix(nr, capa_n(1.0, uv * 1.07), w);
				hgt = mix(hgt, cw.a, w);
			}
			if (mw.y > 0.001) {
				vec4 ca = capa(5.0, uv * 0.8, n_mid, far);
				float w = por_altura(mw.y, hgt, ca.a);
				col = mix(col, ca.rgb * mos_arena * mos_v.y, w);
				nr = mix(nr, capa_n(5.0, uv * 0.8), w);
				hgt = mix(hgt, ca.a, w);
			}
			if (mw.x > 0.001) {
				vec4 ch = capa(6.0, uv * 0.9, n_mid, far);
				float w = por_altura(mw.x, hgt, ch.a);
				col = mix(col, ch.rgb * mos_humeda * mos_v.x, w);
				nr = mix(nr, capa_n(6.0, uv * 0.9), w);
				hgt = mix(hgt, ch.a, w);
			}
		}
	}
	// --- proceso 115 --- suelo desnudo (hojarasca y tierra) junto a árboles y bayas, y cascajo
	// alrededor de la piedra y la riqueza, con borde roto.
	float desn = smoothstep(0.3, 0.72, sp2f.a + (n_fine - 0.5) * 0.45 + (n_mid - 0.5) * 0.2) * desn_k;
	if (desn > 0.001) {
		vec4 cd = capa(2.0, uv * 1.15, n_mid, far);
		float w = por_altura(desn, hgt, cd.a);
		col = mix(col, cd.rgb * desn_col, w);
		nr = mix(nr, capa_n(2.0, uv * 1.15), w);
		hgt = mix(hgt, cd.a, w);
	}
	float casc = smoothstep(0.25, 0.65, sp2f.b + (n_fine - 0.5) * 0.4) * casc_k;
	if (casc > 0.001) {
		vec4 cc = capa(7.0, uv * 1.6, n_mid, far);
		float w = por_altura(casc, hgt, cc.a);
		col = mix(col, cc.rgb * casc_col, w);
		nr = mix(nr, capa_n(7.0, uv * 1.6), w);
		hgt = mix(hgt, cc.a, w);
	}
	// --- realismo (proceso/76) --- calvas de tierra entre el pasto, como el AoE4: manchas grandes
	// de borde roto donde el pasto ralea y asoma la tierra (suelo_calvas, data/ambiente.json).
	if (suelo_calvas > 0.001) {
		float nb2 = texture(noise_tex, p * 0.031 + vec2(0.77, 0.19)).r;
		float calva = smoothstep(0.56, 0.74, nb2 + (n_fine - 0.5) * 0.3 + (n_mid - 0.5) * 0.15) * (1.0 - lush);
		if (calva > 0.001) {
			vec4 c2 = capa(2.0, uv * 0.95, n_mid, far);
			float w = por_altura(calva * suelo_calvas, hgt, c2.a);
			col = mix(col, mix(col, c2.rgb * dirt_tint * vec3(0.92, 0.9, 0.86), 0.8), w);
			nr = mix(nr, capa_n(2.0, uv * 0.95), w);
			hgt = mix(hgt, c2.a, w);
		}
	}
	// Barro en las orillas.
	float mud = smoothstep(0.25, 0.7, sp.g + (n_fine - 0.5) * 0.5);
	if (mud > 0.001) {
		vec4 c6 = capa(6.0, uv * 1.2, n_mid, far);
		mud = por_altura(mud, hgt, c6.a);
		col = mix(col, c6.rgb, mud);
		nr = mix(nr, capa_n(6.0, uv * 1.2), mud);
		hgt = mix(hgt, c6.a, mud);
	}
	// Tierra pisada alrededor de edificios, caminos y bases (rojiza en la selva).
	float dirt = smoothstep(0.3, 0.62, sp.r + (n_fine - 0.5) * 0.45 + (n_mid - 0.5) * 0.2);
	vec3 dirt_c = vec3(0.0);
	float under = smoothstep(-0.2, -0.32, wpos.y);
	// Franja húmeda: la casilla que toca el agua y lo que está a ras de ella.
	float wet = smoothstep(orilla_desde, orilla_desde + 0.4, sp.g + (n_fine - 0.5) * 0.3) * smoothstep(orilla_alto, -0.08, wpos.y);
	if (dirt > 0.001 || under > 0.001 || wet > 0.001) {
		vec4 c3 = capa(3.0, uv * 1.1, n_mid, far);
		dirt_c = c3.rgb * dirt_tint;
		dirt = por_altura(dirt, hgt, c3.a);
		col = mix(col, dirt_c, dirt);
		nr = mix(nr, capa_n(3.0, uv * 1.1), dirt);
		hgt = mix(hgt, c3.a, dirt);
	}
	// --- proceso 115 --- sendas: tierra apisonada por donde más se camina (se borran sin uso).
	float senda = smoothstep(senda_umbral, senda_umbral + senda_borde, sp.a + (n_fine - 0.5) * 0.16 + (n_mid - 0.5) * 0.08) * senda_k;
	if (senda > 0.001) {
		vec4 cs = capa(3.0, uv * 1.25, n_mid, far);
		float w = por_altura(senda, hgt, cs.a);
		float eje = 1.0 - senda_eje * smoothstep(0.45, 0.95, sp.a); // --- proceso 120 --- la huella del medio, más oscura
		col = mix(col, cs.rgb * senda_col * eje, w);
		nr = mix(nr, capa_n(3.0, uv * 1.25), w);
		hgt = mix(hgt, cs.a, w);
	}
	// Roca triplanar en laderas y barrancos, mezclada por la altura de la piedra
	// para que el borde siga las grietas; pedregal al pie de los peñascos.
	float slope = 1.0 - wnorm.y;
	float rk0 = slope + (n_mid - 0.5) * 0.12;
	float scree = sp2.g * smoothstep(0.35, 0.65, n_fine + sp2.g * 0.3);
	float rk = 0.0;
	if (rk0 > 0.08 || scree > 0.001) {
		vec4 rock;
		vec4 rn;
		float rs = tex_pbr * 0.55;
		if (calidad == 0) {
			rock = texture(suelo_c, vec3(p * rs, 4.0));
			rn = texture(suelo_n, vec3(p * rs, 4.0));
		} else {
			vec3 w = pow(abs(wnorm), vec3(4.0));
			w /= (w.x + w.y + w.z);
			rock = texture(suelo_c, vec3(wpos.zy * rs, 4.0)) * w.x + texture(suelo_c, vec3(p * rs, 4.0)) * w.y + texture(suelo_c, vec3(wpos.xy * rs, 4.0)) * w.z;
			rn = texture(suelo_n, vec3(wpos.zy * rs, 4.0)) * w.x + texture(suelo_n, vec3(p * rs, 4.0)) * w.y + texture(suelo_n, vec3(wpos.xy * rs, 4.0)) * w.z;
		}
		rock.rgb *= rock_tint * vec3(1.12, 1.1, 1.06);
		float rl = luma(rock.rgb);
		rk = smoothstep(0.15, 0.34, rk0 + (rock.a - 0.5) * 0.2);
		rk = max(rk, scree * 0.85);
		rk = por_altura(rk, hgt, rock.a);
		col = mix(col, rock.rgb, rk);
		col *= 1.0 - 0.18 * rk * smoothstep(0.45, 0.2, rl); // grietas más oscuras
		nr = mix(nr, rn, rk);
		hgt = mix(hgt, rock.a, rk);
	}
	// Orilla húmeda: canto rodado y barro oscuro y brillante en la franja que toca el agua.
	wet *= 1.0 - rk * 0.5;
	if (wet > 0.001) {
		vec4 c7 = capa(7.0, uv * 1.3, n_mid, far);
		float ww = por_altura(wet * 0.75, hgt, c7.a);
		col = mix(col, c7.rgb * vec3(0.8, 0.76, 0.68), ww);
		nr = mix(nr, capa_n(7.0, uv * 1.3), ww);
	}
	col = mix(col, orilla_col * mix(0.85, 1.1, n_fine), wet * orilla_k); // --- proceso/126 ---
	col *= mix(1.0, 1.0 - wet_k, wet);
	// Lecho bajo el agua: arena y canto rodado en lo bajo, oscuro en lo hondo.
	if (under > 0.001) {
		vec3 sand = capa(5.0, uv, n_mid, far).rgb * mix(vec3(1.0), dirt_tint, 0.5);
		vec3 pebbles = capa(7.0, uv * 0.8, n_mid, far).rgb;
		sand = mix(sand, pebbles, smoothstep(0.35, 0.65, n_mid) * 0.7 + 0.2);
		col = mix(col, sand * lecho_valor, under * 0.7);
		col *= mix(1.0, 0.5, smoothstep(-0.45, -0.85, wpos.y));
	}
	col *= tint.rgb;
	col = mix(vec3(luma(col)), col, suelo_sat) * suelo_valor;
	// Caminos: huella de tierra con dos rodadas y empedrado de losas con cordón de piedras.
	if (road_on && d_out < 0.5) {
		vec3 rd3 = texture(road_tex, p / map_size).rgb; // proceso/111: B = corte de la losa y desagüe
		vec2 rd = rd3.rg;
		float tr = smoothstep(0.5, 0.64, rd.g + (n_fine - 0.5) * 0.22);
		if (tr > 0.001) {
			vec3 tc = capa(3.0, uv * 1.3, n_mid, far).rgb * road_earth * 1.55;
			float rod = smoothstep(0.62, 0.7, rd.g) * smoothstep(0.86, 0.78, rd.g);
			tc *= 1.0 - 0.18 * rod;
			col = mix(col, tc, tr * 0.92);
			nr = mix(nr, capa_n(3.0, uv * 1.3), tr);
		}
		float pv = smoothstep(0.5, 0.53, rd.r + (n_fine - 0.5) * 0.03);
		if (pv > 0.001) {
			float kerb = 1.0 - smoothstep(0.5 + road_kerb, 0.53 + road_kerb, rd.r);
			vec2 l = losas(p * mix(7.5, 4.5, kerb) * mix(1.0, 0.62, smoothstep(0.7, 1.0, rd3.b)));
			float junta = 1.0 - smoothstep(0.05, 0.13, l.x);
			vec3 st = road_stone * (0.78 + 0.38 * l.y) * (0.75 + 0.55 * luma(texture(suelo_c, vec3(p * 0.6, 4.0)).rgb));
			st *= mix(1.0, 0.8, kerb);
			vec3 pc = mix(st, road_joint, junta * 0.85);
			// --- proceso 120 (M4) --- escalinata: en la ladera la losa se corta en gradas; cada grada tiene
			// su contrahuella en sombra y el canto de la huella, más claro.
			float esc = road_escalon_k * smoothstep(0.45, 0.6, rd3.b) * smoothstep(road_escalon_desde, road_escalon_desde * 2.0, length(wnorm.xz)) * (1.0 - kerb);
			if (esc > 0.001) {
				float h = fract(wpos.y / max(road_escalon, 0.01));
				float aa = clamp(fwidth(wpos.y / max(road_escalon, 0.01)) * 1.5, 0.02, 0.45);
				float contra = 1.0 - smoothstep(0.0, 0.22 + aa, h);
				float canto = smoothstep(0.82 - aa, 0.97, h);
				pc = mix(pc, road_joint * 0.45, contra * esc);
				pc = mix(pc, pc * 1.25, canto * esc * 0.7);
			}
			col = mix(col, pc, pv);
			nr = mix(nr, mix(vec4(0.5, 0.5, 0.7, 1.0), texture(suelo_n, vec3(p * 0.6, 4.0)), 0.5), pv);
		}
		// Desagüe al costado del empedrado (edades III y IV del Qhapaq Ñan): una zanja angosta y oscura.
		if (rd3.b > 0.5) {
			float dz = smoothstep(0.34, 0.39, rd.r) * (1.0 - smoothstep(0.44, 0.48, rd.r));
			col = mix(col, col * 0.55, dz * 0.8);
		}
	}
	// Normal de detalle de cerca: la misma capa de arriba a otra escala, solo cerca de la cámara.
	vec2 nxy = nr.rg;
	if (calidad >= 2) {
		float dk = 1.0 - smoothstep(detalle_hasta * 0.6, detalle_hasta, length(VERTEX));
		if (dk > 0.001) {
			vec2 dn = texture(suelo_n, vec3(uv * detalle_k + vec2(0.17, 0.53), 0.0)).rg - 0.5;
			nxy += dn * 0.6 * dk * (1.0 - rk * 0.5);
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
	// --- proceso/130 --- bajo el agua no hay pincelada: en el vado se veía a través del agua baja como
	// una línea de espuma recta que cruzaba el río (era el límite del mapa, no la espuma).
	stroke *= smoothstep(-0.26, -0.12, wpos.y);
	float dd = d_out + (n_mid - 0.5) * 2.4 + (n_fine - 0.5) * 0.8;
	float dark = smoothstep(borde_desde, borde_hasta, dd);
	col = mix(col, vec3(luma(col)), borde_desaturar * smoothstep(0.0, 3.0, d_out));
	col *= (1.0 - dark) * (1.0 - dark) * (1.0 - borde_salto * smoothstep(0.0, 1.2, d_out));
	float line_light = 1.0;
	float relieve = 1.0; // --- proceso 115 --- sin explorar, sin relieve ni brillo: negro parejo
	if (fog_on) {
		float luz;
		col = niebla_aplicar(col, p, map_size, luz);
		relieve = smoothstep(0.04, 0.45, luz);
		line_light = max(luz, niebla_linea); // el límite se adivina en lo no explorado (proceso/115: apenas)
		// --- proceso/130 --- sin explorar, la pincelada no se pinta (oscurecida se leía como una raya
		// parda sobre el negro azulado); niebla_linea es lo que queda de ella.
		stroke *= max(niebla_explorado(p, map_size), niebla_linea);
	}
	col = mix(col, borde_linea.rgb * mix(0.6, 1.0, pres2) * line_light, stroke * borde_linea.a);
	ALBEDO = col;
	NORMAL_MAP = vec3(clamp(nxy, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = mix(1.0, 0.45, far) * relieve;
	ROUGHNESS = mix(1.0, mix(clamp(nr.b * 1.05, 0.55, 1.0), 0.32, wet), relieve);
	SPECULAR = mix(0.45, 0.65, wet) * relieve;
	AO = mix(nr.a, 1.0, far * 0.5);
	AO_LIGHT_AFFECT = 0.35;
}

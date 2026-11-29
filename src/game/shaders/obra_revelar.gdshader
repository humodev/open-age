// Edificio local en obra (proceso/71-animacion-pulida): se ve hasta la altura de lo construido
// (corte_y, en el mundo, por instancia) con una franja clara de material nuevo en el borde.
// Reemplaza al material del modelo mientras dura la obra (Pulido.obra): toma su textura y su
// color, y el color del equipo con la máscara si el modelo la tiene (como equipo_3d.gdshader).
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D textura : source_color, filter_linear_mipmap, repeat_enable;
uniform bool con_textura = true;
uniform bool usar_color = false; // color de los vértices como albedo
uniform vec4 color : source_color = vec4(1.0);
uniform sampler2D mascara : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform vec3 equipo : source_color = vec3(0.2, 0.42, 0.8);
uniform float luz_ref = 0.08;
uniform float fuerza = 0.0;
uniform float brillo_max = 1.8;
uniform vec3 tinte : source_color = vec3(1.0, 1.0, 1.0);
uniform vec3 borde_color : source_color = vec3(0.92, 0.85, 0.68);
uniform float borde = 0.08;
instance uniform float corte_y = 1000.0;

varying float wy;

void vertex() {
	wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	if (wy > corte_y) {
		discard;
	}
	vec3 c = con_textura ? texture(textura, UV).rgb : vec3(1.0);
	if (usar_color) {
		c *= COLOR.rgb;
	}
	c *= color.rgb;
	float m = texture(mascara, UV).r * fuerza;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	vec3 t = equipo * clamp(l / max(luz_ref, 0.001), 0.15, brillo_max);
	vec3 o = mix(c, t, m) * tinte;
	float b = smoothstep(corte_y - borde, corte_y, wy);
	ALBEDO = mix(o, borde_color, b * 0.65);
	ROUGHNESS = 0.92;
	METALLIC = 0.0;
	SPECULAR = 0.2;
}

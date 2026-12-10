shader_type canvas_item;
// --- proceso 79 --- Niebla del minimapa con la textura de niebla de la vista (R8: 0 sin
// explorar, 1 explorado, 2 a la vista): negro con 235, 120 o 0 de opacidad, como la imagen que
// el minimapa armaba píxel por píxel cada medio segundo. Entre casillas, la mezcla lineal.
// --- proceso 91 --- (C-133 b) con el HUD claro, la niebla es tinta sepia (un mapa de papel), no negro.
uniform vec3 color_niebla = vec3(0.0);

void fragment() {
	float v = texture(TEXTURE, UV).r * 255.0;
	float a = v < 1.0 ? mix(235.0, 120.0, v) : mix(120.0, 0.0, clamp(v - 1.0, 0.0, 1.0));
	COLOR = vec4(color_niebla, a / 255.0);
}

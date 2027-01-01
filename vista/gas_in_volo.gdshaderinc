// Il gas morbido dentro una finestra 3D: ogni nuvola e un quadrato che guarda sempre la camera, con una casella della trama
// dei veli (veli_di_gas.gd). VERTEX dice quale angolo del quadrato e (x e y da -1 a 1).

uniform sampler2D trama : source_color, filter_linear, repeat_disable;

// La nuvola e piu chiara dalla parte della luce, a sinistra in alto, come in VeliDiGas.
vec3 in_luce(vec3 colore, vec2 angolo) {
	float luce = dot(normalize(angolo), vec2(-0.63, 0.78));
	return luce > 0.0 ? mix(colore, vec3(1.0), luce * 0.22) : colore * (1.0 + luce * 0.18);
}

vec2 girato(vec2 angolo, float a) {
	return vec2(angolo.x * cos(a) - angolo.y * sin(a), angolo.x * sin(a) + angolo.y * cos(a));
}

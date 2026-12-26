// La superficie della stella della Run in 3D (R-COS-1997): si vede da lontano e svanisce entrando. E l'unico pezzo
// trasparente, percio ha uno shader suo: gli altri restano opachi, che per la scheda grafica costa meno.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_always;

#include "res://vista/stella_solida_tono.gdshaderinc"

uniform float quanto_si_vede = 1.0;
// La superficie cambia colore mentre la stella invecchia (R-COS-2097, R-COS-2099): quello in piena luce e quello del
// labbro dell'apertura, dove UV2.x e 1.
uniform vec3 colore_pieno;
uniform vec3 colore_del_labbro;

void fragment() {
	float luce = verso_la_luce(NORMAL, VIEW);
	ALBEDO = tono(mix(colore_pieno, colore_del_labbro, UV2.x), (luce - 0.42) * 1.15 + UV.x);
	ALPHA = quanto_si_vede;
}

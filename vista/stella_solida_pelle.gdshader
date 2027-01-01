// La superficie della stella della Run in 3D (R-COS-2387), che si vede in tutte e due le viste.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://vista/stella_solida_tono.gdshaderinc"

// La superficie cambia colore mentre la stella invecchia (R-COS-2097, R-COS-2099): quello in piena luce e quello del
// labbro dell'apertura, dove UV2.x e 1.
uniform vec3 colore_pieno;
uniform vec3 colore_del_labbro;

varying vec3 nel_mondo;

void vertex() {
	nel_mondo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float luce = verso_la_luce(NORMAL, VIEW);
	ALBEDO = tono(mix(colore_pieno, colore_del_labbro, UV2.x), (luce - 0.42) * 1.15 + UV.x);
	ALBEDO = con_le_luci(ALBEDO, nel_mondo, CAMERA_POSITION_WORLD);
}

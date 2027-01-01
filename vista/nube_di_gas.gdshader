// La nube dell'innesco (R-COS-2334): una palla di gas, fatta di nuvole morbide su gusci uno dentro l'altro. CUSTOM0 = il
// centro della nuvola (xyz) e la sua misura (w), CUSTOM1 = (giro, a caso, 0, 0). Le nuvole girano con il loro perno e
// guardano sempre la camera; quelle davanti si vedono di piu, e danno il tondo.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, depth_test_disabled;

#include "res://vista/gas_in_volo.gdshaderinc"

uniform float raggio = 1.45;
// Quando la nube diventa una stella (R-COS-2412): quanto il gas e bianco per il calore, e quanto se ne vede ancora.
uniform float calore = 0.0;
uniform float quanto_si_vede = 1.0;
// Il colore lo da lo script (colori_degli_oggetti.gd).
uniform vec3 gas_caldo;

varying vec4 tinta;

void vertex() {
	vec4 centro = MODELVIEW_MATRIX * vec4(CUSTOM0.xyz, 1.0);
	float ingrandita = length(MODEL_MATRIX[0].xyz);
	vec3 da_centro = (centro - MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz / (raggio * ingrandita);
	vec2 angolo = girato(VERTEX.xy, CUSTOM1.x);
	centro.xy += angolo * CUSTOM0.w * ingrandita;
	// La luce arriva da sinistra in alto e un poco da davanti, sulla palla e su ogni nuvola.
	float luce = dot(da_centro, normalize(vec3(-0.55, 0.68, 0.48)));
	vec3 colore = in_luce(COLOR.rgb, VERTEX.xy);
	colore = luce > 0.0 ? mix(colore, vec3(1.0), luce * 0.16) : colore * (1.0 + luce * 0.42);
	colore = mix(colore, gas_caldo, calore * 0.9);
	tinta = vec4(colore, quanto_si_vede * COLOR.a * mix(0.45, 1.0, smoothstep(-0.6, 0.7, da_centro.z)));
	POSITION = PROJECTION_MATRIX * centro;
}

void fragment() {
	vec4 velo = texture(trama, UV);
	ALBEDO = tinta.rgb;
	ALPHA = clamp(velo.a * tinta.a, 0.0, 1.0);
}

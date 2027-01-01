// Il bagliore delle immagini delle voci, chiaro nel mezzo e del suo colore verso il bordo: davanti e un lampo, dietro un
// corpo e il suo alone.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform vec3 tinta = vec3(1.0);
uniform float forza = 0.0;

#include "colore_in_luce.gdshaderinc"

void fragment() {
	// Il riquadro taglia le figure con un bordo dritto: il bagliore si spegne prima di arrivarci.
	float dal_mezzo = length(SCREEN_UV - 0.5) * 2.0;
	float d = clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0);
	vec3 colore = mix(tinta, vec3(1.0), smoothstep(0.35, 0.95, d));
	ALBEDO = OUTPUT_IS_SRGB ? colore : in_luce(colore);
	ALPHA = clamp(forza * (d * d * 0.75 + pow(d, 6.0) * 1.5), 0.0, 1.0) * (1.0 - smoothstep(0.62, 0.98, dal_mezzo));
}

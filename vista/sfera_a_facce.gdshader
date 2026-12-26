// Le stelle a facce di Scegli la stella (sfera_a_facce.gd): un colore solo, con la luce e il tono delle facce della
// stella della Run (stella_solida_tono.gdshaderinc). UV.x e quanto la singola faccia e piu chiara o piu scura.
shader_type spatial;
render_mode unshaded, cull_back;

#include "res://vista/stella_solida_tono.gdshaderinc"

uniform vec3 colore;

void fragment() {
	// La camera non ha prospettiva e si vedono solo le facce davanti: la normale non si gira mai. Girandola verso VIEW,
	// che qui non e parallela, sul bordo venivano facce nere.
	float luce = dot(normalize(NORMAL), LUCE);
	ALBEDO = tono(colore, (luce - 0.42) * 1.15 + UV.x);
}

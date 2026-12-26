// Il disco di gas dell'Accrescimento nella Run in 3D (R-COS-1963): scaglie inclinate attorno alla stella, sempre
// rivolte verso chi guarda. I quattro vertici di ogni scaglia stanno nel suo centro; UV dice quale angolo sono,
// UV2.x quanto e grande e UV2.y quale tinta ha, e la scheda grafica li allarga nello spazio della camera.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform float quanto_si_vede = 1.0;
// Le quattro tinte del gas, che seguono il colore della stella (R-COS-2099).
uniform vec3 colori[4];

varying vec3 tinta;

void vertex() {
	tinta = colori[int(UV2.y + 0.5)];
	vec4 centro = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	// Una scaglia e un rombo schiacciato: largo il doppio di quanto e alto, per 0,4.
	centro.xy += vec2(UV.x, UV.y * 0.4) * UV2.x;
	POSITION = PROJECTION_MATRIX * centro;
}

void fragment() {
	ALBEDO = tinta;
	ALPHA = quanto_si_vede;
}

// Il gas della stella che esplode, e che poi torna a farne una nuova (R-COS-2371, R-COS-2042). Ogni nuvola nasce nel suo
// strato e ne tiene il colore: CUSTOM0 = (angolo, posto nella stella da 0 a 1, quanto lontano va da 0 a 1, un numero a
// caso), CUSTOM1 = (misura in punti del disegno, giro, quanto si schiaccia, il suo turno nel ritorno). Tutto il moto lo
// fa la scheda grafica dal tempo "t" e da "ritorno".
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, depth_test_disabled;

#include "res://vista/gas_in_volo.gdshaderinc"

uniform float t = 0.0;
// Quando il gas parte e quando si ferma, in secondi.
uniform vec2 tra = vec2(0.35, 3.0);
uniform float raggio_della_stella = 240.0;
uniform float ritorno = 0.0;
uniform vec2 stella = vec2(360.0, 772.0);   // il centro, in pixel dall'alto a sinistra
uniform vec2 nube = vec2(360.0, 690.0);
uniform float raggio_della_nube = 200.0;
uniform float su = 1.0;                     // pixel per punto del disegno
uniform vec3 colori_della_nube[4];

varying vec4 tinta;

float morbido(float k) {
	return k * k * (3.0 - 2.0 * k);
}

void vertex() {
	float a = CUSTOM0.x;
	float k = 1.0 - pow(1.0 - clamp((t - tra.x) / (tra.y - tra.x), 0.0, 1.0), 3.0);
	float r = CUSTOM0.y * raggio_della_stella + CUSTOM0.z * k;
	vec2 posto = vec2(cos(a), sin(a) * CUSTOM1.z) * r;
	float misura = CUSTOM1.x * mix(0.62, 1.0, k);
	float alfa = COLOR.a * smoothstep(tra.x - 0.02, tra.x + 0.12, t);
	vec3 colore = COLOR.rgb;
	vec2 centro = stella;
	if (ritorno > 0.0) {
		// Torna a spirale, e strada facendo diventa idrogeno.
		float quando = CUSTOM1.w * 0.28;
		float e = morbido(clamp((ritorno - quando) / 0.62, 0.0, 1.0));
		float arrivo = raggio_della_nube / su * sqrt(CUSTOM0.w) * 0.82;
		float giro = e * 2.4;
		float lontano = length(posto);
		float verso = atan(posto.y, posto.x) + giro;
		posto = vec2(cos(verso), sin(verso)) * mix(lontano, arrivo, e);
		centro = mix(stella, nube, e);
		misura = mix(misura, raggio_della_nube * 0.34 / su, e);
		int quale = int(floor(fract(CUSTOM0.w * 7.3) * 3.99));
		colore = mix(colore, colori_della_nube[quale], smoothstep(0.35, 0.95, e));
		alfa = mix(alfa, 0.75, e) * (1.0 - smoothstep(0.86, 1.0, ritorno));
	}
	tinta = vec4(in_luce(colore, VERTEX.xy), alfa);
	vec2 px = centro + posto * su;
	vec2 angolo = girato(VERTEX.xy, CUSTOM1.y + k * 0.25);
	px += vec2(angolo.x, -angolo.y) * misura * su;
	vec2 meta = VIEWPORT_SIZE * 0.5;
	float segno = sign(PROJECTION_MATRIX[1][1]);
	POSITION = vec4((px.x - meta.x) / meta.x, (meta.y - px.y) / meta.y * segno, 0.5, 1.0);
}

void fragment() {
	vec4 velo = texture(trama, UV);
	ALBEDO = tinta.rgb;
	ALPHA = clamp(velo.a * tinta.a, 0.0, 1.0);
}

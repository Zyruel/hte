// I solidi delle immagini delle voci: una luce calda di fianco, una luce azzurra dal cielo e una viola dal basso, e ogni
// faccia piatta. La normale si ricava dalla faccia stessa, cosi la luce resta ferma mentre l'oggetto gira. COLOR.a dice
// quanto la faccia brilla da sola: 0 solo la luce, 1 il suo colore com'e scritto.
const vec3 DA_DOVE = vec3(-0.4723, 0.6011, 0.6441);
const vec3 CALDA = vec3(1.0, 0.905, 0.776) * 0.875;
const vec3 DAL_CIELO = vec3(0.275, 0.371, 1.0) * 0.557;
const vec3 DAL_BASSO = vec3(0.102, 0.042, 0.107) * 0.557;

varying vec3 qui;

#include "colore_in_luce.gdshaderinc"

vec3 a_schermo(vec3 c) {
	return mix(1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, lessThan(c, vec3(0.0031308)));
}

#ifdef IN_MOTO
#include "moto_dei_solidi.gdshaderinc"
#endif

void vertex() {
#ifdef IN_MOTO
	faccia_dove = VERTEX;
	faccia_verso = length(VERTEX) > 0.0001 ? normalize(VERTEX) : vec3(0.0, 1.0, 0.0);
	faccia_bolle = deforma(VERTEX, faccia_verso);
	faccia_al_sole = dot(normalize(mat3(MODELVIEW_MATRIX) * faccia_verso), normalize(sole));
	if (sassi > 0.0) {
		sposta_il_sasso(VERTEX, vec3(UV, UV2.x), UV2.y);
	}
	if (trema > 0.0) {
		float mio = float(INSTANCE_ID) * 2.399;
		VERTEX += trema * vec3(sin(quando * 61.0 + mio), sin(quando * 53.0 + mio * 1.7), sin(quando * 47.0 + mio * 2.3));
	}
#endif
	qui = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 normale = normalize(cross(dFdx(qui), dFdy(qui)));
	if (dot(normale, qui) > 0.0) {
		normale = -normale;
	}
	// I conti della luce si fanno sui colori della luce, non su quelli scritti per lo schermo.
	vec3 colore = in_luce(COLOR.rgb);
	float brilla = COLOR.a;
#ifdef IN_MOTO
	accendi(colore, brilla, COLOR.rgb);
#endif
	vec3 luce = CALDA * max(dot(normale, normalize(DA_DOVE)), 0.0) + mix(DAL_BASSO, DAL_CIELO, normale.y * 0.5 + 0.5);
	// Una faccia che e gia del colore scritto non prende altra luce; se durante il moto si spegne, la luce torna piano.
	luce *= COLOR.a > 0.995 ? 1.0 - min(brilla, 1.0) : 1.0;
	colore = COLOR.a > 0.995 && brilla == 1.0 ? colore : min(colore * (luce + brilla), vec3(1.0));
	ALBEDO = OUTPUT_IS_SRGB ? a_schermo(colore) : colore;
}

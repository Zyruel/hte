// Il gas e le polveri delle immagini delle voci: ogni ciuffo e un gruppo di punti, prima i veli morbidi e poi i grani
// finissimi. Il ciuffo dice dove sta, quanto e grande e di che colore; UV.x e la misura del punto, UV.y quanto si vede,
// UV2.x 1 per un velo e 0 per un grano, UV2.y di quanto cambia la tinta. INSTANCE_CUSTOM: x il raggio del ciuffo, y il suo
// numero a caso, z quanto si vedono i veli.
varying flat vec4 tinta;
varying flat vec4 trama;

#include "colore_in_luce.gdshaderinc"

float caso(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float rumore(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(caso(i), caso(i + vec2(1.0, 0.0)), f.x), mix(caso(i + vec2(0.0, 1.0)), caso(i + vec2(1.0)), f.x), f.y);
}

#ifdef IN_MOTO
#include "moto_del_gas.gdshaderinc"
#endif

float nuvole(vec2 p) {
	return 0.5 * rumore(p) + 0.28 * rumore(p * 2.3 + 7.0) + 0.15 * rumore(p * 5.1 + 3.0) + 0.07 * rumore(p * 10.0);
}

void vertex() {
	bool velo = UV2.x > 0.5;
	vec4 vista = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	vec3 tono = COLOR.rgb;
	// Quanto si vede un ciuffo e quanto sono grandi i suoi punti: 1 finche niente si muove.
	vec2 quanto = vec2(1.0);
#ifdef IN_MOTO
	vec3 centro = (nodo_al_contrario * MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 punto = (nodo_al_contrario * MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - centro;
	muovi(centro, punto, tono, quanto, INSTANCE_CUSTOM.y, COLOR.a);
	vista = VIEW_MATRIX * nodo * vec4(centro + punto, 1.0);
#endif
	// La misura e in parti di 360 della cornice, larga 2,6 unita del disegno.
	float misura = UV.x * (velo ? INSTANCE_CUSTOM.x : 1.0);
	float unita = length(VIEW_MATRIX[0].xyz) * length(MODEL_MATRIX[2].xyz) / max(INSTANCE_CUSTOM.w, 0.0001);
	float punti = quanto.y * misura / 138.0 * unita * abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * 0.5 / -vista.z;
	float visto = quanto.x * UV.y * (velo ? INSTANCE_CUSTOM.z : 1.0);
	// Un grano piu piccolo di un punto dello schermo resta un punto, ma si vede meno.
	if (!velo && punti < 1.3) {
		visto *= max(punti * punti / 1.69, 0.12);
		punti = 1.3;
	}
	POINT_SIZE = punti;
	vec3 colore = min(tono * UV2.y + (UV2.y > 1.3 ? 0.12 : 0.0), vec3(1.0));
#ifdef IN_MOTO
	POSITION = PROJECTION_MATRIX * vista;
	visto *= 1.0 - ai_bordi * smoothstep(0.8, 1.0, length(POSITION.xy / POSITION.w));
#endif
	tinta = vec4(OUTPUT_IS_SRGB ? colore : in_luce(colore), visto);
	trama = vec4(fract(INSTANCE_CUSTOM.y * vec2(17.3, 41.7) + UV * 7.0) * 400.0, misura * 0.085, UV2.x);
}

void fragment() {
	float d = length(POINT_COORD - 0.5) * 2.0;
	if (d > 1.0) {
		discard;
	}
	float alfa = tinta.a;
	if (trama.w > 0.5) {
		vec2 q = trama.xy + (POINT_COORD - 0.5) * trama.z * 2.0;
		float w = nuvole(q + 1.6 * vec2(nuvole(q * 0.7), nuvole(q * 0.7 + 9.0)));
		alfa *= pow(1.0 - d * d, 1.6) * smoothstep(0.3, 0.74, w) * 1.9 * 0.9;
	} else {
		alfa *= smoothstep(1.0, 0.45, d) * 0.85;
	}
	ALBEDO = tinta.rgb;
	ALPHA = clamp(alfa, 0.0, 1.0);
}

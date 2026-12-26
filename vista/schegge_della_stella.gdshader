// La stella della Run rotta nelle sue facce, alla fine della run (R-COS-2017, R-COS-2019): ogni faccia porta con se il
// suo centro (CUSTOM0.xyz), il suo tipo e il suo strato (CUSTOM0.w = tipo * 10 + strato), la sua direzione di volo
// (CUSTOM1.xyz) e un numero a caso (CUSTOM1.w). Tutto il moto lo calcola qui la scheda grafica da un solo tempo "t":
// il processore non tocca niente a ogni fotogramma.
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://vista/stella_solida_tono.gdshaderinc"

const int SUPERFICIE = 0;
const int GRADINO = 1;
const int STRATO = 2;
const int CUORE = 3;
// Le fini, nell'ordine di SchegeDellaStella.FINI.
const int DEBOLE = 0;
const int SUPERNOVA = 1;
const int COLLASSO = 2;
const int MAGNETOROTAZIONALE = 3;
const int NEBULOSA = 4;

uniform float t = 0.0;                  // secondi dall'inizio dell'esplosione
uniform int fine = 1;
uniform float apertura = 9.0;           // il raggio dell'apertura, nelle misure del solido
uniform vec3 pivot = vec3(0.0);         // il centro della sfera
uniform int strati = 6;
uniform bool resto_disegnato = true;    // il cuore lascia il posto al disegno del resto
uniform float ritorno = 0.0;            // da 0 a 1: le schegge diventano la nube
uniform vec2 nube = vec2(360.0, 690.0); // il centro della nube, in pixel dall'alto a sinistra
uniform float raggio_della_nube = 200.0;
// I colori del gas in cui le schegge ritornano: li da lo script (colori_degli_oggetti.gd).
uniform vec3 colori_della_nube[6];
uniform float su = 1.0;                 // pixel per punto del disegno

varying float tipo;
varying vec3 colore_della_nube_qui;
varying float tiene;

float caso(float x) {
	return fract(sin(x * 127.1 + 311.7) * 43758.5453);
}

// La rotazione di "g" radianti attorno all'asse "a" (formula di Rodrigues).
mat3 giro(vec3 a, float g) {
	float c = cos(g);
	float s = sin(g);
	float o = 1.0 - c;
	return mat3(
		vec3(o * a.x * a.x + c, o * a.x * a.y + s * a.z, o * a.x * a.z - s * a.y),
		vec3(o * a.x * a.y - s * a.z, o * a.y * a.y + c, o * a.y * a.z + s * a.x),
		vec3(o * a.x * a.z + s * a.y, o * a.y * a.z - s * a.x, o * a.z * a.z + c));
}

void vertex() {
	float k = CUSTOM0.w;
	int genere = int(floor(k / 10.0 + 0.01));
	float strato = k - float(genere) * 10.0;
	tipo = float(genere);
	vec3 centro = CUSTOM0.xyz;
	vec3 c = centro - pivot;
	vec3 d = CUSTOM1.xyz;
	float r = CUSTOM1.w;
	float tr = max(0.0, t - 0.35);
	float u = 0.0;
	float misura = 1.0;
	float angolo = 0.0;
	bool ricade = fine == COLLASSO || (fine == DEBOLE && caso(r * 3.17) < 0.72);
	bool nebulosa = fine == NEBULOSA;
	vec3 asse = normalize(vec3(caso(r * 11.1), caso(r * 23.7), caso(r * 37.3)) - 0.5);
	float gira = (caso(r * 5.3) - 0.5) * 5.0;
	// Il crollo: nei primi istanti la stella si stringe a meta. La nebulosa planetaria non crolla.
	float crollo = nebulosa ? 1.0 : 1.0 - 0.5 * pow(clamp(t / 0.35, 0.0, 1.0), 2.0);
	vec3 C = c * crollo;
	float lato_del_getto = 0.0;     // +1 o -1 per le schegge di uno dei due getti, 0 per le altre
	if (t < 0.35) {
		misura = crollo;
	} else if (nebulosa) {
		// La superficie e gli strati escono piano, in gusci successivi (R-COS-2052).
		float ritardo = genere == SUPERFICIE ? 0.0 : (strato + 1.0) * 0.15;
		u = 1.0 - exp(-max(0.0, tr - ritardo) * 0.9);
		float quanto = genere == SUPERFICIE ? 0.45 : (strato < 0.5 ? 0.34 : (strato < 1.5 ? 0.26 : (strato < 2.5 ? 0.18 : 0.1)));
		C = c * (1.0 + u * quanto) + d * u * 0.08 * apertura;
		misura = mix(1.0, 0.8, u);
		angolo = gira * u * 0.3;
	} else {
		u = 1.0 - exp(-tr * 1.7);
		// Riparte dalla meta del crollo, sotto il lampo.
		float partenza = 1.0 - 0.5 * exp(-tr * 8.0);
		if (ricade) {
			float h = tr / 1.5;
			float e = sin(min(1.0, h) * PI) * (fine == COLLASSO ? 0.2 : 0.34);
			float s = max(0.0, 1.0 - h * h);
			C = (c + d * e * apertura) * s * partenza;
			misura = s;
		} else {
			float v = 0.75 + caso(r * 7.31) * 0.9;
			float e = u * v * (genere == SUPERFICIE ? 1.5 : (strati > 2 ? 0.4 : 0.62)) + tr * 0.012;
			e *= fine == DEBOLE ? 0.8 : 1.05;
			C = vec3(c.x * (1.0 + u * 0.9) + d.x * e * apertura,
				c.y * (1.0 + u * 0.9) + d.y * e * apertura,
				c.z * (1.0 - u * 0.4) + d.z * e * apertura * 0.25) * partenza;
			misura = mix(1.0, genere == SUPERFICIE ? 0.62 : 1.25, u) * partenza;
			// Due getti opposti lungo un asse (R-COS-2023): le schegge vicine all'asse vanno in due strisce, messe piu
			// sotto in punti dello schermo perche restino dentro.
			if (fine == MAGNETOROTAZIONALE) {
				float lungo = dot(normalize(d), normalize(vec3(0.4, 1.0, 0.0)));
				if (abs(lungo) > 0.55) {
					lato_del_getto = sign(lungo);
					// Restano vicine nel solido: una scheggia verso la camera diventerebbe enorme sullo schermo.
					C = c * (1.0 + u * 0.9) * partenza;
				}
			}
		}
		angolo = gira * u;
	}
	if (genere == CUORE && resto_disegnato) {
		// Il cuore non vola: lascia il posto al disegno del resto. Senza un resto la stella esplode tutta, lui compreso.
		C = c * (t < 0.35 ? crollo : 1.0 - 0.5 * exp(-tr * 8.0));
		misura = 1.0 - smoothstep(0.3, 0.4, t);
		angolo = 0.0;
		u = 0.0;
	}
	if (genere == GRADINO) {
		// Le pareti tra uno strato e l'altro non volano.
		misura *= 1.0 - smoothstep(0.35, 0.6, t);
	}
	// Con Nuova stella le schegge tornano e diventano la nube (R-COS-2042): qualcuna resta del suo colore.
	tiene = caso(r * 9.7) < 0.17 ? 1.0 : 0.0;
	misura *= mix(1.0, 0.6, ritorno);
	if (tiene < 0.5) {
		misura *= 1.0 - smoothstep(0.7, 1.0, ritorno);
	}
	mat3 ruota = giro(asse, angolo);
	vec3 L = ruota * (VERTEX - centro) * misura;
	VERTEX = pivot + C + L;
	NORMAL = ruota * NORMAL;

	vec2 meta = VIEWPORT_SIZE * 0.5;
	float segno = sign(PROJECTION_MATRIX[1][1]);
	vec4 del_centro = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(pivot + C, 1.0));
	vec4 del_vertice = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	vec4 del_pivot = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(pivot, 1.0));
	vec2 px_centro = del_centro.xy / del_centro.w * meta;
	vec2 px = del_vertice.xy / del_vertice.w * meta;
	if (lato_del_getto != 0.0 && (genere != CUORE || !resto_disegnato)) {
		vec2 lungo_il_getto = normalize(vec2(0.4, segno));
		vec2 di_lato = vec2(-lungo_il_getto.y, lungo_il_getto.x);
		float dist = 150.0 + 620.0 * caso(r * 3.9);
		float largo = (caso(r * 41.7) - 0.5) * (40.0 + dist * 0.2);
		vec2 posto = del_pivot.xy / del_pivot.w * meta + (lungo_il_getto * dist * lato_del_getto + di_lato * largo) * su;
		vec2 spostamento = (posto - px_centro) * u;
		px += spostamento;
		px_centro += spostamento;
	}
	// Le schegge ferme lasciano libero il centro (R-COS-2018).
	if (u > 0.0 && !ricade && (genere != CUORE || !resto_disegnato) && lato_del_getto == 0.0) {
		vec2 da = px_centro - del_pivot.xy / del_pivot.w * meta;
		float lontano = length(da);
		float minimo = (264.0 + 80.0 * caso(r * 13.9)) * u * su;
		if (lontano < minimo) {
			px += (lontano > 1.0 ? da / lontano : vec2(0.0, 1.0)) * (minimo - lontano);
		}
	}
	colore_della_nube_qui = colori_della_nube[int(floor(caso(r * 29.3) * 5.99))];
	if (ritorno > 0.0) {
		float a = caso(r * 17.3) * TAU;
		float q = sqrt(caso(r * 19.1)) * raggio_della_nube;
		// Sulla nube le schegge sono piccole, anche quelle che in volo erano vicine alla camera.
		vec2 forma = del_vertice.xy / del_vertice.w * meta - px_centro;
		float massimo = mix(400.0, 22.0, sqrt(ritorno)) * su;
		if (length(forma) > massimo) {
			forma *= massimo / length(forma);
		}
		vec2 bersaglio = vec2(nube.x - meta.x, (meta.y - nube.y) * segno) + vec2(cos(a), sin(a)) * q + forma;
		px = mix(px, bersaglio, ritorno);
	}
	POSITION = vec4(px / meta * del_vertice.w, del_vertice.z, del_vertice.w);
}

void fragment() {
	float luce = verso_la_luce(NORMAL, VIEW);
	int genere = int(tipo + 0.5);
	float quanto = genere == SUPERFICIE ? (luce - 0.42) * 1.15 + UV.x
		: (genere == GRADINO ? (luce - 0.3) * 0.8 : (luce - 0.66) * 1.15 + UV.x);
	if (genere == CUORE) {
		// Sul cuore l'ombra e limitata, come nella Run (R-COS-1994).
		quanto = quanto > 0.0 ? quanto : max(-0.24, quanto * 0.4);
	}
	// Il lampo le schiarisce, poi si scuriscono: cosi dietro le scritte sono piu spente (R-COS-2018).
	if (t > 0.35 && fine != COLLASSO && fine != NEBULOSA) {
		quanto += clamp(1.0 - t / 1.2, 0.0, 1.0) * 0.9;
	}
	vec3 colore = tono(COLOR.rgb, quanto);
	colore = mix(colore, SCURO, 0.22 * smoothstep(1.2, 2.0, t) * (genere == CUORE && resto_disegnato ? 0.0 : 1.0));
	if (tiene < 0.5) {
		colore = mix(colore, colore_della_nube_qui, ritorno);
	}
	ALBEDO = colore;
}

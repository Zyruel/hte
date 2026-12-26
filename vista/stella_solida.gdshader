// Gli strati, i gradini e il cuore della stella della Run in 3D (R-COS-1991). Ogni pezzo ha il suo materiale con il
// suo "tipo"; il colore di base sta nei vertici, e in UV.x il piccolo scarto a caso di ogni faccia. In UV2.x a che
// parte dello strato sta il vertice, dal cerchio di fuori (0) a quello di dentro (1).
shader_type spatial;
render_mode unshaded, cull_disabled;

#include "res://vista/stella_solida_tono.gdshaderinc"

const int STRATO = 0;
const int GRADINO = 1;
const int CUORE = 2;
uniform int tipo = 0;
// Lo strato non acceso e roccia scura con i toni appena visibili (R-COS-1959).
uniform float spento = 0.0;
// Lo strato che si puo comprare si schiarisce e si scurisce piano (R-COS-1998), da 0 a 1.
uniform float pulsa = 0.0;
// Il gradino (R-COS-1996): la parte gia fatta verso il raddoppio si accende da sinistra, quando la camera e vicina.
uniform float fronte = 0.0;
// Meta dell'angolo del gradino che si vede nella vista strati, attorno alla cima.
uniform float apertura_angolare = 0.3;
uniform vec3 colore_del_lato = vec3(0.13, 0.2, 0.37);
// Quanto la camera e vicina (0 lontana, 1 dentro), per i gradini e la pulsazione.
uniform float dentro = 0.0;
// Il cuore prende il colore del ferro man mano che si riempie (R-COS-2090, R-COS-2091). Il colore lo da lo script
// (colori_degli_oggetti.gd).
uniform float pieno_di_ferro = 0.0;
uniform vec3 colore_del_ferro;
const vec3 COLORE_DEL_FRONTE = vec3(1.0, 0.941, 0.722);

// I raggi di adesso dei due bordi del pezzo, per uno strato o un gradino: la stella che invecchia sposta i vertici
// senza rifare la forma. StellaSolida.al_suo_raggio fa lo stesso conto per le schegge.
uniform float raggio_fuori = 0.0;
uniform float raggio_dentro = 0.0;

// "varying": un valore che passa da vertex() a fragment(). Qui la posizione nel modello, per l'angolo del gradino.
varying vec3 posizione;

void vertex() {
	if (tipo != CUORE) {
		VERTEX.xy *= mix(raggio_fuori, raggio_dentro, UV2.x) / max(length(VERTEX.xy), 0.0001);
	}
	posizione = VERTEX;
}

void fragment() {
	float luce = verso_la_luce(NORMAL, VIEW);
	float scarto = UV.x;
	vec3 base = COLOR.rgb;
	if (tipo == STRATO) {
		base = mix(base, SCURO, 0.75 * spento);
		float quanto = (luce - 0.66) * 1.15 + scarto * (1.0 - 0.7 * spento) + pulsa * 0.55 * (1.0 - dentro);
		ALBEDO = tono(base, quanto);
	} else if (tipo == CUORE) {
		base = mix(base, colore_del_ferro, pieno_di_ferro);
		float quanto = (luce - 0.66) * 1.15 + scarto;
		// Sul cuore l'ombra e limitata, perche il numero si legga sempre (R-COS-1994).
		ALBEDO = tono(base, quanto > 0.0 ? quanto : max(-0.24, quanto * 0.4));
	} else {
		vec3 lato = tono(colore_del_lato, (luce - 0.3) * 0.8);
		float angolo = atan(posizione.x, posizione.y);
		float dove = (angolo + apertura_angolare) / (2.0 * apertura_angolare);
		vec3 acceso = dove < fronte ? COLORE_DEL_FRONTE : SCURO;
		if (abs(angolo) > apertura_angolare + 0.1) {
			acceso = lato;
		}
		ALBEDO = mix(lato, acceso, dentro);
	}
}

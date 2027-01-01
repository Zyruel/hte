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
// Lo strato appena nato e quasi bianco, e prende il suo colore mentre cresce (R-COS-2411).
uniform float nasce = 0.0;
uniform vec3 colore_del_lato = vec3(0.13, 0.2, 0.37);
// Il cuore prende il colore del ferro man mano che si riempie (R-COS-2385, R-COS-2224). Il colore lo da lo script
// (colori_degli_oggetti.gd).
uniform float pieno_di_ferro = 0.0;
uniform vec3 colore_del_ferro;
// Il filo chiaro sul bordo di fuori di ogni strato, in parti del suo raggio, e l'anello scuro attorno alla cupola.
const float FILO_CHIARO = 0.033;
const float ANELLO_SCURO = 0.93;
const vec3 SCURO_DEL_CUORE = vec3(0.039, 0.047, 0.094);
uniform float raggio_del_cuore = 5.2;

// I raggi di adesso dei due bordi del pezzo, per uno strato o un gradino: la stella che invecchia sposta i vertici
// senza rifare la forma. StellaSolida.al_suo_raggio fa lo stesso conto per le schegge.
uniform float raggio_fuori = 0.0;
uniform float raggio_dentro = 0.0;

// "varying": un valore che passa da vertex() a fragment(). Qui la posizione nel modello, per l'anello del cuore.
varying vec3 posizione;
varying vec3 nel_mondo;

void vertex() {
	if (tipo != CUORE) {
		VERTEX.xy *= mix(raggio_fuori, raggio_dentro, UV2.x) / max(length(VERTEX.xy), 0.0001);
	}
	posizione = VERTEX;
	nel_mondo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float luce = verso_la_luce(NORMAL, VIEW);
	float scarto = UV.x;
	vec3 base = COLOR.rgb;
	if (tipo == STRATO) {
		if (UV2.x * (raggio_fuori - raggio_dentro) < FILO_CHIARO * raggio_fuori) {
			base = mix(base, vec3(1.0), 0.22);
		}
		base = mix(base, SCURO, 0.75 * spento);
		float quanto = (luce - 0.58) * 0.7 + scarto * (1.0 - 0.7 * spento);
		ALBEDO = mix(tono(base, quanto), CHIARO, 0.85 * nasce);
	} else if (tipo == CUORE) {
		base = mix(base, colore_del_ferro, pieno_di_ferro);
		float quanto = (luce - 0.66) * 1.15 + scarto;
		// Sul cuore l'ombra e limitata (R-COS-2244): resta chiaro anche girato.
		ALBEDO = tono(base, quanto > 0.0 ? quanto : max(-0.24, quanto * 0.4));
		if (length(posizione.xy) > ANELLO_SCURO * raggio_del_cuore) {
			ALBEDO = SCURO_DEL_CUORE;
		}
	} else {
		ALBEDO = tono(colore_del_lato, (luce - 0.3) * 0.8);
	}
	if (tipo != GRADINO) {
		ALBEDO = con_le_luci(ALBEDO, nel_mondo, CAMERA_POSITION_WORLD);
	}
}

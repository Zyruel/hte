// Le due facce del taglio della stella in sezione (R-COS-776): gli strati (R-COS-777), i fronti
// dove brucia ogni fusione e i granelli che li attraversano (R-COS-779).
//
// Uno shader e un programma che la scheda grafica fa girare per ogni punto (fragment) delle facce.
// Qui non ci sono luci: il colore e pieno, come nel resto del Plastico (R-GEN-321). I numeri li
// manda vista/stella.gd, che li legge dalla logica (logica/sezione_della_stella.gd).
shader_type spatial;
render_mode unshaded, cull_disabled;

// Il raggio della stella, per portare la distanza dal centro tra 0 e 1.
uniform float raggio_della_stella = 1.0;
// Gli strati, dal piu esterno: il raggio del bordo esterno (da 0 a 1) e il colore.
uniform int quanti_strati = 1;
uniform float raggi[5];
uniform vec4 colori[5];
// I fronti: raggio, forza (da 0 a 1), colore del combustibile e colore della cenere.
uniform int quanti_fronti = 0;
uniform float fronti_raggio[6];
uniform float fronti_forza[6];
uniform vec4 fronti_combustibile[6];
uniform vec4 fronti_cenere[6];
// Il tempo dell'animazione, in secondi: lo fa avanzare vista/stella.gd.
uniform float tempo = 0.0;

// Le facce del taglio sono poligoni, come la stella: gli anelli si disegnano con 16 lati.
const float LATI = 16.0;
const float PI_GRECO = 3.14159265;

// "varying": un valore che passa da vertex() a fragment(). Qui la posizione nel modello.
varying vec3 posizione;

void vertex() {
	posizione = VERTEX;
}

// Un numero a caso, sempre lo stesso per lo stesso n: serve a dare a ogni granello il suo ritmo.
float a_caso(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	// Sulle due facce, una sta nel piano x-y e l'altra nel piano z-y: la distanza dall'asse e
	// la lunghezza di x e z insieme, l'altezza e y.
	float lato = length(posizione.xz);
	float alto = posizione.y;
	float r = length(vec2(lato, alto)) / raggio_della_stella;
	float angolo = atan(alto, lato);   // da -90 a +90 gradi

	// La distanza "a poligono": un anello di 16 lati invece di un cerchio.
	float settore = 2.0 * PI_GRECO / LATI;
	float dentro_il_settore = mod(angolo + settore * 0.5, settore) - settore * 0.5;
	float rp = r * cos(dentro_il_settore) / cos(settore * 0.5);

	// Lo strato: il piu interno che contiene questo punto.
	vec3 colore = colori[0].rgb;
	for (int i = 1; i < 5; i++) {
		if (i < quanti_strati && rp < raggi[i]) {
			colore = colori[i].rgb;
		}
	}

	// I fronti e i granelli.
	float u = (angolo + PI_GRECO * 0.5) / PI_GRECO;   // da 0 a 1 lungo il bordo del taglio
	for (int i = 0; i < 6; i++) {
		if (i >= quanti_fronti) {
			break;
		}
		float rf = fronti_raggio[i];
		float forza = fronti_forza[i];
		// Il fronte pulsa: tre gradini di luce, non una sfumatura, per restare piatto come il Plastico.
		float onda = 0.5 + 0.5 * sin(tempo * (1.5 + 2.5 * forza) + float(i) * 1.7);
		float gradino = floor(onda * 3.0) / 2.0;
		float spessore = 0.005 + 0.007 * forza * (0.5 + 0.5 * gradino);
		if (abs(rp - rf) < spessore) {
			colore = mix(colore, vec3(1.0, 0.96, 0.82), 0.30 + 0.60 * gradino * forza);
		}
		// I granelli: lungo il fronte ci sono 22 posti; in ognuno un granello di combustibile scende
		// verso il centro, passa il fronte e prende il colore della cenere. Quanti posti hanno un
		// granello, e quanto in fretta scende, dipende dalla forza del fronte.
		float posti = 22.0;
		float posto = floor(u * posti);
		float caso = a_caso(posto + float(i) * 31.0);
		if (caso < 0.25 + 0.75 * forza) {
			float corsa = 0.05;
			float avanzamento = fract(caso * 7.0 + tempo * (0.15 + 0.35 * forza));
			float rg = rf + corsa * (1.0 - 1.6 * avanzamento);
			float centro_del_posto = (posto + 0.5) / posti;
			// La distanza lungo l'arco, in unita di raggio, perche i granelli restino quadrati.
			float lungo = abs(u - centro_del_posto) * PI_GRECO * max(rf, 0.05);
			float grandezza = 0.016;
			if (abs(rp - rg) < grandezza && lungo < grandezza && rg > 0.0) {
				colore = rg > rf ? fronti_combustibile[i].rgb : fronti_cenere[i].rgb;
			}
		}
	}
	// COLOR viene dai vertici: dice quanto e chiara la faccia (le due facce hanno due luci diverse).
	ALBEDO = colore * COLOR.r;
}

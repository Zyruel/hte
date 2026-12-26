// I grani chiari che scorrono dentro un filone della discesa (prompt 138, R-COS-1933): la scheda grafica li sposta a
// ogni fotogramma, senza che la mappa si ridisegni dallo script. Disegna su un nastro lungo il filone
// (CorrentiDellaDiscesa.nastro): UV.x e la strada fatta dall'inizio del filone, UV.y la distanza dal suo asse, tutte e
// due in punti della discesa.
shader_type canvas_item;
render_mode unshaded;

uniform vec4 colore;
// Pieno, vuoto, pieno, vuoto, in punti della discesa.
uniform vec4 disegno;
uniform float mezza_larghezza = 2.5;
// Punti della discesa al secondo, dal nodo di partenza verso quello d'arrivo.
uniform float velocita = 40.0;
// Oltre questa strada i grani non si vedono: il filone che si sta disegnando in un passaggio.
uniform float fino = 100000.0;

// Quanto e dentro un grano che va da "a" a "b", con le punte tonde.
float grano(float s, float a, float b, float y) {
	float dx = max(max(a - s, s - b), 0.0);
	return 1.0 - smoothstep(mezza_larghezza - 0.7, mezza_larghezza + 0.5, length(vec2(dx, y)));
}

void fragment() {
	float periodo = disegno.x + disegno.y + disegno.z + disegno.w;
	float s = mod(UV.x - TIME * velocita + mezza_larghezza, periodo) - mezza_larghezza;
	float secondo = disegno.x + disegno.y;
	float a = max(grano(s, 0.0, disegno.x, UV.y), grano(s, secondo, secondo + disegno.z, UV.y));
	if (UV.x > fino) {
		a = 0.0;
	}
	COLOR = vec4(colore.rgb, colore.a * a);
}

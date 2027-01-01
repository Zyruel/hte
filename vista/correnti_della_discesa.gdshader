// Un filone della discesa dell'albero, o l'inizio di un filo che se ne stacca (li UV.y resta quella della larghezza di
// partenza, anche dove il nastro si stringe): una scia di polvere che scorre, un velo morbido con sopra i grani finissimi (il gas
// non ha facce). La scheda grafica la muove a ogni fotogramma, senza che la mappa si ridisegni dallo script. Disegna su un
// nastro lungo il filone (CorrentiDellaDiscesa.nastro): UV.x e la strada fatta dall'inizio, UV.y la distanza dal suo asse,
// tutte e due in punti della discesa.
shader_type canvas_item;
render_mode unshaded;

uniform vec4 colore;
// Quanto la scia si allarga da ogni lato, in punti della discesa.
uniform float mezza_larghezza = 14.0;
// Punti della discesa al secondo, dal nodo di partenza verso quello d'arrivo; zero la ferma.
uniform float velocita = 34.0;
// Oltre questa strada non si vede: il filone che si sta disegnando in un passaggio.
uniform float fino = 100000.0;
// Tra queste due strade la polvere si spegne: quella di una diramazione, che diventa filo.
uniform float muore_da = 100000.0;
uniform float muore_a = 100001.0;

float caso(vec2 p) {
	p = fract(mod(p, 289.0) * vec2(0.1031, 0.1130));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.31);
}

// Macchie morbide, tra 0 e 1.
float macchie(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(caso(i), caso(i + vec2(1.0, 0.0)), f.x), mix(caso(i + vec2(0.0, 1.0)), caso(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = vec2(UV.x - TIME * velocita, UV.y);
	float dal_mezzo = abs(p.y + (macchie(vec2(p.x / 34.0, 3.0)) - 0.5) * 9.0) / mezza_larghezza;
	float velo = exp(-dal_mezzo * dal_mezzo * 9.0) * (0.25 + 0.75 * macchie(p / 11.0));
	// Un grano ogni casella, spostato a caso, tondo, e meno fitto lontano dall'asse.
	vec2 casella = floor(p / 4.0);
	float sorte = caso(casella);
	vec2 posto = (vec2(caso(casella + 17.0), caso(casella + 41.0)) - 0.5) * 2.2;
	float grano = 1.0 - smoothstep(0.7, 1.5, length((fract(p / 4.0) - 0.5) * 4.0 - posto));
	grano *= step(0.35 + dal_mezzo * 1.1, sorte) * (0.4 + 0.6 * caso(casella + 5.0));
	float dentro = step(UV.x, fino) * smoothstep(0.0, 24.0, UV.x) * (1.0 - smoothstep(muore_da, muore_a, UV.x));
	COLOR = vec4(mix(colore.rgb, vec3(1.0, 0.96, 0.86), grano * 0.35), colore.a * dentro * min(velo * 0.8 + grano * 0.85, 1.0));
}

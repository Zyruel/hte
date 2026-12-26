// I solidi dei nodi dell'albero (R-COS-1671), disegnati da vista/solidi_dell_albero.gd: la luce sulle facce di ognuno,
// calcolata qui dalla scheda grafica invece che dallo script, cosi costa quasi niente anche con 180 nodi. I solidi stanno
// fermi (R-COS-1928): qui non si usa il tempo, e a mappa ferma il gioco puo non ridisegnare.
//
// Uno shader "spatial" lavora sui solidi 3D. INSTANCE_CUSTOM.y e la misura del nodo durante un'animazione (1 ferma), e
// INSTANCE_CUSTOM.z il bagliore di quando si apre (0 niente), scritti dallo script.
// Va con il renderer Compatibility (F-GEN-084).
shader_type spatial;
// Niente luce del motore: la luce finta dello stile Plastico, come nella stella, si calcola qui sotto.
render_mode unshaded, cull_disabled;

// La direzione della luce finta, la stessa di PezziDelleImmagini.LUCE.
uniform vec3 luce = vec3(-0.5, 0.8, 0.45);
// Il bagliore di un nodo che si apre: il colore verso cui va.
uniform vec3 c_bagliore = vec3(1.0, 1.0, 1.0);

// I sei toni della luce finta, dal piu scuro al piu chiaro: la faccia davanti prende il quinto, 1, cosi un solido ha il
// colore del suo stato (l'avorio resta avorio).
const float TONI[6] = float[6](0.50, 0.64, 0.80, 0.92, 1.0, 1.08);

void vertex() {
	VERTEX *= INSTANCE_CUSTOM.y;
	float quanta = clamp(dot(NORMAL, normalize(luce)) * 0.5 + 0.5, 0.0, 0.999);
	float tono = TONI[int(quanta * 6.0)];
	COLOR.rgb = mix(min(COLOR.rgb * tono, vec3(1.0)), c_bagliore, INSTANCE_CUSTOM.z);
}

void fragment() {
	// Il solido velato (il nodo da scoprire nella forma "velato") ha in piu la riga della trasparenza, aggiunta dallo
	// script: una riga ALPHA fa del materiale un materiale trasparente, che costa di piu, e qui non serve.
	ALBEDO = COLOR.rgb;
}

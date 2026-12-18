// I solidi dei nodi dell'albero (R-COS-1671), disegnati da vista/solidi_dell_albero.gd: il movimento di ognuno e la luce
// sulle sue facce, calcolati qui dalla scheda grafica invece che dallo script, cosi costano quasi niente anche con 180
// nodi.
//
// Uno shader "spatial" lavora sui solidi 3D. In vertex() ogni punto del solido, prima di essere messo al suo posto nella
// galassia, si muove nel modo scelto (prompt 103): ondeggia, gira o galleggia. La fase e diversa per ogni nodo
// (INSTANCE_CUSTOM.x, scritto dallo script), cosi i nodi non si muovono tutti insieme. INSTANCE_CUSTOM.y e la misura del
// nodo durante un'animazione (1 ferma), e INSTANCE_CUSTOM.z il bagliore di quando si apre (0 niente).
// Va con il renderer Compatibility (F-GEN-084).
shader_type spatial;
// Niente luce del motore: la luce finta dello stile Plastico, come nella stella, si calcola qui sotto.
render_mode unshaded, cull_disabled;

// Il modo del moto: 0 ondeggia, 1 gira, 2 galleggia (SolidiDellAlbero.MODI_DEL_MOTO).
uniform int modo = 0;
// Ondeggia: quanto, in radianti, e quanto in fretta.
uniform float ondeggia = 0.22;
uniform float velocita = 0.8;
// Gira: un giro intero ogni tanti secondi.
uniform float secondi_del_giro = 9.0;
// Galleggia: quanto sale e scende, nella misura del solido, e ogni quanti secondi.
uniform float quanto_galleggia = 0.16;
uniform float secondi_del_galleggiare = 3.2;
// La direzione della luce finta, nel solido fermo: la stessa di PezziDelleImmagini.LUCE.
uniform vec3 luce = vec3(-0.5, 0.8, 0.45);
// Il bagliore di un nodo che si apre: il colore verso cui va.
uniform vec3 c_bagliore = vec3(1.0, 1.0, 1.0);

// I sei toni della luce finta: quelli di PezziDelleImmagini.toni su un grigio di 0,78, dal piu scuro al piu chiaro.
// Il colore dello stato del nodo li tinge.
const float TONI[6] = float[6](0.2964, 0.4212, 0.5616, 0.78, 0.824, 0.8724);

mat3 giro_attorno_a_y(float a) {
	float c = cos(a);
	float s = sin(a);
	return mat3(vec3(c, 0.0, -s), vec3(0.0, 1.0, 0.0), vec3(s, 0.0, c));
}

mat3 giro_attorno_a_x(float a) {
	float c = cos(a);
	float s = sin(a);
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, c, s), vec3(0.0, -s, c));
}

void vertex() {
	float fase = INSTANCE_CUSTOM.x * 6.2831;
	// Con il moto spento lo script scrive 0.0 al posto del tempo: senza il tempo il gioco puo non ridisegnare a mappa
	// ferma (prova dei fotogrammi del prompt 102).
	float t = TIME;
	mat3 r = mat3(1.0);
	vec3 su = vec3(0.0);
	if (modo == 1) {
		// Un giro intero attorno all'asse del solido, sempre nello stesso verso.
		r = giro_attorno_a_y(t * 6.2831 / secondi_del_giro + fase);
	} else if (modo == 2) {
		// Sale e scende, e intanto si piega appena, come una cosa che galleggia.
		float onda = t * 6.2831 / secondi_del_galleggiare + fase;
		su = vec3(0.0, sin(onda) * quanto_galleggia, 0.0);
		r = giro_attorno_a_y(sin(onda * 0.5) * 0.18) * giro_attorno_a_x(cos(onda) * 0.08);
	} else {
		r = giro_attorno_a_y(sin(t * velocita + fase) * ondeggia);
	}
	float misura = INSTANCE_CUSTOM.y;
	VERTEX = (r * VERTEX) * misura + su;
	// La luce resta ferma mentre il solido si muove: il tono viene dalla normale girata.
	vec3 n = normalize(r * NORMAL);
	float quanta = clamp(dot(n, normalize(luce)) * 0.5 + 0.5, 0.0, 0.999);
	float tono = TONI[int(quanta * 6.0)];
	COLOR.rgb = mix(COLOR.rgb * tono, c_bagliore, INSTANCE_CUSTOM.z);
}

void fragment() {
	// Il solido velato (il nodo da scoprire nella forma "velato") ha in piu la riga della trasparenza, aggiunta dallo
	// script: una riga ALPHA fa del materiale un materiale trasparente, che costa di piu, e qui non serve.
	ALBEDO = COLOR.rgb;
}

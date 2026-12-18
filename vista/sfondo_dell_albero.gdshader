// Lo sfondo della galassia dell'albero (R-COS-1668), che si accende con i nodi aperti (R-COS-1669). Sta sotto i nodi e
// le linee: lo disegna un ColorRect figlio di AlberoDisegnato, dietro al suo _draw().
//
// Uno shader "canvas_item" lavora sui punti di un pezzo d'interfaccia 2D. Per ogni punto dello schermo:
// 1. dal punto dello schermo al punto della galassia, con lo zoom e il centro della mappa;
// 2. dalla galassia alle due immagini preparate da vista/sfondo_dell_albero.gd: la forma (i bracci, cioe i legami
//    dell'albero sfumati) e la luce (attorno ai nodi aperti);
// 3. il nucleo sulla barra, il disco, la polvere e le stelline si calcolano qui, con i numeri.
// Va bene con il renderer Compatibility (F-GEN-084): solo immagini, somme e funzioni semplici, niente compute shader.
shader_type canvas_item;

// La misura del riquadro, lo zoom e il punto della galassia al centro del riquadro: come in AlberoDisegnato.
uniform vec2 misura = vec2(400.0, 600.0);
uniform float zoom = 1.0;
uniform vec2 centro = vec2(0.0);
// Quanto si schiaccia in altezza il piano della galassia, guardato di sbieco (prova del prompt 102): 1 piatto.
uniform float schiaccia = 1.0;
// Il rettangolo della galassia coperto dalle due immagini, in punti della galassia.
uniform vec2 origine = vec2(-1000.0);
uniform vec2 estensione = vec2(2000.0);
// La forma: R i bracci stretti, G l'alone largo dei bracci. La luce: R quanto e acceso il punto.
uniform sampler2D forma : filter_linear, repeat_disable;
uniform sampler2D luce : filter_linear, repeat_disable;
// La luce di prima, e quanto si e passati alla luce di adesso (0 prima, 1 adesso): quando un nodo si apre, la luce
// attorno si accende piano (prompt 103, R-COS-1669).
uniform sampler2D luce_prima : filter_linear, repeat_disable;
uniform float mescola = 1.0;
// La barra, cioe il tronco: da dove a dove va, sull'asse x (y = 0).
uniform float barra_da = -300.0;
uniform float barra_a = 300.0;
// Quanto si vede la galassia dove e spenta, da 0 (nera) a 1 (accesa come il resto).
uniform float buio = 0.15;
// I colori, come sono scritti in stile.gd, senza "source_color" (come negli altri shader del gioco).
uniform vec4 c_fondo;
uniform vec4 c_nucleo;
uniform vec4 c_braccio;
uniform vec4 c_alone;
uniform vec4 c_polvere;
uniform vec4 c_nebulosa;

// Un numero a caso tra 0 e 1 per un punto, sempre lo stesso per lo stesso punto. Senza seno: con i numeri grandi, sui
// telefoni con la precisione ridotta, il seno da strisce.
float a_caso(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// Un rumore morbido: i numeri a caso degli angoli di una cella, mescolati in modo dolce.
float rumore(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(a_caso(i), a_caso(i + vec2(1.0, 0.0)), u.x),
		mix(a_caso(i + vec2(0.0, 1.0)), a_caso(i + vec2(1.0, 1.0)), u.x), u.y);
}

// Tre rumori uno sull'altro, ognuno piu fitto e piu leggero: la polvere ha i bordi frastagliati.
float polvere(vec2 p) {
	return rumore(p) * 0.55 + rumore(p * 2.1 + 7.0) * 0.3 + rumore(p * 4.3 + 13.0) * 0.15;
}

void fragment() {
	// 1. Il punto della galassia sotto questo punto dello schermo.
	vec2 g = (UV * misura - misura * 0.5) / vec2(zoom, zoom * schiaccia) + centro;
	vec2 t = (g - origine) / estensione;
	vec4 f = texture(forma, t);
	float bracci = f.r;
	float alone = f.g;
	float acceso = mix(texture(luce_prima, t).r, texture(luce, t).r, mescola);

	// 2. Il nucleo: caldo sulla barra, piu largo al centro; e il disco, un velo largo attorno.
	float lungo = clamp(g.x, barra_da, barra_a);
	float dalla_barra = length(g - vec2(lungo, 0.0));
	float centro_barra = (barra_da + barra_a) * 0.5;
	float nucleo = exp(-pow(dalla_barra / 60.0, 2.0)) * 0.45 + exp(-pow(length(g - vec2(centro_barra, 0.0)) / 260.0, 2.0)) * 0.35;
	float disco = exp(-pow(length(g * vec2(1.0, 1.25)) / 1000.0, 2.0)) * 0.35;

	// 3. La polvere scura lungo i bracci, sul bordo dove l'alone c'e e il braccio stretto no.
	float p = polvere(g / 70.0);
	float corsia = alone * (1.0 - bracci) * smoothstep(0.45, 0.75, p);

	// 4. Le stelline: in alcune celle un punto piccolo, in un posto a caso della cella, piu fitte dove la galassia e
	// piena. La cella e in punti dello schermo, cosi le stelline restano piccole a ogni zoom.
	vec2 nello_schermo = g * zoom / 7.0;
	vec2 cella = floor(nello_schermo);
	float caso = a_caso(cella);
	float fitte = clamp(alone * 0.7 + disco + nucleo * 0.3, 0.0, 1.0);
	vec2 dove = vec2(a_caso(cella + 5.3), a_caso(cella + 9.7)) * 0.6 + 0.2;
	float punto = 1.0 - smoothstep(0.06, 0.16, length(fract(nello_schermo) - dove));
	float stella = step(1.0 - 0.12 * fitte - 0.01, caso) * punto * (0.35 + 0.65 * a_caso(cella + 3.1));

	// La luce: dove i nodi sono aperti la galassia si vede tutta; altrove resta "buio".
	float quanta = mix(buio, 1.0, clamp(acceso, 0.0, 1.0));

	// La luce si somma, poi si "comprime": dove e tanta (la barra) si avvicina al suo colore senza diventare bianca,
	// cosi i nodi sopra restano leggibili. Dove i nodi aperti sono fitti il braccio vira al rosa, e ci sono le nebulose:
	// macchie rosa frastagliate dalla polvere, come le regioni dove nascono le stelle (scelta di design "Nebulose").
	vec3 braccio = mix(c_braccio.rgb, c_nebulosa.rgb, smoothstep(0.35, 0.8, acceso * bracci));
	vec3 somma = c_alone.rgb * (alone * 0.55 + disco);
	somma += braccio * bracci * 0.6 * (1.0 - nucleo);
	somma += c_nucleo.rgb * nucleo * 1.2;
	float nube = smoothstep(0.55, 0.95, acceso) * bracci * smoothstep(0.35, 0.7, polvere(g / 45.0 + 3.0));
	somma += c_nebulosa.rgb * nube * 0.5;
	somma *= quanta;
	vec3 colore = c_fondo.rgb + (vec3(1.0) - exp(-somma * 1.4)) * 0.85;
	colore = mix(colore, c_polvere.rgb, corsia * 0.75);
	colore += vec3(stella) * 0.8 * quanta;
	COLOR = vec4(colore, 1.0);
}

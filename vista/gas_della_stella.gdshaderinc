// Il disco di gas dell'Accrescimento nella Run in 3D (R-COS-2260, R-COS-2388): un velo morbido a fasce e grani finissimi,
// inclinato attorno alla stella e fermo nello spazio, che gira piu in fretta vicino a lei, con il gas che scende a
// spirale. La scheda grafica mette ogni vertice al suo posto: VERTEX dice il raggio (x) e l'angolo di partenza (y); UV.x
// che pezzo e (0 un grano, 1 un grano che scende, 2 il velo) e UV.y la velocita o la fase; UV2 quanto e grande il grano e
// quanto sta sopra il piano; COLOR.r la tinta, da fuori a dentro, COLOR.g quanto e piu chiaro o piu scuro, COLOR.a
// quanto si vede.
//
// Lo includono due shader, i grani (con A_GRANI) e il velo: Godot disegna a punti ogni forma il cui shader scrive
// POINT_SIZE, e il velo e fatto di triangoli.

uniform float quanto_si_vede = 1.0;
// I secondi da cui gira: fermi con le animazioni ridotte.
uniform float secondi = 0.0;
// Il raggio dell'anello caldo, quello attorno a cui stanno le misure del disco.
uniform float raggio = 1.0;
// Le quattro tinte del gas, che seguono il colore della stella (R-COS-2099).
uniform vec3 colori[4];

// Un evento a schermo muove il disco e lo tinge (MotiDegliEventi.disco). Le misure della mossa sono quelle dei disegni,
// con l'anello caldo a 160; "a" e l'angolo sul piano.
uniform int mossa = 0;
uniform vec4 numeri;
uniform vec3 tinta_dell_evento;
uniform float forza = 0.0;
uniform float angolo = 0.0;
uniform float largo = 1000.0;
uniform float trema = 0.0;

varying vec4 tinta;
// Dove sta il punto sul piano del disco, in raggi della stella.
varying vec2 sul_piano;

const float GIRO = 0.82;
// Il velo si disegna due volte, sfasate di mezzo periodo, e si passa dall'una all'altra: girando piu in fretta dentro che
// fuori, altrimenti il rumore si arrotolerebbe senza fine.
const float PERIODO_DEL_VELO = 14.0;

float caso(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float rumore(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(caso(i), caso(i + vec2(1.0, 0.0)), f.x), mix(caso(i + vec2(0.0, 1.0)), caso(i + vec2(1.0)), f.x), f.y);
}

float nuvole(vec2 p) {
	return 0.55 * rumore(p) + 0.3 * rumore(p * 2.3 + 7.0) + 0.15 * rumore(p * 5.1 + 3.0);
}

// Il rumore del velo in un punto, dopo "fase" parti del periodo numero "quale": ogni periodo ha il suo rumore.
float velo(vec2 punto, float q, float fase, float quale) {
	float a = -(GIRO / pow(q, 1.5) * (fase - 0.5) * PERIODO_DEL_VELO);
	return nuvole(mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * punto * 5.0 + mod(quale, 64.0) * 17.0);
}

float scarto(float a, float b) {
	return atan(sin(a - b), cos(a - b));
}

// Di quanto si sposta un punto del disco: x lungo il raggio, y in basso sullo schermo.
vec2 spostamento(float r, float a) {
	if (mossa == 1) {
		// Un urto che corre in tondo da "numeri.x": numeri.y il tempo, z quanto, w la velocita.
		if (numeri.y <= 0.0) {
			return vec2(0.0);
		}
		float d = abs(scarto(a, numeri.x));
		float k = exp(-numeri.y * 0.9) * exp(-pow((d - numeri.w * numeri.y) / 0.34, 2.0));
		return vec2(numeri.z * 0.7 * k, -numeri.z * k);
	}
	if (mossa == 2) {
		return vec2(numeri.x * (1.4 - (r - 160.0) / 120.0), 0.0);
	}
	if (mossa == 3) {
		return numeri.x * vec2(sin(2.0 * a), 0.5 * cos(2.0 * a));
	}
	if (mossa == 4) {
		float d = scarto(a, numeri.x);
		return numeri.y * vec2(0.6 * cos(2.0 * d), -cos(d) * (r - 120.0) / 90.0);
	}
	if (mossa == 5) {
		return vec2(0.0, numeri.x * sin(a * 9.0 + numeri.y * 40.0) * sin(a * 4.0 - numeri.y * 23.0));
	}
	if (mossa == 6) {
		return vec2(0.0, numeri.x * sin(a * 7.0 + trema) * exp(-pow((r - 158.0 - numeri.y * 110.0) / 40.0, 2.0)));
	}
	return vec2(0.0);
}

void vertex() {
	float r = VERTEX.x;
	float a = VERTEX.y;
	float chiaro = COLOR.g - 0.5;
	float alfa = COLOR.a;
	if (UV.x < 0.5) {
		a += secondi * UV.y;
	} else if (UV.x < 1.5) {
		// Il gas che scende: da 1,45 volte il raggio alla stella in 5,2 secondi, sempre piu in fretta, e li si spegne.
		float e = fract(secondi / 5.2 + UV.y);
		r = raggio * mix(1.45, 0.99, e * e);
		a += e * 5.4 + e * e * 3.0;
		alfa *= min(1.0, e * 5.0) * (1.0 - smoothstep(0.88, 1.0, e));
	}
	sul_piano = vec2(cos(a), sin(a)) * r / raggio;
	float unita = raggio / 160.0;
	vec2 mosso = spostamento(r / unita, a);
	r += mosso.x * unita;
	vec3 punto = vec3(cos(a) * r, -(sin(a) * 0.25 - cos(a) * 0.16) * r - mosso.y * unita + UV2.y * raggio, sin(a) * r);
	float scala_delle_tinte = clamp(UV.x > 1.5 ? 1.0 - (r / raggio - 1.2) / 0.95 : COLOR.r, 0.0, 1.0) * 3.0;
	int prima = int(min(scala_delle_tinte, 2.0));
	vec3 colore = mix(colori[prima], colori[prima + 1], scala_delle_tinte - float(prima));
	// Il gas e illuminato dalla stella: piu chiaro delle sue tinte, che sono quelle dell'ombra.
	colore = min(colore * 1.3 + 0.03, vec3(1.0));
	if (UV.x > 1.5) {
		chiaro = 0.0;
	}
	colore = chiaro > 0.0 ? mix(colore, vec3(1.0), chiaro) : colore * (1.0 + chiaro);
	float acceso = clamp(forza * exp(-pow(scarto(a, angolo) / largo, 2.0)), 0.0, 1.0);
	colore = mix(colore, tinta_dell_evento, acceso);
	alfa = clamp(alfa + acceso * 0.45, 0.0, 1.0);
	tinta = vec4(colore, alfa);
	// Sullo schermo il disco e piatto come nei disegni (R-COS-2316): con la prospettiva la parte davanti scenderebbe il doppio e
	// uscirebbe dai lati. La profondita resta quella vera, cosi passa dietro e davanti alla stella.
	vec4 vero = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(punto, 1.0);
	vec4 piatto = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(punto.xy, 0.0, 1.0);
	POSITION = vec4(piatto.xy / piatto.w * vero.w, vero.zw);
#ifdef A_GRANI
	POINT_SIZE = max(UV2.x * VIEWPORT_SIZE.x / 720.0, 1.2);
#endif
}

// Quanto gas c'e a quel raggio: le tre fasce di DiscoDellaStella, dai bordi morbidi.
float fasce(float q) {
	float dentro = smoothstep(1.14, 1.22, q) * (1.0 - smoothstep(1.3, 1.4, q));
	float mezzo = smoothstep(1.36, 1.46, q) * (1.0 - smoothstep(1.55, 1.66, q));
	float fuori = smoothstep(1.62, 1.74, q) * (1.0 - smoothstep(1.82, 2.1, q));
	return max(max(dentro, mezzo * 0.85), fuori * 0.6);
}

void fragment() {
	ALBEDO = tinta.rgb;
	float alfa = tinta.a;
#ifdef A_GRANI
	alfa *= smoothstep(1.0, 0.45, length(POINT_COORD - 0.5) * 2.0);
#else
	float q = length(sul_piano);
	float fase = secondi / PERIODO_DEL_VELO;
	float una = fract(fase);
	float altra = fract(fase + 0.5);
	float n = mix(velo(sul_piano, q, una, floor(fase)), velo(sul_piano, q, altra, floor(fase + 0.5) + 31.0), abs(una * 2.0 - 1.0));
	alfa = fasce(q) * smoothstep(0.3, 0.68, n) * 0.6 + (tinta.a - 1.0);
#endif
	ALPHA = clamp(alfa, 0.0, 1.0) * quanto_si_vede;
}

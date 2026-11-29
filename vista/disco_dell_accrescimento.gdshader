// Il disco dell'Accrescimento nella stella in sezione: un disco sottile di gas sull'equatore, fuori dalla
// stella, con lo stesso spicchio tolto della stella (R-COS-776); granelli di gas scorrono verso la stella
// e arrivano a un anello caldo sulla superficie, all'equatore, che pulsa con la forza dell'Accrescimento.
// Le stelle massicce che si formano accrescono cosi: da un disco sull'equatore, con i poli sgombri
// (i fatti in docs/cosmo/02-fatti-e-fonti.md).
//
// Come il taglio della stella (taglio_della_stella.gdshader), niente luci: colori pieni a gradini, come
// nel Plastico (R-GEN-321). Il disco e pieno, non trasparente: la scena della stella ha il fondo trasparente,
// e un colore mezzo trasparente sopra di lei esce quasi nero (provato sui fotogrammi). La forza la manda
// vista/stella.gd, che la legge dalla logica.
shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float raggio_della_stella = 1.0;
// Dove finisce il disco, in raggi della stella.
uniform float raggio_esterno = 1.4;
// Da 0 a 1: quanto produce l'Accrescimento rispetto al generatore che produce di piu.
uniform float forza = 0.5;
uniform vec4 colore_del_gas;
uniform vec4 colore_dei_granelli;
uniform vec4 colore_dell_anello;
// I colori si passano come sono scritti, senza "source_color": il renderer di compatibilita li disegna cosi
// (come nel taglio della stella).
// Il tempo dell'animazione, in secondi: lo fa avanzare vista/stella.gd, a passi.
uniform float tempo = 0.0;

const float PI_GRECO = 3.14159265;
// I posti dei granelli attorno al disco intero; un quarto cade nello spicchio tolto.
const float POSTI = 28.0;

varying vec3 posizione;

void vertex() {
	posizione = VERTEX;
}

float a_caso(float n) {
	return fract(sin(n * 12.9898) * 43758.5453);
}

void fragment() {
	float r = length(posizione.xz) / raggio_della_stella;
	// v va da 0 (bordo della stella) a 1 (bordo esterno del disco).
	float v = clamp((r - 1.0) / (raggio_esterno - 1.0), 0.0, 1.0);

	// Il gas: tre fasce, piu chiare verso la stella, dove e piu denso e piu caldo, senza sfumature.
	float fascia = floor((1.0 - v) * 3.0) / 2.0;
	vec3 colore = colore_del_gas.rgb * (0.55 + 0.45 * fascia);

	// I granelli scendono a spirale: il posto si sposta un po' con la distanza, come il gas che gira
	// attorno alla stella mentre cade. Quanti posti hanno un granello, e quanto in fretta scende,
	// dipende dalla forza.
	float angolo = atan(posizione.z, posizione.x) + 0.9 * v;
	float u = fract(angolo / (2.0 * PI_GRECO));
	float posto = floor(u * POSTI);
	float caso = a_caso(posto + 7.0);
	if (caso < 0.3 + 0.7 * forza) {
		float avanzamento = fract(caso * 5.0 + tempo * (0.05 + 0.12 * forza));
		float vg = 1.0 - avanzamento;
		float centro_del_posto = (posto + 0.5) / POSTI;
		// Le distanze in raggi della stella, perche i granelli restino quadrati.
		float lungo = abs(u - centro_del_posto) * 2.0 * PI_GRECO * r;
		float lungo_il_raggio = abs(v - vg) * (raggio_esterno - 1.0);
		float grandezza = 0.04;
		if (lungo < grandezza && lungo_il_raggio < grandezza) {
			colore = colore_dei_granelli.rgb;
		}
	}

	// L'anello caldo dove il gas tocca la stella: pulsa a tre gradini di luce, come i fronti.
	if (r < 1.13) {
		float onda = 0.5 + 0.5 * sin(tempo * (1.5 + 2.5 * forza));
		float gradino = floor(onda * 3.0) / 2.0;
		colore = mix(colore_dei_granelli.rgb, colore_dell_anello.rgb, 0.35 + 0.65 * gradino * forza);
	}

	ALBEDO = colore;
}

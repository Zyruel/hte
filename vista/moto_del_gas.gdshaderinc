// I moti del gas delle immagini delle voci (R-COS-2432): ogni ciuffo si sposta da dov'e nella figura ferma, e con i numeri
// a riposo ci torna esatto. "centro" e il posto del ciuffo nel suo nodo, "punto" quello del suo punto attorno al centro.
// I nodi e i numeri li scrive moti_delle_voci.gd, a ogni fotogramma.

// Il posto del gas nel mondo, e il suo contrario: la scheda video da solo i due moltiplicati per il ciuffo.
uniform mat4 nodo = mat4(1.0);
uniform mat4 nodo_al_contrario = mat4(1.0);

// Il disco: da 0 a 1 un moto intero, in cui il gas di dentro fa "giri_dentro" giri e quello di fuori di meno, come i
// pianeti (Keplero). Ogni ciuffo fa giri interi, cosi alla fine la figura e quella di prima.
uniform float gira = 0.0;
uniform float giri_dentro = 0.0;
uniform float raggio_dentro = 1.0;

// L'esplosione: quanto e grande il guscio, 1 com'e nella figura; i ciuffi veloci (0 tutti uguali) arrivano prima.
uniform vec3 da_dove = vec3(0.0);
uniform float grande = 1.0;
uniform float a_scaglioni = 0.0;

// La caduta a spirale verso il centro, da 0 (com'e) a 1 (tutto caduto), dentro "raggio_dentro".
uniform float cade = 0.0;

// Il vento: il gas scorre dal centro in fuori, tra due raggi, e chi esce rientra dal fondo.
uniform float vento = 0.0;
uniform vec2 tra_i_raggi = vec2(0.0, 1.0);

// La strada: quattro punti che il gas segue. "a_ciclo" 1: chi arriva ricomincia; 0: chi arriva sparisce.
uniform vec3 strada[4];
uniform float sulla_strada = 0.0;
uniform float a_ciclo = 0.0;
uniform float percorso = 0.0;

// Le strade: fino a quattro curve di sei punti al massimo, per il gas nato lungo una curva. Il ciuffo porta scritto in COLOR.a
// il numero della sua strada e quanto e avanti: 2,3 e a tre decimi della terza.
uniform vec3 strade[24];
uniform ivec4 punti_delle_strade = ivec4(4);
uniform float sulle_strade = 0.0;

// Le scie una alla volta: quando parte ognuna, e quanto ci mette la sua testa ad arrivare in fondo. "adesso" e il tempo.
uniform float scie = 0.0;
uniform float adesso = 0.0;
uniform float inizi[10];
uniform float corsa = 0.2;

// Lo sciame: ogni ciuffo gira attorno al centro sulla sua orbita, storta a caso; quelli di dentro fanno piu giri.
uniform float sciame = 0.0;
uniform float giri_dello_sciame = 0.0;

// La forma: quanto e spesso il disco (1 com'e), quanto si rialza e si riabbassa, e quanto e ancora una palla in disordine.
uniform float alto = 1.0;
uniform float dondola = 0.0;
uniform float palla = 0.0;
uniform float raggio_della_palla = 1.0;

// L'orbita schiacciata: dove sta il suo mezzo, e quanto e piu stretta in y. Un disco tondo ha (0, 0, 0) e 1.
uniform vec3 mezzo = vec3(0.0);
uniform float stretta = 1.0;

// Fin dove si vede, dal centro, e quanto i ciuffi si accendono uno alla volta.
uniform float visto_fino = 100.0;
uniform float scintille = 0.0;
uniform float quando_scintilla = 0.0;

// L'onda gravitazionale: due bracci a spirale che si allargano nel piano, piu fitti e piu alti quando la coppia stringe.
uniform float onda = 0.0;
uniform float onda_passo = 0.0;
uniform float onda_fitta = 9.0;

// La luce: un fronte che passa a un raggio, il gas ancora caldo, e quanto si vede.
uniform float fronte = -1.0;
uniform float forza_del_fronte = 0.0;
uniform vec3 colore_caldo = vec3(1.0);
uniform float caldo = 0.0;
uniform float visto_il_gas = 1.0;
// 1 mentre il gas scorre, 0 nella figura ferma: chi rientra dal fondo o arriva in fondo svanisce solo durante il moto.
uniform float scorre = 0.0;
// 1 mentre si muove: il gas svanisce prima del bordo del riquadro, che lo taglierebbe con una linea dritta.
uniform float ai_bordi = 0.0;

#include "giri_dei_pianeti.gdshaderinc"

// Il punto a "f" tra "b" e "c" di una curva morbida (Catmull-Rom), con il punto prima e quello dopo.
vec3 tra_due_punti(vec3 a, vec3 b, vec3 c, vec3 d, float f) {
	return 0.5 * (2.0 * b + (c - a) * f + (2.0 * a - 5.0 * b + 4.0 * c - d) * f * f + (3.0 * b - a - 3.0 * c + d) * f * f * f);
}

vec3 sulla_curva(float t) {
	if (t < 0.0) {
		return strada[0] + (strada[1] - strada[0]) * t * 3.0;
	}
	float x = min(t, 0.9999) * 3.0;
	int i = int(x);
	float f = x - float(i);
	vec3 a = strada[max(i - 1, 0)];
	vec3 b = strada[i];
	vec3 c = strada[i + 1];
	vec3 d = strada[min(i + 2, 3)];
	return tra_due_punti(a, b, c, d, f);
}

void ruota(inout vec3 v, float angolo) {
	v.xy = mat2(vec2(cos(angolo), sin(angolo)), vec2(-sin(angolo), cos(angolo))) * v.xy;
}

vec3 sulle_curve(int quale, float t) {
	int quanti = punti_delle_strade[quale];
	float x = clamp(t, 0.0, 0.9999) * float(quanti - 1);
	int i = int(x);
	float f = x - float(i);
	int primo = quale * 6;
	vec3 a = strade[primo + max(i - 1, 0)];
	vec3 b = strade[primo + i];
	vec3 c = strade[primo + i + 1];
	vec3 d = strade[primo + min(i + 2, quanti - 1)];
	return tra_due_punti(a, b, c, d, f);
}

vec3 a_caso_sulla_sfera(float sorte, vec3 dove) {
	float z = fract(sorte * 57.31 + dove.x * 3.7) * 2.0 - 1.0;
	float a = TAU * fract(sorte * 91.7 + dove.y * 5.3);
	return vec3(sqrt(1.0 - z * z) * vec2(cos(a), sin(a)), z);
}

// Attorno a un asse a caso, ma perpendicolare a dove sta il ciuffo: l'orbita resta alla sua distanza.
void nello_sciame(inout vec3 centro, float sorte) {
	float r = max(length(centro), 0.001);
	vec3 qui = centro / r;
	vec3 asse = cross(qui, a_caso_sulla_sfera(sorte, vec3(0.0)));
	asse = length(asse) > 0.01 ? normalize(asse) : vec3(0.0, 1.0, 0.0);
	float giri = max(floor(giri_dello_sciame * (1.0 - 0.7 * min(r, 1.0)) + sorte), 1.0);
	float a = giri * TAU * sciame;
	centro = r * (qui * cos(a) + cross(asse, qui) * sin(a));
}

void in_forma(inout vec3 centro, float sorte) {
	centro.z *= alto * (1.0 + dondola * sin(TAU * 2.0 * sorte + 9.0 * dondola));
	if (palla > 0.0) {
		vec3 sparso = a_caso_sulla_sfera(sorte, centro) * raggio_della_palla * pow(fract(sorte * 33.3), 0.45);
		centro = mix(centro, sparso, palla);
	}
}

// Il ciuffo va avanti lungo la sua strada, e si gira con lei.
void lungo_le_strade(inout vec3 centro, inout vec3 punto, inout vec2 quanto, float posto) {
	int quale = min(int(posto), 3);
	float t = posto - float(quale);
	float dopo = t + percorso;
	dopo = a_ciclo > 0.5 ? fract(dopo) : dopo;
	float bordo = 1.0 - smoothstep(0.88, 1.0, dopo);
	quanto.x *= mix(1.0, a_ciclo > 0.5 ? bordo * smoothstep(0.0, 0.12, dopo) : bordo, scorre);
	vec3 di_lato = centro - sulle_curve(quale, t);
	vec3 prima = sulle_curve(quale, t + 0.02) - sulle_curve(quale, t - 0.02);
	vec3 poi = sulle_curve(quale, dopo + 0.02) - sulle_curve(quale, dopo - 0.02);
	float angolo = atan(poi.y, poi.x) - atan(prima.y, prima.x);
	ruota(punto, angolo);
	centro = sulle_curve(quale, dopo) + di_lato;
}

void muovi(inout vec3 centro, inout vec3 punto, inout vec3 colore, inout vec2 quanto, float sorte, float posto) {
	quanto.x = visto_il_gas;
	if (scie > 0.0) {
		int quale = int(posto);
		float testa = (adesso - inizi[min(quale, 9)]) / corsa;
		float t = posto - float(quale);
		float visto = smoothstep(t - 0.04, t + 0.04, testa) * (1.0 - smoothstep(t + 0.35, t + 1.6, testa));
		quanto.x *= mix(1.0, visto, scie);
	}
	if (sulle_strade > 0.0) {
		lungo_le_strade(centro, punto, quanto, posto);
	}
	if (sciame != 0.0) {
		nello_sciame(centro, sorte);
	}
	if (alto != 1.0 || dondola != 0.0 || palla > 0.0) {
		in_forma(centro, sorte);
	}
	if (giri_dentro > 0.0) {
		centro -= mezzo;
		centro.y /= stretta;
		float giri = giri_interi(giri_dentro, raggio_dentro, length(centro.xy), sorte);
		ruota(centro, giri * TAU * gira);
		ruota(punto, giri * TAU * gira);
		centro.y *= stretta;
		centro += mezzo;
	}
	if (cade > 0.0) {
		float r = max(length(centro.xy), 0.001);
		float t = clamp(cade * 1.7 - 0.7 * sorte, 0.0, 1.0);
		float dopo = mix(r, raggio_dentro * 0.9, t * t);
		float angolo = 2.6 * (pow(r / dopo, 1.5) - 1.0);
		centro.xy *= dopo / r;
		ruota(centro, angolo);
		ruota(punto, angolo);
		quanto.x *= 1.0 - smoothstep(0.86, 1.0, t);
	}
	if (vento != 0.0) {
		float r = max(length(centro - da_dove), 0.001);
		float largo = tra_i_raggi.y - tra_i_raggi.x;
		float t = clamp((r - tra_i_raggi.x) / largo, 0.0, 0.9999);
		float dopo = fract(t + vento * (2.0 + floor(sorte * 3.0)));
		centro = da_dove + (centro - da_dove) * (tra_i_raggi.x + largo * dopo) / r;
		quanto.x *= mix(1.0, smoothstep(0.0, 0.12, dopo) * (1.0 - smoothstep(0.8, 1.0, dopo)), scorre);
	}
	if (sulla_strada > 0.0) {
		float t = clamp((centro.x - strada[0].x) / (strada[3].x - strada[0].x), 0.0, 0.9999);
		vec3 di_lato = centro - sulla_curva(t);
		float dopo = t + percorso;
		dopo = a_ciclo > 0.5 ? fract(dopo) : dopo;
		float bordo = 1.0 - smoothstep(0.9, 1.0, dopo);
		quanto.x *= mix(1.0, a_ciclo > 0.5 ? bordo * smoothstep(0.0, 0.1, dopo) : bordo, scorre);
		centro = sulla_curva(dopo) + di_lato;
	}
	if (onda > 0.0) {
		float r = length(centro.xy);
		float cresta = cos(2.0 * atan(centro.y, centro.x) + onda_fitta * r - onda_passo);
		centro.z += onda * 0.16 * cresta * smoothstep(0.1, 0.5, r);
		float alta = smoothstep(-0.2, 1.0, cresta);
		quanto.x *= clamp(onda, 0.0, 1.0) * (0.12 + 1.3 * alta) * (1.0 - smoothstep(0.95, 1.3, r));
		colore = mix(colore, vec3(0.9, 0.93, 1.0), 0.6 * alta * alta);
	}
	float r = length(centro - da_dove);
	if (forza_del_fronte > 0.0) {
		float dal_fronte = (r - fronte) / 0.13;
		float vicino = exp(-dal_fronte * dal_fronte) * forza_del_fronte;
		colore = mix(colore, colore_caldo, clamp(vicino, 0.0, 1.0));
		quanto.x *= 1.0 + 1.4 * vicino;
	}
	quanto.x *= visto_fino < 50.0 ? 1.0 - smoothstep(visto_fino - 0.3, visto_fino, r) : 1.0;
	if (scintille > 0.0) {
		float acceso = scintille * pow(max(sin(TAU * (quando_scintilla * (2.0 + floor(sorte * 3.0)) + fract(sorte * 77.0))), 0.0), 12.0);
		colore = mix(colore, colore_caldo, clamp(acceso, 0.0, 1.0));
		quanto.x *= 1.0 + 1.6 * acceso;
	}
	if (grande != 1.0) {
		float mio = grande < 1.0 ? pow(max(grande, 0.0001), 1.0 + a_scaglioni * (sorte - 0.3)) : 1.0 + (grande - 1.0) * (1.0 + a_scaglioni * (sorte - 0.3));
		centro = da_dove + (centro - da_dove) * mio;
		float gonfio = grande < 1.0 ? mix(0.35, 1.0, mio) : mio;
		punto *= gonfio;
		quanto.y = gonfio;
	}
	colore = mix(colore, colore_caldo, clamp(caldo, 0.0, 1.0));
}

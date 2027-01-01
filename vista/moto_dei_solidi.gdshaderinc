// I moti dei solidi delle immagini delle voci (R-COS-2432): la luce, il colore e la forma delle facce, a riposo com'erano.
// Ogni faccia resta piatta e di un colore solo: cio che decide il suo colore vale per la faccia intera ("flat"). I numeri li
// scrive moti_delle_voci.gd, a ogni fotogramma.

// Quanto brilla in piu tutto il corpo.
uniform float luce_in_piu = 0.0;
// Il colore di prima, e quanto della superficie ha gia preso il suo (1 tutta). Con "verso" il cambio passa da una parte
// all'altra come un fronte; senza, prende le facce una per una, a caso.
uniform vec3 prima = vec3(1.0);
uniform float brilla_prima = 0.0;
uniform float passaggio = 1.0;
uniform vec3 verso = vec3(0.0);
// Le facce che stanno cambiando: di che colore e quanto si accendono.
uniform vec3 sul_fronte = vec3(1.0);
uniform float acceso_il_fronte = 0.0;
// Il gas che sale e scende sotto la pelle: di quanto, e quando.
uniform float ribolle = 0.0;
uniform float quando = 0.0;
// Le linee del campo: di quanto si torcono, e gli impulsi di luce che le percorrono (1 linee chiuse, 2 archi).
uniform float torce = 0.0;
uniform int che_linea = 0;
uniform float impulsi = 0.0;

// Il giorno e la notte: da dove viene la luce (x a destra, y in su, z verso chi guarda), quanto e scura la notte e di che
// colore, e quanto il giorno si scalda e di che colore.
uniform vec3 sole = vec3(0.0, 0.0, 1.0);
uniform float notte = 0.0;
uniform vec3 colore_della_notte = vec3(0.01, 0.015, 0.05);
uniform float giorno = 0.0;
uniform vec3 colore_del_giorno = vec3(1.0);
// I colpi: ognuno una direzione sulla pelle, e quanto e ancora caldo; "largo" il raggio della macchia, da 0 a 1.
uniform vec4 colpi[6];
uniform float largo = 0.0;
uniform vec3 colore_dei_colpi = vec3(1.0, 0.5, 0.15);
// Le facce di un certo colore che si accendono da sole: le crepe, i sali, la lava.
uniform vec3 tinta_accesa = vec3(1.0);
uniform float accesa = 0.0;
// I sassi di una fascia, tanti in un pezzo solo: ognuno porta scritto in UV e UV2 dov'e il suo centro e il suo numero a caso.
// Girano come i pianeti (Keplero) a giri interi, o si allontanano da un punto; "sassi" 0 li lascia fermi.
uniform float sassi = 0.0;
uniform float gira = 0.0;
uniform float giri_dentro = 0.0;
uniform float raggio_dentro = 1.0;
uniform vec3 da_dove = vec3(0.0);
uniform float grande = 1.0;
// Le palline di un nucleo che tremano, e quando.
uniform float trema = 0.0;

#include "giri_dei_pianeti.gdshaderinc"

varying flat float faccia_al_sole;
varying flat vec3 faccia_verso;
varying flat vec3 faccia_dove;
varying flat float faccia_bolle;

float dado(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float bolle(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(dado(i), dado(i + vec3(1.0, 0.0, 0.0)), f.x), mix(dado(i + vec3(0.0, 1.0, 0.0)), dado(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(dado(i + vec3(0.0, 0.0, 1.0)), dado(i + vec3(1.0, 0.0, 1.0)), f.x), mix(dado(i + vec3(0.0, 1.0, 1.0)), dado(i + vec3(1.0)), f.x), f.y), f.z);
}

void sposta_il_sasso(inout vec3 v, vec3 centro, float sorte) {
	vec3 dal_centro = v - centro;
	if (giri_dentro > 0.0) {
		float giri = giri_interi(giri_dentro, raggio_dentro, length(centro.xy), sorte);
		float a = giri * TAU * gira;
		mat2 giro = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
		centro.xy = giro * centro.xy;
		dal_centro.xy = giro * dal_centro.xy;
	}
	centro = da_dove + (centro - da_dove) * (grande < 1.0 ? grande : 1.0 + (grande - 1.0) * (0.5 + sorte));
	v = centro + dal_centro * min(grande * 1.6, 1.0);
}

// Sposta un punto, e restituisce quanto bolle il gas li sotto.
float deforma(inout vec3 v, vec3 da_che_parte) {
	float quanto_bolle = 0.5;
	if (ribolle > 0.0) {
		quanto_bolle = bolle(da_che_parte * 3.4 + vec3(40.0, 40.0 - quando * 1.3, 40.0 + quando * 0.6));
		v *= 1.0 + ribolle * 0.16 * (quanto_bolle - 0.5);
	}
	if (torce != 0.0) {
		float a = torce * v.y;
		v.xz = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v.xz;
	}
	return quanto_bolle;
}

void accendi(inout vec3 colore, inout float brilla, vec3 colore_scritto) {
	if (passaggio < 1.0) {
		float posto = length(verso) > 0.0 ? dot(faccia_verso, normalize(verso)) * 0.5 + 0.5 + 0.06 * (dado(faccia_verso * 91.0) - 0.5)
			: dado(faccia_verso * 91.0 + 7.0);
		float gia = smoothstep(posto * 0.99, posto * 0.99 + 0.16, passaggio * 1.16);
		float cambia = 4.0 * gia * (1.0 - gia) * acceso_il_fronte;
		colore = mix(mix(in_luce(prima), colore, gia), in_luce(sul_fronte), clamp(cambia, 0.0, 1.0));
		brilla = mix(brilla_prima, brilla, gia) + cambia;
	}
	if (ribolle > 0.0) {
		float b = clamp((faccia_bolle - 0.5) * 2.4, -1.0, 1.0) * ribolle;
		colore = b > 0.0 ? mix(colore, vec3(1.0, 0.55, 0.16), 0.6 * b) : colore * (1.0 + 0.55 * b);
		brilla += 0.35 * max(b, 0.0);
	}
	if (impulsi > 0.0) {
		float t = che_linea == 1 ? atan(length(faccia_dove.xz), faccia_dove.y / 1.15) / PI : atan(faccia_dove.y + 0.06, faccia_dove.x) / PI;
		float p = fract(t * 2.0 - quando);
		float lampo = pow(1.0 - abs(p - 0.5) * 2.0, 3.0) * impulsi;
		colore = mix(colore, vec3(1.0, 0.95, 0.88), clamp(lampo, 0.0, 1.0));
		brilla += lampo;
	}
	if (accesa > 0.0) {
		float vicino = accesa * (1.0 - smoothstep(0.02, 0.16, distance(colore_scritto, tinta_accesa)));
		brilla += vicino;
	}
	if (largo > 0.0) {
		float caldo = 0.0;
		for (int i = 0; i < 6; i++) {
			float lontano = acos(clamp(dot(faccia_verso, normalize(colpi[i].xyz + vec3(0.00001))), -1.0, 1.0)) / (largo * PI);
			caldo = max(caldo, colpi[i].w * (1.0 - smoothstep(0.35, 1.0, lontano + 0.3 * (dado(faccia_verso * 37.0) - 0.5))));
		}
		colore = mix(colore, in_luce(colore_dei_colpi), clamp(caldo * 1.4, 0.0, 1.0));
		brilla += caldo;
	}
	if (notte > 0.0 || giorno > 0.0) {
		float alba = smoothstep(-0.12, 0.3, faccia_al_sole);
		colore = mix(colore, in_luce(colore_del_giorno), giorno * smoothstep(0.1, 1.0, faccia_al_sole));
		brilla += 0.5 * giorno * smoothstep(0.1, 1.0, faccia_al_sole);
		float buio = notte * (1.0 - alba);
		colore = mix(colore, colore * 0.05 + in_luce(colore_della_notte), buio);
	}
	brilla += luce_in_piu;
	if (luce_in_piu > 0.6) {
		colore = mix(colore, vec3(1.0), clamp((luce_in_piu - 0.6) * 0.6, 0.0, 0.85));
	}
}

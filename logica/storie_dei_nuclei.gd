class_name StorieDeiNuclei
extends RefCounted
## Che cosa fa un nucleo toccato (R-COS-2442): uno che decade decade, uno stabile rinasce come nasce nelle stelle, nei raggi
## cosmici o nel Big Bang, o mostra cio che dice il testo della sua scheda. Viene dai dati dello strato 2, "In cosa decade" e "Dove nasce" (dati_dello_strato_2.gd,
## dati_della_tavola.gd). Dove il testo dice solo da quale combustione, i pezzi che si uniscono sono una Licenza: una strada
## possibile, con i protoni e i neutroni contati giusti.
##
## Ogni storia ha il suo "moto" (vista/moti_dei_nuclei.gd). "alfa": esce un nucleo di elio. "beta": un neutrone diventa protone
## ed esce un elettrone. "positrone" e "cattura": un protone diventa neutrone, ed esce un positrone o entra un elettrone.
## "volte" quanti insieme. "in_due": si spezza a meta. "figlio": nasce dal decadimento di un altro, "volte" quanti uno alla volta,
## da protone a neutrone (nei passi di "positroni" esce un positrone, negli altri entra un elettrone) o, con "da_neutrone", il
## contrario. "colpito": arriva "chi", [protoni, neutroni], e ne escono i "pezzi":
## il primo resta, gli altri partono, o partono tutti con "tutti_via". "fusione": i "pezzi", ognuno
## [protoni, neutroni], si uniscono; "esce" cio che avanza. "spallazione": un raggio
## cosmico spezza un carbonio-12. "lenta" e "rapida": le due catture di neutroni. "atomo": il protone prende un elettrone.
## "brucia": piano due protoni si scansano, con il caldo si uniscono e ne esce luce. "a_tappe": due protoni, poi il terzo.
## "pieno": prende ancora due neutroni, e quelli dopo rimbalzano. "spinge": i protoni si spingono finche un nucleo di elio
## scappa. "in_fondo": i pezzi si uniscono con un lampo, poi un altro ferro lo tocca e non succede niente.

const DEGLI_ISOTOPI := {
	"Uranio-238": {"moto": "alfa"}, "Torio-232": {"moto": "alfa"}, "Samario-147": {"moto": "alfa"}, "Neodimio-144": {"moto": "alfa"},
	"Tungsteno-180": {"moto": "alfa"}, "Bismuto-209": {"moto": "alfa"}, "Plutonio-244": {"moto": "alfa"},
	"Ferro-60": {"moto": "beta", "volte": 1}, "Tecnezio-99": {"moto": "beta", "volte": 1}, "Indio-115": {"moto": "beta", "volte": 1},
	"Potassio-40": {"moto": "beta", "volte": 1}, "Cloro-36": {"moto": "beta", "volte": 1},
	"Tellurio-130": {"moto": "beta", "volte": 2}, "Tellurio-128": {"moto": "beta", "volte": 2}, "Xeno-136": {"moto": "beta", "volte": 2},
	"Alluminio-26": {"moto": "positrone", "volte": 1}, "Sodio-22": {"moto": "positrone", "volte": 1},
	"Nichel-56": {"moto": "cattura", "volte": 1}, "Cobalto-56": {"moto": "cattura", "volte": 1}, "Titanio-44": {"moto": "cattura", "volte": 1},
	"Berillio-7": {"moto": "cattura", "volte": 1}, "Vanadio-50": {"moto": "cattura", "volte": 1}, "Xeno-124": {"moto": "cattura", "volte": 2},
	"Berillio-8": {"moto": "in_due"}, "Ferro-56": {"moto": "figlio", "volte": 2}, "Idrogeno-1": {"moto": "atomo"},
	"Deuterio": {"moto": "fusione", "pezzi": [[1, 0], [0, 1]]}, "Elio-3": {"moto": "a_tappe"},
	"Elio-4": {"moto": "fusione", "pezzi": [[1, 1], [1, 1]]}, "Litio-7": {"moto": "fusione", "pezzi": [[2, 2], [1, 2]]},
	"Carbonio-12": {"moto": "fusione", "pezzi": [[2, 2], [2, 2], [2, 2]]},
	"Carbonio-13": {"moto": "colpito", "chi": [2, 2], "pezzi": [[8, 8], [0, 1]]}, "Azoto-14": {"moto": "fusione", "pezzi": [[6, 7], [1, 0]]},
	"Neon-20": {"moto": "fusione", "pezzi": [[6, 6], [6, 6]], "esce": [2, 2]},
	"Neon-22": {"moto": "colpito", "chi": [2, 2], "pezzi": [[12, 13], [0, 1]]},
	"Magnesio-24": {"moto": "fusione", "pezzi": [[10, 10], [2, 2]]},
	"Silicio-28": {"moto": "fusione", "pezzi": [[8, 8], [8, 8]], "esce": [2, 2]},
	"Zolfo-32": {"moto": "fusione", "pezzi": [[14, 14], [2, 2]]},
	"Litio-6": {"moto": "spallazione"}, "Berillio-9": {"moto": "spallazione"}, "Boro-10": {"moto": "colpito", "chi": [0, 1], "pezzi": [[3, 4], [2, 2]], "tutti_via": true},
	"Boro-11": {"moto": "spallazione"},
}
## Gli elementi, disegnati come il loro isotopo di FormeDelleVoci.MASSA_DEL_NUCLEO. Un elemento e il suo isotopo hanno la
## stessa figura ma due schede: chi manca qui fa come l'isotopo, o nasce da una delle due catture.
const DEGLI_ELEMENTI := {
	"idrogeno": {"moto": "brucia"}, "piombo": {"moto": "pieno"}, "uranio": {"moto": "spinge"},
	"ferro": {"moto": "in_fondo", "pezzi": [[13, 15], [13, 15]]},
	"litio": {"moto": "colpito", "chi": [1, 0], "pezzi": [[2, 2], [2, 2]], "tutti_via": true},
	"ossigeno": {"moto": "fusione", "pezzi": [[6, 6], [2, 2]]}, "fluoro": {"moto": "fusione", "pezzi": [[7, 8], [2, 2]]},
	"sodio": {"moto": "fusione", "pezzi": [[6, 6], [6, 6]], "esce": [1, 0]}, "alluminio": {"moto": "fusione", "pezzi": [[12, 14], [1, 0]]},
	"fosforo": {"moto": "figlio", "volte": 1, "da_neutrone": true}, "cloro": {"moto": "fusione", "pezzi": [[16, 18], [1, 0]]},
	"argon": {"moto": "figlio", "volte": 1}, "potassio": {"moto": "fusione", "pezzi": [[18, 20], [1, 0]]},
	"calcio": {"moto": "fusione", "pezzi": [[18, 18], [2, 2]]}, "scandio": {"moto": "fusione", "pezzi": [[20, 24], [1, 0]]},
	"titanio": {"moto": "figlio", "volte": 2}, "vanadio": {"moto": "figlio", "volte": 2, "positroni": [0]},
	"cromo": {"moto": "figlio", "volte": 2}, "manganese": {"moto": "fusione", "pezzi": [[24, 30], [1, 0]]},
	"cobalto": {"moto": "fusione", "pezzi": [[26, 32], [1, 0]]}, "nichel": {"moto": "fusione", "pezzi": [[26, 28], [2, 2]]},
	"stronzio": {"moto": "pieno"}, "ittrio": {"moto": "pieno"}, "bario": {"moto": "pieno"}, "cerio": {"moto": "pieno"},
	"niobio": {"moto": "figlio", "volte": 1, "da_neutrone": true}, "tellurio": {"moto": "rapida"}, "renio": {"moto": "beta", "volte": 1},
}
## Chi si mostra con la cattura lenta di neutroni: ne viene almeno per meta o, come il bismuto, e la sua scheda a raccontarla.
## Gli altri elementi pesanti senza una storia loro si mostrano con la cattura rapida.
const DALLA_CATTURA_LENTA := ["rame", "zinco", "gallio", "germanio", "arsenico", "rubidio", "zirconio", "molibdeno",
	"tecnezio", "rutenio", "cadmio", "stagno", "lantanio", "praseodimio", "neodimio", "itterbio", "afnio", "tantalio",
	"tungsteno", "mercurio", "tallio", "bismuto"]

## Per numero di protoni e di neutroni, la storia degli isotopi: si costruisce una volta sola.
static var _degli_isotopi := {}


## La storia di un nucleo, dalla sua forma (FormeDelleVoci): quella dell'elemento se ne ha una sua, altrimenti dell'isotopo.
## Vuota se non ne ha una.
static func di(forma: Dictionary) -> Dictionary:
	if _degli_isotopi.is_empty():
		for isotopo: String in DEGLI_ISOTOPI:
			var pm := Nomi.protoni_e_massa(isotopo)
			_degli_isotopi[Vector2i(pm[0], pm[1] - pm[0])] = DEGLI_ISOTOPI[isotopo]
	var elemento: String = forma.get("elemento", "")
	if DEGLI_ELEMENTI.has(elemento):
		return DEGLI_ELEMENTI[elemento]
	if elemento in DALLA_CATTURA_LENTA:
		return {"moto": "lenta"}
	return _degli_isotopi.get(Vector2i(forma["protoni"], forma["neutroni"]), {"moto": "rapida"} if elemento != "" else {})

class_name CatturaLenta
extends RefCounted
## La cattura lenta di neutroni della stella di massa intermedia (R-COS-214, R-COS-216, R-COS-525,
## R-COS-528, R-COS-530): il generatore del suo finale, che si apre all'avviso di fine vita, si paga con il
## carbonio prodotto dopo l'avviso e da stronzio, ittrio, zirconio, bario e piombo. Qui ci sono i numeri e i
## conti piccoli, senza stato: il livello e la spesa stanno in Partita, come per gli altri generatori.
##
## I numeri vengono dal simulatore (tools/cosmo_multirun.py, PARAMETRI['cattura_lenta'] e
## PARAMETRI['capitolo_2']) e da docs/cosmo/03-bilanciamento.md, sezione Cattura lenta, letti il 2026-11-23.
## Se il simulatore cambia, cambiano anche qui: le prove del capitolo 2 confrontano la run con la sua.
##
## Come funziona, in parole: ogni livello da neutroni al secondo, come gli altri generatori danno il loro
## prodotto (livello per base, il doppio ogni 25 livelli). La "sacca" e quanti neutroni arrivano a ogni seme
## di ferro, misurata in sacche standard: neutroni al secondo diviso semi al secondo per i neutroni di una
## sacca standard. La sacca decide come la cattura lenta si divide tra i cinque elementi: con una sacca
## piccola soprattutto stronzio, ittrio e zirconio, poi il bario, con la sacca standard quasi tutto piombo
## (la tabella di Bisterzo e altri 2010, una stella di 2 masse solari a [Fe/H] = -2,6).

## Il posto della cattura lenta tra i generatori della partita: dopo i sette della catena (R.GENERATORI).
## I livelli, la spesa e il prodotto della run stanno nelle stesse liste degli altri, all'indice 7.
const INDICE := 7
## I dati del generatore, con le stesse chiavi di quelli della catena: si paga con il carbonio (quello
## prodotto dopo l'avviso: lo dice Partita.disponibile) e non ha un prodotto solo, ma i cinque elementi.
## Il costo del primo livello e 15 e cresce di 1,15 a livello (R-COS-530): i 750 di carbonio fino alla
## chiusura comprano 15 livelli, quanti i pulsi con il dragaggio della stella.
const GENERATORE := {"nome": "Cattura lenta di neutroni", "paga": "carbonio", "produce": "",
	"costo_base": 15.0, "crescita": 1.15, "produzione_base": 0.0, "in_piu": {}}

## I neutroni al secondo di ogni livello (R-COS-530). Fino alla 2.4.0 erano 4000/150, circa 26,7, perche il primo
## livello desse la sacca piu piccola dei modelli, 1/150. Dalla 2.4.1 sono 13, il numero tarato dal simulatore nel passo
## 7c (A-COS-183, PARAMETRI['ritaratura']['numeri']['neutroni_per_livello']): con meno neutroni la sacca cresce piu
## piano, e in ogni run d'intermedia il piombo diventa il primo elemento nella seconda meta della fase dopo l'avviso,
## cosi si vede il passaggio da stronzio e bario al piombo. Il primo livello ora da una sacca sotto 1/150: vale la
## prima riga della tabella, con la produzione che scende in proporzione (arricchimento()).
const NEUTRONI_PER_LIVELLO := 13.0
## I semi di ferro al secondo: un numero di gioco, conta solo il rapporto con i neutroni (R-COS-528).
const SEMI_AL_SECONDO := 1.0
## I neutroni per seme della sacca standard, dai modelli a metallicita 0,0001 (da 2.900 a 5.400).
const NEUTRONI_PER_SEME_STANDARD := 4000.0
## Come per gli altri generatori: il doppio ogni 25 livelli.
const LIVELLI_PER_RADDOPPIO := 25
const FATTORE_DI_RADDOPPIO := 2.0

## Gli elementi della cattura lenta, nell'ordine delle colonne della tabella.
const ELEMENTI := ["stronzio", "ittrio", "zirconio", "bario", "piombo"]
## Il rapporto in massa tra ogni elemento e il ferro nel Sole, dai meteoriti (Asplund e altri 2009).
const RAPPORTO_COL_FERRO := {"stronzio": 0.0000422, "ittrio": 0.0000084, "zirconio": 0.0000196,
	"bario": 0.0000132, "piombo": 0.0000144}
## L'arricchimento [El/Fe] di ogni elemento per sacca: la prima colonna e la sacca (1 = standard), poi gli
## elementi nell'ordine di ELEMENTI. Bisterzo e altri 2010, tabella 8.
const TABELLA := [
	[1.0 / 150.0, 1.47, 1.43, 1.27, 0.65, 0.18], [1.0 / 75.0, 2.06, 2.11, 2.01, 1.75, 1.29],
	[1.0 / 45.0, 2.21, 2.32, 2.31, 2.45, 2.20], [1.0 / 30.0, 2.28, 2.42, 2.45, 2.72, 2.79],
	[1.0 / 24.0, 2.27, 2.43, 2.49, 2.80, 3.06], [1.0 / 18.0, 2.21, 2.40, 2.50, 2.88, 3.32],
	[1.0 / 12.0, 2.07, 2.27, 2.41, 2.94, 3.58], [1.0 / 9.0, 1.94, 2.14, 2.30, 2.91, 3.73],
	[1.0 / 6.0, 1.70, 1.90, 2.09, 2.77, 3.88], [1.0 / 4.5, 1.52, 1.69, 1.87, 2.65, 3.96],
	[1.0 / 3.0, 1.36, 1.46, 1.56, 2.37, 4.03], [1.0 / 2.0, 1.33, 1.38, 1.41, 2.01, 4.07],
	[1.0 / 1.5, 1.35, 1.40, 1.41, 1.91, 4.10], [1.0, 1.46, 1.51, 1.53, 1.98, 4.14],
	[1.3, 1.59, 1.66, 1.69, 2.14, 4.18], [2.0, 1.79, 1.89, 1.96, 2.43, 4.29],
]

# --- il finale dell'intermedia (R-COS-527, R-COS-534, R-COS-652) ---
## La chiusura: il carbonio della run e 1,075 volte quello dell'avviso. Li gli automatismi fermano o
## resettano la stella; chi gioca resetta quando vuole.
const CHIUSURA := 1.075
## La nana bianca di ossigeno, neon e magnesio: il carbonio della run e almeno 1,9 volte quello dell'avviso.
const SOGLIA_DELLA_NANA_RARA := 1.9
## La fase lunga dopo l'avviso (A-COS-090, passo 7c): dopo l'avviso la stella di massa intermedia va piu piano. Ogni
## produzione al secondo (i generatori, la cattura lenta, e cio che vale "secondi di produzione": i Grumi, la Riserva
## di gas, la Pulsazione) e moltiplicata per questo numero. Le quantita della fase restano quelle di prima, cambia solo
## quanto dura: 1 / 0,19, circa 5,3 volte, circa 5 minuti nella prima run d'intermedia. Il numero e del simulatore,
## PARAMETRI['ritaratura']['numeri']['velocita_della_fase_lunga']; il conto e Partita.velocita_della_stella().
const VELOCITA_DELLA_FASE_LUNGA := 0.19
## Il tecnezio al reset, per unita di zirconio della cattura lenta: il rapporto in massa tra tecnezio-99 e
## zirconio nelle rese della stella AGB di 2 masse solari a metallicita 0,0001 (F-COS-554): 6,94 x 10^-12 diviso
## 2,81 x 10^-9, che i documenti scrivono arrotondato a 0,00247. Come il simulatore, qui si usa il rapporto esatto.
const TECNEZIO_PER_ZIRCONIO := 6.94e-12 / 2.81e-9

## Gli elementi delle porte dei picchi (A-COS-096): quando la porta di un picco e aperta (RigheDellaTavola.PORTE),
## la cattura lenta da anche gli elementi che apre, con la stessa formula degli altri. Per ognuno il rapporto in
## massa con il ferro nel Sole (Asplund e altri 2009, tabella 1, con i pesi atomici della CIAAW) e l'arricchimento
## [El/Fe] per sacca, una colonna per riga di TABELLA, dalla stessa tabella 8 di Bisterzo e altri 2010. Numeri del
## simulatore, PARAMETRI['cattura_lenta']['dopo_le_porte'], letti il 2026-11-23.
const DOPO_LE_PORTE := {
	"niobio": {"rapporto_col_ferro": 1.52e-6, "tabella": [1.25, 2.02, 2.33, 2.47, 2.51, 2.52, 2.43, 2.32, 2.09, 1.87, 1.56, 1.41, 1.41, 1.53, 1.69, 1.96]},
	"molibdeno": {"rapporto_col_ferro": 5.31e-6, "tabella": [0.96, 1.77, 2.15, 2.30, 2.36, 2.39, 2.32, 2.22, 2.02, 1.81, 1.47, 1.28, 1.28, 1.39, 1.56, 1.84]},
	"rutenio": {"rapporto_col_ferro": 3.70e-6, "tabella": [0.68, 1.48, 1.85, 2.00, 2.06, 2.10, 2.04, 1.94, 1.75, 1.55, 1.20, 1.01, 1.00, 1.12, 1.29, 1.57]},
	"palladio": {"rapporto_col_ferro": 3.02e-6, "tabella": [0.72, 1.57, 1.96, 2.08, 2.14, 2.16, 2.10, 1.99, 1.81, 1.60, 1.25, 1.05, 1.03, 1.15, 1.32, 1.61]},
	"cadmio": {"rapporto_col_ferro": 3.66e-6, "tabella": [0.76, 1.66, 2.09, 2.20, 2.25, 2.26, 2.19, 2.07, 1.87, 1.67, 1.33, 1.12, 1.10, 1.20, 1.37, 1.65]},
	"stagno": {"rapporto_col_ferro": 8.86e-6, "tabella": [0.76, 1.70, 2.20, 2.34, 2.41, 2.45, 2.40, 2.30, 2.12, 1.94, 1.58, 1.34, 1.32, 1.42, 1.59, 1.87]},
	"lantanio": {"rapporto_col_ferro": 1.31e-6, "tabella": [0.48, 1.65, 2.37, 2.69, 2.77, 2.85, 2.93, 2.91, 2.77, 2.66, 2.41, 2.03, 1.92, 1.98, 2.14, 2.42]},
	"cerio": {"rapporto_col_ferro": 3.38e-6, "tabella": [0.40, 1.65, 2.37, 2.77, 2.85, 2.94, 3.04, 3.04, 2.92, 2.81, 2.60, 2.22, 2.07, 2.11, 2.27, 2.55]},
	"praseodimio": {"rapporto_col_ferro": 5.15e-7, "tabella": [0.26, 1.45, 2.17, 2.57, 2.65, 2.73, 2.82, 2.81, 2.69, 2.58, 2.37, 1.99, 1.84, 1.88, 2.04, 2.31]},
	"neodimio": {"rapporto_col_ferro": 2.58e-6, "tabella": [0.26, 1.48, 2.19, 2.62, 2.71, 2.79, 2.89, 2.89, 2.78, 2.66, 2.46, 2.08, 1.93, 1.97, 2.12, 2.40]},
	"itterbio": {"rapporto_col_ferro": 9.14e-7, "tabella": [0.20, 1.33, 2.03, 2.52, 2.63, 2.73, 2.87, 2.90, 2.82, 2.71, 2.54, 2.15, 1.98, 2.01, 2.17, 2.45]},
	"afnio": {"rapporto_col_ferro": 5.82e-7, "tabella": [0.29, 1.49, 2.19, 2.70, 2.81, 2.90, 3.04, 3.08, 3.00, 2.90, 2.72, 2.34, 2.17, 2.19, 2.35, 2.64]},
	"tantalio": {"rapporto_col_ferro": 8.72e-8, "tabella": [0.22, 1.37, 2.07, 2.57, 2.69, 2.78, 2.92, 2.96, 2.88, 2.78, 2.61, 2.23, 2.05, 2.07, 2.23, 2.52]},
	"tungsteno": {"rapporto_col_ferro": 5.22e-7, "tabella": [0.28, 1.50, 2.20, 2.71, 2.83, 2.92, 3.06, 3.10, 3.02, 2.92, 2.76, 2.38, 2.19, 2.21, 2.37, 2.66]},
	"mercurio": {"rapporto_col_ferro": 1.89e-6, "tabella": [0.33, 1.48, 2.17, 2.73, 2.86, 2.93, 3.07, 3.10, 3.03, 2.91, 2.75, 2.39, 2.20, 2.21, 2.36, 2.64]},
	"tallio": {"rapporto_col_ferro": 7.65e-7, "tabella": [0.29, 1.42, 2.10, 2.67, 2.82, 2.91, 3.05, 3.10, 3.06, 2.95, 2.81, 2.47, 2.25, 2.23, 2.38, 2.66]},
	"bismuto": {"rapporto_col_ferro": 5.93e-7, "tabella": [0.07, 0.63, 1.63, 2.24, 2.55, 2.90, 3.24, 3.43, 3.65, 3.76, 3.87, 3.94, 3.98, 4.03, 4.09, 4.20]},
}


## La sacca a un livello, in sacche standard (R-COS-528). Zero senza livelli. Le righe della tavola
## moltiplicano i semi di ferro (la riga del ferro, R-COS-180) e i neutroni (la riga del carbonio alla prima
## tappa, R-COS-173): "semi" e "neutroni" sono i loro moltiplicatori.
static func sacca(livello: int, semi: float = 1.0, neutroni: float = 1.0) -> float:
	if livello <= 0:
		return 0.0
	var raddoppi := livello / LIVELLI_PER_RADDOPPIO
	var n := NEUTRONI_PER_LIVELLO * neutroni * livello * pow(FATTORE_DI_RADDOPPIO, raddoppi)
	return n / (SEMI_AL_SECONDO * semi * NEUTRONI_PER_SEME_STANDARD)


## L'arricchimento di ogni elemento a una sacca, e il fattore di discesa. Tra due sacche della tabella
## si interpola sul logaritmo della sacca; sotto la piu piccola vale la sua riga e la produzione scende in
## proporzione alla sacca; sopra la piu grande resta la sua riga (R-COS-528, la Licenza della regola).
## Restituisce [valori, discesa].
static func arricchimento(s: float) -> Array:
	var prima: Array = TABELLA[0]
	var ultima: Array = TABELLA[-1]
	if s <= prima[0]:
		return [prima.slice(1), s / prima[0]]
	if s >= ultima[0]:
		return [ultima.slice(1), 1.0]
	var i := 0
	while TABELLA[i + 1][0] <= s:
		i += 1
	var a: Array = TABELLA[i]
	var b: Array = TABELLA[i + 1]
	var peso := (log(s) - log(a[0])) / (log(b[0]) - log(a[0]))
	var valori := []
	for j in range(1, a.size()):
		valori.append(lerpf(a[j], b[j], peso))
	return [valori, 1.0]


## Quanto esce al secondo di ogni elemento a un livello: i semi al secondo, per il rapporto con il ferro
## nel Sole, per 10 elevato all'arricchimento meno 1, cioe cio che la sacca aggiunge a quello che c'era
## (R-COS-528). Un dizionario {elemento: quanto al secondo}, vuoto senza livelli.
## "righe" sono gli effetti delle righe della tavola sulla cattura lenta (RigheDellaTavola.effetti, chiave
## "cattura_lenta"): "semi" e "neutroni" cambiano la sacca, "quota" moltiplica l'uscita di un elemento, "aperti"
## sono gli elementi delle porte aperte, che escono con la stessa formula (A-COS-096).
static func produzione(livello: int, righe: Dictionary = {}) -> Dictionary:
	var semi: float = righe.get("semi", 1.0)
	var s := sacca(livello, semi, righe.get("neutroni", 1.0))
	if s <= 0.0:
		return {}
	var quota: Dictionary = righe.get("quota", {})
	var a := arricchimento(s)
	var valori: Array = a[0]
	var discesa: float = a[1]
	var uscita := {}
	for j in ELEMENTI.size():
		var e: String = ELEMENTI[j]
		uscita[e] = SEMI_AL_SECONDO * semi * RAPPORTO_COL_FERRO[e] * (pow(10.0, valori[j]) - 1.0) * discesa 			* quota.get(e, 1.0)
	for e in righe.get("aperti", []):
		var d: Dictionary = DOPO_LE_PORTE[e]
		uscita[e] = SEMI_AL_SECONDO * semi * d["rapporto_col_ferro"] * (pow(10.0, el_fe_dopo_le_porte(e, s)) - 1.0) 			* discesa * quota.get(e, 1.0)
	# Dal capitolo 3 le righe di Trasformazione danno altri elementi da cio che la cattura lenta fa (R-COS-668: il
	# rutenio un po' di rodio, e cosi via), in fila per numero di protoni (R-COS-719), come nel simulatore. Il conto e
	# lineare: sulle quantita al secondo da lo stesso che sulle quantita della run.
	var dalle_righe := RigheDellaTavola.trasformazioni_in_fila(uscita, righe.get("trasformazioni", []), quota)
	for e in dalle_righe:
		if dalle_righe[e] > 0.0:
			uscita[e] = uscita.get(e, 0.0) + dalle_righe[e]
	return uscita


## L'arricchimento [El/Fe] di un elemento delle porte a una sacca, interpolato come arricchimento(): sul
## logaritmo della sacca tra due colonne; sotto la piu piccola e sopra la piu grande la colonna di bordo (la
## discesa sotto la piu piccola e gia nel fattore di arricchimento()).
static func el_fe_dopo_le_porte(elemento: String, s: float) -> float:
	var valori: Array = DOPO_LE_PORTE[elemento]["tabella"]
	if s <= TABELLA[0][0]:
		return valori[0]
	if s >= TABELLA[-1][0]:
		return valori[-1]
	var i := 0
	while TABELLA[i + 1][0] <= s:
		i += 1
	var peso := (log(s) - log(TABELLA[i][0])) / (log(TABELLA[i + 1][0]) - log(TABELLA[i][0]))
	return lerpf(valori[i], valori[i + 1], peso)


## Tutti gli elementi che la cattura lenta puo dare: i cinque di sempre e quelli delle porte, in ordine.
static func tutti_gli_elementi() -> Array:
	var tutti: Array = ELEMENTI + DOPO_LE_PORTE.keys()
	# Dal capitolo 3 anche quelli che danno le righe di Trasformazione sulla cattura lenta (R-COS-668, R-COS-719).
	for riga in RigheDellaTavola.RIGHE:
		if riga["modo"] == "trasformazione" and riga["dove"] == "cattura_lenta":
			for e in riga["tocca"]:
				if not e in tutti:
					tutti.append(e)
	return tutti

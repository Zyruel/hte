class_name EffettiDegliElementi
extends RefCounted
## Che cosa da un elemento alla stella dopo (R-COS-1678, docs/cosmo/01-design-albero-stella-dopo.md): un nodo Elemento
## comprato cambia le run dopo secondo il ruolo vero dell'elemento nel gas da cui nasce la stella. Ogni elemento ha il
## suo effetto, nella tabella degli effetti (da R-COS-1714 a R-COS-1762). Gli elementi del tronco e quelli aperti
## dall'inizio non hanno un effetto in numeri (R-COS-1711).
##
## I numeri vengono dal simulatore (tools/cosmo/simulatore/parametri_dell_albero.py, 'effetti_degli_elementi'), e le
## prove li confrontano con il caso progressione_dell_albero/effetti (prove/prove_della_progressione_dell_albero.gd).
## Ogni elemento vale come un livello di un nodo di capitolo (R-COS-1763): moltiplica per 1,25 la sua grandezza, o per
## 0,8 una soglia o un'attesa.
##
## E logica, senza schermo: le funzioni leggono l'albero, e chi fa i conti (la partita, il tocco, gli eventi) le chiama.
## L'effetto vale dalla run dopo l'acquisto: i nodi si comprano al reset, prima che la run nuova parta.

## Il fosforo (R-COS-1715): la metallicita al minuto di Venti stellari, per questo fattore.
const VENTI_DEL_FOSFORO := 1.25
## Il cloro (R-COS-1716): i venti contano da un tempo prima dell'accensione, i secondi dell'accensione per questo fattore.
const INIZIO_DEI_VENTI_DEL_CLORO := 0.8
## Lo zolfo (R-COS-1717): l'idrogeno che serve all'innesco, per questo fattore.
const INNESCO_DELLO_ZOLFO := 0.8
## La polvere (da R-COS-1719 a R-COS-1729, R-COS-1757, R-COS-1765): la quota di metallicita della stella di massa
## intermedia per 1 piu 0,25 per il peso di ogni elemento della polvere aperto. Il peso e la parte dell'elemento che sta
## nella polvere nella nube piu impoverita. Gli elementi della cattura rapida con la temperatura di condensazione sopra
## 1.296 K (da rodio a uranio nella lista) non hanno una misura nel gas: il loro peso e 0,95, il piu basso tra gli elementi
## misurati con quella temperatura (il magnesio), una Licenza di gioco.
const POLVERE_PER_PESO := 0.25
const PESI_DELLA_POLVERE := {"titanio": 0.999, "cromo": 0.995, "manganese": 0.98, "rame": 0.95, "germanio": 0.88,
	"zinco": 0.72, "calcio": 0.9998, "cobalto": 0.998, "vanadio": 0.99, "alluminio": 0.997, "gallio": 1.0, "scandio": 0.995,
	"rodio": 0.95, "samario": 0.95, "europio": 0.95, "gadolinio": 0.95, "terbio": 0.95, "disprosio": 0.95, "olmio": 0.95,
	"erbio": 0.95, "tulio": 0.95, "lutezio": 0.95, "renio": 0.95, "osmio": 0.95, "iridio": 0.95, "platino": 0.95,
	"torio": 0.95, "uranio": 0.95}
## Il potassio (R-COS-1788): le copie di Nana bruna in piu dalla Nube troppo piccola.
const COPIE_DI_NANA_BRUNA_DEL_POTASSIO := 1
## Le attese degli eventi (R-COS-1787, R-COS-1759, R-COS-1762): l'elemento, l'evento e il fattore dell'attesa.
const ATTESE := {"sodio": ["Brillamento di nana rossa", 0.8], "berillio": ["Raggio cosmico", 0.8],
	"argon": ["Grumo di gas in caduta", 0.8]}
## Il fluoro (R-COS-1761): i secondi di gas di ogni tocco della Riserva di gas, per questo fattore.
const RISERVA_DEL_FLUORO := 1.25
## Il nichel (R-COS-1718): la finestra del tocco a tempo della Pulsazione, per questo fattore. Solo nel prototipo: il
## simulatore da gia il tocco perfetto a chi tocca.
const FINESTRA_DELLA_PULSAZIONE_DEL_NICHEL := 1.25
## Il boro (R-COS-1760): il calore che la Compressione del nucleo perde al secondo, per questo fattore. Solo nel prototipo.
const PERDITA_DI_CALORE_DEL_BORO := 0.8
## I semi (R-COS-1713, da R-COS-1732 a R-COS-1755, R-COS-1758): la run aggiunge al reset questa parte di quanto la partita
## ha gia prodotto dell'elemento. Arsenico e rubidio sulla riga del neon della stella massiccia, gli altri sulla cattura
## lenta della stella di massa intermedia; il tecnezio e seme del rutenio, in cui decade.
const PARTE_DEL_SEME := 0.01
const SEMI_DELLA_RIGA_DEL_NEON := ["arsenico", "rubidio"]
const SEMI_DELLA_CATTURA_LENTA := ["stronzio", "ittrio", "zirconio", "niobio", "molibdeno", "rutenio", "palladio",
	"cadmio", "stagno", "bario", "lantanio", "cerio", "praseodimio", "neodimio", "itterbio", "afnio", "tantalio",
	"tungsteno", "mercurio", "tallio", "piombo", "bismuto"]
## Gli elementi che decadono danno il seme a quello in cui decadono: il tecnezio sul rutenio, i radioattivi delle catene
## dell'uranio e del torio sul piombo, dove la materia si ferma.
const SEMI_CHE_DECADONO := {"tecnezio": "rutenio", "radio": "piombo", "radon": "piombo", "polonio": "piombo",
	"protoattinio": "piombo", "attinio": "piombo", "francio": "piombo", "astato": "piombo"}
## I semi della cattura rapida (prompt 113): la run che ha fatto una kilonova o una Supernova magnetorotazionale parte
## con la stessa parte di quanto la partita ha gia prodotto dell'elemento. Sono gli elementi della cattura rapida senza un
## ruolo nel gas e senza la polvere refrattaria, tranne quelli che sono un orologio del Grande Freddo (indio, tellurio,
## xeno) e il promezio, che decade nel samario, anche lui un orologio: con il loro seme il finale arrivava al giorno 50
## invece che al 115.
const SEMI_DELLA_CATTURA_RAPIDA := ["selenio", "bromo", "cripto", "argento", "antimonio", "iodio", "cesio", "oro", "plutonio"]


## Vero se il nodo dell'elemento e comprato. Solo i nodi Elemento contano: un elemento senza nodo non ha un effetto.
static func comprato(a: Albero, elemento: String) -> bool:
	if not a.effetti_accesi:
		return false
	var id := AlberoDegliElementi.nodo_dell_elemento(elemento)
	return Albero.nodo_dell_albero(id).get("tipo", "") == "Elemento" and AlberoDegliElementi.aperto(a, id)


## Il fosforo: per quanto si moltiplica la metallicita al minuto dei venti.
static func fattore_dei_venti(a: Albero) -> float:
	return VENTI_DEL_FOSFORO if comprato(a, "fosforo") else 1.0


## Il cloro: per quanto si moltiplicano i secondi dell'accensione, da cui contano i venti.
static func inizio_dei_venti(a: Albero) -> float:
	return INIZIO_DEI_VENTI_DEL_CLORO if comprato(a, "cloro") else 1.0


## Lo zolfo: per quanto si moltiplica l'idrogeno dell'innesco.
static func fattore_dell_innesco(a: Albero) -> float:
	return INNESCO_DELLO_ZOLFO if comprato(a, "zolfo") else 1.0


## La polvere: per quanto si moltiplica la quota di metallicita della stella di massa intermedia. I pesi degli elementi
## aperti si sommano, come le righe della Tavola sullo stesso elemento (R-GEN-239).
static func quota_della_polvere(a: Albero) -> float:
	var pesi := 0.0
	for e in PESI_DELLA_POLVERE:
		if comprato(a, e):
			pesi += float(PESI_DELLA_POLVERE[e])
	return 1.0 + POLVERE_PER_PESO * pesi


## Il potassio: le copie di Nana bruna in piu.
static func copie_di_nana_bruna_in_piu(a: Albero) -> int:
	return COPIE_DI_NANA_BRUNA_DEL_POTASSIO if comprato(a, "potassio") else 0


## Il sodio, il berillio e l'argon: per quanto si moltiplica l'attesa dell'evento.
static func fattore_dell_attesa(a: Albero, evento: String) -> float:
	var fattore := 1.0
	for e in ATTESE:
		if ATTESE[e][0] == evento and comprato(a, e):
			fattore *= float(ATTESE[e][1])
	return fattore


## Il fluoro: per quanto si moltiplicano i secondi di gas di ogni tocco della riserva.
static func fattore_della_riserva(a: Albero) -> float:
	return RISERVA_DEL_FLUORO if comprato(a, "fluoro") else 1.0


## Il nichel: per quanto si allarga la finestra del tocco a tempo della Pulsazione.
static func fattore_della_finestra(a: Albero) -> float:
	return FINESTRA_DELLA_PULSAZIONE_DEL_NICHEL if comprato(a, "nichel") else 1.0


## Il boro: per quanto si moltiplica il calore perso al secondo dalla Compressione del nucleo.
static func fattore_della_perdita_di_calore(a: Albero) -> float:
	return PERDITA_DI_CALORE_DEL_BORO if comprato(a, "boro") else 1.0


## I semi della run, {elemento: quantita}, da aggiungere al reset: ogni elemento seme aperto da la parte del seme di
## quanto la partita ne ha gia prodotto, prima di questa run ("totali", {elemento: NumeroGrande}). Arsenico e rubidio solo
## se la run ha la riga del neon accesa, gli altri solo se la cattura lenta della run e partita; gli elementi della cattura
## rapida solo se la run ha fatto una kilonova o una Supernova magnetorotazionale; il tecnezio sul rutenio, i radioattivi
## delle catene sul piombo.
## Il seme non e prodotto della stella: non ha il fattore di resa. Come il simulatore, il seme resta sull'elemento
## (R-COS-1766): la regola dice che la cattura lo porta avanti dal suo posto.
static func semi(a: Albero, totali: Dictionary, cattura_lenta: bool, riga_del_neon: bool, cattura_rapida: bool = false) -> Dictionary:
	var candidati := []
	var decadono := SEMI_CHE_DECADONO.duplicate()
	if riga_del_neon:
		candidati.append_array(SEMI_DELLA_RIGA_DEL_NEON)
	if cattura_lenta:
		candidati.append_array(SEMI_DELLA_CATTURA_LENTA)
		candidati.append_array(SEMI_CHE_DECADONO.keys())
	if cattura_rapida:
		candidati.append_array(SEMI_DELLA_CATTURA_RAPIDA)
	var esito := {}
	for e in candidati:
		if not comprato(a, e) or not totali.has(e):
			continue
		var quanto: NumeroGrande = (totali[e] as NumeroGrande).per(PARTE_DEL_SEME)
		if quanto.e_zero():
			continue
		var dove: String = decadono.get(e, e)
		esito[dove] = esito.get(dove, NumeroGrande.zero()).piu(quanto)
	return esito


## La frase dell'effetto di un elemento sulla stella dopo, per la scheda del nodo (R-COS-1658): la colonna "Che cosa cambia
## nella run dopo" della tabella degli effetti, in parole. Vuota per un elemento senza effetto in numeri (R-COS-1711).
## I nomi sono umani: la vista li fa passare da Nomi.nel_testo.
static func frase(elemento: String) -> String:
	if PESI_DELLA_POLVERE.has(elemento):
		return "La stella di massa intermedia dà più metallicità al reset: ×%s in più alla sua quota." % \
			_cifra(POLVERE_PER_PESO * float(PESI_DELLA_POLVERE[elemento]))
	if elemento in SEMI_DELLA_RIGA_DEL_NEON:
		return "La riga del neon della stella massiccia parte già con un po' di %s: l'%d%% di quello già prodotto." % \
			[elemento, int(PARTE_DEL_SEME * 100.0)]
	if elemento in SEMI_DELLA_CATTURA_LENTA:
		return "La cattura lenta della stella di massa intermedia parte già con un po' di %s: l'%d%% di quello già prodotto." % \
			[elemento, int(PARTE_DEL_SEME * 100.0)]
	if elemento in SEMI_DELLA_CATTURA_RAPIDA:
		return "La cattura rapida di una kilonova o di una Supernova magnetorotazionale parte già con un po' di %s: l'%d%% di quello già prodotto." % \
			[elemento, int(PARTE_DEL_SEME * 100.0)]
	if SEMI_CHE_DECADONO.has(elemento):
		return "La cattura lenta della stella di massa intermedia parte già con un po' di %s: l'%d%% del %s già prodotto." % \
			[SEMI_CHE_DECADONO[elemento], int(PARTE_DEL_SEME * 100.0), elemento]
	if ATTESE.has(elemento):
		return "%s compare più spesso: l'attesa è ×%s." % [ATTESE[elemento][0], _cifra(float(ATTESE[elemento][1]))]
	match elemento:
		"fosforo":
			return "Venti stellari danno più metallicità durante la run: ×%s." % _cifra(VENTI_DEL_FOSFORO)
		"cloro":
			return "Venti stellari cominciano a dare metallicità prima, nella run."
		"zolfo":
			return "La nube si raffredda e collassa prima: l'innesco chiede ×%s di idrogeno." % _cifra(INNESCO_DELLO_ZOLFO)
		"nichel":
			return "Pulsazione: la finestra del tocco a tempo è più larga, ×%s." % _cifra(FINESTRA_DELLA_PULSAZIONE_DEL_NICHEL)
		"boro":
			return "Compressione del nucleo: il calore si perde più piano, ×%s." % _cifra(PERDITA_DI_CALORE_DEL_BORO)
		"fluoro":
			return "Riserva di gas: ogni tocco dà più gas, ×%s." % _cifra(RISERVA_DEL_FLUORO)
		"potassio":
			return "Nube troppo piccola dà una copia in più di Nana bruna."
	return ""


## Un numero con la virgola e senza zeri in coda: 1,25, 0,8.
static func _cifra(x: float) -> String:
	var t := ("%.3f" % x).rstrip("0").rstrip(".")
	return t.replace(".", ",")

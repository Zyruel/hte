class_name Banco
extends RefCounted
## Il banco delle ricette del capitolo 3 (R-COS-261): le ricette a due resti si fanno subito, consumando le copie
## dell'album. Le ricette del capitolo sono due:
## - la supernova di tipo Ia, con due nane bianche, dalla metallicita totale 80 (R-COS-931): da ferro e, in
##   rapporto al ferro, nichel, manganese e cromo (R-COS-565), e un pacchetto fisso di metallicita (R-COS-263,
##   R-COS-566);
## - la kilonova, con due stelle di neutroni: da la materia della cattura rapida, divisa tra lo stronzio, le
##   seconde vie e i gruppi gia aperti, uno per kilonova costruita (R-COS-567, R-COS-154); oro e platino sono
##   comuni e arrivano con il loro gruppo, come osmio e iridio (R-COS-129); dalla quinta kilonova il plutonio-244
##   (R-COS-013, R-COS-270).
## Dal capitolo 4 le ricette sono quattro (sessione 9b-3 della scaletta):
## - il buco nero supermassiccio centrale, con 25 copie di buco nero stellare, due in meno a ogni livello del nodo
##   Crescita per accrescimento (R-COS-583, R-COS-589, R-COS-976): da la sua voce;
## - la Fusione con una galassia nana, con due galassie nane satellite (R-COS-916, R-COS-917): da la sua voce, l'Alone
##   stellare e un bonus per sempre alla produzione di tutti i generatori della stella, che si somma a quello delle
##   Fusioni di prima fino a un tetto; con il nodo Spinta lunga ogni Fusione vale di più (R-COS-2310, R-COS-2300).
## Dal capitolo 7 le ricette sono cinque (sessione 9b-12):
## - la galassia ellittica, con due galassie a disco arrivate al nodo di casa della ragnatela (R-COS-439, R-COS-483):
##   da la sua voce. Le galassie a disco degli altri nodi restano copie, e non vanno al banco.
## Il banco fa al massimo una ricetta per run (R-COS-664), due con il nodo Inviluppo comune (R-COS-973); offline,
## con la Stella dopo automatica, le fa da solo appena ci sono le copie: la kilonova, se no la Ia (R-COS-2268). Le
## ricette del capitolo 4 offline non le fa: il giocatore simulato le fa solo quando c'e (R-COS-919).
##
## E logica, senza schermo: la partita lo tiene e lo chiama; la vista (vista/pagina_del_banco.gd, con cio che dice in
## vista/finestra_del_banco.gd) legge le ricette e fa quella scelta. I numeri vengono dal simulatore (tools/cosmo/simulatore/parametri_dei_capitoli.py,
## PARAMETRI['capitolo_3'], letti il 2026-11-25) e da docs/cosmo/03-bilanciamento.md, sezione Capitolo 3
## (R-COS-572); le ricette si fanno come in partita_dei_capitoli.py (_capitolo_3_al_reset) e
## modello_dei_capitoli.py (elementi_della_ia, elementi_della_kilonova, pacchetto_della_ia).
##
## Il simulatore fa le ricette al reset; nel gioco si fanno al banco, durante la run o dal riepilogo,
## e ogni ricetta conta per la run in cui si fa: alla fine il conto e lo stesso. Il pacchetto di metallicita
## di una Ia fatta a run partita entra al reset di quella run, come nel simulatore: cosi la run non cambia a
## meta (il fattore di resa e i venti leggono la metallicita totale). Proposta di Claude, prompt 78, sessione B.

const R := preload("res://logica/regole_capitolo_1.gd")

## Che cosa puo mancare a una ricetta (manca).
enum Manca { CAPITOLO, NODO, FATTA, METALLICITA, COPIE }

const IA := "Supernova di tipo Ia"
const KILONOVA := "Kilonova"
const PLUTONIO_244 := "Plutonio-244"
const BUCO_NERO_CENTRALE := "Buco nero supermassiccio centrale"
const FUSIONE := "Fusione con una galassia nana"
const ALONE_STELLARE := "Alone stellare"
const ELLITTICA := "Galassia ellittica"
const GALASSIA_A_DISCO := "Galassia a disco"
## Le voci che le ricette del capitolo 4 consumano.
const BUCO_NERO_STELLARE := "Buco nero stellare"
const GALASSIA_NANA_SATELLITE := "Galassia nana satellite"
## Le ricette, nell'ordine delle righe della finestra. Offline il banco prova prima la kilonova (R-COS-2268,
## PARAMETRI['capitolo_4']['ordine_delle_ricette'] del simulatore).
const RICETTE := [IA, KILONOVA, BUCO_NERO_CENTRALE, FUSIONE, ELLITTICA]
const ORDINE_OFFLINE := [KILONOVA, IA]
## Le ricette che ci sono solo dal capitolo 4: prima la finestra non le mostra.
const RICETTE_DEL_CAPITOLO_4 := [BUCO_NERO_CENTRALE, FUSIONE]
## La ricetta che c'e solo dal capitolo 7.
const RICETTE_DEL_CAPITOLO_7 := [ELLITTICA]

## Due resti per ricetta (R-COS-572).
const COPIE_PER_RICETTA := 2
## Le copie di buco nero stellare del buco nero centrale, con la ritaratura (R-COS-589): il simulatore le legge in
## PARAMETRI['ritaratura']['numeri']['copie_buco_nero_centrale']. Il nodo Crescita per accrescimento ne toglie due a
## livello (Albero.copie_del_buco_nero_centrale).
const COPIE_DEL_BUCO_NERO_CENTRALE := 25
## Le galassie nane satellite che la Fusione consuma, quanto aggiunge ogni Fusione, con e senza il nodo Spinta lunga, e
## il tetto della somma (R-COS-917, R-COS-2310, PARAMETRI['eventi']['galassia_nana']).
const COPIE_PER_LA_FUSIONE := 2
const BONUS_PER_FUSIONE := 0.05
const BONUS_CON_SPINTA_LUNGA := 0.075
const TETTO_DELLE_FUSIONI := 0.5
## Le nane bianche della Ia, nell'ordine in cui il banco le usa: prima quelle di carbonio e ossigeno (R-COS-272).
## Quella di ossigeno, neon e magnesio vale come una qualsiasi (R-COS-271).
const NANE := [Compagno.NANA_CO, Compagno.NANA_ONEMG]
## La metallicita totale da cui il banco fa la Ia: il ginocchio delle Ia (R-COS-931).
const SOGLIA_DELLA_IA := 80.0

## Il ferro della Ia, 0,696 masse solari, e gli altri suoi elementi per unita di ferro (R-COS-565, R-COS-572).
const FERRO_DELLA_IA := 4640.0
const PER_UNITA_DI_FERRO := {"nichel": 0.073, "manganese": 0.012, "cromo": 0.0124}
## Il pacchetto della Ia (R-COS-566): la formula del reset sul ferro disperso, 9 volte il ferro dell'avviso,
## per difetto. Fisso: non cresce con la metallicita totale ne con il fattore di resa.
const VOLTE_IL_FERRO_DI_UN_COLLASSO := 9.0

## La materia della cattura rapida di una kilonova: 0,078 masse solari, la kilonova di GW170817 (R-COS-567).
const MATERIA_DELLA_KILONOVA := 520.0
## Gli elementi che ogni kilonova da: lo stronzio e le seconde vie della cattura rapida.
const SEMPRE := ["stronzio", "rutenio", "palladio", "cadmio", "praseodimio", "itterbio", "tantalio", "mercurio",
	"bismuto"]
## I cinque gruppi, uno in piu per kilonova costruita (R-COS-154): la kilonova 1 apre il primo, la 5 l'ultimo.
const GRUPPI := [
	["selenio", "bromo", "cripto", "rodio", "argento", "indio"],
	["antimonio", "tellurio", "iodio", "xeno", "cesio", "samario"],
	["europio", "gadolinio", "terbio", "disprosio", "olmio", "erbio"],
	["tulio", "lutezio", "renio", "osmio", "iridio", "platino"],
	["oro", "torio", "uranio", "plutonio"],
]
## Oro e platino sono comuni (R-COS-129, scelta di design del 2026-11-25, A-COS-110): per i dati il terzo picco
## sta in un rapporto quasi fisso con i lantanidi, e ogni kilonova ne fa un po'. Arrivano con il loro gruppo
## (il platino con la kilonova 4, l'oro con la 5), e il loro livello segue la quantita, con la soglia degli
## elementi delle ricette (R-COS-586), come osmio e iridio.
## La massa della cattura rapida nel Sistema Solare alla sua nascita, frazione in massa (F-COS-618, F-COS-617):
## divide la materia della kilonova tra gli elementi aperti.
const MASSA_CATTURA_RAPIDA := {
	"stronzio": 4.63e-9, "rutenio": 2.92e-9, "palladio": 2.15e-9, "cadmio": 2.10e-9, "praseodimio": 3.09e-10,
	"itterbio": 6.95e-10, "tantalio": 5.17e-11, "mercurio": 1.13e-9, "bismuto": 6.20e-10, "selenio": 8.94e-8,
	"bromo": 1.73e-8, "cripto": 7.81e-8, "rodio": 9.13e-10, "argento": 1.15e-9, "indio": 3.26e-10,
	"antimonio": 7.91e-10, "tellurio": 1.32e-8, "iodio": 3.71e-9, "xeno": 1.60e-8, "cesio": 1.14e-9,
	"samario": 7.12e-10, "europio": 3.90e-10, "gadolinio": 1.29e-9, "terbio": 2.56e-10, "disprosio": 1.52e-9,
	"olmio": 3.81e-10, "erbio": 9.59e-10, "tulio": 1.64e-10, "lutezio": 1.46e-10, "renio": 2.51e-10,
	"osmio": 3.17e-9, "iridio": 3.49e-9, "platino": 6.28e-9, "oro": 9.89e-10, "torio": 2.80e-10,
	"uranio": 1.55e-10, "plutonio": 8.41e-13,
}

## Le ricette fatte in tutta la partita.
var ia_totali := 0
var kilonove_totali := 0
## Il numero della run dell'ultima ricetta, e quale era: una ricetta per run (R-COS-664). Una ricetta fatta dal
## riepilogo, dopo il reset, e della run nuova, che non e ancora partita.
var run_dell_ultima_ricetta := 0
var ultima_ricetta := ""
## Il numero della run dell'ultima kilonova: i semi della cattura rapida della stella dopo (R-COS-1713, prompt 113) si
## danno al reset di una run che ha fatto una kilonova, come una Supernova magnetorotazionale.
var run_dell_ultima_kilonova := 0
## Quante ricette sono fatte nella run dell'ultima ricetta: con Inviluppo comune se ne fanno due (R-COS-973).
var ricette_della_run := 0
## Il pacchetto di metallicita di una Ia fatta a run partita: entra al reset di questa run.
var pacchetto_in_attesa := 0
## I Lampi gamma e onda gravitazionale che aspettano di comparire: uno per ogni kilonova (R-COS-340), anche fatta
## offline, che compare con la Run davanti (R-COS-2284; esplosioni_del_capitolo_3.gd). Un Lampo preso, raccolto o
## mancato esce dall'attesa.
var lampi_in_attesa := 0
## Il capitolo 4: i buchi neri centrali e le Fusioni fatte in tutta la partita.
var buchi_neri_centrali_totali := 0
var fusioni_totali := 0
## Il capitolo 7: le galassie ellittiche fatte in tutta la partita.
var ellittiche_totali := 0
## Il bonus delle Fusioni nella run di adesso (R-COS-2310): 0,1 vuol dire il 10% in più. La run lo prende quando parte,
## con il primo tocco sulla nube: cosi una Fusione fatta durante la run vale dalla run dopo, e una fatta dal riepilogo,
## prima che la run nuova parta, vale per quella, come nel simulatore, che fa le ricette al reset. Le Fusioni fatte si
## contano dalle copie della voce nell'album: non serve altro nel salvataggio.
var bonus_delle_fusioni_della_run := 0.0


## Il pacchetto di metallicita di una Ia (R-COS-566): 17.
static func pacchetto_della_ia() -> int:
	return int(floorf(pow(VOLTE_IL_FERRO_DI_UN_COLLASSO * R.SOGLIA_FINE_VITA,
		R.ESPONENTE_DELLA_METALLICITA) + R.MARGINE))


## Gli elementi di una Ia (R-COS-565): il ferro e, in rapporto al ferro, gli altri. "quota_ia" sono le quote delle
## righe della tavola sulla Ia (il manganese sul cromo, R-COS-453; il cobalto sul manganese, R-COS-454), che
## moltiplicano il rapporto dell'elemento che toccano. {elemento: quanto}.
static func elementi_della_ia(quota_ia: Dictionary = {}) -> Dictionary:
	var elementi := {"ferro": FERRO_DELLA_IA}
	for e in PER_UNITA_DI_FERRO:
		elementi[e] = FERRO_DELLA_IA * PER_UNITA_DI_FERRO[e] * float(quota_ia.get(e, 1.0))
	return elementi


## Gli elementi aperti alla kilonova numero "numero" (1 la prima): lo stronzio, le seconde vie e i gruppi gia
## aperti, compreso quello di questa.
static func elementi_aperti(numero: int) -> Array:
	var aperti := SEMPRE.duplicate()
	for i in clampi(numero, 0, GRUPPI.size()):
		aperti.append_array(GRUPPI[i])
	return aperti


## Gli elementi della kilonova numero "numero" (R-COS-567): la materia divisa tra gli elementi aperti in
## proporzione alla loro massa della cattura rapida nel Sistema Solare. {elemento: quanto}. Con l'albero ("albero") sono
## aperti solo gli elementi aperti anche nell'albero: la materia si divide tra loro, e senza nessuno la kilonova non da
## elementi (R-COS-1645), come nel simulatore (elementi_della_kilonova con "chiusi").
static func elementi_della_kilonova(numero: int, albero: Albero = null) -> Dictionary:
	var aperti := elementi_aperti(numero)
	if albero != null:
		aperti = aperti.filter(func(e): return AlberoDegliElementi.elemento_aperto(albero, e))
	var somma := 0.0
	for e in aperti:
		somma += MASSA_CATTURA_RAPIDA[e]
	var elementi := {}
	for e in aperti:
		elementi[e] = MATERIA_DELLA_KILONOVA * MASSA_CATTURA_RAPIDA[e] / somma
	return elementi


## Il gruppo che la kilonova numero "numero" apre (vuoto dopo la quinta).
static func gruppo_della_kilonova(numero: int) -> Array:
	return GRUPPI[numero - 1] if numero >= 1 and numero <= GRUPPI.size() else []


## Le voci che una ricetta consuma: i resti delle ricette a due resti, i buchi neri stellari, le galassie nane satellite.
static func resti_della_ricetta(ricetta: String) -> Array:
	match ricetta:
		IA:
			return NANE
		BUCO_NERO_CENTRALE:
			return [BUCO_NERO_STELLARE]
		FUSIONE:
			return [GALASSIA_NANA_SATELLITE]
		ELLITTICA:
			return [GALASSIA_A_DISCO]
	return [Compagno.STELLA_DI_NEUTRONI]


## Quante copie consuma una ricetta: due resti (R-COS-572), due galassie nane satellite (R-COS-917), e per il buco nero
## centrale 25 buchi neri stellari, meno quelli del nodo Crescita per accrescimento (R-COS-589, R-COS-976).
static func copie_della_ricetta(partita: Partita, ricetta: String) -> int:
	match ricetta:
		BUCO_NERO_CENTRALE:
			return partita.albero.copie_del_buco_nero_centrale(COPIE_DEL_BUCO_NERO_CENTRALE)
		FUSIONE:
			return COPIE_PER_LA_FUSIONE
		ELLITTICA:
			return Ragnatela.COPIE_PER_L_ELLITTICA
	return COPIE_PER_RICETTA


## Le copie disponibili per una ricetta: le due nane bianche insieme per la Ia (R-COS-271), le stelle di
## neutroni per la kilonova. La nana bianca al posto "compagno" non tiene ferma una copia (R-COS-577).
static func disponibili(album: Album, ricetta: String) -> int:
	var somma := 0
	for v in resti_della_ricetta(ricetta):
		somma += album.disponibili(v)
	return somma


## Vero se il banco c'e: dal capitolo 3.
static func aperto(partita: Partita) -> bool:
	return partita.capitolo() >= 3


## Le ricette che la finestra mostra adesso: quelle del capitolo 4 solo dal capitolo 4, come i nodi di un capitolo
## che non c'e ancora (R-COS-895).
static func ricette_visibili(partita: Partita) -> Array:
	return RICETTE.filter(func(r): return _visibile(partita, r))


static func _visibile(partita: Partita, ricetta: String) -> bool:
	if ricetta in RICETTE_DEL_CAPITOLO_4 and not partita.aperto_il_capitolo(4):
		return false
	return partita.aperto_il_capitolo(7) or not ricetta in RICETTE_DEL_CAPITOLO_7


## Le copie che una ricetta puo usare adesso: per la galassia ellittica solo le galassie a disco del nodo di casa
## (R-COS-439, R-COS-483), per le altre quelle disponibili nell'album.
static func disponibili_per(partita: Partita, ricetta: String) -> int:
	if ricetta == ELLITTICA:
		return mini(partita.album.disponibili(GALASSIA_A_DISCO), partita.ragnatela.dischi_di_casa_disponibili())
	return disponibili(partita.album, ricetta)


## Le ricette che il banco fa in una run: una (R-COS-664), due con il nodo Inviluppo comune (R-COS-973).
func ricette_per_run(partita: Partita) -> int:
	return partita.albero.ricette_per_run()


## Quante ricette sono gia fatte in questa run.
func fatte_in_questa_run(partita: Partita) -> int:
	return ricette_della_run if run_dell_ultima_ricetta == partita.numero_run else 0


## Vero se la run di adesso ha fatto una kilonova (una ricetta fatta dal riepilogo, dopo il reset, e della run nuova).
func kilonova_in_questa_run(partita: Partita) -> bool:
	return run_dell_ultima_kilonova > 0 and run_dell_ultima_kilonova == partita.numero_run


## Vero se le ricette della run sono gia fatte: una per run, due con Inviluppo comune.
func fatta_in_questa_run(partita: Partita) -> bool:
	return fatte_in_questa_run(partita) >= ricette_per_run(partita)


## Che cosa manca per fare la ricetta: il primo impedimento, nell'ordine in cui il banco li guarda; vuoto se si puo fare.
## {"tipo": uno di Manca} e, secondo il tipo, "capitolo", "nodo", o "ci_sono" e "servono". Da qui escono la frase di
## "motivo" e cio che la vista scrive sotto la ricetta e nella barra: cosi parlano tutte della stessa cosa.
func manca(partita: Partita, ricetta: String) -> Dictionary:
	if not aperto(partita):
		return {"tipo": Manca.CAPITOLO, "capitolo": 3}
	# Con l'albero degli elementi il banco fa una ricetta solo con il Banco delle ricette e il nodo della ricetta
	# (R-COS-1641).
	if not AlberoDegliElementi.aperto(partita.albero, AlberoDegliElementi.BANCO):
		return {"tipo": Manca.NODO, "nodo": "Banco delle ricette"}
	if not AlberoDegliElementi.ricetta_comprata(partita.albero, ricetta):
		return {"tipo": Manca.NODO, "nodo": ricetta}
	if fatta_in_questa_run(partita):
		return {"tipo": Manca.FATTA}
	if ricetta in RICETTE_DEL_CAPITOLO_4 and not partita.aperto_il_capitolo(4):
		return {"tipo": Manca.CAPITOLO, "capitolo": 4}
	if ricetta in RICETTE_DEL_CAPITOLO_7 and not partita.aperto_il_capitolo(7):
		return {"tipo": Manca.CAPITOLO, "capitolo": 7}
	if ricetta == IA and partita.metallicita_totale.minore_di(SOGLIA_DELLA_IA):
		return {"tipo": Manca.METALLICITA, "ci_sono": partita.metallicita_totale.a_float(), "servono": SOGLIA_DELLA_IA}
	var ci_sono := disponibili_per(partita, ricetta)
	var servono := copie_della_ricetta(partita, ricetta)
	if ci_sono < servono:
		return {"tipo": Manca.COPIE, "ci_sono": ci_sono, "servono": servono}
	return {}


## Perche la ricetta non si puo fare adesso, in una frase; "" se si puo.
func motivo(partita: Partita, ricetta: String) -> String:
	var cosa := manca(partita, ricetta)
	if cosa.is_empty():
		return ""
	match cosa["tipo"]:
		Manca.CAPITOLO:
			if cosa["capitolo"] == 3:
				return "Il banco si apre con il capitolo 3."
			return "Si apre con il capitolo %d." % cosa["capitolo"]
		Manca.NODO:
			return "Serve il nodo %s." % Nomi.nodo(cosa["nodo"])
		Manca.FATTA:
			var per_run := ricette_per_run(partita)
			return "Fatta in questa run." if per_run == 1 else "Fatte le %d ricette di questa run." % per_run
		Manca.METALLICITA:
			return "Dalla metallicità totale %d: ne mancano %d." % [int(cosa["servono"]),
				int(ceilf(cosa["servono"] - cosa["ci_sono"]))]
	if cosa["ci_sono"] == 1:
		return "Servono %d copie: ce n'è una." % cosa["servono"]
	if cosa["ci_sono"] == 0:
		return "Servono %d copie: non ce n'è nessuna." % cosa["servono"]
	return "Servono %d copie: ce ne sono %d." % [cosa["servono"], cosa["ci_sono"]]


func puo_fare(partita: Partita, ricetta: String) -> bool:
	return ricetta in RICETTE and manca(partita, ricetta).is_empty()


## Vero se una ricetta si puo fare adesso: il pallino dei bottoni del banco (R-COS-934).
func una_si_puo_fare(partita: Partita) -> bool:
	return RICETTE.any(func(r): return puo_fare(partita, r))


## Fa la ricetta: consuma le copie, da la voce e gli elementi, la Ia il suo pacchetto. Restituisce che cosa e
## successo, per la vista e il riepilogo:
## {"ricetta", "numero", "consumate": {voce: quante}, "voci": [nomi], "elementi": {elemento: NumeroGrande},
##  "pacchetto": metallicita, "pacchetto_al_reset": vero se entra al reset, "gruppo": [elementi nuovi della
##  kilonova]}. Vuoto se la ricetta non si puo fare.
func fai(partita: Partita, ricetta: String) -> Dictionary:
	if not puo_fare(partita, ricetta):
		return {}
	var album := partita.album
	var consumate := {}
	var da_consumare := copie_della_ricetta(partita, ricetta)
	for v in resti_della_ricetta(ricetta):
		var usa := mini(da_consumare, album.disponibili(v))
		if usa > 0:
			album.consuma(v, usa)
			consumate[v] = usa
			da_consumare -= usa
	ricette_della_run = fatte_in_questa_run(partita) + 1
	run_dell_ultima_ricetta = partita.numero_run
	ultima_ricetta = ricetta
	var esito := {"ricetta": ricetta, "consumate": consumate, "voci": [ricetta], "pacchetto": 0,
		"pacchetto_al_reset": false, "gruppo": []}
	var elementi := {}
	if ricetta == BUCO_NERO_CENTRALE:
		buchi_neri_centrali_totali += 1
		esito["numero"] = buchi_neri_centrali_totali
		album.aggiungi_copia(BUCO_NERO_CENTRALE)
		esito["elementi"] = {}
		return esito
	if ricetta == ELLITTICA:
		# Le due galassie a disco vengono dal nodo di casa: la ragnatela le segna come consumate (R-COS-483).
		partita.ragnatela.dischi_di_casa_consumati += int(consumate.get(GALASSIA_A_DISCO, 0))
		ellittiche_totali += 1
		esito["numero"] = ellittiche_totali
		album.aggiungi_copia(ELLITTICA)
		esito["elementi"] = {}
		return esito
	if ricetta == FUSIONE:
		fusioni_totali += 1
		esito["numero"] = fusioni_totali
		album.aggiungi_copia(FUSIONE)
		album.aggiungi_copia(ALONE_STELLARE)
		esito["voci"].append(ALONE_STELLARE)
		# Quanto danno adesso tutte le Fusioni, e quanto ha aggiunto questa: zero con il tetto gia pieno (R-COS-2308).
		var tutte := album.copie_di(FUSIONE)
		var con_spinta_lunga := partita.albero.livello("spinta_lunga") > 0
		esito["bonus"] = bonus_delle_fusioni(con_spinta_lunga, tutte)
		esito["bonus_aggiunto"] = esito["bonus"] - bonus_delle_fusioni(con_spinta_lunga, tutte - 1)
		# Fatta prima che la run parta, il bonus vale gia per la run che sta per partire.
		esito["da_questa_run"] = not partita.run_partita()
		esito["elementi"] = {}
		return esito
	if ricetta == IA:
		ia_totali += 1
		esito["numero"] = ia_totali
		album.aggiungi_copia(IA)
		elementi = elementi_della_ia(partita.effetti_tavola.get("quota_ia", {}))
		var pacchetto := pacchetto_della_ia()
		esito["pacchetto"] = pacchetto
		if partita.run_partita():
			# A run partita il pacchetto aspetta il reset, come nel simulatore.
			pacchetto_in_attesa += pacchetto
			esito["pacchetto_al_reset"] = true
		else:
			partita.aggiungi_metallicita(pacchetto)
	else:
		kilonove_totali += 1
		run_dell_ultima_kilonova = partita.numero_run
		esito["numero"] = kilonove_totali
		# Il suo Lampo gamma e onda gravitazionale compare dopo, con la Run davanti (R-COS-340, R-COS-2284).
		lampi_in_attesa += 1
		album.aggiungi_copia(KILONOVA)
		esito["gruppo"] = gruppo_della_kilonova(kilonove_totali)
		elementi = elementi_della_kilonova(kilonove_totali, partita.albero)
		# Il bonus per sempre del Lampo sulla materia della cattura rapida (R-COS-2193).
		for e in elementi:
			elementi[e] *= BonusDegliEventi.fattore(partita, BonusDegliEventi.CATTURA_RAPIDA)
		if kilonove_totali >= GRUPPI.size():
			album.aggiungi_copia(PLUTONIO_244)
			esito["voci"].append(PLUTONIO_244)
	# Gli elementi delle ricette non hanno il fattore di resa: non sono della run. Entrano subito nei totali,
	# come il litio delle novae; i livelli della Tavola si rileggono al reset (R-COS-756).
	var numeri := {}
	for e in elementi:
		numeri[e] = NumeroGrande.da(elementi[e])
	# La catena si blocca anche fuori dalla run (R-COS-1645): gli elementi chiusi non arrivano, nemmeno nell'esito.
	numeri = AlberoDegliElementi.solo_aperti(partita.albero, numeri)
	partita.aggiungi_elementi(numeri)
	esito["elementi"] = numeri
	return esito


## Offline, con la Stella dopo automatica, il banco fa da solo la ricetta della run appena ci sono le copie: la
## kilonova, se no la Ia (R-COS-2268, R-COS-664). Vuoto se non ne fa nessuna.
func fai_da_solo(partita: Partita) -> Dictionary:
	for ricetta in ORDINE_OFFLINE:
		if puo_fare(partita, ricetta):
			return fai(partita, ricetta)
	return {}


## Il bonus di tante Fusioni, con o senza il nodo Spinta lunga, fino al tetto (R-COS-2310).
static func bonus_delle_fusioni(con_spinta_lunga: bool, fusioni: int) -> float:
	var per_fusione := BONUS_CON_SPINTA_LUNGA if con_spinta_lunga else BONUS_PER_FUSIONE
	return minf(TETTO_DELLE_FUSIONI, fusioni * per_fusione)


## La run nuova parte, con il primo tocco sulla nube: prende il bonus delle Fusioni fatte fin qui.
func alla_partenza_della_run(partita: Partita) -> void:
	bonus_delle_fusioni_della_run = bonus_delle_fusioni(partita.albero.livello("spinta_lunga") > 0,
		partita.album.copie_di(FUSIONE))


## La run nuova e pronta e non e ancora partita.
func nuova_run() -> void:
	bonus_delle_fusioni_della_run = 0.0


## Per quanto le Fusioni moltiplicano adesso la produzione dei generatori della stella: 1 senza.
func fattore_delle_fusioni() -> float:
	return 1.0 + bonus_delle_fusioni_della_run


## Al reset: il pacchetto che aspettava entra adesso. Restituisce quanto.
func pacchetto_al_reset() -> int:
	var p := pacchetto_in_attesa
	pacchetto_in_attesa = 0
	return p


# ---------- il salvataggio ----------

func a_dizionario() -> Dictionary:
	return {"ia_totali": ia_totali, "kilonove_totali": kilonove_totali,
		"run_dell_ultima_ricetta": run_dell_ultima_ricetta, "ultima_ricetta": ultima_ricetta,
		"ricette_della_run": ricette_della_run, "run_dell_ultima_kilonova": run_dell_ultima_kilonova,
		"pacchetto_in_attesa": pacchetto_in_attesa, "lampi_in_attesa": lampi_in_attesa,
		"buchi_neri_centrali_totali": buchi_neri_centrali_totali, "fusioni_totali": fusioni_totali, "ellittiche_totali": ellittiche_totali,
		"bonus_delle_fusioni_della_run": bonus_delle_fusioni_della_run}


static func da_dizionario(d: Dictionary) -> Banco:
	var b := Banco.new()
	b.ia_totali = int(d.get("ia_totali", 0))
	b.kilonove_totali = int(d.get("kilonove_totali", 0))
	b.run_dell_ultima_ricetta = int(d.get("run_dell_ultima_ricetta", 0))
	b.ultima_ricetta = String(d.get("ultima_ricetta", ""))
	# Un salvataggio di prima dei semi della cattura rapida non ha il numero: l'ultima ricetta, se era la kilonova, e quella.
	b.run_dell_ultima_kilonova = int(d.get("run_dell_ultima_kilonova", b.run_dell_ultima_ricetta if b.ultima_ricetta == KILONOVA else 0))
	# Prima della 2.4.0 il banco faceva una ricetta per run: un salvataggio con una ricetta fatta in una run ne conta una.
	b.ricette_della_run = int(d.get("ricette_della_run", 1 if b.run_dell_ultima_ricetta > 0 else 0))
	b.pacchetto_in_attesa = int(d.get("pacchetto_in_attesa", 0))
	# Una partita salvata prima della 2.3.2 non ha i Lampi: quelli delle sue kilonove, che il simulatore conta, compaiono
	# adesso.
	b.lampi_in_attesa = int(d.get("lampi_in_attesa", b.kilonove_totali))
	# Il capitolo 4 (2.7.0): un salvataggio di prima non ha ricette del capitolo 4.
	b.buchi_neri_centrali_totali = int(d.get("buchi_neri_centrali_totali", 0))
	b.fusioni_totali = int(d.get("fusioni_totali", 0))
	b.ellittiche_totali = int(d.get("ellittiche_totali", 0))
	b.bonus_delle_fusioni_della_run = float(d.get("bonus_delle_fusioni_della_run", 0.0))
	return b

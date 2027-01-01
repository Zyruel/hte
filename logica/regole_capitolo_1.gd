class_name RegoleCapitolo1
extends RefCounted
## I numeri della Run del capitolo 1, presi dal simulatore (tools/cosmo_multirun.py, PARAMETRI) e da
## docs/cosmo/03-bilanciamento.md. Qui ci sono solo numeri: i conti li fa Partita.
##
## Se i numeri cambiano nel simulatore, vanno cambiati anche qui: lo controllano le prove
## (prove/prove_contro_il_simulatore.gd), che confrontano la prima run con quella del simulatore (R-GEN-318, Proposta).

# --- innesco (R-COS-210, R-COS-211; valori in "Valori dei generatori") ---
## Tenendo premuto la stella riceve 4 tap al secondo, il ritmo del giocatore simulato.
const TAP_AL_SECONDO := 4.0
const IDROGENO_PER_TAP := 1.0
const SOGLIA_DI_INNESCO := 200.0

# --- generatori (R-COS-213, R-COS-560) ---
const LIVELLI_PER_RADDOPPIO := 25
const FATTORE_DI_RADDOPPIO := 2.0

## I sette generatori, in ordine. "paga" e l'elemento con cui si compra un livello, "produce" il
## prodotto della catena, "in_piu" gli altri elementi in rapporto in massa fisso (R-COS-519).
const GENERATORI := [
	{"nome": "Accrescimento", "paga": "idrogeno", "produce": "idrogeno",
		"costo_base": 20.0, "crescita": 1.15, "produzione_base": 1.0, "in_piu": {}},
	{"nome": "Fusione dell'idrogeno", "paga": "idrogeno", "produce": "elio",
		"costo_base": 15.0, "crescita": 1.15, "produzione_base": 1.0, "in_piu": {}},
	{"nome": "Fusione dell'elio", "paga": "elio", "produce": "carbonio",
		"costo_base": 825.0, "crescita": 1.15, "produzione_base": 2.0,
		"in_piu": {"ossigeno": 3.875}},
	{"nome": "Fusione del carbonio", "paga": "carbonio", "produce": "neon",
		"costo_base": 660.0, "crescita": 1.15, "produzione_base": 4.0,
		"in_piu": {"magnesio": 0.239, "sodio": 0.00187, "alluminio": 0.00532,
			"fosforo": 0.000536, "cloro": 0.000128}},
	{"nome": "Fusione del neon", "paga": "neon", "produce": "ossigeno",
		"costo_base": 1655.0, "crescita": 1.15, "produzione_base": 8.0,
		"in_piu": {"magnesio": 1.5}},
	{"nome": "Fusione dell'ossigeno", "paga": "ossigeno", "produce": "silicio",
		"costo_base": 2975.0, "crescita": 1.15, "produzione_base": 16.0,
		"in_piu": {"zolfo": 0.635, "argon": 0.118, "calcio": 0.0555}},
	{"nome": "Fusione del silicio", "paga": "silicio", "produce": "ferro",
		"costo_base": 8270.0, "crescita": 1.15, "produzione_base": 32.0, "in_piu": {}},
]

## L'ordine in cui il gioco mostra gli elementi (il pannello degli elementi, i riepiloghi, l'offline): per numero di
## protoni, cioe l'ordine della fila della Tavola (DatiDellaTavola.FILA), fino al plutonio. Fino al prompt 81 era una
## lista scritta a mano, che si allungava con ogni capitolo: il rodio, l'oro, l'uranio e gli altri elementi arrivati con
## le kilonove e la magnetorotazionale ne mancavano, e sparivano dallo schermo anche quando la run li aveva prodotti.
## Ora si ricava dalla fila, e una prova (prove_della_tavola_e_degli_album.gd) guarda che ogni elemento che la logica
## puo produrre ci sia.
static func elementi_in_ordine() -> Array:
	# "static var" tiene la lista una volta sola per tutto il gioco: la fila e una costante, e la lista non cambia.
	if _elementi_in_ordine.is_empty():
		var fila: Array = DatiDellaTavola.FILA.duplicate()
		# sort_custom ordina con la funzione data: qui per numero di protoni, anche se la fila e gia in quell'ordine.
		fila.sort_custom(func(a, b): return int(a["protoni"]) < int(b["protoni"]))
		for casella in fila:
			_elementi_in_ordine.append(casella["elemento"])
	return _elementi_in_ordine


static var _elementi_in_ordine: Array = []

# --- le classi (R-COS-2456, R-COS-363): la produzione, la quota di metallicita e la fascia di massa di
# ogni classe stanno in classi.gd, dal capitolo 2 (prompt 75) ---

# --- fine vita e metallicita (R-COS-549, R-COS-359) ---
## Il ferro prodotto che fa scattare l'avviso di fine vita.
const SOGLIA_FINE_VITA := 10000.0
## La metallicita guadagnata e la radice quarta del ferro per il fattore di resa.
const ESPONENTE_DELLA_METALLICITA := 0.25
## Come nel simulatore: per gli arrotondamenti per difetto (10.000 alla quarta deve dare 10, non 9).
const MARGINE := 1e-9
## Un soffio di tolleranza nei confronti con le soglie delle copie e negli acquisti, come nel simulatore (che somma
## 1e-9 prima di arrotondare per difetto): una somma con i decimali non deve mancare la soglia per l'ultima cifra.
## Una sola per tutta la logica: fino al prompt 81 stava copiata in sei file.
const TOLLERANZA := 1e-9
## La tolleranza piu stretta dei confronti con le soglie della Tavola e della fine vita: un totale che manca la soglia
## per meno di questa frazione la raggiunge, come nel simulatore (soglia x (1 - 1e-12), TOLLERANZA_RELATIVA).
const TOLLERANZA_DELLE_SOGLIE := 1e-12

## Gli elementi che nascono nell'esplosione: arrivano al reset, in rapporto al ferro della run (R-COS-521).
const AL_RESET := {"nichel": 0.03098, "cromo": 0.01788, "manganese": 0.002651, "cobalto": 0.002073,
	"zinco": 0.00194, "titanio": 0.001583, "potassio": 0.000422, "vanadio": 0.0001833,
	"scandio": 0.00000197}

# --- fattore di resa (R-COS-550, R-COS-553, R-COS-557) ---
## L'ossigeno espulso dalle stelle vere, alle masse lette (F-COS-587).
const MASSE_LETTE := [13.0, 15.0, 18.0, 20.0, 25.0, 30.0, 40.0]
const OSSIGENO_ESPULSO := [0.45, 0.773, 1.38, 2.11, 2.79, 4.81, 8.38]
## La metallicita totale a cui la stella arriva alla massa piu grande della fascia (segnaposto).
const TOTALE_ALLA_MASSA_PIU_GRANDE := 2000.0

# --- guadagno offline (R-COS-2286, R-GEN-319) ---
## Il fattore viene dagli strati aperti dell'album Isotopi: e in dati_degli_album.gd.
## Le ore che contano di un'assenza (R-COS-987, R-COS-1015): 2, piu 0,023 per ogni copia della Nana rossa nell'album,
## fino a 24. Fino alla 2.4.0 erano 0,021 per copia: il passo 7c del simulatore le ha ritarate insieme alle soglie
## del capitolo 7, che il prototipo non ha (PARAMETRI['ritaratura']['numeri']['ore_per_copia']). Il conto e in offline.gd.
const ORE_OFFLINE_DI_PARTENZA := 2.0
const ORE_OFFLINE_PER_NANA_ROSSA := 0.023
const ORE_OFFLINE_MASSIME := 24.0

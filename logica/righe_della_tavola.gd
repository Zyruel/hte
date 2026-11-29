class_name RigheDellaTavola
extends RefCounted
## Le righe della tavola che agiscono nei capitoli 1 e 2: che cosa toccano e di quanto. E logica pura,
## senza stato: riceve i livelli degli elementi e dice gli effetti; Partita li usa nella run e al reset.
##
## Le regole e i numeri vengono dal simulatore (tools/cosmo_multirun.py, PARAMETRI['tavola']['righe'] e
## 'righe_dei_capitoli_dopo', letti il 2026-11-23) e da docs/cosmo/03-bilanciamento-tavola-e-album.md:
## - il modo di ogni riga (R-COS-535, R-COS-674): Quota alza la quantita di un elemento che esce gia in quel
##   posto; Trasformazione da un elemento nuovo, una parte di quello che aiuta, senza toglierlo; Sorgente
##   moltiplica un numero della cattura lenta (i semi di ferro, i neutroni); Filo da un filo di elementi nuovi
##   (la riga del neon, il processo s debole della stella massiccia);
## - la forza e il tetto, uguali per tutte le righe (R-COS-537): il moltiplicatore e 1 + 0,08 per
##   livello, fino a 2; sotto lo strato 2 (livello 0) la riga vale 1 (R-GEN-238);
## - una riga "alla prima tappa" conta i livelli dal livello 5: al livello 5 vale 1,08 (R-COS-535);
## - una riga con la "porta" agisce dalla porta di quel picco a quella tappa, e prima vale 1 (R-COS-675);
## - la riga del neon agisce solo con lo stronzio gia nell'album (R-COS-177);
## - le righe sulla stessa cosa si sommano (R-GEN-239): si somma cio che ognuna aggiunge, il suo
##   moltiplicatore meno 1 (scandio, vanadio e cromo sul titanio; piombo e tallio sul piombo...);
## - le righe toccano solo elementi che non pagano nessun generatore (R-GEN-073): la durata della run
##   e la metallicita non cambiano. Il ferro della riga del nichel conta solo per la tavola (R-COS-188).
##
## I livelli sono quelli dell'ultimo reset (R-COS-756): durante la run non cambiano, come nel
## simulatore, che li legge all'inizio di ogni run.
##
## Nel prototipo dalla 2.2.2 (R-COS-884). Le righe del capitolo 3 sugli elementi del capitolo 2 (dal rutenio al rodio, dall'arsenico al selenio...)
## aspettano un elemento che nel prototipo non arriva: non sono qui, e la scheda le dice spente.

const FORZA := 0.08
const TETTO := 2.0
## Una tappa ogni 5 livelli: e anche il passo delle porte dei picchi (R-COS-151, R-COS-152).
const LIVELLI_PER_TAPPA := 5

## "dove" dice il posto che la riga tocca:
## - "run": gli elementi che le fusioni danno durante la run (gli "in_piu" dei generatori), in ogni classe;
## - "run_intermedia": gli stessi, ma solo nella stella di massa intermedia;
## - "reset": gli elementi che arrivano con l'esplosione della stella massiccia, in rapporto al ferro (R-COS-521);
## - "cattura_lenta": cio che da la cattura lenta dell'intermedia, o i suoi semi e neutroni (modo Sorgente);
## - "filo_del_neon": gli elementi del filo della riga del neon, al reset della stella massiccia;
## - "tecnezio": il tecnezio che arriva con la nebulosa planetaria.
## "tappa": 1 per le righe che si accendono alla prima tappa. "porta": [picco, tappa], la porta da cui la
## riga agisce. "serve_nell_album": l'elemento che deve essere gia nella Tavola.
const RIGHE := [
	# --- capitolo 1 ---
	{"codice": "R-COS-174", "aiuta": "azoto", "modo": "quota", "dove": "run", "tocca": ["sodio", "alluminio", "fosforo"]},
	{"codice": "R-COS-181", "aiuta": "nichel", "modo": "trasformazione", "dove": "reset", "tocca": ["ferro"]},
	{"codice": "R-COS-192", "aiuta": "zolfo", "modo": "quota", "dove": "run", "tocca": ["argon"]},
	{"codice": "R-COS-194", "aiuta": "argon", "modo": "quota", "dove": "run", "tocca": ["calcio"]},
	{"codice": "R-COS-449", "aiuta": "scandio", "modo": "quota", "dove": "reset", "tocca": ["titanio"]},
	{"codice": "R-COS-450", "aiuta": "titanio", "modo": "trasformazione", "dove": "reset", "tocca": ["calcio"]},
	{"codice": "R-COS-451", "aiuta": "vanadio", "modo": "quota", "dove": "reset", "tocca": ["titanio"]},
	{"codice": "R-COS-452", "aiuta": "cromo", "modo": "quota", "dove": "reset", "tocca": ["titanio"]},
	{"codice": "R-COS-454", "aiuta": "cobalto", "modo": "quota", "dove": "reset", "tocca": ["manganese"]},
	# --- capitolo 2: la stella di massa intermedia ---
	{"codice": "R-COS-172", "aiuta": "carbonio", "modo": "quota", "dove": "run_intermedia", "tocca": ["azoto"]},
	{"codice": "R-COS-198", "aiuta": "azoto", "modo": "quota", "dove": "run_intermedia", "tocca": ["fluoro"], "tappa": 1},
	{"codice": "R-COS-176", "aiuta": "fluoro", "modo": "trasformazione", "dove": "run_intermedia", "tocca": ["neon"]},
	# --- capitolo 2: la cattura lenta ---
	{"codice": "R-COS-173", "aiuta": "carbonio", "modo": "sorgente", "dove": "cattura_lenta", "tocca": ["neutroni"], "tappa": 1},
	{"codice": "R-COS-180", "aiuta": "ferro", "modo": "sorgente", "dove": "cattura_lenta", "tocca": ["semi"]},
	{"codice": "R-COS-182", "aiuta": "stronzio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["ittrio"]},
	{"codice": "R-COS-183", "aiuta": "ittrio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["zirconio"]},
	{"codice": "R-COS-184", "aiuta": "zirconio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["bario"]},
	{"codice": "R-COS-185", "aiuta": "bario", "modo": "quota", "dove": "cattura_lenta", "tocca": ["piombo"]},
	{"codice": "R-COS-196", "aiuta": "piombo", "modo": "quota", "dove": "cattura_lenta", "tocca": ["bismuto"]},
	{"codice": "R-COS-197", "aiuta": "bismuto", "modo": "quota", "dove": "cattura_lenta", "tocca": ["piombo"]},
	{"codice": "R-COS-199", "aiuta": "zirconio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["niobio"], "tappa": 1},
	{"codice": "R-COS-200", "aiuta": "tecnezio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["rutenio"]},
	{"codice": "R-COS-461", "aiuta": "niobio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["molibdeno"], "porta": ["zirconio", 1]},
	{"codice": "R-COS-462", "aiuta": "molibdeno", "modo": "quota", "dove": "tecnezio", "tocca": ["tecnezio"]},
	{"codice": "R-COS-467", "aiuta": "cerio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["praseodimio"], "porta": ["bario", 1]},
	{"codice": "R-COS-468", "aiuta": "praseodimio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["neodimio"], "porta": ["bario", 1]},
	{"codice": "R-COS-471", "aiuta": "afnio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["tantalio"], "porta": ["bario", 2]},
	{"codice": "R-COS-473", "aiuta": "tantalio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["tungsteno"], "porta": ["bario", 2]},
	{"codice": "R-COS-475", "aiuta": "mercurio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["tallio"], "porta": ["bario", 3]},
	{"codice": "R-COS-476", "aiuta": "tallio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["piombo"], "porta": ["bario", 3]},
	# --- capitolo 2: la riga del neon e il suo filo, al reset della stella massiccia ---
	{"codice": "R-COS-177", "aiuta": "neon", "modo": "filo", "dove": "reset", "serve_nell_album": "stronzio",
		"tocca": ["stronzio", "rame", "zinco", "gallio", "germanio", "arsenico", "rubidio"]},
	{"codice": "R-COS-455", "aiuta": "rame", "modo": "quota", "dove": "filo_del_neon", "tocca": ["zinco"]},
	{"codice": "R-COS-456", "aiuta": "zinco", "modo": "quota", "dove": "filo_del_neon", "tocca": ["gallio"]},
	{"codice": "R-COS-457", "aiuta": "gallio", "modo": "quota", "dove": "filo_del_neon", "tocca": ["germanio"]},
	{"codice": "R-COS-458", "aiuta": "germanio", "modo": "quota", "dove": "filo_del_neon", "tocca": ["arsenico"]},
	{"codice": "R-COS-460", "aiuta": "rubidio", "modo": "quota", "dove": "filo_del_neon", "tocca": ["stronzio"]},
	# --- capitolo 3: la riga dell'idrogeno moltiplica l'idrogeno che arriva al compagno (R-COS-168, R-COS-563); il suo
	# moltiplicatore lo legge Partita.idrogeno_preso_dal_compagno da "righe", come il simulatore ('riga_idrogeno') ---
	{"codice": "R-COS-168", "aiuta": "idrogeno", "modo": "quota", "dove": "compagno", "tocca": ["idrogeno"]},
	# --- capitolo 3: la supernova di tipo Ia del banco (banco.gd). Il manganese alza la quota del cromo (R-COS-453); il
	# cobalto quella del manganese, che vale a ogni esplosione, dal capitolo 3 anche con la Ia (nota di R-COS-454): la
	# stessa riga del capitolo 1, con un posto in piu. Come il simulatore, 'righe_dei_capitoli_dopo' con 'dove': 'ia' ---
	{"codice": "R-COS-453", "aiuta": "manganese", "modo": "quota", "dove": "ia", "tocca": ["cromo"]},
	{"codice": "R-COS-454", "aiuta": "cobalto", "modo": "quota", "dove": "ia", "tocca": ["manganese"]},
	# --- capitolo 3: le otto righe di Trasformazione (R-COS-668): l'elemento che aiuta cattura un neutrone e decade
	# nell'elemento aiutato, nello stesso posto (il filo del neon per l'arsenico, la cattura lenta per gli altri), con
	# l'elemento aiutato gia nella Tavola. Arrivano con la kilonova (prompt 78, sessione D) ---
	{"codice": "R-COS-459", "aiuta": "arsenico", "modo": "trasformazione", "dove": "filo_del_neon", "tocca": ["selenio"], "serve_nell_album": "selenio"},
	{"codice": "R-COS-463", "aiuta": "rutenio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["rodio"], "serve_nell_album": "rodio"},
	{"codice": "R-COS-464", "aiuta": "palladio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["argento"], "serve_nell_album": "argento"},
	{"codice": "R-COS-465", "aiuta": "cadmio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["indio"], "serve_nell_album": "indio"},
	{"codice": "R-COS-466", "aiuta": "stagno", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["tellurio"], "serve_nell_album": "tellurio"},
	{"codice": "R-COS-469", "aiuta": "neodimio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["samario"], "serve_nell_album": "samario"},
	{"codice": "R-COS-470", "aiuta": "itterbio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["lutezio"], "serve_nell_album": "lutezio"},
	{"codice": "R-COS-474", "aiuta": "tungsteno", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["renio"], "serve_nell_album": "renio"},
	# --- capitolo 3: le righe degli elementi del capitolo 3 (da R-COS-681 a R-COS-705, prompt 53), come il simulatore
	# ('righe_dal_capitolo_3_elenco'). "kilonova": N aspetta la kilonova N del banco; "porta" e "serve_nell_album" come
	# sopra. Le trasformazioni di un posto vanno in fila, per numero di protoni (R-COS-719): trasformazioni_in_fila ---
	# il filo del neon della stella massiccia: selenio -> bromo -> cripto, il cripto in quota sul rubidio
	{"codice": "R-COS-681", "aiuta": "selenio", "modo": "trasformazione", "dove": "filo_del_neon", "tocca": ["bromo"], "kilonova": 1},
	{"codice": "R-COS-682", "aiuta": "bromo", "modo": "trasformazione", "dove": "filo_del_neon", "tocca": ["cripto"], "kilonova": 1},
	{"codice": "R-COS-683", "aiuta": "cripto", "modo": "quota", "dove": "filo_del_neon", "tocca": ["rubidio"], "kilonova": 1},
	# la cattura lenta della stella di massa intermedia, in fila dal rodio al mercurio
	{"codice": "R-COS-684", "aiuta": "rodio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["palladio"], "porta": ["zirconio", 2]},
	{"codice": "R-COS-685", "aiuta": "argento", "modo": "quota", "dove": "cattura_lenta", "tocca": ["cadmio"], "porta": ["zirconio", 2]},
	{"codice": "R-COS-686", "aiuta": "indio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["stagno"], "porta": ["zirconio", 2]},
	{"codice": "R-COS-687", "aiuta": "antimonio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["tellurio"], "kilonova": 2},
	{"codice": "R-COS-688", "aiuta": "tellurio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["iodio"], "kilonova": 2},
	{"codice": "R-COS-689", "aiuta": "iodio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["xeno"], "kilonova": 2},
	{"codice": "R-COS-690", "aiuta": "xeno", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["cesio"], "kilonova": 2},
	{"codice": "R-COS-691", "aiuta": "cesio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["bario"], "kilonova": 2},
	{"codice": "R-COS-692", "aiuta": "samario", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["europio"], "serve_nell_album": "europio"},
	{"codice": "R-COS-693", "aiuta": "europio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["gadolinio"], "kilonova": 3},
	{"codice": "R-COS-694", "aiuta": "gadolinio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["terbio"], "kilonova": 3},
	{"codice": "R-COS-695", "aiuta": "terbio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["disprosio"], "kilonova": 3},
	{"codice": "R-COS-696", "aiuta": "disprosio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["olmio"], "kilonova": 3},
	{"codice": "R-COS-697", "aiuta": "olmio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["erbio"], "kilonova": 3},
	{"codice": "R-COS-698", "aiuta": "erbio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["tulio"], "serve_nell_album": "tulio"},
	{"codice": "R-COS-699", "aiuta": "tulio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["itterbio"], "porta": ["bario", 2]},
	{"codice": "R-COS-700", "aiuta": "lutezio", "modo": "quota", "dove": "cattura_lenta", "tocca": ["afnio"], "porta": ["bario", 2]},
	{"codice": "R-COS-701", "aiuta": "renio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["osmio"], "kilonova": 4},
	{"codice": "R-COS-702", "aiuta": "osmio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["iridio"], "kilonova": 4},
	{"codice": "R-COS-703", "aiuta": "iridio", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["platino"], "kilonova": 4},
	{"codice": "R-COS-704", "aiuta": "platino", "modo": "trasformazione", "dove": "cattura_lenta", "tocca": ["oro"], "serve_nell_album": "oro"},
	{"codice": "R-COS-705", "aiuta": "oro", "modo": "quota", "dove": "cattura_lenta", "tocca": ["mercurio"], "porta": ["bario", 3]},
	# --- capitolo 5: le righe del disco (R-COS-178, R-COS-179, R-COS-191, R-COS-193), in modo Sorgente sui numeri del
	# disco, come il simulatore (righe_dei_capitoli_dopo): magnesio e silicio sulla crescita della zona calda, e si
	# sommano (R-GEN-239); l'elio su quella della zona fredda finche c'e il gas; l'alluminio sulla polvere (disco.gd).
	{"codice": "R-COS-178", "aiuta": "magnesio", "modo": "sorgente", "dove": "disco", "tocca": ["zona_calda"]},
	{"codice": "R-COS-179", "aiuta": "silicio", "modo": "sorgente", "dove": "disco", "tocca": ["zona_calda"]},
	{"codice": "R-COS-191", "aiuta": "elio", "modo": "sorgente", "dove": "disco", "tocca": ["col_gas"]},
	{"codice": "R-COS-193", "aiuta": "alluminio", "modo": "sorgente", "dove": "disco", "tocca": ["polvere"]},
	# --- capitolo 6: le righe della run del Sole (R-COS-195, da R-COS-706 a R-COS-716, da R-COS-992 a R-COS-995), in
	# modo Trasformazione nel posto "sole": agiscono una volta alla chiusura della run del Sole e poi sulla pagina fissa
	# (pagina_fissa.gd, R-COS-720, R-COS-721). Dove la catena si divide, "parti" sono le parti reali (R-COS-717, come la
	# riga del potassio): la riga da 1 + (moltiplicatore - 1) x parte. "solo_da" vuol dire che la riga agisce solo su cio
	# che le righe di quell'elemento danno (R-COS-993: il torio che viene dall'uranio diventa protoattinio). Numeri del
	# simulatore, PARAMETRI['tavola'] 'righe_dal_capitolo_3_elenco', 'righe_dei_rami_del_decadimento' e
	# 'parti_con_i_rami_del_decadimento', letti il 2026-11-28 (sessione 9b-9).
	{"codice": "R-COS-195", "aiuta": "potassio", "modo": "trasformazione", "dove": "sole", "tocca": ["calcio", "argon"],
		"parti": {"calcio": 0.893, "argon": 0.107}},
	{"codice": "R-COS-706", "aiuta": "plutonio", "modo": "trasformazione", "dove": "sole", "tocca": ["uranio"]},
	{"codice": "R-COS-707", "aiuta": "uranio", "modo": "trasformazione", "dove": "sole", "tocca": ["torio"],
		"parti": {"torio": 1.0 - 5.45e-7}},
	{"codice": "R-COS-708", "aiuta": "torio", "modo": "trasformazione", "dove": "sole", "tocca": ["radio"]},
	{"codice": "R-COS-709", "aiuta": "protoattinio", "modo": "trasformazione", "dove": "sole", "tocca": ["attinio"]},
	{"codice": "R-COS-710", "aiuta": "attinio", "modo": "trasformazione", "dove": "sole", "tocca": ["torio", "francio"],
		"parti": {"torio": 0.9862, "francio": 0.0138}},
	{"codice": "R-COS-711", "aiuta": "francio", "modo": "trasformazione", "dove": "sole", "tocca": ["radio"],
		"parti": {"radio": 0.99994}},
	{"codice": "R-COS-712", "aiuta": "radio", "modo": "trasformazione", "dove": "sole", "tocca": ["radon"]},
	{"codice": "R-COS-713", "aiuta": "radon", "modo": "trasformazione", "dove": "sole", "tocca": ["polonio"]},
	{"codice": "R-COS-714", "aiuta": "astato", "modo": "trasformazione", "dove": "sole", "tocca": ["bismuto"]},
	{"codice": "R-COS-715", "aiuta": "polonio", "modo": "trasformazione", "dove": "sole", "tocca": ["piombo"],
		"parti": {"piombo": 1.0 - (0.0002 + 0.0000023)}},
	{"codice": "R-COS-716", "aiuta": "promezio", "modo": "trasformazione", "dove": "sole", "tocca": ["samario"]},
	{"codice": "R-COS-992", "aiuta": "uranio", "modo": "trasformazione", "dove": "sole", "tocca": ["promezio"],
		"parti": {"promezio": 5.45e-7}},
	{"codice": "R-COS-993", "aiuta": "torio", "modo": "trasformazione", "dove": "sole", "tocca": ["protoattinio"],
		"solo_da": "uranio"},
	{"codice": "R-COS-994", "aiuta": "francio", "modo": "trasformazione", "dove": "sole", "tocca": ["astato"],
		"parti": {"astato": 0.00006}},
	{"codice": "R-COS-995", "aiuta": "polonio", "modo": "trasformazione", "dove": "sole", "tocca": ["astato"],
		"parti": {"astato": 0.0002 + 0.0000023}},
]

## Il filo della riga del neon, per unita di ferro della run (R-COS-538): le masse espulse da una stella di 25
## masse solari a [Fe/H] = -1 (Limongi e Chieffi 2018, tabella 30), senza rotazione, e con la rotazione a
## 150 km/s quando la stella ha il nodo Rotazione. Per lo zinco solo la parte del processo s debole: lo
## zinco dell'esplosione arriva gia al reset (R-COS-136). Numeri del simulatore, PARAMETRI['tavola']['filo_del_neon'].
const FILO_DEL_NEON := {
	"senza_rotazione": {"stronzio": 1.66e-5, "rame": 7.57e-4, "zinco": 1.27e-3 - 8.1e-4, "gallio": 9.8e-5,
		"germanio": 2.91e-4, "arsenico": 1.98e-5, "rubidio": 8.82e-6},
	"con_rotazione": {"stronzio": 6.57e-4, "rame": 1.28e-3, "zinco": 2.91e-3 - 8.1e-4, "gallio": 4.15e-4,
		"germanio": 1.42e-3, "arsenico": 1.23e-4, "rubidio": 1.73e-4},
}

## Le porte dei picchi (R-COS-151, R-COS-152): alla tappa del picco si aprono gli elementi che stanno dopo di
## lui sulla strada dei neutroni, e la cattura lenta comincia a darli (A-COS-096).
const PORTE := [
	{"picco": "zirconio", "tappa": 1, "apre": ["niobio", "molibdeno", "rutenio"]},
	{"picco": "zirconio", "tappa": 2, "apre": ["palladio", "cadmio", "stagno"]},
	{"picco": "bario", "tappa": 1, "apre": ["lantanio", "cerio", "praseodimio", "neodimio"]},
	{"picco": "bario", "tappa": 2, "apre": ["itterbio", "afnio", "tantalio", "tungsteno"]},
	{"picco": "bario", "tappa": 3, "apre": ["mercurio", "tallio"]},
	{"picco": "piombo", "tappa": 1, "apre": ["bismuto"]},
]


## Il moltiplicatore di una riga con l'elemento che aiuta a questo livello.
static func moltiplicatore(livello: int) -> float:
	if livello <= 0:
		return 1.0
	return minf(1.0 + FORZA * livello, TETTO)


## Il moltiplicatore della riga con questi livelli, senza le sue condizioni (la porta, l'album): una riga alla
## tappa k conta i livelli dalla tappa, e alla tappa vale 1 + forza.
static func moltiplicatore_della_riga(riga: Dictionary, livelli: Dictionary) -> float:
	var livello := int(livelli.get(riga["aiuta"], 0))
	var tappa := int(riga.get("tappa", 0))
	if tappa > 0:
		var inizio := tappa * LIVELLI_PER_TAPPA
		livello = livello - inizio + 1 if livello >= inizio else 0
	return moltiplicatore(livello)


## La riga che parte da questo elemento con questo codice, o la prima dell'elemento; un dizionario vuoto se non c'e.
static func riga_di(elemento: String, codice: String = "") -> Dictionary:
	for riga in RIGHE:
		if riga["aiuta"] == elemento and (codice == "" or riga["codice"] == codice):
			return riga
	return {}


## L'elemento che con una riga di Trasformazione del capitolo 3, sulla cattura lenta o sul filo del neon, da questo
## elemento (il rutenio da il rodio...); "" se nessuna riga lo da.
static func chi_lo_trasforma(elemento: String) -> String:
	for riga in RIGHE:
		if riga["modo"] == "trasformazione" and riga["dove"] in ["cattura_lenta", "filo_del_neon"] and elemento in riga["tocca"]:
			return riga["aiuta"]
	return ""


## Vero se la riga con questo codice agisce nel prototipo.
static func nel_prototipo(codice: String) -> bool:
	for riga in RIGHE:
		if riga["codice"] == codice:
			return true
	return false


## Gli elementi di cui servono i livelli: quelli che aiutano e i picchi delle porte.
static func elementi_da_leggere() -> Array:
	var elementi := []
	for riga in RIGHE:
		if not riga["aiuta"] in elementi:
			elementi.append(riga["aiuta"])
	for porta in PORTE:
		if not porta["picco"] in elementi:
			elementi.append(porta["picco"])
	return elementi


## Le porte aperte con questi livelli: la tappa k del picco, cioe il livello k x 5.
static func porte_aperte(livelli: Dictionary) -> Array:
	return PORTE.filter(func(p): return int(livelli.get(p["picco"], 0)) >= int(p["tappa"]) * LIVELLI_PER_TAPPA)


static func porta_aperta(livelli: Dictionary, picco: String, tappa: int) -> bool:
	return int(livelli.get(picco, 0)) >= tappa * LIVELLI_PER_TAPPA


## Gli effetti delle righe con questi livelli ({elemento: livello}). "nella_tavola" sono gli elementi gia
## nella Tavola (per la riga del neon, lo stronzio); "rotazione" dice se la stella ha il nodo Rotazione, che
## sceglie il filo del neon. Restituisce:
## - "righe": {codice: moltiplicatore} di ogni riga, con le sue condizioni;
## - "quota_nella_run": {elemento: moltiplicatore} della sua quantita nelle fusioni, in ogni classe;
## - "quota_nella_run_intermedia": lo stesso, in piu, solo nella stella di massa intermedia;
## - "trasformazioni_intermedia": [[chi aiuta, elemento, moltiplicatore]] dentro l'intermedia (fluoro -> neon);
## - "quota_al_reset", "trasformazioni_al_reset": l'esplosione della stella massiccia;
## - "cattura_lenta": {"semi", "neutroni", "quota": {elemento: moltiplicatore}, "aperti": [elementi]};
## - "filo": il moltiplicatore della riga del neon (1 se spenta), "quota_filo", "rotazione";
## - "quota_tecnezio": il moltiplicatore del tecnezio della nebulosa;
## - "quota_ia": {elemento: moltiplicatore} del suo rapporto con il ferro nella supernova di tipo Ia del banco;
## - "trasformazioni_filo": [[chi aiuta, elemento, moltiplicatore]] sul filo del neon (dal capitolo 3);
## - "porte": le porte aperte;
## - "disco": {"polvere", "zona_calda", "col_gas"}, i moltiplicatori delle righe del disco del capitolo 5;
## - "trasformazioni_sole": [[chi aiuta, elemento, moltiplicatore]] delle righe della run del Sole (pagina_fissa.gd).
## "kilonove" sono le kilonove fatte al banco: una riga "dalla kilonova N" resta spenta prima della kilonova N (le
## righe del capitolo 3, come il simulatore). Le trasformazioni sulla cattura lenta stanno in "cattura_lenta".
static func effetti(livelli: Dictionary, nella_tavola: Array = [], rotazione: bool = false, kilonove: int = 0) -> Dictionary:
	var righe := {}
	var quota_nella_run := {}
	var quota_intermedia := {}
	var trasformazioni_intermedia := []
	var quota_al_reset := {}
	var trasformazioni := []
	var trasformazioni_cl := []
	var trasformazioni_filo := []
	var semi := 1.0
	var neutroni := 1.0
	var quota_cl := {}
	var quota_filo := {}
	var quota_tecnezio := 1.0
	var quota_ia := {}
	var filo := 1.0
	var disco := {"polvere": 1.0, "zona_calda": 1.0, "col_gas": 1.0}
	var trasformazioni_sole := []
	var porte := porte_aperte(livelli)
	for riga in RIGHE:
		var m := moltiplicatore_della_riga(riga, livelli)
		if riga.has("porta") and not porta_aperta(livelli, riga["porta"][0], int(riga["porta"][1])):
			m = 1.0
		if riga.has("serve_nell_album") and not riga["serve_nell_album"] in nella_tavola:
			m = 1.0
		if riga.has("kilonova") and kilonove < int(riga["kilonova"]):
			m = 1.0
		righe[riga["codice"]] = m
		if m == 1.0:
			continue
		if riga["modo"] == "filo":
			filo = m
			continue
		for elemento in riga["tocca"]:
			match [riga["modo"], riga["dove"]]:
				["quota", "run"]:
					quota_nella_run[elemento] = quota_nella_run.get(elemento, 1.0) + m - 1.0
				["quota", "run_intermedia"]:
					quota_intermedia[elemento] = quota_intermedia.get(elemento, 1.0) + m - 1.0
				["trasformazione", "run_intermedia"]:
					trasformazioni_intermedia.append([riga["aiuta"], elemento, m])
				["quota", "reset"]:
					quota_al_reset[elemento] = quota_al_reset.get(elemento, 1.0) + m - 1.0
				["trasformazione", "reset"]:
					trasformazioni.append([riga["aiuta"], elemento, m])
				["sorgente", "disco"]:
					disco[elemento] += m - 1.0
				["sorgente", "cattura_lenta"]:
					if elemento == "semi":
						semi += m - 1.0
					else:
						neutroni += m - 1.0
				["quota", "cattura_lenta"]:
					quota_cl[elemento] = quota_cl.get(elemento, 1.0) + m - 1.0
				["trasformazione", "cattura_lenta"]:
					trasformazioni_cl.append([riga["aiuta"], elemento, m])
				["trasformazione", "filo_del_neon"]:
					trasformazioni_filo.append([riga["aiuta"], elemento, m])
				["quota", "filo_del_neon"]:
					quota_filo[elemento] = quota_filo.get(elemento, 1.0) + m - 1.0
				["quota", "tecnezio"]:
					quota_tecnezio += m - 1.0
				["quota", "ia"]:
					quota_ia[elemento] = quota_ia.get(elemento, 1.0) + m - 1.0
				["trasformazione", "sole"]:
					# Una riga che si divide da la sua parte (R-COS-717); chi aiuta e "torio<uranio" per la riga che
					# agisce solo sul torio venuto dall'uranio (R-COS-993), come chi_aiuta del simulatore.
					var parte: float = float(riga.get("parti", {}).get(elemento, 1.0))
					trasformazioni_sole.append([chi_aiuta(riga), elemento, 1.0 + (m - 1.0) * parte])
	var aperti := []
	for porta in porte:
		for elemento in porta["apre"]:
			if CatturaLenta.DOPO_LE_PORTE.has(elemento) and not elemento in aperti:
				aperti.append(elemento)
	return {"righe": righe, "quota_nella_run": quota_nella_run, "quota_nella_run_intermedia": quota_intermedia,
		"trasformazioni_intermedia": trasformazioni_intermedia,
		"quota_al_reset": quota_al_reset, "trasformazioni_al_reset": trasformazioni,
		"cattura_lenta": {"semi": semi, "neutroni": neutroni, "quota": quota_cl, "aperti": aperti,
			"trasformazioni": trasformazioni_cl},
		"filo": filo, "quota_filo": quota_filo, "rotazione": rotazione, "trasformazioni_filo": trasformazioni_filo,
		"quota_tecnezio": quota_tecnezio, "quota_ia": quota_ia, "porte": porte, "disco": disco,
		"trasformazioni_sole": trasformazioni_sole}


## Chi aiuta, in una riga della run del Sole: l'elemento, o "elemento<da" per una riga che agisce solo su cio che le
## righe di "da" danno all'elemento (R-COS-993: "torio<uranio").
static func chi_aiuta(riga: Dictionary) -> String:
	return riga["aiuta"] + "<" + riga["solo_da"] if riga.has("solo_da") else riga["aiuta"]


## Il filo del neon per unita di ferro, con il moltiplicatore della riga e le quote delle righe sul filo:
## {elemento: quanto per unita di ferro}. Vuoto con la riga spenta.
static func filo_per_ferro(effetti_tavola: Dictionary) -> Dictionary:
	var m: float = effetti_tavola.get("filo", 1.0)
	if m == 1.0:
		return {}
	var rapporti: Dictionary = FILO_DEL_NEON["con_rotazione" if effetti_tavola.get("rotazione", false) else "senza_rotazione"]
	var quota: Dictionary = effetti_tavola.get("quota_filo", {})
	var filo := {}
	for elemento in rapporti:
		filo[elemento] = rapporti[elemento] * m * quota.get(elemento, 1.0)
	# Dal capitolo 3 una parte dell'arsenico del filo diventa selenio (R-COS-459), il selenio bromo e il bromo cripto
	# (R-COS-681, R-COS-682): in fila, come nel simulatore (R-COS-719).
	var dalle_righe := trasformazioni_in_fila(filo, effetti_tavola.get("trasformazioni_filo", []), quota)
	for elemento in dalle_righe:
		filo[elemento] = filo.get(elemento, 0.0) + dalle_righe[elemento]
	return filo


## Le trasformazioni di un posto (la cattura lenta, il filo del neon) in fila, per numero di protoni crescente
## (R-COS-719), come Modello.trasformazioni_in_fila del simulatore. "nel_posto": {elemento: quanto ne esce di suo, con
## le sue quote}; "trasformazioni": [[chi aiuta, elemento aiutato, moltiplicatore]]; "quota": {elemento: moltiplicatore
## delle righe di quota su di lui}. L'elemento che una riga da conta come elemento del posto per le righe dopo (il
## samario della riga del neodimio diventa europio, e cosi via), e una riga di quota sull'elemento aiutato alza anche
## cio che le righe prima gli danno (l'antimonio sul tellurio). Restituisce {elemento: quanto ne danno le righe}, gia
## con le quote. I conti sono lineari: valgono sulle quantita e sulle quantita al secondo.
static func trasformazioni_in_fila(nel_posto: Dictionary, trasformazioni: Array, quota: Dictionary) -> Dictionary:
	if trasformazioni.is_empty():
		return {}
	var coinvolti := []
	for t in trasformazioni:
		for e in [t[0], t[1]]:
			if not e in coinvolti:
				coinvolti.append(e)
	coinvolti.sort_custom(func(a, b): return _protoni(a) < _protoni(b))
	var grezzi := {}
	var dati := {}
	for x in coinvolti:
		if grezzi.has(x):
			dati[x] = grezzi[x] * float(quota.get(x, 1.0))
		var quanto: float = float(nel_posto.get(x, 0.0)) + float(dati.get(x, 0.0))
		for t in trasformazioni:
			if t[0] == x:
				grezzi[t[1]] = float(grezzi.get(t[1], 0.0)) + quanto * (float(t[2]) - 1.0)
	return dati


## Il numero di protoni di un elemento della fila della Tavola.
static func _protoni(elemento: String) -> int:
	for c in DatiDellaTavola.FILA:
		if c["elemento"] == elemento:
			return int(c["protoni"])
	return 0

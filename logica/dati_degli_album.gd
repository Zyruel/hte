class_name DatiDegliAlbum
extends RefCounted
## I dati dei sette album del Cosmo, fin dove serve al prototipo dei capitoli 1 e 2. Solo dati: i conti
## li fa album.gd. Vengono da docs/cosmo/01-design.md (sezione Album), da
## docs/cosmo/01-design-album-altri.md (Isotopi, Destini stellari) e dai PARAMETRI['album'] e
## PARAMETRI['offline'] di tools/cosmo_multirun.py, letti il 2026-11-22.

## I sette album (R-COS-517), nell'ordine della schermata. "si_apre" dice che cosa apre un album
## chiuso (R-COS-755); Elementi porta alla Tavola (R-GEN-058).
## "breve" e cio che apre l'album, detto in breve per la riga chiusa dell'elenco (R-COS-843).
const ALBUM := [
	{"nome": "Elementi", "breve": "fine del prologo", "si_apre": "Alla fine del prologo"},
	{"nome": "Isotopi", "breve": "fine del prologo", "si_apre": "Alla fine del prologo, con le sue prime voci"},
	{"nome": "Destini stellari", "breve": "prima voce", "si_apre": "Con la sua prima voce: il Grumo di gas in caduta o la prima supernova"},
	{"nome": "Galassia", "breve": "capitolo 4", "si_apre": "Con il capitolo 4"},
	{"nome": "Pianeti", "breve": "capitolo 5", "si_apre": "Con il capitolo 5"},
	{"nome": "Sistema Solare", "breve": "run del Sole", "si_apre": "Con l'accensione della run del Sole"},
	{"nome": "Ragnatela cosmica", "breve": "capitolo 7", "si_apre": "Con il capitolo 7"},
]

## Lo strato 2 delle voci (i nomi dei campi di ogni album e i valori di ogni voce) sta in dati_dello_strato_2.gd
## (DatiDelloStrato2), diviso da qui prima del Sistema Solare (A-COS-195).

## Il bonus di ogni album, in una riga per la scheda (R-GEN-313).
const BONUS := {
	"Isotopi": "Bonus dell'album: ogni strato aperto alza il guadagno offline.",
	"Destini stellari": "Bonus dell'album: ogni strato aperto fa crescere più in fretta l'accrescimento, dalla run dopo.",
	"Galassia": "Bonus dell'album: ogni strato aperto trattiene più metalli, e il reset dà più metallicità, dal reset dopo.",
	"Pianeti": "Bonus dell'album: ogni strato aperto pesa di più il ferro, l'ossigeno, il silicio e il magnesio prodotti, anche quelli di prima, e nella Tavola possono salire di livello.",
	# Il bonus dell'album Sistema Solare porta verso la Vita, e il suo valore si definisce con quel mondo (R-COS-329).
	"Sistema Solare": "Bonus dell'album: porta verso la Vita, il mondo dopo il Cosmo, che nel gioco arriva più avanti.",
	"Ragnatela cosmica": "Bonus dell'album: ogni strato aperto fa pesare di più ogni stella nel censimento galattico, e sulla mappa scorre più materia, dalla run dopo.",
}

## Le voci dei due album che il capitolo 1 apre, con la loro via. Il tipo di via dice come il
## prototipo da le copie:
##   "prologo":  una copia alla fine del prologo, cioe alla partenza (R-COS-002);
##   "elemento": una copia a ogni run che produce l'elemento, alla prima produzione (R-GEN-240);
##   "reset":    una copia a ogni supernova (R-COS-006, R-COS-028, R-COS-029);
##   "rara":     al reset, con la probabilita di partenza e il passo della garanzia (R-GEN-170); il passo non e
##               scritto nella voce, lo calcola Album.passo_della_garanzia dalla partenza (TENTATIVI_DELLA_CERTEZZA);
##   "condizione": al reset della sua classe, se la run ha la sua condizione, che decide la partita: le voci
##               dell'intermedia (la nana bianca secondo quanto e cresciuto il nucleo, R-COS-253; il tecnezio-99 se la
##               cattura lenta e partita, R-COS-258). "istruzione" e la sua istruzione esplicita, "arrivo" come e
##               arrivata;
##   "produzione": durante la run, la prima volta che parte una produzione che decide la partita, una copia a run
##               (R-GEN-240): il carbonio-13, quando la cattura lenta comincia a produrre (R-COS-016, A-COS-163);
##               l'azoto-14 quando l'azoto della run di intermedia arriva a SOGLIA_DELL_AZOTO_14 (R-COS-015);
##   "traguardo": la nana rossa, alla soglia della metallicita totale del Raffreddamento del gas (R-COS-033);
##   "innesco_mancato": la nana bruna, a ogni prova della nube troppo piccola (R-COS-224);
##   "non_esiste": la nana nera, che non esiste ancora (R-COS-039): resta una sagoma, con il suo indizio;
##   "banco": a ogni ricetta del banco (banco.gd): la Supernova di tipo Ia, la Kilonova, e dalla quinta kilonova il
##           plutonio-244 (R-COS-043, R-COS-044, R-COS-013);
##   "nova": a ogni nova della nana bianca al posto "compagno" (compagno.gd): la Nova, e il berillio-7 o il sodio-22
##           secondo la nana bianca (R-COS-012, R-COS-014, R-COS-042), una copia a nova;
##   "disco": al reset di una run con il disco del capitolo 5 (capitolo_5.gd): i pianeti che il disco fa nascere, e
##            quelli attorno a due stelle e a una pulsar con un resto al posto compagno (R-COS-596, R-COS-283);
##   "disco_raro": al reset di una run con un pianeta del disco, rara per caso con la garanzia come la via "rara"
##            (R-COS-600, R-COS-601).
##   "sole":   nella run del Sole del capitolo 6 (run_del_sole.gd, capitolo_6.gd), una copia sola quando il corpo e
##            fatto, o all'accensione, alla Luna, al completamento (R-COS-609, R-COS-612, R-COS-613, R-COS-430).
## "anche_dalla_molto_massiccia": le voci della supernova arrivano anche dal reset della stella molto massiccia,
## che esplode in una supernova debole, tranne quando arriva il Collasso diretto (A-COS-162).
## "classe" dice la classe stellare il cui reset da la voce "reset" o "rara" (la massiccia se manca): il
## buco nero e il collasso diretto vengono dalla stella molto massiccia (R-COS-037, R-COS-038), come nel
## simulatore (PARAMETRI['album'], 'al_reset' e 'rare').
##   "evento":   dagli eventi a schermo (eventi.gd): la voce dell'evento riceve una copia a ogni tocco
##               (R-GEN-191); le voci con "partenza" e "passo" sono rare per caso, e un tocco del Raggio
##               cosmico ne prova una sola, con la garanzia (R-COS-349).
## "elemento_della_tavola" lega l'isotopo alla casella del suo elemento (R-GEN-060).
## "indizio" e l'indizio scientifico della sagoma (R-GEN-159) delle voci che non hanno ancora i loro testi in
## testi_degli_album.gd: il campo "Perche e interessante" della tabella della voce, o per la Pulsar la sua rarita;
## dove i documenti non hanno un testo manca (A-COS-180). Le voci con i testi hanno l'indizio la (R-GEN-384).
## "venti": l'Alluminio-26 ha anche la via dei venti della stella massiccia, con il nodo Venti stellari
## (R-COS-641): un tentativo all'avviso di fine vita, con la stessa garanzia della supernova (R-GEN-308).
## I nomi sono quelli dei documenti: i nomi descrittivi delle voci non sono ancora scelti (R-GEN-150).
## La soglia dell'azoto-14 (R-COS-015): l'azoto della run di riferimento dell'intermedia alla chiusura.
const SOGLIA_DELL_AZOTO_14 := 21.5

const VOCI := [
	{"nome": "Deuterio", "album": "Isotopi", "capitolo": 0, "via": "prologo", "codice": "R-COS-002", "elemento_della_tavola": "idrogeno"},
	{"nome": "Elio-3", "album": "Isotopi", "capitolo": 0, "via": "prologo", "codice": "R-COS-002", "elemento_della_tavola": "elio"},
	{"nome": "Elio-4", "album": "Isotopi", "capitolo": 0, "via": "prologo", "codice": "R-COS-002", "elemento_della_tavola": "elio"},
	{"nome": "Litio-7", "album": "Isotopi", "capitolo": 0, "via": "prologo", "codice": "R-COS-002", "elemento_della_tavola": "litio"},
	{"nome": "Carbonio-12", "album": "Isotopi", "capitolo": 1, "via": "elemento", "elemento": "carbonio", "codice": "R-COS-003", "elemento_della_tavola": "carbonio"},
	{"nome": "Berillio-8", "album": "Isotopi", "capitolo": 1, "via": "evento", "evento": "Berillio-8", "codice": "R-COS-004", "elemento_della_tavola": "berillio"},
	{"nome": "Neon-20", "album": "Isotopi", "capitolo": 1, "via": "elemento", "elemento": "neon", "codice": "R-COS-005", "elemento_della_tavola": "neon"},
	{"nome": "Magnesio-24", "album": "Isotopi", "capitolo": 1, "via": "elemento", "elemento": "magnesio", "codice": "R-COS-005", "elemento_della_tavola": "magnesio"},
	{"nome": "Silicio-28", "album": "Isotopi", "capitolo": 1, "via": "elemento", "elemento": "silicio", "codice": "R-COS-005", "elemento_della_tavola": "silicio"},
	{"nome": "Zolfo-32", "album": "Isotopi", "capitolo": 1, "via": "elemento", "elemento": "zolfo", "codice": "R-COS-005", "elemento_della_tavola": "zolfo"},
	{"nome": "Nichel-56", "album": "Isotopi", "capitolo": 1, "via": "reset", "anche_dalla_molto_massiccia": true, "codice": "R-COS-006", "elemento_della_tavola": "nichel"},
	{"nome": "Cobalto-56", "album": "Isotopi", "capitolo": 1, "via": "reset", "anche_dalla_molto_massiccia": true, "codice": "R-COS-006", "elemento_della_tavola": "cobalto"},
	{"nome": "Ferro-56", "album": "Isotopi", "capitolo": 1, "via": "reset", "anche_dalla_molto_massiccia": true, "codice": "R-COS-006", "elemento_della_tavola": "ferro"},
	{"nome": "Titanio-44", "album": "Isotopi", "capitolo": 1, "via": "rara", "partenza": 0.05, "codice": "R-COS-007", "elemento_della_tavola": "titanio"},
	{"nome": "Alluminio-26", "album": "Isotopi", "capitolo": 1, "via": "rara", "partenza": 0.05, "codice": "R-COS-008", "elemento_della_tavola": "alluminio", "venti": true, "codice_venti": "R-COS-641"},
	{"nome": "Ferro-60", "album": "Isotopi", "capitolo": 1, "via": "rara", "partenza": 0.05, "codice": "R-COS-009", "elemento_della_tavola": "ferro"},
	{"nome": "Litio-6", "album": "Isotopi", "capitolo": 1, "via": "evento", "evento": "Raggio cosmico", "partenza": 0.05, "passo": 0.05, "codice": "R-COS-010", "elemento_della_tavola": "litio"},
	{"nome": "Berillio-9", "album": "Isotopi", "capitolo": 1, "via": "evento", "evento": "Raggio cosmico", "partenza": 0.05, "passo": 0.05, "codice": "R-COS-010", "elemento_della_tavola": "berillio"},
	{"nome": "Boro-10", "album": "Isotopi", "capitolo": 1, "via": "evento", "evento": "Raggio cosmico", "partenza": 0.05, "passo": 0.05, "codice": "R-COS-010", "elemento_della_tavola": "boro"},
	{"nome": "Boro-11", "album": "Isotopi", "capitolo": 1, "via": "evento", "evento": "Raggio cosmico", "partenza": 0.05, "passo": 0.05, "codice": "R-COS-010", "elemento_della_tavola": "boro"},
	{"nome": "Raggio cosmico", "album": "Isotopi", "capitolo": 1, "via": "evento", "evento": "Raggio cosmico", "codice": "R-COS-642"},
	{"nome": "Resto di supernova", "album": "Destini stellari", "capitolo": 1, "via": "reset", "anche_dalla_molto_massiccia": true, "codice": "R-COS-028"},
	{"nome": "Stella di neutroni", "album": "Destini stellari", "capitolo": 1, "via": "reset", "codice": "R-COS-029"},
	{"nome": "Pulsar", "album": "Destini stellari", "capitolo": 1, "via": "rara", "partenza": 0.24, "codice": "R-COS-030"},
	{"nome": "Magnetar", "album": "Destini stellari", "capitolo": 1, "via": "rara", "partenza": 0.40, "codice": "R-COS-031"},
	{"nome": "Grumo di gas in caduta", "album": "Destini stellari", "capitolo": 1, "via": "evento", "evento": "Grumo di gas in caduta", "codice": "R-COS-643"},
	# Il capitolo 2 (prompt 75): ogni voce ha la sua via dalla 2.2.2.
	{"nome": "Tecnezio-99", "album": "Isotopi", "capitolo": 2, "via": "condizione", "classe": "intermedia", "codice": "R-COS-011", "elemento_della_tavola": "tecnezio",
		"istruzione": "Arriva quando la stella di massa intermedia perde gli strati esterni, se la cattura lenta di neutroni è partita.",
		"arrivo": "Ottenuta con la nebulosa planetaria di una stella di massa intermedia la cui cattura lenta era partita."},
	# L'azoto-14: il traguardo e l'azoto prodotto in una run di intermedia, alla soglia dell'azoto della run di
	# riferimento, la prima senza albero chiusa al 7,5% (R-COS-529): 0,002 x 10.750 = 21,5. Una copia a run, quando
	# l'azoto ci arriva, nella fase dei pulsi dopo l'avviso, come dicono i dati (scelta di design del 2026-11-23, R-COS-877).
	{"nome": "Azoto-14", "album": "Isotopi", "capitolo": 2, "via": "produzione", "classe": "intermedia", "codice": "R-COS-015", "elemento_della_tavola": "azoto",
		"istruzione": "Arriva quando una stella di massa intermedia, dopo l'avviso, ha prodotto tanto azoto quanto alla chiusura della sua prima run.",
		"arrivo": "Ottenuta con l'azoto di una stella di massa intermedia, dopo l'avviso, una copia a run."},
	{"nome": "Carbonio-13", "album": "Isotopi", "capitolo": 2, "via": "produzione", "classe": "intermedia", "codice": "R-COS-016", "elemento_della_tavola": "carbonio",
		"istruzione": "Arriva quando la cattura lenta di neutroni della stella di massa intermedia comincia a produrre.",
		"arrivo": "Ottenuta quando la cattura lenta di una stella di massa intermedia comincia a produrre, una copia a run."},
	# Il Neon-22 arriva al reset delle stelle massiccia e molto massiccia con la riga del neon accesa (R-COS-017), come
	# nel simulatore: una copia a run (R-COS-878).
	{"nome": "Neon-22", "album": "Isotopi", "capitolo": 2, "via": "condizione", "classi": ["massiccia", "molto_massiccia"], "codice": "R-COS-017", "elemento_della_tavola": "neon",
		"istruzione": "Arriva con la supernova della stella massiccia quando la riga del neon è accesa: il neon allo strato 2 e lo stronzio nella Tavola.",
		"arrivo": "Ottenuta con la supernova di una stella massiccia con la riga del neon accesa, una copia a run."},
	# La nana bruna: l'innesco mancato della nube troppo piccola (R-COS-224, R-COS-032).
	{"nome": "Nana bruna", "album": "Destini stellari", "capitolo": 2, "via": "innesco_mancato", "codice": "R-COS-032",
		"istruzione": "In Scegli la stella prova la nube troppo piccola: la fusione dell'idrogeno non parte.",
		"arrivo": "Ottenuta con l'innesco mancato di una nube troppo piccola, una copia a prova."},
	# La nana rossa: il traguardo della soglia del Raffreddamento del gas (R-COS-033); poi copie dal Brillamento.
	{"nome": "Nana rossa", "album": "Destini stellari", "capitolo": 2, "via": "traguardo", "codice": "R-COS-033",
		"istruzione": "Arriva quando la metallicità totale raggiunge la soglia del raffreddamento del gas.",
		"arrivo": "Ottenuta con il raffreddamento del gas, alla soglia della metallicità totale; poi una copia a ogni Brillamento di nana rossa toccato, o raccolto con il nodo Brillamenti raccolti."},
	{"nome": "Nana bianca di carbonio e ossigeno", "album": "Destini stellari", "capitolo": 2, "via": "condizione", "classe": "intermedia", "codice": "R-COS-034",
		"istruzione": "Arriva quando la stella di massa intermedia perde gli strati esterni.",
		"arrivo": "Ottenuta con la nebulosa planetaria di una stella di massa intermedia."},
	# Rara per condizione (R-COS-253): la sagoma dice da che cosa dipende, non la soglia (scelta di design del
	# 2026-11-23, prompt 75).
	{"nome": "Nana bianca di ossigeno, neon e magnesio", "album": "Destini stellari", "capitolo": 2, "via": "condizione", "classe": "intermedia", "codice": "R-COS-035",
		"istruzione": "Arriva quando la stella di massa intermedia perde gli strati esterni dopo che il nucleo è cresciuto molto: aspetta, prima del reset.",
		"arrivo": "Ottenuta con la nebulosa planetaria di una stella di massa intermedia il cui nucleo era cresciuto molto."},
	{"nome": "Nebulosa planetaria", "album": "Destini stellari", "capitolo": 2, "via": "reset", "classe": "intermedia", "codice": "R-COS-036"},
	{"nome": "Buco nero stellare", "album": "Destini stellari", "capitolo": 2, "via": "reset", "classe": "molto_massiccia", "codice": "R-COS-037"},
	{"nome": "Collasso diretto, senza supernova", "album": "Destini stellari", "capitolo": 2, "via": "rara", "classe": "molto_massiccia", "partenza": 0.45, "codice": "R-COS-038"},
	# La nana nera arriva con l'orologio delle decadi cosmiche, alla decade 17: fino ad allora la casella dice che
	# non esiste ancora (R-COS-039).
	{"nome": "Nana nera", "album": "Destini stellari", "capitolo": 2, "via": "non_esiste", "codice": "R-COS-039"},
	# La voce dell'evento (R-GEN-191), rara per caso come Berillio-8: un lampo breve che si allunga (R-COS-644).
	{"nome": "Brillamento di nana rossa", "album": "Destini stellari", "capitolo": 2, "via": "evento", "evento": "Brillamento di nana rossa", "codice": "R-COS-644"},
	# Il capitolo 3 (prompt 78, sessione A): le voci della nova, una copia a ogni nova (R-COS-042, R-COS-564), con il
	# berillio-7 della nana bianca di carbonio e ossigeno e il sodio-22 di quella di ossigeno, neon e magnesio
	# (R-COS-012, R-COS-014, R-COS-270, R-COS-273). Le altre voci del capitolo arrivano con le sessioni B, C e D.
	{"nome": "Berillio-7", "album": "Isotopi", "capitolo": 3, "via": "nova", "codice": "R-COS-012", "elemento_della_tavola": "berillio",
		"istruzione": "Arriva con ogni nova di una nana bianca di carbonio e ossigeno al posto del compagno: scegline una in Scegli la stella.",
		"arrivo": "Ottenuta con le novae di una nana bianca di carbonio e ossigeno al posto del compagno, una copia a nova."},
	{"nome": "Sodio-22", "album": "Isotopi", "capitolo": 3, "via": "nova", "codice": "R-COS-014", "elemento_della_tavola": "sodio",
		"istruzione": "Arriva con ogni nova di una nana bianca di ossigeno, neon e magnesio al posto del compagno: scegline una in Scegli la stella.",
		"arrivo": "Ottenuta con le novae di una nana bianca di ossigeno, neon e magnesio al posto del compagno, una copia a nova."},
	{"nome": "Nova", "album": "Destini stellari", "capitolo": 3, "via": "nova", "codice": "R-COS-042",
		"istruzione": "Metti una nana bianca al posto del compagno, in Scegli la stella: prende idrogeno dalla stella e si riaccende.",
		"arrivo": "Ottenuta con le novae di una nana bianca al posto del compagno, una copia a nova."},
	# Il banco delle ricette (prompt 78, sessione B): una copia a ogni ricetta (R-COS-043, R-COS-044); il plutonio-244
	# a ogni kilonova dalla quinta, quella che da oro, torio e uranio (R-COS-013, R-COS-270).
	{"nome": "Supernova di tipo Ia", "album": "Destini stellari", "capitolo": 3, "via": "banco", "codice": "R-COS-043",
		"istruzione": "Al banco, con due nane bianche, dalla metallicità totale 80: il bottone Banco sta in alto a sinistra della stella.",
		"arrivo": "Ottenuta al banco, con due nane bianche, una copia a ricetta."},
	{"nome": "Kilonova", "album": "Destini stellari", "capitolo": 3, "via": "banco", "codice": "R-COS-044",
		"istruzione": "Al banco, con due stelle di neutroni: il bottone Banco sta in alto a sinistra della stella.",
		"arrivo": "Ottenuta al banco, con due stelle di neutroni, una copia a ricetta."},
	{"nome": "Plutonio-244", "album": "Isotopi", "capitolo": 3, "via": "banco", "codice": "R-COS-013", "elemento_della_tavola": "plutonio",
		"istruzione": "Arriva con la quinta kilonova al banco, quella che dà oro, torio e uranio; poi con ogni kilonova.",
		"arrivo": "Ottenuta con le kilonove al banco, dalla quinta, una copia a kilonova."},
	# Le coppie e le esplosioni fuori dal banco (prompt 78, sessione C; esplosioni_del_capitolo_3.gd). La binaria a raggi
	# X e rara per condizione: una copia al reset di ogni run di stella molto massiccia con la stella di neutroni al
	# posto "compagno" (R-COS-045, R-COS-262), come nel simulatore. La Supernova magnetorotazionale e rara per caso, al
	# reset della stella massiccia, solo dal capitolo 3 e con il nodo Rotazione comprato ("serve", R-COS-046,
	# R-COS-264, R-COS-545); da anche una copia della Magnetar (R-COS-266). Il Lampo gamma e onda gravitazionale e la
	# voce dell'evento (R-COS-645), rara per caso come Berillio-8.
	{"nome": "Binaria a raggi X", "album": "Destini stellari", "capitolo": 3, "via": "condizione", "classe": "molto_massiccia", "codice": "R-COS-045",
		"istruzione": "Metti una stella di neutroni al posto del compagno, in Scegli la stella, e gioca la stella molto massiccia: le prende gas e brilla nei raggi X.",
		"arrivo": "Ottenuta con una stella di neutroni al posto del compagno in una run di stella molto massiccia, una copia a run."},
	{"nome": "Supernova magnetorotazionale", "album": "Destini stellari", "capitolo": 3, "via": "rara", "partenza": 0.005, "serve": "capitolo_3_e_rotazione", "codice": "R-COS-046"},
	{"nome": "Lampo gamma e onda gravitazionale", "album": "Destini stellari", "capitolo": 3, "via": "evento", "evento": "Lampo gamma e onda gravitazionale", "codice": "R-COS-645"},
	# Il capitolo 4 (sessione 9b-2): le voci delle soglie di metallicita totale (R-COS-277, R-COS-904, R-COS-1307)
	# e quelle del censimento galattico (R-COS-581), con la parte che le da (censimento.gd). Le voci del banco e
	# dell'evento del capitolo 4 sono in fondo (sessione 9b-3).
	{"nome": "Nube molecolare", "album": "Galassia", "capitolo": 4, "codice": "R-COS-048", "via": "soglia",
		"istruzione": "Arriva con l'apertura del capitolo 4.",
		"arrivo": "Ottenuta con l'apertura del capitolo 4; poi una copia a ogni multiplo di 570 di metallicità totale."},
	{"nome": "Stelle di Popolazione III", "album": "Galassia", "capitolo": 4, "codice": "R-COS-049", "via": "soglia",
		"istruzione": "Arriva con l'apertura del capitolo 4.",
		"arrivo": "Ottenuta con l'apertura del capitolo 4; poi una copia a ogni multiplo di 570 di metallicità totale."},
	{"nome": "Stelle di Popolazione II", "album": "Galassia", "capitolo": 4, "codice": "R-COS-403", "via": "soglia",
		"istruzione": "Arriva quando la metallicità totale arriva a 1.057.",
		"arrivo": "Ottenuta alla metallicità totale 1.057; poi una copia a ogni multiplo di 1.057."},
	{"nome": "Stelle di Popolazione I", "album": "Galassia", "capitolo": 4, "codice": "R-COS-404", "via": "soglia",
		"istruzione": "Arriva quando la metallicità totale arriva a 1.960.",
		"arrivo": "Ottenuta alla metallicità totale 1.960; poi una copia a ogni multiplo di 1.960."},
	{"nome": "Disco spesso", "album": "Galassia", "capitolo": 4, "codice": "R-COS-053", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando il Disco del censimento arriva a 50 masse solari: la stella massiccia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 50 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Disco sottile", "album": "Galassia", "capitolo": 4, "codice": "R-COS-053", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando il Disco del censimento arriva a 100 masse solari: la stella massiccia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 100 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Bracci a spirale", "album": "Galassia", "capitolo": 4, "codice": "R-COS-054", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando il Disco del censimento arriva a 150 masse solari: la stella massiccia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 150 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Ammasso aperto", "album": "Galassia", "capitolo": 4, "codice": "R-COS-052", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando il Disco del censimento arriva a 200 masse solari: la stella massiccia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 200 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Barra centrale", "album": "Galassia", "capitolo": 4, "codice": "R-COS-053", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando il Disco del censimento arriva a 250 masse solari: la stella massiccia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 250 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Ammasso globulare", "album": "Galassia", "capitolo": 4, "codice": "R-COS-051", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando la parte Ammassi e alone arriva a 4 masse solari: la stella di massa intermedia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 4 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Prime galassie", "album": "Galassia", "capitolo": 4, "codice": "R-COS-050", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando la parte Ammassi e alone arriva a 8 masse solari: la stella di massa intermedia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 8 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Alone di materia oscura", "album": "Galassia", "capitolo": 4, "codice": "R-COS-056", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando la parte Ammassi e alone arriva a 12 masse solari: la stella di massa intermedia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 12 masse solari; la copia n arriva a n volte questa soglia."},
	{"nome": "Bolle di Fermi", "album": "Galassia", "capitolo": 4, "codice": "R-COS-058", "via": "censimento",
		"istruzione": "Arriva dal censimento galattico, quando il Centro del censimento arriva a 80 masse solari: la stella molto massiccia nutre questa parte con ogni stella che muore.",
		"arrivo": "Ottenuta dal censimento galattico, a 80 masse solari; la copia n arriva a n volte questa soglia."},
	# Le voci del banco e dell'evento del capitolo 4 (sessione 9b-3): il buco nero centrale al banco con i buchi neri
	# stellari (R-COS-057, R-COS-583); la Galassia nana in arrivo, voce dell'evento, rara per caso come Berillio-8
	# (R-COS-646), e la Galassia nana satellite, una copia a ogni tocco (R-COS-059, R-COS-913); la Fusione con una
	# galassia nana e l'Alone stellare al banco, con due galassie nane satellite (R-COS-060, R-COS-055, R-COS-916).
	{"nome": "Alone stellare", "album": "Galassia", "capitolo": 4, "codice": "R-COS-055", "via": "banco",
		"istruzione": "Al banco, con la Fusione con una galassia nana: servono due galassie nane satellite.",
		"arrivo": "Ottenuta al banco con la Fusione con una galassia nana, una copia a ricetta."},
	{"nome": "Buco nero supermassiccio centrale", "album": "Galassia", "capitolo": 4, "codice": "R-COS-057", "via": "banco",
		"istruzione": "Al banco, con 25 copie di buco nero stellare: la stella molto massiccia ne lascia una a ogni run.",
		"arrivo": "Ottenuta al banco con le copie di buco nero stellare, una copia a ricetta."},
	{"nome": "Galassia nana satellite", "album": "Galassia", "capitolo": 4, "codice": "R-COS-059", "via": "evento",
		"evento": "Galassia nana in arrivo"},
	{"nome": "Galassia nana in arrivo", "album": "Galassia", "capitolo": 4, "codice": "R-COS-646", "via": "evento",
		"evento": "Galassia nana in arrivo"},
	{"nome": "Fusione con una galassia nana", "album": "Galassia", "capitolo": 4, "codice": "R-COS-060", "via": "banco",
		"istruzione": "Al banco, con due galassie nane satellite: si prendono toccando la Galassia nana in arrivo.",
		"arrivo": "Ottenuta al banco con due galassie nane satellite, una copia a ricetta."},
	# Il capitolo 5 (sessione 9b-5): il disco protoplanetario all'apertura, poi a n volte la soglia Polvere (R-COS-062,
	# A-COS-101); i pianeti del disco al reset, uno per zona, con il gradino piu alto raggiunto dal nucleo (R-COS-596,
	# capitolo_5.gd e disco.gd); quelli attorno a due stelle e a una pulsar con un resto al posto compagno (R-COS-283);
	# il pianeta di lava e il pianeta errante, rari per caso con la garanzia (R-COS-600, R-COS-601). Dalla sessione 9b-6
	# il disco di detriti, una copia a ogni tocco della Collisione nel disco di detriti (R-COS-063, R-COS-896), e la
	# Collisione, voce dell'evento, rara per caso come Berillio-8 (R-COS-647).
	{"nome": "Disco protoplanetario", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-062", "via": "soglia",
		"istruzione": "Arriva con l'apertura del capitolo 5.",
		"arrivo": "Ottenuta con l'apertura del capitolo 5; poi una copia a ogni multiplo di 1.960 di metallicità totale."},
	{"nome": "Pianeta terrestre", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-064", "via": "disco",
		"istruzione": "Nel disco, il nucleo della zona calda arriva a 1 massa terrestre e si ferma prima di 2: al reset nasce il pianeta.",
		"arrivo": "Ottenuta al reset, con il nucleo della zona calda tra 1 e 2 masse terrestri."},
	{"nome": "Super-Terra", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-065", "via": "disco",
		"istruzione": "Nel disco, il nucleo della zona calda arriva a 2 masse terrestri: al reset nasce il pianeta.",
		"arrivo": "Ottenuta al reset, con il nucleo della zona calda ad almeno 2 masse terrestri."},
	{"nome": "Mini-Nettuno", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-066", "via": "disco",
		"istruzione": "Nel disco, il nucleo della zona fredda arriva a 2 masse terrestri finché c'è il gas, e non arriva a 14,5: al reset nasce il pianeta.",
		"arrivo": "Ottenuta al reset, con il nucleo della zona fredda arrivato a 2 masse terrestri prima della fine del gas."},
	{"nome": "Nettuniano", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-067", "via": "disco",
		"istruzione": "Nel disco, il nucleo della zona fredda arriva a 14,5 masse terrestri finché c'è il gas: al reset nasce il pianeta.",
		"arrivo": "Ottenuta al reset, con il nucleo della zona fredda arrivato a 14,5 masse terrestri prima della fine del gas."},
	{"nome": "Gigante gassoso", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-068", "via": "disco",
		"istruzione": "Nel disco, il nucleo della zona fredda arriva a 95,2 masse terrestri finché c'è il gas, quando ne è già passato più di metà: al reset nasce il pianeta.",
		"arrivo": "Ottenuta al reset, con il nucleo della zona fredda arrivato a 95,2 masse terrestri nella seconda metà del gas."},
	{"nome": "Giove caldo", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-069", "via": "disco",
		"istruzione": "Nel disco, il nucleo della zona fredda arriva a 95,2 masse terrestri presto, prima che passi metà del gas: al reset nasce il pianeta.",
		"arrivo": "Ottenuta al reset, con il nucleo della zona fredda arrivato a 95,2 masse terrestri nella prima metà del gas."},
	{"nome": "Pianeta di lava", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-070", "via": "disco_raro", "partenza": 0.005,
		"istruzione": "Arriva per caso al reset, quando nel disco nasce un pianeta della zona calda."},
	{"nome": "Mondo oceanico", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-071", "via": "disco",
		"istruzione": "Nel disco, il nucleo della zona fredda arriva a 2 masse terrestri solo dopo che il gas è finito: al reset nasce il pianeta.",
		"arrivo": "Ottenuta al reset, con il nucleo della zona fredda arrivato a 2 masse terrestri a gas finito."},
	{"nome": "Pianeta attorno a due stelle", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-072", "via": "disco",
		"istruzione": "Metti un resto al posto del compagno, in Scegli la stella, ma non la Pulsar: al reset ogni run in cui il disco fa nascere un pianeta lo dà.",
		"arrivo": "Ottenuta al reset, con un resto al posto del compagno e un pianeta nato nel disco."},
	{"nome": "Pianeta attorno a una pulsar", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-073", "via": "disco",
		"istruzione": "Metti la Pulsar al posto del compagno, in Scegli la stella: al reset ogni run in cui il disco fa nascere un pianeta lo dà.",
		"arrivo": "Ottenuta al reset, con la Pulsar al posto del compagno e un pianeta nato nel disco."},
	{"nome": "Pianeta errante", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-074", "via": "disco_raro", "partenza": 0.5,
		"istruzione": "Arriva per caso al reset di una run in cui il disco ha fatto nascere almeno un pianeta."},
	{"nome": "Disco di detriti", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-063", "via": "evento",
		"evento": "Collisione nel disco di detriti"},
	{"nome": "Collisione nel disco di detriti", "album": "Pianeti", "capitolo": 5, "codice": "R-COS-647", "via": "evento",
		"evento": "Collisione nel disco di detriti"},
	# Le voci dell'album Sistema Solare della run del Sole (docs/cosmo/01-design-album-altri.md, Sistema Solare;
	# capitolo_6.gd, run_del_sole.gd): 30 delle 33 nel prototipo dalla 2.12.0, sessione 9b-8; le Comete, lo Sciame di
	# meteore e la nube di Oort dalla 2.14.0, sessione 9b-10, dopo Eris come nella tabella dei documenti. Una copia sola:
	# sono oggetti unici (R-COS-430), tranne lo Sciame di meteore, la voce di un evento (R-COS-648).
	{"nome": "Sole", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-076", "via": "sole",
		"istruzione": "Arriva con l'accensione della run del Sole, dopo l'apertura del capitolo 6.",
		"arrivo": "Ottenuta con l'accensione della run del Sole."},
	{"nome": "Mercurio", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-078", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 2 della zona calda, dopo Marte: arriva quando il nucleo della zona cresce di 0,055 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 2 della zona calda."},
	{"nome": "Venere", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-078", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 3 della zona calda, dopo Mercurio: arriva quando il nucleo della zona cresce di 0,815 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 3 della zona calda."},
	{"nome": "Terra", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-078", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 5 della zona calda, dopo Theia: arriva quando il nucleo della zona cresce di 1 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 5 della zona calda."},
	{"nome": "Marte", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-078", "via": "sole",
		"istruzione": "Nella run del Sole è il primo corpo della zona calda: arriva quando il nucleo della zona cresce di 0,107 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il primo corpo della zona calda."},
	{"nome": "Giove", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-077", "via": "sole",
		"istruzione": "Nella run del Sole è il primo corpo della zona fredda: arriva quando il nucleo della zona cresce di 317,8 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il primo corpo della zona fredda."},
	{"nome": "Saturno", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-077", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 2 della zona fredda, dopo Giove: arriva quando il nucleo della zona cresce di 95,2 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 2 della zona fredda."},
	{"nome": "Urano", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-077", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 3 della zona fredda, dopo Saturno: arriva quando il nucleo della zona cresce di 14,5 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 3 della zona fredda."},
	{"nome": "Nettuno", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-077", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 4 della zona fredda, dopo Urano: arriva quando il nucleo della zona cresce di 17,1 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 4 della zona fredda."},
	{"nome": "Theia", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-637", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 4 della zona calda, dopo Venere: arriva quando il nucleo della zona cresce di 0,107 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 4 della zona calda."},
	{"nome": "Luna", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-079", "via": "sole",
		"istruzione": "Nella run del Sole, appena c'è la Terra: la Terra e Theia si scontrano, e dai detriti nasce la Luna.",
		"arrivo": "Ottenuta nella run del Sole, dallo scontro della Terra con Theia."},
	{"nome": "Fascia degli asteroidi", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-080", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 7 della zona calda, dopo Cerere: arriva quando il nucleo della zona cresce di 0,00024 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 7 della zona calda."},
	{"nome": "Cerere", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-080", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 6 della zona calda, dopo Terra: arriva quando il nucleo della zona cresce di 0,00016 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 6 della zona calda."},
	{"nome": "Fascia di Kuiper", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-081", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 6 della zona fredda, dopo Plutone: arriva quando il nucleo della zona cresce di 0,0136 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 6 della zona fredda."},
	{"nome": "Plutone", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-081", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 5 della zona fredda, dopo Nettuno: arriva quando il nucleo della zona cresce di 0,00218 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 5 della zona fredda."},
	{"nome": "Haumea", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-082", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 8 della zona fredda, dopo Makemake: arriva quando il nucleo della zona cresce di 0,00067 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 8 della zona fredda."},
	{"nome": "Makemake", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-082", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 7 della zona fredda, dopo Fascia di Kuiper: arriva quando il nucleo della zona cresce di 0,00045 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 7 della zona fredda."},
	{"nome": "Eris", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-082", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 9 della zona fredda, dopo Haumea: arriva quando il nucleo della zona cresce di 0,0028 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 9 della zona fredda."},
	# Le tre voci dello Sciame di meteore (R-COS-914, sessione 9b-10): l'evento, rara per caso come Berillio-8, con le sue
	# copie (R-COS-648); le Comete al primo tocco (R-COS-083, R-COS-295) e la nube di Oort con le Comete e i quattro giganti
	# (R-COS-084, R-COS-296), una copia sola. Le prende ricompense_degli_eventi.gd.
	{"nome": "Comete", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-083", "via": "evento",
		"evento": "Sciame di meteore",
		"arrivo": "Ottenuta con il primo evento a schermo toccato, o raccolto con il nodo Sciami raccolti: una copia sola."},
	{"nome": "Sciame di meteore", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-648", "via": "evento",
		"evento": "Sciame di meteore"},
	{"nome": "Nube di Oort", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-084", "via": "traguardo",
		"istruzione": "Arriva con le Comete, se i quattro giganti sono nell'album.",
		"arrivo": "Ottenuta con le Comete, con i quattro giganti nell'album."},
	{"nome": "Ganimede", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-085", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 14 della zona fredda, dopo Titano: arriva quando il nucleo della zona cresce di 0,0248 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 14 della zona fredda."},
	{"nome": "Titano", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-086", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 13 della zona fredda, dopo Europa: arriva quando il nucleo della zona cresce di 0,0225 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 13 della zona fredda."},
	{"nome": "Encelado", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-086", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 10 della zona fredda, dopo Eris: arriva quando il nucleo della zona cresce di 0,000018 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 10 della zona fredda."},
	{"nome": "Anelli di Saturno", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-087", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 16 della zona fredda, dopo Anelli di Giove: arriva quando il nucleo della zona cresce di 0,0248 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 16 della zona fredda."},
	{"nome": "Eliosfera", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-088", "via": "sole",
		"istruzione": "Arriva quando la run del Sole è completata: il Sole, gli otto pianeti, Theia, le due fasce, Cerere e Plutone.",
		"arrivo": "Ottenuta con il completamento della run del Sole."},
	{"nome": "Solidi più antichi", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-089", "via": "sole",
		"istruzione": "Arrivano con la prima polvere del disco, all'accensione della run del Sole.",
		"arrivo": "Ottenuta con la prima polvere del disco, all'accensione della run del Sole."},
	{"nome": "Europa", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-090", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 12 della zona fredda, dopo Tritone: arriva quando il nucleo della zona cresce di 0,008 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 12 della zona fredda."},
	{"nome": "Io", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-091", "via": "sole",
		"istruzione": "Arriva nella run del Sole quando Europa e Ganimede sono nell'album.",
		"arrivo": "Ottenuta nella run del Sole, con Europa e Ganimede."},
	{"nome": "Tritone", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-092", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 11 della zona fredda, dopo Encelado: arriva quando il nucleo della zona cresce di 0,0036 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 11 della zona fredda."},
	{"nome": "Anelli di Urano", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-093", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 17 della zona fredda, dopo Anelli di Saturno: arriva quando il nucleo della zona cresce di 0,0248 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 17 della zona fredda."},
	{"nome": "Anelli di Nettuno", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-405", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 18 della zona fredda, dopo Anelli di Urano: arriva quando il nucleo della zona cresce di 0,0248 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 18 della zona fredda."},
	{"nome": "Anelli di Giove", "album": "Sistema Solare", "capitolo": 6, "codice": "R-COS-094", "via": "sole",
		"istruzione": "Nella run del Sole è il corpo 15 della zona fredda, dopo Ganimede: arriva quando il nucleo della zona cresce di 0,0248 masse terrestri.",
		"arrivo": "Ottenuta nella run del Sole, il corpo 15 della zona fredda."},
	# Le quattro voci Isotopi della run del Sole (A-COS-166, sessione 9b-9; capitolo_6.gd): arrivano all'accensione, con il
	# loro elemento nella Tavola (R-COS-018, R-COS-019, R-COS-653) o con la riga del potassio accesa (R-COS-020).
	{"nome": "Uranio-238", "album": "Isotopi", "capitolo": 6, "via": "sole", "codice": "R-COS-018", "elemento_della_tavola": "uranio",
		"istruzione": "Arriva all'accensione della run del Sole, con l'uranio nella Tavola: è il primo decadimento dell'uranio.",
		"arrivo": "Ottenuta all'accensione della run del Sole, con il primo decadimento dell'uranio; le copie dopo, quando l'uranio della Tavola raddoppia e triplica."},
	{"nome": "Torio-232", "album": "Isotopi", "capitolo": 6, "via": "sole", "codice": "R-COS-019", "elemento_della_tavola": "torio",
		"istruzione": "Arriva all'accensione della run del Sole, con il torio nella Tavola: è il primo decadimento del torio.",
		"arrivo": "Ottenuta all'accensione della run del Sole, con il primo decadimento del torio."},
	{"nome": "Potassio-40", "album": "Isotopi", "capitolo": 6, "via": "sole", "codice": "R-COS-020", "elemento_della_tavola": "potassio",
		"istruzione": "Arriva all'accensione della run del Sole, se la riga del potassio è accesa: il potassio deve essere allo strato 2.",
		"arrivo": "Ottenuta all'accensione della run del Sole, con la riga del potassio accesa; le copie dopo, quando il potassio della Tavola raddoppia e triplica."},
	{"nome": "Cloro-36", "album": "Isotopi", "capitolo": 6, "via": "sole", "codice": "R-COS-653", "elemento_della_tavola": "cloro",
		"istruzione": "Arriva all'accensione della run del Sole, con i primi solidi del disco, se il cloro è nella Tavola.",
		"arrivo": "Ottenuta all'accensione della run del Sole, con i primi solidi del disco; le copie dopo, quando il cloro della Tavola raddoppia e triplica."},
	# Le 14 voci dell'album Ragnatela cosmica (docs/cosmo/01-design-album-altri.md, Ragnatela cosmica; sessione 9b-12).
	# Le danno la mappa e il capitolo 7 (ragnatela.gd, capitolo_7.gd), la galassia ellittica il banco; l'Ammasso in
	# collisione e lo Scontro tra ammassi l'evento del capitolo, che entra con la sessione 9b-13; la Galassia nata dalla
	# fusione l'orologio del finale, con la 9b-15. Le soglie sono quelle del simulatore (ragnatela.gd).
	{"nome": "Fondo cosmico", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-097", "via": "ragnatela",
		"istruzione": "Arriva quando si apre il capitolo 7: la run del Sole completata e il censimento galattico a 8.110 masse solari.",
		"arrivo": "Ottenuta con l'apertura del capitolo 7; le copie dopo, quando il censimento raddoppia e triplica."},
	{"nome": "Filamento", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-098", "via": "ragnatela",
		"istruzione": "Arriva quando sulla mappa si accende un filamento: i due nodi che unisce devono essere accesi.",
		"arrivo": "Ottenuta con un filamento acceso sulla mappa, una copia per filamento."},
	{"nome": "Vuoto", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-099", "via": "ragnatela",
		"istruzione": "Arriva quando sulla mappa sono scorse 5.500 masse solari: i due vuoti si allargano mentre la materia ne esce.",
		"arrivo": "Ottenuta con la materia scorsa sulla mappa: una copia per vuoto ogni 5.500 masse solari."},
	{"nome": "Gruppo Locale", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-100", "via": "ragnatela",
		"istruzione": "Arriva quando il nodo di casa si accende, con 2.750 masse solari arrivate.",
		"arrivo": "Ottenuta con il nodo di casa acceso; le copie dopo, quando il censimento raddoppia e triplica."},
	{"nome": "Galassia a disco", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-101", "via": "ragnatela",
		"istruzione": "Arriva con il flusso: ogni 1.375 masse solari arrivate a un nodo, una galassia a disco resta in quel nodo.",
		"arrivo": "Ottenuta con il flusso lungo i filamenti, una copia ogni 1.375 masse solari arrivate a un nodo."},
	{"nome": "Galassia ellittica", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-102", "via": "banco",
		"istruzione": "Si fa al banco con due galassie a disco del nodo di casa.",
		"arrivo": "Ottenuta al banco, con due galassie a disco del nodo di casa."},
	{"nome": "Ammasso di galassie", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-103", "via": "ragnatela",
		"istruzione": "Arriva quando un nodo fuori casa arriva a 82.500 masse solari e diventa un ammasso.",
		"arrivo": "Ottenuta con un nodo diventato ammasso; la copia n quando un nodo ha n volte la soglia."},
	{"nome": "Galassia a disco spogliata del gas", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-104",
		"via": "ragnatela",
		"istruzione": "Arriva quando il flusso porta una galassia a disco in un nodo che è già un ammasso.",
		"arrivo": "Ottenuta con una galassia a disco arrivata in un ammasso, che le strappa il gas."},
	{"nome": "Gas diffuso tra le galassie", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-105",
		"via": "ragnatela",
		"istruzione": "Arriva quando sulla mappa sono scorse 11.000 masse solari.",
		"arrivo": "Ottenuta con la materia scorsa sulla mappa, una copia ogni 11.000 masse solari."},
	{"nome": "Grande Attrattore", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-106", "via": "ragnatela",
		"istruzione": "Arriva quando sono accesi il nodo di convergenza e i suoi due filamenti.",
		"arrivo": "Ottenuta con il nodo di convergenza e i suoi due filamenti accesi; le copie dopo con il censimento."},
	{"nome": "Laniakea", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-107", "via": "ragnatela",
		"istruzione": "Arriva quando sono accesi tutti e cinque i filamenti della mappa.",
		"arrivo": "Ottenuta con tutti i filamenti accesi; le copie dopo, quando il censimento raddoppia e triplica."},
	{"nome": "Ammasso in collisione", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-108", "via": "evento",
		"evento": "Scontro tra ammassi",
		"arrivo": "Ottenuta toccando lo Scontro tra ammassi, una copia a ogni tocco."},
	{"nome": "Scontro tra ammassi", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-649", "via": "evento",
		"evento": "Scontro tra ammassi"},
	{"nome": "Galassia nata dalla fusione", "album": "Ragnatela cosmica", "capitolo": 7, "codice": "R-COS-109", "via": "finale",
		"istruzione": "Arriverà nel finale, quando l'orologio delle decadi parte: per caso alla decade 10, certa alla 11.",
		"arrivo": "Ottenuta con l'orologio delle decadi cosmiche."},
	# Le voci del finale (sessione 9b-15; finale.gd): gli isotopi degli orologi radioattivi e l'idrogeno-1 arrivano
	# quando l'orologio delle decadi cosmiche entra nel loro tratto (R-COS-513, R-COS-497); le due voci di Destini stellari
	# con le loro tappe (R-COS-410, R-COS-413). Il capitolo 8 e il finale (R-COS-242).
	{"nome": "Samario-147", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-489", "elemento_della_tavola": "samario",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 11.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Indio-115", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-490", "elemento_della_tavola": "indio",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 14.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Neodimio-144", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-491", "elemento_della_tavola": "neodimio",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 15.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Vanadio-50", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-492", "elemento_della_tavola": "vanadio",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 17.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Tungsteno-180", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-493", "elemento_della_tavola": "tungsteno",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 18.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Bismuto-209", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-494", "elemento_della_tavola": "bismuto",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 19.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Tellurio-130", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-654", "elemento_della_tavola": "tellurio",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 20.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Xeno-136", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-495", "elemento_della_tavola": "xeno",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 21.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Xeno-124", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-655", "elemento_della_tavola": "xeno",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 22.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Tellurio-128", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-496", "elemento_della_tavola": "tellurio",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del suo orologio, alla decade 24.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del suo orologio."},
	{"nome": "Idrogeno-1", "album": "Isotopi", "capitolo": 8, "via": "finale", "codice": "R-COS-497", "elemento_della_tavola": "idrogeno",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche entra nel tratto del protone, alla decade 37.",
		"arrivo": "Ottenuta quando l'orologio delle decadi cosmiche è entrato nel tratto del protone."},
	{"nome": "Nana bianca di elio", "album": "Destini stellari", "capitolo": 8, "via": "finale", "codice": "R-COS-410",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche arriva alla decade 13.",
		"arrivo": "Ottenuta con l'orologio delle decadi cosmiche, alla decade 13."},
	{"nome": "Buco nero che evapora", "album": "Destini stellari", "capitolo": 8, "via": "finale", "codice": "R-COS-413",
		"istruzione": "Arriva nel finale, quando l'orologio delle decadi cosmiche arriva alla decade 98.",
		"arrivo": "Ottenuta con l'orologio delle decadi cosmiche, alla decade 98."},
]

## Gli elementi rari per caso del capitolo 1, che arrivano con il Raggio cosmico (R-COS-122, R-COS-378): il
## loro livello conta le copie (R-COS-165). Le copie stanno con quelle delle voci,
## con la chiave "Elementi:" e il nome dell'elemento. Il litio ha gia la sua copia dalla fine del prologo:
## dal Raggio arriva come seconda via, con i frammenti. Partenza e passo della garanzia sono segnaposto,
## come quelli delle voci rare della supernova (Proposta).
const ELEMENTI_IN_COPIE := {
	"litio": {"nome": "Elementi:litio", "elemento": "litio", "partenza": 0.05, "passo": 0.05, "codice": "R-COS-378"},
	"berillio": {"nome": "Elementi:berillio", "elemento": "berillio", "partenza": 0.05, "passo": 0.05, "codice": "R-COS-122"},
	"boro": {"nome": "Elementi:boro", "elemento": "boro", "partenza": 0.05, "passo": 0.05, "codice": "R-COS-122"},
}

## I pesi del frammento di un Raggio cosmico (R-COS-795): la spallazione dei raggi cosmici di oggi fa
## circa 12 nuclei di litio e 17 di boro per ogni nucleo di berillio (F-COS-735). Il frammento sceglie tra
## gli elementi gia ottenuti con questi pesi: su 30 frammenti, in media 12 di litio, 1 di berillio e 17
## di boro. Non sono numeri di gioco: vengono dalla fisica, e restano fissi (la Licenza della regola).
const PESI_DEL_FRAMMENTO := {"litio": 12.0, "berillio": 1.0, "boro": 17.0}

## Le voci rare che un tocco del Raggio cosmico prova, una sola per tocco e solo tra quelle che mancano
## (R-COS-349, R-GEN-192): il berillio e il boro della Tavola e i quattro isotopi della spallazione.
const VOCI_DEL_RAGGIO := ["Elementi:berillio", "Elementi:boro", "Litio-6", "Berillio-9", "Boro-10", "Boro-11"]

## Quante voci hanno i capitoli dopo il primo, per le caselle chiuse (R-COS-748): si contano dalle
## tabelle di docs/cosmo/01-design-album-altri.md. "Finale" e il finale, Espansione continua, con il Grande Freddo: nel
## codice e il capitolo 8 (R-COS-242).
const VOCI_DEI_CAPITOLI_CHIUSI := {
	"Isotopi": [["Capitolo 2", 4], ["Capitolo 3", 3], ["Capitolo 6", 4], ["Finale", 11]],
	"Destini stellari": [["Capitolo 2", 9], ["Capitolo 3", 6], ["Finale", 2]],
	# Le 18 voci del capitolo 4 (docs/cosmo/01-design-album-altri.md, Galassia): 13 nel prototipo dalla 2.6.0, tutte
	# dalla 2.7.0.
	"Galassia": [["Capitolo 4", 18]],
	# Le 14 voci del capitolo 5 (docs/cosmo/01-design-album-altri.md, Pianeti): 12 nel prototipo dalla 2.9.0, tutte dalla
	# 2.10.0, con il disco di detriti e la Collisione nel disco di detriti.
	"Pianeti": [["Capitolo 5", 14]],
	# Le 33 voci del capitolo 6 (docs/cosmo/01-design-album-altri.md, Sistema Solare): 30 nel prototipo dalla 2.12.0,
	# tutte dalla 2.14.0, con lo Sciame di meteore.
	"Sistema Solare": [["Capitolo 6", 33]],
}

## La voce rara della stella molto massiccia che non ha supernova (R-COS-038, R-COS-257): quando arriva,
## il reset non da le voci della supernova (A-COS-162).
const COLLASSO_DIRETTO := "Collasso diretto, senza supernova"
## La voce rara della stella massiccia che, quando arriva, da anche una copia della Magnetar (R-COS-266).
const MAGNETOROTAZIONALE := "Supernova magnetorotazionale"
const MAGNETAR := "Magnetar"

## La garanzia delle voci rare del reset (A-COS-054, passo 7c del simulatore): ogni voce con la via "rara" arriva per
## certo entro 20 tentativi. Il passo viene dalla partenza: partenza + passo x 19 = 1, cioe passo = (1 - partenza) / 19
## (Album.passo_della_garanzia). Fino alla 2.4.0 il passo era 0,05 per tutte: la Pulsar era certa al tentativo 17, la
## Supernova magnetorotazionale solo al 21. Numero del simulatore, PARAMETRI['ritaratura']['numeri']
## ['tentativi_della_certezza'].
const TENTATIVI_DELLA_CERTEZZA := 20

## Fuori dalla prima run le caselle nuove si mostrano 6 per run, il limite per ondata (R-COS-559, R-GEN-243,
## R-GEN-184): con 3 l'ultima casella dell'apertura del capitolo 3 aspettava 15 run, con 6 ne aspetta 6.
const CASELLE_PER_RUN := 6

## Dopo quanti tentativi a vuoto una sagoma mostra l'istruzione esplicita (R-GEN-159, R-COS-768, segnaposto).
const TENTATIVI_PER_L_ISTRUZIONE := 3

## Lo strato 2 di una voce che non e un elemento arriva alla terza copia (R-GEN-240).
const COPIE_PER_LO_STRATO_2 := 3

## Il bonus di Destini stellari (R-COS-539, R-COS-547): l'accrescimento della run dopo per 1 piu un
## passo per strato aperto, fino al tetto. Il passo e il tetto meno 1 diviso i 38 strati dell'album.
const TETTO_DESTINI := 2.0
const STRATI_DESTINI := 38
## Il bonus di Isotopi, il guadagno offline (R-COS-551, R-COS-1020): un passo per strato aperto, fino al tetto 1/23,
## perche ad album Isotopi pieno un giorno offline valga un'ora di gioco attivo con 23 ore di pausa al giorno; il
## tetto arriva con 60 strati.
const TETTO_OFFLINE := 1.0 / 23.0
const PASSO_OFFLINE := 1.0 / 23.0 / 60.0

class_name Classi
extends RefCounted
## Le classi stellari e i capitoli: che cosa cambia da una classe all'altra, quando si apre ognuna, e
## che cosa la schermata della scelta dice di ognuna (R-COS-219, R-COS-220). Solo dati e conti piccoli:
## la run la gioca Partita, che legge di qui il profilo della classe della run.
##
## I numeri vengono dal simulatore (tools/cosmo_multirun.py, PARAMETRI['classi'] e
## PARAMETRI['fattore_di_resa']) e da docs/cosmo/03-bilanciamento.md (R-COS-363, R-COS-553). I testi della scelta vengono dalle tabelle di R-COS-221 e R-COS-223.
##
## Le run si giocano allo stesso modo fino all'avviso di fine vita; cambia cio che succede dopo
## (R-COS-223). Per questo una classe e solo un profilo: quanto produce, quanta metallicita rende, in
## che fascia di massa cresce, e il suo finale.

const R := preload("res://logica/regole_capitolo_1.gd")

const MASSICCIA := "massiccia"
const MOLTO_MASSICCIA := "molto_massiccia"
const INTERMEDIA := "intermedia"
## La "nube troppo piccola" (R-COS-224): non e una classe giocabile, e una run che non comincia, ma la
## scelta la mostra tra le classi.
const NUBE_TROPPO_PICCOLA := "nube_troppo_piccola"
## Le run delle prime stelle (R-COS-1445): le prime quattro run del capitolo 1, finche il ferro e chiuso nell'albero degli
## elementi. Non si scelgono: le gioca la partita (AlberoDegliElementi.classe_aperta).
const PRIME_STELLE := "prime_stelle"

## L'ordine della scelta: per massa, dalla piu piccola (R-COS-226).
const ORDINE := [INTERMEDIA, MASSICCIA, MOLTO_MASSICCIA]

## I finali (R-COS-223): "normale" la stella continua a produrre dopo l'avviso e il reset lo sceglie il
## giocatore; "sprint" la stella si ferma all'avviso (R-COS-228); "cattura_lenta" dopo l'avviso si apre la
## cattura lenta di neutroni.
const NORMALE := "normale"
const SPRINT := "sprint"
const CATTURA_LENTA := "cattura_lenta"

## Il profilo di ogni classe (R-COS-363, Deciso per ora: segnaposto che si ritarano con il simulatore):
## - "produzione": moltiplica la produzione di tutti i generatori;
## - "quota": moltiplica la metallicita della formula (R-COS-359);
## - "fascia": le masse, in masse solari, tra cui la stella cresce con la metallicita totale, per il
##   fattore di resa (R-COS-550, R-COS-553); l'intermedia non ha fascia e il suo fattore e 1;
## - "resto": il resto stellare che lascia nell'album Destini stellari, e che entra nello sfondo (R-COS-815);
## - "fusioni": quanti generatori della catena ha, dall'accrescimento (R-COS-221): tutti e sette le massicce,
##   tre l'intermedia, che fonde solo idrogeno ed elio; l'ultimo fa il prodotto della fine vita, ferro o carbonio;
## - "venti" e "rotazione": se i nodi Venti stellari e Rotazione agiscono sulla sua run (R-COS-363, colonna
##   "Venti e rotazione"): sulle massicce si, sull'intermedia no;
## - "in_piu": gli altri elementi di una sua fusione, se non sono quelli delle massicce (R-COS-526: la fusione
##   dell'elio dell'intermedia da ossigeno, azoto, fluoro e sodio, per unita di carbonio);
## - "nel_prototipo": falso finche il prototipo non la gioca: la scelta la mostra spenta, con "Si apre piu
##   avanti" (R-GEN-356).
## I testi sono quelli della scelta (R-COS-220): "nome", la massa di R-COS-221, il tipo di run, il
## finale e che cosa lascia, scritti con i nomi umani (la vista li fa passare da Nomi.nel_testo).
const PROFILI := {
	MASSICCIA: {"nome": "Stella massiccia", "masse": "da 8 a 20-25 masse solari circa",
		"produzione": 1.0, "quota": 1.0, "fascia": [13.0, 25.0], "finale": NORMALE,
		"fusioni": 7, "venti": true, "rotazione": true, "in_piu": {},
		"resto": "stella di neutroni", "voce_del_resto": "Stella di neutroni",
		"nome_del_reset": "Supernova", "nel_prototipo": true,
		"tipo": "Run rapida",
		"testo_del_finale": "Dopo l'avviso produce ancora il suo ultimo elemento, e aspettare rende sempre meno.",
		"lascia": "Lascia una stella di neutroni, e gli elementi fino al ferro."},
	MOLTO_MASSICCIA: {"nome": "Stella molto massiccia", "masse": "oltre 20-25 masse solari circa",
		"produzione": 2.0, "quota": 0.5, "fascia": [25.0, 40.0], "finale": SPRINT,
		"fusioni": 7, "venti": true, "rotazione": true, "in_piu": {},
		"resto": "buco nero", "voce_del_resto": "Buco nero stellare",
		"nome_del_reset": "Supernova", "nel_prototipo": true,
		"tipo": "Run molto rapida",
		"testo_del_finale": "Produce il doppio e all'avviso si ferma: niente attesa. Rende metà metallicità, in metà tempo.",
		"lascia": "Lascia un buco nero, e gli elementi fino al ferro."},
	INTERMEDIA: {"nome": "Stella di massa intermedia", "masse": "da 0,4 a 8 masse solari circa",
		"produzione": 0.5, "quota": 0.5, "fascia": [], "finale": CATTURA_LENTA,
		"fusioni": 3, "venti": false, "rotazione": false,
		"in_piu": {2: {"ossigeno": 1.75, "azoto": 0.0020, "fluoro": 0.00014, "sodio": 0.00081}},
		"resto": "nana bianca", "voce_del_resto": "Nana bianca di carbonio e ossigeno",
		"nome_del_reset": "Nebulosa planetaria", "nel_prototipo": true,
		"tipo": "Run lenta",
		"testo_del_finale": "Dopo l'avviso si apre la cattura lenta di neutroni: aspettare paga in elementi.",
		"lascia": "Lascia una nana bianca, carbonio, azoto, ossigeno, fluoro e sodio, e con la cattura lenta stronzio, ittrio, zirconio, bario e piombo."},
	# Le prime stelle (R-COS-1445, R-COS-1629): producono come la stella massiccia, con meno generatori accesi, quelli del
	# tronco aperto; senza venti, Rotazione e resto, come nel simulatore (la classe "prime_stelle"). La loro supernova
	# debole apre lo strato dopo. Il finale e normale: dopo l'avviso la stella continua, e il reset lo sceglie il
	# giocatore. Il nome a schermo e "Stella senza metalli", la definizione delle stelle di Popolazione III in parole
	# semplici, come i nomi descrittivi delle altre classi.
	PRIME_STELLE: {"nome": "Stella senza metalli", "masse": "molte decine di masse solari",
		"produzione": 1.0, "quota": 1.0, "fascia": [13.0, 25.0], "finale": NORMALE,
		"fusioni": 7, "venti": false, "rotazione": false, "in_piu": {},
		"resto": "", "voce_del_resto": "",
		"nome_del_reset": "Supernova debole", "nel_prototipo": true,
		"tipo": "Run rapida",
		"testo_del_finale": "Dopo l'avviso produce ancora il suo ultimo elemento.",
		"lascia": "Una supernova debole: esce solo uno strato della stella, e apre i suoi elementi."},
}

## La nube troppo piccola nella scelta (R-COS-224): pochi secondi di tap, un bagliore di deuterio, e la
## fusione dell'idrogeno non parte. Il gioco e in nube_troppo_piccola.gd.
const NUBE := {"nome": "Nube troppo piccola", "nel_prototipo": true,
	"testo": "Pochi secondi di tocchi e un bagliore, poi niente: non si accende. Niente reset e niente metallicità, solo una nana bruna nell'album."}

## La nana rossa sull'asse delle masse (R-COS-1908): non e una classe e non si gioca, e una voce d'album (R-COS-225); sta
## sull'asse perche la sua fascia di massa e tra l'intermedia e la nube.
const NANA_ROSSA := "nana_rossa"

## Le fasce dell'asse delle masse di Scegli la stella (R-COS-1907, R-COS-1908), dall'alto in basso: la massa piu grande in
## cima. "da" e "a" sono le masse solari di confine; "breve" il nome della fascia, "articolo" il nome con l'articolo per il
## bottone ("Accendi la massiccia"). Il confine tra massiccia e molto massiccia e a 25, quello delle masse del gioco
## (R-COS-557), non il 20-25 dei dati (R-COS-221): Licenza dichiarata in R-COS-1908.
const FASCE_DELL_ASSE := [
	{"id": MOLTO_MASSICCIA, "breve": "Molto massiccia", "articolo": "la molto massiccia", "da": 25.0, "a": 40.0},
	{"id": MASSICCIA, "breve": "Massiccia", "articolo": "la massiccia", "da": 8.0, "a": 25.0},
	{"id": INTERMEDIA, "breve": "Intermedia", "articolo": "l'intermedia", "da": 0.4, "a": 8.0},
	{"id": NANA_ROSSA, "breve": "Nana rossa", "articolo": "la nana rossa", "da": 0.08, "a": 0.4},
	{"id": NUBE_TROPPO_PICCOLA, "breve": "Nube troppo piccola", "articolo": "la nube troppo piccola", "da": 0.013, "a": 0.08},
]

## Quanto e larga una stella appena accesa, in larghezze del Sole (F-COS-2194): [massa, logaritmo del raggio] dei modelli
## di Pols e altri 1998 con i metalli del Sole, dalla massa piu piccola alla piu grande del gioco.
const LARGHEZZE_ALLA_NASCITA := [[2.0, 0.2066], [12.6988, 0.6553], [16.0, 0.7106], [20.0, 0.7637], [25.0, 0.8167],
	[32.0, 0.8757], [40.0, 0.9296]]


## La larghezza di una stella appena accesa, in volte il Sole, dalla sua massa. Tra due masse della tabella il logaritmo
## del raggio segue in linea retta quello della massa, come fanno quasi i modelli; fuori vale la massa piu vicina.
static func larghezza_alla_nascita(massa: float) -> float:
	var posto := Interpolazione.in_scala_logaritmica(LARGHEZZE_ALLA_NASCITA, massa)
	return pow(10.0, lerpf(LARGHEZZE_ALLA_NASCITA[posto[0]][1], LARGHEZZE_ALLA_NASCITA[posto[1]][1], posto[2]))


# --- i capitoli (R-COS-236, R-COS-248) ---
## La soglia di metallicita totale del capitolo 2 (R-COS-248; il valore in "Soglie di metallicita
## totale" di 03-bilanciamento.md): da qui si comprano le due stelle, e la prima comprata apre il capitolo (R-COS-2456).
const SOGLIA_DEL_CAPITOLO_2 := 40.0
## La soglia del Raffreddamento del gas, che apre la stella di massa intermedia (R-COS-2456, R-COS-364): non
## puo essere piu bassa di quella del capitolo 2.
const SOGLIA_DEL_RAFFREDDAMENTO := 40.0
## La soglia del capitolo 3 (R-COS-930, Deciso): con i tre resti nell'album (R-COS-254). E 40: gli elementi della
## cattura rapida ci sono gia a [Fe/H] circa -3, che sulla scala del gioco (20 punti per fattore 10) vale 40.
const SOGLIA_DEL_CAPITOLO_3 := 40.0
## La soglia del capitolo 4 (R-COS-570, segnaposto tarato nel simulatore), che si somma alla prima kilonova
## (R-COS-238): il prototipo non ha il capitolo 4, e serve alla strada verso di lui nel riepilogo.
const SOGLIA_DEL_CAPITOLO_4 := 340.0
## I tre resti che, con la soglia, aprono il capitolo 3 (R-COS-254): basta lo strato 1 di una voce per
## resto; le due nane bianche valgono tutte e due per la nana bianca.
const RESTI_DEL_CAPITOLO_3 := [["Stella di neutroni"], ["Buco nero stellare"],
	["Nana bianca di carbonio e ossigeno", "Nana bianca di ossigeno, neon e magnesio"]]

## I nomi dei capitoli che il prototipo annuncia (R-COS-744).
const NOMI_DEI_CAPITOLI := {1: "La prima stella", 2: "Destini stellari", 3: "Coppie ed esplosioni",
	4: "Generazioni e galassia", 5: "Sistemi planetari", 6: "Sistema Solare e Terra", 7: "Oltre la galassia",
	8: "Espansione continua"}


## Il capitolo che questa metallicita totale permette, fino al 2; in gioco lo apre il nodo di una stella
## (Partita.capitolo()). I capitoli si aprono in ordine (R-COS-650).
static func capitolo(totale: float) -> int:
	return 2 if totale >= SOGLIA_DEL_CAPITOLO_2 else 1


## Vero se con questa metallicita totale e questo album si apre il capitolo 3 (R-COS-254, R-COS-930): il capitolo 2
## aperto, la soglia, e una voce di ognuno dei tre resti (basta lo strato 1).
static func si_apre_il_capitolo_3(totale: float, album: Album) -> bool:
	if capitolo(totale) < 2 or totale < SOGLIA_DEL_CAPITOLO_3:
		return false
	return resti_che_mancano(album).is_empty()


## I resti del capitolo 3 che mancano nell'album (R-COS-254), ognuno con la sua prima voce: il riepilogo li elenca
## nella strada verso il capitolo 3.
static func resti_che_mancano(album: Album) -> Array:
	var mancano := []
	for resto in RESTI_DEL_CAPITOLO_3:
		if not resto.any(func(v): return album.copie_di(v) > 0):
			mancano.append(resto[0])
	return mancano


## Quanta metallicita totale manca a una soglia, per eccesso: 0 se la soglia e raggiunta. La strada verso il capitolo
## dopo nel riepilogo la scrive cosi ("ne mancano 3"), e la vista non rifa il conto (R-GEN-327).
static func metallicita_che_manca(soglia: float, totale: float) -> int:
	return int(ceilf(soglia - totale)) if totale < soglia else 0


## Vero se la classe e aperta (R-COS-2456): la massiccia sempre, la molto massiccia dalla soglia del capitolo 2,
## l'intermedia con la soglia del Raffreddamento del gas, che non arriva prima del capitolo 2.
static func aperta(classe: String, totale: float) -> bool:
	match classe:
		MASSICCIA:
			return true
		MOLTO_MASSICCIA:
			return capitolo(totale) >= 2
		INTERMEDIA:
			return capitolo(totale) >= 2 and totale >= SOGLIA_DEL_RAFFREDDAMENTO
		NUBE_TROPPO_PICCOLA:
			# Tra le classi dal capitolo 2 (R-COS-252).
			return capitolo(totale) >= 2
	return false


## Vero se la classe si puo giocare adesso: aperta e gia nel prototipo.
static func giocabile(classe: String, totale: float) -> bool:
	if classe == NUBE_TROPPO_PICCOLA:
		return aperta(classe, totale) and NUBE["nel_prototipo"]
	return aperta(classe, totale) and PROFILI[classe]["nel_prototipo"]


## Vero se c'e una scelta da fare: dal capitolo 2. Nel capitolo 1 esiste solo la massiccia (R-COS-2456), e
## la schermata della scelta non compare.
static func c_e_una_scelta(totale: float) -> bool:
	return capitolo(totale) >= 2


static func profilo(classe: String) -> Dictionary:
	return PROFILI.get(classe, PROFILI[MASSICCIA])


static func finale(classe: String) -> String:
	return profilo(classe)["finale"]


## Quanti generatori della catena ha la classe, dall'accrescimento: l'ultimo fa il prodotto della fine vita.
static func fusioni(classe: String) -> int:
	return profilo(classe)["fusioni"]


## La fascia di massa della classe, per il fattore di resa; vuota se la classe non ne ha.
static func fascia(classe: String) -> Array:
	return profilo(classe)["fascia"]


## La fascia dell'asse di una classe (R-COS-1908), o {} se la classe non sta sull'asse.
static func fascia_dell_asse(classe: String) -> Dictionary:
	for f in FASCE_DELL_ASSE:
		if f["id"] == classe:
			return f
	return {}


## Il nome breve di una classe, "Molto massiccia" (R-COS-1908): quello che dicono l'asse e la riga della massa nella Run.
static func nome_breve(classe: String) -> String:
	return fascia_dell_asse(classe).get("breve", profilo(classe)["nome"])


## Le masse tra cui sta il segno della stella nell'elenco degli elementi (R-COS-2425): la fascia della classe, 13-25 per la
## massiccia e 25-40 per la molto massiccia, come nel gioco; l'intermedia, che vale sempre 2, ha la sua fascia dell'asse,
## da 0,4 a 8.
static func fascia_della_riga(classe: String) -> Array:
	var f := fascia(classe)
	if not f.is_empty():
		return f
	var sull_asse := fascia_dell_asse(classe)
	return [sull_asse["da"], sull_asse["a"]] if not sull_asse.is_empty() else [0.0, 1.0]


## Dove sta una massa nella sua fascia, da 0 a 1 (R-COS-2425). Le fasce delle massicce sono strette e crescono in
## linea retta con la metallicita (R-COS-550): la posizione e lineare. La fascia dell'intermedia e larga venti volte, e
## come l'asse e in scala logaritmica.
static func posizione_nella_fascia(classe: String, massa: float) -> float:
	var f := fascia_della_riga(classe)
	var da := float(f[0])
	var a := float(f[1])
	if a <= da:
		return 0.0
	if fascia(classe).is_empty() and da > 0.0:
		return clampf((log(massa) - log(da)) / (log(a) - log(da)), 0.0, 1.0)
	return clampf((massa - da) / (a - da), 0.0, 1.0)


## Gli elementi che una run della classe produce con la sua catena (R-COS-221, R-COS-363): il prodotto di ogni suo
## generatore, gli elementi in rapporto fisso e quelli in piu della classe (R-COS-526). Senza i nodi chiusi dell'albero:
## sono quelli che la classe fa quando e tutta aperta. Nell'ordine dei protoni.
static func elementi_della_classe(classe: String) -> Array:
	var chiavi := {}
	var generatori: Array = R.GENERATORI
	for k in mini(fusioni(classe), generatori.size()):
		chiavi[generatori[k]["produce"]] = true
		for e in generatori[k]["in_piu"]:
			chiavi[e] = true
	for k in profilo(classe)["in_piu"]:
		for e in profilo(classe)["in_piu"][k]:
			chiavi[e] = true
	var lista := []
	for e in R.elementi_in_ordine():
		if chiavi.has(e):
			lista.append(e)
	return lista


## La voce d'album di un resto: quella della classe che lo lascia.
static func voce_del_resto(resto: String) -> String:
	for id in PROFILI:
		if PROFILI[id]["resto"] == resto:
			return PROFILI[id]["voce_del_resto"]
	return ""

class_name Capitolo4
extends RefCounted
## Il capitolo 4, Generazioni e galassia, quello che succede al reset oltre al censimento (censimento.gd): quando
## si apre, le voci delle soglie di metallicita totale, il bonus dell'album Galassia e la cattura lenta della
## galassia. Solo conti, senza nodi: la partita chiama queste funzioni nel suo reset, nell'ordine del simulatore.
##
## Le regole: docs/cosmo/01-design-capitolo-4.md (R-COS-238, R-COS-277, R-COS-584, R-COS-585, R-COS-728 e, per il
## prototipo, da R-COS-1304 a R-COS-1309). I numeri sono quelli del simulatore, letti il 2026-11-27, e le prove li
## confrontano con i casi che il simulatore scrive (prove/prove_del_capitolo_4.gd).

## La soglia Polvere, che apre il capitolo 5 (R-COS-316, R-COS-1015) e da la Popolazione I (R-COS-277). Il capitolo 5
## non e ancora nel prototipo: la soglia serve alla voce e alla strada verso il capitolo dopo.
const SOGLIA_POLVERE := 1960.0
## Il tetto del bonus dell'album Galassia, i metalli trattenuti (R-COS-588): quanto la Via Lattea trattiene in piu dei
## suoi metalli nuovi rispetto a una galassia che ne perde meta.
const TETTO_DEI_METALLI := 1.7
## Gli strati dell'album Galassia: 17 voci, due strati ciascuna. Il passo e (tetto - 1) / strati, cosi il tetto arriva
## con tutte le voci allo strato 2 (R-COS-588).
const STRATI_DELLA_GALASSIA := 34.0
## Un soffio di tolleranza nei confronti con le soglie, come nel simulatore: quella di tutta la logica.
const TOLLERANZA := RegoleCapitolo1.TOLLERANZA

## Le voci che arrivano all'apertura del capitolo (R-COS-277).
const VOCI_ALL_APERTURA := ["Nube molecolare", "Stelle di Popolazione III"]
const POPOLAZIONE_2 := "Stelle di Popolazione II"
const POPOLAZIONE_1 := "Stelle di Popolazione I"

## La cattura lenta della galassia a ogni reset (R-COS-728): quanto da la run di riferimento dell'intermedia, la prima,
## senza albero, chiusa come R-COS-529 (R-COS-536), per 1 run (R-COS-729). Stronzio, ittrio, zirconio, bario e piombo
## sempre; gli elementi delle porte dei picchi solo con la porta aperta all'inizio della run. Il tecnezio no: decade
## prima di arrivare nel gas. Sono i numeri di Modello.galassia_della_run del simulatore, con tutte le porte aperte:
## quanto da un elemento non cambia con le altre porte (la prova lo controlla per ogni porta).
const GALASSIA := {
	"stronzio": 0.37959101846383503, "ittrio": 0.10444816747211332, "zirconio": 0.26439551965930447,
	"bario": 0.3294500855813275, "piombo": 0.5558375629212136,
	"niobio": 0.02144285895595479, "molibdeno": 0.05144824397632726, "rutenio": 0.017924855231376338,
	"palladio": 0.017724613270994095, "cadmio": 0.027979436727904036, "stagno": 0.09495891286969313,
	"lantanio": 0.030048962789862296, "cerio": 0.09155602599221963, "praseodimio": 0.008769221100682307,
	"neodimio": 0.04966587928602429, "itterbio": 0.014270361487623073, "afnio": 0.013673812318978105,
	"tantalio": 0.0015433332151691345, "tungsteno": 0.0127369917888504, "mercurio": 0.04829215859815142,
	"tallio": 0.017614498713794922, "bismuto": 0.00708930487254564,
}
const SEMPRE_DALLA_GALASSIA := ["stronzio", "ittrio", "zirconio", "bario", "piombo"]


## La soglia della Popolazione II (R-COS-584): a meta, in scala logaritmica, tra le soglie dei capitoli 4 e 5.
static func soglia_della_popolazione_2() -> float:
	return sqrt(Classi.SOGLIA_DEL_CAPITOLO_4 * SOGLIA_POLVERE)


## Il capitolo 4 si apre al reset (R-COS-1304): capitolo 3 aperto, almeno una kilonova al banco e la metallicita
## totale alla soglia, contata dopo il pacchetto della Ia (R-COS-238, R-COS-650).
static func si_apre(capitolo_3_aperto: bool, kilonove: int, totale: float) -> bool:
	return capitolo_3_aperto and kilonove >= 1 and totale >= Classi.SOGLIA_DEL_CAPITOLO_4


## Le voci delle soglie di metallicita totale (R-COS-277, R-COS-904, R-COS-1307): la nube molecolare e la
## Popolazione III all'apertura, poi la copia n a n volte la soglia del capitolo 4; la Popolazione II alla sua soglia,
## la Popolazione I alla soglia Polvere, con la copia n a n volte la loro. Al massimo una copia per voce a ogni reset
## (R-COS-903), fino alla terza. Restituisce le voci che ricevono una copia, nell'ordine del simulatore. Con l'albero
## degli elementi la prima copia della Popolazione I arriva con l'apertura del capitolo 5, cioe con il nodo Polvere
## comprato ("polvere_comprata", R-COS-1644), come nel simulatore.
static func voci_delle_soglie(copie_di: Callable, totale: float, polvere_comprata: bool = true) -> Array:
	var date := []
	for v in VOCI_ALL_APERTURA:
		if int(copie_di.call(v)) == 0:
			date.append(v)
	if int(copie_di.call(POPOLAZIONE_2)) == 0 and totale >= soglia_della_popolazione_2():
		date.append(POPOLAZIONE_2)
	if int(copie_di.call(POPOLAZIONE_1)) == 0 and totale >= SOGLIA_POLVERE and polvere_comprata:
		date.append(POPOLAZIONE_1)
	# Lo strato 2: una voce che ha gia la prima copia riceve la copia dopo quando il totale vale n volte la sua soglia.
	# Come nel simulatore conta anche la prima copia data qui sopra: in un reset che salta molto in alto la voce puo
	# ricevere la prima e la seconda copia insieme.
	var soglie := {"Nube molecolare": Classi.SOGLIA_DEL_CAPITOLO_4, "Stelle di Popolazione III": Classi.SOGLIA_DEL_CAPITOLO_4,
		POPOLAZIONE_2: soglia_della_popolazione_2(), POPOLAZIONE_1: SOGLIA_POLVERE}
	for v in soglie:
		var c := int(copie_di.call(v)) + date.count(v)
		var dovute := Album.copie_a_n_volte_la_soglia(totale, float(soglie[v]))
		if c >= 1 and c < dovute:
			date.append(v)
	return date


## I metalli trattenuti, il bonus dell'album Galassia (R-COS-585, R-COS-588): 1 piu il passo per ogni strato aperto,
## fino al tetto. Vale dal reset dopo quello in cui lo strato si apre.
static func metalli_trattenuti(strati: int) -> float:
	return minf(TETTO_DEI_METALLI, 1.0 + (TETTO_DEI_METALLI - 1.0) / STRATI_DELLA_GALASSIA * strati)


## La metallicita del reset con i metalli trattenuti (R-COS-585): moltiplicata e arrotondata per difetto.
static func con_i_metalli_trattenuti(guadagno: NumeroGrande, bonus: float) -> NumeroGrande:
	if bonus == 1.0:
		return guadagno
	return guadagno.per(bonus).piu(TOLLERANZA).per_difetto()


## Cio che la galassia da al reset di una run che non e di intermedia, dal capitolo 4 (R-COS-728, R-COS-1308):
## {elemento: quantita}, con le porte aperte all'inizio della run ("porte", come in RigheDellaTavola.effetti).
static func cattura_lenta_della_galassia(porte: Array) -> Dictionary:
	var aperti := SEMPRE_DALLA_GALASSIA.duplicate()
	for porta in porte:
		aperti.append_array(porta["apre"])
	var dati := {}
	for e in aperti:
		if GALASSIA.has(e):
			dati[e] = NumeroGrande.da(GALASSIA[e])
	return dati


## Il reset della partita, dopo gli album e i resti: la stella va nel censimento (R-COS-1305); il capitolo 4 si apre se
## ci sono le condizioni (R-COS-1304); dal capitolo 4 arrivano le voci delle soglie e del censimento; poi il bonus
## della run dopo (R-COS-1309). Nell'ordine del simulatore (_capitolo_3_al_reset, poi _capitolo_4_al_reset). Scrive
## nel riepilogo "censimento" (la parte e la massa) e aggiunge le voci a "voci".
static func al_reset(p: Partita, riepilogo: Dictionary) -> void:
	# Il fattore: il nodo Stelle in ammassi (R-COS-975) per il bonus dell'album Ragnatela cosmica in vigore nella run
	# (R-COS-623), che e 1 fino al capitolo 7.
	riepilogo["censimento"] = p.censimento.aggiungi(p.classe, (riepilogo["totale_prima"] as NumeroGrande).a_float(),
		p.albero.fattore_delle_stelle_in_ammassi() * Capitolo7.fattore_del_censimento(p))
	# Con l'albero degli elementi anche il nodo del capitolo (R-COS-1644).
	if not p.aperto_il_capitolo(4) and si_apre(p.aperto_il_capitolo(3), p.banco.kilonove_totali, p.metallicita_totale.a_float()) \
			and AlberoDegliElementi.apertura_comprata(p.albero, 4):
		p.apri_il_capitolo(4)
	if p.aperto_il_capitolo(4):
		var copie_di := func(v): return p.album.copie_di(v)
		# Le voci delle parti dell'album Galassia solo con il nodo Censimento galattico (R-COS-1642); il censimento conta
		# sempre. La Popolazione I con il nodo Polvere, che apre il capitolo 5 (R-COS-1644).
		var date: Array = voci_delle_soglie(copie_di, p.metallicita_totale.a_float(),
			AlberoDegliElementi.apertura_comprata(p.albero, 5))
		if AlberoDegliElementi.aperto(p.albero, AlberoDegliElementi.CENSIMENTO):
			date += p.censimento.voci_al_reset(copie_di)
		for v in date:
			p.album.aggiungi_copia(v)
		riepilogo["voci"] += date
	p.metalli_trattenuti = metalli_trattenuti(p.album.strati_dell_album("Galassia"))

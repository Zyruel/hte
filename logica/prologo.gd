class_name Prologo
extends RefCounted
## Il prologo: la piccola fase prima del Cosmo, dal "prima" del Big Bang alla nube della prima stella, che si
## gioca una volta sola (R-GEN-024, R-GEN-025). E logica, senza schermo: la vista (vista/prologo_a_schermo.gd)
## chiede che cosa mostrare e passa i tocchi.
##
## Le regole sono in docs/02-regole-dei-mondi.md, sezione Prologo:
## - i passi (da R-GEN-027 a R-GEN-032) e i loro testi (da R-GEN-374 a R-GEN-379), copiati qui sotto dalla tabella
##   dei documenti, lettera per lettera;
## - ogni passo avanza con una barra a tacche, un tratto per frase del testo: si tocca o si tiene premuto, a ogni
##   tacca compare la frase dopo, a barra piena la riga di contorno, e poi un tocco porta al passo dopo (R-GEN-418);
## - ogni tratto vuole 3 tocchi, e tenendo premuto la barra si riempie come 4 tocchi al secondo (R-GEN-419);
## - non si salta e non si rivede; se il gioco si chiude a meta, riparte dall'inizio del passo (R-GEN-420);
## - una partita di una versione senza prologo lo ha gia fatto, e una finestra chiede una volta se guardarlo
##   (R-GEN-422).

const R := preload("res://logica/regole_capitolo_1.gd")

## I passi, con il codice della riga dei documenti. Il nome e il testo passano da Nomi.nel_testo nella vista,
## come i testi degli album: gli elementi e gli isotopi prendono il nome del Cosmo (R-COS-789).
const PASSI := [
	{"codice": "R-GEN-374", "nome": "Il \"prima\"",
		"testo": "Che cosa c'era prima? Nessuno lo sa, e forse non si potrà mai sapere: ciò che è venuto dopo ha cancellato le tracce.",
		"contorno": "La risposta forse è 42. La domanda, nessuno la conosce."},
	{"codice": "R-GEN-375", "nome": "Inflazione",
		"testo": "Per una frazione minuscola di secondo lo spazio si gonfia a una velocità enorme. Le increspature più piccole vengono stirate fino a diventare i semi di tutto ciò che verrà. È l'ipotesi più accreditata, ma non è ancora provata.",
		"contorno": "Verso l'infinito, e oltre."},
	{"codice": "R-GEN-376", "nome": "Big Bang caldo",
		"testo": "L'universo è caldissimo e denso, pieno di particelle, e si espande raffreddandosi. È questo stato caldo che la scienza chiama Big Bang.",
		"contorno": "Livello di energia? Ben oltre novemila."},
	{"codice": "R-GEN-377", "nome": "I primi tre minuti",
		"testo": "Nei primi tre minuti protoni e neutroni si legano: nasce l'elio, con un po' di deuterio e di elio-3 e tracce di litio. Poi l'universo è troppo freddo e rado per andare oltre: il resto toccherà alle stelle.",
		"contorno": "Come certi eroi giganti, ha solo tre minuti."},
	{"codice": "R-GEN-378", "nome": "380.000 anni",
		"testo": "Per 380.000 anni la luce non va lontano: urta di continuo gli elettroni liberi. Poi i nuclei li catturano e nascono gli atomi: la luce parte, e resta una nebbia buia di idrogeno ed elio.",
		"contorno": "Comincia l'era del buio. Manca la prima fiamma."},
	{"codice": "R-GEN-379", "nome": "La nube",
		"testo": "Per cento milioni di anni e più non brilla niente. Intanto, dove la materia era appena più densa, la gravità raccoglie il gas: nasce una nube che si stringe e si scalda. Tocca a te accenderla.",
		"contorno": "Vincola la fiamma."},
]

## Quanti tocchi vuole un tratto della barra (R-GEN-419): un numero di gioco.
const TOCCHI_PER_TRATTO := 3
## Tenendo premuto la barra si riempie come questi tocchi al secondo: il passo dei tocchi dell'innesco
## (R-GEN-419), lo stesso numero che usa la partita per la nube.
const TOCCHI_AL_SECONDO: float = R.TAP_AL_SECONDO

## Che cosa ha fatto un tocco: niente di nuovo, una frase o il contorno comparsi, un passo nuovo, la fine.
const NIENTE := ""
const FRASE := "frase"
const PASSO := "passo"
const FINE := "fine"

## Il passo di adesso, da 0 a 5.
var passo := 0
## I tocchi dati nel passo di adesso; tenendo premuto crescono a frazioni.
var tocchi := 0.0
## Vero quando il prologo e finito: da qui in poi il gioco parte dal Cosmo, e il prologo non torna (R-GEN-420).
var fatto := false
## Vero per una partita di una versione senza prologo, finche il giocatore non ha risposto alla finestra che
## chiede se guardarlo (R-GEN-422).
var domanda_da_fare := false


## Le frasi di un testo: finiscono con un punto, un punto di domanda o un punto esclamativo seguiti da uno spazio
## o dalla fine. Il punto dentro un numero, come in "380.000", non chiude la frase.
static func frasi(testo: String) -> PackedStringArray:
	var risultato := PackedStringArray()
	var fine := RegEx.create_from_string("[.?!](\\s+|$)")
	var da := 0
	for m in fine.search_all(testo):
		risultato.append(testo.substr(da, m.get_start() + 1 - da).strip_edges())
		da = m.get_end()
	if da < testo.length():
		risultato.append(testo.substr(da).strip_edges())
	return risultato


func nome() -> String:
	return PASSI[passo]["nome"]


func contorno() -> String:
	return PASSI[passo]["contorno"]


## Quanti tratti ha la barra del passo di adesso: uno per frase (R-GEN-418).
func tratti() -> int:
	return frasi(PASSI[passo]["testo"]).size()


## Quanti tocchi vuole il passo di adesso per riempire la barra.
func tocchi_del_passo() -> int:
	return tratti() * TOCCHI_PER_TRATTO


## Quanto e piena la barra, da 0 a 1.
func quota() -> float:
	return clampf(tocchi / tocchi_del_passo(), 0.0, 1.0)


func barra_piena() -> bool:
	return tocchi >= tocchi_del_passo()


## Le frasi del testo che si leggono adesso: la prima dall'inizio del passo, una in piu a ogni tacca passata.
func frasi_mostrate() -> PackedStringArray:
	var tutte := frasi(PASSI[passo]["testo"])
	var quante := tutte.size() if barra_piena() else mini(1 + int(floor(tocchi / TOCCHI_PER_TRATTO)), tutte.size())
	return tutte.slice(0, quante)


## Il contorno si legge a barra piena (R-GEN-418).
func contorno_mostrato() -> bool:
	return barra_piena()


## Un tocco sullo schermo. A barra piena porta al passo dopo, o alla fine dopo l'ultimo passo; altrimenti riempie
## la barra di un tocco. Restituisce che cosa e cambiato a schermo.
func tocca() -> String:
	if fatto:
		return NIENTE
	if barra_piena():
		return _passo_dopo()
	return _aggiungi(1.0)


## Il dito tenuto premuto per quei secondi: la barra si riempie come TOCCHI_AL_SECONDO tocchi al secondo, fino a
## piena. Non porta al passo dopo: per quello serve un tocco, cosi il contorno si legge (R-GEN-418).
func tieni_premuto(secondi: float) -> String:
	if fatto or barra_piena():
		return NIENTE
	return _aggiungi(secondi * TOCCHI_AL_SECONDO)


func _aggiungi(quanti: float) -> String:
	var prima := frasi_mostrate().size()
	var piena_prima := barra_piena()
	tocchi = minf(tocchi + quanti, float(tocchi_del_passo()))
	if frasi_mostrate().size() != prima or barra_piena() != piena_prima:
		return FRASE
	return NIENTE


func _passo_dopo() -> String:
	if passo >= PASSI.size() - 1:
		fatto = true
		return FINE
	passo += 1
	tocchi = 0.0
	return PASSO


## Una partita che il prologo lo ha gia fatto: quella di una versione senza prologo, con la domanda ancora da
## fare (R-GEN-422), o una nuova per le prove a mano.
static func gia_fatto(con_la_domanda: bool) -> Prologo:
	var p := Prologo.new()
	p.fatto = true
	p.passo = PASSI.size() - 1
	p.domanda_da_fare = con_la_domanda
	return p


## Nel salvataggio va il passo, non i tocchi: se il gioco si chiude a meta, il prologo riparte dall'inizio del
## passo dove si era (R-GEN-420).
func a_dizionario() -> Dictionary:
	return {"passo": passo, "fatto": fatto, "domanda_da_fare": domanda_da_fare}


static func da_dizionario(d: Dictionary) -> Prologo:
	var p := Prologo.new()
	p.passo = clampi(int(d.get("passo", 0)), 0, PASSI.size() - 1)
	p.fatto = bool(d.get("fatto", false))
	p.domanda_da_fare = bool(d.get("domanda_da_fare", false))
	return p

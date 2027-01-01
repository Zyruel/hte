class_name EsplosioniDelCapitolo3
extends RefCounted
## Le coppie e le esplosioni del capitolo 3 fuori dal banco (prompt 78, sessione C):
## - la binaria a raggi X: una stella di neutroni al posto "compagno" in una run di stella molto massiccia le prende gas
##   (R-COS-262), e al reset arriva una copia della voce (R-COS-045), rara per condizione (R-COS-951);
## - la Supernova magnetorotazionale: al reset della stella massiccia, dal capitolo 3 e solo con il nodo Rotazione
##   comprato, puo uscire per caso (R-COS-264, R-COS-545); da oro, platino, torio, uranio e gli altri suoi elementi
##   in rapporto all'europio (R-COS-265, R-COS-568) e una copia della Magnetar (R-COS-266; nel prototipo R-COS-952);
## - il Lampo gamma e onda gravitazionale, l'evento del capitolo (R-COS-268, R-COS-340): compare dopo ogni kilonova,
##   con la Run davanti (R-COS-2284), e preso o raccolto da la sua voce e un decimo della materia di una kilonova,
##   divisa tra gli elementi dei gruppi gia aperti che sono gia nell'album, per la riga dell'ossigeno (R-COS-912); nel
##   prototipo compare dal primo tocco della run, uno alla volta (R-COS-950).
##
## E logica, senza schermo: funzioni che la partita chiama al reset e con gli eventi. Sta in un file suo perche
## partita.gd e vicino agli 80 KB (R-GEN-365). I numeri vengono dal simulatore, letti il 2026-11-25:
## - tools/cosmo/simulatore/parametri_dei_capitoli.py, PARAMETRI['capitolo_3']['magnetorotazionale'] (0,067 di
##   europio, gli otto elementi) e 'massa_cattura_rapida';
## - tools/cosmo/simulatore/parametri.py, PARAMETRI['eventi']['lampo'] ('quota_della_kilonova' 0,1);
## - come si giocano: partita_dei_capitoli.py (_capitolo_3_al_reset, _lampi_della_run), modello_dei_capitoli.py
##   (elementi_della_magnetorotazionale, elementi_della_kilonova), partita.py (le voci rare del reset).

const LAMPO := "Lampo gamma e onda gravitazionale"
const BINARIA := "Binaria a raggi X"
const MAGNETOROTAZIONALE := "Supernova magnetorotazionale"

## L'europio di una Supernova magnetorotazionale: circa un centomillesimo di massa solare (R-COS-568, R-COS-572).
const EUROPIO_DELLA_MAGNETOROTAZIONALE := 0.067
## I suoi elementi: l'europio e, in rapporto a lui, gli altri, secondo la parte della cattura rapida nel Sistema
## Solare (Banco.MASSA_CATTURA_RAPIDA, F-COS-618).
const ELEMENTI_DELLA_MAGNETOROTAZIONALE := ["europio", "oro", "platino", "torio", "uranio", "argento", "osmio",
	"iridio"]
## La parte della materia di una kilonova che porta un Lampo: un decimo, scelta di design (R-COS-912, R-COS-917).
const QUOTA_DEL_LAMPO := 0.1


# ---------- la binaria a raggi X ----------

## Vero se nella run c'e la binaria a raggi X: dal capitolo 3, la stella molto massiccia con la stella di neutroni al
## posto (R-COS-262). La vista la disegna; la voce arriva al reset.
static func binaria(p: Partita) -> bool:
	# Con l'albero degli elementi solo con il nodo Binaria a raggi X (R-COS-1641).
	return p.capitolo() >= 3 and p.classe == Classi.MOLTO_MASSICCIA \
		and p.compagno.resto == Compagno.STELLA_DI_NEUTRONI \
		and AlberoDegliElementi.aperto(p.albero, AlberoDegliElementi.BINARIA)


# ---------- la Supernova magnetorotazionale ----------

## Vero se il reset di questa run puo dare la Supernova magnetorotazionale: la stella massiccia, dal capitolo 3, con il
## nodo Rotazione comprato (R-COS-264). Il capitolo e quello di prima del reset, come nel simulatore.
static func magnetorotazionale_possibile(p: Partita) -> bool:
	# Con l'albero degli elementi solo con il nodo Supernova magnetorotazionale (R-COS-1641).
	return p.capitolo() >= 3 and p.classe == Classi.MASSICCIA and p.albero.livello("rotazione") > 0 \
		and AlberoDegliElementi.aperto(p.albero, AlberoDegliElementi.MAGNETOROTAZIONALE)


## Gli elementi di una Supernova magnetorotazionale (R-COS-568): l'europio e gli altri in rapporto all'europio.
## {elemento: quanto}.
static func elementi_della_magnetorotazionale() -> Dictionary:
	var eu: float = Banco.MASSA_CATTURA_RAPIDA["europio"]
	var elementi := {}
	for e in ELEMENTI_DELLA_MAGNETOROTAZIONALE:
		elementi[e] = EUROPIO_DELLA_MAGNETOROTAZIONALE * Banco.MASSA_CATTURA_RAPIDA[e] / eu
	return elementi


# ---------- al reset ----------

## Le voci del capitolo 3 che il reset di questa run puo dare per una condizione della run: le passa la partita
## all'album (Album.al_reset), con le altre condizioni.
static func condizioni_del_reset(p: Partita) -> Array:
	var condizioni := []
	if binaria(p):
		condizioni.append(BINARIA)
	if magnetorotazionale_possibile(p):
		condizioni.append(MAGNETOROTAZIONALE)
	return condizioni


## Dopo le voci del reset: se e arrivata la Supernova magnetorotazionale, i suoi elementi entrano nei totali, senza il
## fattore di resa, come nel simulatore (non sono della run), e il riepilogo prende il suo nome, come per il Collasso
## diretto (R-COS-738). "dal_reset" sono le voci arrivate.
static func dopo_il_reset(p: Partita, dal_reset: Array, riepilogo: Dictionary) -> void:
	if not MAGNETOROTAZIONALE in dal_reset:
		return
	var numeri := {}
	var elementi := elementi_della_magnetorotazionale()
	for e in elementi:
		numeri[e] = NumeroGrande.da(elementi[e])
	p.aggiungi_elementi(numeri)
	# Il riepilogo dice solo cio che e entrato: gli elementi chiusi nell'albero non entrano nei totali (R-COS-1440). La
	# voce c'e anche vuota, perche dice che la supernova e arrivata.
	riepilogo["elementi_della_magnetorotazionale"] = AlberoDegliElementi.solo_aperti(p.albero, numeri)
	riepilogo["nome"] = MAGNETOROTAZIONALE


# ---------- il Lampo gamma e onda gravitazionale ----------

## Vero se un Lampo puo comparire adesso: ce n'e uno che aspetta, la run e partita e la stella non e ferma all'avviso
## (R-COS-2284). Come il Grumo di gas in caduta compare dal primo tocco della run: la fusione e lontana, e non chiede
## la stella accesa (R-COS-950, Proposta). Il resto lo dice la partita: la Run davanti e
## nessuna finestra aperta (R-COS-794).
static func lampo_possibile(p: Partita) -> bool:
	return p.banco.lampi_in_attesa > 0 and p.run_partita() and not p.stella_ferma()


## Gli elementi di un Lampo (R-COS-912): la quota della materia della kilonova numero "kilonove" (l'ultima fatta),
## divisa come la kilonova, solo tra gli elementi che sono gia nei totali ("totali"), per il moltiplicatore della riga
## dell'ossigeno, come nel simulatore. {elemento: quanto}.
static func elementi_del_lampo(kilonove: int, totali: Dictionary, moltiplicatore_ossigeno: float) -> Dictionary:
	var nei_totali := func(e: String) -> bool:
		return totali.has(e) and not (totali[e] as NumeroGrande).e_zero()
	var elementi := {}
	var della_kilonova := Banco.elementi_della_kilonova(kilonove)
	for e in della_kilonova:
		if nei_totali.call(e):
			elementi[e] = della_kilonova[e] * QUOTA_DEL_LAMPO * moltiplicatore_ossigeno
	return elementi


## La ricompensa di un Lampo preso o raccolto: esce dall'attesa, e i suoi elementi entrano nei totali. La voce la da
## gia RicompenseDegliEventi.ricompensa, come per ogni evento. "esito" riceve gli elementi, per la scritta.
static func ricompensa_del_lampo(p: Partita, esito: Dictionary) -> void:
	p.banco.lampi_in_attesa = maxi(0, p.banco.lampi_in_attesa - 1)
	var m := RigheDellaTavola.moltiplicatore(Tavola.livello_di(p, "ossigeno"))
	var numeri := {}
	var elementi := elementi_del_lampo(p.banco.kilonove_totali, p.elementi_totali, m)
	for e in elementi:
		numeri[e] = NumeroGrande.da(elementi[e] * BonusDegliEventi.fattore(p, BonusDegliEventi.CATTURA_RAPIDA))
	p.aggiungi_elementi(numeri)
	esito["elementi"] = numeri


## Un Lampo finito senza tocco e senza raccolta e perso: esce dall'attesa (R-COS-793).
static func lampo_mancato(p: Partita) -> void:
	p.banco.lampi_in_attesa = maxi(0, p.banco.lampi_in_attesa - 1)

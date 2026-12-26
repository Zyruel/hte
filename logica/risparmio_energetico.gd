class_name RisparmioEnergetico
extends RefCounted
## Le opzioni di risparmio energetico della finestra dell'ingranaggio (R-GEN-451, R-GEN-458): tre, ognuna da
## accendere da sola, e di serie tutte spente, con il gioco a 60 fotogrammi al secondo (R-GEN-450).
## - Il tetto a 30: il gioco disegna al massimo 30 fotogrammi al secondo invece di 60.
## - Le animazioni ridotte: la nube dell'innesco e le scene del prologo vanno a scatti (R-GEN-535), le immagini delle
##   voci non fanno il giro al tocco (R-GEN-461), i passaggi tra schermate durano la meta (R-GEN-463).
## - Gli sfondi semplici: il fondo dell'albero e un colore pieno, senza gli strati e gli scenari (R-GEN-462).
##
## Il ridisegno solo quando qualcosa si muove non e un'opzione ma una regola sempre attiva (R-GEN-458): il modo a basso
## consumo di Godot, acceso in project.godot.
##
## Qui sta solo la scelta: che cosa e acceso, il file dove resta e i numeri che ne vengono. Le mette in pratica la
## vista (vista/risparmio_a_schermo.gd, principale.gd, stella.gd, immagine_della_voce.gd, albero_disegnato.gd).
##
## La scelta resta come la si lascia, anche alla partita dopo: sta in un file a parte, come la scala del gioco,
## perche e del telefono e non della partita.

const TETTO_A_30 := "tetto_a_30"
const ANIMAZIONI_RIDOTTE := "animazioni_ridotte"
const SFONDI_SEMPLICI := "sfondi_semplici"
## Le opzioni nell'ordine della finestra.
const OPZIONI: Array[String] = [TETTO_A_30, ANIMAZIONI_RIDOTTE, SFONDI_SEMPLICI]
## I nomi a schermo (R-GEN-459).
const NOMI := {
	TETTO_A_30: "Tetto a 30 fotogrammi",
	ANIMAZIONI_RIDOTTE: "Animazioni ridotte",
	SFONDI_SEMPLICI: "Sfondi semplici",
}
## I fotogrammi al secondo: di serie (R-GEN-450) e con il tetto a 30 (R-GEN-458).
const TETTO_DI_SERIE := 60
const TETTO_RIDOTTO := 30
## Di quanto si accorciano i passaggi tra schermate con le animazioni ridotte: durano la meta. Numero del prototipo.
const PASSAGGI_RIDOTTI := 0.5
const FILE := "user://risparmio.txt"

## Le opzioni accese. Si legge all'avvio con carica().
static var accese: Array[String] = []


static func accesa(opzione: String) -> bool:
	return accese.has(opzione)


## Accende o spegne un'opzione e salva la scelta.
static func cambia(opzione: String, accendi: bool) -> void:
	if not OPZIONI.has(opzione):
		return
	if accendi and not accese.has(opzione):
		accese.append(opzione)
	elif not accendi:
		accese.erase(opzione)
	salva()


## I fotogrammi al secondo di adesso.
static func tetto() -> int:
	return TETTO_RIDOTTO if accesa(TETTO_A_30) else TETTO_DI_SERIE


## Per quanto si moltiplica la durata di un passaggio tra schermate.
static func durata_dei_passaggi() -> float:
	return PASSAGGI_RIDOTTI if accesa(ANIMAZIONI_RIDOTTE) else 1.0


## Il testo del file: un'opzione accesa per riga, nell'ordine della finestra.
static func scrivi(da_scrivere: Array) -> String:
	var righe: Array[String] = []
	for opzione in OPZIONI:
		if da_scrivere.has(opzione):
			righe.append(opzione)
	return "\n".join(righe) + ("\n" if not righe.is_empty() else "")


## Le opzioni accese lette dal testo del file. Una riga che non e un'opzione si salta: viene da una versione
## diversa del gioco, o il file e rovinato.
static func leggi(testo: String) -> Array[String]:
	var lette: Array[String] = []
	for riga in testo.split("\n", false):
		var opzione := riga.strip_edges()
		if OPZIONI.has(opzione) and not lette.has(opzione):
			lette.append(opzione)
	return lette


## Legge la scelta dal file; senza file, tutte spente.
static func carica() -> void:
	accese = []
	if not FileAccess.file_exists(FILE):
		return
	var f := FileAccess.open(FILE, FileAccess.READ)
	if f:
		accese = leggi(f.get_as_text())


## Salva la scelta: con tutte spente il file si toglie, come quando non si e mai scelto niente.
static func salva() -> void:
	if accese.is_empty():
		if FileAccess.file_exists(FILE):
			DirAccess.remove_absolute(FILE)
		return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f:
		f.store_string(scrivi(accese))

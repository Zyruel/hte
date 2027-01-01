class_name SalvataggioAPassi
extends RefCounted
## Un salvataggio diviso in passi (R-GEN-557): mentre si gioca se ne fa uno a fotogramma, perche tutti insieme, con le letture
## di controllo e i cambi di nome, fermano il gioco piu di un fotogramma. Alla chiusura si fanno tutti di seguito, con
## le stesse funzioni (Salvataggio.salva_in): il modo di scrivere il file e uno solo, ed e descritto in salvataggio.gd.
## Dopo ogni passo sul disco c'e sempre una copia intera che Salvataggio.carica sa trovare, quindi il gioco si puo chiudere
## in qualunque punto.
## La partita si copia tutta all'inizio: cio che succede mentre si scrive finisce nel salvataggio dopo.

enum Esito { IN_CORSO, RIUSCITO, NON_RIUSCITO }

var esito := Esito.IN_CORSO
var _percorso: String
var _nuovo: String
var _testo: String
var _scrivi: Callable
## Dove e finito il file di prima, per rimetterlo se il nuovo non prende il suo nome.
var _precedente := ""
var _passi: Array[Callable] = []


## "scrittore": come in Salvataggio.salva_in.
func _init(percorso: String, partita: Partita, istante: float, scrittore := Callable()) -> void:
	_percorso = percorso
	_nuovo = Salvataggio._accanto(percorso, "_nuovo")
	var dati := partita.a_dizionario()
	dati["istante"] = istante
	_testo = JSON.stringify(dati, "", false, true)
	_scrivi = scrittore if scrittore.is_valid() else Salvataggio._scrivi_il_file
	_passi = [_scrivi_il_nuovo, _rileggi_il_nuovo, _controlla_il_nuovo, _controlla_quello_di_prima, _sposta_il_nuovo]


## Fa il passo dopo, se ce n'e uno.
func avanti() -> void:
	if esito == Esito.IN_CORSO:
		(_passi.pop_front() as Callable).call()


func fino_in_fondo() -> bool:
	while esito == Esito.IN_CORSO:
		avanti()
	return esito == Esito.RIUSCITO


func _scrivi_il_nuovo() -> void:
	if not _scrivi.call(_nuovo, _testo):
		_il_nuovo_non_va()


## Riletto e confrontato: una scrittura tagliata che non da errore (disco pieno) si vede solo cosi.
func _rileggi_il_nuovo() -> void:
	if FileAccess.get_file_as_string(_nuovo) != _testo:
		_il_nuovo_non_va()


func _controlla_il_nuovo() -> void:
	if Salvataggio._dati_di(_nuovo) == null:
		_il_nuovo_non_va()


func _il_nuovo_non_va() -> void:
	push_error("Salvataggio non riuscito: il file nuovo non si rilegge")
	Salvataggio._togli(_nuovo)
	esito = Esito.NON_RIUSCITO


## Il file di prima diventa la riserva solo se si legge: uno rotto non deve coprire una riserva buona. Passa da
## "_vecchio", un nome libero: per spostare un file sopra un altro Windows prima cancella quello che c'e, e se il file
## della partita e tenuto aperto da un altro programma la riserva andrebbe persa senza avere il ricambio.
func _controlla_quello_di_prima() -> void:
	if Salvataggio._dati_di(_percorso) != null:
		_passi.push_front(_fanne_la_riserva)
		_passi.push_front(_togli_di_mezzo_quello_di_prima)


func _togli_di_mezzo_quello_di_prima() -> void:
	_precedente = Salvataggio._accanto(_percorso, "_vecchio")
	if not Salvataggio._sposta(_percorso, _precedente):
		push_error("Salvataggio non riuscito: il file di prima non si sposta")
		Salvataggio._togli(_nuovo)
		esito = Esito.NON_RIUSCITO


## Se la riserva e lei a non lasciarsi sostituire, resta quella di prima e il salvataggio va avanti.
func _fanne_la_riserva() -> void:
	var riserva := Salvataggio._accanto(_percorso, "_riserva")
	if Salvataggio._sposta(_precedente, riserva):
		_precedente = riserva


func _sposta_il_nuovo() -> void:
	if Salvataggio._sposta(_nuovo, _percorso):
		esito = Esito.RIUSCITO
		return
	push_error("Salvataggio non riuscito: il file nuovo non prende il suo nome")
	# Chi ha chiesto il salvataggio sente un no, e deve restare la partita di prima: il suo file torna al suo posto e il
	# nuovo si toglie, senno alla riapertura vincerebbe lui. Senza un file di prima, o se non torna, il nuovo resta: e la
	# sola copia intera.
	if _precedente != "" and Salvataggio._sposta(_precedente, _percorso):
		Salvataggio._togli(_nuovo)
	esito = Esito.NON_RIUSCITO

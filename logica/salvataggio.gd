class_name Salvataggio
extends RefCounted
## Scrive e rilegge la partita in un file JSON. "user://" e la cartella dei dati del gioco, che
## Godot sceglie per ogni piattaforma: su Windows in AppData, su Android nella memoria dell'app,
## nel browser nello spazio del sito (IndexedDB).
##
## Il file tiene anche l'istante del salvataggio: alla riapertura la differenza con adesso e il
## tempo passato via, da cui si calcola il guadagno offline (Partita.applica_assenza).
##
## Il file non si riscrive mai sul posto: se l'app si chiude a meta, o il disco e pieno, resterebbe tronco e la
## partita sarebbe persa. Si scrive un file nuovo accanto ("_nuovo"), si controlla che si rilegga, quello di prima
## diventa la riserva ("_riserva") e il nuovo prende il suo nome. All'apertura, se il file manca o non si legge si
## prova il nuovo (la chiusura puo essere arrivata prima del cambio di nome), poi la riserva e per ultimo il file di
## prima a meta del suo passaggio a riserva ("_vecchio"); un file rotto si mette da parte ("_rotto"), non si cancella.

## I percorsi sono variabili e non costanti perche le prove li puntano a file loro, anche per la scena intera, e non
## toccano mai il salvataggio vero.
static var percorso_della_partita := "user://salvataggio.json"
## Dove si mette da parte un salvataggio di prima dell'albero degli elementi (R-COS-1454): non si converte, ma non si perde.
static var percorso_di_prima := "user://salvataggio_prima_dell_albero.json"


## Falso se il salvataggio non e riuscito: il file di prima resta com'era.
static func salva(partita: Partita) -> bool:
	return salva_con_istante(partita, Time.get_unix_time_from_system())


## Salva con un istante dato. Serve al codice della partita (CodiceDellaPartita): la partita importata
## tiene l'istante in cui il codice e stato fatto, e alla riapertura il tempo da allora conta come offline.
static func salva_con_istante(partita: Partita, istante: float) -> bool:
	return salva_in(percorso_della_partita, partita, istante)


## Come salva_con_istante, in un file dato: le prove lo usano con file loro. "scrittore" prende il posto della
## scrittura del file (percorso, testo) -> riuscita: le prove ci mettono un disco pieno.
static func salva_in(percorso: String, partita: Partita, istante: float, scrittore := Callable()) -> bool:
	var dati := partita.a_dizionario()
	dati["istante"] = istante
	var testo := JSON.stringify(dati, "", false, true)
	var nuovo := _accanto(percorso, "_nuovo")
	var scrivi: Callable = scrittore if scrittore.is_valid() else _scrivi_il_file
	# Riletto e confrontato: una scrittura tagliata che non da errore (disco pieno) si vede solo cosi.
	if not scrivi.call(nuovo, testo) or FileAccess.get_file_as_string(nuovo) != testo or _dati_di(nuovo) == null:
		push_error("Salvataggio non riuscito: il file nuovo non si rilegge")
		_togli(nuovo)
		return false
	# Il file di prima diventa la riserva solo se si legge: uno rotto non deve coprire una riserva buona. Passa da
	# "_vecchio", un nome libero: per spostare un file sopra un altro Windows prima cancella quello che c'e, e se il
	# file della partita e tenuto aperto da un altro programma la riserva andrebbe persa senza avere il ricambio.
	var precedente := ""  # dove e finito il file di prima, per rimetterlo se il nuovo non prende il suo nome
	if _dati_di(percorso) != null:
		var vecchio := _accanto(percorso, "_vecchio")
		if not _sposta(percorso, vecchio):
			push_error("Salvataggio non riuscito: il file di prima non si sposta")
			_togli(nuovo)
			return false
		# Se la riserva e lei a non lasciarsi sostituire, resta quella di prima e il salvataggio va avanti.
		var riserva := _accanto(percorso, "_riserva")
		precedente = riserva if _sposta(vecchio, riserva) else vecchio
	if not _sposta(nuovo, percorso):
		push_error("Salvataggio non riuscito: il file nuovo non prende il suo nome")
		# Chi ha chiesto il salvataggio sente un no, e deve restare la partita di prima: il suo file torna al suo posto e
		# il nuovo si toglie, senno alla riapertura vincerebbe lui. Senza un file di prima, o se non torna, il nuovo
		# resta: e la sola copia intera.
		if precedente != "" and _sposta(precedente, percorso):
			_togli(nuovo)
		return false
	return true


static func _scrivi_il_file(percorso: String, testo: String) -> bool:
	var file := FileAccess.open(percorso, FileAccess.WRITE)
	if file == null:
		push_error("Salvataggio non riuscito: %s" % error_string(FileAccess.get_open_error()))
		return false
	var scritto := file.store_string(testo)
	file.close()
	return scritto


## Rilegge la partita. Restituisce {"partita": Partita, "secondi_via": float}; senza file, una
## partita nuova e zero secondi. In piu, quando serve:
## - "di_prima": un salvataggio di prima dell'albero degli elementi (R-COS-1454) non si converte, si mette da parte
##   con un altro nome (percorso_di_prima) e parte una partita nuova, dal prologo;
## - "rotti": i file che non si leggevano, messi da parte (un nome vuoto se lo spostamento non e riuscito), e
##   "recuperata": vero se la partita viene dal file nuovo o da una copia, falso se e una partita nuova.
## La vista dice al giocatore tutti e due i casi con una finestra.
static func carica() -> Dictionary:
	return carica_da(percorso_della_partita, percorso_di_prima)


## Come carica, da un file dato; "di_prima" e dove mettere da parte un salvataggio di prima dell'albero. Le prove lo
## usano con file loro, per non toccare il salvataggio vero.
static func carica_da(percorso: String, di_prima: String) -> Dictionary:
	var nuovo := _accanto(percorso, "_nuovo")
	var riserva := _accanto(percorso, "_riserva")
	var rotto := _accanto(percorso, "_rotto")
	var rotti: Array = []
	var letto_da := percorso
	var dati = _dati_di(percorso)
	if dati == null and FileAccess.file_exists(percorso):
		push_error("Il salvataggio non si legge: %s" % percorso.get_file())
		rotti.append(metti_da_parte(percorso, rotto))
	if dati == null:
		dati = _dati_di(nuovo)
		if dati != null:
			# Subito al suo posto: se restasse "nuovo", il prossimo salvataggio scriverebbe sopra la sola copia.
			letto_da = percorso if _sposta(nuovo, percorso) else nuovo
	# Poi le copie: la riserva, e per ultimo "_vecchio", che resta se la corrente manca mentre la riserva si sostituisce.
	for copia in [riserva, _accanto(percorso, "_vecchio")]:
		if dati == null:
			dati = _dati_di(copia)
			letto_da = copia
			if dati == null and FileAccess.file_exists(copia):
				push_error("La copia del salvataggio non si legge: %s" % copia.get_file())
				rotti.append(metti_da_parte(copia, rotto))
	# C'e solo il file nuovo, e non si legge (l'app chiusa durante il primo salvataggio): da parte e detto anche lui,
	# senno il salvataggio dopo lo scriverebbe sopra in silenzio. Accanto a un file intero invece non conta.
	if dati == null and FileAccess.file_exists(nuovo):
		push_error("Il salvataggio non si legge: %s" % nuovo.get_file())
		rotti.append(metti_da_parte(nuovo, rotto))
	var risultato := {"partita": Partita.new(), "secondi_via": 0.0}
	var di_prima_dell_albero: bool = dati != null and PartitaInDizionario.di_prima_dell_albero(dati)
	if di_prima_dell_albero:
		risultato["di_prima"] = metti_da_parte(letto_da, di_prima)
	elif dati != null:
		risultato["partita"] = Partita.da_dizionario(dati)
		risultato["secondi_via"] = maxf(0.0, Time.get_unix_time_from_system() - float(dati.get("istante", 0.0)))
	if not rotti.is_empty():
		risultato["rotti"] = rotti
		risultato["recuperata"] = dati != null and not di_prima_dell_albero
	return risultato


## I campi che ogni salvataggio ha avuto dal primo prototipo: un JSON senza non e una partita.
const CAMPI_DI_OGNI_PARTITA := ["versione", "fase", "numero_run", "livelli"]


## La partita scritta in un file, o null se il file non c'e, e vuoto, tronco o non e una partita. Si legge con
## un JSON suo: JSON.parse_string, su un testo rotto, scrive anche un errore nel registro di Godot.
static func _dati_di(percorso: String) -> Variant:
	if not FileAccess.file_exists(percorso):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(percorso)) != OK or not json.data is Dictionary \
			or not json.data.has_all(CAMPI_DI_OGNI_PARTITA):
		return null
	return json.data


## Sposta il salvataggio "percorso" in "di_prima", senza cancellarlo (R-COS-1454). Se li c'e gia un file messo da parte, il
## nuovo prende un numero: "_2", "_3" prima di ".json". Restituisce il percorso usato, o "" se non si e spostato.
static func metti_da_parte(percorso: String, di_prima: String) -> String:
	var dove := di_prima
	var n := 2
	while FileAccess.file_exists(dove):
		dove = di_prima.trim_suffix(".json") + "_%d.json" % n
		n += 1
	return dove if _sposta(percorso, dove) else ""


## "partita.json" e "_riserva" danno "partita_riserva.json".
static func _accanto(percorso: String, segno: String) -> String:
	return percorso.trim_suffix(".json") + segno + ".json"


## Cambia nome a un file; se a quel nome ce n'e gia uno, lo sostituisce.
static func _sposta(da: String, a: String) -> bool:
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(da), ProjectSettings.globalize_path(a)) == OK


static func _togli(percorso: String) -> void:
	if FileAccess.file_exists(percorso):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(percorso))


## L'ultima versione del gioco che il giocatore ha visto aprirsi, in un file a parte: non e
## stato della partita, e resta anche quando la partita ricomincia.
static var percorso_della_versione := "user://versione_vista.txt"


## L'ultima versione vista. Senza il file: "" se non c'e nemmeno una partita (prima
## installazione), "0.1" se la partita c'e, perche la 0.1 non scriveva questo file.
static func versione_vista() -> String:
	if FileAccess.file_exists(percorso_della_versione):
		return FileAccess.get_file_as_string(percorso_della_versione).strip_edges()
	return "0.1" if FileAccess.file_exists(percorso_della_partita) else ""


static func scrivi_versione_vista(versione: String) -> void:
	var file := FileAccess.open(percorso_della_versione, FileAccess.WRITE)
	if file != null:
		file.store_string(versione)
		file.close()


## Cancella la partita (per le prove a mano). Anche la riserva e il file nuovo: se restassero, la partita
## cancellata tornerebbe alla prossima apertura. I file messi da parte restano.
static func cancella() -> void:
	cancella_in(percorso_della_partita)


static func cancella_in(percorso: String) -> void:
	for file in [percorso, _accanto(percorso, "_nuovo"), _accanto(percorso, "_vecchio"), _accanto(percorso, "_riserva")]:
		_togli(file)

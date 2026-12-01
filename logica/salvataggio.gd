class_name Salvataggio
extends RefCounted
## Scrive e rilegge la partita in un file JSON. "user://" e la cartella dei dati del gioco, che
## Godot sceglie per ogni piattaforma: su Windows in AppData, su Android nella memoria dell'app,
## nel browser nello spazio del sito (IndexedDB).
##
## Il file tiene anche l'istante del salvataggio: alla riapertura la differenza con adesso e il
## tempo passato via, da cui si calcola il guadagno offline (Partita.applica_assenza).

const PERCORSO := "user://salvataggio.json"
## Dove si mette da parte un salvataggio di prima dell'albero degli elementi (R-COS-1454): non si converte, ma non si perde.
const PERCORSO_DI_PRIMA := "user://salvataggio_prima_dell_albero.json"


static func salva(partita: Partita) -> void:
	salva_con_istante(partita, Time.get_unix_time_from_system())


## Salva con un istante dato. Serve al codice della partita (CodiceDellaPartita): la partita importata
## tiene l'istante in cui il codice e stato fatto, e alla riapertura il tempo da allora conta come offline.
static func salva_con_istante(partita: Partita, istante: float) -> void:
	var dati := partita.a_dizionario()
	dati["istante"] = istante
	var file := FileAccess.open(PERCORSO, FileAccess.WRITE)
	if file == null:
		push_error("Salvataggio non riuscito: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(dati, "", false, true))
	file.close()


## Rilegge la partita. Restituisce {"partita": Partita, "secondi_via": float}; senza file, una
## partita nuova e zero secondi. Un salvataggio di prima dell'albero degli elementi (R-COS-1454) non si converte: si mette
## da parte con un altro nome (PERCORSO_DI_PRIMA), e parte una partita nuova, dal prologo; il risultato ha in piu
## "di_prima", il percorso del file messo da parte, e la vista lo dice al giocatore con una finestra.
static func carica() -> Dictionary:
	return carica_da(PERCORSO, PERCORSO_DI_PRIMA)


## Come carica, da un file dato; "di_prima" e dove mettere da parte un salvataggio di prima dell'albero. Le prove lo
## usano con file loro, per non toccare il salvataggio vero.
static func carica_da(percorso: String, di_prima: String) -> Dictionary:
	if not FileAccess.file_exists(percorso):
		return {"partita": Partita.new(), "secondi_via": 0.0}
	var testo := FileAccess.get_file_as_string(percorso)
	var dati = JSON.parse_string(testo)
	if not dati is Dictionary:
		push_error("Il salvataggio non si legge: si riparte da una partita nuova")
		return {"partita": Partita.new(), "secondi_via": 0.0}
	if PartitaInDizionario.di_prima_dell_albero(dati):
		return {"partita": Partita.new(), "secondi_via": 0.0, "di_prima": metti_da_parte(percorso, di_prima)}
	var via := maxf(0.0, Time.get_unix_time_from_system() - float(dati.get("istante", 0.0)))
	return {"partita": Partita.da_dizionario(dati), "secondi_via": via}


## Sposta il salvataggio "percorso" in "di_prima", senza cancellarlo (R-COS-1454). Se li c'e gia un file messo da parte, il
## nuovo prende un numero: "_2", "_3" prima di ".json". Restituisce il percorso usato.
static func metti_da_parte(percorso: String, di_prima: String) -> String:
	var dove := di_prima
	var n := 2
	while FileAccess.file_exists(dove):
		dove = di_prima.trim_suffix(".json") + "_%d.json" % n
		n += 1
	DirAccess.rename_absolute(ProjectSettings.globalize_path(percorso), ProjectSettings.globalize_path(dove))
	return dove


## L'ultima versione del gioco che il giocatore ha visto aprirsi, in un file a parte: non e
## stato della partita, e resta anche quando la partita ricomincia.
const PERCORSO_VERSIONE := "user://versione_vista.txt"


## L'ultima versione vista. Senza il file: "" se non c'e nemmeno una partita (prima
## installazione), "0.1" se la partita c'e, perche la 0.1 non scriveva questo file.
static func versione_vista() -> String:
	if FileAccess.file_exists(PERCORSO_VERSIONE):
		return FileAccess.get_file_as_string(PERCORSO_VERSIONE).strip_edges()
	return "0.1" if FileAccess.file_exists(PERCORSO) else ""


static func scrivi_versione_vista(versione: String) -> void:
	var file := FileAccess.open(PERCORSO_VERSIONE, FileAccess.WRITE)
	if file != null:
		file.store_string(versione)
		file.close()


static func cancella() -> void:
	if FileAccess.file_exists(PERCORSO):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PERCORSO))

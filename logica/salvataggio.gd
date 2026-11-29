class_name Salvataggio
extends RefCounted
## Scrive e rilegge la partita in un file JSON. "user://" e la cartella dei dati del gioco, che
## Godot sceglie per ogni piattaforma: su Windows in AppData, su Android nella memoria dell'app,
## nel browser nello spazio del sito (IndexedDB).
##
## Il file tiene anche l'istante del salvataggio: alla riapertura la differenza con adesso e il
## tempo passato via, da cui si calcola il guadagno offline (Partita.applica_assenza).

const PERCORSO := "user://salvataggio.json"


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
## partita nuova e zero secondi.
static func carica() -> Dictionary:
	if not FileAccess.file_exists(PERCORSO):
		return {"partita": Partita.new(), "secondi_via": 0.0}
	var testo := FileAccess.get_file_as_string(PERCORSO)
	var dati = JSON.parse_string(testo)
	if not dati is Dictionary:
		push_error("Il salvataggio non si legge: si riparte da una partita nuova")
		return {"partita": Partita.new(), "secondi_via": 0.0}
	var via := maxf(0.0, Time.get_unix_time_from_system() - float(dati.get("istante", 0.0)))
	return {"partita": Partita.da_dizionario(dati), "secondi_via": via}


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

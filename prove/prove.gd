extends SceneTree
## Il lanciatore delle prove delle regole, senza grafica. Si lanciano tutte dalla riga di comando:
##     godot --headless --path gioco --script res://prove/prove.gd
## Escono con il codice 0 se tutte riescono, 1 se una fallisce.
## Mentre si lavora se ne possono lanciare solo alcuni file, con "-- --solo=nome,nome": girano i file il cui nome
## contiene uno dei pezzi, l'uscita dice PARZIALE e non ha la riga "Prove riuscite:" della suite intera. Un pezzo che
## non trova nessun file e un errore (codice 2), non zero prove riuscite.
##
## Le prove stanno in file per tema (R-GEN-366, Proposta), elencati in FILE_DELLE_PROVE: il lanciatore li apre uno per
## uno, crea il loro oggetto con .new(self) e chiama la sua "esegui", che sta in base_delle_prove.gd e trova da sola
## le funzioni "prova_..." e "prove_..." del file, nell'ordine in cui sono scritte. Ogni file chiama il "controlla" di qui,
## cosi il conto delle riuscite e delle fallite e uno solo per tutti i file; per ogni file si stampa anche il
## suo conto. Un file di prove nuovo si chiama "prove_....gd" e si aggiunge all'elenco.
## Un errore del motore o dello script mentre girano le prove di un file e una prova fallita di quel file (la
## sentinella qui sotto, A-GEN-098); una prova che fa apposta un errore lo dichiara con con_errori_attesi.

## I file delle prove, nell'ordine in cui girano. L'ordine non cambia i risultati: ogni prova crea le sue
## partite, e i numeri a caso li tira con un seed fisso.
const FILE_DELLE_PROVE := [
	"res://prove/prove_dei_conti_di_base.gd",
	"res://prove/prove_dei_prezzi_in_elementi.gd",
	"res://prove/prove_della_scelta_e_della_massa.gd",
	"res://prove/prove_contro_il_simulatore.gd",
	"res://prove/prove_della_tavola_e_degli_album.gd",
	"res://prove/prove_della_strada_della_tavola.gd",
	"res://prove/prove_delle_schede.gd",
	"res://prove/prove_dei_moti_delle_voci.gd",
	"res://prove/prove_dello_schermo.gd",
	"res://prove/prove_della_run_3d.gd",
	"res://prove/prove_della_run_a_due_viste.gd",
	"res://prove/prove_della_fine_della_run.gd",
	"res://prove/prove_degli_eventi_e_del_tocco.gd",
	"res://prove/prove_achievement_degli_eventi.gd",
	"res://prove/prove_dei_nomi_descrittivi.gd",
	"res://prove/prove_del_capitolo_2.gd",
	"res://prove/prove_della_stella_intermedia.gd",
	"res://prove/prove_delle_righe_del_capitolo_2.gd",
	"res://prove/prove_del_capitolo_3.gd",
	"res://prove/prove_del_banco.gd",
	"res://prove/prove_del_banco_a_schermo.gd",
	"res://prove/prove_delle_esplosioni_del_capitolo_3.gd",
	"res://prove/prove_delle_righe_del_capitolo_3.gd",
	"res://prove/prove_della_ritaratura.gd",
	"res://prove/prove_dei_testi.gd",
	"res://prove/prove_del_codice_della_partita.gd",
	"res://prove/prove_delle_immagini_delle_voci.gd",
	"res://prove/prove_del_prologo.gd",
	"res://prove/prove_del_capitolo_4.gd",
	"res://prove/prove_del_capitolo_5.gd",
	"res://prove/prove_del_capitolo_6.gd",
	"res://prove/prove_del_capitolo_7.gd",
	"res://prove/prove_dell_aggiornamento.gd",
	"res://prove/prove_niente_di_prima.gd",
	"res://prove/prove_dei_potenziamenti.gd",
	"res://prove/prove_del_finale.gd",
	"res://prove/prove_dell_albero_degli_elementi.gd",
	"res://prove/prove_della_schermata_dell_albero.gd",
	"res://prove/prove_del_foglio_del_nodo.gd",
	"res://prove/prove_della_progressione_dell_albero.gd",
	"res://prove/prove_dei_nodi_nuovi.gd",
	"res://prove/prove_delle_schermate_impaginate.gd",
	"res://prove/prove_dei_fotogrammi.gd",
	"res://prove/prove_del_salvataggio.gd",
	"res://prove/prove_dei_colori_degli_oggetti.gd",
	"res://prove/prove_della_stella_che_invecchia.gd",
	"res://prove/prove_delle_finestre.gd",
	"res://prove/prove_degli_automatismi.gd",
]

var riuscite := 0
var fallite := 0


## La sentinella degli errori (A-GEN-098). Un errore dello script durante una prova (per esempio una funzione
## chiamata su null) ferma solo la funzione in cui avviene: Godot stampa "SCRIPT ERROR" e va avanti. Le prove
## che quella funzione doveva fare non si contano, ne riuscite ne fallite, e il totale scende senza che niente
## fallisca. Lo stesso per un errore del motore (una risorsa che non si carica, un carattere non importato).
## Per accorgersene il lanciatore registra presso Godot un Logger: e una classe del motore (da Godot 4.5) a cui
## Godot passa ogni errore che stampa, con _log_error. Qui ogni errore, tranne gli avvisi, finisce in un elenco;
## dopo ogni file di prove, un errore nuovo nell'elenco e una prova fallita.
class SentinellaDegliErrori extends Logger:
	## Gli errori non attesi, uno per riga: il messaggio, il file e la riga.
	var inattesi: Array[String] = []
	## Quanti errori attesi ha visto finora (con_errori_attesi).
	var attesi := 0
	## Il pezzo di testo dell'errore atteso, mentre gira una prova che lo aspetta; "" quando non se ne aspetta.
	var testo_atteso := ""
	## Godot puo chiamare _log_error da un altro thread (il disegno, il caricamento): il Mutex fa entrare un
	## thread alla volta, cosi due errori insieme non si rovinano l'elenco.
	var _chiave := Mutex.new()

	func _log_error(_funzione: String, file: String, riga: int, codice: String, spiegazione: String,
			_avvisa_l_editor: bool, tipo: int, _tracce: Array[ScriptBacktrace]) -> void:
		# Un avviso (push_warning, una risorsa che resta in memoria) non ferma niente: non e un errore.
		if tipo == ERROR_TYPE_WARNING:
			return
		# Per gli errori del motore "codice" e la condizione che non vale e "spiegazione" il messaggio; per
		# push_error e per gli errori dello script il messaggio sta in "codice". Si guardano tutti e due.
		var messaggio := (codice + " " + spiegazione).strip_edges()
		_chiave.lock()
		if testo_atteso != "" and messaggio.contains(testo_atteso):
			attesi += 1
		else:
			inattesi.append("%s (%s:%d)" % [messaggio, file, riga])
		_chiave.unlock()


var _sentinella := SentinellaDegliErrori.new()


func _initialize() -> void:
	# OS.add_logger aggiunge la sentinella ai Logger di Godot: da qui in poi riceve ogni errore.
	OS.add_logger(_sentinella)
	# Il primo fotogramma prima di ogni prova: e li che Godot da alla finestra la sua misura di partenza. Una prova che
	# la impostava prima (finestra.size = 720 x 1600) la perdeva al suo primo "await", e provava uno schermo quadrato.
	await process_frame
	var pezzi := pezzi_di_solo(OS.get_cmdline_user_args())
	var da_lanciare := file_da_lanciare(pezzi)
	if da_lanciare.is_empty():
		print("ERRORE di --solo: nessun file di prove contiene uno di questi pezzi: %s" % [", ".join(pezzi)])
		OS.remove_logger(_sentinella)
		quit(2)
		return
	prova_della_sentinella()
	prova_del_filtro()
	for percorso in da_lanciare:
		var inizio := Time.get_ticks_msec()
		var riuscite_prima := riuscite
		var fallite_prima := fallite
		var inattesi_prima := _sentinella.inattesi.size()
		# load() carica il file mentre il programma gira (preload vuole il percorso scritto per intero, e lo
		# carica prima); .new(self) crea l'oggetto delle prove e gli consegna il lanciatore.
		# Un file con un errore di scrittura non si puo creare: senza questo controllo il lanciatore si fermerebbe
		# senza chiamare quit(), e Godot resterebbe aperto. Cosi il file conta come una prova fallita.
		var script: GDScript = load(percorso)
		if script == null or not script.can_instantiate():
			controlla(false, "%s non si carica: ha un errore di scrittura" % percorso.get_file())
			continue
		var file_di_prove = script.new(self)
		# Un file che non eredita da base_delle_prove.gd non ha l'esegui che trova le prove: chiamarla fermerebbe il
		# lanciatore prima di quit(), e Godot resterebbe aperto. Cosi il file conta come una prova fallita.
		if not file_di_prove.has_method("funzioni_di_prova"):
			controlla(false, "%s non eredita da base_delle_prove.gd, e le sue prove non girano" % percorso.get_file())
			continue
		await file_di_prove.esegui()
		controlla_gli_errori_di(percorso.get_file(), inattesi_prima)
		print("%s: riuscite %d, fallite %d, %.2f s" % [percorso.get_file(), riuscite - riuscite_prima,
			fallite - fallite_prima, (Time.get_ticks_msec() - inizio) / 1000.0])
	prova_dell_elenco_dei_file()
	print("")
	print(riga_del_totale(pezzi, da_lanciare.size()))
	# La sentinella si toglie prima di uscire: gli avvisi e gli errori dell'uscita (le risorse ancora in memoria)
	# vengono dopo le prove e non sono loro.
	OS.remove_logger(_sentinella)
	quit(1 if fallite > 0 else 0)


## I pezzi di nome scritti in "--solo=nome,nome" tra gli argomenti dopo "--"; vuoto se non c'e.
func pezzi_di_solo(argomenti: PackedStringArray) -> PackedStringArray:
	var pezzi := PackedStringArray()
	for argomento in argomenti:
		if argomento.begins_with("--solo="):
			pezzi.append_array(argomento.trim_prefix("--solo=").split(",", false))
	return pezzi


## I file di prove da lanciare: tutti, o quelli il cui nome contiene uno dei pezzi, nell'ordine dell'elenco.
## Se un pezzo non trova nessun file torna vuoto: un nome sbagliato non deve sembrare una prova riuscita.
func file_da_lanciare(pezzi: PackedStringArray) -> Array:
	if pezzi.is_empty():
		return FILE_DELLE_PROVE
	for pezzo in pezzi:
		if not FILE_DELLE_PROVE.any(func(percorso): return (percorso as String).get_file().contains(pezzo)):
			return []
	return FILE_DELLE_PROVE.filter(func(percorso): return Array(pezzi).any(
		func(pezzo): return (percorso as String).get_file().contains(pezzo)))


## L'ultima riga: quella della suite intera, o quella di una parziale, che non deve potersi scambiare per la prima.
func riga_del_totale(pezzi: PackedStringArray, quanti: int) -> String:
	if pezzi.is_empty():
		return "Prove riuscite: %d, fallite: %d" % [riuscite, fallite]
	return "PARZIALE, %d file su %d: riuscite %d, fallite %d. La suite intera non e stata lanciata." % [
		quanti, FILE_DELLE_PROVE.size(), riuscite, fallite]


## Il filtro di --solo: che cosa lancia e che cosa scrive in fondo.
func prova_del_filtro() -> void:
	var pezzi := pezzi_di_solo(PackedStringArray(["altro", "--solo=colori,salvataggio"]))
	controlla(Array(pezzi) == ["colori", "salvataggio"], "--solo=a,b da i due pezzi: %s" % [pezzi])
	controlla(file_da_lanciare(PackedStringArray()) == FILE_DELLE_PROVE, "senza --solo girano tutti i file")
	controlla(file_da_lanciare(pezzi).size() == 2, "due pezzi, due file: %s" % [file_da_lanciare(pezzi)])
	controlla(file_da_lanciare(PackedStringArray(["colori", "nessuno_cosi"])).is_empty(),
		"un pezzo che non trova niente ferma tutto, anche accanto a uno giusto")
	controlla(riga_del_totale(PackedStringArray(), 42).begins_with("Prove riuscite: ")
			and not riga_del_totale(pezzi, 2).contains("Prove riuscite"),
		"solo la suite intera scrive la riga \"Prove riuscite:\"")


## Se durante le prove di un file la sentinella ha visto errori non attesi, il file ha una prova fallita, che dice
## quanti sono e i primi tre. Le prove che quegli errori hanno fermato non si sono contate: per questo non
## basta guardare le fallite.
func controlla_gli_errori_di(nome_del_file: String, inattesi_prima: int) -> void:
	var nuovi := _sentinella.inattesi.slice(inattesi_prima)
	if nuovi.is_empty():
		return
	controlla(false, "%s: %d errori del motore o dello script durante le prove, che fermano le prove senza farle fallire; i primi: %s"
		% [nome_del_file, nuovi.size(), "; ".join(nuovi.slice(0, 3))])


## Fa girare "prova" aspettando degli errori che contengono "testo": quelli non contano come falliti, e la
## funzione dice quanti sono, perche la prova controlli che siano proprio quelli che aspetta. Gli altri errori
## contano come sempre. Serve alle prove che passano dati sbagliati apposta a una funzione del motore che, oltre a
## rispondere, stampa un errore (per esempio un codice della partita rovinato, che non si decomprime).
func con_errori_attesi(prova: Callable, testo: String) -> int:
	var prima := _sentinella.attesi
	_sentinella.testo_atteso = testo
	prova.call()
	_sentinella.testo_atteso = ""
	return _sentinella.attesi - prima


## La sentinella vede gli errori (A-GEN-098). Qui gli errori si fanno apposta, e dopo si tolgono dall'elenco: non
## sono errori delle prove. Nell'uscita compaiono, e la riga stampata prima lo dice.
func prova_della_sentinella() -> void:
	print("Qui sotto quattro errori voluti: provano che il lanciatore vede gli errori durante le prove (A-GEN-098).")
	var prima := _sentinella.inattesi.size()
	_errore_dello_script_voluto()
	push_error("errore voluto del lanciatore delle prove")
	var visti := _sentinella.inattesi.size() - prima
	_sentinella.inattesi.resize(prima)
	controlla(visti == 2, "la sentinella vede un errore dello script e un errore del motore: ne ha visti %d su 2" % visti)
	var attesi := con_errori_attesi(func() -> void: push_error("errore atteso: prova del lanciatore"), "errore atteso")
	controlla(attesi == 1 and _sentinella.inattesi.size() == prima,
		"un errore atteso si conta tra gli attesi e non tra gli errori delle prove")
	con_errori_attesi(func() -> void: push_error("un altro errore, non quello atteso"), "errore atteso")
	visti = _sentinella.inattesi.size() - prima
	_sentinella.inattesi.resize(prima)
	controlla(visti == 1, "mentre si aspetta un errore, un errore diverso conta lo stesso tra quelli delle prove")
	print("Fine degli errori voluti.")


## Chiama una funzione su null: e l'errore dello script che ferma una prova a meta. Godot lo stampa e torna qui.
func _errore_dello_script_voluto() -> void:
	var niente = null
	niente.size()


## Ogni file "prove_....gd" della cartella e nell'elenco: un file dimenticato non girerebbe mai, e nessuno
## se ne accorgerebbe (R-GEN-366, Proposta).
func prova_dell_elenco_dei_file() -> void:
	var dimenticati := []
	# DirAccess.get_files_at da i nomi dei file di una cartella del progetto.
	for nome in DirAccess.get_files_at("res://prove"):
		if nome.begins_with("prove_") and nome.ends_with(".gd") and not FILE_DELLE_PROVE.has("res://prove/" + nome):
			dimenticati.append(nome)
	controlla(dimenticati.is_empty(), "ogni file di prove e nell'elenco del lanciatore, mancano: %s" % [dimenticati])
	# Le prove di un file le trova esegui() di base_delle_prove.gd: un file che riscrive esegui con un elenco
	# a mano torna al rischio di una prova dimenticata. source_code e il testo dello script.
	var con_un_elenco := FILE_DELLE_PROVE.filter(func(percorso): return (load(percorso) as GDScript).source_code.contains("\nfunc esegui("))
	controlla(con_un_elenco.is_empty(), "nessun file di prove riscrive esegui con un elenco a mano: %s" % [con_un_elenco])


func controlla(vero: bool, cosa: String) -> void:
	if vero:
		riuscite += 1
	else:
		fallite += 1
		print("FALLITA: " + cosa)


## Vero se a e b sono uguali a meno di una frazione del piu grande: solo relativo, perche un minimo assoluto
## renderebbe "vicini" due numeri piccolissimi qualunque (1e-13 e 9e-13). Con lo zero "vicini" vuol dire uguale a zero.
func vicini(a: float, b: float, tolleranza_relativa: float = 1e-9) -> bool:
	return absf(a - b) <= tolleranza_relativa * maxf(absf(a), absf(b))

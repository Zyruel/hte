extends "res://prove/base_delle_prove.gd"
## Le prove del salvataggio che non si perde: il file nuovo scritto a parte e messo al posto solo se si rilegge,
## la riserva (la copia del salvataggio di prima), il file rotto messo da parte.
##
## Usano solo file loro, nella cartella CARTELLA, e non toccano mai il salvataggio vero. I nomi accanto al file
## sono quelli che Salvataggio ricava dal suo: "_nuovo", "_vecchio", "_riserva" e "_rotto" prima di ".json".

const CARTELLA := "user://prove_del_salvataggio/"
const PERCORSO := CARTELLA + "partita.json"
const NUOVO := CARTELLA + "partita_nuovo.json"
const RISERVA := CARTELLA + "partita_riserva.json"
const VECCHIO := CARTELLA + "partita_vecchio.json"
const ROTTO := CARTELLA + "partita_rotto.json"
const ROTTO_2 := CARTELLA + "partita_rotto_2.json"
const DI_PRIMA := CARTELLA + "partita_di_prima.json"

## I percorsi veri del salvataggio e il tetto dei fotogrammi, mentre la scena gira sui file di prova.
var _percorsi_di_prima: Array = []


## Il file si scrive, si rilegge e non lascia il file nuovo in giro; al secondo salvataggio quello di prima resta.
func prova_del_salvataggio_e_della_riserva() -> void:
	_pulisci()
	controlla(_salva(5), "il primo salvataggio riesce")
	controlla(FileAccess.file_exists(PERCORSO) and not FileAccess.file_exists(NUOVO), "il file nuovo prende il posto")
	_salva(7)
	controlla(_run_in(PERCORSO) == 7 and _run_in(RISERVA) == 5, "il salvataggio di prima resta come riserva: %d e %d"
		% [_run_in(PERCORSO), _run_in(RISERVA)])
	var caricata := _carica()
	controlla(caricata["partita"].numero_run == 7 and not caricata.has("rotti"), "si apre l'ultimo, senza avvisi")
	_pulisci()


## Un file tronco (l'app chiusa mentre scriveva): si apre la riserva, il file rotto si mette da parte com'era.
func prova_del_file_tronco() -> void:
	var intero := _testo_di(9)
	for lungo in [1, intero.length() / 2, intero.length() - 1]:
		_pulisci()
		_salva(5)
		_salva(7)
		var tronco := intero.substr(0, lungo)
		_scrivi(PERCORSO, tronco)
		var caricata := _carica()
		controlla(caricata["partita"].numero_run == 5, "con il file di %d caratteri si apre la riserva: run %d"
			% [lungo, caricata["partita"].numero_run])
		controlla(caricata.get("rotti", []) == [ROTTO] and caricata.get("recuperata", false),
			"il risultato dice che il file era rotto e la partita si e salvata: %s" % [caricata.get("rotti", [])])
		controlla(FileAccess.file_exists(ROTTO) and FileAccess.get_file_as_string(ROTTO) == tronco,
			"il file rotto resta da parte, com'era")
		_salva(8)
		controlla(_run_in(RISERVA) == 5 and _run_in(PERCORSO) == 8, "il salvataggio dopo non tocca la riserva buona")
	# Senza riserva: partita nuova, ma detta.
	_pulisci()
	_scrivi(PERCORSO, intero.substr(0, intero.length() / 2))
	var senza := _carica()
	controlla(senza["partita"].numero_run == 1 and senza.get("rotti", []) == [ROTTO] and not senza.get("recuperata", true),
		"senza riserva parte una partita nuova, ma il file rotto e da parte e il risultato lo dice")
	_pulisci()


func prova_del_file_vuoto() -> void:
	_pulisci()
	_salva(5)
	_salva(7)
	_scrivi(PERCORSO, "")
	var caricata := _carica()
	controlla(caricata["partita"].numero_run == 5 and caricata.get("rotti", []) == [ROTTO],
		"un file vuoto si mette da parte e si apre la riserva")
	_pulisci()
	_scrivi(PERCORSO, "")
	caricata = _carica()
	controlla(caricata.get("rotti", []) == [ROTTO] and FileAccess.file_exists(ROTTO), "un file vuoto da solo si mette da parte")
	_pulisci()


## Rotti il file e la riserva: partita nuova, detta, e nessuno dei due si perde.
func prova_della_riserva_rotta() -> void:
	_pulisci()
	_scrivi(PERCORSO, "{\"versione\":2,")
	_scrivi(RISERVA, "non e un json")
	var caricata := _carica()
	controlla(caricata["partita"].numero_run == 1 and not caricata.get("recuperata", true), "rotti tutti e due: partita nuova")
	controlla(caricata.get("rotti", []) == [ROTTO, ROTTO_2] and FileAccess.get_file_as_string(ROTTO) == "{\"versione\":2,"
		and FileAccess.get_file_as_string(ROTTO_2) == "non e un json", "tutti e due i file restano da parte")
	# La riserva rotta con il file buono non si vede: si apre il file, e il salvataggio dopo la rifa.
	_pulisci()
	_salva(5)
	_scrivi(RISERVA, "rotta")
	caricata = _carica()
	controlla(caricata["partita"].numero_run == 5 and not caricata.has("rotti"), "con il file buono la riserva rotta non conta")
	_salva(6)
	controlla(_run_in(RISERVA) == 5, "il salvataggio dopo rifa la riserva")
	_pulisci()


## Un file rotto a gioco aperto non diventa la riserva: la riserva buona resta.
func prova_che_un_file_rotto_non_diventi_la_riserva() -> void:
	_pulisci()
	_salva(5)
	_salva(7)
	_scrivi(PERCORSO, "{")
	controlla(_salva(8), "il salvataggio riesce")
	controlla(_run_in(RISERVA) == 5 and _run_in(PERCORSO) == 8, "la riserva e quella buona: %d" % _run_in(RISERVA))
	_pulisci()


## Disco pieno: la scrittura si ferma a meta, con o senza un errore di Godot. Il file e la riserva restano.
func prova_del_disco_pieno() -> void:
	for dice_di_si in [false, true]:
		_pulisci()
		_salva(5)
		_salva(7)
		var a_meta := func(percorso: String, testo: String) -> bool:
			_scrivi(percorso, testo.substr(0, testo.length() / 2))
			return dice_di_si
		var riuscito := [true]
		con_errori_attesi(func(): riuscito[0] = Salvataggio.salva_in(PERCORSO, _partita_alla_run(8), 0.0, a_meta), "alvataggio")
		controlla(not riuscito[0], "il salvataggio a meta dice che non e riuscito")
		controlla(_run_in(PERCORSO) == 7 and _run_in(RISERVA) == 5, "il file e la riserva restano: %d e %d"
			% [_run_in(PERCORSO), _run_in(RISERVA)])
		controlla(not FileAccess.file_exists(NUOVO), "il file nuovo a meta si toglie")
	_pulisci()


## L'app chiusa tra la scrittura del file nuovo e il suo nome, in ognuno dei punti dove puo succedere.
func prova_della_chiusura_tra_la_scrittura_e_il_nome() -> void:
	# Il file nuovo scritto, niente ancora spostato: si apre quello di prima.
	_pulisci()
	_salva(5)
	_scrivi(NUOVO, _testo_di(7))
	var caricata := _carica()
	controlla(caricata["partita"].numero_run == 5 and not caricata.has("rotti"), "si apre il file, non quello a meta strada")
	# Il file gia diventato riserva, il nuovo non ancora al suo posto: si apre il nuovo, senza avvisi.
	_pulisci()
	_salva(5)
	DirAccess.rename_absolute(PERCORSO, RISERVA)
	_scrivi(NUOVO, _testo_di(7))
	caricata = _carica()
	controlla(caricata["partita"].numero_run == 7 and not caricata.has("rotti"), "si apre il file nuovo: run %d"
		% caricata["partita"].numero_run)
	controlla(_run_in(PERCORSO) == 7 and not FileAccess.file_exists(NUOVO), "il file nuovo prende il suo posto")
	# Il file nuovo a meta e il file intatto: si apre il file.
	_pulisci()
	_salva(5)
	_scrivi(NUOVO, "{\"versione\":2,")
	caricata = _carica()
	controlla(caricata["partita"].numero_run == 5 and not caricata.has("rotti"), "un file nuovo a meta non conta")
	# Solo la riserva: si apre lei.
	_pulisci()
	_salva(5)
	DirAccess.rename_absolute(PERCORSO, RISERVA)
	caricata = _carica()
	controlla(caricata["partita"].numero_run == 5 and not caricata.has("rotti"), "con la sola riserva si apre la riserva")
	_pulisci()


## Il salvataggio fatto mentre si gioca, un passo per fotogramma (R-GEN-557), interrotto dopo ognuno dei suoi passi: si
## riapre sempre una partita intera, quella di prima o quella nuova, senza avvisi.
func prova_della_chiusura_a_ogni_passo_del_salvataggio() -> void:
	var quanti := 0
	var fatti := 0
	while true:
		_pulisci()
		_salva(3)
		_salva(5)
		var a_passi := SalvataggioAPassi.new(PERCORSO, _partita_alla_run(7), 0.0)
		for i in quanti:
			a_passi.avanti()
		var finito := a_passi.esito == SalvataggioAPassi.Esito.RIUSCITO
		var caricata := _carica()
		var run: int = caricata["partita"].numero_run
		controlla(run == 7 if finito else run in [5, 7], "dopo %d passi si riapre la run 5 o la 7: %d" % [quanti, run])
		controlla(not caricata.has("rotti"), "dopo %d passi nessun file risulta rotto" % quanti)
		controlla(_salva(9) and _run_in(PERCORSO) == 9, "e il salvataggio dopo va come sempre")
		fatti += 1
		if finito:
			break
		quanti += 1
	controlla(fatti >= 7, "provati tutti i passi: %d" % fatti)
	_pulisci()


## Chi salva subito mentre un salvataggio e a meta (la chiusura, un codice importato) lo porta prima in fondo; chi
## cancella la partita lo lascia, o la riscriverebbe.
func prova_del_salvataggio_a_meta_con_un_altro_in_arrivo() -> void:
	var di_prima := Salvataggio.percorso_della_partita
	Salvataggio.percorso_della_partita = PERCORSO
	for passi in range(1, 7):
		_pulisci()
		_salva(5)
		Salvataggio.comincia(_partita_alla_run(7))
		for i in passi:
			Salvataggio.avanti()
		controlla(_salva(9) and not Salvataggio.in_corso(), "salvato a meta dell'altro, dopo %d passi" % passi)
		controlla(_run_in(PERCORSO) == 9 and _run_in(RISERVA) == 7, "resta l'ultimo, e l'altro come riserva: %d e %d"
			% [_run_in(PERCORSO), _run_in(RISERVA)])
		controlla(not FileAccess.file_exists(NUOVO) and not FileAccess.file_exists(VECCHIO), "senza file lasciati a meta")
	Salvataggio.comincia(_partita_alla_run(7))
	Salvataggio.avanti()
	Salvataggio.cancella_in(PERCORSO)
	controlla(not Salvataggio.in_corso() and not FileAccess.file_exists(PERCORSO) and not FileAccess.file_exists(NUOVO),
		"cancellata la partita, il salvataggio a meta non la riscrive")
	Salvataggio.percorso_della_partita = di_prima
	_pulisci()


## La corrente che manca mentre la riserva viene sostituita: il file e gia diventato "_vecchio", la riserva e tolta e il
## file nuovo e rimasto vuoto. La sola partita intera e il file di prima, e si apre lui.
func prova_del_file_di_prima_rimasto_a_meta() -> void:
	_pulisci()
	_salva(5)
	DirAccess.rename_absolute(PERCORSO, VECCHIO)
	_scrivi(NUOVO, "")
	var caricata := _carica()
	controlla(caricata["partita"].numero_run == 5 and not caricata.has("rotti"), "si apre il file di prima: run %d"
		% caricata["partita"].numero_run)
	controlla(_salva(6) and _run_in(PERCORSO) == 6, "e il salvataggio dopo va come sempre")
	# Rotto anche lui: partita nuova, ma detta.
	_pulisci()
	_scrivi(VECCHIO, "{")
	caricata = _carica()
	controlla(caricata["partita"].numero_run == 1 and caricata.get("rotti", []) == [ROTTO]
		and not caricata.get("recuperata", true), "un file di prima rotto non passa in silenzio")
	_pulisci()


## Il primo salvataggio interrotto a meta: c'e solo il file nuovo, e non si legge. Parte una partita nuova, ma detta, e
## il file si mette da parte, senno il salvataggio dopo lo scriverebbe sopra.
func prova_del_solo_file_nuovo_rotto() -> void:
	for testo in ["{\"versione\":2,", ""]:
		_pulisci()
		_scrivi(NUOVO, testo)
		var caricata := _carica()
		controlla(caricata["partita"].numero_run == 1 and caricata.get("rotti", []) == [ROTTO]
			and not caricata.get("recuperata", true), "solo il file nuovo, rotto: partita nuova, ma non in silenzio")
		controlla(FileAccess.file_exists(ROTTO) and FileAccess.get_file_as_string(ROTTO) == testo
			and not FileAccess.file_exists(NUOVO), "il file nuovo rotto resta da parte, com'era")
	_pulisci()


## L'ultimo cambio di nome non riesce, perche un altro programma tiene aperto il file nuovo: chi ha chiesto il
## salvataggio sa che non e riuscito, quindi il file di prima torna al suo posto e alla riapertura si apre lui.
## Su un altro sistema il cambio di nome riesce anche con il file aperto, e non c'e niente da provare.
func prova_del_nome_nuovo_che_non_si_puo_dare() -> void:
	if OS.get_name() != "Windows":
		return
	_pulisci()
	_salva(5)
	_salva(7)
	var tenuti := []
	var scrivi_e_tieni := func(percorso: String, testo: String) -> bool:
		_scrivi(percorso, testo)
		tenuti.append(FileAccess.open(percorso, FileAccess.READ))
		return true
	var riuscito := [true]
	con_errori_attesi(func(): riuscito[0] = Salvataggio.salva_in(PERCORSO, _partita_alla_run(8), 0.0, scrivi_e_tieni), "alvataggio")
	controlla(not riuscito[0], "il salvataggio dice che non e riuscito")
	controlla(_run_in(PERCORSO) == 7, "il file di prima e al suo posto: %d" % _run_in(PERCORSO))
	tenuti[0].close()
	var caricata := _carica()
	controlla(caricata["partita"].numero_run == 7 and not caricata.has("rotti"), "si apre la partita di prima: run %d"
		% caricata["partita"].numero_run)
	controlla(_salva(9) and _run_in(PERCORSO) == 9 and _run_in(RISERVA) == 7, "lasciato il file, si salva come sempre")
	_pulisci()


## Il secondo file rotto non copre il primo, e cancellare la partita toglie anche la riserva, il file nuovo e quello di
## prima: senza, la partita cancellata tornerebbe.
func prova_dei_rotti_e_della_cancellazione() -> void:
	_pulisci()
	_scrivi(PERCORSO, "primo")
	_carica()
	_scrivi(PERCORSO, "secondo")
	var caricata := _carica()
	controlla(caricata.get("rotti", []) == [ROTTO_2] and FileAccess.get_file_as_string(ROTTO) == "primo",
		"il secondo file rotto prende un numero")
	_salva(5)
	_salva(7)
	_scrivi(NUOVO, _testo_di(9))
	_scrivi(VECCHIO, _testo_di(9))
	Salvataggio.cancella_in(PERCORSO)
	caricata = _carica()
	controlla(caricata["partita"].numero_run == 1 and not caricata.has("rotti") and not FileAccess.file_exists(RISERVA)
		and not FileAccess.file_exists(NUOVO) and not FileAccess.file_exists(VECCHIO), "cancellata la partita non torna")
	controlla(FileAccess.file_exists(ROTTO), "i file messi da parte restano")
	_pulisci()


## Un JSON intero che non e una partita (niente versione o niente dei campi che ogni partita ha) e rotto come un file
## tronco: senno si aprirebbe una partita nuova, e due salvataggi dopo coprirebbero la riserva buona.
func prova_di_un_json_che_non_e_una_partita() -> void:
	for testo in ["{}", "{\"a\":1}", "{\"versione\":2}", "{\"fase\":0,\"numero_run\":3,\"livelli\":[]}"]:
		_pulisci()
		_salva(5)
		_salva(7)
		_scrivi(PERCORSO, testo)
		var caricata := _carica()
		controlla(caricata["partita"].numero_run == 5 and caricata.get("rotti", []) == [ROTTO] and not caricata.has("di_prima"),
			"%s non e una partita: si apre la riserva, e lo si dice" % testo)
		_salva(8)
		_salva(9)
		controlla(_run_in(RISERVA) == 8 and _run_in(PERCORSO) == 9, "e i salvataggi dopo vanno come sempre")
		_pulisci()
		_scrivi(PERCORSO, testo)
		caricata = _carica()
		controlla(caricata.get("rotti", []) == [ROTTO] and not caricata.get("recuperata", true),
			"%s da solo: partita nuova, ma non in silenzio" % testo)
	_pulisci()


## Un salvataggio vero del primo prototipo (commit 175d57a), con i soli campi di allora, si riconosce ancora: e di
## prima dell'albero, non rotto.
func prova_del_primo_formato() -> void:
	_pulisci()
	var zero := {"m": 0.0, "e": 0}
	_scrivi(PERCORSO, JSON.stringify({"versione": 1, "fase": 0, "idrogeno_dei_tap": 3.0, "livelli": [0, 0], "avviso": false,
		"secondi_di_run": 0.0, "numero_run": 12, "metallicita_totale": zero, "metallicita_spendibile": zero,
		"prodotto": {}, "speso": {}, "speso_dal_generatore": [], "elementi_totali": {}, "istante": 0.0}))
	var caricata := _carica()
	controlla(caricata.has("di_prima") and not caricata.has("rotti"), "il primo formato e di prima dell'albero, non rotto")
	_pulisci()


## Windows non lascia spostare un file che un altro programma tiene aperto, e per spostarne uno sopra un altro prima
## cancella quello che c'e. Se il file della partita e tenuto aperto, la riserva deve restare. Le prove lo tengono
## aperto da sole; su un altro sistema il cambio di nome riesce e non c'e niente da provare.
func prova_del_file_tenuto_aperto() -> void:
	if OS.get_name() != "Windows":
		return
	_pulisci()
	_salva(5)
	_salva(7)
	var tenuto := FileAccess.open(PERCORSO, FileAccess.READ)
	var riuscito := [true]
	con_errori_attesi(func(): riuscito[0] = _salva(8), "alvataggio")
	tenuto.close()
	controlla(not riuscito[0], "il salvataggio con il file tenuto aperto dice che non e riuscito")
	controlla(_run_in(PERCORSO) == 7 and _run_in(RISERVA) == 5, "il file e la riserva restano: %d e %d"
		% [_run_in(PERCORSO), _run_in(RISERVA)])
	controlla(_salva(9) and _run_in(PERCORSO) == 9 and _run_in(RISERVA) == 7, "lasciato il file, si salva come sempre")
	_pulisci()


## Nel gioco pubblico (in release) le opzioni di prova non valgono: --senza-salvataggio cancellerebbe la partita, le
## altre la cambiano e il salvataggio dopo la scrive. La riga di comando qui la da la prova, con sole opzioni che non
## toccano file: se la protezione mancasse, non succederebbe niente al salvataggio vero.
func prova_che_le_opzioni_di_prova_valgano_solo_in_debug() -> void:
	var riga_di_prima := OpzioniDiProva.della_riga
	var debug_di_prima := OpzioniDiProva.di_debug
	OpzioniDiProva.della_riga = PackedStringArray(["--scala=80"])
	for di_debug in [false, true]:
		OpzioniDiProva.di_debug = di_debug
		var scala := OpzioniDiProva.scala_del_gioco(100)
		controlla(scala == (80 if di_debug else 100), "con debug %s l'opzione della scala da %d" % [di_debug, scala])
	OpzioniDiProva.della_riga = riga_di_prima
	OpzioniDiProva.di_debug = debug_di_prima
	# Cio che le righe qui sopra non vedono: di serie si guarda la versione vera, e la riga di comando vera si legge
	# in un posto solo.
	var opzioni: String = (load("res://vista/opzioni_di_prova.gd") as GDScript).source_code
	controlla(opzioni.contains("static var di_debug := OS.is_debug_build()\n"), "di serie vale la versione del gioco")
	controlla(opzioni.count("OS.get_cmdline_user_args()") == 1, "la riga di comando si legge in un posto solo")


## La scena vera, su file di prova: un file rotto all'apertura arriva a schermo.
func prova_che_la_scena_dica_il_salvataggio_rotto() -> void:
	_pulisci()
	_salva_per_la_scena(5)
	DirAccess.rename_absolute(PERCORSO, RISERVA)
	_scrivi(PERCORSO, "{")
	var scena := await _apri_la_scena()
	var testo := _scritte_di(scena.finestre)
	controlla(scena.finestre.aperta() and testo.contains("Salvataggio rotto") and testo.contains(ROTTO.get_file()),
		"all'apertura la finestra del salvataggio rotto: %s" % testo)
	controlla(scena.partita.numero_run == 5, "e la partita e quella della riserva")
	_chiudi_la_scena(scena)


## Un codice importato che non si salva (il file nuovo non si puo scrivere) lo dice, e la partita di adesso resta.
func prova_che_la_scena_dica_l_importazione_non_riuscita() -> void:
	_pulisci()
	_salva_per_la_scena(5)
	var scena := await _apri_la_scena()
	scena.finestre.chiudi_tutte()
	# Una cartella al posto del file nuovo: la scrittura non riesce, come a disco pieno.
	DirAccess.make_dir_absolute(NUOVO)
	con_errori_attesi(func(): scena._sostituisci_la_partita(_partita_alla_run(9), 0.0), "alvataggio")
	for i in 2:
		await prove.process_frame
	var testo := _scritte_di(scena.finestre)
	controlla(scena.finestre.aperta() and testo.contains("Partita non importata"), "la finestra dell'importazione: %s" % testo)
	controlla(not scena._sostituita and _run_in(PERCORSO) == 5, "la partita di adesso resta, e la scena continua a salvarla")
	_chiudi_la_scena(scena)


## Un salvataggio che non riesce mentre si gioca lo dice la prima volta, non a ogni giro (R-GEN-510); torna a dirlo solo
## dopo un salvataggio riuscito e con le finestre chiuse, cosi le finestre uguali non si mettono in coda (R-GEN-511).
func prova_che_la_scena_dica_il_salvataggio_che_non_riesce() -> void:
	_pulisci()
	_salva_per_la_scena(5)
	var scena := await _apri_la_scena()
	scena.finestre.chiudi_tutte()
	# Una cartella al posto del file nuovo: la scrittura non riesce, come a disco pieno. Togliendola, si salva di nuovo.
	var rompi := func(): DirAccess.make_dir_absolute(NUOVO)
	var aggiusta := func(): DirAccess.remove_absolute(NUOVO)
	rompi.call()
	await _fai_il_giro_del_salvataggio(scena)
	var testo := _scritte_di(scena.finestre)
	controlla(scena.finestre.aperta() and testo.contains("La partita non si salva"), "la finestra la prima volta: %s" % testo)
	controlla(_run_in(PERCORSO) == 5, "sul disco resta la partita di prima")
	scena.finestre.chiudi()
	await _fai_il_giro_del_salvataggio(scena)
	con_errori_attesi(func(): scena._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT), "alvataggio")
	controlla(not scena.finestre.aperta(), "ai salvataggi dopo che non riescono non torna")
	aggiusta.call()
	await _fai_il_giro_del_salvataggio(scena)
	controlla(not scena.finestre.aperta(), "un salvataggio riuscito non apre niente")
	rompi.call()
	await _fai_il_giro_del_salvataggio(scena)
	controlla(scena.finestre.aperta(), "dopo un salvataggio riuscito un guasto nuovo si ridice")
	# Con la finestra ancora aperta, un altro giro riuscito e uno fallito non ne mettono una seconda in coda.
	aggiusta.call()
	await _fai_il_giro_del_salvataggio(scena)
	rompi.call()
	await _fai_il_giro_del_salvataggio(scena)
	scena.finestre.chiudi()
	controlla(not scena.finestre.aperta(), "con la finestra aperta non se ne mette un'altra in coda")
	# Anche il salvataggio di quando l'app va in secondo piano apre la finestra, se e il primo a non riuscire.
	aggiusta.call()
	await _fai_il_giro_del_salvataggio(scena)
	rompi.call()
	con_errori_attesi(func(): scena._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT), "alvataggio")
	controlla(scena.finestre.aperta(), "anche il salvataggio in secondo piano lo dice")
	aggiusta.call()
	_chiudi_la_scena(scena)


## F9 (cancella la partita) e F10 (un'ora via) nella scena vera, in release e in debug.
func prova_dei_tasti_di_prova() -> void:
	_pulisci()
	_salva_per_la_scena(5)
	var scena := await _apri_la_scena()
	var debug_di_prima := OpzioniDiProva.di_debug
	OpzioniDiProva.di_debug = false
	scena.finestre.chiudi_tutte()
	# Con la stella accesa: senza, l'ora via non apre finestre, e il controllo passerebbe comunque.
	scena.partita.tieni_premuto(scena.partita.soglia_di_innesco() / RegoleCapitolo1.TAP_AL_SECONDO)
	_premi(scena, KEY_F10)
	controlla(not scena.finestre.aperta(), "in release F10 non fa niente")
	_premi(scena, KEY_F9)
	controlla(_run_in(PERCORSO) == 5, "in release F9 non cancella la partita")
	OpzioniDiProva.di_debug = true
	_premi(scena, KEY_F10)
	controlla(scena.interfaccia._la_run.assenza.visible or scena.finestre.aperta(), "in debug F10 fa l'ora via")
	OpzioniDiProva.di_debug = debug_di_prima
	_chiudi_la_scena(scena)


## Il file rotto il giocatore lo vede scritto, e sa se la partita si e salvata.
func prova_della_finestra_del_salvataggio_rotto() -> void:
	for recuperata in [true, false]:
		var finestre := Finestre.new()
		prove.root.add_child(finestre)
		var ui := Interfaccia.new(Partita.new(), finestre)
		ui.call("mostra_il_salvataggio_rotto", [ROTTO], recuperata)
		var testo := _scritte_di(finestre)
		controlla(finestre.aperta() and testo.contains(ROTTO.get_file()), "la finestra dice il nome del file messo da parte")
		controlla(testo.contains("partita nuova") == (not recuperata), "e se si riparte da una partita nuova: %s" % testo)
		controlla(testo.contains("Il file rotto non è cancellato"), "con un file solo la frase e al singolare: %s" % testo)
		ui.free()
		finestre.free()
	# Due file messi da parte: la frase al plurale, con tutti e due i nomi.
	var finestre := Finestre.new()
	prove.root.add_child(finestre)
	var ui := Interfaccia.new(Partita.new(), finestre)
	ui.call("mostra_il_salvataggio_rotto", [ROTTO, ROTTO_2], false)
	var testo := _scritte_di(finestre)
	controlla(testo.contains("I file rotti non sono cancellati") and testo.contains(ROTTO.get_file())
		and testo.contains(ROTTO_2.get_file()), "con due file la frase e al plurale: %s" % testo)
	ui.free()
	finestre.free()


# ---------- aiuti ----------

func _partita_alla_run(run: int) -> Partita:
	var p := Partita.new()
	p.numero_run = run
	return p


func _testo_di(run: int) -> String:
	var d := _partita_alla_run(run).a_dizionario()
	d["istante"] = 0.0
	return JSON.stringify(d, "", false, true)


func _salva(run: int) -> bool:
	return Salvataggio.salva_in(PERCORSO, _partita_alla_run(run), 0.0)


## Il numero della run scritta in un file, o -1 se il file non c'e o non si legge.
func _run_in(percorso: String) -> int:
	if not FileAccess.file_exists(percorso):
		return -1
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(percorso)) != OK or not json.data is Dictionary:
		return -1
	return int(json.data.get("numero_run", -1))


## Carica dal file di prova: un file rotto scrive un errore nel registro di Godot, ed e atteso.
func _carica() -> Dictionary:
	var risultato := [{}]
	con_errori_attesi(func(): risultato[0] = Salvataggio.carica_da(PERCORSO, DI_PRIMA), "alvataggio")
	return risultato[0]


func _scrivi(percorso: String, testo: String) -> void:
	DirAccess.make_dir_recursive_absolute(CARTELLA)
	var f := FileAccess.open(percorso, FileAccess.WRITE)
	f.store_string(testo)
	f.close()


## La stella che invecchia nel gioco intero: gli spessori che si vedono arrivano alle scritte e ai tocchi, la pagina
## della fine riceve l'aspetto della stella di quel momento, anche a meta di un passaggio, e la frase della prima morte
## rossa e detta quando e a schermo (R-COS-2099, R-COS-2389, R-COS-2111).
func prova_della_stella_che_invecchia_nella_scena() -> void:
	var p := _partita_di_oggi()
	p.prologo = Prologo.gia_fatto(false)
	p.metallicita_totale = NumeroGrande.da(100.0)
	p.classe = Classi.MASSICCIA
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	for k in [1, 2, 3]:
		p.livelli[k] = 1
	Salvataggio.salva_in(PERCORSO, p, Time.get_unix_time_from_system())
	var scena := await _apri_la_scena()
	p = scena.partita
	var solida: StellaSolida = scena.stella_solida
	controlla(solida.visible and not solida.spessori().is_empty()
		and CameraDellaStella.spessori_di_adesso == solida.spessori(), "scritte e tocchi seguono gli spessori a schermo")
	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita())
	p.avviso = true
	for i in 2:
		await prove.process_frame
	var a_schermo := solida.spessori().duplicate()
	var d_arrivo := PackedFloat32Array(StellaCheInvecchia.spessori(p)["strati"])
	scena.interfaccia.fai_reset()
	var fine: FineDellaRun = scena.fine_della_run
	controlla(fine._stella != null and fine.contenuto["stella"].has("aspetto"), "la pagina ha l'aspetto della stella")
	if fine._stella != null:
		var sua := fine._stella.spessori()
		controlla(absf(sua[0] - a_schermo[0]) < 0.02 and absf(sua[0] - d_arrivo[0]) > 0.05,
			"la fine parte dalla stella com'era, a meta passaggio: %s, a schermo %s, d'arrivo %s" % [sua, a_schermo, d_arrivo])
	var frase := PaginaDellaFine.FRASE_DELLA_MORTE_ROSSA
	controlla(frase in fine.contenuto["frasi"] and not p.morte_rossa_detta, "durante l'esplosione non e ancora detta")
	fine._t = FineDellaRun.DURATA_DELLA_FINE
	fine._applica()
	for i in 2:
		await prove.process_frame
	controlla(p.morte_rossa_detta, "a schermo la frase e detta")
	fine.mostra(fine.contenuto, false)
	controlla(fine._stella != null and absf(fine._stella.spessori()[0] - a_schermo[0]) < 0.02,
		"riaprendo la pagina la stella e la stessa")
	for i in 3:
		await prove.process_frame
	_chiudi_la_scena(scena)
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()


## La Stella dopo automatica nella scena vera: dal reset principale.gd fa passare i 5 secondi, la pagina comincia il
## ritorno e la stella nuova si accende da sola (R-COS-2275).
func prova_della_partenza_dal_reset_al_ritorno() -> void:
	_pulisci()
	var p := _partita_alla_run(1)
	p.prologo = Prologo.gia_fatto(false)
	p.albero.livelli["rotazione"] = Albero.livello_massimo("rotazione")
	for id in ["reset_auto", "stella_dopo"]:
		p.albero.livelli[id] = 1
	p.classe = Classi.INTERMEDIA
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	Salvataggio.salva_in(PERCORSO, p, Time.get_unix_time_from_system())
	var scena := await _apri_la_scena()
	var partita: Partita = scena.partita
	var fine: FineDellaRun = scena.fine_della_run
	scena.finestre.chiudi_tutte()
	partita.avanza_con_acquisti(20000.0, true)
	scena._process(0.0)
	controlla(partita.numero_run == p.numero_run + 1 and partita.partenza_automatica >= 0.0 and fine.copre(),
		"il reset da solo apre la pagina e l'attesa: run %d, attesa %s" % [partita.numero_run, partita.partenza_automatica])
	fine.salta()
	var ritorno := false
	for i in 3000:
		scena._process(0.1)
		fine._process(0.1)
		ritorno = ritorno or fine.stato == FineDellaRun.Stato.RITORNO
		if partita.fase == Partita.Fase.ACCESA:
			break
	controlla(ritorno or not fine.copre(), "finita l'attesa la pagina torna alla nube")
	controlla(partita.fase == Partita.Fase.ACCESA, "e la stella nuova si accende: fase %s" % partita.fase)
	await prove.process_frame
	_chiudi_la_scena(scena)
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()


## Al reset la Stella dopo automatica aspetta chi legge la scheda di un nodo, e riprende quando la chiude; la stella
## coperta dalla pagina della fine non si muove.
func prova_della_partenza_che_aspetta_la_scheda_di_un_nodo() -> void:
	_pulisci()
	var p := _partita_alla_run(1)
	p.prologo = Prologo.gia_fatto(false)
	p.albero.livelli["stella_dopo"] = 1
	p.classe = Classi.INTERMEDIA
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	Salvataggio.salva_in(PERCORSO, p, Time.get_unix_time_from_system())
	var scena := await _apri_la_scena()
	var partita: Partita = scena.partita
	var fine: FineDellaRun = scena.fine_della_run
	scena.finestre.chiudi_tutte()
	partita.avanza_con_acquisti(20000.0, true)
	scena.interfaccia.fai_reset()
	fine.salta()
	scena._process(0.0)
	controlla(fine.stato == FineDellaRun.Stato.FINE and not scena.stella.animata, "sotto la pagina della fine la stella e ferma")
	scena.mostra("Albero")
	scena.schermate["Albero"].apri_la_scheda("innesco")
	controlla(partita.al_reset and scena.finestre.aperta(), "al reset si legge la scheda di un nodo")
	var attesa := partita.partenza_automatica
	for i in 20:
		scena._process(0.5)
	controlla(attesa > 0.0 and partita.partenza_automatica == attesa and partita.fase == Partita.Fase.INNESCO,
		"in dieci secondi di lettura l'attesa resta a %s: %s" % [attesa, partita.partenza_automatica])
	scena.finestre.chiudi()
	scena._process(0.5)
	controlla(partita.partenza_automatica < attesa, "chiusa la scheda, riprende")
	await prove.process_frame
	_chiudi_la_scena(scena)
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()


## Mentre la stella dice che cosa e arrivato gli eventi aspettano, e una seconda assenza si somma alla prima (R-COS-2408).
func prova_di_due_assenze_di_fila() -> void:
	_salva_per_la_scena(5)
	var scena := await _apri_la_scena()
	var partita: Partita = scena.partita
	scena.finestre.chiudi_tutte()
	partita.tieni_premuto(partita.soglia_di_innesco() / R.TAP_AL_SECONDO)
	var assenza: MentreEriVia = scena.interfaccia._la_run.assenza
	var prima := {"secondi_via": 3600.0, "secondi_contati": 3600.0, "secondi_di_run": 100.0, "avviso_arrivato": false,
		"guadagni": {"elio": NumeroGrande.da(30.0), "carbonio": NumeroGrande.da(5.0)}}
	assenza.mostra(prima)
	partita.eventi._comincia("Grumo di gas in caduta")
	var eventi := var_to_str(partita.eventi.stato)
	scena._process(1.0)
	controlla(scena.interfaccia.dice_l_assenza() and var_to_str(partita.eventi.stato) == eventi, "sotto Mentre eri via gli eventi aspettano")
	var dopo := prima.duplicate(true)
	dopo["guadagni"] = {"elio": NumeroGrande.da(12.0)}
	scena.interfaccia.mostra_offline(dopo)
	# Senza lo schermo la stella in 3D puo non esserci: allora lo dice la finestra.
	var strati: VistaStrati = scena.interfaccia._la_run.strati
	var detto := _scritte_di(scena.finestre) if scena.finestre.aperta() \
		else "%s +%s +%s" % [assenza._quanto.text, strati.arrivati["elio"].testo(), strati.arrivati["carbonio"].testo()]
	controlla(detto.contains(Interfaccia._durata(7200.0)) and detto.contains("+42") and detto.contains("+5"),
		"le due assenze si leggono insieme: %s" % detto)
	controlla(scena.finestre.aperta() != assenza.visible, "in un posto solo")
	var con_un_reset := dopo.duplicate()
	con_un_reset["supernove"] = [{}]
	var insieme := MentreEriVia.insieme(prima, con_un_reset)
	controlla(insieme["guadagni"].keys() == ["elio"] and insieme["guadagni"]["elio"].testo() == "12" and insieme["secondi_via"] == 7200.0,
		"chiusa la run nella seconda assenza, i guadagni della prima non sono della run di adesso")
	scena.finestre.chiudi_tutte()
	assenza.chiudi()
	scena._process(1.0)
	controlla(var_to_str(partita.eventi.stato) != eventi, "chiusa, gli eventi riprendono")
	# Con l'Albero davanti la run puo finire da sola: i guadagni detti sulla stella di prima non passano a quella nuova.
	var la_run: RunADueViste = scena.interfaccia._la_run
	assenza.mostra(prima)
	strati.arrivati = prima["guadagni"]
	scena.mostra("Albero")
	la_run._process(0.0)
	controlla(assenza.visible, "nella stessa run resta, anche con l'Albero davanti")
	scena.interfaccia.fai_reset()
	la_run._process(0.0)
	controlla(not assenza.visible and strati.arrivati.is_empty(), "nella run dopo non c'e piu")
	_chiudi_la_scena(scena)
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()


## Gli automatismi nella scena vera, con ogni scheda della barra davanti: la stella compra, fa il reset da sola e quella
## nuova si accende (R-COS-2271, R-COS-2051, R-COS-2275); la pagina della fine non copre la scheda.
func prova_degli_automatismi_con_ogni_scheda_davanti() -> void:
	for nome in ["Run", "Albero", "Album", "Tavola"]:
		_pulisci()
		var p := _partita_alla_run(1)
		p.prologo = Prologo.gia_fatto(false)
		p.albero.livelli["rotazione"] = Albero.livello_massimo("rotazione")
		for id in ["reset_auto", "stella_dopo"]:
			p.albero.livelli[id] = 1
		p.classe = Classi.INTERMEDIA
		p._nuova_run()
		p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
		Salvataggio.salva_in(PERCORSO, p, Time.get_unix_time_from_system())
		var scena := await _apri_la_scena()
		var partita: Partita = scena.partita
		var fine: FineDellaRun = scena.fine_della_run
		scena.finestre.chiudi_tutte()
		scena.mostra(nome)
		for i in 6000:
			if partita.numero_run > p.numero_run:
				break
			scena._process(0.5)
		controlla(partita.numero_run == p.numero_run + 1, "con %s davanti la stella finisce e fa il reset: run %d, livelli %s"
			% [nome, partita.numero_run, partita.livelli])
		controlla(fine.visible == (nome == "Run"), "la pagina della fine si vede solo nella Run, davanti c'e %s" % nome)
		fine.salta()
		for i in 3000:
			if partita.fase == Partita.Fase.ACCESA:
				break
			scena._process(0.1)
			fine._process(0.1)
		controlla(partita.fase == Partita.Fase.ACCESA, "con %s davanti la stella nuova si accende: fase %s"
			% [nome, partita.fase])
		scena.mostra("Run")
		fine._process(0.1)
		controlla(not fine.copre() or fine.stato == FineDellaRun.Stato.RITORNO,
			"tornando alla Run non c'e la pagina di una stella vecchia, da %s" % nome)
		await prove.process_frame
		_chiudi_la_scena(scena)
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()


## Una partita che la scena apre senza prologo e senza offline.
func _salva_per_la_scena(run: int) -> void:
	var p := _partita_alla_run(run)
	p.prologo = Prologo.gia_fatto(false)
	Salvataggio.salva_in(PERCORSO, p, Time.get_unix_time_from_system())


## La scena del gioco, con i percorsi puntati ai file di prova prima che si apra. La versione vista e quella di
## adesso, cosi le novita non si mettono davanti.
func _apri_la_scena() -> Node:
	_percorsi_di_prima = [Salvataggio.percorso_della_partita, Salvataggio.percorso_di_prima,
		Salvataggio.percorso_della_versione, Engine.max_fps]
	Salvataggio.percorso_della_partita = PERCORSO
	Salvataggio.percorso_di_prima = DI_PRIMA
	Salvataggio.percorso_della_versione = CARTELLA + "versione_vista.txt"
	Salvataggio.scrivi_versione_vista(ProjectSettings.get_setting("application/config/version", ""))
	var scena: Node = load("res://scene/principale.tscn").instantiate()
	# add_child fa partire _ready, che carica la partita: il file rotto scrive il suo errore qui.
	con_errori_attesi(func(): prove.root.add_child(scena), "alvataggio")
	for i in 3:
		await prove.process_frame
	return scena


## Il giro che salva ogni dieci secondi, senza aspettarli.
func _fai_il_giro_del_salvataggio(scena: Node) -> void:
	scena._dal_salvataggio = scena.OGNI_QUANTO_SALVARE
	con_errori_attesi(func(): scena._process(0.0), "alvataggio")
	# Il giro fa un passo per fotogramma.
	while Salvataggio.in_corso():
		con_errori_attesi(func(): scena._process(0.0), "alvataggio")
	for i in 2:
		await prove.process_frame


func _chiudi_la_scena(scena: Node) -> void:
	scena.free()
	# La scena aggancia lascia_scorrere all'albero dei nodi e non lo stacca: senza, resterebbe per le prove dopo.
	if prove.node_added.is_connected(Stile.lascia_scorrere):
		prove.node_added.disconnect(Stile.lascia_scorrere)
	Salvataggio.percorso_della_partita = _percorsi_di_prima[0]
	Salvataggio.percorso_di_prima = _percorsi_di_prima[1]
	Salvataggio.percorso_della_versione = _percorsi_di_prima[2]
	Engine.max_fps = _percorsi_di_prima[3]
	_pulisci()


func _premi(scena: Node, tasto: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = tasto
	evento.pressed = true
	scena._unhandled_key_input(evento)


## Tutte le scritte dentro un nodo, una di seguito all'altra.
func _scritte_di(nodo: Node) -> String:
	var testo := ""
	for n in nodo.find_children("*", "Control", true, false):
		if "text" in n:
			testo += String(n.text) + "\n"
	return testo


## Toglie i file delle prove uno per uno.
func _pulisci() -> void:
	DirAccess.make_dir_recursive_absolute(CARTELLA)
	# Anche la cartella che una prova mette al posto di un file.
	for nome in DirAccess.get_files_at(CARTELLA):
		DirAccess.remove_absolute(CARTELLA + nome)
	for nome in DirAccess.get_directories_at(CARTELLA):
		DirAccess.remove_absolute(CARTELLA + nome)

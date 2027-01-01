extends Node
## Le misure del gioco: quanto costa aggiornare ogni schermata, un fotogramma, l'apertura, un salvataggio, quanti nodi
## ci sono. Non e una prova (non si chiama "prove_..."), non entra nel gioco esportato (prove/* e escluso) e non si lancia a
## mano. Sul PC la lancia tools/godot_misura.py, che mette da parte il salvataggio vero e lo rimette, come
## tools/godot_guarda.py. Con la finestra, perche senza finestra Godot non disegna.
##     godot --path gioco res://prove/misura.tscn -- --stato=inizio|piena|capitolo5|massiccia --gioco-vero
## Sul telefono e la scena di partenza dell'APK di misura (tools/godot_misura_telefono.py, R-GEN-589). Per questo e una
## scena e non uno script da riga di comando: il Godot degli export non apre script da fuori.
## Ogni avvio misura una partita sola, cosi nessuna trova gia pronto cio che ha preparato un'altra. L'APK, che non riceve
## opzioni da fuori, le ha tutte (--stato=inizio,piena,...) e a ogni avvio passa alla seguente.
## Scrive "MISURE INIZIO", poi le misure, in righe corte perche il registro di Android taglia quelle lunghe:
##     MISURE <partita> <pezzo>/<pezzi> <un pezzo del JSON>
## e "MISURE FINE". Se qualcosa le rende non valide (la stella e finita, l'app e andata in pausa) lo dice in "guasti": in
## release gli errori degli script non si scrivono, e un numero falso sembrerebbe buono.
## In piu il salvataggio va in una cartella sua ("user://misura/"), e alla fine si toglie.
##
## Che cosa si misura, per ogni schermata, con la partita ferma (il _process di principale.gd spento):
## - "aggiorna": aggiorna() della schermata (per la Run interfaccia.aggiorna()), a partita ferma;
## - "quarto": il giro intero che principale.gd fa 4 volte al secondo (testi, sfondo, barra, stella), a partita ferma;
## - "in_gioco": lo stesso giro dopo un quarto di secondo di partita, e il suo passo piu lungo ("passo_peggiore"): il giro
##   e diviso in passi, uno per fotogramma, e quello e cio che si paga davvero in un fotogramma;
## - "comandi_di_disegno": quanti comandi riceve la scheda grafica in un fotogramma;
## - "ridisegni": quanti nodi si ridisegnano nel fotogramma dopo aggiorna(), in piu di un fotogramma senza, cioe
##   cio che aggiorna() ha chiesto di rifare a partita ferma. Zero vuol dire "una schermata ferma non rifa niente";
## - "ritemati": quanti nodi ricevono un cambio di tema (un colore rimesso uguale lo conta lo stesso);
## - "nodi": quanti nodi ha la schermata e quanti nuovi ne crea aggiorna() a partita ferma.
## Scegli la stella non segue la partita e ha misure sue ("scelta_..."), tutte di un fotogramma intero: la prima
## apertura e le seguenti, il cambio di fascia, un fotogramma con la stella che si ridisegna girando e uno con lei ferma.
## Cosi il Banco ("banco_..."): la prima apertura e le seguenti, il cambio di ricetta, un fotogramma con la spirale dei due
## corpi e uno a schermata ferma.
## Con --gioco-vero anche qualche secondo di gioco com'e per chi gioca ("gioco_vero"), a 60 al secondo: quanto lavora
## principale.gd in ogni fotogramma. Un telefono che lavora poco rallenta da solo per non consumare, e le misure a tutta
## velocita non lo vedono. Quanti fotogrammi si perdono non si conta qui: il gioco sa quando ne comincia uno, non quando lo
## schermo lo mostra, e uno cominciato tardi spesso arriva in tempo. Lo chiede ad Android lo strumento, mentre una
## schermata sta tra "GIOCO VERO <schermata>" e "GIOCO VERO FINE".

const CARTELLA := "user://misura"
const GIRI_DI_AGGIORNA := 40
const FOTOGRAMMI_DI_PROCESS := 300
const SALVATAGGI := 30
const APERTURE_DI_PAGINA := 10
const FOTOGRAMMI_DI_GIOCO_VERO := 420
## Le lettere di ogni riga delle misure: il registro di Android taglia a 1024 byte.
const LETTERE_PER_RIGA := 700
## Quale partita tocca al prossimo avvio, quando --stato ne dice piu di una.
const FILE_DEL_TURNO := "user://misura_turno.txt"

var _scena: Node
var _stato := "inizio"
var _ridisegni := 0
var _ritemati := 0
var _nati := 0
var _risultato := {}
var _guasti := []
var _run_misurata := 0


func _ready() -> void:
	var avvio := Time.get_ticks_msec()
	var argomenti := OS.get_cmdline_user_args()
	for argomento in argomenti:
		if argomento.begins_with("--stato="):
			_stato = _a_chi_tocca(argomento.get_slice("=", 1).split(","))
	print("MISURE INIZIO")
	# L'APK di misura e in release, dove le opzioni delle partite non valgono. Sono senza pericolo: il salvataggio di queste
	# partite sta in una cartella sua.
	OpzioniDiProva.di_debug = true
	DisplayServer.screen_set_keep_on(true)
	_risultato["motore_ms"] = avvio
	await _misura_la_partita("--gioco-vero" in argomenti)
	if not _guasti.is_empty():
		_risultato["guasti"] = _guasti
	_scrivi_il_risultato()
	print("MISURE FINE")
	get_tree().quit()


func _notification(che: int) -> void:
	# Lo schermo spento o una chiamata: i tempi misurati intorno non sono del gioco.
	if che == NOTIFICATION_APPLICATION_PAUSED:
		_guasti.append("l'app e andata in pausa")


func _a_chi_tocca(partite: PackedStringArray) -> String:
	if partite.size() == 1:
		return partite[0]
	var turno := FileAccess.get_file_as_string(FILE_DEL_TURNO).to_int() if FileAccess.file_exists(FILE_DEL_TURNO) else 0
	var file := FileAccess.open(FILE_DEL_TURNO, FileAccess.WRITE)
	file.store_string(str(turno + 1))
	file.close()
	return partite[turno % partite.size()]


## Una stella arrivata alla fine mostra altro, o fa il reset da sola: le misure prese cosi non sono di quella partita.
func _controlla_la_stella(quando: String) -> void:
	var p: Partita = _scena.partita
	if p.fase != Partita.Fase.ACCESA or p.arrivata_alla_fine() or p.numero_run != _run_misurata:
		_guasti.append("%s la stella e finita o la run e un'altra" % quando)


func _scrivi_il_risultato() -> void:
	var testo := JSON.stringify(_risultato)
	var pezzi := ceili(float(testo.length()) / LETTERE_PER_RIGA)
	for i in pezzi:
		print("MISURE %s %d/%d %s" % [_stato, i + 1, pezzi, testo.substr(i * LETTERE_PER_RIGA, LETTERE_PER_RIGA)])


## Una partita dall'apertura alla chiusura, con il suo salvataggio nella cartella delle misure.
func _misura_la_partita(anche_il_gioco_vero: bool) -> void:
	DirAccess.make_dir_recursive_absolute(CARTELLA)
	Salvataggio.percorso_della_partita = CARTELLA + "/salvataggio.json"
	Salvataggio.percorso_di_prima = CARTELLA + "/salvataggio_prima_dell_albero.json"
	Salvataggio.percorso_della_versione = CARTELLA + "/versione_vista.txt"
	_togli_i_miei_file()
	# La versione vista e quella di adesso: niente finestra delle novita.
	Salvataggio.scrivi_versione_vista(ProjectSettings.get_setting("application/config/version", ""))
	OpzioniDiProva.della_riga = PackedStringArray(_opzioni())
	await get_tree().process_frame
	var t0 := Time.get_ticks_usec()
	_scena = (load("res://scene/principale.tscn") as PackedScene).instantiate()
	get_tree().node_added.connect(_sul_nodo_nuovo)
	get_tree().root.add_child(_scena)
	# Giocare le run di prima dura secondi, su un telefono anche un minuto: il gioco lo prenderebbe per un'assenza.
	_scena._ultimo_istante = Time.get_unix_time_from_system()
	_run_misurata = _scena.partita.numero_run
	await get_tree().process_frame
	await get_tree().process_frame
	_risultato["apertura_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
	# Senza tetto ne vsync: i tempi dei fotogrammi sono del lavoro, non dell'attesa. Su Android il vsync resta, perche con
	# questo renderer Godot non lo spegne: li i fotogrammi interi contano anche l'attesa dello schermo.
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _aspetta(60)
	_scena.set_process(false)
	_risultato["nodi_all_apertura"] = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	await _misura_le_schermate()
	_controlla_la_stella("dopo le schermate")
	await _misura_il_process()
	_controlla_la_stella("dopo il fotogramma")
	_misura_il_salvataggio()
	if anche_il_gioco_vero:
		await _misura_il_gioco_vero()
		_controlla_la_stella("dopo il gioco vero")
	get_tree().node_added.disconnect(_sul_nodo_nuovo)
	_scena.free()
	_togli_i_miei_file()
	DirAccess.remove_absolute(CARTELLA)


## Le partite, con le stesse opzioni delle prove a mano (opzioni_di_prova.gd). "inizio" e la prima run con la stella
## accesa da un minuto; "piena" ha tutti i capitoli, tutti i nodi, la Tavola e gli album pieni, la ragnatela e il
## finale avanti, e una run accesa con qualche minuto di gioco; "capitolo5" e la run con piu cose a schermo, una stella
## intermedia con il compagno e il disco, e tutti i nodi; "massiccia" la stessa con la stella che ha piu generatori.
func _opzioni() -> Array:
	var opzioni := ["--senza-prologo"]
	if _stato == "piena":
		opzioni += ["--tutto-l-albero", "--riempi-album=pieni", "--tavola=piena", "--ragnatela=40:2:600",
			"--finale=40", "--totale=1000000", "--accesa", "--avanti=5"]
	elif _stato in ["capitolo5", "massiccia"]:
		var classe := Classi.INTERMEDIA if _stato == "capitolo5" else Classi.MASSICCIA
		opzioni += ["--run-giocate=40", "--totale=1000000000", "--capitolo-5", "--classe=" + classe, "--tutto-l-albero",
			"--compagno=Pulsar", "--accesa", "--avanti=6", "--disco=300:300:0.1"]
	else:
		opzioni += ["--accesa", "--avanti=1"]
	# Le opzioni valgono nell'ordine scritto: in coda, chiude anche le finestre che quelle di prima hanno aperto.
	return opzioni + ["--senza-finestre"]


func _togli_i_miei_file() -> void:
	if not DirAccess.dir_exists_absolute(CARTELLA):
		return
	for nome in DirAccess.get_files_at(CARTELLA):
		DirAccess.remove_absolute(CARTELLA + "/" + nome)


func _aspetta(quanti: int) -> void:
	for i in quanti:
		await get_tree().process_frame


# ---------- i conti di cio che si rifa ----------

func _sul_nodo_nuovo(nodo: Node) -> void:
	_nati += 1
	if nodo is CanvasItem:
		(nodo as CanvasItem).draw.connect(func(): _ridisegni += 1)
	if nodo is Control:
		(nodo as Control).theme_changed.connect(func(): _ritemati += 1)


# ---------- le schermate ----------

func _misura_le_schermate() -> void:
	var schermate: Dictionary = {}
	_risultato["schermate"] = schermate
	var ui = _scena.interfaccia
	_scena.mostra("Run")
	schermate["Run stella"] = await _misura_una(func(): ui.aggiorna(), func(): return ui)
	# La vista strati: la camera ferma in fondo. Con salta, non scrivendo posizione e destinazione: il _process del
	# giro dei testi (sotto) la riporterebbe da dove era partita.
	_scena.camera_della_run.salta(1)
	schermate["Run strati"] = await _misura_una(func(): ui.aggiorna(), func(): return ui)
	ui.apri_la_scheda(0)
	schermate["Run scheda generatore"] = await _misura_una(func(): ui.aggiorna(), func(): return _scena.finestre)
	_scena.finestre.chiudi_tutte()
	_scena.camera_della_run.salta(0)
	ui.apri_pannelli()
	schermate["Run elenco"] = await _misura_una(func(): ui.aggiorna(), func(): return ui)
	ui.indietro()

	for nome in ["Tavola", "Album", "Albero", "Ragnatela", "Futuro"]:
		var s = _scena.schermate[nome]
		_scena.mostra(nome)
		schermate[nome] = await _misura_una(func(): s.aggiorna(), func(): return s)
	var tavola = _scena.schermate["Tavola"]
	_scena.mostra("Tavola")
	tavola.apri_la_scheda("idrogeno")
	schermate["Tavola scheda"] = await _misura_una(func(): tavola.aggiorna(), func(): return tavola)
	tavola.chiudi_la_scheda()
	var album = _scena.schermate["Album"]
	_scena.mostra("Album")
	album._vai("Isotopi", "")
	schermate["Album aperto"] = await _misura_una(func(): album.aggiorna(), func(): return album)
	var voce := String(_scena.partita.album.voci_dell_album("Isotopi")[0]["nome"])
	album.apri_la_voce("Isotopi", voce)
	schermate["Album voce"] = await _misura_una(func(): album.aggiorna(), func(): return album)
	album.torna_all_elenco()
	_scena.mostra("Run")
	await _misura_la_scelta()
	await _misura_il_banco()


## Scegli la stella: aperta e chiusa piu volte, poi una fascia dopo l'altra, poi la stella che gira e la stella ferma.
## La stella della Run sotto si spegne come fa principale.gd a ogni fotogramma (qui il suo _process e fermo).
func _misura_la_scelta() -> void:
	# All'inizio della partita non c'e niente da scegliere, e la schermata non si apre.
	if SceltaDellaStella.fasce(_scena.partita).is_empty():
		return
	await _misura_le_aperture("scelta", _scena.interfaccia.apri_la_scelta)
	var pagina: PaginaDellaScelta = _scena.finestre._pagina
	_risultato["scelta_nodi"] = _conta_i_nodi(pagina)
	_risultato["scelta_fasce"] = pagina.asse.bersagli.size()
	var cambi := []
	var fasce: Array = pagina.asse.bersagli.keys()
	for i in GIRI_DI_AGGIORNA:
		var id: String = fasce[(i + 1) % fasce.size()]
		cambi.append(await _misura_un_fotogramma(func(): pagina.asse.bersagli[id].pressed.emit()))
	_risultato["scelta_cambio_di_fascia_ms"] = _mediana(cambi)
	# La stella finisce di crescere, poi gira a ogni fotogramma.
	await get_tree().create_timer(Stile.SECONDI_PER_CAMBIARE_STELLA * 2.0).timeout
	var gira := []
	for i in GIRI_DI_AGGIORNA:
		gira.append(await _misura_un_fotogramma(func(): pass))
	_risultato["scelta_fotogramma_che_gira_ms"] = _mediana(gira)
	pagina._grande.set_process(false)
	await _misura_la_pagina_ferma("scelta")


## Il Banco: aperto e chiuso piu volte, poi una ricetta dopo l'altra, poi un passo della spirale a ogni fotogramma (i
## corpi e l'orbita spostati, senza arrivare al tocco) e la schermata ferma.
func _misura_il_banco() -> void:
	# Prima del capitolo 3 il banco non c'e.
	if not _scena.partita.banco.aperto(_scena.partita):
		return
	await _misura_le_aperture("banco", _scena.interfaccia.apri_il_banco)
	var pagina: PaginaDelBanco = _scena.finestre._pagina
	_risultato["banco_nodi"] = _conta_i_nodi(pagina)
	_risultato["banco_ricette"] = pagina.caselle.size()
	var cambi := []
	var ricette: Array = pagina.caselle.keys()
	for i in GIRI_DI_AGGIORNA:
		var id: String = ricette[(i + 1) % ricette.size()]
		cambi.append(await _misura_un_fotogramma(func(): pagina.caselle[id].pressed.emit()))
	_risultato["banco_cambio_di_ricetta_ms"] = _mediana(cambi)
	var spirale := []
	for i in GIRI_DI_AGGIORNA:
		spirale.append(await _misura_un_fotogramma(func():
			pagina.avanzamento = float(i) / GIRI_DI_AGGIORNA
			pagina._metti_i_corpi()))
	_risultato["banco_fotogramma_della_spirale_ms"] = _mediana(spirale)
	await _misura_la_pagina_ferma("banco")


## Una schermata a tutto schermo aperta e chiusa piu volte: la prima apertura e la mediana delle altre.
func _misura_le_aperture(nome: String, apri: Callable) -> void:
	var aperture := []
	for i in APERTURE_DI_PAGINA + 1:
		_scena.finestre.chiudi_tutte()
		_scena._adatta_alla_fine()
		await _aspetta(10)
		aperture.append(await _misura_un_fotogramma(func():
			apri.call()
			_scena._adatta_alla_fine()))
	_risultato[nome + "_prima_apertura_ms"] = aperture[0]
	_risultato[nome + "_apertura_ms"] = _mediana(aperture.slice(1))


## Un fotogramma con la schermata ferma, poi la si chiude.
func _misura_la_pagina_ferma(nome: String) -> void:
	var ferma := []
	for i in GIRI_DI_AGGIORNA:
		ferma.append(await _misura_un_fotogramma(func(): pass))
	_risultato[nome + "_fotogramma_fermo_ms"] = _mediana(ferma)
	_scena.finestre.chiudi_tutte()
	_scena._adatta_alla_fine()


## Da "fai" alla fine del fotogramma in cui si vede.
func _misura_un_fotogramma(fai: Callable) -> float:
	var t := Time.get_ticks_usec()
	fai.call()
	await get_tree().process_frame
	return (Time.get_ticks_usec() - t) / 1000.0


## "aggiorna" e la funzione della schermata; "radice" il nodo di cui contare i discendenti.
func _misura_una(aggiorna: Callable, radice: Callable) -> Dictionary:
	await _aspetta(30)
	var misure := {}
	# Il primo aggiornamento dopo un cambio di schermata paga cio che si prepara la prima volta: non conta.
	aggiorna.call()
	await _aspetta(5)

	var di_base_ridisegni := 0
	var di_base_ritemati := 0
	var di_base_ms := []
	for i in GIRI_DI_AGGIORNA:
		_ridisegni = 0
		_ritemati = 0
		var t := Time.get_ticks_usec()
		await get_tree().process_frame
		di_base_ms.append((Time.get_ticks_usec() - t) / 1000.0)
		di_base_ridisegni += _ridisegni
		di_base_ritemati += _ritemati

	var ridisegni := 0
	var ritemati := 0
	var nati := 0
	var tempi := []
	var fotogrammi := []
	for i in GIRI_DI_AGGIORNA:
		_ridisegni = 0
		_ritemati = 0
		_nati = 0
		var t := Time.get_ticks_usec()
		aggiorna.call()
		tempi.append((Time.get_ticks_usec() - t) / 1000.0)
		await get_tree().process_frame
		fotogrammi.append((Time.get_ticks_usec() - t) / 1000.0)
		ridisegni += _ridisegni
		ritemati += _ritemati
		nati += _nati
	misure["aggiorna_ms"] = _mediana(tempi)
	misure["fotogramma_con_aggiorna_ms"] = _mediana(fotogrammi)
	misure["fotogramma_senza_ms"] = _mediana(di_base_ms)
	misure["ridisegni"] = float(ridisegni - di_base_ridisegni) / GIRI_DI_AGGIORNA
	misure["ritemati"] = float(ritemati - di_base_ritemati) / GIRI_DI_AGGIORNA
	misure["nodi_creati"] = float(nati) / GIRI_DI_AGGIORNA
	misure["nodi"] = _conta_i_nodi(radice.call())

	# Il giro dei testi di principale.gd, a partita ferma e con un quarto di secondo di gioco.
	misure["quarto_fermo_ms"] = (await _misura_il_giro(0.0))[0]
	var in_gioco := await _misura_il_giro(0.25)
	misure["quarto_in_gioco_ms"] = in_gioco[0]
	misure["passo_peggiore_ms"] = in_gioco[1]
	misure["comandi_di_disegno"] = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	return misure


## Il giro dei testi, che principale.gd divide in passi e fa uno per fotogramma: quanto costa tutto, e il suo passo piu
## lungo, che e cio che cade in un fotogramma solo. "secondi" di partita prima di ogni giro.
func _misura_il_giro(secondi: float) -> Array:
	var giri := []
	var peggiori := []
	for i in GIRI_DI_AGGIORNA:
		if secondi > 0.0:
			_scena.partita.avanza(secondi)
		var tutto := 0.0
		var peggiore := 0.0
		for passo: Callable in _scena._passi_del_giro():
			var t := Time.get_ticks_usec()
			passo.call()
			var suo := (Time.get_ticks_usec() - t) / 1000.0
			tutto += suo
			peggiore = maxf(peggiore, suo)
		giri.append(tutto)
		peggiori.append(peggiore)
		await get_tree().process_frame
	return [_mediana(giri), _mediana(peggiori)]


func _conta_i_nodi(radice: Node) -> int:
	return radice.find_children("*", "Node", true, false).size() + 1


# ---------- il fotogramma di principale.gd ----------

func _misura_il_process() -> void:
	_scena.mostra("Run")
	await _aspetta(10)
	var tempi := []
	for i in FOTOGRAMMI_DI_PROCESS:
		_scena._dall_aggiornamento = -1.0e9
		_scena._dal_salvataggio = -1.0e9
		_scena._ultimo_istante = Time.get_unix_time_from_system()
		var t := Time.get_ticks_usec()
		_scena._process(1.0 / 60.0)
		tempi.append((Time.get_ticks_usec() - t) / 1000.0)
	_risultato["process_ms"] = _mediana(tempi)


# ---------- il gioco com'e per chi gioca ----------

## Le schermate che lavorano di piu, con il tetto dei fotogrammi e il risparmio del gioco rimessi com'erano.
func _misura_il_gioco_vero() -> void:
	var misure := {}
	_risultato["gioco_vero"] = misure
	Engine.max_fps = ProjectSettings.get_setting("application/run/max_fps")
	OS.low_processor_usage_mode = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	_scena.mostra("Run")
	_scena.camera_della_run.salta(0)
	misure["Run stella"] = await _gioca_e_misura("Run stella")
	_scena.camera_della_run.salta(1)
	misure["Run strati"] = await _gioca_e_misura("Run strati")
	_scena.interfaccia.apri_l_elenco()
	misure["Run elenco"] = await _gioca_e_misura("Run elenco")
	_scena.finestre.chiudi_tutte()
	_scena.mostra("Albero")
	misure["Albero"] = await _gioca_e_misura("Albero")


## Il _process di principale.gd resta fermo e lo si chiama da qui, una volta a fotogramma, per contarne il tempo.
func _gioca_e_misura(schermata: String) -> Dictionary:
	_scena._ultimo_istante = Time.get_unix_time_from_system()
	var lavoro := []
	var disegnati := 0
	# Il primo mezzo secondo paga il cambio di schermata: non conta.
	for i in FOTOGRAMMI_DI_GIOCO_VERO + 30:
		if i == 30:
			print("GIOCO VERO " + schermata)
			disegnati = Engine.get_frames_drawn()
		await get_tree().process_frame
		var t := Time.get_ticks_usec()
		_scena._process(get_process_delta_time())
		if i >= 30:
			lavoro.append((Time.get_ticks_usec() - t) / 1000.0)
	print("GIOCO VERO FINE")
	return {"lavoro_ms": _mediana(lavoro), "lavoro_99_ms": _quasi_il_massimo(lavoro), "lavoro_max_ms": lavoro.max(),
		# A basso consumo una schermata ferma non si ridisegna: un fotogramma che non c'e non e perso.
		"disegnati_su_cento": 100.0 * (Engine.get_frames_drawn() - disegnati) / FOTOGRAMMI_DI_GIOCO_VERO}


## Il valore che solo un fotogramma su cento supera.
func _quasi_il_massimo(valori: Array) -> float:
	var ordinati := valori.duplicate()
	ordinati.sort()
	return ordinati[ordinati.size() * 99 / 100]


# ---------- il salvataggio ----------

func _misura_il_salvataggio() -> void:
	var p: Partita = _scena.partita
	var interi := []
	for i in SALVATAGGI:
		var t := Time.get_ticks_usec()
		var riuscito := Salvataggio.salva(p)
		interi.append((Time.get_ticks_usec() - t) / 1000.0)
		if not riuscito:
			_guasti.append("un salvataggio non e riuscito")
	var percorso := Salvataggio.percorso_della_partita
	_risultato["salvataggio_ms"] = _mediana(interi)
	_risultato["salvataggio_max_ms"] = interi.max()
	_risultato["salvataggio_passo_peggiore_ms"] = _passo_peggiore_del_salvataggio(p)
	_risultato["salvataggio_byte"] = FileAccess.get_file_as_string(percorso).length()
	# I pezzi, per sapere dove va il tempo.
	var dati: Dictionary
	_risultato["salvataggio_dizionario_ms"] = _ripeti(func(): dati = p.a_dizionario())
	dati = p.a_dizionario()
	var testo := JSON.stringify(dati, "", false, true)
	_risultato["salvataggio_testo_ms"] = _ripeti(func(): JSON.stringify(dati, "", false, true))
	_risultato["salvataggio_rilettura_ms"] = _ripeti(func(): Salvataggio._dati_di(percorso))
	var accanto := CARTELLA + "/solo_scrittura.json"
	_risultato["salvataggio_scrittura_ms"] = _ripeti(func(): Salvataggio._scrivi_il_file(accanto, testo))


## Il passo piu lungo di un salvataggio fatto mentre si gioca, un passo per fotogramma.
func _passo_peggiore_del_salvataggio(p: Partita) -> float:
	var peggiori := []
	for i in SALVATAGGI:
		var t := Time.get_ticks_usec()
		Salvataggio.comincia(p)
		var peggiore := (Time.get_ticks_usec() - t) / 1000.0
		while Salvataggio.in_corso():
			t = Time.get_ticks_usec()
			if Salvataggio.avanti() == SalvataggioAPassi.Esito.NON_RIUSCITO:
				_guasti.append("un salvataggio a passi non e riuscito")
			peggiore = maxf(peggiore, (Time.get_ticks_usec() - t) / 1000.0)
		peggiori.append(peggiore)
	return _mediana(peggiori)


func _ripeti(fai: Callable) -> float:
	var tempi := []
	for i in SALVATAGGI:
		var t := Time.get_ticks_usec()
		fai.call()
		tempi.append((Time.get_ticks_usec() - t) / 1000.0)
	return _mediana(tempi)


func _mediana(valori: Array) -> float:
	var ordinati := valori.duplicate()
	ordinati.sort()
	return ordinati[ordinati.size() / 2]

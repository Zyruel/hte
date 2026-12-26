extends SceneTree
## Le misure del gioco: quanto costa aggiornare ogni schermata, un fotogramma, l'apertura, un salvataggio, quanti nodi
## ci sono. Non e una prova (non si chiama "prove_..."), non entra negli export (prove/* e escluso) e non si lancia a
## mano: lo lancia tools/godot_misura.py, che mette da parte il salvataggio vero e lo rimette, come
## tools/godot_guarda.py. Con la finestra, perche senza finestra Godot non disegna.
##     godot --path gioco --script res://prove/misura.gd -- --stato=inizio|piena
## In piu il salvataggio va in una cartella sua ("user://misura/"), e alla fine si toglie.
##
## Che cosa si misura, per ogni schermata, con la partita ferma (il _process di principale.gd spento):
## - "aggiorna": aggiorna() della schermata (per la Run interfaccia.aggiorna()), a partita ferma;
## - "quarto": il blocco intero che principale.gd fa 4 volte al secondo (aggiorna, sfondo, barra, stella), a partita
##   ferma; lo si fa partire con _process(0), senza far passare il tempo;
## - "in_gioco": lo stesso blocco dopo un quarto di secondo di partita, cioe cio che si paga davvero mentre si gioca;
## - "ridisegni": quanti nodi si ridisegnano nel fotogramma dopo aggiorna(), in piu di un fotogramma senza, cioe
##   cio che aggiorna() ha chiesto di rifare a partita ferma. Zero vuol dire "una schermata ferma non rifa niente";
## - "ritemati": quanti nodi ricevono un cambio di tema (un colore rimesso uguale lo conta lo stesso);
## - "nodi": quanti nodi ha la schermata e quanti nuovi ne crea aggiorna() a partita ferma.
## Scegli la stella non segue la partita e ha misure sue ("scelta_..."), tutte di un fotogramma intero: la prima
## apertura e le seguenti, il cambio di fascia, un fotogramma con la stella che si ridisegna girando e uno con lei ferma.
## Cosi il Banco ("banco_..."): la prima apertura e le seguenti, il cambio di ricetta, un fotogramma con la spirale dei due
## corpi e uno a schermata ferma.

const CARTELLA := "user://misura"
const GIRI_DI_AGGIORNA := 40
const FOTOGRAMMI_DI_PROCESS := 300
const SALVATAGGI := 30
const APERTURE_DI_PAGINA := 10

var _scena: Node
var _stato := "inizio"
var _ridisegni := 0
var _ritemati := 0
var _nati := 0
var _risultato := {}


func _initialize() -> void:
	var avvio := Time.get_ticks_msec()
	for argomento in OS.get_cmdline_user_args():
		if argomento.begins_with("--stato="):
			_stato = argomento.get_slice("=", 1)
	DirAccess.make_dir_recursive_absolute(CARTELLA)
	Salvataggio.percorso_della_partita = CARTELLA + "/salvataggio.json"
	Salvataggio.percorso_di_prima = CARTELLA + "/salvataggio_prima_dell_albero.json"
	Salvataggio.percorso_della_versione = CARTELLA + "/versione_vista.txt"
	_togli_i_miei_file()
	# La versione vista e quella di adesso: niente finestra delle novita.
	Salvataggio.scrivi_versione_vista(ProjectSettings.get_setting("application/config/version", ""))
	OpzioniDiProva.della_riga = PackedStringArray(_opzioni())
	await process_frame
	var t0 := Time.get_ticks_usec()
	_scena = (load("res://scene/principale.tscn") as PackedScene).instantiate()
	node_added.connect(_sul_nodo_nuovo)
	root.add_child(_scena)
	await process_frame
	await process_frame
	_risultato["apertura_ms"] = (Time.get_ticks_usec() - t0) / 1000.0
	_risultato["motore_ms"] = avvio
	# Senza tetto ne vsync: i tempi dei fotogrammi sono del lavoro, non dell'attesa.
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _aspetta(60)
	_scena.set_process(false)
	_risultato["nodi_all_apertura"] = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	await _misura_le_schermate()
	await _misura_il_process()
	_misura_il_salvataggio()
	_togli_i_miei_file()
	DirAccess.remove_absolute(CARTELLA)
	print("MISURE " + JSON.stringify(_risultato))
	quit()


## Le due partite, con le stesse opzioni delle prove a mano (opzioni_di_prova.gd). "inizio" e la prima run con la stella
## accesa da un minuto; "piena" ha tutti i capitoli, tutti i nodi, la Tavola e gli album pieni, la ragnatela e il
## finale avanti, e una run accesa con qualche minuto di gioco.
func _opzioni() -> Array:
	var opzioni := ["--senza-prologo"]
	if _stato == "piena":
		opzioni += ["--tutto-l-albero", "--riempi-album=pieni", "--tavola=piena", "--ragnatela=40:2:600",
			"--finale=40", "--totale=1000000", "--accesa", "--avanti=5"]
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
		await process_frame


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
	# La stella finisce di crescere, poi a ogni fotogramma fa il suo passo del giro.
	await create_timer(Stile.SECONDI_PER_CAMBIARE_STELLA * 2.0).timeout
	var gira := []
	for i in GIRI_DI_AGGIORNA:
		gira.append(await _misura_un_fotogramma(func():
			pagina._grande._dall_ultimo_passo = Stile.PASSO_DEL_GIRO_DELLA_SFERA))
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
	await process_frame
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
		await process_frame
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
		await process_frame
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

	# Il blocco del quarto di secondo di principale.gd, a partita ferma e con un quarto di secondo di gioco.
	misure["quarto_fermo_ms"] = await _misura_il_quarto(0.0)
	misure["quarto_in_gioco_ms"] = await _misura_il_quarto(0.25)
	return misure


## Il giro dei testi di principale._process: lo si fa partire con il suo contatore gia pieno, delta 0 perche il tempo
## non passi e niente salvataggio. "secondi" di partita prima di ogni giro.
func _misura_il_quarto(secondi: float) -> float:
	var tempi := []
	for i in GIRI_DI_AGGIORNA:
		if secondi > 0.0:
			_scena.partita.avanza(secondi)
		_scena._dall_aggiornamento = 1.0
		_scena._dal_salvataggio = -1.0e9
		_scena._ultimo_istante = Time.get_unix_time_from_system()
		var t := Time.get_ticks_usec()
		_scena._process(0.0)
		tempi.append((Time.get_ticks_usec() - t) / 1000.0)
		await process_frame
	return _mediana(tempi)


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


# ---------- il salvataggio ----------

func _misura_il_salvataggio() -> void:
	var p: Partita = _scena.partita
	var interi := []
	for i in SALVATAGGI:
		var t := Time.get_ticks_usec()
		var riuscito := Salvataggio.salva(p)
		interi.append((Time.get_ticks_usec() - t) / 1000.0)
		assert(riuscito)
	var percorso := Salvataggio.percorso_della_partita
	_risultato["salvataggio_ms"] = _mediana(interi)
	_risultato["salvataggio_max_ms"] = interi.max()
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

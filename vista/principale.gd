extends Node
## Il punto di partenza: carica la partita, mette insieme la stella e l'interfaccia, fa passare il
## tempo e salva. E il solo posto dove logica e vista si incontrano.
## Per le prove a mano ci sono le opzioni dalla riga di comando dopo "--" (--senza-salvataggio, --schermata=NOME,
## --run-giocate=N e le altre): stanno, con il loro elenco, in opzioni_di_prova.gd.
##
## Lo schermo e fatto a strati (CanvasLayer: un livello di disegno, il numero piu alto sta sopra):
##   la stella in 3D, sotto tutto, nello spazio libero tra la striscia e i generatori (R-COS-772);
##   livello 1: la Run (interfaccia.gd), con i pannelli attorno alla stella;
##   livello 2: le schermate della barra (Tavola, Album, Albero, Ragnatela, Futuro) e la barra stessa; durante il
##   prologo anche il prologo, sotto la fascia nera in alto;
##   livello 3: le finestre;
##   livello 4: il Grande Freddo e le pagine dell'orologio delle decadi, sopra tutto.

## Ogni quanto si salva, in secondi, oltre che alla chiusura e quando l'app va in secondo piano.
const OGNI_QUANTO_SALVARE := 10.0
## Ogni quanto si rinfrescano i testi: quattro volte al secondo (R-GEN-320).
const OGNI_QUANTO_AGGIORNARE := 0.25
## Un salto di tempo piu lungo di questo fra due fotogrammi vuol dire che il gioco era fermo (app
## in secondo piano, scheda del browser nascosta): si conta come assenza, con il guadagno offline.
const SALTO_DA_ASSENZA := 5.0

var partita: Partita
var stella: Stella
## La stella accesa (R-COS-1991): un solido, nella stessa finestra 3D della nube, con la sua camera.
var stella_solida := StellaSolida.new()
var camera_della_run := CameraDellaStella.new()
## Il riquadro dove si disegna la stella: un SubViewportContainer mostra sullo schermo cio che
## disegna la sua SubViewport, una finestra 3D a parte. Cosi la scena 3D e grande solo quanto lo
## spazio libero, e si disegnano meno pixel (R-GEN-320).
var _contenitore_della_stella := SubViewportContainer.new()
## Lo sfondo della Run, dietro la stella: i resti delle stelle chiuse (R-COS-815, R-COS-847 - R-COS-851).
var sfondo: SfondoGalassia
## La meta lontana del disco del capitolo 5, dietro la stella e sopra lo sfondo (disco_nella_scena.gd).
var disco_dietro: DiscoNellaScena
var interfaccia: Interfaccia
var fine_della_run: FineDellaRun
var finestre: Finestre
var barra: Barra
## Il contatore del costo della scena, nascosto (contatore.gd).
var contatore: Contatore
## Le schermate della barra, per nome: "Tavola", "Album", "Albero", "Ragnatela", "Futuro". La Run e l'interfaccia.
var schermate: Dictionary = {}
## La schermata che si vede adesso.
var attiva := "Run"
var _ultimo_istante := 0.0
var _dal_salvataggio := 0.0
## Vero dopo che la finestra del salvataggio che non riesce si e vista, finche un salvataggio non riesce di nuovo.
var _guasto_gia_detto := false
var _dall_aggiornamento := 0.0
## I passi del giro dei testi che restano, quanti erano, e quali viste della Run servivano quando e cominciato.
var _passi: Array[Callable] = []
var _passi_del_giro_intero := 0
var _viste_del_giro: Array = []
var _strati_del_giro: Array = []
## Vero dopo un'importazione confermata, fino a quando la scena riparte: niente piu salvataggi da qui.
var _sostituita := false
## Per le prove a mano con --tocca: come si tocca la stella da soli, e da quanto l'ultimo tocco.
var _tocca_da_solo := ""
var _dall_ultimo_tocco := 0.0
var _tocchi_da_solo := 0
## Il prologo a schermo, mentre si gioca (R-GEN-424); null fuori dal prologo.
var prologo_a_schermo: PrologoASchermo = null
## La pagina di un'era dell'orologio delle decadi cosmiche (pagina_dell_orologio.gd).
var pagina_dell_orologio: PaginaDellOrologio
## Il momento del Grande Freddo (grande_freddo_a_schermo.gd): sotto le pagine, sopra tutto il resto.
var grande_freddo_a_schermo: GrandeFreddoASchermo
## Vero se il prologo che si vede e quello della partita, la prima volta; falso se lo guarda chi ha una partita di
## una versione senza prologo (R-GEN-422): alla fine si torna alla partita com'era.
var _prologo_della_partita := false
## Dove sta la scena della stella nella Run: la nube del prologo ci va alla fine (R-GEN-426).
var _area_della_stella := Rect2()
## La finestra dell'offline che aspetta la fine del prologo, o la risposta alla domanda.
var _offline_in_attesa: Dictionary = {}
## Il livello delle schermate e la fascia nera in alto: il prologo sta tra i due.
var _livello_schermate: CanvasLayer
var _fascia: ColorRect
## Per --prologo-da-solo: il dito che tiene premuto da solo, e da quanto la barra e piena.
var _prologo_da_solo := false
var _a_barra_piena := 0.0


## Prima di tutto il resto: ogni bottone e riquadro che entra in una lista che scorre lascia passare il
## trascinamento, cosi la lista scorre anche partendo da lui (Stile.lascia_scorrere).
func _enter_tree() -> void:
	_spegni_l_attesa_nel_web()
	# Dopo un'importazione la scena riparte (_sostituisci_la_partita) e questa funzione gira di nuovo: il
	# collegamento c'e gia, e collegarlo due volte darebbe un errore.
	if not get_tree().node_added.is_connected(Stile.lascia_scorrere):
		get_tree().node_added.connect(Stile.lascia_scorrere)


## Nel web Godot 4.7.2 aspetta tra un fotogramma e l'altro girando a vuoto, e tiene occupato il core del
## telefono anche con la stella ferma (R-GEN-402, A-GEN-093): lo fanno il tetto ai
## fotogrammi e la pausa del modo a basso consumo, che sul PC e su Android invece dormono davvero (R-GEN-320).
## Nel web si spengono tutti e due, e il tetto ai fotogrammi lo fa la pagina (html/head_include in
## export_presets.cfg). Il modo a basso consumo resta acceso: lo schermo si ridisegna solo quando cambia
## qualcosa. Si spengono qui e non in project.godot perche li il valore solo per il web del tetto
## (max_fps.web) non prende: misurato il 2026-11-27. Spegnerli due volte non fa niente.
func _spegni_l_attesa_nel_web() -> void:
	if OS.has_feature("web"):
		Engine.max_fps = 0
		OS.low_processor_usage_mode_sleep_usec = 0


## L'ordine dei passi e l'ordine in cui nascono i nodi, e conta: dice chi si disegna sopra chi.
func _ready() -> void:
	_prepara_lo_schermo()
	var caricata := Salvataggio.carica()
	partita = caricata["partita"]
	OpzioniDiProva.del_prologo(self)
	var esito_offline := partita.applica_assenza(caricata["secondi_via"])
	var finestra_3d := _costruisci_la_stella()
	var livello_run := _livello(1)
	_livello_schermate = _livello(2)
	var livello_finestre := _livello(3)
	_costruisci_la_run(livello_run, livello_finestre, finestra_3d)
	_crea_le_schermate()
	_costruisci_le_pagine()
	_collega_le_schermate()
	_monta_le_schermate()
	_apri_il_gioco(caricata, esito_offline)
	partita.stella_accesa.connect(_la_stella_si_accende)


## Cio che deve essere a posto prima di costruire i nodi: il carattere, la scala e il risparmio.
func _prepara_lo_schermo() -> void:
	# Il carattere dell'interfaccia (R-GEN-571) anche per i nodi che stanno fuori dal tema delle schermate:
	# ThemeDB.fallback_font e quello che Godot usa quando nessun tema ne dice uno.
	ThemeDB.fallback_font = Stile.carattere_del_testo()
	# La scala del gioco (R-GEN-495: oggi sempre 100, se non la chiede --scala), prima di costruire le schermate: cosi si dispongono gia sullo
	# spazio giusto. Le opzioni di prova di prima del caricamento (--senza-salvataggio, --scala) in OpzioniDiProva.
	Scala.applica(get_tree().root, OpzioniDiProva.scala_del_gioco(Scala.salvata()))
	# Le opzioni di risparmio energetico (R-GEN-458): si leggono dal loro file e si mettono in pratica.
	RisparmioEnergetico.carica()
	OpzioniDiProva.del_risparmio()
	RisparmioASchermo.applica()


## Lo sfondo, la finestra 3D con la nube e la stella accesa, e il fondo dello schermo. Restituisce la finestra 3D.
func _costruisci_la_stella() -> SubViewport:
	# stretch: la SubViewport prende la dimensione del contenitore. own_world_3d: la stella ha un
	# mondo 3D suo, con la sua camera e il suo fondo.
	_contenitore_della_stella.stretch = true
	_contenitore_della_stella.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var finestra_3d := SubViewport.new()
	finestra_3d.own_world_3d = true
	# Trasparente: sotto la stella si vede lo sfondo delle stelle chiuse (R-COS-815).
	finestra_3d.transparent_bg = true
	sfondo = SfondoGalassia.new()
	add_child(sfondo)
	_contenitore_della_stella.add_child(finestra_3d)
	add_child(_contenitore_della_stella)
	stella = Stella.new()
	finestra_3d.add_child(stella)
	# L'app riaperta riparte dall'ultima vista della run (R-COS-1979); una run nuova ha la stella.
	camera_della_run.salta(partita.vista_della_run)
	stella_solida.visible = false
	finestra_3d.add_child(stella_solida)
	# I bordi delle facce senza gradini.
	finestra_3d.msaa_3d = OpzioniDiProva.antialiasing
	# Fuori dalla scena della stella lo schermo ha lo stesso fondo blu notte.
	RenderingServer.set_default_clear_color(Stella.FONDO)
	return finestra_3d


## La Run con le finestre, il disco dietro la stella, la fine della run e il contatore.
func _costruisci_la_run(livello_run: CanvasLayer, livello_finestre: CanvasLayer, finestra_3d: SubViewport) -> void:
	finestre = Finestre.new()
	livello_finestre.add_child(finestre)
	interfaccia = Interfaccia.new(partita, finestre)
	interfaccia.camera_della_run = camera_della_run
	livello_run.add_child(interfaccia)
	disco_dietro = DiscoNellaScena.new(partita, interfaccia.eventi_a_schermo, false)
	add_child(disco_dietro)
	move_child(disco_dietro, sfondo.get_index() + 1)
	# La parte degli eventi che passa dietro la stella sta sotto la finestra in 3D, come il disco.
	var eventi_dietro := interfaccia.eventi_a_schermo.dietro
	add_child(eventi_dietro)
	move_child(eventi_dietro, disco_dietro.get_index() + 1)
	interfaccia.area_della_stella_cambiata.connect(func(area: Rect2):
		_area_della_stella = area
		# Durante il prologo la nube sta dove la mette il prologo (_mostra_la_nube_del_prologo).
		# Con la stella in 3D la finestra prende tutto lo schermo sopra la barra (_mostra_la_stella_solida).
		# Mentre il Sole nasce la finestra resta quella dell'innesco, e lui va al posto nuovo (_dov_e_la_nube).
		if prologo_a_schermo == null and not stella_solida.visible and not stella.sta_nascendo():
			_contenitore_della_stella.position = area.position
			_contenitore_della_stella.size = area.size
		# Lo sfondo delle stelle chiuse ha sempre tutto lo schermo sopra la barra: il cielo sta fermo anche quando la
		# scena della stella cambia misura (R-COS-2402).
		var schermo := get_viewport().get_visible_rect().size
		sfondo.position = Vector2(0.0, Stile.margine_alto(get_viewport()))
		sfondo.size = Vector2(schermo.x, schermo.y - Barra.ALTEZZA - sfondo.position.y)
		disco_dietro.position = area.position
		disco_dietro.size = area.size
		interfaccia.eventi_a_schermo.dietro.position = area.position
		interfaccia.eventi_a_schermo.dietro.size = area.size
		contatore.position = area.position + Stile.POSTO_DEL_CONTATORE)
	_aggiungi_la_fine_della_run(livello_run)
	interfaccia.giro_chiesto.connect(_chiedi_un_altro_giro)
	interfaccia.spendi_nell_albero.connect(func(): mostra("Albero"))
	interfaccia.porta_al_nodo.connect(func(id: String):
		mostra("Albero")
		schermate["Albero"].porta_al_nodo(id))
	interfaccia.partita_importata.connect(_sostituisci_la_partita)
	contatore = Contatore.new()
	# Nel livello della Run e sotto di lei: lo coprono l'elenco degli elementi e le finestre, che
	# prima finivano sotto il suo testo.
	livello_run.add_child(contatore)
	livello_run.move_child(contatore, 0)
	contatore.misura_anche(finestra_3d)
	interfaccia.contatore_chiesto.connect(contatore.cambia)


## Le schermate della barra, ancora fuori dalla scena.
func _crea_le_schermate() -> void:
	schermate = {"Tavola": SchermataTavola.new(partita), "Album": SchermataAlbum.new(partita),
		"Albero": SchermataAlbero.new(partita, finestre), "Ragnatela": SchermataRagnatela.new(partita),
		"Futuro": SchermataFuturo.new(partita)}


## Il Grande Freddo e le pagine dell'orologio, sopra tutto.
func _costruisci_le_pagine() -> void:
	# Le pagine dell'orologio delle decadi, a tutto schermo sopra le finestre (scelta di design "X: a tutto schermo").
	# Nello stesso livello, sotto le pagine, il nero del Grande Freddo: le sue due pagine si aprono sopra di lui.
	var livello_delle_pagine := _livello(4)
	grande_freddo_a_schermo = GrandeFreddoASchermo.new()
	livello_delle_pagine.add_child(grande_freddo_a_schermo)
	pagina_dell_orologio = PaginaDellOrologio.new()
	livello_delle_pagine.add_child(pagina_dell_orologio)
	grande_freddo_a_schermo.spento.connect(func(): pagina_dell_orologio.mostra("L'era oscura", true))
	grande_freddo_a_schermo.tornato.connect(_rimetti_la_scena)
	pagina_dell_orologio.chiusa.connect(_pagina_chiusa)


## I passaggi da una schermata all'altra.
func _collega_le_schermate() -> void:
	schermate["Futuro"].rileggi.connect(func(nome: String):
		if nome == TestiDelFinale.PAGINA_FINALE["nome"]:
			pagina_dell_orologio.mostra_finale(Finale.numeri_della_pagina_finale(partita))
		else:
			pagina_dell_orologio.mostra(nome))
	schermate["Albero"].nuova_stella.connect(func():
		mostra("Run")
		# Dalla fine della run le schegge tornano prima della stella nuova (R-COS-2042).
		if fine_della_run.stato == FineDellaRun.Stato.FINE:
			fine_della_run.nuova_stella()
		# Dal capitolo 2 la stella nuova si sceglie (R-COS-219), anche arrivando dall'albero.
		elif partita.puo_scegliere_la_classe():
			interfaccia.apri_la_scelta())
	# Il fondo di una scheda porta da un isotopo al suo elemento e ritorno (R-GEN-567).
	schermate["Album"].apri_elemento.connect(func(elemento: String):
		mostra("Tavola")
		schermate["Tavola"].apri_la_scheda(elemento))
	schermate["Tavola"].apri_voce.connect(func(album: String, voce: String):
		mostra("Album")
		schermate["Album"].apri_la_voce(album, voce))
	# I rimandi della scheda di un nodo dell'albero: alla scheda dell'elemento nella Tavola, o alla voce.
	schermate["Albero"].apri_elemento.connect(func(elemento: String):
		mostra("Tavola")
		schermate["Tavola"].apri_la_scheda(elemento))
	schermate["Albero"].apri_voce.connect(func(album: String, voce: String):
		mostra("Album")
		schermate["Album"].apri_la_voce(album, voce))


## Nel livello delle schermate, sopra la Run: le schermate, la barra e la fascia nera in alto.
func _monta_le_schermate() -> void:
	for nome in schermate:
		schermate[nome].visible = false
		_livello_schermate.add_child(schermate[nome])
	barra = Barra.new(partita)
	barra.scelta.connect(func(nome: String):
		# Dalla barra l'Album si apre sempre dall'elenco, e la Tavola dalla strada.
		if nome == "Album":
			schermate["Album"].torna_all_elenco()
		if nome == "Tavola":
			schermate["Tavola"].chiudi_la_scheda()
		mostra(nome))
	_livello_schermate.add_child(barra)
	# Il premio di un evento vola fino alla barra, e sta sopra di lei.
	_livello_schermate.add_child(PremioDellEvento.new(partita, interfaccia.eventi_a_schermo, barra))
	# La fascia in alto, sotto la barra di stato e la fotocamera del telefono, resta nera (R-GEN-337).
	var fascia := ColorRect.new()
	_fascia = fascia
	fascia.color = Color.BLACK
	fascia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fascia.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_livello_schermate.add_child(fascia)
	_misura_la_fascia(fascia)
	# Quando cambia la scala la fascia, che e in punti del gioco, si rimisura: a 130 per cento un
	# punto e piu grande, e la stessa fotocamera ne copre meno.
	get_viewport().size_changed.connect(_misura_la_fascia.bind(fascia))


## Cio che si vede all'apertura: le finestre di avviso, il prologo o l'offline, la pagina della fine.
func _apri_il_gioco(caricata: Dictionary, esito_offline: Dictionary) -> void:
	# Prima le novita, se il gioco e stato aggiornato; poi, quando si chiudono, l'offline.
	var versione: String = ProjectSettings.get_setting("application/config/version", "0.1")
	interfaccia.mostra_novita(Novita.da_mostrare(Salvataggio.versione_vista(), versione))
	Salvataggio.scrivi_versione_vista(versione)
	# Un salvataggio di prima dell'albero degli elementi e stato messo da parte (R-COS-1454): la finestra dice il perche.
	if caricata.has("di_prima"):
		interfaccia.mostra_il_salvataggio_di_prima(caricata["di_prima"])
	# Un file del salvataggio che non si leggeva e da parte: la finestra dice che cosa si e aperto al suo posto.
	if caricata.has("rotti"):
		interfaccia.mostra_il_salvataggio_rotto(caricata["rotti"], caricata["recuperata"])
	# Il prologo (R-GEN-420): una partita che non lo ha fatto riparte da li, dall'inizio del passo dove era. Una
	# partita di una versione senza prologo, dopo le novita, chiede una volta se guardarlo (R-GEN-422); la finestra
	# dell'offline aspetta la risposta.
	if not partita.prologo.fatto:
		_comincia_il_prologo(partita.prologo, true)
	elif partita.prologo.domanda_da_fare:
		_offline_in_attesa = esito_offline
		_chiedi_del_prologo()
	else:
		interfaccia.mostra_offline(esito_offline)
	# Chiusa l'app a meta della fine, si riapre sulla pagina gia ferma (R-COS-2043).
	var di_prima := PaginaDellaFine.da_mostrare(partita)
	if prologo_a_schermo == null and not di_prima.is_empty():
		fine_della_run.mostra(di_prima, false)
	_ultimo_istante = Time.get_unix_time_from_system()
	OpzioniDiProva.dopo_l_avvio(self)
	OpzioniDiProva.del_dito(self)


func _misura_la_fascia(fascia: ColorRect) -> void:
	fascia.custom_minimum_size.y = Stile.margine_alto(get_viewport())
	# Il fondo della fascia segue la misura nuova anche quando si accorcia: la misura minima da sola
	# la farebbe solo crescere.
	fascia.offset_bottom = fascia.custom_minimum_size.y
	fascia.visible = fascia.custom_minimum_size.y > 0.0


func _livello(numero: int) -> CanvasLayer:
	var livello := CanvasLayer.new()
	livello.layer = numero
	add_child(livello)
	return livello


## Mostra la Run ("Run") o una schermata della barra (i nomi di "schermate"). Aprirla toglie il suo
## pallino (R-GEN-333).
func mostra(nome: String) -> void:
	if nome != "Run" and not schermate.has(nome):
		return
	attiva = nome
	_ricomincia_il_giro()
	partita.barra.apri(nome)
	barra.accendi(nome)
	interfaccia.visible = nome == "Run"
	# Fuori dalla Run la stella non si vede, e non si disegna.
	_contenitore_della_stella.visible = nome == "Run"
	sfondo.visible = nome == "Run"
	disco_dietro.visible = nome == "Run"
	interfaccia.eventi_a_schermo.dietro.visible = nome == "Run"
	fine_della_run.visible = nome == "Run" and fine_della_run.stato != FineDellaRun.Stato.NASCOSTA
	_adatta_alla_fine()
	for altro in schermate:
		schermate[altro].visible = altro == nome
	if schermate.has(nome):
		schermate[nome].aggiorna()
		schermate[nome].torna_in_cima()
	_anima_la_stella()


## La stella si anima solo quando si vede, nella Run; sotto una scheda continua a muoversi (R-COS-2221), sotto una pagina a
## tutto schermo no.
func _anima_la_stella() -> void:
	stella.animata = attiva == "Run" and _contenitore_della_stella.visible


func _gioca_da_solo(secondi: float, basta := Callable()) -> void:
	partita.tieni_premuto(partita.soglia_di_innesco() / RegoleCapitolo1.TAP_AL_SECONDO)
	for i in int(secondi):
		# Con "basta" ci si ferma prima, al punto che dice (l'opzione di prova --fino-a).
		if basta.is_valid() and basta.call():
			break
		# I generatori della classe, con la cattura lenta dell'intermedia.
		for k in partita.generatori():
			partita.compra(k, partita.quanti_al_massimo(k))
		partita.avanza(1.0)
	interfaccia.aggiorna()


## _process gira a ogni fotogramma; "delta" sono i secondi passati dal fotogramma prima.
func _process(delta: float) -> void:
	var adesso := Time.get_unix_time_from_system()
	var salto := adesso - _ultimo_istante
	_ultimo_istante = adesso
	if prologo_a_schermo != null:
		_durante_il_prologo(delta, salto)
	elif salto > SALTO_DA_ASSENZA:
		interfaccia.mostra_offline(partita.applica_assenza(salto))
	else:
		if interfaccia.stella_premuta:
			interfaccia.conta_il_tenuto(delta)
			partita.tieni_premuto(delta, interfaccia.zona_premuta)
		_tocca_per_le_prove(delta)
		partita.avanza(delta)
		# La Stella dopo automatica (R-COS-2275): i suoi secondi contano anche con un'altra schermata davanti, ma aspettano
		# chi al reset sta leggendo la scheda di un nodo.
		if not finestre.vuole_il_giocatore() and fine_della_run.lascia_partire() and not grande_freddo_a_schermo.attivo \
				and not (partita.al_reset and schermate["Albero"].legge_un_nodo()):
			Automatismi.avanza_la_partenza(partita, delta)
		# Gli eventi a schermo avanzano solo con la Run davanti e senza finestre aperte: fuori dalla Run
		# non si vedono, e una finestra copre il tocco, come "Mentre eri via" sulla stella (Proposta).
		if attiva == "Run" and not finestre.aperta() and not interfaccia.dice_l_assenza() and not fine_della_run.copre():
			partita.avanza_eventi(delta)
	# Dove sta la stella nella sua scena, per gli eventi che le cadono addosso: due proiezioni dalla
	# camera, a ogni fotogramma, cosi la misura segue la scena quando cambia misura.
	if prologo_a_schermo != null:
		pass
	elif attiva == "Run":
		# Con la stella in 3D lo dice _mostra_la_stella_solida.
		if not stella_solida.visible:
			var misura := _dov_e_la_nube()
			interfaccia.eventi_a_schermo.centro = misura[0]
			interfaccia.eventi_a_schermo.raggio = misura[1]
			interfaccia.arco_della_temperatura.attorno_a(misura[0], misura[1])
	# Gli automatismi vanno avanti con qualunque scheda davanti (R-COS-2314).
	if prologo_a_schermo == null:
		# Cio che ha il suo automatismo si compra da solo (R-COS-2271).
		partita.compra_da_solo()
		# Con il nodo Reset automatico la supernova parte da sola all'avviso (R-COS-2051); fuori dalla Run la sua pagina
		# aspetta li. Non durante il Grande Freddo, che non fa reset (R-COS-425).
		if partita.reset_automatico_pronto() and not finestre.vuole_il_giocatore() and not interfaccia.dice_l_assenza() and not grande_freddo_a_schermo.attivo:
			interfaccia.fai_reset()
	# Le pagine dell'orologio che il reset ha aperto si mostrano dopo il riepilogo, quando nessuna finestra e aperta.
	var libero := prologo_a_schermo == null and not finestre.aperta() and not pagina_dell_orologio.visible \
		and not grande_freddo_a_schermo.attivo
	# Il resto nuovo vola al suo posto quando niente copre il cielo (R-COS-1984): anche mentre le schegge tornano nella
	# nube, ma non sotto la pagina della fine.
	sfondo.coperto = not libero or fine_della_run.stato == FineDellaRun.Stato.FINE
	# Le pagine dell'orologio aspettano la stella nuova.
	libero = libero and not fine_della_run.copre()
	if libero and not partita.finale.pagine_da_mostrare.is_empty():
		pagina_dell_orologio.mostra(String(partita.finale.pagine_da_mostrare.pop_front()))
	# Il Grande Freddo, dopo il riepilogo e le pagine del reset che lo ha portato (R-COS-425): una volta sola, anche
	# per una partita che e gia oltre e non lo ha visto.
	elif libero and partita.finale.momento_da_mostrare():
		_comincia_il_grande_freddo()
	if grande_freddo_a_schermo.attivo:
		_spegni_la_scena()
	if prologo_a_schermo != null:
		# Nel prologo la stella mostra la nube dell'innesco, anche a chi ha gia una stella accesa e lo guarda
		# dopo (R-GEN-422): la sua partita non cambia, e la stella torna com'era alla fine.
		stella.mostra(false, 0.0)
	elif partita.nube_piccola != null:
		stella.mostra_nube_piccola(partita.nube_piccola.quota(), partita.nube_piccola.luce_del_bagliore(), false)
	else:
		stella.mostra_sole(partita.e_la_run_del_sole)
		stella.mostra(partita.fase == Partita.Fase.ACCESA,
			partita.idrogeno_dei_tap / partita.soglia_di_innesco())
	# La stella si gonfia con troppo calore (logica/tocco.gd).
	stella_solida.mostra_tocco(partita.tocco.gonfiore, partita.tocco.respira(partita.albero))
	_aggiorna_un_poco(delta)
	# Dopo l'aggiornamento: se qui sopra la stella ha cambiato forma, la camera la inquadra nello stesso fotogramma.
	_mostra_la_stella_solida(delta)
	_adatta_alla_fine()
	_dal_salvataggio += delta
	if Salvataggio.in_corso():
		var esito := Salvataggio.avanti()
		if esito != SalvataggioAPassi.Esito.IN_CORSO:
			_dopo_il_salvataggio(esito == SalvataggioAPassi.Esito.RIUSCITO)
	elif _dal_salvataggio >= OGNI_QUANTO_SALVARE and not _sostituita:
		_dal_salvataggio = 0.0
		Salvataggio.comincia(partita)


## Il giro dei testi, quattro volte al secondo, un poco per fotogramma e mai tutto insieme (R-GEN-556): a ogni
## fotogramma tanti passi quanti ne servono per finire prima del giro dopo, a 60 al secondo di solito uno.
func _aggiorna_un_poco(delta: float) -> void:
	_dall_aggiornamento += delta
	# La camera che parte verso una vista ferma da un po' comincia subito un giro, che la rilegge prima che si veda.
	var viste := [interfaccia.serve_la_vista(0), interfaccia.serve_la_vista(1)] if attiva == "Run" else []
	if viste != _viste_del_giro:
		_viste_del_giro = viste
		_ricomincia_il_giro()
	# Uno strato che compare o sparisce cambia insieme la stella, le righe e la camera: qui il giro si fa tutto subito.
	var strati := StratiDellaRun.strati_visibili(partita) if attiva == "Run" else _strati_del_giro
	if strati != _strati_del_giro:
		_strati_del_giro = strati
		_passi.clear()
		_dall_aggiornamento = 0.0
		Passi.falli(_passi_del_giro())
		return
	if _passi.is_empty():
		if _dall_aggiornamento < OGNI_QUANTO_AGGIORNARE:
			return
		_dall_aggiornamento = 0.0
		_passi = _passi_del_giro()
		_passi_del_giro_intero = _passi.size()
	for i in ceili(_passi_del_giro_intero * delta / OGNI_QUANTO_AGGIORNARE):
		# Un passo di una scheda che intanto si e chiusa non c'e piu.
		var passo: Callable = _passi.pop_front() if not _passi.is_empty() else Callable()
		if passo.is_valid():
			passo.call()


## Il giro a meta si lascia, e uno nuovo comincia al prossimo fotogramma: quando cambia cio che si vede.
func _ricomincia_il_giro() -> void:
	_passi.clear()
	_dall_aggiornamento = OGNI_QUANTO_AGGIORNARE


## Finito il giro in corso ne comincia subito un altro. Quello in corso non si lascia: chi compra piu in fretta di quanto
## dura un giro non ne vedrebbe mai la fine.
func _chiedi_un_altro_giro() -> void:
	_dall_aggiornamento = OGNI_QUANTO_AGGIORNARE


func _passi_del_giro() -> Array[Callable]:
	if prologo_a_schermo != null:
		return [barra.aggiorna]
	var passi: Array[Callable] = []
	if attiva == "Run":
		passi.append_array(interfaccia.passi_dell_aggiornamento())
		passi.append(_aggiorna_il_disegno_della_stella)
		passi.append(_aggiorna_lo_sfondo)
	else:
		passi.append_array(schermate[attiva].passi_dell_aggiornamento())
	passi.append(barra.aggiorna)
	return passi


## La logica dice strati e fronti di adesso, la stella li disegna (R-COS-1959).
func _aggiorna_il_disegno_della_stella() -> void:
	if stella_solida.visible:
		stella_solida.mostra(StratiDellaRun.stato_del_disegno(partita))


## Lo sfondo si ridisegna solo se e arrivato un resto (R-COS-851). La luce della galassia, con le voci dell'album
## Galassia arrivate (R-COS-1310).
func _aggiorna_lo_sfondo() -> void:
	sfondo.mostra(partita.resti_delle_stelle_chiuse(), partita.album.voci_dell_album("Galassia")
		.filter(func(v): return partita.album.copie_di(v["nome"]) > 0).map(func(v): return v["nome"]))


## Salva la partita subito, tutta insieme: alla chiusura, e dopo cio che non si deve perdere. Mentre si gioca il giro
## ogni dieci secondi la salva un passo per fotogramma (R-GEN-557).
func _salva() -> void:
	_dopo_il_salvataggio(Salvataggio.salva(partita))


## Se il salvataggio non riesce, per esempio a disco pieno, una finestra lo dice (R-GEN-510): la
## prima volta, non a ogni tentativo. Un guasto nuovo si ridice solo dopo un salvataggio riuscito e con le finestre
## chiuse: con la finestra ancora aperta se ne metterebbe una uguale in coda (R-GEN-511).
func _dopo_il_salvataggio(riuscito: bool) -> void:
	if riuscito:
		if not finestre.aperta():
			_guasto_gia_detto = false
	elif not _guasto_gia_detto:
		_guasto_gia_detto = true
		interfaccia.mostra_il_salvataggio_non_riuscito()


## La nube diventa la stella con la sua animazione (R-COS-2412), se la si sta guardando. Il segnale arriva mentre la nube
## e ancora a schermo: qui si legge dov'e.
func _la_stella_si_accende() -> void:
	if attiva != "Run" or prologo_a_schermo != null or not is_inside_tree() \
			or RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE):
		return
	interfaccia.spegni_l_arco()
	if partita.e_la_run_del_sole:
		stella.fai_nascere_il_sole()
		return
	var nube := stella.nube_a_schermo()
	stella_solida.nasci(nube["mesh"], nube["centro"] + _contenitore_della_stella.position, nube["raggio"], nube["girata"])
	interfaccia.nascita = 0.0


## Dove stanno la nube e il Sole nella loro scena: il centro e il raggio della stella. Il Sole appena acceso apre il
## foglio del disco e la sua scena si accorcia: finche nasce la finestra 3D resta grande, e qui si dice dove lui sta
## andando, che e dove starebbe nella scena nuova; la finestra si stringe quando e arrivato.
func _dov_e_la_nube() -> Array:
	var misura := stella.centro_e_raggio_a_schermo()
	var grande := Rect2(_contenitore_della_stella.position, _contenitore_della_stella.size)
	if grande == _area_della_stella or grande.size.x <= 0.0:
		return misura
	var stretta := _area_della_stella.size
	var quanto := minf(stretta.x, stretta.y) / minf(grande.size.x, grande.size.y)
	var nuova := [stretta / 2.0 + (misura[0] - grande.size / 2.0) * quanto, float(misura[1]) * quanto]
	if stella.sta_nascendo():
		stella.va_verso(nuova[0] + _area_della_stella.position - grande.position, quanto)
	elif partita.e_la_run_del_sole and prologo_a_schermo == null:
		_contenitore_della_stella.position = _area_della_stella.position
		_contenitore_della_stella.size = _area_della_stella.size
	return nuova


## La stella in 3D prende il posto della nube quando la stella e accesa: la finestra 3D si allarga a tutto lo
## schermo sopra la barra, la camera avanza e gli eventi sanno dov'e la stella.
func _mostra_la_stella_solida(delta: float) -> void:
	var si_vede := prologo_a_schermo == null and interfaccia.stella_solida_in_vista()
	if stella_solida.visible != si_vede:
		stella_solida.visible = si_vede
		stella_solida.camera.current = si_vede
		stella.al_posto_la_solida = si_vede
		if si_vede:
			stella_solida.mostra(StratiDellaRun.stato_del_disegno(partita))
		else:
			stella_solida.finisci_la_nascita()
			_contenitore_della_stella.position = _area_della_stella.position
			_contenitore_della_stella.size = _area_della_stella.size
		interfaccia.aggiorna()
	interfaccia.nascita = NascitaDellaStella.scritte(stella_solida.nascita() if si_vede else stella.nascita())
	interfaccia.eventi_a_schermo.nascita = interfaccia.nascita
	# Una run nuova comincia sempre dalla vista stella (R-COS-1977).
	if partita.fase != Partita.Fase.ACCESA and (camera_della_run.posizione > 0.0 or camera_della_run.destinazione > 0.0):
		camera_della_run = CameraDellaStella.new()
		interfaccia.camera_della_run = camera_della_run
	if not si_vede or attiva != "Run":
		sfondo.spegni_sotto(0.0, 0.0)
		return
	var schermo := get_viewport().get_visible_rect().size
	var misura := Vector2(schermo.x, schermo.y - Barra.ALTEZZA)
	if _contenitore_della_stella.position != Vector2.ZERO or _contenitore_della_stella.size != misura:
		_contenitore_della_stella.position = Vector2.ZERO
		_contenitore_della_stella.size = misura
	camera_della_run.avanza(delta)
	CameraDellaStella.misura_la_stella(partita.quota_del_compagno() > 0.0, partita.disco.attivo)
	var eventi := interfaccia.eventi_a_schermo
	eventi.camera_della_stella = {"t": camera_della_run.posizione, "strati": stella_solida.quanti_strati(),
		"su": misura.x / CameraDellaStella.LARGHEZZA, "osc": stella_solida.oscillazione_di_adesso(),
		"gonfia": stella_solida.gonfia_di_adesso()}
	if stella.animata and not finestre.a_tutto_schermo():
		# La luce degli eventi e del dito sulla stella, e la loro scossa al disco (R-COS-2227).
		var effetti := eventi.effetti_sulla_stella()
		interfaccia.tocco_a_schermo.aggiungi_alla_stella(effetti)
		stella_solida.reagisci(effetti, eventi.position)
		stella_solida.inquadra(camera_della_run, misura, delta,
			RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE))
	# Scritte e tocchi seguono gli strati come si vedono adesso (R-COS-2389).
	CameraDellaStella.spessori_di_adesso = stella_solida.spessori()
	CameraDellaStella.crescita_di_adesso = stella_solida.crescita()
	var spento := interfaccia.cielo_spento()
	sfondo.spegni_sotto(spento[0] - sfondo.position.y, spento[1])
	var dove := stella_solida.centro_e_raggio_a_schermo(camera_della_run, misura)
	interfaccia.eventi_a_schermo.centro = dove[0] - interfaccia.eventi_a_schermo.position
	interfaccia.eventi_a_schermo.raggio = dove[1]


# ---------- la fine della run (da R-COS-2014) ----------

## La fine sta nel livello della Run, sopra l'interfaccia: il reset la annuncia, e il ritorno finisce sulla nube.
func _aggiungi_la_fine_della_run(livello_run: CanvasLayer) -> void:
	fine_della_run = FineDellaRun.new(interfaccia, sfondo)
	livello_run.add_child(fine_della_run)
	interfaccia.fine_della_run.connect(func(contenuto: Dictionary, dal_vivo: bool, posa: Dictionary):
		if stella_solida.visible:
			posa["osc"] = stella_solida.oscillazione_di_adesso()
			posa["aspetto"] = stella_solida.aspetto_di_adesso()
		fine_della_run.mostra(contenuto, dal_vivo, posa)
		# La nube si puo spegnere con un'altra scheda davanti: la sua pagina aspetta la Run.
		fine_della_run.visible = attiva == "Run"
		interfaccia.lascia_la_stella()
		_adatta_alla_fine())
	fine_della_run.spendi_nell_albero.connect(func(): mostra("Albero"))
	fine_della_run.banco.connect(func(): interfaccia.apri_il_banco())
	fine_della_run.chiusa.connect(func():
		_adatta_alla_fine()
		interfaccia.aggiorna())
	fine_della_run.dove_e_la_nube = func():
		var nube := stella.centro_e_raggio_a_schermo()
		return [nube[0] + interfaccia.eventi_a_schermo.position, nube[1]]


## Mentre la fine copre la Run non si vedono la stella, i pannelli e la barra (R-COS-2016); tornando le schegge,
## ricompaiono piano.
func _adatta_alla_fine() -> void:
	if prologo_a_schermo != null or fine_della_run == null:
		return
	var in_run := attiva == "Run"
	var quanto := fine_della_run.opacita_della_run()
	interfaccia.modulate.a = quanto
	barra.visible = not (in_run and fine_della_run.copre())
	barra.modulate.a = quanto if in_run else 1.0
	# Sotto una pagina a tutto schermo la stella della Run e il compagno non si vedono, e non si disegnano.
	_contenitore_della_stella.visible = in_run and fine_della_run.stato != FineDellaRun.Stato.FINE \
		and not finestre.a_tutto_schermo()
	_contenitore_della_stella.modulate.a = quanto
	_anima_la_stella()
	interfaccia.compagno_a_schermo.visible = not finestre.a_tutto_schermo()
	disco_dietro.visible = in_run and quanto > 0.0
	interfaccia.eventi_a_schermo.dietro.visible = disco_dietro.visible


# ---------- il prologo (R-GEN-418 - R-GEN-426) ----------

## Il prologo comincia: sopra la Run, che resta sotto trasparente e non prende i tocchi, senza la barra in basso
## (R-GEN-331) e senza l'ingranaggio, che sta nella Run (R-GEN-423). "della_partita": e il prologo della partita, la
## prima volta; falso per chi lo guarda con una partita di una versione senza prologo (R-GEN-422).
func _comincia_il_prologo(prologo: Prologo, della_partita: bool) -> void:
	_prologo_della_partita = della_partita
	prologo_a_schermo = PrologoASchermo.new(prologo)
	prologo_a_schermo.finito.connect(_finisci_il_prologo)
	_livello_schermate.add_child(prologo_a_schermo)
	# Sotto la fascia nera in alto (R-GEN-337), sopra le schermate e la barra.
	_livello_schermate.move_child(prologo_a_schermo, _fascia.get_index())
	# La Run resta al suo posto, con le sue misure, ma non si vede: alla fine compare attorno alla nube. Nascosta
	# con visible non si disporrebbe, e la nube non saprebbe dove andare.
	interfaccia.modulate.a = 0.0
	barra.visible = false
	sfondo.visible = false
	disco_dietro.visible = false
	interfaccia.eventi_a_schermo.dietro.visible = false
	_contenitore_della_stella.visible = false


## A ogni fotogramma del prologo: il dito tenuto premuto lo segue la vista; qui la nube 3D del passo 5, il tempo
## via e le prove a mano. La partita non avanza: il Cosmo non e ancora partito, o (per chi lo guarda dopo) e fermo.
func _durante_il_prologo(delta: float, salto: float) -> void:
	# Un'assenza durante il prologo di chi ha gia una partita: il guadagno arriva, la finestra alla fine.
	if salto > SALTO_DA_ASSENZA and not _prologo_della_partita:
		_offline_in_attesa = partita.applica_assenza(salto)
	_mostra_la_nube_del_prologo()
	if _prologo_da_solo:
		var piena := prologo_a_schermo.prologo.barra_piena()
		prologo_a_schermo.premuto = not piena
		_a_barra_piena = _a_barra_piena + delta if piena else 0.0
		if _a_barra_piena >= 1.5:
			_a_barra_piena = 0.0
			prologo_a_schermo.tocca()


## La nube 3D della stella sotto la scena del passo 5, dove la nebbia si raccoglie: grande come nella Run, cosi alla
## fine va al suo posto senza cambiare grandezza (R-GEN-426).
func _mostra_la_nube_del_prologo() -> void:
	if prologo_a_schermo == null or prologo_a_schermo.prologo.fatto:
		return
	var si_vede := prologo_a_schermo.mostra_la_nube()
	_contenitore_della_stella.visible = si_vede
	stella.animata = si_vede
	if si_vede:
		var dove := prologo_a_schermo.rettangolo_della_nube(_area_della_stella.size)
		_contenitore_della_stella.position = dove.position
		_contenitore_della_stella.size = dove.size
		_contenitore_della_stella.modulate.a = prologo_a_schermo.quanto_si_vede_la_nube()


## La fine del prologo (R-GEN-426): il testo si spegne, la nube va al posto della stella e attorno compare la Run,
## con la lastra della temperatura e l'ingranaggio; sale la barra in basso, con i pallini di Album e Tavola. Chi lo
## guardava con una partita di prima torna alla sua partita com'era (R-GEN-422).
func _finisci_il_prologo() -> void:
	if _prologo_della_partita:
		_salva()
	var finito := prologo_a_schermo
	# Il prologo non prende piu i tocchi: la Run sotto si puo gia toccare mentre compare.
	finito.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_contenitore_della_stella.modulate.a = 1.0
	var passaggio := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Con le animazioni ridotte (R-GEN-458) il passaggio va piu veloce: speed_scale accorcia insieme durate e attese.
	passaggio.set_speed_scale(1.0 / RisparmioEnergetico.durata_dei_passaggi())
	passaggio.tween_property(finito, "modulate:a", 0.0, 0.6)
	passaggio.tween_property(_contenitore_della_stella, "position", _area_della_stella.position, 0.9)
	passaggio.tween_property(_contenitore_della_stella, "size", _area_della_stella.size, 0.9)
	passaggio.tween_property(interfaccia, "modulate:a", 1.0, 0.6).set_delay(0.5)
	# La barra sale dal fondo dello schermo.
	barra.visible = true
	barra.modulate.a = 0.0
	var al_suo_posto := barra.position.y
	barra.position.y += barra.size.y
	passaggio.tween_property(barra, "position:y", al_suo_posto, 0.6).set_delay(0.7)
	passaggio.tween_property(barra, "modulate:a", 1.0, 0.6).set_delay(0.7)
	passaggio.chain().tween_callback(func():
		finito.queue_free()
		prologo_a_schermo = null
		mostra("Run")
		interfaccia.aggiorna()
		interfaccia.mostra_offline(_offline_in_attesa)
		_offline_in_attesa = {})


## La domanda a chi ha una partita di una versione senza prologo (R-GEN-422): guardarlo adesso, una volta, o no.
## Non si chiude toccando fuori, con il gesto indietro o con Esc: si risponde con un bottone, e la domanda non torna
## piu. Nessuno dei due compra, quindi nessuno e arancio (R-GEN-489): sotto, piu vicina al pollice, la pietra avorio che
## porta avanti.
func _chiedi_del_prologo() -> void:
	var guardalo := BottoneAFacce.pietra("Guardalo", BottoneAFacce.Veste.AVORIO)
	guardalo.pressed.connect(func():
		_rispondi_al_prologo()
		_comincia_il_prologo(Prologo.new(), false))
	var no := BottoneAFacce.pietra("No, grazie", BottoneAFacce.Veste.BLU)
	no.pressed.connect(func():
		_rispondi_al_prologo()
		interfaccia.mostra_offline(_offline_in_attesa)
		_offline_in_attesa = {})
	finestre.apri([Stile.testo("Il prologo", "Titolo"),
		Stile.testo("Questa versione porta il prologo: due o tre minuti dal Big Bang alla nube della prima stella, prima del Cosmo. Si guarda una volta sola, e la tua partita resta com'è."),
		Stile.testo("Vuoi guardarlo adesso?")], false, 1, [no, guardalo], true)


func _rispondi_al_prologo() -> void:
	finestre.chiudi()
	partita.prologo.domanda_da_fare = false
	_salva()


## Con --tocca la stella accesa si tocca da sola, per guardare i nodi del Tocco con il modo registrazione.
func _tocca_per_le_prove(delta: float) -> void:
	if _tocca_da_solo == "" or partita.fase != Partita.Fase.ACCESA:
		return
	_dall_ultimo_tocco += delta
	match _tocca_da_solo:
		"raffica":
			if _dall_ultimo_tocco >= 0.3:
				_dall_ultimo_tocco = 0.0
				# Un tocco sul gas e uno sulla stella, a turno.
				_tocchi_da_solo += 1
				if _tocchi_da_solo % 2 == 0:
					partita.tocca_stella_accesa(Tocco.GAS)
				else:
					partita.scorri_la_stella(Tocco.ANGOLO_DI_UNO_SWIPE)


## Il codice importato e confermato (A-GEN-095): la sua partita si salva al posto di quella di adesso, con
## l'istante del codice, e la scena riparte da capo, come all'apertura del gioco. Cosi ogni schermata legge
## la partita nuova, e il tempo dal codice arriva come offline, con la sua finestra (scelta di design).
## Da qui in poi questa scena non salva piu: salverebbe sopra la partita importata quella di prima.
## Se il salvataggio non riesce la scena non riparte: aprirebbe la partita di prima senza dire niente.
func _sostituisci_la_partita(nuova: Partita, istante: float) -> void:
	if not Salvataggio.salva_con_istante(nuova, istante):
		interfaccia.mostra_l_importazione_non_riuscita()
		return
	_sostituita = true
	# La mappa dell'albero ricorda cio che ha mostrato in una variabile statica, che la scena nuova si porta dietro.
	AlberoDisegnato.dimentica_il_visto()
	get_tree().reload_current_scene()


## La scena si chiude o riparte: un salvataggio a meta si porta in fondo, non resta appeso.
func _exit_tree() -> void:
	Salvataggio.finisci()


## Le notifiche arrivano dal sistema: chiusura della finestra, app in secondo piano su Android,
## finestra o scheda che perde il fuoco. In tutti questi casi si salva.
func _notification(cosa: int) -> void:
	if cosa in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED,
			NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if partita != null and not _sostituita:
			_salva()
	# Il gesto indietro di Android (R-GEN-354). Il gioco non si chiude da solo: in project.godot
	# "quit_on_go_back" e falso, e il gesto arriva qui come notifica.
	if cosa == NOTIFICATION_WM_GO_BACK_REQUEST:
		indietro()


## Il momento del Grande Freddo comincia (grande_freddo_a_schermo.gd): si torna alla Run, perche si spegne lei, e le
## finestre sono gia chiuse.
func _comincia_il_grande_freddo() -> void:
	mostra("Run")
	# Si spegne la stella intera, non i suoi strati.
	camera_della_run.vai(0.0)
	grande_freddo_a_schermo.comincia(_area_della_stella.get_center())


## A ogni fotogramma del momento: lo sfondo delle galassie e il disco lontano si spengono, la stella si raffredda. Il
## nero sopra tutto lo disegna grande_freddo_a_schermo.gd.
func _spegni_la_scena() -> void:
	var luce := grande_freddo_a_schermo.luce_dello_sfondo()
	sfondo.modulate.a = luce
	disco_dietro.modulate.a = luce
	interfaccia.eventi_a_schermo.dietro.modulate.a = luce
	_contenitore_della_stella.modulate = grande_freddo_a_schermo.colore_della_stella()


## Il Cosmo e tornato: lo sfondo e la stella com'erano.
func _rimetti_la_scena() -> void:
	sfondo.modulate.a = 1.0
	disco_dietro.modulate.a = 1.0
	interfaccia.eventi_a_schermo.dietro.modulate.a = 1.0
	_contenitore_della_stella.modulate = Color.WHITE


## Una pagina dell'orologio si e chiusa. Nel momento del Grande Freddo: dopo l'era oscura la pagina finale; dopo la
## pagina finale il momento e visto, si salva, e il Cosmo torna con l'orologio fermo (R-COS-488).
func _pagina_chiusa(nome: String) -> void:
	if not grande_freddo_a_schermo.attivo:
		return
	if nome == "L'era oscura":
		pagina_dell_orologio.mostra_finale(Finale.numeri_della_pagina_finale(partita), true)
	elif nome == TestiDelFinale.PAGINA_FINALE["nome"]:
		partita.finale.grande_freddo_visto = true
		_salva()
		grande_freddo_a_schermo.torna()


## Torna alla vista prima (R-GEN-354): chiude la finestra aperta; altrimenti la schermata aperta torna
## indietro da sola (la scheda all'album, l'album all'elenco). Senza niente da chiudere non fa niente.
## Vero se ha fatto qualcosa.
func indietro() -> bool:
	if pagina_dell_orologio != null and pagina_dell_orologio.visible:
		pagina_dell_orologio.chiudi()
		return true
	# Mentre lo schermo si spegne nel Grande Freddo il gesto indietro non fa niente, come il tocco (R-COS-425).
	if grande_freddo_a_schermo != null and grande_freddo_a_schermo.attivo:
		return true
	if finestre != null and finestre.aperta():
		finestre.indietro()
		return true
	# Sulla fine della run chiude la pagina del capitolo, o salta l'esplosione (R-COS-2371).
	if attiva == "Run" and fine_della_run != null and fine_della_run.indietro():
		return true
	# Nella Run il gesto indietro chiude cio che e arrivato mentre il giocatore era via.
	if attiva == "Run" and interfaccia.indietro():
		return true
	# Dalla vista strati il gesto indietro torna alla stella (R-COS-2383).
	if attiva == "Run" and stella_solida != null and stella_solida.visible and camera_della_run.destinazione > 0.0:
		camera_della_run.vai(0.0)
		return true
	if schermate.has(attiva) and schermate[attiva].has_method("indietro"):
		return schermate[attiva].indietro()
	return false


## Per le prove a mano, solo nelle versioni di debug: F9 cancella il salvataggio e riparte, F10 simula un'ora via.
## Esc vale sempre.
func _unhandled_key_input(evento: InputEvent) -> void:
	if not evento.is_pressed():
		return
	if OpzioniDiProva.di_debug and evento is InputEventKey and evento.keycode == KEY_F9:
		Salvataggio.cancella()
		get_tree().reload_current_scene()
	elif OpzioniDiProva.di_debug and evento is InputEventKey and evento.keycode == KEY_F10:
		interfaccia.mostra_offline(partita.applica_assenza(3600.0))
	elif evento is InputEventKey and evento.keycode == KEY_ESCAPE:
		# Sul PC Esc fa come il gesto indietro di Android, per provarlo.
		indietro()


## Un evento a schermo per le prove a mano (--evento): NOME, QUOTA, VARIANTE e "preso".
func _metti_l_evento(parti: PackedStringArray) -> void:
	for nome in Eventi.NOMI:
		if nome.to_lower().begins_with(parti[0].to_lower()):
			var s: Dictionary = partita.eventi.stato[nome]
			s["visibile"] = true
			s["durata"] = Eventi.durata_a_schermo(nome)
			s["trascorso"] = s["durata"] * (float(parti[1]) if parti.size() > 1 else 0.3)
			s["variante"] = float(parti[2]) if parti.size() > 2 else 0.3
			if parti.size() > 3 and parti[3] == "preso":
				# Un tocco finto dopo un terzo di secondo, per vedere la scritta di che cosa ha dato.
				var da_prendere: String = nome
				get_tree().create_timer(0.3).timeout.connect(func(): partita.tocca_evento(da_prendere))

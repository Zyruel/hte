class_name RunADueViste
extends Control
## La Run a due viste (R-COS-1991, R-COS-2425, R-COS-2382, R-COS-2222): l'intestazione, la stella intera
## (vista_stella.gd), gli acquisti con la meta della stella (vista_strati.gd), la barra di quanto la stella e fatta
## (barra_della_vita.gd), il foglio dal basso e l'anello del cuore tenuto premuto. L'intestazione e la barra stanno ferme:
## tra le due viste cambia solo il mezzo. Qui le mette insieme e le fa seguire la camera; la stella da toccare, gli eventi
## e le finestre stanno in interfaccia.gd, che qui e "ui".

## Lo spessore dell'anello del cuore e dopo quanto compare, in parte del secondo: cosi un tocco breve non lo mostra.
const SPESSORE_DELL_ANELLO := 10.0
const ANELLO_DA := 0.2
## Il raggio dell'anello: almeno quanto basta perche si veda attorno al dito, anche con il cuore piccolo, e di tanto
## fuori dal cuore, oltre l'arco del calore.
const RAGGIO_MINIMO_DELL_ANELLO := 96.0
const ANELLO_FUORI_DAL_CUORE := 44.0
## La barra finisce a questa distanza dalla navigazione, e cio che le sta sopra comincia a quest'altra.
const SOTTO_LA_BARRA := 24.0
const SOPRA_LA_BARRA := 24.0
const STACCO_DEGLI_INTERRUTTORI := 12.0
## Gli acquisti cominciano questo tanto sotto l'intestazione.
const SOPRA_GLI_ACQUISTI := 8.0

var ui: Interfaccia
var partita: Partita
var intestazione: IntestazioneDellaRun
var stella: VistaStella
var strati: VistaStrati
var barra := BarraDellaVita.new()
## Gli interruttori del Reset automatico e della Stella dopo (R-COS-2409), sopra il bottone degli acquisti.
var interruttori: Array[Interruttore] = []
## Dove comincia in alto la barra, in punti del gioco.
var cima_della_barra := 0.0
var foglio: FoglioDelSole
## Il numero della run di cui si guarda una scheda.
var _run_della_scheda := 0
var assenza := MentreEriVia.new()
var _anello := Control.new()
var _quanti_strati := 0
## Quanto dell'anello si e disegnato l'ultima volta.
var _anello_disegnato := 0.0
## Quanto e alto il foglio del Sole, l'ultima volta che si e visto: la fila in basso e la scena stanno sopra di
## lui. L'altezza e non la cima: cosi seguono il fondo se la finestra cambia misura.
var _alto_del_foglio_del_sole := 0.0


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	partita = ui.partita


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	strati = VistaStrati.new(ui)
	add_child(strati)
	stella = VistaStella.new(ui)
	stella.apri_elenco.connect(ui.apri_l_elenco)
	stella.apri_disco.connect(ui.mostra_la_scheda_del_disco)
	add_child(stella)
	add_child(barra)
	for id in ["reset_auto", "stella_dopo"]:
		var i := Interruttore.new(partita, id, Nomi.nodo(Albero.nodo_dell_albero(id)["nome"]), true)
		# Il dito che trascina da un interruttore muove la camera (R-COS-2384).
		i.gui_input.connect(func(e): ui.trascina_da_un_bottone(i, e))
		interruttori.append(i)
		add_child(i)
	intestazione = IntestazioneDellaRun.new(ui)
	intestazione.apri_elenco.connect(ui.apri_l_elenco)
	add_child(intestazione)
	_anello.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_anello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anello.draw.connect(_disegna_l_anello)
	add_child(_anello)
	foglio = FoglioDelSole.new(ui)
	foglio.item_rect_changed.connect(_segui_il_foglio_del_sole, CONNECT_DEFERRED)
	add_child(foglio)
	_run_della_scheda = partita.numero_run
	assenza.chiusa.connect(_dopo_l_assenza)
	add_child(assenza)
	stella.fila_cambiata.connect(_sulla_fila_cambiata, CONNECT_DEFERRED)
	intestazione.resized.connect(ui.misura_area_della_stella)


## La fila in basso e piu alta o piu bassa: chi le sta sopra le fa posto. E un metodo e non una funzione al volo perche
## Godot salta in silenzio la chiamata rimandata a uno schermo che intanto e stato liberato.
func _sulla_fila_cambiata() -> void:
	ui.arco_della_temperatura.lascia_libero(stella.alta_la_fila)
	if _nel_sole():
		ui.misura_area_della_stella()


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	_segui_la_camera()
	var quanto := ui.quanto_tenuto_sul_cuore()
	if quanto != _anello_disegnato:
		_anello_disegnato = quanto
		_anello.queue_redraw()


## Dove finisce in basso l'intestazione.
func _sotto_l_intestazione() -> float:
	return intestazione.position.y + intestazione.size.y


func _segui_la_camera() -> void:
	var solida := ui.stella_solida_in_vista()
	ui.eventi_a_schermo.stella_in_3d = solida
	if not solida:
		stella.disponi(_fondo_della_fila())
		stella.modulate.a = 1.0
		stella.visible = true
		strati.visible = false
		barra.visible = false
		for i in interruttori:
			i.visible = false
		# Finita la stella, i "+" dell'assenza non parlano piu di niente.
		assenza.chiudi()
		ui.eventi_a_schermo.fondo_delle_scritte = INF
		return
	var su := ui.punto_del_disegno()
	CameraDellaStella.misura_la_stella(partita.quota_del_compagno() > 0.0, partita.disco.attivo)
	var alta := barra.disponi(get_viewport().get_visible_rect().size.x - 2.0 * Stile.MARGINE_DELLA_RUN)
	cima_della_barra = _sopra_la_barra() - SOTTO_LA_BARRA - alta
	barra.visible = not assenza.visible
	strati.indietro.visible = not assenza.visible
	barra.position = Vector2(Stile.MARGINE_DELLA_RUN, cima_della_barra)
	var t := ui.camera_della_run.posizione
	stella.disponi(cima_della_barra - SOPRA_LA_BARRA)
	stella.segui(t)
	stella.appena_nata(ui.nascita)
	barra.modulate.a = ui.nascita
	var cima_degli_acquisti := _sotto_l_intestazione() + SOPRA_GLI_ACQUISTI
	if assenza.visible:
		cima_degli_acquisti = assenza.disponi(cima_degli_acquisti, cima_della_barra)
	strati.segui(t, _quanti_strati, su, cima_degli_acquisti, cima_della_barra - SOPRA_LA_BARRA)
	_posa_gli_interruttori()
	_dillo_agli_eventi(t, su)


## Uno accanto all'altro sopra il bottone degli acquisti, e con lui svaniscono andando agli acquisti. Uno solo sta in
## mezzo.
func _posa_gli_interruttori() -> void:
	var accesi := interruttori.filter(func(i): return partita.albero.livello(i.id) > 0)
	var larghezza := get_viewport().get_visible_rect().size.x
	var lato := (larghezza - 2.0 * Stile.MARGINE_DELLA_RUN - STACCO_DEGLI_INTERRUTTORI) / 2.0
	var tutti := accesi.size() * (lato + STACCO_DEGLI_INTERRUTTORI) - STACCO_DEGLI_INTERRUTTORI
	var y := cima_della_barra - SOPRA_LA_BARRA - stella.alta_la_fila - STACCO_DEGLI_INTERRUTTORI - Stile.MISURA_DEL_TOCCO
	for i in interruttori:
		var n := accesi.find(i)
		i.visible = n >= 0 and stella.visible
		i.modulate.a = stella.modulate.a * ui.nascita
		if n >= 0:
			i.position = Vector2((larghezza - tutti) / 2.0 + n * (lato + STACCO_DEGLI_INTERRUTTORI), y)
			i.size = Vector2(lato, Stile.MISURA_DEL_TOCCO)


## Da dove, sullo schermo, il cielo si spegne e quanto, da 0 a 1 (R-COS-2403): da sotto l'intestazione, andando agli
## acquisti, perche i resti non passino dietro le scritte.
func cielo_spento() -> Array:
	return [_sotto_l_intestazione(), smoothstep(0.65, 1.0, minf(ui.camera_della_run.posizione, 1.0))]


## I posti degli eventi nelle due viste (R-COS-1980, R-COS-2400): la stella intera; negli acquisti la fascia di cielo tra
## l'intestazione e la stella, a sinistra delle righe, e il cuore che esce dal lato.
func _dillo_agli_eventi(t: float, su: float) -> void:
	var eventi := ui.eventi_a_schermo
	var da := eventi.position
	var lontana := CameraDellaStella.centro_e_raggio(0.0, _quanti_strati)
	eventi.centro_da_lontano = lontana[0] * su - da
	eventi.raggio_da_lontano = lontana[1] * su
	eventi.cima_da_lontano = CameraDellaStella.posto_del_cuore(0.0, _quanti_strati) * su - da
	eventi.quanto_dentro = smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	var sopra := _sotto_l_intestazione() - da.y
	var vicina := CameraDellaStella.centro_e_raggio(1.0, _quanti_strati)
	eventi.cielo_degli_strati = Rect2(0.0, sopra, VistaStrati.INIZIO_DELLA_RIGA * su,
		maxf((vicina[0].y - float(vicina[1])) * su - da.y - sopra, 0.0))
	var cuore := CameraDellaStella.cuore_a_schermo(1.0, _quanti_strati)
	eventi.cuore_in_fondo = Vector2(maxf(cuore[0].x, float(cuore[1]) * 0.5), cuore[0].y) * su - da
	eventi.fondo_delle_scritte = cima_della_barra - da.y
	_dillo_al_calore(t, su)


## L'arco del calore appena fuori dal cuore, nella vista stella e nella vista strati, mai dentro (R-COS-2256).
func _dillo_al_calore(t: float, su: float) -> void:
	var tocco := ui.tocco_a_schermo
	var dentro := ui.eventi_a_schermo.quanto_dentro
	var p := CameraDellaStella.parametri(t)
	var cupola := CameraDellaStella.proietta(Vector3(0, 0, -_quanti_strati * CameraDellaStella.PASSO), p)
	var centro: Vector2 = cupola["punto"] * su - tocco.position
	var cuore := CameraDellaStella.bordi(t, _quanti_strati)[_quanti_strati] * float(cupola["scala"]) * su
	tocco.fondo = cima_della_barra - tocco.position.y
	var stella_intera := CameraDellaStella.centro_e_raggio(t, _quanti_strati)
	tocco.centro_della_stella = stella_intera[0] * su - tocco.position
	tocco.raggio_della_stella = float(stella_intera[1]) * su
	tocco.centro_dell_arco = centro
	tocco.raggio_dell_arco = cuore + ToccoASchermo.SPESSORE_DELL_ARCO
	tocco.lunghezza_dell_arco = lerpf(ToccoASchermo.LUNGHEZZA_DELL_ARCO[0], ToccoASchermo.LUNGHEZZA_DELL_ARCO[1], dentro)


# ---------- quello che chiede l'interfaccia ----------

func aggiorna() -> void:
	Passi.falli(passi_dell_aggiornamento(true))


## Lo stesso lavoro diviso in passi, per farne uno a fotogramma (R-GEN-556). Con "tutto" falso si salta la vista che
## non si vede e verso cui la camera non sta andando: la riprende il giro che comincia quando la camera si muove.
func passi_dell_aggiornamento(tutto: bool) -> Array[Callable]:
	var solida := ui.stella_solida_in_vista()
	var passi: Array[Callable] = []
	if tutto or serve_la_vista(0):
		passi.append(func(): stella.aggiorna(ui.stella_solida_in_vista()))
	if solida:
		if tutto or serve_la_vista(1):
			passi.append_array(strati.passi_dell_aggiornamento())
		passi.append(_aggiorna_la_barra)
	passi.append(func(): intestazione.aggiorna(partita))
	passi.append(_togli_la_scheda_della_run_di_prima)
	passi.append(_tieni_il_foglio_del_sole)
	passi.append(foglio.aggiorna)
	passi.append(_segui_la_camera)
	return passi


## Se la vista 0 (la stella) o 1 (gli strati) si vede, o la camera sta per mostrarla.
func serve_la_vista(vista: int) -> bool:
	var camera := ui.camera_della_run
	if not ui.stella_solida_in_vista():
		return vista == 0
	if vista == 0:
		return minf(camera.posizione, camera.destinazione) < 1.0
	return maxf(camera.posizione, camera.destinazione) > 0.0


func _aggiorna_la_barra() -> void:
	_quanti_strati = StratiDellaRun.strati_visibili(partita).size()
	barra.aggiorna(partita)
	for i in interruttori:
		i.aggiorna()


func _nel_sole() -> bool:
	return partita.e_la_run_del_sole and partita.fase == Partita.Fase.ACCESA


## Nella run del Sole, dopo l'accensione, il foglio del disco e sempre aperto e la vista strati non c'e (R-COS-2428).
func _tieni_il_foglio_del_sole() -> void:
	if not _nel_sole():
		_alto_del_foglio_del_sole = 0.0
		if foglio.visible:
			foglio.mostra(false)
			ui.misura_area_della_stella()
		return
	if not foglio.visible:
		foglio.mostra(true)
		ui.misura_area_della_stella()
	# Non ci si fida del solo segnale del foglio: riaperto con la misura che aveva non ne manda nessuno.
	_segui_il_foglio_del_sole.call_deferred()


## Il foglio del Sole cambia altezza con quello che porta: la fila in basso e la scena lo seguono.
func _segui_il_foglio_del_sole() -> void:
	if not foglio.visible:
		return
	var alto := _sopra_la_barra() - foglio.position.y
	if not is_equal_approx(_alto_del_foglio_del_sole, alto):
		_alto_del_foglio_del_sole = alto
		ui.misura_area_della_stella()


func _sopra_la_barra() -> float:
	return get_viewport().get_visible_rect().size.y - Barra.ALTEZZA


## Dove finisce la fila in basso: sopra la barra, o nella run del Sole sopra il foglio del disco.
func _fondo_della_fila() -> float:
	return _sopra_la_barra() - (_alto_del_foglio_del_sole if _nel_sole() else 0.0)


## Con la stella in 3D tutto lo schermo sopra la barra; senza, da sotto l'intestazione, e nella run del Sole fino
## alla fila in basso.
func area_della_scena() -> Rect2:
	var schermo := get_viewport().get_visible_rect().size
	var sopra := Stile.margine_alto(get_viewport())
	var sotto := schermo.y - Barra.ALTEZZA
	if not ui.stella_solida_in_vista():
		sopra = _sotto_l_intestazione()
		if _nel_sole() and _alto_del_foglio_del_sole > 0.0:
			sotto = _fondo_della_fila() - stella.alta_la_fila
	return Rect2(0.0, sopra, schermo.x, maxf(sotto - sopra, 0.0))


func disponi(area: Rect2) -> void:
	var schermo := get_viewport().get_visible_rect().size
	var fondo := schermo.y - Barra.ALTEZZA
	if not ui.stella_solida_in_vista():
		stella.disponi(_fondo_della_fila())
	ui.arco_della_temperatura.lascia_libero(stella.alta_la_fila)
	var sopra := Stile.margine_alto(get_viewport())
	foglio.disponi(Rect2(0.0, sopra, area.size.x, fondo - sopra))


func disponi_pannelli() -> void:
	var sopra := Stile.margine_alto(get_viewport()) + 8.0
	intestazione.position = Vector2(Stile.MARGINE_DELLA_RUN, sopra)
	intestazione.size = Vector2(get_viewport().get_visible_rect().size.x - 2.0 * Stile.MARGINE_DELLA_RUN, 0.0)
	ui.aggiorna()
	ui.misura_area_della_stella()


## Cio che e arrivato mentre il giocatore era via, sulla stella (mentre_eri_via.gd). Rende falso se qui non si puo dire,
## perche la stella in 3D non c'e o davanti c'e un'altra schermata: allora lo dice la finestra.
func mostra_l_assenza(esito: Dictionary) -> bool:
	if not ui.stella_solida_in_vista() or not is_visible_in_tree():
		return false
	ui.chiudi_la_scheda()
	strati.arrivati = esito["guadagni"]
	assenza.mostra(esito)
	ui.camera_della_run.salta(1)
	aggiorna()
	return true


func _dopo_l_assenza() -> void:
	strati.arrivati = {}
	aggiorna()


## Una scheda aperta quando la run finisce non resta davanti alla nube di quella dopo.
func _togli_la_scheda_della_run_di_prima() -> void:
	if partita.numero_run != _run_della_scheda:
		_run_della_scheda = partita.numero_run
		ui.chiudi_la_scheda()


## Il gesto indietro chiude cio che e arrivato nell'assenza (R-GEN-354).
func indietro() -> bool:
	if assenza.visible:
		assenza.chiudi()
		return true
	return false


## Il raggio dell'anello per un cuore di quel raggio a schermo: fuori dal dito e dall'arco del calore; negli strati,
## dove il cuore e grande quanto lo schermo, al massimo tre decimi della sua larghezza.
static func raggio_dell_anello(cuore: float, larghezza: float) -> float:
	return minf(maxf(RAGGIO_MINIMO_DELL_ANELLO, cuore + ANELLO_FUORI_DAL_CUORE), larghezza * 0.3)


## Il cuore tenuto premuto: un anello che si chiude in un secondo (R-COS-2224).
func _disegna_l_anello() -> void:
	if _anello_disegnato < ANELLO_DA or not ui.stella_solida_in_vista():
		return
	var su := ui.punto_del_disegno()
	var c := CameraDellaStella.cuore_a_schermo(ui.camera_della_run.posizione, _quanti_strati)
	var centro: Vector2 = c[0] * su
	var raggio := raggio_dell_anello(c[1] * su, get_viewport().get_visible_rect().size.x)
	# Negli acquisti il centro del cuore sta sul lato dello schermo: l'anello sta nella sua parte che si vede.
	centro.x = maxf(centro.x, raggio * 0.4)
	_anello.draw_arc(centro, raggio, -PI / 2.0, -PI / 2.0 + TAU * _anello_disegnato, 64, Stile.C_FONDO,
		SPESSORE_DELL_ANELLO + 6.0, true)
	_anello.draw_arc(centro, raggio, -PI / 2.0, -PI / 2.0 + TAU * _anello_disegnato, 64, Stile.C_ACCENTO,
		SPESSORE_DELL_ANELLO, true)

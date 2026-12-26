class_name RunADueViste
extends Control
## La Run a due viste (R-COS-1991, R-COS-1964 - R-COS-1975): l'intestazione, la vista stella (vista_stella.gd), la vista
## strati (vista_strati.gd), il foglio dal basso e l'anello del cuore tenuto premuto. Qui le mette insieme e le fa seguire
## la camera; la stella da toccare, gli eventi e le finestre stanno in interfaccia.gd, che qui e "ui".

## Lo spessore dell'anello del cuore, il suo raggio in parte di quello del cuore, e dopo quanto compare, in parte del
## secondo: cosi un tocco breve non lo mostra.
const SPESSORE_DELL_ANELLO := 10.0
const RAGGIO_DELL_ANELLO := 0.8
const ANELLO_DA := 0.2
## Il raggio dell'arco del calore nella vista strati, in parte di quello del cuore: fuori dall'anello del cuore tenuto
## premuto. Nella vista stella l'arco sta appena fuori dal cuore, per non coprire il numero (R-COS-2114).
const PARTE_DEL_CUORE_PER_IL_CALORE := 0.89

var ui: Interfaccia
var partita: Partita
var intestazione: IntestazioneDellaRun
var stella: VistaStella
var strati: VistaStrati
var foglio: FoglioDellaRun
var _anello := Control.new()
var _quanti_strati := 0
## Quanto dell'anello si e disegnato l'ultima volta.
var _anello_disegnato := 0.0
## Quanto e alto il foglio del Sole, l'ultima volta che si e visto: la fila in basso e la scena stanno sopra di lui
## anche con l'elenco aperto, che le copre senza spostarle (R-COS-1967). L'altezza e non la cima: cosi seguono il fondo
## se la finestra cambia misura con l'elenco aperto.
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
	stella.apri_elenco.connect(apri_l_elenco)
	stella.apri_disco.connect(mostra_la_scheda_del_disco)
	add_child(stella)
	intestazione = IntestazioneDellaRun.new(ui)
	add_child(intestazione)
	_anello.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_anello.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anello.draw.connect(_disegna_l_anello)
	add_child(_anello)
	# Il foglio copre solo il basso: la stella resta in vista, e continua a muoversi (R-COS-1967).
	foglio = FoglioDellaRun.new(ui)
	foglio.chiuso.connect(_sul_foglio_chiuso)
	foglio.item_rect_changed.connect(_segui_il_foglio_del_sole, CONNECT_DEFERRED)
	add_child(foglio)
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
		stella.modulate.a = 1.0
		stella.visible = true
		strati.visible = false
		return
	var su := ui.punto_del_disegno()
	var altezza := get_viewport().get_visible_rect().size.y
	CameraDellaStella.misura_la_stella(partita.quota_del_compagno() > 0.0, partita.disco.attivo)
	# Se le righe e il cuore non stanno nello schermo la camera scende oltre la vista strati (R-COS-1958).
	var fondo := VistaStrati.cima_della_cupola(1.0, _quanti_strati) \
		+ (VistaStrati.STACCO_DAL_BORDO_DEL_CUORE + strati.alto_del_cuore() + 8.0) / su
	ui.camera_della_run.oltre = fondo - (altezza - Barra.ALTEZZA) / su
	var t := ui.camera_della_run.posizione
	stella.segui(t, _quanti_strati, su)
	strati.segui(t, _quanti_strati, su, _sotto_l_intestazione())
	_dillo_agli_eventi(t, su)
	# Il Berillio-8 compare sopra il cuore, dove sta il numero: finche c'e, il testo si fa da parte.
	var quanto_il_testo := 0.2 if partita.eventi.visibile("Berillio-8") else 1.0
	stella.attenua_il_cuore(quanto_il_testo)
	strati.attenua_il_cuore(quanto_il_testo)


## Da dove, sullo schermo, il cielo si spegne e quanto, da 0 a 1 (R-COS-2047): la riga dell'Accrescimento, man mano che
## si entra negli strati, perche i resti non passino dietro le sue scritte.
func cielo_spento() -> Array:
	var t := ui.camera_della_run.posizione
	var riga := CameraDellaStella.posto_dello_strato(0, t, _quanti_strati).y * ui.punto_del_disegno() \
		- Stile.ALTEZZA_DEL_BOTTONE_DELLO_STRATO / 2.0
	return [riga, smoothstep(0.65, 1.0, minf(t, 1.0))]


## I posti degli eventi nelle due viste (R-COS-1980, R-COS-1981): la stella vista da lontano, il cielo della vista
## strati, dall'intestazione alla riga dell'Accrescimento, e il posto nel cuore, sotto il suo testo.
func _dillo_agli_eventi(t: float, su: float) -> void:
	var eventi := ui.eventi_a_schermo
	var da := eventi.position
	var lontana := CameraDellaStella.centro_e_raggio(0.0, _quanti_strati)
	eventi.centro_da_lontano = lontana[0] * su - da
	eventi.raggio_da_lontano = lontana[1] * su
	eventi.cima_da_lontano = CameraDellaStella.posto_del_numero(0.0, _quanti_strati) * su - da
	eventi.quanto_dentro = smoothstep(0.0, 1.0, clampf(t, 0.0, 1.0))
	var sopra := _sotto_l_intestazione() - da.y
	var riga := CameraDellaStella.posto_dello_strato(0, 1.0, _quanti_strati).y * su \
		- Stile.ALTEZZA_DEL_BOTTONE_DELLO_STRATO / 2.0 - da.y
	eventi.cielo_degli_strati = Rect2(0.0, sopra, eventi.size.x, maxf(riga - sopra, 0.0))
	var cima := VistaStrati.cima_della_cupola(maxf(t, 1.0), _quanti_strati) * su - da.y
	eventi.cuore_in_fondo = Vector2(eventi.size.x / 2.0, minf(cima + (eventi.size.y - cima) * 0.75, eventi.size.y - 50.0))
	_dillo_al_calore(t, su)


## L'arco del calore al bordo del cuore (R-COS-1976). Nella vista stella appena fuori. Nella vista strati il cuore e
## grande come lo schermo, e l'arco sta dentro, sotto il testo del cuore; con molti strati li sotto non c'e posto, e sta
## sul bordo, sopra il testo.
func _dillo_al_calore(t: float, su: float) -> void:
	var tocco := ui.tocco_a_schermo
	var dentro := ui.eventi_a_schermo.quanto_dentro
	var p := CameraDellaStella.parametri(t, _quanti_strati)
	var cupola := CameraDellaStella.proietta(Vector3(0, 0, -_quanti_strati * CameraDellaStella.PASSO), p)
	var centro: Vector2 = cupola["punto"] * su - tocco.position
	var cuore := CameraDellaStella.bordi(t, _quanti_strati)[_quanti_strati] * float(cupola["scala"]) * su
	var bordo := VistaStrati.cima_della_cupola(t, _quanti_strati) * su - tocco.position.y
	var sotto_il_testo := bordo + VistaStrati.STACCO_DAL_BORDO_DEL_CUORE + strati.alto_del_cuore() + 20.0
	var negli_strati := minf(cuore * PARTE_DEL_CUORE_PER_IL_CALORE, centro.y - sotto_il_testo)
	# Senza posto sotto il testo l'arco sta sul bordo del cuore, qualunque sia il suo raggio li.
	if centro.y - negli_strati > get_viewport().get_visible_rect().size.y - Barra.ALTEZZA - tocco.position.y - 20.0:
		negli_strati = centro.y - bordo - 4.0
	tocco.centro_dell_arco = centro
	tocco.raggio_dell_arco = lerpf(cuore + ToccoASchermo.SPESSORE_DELL_ARCO, negli_strati, dentro)
	tocco.lunghezza_dell_arco = lerpf(ToccoASchermo.LUNGHEZZA_DELL_ARCO[0], ToccoASchermo.LUNGHEZZA_DELL_ARCO[1], dentro)


# ---------- quello che chiede l'interfaccia ----------

func aggiorna() -> void:
	var solida := ui.stella_solida_in_vista()
	intestazione.aggiorna(partita)
	stella.aggiorna(solida)
	if solida:
		_quanti_strati = StratiDellaRun.stato(partita)["strati"].size()
		strati.aggiorna()
	_tieni_il_foglio_del_sole()
	if foglio.aperto():
		foglio.aggiorna()
	_segui_la_camera()


func _nel_sole() -> bool:
	return partita.e_la_run_del_sole and partita.fase == Partita.Fase.ACCESA


## Nella run del Sole, dopo l'accensione, il foglio del disco e sempre aperto e la vista strati non c'e (R-COS-1986).
## Sopra ci si apre l'elenco degli elementi; chiuso quello, torna il disco. Un elenco gia aperto prima che il foglio
## del Sole si sia visto (lasciato aperto durante l'innesco) si sostituisce: la fila non saprebbe dove stare.
func _tieni_il_foglio_del_sole() -> void:
	if not _nel_sole():
		_alto_del_foglio_del_sole = 0.0
		if foglio.modo == FoglioDellaRun.SOLE:
			foglio.chiudi()
		return
	var elenco_sopra := foglio.modo == FoglioDellaRun.ELENCO and _alto_del_foglio_del_sole > 0.0
	if foglio.modo != FoglioDellaRun.SOLE and not elenco_sopra:
		foglio.apri(FoglioDellaRun.SOLE)
		ui.misura_area_della_stella()
	# Non ci si fida del solo segnale del foglio: riaperto con la misura che aveva non ne manda nessuno.
	if foglio.modo == FoglioDellaRun.SOLE:
		_segui_il_foglio_del_sole.call_deferred()


func _sul_foglio_chiuso() -> void:
	_tieni_il_foglio_del_sole()
	ui.misura_area_della_stella()


## Il foglio del Sole cambia altezza con quello che porta: la fila in basso e la scena lo seguono.
func _segui_il_foglio_del_sole() -> void:
	if foglio.modo != FoglioDellaRun.SOLE:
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


func apri_l_elenco() -> void:
	foglio.apri(FoglioDellaRun.ELENCO)
	ui.misura_area_della_stella()


func scorri_l_elenco(punti: int) -> void:
	foglio.scorri_l_elenco(punti)


func mostra_la_scheda_del_disco() -> void:
	foglio.apri(FoglioDellaRun.DISCO)
	ui.misura_area_della_stella()


## Il gesto indietro chiude il foglio (R-GEN-354).
func indietro() -> bool:
	if foglio.aperto() and foglio.chiudibile():
		foglio.chiudi()
		return true
	return false


## Il cuore tenuto premuto: un anello che si chiude in un secondo (R-COS-2091).
func _disegna_l_anello() -> void:
	if _anello_disegnato < ANELLO_DA or not ui.stella_solida_in_vista():
		return
	var su := ui.punto_del_disegno()
	var c := CameraDellaStella.cuore_a_schermo(ui.camera_della_run.posizione, _quanti_strati)
	var centro: Vector2 = c[0] * su
	var raggio: float = c[1] * su * RAGGIO_DELL_ANELLO
	# Nella vista strati il cuore e grande quanto lo schermo: l'anello sta nella sua parte che si vede.
	raggio = minf(raggio, get_viewport().get_visible_rect().size.x * 0.3)
	centro.y = minf(centro.y, get_viewport().get_visible_rect().size.y - Barra.ALTEZZA - raggio * 0.4)
	_anello.draw_arc(centro, raggio, -PI / 2.0, -PI / 2.0 + TAU * _anello_disegnato, 64, Stile.C_FONDO,
		SPESSORE_DELL_ANELLO + 6.0, true)
	_anello.draw_arc(centro, raggio, -PI / 2.0, -PI / 2.0 + TAU * _anello_disegnato, 64, Stile.C_ACCENTO,
		SPESSORE_DELL_ANELLO, true)

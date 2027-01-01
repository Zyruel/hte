class_name VistaStella
extends Control
## La vista stella della Run a due viste (R-COS-2394, R-COS-2426): sotto la stella intera il bottone che porta agli
## acquisti, arancio e con quanti sono pronti se ce n'e, il Banco a sinistra e il Disco a destra. Quanto la stella e
## fatta lo dice, sotto, barra_della_vita.gd. Le scorte sotto la stella restano solo nella run del Sole, che non ha
## acquisti. Legge la partita e non fa conti (R-GEN-327).

## Il tocco sulle scorte del Sole chiede l'elenco degli elementi, quello sul bottone
## Disco la sua scheda.
signal apri_elenco
signal apri_disco
## La fila in basso, con cio che le sta sopra, e diventata piu alta o piu bassa.
signal fila_cambiata

## L'altezza della fila in basso: il bottone degli acquisti, il Banco e il Disco.
const ALTEZZA_DELLA_FILA := 96.0
## Lo spazio in piu per ogni punta del bottone degli acquisti.
const PUNTA := 28.0
const LARGHEZZA_DEI_BOTTONI := 128.0
## Quanti elementi con un effetto, che non pagano generatori, stanno nelle scorte del Sole uno per uno: di piu diventano
## un conto solo ("✦ 23 elementi"), perche le scorte non salgano sopra la scena. L'elenco li ha tutti.
const EFFETTI_IN_VISTA := 3

var ui: Interfaccia
var partita: Partita
var acquisti := Button.new()
var scorte := Button.new()
var _file_delle_scorte := HFlowContainer.new()
var _banco: Button
var _pallino_del_banco: Control
var disco: Button
var _pronti := 0
## Il fondo dello spazio libero, dove finisce la fila in basso.
var _fondo := 0.0
## Quanto spazio prendono, dal fondo in su, la fila e cio che le sta sopra.
var alta_la_fila := 0.0


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	partita = ui.partita
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Stile.senza_lastra(scorte)
	_file_delle_scorte.alignment = FlowContainer.ALIGNMENT_CENTER
	# Tra una coppia e l'altra almeno 28 punti: con i 3 di stacco del tassello sono 31 (R-COS-2241).
	_file_delle_scorte.add_theme_constant_override("h_separation", Stile.SPAZIO_TRA_LE_SCORTE)
	_file_delle_scorte.add_theme_constant_override("v_separation", Stile.SPAZIO_TRA_LE_FILE_DELLE_SCORTE)
	_file_delle_scorte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_file_delle_scorte.minimum_size_changed.connect(_disponi_la_fila, CONNECT_DEFERRED)
	scorte.add_child(_file_delle_scorte)
	scorte.pressed.connect(func(): apri_elenco.emit())
	add_child(scorte)

	acquisti = Stile.bottone("Acquisti")
	BottoneAFacce.vesti(acquisti, BottoneAFacce.Veste.BLU)
	acquisti.set_meta("punte", true)
	BottoneAFacce.scritta_grande(acquisti)
	acquisti.add_theme_font_override("font", Stile.carattere_dei_numeri())
	acquisti.pressed.connect(func(): ui.camera_della_run.vai(1.0))
	acquisti.minimum_size_changed.connect(_disponi_la_fila, CONNECT_DEFERRED)
	add_child(acquisti)

	_banco = _bottone_piccolo("Banco")
	_banco.pressed.connect(ui.apri_il_banco)
	_pallino_del_banco = Barra._pallino()
	_banco.add_child(_pallino_del_banco)
	disco = _bottone_piccolo("Disco")
	disco.pressed.connect(func(): apri_disco.emit())
	# La scritta del Disco cambia con la polvere: il bottone si allarga, e va rimesso dentro lo schermo.
	disco.minimum_size_changed.connect(_disponi_la_fila, CONNECT_DEFERRED)

	# Il dito che trascina da un bottone muove la camera (R-COS-2384).
	for b in [scorte, acquisti, _banco, disco]:
		b.gui_input.connect(func(e): ui.trascina_da_un_bottone(b, e))


## Banco e Disco: bottoni blu, come gli altri (R-COS-2404).
func _bottone_piccolo(scritta: String) -> Button:
	var b := Stile.bottone(scritta)
	BottoneAFacce.vesti(b, BottoneAFacce.Veste.BLU)
	b.add_theme_font_size_override("font_size", Stile.CARATTERE_DELLA_RUN)
	b.custom_minimum_size = Vector2(LARGHEZZA_DEI_BOTTONI, Stile.MISURA_DEL_TOCCO)
	add_child(b)
	return b


## "solida" e vero con la stella in 3D a schermo: senza (l'innesco, la nube) non c'e il bottone degli acquisti.
func aggiorna(solida: bool) -> void:
	acquisti.visible = solida
	_aggiorna_le_scorte()
	_banco.visible = Banco.aperto(partita)
	_pallino_del_banco.visible = partita.banco.una_si_puo_fare(partita)
	# Il disco dal capitolo 5 (R-COS-2394); nella run del Sole la sua scheda e sempre aperta, senza bottone.
	disco.visible = partita.capitolo() >= 5 and not partita.e_la_run_del_sole
	if disco.visible:
		var d := partita.disco
		disco.text = "Disco · %s" % SchedaDelleZone.numero(d.polvere_disponibile()) if d.attivo else "Disco"
	if not solida:
		# Nella run del Sole, senza la stella in 3D, la scena finisce sopra la fila: la sua altezza si tiene aggiornata.
		if partita.e_la_run_del_sole:
			_disponi_la_fila()
		return
	var pronti := StratiDellaRun.acquisti_pronti(partita)
	if pronti == _pronti:
		return
	_pronti = pronti
	acquisti.text = scritta_degli_acquisti(pronti)
	BottoneAFacce.imposta_veste(acquisti, BottoneAFacce.Veste.ARANCIO if pronti > 0 else BottoneAFacce.Veste.BLU)


## Mentre la stella nasce dalla nube il bottone degli acquisti compare con lei (R-COS-2412), e prima non si tocca. Il Banco
## e il Disco c'erano gia nell'innesco, e restano.
func appena_nata(quanto: float) -> void:
	acquisti.modulate.a = quanto
	acquisti.mouse_filter = Control.MOUSE_FILTER_STOP if quanto > 0.5 else Control.MOUSE_FILTER_IGNORE


## La scritta del bottone che porta agli acquisti: quanti sono pronti, se ce n'e (R-COS-2394).
static func scritta_degli_acquisti(pronti: int) -> String:
	return "Acquisti" if pronti == 0 else "Acquisti %d" % pronti


func _aggiorna_le_scorte() -> void:
	# Le scorte sotto la stella solo nel Sole, che non ha acquisti.
	if not partita.e_la_run_del_sole:
		if scorte.visible:
			_disponi_la_fila.call_deferred()
		scorte.visible = false
		return
	var paganti := StratiDellaRun.scorte(partita)
	var con_effetto := ElencoDegliElementi.elementi_con_effetto(EffettiDegliElementi.nella_run(partita))
	var solo_effetto: Array = con_effetto.filter(func(e): return not e in paganti)
	var elementi := paganti.duplicate()
	if solo_effetto.size() <= EFFETTI_IN_VISTA:
		elementi.append_array(solo_effetto)
	var testi := []
	for e in elementi:
		var scritta := "%s " % ElencoDegliElementi.SEGNO_DELL_EFFETTO if e in con_effetto else ""
		scritta += Nomi.numero(e)
		if e in paganti:
			scritta += " " + partita.disponibile(e).testo()
		testi.append(scritta)
	if solo_effetto.size() > EFFETTI_IN_VISTA:
		testi.append("%s %d elementi" % [ElencoDegliElementi.SEGNO_DELL_EFFETTO, solo_effetto.size()])
	if _file_delle_scorte.get_child_count() != testi.size():
		Stile.svuota(_file_delle_scorte)
		for i in testi.size():
			var nuovo := TestoConTasselli.nuovo("", "ScorteSottoLaStella", TestoConTasselli.Modo.INTERO)
			nuovo.stacco_dopo_il_tassello = Stile.STACCO_TRA_TASSELLO_E_SCORTA
			nuovo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_file_delle_scorte.add_child(nuovo)
	for i in testi.size():
		(_file_delle_scorte.get_child(i) as TestoConTasselli).text = testi[i]
	var con_scorte := not testi.is_empty()
	if scorte.visible != con_scorte:
		_disponi_la_fila.call_deferred()
	scorte.visible = con_scorte


## Mette la fila in basso, che finisce a "fondo".
func disponi(fondo: float) -> void:
	if fondo == _fondo:
		return
	_fondo = fondo
	_disponi_la_fila()


func _disponi_la_fila() -> void:
	if not is_inside_tree():
		return
	var larghezza := get_viewport().get_visible_rect().size.x
	var y := _fondo - ALTEZZA_DELLA_FILA
	acquisti.size = Vector2(acquisti.get_combined_minimum_size().x + 2.0 * PUNTA, ALTEZZA_DELLA_FILA)
	acquisti.position = Vector2((larghezza - acquisti.size.x) / 2.0, y)
	var lato := Stile.MARGINE_DELLA_RUN
	var alto_dei_bottoni := y + (ALTEZZA_DELLA_FILA - Stile.MISURA_DEL_TOCCO) / 2.0
	_banco.size = Vector2(LARGHEZZA_DEI_BOTTONI, Stile.MISURA_DEL_TOCCO)
	_banco.position = Vector2(lato, alto_dei_bottoni)
	disco.size = Vector2(LARGHEZZA_DEI_BOTTONI, Stile.MISURA_DEL_TOCCO)
	# Con una scritta lunga il bottone e piu largo della sua misura minima.
	disco.position = Vector2(larghezza - lato - disco.size.x, alto_dei_bottoni)
	# Con tanta polvere il Disco si allarga verso il mezzo: Acquisti gli fa posto.
	if disco.visible:
		acquisti.position.x = minf(acquisti.position.x, disco.position.x - acquisti.size.x - Stile.MARGINE_DELLA_RUN / 2.0)
	var larghezza_delle_scorte := larghezza - 2.0 * Stile.MARGINE_DELLA_RUN
	_file_delle_scorte.position = Vector2.ZERO
	_file_delle_scorte.size = Vector2(larghezza_delle_scorte, 0.0)
	var alte := maxf(_file_delle_scorte.get_combined_minimum_size().y, Stile.MISURA_DEL_TOCCO)
	_file_delle_scorte.position.y = (alte - _file_delle_scorte.get_combined_minimum_size().y) / 2.0
	scorte.size = Vector2(larghezza_delle_scorte, alte)
	scorte.position = Vector2(Stile.MARGINE_DELLA_RUN, y - alte - Stile.SPAZIO_SOTTO_LE_SCORTE)
	var cima := _fondo
	for pezzo: Control in [scorte, acquisti, _banco, disco]:
		if pezzo.visible:
			cima = minf(cima, pezzo.position.y)
	if not is_equal_approx(alta_la_fila, _fondo - cima):
		alta_la_fila = _fondo - cima
		fila_cambiata.emit()


## Segue la camera: la vista sfuma andando agli acquisti.
func segui(t: float) -> void:
	var quanto := 1.0 - smoothstep(0.0, 0.4, t)
	modulate.a = quanto
	visible = quanto > 0.01

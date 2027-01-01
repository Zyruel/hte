class_name FoglioDelSole
extends PanelContainer
## Il disco guidato della run del Sole (R-COS-1354, R-COS-2428): sta in fondo alla Run, sempre aperto dopo l'accensione,
## e porta l'avviso del Sistema Solare completo e, quando ci sono anche le ultime lune e gli ultimi anelli, il bottone che
## chiude la run (R-COS-612). E un pezzo della schermata, non una scheda: le schede di dettaglio stanno in Finestre.

## Non cresce piu di questa parte dello spazio che ha: oltre, il contenuto scorre.
const ALTEZZA_RELATIVA := 0.62
## Meno di cosi di scorrimento non ha senso: il contenuto resterebbe una fessura.
const ALTEZZA_MINIMA_DELLO_SCORRIMENTO := 80.0

var partita: Partita
var _scorri := ScrollContainer.new()
var _contenuto := VBoxContainer.new()
var _sole: SchedaDellaRunDelSole
var _completo := VBoxContainer.new()
var _avviso := Stile.testo("")
var _chiudi_la_run := Stile.bottone_del_reset("Chiudi la run del Sole")
## Lo spazio in cui sta, dall'ultima disposizione.
var _area := Rect2()


func _init(ui: Interfaccia) -> void:
	partita = ui.partita
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Un foglio liscio, come le finestre, con le loro scritte e i margini della Run (R-GEN-562).
	var fondo := StileDiPietra.foglio(Stile.C_PANNELLO, Stile.MARGINE_DELLA_RUN)
	fondo.content_margin_top = Stile.SOPRA_IL_TITOLO_DEL_FOGLIO
	add_theme_stylebox_override("panel", fondo)
	theme = Stile.tema_del_foglio()
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA_DEL_FOGLIO)
	colonna.add_child(Stile.testo("Il disco del Sole", "Sezione"))
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_contenuto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contenuto.add_theme_constant_override("separation", Stile.SPAZIO_NEL_CONTENUTO_DEL_FOGLIO)
	_completo.add_child(_avviso)
	BottoneAFacce.vesti_del_reset(_chiudi_la_run)
	_chiudi_la_run.pressed.connect(ui.fai_reset)
	_completo.add_child(_chiudi_la_run)
	_contenuto.add_child(_completo)
	_sole = SchedaDellaRunDelSole.nuova(partita, ui.aggiorna)
	_contenuto.add_child(_sole)
	_scorri.add_child(_contenuto)
	colonna.add_child(_scorri)
	add_child(colonna)


func mostra(si: bool) -> void:
	if si == visible:
		return
	visible = si
	_scorri.scroll_vertical = 0
	aggiorna()


func aggiorna() -> void:
	if not visible:
		return
	_completo.visible = partita.run_del_sole.completata()
	if _completo.visible:
		_avviso.text = _testo_dell_avviso(partita.run_del_sole)
		_chiudi_la_run.visible = partita.puo_fare_reset()
	_sole.aggiorna(1)
	_posiziona()


static func _testo_dell_avviso(sole: RunDelSole) -> String:
	if sole.si_puo_chiudere():
		return "Il Sistema Solare è completo, con tutti i suoi corpi. Chiudi la run del Sole quando vuoi."
	var quanti := sole.corpi_che_mancano()
	return "Il Sistema Solare è completo, ma la zona fredda lavora ancora: %s. Poi potrai chiudere la run del Sole." % (
		"manca un corpo" if quanti == 1 else "mancano %d corpi" % quanti)


## Sta in fondo ad "area", largo quanto lei.
func disponi(area: Rect2) -> void:
	_area = area
	_posiziona()


func _posiziona() -> void:
	if not visible or _area.size.x <= 0.0:
		return
	var margini := get_theme_stylebox("panel")
	var fissa := margini.get_margin(SIDE_TOP) + margini.get_margin(SIDE_BOTTOM) + Stile.MISURA_DEL_TOCCO \
		+ Stile.SPAZIO_NELLA_SCHEDA_DEL_FOGLIO
	var posto := disposizione(_area.size, fissa + _contenuto.get_combined_minimum_size().y, fissa)
	var dentro := posto.size.y - fissa
	if absf(_scorri.custom_minimum_size.y - dentro) > 0.5:
		_scorri.custom_minimum_size.y = dentro
	position = _area.position + posto.position
	size = posto.size


## Dove sta il foglio in uno spazio grande "area": in fondo, alto quanto il contenuto, che chiede "voluta" di altezza, di
## cui "fissa" non scorre; con almeno un po' di scorrimento, e mai oltre la sua parte dello spazio.
static func disposizione(area: Vector2, voluta: float, fissa: float) -> Rect2:
	var tetto := maxf(area.y * ALTEZZA_RELATIVA, fissa + ALTEZZA_MINIMA_DELLO_SCORRIMENTO)
	var altezza := clampf(voluta, fissa + ALTEZZA_MINIMA_DELLO_SCORRIMENTO, tetto)
	return Rect2(0.0, area.y - altezza, area.x, altezza)

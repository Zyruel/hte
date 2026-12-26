class_name FoglioDellaRun
extends PanelContainer
## Il foglio che sale dal basso nella Run a due viste, come quello dei nodi dell'albero (R-COS-1905, R-COS-1986): porta
## l'elenco degli elementi (R-COS-1967), la scheda del disco, o nella run del Sole il suo disco guidato, che resta sempre
## aperto, con l'avviso e il bottone che chiude la run quando il Sistema Solare e completo (R-COS-612).

## Mandato quando il foglio si chiude.
signal chiuso

const ELENCO := "elenco"
const DISCO := "disco"
const SOLE := "sole"
const TITOLI := {ELENCO: "Elementi", DISCO: "Disco", SOLE: "Il disco del Sole"}

var ui: Interfaccia
var partita: Partita
## Che cosa porta: "" se chiuso.
var modo := ""
var _maniglia := Control.new()
var _titolo := Stile.testo("", "Sezione")
var _chiudi: Button
var _scorri := ScrollContainer.new()
var _contenuto := VBoxContainer.new()
var _elenco: ElencoDegliElementi
var _disco: SchedaDelDisco
var _sole: SchedaDellaRunDelSole
var _completo := VBoxContainer.new()
var _bottone_del_sole: Button
var _premuta_in := -1.0
## Lo spazio in cui sta, dall'ultima disposizione.
var _area := Rect2()


func _init(l_interfaccia: Interfaccia) -> void:
	ui = l_interfaccia
	partita = ui.partita
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Il foglio di roccia, come le finestre, con le loro scritte (R-GEN-548).
	var roccia := StileDiPietra.roccia(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, Stile.SEME_DEL_FOGLIO_DELLA_RUN)
	# Il bordo spezzato scende di qualche punto: il titolo comincia sotto, non sulla scena.
	roccia.content_margin_top = Stile.ONDA_DEL_TERRENO + Stile.STACCO_SOTTO_IL_BORDO_DELLA_ROCCIA
	add_theme_stylebox_override("panel", roccia)
	theme = Stile.tema_del_foglio()
	var colonna := VBoxContainer.new()
	colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_SCHEDA_DEL_FOGLIO)
	_maniglia.custom_minimum_size = Vector2(0.0, SchedaNellAlbero.ALTEZZA_DELLA_MANIGLIA)
	_maniglia.draw.connect(_disegna_la_maniglia)
	_maniglia.gui_input.connect(_sulla_maniglia)
	colonna.add_child(_maniglia)
	var testa := Finestre.testa_con_la_x(_titolo, chiudi)
	_chiudi = testa.find_child("Chiudi", true, false)
	colonna.add_child(testa)
	_elenco = ElencoDegliElementi.new(partita)
	colonna.add_child(_elenco)
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_contenuto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_contenuto.add_theme_constant_override("separation", Stile.SPAZIO_NEL_CONTENUTO_DEL_FOGLIO)
	_completo.add_child(Stile.testo(Interfaccia.TESTO_DEL_SOLE_COMPLETO))
	_bottone_del_sole = Stile.bottone_del_reset("Chiudi la run del Sole")
	BottoneAFacce.vesti_del_reset(_bottone_del_sole)
	_bottone_del_sole.pressed.connect(ui.fai_reset)
	_completo.add_child(_bottone_del_sole)
	_contenuto.add_child(_completo)
	_disco = SchedaDelDisco.nuova(partita, ui.aggiorna)
	_contenuto.add_child(_disco)
	_sole = SchedaDellaRunDelSole.nuova(partita, ui.aggiorna)
	_contenuto.add_child(_sole)
	_scorri.add_child(_contenuto)
	colonna.add_child(_scorri)
	add_child(colonna)


func aperto() -> bool:
	return modo != ""


## Il foglio della run del Sole non si chiude (R-COS-1986).
func chiudibile() -> bool:
	return modo != SOLE


func apri(che_cosa: String) -> void:
	modo = che_cosa
	visible = true
	_titolo.text = str(TITOLI[che_cosa]).to_upper()
	_chiudi.visible = chiudibile()
	_maniglia.visible = chiudibile()
	_elenco.visible = che_cosa == ELENCO
	_scorri.visible = che_cosa != ELENCO
	_disco.visible = che_cosa == DISCO
	_sole.visible = che_cosa == SOLE
	_scorri.scroll_vertical = 0
	aggiorna()


func chiudi() -> void:
	if modo == "":
		return
	modo = ""
	visible = false
	chiuso.emit()


## L'elenco degli elementi scorso di tanti punti (per le prove a mano).
func scorri_l_elenco(punti: int) -> void:
	_elenco.scorri(punti)


func aggiorna() -> void:
	_completo.visible = modo == SOLE and partita.run_del_sole.completata()
	match modo:
		ELENCO:
			_elenco.aggiorna(EffettiDegliElementi.nella_run(partita))
		DISCO:
			_disco.aggiorna(1)
		SOLE:
			_sole.aggiorna(1)
	_posiziona()


## Sta in fondo ad "area", largo quanto lei.
func disponi(area: Rect2) -> void:
	_area = area
	_posiziona()


## Alto quanto il contenuto, al massimo il 62% dello spazio, come il foglio dei nodi (R-COS-1905).
func _posiziona() -> void:
	if not visible or _area.size.x <= 0.0:
		return
	var margini := get_theme_stylebox("panel")
	var bordi := margini.get_margin(SIDE_TOP) + margini.get_margin(SIDE_BOTTOM)
	var fissa := bordi + Stile.MISURA_DEL_TOCCO + 8.0
	if _maniglia.visible:
		fissa += SchedaNellAlbero.ALTEZZA_DELLA_MANIGLIA + 8.0
	var sopra_le_righe := _elenco.altezza_sopra_le_righe()
	var voluta := fissa + _contenuto.get_combined_minimum_size().y
	if modo == ELENCO:
		voluta = fissa + sopra_le_righe + _elenco.altezza_delle_righe() + Stile.MARGINE_DELLA_SCENA
	var posto := SchedaNellAlbero.disposizione(_area.size, voluta, fissa)
	var dentro := posto.size.y - fissa
	if modo == ELENCO:
		_elenco.alta_la_lista(maxf(dentro - sopra_le_righe, 0.0))
	elif absf(_scorri.custom_minimum_size.y - dentro) > 0.5:
		_scorri.custom_minimum_size.y = dentro
	position = _area.position + posto.position
	size = posto.size


func _disegna_la_maniglia() -> void:
	var misura := Vector2(SchedaNellAlbero.LARGHEZZA_DELLA_MANIGLIA, Stile.ALTEZZA_DELLA_BARRETTA_DELLA_MANIGLIA)
	Stile.disegna_una_barra(_maniglia, Rect2((_maniglia.size - misura) / 2.0, misura), 1.0, Stile.C_SPENTO)


## La maniglia tirata giu chiude il foglio.
func _sulla_maniglia(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		_premuta_in = evento.position.y if evento.pressed else -1.0
	elif evento is InputEventMouseMotion and _premuta_in >= 0.0:
		if evento.position.y - _premuta_in >= SchedaNellAlbero.TRASCINAMENTO_PER_CHIUDERE:
			_premuta_in = -1.0
			chiudi()

class_name AsseDellaScelta
extends Control
## L'asse delle masse di Scegli la stella (R-COS-2118): una linea, un corpo fermo per ogni fascia con la sua massa sotto,
## l'anello bianco su quello scelto. Si tocca il corpo, e il bersaglio non e mai piu piccolo del dito (R-GEN-351).

signal toccata(id: String)

var _fasce: Array
var _scelta := ""
var _corpi := {}
var _masse := {}
## I bersagli del tocco, per fascia: le prove li premono.
var bersagli := {}
## Quanto i posti dei corpi si stringono verso la cima, se la schermata e piu bassa del disegno.
var _stretta := 1.0


func _init(p: Partita, fasce: Array) -> void:
	_fasce = fasce
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id in fasce:
		var raggio: float = Stile.CORPI_DELLA_SCELTA[id]["raggio"]
		var spenta: bool = id != Classi.NANA_ROSSA and not p.classe_giocabile(id)
		var corpo := SferaAFacce.new(raggio, Stile.C_FIGURA_SPENTA if spenta else SceltaDellaStella.colore_della_fascia(id))
		add_child(corpo)
		_corpi[id] = corpo
		var massa := Label.new()
		massa.text = SceltaDellaStella.massa_sull_asse(p, id)
		massa.add_theme_font_override("font", Stile.carattere_dei_numeri())
		massa.add_theme_font_size_override("font_size", Stile.CARATTERE_DELLA_MASSA_SULL_ASSE)
		massa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(massa)
		_masse[id] = massa
		var b := Button.new()
		for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
			b.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "%s: %s" % [Classi.nome_breve(id), SceltaDellaStella.riga_della_fascia(p, id)]
		b.pressed.connect(func(): toccata.emit(id))
		add_child(b)
		bersagli[id] = b
	_disponi()


func scegli(id: String) -> void:
	_scelta = id
	queue_redraw()


## Il punto piu basso dell'asse, con la massa dell'ultimo corpo, senza strette.
func fondo_pieno() -> float:
	var ultimo: Dictionary = Stile.CORPI_DELLA_SCELTA[_fasce[-1]]
	return ultimo["y"] + ultimo["raggio"] + Stile.DAL_CORPO_ALLA_MASSA + Stile.CARATTERE_DELLA_MASSA_SULL_ASSE * 2.0


## Fa stare l'asse sopra "fondo" stringendo le distanze tra i corpi, non i corpi.
func stringi_entro(fondo: float) -> void:
	var cima := Stile.CIMA_DELL_ASSE_DELLA_SCELTA
	var stretta := clampf((fondo - cima) / maxf(1.0, fondo_pieno() - cima), 0.0, 1.0)
	if not is_equal_approx(stretta, _stretta):
		_stretta = stretta
		_disponi()


func _centro(id: String) -> Vector2:
	var cima := Stile.CIMA_DELL_ASSE_DELLA_SCELTA
	return Vector2(Stile.ASSE_DELLA_SCELTA_X, cima + (Stile.CORPI_DELLA_SCELTA[id]["y"] - cima) * _stretta)


func _disponi() -> void:
	for id in _fasce:
		var raggio: float = Stile.CORPI_DELLA_SCELTA[id]["raggio"]
		var centro := _centro(id)
		_corpi[id].position = centro - _corpi[id].size / 2.0
		var massa: Label = _masse[id]
		massa.size = Vector2(Stile.ASSE_DELLA_SCELTA_X * 2.0, 0.0)
		massa.position = centro + Vector2(-Stile.ASSE_DELLA_SCELTA_X, raggio + Stile.DAL_CORPO_ALLA_MASSA)
		var lato := maxf(Stile.MISURA_DEL_TOCCO, 2.0 * (raggio + Stile.DAL_CORPO_ALL_ANELLO))
		bersagli[id].size = Vector2.ONE * lato
		bersagli[id].position = centro - Vector2.ONE * lato / 2.0
	queue_redraw()


func _draw() -> void:
	var x := Stile.ASSE_DELLA_SCELTA_X
	var cima := Stile.CIMA_DELL_ASSE_DELLA_SCELTA
	var fondo := cima + (Stile.FONDO_DELL_ASSE_DELLA_SCELTA - cima) * _stretta
	draw_line(Vector2(x, cima), Vector2(x, fondo), Stile.C_SAGOMA_SUL_BUIO, Stile.SPESSORE_DELL_ASSE)
	if _scelta in _fasce:
		draw_arc(_centro(_scelta), Stile.CORPI_DELLA_SCELTA[_scelta]["raggio"] + Stile.DAL_CORPO_ALL_ANELLO, 0.0, TAU, 64,
			Color.WHITE, Stile.SPESSORE_DELL_ANELLO_DELLA_SCELTA, true)

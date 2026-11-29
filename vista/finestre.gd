class_name Finestre
extends Control
## Le finestre che si aprono sopra tutto il resto: la conferma del reset, il riepilogo, l'offline,
## le novita. Prima stavano dentro interfaccia.gd; ora stanno in un livello loro, sopra la barra e
## sopra ogni schermata, cosi una finestra non finisce mai sotto la Tavola o l'Albero.
##
## Se una finestra e gia aperta, la prossima aspetta in coda e si apre quando questa si chiude.

var _velo := ColorRect.new()
var _finestra := PanelContainer.new()
var _scorri := ScrollContainer.new()
var _contenuto := VBoxContainer.new()
## La testa della finestra: il titolo, la X e il sottotitolo restano fermi, sotto scorre il resto (R-GEN-339).
var _colonna := VBoxContainer.new()
var _testa := VBoxContainer.new()
var _in_attesa: Array = []
## Vero se la finestra aperta si chiude anche con la X in alto a destra e toccando fuori (R-GEN-338).
var _chiudibile := false


func _ready() -> void:
	theme = Stile.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# IGNORE: questo contenitore non ferma i tocchi; li ferma solo il velo, quando e visibile.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo.color = Color(0, 0, 0, 0.6)
	_velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_velo.visible = false
	# Un tocco sul velo, cioe fuori dalla finestra, chiude le finestre che lo permettono.
	_velo.gui_input.connect(func(evento: InputEvent):
		if _chiudibile and evento is InputEventMouseButton and evento.pressed:
			chiudi())
	add_child(_velo)
	# Gli ancoraggi dicono dove si attacca la finestra: dal 9% al 91% della larghezza, a meta altezza:
	# resta un bordo attorno, da toccare per chiudere.
	# Gli scarti (offset) a zero lasciano decidere l'altezza al contenuto, che cresce in su e in giu.
	_finestra.anchor_left = 0.09
	_finestra.anchor_right = 0.91
	_finestra.anchor_top = 0.5
	_finestra.anchor_bottom = 0.5
	_finestra.grow_vertical = Control.GROW_DIRECTION_BOTH
	_finestra.visible = false
	_contenuto.add_theme_constant_override("separation", 14)
	_contenuto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Una finestra lunga (il riepilogo con molti elementi) scorre invece di uscire dallo schermo.
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scorri.add_child(_contenuto)
	_colonna.add_theme_constant_override("separation", 14)
	_testa.add_theme_constant_override("separation", 6)
	_colonna.add_child(_testa)
	_colonna.add_child(_scorri)
	_finestra.add_child(_colonna)
	add_child(_finestra)


func aperta() -> bool:
	return _finestra.visible


## Apre una finestra con queste righe. "chiudibile": la finestra ha una X in alto a destra, accanto
## al titolo (la prima riga), e si chiude anche toccando fuori (R-GEN-338). "ferme": quante righe
## restano ferme in alto, il titolo e il sottotitolo; le altre scorrono sotto (R-GEN-339).
func apri(righe: Array, chiudibile: bool = false, ferme: int = 1) -> void:
	if _finestra.visible:
		_in_attesa.append([righe, chiudibile, ferme])
		return
	_chiudibile = chiudibile
	Stile.svuota(_testa)
	Stile.svuota(_contenuto)
	for i in righe.size():
		if i == 0 and chiudibile:
			var titolo_e_x := HBoxContainer.new()
			righe[0].size_flags_horizontal = Control.SIZE_EXPAND_FILL
			titolo_e_x.add_child(righe[0])
			var x := Stile.bottone("×")
			x.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
			x.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
			x.pressed.connect(chiudi)
			titolo_e_x.add_child(x)
			_testa.add_child(titolo_e_x)
		elif i < ferme:
			_testa.add_child(righe[i])
		else:
			_contenuto.add_child(righe[i])
	_velo.visible = true
	_finestra.visible = true
	# L'altezza dello scorrimento: quella del contenuto, ma la finestra intera resta entro il 72%
	# dello schermo, testa compresa.
	_scorri.custom_minimum_size.y = 0.0
	await get_tree().process_frame
	# Nel fotogramma d'attesa la scena puo essere ripartita (un codice importato, A-GEN-095): queste finestre
	# non sono piu nello schermo, e non c'e niente da misurare.
	if not is_inside_tree():
		return
	var massima := get_viewport().get_visible_rect().size.y * 0.72 - _testa.get_combined_minimum_size().y
	_scorri.custom_minimum_size.y = minf(_contenuto.get_combined_minimum_size().y, massima)
	for lato in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_finestra.set_offset(lato, 0.0)


func chiudi() -> void:
	_velo.visible = false
	_finestra.visible = false
	if not _in_attesa.is_empty():
		var prossima: Array = _in_attesa.pop_front()
		apri(prossima[0], prossima[1], prossima[2])


## Chiude la finestra aperta e svuota la coda (per le prove a mano).
func chiudi_tutte() -> void:
	_in_attesa.clear()
	chiudi()

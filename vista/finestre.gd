class_name Finestre
extends Control
## Le finestre che si aprono sopra tutto il resto: la conferma del reset, l'offline, le novita, le Impostazioni, il
## codice, la scheda del generatore, la domanda del prologo. Stanno in un livello loro, sopra la barra e sopra ogni
## schermata, cosi una finestra non finisce mai sotto la Tavola o l'Albero. Sono fogli di roccia che salgono dal basso,
## larghi quanto lo schermo (R-GEN-497, R-GEN-544).
## Qui si aprono anche le pagine a tutto schermo (Scegli la stella, il Banco), che coprono barra e schermata.
##
## Se una finestra o una pagina e gia aperta, la prossima aspetta in coda e si apre quando questa si chiude.

var _velo := ColorRect.new()
var _finestra := PanelContainer.new()
var _scorri := ScrollContainer.new()
var _contenuto := VBoxContainer.new()
## La testa della finestra: il titolo, la X e il sottotitolo restano fermi, sotto scorre il resto (R-GEN-339).
var _colonna := VBoxContainer.new()
var _testa := VBoxContainer.new()
## I bottoni fermi in fondo: con un contenuto lungo si toccano senza scorrere.
var _piede := VBoxContainer.new()
## La pagina a tutto schermo aperta, se c'e.
var _pagina: Control
## Cio che aspetta di aprirsi: chiamate pronte, di una finestra o di una pagina.
var _in_attesa: Array[Callable] = []
## Vero se la finestra aperta si chiude anche con la X in alto a destra e toccando fuori (R-GEN-338).
var _chiudibile := false
## Vero se la finestra aperta vuole la risposta di un suo bottone: nemmeno il gesto indietro la chiude.
var _da_rispondere := false
var _roccia: ArrayMesh
var _misura_della_roccia := Vector2.ZERO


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
	_finestra.visible = false
	_contenuto.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FINESTRA)
	_contenuto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Una finestra lunga (le assenze con molti elementi) scorre invece di uscire dallo schermo.
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scorri.add_child(_contenuto)
	_colonna.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FINESTRA)
	_testa.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_TESTA_DELLA_FINESTRA)
	_piede.add_theme_constant_override("separation", Stile.SPAZIO_NELLA_FINESTRA)
	_colonna.add_child(_testa)
	_colonna.add_child(_scorri)
	_colonna.add_child(_piede)
	_finestra.add_child(_colonna)
	add_child(_finestra)
	_prepara_il_foglio()


## Il foglio si attacca in basso, da un bordo all'altro, e cresce in su: gli scarti (offset) a zero di "rimisura"
## lasciano decidere l'altezza al contenuto.
func _prepara_il_foglio() -> void:
	_finestra.anchor_left = 0.0
	_finestra.anchor_right = 1.0
	_finestra.anchor_top = 1.0
	_finestra.anchor_bottom = 1.0
	_finestra.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_finestra.theme = Stile.tema_del_foglio()
	var bordo := StyleBoxEmpty.new()
	bordo.content_margin_left = Stile.MARGINE_DELLA_RUN
	bordo.content_margin_right = Stile.MARGINE_DELLA_RUN
	bordo.content_margin_top = Stile.MARGINE_SOPRA_NEL_FOGLIO
	bordo.content_margin_bottom = Stile.MARGINE_SOTTO_NELLA_FASCIA
	_finestra.add_theme_stylebox_override("panel", bordo)
	_finestra.draw.connect(_disegna_il_foglio)


## La roccia del foglio, con il bordo di sopra spezzato, come le fasce (fascia_di_roccia.gd).
func _disegna_il_foglio() -> void:
	if _finestra.size.x <= 0.0:
		return
	if _roccia == null or _misura_della_roccia != _finestra.size:
		_misura_della_roccia = _finestra.size
		var t := PezziDelFondale.Tavolozza.new()
		t.scala = 1.0
		StradaDellaTavola.fascia(t, _finestra.size.x, 0.0, _finestra.size.y, Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, 31)
		_roccia = t.forma()
	_finestra.draw_mesh(_roccia, null)


func aperta() -> bool:
	return _finestra.visible or _pagina != null


## Vero se quella aperta e una pagina a tutto schermo: cio che sta sotto non si vede.
func a_tutto_schermo() -> bool:
	return _pagina != null


## Apre una pagina a tutto schermo, sopra la barra: "costruisci" la fa quando tocca a lei.
func apri_la_pagina(costruisci: Callable) -> void:
	if aperta():
		_in_attesa.append(apri_la_pagina.bind(costruisci))
		return
	_pagina = costruisci.call()
	add_child(_pagina)


## La partita va avanti sotto la pagina aperta: chi sa farlo (il Banco) rilegge cio che e cambiato.
func aggiorna_la_pagina() -> void:
	if _pagina != null and _pagina.has_method("aggiorna"):
		_pagina.aggiorna()


## Il fondo pieno di una pagina a tutto schermo: cio che sta sotto non si vede e non si tocca.
static func fondo_di_una_pagina(pagina: Control) -> void:
	pagina.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pagina.mouse_filter = Control.MOUSE_FILTER_STOP
	var fondo := ColorRect.new()
	fondo.color = Stile.C_SOPRA_LA_STRADA
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pagina.add_child(fondo)


## La testa di una pagina a tutto schermo, nella sua colonna: il titolo, e la X in alto a destra che chiude.
func testa_di_una_pagina(colonna: Control, scritta: String) -> void:
	var titolo := Stile.testo(scritta, "NomeNellaScheda")
	titolo.modo = TestoConTasselli.Modo.INTERO
	titolo.position = Stile.POSTO_DEL_TITOLO_DELLA_PAGINA
	colonna.add_child(titolo)
	var x := x_che_chiude(chiudi)
	x.position = Stile.POSTO_DELLA_X_DELLA_PAGINA.position
	x.size = Stile.POSTO_DELLA_X_DELLA_PAGINA.size
	colonna.add_child(x)


## Una riga da toccare di un foglio: un bottone senza aspetto alto quanto vuole il dito, con il nome a sinistra.
static func riga_del_foglio(nome: String) -> Button:
	var b := VistaDellAlbum.bottone_trasparente()
	b.custom_minimum_size.y = Stile.MISURA_DEL_TOCCO
	var t := Label.new()
	t.text = nome
	t.theme_type_variation = "SullaRoccia"
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(t)
	return b


## La X di un foglio o di una pagina: il segno solo, senza riquadro, grande quanto vuole il dito. "al_tocco" chiude
## cio che la porta.
static func x_che_chiude(al_tocco: Callable) -> Button:
	var x := Button.new()
	x.name = "Chiudi"
	x.text = "×"
	x.focus_mode = Control.FOCUS_NONE
	for stato in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
		x.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	x.add_theme_font_size_override("font_size", Stile.CARATTERE_DELLA_X)
	x.custom_minimum_size = Vector2(Stile.MISURA_DEL_TOCCO, Stile.MISURA_DEL_TOCCO)
	x.pressed.connect(al_tocco)
	return x


## La testa di un foglio: il titolo e, alla sua destra e alla stessa altezza, la X.
static func testa_con_la_x(titolo: Control, al_tocco: Callable) -> HBoxContainer:
	var testa := HBoxContainer.new()
	titolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# La X e alta quanto vuole il dito: il titolo sta a meta di lei, alla stessa altezza del segno.
	titolo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	testa.add_child(titolo)
	testa.add_child(x_che_chiude(al_tocco))
	return testa


## Apre una finestra con queste righe. "chiudibile": la finestra ha una X in alto a destra, accanto
## al titolo (la prima riga), e si chiude anche toccando fuori (R-GEN-338). "ferme": quante righe
## restano ferme in alto, il titolo e il sottotitolo; le altre scorrono sotto (R-GEN-339).
## "piede": i bottoni fermi in fondo. "da_rispondere": si chiude solo con uno di loro, per una domanda che senza
## risposta lascerebbe il gioco a meta.
func apri(righe: Array, chiudibile: bool = false, ferme: int = 1, piede: Array = [],
		da_rispondere: bool = false) -> void:
	if aperta():
		_in_attesa.append(apri.bind(righe, chiudibile, ferme, piede, da_rispondere))
		return
	_chiudibile = chiudibile
	_da_rispondere = da_rispondere
	Stile.svuota(_testa)
	Stile.svuota(_contenuto)
	Stile.svuota(_piede)
	_finestra.queue_redraw()
	for i in righe.size():
		if i == 0 and chiudibile:
			_testa.add_child(testa_con_la_x(righe[0], chiudi))
		elif i < ferme:
			_testa.add_child(righe[i])
		else:
			_contenuto.add_child(righe[i])
	for bottone in piede:
		_piede.add_child(bottone)
	_piede.visible = not piede.is_empty()
	_velo.visible = true
	_finestra.visible = true
	rimisura()


## L'altezza dello scorrimento: quella del contenuto, ma la finestra intera resta entro la sua parte dello schermo
## (stile.gd), testa e piede compresi. Si richiama quando il contenuto cambia altezza (le Novita); "da_mostrare" e
## cio che dopo la rimisura deve restare in vista nello scorrimento.
func rimisura(da_mostrare: Control = null) -> void:
	_scorri.custom_minimum_size.y = 0.0
	await get_tree().process_frame
	# Nel fotogramma d'attesa la scena puo essere ripartita (un codice importato, A-GEN-095): queste finestre
	# non sono piu nello schermo, e non c'e niente da misurare.
	if not is_inside_tree():
		return
	var massima := get_viewport().get_visible_rect().size.y * Stile.FINESTRA_ALTA_AL_MASSIMO \
		- _testa.get_combined_minimum_size().y
	if _piede.visible:
		massima -= _piede.get_combined_minimum_size().y
	_scorri.custom_minimum_size.y = minf(_contenuto.get_combined_minimum_size().y, massima)
	for lato in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		_finestra.set_offset(lato, 0.0)
	if da_mostrare == null:
		return
	# Il contenuto si dispone con l'altezza nuova nel fotogramma dopo: solo allora si sa dove scorrere.
	await get_tree().process_frame
	# Nell'attesa la finestra puo essere stata chiusa e riempita di altro.
	if is_instance_valid(da_mostrare) and _scorri.is_ancestor_of(da_mostrare):
		_scorri.ensure_control_visible(da_mostrare)


## Il gesto indietro e, sul PC, Esc (R-GEN-354): chiudono cio che e aperto, tranne una domanda da rispondere.
func indietro() -> void:
	if not (_finestra.visible and _da_rispondere):
		chiudi()


func chiudi() -> void:
	if _pagina != null:
		# Si toglie alla fine del fotogramma: a chiuderla e spesso un suo bottone.
		_pagina.hide()
		_pagina.queue_free()
		_pagina = null
	_velo.visible = false
	_finestra.visible = false
	if not _in_attesa.is_empty():
		_in_attesa.pop_front().call()


## Chiude la finestra aperta e svuota la coda (per le prove a mano).
func chiudi_tutte() -> void:
	_in_attesa.clear()
	chiudi()

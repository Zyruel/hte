class_name Finestre
extends Control
## Le finestre che si aprono sopra tutto il resto: la conferma del reset, l'offline, le novita, le Impostazioni, il
## codice, la domanda del prologo, e ogni scheda di dettaglio che sale dal basso: il generatore, l'elenco degli elementi,
## il Disco, un nodo dell'albero, Tutta la run. Stanno in un livello loro, sopra la barra e sopra ogni schermata, cosi una
## finestra non finisce mai sotto la Tavola o l'Albero. Sono fogli larghi quanto lo schermo (R-GEN-497, R-GEN-544).
##
## Come si presenta e come si chiude una scheda si decide solo qui, uguale per tutte: il buio su cio che sta sotto, la
## maniglia, il titolo; la chiudono la testa tirata giu, un tocco fuori e il gesto indietro, e non ha una X. Qui si aprono
## anche le pagine a tutto schermo (Scegli la stella, il Banco), che coprono barra e schermata: loro hanno la X.
##
## Se una finestra o una pagina e gia aperta, la prossima aspetta in coda e si apre quando questa si chiude.

## Quanti fotogrammi servono ai testi per avere la loro larghezza: prima il contenuto si misura male, e la finestra
## resta trasparente.
const FOTOGRAMMI_PER_MISURARSI := 2

var _velo := ToccoFuori.new(Color(0, 0, 0, 0.6))
var _finestra := PanelContainer.new()
var _scorri := ScrollContainer.new()
var _contenuto := VBoxContainer.new()
## La barretta in cima alle finestre che si chiudono tirandole giu.
var _maniglia := Control.new()
## La testa della finestra: il titolo e il sottotitolo restano fermi, sotto scorre il resto (R-GEN-580).
var _colonna := VBoxContainer.new()
var _testa := VBoxContainer.new()
## I bottoni fermi in fondo: con un contenuto lungo si toccano senza scorrere.
var _piede := VBoxContainer.new()
## La pagina a tutto schermo aperta, se c'e.
var _pagina: Control
## Cio che aspetta di aprirsi: chiamate pronte, di una finestra o di una pagina.
var _in_attesa: Array[Callable] = []
## Vero se la finestra aperta si chiude toccando fuori e tirandola giu (R-GEN-579).
var _chiudibile := false
## Vero se la finestra aperta vuole la risposta di un suo bottone: nemmeno il gesto indietro la chiude.
var _da_rispondere := false
## Di chi ha aperto la finestra, se li vuole: chiamata quando si chiude, e con la sua altezza quando si e misurata.
var _alla_chiusura := Callable()
var _alla_misura := Callable()
## L'ultima misura chiesta: una nuova ferma quella che stava aspettando.
var _misura_chiesta := 0
## Quante finestre si sono aperte: chi aspetta un fotogramma sa se quella davanti e ancora la sua.
var _aperte := 0
## Sta sopra cio che si apre subito dopo una chiusura: un doppio tocco su quella di prima non risponde alla nuova.
var _attesa := Attesa.new()
## Dove il dito ha preso la testa, in altezza sullo schermo; INF se non la tiene.
var _presa := INF


## Un riquadro trasparente che prende i tocchi fino a un certo momento, e poi li lascia passare: "_has_point" e la domanda
## che Godot fa a ogni riquadro per sapere se un tocco e suo.
class Attesa extends Control:
	var fino_a := 0

	func dura() -> bool:
		return Time.get_ticks_msec() < fino_a

	# Se non si e aperto niente, cio che sta sotto sente subito.
	func _has_point(_punto: Vector2) -> bool:
		return dura() and (get_parent() as Finestre).aperta()


func _ready() -> void:
	theme = Stile.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# IGNORE: questo contenitore non ferma i tocchi; li ferma solo il velo, quando e visibile.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Un tocco sul velo, cioe fuori dalla finestra, chiude le finestre che lo permettono.
	_velo.toccato.connect(func():
		if _chiudibile:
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
	_maniglia.custom_minimum_size.y = Stile.ALTEZZA_DELLA_MANIGLIA
	_maniglia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_maniglia.draw.connect(_disegna_la_maniglia)
	_colonna.add_child(_maniglia)
	_colonna.add_child(_testa)
	_colonna.add_child(_scorri)
	_colonna.add_child(_piede)
	_finestra.add_child(_colonna)
	add_child(_finestra)
	_attesa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_attesa)
	_finestra.gui_input.connect(_sulla_testa)
	_contenuto.minimum_size_changed.connect(_segui_il_contenuto, CONNECT_DEFERRED)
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
	var bordo := StileDiPietra.foglio(Stile.C_PANNELLO)
	bordo.content_margin_left = Stile.MARGINE_DELLA_RUN
	bordo.content_margin_right = Stile.MARGINE_DELLA_RUN
	bordo.content_margin_top = Stile.MARGINE_SOPRA_NEL_FOGLIO
	bordo.content_margin_bottom = Stile.MARGINE_SOTTO_NELLA_FASCIA
	_finestra.add_theme_stylebox_override("panel", bordo)


func aperta() -> bool:
	return _finestra.visible or _pagina != null


## Vero se cio che e aperto vuole il giocatore, una domanda o una pagina: gli automatismi aspettano. Con una scheda di
## dettaglio davanti vanno avanti (R-COS-2314).
func vuole_il_giocatore() -> bool:
	return _pagina != null or (_finestra.visible and not _chiudibile)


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
	move_child(_attesa, -1)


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


## La X di una pagina a tutto schermo: il segno solo, senza riquadro, grande quanto vuole il dito. "al_tocco" chiude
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


## Apre una finestra con queste righe. "chiudibile": la finestra ha la maniglia, e si chiude tirandola
## giu e toccando fuori (R-GEN-579). "ferme": quante righe
## restano ferme in alto, il titolo e il sottotitolo; le altre scorrono sotto (R-GEN-580).
## "piede": i bottoni fermi in fondo. "da_rispondere": si chiude solo con uno di loro, per una domanda che senza
## risposta lascerebbe il gioco a meta. "alla_chiusura" si chiama quando si chiude, comunque succeda; "alla_misura" con
## l'altezza del foglio, quando la si sa.
func apri(righe: Array, chiudibile: bool = false, ferme: int = 1, piede: Array = [], da_rispondere: bool = false,
		alla_chiusura := Callable(), alla_misura := Callable()) -> void:
	if aperta():
		_in_attesa.append(apri.bind(righe, chiudibile, ferme, piede, da_rispondere, alla_chiusura, alla_misura))
		return
	_aperte += 1
	_chiudibile = chiudibile
	_da_rispondere = da_rispondere
	_alla_chiusura = alla_chiusura
	_alla_misura = alla_misura
	_presa = INF
	_maniglia.visible = chiudibile
	_finestra.get_theme_stylebox("panel").content_margin_top = Stile.SOPRA_LA_MANIGLIA if chiudibile \
		else Stile.MARGINE_SOPRA_NEL_FOGLIO
	_finestra.modulate.a = 0.0
	_scorri.scroll_vertical = 0
	_velo.visible = true
	_finestra.visible = true
	riempi(righe, ferme, piede)


## Cambia cio che dice la finestra aperta, che resta aperta: la scheda di un nodo dopo un acquisto.
func riempi(righe: Array, ferme: int = 1, piede: Array = []) -> void:
	Stile.svuota(_testa)
	Stile.svuota(_contenuto)
	_finestra.queue_redraw()
	for i in righe.size():
		if i < ferme:
			_testa.add_child(righe[i])
		else:
			_contenuto.add_child(righe[i])
	_metti_il_piede(piede)
	_lascia_passare_il_dito(_testa)
	rimisura()


## Cambia solo i bottoni in fondo alla finestra aperta: cio che scorre resta dov'e.
func rifai_il_piede(piede: Array) -> void:
	_metti_il_piede(piede)
	rimisura()


func _metti_il_piede(piede: Array) -> void:
	Stile.svuota(_piede)
	for bottone in piede:
		_piede.add_child(bottone)
	_piede.visible = not piede.is_empty()


## La testa si tira anche dalle sue scritte: solo i bottoni si tengono il dito.
static func _lascia_passare_il_dito(dove: Control) -> void:
	for figlio in dove.get_children():
		if figlio is Control and not figlio is BaseButton:
			if figlio.mouse_filter == Control.MOUSE_FILTER_STOP:
				figlio.mouse_filter = Control.MOUSE_FILTER_PASS
			_lascia_passare_il_dito(figlio)


## L'altezza dello scorrimento: quella del contenuto, ma la finestra intera resta entro la sua parte dello schermo
## (stile.gd), testa e piede compresi. Si richiama quando il contenuto cambia altezza (le Novita); "da_mostrare" e
## cio che dopo la rimisura deve restare in vista nello scorrimento.
func rimisura(da_mostrare: Control = null) -> void:
	if not is_inside_tree():
		return
	_misura_chiesta += 1
	var questa := _misura_chiesta
	for i in FOTOGRAMMI_PER_MISURARSI:
		await get_tree().process_frame
		# Nel fotogramma d'attesa la scena puo essere ripartita (un codice importato, A-GEN-095): queste finestre
		# non sono piu nello schermo, e non c'e niente da misurare.
		if not is_inside_tree() or questa != _misura_chiesta or not _finestra.visible:
			return
		_misura()
	_finestra.modulate.a = 1.0
	if _alla_misura.is_valid():
		_alla_misura.call(_finestra.get_combined_minimum_size().y)
	if da_mostrare == null:
		return
	# Il contenuto si dispone con l'altezza nuova nel fotogramma dopo: solo allora si sa dove scorrere.
	await get_tree().process_frame
	# Nell'attesa la finestra puo essere stata chiusa e riempita di altro.
	if is_instance_valid(da_mostrare) and _scorri.is_ancestor_of(da_mostrare):
		_scorri.ensure_control_visible(da_mostrare)


func _misura() -> void:
	var massima := get_viewport().get_visible_rect().size.y * Stile.FINESTRA_ALTA_AL_MASSIMO \
		- _testa.get_combined_minimum_size().y
	for pezzo in [_maniglia, _piede]:
		if pezzo.visible:
			massima -= pezzo.get_combined_minimum_size().y
	_scorri.custom_minimum_size.y = minf(_contenuto.get_combined_minimum_size().y, massima)
	if _presa == INF:
		_sposta_in_giu(0.0)


## Una scheda aperta segue la partita, e il suo contenuto puo crescere: il foglio cresce con lui.
func _segui_il_contenuto() -> void:
	if is_inside_tree() and _finestra.visible and _finestra.modulate.a == 1.0:
		_misura()


func _sposta_in_giu(quanto: float) -> void:
	for lato in [SIDE_LEFT, SIDE_RIGHT]:
		_finestra.set_offset(lato, 0.0)
	for lato in [SIDE_TOP, SIDE_BOTTOM]:
		_finestra.set_offset(lato, quanto)


func _disegna_la_maniglia() -> void:
	var misura := Stile.BARRETTA_DELLA_MANIGLIA
	Stile.disegna_una_barra(_maniglia, Rect2((_maniglia.size - misura) / 2.0, misura), 1.0, Stile.C_SPENTO)


## La testa tirata giu: il foglio segue il dito, e quando il dito si alza si chiude, o torna su se l'ha mosso di poco.
func _sulla_testa(evento: InputEvent) -> void:
	if not _chiudibile or not evento is InputEventMouse:
		return
	var dito: float = _finestra.position.y + evento.position.y
	if evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		if evento.pressed:
			if evento.position.y <= _colonna.position.y + _testa.position.y + _testa.size.y:
				_presa = dito
		elif _presa != INF:
			var giu := dito - _presa
			_presa = INF
			if giu < Stile.TRASCINAMENTO_CHE_CHIUDE:
				_sposta_in_giu(0.0)
				return
			# Un fotogramma dopo, come ToccoFuori: lo stesso dito non deve arrivare a cio che sta sotto.
			var quale := _aperte
			await get_tree().process_frame
			if _finestra.visible and quale == _aperte:
				chiudi()
	elif evento is InputEventMouseMotion and _presa != INF:
		_sposta_in_giu(maxf(dito - _presa, 0.0))


## Il gesto indietro e, sul PC, Esc (R-GEN-354): chiudono cio che e aperto, tranne una domanda da rispondere. Fatto due
## volte di seguito non chiude anche la finestra dopo.
func indietro() -> void:
	if not (_finestra.visible and _da_rispondere) and not _attesa.dura():
		chiudi()


func chiudi() -> void:
	if _pagina != null:
		# Si toglie alla fine del fotogramma: a chiuderla e spesso un suo bottone.
		_pagina.hide()
		_pagina.queue_free()
		_pagina = null
	_velo.visible = false
	_finestra.visible = false
	_attesa.fino_a = Time.get_ticks_msec() + int(Stile.SECONDI_PRIMA_DEL_BOTTONE_DI_PAGINA * 1000.0)
	var da_dire := _alla_chiusura
	_alla_chiusura = Callable()
	_alla_misura = Callable()
	if da_dire.is_valid():
		da_dire.call()
	if not _in_attesa.is_empty():
		_in_attesa.pop_front().call()


## Il contenuto della finestra aperta scorso di tanti punti (per le prove a mano).
func scorri_a(punti: int) -> void:
	_scorri.scroll_vertical = punti


## Chiude la finestra aperta e svuota la coda (per le prove a mano).
func chiudi_tutte() -> void:
	_in_attesa.clear()
	chiudi()

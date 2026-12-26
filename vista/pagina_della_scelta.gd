class_name PaginaDellaScelta
extends Control
## Scegli la stella a tutto schermo (R-COS-2118 - R-COS-2121): il titolo con la X, l'asse delle masse a sinistra, la
## stella scelta in grande, sotto di lei che cosa vuol dire sceglierla, e in fondo una fascia di roccia con il compagno
## (dal capitolo 3) e il bottone. Se il testo non ci sta scorre solo lui. Cio che dice lo compone scelta_della_stella.gd.

var _ui: Interfaccia
var _scelta: String
## La colonna larga quanto il disegno, al centro e sotto il ritaglio della fotocamera.
var _colonna := Control.new()
var _figure := FigureDelleVoci.new()
var _grande: SferaAFacce
var _accanto := Control.new()
var _scorri := ScrollContainer.new()
var _dettaglio := VBoxContainer.new()
var _fascia := FasciaDiRoccia.new(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, 17,
	Stile.MARGINE_SOPRA_NELLA_FASCIA_DELLA_SCELTA, Stile.MARGINE_SOTTO_NELLA_FASCIA_DELLA_SCELTA)
var asse: AsseDellaScelta
var bottone := Button.new()
var compagno: CompagnoNellaScelta
## Quando la schermata e comparsa, in millisecondi dall'avvio del gioco.
var _aperta_al := 0


func _init(ui: Interfaccia, fascia := "") -> void:
	_ui = ui
	name = "ScegliLaStella"
	Finestre.fondo_di_una_pagina(self)
	add_child(_figure)
	_colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_colonna)
	var fasce := SceltaDellaStella.fasce(ui.partita)
	_scelta = SceltaDellaStella.fascia_di_partenza(ui.partita, fascia)
	asse = AsseDellaScelta.new(ui.partita, fasce)
	asse.toccata.connect(mostra)
	_colonna.add_child(asse)
	_aggiungi_la_stella()
	ui.finestre.testa_di_una_pagina(_colonna, "Scegli la stella")
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_dettaglio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dettaglio.add_theme_constant_override("separation", Stile.SPAZIO_NEL_DETTAGLIO_DELLA_SCELTA)
	_scorri.add_child(_dettaglio)
	_colonna.add_child(_scorri)
	_aggiungi_la_fascia()
	resized.connect(_disponi)
	_fascia.resized.connect(_disponi)
	mostra(_scelta, true)


func _ready() -> void:
	_aperta_al = Time.get_ticks_msec()


## Il bottone in fondo. Appena la schermata compare non fa niente (SECONDI_PRIMA_DEL_BOTTONE_DI_PAGINA).
func _accendi() -> void:
	if Time.get_ticks_msec() - _aperta_al >= Stile.SECONDI_PRIMA_DEL_BOTTONE_DI_PAGINA * 1000.0:
		SceltaDellaStella.scegli(_ui, _scelta)


## La stella scelta in grande, e accanto il posto del compagno.
func _aggiungi_la_stella() -> void:
	var massima: float = 0.0
	for misure in Stile.CORPI_DELLA_SCELTA.values():
		massima = maxf(massima, misure["grande"])
	_grande = SferaAFacce.new(massima, SceltaDellaStella.colore_della_fascia(_scelta), true)
	_grande.position = Stile.CENTRO_DELLA_STELLA_SCELTA - _grande.size / 2.0
	_colonna.add_child(_grande)
	_accanto.position = Stile.POSTO_DEL_COMPAGNO_ACCANTO.position
	_accanto.size = Stile.POSTO_DEL_COMPAGNO_ACCANTO.size
	_accanto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_colonna.add_child(_accanto)


func _aggiungi_la_fascia() -> void:
	_fascia.mouse_filter = Control.MOUSE_FILTER_STOP
	_fascia.dentro.custom_minimum_size.x = Stile.LARGHEZZA_NELLA_FASCIA_DELLA_SCELTA
	_fascia.dentro.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if _ui.partita.capitolo() >= 3:
		compagno = CompagnoNellaScelta.new(_ui.partita, _figure)
		compagno.cambiato.connect(_mostra_il_compagno)
		_fascia.dentro.add_child(compagno)
		_mostra_il_compagno()
	bottone.custom_minimum_size = Vector2(0.0, Stile.ALTEZZA_DEL_BOTTONE_DELLA_SCELTA)
	BottoneAFacce.vesti(bottone, BottoneAFacce.Veste.AVORIO)
	BottoneAFacce.scritta_grande(bottone)
	bottone.pressed.connect(_accendi)
	_fascia.dentro.add_child(bottone)
	# La fascia sta attaccata al fondo dello schermo e cresce in su quanto serve.
	_fascia.anchor_top = 1.0
	_fascia.anchor_bottom = 1.0
	_fascia.anchor_right = 1.0
	_fascia.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_fascia)


## Accende una fascia: l'anello, la stella in grande, il dettaglio e il bottone.
func mostra(id: String, subito := false) -> void:
	_scelta = id
	asse.scegli(id)
	_grande.diventa(Stile.CORPI_DELLA_SCELTA[id]["grande"], SceltaDellaStella.colore_della_fascia(id), subito)
	Stile.svuota(_dettaglio)
	for pezzo in SceltaDellaStella.dettaglio_della_fascia(_ui, id, _figure):
		_dettaglio.add_child(pezzo)
	_scorri.scroll_vertical = 0
	var scritta := SceltaDellaStella.testo_del_bottone(_ui.partita, id)
	bottone.text = scritta["testo"]
	bottone.disabled = not scritta["attivo"]
	# Spento e blu: non compra niente e non c'e niente da fare (R-COS-2120).
	BottoneAFacce.imposta_veste(bottone, BottoneAFacce.Veste.AVORIO if scritta["attivo"] else BottoneAFacce.Veste.BLU)


func _mostra_il_compagno() -> void:
	Stile.svuota(_accanto)
	var resto := _ui.partita.compagno.resto
	if resto == "":
		return
	var figura := CompagnoNellaScelta.immagine(_figure, resto, Stile.POSTO_DEL_COMPAGNO_ACCANTO.size.x)
	figura.size = Stile.POSTO_DEL_COMPAGNO_ACCANTO.size
	_accanto.add_child(figura)


## La colonna al centro, il testo fino alla fascia in basso, e l'asse stretto se la fascia sale troppo.
func _disponi() -> void:
	if size.x <= 0.0:
		return
	var sopra := Stile.margine_alto(get_viewport()) if is_inside_tree() else 0.0
	_colonna.position = Vector2(floorf((size.x - Stile.LARGHEZZA_DELLA_PAGINA) / 2.0), sopra)
	var cima_della_fascia := size.y - _fascia.size.y - sopra
	asse.stringi_entro(cima_della_fascia)
	_scorri.position = Stile.POSTO_DEL_TESTO_DELLA_SCELTA
	_scorri.size = Vector2(Stile.LARGHEZZA_DEL_TESTO_DELLA_SCELTA,
		cima_della_fascia - Stile.DAL_TESTO_ALLA_FASCIA_DELLA_SCELTA - Stile.POSTO_DEL_TESTO_DELLA_SCELTA.y)

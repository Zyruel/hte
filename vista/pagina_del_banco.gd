class_name PaginaDelBanco
extends Control
## Il Banco a tutto schermo (R-COS-2124 - R-COS-2126, R-COS-2129): il titolo con la X, al centro i due corpi della
## ricetta scelta sulla loro orbita, sotto che cosa da, il bottone e in fondo, su una fascia di roccia, la fila delle
## ricette. Tenendo premuto il bottone i corpi si avvicinano a spirale; quando si toccano la ricetta si fa, una volta
## sola, e al loro posto parte la sua scena. Lasciando prima non succede niente. Cio che dice lo compone
## finestra_del_banco.gd.

## FERMA: si sceglie. TENUTA: il dito sul bottone, i corpi si avvicinano. SI_ALLONTANA: il dito alzato prima del tocco.
## SCENA: la ricetta e fatta, si vede la sua scena. FATTA: si legge cio che ha dato.
enum Stato { FERMA, TENUTA, SI_ALLONTANA, SCENA, FATTA }

var stato := Stato.FERMA
var ricetta := ""
## Quanta spirale e fatta, da 0 a 1.
var avanzamento := 0.0
## I due corpi, la scena dell'esplosione quando c'e, il bottone di adesso (o niente) e le ricette della fila: per le prove.
var corpi: Array[TextureRect] = []
var scena: EsplosioneDelBanco
var bottone: Button
var caselle := {}

var _partita: Partita
var _finestre: Finestre
var _dopo: Callable
var _esito := {}
## Cio che la schermata diceva l'ultima volta che ha guardato la partita.
var _letto: Array = []
## La colonna larga quanto il disegno, al centro e sotto il ritaglio della fotocamera.
var _colonna := Control.new()
var _figure := FigureDelleVoci.new()
var _sotto := Stile.testo("", "SottoLaFine")
var _orbita := Control.new()
## I due corpi stanno per tante copie: quante, al centro dell'orbita.
var _conto := Stile.testo("", "ForteDellaFine")
var _scorri := ScrollContainer.new()
var _testo := VBoxContainer.new()
var _azione := VBoxContainer.new()
var _fascia := FasciaDiRoccia.new(Stile.C_FOGLIO_DELLE_IMPOSTAZIONI, Stile.SEME_DELLA_FASCIA_DEL_BANCO,
	Stile.MARGINE_SOPRA_NELLA_FASCIA_DELLA_SCELTA, Stile.MARGINE_SOTTO_NELLA_FASCIA_DELLA_SCELTA)
var _fila := HBoxContainer.new()
## Quando la schermata e comparsa, in millisecondi dall'avvio del gioco.
var _aperta_al := 0


func _init(partita: Partita, finestre: Finestre, dopo: Callable) -> void:
	_partita = partita
	_finestre = finestre
	_dopo = dopo
	name = "Banco"
	Finestre.fondo_di_una_pagina(self)
	add_child(_figure)
	_colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_colonna)
	finestre.testa_di_una_pagina(_colonna, "Banco delle ricette")
	_sotto.position = Stile.POSTO_DEL_SOTTOTITOLO_DEL_BANCO
	_sotto.size.x = Stile.LARGHEZZA_NEL_BANCO
	_colonna.add_child(_sotto)
	_orbita.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_orbita.draw.connect(_disegna_l_orbita)
	_colonna.add_child(_orbita)
	_conto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_conto.size.x = Stile.ORBITA_DEL_BANCO.x
	_colonna.add_child(_conto)
	_scorri.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scorri.position = Vector2((Stile.LARGHEZZA_DELLA_PAGINA - Stile.LARGHEZZA_NEL_BANCO) / 2.0,
		Stile.CIMA_DEL_TESTO_DEL_BANCO)
	_testo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_testo.add_theme_constant_override("separation", Stile.SPAZIO_NEL_TESTO_DEL_BANCO)
	_scorri.add_child(_testo)
	_colonna.add_child(_scorri)
	_azione.size.x = Stile.LARGHEZZA_NEL_BANCO
	_azione.add_theme_constant_override("separation", Stile.SPAZIO_NEL_TESTO_DEL_BANCO)
	_azione.minimum_size_changed.connect(_disponi)
	_colonna.add_child(_azione)
	_aggiungi_la_fascia()
	resized.connect(_disponi)
	_fascia.resized.connect(_disponi)
	_costruisci_la_fila()
	scegli(FinestraDelBanco.ricetta_di_partenza(partita))
	_letto = _da_leggere()


## La partita puo cambiare sotto la schermata (un'assenza con le ricette fatte da sole, per esempio): si rilegge solo se
## cio che si scrive e diverso, e mai durante il gesto o dopo la ricetta.
func aggiorna() -> void:
	if stato != Stato.FERMA:
		return
	var adesso := _da_leggere()
	if adesso != _letto:
		_letto = adesso
		_costruisci_la_fila()
		scegli(ricetta)


func _da_leggere() -> Array:
	var letto := [FinestraDelBanco.sotto_il_titolo(_partita)]
	for r in Banco.ricette_visibili(_partita):
		letto.append_array([FinestraDelBanco.consuma(_partita, r), FinestraDelBanco.sotto_la_casella(_partita, r),
			_partita.banco.motivo(_partita, r), "" if r == Banco.IA else FinestraDelBanco.da(_partita, r)])
	return letto


func _ready() -> void:
	_aperta_al = Time.get_ticks_msec()
	# Godot accende da se il _process di chi lo ha: a schermata ferma non gira niente.
	set_process(false)


## L'app messa da parte con il dito sul bottone: il dito alzato puo non arrivare mai.
func _notification(cosa: int) -> void:
	if cosa in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		_lascia()


## Sceglie una ricetta della fila. Il gesto a meta si lascia: non si consuma niente.
func scegli(id: String) -> void:
	ricetta = id
	stato = Stato.FERMA
	avanzamento = 0.0
	set_process(false)
	if scena != null:
		scena.queue_free()
		scena = null
	_scrivi_il_sotto()
	_metti_i_nuovi_corpi()
	_riempi_il_testo(FinestraDelBanco.dettaglio(_partita, id))
	_costruisci_l_azione()
	for r in caselle:
		caselle[r].segna(r == id)


## Il tocco su una ricetta della fila. Durante la scena non si ascolta: cio che la ricetta ha dato andrebbe perso.
func _scegli_dalla_fila(id: String) -> void:
	if stato != Stato.SCENA:
		scegli(id)


func _scrivi_il_sotto() -> void:
	_sotto.text = FinestraDelBanco.sotto_il_titolo(_partita)


# ---------- i due corpi ----------

func _metti_i_nuovi_corpi() -> void:
	for c in corpi:
		c.queue_free()
	corpi.clear()
	var spenti := not _partita.puo_fare_la_ricetta(ricetta)
	for voce in FinestraDelBanco.corpi(_partita, ricetta):
		var figura := _figure.figura("banco " + voce, FormeDelleVoci.della_voce(voce),
			Vector2.ONE * Stile.CORPO_DEL_BANCO)
		figura.size = figura.custom_minimum_size
		if spenti:
			figura.material = FigureDelleVoci.materiale_spento(Stile.C_FIGURA_SPENTA)
		_colonna.add_child(figura)
		corpi.append(figura)
	var quante := Banco.copie_della_ricetta(_partita, ricetta)
	_conto.text = "×%d" % quante if quante > 2 else ""
	_orbita.visible = true
	_metti_i_corpi()


## I semiassi dell'orbita adesso: premendo si stringe, sempre piu in fretta, fino al tocco.
func _raggi() -> Vector2:
	var largo := lerpf(Stile.ORBITA_DEL_BANCO.x, Stile.DISTANZA_AL_TOCCO, avanzamento * avanzamento)
	return Vector2(largo, largo * Stile.ORBITA_DEL_BANCO.y / Stile.ORBITA_DEL_BANCO.x)


func _metti_i_corpi() -> void:
	var angolo := Stile.ANGOLO_DEI_CORPI + Stile.GIRO_DELLA_SPIRALE * avanzamento * avanzamento
	var verso := Vector2(cos(angolo), sin(angolo)) * _raggi()
	for i in corpi.size():
		corpi[i].position = Stile.CENTRO_DELL_ORBITA + (verso if i == 0 else -verso) - corpi[i].size / 2.0
	_conto.visible = avanzamento == 0.0
	_conto.position = Stile.CENTRO_DELL_ORBITA - Vector2(_conto.size.x, _conto.get_combined_minimum_size().y) / 2.0
	_orbita.queue_redraw()


func _disegna_l_orbita() -> void:
	var raggi := _raggi()
	var punti := PackedVector2Array()
	for i in 65:
		var a := TAU * i / 64.0
		punti.append(Stile.CENTRO_DELL_ORBITA + Vector2(cos(a), sin(a)) * raggi)
	_orbita.draw_polyline(punti, Stile.C_ORBITA, Stile.SPESSORE_DELL_ORBITA, true)


# ---------- il gesto ----------

## Appena compare, la schermata non ascolta il bottone: sta sotto il dito di chi ha toccato due volte "Banco".
func _appena_aperta() -> bool:
	return Time.get_ticks_msec() - _aperta_al < Stile.SECONDI_PRIMA_DEL_BOTTONE_DI_PAGINA * 1000.0


## Il dito scende sul bottone. La ricetta puo non potersi piu fare (fatta intanto, per esempio offline): allora si
## rilegge.
func _premi() -> void:
	if stato in [Stato.SCENA, Stato.FATTA] or _appena_aperta():
		return
	if not _partita.puo_fare_la_ricetta(ricetta):
		_costruisci_la_fila()
		scegli(ricetta)
		return
	stato = Stato.TENUTA
	set_process(true)


func _lascia() -> void:
	if stato == Stato.TENUTA:
		stato = Stato.SI_ALLONTANA


## Il dito che scivola fuori dal bottone senza alzarsi lo lascia (R-COS-2125): Godot dice button_up solo quando si alza.
func _segui_il_dito(evento: InputEvent) -> void:
	if (evento is InputEventMouseMotion or evento is InputEventScreenDrag) \
			and not Rect2(Vector2.ZERO, bottone.size).has_point(evento.position):
		_lascia()


## Con le animazioni ridotte basta un tocco.
func _tocca() -> void:
	if stato == Stato.FERMA and not _appena_aperta():
		_si_toccano()


func _process(delta: float) -> void:
	# Chiusa la schermata, il gesto non va avanti.
	if not is_visible_in_tree():
		return
	var passo := delta / Interfaccia.SECONDI_SUL_CUORE
	if stato == Stato.TENUTA:
		avanzamento = minf(1.0, avanzamento + passo)
		_metti_i_corpi()
		if avanzamento >= 1.0:
			_si_toccano()
	elif stato == Stato.SI_ALLONTANA:
		avanzamento = maxf(0.0, avanzamento - passo * Stile.VOLTE_IL_RITORNO)
		_metti_i_corpi()
		if avanzamento == 0.0:
			stato = Stato.FERMA
			set_process(false)
	else:
		set_process(false)


## I corpi si toccano: la ricetta si fa adesso, e al loro posto parte la sua scena.
func _si_toccano() -> void:
	_esito = _partita.fai_la_ricetta(ricetta)
	if _esito.is_empty():
		_costruisci_la_fila()
		scegli(ricetta)
		return
	stato = Stato.SCENA
	set_process(false)
	for c in corpi:
		c.visible = false
	_orbita.visible = false
	_conto.visible = false
	scena = EsplosioneDelBanco.new(ricetta)
	scena.size = Vector2(Stile.LARGHEZZA_DELLA_PAGINA, Stile.ALTEZZA_DELL_ESPLOSIONE)
	scena.position = Stile.CENTRO_DELL_ORBITA - scena.size / 2.0
	scena.conclusa.connect(_dopo_la_scena)
	_colonna.add_child(scena)
	# Il testo, che scorre, sta sopra la scena.
	_colonna.move_child(scena, _orbita.get_index())
	_scrivi_il_sotto()
	_riempi_il_testo([FinestraDelBanco.nome(ricetta)])
	_costruisci_l_azione()
	_costruisci_la_fila()
	_dopo.call()


func _dopo_la_scena() -> void:
	stato = Stato.FATTA
	_riempi_il_testo(FinestraDelBanco.risultato(_esito))
	_costruisci_l_azione()


# ---------- il testo, il bottone e la fila ----------

func _riempi_il_testo(pezzi: Array) -> void:
	Stile.svuota(_testo)
	for pezzo in pezzi:
		_testo.add_child(pezzo)
	_scorri.scroll_vertical = 0


## Sopra la fascia: il bottone che fa la ricetta; se non si puo, il perche, la barra di cio che si ha e che cosa consuma;
## durante la scena niente; dopo, "Continua".
func _costruisci_l_azione() -> void:
	Stile.svuota(_azione)
	bottone = null
	if stato == Stato.FATTA:
		_aggiungi_continua()
	elif stato != Stato.SCENA:
		if _partita.puo_fare_la_ricetta(ricetta):
			_aggiungi_il_bottone_della_ricetta()
		else:
			_aggiungi_cio_che_manca()
	_disponi()


func _aggiungi_continua() -> void:
	bottone = Button.new()
	bottone.text = "Continua"
	bottone.custom_minimum_size = Vector2(0.0, Stile.ALTEZZA_DEL_BOTTONE_DEL_BANCO)
	BottoneAFacce.vesti(bottone, BottoneAFacce.Veste.AVORIO)
	BottoneAFacce.scritta_grande(bottone)
	bottone.pressed.connect(func(): _finestre.chiudi())
	_azione.add_child(bottone)


## Il bottone arancio, perche spende copie: il gesto e quante ne consuma e quante se ne hanno (R-COS-2125).
func _aggiungi_il_bottone_della_ricetta() -> void:
	var ridotte := RisparmioEnergetico.accesa(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
	bottone = Stile.bottone_a_due_righe()
	bottone.custom_minimum_size = Vector2(0.0, Stile.ALTEZZA_DEL_BOTTONE_DEL_BANCO)
	bottone.size_flags_horizontal = Control.SIZE_FILL
	bottone.clip_contents = false
	BottoneAFacce.vesti(bottone, BottoneAFacce.Veste.ARANCIO)
	(bottone.get_meta("sopra") as Control).theme_type_variation = "ForteDellaFine"
	for meta in ["sopra", "sotto"]:
		(bottone.get_meta(meta) as TestoConTasselli).modo = TestoConTasselli.Modo.A_CAPO
	Stile.scrivi_nel_bottone(bottone, "Tocca per fare la ricetta" if ridotte else "Tieni premuto",
		FinestraDelBanco.consuma(_partita, ricetta))
	_azione.add_child(bottone)
	var righe := (bottone.get_meta("sopra") as Control).get_parent_control()
	righe.offset_left = Stile.MARGINE_AI_LATI_DEL_BOTTONE_A_FACCE * 2.0
	righe.offset_right = -Stile.MARGINE_AI_LATI_DEL_BOTTONE_A_FACCE * 2.0
	righe.offset_top = Stile.MARGINE_NEL_BOTTONE_DEL_BANCO
	righe.offset_bottom = -Stile.MARGINE_NEL_BOTTONE_DEL_BANCO - BottoneAFacce.OMBRA
	# Un testo lungo (la supernova di tipo Ia) alza il bottone: niente resta tagliato.
	var questo := bottone
	righe.minimum_size_changed.connect(func():
		questo.custom_minimum_size.y = maxf(Stile.ALTEZZA_DEL_BOTTONE_DEL_BANCO,
			righe.get_combined_minimum_size().y + Stile.MARGINE_NEL_BOTTONE_DEL_BANCO * 2.0 + BottoneAFacce.OMBRA))
	if ridotte:
		bottone.pressed.connect(_tocca)
	else:
		bottone.button_down.connect(_premi)
		bottone.button_up.connect(_lascia)
		bottone.gui_input.connect(_segui_il_dito)


## Una ricetta che non si puo fare (R-COS-2127): il perche, al posto del bottone la barra di cio che si ha, e che cosa
## consuma.
func _aggiungi_cio_che_manca() -> void:
	_azione.add_child(Stile.testo_centrato(_partita.banco.motivo(_partita, ricetta), "ForteDellaFine"))
	_azione.add_child(Stile.barra_a_punte(FinestraDelBanco.quota_di_cio_che_si_ha(_partita, ricetta),
		Stile.BARRA_DEL_BANCO, Stile.C_GUADAGNO, Stile.C_PANNELLO))
	_azione.add_child(Stile.testo_centrato(FinestraDelBanco.consuma(_partita, ricetta), "SottoLaFine"))


func _aggiungi_la_fascia() -> void:
	_fascia.mouse_filter = Control.MOUSE_FILTER_STOP
	_fascia.dentro.custom_minimum_size.x = Stile.LARGHEZZA_NELLA_FASCIA_DELLA_SCELTA
	_fascia.dentro.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_fila.alignment = BoxContainer.ALIGNMENT_CENTER
	_fila.add_theme_constant_override("separation", 0)
	_fascia.dentro.add_child(_fila)
	# La fascia sta attaccata al fondo dello schermo e cresce in su quanto serve.
	_fascia.anchor_top = 1.0
	_fascia.anchor_bottom = 1.0
	_fascia.anchor_right = 1.0
	_fascia.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_fascia)


## La fila delle ricette: a colori quella pronta, sagoma le altre, ognuna con la sua riga (R-COS-2124).
func _costruisci_la_fila() -> void:
	Stile.svuota(_fila)
	caselle.clear()
	var visibili := Banco.ricette_visibili(_partita)
	var larga := minf(Stile.CASELLA_DEL_BANCO.x, Stile.LARGHEZZA_NEL_BANCO / visibili.size())
	for r in visibili:
		var pronta := _partita.puo_fare_la_ricetta(r)
		var figura := _figure.figura("banco " + r, FormeDelleVoci.della_voce(r), Vector2.ONE * Stile.FIGURA_DEL_BANCO)
		if not pronta:
			figura.material = FigureDelleVoci.materiale_della_sagoma(Stile.C_FIGURA_SPENTA)
		var casella := CasellaConAnello.new(Vector2(larga, Stile.CASELLA_DEL_BANCO.y), Stile.ANELLO_DEL_BANCO, figura,
			FinestraDelBanco.sotto_la_casella(_partita, r), Stile.C_PRONTA_NEL_BANCO if pronta else Stile.C_SOTTO_LA_FINE)
		casella.pressed.connect(_scegli_dalla_fila.bind(r))
		casella.segna(r == ricetta)
		_fila.add_child(casella)
		caselle[r] = casella


## La colonna al centro, il bottone sopra la fascia in basso, e in mezzo il testo.
func _disponi() -> void:
	if size.x <= 0.0:
		return
	var sopra := Stile.margine_alto(get_viewport()) if is_inside_tree() else 0.0
	_colonna.position = Vector2(floorf((size.x - Stile.LARGHEZZA_DELLA_PAGINA) / 2.0), sopra)
	var alta := _azione.get_combined_minimum_size().y
	var cima_dell_azione := size.y - _fascia.size.y - sopra - Stile.STACCO_NEL_BANCO - alta
	_azione.position = Vector2(_scorri.position.x, cima_dell_azione)
	_azione.size = Vector2(Stile.LARGHEZZA_NEL_BANCO, alta)
	_scorri.size = Vector2(Stile.LARGHEZZA_NEL_BANCO, cima_dell_azione - Stile.STACCO_NEL_BANCO - _scorri.position.y)

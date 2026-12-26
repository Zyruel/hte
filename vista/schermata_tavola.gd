class_name SchermataTavola
extends Schermata
## La Tavola fino alla Vita: una strada di pietre in ordine di protoni, che scorre sotto l'elemento scelto, fermo in alto
## (R-COS-2062, R-COS-2063, R-COS-2065). La strada la disegna strada_della_tavola.gd. Toccare una pietra cambia solo la
## parte in alto; "Apri la scheda" o un secondo tocco apre la scheda, in una vista a parte con il suo scorrimento, cosi
## tornando la strada e dove era. La scheda e la stessa degli album (scheda_di_una_voce.gd, R-GEN-491, R-COS-2064). I
## conti li fa logica/tavola.gd: qui si disegna.

## Mandato dal fondo della scheda: principale.gd apre la voce nell'album Isotopi.
signal apri_voce(album: String, voce: String)

## L'elemento scelto sulla strada, e quello della scheda aperta ("" vuol dire che si vede la strada).
var scelto := ""
var in_scheda := ""
var _strada := StradaDellaTavola.new()
## La parte in alto e i suoi pezzi.
var _in_alto := MarginContainer.new()
var _numero := TestoConTasselli.nuovo("", "NumeroScelto", TestoConTasselli.Modo.INTERO)
var _nome := TestoConTasselli.nuovo("", "TitoloDelloStrato")
var _riga := TestoConTasselli.nuovo("", "SottoIlNome")
var _sotto_il_nome := VBoxContainer.new()
var _barra := Control.new()
var _apri := Button.new()
## Il nucleo a destra: l'immagine dell'elemento, o una pietra al suo posto; e di quale elemento e di che stato e.
var _nucleo := Control.new()
var _di_chi_e_il_nucleo := ""
## La pietra al posto del nucleo (se non c'e l'immagine), e la quota della barra in alto (meno di 0: senza barra).
var _pietra_in_alto: ArrayMesh
var _quota_in_alto := -1.0
## L'elemento a cui portare la strada appena e impaginata ("" nessuno).
var _porta_a := ""
## La scheda dell'elemento aperto, con il suo scorrimento.
var _scorri_scheda: SchedaDellaVoce


func costruisci() -> void:
	# La Tavola non ha il titolo delle altre schermate: in alto sta l'elemento scelto, e la strada va da un bordo all'altro.
	titolo.get_parent().visible = false
	add_theme_stylebox_override("panel", Stile.cielo(Stile.C_SOPRA_LA_STRADA))
	var colonna: VBoxContainer = _scorri.get_parent()
	colonna.add_theme_constant_override("separation", 0)
	_costruisci_in_alto()
	colonna.add_child(_in_alto)
	colonna.move_child(_in_alto, _scorri.get_index())
	corpo.add_theme_constant_override("separation", 0)
	corpo.add_child(_strada)
	_strada.toccata.connect(_tocca_la_pietra)
	_scorri_scheda = SchedaDellaVoce.new(partita)
	_scorri_scheda.visible = false
	_scorri_scheda.indietro_premuto.connect(chiudi_la_scheda)
	_scorri_scheda.apri_voce.connect(func(album: String, voce: String): apri_voce.emit(album, voce))
	colonna.add_child(_scorri_scheda)


## In alto, ferma: a sinistra il numero, il soprannome, il livello o le copie, la barra e "Apri la scheda"; a destra il
## nucleo (R-COS-2065). L'altezza non cambia da un elemento all'altro, perche la strada sotto non salti.
func _costruisci_in_alto() -> void:
	_in_alto.custom_minimum_size.y = Stile.ALTEZZA_IN_ALTO_NELLA_TAVOLA
	_in_alto.add_theme_constant_override("margin_left", int(Stile.MARGINE_DELLA_RUN))
	_in_alto.add_theme_constant_override("margin_right", int(Stile.MARGINE_DELLA_RUN))
	_in_alto.add_theme_constant_override("margin_top", Stile.MARGINE_SOPRA_L_ELEMENTO_SCELTO)
	_in_alto.add_theme_constant_override("margin_bottom", Stile.MARGINE_SOTTO_L_ELEMENTO_SCELTO)
	var riga := HBoxContainer.new()
	var testi := VBoxContainer.new()
	testi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testi.add_theme_constant_override("separation", Stile.SPAZIO_IN_ALTO_NELLA_TAVOLA)
	_numero.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	testi.add_child(_numero)
	testi.add_child(_nome)
	_sotto_il_nome.add_theme_constant_override("separation", Stile.SPAZIO_IN_ALTO_NELLA_TAVOLA)
	_sotto_il_nome.add_child(_riga)
	_barra.custom_minimum_size = Vector2(0, Stile.BARRA_IN_ALTO.y)
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra.draw.connect(_disegna_la_barra_in_alto)
	_sotto_il_nome.add_child(_barra)
	testi.add_child(_sotto_il_nome)
	_apri.text = "Apri la scheda"
	_apri.focus_mode = Control.FOCUS_NONE
	_apri.custom_minimum_size = Vector2(0, Stile.MISURA_DEL_TOCCO)
	_apri.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_apri.add_theme_font_override("font", Stile.carattere_dei_titoli())
	_apri.add_theme_font_size_override("font_size", Stile.CARATTERE_DELLA_RUN)
	for stato in ["normal", "hover", "pressed", "hover_pressed", "focus", "disabled"]:
		_apri.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
	for colore in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_apri.add_theme_color_override(colore, Stile.C_PRONTO)
	_apri.pressed.connect(func(): apri_la_scheda(scelto))
	testi.add_child(_apri)
	riga.add_child(testi)
	_nucleo.custom_minimum_size = Vector2.ONE * Stile.LATO_DEL_NUCLEO_IN_ALTO
	_nucleo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_nucleo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nucleo.draw.connect(func():
		if _pietra_in_alto != null:
			_nucleo.draw_mesh(_pietra_in_alto, null))
	riga.add_child(_nucleo)
	_in_alto.add_child(riga)


func _disegna_la_barra_in_alto() -> void:
	if _quota_in_alto < 0.0:
		return
	var misura := Vector2(minf(_barra.size.x, Stile.BARRA_IN_ALTO.x), Stile.BARRA_IN_ALTO.y)
	_barra.draw_colored_polygon(PackedVector2Array(StradaDellaTavola.esagono(Vector2.ZERO, misura)), Stile.C_PANNELLO)
	var pieno := misura.y + (misura.x - misura.y) * clampf(_quota_in_alto, 0.0, 1.0)
	_barra.draw_colored_polygon(PackedVector2Array(StradaDellaTavola.esagono(Vector2.ZERO, Vector2(pieno, misura.y))),
		Stile.C_FILO_DELLA_STRADA)


## Il tocco di una pietra cambia solo la parte in alto; un secondo tocco sulla pietra scelta apre la scheda (R-COS-2065).
func _tocca_la_pietra(elemento: String) -> void:
	if elemento == scelto and Tavola.in_alto(partita, elemento)["ha_la_scheda"]:
		apri_la_scheda(elemento)
		return
	scelto = elemento
	aggiorna()


## Apre la scheda di un elemento, in una vista a parte. Un elemento di un capitolo non ancora aperto non la ha
## (R-GEN-158): la Tavola lo sceglie e basta.
func apri_la_scheda(elemento: String) -> void:
	# Arrivando da un'altra schermata la strada va poi portata sull'elemento.
	if elemento != scelto:
		scelto = elemento
		_porta_a = elemento
	if not Tavola.in_alto(partita, elemento)["ha_la_scheda"]:
		# Una scheda di prima ancora aperta si chiude: si mostra l'elemento chiesto, sulla strada.
		in_scheda = ""
		aggiorna()
		return
	in_scheda = elemento
	_scorri_scheda.dimentica()
	aggiorna()
	_scorri_scheda.scroll_vertical = 0


## Dalla scheda alla strada: la freccia della scheda e il gesto indietro la lasciano nel punto dove si era. La chiama
## anche la barra, che poi riapre la Tavola sull'ultimo elemento cambiato (torna_in_cima).
func chiudi_la_scheda() -> void:
	in_scheda = ""
	_scorri_scheda.dimentica()
	aggiorna()


## Il gesto indietro (R-GEN-354): dalla scheda alla strada. Falso se si vede gia la strada.
func indietro() -> bool:
	if in_scheda == "":
		return false
	chiudi_la_scheda()
	return true


## principale.gd la chiama quando la schermata si apre: e scelto l'ultimo elemento cambiato, e la strada e li
## (R-COS-2065).
func torna_in_cima() -> void:
	if in_scheda != "":
		_scorri_scheda.scroll_vertical = 0
		return
	Tavola.segna_i_cambiamenti(partita)
	porta_su(partita.tavola_ultimo)


## Sceglie un elemento e porta la strada li.
func porta_su(elemento: String) -> void:
	scelto = elemento
	_porta_a = elemento
	aggiorna()


## Per le prove a mano (--scorri-schermata): scorre cio che si vede.
func scorri_a(pixel: int) -> void:
	_porta_a = ""
	if in_scheda != "":
		_scorri_scheda.scroll_vertical = pixel
	else:
		_scorri.scroll_vertical = pixel


func aggiorna() -> void:
	var nella_scheda := in_scheda != ""
	_in_alto.visible = not nella_scheda
	_scorri.visible = not nella_scheda
	_scorri_scheda.visible = nella_scheda
	if nella_scheda:
		_scorri_scheda.mostra_elemento(in_scheda)
		return
	# Anche a Tavola aperta: una casella puo uscire dalla coda dell'album senza che nessuno lo segni (R-COS-559).
	Tavola.segna_i_cambiamenti(partita)
	if scelto == "":
		scelto = partita.tavola_ultimo
	_strada.mostra(Tavola.caselle(partita), Tavola.senza_mancanze(partita))
	_strada.scegli(scelto)
	_mostra_in_alto()


func _mostra_in_alto() -> void:
	var d := Tavola.in_alto(partita, scelto)
	var arrivato: bool = d["stato"] == Tavola.Stato.APERTA
	_numero.text = Nomi.in_tassello(str(d["protoni"]))
	_nome.text = d["titolo"]
	_nome.modulate = Color.WHITE if arrivato else Stile.C_SPENTO
	_riga.text = d["riga"]
	if _quota_in_alto != float(d["quota"]):
		_quota_in_alto = d["quota"]
		_barra.queue_redraw()
	# Senza barra il suo posto lo prende la riga, che per un elemento che manca e lunga e a 130 per cento sta su tre
	# righe. Il posto di una riga e della barra resta occupato comunque, perche "Apri la scheda" non salti tra le pietre
	# con la scritta corta; dopo un soprannome o una scritta che va a capo scende con il testo.
	_barra.visible = _quota_in_alto >= 0.0
	_sotto_il_nome.custom_minimum_size.y = _riga.get_theme_font("font").get_height(
		_riga.get_theme_font_size("font_size")) + Stile.SPAZIO_IN_ALTO_NELLA_TAVOLA + Stile.BARRA_IN_ALTO.y
	# "Apri la scheda" tiene il suo posto anche quando non c'e, perche l'altezza non cambi.
	_apri.disabled = not d["ha_la_scheda"]
	_apri.modulate.a = 1.0 if d["ha_la_scheda"] else 0.0
	_mostra_il_nucleo(int(d["protoni"]), arrivato)


## Il nucleo dell'elemento scelto (R-COS-1301); al suo posto una pietra scura se l'elemento manca, o d'avorio se e
## arrivato e non ha l'immagine. Si fa solo a schermata visibile: la sua finestra 3D si disegna una volta sola.
func _mostra_il_nucleo(protoni: int, arrivato: bool) -> void:
	var chi := "%s %s" % [scelto, arrivato]
	if chi == _di_chi_e_il_nucleo or not is_visible_in_tree():
		return
	_di_chi_e_il_nucleo = chi
	Stile.svuota(_nucleo)
	_pietra_in_alto = null
	var forma := FormeDelleVoci.dell_elemento(scelto) if arrivato else {}
	if forma.is_empty():
		var t := PezziDelFondale.Tavolozza.new()
		t.scala = 1.0
		var raggio := minf(Stile.RAGGIO_DELLA_PIETRA_IN_ALTO + protoni * Stile.CRESCITA_DELLA_PIETRA_IN_ALTO,
			Stile.LATO_DEL_NUCLEO_IN_ALTO / 2.0 - Stile.MARGINE_DELLA_PIETRA_IN_ALTO)
		StradaDellaTavola.pietra(t, Vector2.ONE * Stile.LATO_DEL_NUCLEO_IN_ALTO / 2.0, raggio,
			Stile.C_PIETRA_ARRIVATA if arrivato else Stile.C_PANNELLO, protoni, 9, 3)
		_pietra_in_alto = t.forma()
	else:
		# Senza lastra sotto, a differenza del riquadro della scheda; toccata, fa il suo giro (R-GEN-461).
		var tocco := Button.new()
		tocco.focus_mode = Control.FOCUS_NONE
		for stato in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
			tocco.add_theme_stylebox_override(stato, StyleBoxEmpty.new())
		tocco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var immagine := ImmagineDellaVoce.new(forma)
		immagine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tocco.add_child(immagine)
		tocco.pressed.connect(immagine.fai_un_giro)
		_nucleo.add_child(tocco)
	_nucleo.queue_redraw()


## I lampi in attesa (Partita.elementi_accesi_di_recente), di un elemento arrivato o del suo nodo comprato: un lampo di
## luce sulla pietra. Aspettano che la strada si veda, impaginata e gia sul suo punto: prima il lampo andrebbe perso.
## Li fa partire solo _process, un fotogramma dopo: chi apre la scheda subito dopo aver mostrato la Tavola (principale.gd,
## dai rimandi dell'albero e degli album) li coprirebbe.
func _lampeggia_le_nuove() -> void:
	if partita.elementi_accesi_di_recente.is_empty() or not is_visible_in_tree() or in_scheda != "" \
			or _porta_a != "" or _strada.size.x <= 0.0:
		return
	for elemento in partita.elementi_accesi_di_recente:
		_strada.lampo(elemento)
	partita.elementi_accesi_di_recente.clear()


## Porta la strada sull'elemento scelto appena Godot l'ha impaginata (prima non si sa quanto e alta), poi fa i lampi.
func _process(_delta: float) -> void:
	if not is_visible_in_tree() or not _scorri.visible:
		return
	if _porta_a != "":
		if _scorri.size.y <= 0.0 or _strada.size.x <= 0.0 or _scorri.get_v_scroll_bar().max_value < _strada.size.y - 1.0:
			return
		var y := StradaDellaTavola.posizione(Nomi.protoni(_porta_a) - 1, _strada.size.x).y
		_scorri.scroll_vertical = roundi(maxf(0.0, y - _scorri.size.y * Stile.POSTO_DELLA_PIETRA_SCELTA))
		_porta_a = ""
	_lampeggia_le_nuove()

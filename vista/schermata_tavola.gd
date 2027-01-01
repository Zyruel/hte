class_name SchermataTavola
extends Schermata
## La Tavola fino alla Vita: un campo di pietre in ordine di protoni, tutto in uno schermo, sotto l'elemento scelto, fermo
## in alto (R-COS-2355, R-COS-2356, R-COS-2358). Le pietre le disegna griglia_della_tavola.gd. Toccarne una cambia solo la
## parte in alto; toccando la parte in alto, o di nuovo la pietra, si apre la scheda, in una vista a parte con il suo
## scorrimento. La scheda e la stessa degli album (scheda_di_una_voce.gd, R-GEN-567, R-COS-2064). I conti li fa
## logica/tavola.gd: qui si disegna.

## Mandato dal fondo della scheda: principale.gd apre la voce nell'album Isotopi.
signal apri_voce(album: String, voce: String)

## Quante caselle si rileggono in un passo dell'aggiornamento.
const CASELLE_PER_PASSO := 16

## L'elemento scelto nella griglia, e quello della scheda aperta ("" vuol dire che si vede la griglia).
var scelto := ""
var in_scheda := ""
var _griglia := GrigliaDellaTavola.new()
var _lettura: Array = []
## La parte in alto e i suoi pezzi.
var _in_alto := Control.new()
var _pietra := Control.new()
var _testi := VBoxContainer.new()
var _nome := TestoConTasselli.nuovo("", "TitoloDelloStrato")
var _strada_dell_elemento := TestoConTasselli.nuovo("", "SottoIlNome")
var _riga := TestoConTasselli.nuovo("", "SottoIlNome")
var _barra := Control.new()
var _apri := Button.new()
## La pietra piccola accanto al nome: di quale elemento, e se e arrivato.
var _protoni := 1
var _arrivata := false
## Il nucleo a sinistra: l'immagine dell'elemento, o una pietra al suo posto; e di quale elemento e di che stato e.
var _nucleo := Control.new()
var _di_chi_e_il_nucleo := ""
## La pietra al posto del nucleo (se non c'e l'immagine), e la quota della barra in alto (meno di 0: senza barra).
var _pietra_in_alto: ArrayMesh
var _quota_in_alto := -1.0
## L'elemento a cui portare la griglia appena e impaginata ("" nessuno).
var _porta_a := ""
## La scheda dell'elemento aperto, con il suo scorrimento.
var _scorri_scheda: SchedaDellaVoce


func costruisci() -> void:
	# La Tavola non ha il titolo delle altre schermate: in alto sta l'elemento scelto, e la griglia va da un bordo all'altro.
	titolo.get_parent().visible = false
	add_theme_stylebox_override("panel", Stile.cielo(Stile.C_SOPRA_LA_STRADA))
	var colonna: VBoxContainer = _scorri.get_parent()
	colonna.add_theme_constant_override("separation", 0)
	_costruisci_in_alto()
	colonna.add_child(_in_alto)
	colonna.move_child(_in_alto, _scorri.get_index())
	corpo.add_theme_constant_override("separation", 0)
	corpo.add_child(_griglia)
	_griglia.toccata.connect(_tocca_la_pietra)
	_scorri_scheda = SchedaDellaVoce.new(partita)
	_scorri_scheda.visible = false
	_scorri_scheda.indietro_premuto.connect(chiudi_la_scheda)
	_scorri_scheda.apri_voce.connect(func(album: String, voce: String): apri_voce.emit(album, voce))
	colonna.add_child(_scorri_scheda)


## In alto, ferma: a sinistra il nucleo; a destra la pietra grande, il soprannome, da dove viene, il livello o le copie e
## la barra (R-COS-2358). L'altezza non cambia da un elemento all'altro, perche le pietre sotto non saltino. E tutta un
## bottone, che apre la scheda.
func _costruisci_in_alto() -> void:
	_in_alto.custom_minimum_size.y = Stile.ALTEZZA_IN_ALTO_NELLA_TAVOLA
	_nucleo.position = Stile.POSTO_DEL_NUCLEO_IN_ALTO
	_nucleo.size = Vector2.ONE * Stile.LATO_DEL_NUCLEO_IN_ALTO
	_nucleo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nucleo.draw.connect(func():
		if _pietra_in_alto != null:
			_nucleo.draw_mesh(_pietra_in_alto, null))
	_in_alto.add_child(_nucleo)
	_pietra.custom_minimum_size = Stile.PIETRA_GRANDE
	_pietra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pietra.draw.connect(func(): Stile.disegna_la_pietra_grande(_pietra, _protoni, _arrivata))
	_barra.custom_minimum_size = Vector2(0, Stile.BARRA_IN_ALTO.y)
	_barra.draw.connect(_disegna_la_barra_in_alto)
	_riga.add_theme_color_override("font_color", Stile.C_SPENTO)
	_testi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_testi.add_theme_constant_override("separation", Stile.SPAZIO_IN_ALTO_NELLA_TAVOLA)
	_testi.position = Stile.POSTO_DEI_TESTI_IN_ALTO
	for pezzo: Control in [_pietra, _nome, _strada_dell_elemento, _riga, _barra]:
		pezzo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_testi.add_child(pezzo)
	_in_alto.add_child(_testi)
	_in_alto.resized.connect(func(): _testi.size.x = _in_alto.size.x - _testi.position.x - Stile.MARGINE_DELLA_RUN / 2.0)
	Stile.senza_lastra(_apri)
	_apri.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_apri.pressed.connect(func(): apri_la_scheda(scelto))
	_in_alto.add_child(_apri)


func _disegna_la_barra_in_alto() -> void:
	if _quota_in_alto >= 0.0:
		Stile.disegna_una_barra(_barra, Rect2(Vector2.ZERO, Vector2(minf(_barra.size.x, Stile.BARRA_IN_ALTO.x),
			Stile.BARRA_IN_ALTO.y)), _quota_in_alto, Stile.C_INCHIOSTRO, Stile.C_TASSELLO)


## Il tocco di una pietra cambia solo la parte in alto; un secondo tocco sulla pietra scelta apre la scheda (R-COS-2358).
func _tocca_la_pietra(elemento: String) -> void:
	if elemento == scelto and Tavola.in_alto(partita, elemento)["ha_la_scheda"]:
		apri_la_scheda(elemento)
		return
	scelto = elemento
	aggiorna()


## Apre la scheda di un elemento, in una vista a parte. Un elemento di un capitolo non ancora aperto non la ha
## (R-GEN-158): la Tavola lo sceglie e basta.
func apri_la_scheda(elemento: String) -> void:
	# Arrivando da un'altra schermata la griglia va poi portata sull'elemento.
	if elemento != scelto:
		scelto = elemento
		_porta_a = elemento
	if not Tavola.in_alto(partita, elemento)["ha_la_scheda"]:
		# Una scheda di prima ancora aperta si chiude: si mostra l'elemento chiesto, nella griglia.
		in_scheda = ""
		aggiorna()
		return
	in_scheda = elemento
	_scorri_scheda.dimentica()
	aggiorna()
	_scorri_scheda.scroll_vertical = 0


## Dalla scheda alla griglia: la freccia della scheda e il gesto indietro la lasciano nel punto dove si era. La chiama
## anche la barra, che poi riapre la Tavola sull'ultimo elemento cambiato (torna_in_cima).
func chiudi_la_scheda() -> void:
	in_scheda = ""
	_scorri_scheda.dimentica()
	aggiorna()


## Il gesto indietro (R-GEN-354): dalla scheda alla griglia. Falso se si vede gia la griglia.
func indietro() -> bool:
	if in_scheda == "":
		return false
	chiudi_la_scheda()
	return true


## principale.gd la chiama quando la schermata si apre: e scelto l'ultimo elemento cambiato, e la griglia e li
## (R-COS-2358).
func torna_in_cima() -> void:
	if in_scheda != "":
		_scorri_scheda.scroll_vertical = 0
		return
	Tavola.segna_i_cambiamenti(partita)
	porta_su(partita.tavola_ultimo)


## Sceglie un elemento e porta la griglia li.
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
	Passi.falli(passi_dell_aggiornamento())


## La griglia si rilegge un gruppo di caselle per passo, e si mostra alla fine (R-GEN-556).
func passi_dell_aggiornamento() -> Array[Callable]:
	var passi: Array[Callable] = [_mostra_la_griglia_o_la_scheda]
	if in_scheda != "":
		return passi
	var lette := []
	_lettura = lette
	for da in range(0, Tavola.D.FILA.size(), CASELLE_PER_PASSO):
		passi.append(_leggi_le_caselle.bind(lette, da))
	passi.append(_mostra_le_caselle.bind(lette))
	return passi


func _mostra_la_griglia_o_la_scheda() -> void:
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


func _leggi_le_caselle(lette: Array, da: int) -> void:
	for c in Tavola.D.FILA.slice(da, da + CASELLE_PER_PASSO):
		lette.append(Tavola.casella(partita, c))


## Una lettura cominciata prima di un'altra si butta: un tocco ha gia mostrato caselle piu nuove.
func _mostra_le_caselle(lette: Array) -> void:
	if not is_same(lette, _lettura):
		return
	_griglia.mostra(lette)
	_griglia.scegli(scelto)
	_mostra_in_alto()


func _mostra_in_alto() -> void:
	var d := Tavola.in_alto(partita, scelto)
	var arrivato: bool = d["stato"] == Tavola.Stato.APERTA
	if [_protoni, _arrivata] != [int(d["protoni"]), arrivato]:
		_protoni = int(d["protoni"])
		_arrivata = arrivato
		_pietra.queue_redraw()
	_nome.text = d["titolo"]
	_nome.modulate = Color.WHITE if arrivato else Stile.C_SPENTO
	_strada_dell_elemento.visible = arrivato
	_strada_dell_elemento.text = ColoriDegliOggetti.strada_dell_elemento(_protoni)
	Stile.colore(_strada_dell_elemento, "font_color", ColoriDegliOggetti.colore_dell_elemento(_protoni).lightened(0.25))
	_riga.text = d["riga"]
	if _quota_in_alto != float(d["quota"]):
		_quota_in_alto = d["quota"]
		_barra.queue_redraw()
	_apri.disabled = not d["ha_la_scheda"]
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
		PezziDelFondale.pietra(t, Vector2.ONE * Stile.LATO_DEL_NUCLEO_IN_ALTO / 2.0, raggio,
			Stile.C_PIETRA_ARRIVATA if arrivato else Stile.C_PANNELLO, protoni, 9, 3)
		_pietra_in_alto = t.forma()
	else:
		var immagine := ImmagineDellaVoce.new(forma)
		immagine.mouse_filter = Control.MOUSE_FILTER_IGNORE
		immagine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_nucleo.add_child(immagine)
	_nucleo.queue_redraw()


## I lampi in attesa (Partita.elementi_accesi_di_recente), di un elemento arrivato o del suo nodo comprato: un lampo di
## luce sulla pietra. Aspettano che la griglia si veda, impaginata e gia sul suo punto: prima il lampo andrebbe perso.
## Li fa partire solo _process, un fotogramma dopo: chi apre la scheda subito dopo aver mostrato la Tavola (principale.gd,
## dai rimandi dell'albero e degli album) li coprirebbe.
func _lampeggia_le_nuove() -> void:
	if partita.elementi_accesi_di_recente.is_empty() or not is_visible_in_tree() or in_scheda != "" \
			or _porta_a != "" or _griglia.size.x <= 0.0:
		return
	for elemento in partita.elementi_accesi_di_recente:
		_griglia.lampo(elemento)
	partita.elementi_accesi_di_recente.clear()


## Porta la griglia sull'elemento scelto appena Godot l'ha impaginata (prima non si sa quanto e alta), poi fa i lampi.
func _process(_delta: float) -> void:
	if not is_visible_in_tree() or not _scorri.visible:
		return
	if _porta_a != "":
		if _scorri.size.y <= 0.0 or _griglia.size.x <= 0.0 or _scorri.get_v_scroll_bar().max_value < _griglia.size.y - 1.0:
			return
		var y := GrigliaDellaTavola.posizione(Nomi.protoni(_porta_a) - 1, _griglia.size.x).y
		_scorri.scroll_vertical = roundi(maxf(0.0, y - _scorri.size.y * Stile.POSTO_DELLA_PIETRA_SCELTA))
		_porta_a = ""
	_lampeggia_le_nuove()

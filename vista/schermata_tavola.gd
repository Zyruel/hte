class_name SchermataTavola
extends Schermata
## La Tavola fino alla Vita: una griglia di caselle, quattro per riga, in ordine di numero di protoni,
## con il livello in ogni casella (R-COS-764) e una barra verso la prossima tappa (R-COS-845); toccando
## una casella si apre la sua scheda in sei blocchi (R-GEN-355, R-COS-846), come negli altri album.
## I conti li fa logica/tavola.gd: qui si disegna.

## Mandato dal blocco F della scheda: principale.gd apre la voce nell'album Isotopi.
signal apri_voce(album: String, voce: String)

## L'elemento della scheda aperta; "" vuol dire che si vede la griglia.
var scelto := ""
var _griglia := GridContainer.new()
var _altre := PanelContainer.new()
var _caselle: Array = []          # per ogni casella: {"bottone", "numero", "sotto", "barra", "lucchetto"}
var _scheda := VBoxContainer.new()
## Le parti della scheda che cambiano durante la run, senza ricostruirla: la barra e la riga della run.
var _barra_della_scheda: Control
var _nella_run := Label.new()
## Cio che la scheda mostrava l'ultima volta: si ricostruisce solo se cambia.
var _firma := ""
## L'immagine dell'elemento aperto, il suo nucleo (ImmagineDellaVoce.nella_scheda), e di quale elemento e: si
## tiene quando la scheda si ridisegna, cosa che durante la run succede piu volte al secondo.
var _immagine: Control
var _immagine_di := ""


func costruisci() -> void:
	titolo.text = "Tavola"
	accanto_al_titolo.text = "in ordine di protoni"
	_griglia.columns = 4
	_griglia.add_theme_constant_override("h_separation", 8)
	_griglia.add_theme_constant_override("v_separation", 8)
	for c in Tavola.D.FILA:
		_griglia.add_child(_nuova_casella(c["elemento"]))
	corpo.add_child(_griglia)
	# Dopo il plutonio, il 94, gli elementi li fa la Tecnica: una riga sola li dice (R-COS-843, R-COS-960).
	_altre = Stile.riquadro_delle_righe_chiuse([Stile.riga_chiusa("Dal 95 in poi", "mondi dopo")])
	corpo.add_child(_altre)
	_scheda.add_theme_constant_override("separation", 14)
	corpo.add_child(_scheda)
	_nella_run.theme_type_variation = "TestoPiccolo"
	_nella_run.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## Una casella: il numero nel tassello, sotto il livello o le copie, in fondo la barra. La casella chiusa
## ha il bordo tratteggiato e il lucchetto (R-COS-845).
func _nuova_casella(elemento: String) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(0, 124)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("disabled", Stile.lastra_chiusa(6))
	b.pressed.connect(func(): apri_la_scheda(elemento))
	var colonna := VBoxContainer.new()
	colonna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	colonna.offset_top = 10
	colonna.offset_bottom = -22
	colonna.alignment = BoxContainer.ALIGNMENT_CENTER
	colonna.add_theme_constant_override("separation", 4)
	colonna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var numero := TestoConTasselli.nuovo("", "", TestoConTasselli.Modo.INTERO)
	numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sotto := TestoConTasselli.nuovo("", "TestoPiccolo", TestoConTasselli.Modo.INTERO)
	sotto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for t in [numero, sotto]:
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		colonna.add_child(t)
	b.add_child(colonna)
	var barra := Stile.barra_sottile(0.0, 6.0)
	barra.anchor_left = 0.0
	barra.anchor_right = 1.0
	barra.anchor_top = 1.0
	barra.anchor_bottom = 1.0
	barra.offset_left = 10
	barra.offset_right = -10
	barra.offset_top = -16
	barra.offset_bottom = -10
	b.add_child(barra)
	var lucchetto := Control.new()
	lucchetto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lucchetto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lucchetto.draw.connect(func(): Stile.disegna_lucchetto(lucchetto, Vector2(lucchetto.size.x / 2.0, 34.0)))
	b.add_child(lucchetto)
	_caselle.append({"bottone": b, "numero": numero, "sotto": sotto, "barra": barra, "lucchetto": lucchetto})
	return b


## Apre la scheda di un elemento, in una vista a parte.
func apri_la_scheda(elemento: String) -> void:
	scelto = elemento
	_firma = ""
	aggiorna()
	torna_in_cima()


## Torna alla griglia: dalla freccia della scheda, e ogni volta che la Tavola si riapre dalla barra.
func torna_alla_griglia() -> void:
	scelto = ""
	_firma = ""
	aggiorna()


## Il gesto indietro (R-GEN-354): dalla scheda alla griglia. Falso se si vede gia la griglia.
func indietro() -> bool:
	if scelto == "":
		return false
	torna_alla_griglia()
	torna_in_cima()
	return true


func aggiorna() -> void:
	var nella_scheda := scelto != ""
	_griglia.visible = not nella_scheda
	_altre.visible = not nella_scheda
	_scheda.visible = nella_scheda
	titolo.text = "Tavola" if not nella_scheda else ""
	accanto_al_titolo.text = "in ordine di protoni" if not nella_scheda else ""
	if nella_scheda:
		_disegna_la_scheda()
		return
	var caselle := Tavola.caselle(partita)
	for i in caselle.size():
		var c: Dictionary = caselle[i]
		var pezzi: Dictionary = _caselle[i]
		var b: Button = pezzi["bottone"]
		var chiusa: bool = c["stato"] == Tavola.Stato.CHIUSA
		b.disabled = chiusa
		pezzi["lucchetto"].visible = chiusa
		pezzi["barra"].visible = c["stato"] == Tavola.Stato.APERTA
		match c["stato"]:
			Tavola.Stato.APERTA:
				pezzi["numero"].text = Nomi.in_tassello(str(c["protoni"]))
				# Litio, berillio e boro contano le copie (R-COS-165): le copie al posto del livello.
				if c["in_copie"]:
					pezzi["sotto"].text = "×%d" % c["copie"]
				elif Tavola.soglia(c["elemento"]) > 0.0:
					pezzi["sotto"].text = "liv. %d" % c["livello"]
				else:
					pezzi["sotto"].text = ""
				Stile.cambia_barra(pezzi["barra"], c["quota"])
			Tavola.Stato.SAGOMA:
				pezzi["numero"].text = Nomi.in_tassello(str(c["protoni"]))
				pezzi["sotto"].text = "?"
			Tavola.Stato.CHIUSA:
				# Una casella chiusa ha il numero senza tassello, spento, sotto il lucchetto (R-COS-828).
				pezzi["numero"].text = ""
				pezzi["sotto"].text = "%d" % c["protoni"]


func _disegna_la_scheda() -> void:
	var s := Tavola.scheda(partita, scelto)
	var nella_run: NumeroGrande = s["nella_run"]
	# Quanto ne ha prodotto la run, che entra nel totale al reset (R-COS-761).
	_nella_run.text = "Questa run: +%s, entra nel totale al reset." % nella_run.testo() if not nella_run.e_zero() else ""
	_nella_run.visible = _nella_run.text != ""
	var firma := "%s|%s|%d|%s|%s|%s" % [scelto, s["aperta"], s["livello"], s["totale"].testo(), s["righe"],
		partita.album.copie]
	if firma == _firma:
		if _barra_della_scheda != null:
			Stile.cambia_barra(_barra_della_scheda, s["quota"], s["con_la_run"])
		return
	_firma = firma
	# La riga "Questa run" si tiene: si stacca prima di svuotare la scheda, che altrimenti la cancella.
	if _nella_run.get_parent() != null:
		_nella_run.get_parent().remove_child(_nella_run)
	if is_instance_valid(_immagine) and _immagine.get_parent() != null:
		_immagine.get_parent().remove_child(_immagine)
	Stile.svuota(_scheda)
	_barra_della_scheda = null
	# A, la testa: indietro e dove si e.
	var testa := HBoxContainer.new()
	testa.add_theme_constant_override("separation", 12)
	var indietro_ := Stile.bottone_indietro()
	indietro_.pressed.connect(func():
		torna_alla_griglia()
		torna_in_cima())
	testa.add_child(indietro_)
	var dove := Stile.testo("Tavola", "TestoPiccolo")
	dove.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dove.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testa.add_child(dove)
	_scheda.add_child(testa)
	if not s["aperta"]:
		_scheda.add_child(Stile.testo("Sagoma: questo elemento non è ancora arrivato.", "TestoPiccolo"))
		# L'indizio scientifico della sagoma (R-GEN-096, R-GEN-159), scritto apposta: dice da dove viene
		# l'elemento senza la via (R-GEN-384). Un elemento che non lo ha ancora non ne mostra il riquadro.
		var indizio: String = s["testi"].get("indizio", "")
		if indizio != "":
			var p := Stile.riquadro("Indizio", "", false)
			Stile.riga(p, Nomi.nel_testo(indizio))
			_scheda.add_child(p)
		return
	# B, chi e: in cima il nucleo dell'elemento, in grande (R-GEN-408, R-COS-1301), poi il numero nel tassello, il
	# soprannome, gli strati aperti.
	var forma := FormeDelleVoci.dell_elemento(scelto)
	if not forma.is_empty():
		if not is_instance_valid(_immagine) or _immagine_di != scelto:
			if is_instance_valid(_immagine):
				_immagine.queue_free()
			_immagine = ImmagineDellaVoce.nella_scheda(forma)
			_immagine_di = scelto
		_scheda.add_child(_immagine)
	var strati := 1 + int(s["strato_2"])
	var chi := HBoxContainer.new()
	chi.add_theme_constant_override("separation", 18)
	var grande := Stile.testo(Nomi.numero(scelto), "Titolo")
	grande.modo = TestoConTasselli.Modo.INTERO
	chi.add_child(grande)
	var tipo := VBoxContainer.new()
	tipo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tipo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var soprannome := Stile.testo(Nomi.soprannome(scelto))
	soprannome.add_theme_color_override("font_color", Stile.C_ACCENTO)
	tipo.add_child(soprannome)
	tipo.add_child(Stile.testo("Strato %d di 3 aperto" % strati, "TestoPiccolo"))
	chi.add_child(tipo)
	_scheda.add_child(chi)
	# C, l'avanzamento: il livello (le copie per 3, 4, 5), la barra fino alla tappa con la parte della run
	# piu chiara (R-COS-846, R-COS-761, R-COS-805).
	var in_copie := s.has("copie")
	if s["soglia"] > 0.0 or in_copie:
		var c := Stile.riquadro_semplice()
		var riga := HBoxContainer.new()
		var nome := Stile.testo("Copie" if in_copie else "Livello", "TestoPiccolo")
		nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		riga.add_child(nome)
		var valore := Stile.testo(str(s["copie"]) if in_copie else str(s["livello"]))
		valore.modo = TestoConTasselli.Modo.INTERO
		riga.add_child(valore)
		c[1].add_child(riga)
		_barra_della_scheda = Stile.barra_sottile(s["quota"], 14.0, s["con_la_run"])
		c[1].add_child(_barra_della_scheda)
		var obiettivo: String = s["obiettivo"]
		if not in_copie:
			obiettivo += " Totale prodotto: %s." % s["totale"].testo()
		c[1].add_child(Stile.testo(obiettivo, "TestoPiccolo"))
		c[1].add_child(_nella_run)
		_scheda.add_child(c[0])
	# D, i tre strati come passi collegati.
	_scheda.add_child(Stile.sezione("Strati"))
	# I testi dell'elemento (passo 7b della scaletta), come nelle schede degli album (R-GEN-387): in cima la riga
	# dello strato 1, poi come si ottiene, in fondo la riga di contorno, piccola e nel colore spento.
	var testi: Dictionary = s["testi"]
	var p1 := Stile.passo(1, "Incontro", true, false)
	if testi.has("riga"):
		Stile.nel_passo(p1[1], Stile.testo(Nomi.nel_testo(testi["riga"])))
	Stile.nel_passo(p1[1], Stile.testo(s["come"], "TestoPiccolo"))
	if testi.get("contorno", "") != "":
		var contorno := Stile.testo(Nomi.nel_testo(testi["contorno"]), "TestoPiccolo")
		contorno.add_theme_color_override("font_color", Stile.C_SPENTO)
		Stile.nel_passo(p1[1], Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
		Stile.nel_passo(p1[1], contorno)
	_scheda.add_child(p1[0])
	var p2 := Stile.passo(2, "Familiarità", s["strato_2"], false)
	# Lo strato 2 aperto: i suoi dati, con i loro fatti; un dato senza fatto non ha la sua riga (R-GEN-356).
	if s["strato_2"]:
		for d in s["dati_2"]:
			Stile.nel_passo(p2[1], Stile.dato(d[0], Nomi.nel_testo(d[1])))
		# Sotto i dati, il testo dello strato 2 (R-GEN-383, R-GEN-387).
		if testi.has("testo"):
			Stile.nel_passo(p2[1], Stile.spazio(Stile.SPAZIO_PRIMA_DEL_TESTO))
			Stile.nel_passo(p2[1], Stile.testo(Nomi.nel_testo(testi["testo"])))
	else:
		var come_si_apre := ""
		if in_copie:
			come_si_apre = "Si apre alla terza copia: %d su %d." % [s["copie"], DatiDegliAlbum.COPIE_PER_LO_STRATO_2]
		elif s["soglia"] > 0.0:
			come_si_apre = "Si apre al livello 1, a un totale di %s." % Tavola.totale_del_livello(s["soglia"], 1).testo()
		else:
			come_si_apre = "Nel Cosmo nessuna run produce questo elemento."
		Stile.nel_passo(p2[1], Stile.testo(come_si_apre, "TestoPiccolo"))
	_scheda.add_child(p2[0])
	var p3 := Stile.passo(3, "Collegamento", false, true)
	Stile.nel_passo(p3[1], Stile.testo("Si apre da un altro mondo: il nome umano, la classificazione, la storia.", "TestoPiccolo"))
	_scheda.add_child(p3[0])
	# E, che cosa da: la sua riga di effetto nel Cosmo, dopo i tre strati (R-COS-846).
	_scheda.add_child(Stile.sezione("Che cosa dà"))
	var e := Stile.riquadro_semplice()
	e[1].add_child(Stile.testo("Nel Cosmo"))
	if s["righe"].is_empty():
		e[1].add_child(Stile.testo("Non aiuta nessuno: conta altrove.", "TestoPiccolo"))
	for r in s["righe"]:
		e[1].add_child(Stile.testo(Nomi.nel_testo(r["aiuta"])))
		e[1].add_child(Stile.testo(r["quando"], "TestoPiccolo"))
	_scheda.add_child(e[0])
	# F, le voci collegate: i suoi isotopi nell'album Isotopi (R-GEN-060).
	var isotopi := []
	for v in partita.album.voci_dell_album("Isotopi"):
		if v.get("elemento_della_tavola", "") == scelto:
			isotopi.append(v["nome"])
	if not isotopi.is_empty():
		_scheda.add_child(Stile.sezione("Collegate"))
		var riga_f := HFlowContainer.new()
		riga_f.add_theme_constant_override("h_separation", 8)
		riga_f.add_theme_constant_override("v_separation", 8)
		for nome_voce in isotopi:
			var vai := Stile.bottone("")
			vai.custom_minimum_size.x = 150
			var t := Stile.testo_nel_bottone(vai, TestoConTasselli.Modo.INTERO)
			var vista := partita.album.visibile(nome_voce)
			t.text = Nomi.voce(nome_voce) if vista else "?"
			vai.disabled = not vista
			var da_aprire: String = nome_voce
			vai.pressed.connect(func(): apri_voce.emit("Isotopi", da_aprire))
			riga_f.add_child(vai)
		_scheda.add_child(riga_f)

extends "res://prove/base_delle_prove.gd"
## Le prove della Tavola come strada (prompt 142, tappa 2): lo stato di ogni pietra, cio che si dice in alto, l'elemento
## scelto quando la si apre (R-COS-2062, R-COS-2063, R-COS-2065), e la schermata montata in una finestra: il tocco, il
## ritorno dalla scheda nello stesso punto, il gesto indietro (R-GEN-354), i bersagli (R-GEN-351) e l'altezza ferma della
## parte in alto, al 100 e al 130 per cento (la scala, nascosta ma nel codice: R-GEN-495).

# ---------- la logica ----------

func prove_dello_stato_di_ogni_pietra() -> void:
	var p := Partita.new()
	var giuste := true
	for c in Tavola.caselle(p):
		var attesa := Tavola.Stato.SAGOMA
		if c["elemento"] in Tavola.D.DEL_PROLOGO:
			attesa = Tavola.Stato.APERTA
		elif Tavola.stato(p, {"capitolo": _capitolo_di(c["elemento"]), "elemento": c["elemento"]}) == Tavola.Stato.CHIUSA:
			attesa = Tavola.Stato.CHIUSA
		if c["stato"] != attesa or (attesa == Tavola.Stato.CHIUSA) != (_capitolo_di(c["elemento"]) > p.capitolo()):
			giuste = false
	controlla(Tavola.caselle(p).size() == 94 and giuste,
		"la strada ha 94 pietre: tre arrivate, quelle del capitolo aperto che mancano, le altre chiuse (R-COS-2063)")
	controlla(Tavola.senza_mancanze(p) == 3, "il filo chiaro arriva fino al litio, il terzo")


func prove_di_cio_che_si_dice_in_alto() -> void:
	var p := Partita.new()
	var idrogeno := Tavola.in_alto(p, "idrogeno")
	controlla(idrogeno["titolo"] == "Il primo combustibile" and idrogeno["riga"] == "Livello 0" and idrogeno["ha_la_scheda"]
		and idrogeno["quota"] >= 0.0, "di un elemento arrivato: il soprannome, il livello, la barra, la scheda")
	controlla(Tavola.in_alto(p, "litio")["riga"] == "1 copia", "il litio conta le copie al posto del livello")
	var carbonio := Tavola.in_alto(p, "carbonio")
	controlla(carbonio["titolo"] == "Ancora al buio" and carbonio["quota"] < 0.0 and carbonio["ha_la_scheda"],
		"di uno che manca: niente soprannome e niente barra, ma la scheda con l'indizio")
	var fluoro := Tavola.in_alto(p, "fluoro")
	controlla(fluoro["riga"] == "Arriva con il capitolo 2" and not fluoro["ha_la_scheda"],
		"di uno di un capitolo non aperto si dice quando arriva, senza scheda (R-GEN-158)")
	controlla(Tavola.in_alto(p, "nettunio")["riga"] == "Arriva in un mondo più avanti",
		"il nettunio arriva in un mondo più avanti (R-COS-960)")


func prove_dell_elemento_scelto_all_apertura() -> void:
	var p := Partita.new()
	Tavola.segna_i_cambiamenti(p)
	controlla(p.tavola_ultimo == "idrogeno", "all'inizio e scelto l'idrogeno (R-COS-2065)")
	p.tieni_premuto(50.0)
	p.prodotto["carbonio"] = NumeroGrande.da(1.0)
	p.avanza(0.001)
	controlla(p.tavola_ultimo == "carbonio", "un elemento arrivato nella run e l'ultimo cambiato")
	# Un elio salito di livello; poi, insieme, un elio che sale ancora e l'ossigeno che arriva.
	p.elementi_totali["elio"] = NumeroGrande.da(Tavola.soglia("elio") * 4.0)
	p.aggiorna_righe()
	Tavola.segna_i_cambiamenti(p)
	controlla(p.tavola_ultimo == "elio", "un livello salito e l'ultimo cambiato")
	p.elementi_totali["elio"] = NumeroGrande.da(Tavola.soglia("elio") * 100.0)
	p.album.elementi_visti.append("ossigeno")
	Tavola.segna_i_cambiamenti(p)
	controlla(p.tavola_ultimo == "ossigeno", "insieme, vince l'elemento arrivato su quello salito")
	Tavola.segna_i_cambiamenti(p)
	controlla(p.tavola_ultimo == "ossigeno", "se non cambia niente, resta l'ultimo")
	p.elementi_accesi_di_recente.clear()
	p.album.elementi_visti.append_array(["ferro", "azoto"])
	Tavola.segna_i_cambiamenti(p)
	controlla(p.tavola_ultimo == "azoto", "tra due arrivati vince l'ultimo arrivato, anche con meno protoni")
	controlla(p.elementi_accesi_di_recente == ["azoto", "ferro"], "chi arriva aspetta il suo lampo, una volta")
	# Una copia di litio in piu, come da un Raggio cosmico, e il suo livello che sale.
	var raggio := _partita_di_oggi()
	raggio.album.copia_dell_elemento("boro")
	raggio.tavola_ultimo = "idrogeno"
	RicompenseDegliEventi._frammenti_del_raggio(raggio)
	controlla(raggio.tavola_ultimo != "idrogeno", "cio che da un Raggio cosmico e segnato subito: %s" % raggio.tavola_ultimo)
	var tutto := _partita_di_oggi()
	tutto.aggiungi_elementi({"neon": NumeroGrande.da(1.0)})
	controlla(tutto.tavola_ultimo == "neon", "un elemento che arriva dal banco o da un'esplosione e l'ultimo cambiato")
	p.tavola_ultimo = "ossigeno"
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(riletta.tavola_ultimo == "ossigeno" and riletta.tavola_vista == p.tavola_vista,
		"l'ultimo cambiato e la Tavola vista restano dopo il salvataggio")
	var vecchio := p.a_dizionario()
	vecchio.erase("tavola")
	var dal_vecchio := Partita.da_dizionario(JSON.parse_string(JSON.stringify(vecchio)))
	Tavola.segna_i_cambiamenti(dal_vecchio)
	controlla(dal_vecchio.tavola_ultimo == "idrogeno" and dal_vecchio.tavola_vista.has("ossigeno")
		and dal_vecchio.elementi_accesi_di_recente.is_empty(),
		"un salvataggio di prima non fa passare per nuovo cio che si aveva gia, e non fa lampi")


func prove_dell_ultimo_cambiato_al_reset() -> void:
	var p := Partita.new()
	p.tieni_premuto(50.0)
	p.prodotto["carbonio"] = NumeroGrande.da(Tavola.soglia("carbonio") * 4.0)
	p.avanza(0.001)
	p.tavola_ultimo = "idrogeno"
	p.fai_reset()
	controlla(Tavola.livello_di(p, "carbonio") > 0 and p.tavola_vista["carbonio"] == Tavola.livello_di(p, "carbonio")
		and p.tavola_ultimo != "idrogeno", "il reset segna i livelli saliti: l'ultimo cambiato e uno di loro")


# ---------- la schermata, in una finestra ----------

func prove_della_schermata_della_tavola() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	var scala := finestra.content_scale_factor
	var fotogrammi := Engine.max_fps
	var a_risparmio := OS.low_processor_usage_mode
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	finestra.size = Vector2i(720, 1600)
	for quanto in [1.0, 1.3]:
		finestra.content_scale_factor = quanto
		await prove.process_frame
		await _il_tocco_la_scheda_e_il_ritorno(quanto)
		await _i_bersagli_e_la_parte_in_alto(quanto)
		await _il_nucleo_resta_fermo(quanto)
		await _lo_scorrimento_da_una_pietra(quanto)
	finestra.size = misura
	finestra.content_scale_factor = scala
	Engine.max_fps = fotogrammi
	OS.low_processor_usage_mode = a_risparmio


func _il_tocco_la_scheda_e_il_ritorno(quanto: float) -> void:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	OpzioniDiProva._riempi_la_tavola(p, "capitolo-2")
	var s := SchermataTavola.new(p)
	prove.root.add_child(s)
	s.torna_in_cima()
	await _aspetta()
	controlla(s.scelto == "carbonio" and s.in_scheda == "", "aperta, e scelto l'ultimo cambiato (%s)" % quanto)
	var tocco: Button = s._nucleo.get_child(0)
	tocco.pressed.emit()
	controlla((tocco.get_child(0) as ImmagineDellaVoce)._resta_del_giro > 0.0, "il nucleo in alto, toccato, fa un giro (R-GEN-461)")
	# Aperta su un elemento in fondo, la strada e li.
	p.tavola_ultimo = "ferro"
	s.torna_in_cima()
	await _aspetta()
	var y := StradaDellaTavola.posizione(25, s._strada.size.x).y - s._scorri.scroll_vertical
	controlla(s._scorri.scroll_vertical > 0 and y > 0.0 and y < s._scorri.size.y,
		"la strada si apre sull'elemento scelto (%s): a %d di %d" % [quanto, y, s._scorri.size.y])
	s._scorri.scroll_vertical = 300
	await _aspetta()
	var punto := s._scorri.scroll_vertical
	# Il tocco di una pietra cambia solo la parte in alto; il secondo apre la scheda.
	s._strada._bottoni[7].pressed.emit()
	await _aspetta()
	controlla(s.scelto == "ossigeno" and s.in_scheda == "" and s._scorri.scroll_vertical == punto,
		"il primo tocco sceglie e non sposta la strada (%s)" % quanto)
	s._strada._bottoni[7].pressed.emit()
	await _aspetta()
	controlla(s.in_scheda == "ossigeno" and s._scorri_scheda.visible and not s._scorri.visible,
		"il secondo tocco apre la scheda (%s)" % quanto)
	controlla(s.indietro(), "dalla scheda il gesto indietro torna alla strada (R-GEN-354)")
	await _aspetta()
	controlla(s.in_scheda == "" and s.scelto == "ossigeno" and s._scorri.scroll_vertical == punto,
		"tornando la strada e nello stesso punto (%s): %d, era %d" % [quanto, s._scorri.scroll_vertical, punto])
	controlla(not s.indietro(), "sulla strada il gesto indietro non e della Tavola")
	s._apri.pressed.emit()
	await _aspetta()
	controlla(s.in_scheda == "ossigeno", "Apri la scheda apre la scheda")
	s.chiudi_la_scheda()
	# Un elemento di un capitolo non aperto non ha la scheda, nemmeno al secondo tocco.
	s._strada._bottoni[92].pressed.emit()
	s._strada._bottoni[92].pressed.emit()
	await _aspetta()
	controlla(s.scelto == "nettunio" and s.in_scheda == "" and s._apri.disabled,
		"il nettunio si sceglie e non ha la scheda (%s)" % quanto)
	s.apri_la_scheda("ossigeno")
	s.apri_la_scheda("nettunio")
	controlla(s.in_scheda == "" and s._scorri.visible, "chiesto un elemento senza scheda, quella di prima si chiude")
	# Un lampo chiesto a strada non ancora sul suo punto aspetta, e poi si fa.
	s.porta_su("ferro")
	p.elementi_accesi_di_recente.append("ferro")
	s.aggiorna()
	controlla(not p.elementi_accesi_di_recente.is_empty(), "il lampo aspetta che la strada sia sul suo punto (%s)" % quanto)
	await _aspetta()
	controlla(p.elementi_accesi_di_recente.is_empty(), "e si fa appena ci arriva (%s)" % quanto)
	# Arrivando da un'altra schermata su una scheda (mostra e poi apri_la_scheda), il lampo non va perso sotto di lei.
	p.elementi_accesi_di_recente.append("ferro")
	s.aggiorna()
	s.apri_la_scheda("ossigeno")
	await _aspetta()
	controlla(not p.elementi_accesi_di_recente.is_empty(), "il lampo non si consuma sotto la scheda (%s)" % quanto)
	s.chiudi_la_scheda()
	await _aspetta()
	controlla(p.elementi_accesi_di_recente.is_empty(), "e si fa tornando sulla strada (%s)" % quanto)
	# Una casella in coda che esce a Tavola aperta, senza che nessuno la segni: la Tavola se ne accorge da sola.
	p.album.mostrate_nella_run = DatiDegliAlbum.CASELLE_PER_RUN
	p.album.elemento_nuovo("sodio")
	s.aggiorna()
	controlla(not p.tavola_vista.has("sodio"), "in coda la casella non si vede ancora")
	p.album.mostrate_nella_run = 0
	p.album._svuota_la_coda()
	s.aggiorna()
	controlla(p.tavola_ultimo == "sodio", "uscita dalla coda a Tavola aperta, e l'ultimo cambiato (%s)" % quanto)
	s.free()


## L'immagine del nucleo in alto si disegna una volta sola (R-GEN-461), anche dopo che la Tavola e stata nascosta e
## rimostrata: un SubViewportContainer, a tornare visibile, rimette la sua finestra a disegnare a ogni fotogramma.
func _il_nucleo_resta_fermo(quanto: float) -> void:
	var p := Partita.new()
	var s := SchermataTavola.new(p)
	prove.root.add_child(s)
	s.torna_in_cima()
	await _aspetta()
	var immagine := s._nucleo.get_child(0).get_child(0) as ImmagineDellaVoce
	var ferme := [SubViewport.UPDATE_ONCE, SubViewport.UPDATE_DISABLED]
	controlla(immagine._finestra.render_target_update_mode in ferme, "il nucleo in alto e fermo (%s)" % quanto)
	s.visible = false
	await _aspetta()
	s.visible = true
	await _aspetta()
	controlla(immagine._finestra.render_target_update_mode in ferme,
		"e resta fermo tornando sulla Tavola (%s): %d" % [quanto, immagine._finestra.render_target_update_mode])
	s.apri_la_scheda("idrogeno")
	await _aspetta()
	s.chiudi_la_scheda()
	await _aspetta()
	controlla(immagine._finestra.render_target_update_mode in ferme, "e tornando dalla scheda (%s)" % quanto)
	s.free()


## Il dito che parte da una pietra: la strada scorre e la pietra non si sceglie (R-GEN-368). Il tocco e emulato con il
## mouse; lascia_scorrere nel gioco lo aggancia principale.gd a ogni nodo che entra nella scena.
func _lo_scorrimento_da_una_pietra(quanto: float) -> void:
	var emulato := Input.is_emulating_touch_from_mouse()
	Input.set_emulate_touch_from_mouse(true)
	var p := Partita.new()
	var s := SchermataTavola.new(p)
	_il_lascia_scorrere_del_gioco(true)
	prove.root.add_child(s)
	s.torna_in_cima()
	await _aspetta()
	var pietra: Button = s._strada._bottoni[11]
	var da := pietra.get_global_rect().get_center()
	await _trascina(da, da + Vector2(0, -300))
	controlla(s._scorri.scroll_vertical > 100 and s.scelto == "idrogeno" and s.in_scheda == "",
		"trascinando da una pietra la strada scorre e la pietra non si sceglie (%s): scorsa %d, scelto %s"
		% [quanto, s._scorri.scroll_vertical, s.scelto])
	# Lasciata, la lista scorre ancora da sola: si aspetta che si fermi, e si torna in cima, dove la pietra si vede.
	# La corsa avanza con la fisica: senza finestra tre fotogrammi possono passare senza un suo passo.
	var fermo := -1
	while fermo != s._scorri.scroll_vertical:
		fermo = s._scorri.scroll_vertical
		for i in 2:
			await prove.physics_frame
		await _aspetta()
	s._scorri.scroll_vertical = 0
	await _aspetta()
	# Un tocco senza trascinamento invece la sceglie.
	da = pietra.get_global_rect().get_center()
	await _trascina(da, da)
	controlla(s.scelto == "magnesio", "un tocco senza trascinamento sceglie la pietra (%s): %s" % [quanto, s.scelto])
	s.free()
	_il_lascia_scorrere_del_gioco(false)
	Input.set_emulate_touch_from_mouse(emulato)


## Aggancia lascia_scorrere a ogni nodo che entra nella scena, come fa principale.gd, o lo stacca.
func _il_lascia_scorrere_del_gioco(acceso: bool) -> void:
	var albero: SceneTree = prove
	if acceso:
		albero.node_added.connect(Stile.lascia_scorrere)
	else:
		albero.node_added.disconnect(Stile.lascia_scorrere)


## Preme in "da", muove il dito in quattro passi fino ad "a" e lascia, con un fotogramma tra un pezzo e l'altro.
func _trascina(da: Vector2, a: Vector2) -> void:
	_bottone_del_mouse(da, true)
	await prove.process_frame
	var prima := da
	for i in range(1, 5):
		var qui := da.lerp(a, i / 4.0)
		if qui != prima:
			var m := InputEventMouseMotion.new()
			m.position = qui
			m.global_position = qui
			m.relative = qui - prima
			m.screen_relative = m.relative
			m.button_mask = MOUSE_BUTTON_MASK_LEFT
			prove.root.push_input(m, true)
			await prove.process_frame
		prima = qui
	_bottone_del_mouse(a, false)
	await _aspetta()


func _bottone_del_mouse(dove: Vector2, giu: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = giu
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if giu else 0
	e.position = dove
	e.global_position = dove
	prove.root.push_input(e, true)


func _i_bersagli_e_la_parte_in_alto(quanto: float) -> void:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	var s := SchermataTavola.new(p)
	prove.root.add_child(s)
	s.torna_in_cima()
	await _aspetta()
	# La finestra ha davvero la misura del telefono: senza, "al 130 per cento" non provava niente.
	var larga := 720.0 / quanto
	controlla(absf(s.size.x - larga) < 1.0, "la Tavola e larga come sul telefono (%s): %d, non %d" % [quanto, s.size.x, larga])
	var piccoli := 0
	for b: Button in s._strada._bottoni:
		if b.size.x < Stile.MISURA_DEL_TOCCO or b.size.y < Stile.MISURA_DEL_TOCCO:
			piccoli += 1
	controlla(piccoli == 0, "ogni pietra ha un bersaglio di almeno 80 punti (%s): %d piccoli" % [quanto, piccoli])
	# Sotto il soprannome "Apri la scheda" resta alla stessa distanza, con la barra e senza, con la scritta su una riga.
	s.scelto = "idrogeno"
	s.aggiorna()
	await _aspetta()
	var con_la_barra := s._apri.global_position.y - s._riga.global_position.y
	s.scelto = "ossigeno"
	s.aggiorna()
	await _aspetta()
	var senza := s._apri.global_position.y - s._riga.global_position.y
	controlla(absf(senza - con_la_barra) <= 3.0,
		"Apri la scheda non salta da una pietra all'altra (%s): %d e %d" % [quanto, con_la_barra, senza])
	# La scritta del ferro non copre la strada che scende dal 25 al 26, ne le pietre sopra e sotto.
	var ferro: Control = s._strada._ferro
	var largo := s._strada.size.x
	var lato_della_strada := StradaDellaTavola.posizione(24, largo).x - Stile.SPESSORE_DELLA_STRADA / 2.0
	controlla(ferro.position.x + ferro.size.x <= lato_della_strada,
		"la scritta del ferro finisce prima della strada (%s): %d, strada a %d"
		% [quanto, ferro.position.x + ferro.size.x, lato_della_strada])
	var sopra := 0.0
	var sotto := INF
	for i in Stile.PIETRE_PER_RIGA:
		sopra = maxf(sopra, StradaDellaTavola.posizione(20 + i, largo).y + Stile.DISCESA_DELLA_BARRA
			+ Stile.BARRA_DELLA_PIETRA.y)
		sotto = minf(sotto, StradaDellaTavola.posizione(25 + i, largo).y - Stile.RAGGIO_DELL_ANELLO)
	controlla(ferro.position.y >= sopra and ferro.position.y + ferro.size.y <= sotto,
		"e sta tra le due righe di pietre (%s): da %d a %d, tra %d e %d"
		% [quanto, ferro.position.y, ferro.position.y + ferro.size.y, sopra, sotto])
	# La parte in alto non cambia altezza, con la scritta piu lunga di ogni elemento, arrivato o no: "capitolo-2" ha
	# il nodo del sodio comprato, la riga piu lunga.
	var alte := []
	for quale in ["", "capitolo-2", "piena"]:
		if quale != "":
			OpzioniDiProva._riempi_la_tavola(p, quale)
		for c in Tavola.D.FILA:
			s.scelto = c["elemento"]
			s.aggiorna()
			await prove.process_frame
			if s._in_alto.size.y > Stile.ALTEZZA_IN_ALTO_NELLA_TAVOLA + 0.5:
				alte.append("%s %d" % [c["elemento"], s._in_alto.size.y])
	controlla(alte.is_empty(), "la parte in alto ha sempre la stessa altezza (%s): %s" % [quanto, alte.slice(0, 8)])
	s.free()


func _capitolo_di(elemento: String) -> int:
	for c in Tavola.D.FILA:
		if c["elemento"] == elemento:
			return c["capitolo"]
	return 0

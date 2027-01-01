extends "res://prove/base_delle_prove.gd"
## Le prove degli acquisti e dei numeri della Run a due viste (prompt 139, tappa 3): la camera che scende oltre gli
## strati, il cuore tenuto premuto, l'ultima vista nel salvataggio, la barra di quanto la stella e fatta con il suo elemento, gli
## acquisti pronti, i glifi a facce e le due viste dentro l'interfaccia vera.


func _accesa() -> Partita:
	var p := Partita.new()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	return p


## L'interfaccia vera con la stella in 3D, in una finestra stretta come il telefono.
func _interfaccia(p: Partita, finestre: Finestre) -> Interfaccia:
	var ui := Interfaccia.new(p, finestre)
	ui.camera_della_run = CameraDellaStella.new()
	prove.root.add_child(ui)
	prove.root.add_child(finestre)
	return ui


func _dito(punto: Vector2, premuto: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = premuto
	e.position = punto
	return e


func prova_della_rotella() -> void:
	var c := CameraDellaStella.new()
	c.rotella(true)
	c.avanza(1.0)
	controlla(c.posizione == 1.0, "la rotella in giu porta agli acquisti")
	c.rotella(false)
	c.avanza(1.0)
	controlla(c.posizione == 0.0, "la rotella in su torna alla stella")
	c.salta(1)
	controlla(c.posizione == 1.0 and c.destinazione == 1.0 and not c.si_muove(), "salta agli acquisti senza muoversi")


func prova_del_cuore_a_schermo() -> void:
	for strati in [1, 6]:
		var lontano := CameraDellaStella.cuore_a_schermo(0.0, strati)
		controlla(lontano[0].distance_to(CameraDellaStella.posto_del_cuore(0.0, strati)) < 0.01 and lontano[1] > 0.0,
			"nella vista stella il cuore sta al suo posto")
		var base_: Vector2 = CameraDellaStella.proietta(Vector3(0, 0, -strati * CameraDellaStella.PASSO),
			CameraDellaStella.parametri(0.0))["punto"]
		controlla(absf(CameraDellaStella.posto_del_cuore(0.0, strati).x - base_.x) < 0.01,
			"il posto del cuore sta al centro di come si vede la cupola, non sulla sua cima")
		var vicino := CameraDellaStella.cuore_a_schermo(1.0, strati)
		controlla(vicino[1] > lontano[1] and vicino[0].x < lontano[0].x,
			"negli acquisti il cuore e piu grande e piu a sinistra")


func prova_del_cuore_tenuto_premuto() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	# Anche con il nodo del calore il cuore non scalda: scalda solo lo swipe sul bordo (R-COS-2161).
	p.albero.livelli["tocco_calore"] = 1
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	ui.aggiorna()
	var su := ui.punto_del_disegno()
	var cuore: Vector2 = CameraDellaStella.cuore_a_schermo(0.0, 1)[0] * su

	ui._gesto_sulla_stella(_dito(cuore, true))
	controlla(not ui.stella_premuta, "sul cuore il dito tenuto non ripete il tocco")
	ui.conta_il_cuore(0.2)
	ui._gesto_sulla_stella(_dito(cuore, false))
	controlla(p.tocco.calore == 0.0 and p.numero_run == 1 and not finestre.aperta(),
		"un tocco breve sul cuore non scalda e non porta alla fine")

	ui._gesto_sulla_stella(_dito(cuore, true))
	ui.conta_il_cuore(0.6)
	controlla(vicini(ui.quanto_tenuto_sul_cuore(), 0.6), "l'anello segue il dito tenuto")
	ui._gesto_sulla_stella(_dito(cuore, false))
	controlla(not finestre.aperta() and ui.quanto_tenuto_sul_cuore() == 0.0, "lasciato a meta non succede niente")

	ui._gesto_sulla_stella(_dito(cuore, true))
	ui.conta_il_cuore(1.1)
	controlla(finestre.aperta() and p.numero_run == 1, "prima del cuore pieno si apre la conferma (R-COS-1974)")
	ui._gesto_sulla_stella(_dito(cuore, false))
	finestre.chiudi_tutte()

	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita() * 2.0)
	p.avviso = true
	# Il dito sul cuore e l'app messa da parte: il secondo non va avanti.
	ui._gesto_sulla_stella(_dito(cuore, true))
	ui.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	ui.conta_il_cuore(1.1)
	controlla(p.numero_run == 1, "messa da parte l'app, il cuore non resta premuto")
	ui._gesto_sulla_stella(_dito(cuore, true))
	ui.conta_il_cuore(1.1)
	controlla(p.numero_run == 2, "con il cuore pieno un secondo porta alla fine della stella (R-COS-2224)")
	finestre.chiudi_tutte()
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


func prova_delle_due_viste() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	p.compra(0, 1)
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	ui.aggiorna()
	await prove.process_frame
	var run: RunADueViste = ui._la_run
	controlla(run.stella.visible and run.stella.acquisti.visible and not run.strati.visible,
		"si comincia dalla vista stella")
	controlla(run.strati.righe.keys() == [0, 1], "le righe sono l'accrescimento e la prima fusione: %s" %
		str(run.strati.righe.keys()))
	run.stella.acquisti.pressed.emit()
	controlla(ui.camera_della_run.destinazione == 1.0, "il bottone Acquisti porta agli acquisti (R-COS-2394)")
	ui.camera_della_run.avanza(1.0)
	await prove.process_frame
	await prove.process_frame
	controlla(run.strati.visible and not run.stella.visible, "agli strati si vede la loro vista")
	controlla(p.vista_della_run == 1 and p.gesto_insegnato, "la partita ricorda la vista, e il gesto e imparato")
	# Il filo di ogni riga parte dal suo strato (R-COS-2382) e arriva alla sua pietra, uno sotto l'altro.
	var su := ui.punto_del_disegno()
	controlla(run.strati._capi.size() == 2 and run.strati._capi[0][1] < run.strati._capi[1][1],
		"le righe stanno una sotto l'altra: %s" % [run.strati._capi])
	for i in 2:
		controlla(run.strati._capi[i][0].distance_to(CameraDellaStella.punto_della_riga(i, 1) * su) < 0.01,
			"il filo della riga %d parte dal suo strato" % i)
	p.avanza(600.0)
	ui.aggiorna()
	var prima: int = p.livelli[0]
	var compra: Button = run.strati.righe[0]["bottone"]
	controlla(not compra.disabled, "con l'idrogeno messo da parte l'accrescimento si compra")
	compra.pressed.emit()
	controlla(p.livelli[0] == prima + 1, "il bottone compra un livello")

	run.intestazione.elementi.pressed.emit()
	controlla(ui.finestre.aperta() and ui._scheda is ElencoDegliElementi, "il bottone in testa apre l'elenco (R-COS-2426)")
	ui.finestre.chiudi()
	ui.camera_della_run.salta(0)
	await prove.process_frame
	await prove.process_frame
	controlla(not run.stella.scorte.visible, "nella vista stella le scorte non ci sono: stanno accanto agli strati (R-COS-2426)")
	controlla(not ui.indietro(), "e poi non ha altro da chiudere")

	# Su uno schermo basso le righe si stringono, e restano tutte sopra la barra.
	finestra.size = Vector2i(720, 900)
	ui.camera_della_run.salta(1)
	for i in 4:
		await prove.process_frame
	var fondo: float = run.barra.global_position.y
	for k in run.strati.righe:
		var r: Rect2 = run.strati.righe[k]["riga"].get_global_rect()
		controlla(r.position.y >= 0.0 and r.end.y <= fondo + 1.0, "su uno schermo basso la riga %d ci sta: %s, la barra a %d" % [k, r, fondo])
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


func prova_della_vista_nel_salvataggio() -> void:
	var p := _accesa()
	controlla(p.vista_della_run == 0 and not p.gesto_insegnato, "una partita nuova parte dalla stella, senza gesto")
	p.ricorda_la_vista(0.0)
	controlla(not p.gesto_insegnato, "restare sulla stella non insegna il gesto")
	p.ricorda_la_vista(1.0)
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true)))
	controlla(riletta.vista_della_run == 1 and riletta.gesto_insegnato, "vista e gesto restano nel salvataggio")
	# Un salvataggio di prima non ha le due chiavi: con almeno un reset il gesto conta come insegnato.
	for run in [1, 3]:
		var d: Dictionary = p.a_dizionario()
		d.erase("vista_della_run")
		d.erase("gesto_insegnato")
		d["numero_run"] = run
		var vecchia := Partita.da_dizionario(JSON.parse_string(JSON.stringify(d, "", false, true)))
		controlla(vecchia.vista_della_run == 0 and vecchia.gesto_insegnato == (run > 1),
			"salvataggio di prima alla run %d: gesto insegnato %s" % [run, vecchia.gesto_insegnato])
		controlla(vecchia.livelli == p.livelli, "e si apre senza perdere niente")
	p.fai_reset()
	controlla(p.vista_della_run == 0 and p.gesto_insegnato, "una run nuova riparte dalla stella (R-COS-1977)")


## All'avviso di fine vita la cattura lenta dell'intermedia e accesa a livello 0 e non produce ancora niente: la sua
## riga si scrive lo stesso, e il bottone compra il primo livello. La stella e senza il nodo Rotazione, che
## comprerebbe la cattura lenta da solo.
func prova_della_cattura_lenta_negli_strati() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := Partita.new()
	p.classe = Classi.INTERMEDIA
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	# La riga della cattura lenta c'e gia prima dell'avviso, spenta, come in una run vera.
	p.livelli[2] = 20
	ui.aggiorna()
	var run: RunADueViste = ui._la_run
	var k := Partita.CL.INDICE
	var compra: Button = run.strati.righe[k]["bottone"]
	controlla(compra.disabled, "prima dell'avviso la cattura lenta non si compra")
	p.prodotto["carbonio"] = NumeroGrande.da(10050.0)
	p.avanza(0.0001)
	ui.aggiorna()
	await prove.process_frame
	# Il carbonio che paga e quello prodotto dopo l'avviso (R-COS-216).
	p.prodotto["carbonio"] = NumeroGrande.da(20000.0)
	ui.aggiorna()
	controlla(p.generatore_acceso(k) and p.livelli[k] == 0, "dopo l'avviso la cattura lenta e accesa a livello 0")
	controlla(not compra.disabled, "con il carbonio dopo l'avviso la cattura lenta si compra dagli strati")
	var prodotto: TestoConTasselli = run.strati.righe[k]["prodotto"]
	controlla(prodotto.text == "", "la riga non dice piu che si apre all'avviso: %s" % prodotto.text)
	compra.pressed.emit()
	controlla(p.livelli[k] == 1, "il bottone compra il primo livello della cattura lenta")
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


## La barra dice l'elemento dell'avviso di quella stella, non sempre il ferro (R-COS-1630).
func prova_del_testo_della_barra() -> void:
	for classe in Classi.ORDINE:
		var p := _accesa()
		p.classe = classe
		controlla(TestoDelCuore.percento(p).ends_with("%"), "%s: prima dell'avviso la percentuale" % classe)
		p.avviso = true
		_controlla_il_testo(p, classe)
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	for stadio in [1, 2, 3, 4]:
		_gioca_fino_all_avviso(p)
		_controlla_il_testo(p, "prima stella %d" % stadio)
		p.fai_reset()


func _controlla_il_testo(p: Partita, chi: String) -> void:
	controlla(TestoDelCuore.percento(p) == "100%" and TestoDelCuore.quota(p) == 1.0
		and TestoDelCuore.premio(p).begins_with("+"), "%s: all'avviso il cuore e pieno e dice quanto si guadagna" % chi)
	if Classi.finale(p.classe) == Classi.CATTURA_LENTA:
		return
	var elemento := p.prodotto_di_fine_vita()
	controlla(TestoDelCuore.avviso(p).contains(Nomi.elemento(elemento)),
		"%s: l'avviso nomina %s: %s" % [chi, elemento, TestoDelCuore.avviso(p)])
	if elemento != "ferro":
		controlla(not TestoDelCuore.avviso(p).contains(Nomi.elemento("ferro")),
			"%s: e non parla del ferro" % chi)


## Una riga che nasce mentre il dito trascina da un'altra riga non lascia la camera ad aspettare il dito. Sotto, il Disco
## con tanta polvere non finisce sopra Acquisti.
func prova_della_camera_e_della_fila_che_cambiano() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	var strati: VistaStrati = ui._la_run.strati
	strati.aggiorna()
	ui.camera_della_run.premi(900.0)
	ui.camera_della_run.muovi(870.0)
	strati._rifai_le_righe(strati._ordine)
	ui.camera_della_run.muovi(400.0)
	ui.camera_della_run.lascia()
	controlla(ui.camera_della_run.destinazione == 1.0, "uno strato nuovo non ferma il dito partito dalla stella")
	ui.camera_della_run.salta(1)
	for pezzo: String in ["riga", "bottone"]:
		ui._bottone_del_dito = strati.righe[0][pezzo]
		ui.camera_della_run.premi(500.0)
		strati._rifai_le_righe(strati._ordine)
		controlla(not ui.camera_della_run.dito_giu(), "tolta la riga sotto il dito (%s), la camera non lo aspetta piu" % pezzo)
	var fila: VistaStella = ui._la_run.stella
	fila.acquisti.visible = true
	fila.acquisti.text = VistaStella.scritta_degli_acquisti(6)
	fila.disco.visible = true
	fila.disco.text = "Disco · 999.999"
	fila._disponi_la_fila()
	controlla(fila.acquisti.get_rect().end.x < fila.disco.position.x,
		"Acquisti finisce a %.0f, il Disco comincia a %.0f" % [fila.acquisti.get_rect().end.x, fila.disco.position.x])
	controlla(fila.acquisti.position.x > fila._banco.get_rect().end.x, "e Acquisti non finisce sopra il Banco")
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


func prova_degli_acquisti_pronti() -> void:
	var p := _accesa()
	p.compra(0, 1)
	while StratiDellaRun.acquisti_pronti(p) > 0:
		for k in p.generatori():
			p.compra(k, 1)
	controlla(StratiDellaRun.acquisti_pronti(p) == 0, "comprato tutto quello che si puo, nessun acquisto e pronto")
	p.avanza(3600.0)
	var pronti: int = p.generatori().filter(func(k): return StratiDellaRun.visibile(p, k) and p.puo_comprare(k, 1)).size()
	controlla(pronti > 0 and StratiDellaRun.acquisti_pronti(p) == pronti,
		"dopo un'ora gli acquisti pronti sono %d" % StratiDellaRun.acquisti_pronti(p))
	controlla(VistaStella.scritta_degli_acquisti(0) == "Acquisti" and VistaStella.scritta_degli_acquisti(3) == "Acquisti 3",
		"il bottone dice quanti acquisti sono pronti (R-COS-2394)")


## Mette un evento a schermo a quel punto della sua comparsa, con quella variante.
func _metti_l_evento(p: Partita, nome: String, avanzamento: float, variante: float) -> void:
	var s: Dictionary = p.eventi.stato[nome]
	s["visibile"] = true
	s["durata"] = 1.0
	s["trascorso"] = avanzamento
	s["variante"] = variante


## Il punto da toccare di ogni evento, in pixel dello schermo, nella vista di adesso: dentro lo schermo e non sotto un
## bottone della Run.
func _controlla_i_bersagli(ui: Interfaccia, chi: String) -> void:
	var eventi := ui.eventi_a_schermo
	var bottoni: Array = []
	for b in ui._la_run.find_children("*", "BaseButton", true, false):
		if (b as Control).is_visible_in_tree():
			bottoni.append(b)
	var dentro := Rect2(Vector2.ZERO, ui.get_viewport().get_visible_rect().size - Vector2(0.0, Barra.ALTEZZA)).grow(-20.0)
	var fuori: Array = []
	var coperti: Array = []
	for nome in Eventi.NOMI:
		# La Collisione sta sul disco, che c'e solo con il disco.
		if nome == "Collisione nel disco di detriti" and not ui.partita.disco.attivo:
			continue
		var avanzamenti := [0.5]
		if nome == "Grumo di gas in caduta":
			# Il Grumo entra da fuori (R-COS-741): si guarda quando e arrivato nella scena.
			avanzamenti = [0.8, 0.95]
		elif nome == "Raggio cosmico":
			avanzamenti = [0.25, 0.5, 0.75]
		for v in [0.05, 0.3, 0.55, 0.8, 0.95]:
			for a in avanzamenti:
				_metti_l_evento(ui.partita, nome, a, v)
				var punto: Vector2 = eventi._posizione(nome) + eventi.position
				if not dentro.has_point(punto):
					fuori.append("%s v%.2f a%.2f %s" % [nome, v, a, punto])
				for b in bottoni:
					if (b as Control).get_global_rect().grow(24.0).has_point(punto):
						coperti.append("%s v%.2f a%.2f %s sotto %s" % [nome, v, a, punto, (b as Control).get_global_rect()])
		ui.partita.eventi.stato[nome]["visibile"] = false
	controlla(fuori.is_empty(), "%s: bersagli dentro lo schermo: %s" % [chi, str(fuori.slice(0, 4))])
	controlla(coperti.is_empty(), "%s: nessun bersaglio sotto un bottone (%d): %s" %
		[chi, coperti.size(), str(coperti.slice(0, 4))])


func prova_dei_bersagli_degli_eventi() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	for scena in ["uno strato", "tutti gli strati", "compagno", "disco"]:
		var tutti_gli_strati: bool = scena == "tutti gli strati"
		var p := _accesa()
		p.classe = Classi.MASSICCIA
		if scena == "compagno":
			p.capitolo_aperto = 3
			p.compagno.resto = Compagno.STELLA_DI_NEUTRONI
		elif scena == "disco":
			p.disco.attivo = true
		if tutti_gli_strati:
			for elemento in AlberoDegliElementi.ACCENDE:
				p.albero.livelli[AlberoDegliElementi.nodo_dell_elemento(elemento)] = 1
			for k in p.generatori():
				p.livelli[k] = 1
		var finestre := Finestre.new()
		var ui := _interfaccia(p, finestre)
		await prove.process_frame
		ui.aggiorna()
		await prove.process_frame
		await prove.process_frame
		var strati: int = StratiDellaRun.stato(p)["strati"].size()
		controlla(strati >= (5 if tutti_gli_strati else 1), "la prova ha %d strati" % strati)
		var lontana := CameraDellaStella.centro_e_raggio(0.0, strati)
		var stretta: bool = scena in ["compagno", "disco"]
		controlla(vicini(lontana[1], CameraDellaStella.RAGGIO_STRETTO if stretta
			else CameraDellaStella.RAGGIO_DELLA_SFERA_A_SCHERMO) and vicini(lontana[0].x,
			CameraDellaStella.X_CON_IL_COMPAGNO if scena == "compagno" else 360.0),
			"%s: la stella vista da lontano sta a %s (R-COS-1985)" % [scena, lontana])
		if scena == "compagno":
			controlla(p.quota_del_compagno() > 0.0, "la prova ha il compagno")
			var compagno: Vector2 = ui.compagno_a_schermo.posizione() + ui.compagno_a_schermo.position
			controlla(compagno.x < 720.0 - 60.0, "il compagno sta nello schermo: %s" % compagno)
			_controlla_i_disegni_del_compagno(ui.compagno_a_schermo, 60)
			RisparmioEnergetico.accese.append(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
			_controlla_i_disegni_del_compagno(ui.compagno_a_schermo, 15)
			RisparmioEnergetico.accese.erase(RisparmioEnergetico.ANIMAZIONI_RIDOTTE)
		_controlla_i_bersagli(ui, "%s, vista stella" % scena)
		ui.camera_della_run.salta(1)
		await prove.process_frame
		await prove.process_frame
		_controlla_i_bersagli(ui, "%s, vista strati" % scena)
		if scena == "compagno":
			controlla(ui.compagno_a_schermo.self_modulate.a == 0.0, "negli strati il compagno non si vede")
			_controlla_i_disegni_del_compagno(ui.compagno_a_schermo, 0)
		var eventi := ui.eventi_a_schermo
		_metti_l_evento(p, "Berillio-8", 0.5, 0.3)
		var negli_strati: Vector2 = eventi._posizione("Berillio-8")
		controlla(negli_strati.is_equal_approx(eventi.cuore_in_fondo) and negli_strati.x > 0.0,
			"negli acquisti il Berillio-8 sta nel cuore, nello schermo (R-COS-2400)")
		# A meta del movimento l'evento sta tra i due posti, e ci si puo toccare.
		ui.camera_della_run.salta(0)
		await prove.process_frame
		await prove.process_frame
		var alla_stella: Vector2 = eventi._posizione("Berillio-8")
		ui.camera_della_run.posizione = 0.5
		await prove.process_frame
		var a_meta: Vector2 = eventi._posizione("Berillio-8")
		controlla(a_meta.x < alla_stella.x and a_meta.x > negli_strati.x, "l'evento segue la camera (R-COS-2400)")
		await prove.process_frame
		controlla(eventi._has_point(a_meta), "e a meta strada resta toccabile")
		ui.queue_free()
		finestre.queue_free()
		await prove.process_frame
	CameraDellaStella.misura_la_stella(false, false)
	finestra.size = misura


## Nella run del Sole il foglio del disco resta sempre aperto (R-COS-2428): le scorte e il Banco stanno sopra di lui
## (R-COS-2426, R-COS-2394), la scena finisce sopra di loro, e l'elenco degli elementi si apre senza muovere niente.
func prova_della_run_del_sole_con_la_fila_sopra_il_foglio() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := Partita.new()
	for capitolo in [3, 4, 5, 6]:
		p.apri_il_capitolo(capitolo)
	p.banco.kilonove_totali = 1
	p.e_la_run_del_sole = true
	p.classe_prima_del_sole = p.classe
	p.classe = Classi.INTERMEDIA
	p._nuova_run()
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	ui.aggiorna()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	var run: RunADueViste = ui._la_run
	var banco: Button = run.stella._banco
	controlla(p.fase == Partita.Fase.ACCESA and run.foglio.visible, "il foglio del Sole e aperto")
	_controlla_la_fila_del_sole(ui, "appena accesa")

	# Il foglio che si riapre con la stessa misura non manda nessun segnale di cambio: la fila deve salire lo stesso.
	p.e_la_run_del_sole = false
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	p.e_la_run_del_sole = true
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	_controlla_la_fila_del_sole(ui, "riaperto il foglio")

	var prima := banco.get_global_rect()
	run.stella.apri_elenco.emit()
	ui.aggiorna()
	await prove.process_frame
	controlla(ui._scheda is ElencoDegliElementi and run.foglio.visible, "le scorte aprono l'elenco, sopra il foglio del Sole")
	controlla(banco.get_global_rect() == prima, "e con l'elenco il Banco non si muove: %s, %s" % [prima,
		banco.get_global_rect()])
	# La finestra che si allunga con l'elenco aperto: la fila scende con il fondo.
	finestra.size = Vector2i(720, 1800)
	for i in 4:
		await prove.process_frame
	controlla(vicini(banco.get_global_rect().end.y, prima.end.y + 200.0), "con la finestra piu alta il Banco scende: %s, da %s" %
		[banco.get_global_rect(), prima])
	finestra.size = Vector2i(720, 1600)
	for i in 4:
		await prove.process_frame
	finestre.chiudi()
	controlla(not ui.indietro(), "che non si chiude")

	# Il foglio si allunga con l'avviso e il bottone che chiude la run: la fila sale con lui.
	var sole: RunDelSole = p.run_del_sole
	sole.polvere_prodotta[RunDelSole.FREDDA] += 1.0e10
	sole.compra(RunDelSole.FREDDA, 125)
	p.avanza(500.0)
	sole.polvere_prodotta[RunDelSole.CALDA] += 1.0e10
	sole.compra(RunDelSole.CALDA, 125)
	p.avanza(500.0)
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	controlla(sole.completata(), "il Sistema Solare e completo")
	_controlla_la_fila_del_sole(ui, "a Sistema Solare completo")
	_controlla_l_avviso_del_sole(ui)
	# Con il foglio alto e il testo grande la scena e bassa: il disco del Sole ci sta anche in altezza.
	for scena in [Vector2(720.0, 1000.0), Vector2(480.0, 140.0)]:
		var rx := DiscoNellaScena.semiasse_del_sole(scena, 20.0)
		controlla(rx <= scena.x * 0.47 and rx * DiscoNellaScena.SCHIACCIATO_NEL_SOLE <= scena.y * 0.5 + 0.01,
			"nella scena %s il disco del Sole ci sta: semiasse %s" % [scena, rx])
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


## A run completata: con tutti i corpi c'e il bottone che chiude la run; se ne mancano, l'avviso li conta e il bottone
## non c'e (R-COS-612).
func _controlla_l_avviso_del_sole(ui: Interfaccia) -> void:
	var foglio: FoglioDelSole = ui._la_run.foglio
	controlla(foglio._chiudi_la_run.is_visible_in_tree(), "con tutti i corpi c'e il bottone che chiude la run")
	var fatti: Dictionary = ui.partita.run_del_sole.fatti
	var prima := fatti.duplicate()
	var fila: Array = RunDelSole.FILA[RunDelSole.FREDDA]
	fatti.erase(fila[-1][0])
	ui.aggiorna()
	controlla(foglio._avviso.is_visible_in_tree() and "manca un corpo" in foglio._avviso.text and not foglio._chiudi_la_run.visible,
		"senza l'ultimo corpo l'avviso lo dice e il bottone non c'e: %s" % foglio._avviso.text)
	fatti.erase(fila[-2][0])
	ui.aggiorna()
	controlla("mancano 2 corpi" in foglio._avviso.text, "senza gli ultimi due l'avviso li conta: %s" % foglio._avviso.text)
	ui.partita.run_del_sole.fatti = prima
	ui.aggiorna()


func _controlla_la_fila_del_sole(ui: Interfaccia, chi: String) -> void:
	var run: RunADueViste = ui._la_run
	var foglio := run.foglio.get_global_rect()
	var scena := ui.eventi_a_schermo.get_global_rect()
	for pezzo in [run.stella._banco, run.stella.scorte]:
		var riquadro: Rect2 = pezzo.get_global_rect()
		controlla(pezzo.is_visible_in_tree() and riquadro.end.y <= foglio.position.y and riquadro.position.y > 0.0,
			"%s: %s sta sopra il foglio, che comincia a %s" % [chi, riquadro, foglio.position.y])
		controlla(scena.end.y <= riquadro.position.y, "%s: la scena finisce a %s, sopra %s" % [chi, scena.end.y, riquadro])


## La partita con la stella di quella classe accesa, i generatori comprati e l'albero pieno: all'avviso se "piena".
func _con_la_stella(classe: String, piena: bool, compagno: bool) -> Partita:
	var p := _accesa()
	# La prima stella e gia una delle prime: le altre classi vogliono l'albero, che qui e pieno.
	if classe != Classi.PRIME_STELLE:
		for nodo in Albero.NODI_DELL_ALBERO:
			p.albero.livelli[nodo["id"]] = 1
	p.classe = classe
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	for k in p.generatori():
		p.livelli[k] = 1
	if compagno:
		p.compagno.resto = Compagno.STELLA_DI_NEUTRONI
		p.disco.attivo = true
	if piena:
		p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita())
		p.avviso = true
	return p


## Le scritte della barra si leggono: dentro lo schermo, sopra la barra in basso, una non sull'altra, mai piu piccole
## del minimo, e nella vista stella sotto la stella. Nel cuore non c'e nessuna scritta (R-COS-2257).
func _controlla_la_barra(ui: Interfaccia, chi: String) -> void:
	var run: RunADueViste = ui._la_run
	var barra := run.barra
	var scritte: Array = [barra.frase, barra.percento, barra.premio, barra.poi].filter(func(t): return t.visible and t.text != "")
	controlla(scritte.size() >= 3, "%s: la barra dice quanto, che cosa succede e quanto da: %d scritte" % [chi, scritte.size()])
	var schermo := Rect2(Vector2.ZERO, ui.get_viewport().get_visible_rect().size - Vector2(0.0, Barra.ALTEZZA))
	var male: Array = []
	for i in scritte.size():
		var t: TestoConTasselli = scritte[i]
		var r := t.get_global_rect()
		if not t.is_visible_in_tree() or t.text == "" or not schermo.encloses(r.grow(-1.0)):
			male.append("%s fuori %s" % [t.text, r])
		if t.get_theme_font_size("font_size") < Stile.CARATTERE_MINIMO:
			male.append("%s piccola" % t.text)
		if r.size.y + 1.0 < t.get_combined_minimum_size().y:
			male.append("%s tagliata" % t.text)
		for altra: TestoConTasselli in scritte.slice(i + 1):
			if r.grow(-2.0).intersects(altra.get_global_rect().grow(-2.0)):
				male.append("%s sopra %s" % [t.text, altra.text])
	controlla(male.is_empty(), "%s: le scritte della barra si leggono: %s" % [chi, male])
	var altre := run.strati.find_children("*", "", true, false) + run.stella.find_children("*", "", true, false)
	controlla(altre.filter(func(n): return n is TestoConTasselli and n.text.contains("%")).is_empty(),
		"%s: la percentuale sta solo nella barra" % chi)


func prova_della_barra_sotto_la_stella() -> void:
	var finestra: Window = prove.root
	var misura_di_prima := finestra.size
	for misura: Vector2i in [Vector2i(720, 1600), Vector2i(720, 1280)]:
		finestra.size = misura
		for classe in [Classi.MASSICCIA, Classi.INTERMEDIA, Classi.PRIME_STELLE]:
			var p := _con_la_stella(classe, false, false)
			var finestre := Finestre.new()
			var ui := _interfaccia(p, finestre)
			await prove.process_frame
			for piena in [false, true]:
				if piena:
					p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(p.soglia_di_fine_vita())
					p.avviso = true
				for vista in [0, 1]:
					ui.camera_della_run.salta(vista)
					ui.aggiorna()
					for i in 4:
						await prove.process_frame
					var chi := "%s %s %s vista %d" % [misura, classe, "piena" if piena else "piccola", vista]
					_controlla_la_barra(ui, chi)
					var run: RunADueViste = ui._la_run
					if vista == 0:
						var strati: int = StratiDellaRun.stato(p)["strati"].size()
						var cuore: Array = CameraDellaStella.cuore_a_schermo(0.0, strati)
						controlla(run.cima_della_barra > (cuore[0].y + cuore[1]) * ui.punto_del_disegno(),
							"%s: la barra sta sotto il cuore" % chi)
						controlla(run.stella.acquisti.get_global_rect().end.y <= run.barra.get_global_rect().position.y,
							"%s: e sotto la fila" % chi)
					controlla(ui.eventi_a_schermo.fondo_delle_scritte + ui.eventi_a_schermo.global_position.y
						<= run.barra.get_global_rect().position.y + 1.0, "%s: le scritte che salgono stanno sopra" % chi)
			ui.queue_free()
			finestre.queue_free()
			await prove.process_frame
	finestra.size = misura_di_prima


## L'anello del cuore tenuto premuto si vede fuori dal dito e dall'arco, anche con il cuore piccolo (R-COS-2224).
func prova_dell_anello() -> void:
	controlla(RunADueViste.raggio_dell_anello(20.0, 720.0) == RunADueViste.RAGGIO_MINIMO_DELL_ANELLO,
		"con il cuore piccolo l'anello ha il suo raggio minimo")
	controlla(RunADueViste.raggio_dell_anello(90.0, 720.0) > 90.0 + ToccoASchermo.SPESSORE_DELL_ARCO * 1.5,
		"sta fuori dall'arco del calore")
	controlla(RunADueViste.raggio_dell_anello(900.0, 720.0) == 216.0, "negli strati sta nello schermo")


## Quante volte il compagno chiede di ridisegnarsi in un secondo a 60 fotogrammi (R-COS-2431): dopo ogni richiesta il suo
## conto dei secondi riparte da zero.
func _controlla_i_disegni_del_compagno(compagno: CompagnoASchermo, attesi: int) -> void:
	compagno._process(1.0)
	var disegni := 0
	for i in 60:
		compagno._process(1.0 / 60.0)
		disegni += int(compagno._dal_fotogramma == 0.0)
	controlla(absi(disegni - attesi) <= 3, "il compagno si ridisegna %d volte in un secondo, attese %d" % [disegni, attesi])


## Il disco sta fermo mentre la stella si gonfia, gira con il tempo e con le animazioni ridotte no (R-COS-2388).
func prova_del_disco_fermo() -> void:
	var solida := StellaSolida.new()
	prove.root.add_child(solida)
	var p := _accesa()
	p.compra(0, 1)
	p.avanza(5.0)
	var camera := CameraDellaStella.new()
	solida.mostra(StratiDellaRun.stato_del_disegno(p))
	solida.inquadra(camera, Vector2(720, 1500), 0.5, false)
	var disco: MeshInstance3D = solida.pezzi()[-1]
	controlla(disco.name == "Gas" and disco.visible, "con il gas il disco si vede")
	var fermo := disco.transform
	var materiale: ShaderMaterial = disco.material_override
	var prima: float = materiale.get_shader_parameter("secondi")
	solida.mostra_tocco(1.0)
	solida.inquadra(camera, Vector2(720, 1500), 0.5, false)
	controlla(disco.transform.is_equal_approx(fermo), "il disco non oscilla e non si gonfia con la stella")
	controlla(materiale.get_shader_parameter("secondi") > prima, "e gira")
	prima = materiale.get_shader_parameter("secondi")
	solida.inquadra(camera, Vector2(720, 1500), 0.5, true)
	controlla(materiale.get_shader_parameter("secondi") == prima, "con le animazioni ridotte sta fermo")
	solida.free()


## Con le animazioni ridotte niente si muove, e il disco compare e sparisce lo stesso quando il gas cambia.
func prova_del_disco_con_le_animazioni_ridotte() -> void:
	var solida := StellaSolida.new()
	prove.root.add_child(solida)
	var camera := CameraDellaStella.new()
	var stato := StratiDellaRun.stato_del_disegno(_accesa())
	for acceso in [false, true, false]:
		stato = stato.duplicate()
		stato["gas"] = acceso
		solida.mostra(stato)
		solida.inquadra(camera, Vector2(720, 1500), 0.5, true)
		controlla(solida.pezzi()[-1].visible == acceso, "con la stella ferma il disco segue il gas: %s" % acceso)
	solida.free()


## Il segno del premio va sulla voce della barra dove stanno le cose prese (R-COS-2239).
func prova_del_segno_del_premio() -> void:
	controlla(VociDellaBarra.del_premio({}) == [], "niente premio, niente segno")
	controlla(VociDellaBarra.del_premio({"voci": ["Berillio-8"]}) == ["Album"], "una voce d'album")
	controlla(VociDellaBarra.del_premio({"voci": ["Elementi:boro", "Berillio-8"], "frammenti": ["Elementi:boro"]})
		== ["Tavola", "Album"], "una voce della tavola e una dell'album")


## Un premio preso cerchia la voce della barra in basso (R-COS-2239) e mette il suo riquadro dentro lo schermo
## (R-COS-2401).
func prova_del_premio_a_schermo() -> void:
	var p := _accesa()
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	var barra := Barra.new(p)
	prove.root.add_child(barra)
	var premio := PremioDellEvento.new(p, ui.eventi_a_schermo, barra)
	prove.root.add_child(premio)
	await prove.process_frame
	p.evento_preso.emit({"evento": "Berillio-8", "voci": ["Berillio-8"], "frammenti": []})
	controlla(barra.segnate == ["Album"], "la voce della barra si cerchia: %s" % [barra.segnate])
	controlla(premio._premi.size() == 1 and premio._premi[0]["voce"] == "Album", "e c'e il suo riquadro")
	p.evento_preso.emit({"evento": MotiDegliEventi.GRUMO, "voci": [], "frammenti": [],
		"idrogeno": NumeroGrande.da(5.0)})
	controlla(premio._premi.size() == 2 and premio._premi[1].has("idrogeno"), "l'idrogeno del Grumo ha la sua scritta")
	premio.free()
	barra.free()
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame


## Il moto di un evento e piu lungo della finestra del tocco e continua dopo, preso o no (R-COS-2245).
func prova_del_moto_dopo_la_finestra() -> void:
	for nome: String in Eventi.MOTI:
		controlla(Eventi.MOTI[nome] > Eventi.durata_a_schermo(nome),
			"%s: il moto dura piu della finestra" % nome)
	for preso: bool in [false, true]:
		var p := _accesa()
		var eventi := EventiASchermo.new(p)
		prove.root.add_child(eventi)
		_metti_l_evento(p, "Berillio-8", 0.9, 0.3)
		eventi._process(0.1)
		if preso:
			p.evento_preso.emit({"evento": "Berillio-8", "voci": [], "frammenti": []})
		p.eventi.stato["Berillio-8"]["visibile"] = false
		eventi._process(0.1)
		controlla(eventi._moti.has("Berillio-8") and not eventi._posizioni.has("Berillio-8"),
			"preso %s: il moto va avanti e non si tocca piu" % preso)
		eventi._process(5.0)
		controlla(eventi._moti.is_empty(), "preso %s: e poi finisce" % preso)
		eventi.dietro.free()
		eventi.free()


## Una scena di eventi senza interfaccia, con i posti delle due viste scritti a mano, cosi nessun evento cade fuori.
func _scena_degli_eventi(p: Partita) -> EventiASchermo:
	var e := EventiASchermo.new(p)
	prove.root.add_child(e.dietro)
	prove.root.add_child(e)
	e.size = Vector2(720, 1500)
	e.dietro.size = e.size
	e.stella_in_3d = true
	e.centro_da_lontano = Vector2(360, 600)
	e.raggio_da_lontano = 230.0
	e.cima_da_lontano = Vector2(360, 420)
	e.cielo_degli_strati = Rect2(0, 100, 720, 400)
	e.cuore_in_fondo = Vector2(360, 1300)
	return e


func _chiudi_la_scena(e: EventiASchermo) -> void:
	e.dietro.free()
	e.free()


## Il mezzo di tutti i punti che il disegno di un evento raccoglie, con la camera a "dentro".
func _mezzo_del_disegno(e: EventiASchermo, nome: String, dentro: float, quota: float) -> Vector2:
	e.quanto_dentro = dentro
	e._moti = {nome: {"s": quota * Eventi.durata_a_schermo(nome), "quota": quota, "coda": -1.0, "preso": false,
		"dito": Vector2.INF}}
	var punti := PackedVector2Array()
	for dietro: bool in [false, true]:
		if dietro and e._disegno_nel_cielo():
			continue
		var pittore := PittoreDegliEventi.new()
		e._disegna_i_moti(pittore, dietro)
		punti.append_array(pittore.raccolti())
	var somma := Vector2.ZERO
	for punto in punti:
		somma += punto
	return somma / maxi(punti.size(), 1) if not punti.is_empty() else Vector2.INF


## Mentre la camera si muove il disegno sta dove si tocca: e quello di una vista sola, spostato quanto il punto da
## toccare (R-COS-2400, R-COS-802).
func prova_del_disegno_dove_si_tocca() -> void:
	var e := _scena_degli_eventi(_accesa())
	for nome: String in Eventi.NOMI:
		for dentro: float in [0.3, 0.5]:
			var pura := 0.0 if dentro < EventiASchermo.META_DELLA_CORSA else 1.0
			var la := _mezzo_del_disegno(e, nome, pura, 0.9)
			var tocco_la: Vector2 = e._posizione(nome, 0.9)
			var qui := _mezzo_del_disegno(e, nome, dentro, 0.9)
			var tocco_qui: Vector2 = e._posizione(nome, 0.9)
			controlla(la.is_finite() and (qui - la).distance_to(tocco_qui - tocco_la) < 0.5,
				"%s a camera %.1f: il disegno si sposta di %s, il punto da toccare di %s" %
				[nome, dentro, qui - la, tocco_qui - tocco_la])
	_chiudi_la_scena(e)


## Il punto da toccare e largo quanto dice BERSAGLIO, il premio parte dal dito, e presa da sola dal posto del moto.
func prova_del_tocco_e_del_punto_del_premio() -> void:
	var p := _accesa()
	var e := _scena_degli_eventi(p)
	for nome: String in Eventi.NOMI:
		_metti_l_evento(p, nome, 0.9, 0.3)
		e._process(0.0)
		var centro: Vector2 = e._posizioni[nome]
		var largo: float = EventiASchermo.BERSAGLIO[nome]
		controlla(largo >= 95.0 and e._has_point(centro + Vector2(0.0, largo * 0.95))
			and not e._has_point(centro + Vector2(0.0, largo * 1.05)), "%s: il bersaglio e largo %s" % [nome, largo])
		p.eventi.stato[nome]["visibile"] = false
		e._moti.clear()
		e._posizioni.clear()
	var berillio := MotiDegliEventi.BERILLIO
	_metti_l_evento(p, berillio, 0.9, 0.3)
	e._process(0.0)
	var dito: Vector2 = e._posizioni[berillio] + Vector2(40.0, -20.0)
	e._gui_input(_dito(dito, true))
	controlla(e.punto_del_premio(berillio) == dito, "le schegge partono dal dito: %s, %s" %
		[e.punto_del_premio(berillio), dito])
	e._moti.clear()
	var lampo := MotiDegliEventi.GALASSIA
	_metti_l_evento(p, lampo, 0.9, 0.3)
	e._process(0.0)
	var dove: Vector2 = e._posizioni[lampo]
	p.eventi.stato[lampo]["visibile"] = false
	p.eventi.stato[lampo]["trascorso"] = 0.0
	p.evento_preso.emit({"evento": lampo, "voci": [], "frammenti": []})
	controlla(e.punto_del_premio(lampo).distance_to(dove) < 0.01
		and dove.distance_to(e._posizione(lampo, 0.0)) > 20.0,
		"presa da sola, le schegge partono da dov'era: %s, %s" % [e.punto_del_premio(lampo), dove])
	_chiudi_la_scena(e)


## Un evento illumina la stella, muove il disco e disegna anche dietro la stella; negli strati la stella non si vede da
## fuori. I disegni della vista stella finiscono al fondo della loro tela.
func prova_degli_effetti_e_del_dietro() -> void:
	var p := _accesa()
	var e := _scena_degli_eventi(p)
	e.fondo_delle_scritte = 900.0
	_metti_l_evento(p, MotiDegliEventi.BRILLAMENTO, 1.0, 0.3)
	e._process(0.0)
	for i in 3:
		e._process(0.4)
		await prove.process_frame
	p.eventi.stato[MotiDegliEventi.BRILLAMENTO]["visibile"] = false
	e._process(0.05)
	await prove.process_frame
	await prove.process_frame
	controlla(e._pittore.mandati > 0 and e._pittore_dietro.mandati > 0, "si disegna davanti e dietro la stella: %d, %d" %
		[e._pittore.mandati, e._pittore_dietro.mandati])
	controlla(e.davanti.clip_contents and e.davanti.size.y > 0.0 and e.davanti.size.y <= 900.0,
		"i disegni finiscono sopra la barra: %s" % e.davanti.size)
	var effetti := e.effetti_sulla_stella()
	controlla(not effetti["luci"].is_empty() and float(effetti["disco"].get("forza", 0.0)) > 0.3,
		"il Brillamento illumina la stella e tinge il disco: %s" % [effetti])
	e.quanto_dentro = 1.0
	controlla(e.effetti_sulla_stella()["luci"].is_empty() and e.effetti_sulla_stella()["disco"].is_empty(),
		"negli strati la stella non riceve niente")
	_chiudi_la_scena(e)


## Con piu eventi insieme il disco fa la mossa che si vede di piu, le luci piu forti stanno davanti, e un evento tornato
## non interrompe il moto di prima.
func prova_di_due_eventi_insieme() -> void:
	var p := _accesa()
	var e := _scena_degli_eventi(p)
	var brillamento := {"s": 0.6 * 4.2, "quota": 1.0, "coda": 1.0, "preso": false, "dito": Vector2.INF}
	var ferma := {"s": 0.1 * 3.8, "quota": 0.1, "coda": -1.0, "preso": false, "dito": Vector2.INF}
	e._moti = {MotiDegliEventi.BRILLAMENTO: brillamento, MotiDegliEventi.COLLISIONE: ferma}
	var effetti := e.effetti_sulla_stella()
	controlla(effetti["disco"].get("tinta") == ColoriDegliOggetti.BRILLAMENTO_DI_NANA_ROSSA,
		"una Collisione ancora ferma non toglie il disco al Brillamento: %s" % [effetti["disco"]])
	# Del Raggio, appena dopo il colpo, la seconda luce e la piu forte.
	e._moti = {MotiDegliEventi.RAGGIO: {"s": 0.35 * 3.2, "quota": 1.0, "coda": 0.1, "preso": false, "dito": Vector2.INF}}
	var forze: Array = e.effetti_sulla_stella()["luci"].map(func(luce): return luce["a"])
	var in_ordine := forze.duplicate()
	in_ordine.sort()
	in_ordine.reverse()
	controlla(forze.size() > 1 and forze == in_ordine, "le luci piu forti davanti: %s" % [forze])
	var lampo := MotiDegliEventi.LAMPO
	e._moti = {lampo: {"s": 2.0, "quota": 1.0, "coda": 0.5, "preso": false, "dito": Vector2.INF}}
	_metti_l_evento(p, lampo, 0.1, 0.3)
	e._process(0.1)
	controlla(e._tutti_i_moti().size() == 2 and e._moti[lampo]["coda"] < 0.0, "il Lampo di prima va avanti: %s" %
		[e._tutti_i_moti().size()])
	p.eventi.stato[lampo]["visibile"] = false
	e._process(10.0)
	controlla(e._tutti_i_moti().is_empty(), "e poi finiscono tutti e due")
	_chiudi_la_scena(e)


## Due riquadri di quattro righe sulla stessa voce non si coprono.
func prova_dei_riquadri_del_premio() -> void:
	var p := _accesa()
	var e := _scena_degli_eventi(p)
	var barra := Barra.new(p)
	prove.root.add_child(barra)
	var premio := PremioDellEvento.new(p, e, barra)
	prove.root.add_child(premio)
	await prove.process_frame
	var lungo := {"eta": 1.0, "righe": ["Disco di detriti", "nuova!\nPolvere +1,23\n★ 10 tocchi"]}
	var primo := premio.riquadro_di(lungo, Vector2(360, 1500), INF)
	var secondo := premio.riquadro_di(lungo, Vector2(360, 1500), primo.position.y)
	controlla(primo.size.y > 100.0 and secondo.end.y <= primo.position.y, "i riquadri stanno uno sopra l'altro: %s, %s" %
		[primo, secondo])
	premio._premi = [lungo.merged({"voce": "Album"})]
	controlla(premio.ombra_sotto_il_premio().size.x > 0.0, "sotto il riquadro c'e l'ombra")
	e.quanto_dentro = 1.0
	controlla(premio.ombra_sotto_il_premio() == Rect2(), "negli strati no")
	premio.free()
	barra.free()
	_chiudi_la_scena(e)


## Le scritte che salgono e il bonus del calore stanno sopra la barra di quanto la stella e fatta.
func prova_delle_scritte_sopra_la_barra() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	ui.aggiorna()
	await prove.process_frame
	await prove.process_frame
	var eventi := ui.eventi_a_schermo
	var fondo := eventi.fondo_delle_scritte
	controlla(fondo < eventi.size.y, "la barra sta dentro la scena")
	var dove := eventi.posto_di_una_scritta(Vector2(360.0, eventi.size.y), 0.0, 60.0, 20.0)
	controlla(dove.y + 60.0 <= fondo - EventiASchermo.MARGINE_DELLA_SCRITTA + 0.01, "una scritta partita in fondo sta sopra la barra: %s, barra a %s" % [dove.y, fondo])
	var tocco := ui.tocco_a_schermo
	var bonus := tocco.posto_del_bonus(Vector2(360.0, tocco.fondo))
	controlla(bonus.y < tocco.fondo, "il bonus del calore sta sopra la barra: %s, barra a %s" % [bonus.y, tocco.fondo])
	ui.queue_free()
	finestre.queue_free()
	finestra.size = misura
	await prove.process_frame


## Il calore ad arco al bordo del cuore (R-COS-2256): si muove con la camera, sta nello schermo in tutte e due le
## viste, appena fuori dal cuore nell'una e nell'altra (R-COS-2256).
func prova_dell_arco_del_calore() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	p.albero.livelli["tocco_calore"] = 1
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	ui.aggiorna()
	await prove.process_frame
	await prove.process_frame
	var tocco := ui.tocco_a_schermo
	var lontano := tocco.centro_dell_arco
	var cima_lontana := lontano.y - tocco.raggio_dell_arco
	var cuore: Array = CameraDellaStella.cuore_a_schermo(0.0, 1)
	var raggio_del_cuore: float = cuore[1] * ui.punto_del_disegno()
	controlla(tocco.raggio_dell_arco - ToccoASchermo.SPESSORE_DELL_ARCO / 2.0 > raggio_del_cuore,
		"l'arco sta appena fuori dal cuore: raggio %s, cuore %s" % [tocco.raggio_dell_arco, raggio_del_cuore])
	controlla(cima_lontana > 0.0 and cima_lontana < ui.size.y, "nella vista stella l'arco sta nello schermo")
	ui.camera_della_run.salta(1)
	await prove.process_frame
	await prove.process_frame
	await prove.process_frame
	var cima := tocco.centro_dell_arco.y - tocco.raggio_dell_arco + tocco.position.y
	var fuori_dal_cuore := func() -> bool:
		var strati: int = StratiDellaRun.stato(p)["strati"].size()
		var c: Array = CameraDellaStella.cuore_a_schermo(1.0, strati)
		return tocco.raggio_dell_arco - ToccoASchermo.SPESSORE_DELL_ARCO / 2.0 > c[1] * ui.punto_del_disegno()
	controlla(tocco.centro_dell_arco.x < lontano.x, "l'arco si muove con la camera")
	controlla(fuori_dal_cuore.call() and cima < ui._la_run.cima_della_barra,
		"anche negli strati l'arco sta fuori dal cuore, e sopra la barra: %s" % cima)
	# Con molti strati lo stesso.
	for nodo in Albero.NODI_DELL_ALBERO:
		p.albero.livelli[nodo["id"]] = 1
	p.classe = Classi.MASSICCIA
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	p.tocco.calore = 0.0
	for k in p.generatori():
		p.livelli[k] = 1
	ui.aggiorna()
	ui.camera_della_run.salta(1)
	for i in 3:
		await prove.process_frame
	cima = tocco.centro_dell_arco.y - tocco.raggio_dell_arco + tocco.position.y
	var quanti: int = StratiDellaRun.stato(p)["strati"].size()
	controlla(quanti > 3 and cima > 0.0 and cima < ui._la_run.cima_della_barra and fuori_dal_cuore.call(),
		"con %d strati l'arco sta sopra la barra: %s" % [quanti, cima])
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


## Il cielo delle stelle chiuse (R-COS-1982): nessun resto dietro la stella, sotto l'intestazione o sotto le scorte, e il
## posto di un resto non cambia quando ne arriva un altro. Il resto di un reset vola dal cuore al suo posto (R-COS-1984).
func prova_del_cielo() -> void:
	var sfondo := SfondoGalassia.new()
	sfondo.size = Vector2(720.0, 1600.0 - Barra.ALTEZZA)
	var stella := CameraDellaStella.POSTO_DELLA_STELLA
	for tipo in ["nana bianca", "buco nero", "stella di neutroni", "pulsar"]:
		var male: Array = []
		for i in 200:
			var p: Vector2 = sfondo._posto(i, tipo)
			if p.distance_to(stella) < CameraDellaStella.RAGGIO_DELLA_SFERA_A_SCHERMO \
					or p.x < 0.0 or p.x > sfondo.size.x or p.y < SfondoGalassia.SOTTO_L_INTESTAZIONE - 0.1 \
					or p.y > sfondo.size.y - SfondoGalassia.SOPRA_LE_SCORTE + 0.1:
				male.append("%d %s" % [i, p])
		controlla(male.is_empty(), "%s: resti fuori dal cielo libero (%d): %s" % [tipo, male.size(), str(male.slice(0, 4))])
		controlla(sfondo._posto(3, tipo) == sfondo._posto(3, tipo), "%s: il posto di un resto e sempre quello" % tipo)

	sfondo.mostra(["nana bianca"])
	controlla(not sfondo.in_volo(), "al primo disegno i resti stanno gia al loro posto")
	var primo: Vector2 = sfondo._posto(0, "nana bianca")
	prove.root.add_child(sfondo)
	sfondo.mostra(["nana bianca", "buco nero"])
	controlla(sfondo.in_volo(), "il resto di un reset vola")
	controlla(sfondo._posto(0, "nana bianca") == primo, "e gli altri restano dove sono")
	sfondo.coperto = true
	sfondo._process(SfondoGalassia.DURATA_DEL_VOLO)
	controlla(sfondo.in_volo(), "con una finestra sopra il volo aspetta")
	sfondo.coperto = false
	sfondo._process(SfondoGalassia.DURATA_DEL_VOLO)
	controlla(not sfondo.in_volo(), "poi arriva")
	sfondo.free()


## Nella primissima run, al primo acquisto pronto, la camera entra da sola negli strati, una volta (R-COS-1978).
func prova_dell_entrata_da_sola() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	# Comprato tutto quello che si puo: nessun acquisto pronto.
	while StratiDellaRun.acquisti_pronti(p) > 0:
		for k in p.generatori():
			p.compra(k, 1)
	ui.aggiorna()
	ui._process(Interfaccia.ATTESA_PRIMA_DI_ENTRARE * 2.0)
	controlla(ui.camera_della_run.destinazione == 0.0, "senza acquisti pronti la camera resta sulla stella")
	ui.stella_premuta = true
	p.avanza(600.0)
	ui._process(Interfaccia.ATTESA_PRIMA_DI_ENTRARE * 2.0)
	controlla(StratiDellaRun.acquisti_pronti(p) > 0 and ui.camera_della_run.destinazione == 0.0,
		"con il dito sullo schermo aspetta")
	ui.stella_premuta = false
	ui._process(Interfaccia.ATTESA_PRIMA_DI_ENTRARE / 2.0)
	controlla(ui.camera_della_run.destinazione == 0.0, "la stella appena nata si vede per un attimo")
	ui._process(Interfaccia.ATTESA_PRIMA_DI_ENTRARE)
	controlla(ui.camera_della_run.destinazione == 1.0, "poi la camera entra da sola")
	await prove.process_frame
	controlla(p.gesto_insegnato, "e il gesto conta come insegnato")
	ui.camera_della_run.salta(0)
	await prove.process_frame
	controlla(ui.camera_della_run.destinazione == 0.0, "una volta sola")
	# Chi e entrato da solo non la vede entrare, e dalla seconda run non succede.
	for caso in ["gesto", "seconda run"]:
		p.gesto_insegnato = caso == "gesto"
		p.numero_run = 2 if caso == "seconda run" else 1
		controlla(not ui.entra_da_sola(), "%s: la camera non entra da sola" % caso)
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


## Ogni faccia di ogni glifo si riempie: un poligono che si incrocia Godot non lo disegna.
func prova_dei_glifi() -> void:
	for nome in DatiDeiGlifi.ACCESI:
		for spento in [false, true]:
			var pezzi := Icone.pezzi(nome, spento)
			controlla(not pezzi.is_empty(), "il glifo %s ha le sue facce" % nome)
			for pezzo in pezzi:
				controlla(not Geometry2D.triangulate_polygon(pezzo[1]).is_empty(),
					"una faccia di %s si disegna: %s" % [nome, pezzo[1]])
	for tipo in Stile.ICONA_DEL_POTENZIAMENTO:
		controlla(DatiDeiGlifi.ACCESI.has(Stile.ICONA_DEL_POTENZIAMENTO[tipo]),
			"il simbolo di un potenziamento ha il suo glifo: %s" % Stile.ICONA_DEL_POTENZIAMENTO[tipo])


## Ogni riga degli acquisti dice il nome, il livello con il prossimo raddoppio e i potenziamenti attivi (R-COS-2427,
## R-COS-2418), e niente esce dal suo spazio, con tutti gli strati e in ogni classe.
func prova_di_cio_che_dice_ogni_riga() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	for classe in Classi.ORDINE:
		var p := _accesa()
		p.classe = classe
		p.albero.livelli["cno"] = 1
		p.albero.livelli["rotazione"] = 2
		for elemento in AlberoDegliElementi.ACCENDE:
			p.albero.livelli[elemento] = 1
		for k in p.generatori():
			p.livelli[k] = 39
		var finestre := Finestre.new()
		var ui := _interfaccia(p, finestre)
		ui.camera_della_run.salta(1)
		await prove.process_frame
		ui.aggiorna()
		await prove.process_frame
		await prove.process_frame
		var run: RunADueViste = ui._la_run
		var fine := 0.0
		for k in run.strati.righe:
			var r: Dictionary = run.strati.righe[k]
			var riga: Rect2 = r["riga"].get_global_rect()
			var nome: TestoConTasselli = r["nome"]
			controlla(nome.text == Nomi.generatore_breve(k) and nome.size.x <= riga.size.x,
				"%s, riga %d: il nome c'e e ci sta: %s" % [classe, k, nome.text])
			controlla(riga.end.x <= finestra.get_visible_rect().size.x and riga.position.y >= fine - 1.0,
				"%s, riga %d: dentro lo schermo e sotto quella prima: %s" % [classe, k, riga])
			fine = riga.end.y
			var tipi: Array = Potenziamenti.conto(p, k)["potenziamenti"].map(func(v): return v["tipo"])
			if not p.generatore_acceso(k):
				controlla(not r["livello"].visible, "%s, riga %d: spento dice solo perche" % [classe, k])
				continue
			controlla(r["livello"].visible and r["livello"]._livello == "Liv. 39", "%s, riga %d: il livello" % [classe, k])
			# Le due frecce ci sono con il bottone e senza: dipendono solo da chi compra.
			var paga_con: String = Partita.dati_del_generatore(k)["paga"]
			for paga in ["1e99", "0"]:
				p.prodotto[paga_con] = NumeroGrande.da(float(paga))
				run.strati._aggiorna_la_riga(run.strati._ordine.find(k))
				controlla(r["livello"]._da_solo == (k < 2) and r["bottone"].visible == (paga == "1e99"),
					"%s, riga %d: si vede che si compra da solo, con %s" % [classe, k, paga])
			controlla(nome.get_combined_minimum_size().x + 6.0 <= riga.size.x - r["livello"].largo_in_testa(),
				"%s, riga %d: il nome non tocca il livello" % [classe, k])
			controlla(r["livello"]._raddoppio == ("" if k == Partita.CL.INDICE else "×2 al 50"),
				"%s, riga %d: il prossimo raddoppio: %s" % [classe, k, r["livello"]._raddoppio])
			controlla(r["potenziamenti"]._tipi == tipi, "%s, riga %d: i potenziamenti della scheda: %s" % [classe, k, tipi])
		controlla(run.strati.righe[1]["potenziamenti"]._tipi.has(Potenziamenti.CNO), "%s: il Ciclo CNO si vede" % classe)
		_i_numeri_grandi_ci_stanno(classe, run.strati)
		ui.queue_free()
		finestre.queue_free()
		await prove.process_frame
	finestra.size = misura


## Con i numeri lunghi della fine del capitolo la scorta, il prodotto al secondo e il prezzo stanno nel loro posto, e i
## posti non si toccano tra loro (R-COS-2427).
func _i_numeri_grandi_ci_stanno(classe: String, strati: VistaStrati) -> void:
	for k in strati.righe:
		var r: Dictionary = strati.righe[k]
		if r["spento"]:
			continue
		var bottone := Rect2(r["bottone"].position, r["bottone"].size)
		for nome in ["titolo", "prodotto", "potenziamenti", "livello"]:
			controlla(nome == "livello" or not Rect2(r[nome].position, r[nome].size).intersects(bottone),
				"%s, riga %d: %s non tocca il bottone" % [classe, k, nome])
		for numero in ["12.345", "845.678", "1,23e9", "9,99e99"]:
			r["titolo"].text = "%s %s" % [Nomi.numero("silicio"), numero]
			r["prodotto"].text = "+%s/s" % numero
			r["bottone"].get_meta("prezzo").text = "%s %s" % [numero, Nomi.numero("silicio")]
			controlla(r["titolo"].get_combined_minimum_size().x <= r["titolo"].size.x,
				"%s, riga %d: la scorta %s ci sta: %.0f in %.0f" % [classe, k, numero, r["titolo"].get_combined_minimum_size().x,
				r["titolo"].size.x])
			controlla(r["prodotto"].get_combined_minimum_size().x <= r["prodotto"].size.x + 0.5,
				"%s, riga %d: il prodotto %s ci sta" % [classe, k, numero])
			controlla(r["bottone"].get_meta("prezzo").get_combined_minimum_size().x <= VistaStrati.BOTTONE.x - 12.0,
				"%s, riga %d: il prezzo %s ci sta: %s" % [classe, k, numero, r["bottone"].get_meta("prezzo").get_combined_minimum_size()])


## Ogni potenziamento ha il suo simbolo nella riga, con il suo fattore accanto finche ci stanno (R-COS-2418).
func prova_dei_potenziamenti_nella_riga() -> void:
	var tipi := [Potenziamenti.CLASSE, Potenziamenti.DESTINI, Potenziamenti.CNO, Potenziamenti.CALORE, Potenziamenti.SPINTA,
		Potenziamenti.FASE_LUNGA]
	var fila := PotenziamentiDelloStrato.new()
	fila.size = Vector2(318, VistaStrati.ALTEZZA_DEI_POTENZIAMENTI)
	for quanti in range(1, tipi.size() + 1):
		fila.mostra(tipi.slice(0, quanti).map(func(t): return {"tipo": t, "fattore": 1.25}), 82.0)
		controlla(fila._tipi.size() == quanti and fila.uno_per_uno() == (quanti <= 3), "%d potenziamenti" % quanti)
	var stretta := 6.0 * (2.0 * Stile.LATO_DEL_SIMBOLO + PotenziamentiDelloStrato.DOPO_IL_SIMBOLO) + fila._largo("×12,5")
	controlla(stretta <= 318.0 - 82.0, "anche tutti e sei ci stanno: %s" % stretta)
	fila.free()


## Il dito, come arriva dal telefono: il tocco, e il mouse che Godot ne ricava.
func _tocca_lo_schermo(dove: Vector2) -> void:
	for giu in [true, false]:
		var tocco := InputEventScreenTouch.new()
		tocco.position = dove
		tocco.pressed = giu
		Input.parse_input_event(tocco)
		Input.flush_buffered_events()
		for i in 3:
			await prove.process_frame


## Un tocco fuori da una scheda la chiude e basta, anche sopra una riga (R-GEN-579).
func prova_del_tocco_fuori_da_una_scheda() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	p.livelli[0] = 5
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	ui.camera_della_run.salta(1)
	for i in 3:
		await prove.process_frame
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	var riga: Rect2 = ui._la_run.strati.righe[0]["riga"].get_global_rect()
	var sulla_riga := finestra.get_final_transform() * (riga.position + Vector2(20, 12))
	await _tocca_lo_schermo(sulla_riga)
	controlla(finestre.aperta(), "un tocco sulla riga apre la scheda")
	await _tocca_lo_schermo(sulla_riga)
	controlla(not finestre.aperta(), "un tocco fuori, sopra la riga, la chiude e non ne apre un'altra")
	for apri in [ui.apri_l_elenco, ui.mostra_la_scheda_del_disco]:
		apri.call()
		for i in 3:
			await prove.process_frame
		finestre._attesa.fino_a = 0
		await _tocca_lo_schermo(sulla_riga)
		controlla(not finestre.aperta(), "vale per ogni scheda della Run")
	ui.apri_l_elenco()
	p.numero_run += 1
	ui.aggiorna()
	controlla(not finestre.aperta(), "la scheda non resta davanti alla run dopo")
	p.numero_run -= 1
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura

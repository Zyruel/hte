extends "res://prove/base_delle_prove.gd"
## Le prove degli acquisti e dei numeri della Run a due viste (prompt 139, tappa 3): la camera che scende oltre gli
## strati, il cuore tenuto premuto, l'ultima vista nel salvataggio, il testo del cuore con il suo elemento, gli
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


func prova_della_camera_oltre_gli_strati() -> void:
	var c := CameraDellaStella.new()
	controlla(c.massima() == 1.0, "se le righe stanno nello schermo oltre gli strati non si va")
	c.oltre = CameraDellaStella.CORSA / 2.0
	controlla(vicini(c.massima(), 1.5), "con mezza corsa da scendere la posizione arriva a 1,5")
	c.premi(2000.0)
	c.muovi(0.0)
	controlla(c.posizione == 1.0, "dalla stella un trascinamento lungo si ferma in cima agli strati: %s" % c.posizione)
	c.lascia()
	c.avanza(1.0)
	c.premi(2000.0)
	c.muovi(0.0)
	controlla(vicini(c.posizione, 1.5), "trascinando ancora si arriva in fondo e non oltre: %s" % c.posizione)
	c.lascia()
	c.avanza(1.0)
	controlla(vicini(c.posizione, 1.5) and c.destinazione == 1.0, "oltre gli strati la camera resta dove la si lascia")
	c.premi(500.0)
	c.muovi(1400.0)
	controlla(c.posizione >= 1.0, "da oltre gli strati, lo stesso trascinamento non salta alla stella: %s" % c.posizione)
	c.lascia()
	c.avanza(1.0)
	c.vai(1.0)
	c.avanza(1.0)
	c.rotella(true)
	controlla(c.posizione > 1.0, "la rotella in giu, agli strati, scende ancora")
	for i in 10:
		c.rotella(false)
		c.avanza(1.0)
	controlla(c.posizione == 0.0, "la rotella in su torna alla stella")
	c.oltre = 0.0
	c.salta(1)
	controlla(c.posizione == 1.0 and c.destinazione == 1.0 and not c.si_muove(), "salta agli strati senza muoversi")


func prova_del_cuore_a_schermo() -> void:
	for strati in [1, 6]:
		var lontano := CameraDellaStella.cuore_a_schermo(0.0, strati)
		controlla(lontano[0].distance_to(CameraDellaStella.posto_del_numero(0.0, strati)) < 0.01 and lontano[1] > 0.0,
			"nella vista stella il cuore sta dove sta il suo numero")
		var base_: Vector2 = CameraDellaStella.proietta(Vector3(0, 0, -strati * CameraDellaStella.PASSO),
			CameraDellaStella.parametri(0.0, strati))["punto"]
		controlla(absf(CameraDellaStella.posto_del_numero(0.0, strati).x - base_.x) < 0.01,
			"il numero sta al centro di come si vede la cupola, non sulla sua cima (R-COS-2048)")
		var vicino := CameraDellaStella.cuore_a_schermo(1.0, strati)
		controlla(vicino[1] > lontano[1] and vicino[0].y > lontano[0].y,
			"nella vista strati il cuore e piu grande e piu in basso")


func prova_del_cuore_tenuto_premuto() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa()
	# Con il nodo della Pulsazione ogni tocco sulla stella si sente.
	p.albero.livelli["tocco_pulsazione"] = 1
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	ui.aggiorna()
	var su := ui.punto_del_disegno()
	var cuore: Vector2 = CameraDellaStella.cuore_a_schermo(0.0, 1)[0] * su
	var toccate := [0]
	p.stella_toccata.connect(func(_esito): toccate[0] += 1)

	ui._gesto_sulla_stella(_dito(cuore, true))
	controlla(not ui.stella_premuta, "sul cuore il dito tenuto non ripete il tocco")
	ui.conta_il_cuore(0.2)
	ui._gesto_sulla_stella(_dito(cuore, false))
	controlla(toccate[0] == 1, "un tocco breve sul cuore e un tocco sulla stella (R-COS-2091): %d" % toccate[0])

	ui._gesto_sulla_stella(_dito(cuore, true))
	ui.conta_il_cuore(0.6)
	controlla(vicini(ui.quanto_tenuto_sul_cuore(), 0.6), "l'anello segue il dito tenuto")
	ui._gesto_sulla_stella(_dito(cuore, false))
	controlla(toccate[0] == 1 and ui.quanto_tenuto_sul_cuore() == 0.0, "lasciato a meta non succede niente")

	ui._gesto_sulla_stella(_dito(cuore, true))
	ui.conta_il_cuore(1.1)
	controlla(finestre.aperta() and p.numero_run == 1, "prima del cuore pieno si apre la conferma (R-COS-1974)")
	ui._gesto_sulla_stella(_dito(cuore, false))
	controlla(toccate[0] == 1, "e il dito alzato dopo non e un tocco")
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
	controlla(p.numero_run == 2, "con il cuore pieno un secondo porta alla fine della stella (R-COS-2091)")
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
	controlla(run.stella.visible and run.stella.freccia.visible and not run.strati.visible,
		"si comincia dalla vista stella")
	controlla(run.strati.righe.keys() == [0, 1], "le righe sono l'accrescimento e la prima fusione: %s" %
		str(run.strati.righe.keys()))
	run.stella.freccia.pressed.emit()
	controlla(ui.camera_della_run.destinazione == 1.0, "la freccia porta agli strati (R-COS-1968)")
	ui.camera_della_run.avanza(1.0)
	await prove.process_frame
	await prove.process_frame
	controlla(run.strati.visible and not run.stella.visible, "agli strati si vede la loro vista")
	controlla(p.vista_della_run == 1 and p.gesto_insegnato, "la partita ricorda la vista, e il gesto e imparato")
	# Ogni riga sta a meta del suo anello (R-COS-1995).
	var su := ui.punto_del_disegno()
	var riga: Control = run.strati.righe[1]["riga"]
	var centro := riga.position.y + riga.size.y / 2.0
	controlla(absf(centro - CameraDellaStella.posto_dello_strato(1, 1.0, 1).y * su) < 2.0,
		"la riga della prima fusione sta sul suo strato")
	p.avanza(600.0)
	ui.aggiorna()
	var prima: int = p.livelli[0]
	var compra: Button = run.strati.righe[0]["bottone"]
	controlla(not compra.disabled, "con l'idrogeno messo da parte l'accrescimento si compra")
	compra.pressed.emit()
	controlla(p.livelli[0] == prima + 1, "il bottone compra un livello")

	run.stella.apri_elenco.emit()
	controlla(run.foglio.aperto(), "le scorte aprono l'elenco degli elementi (R-COS-1967)")
	controlla(ui.indietro() and not run.foglio.aperto(), "il gesto indietro lo chiude")
	controlla(not ui.indietro(), "e poi non ha altro da chiudere")

	# Su uno schermo basso le righe non stanno tutte: la camera scende oltre.
	finestra.size = Vector2i(720, 900)
	await prove.process_frame
	await prove.process_frame
	await prove.process_frame
	controlla(ui.camera_della_run.massima() > 1.0, "su uno schermo basso si scende oltre gli strati (R-COS-1958)")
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


## Il testo del cuore dice l'elemento dell'avviso di quella stella, non sempre il ferro (R-COS-1630).
func prova_del_testo_del_cuore() -> void:
	for classe in Classi.ORDINE:
		var p := _accesa()
		p.classe = classe
		controlla(TestoDelCuore.grande(p).ends_with("%"), "%s: prima dell'avviso il numero e una percentuale" % classe)
		p.avviso = true
		_controlla_il_testo(p, classe)
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	for stadio in [1, 2, 3, 4]:
		_gioca_fino_all_avviso(p)
		_controlla_il_testo(p, "prima stella %d" % stadio)
		p.fai_reset()


func _controlla_il_testo(p: Partita, chi: String) -> void:
	controlla(TestoDelCuore.percento(p) == "100%" and TestoDelCuore.grande(p).begins_with("+"),
		"%s: all'avviso il cuore e pieno e dice quanto si guadagna" % chi)
	controlla(TestoDelCuore.piccolo(p) == p.nome_del_reset(), "%s: e il nome della fine" % chi)
	if Classi.finale(p.classe) == Classi.CATTURA_LENTA:
		return
	var elemento := p.prodotto_di_fine_vita()
	controlla(TestoDelCuore.avviso(p).contains(Nomi.elemento(elemento)),
		"%s: l'avviso nomina %s: %s" % [chi, elemento, TestoDelCuore.avviso(p)])
	controlla(TestoDelCuore.frase(p).contains(Nomi.numero(elemento)) or p.stella_ferma(),
		"%s: la frase del cuore porta il tassello di %s" % [chi, elemento])
	if elemento != "ferro":
		controlla(not TestoDelCuore.avviso(p).contains(Nomi.elemento("ferro")),
			"%s: e non parla del ferro" % chi)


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
	controlla(VistaStella.invito_della_freccia(0) == "Entra negli strati"
		and VistaStella.invito_della_freccia(1) == "Un acquisto pronto"
		and VistaStella.invito_della_freccia(3) == "3 acquisti pronti", "l'invito della freccia (R-COS-1968)")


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
		_controlla_i_bersagli(ui, "%s, vista stella" % scena)
		ui.camera_della_run.salta(1)
		await prove.process_frame
		await prove.process_frame
		_controlla_i_bersagli(ui, "%s, vista strati" % scena)
		if scena == "compagno":
			controlla(ui.compagno_a_schermo.self_modulate.a == 0.0, "negli strati il compagno non si vede")
		var eventi := ui.eventi_a_schermo
		_metti_l_evento(p, "Berillio-8", 0.5, 0.3)
		var negli_strati: Vector2 = eventi._posizione("Berillio-8")
		controlla(negli_strati.y > VistaStrati.cima_della_cupola(1.0, strati) * ui.punto_del_disegno() - eventi.position.y,
			"negli strati il Berillio-8 sta nel cuore in fondo (R-COS-1981)")
		# A meta del movimento l'evento sta tra i due posti, e ci si puo toccare.
		ui.camera_della_run.salta(0)
		await prove.process_frame
		await prove.process_frame
		var alla_stella: Vector2 = eventi._posizione("Berillio-8")
		ui.camera_della_run.posizione = 0.5
		await prove.process_frame
		var a_meta: Vector2 = eventi._posizione("Berillio-8")
		controlla(a_meta.y > alla_stella.y and a_meta.y < negli_strati.y, "l'evento segue la camera (R-COS-1981)")
		await prove.process_frame
		controlla(eventi._has_point(a_meta), "e a meta strada resta toccabile")
		ui.queue_free()
		finestre.queue_free()
		await prove.process_frame
	CameraDellaStella.misura_la_stella(false, false)
	finestra.size = misura


## Nella run del Sole il foglio del disco resta sempre aperto (R-COS-1986): le scorte e il Banco stanno sopra di lui
## (R-COS-1967, R-COS-1968), la scena finisce sopra di loro, e l'elenco degli elementi si apre senza muovere niente.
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
	# L'elenco lasciato aperto durante l'innesco: all'accensione il foglio del Sole lo sostituisce.
	ui._la_run.apri_l_elenco()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	var run: RunADueViste = ui._la_run
	var banco: Button = run.stella._banco
	controlla(p.fase == Partita.Fase.ACCESA and run.foglio.modo == FoglioDellaRun.SOLE, "il foglio del Sole e aperto")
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
	controlla(run.foglio.modo == FoglioDellaRun.ELENCO, "le scorte aprono l'elenco anche nella run del Sole: %s" %
		run.foglio.modo)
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
	controlla(ui.indietro() and run.foglio.modo == FoglioDellaRun.SOLE, "chiuso l'elenco torna il foglio del Sole")
	controlla(not ui.indietro(), "che non si chiude")

	# Il foglio si allunga con l'avviso e il bottone che chiude la run: la fila sale con lui.
	var sole: RunDelSole = p.run_del_sole
	sole.polvere_prodotta[RunDelSole.FREDDA] += 1.0e7
	sole.compra(RunDelSole.FREDDA, 30)
	p.avanza(160.0)
	sole.polvere_prodotta[RunDelSole.CALDA] += 1.0e7
	sole.compra(RunDelSole.CALDA, 20)
	p.avanza(5.0)
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	controlla(sole.completata(), "il Sistema Solare e completo")
	_controlla_la_fila_del_sole(ui, "a Sistema Solare completo")
	# Con il foglio alto e il testo grande la scena e bassa: il disco del Sole ci sta anche in altezza.
	for scena in [Vector2(720.0, 1000.0), Vector2(480.0, 140.0)]:
		var rx := DiscoNellaScena.semiasse_del_sole(scena, 20.0)
		controlla(rx <= scena.x * 0.47 and rx * DiscoNellaScena.SCHIACCIATO_NEL_SOLE <= scena.y * 0.5 + 0.01,
			"nella scena %s il disco del Sole ci sta: semiasse %s" % [scena, rx])
	ui.queue_free()
	finestre.queue_free()
	await prove.process_frame
	finestra.size = misura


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


## Gli angoli di una scritta larga "larga", con la linea di base a "base".
func _angoli(x: float, larga: float, base: float, font: Font, misura: int) -> Array:
	var cima := base - font.get_ascent(misura) * 0.7
	return [Vector2(x - larga / 2.0, base), Vector2(x + larga / 2.0, base), Vector2(x - larga / 2.0, cima),
		Vector2(x + larga / 2.0, cima)]


## Cio che del cuore si vede con la stella girata tutta a sinistra e tutta a destra, tremore compreso: il cerchio di
## base della cupola e il foro dello strato davanti, sullo schermo.
func _cuore_che_oscilla(strati: int, su: float) -> Array:
	var raggio := CameraDellaStella.bordi(0.0, strati)[strati]
	var contorni := []
	for lato: float in [-1.0, 1.0]:
		var p := CameraDellaStella.parametri(0.0, strati,
			lato * deg_to_rad(CameraDellaStella.OSCILLAZIONE + StellaSolida.TREMORE))
		for profondita: int in [strati - 1, strati]:
			var punti := PackedVector2Array()
			for i in 64:
				var verso := Vector2.from_angle(TAU * i / 64.0) * raggio
				var punto := Vector3(verso.x, verso.y, -profondita * CameraDellaStella.PASSO)
				punti.append(CameraDellaStella.proietta(punto, p)["punto"] * su)
			contorni.append(punti)
	return contorni


func _sempre_sul_cuore(angoli: Array, contorni: Array) -> bool:
	for angolo: Vector2 in angoli:
		for punti: PackedVector2Array in contorni:
			if not Geometry2D.is_point_in_polygon(angolo, punti):
				return false
	return true


## A cuore pieno il numero e il nome della fine si leggono sul cuore che oscilla, per ogni classe: il nome resta sul
## cuore a tutti e due gli estremi dell'oscillazione dove basta rimpicciolirlo, e il bordo del colore del cuore li fa
## leggere dove sporgono (R-COS-2091, R-COS-1994).
func prova_del_nome_della_fine_nel_cuore() -> void:
	var finestra: Window = prove.root
	var misura_di_prima := finestra.size
	finestra.size = Vector2i(720, 1600)
	for caso_ in [[Classi.MASSICCIA, false], [Classi.MASSICCIA, true], [Classi.MOLTO_MASSICCIA, false],
			[Classi.MOLTO_MASSICCIA, true], [Classi.INTERMEDIA, false], [Classi.INTERMEDIA, true],
			[Classi.PRIME_STELLE, false]]:
		var p := _con_la_stella(caso_[0], true, caso_[1])
		CameraDellaStella.spessori_di_adesso = PackedFloat32Array(StellaCheInvecchia.spessori(p)["strati"])
		var finestre := Finestre.new()
		var ui := _interfaccia(p, finestre)
		await prove.process_frame
		ui.aggiorna()
		for i in 3:
			await prove.process_frame
		var stella: VistaStella = ui._la_run.stella
		var strati: int = StratiDellaRun.stato(p)["strati"].size()
		var raggio: float = CameraDellaStella.cuore_a_schermo(0.0, strati)[1] * ui.punto_del_disegno()
		var contorni := _cuore_che_oscilla(strati, ui.punto_del_disegno())
		var chi := "%s%s, cuore di raggio %d" % [caso_[0], " con il compagno" if caso_[1] else "", raggio]
		var nome: TestoConTasselli = stella._piccolo
		var righe := nome.text.split("\n")
		var lettere := nome.get_theme_font_size("font_size")
		var font := nome.get_theme_font("font")
		var riquadro := Rect2(nome.global_position - stella.global_position, nome.size)
		controlla(p.classe == caso_[0] and nome.visible and " ".join(righe) == p.nome_del_reset() and nome._paragrafo.get_line_count() == righe.size(),
			"%s: sul cuore c'e il nome intero, a capo solo tra le parole: %s" % [chi, righe])
		controlla(lettere >= Stile.CARATTERE_MINIMO and lettere <= Stile.CARATTERE_DELLA_RUN,
			"%s: lettere di %d, non sotto le piu piccole" % [chi, lettere])
		var dentro := true
		for i in righe.size():
			var larga := font.get_string_size(righe[i], HORIZONTAL_ALIGNMENT_LEFT, -1, lettere).x
			var base := riquadro.position.y + i * riquadro.size.y / righe.size() + font.get_ascent(lettere)
			dentro = dentro and _sempre_sul_cuore(_angoli(riquadro.get_center().x, larga, base, font, lettere), contorni)
		# Sopra le lettere piu piccole il nome non sporge mai; alle piu piccole puo, e lo fa leggere il bordo.
		controlla(dentro or lettere == Stile.CARATTERE_MINIMO,
			"%s: %s a %d resta sul cuore che oscilla" % [chi, righe, lettere])
		if caso_[0] != Classi.PRIME_STELLE and not caso_[1]:
			controlla(dentro, "%s: senza compagno il nome ci sta" % chi)
		# Dove il cuore e largo il nome non si scrive piu piccolo del necessario.
		if caso_[0] != Classi.MOLTO_MASSICCIA and not caso_[1]:
			controlla(lettere > Stile.CARATTERE_MINIMO, "%s: con il cuore largo le lettere sono sopra le piu piccole: %d" % [chi, lettere])
		var numero: TestoConTasselli = stella._grande
		var chiaro := StellaSolida.colore_del_cuore({"pieno": true, "cuore": 1.0})
		for scritta: TestoConTasselli in [numero, nome]:
			controlla(scritta.contorno == Stile.CONTORNO_SUL_CUORE and scritta.colore_del_contorno == chiaro
					and chiaro.get_luminance() - scritta.get_theme_color("font_color").get_luminance() > 0.4,
				"%s: \"%s\" ha il bordo chiaro del cuore" % [chi, scritta.text])
		ui.queue_free()
		finestre.queue_free()
		await prove.process_frame
	CameraDellaStella.spessori_di_adesso = PackedFloat32Array()
	finestra.size = misura_di_prima


## Finche il cuore non e pieno sul cuore c'e solo il numero, e "+N adesso" sta sotto la stella (R-COS-2112).
func prova_del_cuore_piccolo() -> void:
	var finestra: Window = prove.root
	var misura_di_prima := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _con_la_stella(Classi.MASSICCIA, false, false)
	var finestre := Finestre.new()
	var ui := _interfaccia(p, finestre)
	await prove.process_frame
	ui.aggiorna()
	for i in 3:
		await prove.process_frame
	var stella: VistaStella = ui._la_run.stella
	var cerchio := CameraDellaStella.cuore_a_schermo(0.0, StratiDellaRun.stato(p)["strati"].size())
	var fondo_del_cuore: float = (cerchio[0].y + cerchio[1]) * ui.punto_del_disegno()
	var sotto: TestoConTasselli = stella._sotto_la_stella
	controlla(stella._grande.text.ends_with("%") and not stella._piccolo.visible, "sul cuore c'e solo il numero")
	var suo := StellaSolida.colore_del_cuore({"pieno": false, "cuore": StratiDellaRun.quota_del_cuore(p)})
	controlla(stella._grande.contorno > 0 and stella._grande.colore_del_contorno == suo,
		"il numero ha il bordo del colore del cuore anche non pieno")
	controlla(sotto.is_visible_in_tree() and sotto.text == TestoDelCuore.piccolo(p) and sotto.text.ends_with("adesso")
		and sotto.position.y > fondo_del_cuore and sotto.position.y + sotto.size.y <= stella.scorte.position.y,
		"la riga sta sotto la stella, sopra le scorte: %s a %s" % [sotto.text, sotto.position.y])
	p.avviso = true
	ui.aggiorna()
	for i in 2:
		await prove.process_frame
	controlla(stella._piccolo.visible and not sotto.visible, "a cuore pieno il nome sta sul cuore")
	ui.queue_free()
	finestre.queue_free()
	finestra.size = misura_di_prima
	await prove.process_frame


## Il calore ad arco al bordo del cuore (R-COS-1976): si muove con la camera, sta nello schermo in tutte e due le
## viste; nella vista stella sta appena fuori dal cuore (R-COS-2114), e negli strati non copre il testo del cuore.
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
	var testo: Rect2 = ui._la_run.strati._cuore.get_global_rect()
	controlla(tocco.centro_dell_arco.y > lontano.y, "l'arco si muove con la camera")
	controlla(cima >= testo.end.y and cima < ui.size.y - Barra.ALTEZZA,
		"negli strati l'arco sta sotto il testo del cuore e sopra la barra: %s, testo fino a %s" % [cima, testo.end.y])
	# Con molti strati sotto il testo non c'e posto: l'arco sta sul bordo del cuore, sopra la barra.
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
	controlla(quanti > 3 and cima > 0.0 and cima < ui.size.y - Barra.ALTEZZA,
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

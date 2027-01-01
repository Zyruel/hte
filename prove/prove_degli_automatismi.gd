extends "res://prove/base_delle_prove.gd"
## Gli automatismi uno alla volta (automatismi.gd, R-COS-2271): i livelli della Rotazione con il giocatore presente e
## offline, la cattura lenta, gli interruttori, la Stella dopo, i salvataggi di prima.

const CL := preload("res://logica/cattura_lenta.gd")

## Secondi di run che bastano a una stella per accendere tutte le fasi che si comprano da sole.
const SECONDI_LUNGHI := 3000.0


func _accesa(nodi: Dictionary, classe: String = Classi.MASSICCIA) -> Partita:
	var p := _partita_con(nodi)
	p.classe = classe
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	return p


func _controlla_i_generatori(p: Partita, livello: int, dove: String) -> void:
	var comprati := []
	for k in p.fusioni():
		comprati.append(p.livelli[k] > 0)
	var attesi := []
	for k in p.fusioni():
		attesi.append(k < livello)
	controlla(comprati == attesi, "con la Rotazione al %d, %s si comprano da soli i primi %d generatori: %s" % [
		livello, dove, livello, p.livelli])


func prova_dei_livelli_della_rotazione() -> void:
	for livello in range(1, Albero.livello_massimo("rotazione") + 1):
		var presente := _accesa({"rotazione": livello})
		for i in int(SECONDI_LUNGHI):
			presente.compra_da_solo()
			presente.avanza(1.0)
		_controlla_i_generatori(presente, livello, "con il giocatore presente")
		var via := _accesa({"rotazione": livello})
		via.gioca_offline(SECONDI_LUNGHI)
		_controlla_i_generatori(via, livello, "offline")


func prova_della_cattura_lenta() -> void:
	var rotazione := Albero.livello_massimo("rotazione")
	for con_il_nodo in [false, true]:
		var p := _accesa({"rotazione": rotazione, "cattura_auto": 1 if con_il_nodo else 0}, Classi.INTERMEDIA)
		p.gioca_offline(20000.0)
		controlla(p.arrivata_alla_fine() and (p.livelli[CL.INDICE] > 0) == con_il_nodo,
			"la cattura lenta si compra da sola solo con il suo nodo (%s): livello %d" % [con_il_nodo, p.livelli[CL.INDICE]])
	var spenta := _accesa({"rotazione": rotazione, "cattura_auto": 1}, Classi.INTERMEDIA)
	Automatismi.interruttore(spenta, "cattura_auto", false)
	spenta.gioca_offline(20000.0)
	controlla(spenta.livelli[CL.INDICE] == 0 and spenta.compra_da_solo() == 0, "con l'interruttore spento non si compra")
	Automatismi.interruttore(spenta, "cattura_auto", true)
	controlla(spenta.compra_da_solo() > 0 and spenta.livelli[CL.INDICE] > 0, "riacceso, si compra di nuovo")


func prova_del_reset_spento() -> void:
	var p := _accesa({"rotazione": Albero.livello_massimo("rotazione"), "reset_auto": 1, "stella_dopo": 1},
		Classi.INTERMEDIA)
	Automatismi.interruttore(p, "reset_auto", false)
	var esito := p.gioca_offline(20000.0)
	p.avanza(60.0)
	controlla(esito["supernove"].is_empty() and p.fase == Partita.Fase.ACCESA and p.numero_run == 1
		and p.arrivata_alla_fine() and not p.reset_automatico_pronto(),
		"con il reset spento l'intermedia supera la chiusura e resta accesa (R-COS-2274)")
	Automatismi.interruttore(p, "reset_auto", true)
	controlla(p.reset_automatico_pronto() and not p.fai_reset().is_empty() and p.numero_run == 2,
		"riacceso, la stella si chiude")


func prova_della_stella_dopo_offline() -> void:
	var nodi := {"rotazione": Albero.livello_massimo("rotazione"), "reset_auto": 1, "cno": 1}
	var senza := _accesa(nodi)
	var uno := senza.gioca_offline(20000.0)
	controlla(uno["supernove"].size() == 1 and senza.numero_run == 2 and senza.fase == Partita.Fase.INNESCO,
		"senza la Stella dopo un'assenza lunga chiude una stella sola: %d" % uno["supernove"].size())
	controlla(uno["supernove"][0]["ricette_offline"].is_empty(), "e il banco non lavora da solo (R-COS-2268)")
	senza.album.copie["Nana bruna"] = 1
	controlla(senza.gioca_offline(20000.0)["supernove"].is_empty() and senza.fase == Partita.Fase.INNESCO,
		"e poi aspetta il giocatore")
	controlla(senza.applica_assenza(3600.0).is_empty(), "anche alla riapertura dopo")
	var con_il_nodo := nodi.duplicate()
	con_il_nodo["stella_dopo"] = 1
	var con := _accesa(con_il_nodo)
	var tante := con.gioca_offline(20000.0)
	controlla(tante["supernove"].size() > 1, "con la Stella dopo ne chiude tante: %d" % tante["supernove"].size())
	var spenta := _accesa(con_il_nodo)
	Automatismi.interruttore(spenta, "stella_dopo", false)
	controlla(spenta.gioca_offline(20000.0)["supernove"].size() == 1, "con il suo interruttore spento, una sola")


func prova_della_stella_dopo_con_il_giocatore() -> void:
	var p := _accesa({"rotazione": Albero.livello_massimo("rotazione"), "stella_dopo": 1, "reset_auto": 1}, Classi.INTERMEDIA)
	p.gioca_offline(0.0)
	p.avanza_con_acquisti(20000.0, true)
	p.fai_reset()
	controlla(p.fase == Partita.Fase.INNESCO and p.partenza_automatica == Automatismi.SECONDI_DI_ATTESA,
		"dopo il reset parte l'attesa di 5 secondi (R-COS-2275)")
	Automatismi.avanza_la_partenza(p, 4.9)
	controlla(p.idrogeno_dei_tap == 0.0, "prima dei 5 secondi la nube non si tocca")
	Automatismi.avanza_la_partenza(p, 0.6)
	controlla(p.idrogeno_dei_tap > 0.0 and p.fase == Partita.Fase.INNESCO, "poi la nube si tiene premuta")
	Automatismi.avanza_la_partenza(p, 1000.0)
	controlla(p.fase == Partita.Fase.ACCESA and p.classe == Classi.INTERMEDIA and p.partenza_automatica < 0.0,
		"e la run parte, della stessa classe")
	p.avanza_con_acquisti(20000.0, true)
	p.fai_reset()
	Automatismi.ferma_la_partenza(p)
	Automatismi.avanza_la_partenza(p, 1000.0)
	controlla(p.fase == Partita.Fase.INNESCO and p.idrogeno_dei_tap == 0.0, "un tocco ferma la partenza")
	var spenta := _accesa({"stella_dopo": 1})
	Automatismi.dopo_il_reset(spenta)
	Automatismi.interruttore(spenta, "stella_dopo", false)
	controlla(spenta.partenza_automatica < 0.0, "l'interruttore spento ferma la partenza")
	Automatismi.dopo_il_reset(spenta)
	controlla(spenta.partenza_automatica < 0.0, "e non ne avvia")


## La pagina della fine e l'attesa: conta con un'altra scheda davanti, aspetta la pagina del capitolo e il foglio, e
## un tocco sulla pagina la ferma, anche quello che salta l'esplosione.
func prova_della_pagina_della_fine() -> void:
	var p := _partita_con({"stella_dopo": 1})
	var finestre := Finestre.new()
	var ui := Interfaccia.new(p, finestre)
	var fine := FineDellaRun.new(ui, null)
	prove.root.add_child(finestre)
	prove.root.add_child(fine)
	await prove.process_frame
	fine.stato = FineDellaRun.Stato.FINE
	fine.visible = false
	controlla(fine.lascia_partire(), "con un'altra scheda davanti l'attesa va avanti (R-COS-2275)")
	fine.visible = true
	controlla(not fine.lascia_partire(), "mentre la fine compare l'attesa aspetta")
	fine._t = FineDellaRun.DURATA_DELLA_FINE
	controlla(fine.lascia_partire(), "a pagina intera conta")
	var tocco := InputEventMouseButton.new()
	tocco.pressed = true
	fine._capitolo = Control.new()
	fine.add_child(fine._capitolo)
	Automatismi.dopo_il_reset(p)
	controlla(not fine.lascia_partire(), "con la pagina del capitolo l'attesa non conta")
	fine._input(tocco)
	controlla(p.partenza_automatica >= 0.0, "e il tocco su di lei non ferma la partenza")
	fine._capitolo.free()
	fine.contenuto = {"tutta": []}
	fine.apri_il_foglio()
	fine._input(tocco)
	controlla(finestre.aperta() and p.partenza_automatica >= 0.0, "nemmeno il tocco su Tutta la run")
	finestre.chiudi()
	for istante in [0.0, FineDellaRun.DURATA_DELLA_FINE]:
		fine._t = istante
		Automatismi.dopo_il_reset(p)
		fine._input(tocco)
		controlla(p.partenza_automatica < 0.0, "un tocco sulla pagina ferma la partenza, a %s secondi (R-COS-2282)" % istante)
	fine.visible = false
	Automatismi.dopo_il_reset(p)
	fine._input(tocco)
	controlla(p.partenza_automatica >= 0.0, "un tocco in un'altra scheda non la ferma")
	fine.free()
	ui.free()
	finestre.free()


## Gli interruttori nella scheda del nodo: ci sono con il nodo comprato, e toccati cambiano la partita (R-COS-2280).
func prova_dell_interruttore_nella_scheda() -> void:
	for id in Automatismi.NODI_CON_INTERRUTTORE:
		for comprato in [false, true]:
			var p := _partita_con({id: 1} if comprato else {})
			var righe := SchedaDelNodo.righe(p, PaginaDelNodo.di(p, id))
			var trovati := righe.filter(func(r): return r is Interruttore)
			controlla(trovati.size() == (1 if comprato else 0), "la scheda di %s con il nodo %s ha %d interruttori"
				% [id, comprato, trovati.size()])
			if not trovati.is_empty():
				trovati[0].button_pressed = false
				controlla(not Automatismi.acceso(p, id), "toccato, spegne %s" % id)
				trovati[0].button_pressed = true
				controlla(Automatismi.acceso(p, id), "e lo riaccende")
			for r in righe:
				r.free()


## La Run vera, stretta come il telefono.
func _run(p: Partita, vista: float) -> Interfaccia:
	var finestre := Finestre.new()
	var ui := Interfaccia.new(p, finestre)
	ui.camera_della_run = CameraDellaStella.new()
	prove.root.add_child(ui)
	prove.root.add_child(finestre)
	ui.set_meta("finestre", finestre)
	await prove.process_frame
	ui.camera_della_run.posizione = vista
	ui.camera_della_run.destinazione = vista
	for i in 4:
		ui.aggiorna()
		await prove.process_frame
	return ui


func _chiudi_la_run(ui: Interfaccia) -> void:
	ui.get_meta("finestre").free()
	ui.free()


## Nella Run: nella vista stella gli interruttori del reset e della Stella dopo stanno sopra il bottone degli acquisti, dentro
## lo schermo, con pochi e con tanti strati (R-COS-2409); negli acquisti non ci sono. Il generatore automatico dice "auto",
## e la cattura lenta spenta non ha l'interruttore.
func prova_degli_interruttori_nella_run() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var strati_visti := []
	for classe in [Classi.INTERMEDIA, Classi.MASSICCIA]:
		var nodi := {"rotazione": 1, "cattura_auto": 1, "reset_auto": 1, "stella_dopo": 1}
		if classe == Classi.MASSICCIA:
			for n in Albero.NODI_DELL_ALBERO:
				if not n["id"] in nodi:
					nodi[n["id"]] = 1
		var p := _accesa(nodi, classe)
		# L'intermedia prima dell'avviso, con la cattura lenta spenta; la massiccia avanti, con tutti i suoi strati.
		p.avanza_con_acquisti(100.0, true)
		# Comprato un livello di ogni fusione, si vedono tutti gli strati; la cattura lenta resta a zero.
		for k in p.generatori():
			if k != CL.INDICE:
				p.livelli[k] = maxi(p.livelli[k], 1)
		var ui: Interfaccia = await _run(p, 1.0)
		var run: RunADueViste = ui._la_run
		strati_visti.append(run._quanti_strati)
		controlla(run.interruttori.all(func(i): return not i.visible), "negli acquisti gli interruttori non ci sono")
		controlla(run.strati.righe[0]["livello"]._da_solo and not run.strati.righe[1]["livello"]._da_solo,
			"ha le frecce il solo generatore che si compra da solo")
		if classe == Classi.INTERMEDIA:
			controlla(run.strati.righe.has(CL.INDICE) and not p.generatore_acceso(CL.INDICE), "c'e la riga della cattura lenta spenta")
			controlla(not run.strati.righe[CL.INDICE]["interruttore"].visible, "la cattura lenta spenta non ha l'interruttore")
		ui.camera_della_run.posizione = 0.0
		ui.camera_della_run.destinazione = 0.0
		ui.aggiorna()
		await prove.process_frame
		for i in run.interruttori:
			var r := i.get_global_rect()
			controlla(i.visible and r.position.y >= run._sotto_l_intestazione()
				and r.end.y <= run.stella.acquisti.get_global_rect().position.y
				and r.position.x >= 0.0 and r.end.x <= finestra.get_visible_rect().size.x,
				"con %d strati %s sta sopra il bottone degli acquisti: %s" % [run._quanti_strati, i.id, r])
		controlla(not run.interruttori[0].get_global_rect().intersects(run.interruttori[1].get_global_rect()), "uno accanto all'altro")
		run.interruttori[0].button_pressed = false
		controlla(not Automatismi.acceso(p, "reset_auto"), "l'interruttore nella Run spegne il reset")
		_chiudi_la_run(ui)
	controlla(strati_visti[0] < 5 and strati_visti[1] >= 6, "provati pochi e tanti strati: %s" % [strati_visti])
	finestra.size = misura


## Mentre la camera passa da una vista all'altra gli interruttori e la barra di quanto la stella e fatta non si
## passano sopra: dove si toccherebbero gli interruttori non si vedono.
func prova_degli_interruttori_a_meta_strada() -> void:
	var finestra: Window = prove.root
	var misura := finestra.size
	finestra.size = Vector2i(720, 1600)
	var p := _accesa({"rotazione": 1, "reset_auto": 1, "stella_dopo": 1}, Classi.INTERMEDIA)
	var ui: Interfaccia = await _run(p, 0.0)
	var run: RunADueViste = ui._la_run
	var visti := 0
	for passo in 41:
		ui.camera_della_run.posizione = passo / 40.0
		ui.camera_della_run.destinazione = passo / 40.0
		run._segui_la_camera()
		for i in run.interruttori:
			if i.visible:
				visti += 1
				controlla(not i.get_global_rect().intersects(run.barra.get_global_rect()),
					"a %s della discesa %s non sta sulla barra" % [passo / 40.0, i.id])
	controlla(visti >= 20, "e per buona parte della discesa si vedono: %d volte" % visti)
	_chiudi_la_run(ui)
	finestra.size = misura


## Il ritorno dopo un'assenza dice dove si spende la metallicita: adesso, se la partita aspetta al reset.
func prova_del_testo_del_ritorno() -> void:
	var finestre := Finestre.new()
	for al_reset in [true, false]:
		var p := _accesa({"rotazione": Albero.livello_massimo("rotazione"), "reset_auto": 1, "cno": 1})
		var esito := p.gioca_offline(20000.0)
		esito["secondi_via"] = 20000.0
		esito["secondi_contati"] = 20000.0
		p.al_reset = al_reset
		var ui := Interfaccia.new(p, finestre)
		var testo := ""
		for r in ui._note_dell_assenza(esito):
			if "text" in r:
				testo += r.text
			r.free()
		controlla(("adesso nell'albero" in testo) == al_reset and ("al prossimo reset" in testo) != al_reset,
			"al reset %s il testo dice dove si spende: %s" % [al_reset, testo])
		ui.free()
	finestre.free()


## Il gesto indietro sulla pagina della fine ferma la partenza, come un tocco (R-COS-2282).
func prova_del_gesto_indietro() -> void:
	var p := _partita_con({"stella_dopo": 1})
	var finestre := _finestre_nuove()
	var ui := Interfaccia.new(p, finestre)
	var fine := FineDellaRun.new(ui, null)
	fine.stato = FineDellaRun.Stato.FINE
	fine._t = FineDellaRun.DURATA_DELLA_FINE
	Automatismi.dopo_il_reset(p)
	fine.indietro()
	controlla(p.partenza_automatica < 0.0, "il gesto indietro ferma la partenza")
	fine.free()
	ui.free()
	finestre.free()


func prova_delle_zone_del_disco() -> void:
	var massimo := Albero.livello_massimo("rotazione")
	for livello in [massimo - 1, massimo]:
		var p := _accesa({"rotazione": livello})
		p.disco.attivo = true
		p.disco.polvere_prodotta = 1e6
		p.compra_da_solo()
		var comprati: bool = p.disco.livelli.values().any(func(l): return l > 0)
		controlla(comprati == (livello == massimo), "le zone del disco comprano da sole solo al livello %d: al %d %s" % [
			massimo, livello, p.disco.livelli])


func prova_dei_salvataggi() -> void:
	var p := _partita_con({"rotazione": 1, "reset_auto": 1})
	var vecchio := p.a_dizionario()
	vecchio.erase("automatismi_a_gradini")
	vecchio.erase("interruttori_spenti")
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(vecchio)))
	controlla(riletta.albero.livello("rotazione") == Albero.livello_massimo("rotazione")
		and Automatismi.NODI_CON_INTERRUTTORE.all(func(id): return Automatismi.acceso(riletta, id)),
		"chi aveva Rotazione e Reset automatico li ritrova tutti accesi (R-COS-2279, R-COS-2288)")
	var senza := _partita_con({}).a_dizionario()
	senza.erase("automatismi_a_gradini")
	var vuota := Partita.da_dizionario(senza)
	controlla(vuota.albero.livello("cattura_auto") == 0 and vuota.albero.livello("stella_dopo") == 0,
		"chi non li aveva non riceve niente")
	Automatismi.interruttore(riletta, "reset_auto", false)
	var di_nuovo := Partita.da_dizionario(JSON.parse_string(JSON.stringify(riletta.a_dizionario())))
	controlla(di_nuovo.automatismi_spenti == ["reset_auto"] and not Automatismi.acceso(di_nuovo, "reset_auto")
		and Automatismi.acceso(di_nuovo, "stella_dopo"), "gli interruttori passano dal salvataggio")
	var un_livello := _partita_con({"rotazione": 1})
	var nuovo := Partita.da_dizionario(un_livello.a_dizionario())
	controlla(nuovo.albero.livello("rotazione") == 1 and nuovo.albero.livello("cattura_auto") == 0,
		"un salvataggio di adesso tiene i livelli che ha")


func prova_dei_requisiti() -> void:
	var p := _partita_di_oggi()
	for coppia in [["cattura_auto", 3], ["reset_auto", Albero.livello_massimo("rotazione")]]:
		for livello in [coppia[1] - 1, coppia[1]]:
			p.albero.livelli["rotazione"] = livello
			var chiesto: Array = p.requisiti_del_nodo(coppia[0]).filter(func(r): return r[0].begins_with("Rotazione"))[0]
			controlla(chiesto[1] == (livello == coppia[1]), "%s con la Rotazione al %d: %s" % [coppia[0], livello, chiesto])

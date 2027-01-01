extends "res://prove/base_delle_prove.gd"
## Ogni schermata cambia solo cio che e cambiato. Il rischio di questo e una scritta o un bottone che
## resta vecchio: qui una schermata resta montata mentre la partita cambia (tempo, acquisti, reset, un nodo, la stella
## nuova, il ritorno dopo ore, un'impostazione, il passaggio da nascosta) e dopo ogni passo si confronta con una
## schermata nuova, costruita sulla stessa partita: devono mostrare le stesse cose. E il contrario: a partita ferma
## aggiorna() non ridisegna e non rimette niente.
##
## "await" ferma la funzione finche non arriva il segnale scritto dopo: con prove.process_frame si aspetta il
## fotogramma dopo, dove Godot fa i conti dell'impaginazione e i disegni.

## Quante differenze si scrivono per un passo, le prime.
const DIFFERENZE_IN_VISTA := 4
## Il nodo di cui si apre la scheda nella schermata "Albero nodo".
const NODO_DELLA_SCHEDA := "cno"

var _disegni := 0
var _temi := 0


func prova_le_schermate_aggiornate_sono_come_nuove() -> void:
	var prima := _prepara_la_finestra()
	var costruttori := _costruttori()
	for nome in costruttori:
		var p := _partita_per(nome)
		var vecchia: Control = await _monta(costruttori[nome], p, nome)
		for passo in _passi():
			# Il passo "nascosta" cambia la partita mentre la schermata non si vede.
			vecchia.visible = passo[0] != "nascosta"
			passo[1].call(p)
			vecchia.visible = true
			vecchia.aggiorna()
			# Il foglio del nodo scrive qualcosa solo quando si apre: comprato il nodo si riapre, come fa chi gioca.
			if nome == "Albero nodo":
				vecchia.apri_la_scheda(NODO_DELLA_SCHEDA)
			# Le schede della Run si chiudono quando la run cambia: si riaprono anche loro.
			if nome == "Run elenco":
				vecchia.apri_pannelli()
			elif nome == "Run disco":
				vecchia.mostra_la_scheda_del_disco()
			elif nome == "Scheda generatore":
				vecchia.apri_la_scheda(1)
			await _aspetta(3)
			# Cio che i nodi devono mostrare, ricalcolato dalla partita senza dare la metallicita gia contata.
			if vecchia is SchermataAlbero:
				var diversi := []
				for id in vecchia.albero.visibili:
					if vecchia.albero.stati[id] != AlberoDisegnato.stato_del_nodo(p, id):
						diversi.append(id)
				controlla(diversi.is_empty(), "%s dopo il passo \"%s\" non ha nodi con lo stato vecchio: %s"
					% [nome, passo[0], diversi])
			var adesso := _fotografia(vecchia)
			vecchia.visible = false
			# La casella scelta nella Tavola resta quella della schermata, non quella salvata adesso.
			var nuova: Control = await _monta(costruttori[nome], p, nome,
				vecchia.scelto if vecchia is SchermataTavola else "")
			# Anche la ricetta scelta nel Banco resta quella, non la prima pronta di adesso.
			if nome == "Banco":
				nuova.finestre._pagina.scegli(vecchia.finestre._pagina.ricetta)
			# Anche il punto della discesa dell'albero a cui si e scorsi resta quello della schermata.
			if vecchia is SchermataAlbero:
				nuova.albero.scorri_a(vecchia.albero.scorrimento)
				nuova.aggiorna()
				await _aspetta(2)
			var come_nuova := _fotografia(nuova)
			await _chiudi(nuova)
			vecchia.visible = true
			controlla(adesso == come_nuova, "%s dopo il passo \"%s\" e come una schermata nuova: %s" % [nome, passo[0],
				_differenze(adesso, come_nuova)])
		await _chiudi(vecchia)
	_rimetti_la_finestra(prima)


func prova_le_schermate_ferme_non_rifanno_niente() -> void:
	var prima := _prepara_la_finestra()
	var costruttori := _costruttori()
	# Scegli la stella e le finestre non seguono la partita (si aprono e si chiudono): entrano solo qui. Si montano
	# come la Run.
	for nome in ["Scegli la stella", "Novità", "Impostazioni", "Mentre eri via", "Importa"]:
		costruttori[nome] = costruttori["Run stella"]
	for nome in costruttori:
		var p := _partita_per(nome)
		var s: Control = await _monta(costruttori[nome], p, nome)
		s.aggiorna()
		await _aspetta(3)
		var guardati: Array = [s] + s.find_children("*", "Control", true, false)
		if s is Interfaccia:
			guardati += s.finestre.find_children("*", "Control", true, false)
		for nodo in guardati:
			nodo.draw.connect(func(): _disegni += 1)
			nodo.theme_changed.connect(func(): _temi += 1)
		await _aspetta(3)
		# Cio che si disegna da solo, senza aggiorna(), non conta.
		_disegni = 0
		await _aspetta(5)
		var da_soli := _disegni
		_disegni = 0
		_temi = 0
		for i in 5:
			s.aggiorna()
			await prove.process_frame
		controlla(_disegni <= da_soli and _temi == 0,
			"%s a partita ferma non rifa niente: %d disegni (%d senza aggiornare), %d temi" % [nome, _disegni, da_soli, _temi])
		await _chiudi(s)
	_rimetti_la_finestra(prima)


func prova_un_bottone_si_ridisegna_quando_cambia_cio_che_disegna() -> void:
	var prima := _prepara_la_finestra()
	var b := Stile.bottone_a_due_righe(true)
	BottoneAFacce.vesti(b, BottoneAFacce.Veste.ARANCIO)
	b.disabled = true
	prove.root.add_child(b)
	Stile.scrivi_nel_bottone(b, "tra 3 s", "10", 0.2)
	await _aspetta(3)
	b.draw.connect(func(): _disegni += 1)
	_disegni = 0
	Stile.scrivi_nel_bottone(b, "tra 3 s", "10", 0.2)
	await _aspetta(3)
	controlla(_disegni == 0, "rimesso uguale non si ridisegna: %d" % _disegni)
	Stile.scrivi_nel_bottone(b, "tra 3 s", "10", 0.6)
	await _aspetta(3)
	controlla(_disegni == 1 and b.get_meta("coperta") == 0.6, "con la parte coperta salita si ridisegna: %d" % _disegni)
	b.disabled = false
	_disegni = 0
	Stile.scrivi_nel_bottone(b, "Livello 2", "10", 0.6)
	await _aspetta(3)
	var sopra: TestoConTasselli = b.get_meta("sopra")
	controlla(_disegni >= 1 and sopra.get_theme_color("font_color") == Stile.C_SU_ACCENTO,
		"acceso si ridisegna e la scritta cambia colore: %d" % _disegni)
	# Di nascosto cambia e poi torna a vedersi: il disegno e quello di adesso.
	b.visible = false
	Stile.scrivi_nel_bottone(b, "Livello 3", "20", 0.0)
	b.disabled = true
	Stile.scrivi_nel_bottone(b, "tra 9 s", "20", 0.9)
	await _aspetta(2)
	_disegni = 0
	b.visible = true
	await _aspetta(3)
	controlla(_disegni >= 1 and sopra.text == "tra 9 s", "tornato a vedersi si ridisegna: %d" % _disegni)
	b.free()
	_rimetti_la_finestra(prima)


func prova_il_bottone_degli_acquisti_si_ridisegna_quando_cambiano_gli_acquisti_pronti() -> void:
	var prima := _prepara_la_finestra()
	var p := _partita_ricca()
	var ui: Interfaccia = await _monta(_costruttori()["Run stella"], p, "Run stella")
	var stella: VistaStella = ui._la_run.stella
	ui.aggiorna()
	await _aspetta(3)
	stella.acquisti.draw.connect(func(): _disegni += 1)
	_disegni = 0
	ui.aggiorna()
	await _aspetta(3)
	controlla(_disegni == 0, "con gli stessi acquisti il bottone non si ridisegna: %d" % _disegni)
	# Prima si spende tutto, cosi di acquisti pronti non ne resta nessuno.
	for k in p.generatori():
		while p.puo_comprare(k, 1):
			p.compra(k, 1)
	ui.aggiorna()
	await _aspetta(3)
	_disegni = 0
	var pronti: int = stella._pronti
	for elemento in p.elementi_della_run():
		p._aggiungi(elemento, NumeroGrande.da(1.0e9))
	ui.aggiorna()
	await _aspetta(3)
	controlla(stella._pronti != pronti and _disegni >= 1,
		"con altri acquisti pronti (%d, erano %d) il bottone si ridisegna: %d" % [stella._pronti, pronti, _disegni])
	# Il caso che conta e quando la scritta nuova e larga come quella di prima (da 2 a 3 acquisti): il bottone non
	# cambia misura, e a farla ridisegnare resta solo cio che le si e detto di guardare. Servono almeno tre generatori
	# in vista: la stella va avanti comprando, finche l'elio e il carbonio non bruciano. Poi si spende tutto e gli
	# elementi si danno poco per volta, perche gli acquisti pronti salgano uno alla volta.
	for giro in 14:
		for k in p.generatori():
			p.compra(k, p.quanti_al_massimo(k))
		p.avanza(30.0)
	for k in p.generatori():
		while p.puo_comprare(k, 1):
			p.compra(k, 1)
	ui.aggiorna()
	await _aspetta(3)
	var con_la_stessa_misura := 0
	var rimaste_vecchie := []
	for esponente in 12:
		for elemento in p.elementi_della_run():
			var erano: int = stella._pronti
			var misura := [stella.acquisti.get_rect(), stella.acquisti.text.length()]
			_disegni = 0
			p._aggiungi(elemento, NumeroGrande.da(pow(10.0, esponente)))
			ui.aggiorna()
			await _aspetta(3)
			if stella._pronti == erano:
				continue
			if misura == [stella.acquisti.get_rect(), stella.acquisti.text.length()]:
				con_la_stessa_misura += 1
			if _disegni == 0:
				rimaste_vecchie.append("da %d a %d" % [erano, stella._pronti])
	controlla(con_la_stessa_misura > 0, "almeno un passaggio senza che il bottone cambi misura")
	controlla(rimaste_vecchie.is_empty(), "a ogni cambio degli acquisti pronti il bottone si ridisegna: %s" % [rimaste_vecchie])
	await _chiudi(ui)
	_rimetti_la_finestra(prima)


func prova_la_barra_del_gas_si_ridisegna_quando_il_gas_scende() -> void:
	var prima := _prepara_la_finestra()
	var p := _partita_per("Run disco")
	var ui: Interfaccia = await _monta(_costruttori()["Run disco"], p, "Run disco")
	var barra: Control = ui._scheda._barra_del_gas
	controlla(p.disco.attivo and barra.is_visible_in_tree(), "la run ha il disco, e la barra del gas si vede")
	barra.draw.connect(func(): _disegni += 1)
	_disegni = 0
	ui.aggiorna()
	await _aspetta(3)
	controlla(_disegni == 0, "con lo stesso gas la barra non si ridisegna: %d" % _disegni)
	var gas := p.disco.gas_che_resta()
	var misura := barra.size
	p.avanza(5.0)
	ui.aggiorna()
	await _aspetta(3)
	controlla(p.disco.gas_che_resta() > 0.0 and p.disco.gas_che_resta() < gas and barra.size == misura,
		"il gas e sceso (da %s a %s secondi) e la barra ha la misura di prima" % [gas, p.disco.gas_che_resta()])
	controlla(_disegni >= 1, "con il gas sceso la barra si ridisegna: %d" % _disegni)
	await _chiudi(ui)
	_rimetti_la_finestra(prima)


func prova_i_nomi_ricordati_sono_quelli_tradotti() -> void:
	var frasi := ["La fusione del carbonio e dell'ossigeno", "Alluminio-26 e Deuterio", "Il ferro-60 nella Fusione del neon",
		"Senza niente da tradurre", ""]
	for giro in 2:
		for frase in frasi:
			controlla(Nomi.nel_testo(frase) == Nomi._tradotto(frase), "il nome ricordato di \"%s\" e quello tradotto" % frase)
	for i in Nomi.TESTI_DA_RICORDARE + 10:
		Nomi.nel_testo("frase numero %d" % i)
	controlla(Nomi._gia_tradotti.size() <= Nomi.TESTI_DA_RICORDARE, "la memoria dei nomi non cresce senza fine: %d"
		% Nomi._gia_tradotti.size())
	controlla(Nomi.nel_testo(frasi[0]) == Nomi._tradotto(frasi[0]), "svuotata, la memoria da gli stessi nomi")


func prova_lo_stato_del_nodo_con_la_metallicita_gia_calcolata() -> void:
	var p := _partita_ricca()
	for quanta in [0.0, 1.0, 3.0, 40.0, 1.0e12]:
		p.metallicita_spendibile = NumeroGrande.da(quanta)
		var ci_sono := p.metallicita_dopo_il_reset().a_float()
		var diversi := []
		for n in Albero.NODI_DELL_ALBERO:
			var id: String = n["id"]
			if AlberoDisegnato.stato_del_nodo(p, id) != AlberoDisegnato.stato_del_nodo(p, id, ci_sono) \
					or p.mancano_per_il_nodo(id) != p.mancano_per_il_nodo(id, ci_sono):
				diversi.append(id)
		controlla(diversi.is_empty(), "con %s di metallicita i nodi sono gli stessi: %s" % [quanta, diversi])


# ---------- la partita, i passi, le schermate ----------

## Una partita con la stella accesa e i nodi dell'albero al primo livello: tanti restano da comprare, con i loro
## prezzi. Con "capitolo" da 3 in su si aprono i capitoli fino a quello prima dell'accensione (dal 5 la run ha il
## disco); con "del_sole" la run e quella del Sole.
func _partita_ricca(capitolo: int = 0, del_sole: bool = false) -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	for n in Albero.NODI_DELL_ALBERO:
		p.albero.livelli[n["id"]] = 1
	p.passaggi_visti.append_array(AlberoDegliElementi.NODI_DEI_PASSAGGI)
	for n in range(3, capitolo + 1):
		p.apri_il_capitolo(n)
	if capitolo >= 3:
		p.banco.kilonove_totali = 1
	if del_sole:
		p.e_la_run_del_sole = true
		p.classe_prima_del_sole = p.classe
		p.classe = Classi.INTERMEDIA
		p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	return p


## La scheda resta aperta mentre la Rotazione compra da sola: al primo livello, al primo raddoppio (dove compare una
## riga in piu, e le celle non devono slittare) e al secondo deve dire cio che dice una scheda aperta adesso.
func prova_la_scheda_del_generatore_lasciata_aperta_segue_gli_acquisti() -> void:
	var prima := _prepara_la_finestra()
	var p := _partita_ricca()
	var costruttore: Callable = _costruttori()["Scheda generatore"]
	var vecchia: Control = await _monta(costruttore, p, "Scheda generatore")
	var per_raddoppio: int = R.LIVELLI_PER_RADDOPPIO
	for livello in [1, per_raddoppio, 2 * per_raddoppio]:
		p._aggiungi(Partita.dati_del_generatore(1)["paga"], NumeroGrande.da(1.0e60))
		controlla(p.compra(1, livello - p.livelli[1]) and p.livelli[1] == livello, "comprato fino al livello %d" % livello)
		vecchia.aggiorna()
		await _aspetta(3)
		var adesso := _fotografia(vecchia)
		vecchia.visible = false
		var nuova: Control = await _monta(costruttore, p, "Scheda generatore")
		var come_nuova := _fotografia(nuova)
		await _chiudi(nuova)
		vecchia.visible = true
		controlla(adesso == come_nuova, "la scheda aperta al livello %d e come una scheda nuova: %s"
			% [livello, _differenze(adesso, come_nuova)])
	await _chiudi(vecchia)
	_rimetti_la_finestra(prima)


## La partita di ogni schermata.
func _partita_per(nome: String) -> Partita:
	if nome == "Run disco":
		return _partita_ricca(5)
	if nome == "Run del Sole":
		return _partita_ricca(6, true)
	# Dal capitolo 3 la schermata ha anche la fila del compagno.
	if nome == "Scegli la stella":
		return _partita_ricca(3)
	# Il Banco con una ricetta pronta e una che manca.
	if nome == "Banco":
		var p := _partita_ricca(3)
		p.album.copie[Compagno.STELLA_DI_NEUTRONI] = 5
		return p
	return _partita_ricca()


## I passi: il nome e cio che fa alla partita.
func _passi() -> Array:
	return [
		["tempo", func(p: Partita): p.avanza(20.0)],
		["ancora un po'", func(p: Partita): p.avanza(0.25)],
		["acquisto", func(p: Partita):
			for k in p.generatori():
				p.compra(k, 1)],
		["metallicità", func(p: Partita):
			p.metallicita_spendibile = NumeroGrande.da(500.0)],
		["ritorno dopo ore", func(p: Partita): p.avanza(8.0 * 3600.0)],
		["reset", func(p: Partita):
			if p.puo_fare_reset():
				p.fai_reset()],
		["un nodo", func(p: Partita):
			for n in Albero.NODI_DELL_ALBERO:
				if p.puo_comprare_nodo(n["id"]):
					p.compra_nodo(n["id"])
					return],
		["la stella nuova", func(p: Partita): p.tocca()],
		["la stella si accende", func(p: Partita): p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)],
		["nascosta", func(p: Partita):
			p.avanza(60.0)
			for k in p.generatori():
				p.compra(k, 1)],
		["un'impostazione", func(_p: Partita): RisparmioEnergetico.accese.append(RisparmioEnergetico.SFONDI_SEMPLICI)],
		["l'impostazione tolta", func(_p: Partita): RisparmioEnergetico.accese.erase(RisparmioEnergetico.SFONDI_SEMPLICI)],
	]


## Come si costruisce ogni schermata da guardare. Per la Run l'interfaccia vera, con le sue finestre comuni, nelle sue
## forme; cio che poi si apre dentro la schermata (un foglio, una scheda) sta in _apri.
func _costruttori() -> Dictionary:
	var la_run := func(p: Partita, vista: String) -> Control:
		var finestre := Finestre.new()
		prove.root.add_child(finestre)
		var ui := Interfaccia.new(p, finestre)
		ui.camera_della_run = CameraDellaStella.new()
		if vista == "strati":
			ui.camera_della_run.posizione = 1.0
			ui.camera_della_run.destinazione = 1.0
		return ui
	return {
		"Run stella": func(p: Partita): return la_run.call(p, "stella"),
		"Run strati": func(p: Partita): return la_run.call(p, "strati"),
		"Run elenco": func(p: Partita): return la_run.call(p, "elenco"),
		"Run disco": func(p: Partita): return la_run.call(p, "disco"),
		"Run del Sole": func(p: Partita): return la_run.call(p, "sole"),
		"Banco": func(p: Partita): return la_run.call(p, "stella"),
		"Scheda generatore": func(p: Partita): return la_run.call(p, "generatore"),
		"Tavola": func(p: Partita): return SchermataTavola.new(p),
		"Tavola scheda": func(p: Partita): return SchermataTavola.new(p),
		"Album": func(p: Partita): return SchermataAlbum.new(p),
		"Album aperto": func(p: Partita): return SchermataAlbum.new(p),
		"Album voce": func(p: Partita): return SchermataAlbum.new(p),
		"Albero": func(p: Partita): return SchermataAlbero.new(p),
		"Albero nodo": func(p: Partita): return SchermataAlbero.new(p, _finestre_nuove()),
		"Ragnatela": func(p: Partita): return SchermataRagnatela.new(p),
		"Futuro": func(p: Partita): return SchermataFuturo.new(p),
	}


func _monta(costruttore: Callable, p: Partita, nome: String, scelto: String = "") -> Control:
	var s: Control = costruttore.call(p)
	if scelto != "":
		s.scelto = scelto
	prove.root.add_child(s)
	s.aggiorna()
	await _aspetta(3)
	_apri(s, nome)
	# Un secondo giro, a schermata impaginata.
	s.aggiorna()
	await _aspetta(2)
	controlla(_e_aperta(s, nome), "la schermata \"%s\" mostra cio che dice il suo nome" % nome)
	return s


func _apri(s: Control, nome: String) -> void:
	match nome:
		"Run elenco":
			s.apri_pannelli()
		"Scegli la stella":
			s.apri_la_scelta()
		"Novità":
			s._mostra_tutte_le_novita()
		"Impostazioni":
			s.apri_impostazioni()
		"Mentre eri via":
			var esito: Dictionary = s.partita.applica_assenza(3600.0)
			esito["avviso_arrivato"] = true
			s.mostra_offline(esito)
		"Importa":
			s.chiedi_il_codice()
		"Banco":
			s.apri_il_banco()
		"Run disco":
			s.mostra_la_scheda_del_disco()
		"Scheda generatore":
			s.apri_la_scheda(1)
		"Tavola scheda":
			s.apri_la_scheda("idrogeno")
		"Album aperto":
			s.apri_la_voce("Isotopi", "")
		"Album voce":
			s.apri_la_voce("Isotopi", "Deuterio")
		"Albero nodo":
			s.apri_la_scheda(NODO_DELLA_SCHEDA)


## Vero se la schermata montata e davvero quella: senza, un foglio che non si apre lascerebbe la prova verde.
func _e_aperta(s: Control, nome: String) -> bool:
	match nome:
		"Run elenco":
			return s._scheda is ElencoDegliElementi and s._scheda.is_visible_in_tree()
		"Scegli la stella":
			return s.finestre.a_tutto_schermo()
		"Novità", "Impostazioni", "Mentre eri via", "Importa":
			return s.finestre.aperta() and s.finestre.find_children("*", "Control", true, false).any(
				func(n): return "text" in n and String(n.text) == ("Importa un codice" if nome == "Importa" else nome))
		"Banco":
			return s.finestre._pagina is PaginaDelBanco
		"Run disco":
			return s._scheda is SchedaDelDisco and s._scheda.is_visible_in_tree()
		"Run del Sole":
			return s._la_run.foglio.visible and s.partita.run_del_sole.attiva
		"Scheda generatore":
			return s._scheda != null and s._scheda.is_visible_in_tree()
		"Tavola scheda":
			return s.in_scheda == "idrogeno"
		"Album aperto":
			return s.album_aperto == "Isotopi" and s.voce_aperta == ""
		"Album voce":
			return s.voce_aperta == "Deuterio"
		"Albero nodo":
			return s._nodo_aperto == NODO_DELLA_SCHEDA and s.finestre.aperta()
	return true


## Prima di liberarla si lasciano passare le chiamate in coda (l'interfaccia ne fa con CONNECT_DEFERRED).
func _chiudi(s: Control) -> void:
	s.visible = false
	await _aspetta(2)
	var finestre: Finestre = s.finestre if s is Interfaccia or s is SchermataAlbero else null
	s.free()
	if finestre != null:
		finestre.free()


func _prepara_la_finestra() -> Array:
	var finestra: Window = prove.root
	var prima := [finestra.size, finestra.content_scale_factor, Engine.max_fps, OS.low_processor_usage_mode,
		OS.low_processor_usage_mode_sleep_usec]
	Engine.max_fps = 0
	OS.low_processor_usage_mode = false
	# Senza schermo Godot dorme questo tempo dopo ogni fotogramma anche con il basso consumo spento, e le prove di qui
	# ne aspettano circa tremila: i fotogrammi restano gli stessi, senza la pausa in mezzo.
	OS.low_processor_usage_mode_sleep_usec = 0
	finestra.size = Vector2i(720, 1600)
	finestra.content_scale_factor = 1.0
	AlberoDisegnato.dimentica_il_visto()
	return prima


func _rimetti_la_finestra(prima: Array) -> void:
	AlberoDisegnato.dimentica_il_visto()
	RisparmioEnergetico.accese.erase(RisparmioEnergetico.SFONDI_SEMPLICI)
	var finestra: Window = prove.root
	finestra.size = prima[0]
	finestra.content_scale_factor = prima[1]
	Engine.max_fps = prima[2]
	OS.low_processor_usage_mode = prima[3]
	OS.low_processor_usage_mode_sleep_usec = prima[4]


# ---------- cio che si vede ----------

## Cio che la schermata mostra, una riga per nodo che si vede: scritte, stati dei bottoni, colori messi a mano, e i
## dati dei disegni. Le misure e le posizioni no: le decide l'impaginazione.
func _fotografia(s: Control) -> Array:
	var righe := []
	_fotografa(s, "", righe)
	# La scheda del generatore sta nelle finestre comuni, fuori dall'interfaccia.
	if s is Interfaccia and s.finestre.aperta():
		_fotografa(s.finestre, "finestre", righe)
	if s is SchermataAlbero:
		var albero: AlberoDisegnato = s.albero
		righe.append("albero: %s %s" % [albero.stati, albero.accese])
	return righe


func _fotografa(n: Node, via: String, righe: Array) -> void:
	if n is CanvasItem and not (n as CanvasItem).visible:
		return
	# Il contatore dei fotogrammi delle versioni di debug (la sola Label di quel verde) cambia da solo, ogni mezzo secondo.
	if n is Control and not (n is Label and n.has_theme_color_override("font_color") and n.get_theme_color("font_color") == Stile.C_CONTATORE_DI_PROVA):
		var riga := ""
		for proprieta in ["text", "testo_corto", "modo", "disabled", "tipi", "tappe"]:
			if proprieta in n:
				riga += " %s=%s" % [proprieta, n.get(proprieta)]
		if n.has_theme_color_override("font_color"):
			riga += " colore=%s" % n.get_theme_color("font_color")
		for meta in ["coperta", "veste"]:
			if n.has_meta(meta):
				riga += " %s=%s" % [meta, n.get_meta(meta)]
		# Chi non ha niente di suo (un contenitore, un lampo di luce che sfuma) non ha una riga.
		if riga != "":
			righe.append("%s%s modulate=%s" % [via, riga, n.modulate])
	var i := 0
	for figlio in n.get_children():
		_fotografa(figlio, "%s/%s%d" % [via, figlio.get_class(), i], righe)
		i += 1


func _differenze(adesso: Array, come_nuova: Array) -> String:
	var dette := []
	for i in maxi(adesso.size(), come_nuova.size()):
		var a: String = adesso[i] if i < adesso.size() else "(niente)"
		var b: String = come_nuova[i] if i < come_nuova.size() else "(niente)"
		if a != b and dette.size() < DIFFERENZE_IN_VISTA:
			dette.append("aggiornata: %s, nuova: %s" % [a, b])
	return " | ".join(dette)

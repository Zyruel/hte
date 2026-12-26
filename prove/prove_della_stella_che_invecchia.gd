extends "res://prove/base_delle_prove.gd"
## Le prove della stella che invecchia (logica/stella_che_invecchia.gd): la fase e il colore della superficie
## (R-COS-2097, R-COS-2098) e lo spessore degli strati e del cuore (R-COS-2100 - R-COS-2105).

## Una stella di quella classe, accesa, con l'albero tutto aperto e senza livelli di partenza.
func _accesa(classe: String, totale: float = 100.0) -> Partita:
	var p := _partita_con({"arricchimento": 0})
	p.metallicita_totale = NumeroGrande.da(totale)
	p.classe = classe
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	return p


func _colore(p: Partita, con_la_soglia: bool = StellaCheInvecchia.CON_LA_SOGLIA) -> String:
	return ColoriDegliOggetti.colore_della_superficie(StellaCheInvecchia.superficie(p, con_la_soglia)).to_html(false)


func prova_della_stella_massiccia_che_cambia_colore() -> void:
	var p := _accesa(Classi.MASSICCIA)
	controlla(_colore(p) == "6f8dff", "appena accesa e azzurra")
	p.livelli[1] = 3
	controlla(_colore(p) == "6f8dff", "con la sola fusione dell'idrogeno resta azzurra")
	p.livelli[2] = 1
	controlla(_colore(p) == "ffd75e", "con un livello della fusione dell'elio e gialla")
	p.livelli[3] = 1
	controlla(_colore(p) == "ff8e62", "dal primo livello della fusione del carbonio e alla fine, rossa")


func prova_delle_stelle_che_non_cambiano() -> void:
	for caso_ in [[Classi.MOLTO_MASSICCIA, "9cbdff"], [Classi.PRIME_STELLE, "6f8dff"]]:
		var p := _accesa(caso_[0])
		p.classe = caso_[0]
		for k in [1, 2, 3, 6]:
			p.livelli[k] = 2
		p.avviso = true
		controlla(_colore(p) == caso_[1], "%s resta del suo colore fino all'avviso" % caso_[0])


func prova_della_stella_intermedia_che_cambia_colore() -> void:
	var p := _accesa(Classi.INTERMEDIA)
	p.prodotto["elio"] = NumeroGrande.zero()
	controlla(_colore(p) == "cfe3ff", "appena nata e bianca azzurra")
	var prezzo := p.costo(Partita.FUSIONE_DELL_ELIO, 1).a_float()
	p.prodotto["elio"] = NumeroGrande.da(prezzo / 2.0)
	var mezzo := StellaCheInvecchia.superficie(p)
	controlla(vicini(mezzo["verso_la_gigante"], 0.5), "a meta del prezzo dell'elio e a meta strada verso la gigante")
	controlla(_colore(p) == Color("#cfe3ff").lerp(Color("#ff8a3d"), 0.5).to_html(false), "e il colore e a meta")
	p.prodotto["elio"] = NumeroGrande.da(prezzo * 3.0)
	controlla(_colore(p) == "ff8a3d", "al prezzo del primo livello e una gigante arancio")
	p.livelli[2] = 1
	controlla(_colore(p) == "ffd75e", "con la fusione dell'elio e gialla")
	p.avviso = true
	controlla(_colore(p) == "ff8e62", "dall'avviso di fine vita e rossa")


func prova_del_sole() -> void:
	var p := _accesa(Classi.INTERMEDIA)
	p.e_la_run_del_sole = true
	for passo in 3:
		controlla(_colore(p) == "ff8a3d", "il Sole resta arancio (%d)" % passo)
		p.livelli[2] += 1
		p.avviso = passo > 0


func prova_della_soglia_dei_metalli() -> void:
	var p := _accesa(Classi.MASSICCIA, 0.0)
	p.livelli[2] = 1
	p.livelli[3] = 1
	controlla(_colore(p) == "6f8dff", "senza metalli la massiccia resta azzurra fino alla fine")
	controlla(_colore(p, false) == "ff8e62", "con la soglia spenta morirebbe rossa")
	for caso_ in [[69.0, "6f8dff"], [70.0, "ff8e62"], [200.0, "ff8e62"]]:
		var q := _accesa(Classi.MASSICCIA, caso_[0])
		q.livelli[3] = 1
		controlla(_colore(q) == caso_[1], "con %d punti il colore e %s" % [caso_[0], caso_[1]])
	# La metallicita che conta e quella dell'accensione: quella arrivata dopo, dal banco, non cambia la stella.
	var r := _accesa(Classi.MASSICCIA, 40.0)
	r.aggiungi_metallicita(100.0)
	r.livelli[3] = 1
	controlla(_colore(r) == "6f8dff", "la metallicita arrivata a run cominciata non conta")
	var i := _accesa(Classi.INTERMEDIA, 40.0)
	i.avviso = true
	controlla(_colore(i) == "ff8e62", "la soglia non tocca la stella di massa intermedia")


func prova_della_partita_ripresa() -> void:
	var p := _accesa(Classi.MASSICCIA, 80.0)
	p.livelli[2] = 3
	p.prodotto_dal_generatore[2] = NumeroGrande.da(50.0)
	var q := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(_colore(q) == _colore(p) and _colore(q) == "ffd75e", "riaprendo la stella ha il colore di prima")
	var prima: Dictionary = StellaCheInvecchia.spessori(p)
	var dopo: Dictionary = StellaCheInvecchia.spessori(q)
	controlla(vicini(dopo["cuore"], prima["cuore"]) and vicini(dopo["strati"][1], prima["strati"][1]),
		"e gli stessi spessori: %s e %s" % [prima, dopo])


# ---------- la frase della prima massiccia che muore rossa (R-COS-2110, R-COS-2111) ----------

## Una massiccia con quei punti di metallicita, portata alla fine.
func _massiccia_alla_fine(p: Partita, metalli: float) -> Partita:
	p.metallicita_totale = NumeroGrande.da(metalli)
	p.classe = Classi.MASSICCIA
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	for k in [1, 2, 3]:
		p.livelli[k] = 1
	p.avviso = true
	return p


## Il reset come lo fa la vista quando il giocatore c'e: la pagina della fine di quella stella.
func _reset_con_la_pagina(p: Partita) -> Dictionary:
	var stella := PaginaDellaFine.stato_della_stella(p)
	var r := p.fai_reset()
	return PaginaDellaFine.dopo_il_reset(p, r, stella)


func prova_della_frase_della_morte_rossa() -> void:
	var frase := PaginaDellaFine.FRASE_DELLA_MORTE_ROSSA
	var p := _massiccia_alla_fine(_partita_con({"arricchimento": 0}), 0.0)
	controlla(not frase in _reset_con_la_pagina(p)["frasi"], "azzurra fino alla fine: niente frase")
	var c := _reset_con_la_pagina(_massiccia_alla_fine(p, 100.0))
	controlla(frase in c["frasi"], "alla prima massiccia che muore rossa la pagina lo dice: %s" % [c["frasi"]])
	controlla(not p.morte_rossa_detta, "finche non e a schermo non e detta")
	# Una fine avvenuta da sola, senza pagina, la lascia a quella dopo.
	_massiccia_alla_fine(p, 100.0).fai_reset()
	controlla(p.fine_della_run.is_empty() and not p.morte_rossa_detta, "una fine da sola non la consuma")
	c = _reset_con_la_pagina(_massiccia_alla_fine(p, 100.0))
	controlla(frase in c["frasi"], "e la pagina dopo la dice")
	PaginaDellaFine.frasi_viste(p, c["frasi"])
	controlla(p.morte_rossa_detta, "letta una volta e detta")
	var q := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(q.morte_rossa_detta, "e il salvataggio lo ricorda")
	controlla(frase in q.fine_della_run["frasi"], "riaprendo sulla stessa pagina la frase c'e ancora")
	controlla(not frase in _reset_con_la_pagina(_massiccia_alla_fine(q, 100.0))["frasi"], "non si ripete")
	var i := _partita_con({"arricchimento": 0})
	i.classe = Classi.INTERMEDIA
	i._nuova_run()
	i.tieni_premuto(i.soglia_di_innesco() / R.TAP_AL_SECONDO)
	i.avviso = true
	controlla(not frase in _reset_con_la_pagina(i)["frasi"], "la frase e della massiccia, non di un'altra gigante rossa")


func prova_di_una_pagina_salvata_prima() -> void:
	# Una pagina della fine scritta quando la superficie era una parola, e senza spessori.
	for caso_ in [["azzurra", "9cbdff"], ["senza_metalli", "6f8dff"], ["arancione", "ff8a3d"]]:
		var c := PaginaDellaFine.aggiornata({"stella": {"superficie": caso_[0]}})
		var colore := ColoriDegliOggetti.colore_della_superficie(c["stella"]["superficie"]).to_html(false)
		controlla(colore == caso_[1], "la superficie \"%s\" di prima resta %s: %s" % [caso_[0], caso_[1], colore])
	var letta := PaginaDellaFine.aggiornata(JSON.parse_string(JSON.stringify(
		{"stella": {"superficie": StellaCheInvecchia.superficie(_accesa(Classi.MASSICCIA))}})))
	controlla(letta["stella"]["superficie"]["fase"] is int, "la fase riletta dal JSON torna un intero")
	# Anche aprendo il salvataggio: la pagina rimasta di prima si legge nella forma di adesso.
	var d := _accesa(Classi.MASSICCIA).a_dizionario()
	d["fine_della_run"] = {"stella": {"superficie": "azzurra"}}
	var p := Partita.da_dizionario(JSON.parse_string(JSON.stringify(d)))
	controlla(p.fine_della_run["stella"]["superficie"] is Dictionary, "caricando, la pagina di prima e aggiornata")


func prova_degli_spessori_all_accensione() -> void:
	var p := _accesa(Classi.MASSICCIA)
	var s := StellaCheInvecchia.spessori(p)
	controlla(s["strati"].size() == StratiDellaRun.stato(p)["strati"].size(), "uno spessore per ogni strato a schermo")
	controlla(vicini(s["cuore"], 0.24) and vicini(s["strati"][0], 0.76),
		"appena accesa il cuore e 0,24 e l'idrogeno il resto")
	p.livelli[1] = 1
	s = StellaCheInvecchia.spessori(p)
	controlla(s["strati"].size() == 2 and vicini(s["strati"][1], 0.05), "uno strato senza livelli e un filo di 0,05")


func prova_degli_spessori_all_avviso() -> void:
	# Le proporzioni di R-COS-2101 - R-COS-2103, dal fuori verso il cuore.
	var attesi := {
		Classi.MASSICCIA: [[0.19, 0.11, 0.10, 0.09, 0.09, 0.05], 0.37],
		Classi.MOLTO_MASSICCIA: [[0.42, 0.05, 0.06, 0.06, 0.06, 0.05], 0.30],
		Classi.INTERMEDIA: [[0.34, 0.05, 0.05], 0.56],
	}
	for classe in attesi:
		var p := _accesa(classe)
		for k in p.generatori():
			p.livelli[k] = 1
		p.avviso = true
		var s := StellaCheInvecchia.spessori(p)
		controlla(vicini(s["cuore"], attesi[classe][1]), "%s: il cuore all'avviso e %s" % [classe, s["cuore"]])
		var strati: Array = attesi[classe][0]
		controlla(s["strati"].size() == strati.size(), "%s: %d strati" % [classe, s["strati"].size()])
		for i in mini(strati.size(), s["strati"].size()):
			controlla(vicini(s["strati"][i], strati[i]), "%s: lo strato %d e %s" % [classe, i, s["strati"][i]])


func prova_delle_prime_stelle() -> void:
	# Una partita nuova: la prima run non ha le fusioni dal carbonio in poi, e la loro parte va al cuore.
	var p := Partita.new()
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	for k in p.generatori():
		p.livelli[k] = 1
	p.avviso = true
	var s := StellaCheInvecchia.spessori(p)
	controlla(p.classe == Classi.PRIME_STELLE and p.generatori() == [0, 1, 2],
		"la prima run e di una stella senza metalli, con due fusioni")
	controlla(vicini(s["strati"][0], 0.42) and vicini(s["strati"][1], 0.05) and vicini(s["cuore"], 0.53),
		"idrogeno 0,42, elio 0,05, e il cuore prende il resto: %s" % [s])


func prova_della_crescita_con_la_produzione() -> void:
	var p := _accesa(Classi.MASSICCIA)
	p.livelli[1] = 1
	p.livelli[2] = 1
	var soglia := p.soglia_di_fine_vita()
	p.prodotto_dal_generatore[2] = NumeroGrande.da(sqrt(1.0 + soglia) - 1.0)
	var s := StellaCheInvecchia.spessori(p)
	controlla(vicini(s["strati"][1], (0.05 + 0.11) / 2.0),
		"con log(1 + P) a meta di log(1 + S) lo strato e a meta: %s" % s["strati"][1])
	p.prodotto[p.prodotto_di_fine_vita()] = NumeroGrande.da(soglia * 10.0)
	controlla(vicini(StellaCheInvecchia.spessori(p)["cuore"], 0.37), "oltre la soglia il cuore non cresce piu")


## Una run giocata dal giocatore simulato, secondo per secondo: gli strati e il cuore non tornano mai indietro, solo
## l'idrogeno si stringe, e insieme fanno sempre 1.
func prova_che_nessuno_torni_indietro() -> void:
	for classe in [Classi.MASSICCIA, Classi.INTERMEDIA]:
		var p := _accesa(classe)
		var prima := StellaCheInvecchia.spessori(p)
		var indietro := 0
		var somma_sbagliata := 0
		for secondo in 2000:
			_compra_come_il_simulatore(p)
			p.avanza(1.0)
			var adesso := StellaCheInvecchia.spessori(p)
			if adesso["cuore"] < prima["cuore"] - 1e-12:
				indietro += 1
			for i in range(1, mini(prima["strati"].size(), adesso["strati"].size())):
				if adesso["strati"][i] < prima["strati"][i] - 1e-12:
					indietro += 1
			if not vicini(adesso["strati"].reduce(func(a, b): return a + b, 0.0) + adesso["cuore"], 1.0):
				somma_sbagliata += 1
			prima = adesso
			if p.avviso:
				break
		controlla(p.avviso, "%s: la run arriva all'avviso" % classe)
		controlla(indietro == 0 and somma_sbagliata == 0,
			"%s: %d passi indietro, %d somme diverse da 1" % [classe, indietro, somma_sbagliata])
		# Il disegno passa al conto gli strati che ha gia cercato: deve venire lo stesso.
		controlla(StratiDellaRun.stato_del_disegno(p)["spessori"] == StellaCheInvecchia.spessori(p),
			"%s: gli spessori del disegno sono quelli del conto" % classe)


func prova_della_stella_ferma_all_avviso() -> void:
	var p := _accesa(Classi.MOLTO_MASSICCIA)
	_gioca_fino_all_avviso(p)
	controlla(p.stella_ferma(), "la molto massiccia all'avviso si ferma")
	var s := StellaCheInvecchia.spessori(p)
	controlla(vicini(s["cuore"], 0.30) and vicini(s["strati"][0], 0.42) and _colore(p) == "9cbdff",
		"ferma, ha gli spessori finali e il suo colore: %s" % [s])


func prova_di_una_partita_ripresa() -> void:
	var p := _accesa(Classi.MASSICCIA, 45.0)
	_gioca_fino_a(p, p.secondi_di_run + 240.0)
	p.aggiungi_metallicita(100.0)
	var d: Dictionary = JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true))
	var q := Partita.da_dizionario(d)
	controlla(not p.avviso and p.livelli[2] > 0, "la partita e a meta run")
	for soglia in [false, true]:
		controlla(_colore(q, soglia) == _colore(p, soglia), "ripresa, il colore e lo stesso (soglia %s)" % soglia)
	var prima := StellaCheInvecchia.spessori(p)
	var dopo := StellaCheInvecchia.spessori(q)
	controlla(vicini(prima["cuore"], dopo["cuore"]) and prima["strati"].size() == dopo["strati"].size(),
		"ripresa, il cuore e lo stesso")
	for i in mini(prima["strati"].size(), dopo["strati"].size()):
		controlla(vicini(prima["strati"][i], dopo["strati"][i]), "ripresa, lo strato %d e lo stesso" % i)
	controlla(q.metallicita_all_accensione.a_float() == 45.0, "la metallicita dell'accensione torna")
	# Un salvataggio di prima non la ha: a stella accesa vale il totale, a stella spenta niente.
	d.erase("metallicita_all_accensione")
	controlla(Partita.da_dizionario(d).metallicita_all_accensione.a_float() == 145.0,
		"un salvataggio di prima, acceso, prende il totale che ha")
	d["fase"] = int(Partita.Fase.INNESCO)
	controlla(Partita.da_dizionario(d).metallicita_all_accensione.e_zero(), "uno di prima con la nube non ne ha")

extends "res://prove/base_delle_prove.gd"
## Le prove di Scegli la stella (R-COS-2118 - R-COS-2121) e della massa nell'intestazione della Run (R-COS-1906,
## R-COS-1912): le fasce dell'asse, i testi, il segno, il bottone in fondo, la schermata che dice tutto e l'inquadratura
## della camera. L'aspetto si guarda sui fotogrammi.


## Una partita che ha aperto tutte le classi, con questa metallicita totale.
func _partita_con_le_classi(totale: float) -> Partita:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(7)
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	return p


## L'asse (R-COS-1908): le fasce dall'alto, ognuna comincia dove finisce la sua sotto, dal 40 allo 0,013.
func prova_delle_fasce_dell_asse() -> void:
	var fasce: Array = Classi.FASCE_DELL_ASSE
	controlla(fasce.size() == 5, "cinque fasce: tre classi, la nana rossa, la nube")
	controlla(fasce[0]["id"] == Classi.MOLTO_MASSICCIA and fasce[4]["id"] == Classi.NUBE_TROPPO_PICCOLA, "dalla piu grande alla nube")
	for i in fasce.size() - 1:
		controlla(is_equal_approx(fasce[i]["da"], fasce[i + 1]["a"]), "la fascia %d comincia dove finisce quella sotto" % i)
	controlla(fasce[0]["a"] == 40.0 and fasce[4]["da"] == 0.013, "dal 40 allo 0,013")
	controlla(Classi.nome_breve(Classi.MOLTO_MASSICCIA) == "Molto massiccia" and Classi.nome_breve(Classi.INTERMEDIA) == "Intermedia",
		"i nomi brevi delle fasce")
	# Il confine tra le due massicce e quello delle masse del gioco (R-COS-557).
	controlla(Classi.fascia(Classi.MASSICCIA)[1] == Classi.fascia_dell_asse(Classi.MOLTO_MASSICCIA)["da"], "il confine e a 25")


## Le masse scritte (R-COS-1908, R-COS-1912): virgola italiana, tonde senza decimali, le piccole con due o tre cifre.
func prova_delle_masse_scritte() -> void:
	controlla(Stile.massa_solare(26.83) == "26,8", "26,8: %s" % Stile.massa_solare(26.83))
	controlla(Stile.massa_solare(2.0) == "2" and Stile.massa_solare(40.0) == "40", "le tonde senza decimali")
	controlla(Stile.massa_solare(0.4) == "0,4" and Stile.massa_solare(0.08) == "0,08" and Stile.massa_solare(0.013) == "0,013",
		"le piccole: 0,4 / 0,08 / 0,013")


## La massa in cima all'elenco degli elementi (R-COS-2425): quella della stella di questa run, e il segno sulla fascia.
func prova_della_massa_nell_intestazione() -> void:
	var p := _partita_con_le_classi(244.0)
	p.classe = Classi.MOLTO_MASSICCIA
	controlla(IntestazioneDellaRun.sotto(p) == "26,8 masse solari", "molto massiccia a 244: %s" % IntestazioneDellaRun.sotto(p))
	p.classe = Classi.MASSICCIA
	controlla(IntestazioneDellaRun.sotto(p) == "14,5 masse solari", "massiccia a 244: %s" % IntestazioneDellaRun.sotto(p))
	p.classe = Classi.INTERMEDIA
	controlla(IntestazioneDellaRun.sotto(p) == "2 masse solari", "l'intermedia vale sempre 2")
	controlla(Classi.fascia_della_riga(Classi.MASSICCIA) == [13.0, 25.0] and Classi.fascia_della_riga(Classi.MOLTO_MASSICCIA) == [25.0, 40.0],
		"le fasce della barretta: 13-25 e 25-40, come nel gioco")
	controlla(Classi.fascia_della_riga(Classi.INTERMEDIA) == [0.4, 8.0], "la fascia dell'intermedia: 0,4-8")
	var molto := Censimento.massa(Classi.MOLTO_MASSICCIA, 244.0)
	# Il segno: sale con la massa nelle massicce, resta fermo nell'intermedia, e sta sempre dentro la barra.
	var a := Classi.posizione_nella_fascia(Classi.MASSICCIA, Censimento.massa(Classi.MASSICCIA, 0.0))
	var b := Classi.posizione_nella_fascia(Classi.MASSICCIA, Censimento.massa(Classi.MASSICCIA, 1000.0))
	var c := Classi.posizione_nella_fascia(Classi.MASSICCIA, Censimento.massa(Classi.MASSICCIA, 1e6))
	controlla(a == 0.0 and b > 0.4 and b < 0.6 and c == 1.0, "il segno della massiccia: %.2f, %.2f, %.2f" % [a, b, c])
	var i0 := Classi.posizione_nella_fascia(Classi.INTERMEDIA, Censimento.massa(Classi.INTERMEDIA, 0.0))
	var i1 := Classi.posizione_nella_fascia(Classi.INTERMEDIA, Censimento.massa(Classi.INTERMEDIA, 1e6))
	controlla(i0 == i1 and i0 > 0.0 and i0 < 1.0, "il segno dell'intermedia sta fermo dentro la fascia: %.2f" % i0)
	# La molto massiccia a 244: 12% della fascia, come nel disegno scelto.
	controlla(absf(Classi.posizione_nella_fascia(Classi.MOLTO_MASSICCIA, molto) - 0.12) < 0.01, "il segno della molto massiccia a 244")


## L'inquadratura della camera (R-COS-1912): sull'altezza se la scena e piu larga che alta, sulla larghezza se e piu alta.
func prova_dell_inquadratura_della_camera() -> void:
	var larga := Stella.inquadratura(1000.0, 500.0)
	var alta := Stella.inquadratura(500.0, 1000.0)
	var quadrata := Stella.inquadratura(700.0, 700.0)
	controlla(larga["keep"] == Camera3D.KEEP_HEIGHT and larga["fov"] == 40.0, "la scena larga misura sull'altezza, come prima")
	controlla(alta["keep"] == Camera3D.KEEP_WIDTH and alta["fov"] == 40.0, "la scena alta misura sulla larghezza")
	controlla(quadrata["keep"] == Camera3D.KEEP_HEIGHT and quadrata["fov"] == 40.0, "a scena quadrata resta com'e: non salta")
	# Quanto vede la camera di lato, a pari distanza: la meta della larghezza e tan(fov/2) per la distanza se l'angolo e
	# sulla larghezza, tan(fov/2) per l'aspetto se e sull'altezza. Nella scena alta la stella deve entrare come in una
	# scena quadrata, non come sull'altezza (che vedrebbe solo la meta).
	var mezza_larghezza_alta := tan(deg_to_rad(alta["fov"]) / 2.0)
	var mezza_larghezza_se_sull_altezza := tan(deg_to_rad(alta["fov"]) / 2.0) * (500.0 / 1000.0)
	controlla(mezza_larghezza_alta > mezza_larghezza_se_sull_altezza * 1.9,
		"nella scena alta la camera vede il doppio in larghezza di prima")


## Il bottone in fondo (R-COS-1909) e la seconda riga di ogni fascia (R-COS-1908).
func prova_del_bottone_e_delle_righe() -> void:
	var p := _partita_con_le_classi(244.0)
	p.classe = Classi.MASSICCIA
	var t := SceltaDellaStella.testo_del_bottone(p, Classi.MASSICCIA)
	controlla(t["testo"] == "Ancora la massiccia" and t["attivo"], "sulla classe di adesso: Ancora la massiccia")
	t = SceltaDellaStella.testo_del_bottone(p, Classi.MOLTO_MASSICCIA)
	controlla(t["testo"] == "Accendi la molto massiccia" and t["attivo"], "sulle altre: Accendi")
	t = SceltaDellaStella.testo_del_bottone(p, Classi.INTERMEDIA)
	controlla(t["testo"] == "Accendi l'intermedia", "l'articolo dell'intermedia: %s" % t["testo"])
	t = SceltaDellaStella.testo_del_bottone(p, Classi.NANA_ROSSA)
	controlla(not t["attivo"], "la nana rossa non si accende")
	t = SceltaDellaStella.testo_del_bottone(p, Classi.NUBE_TROPPO_PICCOLA)
	controlla(t["testo"] == "Prova questa nube" and t["attivo"], "la nube si prova all'inizio della run: %s" % t["testo"])
	p.idrogeno_dei_tap = 5.0
	t = SceltaDellaStella.testo_del_bottone(p, Classi.NUBE_TROPPO_PICCOLA)
	controlla(not t["attivo"], "a run partita la nube non si prova")
	p.idrogeno_dei_tap = 0.0
	# Le righe: l'ultima durata se c'e, altrimenti che la massa sale con la metallicita, o che e fissa.
	controlla(SceltaDellaStella.riga_della_fascia(p, Classi.MASSICCIA) == "14,5 · sale con la metallicità totale",
		"senza durata: %s" % SceltaDellaStella.riga_della_fascia(p, Classi.MASSICCIA))
	p.ultime_durate[Classi.MASSICCIA] = 4.7
	controlla(SceltaDellaStella.riga_della_fascia(p, Classi.MASSICCIA) == "14,5 · ultima run 4,7 min",
		"con la durata: %s" % SceltaDellaStella.riga_della_fascia(p, Classi.MASSICCIA))
	controlla(SceltaDellaStella.riga_della_fascia(p, Classi.INTERMEDIA) == "2 · sempre questa massa", "l'intermedia ha la massa fissa")
	controlla("non si gioca" in SceltaDellaStella.riga_della_fascia(p, Classi.NANA_ROSSA), "la nana rossa dice che non si gioca")


## Le frasi che Scegli la stella deve dire con questa fascia accesa (R-COS-2119).
func _attese_della_fascia(p: Partita, id: String) -> Array:
	if id == Classi.NANA_ROSSA:
		return ["Nana rossa", "da 0,08 a 0,4 masse solari", "da un decimo a quasi metà del Sole", "Non si gioca", "vive più dell'universo",
			"La nana rossa non si gioca"]
	if id == Classi.NUBE_TROPPO_PICCOLA:
		return [Classi.NUBE["nome"], "sotto 0,08 masse solari, fino a 13 masse di Giove", "Una nana bruna giovane è larga da 2 a 6 volte Giove", Classi.NUBE["testo"],
			"Lascia", Nomi.voce("Nana bruna"), "manca", "Prova questa nube"]
	var pr := Classi.profilo(id)
	var attese := [pr["nome"], "nasce da %s masse solari" % Stile.massa_solare(Censimento.massa(id, p.metallicita_totale.a_float())),
		pr["tipo"], Nomi.nel_testo(pr["testo_del_finale"]).trim_prefix("Dopo l'avviso"), "Dopo l'avviso", "Lascia",
		Nomi.voce(pr["voce_del_resto"]), "Elementi", SceltaDellaStella.elementi_in_tasselli(Classi.elementi_della_classe(id)),
		"Nell'albero", SceltaDellaStella.testo_del_bottone(p, id)["testo"]]
	# A 244 di metallicita totale la massiccia nasce da 14,5 masse solari e la molto massiccia da 26,8.
	var larghezze := {Classi.INTERMEDIA: "1,6", Classi.MASSICCIA: "4,9", Classi.MOLTO_MASSICCIA: "6,8"}
	attese.append("Appena accesa è larga %s volte il Sole" % larghezze[id])
	var copie := p.album.copie_di(pr["voce_del_resto"])
	attese.append("manca" if copie == 0 else "nell'album ×%d" % copie)
	if p.ultime_durate.has(id):
		attese.append("l'ultima: %s min fino all'avviso" % Stile.decimale(p.ultime_durate[id]))
	else:
		attese.append("sempre questa massa" if Classi.fascia(id).is_empty() else "la massa sale con la metallicità totale")
	if pr["finale"] == Classi.CATTURA_LENTA:
		attese += ["Cattura lenta", SceltaDellaStella.elementi_in_tasselli(CatturaLenta.ELEMENTI)]
	return attese


## Scegli la stella a tutto schermo dice tutto cio che diceva la finestra di prima, per ogni classe e per ogni compagno
## (R-COS-2119, R-COS-2121); il bottone accende la fascia scelta e la schermata si chiude.
func prova_che_scegli_la_stella_dica_tutto() -> void:
	var p := _partita_con_le_classi(244.0)
	p.ultime_durate[Classi.MASSICCIA] = 10.9
	p.album.copie["Stella di neutroni"] = 20
	p.album.copie[Compagno.NANA_CO] = 4
	p.classe = Classi.MASSICCIA
	var ui := _interfaccia_con_le_finestre(p)
	var finestre := ui.finestre
	ui.apri_la_scelta()
	var pagina := _pagina_di(ui)
	controlla(pagina != null and finestre.aperta() and finestre.a_tutto_schermo(), "Scegli la stella e a tutto schermo")
	var fasce := SceltaDellaStella.fasce(p)
	controlla(fasce.size() == 5 and pagina.asse.bersagli.size() == 5, "un corpo per ogni fascia: %s" % [fasce])
	# A schermata ferma le figure non si ridisegnano: un riquadro 3D, entrando in scena, si rimette da se a disegnare
	# sempre, e la sfera lo riporta fermo.
	for i in 3:
		await prove.process_frame
	for sfera in pagina.find_children("*", "SubViewport", true, false):
		controlla(sfera.render_target_update_mode != SubViewport.UPDATE_ALWAYS, "nessuna figura si disegna sempre")
	for id in fasce:
		pagina.asse.bersagli[id].pressed.emit()
		var scritte := _scritte(pagina)
		controlla(scritte.contains("Scegli la stella") and scritte.contains(SceltaDellaStella.massa_sull_asse(p, id)),
			"%s: il titolo e la massa sull'asse" % id)
		for attesa in _attese_della_fascia(p, id):
			controlla(scritte.contains(attesa), "%s: manca \"%s\"" % [id, attesa])
		controlla(pagina.bottone.disabled != SceltaDellaStella.testo_del_bottone(p, id)["attivo"], "%s: il bottone" % id)
		var minimo: Vector2 = pagina.asse.bersagli[id].size
		controlla(minimo.x >= Stile.MISURA_DEL_TOCCO and minimo.y >= Stile.MISURA_DEL_TOCCO, "%s: il corpo si tocca" % id)
	# I compagni: ognuno, toccato, dice il suo nome e che cosa fa, con le copie o il perche non c'e.
	controlla(pagina.compagno.caselle.size() == Compagno.RESTI.size() + 1, "Nessuno e tutti i resti")
	for resto in Compagno.RESTI + [""]:
		pagina.compagno.caselle[resto].pressed.emit()
		var scritte := _scritte(pagina.compagno)
		controlla(scritte.contains("Accanto alla stella") and scritte.contains(Nomi.nel_testo(Compagno.CHE_COSA_FA[resto])),
			"che cosa fa %s" % resto)
		if resto == "":
			controlla(scritte.contains("Nessuno"), "Nessuno")
		else:
			var copie := p.album.copie_di(resto)
			controlla(scritte.contains(Nomi.voce(resto)), "il nome di %s" % resto)
			# Le copie sotto il suo corpo, non altrove nella fila.
			var sotto := _scritte(pagina.compagno.caselle[resto])
			controlla(sotto.contains("non ancora nell'album" if copie == 0 else "×%d" % copie), "le copie di %s: %s" % [resto, sotto])
	pagina.compagno.caselle[Compagno.NANA_CO].pressed.emit()
	pagina.asse.bersagli[Classi.INTERMEDIA].pressed.emit()
	await _aspetta_il_bottone()
	pagina.bottone.pressed.emit()
	controlla(p.classe == Classi.INTERMEDIA and not finestre.aperta(), "il bottone accende l'intermedia e chiude")
	_chiudi(ui)


## Un'interfaccia con le sue finestre nell'albero dei nodi: basta per aprire Scegli la stella.
func _interfaccia_con_le_finestre(p: Partita) -> Interfaccia:
	var finestre := Finestre.new()
	prove.root.add_child(finestre)
	return Interfaccia.new(p, finestre)


func _chiudi(ui: Interfaccia) -> void:
	var finestre := ui.finestre
	ui.free()
	finestre.free()


## La schermata aperta adesso, o null.
func _pagina_di(ui: Interfaccia) -> PaginaDellaScelta:
	for figlio in ui.finestre.get_children():
		if figlio is PaginaDellaScelta and not figlio.is_queued_for_deletion():
			return figlio
	return null


## Il tempo in cui, appena aperta la schermata, il bottone in fondo non ascolta.
func _aspetta_il_bottone() -> void:
	var fino := Time.get_ticks_msec() + int(Stile.SECONDI_PRIMA_DEL_BOTTONE_DI_PAGINA * 1000.0)
	while Time.get_ticks_msec() <= fino:
		await prove.process_frame


## Il doppio tocco su "Nuova stella" o "Scegli la stella": il secondo cade sul bottone in fondo, e non accende niente.
func prova_che_il_secondo_tocco_non_accenda_la_stella() -> void:
	var p := _partita_con_le_classi(244.0)
	p.classe = Classi.MASSICCIA
	var ui := _interfaccia_con_le_finestre(p)
	ui.apri_la_scelta(Classi.INTERMEDIA)
	var pagina := _pagina_di(ui)
	pagina.bottone.pressed.emit()
	controlla(p.classe == Classi.MASSICCIA and ui.finestre.a_tutto_schermo(), "appena aperta, il bottone non fa niente")
	await _aspetta_il_bottone()
	pagina.bottone.pressed.emit()
	controlla(p.classe == Classi.INTERMEDIA and not ui.finestre.aperta(), "un attimo dopo accende e chiude")
	_chiudi(ui)


## La nube (R-COS-2119, R-COS-2120): il bottone comincia la sua prova, la classe resta quella di prima, e a run partita
## il dettaglio dice perche non si puo.
func prova_della_nube_nella_schermata() -> void:
	var p := _partita_con_le_classi(244.0)
	p.classe = Classi.MASSICCIA
	var ui := _interfaccia_con_le_finestre(p)
	var frase := "La prova si fa prima del primo tocco"
	p.idrogeno_dei_tap = 5.0
	ui.apri_la_scelta(Classi.NUBE_TROPPO_PICCOLA)
	controlla(_scritte(_pagina_di(ui)).contains(frase), "a run partita dice che la prova si fa prima")
	ui.finestre.chiudi()
	p.idrogeno_dei_tap = 0.0
	ui.apri_la_scelta(Classi.NUBE_TROPPO_PICCOLA)
	var pagina := _pagina_di(ui)
	controlla(not _scritte(pagina).contains(frase), "all'inizio della run la frase non c'e")
	await _aspetta_il_bottone()
	pagina.bottone.pressed.emit()
	controlla(p.nube_piccola != null and p.classe == Classi.MASSICCIA and not ui.finestre.aperta(),
		"il bottone prova la nube, non accende una stella, e chiude")
	_chiudi(ui)


## Il compagno scelto compare in grande accanto alla stella (R-COS-2121), anche se era gia al posto.
func prova_del_compagno_accanto_alla_stella() -> void:
	var p := _partita_con_le_classi(244.0)
	p.album.copie[Compagno.NANA_CO] = 4
	var ui := _interfaccia_con_le_finestre(p)
	ui.apri_la_scelta()
	var pagina := _pagina_di(ui)
	controlla(pagina._accanto.get_child_count() == 0, "con Nessuno accanto alla stella non c'e niente")
	pagina.compagno.caselle[Compagno.NANA_CO].pressed.emit()
	var accanto := pagina._accanto.get_children()
	controlla(accanto.size() == 1 and accanto[0] is TextureRect and accanto[0].size == Stile.POSTO_DEL_COMPAGNO_ACCANTO.size,
		"il compagno scelto e in grande accanto alla stella")
	ui.finestre.chiudi()
	ui.apri_la_scelta()
	controlla(_pagina_di(ui)._accanto.get_child_count() == 1, "riaperta, il compagno al posto c'e")
	_pagina_di(ui).compagno.caselle[""].pressed.emit()
	controlla(_pagina_di(ui)._accanto.get_child_count() == 0, "con Nessuno se ne va")
	_chiudi(ui)


## Pulsar e buco nero dicono "Dal capitolo 5" sotto il loro corpo prima del capitolo 5, e gli altri no.
func prova_del_compagno_prima_del_capitolo_5() -> void:
	for capitolo in [3, 5]:
		var p := _partita_di_oggi()
		p.apri_il_capitolo(capitolo)
		var ui := _interfaccia_con_le_finestre(p)
		ui.apri_la_scelta()
		var caselle := _pagina_di(ui).compagno.caselle
		for resto in Compagno.RESTI:
			var sotto := _scritte(caselle[resto]).replace("\u00a0", " ")
			var aspetta: bool = capitolo == 3 and resto in [Compagno.PULSAR, Compagno.BUCO_NERO]
			controlla(sotto.contains("Dal capitolo 5") == aspetta, "capitolo %d, %s: \"%s\"" % [capitolo, resto, sotto])
		_chiudi(ui)


## Una finestra aperta fa aspettare la schermata, e la schermata fa aspettare una finestra.
func prova_che_la_schermata_aspetti_il_suo_turno() -> void:
	var ui := _interfaccia_con_le_finestre(_partita_con_le_classi(244.0))
	ui.finestre.apri([Stile.testo("Prima")])
	ui.apri_la_scelta()
	controlla(_pagina_di(ui) == null and not ui.finestre.a_tutto_schermo(), "con una finestra aperta la schermata aspetta")
	ui.finestre.chiudi()
	controlla(_pagina_di(ui) != null and ui.finestre.a_tutto_schermo(), "chiusa la finestra, si apre")
	ui.finestre.apri([Stile.testo("La finestra in coda")])
	controlla(not ui.finestre._finestra.visible, "con la schermata aperta la finestra aspetta")
	ui.finestre.chiudi()
	controlla(not ui.finestre.a_tutto_schermo() and ui.finestre._finestra.visible
		and _scritte(ui.finestre._finestra).contains("La finestra in coda"), "chiusa la schermata, si apre la finestra")
	# La finestra si misura al fotogramma dopo: si lascia finire prima di toglierla.
	for i in 2:
		await prove.process_frame
	_chiudi(ui)


## Sotto la schermata la stella della Run non si vede, e non si disegna.
func prova_che_sotto_la_schermata_la_stella_della_run_non_si_disegni() -> void:
	# La scena del gioco intera, sui file di prova: come aprirla lo sanno le prove del salvataggio.
	var aiuti = load("res://prove/prove_del_salvataggio.gd").new(prove)
	aiuti._pulisci()
	var p := _partita_con_le_classi(244.0)
	p.prologo = Prologo.gia_fatto(false)
	Salvataggio.salva_in(aiuti.PERCORSO, p, Time.get_unix_time_from_system())
	var scena: Node = await aiuti._apri_la_scena()
	scena.finestre.chiudi_tutte()
	scena.mostra("Run")
	controlla(scena._contenitore_della_stella.visible, "nella Run la stella si vede")
	scena.interfaccia.apri_la_scelta()
	for i in 2:
		await prove.process_frame
	controlla(scena.finestre.a_tutto_schermo() and not scena._contenitore_della_stella.visible,
		"sotto Scegli la stella la stella della Run non si disegna")
	controlla(not scena.interfaccia.compagno_a_schermo.visible, "e il compagno nemmeno")
	var grande: SferaAFacce = scena.finestre._pagina._grande
	var giri := 0
	for i in 10:
		var prima := grande._corpo.rotation.y
		grande._process(1.0 / 60.0)
		giri += int(grande._corpo.rotation.y != prima)
	controlla(giri == 10, "la stella scelta gira a ogni fotogramma (R-COS-2431): %d su 10" % giri)
	scena.finestre.chiudi()
	for i in 2:
		await prove.process_frame
	controlla(scena._contenitore_della_stella.visible, "chiusa la schermata, torna")
	aiuti._chiudi_la_scena(scena)


## La larghezza di una stella appena accesa (F-COS-2194): i valori del fatto alle sue masse (il 13 la tabella del
## gioco non l'ha, e torna lo stesso), in mezzo cresce sempre, e fuori resta ferma.
func prova_della_larghezza_alla_nascita() -> void:
	for attesa in [[2.0, 1.61], [13.0, 4.58], [16.0, 5.14], [20.0, 5.80], [25.0, 6.56], [32.0, 7.51], [40.0, 8.50]]:
		var larga := Classi.larghezza_alla_nascita(attesa[0])
		controlla(absf(larga - attesa[1]) < 0.01, "a %s masse solari: %f" % [attesa[0], larga])
	var prima := 0.0
	for massa in range(2, 41):
		var larga := Classi.larghezza_alla_nascita(massa)
		controlla(larga > prima, "a %d masse solari e piu larga che a %d" % [massa, massa - 1])
		prima = larga
	controlla(Classi.larghezza_alla_nascita(1.0) == Classi.larghezza_alla_nascita(2.0), "sotto la tabella resta ferma")
	controlla(Classi.larghezza_alla_nascita(60.0) == Classi.larghezza_alla_nascita(40.0), "sopra la tabella resta ferma")


## Il dettaglio (R-COS-2119): le stesse parole per ogni classe, la cattura lenta a parte per l'intermedia.
func prova_del_dettaglio() -> void:
	var p := _partita_con_le_classi(244.0)
	var ui := Interfaccia.new(p, null)
	for id in Classi.ORDINE:
		var pezzi := SceltaDellaStella.dettaglio_della_fascia(ui, id)
		controlla(pezzi.size() >= 6, "il dettaglio di %s ha la testa e le righe: %d pezzi" % [id, pezzi.size()])
		for pezzo in pezzi:
			pezzo.free()
	var intermedia := SceltaDellaStella.dettaglio_della_fascia(ui, Classi.INTERMEDIA)
	var massiccia := SceltaDellaStella.dettaglio_della_fascia(ui, Classi.MASSICCIA)
	controlla(intermedia.size() == massiccia.size() + 1, "l'intermedia ha la riga in piu della cattura lenta")
	for pezzo in intermedia + massiccia:
		pezzo.free()
	ui.free()
	# Gli elementi: la massiccia fa fino al ferro, l'intermedia solo fino all'elio fuso (carbonio e ossigeno, R-COS-221).
	var delle_massicce := Classi.elementi_della_classe(Classi.MASSICCIA)
	var dell_intermedia := Classi.elementi_della_classe(Classi.INTERMEDIA)
	controlla("ferro" in delle_massicce and "idrogeno" in delle_massicce, "la massiccia arriva al ferro")
	controlla(not "ferro" in dell_intermedia and "carbonio" in dell_intermedia and "fluoro" in dell_intermedia,
		"l'intermedia no, e fa anche il fluoro (R-COS-526)")

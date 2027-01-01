extends "res://prove/base_delle_prove.gd"
## Le prove della tavola e degli album: la barra che si riempie, la tavola, gli album e la scorta d'elio della
## riga del litio. Divise da prove.gd il 2026-11-23 (A-GEN-090): il testo delle prove e quello di prima.
##
## I numeri che vengono dal simulatore (R-GEN-318) li scrive il simulatore nel file dei casi (A-GEN-088), con
## tools/cosmo_casi_di_prova.py, e qui si leggono con caso("tavola_e_album/voci_rare") (il tentativo entro cui ha la
## prima copia meta dei giocatori) e caso("tavola_e_album/scorta_del_litio") (la scorta d'elio della riga del litio
## all'accensione). Le chiamate del simulatore che li danno sono in tools/cosmo/casi_di_prova/tavola_e_album.py.


# ---------- la barra che si riempie (R-GEN-332, R-GEN-333) ----------

func _nomi(voci: Array) -> Array:
	return voci.map(func(v): return v["nome"])


func prove_della_barra() -> void:
	var p := _partita_di_oggi()
	var voci := p.barra.voci(p.primo_reset_fatto())
	controlla(_nomi(voci) == ["Run", "Album", "Tavola"], "alla partenza la barra ha Run, Album e Tavola")
	controlla(not voci[0]["pallino"] and voci[1]["pallino"] and voci[2]["pallino"],
		"alla partenza il pallino e su Album e Tavola, non sulla Run")
	p.barra.apri("Tavola")
	controlla(not p.barra.voci(false)[2]["pallino"], "aperta la Tavola, il suo pallino sparisce")
	p.tieni_premuto(50.0)
	p.fai_reset()
	voci = p.barra.voci(p.primo_reset_fatto())
	controlla(_nomi(voci) == ["Run", "Albero", "Album", "Tavola"], "dopo il primo reset compare l'Albero, al suo posto")
	controlla(voci[1]["pallino"] and voci[2]["pallino"] and not voci[3]["pallino"],
		"l'Albero nuovo ha il pallino; l'Album non ancora aperto lo tiene")
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(not riletta.barra.voci(true)[3]["pallino"], "la voce aperta resta aperta dopo il salvataggio")


# ---------- la tavola (R-GEN-067, R-GEN-242, R-GEN-237) ----------

func prove_della_tavola() -> void:
	var soglia := 1000.0
	controlla(Tavola.livello(NumeroGrande.da(999.0), soglia) == 0, "sotto la soglia il livello e 0")
	controlla(Tavola.livello(NumeroGrande.da(1000.0 * (1.0 - 1e-13)), soglia) == 1, "a un soffio dalla soglia il livello e 1")
	controlla(Tavola.livello(NumeroGrande.da(3999.0), soglia) == 1, "sotto 4 volte la soglia il livello e 1")
	controlla(Tavola.livello(NumeroGrande.da(4000.0), soglia) == 2, "a 4 volte la soglia il livello e 2")
	controlla(Tavola.livello(NumeroGrande.da(25000.0), soglia) == 5, "a 25 volte la soglia il livello e 5, la prima tappa")
	controlla(Tavola.livello(NumeroGrande.da(1e300).per(1e10), 1e300) == 100000, "un totale oltre 10^308 da il suo livello")
	controlla(Tavola.prossima_tappa(0) == 5 and Tavola.prossima_tappa(4) == 5 and Tavola.prossima_tappa(5) == 10,
		"le tappe sono ai livelli 5, 10, 15")
	# Contare le soglie una per una, come il controllo 13 della verifica del simulatore.
	var uguali := true
	for i in 400:
		var totale := NumeroGrande.da(soglia * pow(1.037, i))
		var contato := 0
		while totale.almeno(Tavola.totale_del_livello(soglia, contato + 1)):
			contato += 1
		if contato != Tavola.livello(totale, soglia):
			uguali = false
	controlla(uguali, "il livello con la radice e quello contato soglia per soglia coincidono")
	# Una partita nuova, alla partenza: l'albero degli elementi con i soli nodi aperti dall'inizio.
	var p := Partita.new()
	var stati := {}
	for c in Tavola.caselle(p):
		stati[c["elemento"]] = c["stato"]
	controlla(stati["idrogeno"] == Tavola.Stato.APERTA and stati["litio"] == Tavola.Stato.APERTA,
		"alla partenza idrogeno, elio e litio sono accesi (R-GEN-068)")
	controlla(stati["carbonio"] == Tavola.Stato.SAGOMA, "il carbonio e una sagoma finche non nasce")
	controlla(stati["fluoro"] == Tavola.Stato.CHIUSA, "il fluoro, del capitolo 2, e chiuso")
	p.tieni_premuto(50.0)
	controlla(not Tavola.aperta(p, "carbonio"), "a stella accesa il carbonio non c'e ancora")
	p.prodotto["carbonio"] = NumeroGrande.da(1.0)
	p.avanza(0.001)
	controlla(Tavola.aperta(p, "carbonio"), "il primo carbonio apre lo strato 1")
	controlla(Tavola.livello_di(p, "carbonio") == 0, "durante la run il livello non sale: sale al reset (R-COS-550)")
	var scheda := Tavola.scheda(p, "ferro")
	controlla(scheda["nome"] == "{26} l'ultima cenere", "il nome e il numero di protoni piu il soprannome")
	controlla(Tavola.righe(p, "cloro").is_empty(), "il cloro ha la riga vuota (R-COS-201)")


# ---------- gli album (R-GEN-240, R-GEN-170, R-COS-755, R-COS-539) ----------

func prove_degli_album() -> void:
	var p := _partita_di_oggi()
	p.album.caso.seed = 7
	controlla(p.album.copie_di("Deuterio") == 1 and p.album.aperto("Isotopi"),
		"alla partenza Isotopi e aperto, con le quattro voci del prologo (R-COS-002)")
	controlla(not p.album.aperto("Destini stellari"), "Destini stellari e chiuso fino alla sua prima voce (R-COS-755)")
	p.tieni_premuto(50.0)
	p.compra(0, 3)
	p.compra(1, 3)
	p.prodotto["carbonio"] = NumeroGrande.da(1.0)
	p.avanza(1.0)
	p.avanza(1.0)
	controlla(p.album.copie_di("Carbonio-12") == 1, "il primo carbonio da una copia di Carbonio-12, una sola per run")
	var accrescimento_prima := p.produzione_al_secondo(0).a_float()
	var riepilogo := p.fai_reset()
	controlla("Resto di supernova" in riepilogo["voci"] and p.album.aperto("Destini stellari"),
		"la prima supernova apre Destini stellari con il Resto di supernova")
	controlla(p.album.copie_di("Ferro-56") == 2 and p.album.copie_di("Stella di neutroni") == 1,
		"la supernova da Nichel-56, Cobalto-56, Ferro-56 e la Stella di neutroni; la luce della supernova completa da una copia in piu (R-COS-548)")
	var strati: int = p.album.strati_dell_album("Destini stellari")
	controlla(vicini(p.album.accrescimento, 1.0 + strati / 38.0), "il bonus di Destini stellari: 1 + strati / 38")
	p.tieni_premuto(50.0)
	p.compra(0, 3)
	controlla(vicini(p.produzione_al_secondo(0).a_float(), accrescimento_prima * p.album.accrescimento),
		"dalla run dopo l'accrescimento produce di piu, per il bonus")
	p.prodotto["carbonio"] = NumeroGrande.da(1.0)
	p.avanza(1.0)
	controlla(p.album.copie_di("Carbonio-12") == 2, "nella run nuova il carbonio da un'altra copia")
	for i in 2:
		p.tieni_premuto(50.0)
		p.fai_reset()
	controlla(p.album.strati_di("Resto di supernova") == 2, "alla terza copia si apre lo strato 2")
	controlla(p.album.strati_di("Carbonio-12") == 1, "con due copie lo strato 2 resta chiuso")
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(riletta.album.copie == p.album.copie and riletta.album.falliti == p.album.falliti,
		"copie e garanzia passano dal salvataggio")
	controlla(vicini(riletta.album.accrescimento, p.album.accrescimento), "il bonus della run passa dal salvataggio")
	# La garanzia: con partenza 5% e passo 5% la probabilita arriva al 100% al tentativo 20.
	var a := Album.new()
	a.falliti["Titanio-44"] = 19
	controlla(vicini(a.probabilita("Titanio-44"), 1.0), "dopo 19 tentativi a vuoto la voce arriva di sicuro")
	# Il caso contro il simulatore: il tentativo entro cui meta dei giocatori ha la prima, la seconda e la terza copia.
	# Il simulatore non tira a sorte: da ogni copia al tentativo mediano (R-COS-541). Il prototipo tira a sorte, quindi
	# un giocatore solo puo avere una copia prima o dopo il simulatore (A-COS-212); a meta dei giocatori i due tornano.
	var attesi: Dictionary = caso("tavola_e_album/voci_rare")
	for voce in attesi:
		var copie_guardate: int = attesi[voce].size()
		# tentativi[k]: per ogni giocatore, il tentativo in cui arriva la copia k + 1.
		var tentativi := []
		for k in copie_guardate:
			tentativi.append([])
		for giocatore in 2000:
			var album := Album.new()
			album.caso.seed = giocatore
			var n := 0
			while album.copie_di(voce) < copie_guardate:
				var prima := album.copie_di(voce)
				album.al_reset()
				n += 1
				if album.copie_di(voce) > prima:
					tentativi[prima].append(n)
		for k in copie_guardate:
			tentativi[k].sort()
			controlla(tentativi[k][999] == int(attesi[voce][k]),
				"%s: meta dei giocatori ha la copia %d entro il tentativo %d, il simulatore dice %d" % [
				voce, k + 1, tentativi[k][999], attesi[voce][k]])
		controlla(tentativi[0][-1] <= 20, "%s: nessun giocatore aspetta oltre la garanzia" % voce)


# ---------- la scorta d'elio della riga del litio (prompt 67, Proposta) ----------

## Una partita con queste copie di litio e i nodi dati, accesa con l'innesco tenuto premuto.
func _accesa_con_litio(copie: int, nodi: Dictionary = {}) -> Partita:
	var p := _partita_con(nodi)
	p.album.copie["Elementi:litio"] = copie
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	return p


func prove_della_scorta_del_litio() -> void:
	# Le scorte del simulatore (scorta_del_litio): per ognuna le copie di litio, i livelli dell'Arricchimento chimico e
	# l'elio della scorta.
	var scorte: Dictionary = caso("tavola_e_album/scorta_del_litio")
	var livello_1: Dictionary = scorte["livello_1"]
	var con_l_arricchimento: Dictionary = scorte["livello_1_con_l_arricchimento"]
	var livello_2: Dictionary = scorte["livello_2"]
	var al_tetto: Dictionary = scorte["al_tetto"]
	# Con la sola copia del prologo il litio e sotto lo strato 2: niente scorta (R-COS-819).
	var p := _accesa_con_litio(1)
	controlla(p.fase == Partita.Fase.ACCESA and p.elio_dal_litio.e_zero() and not p.scorta.has("elio"),
		"con una copia di litio la stella si accende senza scorta d'elio")

	# Con 4 copie il litio e al livello 1: l'8% del primo livello della Fusione dell'elio, 825 x 0,08 = 66.
	p = _accesa_con_litio(int(livello_1["copie"]))
	controlla(vicini(p.elio_dal_litio.a_float(), livello_1["elio"]) and vicini(p.disponibile("elio").a_float(), livello_1["elio"]),
		"con 4 copie di litio la scorta e %s di elio, gia da spendere, come il simulatore" % p.elio_dal_litio.testo())
	controlla(p.quantita_prodotta("elio").e_zero(), "la scorta del litio non e elio prodotto: non conta per la tavola")
	controlla(vicini(p.scorta_del_litio().a_float(), livello_1["elio"]), "scorta_del_litio dice la stessa scorta")

	# La scorta segue il prossimo livello: con l'Arricchimento chimico la Fusione dell'elio parte da 2
	# livelli, e il prossimo costa 825 x 1,15^2.
	p = _accesa_con_litio(int(con_l_arricchimento["copie"]), {"arricchimento": int(con_l_arricchimento["arricchimento"])})
	controlla(p.livelli[Partita.FUSIONE_DELL_ELIO] == 2
		and vicini(p.elio_dal_litio.a_float(), con_l_arricchimento["elio"]),
		"con la Fusione dell'elio a 2 livelli la scorta e l'8%% del terzo: %s" % p.elio_dal_litio.testo())

	# Al tetto (livello 13, 3 x 13 x 13 = 507 copie) la scorta paga un livello intero.
	p = _accesa_con_litio(int(al_tetto["copie"]))
	controlla(vicini(p.elio_dal_litio.a_float(), al_tetto["elio"]), "al tetto la scorta paga il primo livello intero: %s" % p.elio_dal_litio.testo())
	p.compra(0, 1)
	p.compra(1, 1)
	controlla(p.compra(Partita.FUSIONE_DELL_ELIO, 1), "con la scorta al tetto la Fusione dell'elio si compra subito")

	# La scorta passa dal salvataggio; dopo il reset non resta, e la run dopo ne ha una nuova all'accensione.
	p = _accesa_con_litio(int(livello_2["copie"]))
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true)))
	controlla(vicini(riletta.elio_dal_litio.a_float(), p.elio_dal_litio.a_float())
		and vicini(riletta.disponibile("elio").a_float(), livello_2["elio"]), "la scorta del litio passa dal salvataggio: 132 al livello 2")
	controlla(Partita.da_dizionario({}).elio_dal_litio.e_zero(), "un salvataggio di prima della 1.1.7 parte senza scorta del litio")
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	# Nessun achievement da una scorta (R-COS-2306): al reset non ne resta.
	controlla(p.elio_dal_litio.e_zero() and p.scorta.is_empty(), "dopo il reset la scorta del litio non resta")
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	controlla(vicini(p.elio_dal_litio.a_float(), livello_2["elio"]) and vicini(p.scorta["elio"].a_float(), livello_2["elio"]),
		"la run dopo ha la sua scorta all'accensione: %s" % p.elio_dal_litio.testo())

	# Il segnale dell'accensione arriva dopo la scorta: la vista la legge gia scritta.
	p = _partita_con({})
	p.album.copie["Elementi:litio"] = int(livello_1["copie"])
	var vista := []
	p.stella_accesa.connect(func(): vista.append(p.elio_dal_litio.a_float()))
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	controlla(vista.size() == 1 and vicini(vista[0], livello_1["elio"]), "al segnale stella_accesa la scorta c'e gia: %s" % [vista])

	# La scheda del litio dice la riga accesa: la parte del livello e, dopo l'accensione, l'elio dato.
	p = _partita_con({})
	p.album.copie["Elementi:litio"] = 4
	var riga: Dictionary = Tavola.righe(p, "litio")[0]
	controlla(riga["quando"].contains("8%") and not riga["quando"].contains("In questa run"),
		"prima dell'accensione la riga del litio dice l'8%: " + riga["quando"])
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	riga = Tavola.righe(p, "litio")[0]
	controlla(riga["quando"].contains("+66"), "dopo l'accensione la riga del litio dice l'elio dato: " + riga["quando"])
	p.album.copie["Elementi:litio"] = 507
	controlla(Tavola.righe(p, "litio")[0]["quando"].contains("un livello intero"), "al tetto la riga dice un livello intero")
	p.album.copie["Elementi:litio"] = 1
	controlla(Tavola.righe(p, "litio")[0]["quando"] == "Si accende allo strato 2.", "sotto lo strato 2 la riga del litio aspetta")


# ---------- la garanzia delle voci rare del reset (A-COS-054, passo 7c) ----------

## Dalla 2.4.1 ogni voce rara del reset arriva per certo entro 20 tentativi: il passo viene dalla partenza,
## (1 - partenza) / 19, e il gioco lo calcola (Album.passo_della_garanzia), non lo scrive a mano. Il caso dice, per ogni
## voce, la partenza, il passo e il tentativo in cui il simulatore la da per certa.
func prove_della_garanzia_delle_voci_rare() -> void:
	var garanzia: Dictionary = caso("tavola_e_album/garanzia")
	controlla(garanzia.size() == 7, "sette voci rare del reset nei capitoli 1-3: %d" % garanzia.size())
	for nel_simulatore in garanzia:
		# Il simulatore chiama "Collasso diretto" la voce che il gioco chiama "Collasso diretto, senza supernova".
		var voce: String = DatiDegliAlbum.COLLASSO_DIRETTO if nel_simulatore == "Collasso diretto" else nel_simulatore
		var atteso: Dictionary = garanzia[nel_simulatore]
		var a := Album.new()
		var v := a.dati_della_voce(voce)
		controlla(v.get("via", "") == "rara", "%s e una voce rara del reset" % voce)
		controlla(vicini(v["partenza"], atteso["partenza"]), "%s parte da %s, il simulatore dice %s" % [voce, v["partenza"], atteso["partenza"]])
		controlla(vicini(Album.passo_della_garanzia(v), atteso["passo"], 1e-12),
			"%s sale di %s a tentativo, il simulatore dice %s" % [voce, Album.passo_della_garanzia(v), atteso["passo"]])
		# Il tentativo n arriva dopo n - 1 tentativi a vuoto: certo a quello del simulatore, non uno prima.
		var certo := int(atteso["tentativo_certo"])
		a.falliti[voce] = certo - 2
		controlla(a.probabilita(voce) < 1.0, "%s al tentativo %d non e ancora certa: %s" % [voce, certo - 1, a.probabilita(voce)])
		a.falliti[voce] = certo - 1
		controlla(a.probabilita(voce) == 1.0, "%s al tentativo %d e certa: %s" % [voce, certo, a.probabilita(voce)])


# ---------- l'achievement dei tre resti, Brace, nocciolo e pozzo (R-COS-548, dalla 2.4.3) ----------

## Come il simulatore: la stella di neutroni, il buco nero stellare e una nana bianca qualunque danno l'achievement,
## una volta sola, con una copia di ogni voce del gruppo; con le due nane bianche, una copia a tutte e due.
func prove_dei_tre_resti() -> void:
	var nessun_elemento := func(_e): return 0
	var album := Album.new()
	var a := Achievement.new()
	album.aggiungi_copia("Stella di neutroni")
	album.aggiungi_copia("Nana bianca di carbonio e ossigeno")
	var arrivati := a.al_reset(5, NumeroGrande.zero(), album, nessun_elemento)
	controlla(not "Gruppo di voci: i tre resti" in a.fatti, "senza il buco nero i tre resti non arrivano")
	album.aggiungi_copia("Buco nero stellare")
	album.aggiungi_copia("Nana bianca di ossigeno, neon e magnesio")
	arrivati = a.al_reset(6, NumeroGrande.zero(), album, nessun_elemento)
	var tre := arrivati.filter(func(x): return x["nome"] == "Gruppo di voci: i tre resti")
	controlla(tre.size() == 1, "con i tre resti arriva l'achievement: %s" % str(arrivati.map(func(x): return x["nome"])))
	controlla(album.copie_di("Stella di neutroni") == 2 and album.copie_di("Buco nero stellare") == 2
		and album.copie_di("Nana bianca di carbonio e ossigeno") == 2 and album.copie_di("Nana bianca di ossigeno, neon e magnesio") == 2,
		"una copia in piu a ogni voce del gruppo, a tutte e due le nane bianche")
	controlla(Nomi.achievement("Gruppo di voci: i tre resti") == "Brace, nocciolo e pozzo", "il suo nome a schermo (R-COS-856)")
	arrivati = a.al_reset(7, NumeroGrande.zero(), album, nessun_elemento)
	controlla(arrivati.filter(func(x): return x["nome"] == "Gruppo di voci: i tre resti").is_empty(), "arriva una volta sola")


# ---------- l'ordine degli elementi (prompt 81) ----------

## Gli elementi che le tabelle della logica possono dare a una run o a un reset: i generatori, l'esplosione, la cattura
## lenta e le sue porte, il filo del neon, il banco (Ia e kilonove) e la supernova magnetorotazionale.
func _elementi_che_la_logica_produce() -> Array:
	var elementi := []
	var aggiungi := func(lista) -> void:
		for e in lista:
			if not e in elementi:
				elementi.append(e)
	for g in R.GENERATORI:
		aggiungi.call([g["paga"], g["produce"]])
		aggiungi.call(g["in_piu"].keys())
	aggiungi.call(R.AL_RESET.keys())
	aggiungi.call(CatturaLenta.ELEMENTI)
	aggiungi.call(CatturaLenta.DOPO_LE_PORTE.keys())
	for porta in RigheDellaTavola.PORTE:
		aggiungi.call(porta["apre"])
	for parte in RigheDellaTavola.FILO_DEL_NEON.values():
		aggiungi.call(parte.keys())
	aggiungi.call(Banco.PER_UNITA_DI_FERRO.keys())
	aggiungi.call(Banco.SEMPRE)
	for gruppo in Banco.GRUPPI:
		aggiungi.call(gruppo)
	aggiungi.call(Banco.MASSA_CATTURA_RAPIDA.keys())
	aggiungi.call(EsplosioniDelCapitolo3.ELEMENTI_DELLA_MAGNETOROTAZIONALE)
	aggiungi.call(["litio", "berillio", "boro", "tecnezio"])
	return elementi


## Il pannello degli elementi e i riepiloghi mostrano gli elementi in quest'ordine: un elemento che manca dall'ordine
## sparisce dallo schermo anche se la run l'ha prodotto. Prima l'ordine era una lista a mano, e il rodio, l'oro,
## l'uranio e gli altri elementi arrivati dopo ne mancavano.
func prove_dell_ordine_degli_elementi() -> void:
	var ordine: Array = R.elementi_in_ordine()
	var mancano := _elementi_che_la_logica_produce().filter(func(e): return not e in ordine)
	controlla(mancano.is_empty(), "ogni elemento che la logica puo produrre e nell'ordine degli elementi, mancano: %s" % [mancano])
	var della_fila := DatiDellaTavola.FILA.map(func(c): return c["elemento"])
	var fuori := _elementi_che_la_logica_produce().filter(func(e): return not e in della_fila)
	controlla(fuori.is_empty(), "ogni elemento che la logica puo produrre ha la sua casella nella fila, fuori: %s" % [fuori])
	var in_ordine := true
	for i in range(1, ordine.size()):
		if Nomi.protoni(ordine[i]) <= Nomi.protoni(ordine[i - 1]):
			in_ordine = false
	controlla(in_ordine and ordine.size() == della_fila.size(),
		"l'ordine degli elementi e quello della fila, per numero di protoni, fino al plutonio")
	var p := _partita_di_oggi()
	p.prodotto["rodio"] = NumeroGrande.da(1.0)
	p.prodotto["oro"] = NumeroGrande.da(1.0)
	p.prodotto["ferro"] = NumeroGrande.da(1.0)
	controlla(p.elementi_della_run() == ["ferro", "rodio", "oro"],
		"il rodio e l'oro prodotti nella run sono tra gli elementi della run, dopo il ferro: %s" % [p.elementi_della_run()])


## Il conto di un album guarda le stesse voci in alto e in basso, quelle dei capitoli aperti (R-COS-2349): la Nana
## rossa, del capitolo 2, arriva anche nel capitolo 1 e non deve prendere il posto della Stella di neutroni che manca.
func prova_del_conto_di_un_album() -> void:
	var p := Partita.new()
	for voce in ["Resto di supernova", "Pulsar", "Magnetar", "Grumo di gas in caduta", "Nana rossa"]:
		p.album.copie[voce] = 1
	var conto := [p.album.ottenute("Destini stellari", 1), p.album.tutte("Destini stellari", 1)]
	controlla(conto == [4, 5], "nel capitolo 1 la Nana rossa non conta: 4 di 5, non %s" % [conto])
	controlla(p.album.ottenute("Destini stellari", 2) == 5, "dal capitolo 2 la Nana rossa conta")

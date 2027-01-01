extends "res://prove/base_delle_prove.gd"
## Le prove dell'albero degli elementi (docs/cosmo/01-design-albero-degli-elementi.md). Dal prompt 91: i nodi contro la
## copia del simulatore, la catena che si blocca, le run delle prime stelle, la metallicita dalla somma dei metalli, i
## requisiti dei nodi, gli eventi solo comprati, il resto che aspetta il suo nodo e i salvataggi di prima. Dal prompt 96,
## dal capitolo 3 al finale: i costi della scala A, il frettoloso del simulatore rigiocato con gli stessi acquisti, i
## requisiti della partita, le meccaniche e le ricette con il loro nodo, la kilonova con elementi chiusi, le aperture dei
## capitoli con il loro nodo. I numeri attesi vengono dal simulatore, nei casi del tema albero_degli_elementi
## (tools/cosmo/casi_di_prova/albero_degli_elementi.py).


## Una partita nuova, finito il prologo, alla prima run delle prime stelle.
func _partita_nuova() -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	return p


## Le quattro run delle prime stelle senza nodi comprati, giocate come il giocatore simulato fino all'avviso e chiuse li:
## i generatori accesi, l'elemento e la soglia dell'avviso, il secondo dell'avviso, la metallicita della formula, e che
## cosa apre la supernova debole (R-COS-1445, R-COS-1630, R-COS-1635, R-COS-1448). Come il simulatore, ogni run riparte
## senza nodi comprati: la metallicita non si spende.
func prova_delle_prime_stelle() -> void:
	var p := _partita_nuova()
	for c in caso("albero_degli_elementi/prime_stelle"):
		var stadio := int(c["stadio"])
		controlla(p.classe == Classi.PRIME_STELLE and AlberoDegliElementi.stadio_delle_prime_stelle(p.albero) == stadio,
			"la prima stella %d e una run delle prime stelle" % stadio)
		controlla(p.fusioni() == int(c["generatori_accesi"]),
			"prima stella %d: %d generatori accesi, il simulatore dice %s" % [stadio, p.fusioni(), c["generatori_accesi"]])
		controlla(p.prodotto_di_fine_vita() == String(c["avviso_su"]) and p.soglia_di_fine_vita() == float(c["soglia"]),
			"prima stella %d: l'avviso su %s a %s" % [stadio, p.prodotto_di_fine_vita(), p.soglia_di_fine_vita()])
		var sec := _gioca_fino_all_avviso(p)
		controlla(vicini(sec, float(c["secondi_dell_avviso"]), 1e-6),
			"prima stella %d: avviso a %s s, il simulatore dice %s" % [stadio, sec, c["secondi_dell_avviso"]])
		controlla(int(p.metallicita_della_formula().a_float()) == int(c["metallicita"]),
			"prima stella %d: metallicita %s, il simulatore dice %s" % [stadio, p.metallicita_della_formula().testo(),
				c["metallicita"]])
		# Il nome del reset: le prime tre sono supernove deboli, la quarta esplode davvero (prompt 93).
		var nome_atteso := "Supernova" if stadio == 4 else "Supernova debole"
		controlla(p.nome_del_reset() == nome_atteso and p.e_la_prima_supernova() == (stadio == 4),
			"prima stella %d: il reset si chiama %s" % [stadio, p.nome_del_reset()])
		var riepilogo := p.fai_reset()
		var aperti: Array = riepilogo["strato_aperto"].map(func(id): return String(Albero.nodo_dell_albero(id)["nome"]))
		controlla(aperti == Array(c["apre"]), "la supernova debole %d apre %s, il simulatore dice %s" % [stadio, aperti, c["apre"]])
		controlla(riepilogo["nome"] == nome_atteso and int(riepilogo["prima_stella"]) == stadio,
			"il riepilogo della prima stella %d ha il suo nome e il suo riquadro: %s" % [stadio, riepilogo["nome"]])
		# La quarta, la prima supernova vera, da le voci della supernova; le supernove deboli no (R-COS-028).
		var della_supernova := ["Resto di supernova", "Nichel-56", "Cobalto-56", "Ferro-56"]
		var voci: Array = riepilogo["voci"]
		controlla(della_supernova.all(func(v): return v in voci) if stadio == 4 else not della_supernova.any(func(v): return v in voci),
			"prima stella %d: voci al reset %s" % [stadio, voci])
		# Lo strato e pronto, non aperto, finche il giocatore non lo prende con il tocco (R-COS-1677).
		controlla(p.tronco_da_prendere() == riepilogo["strato_aperto"] and riepilogo["strato_aperto"].all(
			func(id): return not AlberoDegliElementi.aperto(p.albero, id)), "la supernova debole %d rende pronto lo strato" % stadio)
		controlla(p.prendi_il_tronco() == riepilogo["strato_aperto"] and p.tronco_da_prendere().is_empty(),
			"il tocco prende lo strato della prima stella %d" % stadio)
		# Come il simulatore: la run dopo senza nodi comprati.
		p.metallicita_spendibile = NumeroGrande.zero()
	controlla(p.classe == Classi.MASSICCIA and AlberoDegliElementi.stadio_delle_prime_stelle(p.albero) == 0,
		"dopo la quarta prima stella la run e della stella massiccia")


## Il tronco comprato (R-COS-1841, R-COS-1842, prompt 123): ogni nodo pronto costa 1 di metallicita spendibile, il prezzo e
## quello del simulatore, e finche c'e un nodo pronto gli altri nodi non si comprano. Sei nodi in quattro acquisti.
func prova_del_tronco_comprato() -> void:
	var c: Dictionary = caso("albero_degli_elementi/costo_del_tronco")
	controlla(AlberoDegliElementi.COSTO_DI_UN_NODO_DEL_TRONCO == int(c["per_nodo"]),
		"il costo di un nodo del tronco e quello del simulatore: %s" % c["per_nodo"])
	var p := _partita_nuova()
	var spesi := 0
	for stadio in range(1, 5):
		_gioca_fino_all_avviso(p)
		p.fai_reset()
		var nodi := int(c["nodi_per_strato"][stadio - 1])
		var prima := p.metallicita_spendibile.a_float()
		controlla(p.costo_del_tronco() == nodi * int(c["per_nodo"]),
			"prima stella %d: il tronco pronto costa %d, il simulatore dice %d nodi a %d" % [stadio, p.costo_del_tronco(), nodi, c["per_nodo"]])
		if stadio == 1:
			# La run 1 da 2 e Ciclo CNO 1 costa 2: senza la regola il giocatore poteva spendere tutto e non prendere l'ossigeno.
			controlla(prima >= 2.0 and not p.puo_comprare_nodo("cno"),
				"finche il tronco e pronto Ciclo CNO non si compra (spendibile %s)" % p.metallicita_spendibile.testo())
		controlla(p.puo_prendere_il_tronco(), "prima stella %d: la spendibile %s basta a prendere il tronco" % [stadio, prima])
		controlla(p.prendi_il_tronco().size() == nodi and is_equal_approx(p.metallicita_spendibile.a_float(), prima - nodi),
			"prima stella %d: il tronco costa %d, la spendibile passa da %s a %s" % [stadio, nodi, prima, p.metallicita_spendibile.testo()])
		spesi += nodi
		p.metallicita_spendibile = NumeroGrande.zero()
	controlla(spesi == 6, "il tronco ha sei nodi in quattro acquisti: pagati %d" % spesi)


## Un nodo alla volta, e il caso in cui non c'e da pagare (R-COS-1849, prompt 123): il bottone della scheda prende un nodo solo,
## per 1; senza metallicita non si prende, salvo il primo tocco, che paga quanto c'e e non lascia la partita ferma.
func prova_del_tronco_un_nodo_alla_volta() -> void:
	var p := _partita_nuova()
	for stadio in range(1, 3):
		_gioca_fino_all_avviso(p)
		p.fai_reset()
		if stadio == 1:
			p.prendi_il_tronco()
			p.metallicita_spendibile = NumeroGrande.zero()
	# Il neon e il magnesio sono pronti insieme: il bottone di un nodo prende quel nodo, per 1.
	var prima := p.metallicita_spendibile.a_float()
	controlla(p.tronco_da_prendere() == ["neon", "magnesio"] and p.costo_del_tronco(["neon"]) == 1,
		"neon e magnesio pronti, 1 ciascuno: %s" % [p.tronco_da_prendere()])
	controlla(p.prendi_il_tronco(["neon"]) == ["neon"] and p.tronco_da_prendere() == ["magnesio"]
		and is_equal_approx(p.metallicita_spendibile.a_float(), prima - 1.0),
		"il bottone del neon prende il neon per 1 e il magnesio resta pronto")
	controlla(not p.puo_comprare_nodo("cno"), "con il magnesio ancora pronto gli altri nodi non si comprano")
	# Senza metallicita non si prende; il primo tocco lo prende lo stesso, a spendibile zero.
	p.metallicita_spendibile = NumeroGrande.zero()
	controlla(not p.puo_prendere_il_tronco() and p.prendi_il_tronco().is_empty() and p.tronco_da_prendere() == ["magnesio"],
		"senza metallicita il magnesio non si prende")
	p.tocca()
	controlla(p.tronco_da_prendere().is_empty() and p.metallicita_spendibile.a_float() == 0.0 and AlberoDegliElementi.aperto(p.albero, "magnesio"),
		"il primo tocco prende il magnesio anche senza il prezzo, e la partita non resta ferma")


## Il primo tocco paga 1 per nodo (R-COS-1769, R-COS-1842): senza aver preso il tronco, la run parte lo stesso e il nodo e
## comprato.
func prova_del_primo_tocco_che_paga_il_tronco() -> void:
	var p := _partita_nuova()
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	var prima := p.metallicita_spendibile.a_float()
	p.tocca()
	controlla(p.tronco_da_prendere().is_empty() and AlberoDegliElementi.aperto(p.albero, "ossigeno")
		and is_equal_approx(p.metallicita_spendibile.a_float(), prima - 1.0),
		"il primo tocco prende l'ossigeno pagando 1: spendibile da %s a %s" % [prima, p.metallicita_spendibile.testo()])


## La prima supernova: la run della stella massiccia con il solo tronco aperto, senza nodi comprati: i metalli all'avviso e
## la metallicita 10, come oggi (R-COS-1631, R-COS-1636).
func prova_della_prima_supernova() -> void:
	var c: Dictionary = caso("albero_degli_elementi/prima_supernova")
	var p := _partita_nuova()
	for stadio in range(1, 5):
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	controlla(p.classe == Classi.MASSICCIA and p.fusioni() == 7, "con il ferro aperto la stella massiccia ha sette generatori")
	var sec := _gioca_fino_all_avviso(p)
	controlla(vicini(sec, float(c["secondi_dell_avviso"]), 1e-6),
		"prima supernova: avviso a %s s, il simulatore dice %s" % [sec, c["secondi_dell_avviso"]])
	var metalli := AlberoDegliElementi.metalli_della_run(p).a_float()
	controlla(vicini(metalli, float(c["metalli"]), 1e-6), "prima supernova: metalli %s, il simulatore dice %s" % [metalli, c["metalli"]])
	controlla(AlberoDegliElementi.COEFFICIENTE_DEI_METALLI == float(c["coefficiente_dei_metalli"]), "il coefficiente dei metalli")
	controlla(int(p.metallicita_della_formula().a_float()) == int(c["metallicita"]),
		"prima supernova: metallicita %s, il simulatore dice %s" % [p.metallicita_della_formula().testo(), c["metallicita"]])


# ---------- i nodi (R-COS-1438, R-COS-1453) ----------

## Ogni elemento della fila della Tavola ha il suo nodo, tranne il nettunio, che resta alla Tecnica.
func prova_degli_elementi_con_un_nodo() -> void:
	var senza := []
	for casella in DatiDellaTavola.FILA:
		var e: String = casella["elemento"]
		if Albero.nodo_dell_albero(AlberoDegliElementi.nodo_dell_elemento(e)).get("tipo", "") != "Elemento":
			senza.append(e)
	controlla(senza == ["nettunio"], "ogni elemento della fila ha un nodo, tranne il nettunio: senza nodo %s" % [senza])


## Ogni nodo tranne l'Idrogeno ha un genitore che esiste; niente giri; ogni nodo si raggiunge dalla radice.
func prova_della_forma_dell_albero() -> void:
	var senza_genitore := []
	var genitore_che_manca := []
	var figli := {}
	for n in Albero.NODI_DELL_ALBERO:
		var g: String = n.get("genitore", "")
		if g == "":
			senza_genitore.append(n["id"])
		elif Albero.nodo_dell_albero(g).is_empty():
			genitore_che_manca.append(n["id"])
		else:
			if not figli.has(g):
				figli[g] = []
			figli[g].append(n["id"])
		for altro in n.get("anche", []):
			if Albero.nodo_dell_albero(altro).is_empty():
				genitore_che_manca.append(n["id"] + " chiede " + altro)
	controlla(senza_genitore == ["idrogeno"], "solo l'Idrogeno non ha un genitore: %s" % [senza_genitore])
	controlla(genitore_che_manca.is_empty(), "ogni genitore e ogni nodo chiesto esiste: %s" % [genitore_che_manca])
	# Dalla radice, seguendo i figli: un nodo visto due volte sarebbe un giro, uno mai visto non si raggiunge.
	var visti := {}
	var da_vedere := ["idrogeno"]
	var giro := false
	while not da_vedere.is_empty():
		var id: String = da_vedere.pop_back()
		if visti.has(id):
			giro = true
			continue
		visti[id] = true
		da_vedere.append_array(figli.get(id, []))
	controlla(not giro, "nell'albero non ci sono giri")
	controlla(visti.size() == Albero.NODI_DELL_ALBERO.size(),
		"ogni nodo si raggiunge dalla radice: %d su %d" % [visti.size(), Albero.NODI_DELL_ALBERO.size()])


## I 54 nodi di oggi ci sono, con i loro id, i loro costi e i loro effetti (R-COS-1453): il Ciclo CNO e il nodo Azoto. Il
## quarantatreesimo e Alone in crescita (prompt 117, R-COS-1836); gli ultimi quattro sono i nodi nuovi dei capitoli dal 3 al 6 (prompt 127).
func prova_dei_nodi_di_oggi() -> void:
	controlla(Albero.NODI.size() == 54, "i nodi di oggi sono 54, con i due del Raggio (R-COS-2186) e i due automatismi (R-COS-2264, R-COS-2265): %d" % Albero.NODI.size())
	var fuori_dall_albero := []
	for n in Albero.NODI:
		if Albero.nodo_dell_albero(n["id"]).is_empty():
			fuori_dall_albero.append(n["id"])
		controlla(n.has("effetto") and Albero.livello_massimo(n["id"]) == int(Albero.nodo_dell_albero(n["id"]).get("acquisti", 1)),
			"%s ha il suo effetto e tanti livelli quanti acquisti nella tabella" % n["id"])
	controlla(fuori_dall_albero.is_empty(), "ogni nodo di oggi e un nodo dell'albero: fuori %s" % [fuori_dall_albero])
	var cno := Albero.nodo_dell_albero("cno")
	controlla(cno["nome"] == "Azoto" and cno["tipo"] == "Elemento" and Albero.costi_del_nodo("cno") == [2, 3, 4, 6, 8]
		and Albero.dati_del_nodo("cno")["nome"] == "Azoto" and Albero.FATTORE_CNO == 1.5,
		"il Ciclo CNO e il nodo Azoto: stessi livelli, costi ed effetto")
	controlla(AlberoDegliElementi.nodo_dell_elemento("azoto") == "cno", "l'azoto e il nodo cno")


## Ogni nodo come nella copia del simulatore (i casi del tema): il genitore, gli altri nodi chiesti, la metallicita
## totale, il capitolo, il tronco, i nodi fuori dalla prima parte, i requisiti della partita; e i costi di tutti i nodi
## che si comprano.
func prova_dei_nodi_contro_il_simulatore() -> void:
	var dal_simulatore: Dictionary = caso("albero_degli_elementi/nodi")
	controlla(dal_simulatore.size() == Albero.NODI_DELL_ALBERO.size(),
		"i nodi sono %d, il simulatore ne ha %d" % [Albero.NODI_DELL_ALBERO.size(), dal_simulatore.size()])
	for id in dal_simulatore:
		var s: Dictionary = dal_simulatore[id]
		var n := Albero.nodo_dell_albero(id)
		if n.is_empty():
			controlla(false, "il nodo %s del simulatore non c'e nel prototipo" % id)
			continue
		var uguale: bool = n["nome"] == s["nome"] and n["codice"] == s["codice"] and n["tipo"] == s["tipo"] \
			and n.get("genitore", null) == s["genitore"] and Array(n.get("anche", [])) == Array(s["anche"]) \
			and Array(n.get("al_massimo", [])) == Array(s["al_massimo"]) \
			and int(n.get("metallicita_totale", 0)) == int(s["metallicita_totale"]) \
			and int(n.get("dal_capitolo", 0)) == int(s["dal_capitolo"]) \
			and bool(n.get("aperto_dall_inizio", false)) == bool(s["aperto_dall_inizio"]) \
			and (n.get("aperto_dall_inizio", false) or n.get("si_apre_giocando", false)) == bool(s["tronco"]) \
			and bool(n.get("fuori", false)) == bool(s["fuori"]) \
			and n.get("capitolo_dei_costi", null) == s["capitolo_dei_costi"] \
			and int(n.get("kilonove", 0)) == int(s["kilonove"]) and int(n.get("censimento", 0)) == int(s["censimento"]) \
			and _stessa_porta(n.get("porta", null), s["porta"]) and n.get("al_posto", null) == s["al_posto"] \
			and Array(n.get("prodotti", [])) == Array(s["prodotti"]) \
			and int(n.get("voci_di_pianeti", 0)) == int(s["voci_di_pianeti"]) and Array(n.get("voci", [])) == Array(s["voci"])
		controlla(uguale, "il nodo %s e come nel simulatore" % id)
		# I costi di tutti i nodi che si comprano: dal prompt 96 anche quelli dei capitoli dal 3 al 7, sulla scala A
		# (R-COS-1646, R-COS-1647, R-COS-1648).
		if not bool(s["tronco"]):
			var attesi: Array = s["costi"].map(func(c): return int(c))
			controlla(Albero.costi_del_nodo(id) == attesi, "%s costa %s, il simulatore dice %s" % [id, Albero.costi_del_nodo(id), attesi])


# ---------- la catena che si blocca (R-COS-1440, R-COS-1446) ----------

## Senza il nodo Neon la fusione del carbonio non si accende; con il Neon si accende, ma senza il nodo Sodio non da sodio.
func prova_della_catena_che_si_blocca() -> void:
	var p := _partita_nuova()
	for stadio in [1]:
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	p.tieni_premuto(p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP))
	for k in [1, 2]:
		p.livelli[k] = 5
	p.livelli[3] = 5
	controlla(not p.generatore_acceso(3), "senza il nodo Neon la fusione del carbonio non si accende")
	p.avanza(100.0)
	controlla(not p.prodotto.has("neon") and not p.prodotto.has("sodio"), "e la run non da neon ne sodio")
	# Con il neon e il magnesio aperti (la seconda prima stella) la fusione del carbonio c'e, ma il sodio resta chiuso.
	_apri_lo_strato(p.albero, 2)
	controlla(p.generatore_acceso(3), "con il nodo Neon la fusione del carbonio si accende")
	p.avanza(100.0)
	controlla(p.quantita_prodotta("neon").a_float() > 0.0 and p.quantita_prodotta("magnesio").a_float() > 0.0,
		"e da neon e magnesio")
	controlla(not p.prodotto.has("sodio") and not p.prodotto.has("alluminio"), "ma senza il nodo Sodio non da sodio")
	controlla(not p.produzione_degli_elementi(3).any(func(c): return c[0] == "sodio"), "e la sua riga non lo dice")
	p.albero.livelli["sodio"] = 1
	p.avanza(100.0)
	controlla(p.quantita_prodotta("sodio").a_float() > 0.0, "con il nodo Sodio il sodio arriva")
	# Anche fuori dalla run: un elemento chiuso non entra nei totali.
	p.aggiungi_elementi({"alluminio": NumeroGrande.da(5.0), "sodio": NumeroGrande.da(5.0)})
	controlla(not p.elementi_totali.has("alluminio") and p.elementi_totali.has("sodio"),
		"un elemento chiuso non entra nei totali, uno aperto si")


# ---------- vedere e comprare (R-COS-1442, R-COS-1443, R-COS-1449, R-COS-1450) ----------

## Un nodo si vede con il genitore aperto, mostra il nome con tutti i requisiti, e si compra solo al reset con i requisiti e
## la metallicita spendibile: la Rotazione (genitore Azoto, metallicita totale 10), la Riga del neon (anche l'Azoto e lo
## Stronzio), il Gallio (anche lo Zinco). I nodi del tronco non si comprano.
func prova_dei_requisiti() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(100)
	controlla(p.nodo_visibile("cno") and not p.nodo_visibile("rotazione"), "l'Azoto si vede, la Rotazione no: il suo genitore e chiuso")
	controlla(p.compra_nodo("cno") and p.albero.livello("cno") == 1, "l'Azoto si compra")
	controlla(p.nodo_visibile("rotazione") and not p.nodo_noto("rotazione") and not p.compra_nodo("rotazione"),
		"la Rotazione ora si vede, come punto di domanda, e sotto metallicita totale 10 non si compra")
	var requisiti: Array = p.requisiti_del_nodo("rotazione")
	controlla(requisiti.size() == 2 and requisiti[0][1] and not requisiti[1][1],
		"i requisiti della Rotazione: l'Azoto con la spunta, la metallicita totale senza: %s" % [requisiti])
	p.metallicita_totale = NumeroGrande.da(10)
	controlla(p.nodo_noto("rotazione") and p.compra_nodo("rotazione"), "a 10 la Rotazione ha il nome e si compra")
	# Il tronco: l'Ossigeno non si vede finche la supernova debole non lo rende pronto; pronto si vede, ma non si compra:
	# si prende con il tocco (R-COS-1677).
	controlla(not p.nodo_visibile("ossigeno") and not p.puo_comprare_nodo("ossigeno"), "l'Ossigeno non si vede prima di essere pronto")
	AlberoDegliElementi.rendi_pronto_lo_strato(p.albero, 1)
	controlla(p.nodo_visibile("ossigeno") and not p.puo_comprare_nodo("ossigeno") and p.tronco_da_prendere() == ["ossigeno"],
		"l'Ossigeno pronto si vede, e non si compra: si prende")
	p.prendi_il_tronco()
	# La Riga del neon: genitore Neon, e anche Azoto e Stronzio (R-COS-1487).
	for stadio in range(1, 5):
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	# Un figlio alla volta (R-COS-1676): la Riga del neon viene dopo sodio, alluminio, fosforo e cloro.
	_apri_i_fratelli_prima(p, "riga_del_neon")
	controlla(p.nodo_visibile("riga_del_neon") and not p.compra_nodo("riga_del_neon"), "senza lo Stronzio la Riga del neon non si compra")
	p.albero.livelli["stronzio"] = 1
	controlla(p.compra_nodo("riga_del_neon"), "con lo Stronzio e l'Azoto si compra")
	p.albero.livelli["rame"] = 1
	controlla(not p.compra_nodo("gallio"), "il Gallio chiede anche lo Zinco")
	p.albero.livelli["nichel"] = 1
	p.albero.livelli["zinco"] = 1
	controlla(p.compra_nodo("gallio"), "con lo Zinco il Gallio si compra")
	# Durante la run i nodi non si comprano (R-COS-446).
	p.tocca()
	controlla(not p.compra_nodo("sodio"), "durante la run i nodi non si comprano")


## Il nodo della cosa che un elemento rende migliore, letto dai suoi effetti; "" per chi non ne ha una (R-COS-2433).
func _cosa_che_migliora(elemento: String) -> String:
	const COSE := {"fosforo": "venti", "cloro": "venti", "nichel": "tocco_calore", "boro": "tocco_calore",
		"fluoro": "tocco_gas", "potassio": "nube_troppo_piccola"}
	if EffettiDegliElementi.ATTESE.has(elemento):
		return AlberoDegliElementi.NODI_DEGLI_EVENTI[EffettiDegliElementi.ATTESE[elemento][0]]
	if EffettiDegliElementi.PESI_DELLA_POLVERE.has(elemento):
		return "stella_di_massa_intermedia"
	if elemento in EffettiDegliElementi.SEMI_DELLA_RIGA_DEL_NEON:
		return "riga_del_neon"
	if elemento in EffettiDegliElementi.SEMI_DELLA_CATTURA_LENTA:
		return "cattura_lenta_di_neutroni"
	return COSE.get(elemento, "")


## Vero se per comprare il nodo serve "altro": nel ramo sopra di lui, tra cio che chiede o tra i fratelli prima.
func _serve_prima(id: String, altro: String, visti: Dictionary = {}) -> bool:
	if id == altro:
		return true
	if id == "" or visti.has(id):
		return false
	visti[id] = true
	var prima := [String(Albero.nodo_dell_albero(id).get("genitore", ""))]
	prima.append_array(AlberoDegliElementi.nodi_chiesti(id))
	prima.append_array(AlberoDegliElementi.fratelli_prima(id))
	prima.append(String(AlberoDegliElementi.NODI_DELLE_APERTURE.get(AlberoDegliElementi.capitolo_del_nodo(id), "")))
	return prima.any(func(x): return _serve_prima(x, altro, visti))


## Nessun elemento si compra prima della cosa che rende migliore (R-COS-2433): tutti gli elementi dei rami, uno per uno.
func prova_che_un_elemento_viene_dopo_la_sua_cosa() -> void:
	var guardati := 0
	var senza_cosa := []
	var prima := []
	for n in Albero.NODI_DELL_ALBERO:
		if n["tipo"] != "Elemento" or AlberoDegliElementi.del_tronco(n["id"]):
			continue
		guardati += 1
		var elemento := String(n["nome"]).to_lower()
		var cosa := _cosa_che_migliora(elemento)
		if cosa == "":
			if EffettiDegliElementi.frase(elemento) != "":
				senza_cosa.append(elemento)
		elif not _serve_prima(n["id"], cosa):
			prima.append("%s prima di %s" % [elemento, cosa])
	controlla(guardati > 80 and prima.is_empty(), "ogni elemento viene dopo la sua cosa, %d guardati: %s" % [guardati, prima])
	# Lo zolfo lavora sull'innesco, che c'e dall'inizio; la kilonova e le catene dell'uranio danno i loro elementi.
	controlla(senza_cosa.all(func(e): return e == "zolfo" or EffettiDegliElementi.ha_un_seme(e)),
		"di ogni altro elemento con un effetto si sa che cosa migliora: %s" % [senza_cosa])


## Il sodio senza e con il Brillamento, e un sodio gia comprato in un salvataggio di prima.
func prova_del_sodio_che_aspetta() -> void:
	var p := _partita_nuova()
	for stadio in range(1, 5):
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1000)
	controlla(p.nodo_visibile("sodio") and not p.nodo_noto("sodio") and not p.compra_nodo("sodio"),
		"senza il Brillamento il sodio e un punto di domanda e non si compra")
	controlla(p.requisiti_del_nodo("sodio") == [["Neon", true], ["Brillamento di nana rossa", false]],
		"la sua scheda dice che cosa manca: %s" % [p.requisiti_del_nodo("sodio")])
	var scritti: Array = PaginaDelNodo.di(p, "sodio")["requisiti"]
	controlla(scritti.size() == 2 and scritti[1][0] == "Brillamento di nana rossa (Sfuriata della piccola stella)",
		"con il nome del nodo e quello che si legge nella Run: %s" % [scritti])
	p.albero.livelli["brillamento_di_nana_rossa"] = 1
	controlla(p.compra_nodo("sodio"), "con il Brillamento si compra")
	p.albero.livelli["brillamento_di_nana_rossa"] = 0
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario())))
	controlla(AlberoDegliElementi.aperto(riletta.albero, "sodio") and riletta.nodo_visibile("sodio"),
		"un sodio comprato prima della regola resta comprato, anche riletto dal salvataggio")
	controlla(PaginaDelNodo.di(riletta, "sodio")["requisiti"].is_empty(), "e la sua scheda non dice che manca qualcosa")


## Il capitolo 2 si apre anche con il nodo Stella molto massiccia, che chiede metallicita totale 40 (R-COS-2456,
## R-COS-1450); le classi si giocano con il loro nodo, e con le prime stelle non c'e una scelta.
func prova_delle_classi() -> void:
	var p := _partita_nuova()
	controlla(p.classe == Classi.PRIME_STELLE and not p.c_e_una_scelta() and p.capitolo() == 1,
		"con le prime stelle non si sceglie, ed e il capitolo 1")
	for stadio in range(1, 5):
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(100)
	p.metallicita_totale = NumeroGrande.da(39)
	controlla(not p.compra_nodo("stella_molto_massiccia"), "sotto 40 la Stella molto massiccia non si compra")
	p.metallicita_totale = NumeroGrande.da(40)
	controlla(p.compra_nodo("stella_molto_massiccia") and p.capitolo() == 2 and p.c_e_una_scelta(),
		"a 40 si compra, e apre il capitolo 2 e la scelta")
	controlla(not p.classe_aperta(Classi.INTERMEDIA), "l'intermedia aspetta il suo nodo")
	controlla(p.compra_nodo("raffreddamento_del_gas") and p.compra_nodo("stella_di_massa_intermedia")
		and p.classe_aperta(Classi.INTERMEDIA), "con il Raffreddamento del gas e il suo nodo l'intermedia si gioca")


## Il capitolo 2 si apre con la prima delle due stelle comprate: anche la sola intermedia lo apre, e con lui le voci
## del capitolo negli album.
func prova_del_capitolo_con_la_sola_intermedia() -> void:
	var p := _partita_nuova()
	for stadio in range(1, 5):
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(100)
	p.metallicita_totale = NumeroGrande.da(40)
	var prima := p.album.tutte("Destini stellari", p.capitolo())
	controlla(p.compra_nodo("raffreddamento_del_gas") and p.capitolo() == 1, "il Raffreddamento del gas da solo non basta")
	var dice_che_apre := func(id: String) -> bool:
		return "apre il capitolo 2" in " ".join(PaginaDelNodo.di(p, id)["altre"])
	controlla(dice_che_apre.call("stella_di_massa_intermedia") and dice_che_apre.call("stella_molto_massiccia"),
		"finche il capitolo 2 e chiuso, le schede delle due stelle dicono che lo aprono")
	controlla(p.compra_nodo("stella_di_massa_intermedia") and p.capitolo() == 2,
		"con la sola intermedia si apre il capitolo 2")
	controlla(not dice_che_apre.call("stella_molto_massiccia"), "aperto il capitolo, la scheda dell'altra stella non lo ripete")
	controlla(p.album.tutte("Destini stellari", p.capitolo()) > prima, "e l'album mostra le voci del capitolo 2")
	controlla(not AlberoDegliElementi.aperto(p.albero, "stella_molto_massiccia"), "senza la molto massiccia")


## Il capitolo 2 si apre comprando un nodo, fuori dal reset: la sua pagina la mostra il primo reset dopo, una volta sola
## e con il giocatore presente, e le sue righe dicono solo le stelle che ha comprato (R-COS-2457).
func prova_della_pagina_del_capitolo_2() -> void:
	var p := _partita_nuova()
	for stadio in range(1, 5):
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(100)
	p.metallicita_totale = NumeroGrande.da(40)
	controlla(p.compra_nodo("raffreddamento_del_gas") and p.compra_nodo("stella_di_massa_intermedia"),
		"comprata la stella di massa intermedia")
	var salvata := p.a_dizionario()

	# Un salvataggio di prima non ha la chiave: con la sola intermedia la pagina deve ancora arrivare.
	var di_prima := salvata.duplicate(true)
	di_prima.erase("capitolo_2_da_annunciare")
	controlla(Partita.da_dizionario(di_prima).capitolo_2_da_annunciare, "di prima, con la sola intermedia: da annunciare")
	var con_tutte := Partita.da_dizionario(salvata)
	con_tutte.albero.livelli["stella_molto_massiccia"] = 1
	var di_prima_con_tutte := con_tutte.a_dizionario()
	di_prima_con_tutte.erase("capitolo_2_da_annunciare")
	controlla(not Partita.da_dizionario(di_prima_con_tutte).capitolo_2_da_annunciare,
		"di prima, con la molto massiccia: il capitolo 2 non si annuncia di nuovo")

	var presente := Partita.da_dizionario(salvata)
	_gioca_fino_all_avviso(presente)
	var r := presente.fai_reset()
	controlla(r["capitolo_nuovo"] == 2, "il primo reset dopo l'acquisto annuncia il capitolo 2, anche a gioco riaperto")
	var pagina := PaginaDellaFine.dal_reset(presente, r)
	controlla(pagina["capitolo"].get("numero", 0) == 2, "con la sua pagina")
	controlla(pagina["capitolo"]["stelle"] == [Classi.INTERMEDIA], "e nel disegno solo la stella comprata e accesa: %s" % [pagina["capitolo"]["stelle"]])
	var tutta := JSON.stringify(pagina["tutta"])
	controlla("Si apre la stella di massa intermedia" in tutta, "con la riga della stella comprata")
	controlla(not "Si apre la stella molto massiccia" in tutta and not "la nube troppo piccola" in tutta,
		"e senza quelle delle stelle non comprate")
	controlla(not Partita.da_dizionario(presente.a_dizionario()).capitolo_2_da_annunciare,
		"mostrata, a gioco riaperto non torna da annunciare")
	_gioca_fino_all_avviso(presente)
	controlla(presente.fai_reset()["capitolo_nuovo"] == 0, "una volta sola")

	var assente := Partita.da_dizionario(salvata)
	assente.in_assenza = true
	_gioca_fino_all_avviso(assente)
	controlla(assente.fai_reset()["capitolo_nuovo"] == 0, "un reset fatto in assenza non la consuma")
	assente.in_assenza = false
	_gioca_fino_all_avviso(assente)
	controlla(assente.fai_reset()["capitolo_nuovo"] == 2, "la mostra il primo reset con il giocatore presente")


# ---------- gli eventi e il resto (R-COS-1451, R-COS-1651) ----------

## Un evento il cui nodo non e comprato non compare; con il nodo si.
func prova_degli_eventi_comprati() -> void:
	var p := _partita_nuova()
	p.tieni_premuto(1.0)
	controlla(not p.condizioni_degli_eventi()["Grumo di gas in caduta"], "senza il suo nodo il Grumo non compare")
	p.albero.livelli["grumo_di_gas_in_caduta"] = 1
	controlla(p.condizioni_degli_eventi()["Grumo di gas in caduta"], "con il nodo compare")
	var comparsi := 0
	var q := _partita_nuova()
	q.tieni_premuto(1.0)
	for i in 100:
		comparsi += q.avanza_eventi(10.0).size()
	controlla(not q.eventi.visibile("Grumo di gas in caduta") and comparsi == 0, "in mille secondi nessun Grumo senza il nodo")


## Una run lascia il suo resto solo con il nodo del resto (R-COS-1651): senza, niente voce, niente copie, niente sfondo.
func prova_del_resto() -> void:
	var p := _partita_nuova()
	for stadio in range(1, 5):
		_apri_lo_strato(p.albero, stadio)
	p._nuova_run()
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(p.album.copie_di("Stella di neutroni") == 0 and p.resti_delle_stelle_chiuse().is_empty()
		and not "Stella di neutroni" in r["voci"], "senza il nodo la stella massiccia non lascia la stella di neutroni")
	controlla(p.album.copie_di("Resto di supernova") == 1, "ma il resto di supernova, il gas, arriva")
	p.albero.livelli["stella_di_neutroni"] = 1
	_gioca_fino_all_avviso(p)
	r = p.fai_reset()
	controlla(p.album.copie_di("Stella di neutroni") == 1 and p.resti_delle_stelle_chiuse() == ["stella di neutroni"],
		"con il nodo la stella di neutroni arriva, nell'album e nello sfondo")
	controlla(AlberoDegliElementi.resto_lasciato(p.albero, "nana bianca") == false
		and AlberoDegliElementi.NODI_DEI_RESTI["nana bianca"] == "nana_bianca_di_carbonio_e_ossigeno",
		"la nana bianca aspetta il nodo Nana bianca di carbonio e ossigeno (R-COS-1652)")
	# Le prime stelle non lasciano resti.
	var q := _partita_nuova()
	_gioca_fino_all_avviso(q)
	q.fai_reset()
	controlla(q.resti_delle_stelle_chiuse().is_empty(), "le prime stelle non lasciano un resto")


# ---------- la metallicita (R-COS-1448, R-COS-1632) ----------

## La somma dei metalli: per ogni generatore il suo prodotto per il peso, solo gli elementi aperti e senza le righe della
## Tavola; all'ultimo generatore della stella massiccia gli elementi dell'esplosione.
func prova_dei_pesi_dei_metalli() -> void:
	var p := _partita_nuova()
	var pesi := AlberoDegliElementi.pesi_dei_metalli(p)
	controlla(pesi.size() == 3 and pesi[0] == 0.0 and pesi[1] == 0.0 and pesi[2] == 1.0,
		"nella prima delle prime stelle conta solo il carbonio: l'ossigeno e chiuso: %s" % [pesi])
	_apri_lo_strato(p.albero, 1)
	p._nuova_run()
	controlla(vicini(AlberoDegliElementi.pesi_dei_metalli(p)[2], 1.0 + 3.875), "con l'ossigeno aperto, il carbonio e l'ossigeno")
	var m := _partita_nuova()
	for stadio in range(1, 5):
		_apri_lo_strato(m.albero, stadio)
	m._nuova_run()
	var atteso := 1.0
	for e in R.AL_RESET:
		if AlberoDegliElementi.elemento_aperto(m.albero, e):
			atteso += float(R.AL_RESET[e])
	controlla(vicini(AlberoDegliElementi.pesi_dei_metalli(m)[6], atteso),
		"al ferro della stella massiccia gli elementi aperti dell'esplosione: %s" % AlberoDegliElementi.pesi_dei_metalli(m)[6])


# ---------- i salvataggi di prima (R-COS-1454) ----------

## Un salvataggio di versione 1 non si converte: si mette da parte con un altro nome, il file resta, e parte una partita
## nuova, dal prologo, con la finestra. Un codice della partita di prima si rifiuta.
func prova_del_salvataggio_di_prima() -> void:
	controlla(Partita.new().a_dizionario()["versione"] == 2, "il salvataggio e di versione 2")
	# Con file di prova suoi, per non toccare il salvataggio vero.
	var percorso := "user://prova_del_salvataggio.json"
	var messo_da_parte := "user://prova_del_salvataggio_di_prima.json"
	var vecchio := _partita_di_oggi().a_dizionario()
	vecchio["versione"] = 1
	vecchio["numero_run"] = 37
	var testo := JSON.stringify(vecchio)
	var f := FileAccess.open(percorso, FileAccess.WRITE)
	f.store_string(testo)
	f.close()
	var caricata := Salvataggio.carica_da(percorso, messo_da_parte)
	var nuova: Partita = caricata["partita"]
	controlla(caricata.has("di_prima") and nuova.numero_run == 1 and not nuova.prologo.fatto
		and nuova.classe == Classi.PRIME_STELLE, "un salvataggio di versione 1 fa partire una partita nuova, dal prologo")
	var dove: String = caricata.get("di_prima", "")
	controlla(dove != "" and FileAccess.file_exists(dove) and FileAccess.get_file_as_string(dove) == testo
		and not FileAccess.file_exists(percorso), "il file di prima resta, con un altro nome")
	if dove != "":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dove))
	# Un codice della partita di prima: si rifiuta, e la vista dice il perche.
	var dati := {"gioco": "2.18.0", "istante": 0.0, "partita": vecchio}
	var codice := CodiceDellaPartita.PREFISSO + Marshalls.raw_to_base64(
		JSON.stringify(dati).to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP))
	var letto := CodiceDellaPartita.leggi(codice, "9.9.9")
	controlla(letto["esito"] == CodiceDellaPartita.DI_PRIMA_DELL_ALBERO, "un codice di prima dell'albero si rifiuta: %s" % letto["esito"])


## Un salvataggio con il Capitolo 7 comprato quando il suo genitore era la Run del Sole, senza il Censimento galattico
## comprato: si apre senza perdere niente, e il nodo comprato si vede ancora nell'albero.
func prova_del_capitolo_7_comprato_con_il_genitore_di_prima() -> void:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(7)
	p.albero.livelli["censimento_galattico"] = 0
	var id: String = AlberoDegliElementi.NODI_DELLE_APERTURE[7]
	controlla(AlberoDegliElementi.aperto(p.albero, id), "il nodo del capitolo 7 parte comprato")
	var q := PartitaInDizionario.da_dizionario(p.a_dizionario())
	controlla(AlberoDegliElementi.aperto(q.albero, id) and q.aperto_il_capitolo(7),
		"il salvataggio tiene il nodo del capitolo 7 e il capitolo aperto")
	controlla(AlberoDegliElementi.visibile(q, id), "il nodo comprato si vede anche con il genitore chiuso")


## Una porta del picco come nella copia del simulatore: [picco, tappa], o niente. Il JSON scrive la tappa come numero
## con la virgola.
func _stessa_porta(nostra: Variant, del_simulatore: Variant) -> bool:
	if nostra == null or del_simulatore == null:
		return nostra == null and del_simulatore == null
	return String(nostra[0]) == String(del_simulatore[0]) and int(nostra[1]) == int(del_simulatore[1])


# ---------- il frettoloso del simulatore (prompt 96) ----------

## Le prime run del frettoloso sempre presente del simulatore, rigiocate con gli stessi nodi comprati (scelta di design del
## prompt 96, motivo "per confronto"): le prove non rifanno la regola d'acquisto, guardano che il prototipo, con gli
## stessi nodi, dia la stessa classe, lo stesso avviso, la stessa metallicita e la stessa spendibile, e apra il capitolo 3
## alla stessa run, con il suo nodo comprato a quel reset (R-COS-1644). Il bonus dell'album della run e quello del
## simulatore, come gli acquisti.
func prova_del_frettoloso_del_simulatore() -> void:
	var p := _partita_nuova()
	# "capitolo_3" del simulatore e vero nella sola run in cui il capitolo si apre: il prototipo lo tiene aperto dopo.
	var capitolo_3_aperto := false
	for x in caso("albero_degli_elementi/frettoloso"):
		var dove := "run %d" % int(x["run"])
		if p.classe != String(x["classe"]):
			controlla(p.scegli_classe(String(x["classe"])), "%s: la classe %s si gioca" % [dove, x["classe"]])
		controlla(p.classe == String(x["classe"]), "%s: la classe e %s, il simulatore dice %s" % [dove, p.classe, x["classe"]])
		var avviso := float(x["avviso_secondi"])
		# Il bonus di Destini stellari della run e quello del simulatore: dalla run 7 l'album del prototipo da le voci rare
		# Magnetar e Pulsar in run diverse dal simulatore, e il bonus cambia. Non e l'albero e non e un errore: il
		# prototipo tira le voci rare a sorte, il simulatore le da al tentativo mediano (R-COS-541). Che a meta dei
		# giocatori i due tornino, anche per la seconda e la terza copia, lo guarda prove_della_tavola_e_degli_album.gd.
		p.album.accrescimento = float(x["accrescimento"])
		p._nuova_run()
		var reset := float(x["reset_secondi"])
		if reset > avviso:
			_gioca_fino_a(p, reset)
		else:
			_gioca_fino_all_avviso(p)
		controlla(vicini(p.secondi_all_avviso, avviso, 1e-6),
			"%s: l'avviso a %s s, il simulatore dice %s" % [dove, p.secondi_all_avviso, avviso])
		controlla(int(p.metallicita_della_formula().a_float()) == int(x["metallicita"]),
			"%s: metallicita %s, il simulatore dice %s" % [dove, p.metallicita_della_formula().testo(), x["metallicita"]])
		var r := p.fai_reset()
		# Il giocatore prende il tronco pronto, prima degli acquisti, come il simulatore (R-COS-1767).
		p.prendi_il_tronco()
		controlla(int((r["metallicita_guadagnata"] as NumeroGrande).a_float()) == int(x["guadagno"])
			and int(p.metallicita_totale.a_float()) == int(x["totale"]),
			"%s: guadagno %s e totale %s, il simulatore dice %s e %s" % [dove, r["metallicita_guadagnata"].testo(),
				p.metallicita_totale.testo(), x["guadagno"], x["totale"]])
		for id in x["comprati"]:
			controlla(p.compra_nodo(String(id)), "%s: si compra %s, come nel simulatore" % [dove, id])
		controlla(int(p.metallicita_spendibile.a_float()) == int(x["spendibile_dopo"]),
			"%s: spendibile dopo gli acquisti %s, il simulatore dice %s" % [dove, p.metallicita_spendibile.testo(),
				x["spendibile_dopo"]])
		capitolo_3_aperto = capitolo_3_aperto or bool(x["capitolo_3"])
		controlla(p.aperto_il_capitolo(3) == capitolo_3_aperto,
			"%s: il capitolo 3 %s, come nel simulatore" % [dove, "aperto" if p.aperto_il_capitolo(3) else "chiuso"])


# ---------- i requisiti della partita (prompt 95 e 96) ----------

## Una partita con tutto l'albero aperto e il capitolo 7, dove ogni requisito della partita c'e: cinque kilonove, le
## porte dei picchi aperte, i resti nell'album, uranio e torio prodotti, le voci comuni dell'album Pianeti, il
## censimento alla soglia, Laniakea.
func _partita_con_tutti_i_requisiti() -> Partita:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(7)
	p.metallicita_totale = NumeroGrande.da(1e6)
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	p.al_reset = true
	p.banco.kilonove_totali = 5
	for picco in AlberoDegliElementi.ARTICOLI_DEI_PICCHI:
		p.elementi_totali[picco] = NumeroGrande.da(1e30)
	for v in [Compagno.NANA_CO, Compagno.STELLA_DI_NEUTRONI, Ragnatela.LANIAKEA] + Capitolo6.VOCI_COMUNI_DEI_PIANETI:
		p.album.aggiungi_copia(v)
	p.elementi_totali["uranio"] = NumeroGrande.da(1.0)
	p.elementi_totali["torio"] = NumeroGrande.da(1.0)
	p.censimento.contatori["disco"] = Capitolo7.SOGLIA_DEL_CENSIMENTO
	# I nodi che chiedono un elemento come prezzo (R-COS-1894): ce n'e abbastanza per tutti.
	for id in Albero.PREZZI_IN_ELEMENTI:
		p.elementi_totali[Albero.PREZZI_IN_ELEMENTI[id][0]] = NumeroGrande.da(1e6)
	return p


## Toglie dalla partita il requisito "chiave" del nodo n.
func _togli_il_requisito(p: Partita, n: Dictionary, chiave: String) -> void:
	match chiave:
		"kilonove":
			p.banco.kilonove_totali = int(n["kilonove"]) - 1
		"porta":
			p.elementi_totali.erase(String(n["porta"][0]))
		"al_posto":
			for v in AlberoDegliElementi.VOCI_DEL_RESTO_AL_POSTO[n["al_posto"]]:
				p.album.copie.erase(v)
		"prodotti":
			p.elementi_totali.erase(String(n["prodotti"][0]))
		"voci_di_pianeti":
			for v in Capitolo6.VOCI_COMUNI_DEI_PIANETI.slice(0, 3):
				p.album.copie.erase(v)
		"censimento":
			p.censimento.contatori["disco"] = Capitolo7.SOGLIA_DEL_CENSIMENTO * 0.99
		"voci":
			p.album.copie.erase(String(n["voci"][0]))
		"capitolo":
			p.capitolo_aperto = AlberoDegliElementi.capitolo_del_nodo(n["id"]) - 1


## Ogni nodo con un requisito della partita: con tutti i requisiti si compra; senza uno di loro, uno alla volta, non si
## compra, e la sua riga nei requisiti non ha la spunta (R-COS-1443).
func prova_dei_requisiti_della_partita() -> void:
	var guardati := 0
	for n in Albero.NODI_DELL_ALBERO:
		var chiavi := ["kilonove", "porta", "al_posto", "prodotti", "voci_di_pianeti", "censimento", "voci"] \
			.filter(func(k): return n.has(k))
		if AlberoDegliElementi.capitolo_del_nodo(n["id"]) > 2:
			chiavi.append("capitolo")
		if chiavi.is_empty():
			continue
		var p := _partita_con_tutti_i_requisiti()
		p.albero.livelli[n["id"]] = 0
		_apri_i_fratelli_prima(p, n["id"])
		controlla(p.nodo_aperto(n["id"]) and p.puo_comprare_nodo(n["id"]), "%s si compra con tutti i requisiti" % n["id"])
		for chiave in chiavi:
			var q := _partita_con_tutti_i_requisiti()
			q.albero.livelli[n["id"]] = 0
			_togli_il_requisito(q, n, chiave)
			var mancano: Array = q.requisiti_del_nodo(n["id"]).filter(func(r): return not r[1])
			controlla(not q.puo_comprare_nodo(n["id"]) and mancano.size() == 1,
				"%s senza il requisito %s non si compra: manca %s" % [n["id"], chiave, mancano])
			guardati += 1
	controlla(guardati >= 30, "i requisiti della partita guardati sono %d" % guardati)


# ---------- le meccaniche e le ricette con il loro nodo (R-COS-1641, R-COS-1642) ----------

## Una partita al capitolo 5 con tutto l'albero aperto, all'inizio della run.
func _partita_al_capitolo_5() -> Partita:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(5)
	p.metallicita_totale = NumeroGrande.da(3000.0)
	return p


## Il posto "compagno": senza il suo nodo nessun resto va al posto; una nana bianca solo con la Nova, una stella di
## neutroni (e la pulsar) solo con la Binaria a raggi X; il buco nero con il solo posto.
func prova_del_compagno_con_i_nodi() -> void:
	for resto in [Compagno.NANA_CO, Compagno.STELLA_DI_NEUTRONI, Compagno.PULSAR, Compagno.BUCO_NERO]:
		var p := _partita_al_capitolo_5()
		p.album.aggiungi_copia(resto)
		if resto == Compagno.STELLA_DI_NEUTRONI:
			p.scegli_classe(Classi.MOLTO_MASSICCIA)
		controlla(p.puo_scegliere_il_compagno(resto), "con tutti i nodi %s va al posto" % resto)
		p.albero.livelli[AlberoDegliElementi.POSTO_COMPAGNO] = 0
		controlla(not p.puo_scegliere_il_compagno(resto) and p.puo_scegliere_il_compagno(""),
			"senza il Posto \"compagno\" %s non va al posto; Nessuno si" % resto)
		p.albero.livelli[AlberoDegliElementi.POSTO_COMPAGNO] = 1
		var suo := AlberoDegliElementi.NOVA if Compagno.fa_novae(resto) else AlberoDegliElementi.BINARIA
		p.albero.livelli[suo] = 0
		var atteso: bool = resto == Compagno.BUCO_NERO
		controlla(p.puo_scegliere_il_compagno(resto) == atteso,
			"senza il nodo %s, %s %s" % [suo, resto, "va al posto" if atteso else "non va al posto"])


## La binaria a raggi X e la Supernova magnetorotazionale solo con il loro nodo.
func prova_delle_esplosioni_con_i_nodi() -> void:
	var p := _partita_al_capitolo_5()
	p.album.aggiungi_copia(Compagno.STELLA_DI_NEUTRONI)
	p.scegli_classe(Classi.MOLTO_MASSICCIA)
	p.scegli_compagno(Compagno.STELLA_DI_NEUTRONI)
	controlla(EsplosioniDelCapitolo3.binaria(p), "con il nodo la binaria a raggi X c'e")
	p.albero.livelli[AlberoDegliElementi.BINARIA] = 0
	controlla(not EsplosioniDelCapitolo3.binaria(p), "senza il nodo Binaria a raggi X no")
	var m := _partita_al_capitolo_5()
	m.albero.livelli["rotazione"] = 1
	controlla(EsplosioniDelCapitolo3.magnetorotazionale_possibile(m), "con il nodo la Supernova magnetorotazionale puo uscire")
	m.albero.livelli[AlberoDegliElementi.MAGNETOROTAZIONALE] = 0
	controlla(not EsplosioniDelCapitolo3.magnetorotazionale_possibile(m), "senza il suo nodo no")


## Il banco fa una ricetta solo con il Banco delle ricette e il nodo della ricetta.
func prova_delle_ricette_con_i_nodi() -> void:
	var p := _partita_al_capitolo_5()
	p.metallicita_totale = NumeroGrande.da(3000.0)
	for i in 2:
		p.album.aggiungi_copia(Compagno.STELLA_DI_NEUTRONI)
		p.album.aggiungi_copia(Compagno.NANA_CO)
	for ricetta in [Banco.KILONOVA, Banco.IA]:
		controlla(p.banco.puo_fare(p, ricetta), "con i nodi il banco fa %s" % ricetta)
		p.albero.livelli[AlberoDegliElementi.NODI_DELLE_RICETTE[ricetta]] = 0
		controlla(not p.banco.puo_fare(p, ricetta) and p.banco.motivo(p, ricetta).begins_with("Serve il nodo"),
			"senza il suo nodo il banco non fa %s, e dice perche" % ricetta)
		p.albero.livelli[AlberoDegliElementi.NODI_DELLE_RICETTE[ricetta]] = 1
	p.albero.livelli[AlberoDegliElementi.BANCO] = 0
	controlla(not p.banco.puo_fare(p, Banco.KILONOVA), "senza il Banco delle ricette nessuna ricetta")
	for ricetta in Banco.RICETTE:
		controlla(AlberoDegliElementi.NODI_DELLE_RICETTE.has(ricetta), "la ricetta %s ha il suo nodo" % ricetta)


## Il censimento conta sempre (R-COS-1642); le voci delle parti dell'album Galassia arrivano solo con il nodo Censimento
## galattico. Il disco del capitolo 5 c'e solo con il Disco protoplanetario.
func prova_del_censimento_e_del_disco_con_i_nodi() -> void:
	for con_il_nodo in [true, false]:
		var p := _partita_al_capitolo_5()
		p.albero.livelli[AlberoDegliElementi.CENSIMENTO] = 1 if con_il_nodo else 0
		for parte in p.censimento.contatori:
			p.censimento.contatori[parte] = 1e9
		var attese := p.censimento.voci_al_reset(func(v): return p.album.copie_di(v))
		var riepilogo := {"voci": [], "totale_prima": p.metallicita_totale}
		var prima := Capitolo7.totale_del_censimento(p)
		Capitolo4.al_reset(p, riepilogo)
		controlla(not attese.is_empty() and attese.all(func(v): return (v in riepilogo["voci"]) == con_il_nodo),
			"%s il nodo Censimento galattico le voci delle parti %s" % ["con" if con_il_nodo else "senza",
				"arrivano" if con_il_nodo else "non arrivano"])
		controlla(Capitolo7.totale_del_censimento(p) > prima, "il censimento conta anche senza il nodo")
		p.albero.livelli[AlberoDegliElementi.DISCO] = 1 if con_il_nodo else 0
		Capitolo5.accendi_il_disco(p)
		controlla(p.disco.attivo == con_il_nodo, "%s il Disco protoplanetario il disco %s" % [
			"con" if con_il_nodo else "senza", "c'e" if con_il_nodo else "non c'e"])


## La quinta kilonova con alcuni elementi chiusi (R-COS-1645): la materia si divide tra quelli aperti, come nel simulatore
## (caso "kilonova").
func prova_della_kilonova_con_elementi_chiusi() -> void:
	var c: Dictionary = caso("albero_degli_elementi/kilonova")
	var p := _partita_di_oggi()
	for e in c["chiusi"]:
		p.albero.livelli[AlberoDegliElementi.nodo_dell_elemento(e)] = 0
	var nostri := Banco.elementi_della_kilonova(int(c["numero"]), p.albero)
	var attesi: Dictionary = c["elementi"]
	var uguali: bool = nostri.size() == attesi.size()
	for e in attesi:
		uguali = uguali and nostri.has(e) and vicini(float(nostri[e]), float(attesi[e]), 1e-9)
	controlla(uguali, "la kilonova %d con %s chiusi da quello del simulatore" % [int(c["numero"]), c["chiusi"]])
	var tutti_chiusi := _partita_di_oggi()
	for e in Banco.elementi_aperti(5):
		tutti_chiusi.albero.livelli[e] = 0
	controlla(Banco.elementi_della_kilonova(5, tutti_chiusi.albero).is_empty(), "senza elementi aperti la kilonova non da elementi")


# ---------- le aperture dei capitoli con il loro nodo (R-COS-1644) ----------

## Ogni capitolo dal 4 al finale: con le condizioni e senza il nodo il reset non lo apre; comprato il nodo al reset, il
## capitolo si apre subito, con le sue voci (la Popolazione I, il Fondo cosmico, la prima voce del finale); il capitolo 6
## fa della run che sta per partire la run del Sole.
func prova_delle_aperture_con_il_nodo() -> void:
	var c4 := _partita_di_oggi()
	c4.apri_il_capitolo(3)
	c4.banco.kilonove_totali = 1
	c4.metallicita_totale = NumeroGrande.da(Classi.SOGLIA_DEL_CAPITOLO_4)
	_senza_poi_con(c4, 4, func(p): Capitolo4.al_reset(p, {"voci": [], "totale_prima": p.metallicita_totale}))
	var c5 := _partita_di_oggi()
	c5.apri_il_capitolo(4)
	c5.metallicita_totale = NumeroGrande.da(Capitolo4.SOGLIA_POLVERE)
	_senza_poi_con(c5, 5, func(p): Capitolo5.al_reset(p, {"voci": []}))
	controlla(c5.album.copie_di(Capitolo4.POPOLAZIONE_1) == 1, "con il capitolo 5 la Popolazione I")
	var c6 := _partita_di_oggi()
	c6.apri_il_capitolo(5)
	c6.elementi_totali["uranio"] = NumeroGrande.da(1.0)
	c6.elementi_totali["torio"] = NumeroGrande.da(1.0)
	for v in Capitolo6.VOCI_COMUNI_DEI_PIANETI:
		c6.album.aggiungi_copia(v)
	_senza_poi_con(c6, 6, func(p): Capitolo6.al_reset(p, {"voci": []}))
	controlla(c6.e_la_run_del_sole, "la run che sta per partire e la run del Sole")
	var c7 := _partita_di_oggi()
	c7.apri_il_capitolo(6)
	c7.sole_fatto = true
	c7.album.aggiungi_copia(Capitolo7.ELIOSFERA)
	c7.censimento.contatori["disco"] = Capitolo7.SOGLIA_DEL_CENSIMENTO
	_senza_poi_con(c7, 7, func(p): Capitolo7.al_reset(p, {"voci": []}, 0.0))
	controlla(c7.album.copie_di(Capitolo7.FONDO_COSMICO) == 1, "con il capitolo 7 il Fondo cosmico")
	var f := _partita_di_oggi()
	f.apri_il_capitolo(7)
	f.ragnatela.laniakea = true
	f.album.aggiungi_copia(Ragnatela.LANIAKEA)
	_senza_poi_con(f, Finale.CAPITOLO, func(p): Capitolo7.al_reset(p, {"voci": []}, 0.0))
	controlla(f.finale.aperto, "con il suo nodo il finale si apre")


## Senza il nodo dell'apertura il reset ("al_reset") non apre il capitolo; poi il nodo si compra al reset, e il capitolo
## si apre subito.
func _senza_poi_con(p: Partita, capitolo_n: int, al_reset: Callable) -> void:
	var id: String = AlberoDegliElementi.NODI_DELLE_APERTURE[capitolo_n]
	p.albero.livelli[id] = 0
	_apri_i_fratelli_prima(p, id)
	p._nuova_run()
	al_reset.call(p)
	controlla(not p.aperto_il_capitolo(capitolo_n), "senza il suo nodo il capitolo %d non si apre" % capitolo_n)
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	controlla(p.compra_nodo(id) and p.aperto_il_capitolo(capitolo_n) and int(p.ultima_apertura.get("capitolo", 0)) == capitolo_n,
		"comprato il nodo %s al reset, il capitolo %d si apre subito" % [id, capitolo_n])

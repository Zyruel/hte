extends "res://prove/base_delle_prove.gd"
## Le prove della progressione dell'albero (prompt 109): un figlio alla volta (R-COS-1676), il tronco da prendere
## (R-COS-1677) e che cosa da un elemento alla stella dopo (R-COS-1678). I numeri attesi vengono dal simulatore, nei casi
## del tema progressione_dell_albero (tools/cosmo/casi_di_prova/progressione_dell_albero.py): l'ordine dei figli, i numeri
## degli effetti e le prime 14 run del frettoloso con la vista dell'albero.


## Una partita nuova, finito il prologo, alla prima run delle prime stelle.
func _partita_nuova() -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	return p


## Un albero con aperti i nodi degli elementi dati.
func _albero_con(elementi: Array) -> Albero:
	var a := Albero.new()
	for e in elementi:
		a.livelli[AlberoDegliElementi.nodo_dell_elemento(e)] = 1
	return a


# ---------- l'ordine dei figli (R-COS-1676) ----------

## La copia dell'ordine dei figli e quella del simulatore, genitore per genitore.
func prova_dell_ordine_dei_figli() -> void:
	var dal_simulatore: Dictionary = caso("progressione_dell_albero/ordine")
	controlla(AlberoDegliElementi.ORDINE_DEI_FIGLI.size() == dal_simulatore.size(),
		"%d genitori con l'ordine dei figli, il simulatore dice %d" % [AlberoDegliElementi.ORDINE_DEI_FIGLI.size(), dal_simulatore.size()])
	for g in dal_simulatore:
		controlla(AlberoDegliElementi.ORDINE_DEI_FIGLI.get(g, []) == dal_simulatore[g],
			"i figli di %s: %s, il simulatore dice %s" % [g, AlberoDegliElementi.ORDINE_DEI_FIGLI.get(g, []), dal_simulatore[g]])
	# Ogni figlio dell'ordine e un nodo dell'albero con quel genitore.
	for g in AlberoDegliElementi.ORDINE_DEI_FIGLI:
		for f in AlberoDegliElementi.ORDINE_DEI_FIGLI[g]:
			controlla(Albero.nodo_dell_albero(f).get("genitore", "") == g, "%s e figlio di %s" % [f, g])


## Di un nodo aperto si vede un figlio solo, il primo non ancora aperto; comprato lui, si vede il dopo. Un figlio che si
## vede e non si puo comprare ferma i fratelli dopo di lui (R-COS-1679).
func prova_di_un_figlio_alla_volta() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(100)
	controlla(p.nodo_visibile("innesco") and not p.nodo_visibile("tocco_gas") and not p.nodo_visibile("grumo_di_gas_in_caduta"),
		"dell'Idrogeno si vede solo l'Innesco rapido")
	controlla(not p.puo_comprare_nodo("tocco_gas"), "la Riserva di gas non si compra prima dell'Innesco rapido")
	controlla(p.compra_nodo("innesco") and p.nodo_visibile("tocco_gas") and not p.nodo_visibile("grumo_di_gas_in_caduta"),
		"comprato l'Innesco rapido si vede la Riserva di gas, il Grumo no")
	# L'Azoto, figlio unico da comprare del Carbonio, si vede subito; il Litio, aperto dall'inizio, sempre.
	controlla(p.nodo_visibile("cno") and p.nodo_visibile("litio"), "l'Azoto si vede subito, e il Litio aperto dall'inizio")
	# Del Neon, aperto, il Sodio; l'Alluminio solo dopo.
	_apri_lo_strato(p.albero, 1)
	_apri_lo_strato(p.albero, 2)
	controlla(p.nodo_visibile("sodio") and not p.nodo_visibile("alluminio"), "del Neon si vede il Sodio")
	# La Stella di massa intermedia, che chiede la metallicita totale del capitolo 2, si vede e ferma il Brillamento.
	p.albero.livelli["raffreddamento_del_gas"] = 1
	controlla(not p.nodo_visibile("brillamento_di_nana_rossa"), "il Brillamento aspetta la Stella di massa intermedia")


# ---------- il tronco da prendere (R-COS-1677) ----------

## La supernova debole rende pronto lo strato; il riepilogo lo dice; il tocco lo prende e la run si prepara di nuovo. Un
## nodo pronto non e aperto e non si compra. Si salva e si rilegge. Se il giocatore tocca la nube senza prendere il
## tronco, il primo tocco lo prende.
func prova_del_tronco_da_prendere() -> void:
	var p := _partita_nuova()
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(r["strato_aperto"] == ["ossigeno"] and p.tronco_da_prendere() == ["ossigeno"], "la prima supernova debole rende pronto l'Ossigeno")
	controlla(not AlberoDegliElementi.aperto(p.albero, "ossigeno") and p.nodo_visibile("ossigeno") and not p.puo_comprare_nodo("ossigeno"),
		"l'Ossigeno pronto si vede, non e aperto, e non si compra")
	controlla(not p.nodo_visibile("raffreddamento_del_gas"), "i figli dell'Ossigeno non si vedono prima del tocco")
	var riletta := Partita.da_dizionario(p.a_dizionario())
	controlla(riletta.tronco_da_prendere() == ["ossigeno"], "il nodo pronto si salva e si rilegge")
	controlla(p.prendi_il_tronco() == ["ossigeno"] and AlberoDegliElementi.aperto(p.albero, "ossigeno")
		and p.tronco_da_prendere().is_empty(), "il tocco prende l'Ossigeno")
	controlla(p.nodo_visibile("raffreddamento_del_gas"), "preso l'Ossigeno si vede il suo primo figlio")
	controlla(p.prendi_il_tronco().is_empty(), "un secondo tocco non prende niente")
	# Il primo tocco sulla nube prende il tronco pronto, se il giocatore non l'ha preso.
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(p.tronco_da_prendere() == ["neon", "magnesio"], "la seconda rende pronti il Neon e il Magnesio")
	p.tocca()
	controlla(p.tronco_da_prendere().is_empty() and AlberoDegliElementi.aperto(p.albero, "neon")
		and AlberoDegliElementi.stadio_delle_prime_stelle(p.albero) == 3, "il primo tocco della run li prende, e la run e la terza")


# ---------- gli effetti degli elementi (R-COS-1678) ----------

## I numeri degli effetti sono quelli del simulatore; la quota della polvere con tutti i suoi elementi e il seme di una
## run di intermedia li conta come lui.
func prova_dei_numeri_degli_effetti() -> void:
	var e: Dictionary = caso("progressione_dell_albero/effetti")
	var E := EffettiDegliElementi
	controlla(E.VENTI_DEL_FOSFORO == float(e["venti_del_fosforo"]) and E.INIZIO_DEI_VENTI_DEL_CLORO == float(e["inizio_dei_venti_del_cloro"])
		and E.INNESCO_DELLO_ZOLFO == float(e["innesco_dello_zolfo"]) and E.RISERVA_DEL_FLUORO == float(e["riserva_del_fluoro"])
		and E.FINESTRA_DELLA_PULSAZIONE_DEL_NICHEL == float(e["finestra_della_pulsazione_del_nichel"])
		and E.PERDITA_DI_CALORE_DEL_BORO == float(e["perdita_di_calore_del_boro"])
		and E.COPIE_DI_NANA_BRUNA_DEL_POTASSIO == int(e["copie_di_nana_bruna_del_potassio"]) and E.PARTE_DEL_SEME == float(e["parte_del_seme"])
		and E.POLVERE_PER_PESO == float(e["polvere_per_peso"]), "i fattori degli effetti sono quelli del simulatore")
	controlla(E.PESI_DELLA_POLVERE == e["pesi_della_polvere"], "i pesi della polvere: %s" % [E.PESI_DELLA_POLVERE])
	controlla(E.SEMI_DELLA_RIGA_DEL_NEON == e["semi_della_riga_del_neon"] and E.SEMI_DELLA_CATTURA_LENTA == e["semi_della_cattura_lenta"]
		and E.SEMI_CHE_DECADONO == e["semi_che_decadono"], "i semi sono quelli del simulatore")
	controlla(E.SEMI_DELLA_CATTURA_RAPIDA == e["semi_della_cattura_rapida"], "i semi della cattura rapida sono quelli del simulatore")
	# Le attese: il simulatore chiama gli eventi con il suo nome breve.
	var nomi_brevi := {"grumo": "Grumo di gas in caduta", "raggio": "Raggio cosmico", "brillamento": "Brillamento di nana rossa"}
	for el in e["attese"]:
		var a: Array = e["attese"][el]
		controlla(E.ATTESE.has(el) and E.ATTESE[el][0] == nomi_brevi[a[0]] and float(E.ATTESE[el][1]) == float(a[1]),
			"l'attesa di %s" % el)
	controlla(E.ATTESE.size() == e["attese"].size(), "tre elementi accorciano un'attesa")
	for el in e["nodi_degli_elementi"]:
		controlla(AlberoDegliElementi.nodo_dell_elemento(el) == e["nodi_degli_elementi"][el], "il nodo di %s" % el)
	controlla(vicini(E.quota_della_polvere(_albero_con(E.PESI_DELLA_POLVERE.keys())), float(e["quota_della_polvere_con_tutti"])),
		"la quota della polvere con tutti i suoi elementi: %s" % E.quota_della_polvere(_albero_con(E.PESI_DELLA_POLVERE.keys())))
	controlla(E.quota_della_polvere(Albero.new()) == 1.0, "senza elementi della polvere la quota non cambia")
	var s: Dictionary = e["seme_di_una_run_di_intermedia"]
	var totali := {}
	for el in s["totali_prima"]:
		totali[el] = NumeroGrande.da(float(s["totali_prima"][el]))
	var a := _albero_con(["stronzio", "bario", "tecnezio", "rubidio"])
	var semi := E.semi(a, totali, true, false)
	controlla(semi.size() == s["seme"].size(), "i semi della run di intermedia: %s" % [semi.keys()])
	for el in s["seme"]:
		controlla(semi.has(el) and vicini((semi[el] as NumeroGrande).a_float(), float(s["seme"][el])),
			"il seme di %s: %s, il simulatore dice %s" % [el, semi.get(el), s["seme"][el]])
	controlla(E.semi(a, totali, false, true).keys() == ["rubidio"], "la riga del neon ha il seme del rubidio")
	# I semi della cattura rapida e quelli dei radioattivi, come il simulatore li conta (prompt 113).
	for nome in ["seme_della_cattura_rapida", "seme_dei_radioattivi_nella_cattura_lenta"]:
		var s2: Dictionary = e[nome]
		var tot2 := {}
		for el in s2["totali_prima"]:
			tot2[el] = NumeroGrande.da(float(s2["totali_prima"][el]))
		var a2 := _albero_con(tot2.keys() + ["rodio", "samario", "piombo"])
		var semi2 := E.semi(a2, tot2, nome != "seme_della_cattura_rapida", false, nome == "seme_della_cattura_rapida")
		controlla(semi2.size() == s2["seme"].size(), "%s: %s" % [nome, semi2.keys()])
		for el in s2["seme"]:
			controlla(semi2.has(el) and vicini((semi2[el] as NumeroGrande).a_float(), float(s2["seme"][el])),
				"%s, il seme di %s: %s, il simulatore dice %s" % [nome, el, semi2.get(el), s2["seme"][el]])
	controlla(E.semi(a, totali, false, false).is_empty(), "senza una cattura partita non c'e nessun seme")
	a.effetti_accesi = false
	controlla(E.semi(a, totali, true, true).is_empty() and E.quota_della_polvere(a) == 1.0, "con gli effetti spenti niente")


## Ogni effetto nella partita: lo zolfo l'innesco, il fosforo i venti, il nichel la finestra, il boro il calore, il
## fluoro la riserva, il sodio la nana bruna, l'argon il Grumo. Gli elementi del tronco non hanno effetti (R-COS-1711).
func prova_degli_effetti_nella_partita() -> void:
	var p := _partita_nuova()
	var base := p.soglia_di_innesco()
	p.albero.livelli["zolfo"] = 1
	controlla(vicini(p.soglia_di_innesco(), base * 0.8), "con lo zolfo l'innesco chiede l'80%% dell'idrogeno: %s" % p.soglia_di_innesco())
	var a := Albero.new()
	a.livelli["venti"] = 1
	var senza := a.venti(10.0, 0.0, 1e9)
	a.livelli["fosforo"] = 1
	controlla(vicini(a.venti(10.0, 0.0, 1e9), senza * 1.25), "con il fosforo i venti danno il 25% in piu")
	var t := Tocco.new()
	a.livelli["nichel"] = 1
	a.livelli["boro"] = 1
	t.calore = 50.0
	t.avanza(1.0, a)
	controlla(vicini(t.finestra, Tocco.FINESTRA * 1.25) and vicini(t.calore, 50.0 - Tocco.CALORE_PERSO_AL_SECONDO * 0.8),
		"con il nichel la finestra e piu larga, con il boro il calore si perde piu piano")
	a.livelli["tocco_gas"] = 1
	a.livelli["fluoro"] = 1
	controlla(vicini(float(t.tocca(a, Tocco.GAS)["secondi_di_gas"]), Tocco.SECONDI_DI_GAS[0] * 1.25), "con il fluoro la riserva da piu gas")
	controlla(EffettiDegliElementi.copie_di_nana_bruna_in_piu(_albero_con(["potassio"])) == 1, "con il potassio una Nana bruna in piu")
	var ev := Eventi.new()
	ev.caso.seed = 7
	var senza_argon := ev._attesa("Grumo di gas in caduta", Albero.new())
	ev.caso.seed = 7
	controlla(vicini(ev._attesa("Grumo di gas in caduta", _albero_con(["argon"])), senza_argon * 0.8), "con l'argon il Grumo arriva prima")
	for el in ["idrogeno", "elio", "litio", "carbonio", "ossigeno", "neon", "magnesio", "silicio", "ferro"]:
		controlla(EffettiDegliElementi.frase(el) == "", "%s, del tronco, non ha un effetto in numeri" % el)
	controlla(EffettiDegliElementi.frase("zolfo") != "" and EffettiDegliElementi.frase("bario") != "", "gli elementi dei rami hanno la frase")
	for el in ["selenio", "oro", "plutonio", "radio", "astato", "osmio", "uranio"]:
		controlla(EffettiDegliElementi.frase(el) != "", "%s, dalla kilonova o dalla run del Sole, ha la frase" % el)
	for el in ["indio", "tellurio", "xeno", "promezio"]:
		controlla(EffettiDegliElementi.frase(el) == "", "%s, un orologio del finale, non ha un seme (prompt 113)" % el)


## I semi della cattura rapida al reset (prompt 113): la run che ha fatto una kilonova da all'elemento aperto la parte del
## seme di quanto la partita ne ha prodotto prima di lei; senza la kilonova niente. Il seme resta sull'elemento e non ha il
## fattore di resa.
func prova_dei_semi_della_cattura_rapida_al_reset() -> void:
	var p := _partita_nuova()
	p.albero.livelli[AlberoDegliElementi.nodo_dell_elemento("selenio")] = 1
	p.elementi_totali["selenio"] = NumeroGrande.da(1000.0)
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(not (r["semi"] as Dictionary).has("selenio"), "senza una kilonova in questa run il selenio non fa da seme")
	p._nuova_run()
	p.banco.run_dell_ultima_kilonova = p.numero_run
	controlla(p.banco.kilonova_in_questa_run(p), "la kilonova e di questa run")
	_gioca_fino_all_avviso(p)
	r = p.fai_reset()
	controlla((r["semi"] as Dictionary).has("selenio") and vicini((r["semi"]["selenio"] as NumeroGrande).a_float(), 10.0),
		"con una kilonova il selenio da l'1%% di quello gia prodotto: %s" % [r["semi"]])
	controlla(vicini((p.elementi_totali["selenio"] as NumeroGrande).a_float(), 1010.0), "il seme entra nei totali: %s" % p.elementi_totali["selenio"])
	var salvato := Banco.da_dizionario(p.banco.a_dizionario())
	controlla(salvato.run_dell_ultima_kilonova == p.banco.run_dell_ultima_kilonova, "il numero della run della kilonova si salva")


# ---------- il frettoloso del simulatore, con la vista dell'albero ----------

## Le prime 14 run del frettoloso del simulatore, rigiocate con gli stessi acquisti: il giocatore prende il tronco pronto
## e compra come il simulatore; la metallicita, la spendibile, e che cosa vede nell'albero dopo gli acquisti, sono quelli
## del simulatore: i nodi aperti, quelli col nome e i punti di domanda. Il bonus dell'album della run e quello del
## simulatore, come nella prova dell'albero degli elementi (le voci rare il prototipo le tira a sorte).
func prova_del_frettoloso_con_la_vista() -> void:
	var p := _partita_nuova()
	for x in caso("progressione_dell_albero/frettoloso"):
		var dove := "run %d" % int(x["run"])
		if p.classe != String(x["classe"]):
			controlla(p.scegli_classe(String(x["classe"])), "%s: la classe %s si gioca" % [dove, x["classe"]])
		p.album.accrescimento = float(x["accrescimento"])
		p._nuova_run()
		var reset := float(x["reset_secondi"])
		if reset > float(x["avviso_secondi"]):
			_gioca_fino_a(p, reset)
		else:
			_gioca_fino_all_avviso(p)
		var r := p.fai_reset()
		p.prendi_il_tronco()
		controlla(int((r["metallicita_guadagnata"] as NumeroGrande).a_float()) == int(x["guadagno"])
			and int(p.metallicita_totale.a_float()) == int(x["totale"]),
			"%s: guadagno %s e totale %s, il simulatore dice %s e %s" % [dove, r["metallicita_guadagnata"].testo(),
				p.metallicita_totale.testo(), x["guadagno"], x["totale"]])
		for id in x["comprati"]:
			controlla(p.compra_nodo(String(id)), "%s: si compra %s, come nel simulatore" % [dove, id])
		controlla(int(p.metallicita_spendibile.a_float()) == int(x["spendibile_dopo"]),
			"%s: spendibile %s, il simulatore dice %s" % [dove, p.metallicita_spendibile.testo(), x["spendibile_dopo"]])
		var vista := _vista(p)
		for parte in ["aperti", "col_nome", "punti_di_domanda"]:
			var attesi: Array = x[parte].duplicate()
			attesi.sort()
			controlla(vista[parte] == attesi, "%s, %s: %s, il simulatore dice %s" % [dove, parte, vista[parte], attesi])


## Che cosa vede il giocatore nell'albero: i nodi aperti, i nodi visibili non aperti con il nome e quelli da scoprire,
## ogni elenco in ordine alfabetico.
func _vista(p: Partita) -> Dictionary:
	var v := {"aperti": [], "col_nome": [], "punti_di_domanda": []}
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		if AlberoDegliElementi.aperto(p.albero, id):
			v["aperti"].append(id)
		elif p.nodo_visibile(id):
			v["col_nome" if p.nodo_noto(id) else "punti_di_domanda"].append(id)
	for k in v:
		v[k].sort()
	return v

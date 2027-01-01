extends "res://prove/base_delle_prove.gd"
## Le prove della progressione dell'albero: un figlio alla volta (R-COS-1676), il tronco da prendere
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


## Un albero con aperti tutti gli elementi dei sette processi: tutti i processi sono completi (R-COS-1887).
func _albero_con_tutti_gli_elementi() -> Albero:
	var tutti := []
	for processo in EffettiDegliElementi.processi():
		tutti.append_array(EffettiDegliElementi.elementi_del_processo(processo))
	return _albero_con(tutti)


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
	controlla(not p.puo_comprare_nodo("tocco_gas"), "la Pioggia di gas non si compra prima dell'Innesco rapido")
	controlla(p.compra_nodo("innesco") and p.nodo_visibile("tocco_gas") and not p.nodo_visibile("grumo_di_gas_in_caduta"),
		"comprato l'Innesco rapido si vede la Pioggia di gas, il Grumo no")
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
		and E.INNESCO_DELLO_ZOLFO == float(e["innesco_dello_zolfo"]) and E.GAS_DEL_FLUORO == float(e["gas_del_fluoro"])
		and E.BLOCCHI_DI_GIALLO_DEL_NICHEL == float(e["blocchi_di_giallo_del_nichel"])
		and E.PERDITA_DI_CALORE_DEL_BORO == float(e["perdita_di_calore_del_boro"])
		and E.COPIE_DI_NANA_BRUNA_DEL_POTASSIO == int(e["copie_di_nana_bruna_del_potassio"]) and E.PARTE_DEL_SEME == float(e["parte_del_seme"])
		and E.POLVERE_PER_PESO == float(e["polvere_per_peso"]), "i fattori degli effetti sono quelli del simulatore")
	# I pesi della polvere del simulatore e, a parte, quelli del tronco (R-COS-1846): il gioco li tiene in un elenco solo.
	var tronco: Dictionary = e["tronco"]
	var pesi := E.PESI_DELLA_POLVERE.duplicate()
	for el in tronco["pesi_della_polvere_del_tronco"]:
		controlla(pesi.has(el) and pesi[el] == float(tronco["pesi_della_polvere_del_tronco"][el]), "il peso nella polvere di %s e quello del simulatore" % el)
		pesi.erase(el)
	controlla(pesi == e["pesi_della_polvere"], "i pesi della polvere: %s" % [E.PESI_DELLA_POLVERE])
	controlla(tronco["attivo"] and E.VENTI_DEL_FERRO == float(tronco["venti_del_ferro"]),
		"gli effetti del tronco sono quelli del simulatore, e accesi")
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
	# Con aperti solo gli elementi della polvere nessun processo e completo: i pesi contano uno. Con tutti gli elementi
	# aperti tutti i processi sono completi, e i conti sono quelli del simulatore.
	var senza_processi: float = float(e["tutti_aperti"]["quota_della_polvere_senza_processi"])
	controlla(vicini(E.quota_della_polvere(_albero_con(E.PESI_DELLA_POLVERE.keys())), senza_processi),
		"la quota della polvere con tutti i suoi elementi, senza processi completi: %s" % E.quota_della_polvere(_albero_con(E.PESI_DELLA_POLVERE.keys())))
	var tutti := _albero_con_tutti_gli_elementi()
	controlla(vicini(E.quota_della_polvere(tutti), float(e["quota_della_polvere_con_tutti"])),
		"la quota della polvere con tutti i processi completi: %s" % E.quota_della_polvere(tutti))
	controlla(vicini(E.quota_della_polvere(tutti), float(e["tutti_aperti"]["quota_della_polvere"])), "la stessa quota nel caso del simulatore")
	var t: Dictionary = e["tutti_aperti"]
	controlla(vicini(E.fattore_dei_venti(tutti), float(t["fattore_dei_venti"])) and vicini(E.inizio_dei_venti(tutti), float(t["inizio_dei_venti"]))
		and vicini(E.fattore_dell_innesco(tutti), float(t["innesco"])) and vicini(E.fattore_del_gas(tutti), float(t["fattore_del_gas"]))
		and E.copie_di_nana_bruna_in_piu(tutti) == int(t["copie_di_nana_bruna"]),
		"con i sette processi completi i venti, l'inizio dei venti, l'innesco, il gas e le copie sono quelli del simulatore")
	# I sette processi: gli elementi di ognuno, e il peso del processo completo (R-COS-1887).
	controlla(E.PESO_DEL_PROCESSO_COMPLETO == int(e["peso_del_processo_completo"]), "il processo completo pesa come nel simulatore")
	controlla(E.processi().size() == e["processi"].size(), "sette processi")
	var quanti := []
	for processo in E.processi():
		var del_simulatore: Array = e["processi"][processo]
		var nostri: Array = E.elementi_del_processo(processo)
		controlla(nostri.size() == del_simulatore.size(), "il processo %s ha %d elementi, il simulatore %d" % [processo, nostri.size(), del_simulatore.size()])
		for el in del_simulatore:
			controlla(E.processo_dell_elemento(el) == processo, "%s sta nel processo %s" % [el, processo])
		quanti.append(nostri.size())
	controlla(quanti == [18, 2, 9, 5, 23, 28, 8], "elementi per processo: %s" % [quanti])
	# Il processo Raggio cosmico, berillio e boro: con il solo berillio l'attesa e 0,5, con tutti e due diventa 0,33.
	var raggio := _albero_con(["berillio"])
	controlla(vicini(E.fattore_dell_attesa(raggio, "Raggio cosmico"), float(e["raggio_cosmico_completo"]["attesa_del_raggio_solo_berillio"])),
		"il berillio solo: l'attesa del Raggio cosmico e ×0,5")
	raggio = _albero_con(["berillio", "boro"])
	controlla(E.processo_completo(raggio, "raggio_cosmico") and E.processi_completi(raggio) == ["raggio_cosmico"], "berillio e boro completano il processo Raggio cosmico")
	controlla(vicini(E.fattore_dell_attesa(raggio, "Raggio cosmico"), float(e["raggio_cosmico_completo"]["attesa_del_raggio_berillio_e_boro"])),
		"con il processo completo l'attesa del Raggio cosmico e ×0,33")
	controlla(E.peso(raggio, "berillio") == 2 and E.peso(_albero_con(["berillio"]), "berillio") == 1, "un elemento di un processo completo conta due")
	controlla(E.quota_della_polvere(Albero.new()) == 1.0, "senza elementi della polvere la quota non cambia")
	var s: Dictionary = e["seme_di_una_run_di_intermedia"]
	var totali := {}
	for el in s["totali_prima"]:
		totali[el] = NumeroGrande.da(float(s["totali_prima"][el]))
	# Il caso del simulatore ha tutti gli elementi aperti, quindi i processi completi: il seme e doppio.
	var a := _albero_con_tutti_gli_elementi()
	var semi := E.semi(a, totali, true, false)
	controlla(semi.size() == s["seme"].size(), "i semi della run di intermedia: %s" % [semi.keys()])
	for el in s["seme"]:
		controlla(semi.has(el) and vicini((semi[el] as NumeroGrande).a_float(), float(s["seme"][el])),
			"il seme di %s: %s, il simulatore dice %s" % [el, semi.get(el), s["seme"][el]])
	controlla(E.semi(a, totali, false, true).keys() == ["rubidio"], "la riga del neon ha il seme del rubidio")
	# I semi della cattura rapida e quelli dei radioattivi, come il simulatore li conta.
	for nome in ["seme_della_cattura_rapida", "seme_dei_radioattivi_nella_cattura_lenta"]:
		var s2: Dictionary = e[nome]
		var tot2 := {}
		for el in s2["totali_prima"]:
			tot2[el] = NumeroGrande.da(float(s2["totali_prima"][el]))
		var a2 := _albero_con_tutti_gli_elementi()
		var semi2 := E.semi(a2, tot2, nome != "seme_della_cattura_rapida", false, nome == "seme_della_cattura_rapida")
		controlla(semi2.size() == s2["seme"].size(), "%s: %s" % [nome, semi2.keys()])
		for el in s2["seme"]:
			controlla(semi2.has(el) and vicini((semi2[el] as NumeroGrande).a_float(), float(s2["seme"][el])),
				"%s, il seme di %s: %s, il simulatore dice %s" % [nome, el, semi2.get(el), s2["seme"][el]])
	controlla(E.semi(a, totali, false, false).is_empty(), "senza una cattura partita non c'e nessun seme")
	a.effetti_accesi = false
	controlla(E.semi(a, totali, true, true).is_empty() and E.quota_della_polvere(a) == 1.0, "con gli effetti spenti niente")


## Ogni effetto nella partita: lo zolfo l'innesco, il fosforo i venti, il nichel il giallo, il boro il calore, il
## fluoro il gas dei tocchi, il sodio la nana bruna, l'argon il Grumo, e nel tronco: il ferro i venti, carbonio,
## ossigeno, magnesio, silicio e ferro la polvere (R-COS-1846). Idrogeno, elio, litio e neon non hanno effetti.
func prova_degli_effetti_nella_partita() -> void:
	var p := _partita_nuova()
	var base := p.soglia_di_innesco()
	p.albero.livelli["zolfo"] = 1
	controlla(vicini(p.soglia_di_innesco(), base * 0.5), "con lo zolfo l'innesco chiede il 50%% dell'idrogeno: %s" % p.soglia_di_innesco())
	var a := Albero.new()
	a.livelli["venti"] = 1
	var senza := a.venti(10.0, 0.0, 1e9)
	a.livelli["fosforo"] = 1
	controlla(vicini(a.venti(10.0, 0.0, 1e9), senza * 2.0), "con il fosforo i venti raddoppiano")
	var t := Tocco.new()
	a.livelli["nichel"] = 1
	a.livelli["boro"] = 1
	t.calore = 5.0
	t.avanza(1.0, a)
	controlla(vicini(Tocco.barra(a)["giallo"], Tocco.GIALLO_DEL_CALORE - 1.0) and vicini(t.calore, 5.0 - 0.5 / Tocco.SECONDI_PER_BLOCCO),
		"con il nichel il giallo ha un blocco in meno, con il boro il calore si perde piu piano")
	a.livelli["tocco_gas"] = 1
	a.livelli["fluoro"] = 1
	controlla(vicini(float(t.tocca(a, Tocco.GAS)["secondi_di_gas"]), Tocco.SECONDI_DI_GAS[0] * 2.0), "con il fluoro la Pioggia di gas da piu gas")
	controlla(EffettiDegliElementi.copie_di_nana_bruna_in_piu(_albero_con(["potassio"])) == 2, "con il potassio due Nane brune in piu")
	# Il tronco (R-COS-1846): il ferro sui venti, il carbonio, l'ossigeno, il magnesio, il silicio e il ferro sulla polvere.
	# Gli elementi sulla stessa grandezza si moltiplicano o si sommano come gli altri (R-GEN-239). Il carbonio e l'ossigeno
	# non toccano l'innesco: l'innesco e solo dello zolfo.
	var tronco := Albero.new()
	tronco.livelli["carbonio"] = 1
	tronco.livelli["ossigeno"] = 1
	controlla(vicini(EffettiDegliElementi.fattore_dell_innesco(tronco), 1.0), "il carbonio e l'ossigeno non cambiano l'innesco")
	controlla(vicini(EffettiDegliElementi.quota_della_polvere(tronco), 1.0 + 1.0 * (0.39 + 0.42)), "il carbonio e l'ossigeno sono nella polvere")
	tronco = Albero.new()
	tronco.livelli["ferro"] = 1
	controlla(vicini(EffettiDegliElementi.fattore_dei_venti(tronco), 2.0), "il ferro porta i venti a 2")
	tronco.livelli["fosforo"] = 1
	controlla(vicini(EffettiDegliElementi.fattore_dei_venti(tronco), 4.0), "il ferro e il fosforo si moltiplicano sui venti")
	controlla(vicini(EffettiDegliElementi.quota_della_polvere(tronco), 1.0 + 1.0 * 0.994), "il ferro e nella polvere, con il suo peso")
	tronco.livelli["magnesio"] = 1
	tronco.livelli["silicio"] = 1
	controlla(vicini(EffettiDegliElementi.quota_della_polvere(tronco), 1.0 + 1.0 * (0.994 + 0.95 + 0.96)), "magnesio, silicio e ferro si sommano nella polvere")
	var ev := Eventi.new()
	ev.caso.seed = 7
	var senza_argon := ev._attesa("Grumo di gas in caduta", Albero.new())
	ev.caso.seed = 7
	controlla(vicini(ev._attesa("Grumo di gas in caduta", _albero_con(["argon"])), senza_argon * 0.5), "con l'argon il Grumo arriva prima")
	for el in ["idrogeno", "elio", "litio", "neon"]:
		controlla(EffettiDegliElementi.frase(el) == "", "%s, del tronco, non ha un effetto in numeri" % el)
	for el in ["carbonio", "ossigeno", "magnesio", "silicio", "ferro"]:
		controlla(EffettiDegliElementi.frase(el) != "", "%s, del tronco, ha un effetto in numeri (R-COS-1846)" % el)
	controlla(EffettiDegliElementi.frase("zolfo") != "" and EffettiDegliElementi.frase("bario") != "", "gli elementi dei rami hanno la frase")
	for el in ["selenio", "oro", "plutonio", "radio", "astato", "osmio", "uranio"]:
		controlla(EffettiDegliElementi.frase(el) != "", "%s, dalla kilonova o dalla run del Sole, ha la frase" % el)
	for el in ["indio", "tellurio", "xeno", "promezio"]:
		controlla(EffettiDegliElementi.frase(el) == "", "%s, un orologio del finale, non ha un seme (prompt 113)" % el)


## Gli effetti che agiscono nella run, per la Run (R-COS-1851): solo quelli degli elementi comprati e solo dove
## agiscono: i venti non nella stella intermedia e non senza Venti stellari, la polvere e i semi solo nella intermedia, il
## tocco solo con il suo nodo. La polvere e i semi sono una voce sola.
func prova_degli_effetti_nella_run() -> void:
	var p := _partita_nuova()
	var E := EffettiDegliElementi
	p.classe = Classi.MASSICCIA
	# Il carbonio e aperto dall'inizio e sta nella polvere (R-COS-1846): qui si parte senza.
	p.albero.livelli["carbonio"] = 0
	controlla(E.nella_run(p).is_empty(), "senza elementi comprati la Run non dice effetti")
	p.albero.livelli["zolfo"] = 1
	p.albero.livelli["fosforo"] = 1
	p.albero.livelli["fluoro"] = 1
	p.albero.livelli["sodio"] = 1
	var elementi := func(voci: Array) -> Array:
		var tutti := []
		for v in voci:
			tutti.append_array(v["elementi"])
		return tutti
	# Senza Venti stellari il fosforo non agisce, e senza la Pioggia di gas il fluoro neppure.
	controlla(elementi.call(E.nella_run(p)) == ["zolfo", "sodio"], "senza Venti e senza Pioggia: zolfo e sodio, %s" % [elementi.call(E.nella_run(p))])
	p.albero.livelli["venti"] = 1
	p.albero.livelli["tocco_gas"] = 1
	controlla(elementi.call(E.nella_run(p)) == ["fosforo", "zolfo", "sodio", "fluoro"], "con Venti e Pioggia: %s" % [elementi.call(E.nella_run(p))])
	for v in E.nella_run(p):
		controlla(v["riga"] != "" and v["breve"] != "" and v["riga"].begins_with(String(v["breve"]).get_slice(":", 0)),
			"ogni effetto ha la riga e la riga breve, che cominciano con lo stesso nome: %s" % [v])
	# La stella intermedia non ha i venti, ma ha la polvere e i semi: una voce sola ciascuno.
	p.albero.livelli["titanio"] = 1
	p.albero.livelli["cromo"] = 1
	p.albero.livelli["stronzio"] = 1
	controlla(elementi.call(E.nella_run(p)).has("titanio") == false, "la massiccia non ha la polvere")
	p.classe = Classi.INTERMEDIA
	var voci := E.nella_run(p)
	controlla(not elementi.call(voci).has("fosforo"), "la intermedia non ha i venti")
	var polvere := voci.filter(func(v): return v["breve"].begins_with("Polvere"))
	var semi := voci.filter(func(v): return v["breve"].begins_with("Semi"))
	controlla(polvere.size() == 1 and polvere[0]["elementi"] == ["titanio", "cromo"], "la polvere e una voce sola con i suoi elementi")
	controlla(semi.size() == 1 and semi[0]["elementi"] == ["stronzio"], "i semi sono una voce sola")
	controlla(polvere[0]["breve"] == "Polvere: quota ×%s" % E._cifra(E.quota_della_polvere(p.albero)), "la polvere dice la quota vera: %s" % polvere[0]["breve"])
	controlla("con il 2% di quello" in semi[0]["riga"], "i semi di un processo incompleto danno il 2%%: %s" % semi[0]["riga"])
	# Con il processo completo il seme raddoppia (R-COS-1887), e la Run e la frase di ripiego dicono il numero vero.
	for el in E.elementi_del_processo(E.processo_dell_elemento("stronzio")):
		p.albero.livelli[AlberoDegliElementi.nodo_dell_elemento(el)] = 1
	var completi := E.nella_run(p).filter(func(v): return v["breve"].begins_with("Semi"))
	controlla("con il 4% di quello" in completi[0]["riga"], "a processo completo i semi danno il 4%%: %s" % completi[0]["riga"])
	controlla("il 4% di quanto" in E.frase("stronzio", p.albero), "e la frase di ripiego: %s" % E.frase("stronzio", p.albero))
	# Un seme di un altro processo, incompleto, accanto a quelli completi: la riga dice tutti e due i numeri.
	var altro := ""
	for el in E.SEMI_DELLA_CATTURA_LENTA + E.SEMI_CHE_DECADONO.keys():
		if E.processo_dell_elemento(el) != E.processo_dell_elemento("stronzio"):
			altro = el
			break
	p.albero.livelli[AlberoDegliElementi.nodo_dell_elemento(altro)] = 1
	var misti := E.nella_run(p).filter(func(v): return v["breve"].begins_with("Semi"))
	controlla(E.peso(p.albero, altro) == 1 and "con il 2% o il 4% di quello" in misti[0]["riga"],
		"con %s, di un processo incompleto, la riga dice 2%% o 4%%: %s" % [altro, misti[0]["riga"]])
	# Con gli effetti spenti la Run non dice niente.
	p.albero.effetti_accesi = false
	controlla(E.nella_run(p).is_empty(), "con gli effetti spenti la Run non dice effetti")


## Le percentuali della Run sono intere anche con un processo completo, che porta lo zolfo a un terzo: "67%", non
## "66,667%".
func prova_delle_percentuali_nella_run() -> void:
	var p := _partita_nuova()
	var E := EffettiDegliElementi
	p.albero = _albero_con(E.elementi_del_processo(E.processo_dell_elemento("zolfo")))
	var zolfo := E.nella_run(p).filter(func(v): return v["breve"].begins_with("Zolfo"))
	controlla(E.peso(p.albero, "zolfo") == 2 and "il 67% di idrogeno" in zolfo[0]["riga"],
		"lo zolfo col processo completo dice una percentuale intera: %s" % zolfo[0]["riga"])


## Il numero di prima e quello di dopo nella scheda di un elemento (R-COS-1850): vengono dalle stesse funzioni
## della partita, con il nodo chiuso e con il nodo aperto, e la scheda li ha dopo la frase.
func prova_del_prima_e_dopo_di_un_elemento() -> void:
	var p := _partita_nuova()
	var E := EffettiDegliElementi
	# Il fosforo: Venti stellari al livello 1 danno 0,1 al minuto con la metallicita totale a 0; con il fosforo 0,2.
	controlla("Con Venti stellari ×2" in E.prima_e_dopo(p, "fosforo"), "il fosforo senza Venti stellari dice la condizione")
	p.albero.livelli["venti"] = 1
	var venti := E.prima_e_dopo(p, "fosforo")
	controlla("da 0,100 a 0,200" in venti, "il fosforo: Venti stellari da 0,100 a 0,200: %s" % venti)
	# Lo stesso numero lo da la partita: il dopo e quello del fosforo aperto davvero.
	p.albero.livelli["fosforo"] = 1
	controlla(vicini(p.albero.venti(1.0, 0.0, INF), 0.2), "con il fosforo aperto la partita da il numero del dopo")
	controlla("da 0,100 a 0,200" in E.prima_e_dopo(p, "fosforo"), "il prima e il dopo non dipendono dal nodo aperto o chiuso")
	p.albero.livelli["fosforo"] = 0
	var casi := [
		# Il carbonio e l'ossigeno stanno nella polvere (R-COS-1846), lo zolfo e l'innesco; il carbonio e aperto dall'inizio, e
		# conta nella quota degli altri.
		["carbonio", "passa da ×1 a ×1,39."],
		["ossigeno", "passa da ×1,39 a ×1,81."],
		["zolfo", "passa da 200 a 100."],
		["argon", "Grumo di gas in caduta più spesso: attesa da 45 a 22,5 secondi"],
		["sodio", "Sfuriata della piccola stella più spesso: attesa da 90 a 45 secondi"],
		["berillio", "Raggio cosmico più spesso: attesa da 90 a 45 secondi"],
		["nichel", "i blocchi di giallo passano da 5 a 4."],
		["boro", "un blocco si perde ogni 10 secondi invece che ogni 5."],
		["fluoro", "al livello 1, un tocco passa da 3 a 6 secondi"],
		["titanio", "passa da ×1,39 a ×2,389."],
		["ferro", "passa da 0,100 a 0,200; la metallicità della stella di massa intermedia passa da ×1,39 a ×2,384."],
	]
	for c in casi:
		var t := E.prima_e_dopo(p, c[0])
		controlla(String(c[1]) in t, "%s dice \"%s\": \"%s\"" % [c[0], c[1], t])
	# Il fluoro dice il gas del livello che il giocatore ha, il sodio l'attesa con i nodi della frequenza comprati.
	p.albero.livelli["tocco_gas"] = 2
	controlla("al livello 2, un tocco passa da 6 a 12 secondi" in E.prima_e_dopo(p, "fluoro"), "il fluoro dice il gas del livello 2")
	# Il seme: il 2% di quanto la partita ha gia prodotto, e senza niente prodotto lo dice in parole.
	controlla("finora di stronzio (0)." in E.prima_e_dopo(p, "stronzio"), "il seme di uno stronzio mai prodotto e 0: %s" % E.prima_e_dopo(p, "stronzio"))
	p.elementi_totali["stronzio"] = NumeroGrande.da(1000.0)
	controlla("di stronzio (20)." in E.prima_e_dopo(p, "stronzio"), "il seme dello stronzio e il 2%% di 1000: %s" % E.prima_e_dopo(p, "stronzio"))
	# Chi decade lascia il seme di un altro: la frase dice quale arriva e su che cosa si calcola.
	controlla("parte con rutenio: il " in E.prima_e_dopo(p, "tecnezio"), "il seme del tecnezio e rutenio: %s" % E.prima_e_dopo(p, "tecnezio"))
	controlla("parte con piombo: il " in E.frase("radio"), "il seme del radio e piombo: %s" % E.frase("radio"))
	# Con il processo completo le copie del potassio raddoppiano, e la scheda dice il numero vero.
	var completa := _albero_con(E.elementi_del_processo(E.processo_dell_elemento("potassio")))
	controlla("dà 4 copie" in E.frase("potassio", completa), "le copie del potassio a processo completo: %s" % E.frase("potassio", completa))
	# Idrogeno, elio, litio e neon, e il potassio, non hanno un numero: restano la frase o il ruolo.
	for el in ["idrogeno", "elio", "litio", "neon", "potassio"]:
		controlla(E.prima_e_dopo(p, el) == "", "%s non ha un numero di prima e dopo" % el)
	# Il testo della scheda e una frase sola: con la partita il numero di prima e dopo, senza la frase senza numero.
	controlla(TestiDellAlbero.nella_stella_dopo("zolfo", p) == E.prima_e_dopo(p, "zolfo"),
		"la scheda dello zolfo ha la sola frase con il numero")
	controlla(TestiDellAlbero.nella_stella_dopo("zolfo") == E.frase("zolfo"), "senza la partita la sola frase")
	# Un elemento del tronco con un effetto dice solo il guadagno: il ruolo e nel perche.
	controlla(TestiDellAlbero.nella_stella_dopo("ossigeno", p) == E.prima_e_dopo(p, "ossigeno"),
		"la scheda dell'ossigeno ha il solo guadagno")
	controlla(TestiDellAlbero.nella_stella_dopo("neon", p) == TestiDellAlbero.RUOLI_DEL_TRONCO["neon"], "il neon ha solo il ruolo")
	# L'albero della partita non cambia per il conto.
	controlla(p.albero.livello("fosforo") == 0 and p.albero.livello("argon") == 0, "il conto non tocca l'albero della partita")


## I semi della cattura rapida al reset: la run che ha fatto una kilonova da all'elemento aperto la parte del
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
	controlla((r["semi"] as Dictionary).has("selenio") and vicini((r["semi"]["selenio"] as NumeroGrande).a_float(), 20.0),
		"con una kilonova il selenio da il 2%% di quello gia prodotto: %s" % [r["semi"]])
	controlla(vicini((p.elementi_totali["selenio"] as NumeroGrande).a_float(), 1020.0), "il seme entra nei totali: %s" % p.elementi_totali["selenio"])
	var salvato := Banco.da_dizionario(p.banco.a_dizionario())
	controlla(salvato.run_dell_ultima_kilonova == p.banco.run_dell_ultima_kilonova, "il numero della run della kilonova si salva")


# ---------- il segno dello sblocco (R-COS-1892) ----------

## Un nodo Elemento comprato accende la sua casella nella Tavola prima che l'elemento sia prodotto; il riepilogo dice gli
## elementi nuovi e i processi completati una volta sola; i processi gia annunciati si salvano.
func prova_del_segno_dello_sblocco() -> void:
	var p := _partita_nuova()
	var E := EffettiDegliElementi
	# La casella: il nodo comprato e l'elemento non ancora arrivato.
	controlla(not Tavola.acceso_dall_albero(p, "rodio"), "senza il nodo la casella del rodio non e accesa")
	p.albero.livelli["rodio"] = 1
	controlla(Tavola.acceso_dall_albero(p, "rodio"), "con il nodo comprato la casella del rodio e accesa, prima che sia prodotto")
	var caselle := Tavola.caselle(p)
	controlla(caselle.any(func(c): return c["elemento"] == "rodio" and c["acceso"]), "la casella lo dice a chi la disegna")
	p.albero.livelli["rodio"] = 0
	# Il primo reset: il riepilogo ha gli elementi nuovi; il tronco pronto si prende, poi si compra.
	p.albero.livelli["berillio"] = 1
	p.albero.livelli["boro"] = 1
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(r["elementi_nuovi"] is Array and not (r["elementi_nuovi"] as Array).is_empty(), "il primo reset ha elementi nuovi: %s" % [r["elementi_nuovi"]])
	controlla(r["processi_completati"] == ["raggio_cosmico"], "berillio e boro completano il Raggio cosmico: %s" % [r["processi_completati"]])
	controlla(p.processi_annunciati == ["raggio_cosmico"], "il processo e annunciato")
	# L'acquisto di un nodo Elemento mette l'elemento tra quelli da accendere con un lampo.
	p.prendi_il_tronco()
	p.metallicita_totale = NumeroGrande.da(1000.0)
	p.metallicita_spendibile = NumeroGrande.da(1000.0)
	# Gli elementi arrivati nella run aspettano gia il loro lampo (R-COS-2358): qui si guarda solo quello dell'acquisto.
	p.elementi_accesi_di_recente.clear()
	controlla(p.compra_nodo("cno") and p.elementi_accesi_di_recente == ["azoto"], "comprare un elemento lo mette tra i lampi: %s" % [p.elementi_accesi_di_recente])
	_gioca_fino_all_avviso(p)
	r = p.fai_reset()
	controlla((r["processi_completati"] as Array).is_empty(), "un processo gia annunciato non si annuncia di nuovo")
	var riletta := Partita.da_dizionario(p.a_dizionario())
	controlla(riletta.processi_annunciati == ["raggio_cosmico"], "i processi annunciati si salvano e si rileggono")
	# La riga del processo nella scheda dell'elemento.
	controlla("elementi su 23" in PaginaDelNodo._processo(p, "stronzio") and "conta due volte" in PaginaDelNodo._processo(p, "berillio"),
		"la scheda dice il processo, quanti elementi ha e quando e completo")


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
		# Si arrotonda: a_float() di 113 puo dare 112,99999999999999 (mantissa 1,13 per 10 per 10), e int() lo taglia a 112.
		controlla(roundi((r["metallicita_guadagnata"] as NumeroGrande).a_float()) == roundi(x["guadagno"])
			and roundi(p.metallicita_totale.a_float()) == roundi(x["totale"]),
			"%s: guadagno %s e totale %s, il simulatore dice %s e %s" % [dove, r["metallicita_guadagnata"].testo(),
				p.metallicita_totale.testo(), x["guadagno"], x["totale"]])
		# Il prototipo non rigioca le ricette del banco: le kilonove fatte le prende dal simulatore, per gli elementi che le
		# chiedono (il selenio, comprato alla run 14).
		p.banco.kilonove_totali = maxi(p.banco.kilonove_totali, int(x["kilonove_totali"]))
		for id in x["comprati"]:
			controlla(p.compra_nodo(String(id)), "%s: si compra %s, come nel simulatore" % [dove, id])
		controlla(int(p.metallicita_spendibile.a_float()) == int(x["spendibile_dopo"]),
			"%s: spendibile %s, il simulatore dice %s" % [dove, p.metallicita_spendibile.testo(), x["spendibile_dopo"]])
		var vista := _vista(p)
		for parte in ["aperti", "col_nome", "punti_di_domanda"]:
			var attesi: Array = x[parte].duplicate()
			attesi.sort()
			var nostri: Array = vista[parte].duplicate()
			# Il prototipo rigioca gli acquisti, non le ricette del banco: dalla run in cui il simulatore ha gia fatto la
			# kilonova il selenio, che chiede di essere stato prodotto, e nominato nel simulatore e un punto di domanda qui.
			attesi.erase("selenio")
			nostri.erase("selenio")
			# Il simulatore mostra come punti di domanda i nodi del capitolo 3 appena il nodo del capitolo e comprato; il
			# prototipo li mostra quando il capitolo e aperto, cioe con le voci dell'album (stella di neutroni, nana
			# bianca, buco nero), che qui si tirano a sorte. Alla run 10 il simulatore compra il nodo e
			# subito i suoi figli, il prototipo apre il capitolo al reset dopo: finche non e aperto si guardano gli altri.
			if parte == "punti_di_domanda" and not p.aperto_il_capitolo(3):
				attesi = attesi.filter(func(id): return AlberoDegliElementi.capitolo_del_nodo(id) != 3)
			controlla(nostri == attesi, "%s, %s: %s, il simulatore dice %s" % [dove, parte, vista[parte], attesi])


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

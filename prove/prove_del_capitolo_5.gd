extends "res://prove/base_delle_prove.gd"
## Le prove del capitolo 5 (passo 9b della scaletta, sessione 9b-5, versione 2.9.0): il disco della run (R-COS-280,
## R-COS-593, R-COS-594, R-COS-595, R-COS-597, R-COS-598, R-COS-602), i pianeti che nascono al reset (R-COS-596,
## R-COS-283), le voci rare del disco (R-COS-600, R-COS-601), il disco protoplanetario (R-COS-062), le righe del disco
## (R-COS-178, R-COS-179, R-COS-191, R-COS-193), il peso dell'album Pianeti (R-COS-332, R-COS-371), l'apertura e il
## salvataggio. Dalla sessione 9b-6 (versione 2.10.0) anche l'evento Collisione nel disco di detriti (R-COS-342,
## R-COS-896), con le sue voci (R-COS-063, R-COS-647), i suoi due nodi (R-COS-898) e i quattro nodi del capitolo (da
## R-COS-978 a R-COS-981).
##
## I numeri attesi li scrive il simulatore nel file dei casi (R-GEN-372), con tools/cosmo_casi_di_prova.py, e qui si
## leggono con caso("capitolo_5/..."); le chiamate del simulatore che li danno sono in
## tools/cosmo/casi_di_prova/capitolo_5.py. Le run del disco ("capitolo_5/run") le gioca il disco del prototipo con il
## giocatore del simulatore: meta della polvere a ogni zona, e ogni zona compra appena puo.


func prova_dei_numeri() -> void:
	var n: Dictionary = caso("capitolo_5/numeri")
	controlla(vicini(Capitolo4.SOGLIA_POLVERE, float(n["soglia_polvere"])), "la soglia Polvere e quella del simulatore")
	controlla(vicini(Disco.POLVERE_BASE, float(n["polvere_base"])), "il numero base della polvere (R-COS-602, R-COS-1015)")
	controlla(vicini(Disco.QUOTA_DELLA_ZONA_CALDA, float(n["quota_zona_calda"])), "meta della polvere alla zona calda")
	controlla(vicini(Disco.COSTO_BASE, float(n["costo_base"])) and vicini(Disco.CRESCITA_DEL_COSTO, float(n["crescita_costo"])),
		"il costo delle zone, 10 x 1,15^livello")
	controlla(vicini(Disco.MASSA_PER_LIVELLO, float(n["massa_per_livello"])), "la massa al secondo per livello")
	controlla(Disco.LIVELLI_PER_IL_RADDOPPIO == int(n["passo_mult"]) and vicini(Disco.RADDOPPIO, float(n["fattore"])),
		"il raddoppio ogni 25 livelli, come gli altri generatori")
	for classe in n["gas_minuti"]:
		controlla(vicini(float(Disco.MINUTI_DI_GAS[classe]), float(n["gas_minuti"][classe])),
			"i minuti di gas della %s (R-COS-595)" % classe)
	for zona in [Disco.CALDA, Disco.FREDDA]:
		var attesi: Array = n["gradini_zona_" + zona]
		var nostri: Array = Disco.GRADINI[zona]
		controlla(nostri.size() == attesi.size(), "i gradini della zona %s sono quelli del simulatore" % zona)
		for i in mini(nostri.size(), attesi.size()):
			controlla(vicini(float(nostri[i][0]), float(attesi[i][0])) and nostri[i][1] == attesi[i][1],
				"il gradino %s della zona %s (R-COS-594)" % [attesi[i][1], zona])
	controlla(vicini(Disco.GRADINO_DEL_MONDO_OCEANICO, float(n["gradino_mondo_oceanico"])), "il gradino del mondo oceanico")
	controlla(vicini(Disco.GIOVE_CALDO_QUOTA_DEL_GAS, float(n["giove_caldo_quota_gas"])), "la quota del gas del Giove caldo (R-COS-597)")
	controlla(vicini(Disco.POLVERE_CON_COMPAGNO, float(n["polvere_con_compagno"])), "la polvere con il compagno (R-COS-598)")
	controlla(vicini(Disco.ESPONENTE_DEI_GRADINI, float(n["esponente_dei_gradini"])), "l'esponente dei gradini che salgono (A-COS-334)")
	# Le voci comuni e rare del simulatore sono voci del prototipo: dalla 9b-6 anche il Disco di detriti.
	for v in n["voci_comuni"] + n["voci_rare"]:
		controlla(not DatiDegliAlbum.VOCI.filter(func(x): return x["nome"] == v).is_empty(),
			"la voce %s e nell'album Pianeti" % v)


## Il giocatore del simulatore: ogni zona compra appena la sua meta della polvere paga il prossimo livello.
func _gioca_il_disco(d: Disco, durata: float) -> void:
	for passo in 100000:
		d.compra_da_solo()
		var attesa := d.secondi_al_prossimo_acquisto()
		var resto := durata - d.secondi
		if resto <= 0.0:
			break
		d.avanza(minf(resto, attesa))


func prova_delle_run_del_disco() -> void:
	for r in caso("capitolo_5/run"):
		var d := Disco.new()
		d.prepara(r["classe"], float(r["totale"]), r["compagno"] != "", r["righe"])
		_gioca_il_disco(d, float(r["durata"]))
		var nome: String = r["nome"]
		controlla(vicini(d.polvere_al_secondo, float(r["polvere_al_secondo"])), "%s: la polvere al secondo" % nome)
		controlla(vicini(d.fine_del_gas, float(r["fine_gas"])), "%s: la fine del gas" % nome)
		controlla(d.livelli[Disco.CALDA] == int(r["livelli_calda"]) and d.livelli[Disco.FREDDA] == int(r["livelli_fredda"]),
			"%s: i livelli delle zone, %d e %d (prototipo %d e %d)" % [nome, int(r["livelli_calda"]), int(r["livelli_fredda"]),
			d.livelli[Disco.CALDA], d.livelli[Disco.FREDDA]])
		controlla(vicini(d.massa[Disco.CALDA], float(r["massa_calda"]), 1e-7) and vicini(d.massa[Disco.FREDDA], float(r["massa_fredda"]), 1e-7),
			"%s: le masse dei nuclei al reset, %s e %s (prototipo %s e %s)" % [nome, r["massa_calda"], r["massa_fredda"],
			d.massa[Disco.CALDA], d.massa[Disco.FREDDA]])
		controlla(d.voce[Disco.CALDA] == r["calda"] and d.voce[Disco.FREDDA] == r["fredda"],
			"%s: i pianeti, %s e %s (prototipo %s e %s)" % [nome, r["calda"], r["fredda"], d.voce[Disco.CALDA], d.voce[Disco.FREDDA]])
		if r["calda"] != "":
			controlla(vicini(d.secondo_della_voce[Disco.CALDA], float(r["sec_calda"]), 1e-7), "%s: il secondo del pianeta della zona calda" % nome)
		if r["fredda"] != "":
			controlla(vicini(d.secondo_della_voce[Disco.FREDDA], float(r["sec_fredda"]), 1e-7), "%s: il secondo del pianeta della zona fredda" % nome)


## I gradini salgono con la metallicita (A-COS-334): sotto la soglia Polvere e alla soglia la massa al secondo e quella di
## prima, sopra si divide per il rapporto alla potenza dell'esponente; il salvataggio tiene il numero della run.
func prova_dei_gradini_che_salgono() -> void:
	var alla_soglia := Disco.new()
	alla_soglia.prepara(Classi.INTERMEDIA, Capitolo4.SOGLIA_POLVERE, false, {})
	alla_soglia.livelli[Disco.CALDA] = 10
	var doppio := Disco.new()
	doppio.prepara(Classi.INTERMEDIA, Capitolo4.SOGLIA_POLVERE * 2.0, false, {})
	doppio.livelli[Disco.CALDA] = 10
	controlla(vicini(alla_soglia.lentezza_dei_nuclei, 1.0), "alla soglia Polvere il nucleo cresce come prima")
	controlla(vicini(doppio.lentezza_dei_nuclei, pow(2.0, Disco.ESPONENTE_DEI_GRADINI)),
		"con il doppio della metallicita il nucleo e %s volte piu lento" % pow(2.0, Disco.ESPONENTE_DEI_GRADINI))
	controlla(vicini(doppio.massa_al_secondo(Disco.CALDA) * doppio.lentezza_dei_nuclei, alla_soglia.massa_al_secondo(Disco.CALDA)),
		"la massa al secondo si divide per la lentezza")
	var sotto := Disco.new()
	sotto.prepara(Classi.INTERMEDIA, Capitolo4.SOGLIA_POLVERE * 0.5, false, {})
	controlla(vicini(sotto.lentezza_dei_nuclei, 1.0), "sotto la soglia il nucleo non e piu veloce (mai meno di 1)")
	var letto := Disco.da_dizionario(doppio.a_dizionario())
	controlla(vicini(letto.lentezza_dei_nuclei, doppio.lentezza_dei_nuclei), "il salvataggio tiene la lentezza dei nuclei")
	controlla(vicini(Disco.da_dizionario({"attivo": true}).lentezza_dei_nuclei, 1.0), "un salvataggio di prima non rallenta il nucleo")


func prova_del_gas_e_del_giove_caldo() -> void:
	# Un nucleo freddo che arriva a 95,2 nella seconda meta del gas e un gigante gassoso, nella prima un Giove caldo.
	var d := Disco.new()
	d.prepara(Classi.INTERMEDIA, Capitolo4.SOGLIA_POLVERE, false, {})
	d.livelli[Disco.FREDDA] = 4
	d.avanza(Disco.GIOVE_CALDO_QUOTA_DEL_GAS * d.fine_del_gas + 10.0)
	var tardi: String = d.voce[Disco.FREDDA]
	controlla(tardi == "Nettuniano", "con 0,4 masse terrestri al secondo a meta gas il nucleo e un nettuniano")
	d.avanza(d.fine_del_gas)
	controlla(d.voce[Disco.FREDDA] == Disco.GIGANTE_GASSOSO, "a 95,2 nella seconda meta del gas e un gigante gassoso")
	var presto := Disco.new()
	presto.prepara(Classi.INTERMEDIA, Capitolo4.SOGLIA_POLVERE, false, {})
	presto.livelli[Disco.FREDDA] = 20
	presto.avanza(60.0)
	controlla(presto.voce[Disco.FREDDA] == Disco.GIOVE_CALDO, "a 95,2 nella prima meta del gas e un Giove caldo (R-COS-597)")
	# A gas finito il nucleo freddo non arriva piu ai gradini con il gas: diventa un mondo oceanico.
	var tardo := Disco.new()
	tardo.prepara(Classi.MASSICCIA, Capitolo4.SOGLIA_POLVERE, false, {})
	tardo.avanza(tardo.fine_del_gas + 1.0)
	tardo.livelli[Disco.FREDDA] = 1
	tardo.avanza(30.0)
	controlla(tardo.voce[Disco.FREDDA] == Disco.MONDO_OCEANICO, "un nucleo freddo che arriva a 2 a gas finito e un mondo oceanico (R-COS-288)")
	controlla(tardo.gas_finito() and tardo.gas_che_resta() == 0.0, "il gas e finito")


func prova_degli_acquisti_a_mano() -> void:
	var d := Disco.new()
	d.prepara(Classi.INTERMEDIA, Capitolo4.SOGLIA_POLVERE * 2.0, false, {})
	controlla(not d.puo_comprare(Disco.CALDA), "senza polvere non si compra")
	controlla(vicini(d.secondi_per_pagare(Disco.CALDA), 10.0 / d.polvere_al_secondo), "il tempo che manca al primo livello")
	d.avanza(d.secondi_per_pagare(Disco.CALDA))
	controlla(d.compra(Disco.CALDA) and d.livelli[Disco.CALDA] == 1, "a mano si compra la zona calda con tutta la polvere")
	controlla(vicini(d.polvere_disponibile(), 0.0) and vicini(d.costo(Disco.CALDA), 11.5), "il livello dopo costa 11,5")
	controlla(vicini(d.costo(Disco.FREDDA, 2), 21.5), "due livelli della zona fredda costano 10 + 11,5")
	var spento := Disco.new()
	controlla(not spento.compra(Disco.CALDA) and spento.pianeti().is_empty(), "senza il capitolo 5 il disco non c'e")


func prova_del_peso() -> void:
	var peso: Dictionary = caso("capitolo_5/peso")
	controlla(peso["elementi"] == Capitolo5.ELEMENTI_DEL_PESO, "il peso tocca ferro, ossigeno, silicio e magnesio (R-COS-332)")
	for i in peso["strati_di_prova"].size():
		controlla(vicini(Capitolo5.peso_dei_pianeti(int(peso["strati_di_prova"][i])), float(peso["valori"][i])),
			"il peso dell'album Pianeti con %d strati (R-COS-371)" % int(peso["strati_di_prova"][i]))
	# Nella Tavola il peso alza il livello del ferro, anche con il ferro gia prodotto (retroattivo).
	var p := _partita_di_oggi()
	p.elementi_totali["ferro"] = NumeroGrande.da(Tavola.soglia("ferro") * 4.0)
	var senza := Tavola.livello_di(p, "ferro")
	for v in ["Disco protoplanetario", "Super-Terra"]:
		for i in 3:
			p.album.aggiungi_copia(v)
	var con := Tavola.livello_di(p, "ferro")
	controlla(senza == 2 and p.album.strati_dell_album("Pianeti") == 4, "quattro strati dell'album Pianeti")
	controlla(con == Tavola.livello(NumeroGrande.da(Tavola.soglia("ferro") * 4.0 * (1.0 + 4.0 / 26.0)), Tavola.soglia("ferro")),
		"il ferro conta con il peso 1 + 4/26")
	controlla(Tavola.livello_di(p, "carbonio") == Tavola.livello(p.elementi_totali.get("carbonio", NumeroGrande.zero()), Tavola.soglia("carbonio")),
		"il peso non tocca il carbonio")


func prova_delle_voci_rare() -> void:
	var rare: Dictionary = caso("capitolo_5/rare")
	var album := Album.new()
	for voce in rare:
		var v := album.dati_della_voce(voce)
		controlla(vicini(float(v["partenza"]), float(rare[voce]["partenza"])), "la partenza di %s (R-COS-600, R-COS-601)" % voce)
		controlla(vicini(Album.passo_della_garanzia(v), float(rare[voce]["passo"])), "il passo della garanzia di %s: certa in 20 tentativi" % voce)


func prova_delle_righe_del_disco() -> void:
	var righe: Array = caso("capitolo_5/righe_del_disco")
	for r in righe:
		controlla(RigheDellaTavola.nel_prototipo(r["codice"]), "la riga %s del disco e nel prototipo" % r["codice"])
	var e := RigheDellaTavola.effetti({"magnesio": 5, "silicio": 3, "elio": 2, "alluminio": 4})
	controlla(vicini(e["disco"]["zona_calda"], 1.0 + 0.08 * 8.0), "magnesio e silicio si sommano sulla zona calda (R-GEN-239)")
	controlla(vicini(e["disco"]["col_gas"], 1.16) and vicini(e["disco"]["polvere"], 1.32), "l'elio sulla zona fredda, l'alluminio sulla polvere")
	var d := Disco.new()
	d.prepara(Classi.INTERMEDIA, Capitolo4.SOGLIA_POLVERE, false, e["disco"])
	controlla(vicini(d.polvere_al_secondo, Disco.POLVERE_BASE * 1.32), "la riga dell'alluminio moltiplica la polvere")
	d.livelli[Disco.CALDA] = 1
	d.livelli[Disco.FREDDA] = 1
	controlla(vicini(d.massa_al_secondo(Disco.CALDA), 0.164) and vicini(d.massa_al_secondo(Disco.FREDDA), 0.116), "le righe sulla crescita dei nuclei")
	d.avanza(d.fine_del_gas + 1.0)
	controlla(vicini(d.massa_al_secondo(Disco.FREDDA), 0.1), "a gas finito la riga dell'elio non conta piu")


## Una partita al capitolo 4, con la metallicita totale data, al reset.
func _al_capitolo_4(totale: float) -> Partita:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	p.apri_il_capitolo(3)
	p.banco.kilonove_totali = 1
	p.apri_il_capitolo(4)
	return p


func prova_dell_apertura() -> void:
	var p := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE + 10.0)
	controlla(p.capitolo() == 4 and not p.album.aperto("Pianeti"), "prima del reset il capitolo e il 4, l'album Pianeti chiuso")
	_gioca_fino_all_avviso(p)
	controlla(not p.disco.attivo, "la run partita prima del capitolo 5 non ha il disco")
	var r := p.fai_reset()
	controlla(p.capitolo() == 5 and r["capitolo_nuovo"] == 5, "il reset alla soglia Polvere apre il capitolo 5 (R-COS-239)")
	controlla(p.album.copie_di(Capitolo5.DISCO_PROTOPLANETARIO) == 1 and Capitolo5.DISCO_PROTOPLANETARIO in r["voci"],
		"l'apertura da il disco protoplanetario (R-COS-062)")
	controlla(p.album.aperto("Pianeti"), "con il capitolo 5 l'album Pianeti si apre")
	controlla(not r.has("pianeti"), "la run di prima non da pianeti")
	# Sotto la soglia no.
	var sotto := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE - 300.0)
	_gioca_fino_all_avviso(sotto)
	sotto.fai_reset()
	controlla(sotto.capitolo() == 4 or sotto.metallicita_totale.a_float() >= Capitolo4.SOGLIA_POLVERE,
		"sotto la soglia Polvere il capitolo 5 non si apre")
	# La copia n del disco protoplanetario a n volte la soglia Polvere, una per reset (A-COS-101).
	var q := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 3.5)
	q.apri_il_capitolo(5)
	q.album.aggiungi_copia(Capitolo5.DISCO_PROTOPLANETARIO)
	var finto := {"voci": []}
	Capitolo5.al_reset(q, finto)
	Capitolo5.al_reset(q, finto)
	Capitolo5.al_reset(q, finto)
	controlla(q.album.copie_di(Capitolo5.DISCO_PROTOPLANETARIO) == 3, "a 3,5 volte la soglia il disco protoplanetario arriva allo strato 2, una copia per reset")


func prova_dei_pianeti_al_reset() -> void:
	var p := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 4.0)
	p.apri_il_capitolo(5)
	p.album.caso.seed = 5
	p.scegli_classe(Classi.INTERMEDIA)
	_gioca_fino_all_avviso(p)
	controlla(p.disco.attivo and p.disco.classe == Classi.INTERMEDIA, "la run partita a capitolo 5 aperto ha il disco")
	controlla(vicini(p.disco.polvere_al_secondo, Disco.POLVERE_BASE * 4.0 * p.effetti_tavola["disco"]["polvere"]),
		"la polvere al secondo della run: quattro volte il numero base alla soglia")
	# Il giocatore compra le zone e aspetta: il nucleo caldo passa 2, il freddo arriva a 2 con il gas. Qui il nucleo corre come
	# alla soglia Polvere: la prova guarda i pianeti al reset, non i gradini che salgono.
	p.disco.lentezza_dei_nuclei = 1.0
	p.disco.polvere_prodotta += 40.0
	controlla(p.compra_zona(Disco.CALDA) and p.compra_zona(Disco.FREDDA), "con la polvere si comprano le due zone")
	p.avanza(30.0)
	var attesi := p.disco.pianeti()
	controlla(attesi.size() == 2, "due pianeti pronti: %s" % str(attesi))
	var r := p.fai_reset()
	for v in attesi:
		controlla(p.album.copie_di(v) == 1 and v in r["voci"] and v in r["pianeti"], "al reset nasce %s (R-COS-596)" % v)
	controlla(p.album.copie_di("Pianeta errante") + p.album.falliti.get("Pianeta errante", 0) == 1,
		"un tentativo del pianeta errante (R-COS-290)")
	controlla(p.album.copie_di("Pianeta di lava") + p.album.falliti.get("Pianeta di lava", 0) == 1,
		"un tentativo del pianeta di lava, con un pianeta della zona calda (R-COS-289)")
	controlla(r.has("disco") and r["disco"]["livelli_calda"] == 1, "il riepilogo dice il disco della run")
	controlla(not p.disco.attivo, "la run nuova non ha ancora il disco: nasce all'accensione")


func prova_del_compagno() -> void:
	var p := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 4.0)
	p.album.aggiungi_copia(Compagno.PULSAR)
	controlla(not p.puo_scegliere_il_compagno(Compagno.PULSAR), "prima del capitolo 5 la Pulsar non va al posto")
	p.apri_il_capitolo(5)
	controlla(p.puo_scegliere_il_compagno(Compagno.PULSAR) and not p.puo_scegliere_il_compagno(Compagno.BUCO_NERO),
		"dal capitolo 5 la Pulsar va al posto; il buco nero solo con una sua copia")
	p.scegli_compagno(Compagno.PULSAR)
	_gioca_fino_all_avviso(p)
	controlla(vicini(p.disco.polvere_al_secondo, Disco.POLVERE_BASE * 4.0 * Disco.POLVERE_CON_COMPAGNO * p.effetti_tavola["disco"]["polvere"]),
		"con un resto al posto il disco fa un terzo della polvere (R-COS-598)")
	p.disco.lentezza_dei_nuclei = 1.0
	p.disco.livelli[Disco.CALDA] = 1
	p.avanza(15.0)
	var r := p.fai_reset()
	controlla(Capitolo5.ATTORNO_A_UNA_PULSAR in r["voci"] and p.album.copie_di(Capitolo5.ATTORNO_A_UNA_PULSAR) == 1,
		"con la Pulsar al posto il pianeta nato da il pianeta attorno a una pulsar (R-COS-283)")
	# Con una nana bianca il pianeta attorno a due stelle.
	var q := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 4.0)
	q.apri_il_capitolo(5)
	q.album.aggiungi_copia(Compagno.NANA_CO)
	q.scegli_compagno(Compagno.NANA_CO)
	_gioca_fino_all_avviso(q)
	q.disco.lentezza_dei_nuclei = 1.0
	q.disco.livelli[Disco.CALDA] = 1
	q.avanza(15.0)
	var rq := q.fai_reset()
	controlla(Capitolo5.ATTORNO_A_DUE_STELLE in rq["voci"], "con una nana bianca al posto il pianeta attorno a due stelle")
	# Senza pianeti nessuna delle due.
	var vuota := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 4.0)
	vuota.apri_il_capitolo(5)
	vuota.album.aggiungi_copia(Compagno.NANA_CO)
	vuota.scegli_compagno(Compagno.NANA_CO)
	_gioca_fino_all_avviso(vuota)
	var rv := vuota.fai_reset()
	controlla(not Capitolo5.ATTORNO_A_DUE_STELLE in rv["voci"] and rv["pianeti"].is_empty(), "senza un pianeta del disco niente pianeta di una coppia")


func prova_del_disco_dopo_l_avviso() -> void:
	# La stella molto massiccia si ferma all'avviso; il disco va avanti fino al reset, come nel simulatore.
	var p := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 4.0)
	p.apri_il_capitolo(5)
	p.album.aggiungi_copia("Buco nero stellare")
	p.scegli_classe(Classi.MOLTO_MASSICCIA)
	_gioca_fino_all_avviso(p)
	var prima := p.disco.polvere_prodotta
	p.avanza(20.0)
	controlla(p.stella_ferma() and vicini(p.disco.polvere_prodotta - prima, 20.0 * p.disco.polvere_al_secondo),
		"con la stella ferma il disco continua a fare polvere")


func prova_del_salvataggio() -> void:
	var p := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 2.0)
	p.apri_il_capitolo(5)
	_gioca_fino_all_avviso(p)
	p.disco.polvere_prodotta += 25.0
	p.compra_zona(Disco.FREDDA)
	p.avanza(12.0)
	var di_nuovo := Partita.da_dizionario(p.a_dizionario())
	controlla(di_nuovo.aperto_il_capitolo(5) and di_nuovo.disco.attivo, "il capitolo 5 e il disco della run si salvano")
	controlla(vicini(di_nuovo.disco.massa[Disco.FREDDA], p.disco.massa[Disco.FREDDA]) and di_nuovo.disco.livelli[Disco.FREDDA] == 1
		and vicini(di_nuovo.disco.polvere_disponibile(), p.disco.polvere_disponibile()) and di_nuovo.disco.voce == p.disco.voce,
		"il disco si rilegge com'era: livelli, masse, polvere e pianeti")
	# Una run in corso salvata prima dei gradini che salgono non ha la lentezza: si rifa dalla metallicita
	# dell'accensione, e non torna a 1 (la run non cambia regola a meta).
	var senza_lentezza := p.a_dizionario()
	senza_lentezza["disco"].erase("lentezza_dei_nuclei")
	var riletto := Partita.da_dizionario(senza_lentezza)
	controlla(vicini(riletto.disco.lentezza_dei_nuclei, Disco.lentezza_per(p.metallicita_all_accensione.a_float()))
		and riletto.disco.lentezza_dei_nuclei > 1.0, "un disco in corso senza la lentezza la rifa dalla metallicita dell'accensione")
	var guasto := Disco.da_dizionario({"attivo": true, "lentezza_dei_nuclei": 0.0})
	controlla(guasto.lentezza_dei_nuclei == 1.0, "una lentezza guasta nel file non scende sotto 1")
	var vecchio := p.a_dizionario()
	# Un salvataggio di prima della 2.9.0 ha i capitoli 3 e 4 aperti con i loro booleani, e non ha il capitolo 5.
	vecchio.erase("capitolo_aperto")
	vecchio["capitolo_3_aperto"] = true
	vecchio["capitolo_4_aperto"] = true
	vecchio.erase("disco")
	var di_prima := Partita.da_dizionario(vecchio)
	controlla(not di_prima.aperto_il_capitolo(5) and not di_prima.disco.attivo, "un salvataggio di prima parte con il capitolo 5 chiuso")


# ---------- la Collisione nel disco di detriti e i nodi del capitolo 5 (sessione 9b-6) ----------

func prova_dei_nodi_del_capitolo_5() -> void:
	var dati: Dictionary = caso("capitolo_5/nodi_e_evento")
	for id in dati["costi"]:
		var costi: Array = dati["costi"][id]
		controlla(Albero.costi_del_nodo(id) == costi.map(func(c): return int(c)),
			"i costi di %s sono quelli del simulatore (R-COS-1002, R-COS-1009)" % id)
	# Gli effetti dei nodi sul disco a ogni livello, come effetti_del_disco del simulatore (R-COS-1001).
	for id in dati["effetti"]:
		var per_livello: Array = dati["effetti"][id]
		for livello in per_livello.size():
			var a := Albero.new()
			a.livelli[id] = livello
			var nostri := a.effetti_del_disco()
			var attesi: Dictionary = per_livello[livello]
			var uguali := nostri.size() == attesi.size()
			for chiave in attesi:
				uguali = uguali and nostri.has(chiave) and vicini(float(nostri[chiave]), float(attesi[chiave]))
			controlla(uguali, "%s al livello %d: gli effetti sul disco del simulatore, %s (prototipo %s)" % [id, livello,
				str(attesi), str(nostri)])
	# I nodi ci sono dal capitolo 5 (R-COS-895, R-COS-988), nei loro gruppi.
	var al_4 := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 2.0)
	var al_5 := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 2.0)
	al_5.apri_il_capitolo(5)
	for id in dati["costi"]:
		# Un figlio alla volta (R-COS-1676): la prova guarda il capitolo, con i fratelli prima gia comprati.
		_apri_i_fratelli_prima(al_5, id)
		controlla(not al_4.nodo_visibile(id) and al_5.nodo_visibile(id), "il nodo %s c'e dal capitolo 5" % id)
	controlla(Albero.dati_del_nodo("linea_della_neve")["gruppo"] == Albero.GRUPPO_DEL_CAPITOLO_5
		and Albero.dati_del_nodo("collisione_raccolta")["gruppo"] == "Eventi", "i gruppi dei nodi del capitolo 5 (R-COS-988)")
	controlla(Albero.dati_del_nodo("collisione_frequenza")["nome"] == "Collisioni più frequenti"
		and Albero.dati_del_nodo("collisione_raccolta")["nome"] == "Collisioni raccolte", "i nomi dei nodi della Collisione (R-COS-902)")


## Il giocatore del simulatore con le Collisioni: ogni Collisione arriva al suo secondo e porta la sua polvere, poi le zone
## comprano come prima.
func _gioca_il_disco_con_le_collisioni(d: Disco, durata: float, collisioni: Array) -> void:
	for s in collisioni:
		if float(s) > durata:
			break
		_gioca_il_disco(d, float(s))
		d.polvere_della_collisione()
	_gioca_il_disco(d, durata)


func prova_delle_run_con_collisioni_e_nodi() -> void:
	for r in caso("capitolo_5/nodi_e_evento/run"):
		var a := Albero.new()
		for id in r["nodi"]:
			a.livelli[id] = int(r["nodi"][id])
		var d := Disco.new()
		d.prepara(r["classe"], float(r["totale"]), r["compagno"] != "", r["righe"], a.effetti_del_disco())
		_gioca_il_disco_con_le_collisioni(d, float(r["durata"]), r["collisioni"])
		var nome: String = r["nome"]
		controlla(vicini(d.polvere_al_secondo, float(r["polvere_al_secondo"])), "%s: la polvere al secondo" % nome)
		controlla(vicini(d.fine_del_gas, float(r["fine_gas"])), "%s: la fine del gas" % nome)
		controlla(vicini(d.polvere_delle_collisioni, float(r["polvere_delle_collisioni"])),
			"%s: la polvere delle Collisioni, %s (prototipo %s)" % [nome, r["polvere_delle_collisioni"], d.polvere_delle_collisioni])
		controlla(d.livelli[Disco.CALDA] == int(r["livelli_calda"]) and d.livelli[Disco.FREDDA] == int(r["livelli_fredda"]),
			"%s: i livelli delle zone, %d e %d (prototipo %d e %d)" % [nome, int(r["livelli_calda"]), int(r["livelli_fredda"]),
			d.livelli[Disco.CALDA], d.livelli[Disco.FREDDA]])
		controlla(vicini(d.massa[Disco.CALDA], float(r["massa_calda"]), 1e-7) and vicini(d.massa[Disco.FREDDA], float(r["massa_fredda"]), 1e-7),
			"%s: le masse dei nuclei al reset, %s e %s (prototipo %s e %s)" % [nome, r["massa_calda"], r["massa_fredda"],
			d.massa[Disco.CALDA], d.massa[Disco.FREDDA]])
		controlla(d.voce[Disco.CALDA] == r["calda"] and d.voce[Disco.FREDDA] == r["fredda"],
			"%s: i pianeti, %s e %s (prototipo %s e %s)" % [nome, r["calda"], r["fredda"], d.voce[Disco.CALDA], d.voce[Disco.FREDDA]])
		if r["calda"] != "":
			controlla(vicini(d.secondo_della_voce[Disco.CALDA], float(r["sec_calda"]), 1e-7), "%s: il secondo del pianeta della zona calda" % nome)
		if r["fredda"] != "":
			controlla(vicini(d.secondo_della_voce[Disco.FREDDA], float(r["sec_fredda"]), 1e-7), "%s: il secondo del pianeta della zona fredda" % nome)


## Una partita a capitolo 5 aperto, con la run accesa e il disco.
func _al_capitolo_5_acceso() -> Partita:
	var p := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 3.0)
	p.apri_il_capitolo(5)
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * p.albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))
	p.avanza(t0)
	p.tieni_premuto(t0)
	p.avanza(1.0)
	return p


func prova_dell_evento_del_capitolo_5() -> void:
	var c: Dictionary = caso("capitolo_5/nodi_e_evento/collisione")
	var d: Dictionary = Eventi.DATI[RicompenseDegliEventi.COLLISIONE]
	controlla(vicini(d["intervallo"][0], c["attesa"][0]) and vicini(d["intervallo"][1], c["attesa"][1])
		and vicini(d["a_schermo"], c["a_schermo"]), "i numeri della Collisione sono quelli del simulatore (R-COS-899)")
	controlla(vicini(Disco.SECONDI_DI_POLVERE_DELLA_COLLISIONE, float(c["secondi_di_polvere"])),
		"la Collisione porta la polvere di 15 secondi, come nel simulatore (R-COS-896)")
	# Compare a capitolo 5 aperto, con la stella accesa e il gas del disco finito (R-COS-342); prima no.
	var p := _al_capitolo_5_acceso()
	controlla(p.fase == Partita.Fase.ACCESA and p.disco.attivo, "la run a capitolo 5 aperto ha il disco")
	controlla(not p.condizioni_degli_eventi()[RicompenseDegliEventi.COLLISIONE], "con il gas del disco la Collisione non compare")
	p.disco.avanza(p.disco.gas_che_resta() + 0.5)
	controlla(p.condizioni_degli_eventi()[RicompenseDegliEventi.COLLISIONE], "a gas finito, con la stella accesa, compare")
	var senza := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 3.0)
	_gioca_fino_all_avviso(senza)
	controlla(not senza.condizioni_degli_eventi()[RicompenseDegliEventi.COLLISIONE], "senza il disco la Collisione non compare")
	# Il tocco da la sua voce, un Disco di detriti e la polvere di 15 secondi del disco (R-COS-896).
	var prima := p.disco.polvere_disponibile()
	p.eventi.stato[RicompenseDegliEventi.COLLISIONE]["visibile"] = true
	var esito := p.tocca_evento(RicompenseDegliEventi.COLLISIONE)
	controlla(p.album.copie_di(RicompenseDegliEventi.COLLISIONE) == 1 and p.album.copie_di("Disco di detriti") == 1
		and "Disco di detriti" in esito["voci"], "il tocco da la voce dell'evento e un Disco di detriti")
	controlla(vicini(esito["polvere"], 15.0 * p.disco.polvere_al_secondo)
		and vicini(p.disco.polvere_disponibile() - prima, 15.0 * p.disco.polvere_al_secondo),
		"il tocco porta la polvere che il disco fa in 15 secondi")
	controlla(p.album.dati_della_voce("Disco di detriti")["album"] == "Pianeti"
		and p.album.dati_della_voce(RicompenseDegliEventi.COLLISIONE)["album"] == "Pianeti", "le due voci sono dell'album Pianeti")
	controlla(TestiDegliAlbum.TESTI.get("Disco di detriti", {}).get("riga", "") != ""
		and TestiDegliAlbum.TESTI.get(RicompenseDegliEventi.COLLISIONE, {}).get("riga", "") != "", "le due voci hanno i loro testi")
	controlla(p.album.istruzione(RicompenseDegliEventi.COLLISIONE) != "" and p.album.istruzione("Disco di detriti") != "",
		"le due voci hanno l'istruzione della sagoma")
	# La stella ferma all'avviso non ha la Collisione (R-COS-860), anche se il disco cresce ancora.
	var m := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 3.0)
	m.apri_il_capitolo(5)
	m.album.aggiungi_copia("Buco nero stellare")
	m.scegli_classe(Classi.MOLTO_MASSICCIA)
	_gioca_fino_all_avviso(m)
	m.avanza(m.disco.gas_che_resta() + 1.0)
	controlla(m.stella_ferma() and m.disco.gas_finito() and not m.condizioni_degli_eventi()[RicompenseDegliEventi.COLLISIONE],
		"con la stella ferma la Collisione non compare")


func prova_della_raccolta_della_collisione() -> void:
	# Con il nodo della raccolta una Collisione che nessuno tocca da lo stesso le voci e la polvere (R-COS-898).
	var p := _al_capitolo_5_acceso()
	p.disco.avanza(p.disco.gas_che_resta() + 0.5)
	p.albero.livelli["collisione_raccolta"] = 1
	var prima := p.disco.polvere_delle_collisioni
	p.eventi.stato[RicompenseDegliEventi.COLLISIONE]["visibile"] = true
	p.eventi.stato[RicompenseDegliEventi.COLLISIONE]["trascorso"] = 100.0
	p.avanza_eventi(0.1)
	controlla(p.album.copie_di("Disco di detriti") == 1 and p.disco.polvere_delle_collisioni > prima,
		"la Collisione raccolta con il nodo da il Disco di detriti e la polvere")
	# Senza il nodo e un'occasione mancata.
	var q := _al_capitolo_5_acceso()
	q.disco.avanza(q.disco.gas_che_resta() + 0.5)
	q.eventi.stato[RicompenseDegliEventi.COLLISIONE]["visibile"] = true
	q.eventi.stato[RicompenseDegliEventi.COLLISIONE]["trascorso"] = 100.0
	q.avanza_eventi(0.1)
	controlla(q.album.copie_di("Disco di detriti") == 0 and q.album.falliti.get(RicompenseDegliEventi.COLLISIONE, 0) == 1,
		"senza il nodo la Collisione non toccata e un'occasione mancata")
	# Il nodo della frequenza accorcia l'attesa (R-COS-1008).
	var a := Albero.new()
	a.livelli["collisione_frequenza"] = 10
	controlla(vicini(a.fattore_frequenza(RicompenseDegliEventi.COLLISIONE), 0.512, 1e-6), "Collisioni più frequenti al livello 10: l'attesa per 0,512")


func prova_dei_nodi_nella_partita() -> void:
	# I nodi comprati valgono dalla run dopo, quando il disco nasce all'accensione (R-COS-978 - R-COS-981).
	var p := _al_capitolo_4(Capitolo4.SOGLIA_POLVERE * 3.0)
	p.apri_il_capitolo(5)
	p.albero.livelli["ambiente_tranquillo"] = 2
	p.albero.livelli["linea_della_neve"] = 1
	p.albero.livelli["compagna_larga"] = 3
	p.album.aggiungi_copia(Compagno.NANA_CO)
	p.scegli_compagno(Compagno.NANA_CO)
	_gioca_fino_all_avviso(p)
	controlla(vicini(p.disco.fine_del_gas, 60.0 * Disco.MINUTI_DI_GAS[p.classe] * 1.5625), "Ambiente tranquillo 2: il gas dura 1,5625 volte")
	controlla(vicini(p.disco.massa_in_piu[Disco.FREDDA], 1.25) and vicini(p.disco.massa_in_piu[Disco.CALDA], 1.0),
		"Linea della neve 1: il nucleo freddo cresce di un quarto in piu, il caldo no")
	controlla(vicini(p.disco.polvere_al_secondo, Disco.POLVERE_BASE * 3.0 * p.effetti_tavola["disco"].get("polvere", 1.0)),
		"Compagna larga 3: con il compagno il disco non perde polvere")
	var di_nuovo := Partita.da_dizionario(p.a_dizionario())
	controlla(vicini(di_nuovo.disco.massa_in_piu[Disco.FREDDA], 1.25) and vicini(di_nuovo.disco.fine_del_gas, p.disco.fine_del_gas),
		"gli effetti dei nodi sul disco si salvano con la run")


## Con le righe e i nodi del disco le masse arrivano ai milioni: il disegno di un nucleo si ferma alla grandezza di
## Giove, e i due non coprono la stella, il cuore, ne il compagno a destra in basso.
func prova_dei_nuclei_che_non_coprono_la_stella() -> void:
	var prima := 0.0
	for massa in [0.01, 1.0, 14.5, 95.2, RunDelSole.MASSA_DI_GIOVE]:
		var r := DiscoNellaScena.raggio_del_nucleo(massa)
		controlla(r > prima, "il nucleo cresce fino a Giove: %s masse, %s pixel" % [massa, r])
		prima = r
	controlla(DiscoNellaScena.raggio_del_nucleo(5.0e6) == prima, "oltre Giove resta uguale")
	var raggio := 230.0
	var stella := Vector2(300.0, 600.0)
	var compagno := stella + Vector2(1.3, 0.55) * raggio
	controlla(prima < raggio * 0.15, "e piccolo rispetto alla stella: %s" % prima)
	for dove: Array in [DiscoNellaScena.NUCLEO_CALDO, DiscoNellaScena.NUCLEO_FREDDO]:
		var p := DiscoNellaScena.punto(stella, raggio, 720.0, dove[0], dove[1])
		controlla(p.distance_to(compagno) > prima + 40.0, "il nucleo in %s non sta sul compagno in %s" % [p, compagno])

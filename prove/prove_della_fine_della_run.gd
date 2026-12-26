extends "res://prove/base_delle_prove.gd"
## La pagina della fine della run (PaginaDellaFine, da R-COS-2014): che cosa dice, l'ordine della fila, i bottoni, il
## resto nel cielo e la pagina che resta riaprendo l'app.


## Un reset con dentro ogni cosa che il riepilogo di prima sapeva dire. Non e un reset vero: alcune voci insieme non
## capitano, ma ognuna deve trovare posto nella pagina o in Tutta la run (R-COS-2015).
func _riepilogo_pieno() -> Dictionary:
	return {
		"nome": "Supernova di prova", "classe": Classi.MASSICCIA, "numero_run": 7, "minuti": 12.5,
		"elemento_della_fine": "ferro", "prodotto_della_fine": NumeroGrande.da(321), "crescita_del_nucleo": 0.12,
		"metallicita_guadagnata": NumeroGrande.da(19), "metallicita_dei_venti": 3.0, "metalli_trattenuti": 1.5,
		"totale_prima": NumeroGrande.da(8000), "totale_dopo": NumeroGrande.da(8019),
		"spendibile_prima": NumeroGrande.da(2), "spendibile_dopo": NumeroGrande.da(21),
		"capitolo_nuovo": 3, "prima_stella": 0, "prossima_run_del_sole": true,
		"finale": {"si_apre": false, "decadi_passate": [11], "decade": 12, "grande_freddo": false, "orologio": "protone"},
		"elementi_nuovi": ["ossigeno", "carbonio"], "processi_completati": [EffettiDegliElementi.PROCESSO_DI_PARTENZA],
		"ragnatela": {"flusso": 500.0, "filamento": 0, "voci": [Ragnatela.LANIAKEA]},
		"censimento": {"massa": 20.0, "parte": "disco", "prima": 1.0, "dopo": 21.0},
		"disco": {"massa_calda": 0.5, "massa_fredda": 12.0}, "pianeti": [], "galassia": {"bario": NumeroGrande.da(2)},
		"decadimento": {"piombo": 0.5}, "eta_della_pagina": 2.0e6,
		"compagno": Compagno.NANA_CO, "novae": 2, "litio_delle_novae": 4.0,
		"ricetta": Banco.KILONOVA, "pacchetto_della_ia": 5, "spinta_in_attesa": 1,
		"nana_bianca": "Nana bianca di carbonio e ossigeno", "cattura_lenta": {"stronzio": NumeroGrande.da(6)},
		"elementi_della_magnetorotazionale": {"oro": NumeroGrande.da(1)},
		"elementi_dell_esplosione": {"silicio": NumeroGrande.da(7)}, "dalle_righe": {"neon": NumeroGrande.da(3)},
		"voci": ["Stella di neutroni"],
		"achievement": [{"nome": "10 reset", "metallicita": NumeroGrande.da(2)}],
	}


## Tutti i testi di un contenuto, in una riga sola.
func _testi(dato) -> String:
	if dato is Dictionary:
		return " ".join(dato.keys().map(func(k): return _testi(dato[k])))
	if dato is Array:
		return " ".join(dato.map(func(v): return _testi(v)))
	return str(dato)


func prova_ogni_cosa_del_riepilogo_si_vede() -> void:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(4)
	var c := PaginaDellaFine.dal_reset(p, _riepilogo_pieno())
	var tutto := _testi(c)
	for cosa in ["Supernova di prova", "+19", "12,5 minuti", "321", "12,0%", "di cui dai venti", "×1,5",
			"%s → %s" % [NumeroGrande.da(8000).testo(), NumeroGrande.da(8019).testo()],
			"%s → %s" % [NumeroGrande.da(2).testo(), NumeroGrande.da(21).testo()], "Si apre il capitolo 3",
			"decade 12", "La prossima run è la run del Sole", "La ragnatela: sono scorse", "Censimento galattico",
			"Il disco: nuclei", "La galassia:", "Dal decadimento", "Il compagno,", "2 novae", "Al banco in questa run",
			"metallicità +5", "La spinta della Fusione", "Resta:", "La cattura lenta ha dato:", "stronzio",
			"due getti", "Arriva con la nebulosa:", "silicio", "In più dalle righe della tavola:", "neon", "Negli album:",
			"Achievement ·", "nuovo elemento", "completo"]:
		controlla(cosa in tutto, "la fine della run dice \"%s\"" % cosa)
	# La riga sotto la fila e una sola, quella del capitolo piu recente (R-COS-2034).
	controlla("decade 12" in String(c["riga"]), "la riga della pagina e quella dell'orologio: %s" % c["riga"])
	# Il capitolo aperto ha le sue righe (R-COS-2041).
	controlla(c["capitolo"]["righe"] == PaginaDellaFine.righe_del_capitolo(3), "le righe del capitolo 3")
	# Il contenuto passa dal salvataggio: deve essere fatto solo di cose che il JSON sa scrivere.
	var di_nuovo = JSON.parse_string(JSON.stringify(c))
	controlla(_testi(di_nuovo["tutta"]).length() > 100, "il contenuto si scrive e si rilegge")


func prova_la_fila_in_ordine_e_tagliata() -> void:
	var p := _partita_di_oggi()
	var r := _riepilogo_pieno()
	r["processi_completati"] = []
	r["voci"] = []
	r["elementi_nuovi"] = ["ossigeno", "carbonio"]
	var fila: Array = PaginaDellaFine.dal_reset(p, r)["fila"]
	controlla(fila.size() == 2 and fila[0]["chiave"] == "carbonio" and fila[1]["chiave"] == "ossigeno",
		"gli elementi in ordine di protoni: %s" % [fila])
	p.album.aggiungi_copia("Stella di neutroni")
	p.album.aggiungi_copia("Nana bruna")
	p.album.aggiungi_copia("Nana bruna")
	r["voci"] = ["Nana bruna", "Stella di neutroni (dai venti)"]
	fila = PaginaDellaFine.dal_reset(p, r)["fila"]
	controlla(fila.size() == 4 and fila[2]["tipo"] == "voce" and fila[2]["chiave"] == "Stella di neutroni"
		and fila[3]["tipo"] == "copia", "dopo gli elementi le voci nuove, poi le copie: %s" % [fila])
	r["processi_completati"] = [EffettiDegliElementi.PROCESSO_DI_PARTENZA]
	var c := PaginaDellaFine.dal_reset(p, r)
	fila = c["fila"]
	controlla(fila.size() == 4 and fila[2]["tipo"] == "processo" and fila[3]["tipo"] == "altre"
		and fila[3]["nome"] == "altre 2", "con piu di quattro cose la quarta dice quante mancano: %s" % [fila])
	# Cio che la fila taglia si legge in Tutta la run.
	var tutta := _testi(c["tutta"])
	controlla(Nomi.numero("carbonio") in tutta and Nomi.numero("ossigeno") in tutta
		and Nomi.nodo(EffettiDegliElementi.nome_del_processo(EffettiDegliElementi.PROCESSO_DI_PARTENZA)) in tutta,
		"Tutta la run dice ogni elemento e processo nuovo: %s" % tutta)


func prova_un_reset_da_solo_non_lascia_la_pagina_di_prima() -> void:
	var partenza := _alla_prima_fine()
	var p: Partita = partenza[0]
	# Come l'assenza con il reset automatico: la run dopo si gioca e si azzera senza nessuno che guardi.
	p.prendi_il_tronco()
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(p.al_reset and PaginaDellaFine.da_mostrare(p).is_empty(),
		"dopo un reset senza pagina non torna quella della stella di prima")


func prova_il_tronco_preso_dall_albero_cambia_il_testo() -> void:
	var partenza := _alla_prima_fine()
	var p: Partita = partenza[0]
	var c: Dictionary = partenza[1]
	controlla(not PaginaDellaFine.tronco_preso(p, c), "col tronco da prendere il testo resta")
	p.prendi_il_tronco()
	controlla(PaginaDellaFine.tronco_preso(p, c) and String(c["frasi"][0]).begins_with("✓ Preso:"),
		"preso il tronco nell'albero, la pagina lo dice: %s" % [c["frasi"]])


## Le azioni dei bottoni, con la veste: "nuova:avorio".
func _bottoni(p: Partita, c: Dictionary) -> Array:
	return PaginaDellaFine.bottoni(p, c).map(func(b): return "%s:%s" % [b["azione"], b["veste"]])


## Una partita nuova portata alla fine della prima stella, con la sua pagina.
func _alla_prima_fine() -> Array:
	var p := Partita.new()
	_gioca_fino_all_avviso(p)
	var stella := PaginaDellaFine.stato_della_stella(p)
	var r := p.fai_reset()
	return [p, PaginaDellaFine.dopo_il_reset(p, r, stella)]


func prova_i_bottoni_con_il_tronco_e_dopo() -> void:
	var partenza := _alla_prima_fine()
	var p: Partita = partenza[0]
	var c: Dictionary = partenza[1]
	controlla(c["tipo"] == "reset" and c["fine"] == PaginaDellaFine.DEBOLE, "la prima stella esplode debole: %s" % c["fine"])
	controlla(c["frasi"].size() == 2, "sotto l'esplosione due frasi (R-COS-2030): %s" % [c["frasi"]])
	controlla(_bottoni(p, c) == ["tronco:arancio", "albero:testo"],
		"con il tronco da prendere un bottone solo, e la strada per l'albero (R-COS-2039): %s" % [_bottoni(p, c)])
	var presi := p.prendi_il_tronco()
	var frasi := PaginaDellaFine.frasi_del_tronco_preso(presi)
	controlla(not presi.is_empty() and String(frasi[0]).begins_with("✓ Preso:"), "preso il tronco il testo cambia: %s" % [frasi])
	p.metallicita_spendibile = NumeroGrande.zero()
	controlla(_bottoni(p, c) == ["nuova:avorio", "albero:blu"],
		"niente da comprare: avorio la stella nuova (R-COS-2040): %s" % [_bottoni(p, c)])
	p.metallicita_spendibile = NumeroGrande.da(1000000)
	controlla(_bottoni(p, c) == ["albero:avorio", "nuova:blu"],
		"con qualcosa da comprare l'albero e avorio: %s" % [_bottoni(p, c)])
	p.apri_il_capitolo(3)
	p.metallicita_spendibile = NumeroGrande.zero()
	controlla(_bottoni(p, c) == ["nuova:avorio", "banco:blu", "albero:blu"],
		"dal capitolo 3 il banco accanto alla stella nuova: %s" % [_bottoni(p, c)])
	p.e_la_run_del_sole = true
	controlla("Run del Sole" in PaginaDellaFine.bottoni(p, c).map(func(b): return b["testo"]),
		"prima della run del Sole il bottone lo dice")


func prova_il_resto_va_nel_cielo_solo_se_guadagnato() -> void:
	var p := Partita.new()
	var r := _riepilogo_pieno()
	r.erase("nana_bianca")
	r.erase("elementi_della_magnetorotazionale")
	r["classe"] = Classi.MOLTO_MASSICCIA
	var senza: Dictionary = PaginaDellaFine.dal_reset(p, r)["resto"]
	controlla(senza["tipo"] == "buco nero" and not senza["nel_cielo"] and "è diventato" in senza["frase"],
		"senza il nodo del resto si dice solo che cosa e successo (R-COS-1651): %s" % [senza])
	var con: Dictionary = PaginaDellaFine.dal_reset(_partita_di_oggi(), r)["resto"]
	controlla(con["nel_cielo"] and con["frase"] == "Resta un buco nero.", "con il nodo il resto va nel cielo: %s" % [con])


func prova_la_pagina_resta_riaprendo() -> void:
	var partenza := _alla_prima_fine()
	var p: Partita = partenza[0]
	var c: Dictionary = partenza[1]
	var testo := JSON.stringify(PartitaInDizionario.a_dizionario(p))
	var di_nuovo := PartitaInDizionario.da_dizionario(JSON.parse_string(testo))
	var letta := PaginaDellaFine.da_mostrare(di_nuovo)
	controlla(not letta.is_empty() and letta["titolo"] == c["titolo"] and letta["guadagno"] == c["guadagno"],
		"riaprendo l'app la pagina c'e, con il guadagno (R-COS-2043)")
	controlla(letta.get("stella", {}).get("strati", []).size() == c["stella"]["strati"].size(), "e la stella morta")
	di_nuovo.fine_della_run = {}
	controlla(PaginaDellaFine.da_mostrare(di_nuovo).is_empty(), "con la stella nuova la pagina non c'e piu")
	di_nuovo.fine_della_run = letta
	di_nuovo.tieni_premuto(di_nuovo.soglia_di_innesco())
	controlla(not di_nuovo.al_reset and PaginaDellaFine.da_mostrare(di_nuovo).is_empty(),
		"accesa la stella la pagina di prima non torna")


## Durante la fine il cielo si spegne attorno al centro, e tornando le schegge si riaccende (R-COS-2067).
func prova_il_cielo_si_spegne_attorno_al_centro() -> void:
	var sfondo := SfondoGalassia.new()
	var fine := FineDellaRun.new(null, sfondo)
	fine.size = Vector2(720.0, 1600.0)
	fine.stato = FineDellaRun.Stato.FINE
	fine._t = FineDellaRun.DURATA_DELLA_FINE
	fine._applica()
	var centro := fine._centro_della_fine()
	controlla(sfondo._buio_quanto == 1.0, "a pagina ferma il cielo e spento: %s" % sfondo._buio_quanto)
	var dentro := func(punto: Vector2) -> bool:
		return ((punto - sfondo._buio_centro) / sfondo._buio_dentro).length() <= 1.0
	for punto in [centro + Vector2(0.0, -290.0), centro, centro + Vector2(0.0, 300.0)]:
		controlla(dentro.call(punto), "il guadagno, il resto e le scritte stanno nello spento: %s" % punto)
	controlla(not dentro.call(Vector2(10.0, 10.0)), "negli angoli il cielo resta")
	fine.stato = FineDellaRun.Stato.RITORNO
	fine._ritorno = FineDellaRun.DURATA_DEL_RITORNO
	fine._applica()
	controlla(sfondo._buio_quanto == 0.0, "con le schegge tornate il cielo e acceso: %s" % sfondo._buio_quanto)
	sfondo.spegni_attorno(centro, Vector2.ONE, Vector2.ONE * 2.0, 1.0)
	fine._pulisci()
	controlla(sfondo._buio_quanto == 0.0, "chiusa la pagina il cielo e acceso: %s" % sfondo._buio_quanto)
	fine.free()
	sfondo.free()


## La strada verso il capitolo dopo e una riga: scritta, barra, numeri e posti sulla stessa linea (R-COS-2033).
func prova_la_strada_sta_su_una_linea() -> void:
	var finestra: Window = prove.root
	var fine := FineDellaRun.new(null, null)
	# Al 100 e al 130 per cento (la scala, nascosta ma nel codice: R-GEN-495): il gioco e largo 720 punti, e 554; anche con i numeri piu lunghi la riga sta
	# nella colonna, con il posto per la barra di scorrimento.
	for largo in [720.0, 554.0]:
		fine.size = Vector2(largo, 1600.0)
		var colonna: float = largo - 64.0 * largo / CameraDellaStella.LARGHEZZA
		for strada in [{"titolo": "Al capitolo 2", "frase": "", "ora": 22.0, "serve": 40.0, "posti": []},
				{"titolo": "Al capitolo 7", "frase": "", "ora": 8110.0, "serve": 8110.0, "posti": []},
				{"titolo": "Al capitolo 3", "frase": "", "ora": 0.0, "serve": 0.0, "posti": [true, false, false]},
				{"titolo": "Al capitolo 6", "frase": "", "ora": 0.0, "serve": 0.0,
					"posti": [true, false, false, false, false, false, false]}]:
			var v := fine._strada(strada)
			v.theme = Stile.tema()
			v.size = Vector2(colonna, 120.0)
			finestra.add_child(v)
			await prove.process_frame
			await prove.process_frame
			var riga: HBoxContainer = v.get_child(0).get_child(0)
			var centri := []
			for pezzo: Control in riga.get_children():
				var alto := pezzo.size.y
				if pezzo is TestoConTasselli and pezzo.vertical_alignment == VERTICAL_ALIGNMENT_TOP:
					alto = pezzo.get_minimum_size().y
				centri.append(pezzo.position.y + alto / 2.0)
			controlla(centri.size() >= 3 and centri.max() - centri.min() <= 1.0,
				"%s: i pezzi della riga hanno lo stesso centro: %s" % [strada["titolo"], centri])
			controlla(riga.get_combined_minimum_size().x <= colonna - 16.0, "%s a %d punti: la riga ci sta, %d in %d" % [
				strada["titolo"], int(largo), int(riga.get_combined_minimum_size().x), int(colonna)])
			v.free()
	fine.free()


func prova_le_pagine_senza_esplosione() -> void:
	var p := _partita_di_oggi()
	p.album.aggiungi_copia("Nana bruna")
	var nube := PaginaDellaFine.dalla_nube(p)
	controlla(nube["fine"] == "" and nube["disegno"] == "Nana bruna" and not FormeDelleVoci.della_voce("Nana bruna").is_empty(),
		"la nube ha il suo disegno al centro, senza esplosione (R-COS-2044)")
	controlla(_bottoni(p, nube) == ["nuova:avorio"], "e un bottone solo: %s" % [_bottoni(p, nube)])
	var r := {"run_del_sole": true, "numero_run": 9, "minuti": 40.0, "completata": true, "minuti_al_completamento": 38.0,
		"corpi": [], "galassia": {}, "catene": {"piombo": 0.5}, "decadimento": {}, "eta_della_pagina": 0.0, "vita": true,
		"totale_dopo": NumeroGrande.da(9000)}
	var sole := PaginaDellaFine.dopo_il_reset(p, r, {})
	var tutto := _testi(sole)
	controlla(sole["disegno"] == "Sole" and not FormeDelleVoci.della_voce("Sole").is_empty(), "il Sole ha il suo disegno")
	for cosa in ["non si azzera più", "non dà metallicità", "40,0 minuti", "38,0", "Le catene di uranio", "la Vita"]:
		controlla(cosa in tutto, "la chiusura della run del Sole dice \"%s\"" % cosa)

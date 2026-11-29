extends "res://prove/base_delle_prove.gd"
## Le prove del codice della partita (A-GEN-095, CodiceDellaPartita): il codice porta la partita intera, si
## legge anche spezzato in righe, e un codice rovinato, estraneo o di una versione piu nuova si rifiuta senza
## toccare niente.


## Una partita giocata per tre run, con un nodo comprato e un'altra run in corso: il codice la riporta uguale.
func prova_del_giro_completo() -> void:
	var p := _partita_con({})
	for i in 3:
		_gioca_fino_all_avviso(p)
		p.fai_reset()
	p.compra_nodo("arricchimento")
	p.tocca()
	p.avanza(30.0)
	var istante := 1_800_000_000.5
	var codice := CodiceDellaPartita.scrivi(p, "2.4.9", istante)
	controlla(codice.begins_with(CodiceDellaPartita.PREFISSO), "il codice comincia con HTE1-")
	var letto := CodiceDellaPartita.leggi(codice, "2.4.9")
	controlla(letto["esito"] == "", "il codice di una partita si rilegge")
	# Il confronto e con la partita riletta dal salvataggio, che passa anche lei dal JSON: il JSON non distingue
	# 0 da 0.0, e un intero dentro lo stato degli eventi torna decimale. Nel gioco e lo stesso numero.
	var dal_salvataggio := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true)))
	controlla(JSON.stringify(letto["partita"].a_dizionario()) == JSON.stringify(dal_salvataggio.a_dizionario()),
		"la partita del codice e uguale a quella del salvataggio, campo per campo")
	controlla(letto["partita"].numero_run == 4 and letto["partita"].albero.livello("arricchimento") == 1
		and letto["partita"].metallicita_totale.testo() == p.metallicita_totale.testo(),
		"la partita del codice ha la run, i nodi e la metallicita di quella di partenza")
	controlla(letto["istante"] == istante and letto["versione"] == "2.4.9",
		"il codice porta l'istante in cui e stato fatto e la versione del gioco")
	controlla(codice.length() < 20000, "il codice di una partita di tre run e lungo %d caratteri, meno di 20.000" % codice.length())
	# Spezzato in righe da 40 caratteri, con spazi, come puo fare un'app dei messaggi.
	var spezzato := ""
	for i in range(0, codice.length(), 40):
		spezzato += codice.substr(i, 40) + " \n"
	letto = CodiceDellaPartita.leggi("  " + spezzato, "2.4.9")
	controlla(letto["esito"] == "" and letto["partita"].numero_run == p.numero_run,
		"il codice spezzato in righe e con spazi si legge lo stesso")
	# Un codice di una versione piu vecchia si legge: la partita passa da da_dizionario, che sa leggere i
	# salvataggi di prima.
	controlla(CodiceDellaPartita.leggi(CodiceDellaPartita.scrivi(p, "2.4.8", istante), "2.4.9")["esito"] == "",
		"un codice della versione di prima si legge")


## Un codice rovinato non si decomprime, e Godot, oltre a rispondere con un vuoto, stampa "Decompression
## failed": e un errore atteso, che la sentinella del lanciatore non conta (A-GEN-098). Un altro errore si.
func prova_dei_codici_rovinati() -> void:
	var attesi := con_errori_attesi(_codici_che_non_vanno, "Decompression failed")
	controlla(attesi > 0, "i codici rovinati passano davvero dalla decompressione che fallisce: %d volte" % attesi)


## Il trattino basso davanti al nome: non e una prova da trovare da sola, la chiama prova_dei_codici_rovinati.
func _codici_che_non_vanno() -> void:
	var codice := CodiceDellaPartita.scrivi(Partita.new(), "2.4.9", 0.0)
	controlla(CodiceDellaPartita.leggi(" \n ", "2.4.9")["esito"] == CodiceDellaPartita.VUOTO, "un campo vuoto si dice vuoto")
	controlla(CodiceDellaPartita.leggi("ciao a tutti", "2.4.9")["esito"] == CodiceDellaPartita.NON_E_UN_CODICE,
		"un testo senza HTE1- non e un codice")
	controlla(CodiceDellaPartita.leggi(codice.substr(0, codice.length() / 2), "2.4.9")["esito"] == CodiceDellaPartita.ROVINATO,
		"un codice copiato a meta si dice rovinato")
	# Gli ultimi otto byte di gzip sono il controllo e la lunghezza: un codice tagliato li' puo avere la partita
	# ancora intera. Tagliato in fondo, quindi, o si rifiuta o da la stessa partita, mai una diversa.
	var senza_uguali := codice.rstrip("=")
	var originale := JSON.stringify(CodiceDellaPartita.leggi(codice, "2.4.9")["partita"].a_dizionario())
	for taglio in [1, 2, 3, 4, 12, 40]:
		var tagliato := CodiceDellaPartita.leggi(senza_uguali.substr(0, senza_uguali.length() - taglio), "2.4.9")
		controlla(tagliato["esito"] == CodiceDellaPartita.ROVINATO
			or JSON.stringify(tagliato["partita"].a_dizionario()) == originale,
			"un codice senza gli ultimi %d segni si rifiuta o da la stessa partita" % taglio)
	controlla(CodiceDellaPartita.leggi(codice.rstrip("="), "2.4.9")["esito"] == "",
		"un codice che ha perso gli = in fondo si legge lo stesso")
	controlla(CodiceDellaPartita.leggi("HTE1-!!!", "2.4.9")["esito"] == CodiceDellaPartita.ROVINATO,
		"un codice con segni che il Base64 non ha si dice rovinato")
	var altro_json := CodiceDellaPartita.PREFISSO + Marshalls.raw_to_base64(
		"[1, 2, 3]".to_utf8_buffer().compress(FileAccess.COMPRESSION_GZIP))
	controlla(CodiceDellaPartita.leggi(altro_json, "2.4.9")["esito"] == CodiceDellaPartita.ROVINATO,
		"un codice che non contiene una partita si dice rovinato")
	var nuovo := CodiceDellaPartita.leggi(CodiceDellaPartita.scrivi(Partita.new(), "2.5.0", 0.0), "2.4.9")
	controlla(nuovo["esito"] == CodiceDellaPartita.VERSIONE_PIU_NUOVA and nuovo["versione"] == "2.5.0",
		"un codice di una versione piu nuova si rifiuta, e dice quale")


func prova_delle_versioni() -> void:
	controlla(CodiceDellaPartita.confronta_versioni("2.4.10", "2.4.9") == 1, "2.4.10 e piu nuova di 2.4.9")
	controlla(CodiceDellaPartita.confronta_versioni("2.4.9", "2.4.9") == 0, "2.4.9 e uguale a se stessa")
	controlla(CodiceDellaPartita.confronta_versioni("2.4", "2.4.0") == 0, "2.4 e 2.4.0 sono la stessa versione")
	controlla(CodiceDellaPartita.confronta_versioni("1.1.10", "2.0") == -1, "1.1.10 e piu vecchia di 2.0")
	# La numerazione riparte dopo la 2.23.0 (R-GEN-445): il codice del prototipo si legge nella 1.0.0-alpha.1.
	controlla(CodiceDellaPartita.confronta_versioni("2.23.0", "1.0.0-alpha.1") == -1,
		"la 2.23.0 del prototipo e piu vecchia della 1.0.0-alpha.1")
	var del_prototipo := CodiceDellaPartita.leggi(CodiceDellaPartita.scrivi(Partita.new(), "2.23.0", 0.0), "1.0.0-alpha.1")
	controlla(del_prototipo["esito"] == "", "un codice della 2.23.0 si importa nella 1.0.0-alpha.1")


## Il capitolo aperto e un numero dal prompt 81 (prima quattro booleani): il salvataggio scrive il numero, e uno di prima,
## con i booleani, si legge con il capitolo piu avanti che dicono aperto.
func prova_del_capitolo_aperto_nel_salvataggio() -> void:
	var p := Partita.new()
	p.apri_il_capitolo(4)
	var d := p.a_dizionario()
	controlla(int(d["capitolo_aperto"]) == 4 and not d.has("capitolo_4_aperto"), "il salvataggio scrive il capitolo aperto come numero")
	controlla(Partita.da_dizionario(JSON.parse_string(JSON.stringify(d))).capitolo() == 4, "e lo rilegge")
	d.erase("capitolo_aperto")
	d["capitolo_3_aperto"] = true
	d["capitolo_4_aperto"] = true
	d["capitolo_5_aperto"] = true
	d["capitolo_6_aperto"] = false
	var di_prima := Partita.da_dizionario(d)
	controlla(di_prima.capitolo_aperto == 5 and di_prima.aperto_il_capitolo(4) and not di_prima.aperto_il_capitolo(6),
		"un salvataggio di prima con i booleani dei capitoli 3, 4 e 5 si legge al capitolo 5")
	p.apri_il_capitolo(3)
	controlla(p.capitolo_aperto == 4, "aprire un capitolo prima di quello aperto non lo chiude")

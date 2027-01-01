extends "res://prove/base_delle_prove.gd"
## Le prove del prezzo in elementi dei nodi (prompt 134, R-COS-1894, R-COS-1896, R-COS-1897): la tabella dei prezzi e la
## classe di ogni processo sono quelle del simulatore (tema progressione_dell_albero, caso "prezzi"); un nodo con il
## prezzo non si compra senza l'elemento, anche con la metallicita che basta; l'acquisto consuma l'elemento senza toccare il
## totale prodotto; il consumo sta nel salvataggio, e un salvataggio di prima si apre.


## Una partita con tutti i nodi aperti e il capitolo 7, alla fine della run, con tanta metallicita; il nodo "id" torna a
## livello 0, cosi si puo comprare.
func _partita_per(id: String) -> Partita:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(7)
	p.metallicita_totale = NumeroGrande.da(1e6)
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	p.al_reset = true
	p.albero.livelli[id] = 0
	return p


## La tabella dei prezzi e quella del simulatore, nodo per nodo.
func prova_della_tabella_dei_prezzi() -> void:
	var dal_simulatore: Dictionary = caso("progressione_dell_albero/prezzi")
	controlla(dal_simulatore["attivo"], "i prezzi sono accesi nel simulatore")
	var nodi: Dictionary = dal_simulatore["nodi"]
	controlla(Albero.PREZZI_IN_ELEMENTI.size() == nodi.size(),
		"%d nodi con il prezzo, il simulatore dice %d" % [Albero.PREZZI_IN_ELEMENTI.size(), nodi.size()])
	for id in nodi:
		var nel_gioco := Albero.prezzo_in_elementi(id)
		controlla(not nel_gioco.is_empty() and nel_gioco[0] == nodi[id][0] and is_equal_approx(float(nel_gioco[1]), float(nodi[id][1])),
			"%s chiede %s, il simulatore dice %s" % [id, nel_gioco, nodi[id]])
		controlla(not Albero.nodo_dell_albero(id).is_empty(), "%s e un nodo dell'albero" % id)


## La classe che fa gli elementi di ogni processo con un prezzo e quella del simulatore, e ogni nodo con il prezzo ha la sua
## classe (R-COS-2335).
func prova_delle_classi_dei_prezzi() -> void:
	var classi: Dictionary = caso("progressione_dell_albero/prezzi")["classi"]
	controlla(Albero.CLASSE_DEL_PROCESSO == classi, "le classi dei processi: %s, il simulatore dice %s" % [Albero.CLASSE_DEL_PROCESSO, classi])
	for id in Albero.PREZZI_IN_ELEMENTI:
		controlla(Albero.classe_del_prezzo(id) != "", "%s ha la classe del suo prezzo" % id)
	controlla(Albero.classe_del_prezzo("cromo") == "massiccia", "il cromo chiede un elemento della supernova da collasso: massiccia")
	controlla(Albero.classe_del_prezzo("niobio") == "intermedia", "il niobio chiede un elemento della cattura lenta: intermedia")
	controlla(Albero.classe_del_prezzo("elio") == "", "un nodo senza prezzo non ha classe")


## Senza l'elemento il nodo non si compra, anche con la metallicita che basta (R-COS-1897); con l'elemento si compra, e
## l'acquisto consuma l'elemento senza toccare il totale prodotto (R-COS-1894).
func prova_del_nodo_che_chiede_un_elemento() -> void:
	var prezzo := Albero.prezzo_in_elementi("cromo")
	var elemento: String = prezzo[0]
	var quanto := float(prezzo[1])
	var p := _partita_per("cromo")
	p.elementi_totali.erase(elemento)
	controlla(p.mancano_per_il_nodo("cromo") == 0, "la metallicita per il cromo basta")
	controlla(not p.nodo_aperto("cromo") and not p.puo_comprare_nodo("cromo"), "senza %s il cromo non si compra" % elemento)
	controlla(AlberoDegliElementi.comprabile(p, "cromo", false), "senza il prezzo il cromo avrebbe tutti i requisiti")
	p.elementi_totali[elemento] = NumeroGrande.da(quanto * 0.9)
	controlla(not p.puo_comprare_nodo("cromo"), "con meno di quanto serve non si compra")
	p.elementi_totali[elemento] = NumeroGrande.da(quanto * 1.5)
	controlla(p.puo_comprare_nodo("cromo"), "con %s a sufficienza si compra" % elemento)
	var spendibile_prima := p.metallicita_spendibile.a_float()
	controlla(p.compra_nodo("cromo"), "il cromo si compra")
	controlla(is_equal_approx(p.elementi_spesi[elemento].a_float(), quanto), "l'acquisto consuma %f di %s" % [quanto, elemento])
	controlla(is_equal_approx(p.elementi_totali[elemento].a_float(), quanto * 1.5), "il totale prodotto non cala")
	controlla(is_equal_approx(AlberoDegliElementi.elementi_che_restano(p, elemento), quanto * 0.5), "restano 0,5 volte il prezzo")
	controlla(p.metallicita_spendibile.a_float() < spendibile_prima, "e si paga anche la metallicita")
	# Un nodo senza prezzo non consuma niente.
	var q := _partita_per("zinco")
	controlla(q.compra_nodo("zinco") and q.elementi_spesi.is_empty(), "un nodo senza prezzo non consuma elementi")


## Il consumo sta nel salvataggio; un salvataggio di prima, senza il campo, si apre con niente di speso.
func prova_del_consumo_nel_salvataggio() -> void:
	var p := Partita.new()
	p.elementi_spesi["manganese"] = NumeroGrande.da(11.0)
	var d := p.a_dizionario()
	controlla(d.has("elementi_spesi"), "il consumo e nel salvataggio")
	var letta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(d)))
	controlla(is_equal_approx(letta.elementi_spesi["manganese"].a_float(), 11.0), "e si rilegge")
	d.erase("elementi_spesi")
	var vecchia := Partita.da_dizionario(JSON.parse_string(JSON.stringify(d)))
	controlla(vecchia.elementi_spesi.is_empty(), "un salvataggio di prima si apre con niente di speso")


## Il testo del prezzo nella scheda: le quantita con due cifre e la virgola, e il costo con l'elemento e quanto ne ha la
## partita (R-COS-1894).
func prova_del_testo_del_prezzo() -> void:
	controlla(PaginaDelNodo.quantita(11.0) == "11", "11")
	controlla(PaginaDelNodo.quantita(1.1) == "1,1", "1,1")
	controlla(PaginaDelNodo.quantita(0.54) == "0,54", "0,54")
	controlla(PaginaDelNodo.quantita(0.00017) == "0,00017", "0,00017: %s" % PaginaDelNodo.quantita(0.00017))
	controlla(PaginaDelNodo.quantita(0.0) == "0", "zero")
	controlla(PaginaDelNodo.quantita(1234.5) == "1235", "oltre cento senza decimali")
	var p := _partita_per("cromo")
	p.elementi_totali.erase("manganese")
	var testo := _righe_sotto(p, "cromo")
	var quanto := roundi(float(Albero.prezzo_in_elementi("cromo")[1]))
	controlla(("Costa anche %d di" % quanto) in testo and "(ne hai 0)" in testo, "il cromo dice il prezzo e quanto ne hai: %s" % testo)
	# La metallicità sta nel bottone, e si legge una volta sola (R-GEN-469, R-COS-1902).
	controlla(not "metallicità" in testo and str(p.albero.costo("cromo")) in String(PaginaDelNodo.bottone(p, "cromo")["scritta"]),
		"la metallicità si legge solo nel bottone: %s" % testo)
	p.elementi_totali["manganese"] = NumeroGrande.da(20.0)
	controlla("(ne hai 20)" in _righe_sotto(p, "cromo"), "e dopo, quanto ne hai")
	# Con poco meno del prezzo la scheda non dice di averne quanto serve: cio che hai si scrive per difetto (A-COS-273).
	p.elementi_totali["manganese"] = NumeroGrande.da(quanto - 0.1)
	testo = _righe_sotto(p, "cromo")
	controlla(("(ne hai %d)" % (quanto - 1)) in testo, "poco meno di %d non si arrotonda in su: %s" % [quanto, testo])
	p.elementi_totali["manganese"] = NumeroGrande.da(quanto)
	controlla(("(ne hai %d)" % quanto) in _righe_sotto(p, "cromo"), "con il prezzo giusto dice %d" % quanto)
	controlla(PaginaDelNodo.quantita(1.0999, true) == "1,09", "per difetto: %s" % PaginaDelNodo.quantita(1.0999, true))
	controlla(PaginaDelNodo.quantita(1.1, true) == "1,1", "un valore esatto resta: %s" % PaginaDelNodo.quantita(1.1, true))
	controlla(PaginaDelNodo.quantita(0.00017999, true) == "0,00017", "anche sotto l'unita: %s" % PaginaDelNodo.quantita(0.00017999, true))
	var q := _partita_per("zinco")
	controlla(not "(ne hai" in _righe_sotto(q, "zinco"), "un nodo senza prezzo non lo dice")


## Le righe sotto del foglio di un nodo, insieme.
func _righe_sotto(p: Partita, id: String) -> String:
	return "\n".join(PaginaDelNodo.di(p, id)["altre"])


## La miniatura nella carta di Scegli la stella (R-COS-1901): i nodi serviti da una classe sono quelli che chiedono un
## elemento che lei fa, e il conto di quelli da aprire guarda solo i nodi che si vedono.
func prova_della_miniatura_della_carta() -> void:
	var massiccia := MiniaturaDellAlbero.nodi_serviti("massiccia")
	var intermedia := MiniaturaDellAlbero.nodi_serviti("intermedia")
	controlla("cromo" in massiccia and "arsenico" in massiccia and not "niobio" in massiccia, "la massiccia serve cromo e arsenico")
	controlla("niobio" in intermedia and "stagno" in intermedia, "la intermedia serve niobio e stagno")
	controlla(massiccia.size() + intermedia.size() == Albero.PREZZI_IN_ELEMENTI.size(), "ogni nodo con il prezzo e servito da una classe")
	controlla(MiniaturaDellAlbero.nodi_serviti("molto_massiccia").is_empty(), "la molto massiccia non serve nessun nodo")
	var p := _partita_per("cromo")
	controlla(MiniaturaDellAlbero.quanti_da_aprire(p, "massiccia") >= 1, "il cromo da aprire si conta")
	p.albero.livelli["cromo"] = 1
	var dopo := MiniaturaDellAlbero.quanti_da_aprire(p, "massiccia")
	p.albero.livelli["cromo"] = 0
	controlla(MiniaturaDellAlbero.quanti_da_aprire(p, "massiccia") == dopo + 1, "aperto, il cromo non si conta piu")

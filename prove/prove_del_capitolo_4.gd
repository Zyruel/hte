extends "res://prove/base_delle_prove.gd"
## Le prove del capitolo 4 (passo 9b della scaletta, sessione 9b-2, versione 2.6.0): il censimento galattico
## (R-COS-274, R-COS-580, R-COS-581, R-COS-582, R-COS-587), l'apertura (R-COS-1304), le voci delle soglie
## (R-COS-277, R-COS-904), i metalli trattenuti dell'album Galassia (R-COS-585), la cattura lenta della galassia
## (R-COS-728) e il censimento ricostruito dai resti (R-COS-1306). Dalla sessione 9b-3 (versione 2.7.0) anche il banco
## del capitolo 4, il buco nero centrale e la Fusione con una galassia nana (R-COS-1316), la spinta (R-COS-1317),
## l'evento Galassia nana in arrivo (R-COS-1318) e i cinque nodi del capitolo (R-COS-1319), con i numeri del
## simulatore in caso("capitolo_4/banco_e_evento").
##
## I numeri attesi li scrive il simulatore nel file dei casi (R-GEN-372), con tools/cosmo_casi_di_prova.py, e qui si
## leggono con caso("capitolo_4/..."); le chiamate del simulatore che li danno sono in
## tools/cosmo/casi_di_prova/capitolo_4.py. La partita inventata reset per reset ("capitolo_4/partita") e giocata dal
## censimento del simulatore (_capitolo_4_al_reset): qui la gioca il censimento del prototipo.


func prova_delle_parti() -> void:
	var parti: Dictionary = caso("capitolo_4/parti")
	var nomi := parti.keys()
	nomi.sort()
	var nostri := Censimento.PARTI.keys()
	nostri.sort()
	controlla(nomi == nostri, "le tre parti del censimento sono quelle del simulatore")
	for parte in parti:
		controlla(vicini(Censimento.soglia(parte), float(parti[parte]["soglia"])),
			"la soglia della parte %s e quella del simulatore (R-COS-587)" % parte)
		controlla(Censimento.PARTI[parte]["classe"] == parti[parte]["classe"], "la classe che nutre %s" % parte)
		controlla(Censimento.PARTI[parte]["voci"] == parti[parte]["voci"], "le voci di %s, nel loro ordine" % parte)
	# Le tacche del Disco: 5 voci per 3 copie, dalla piu bassa (R-COS-581).
	var tacche := Censimento.tacche("disco")
	controlla(tacche.size() == 15 and tacche[0]["voce"] == "Disco spesso" and vicini(tacche[0]["soglia"], 50.0),
		"il Disco ha 15 tacche, la prima del disco spesso a 50")
	controlla(vicini(tacche[-1]["soglia"], 750.0) and tacche[-1]["voce"] == "Barra centrale",
		"l'ultima tacca del Disco e lo strato 2 della barra centrale, a 750")


func prova_delle_masse() -> void:
	var totali: Array = caso("capitolo_4/totali_delle_masse")
	var masse: Dictionary = caso("capitolo_4/masse")
	for classe in masse:
		for i in totali.size():
			controlla(vicini(Censimento.massa(classe, float(totali[i])), float(masse[classe][i])),
				"la massa nel censimento della %s a metallicita totale %d (R-COS-580)" % [classe, int(totali[i])])
	controlla(Censimento.parte_della_classe(Classi.NUBE_TROPPO_PICCOLA) == "", "la nube troppo piccola non nutre il censimento")


func prova_delle_soglie_e_del_bonus() -> void:
	var soglie: Dictionary = caso("capitolo_4/soglie")
	controlla(vicini(Classi.SOGLIA_DEL_CAPITOLO_4, float(soglie["capitolo_4"])), "la soglia del capitolo 4 e quella del simulatore")
	controlla(vicini(Capitolo4.soglia_della_popolazione_2(), float(soglie["popolazione_2"])),
		"la soglia della Popolazione II e quella del simulatore (R-COS-584)")
	controlla(vicini(Capitolo4.SOGLIA_POLVERE, float(soglie["capitolo_5"])), "la soglia Polvere e quella del simulatore")
	var bonus: Dictionary = caso("capitolo_4/bonus")
	controlla(vicini(Capitolo4.TETTO_DEI_METALLI, float(bonus["tetto"])), "il tetto dei metalli trattenuti (R-COS-588)")
	controlla(vicini(Capitolo4.metalli_trattenuti(1) - 1.0, float(bonus["passo"])), "il passo dei metalli trattenuti per strato")
	controlla(vicini(Capitolo4.metalli_trattenuti(int(bonus["strati"]) + 10), float(bonus["tetto"])), "oltre il tetto resta il tetto")
	controlla(int(caso("capitolo_4/copie_per_lo_strato_2")) == DatiDegliAlbum.COPIE_PER_LO_STRATO_2, "lo strato 2 alla terza copia")


func prova_della_cattura_lenta_della_galassia() -> void:
	var galassia: Dictionary = caso("capitolo_4/galassia")
	var livelli_per_nome := {"nessuna": {}, "zirconio_1": {"zirconio": 5}, "zirconio_2": {"zirconio": 10},
		"bario_1": {"bario": 5}, "bario_3": {"bario": 15}, "piombo_1": {"piombo": 5},
		"tutte": {"zirconio": 10, "bario": 15, "piombo": 5}}
	for nome in galassia:
		var dati := Capitolo4.cattura_lenta_della_galassia(RigheDellaTavola.porte_aperte(livelli_per_nome[nome]))
		var attesi: Dictionary = galassia[nome]
		var uguali: bool = dati.keys().size() == attesi.keys().size()
		for e in attesi:
			uguali = uguali and dati.has(e) and vicini((dati[e] as NumeroGrande).a_float(), float(attesi[e]))
		controlla(uguali, "la cattura lenta della galassia con le porte '%s' e quella del simulatore (R-COS-728)" % nome)


## La partita inventata del simulatore, reset per reset: contatori, voci date e metalli trattenuti della run dopo.
func prova_della_partita_del_simulatore() -> void:
	var dati: Dictionary = caso("capitolo_4/partita")
	var c := Censimento.new()
	var a := Album.new()
	var copie_di := func(v): return a.copie_di(v)
	for i in dati["sequenza"].size():
		var passo: Array = dati["sequenza"][i]
		var atteso: Dictionary = dati["reset"][i]
		c.aggiungi(String(passo[0]), float(passo[1]))
		var date: Array = []
		if bool(passo[3]):
			date = Capitolo4.voci_delle_soglie(copie_di, float(passo[2])) + c.voci_al_reset(copie_di)
			for v in date:
				a.aggiungi_copia(v)
		var contatori_uguali := true
		for parte in atteso["censimento"]:
			contatori_uguali = contatori_uguali and vicini(c.contatori[parte], float(atteso["censimento"][parte]))
		controlla(contatori_uguali, "reset %d: i contatori del censimento sono quelli del simulatore" % (i + 1))
		var attese: Array = Array(atteso["voci_date"])
		attese.sort()
		date.sort()
		controlla(date == attese, "reset %d: le voci date sono quelle del simulatore (%s)" % [i + 1, ", ".join(attese)])
		controlla(vicini(Capitolo4.metalli_trattenuti(a.strati_dell_album("Galassia")), float(atteso["bonus_prossima"])),
			"reset %d: i metalli trattenuti della run dopo sono quelli del simulatore" % (i + 1))


## Una partita al capitolo 3, a metallicita totale "totale", con "kilonove" kilonove fatte al banco.
func _al_capitolo_3(totale: float, kilonove: int) -> Partita:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	p.apri_il_capitolo(3)
	p.banco.kilonove_totali = kilonove
	return p


func prova_dell_apertura() -> void:
	# Con la kilonova e la soglia, il reset apre il capitolo 4 e lo annuncia (R-COS-744, R-COS-1304).
	var p := _al_capitolo_3(Classi.SOGLIA_DEL_CAPITOLO_4, 1)
	controlla(p.capitolo() == 3, "prima del reset il capitolo e il 3")
	controlla(not p.album.aperto("Galassia"), "prima del capitolo 4 l'album Galassia e chiuso (R-COS-755)")
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(p.capitolo() == 4 and r["capitolo_nuovo"] == 4, "il reset con la kilonova e la soglia apre il capitolo 4")
	controlla(p.album.copie_di("Nube molecolare") == 1 and p.album.copie_di("Stelle di Popolazione III") == 1,
		"l'apertura da la nube molecolare e la Popolazione III (R-COS-277)")
	controlla(p.album.aperto("Galassia"), "con il capitolo 4 l'album Galassia si apre")
	controlla("Nube molecolare" in r["voci"], "il riepilogo dice le voci della galassia")
	controlla(r["censimento"]["parte"] == "disco", "la stella massiccia del reset va al Disco")
	# Senza kilonova no, anche sopra la soglia; senza la soglia no, anche con la kilonova.
	var senza_kilonova := _al_capitolo_3(800.0, 0)
	_gioca_fino_all_avviso(senza_kilonova)
	senza_kilonova.fai_reset()
	controlla(senza_kilonova.capitolo() == 3, "senza la prima kilonova il capitolo 4 non si apre")
	var sotto := _al_capitolo_3(100.0, 2)
	_gioca_fino_all_avviso(sotto)
	sotto.fai_reset()
	controlla(sotto.capitolo() == 3, "sotto la soglia il capitolo 4 non si apre")
	controlla(sotto.censimento.contatori["disco"] > 0.0, "prima del capitolo 4 il censimento conta lo stesso (R-COS-1305)")
	controlla(sotto.album.copie_di("Nube molecolare") == 0, "prima del capitolo 4 le voci aspettano")


func prova_dei_metalli_trattenuti() -> void:
	var p := _al_capitolo_3(600.0, 1)
	_gioca_fino_all_avviso(p)
	var senza := p.metallicita_del_reset().a_float()
	p.metalli_trattenuti = 1.5
	var con := p.metallicita_del_reset().a_float()
	controlla(con == floorf(senza * 1.5 + 1e-9), "i metalli trattenuti moltiplicano la metallicita del reset, per difetto (R-COS-585)")
	var prima := p.metallicita_totale.a_float()
	var r := p.fai_reset()
	controlla(p.metallicita_totale.a_float() - prima - float(r["pacchetto_della_ia"]) == con,
		"il reset da la metallicita con i metalli trattenuti")
	controlla(r["metalli_trattenuti"] == 1.5, "il riepilogo dice i metalli trattenuti della run")
	# Dopo il reset i metalli trattenuti sono quelli degli strati dell'album Galassia: due voci, due strati.
	controlla(vicini(p.metalli_trattenuti, Capitolo4.metalli_trattenuti(p.album.strati_dell_album("Galassia"))),
		"al reset i metalli trattenuti si rileggono dagli strati dell'album Galassia")


func prova_della_galassia_al_reset() -> void:
	# Al capitolo 4 aperto la run di stella massiccia riceve la cattura lenta della galassia; nessuna porta aperta.
	var p := _al_capitolo_3(700.0, 1)
	p.apri_il_capitolo(4)
	_gioca_fino_all_avviso(p)
	var stronzio_prima := (p.elementi_totali.get("stronzio", NumeroGrande.zero()) as NumeroGrande).a_float()
	var r := p.fai_reset()
	controlla(r.has("galassia") and vicini((r["galassia"]["stronzio"] as NumeroGrande).a_float(), Capitolo4.GALASSIA["stronzio"]),
		"il reset della stella massiccia a capitolo 4 aperto ha la cattura lenta della galassia (R-COS-1308)")
	controlla((p.elementi_totali["stronzio"] as NumeroGrande).a_float() - stronzio_prima >= Capitolo4.GALASSIA["stronzio"] * (1.0 - 1e-9),
		"lo stronzio della galassia entra nel totale")
	# Prima del capitolo 4 no.
	var prima := _al_capitolo_3(700.0, 0)
	_gioca_fino_all_avviso(prima)
	controlla(not prima.fai_reset().has("galassia"), "prima del capitolo 4 la galassia non fa la cattura lenta")


func prova_del_salvataggio() -> void:
	var p := _al_capitolo_3(600.0, 1)
	p.apri_il_capitolo(4)
	p.metalli_trattenuti = 1.1
	p.censimento.contatori = {"disco": 120.5, "ammassi_e_alone": 6.0, "centro": 40.0}
	var di_nuovo := Partita.da_dizionario(p.a_dizionario())
	controlla(di_nuovo.aperto_il_capitolo(4) and vicini(di_nuovo.metalli_trattenuti, 1.1)
		and vicini(di_nuovo.censimento.contatori["disco"], 120.5), "il capitolo 4 e il censimento si salvano e si rileggono")
	# Un salvataggio di prima della 2.6.0 ricostruisce il censimento dai resti, con la massa piu piccola (R-COS-1306).
	var vecchio := p.a_dizionario()
	vecchio.erase("censimento")
	# Un salvataggio di prima della 2.6.0 ha il capitolo 3 aperto con il suo booleano, e non ha il capitolo 4.
	vecchio.erase("capitolo_aperto")
	vecchio["capitolo_3_aperto"] = true
	vecchio["resti"] = ["stella di neutroni", "stella di neutroni", "buco nero", "nana bianca"]
	var ricostruita := Partita.da_dizionario(vecchio)
	controlla(vicini(ricostruita.censimento.contatori["disco"], 26.0) and vicini(ricostruita.censimento.contatori["centro"], 25.0)
		and vicini(ricostruita.censimento.contatori["ammassi_e_alone"], 2.0),
		"il censimento ricostruito vale 13, 25 e 2 masse solari per resto")


# ---------- il banco, l'evento e i nodi del capitolo 4 (sessione 9b-3) ----------

## Una partita appena aperta al capitolo 4, al reset, con la stella non ancora partita.
func _al_capitolo_4() -> Partita:
	var p := _al_capitolo_3(700.0, 1)
	p.apri_il_capitolo(4)
	p.al_reset = true
	return p


## Dà "quante" copie di una voce all'album.
func _copie(p: Partita, voce: String, quante: int) -> void:
	for i in quante:
		p.album.aggiungi_copia(voce)


func prova_dei_nodi_del_capitolo_4() -> void:
	var dati: Dictionary = caso("capitolo_4/banco_e_evento")
	for id in dati["costi"]:
		var costi: Array = dati["costi"][id]
		controlla(Albero.costi_del_nodo(id) == costi.map(func(c): return int(c)),
			"i costi di %s sono quelli del simulatore (R-COS-1002, R-COS-1009)" % id)
	var copie: Array = dati["copie_buco_nero_centrale"]
	var masse: Array = dati["massa_con_ammassi"]
	for livello in 4:
		var a := Albero.new()
		a.livelli["crescita_per_accrescimento"] = livello
		a.livelli["stelle_in_ammassi"] = livello
		controlla(a.copie_del_buco_nero_centrale(Banco.COPIE_DEL_BUCO_NERO_CENTRALE) == int(copie[livello]),
			"Crescita per accrescimento al livello %d: le copie del buco nero centrale del simulatore (R-COS-976)" % livello)
		controlla(vicini(a.fattore_delle_stelle_in_ammassi(), float(masse[livello])),
			"Stelle in ammassi al livello %d: la massa del censimento del simulatore (R-COS-975)" % livello)
	for livello in 2:
		var a := Albero.new()
		a.livelli["spinta_lunga"] = livello
		var fatte := [0, 1, 3, 30]
		for i in fatte.size():
			controlla(vicini(Banco.bonus_delle_fusioni(livello > 0, fatte[i]), float(dati["bonus_delle_fusioni"][livello][i])),
				"%d Fusioni con Spinta lunga al livello %d: il bonus del simulatore (R-COS-2310)" % [fatte[i], livello])
	# I nodi ci sono dal capitolo 4 (R-COS-895, R-COS-1319).
	var al_3 := _al_capitolo_3(700.0, 1)
	var al_4 := _al_capitolo_4()
	for id in ["stelle_in_ammassi", "crescita_per_accrescimento", "spinta_lunga", "galassia_nana_frequenza", "galassia_nana_raccolta"]:
		# Un figlio alla volta (R-COS-1676): la prova guarda il capitolo, con i fratelli prima gia comprati.
		_apri_i_fratelli_prima(al_4, id)
		controlla(not al_3.nodo_visibile(id) and al_4.nodo_visibile(id), "il nodo %s c'e dal capitolo 4" % id)
	controlla(Albero.dati_del_nodo("stelle_in_ammassi")["gruppo"] == Albero.GRUPPO_DEL_CAPITOLO_4
		and Albero.dati_del_nodo("galassia_nana_raccolta")["gruppo"] == "Eventi", "i gruppi dei nodi del capitolo 4 (R-COS-988)")


func prova_dell_evento_del_capitolo_4() -> void:
	var g: Dictionary = caso("capitolo_4/banco_e_evento/galassia_nana")
	var d: Dictionary = Eventi.DATI["Galassia nana in arrivo"]
	controlla(vicini(d["intervallo"][0], g["attesa"][0]) and vicini(d["intervallo"][1], g["attesa"][1])
		and vicini(d["a_schermo"], g["a_schermo"]), "i numeri della Galassia nana in arrivo sono quelli del simulatore (R-COS-917)")
	controlla(vicini(Banco.BONUS_PER_FUSIONE, g["bonus_per_fusione"])
		and vicini(Banco.BONUS_CON_SPINTA_LUNGA, g["bonus_con_spinta_lunga"]) and vicini(Banco.TETTO_DELLE_FUSIONI, g["tetto"])
		and Banco.COPIE_PER_LA_FUSIONE == int(g["copie_per_la_fusione"]),
		"i numeri e le copie della Fusione sono quelli del simulatore")
	# Compare a capitolo 4 aperto con la stella accesa (R-COS-1318); prima no.
	var p := _al_capitolo_3(700.0, 1)
	_gioca_fino_all_avviso(p)
	controlla(not p.condizioni_degli_eventi()["Galassia nana in arrivo"], "prima del capitolo 4 la Galassia nana non compare")
	p.apri_il_capitolo(4)
	controlla(p.condizioni_degli_eventi()["Galassia nana in arrivo"], "a capitolo 4 aperto, con la stella accesa, compare")
	# Il tocco da la sua voce e una Galassia nana satellite (R-COS-913).
	p.eventi.stato["Galassia nana in arrivo"]["visibile"] = true
	var esito := p.tocca_evento("Galassia nana in arrivo")
	controlla(p.album.copie_di("Galassia nana in arrivo") == 1 and p.album.copie_di("Galassia nana satellite") == 1
		and "Galassia nana satellite" in esito["voci"], "il tocco da la voce dell'evento e una Galassia nana satellite")
	# Raccolta con il nodo: anche una non toccata da le due voci.
	p.albero.livelli["galassia_nana_raccolta"] = 1
	p.eventi.stato["Galassia nana in arrivo"]["visibile"] = true
	p.eventi.stato["Galassia nana in arrivo"]["trascorso"] = 100.0
	p.avanza_eventi(0.1)
	controlla(p.album.copie_di("Galassia nana satellite") == 2, "la Galassia nana raccolta con il nodo da anche la satellite")


func prova_delle_ricette_del_capitolo_4() -> void:
	var al_3 := _al_capitolo_3(700.0, 1)
	controlla(Banco.ricette_visibili(al_3) == [Banco.IA, Banco.KILONOVA], "prima del capitolo 4 il banco ha due ricette")
	var p := _al_capitolo_4()
	controlla(Banco.ricette_visibili(p) == Banco.RICETTE.filter(func(r): return not r in Banco.RICETTE_DEL_CAPITOLO_7), "dal capitolo 4 il banco ha anche il buco nero centrale e la Fusione")
	_copie(p, "Buco nero stellare", 7)
	controlla(p.banco.motivo(p, Banco.BUCO_NERO_CENTRALE) == "Servono 25 copie: ce ne sono 7.",
		"il buco nero centrale dice quante copie mancano (R-COS-1323)")
	_copie(p, "Buco nero stellare", 18)
	var esito := p.fai_la_ricetta(Banco.BUCO_NERO_CENTRALE)
	controlla(esito["consumate"] == {"Buco nero stellare": 25} and p.album.disponibili("Buco nero stellare") == 0
		and p.album.copie_di("Buco nero stellare") == 25 and p.album.copie_di(Banco.BUCO_NERO_CENTRALE) == 1,
		"il buco nero centrale consuma 25 buchi neri stellari disponibili e da la sua voce; le copie ottenute restano (R-GEN-244)")
	# Una ricetta per run (R-COS-664): la Fusione aspetta la run dopo.
	_copie(p, "Galassia nana satellite", 2)
	controlla(not p.banco.puo_fare(p, Banco.FUSIONE), "dopo il buco nero centrale la Fusione aspetta la run dopo")
	# Con Crescita per accrescimento al livello 3 ne servono 19 (R-COS-976).
	var q := _al_capitolo_4()
	q.albero.livelli["crescita_per_accrescimento"] = 3
	_copie(q, "Buco nero stellare", 19)
	controlla(q.banco.puo_fare(q, Banco.BUCO_NERO_CENTRALE), "con Crescita per accrescimento 3 bastano 19 buchi neri stellari")
	# La Fusione: due satelliti, la sua voce, l'Alone stellare e la spinta.
	var f := _al_capitolo_4()
	_copie(f, "Galassia nana satellite", 3)
	var fatta := f.fai_la_ricetta(Banco.FUSIONE)
	controlla(fatta["consumate"] == {"Galassia nana satellite": 2} and f.album.copie_di(Banco.FUSIONE) == 1
		and f.album.copie_di(Banco.ALONE_STELLARE) == 1 and Banco.ALONE_STELLARE in fatta["voci"],
		"la Fusione consuma due galassie nane satellite e da la sua voce e l'Alone stellare (R-COS-916)")
	controlla(vicini(fatta["bonus"], 0.05) and vicini(fatta["bonus_aggiunto"], 0.05) and fatta["da_questa_run"],
		"fatta prima che la run parta, il bonus vale per quella run")
	# Offline il banco non fa le ricette del capitolo 4 (R-COS-1316).
	var o := _al_capitolo_4()
	_copie(o, "Galassia nana satellite", 2)
	_copie(o, "Buco nero stellare", 25)
	controlla(o.banco.fai_da_solo(o).is_empty(), "offline il banco non fa il buco nero centrale ne la Fusione")


## La produzione al secondo della fusione dell'idrogeno, per il bonus delle Fusioni.
func _fusione(p: Partita) -> float:
	return p.produzione_al_secondo(1).a_float()


func prova_del_bonus_delle_fusioni() -> void:
	# Fatta dal riepilogo, prima del primo tocco: vale per la run che parte, e per tutte quelle dopo (R-COS-2310).
	var p := _al_capitolo_4()
	_copie(p, "Galassia nana satellite", 2)
	p.fai_la_ricetta(Banco.FUSIONE)
	p.tocca()
	_gioca_fino_all_avviso(p)
	var con := _fusione(p)
	p.banco.bonus_delle_fusioni_della_run = 0.0
	var senza := _fusione(p)
	controlla(vicini(con, senza * 1.05), "una Fusione moltiplica per 1,05 la produzione dei generatori della stella")
	var r := p.fai_reset()
	controlla(r["bonus_delle_fusioni"] == 0.05, "la run chiusa non aveva il bonus: il riepilogo lo dice")
	p.tocca()
	controlla(vicini(p.banco.bonus_delle_fusioni_della_run, 0.05), "il bonus resta per le run dopo")
	# Fatta durante la run: vale dalla run dopo.
	var d := _al_capitolo_4()
	d.tocca()
	_copie(d, "Galassia nana satellite", 2)
	var esito := d.fai_la_ricetta(Banco.FUSIONE)
	controlla(not esito["da_questa_run"] and d.banco.bonus_delle_fusioni_della_run == 0.0,
		"fatta a run partita, il bonus non vale per questa run")
	_gioca_fino_all_avviso(d)
	var rd := d.fai_reset()
	controlla(rd["bonus_delle_fusioni"] == 0.05, "il riepilogo dice il bonus preso")
	d.tocca()
	controlla(vicini(d.banco.bonus_delle_fusioni_della_run, 0.05), "la run dopo ha il bonus")
	_gioca_fino_all_avviso(d)
	controlla(d.fai_reset()["bonus_delle_fusioni"] == 0.0, "un bonus gia preso non si ridice")
	# Con Spinta lunga ogni Fusione vale di più, e la somma si ferma al tetto (R-COS-2300).
	var l := _al_capitolo_4()
	l.albero.livelli["spinta_lunga"] = 1
	_copie(l, Banco.FUSIONE, 6)
	_copie(l, "Galassia nana satellite", 2)
	var al_tetto := l.fai_la_ricetta(Banco.FUSIONE)
	controlla(vicini(al_tetto["bonus"], 0.5) and vicini(al_tetto["bonus_aggiunto"], 0.05),
		"la settima Fusione porta solo quanto manca al tetto")


func prova_delle_stelle_in_ammassi() -> void:
	var senza := _al_capitolo_4()
	senza.tocca()
	_gioca_fino_all_avviso(senza)
	var con := _al_capitolo_4()
	con.albero.livelli["stelle_in_ammassi"] = 2
	con.tocca()
	_gioca_fino_all_avviso(con)
	var m_senza: float = senza.fai_reset()["censimento"]["massa"]
	var m_con: float = con.fai_reset()["censimento"]["massa"]
	controlla(vicini(m_con, m_senza * float(caso("capitolo_4/banco_e_evento/massa_con_ammassi")[2])),
		"con Stelle in ammassi 2 la stella porta al censimento 1,5625 volte la sua massa (R-COS-975)")


func prova_del_salvataggio_del_banco_del_capitolo_4() -> void:
	var p := _al_capitolo_4()
	p.banco.buchi_neri_centrali_totali = 2
	p.banco.fusioni_totali = 3
	p.banco.bonus_delle_fusioni_della_run = 0.1
	var di_nuovo := Partita.da_dizionario(p.a_dizionario())
	controlla(di_nuovo.banco.buchi_neri_centrali_totali == 2 and di_nuovo.banco.fusioni_totali == 3
		and vicini(di_nuovo.banco.bonus_delle_fusioni_della_run, 0.1), "il banco del capitolo 4 e il bonus si salvano")
	# Un salvataggio di prima aveva la spinta che aspettava: le sue Fusioni sono nell'album, e il bonus arriva.
	_copie(p, Banco.FUSIONE, 2)
	var vecchio: Dictionary = p.a_dizionario()
	vecchio["banco"].erase("bonus_delle_fusioni_della_run")
	vecchio["banco"]["spinta_in_attesa"] = 1
	controlla(vicini(Partita.da_dizionario(vecchio).banco.bonus_delle_fusioni_della_run, 0.1),
		"un salvataggio di prima prende il bonus delle Fusioni che ha gia fatto")


## La riga della galassia nel riepilogo (R-COS-1312): quando la sua cattura lenta non da niente, perche i suoi elementi
## sono tutti ancora chiusi, la riga non c'e, e non un elenco vuoto.
func prova_della_riga_della_galassia_senza_elementi() -> void:
	controlla(PaginaDellaFine.riga_della_galassia({}) == "",
		"senza elementi la riga non c'e: \"%s\"" % PaginaDellaFine.riga_della_galassia({}))
	var riga := Nomi.senza_segni(PaginaDellaFine.riga_della_galassia({"bario": NumeroGrande.da(2), "stronzio": NumeroGrande.da(1)}))
	controlla(riga.ends_with("Nella Tavola: 38 +%s, 56 +%s." % [NumeroGrande.da(1).testo(), NumeroGrande.da(2).testo()]),
		"con gli elementi la riga li dice in ordine di protoni: %s" % riga)

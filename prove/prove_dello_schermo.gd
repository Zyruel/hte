extends "res://prove/base_delle_prove.gd"
## Le prove di quello che lo schermo legge dalla logica: i nomi a schermo, le grandezze
## dei caratteri, l'elenco degli elementi, il re-design e lo sfondo della Run. Divise da prove.gd il
## 2026-11-23 (A-GEN-090): il testo delle prove e quello di prima.


# ---------- le impostazioni del progetto ----------

## Le impostazioni di project.godot valgono davvero: un commento con il cancelletto entra nel nome di quella sotto, che
## torna al valore di Godot, e su Android il gesto indietro chiude il gioco (R-GEN-354).
func prova_delle_impostazioni_del_progetto() -> void:
	controlla(ProjectSettings.get_setting("application/config/quit_on_go_back") == false,
		"il gesto indietro non chiude il gioco")
	controlla(ProjectSettings.get_setting("application/config/icon") == "res://icona/icona.svg", "l'icona del gioco si legge")
	var rotte := ProjectSettings.get_property_list().map(func(p): return p["name"]).filter(func(nome): return "#" in nome)
	controlla(rotte.is_empty(), "nessun commento finito nel nome di un'impostazione: %s" % [rotte])


# ---------- i conti che la vista legge dalla logica (R-GEN-327, prompt 81) ----------

## Il riepilogo, l'avviso di fine vita, le righe dei generatori e la scheda della voce rifacevano qualche conto nella
## vista; ora lo chiedono alla logica, e qui si prova che la logica risponde come i conti di prima.
func prova_dei_conti_tolti_dalla_vista() -> void:
	controlla(Classi.metallicita_che_manca(40.0, 37.2) == 3 and Classi.metallicita_che_manca(40.0, 40.0) == 0
		and Classi.metallicita_che_manca(40.0, 55.0) == 0, "la metallicita che manca a una soglia, per eccesso, 0 se c'e")
	var album := Album.new()
	controlla(Classi.resti_che_mancano(album) == ["Stella di neutroni", "Buco nero stellare", "Nana bianca di carbonio e ossigeno"],
		"senza resti nell'album mancano tutti e tre, con la prima voce di ognuno")
	album.copie["Nana bianca di ossigeno, neon e magnesio"] = 1
	album.copie["Stella di neutroni"] = 1
	controlla(Classi.resti_che_mancano(album) == ["Buco nero stellare"], "una nana bianca qualunque vale per la nana bianca")
	controlla(Partita.generatore_prima_di(3) == 2 and Partita.generatore_prima_di(Partita.CL.INDICE) == Partita.FUSIONE_DELL_ELIO,
		"prima di una fusione la fusione prima; prima della cattura lenta la fusione dell'elio")
	controlla(vicini(Partita.percento_della_chiusura(), 7.5), "la chiusura della cattura lenta al 7,5%")
	for copia in range(1, DatiDegliAlbum.COPIE_PER_LO_STRATO_2 + 1):
		controlla(Album.copie_del_prologo_al_livello(Album.livello_per_la_copia_del_prologo(copia)) == copia,
			"la copia %d di un isotopo del prologo arriva al livello che la da" % copia)
	controlla(Album.copie_a_n_volte_la_soglia(1959.9999999, 1960.0) == 1 and Album.copie_a_n_volte_la_soglia(3919.0, 1960.0) == 1
		and Album.copie_a_n_volte_la_soglia(3920.0, 1960.0) == 2 and Album.copie_a_n_volte_la_soglia(1e9, 1960.0) == DatiDegliAlbum.COPIE_PER_LO_STRATO_2,
		"la copia n a n volte la soglia, con la tolleranza, fino allo strato 2")
	# Con l'albero degli elementi il Raffreddamento del gas e Polvere sono nodi che si comprano (R-COS-1450): Polvere chiede
	# la soglia del capitolo 5 come requisito, e l'albero non ha piu soglie.
	controlla(int(Albero.nodo_dell_albero("polvere").get("metallicita_totale", 0)) == int(Capitolo4.SOGLIA_POLVERE)
		and Albero.costi_del_nodo("polvere").size() == 1, "Polvere e un nodo che si compra, con la soglia del capitolo 5")


# ---------- la temperatura dell'innesco (R-COS-2053) ----------

## La temperatura del nucleo sale con l'idrogeno compresso, da zero ai 12 milioni di kelvin dell'accensione.
func prova_della_temperatura_dell_innesco() -> void:
	var p := Partita.new()
	controlla(vicini(p.temperatura_del_nucleo(), 0.0), "all'inizio dell'innesco il nucleo e a zero")
	p.tocca(p.soglia_di_innesco() / 2.0 / R.IDROGENO_PER_TAP)
	controlla(p.fase == Partita.Fase.INNESCO and vicini(p.temperatura_del_nucleo(), 6.0),
		"a meta dell'idrogeno della soglia il nucleo e a 6 milioni di kelvin (%.4f)" % p.temperatura_del_nucleo())
	p.tocca(p.soglia_di_innesco() / R.IDROGENO_PER_TAP)
	controlla(p.fase == Partita.Fase.ACCESA and vicini(p.temperatura_del_nucleo(), 12.0),
		"alla soglia la stella si accende, a 12 milioni di kelvin")


# ---------- i nomi a schermo (R-COS-786 - R-COS-789) ----------

func prove_dei_nomi() -> void:
	controlla(Nomi.elemento("ossigeno") == "{8} quello che torna" and Nomi.numero("ossigeno") == "{8}",
		"un elemento: il numero e il soprannome, o il solo numero")
	controlla(Nomi.generatore(0) == "Accrescimento" and Nomi.generatore(1) == "Fusione {1} - il primo combustibile"
		and Nomi.generatore(2) == "Fusione {2} - la prima cenere", "un generatore prende il nome del suo combustibile")
	controlla(Nomi.voce("Carbonio-12") == "{6|12}" and Nomi.voce("Deuterio") == "{1|2}"
		and Nomi.voce("Pulsar") == "Nocciolo che lampeggia", "un isotopo: il numero e la massa; le altre il nome descrittivo")
	controlla(Nomi.nodo("Ciclo CNO") == "Ciclo di {6}, {7} e {8}", "il nodo del ciclo")
	controlla(Nomi.achievement("Gruppo di risorse: fusione dell'elio") == "Le ceneri della prima cenere",
		"un gruppo di risorse prende il soprannome del combustibile")
	controlla(Nomi.nel_testo("I raggi cosmici spezzano i nuclei e fanno litio, berillio e boro.")
		== "I raggi cosmici spezzano i nuclei e fanno {3}, {4} e {5}.", "un testo con elementi")
	controlla(Nomi.nel_testo("Alluminio-26 (dai venti), Ferro-60") == "{13|26} (dai venti), {26|60}",
		"un testo con isotopi")
	controlla(Nomi.nel_testo("Fusione dell'idrogeno produce 1,5 volte tanto")
		== "Fusione {1} - il primo combustibile produce 1,5 volte tanto", "un testo con un generatore")
	controlla(Nomi.nel_testo("Il processo s debole: un filo di stronzio, rame, zinco") == "Il processo s debole: un filo di {38}, {29}, {30}",
		"gli elementi oltre la fila hanno il solo numero")
	# Il segno del tassello (R-COS-816): i pezzi di un testo, e lo stesso testo senza i segni.
	var pezzi := Nomi.pezzi("Fusione {2} - la prima cenere")
	controlla(pezzi.size() == 3 and pezzi[0] == {"testo": "Fusione ", "tassello": false}
		and pezzi[1] == {"testo": "2", "tassello": true} and pezzi[2] == {"testo": " - la prima cenere", "tassello": false},
		"un testo si divide nei pezzi normali e nei tasselli")
	controlla(Nomi.pezzi("{8} quello che torna")[0] == {"testo": "8", "tassello": true} and Nomi.pezzi("").is_empty(),
		"un tassello in testa, e un testo vuoto senza pezzi")
	controlla(Nomi.pezzi("{6|12} raro")[0] == {"testo": "6", "tassello": true, "massa": "12"}
		and Nomi.senza_segni("{6|12} raro") == "6, massa 12 raro", "il tassello di un isotopo ha la massa")
	controlla(Nomi.pezzi("prima { e mai chiusa") == [{"testo": "prima { e mai chiusa", "tassello": false}],
		"una graffa mai chiusa resta testo")
	controlla(Nomi.senza_segni(Nomi.elemento("ossigeno")) == "8 quello che torna", "senza segni il numero torna com'era")


# ---------- le grandezze dei caratteri (R-GEN-345, R-GEN-574, R-GEN-495) ----------

func prove_dei_caratteri() -> void:
	controlla(Stile.CARATTERE_TITOLO > Stile.CARATTERE_TESTO and Stile.CARATTERE_TESTO > Stile.CARATTERE_PICCOLO
		and Stile.CARATTERE_PICCOLO >= Stile.CARATTERE_MINIMO, "tre grandezze in ordine, tutte sopra il minimo")
	controlla(Stile.lettere_del_tassello(Stile.CARATTERE_PICCOLO, Stile.TASSELLO_LETTERE_DELLA_MASSA)
		== Stile.CARATTERE_MINIMO, "la massa nel tassello di un testo piccolo non scende sotto il minimo")
	controlla(Stile.lettere_del_tassello(Stile.CARATTERE_TITOLO, Stile.TASSELLO_LETTERE)
		== roundi(Stile.CARATTERE_TITOLO * Stile.TASSELLO_LETTERE), "sopra il minimo il tassello tiene la sua proporzione")
	var isotopo := TestoConTasselli.lettere(Stile.CARATTERE_PICCOLO, true)
	controlla(isotopo.x >= Stile.CARATTERE_MINIMO and isotopo.y > isotopo.x,
		"in un isotopo la massa sta sopra il minimo e il numero resta piu grande di lei")
	controlla(Scala.GRADINI == [80, 100, 115, 130], "la scala ha quattro gradini: 80, 100, 115 e 130 per cento")
	# Nessun file della vista, tranne stile.gd, scrive un numero per la grandezza delle lettere: le
	# schermate usano i nomi (R-GEN-345). Si cerca nel codice: un numero dopo "font_size", nella
	# grandezza di draw_string, in una costante DIMENSIONE o nella misura di una colonna.
	var numero_scritto := RegEx.create_from_string(
		# r"..." e un testo "grezzo": le barre \ restano come sono, e le legge RegEx (\d una cifra, \s uno spazio).
		r"font_size[^,]*,\s*\d|font_size\s*=\s*\d|-1,\s*\d+\s*,|DIMENSIONE[A-Z_]*\s*:?=\s*\d|larghezza_della_colonna\([^)]*,\s*\d")
	var colpevoli := []
	for nome in DirAccess.get_files_at("res://vista"):
		if not nome.ends_with(".gd") or nome == "stile.gd":
			continue
		var testo := FileAccess.get_file_as_string("res://vista/" + nome)
		for riga in testo.split("\n"):
			if numero_scritto.search(riga) != null:
				colpevoli.append("%s: %s" % [nome, riga.strip_edges()])
	controlla(colpevoli.is_empty(), "grandezze delle lettere solo in stile.gd, trovate: %s" % [colpevoli])
	# Il bottone di riga segue la grandezza delle lettere: ci sta il costo piu lungo a Testo con i margini della lastra,
	# e non e piu largo di cosi di oltre 8 punti (quando i caratteri scendono, scende anche lui).
	var costo := Stile.larghezza_della_colonna("9,99e99 {26}", Stile.CARATTERE_TESTO) - Stile.SPAZIO_TRA_LE_COLONNE
	var serve := costo + 2.0 * Stile.MARGINE_DELLA_LASTRA
	controlla(Stile.LARGHEZZA_DEL_BOTTONE >= serve and Stile.LARGHEZZA_DEL_BOTTONE <= serve + 8.0,
		"il bottone di riga e largo quanto il costo piu lungo e i margini: %d, ne servono %d" % [Stile.LARGHEZZA_DEL_BOTTONE, serve])


# ---------- l'elenco degli elementi: quanto al secondo (R-COS-818) ----------

func prova_dell_elenco_al_secondo() -> void:
	# La stella massiccia con i suoi elementi aperti nell'albero degli elementi (_apri_l_albero).
	var p := _partita_di_oggi()
	p.tieni_premuto(p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP))
	for k in [1, 2, 3, 4]:
		p.livelli[k] = 3
	# Il magnesio esce da due fusioni (R-COS-520): l'elenco somma le due righe dei generatori.
	var atteso := NumeroGrande.zero()
	for k in R.GENERATORI.size():
		for coppia in p.produzione_degli_elementi(k):
			if coppia[0] == "magnesio" and p.livelli[k] > 0:
				atteso = atteso.piu(coppia[1])
	controlla(vicini(p.produzione_al_secondo_di("magnesio").a_float(), atteso.a_float())
		and atteso.a_float() > 0.0, "l'elenco dice il magnesio al secondo delle due fusioni insieme")
	controlla(p.produzione_al_secondo_di("ferro").e_zero(), "senza la fusione del silicio il ferro al secondo e zero")
	_le_produzioni_tornano(p, "massiccia")
	controlla(not p.produzioni_al_secondo().has("ferro"), "chi non si produce non c'e")
	_l_elenco_scrive_la_produzione(p)
	# Un elemento chiuso nell'albero non esce, da nessuno dei due conti.
	controlla(p.produzioni_al_secondo().has("sodio"), "la fusione del carbonio fa il sodio")
	p.albero.livelli.erase(AlberoDegliElementi.nodo_dell_elemento("sodio"))
	controlla(not AlberoDegliElementi.elemento_aperto(p.albero, "sodio"), "tolto il suo nodo il sodio e chiuso")
	controlla(not p.produzioni_al_secondo().has("sodio"), "chiuso, non si produce piu")
	_le_produzioni_tornano(p, "massiccia col sodio chiuso")
	# L'intermedia dopo l'avviso, con la cattura lenta: i suoi elementi e quelli delle fusioni insieme.
	var intermedia := _partita_di_oggi()
	intermedia.classe = Classi.INTERMEDIA
	intermedia.fase = Partita.Fase.ACCESA
	intermedia.avviso = true
	for k in [0, 1, 2, CatturaLenta.INDICE]:
		intermedia.livelli[k] = 30
	_le_produzioni_tornano(intermedia, "intermedia")
	controlla(intermedia.produzioni_al_secondo().has("stronzio"), "con la cattura lenta c'e lo stronzio")


## La colonna "Al secondo" dell'elenco, com'e scritta a schermo, appena aperto e dopo un acquisto.
func _l_elenco_scrive_la_produzione(p: Partita) -> void:
	p.avanza(1.0)
	var elenco := ElencoDegliElementi.new(p)
	for volta in ["appena aperto", "dopo un acquisto"]:
		var elementi := p.elementi_della_run()
		controlla(elementi.size() > 3 and elenco.get_child_count() == elementi.size(), "%s: una riga per elemento" % volta)
		controlla(p.produzioni_al_secondo().size() > 3, "%s: piu di tre elementi si producono" % volta)
		for i in elementi.size():
			var atteso := p.produzione_al_secondo_di(elementi[i])
			var scritto: String = elenco.get_child(i).get_child(2).text
			controlla(scritto == atteso.testo(),
				"%s, %s al secondo: scritto %s, atteso %s" % [volta, elementi[i], scritto, atteso.testo()])
		for k in 5:
			p.livelli[k] += 5
		Passi.falli(elenco.passi_dell_aggiornamento())
	for pezzo in elenco.righe_della_finestra():
		pezzo.free()


## Il conto di tutti gli elementi in un giro solo da lo stesso numero di quello di un elemento per volta.
func _le_produzioni_tornano(p: Partita, quale: String) -> void:
	var insieme := p.produzioni_al_secondo()
	for e in R.elementi_in_ordine():
		var uno := p.produzione_al_secondo_di(e).a_float()
		var suo: float = insieme[e].a_float() if insieme.has(e) else 0.0
		controlla(vicini(uno, suo), "%s, %s al secondo: %f da solo, %f nel giro" % [quale, e, uno, suo])
		for k in p.generatori():
			controlla(p.fa_l_elemento(k, e) == p.produzione_degli_elementi(k).any(func(c: Array) -> bool: return c[0] == e),
				"%s: se il generatore %d fa %s lo dicono uguale le due funzioni" % [quale, k, e])
	controlla(insieme.keys().all(func(e: String) -> bool: return e in R.elementi_in_ordine()), "%s: solo elementi veri" % quale)


# ---------- il re-design dell'interfaccia (prompt 73) ----------

## I conti che le schermate nuove leggono dalla logica: la vista non li rifa (R-GEN-327).
func prove_del_re_design() -> void:
	var p := Partita.new()
	p.tieni_premuto(50.0)
	p.compra(0, p.quanti_al_massimo(0))
	p.avanza(1.0)
	# Il bottone spento (R-COS-834): il tempo che manca, rifatto qui a mano.
	var prezzo := p.costo(0, 5).a_float()
	var soldi := p.disponibile("idrogeno").a_float()
	var al_secondo := p.produzione_al_secondo_di("idrogeno").a_float()
	controlla(soldi < prezzo, "con 5 livelli dell'accrescimento l'idrogeno non basta")
	controlla(vicini(p.secondi_per_pagare(0, 5), (prezzo - soldi) / al_secondo),
		"il tempo che manca: %.3f secondi, a mano %.3f" % [p.secondi_per_pagare(0, 5), (prezzo - soldi) / al_secondo])
	controlla(p.secondi_per_pagare(0, 0) == 0.0 or p.secondi_per_pagare(0, 1) >= 0.0, "il tempo non e mai negativo")
	controlla(is_inf(p.secondi_per_pagare(2, 1)), "senza elio prodotto la fusione dell'elio non ha un tempo")
	# Il bottone si confronta con quello che dice puo_comprare.
	controlla(p.puo_comprare(0, 1) == (p.secondi_per_pagare(0, 1) == 0.0), "tempo zero solo se si puo comprare")
	# L'albero (R-COS-836 - R-COS-838): la metallicita dopo il reset e quanto manca a un nodo.
	p.metallicita_spendibile = NumeroGrande.da(2)
	var dopo := p.metallicita_dopo_il_reset().a_float()
	controlla(vicini(dopo, 2.0 + p.metallicita_del_reset().a_float()), "dopo il reset: spendibile piu il reset")
	var c := p.albero.costo("cno")
	controlla(p.mancano_per_il_nodo("cno") == maxi(ceili(c - dopo - 1e-9), 0), "quanto manca al nodo, durante la run")
	p.al_reset = true
	controlla(p.metallicita_dopo_il_reset().a_float() == 2.0, "dal riepilogo conta la sola spendibile")
	controlla(p.mancano_per_il_nodo("cno") == maxi(c - 2, 0), "quanto manca al nodo, dal riepilogo")
	p.albero.livelli["rotazione"] = Albero.livello_massimo("rotazione")
	controlla(p.mancano_per_il_nodo("rotazione") == -1, "un nodo al massimo non ha un costo")
	# Il bonus di Isotopi in tempo di gioco (R-COS-842).
	controlla(vicini(p.album.secondi_di_run_per_ora_via(), p.album.fattore_offline() * 3600.0), "un'ora via in secondi di run")
	# I protoni e i neutroni di un isotopo, contati dal nome (R-GEN-356).
	var voci := {}
	for v in DatiDegliAlbum.VOCI:
		voci[v["nome"]] = v
	controlla(Album.protoni_e_neutroni(voci["Carbonio-12"]) == [6, 6], "carbonio-12: 6 protoni e 6 neutroni")
	controlla(Album.protoni_e_neutroni(voci["Deuterio"]) == [1, 1], "deuterio: 1 protone e 1 neutrone")
	controlla(Album.protoni_e_neutroni(voci["Ferro-60"]) == [26, 34], "ferro-60: 26 protoni e 34 neutroni")
	controlla(Album.protoni_e_neutroni(voci["Raggio cosmico"]).is_empty(), "il Raggio cosmico non e un isotopo")
	controlla(Album.protoni_e_neutroni(voci["Pulsar"]).is_empty(), "una voce di Destini stellari non ha protoni")
	# Il nome di un isotopo si legge in un posto solo, Nomi.protoni_e_massa (prompt 81): i protoni del nome sono quelli
	# del suo elemento nella Tavola, per ogni voce dell'album Isotopi con il numero di massa.
	controlla(Nomi.protoni_e_massa("Uranio-238") == [92, 238] and Nomi.protoni_e_massa("Deuterio") == [1, 2]
		and Nomi.protoni_e_massa("Pulsar").is_empty() and Nomi.protoni_e_massa("Eta-Carinae").is_empty(),
		"protoni e massa di un isotopo dal nome, vuoto se il nome non e un isotopo")
	var diversi := []
	for v in DatiDegliAlbum.VOCI:
		var pn := Album.protoni_e_neutroni(v)
		if v["album"] == "Isotopi" and not pn.is_empty() and pn[0] != Nomi.protoni(v["elemento_della_tavola"]):
			diversi.append(v["nome"])
	controlla(diversi.is_empty(), "i protoni dal nome sono quelli dell'elemento della Tavola della voce: %s" % [diversi])
	# I dati dello strato 2 con i loro fatti (prompt 74): ogni voce dei due album del capitolo 1 ha tutti i
	# campi, e la massa della Magnetar manca, perche e una Deduzione (R-GEN-357). L'ordine e quello dei campi
	# dell'album; il Raggio cosmico, che non e un isotopo, ha i suoi.
	# Le voci del capitolo 2 hanno i loro dati dalla 2.2.2 (prompt 75, sessione 3): mancano la massa e la
	# dimensione del Collasso diretto e della Nana nera, che sono Deduzioni, e la massa del Brillamento.
	# Le nove voci del capitolo 3 hanno tutti i dati dalla 2.3.3 (prompt 78, sessione D).
	# Il Raggio cosmico ha i suoi due campi, e li ha tutti e due dalla 2.3.8.
	# Le 18 voci dell'album Galassia hanno tutti e quattro i campi dalla 2.8.0 (sessione scaletta-passo-9b-4).
	# Le 14 voci dell'album Pianeti dalla 2.11.0 (sessione scaletta-passo-9b-7).
	# Le voci dell'album Sistema Solare e le quattro voci Isotopi della run del Sole dalla 2.13.0 (sessione 9b-9): manca
	# la massa dell'eliosfera e degli anelli di Giove, che le fonti lette non danno (Da verificare).
	var senza := {"Magnetar": 1, "Collasso diretto, senza supernova": 2,
		"Nana nera": 2, "Brillamento di nana rossa": 1, "Eliosfera": 1, "Anelli di Giove": 1,
		# La Ragnatela cosmica dalla 2.19.0 (sessione 9b-14, R-COS-1396): mancano i campi con solo un dato Deduzione o
		# Da verificare.
		"Fondo cosmico": 1, "Gruppo Locale": 2, "Galassia a disco": 1, "Galassia ellittica": 1, "Grande Attrattore": 1,
		"Scontro tra ammassi": 1, "Galassia nata dalla fusione": 1,
		# Le voci del finale dalla 2.20.0 (sessione 9b-15): l'idrogeno-1 non ha il dove nasce (Deduzione); il vanadio-50
		# lo ha dalla sessione 9b-17, come Ipotesi (R-COS-1426), e le due voci di Destini stellari hanno lo strato 2, senza
		# la massa della Nana bianca di elio, che e una Deduzione (R-COS-1427).
		"Idrogeno-1": 1, "Nana bianca di elio": 1}
	for nome in voci:
		var v: Dictionary = voci[nome]
		var campi: Array = Album.campi_dello_strato_2(v)
		var dati := Album.dati_dello_strato_2(v)
		var attesi: int = campi.size() - int(senza.get(nome, 0))
		controlla(dati.size() == attesi, "%s: %d dati dello strato 2" % [nome, attesi])
		var ordine := []
		for d in dati:
			ordine.append(campi.find(d[0]))
		var in_fila := ordine.duplicate()
		in_fila.sort()
		controlla(ordine == in_fila and not ordine.has(-1), "%s: i campi nell'ordine dell'album" % nome)
	controlla(Album.dati_dello_strato_2(voci["Carbonio-12"])[0] == ["Protoni e neutroni", "6 e 6"], "il primo dato di un isotopo e contato dal nome")
	controlla(Album.dati_dello_strato_2(voci["Barra centrale"])[3][0] == "Dove sta", "l'ultimo campo della Galassia e Dove sta")
	controlla(Album.dati_dello_strato_2(voci["Alone di materia oscura"])[2][1].begins_with("Non si sa ancora"),
		"dove la scienza non sa, il campo lo dice (R-COS-327)")
	# Le 14 voci dell'album Pianeti hanno tutti e quattro i campi dalla 2.11.0 (sessione scaletta-passo-9b-7).
	controlla(Album.dati_dello_strato_2(voci["Gigante gassoso"])[3][0] == "Dove si forma", "l'ultimo campo dei Pianeti e Dove si forma")
	controlla(Album.dati_dello_strato_2(voci["Pianeta errante"])[2][1].begins_with("Non si sa ancora"),
		"dove la scienza non sa, il campo dei Pianeti lo dice (R-COS-328)")
	controlla(not Album.dati_dello_strato_2(voci["Magnetar"]).any(func(d): return d[0] == "Massa"), "la massa della Magnetar non va a schermo")
	# Ogni dato si scrive con i nomi umani: Nomi.nel_testo li cambia senza lasciare graffe sbagliate.
	var tutti := []
	for nome in voci:
		tutti.append_array(Album.dati_dello_strato_2(voci[nome]))
	for casella in DatiDellaTavola.FILA:
		var dt := Tavola.dati_dello_strato_2(casella["elemento"])
		# Gli elementi dei capitoli dall'1 al 3 hanno i quattro dati, anche l'uranio, la cui abbondanza e quella di oggi
		# (F-COS-1183); quelli dei capitoli dopo, nella fila fino al plutonio, ancora nessuno.
		var attesi_t := 0 if casella["capitolo"] > 3 else 4
		controlla(dt.size() == attesi_t, "%s: i dati dello strato 2" % casella["elemento"])
		tutti.append_array(dt)
	for d in tutti:
		var testo := Nomi.nel_testo(d[1])
		controlla(testo.count(Nomi.APRE) == testo.count(Nomi.CHIUDE) and testo != "", "il dato si scrive: %s" % d[1])
	controlla(Nomi.nel_testo("In cobalto-56") == "In {27|56}", "un isotopo nel dato diventa il suo tassello")
	controlla(Tavola.dati_dello_strato_2("carbonio")[0] == ["Quanto è stretto il nucleo", "7,68 MeV per protone o neutrone"], "il nucleo del carbonio")
	# Il cripto-78 decade, ma la misura e una sola: la scheda lo dice, perche il fatto e un'Ipotesi (R-GEN-370).
	controlla(Tavola.dati_dello_strato_2("cripto").any(func(d): return d[1].begins_with("5:") and d[1].contains("misura sola")),
		"il cripto ha 5 isotopi stabili, e il cripto-78 decade secondo una misura sola")
	# Lo stesso per l'osmio-184 (R-GEN-370).
	controlla(Tavola.dati_dello_strato_2("osmio").any(func(d): return d[1].begins_with("5:") and d[1].contains("misura sola")),
		"l'osmio ha 5 isotopi stabili, e l'osmio-184 decade secondo una misura sola")
	# La barra delle caselle della Tavola (R-COS-845) e quella della scheda, con la run (R-COS-846).
	var q := Tavola.avanzamento(p, "idrogeno")
	controlla(q["quota"] >= 0.0 and q["con_la_run"] <= 1.0 and q["con_la_run"] >= q["quota"],
		"la parte della run allunga la barra, senza superare 1")
	controlla(Tavola.avanzamento(p, "zinco")["quota"] == 0.0, "un elemento senza scala ha la barra vuota")


## Lo sfondo della Run (prompt 71): un resto per reset, anche dopo molte run (R-COS-849).
func prova_dei_resti() -> void:
	# La stella massiccia, con il nodo Stella di neutroni aperto (R-COS-1651).
	var p := _partita_di_oggi()
	controlla(p.resti_delle_stelle_chiuse().is_empty(), "prima del primo reset lo sfondo e vuoto")
	for i in 3:
		p.tieni_premuto(50.0)
		p.avanza(1.0)
		p.fai_reset()
		p.al_reset = false
	controlla(p.resti_delle_stelle_chiuse().size() == 3, "tre reset, tre resti: %d" % p.resti_delle_stelle_chiuse().size())
	controlla(p.resti_delle_stelle_chiuse()[0] == "stella di neutroni", "la stella massiccia lascia una stella di neutroni")

	# La nana bianca si raffredda mentre si rimpicciolisce: i colori attesi sono quelli della tabella 1 di
	# Hollands e altri (F-COS-739), alle due misure estreme e a 10.000 K. 10.000 K stanno a una frazione
	# log(10)/log(25) del cammino tra 100.000 e 4000 K, cioe alla misura 7 * (2/7)^quella frazione.
	var nuova := SfondoGalassia.colore_della_nana(SfondoGalassia.MISURA_NUOVA)
	var minima := SfondoGalassia.colore_della_nana(SfondoGalassia.MISURA_MINIMA)
	var a_diecimila := SfondoGalassia.colore_della_nana(7.0 * pow(2.0 / 7.0, log(10.0) / log(25.0)))
	controlla(nuova.is_equal_approx(Color("#98B4FF")) and minima.is_equal_approx(Color("#FFCF8B"))
		and a_diecimila.is_equal_approx(Color("#C9DAFF")),
		"la nana bianca nasce azzurra chiara a 100.000 K e finisce a 4000 K: %s %s %s"
		% [nuova.to_html(false), minima.to_html(false), a_diecimila.to_html(false)])


# ---------- le liste che scorrono (Stile.lascia_scorrere) ----------

## Dentro una lista che scorre, bottoni e riquadri lasciano passare il trascinamento (MOUSE_FILTER_PASS);
## fuori restano come sono. La prova del dito vero, con il tocco emulato, e nel registro del 2026-11-23.
func prova_delle_liste_che_scorrono() -> void:
	var lista := ScrollContainer.new()
	var colonna := VBoxContainer.new()
	lista.add_child(colonna)
	var riquadro := PanelContainer.new()
	colonna.add_child(riquadro)
	var bottone := Button.new()
	riquadro.add_child(bottone)
	var testo := Label.new()
	riquadro.add_child(testo)
	var fuori := Button.new()
	var segnato := Button.new()
	segnato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colonna.add_child(segnato)
	for n in [riquadro, bottone, testo, fuori, segnato]:
		Stile.lascia_scorrere(n)
	controlla(bottone.mouse_filter == Control.MOUSE_FILTER_PASS, "un bottone dentro una lista lascia passare il trascinamento")
	controlla(riquadro.mouse_filter == Control.MOUSE_FILTER_PASS, "anche un riquadro, come le carte di Scegli la stella")
	controlla(fuori.mouse_filter == Control.MOUSE_FILTER_STOP, "un bottone fuori da una lista resta com'era")
	controlla(segnato.mouse_filter == Control.MOUSE_FILTER_IGNORE, "un controllo che ignora il tocco resta cosi")
	controlla(testo.mouse_filter == Control.MOUSE_FILTER_IGNORE, "il testo resta trasparente al tocco")
	for n in [lista, fuori]:
		n.free()



# ---------- la scala grande: soprannomi e scritte (A-COS-159, A-COS-161) ----------

## A 130 per cento (la scala, nascosta ma nel codice: R-GEN-495) il soprannome che non ci sta intero lascia il solo tassello, senza puntini; le
## scritte che salgono restano dentro la scena, anche vicino al bordo alto.
func prove_della_scala_grande() -> void:
	controlla(Nomi.generatore_breve(0) == "Accrescimento" and Nomi.generatore_breve(1) == "Fusione {1}"
		and Nomi.generatore_breve(2) == "Fusione {2}", "la forma corta di un generatore: il solo tassello del combustibile")
	var cella := Stile.cella(Nomi.elemento("idrogeno"))
	cella.testo_corto = Nomi.numero("idrogeno")
	cella.size = Vector2(2000.0, 40.0)
	cella.notification(Control.NOTIFICATION_RESIZED)
	controlla(not cella.mostra_la_forma_corta(), "largo abbastanza: il nome intero")
	cella.size = Vector2(60.0, 40.0)
	cella.notification(Control.NOTIFICATION_RESIZED)
	controlla(cella.mostra_la_forma_corta(), "troppo stretto: il solo tassello")
	cella.free()
	# Un elemento con il suo effetto nella Run (R-COS-1851): si accorcia il nome, con i puntini, e la stellina resta.
	var con_il_segno := Stile.cella(ElencoDegliElementi.testi_della_riga("sodio", [], true)[0])
	var lettere := TextServerManager.get_primary_interface()
	for larga in [2000.0, 150.0, 110.0]:
		con_il_segno.size = Vector2(larga, 40.0)
		con_il_segno.notification(Control.NOTIFICATION_RESIZED)
		var riga := con_il_segno._paragrafo.get_line_rid(0)
		var fine := con_il_segno._paragrafo.get_line_width(0) + con_il_segno._larghezza_della_coda()
		controlla(fine > 0.0 and fine <= larga, "la stellina sta nella cella larga %d: finisce a %.1f" % [larga, fine])
		controlla((lettere.shaped_text_get_ellipsis_pos(riga) >= 0) == (larga < 2000.0), "larga %d: il nome si accorcia solo se serve" % larga)
		for puntino in lettere.shaped_text_get_ellipsis_glyphs(riga):
			controlla((puntino["font_rid"] as RID).is_valid(), "larga %d: i puntini hanno il loro carattere" % larga)
	con_il_segno.free()
	var scena := Vector2(554.0, 300.0)
	# Un grumo preso appena entrato, in alto: la scritta di quattro righe parte dal margine e non sale.
	var in_alto := EventiASchermo.angolo_della_scritta(Vector2(277.0, 5.0), 0.5, 120.0, 20.0, scena)
	controlla(in_alto.y == EventiASchermo.MARGINE_DELLA_SCRITTA, "vicino al bordo alto la scritta resta dentro la scena")
	var in_mezzo := EventiASchermo.angolo_della_scritta(Vector2(277.0, 250.0), 0.5, 30.0, 20.0, scena)
	controlla(in_mezzo.y == 250.0 - 40.0 - 30.0 - 20.0, "lontano dai bordi la scritta sale come prima")
	var a_destra := EventiASchermo.angolo_della_scritta(Vector2(550.0, 250.0), 0.0, 30.0, 20.0, scena)
	controlla(a_destra.x + EventiASchermo.LARGHEZZA_DELLA_SCRITTA <= scena.x - EventiASchermo.MARGINE_DELLA_SCRITTA,
		"vicino al bordo destro la scritta resta dentro la scena")


# ---------- la scala del gioco, nascosta (R-GEN-495) ----------

## Con un gradino salvato da prima il gioco parte lo stesso al 100 per cento; il codice della scala resta, e rimessa in
## gioco leggerebbe quel gradino. Le prove non toccano il file vero (user://scala.txt): ne scrivono uno loro.
func prova_che_la_scala_salvata_non_conti() -> void:
	var percorso := "user://prova_della_scala.txt"
	for gradino in Scala.GRADINI:
		var f := FileAccess.open(percorso, FileAccess.WRITE)
		f.store_string("%d\n" % gradino)
		f.close()
		# E cio che principale._ready applica all'avvio, senza le opzioni di prova della riga di comando.
		controlla(Scala.salvata(percorso) == 100, "con %d salvato il gioco parte al 100 per cento" % gradino)
		controlla(Scala.salvata(percorso, true) == gradino, "rimessa in gioco, la scala leggerebbe %d" % gradino)
	DirAccess.remove_absolute(percorso)


## Il codice della partita non porta la scala, quindi importarne uno non puo cambiarla: dopo l'importazione la scena
## riparte, e principale._ready applica la scala di Scala.salvata(), quella della prova qui sopra.
func prova_che_il_codice_della_partita_non_porti_la_scala() -> void:
	var codice := CodiceDellaPartita.scrivi(Partita.new(), "1.0.0", 1.0)
	var compressi := Marshalls.base64_to_raw(codice.substr(CodiceDellaPartita.PREFISSO.length()))
	var testo := compressi.decompress_dynamic(CodiceDellaPartita.TETTO_DECOMPRESSO,
		FileAccess.COMPRESSION_GZIP).get_string_from_utf8()
	var dati: Dictionary = JSON.parse_string(testo)
	controlla(dati.has("partita") and not dati.has("scala") and not dati["partita"].has("scala"),
		"nel codice della partita non c'e la scala: %s" % [dati.keys()])


## La finestra dell'ingranaggio non ha piu la sezione della grandezza, e ha le altre.
func prova_che_le_impostazioni_non_abbiano_la_scala() -> void:
	var finestre := Finestre.new()
	prove.root.add_child(finestre)
	var ui := Interfaccia.new(Partita.new(), finestre)
	ui.apri_impostazioni()
	for i in 3:
		await prove.process_frame
	var scritte := finestre.find_children("*", "Control", true, false).filter(func(n): return "text" in n).map(
		func(n): return String(n.text).to_lower())
	controlla(scritte.has("impostazioni") and scritte.has("copia il codice") and not scritte.has("grandezza del gioco")
		and not scritte.has("130%") and not scritte.has("100%"), "le impostazioni senza la grandezza: %s" % [scritte])
	ui.free()
	finestre.free()


# ---------- la metallicita infinita delle versioni di debug ----------

## Le prove girano in debug, come l'APK dev: la sezione di prova c'e, e il suo bottone da la metallicita nei due
## contatori.
func prova_della_metallicita_infinita() -> void:
	var p := Partita.new()
	var finestre := Finestre.new()
	var ui := Interfaccia.new(p, finestre)
	var strumenti := ui._strumenti_di_prova()
	controlla(strumenti.size() == 2, "in debug le impostazioni hanno la sezione di prova, con il suo bottone")
	(strumenti[1] as Button).pressed.emit()
	controlla(p.metallicita_spendibile.a_float() == Interfaccia.METALLICITA_DI_PROVA
		and p.metallicita_totale.a_float() == Interfaccia.METALLICITA_DI_PROVA,
		"il bottone da la metallicita, spendibile e totale")
	for pezzo in strumenti:
		pezzo.free()
	ui.free()
	finestre.free()


# ---------- le opzioni di risparmio energetico (R-GEN-458, R-GEN-459) ----------

## Le tre opzioni, i loro nomi a schermo, i numeri che ne vengono e il file dove restano. Le prove non toccano il
## file vero (user://): provano solo il testo che ci finisce, e rimettono le opzioni com'erano.
func prova_delle_opzioni_di_risparmio() -> void:
	var di_prima := RisparmioEnergetico.accese.duplicate()
	controlla(RisparmioEnergetico.OPZIONI.size() == 3, "le opzioni di risparmio sono tre")
	controlla(RisparmioEnergetico.NOMI.values() == ["Tetto a 30 fotogrammi", "Animazioni ridotte", "Sfondi semplici"],
		"i nomi a schermo sono quelli di R-GEN-459, nell'ordine")
	# Il ridisegno solo quando qualcosa si muove e una regola sempre attiva, non un'opzione (R-GEN-458).
	controlla(ProjectSettings.get_setting("application/run/low_processor_mode", false) == true,
		"il modo a basso consumo di Godot e acceso nel progetto")
	RisparmioEnergetico.accese = []
	controlla(RisparmioEnergetico.tetto() == 60 and RisparmioEnergetico.durata_dei_passaggi() == 1.0,
		"di serie, tutte spente: 60 fotogrammi e i passaggi interi")
	RisparmioEnergetico.accese = [RisparmioEnergetico.TETTO_A_30]
	controlla(RisparmioEnergetico.tetto() == 30 and RisparmioEnergetico.durata_dei_passaggi() == 1.0,
		"il tetto a 30 cambia solo i fotogrammi")
	RisparmioEnergetico.accese = [RisparmioEnergetico.ANIMAZIONI_RIDOTTE]
	controlla(RisparmioEnergetico.tetto() == 60 and RisparmioEnergetico.durata_dei_passaggi() < 1.0,
		"le animazioni ridotte accorciano i passaggi e non toccano i fotogrammi")
	var tutte: Array = RisparmioEnergetico.OPZIONI.duplicate()
	tutte.reverse()
	var testo := RisparmioEnergetico.scrivi(tutte)
	controlla(RisparmioEnergetico.leggi(testo) == RisparmioEnergetico.OPZIONI,
		"scritte e rilette, le opzioni tornano tutte, nell'ordine della finestra")
	controlla(RisparmioEnergetico.scrivi([]) == "" and RisparmioEnergetico.leggi("").is_empty(), "nessuna accesa, file vuoto")
	controlla(RisparmioEnergetico.leggi("sfondi_semplici\r\nsolo_quando_si_muove\nsfondi_semplici\n") == [RisparmioEnergetico.SFONDI_SEMPLICI],
		"una riga sconosciuta (anche l'opzione tolta il 2026-12-04) si salta, una ripetuta conta una volta, il ritorno a capo di Windows non disturba")
	RisparmioEnergetico.accese = di_prima

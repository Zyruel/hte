extends "res://prove/base_delle_prove.gd"
## Le prove della schermata dell'albero degli elementi (prompt 92): la forma (FormaDellAlbero), i perche dei nodi, le
## linee tratteggiate, gli stati dei nodi, la scheda al tocco, l'acquisto dalla scheda e l'annuncio di un capitolo
## aperto comprando il suo nodo. La schermata si costruisce anche senza schermo: costruisci() e aggiorna() leggono la
## partita.


## Una partita nuova, finito il prologo, alla prima run delle prime stelle.
func _partita_nuova() -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	return p


## La forma a galassia: ogni nodo ha il suo posto, due nodi non si toccano (neanche con l'arco del livello), il tronco
## sta sulla barra nell'ordine della tabella, ogni ramo ha il suo legame curvo fino all'elemento del tronco, e i bracci
## seguono i processi.
func prova_della_forma_a_galassia() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	controlla(posizioni.size() == Albero.NODI_DELL_ALBERO.size(), "un posto per nodo: %d" % posizioni.size())
	var corta := FormaDellAlbero.distanza_piu_corta()
	controlla(corta >= Stile.RAGGIO_DEL_NODO_DELL_ALBERO * 2.0 + 8.0, "due nodi non si toccano: la distanza piu corta e %.1f" % corta)
	var stretto := FormaDellAlbero.spazio_piu_stretto()
	controlla(stretto >= FormaDellAlbero.STACCO - 0.01,
		"tra due nodi, archi del livello compresi, restano almeno %.0f punti: il piu stretto e %.1f" % [FormaDellAlbero.STACCO, stretto])
	controlla(Albero.NODI_DELL_ALBERO.all(func(n): return n.get("genitore", "") == "" or posizioni.has(n["genitore"])),
		"ogni nodo ha il genitore della tabella nella mappa, e la linea va a lui")
	var t := FormaDellAlbero.tronco()
	var sulla_barra := true
	for k in t.size():
		sulla_barra = sulla_barra and is_zero_approx(posizioni[t[k]].y) and (k == 0 or posizioni[t[k]].x > posizioni[t[k - 1]].x)
	controlla(t[0] == "idrogeno" and t[-1] == "supernova_da_collasso" and not "ossigeno" in t and sulla_barra,
		"la barra e il tronco, dall'Idrogeno alla supernova, in fila")
	var legami_giusti := true
	for n in Albero.NODI_DELL_ALBERO:
		var g: String = n.get("genitore", "")
		var curvo := FormaDellAlbero.percorso(n["id"])
		if g in t and not n["id"] in t:
			# Il legame curvo parte dal suo elemento del tronco e arriva al nodo: il genitore della tabella.
			legami_giusti = legami_giusti and curvo.size() >= 3 and curvo[0] == posizioni[g] and curvo[-1] == posizioni[n["id"]]
		else:
			legami_giusti = legami_giusti and curvo.is_empty()
	controlla(legami_giusti, "ogni ramo e legato da una linea al suo elemento del tronco, come nella tabella")
	# Il braccio lento parte dall'Idrogeno, a sinistra; quello delle stelle massicce dalla supernova, a destra.
	controlla(FormaDellAlbero.percorso("ossigeno")[1].x < 0.0 and FormaDellAlbero.percorso("stella_di_neutroni")[1].x > 0.0
		and FormaDellAlbero.percorso("polvere")[1].x < 0.0 and FormaDellAlbero.percorso("sodio")[1].x > 0.0,
		"l'Ossigeno e la Polvere nel braccio lento, la Stella di neutroni e il Sodio in quello delle stelle massicce")


## Le spirali nelle spirali (prompt 97): i rami grandi escono dal braccio come felci, e il gambo di una felce (il
## cammino dei figli piu grandi) si arriccia: nell'Ossigeno, nella Stella di neutroni e, dentro di loro, nella cattura
## lenta e nella cattura rapida gira di almeno mezzo giro, tutto nel verso delle felci.
func prova_delle_spirali_nelle_spirali() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	for ramo in ["ossigeno", "stella_di_neutroni", "cattura_lenta_di_neutroni", "cattura_rapida_di_neutroni"]:
		var giro := _giro_del_gambo(ramo, posizioni)
		controlla(giro * FormaDellAlbero.VERSO_DELLE_FELCI >= PI,
			"il gambo di %s si arriccia di almeno mezzo giro nel verso delle felci: %.0f gradi" % [ramo, rad_to_deg(giro)])


## Quanto gira il gambo di un ramo, sommando gli angoli tra un tratto e il prossimo, con il segno.
func _giro_del_gambo(ramo: String, posizioni: Dictionary) -> float:
	var gambo := [ramo]
	while true:
		var figli := Albero.NODI_DELL_ALBERO.filter(func(n): return n.get("genitore", "") == gambo[-1])
		if figli.is_empty():
			break
		var piu_grande: String = ""
		for n in figli:
			if piu_grande == "" or _nodi_del_ramo(n["id"]) > _nodi_del_ramo(piu_grande):
				piu_grande = n["id"]
		gambo.append(piu_grande)
	var giro := 0.0
	for i in range(2, gambo.size()):
		var prima: Vector2 = posizioni[gambo[i - 1]] - posizioni[gambo[i - 2]]
		var dopo: Vector2 = posizioni[gambo[i]] - posizioni[gambo[i - 1]]
		giro += prima.angle_to(dopo)
	return giro


func _nodi_del_ramo(id: String) -> int:
	var n := 1
	for f in Albero.NODI_DELL_ALBERO:
		if f.get("genitore", "") == id:
			n += _nodi_del_ramo(f["id"])
	return n


## Il perche di ogni nodo c'e, e le linee tratteggiate collegano nodi veri: otto verso gli elementi della kilonova
## (R-COS-1444), sei dagli elementi della kilonova (R-COS-1628).
func prova_dei_perche_e_delle_linee() -> void:
	var senza := Albero.NODI_DELL_ALBERO.filter(func(n): return TestiDellAlbero.perche(n["id"]) == "")
	controlla(senza.is_empty() and TestiDellAlbero.PERCHE.size() == Albero.NODI_DELL_ALBERO.size(),
		"ogni nodo ha il suo perche: mancano %s" % [senza.map(func(n): return n["id"])])
	var linee: Array = AlberoDegliElementi.LINEE_TRATTEGGIATE
	var tra_nodi := linee.all(func(l): return not Albero.nodo_dell_albero(l[0]).is_empty() and not Albero.nodo_dell_albero(l[1]).is_empty())
	controlla(linee.size() == 14 and tra_nodi, "14 linee tratteggiate, tra nodi dell'albero")
	controlla(linee.slice(0, 8).all(func(l): return _della_kilonova(l[1]) and not _della_kilonova(l[0])),
		"le prime otto vanno dalla cattura lenta a un elemento della kilonova")
	controlla(linee.slice(8).all(func(l): return _della_kilonova(l[0]) and not _della_kilonova(l[1])),
		"le altre sei partono da un elemento della kilonova verso la cattura lenta")


## Vero se il nodo discende dalla Cattura rapida di neutroni, la kilonova.
func _della_kilonova(id: String) -> bool:
	var n := Albero.nodo_dell_albero(id)
	while not n.is_empty():
		if n["id"] == "cattura_rapida_di_neutroni":
			return true
		n = Albero.nodo_dell_albero(n.get("genitore", ""))
	return false


## All'inizio si vedono i nodi con il genitore aperto; un nodo da scoprire non e noto; le linee tratteggiate non si
## vedono finche non si vedono i loro due nodi.
## I testi della scheda (prompt 93): ogni nodo ha il suo effetto, senza segni rimasti; un elemento dei rami ha l'effetto
## del suo tipo, un evento dice il nome a schermo della sua voce, un'apertura il suo capitolo. I requisiti con un numero
## dicono dove si e arrivati, finche mancano.
func prova_dei_testi_della_scheda() -> void:
	var senza := []
	for n in Albero.NODI_DELL_ALBERO:
		var testo := Nomi.effetto_del_nodo(Albero.effetto_del_nodo(n["id"]) if Albero.di_oggi(n["id"]) else TestiDellAlbero.effetto(n["id"]))
		if testo == "" or "[voce:" in testo or "{nome}" in testo:
			senza.append(n["id"])
	controlla(senza.is_empty(), "ogni nodo ha un effetto, senza segni rimasti: %s" % [senza])
	controlla(TestiDellAlbero.effetto("sodio") == TestiDellAlbero.EFFETTI_DEI_TIPI["Elemento"], "il Sodio ha l'effetto degli elementi")
	var sciame := Nomi.effetto_del_nodo(TestiDellAlbero.effetto("sciame_di_meteore"))
	controlla(Nomi.voce("Sciame di meteore") in sciame and not "Sciame di meteore" in sciame,
		"l'evento dice il nome a schermo della sua voce: %s" % sciame)
	controlla("capitolo 5" in TestiDellAlbero.effetto("polvere"), "Polvere apre il capitolo 5")
	controlla(Classi.profilo(Classi.PRIME_STELLE)["nome"] == "Stella senza metalli", "la classe delle prime stelle a schermo")
	controlla(TestiDellAlbero.RIQUADRI_DELLE_PRIME_STELLE.size() == AlberoDegliElementi.APERTI_DALLE_PRIME_STELLE.size(),
		"un riquadro per ognuna delle quattro run delle prime stelle")
	var p := _partita_nuova()
	p.compra_nodo("cno")
	var rotazione: Array = p.requisiti_del_nodo("rotazione")
	controlla(rotazione[1][0] == "metallicità totale almeno 10 (ora 0)" and not rotazione[1][1],
		"un requisito che manca dice dove si e arrivati: %s" % [rotazione])
	p.metallicita_totale = NumeroGrande.da(10)
	controlla(p.requisiti_del_nodo("rotazione")[1][0] == "metallicità totale almeno 10", "arrivati, il numero di adesso sparisce")


func prova_della_schermata_all_inizio() -> void:
	var p := _partita_nuova()
	var s := SchermataAlbero.new(p)
	s.costruisci()
	s.aggiorna()
	var visibili: Array = s.albero.visibili
	controlla("idrogeno" in visibili and "elio" in visibili and "cno" in visibili, "l'Idrogeno, l'Elio e l'Azoto si vedono")
	controlla(not "rotazione" in visibili and not "capitolo_3_coppie_ed_esplosioni" in visibili,
		"la Rotazione, con l'Azoto chiuso, e il capitolo 3 no")
	controlla(visibili.all(func(id): return (s.albero.stati[id] == AlberoDisegnato.Stato.DA_SCOPRIRE) == (not p.nodo_noto(id))),
		"un nodo visibile e da scoprire solo se non e noto")
	controlla(s.albero.linee_tratteggiate_visibili().is_empty(), "nel capitolo 1 nessuna linea tratteggiata")
	controlla(not s._nuova_stella.visible, "durante la run non c'e Nuova stella")
	s.free()


## La mappa: inquadra i nodi che si vedono; lo zoom tiene fermo il punto attorno a cui si ingrandisce e resta tra il
## piu lontano e il piu vicino; un tocco vicino a un nodo lo prende, lontano da tutti no.
func prova_dello_zoom_e_del_tocco() -> void:
	var p := _partita_nuova()
	var mappa := AlberoDisegnato.new(p)
	mappa.size = Vector2(700.0, 1000.0)
	mappa.aggiorna()
	mappa.inquadra_i_visibili()
	var posizioni := FormaDellAlbero.posizioni()
	controlla(mappa.visibili.all(func(id): return Rect2(Vector2.ZERO, mappa.size).has_point(mappa.nel_riquadro(posizioni[id]))),
		"tutti i nodi che si vedono stanno nel riquadro")
	var punto := Vector2(200.0, 300.0)
	var prima := mappa.dal_riquadro(punto)
	mappa.ingrandisci(1.3, punto)
	controlla(mappa.dal_riquadro(punto).distance_to(prima) < 0.01, "lo zoom tiene fermo il punto sotto le dita")
	for i in 30:
		mappa.ingrandisci(2.0, punto)
	controlla(is_equal_approx(mappa.zoom, Stile.ZOOM_MASSIMO_DELL_ALBERO), "lo zoom si ferma al piu vicino")
	for i in 30:
		mappa.ingrandisci(0.5, punto)
	controlla(is_equal_approx(mappa.zoom, mappa.zoom_minimo()), "e al piu lontano, con tutta la galassia nel riquadro")
	mappa.inquadra_i_visibili()
	var dove := mappa.nel_riquadro(posizioni["elio"])
	controlla(mappa.nodo_in(dove + Vector2(5.0, 5.0)) == "elio", "un tocco vicino all'Elio lo prende")
	controlla(mappa.nodo_in(Vector2(-500.0, -500.0)) == "", "un tocco lontano da tutti non prende niente")
	mappa.free()


## Gli stati del bordo: al reset un nodo che la spendibile paga e comprabile; uno che non paga e noto; al massimo aperto.
## Durante la run comprabile vuol dire "ok al reset".
func prova_degli_stati_dei_nodi() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(0)
	controlla(AlberoDisegnato.stato_del_nodo(p, "innesco") == AlberoDisegnato.Stato.NOTO, "senza metallicita l'Innesco e noto")
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	controlla(AlberoDisegnato.stato_del_nodo(p, "innesco") == AlberoDisegnato.Stato.COMPRABILE, "con la metallicita si compra")
	for i in Albero.livello_massimo("innesco"):
		p.compra_nodo("innesco")
	controlla(AlberoDisegnato.stato_del_nodo(p, "innesco") == AlberoDisegnato.Stato.APERTO, "al massimo e aperto")
	controlla(AlberoDisegnato.stato_del_nodo(p, "idrogeno") == AlberoDisegnato.Stato.APERTO, "l'Idrogeno e aperto dall'inizio")
	controlla(AlberoDisegnato.stato_del_nodo(p, "ossigeno") == AlberoDisegnato.Stato.NOTO, "l'Ossigeno si apre giocando: noto")
	p.compra_nodo("cno")
	controlla(AlberoDisegnato.stato_del_nodo(p, "rotazione") == AlberoDisegnato.Stato.DA_SCOPRIRE,
		"la Rotazione sotto metallicita totale 10 e da scoprire")


## La scheda: un nodo noto ha il perche e, se e di oggi, l'effetto; un nodo da scoprire non ha il nome ne il perche, ma
## i requisiti con la spunta.
func prova_della_scheda_del_nodo() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	var testi := _testi(SchedaDelNodo.righe(p, "innesco", func(_id): pass))
	controlla(testi[0] == Nomi.nodo("Innesco rapido") and Nomi.nel_testo(TestiDellAlbero.perche("innesco")) in testi
		and "EFFETTO" in testi, "la scheda dell'Innesco: il nome, il perche e l'effetto: %s" % [testi])
	controlla("Compra" in testi, "al reset c'e il bottone Compra")
	var elio := _testi(SchedaDelNodo.righe(p, "elio", func(_id): pass, func(_a, _v): pass))
	controlla(Nomi.effetto_del_nodo(TestiDellAlbero.effetto("elio")) in elio, "un elemento del tronco dice che cosa accende: %s" % [elio])
	controlla(SchedaDelNodo.rimandi(p, "elio") == [["Tavola", "elio", "Nella Tavola"]] and "Nella Tavola" in elio,
		"l'Elio, che la Tavola mostra, rimanda alla sua scheda")
	p.compra_nodo("cno")
	var chiusa := _testi(SchedaDelNodo.righe(p, "rotazione", func(_id): pass))
	controlla(chiusa[0] == "?" and not Nomi.nel_testo(TestiDellAlbero.perche("rotazione")) in chiusa and "REQUISITI" in chiusa,
		"la scheda della Rotazione da scoprire: niente nome ne perche, i requisiti si: %s" % [chiusa])
	p.al_reset = false
	var in_run := _testi(SchedaDelNodo.righe(p, "tocco_gas", func(_id): pass))
	controlla(not "Compra" in in_run and ("ok al reset" in in_run or in_run.any(func(t): return t.begins_with("mancano"))),
		"durante la run la scheda dice se basta al reset, senza Compra: %s" % [in_run])


## L'acquisto dalla scheda compra un livello; un'apertura di capitolo comprata con le condizioni pronte fa l'annuncio.
func prova_dell_acquisto_e_dell_annuncio() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	var s := SchermataAlbero.new(p)
	s.costruisci()
	s.compra("innesco")
	controlla(p.albero.livello("innesco") == 1, "il bottone della scheda compra un livello")
	var righe := SchermataAlbero.righe_dell_annuncio({"capitolo": 4, "voci": []})
	var con_il_riquadro := righe.size() == 2 and righe[1] is PanelContainer
	controlla(_testi(righe)[0] == "Capitolo 4 aperto" and con_il_riquadro,
		"l'annuncio del capitolo 4: il titolo e il riquadro del capitolo")
	var finale := SchermataAlbero.righe_dell_annuncio({"capitolo": Finale.CAPITOLO, "voci": []})
	controlla(_testi(finale)[0] == "Il finale si apre", "l'annuncio del finale")
	s.free()


## I testi di un elenco di righe, in profondita: i TestoConTasselli e i bottoni a due righe. Poi le righe si liberano:
## fuori da una scena nessuno lo farebbe.
func _testi(righe: Array) -> Array:
	var testi := []
	for r in righe:
		_raccogli(r, testi)
		r.free()
	return testi


func _raccogli(n: Node, testi: Array) -> void:
	if n is Label or n is TestoConTasselli or (n is Button and n.text != ""):
		testi.append(String(n.text))
	for figlio in n.get_children():
		_raccogli(figlio, testi)

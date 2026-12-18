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
## La mappa chiede a ogni fotogramma il livello massimo di ogni nodo che si vede, quindi dei costi. Un conto che ripassa
## tutto l'albero per ogni nodo (la B del capitolo ricalcolata ogni volta) costava 36 ms per l'albero intero sul PC, e sul
## telefono la mappa piena scendeva a 3-9 fotogrammi al secondo; per i 60 al secondo (R-GEN-450) un fotogramma ha 16 ms
## in tutto. La soglia sul PC e larga, perche la prova non dipenda dalla macchina: il conto giusto sta sotto i 2 ms.
func prova_dei_costi_della_mappa_piena_in_fretta() -> void:
	var inizio := Time.get_ticks_usec()
	for n in Albero.NODI_DELL_ALBERO:
		Albero.livello_massimo(n["id"])
	var ms := (Time.get_ticks_usec() - inizio) / 1000.0
	controlla(ms < 10.0, "i livelli massimi di tutti i nodi in meno di 10 ms: %.1f ms" % ms)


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


## La galassia di sbieco (R-COS-1670) con i solidi (R-COS-1671): il tocco (R-COS-1656) si conta sul piano schiacciato, e
## i solidi li disegna la camera 3D. Ogni solido deve stare sullo schermo dove il tocco lo cerca, e toccarlo li prende lui.
func prova_del_tocco_sulla_galassia_inclinata() -> void:
	var p := _partita_nuova()
	var mappa := AlberoDisegnato.new(p)
	mappa.size = Vector2(700.0, 1000.0)
	mappa.cambia_vista(45.0)
	mappa.cambia_tutti_in_prova()
	mappa.ingrandisci(2.0, mappa.size / 2.0)
	controlla(mappa.schiaccia < 0.75 and mappa.solidi != null, "a 45 gradi il piano si schiaccia e i nodi sono solidi")
	mappa.solidi.size = mappa.size
	mappa.solidi.get_child(0).size = Vector2i(mappa.size)
	mappa.solidi.inquadra(mappa.zoom, mappa.centro, 10.0, mappa.visibili, mappa.stati)
	# Dove la camera ortografica mette un punto sullo schermo: il punto visto dalla camera, sui suoi assi, con "size"
	# unita della galassia per l'altezza del riquadro. La camera non e in una scena, e il conto si fa qui.
	var camera: Camera3D = mappa.solidi.get_child(0).get_child(0)
	var per_unita := mappa.size.y / camera.size
	var posizioni := FormaDellAlbero.posizioni()
	var fuori_posto := []
	var presi_male := []
	for id in mappa.visibili:
		var visto := camera.transform.affine_inverse() * Vector3(posizioni[id].x, 0.0, posizioni[id].y)
		var dove := mappa.size / 2.0 + Vector2(visto.x, -visto.y) * per_unita
		if dove.distance_to(mappa.nel_riquadro(posizioni[id])) > 1.0:
			fuori_posto.append(id)
		if mappa.nodo_in(dove + Vector2(4.0, -4.0)) != id:
			presi_male.append(id)
	controlla(fuori_posto.is_empty(), "ogni solido sta dove il tocco lo cerca: fuori posto %s" % [fuori_posto])
	controlla(presi_male.is_empty(), "toccare un solido prende lui: presi male %s" % [presi_male])
	mappa.free()


## Lo sfondo della galassia (R-COS-1668, R-COS-1669): sta dietro alle linee e ai nodi, segue la forma della galassia, ed
## e acceso attorno ai nodi aperti, spento dove non si vede nessun nodo.
func prova_dello_sfondo_che_si_accende() -> void:
	var p := _partita_nuova()
	var mappa := AlberoDisegnato.new(p)
	mappa.size = Vector2(700.0, 1000.0)
	mappa.aggiorna()
	controlla(mappa.sfondo.show_behind_parent and mappa.sfondo.get_parent() == mappa, "lo sfondo sta dietro al disegno della mappa")
	var posizioni := FormaDellAlbero.posizioni()
	controlla(Albero.NODI_DELL_ALBERO.all(func(n): return SfondoDellAlbero.braccio_in(posizioni[n["id"]]) > 0.3),
		"ogni nodo dell'albero, anche quelli che non si vedono, sta su un braccio dello sfondo")
	controlla(mappa.sfondo.luce_in(posizioni["idrogeno"]) > 0.95, "attorno all'Idrogeno, aperto, la galassia e accesa")
	var lontani: Array = Albero.NODI_DELL_ALBERO.map(func(n): return n["id"]).filter(func(id):
		return mappa.visibili.all(func(v): return posizioni[v].distance_to(posizioni[id]) > 400.0))
	controlla(not lontani.is_empty() and lontani.all(func(id): return mappa.sfondo.luce_in(posizioni[id]) < 0.02),
		"lontano dai nodi che si vedono la galassia e spenta: %d nodi nel buio" % lontani.size())
	controlla(lontani.size() * 2 > Albero.NODI_DELL_ALBERO.size(), "all'inizio piu di meta dei nodi e nel buio")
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
	# La Riserva di gas viene dopo l'Innesco rapido, un figlio alla volta (R-COS-1676).
	_apri_i_fratelli_prima(p, "tocco_gas")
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


## Le animazioni della scoperta (prompt 103): la mappa confronta cio che si vede con cio che il giocatore ha visto
## l'ultima volta. La prima volta non anima niente; coperta da una finestra non cambia; scoperta, il nodo del tronco preso
## si apre e il suo primo figlio compare, dopo l'attesa, e la luce si accende piano; finita l'animazione, la mappa si
## ferma.
func prova_delle_animazioni_della_scoperta() -> void:
	var p := _partita_nuova()
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	var mappa := AlberoDisegnato.new(p)
	mappa.size = Vector2(700.0, 1000.0)
	AlberoDisegnato._visto_l_ultima_volta = {}
	# Le prove girano fuori da una scena: la mappa fa come se ci fosse, guardata.
	mappa.in_scena = func(): return true
	mappa.aggiorna()
	controlla(mappa._animazioni.is_empty() and not mappa._visto_l_ultima_volta.is_empty(),
		"la prima volta la mappa non anima niente, e ricorda che cosa si vede")
	var prima := mappa.visibili.duplicate()
	mappa.coperta = func(): return true
	p.prendi_il_tronco()
	mappa.aggiorna()
	controlla(mappa.stati["ossigeno"] == AlberoDisegnato.Stato.COMPRABILE and mappa.visibili == prima,
		"coperta da una finestra la mappa non cambia")
	mappa.coperta = func(): return false
	mappa.aggiorna()
	var comparsi := mappa.visibili.filter(func(id): return not id in prima)
	controlla(mappa._animazioni.get("ossigeno", {}).get("tipo") == "apre", "scoperta, l'Ossigeno preso si apre")
	var compaiono := comparsi.all(func(id): return mappa._animazioni[id]["tipo"] == "compare" and mappa._animazioni[id]["attesa"] == AlberoDisegnato.ATTESA_DEL_FIGLIO)
	controlla(not comparsi.is_empty() and compaiono, "il figlio che si vede adesso compare, dopo l'attesa: %s" % [comparsi])
	controlla(is_zero_approx(mappa._aspetto[comparsi[0]]["misura"]) and mappa._parte_della_linea(comparsi[0]) == 0.0,
		"all'inizio il figlio e la sua linea non ci sono ancora")
	controlla(mappa.is_processing(), "l'animazione ridisegna la mappa a ogni fotogramma")
	mappa._process(0.6)
	controlla(mappa._aspetto[comparsi[0]]["misura"] > 0.0, "dopo un poco il figlio cresce")
	mappa._process(5.0)
	controlla(mappa._animazioni.is_empty() and not mappa.is_processing(), "finita l'animazione la mappa si ferma")
	mappa.aggiorna()
	controlla(mappa._animazioni.is_empty(), "una cosa vista non si anima due volte")
	AlberoDisegnato._visto_l_ultima_volta = {}
	mappa.free()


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


## Il tronco da prendere nella schermata (R-COS-1677): dopo una supernova debole il nodo pronto e arancio, la sua scheda
## ha il bottone Prendi, Nuova stella e spenta e la riga sopra la mappa dice che cosa prendere; preso il nodo, Nuova
## stella si accende. La scheda di un elemento dice che cosa da alla stella dopo (R-COS-1658, R-COS-1678).
func prova_del_tronco_da_prendere_nella_schermata() -> void:
	var p := _partita_nuova()
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	var s := SchermataAlbero.new(p)
	s.costruisci()
	s.aggiorna()
	controlla("ossigeno" in s.albero.visibili and s.albero.stati["ossigeno"] == AlberoDisegnato.Stato.COMPRABILE,
		"l'Ossigeno pronto si vede, arancio")
	controlla(s._nuova_stella.disabled and s._spiegazione.text.begins_with("Prima della stella nuova"), "Nuova stella spenta, e la riga dice di prendere l'ossigeno: %s" % s._spiegazione.text)
	var scheda := _testi(SchedaDelNodo.righe(p, "ossigeno", func(_id): pass))
	controlla("Prendi" in scheda and "Pronto: si prende con un tocco." in scheda, "la scheda dell'Ossigeno pronto ha Prendi: %s" % [scheda])
	controlla(Nomi.nel_testo(TestiDellAlbero.RUOLI_DEL_TRONCO["ossigeno"]) in scheda, "e dice il suo ruolo vero")
	s.compra("ossigeno")
	controlla(AlberoDegliElementi.aperto(p.albero, "ossigeno") and not s._nuova_stella.disabled, "preso l'Ossigeno, Nuova stella si accende")
	p.albero.livelli["zolfo"] = 1
	var zolfo := _testi(SchedaDelNodo.righe(p, "zolfo", func(_id): pass))
	controlla(Nomi.nel_testo(EffettiDegliElementi.frase("zolfo")) in zolfo, "la scheda dello Zolfo dice l'effetto sulla stella dopo: %s" % [zolfo])
	var riquadro := RiepilogoDelReset.riquadro_della_prima_stella(1)
	controlla(riquadro != null, "il riquadro della prima stella si fa anche senza l'interfaccia")

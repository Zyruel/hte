extends "res://prove/base_delle_prove.gd"
## Le prove della schermata dell'albero degli elementi (prompt 92 e 138): la discesa (FormaDellAlbero, ZoneDellAlbero), i
## legami, lo scorrimento e il tocco, i perche dei nodi, le linee tratteggiate, gli stati dei nodi, la scheda, l'acquisto
## dalla scheda e l'annuncio di un capitolo aperto comprando il suo nodo. La schermata si costruisce anche senza schermo:
## costruisci() e aggiorna() leggono la partita.

const ScavaLaRoccia := preload("res://prova_a_mano/scava_la_roccia.gd")


## Una partita nuova, finito il prologo, alla prima run delle prime stelle.
func _partita_nuova() -> Partita:
	var p := Partita.new()
	p.prologo = Prologo.gia_fatto(false)
	return p


## Una partita con tutti i nodi dell'albero comprati, almeno al livello 1: la discesa piena. I nodi di un capitolo non ancora
## aperto dalla partita restano nascosti (R-COS-1676).
func _partita_piena() -> Partita:
	var p := _partita_nuova()
	for n in Albero.NODI_DELL_ALBERO:
		p.albero.livelli[n["id"]] = maxi(1, Albero.livello_massimo(n["id"]))
	return p


## La discesa di una partita, con la misura di un telefono.
func _discesa(p: Partita) -> AlberoDisegnato:
	var discesa := AlberoDisegnato.new(p)
	discesa.size = Vector2(720.0, 1100.0)
	discesa.aggiorna()
	return discesa


## La forma della discesa (R-COS-1925, R-COS-2340): ogni nodo ha il suo posto, dentro i lati della discesa, e due nodi
## stanno ad almeno 80 punti.
func prova_della_forma_della_discesa() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	controlla(posizioni.size() == Albero.NODI_DELL_ALBERO.size()
		and Albero.NODI_DELL_ALBERO.all(func(n): return posizioni.has(n["id"])), "un posto per nodo: %d" % posizioni.size())
	var fuori := posizioni.keys().filter(func(id):
		return not Rect2(36.0, 36.0, FormaDellAlbero.LARGHEZZA - 72.0, FormaDellAlbero.ALTEZZA - 72.0).has_point(posizioni[id]))
	controlla(fuori.is_empty(), "nessun nodo sul bordo della discesa: %s" % [fuori])
	var corta := FormaDellAlbero.distanza_piu_corta()
	controlla(corta >= 80.0, "due nodi stanno ad almeno 80 punti: la distanza piu corta e %.1f" % corta)
	var t := FormaDellAlbero.tronco()
	controlla(t[0] == "idrogeno" and "ossigeno" in t and t[-1] == "supernova_da_collasso",
		"il tronco va dall'Idrogeno alla Supernova da collasso: %s" % [t])


## Nessun nodo sta sopra un nodo che chiede (scelta di design, R-COS-1937): il genitore, gli altri nodi chiesti, i fratelli
## che lo precedono nell'ordine dei figli, il nodo che apre il suo capitolo, l'elemento del prezzo e quelli da produrre.
## Due nodi legati possono stare alla stessa altezza.
func prova_delle_altezze_di_cio_che_un_nodo_chiede() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	var sopra := {}
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		var chiesti: Array = [String(n.get("genitore", ""))]
		chiesti.append_array(AlberoDegliElementi.nodi_chiesti(id))
		chiesti.append_array(AlberoDegliElementi.fratelli_prima(id))
		chiesti.append(String(AlberoDegliElementi.NODI_DELLE_APERTURE.get(AlberoDegliElementi.capitolo_del_nodo(id), "")))
		for e in n.get("prodotti", []):
			chiesti.append(AlberoDegliElementi.nodo_dell_elemento(e))
		var prezzo := Albero.prezzo_in_elementi(id)
		if not prezzo.is_empty():
			chiesti.append(AlberoDegliElementi.nodo_dell_elemento(prezzo[0]))
		for altro in chiesti:
			if altro != "" and altro != id and posizioni[id].y < posizioni[altro].y:
				sopra[id] = altro
	controlla(sopra.is_empty(), "nessun nodo sta sopra un nodo che chiede: %d, %s" % [sopra.size(), sopra])


## I legami (R-COS-2345, R-COS-1934): ogni nodo, tranne l'Idrogeno, ne ha uno dal suo genitore; una galleria parte dal
## genitore e arriva al nodo, un filone dichiarato unisce due nodi veri.
func prova_dei_legami_della_discesa() -> void:
	var posizioni := FormaDellAlbero.posizioni()
	var senza := []
	var storte := []
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		var l := FormaDellAlbero.legame(id)
		if l.is_empty():
			senza.append(id)
			continue
		if l["tipo"] == "galleria":
			var g: String = n["genitore"]
			if l["punti"][0].distance_to(posizioni[g]) > 0.5 or l["punti"][-1].distance_to(posizioni[id]) > 0.5:
				storte.append(id)
	controlla(senza == ["idrogeno"], "ogni nodo ha il suo legame, tranne l'Idrogeno: senza %s" % [senza])
	controlla(storte.is_empty(), "ogni galleria va dal genitore al nodo: %s" % [storte])
	var falsi := FormaDellAlbero.filoni().filter(func(f):
		var veri: bool = posizioni.has(f["da"]) and posizioni.has(f["a"]) and (f["poi"] == "" or posizioni.has(f["poi"]))
		return not veri or f["punti"].size() < 2)
	controlla(falsi.is_empty(), "ogni filone unisce due nodi veri: %s" % [falsi])
	var linea := PackedVector2Array([Vector2.ZERO, Vector2(10.0, 0.0), Vector2(10.0, 10.0)])
	controlla(LegamiDellaDiscesa.taglia(linea, 0.75) == PackedVector2Array([Vector2.ZERO, Vector2(10.0, 0.0), Vector2(10.0, 5.0)])
		and LegamiDellaDiscesa.taglia(linea, 0.0).is_empty() and LegamiDellaDiscesa.taglia(linea, 1.0) == linea,
		"una linea tagliata a tre quarti si ferma a tre quarti della sua lunghezza")
	var grani := LegamiDellaDiscesa.trattini(linea, [2.0, 6.0])
	controlla(grani.size() == 6 and grani[1] == Vector2(2.0, 0.0) and grani[2] == Vector2(8.0, 0.0) and grani[4] == Vector2(10.0, 6.0),
		"i trattini seguono la linea anche dopo una piega: %s" % [grani])


## Le zone (R-COS-2133): ogni nodo sta in una zona, quelli che ne accendono una stanno dentro di lei o sopra; in una
## partita nuova sono accesi l'Idrogeno e l'Elio; sotto la stella una zona spenta non dice il suo nome.
func prova_delle_zone_della_discesa() -> void:
	var conti := []
	conti.resize(ZoneDellAlbero.ZONE.size())
	conti.fill(0)
	for n in Albero.NODI_DELL_ALBERO:
		conti[ZoneDellAlbero.zona_del_nodo(n["id"])] += 1
	controlla(conti.all(func(c): return c > 0), "ogni zona ha dei nodi: %s" % [conti])
	controlla(range(ZoneDellAlbero.ZONE.size()).all(func(i):
		return ZoneDellAlbero.zona_del_nodo(ZoneDellAlbero.ZONE[i]["apre"]) <= i), "il nodo che accende una zona sta in lei o sopra")
	var p := _partita_nuova()
	var accese := ZoneDellAlbero.accese(p.albero)
	controlla(accese.slice(0, 2) == [true, true] and not true in accese.slice(2), "all'inizio sono accesi l'Idrogeno e l'Elio: %s" % [accese])
	var sotto := ZoneDellAlbero.STRATI
	controlla(ZoneDellAlbero.nome(2, false) == Nomi.nel_testo("Strato di carbonio e ossigeno")
		and ZoneDellAlbero.nome(sotto + 1, false) == ZoneDellAlbero.NOME_DA_SCOPRIRE,
		"gli strati si chiamano per nome anche da spenti, le zone sotto no")
	var piena := _partita_piena()
	controlla(not false in ZoneDellAlbero.accese(piena.albero), "con tutti i nodi aperti ogni zona e accesa")


## Lo scorrimento (R-COS-2133, R-COS-1931): la discesa di una partita nuova finisce poco sotto la prima zona chiusa, con
## tutto comprato arriva in fondo, e scorrendo non si esce dai suoi capi.
func prova_dello_scorrimento() -> void:
	var nuova := _discesa(_partita_nuova())
	var fine := nuova.fine_della_discesa()
	controlla(fine < ZoneDellAlbero.cima(4), "all'inizio la discesa finisce presto: %.0f" % fine)
	controlla(nuova.visibili.all(func(id): return FormaDellAlbero.posizioni()[id].y < fine), "e ogni nodo che si vede sta sopra la fine")
	nuova.scorri_a(-500.0)
	controlla(nuova.scorrimento == 0.0, "sopra la cima non si va")
	nuova.scorri_a(1.0e9)
	controlla(is_equal_approx(nuova.scorrimento, fine - nuova.alto_visibile()), "e in fondo si ferma alla fine: %.0f" % nuova.scorrimento)
	# Il sodio, un punto di domanda sotto la stella gialla che il giocatore non conosce, non allunga la discesa.
	var col_neon := _partita_nuova()
	for id in ["ossigeno", "neon", "magnesio"]:
		col_neon.albero.livelli[id] = 1
	var discesa := _discesa(col_neon)
	controlla("sodio" in discesa.visibili and discesa.fine_della_discesa() < ZoneDellAlbero.cima(ZoneDellAlbero.STRATI),
		"con il neon il sodio si vede, e la discesa finisce ancora nella stella: %.0f" % discesa.fine_della_discesa())
	discesa.free()
	# Lo stesso se il sodio e gia comprato, in un salvataggio di prima di R-COS-2433.
	col_neon.albero.livelli["sodio"] = 1
	var di_prima := _discesa(col_neon)
	controlla("sodio" in di_prima.visibili and di_prima.fine_della_discesa() < ZoneDellAlbero.cima(ZoneDellAlbero.STRATI),
		"e anche un sodio comprato prima della regola: %.0f" % di_prima.fine_della_discesa())
	di_prima.free()
	# Il fosforo aspetta i Venti, non la stella gialla: quando si compra la discesa arriva fino a lui, e non oltre la zona.
	for id in ["alluminio", "venti"]:
		col_neon.albero.livelli[id] = 1
	var col_fosforo := _discesa(col_neon)
	var fondo := col_fosforo.fine_della_discesa()
	controlla(col_neon.nodo_noto("fosforo") and fondo > FormaDellAlbero.posizioni()["fosforo"].y
		and fondo < ZoneDellAlbero.cima(ZoneDellAlbero.STRATI + 2), "la discesa arriva al fosforo: %.0f" % fondo)
	col_fosforo.free()
	for id in ["fosforo", "cloro"]:
		col_neon.albero.livelli[id] = 1
	var col_fosforo_preso := _discesa(col_neon)
	controlla(col_fosforo_preso.fine_della_discesa() < ZoneDellAlbero.cima(ZoneDellAlbero.STRATI + 1),
		"e con il fosforo e il cloro gia comprati non si allunga: %.0f" % col_fosforo_preso.fine_della_discesa())
	col_fosforo_preso.free()
	var piena := _discesa(_partita_piena())
	controlla(is_equal_approx(piena.fine_della_discesa(), FormaDellAlbero.ALTEZZA) and piena.visibili.size() > 140,
		"con tutto comprato la discesa arriva in fondo: %.0f, con %d nodi" % [piena.fine_della_discesa(), piena.visibili.size()])
	nuova.free()
	piena.free()


## Il tocco (R-COS-1931): un tocco prende il nodo piu vicino entro il suo raggio; un dito che trascina scorre e non tocca.
func prova_del_tocco_sulla_discesa() -> void:
	var discesa := _discesa(_partita_piena())
	var presi_male := discesa.visibili.filter(func(id):
		discesa.scorri_a(FormaDellAlbero.posizioni()[id].y - 500.0)
		return discesa.nodo_in(discesa.punto_del_nodo(id) + Vector2(20.0, -20.0)) != id)
	controlla(presi_male.is_empty(), "un tocco vicino a un nodo prende lui: presi male %s" % [presi_male])
	controlla(discesa.nodo_in(Vector2(-500.0, -500.0)) == "", "un tocco lontano da tutti non prende niente")
	# Sotto la testa e sotto i bottoni la mappa e al buio: li un tocco non apre il nodo che non si vede.
	discesa.scorri_a(0.0)
	var in_alto := discesa.punto_del_nodo("idrogeno")
	discesa.coperto_in_alto = in_alto.y + 1.0
	controlla(discesa.nodo_in(in_alto) == "", "sotto la testa non si tocca")
	discesa.coperto_in_alto = 0.0
	discesa.coperto_in_basso = discesa.size.y - in_alto.y + 1.0
	controlla(discesa.nodo_in(in_alto) == "", "sotto i bottoni nemmeno")
	discesa.coperto_in_basso = 0.0
	var toccati := []
	discesa.nodo_toccato.connect(func(id): toccati.append(id))
	discesa.scorri_a(0.0)
	var idrogeno := discesa.punto_del_nodo("idrogeno")
	_tocca(discesa, idrogeno)
	controlla(toccati == ["idrogeno"], "un tocco sull'Idrogeno lo apre: %s" % [toccati])
	_tocca(discesa, Vector2(5.0, 5.0))
	controlla(toccati.size() == 1, "un tocco a vuoto non apre niente")
	discesa._gui_input(_clic(true, Vector2(360.0, 600.0)))
	var trascinato := _spostamento(Vector2(360.0, 400.0))
	trascinato.relative = Vector2(0.0, -200.0)
	discesa._gui_input(trascinato)
	discesa._gui_input(_clic(false, Vector2(360.0, 400.0)))
	controlla(is_equal_approx(discesa.scorrimento, 200.0), "il dito che sale di 200 scorre la discesa di 200: %.0f" % discesa.scorrimento)
	controlla(toccati.size() == 1, "e non e un tocco")
	var rotella := _clic(true, Vector2(360.0, 400.0))
	rotella.button_index = MOUSE_BUTTON_WHEEL_DOWN
	discesa._gui_input(rotella)
	controlla(is_equal_approx(discesa.scorrimento, 200.0 + Stile.PASSO_DELLA_ROTELLA), "la rotella scorre di un passo")
	discesa.free()


## Chi ha toccato la mappa senza scorrerla non si vede riportare all'arrivo quando il riquadro cambia misura (la riga in
## testa che va a capo dopo un acquisto, con la scheda aperta).
func prova_del_tocco_e_poi_della_misura() -> void:
	var discesa := _discesa(_partita_piena())
	discesa.arriva()
	discesa.scorri_a(900.0)
	_tocca(discesa, discesa.punto_del_nodo("magnesio"))
	discesa.size = Vector2(720.0, 1070.0)
	# Fuori da una scena il segnale resized non parte: si chiama il suo gestore.
	discesa._al_cambio_di_misura()
	controlla(is_equal_approx(discesa.scorrimento, 900.0), "dopo un tocco la discesa resta dov'e: %.0f" % discesa.scorrimento)
	discesa.free()


## Il nome sotto i nodi (R-COS-2341) c'e solo dove si compra: un elemento ha gia il numero sulla faccia, e sotto dice solo il
## prezzo.
func prova_dei_nomi_sotto_i_nodi() -> void:
	for n in Albero.NODI_DELL_ALBERO:
		var id: String = n["id"]
		var elemento := SolidiDellAlbero.numero(id) > 0
		controlla((ScritteDellaDiscesa.nome_sotto(id) == "") == elemento, "%s: ha il nome sotto solo se non ha il numero" % id)
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	var discesa := _discesa(p)
	controlla(discesa._scritte._nomi.keys().all(func(id): return discesa.stati[id] == AlberoDisegnato.Stato.COMPRABILE)
		and discesa._scritte._nomi.size() == discesa.comprabili().size(),
		"il nome e il prezzo stanno sotto cio che si compra, e solo li: %s" % [discesa._scritte._nomi.keys()])
	controlla(ScritteDellaDiscesa.prezzo_sotto(p, "innesco") == "✦ %d" % p.albero.costo("innesco"), "con il prezzo del livello dopo")
	discesa.free()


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


## I potenziamenti senza perche (prompt 131): quelli degli eventi e questi, che ripeterebbero l'effetto.
const POTENZIAMENTI_SENZA_PERCHE := ["accensione_precoce", "inviluppo_comune", "trasferimento_di_massa", "reset_auto",
	"cattura_auto", "stella_dopo",
	"esplosioni_ricche", "stelle_in_ammassi", "gas_riciclato", "crescita_per_accrescimento", "spinta_lunga", "compagna_larga",
	"disco_massiccio", "nebulosa_massiccia", "giove_che_migra", "polvere_della_zona_fredda", "flusso_guidato",
	"pozzi_di_materia_oscura", "galassie_che_cadono", "alone_in_crescita"]
## Gli elementi senza perche (prompt 131): ripeterebbe la riga dell'effetto, che dice da dove arrivano.
const ELEMENTI_SENZA_PERCHE := ["sodio", "alluminio", "fosforo", "cloro", "selenio", "rodio", "argento", "indio",
	"antimonio", "samario", "lutezio", "renio"]


## Il perche di ogni nodo c'e, tranne dove ripeterebbe l'effetto, e le linee tratteggiate collegano nodi veri: otto verso gli elementi della kilonova
## (R-COS-1444), sei dagli elementi della kilonova (R-COS-1628).
func prova_dei_perche_e_delle_linee() -> void:
	var senza := Albero.NODI_DELL_ALBERO.filter(func(n): return TestiDellAlbero.perche(n["id"]) == "").map(func(n): return n["id"])
	var attesi := Albero.NODI_DELL_ALBERO.map(func(n): return n["id"]).filter(func(id):
		return id in POTENZIAMENTI_SENZA_PERCHE or id in ELEMENTI_SENZA_PERCHE or Albero.dati_del_nodo(id).has("evento") and Albero.nodo_dell_albero(id)["tipo"] == "Potenziamento")
	controlla(senza == attesi and TestiDellAlbero.PERCHE.size() == Albero.NODI_DELL_ALBERO.size() - attesi.size(),
		"ogni nodo ha il suo perche, tranne questi %d: %s" % [attesi.size(), senza])
	controlla(["carbonio", "ossigeno", "magnesio", "silicio", "ferro"].all(func(id):
		return TestiDellAlbero.perche(id) == TestiDellAlbero.ruolo(id)), "il perche dei cinque del tronco e il loro ruolo")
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
## I testi della scheda (prompt 93, 131): ogni nodo ha il suo effetto, senza segni rimasti; un elemento dei rami dice dove
## arriva, mai "Apre l'elemento"; un testo dice il nome a schermo di una voce, un'apertura il suo capitolo. I requisiti con un numero
## dicono dove si e arrivati, finche mancano.
func prova_dei_testi_della_scheda() -> void:
	var senza := []
	for n in Albero.NODI_DELL_ALBERO:
		var testo := Nomi.effetto_del_nodo(TestiDellAlbero.effetto_del_nodo(n["id"]) if Albero.di_oggi(n["id"]) else TestiDellAlbero.effetto(n["id"]))
		if testo == "" or "[voce:" in testo or "{nome}" in testo:
			senza.append(n["id"])
	controlla(senza.is_empty(), "ogni nodo ha un effetto, senza segni rimasti: %s" % [senza])
	controlla(TestiDellAlbero.effetto("sodio") == Tavola.come_si_ottiene("sodio", true) and "Fusione" in TestiDellAlbero.effetto("sodio"),
		"il Sodio dice dove arriva: %s" % TestiDellAlbero.effetto("sodio"))
	var apre := Albero.NODI_DELL_ALBERO.filter(func(n): return n["tipo"] == "Elemento" and "Apre l'elemento" in (
		TestiDellAlbero.effetto_del_nodo(n["id"]) if Albero.di_oggi(n["id"]) else TestiDellAlbero.effetto(n["id"])))
	controlla(apre.is_empty(), "nessun nodo Elemento dice \"Apre l'elemento\": %s" % [apre.map(func(n): return n["id"])])
	var brillamento := Nomi.effetto_del_nodo(TestiDellAlbero.effetto("brillamento_di_nana_rossa"))
	controlla(Nomi.voce("Nana rossa") in brillamento and not "Nana rossa" in brillamento,
		"un evento dice il nome a schermo di una voce: %s" % brillamento)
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
	controlla(AlberoDegliElementi.LINEE_TRATTEGGIATE.all(func(l):
		return LegamiDellaDiscesa.seconde_vie(l[0], visibili).is_empty()), "nel capitolo 1 nessuna linea tratteggiata")
	controlla(not s._nuova_stella.visible, "durante la run non c'e Nuova stella")
	s.free()


## Il titolo segue lo scorrimento: e il nome della zona che si guarda (R-COS-2343). E la testa, quando ha la riga d'aiuto,
## copre di piu: li la mappa e al buio e non si tocca.
func prova_della_testa_che_segue_la_discesa() -> void:
	var s := SchermataAlbero.new(_partita_piena())
	prove.root.add_child(s)
	s.albero.size = Vector2(720.0, 1100.0)
	s.aggiorna()
	# Le misure dei riquadri arrivano al fotogramma dopo.
	await prove.process_frame
	await prove.process_frame
	var letti := []
	for zona in [0, 3, 8]:
		s.albero.scorri_a(ZoneDellAlbero.cima(zona) + 40.0 - s.albero.alto_visibile() * SchermataAlbero.DOVE_SI_GUARDA_LA_ZONA)
		letti.append(s.titolo.text)
		controlla(s.titolo.text == ZoneDellAlbero.nome(zona, true), "nella zona %d il titolo e il suo: %s" % [zona, s.titolo.text])
	controlla(letti[0] != letti[1] and letti[1] != letti[2], "e cambia scorrendo: %s" % [letti])
	controlla(s.albero.coperto_in_alto == Stile.ALTEZZA_DELLA_TESTA_DELL_ALBERO, "la testa copre la sua altezza: %.0f, %s" % [s.albero.coperto_in_alto, s._spiegazione.text])
	s._testa.offset_bottom = 220.0
	controlla(s.albero.coperto_in_alto == s._testa.size.y, "piu alta copre di piu: %.0f" % s.albero.coperto_in_alto)
	s.free()


## Le seconde vie (R-COS-1444, R-COS-1628): le linee tratteggiate si vedono solo per il nodo con la scheda aperta.
func prova_delle_seconde_vie() -> void:
	var p := _partita_piena()
	var discesa := _discesa(p)
	controlla(LegamiDellaDiscesa.seconde_vie("", discesa.visibili).is_empty(), "con la scheda chiusa nessuna linea tratteggiata")
	var linea: Array = AlberoDegliElementi.LINEE_TRATTEGGIATE[0]
	var accese := LegamiDellaDiscesa.seconde_vie(linea[1], discesa.visibili)
	controlla(linea in accese and accese.all(func(l): return linea[1] in l), "con la scheda di %s aperta le sue: %s" % [linea[1], accese])
	discesa.free()


## Finche un nodo del tronco e pronto gli altri non si comprano (R-COS-1842), quindi non sono arancio (R-COS-2342), il
## "Prossimo" non li conta e il riquadro della scheda dice perche, non "mancano 0".
func prova_dei_nodi_mentre_il_tronco_e_pronto() -> void:
	var p := _partita_nuova()
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	p.metallicita_spendibile = NumeroGrande.da(10)
	controlla(p.tronco_da_prendere() == ["ossigeno"] and p.mancano_per_il_nodo("cno") == 0, "la partita di partenza: l'ossigeno pronto e Ciclo CNO pagabile")
	controlla(AlberoDisegnato.stato_del_nodo(p, "ossigeno") == AlberoDisegnato.Stato.COMPRABILE, "il nodo pronto e arancio")
	controlla(AlberoDisegnato.stato_del_nodo(p, "cno") == AlberoDisegnato.Stato.NOTO,
		"con il tronco pronto Ciclo CNO non e arancio: non si compra")
	var scheda := _foglio(p, "cno")
	controlla("prima i pronti" in scheda and not "mancano 0" in scheda, "la scheda dice che prima si prendono i pronti: %s" % [scheda])
	p.metallicita_spendibile = NumeroGrande.zero()
	controlla("mancano 2" in _foglio(p, "cno"), "se la metallicita non basta dice quanto manca")
	p.metallicita_spendibile = NumeroGrande.da(10)
	p.prendi_il_tronco()
	controlla(AlberoDisegnato.stato_del_nodo(p, "cno") == AlberoDisegnato.Stato.COMPRABILE, "preso il tronco, Ciclo CNO torna arancio")


## Dopo la chiusura della run del Sole non si comprano nodi fino al reset dopo (R-COS-612): la riga in testa lo dice,
## e non invita a comprare.
func prova_della_riga_dopo_la_run_del_sole() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.chiusura_del_sole = true
	var s := SchermataAlbero.new(p)
	s.costruisci()
	s.aggiorna()
	controlla(s._spiegazione.text == "La chiusura della run del Sole non compra nodi: tocca un nodo per la sua scheda; si compra al prossimo reset.",
		"la riga dopo la run del Sole: %s" % s._spiegazione.text)
	p.metallicita_spendibile = NumeroGrande.da(10)
	var scheda := _foglio(p, "innesco")
	var bottone := PaginaDelNodo.bottone(p, "innesco")
	controlla("ok al reset" in scheda and bottone["sotto"] == "ok al reset" and not bottone["acceso"],
		"il bottone di un nodo che la metallicita paga e spento e dice quando: %s" % [scheda])
	p.chiusura_del_sole = false
	s.aggiorna()
	controlla(not s._spiegazione.visible, "al reset dopo si compra di nuovo, senza riga d'aiuto: %s" % s._spiegazione.text)
	s.free()


## Durante la run del Sole il reset dopo e la chiusura, che non da metallicita e non compra nodi (R-COS-612): l'albero
## non conta la metallicita di quel reset e non promette l'acquisto li. Al reset che apre il capitolo 6, prima del primo
## tocco, si compra come sempre.
func prova_dell_albero_durante_la_run_del_sole() -> void:
	var p := _partita_nuova()
	_gioca_fino_all_avviso(p)
	controlla(not p.al_reset and p.metallicita_del_reset().a_float() > 0.0, "la partita di partenza: una run accesa che darebbe metallicita")
	p.e_la_run_del_sole = true
	p.metallicita_spendibile = NumeroGrande.da(1)
	controlla(is_equal_approx(p.metallicita_dopo_il_reset().a_float(), 1.0), "la chiusura non da metallicita: %s" % p.metallicita_dopo_il_reset().testo())
	var s := SchermataAlbero.new(p)
	s.costruisci()
	s.aggiorna()
	controlla(s._spiegazione.text == "Durante la run del Sole l'albero si guarda: tocca un nodo per la sua scheda; si compra al reset dopo la chiusura.",
		"la riga durante la run del Sole: %s" % s._spiegazione.text)
	controlla(not s._dopo.visible, "non c'e un \"Dopo il reset\": la chiusura lascia la spendibile com'e")
	p.metallicita_spendibile = NumeroGrande.da(10)
	controlla(PaginaDelNodo.bottone(p, "innesco")["sotto"] == "ok al reset dopo la chiusura",
		"il bottone dice quale reset: %s" % PaginaDelNodo.bottone(p, "innesco"))
	p.al_reset = true
	s.aggiorna()
	controlla(not s._spiegazione.visible and not "chiusura" in PaginaDelNodo.bottone(p, "innesco")["sotto"],
		"al reset che apre il capitolo 6 si compra come sempre: %s" % s._spiegazione.text)
	s.free()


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


## Le tacche dei livelli in una scheda ancora stretta, come nel primo fotogramma: nessun errore di disegno (lo trova la
## sentinella del lanciatore).
func prova_delle_tacche_in_una_scheda_stretta() -> void:
	var disegni := [0]
	var tacche := []
	for larga in [20.0, 100.0, 140.0, 656.0]:
		var c := SchedaDelNodo._tacche(3, 7)
		c.draw.connect(func(): disegni[0] += 1)
		prove.root.add_child(c)
		c.size.x = larga
		tacche.append(c)
	for i in 2:
		await prove.process_frame
	controlla(disegni[0] >= tacche.size(), "le tacche si disegnano a ogni larghezza: %d" % disegni[0])
	for c in tacche:
		c.queue_free()


## Il foglio di un nodo (R-COS-2337): un nodo noto ha il nome, che cosa fa in grande con il numero di adesso e di dopo, il
## perche e il bottone; un nodo da scoprire non ha il nome ne il perche, ma i requisiti con la spunta.
func prova_della_scheda_del_nodo() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	var testi := _foglio(p, "innesco")
	controlla(testi[0] == Nomi.nodo("Innesco rapido") and Nomi.nel_testo(TestiDellAlbero.perche("innesco")) in testi
		and "Ogni tocco sulla nube vale di più" in testi and "×1" in testi and "×2" in testi,
		"il foglio dell'Innesco: il nome, che cosa fa, il numero di adesso e di dopo e il perche: %s" % [testi])
	controlla("✦ 2" in testi and "livello 0 di 3" in testi, "al reset c'e il bottone con il prezzo del livello dopo: %s" % [testi])
	controlla(not "EFFETTO" in testi and not "PROCESSO" in testi, "senza intestazioni: %s" % [testi])
	var elio := _foglio(p, "elio")
	controlla("Accende la %s" % Nomi.generatore_breve(1) in elio, "un elemento del tronco dice che cosa accende: %s" % [elio])
	controlla(SchedaDelNodo.rimandi(p, "elio") == [["Tavola", "elio", "Nella Tavola"]] and "Nella Tavola" in elio,
		"l'Elio, che la Tavola mostra, rimanda alla sua scheda")
	p.compra_nodo("cno")
	var chiusa := _foglio(p, "rotazione")
	controlla(chiusa[0] == "Ancora da scoprire" and not Nomi.nel_testo(TestiDellAlbero.perche("rotazione")) in chiusa
		and not Nomi.nodo("Rotazione") in chiusa and chiusa.any(func(t): return t.begins_with("ti manca")),
		"il foglio della Rotazione da scoprire: niente nome ne perche, che cosa manca si: %s" % [chiusa])
	controlla(not PaginaDelNodo.di(p, "rotazione")["requisiti"].is_empty(), "e i requisiti, uno per riga")
	p.al_reset = false
	# La Pioggia di gas viene dopo l'Innesco rapido, un figlio alla volta (R-COS-1676).
	_apri_i_fratelli_prima(p, "tocco_gas")
	var in_run := PaginaDelNodo.bottone(p, "tocco_gas")
	controlla(not in_run["acceso"] and (in_run["sotto"] == "ok al reset" or in_run["sotto"].begins_with("mancano")),
		"durante la run il bottone e spento e dice se basta al reset: %s" % [in_run])


## Dove sta il foglio della run del Sole (R-COS-2428), dentro il suo spazio: largo quanto la mappa, in fondo, alto quanto il contenuto e mai
## piu del 62% della mappa; con un contenuto lungo scorre invece di crescere. E di quanto si sposta un nodo che il foglio
## coprirebbe: dopo lo spostamento sta sopra il foglio.
func prova_della_disposizione_del_foglio() -> void:
	var mappa := Vector2(700.0, 1000.0)
	var riquadro := Rect2(Vector2.ZERO, mappa)
	for voluta in [300.0, 520.0, 2400.0]:
		var r := FoglioDelSole.disposizione(mappa, voluta, 130.0)
		controlla(riquadro.encloses(r), "contenuto %.0f: il foglio sta dentro la mappa: %s" % [voluta, r])
		controlla(is_equal_approx(r.size.x, mappa.x) and is_equal_approx(r.end.y, mappa.y),
			"contenuto %.0f: largo quanto la mappa, in fondo: %s" % [voluta, r])
		controlla(r.size.y <= mappa.y * FoglioDelSole.ALTEZZA_RELATIVA + 0.01, "contenuto %.0f: non piu del tetto: %.0f" % [voluta, r.size.y])
		controlla(r.size.y >= 130.0 + FoglioDelSole.ALTEZZA_MINIMA_DELLO_SCORRIMENTO, "e con un po' di scorrimento: %.0f" % r.size.y)
	controlla(is_equal_approx(FoglioDelSole.disposizione(mappa, 400.0, 130.0).size.y, 400.0), "alto quanto il suo contenuto")
	controlla(is_equal_approx(FoglioDelSole.disposizione(mappa, 2400.0, 130.0).size.y, mappa.y * FoglioDelSole.ALTEZZA_RELATIVA),
		"un contenuto lungo si ferma al tetto, il resto scorre")
	# Un nodo che il foglio coprirebbe si sposta sopra di lui; uno che non copre resta dov'e.
	var raggio := 30.0
	for y in [60.0, 300.0, 450.0, 700.0, 960.0]:
		for alto in [300.0, 450.0, 620.0]:
			var dy := AlberoDisegnato.spostamento_sopra_il_foglio(y, raggio, mappa.y, alto)
			controlla(y + dy + raggio <= mappa.y - alto, "il nodo a %.0f, con il foglio alto %.0f, dopo lo spostamento sta sopra: %.0f" % [y, alto, y + dy])
			controlla(y + dy - raggio >= 0.0, "e dentro la mappa: %.0f" % (y + dy))
	controlla(AlberoDisegnato.spostamento_sopra_il_foglio(100.0, raggio, mappa.y, 300.0) == 0.0, "un nodo che il foglio non copre non si sposta")
	controlla(AlberoDisegnato.spostamento_sopra_il_foglio(900.0, raggio, mappa.y, 300.0) < 0.0, "uno che il foglio copre sale")


## La scheda di un nodo e una finestra comune (R-COS-2430, R-GEN-579): il nodo toccato sta sopra il foglio; comprando resta
## aperta, rifatta; chiusa, la mappa torna com'era.
func prova_della_scheda_dal_basso() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	var finestre := Finestre.new()
	prove.root.add_child(finestre)
	var s := SchermataAlbero.new(p, finestre)
	s.costruisci()
	s.aggiorna()
	var mappa := s.albero
	mappa.size = Vector2(720.0, 1000.0)
	mappa.mossa = true
	mappa.scorri_a(0.0)
	# Il nodo piu in basso tra quelli sullo schermo, perche il foglio lo copra davvero.
	var in_basso: String = mappa.visibili[0]
	for id in mappa.visibili:
		var y := mappa.punto_del_nodo(id).y
		if y < mappa.size.y and y > mappa.punto_del_nodo(in_basso).y:
			in_basso = id
	s.apri_la_scheda(in_basso)
	controlla(finestre.aperta() and mappa.nodo_della_scheda == in_basso, "la scheda si apre, e la mappa sa di quale nodo e")
	var testi := []
	_raccogli(finestre._finestra, testi)
	controlla(Nomi.nodo(String(Albero.nodo_dell_albero(in_basso)["nome"])) in testi, "con il nome del nodo: %s" % [testi])
	s._al_foglio_misurato(560.0)
	controlla(mappa.punto_del_nodo(in_basso).y + mappa.raggio_del_nodo_a_schermo(in_basso) <= mappa.size.y - 560.0,
		"il foglio non copre il nodo toccato: il nodo e a %.0f, il foglio comincia a %.0f" % [mappa.punto_del_nodo(in_basso).y, mappa.size.y - 560.0])
	mappa.riserva_in_basso = 0.0
	for i in 4:
		await prove.process_frame
	controlla(mappa.riserva_in_basso > 100.0, "assestato, il foglio dice la sua altezza: %.0f" % mappa.riserva_in_basso)
	s.apri_la_scheda("idrogeno")
	testi = []
	_raccogli(finestre._finestra, testi)
	controlla(mappa.nodo_della_scheda == "idrogeno" and PaginaDelNodo.di(p, "idrogeno")["titolo"] in testi,
		"la scheda di un altro nodo prende il posto: %s" % [testi])
	finestre.chiudi()
	controlla(s._nodo_aperto == "" and mappa.nodo_della_scheda == "" and is_zero_approx(mappa.riserva_in_basso),
		"chiusa la scheda, la mappa torna com'era")
	# Comprando dal foglio il livello sale e il foglio resta aperto, rifatto.
	s.apri_la_scheda("innesco")
	s.compra("innesco")
	controlla(p.albero.livello("innesco") == 1 and finestre.aperta() and s._nodo_aperto == "innesco",
		"comprando dal foglio il foglio resta aperto")
	s.free()
	finestre.free()


## Durante la run la metallicita del reset cresce, e il bottone della scheda aperta la segue.
func prova_della_scheda_aperta_durante_la_run() -> void:
	var p := _partita_nuova()
	p.al_reset = false
	p.metallicita_spendibile = NumeroGrande.zero()
	var finestre := Finestre.new()
	prove.root.add_child(finestre)
	var s := SchermataAlbero.new(p, finestre)
	s.costruisci()
	s.aggiorna()
	var id := ""
	for n in s.albero.visibili:
		if String(PaginaDelNodo.di(p, n)["bottone"].get("sotto", "")).begins_with("mancano"):
			id = n
			break
	controlla(id != "", "c'e un nodo a cui manca metallicita")
	s.apri_la_scheda(id)
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	s.aggiorna()
	var testi := []
	_raccogli(finestre._piede, testi)
	controlla("ok al reset" in testi, "il bottone dice che adesso basta: %s" % [testi])
	s.free()
	finestre.free()


## Prossimo (R-COS-1931) porta ai nodi da comprare uno dopo l'altro, dall'alto, e ricomincia; la discesa si apre sul primo,
## o, senza niente da comprare, dove la si era lasciata.
func prova_del_bottone_prossimo() -> void:
	var p := _partita_nuova()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(1e6)
	var s := SchermataAlbero.new(p)
	s.costruisci()
	var mappa := s.albero
	mappa.size = Vector2(720.0, 500.0)
	s.aggiorna()
	var comprabili := mappa.comprabili()
	var posizioni := FormaDellAlbero.posizioni()
	controlla(comprabili.size() > 2 and s._prossimo.text == "Prossimo · %d" % comprabili.size(), "il bottone dice quanti sono: %s" % s._prossimo.text)
	controlla(range(1, comprabili.size()).all(func(i): return posizioni[comprabili[i - 1]].y <= posizioni[comprabili[i]].y),
		"dall'alto in basso: %s" % [comprabili])
	var visti := []
	for i in comprabili.size() + 1:
		s.vai_al_prossimo()
		var id: String = comprabili[i % comprabili.size()]
		var y := mappa.punto_del_nodo(id).y
		visti.append(y > 0.0 and y < mappa.size.y)
	controlla(not false in visti, "a ogni tocco il nodo e sullo schermo: %s" % [visti])
	s.torna_in_cima()
	var primo := mappa.punto_del_nodo(comprabili[0]).y
	controlla(primo > 0.0 and primo <= mappa.size.y * Stile.ALTEZZA_DEL_NODO_DI_ARRIVO + 0.5, "la discesa si apre sul primo da comprare: %.0f" % primo)
	p.metallicita_spendibile = NumeroGrande.da(0)
	p.al_reset = false
	p.albero.livelli["idrogeno"] = 1
	s.aggiorna()
	if mappa.comprabili().is_empty():
		controlla(not s._prossimo.visible, "senza niente da comprare il bottone non c'e")
		mappa.mossa = true
		mappa.scorri_a(120.0)
		var lasciata := mappa.scorrimento
		s.torna_in_cima()
		controlla(is_equal_approx(mappa.scorrimento, lasciata), "e la discesa si riapre dove la si era lasciata: %.0f" % mappa.scorrimento)
	s.free()
	AlberoDisegnato.dimentica_il_visto()


## La testa e ferma anche nella misura (R-COS-1932): il nome di ogni zona chiede la stessa altezza e non spinge in
## larghezza. La zona dipende da quanto e alta la mappa, e la mappa da quanto e alta la testa: con un nome piu basso degli
## altri, al confine tra due zone la schermata si rifaceva senza fine e il gioco si bloccava.
func prova_della_testa_che_non_cambia_misura() -> void:
	var s := SchermataAlbero.new(_partita_nuova())
	# Fuori da una scena il tema non arriva da solo, e senza i caratteri del gioco le misure non sono quelle vere.
	s.titolo.add_theme_font_override("font", Stile.carattere_dei_titoli())
	s.titolo.add_theme_font_size_override("font_size", Stile.CARATTERE_TITOLO)
	s.costruisci()
	s.aggiorna()
	var misure := {}
	for accesa in [true, false]:
		for i in ZoneDellAlbero.ZONE.size():
			s.titolo.text = ZoneDellAlbero.nome(i, accesa)
			# Il conto di Godot (get_combined_minimum_size) fuori da una scena resta quello vecchio: si rifa qui.
			misure[s.titolo.get_minimum_size().max(s.titolo.custom_minimum_size)] = s.titolo.text
	controlla(misure.size() == 1 and misure.keys()[0].x == 0.0,
		"il nome di ogni zona chiede la stessa misura, senza larghezza: %s" % [misure])
	s.free()


## La riga Nell'albero di Scegli la stella porta al primo nodo che la classe serve e che si vede chiuso (R-COS-1931).
func prova_del_salto_al_nodo_di_una_classe() -> void:
	var p := _partita_piena()
	for classe in ["intermedia", "massiccia"]:
		var serviti: Array = MiniaturaDellAlbero.nodi_serviti(classe)
		controlla(MiniaturaDellAlbero.primo_da_aprire(p, classe) == "", "%s: con tutto aperto non c'e dove andare" % classe)
		var posizioni := FormaDellAlbero.posizioni()
		var scelti: Array = serviti.slice(0, 2)
		for id in scelti:
			p.albero.livelli.erase(id)
		var visti := scelti.filter(func(id): return p.nodo_visibile(id))
		visti.sort_custom(func(a, b): return posizioni[a].y < posizioni[b].y)
		var primo := MiniaturaDellAlbero.primo_da_aprire(p, classe)
		controlla(not visti.is_empty() and primo == visti[0], "%s: il piu in alto tra i chiusi: %s di %s" % [classe, primo, visti])
		var discesa := _discesa(p)
		discesa.vai_al_nodo(primo)
		var y := discesa.punto_del_nodo(primo).y
		controlla(y > 0.0 and y < discesa.size.y, "%s: la discesa ci arriva: %.0f" % [classe, y])
		discesa.free()
		for id in scelti:
			p.albero.livelli[id] = 1
	AlberoDisegnato.dimentica_il_visto()


## Con gli sfondi semplici il fondo della discesa e un colore pieno (R-GEN-462).
func prova_degli_sfondi_semplici() -> void:
	var prima := RisparmioEnergetico.accese.duplicate()
	RisparmioEnergetico.accese.clear()
	var discesa := _discesa(_partita_nuova())
	controlla(discesa._fondale.visible and discesa._fondale.parte("stella") != null, "di serie il fondo ha gli strati")
	RisparmioEnergetico.accese.append(RisparmioEnergetico.SFONDI_SEMPLICI)
	discesa.aggiorna()
	controlla(not discesa._fondale.visible, "con gli sfondi semplici resta il colore pieno")
	RisparmioEnergetico.accese.assign(prima)
	discesa.free()


## Vero se una parte del fondale, quando si vede, sta al suo posto.
func _parte_ferma(mappa: AlberoDisegnato, nome: String) -> bool:
	var parte := mappa._fondale.parte(nome)
	# I bracci della galassia restano al buio finche non si apre il capitolo 4.
	return parte != null and parte.transform == Transform2D.IDENTITY and (parte.modulate == Color.WHITE
		or nome == "bracci" and parte.modulate == ScenariDeiCapitoli.GALASSIA_AL_BUIO)


## La discesa di una partita che il giocatore guarda, con un ricordo suo e le zone di adesso: cosi parte il passaggio di
## cio che si compra dopo.
func _discesa_guardata(p: Partita) -> AlberoDisegnato:
	var discesa := AlberoDisegnato.new(p)
	discesa.ricordo = AlberoDisegnato.ricordo_vuoto()
	discesa.size = Vector2(720.0, 1100.0)
	discesa.in_scena = func(): return true
	discesa.aggiorna()
	return discesa


## Un clic del mouse, o del dito che arriva come mouse, per le prove del tocco.
func _clic(premuto: bool, dove: Vector2) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = premuto
	e.position = dove
	return e


func _spostamento(dove: Vector2) -> InputEventMouseMotion:
	var e := InputEventMouseMotion.new()
	e.position = dove
	return e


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
	# Le righe passano da TestoConTasselli, che mette i tasselli al posto degli elementi: si confrontano dopo lo stesso
	# passaggio.
	var dette := _testi(Array(PaginaDellaFine.righe_del_capitolo(4)).map(func(t): return Stile.testo(t)))
	var solo_scritte := righe.all(func(r): return r is TestoConTasselli)
	# _testi libera le righe dopo averle lette: ogni elenco si legge una volta sola.
	var scritte := _testi(righe)
	controlla(solo_scritte and scritte == ["Capitolo 4 aperto", Classi.NOMI_DEI_CAPITOLI[4]] + dette,
		"l'annuncio del capitolo 4: il titolo, il nome del capitolo e che cosa porta, senza riquadri: %s" % [scritte])
	var finale := _testi(SchermataAlbero.righe_dell_annuncio({"capitolo": Finale.CAPITOLO, "voci": []}))
	controlla(finale.slice(0, 2) == ["Il finale si apre", Classi.NOMI_DEI_CAPITOLI[Finale.CAPITOLO]],
		"l'annuncio del finale: %s" % [finale])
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
	AlberoDisegnato.dimentica_il_visto()
	# Le prove girano fuori da una scena: la mappa fa come se ci fosse, guardata.
	mappa.in_scena = func(): return true
	mappa.aggiorna()
	controlla(mappa.animazioni.is_empty() and not mappa.ricordo["visto"].is_empty(),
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
	controlla(mappa.animazioni.get("ossigeno", {}).get("tipo") == "apre", "scoperta, l'Ossigeno preso si apre")
	var compaiono := comparsi.all(func(id): return mappa.animazioni[id]["tipo"] == "compare" and mappa.animazioni[id]["attesa"] == AlberoDisegnato.ATTESA_DEL_FIGLIO)
	controlla(not comparsi.is_empty() and compaiono, "il figlio che si vede adesso compare, dopo l'attesa: %s" % [comparsi])
	controlla(is_zero_approx(mappa.aspetto[comparsi[0]]["misura"]) and mappa.parte_della_linea(comparsi[0]) == 0.0,
		"all'inizio il figlio e la sua linea non ci sono ancora")
	controlla(mappa.is_processing(), "l'animazione ridisegna la mappa a ogni fotogramma")
	mappa._process(0.6)
	controlla(mappa.aspetto[comparsi[0]]["misura"] > 0.0, "dopo un poco il figlio cresce")
	controlla(comparsi[0] in mappa._da_rifare(mappa._visti), "se un altro nodo cambia adesso, il figlio a meta si ridisegna")
	mappa._process(5.0)
	controlla(mappa.animazioni.is_empty() and not mappa.is_processing(), "finita l'animazione la mappa si ferma")
	mappa.aggiorna()
	controlla(mappa.animazioni.is_empty(), "una cosa vista non si anima due volte")
	AlberoDisegnato.dimentica_il_visto()
	mappa.free()


## I sette passaggi (R-COS-1935): in una partita pronta a ognuno, il suo nodo si compra, la zona si accende e parte
## quel passaggio; una volta sola.
func prova_dei_sette_passaggi() -> void:
	for n in range(1, 8):
		var p := ProvaDeiPassaggi.partita_pronta(n)
		var id := ProvaDeiPassaggi.nodo_del_passaggio(n)
		var zona := ZoneDellAlbero.STRATI + n - 1
		var mappa := _discesa_guardata(p)
		controlla(mappa.stati.get(id) == AlberoDisegnato.Stato.COMPRABILE and not mappa.accese[zona]
			and not mappa.in_passaggio(), "passaggio %d: %s si vede, da comprare, e la zona e spenta" % [n, id])
		var comprato := not p.prendi_il_tronco([id]).is_empty() if AlberoDegliElementi.del_tronco(id) else p.compra_nodo(id)
		var finiti := [0]
		mappa.passaggio_finito.connect(func(): finiti[0] += 1)
		mappa.aggiorna()
		controlla(comprato and mappa.accese[zona] and mappa.in_passaggio() and mappa._passaggi.numero == n,
			"passaggio %d: comprato %s, parte il suo passaggio" % [n, id])
		for i in 200:
			mappa._process(0.05)
		controlla(not mappa.in_passaggio() and finiti[0] == 1, "passaggio %d: finisce, una volta sola" % n)
		var fermo := FondaleDellaDiscesa.PARTI.all(func(parte):
			return _parte_ferma(mappa, parte[0]) if parte[1] <= n else mappa._fondale.parte(parte[0]) == null)
		controlla(fermo, "passaggio %d: alla fine lo scenario c'e, fermo, e quello di dopo non si vede" % n)
		mappa.aggiorna()
		mappa._visti = {}
		mappa.aggiorna()
		controlla(not mappa.in_passaggio(), "passaggio %d: non parte due volte" % n)
		mappa.free()


## La durata di ognuno sta tra 1 e 2,5 secondi (R-COS-1935), e la vista ci arriva.
func prova_delle_durate_dei_passaggi() -> void:
	controlla(PassaggiDellaDiscesa.DURATE.size() == 7 and PassaggiDellaDiscesa.CENTRI.size() == 7
		and PassaggiDellaDiscesa.DURATE.all(func(d): return d >= 1.0 and d <= 2.5),
		"sette passaggi da 1 a 2,5 secondi")
	for n in range(1, 8):
		var p := ProvaDeiPassaggi.partita_pronta(n)
		var mappa := _discesa_guardata(p)
		var id := ProvaDeiPassaggi.nodo_del_passaggio(n)
		if AlberoDegliElementi.del_tronco(id):
			p.prendi_il_tronco([id])
		else:
			p.compra_nodo(id)
		mappa.aggiorna()
		var passati := 0
		while mappa.in_passaggio() and passati < 200:
			mappa._process(0.05)
			passati += 1
		var secondi := passati * 0.05
		controlla(secondi >= 1.0 and secondi <= 2.5 + PassaggiDellaDiscesa.ARRIVO_PIU_LUNGO + 0.1,
			"passaggio %d: la vista arriva e il passaggio dura quanto deve (%.2f s)" % [n, secondi])
		var centro: float = PassaggiDellaDiscesa.CENTRI[n - 1] * FormaDellAlbero.SCALA
		var dove := (centro - mappa.scorrimento) / mappa.alto_visibile()
		controlla(dove > 0.15 and dove < 0.85, "passaggio %d: cio che si muove sta a schermo (%.2f)" % [n, dove])
		mappa.free()


## Un tocco salta il passaggio (R-COS-1936), e quel tocco non apre niente; anche Prossimo lo salta.
func prova_del_passaggio_saltato() -> void:
	var p := ProvaDeiPassaggi.partita_pronta(2)
	var id := ProvaDeiPassaggi.nodo_del_passaggio(2)
	var mappa := _discesa_guardata(p)
	p.compra_nodo(id)
	mappa.aggiorna()
	var toccati := []
	var finiti := [0]
	mappa.nodo_toccato.connect(func(n): toccati.append(n))
	mappa.passaggio_finito.connect(func(): finiti[0] += 1)
	var dove := mappa.punto_del_nodo(id)
	mappa._gui_input(_clic(true, dove))
	mappa._gui_input(_clic(false, dove))
	controlla(not mappa.in_passaggio() and finiti[0] == 1 and toccati.is_empty(), "il tocco salta il passaggio e non apre niente")
	controlla(mappa._fondale.parte("stella_gialla").transform == Transform2D.IDENTITY, "saltato, lo scenario e finito")
	mappa.free()
	p = ProvaDeiPassaggi.partita_pronta(2)
	mappa = _discesa_guardata(p)
	p.compra_nodo(id)
	mappa.aggiorna()
	mappa.scivola_a(0.0)
	controlla(not mappa.in_passaggio(), "anche uno scorrimento chiesto salta il passaggio")
	mappa.free()
	p = ProvaDeiPassaggi.partita_pronta(2)
	mappa = _discesa_guardata(p)
	p.compra_nodo(id)
	mappa.aggiorna()
	mappa.coperta = func(): return true
	for i in 100:
		mappa._process(0.1)
	controlla(mappa.in_passaggio(), "con una finestra sopra la mappa il passaggio aspetta")
	mappa.coperta = func(): return false
	for i in 100:
		mappa._process(0.1)
	controlla(not mappa.in_passaggio(), "chiusa la finestra il passaggio va avanti fino alla fine")
	mappa.free()


## I passaggi visti stanno nella partita e si salvano (R-COS-1940): un nodo preso nel riepilogo, o prima di chiudere il
## gioco senza aver aperto l'albero, fa partire il passaggio alla prima apertura, una volta sola.
func prova_del_passaggio_salvato() -> void:
	var p := ProvaDeiPassaggi.partita_pronta(1)
	p.prendi_il_tronco(["supernova_da_collasso"])
	var riletta := PartitaInDizionario.da_dizionario(PartitaInDizionario.a_dizionario(p))
	var mappa := _aperta(riletta)
	controlla(mappa.in_passaggio() and mappa._passaggi.numero == 1,
		"preso e non visto: dopo il salvataggio esplode all'apertura")
	mappa.free()
	var dopo := _aperta(PartitaInDizionario.da_dizionario(PartitaInDizionario.a_dizionario(riletta)))
	controlla(not dopo.in_passaggio(), "visto e salvato: non esplode di nuovo")
	dopo.free()


## Un salvataggio di prima non ha i passaggi visti: le zone gia accese non si animano tutte insieme.
func prova_del_passaggio_di_un_salvataggio_di_prima() -> void:
	var p := ProvaDeiPassaggi.partita_pronta(1)
	p.prendi_il_tronco(["supernova_da_collasso"])
	var d := PartitaInDizionario.a_dizionario(p)
	d.erase("passaggi_visti")
	var mappa := _aperta(PartitaInDizionario.da_dizionario(d))
	controlla(not mappa.in_passaggio(), "una stella esplosa in un salvataggio di prima non esplode di nuovo")
	mappa.free()


## La zona dei Destini stellari e il suo passaggio arrivano con la prima delle due stelle, anche la sola molto massiccia,
## e il passaggio parte una volta sola.
func prova_della_zona_con_la_sola_molto_massiccia() -> void:
	var p := ProvaDeiPassaggi.partita_pronta(2)
	controlla(p.albero.livello("stella_molto_massiccia") == 0 and p.albero.livello("buco_nero_stellare") == 0,
		"nella partita pronta al passaggio 2 la molto massiccia e il suo buco nero sono da comprare")
	var mappa := _discesa_guardata(p)
	var zona := ZoneDellAlbero.STRATI + 1
	controlla(not mappa.accese[zona], "senza nessuna delle due stelle la zona e spenta")
	controlla(p.compra_nodo("stella_molto_massiccia"), "comprata la sola molto massiccia")
	mappa.aggiorna()
	controlla(mappa.accese[zona] and mappa.in_passaggio(), "la zona si accende, con il suo passaggio")
	controlla(ProvaDeiPassaggi.nodo_del_passaggio(2) in AlberoDegliElementi.passaggi_aperti(p.albero),
		"e in un salvataggio di prima conta come gia vista")
	mappa.salta_il_passaggio()
	controlla(p.compra_nodo("stella_di_massa_intermedia"), "poi l'intermedia")
	mappa.aggiorna()
	controlla(not mappa.in_passaggio(), "che non lo fa ripartire")
	mappa.free()


## Nella stella gli strati sono cinque, con il neon e il magnesio dentro il Carbonio e ossigeno (R-COS-2133).
func prova_dei_cinque_strati() -> void:
	var strati := ZoneDellAlbero.ZONE.slice(0, ZoneDellAlbero.STRATI).map(func(z): return z["id"])
	controlla(strati == ["idrogeno", "elio", "carbonio_e_ossigeno", "silicio", "ferro"],
		"gli strati della stella: %s" % str(strati))
	controlla(ZoneDellAlbero.zona_del_nodo("neon") == 2 and ZoneDellAlbero.zona_del_nodo("magnesio") == 2,
		"il neon e il magnesio stanno nel Carbonio e ossigeno")
	# L'elenco della logica, per i salvataggi di prima, e quello delle zone sono lo stesso.
	var aperte := ZoneDellAlbero.ZONE.slice(ZoneDellAlbero.STRATI).map(func(z): return z["apre"])
	controlla(aperte == AlberoDegliElementi.NODI_DEI_PASSAGGI, "i nodi dei passaggi: %s" % str(aperte))


## La stella (R-COS-1935, R-COS-2133): intera prima della Supernova da collasso; durante il passaggio la meta di sotto c'e
## ancora, e si rompe; dopo non c'e piu.
func prova_del_nucleo() -> void:
	var p := ProvaDeiPassaggi.partita_pronta(1)
	var mappa := _discesa_guardata(p)
	var sotto := mappa._fondale.parte("sotto")
	controlla(sotto.visible and mappa._fondale.parte("raggi") == null, "prima la stella e intera")
	p.prendi_il_tronco(["supernova_da_collasso"])
	mappa.aggiorna()
	controlla(mappa.in_passaggio() and sotto.visible, "durante il passaggio la meta di sotto c'e ancora")
	mappa._passaggi.muovi(1.0)
	controlla(sotto.modulate.a == 0.0 and _parte_ferma(mappa, "raggi"), "alla fine si e rotta, e i raggi sono al loro posto")
	mappa.salta_il_passaggio()
	controlla(not sotto.visible and mappa._fondale.parte("raggi") != null, "dopo la stella e aperta")
	mappa.free()


## Nel passaggio 1 il nucleo crolla, sempre piu in fretta, e sotto il lampo al suo posto compare la stella di neutroni
## (R-COS-2133, R-COS-2135): prima il nodo che apre la stella e ancora il suo cristallo.
func prova_del_crollo_e_della_stella_di_neutroni() -> void:
	var nodo := FormaDellAlbero.NODO_CHE_APRE_LA_STELLA
	var aperto := AlberoDisegnato.Stato.APERTO
	controlla(SolidiDellAlbero.forma(nodo, aperto, true) != SolidiDellAlbero.forma(nodo, aperto, false),
		"la stella di neutroni non e il cristallo del nodo")
	var p := ProvaDeiPassaggi.partita_pronta(1)
	var mappa := _discesa_guardata(p)
	p.prendi_il_tronco([nodo])
	mappa.aggiorna()
	var nucleo := mappa._fondale.parte("nucleo")
	controlla(mappa.prima_del_lampo(), "prima del crollo la stella di neutroni non c'e")
	var quote := [0.0, 0.5, 0.99].map(func(q):
		mappa._passaggi.muovi(q * PassaggiDellaDiscesa.CROLLO / PassaggiDellaDiscesa.DURATE[0])
		return nucleo.transform.get_scale().x)
	controlla(quote[0] == 1.0 and quote[2] < 0.2, "in 0,35 secondi il nucleo crolla: %s" % [quote])
	controlla(quote[0] - quote[1] < quote[1] - quote[2], "sempre piu in fretta: %s" % [quote])
	mappa._passaggi.in_arrivo = false
	mappa._passaggi.avanza(PassaggiDellaDiscesa.CROLLO + 0.05)
	controlla(nucleo.modulate.a == 0.0 and not mappa.prima_del_lampo(), "sotto il lampo resta la stella di neutroni")
	mappa.salta_il_passaggio()
	controlla(not mappa.prima_del_lampo() and not nucleo.visible, "e ci resta, senza il nucleo")
	var dati := FondaleDellaDiscesa.STELLA
	var di_ferro := 0
	for f in dati.strato.size():
		di_ferro += int(dati.strato[f] == dati.ultimo_strato)
	var nel_nucleo := 0
	for fascia in mappa._fondale._stella._fasce:
		if fascia["disegno"].get_parent() == nucleo:
			nel_nucleo += fascia["facce"].size()
	controlla(di_ferro > 0 and nel_nucleo == di_ferro, "il nucleo e tutto il ferro: %d facce su %d" % [nel_nucleo, di_ferro])
	mappa.free()


## I nomi e i prezzi sotto i nodi che si comprano: ogni coppia di nodi si puo vedere insieme, e nessuna scritta copre
## quella di un altro, ne esce dai lati (ScritteDellaDiscesa.NOMI_SPOSTATI).
func prova_dei_nomi_che_non_si_toccano() -> void:
	var p := Partita.new()
	var riquadri := {}
	for id: String in FormaDellAlbero.posizioni():
		riquadri[id] = []
		for s in ScritteDellaDiscesa.disposizione(id, ScritteDellaDiscesa.nome_sotto(id),
				ScritteDellaDiscesa.prezzo_sotto(p, id))["pezzi"]:
			var paragrafo: TextParagraph = s["paragrafo"]
			var larga := 0.0
			for i in paragrafo.get_line_count():
				larga = maxf(larga, paragrafo.get_line_width(i))
			var r := Rect2(s["dove"] + Vector2((paragrafo.width - larga) / 2.0, 0.0), Vector2(larga, paragrafo.get_size().y))
			controlla(r.position.x > 0.0 and r.end.x < FormaDellAlbero.LARGHEZZA, "%s: il nome sta nei lati: %s" % [id, r])
			# Sopra e sotto le lettere un riquadro ha un poco di vuoto.
			riquadri[id].append(r.grow_individual(0.0, -2.0, 0.0, -2.0))
	var ids := riquadri.keys()
	var toccati := []
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			if riquadri[ids[i]].any(func(a): return riquadri[ids[j]].any(func(b): return a.intersects(b))):
				toccati.append([ids[i], ids[j]])
	controlla(toccati.is_empty(), "nessun nome sopra un altro: %s" % [toccati])


## La roccia gia divisa nei suoi file (RocciaScavata) e cio da cui viene adesso: se cambiano un nodo, una galleria, uno strato o un
## colore, va rifatta con prova_a_mano/scava_la_roccia.gd.
func prova_della_roccia_scavata() -> void:
	controlla(ScavaLaRoccia.e_aggiornata(ScavaLaRoccia.numeri_dei_file()), "gli scavi stanno dove sono i nodi")
	# L'ultima cifra, che cambia da un sistema all'altro, non conta; un passo di colore o un nodo spostato si.
	for scarto: Array in [[0.0005, true], [1.0 / 255.0, false], [0.5, false]]:
		var mossi := ScavaLaRoccia.da_cui_viene_adesso()
		mossi[-1] += scarto[0]
		controlla(ScavaLaRoccia.e_aggiornata(mossi) == scarto[1], "con %s in piu la roccia va ancora bene: %s" % scarto)


## La roccia della stella cambia con cio che si apre: uno strato acceso e uno scavo in piu rifanno le loro fasce, e a
## partita ferma non si rifa niente.
func prova_della_roccia_che_si_accende() -> void:
	var roccia := RocciaDellaDiscesa.new(FondaleDellaDiscesa.STELLA)
	var spenti := [false, false, false, false, false, false]
	roccia.metti({}, {}, spenti)
	var prima := roccia._fasce.map(func(f): return f["disegno"].mesh)
	roccia.metti({}, {}, spenti)
	controlla(roccia._fasce.map(func(f): return f["disegno"].mesh) == prima, "a partita ferma nessuna fascia si rifa")
	roccia.metti({"elio": true}, {}, spenti)
	var rifatte := range(prima.size()).filter(func(i): return roccia._fasce[i]["disegno"].mesh != prima[i])
	controlla(rifatte.size() > 0 and rifatte.size() < prima.size() / 2, "uno scavo nuovo rifa solo le sue: %d su %d" % [rifatte.size(), prima.size()])
	roccia.metti({"elio": true}, {}, [true, false, false, false, false, false])
	controlla(roccia._fasce[0]["disegno"].mesh != prima[0], "uno strato acceso rifa le sue fasce")
	roccia.free()


## La mappa di una partita appena aperta nella scena, dove il giocatore la guarda.
func _aperta(p: Partita) -> AlberoDisegnato:
	AlberoDisegnato.dimentica_il_visto()
	var mappa := AlberoDisegnato.new(p)
	mappa.size = Vector2(720.0, 1100.0)
	mappa.in_scena = func(): return true
	mappa.aggiorna()
	return mappa


## Con le animazioni ridotte il passaggio finisce al primo fotogramma, con la vista li; i grani stanno fermi.
func prova_dei_passaggi_con_le_animazioni_ridotte() -> void:
	var prima := RisparmioEnergetico.accese.duplicate()
	RisparmioEnergetico.accese.assign([RisparmioEnergetico.ANIMAZIONI_RIDOTTE])
	var p := ProvaDeiPassaggi.partita_pronta(3)
	var mappa := _discesa_guardata(p)
	p.compra_nodo(ProvaDeiPassaggi.nodo_del_passaggio(3))
	mappa.aggiorna()
	for i in 3:
		mappa._process(0.02)
	controlla(not mappa.in_passaggio(), "con le animazioni ridotte il passaggio e gia finito")
	controlla(mappa._correnti._filoni.all(func(f): return f.materiale.get_shader_parameter("velocita") == 0.0),
		"e i filoni stanno fermi")
	RisparmioEnergetico.accese.assign(prima)
	mappa.aggiorna()
	controlla(mappa._correnti._filoni.all(func(f): return f.materiale.get_shader_parameter("velocita") > 0.0),
		"accese di nuovo, i filoni scorrono")
	mappa.free()


## Si disegnano solo i filoni a schermo, e solo quelli che ci sono.
func prova_delle_correnti() -> void:
	var p := _partita_nuova()
	var mappa := _discesa(p)
	controlla(mappa._correnti.a_schermo() == 0, "in una partita nuova non c'e nessun filone")
	mappa.free()
	p = _partita_piena()
	mappa = _discesa(p)
	mappa.scorri_a(0.0)
	var in_cima := mappa._correnti.a_schermo()
	mappa.mossa = true
	mappa.scorri_a(ZoneDellAlbero.cima(ZoneDellAlbero.STRATI + 1))
	var al_capitolo_2 := mappa._correnti.a_schermo()
	controlla(al_capitolo_2 > in_cima and al_capitolo_2 < FormaDellAlbero.FILONI.size(),
		"si disegnano i filoni che passano a schermo: %d in cima, %d al capitolo 2" % [in_cima, al_capitolo_2])
	var nastro := CorrentiDellaDiscesa.nastro(PackedVector2Array([Vector2.ZERO, Vector2(10.0, 0.0), Vector2(10.0, 10.0)]), 2.0)
	var dati := nastro.surface_get_arrays(0)
	controlla(dati[Mesh.ARRAY_VERTEX].size() == 6 and dati[Mesh.ARRAY_TEX_UV][4].x == 20.0,
		"il nastro di un filone sa quanta strada c'e da un capo")
	mappa.free()


## Un filo che si stacca da un filone comincia come polvere della scia, che si stringe nel filo: cosi si vede da dove
## viene. Senza la scia (il suo nodo di partenza chiuso) e un filo intero, di un colore solo.
func prova_dei_fili_che_si_staccano() -> void:
	var mappa := _discesa(_partita_piena())
	var storti := []
	for id: String in FormaDellAlbero.STACCHI:
		var punti: PackedVector2Array = mappa._legami._punti(id)
		var colori: PackedColorArray = mappa._legami.colori_del_filo(id, punti)
		var scia: Array = FormaDellAlbero.filoni().filter(func(f): return _sta_sulla_strada(punti[0], f["punti"]))
		var polvere: CorrentiDellaDiscesa.Filone = mappa._correnti._diramazioni.get(id)
		if scia.is_empty() or polvere == null or not polvere.esiste or colori[0].a > 0.01 \
				or not colori[-1].is_equal_approx(Stile.C_FILO_APERTO) \
				or not Color(polvere.materiale.get_shader_parameter("colore"), 1.0).is_equal_approx(scia[0]["colore"]) \
				or not _si_stringe(polvere, punti[0]):
			storti.append(id)
	controlla(storti.is_empty(), "ogni filo staccato comincia in polvere e finisce filo: %s" % [storti])
	var del_sodio: CorrentiDellaDiscesa.Filone = mappa._correnti._diramazioni["sodio"]
	mappa.animazioni = {"sodio": {"tipo": "compare", "attesa": 0.0}}
	mappa.tempo = 0.0
	mappa._ridisegna(["sodio"])
	var appena: float = del_sodio.materiale.get_shader_parameter("fino")
	mappa.tempo = 1.0
	mappa._ridisegna(["sodio"])
	controlla(appena < del_sodio.lunga and is_equal_approx(del_sodio.materiale.get_shader_parameter("fino"), del_sodio.lunga),
		"mentre un nodo compare la polvere cresce con il suo filo: %.0f di %.0f" % [appena, del_sodio.lunga])
	mappa.free()
	var p := _partita_piena()
	p.albero.livelli["raffreddamento_del_gas"] = 0
	mappa = _discesa(p)
	var colori: PackedColorArray = mappa._legami.colori_del_filo("nube_troppo_piccola",
		mappa._legami._punti("nube_troppo_piccola"))
	var polvere: CorrentiDellaDiscesa.Filone = mappa._correnti._diramazioni.get("nube_troppo_piccola")
	controlla(Array(colori).all(func(c): return c == colori[0]) and (polvere == null or not polvere.esiste),
		"senza la sua scia il filo staccato e intero e senza polvere")
	mappa.free()


## Vero se la polvere di una diramazione parte dall'inizio del filo ed e piu larga li che in fondo.
func _si_stringe(polvere: CorrentiDellaDiscesa.Filone, inizio: Vector2) -> bool:
	var vertici: PackedVector2Array = polvere.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var in_cima := vertici[0].distance_to(vertici[1])
	var in_fondo := vertici[-2].distance_to(vertici[-1])
	return ((vertici[0] + vertici[1]) / 2.0).distance_to(inizio) < 1.0 and in_cima > in_fondo * 1.5


## Vero se un punto sta su una strada, entro lo spessore di un filo (a parte i pezzi tagliati da un filo dal getto).
func _sta_sulla_strada(punto: Vector2, strada: PackedVector2Array) -> bool:
	for i in range(1, strada.size()):
		if Geometry2D.get_closest_point_to_segment(punto, strada[i - 1], strada[i]).distance_to(punto) < 12.0:
			return true
	return false


## Un filone che confluisce in un altro, se l'altro non c'e, continua sulla sua strada fino al proprio arrivo: nessuna scia
## finisce a meta. Se l'altro c'e, si ferma dove lo incontra.
func prova_delle_scie_che_confluiscono() -> void:
	var nana := "nana_bianca_di_carbonio_e_ossigeno"
	var i := 0
	while FormaDellAlbero.FILONI[i]["da"] != nana:
		i += 1
	var arrivo: float = FormaDellAlbero.posizioni()["capitolo_3_coppie_ed_esplosioni"].y
	var fine_sua: float = FormaDellAlbero.filoni()[i]["punti"][-1].y
	for con_l_ospite in [false, true]:
		var p := _partita_piena()
		p.albero.livelli["capitolo_3_coppie_ed_esplosioni"] = 0
		if not con_l_ospite:
			p.albero.livelli["stella_di_neutroni"] = 0
		var mappa := _discesa(p)
		var filone: CorrentiDellaDiscesa.Filone = mappa._correnti._filoni[i]
		var fino: float = filone.materiale.get_shader_parameter("fino")
		var si_vede := _fin_dove(filone, fino)
		if con_l_ospite:
			controlla(absf(si_vede - fine_sua) < 24.0,
				"con la scia della stella di neutroni, quella della nana bianca si ferma dove la incontra: %.0f" % si_vede)
		else:
			controlla(filone.esiste and si_vede > arrivo - 24.0,
				"senza, continua fino al capitolo 3: si vede fino a %.0f, il capitolo sta a %.0f" % [si_vede, arrivo])
		mappa.free()
	var della_sfera := PassaggiDellaDiscesa.filone(nana, "capitolo_3_coppie_ed_esplosioni")
	controlla(absf(della_sfera[-1].y * FormaDellAlbero.SCALA - arrivo) < 1.0,
		"nel passaggio del capitolo 3 la sfera della nana bianca arriva alla porta: %s" % [della_sfera[-1]])


## La y piu bassa del nastro di un filone che si vede, fino alla strada "fino".
func _fin_dove(filone: CorrentiDellaDiscesa.Filone, fino: float) -> float:
	var dati := filone.mesh.surface_get_arrays(0)
	var y := -INF
	for k in dati[Mesh.ARRAY_VERTEX].size():
		if dati[Mesh.ARRAY_TEX_UV][k].x <= fino + 0.5:
			y = maxf(y, dati[Mesh.ARRAY_VERTEX][k].y)
	return y


## I testi di un elenco di righe, in profondita: i TestoConTasselli e i bottoni a due righe. Poi le righe si liberano:
## fuori da una scena nessuno lo farebbe.
func _testi(righe: Array) -> Array:
	var testi := []
	for r in righe:
		_raccogli(r, testi)
		r.free()
	return testi


## I testi del foglio di un nodo, righe e bottone, con i rimandi.
func _foglio(p: Partita, id: String) -> Array:
	var pezzi := SchedaDelNodo.pezzi(p, id, func(_x): pass, func(_a, _v): pass)
	var righe: Array = [pezzi["testa"]] + pezzi["righe"]
	if pezzi["fondo"] != null:
		righe.append(pezzi["fondo"])
	return _testi(righe)


## Vero se un testo di un elenco di testi ha il pezzo dato.
func _con_il_numero(testi: Array, pezzo: String) -> bool:
	for t in testi:
		if pezzo in String(t):
			return true
	return false


func _raccogli(n: Node, testi: Array) -> void:
	if n is Label or n is TestoConTasselli or (n is Button and n.text != ""):
		testi.append(String(n.text))
	for figlio in n.get_children():
		_raccogli(figlio, testi)


## La scheda di un elemento dice il conto del suo processo (R-COS-1887).
func prova_dei_conti_dei_processi() -> void:
	var scheda := _foglio(_partita_nuova(), "carbonio")
	controlla(_con_il_numero(scheda, Nomi.nodo("Big Bang e fusione") + ", ") and _con_il_numero(scheda, "elementi su 18"),
		"il foglio del carbonio dice il suo processo e quanti elementi ha: %s" % [scheda])


## Un tocco: il dito che si appoggia e si alza nello stesso punto, come arriva alla mappa.
func _tocca(mappa: AlberoDisegnato, dove: Vector2) -> void:
	mappa._gui_input(_clic(true, dove))
	mappa._gui_input(_clic(false, dove))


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
	var scheda := _foglio(p, "ossigeno")
	controlla("✦ 1" in scheda, "il foglio dell'Ossigeno pronto ha il suo prezzo: %s" % [scheda])
	controlla(_con_il_numero(scheda, Nomi.nel_testo(TestiDellAlbero.RUOLI_DEL_TRONCO["ossigeno"])), "e dice il suo ruolo vero")
	s.compra("ossigeno")
	controlla(AlberoDegliElementi.aperto(p.albero, "ossigeno") and not s._nuova_stella.disabled, "preso l'Ossigeno, Nuova stella si accende")
	p.albero.livelli["zolfo"] = 1
	var zolfo := _foglio(p, "zolfo")
	# Il foglio dello Zolfo dice il numero di prima e quello di dopo (R-COS-1850, prompt 124), con lo Zolfo chiuso o aperto:
	# con lo zolfo l'innesco chiede 200 x 0,5 = 100 (il carbonio e l'ossigeno non lo toccano, R-COS-1846).
	controlla(Nomi.nel_testo("Innesco con meno idrogeno") in zolfo and "200" in zolfo and "100" in zolfo,
		"il foglio dello Zolfo dice che cosa fa, il prima e il dopo: %s" % [zolfo])

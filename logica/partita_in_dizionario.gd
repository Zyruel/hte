class_name PartitaInDizionario
extends RefCounted
## La partita come dizionario di numeri e testi, da scrivere in JSON, e la partita riletta da un dizionario: il
## salvataggio (salvataggio.gd) e il codice della partita (codice_della_partita.gd) passano da qui. Sta in un
## file suo perche partita.gd non superi gli 80 KB (R-GEN-365, A-GEN-099, scelta di design: "Spazio per i capitoli"):
## qui le funzioni mettono "p." davanti a cio che e della partita.
##
## Sono funzioni "static", come quelle di offline.gd: non hanno uno stato loro. La partita ha a_dizionario e
## da_dizionario, che chiamano queste: la vista e le prove passano di li.
## Da qui si chiamano anche _intera e _apri_il_capitolo_3 della partita: in GDScript il trattino basso dice "di uso
## interno", non chiude la funzione, e restano nella partita perche le usa anche la run.


## La versione del salvataggio. La 2 e quella dell'albero degli elementi (R-COS-1454): un salvataggio di versione 1 non
## si converte, si mette da parte, e la partita riparte da zero (Salvataggio.carica).
const VERSIONE := 2


## Vero se il salvataggio e di prima dell'albero degli elementi (R-COS-1454): versione 1, o senza versione.
static func di_prima_dell_albero(d: Dictionary) -> bool:
	return int(d.get("versione", 1)) < VERSIONE


## Tutta la partita come dizionario di numeri e testi, da scrivere in JSON.
static func a_dizionario(p: Partita) -> Dictionary:
	var d := {
		"versione": VERSIONE,
		# La raccolta automatica degli eventi ha un livello solo (R-COS-2176): chi non ha la chiave e di prima.
		"raccolta_a_un_livello": true,
		# Gli automatismi si comprano uno alla volta (R-COS-2271): chi non ha la chiave e di prima.
		"automatismi_a_gradini": true,
		"interruttori_spenti": p.automatismi_spenti.duplicate(),
		"fase": int(p.fase),
		"idrogeno_dei_tap": p.idrogeno_dei_tap,
		"livelli": p.livelli.duplicate(),
		"avviso": p.avviso,
		"secondi_di_run": p.secondi_di_run,
		"numero_run": p.numero_run,
		"vista_della_run": p.vista_della_run,
		"gesto_insegnato": p.gesto_insegnato,
		"metallicita_totale": p.metallicita_totale.a_dizionario(),
		"metallicita_spendibile": p.metallicita_spendibile.a_dizionario(),
		"prodotto": _dizionario_di_numeri(p.prodotto),
		"speso": _dizionario_di_numeri(p.speso),
		"speso_dal_generatore": p.speso_dal_generatore.map(func(x): return x.a_dizionario()),
		"elementi_totali": _dizionario_di_numeri(p.elementi_totali),
		"elementi_spesi": _dizionario_di_numeri(p.elementi_spesi),
		"barra": p.barra.a_dizionario(),
		"album": p.album.a_dizionario(),
		"albero": p.albero.a_dizionario(),
		"al_reset": p.al_reset,
		"fine_della_run": p.fine_della_run.duplicate(true),
		"morte_rossa_detta": p.morte_rossa_detta,
		"secondi_all_accensione": p.secondi_all_accensione,
		"metallicita_all_accensione": p.metallicita_all_accensione.a_dizionario(),
		"resto_venti": p.resto_venti,
		"dalle_righe": _dizionario_di_numeri(p.dalle_righe),
		"achievement": p.achievement.a_dizionario(),
		"bonus_della_run": p.bonus_della_run.duplicate(),
		"achievement_della_run": p.achievement_della_run.map(func(a): return _achievement_a_dizionario(a)),
		"idrogeno_alla_run_dopo": p.idrogeno_alla_run_dopo.a_dizionario(),
		"scorta": _dizionario_di_numeri(p.scorta),
		"elio_dal_litio": p.elio_dal_litio.a_dizionario(),
		"prodotto_dal_generatore": p.prodotto_dal_generatore.map(func(x): return x.a_dizionario()),
		"voci_dei_venti": p.voci_dei_venti.duplicate(),
		"eventi": p.eventi.a_dizionario(),
		"tocco": p.tocco.a_dizionario(),
		"classe": p.classe,
		"secondi_all_avviso": p.secondi_all_avviso,
		"ultime_durate": p.ultime_durate.duplicate(),
		"resti": p.resti.duplicate(),
		"compagno": p.compagno.a_dizionario(),
		"capitolo_aperto": p.capitolo_aperto,
		"capitolo_2_da_annunciare": p.capitolo_2_da_annunciare,
		"processi_annunciati": p.processi_annunciati.duplicate(),
		"passaggi_visti": p.passaggi_visti.duplicate(),
		"banco": p.banco.a_dizionario(),
		"prologo": p.prologo.a_dizionario(),
		"censimento": p.censimento.a_dizionario(),
		"ragnatela": p.ragnatela.a_dizionario(),
		"finale": p.finale.a_dizionario(),
		"metalli_trattenuti": p.metalli_trattenuti,
		"disco": p.disco.a_dizionario(),
		"run_del_sole": p.run_del_sole.a_dizionario(),
		"e_la_run_del_sole": p.e_la_run_del_sole,
		"sole_fatto": p.sole_fatto,
		"classe_prima_del_sole": p.classe_prima_del_sole,
		"voci_della_run_del_sole": p.voci_della_run_del_sole.duplicate(),
		"chiusura_del_sole": p.chiusura_del_sole,
		"pagina_fissa": p.pagina_fissa.duplicate(),
		"eta_della_pagina": p.eta_della_pagina,
		"isotopi_del_sole_all_arrivo": p.isotopi_del_sole_all_arrivo.duplicate(),
		"polvere_della_chiusura_del_sole": p.polvere_della_chiusura_del_sole,
		"polvere_dal_sole": p.polvere_dal_sole,
		"scala_della_polvere_del_sole": RunDelSole.SCALA_DELLA_POLVERE,
		"tavola": {"vista": p.tavola_vista.duplicate(), "ultimo": p.tavola_ultimo},
	}
	return d


## L'ordine dei passi conta: alcuni leggono cio che i passi prima hanno gia messo nella partita.
static func da_dizionario(d: Dictionary) -> Partita:
	var p := Partita.new()
	_leggi_la_run(p, d)
	_leggi_album_e_achievement(p, d)
	_leggi_scorte_e_classe(p, d)
	_leggi_i_capitoli(p, d)
	_leggi_il_sole(p, d)
	_completa_il_caricamento(p, d)
	return p


## La run di adesso e i contatori: livelli, metallicita, elementi.
static func _leggi_la_run(p: Partita, d: Dictionary) -> void:
	p.fase = int(d.get("fase", 0)) as Partita.Fase
	p.idrogeno_dei_tap = float(d.get("idrogeno_dei_tap", 0.0))
	var salvati: Array = d.get("livelli", [])
	for k in mini(salvati.size(), p.livelli.size()):
		p.livelli[k] = int(salvati[k])
	p.avviso = bool(d.get("avviso", false))
	p.secondi_di_run = float(d.get("secondi_di_run", 0.0))
	p.numero_run = int(d.get("numero_run", 1))
	# La Run a due viste (R-COS-1979): un salvataggio di prima si apre sulla vista stella, e con almeno un reset il gesto
	# conta come imparato, perche chi ha gia giocato non va portato negli strati da solo (R-COS-1978).
	p.vista_della_run = int(d.get("vista_della_run", 0))
	p.gesto_insegnato = bool(d.get("gesto_insegnato", p.numero_run > 1))
	# Un salvataggio di prima della 1.1.5 puo avere 3,9999999999999996 al posto di 4: si riporta all'intero.
	p.metallicita_totale = Partita._intera(NumeroGrande.da_dizionario(d.get("metallicita_totale", {})))
	p.metallicita_spendibile = Partita._intera(NumeroGrande.da_dizionario(d.get("metallicita_spendibile", {})))
	# Un salvataggio di prima non ha la metallicita dell'accensione: a stella accesa vale il totale che ha.
	if d.has("metallicita_all_accensione"):
		p.metallicita_all_accensione = NumeroGrande.da_dizionario(d["metallicita_all_accensione"])
	elif p.fase == Partita.Fase.ACCESA:
		p.metallicita_all_accensione = p.metallicita_totale
	p.prodotto = _numeri_da_dizionario(d.get("prodotto", {}))
	p.speso = _numeri_da_dizionario(d.get("speso", {}))
	var spese: Array = d.get("speso_dal_generatore", [])
	for k in mini(spese.size(), p.speso_dal_generatore.size()):
		p.speso_dal_generatore[k] = NumeroGrande.da_dizionario(spese[k])
	p.elementi_totali = _numeri_da_dizionario(d.get("elementi_totali", {}))
	# Un salvataggio di prima dei consumi non li ha: nessun elemento speso (R-COS-1894).
	p.elementi_spesi = _numeri_da_dizionario(d.get("elementi_spesi", {}))


## La barra, gli album, l'albero, gli achievement, gli eventi e il tocco.
static func _leggi_album_e_achievement(p: Partita, d: Dictionary) -> void:
	p.barra = VociDellaBarra.da_dizionario(d.get("barra", {}))
	p.album = Album.da_dizionario(d.get("album", {}))
	p.albero = Albero.da_dizionario(d.get("albero", {}))
	p.al_reset = bool(d.get("al_reset", false))
	p.fine_della_run = PaginaDellaFine.aggiornata((d.get("fine_della_run", {}) as Dictionary).duplicate(true))
	p.morte_rossa_detta = bool(d.get("morte_rossa_detta", false))
	p.secondi_all_accensione = float(d.get("secondi_all_accensione", 0.0))
	p.resto_venti = float(d.get("resto_venti", 0.0))
	p.dalle_righe = _numeri_da_dizionario(d.get("dalle_righe", {}))
	p.achievement = Achievement.da_dizionario(d.get("achievement", {}))
	p.achievement_della_run = Array(d.get("achievement_della_run", [])).map(
		func(a): return _achievement_da_dizionario(a))
	if d.has("idrogeno_alla_run_dopo"):
		p.idrogeno_alla_run_dopo = NumeroGrande.da_dizionario(d["idrogeno_alla_run_dopo"])
	p.voci_dei_venti = Array(d.get("voci_dei_venti", []))
	if d.has("eventi"):
		p.eventi = Eventi.da_dizionario(d["eventi"])
	if d.has("tocco"):
		p.tocco = Tocco.da_dizionario(d["tocco"])
	# Un salvataggio di prima della 0.6: la prima run e finita se c'e stato un reset, e le caselle della
	# Tavola sono quelle degli elementi gia prodotti.
	var album_salvato: Dictionary = d.get("album", {})
	if not album_salvato.has("prima_run"):
		p.album.prima_run = p.numero_run == 1
	if not album_salvato.has("elementi_visti"):
		for elemento in p.elementi_totali.keys() + p.prodotto.keys():
			if not elemento in p.album.elementi_visti:
				p.album.elementi_visti.append(elemento)


## Le scorte per la run, la classe, le durate e i resti delle stelle chiuse.
static func _leggi_scorte_e_classe(p: Partita, d: Dictionary) -> void:
	p.scorta = _numeri_da_dizionario(d.get("scorta", {}))
	# Un salvataggio di prima della 1.1.7 non ha la scorta del litio: zero.
	if d.has("elio_dal_litio"):
		p.elio_dal_litio = NumeroGrande.da_dizionario(d["elio_dal_litio"])
	var prodotti: Array = d.get("prodotto_dal_generatore", [])
	for k in mini(prodotti.size(), p.prodotto_dal_generatore.size()):
		p.prodotto_dal_generatore[k] = NumeroGrande.da_dizionario(prodotti[k])
	# La classe della run. Un salvataggio di prima della 2.1.0 non ce l'ha: la stella massiccia.
	p.classe = String(d.get("classe", Classi.MASSICCIA))
	if not Classi.PROFILI.has(p.classe):
		p.classe = Classi.MASSICCIA
	p.secondi_all_avviso = float(d.get("secondi_all_avviso", p.secondi_di_run if p.avviso else 0.0))
	var durate: Dictionary = d.get("ultime_durate", {})
	for c in durate:
		p.ultime_durate[c] = float(durate[c])
	if d.has("resti"):
		p.resti = Array(d["resti"])
	else:
		for i in p.numero_run - 1:
			p.resti.append("stella di neutroni")


## I capitoli dal 3 in poi e cio che vive con loro, piu il prologo, il banco e cio che il giocatore ha gia visto.
static func _leggi_i_capitoli(p: Partita, d: Dictionary) -> void:
	# Il capitolo 3: una partita di prima della 2.3.0 che ha gia i tre resti e la soglia lo apre qui.
	if d.has("compagno"):
		p.compagno = Compagno.da_dizionario(d["compagno"])
	p.capitolo_aperto = capitolo_aperto_del_salvataggio(d)
	# Un salvataggio di prima non ha la chiave. Con la sola stella di massa intermedia il capitolo 2 era chiuso: la sua
	# pagina deve ancora arrivare. Con la molto massiccia il giocatore e nel capitolo 2 da tempo.
	p.capitolo_2_da_annunciare = bool(d["capitolo_2_da_annunciare"]) if d.has("capitolo_2_da_annunciare") \
		else AlberoDegliElementi.classe_aperta(p.albero, Classi.INTERMEDIA) \
			and not AlberoDegliElementi.classe_aperta(p.albero, Classi.MOLTO_MASSICCIA)
	# I processi gia annunciati (R-COS-1892): un salvataggio di prima non ha la chiave, e i processi che ha gia completi non si
	# annunciano come nuovi.
	p.processi_annunciati = (d["processi_annunciati"] as Array).duplicate() if d.has("processi_annunciati") \
		else EffettiDegliElementi.processi_completi(p.albero)
	# I passaggi della discesa gia visti (R-COS-1940): un salvataggio di prima non ha la chiave, e le zone che ha gia accese
	# non si animano tutte insieme.
	p.passaggi_visti = (d["passaggi_visti"] as Array).duplicate() if d.has("passaggi_visti") \
		else AlberoDegliElementi.passaggi_aperti(p.albero)
	p.banco = Banco.da_dizionario(d.get("banco", {}))
	# Un salvataggio di prima del bonus per sempre delle Fusioni, con la run gia partita: la run lo prende adesso. La
	# spinta che aspettava non va persa: le sue Fusioni sono nelle copie dell'album.
	if not d.get("banco", {}).has("bonus_delle_fusioni_della_run"):
		p.banco.alla_partenza_della_run(p)
	# Il prologo (R-GEN-422): un salvataggio di una versione senza prologo non ha la sua chiave. Quella partita il
	# prologo lo ha gia fatto, e una finestra chiedera una volta se guardarlo.
	if d.has("prologo"):
		p.prologo = Prologo.da_dizionario(d["prologo"])
	else:
		p.prologo = Prologo.gia_fatto(true)
	p._apri_il_capitolo_3()
	# Il capitolo 4: un salvataggio di prima della 2.6.0 non ha il censimento, e lo ricostruisce dai resti (R-COS-1306).
	p.censimento = Censimento.da_dizionario(d["censimento"]) if d.has("censimento") else Censimento.dai_resti(p.resti)
	p.metalli_trattenuti = float(d.get("metalli_trattenuti", 1.0))
	# Il disco della run riparte com'era; un salvataggio di prima della 2.9.0 non ce l'ha.
	p.disco = Disco.da_dizionario(d.get("disco", {}))
	# Un disco in corso salvato prima dei gradini che salgono non ha la lentezza: si rifa dalla metallicita con cui si
	# e accesa la stella, perche la run in corso non cambi regola a meta.
	if p.disco.attivo and not d.get("disco", {}).has("lentezza_dei_nuclei"):
		p.disco.lentezza_dei_nuclei = Disco.lentezza_per(p.metallicita_all_accensione.a_float())
	# La run del Sole riparte com'era; un salvataggio di prima della 2.12.0 non ce l'ha.
	p.run_del_sole = RunDelSole.da_dizionario(d.get("run_del_sole", {}))
	# Il capitolo 7 (2.17.0): un salvataggio di prima ha la mappa vuota, e il capitolo si apre al prossimo reset se ci
	# sono le condizioni.
	p.ragnatela = Ragnatela.da_dizionario(d.get("ragnatela", {}))
	p.finale = Finale.da_dizionario(d.get("finale", {}))


## La run del Sole, la pagina fissa e la polvere.
static func _leggi_il_sole(p: Partita, d: Dictionary) -> void:
	p.e_la_run_del_sole = bool(d.get("e_la_run_del_sole", false))
	p.sole_fatto = bool(d.get("sole_fatto", false))
	p.classe_prima_del_sole = String(d.get("classe_prima_del_sole", Classi.MASSICCIA))
	p.voci_della_run_del_sole = Array(d.get("voci_della_run_del_sole", []))
	p.chiusura_del_sole = bool(d.get("chiusura_del_sole", false))
	# La pagina fissa e lo strato 2 del Sistema Solare: un salvataggio di prima della 2.13.0 non li ha. Se la run del Sole
	# era gia chiusa, la pagina resta vuota e non decade: e una partita di prova, fatta prima che il decadimento ci fosse.
	var pagina: Dictionary = d.get("pagina_fissa", {})
	p.pagina_fissa = {}
	for e in pagina:
		p.pagina_fissa[e] = float(pagina[e])
	p.eta_della_pagina = float(d.get("eta_della_pagina", 0.0))
	var arrivo: Dictionary = d.get("isotopi_del_sole_all_arrivo", {})
	p.isotopi_del_sole_all_arrivo = {}
	for v in arrivo:
		p.isotopi_del_sole_all_arrivo[v] = float(arrivo[v])
	p.polvere_della_chiusura_del_sole = float(d.get("polvere_della_chiusura_del_sole", -1.0))
	p.polvere_dal_sole = float(d.get("polvere_dal_sole", 0.0))
	# Le due quantita sono alla scala della polvere del Sole: se il salvataggio ne aveva un'altra si riportano a
	# quella di oggi, o lo strato 2 dell'album Sistema Solare chiederebbe molte piu run. Il -1 vuol dire "non ancora chiusa".
	if p.polvere_della_chiusura_del_sole > 0.0:
		var scala := float(d.get("scala_della_polvere_del_sole", RunDelSole.SCALA_SE_NON_E_SCRITTA))
		p.polvere_della_chiusura_del_sole = RunDelSole.alla_scala_di_oggi(p.polvere_della_chiusura_del_sole, scala)
		p.polvere_dal_sole = RunDelSole.alla_scala_di_oggi(p.polvere_dal_sole, scala)


## La Pulsazione non c'e piu (R-COS-2138): chi l'ha comprata riceve indietro la metallicita spendibile spesa, con i
## costi che il nodo aveva. Il nodo si toglie dall'albero, e al salvataggio dopo non c'e piu: il rimborso e uno solo.
const COSTI_DELLA_PULSAZIONE := [3, 5, 8]


static func _rimborsa_la_pulsazione(p: Partita) -> void:
	var spesa := 0
	for i in mini(p.albero.livello("tocco_pulsazione"), COSTI_DELLA_PULSAZIONE.size()):
		spesa += COSTI_DELLA_PULSAZIONE[i]
	p.albero.livelli.erase("tocco_pulsazione")
	if spesa > 0:
		p.metallicita_spendibile = Partita._intera(p.metallicita_spendibile.piu(float(spesa)))


## La raccolta automatica a dieci livelli non c'e piu (R-COS-2185): i livelli si perdono e la metallicita spesa torna
## spendibile; chi aveva il livello 10, cioe prendeva tutto, ha il nodo nuovo senza pagarlo.
static func _rimborsa_la_raccolta(p: Partita) -> void:
	var spesa := 0
	for nodi in Albero.NODI_DEGLI_EVENTI.values():
		var id: String = nodi["raccolta"]
		var livello := p.albero.livello(id)
		if livello <= 0:
			continue
		if livello >= Albero.LIVELLI_DEI_NODI_DEGLI_EVENTI:
			p.albero.livelli[id] = 1
			continue
		var costi := Albero.costi_di_prima_della_raccolta(id)
		for i in livello:
			spesa += costi[i]
		p.albero.livelli.erase(id)
	if spesa > 0:
		p.metallicita_spendibile = Partita._intera(p.metallicita_spendibile.piu(float(spesa)))


## Cio che si ricava da quanto si e appena letto.
static func _completa_il_caricamento(p: Partita, d: Dictionary) -> void:
	_rimborsa_la_pulsazione(p)
	# Un salvataggio di prima non ha la fotografia del bonus degli eventi: vale cio che si e gia preso.
	if d.has("bonus_della_run"):
		for cosa in d["bonus_della_run"]:
			p.bonus_della_run[cosa] = float(d["bonus_della_run"][cosa])
	else:
		p.bonus_della_run = BonusDegliEventi.di_adesso(p)
	if not d.has("raccolta_a_un_livello"):
		_rimborsa_la_raccolta(p)
	if not d.has("automatismi_a_gradini"):
		Automatismi.dai_a_chi_li_aveva(p.albero)
	for id in d.get("interruttori_spenti", []):
		Automatismi.interruttore(p, String(id), false)
	# I livelli della tavola vengono dai totali appena letti.
	p.aggiorna_righe()
	# La Tavola vista l'ultima volta (R-COS-2358): un salvataggio di prima non la ha, e quella di adesso vale come vista.
	if d.has("tavola"):
		var tavola: Dictionary = d["tavola"]
		p.tavola_vista = {}
		for elemento in tavola.get("vista", {}):
			p.tavola_vista[elemento] = int(tavola["vista"][elemento])
		p.tavola_ultimo = String(tavola.get("ultimo", "idrogeno"))
	else:
		Tavola.ricorda_la_tavola(p)
	# Un salvataggio che ha gia passato la soglia della nana rossa senza averla (di prima della 2.2.2).
	ResetDellaPartita.traguardi_della_metallicita(p)


## Il capitolo aperto di un salvataggio. E un numero, "capitolo_aperto"; un salvataggio di prima ha i
## quattro booleani "capitolo_3_aperto" ... "capitolo_6_aperto", e il capitolo aperto e il piu avanti che dice vero.
## Uno di prima della 2.3.0 non ha nemmeno quelli: parte da 0, e il capitolo 3 lo apre poi _apri_il_capitolo_3.
static func capitolo_aperto_del_salvataggio(d: Dictionary) -> int:
	if d.has("capitolo_aperto"):
		return int(d["capitolo_aperto"])
	for n in [6, 5, 4, 3]:
		if bool(d.get("capitolo_%d_aperto" % n, false)):
			return n
	return 0


static func _dizionario_di_numeri(numeri: Dictionary) -> Dictionary:
	var d := {}
	for chiave in numeri:
		d[chiave] = numeri[chiave].a_dizionario()
	return d


static func _numeri_da_dizionario(d: Dictionary) -> Dictionary:
	var numeri := {}
	for chiave in d:
		numeri[chiave] = NumeroGrande.da_dizionario(d[chiave])
	return numeri


## Un achievement degli eventi per il salvataggio: la scorta d'idrogeno e un NumeroGrande.
static func _achievement_a_dizionario(a: Dictionary) -> Dictionary:
	var d := a.duplicate()
	if a.has("idrogeno"):
		d["idrogeno"] = a["idrogeno"].a_dizionario()
	return d


static func _achievement_da_dizionario(d: Dictionary) -> Dictionary:
	var a := d.duplicate()
	if d.has("idrogeno"):
		a["idrogeno"] = NumeroGrande.da_dizionario(d["idrogeno"])
	return a

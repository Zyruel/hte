extends "res://prove/base_delle_prove.gd"
## Le prove degli eventi a schermo e del tocco sulla stella accesa. Divise da prove.gd il 2026-11-23
## (A-GEN-090): il testo delle prove e quello di prima. Gli achievement degli eventi tappati stanno in
## prove_achievement_degli_eventi.gd.


# ---------- gli eventi a schermo (R-COS-336 - R-COS-338, R-COS-021, R-COS-349) ----------

## Fa avanzare gli eventi a passi di un decimo di secondo, come i fotogrammi, per "secondi".
func _passa_eventi(p: Partita, secondi: float) -> Array:
	var raccolti := []
	for i in int(round(secondi * 10.0)):
		raccolti += p.avanza_eventi(0.1)
	return raccolti


## Aspetta che l'evento compaia, al massimo "entro" secondi: restituisce dopo quanti.
func _aspetta_evento(p: Partita, nome: String, entro: float) -> float:
	var t := 0.0
	while t < entro and not p.eventi.visibile(nome):
		p.avanza_eventi(0.1)
		t += 0.1
	return t


func prove_degli_eventi() -> void:
	# Le condizioni: prima del primo tocco nessun evento; il Grumo dal primo tocco (anche all'innesco).
	var p := _partita_di_oggi()
	p.eventi.caso.seed = 3
	p.album.caso.seed = 3
	_passa_eventi(p, 120.0)
	controlla(not p.eventi.visibile("Grumo di gas in caduta"), "prima del primo tocco il Grumo non compare")
	p.tocca()
	var t := _aspetta_evento(p, "Grumo di gas in caduta", 30.0)
	controlla(p.eventi.visibile("Grumo di gas in caduta") and t <= 20.0 + 1e-6,
		"dopo il primo tocco il primo Grumo arriva entro un terzo dell'attesa piu lunga (20 s): %.1f s" % t)
	# All'innesco il Grumo da 20 di idrogeno alla nube.
	var prima := p.idrogeno_dei_tap
	var esito := p.tocca_evento("Grumo di gas in caduta")
	controlla(vicini(p.idrogeno_dei_tap - prima, 20.0) and esito["voci"] == ["Grumo di gas in caduta"],
		"all'innesco il Grumo da 20 di idrogeno e la sua voce")
	controlla(p.album.aperto("Destini stellari"), "il Grumo apre Destini stellari con la sua voce (R-COS-755)")
	controlla(p.tocca_evento("Grumo di gas in caduta").is_empty(), "un evento gia preso non si prende due volte")
	# Un Grumo che arriva alla soglia accende la stella.
	p.idrogeno_dei_tap = 190.0
	_aspetta_evento(p, "Grumo di gas in caduta", 70.0)
	p.tocca_evento("Grumo di gas in caduta")
	controlla(p.fase == Partita.Fase.ACCESA, "un Grumo che porta la nube alla soglia accende la stella")
	# Le attese tra due comparse stanno tra 30 e 60 secondi; a schermo resta 6 secondi, poi e perso.
	var attese := []
	for i in 6:
		_aspetta_evento(p, "Grumo di gas in caduta", 70.0)
		var a_schermo := 0.0
		while p.eventi.visibile("Grumo di gas in caduta"):
			p.avanza_eventi(0.1)
			a_schermo += 0.1
		controlla(absf(a_schermo - 6.0) < 0.11, "il Grumo resta a schermo 6 secondi: %.1f" % a_schermo)
		attese.append(p.eventi.stato["Grumo di gas in caduta"]["attesa"])
	controlla(attese.all(func(a): return a >= 30.0 and a <= 60.0), "l'attesa tra due Grumi sta tra 30 e 60 secondi")
	controlla(p.album.falliti.get("Grumo di gas in caduta", 0) == 6, "un Grumo non toccato e un'occasione mancata")
	controlla(p.album.istruzione_visibile("Grumo di gas in caduta", 0) == false,
		"la voce ottenuta non mostra piu l'istruzione")
	# Dopo l'accensione il Grumo vale 15 secondi della produzione d'idrogeno, almeno 20.
	p.livelli[0] = 40
	var atteso := maxf(20.0, 15.0 * p.produzione_al_secondo(0).a_float())
	_aspetta_evento(p, "Grumo di gas in caduta", 70.0)
	var idrogeno_prima := p.quantita_prodotta("idrogeno").a_float()
	p.tocca_evento("Grumo di gas in caduta")
	controlla(vicini(p.quantita_prodotta("idrogeno").a_float() - idrogeno_prima, atteso),
		"da stella accesa il Grumo da 15 secondi di accrescimento: %.1f" % atteso)
	# Gli eventi non avanzano con avanza(): l'offline non li fa comparire.
	var stato_prima: Dictionary = p.eventi.stato.duplicate(true)
	p.avanza(500.0)
	controlla(p.eventi.stato == stato_prima, "il tempo della run e l'offline non fanno avanzare gli eventi")

	# Berillio-8: solo con la fusione dell'elio accesa; un istante, piu lungo a ogni occasione mancata.
	var b := _partita_di_oggi()
	b.eventi.caso.seed = 5
	b.tieni_premuto(50.0)
	_passa_eventi(b, 300.0)
	controlla(not b.eventi.visibile("Berillio-8") and b.album.falliti.get("Berillio-8", 0) == 0,
		"senza la fusione dell'elio Berillio-8 non compare")
	b.livelli[2] = 1
	var durate := []
	for i in 3:
		_aspetta_evento(b, "Berillio-8", 130.0)
		durate.append(b.eventi.stato["Berillio-8"]["durata"])
		_passa_eventi(b, 4.0)
	controlla(vicini(durate[0], 0.5) and vicini(durate[1], 0.75) and vicini(durate[2], 1.0),
		"Berillio-8 resta 0,5 s, poi 0,25 s in piu a ogni occasione mancata (R-COS-021): %s" % str(durate))
	controlla(b.album.istruzione_visibile("Berillio-8", 0), "dopo 3 occasioni mancate la sagoma dice come si prende")
	_aspetta_evento(b, "Berillio-8", 130.0)
	b.tocca_evento("Berillio-8")
	controlla(b.album.copie_di("Berillio-8") == 1 and b.album.falliti["Berillio-8"] == 0,
		"preso, Berillio-8 da la sua voce e la garanzia riparte")
	controlla(vicini(Eventi.durata_a_schermo("Berillio-8", 30), 3.0), "Berillio-8 non resta piu di 3 secondi")
	b.album.copie["Berillio-8"] = 3
	controlla(vicini(Eventi.durata_a_schermo("Berillio-8", 2, b.album.passi_della_garanzia("Berillio-8")), 1.5),
		"con lo strato 2 della voce ogni occasione mancata vale il doppio (R-GEN-192)")

	# Il Raggio cosmico: dopo la prima supernova; ogni tocco prova una sola voce mancante e porta frammenti.
	var r := _partita_di_oggi()
	r.eventi.caso.seed = 11
	r.album.caso.seed = 11
	r.tieni_premuto(50.0)
	_passa_eventi(r, 300.0)
	controlla(not r.eventi.visibile("Raggio cosmico"), "prima della prima supernova il Raggio cosmico non passa")
	r.fai_reset()
	r.tieni_premuto(50.0)
	var tocchi := 0
	var voci_per_tocco_ok := true
	while tocchi < 500 and not DatiDegliAlbum.VOCI_DEL_RAGGIO.all(func(n): return r.album.copie_di(n) > 0):
		_aspetta_evento(r, "Raggio cosmico", 130.0)
		var e := r.tocca_evento("Raggio cosmico")
		tocchi += 1
		# La voce dell'evento piu al massimo una voce rara.
		if e["voci"].size() > 2 or e["voci"][0] != "Raggio cosmico" or e["frammenti"].is_empty():
			voci_per_tocco_ok = false
	controlla(voci_per_tocco_ok, "ogni tocco del Raggio da la sua voce, al massimo una voce rara e almeno un frammento")
	controlla(tocchi < 500, "con la garanzia tutte e sei le voci rare del Raggio arrivano: in %d tocchi" % tocchi)
	controlla(r.album.elementi_visti.has("berillio") and r.album.elementi_visti.has("boro"),
		"il berillio e il boro hanno la loro casella nella Tavola")
	var copie_be := r.album.copie_dell_elemento("berillio")
	var livello_atteso := floori(sqrt(copie_be / 3.0)) if copie_be >= 3 else 0
	controlla(Tavola.livello_di(r, "berillio") == livello_atteso,
		"il livello del berillio conta le copie: %d copie, livello %d (R-COS-165)" % [copie_be, livello_atteso])
	controlla(r.album.copie_dell_elemento("litio") > 1, "il litio riceve copie dai frammenti, oltre a quella del prologo")
	# I pesi del frammento (R-COS-795, F-COS-735): su 30.000 frammenti con tutti e tre gli elementi, in
	# media 12.000 di litio, 1.000 di berillio e 17.000 di boro. Lo scarto tipico del berillio e circa 31:
	# la tolleranza del 10% sta oltre tre scarti per tutti e tre.
	var conti := {"litio": 0, "berillio": 0, "boro": 0}
	for i in 30000:
		conti[r._elemento_del_frammento(["litio", "berillio", "boro"])] += 1
	controlla(absf(conti["litio"] - 12000.0) < 1200.0 and absf(conti["berillio"] - 1000.0) < 100.0
		and absf(conti["boro"] - 17000.0) < 1700.0,
		"il frammento segue la spallazione, 12, 1 e 17 su 30: %s" % str(conti))
	var solo_litio := true
	for i in 200:
		solo_litio = solo_litio and r._elemento_del_frammento(["litio"]) == "litio"
	controlla(solo_litio, "con il solo litio ottenuto il frammento e sempre litio")
	# Le righe: con l'ossigeno al tetto ogni Raggio porta due frammenti.
	r.elementi_totali["ossigeno"] = NumeroGrande.da(Tavola.soglia("ossigeno") * 400.0)
	_aspetta_evento(r, "Raggio cosmico", 130.0)
	var due := r.tocca_evento("Raggio cosmico")
	controlla(due["frammenti"].size() >= 2, "con la riga dell'ossigeno al tetto un Raggio porta due frammenti (R-COS-175)")

	# La raccolta automatica: l'evento finito senza tocco da lo stesso la sua ricompensa. Al livello 10 li raccoglie
	# tutti (R-COS-1008); i livelli sotto, a turno, li guarda prove_della_ritaratura.gd.
	var c := _partita_di_oggi()
	c.eventi.caso.seed = 2
	c.albero.livelli["grumo_raccolta"] = 10
	c.tocca()
	var raccolti := _passa_eventi(c, 30.0)
	controlla(raccolti.size() == 1 and raccolti[0]["da_solo"] and c.album.copie_di("Grumo di gas in caduta") == 1
		and c.album.falliti.get("Grumo di gas in caduta", 0) == 0,
		"con il nodo della raccolta il Grumo non toccato arriva lo stesso, e non e un'occasione mancata")
	# La frequenza: al livello 10 l'attesa e 0,512 volte, e il Grumo da 2,5 volte tanto (R-COS-1008).
	var albero := Albero.new()
	albero.livelli["raggio_frequenza"] = 10
	controlla(vicini(albero.fattore_frequenza("Raggio cosmico"), 0.512), "dieci livelli di frequenza: attesa per 0,512")
	albero.livelli["grumo_ricompensa"] = 10
	controlla(vicini(albero.fattore_grumo(), 2.5), "dieci livelli della ricompensa: il Grumo da 2,5 volte tanto")
	controlla(Nomi.nodo("Berillio-8 più frequente") == "{4|8} più frequente",
		"il nodo di Berillio-8 si chiama con il nome a schermo della sua voce (R-COS-788)")

	# Il salvataggio: gli eventi a schermo e le loro attese passano.
	_aspetta_evento(c, "Grumo di gas in caduta", 70.0)
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(c.a_dizionario())))
	controlla(riletta.eventi.visibile("Grumo di gas in caduta") and vicini(
		riletta.eventi.avanzamento("Grumo di gas in caduta"), c.eventi.avanzamento("Grumo di gas in caduta")),
		"un evento a schermo passa dal salvataggio")
	var vecchia := c.a_dizionario()
	vecchia.erase("eventi")
	controlla(Partita.da_dizionario(vecchia).eventi.stato.size() == Eventi.NOMI.size(), "un salvataggio di prima degli eventi si carica")


# ---------- il tocco sulla stella accesa (prompt 65, Proposta) ----------

## Una partita con i nodi dati, la stella accesa e un livello di accrescimento e uno di fusione
## dell'idrogeno: abbastanza per avere idrogeno ed elio al secondo.
func _stella_accesa_con(nodi: Dictionary) -> Partita:
	var p := _partita_con(nodi)
	p.tieni_premuto(p.soglia_di_innesco() / R.TAP_AL_SECONDO)
	p.compra(0, 3)
	p.compra(1, 2)
	return p


func prove_del_tocco() -> void:
	# Senza nodi il tocco sulla stella accesa non da niente (R-COS-791).
	var p := _stella_accesa_con({})
	controlla(p.fase == Partita.Fase.ACCESA, "la stella delle prove del tocco e accesa")
	var idrogeno_prima := p.quantita_prodotta("idrogeno").a_float()
	var esito := p.tocca_stella_accesa()
	controlla(esito["secondi_di_gas"] == 0.0 and esito["pulsazione"] == "" and esito["fusioni"].is_empty()
		and p.quantita_prodotta("idrogeno").a_float() == idrogeno_prima, "senza nodi il tocco sulla stella accesa non da niente")
	p.tocca()
	controlla(p.quantita_prodotta("idrogeno").a_float() == idrogeno_prima, "anche tocca() sulla stella accesa, senza nodi, non da niente")

	# Pioggia di gas: ogni tocco da l'idrogeno di tre secondi di produzione al livello 1 (R-COS-1878), e i tocchi non
	# finiscono: non c'e riserva (R-COS-1876).
	p = _stella_accesa_con({"tocco_gas": 1})
	var al_secondo := p.produzione_al_secondo_di("idrogeno").a_float()
	idrogeno_prima = p.quantita_prodotta("idrogeno").a_float()
	esito = p.tocca_stella_accesa(Tocco.GAS)
	controlla(vicini(p.quantita_prodotta("idrogeno").a_float() - idrogeno_prima, 3.0 * al_secondo) and vicini(esito["idrogeno"].a_float(), 3.0 * al_secondo),
		"un tocco della Pioggia di gas da l'idrogeno di tre secondi: %s" % (3.0 * al_secondo))
	for i in 99:
		p.tocca_stella_accesa(Tocco.GAS)
	controlla(p.tocca_stella_accesa(Tocco.GAS)["secondi_di_gas"] == 3.0, "dopo cento tocchi di fila il tocco da ancora il suo gas: niente riserva")
	# Tenere premuto 100 secondi: 4 tocchi al secondo, 400 in tutto, senza limite (R-COS-1877).
	p = _stella_accesa_con({"tocco_gas": 1})
	# Le lambda di GDScript copiano le variabili semplici: il conto sta in un Array, che si condivide.
	var dati := [0]
	p.stella_toccata.connect(func(e): if e["secondi_di_gas"] > 0.0: dati[0] += 1)
	for passo in 1000:
		p.tieni_premuto(0.1, Tocco.GAS)
		p.avanza(0.1)
	controlla(dati[0] >= 399 and dati[0] <= 401, "tenere premuto 100 s fa 400 tocchi di gas, non uno di meno: %d" % dati[0])
	p = _stella_accesa_con({"tocco_gas": 3})
	al_secondo = p.produzione_al_secondo_di("idrogeno").a_float()
	controlla(vicini(p.tocca_stella_accesa(Tocco.GAS)["idrogeno"].a_float(), 9.0 * al_secondo), "al livello 3 un tocco da 9 secondi di gas")
	# Il livello 10 da 30 secondi a tocco (R-COS-1878), e con il fluoro 1,5 volte tanto (R-COS-1875).
	p = _stella_accesa_con({"tocco_gas": 10})
	al_secondo = p.produzione_al_secondo_di("idrogeno").a_float()
	controlla(vicini(p.tocca_stella_accesa(Tocco.GAS)["idrogeno"].a_float(), 30.0 * al_secondo), "al livello 10 un tocco da 30 secondi di gas")
	p = _stella_accesa_con({"tocco_gas": 10})
	# Le prove di sempre hanno gli effetti degli elementi spenti, come il simulatore: qui si accendono, per il fluoro.
	p.albero.effetti_accesi = true
	p.albero.livelli["fluoro"] = 1
	controlla(vicini(p.tocca_stella_accesa(Tocco.GAS)["secondi_di_gas"], 60.0) and vicini(Tocco.secondi_di_gas_a_tocco(p.albero), 60.0),
		"con il fluoro il livello 10 da 60 secondi a tocco")
	p = _stella_accesa_con({})
	controlla(Tocco.secondi_di_gas_a_tocco(p.albero) == 0.0, "senza il nodo il gas di un tocco e zero")

	# Due zone: il gas si tocca attorno alla stella, il calore e la pulsazione sulla stella (scelta di design).
	p = _stella_accesa_con({"tocco_gas": 1, "tocco_calore": 1, "tocco_pulsazione": 1})
	esito = p.tocca_stella_accesa(Tocco.GAS)
	controlla(esito["secondi_di_gas"] > 0.0 and p.tocco.calore == 0.0 and not p.tocco.pulsazione_usata,
		"un tocco sul gas da gas, e non scalda ne usa la pulsazione")
	esito = p.tocca_stella_accesa(Tocco.STELLA)
	controlla(esito["secondi_di_gas"] == 0.0 and vicini(p.tocco.calore, 6.0),
		"un tocco sulla stella scalda, e non da gas")

	# Compressione del nucleo: 7 tocchi portano il calore a 42, sopra 40: bonus pieno sulle fusioni.
	p = _stella_accesa_con({"tocco_calore": 2})
	var elio_senza := p.produzione_al_secondo(1).a_float()
	var gas_senza := p.produzione_al_secondo(0).a_float()
	for i in 7:
		p.tocca_stella_accesa()
	controlla(vicini(p.tocco.calore, 42.0), "sette tocchi danno 42 di calore")
	controlla(vicini(p.produzione_al_secondo(1).a_float(), elio_senza * 1.2), "al livello 2 il calore pieno da +20% alle fusioni")
	controlla(vicini(p.produzione_al_secondo(0).a_float(), gas_senza), "il calore non tocca l'accrescimento")
	# Il fattore medio del calore e esatto: un passo lungo produce quanto tanti passi corti.
	var q := _stella_accesa_con({"tocco_calore": 3})
	var r := _stella_accesa_con({"tocco_calore": 3})
	for i in 15:
		q.tocca_stella_accesa()
		r.tocca_stella_accesa()
	var elio_q := q.quantita_prodotta("elio").a_float()
	q.avanza(60.0)
	for passo in 60000:
		r.avanza(0.001)
	var con_un_passo := q.quantita_prodotta("elio").a_float() - elio_q
	var con_tanti := r.quantita_prodotta("elio").a_float() - elio_q
	controlla(vicini(con_un_passo, con_tanti, 1e-4), "il calore medio di un passo di 60 s fa l'elio di 60.000 passi: %s e %s" % [con_un_passo, con_tanti])
	# A mano: 90 di calore; 25 s con il bonus pieno (da 90 a 40), 20 s a scendere (bonus medio meta), poi niente.
	var atteso := q.produzione_al_secondo(1, false).a_float() * (60.0 + 0.3 * 25.0 + 0.3 * 0.5 * 20.0)
	controlla(vicini(con_un_passo, atteso, 1e-9), "calcolo a mano del calore medio: %s e %s" % [con_un_passo, atteso])
	# Tenere premuto porta al gonfiore: niente bonus per 10 secondi, e i tocchi non scaldano.
	p = _stella_accesa_con({"tocco_calore": 1})
	var gonfiata := false
	for passo in 60:
		p.tieni_premuto(0.1)
		p.avanza(0.1)
		if p.tocco.gonfiore > 0.0:
			gonfiata = true
			break
	controlla(gonfiata, "tenere premuto gonfia la stella in pochi secondi")
	controlla(p.tocco.fattore_del_calore(p.albero) == 1.0, "la stella gonfia non ha bonus")
	p.tocca_stella_accesa()
	controlla(p.tocco.calore == 0.0, "durante il gonfiore i tocchi non scaldano")
	p.avanza(10.0)
	p.tocca_stella_accesa()
	controlla(vicini(p.tocco.calore, 6.0), "dopo 10 secondi il gonfiore passa")

	# Pulsazione: conta il primo tocco di ogni pulsazione, se arriva a meta pulsazione.
	p = _stella_accesa_con({"tocco_pulsazione": 1})
	controlla(p.tocca_stella_accesa()["pulsazione"] == "fuori tempo", "all'inizio della pulsazione il tocco e fuori tempo")
	p.avanza(2.5)
	controlla(p.tocca_stella_accesa()["pulsazione"] == "gia usata", "conta solo il primo tocco di una pulsazione")
	p.avanza(5.0)
	var elio_al_secondo := p.produzione_al_secondo(1).a_float()
	var elio_prima := p.quantita_prodotta("elio").a_float()
	esito = p.tocca_stella_accesa()
	controlla(esito["pulsazione"] == "in tempo" and vicini(p.quantita_prodotta("elio").a_float() - elio_prima, elio_al_secondo * 0.5),
		"a meta pulsazione il tocco da mezzo secondo delle fusioni al livello 1")
	controlla(vicini(p.tocco.compressione(), 1.0), "a meta pulsazione la stella e la piu compressa")
	controlla(vicini(p.tocco.secondi_al_momento_giusto(), 0.0), "a meta pulsazione non manca niente al momento giusto")
	# L'anello della Pulsazione (02-cosmo.md) legge quanto manca al momento piu stretto: 2,5 secondi a inizio pulsazione.
	p.tocco.fase_della_pulsazione = 1.0
	controlla(vicini(p.tocco.secondi_al_momento_giusto(), 1.5), "un secondo dopo l'inizio mancano 1,5 secondi al momento giusto")
	p.tocco.fase_della_pulsazione = 2.7
	controlla(vicini(p.tocco.secondi_al_momento_giusto(), -0.2) and p.tocco.in_tempo(), "0,2 secondi dopo il momento giusto il tocco e ancora in tempo")
	# Tenere premuto: il primo tocco di ogni pulsazione arriva all'inizio, fuori tempo.
	p = _stella_accesa_con({"tocco_pulsazione": 3})
	var in_tempo := [0]
	var tocchi_contati := [0]
	p.stella_toccata.connect(func(e):
		tocchi_contati[0] += 1
		if e["pulsazione"] == "in tempo":
			in_tempo[0] += 1)
	for passo in 1000:
		p.tieni_premuto(0.1)
		p.avanza(0.1)
	controlla(tocchi_contati[0] >= 399 and in_tempo[0] == 0, "tenere premuto 100 s (%d tocchi) non prende la pulsazione in tempo: %d volte" % [tocchi_contati[0], in_tempo[0]])

	# La Pulsazione si compra solo da 94 di metallicita totale.
	p = _partita_di_oggi()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(50)
	p.metallicita_totale = NumeroGrande.da(93)
	controlla(not p.puo_comprare_nodo("tocco_pulsazione") and p.puo_comprare_nodo("tocco_calore"),
		"con 93 di metallicita totale la Pulsazione non si compra, la Compressione si")
	p.metallicita_totale = NumeroGrande.da(94)
	# Un figlio alla volta (R-COS-1676): prima della Pulsazione i Venti stellari.
	_apri_i_fratelli_prima(p, "tocco_pulsazione")
	controlla(p.compra_nodo("tocco_pulsazione"), "da 94 di metallicita totale la Pulsazione si compra")

	# La scheda del litio conta le copie: con 4 copie e livello 1, con lo strato 2 aperto (R-COS-795).
	p = _partita_di_oggi()
	p.album.copie["Elementi:litio"] = 4
	var scheda := Tavola.scheda(p, "litio")
	controlla(scheda["livello"] == 1 and scheda["strato_2"] and scheda["livello"] == Tavola.livello_di(p, "litio"),
		"la scheda del litio con 4 copie dice livello 1 e strato 2 aperto: livello %d" % scheda["livello"])

	# La metallicita resta intera: 14 - 10 fa 4, e un nodo da 4 si compra (prima restava 3,9999999999999996).
	p = _partita_di_oggi()
	p.al_reset = true
	p.metallicita_totale = NumeroGrande.da(63)
	p.metallicita_spendibile = NumeroGrande.da(14)
	# La Rotazione si compra con il nodo Azoto, suo genitore (R-COS-1453).
	p.albero.livelli["cno"] = 1
	p.compra_nodo("rotazione")
	controlla(p.metallicita_spendibile.confronta(4) == 0, "14 - 10 di metallicita fa 4 esatto")
	p = _partita_di_oggi()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(14)
	# La Rotazione si compra con il nodo Azoto, suo genitore (R-COS-1453).
	p.albero.livelli["cno"] = 1
	p.compra_nodo("rotazione")
	p.albero.livelli["tocco_gas"] = 1
	_apri_i_fratelli_prima(p, "tocco_gas")
	controlla(p.puo_comprare_nodo("tocco_gas"), "con 4 di metallicita il secondo livello della Pioggia di gas, che costa 4, si compra")
	var vecchia := NumeroGrande.da(14).meno(10)
	var dal_salvataggio := Partita.da_dizionario({"metallicita_spendibile": vecchia.a_dizionario()})
	controlla(vecchia.minore_di(4) and dal_salvataggio.metallicita_spendibile.confronta(4) == 0,
		"un salvataggio con 3,9999999999999996 torna a 4")

	# Il tocco passa dal salvataggio.
	p = _stella_accesa_con({"tocco_gas": 2, "tocco_calore": 1, "tocco_pulsazione": 1})
	for i in 4:
		p.tocca_stella_accesa()
	p.avanza(1.3)
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true)))
	controlla(vicini(riletta.tocco.calore, p.tocco.calore)
		and vicini(riletta.tocco.fase_della_pulsazione, p.tocco.fase_della_pulsazione)
		and riletta.tocco.pulsazione_usata == p.tocco.pulsazione_usata, "calore e pulsazione passano dal salvataggio")
	controlla(not p.tocco.a_dizionario().has("riserva"), "il salvataggio del tocco non ha piu la riserva")
	# Un salvataggio di prima, con il campo "riserva", si legge e il campo si ignora (R-COS-1876).
	var vecchio := Tocco.da_dizionario({"riserva": 3.5, "calore": 12.0, "gonfiore": 0.0})
	controlla(vicini(vecchio.calore, 12.0) and not vecchio.a_dizionario().has("riserva"), "un salvataggio con la riserva si legge e la riserva sparisce")
	controlla(Partita.da_dizionario({}).tocco.calore == 0.0, "un salvataggio di prima del tocco parte con il nucleo freddo")

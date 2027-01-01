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

	# Berillio-8: solo con la fusione dell'elio accesa; a schermo sempre lo stesso tempo.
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
	controlla(durate == [3.0, 3.0, 3.0],
		"Berillio-8 resta 3 secondi, e un'occasione mancata non allunga la dopo (R-GEN-551): %s" % str(durate))
	controlla(b.album.istruzione_visibile("Berillio-8", 0), "dopo 3 occasioni mancate la sagoma dice come si prende")
	_aspetta_evento(b, "Berillio-8", 130.0)
	b.tocca_evento("Berillio-8")
	controlla(b.album.copie_di("Berillio-8") == 1 and b.album.falliti["Berillio-8"] == 0,
		"preso, Berillio-8 da la sua voce e il conto dei mancati riparte")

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
	# Con Raggio sicuro ogni Raggio porta una voce rara: senza garanzia il caso puro potrebbe non finire mai.
	r.albero.livelli["raggio_sicuro"] = 1
	while tocchi < 500 and not DatiDegliAlbum.VOCI_DEL_RAGGIO.all(func(n): return r.album.copie_di(n) > 0):
		_aspetta_evento(r, "Raggio cosmico", 130.0)
		var e := r.tocca_evento("Raggio cosmico")
		tocchi += 1
		# La voce dell'evento piu al massimo una voce rara.
		if e["voci"].size() > 2 or e["voci"][0] != "Raggio cosmico" or e["frammenti"].is_empty():
			voci_per_tocco_ok = false
	controlla(voci_per_tocco_ok, "ogni tocco del Raggio da la sua voce, al massimo una voce rara e almeno un frammento")
	controlla(tocchi < 500, "con Raggio sicuro tutte le voci rare del Raggio arrivano: in %d tocchi" % tocchi)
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

	# La raccolta automatica: con il nodo l'evento finito senza tocco da lo stesso la sua ricompensa (R-COS-2178).
	var c := _partita_di_oggi()
	c.eventi.caso.seed = 2
	c.albero.livelli["grumo_raccolta"] = 1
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


## Il giro non chiuso non scalda, e alzando il dito si ricomincia (R-COS-2324, R-COS-2325). "p" e a freddo.
func _prove_del_giro_a_meta(p: Partita) -> void:
	var esito := p.scorri_la_stella(Tocco.ANGOLO_DI_UNO_SWIPE)
	controlla(esito["swipe"] == 1 and vicini(p.tocco.calore, 1.0), "un giro intero riempie un blocco")
	esito = p.scorri_la_stella(TAU * 0.98)
	controlla(esito["swipe"] == 0 and vicini(p.tocco.calore, 1.0) and vicini(p.tocco.parte_del_giro(), 0.98),
		"finche il giro non si chiude non scalda")
	p.tocco.lascia_il_bordo()
	controlla(p.scorri_la_stella(TAU * 0.1)["swipe"] == 0, "e il dito che si alza ricomincia da capo")
	p.tocco.lascia_il_bordo()


func prove_del_tocco() -> void:
	# Senza nodi il tocco sulla stella accesa non da niente (R-COS-791).
	var p := _stella_accesa_con({})
	controlla(p.fase == Partita.Fase.ACCESA, "la stella delle prove del tocco e accesa")
	var idrogeno_prima := p.quantita_prodotta("idrogeno").a_float()
	var esito := p.tocca_stella_accesa()
	controlla(esito["secondi_di_gas"] == 0.0 and p.quantita_prodotta("idrogeno").a_float() == idrogeno_prima,
		"senza nodi il tocco sulla stella accesa non da niente")
	_swipe(p, 3)
	controlla(p.tocco.calore == 0.0, "senza la Compressione del nucleo lo swipe non scalda")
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

	# Due zone: il gas si tocca attorno alla stella, il calore si scorre sul bordo (scelta di design).
	p = _stella_accesa_con({"tocco_gas": 1, "tocco_calore": 1})
	esito = p.tocca_stella_accesa(Tocco.GAS)
	controlla(esito["secondi_di_gas"] > 0.0 and p.tocco.calore == 0.0, "un tocco sul gas da gas, e non scalda")
	esito = p.tocca_stella_accesa(Tocco.STELLA)
	controlla(esito["secondi_di_gas"] == 0.0 and p.tocco.calore == 0.0, "un tocco sulla stella non scalda e non da gas")
	p.tieni_premuto(2.0)
	controlla(p.tocco.calore == 0.0, "tenere premuto sulla stella non scalda")
	_prove_del_giro_a_meta(p)

	# Compressione del nucleo: nel giallo il bonus cresce, da 5 blocchi e pieno.
	p = _stella_accesa_con({"tocco_calore": 2})
	var elio_senza := p.produzione_al_secondo(1).a_float()
	var gas_senza := p.produzione_al_secondo(0).a_float()
	_swipe(p, 2)
	controlla(vicini(p.produzione_al_secondo(1).a_float(), elio_senza * 1.08), "a 2 blocchi su 5 il bonus e due quinti")
	_swipe(p, 3)
	controlla(vicini(p.produzione_al_secondo(1).a_float(), elio_senza * 1.2), "al livello 2 il calore pieno da +20% alle fusioni")
	controlla(vicini(p.produzione_al_secondo(0).a_float(), gas_senza), "il calore non tocca l'accrescimento")
	_prove_dello_stesso_giro()
	_prove_del_rosso()
	_prove_dei_nodi_del_calore()
	_prove_del_calore_medio()
	_prove_della_pulsazione_rimborsata()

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
	p.metallicita_spendibile = NumeroGrande.da(8)
	# La Rotazione si compra con il nodo Azoto, suo genitore (R-COS-1453).
	p.albero.livelli["cno"] = 1
	p.compra_nodo("rotazione")
	controlla(p.metallicita_spendibile.confronta(4) == 0, "8 - 4 di metallicita fa 4 esatto")
	p = _partita_di_oggi()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(8)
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
	p = _stella_accesa_con({"tocco_gas": 2, "tocco_calore": 1})
	_swipe(p, 4)
	p.avanza(1.3)
	var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true)))
	controlla(vicini(riletta.tocco.calore, p.tocco.calore) and p.tocco.calore > 0.0, "il calore passa dal salvataggio")
	# Il calore di prima andava da 0 a 100: non si converte, e il campo "riserva" si ignora (R-COS-1876).
	var vecchio := Tocco.da_dizionario({"riserva": 3.5, "calore": 12.0, "gonfiore": 0.0})
	controlla(vecchio.calore == 0.0 and not vecchio.a_dizionario().has("riserva"), "il calore di un salvataggio di prima parte da freddo")
	controlla(Partita.da_dizionario({}).tocco.calore == 0.0, "un salvataggio di prima del tocco parte con il nucleo freddo")


func _swipe(p: Partita, quanti: int) -> void:
	for i in quanti:
		p.scorri_la_stella(Tocco.ANGOLO_DI_UNO_SWIPE)


## Lo stesso arco del dito, in un secondo, dato a 30 e a 120 fotogrammi al secondo: conta l'angolo, non i fotogrammi.
func _prove_dello_stesso_giro() -> void:
	var calore := []
	var senza_tempo := []
	for fps in [30, 120]:
		var p := _stella_accesa_con({"tocco_calore": 1})
		var q := _stella_accesa_con({"tocco_calore": 1})
		for i in fps:
			p.scorri_la_stella(5.5 * Tocco.ANGOLO_DI_UNO_SWIPE / fps)
			p.avanza(1.0 / fps)
			q.scorri_la_stella(5.5 * Tocco.ANGOLO_DI_UNO_SWIPE / fps)
		calore.append(p.tocco.calore)
		senza_tempo.append(q.tocco.calore)
	controlla(senza_tempo[0] == 5.0 and senza_tempo[1] == 5.0, "lo stesso giro a 30 e a 120 fps fa 5 swipe: %s" % str(senza_tempo))
	# Con il tempo che passa resta solo lo scarto del fotogramma in cui cade lo swipe: meno di 1/30 s di raffreddamento.
	controlla(absf(calore[0] - calore[1]) <= 1.0 / 30.0 / Tocco.SECONDI_PER_BLOCCO + 1e-9,
		"lo stesso giro a 30 e a 120 fps lascia lo stesso calore: %s" % str(calore))


## Il rosso azzera il bonus fino alla fine dell'attesa, e il bonus torna solo scaldando dopo.
func _prove_del_rosso() -> void:
	var p := _stella_accesa_con({"tocco_calore": 1})
	_swipe(p, 7)
	controlla(p.tocco.gonfiore == 0.0 and vicini(p.tocco.fattore_del_calore(p.albero), 1.1), "all'ultimo blocco verde il bonus e pieno")
	_swipe(p, 1)
	controlla(p.tocco.gonfiore == Tocco.ATTESA_DEL_ROSSO and p.tocco.calore == 0.0 and p.tocco.fattore_del_calore(p.albero) == 1.0,
		"arrivati al rosso il bonus si perde subito")
	p.avanza(9.9)
	_swipe(p, 5)
	controlla(p.tocco.calore == 0.0 and p.tocco.fattore_del_calore(p.albero) == 1.0, "durante l'attesa lo swipe non scalda")
	p.avanza(0.2)
	controlla(p.tocco.fattore_del_calore(p.albero) == 1.0, "finita l'attesa il bonus non torna da solo")
	_swipe(p, 5)
	controlla(vicini(p.tocco.fattore_del_calore(p.albero), 1.1), "dopo l'attesa si scalda di nuovo")


## I quattro nodi del calore, il nichel e il boro (R-COS-2153).
func _prove_dei_nodi_del_calore() -> void:
	var casi := [[{}, 5.0, 7.0, 5.0, 1.0], [{"tocco_innesco": 3}, 2.0, 7.0, 5.0, 1.0], [{"tocco_termostato": 2}, 5.0, 9.0, 5.0, 1.0],
		[{"tocco_trattenuto": 3}, 5.0, 7.0, 15.0, 1.0], [{"tocco_mano": 3}, 5.0, 7.0, 5.0, 2.5]]
	for c in casi:
		var a := Albero.new()
		a.livelli = c[0].duplicate()
		var b := Tocco.barra(a)
		controlla(vicini(b["giallo"], c[1]) and vicini(b["cima"], c[2]) and vicini(b["secondi_per_blocco"], c[3])
			and vicini(b["swipe"], c[4]), "la barra con %s: %s" % [str(c[0]), str(b)])
	var con_elementi := Albero.new()
	con_elementi.effetti_accesi = true
	con_elementi.livelli = {"nichel": 1, "boro": 1}
	var barra := Tocco.barra(con_elementi)
	controlla(vicini(barra["giallo"], 4.0) and vicini(barra["secondi_per_blocco"], 10.0),
		"il nichel toglie un blocco di giallo e il boro dimezza la perdita: %s" % str(barra))
	# Mano pesante si compra solo con il Termostato al massimo.
	var p := _partita_di_oggi()
	p.al_reset = true
	p.metallicita_spendibile = NumeroGrande.da(100)
	p.metallicita_totale = NumeroGrande.da(100)
	p.albero.livelli["tocco_calore"] = 1
	_apri_i_fratelli_prima(p, "tocco_mano")
	p.albero.livelli["tocco_termostato"] = 1
	controlla(not p.puo_comprare_nodo("tocco_mano"), "con il Termostato a meta Mano pesante non si compra")
	p.albero.livelli["tocco_termostato"] = 2
	controlla(p.puo_comprare_nodo("tocco_mano"), "con il Termostato al massimo Mano pesante si compra")


## Il fattore medio del calore e esatto: un passo lungo produce quanto tanti passi corti.
func _prove_del_calore_medio() -> void:
	var q := _stella_accesa_con({"tocco_calore": 3})
	var r := _stella_accesa_con({"tocco_calore": 3})
	_swipe(q, 7)
	_swipe(r, 7)
	var elio_q := q.quantita_prodotta("elio").a_float()
	q.avanza(60.0)
	for passo in 60000:
		r.avanza(0.001)
	var con_un_passo := q.quantita_prodotta("elio").a_float() - elio_q
	var con_tanti := r.quantita_prodotta("elio").a_float() - elio_q
	controlla(vicini(con_un_passo, con_tanti, 1e-4), "il calore medio di un passo di 60 s fa l'elio di 60.000 passi: %s e %s" % [con_un_passo, con_tanti])
	# A mano: 7 blocchi; 10 s con il bonus pieno (da 7 a 5), 25 s a scendere (bonus medio meta), poi niente.
	var atteso := q.produzione_al_secondo(1, false).a_float() * (60.0 + 0.3 * 10.0 + 0.3 * 0.5 * 25.0)
	controlla(vicini(con_un_passo, atteso, 1e-9), "calcolo a mano del calore medio: %s e %s" % [con_un_passo, atteso])


## La Pulsazione non c'e piu: chi l'aveva comprata riceve indietro la metallicita spesa, una volta sola.
func _prove_della_pulsazione_rimborsata() -> void:
	for l in [1, 2, 3]:
		var p := _partita_di_oggi()
		p.metallicita_spendibile = NumeroGrande.da(7)
		p.albero.livelli["tocco_pulsazione"] = l
		var riletta := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true)))
		var reso: int = [3, 8, 16][l - 1]
		controlla(riletta.metallicita_spendibile.confronta(7 + reso) == 0 and riletta.albero.livello("tocco_pulsazione") == 0,
			"la Pulsazione al livello %d rende %d di metallicita: %s" % [l, reso, riletta.metallicita_spendibile.a_float()])
		var ancora := Partita.da_dizionario(JSON.parse_string(JSON.stringify(riletta.a_dizionario(), "", false, true)))
		controlla(ancora.metallicita_spendibile.confronta(7 + reso) == 0, "il rimborso e uno solo")


## A schermo sta un evento per volta: gli altri pronti aspettano che finisca e la pausa, e comincia chi aspetta da piu
## tempo. Nessuno si perde.
func prova_un_evento_per_volta() -> void:
	var e := Eventi.new()
	var albero := Albero.new()
	var possibili := {}
	for nome in Eventi.NOMI:
		possibili[nome] = true
		e.stato[nome]["attesa"] = 100.0
	for k in 3:
		e.stato[Eventi.NOMI[k]]["attesa"] = 0.3 - 0.1 * k
	var visti := []
	var insieme := 0
	for i in 300:
		e.avanza(0.1, possibili, albero)
		var adesso := Eventi.NOMI.filter(e.visibile)
		insieme = maxi(insieme, adesso.size())
		for nome in adesso:
			if not nome in visti:
				visti.append(nome)
	controlla(insieme == 1, "mai piu di uno insieme: %d" % insieme)
	controlla(visti.slice(0, 3) == [Eventi.NOMI[2], Eventi.NOMI[1], Eventi.NOMI[0]],
		"in fila, prima chi aspetta da piu tempo: %s" % [visti])
	# Preso col dito, il prossimo aspetta la pausa.
	e = Eventi.new()
	for nome in Eventi.NOMI:
		e.stato[nome]["attesa"] = 100.0
	e.stato[Eventi.NOMI[0]]["attesa"] = 0.0
	e.avanza(0.1, possibili, albero)
	e.stato[Eventi.NOMI[1]]["attesa"] = 0.0
	controlla(e.prendi(Eventi.NOMI[0], albero), "il primo si prende")
	e.avanza(Eventi.CODA_DEL_GRUMO_PRESO, possibili, albero)
	controlla(not e.visibile(Eventi.NOMI[1]), "finche il moto del primo non e finito non ne arriva un altro")
	e.avanza(Eventi.PAUSA_TRA_DUE_EVENTI * 1.1, possibili, albero)
	controlla(e.visibile(Eventi.NOMI[1]), "dopo la pausa si")

extends "res://prove/base_delle_prove.gd"
## Le prove del capitolo 6 (passo 9b della scaletta, sessione 9b-8, versione 2.12.0): la run del Sole (R-COS-291,
## R-COS-292, R-COS-2285, da R-COS-607 a R-COS-613, R-COS-669 - R-COS-671), con il disco guidato e la fila dei corpi di ogni zona,
## l'apertura del capitolo (R-COS-240, R-COS-284), la Luna (R-COS-613), il completamento con l'eliosfera e la chiusura
## (R-COS-612), l'offline (R-COS-615), i due nodi del capitolo 6 (R-COS-982, R-COS-983), le voci dell'album Sistema
## Solare e il salvataggio. Dalla sessione 9b-9 (versione 2.13.0) anche la pagina fissa: le catene alla chiusura, la scala
## del tempo e il decadimento a ogni run (R-COS-720, R-COS-721, da R-COS-961 a R-COS-964, R-COS-966, da R-COS-992 a
## R-COS-995), le quattro voci Isotopi della run del Sole (A-COS-166) e lo strato 2 dell'album Sistema Solare (R-COS-991).
## Dalla sessione 9b-10 (versione 2.14.0) lo Sciame di meteore, con le Comete, la nube di Oort e i suoi due nodi (R-COS-914,
## R-COS-915, R-COS-917, R-COS-919), e i nomi degli eventi negli effetti dei nodi (A-COS-194).
##
## I numeri attesi li scrive il simulatore nel file dei casi (R-GEN-372), con tools/cosmo_casi_di_prova.py, e qui si
## leggono con caso("capitolo_6/..."); le chiamate del simulatore che li danno sono in
## tools/cosmo/casi_di_prova/capitolo_6.py. Le run del Sole ("capitolo_6/run") le gioca la run del Sole del prototipo
## con il giocatore del simulatore: la zona che riceve la polvere compra appena puo, tranne nelle pause.

const D := preload("res://logica/dati_degli_album.gd")
## Livelli e polvere con cui una zona fa tutta la sua fila in pochi minuti di run: le prove che guardano altro non
## aspettano le ore che dura davvero (prova_delle_run_del_sole).
const LIVELLI_PER_FARE_PRESTO := 125
const POLVERE_PER_FARE_PRESTO := 1e10


func prova_dei_numeri() -> void:
	var n: Dictionary = caso("capitolo_6/numeri")
	controlla(vicini(RunDelSole.FATTORE_DELLA_POLVERE, float(n["fattore_polvere"])), "il fattore della polvere della run del Sole (R-COS-608, R-COS-1015)")
	controlla(vicini(RunDelSole.ESPONENTE_DEL_LAVORO, float(n["esponente_del_lavoro"])), "l'esponente del lavoro dei corpi")
	for zona in RunDelSole.ZONE:
		controlla(vicini(RunDelSole.LAVORO_PER_LIVELLO[zona], float(n["lavoro_per_livello"][zona])), "il lavoro per livello della zona %s" % zona)
	controlla(RunDelSole.GIGANTI == int(n["giganti"]), "i giganti sono quattro")
	for zona in [RunDelSole.FREDDA, RunDelSole.CALDA]:
		var attesi: Array = n["zona_" + zona]
		var nostri: Array = RunDelSole.FILA[zona]
		controlla(nostri.size() == attesi.size(), "la fila della zona %s ha i corpi del simulatore" % zona)
		for i in mini(nostri.size(), attesi.size()):
			controlla(nostri[i][0] == attesi[i][0] and vicini(float(nostri[i][1]), float(attesi[i][1])) and bool(nostri[i][2]) == bool(attesi[i][2]),
				"il corpo %d della zona %s, %s, con la sua massa (R-COS-609, R-COS-669)" % [i + 1, zona, attesi[i][0]])
	controlla(RunDelSole.SOLIDI_PIU_ANTICHI == n["solidi_piu_antichi"], "i solidi piu antichi (R-COS-089)")
	controlla(RunDelSole.IO == n["io"][0] and RunDelSole.IO_CON == Array(n["io"][1]), "Io con Europa e Ganimede (R-COS-091)")
	controlla(RunDelSole.THEIA == n["luna_consuma"], "la Luna consuma Theia (R-COS-613)")
	controlla(Capitolo6.VOCI_DELLA_VITA == Array(n["voci_della_vita"]), "le voci della Vita, con Theia (R-COS-309)")
	controlla(Capitolo6.ELEMENTI_DELLA_VITA == Array(n["elementi_della_vita"]), "i sei elementi della biologia (R-COS-309)")
	controlla(Capitolo6.VOCI_PER_IL_CAPITOLO_6 == int(n["voci_per_il_capitolo_6"]) and
		Capitolo6.VOCI_COMUNI_DEI_PIANETI == Array(n["voci_comuni_dei_pianeti"]), "cinque delle sette voci comuni dei Pianeti (R-COS-284)")


## Gioca una run del Sole come il giocatore simulato: la zona attiva compra appena puo, tranne nelle pause, e alla fine
## di una pausa compra tutto. Avanza di evento in evento: un acquisto, un corpo, l'inizio o la fine di una pausa.
func _gioca_la_run_del_sole(r: RunDelSole, pause: Array, fino: float) -> void:
	for passo in 100000:
		var in_pausa := false
		var prossimo_bordo := INF
		for pa in pause:
			if r.secondi >= float(pa[0]) - 1e-9 and r.secondi < float(pa[1]) - 1e-9:
				in_pausa = true
				prossimo_bordo = minf(prossimo_bordo, float(pa[1]) - r.secondi)
			elif r.secondi < float(pa[0]):
				prossimo_bordo = minf(prossimo_bordo, float(pa[0]) - r.secondi)
		if not in_pausa:
			r.compra_da_solo()
		if r.secondi >= fino:
			break
		var attesa := minf(r.secondi_al_prossimo_corpo(), prossimo_bordo)
		if not in_pausa:
			attesa = minf(attesa, r.secondi_al_prossimo_acquisto())
		attesa = minf(attesa * (1.0 + 1e-12) + 1e-9, fino - r.secondi)
		r.avanza(maxf(attesa, 1e-9))


func _effetti(nodi: Dictionary) -> Dictionary:
	var a := Albero.new()
	for id in nodi:
		a.livelli[id] = int(nodi[id])
	return a.effetti_del_disco()


func prova_delle_run_del_sole() -> void:
	for c in caso("capitolo_6/run"):
		var r := RunDelSole.new()
		r.prepara(float(c["totale"]), c["righe"], _effetti(c["nodi"]))
		controlla(vicini(r.polvere_al_secondo, float(c["polvere_al_secondo"])), "%s: la polvere al secondo del simulatore" % c["nome"])
		var tempi: Dictionary = c["tempi"]
		var ultimo := 0.0
		for v in tempi:
			ultimo = maxf(ultimo, float(tempi[v]))
		_gioca_la_run_del_sole(r, c["pause"], ultimo + 1.0)
		controlla(vicini(r.fine_dei_giganti, float(c["fine_giganti"]), 1e-7), "%s: i giganti fatti al secondo del simulatore (%f, %f)" % [
			c["nome"], r.fine_dei_giganti, float(c["fine_giganti"])])
		controlla(vicini(r.completata_al, float(c["sec_completata"]), 1e-7), "%s: il completamento al secondo del simulatore (%f, %f)" % [
			c["nome"], r.completata_al, float(c["sec_completata"])])
		controlla(r.livelli[RunDelSole.FREDDA] == int(c["livelli_fredda"]), "%s: i livelli della zona fredda" % c["nome"])
		var sbagliati := []
		for v in tempi:
			if not r.fatti.has(v) or not vicini(float(r.fatti[v]), float(tempi[v]), 1e-7):
				sbagliati.append("%s (%s, %s)" % [v, r.fatti.get(v, "mai"), tempi[v]])
		controlla(sbagliati.is_empty(), "%s: ogni corpo arriva al secondo del simulatore %s" % [c["nome"], ", ".join(sbagliati)])
		controlla(r.fatti.has(RunDelSole.LUNA) and r.fatti.has(RunDelSole.ELIOSFERA), "%s: arrivano anche la Luna e l'eliosfera" % c["nome"])
		controlla(vicini(float(r.fatti[RunDelSole.ELIOSFERA]), float(c["sec_completata"]), 1e-7), "%s: l'eliosfera al completamento (R-COS-088)" % c["nome"])


func prova_della_fila_e_degli_acquisti() -> void:
	var r := RunDelSole.new()
	r.prepara(6000.0, {})
	controlla(r.fatti.has(RunDelSole.SOLE) and r.fatti.has(RunDelSole.SOLIDI_PIU_ANTICHI), "all'accensione il Sole e i solidi piu antichi (R-COS-076, R-COS-089)")
	controlla(r.zona_attiva() == RunDelSole.FREDDA and not r.gas_finito(), "prima dei giganti la polvere va alla zona fredda, con il gas (R-COS-608, R-COS-610)")
	r.polvere_prodotta[RunDelSole.FREDDA] += 1000.0
	controlla(not r.compra(RunDelSole.CALDA), "prima dei giganti la zona calda non si compra: la run e guidata")
	controlla(r.compra(RunDelSole.FREDDA, 3), "la zona fredda si compra con la sua polvere")
	var c := r.corpo_di_adesso(RunDelSole.FREDDA)
	controlla(c["nome"] == "Giove" and vicini(c["massa_del_corpo"], 317.8), "il primo corpo della zona fredda e Giove")
	r.avanza(200.0)
	c = r.corpo_di_adesso(RunDelSole.FREDDA)
	var atteso := RunDelSole.LAVORO_PER_LIVELLO[RunDelSole.FREDDA] * 3 * 200.0 / pow(317.8, 0.2) * 317.8 as float
	controlla(vicini(c["massa_del_nucleo"], atteso) and c["nome"] == "Giove", "il nucleo ha la parte della massa di Giove che e la parte del lavoro fatto")
	var polvere_fredda := r.polvere_disponibile(RunDelSole.FREDDA)
	r.avanza(600000.0)
	controlla(r.giganti_fatti() and r.zona_attiva() == RunDelSole.CALDA and r.gas_finito(), "dopo i giganti la polvere va alla zona calda e il gas e finito")
	controlla(r.polvere_disponibile(RunDelSole.FREDDA) >= polvere_fredda - 1e-6, "la polvere della zona fredda resta sua (R-COS-608)")
	controlla(r.fatti.has("Eris") and r.fatti.has("Anelli di Nettuno"), "dopo i giganti la zona fredda continua la fila con i livelli che ha")
	controlla(not r.compra(RunDelSole.FREDDA), "dopo i giganti la zona fredda non si compra piu")
	controlla(not r.completata() and r.corpi_fatti(RunDelSole.CALDA) == 0, "senza un livello della zona calda i rocciosi non ci sono")
	r.polvere_prodotta[RunDelSole.CALDA] += 100.0
	controlla(r.compra(RunDelSole.CALDA), "la zona calda si compra con la sua polvere")
	r.avanza(1000000.0)
	controlla(r.completata() and r.fatti.has(RunDelSole.LUNA) and r.fatti.has(RunDelSole.IO), "la run e completata, con la Luna e Io")
	var per_la_terra: float = 1.0 / RunDelSole.LAVORO_PER_LIVELLO[RunDelSole.CALDA]
	controlla(vicini(float(r.fatti["Theia"]) + per_la_terra, float(r.fatti["Terra"]), 1e-9), "Theia arriva subito prima della Terra, che chiede un lavoro di 1 (R-COS-293)")


## Ogni corpo della fila ha il suo momento: con un livello solo i corpi di una zona arrivano a distanza l'uno dall'altro, e
## chi pesa di piu si fa aspettare di piu.
func prova_dei_corpi_uno_alla_volta() -> void:
	var r := RunDelSole.new()
	r.prepara(6000.0, {})
	for zona in RunDelSole.ZONE:
		r.polvere_prodotta[zona] += 1000.0
		r.compra(zona, 10)
		r.avanza(200000.0)
		var prima := -1.0
		for c in RunDelSole.FILA[zona]:
			var quando: float = r.fatti.get(c[0], -1.0)
			controlla(quando > prima + 60.0, "%s arriva almeno un minuto dopo il corpo di prima" % c[0])
			prima = quando
	controlla(RunDelSole.lavoro_del_corpo(317.8) > RunDelSole.lavoro_del_corpo(1.0), "Giove chiede piu della Terra")


## Una run accesa quando i nuclei contavano la massa: i corpi fatti restano, il nucleo in corso tiene la sua parte, e la
## polvere passa alla scala di oggi.
func prova_della_run_in_corso_con_le_masse() -> void:
	var r := RunDelSole.new()
	r.prepara(6000.0, {})
	var d := r.a_dizionario()
	d.erase("lavoro")
	d["massa"] = {RunDelSole.FREDDA: 317.8 + 47.6, RunDelSole.CALDA: 0.0}
	d["fatti"]["Giove"] = 100.0
	d["scala_della_polvere"] = RunDelSole.SCALA_DELLA_POLVERE / 100.0
	d["polvere_prodotta"][RunDelSole.FREDDA] = 5.0
	d["polvere_spesa"][RunDelSole.FREDDA] = 4.0
	var q := RunDelSole.da_dizionario(JSON.parse_string(JSON.stringify(d)))
	var c := q.corpo_di_adesso(RunDelSole.FREDDA)
	controlla(c["nome"] == "Saturno" and vicini(c["massa_del_nucleo"], 47.6), "dopo Giove il nucleo di Saturno e a meta come prima")
	controlla(vicini(q.lavoro[RunDelSole.CALDA], 0.0) and q.corpo_di_adesso(RunDelSole.CALDA)["nome"] == "Marte", "la zona calda e ancora all'inizio")
	controlla(vicini(q.polvere_al_secondo, r.polvere_al_secondo * 100.0) and vicini(q.polvere_prodotta[RunDelSole.FREDDA], 500.0),
		"la polvere al secondo e quella arrivata passano alla scala di oggi")
	controlla(vicini(q.polvere_disponibile(RunDelSole.FREDDA), 496.0), "la polvere spesa non passa alla scala: i costi sono quelli di prima")
	var ancora := RunDelSole.da_dizionario(q.a_dizionario())
	controlla(vicini(ancora.polvere_al_secondo, q.polvere_al_secondo) and vicini(ancora.lavoro[RunDelSole.FREDDA], q.lavoro[RunDelSole.FREDDA]),
		"salvata di nuovo non cambia una seconda volta")
	for corpo in RunDelSole.FILA[RunDelSole.FREDDA]:
		d["fatti"][corpo[0]] = 100.0
	controlla(RunDelSole.da_dizionario(d).corpo_di_adesso(RunDelSole.FREDDA).is_empty(), "una fila finita resta finita")


func prova_della_massa_scritta() -> void:
	var m := SchedaDellaRunDelSole.massa_scritta
	controlla(m.call(0.0000181, 0.0000181) == "0,0000181", "Encelado si legge con tre cifre: %s" % m.call(0.0000181, 0.0000181))
	controlla(m.call(0.01239, 0.0248) == "0,0123", "il nucleo si taglia, non si arrotonda: %s" % m.call(0.01239, 0.0248))
	controlla(m.call(0.97, 1.0) == "0,97" and m.call(1.0, 1.0) == "1,00", "la Terra sale a centesimi: %s di %s" % [m.call(0.97, 1.0), m.call(1.0, 1.0)])
	controlla(m.call(317.79, 317.8) == "317,7" and m.call(317.8, 317.8) == "317,8", "Giove con un decimale: %s di %s" % [m.call(317.79, 317.8), m.call(317.8, 317.8)])
	controlla(m.call(0.10699, 0.107) == "0,106", "il nucleo non arriva a Marte prima del tempo: %s" % m.call(0.10699, 0.107))


func prova_dei_nodi_del_capitolo_6() -> void:
	var n: Dictionary = caso("capitolo_6/nodi")
	for id in n["costi"]:
		var attesi: Array = n["costi"][id]
		var nostri := Albero.costi_del_nodo(id)
		controlla(nostri.size() == attesi.size(), "%s ha i livelli del simulatore" % id)
		for i in mini(nostri.size(), attesi.size()):
			controlla(int(nostri[i]) == int(attesi[i]), "%s, livello %d: costa %d come nel simulatore (R-COS-1002)" % [id, i + 1, int(attesi[i])])
		controlla(int(Albero.dati_del_nodo(id)["dal_capitolo"]) == 6, "%s c'e dal capitolo 6 (R-COS-970)" % id)
		for l in n["effetti"][id].size():
			var e := _effetti({id: l})
			var attesi_e: Dictionary = n["effetti"][id][l]
			var uguali := e.size() == attesi_e.size()
			for k in attesi_e:
				uguali = uguali and e.has(k) and vicini(float(e[k]), float(attesi_e[k]))
			controlla(uguali, "%s al livello %d ha l'effetto del simulatore" % [id, l])


func prova_delle_voci_dell_album() -> void:
	var del_sole := D.VOCI.filter(func(v): return v["album"] == "Sistema Solare")
	controlla(del_sole.size() == 33, "le 33 voci del Sistema Solare nel prototipo, dalla 2.14.0")
	var dalla_run := [RunDelSole.SOLE, RunDelSole.SOLIDI_PIU_ANTICHI, RunDelSole.IO, RunDelSole.LUNA, RunDelSole.ELIOSFERA]
	for zona in RunDelSole.ZONE:
		for c in RunDelSole.FILA[zona]:
			dalla_run.append(c[0])
	for nome in dalla_run:
		var v: Dictionary = Album.new().dati_della_voce(nome)
		controlla(not v.is_empty() and v["album"] == "Sistema Solare" and v["via"] == "sole", "%s e una voce del Sistema Solare, dalla run del Sole" % nome)
		var t := Album.testi_di(nome)
		controlla(t.has("riga") and t.has("testo") and t.has("indizio"), "%s ha i testi dei documenti" % nome)
		controlla(Album.new().istruzione(nome) != "", "%s ha l'istruzione della sagoma" % nome)
	controlla(dalla_run.size() == 30, "le voci della run del Sole sono tutte le trenta")
	controlla(D.VOCI_DEI_CAPITOLI_CHIUSI["Sistema Solare"] == [["Capitolo 6", 33]], "il capitolo 6 ha 33 voci")
	# Le tre voci dello Sciame di meteore, dopo Eris come nella tabella dei documenti.
	var nomi := del_sole.map(func(v): return v["nome"])
	var dopo_eris: int = nomi.find("Eris") + 1
	controlla(nomi.slice(dopo_eris, dopo_eris + 3) == ["Comete", "Sciame di meteore", "Nube di Oort"],
		"le Comete, lo Sciame di meteore e la nube di Oort stanno dopo Eris")
	for nome in ["Comete", "Sciame di meteore", "Nube di Oort"]:
		var t := Album.testi_di(nome)
		controlla(t.has("riga") and t.has("testo") and t.has("indizio") and t.has("contorno"), "%s ha i testi dei documenti" % nome)
		controlla(Album.new().istruzione(nome) != "", "%s ha l'istruzione della sagoma" % nome)
	controlla(Nomi.voce("Sciame di meteore") == "Stelle cadenti" and Nomi.voce("Comete") == "Ghiacci con la coda"
		and Nomi.voce("Nube di Oort") == "La nube mai vista", "i nomi descrittivi delle tre voci (R-COS-083, R-COS-648, R-COS-084)")


## Una partita al capitolo 5 con quello che apre il capitolo 6 al prossimo reset.
func _pronta_per_il_capitolo_6(totale: float = 6000.0) -> Partita:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	p.apri_il_capitolo(3)
	p.banco.kilonove_totali = 1
	p.apri_il_capitolo(4)
	p.apri_il_capitolo(5)
	p.elementi_totali["uranio"] = NumeroGrande.da(1.0)
	p.elementi_totali["torio"] = NumeroGrande.da(1.0)
	for v in ["Disco protoplanetario", "Pianeta terrestre", "Super-Terra", "Mini-Nettuno", "Nettuniano"]:
		p.album.aggiungi_copia(v)
	p.aggiorna_righe()
	return p


func _accendi(p: Partita) -> void:
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * p.albero.idrogeno_per_tap(R.IDROGENO_PER_TAP))
	p.avanza(t0)
	p.tieni_premuto(t0)


func prova_dell_apertura_e_della_run_del_sole() -> void:
	# Senza uranio e torio il capitolo 6 non si apre (R-COS-284).
	var senza := _pronta_per_il_capitolo_6()
	senza.elementi_totali.erase("torio")
	_gioca_fino_all_avviso(senza)
	senza.fai_reset()
	controlla(not senza.aperto_il_capitolo(6) and not senza.e_la_run_del_sole, "senza il torio il capitolo 6 non si apre")
	var p := _pronta_per_il_capitolo_6()
	p.compagno.resto = Compagno.PULSAR
	var classe_di_prima := p.classe
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(p.aperto_il_capitolo(6) and p.capitolo() == 6 and r["capitolo_nuovo"] == 6, "il reset con cinque voci comuni e uranio e torio apre il capitolo 6 (R-COS-240)")
	controlla(r.get("prossima_run_del_sole", false) and p.e_la_run_del_sole and p.classe == Classi.INTERMEDIA,
		"la run dopo e la run del Sole, con la stella intermedia (R-COS-2285, R-COS-291)")
	controlla(not p.puo_scegliere_la_classe() and not p.puo_scegliere_il_compagno(""), "nella run del Sole la stella e il compagno non si scelgono")
	controlla(p.quota_del_compagno() == 0.0 and p.compagno.resto == Compagno.PULSAR, "il disco del Sole e senza compagno, e il resto resta al posto")
	controlla(not p.album.aperto("Sistema Solare"), "prima dell'accensione l'album Sistema Solare e chiuso")
	_accendi(p)
	controlla(p.fase == Partita.Fase.ACCESA and p.run_del_sole.attiva and not p.disco.attivo, "all'accensione parte la run del Sole, senza il disco del capitolo 5")
	controlla(p.album.copie_di("Sole") == 1 and p.album.copie_di("Solidi più antichi") == 1 and p.album.aperto("Sistema Solare"),
		"all'accensione il Sole e i solidi piu antichi, e l'album Sistema Solare si apre (R-COS-755)")
	controlla(vicini(p.run_del_sole.polvere_al_secondo, Disco.POLVERE_BASE * p.metallicita_totale.a_float() / Capitolo4.SOGLIA_POLVERE * RunDelSole.FATTORE_DELLA_POLVERE * float(p.effetti_tavola.get("disco", {}).get("polvere", 1.0))),
		"la polvere del Sole: quella del disco, con la metallicita dopo il reset, per il fattore")
	controlla(not p.puo_comprare(0, 1), "acceso, il Sole non ha generatori da comprare (R-COS-607)")
	controlla(p.tocca_stella_accesa().is_empty() and p.avanza_eventi(10.0).is_empty(), "il tocco non da niente e gli eventi non compaiono")
	controlla(not p.puo_fare_reset(), "la run del Sole non si chiude prima del completamento")
	var prodotto_prima := p.quantita_prodotta("idrogeno")
	p.run_del_sole.polvere_prodotta[RunDelSole.FREDDA] += POLVERE_PER_FARE_PRESTO
	controlla(p.compra_zona(RunDelSole.FREDDA, LIVELLI_PER_FARE_PRESTO), "la zona fredda si compra dalla partita")
	p.avanza(500.0)
	controlla(p.quantita_prodotta("idrogeno").confronta(prodotto_prima) == 0 and not p.avviso, "il Sole non produce e non ha avviso")
	p.run_del_sole.polvere_prodotta[RunDelSole.CALDA] += POLVERE_PER_FARE_PRESTO
	controlla(p.compra_zona(RunDelSole.CALDA, LIVELLI_PER_FARE_PRESTO), "dopo i giganti la zona calda si compra dalla partita")
	p.avanza(500.0)
	controlla(p.run_del_sole.completata() and p.album.copie_di("Eliosfera") == 1, "completata, arriva l'eliosfera")
	controlla(p.album.copie_di("Luna") == 1 and p.album.copie_di("Theia") == 1 and p.album.disponibili("Theia") == 0,
		"la Luna consuma Theia, che resta nell'album (R-COS-613, R-GEN-244)")
	controlla(p.album.copie_di("Terra") == 1 and p.album.copie_di("Giove") == 1 and p.album.copie_di("Io") == 1, "le voci arrivano con i loro corpi")
	controlla(p.run_del_sole.corpi_che_mancano() == 0 and p.puo_fare_reset() and p.arrivata_alla_fine(), "con tutti i corpi la run del Sole si chiude")
	var spendibile := p.metallicita_spendibile.a_float()
	var numero := p.numero_run
	var c := p.fai_reset()
	controlla(c.get("run_del_sole", false) and c["completata"] and "Terra" in c["corpi"], "il riepilogo della chiusura ha i corpi")
	controlla(p.sole_fatto and not p.e_la_run_del_sole and p.classe == classe_di_prima and p.numero_run == numero + 1,
		"dopo la chiusura si torna alle run normali, con la classe di prima")
	controlla(vicini(p.metallicita_spendibile.a_float(), spendibile), "la chiusura non da metallicita (R-COS-612)")
	controlla(p.al_reset and not p.puo_comprare_nodo("nebulosa_massiccia"), "la chiusura non compra nodi (R-COS-612)")
	controlla(c.has("galassia"), "alla chiusura la galassia da la sua parte della cattura lenta (R-COS-728)")
	controlla(p.quota_del_compagno() > 0.0, "la run dopo il compagno torna a lavorare")
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(not p.e_la_run_del_sole, "la run del Sole si gioca una volta sola (R-COS-2285)")


func prova_dell_offline() -> void:
	# Un reset fatto offline non avvia la run del Sole (R-COS-2285).
	var p := _pronta_per_il_capitolo_6()
	_gioca_fino_all_avviso(p)
	p.in_assenza = true
	p.fai_reset()
	p.in_assenza = false
	controlla(p.aperto_il_capitolo(6) and not p.e_la_run_del_sole, "offline il reset apre il capitolo 6 ma non avvia la run del Sole")
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(p.e_la_run_del_sole, "al primo reset con il giocatore parte la run del Sole")
	# Offline con il Reset automatico e l'acquisto automatico la run del Sole si chiude da sola quando ci sono tutti.
	var q := _pronta_per_il_capitolo_6(20000.0)
	q.albero.livelli["reset_auto"] = 1
	q.albero.livelli["rotazione"] = 7
	q.albero.livelli["stella_dopo"] = 1
	_gioca_fino_all_avviso(q)
	q.fai_reset()
	_accendi(q)
	controlla(q.e_la_run_del_sole and q.run_del_sole.attiva, "la run del Sole e accesa")
	_quasi_completata(q)
	var esito := q.gioca_offline(30000.0)
	controlla(q.sole_fatto and not q.e_la_run_del_sole, "offline, con il Reset automatico, la run del Sole si chiude da sola (R-COS-612)")
	controlla(esito["supernove"].size() >= 1 and esito["supernove"][0].get("run_del_sole", false), "la chiusura e tra i reset dell'offline")
	for corpo in RunDelSole.FILA[RunDelSole.FREDDA]:
		controlla(esito["supernove"][0].get("corpi", []).has(corpo[0]), "chiusa da sola, %s c'e" % corpo[0])
	# Completata ma con lune e anelli che mancano: non si chiude, ne a mano ne da sola.
	var u := _pronta_per_il_capitolo_6(20000.0)
	u.albero.livelli["reset_auto"] = 1
	u.albero.livelli["rotazione"] = 7
	u.albero.livelli["stella_dopo"] = 1
	_gioca_fino_all_avviso(u)
	u.fai_reset()
	_accendi(u)
	var sole := u.run_del_sole
	sole.polvere_prodotta[RunDelSole.FREDDA] += POLVERE_PER_FARE_PRESTO
	u.compra_zona(RunDelSole.FREDDA, LIVELLI_PER_FARE_PRESTO)
	while not sole.giganti_fatti():
		u.avanza(10.0)
	sole.livelli[RunDelSole.FREDDA] = 1
	sole.polvere_prodotta[RunDelSole.CALDA] += POLVERE_PER_FARE_PRESTO
	u.compra_zona(RunDelSole.CALDA, LIVELLI_PER_FARE_PRESTO)
	while not sole.fatti.has("Plutone") or not sole.fatti.has("Fascia di Kuiper"):
		u.avanza(1000.0)
	controlla(sole.completata() and sole.corpi_che_mancano() > 0 and not u.puo_fare_reset(), "completata senza gli anelli: il giocatore non la puo chiudere (R-COS-612)")
	controlla(u.fai_reset().is_empty() and u.e_la_run_del_sole, "chiesto lo stesso, il reset non chiude la run del Sole")
	controlla(not u.arrivata_alla_fine() and not u.reset_automatico_pronto(), "il Reset automatico aspetta le lune e gli anelli (R-COS-612)")
	u.gioca_offline(3000.0)
	controlla(u.e_la_run_del_sole, "offline, con dei corpi che mancano, la run del Sole resta aperta")
	sole.livelli[RunDelSole.FREDDA] = LIVELLI_PER_FARE_PRESTO
	var a_schermo := Partita.da_dizionario(JSON.parse_string(JSON.stringify(u.a_dizionario())))
	a_schermo.avanza(30000.0)
	controlla(a_schermo.run_del_sole.corpi_che_mancano() == 0 and a_schermo.puo_fare_reset() and a_schermo.reset_automatico_pronto(), "a schermo, con tutti i corpi, la run si puo chiudere e il Reset automatico e pronto")
	u.gioca_offline(30000.0)
	controlla(u.sole_fatto and u.album.copie_di("Anelli di Nettuno") >= 1, "offline si chiude dopo gli ultimi anelli")
	# Senza il Reset automatico la run del Sole va avanti con il fattore offline e aspetta il giocatore.
	var s := _pronta_per_il_capitolo_6(20000.0)
	s.albero.livelli["rotazione"] = 7
	_gioca_fino_all_avviso(s)
	s.fai_reset()
	_accendi(s)
	_quasi_completata(s)
	s.gioca_offline(30000.0)
	controlla(s.e_la_run_del_sole and s.run_del_sole.completata(), "senza il Reset automatico la run del Sole completata aspetta il giocatore")


func prova_del_salvataggio() -> void:
	var p := _pronta_per_il_capitolo_6()
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	_accendi(p)
	p.run_del_sole.polvere_prodotta[RunDelSole.FREDDA] += 100000.0
	p.compra_zona(RunDelSole.FREDDA, 20)
	p.avanza(300.0)
	var d := p.a_dizionario()
	var q := Partita.da_dizionario(JSON.parse_string(JSON.stringify(d)))
	controlla(q.aperto_il_capitolo(6) and q.e_la_run_del_sole and q.classe_prima_del_sole == p.classe_prima_del_sole, "il salvataggio tiene il capitolo 6 e la run del Sole")
	controlla(vicini(q.run_del_sole.lavoro[RunDelSole.FREDDA], p.run_del_sole.lavoro[RunDelSole.FREDDA]) and
		q.run_del_sole.livelli[RunDelSole.FREDDA] == 20 and q.run_del_sole.fatti.size() == p.run_del_sole.fatti.size(),
		"il salvataggio tiene il disco del Sole e i corpi fatti")
	q.avanza(100.0)
	p.avanza(100.0)
	controlla(vicini(q.run_del_sole.lavoro[RunDelSole.FREDDA], p.run_del_sole.lavoro[RunDelSole.FREDDA]), "riletta, la run del Sole va avanti uguale")


## Una run del Sole quasi alla fine: la zona fredda ha tanti livelli e aspetta 300 secondi il prossimo, la calda non ne ha
## nessuno e li compra quando i giganti sono fatti, cosi gli acquisti cadono dentro l'assenza e l'offline deve farli. Quanto dura la run del Sole lo guardano i casi del
## simulatore (prova_delle_run_del_sole).
func _quasi_completata(p: Partita) -> void:
	var r := p.run_del_sole
	r.livelli[RunDelSole.FREDDA] = LIVELLI_PER_FARE_PRESTO
	r.polvere_prodotta[RunDelSole.FREDDA] = r.costo(RunDelSole.FREDDA) - 300.0 * r.polvere_al_secondo
	r.polvere_prodotta[RunDelSole.CALDA] = r.costo(RunDelSole.CALDA, LIVELLI_PER_FARE_PRESTO) - 300.0 * r.polvere_al_secondo
	controlla(not r.puo_comprare(RunDelSole.FREDDA) and r.secondi_al_prossimo_acquisto() > 0.0, "il primo acquisto e ancora da aspettare")


## L'assenza durante la run del Sole dice la polvere arrivata e i corpi nati, non quelli di prima (R-COS-2408).
func prova_dell_assenza_nella_run_del_sole() -> void:
	var p := _pronta_per_il_capitolo_6(20000.0)
	_gioca_fino_all_avviso(p)
	controlla(p.gioca_offline(1.0)["sole"].is_empty(), "fuori dalla run del Sole niente")
	p.fai_reset()
	_accendi(p)
	var sole := p.run_del_sole
	sole.polvere_prodotta[RunDelSole.FREDDA] += POLVERE_PER_FARE_PRESTO
	p.compra_zona(RunDelSole.FREDDA, LIVELLI_PER_FARE_PRESTO)
	var prima := sole.polvere_in_tutto()
	var esito := p.gioca_offline(3000.0)
	controlla(esito["sole"]["polvere"] > 0.0 and vicini(esito["sole"]["polvere"], sole.polvere_in_tutto() - prima),
		"la polvere arrivata: %s" % [esito["sole"]])
	controlla("Giove" in esito["sole"]["corpi"] and not RunDelSole.SOLE in esito["sole"]["corpi"],
		"i corpi nati, senza quelli di prima: %s" % [esito["sole"]["corpi"]])
	var righe := Interfaccia.frasi_del_sole(esito["sole"])
	controlla(righe.size() == 2 and Nomi.voce("Giove") in righe[1], "una frase per la polvere e una per i corpi: %s" % [righe])
	var finestre := Finestre.new()
	var ui := Interfaccia.new(p, finestre)
	var note := ui._note_dell_assenza(esito).map(func(riga): return riga.text if "text" in riga else "")
	controlla(righe.all(func(frase): return frase in note), "la finestra dell'assenza le mostra: %s" % [note])
	ui.free()
	finestre.free()
	controlla(Interfaccia.frasi_del_sole(p.gioca_offline(0.0)["sole"]).is_empty(), "senza niente di nuovo nessuna frase")
	controlla(Interfaccia.frasi_del_sole({"polvere": 0.003, "corpi": []}).is_empty(), "una polvere che si leggerebbe zero non si dice")
	controlla("+5,2." in Interfaccia.frasi_del_sole({"polvere": 5.234, "corpi": []})[0], "la polvere come nella scheda del disco")


## Il Sole che si accende da solo durante l'assenza: la finestra dice lui e la sua polvere.
func prova_del_sole_acceso_durante_l_assenza() -> void:
	var p := _pronta_per_il_capitolo_6(20000.0)
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(p.e_la_run_del_sole and p.fase == Partita.Fase.INNESCO, "la run del Sole aspetta l'innesco")
	controlla(p.gioca_offline(600.0)["sole"].is_empty(), "senza gli automatismi resta spento, e non si dice niente")
	p.albero.livelli["reset_auto"] = 1
	p.albero.livelli["stella_dopo"] = 1
	var esito: Dictionary = p.gioca_offline(600.0)["sole"]
	controlla(p.fase == Partita.Fase.ACCESA and RunDelSole.SOLE in esito.get("corpi", []) and
		vicini(esito.get("polvere", 0.0), p.run_del_sole.polvere_in_tutto()), "acceso da solo, dice il Sole e tutta la polvere: %s" % [esito])


## La run del Sole accesa portata al completamento con la polvere data subito, e chiusa.
func _completa_e_chiudi_il_sole(p: Partita) -> void:
	for zona in RunDelSole.ZONE:
		p.run_del_sole.polvere_prodotta[zona] += POLVERE_PER_FARE_PRESTO
		p.compra_zona(zona, LIVELLI_PER_FARE_PRESTO)
		p.avanza(500.0)
	controlla(p.run_del_sole.completata(), "la run del Sole e completata")
	p.fai_reset()
	controlla(p.sole_fatto, "la run del Sole e chiusa")


## Il dizionario di una partita come lo scriveva un salvataggio senza la scala della polvere del Sole.
func _senza_la_scala(p: Partita) -> Dictionary:
	var d := p.a_dizionario()
	d.erase("scala_della_polvere_del_sole")
	d["run_del_sole"].erase("scala_della_polvere")
	return d


## La base dello strato 2 alla chiusura, con un salvataggio di prima: la run del Sole gia accesa la porta alla scala di oggi,
## una volta sola anche se si salva piu volte; quella non ancora accesa nasce con la scala di oggi.
func prova_della_chiusura_di_un_salvataggio_di_prima() -> void:
	var p := _pronta_per_il_capitolo_6()
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	var da_accendere := Partita.da_dizionario(_senza_la_scala(p))
	_accendi(p)
	var accesa := Partita.da_dizionario(Partita.da_dizionario(_senza_la_scala(p)).a_dizionario())
	_accendi(da_accendere)
	for q in [p, da_accendere, accesa]:
		_completa_e_chiudi_il_sole(q)
	var base := p.polvere_della_chiusura_del_sole
	controlla(base > 0.0 and vicini(da_accendere.polvere_della_chiusura_del_sole, base),
		"una run del Sole non ancora accesa nasce con la scala di oggi")
	controlla(vicini(accesa.polvere_della_chiusura_del_sole, base * RunDelSole.SCALA_DELLA_POLVERE / RunDelSole.SCALA_SE_NON_E_SCRITTA),
		"una run del Sole gia accesa chiude con la polvere alla scala di oggi")
	controlla(vicini(accesa.polvere_dal_sole, accesa.polvere_della_chiusura_del_sole), "la polvere delle run dopo riparte dalla stessa scala")


## Un salvataggio senza la scala della polvere del Sole ha la polvere a SCALA_SE_NON_E_SCRITTA: si rilegge
## alla scala di oggi, e allo strato 2 dell'album manca la stessa parte di prima. Lo stesso per la
## polvere di una run del Sole in corso.
func prova_della_scala_nei_salvataggi_di_prima() -> void:
	var p := _dopo_il_sole()
	p.polvere_della_chiusura_del_sole = 14.0
	p.polvere_dal_sole = 35.0
	var d := p.a_dizionario()
	var uguale := Partita.da_dizionario(d)
	controlla(vicini(uguale.polvere_dal_sole, 35.0) and vicini(uguale.polvere_della_chiusura_del_sole, 14.0),
		"un salvataggio di oggi si rilegge con la stessa polvere")
	d.erase("scala_della_polvere_del_sole")
	var q := Partita.da_dizionario(d)
	var scala := RunDelSole.SCALA_DELLA_POLVERE / RunDelSole.SCALA_SE_NON_E_SCRITTA
	controlla(vicini(q.polvere_della_chiusura_del_sole, 14.0 * scala) and vicini(q.polvere_dal_sole, 35.0 * scala),
		"un salvataggio di prima si rilegge alla scala di oggi")
	var ancora := Partita.da_dizionario(q.a_dizionario())
	controlla(vicini(ancora.polvere_dal_sole, q.polvere_dal_sole), "salvato di nuovo non si riscala una seconda volta")
	var r := RunDelSole.new()
	r.prepara(6000.0, {})
	var di_oggi := r.a_dizionario()
	controlla(vicini(RunDelSole.da_dizionario(di_oggi).polvere_al_secondo, r.polvere_al_secondo), "una run di oggi si rilegge con la stessa polvere")
	controlla(vicini(r.polvere_al_secondo, RunDelSole.SCALA_DELLA_POLVERE * 6000.0 / 1e6), "la scala e la polvere al secondo per la metallicita")
	di_oggi.erase("scala_della_polvere")
	var di_prima := RunDelSole.da_dizionario(di_oggi)
	controlla(vicini(di_prima.polvere_al_secondo, r.polvere_al_secondo * scala), "una run del Sole di prima passa alla scala di oggi")
	# La polvere al secondo che la 1.0.0-alpha.4 dava a 6.000 di metallicita, con i suoi numeri.
	di_oggi["polvere_al_secondo"] = 0.041 * 6000.0 / 1960.0 * 0.0089
	controlla(vicini(RunDelSole.da_dizionario(di_oggi).polvere_al_secondo, r.polvere_al_secondo),
		"una run del Sole accesa nella 1.0.0-alpha.4 ha la polvere di una accesa oggi")


# ---------- la pagina fissa, le voci Isotopi della run del Sole e lo strato 2 dell'album (sessione 9b-9) ----------

## Le righe della run del Sole come dizionario {"chi aiuta|elemento": moltiplicatore}, per confrontarle senza l'ordine.
func _righe_per_chiave(righe: Array) -> Dictionary:
	var d := {}
	for t in righe:
		d["%s|%s" % [t[0], t[1]]] = float(t[2])
	return d


func _stesse_righe(nostre: Array, attese: Array) -> bool:
	var a := _righe_per_chiave(nostre)
	var b := _righe_per_chiave(attese)
	if a.size() != b.size():
		return false
	for k in b:
		if not a.has(k) or not vicini(a[k], b[k]):
			return false
	return true


func _stessi_numeri(nostri: Dictionary, attesi: Dictionary, tolleranza: float = 1e-9) -> bool:
	for k in attesi:
		if not vicini(float(nostri.get(k, 0.0)), float(attesi[k]), tolleranza):
			return false
	for k in nostri:
		if not attesi.has(k) and absf(float(nostri[k])) > 0.0:
			return false
	return true


func _livelli(d: Dictionary) -> Dictionary:
	var l := {}
	for e in d:
		l[e] = int(d[e])
	return l


func prova_della_pagina_fissa() -> void:
	var c: Dictionary = caso("capitolo_6/pagina")
	for e in c["soglie"]:
		controlla(vicini(Tavola.soglia(e), float(c["soglie"][e])), "la soglia di %s dalla run del Sole tipo (R-COS-966)" % e)
	var isotopi: Dictionary = caso("capitolo_6/isotopi")
	controlla(PaginaFissa.ELEMENTI_DEL_DECADIMENTO == Array(isotopi["elementi_del_decadimento"]), "gli elementi del decadimento sono quelli del simulatore (R-COS-614)")
	controlla(Capitolo6.ISOTOPI_CON_L_ELEMENTO == isotopi["con_l_elemento"] and Capitolo6.ISOTOPI_CON_LA_RIGA == isotopi["con_la_riga"]
		and Capitolo6.ISOTOPI_NELLO_STRATO_2 == isotopi["nello_strato_2"], "le quattro voci Isotopi della run del Sole e le loro vie (A-COS-166)")
	controlla(vicini(PaginaFissa.ANNI_AL_SECONDO, float(c["anni_al_secondo"])) and vicini(PaginaFissa.ETA_DEL_SISTEMA_SOLARE, float(c["eta_del_sistema_solare"])),
		"la scala del tempo della pagina fissa (R-COS-962)")
	for k in c["catene"].size():
		var cat: Dictionary = c["catene"][k]
		var righe: Array = RigheDellaTavola.effetti(_livelli(cat["livelli"]))["trasformazioni_sole"]
		controlla(_stesse_righe(righe, cat["righe"]), "con i livelli %d le righe della run del Sole sono quelle del simulatore, con le parti (R-COS-717)" % (k + 1))
		controlla(_stessi_numeri(PaginaFissa.catene(cat["totali"], righe), cat["dati"]), "con i livelli %d le catene danno quello che da il simulatore (R-COS-720)" % (k + 1))
	for e in c["parti_alla_nascita"]:
		var nostre := PaginaFissa.parti_alla_nascita(e)
		var attese: Array = c["parti_alla_nascita"][e]
		var uguali := nostre.size() == attese.size()
		for i in mini(nostre.size(), attese.size()):
			uguali = uguali and vicini(float(nostre[i][0]), float(attese[i][0])) and vicini(float(nostre[i][1]), float(attese[i][1]))
		controlla(uguali, "le parti di %s alla nascita del Sistema Solare (R-COS-963)" % e)
	for t in c["tratti"]:
		for e in t["frazioni"]:
			controlla(vicini(PaginaFissa.frazione_decaduta(e, float(t["da"]), float(t["a"])), float(t["frazioni"][e])),
				"la parte di %s che decade tra %s e %s anni" % [e, t["da"], t["a"]])
		controlla(_stessi_numeri(PaginaFissa.decadimento_tra(c["scorta"], c["righe_dei_tratti"], float(t["da"]), float(t["a"])), t["decadimento"]),
			"il decadimento della pagina tra %s e %s anni (R-COS-961)" % [t["da"], t["a"]])
	for e in c["eta_dopo"]:
		controlla(vicini(PaginaFissa.eta_dopo(float(e[0]), float(e[1])), float(e[2])), "l'eta del Sistema Solare dopo %s secondi da %s anni" % [e[1], e[0]])
	controlla(PaginaFissa.decadimento_tra({}, c["righe_dei_tratti"], 0.0, 1e9).is_empty(), "senza scorta la pagina non da niente")


## Il frettoloso a sessioni del simulatore, dalla run del Sole in poi: alla chiusura le catene e la scorta, poi per ogni run
## l'eta e cio che la pagina da, con i livelli dell'inizio di ogni run.
func prova_della_partita_del_frettoloso() -> void:
	var c: Dictionary = caso("capitolo_6/partita_del_frettoloso")
	var sole: Dictionary = c["sole"]
	var righe: Array = RigheDellaTavola.effetti(_livelli(sole["livelli"]))["trasformazioni_sole"]
	controlla(_stesse_righe(righe, sole["righe"]), "alla run del Sole del frettoloso le righe sono quelle del simulatore")
	var inizio := {}
	for e in sole["inizio"]:
		inizio[e] = NumeroGrande.da(float(sole["inizio"][e]))
	var dalle_catene := PaginaFissa.catene(PaginaFissa.totali_delle_catene(inizio, righe), righe)
	var attese := {}
	for e in sole["elementi"]:
		var q := float(sole["elementi"][e]) - float(sole["galassia"].get(e, 0.0))
		if q > 0.0:
			attese[e] = q
	var date := {}
	for e in dalle_catene:
		if dalle_catene[e] > 0.0:
			date[e] = dalle_catene[e]
	controlla(_stessi_numeri(date, attese), "alla chiusura le catene danno quello che danno nel simulatore: protoattinio, radio, promezio, calcio e argon")
	var scorta := PaginaFissa.scorta(inizio)
	controlla(_stessi_numeri(scorta, sole["pagina_fissa"]), "la scorta della pagina fissa sono le teste dell'inizio della run del Sole (R-COS-724)")
	var eta := PaginaFissa.eta_dopo(0.0, float(sole["secondi_di_decadimento"]))
	controlla(vicini(eta, float(sole["eta_della_pagina"])), "alla chiusura l'eta del Sistema Solare e quella del simulatore")
	for r in c["run"]:
		var righe_r: Array = RigheDellaTavola.effetti(_livelli(r["livelli"]))["trasformazioni_sole"]
		controlla(_stesse_righe(righe_r, r["righe"]), "run %d: le righe della run del Sole sono quelle del simulatore" % int(r["run"]))
		var dopo := PaginaFissa.eta_dopo(eta, float(r["secondi"]))
		controlla(vicini(dopo, float(r["eta_della_pagina"])), "run %d: l'eta del Sistema Solare dopo la run" % int(r["run"]))
		controlla(_stessi_numeri(PaginaFissa.decadimento_tra(scorta, righe_r, eta, dopo), r["decadimento"]),
			"run %d: la pagina fissa da quello che da nel simulatore" % int(r["run"]))
		eta = dopo


## Il decadimento nella partita: gli elementi del decadimento e le voci Isotopi all'accensione, le catene e la scorta alla
## chiusura, il decadimento al reset di ogni run dopo, lo strato 2 delle voci Isotopi e dell'album, il salvataggio.
func prova_del_decadimento_nella_partita() -> void:
	var p := _pronta_per_il_capitolo_6()
	p.elementi_totali["uranio"] = NumeroGrande.da(23.0)
	p.elementi_totali["torio"] = NumeroGrande.da(41.0)
	p.elementi_totali["plutonio"] = NumeroGrande.da(0.12)
	p.elementi_totali["potassio"] = NumeroGrande.da(2700.0)
	p.elementi_totali["cloro"] = NumeroGrande.da(40.0)
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	controlla(p.e_la_run_del_sole, "la run del Sole parte")
	_accendi(p)
	controlla(PaginaFissa.ELEMENTI_DEL_DECADIMENTO.all(func(e): return e in p.album.elementi_visti),
		"all'accensione gli elementi del decadimento arrivano nella Tavola (R-COS-614)")
	controlla(PaginaFissa.ELEMENTI_DEL_DECADIMENTO.all(func(e): return not p.elementi_totali.has(e)),
		"gli elementi del decadimento non hanno una quantita loro all'accensione (R-COS-722)")
	for v in ["Uranio-238", "Torio-232", "Cloro-36", "Potassio-40"]:
		controlla(p.album.copie_di(v) == 1, "all'accensione arriva la voce %s (A-COS-166)" % v)
	controlla(p.isotopi_del_sole_all_arrivo.size() == 3 and vicini(p.isotopi_del_sole_all_arrivo["Uranio-238"], p.elementi_totali["uranio"].a_float()),
		"uranio-238, potassio-40 e cloro-36 si segnano il totale del loro elemento all'arrivo")
	var uranio_prima: float = p.elementi_totali["uranio"].a_float()
	var righe: Array = PaginaFissa.trasformazioni(p.effetti_tavola)
	var attese := PaginaFissa.catene(PaginaFissa.totali_delle_catene(p.elementi_totali, righe), righe)
	p.run_del_sole.polvere_prodotta[RunDelSole.FREDDA] += POLVERE_PER_FARE_PRESTO
	p.compra_zona(RunDelSole.FREDDA, LIVELLI_PER_FARE_PRESTO)
	p.avanza(500.0)
	p.run_del_sole.polvere_prodotta[RunDelSole.CALDA] += POLVERE_PER_FARE_PRESTO
	p.compra_zona(RunDelSole.CALDA, LIVELLI_PER_FARE_PRESTO)
	p.avanza(500.0)
	controlla(p.run_del_sole.completata(), "la run del Sole e completata")
	p.avanza(200.0)
	var dopo_il_completamento := p.secondi_di_run - (p.secondi_all_accensione + p.run_del_sole.completata_al)
	var c := p.fai_reset()
	controlla(c.has("catene") and c["catene"].has("radio") and c["catene"].has("protoattinio") and c["catene"].has("calcio"),
		"alla chiusura le catene danno radio, protoattinio e, con la riga del potassio, calcio (R-COS-720)")
	controlla(vicini(c["catene"]["radio"].a_float(), float(attese["radio"])), "il radio delle catene e quello delle righe dell'inizio della run")
	controlla(vicini(p.pagina_fissa.get("uranio", 0.0), uranio_prima) and p.pagina_fissa.size() == 4,
		"la scorta della pagina sono plutonio, uranio, torio e potassio dell'inizio della run (R-COS-724)")
	controlla(dopo_il_completamento >= 200.0 and vicini(p.eta_della_pagina, dopo_il_completamento * PaginaFissa.ANNI_AL_SECONDO),
		"i secondi dopo il completamento fanno decadere la pagina gia nella run del Sole")
	controlla(not c["decadimento"].is_empty(), "il decadimento dal completamento alla chiusura da qualcosa")
	controlla(p.polvere_della_chiusura_del_sole > 0.0 and vicini(p.polvere_dal_sole, p.polvere_della_chiusura_del_sole),
		"alla chiusura si segna la polvere della run del Sole, la base dello strato 2 dell'album (R-COS-991)")
	var radio_prima: float = p.elementi_totali["radio"].a_float()
	var eta_prima := p.eta_della_pagina
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(r.has("decadimento") and r["decadimento"].has("radio"), "al reset della run dopo la pagina fissa decade e da il radio (R-COS-721)")
	controlla(p.elementi_totali["radio"].a_float() > radio_prima, "il radio della Tavola cresce")
	controlla(p.eta_della_pagina > eta_prima and vicini(r["eta_della_pagina"], p.eta_della_pagina), "l'eta del Sistema Solare avanza con i secondi di run (R-COS-962)")
	# Lo strato 2 delle voci Isotopi: la copia n a n volte il totale dell'arrivo, una per reset (R-COS-903).
	p.elementi_totali["uranio"] = NumeroGrande.da(uranio_prima * 3.0)
	controlla(Capitolo6.isotopi_verso_lo_strato_2(p) == ["Uranio-238"] and p.album.copie_di("Uranio-238") == 2,
		"con l'uranio a tre volte l'arrivo l'uranio-238 prende una copia sola a reset")
	Capitolo6.isotopi_verso_lo_strato_2(p)
	controlla(p.album.copie_di("Uranio-238") == DatiDegliAlbum.COPIE_PER_LO_STRATO_2, "al reset dopo arriva allo strato 2")
	controlla(p.album.copie_di("Torio-232") == 1, "il torio-232 resta a una copia: il suo strato 2 e l'orologio del finale (R-COS-907)")
	# Lo strato 2 dell'album Sistema Solare: a tre volte la polvere della chiusura, tutte le voci che ci sono (R-COS-991).
	controlla(Capitolo6.strato_2_se_e_ora(p).is_empty(), "sotto tre volte la polvere della chiusura lo strato 2 non arriva")
	p.polvere_dal_sole = p.polvere_della_chiusura_del_sole * 3.0
	var prese := Capitolo6.strato_2_se_e_ora(p)
	controlla("Terra" in prese and "Sole" in prese and p.album.copie_di("Terra") == DatiDegliAlbum.COPIE_PER_LO_STRATO_2
		and p.album.strati_di("Giove") == 2, "a tre volte la polvere tutte le voci del Sistema Solare prendono lo strato 2")
	controlla(Capitolo6.strato_2_se_e_ora(p).is_empty(), "lo strato 2 arriva una volta sola")
	# Il salvataggio tiene la pagina e la polvere.
	var q := Partita.da_dizionario(JSON.parse_string(JSON.stringify(p.a_dizionario(), "", false, true)))
	controlla(_stessi_numeri(q.pagina_fissa, p.pagina_fissa) and vicini(q.eta_della_pagina, p.eta_della_pagina)
		and vicini(q.polvere_dal_sole, p.polvere_dal_sole) and q.isotopi_del_sole_all_arrivo.size() == 3,
		"il salvataggio tiene la pagina fissa, l'eta, la polvere e i totali dell'arrivo degli isotopi")
	# Una partita senza la pagina non decade.
	var nuova := _partita_di_oggi()
	controlla(PaginaFissa.al_reset(nuova, 100.0).is_empty(), "prima della run del Sole la pagina fissa non da niente")


func prova_delle_voci_isotopi_del_sole() -> void:
	for v in ["Uranio-238", "Torio-232", "Potassio-40", "Cloro-36"]:
		var d: Dictionary = Album.new().dati_della_voce(v)
		controlla(not d.is_empty() and d["album"] == "Isotopi" and d["via"] == "sole" and d["capitolo"] == 6, "%s e una voce Isotopi della run del Sole" % v)
		var t := Album.testi_di(v)
		controlla(t.has("riga") and t.has("testo") and t.has("indizio"), "%s ha i testi dei documenti" % v)
		controlla(Album.dati_dello_strato_2(d).size() == 4, "%s ha i quattro campi dello strato 2" % v)
		controlla(Album.new().istruzione(v) != "", "%s ha l'istruzione della sagoma" % v)
	controlla(Album.protoni_e_neutroni(Album.new().dati_della_voce("Uranio-238")) == [92, 146], "l'uranio-238 ha 92 protoni e 146 neutroni")
	controlla(Tavola.come_si_ottiene("radio").contains("run del Sole") and Tavola.come_si_ottiene("promezio").contains("si spezza"),
		"la scheda dice come arrivano gli elementi del decadimento")


## Chi manca all'accensione della run del Sole arriva dopo, al primo reset in cui la sua condizione c'e, senza prendere due
## copie insieme; prima della run del Sole non arriva niente (R-COS-020, R-COS-653).
func prova_degli_isotopi_che_arrivano_dopo_la_run_del_sole() -> void:
	var prima := _pronta_per_il_capitolo_6()
	prima.elementi_totali["cloro"] = NumeroGrande.da(40.0)
	_gioca_fino_all_avviso(prima)
	prima.fai_reset()
	controlla(prima.album.copie_di("Cloro-36") == 0, "prima della run del Sole il cloro-36 non arriva")
	var p := _dopo_il_sole()
	for e in ["cloro", "potassio"]:
		p.elementi_totali.erase(e)
	p._nuova_run()
	p.elementi_totali["cloro"] = NumeroGrande.da(40.0)
	p.elementi_totali["potassio"] = NumeroGrande.da(2700.0)
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla("Cloro-36" in r["voci"] and p.album.copie_di("Cloro-36") == 1, "il cloro-36 arriva al primo reset con il cloro nella Tavola")
	controlla(p.isotopi_del_sole_all_arrivo.has("Cloro-36")
		and vicini(p.isotopi_del_sole_all_arrivo["Cloro-36"], p.elementi_totali["cloro"].a_float()), "e si segna il cloro del suo arrivo")
	controlla(p.album.copie_di("Potassio-40") == 0, "la riga del potassio si legge all'inizio della run: non ancora")
	_gioca_fino_all_avviso(p)
	r = p.fai_reset()
	controlla("Potassio-40" in r["voci"] and p.album.copie_di("Potassio-40") == 1, "al reset dopo, con la riga accesa, arriva il potassio-40")
	controlla(p.voci_della_run_del_sole.is_empty(), "e non entrano tra le voci della run del Sole")


# ---------- lo Sciame di meteore ----------

## Una partita dopo la run del Sole, con le voci comuni della run del Sole nell'album e la stella accesa: come la partita
## che chiude la run del Sole in prova_dell_apertura_e_della_run_del_sole, senza giocarla.
func _dopo_il_sole() -> Partita:
	var p := _pronta_per_il_capitolo_6()
	p.apri_il_capitolo(6)
	p.sole_fatto = true
	for v in Capitolo6.VOCI_DELLA_VITA:
		p.album.aggiungi_copia(v)
	_accendi(p)
	return p


func prova_dello_sciame_di_meteore() -> void:
	var c: Dictionary = caso("capitolo_6/sciame")
	var d: Dictionary = Eventi.DATI[RicompenseDegliEventi.SCIAME]
	var e: Dictionary = c["evento"]
	controlla(vicini(d["intervallo"][0], e["attesa"][0]) and vicini(d["intervallo"][1], e["attesa"][1])
		and vicini(d["a_schermo"], e["a_schermo"]), "i numeri dello Sciame di meteore sono quelli del simulatore (R-COS-917)")
	for id in c["costi"]:
		var attesi: Array = c["costi"][id].map(func(x): return int(x))
		controlla(Albero.costi_del_nodo(id) == attesi, "i costi di %s sono quelli del simulatore (R-COS-1009)" % id)
		controlla(int(Albero.dati_del_nodo(id)["dal_capitolo"]) == int(c["dal_capitolo"][id]), "%s c'e dal capitolo 6 (R-COS-915)" % id)
	controlla(Albero.NODI_DEGLI_EVENTI[RicompenseDegliEventi.SCIAME] == {"frequenza": "sciame_frequenza", "raccolta": "sciame_raccolta"},
		"lo Sciame ha la frequenza e la raccolta automatica")
	# Non compare prima della run del Sole, ne nella run del Sole (R-COS-919, R-COS-1349); dopo, con la Terra, si.
	var prima := _pronta_per_il_capitolo_6()
	_accendi(prima)
	controlla(not prima.condizioni_degli_eventi()[RicompenseDegliEventi.SCIAME], "prima della run del Sole lo Sciame non compare")
	var nel_sole := _pronta_per_il_capitolo_6()
	_gioca_fino_all_avviso(nel_sole)
	nel_sole.fai_reset()
	_accendi(nel_sole)
	nel_sole.album.aggiungi_copia("Terra")
	controlla(nel_sole.e_la_run_del_sole and nel_sole.avanza_eventi(500.0).is_empty()
		and not nel_sole.eventi.visibile(RicompenseDegliEventi.SCIAME), "nella run del Sole, anche con la Terra, lo Sciame non compare")
	var p := _dopo_il_sole()
	controlla(p.fase == Partita.Fase.ACCESA and p.condizioni_degli_eventi()[RicompenseDegliEventi.SCIAME],
		"dopo la run del Sole, con la Terra e la stella accesa, compare (R-COS-914)")
	var senza_terra := _dopo_il_sole()
	senza_terra.album.copie.erase("Terra")
	controlla(not senza_terra.condizioni_degli_eventi()[RicompenseDegliEventi.SCIAME], "senza la Terra nell'album non compare (R-COS-343)")
	# Il primo tocco: la voce dell'evento, le Comete e, con i quattro giganti, la nube di Oort (R-COS-295, R-COS-296).
	p.eventi.stato[RicompenseDegliEventi.SCIAME]["visibile"] = true
	var esito := p.tocca_evento(RicompenseDegliEventi.SCIAME)
	controlla(esito["voci"] == ["Sciame di meteore", "Comete", "Nube di Oort"] and p.album.copie_di("Sciame di meteore") == 1
		and p.album.copie_di("Comete") == 1 and p.album.copie_di("Nube di Oort") == 1,
		"il primo tocco da lo Sciame di meteore, le Comete e la nube di Oort")
	# Il secondo: solo un'altra copia della voce dell'evento; le Comete e la nube restano a una copia (R-COS-430).
	p.eventi.stato[RicompenseDegliEventi.SCIAME]["visibile"] = true
	esito = p.tocca_evento(RicompenseDegliEventi.SCIAME)
	controlla(esito["voci"] == ["Sciame di meteore"] and p.album.copie_di("Sciame di meteore") == 2 and p.album.copie_di("Comete") == 1
		and p.album.copie_di("Nube di Oort") == 1, "il secondo tocco da solo una copia dello Sciame di meteore")
	# Lo Sciame ha lo strato 2 con le sue copie, alla terza (R-COS-648).
	p.eventi.stato[RicompenseDegliEventi.SCIAME]["visibile"] = true
	p.tocca_evento(RicompenseDegliEventi.SCIAME)
	controlla(p.album.strati_di("Sciame di meteore") == 2, "alla terza copia lo Sciame di meteore ha lo strato 2")
	# Senza uno dei giganti le Comete arrivano, la nube di Oort no.
	var q := _dopo_il_sole()
	q.album.copie.erase("Nettuno")
	q.eventi.stato[RicompenseDegliEventi.SCIAME]["visibile"] = true
	esito = q.tocca_evento(RicompenseDegliEventi.SCIAME)
	controlla(q.album.copie_di("Comete") == 1 and q.album.copie_di("Nube di Oort") == 0 and not "Nube di Oort" in esito["voci"],
		"senza i quattro giganti la nube di Oort non arriva")
	# Lo strato 2 delle Comete e della nube di Oort arriva al reset dopo il loro arrivo, se la polvere e gia a tre volte
	# quella della chiusura (R-COS-991, R-COS-1361); lo Sciame di meteore no: ha le sue copie.
	var r := _dopo_il_sole()
	r.polvere_della_chiusura_del_sole = 10.0
	r.polvere_dal_sole = 100.0
	r.eventi.stato[RicompenseDegliEventi.SCIAME]["visibile"] = true
	r.tocca_evento(RicompenseDegliEventi.SCIAME)
	_gioca_fino_all_avviso(r)
	r.fai_reset()
	controlla(r.album.strati_di("Comete") == 2 and r.album.strati_di("Nube di Oort") == 2 and r.album.copie_di("Sciame di meteore") == 1,
		"al reset dopo il loro arrivo le Comete e la nube di Oort hanno lo strato 2, lo Sciame no")
	# La stella ferma all'avviso non ha eventi (R-COS-860).
	var m := _pronta_per_il_capitolo_6()
	m.apri_il_capitolo(6)
	m.sole_fatto = true
	for v in Capitolo6.VOCI_DELLA_VITA:
		m.album.aggiungi_copia(v)
	m.album.aggiungi_copia("Buco nero stellare")
	m.scegli_classe(Classi.MOLTO_MASSICCIA)
	_gioca_fino_all_avviso(m)
	controlla(m.classe == Classi.MOLTO_MASSICCIA and m.stella_ferma()
		and not m.condizioni_degli_eventi()[RicompenseDegliEventi.SCIAME], "con la stella ferma lo Sciame non compare")
	# Il salvataggio tiene le voci.
	var di_nuovo := Partita.da_dizionario(p.a_dizionario())
	controlla(di_nuovo.album.copie_di("Sciame di meteore") == 3 and di_nuovo.album.copie_di("Nube di Oort") == 1, "le voci si salvano")


func prova_della_raccolta_dello_sciame() -> void:
	# Con il nodo della raccolta uno Sciame che nessuno tocca da lo stesso la voce, le Comete e la nube (R-COS-915).
	var p := _dopo_il_sole()
	p.albero.livelli["sciame_raccolta"] = 1
	p.eventi.stato[RicompenseDegliEventi.SCIAME]["visibile"] = true
	p.eventi.stato[RicompenseDegliEventi.SCIAME]["trascorso"] = 100.0
	var raccolti := p.avanza_eventi(0.1)
	controlla(raccolti.size() == 1 and p.album.copie_di("Sciame di meteore") == 1 and p.album.copie_di("Comete") == 1
		and p.album.copie_di("Nube di Oort") == 1, "lo Sciame raccolto con il nodo da le stesse voci del tocco")
	# Senza il nodo e un'occasione mancata.
	var q := _dopo_il_sole()
	q.eventi.stato[RicompenseDegliEventi.SCIAME]["visibile"] = true
	q.eventi.stato[RicompenseDegliEventi.SCIAME]["trascorso"] = 100.0
	q.avanza_eventi(0.1)
	controlla(q.album.copie_di("Comete") == 0 and q.album.falliti.get(RicompenseDegliEventi.SCIAME, 0) == 1,
		"senza il nodo lo Sciame non toccato e un'occasione mancata")
	var a := Albero.new()
	a.livelli["sciame_frequenza"] = 10
	controlla(vicini(a.fattore_frequenza(RicompenseDegliEventi.SCIAME), 0.512, 1e-6), "Sciami più frequenti al livello 10: l'attesa per 0,512")


func prova_dello_sciame_nella_partita_del_frettoloso() -> void:
	# Il frettoloso a sessioni del simulatore non tocca: aspetta e raccoglie. Run per run, con i livelli dei nodi di quella
	# run, gli Sciami non toccati arrivano se c'e il nodo della raccolta (R-COS-2178):
	# devono arrivare le stesse copie, e nella prima le Comete e la nube di Oort (R-COS-914, R-COS-919).
	var c: Array = caso("capitolo_6/sciame/partita_del_frettoloso")
	var p := _dopo_il_sole()
	var uguali := true
	var con_le_voci := 0
	for r in c:
		if r["classe"] == "sole":
			continue
		for id in r["livelli"]:
			p.albero.livelli[id] = int(r["livelli"][id])
		var copie := 0
		var voci := []
		for k in int(r["perse"]):
			if p.albero.raccoglie(RicompenseDegliEventi.SCIAME):
				var esito := RicompenseDegliEventi.ricompensa(p, RicompenseDegliEventi.SCIAME)
				copie += 1
				voci.append_array(esito["voci"].filter(func(v): return v != RicompenseDegliEventi.SCIAME))
		if copie != int(r["copie"]) or voci != r["voci"]:
			uguali = false
			print("  run %d: copie %d contro %d, voci %s contro %s" % [r["run"], copie, r["copie"], voci, r["voci"]])
		if not r["voci"].is_empty():
			con_le_voci += 1
	controlla(uguali, "le copie dello Sciame e le voci che porta sono quelle del simulatore, run per run")
	controlla(con_le_voci == 1, "nella partita del frettoloso le Comete e la nube di Oort arrivano in una run sola, insieme")


func prova_dei_nomi_negli_effetti_dei_nodi() -> void:
	# Negli effetti dei nodi degli eventi gli eventi e le voci hanno il nome a schermo, il descrittivo (A-COS-194).
	for evento in Albero.NODI_DEGLI_EVENTI:
		for scala in Albero.NODI_DEGLI_EVENTI[evento]:
			var effetto: String = Albero.dati_del_nodo(Albero.NODI_DEGLI_EVENTI[evento][scala])["effetto"]
			controlla(("[voce:%s]" % evento) in effetto, "l'effetto di %s nomina l'evento con il segno della voce" % Albero.NODI_DEGLI_EVENTI[evento][scala])
	var a_schermo := Nomi.effetto_del_nodo(Albero.dati_del_nodo("sciame_raccolta")["effetto"])
	controlla(a_schermo.begins_with("Stelle cadenti ") and not "[" in a_schermo, "a schermo l'effetto dice Stelle cadenti")
	var condizione := Nomi.effetto_del_nodo(PaginaDelNodo.CONDIZIONI["sciame_raccolta"])
	controlla("Ghiacci con la coda" in condizione and not "[" in condizione, "e la sua pagina dice che la prima volta arrivano i Ghiacci con la coda")
	controlla(Nomi.effetto_del_nodo(Albero.dati_del_nodo("collisione_frequenza")["effetto"]).begins_with("Collisione nel disco più spesso"),
		"la Collisione si chiama Collisione nel disco anche nell'albero")
	controlla(Nomi.effetto_del_nodo(TestiDellAlbero.effetto_del_nodo("berillio_frequenza", 10)) == Nomi.nel_testo(
		"Berillio-8 più spesso: attesa ×0,512."),
		"Berillio-8 resta il suo tassello")

extends "res://prove/base_delle_prove.gd"
## Le prove del capitolo 2 (prompt 75): il capitolo, la scelta della classe, la stella molto massiccia contro il
## simulatore, il suo reset e il salvataggio. I numeri attesi li scrive il simulatore nel file dei casi (R-GEN-318,
## A-GEN-088), con tools/cosmo_casi_di_prova.py, e qui si leggono con caso("capitolo_2/molto_massiccia"): l'avviso e
## le accensioni della prima run, il fattore di resa a totale 40 e la metallicita del reset. Le chiamate del
## simulatore che li danno sono in tools/cosmo/casi_di_prova/capitolo_2.py.


## Una partita appena resettata, con la metallicita totale data: e il momento della scelta. L'albero degli elementi e aperto
## come quello di un giocatore arrivato a quella metallicita (_apri_l_albero): sotto 40 senza i nodi del capitolo 2.
func _partita_al_reset(totale: float) -> Partita:
	var p := Partita.new()
	_apri_l_albero(p, totale)
	p.metallicita_totale = NumeroGrande.da(totale)
	p.al_reset = true
	return p


# ---------- il capitolo e le classi aperte (R-COS-222, R-COS-248) ----------

func prova_del_capitolo() -> void:
	controlla(Classi.capitolo(39.0) == 1 and Classi.capitolo(40.0) == 2, "il capitolo 2 si apre a metallicita totale 40")
	controlla(Classi.aperta(Classi.MASSICCIA, 0.0), "la massiccia e aperta dal capitolo 1")
	controlla(not Classi.aperta(Classi.MOLTO_MASSICCIA, 39.0) and Classi.aperta(Classi.MOLTO_MASSICCIA, 40.0),
		"la molto massiccia si apre con il capitolo 2")
	controlla(Classi.aperta(Classi.INTERMEDIA, 40.0) and Classi.giocabile(Classi.INTERMEDIA, 40.0),
		"l'intermedia e aperta a 40, e il prototipo la gioca (dalla 2.2.1)")
	controlla(not Classi.giocabile(Classi.NUBE_TROPPO_PICCOLA, 39.0) and Classi.giocabile(Classi.NUBE_TROPPO_PICCOLA, 40.0),
		"la nube troppo piccola si prova dal capitolo 2 (dalla 2.2.2)")
	controlla(not Classi.c_e_una_scelta(39.0) and Classi.c_e_una_scelta(40.0), "la scelta compare dal capitolo 2")
	# Con l'albero degli elementi il capitolo 2 si apre con il nodo Stella molto massiccia (R-COS-1450), che si compra dalla
	# soglia: il reset che passa la soglia non apre il capitolo da solo, e lo apre l'acquisto del nodo.
	var p := Partita.new()
	_apri_l_albero(p, 35.0)
	p.metallicita_totale = NumeroGrande.da(35.0)
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(r["capitolo_nuovo"] == 0 and p.capitolo() == 1,
		"il reset che porta il totale da 35 a %s non apre il capitolo 2 senza il nodo" % r["totale_dopo"].testo())
	p.metallicita_spendibile = NumeroGrande.da(50)
	controlla(p.compra_nodo(AlberoDegliElementi.NODO_DEL_CAPITOLO_2) and p.capitolo() == 2,
		"comprato il nodo Stella molto massiccia, il capitolo 2 e aperto")
	controlla(p.classe_aperta(Classi.MOLTO_MASSICCIA) and p.c_e_una_scelta(), "e la stella molto massiccia si sceglie")
	_gioca_fino_all_avviso(p)
	controlla(p.fai_reset()["capitolo_nuovo"] == 0, "il reset dopo non annuncia niente")


# ---------- la scelta (R-COS-219) ----------

func prova_della_scelta() -> void:
	var p := _partita_al_reset(20.0)
	controlla(not p.puo_scegliere_la_classe(), "nel capitolo 1 non si sceglie")
	controlla(not p.scegli_classe(Classi.MOLTO_MASSICCIA) and p.classe == Classi.MASSICCIA,
		"nel capitolo 1 la molto massiccia non si sceglie")
	p = _partita_al_reset(40.0)
	controlla(p.puo_scegliere_la_classe(), "al reset del capitolo 2 si sceglie")
	controlla(p.scegli_classe(Classi.INTERMEDIA) and p.classe == Classi.INTERMEDIA, "l'intermedia si sceglie")
	controlla(p.scegli_classe(Classi.MOLTO_MASSICCIA) and p.classe == Classi.MOLTO_MASSICCIA, "la molto massiccia si sceglie")
	p.tocca()
	controlla(not p.scegli_classe(Classi.MASSICCIA) and p.classe == Classi.MOLTO_MASSICCIA,
		"dopo il primo tap la run e partita: la classe non cambia")


# ---------- la molto massiccia contro il simulatore (R-COS-363) ----------

func prova_della_molto_massiccia_contro_il_simulatore() -> void:
	var p := _partita_di_oggi()
	p.classe = Classi.MOLTO_MASSICCIA
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	p.avanza(t0)
	p.tieni_premuto(t0)
	var accensioni := []
	for k in R.GENERATORI.size():
		accensioni.append(-1.0)
	for passo in 100000:
		_compra_come_il_simulatore(p)
		for k in R.GENERATORI.size():
			if accensioni[k] < 0.0 and p.livelli[k] > 0:
				accensioni[k] = p.secondi_di_run
		if p.avviso:
			break
		p.avanza(_prossimo_evento(p))
	var dal_simulatore: Dictionary = caso("capitolo_2/molto_massiccia")
	controlla(vicini(p.secondi_all_avviso, dal_simulatore["secondo_dell_avviso"], 1e-6),
		"la molto massiccia arriva all'avviso al secondo %.4f, il simulatore dice %.4f" % [
		p.secondi_all_avviso, dal_simulatore["secondo_dell_avviso"]])
	var attese: Array = dal_simulatore["accensioni"]
	for k in attese.size():
		controlla(absf(accensioni[k] - attese[k]) < 0.01,
			"molto massiccia: %s acceso al secondo %.3f invece di %.3f" % [R.GENERATORI[k]["nome"], accensioni[k], attese[k]])
	# I "livelli_finali" del simulatore sono quelli alla fine del suo orizzonte, dopo l'avviso: non si confrontano.
	# Il fattore di resa della fascia da 25 a 40 masse solari (R-COS-553), a totale 40.
	p.metallicita_totale = NumeroGrande.da(dal_simulatore["totale"])
	controlla(vicini(p.fattore_di_resa(), dal_simulatore["fattore_di_resa"]),
		"fattore di resa della molto massiccia a totale %d: %f" % [dal_simulatore["totale"], p.fattore_di_resa()])
	p.classe = Classi.MASSICCIA
	controlla(vicini(p.fattore_di_resa(), dal_simulatore["fattore_di_resa_della_massiccia"]), "e della massiccia: %f" % p.fattore_di_resa())
	p.classe = Classi.MOLTO_MASSICCIA
	# Meta della metallicita (R-COS-363): (10.000 x 1,0434)^(1/4) x 0,5 = 5,05, per difetto 5.
	controlla(p.metallicita_della_formula().a_float() == dal_simulatore["metallicita"],
		"la molto massiccia rende %d, meta della massiccia" % dal_simulatore["metallicita"])


# ---------- la stella si ferma all'avviso (R-COS-223, R-COS-228) ----------

func prova_della_stella_ferma() -> void:
	var p := _partita_di_oggi()
	p.classe = Classi.MOLTO_MASSICCIA
	p.albero.livelli["venti"] = 1
	_gioca_fino_all_avviso(p)
	controlla(p.stella_ferma(), "all'avviso la molto massiccia si ferma")
	var ferro := p.quantita_prodotta("ferro").a_float()
	controlla(vicini(ferro, R.SOGLIA_FINE_VITA, 1e-9), "si ferma con il ferro della soglia: %f" % ferro)
	var venti := p.venti_della_run()
	var idrogeno := p.quantita_prodotta("idrogeno").a_float()
	p.avanza(600.0)
	controlla(p.quantita_prodotta("ferro").a_float() == ferro and p.quantita_prodotta("idrogeno").a_float() == idrogeno,
		"ferma, non produce piu niente")
	controlla(vicini(p.venti_della_run(), venti), "i venti contano solo fino all'avviso")
	controlla(not p.generatore_acceso(0) and not p.puo_comprare(0, 1), "ferma, non si comprano livelli")
	controlla(p.tocca_stella_accesa().is_empty(), "ferma, il tocco non da niente")
	controlla(not p.condizioni_degli_eventi().values().has(true), "ferma, niente eventi")
	controlla(p.puo_fare_reset(), "il reset si fa")
	# Un passo lungo che scavalca l'avviso: la stella produce fino all'avviso e poi si ferma, anche a meta passo.
	var q := _partita_di_oggi()
	q.classe = Classi.MOLTO_MASSICCIA
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	q.avanza(t0)
	q.tieni_premuto(t0)
	for k in R.GENERATORI.size():
		q.livelli[k] = 30
	q.avanza(100000.0)
	controlla(q.avviso and vicini(q.quantita_prodotta("ferro").a_float(), R.SOGLIA_FINE_VITA, 1e-9),
		"un passo lungo si ferma al ferro della soglia: %f" % q.quantita_prodotta("ferro").a_float())
	controlla(vicini(q.secondi_di_run, t0 + 100000.0), "il tempo passa tutto")
	# La massiccia invece continua (R-COS-228).
	var m := _partita_di_oggi()
	_gioca_fino_all_avviso(m)
	var ferro_m := m.quantita_prodotta("ferro").a_float()
	m.avanza(60.0)
	controlla(not m.stella_ferma() and m.quantita_prodotta("ferro").a_float() > ferro_m, "la massiccia dopo l'avviso produce ancora")


# ---------- il reset della molto massiccia ----------

func prova_del_reset_della_molto_massiccia() -> void:
	var dal_simulatore: Dictionary = caso("capitolo_2/molto_massiccia")
	var p := _partita_al_reset(dal_simulatore["totale"])
	p.scegli_classe(Classi.MOLTO_MASSICCIA)
	# Un seme con cui il primo tentativo del Collasso diretto (45%) va a vuoto: questo e il reset normale, con la
	# supernova. Il primo numero a caso del seme deve essere almeno 0,45.
	var seme := 1
	var prova_del_seme := RandomNumberGenerator.new()
	for s in range(1, 1000):
		prova_del_seme.seed = s
		if prova_del_seme.randf() >= 0.5:
			seme = s
			break
	p.album.caso.seed = seme
	_gioca_fino_all_avviso(p)
	p.avanza(30.0)
	var r := p.fai_reset()
	controlla(not "Collasso diretto, senza supernova" in r["voci"], "con questo seme il collasso diretto non arriva")
	controlla(r["classe"] == Classi.MOLTO_MASSICCIA, "il riepilogo dice la classe")
	controlla("Buco nero stellare" in r["voci"], "la molto massiccia lascia il buco nero")
	controlla(not "Stella di neutroni" in r["voci"], "e non la stella di neutroni")
	# A-COS-162: tra 25 e 40 masse solari il buco nero nasce per ricaduta dopo una supernova debole (F-COS-253):
	# il reset normale da anche il Resto di supernova e la luce della supernova, come nel simulatore.
	controlla(["Resto di supernova", "Nichel-56", "Cobalto-56", "Ferro-56"].all(func(v): return v in r["voci"]),
		"e le voci della supernova (A-COS-162): %s" % [r["voci"]])
	controlla(not r["voci"].any(func(v): return v in ["Pulsar", "Magnetar", "Titanio-44", "Alluminio-26", "Ferro-60"]),
		"le voci rare della massiccia non tentano")
	controlla(p.resti_delle_stelle_chiuse() == ["buco nero"], "nello sfondo un buco nero")
	controlla(absf(p.ultime_durate[Classi.MOLTO_MASSICCIA] - dal_simulatore["secondo_dell_avviso"] / 60.0) < 0.01,
		"la durata dell'ultima run si misura fino all'avviso: %f minuti" % p.ultime_durate[Classi.MOLTO_MASSICCIA])
	controlla(r["metallicita_guadagnata"].a_float() == dal_simulatore["metallicita"],
		"la molto massiccia da %d di metallicita a totale %d" % [dal_simulatore["metallicita"], dal_simulatore["totale"]])
	controlla(not r["elementi_dell_esplosione"].is_empty(), "gli elementi dell'esplosione arrivano anche dalla molto massiccia")
	controlla(p.classe == Classi.MOLTO_MASSICCIA, "la run dopo resta della stessa classe")


## Il collasso diretto, raro per caso con la garanzia (R-COS-038, R-COS-544: partenza 45%, certo al tentativo 20 dalla
## 2.4.1, A-COS-054; il passo lo prova prove_della_tavola_e_degli_album.gd contro il simulatore): da il
## buco nero e la metallicita normale (R-COS-257), e il riepilogo prende il suo nome.
func prova_del_collasso_diretto() -> void:
	const COLLASSO := "Collasso diretto, senza supernova"
	var dal_simulatore: Dictionary = caso("capitolo_2/molto_massiccia")
	var p := _partita_al_reset(dal_simulatore["totale"])
	p.scegli_classe(Classi.MOLTO_MASSICCIA)
	controlla(vicini(p.album.probabilita(COLLASSO), 0.45), "il primo tentativo ha il 45%")
	p.album.falliti[COLLASSO] = DatiDegliAlbum.TENTATIVI_DELLA_CERTEZZA - 1
	controlla(vicini(p.album.probabilita(COLLASSO), 1.0), "dopo 19 tentativi a vuoto e certo")
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(r["nome"] == "Collasso diretto" and COLLASSO in r["voci"] and "Buco nero stellare" in r["voci"],
		"il collasso diretto da anche il buco nero, con il suo nome nel riepilogo")
	controlla(r["metallicita_guadagnata"].a_float() == dal_simulatore["metallicita"],
		"e la metallicita normale, %d come il simulatore" % dal_simulatore["metallicita"])
	controlla(not r["voci"].any(func(v): return v in ["Resto di supernova", "Nichel-56", "Cobalto-56", "Ferro-56"]),
		"senza supernova, niente voci della supernova (A-COS-162, F-COS-254): %s" % [r["voci"]])
	controlla(p.album.falliti[COLLASSO] == 0, "dopo la copia la garanzia riparte")
	# Una massiccia non tenta il collasso diretto.
	var m := _partita_di_oggi()
	_gioca_fino_all_avviso(m)
	m.fai_reset()
	controlla(m.album.falliti.get(COLLASSO, 0) == 0 and m.album.copie_di(COLLASSO) == 0, "la massiccia non lo tenta")


# ---------- offline (R-COS-555) ----------

func prova_dell_offline_della_molto_massiccia() -> void:
	var p := _partita_di_oggi()
	p.classe = Classi.MOLTO_MASSICCIA
	p.albero.livelli["rotazione"] = 1   # l'acquisto automatico, anche offline (R-COS-561)
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	p.avanza(t0)
	p.tieni_premuto(t0)
	var esito := p.gioca_offline(5000.0)
	controlla(p.avviso and p.stella_ferma(), "offline la molto massiccia arriva all'avviso e si ferma")
	controlla(vicini(p.quantita_prodotta("ferro").a_float(), R.SOGLIA_FINE_VITA, 1e-9),
		"si ferma al ferro della soglia: %f" % p.quantita_prodotta("ferro").a_float())
	controlla(vicini(p.secondi_di_run, t0 + 5000.0, 1e-9), "il tempo offline passa tutto")
	controlla(esito["supernove"].is_empty() and esito["avviso_arrivato"], "senza Reset automatico aspetta il giocatore")
	# Con il Reset automatico resetta all'avviso e la run dopo resta molto massiccia.
	var q := _partita_di_oggi()
	q.classe = Classi.MOLTO_MASSICCIA
	q.albero.livelli["rotazione"] = 1
	q.albero.livelli["reset_auto"] = 1
	var e2 := q.gioca_offline(1200.0)
	controlla(e2["supernove"].size() >= 1 and q.classe == Classi.MOLTO_MASSICCIA,
		"con il Reset automatico: %d supernove, la classe resta" % e2["supernove"].size())
	controlla(q.resti_delle_stelle_chiuse().all(func(x): return x == "buco nero"), "e lasciano buchi neri")


# ---------- il salvataggio ----------

func prova_del_salvataggio() -> void:
	var p := _partita_al_reset(40.0)
	p.scegli_classe(Classi.MOLTO_MASSICCIA)
	_gioca_fino_all_avviso(p)
	p.fai_reset()
	_gioca_fino_all_avviso(p)
	var d: Dictionary = JSON.parse_string(JSON.stringify(p.a_dizionario()))
	var q := Partita.da_dizionario(d)
	controlla(q.classe == Classi.MOLTO_MASSICCIA and q.resti == ["buco nero"], "il salvataggio tiene la classe e i resti")
	controlla(q.stella_ferma() and vicini(q.secondi_all_avviso, p.secondi_all_avviso), "e la stella ferma all'avviso")
	controlla(vicini(q.ultime_durate[Classi.MOLTO_MASSICCIA], p.ultime_durate[Classi.MOLTO_MASSICCIA]), "e le durate")
	# Un salvataggio di prima della 2.1.0: niente classe, niente resti. Tre reset fatti: tre stelle di neutroni.
	var vecchio := {"numero_run": 4}
	var v := Partita.da_dizionario(vecchio)
	controlla(v.classe == Classi.MASSICCIA and v.resti == ["stella di neutroni", "stella di neutroni", "stella di neutroni"],
		"un salvataggio vecchio e tutto di stelle massicce")


# ---------- la sezione della molto massiccia ----------

## Heger e Woosley 2010, 30 masse solari senza metalli: bordi a radice di 1,50, 1,76, 8,24 e 9,95 su 30. Il
## silicio, sottile, si allarga allo spessore minimo di un ventesimo (Licenza di R-COS-777).
func prova_della_sezione() -> void:
	var r := SezioneDellaStella.raggi_finali("molto_massiccia")
	controlla(vicini(r["ferro"], sqrt(1.50 / 30.0)), "il nucleo di ferro della molto massiccia: %f" % r["ferro"])
	controlla(vicini(r["silicio"], r["ferro"] + SezioneDellaStella.SPESSORE_MINIMO), "il silicio allo spessore minimo")
	controlla(vicini(r["ossigeno"], sqrt(8.24 / 30.0)) and vicini(r["elio"], sqrt(9.95 / 30.0)) and r["idrogeno"] == 1.0,
		"ossigeno, elio e idrogeno come la massa racchiusa")
	controlla(r["idrogeno"] - r["elio"] > 0.4, "l'inviluppo di idrogeno e grosso: due terzi della massa")
	var p := _partita_di_oggi()
	p.classe = Classi.MOLTO_MASSICCIA
	_gioca_fino_all_avviso(p)
	controlla(SezioneDellaStella.stato(p)["fronti"].is_empty(), "la stella ferma non ha fronti accesi")
	var m := _partita_di_oggi()
	_gioca_fino_all_avviso(m)
	controlla(not SezioneDellaStella.stato(m)["fronti"].is_empty(), "la massiccia all'avviso brucia ancora")
	# La pelle della stella (R-COS-890, Proposta): azzurra la molto massiccia, supergigante blu senza
	# rotazione a [Fe/H] circa -3 (F-COS-895); arancioni le altre.
	controlla(SezioneDellaStella.stato(p)["superficie"] == "azzurra", "la molto massiccia ha la superficie azzurra")
	controlla(SezioneDellaStella.stato(m)["superficie"] == "arancione", "la massiccia resta arancione")
	var i := _partita_di_oggi()
	i.classe = Classi.INTERMEDIA
	controlla(SezioneDellaStella.stato(i)["superficie"] == "arancione", "l'intermedia resta arancione")
	# Il disco dell'Accrescimento (Proposta, sessione 4b): c'e finche l'Accrescimento produce, con una forza da
	# 0,15 a 1 come i fronti; la stella ferma all'avviso non accresce piu.
	var forza_m: float = SezioneDellaStella.stato(m)["accrescimento"]
	controlla(forza_m >= 0.15 and forza_m <= 1.0, "la massiccia all'avviso accresce ancora: forza %f" % forza_m)
	controlla(SezioneDellaStella.stato(p)["accrescimento"] == 0.0, "la stella ferma non ha il disco")
	var nuova := _partita_di_oggi()
	nuova.livelli[0] = 0
	controlla(SezioneDellaStella.forza_dell_accrescimento(nuova) == 0.0, "senza livelli dell'Accrescimento niente disco")


# ---------- la nube troppo piccola (R-COS-224, scelta di design del 2026-11-23) ----------

func prova_della_nube_troppo_piccola() -> void:
	var p := _partita_al_reset(40.0)
	p.scegli_classe(Classi.INTERMEDIA)
	controlla(p.puo_provare_la_nube(), "al reset del capitolo 2 si puo provare la nube troppo piccola")
	var nel_capitolo_1 := _partita_al_reset(30.0)
	controlla(not nel_capitolo_1.puo_provare_la_nube(), "nel capitolo 1 no")
	controlla(p.prova_la_nube(), "la prova comincia")
	var segnali := []
	p.nube_spenta.connect(func(): segnali.append(true))
	p.tieni_premuto(5.0)
	controlla(vicini(p.nube_piccola.idrogeno, 20.0), "cinque secondi a tenere premuto: 20 di idrogeno")
	controlla(p.nube_piccola.fase == NubeTroppoPiccola.Fase.NUBE and p.idrogeno_dei_tap == 0.0,
		"la nube non e ancora al bagliore, e la run vera non ha preso niente")
	p.tieni_premuto(6.0)
	controlla(p.nube_piccola.fase == NubeTroppoPiccola.Fase.BAGLIORE and vicini(p.nube_piccola.idrogeno, 40.0),
		"a 40 di idrogeno brilla il deuterio, e la nube non prende altro")
	p.avanza(1.0)
	controlla(p.nube_piccola != null and p.nube_piccola.luce_del_bagliore() > 0.0, "il bagliore dura")
	p.avanza(2.5)
	controlla(p.nube_piccola == null and segnali.size() == 1, "dopo tre secondi la nube si spegne")
	controlla(p.album.copie_di("Nana bruna") == 1, "e arriva la Nana bruna")
	controlla(p.metallicita_totale.a_float() == 40.0 and p.numero_run == 1 and p.fase == Partita.Fase.INNESCO,
		"niente reset e niente metallicita: la run nuova non e partita")
	controlla(p.classe == Classi.INTERMEDIA and p.al_reset, "la classe resta quella di prima, e si puo ancora scegliere")
	p.prova_la_nube()
	p.tieni_premuto(10.0)
	p.avanza(3.0)
	controlla(p.album.copie_di("Nana bruna") == 2, "una copia per prova")
	p.tocca()
	controlla(not p.puo_provare_la_nube(), "dopo il primo tap della run nuova la nube non si prova piu")


# ---------- la nana rossa e il Brillamento di nana rossa (R-COS-033, R-COS-256, R-COS-339) ----------

func prova_della_nana_rossa_e_del_brillamento() -> void:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(36.0)
	_gioca_fino_all_avviso(p)
	var r := p.fai_reset()
	controlla(p.metallicita_totale.a_float() >= 40.0, "il reset porta la metallicita totale a 40")
	controlla("Nana rossa" in r["voci"] and p.album.copie_di("Nana rossa") == 1,
		"alla soglia del Raffreddamento del gas arriva la Nana rossa: %s" % [r["voci"]])
	_gioca_fino_all_avviso(p)
	var r2 := p.fai_reset()
	controlla(not "Nana rossa" in r2["voci"] and p.album.copie_di("Nana rossa") == 1, "una volta sola")
	# Un salvataggio di prima della 2.2.2, oltre la soglia, senza la nana rossa: la riceve al caricamento.
	var d := p.a_dizionario()
	var q := Partita.da_dizionario(d)
	q.album.copie.erase("Nana rossa")
	var vecchio := q.a_dizionario()
	controlla(Partita.da_dizionario(vecchio).album.copie_di("Nana rossa") == 1, "un salvataggio di prima la riceve al caricamento")
	# Il Brillamento: dal capitolo 2, con la nana rossa nell'album, sulla stella accesa.
	controlla(p.condizioni_degli_eventi()["Brillamento di nana rossa"] == false, "sulla nube dell'innesco non compare")
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	p.avanza(t0)
	p.tieni_premuto(t0)
	controlla(p.condizioni_degli_eventi()["Brillamento di nana rossa"], "con la stella accesa compare")
	var senza := _partita_di_oggi()
	senza.fase = Partita.Fase.ACCESA
	controlla(not senza.condizioni_degli_eventi()["Brillamento di nana rossa"], "senza la nana rossa no")
	p.eventi.caso.seed = 3
	var preso := false
	for i in 400:
		p.avanza_eventi(1.0)
		if p.eventi.visibile("Brillamento di nana rossa"):
			var esito := p.tocca_evento("Brillamento di nana rossa")
			controlla("Brillamento di nana rossa" in esito["voci"] and "Nana rossa" in esito["voci"],
				"il tocco da la voce dell'evento e una copia della nana rossa: %s" % [esito["voci"]])
			preso = true
			break
	controlla(preso, "il Brillamento compare entro 400 secondi")
	controlla(p.album.copie_di("Nana rossa") == 2 and p.album.copie_di("Brillamento di nana rossa") == 1,
		"una copia di ognuna")
	controlla(Eventi.durata_a_schermo("Brillamento di nana rossa", 4) == 1.5, "ogni occasione mancata lo allunga, come Berillio-8")


# ---------- i nodi del Brillamento di nana rossa (A-COS-164, scelta di design del 2026-11-24) ----------

func prova_dei_nodi_del_brillamento() -> void:
	# Come Berillio-8, l'evento gemello: gli stessi costi, la scala degli eventi del capitolo 3 (R-COS-1009).
	controlla(Albero.costi_del_nodo("brillamento_frequenza") == Albero.costi_del_nodo("berillio_frequenza")
		and Albero.costi_del_nodo("brillamento_raccolta") == Albero.costi_del_nodo("berillio_raccolta"),
		"i nodi del Brillamento costano come quelli di Berillio-8")
	# Dal capitolo 2: prima non ci sono nella lista e non si comprano.
	var p := _partita_al_reset(39.0)
	p.metallicita_spendibile = NumeroGrande.da(50)
	controlla(not p.nodo_visibile("brillamento_frequenza") and not p.nodo_visibile("brillamento_raccolta"),
		"nel capitolo 1 i nodi del Brillamento non si vedono")
	controlla(p.nodo_visibile("berillio_frequenza"), "gli altri nodi degli eventi si vedono dal capitolo 1")
	controlla(not p.compra_nodo("brillamento_frequenza"), "nel capitolo 1 non si comprano")
	var q := _partita_al_reset(40.0)
	q.metallicita_spendibile = NumeroGrande.da(50)
	controlla(q.nodo_visibile("brillamento_frequenza") and q.compra_nodo("brillamento_frequenza"),
		"dal capitolo 2 si vedono e si comprano")
	controlla(vicini(q.albero.fattore_frequenza("Brillamento di nana rossa"), caso("ritaratura/effetti/attesa_per_livello")[1]),
		"un livello della frequenza: l'attesa per circa 0,935 (R-COS-1008)")
	# La raccolta: il Brillamento che nessuno tocca da lo stesso la voce e una copia della nana rossa.
	var r := _partita_di_oggi()
	r.metallicita_totale = NumeroGrande.da(40.0)
	r.album.aggiungi_copia("Nana rossa")
	r.albero.livelli["brillamento_raccolta"] = 10
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	r.avanza(t0)
	r.tieni_premuto(t0)
	r.eventi.caso.seed = 3
	var raccolto := false
	for i in 400:
		for esito in r.avanza_eventi(1.0):
			if esito["evento"] == "Brillamento di nana rossa":
				controlla(esito.get("da_solo", false) and "Nana rossa" in esito["voci"],
					"il Brillamento raccolto da la nana rossa: %s" % [esito["voci"]])
				raccolto = true
		if raccolto:
			break
	controlla(raccolto, "il Brillamento non toccato si raccoglie entro 400 secondi")
	controlla(r.album.copie_di("Nana rossa") == 2 and r.album.copie_di("Brillamento di nana rossa") == 1,
		"la raccolta da una copia di ognuna")
	controlla(r.album.falliti.get("Brillamento di nana rossa", 0) == 0, "e non conta come occasione mancata")


# ---------- le altre voci del capitolo 2 ----------

func prova_delle_altre_voci() -> void:
	var p := _partita_di_oggi()
	controlla(p.album.istruzione("Nana bruna").contains("nube troppo piccola"), "l'istruzione della nana bruna dice la nube")
	controlla(p.album.istruzione("Nana rossa") != "" and p.album.istruzione("Neon-22") != "", "e quelle della nana rossa e del Neon-22")
	controlla(p.album.dati_della_voce("Nana nera")["via"] == "non_esiste", "la nana nera non esiste ancora")
	# Il Neon-22 arriva anche dalla molto massiccia con la riga del neon accesa.
	var m := _partita_al_reset(40.0)
	m.scegli_classe(Classi.MOLTO_MASSICCIA)
	m.elementi_totali["neon"] = NumeroGrande.da(Tavola.soglia("neon") * 1.0001)
	m.elementi_totali["stronzio"] = NumeroGrande.da(0.1)
	m._nuova_run()
	_gioca_fino_all_avviso(m)
	var r := m.fai_reset()
	controlla("Neon-22" in r["voci"], "la molto massiccia con la riga del neon da il Neon-22: %s" % [r["voci"]])
	# L'azoto-14: nella prima run di intermedia l'azoto e 20 all'avviso e 21,5 alla chiusura, la soglia (R-COS-015).
	var i := _partita_al_reset(40.0)
	i.scegli_classe(Classi.INTERMEDIA)
	i.albero.livelli["rotazione"] = 1
	# L'azoto si apre con il nodo Azoto (R-COS-1440, R-COS-1453): il Ciclo CNO accelera la fusione dell'idrogeno, ma
	# l'azoto all'avviso e alla chiusura e lo stesso, perche segue il carbonio.
	i.albero.livelli["cno"] = 1
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	i.avanza(t0)
	i.tieni_premuto(t0)
	while not i.avviso:
		i.avanza_con_acquisti(10.0)
	controlla(i.album.copie_di("Azoto-14") == 0, "all'avviso l'azoto-14 non c'e ancora: %s di azoto" % i.quantita_prodotta("azoto").a_float())
	i.avanza_con_acquisti(100000.0, true)
	controlla(i.album.copie_di("Azoto-14") == 1, "alla chiusura arriva l'azoto-14")
	i.avanza_con_acquisti(600.0)
	controlla(i.album.copie_di("Azoto-14") == 1, "una copia a run")

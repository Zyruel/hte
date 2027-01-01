extends "res://prove/base_delle_prove.gd"
## Le prove del banco delle ricette (prompt 78, sessione B, versione 2.3.1): la supernova di tipo Ia dalla metallicita
## totale 80 (R-COS-931, R-COS-565, R-COS-566), la kilonova con i suoi gruppi, oro e platino comuni con il loro gruppo
## (R-COS-129, A-COS-110) e il plutonio-244 (R-COS-567, R-COS-013), una ricetta per run (R-COS-664), anche offline con il Reset automatico
## (R-COS-2268), le copie consumate (R-GEN-244) e le nane bianche di carbonio e ossigeno usate per prime (R-COS-272).
##
## I numeri attesi li scrive il simulatore nel file dei casi (R-GEN-318, A-GEN-088), con tools/cosmo_casi_di_prova.py,
## e qui si leggono con caso("banco/ia") (il pacchetto e gli elementi della Ia, senza e con le righe),
## caso("banco/kilonova") (gli elementi delle kilonove) e caso("banco/soglie") (le soglie di platino e oro). Le
## chiamate del simulatore che li danno sono in tools/cosmo/casi_di_prova/banco.py.

const NANA_CO := Compagno.NANA_CO
const NANA_ONEMG := Compagno.NANA_ONEMG
const NEUTRONI := Compagno.STELLA_DI_NEUTRONI


## Una partita al capitolo 3, a metallicita totale "totale", con queste copie, prima del primo tap.
func _al_capitolo_3(totale: float, copie: Dictionary) -> Partita:
	var p := _partita_di_oggi()
	p.metallicita_totale = NumeroGrande.da(totale)
	p.metallicita_spendibile = NumeroGrande.da(totale)
	p.apri_il_capitolo(3)
	for v in copie:
		p.album.copie[v] = copie[v]
	p.album.caso.seed = 78
	return p


func _vicini_a(elementi: Dictionary, attesi: Dictionary, cosa: String) -> void:
	for e in attesi:
		# Un elemento che il simulatore da e il gioco no e una prova fallita, non un errore che ferma le prove.
		if not elementi.has(e):
			controlla(false, "%s: manca %s, il simulatore dice %s" % [cosa, e, attesi[e]])
			continue
		var avuto: float = elementi[e].a_float() if elementi[e] is NumeroGrande else float(elementi[e])
		controlla(vicini(avuto, attesi[e], 1e-12), "%s: %s %s, il simulatore dice %s" % [cosa, e, avuto, attesi[e]])


func prova_dei_numeri_del_simulatore() -> void:
	var ia: Dictionary = caso("banco/ia")
	controlla(Banco.pacchetto_della_ia() == ia["pacchetto"], "il pacchetto della Ia e %d, come nel simulatore" % ia["pacchetto"])
	_vicini_a(Banco.elementi_della_ia(), ia["elementi"], "la Ia")
	# Con le righe sulla Ia: il manganese sul cromo e il cobalto sul manganese, con i moltiplicatori del caso.
	_vicini_a(Banco.elementi_della_ia(ia["righe"]), ia["elementi_con_le_righe"], "la Ia con le righe")
	# Ogni kilonova: tutti i suoi elementi, e la materia che si divide tra loro.
	var kilonova: Dictionary = caso("banco/kilonova")
	for attesa in kilonova["kilonove"]:
		var numero := int(attesa["numero"])
		var elementi: Dictionary = attesa["elementi"]
		var k := Banco.elementi_della_kilonova(numero)
		var somma := 0.0
		for e in k:
			somma += k[e]
		controlla(k.size() == elementi.size() and vicini(somma, kilonova["materia"], 1e-12),
			"la kilonova %d: %d elementi e %s di materia, il simulatore dice %d e %s" % [
			numero, k.size(), somma, elementi.size(), kilonova["materia"]])
		_vicini_a(k, elementi, "la kilonova %d" % numero)
	_vicini_a({"platino": Tavola.soglia("platino"), "oro": Tavola.soglia("oro")}, caso("banco/soglie"), "le soglie della Tavola")


func prova_della_ia() -> void:
	# Prima del capitolo 3 il banco non c'e.
	var prima := _al_capitolo_3(90.0, {NANA_CO: 2})
	prima.capitolo_aperto = 0
	controlla(not prima.puo_fare_la_ricetta(Banco.IA), "prima del capitolo 3 il banco non c'e")
	# Sotto 80 la Ia aspetta il ginocchio (R-COS-931).
	var p := _al_capitolo_3(79.0, {NANA_CO: 1, NANA_ONEMG: 2})
	controlla(not p.puo_fare_la_ricetta(Banco.IA), "a 79 la Ia non si fa")
	controlla(p.banco.motivo(p, Banco.IA) == "Dalla metallicità totale 80: ne mancano 1.", "il banco dice quanto manca")
	p.metallicita_totale = NumeroGrande.da(80.0)
	var visti := [0]
	p.ricetta_fatta.connect(func(_e): visti[0] += 1)
	var e := p.fai_la_ricetta(Banco.IA)
	controlla(not e.is_empty() and visti[0] == 1, "a 80 la Ia si fa, e la partita lo dice")
	# Prima la nana di carbonio e ossigeno, poi quella di ossigeno, neon e magnesio (R-COS-272, R-COS-271).
	controlla(e["consumate"] == {NANA_CO: 1, NANA_ONEMG: 1}, "consuma prima la nana di carbonio e ossigeno: %s" % [e["consumate"]])
	controlla(p.album.disponibili(NANA_CO) == 0 and p.album.disponibili(NANA_ONEMG) == 1, "le copie disponibili scendono")
	controlla(p.album.copie_di(NANA_CO) == 1 and p.album.copie_di(NANA_ONEMG) == 2,
		"le copie ottenute non scendono: strati e bonus restano (R-GEN-244)")
	controlla(p.album.copie_di(Banco.IA) == 1, "una copia della voce Supernova di tipo Ia")
	var della_ia: Dictionary = caso("banco/ia/elementi")
	controlla(vicini(p.elementi_totali["ferro"].a_float(), della_ia["ferro"]) and vicini(p.elementi_totali["nichel"].a_float(), della_ia["nichel"]),
		"il ferro e il nichel della Ia nei totali, senza il fattore di resa")
	# Una ricetta per run (R-COS-664), anche con le copie.
	p.album.copie[NANA_CO] = 5
	controlla(not p.puo_fare_la_ricetta(Banco.IA) and p.banco.motivo(p, Banco.IA) == "Fatta in questa run.",
		"una ricetta per run")
	controlla(not p.puo_fare_la_ricetta(Banco.KILONOVA), "anche la kilonova aspetta la run dopo")
	# La nana bianca al posto del compagno non tiene ferma una copia (R-COS-577).
	var col_compagno := _al_capitolo_3(80.0, {NANA_CO: 2})
	col_compagno.scegli_compagno(NANA_CO)
	controlla(col_compagno.puo_fare_la_ricetta(Banco.IA), "la nana bianca al posto non tiene ferma una copia")
	col_compagno.fai_la_ricetta(Banco.IA)
	controlla(col_compagno.compagno.resto == NANA_CO, "il compagno resta al suo posto anche senza copie disponibili")
	controlla(col_compagno.capitolo() == 3, "il capitolo 3 resta aperto (R-COS-936)")
	# Le righe della tavola sulla Ia: il manganese alza il cromo (R-COS-453).
	var con_righe := _al_capitolo_3(80.0, {NANA_CO: 2})
	con_righe.elementi_totali["manganese"] = Tavola.totale_del_livello(Tavola.soglia("manganese"), 2)
	con_righe.aggiorna_righe()
	var q: Dictionary = con_righe.effetti_tavola.get("quota_ia", {})
	controlla(vicini(float(q.get("cromo", 0.0)), 1.16), "con il manganese al livello 2 la riga alza il cromo della Ia per 1,16")
	var ec := con_righe.fai_la_ricetta(Banco.IA)
	# Il cromo della Ia per 1,16, la riga al livello 2: nel simulatore e la Ia con le righe del caso.
	controlla(vicini(ec["elementi"]["cromo"].a_float(), caso("banco/ia/elementi_con_le_righe/cromo")), "la Ia da il cromo della riga")


func prova_del_pacchetto() -> void:
	# Al reset, prima del primo tap, il pacchetto entra subito: totale e spendibile (R-COS-263, R-COS-566).
	var pacchetto: float = caso("banco/ia/pacchetto")
	var p := _al_capitolo_3(80.0, {NANA_CO: 2})
	var e := p.fai_la_ricetta(Banco.IA)
	controlla(not e["pacchetto_al_reset"] and p.metallicita_totale.a_float() == 80.0 + pacchetto
		and p.metallicita_spendibile.a_float() == 80.0 + pacchetto,
		"prima del primo tap il pacchetto entra subito: 80 + %d" % pacchetto)
	# A run partita aspetta il reset di quella run.
	var q := _al_capitolo_3(80.0, {NANA_CO: 2})
	_gioca_fino_all_avviso(q)
	var e2 := q.fai_la_ricetta(Banco.IA)
	controlla(e2["pacchetto_al_reset"] and q.metallicita_totale.a_float() == 80.0, "a run partita il pacchetto aspetta il reset")
	var r := q.fai_reset()
	var guadagno: float = r["metallicita_guadagnata"].a_float()
	controlla(r["pacchetto_della_ia"] == pacchetto and r["ricetta"] == Banco.IA, "il riepilogo dice la ricetta e il pacchetto")
	controlla(vicini(q.metallicita_totale.a_float(), roundf(80.0 + guadagno) + pacchetto), "al reset il totale prende il guadagno e il pacchetto")
	controlla(q.banco.pacchetto_in_attesa == 0, "il pacchetto non aspetta piu")
	# Dal riepilogo, dopo il reset, la ricetta e della run nuova.
	q.album.copie[NANA_CO] = 4
	controlla(q.puo_fare_la_ricetta(Banco.IA), "dopo il reset si fa la ricetta della run nuova")
	var r2 := q.fai_la_ricetta(Banco.IA)
	controlla(not r2["pacchetto_al_reset"], "dal riepilogo il pacchetto entra subito")


func prova_della_kilonova() -> void:
	var p := _al_capitolo_3(40.0, {NEUTRONI: 12})
	var gruppi_visti := []
	for n in range(1, 7):
		var e := p.fai_la_ricetta(Banco.KILONOVA)
		controlla(not e.is_empty() and e["numero"] == n, "la kilonova %d si fa gia a 40, prima delle Ia (R-COS-930)" % n)
		gruppi_visti.append(e["gruppo"])
		controlla(("Plutonio-244" in e["voci"]) == (n >= 5), "il plutonio-244 dalla quinta kilonova: kilonova %d" % n)
		# La run dopo: il banco ne fa un'altra.
		p.numero_run += 1
	controlla(gruppi_visti[0][0] == "selenio" and gruppi_visti[4].has("torio") and gruppi_visti[5].is_empty(),
		"un gruppo nuovo per kilonova, fino alla quinta")
	controlla(p.album.copie_di("Kilonova") == 6 and p.album.copie_di("Plutonio-244") == 2, "sei kilonove, due plutonio-244")
	controlla(p.album.disponibili(NEUTRONI) == 0, "dodici stelle di neutroni consumate")
	controlla(p.album.elemento_visibile("selenio") or "Elementi:selenio" in p.album.coda or p.album.prima_run,
		"il selenio ha la sua casella nella Tavola")
	controlla(p.elementi_totali.has("plutonio") and p.elementi_totali.has("uranio"), "torio, uranio e plutonio nei totali")
	controlla(Tavola.livello_di(p, "selenio") >= 1, "il selenio sale di livello con la sua soglia")
	var senza := _al_capitolo_3(40.0, {NEUTRONI: 1})
	controlla(senza.banco.motivo(senza, Banco.KILONOVA) == "Servono 2 copie: ce n'è una.", "con una stella di neutroni no")


## Oro e platino comuni (R-COS-129, A-COS-110): arrivano con il loro gruppo, il platino con la kilonova 4 e l'oro con
## la 5, come osmio e iridio, e il loro livello segue la quantita con la soglia degli elementi delle ricette (R-COS-586).
func prova_di_oro_e_platino() -> void:
	var p := _al_capitolo_3(40.0, {NEUTRONI: 10})
	for n in 3:
		var e3 := p.fai_la_ricetta(Banco.KILONOVA)
		controlla(not e3["elementi"].has("platino") and not e3["elementi"].has("oro"),
			"la kilonova %d non da ne platino ne oro" % (n + 1))
		p.numero_run += 1
	var e := p.fai_la_ricetta(Banco.KILONOVA)
	controlla("platino" in e["gruppo"] and e["elementi"].has("platino") and not e["elementi"].has("oro"),
		"la kilonova 4 apre il platino con il suo gruppo, senza caso")
	controlla(not Tavola.in_copie("platino") and not Tavola.in_copie("oro"), "il livello di oro e platino non conta le copie")
	controlla(Tavola.livello_di(p, "platino") == 0, "con una kilonova sola il platino resta sotto la sua soglia")
	p.numero_run += 1
	var e5 := p.fai_la_ricetta(Banco.KILONOVA)
	controlla("oro" in e5["gruppo"] and e5["elementi"].has("oro"), "l'oro arriva con la kilonova 5")
	controlla(e5["elementi"].has("platino"), "il platino resta nella materia")
	controlla(Tavola.come_si_ottiene("oro").contains("dalla kilonova 5"),
		"la Tavola dice che l'oro arriva dalla kilonova 5")
	controlla(not Tavola.come_si_ottiene("platino").contains("per caso"), "la Tavola non dice piu che il platino arriva per caso")


## Offline con la Stella dopo automatica il banco fa da solo una ricetta per run: la kilonova, se no la Ia (R-COS-2268).
func prova_dell_offline() -> void:
	var p := _partita_con({"rotazione": 7, "reset_auto": 1, "stella_dopo": 1})
	p.metallicita_totale = NumeroGrande.da(80.0)
	p.metallicita_spendibile = NumeroGrande.da(80.0)
	p.apri_il_capitolo(3)
	p.album.copie[NEUTRONI] = 1
	p.album.copie[NANA_CO] = 2
	p.album.copie["Pulsar"] = 3
	p.album.copie["Magnetar"] = 3
	var esito := p.gioca_offline(3000.0)
	var supernove: Array = esito["supernove"]
	controlla(supernove.size() >= 3, "offline tre supernove o piu, non %d" % supernove.size())
	# Il primo reset porta la seconda stella di neutroni: kilonova. Il secondo ne porta una sola: la Ia.
	controlla(supernove[0]["ricetta_offline"].get("ricetta", "") == Banco.KILONOVA, "al primo reset offline la kilonova")
	controlla(supernove[1]["ricetta_offline"].get("ricetta", "") == Banco.IA, "al secondo la Ia, con una stella di neutroni sola")
	controlla(supernove[2]["ricetta_offline"].get("ricetta", "") == Banco.KILONOVA, "al terzo di nuovo la kilonova")
	controlla(p.banco.kilonove_totali == 2 and p.banco.ia_totali == 1, "una ricetta per run, anche offline (R-COS-664)")
	# Con il solo Reset automatico la stella si chiude, ma il banco non lavora da solo (R-COS-2268).
	var solo := _al_capitolo_3(80.0, {NEUTRONI: 2})
	solo.albero.livelli["rotazione"] = 7
	solo.albero.livelli["reset_auto"] = 1
	solo.tieni_premuto(solo.soglia_di_innesco() / R.TAP_AL_SECONDO)
	controlla(solo.gioca_offline(3000.0)["supernove"].size() == 1 and solo.banco.kilonove_totali == 0,
		"senza la Stella dopo automatica il banco offline non fa ricette")
	# Senza il Reset automatico il banco offline non fa niente: la run non si chiude.
	var senza := _al_capitolo_3(80.0, {NEUTRONI: 2})
	senza.gioca_offline(3000.0)
	controlla(senza.banco.kilonove_totali == 0, "senza il Reset automatico il banco aspetta il giocatore")


func prova_del_salvataggio() -> void:
	var p := _al_capitolo_3(80.0, {NANA_CO: 2, NEUTRONI: 2})
	_gioca_fino_all_avviso(p)
	p.fai_la_ricetta(Banco.IA)
	var d: Dictionary = JSON.parse_string(JSON.stringify(p.a_dizionario()))
	var c := Partita.da_dizionario(d)
	controlla(c.banco.ia_totali == 1 and c.banco.pacchetto_in_attesa == caso("banco/ia/pacchetto") and c.banco.fatta_in_questa_run(c),
		"il banco si salva, con il pacchetto che aspetta")
	controlla(c.album.disponibili(NANA_CO) == 0 and c.album.copie_di(NANA_CO) == 2, "le copie consumate si salvano")
	controlla(not c.puo_fare_la_ricetta(Banco.KILONOVA), "dopo il caricamento la ricetta della run resta fatta")
	# Una partita di prima della 2.3.1 non ha il banco: si carica vuoto.
	var vecchia := p.a_dizionario()
	vecchia.erase("banco")
	controlla(Partita.da_dizionario(vecchia).banco.ia_totali == 0, "una partita di prima si carica con il banco vuoto")

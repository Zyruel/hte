extends "res://prove/base_delle_prove.gd"
## Le prove delle righe della Tavola del capitolo 3 (prompt 78, sessione D): le otto righe di Trasformazione
## (R-COS-668) e quelle degli elementi del capitolo 3 (da R-COS-681 a R-COS-705), che aspettano la loro kilonova, la
## porta del picco o l'elemento nella Tavola, con le trasformazioni in fila (R-COS-719); la copia di litio di ogni
## nova (R-COS-958); la fila della Tavola fino al plutonio (R-COS-960); che cosa dicono le schede. I numeri attesi li
## scrive il simulatore nel file dei casi (R-GEN-318, A-GEN-088), con tools/cosmo_casi_di_prova.py, e qui si leggono con
## caso("righe_del_capitolo_3/righe") (i livelli della prova e le righe accese con 0, 1, 2, 3 e 4 kilonove),
## caso("righe_del_capitolo_3/intermedia") (la run di intermedia con quelle righe e 4 kilonove) e
## caso("righe_del_capitolo_3/filo_del_neon") (il filo del neon con 10.000 di ferro, senza e con la prima kilonova).
## Le chiamate del simulatore che li danno sono in tools/cosmo/casi_di_prova/righe_del_capitolo_3.py.

const CL := preload("res://logica/cattura_lenta.gd")


## I livelli della prova: le porte dello zirconio e del bario alla tappa 2 aperte, gli elementi del capitolo 3 nella
## Tavola. Stanno nel file dei casi, come i numeri attesi, perche gioco e simulatore partano dagli stessi livelli.
func _livelli() -> Dictionary:
	return interi(caso("righe_del_capitolo_3/righe/livelli"))


## I livelli della prova del filo del neon.
func _livelli_del_filo() -> Dictionary:
	return interi(caso("righe_del_capitolo_3/filo_del_neon/livelli"))


## Una partita con questi livelli: i totali appena sopra la soglia per L x L (R-GEN-242); litio, berillio e boro in copie.
func _partita(livelli: Dictionary, kilonove: int) -> Partita:
	var p := _partita_di_oggi()
	for e in livelli:
		if Tavola.in_copie(e):
			p.album.copie["Elementi:" + e] = int(DatiDegliAlbum.COPIE_PER_LO_STRATO_2) * livelli[e] * livelli[e]
			p.elementi_totali[e] = NumeroGrande.da(1e-6)
		else:
			p.elementi_totali[e] = NumeroGrande.da(Tavola.soglia(e) * livelli[e] * livelli[e] * 1.0001)
	p.banco.kilonove_totali = kilonove
	return p


# ---------- gli effetti, contro il simulatore ----------

func prova_degli_effetti() -> void:
	# Le righe accese dal simulatore con i livelli della prova e 0, 1, 2, 3, 4 kilonove (le altre valgono 1).
	for dal_simulatore in caso("righe_del_capitolo_3/righe/per_kilonove"):
		var k := int(dal_simulatore["kilonove"])
		var p := _partita(_livelli(), k)
		p.aggiorna_righe()
		var righe: Dictionary = p.effetti_tavola["righe"]
		var attese: Dictionary = dal_simulatore["righe"]
		var sbagliate := []
		for codice in righe:
			if not vicini(righe[codice], attese.get(codice, 1.0), 1e-12):
				sbagliate.append("%s %f invece di %f" % [codice, righe[codice], attese.get(codice, 1.0)])
		for codice in attese:
			if not righe.has(codice):
				sbagliate.append("%s manca" % codice)
		controlla(sbagliate.is_empty(), "con %d kilonove le righe sono quelle del simulatore: %s" % [k, sbagliate])
	# Le righe che aspettano la kilonova: la seconda accende l'antimonio e la strada dal tellurio al cesio, la terza
	# quella dall'europio all'erbio, la quarta quella dal renio al platino.
	var con_1 := _partita(_livelli(), 1)
	con_1.aggiorna_righe()
	controlla(con_1.effetti_tavola["righe"]["R-COS-688"] == 1.0, "con una kilonova la riga del tellurio aspetta la seconda")
	var con_2 := _partita(_livelli(), 2)
	con_2.aggiorna_righe()
	controlla(con_2.effetti_tavola["righe"]["R-COS-688"] > 1.0 and con_2.effetti_tavola["righe"]["R-COS-693"] == 1.0,
		"con due la riga del tellurio e accesa, quella dell'europio aspetta la terza")
	# Una riga di Trasformazione con l'elemento aiutato fuori dalla Tavola resta spenta (R-COS-668).
	var senza_rodio := _livelli()
	senza_rodio.erase("rodio")
	var p := _partita(senza_rodio, 4)
	p.aggiorna_righe()
	controlla(p.effetti_tavola["righe"]["R-COS-463"] == 1.0, "senza il rodio nella Tavola la riga del rutenio e spenta")
	# In fila (R-COS-719): una trasformazione parte da cio che un'altra ha dato, con la quota dell'elemento aiutato.
	var fila := RigheDellaTavola.trasformazioni_in_fila({"neodimio": 1.0},
		[["neodimio", "samario", 1.5], ["samario", "europio", 1.2]], {"europio": 2.0})
	controlla(vicini(fila["samario"], 0.5) and vicini(fila["europio"], 0.5 * 0.2 * 2.0),
		"in fila il samario della riga del neodimio diventa europio, con la quota dell'europio: %s" % [fila])


# ---------- una run di intermedia con le righe del capitolo 3, contro il simulatore ----------

func prova_dell_intermedia_con_le_righe() -> void:
	var dal_simulatore: Dictionary = caso("righe_del_capitolo_3/intermedia")
	var p := _partita(_livelli(), int(dal_simulatore["kilonove"]))
	p.classe = Classi.INTERMEDIA
	p.albero.livelli["rotazione"] = 7   # tutti i generatori si comprano da soli (R-COS-2277)
	p.albero.livelli["cattura_auto"] = 1   # e la cattura lenta (R-COS-2264)
	p._nuova_run()
	var t0 := p.soglia_di_innesco() / (R.TAP_AL_SECONDO * R.IDROGENO_PER_TAP)
	p.avanza(t0)
	p.tieni_premuto(t0)
	p.avanza_con_acquisti(100000.0, true)
	controlla(vicini(p.secondi_di_run, dal_simulatore["secondo_della_chiusura"], 1e-6),
		"le righe non cambiano la durata della run: chiusura al secondo %.4f, il simulatore dice %.4f" % [
		p.secondi_di_run, dal_simulatore["secondo_della_chiusura"]])
	# Cio che la run da alla chiusura: gli elementi delle trasformazioni e delle porte.
	var intermedia: Dictionary = dal_simulatore["alla_chiusura"]
	for e in intermedia:
		controlla(vicini(p.quantita_prodotta(e).a_float(), intermedia[e], 1e-6),
			"%s alla chiusura: %s, il simulatore dice %s" % [e, p.quantita_prodotta(e).a_float(), intermedia[e]])
	var r := p.fai_reset()
	controlla(r["cattura_lenta"].has("rodio") and r["cattura_lenta"].has("oro"), "il riepilogo ha gli elementi delle trasformazioni")
	controlla(r["dalle_righe"].has("europio") and vicini(r["dalle_righe"]["europio"].a_float(), intermedia["europio"], 1e-6),
		"l'europio e tutto delle righe")


# ---------- il filo del neon, contro il simulatore ----------

func prova_del_filo_del_neon() -> void:
	# Il filo del simulatore con 10.000 di ferro, senza e con la prima kilonova; lo zinco ha anche quello
	# dell'esplosione, nel gioco: non si confronta.
	var livelli := _livelli_del_filo()
	for dal_simulatore in caso("righe_del_capitolo_3/filo_del_neon/per_kilonove"):
		var k := int(dal_simulatore["kilonove"])
		var e := RigheDellaTavola.effetti(livelli, livelli.keys(), false, k)
		var filo := RigheDellaTavola.filo_per_ferro(e)
		var attesi: Dictionary = dal_simulatore["per_diecimila_di_ferro"]
		for el in attesi:
			if el == "zinco":
				continue
			controlla(vicini(filo.get(el, 0.0) * 10000.0, attesi[el], 1e-9),
				"con %d kilonove %s dal filo: %s, il simulatore dice %s" % [k, el, filo.get(el, 0.0) * 10000.0, attesi[el]])
		controlla(filo.has("bromo") == (k >= 1), "il bromo dal filo solo dalla prima kilonova")


# ---------- la kilonova accende le righe della run dopo ----------

## Una kilonova fatta dal riepilogo, prima del primo tap, e della run nuova (R-COS-943): le sue righe si accendono
## subito, come nel simulatore, che la fa al reset di prima. Una fatta a run partita le accende alla run dopo.
func prova_della_kilonova_che_accende_le_righe() -> void:
	var p := _partita(_livelli_del_filo(), 0)
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.apri_il_capitolo(3)
	p.album.copie["Stella di neutroni"] = 4
	p._nuova_run()
	controlla(p.effetti_tavola["righe"]["R-COS-681"] == 1.0, "senza kilonove la riga del selenio e spenta")
	var esito := p.fai_la_ricetta(Banco.KILONOVA)
	controlla(not esito.is_empty() and p.effetti_tavola["righe"]["R-COS-681"] > 1.0,
		"la kilonova fatta prima del primo tap accende la riga del selenio in questa run")
	var q := _partita(_livelli_del_filo(), 0)
	q.metallicita_totale = NumeroGrande.da(40.0)
	q.apri_il_capitolo(3)
	q.album.copie["Stella di neutroni"] = 4
	q._nuova_run()
	_gioca_fino_all_avviso(q)
	q.fai_la_ricetta(Banco.KILONOVA)
	controlla(q.effetti_tavola["righe"]["R-COS-681"] == 1.0, "fatta a run partita, aspetta la run dopo")
	q.fai_reset()
	q._nuova_run()
	controlla(q.effetti_tavola["righe"]["R-COS-681"] > 1.0, "e alla run dopo la riga e accesa")


# ---------- il litio delle novae (R-COS-958) ----------

func prova_del_litio_delle_novae() -> void:
	var p := _partita_con({})
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.apri_il_capitolo(3)
	p.album.copie[Compagno.NANA_CO] = 1
	p.scegli_compagno(Compagno.NANA_CO)
	var prima := p.album.copie_dell_elemento("litio")
	_gioca_fino_all_avviso(p)
	var novae := p.compagno.novae_della_run
	controlla(novae > 0 and p.album.copie_dell_elemento("litio") == prima + novae,
		"ogni nova da una copia di litio: %d novae, copie da %d a %d" % [novae, prima, p.album.copie_dell_elemento("litio")])


# ---------- la fila fino al plutonio (R-COS-960) ----------

func prova_della_fila_fino_al_plutonio() -> void:
	var p := _partita_di_oggi()
	var caselle := Tavola.caselle(p)
	controlla(caselle.size() == 94 and caselle[89]["elemento"] == "torio" and caselle[93]["elemento"] == "plutonio",
		"la fila arriva al plutonio, con il torio al 90")
	p.apri_il_capitolo(3)
	p.metallicita_totale = NumeroGrande.da(40.0)
	var stato_di := func(elemento: String) -> int:
		for c in Tavola.caselle(p):
			if c["elemento"] == elemento:
				return c["stato"]
		return -1
	controlla(stato_di.call("uranio") == Tavola.Stato.SAGOMA and stato_di.call("radio") == Tavola.Stato.CHIUSA
		and stato_di.call("nettunio") == Tavola.Stato.CHIUSA,
		"nel capitolo 3 l'uranio aspetta la kilonova, il radio e il nettunio sono chiusi")
	controlla(Tavola.come_si_ottiene("nettunio").contains("Cosmo non lo dà") and Tavola.come_si_ottiene("radio").contains("run del Sole"),
		"la scheda dice da dove arrivano il nettunio e il radio")
	controlla(Tavola.come_si_ottiene("uranio").contains("kilonova 5"), "e l'uranio dalla kilonova 5: %s" % Tavola.come_si_ottiene("uranio"))
	controlla(Nomi.elemento("torio") == Nomi.numero("torio") + " il sopravvissuto", "il torio ha il suo soprannome")


# ---------- le schede ----------

func prova_delle_schede() -> void:
	var p := _partita(_livelli(), 1)
	p.metallicita_totale = NumeroGrande.da(40.0)
	p.apri_il_capitolo(3)
	p.aggiorna_righe()
	controlla(Tavola.righe(p, "tellurio")[0]["quando"] == "Si accende con la kilonova 2, al banco.",
		"la riga del tellurio aspetta la seconda kilonova: %s" % Tavola.righe(p, "tellurio")[0]["quando"])
	controlla(Tavola.righe(p, "rutenio")[0]["accanto"].begins_with("×"), "quella del rutenio sul rodio e accesa")
	controlla(Tavola.righe(p, "uranio")[0]["quando"].begins_with("Spenta fino al capitolo 6"), "quella dell'uranio e del capitolo 6")
	controlla(Tavola.come_si_ottiene("rodio").contains("dalla riga di"), "il rodio arriva anche dalla riga del rutenio")
	controlla(Tavola.come_si_ottiene("litio").contains("nova"), "il litio anche dalle novae")

extends "res://prove/base_delle_prove.gd"
## Le prove del finale, l'orologio delle decadi cosmiche (sessione 9b-15): i numeri contro il simulatore, la partita del
## frettoloso a sessioni dal finale al Grande Freddo rifatta reset per reset con la logica del prototipo (finale.gd), la
## mappa ferma, l'apertura con Laniakea, le voci e i testi, la schermata Futuro e il salvataggio. Dalla sessione 9b-16
## il Grande Freddo: il momento da vedere una volta sola, anche nelle partite di prima, la pagina finale e Ogni filo. I numeri attesi li
## scrive il simulatore (tools/cosmo/casi_di_prova/finale.py), e qui si leggono con caso("finale/...").


# ---------- i numeri ----------

func prova_dei_numeri_dell_orologio() -> void:
	var n: Dictionary = caso("finale/numeri")
	controlla(Finale.OROLOGI.size() == n["orologi"].size(), "tredici orologi")
	for i in Finale.OROLOGI.size():
		var o: Dictionary = Finale.OROLOGI[i]
		var s: Dictionary = n["orologi"][i]
		var voce = s["voce"] if s["voce"] != null else ""
		controlla(o["voce"] == voce, "l'orologio %d: %s" % [i, voce])
		controlla(int(o["da"]) == int(s["da"]) and int(o["a"]) == int(s["a"]), "il tratto di %s" % Finale.nome_dell_orologio(o))
		for k in ["elemento", "nome", "copie"]:
			controlla(o.get(k) == s.get(k), "%s di %s" % [k, Finale.nome_dell_orologio(o)])
		if s.has("quota"):
			controlla(vicini(float(o["quota"]), float(s["quota"])), "la quota di %s" % Finale.nome_dell_orologio(o))
		if s.has("soglia_copie"):
			controlla(int(o["soglia_copie"]) == int(s["soglia_copie"]), "la soglia di copie")
	controlla(vicini(Finale.FATTORE_DEGLI_OROLOGI, float(n["fattore_orologi"])), "il fattore degli orologi")
	for d in n["voci_delle_decadi"]:
		controlla(Finale.VOCI_DELLE_DECADI.get(int(d)) == n["voci_delle_decadi"][d], "la voce della decade %s" % d)
	controlla(Finale.VOCI_DELLE_DECADI.size() == n["voci_delle_decadi"].size(), "tre voci delle tappe")
	controlla(Finale.FUSIONE == n["fusione"]["voce"], "la galassia nata dalla fusione")
	controlla(vicini(Finale.PARTENZA_DELLA_FUSIONE, float(n["fusione"]["partenza"])), "il 50% della fusione")
	controlla(Finale.FUSIONE_CERTA_DALLA == int(n["fusione"]["certa"]), "certa alla decade 11")
	controlla(Finale.GRANDE_FREDDO == int(n["grande_freddo"]), "il Grande Freddo oltre la decade 100")
	controlla(Finale.MAPPA_FERMA_DALLA == int(n["mappa_ferma_dalla_decade"]), "la mappa ferma dalla decade 11")
	controlla(Finale.VOCE_DEL_PROTONE == n["voce_del_protone"] and n["idrogeno_1"] and n["idrogeno_1_nello_strato_2"],
		"la voce del protone, anche nello strato 2")
	controlla(not n["quota_fuori_dalla_soglia"], "la quota non cambia il ritmo")


# ---------- la partita del frettoloso ----------

## Una partita con i totali e le copie di un reset scritto dal simulatore.
func _metti(p: Partita, x: Dictionary, copie: Dictionary) -> void:
	for e in x["totali"]:
		p.elementi_totali[e] = NumeroGrande.da(float(x["totali"][e]))
	for v in x["copie_lette"]:
		p.album.copie[v] = int(x["copie_lette"][v])
	for v in copie:
		p.album.copie[v] = int(copie[v])


func prova_della_partita_del_frettoloso() -> void:
	var righe: Array = caso("finale/partita_del_frettoloso")
	controlla(righe.size() > 80, "il frettoloso arriva al Grande Freddo: %d reset scritti" % righe.size())
	controlla(righe[0]["si_apre_il_finale"], "il primo reset apre il finale")
	controlla(righe[-1]["grande_freddo"], "l'ultimo da il Grande Freddo")
	var p := Partita.new()
	var f := p.finale
	for k in righe.size():
		var x: Dictionary = righe[k]
		var dove := "reset %d, decade %s" % [k, str(x["decade_prima"])]
		_metti(p, x, x["copie_prima"])
		controlla(f.mappa_ferma() == bool(x["mappa_ferma"]), "%s: la mappa ferma" % dove)
		if x["si_apre_il_finale"]:
			f.apri(p, bool(x["fusione_al_via"]))
		else:
			var esito := f.avanza(p)
			var attese: Array = x["decadi_passate"].map(func(d): return int(d))
			controlla(esito["decadi_passate"] == attese, "%s: le decadi passate %s invece di %s" % [
				dove, str(esito["decadi_passate"]), str(x["decadi_passate"])])
		f.voci_uniche_verso_lo_strato_2(p)
		controlla(f.decade == int(x["decade"]), "%s: la decade %d invece di %d" % [dove, f.decade, int(x["decade"])])
		controlla(Finale.nome_dell_orologio(f.orologio()) == x["orologio"], "%s: l'orologio %s invece di %s" % [
			dove, Finale.nome_dell_orologio(f.orologio()), x["orologio"]])
		controlla(f.continuati == x["continuati"], "%s: gli orologi continuati" % dove)
		controlla(f.grande_freddo == bool(x["grande_freddo"]), "%s: il Grande Freddo" % dove)
		for v in x["copie_dopo"]:
			controlla(p.album.copie_di(v) == int(x["copie_dopo"][v]), "%s: %s ha %d copie invece di %d" % [
				dove, v, p.album.copie_di(v), int(x["copie_dopo"][v])])


## Un orologio il cui elemento non e ancora prodotto e saltato, e continua quello di prima (R-COS-511).
func prova_dell_orologio_saltato() -> void:
	var p := Partita.new()
	var f := p.finale
	for e in ["torio", "samario", "indio"]:
		p.elementi_totali[e] = NumeroGrande.da(1.0)
	f.apri(p, false)
	# Ogni tratto conta da quando entra: a ogni reset i totali crescono molto, e l'orologio passa un tratto. Samario e
	# indio portano alla decade 15, dove il neodimio manca.
	for volta in 6:
		for e in ["torio", "samario", "indio"]:
			p.elementi_totali[e] = NumeroGrande.da(pow(10.0, 30.0 * (volta + 1)))
		f.avanza(p)
	# Senza neodimio e senza gli elementi dopo, l'indio-115 continua fino al protone (idrogeno non prodotto anche lui),
	# e i buchi neri, che contano copie, prendono il loro tratto.
	controlla("Neodimio-144" in f.continuati and "protone" in f.continuati, "gli orologi senza elemento sono saltati: %s" % str(f.continuati))
	controlla(Finale.nome_dell_orologio(f.orologio()) == "buco nero" and f.decade == 68, "poi misurano i buchi neri, dalla decade 68")
	var righe := SchermataFuturo.righe_degli_orologi(p)
	controlla(righe[3]["stato"] == "saltato" and righe[2]["stato"] == "fatto" and righe[12]["stato"] == "adesso",
		"la fila dice fatto, saltato e adesso")


# ---------- il finale nella partita ----------

## Laniakea apre il finale nello stesso reset: il capitolo 8 nel codice, il torio-232, la pagina dell'era delle stelle,
## la voce Futuro nella barra. Dalla decade 11 la mappa e ferma: il reset non la fa scorrere, e lo Scontro non compare.
func prova_del_finale_nella_partita() -> void:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(7)
	p.ragnatela.laniakea = true
	var riepilogo := {"voci": []}
	Capitolo7.al_reset(p, riepilogo, 0.0)
	controlla(p.finale.aperto and riepilogo.has("finale") and riepilogo["finale"]["si_apre"], "una partita con Laniakea apre il finale")
	controlla(p.aperto_il_capitolo(Finale.CAPITOLO), "il finale e il capitolo 8 nel codice")
	controlla(p.album.copie_di("Torio-232") >= 1, "il torio-232 arriva con l'orologio")
	controlla(p.finale.pagine_da_mostrare == ["L'era delle stelle"], "la pagina dell'era delle stelle aspetta il riepilogo")
	var nomi: Array = p.barra.voci(true, true, p.finale.aperto).map(func(v): return v["nome"])
	controlla(nomi == ["Run", "Ragnatela", "Futuro", "Albero", "Album", "Tavola"], "Futuro nella barra, dopo la Ragnatela")
	p.finale.decade = 11
	var massa_prima: Dictionary = p.ragnatela.massa_dei_nodi.duplicate()
	Capitolo7.al_reset(p, {"voci": []}, 1e9)
	controlla(p.ragnatela.massa_dei_nodi == massa_prima, "dalla decade 11 la mappa non scorre")
	p.ragnatela.massa_dei_nodi["vicino"] = Ragnatela.SOGLIA_DI_AMMASSO * 2.0
	p.fase = Partita.Fase.ACCESA
	# Con la mappa spinta dall'albero (R-COS-1837, prompt 117) lo Scontro torna sulla mappa che ha un ammasso.
	controlla(RicompenseDegliEventi.condizioni(p).get(RicompenseDegliEventi.SCONTRO, false), "dalla decade 11 lo Scontro compare, con un ammasso")


## Il salvataggio tiene l'orologio com'era.
func prova_del_salvataggio_dell_orologio() -> void:
	var p := Partita.new()
	p.elementi_totali["torio"] = NumeroGrande.da(5.0)
	p.finale.apri(p, true)
	p.finale.decade = 12
	p.finale.continuati = ["Neodimio-144"]
	p.finale.decade_all_arrivo = {"Torio-232": 10}
	var f := Finale.da_dizionario(JSON.parse_string(JSON.stringify(p.finale.a_dizionario())))
	controlla(f.aperto and f.decade == 12 and f.continuati == ["Neodimio-144"] and f.decade_all_arrivo["Torio-232"] == 10,
		"l'orologio torna com'era")
	controlla(vicini(f.inizio.a_float(), 5.0), "il valore da cui il tratto conta")
	controlla(not Finale.da_dizionario({}).aperto, "un salvataggio di prima non ha il finale")


## Un salvataggio senza il fattore degli orologi finisce il tratto con il fattore di allora, e l'orologio non resta fermo;
## il tratto dopo conta con quello di oggi.
func prova_del_fattore_di_un_salvataggio_di_prima() -> void:
	var p := Partita.new()
	for e in ["torio", "samario"]:
		p.elementi_totali[e] = NumeroGrande.da(1.0)
	p.finale.apri(p, false)
	var d := p.finale.a_dizionario()
	d.erase("fattore_del_tratto")
	p.finale = Finale.da_dizionario(d)
	# Appena oltre la soglia con il fattore di allora (4,2), e sotto quella con il fattore di oggi.
	var una_decade := NumeroGrande.da(1.0 + Tavola.soglia("torio") * 4.3)
	p.elementi_totali["torio"] = una_decade
	p.finale.avanza(p)
	controlla(p.finale.decade == 11, "il tratto cominciato prima avanza con il suo fattore: decade %d" % p.finale.decade)
	controlla(vicini(p.finale.fattore_del_tratto, Finale.FATTORE_DEGLI_OROLOGI), "il tratto dopo ha il fattore di oggi")
	var ancora := Finale.da_dizionario(p.finale.a_dizionario())
	controlla(vicini(ancora.fattore_del_tratto, Finale.FATTORE_DEGLI_OROLOGI), "e lo tiene nel salvataggio")
	var nuova := Partita.new()
	nuova.elementi_totali["torio"] = NumeroGrande.da(1.0)
	nuova.finale.apri(nuova, false)
	nuova.elementi_totali["torio"] = una_decade
	nuova.finale.avanza(nuova)
	controlla(nuova.finale.decade == 10, "un finale aperto oggi conta con il fattore di oggi")


# ---------- le voci e i testi ----------

func prova_delle_voci_del_finale() -> void:
	var del_finale := DatiDegliAlbum.VOCI.filter(func(v): return v["capitolo"] == Finale.CAPITOLO)
	var isotopi := del_finale.filter(func(v): return v["album"] == "Isotopi")
	var destini := del_finale.filter(func(v): return v["album"] == "Destini stellari")
	controlla(isotopi.size() == 11 and destini.size() == 2, "11 isotopi e 2 destini del finale")
	for chiuso in DatiDegliAlbum.VOCI_DEI_CAPITOLI_CHIUSI["Isotopi"] + DatiDegliAlbum.VOCI_DEI_CAPITOLI_CHIUSI["Destini stellari"]:
		if chiuso[0] == "Finale":
			var album := "Isotopi" if chiuso[1] == 11 else "Destini stellari"
			controlla(del_finale.filter(func(v): return v["album"] == album).size() == chiuso[1], "le voci del finale di %s" % album)
	for v in Finale.voci_dell_orologio():
		controlla(DatiDegliAlbum.VOCI.any(func(x): return x["nome"] == v), "%s e nell'album" % v)
		var testi: Dictionary = TestiDegliAlbum.TESTI.get(v, {})
		controlla(testi.has("riga") and testi.has("testo") and testi.has("indizio"), "%s ha i suoi testi" % v)
	for nome in TestiDelFinale.PAGINE:
		if nome == "L'era oscura":
			# L'era oscura si apre nel momento del Grande Freddo, non dopo il riepilogo: non sta in Finale.PAGINE.
			controlla(int(TestiDelFinale.PAGINE[nome]["decade"]) == Finale.GRANDE_FREDDO and not nome in Finale.PAGINE.values(),
				"l'era oscura oltre la decade 100, fuori dalle pagine del riepilogo")
			continue
		controlla(int(TestiDelFinale.PAGINE[nome]["decade"]) == int(Finale.PAGINE.find_key(nome)), "la pagina %s alla sua decade" % nome)
	controlla(TestiDelFinale.TAPPE.size() == 10, "le dieci tappe")


## Le righe "Nel futuro:" arrivano con la tappa (R-COS-1265).
func prova_delle_righe_nel_futuro() -> void:
	var f := Finale.new()
	controlla(TestiDelFinale.nel_futuro("Fondo cosmico", f) == "", "prima del finale niente riga")
	f.aperto = true
	f.decade = 11
	controlla(TestiDelFinale.nel_futuro("Fusione con una galassia nana", f).begins_with("Nel futuro: "), "la Grande Nube alla decade 10")
	controlla(TestiDelFinale.nel_futuro("Nube molecolare", f) == "", "la nube molecolare aspetta la decade 14")
	f.decade = 14
	controlla(TestiDelFinale.nel_futuro("Nube molecolare", f) != "" and TestiDelFinale.nel_futuro("Fondo cosmico", f) != "", "alla decade 14 ci sono tutte")


func prova_dell_eta_a_parole() -> void:
	controlla(Finale.eta_della_decade(15) == "10¹⁵ anni", "10¹⁵ anni")
	controlla(Finale.era_della_decade(10) == "L'era delle stelle" and Finale.era_della_decade(15) == "L'era degenere"
		and Finale.era_della_decade(40) == "L'era dei buchi neri" and Finale.era_della_decade(101) == "L'era oscura", "le ere")


# ---------- il Grande Freddo (sessione 9b-16) ----------

## Il momento si vede una volta sola (R-COS-425, R-COS-488): arriva con il Grande Freddo, resta da vedere finche la
## pagina finale non si chiude, e il salvataggio lo tiene. Una partita della 2.20.0 gia oltre il Grande Freddo non ha la
## chiave, e lo vede; una partita di prima del finale no.
func prova_del_momento_del_grande_freddo() -> void:
	var f := Finale.new()
	controlla(not f.momento_da_mostrare(), "prima del Grande Freddo niente momento")
	f.aperto = true
	f.grande_freddo = true
	f.decade = Finale.GRANDE_FREDDO
	controlla(f.momento_da_mostrare(), "con il Grande Freddo il momento aspetta")
	var d := f.a_dizionario()
	d.erase("grande_freddo_visto")
	controlla(Finale.da_dizionario(d).momento_da_mostrare(), "una partita della 2.20.0 oltre il Grande Freddo lo vede")
	f.grande_freddo_visto = true
	var dopo := Finale.da_dizionario(JSON.parse_string(JSON.stringify(f.a_dizionario())))
	controlla(dopo.grande_freddo and not dopo.momento_da_mostrare(), "visto una volta, il salvataggio lo ricorda")
	controlla(not Finale.da_dizionario({}).momento_da_mostrare(), "un salvataggio di prima del finale non ha il momento")


## Dopo il Grande Freddo l'orologio e fermo: un reset non lo muove e non apre pagine (R-COS-488).
func prova_dell_orologio_fermo() -> void:
	var p := _partita_di_oggi()
	p.apri_il_capitolo(7)
	p.ragnatela.laniakea = true
	Capitolo7.al_reset(p, {"voci": []}, 0.0)
	p.finale.decade = Finale.GRANDE_FREDDO
	p.finale.grande_freddo = true
	p.finale.pagine_da_mostrare.clear()
	var riepilogo := {"voci": []}
	Capitolo7.al_reset(p, riepilogo, 0.0)
	controlla(p.finale.decade == Finale.GRANDE_FREDDO and p.finale.pagine_da_mostrare.is_empty(), "l'orologio resta fermo")
	controlla(riepilogo["finale"]["grande_freddo"] and riepilogo["finale"]["decadi_passate"].is_empty(), "il riepilogo dice il Grande Freddo, senza decadi")


## I numeri della pagina finale (R-COS-1266): gli elementi nella Tavola, le voci negli album, le generazioni di stelle
## (i reset fatti) e gli achievement.
func prova_dei_numeri_della_pagina_finale() -> void:
	var p := Partita.new()
	p.numero_run = 41
	p.album.aggiungi_copia("Laniakea")
	p.album.aggiungi_copia("Torio-232")
	p.achievement.fatti = ["10 reset", "25 reset"]
	var n := Finale.numeri_della_pagina_finale(p)
	controlla(n["generazioni"] == 40, "le generazioni sono i reset fatti")
	controlla(n["achievement"] == 2, "gli achievement ottenuti")
	controlla(n["voci"] >= 2 and n["voci_tutte"] == DatiDegliAlbum.VOCI.size(), "le voci negli album, su tutte")
	controlla(n["elementi_tutti"] == DatiDellaTavola.FILA.size() and n["elementi"] <= n["elementi_tutti"], "gli elementi nella Tavola")
	controlla(TestiDelFinale.PAGINA_FINALE["contorno"] == "La prima fiamma si è spenta. Vuoi vincolarla ancora?", "il contorno della pagina finale")


## Futuro dopo il Grande Freddo: l'era oscura tra le pagine, e la pagina finale quando il momento e visto.
func prova_delle_pagine_dopo_il_grande_freddo() -> void:
	var f := Finale.new()
	f.aperto = true
	f.decade = 99
	controlla(not "L'era oscura" in SchermataFuturo.pagine_aperte(f), "prima della decade 101 niente era oscura")
	f.decade = Finale.GRANDE_FREDDO
	f.grande_freddo = true
	var pagine := SchermataFuturo.pagine_aperte(f)
	controlla("L'era oscura" in pagine and not TestiDelFinale.PAGINA_FINALE["nome"] in pagine, "l'era oscura c'e, la pagina finale aspetta il momento")
	f.grande_freddo_visto = true
	controlla(SchermataFuturo.pagine_aperte(f).back() == TestiDelFinale.PAGINA_FINALE["nome"], "la pagina finale si rilegge da Futuro")
	var testa := SchermataFuturo.testa(f)
	controlla(testa["sopra"] == "Oltre" and testa["esponente"] == 100 and "fermo" in testa["nota"],
		"la testa di Futuro dice oltre 10¹⁰⁰ anni, e che l'orologio e fermo")


## Futuro a una decade dell'orologio: l'orologio di quella decade e quello che misura.
func _a_una_decade(d: int) -> Partita:
	var p := Partita.new()
	var f := p.finale
	f.aperto = true
	f.decade = d
	for i in Finale.OROLOGI.size():
		if d >= int(Finale.OROLOGI[i]["da"]):
			f.indice = i
	if d >= Finale.GRANDE_FREDDO:
		f.grande_freddo = true
		f.grande_freddo_visto = true
	return p


## Le fasce di Futuro (R-COS-2081, R-COS-2083) mostrano ogni orologio, ogni tappa raggiunta e ogni pagina aperta, alle
## decadi 10, 15, 61 e dopo il Grande Freddo.
func prova_delle_fasce_di_futuro() -> void:
	for d in [10, 15, 61, Finale.GRANDE_FREDDO]:
		var p := _a_una_decade(d)
		var fasce := SchermataFuturo.fasce(p)
		controlla(fasce.size() == Finale.OROLOGI.size() + 1, "decade %d: una fascia per orologio e una per l'era oscura" % d)
		for i in Finale.OROLOGI.size():
			controlla(int(fasce[i]["da"]) == int(Finale.OROLOGI[i]["da"]), "decade %d: la fascia %d e del suo orologio" % [d, i])
		var tappe := []
		var titoli := []
		for b in fasce:
			tappe += b["tappe"]
			for t in b["titoli"]:
				if t["rileggi"] != "":
					titoli.append(t["rileggi"])
		controlla(tappe.size() == TestiDelFinale.tappe_raggiunte(d).size(),
			"decade %d: ogni tappa raggiunta sta in una fascia (%d di %d)" % [d, tappe.size(), TestiDelFinale.tappe_raggiunte(d).size()])
		for pagina in SchermataFuturo.pagine_aperte(p.finale):
			controlla(pagina in titoli, "decade %d: la pagina %s si rilegge da una fascia" % [d, pagina])
		var adesso := fasce.filter(func(b): return b["stato"] == "adesso")
		if d < Finale.GRANDE_FREDDO:
			controlla(adesso.size() == 1 and int(adesso[0]["da"]) <= d and d <= int(adesso[0]["a"]),
				"decade %d: adesso e la fascia della decade" % d)
			controlla(fasce.back()["spenta"], "decade %d: l'era oscura e spenta" % d)
		else:
			controlla(adesso.is_empty() and not fasce.back()["spenta"], "dopo il Grande Freddo tutto e fatto e l'era oscura accesa")


## La fascia che non e adesso non dice la barra, e le tappe del futuro non si dicono.
func prova_delle_fasce_del_futuro() -> void:
	var p := _a_una_decade(15)
	var fasce := SchermataFuturo.fasce(p)
	for b in fasce:
		if int(b["da"]) > 15:
			controlla(b["spenta"] and b["tappe"].is_empty() and b["dettagli"].is_empty(), "la fascia %s non dice il futuro" % b["tratto"])
		if b["stato"] == "fatto":
			controlla(b["dettagli"].size() == 2 and "Leggeva" in b["dettagli"][1], "toccata, la fascia %s dice cosa leggeva" % b["tratto"])
	var adesso: Dictionary = fasce.filter(func(b): return b["stato"] == "adesso")[0]
	controlla(adesso["tratto"] == "Decadi 15-16" and "dimezza" in adesso["sopra"][0], "adesso dice il tempo di dimezzamento")


## Ogni filo (R-COS-1084, R-COS-1262): la Ragnatela cosmica con tutte le voci arriva al reset, una volta sola, senza
## premio; manca una voce, e non arriva.
func prova_di_ogni_filo() -> void:
	var a := Achievement.new()
	var album := Album.new()
	var voci: Array = album.voci_dell_album("Ragnatela cosmica")
	controlla(voci.size() == 14, "le 14 voci della Ragnatela cosmica")
	for i in voci.size() - 1:
		album.aggiungi_copia(String(voci[i]["nome"]))
	var nessun_livello := func(_e): return 0
	controlla(a.al_reset(3, NumeroGrande.zero(), album, nessun_livello).is_empty(), "con una voce mancante niente Ogni filo")
	album.aggiungi_copia(String(voci.back()["nome"]))
	var arrivati := a.al_reset(4, NumeroGrande.zero(), album, nessun_livello)
	controlla(arrivati.size() == 1 and arrivati[0]["album"] == "Ragnatela cosmica", "con tutte le voci arriva Ogni filo")
	controlla(Nomi.achievement(arrivati[0]["nome"]) == "Ogni filo", "il nome a schermo")
	controlla(TestiDegliAlbum.CONTORNI_DEGLI_ACHIEVEMENT[arrivati[0]["nome"]] == "Da grandi poteri derivano grandi ragnatele.", "la riga di contorno")
	controlla(not arrivati[0].has("metallicita") and not arrivati[0].has("copie") and not arrivati[0].has("generatore"), "senza premio, per ora")
	controlla(a.al_reset(5, NumeroGrande.zero(), album, nessun_livello).is_empty(), "una volta sola")

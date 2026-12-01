extends "res://prove/base_delle_prove.gd"
## Le prove dei potenziamenti dei generatori (logica/potenziamenti.gd): la scheda del generatore e i simboli accanto al
## nome (R-COS-1377 - R-COS-1381, scelte di design del 2026-11-28). La prova che conta di piu e che il totale della
## scheda sia il numero della riga del generatore, in ogni stato: la scheda dice da dove viene quel numero, e se il
## conto si separasse da Partita.produzione_al_secondo direbbe il falso.


## Una partita accesa, con i livelli dati ai generatori.
func _accesa(classe: String, livelli: Dictionary) -> Partita:
	var p := _partita_di_oggi()
	p.classe = classe
	p._nuova_run()
	p.fase = Partita.Fase.ACCESA
	for k in livelli:
		p.livelli[k] = livelli[k]
	return p


## Il totale della scheda e gli altri elementi sono quelli della riga del generatore, per ogni generatore della run.
func _controlla_i_totali(p: Partita, cosa: String) -> void:
	for k in p.generatori():
		var c := Potenziamenti.conto(p, k)
		controlla(vicini(c["totale"].a_float(), p.produzione_al_secondo(k).a_float()),
			"%s: il totale della scheda del generatore %d è il numero della sua riga" % [cosa, k])
		var della_riga := p.produzione_degli_elementi(k)
		var elementi: Array = c["elementi"]
		var primo := 0 if c["cattura_lenta"] else 1
		var uguali := elementi.size() == della_riga.size() - primo
		for i in mini(elementi.size(), della_riga.size() - primo):
			uguali = uguali and elementi[i]["elemento"] == della_riga[i + primo][0] \
				and vicini(elementi[i]["al_secondo"].a_float(), della_riga[i + primo][1].a_float())
		controlla(uguali, "%s: gli altri elementi del generatore %d sono quelli della riga" % [cosa, k])


func prova_della_prima_run() -> void:
	# La stella massiccia della prima run: nessun potenziamento, la partenza e il totale.
	var p := _accesa(Classi.MASSICCIA, {0: 30, 1: 26, 2: 3})
	var c := Potenziamenti.conto(p, 1)
	controlla(c["potenziamenti"].is_empty(), "la massiccia (x1) senza nodi non ha potenziamenti")
	controlla(c["raddoppi"] == 1 and c["prossimo_raddoppio"] == 50, "26 livelli: un raddoppio, il prossimo al 50")
	controlla(vicini(c["partenza"].a_float(), 1.0 * 26 * 2.0), "la partenza è base per livelli per raddoppi")
	controlla(Potenziamenti.simboli(p, 1).is_empty(), "senza potenziamenti non ci sono simboli")
	_controlla_i_totali(p, "prima run")


func prova_dell_esempio_della_pagina_di_prova() -> void:
	# L'esempio della pagina di prova: molto massiccia, Ciclo CNO 3, calore pieno con la Compressione 2, la spinta.
	var p := _accesa(Classi.MOLTO_MASSICCIA, {0: 40, 1: 37, 2: 10, 3: 30})
	p.albero.livelli["cno"] = 3
	p.albero.livelli["tocco_calore"] = 2
	p.tocco.calore = Tocco.CALORE_PIENO
	p.banco.spinta_della_run = true
	var c := Potenziamenti.conto(p, 1)
	var tipi: Array = c["potenziamenti"].map(func(v): return v["tipo"])
	controlla(tipi == [Potenziamenti.CLASSE, Potenziamenti.CNO, Potenziamenti.CALORE, Potenziamenti.SPINTA],
		"la fusione dell'idrogeno ha classe, CNO, calore e spinta, in quest'ordine")
	controlla(vicini(c["totale"].a_float(), 74.0 * 2.0 * 3.375 * 1.2 * 1.5), "il totale è 899,1 al secondo")
	controlla(c["totale"].testo() == "899", "a schermo il totale si scrive 899")
	controlla(Potenziamenti.simboli(p, 0) == [Potenziamenti.CLASSE, Potenziamenti.SPINTA],
		"l'accrescimento non ha il CNO né il calore")
	controlla(not Potenziamenti.CNO in Potenziamenti.simboli(p, 2), "il CNO agisce solo sulla fusione dell'idrogeno")
	_controlla_i_totali(p, "esempio")
	# Gonfia, la stella non ha il bonus del calore: niente riga e niente simbolo.
	p.tocco.gonfiore = 5.0
	controlla(not Potenziamenti.CALORE in Potenziamenti.simboli(p, 1), "gonfia, il calore non ha il simbolo")
	_controlla_i_totali(p, "stella gonfia")


func prova_di_destini_stellari() -> void:
	var p := _accesa(Classi.MASSICCIA, {0: 12, 1: 5})
	p.album.accrescimento = 1.25
	var c := Potenziamenti.conto(p, 0)
	controlla(c["potenziamenti"].size() == 1 and c["potenziamenti"][0]["tipo"] == Potenziamenti.DESTINI,
		"Destini stellari sta sull'accrescimento")
	controlla(not Potenziamenti.DESTINI in Potenziamenti.simboli(p, 1), "e non sulla fusione dell'idrogeno")
	_controlla_i_totali(p, "Destini stellari")


func prova_della_spinta_nella_scheda() -> void:
	var p := _accesa(Classi.MASSICCIA, {0: 10, 1: 10})
	controlla(Potenziamenti.durata_della_spinta(p) == "", "senza spinta non c'è durata")
	p.banco.spinta_della_run = true
	controlla(Potenziamenti.durata_della_spinta(p) == "questa run", "la spinta di una run dura questa run")
	p.banco.spinta_in_attesa = 1
	controlla(Potenziamenti.durata_della_spinta(p) == "questa run e la prossima",
		"con un'altra run che aspetta dura anche la prossima")
	controlla(Potenziamenti.conto(p, 0)["potenziamenti"][0]["sotto"] == "dal banco, questa run e la prossima",
		"la scheda dice da dove viene e quanto dura")


func prova_delle_righe_della_tavola() -> void:
	# La riga dell'azoto alza sodio, alluminio e fosforo della fusione del carbonio (R-COS-174), non il neon.
	var p := _accesa(Classi.MASSICCIA, {0: 20, 1: 20, 2: 10, 3: 30})
	p.effetti_tavola = RigheDellaTavola.effetti({"azoto": 5})
	var c := Potenziamenti.conto(p, 3)
	controlla(c["potenziamenti"].is_empty(), "le righe di Quota non toccano il prodotto della catena")
	var sodio: Dictionary = c["elementi"].filter(func(e): return e["elemento"] == "sodio")[0]
	controlla(vicini(sodio["fattore"], 1.4) and sodio["da"] == ["azoto"], "il sodio è alzato di 1,4 dall'azoto")
	var magnesio: Dictionary = c["elementi"].filter(func(e): return e["elemento"] == "magnesio")[0]
	controlla(magnesio["fattore"] == 1.0 and magnesio["da"].is_empty(), "il magnesio non ha righe")
	controlla(Potenziamenti.simboli(p, 3) == [Potenziamenti.RIGHE], "la fusione del carbonio ha il simbolo delle righe")
	controlla(Potenziamenti.simboli(p, 2).is_empty(), "la fusione dell'elio no")
	_controlla_i_totali(p, "righe della Tavola")


func prova_della_stella_intermedia() -> void:
	# Dopo l'avviso: la classe x0,5, la fase lunga su tutti, la cattura lenta con le righe sulla sacca e sugli elementi.
	var p := _accesa(Classi.INTERMEDIA, {0: 30, 1: 30, 2: 20})
	p.livelli[Partita.CL.INDICE] = 10
	p.avviso = true
	p.effetti_tavola = RigheDellaTavola.effetti({"carbonio": 8, "ferro": 3, "stronzio": 4, "azoto": 7})
	var c := Potenziamenti.conto(p, 2)
	var tipi: Array = c["potenziamenti"].map(func(v): return v["tipo"])
	controlla(tipi == [Potenziamenti.CLASSE, Potenziamenti.FASE_LUNGA], "la fusione dell'elio ha la classe e la fase lunga")
	var cl := Potenziamenti.conto(p, Partita.CL.INDICE)
	controlla(cl["cattura_lenta"] and cl["potenziamenti"].size() == 3,
		"la cattura lenta ha le righe sulla sacca, sugli elementi e la fase lunga")
	controlla(not Potenziamenti.CLASSE in Potenziamenti.simboli(p, Partita.CL.INDICE), "la classe non tocca la cattura lenta")
	controlla(Potenziamenti.simboli(p, Partita.CL.INDICE) == [Potenziamenti.FASE_LUNGA, Potenziamenti.RIGHE],
		"i simboli della cattura lenta sono la fase lunga e le righe")
	_controlla_i_totali(p, "intermedia dopo l'avviso")


func prova_del_compagno() -> void:
	var p := _accesa(Classi.MASSICCIA, {0: 20, 1: 20})
	controlla(Potenziamenti.conto(p, 0)["compagno"].is_empty(), "senza compagno la scheda non lo dice")
	p.capitolo_aperto = 3
	p.compagno.resto = Compagno.STELLA_DI_NEUTRONI
	var c := Potenziamenti.conto(p, 0)
	controlla(vicini(c["compagno"]["quota"], Compagno.QUOTA), "il compagno prende il 10% dell'idrogeno")
	controlla(vicini(c["compagno"]["da_spendere"].a_float(), c["totale"].a_float() * 0.9), "ne resta il 90% da spendere")
	controlla(Potenziamenti.COMPAGNO in Potenziamenti.simboli(p, 0), "l'accrescimento ha il simbolo del compagno")
	controlla(not Potenziamenti.COMPAGNO in Potenziamenti.simboli(p, 1), "la fusione dell'idrogeno no")
	_controlla_i_totali(p, "compagno")

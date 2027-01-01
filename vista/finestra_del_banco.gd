class_name FinestraDelBanco
extends RefCounted
## Il banco delle ricette (R-COS-2124 - R-COS-2127, R-COS-2130): la apre il bottone Banco in fondo alla vista stella, o
## quello della fine della run. Qui stanno cio che dice di ogni ricetta, prima e dopo: che cosa consuma, con le copie che
## si hanno; che cosa da; perche non si puo fare; che cosa ha dato. La schermata la disegna pagina_del_banco.gd. E vista:
## le ricette le fa la logica (logica/banco.gd, R-GEN-327).


## Apre il banco. "dopo" si chiama quando una ricetta e fatta, perche lo schermo si aggiorni.
static func apri(partita: Partita, finestre: Finestre, dopo: Callable = func(): pass) -> void:
	finestre.apri_la_pagina(func(): return PaginaDelBanco.new(partita, finestre, dopo))


## La ricetta su cui il banco si apre: la prima che si puo fare; senza, la prima.
static func ricetta_di_partenza(partita: Partita) -> String:
	var visibili := Banco.ricette_visibili(partita)
	for ricetta in visibili:
		if partita.puo_fare_la_ricetta(ricetta):
			return ricetta
	return visibili[0]


## La riga sotto il titolo: che cosa fa il banco e quante ricette si fanno per run; dopo l'ultima, che la prossima e nella
## run dopo.
static func sotto_il_titolo(partita: Partita) -> String:
	var banco := partita.banco
	if banco.fatta_in_questa_run(partita):
		return "Fatta in questa run: %s. La prossima nella run dopo." % Nomi.voce(banco.ultima_ricetta)
	var per_run := "una ricetta per run" if banco.ricette_per_run(partita) == 1 \
		else "%d ricette per run" % banco.ricette_per_run(partita)
	return "Si fa con le copie dell'album: %s." % per_run


## Le voci dei due corpi che la ricetta mette sull'orbita: quelle che consumerebbe, nell'ordine in cui le usa. Se ne
## consuma di piu, i due stanno per tutte.
static func corpi(partita: Partita, ricetta: String) -> Array:
	var voci := []
	var resti := Banco.resti_della_ricetta(ricetta)
	for v in resti:
		for i in mini(2 - voci.size(), partita.album.disponibili(v)):
			voci.append(v)
	while voci.size() < 2:
		voci.append(resti[0])
	return voci


## La riga sotto una ricetta della fila: se e pronta, se e fatta, o il conto di cio che manca.
static func sotto_la_casella(partita: Partita, ricetta: String) -> String:
	var manca := partita.banco.manca(partita, ricetta)
	if manca.is_empty():
		return "pronta"
	match manca["tipo"]:
		Banco.Manca.FATTA:
			return "fatta" if ricetta == partita.banco.ultima_ricetta else "run dopo"
		Banco.Manca.NODO:
			return "manca il nodo"
		Banco.Manca.CAPITOLO:
			return "chiusa"
	return "%d di %d" % [int(manca["ci_sono"]), int(manca["servono"])]


## La barra di una ricetta che non si puo fare, da 0 a 1: quanto si ha di cio che manca, copie o metallicita. Senza il
## nodo non si ha niente; fatta in questa run, si vedono le copie per la prossima.
static func quota_di_cio_che_si_ha(partita: Partita, ricetta: String) -> float:
	var manca := partita.banco.manca(partita, ricetta)
	match manca.get("tipo", -1):
		Banco.Manca.NODO, Banco.Manca.CAPITOLO:
			return 0.0
		Banco.Manca.METALLICITA, Banco.Manca.COPIE:
			return float(manca["ci_sono"]) / float(manca["servono"])
	return minf(1.0, float(Banco.disponibili_per(partita, ricetta)) / Banco.copie_della_ricetta(partita, ricetta))


# ---------- cio che si legge ----------

## La ricetta scelta, un pezzo per riga: il nome e che cosa da.
static func dettaglio(partita: Partita, ricetta: String) -> Array:
	var pezzi := [nome(ricetta)]
	if ricetta == Banco.IA:
		var elementi := Banco.elementi_della_ia(partita.effetti_tavola.get("quota_ia", {}))
		var parti := []
		for e in ["ferro", "nichel", "manganese", "cromo"]:
			parti.append("%s %s" % [Nomi.numero(e), NumeroGrande.da(elementi[e]).testo()])
		pezzi.append(Stile.testo_centrato("   ".join(parti), "ForteDellaFine"))
		pezzi.append(Stile.testo_centrato("Metallicità totale e spendibile +%d." % Banco.pacchetto_della_ia(), "NomeDelGuadagno"))
	else:
		pezzi.append(Stile.testo_centrato(da(partita, ricetta), "RigaDellaFine"))
	return pezzi


static func nome(ricetta: String) -> Control:
	return Stile.testo_centrato(Nomi.voce(ricetta), "NomeDellaFine")


## Le copie che la ricetta consuma, con quelle disponibili: "Consuma: 2 copie di Brace... Ne hai 3.".
static func consuma(partita: Partita, ricetta: String) -> String:
	var resti := Banco.resti_della_ricetta(ricetta)
	var parti := []
	for v in resti:
		parti.append("%s ×%d" % [Nomi.voce(v), partita.album.disponibili(v)])
	if ricetta == Banco.IA:
		return Nomi.nel_testo("Consuma: %d nane bianche, prima quelle di carbonio e ossigeno. Ne hai: %s.") % [Banco.COPIE_PER_RICETTA,
			"; ".join(parti)]
	if ricetta == Banco.ELLITTICA:
		# Solo le galassie a disco del nodo di casa vanno al banco (R-COS-483).
		return "Consuma: %d copie di %s del nodo di casa. Ne hai %d." % [Banco.copie_della_ricetta(partita, ricetta),
			Nomi.voce(resti[0]), Banco.disponibili_per(partita, ricetta)]
	return "Consuma: %d copie di %s. Ne hai %d." % [Banco.copie_della_ricetta(partita, ricetta), Nomi.voce(resti[0]),
		partita.album.disponibili(resti[0])]


## Che cosa da una ricetta che non e la Ia: per la kilonova la materia della cattura rapida, il gruppo che apre la
## prossima e il plutonio-244.
static func da(partita: Partita, ricetta: String) -> String:
	if ricetta == Banco.BUCO_NERO_CENTRALE or ricetta == Banco.ELLITTICA:
		return "%s nell'album." % Nomi.voce(ricetta)
	if ricetta == Banco.FUSIONE:
		var con_spinta_lunga := partita.albero.livello("spinta_lunga") > 0
		var fatte := partita.album.copie_di(Banco.FUSIONE)
		var adesso := Banco.bonus_delle_fusioni(con_spinta_lunga, fatte)
		var aggiunge := Banco.bonus_delle_fusioni(con_spinta_lunga, fatte + 1) - adesso
		var sul_bonus := "il bonus sulla stella è già al massimo, +%s" % percento(adesso)
		if aggiunge > 0.0:
			sul_bonus = "+%s alla produzione della stella, per sempre" % percento(aggiunge)
		return "%s e %s nell'album; %s." % [Nomi.voce(Banco.FUSIONE), Nomi.voce(Banco.ALONE_STELLARE), sul_bonus]
	var prossima := partita.banco.kilonove_totali + 1
	var testo := "%s di materia della cattura rapida, divisa tra gli elementi aperti" % \
		NumeroGrande.da(Banco.MATERIA_DELLA_KILONOVA).testo()
	var gruppo := Banco.gruppo_della_kilonova(prossima)
	if not gruppo.is_empty():
		testo += "; la kilonova %d apre %s" % [prossima, ", ".join(gruppo.map(func(e): return Nomi.numero(e)))]
	testo += "."
	if prossima >= Banco.GRUPPI.size():
		testo += " " + Nomi.voce(Banco.PLUTONIO_244) + " nell'album."
	return testo


## Dopo la scena: che cosa ha dato la ricetta ("esito" di Banco.fai), un pezzo per riga.
static func risultato(esito: Dictionary) -> Array:
	var ricetta: String = esito["ricetta"]
	var pezzi := [nome(ricetta)]
	var elementi: Dictionary = esito["elementi"]
	if not elementi.is_empty():
		# In ordine di protoni, come nella Tavola.
		var in_ordine: Array = elementi.keys()
		in_ordine.sort_custom(func(a, b): return Nomi.protoni(a) < Nomi.protoni(b))
		var parti := []
		for e in in_ordine:
			parti.append("%s +%s" % [Nomi.numero(e), elementi[e].testo()])
		pezzi.append(Stile.testo_centrato("Nella Tavola: " + ", ".join(parti) + ".", "RigaDellaFine"))
	if ricetta == Banco.IA:
		var pacchetto := "Metallicità totale e spendibile +%d" % esito["pacchetto"]
		pacchetto += ", al reset di questa run." if esito["pacchetto_al_reset"] else "."
		pezzi.append(Stile.testo_centrato(pacchetto, "NomeDelGuadagno"))
	elif ricetta == Banco.FUSIONE:
		pezzi.append(Stile.testo_centrato(testo_del_bonus(esito), "NomeDelGuadagno"))
	elif ricetta == Banco.KILONOVA:
		if not esito["gruppo"].is_empty():
			pezzi.append(Stile.testo_centrato("Elementi nuovi: %s." % ", ".join(esito["gruppo"].map(func(e): return Nomi.elemento(e))),
				"NomeDelGuadagno"))
		# Il Lampo gamma e onda gravitazionale della kilonova compare dopo, nella run (R-COS-340, R-COS-2284).
		pezzi.append(Stile.testo_centrato("Nella run arriva il suo lampo gamma, con l'onda gravitazionale: toccalo.",
			"RigaDellaFine"))
	pezzi.append(Stile.testo_centrato("Negli album: " + "; ".join(esito["voci"].map(func(v): return Nomi.voce(v))) + ".",
		"SottoLaFine"))
	var consumate := []
	for v in esito["consumate"]:
		consumate.append("%s ×%d" % [Nomi.voce(v), esito["consumate"][v]])
	pezzi.append(Stile.testo_centrato("Consumate: %s." % "; ".join(consumate), "SottoLaFine"))
	return pezzi


## Il bonus dopo la Fusione appena fatta, e da quale run vale (R-COS-2310): fatta prima che la run parta, vale gia per
## lei.
static func testo_del_bonus(esito: Dictionary) -> String:
	if float(esito["bonus_aggiunto"]) <= 0.0:
		return "Il bonus sulla stella è già al massimo: +%s." % percento(esito["bonus"])
	var da_quando := "dalla run che sta per partire" if esito["da_questa_run"] else "dalla run dopo"
	return "Tutti i generatori della stella producono il %s in più, %s e per sempre." % [percento(esito["bonus"]),
		da_quando]


## 0,075 diventa "7,5%", 0,1 diventa "10%".
static func percento(quota: float) -> String:
	return Stile.decimale(quota * 100.0).trim_suffix(",0") + "%"
